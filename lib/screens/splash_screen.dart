import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/mascot.dart';
import '../widgets/ui_primitives.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onDone;
  const SplashScreen({super.key, required this.onDone});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _bounce;
  late final AnimationController _spin;
  Timer? _doneTimer;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
    _spin = AnimationController(vsync: this, duration: const Duration(seconds: 60))..repeat();
    _doneTimer = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _doneTimer?.cancel();
    _bounce.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mascot = context.watch<AppState>().mascot;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFD89A), Color(0xFFFFB07A), Color(0xFFFF8B6A)],
          stops: [0, 0.5, 1],
        ),
      ),
      child: Stack(
        children: [
          const FloatBg(palette: [Color(0xFFFFEE99), Colors.white, Color(0xFFFFD89A), Color(0xFFFFC07A)]),
          // Sun rays in top right.
          Positioned(
            top: 80,
            right: -100,
            child: AnimatedBuilder(
              animation: _spin,
              builder: (context, _) {
                return Transform.rotate(
                  angle: _spin.value * 2 * math.pi,
                  child: CustomPaint(
                    size: const Size(280, 280),
                    painter: _SunRaysPainter(),
                  ),
                );
              },
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _bounce,
                  builder: (context, _) {
                    final t = math.sin(_bounce.value * math.pi * 2);
                    return Transform.translate(
                      offset: Offset(0, -6 * t),
                      child: Mascot(kind: mascot, size: 170, mood: MascotMood.cheer, floatAnim: false),
                    );
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  'HAFALAN',
                  style: AppFonts.display(
                    size: 38,
                    weight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1,
                    shadows: const [
                      Shadow(color: Color(0xFFC8470B), offset: Offset(0, 4)),
                      Shadow(color: Color(0x26000000), offset: Offset(0, 6), blurRadius: 18),
                    ],
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -8),
                  child: Text(
                    'JUZ AMMA',
                    style: AppFonts.display(
                      size: 52,
                      weight: FontWeight.w800,
                      color: AppColors.yellow,
                      letterSpacing: 1,
                      shadows: const [
                        Shadow(color: Color(0xFFC8470B), offset: Offset(0, 4)),
                        Shadow(color: Color(0x33000000), offset: Offset(0, 6), blurRadius: 18),
                      ],
                    ),
                  ),
                ),
                Text(
                  'untuk anak sholeh & sholehah',
                  style: AppFonts.body(size: 14, color: Colors.white, weight: FontWeight.w700, letterSpacing: 0.5),
                ),
              ],
            ),
          ),
          // Loader at bottom.
          Positioned(
            left: 0,
            right: 0,
            bottom: 36,
            child: Column(
              children: [
                SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 4,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    backgroundColor: Colors.white.withValues(alpha: 0.4),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Menyiapkan keajaiban...',
                  style: AppFonts.body(size: 12, color: Colors.white.withValues(alpha: 0.85), weight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SunRaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0x99FFE099)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final c = Offset(size.width / 2, size.height / 2);
    for (var i = 0; i < 12; i++) {
      final a = i * 30 * math.pi / 180;
      final end = Offset(c.dx + 0.45 * size.width * math.cos(a), c.dy + 0.45 * size.width * math.sin(a));
      canvas.drawLine(c, end, p);
    }
  }

  @override
  bool shouldRepaint(covariant _SunRaysPainter old) => false;
}
