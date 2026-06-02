import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ResultOverlay extends StatelessWidget {
  final bool isWin;
  final int score;
  final int stars;
  final VoidCallback onNext;
  final VoidCallback onRetry;
  final VoidCallback? onWatchAd;

  const ResultOverlay({
    required this.isWin,
    required this.score,
    required this.stars,
    required this.onNext,
    required this.onRetry,
    this.onWatchAd,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.75),
      child: Center(
        child: _card()
            .animate()
            .scale(
              begin: const Offset(0.4, 0.4),
              end: const Offset(1.0, 1.0),
              duration: 480.ms,
              curve: Curves.elasticOut,
            )
            .fadeIn(duration: 280.ms),
      ),
    );
  }

  Widget _card() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isWin
              ? [const Color(0xFF2D0A6B), const Color(0xFF0D0221)]
              : [const Color(0xFF3D0000), const Color(0xFF0D0221)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isWin ? const Color(0xFFFFD700) : const Color(0xFFFF4444),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: (isWin ? const Color(0xFFFFD700) : const Color(0xFFFF4444))
                .withValues(alpha: 0.40),
            blurRadius: 32,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title
          Text(
            isWin ? '🎉 LEVEL COMPLETE!' : '😢 OUT OF MOVES',
            style: TextStyle(
              color: isWin ? const Color(0xFFFFD700) : const Color(0xFFFF6666),
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
            textAlign: TextAlign.center,
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: -0.3, end: 0, duration: 400.ms),

          const SizedBox(height: 16),

          // Stars — each pops in with elastic bounce
          if (isWin) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final lit = i < stars;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    lit ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: lit ? const Color(0xFFFFD700) : Colors.white24,
                    size: 52,
                  )
                      .animate(delay: (200 + i * 180).ms)
                      .scale(
                        begin: const Offset(0, 0),
                        end: const Offset(1, 1),
                        duration: 400.ms,
                        curve: Curves.elasticOut,
                      )
                      .then()
                      .shimmer(
                        duration: 800.ms,
                        color: lit ? const Color(0xFFFFFFAA) : Colors.transparent,
                      ),
                );
              }),
            ),
            const SizedBox(height: 12),
          ],

          // Score box
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text('SCORE',
                    style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                        letterSpacing: 2)),
                Text(
                  score.toString(),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w900),
                ),
              ],
            ),
          )
              .animate(delay: 300.ms)
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.3, end: 0),

          const SizedBox(height: 24),

          // Buttons
          if (isWin)
            _GlowButton(
              label: 'NEXT LEVEL →',
              color: const Color(0xFF7C3AED),
              onTap: onNext,
            ).animate(delay: 500.ms).fadeIn(duration: 300.ms).slideY(begin: 0.4, end: 0)
          else ...[
            _GlowButton(
              label: '↺  RETRY',
              color: const Color(0xFF1D4ED8),
              onTap: onRetry,
            ),
            if (onWatchAd != null) ...[
              const SizedBox(height: 10),
              _GlowButton(
                label: '📺  WATCH AD → +5 MOVES',
                color: const Color(0xFFD97706),
                onTap: onWatchAd!,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _GlowButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _GlowButton(
      {required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: [color.withValues(alpha: 0.8), color]),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
                color: color.withValues(alpha: 0.5),
                blurRadius: 14,
                offset: const Offset(0, 4))
          ],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2),
        ),
      ),
    );
  }
}
