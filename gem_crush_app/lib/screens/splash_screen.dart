import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/gem_type.dart';
import '../theme/app_theme.dart';
import '../widgets/candy_painter.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 600),
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    const candies = GemType.values;
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFC0CB), AppColors.bgMid, Color(0xFFFFB6C1)],
          ),
        ),
        child: Stack(
          children: [
            // Floating candy decorations
            ...List.generate(candies.length, (i) {
              const positions = [
                Offset(0.07, 0.10), Offset(0.80, 0.16),
                Offset(0.04, 0.58), Offset(0.84, 0.52),
                Offset(0.13, 0.82), Offset(0.76, 0.80),
              ];
              final pos = positions[i % positions.length];
              return Positioned(
                left: size.width * pos.dx,
                top: size.height * pos.dy,
                child: SizedBox(
                  width: 56, height: 56,
                  child: CustomPaint(painter: CandyPainter(type: candies[i])),
                )
                    .animate(delay: (i * 200).ms)
                    .fadeIn(duration: 600.ms)
                    .scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1))
                    .then()
                    .moveY(begin: 0, end: -12, duration: 1400.ms, curve: Curves.easeInOut)
                    .then()
                    .moveY(begin: -12, end: 0, duration: 1400.ms, curve: Curves.easeInOut),
              );
            }),

            // Center content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: GemType.values.take(3).map((t) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: SizedBox(
                        width: 62, height: 62,
                        child: CustomPaint(painter: CandyPainter(type: t)),
                      ).animate()
                        .scale(begin: const Offset(0, 0), end: const Offset(1, 1),
                               delay: (GemType.values.indexOf(t) * 150).ms,
                               duration: 600.ms, curve: Curves.elasticOut),
                    )).toList(),
                  ),

                  const SizedBox(height: 24),

                  Text('GEM', style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 60, fontWeight: FontWeight.w900, height: 0.9, letterSpacing: 6,
                    shadows: [Shadow(color: AppColors.pink.withValues(alpha: 0.5), offset: const Offset(0, 4), blurRadius: 16)],
                  )),
                  ShaderMask(
                    shaderCallback: (b) => const LinearGradient(
                      colors: [AppColors.deepPink, AppColors.pink, AppColors.coral],
                    ).createShader(b),
                    child: const Text('CRUSH', style: TextStyle(
                      color: Colors.white, fontSize: 60, fontWeight: FontWeight.w900, height: 0.9, letterSpacing: 6,
                    )),
                  ),

                  const SizedBox(height: 10),
                  const Text('Match • Crush • Win',
                    style: TextStyle(color: AppColors.textMid, fontSize: 15, letterSpacing: 3)),

                  const SizedBox(height: 48),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Container(
                        width: 10, height: 10,
                        decoration: const BoxDecoration(color: AppColors.pink, shape: BoxShape.circle),
                      )
                          .animate(delay: (900 + i * 200).ms).fadeIn()
                          .then().scale(begin: const Offset(1, 1), end: const Offset(1.6, 1.6), duration: 500.ms)
                          .then().scale(begin: const Offset(1.6, 1.6), end: const Offset(1, 1), duration: 500.ms),
                    )),
                  ),
                ],
              ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0),
            ),
          ],
        ),
      ),
    );
  }
}
