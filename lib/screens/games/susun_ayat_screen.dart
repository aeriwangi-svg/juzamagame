import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/ui_primitives.dart';

class SusunAyatScreen extends StatefulWidget {
  const SusunAyatScreen({super.key});

  @override
  State<SusunAyatScreen> createState() => _SusunAyatScreenState();
}

enum _GameState { play, win, lose }

class _SusunAyatScreenState extends State<SusunAyatScreen> {
  static const _target = ['مِن', 'شَرِّ', 'مَا', 'خَلَقَ'];
  static const _meaning = '"Dari kejahatan apa yang Dia ciptakan"';
  late List<String> _pool;
  final List<String> _chosen = [];
  _GameState _state = _GameState.play;
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  bool _rewardGranted = false;

  @override
  void initState() {
    super.initState();
    _pool = _shuffle([..._target, 'وَ', 'إِذَا']);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _elapsed = Duration.zero;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_state != _GameState.play) return;
      setState(() => _elapsed += const Duration(seconds: 1));
    });
  }

  String _formatTime(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<String> _shuffle(List<String> a) {
    final r = math.Random();
    final l = [...a];
    l.shuffle(r);
    return l;
  }

  void _pick(int i) {
    if (_state != _GameState.play) return;
    setState(() {
      _chosen.add(_pool[i]);
      _pool.removeAt(i);
    });
  }

  void _unpick(int i) {
    if (_state != _GameState.play) return;
    setState(() {
      final w = _chosen.removeAt(i);
      _pool.add(w);
    });
  }

  void _check() {
    if (_chosen.length != _target.length) return;
    final ok = List.generate(_target.length, (i) => _chosen[i] == _target[i]).every((x) => x);
    setState(() => _state = ok ? _GameState.win : _GameState.lose);
    if (ok && !_rewardGranted) {
      _rewardGranted = true;
      final state = context.read<AppState>();
      state.grantReward(xpDelta: 30, coinsDelta: 10);
      state.incrementGamesPlayed();
    }
  }

  void _reset() {
    setState(() {
      _pool = _shuffle([..._target, 'وَ', 'إِذَا']);
      _chosen.clear();
      _state = _GameState.play;
    });
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFD89A), AppColors.orange],
          ),
        ),
        child: Stack(
          children: [
            Confetti(active: _state == _GameState.win, pieces: 60),
            const FloatBg(palette: [Colors.white, Color(0xFFFFE099), Color(0xFFFFC993), AppColors.pink]),
            SafeArea(
              child: Column(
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
                              Text('🧩 Susun Ayat',
                                  style: AppFonts.display(size: 18, weight: FontWeight.w800, color: Colors.white)),
                            ],
                          ),
                        ),
                        Pill(label: _formatTime(_elapsed), bg: const Color(0x4DFFFFFF), color: Colors.white, leadingEmoji: '⏱'),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                    child: Column(
                      children: [
                        Text('Urutkan kata-kata berikut menjadi:',
                            textAlign: TextAlign.center,
                            style: AppFonts.body(
                              size: 13,
                              weight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.95),
                              height: 1.4,
                            )),
                        Text(_meaning,
                            textAlign: TextAlign.center,
                            style: AppFonts.display(size: 15, weight: FontWeight.w800, color: Colors.white)),
                      ],
                    ),
                  ),
                  // Answer slots
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    padding: const EdgeInsets.all(18),
                    constraints: const BoxConstraints(minHeight: 100),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 14), blurRadius: 30)],
                    ),
                    child: _chosen.isEmpty
                        ? Center(
                            child: Text('Ketuk kata di bawah untuk menyusun',
                                style: AppFonts.body(
                                    size: 13, weight: FontWeight.w700, color: AppColors.inkMuted)),
                          )
                        : Directionality(
                            textDirection: TextDirection.rtl,
                            child: Wrap(
                              alignment: WrapAlignment.start,
                              spacing: 8,
                              runSpacing: 8,
                              children: List.generate(_chosen.length, (i) {
                                final w = _chosen[i];
                                final bg = _state == _GameState.win
                                    ? AppColors.green
                                    : _state == _GameState.lose && w != _target[i]
                                        ? AppColors.coral
                                        : AppColors.orange;
                                return GestureDetector(
                                  onTap: () => _unpick(i),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: bg,
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: const [
                                        BoxShadow(color: AppColors.orangeDeep, offset: Offset(0, 3))
                                      ],
                                    ),
                                    child: Text(w, style: AppFonts.arabic(size: 26, color: Colors.white)),
                                  ),
                                );
                              }),
                            ),
                          ),
                  ),
                  const Spacer(),
                  // Pool
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(_pool.length, (i) {
                          return GestureDetector(
                            onTap: () => _pick(i),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: const [BoxShadow(color: Color(0x2E3D2C1E), offset: Offset(0, 4))],
                              ),
                              child: Text(_pool[i], style: AppFonts.arabic(size: 26)),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  // Actions
                  Container(
                    color: Colors.white.withValues(alpha: 0.18),
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                    child: Column(
                      children: [
                        if (_state == _GameState.win)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              children: [
                                Text('Benar! 🌟',
                                    style: AppFonts.display(
                                      size: 22,
                                      weight: FontWeight.w800,
                                      color: Colors.white,
                                      shadows: const [Shadow(color: Color(0x33000000), offset: Offset(0, 2))],
                                    )),
                                Text('+30 XP · +10 koin',
                                    style: AppFonts.body(
                                      size: 12,
                                      weight: FontWeight.w700,
                                      color: Colors.white.withValues(alpha: 0.95),
                                    )),
                              ],
                            ),
                          ),
                        if (_state == _GameState.lose)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text('Hampir! Coba lagi ya 💪',
                                style: AppFonts.display(size: 18, weight: FontWeight.w800, color: Colors.white)),
                          ),
                        if (_state == _GameState.play)
                          ChunkyBtn(
                            fullWidth: true,
                            size: ChunkySize.lg,
                            color: AppColors.green,
                            deep: AppColors.greenDeep,
                            label: 'Periksa',
                            onTap: _chosen.length == _target.length ? _check : null,
                          )
                        else
                          Row(
                            children: [
                              Expanded(
                                child: ChunkyBtn(
                                  fullWidth: true,
                                  color: AppColors.purple,
                                  deep: AppColors.purpleDeep,
                                  label: '🔁 Coba Lagi',
                                  onTap: _reset,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ChunkyBtn(
                                  fullWidth: true,
                                  color: AppColors.orange,
                                  label: 'Selesai',
                                  onTap: () => Navigator.maybePop(context),
                                ),
                              ),
                            ],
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
