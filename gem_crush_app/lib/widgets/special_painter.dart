import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/special_type.dart';

class SpecialPainter extends CustomPainter {
  final SpecialType type;
  final double animValue; // 0.0–1.0 for pulse animation

  const SpecialPainter({required this.type, this.animValue = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case SpecialType.rainbow:   _paintRainbow(canvas, size);
      case SpecialType.disco:     _paintDisco(canvas, size);
      case SpecialType.rocketH:   _paintRocket(canvas, size, horizontal: true);
      case SpecialType.rocketV:   _paintRocket(canvas, size, horizontal: false);
      case SpecialType.lightning: _paintLightning(canvas, size);
      case SpecialType.meteor:    _paintMeteor(canvas, size);
      case SpecialType.magicHeart: _paintMagicHeart(canvas, size);
    }
  }

  // ── Rainbow Bomb ────────────────────────────────────────────────────────────
  void _paintRainbow(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r  = size.width * 0.42;

    // Outer glow
    canvas.drawCircle(Offset(cx, cy), r * 1.18,
      Paint()
        ..shader = const SweepGradient(colors: [
          Color(0xFFFF0000), Color(0xFFFF7700), Color(0xFFFFFF00),
          Color(0xFF00FF00), Color(0xFF0000FF), Color(0xFF8B00FF),
          Color(0xFFFF0000),
        ]).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r * 1.18))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));

    // Shadow
    canvas.drawCircle(Offset(cx + 1.5, cy + 2), r,
      Paint()..color = Colors.black.withValues(alpha: 0.4));

    // Rainbow sphere
    canvas.drawCircle(Offset(cx, cy), r,
      Paint()
        ..shader = SweepGradient(
          transform: GradientRotation(animValue * 2 * math.pi),
          colors: const [
            Color(0xFFFF4444), Color(0xFFFF8800), Color(0xFFFFEE00),
            Color(0xFF44FF44), Color(0xFF4488FF), Color(0xFF8844FF),
            Color(0xFFFF4444),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)));

    // Gloss
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - r * 0.25, cy - r * 0.30),
                      width: r * 0.65, height: r * 0.35),
      Paint()..color = Colors.white.withValues(alpha: 0.50));

    // Border
    canvas.drawCircle(Offset(cx, cy), r,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0);

    // Stars overlay
    _star(canvas, cx - r * 0.3, cy + r * 0.2, size.width * 0.07, Colors.white.withValues(alpha: 0.9));
    _star(canvas, cx + r * 0.35, cy - r * 0.1, size.width * 0.055, Colors.white.withValues(alpha: 0.85));
  }

  // ── Disco Ball ─────────────────────────────────────────────────────────────
  void _paintDisco(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r  = size.width * 0.40;

    // Outer shimmer
    canvas.drawCircle(Offset(cx, cy), r * 1.15,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));

    // Shadow
    canvas.drawCircle(Offset(cx + 1.5, cy + 2), r,
      Paint()..color = Colors.black.withValues(alpha: 0.35));

    // Silver sphere base
    canvas.drawCircle(Offset(cx, cy), r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [Color(0xFFEEEEEE), Color(0xFF888888), Color(0xFF333333)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)));

    // Disco mirror tiles
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r)));
    final tileColors = [
      const Color(0xFFFF3366), const Color(0xFF33FFCC),
      const Color(0xFF3366FF), const Color(0xFFFFCC00),
      const Color(0xFFFF66FF), const Color(0xFF66FF33),
    ];
    const tileSize = 5.0;
    var colorIdx = 0;
    for (double tx = cx - r; tx < cx + r; tx += tileSize * 1.4) {
      for (double ty = cy - r; ty < cy + r; ty += tileSize * 1.4) {
        canvas.drawRect(
          Rect.fromLTWH(tx, ty, tileSize, tileSize),
          Paint()..color = tileColors[colorIdx % tileColors.length].withValues(alpha: 0.65));
        colorIdx++;
      }
    }
    canvas.restore();

    // Grid lines
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r)));
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.20)
      ..strokeWidth = 0.8;
    for (double x = cx - r; x < cx + r; x += tileSize * 1.4) {
      canvas.drawLine(Offset(x, cy - r), Offset(x, cy + r), grid);
    }
    for (double y = cy - r; y < cy + r; y += tileSize * 1.4) {
      canvas.drawLine(Offset(cx - r, y), Offset(cx + r, y), grid);
    }
    canvas.restore();

    // Gloss spot
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - r * 0.22, cy - r * 0.28),
                      width: r * 0.55, height: r * 0.28),
      Paint()..color = Colors.white.withValues(alpha: 0.60));

    // Rim
    canvas.drawCircle(Offset(cx, cy), r,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);

    // Light beams
    final beam = Paint()
      ..color = Colors.white.withValues(alpha: 0.70)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 6; i++) {
      final a = i * math.pi / 3 + animValue * math.pi;
      canvas.drawLine(
        Offset(cx + math.cos(a) * r, cy + math.sin(a) * r),
        Offset(cx + math.cos(a) * r * 1.45, cy + math.sin(a) * r * 1.45),
        beam);
    }
  }

  // ── Rocket Candy ───────────────────────────────────────────────────────────
  void _paintRocket(Canvas canvas, Size size, {required bool horizontal}) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    canvas.save();
    if (!horizontal) {
      canvas.translate(cx, cy);
      canvas.rotate(-math.pi / 2);
      canvas.translate(-cx, -cy);
    }

    final rw = size.width * 0.38;
    final rh = size.height * 0.26;

    // Exhaust glow
    final exhaustPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Colors.transparent, const Color(0xFFFF6600).withValues(alpha: 0.8), Colors.transparent],
      ).createShader(Rect.fromCenter(center: Offset(cx - rw * 0.9, cy), width: rw * 1.2, height: rh * 1.8));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - rw * 0.9, cy), width: rw * 1.2, height: rh * 1.8),
      exhaustPaint);

    // Body shadow
    final bodyRect = Rect.fromCenter(center: Offset(cx + 1.5, cy + 2), width: rw * 2, height: rh * 2);
    canvas.drawRRect(RRect.fromRectAndRadius(bodyRect, Radius.circular(rh)),
      Paint()..color = Colors.black.withValues(alpha: 0.35));

    // Main body — orange-red rocket
    final body = Rect.fromCenter(center: Offset(cx, cy), width: rw * 2, height: rh * 2);
    canvas.drawRRect(RRect.fromRectAndRadius(body, Radius.circular(rh)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFFFF8844), Color(0xFFDD2200), Color(0xFF881100)],
        ).createShader(body));

    // Nose cone
    final nosePath = Path()
      ..moveTo(cx + rw, cy)
      ..cubicTo(cx + rw * 1.2, cy - rh * 0.3, cx + rw * 1.55, cy - rh * 0.1, cx + rw * 1.6, cy)
      ..cubicTo(cx + rw * 1.55, cy + rh * 0.1, cx + rw * 1.2, cy + rh * 0.3, cx + rw, cy)
      ..close();
    canvas.drawPath(nosePath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFFFFCC66), Color(0xFFDD6600)],
        ).createShader(Rect.fromCenter(center: Offset(cx + rw * 1.3, cy), width: rw * 0.6, height: rh * 0.8)));

    // Fins
    final finPaint = Paint()..color = const Color(0xFFAA0000);
    canvas.drawPath(Path()
      ..moveTo(cx - rw * 0.6, cy - rh)
      ..lineTo(cx - rw * 0.8, cy - rh * 1.8)
      ..lineTo(cx - rw * 0.2, cy - rh)
      ..close(), finPaint);
    canvas.drawPath(Path()
      ..moveTo(cx - rw * 0.6, cy + rh)
      ..lineTo(cx - rw * 0.8, cy + rh * 1.8)
      ..lineTo(cx - rw * 0.2, cy + rh)
      ..close(), finPaint);

    // Window
    canvas.drawCircle(Offset(cx + rw * 0.2, cy), rh * 0.42,
      Paint()..color = const Color(0xFF66EEFF));
    canvas.drawCircle(Offset(cx + rw * 0.2, cy), rh * 0.42,
      Paint()
        ..color = const Color(0xFF0033AA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);
    canvas.drawCircle(Offset(cx + rw * 0.08, cy - rh * 0.14), rh * 0.13,
      Paint()..color = Colors.white.withValues(alpha: 0.85));

    // Gloss strip
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(body, Radius.circular(rh)));
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, cy - rh * 0.55), width: rw * 1.6, height: rh * 0.25),
      Paint()..color = Colors.white.withValues(alpha: 0.25));
    canvas.restore();

    // Direction arrows
    final arrowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.90)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 3; i++) {
      final x = cx - rw * 0.65 - i * size.width * 0.055;
      canvas.drawLine(Offset(x, cy - rh * 0.28), Offset(x - size.width * 0.04, cy), arrowPaint);
      canvas.drawLine(Offset(x, cy + rh * 0.28), Offset(x - size.width * 0.04, cy), arrowPaint);
    }

    canvas.restore();
  }

  // ── Lightning Gem ──────────────────────────────────────────────────────────
  void _paintLightning(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r  = size.width * 0.42;

    // Electric glow
    canvas.drawCircle(Offset(cx, cy), r * 1.2,
      Paint()
        ..color = const Color(0xFFFFEE00).withValues(alpha: 0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));

    // Diamond shape
    final diamond = Path()
      ..moveTo(cx, cy - r)
      ..lineTo(cx + r * 0.75, cy)
      ..lineTo(cx, cy + r)
      ..lineTo(cx - r * 0.75, cy)
      ..close();

    // Shadow
    canvas.drawPath(_shiftPath(diamond, 2, 2.5),
      Paint()..color = Colors.black.withValues(alpha: 0.40));

    // Body gradient
    canvas.drawPath(diamond,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFF6644FF), Color(0xFF2200BB), Color(0xFF110066)],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)));

    // Lightning bolt
    final bolt = Path()
      ..moveTo(cx + r * 0.15, cy - r * 0.55)
      ..lineTo(cx - r * 0.08, cy - r * 0.05)
      ..lineTo(cx + r * 0.12, cy - r * 0.05)
      ..lineTo(cx - r * 0.18, cy + r * 0.58)
      ..lineTo(cx + r * 0.10, cy + r * 0.08)
      ..lineTo(cx - r * 0.08, cy + r * 0.08)
      ..lineTo(cx + r * 0.15, cy - r * 0.55)
      ..close();

    // Bolt glow
    canvas.drawPath(bolt,
      Paint()
        ..color = const Color(0xFFFFFF66).withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));

    // Bolt fill
    canvas.drawPath(bolt,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFAA), Color(0xFFFFCC00), Color(0xFFFF8800)],
        ).createShader(Rect.fromCenter(center: Offset(cx, cy), width: r, height: r * 2)));

    // Top gloss
    canvas.drawPath(diamond,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter, end: Alignment.center,
          colors: [Colors.white.withValues(alpha: 0.40), Colors.transparent],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)));

    // Border
    canvas.drawPath(diamond,
      Paint()
        ..color = const Color(0xFF9977FF).withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);

    // Spark dots
    const sparkColor = Color(0xFFFFDD00);
    _spark(canvas, cx - r * 0.60, cy - r * 0.60, size.width * 0.055, sparkColor);
    _spark(canvas, cx + r * 0.55, cy - r * 0.45, size.width * 0.045, sparkColor);
    _spark(canvas, cx + r * 0.48, cy + r * 0.52, size.width * 0.040, sparkColor);
  }

  // ── Meteor Candy ───────────────────────────────────────────────────────────
  void _paintMeteor(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r  = size.width * 0.36;

    // Fire trail
    final trailPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Colors.transparent, const Color(0xFFFF6600).withValues(alpha: 0.6), Colors.transparent],
      ).createShader(Rect.fromCenter(center: Offset(cx - r, cy - r), width: r * 2.5, height: r * 2.5));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - r * 0.85, cy - r * 0.85), width: r * 2.2, height: r * 2.2),
      trailPaint);

    // Jagged rock — irregular polygon
    final rock = _meteorPath(cx, cy, r);

    // Shadow
    canvas.drawPath(_shiftPath(rock, 2, 2.5),
      Paint()..color = Colors.black.withValues(alpha: 0.40));

    // Rock gradient — fiery dark
    canvas.drawPath(rock,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.2, -0.3),
          colors: const [Color(0xFFFF8844), Color(0xFFCC3300), Color(0xFF441100)],
          stops: [0.0, 0.5, 1.0],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)));

    // Crater details
    canvas.save();
    canvas.clipPath(rock);
    final craterPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(Offset(cx - r * 0.20, cy + r * 0.15), r * 0.22, craterPaint);
    canvas.drawCircle(Offset(cx + r * 0.30, cy - r * 0.20), r * 0.15, craterPaint);

    // Glowing cracks
    final crackPaint = Paint()
      ..color = const Color(0xFFFF6600).withValues(alpha: 0.80)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - r * 0.1, cy - r * 0.35), Offset(cx + r * 0.25, cy + r * 0.15), crackPaint);
    canvas.drawLine(Offset(cx + r * 0.15, cy - r * 0.1), Offset(cx - r * 0.20, cy + r * 0.30), crackPaint);
    canvas.restore();

    // Top gloss
    canvas.drawPath(rock,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft, end: Alignment.center,
          colors: [Colors.white.withValues(alpha: 0.30), Colors.transparent],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)));

    // Outline
    canvas.drawPath(rock,
      Paint()
        ..color = const Color(0xFF441100).withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);

    // Fire sparks
    _spark(canvas, cx + r * 0.80, cy - r * 0.70, size.width * 0.07, const Color(0xFFFF8800));
    _spark(canvas, cx + r * 0.55, cy - r * 0.90, size.width * 0.05, const Color(0xFFFFCC00));
    _spark(canvas, cx + r * 1.00, cy - r * 0.35, size.width * 0.04, const Color(0xFFFF4400));
  }

  Path _meteorPath(double cx, double cy, double r) {
    const angles = [0.0, 0.42, 0.88, 1.32, 1.78, 2.24, 2.65, 3.10, 3.52, 3.98, 4.40, 4.85, 5.30, 5.76];
    const radii  = [1.0, 0.82, 0.95, 0.75, 0.90, 0.80, 1.0, 0.85, 0.92, 0.78, 0.96, 0.72, 0.88, 0.94];
    final path = Path();
    for (int i = 0; i < angles.length; i++) {
      final x = cx + math.cos(angles[i]) * r * radii[i];
      final y = cy + math.sin(angles[i]) * r * radii[i];
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    return path..close();
  }

  // ── Magic Heart ────────────────────────────────────────────────────────────
  void _paintMagicHeart(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + size.height * 0.03;
    final r  = size.width * 0.38;

    // Outer magic glow — rainbow
    canvas.drawCircle(Offset(cx, cy), r * 1.22,
      Paint()
        ..shader = SweepGradient(
          colors: const [
            Color(0xFFFF44AA), Color(0xFFAA44FF), Color(0xFF44AAFF),
            Color(0xFFFFFF44), Color(0xFFFF44AA),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r * 1.22))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));

    // Heart shape
    final heart = _heartPath(cx, cy, r);

    // Shadow
    canvas.drawPath(_shiftPath(heart, 2, 2.5),
      Paint()..color = Colors.black.withValues(alpha: 0.35));

    // Gradient fill — golden magic
    canvas.drawPath(heart,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.4),
          colors: const [Color(0xFFFFAAFF), Color(0xFFDD44CC), Color(0xFF880088)],
          stops: [0.0, 0.5, 1.0],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)));

    // Magic shimmer lines inside
    canvas.save();
    canvas.clipPath(heart);
    final shimmer = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = size.width * 0.04
      ..strokeCap = StrokeCap.round;
    for (int i = -3; i <= 3; i++) {
      final x = cx + i * size.width * 0.20;
      canvas.drawLine(Offset(x - size.width * 0.25, cy - r * 1.1),
                      Offset(x + size.width * 0.08, cy + r * 0.9), shimmer);
    }
    canvas.restore();

    // Gloss
    canvas.save();
    canvas.clipPath(heart);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - r * 0.28, cy - r * 0.46),
                      width: r * 0.70, height: r * 0.35),
      Paint()..color = Colors.white.withValues(alpha: 0.50));
    canvas.restore();

    // Border
    canvas.drawPath(heart,
      Paint()
        ..color = const Color(0xFF880088).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);

    // Star sparkles around
    const sparkColor = Color(0xFFFFEE44);
    _star(canvas, cx - r * 0.90, cy - r * 0.72, size.width * 0.08, sparkColor);
    _star(canvas, cx + r * 0.88, cy - r * 0.60, size.width * 0.065, sparkColor);
    _star(canvas, cx, cy - r * 1.08, size.width * 0.07, const Color(0xFFFFAAFF));
    _star(canvas, cx + r * 0.70, cy + r * 0.60, size.width * 0.055, sparkColor);
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  Path _heartPath(double cx, double cy, double r) {
    return Path()
      ..moveTo(cx, cy + r * 0.88)
      ..cubicTo(cx - r * 0.55, cy + r * 0.50, cx - r * 1.05, cy + r * 0.05, cx - r * 0.70, cy - r * 0.40)
      ..cubicTo(cx - r * 0.40, cy - r * 0.85, cx - r * 0.02, cy - r * 0.60, cx, cy - r * 0.25)
      ..cubicTo(cx + r * 0.02, cy - r * 0.60, cx + r * 0.40, cy - r * 0.85, cx + r * 0.70, cy - r * 0.40)
      ..cubicTo(cx + r * 1.05, cy + r * 0.05, cx + r * 0.55, cy + r * 0.50, cx, cy + r * 0.88)
      ..close();
  }

  Path _shiftPath(Path src, double dx, double dy) =>
      src.shift(Offset(dx, dy));

  void _spark(Canvas canvas, double x, double y, double r, Color color) {
    final paint = Paint()..color = color.withValues(alpha: 0.95);
    for (int i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..lineTo(x + math.cos(a) * r, y + math.sin(a) * r)
          ..lineTo(x + math.cos(a + math.pi / 4) * r * 0.28, y + math.sin(a + math.pi / 4) * r * 0.28)
          ..close(),
        paint);
    }
  }

  void _star(Canvas canvas, double x, double y, double r, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = r * 0.35
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(x - r, y), Offset(x + r, y), paint);
    canvas.drawLine(Offset(x, y - r), Offset(x, y + r), paint);
    canvas.drawLine(Offset(x - r * 0.7, y - r * 0.7), Offset(x + r * 0.7, y + r * 0.7), paint);
    canvas.drawLine(Offset(x + r * 0.7, y - r * 0.7), Offset(x - r * 0.7, y + r * 0.7), paint);
  }

  @override
  bool shouldRepaint(SpecialPainter old) =>
      old.type != type || old.animValue != animValue;
}
