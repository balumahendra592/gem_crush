import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/board_cell.dart';
import '../models/gem_type.dart';
import 'candy_painter.dart';
import 'special_painter.dart';

class GemTile extends StatelessWidget {
  final BoardCell? cell;
  final bool isSelected;
  final double size;
  final bool animate;

  const GemTile({
    required this.cell,
    required this.isSelected,
    required this.size,
    this.animate = false,
    super.key,
  });

  static Widget fromType(GemType type, double size) => CustomPaint(
        painter: CandyPainter(type: type),
        child: SizedBox(width: size, height: size),
      );

  @override
  Widget build(BuildContext context) {
    if (cell == null) return SizedBox(width: size, height: size);

    Widget candy = AnimatedScale(
      scale: isSelected ? 1.18 : 1.0,
      duration: const Duration(milliseconds: 80),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Base candy
          CustomPaint(
            isComplex: true,
            willChange: isSelected,
            painter: CandyPainter(type: cell!.gemType, isSelected: isSelected),
            child: SizedBox(width: size, height: size),
          ),
          // Special overlay
          if (cell!.isSpecial)
            CustomPaint(
              painter: SpecialPainter(type: cell!.special!),
              child: SizedBox(width: size, height: size),
            ),
        ],
      ),
    );

    if (animate) {
      candy = candy
          .animate(key: ValueKey('${cell!.gemType.name}_${cell!.special?.name}_$key'))
          .fadeIn(duration: 180.ms)
          .slideY(begin: -0.35, end: 0, duration: 200.ms, curve: Curves.easeOut);
    }

    return Padding(
      padding: EdgeInsets.all(size * 0.04),
      child: candy,
    );
  }
}
