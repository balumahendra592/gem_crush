import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/special_type.dart';

class SpecialEffectOverlay extends StatefulWidget {
  final SpecialType type;
  final Offset center;
  final Size boardSize;
  final VoidCallback onDone;

  const SpecialEffectOverlay({
    required this.type,
    required this.center,
    required this.boardSize,
    required this.onDone,
    super.key,
  });

  @override
  State<SpecialEffectOverlay> createState() => _SpecialEffectOverlayState();
}

class _SpecialEffectOverlayState extends State<SpecialEffectOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: _duration)..forward();
    _ctrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Duration get _duration {
    switch (widget.type) {
      case SpecialType.disco:     return const Duration(milliseconds: 900);
      case SpecialType.rocketH:   return const Duration(milliseconds: 600);
      case SpecialType.rocketV:   return const Duration(milliseconds: 600);
      case SpecialType.lightning: return const Duration(milliseconds: 700);
      case SpecialType.meteor:    return const Duration(milliseconds: 750);
      default:                    return const Duration(milliseconds: 800);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => IgnorePointer(
        child: CustomPaint(
          painter: _EffectPainter(
            type: widget.type,
            center: widget.center,
            t: _ctrl.value,
            boardSize: widget.boardSize,
          ),
          size: widget.boardSize,
        ),
      ),
    );
  }
}

class _EffectPainter extends CustomPainter {
  final SpecialType type;
  final Offset center;
  final double t;
  final Size boardSize;

  const _EffectPainter({
    required this.type,
    required this.center,
    required this.t,
    required this.boardSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case SpecialType.rainbow:    _paintRainbowBurst(canvas, size);
      case SpecialType.disco:      _paintDiscoBurst(canvas, size);
      case SpecialType.rocketH:    _paintRocketStreak(canvas, size, horizontal: true);
      case SpecialType.rocketV:    _paintRocketStreak(canvas, size, horizontal: false);
      case SpecialType.lightning:  _paintLightningBolt(canvas, size);
      case SpecialType.meteor:     _paintMeteorShockwave(canvas, size);
      case SpecialType.magicHeart: _paintHeartBurst(canvas, size);
    }
  }

  // ── Rainbow radial burst ────────────────────────────────────────────────────
  void _paintRainbowBurst(Canvas canvas, Size size) {
    final r = t * boardSize.width * 0.7;
    final opacity = (1.0 - t).clamp(0.0, 1.0);
    const colors = [
      Color(0xFFFF0000), Color(0xFFFF8800), Color(0xFFFFFF00),
      Color(0xFF00FF00), Color(0xFF0088FF), Color(0xFF8800FF), Color(0xFFFF0000),
    ];
    final strokeW = (1.0 - t) * 28 + 4;
    for (int i = 0; i < 3; i++) {
      final ri = r * (1.0 - i * 0.18);
      if (ri <= 0) continue;
      canvas.drawCircle(
        center,
        ri,
        Paint()
          ..shader = SweepGradient(colors: colors).createShader(
              Rect.fromCircle(center: center, radius: ri))
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeW * (1.0 - i * 0.25)
          ..color = Colors.white.withValues(alpha: opacity * (1.0 - i * 0.3)),
      );
    }
    // Starburst lines
    for (int i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final len = r * 0.9;
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: opacity * 0.8)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        center + Offset(math.cos(a) * r * 0.2, math.sin(a) * r * 0.2),
        center + Offset(math.cos(a) * len, math.sin(a) * len),
        paint,
      );
    }
  }

  // ── Disco full-screen color flash ───────────────────────────────────────────
  void _paintDiscoBurst(Canvas canvas, Size size) {
    final opacity = t < 0.3 ? t / 0.3 : (1.0 - t) / 0.7;
    const stripeColors = [
      Color(0xFFFF3399), Color(0xFF33FFCC), Color(0xFF3366FF),
      Color(0xFFFFCC00), Color(0xFFFF66FF), Color(0xFF66FF33),
    ];
    final stripeW = size.width / stripeColors.length;
    for (int i = 0; i < stripeColors.length; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * stripeW, 0, stripeW, size.height),
        Paint()..color = stripeColors[i].withValues(alpha: (opacity * 0.45).clamp(0, 1)),
      );
    }
    // Radial from activation point
    canvas.drawCircle(center, t * boardSize.width * 0.9,
      Paint()
        ..color = Colors.white.withValues(alpha: ((0.6 - t) * 0.8).clamp(0, 1))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18,
    );
  }

  // ── Rocket streak ──────────────────────────────────────────────────────────
  void _paintRocketStreak(Canvas canvas, Size size, {required bool horizontal}) {
    final opacity = (1.0 - t).clamp(0.0, 1.0);
    final streakLen = t * (horizontal ? size.width : size.height) * 1.1;
    const color = Color(0xFFFF6600);
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (horizontal) {
      for (int i = 0; i < 4; i++) {
        final w = (20.0 - i * 4) * opacity;
        if (w <= 0) continue;
        paint
          ..color = (i == 0 ? Colors.white : color).withValues(alpha: opacity * (1.0 - i * 0.2))
          ..strokeWidth = w;
        canvas.drawLine(
          Offset(center.dx - streakLen / 2, center.dy),
          Offset(center.dx + streakLen / 2, center.dy),
          paint,
        );
      }
      // Sparkles along the line
      final rng = math.Random(7);
      for (int i = 0; i < 12; i++) {
        final x = center.dx - streakLen / 2 + rng.nextDouble() * streakLen;
        final y = center.dy + (rng.nextDouble() - 0.5) * 40 * opacity;
        canvas.drawCircle(Offset(x, y), 4 * opacity, Paint()..color = Colors.yellow.withValues(alpha: opacity * 0.9));
      }
    } else {
      for (int i = 0; i < 4; i++) {
        final w = (20.0 - i * 4) * opacity;
        if (w <= 0) continue;
        paint
          ..color = (i == 0 ? Colors.white : color).withValues(alpha: opacity * (1.0 - i * 0.2))
          ..strokeWidth = w;
        canvas.drawLine(
          Offset(center.dx, center.dy - streakLen / 2),
          Offset(center.dx, center.dy + streakLen / 2),
          paint,
        );
      }
      final rng = math.Random(13);
      for (int i = 0; i < 12; i++) {
        final x = center.dx + (rng.nextDouble() - 0.5) * 40 * opacity;
        final y = center.dy - streakLen / 2 + rng.nextDouble() * streakLen;
        canvas.drawCircle(Offset(x, y), 4 * opacity, Paint()..color = Colors.yellow.withValues(alpha: opacity * 0.9));
      }
    }
  }

  // ── Lightning bolt zap ─────────────────────────────────────────────────────
  void _paintLightningBolt(Canvas canvas, Size size) {
    final opacity = (1.0 - t).clamp(0.0, 1.0);
    // Electric glow
    canvas.drawCircle(center, t * 80,
      Paint()
        ..color = const Color(0xFFFFEE00).withValues(alpha: (opacity * 0.6).clamp(0, 1))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18));

    // Branching bolts
    final rng = math.Random(42);
    final boltPaint = Paint()
      ..color = const Color(0xFFFFFF88).withValues(alpha: opacity)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final branches = 6;
    for (int i = 0; i < branches; i++) {
      final angle = i * math.pi * 2 / branches + t * math.pi;
      final len = (60 + rng.nextDouble() * 60) * t;
      _drawBolt(canvas, center, angle, len, boltPaint, rng, 2);
    }

    // White flash ring
    canvas.drawCircle(center, t * 55,
      Paint()
        ..color = Colors.white.withValues(alpha: (opacity * 0.7).clamp(0, 1))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6);
  }

  void _drawBolt(Canvas canvas, Offset start, double angle, double len, Paint paint, math.Random rng, int depth) {
    if (depth == 0 || len < 8) return;
    final end = start + Offset(math.cos(angle) * len, math.sin(angle) * len);
    final mid = Offset(
      (start.dx + end.dx) / 2 + (rng.nextDouble() - 0.5) * len * 0.5,
      (start.dy + end.dy) / 2 + (rng.nextDouble() - 0.5) * len * 0.5,
    );
    canvas.drawLine(start, mid, paint);
    canvas.drawLine(mid, end, paint);
    if (rng.nextDouble() > 0.5) {
      _drawBolt(canvas, mid, angle + 0.8 + rng.nextDouble() * 0.4, len * 0.45, paint..strokeWidth = paint.strokeWidth * 0.7, rng, depth - 1);
    }
  }

  // ── Meteor shockwave ring ──────────────────────────────────────────────────
  void _paintMeteorShockwave(Canvas canvas, Size size) {
    for (int i = 0; i < 3; i++) {
      final progress = (t - i * 0.2).clamp(0.0, 1.0);
      if (progress <= 0) continue;
      final r = progress * boardSize.width * 0.65;
      final opacity = (1.0 - progress).clamp(0.0, 1.0);
      final colors = [const Color(0xFFFF8800), const Color(0xFFFF4400), const Color(0xFFFF0000)];
      canvas.drawCircle(center, r,
        Paint()
          ..color = colors[i].withValues(alpha: (opacity * 0.55).clamp(0, 1))
          ..style = PaintingStyle.stroke
          ..strokeWidth = (16 - i * 4) * opacity);
    }
    // Impact sparks
    for (int i = 0; i < 16; i++) {
      final a = i * math.pi / 8 + t * 2;
      final d = t * 90;
      final x = center.dx + math.cos(a) * d;
      final y = center.dy + math.sin(a) * d;
      canvas.drawCircle(Offset(x, y), (1.0 - t) * 6 + 1,
        Paint()..color = const Color(0xFFFF8800).withValues(alpha: (1.0 - t).clamp(0, 1)));
    }
  }

  // ── Magic heart burst ──────────────────────────────────────────────────────
  void _paintHeartBurst(Canvas canvas, Size size) {
    final rng = math.Random(77);
    for (int i = 0; i < 14; i++) {
      final a = i * math.pi * 2 / 14;
      final d = t * (50 + rng.nextDouble() * 60);
      final s = (1.0 - t * 0.6) * (12 + rng.nextDouble() * 8);
      final opacity = (1.0 - t).clamp(0.0, 1.0);
      final x = center.dx + math.cos(a) * d;
      final y = center.dy + math.sin(a) * d - t * 20;
      _drawSmallHeart(canvas, Offset(x, y), s, opacity);
    }
    // Glow
    canvas.drawCircle(center, t * 70,
      Paint()
        ..color = const Color(0xFFFF69B4).withValues(alpha: ((0.5 - t) * 1.2).clamp(0, 1))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
  }

  void _drawSmallHeart(Canvas canvas, Offset pos, double size, double opacity) {
    final r = size / 2;
    final cx = pos.dx;
    final cy = pos.dy;
    final path = Path()
      ..moveTo(cx, cy + r * 0.88)
      ..cubicTo(cx - r * 0.55, cy + r * 0.50, cx - r * 1.05, cy + r * 0.05, cx - r * 0.70, cy - r * 0.40)
      ..cubicTo(cx - r * 0.40, cy - r * 0.85, cx - r * 0.02, cy - r * 0.60, cx, cy - r * 0.25)
      ..cubicTo(cx + r * 0.02, cy - r * 0.60, cx + r * 0.40, cy - r * 0.85, cx + r * 0.70, cy - r * 0.40)
      ..cubicTo(cx + r * 1.05, cy + r * 0.05, cx + r * 0.55, cy + r * 0.50, cx, cy + r * 0.88)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFFF69B4).withValues(alpha: opacity));
  }

  @override
  bool shouldRepaint(_EffectPainter old) => old.t != t;
}
