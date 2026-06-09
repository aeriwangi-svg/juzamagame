import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/mascot.dart';
import '../../widgets/ui_primitives.dart';

class MemoryHijaiyahScreen extends StatefulWidget {
  const MemoryHijaiyahScreen({super.key});

  @override
  State<MemoryHijaiyahScreen> createState() => _MemoryHijaiyahScreenState();
}

class _Card {
  final int id;
  final String letter;
  const _Card(this.id, this.letter);
}

class _MemoryHijaiyahScreenState extends State<MemoryHijaiyahScreen> {
  static const _letters = ['ا', 'ب', 'ت', 'ث', 'ج', 'ح'];
  late List<_Card> _cards;
  List<int> _flipped = [];
  List<int> _matched = [];
  int _moves = 0;
  bool _busy = false;
  bool _rewardGranted = false;

  @override
  void initState() {
    super.initState();
    _cards = _build();
  }

  List<_Card> _build() {
    final pairs = <_Card>[];
    for (var i = 0; i < _letters.length; i++) {
      pairs.add(_Card(i * 2, _letters[i]));
      pairs.add(_Card(i * 2 + 1, _letters[i]));
    }
    pairs.shuffle(math.Random());
    return pairs;
  }

  Future<void> _onTap(int i) async {
    if (_busy) return;
    if (_flipped.contains(i) || _matched.contains(i)) return;
    if (_flipped.length == 2) return;
    setState(() => _flipped = [..._flipped, i]);
    if (_flipped.length == 2) {
      setState(() => _moves++);
      _busy = true;
      if (_cards[_flipped[0]].letter == _cards[_flipped[1]].letter) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (!mounted) return;
        setState(() {
          _matched = [..._matched, ..._flipped];
          _flipped = [];
        });
      } else {
        await Future.delayed(const Duration(milliseconds: 900));
        if (!mounted) return;
        setState(() => _flipped = []);
      }
      _busy = false;
      if (_matched.length == _cards.length && !_rewardGranted) {
        _rewardGranted = true;
        if (mounted) {
          final state = context.read<AppState>();
          state.grantReward(xpDelta: 25, coinsDelta: 10);
          state.incrementGamesPlayed();
        }
      }
    }
  }

  void _reset() {
    setState(() {
      _cards = _build();
      _flipped = [];
      _matched = [];
      _moves = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final won = _matched.length == _cards.length;
    final mascot = context.watch<AppState>().mascot;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFD3DD), AppColors.pink],
          ),
        ),
        child: Stack(
          children: [
            Confetti(active: won, pieces: 70),
            const FloatBg(palette: [Colors.white, Color(0xFFFFE3CC), AppColors.yellow, AppColors.orange]),
            SafeArea(
              child: ListView(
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
                              Text('🎴 Memory Hijaiyah',
                                  style: AppFonts.display(size: 18, weight: FontWeight.w800, color: Colors.white)),
                            ],
                          ),
                        ),
                        Pill(label: '$_moves gerakan', bg: Colors.white.withValues(alpha: 0.3), color: Colors.white),
                      ],
                    ),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
                      child: Text('Cocokkan pasangan huruf yang sama!',
                          style: AppFonts.body(
                            size: 13,
                            weight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.95),
                          )),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      children: List.generate(_cards.length, (i) {
                        final c = _cards[i];
                        final open = _flipped.contains(i) || _matched.contains(i);
                        final isMatched = _matched.contains(i);
                        return GestureDetector(
                          onTap: () => _onTap(i),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: open
                                  ? null
                                  : const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [AppColors.purple, AppColors.purpleDeep],
                                    ),
                              color: open
                                  ? (isMatched ? AppColors.green : Colors.white)
                                  : null,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: open
                                  ? const [BoxShadow(color: Color(0x263D2C1E), offset: Offset(0, 5))]
                                  : const [BoxShadow(color: Color(0xFF432A6A), offset: Offset(0, 5))],
                            ),
                            alignment: Alignment.center,
                            child: open
                                ? Text(c.letter,
                                    style: AppFonts.arabic(
                                      size: 38,
                                      color: isMatched ? Colors.white : AppColors.ink,
                                    ))
                                : Text('★',
                                    style: AppFonts.display(
                                      size: 28,
                                      color: Colors.white.withValues(alpha: 0.5),
                                    )),
                          ),
                        );
                      }),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Mascot(kind: mascot, size: 70),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)],
                              ),
                              child: Text(
                                won
                                    ? 'MasyaAllah! Hebat! 🌟'
                                    : _matched.isNotEmpty
                                        ? 'Bagus! ${_matched.length ~/ 2} pasangan!'
                                        : 'Ingat-ingat letaknya ya!',
                                style: AppFonts.display(size: 13, weight: FontWeight.w800),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (won)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                      child: ChunkyBtn(
                        fullWidth: true,
                        size: ChunkySize.lg,
                        color: AppColors.yellow,
                        deep: const Color(0xFFB07B00),
                        label: '🔁 Main Lagi',
                        onTap: _reset,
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
