import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/gem_type.dart';

class CandyPainter extends CustomPainter {
  final GemType type;
  final bool isSelected;

  const CandyPainter({required this.type, this.isSelected = false});

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case GemType.heart:
        _paintHeart(canvas, size,
          main: const Color(0xFFDD0022),
          light: const Color(0xFFFF5566),
          dark: const Color(0xFF880011));
      case GemType.lollipop:
        _paintLollipop(canvas, size);
      case GemType.chocoBall:
        _paintChocoBall(canvas, size);
      case GemType.gem:
        _paintGem(canvas, size);
    }

    if (isSelected) {
      _paintSelectionRing(canvas, size);
    }
  }

  // ── Heart Chocolate ─────────────────────────────────────────────────────────
  void _paintHeart(Canvas canvas, Size size, {
    required Color main,
    required Color light,
    required Color dark,
  }) {
    final cx = size.width / 2;
    final cy = size.height / 2 + size.height * 0.04;
    final r  = size.width * 0.42;

    final heart = _heartPath(cx, cy, r);

    // Drop shadow
    canvas.drawPath(
      _heartPath(cx + 1.5, cy + 2.5, r),
      Paint()..color = dark.withValues(alpha: 0.45),
    );

    // Main body gradient
    canvas.drawPath(
      heart,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.4),
          radius: 0.85,
          colors: [light, main, dark],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
    );

    // Chocolate "sheen" lines — subtle diagonal streaks
    final sheenPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..strokeWidth = size.width * 0.045
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.save();
    canvas.clipPath(heart);
    for (int i = -2; i <= 3; i++) {
      final x = cx + i * size.width * 0.22;
      canvas.drawLine(Offset(x - size.width * 0.3, cy - r * 1.2),
                      Offset(x + size.width * 0.1, cy + r * 0.8), sheenPaint);
    }
    canvas.restore();

    // Top-left gloss blob
    canvas.save();
    canvas.clipPath(heart);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - r * 0.3, cy - r * 0.52),
        width:  r * 0.75,
        height: r * 0.38,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.48),
    );
    canvas.restore();

    // Border
    canvas.drawPath(
      heart,
      Paint()
        ..color = dark.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  Path _heartPath(double cx, double cy, double r) {
    final path = Path();
    // Start at bottom tip
    path.moveTo(cx, cy + r * 0.88);
    // Left side
    path.cubicTo(
      cx - r * 0.55, cy + r * 0.50,
      cx - r * 1.05, cy + r * 0.05,
      cx - r * 0.70, cy - r * 0.40,
    );
    // Left bump top
    path.cubicTo(
      cx - r * 0.40, cy - r * 0.85,
      cx - r * 0.02, cy - r * 0.60,
      cx,            cy - r * 0.25,
    );
    // Right bump top
    path.cubicTo(
      cx + r * 0.02, cy - r * 0.60,
      cx + r * 0.40, cy - r * 0.85,
      cx + r * 0.70, cy - r * 0.40,
    );
    // Right side
    path.cubicTo(
      cx + r * 1.05, cy + r * 0.05,
      cx + r * 0.55, cy + r * 0.50,
      cx,            cy + r * 0.88,
    );
    return path..close();
  }

  // ── Swirl Lollipop ──────────────────────────────────────────────────────────
  void _paintLollipop(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final popR = size.width * 0.37;
    final cy = popR + size.height * 0.06;

    // Stick
    canvas.drawLine(Offset(cx, cy + popR - 3), Offset(cx, size.height - 2),
      Paint()
        ..color = const Color(0xFFD2A679)
        ..strokeWidth = size.width * 0.09
        ..strokeCap = StrokeCap.round);
    canvas.drawLine(
      Offset(cx - size.width * 0.016, cy + popR - 3),
      Offset(cx - size.width * 0.016, size.height - 2),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.32)
        ..strokeWidth = size.width * 0.026
        ..strokeCap = StrokeCap.round);

    // Pop shadow
    canvas.drawCircle(Offset(cx + 1.5, cy + 2), popR,
      Paint()..color = const Color(0xFF990044).withValues(alpha: 0.45));

    // Pop base
    canvas.drawCircle(Offset(cx, cy), popR,
      Paint()..color = const Color(0xFFFF2D78));

    // Swirl stripes
    final swirlPaint = Paint()..color = Colors.white.withValues(alpha: 0.88);
    for (int i = 0; i < 4; i++) {
      if (i.isEven) {
        final startAngle = (i / 4) * math.pi * 2 - math.pi / 2;
        const sweep = math.pi / 4;
        final p = Path()
          ..moveTo(cx, cy)
          ..arcTo(Rect.fromCircle(center: Offset(cx, cy), radius: popR),
                  startAngle, sweep, false)
          ..close();
        canvas.drawPath(p, swirlPaint);
      }
    }

    // Inner circle
    canvas.drawCircle(Offset(cx, cy), popR * 0.52,
      Paint()..color = const Color(0xFFFF69B4));

    // Teal accent arc
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: popR * 0.38),
      -math.pi * 0.6, math.pi * 1.2, false,
      Paint()
        ..color = const Color(0xFF00E5FF).withValues(alpha: 0.85)
        ..strokeWidth = size.width * 0.055
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round);

    // Centre dot
    canvas.drawCircle(Offset(cx, cy), popR * 0.11,
      Paint()..color = Colors.white.withValues(alpha: 0.95));

    // Border
    canvas.drawCircle(Offset(cx, cy), popR,
      Paint()
        ..color = const Color(0xFFCC0055).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);

    // Gloss crescent
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx - popR * 0.22, cy - popR * 0.28), radius: popR * 0.42),
      -math.pi * 0.8, math.pi * 0.65, false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.065
        ..strokeCap = StrokeCap.round);
  }

  // ── Round Chocolate Truffle ─────────────────────────────────────────────────
  void _paintChocoBall(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r  = size.width * 0.40;

    // Outer glow (warm chocolate)
    canvas.drawCircle(Offset(cx, cy), r * 1.12,
      Paint()
        ..color = const Color(0xFF8B4513).withValues(alpha: 0.20)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));

    // Shadow
    canvas.drawCircle(Offset(cx + 1.5, cy + 2.5), r,
      Paint()..color = const Color(0xFF1A0800).withValues(alpha: 0.50));

    // Main sphere gradient — dark rich chocolate
    canvas.drawCircle(Offset(cx, cy), r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.40),
          radius: 0.90,
          colors: [
            Color(0xFFB5651D),
            Color(0xFF6B3000),
            Color(0xFF2C1100),
          ],
          stops: [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)));

    // Gold caramel drizzle lines
    final drizzle = Paint()
      ..color = const Color(0xFFFFCC66).withValues(alpha: 0.70)
      ..strokeWidth = size.width * 0.038
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r)));
    canvas.drawLine(Offset(cx - r * 0.4, cy - r * 0.6), Offset(cx + r * 0.5, cy + r * 0.3), drizzle);
    canvas.drawLine(Offset(cx - r * 0.6, cy + r * 0.0), Offset(cx + r * 0.2, cy + r * 0.9), drizzle);
    canvas.restore();

    // Sphere highlight — white gloss spot top-left
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - r * 0.28, cy - r * 0.32),
        width:  r * 0.58,
        height: r * 0.34,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.55));

    // Tiny secondary highlight
    canvas.drawCircle(Offset(cx - r * 0.40, cy - r * 0.45), r * 0.10,
      Paint()..color = Colors.white.withValues(alpha: 0.80));

    // Rim
    canvas.drawCircle(Offset(cx, cy), r,
      Paint()
        ..color = const Color(0xFF1A0800).withValues(alpha: 0.40)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);
  }

  // ── Faceted Crystal Gem ─────────────────────────────────────────────────────
  void _paintGem(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r  = size.width * 0.42;

    // Outer glow
    canvas.drawCircle(Offset(cx, cy), r * 1.15,
      Paint()
        ..color = const Color(0xFF00CCFF).withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));

    // Shadow
    canvas.drawPath(_gemPath(cx + 2, cy + 2.5, r),
      Paint()..color = const Color(0xFF003366).withValues(alpha: 0.45));

    // Main gem body — faceted octagon-ish
    final gemP = _gemPath(cx, cy, r);
    canvas.drawPath(gemP,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFAAEEFF),
            Color(0xFF00BBFF),
            Color(0xFF0044AA),
          ],
          stops: [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)));

    // Interior facet lines
    canvas.save();
    canvas.clipPath(gemP);
    final facetPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Vertical centre line
    canvas.drawLine(Offset(cx, cy - r), Offset(cx, cy + r), facetPaint);
    // Horizontal centre line
    canvas.drawLine(Offset(cx - r, cy), Offset(cx + r, cy), facetPaint);
    // Diagonal facets
    canvas.drawLine(Offset(cx - r * 0.7, cy - r), Offset(cx, cy + r), facetPaint);
    canvas.drawLine(Offset(cx + r * 0.7, cy - r), Offset(cx, cy + r), facetPaint);
    // Upper inner facet
    canvas.drawLine(Offset(cx - r * 0.55, cy - r * 0.45), Offset(cx + r * 0.55, cy - r * 0.45), facetPaint);

    // Dark lower facets for depth
    final darkFacet = Paint()
      ..color = const Color(0xFF003399).withValues(alpha: 0.35)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx - r * 0.5, cy), Offset(cx, cy + r), darkFacet);
    canvas.drawLine(Offset(cx + r * 0.5, cy), Offset(cx, cy + r), darkFacet);
    canvas.restore();

    // Top gloss overlay
    canvas.drawPath(gemP,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [Colors.white.withValues(alpha: 0.45), Colors.transparent],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)));

    // Border
    canvas.drawPath(gemP,
      Paint()
        ..color = const Color(0xFF002299).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);

    // Sparkle tips
    _sparkle4(canvas, cx, cy - r * 0.92, size.width * 0.09);
    _sparkle4(canvas, cx + r * 0.65, cy - r * 0.65, size.width * 0.06);
  }

  // Gem shape — cut-corner octagon (classic gem silhouette)
  Path _gemPath(double cx, double cy, double r) {
    final cut = r * 0.38; // corner cut amount
    final path = Path();
    path.moveTo(cx - cut, cy - r);         // top-left
    path.lineTo(cx + cut, cy - r);         // top-right
    path.lineTo(cx + r,   cy - cut);       // right-top
    path.lineTo(cx + r,   cy + cut * 0.4); // right-bottom
    path.lineTo(cx,       cy + r);         // bottom point
    path.lineTo(cx - r,   cy + cut * 0.4); // left-bottom
    path.lineTo(cx - r,   cy - cut);       // left-top
    return path..close();
  }

  void _sparkle4(Canvas canvas, double x, double y, double r) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.95);
    for (int i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      final path = Path()
        ..moveTo(x, y)
        ..lineTo(x + math.cos(a) * r, y + math.sin(a) * r)
        ..lineTo(x + math.cos(a + math.pi / 4) * r * 0.28,
                 y + math.sin(a + math.pi / 4) * r * 0.28)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  // ── Selection ring ──────────────────────────────────────────────────────────
  void _paintSelectionRing(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(1, 1, size.width - 2, size.height - 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.width * 0.22)),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.width * 0.22)),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
  }

  @override
  bool shouldRepaint(CandyPainter old) =>
      old.type != type || old.isSelected != isSelected;
}
