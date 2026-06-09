import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/mascot.dart';
import '../widgets/ui_primitives.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onDone;
  const OnboardingScreen({super.key, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  int _step = 0;
  late final AnimationController _bounce;
  final _nameCtrl = TextEditingController();
  int _ageInput = 6;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();
  }

  @override
  void dispose() {
    _bounce.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final name = _nameCtrl.text.trim();
    await context.read<AppState>().completeOnboarding(
          name: name.isEmpty ? null : name,
          age: _ageInput,
        );
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final slides = [
      _Slide(
        title: 'Belajar jadi seru!',
        sub: 'Hafal Juz Amma sambil bermain bersama teman barumu.',
        bg: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE3B8), Color(0xFFFFB87A)]),
        art: _bouncyMascot(state.mascot, 200),
      ),
      _Slide(
        title: 'Pilih temanmu',
        sub: 'Mascot ini akan menemanimu menghafal setiap hari.',
        bg: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFFFFD3DD), Color(0xFFFF6F91)]),
        art: _MascotPicker(selected: state.mascot, onPick: state.setMascot),
      ),
      _Slide(
        title: 'Kenalan dulu yuk!',
        sub: 'Siapa namamu dan berapa umurmu?',
        bg: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFFCCEEFF), Color(0xFF5BC8F7)]),
        art: _NameAgeForm(
          controller: _nameCtrl,
          age: _ageInput,
          onAge: (a) => setState(() => _ageInput = a),
        ),
      ),
      _Slide(
        title: 'Dapatkan hadiah',
        sub: 'Selesaikan misi harian, kumpulkan bintang & koin, naik level!',
        bg: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFFD9C9FF), Color(0xFF7B5EA7)]),
        art: const _RewardPreview(),
      ),
    ];
    final s = slides[_step];

    return DecoratedBox(
      decoration: BoxDecoration(gradient: s.bg),
      child: Stack(
        children: [
          const FloatBg(palette: [Color(0xFFFFE099), Colors.white, AppColors.yellow, AppColors.orange]),
          SafeArea(
            child: Column(
              children: [
                // Skip button
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                  child: Row(
                    children: [
                      const Spacer(),
                      GestureDetector(
                        onTap: _finish,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text('Lewati',
                              style: AppFonts.body(size: 13, weight: FontWeight.w800, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(padding: const EdgeInsets.only(bottom: 24), child: s.art),
                        Text(
                          s.title,
                          textAlign: TextAlign.center,
                          style: AppFonts.display(
                            size: 30,
                            weight: FontWeight.w800,
                            color: Colors.white,
                            shadows: const [Shadow(color: Color(0x26000000), offset: Offset(0, 3))],
                          ),
                        ),
                        const SizedBox(height: 10),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: Text(
                            s.sub,
                            textAlign: TextAlign.center,
                            style: AppFonts.body(
                              size: 15,
                              height: 1.45,
                              weight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.95),
                            ),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(slides.length, (i) {
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: i == _step ? 28 : 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: i == _step ? Colors.white : Colors.white.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 18),
                      ChunkyBtn(
                        label: _step < slides.length - 1 ? 'Lanjut' : 'Mulai Belajar',
                        color: AppColors.yellow,
                        deep: const Color(0xFFB07B00),
                        size: ChunkySize.lg,
                        fullWidth: true,
                        onTap: () {
                          if (_step < slides.length - 1) {
                            setState(() => _step++);
                          } else {
                            _finish();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bouncyMascot(MascotKind kind, double size) {
    return AnimatedBuilder(
      animation: _bounce,
      builder: (context, _) {
        final t = math.sin(_bounce.value * math.pi * 2);
        return Transform.translate(
          offset: Offset(0, -8 * t),
          child: Mascot(kind: kind, size: size, mood: MascotMood.cheer, floatAnim: false),
        );
      },
    );
  }
}

class _Slide {
  final String title;
  final String sub;
  final LinearGradient bg;
  final Widget art;
  _Slide({required this.title, required this.sub, required this.bg, required this.art});
}

class _NameAgeForm extends StatelessWidget {
  final TextEditingController controller;
  final int age;
  final ValueChanged<int> onAge;
  const _NameAgeForm({required this.controller, required this.age, required this.onAge});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Color(0x40000000), offset: Offset(0, 12), blurRadius: 28)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Nama', style: AppFonts.body(size: 13, weight: FontWeight.w800, color: AppColors.inkSoft)),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.words,
            maxLength: 18,
            style: AppFonts.display(size: 22, weight: FontWeight.w800),
            decoration: InputDecoration(
              counterText: '',
              hintText: 'Tulis namamu',
              hintStyle: AppFonts.body(size: 14, color: AppColors.inkMuted, weight: FontWeight.w600),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.line, width: 2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.orange, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Umur', style: AppFonts.body(size: 13, weight: FontWeight.w800, color: AppColors.inkSoft)),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _AgePill(value: age, delta: -1, onAge: onAge, icon: '−'),
              const SizedBox(width: 12),
              Container(
                width: 70,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.bgDeep,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text('$age',
                    style: AppFonts.display(size: 28, weight: FontWeight.w800, color: AppColors.ink)),
              ),
              const SizedBox(width: 12),
              _AgePill(value: age, delta: 1, onAge: onAge, icon: '+'),
            ],
          ),
          const SizedBox(height: 4),
          Text('tahun', style: AppFonts.body(size: 12, color: AppColors.inkSoft, weight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _AgePill extends StatelessWidget {
  final int value;
  final int delta;
  final ValueChanged<int> onAge;
  final String icon;
  const _AgePill({required this.value, required this.delta, required this.onAge, required this.icon});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onAge((value + delta).clamp(3, 14)),
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          color: AppColors.orange,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: AppColors.orangeDeep, offset: Offset(0, 3))],
        ),
        alignment: Alignment.center,
        child: Text(icon,
            style: AppFonts.display(size: 26, weight: FontWeight.w800, color: Colors.white, height: 1)),
      ),
    );
  }
}

class _MascotPicker extends StatelessWidget {
  final MascotKind selected;
  final ValueChanged<MascotKind> onPick;
  const _MascotPicker({required this.selected, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: MascotKind.values.map((k) {
          final sel = k == selected;
          return GestureDetector(
            onTap: () => onPick(k),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              transform: Matrix4.translationValues(0, sel ? -2 : 0, 0),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: sel ? Colors.white : Colors.white.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(22),
                boxShadow: sel ? const [BoxShadow(color: Color(0x26000000), offset: Offset(0, 6))] : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Mascot(kind: k, size: 88, floatAnim: false),
                  Text(
                    mascotLabel(k),
                    style: AppFonts.display(
                      size: 13,
                      weight: FontWeight.w800,
                      color: sel ? AppColors.purpleDeep : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _RewardPreview extends StatefulWidget {
  const _RewardPreview();

  @override
  State<_RewardPreview> createState() => _RewardPreviewState();
}

class _RewardPreviewState extends State<_RewardPreview> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = math.sin(_ctrl.value * math.pi * 2);
        return Transform.translate(
          offset: Offset(0, -8 * t),
          child: SizedBox(
            width: 220,
            height: 200,
            child: CustomPaint(painter: _TrophyPainter()),
          ),
        );
      },
    );
  }
}

class _TrophyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 200.0;
    canvas.scale(s, s);
    // base shadow
    canvas.drawOval(Rect.fromCenter(center: const Offset(100, 180), width: 100, height: 12),
        Paint()..color = Colors.black.withValues(alpha: 0.2));
    // base
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(62, 156, 76, 14), const Radius.circular(4)),
        Paint()..color = const Color(0xFF5A3F86));
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(78, 140, 44, 20), const Radius.circular(3)),
        Paint()..color = const Color(0xFF5A3F86));
    // cup body
    final cup = Path()
      ..moveTo(50, 60)
      ..quadraticBezierTo(50, 130, 100, 138)
      ..quadraticBezierTo(150, 130, 150, 60)
      ..close();
    canvas.drawPath(cup, Paint()..color = const Color(0xFFFFC93C));
    canvas.drawPath(
      cup,
      Paint()
        ..color = const Color(0xFFB07B00)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round,
    );
    // cup top
    canvas.drawOval(Rect.fromCenter(center: const Offset(100, 60), width: 100, height: 20),
        Paint()..color = const Color(0xFFFFE39A));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 60), width: 100, height: 20),
      Paint()
        ..color = const Color(0xFFB07B00)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    // star
    final star = Path()
      ..moveTo(100, 78)
      ..lineTo(104, 87)
      ..lineTo(114, 88)
      ..lineTo(107, 94)
      ..lineTo(109, 104)
      ..lineTo(100, 99)
      ..lineTo(91, 104)
      ..lineTo(93, 94)
      ..lineTo(86, 88)
      ..lineTo(96, 87)
      ..close();
    canvas.drawPath(star, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _TrophyPainter old) => false;
}
