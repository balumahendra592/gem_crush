import 'package:flutter/material.dart';

class ScorePopupManager extends StatefulWidget {
  final Widget child;
  const ScorePopupManager({required this.child, super.key});

  static ScorePopupManagerState? of(BuildContext context) =>
      context.findAncestorStateOfType<ScorePopupManagerState>();

  @override
  State<ScorePopupManager> createState() => ScorePopupManagerState();
}

class ScorePopupManagerState extends State<ScorePopupManager> {
  final List<_PopupEntry> _entries = [];
  int _nextId = 0;

  void show(int score, Offset position, {bool isCombo = false}) {
    final id = _nextId++;
    setState(() {
      _entries.add(_PopupEntry(id: id, score: score, position: position, isCombo: isCombo));
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _entries.removeWhere((e) => e.id == id));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        ..._entries.map((e) => _ScorePopup(entry: e, key: ValueKey(e.id))),
      ],
    );
  }
}

class _PopupEntry {
  final int id;
  final int score;
  final Offset position;
  final bool isCombo;
  const _PopupEntry({required this.id, required this.score, required this.position, required this.isCombo});
}

class _ScorePopup extends StatefulWidget {
  final _PopupEntry entry;
  const _ScorePopup({required this.entry, super.key});
  @override
  State<_ScorePopup> createState() => _ScorePopupState();
}

class _ScorePopupState extends State<_ScorePopup> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _y;
  late Animation<double> _opacity;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 850))..forward();
    _y       = Tween(begin: 0.0, end: -70.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _opacity = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 15),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(_ctrl);
    _scale = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.4, end: 1.3).chain(CurveTween(curve: Curves.elasticOut)), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 60),
    ]).animate(_ctrl);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Positioned(
        left: widget.entry.position.dx - 24,
        top: widget.entry.position.dy + _y.value,
        child: Opacity(
          opacity: _opacity.value,
          child: Transform.scale(
            scale: _scale.value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: widget.entry.isCombo
                      ? [const Color(0xFFFF1493), const Color(0xFFFF69B4)]
                      : [const Color(0xFFFF69B4), const Color(0xFFFFAACC)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF69B4).withValues(alpha: 0.6),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Text(
                widget.entry.isCombo ? '🔥 +${widget.entry.score}' : '+${widget.entry.score}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: widget.entry.isCombo ? 16 : 14,
                  fontWeight: FontWeight.w900,
                  shadows: const [Shadow(color: Color(0xFFAA0055), offset: Offset(0, 1), blurRadius: 2)],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
