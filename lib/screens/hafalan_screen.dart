import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/surah_data.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/mascot.dart';
import '../widgets/ui_primitives.dart';
import 'reward_screen.dart';

class HafalanScreen extends StatefulWidget {
  final int surahNo;
  final int startAyat;
  const HafalanScreen({super.key, this.surahNo = 113, this.startAyat = 0});

  @override
  State<HafalanScreen> createState() => _HafalanScreenState();
}

class _HafalanScreenState extends State<HafalanScreen> {
  late final Surah _meta = kJuz30.firstWhere(
    (s) => s.no == widget.surahNo,
    orElse: () => kJuz30.firstWhere((s) => s.no == 113),
  );
  late final FullSurah? _surah = fullSurahByNo(widget.surahNo);
  late int _idx;
  bool _hide = false;
  int _loops = 0;
  bool _playing = true;
  int _w = 0;
  Timer? _timer;

  Ayat? get _ayat {
    final s = _surah;
    if (s == null || s.ayat.isEmpty) return null;
    return s.ayat[_idx];
  }

  @override
  void initState() {
    super.initState();
    final ayatCount = _surah?.ayat.length ?? 0;
    _idx = ayatCount == 0 ? 0 : widget.startAyat.clamp(0, ayatCount - 1);
    if (_surah != null) _tick();
  }

  void _tick() {
    _timer?.cancel();
    if (!_playing) return;
    final ay = _ayat;
    if (ay == null) return;
    _timer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        if (_w < ay.words.length - 1) {
          _w++;
        } else {
          _w = 0;
          _loops++;
        }
      });
      _tick();
    });
  }

  void _next() {
    final surah = _surah;
    if (surah == null) return;
    if (_idx < surah.ayat.length - 1) {
      setState(() {
        _idx++;
        _w = 0;
        _loops = 0;
      });
      context.read<AppState>().setLastPosition(_meta.no, _idx);
      _tick();
    } else {
      // Surah finished — grant reward, mark completion, and open reward screen.
      _timer?.cancel();
      final state = context.read<AppState>();
      state.grantReward(xpDelta: 20, coinsDelta: 5);
      state.markSurahCompleted(_meta.no);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RewardScreen(surahName: _meta.name),
        ),
      ).then((_) {
        if (mounted) Navigator.maybePop(context);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mascot = context.watch<AppState>().mascot;
    final ay = _ayat;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B1840), Color(0xFF2A2560), Color(0xFF5A3F86)],
            stops: [0, 0.6, 1],
          ),
        ),
        child: Stack(
          children: [
            // Stars background
            CustomPaint(
              painter: _StarsPainter(),
              child: const SizedBox.expand(),
            ),
            // Moon
            Positioned(
              top: 70,
              right: 24,
              child: CustomPaint(
                size: const Size(60, 60),
                painter: _MoonPainter(),
              ),
            ),

            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                    child: Row(
                      children: [
                        IconBtn(
                          bg: Colors.white.withValues(alpha: 0.15),
                          color: Colors.white,
                          onTap: () => Navigator.maybePop(context),
                          child: const Icon(Icons.arrow_back),
                        ),
                        Expanded(
                          child: Center(
                            child: Column(
                              children: [
                                Text(
                                  'MODE HAFALAN',
                                  style: AppFonts.body(
                                    size: 11,
                                    weight: FontWeight.w700,
                                    color: Colors.white.withValues(alpha: 0.7),
                                    letterSpacing: 1,
                                  ),
                                ),
                                Text(
                                  ay == null
                                      ? _meta.name
                                      : '${_meta.name} · Ayat ${ay.no}',
                                  style: AppFonts.display(size: 16, weight: FontWeight.w800, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 44),
                      ],
                    ),
                  ),

                  if (ay == null)
                    Expanded(child: _ComingSoon(meta: _meta))
                  else
                    Expanded(child: _hafalanBody(ay, mascot)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hafalanBody(Ayat ay, MascotKind mascot) {
    final surah = _surah!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Progress dots
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(surah.ayat.length, (i) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _idx ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i <= _idx ? AppColors.yellow : Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(999),
                ),
              );
            }),
          ),
        ),

        // Ayat card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: GestureDetector(
            onTap: () => setState(() => _hide = !_hide),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 32),
              constraints: const BoxConstraints(minHeight: 220),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [BoxShadow(color: Color(0x4D000000), offset: Offset(0, 14), blurRadius: 30)],
              ),
              child: _hide
                  ? Column(
                      children: [
                        const Text('👁️', style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 8),
                        Text('Coba ucapkan dari ingatanmu',
                            style: AppFonts.display(
                              size: 16,
                              weight: FontWeight.w800,
                              color: AppColors.purple,
                            )),
                        Text('tap untuk melihat lagi',
                            style: AppFonts.body(
                              size: 12,
                              color: AppColors.inkSoft,
                              weight: FontWeight.w700,
                            )),
                      ],
                    )
                  : Column(
                      children: [
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: List.generate(ay.words.length, (i) {
                              final isAct = i == _w && _playing;
                              return AnimatedScale(
                                scale: isAct ? 1.08 : 1,
                                duration: const Duration(milliseconds: 200),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isAct ? const Color(0xFFFFE3CC) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    ay.words[i].ar,
                                    style: AppFonts.arabic(
                                      size: 42,
                                      color: isAct ? AppColors.orangeDeep : AppColors.ink,
                                      height: 1.9,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(ay.latin,
                            textAlign: TextAlign.center,
                            style: AppFonts.body(
                              size: 13,
                              color: AppColors.purpleDeep,
                              fontStyle: FontStyle.italic,
                              weight: FontWeight.w700,
                            )),
                        const SizedBox(height: 6),
                        Text(ay.id,
                            textAlign: TextAlign.center,
                            style: AppFonts.body(
                              size: 12,
                              color: AppColors.inkSoft,
                              weight: FontWeight.w600,
                              height: 1.4,
                            )),
                      ],
                    ),
            ),
          ),
        ),

        // Loop counter
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Pengulangan:',
                  style: AppFonts.body(
                    size: 13,
                    weight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.75),
                  )),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: const BoxDecoration(
                  color: AppColors.yellow,
                  borderRadius: BorderRadius.all(Radius.circular(999)),
                  boxShadow: [BoxShadow(color: Color(0xFFB07B00), offset: Offset(0, 2))],
                ),
                child: Text(_loops >= 5 ? '5+ / 5' : '$_loops / 5',
                    style: AppFonts.display(
                      size: 14,
                      weight: FontWeight.w800,
                      color: AppColors.orangeDeep,
                    )),
              ),
            ],
          ),
        ),

        // Mascot encouragement
        const Spacer(),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Mascot(kind: mascot, size: 80),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: const BoxDecoration(
                    color: AppColors.yellow,
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                    boxShadow: [BoxShadow(color: Color(0xFFB07B00), offset: Offset(0, 3))],
                  ),
                  child: Text(
                    _loops >= 3 ? 'Hebat! 🌟' : 'Ayo coba lagi 💪',
                    style: AppFonts.display(size: 13, weight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Controls
        Container(
          color: Colors.white.withValues(alpha: 0.08),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() => _playing = !_playing);
                  _tick();
                },
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: const BoxDecoration(
                    color: AppColors.yellow,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Color(0xFFB07B00), offset: Offset(0, 4))],
                  ),
                  alignment: Alignment.center,
                  child: Icon(_playing ? Icons.pause : Icons.play_arrow,
                      color: AppColors.orangeDeep, size: 22),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() {
                    _w = 0;
                    _loops = 0;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: Text('🔁 Ulang',
                        style: AppFonts.body(size: 13, weight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _hide = !_hide),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: Text(_hide ? '👁️ Buka' : '🙈 Tutup',
                        style: AppFonts.body(size: 13, weight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ChunkyBtn(
                color: AppColors.green,
                deep: AppColors.greenDeep,
                leadingEmoji: '✓',
                label: _idx == surah.ayat.length - 1 ? 'Selesai' : 'Lanjut',
                onTap: _next,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ComingSoon extends StatelessWidget {
  final Surah meta;
  const _ComingSoon({required this.meta});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🌙', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 14),
            Text(
              '${meta.name} segera hadir',
              textAlign: TextAlign.center,
              style: AppFonts.display(size: 22, weight: FontWeight.w800, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'Mode hafalan untuk surat ini sedang disiapkan. '
              'Sementara, coba mode hafalan Al-Falaq, ya!',
              textAlign: TextAlign.center,
              style: AppFonts.body(
                size: 13,
                weight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.85),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            ChunkyBtn(
              color: AppColors.yellow,
              deep: const Color(0xFFB07B00),
              label: 'Kembali',
              onTap: () => Navigator.maybePop(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _StarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 40; i++) {
      final x = (i * 37) % 100 / 100 * size.width;
      final y = (i * 53) % 70 / 100 * size.height;
      final rad = 1.5 + (i % 4);
      final opacity = 0.4 + (i % 5) * 0.1;
      canvas.drawCircle(
        Offset(x, y),
        rad,
        Paint()..color = Colors.white.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarsPainter old) => false;
}

class _MoonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.saveLayer(bounds, Paint());
    // Full moon
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      22,
      Paint()..color = const Color(0xFFFFE9A8),
    );
    // Cut out a circle to form a crescent — uses dstOut so the
    // background gradient shows through cleanly instead of a solid color.
    canvas.drawCircle(
      Offset(size.width / 2 + 8, size.height / 2 - 8),
      20,
      Paint()..blendMode = BlendMode.dstOut,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MoonPainter old) => false;
}
