import 'package:flutter/material.dart';
import '../data/levels.dart';
import '../models/game_state.dart';
import 'game_screen.dart';

class LevelMapScreen extends StatefulWidget {
  const LevelMapScreen({super.key});

  @override
  State<LevelMapScreen> createState() => _LevelMapScreenState();
}

class _LevelMapScreenState extends State<LevelMapScreen> {
  // Session state shared across this screen — in RAM only
  final GameState _session = GameState();
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2D0A6B), Color(0xFF0D0221), Color(0xFF1A0540)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'LEVELS',
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 3),
                    ),
                    const Spacer(),
                    Row(
                      children: List.generate(
                        _session.lives,
                        (_) => const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 2),
                          child: Icon(Icons.favorite, color: Color(0xFFFF2D78), size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Level grid
              Expanded(
                child: GridView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: kLevels.length,
                  itemBuilder: (context, i) {
                    final level = kLevels[i];
                    final isCurrent = _session.currentLevel == level.number;
                    final isUnlocked = level.number <= _session.currentLevel;
                    return _LevelNode(
                      level: level.number,
                      isUnlocked: isUnlocked,
                      isCurrent: isCurrent,
                      onTap: isUnlocked
                          ? () async {
                              await Navigator.of(context).push(
                                PageRouteBuilder(
                                  pageBuilder: (_, __, ___) => GameScreen(
                                    levelIndex: i,
                                    session: _session,
                                  ),
                                  transitionsBuilder: (_, anim, __, child) =>
                                      FadeTransition(opacity: anim, child: child),
                                  transitionDuration: const Duration(milliseconds: 300),
                                ),
                              );
                              setState(() {});
                            }
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelNode extends StatelessWidget {
  final int level;
  final bool isUnlocked;
  final bool isCurrent;
  final VoidCallback? onTap;

  const _LevelNode({
    required this.level,
    required this.isUnlocked,
    required this.isCurrent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color textColor;

    if (isCurrent) {
      bg = const Color(0xFF7C3AED);
      border = const Color(0xFFFFD700);
      textColor = Colors.white;
    } else if (isUnlocked) {
      bg = const Color(0xFF2D0A6B);
      border = const Color(0xFF7C3AED);
      textColor = Colors.white;
    } else {
      bg = Colors.white.withValues(alpha: 0.05);
      border = Colors.white.withValues(alpha: 0.1);
      textColor = Colors.white30;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border, width: isCurrent ? 2.5 : 1.5),
          boxShadow: isCurrent
              ? [BoxShadow(color: const Color(0xFF7C3AED).withValues(alpha: 0.6), blurRadius: 16, spreadRadius: 2)]
              : isUnlocked
                  ? [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 6)]
                  : [],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!isUnlocked)
                  const Icon(Icons.lock_outline, color: Colors.white24, size: 18)
                else
                  Text(
                    '$level',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
              ],
            ),
            if (isCurrent)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  width: 8, height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFD700),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
