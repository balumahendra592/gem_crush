import 'package:flutter/material.dart';
import '../models/gem_type.dart';
import 'candy_painter.dart';

class TargetPanel extends StatelessWidget {
  final Map<GemType, int> targets;
  final Map<GemType, int> collected;

  const TargetPanel({required this.targets, required this.collected, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1A0540).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.35), width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: targets.entries.map((e) {
          final done = (collected[e.key] ?? 0);
          final needed = e.value;
          final complete = done >= needed;
          return _TargetItem(
            type: e.key,
            collected: done,
            needed: needed,
            complete: complete,
          );
        }).toList(),
      ),
    );
  }
}

class _TargetItem extends StatelessWidget {
  final GemType type;
  final int collected;
  final int needed;
  final bool complete;

  const _TargetItem({
    required this.type,
    required this.collected,
    required this.needed,
    required this.complete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 38,
                height: 38,
                child: CustomPaint(painter: CandyPainter(type: type)),
              ),
              if (complete)
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.check, color: Color(0xFF00FF88), size: 22),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            complete ? '✓' : '$collected/$needed',
            style: TextStyle(
              color: complete ? const Color(0xFF00FF88) : Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
