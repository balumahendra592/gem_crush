import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/gem_type.dart';
import '../widgets/candy_painter.dart';
import 'level_map_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.4,
            colors: [Color(0xFF2D0A6B), Color(0xFF0D0221)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Background floating candies
              ..._buildDecorCandies(context),

              Column(
                children: [
                  const SizedBox(height: 20),

                  // Logo area
                  Column(
                    children: [
                      // 3 candy icons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: GemType.values.take(3).map((t) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: SizedBox(
                              width: 58, height: 58,
                              child: CustomPaint(painter: CandyPainter(type: t)),
                            ).animate().scale(
                              begin: const Offset(0.7, 0.7),
                              end: const Offset(1, 1),
                              delay: (GemType.values.indexOf(t) * 120).ms,
                              duration: 500.ms,
                              curve: Curves.elasticOut,
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 20),

                      // Game title
                      const Text(
                        'GEM',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 56,
                          fontWeight: FontWeight.w900,
                          height: 0.9,
                          letterSpacing: 6,
                          shadows: [
                            Shadow(color: Color(0xFF7C3AED), offset: Offset(0, 6), blurRadius: 24),
                          ],
                        ),
                      ),
                      ShaderMask(
                        shaderCallback: (b) => const LinearGradient(
                          colors: [Color(0xFF00AAFF), Color(0xFF7C3AED), Color(0xFFFF2D78)],
                        ).createShader(b),
                        child: const Text(
                          'CRUSH',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 56,
                            fontWeight: FontWeight.w900,
                            height: 0.9,
                            letterSpacing: 6,
                          ),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0),

                  const SizedBox(height: 12),

                  Text(
                    '50 Levels · Match 3 Candies · Offline',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 13,
                      letterSpacing: 1.5,
                    ),
                  ).animate(delay: 300.ms).fadeIn(),

                  const Spacer(),

                  // PLAY button
                  _PlayButton(onTap: () {
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) => const LevelMapScreen(),
                        transitionsBuilder: (_, anim, __, child) =>
                            FadeTransition(opacity: anim, child: child),
                        transitionDuration: const Duration(milliseconds: 400),
                      ),
                    );
                  }).animate(delay: 400.ms).fadeIn(duration: 600.ms).scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1), curve: Curves.elasticOut),

                  const SizedBox(height: 16),

                  // Bottom row of all 6 candies
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: GemType.values.map((t) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: SizedBox(
                          width: 44, height: 44,
                          child: CustomPaint(painter: CandyPainter(type: t)),
                        ).animate(
                          delay: (GemType.values.indexOf(t) * 100 + 600).ms,
                        ).fadeIn(duration: 400.ms).slideY(begin: 0.5, end: 0),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'Tap PLAY to start your journey!',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.35), fontSize: 12),
                  ).animate(delay: 800.ms).fadeIn(),

                  const SizedBox(height: 24),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildDecorCandies(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final decor = [
      (GemType.chocoBall, 0.05, 0.08),
      (GemType.gem, 0.85, 0.10),
      (GemType.lollipop, 0.02, 0.55),
      (GemType.chocoBall, 0.88, 0.50),
      (GemType.heart, 0.10, 0.88),
      (GemType.heart, 0.82, 0.85),
    ];
    return decor.map((d) {
      return Positioned(
        left: size.width * d.$2,
        top: size.height * d.$3,
        child: Opacity(
          opacity: 0.25,
          child: SizedBox(
            width: 50, height: 50,
            child: CustomPaint(painter: CandyPainter(type: d.$1)),
          ),
        ),
      );
    }).toList();
  }
}

class _PlayButton extends StatefulWidget {
  final VoidCallback onTap;
  const _PlayButton({required this.onTap});

  @override
  State<_PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<_PlayButton> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
    _glow = Tween<double>(begin: 12, end: 28).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glow,
      builder: (_, __) => GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 220,
          height: 64,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF00AAFF), Color(0xFF7C3AED), Color(0xFFFF2D78)],
            ),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C3AED).withValues(alpha: 0.7),
                blurRadius: _glow.value,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'PLAY',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w900,
                letterSpacing: 6,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
