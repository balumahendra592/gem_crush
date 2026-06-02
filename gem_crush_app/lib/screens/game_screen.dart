import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/levels.dart';
import '../logic/board_engine.dart';
import '../models/game_state.dart';
import '../models/level.dart';
import '../models/special_type.dart';
import '../services/audio_service.dart';
import '../widgets/confetti_layer.dart';
import '../widgets/gem_grid.dart';
import '../widgets/result_overlay.dart';
import '../widgets/score_bar.dart';
import '../widgets/score_popup.dart';
import '../widgets/special_effect_overlay.dart';
import '../widgets/target_panel.dart';

typedef Pos = ({int r, int c});
typedef _ActiveEffect = ({SpecialType type, Offset center});

class GameScreen extends StatefulWidget {
  final int levelIndex;
  final GameState session;

  const GameScreen({required this.levelIndex, required this.session, super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late BoardEngine engine;
  late GameState state;
  late Level level;

  bool busy = false;
  bool showResult = false;
  bool didWin = false;
  Set<Pos> matchedCells = {};

  // Score popup key — gives us access to show()
  final _popupKey = GlobalKey<ScorePopupManagerState>();

  // Active special effect
  _ActiveEffect? _activeEffect;

  // Special power-up hint banner
  String? _specialBanner;

  // Shake animation for invalid swaps
  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    state = widget.session;
    level = kLevels[widget.levelIndex];
    engine = BoardEngine(rows: level.rows, cols: level.cols, gemTypes: level.gemTypes);
    state.startLevel(level);

    _shakeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 380));
    _shakeAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -6.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 6.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: -4.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -4.0, end: 4.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 4.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.linear));
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    super.dispose();
  }

  // ── Drag Swap Handler (called by GemGrid) ───────────────────────────────────

  void onDragSwap(Pos from, Pos to) {
    if (busy || showResult) return;
    HapticFeedback.lightImpact();
    _doSwap(from, to);
  }

  // ── Swap + Special Logic ────────────────────────────────────────────────────

  Future<void> _doSwap(Pos posA, Pos posB) async {
    final cellA = engine.board[posA.r][posA.c];
    final cellB = engine.board[posB.r][posB.c];

    // If either cell is a special — activate it
    if (cellA?.isSpecial == true) {
      await _activateSpecial(posA, posB);
      return;
    }
    if (cellB?.isSpecial == true) {
      await _activateSpecial(posB, posA);
      return;
    }

    // Normal swap
    final matches = engine.trySwap(posA.r, posA.c, posB.r, posB.c);

    if (matches.isEmpty) {
      HapticFeedback.mediumImpact();
      await _shakeCtrl.forward(from: 0);
      return;
    }

    busy = true;
    state.useMove();
    HapticFeedback.lightImpact();

    // Detect special BEFORE clearing
    final creation = engine.detectSpecial(matches, posA, posB);

    AudioService.instance.playMatch(big: matches.length >= 5);
    await _processMatches(matches, isChain: false);

    // Place the created special (cell was refilled; we mark it)
    if (creation != null) {
      engine.placeSpecial(creation);
      _showBanner('${creation.type.label} ${creation.type.name2} created!');
      setState(() {});
    }

    busy = false;
    setState(() {});
    _checkEnd();
  }

  Future<void> _activateSpecial(Pos specialPos, Pos targetPos) async {
    final cell = engine.board[specialPos.r][specialPos.c];
    if (cell == null || !cell.isSpecial) return;

    busy = true;
    state.useMove();
    HapticFeedback.heavyImpact();
    _showBanner('${cell.special!.label} ${cell.special!.name2}!');

    // Show special effect
    _triggerSpecialEffect(cell.special!, specialPos);

    final toDestroy = engine.activateSpecial(specialPos, targetPos);

    // Flash destroyed cells
    setState(() => matchedCells = toDestroy);
    AudioService.instance.playMatch(big: true);
    await Future.delayed(const Duration(milliseconds: 420));

    // Clear and refill
    final collected = engine.clearAndRefill(toDestroy.toList());
    collected.forEach((gem, count) {
      state.recordMatch(List.filled(count, gem), isChain: false);
    });

    setState(() => matchedCells = {});
    await Future.delayed(const Duration(milliseconds: 300));

    // Cascade
    final next = engine.findMatches();
    if (next.isNotEmpty) {
      AudioService.instance.playMatch(big: true);
      await _processMatches(next, isChain: true);
    }

    busy = false;
    setState(() {});
    _checkEnd();
  }

  Future<void> _processMatches(List<Pos> matches, {required bool isChain}) async {
    setState(() => matchedCells = matches.toSet());
    await Future.delayed(const Duration(milliseconds: 220));

    final prevScore = state.score;
    final collected = engine.clearAndRefill(matches);
    collected.forEach((gem, count) {
      state.recordMatch(List.filled(count, gem), isChain: isChain);
    });
    final gained = state.score - prevScore;

    // Show floating score popup at match center
    if (gained > 0 && matches.isNotEmpty) {
      final midPos = matches[matches.length ~/ 2];
      _showScoreAt(gained, midPos, isCombo: isChain);
    }

    setState(() => matchedCells = {});
    await Future.delayed(const Duration(milliseconds: 280));

    final next = engine.findMatches();
    if (next.isNotEmpty) {
      AudioService.instance.playMatch(big: true);
      await _processMatches(next, isChain: true);
    }
  }

  // ── Special effect trigger ──────────────────────────────────────────────────

  void _triggerSpecialEffect(SpecialType type, Pos pos) {
    final tileSize = 44.0; // approximate
    final center = Offset(
      pos.c * tileSize + tileSize / 2,
      pos.r * tileSize + tileSize / 2,
    );
    setState(() => _activeEffect = (type: type, center: center));
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _activeEffect = null);
    });
  }

  // ── Score popup ─────────────────────────────────────────────────────────────

  void _showScoreAt(int score, Pos pos, {bool isCombo = false}) {
    final tileSize = 44.0;
    final offset = Offset(pos.c * tileSize + 50, pos.r * tileSize + 130);
    _popupKey.currentState?.show(score, offset, isCombo: isCombo);
  }

  void _showBanner(String msg) {
    setState(() => _specialBanner = msg);
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _specialBanner = null);
    });
  }

  void _checkEnd() {
    if (state.levelComplete) {
      HapticFeedback.vibrate();
      AudioService.instance.playWin();
      if (state.currentLevel < kLevels.length) {
        state.currentLevel = widget.levelIndex + 2;
        if (state.currentLevel > kLevels.length) state.currentLevel = kLevels.length;
      }
      setState(() { showResult = true; didWin = true; });
      return;
    }
    if (state.outOfMoves) {
      HapticFeedback.mediumImpact();
      AudioService.instance.playFail();
      setState(() { showResult = true; didWin = false; });
      return;
    }
    if (!engine.hasAnyValidMove()) {
      engine = BoardEngine(rows: level.rows, cols: level.cols, gemTypes: level.gemTypes);
      setState(() {});
    }
  }

  void _retry() {
    setState(() {
      showResult = false;
      engine = BoardEngine(rows: level.rows, cols: level.cols, gemTypes: level.gemTypes);
      state.startLevel(level);
      busy = false;
      _specialBanner = null;
    });
  }

  void _nextLevel() {
    final nextIndex = widget.levelIndex + 1;
    if (nextIndex >= kLevels.length) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, __, ___) =>
          GameScreen(levelIndex: nextIndex, session: state),
      transitionsBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 300),
    ));
  }

  void _watchAd() {
    setState(() {
      showResult = false;
      state.movesLeft = 5;
      busy = false;
    });
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {

    return ScorePopupManager(
      key: _popupKey,
      child: Scaffold(
        body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFC0CB), Color(0xFFFFF0F5), Color(0xFFFFD6E7)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  ScoreBar(
                    score: state.score,
                    movesLeft: state.movesLeft,
                    lives: state.lives,
                    scoreGoal: level.scoreGoal,
                    onBack: () => Navigator.of(context).pop(),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                    child: Row(
                      children: [
                        Text('LEVEL ${level.number}',
                          style: const TextStyle(color: Color(0xFFBB3377), fontSize: 12,
                              letterSpacing: 2, fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Text(
                          level.number <= 10 ? '⭐ EASY'
                              : level.number <= 30 ? '⭐⭐ MEDIUM' : '⭐⭐⭐ HARD',
                          style: const TextStyle(color: Color(0xFFDD88AA), fontSize: 11),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: TargetPanel(targets: state.targets, collected: state.collected),
                  ),

                  const SizedBox(height: 6),

                  // Special power-up legend
                  _SpecialLegend(),

                  const SizedBox(height: 4),

                  Expanded(
                    child: LayoutBuilder(
                      builder: (ctx, box) {
                        // Exact fit calculation:
                        // GemGrid has 6px padding each side → 12px total
                        // GemTile has EdgeInsets.all(size*0.04) → size*0.08 per tile
                        // box.maxWidth = cols * size * 1.08 + 12
                        final cellSize = (box.maxWidth - 12) / (level.cols * 1.08);
                        return Center(
                          child: AnimatedBuilder(
                            animation: _shakeAnim,
                            builder: (_, child) => Transform.translate(
                              offset: Offset(_shakeAnim.value, 0),
                              child: child,
                            ),
                            child: GemGrid(
                              engine: engine,
                              matchedCells: matchedCells,
                              onSwap: onDragSwap,
                              busy: busy,
                              cellSize: cellSize,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      busy ? '✨ Processing...' : 'Drag a candy to swap!',
                      style: const TextStyle(color: Color(0xFFDD88AA), fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),

              // Special visual effect overlay
              if (_activeEffect != null)
                Positioned.fill(
                  child: SpecialEffectOverlay(
                    key: ValueKey(_activeEffect!.type.name),
                    type: _activeEffect!.type,
                    center: _activeEffect!.center,
                    boardSize: MediaQuery.of(context).size,
                    onDone: () => setState(() => _activeEffect = null),
                  ),
                ),

              // Special banner
              if (_specialBanner != null)
                Positioned(
                  top: 110, left: 16, right: 16,
                  child: _SpecialBanner(message: _specialBanner!),
                ),

              // Confetti burst on win
              if (showResult && didWin)
                const Positioned.fill(child: ConfettiLayer()),

              // Result overlay
              if (showResult)
                ResultOverlay(
                  isWin: didWin,
                  score: state.score,
                  stars: level.starsForScore(state.score),
                  onNext: _nextLevel,
                  onRetry: _retry,
                  onWatchAd: didWin ? null : _watchAd,
                ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

// ── Special Legend Widget ─────────────────────────────────────────────────────

class _SpecialLegend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final specials = [
      (SpecialType.rocketH, '4-row'),
      (SpecialType.rainbow, '5-line'),
      (SpecialType.lightning, 'L-shape'),
      (SpecialType.meteor, 'T-shape'),
      (SpecialType.disco, '6+ line'),
      (SpecialType.magicHeart, '2×2 ♥'),
    ];
    return SizedBox(
      height: 28,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: specials.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final s = specials[i];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.15), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(s.$1.label, style: const TextStyle(fontSize: 12)),
                const SizedBox(width: 3),
                Text(s.$2, style: const TextStyle(color: Colors.white54, fontSize: 9)),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Special Banner ─────────────────────────────────────────────────────────────

class _SpecialBanner extends StatelessWidget {
  final String message;
  const _SpecialBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFFFF2D78)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.6),
            blurRadius: 18,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
