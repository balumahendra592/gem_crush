import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ScoreBar extends StatelessWidget {
  final int score;
  final int movesLeft;
  final int lives;
  final int scoreGoal;
  final VoidCallback onBack;

  const ScoreBar({
    required this.score,
    required this.movesLeft,
    required this.lives,
    required this.scoreGoal,
    required this.onBack,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFC0CB), AppColors.bgMid],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.pink.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: onBack,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.pink.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border, width: 1.5),
              ),
              child: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark, size: 18),
            ),
          ),
          const SizedBox(width: 10),

          // Score
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('SCORE', style: TextStyle(color: AppColors.textMid, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
                Text(score.toString(),
                  style: const TextStyle(color: AppColors.textDark, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1)),
                const SizedBox(height: 3),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (score / scoreGoal).clamp(0.0, 1.0),
                    backgroundColor: AppColors.pink.withValues(alpha: 0.18),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      score >= scoreGoal ? const Color(0xFF00CC44) : AppColors.deepPink,
                    ),
                    minHeight: 5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          _Pill(
            icon: Icons.swap_horiz_rounded,
            value: movesLeft.toString(),
            label: 'MOVES',
            color: movesLeft <= 5 ? const Color(0xFFCC0000) : AppColors.deepPink,
          ),
          const SizedBox(width: 8),
          _LivesDisplay(lives: lives),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _Pill({required this.icon, required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.50), width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 15),
          Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w900)),
          Text(label, style: TextStyle(color: color.withValues(alpha: 0.7), fontSize: 8, letterSpacing: 1)),
        ],
      ),
    );
  }
}

class _LivesDisplay extends StatelessWidget {
  final int lives;
  const _LivesDisplay({required this.lives});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(5, (i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Icon(
              i < lives ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: i < lives ? AppColors.deepPink : AppColors.border,
              size: 13,
            ),
          )),
        ),
        const SizedBox(height: 2),
        const Text('LIVES', style: TextStyle(color: AppColors.textSoft, fontSize: 8, letterSpacing: 1)),
      ],
    );
  }
}
