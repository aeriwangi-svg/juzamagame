import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/mascot.dart';
import '../widgets/ui_primitives.dart';

class RewardScreen extends StatefulWidget {
  final String surahName;
  final int xpDelta;
  final int coinsDelta;
  const RewardScreen({
    super.key,
    this.surahName = '',
    this.xpDelta = 20,
    this.coinsDelta = 5,
  });

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> with TickerProviderStateMixin {
  bool _show = false;
  late final AnimationController _bounce;
  late final AnimationController _spin;
  Timer? _confettiTimer;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();
    _spin = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();
    _confettiTimer = Timer(const Duration(milliseconds: 60), () {
      if (mounted) setState(() => _show = true);
    });
  }

  @override
  void dispose() {
    _confettiTimer?.cancel();
    _bounce.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mascot = context.watch<AppState>().mascot;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFD89A), AppColors.orange, AppColors.pink],
            stops: [0, 0.6, 1],
          ),
        ),
        child: Stack(
          children: [
            Confetti(active: _show, pieces: 90),
            const FloatBg(palette: [Color(0xFFFFE099), Colors.white, AppColors.yellow, AppColors.pink]),
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Mascot with starburst
                          SizedBox(
                            width: 230,
                            height: 230,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                AnimatedBuilder(
                                  animation: _spin,
                                  builder: (context, _) => Transform.rotate(
                                    angle: _spin.value * 2 * math.pi,
                                    child: CustomPaint(
                                      size: const Size(220, 220),
                                      painter: _StarburstPainter(),
                                    ),
                                  ),
                                ),
                                AnimatedBuilder(
                                  animation: _bounce,
                                  builder: (context, _) {
                                    final t = math.sin(_bounce.value * math.pi * 2);
                                    return Transform.translate(
                                      offset: Offset(0, -8 * t),
                                      child: Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(color: Color(0x66C8470B), offset: Offset(0, 12)),
                                            BoxShadow(color: Color(0x99FFC93C), blurRadius: 60),
                                          ],
                                        ),
                                        child: Mascot(
                                          kind: mascot,
                                          size: 130,
                                          mood: MascotMood.cheer,
                                          floatAnim: false,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'MasyaAllah!',
                            style: AppFonts.display(
                              size: 36,
                              weight: FontWeight.w800,
                              color: Colors.white,
                              shadows: const [Shadow(color: Color(0xFFC8470B), offset: Offset(0, 4))],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.surahName.isEmpty
                                ? 'Ayat berhasil dihafal 🌟'
                                : 'Surat ${widget.surahName} selesai 🌟',
                            textAlign: TextAlign.center,
                            style: AppFonts.display(
                              size: 18,
                              weight: FontWeight.w800,
                              color: Colors.white.withValues(alpha: 0.95),
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Stars(count: 3, filled: 3, size: 42, gap: 8),
                          const SizedBox(height: 22),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.all(Radius.circular(24)),
                              boxShadow: [BoxShadow(color: Color(0x40C8470B), offset: Offset(0, 8))],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _RewardItem(
                                    icon: '⭐',
                                    value: '+${widget.xpDelta}',
                                    label: 'XP',
                                    color: AppColors.yellow),
                                const SizedBox(width: 18),
                                _RewardItem(
                                    icon: '🪙',
                                    value: '+${widget.coinsDelta}',
                                    label: 'Koin',
                                    color: AppColors.orange),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                    child: Column(
                      children: [
                        ChunkyBtn(
                          fullWidth: true,
                          size: ChunkySize.lg,
                          color: AppColors.yellow,
                          deep: const Color(0xFFB07B00),
                          label: 'Selesai',
                          onTap: () => Navigator.pop(context),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.25),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            alignment: Alignment.center,
                            child: Text('Kembali ke Beranda',
                                style: AppFonts.body(size: 14, weight: FontWeight.w800, color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardItem extends StatelessWidget {
  final String icon;
  final String value;
  final String label;
  final Color color;
  const _RewardItem({required this.icon, required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(icon, style: const TextStyle(fontSize: 26)),
        ),
        const SizedBox(height: 4),
        Text(value, style: AppFonts.display(size: 18, weight: FontWeight.w800)),
        Text(label, style: AppFonts.body(size: 10, weight: FontWeight.w700, color: AppColors.inkSoft)),
      ],
    );
  }
}

class _StarburstPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xCCFFE099);
    final c = Offset(size.width / 2, size.height / 2);
    for (var i = 0; i < 16; i++) {
      final a = i * 22.5 * math.pi / 180;
      final ex = c.dx + 76 * math.cos(a);
      final ey = c.dy + 76 * math.sin(a);
      canvas.save();
      canvas.translate(ex, ey);
      canvas.rotate(a);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 12, height: 28),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _StarburstPainter old) => false;
}
