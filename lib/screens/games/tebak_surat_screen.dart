import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/mascot.dart';
import '../../widgets/ui_primitives.dart';

class TebakSuratScreen extends StatefulWidget {
  const TebakSuratScreen({super.key});

  @override
  State<TebakSuratScreen> createState() => _TebakSuratScreenState();
}

class _Question {
  final String hint;
  final String answer;
  final List<String> choices;
  const _Question(this.hint, this.answer, this.choices);
}

class _TebakSuratScreenState extends State<TebakSuratScreen> {
  static const _questions = [
    _Question('قُلْ هُوَ ٱللَّهُ أَحَدٌ', 'Al-Ikhlas', ['Al-Ikhlas', 'Al-Kausar', 'Al-Falaq', 'Al-Fatihah']),
    _Question('قُلْ أَعُوذُ بِرَبِّ ٱلْفَلَقِ', 'Al-Falaq', ['An-Nas', 'Al-Falaq', 'Al-Kafirun', 'Al-Masad']),
    _Question('إِنَّآ أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ', 'Al-Kausar', ['Al-Kausar', 'Al-Maun', 'An-Nasr', 'Quraisy']),
  ];

  int _qi = 0;
  String? _pick;
  int _score = 0;
  bool _rewardGranted = false;

  void _choose(String c) async {
    if (_pick != null) return;
    setState(() => _pick = c);
    if (c == _questions[_qi].answer) {
      setState(() => _score++);
    }
    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    setState(() {
      _pick = null;
      _qi++;
    });
    // Grant reward only on the first completion this session.
    if (_qi >= _questions.length && _score >= 2 && !_rewardGranted) {
      _rewardGranted = true;
      final state = context.read<AppState>();
      state.grantReward(xpDelta: 25, coinsDelta: 8);
      state.incrementGamesPlayed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mascot = context.watch<AppState>().mascot;
    final done = _qi >= _questions.length;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD9C9FF), AppColors.purple],
          ),
        ),
        child: Stack(
          children: [
            Confetti(active: done && _score >= 2, pieces: 60),
            const FloatBg(palette: [Colors.white, Color(0xFFE0CCFF), Color(0xFFA88DD9), Color(0xFFFFC993)]),
            SafeArea(
              child: done ? _resultView(mascot) : _quizView(mascot),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultView(MascotKind mascot) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Mascot(kind: mascot, size: 140, mood: MascotMood.cheer),
          const SizedBox(height: 16),
          Text(
            'Skor: $_score/${_questions.length}',
            style: AppFonts.display(
              size: 32,
              weight: FontWeight.w800,
              color: Colors.white,
              shadows: const [Shadow(color: Color(0x33000000), offset: Offset(0, 3))],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _score == _questions.length
                ? 'Sempurna! MasyaAllah 🌟'
                : _score >= 2
                    ? 'Hebat! Lanjutkan!'
                    : 'Belajar lagi ya 💪',
            style: AppFonts.body(
              size: 14,
              weight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.95),
            ),
          ),
          const SizedBox(height: 20),
          Stars(count: 3, filled: _score, size: 40, gap: 8),
          const SizedBox(height: 26),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ChunkyBtn(
                color: AppColors.yellow,
                deep: const Color(0xFFB07B00),
                label: '🔁 Main Lagi',
                onTap: () => setState(() {
                  _qi = 0;
                  _score = 0;
                  _pick = null;
                }),
              ),
              const SizedBox(width: 10),
              ChunkyBtn(
                color: AppColors.orange,
                label: 'Selesai',
                onTap: () => Navigator.maybePop(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quizView(MascotKind mascot) {
    final q = _questions[_qi];
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Row(
            children: [
              IconBtn(
                bg: Colors.white.withValues(alpha: 0.3),
                color: Colors.white,
                onTap: () => Navigator.maybePop(context),
                child: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('MINI GAME',
                        style: AppFonts.body(
                          size: 11,
                          weight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.85),
                          letterSpacing: 1,
                        )),
                    Text('🔍 Tebak Surat',
                        style: AppFonts.display(size: 18, weight: FontWeight.w800, color: Colors.white)),
                  ],
                ),
              ),
              Pill(label: '${_qi + 1}/${_questions.length}', bg: Colors.white.withValues(alpha: 0.3), color: Colors.white),
            ],
          ),
        ),
        // progress
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          child: Row(
            children: List.generate(_questions.length, (i) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  height: 8,
                  decoration: BoxDecoration(
                    color: i < _qi
                        ? AppColors.yellow
                        : i == _qi
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            }),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Center(
            child: Text(
              'Ini ayat pertama dari surat apa?',
              textAlign: TextAlign.center,
              style: AppFonts.body(
                size: 13,
                weight: FontWeight.w700,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 14), blurRadius: 30)],
          ),
          child: Text(
            q.hint,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: AppFonts.arabic(size: 40, height: 1.8),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.6,
            children: q.choices.map((c) {
              final correct = _pick != null && c == q.answer;
              final wrong = _pick == c && c != q.answer;
              final bg = correct
                  ? AppColors.green
                  : wrong
                      ? AppColors.coral
                      : Colors.white;
              final color = correct || wrong ? Colors.white : AppColors.ink;
              final deep = correct
                  ? AppColors.greenDeep
                  : wrong
                      ? const Color(0xFFC8456A)
                      : const Color(0xFFD6BB94);
              return GestureDetector(
                onTap: () => _choose(c),
                child: Container(
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: deep, offset: const Offset(0, 5))],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    c,
                    style: AppFonts.display(size: 15, weight: FontWeight.w800, color: color),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Mascot(kind: mascot, size: 70),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)],
                  ),
                  child: Text(
                    _pick == q.answer
                        ? 'Hebat! 🌟'
                        : _pick != null
                            ? 'Hampir!'
                            : 'Pilih dengan teliti ya...',
                    style: AppFonts.display(size: 13, weight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
