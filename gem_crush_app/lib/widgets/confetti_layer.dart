import 'dart:math' as math;
import 'package:flutter/material.dart';

class ConfettiLayer extends StatefulWidget {
  const ConfettiLayer({super.key});

  @override
  State<ConfettiLayer> createState() => _ConfettiLayerState();
}

class _ConfettiLayerState extends State<ConfettiLayer>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late List<_Piece> _pieces;

  @override
  void initState() {
    super.initState();
    final rng = math.Random();
    _pieces = List.generate(90, (_) => _Piece(rng));
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..forward();
    _ctrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return IgnorePointer(
      child: CustomPaint(
        painter: _ConfettiPainter(_pieces, _ctrl.value, size),
        size: size,
      ),
    );
  }
}

class _Piece {
  final double x;       // 0–1 relative start x
  final double startY;  // -0.2 – 0 (above screen)
  final double speed;   // fall speed
  final double drift;   // horizontal drift
  final double rot;     // initial rotation
  final double rotSpeed;
  final Color color;
  final double size;
  final int shape;      // 0=rect, 1=circle, 2=star

  static const _colors = [
    Color(0xFFFF2D78), Color(0xFFDD0022), Color(0xFF00CCFF),
    Color(0xFFFFD700), Color(0xFF00CC44), Color(0xFF9900FF),
    Color(0xFFFF8800), Color(0xFFFFFFFF),
  ];

  _Piece(math.Random r)
      : x         = r.nextDouble(),
        startY    = -r.nextDouble() * 0.25,
        speed     = 0.55 + r.nextDouble() * 0.45,
        drift     = (r.nextDouble() - 0.5) * 0.12,
        rot       = r.nextDouble() * math.pi * 2,
        rotSpeed  = (r.nextDouble() - 0.5) * 8,
        color     = _colors[r.nextInt(_colors.length)],
        size      = 6 + r.nextDouble() * 8,
        shape     = r.nextInt(3);
}

class _ConfettiPainter extends CustomPainter {
  final List<_Piece> pieces;
  final double t;
  final Size screen;

  _ConfettiPainter(this.pieces, this.t, this.screen);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in pieces) {
      final progress = (t * p.speed).clamp(0.0, 1.0);
      final y = (p.startY + progress * 1.35) * screen.height;
      if (y > screen.height + 20) continue;

      final x = p.x * screen.width + math.sin(progress * math.pi * 3) * p.drift * screen.width;
      final rotation = p.rot + progress * p.rotSpeed;
      final opacity = progress < 0.1
          ? progress / 0.1
          : progress > 0.85
              ? (1.0 - progress) / 0.15
              : 1.0;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);

      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity.clamp(0.0, 1.0));

      switch (p.shape) {
        case 0: // Rectangle
          canvas.drawRect(
            Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.5),
            paint);
        case 1: // Circle
          canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
        case 2: // Star
          _drawStar(canvas, p.size * 0.5, paint);
      }
      canvas.restore();
    }
  }

  void _drawStar(Canvas canvas, double r, Paint paint) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final outer = i * math.pi * 2 / 5 - math.pi / 2;
      final inner = outer + math.pi / 5;
      final ox = math.cos(outer) * r;
      final oy = math.sin(outer) * r;
      final ix = math.cos(inner) * r * 0.4;
      final iy = math.sin(inner) * r * 0.4;
      i == 0 ? path.moveTo(ox, oy) : path.lineTo(ox, oy);
      path.lineTo(ix, iy);
    }
    canvas.drawPath(path..close(), paint);
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
