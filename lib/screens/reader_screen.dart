import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/surah_data.dart';
import '../services/quran_audio.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/mascot.dart';
import '../widgets/ui_primitives.dart';
import 'hafalan_screen.dart';

class ReaderScreen extends StatefulWidget {
  final int surahNo;
  const ReaderScreen({super.key, this.surahNo = 113});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late final Surah _meta = kJuz30.firstWhere(
    (s) => s.no == widget.surahNo,
    orElse: () => kJuz30.firstWhere((s) => s.no == 113),
  );
  late final FullSurah? _surah = fullSurahByNo(widget.surahNo);

  bool _showArab = true;
  bool _showLatin = true;
  bool _showId = true;
  bool _showTajwid = true;

  // Speed cycles between these values; persisted in AudioController.
  static const _speeds = [1.0, 0.75, 0.5];

  // Download UI state. Per (reciter, surah) since switching reciter changes the
  // cached-count picture; we re-check whenever those change.
  int _cachedCount = 0;
  bool _downloading = false;
  int _dlDone = 0;
  int _dlTotal = 0;
  Reciter? _lastCheckedReciter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshCachedCount();
      // Track that this surah has been opened (drives "Sahabat Quran" badge).
      if (_surah != null) {
        context.read<AppState>().markSurahOpened(_meta.no);
      }
    });
  }

  Future<void> _refreshCachedCount() async {
    final surah = _surah;
    if (surah == null || !mounted) return;
    final audio = context.read<AudioController>();
    final ayatNos = surah.ayat.map((a) => a.no).toList();
    final n = await audio.cachedCount(_meta.no, ayatNos);
    if (!mounted) return;
    setState(() {
      _cachedCount = n;
      _lastCheckedReciter = audio.reciter;
    });
  }

  Future<void> _downloadSurah() async {
    final surah = _surah;
    if (surah == null || _downloading) return;
    final audio = context.read<AudioController>();
    final messenger = ScaffoldMessenger.maybeOf(context);
    final ayatNos = surah.ayat.map((a) => a.no).toList();
    setState(() {
      _downloading = true;
      _dlDone = 0;
      _dlTotal = ayatNos.length;
    });
    try {
      await audio.downloadSurah(
        _meta.no,
        ayatNos,
        onProgress: (done, total) {
          if (!mounted) return;
          setState(() {
            _dlDone = done;
            _dlTotal = total;
          });
        },
      );
    } catch (_) {
      messenger?.showSnackBar(
        const SnackBar(content: Text('Gagal mengunduh audio. Cek koneksi internet.')),
      );
    } finally {
      if (mounted) {
        setState(() => _downloading = false);
        await _refreshCachedCount();
        // Tell user if not everything got cached (partial failure case).
        if (_cachedCount < ayatNos.length && _cachedCount > 0) {
          messenger?.showSnackBar(
            SnackBar(content: Text('Sebagian audio belum tersimpan ($_cachedCount/${ayatNos.length}). Coba unduh lagi nanti.')),
          );
        }
      }
    }
  }

  Future<void> _deleteSurahCache() async {
    final surah = _surah;
    if (surah == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus audio?', style: AppFonts.display(size: 18, weight: FontWeight.w800)),
        content: Text(
          'Audio surat ${_meta.name} (qari ${context.read<AudioController>().reciter.short}) akan dihapus dari penyimpanan.',
          style: AppFonts.body(size: 13, weight: FontWeight.w600),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.coral)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final audio = context.read<AudioController>();
    final ayatNos = surah.ayat.map((a) => a.no).toList();
    await audio.deleteSurahCache(_meta.no, ayatNos);
    await _refreshCachedCount();
  }

  void _playAyat(int i, {bool continueAll = false}) {
    final surah = _surah;
    if (surah == null) return;
    final audio = context.read<AudioController>();
    final messenger = ScaffoldMessenger.maybeOf(context);
    audio
        .playAyat(
      _meta.no,
      surah.ayat[i].no,
      continueUntilAyat: continueAll ? surah.ayat.last.no : null,
    )
        .catchError((_) {
      messenger?.showSnackBar(
        const SnackBar(
          content: Text('Gagal memutar audio. Cek koneksi atau unduh dulu untuk offline.'),
        ),
      );
    });
  }

  void _stop() {
    context.read<AudioController>().stop();
  }

  void _cycleSpeed() {
    final audio = context.read<AudioController>();
    final idx = _speeds.indexWhere((s) => (s - audio.speed).abs() < 0.01);
    final next = _speeds[(idx + 1) % _speeds.length];
    audio.setSpeed(next);
  }

  void _cycleRepeat() {
    final audio = context.read<AudioController>();
    final idx = kRepeatChoices.indexOf(audio.repeatCount);
    final next = kRepeatChoices[(idx + 1) % kRepeatChoices.length];
    audio.setRepeatCount(next);
  }

  String _speedLabel(double s) =>
      s == s.roundToDouble() ? '${s.toInt()}x' : '${s}x';

  Color? _tajColor(String? t) {
    if (!_showTajwid || t == null) return null;
    return switch (t) {
      'g' => AppColors.tajGhunnah,
      'm' => AppColors.tajMadd,
      'q' => AppColors.tajQalqalah,
      'i' => AppColors.tajIdgham,
      'k' => AppColors.tajIkhfa,
      _ => null,
    };
  }

  int _ayatIndexFromNo(int ayatNo) {
    final surah = _surah;
    if (surah == null) return -1;
    for (var i = 0; i < surah.ayat.length; i++) {
      if (surah.ayat[i].no == ayatNo) return i;
    }
    return -1;
  }

  @override
  Widget build(BuildContext context) {
    final mascot = context.watch<AppState>().mascot;
    final audio = context.watch<AudioController>();

    // Refresh cached count when reciter changes so the download pill stays accurate.
    if (_lastCheckedReciter != null && _lastCheckedReciter != audio.reciter) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _refreshCachedCount();
      });
    }

    final activeAyatIdx = (audio.currentSurah == _meta.no)
        ? _ayatIndexFromNo(audio.currentAyat ?? -1)
        : -1;
    final isPlaying = audio.isPlaying && activeAyatIdx >= 0;
    final activeWord = (isPlaying && _surah != null && activeAyatIdx >= 0)
        ? (audio.progress * _surah.ayat[activeAyatIdx].words.length)
            .floor()
            .clamp(0, _surah.ayat[activeAyatIdx].words.length - 1)
        : -1;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.zero,
            children: [
              // Hero header
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.orange, Color(0xFFFFB87A)],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          children: [
                            IconBtn(
                              bg: Colors.white.withValues(alpha: 0.25),
                              color: Colors.white,
                              onTap: () => Navigator.maybePop(context),
                              child: const Icon(Icons.arrow_back),
                            ),
                            const Spacer(),
                          ],
                        ),
                      ),
                      Text(
                        'SURAT KE-${_meta.no} · ${surahOrigin(_meta.no)}',
                        style: AppFonts.body(
                          size: 11,
                          weight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.85),
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        _meta.name,
                        style: AppFonts.display(
                          size: 28,
                          weight: FontWeight.w800,
                          color: Colors.white,
                          shadows: const [Shadow(color: Color(0x26000000), offset: Offset(0, 2))],
                        ),
                      ),
                      Text(_meta.arabic, style: AppFonts.arabic(size: 42, color: Colors.white, height: 1)),
                      const SizedBox(height: 4),
                      Text(
                        '${_meta.meaning} · ${_meta.ayatCount} ayat',
                        style: AppFonts.body(
                          size: 13,
                          weight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Mascot bubble
              Transform.translate(
                offset: const Offset(0, -22),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      MascotAvatar(kind: mascot, size: 56, bg: Colors.white, ring: AppColors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)],
                          ),
                          child: Text(
                            _surah != null
                                ? 'Tekan ▶ pada ayat untuk mendengar bacaannya 🎧'
                                : 'Surat ini segera hadir, ya! Sementara coba Al-Falaq 🌟',
                            style: AppFonts.body(size: 12, weight: FontWeight.w700, height: 1.3),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_surah == null)
                _ComingSoonBlock(meta: _meta)
              else
                ..._readerBody(audio: audio, activeAyatIdx: activeAyatIdx, activeWord: activeWord, isPlaying: isPlaying),

              const SizedBox(height: 80),
            ],
          ),

          // Audio mini-player
          if (isPlaying && _surah != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: _MiniPlayer(
                surahName: _meta.name,
                ayatNo: _surah.ayat[activeAyatIdx].no,
                reciterShort: audio.reciter.short,
                progress: audio.progress,
                currentRepeat: audio.currentRepeat,
                totalRepeat: audio.repeatCount,
                onPause: _stop,
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _readerBody({
    required AudioController audio,
    required int activeAyatIdx,
    required int activeWord,
    required bool isPlaying,
  }) {
    final surah = _surah!;
    return [
      // Toggles
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _ToggleChip(label: 'Arab', on: _showArab, onTap: () => setState(() => _showArab = !_showArab)),
            _ToggleChip(
                label: 'Tajwid', on: _showTajwid, onTap: () => setState(() => _showTajwid = !_showTajwid)),
            _ToggleChip(label: 'Latin', on: _showLatin, onTap: () => setState(() => _showLatin = !_showLatin)),
            _ToggleChip(label: 'Arti', on: _showId, onTap: () => setState(() => _showId = !_showId)),
            GestureDetector(
              onTap: _cycleSpeed,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 3))],
                ),
                child: Text(_speedLabel(audio.speed),
                    style: AppFonts.body(size: 12, weight: FontWeight.w800, color: AppColors.purpleDeep)),
              ),
            ),
            _RepeatChip(count: audio.repeatCount, onTap: _cycleRepeat),
            _ReciterChip(current: audio.reciter, onPick: (r) => audio.setReciter(r)),
          ],
        ),
      ),

      // Offline download card
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
        child: _DownloadCard(
          total: surah.ayat.length,
          cached: _cachedCount,
          downloading: _downloading,
          dlDone: _dlDone,
          dlTotal: _dlTotal,
          reciterShort: audio.reciter.short,
          onDownload: _downloadSurah,
          onDelete: _deleteSurahCache,
        ),
      ),

      // Putar Semua
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
        child: ChunkyBtn(
          fullWidth: true,
          color: AppColors.orange,
          deep: AppColors.orangeDeep,
          leadingEmoji: '🎧',
          label: 'Putar Semua Ayat',
          onTap: () => _playAyat(0, continueAll: true),
        ),
      ),

      // Bismillah
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 8),
        child: Column(
          children: [
            Text(
              'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
              textDirection: TextDirection.rtl,
              style: AppFonts.arabic(size: 30, height: 1.6),
            ),
            const SizedBox(height: 4),
            Text('Dengan nama Allah Yang Maha Pengasih, Maha Penyayang',
                style: AppFonts.body(size: 12, color: AppColors.inkSoft, weight: FontWeight.w700)),
          ],
        ),
      ),

      // Ayat list
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
        child: Column(
          children: List.generate(surah.ayat.length, (i) {
            final ay = surah.ayat[i];
            final active = activeAyatIdx == i && isPlaying;
            final loading = audio.isLoadingAyat(_meta.no, ay.no);
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _AyatCard(
                ay: ay,
                idx: i,
                active: active,
                loading: loading,
                activeWord: active ? activeWord : -1,
                showArab: _showArab,
                showLatin: _showLatin,
                showId: _showId,
                showTajwid: _showTajwid,
                tajwidColor: _tajColor,
                onPlay: () => _playAyat(i),
                onStop: _stop,
                onHafal: () {
                  context.read<AppState>().setLastPosition(_meta.no, i);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HafalanScreen(surahNo: _meta.no, startAyat: i),
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ),

      Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
        child: ChunkyBtn(
          fullWidth: true,
          size: ChunkySize.lg,
          color: AppColors.purple,
          deep: AppColors.purpleDeep,
          leadingEmoji: '🎯',
          label: 'Mulai Hafalan',
          onTap: () {
            context.read<AppState>().setLastPosition(_meta.no, 0);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => HafalanScreen(surahNo: _meta.no),
              ),
            );
          },
        ),
      ),
    ];
  }
}

class _MiniPlayer extends StatelessWidget {
  final String surahName;
  final int ayatNo;
  final String reciterShort;
  final double progress;
  final int currentRepeat;
  final int totalRepeat;
  final VoidCallback onPause;

  const _MiniPlayer({
    required this.surahName,
    required this.ayatNo,
    required this.reciterShort,
    required this.progress,
    required this.currentRepeat,
    required this.totalRepeat,
    required this.onPause,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x403D2C1E), offset: Offset(0, 8), blurRadius: 24)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const Text('🎧', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      totalRepeat > 1
                          ? 'ULANG $currentRepeat/$totalRepeat · $reciterShort'
                          : 'SEDANG DIPUTAR · $reciterShort',
                      style: AppFonts.body(
                        size: 11,
                        weight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                    Text('$surahName · Ayat $ayatNo',
                        style: AppFonts.display(size: 14, weight: FontWeight.w800, color: Colors.white)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onPause,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: const Icon(Icons.stop, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress > 0 ? progress : null,
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.15),
              valueColor: const AlwaysStoppedAnimation(AppColors.orange),
            ),
          ),
        ],
      ),
    );
  }
}

class _RepeatChip extends StatelessWidget {
  final int count;
  final VoidCallback onTap;
  const _RepeatChip({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = count > 1;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.purple : Colors.white,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: active ? AppColors.purpleDeep : const Color(0x1A3D2C1E),
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.repeat,
                size: 14, color: active ? Colors.white : AppColors.purpleDeep),
            const SizedBox(width: 6),
            Text(
              '${count}x',
              style: AppFonts.body(
                size: 12,
                weight: FontWeight.w800,
                color: active ? Colors.white : AppColors.purpleDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReciterChip extends StatelessWidget {
  final Reciter current;
  final ValueChanged<Reciter> onPick;
  const _ReciterChip({required this.current, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<Reciter>(
      initialValue: current,
      onSelected: onPick,
      tooltip: 'Pilih qari',
      itemBuilder: (_) => [
        for (final r in Reciter.values)
          PopupMenuItem(
            value: r,
            child: Row(
              children: [
                Icon(
                  r == current ? Icons.check_circle : Icons.circle_outlined,
                  size: 16,
                  color: r == current ? AppColors.orange : AppColors.inkSoft,
                ),
                const SizedBox(width: 8),
                Text(r.label, style: AppFonts.body(size: 13, weight: FontWeight.w700)),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 3))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.mic, size: 14, color: AppColors.purpleDeep),
            const SizedBox(width: 6),
            Text(current.short,
                style: AppFonts.body(size: 12, weight: FontWeight.w800, color: AppColors.purpleDeep)),
            const SizedBox(width: 2),
            const Icon(Icons.arrow_drop_down, size: 16, color: AppColors.purpleDeep),
          ],
        ),
      ),
    );
  }
}

class _ComingSoonBlock extends StatelessWidget {
  final Surah meta;
  const _ComingSoonBlock({required this.meta});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 12),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)],
        ),
        child: Column(
          children: [
            const Text('🌙', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 8),
            Text(
              '${meta.name} segera hadir',
              textAlign: TextAlign.center,
              style: AppFonts.display(size: 20, weight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Versi ini baru menyediakan Al-Falaq dengan teks dan tajwid lengkap. '
              'Surat lain sedang disiapkan dengan teliti, ya!',
              textAlign: TextAlign.center,
              style: AppFonts.body(size: 13, weight: FontWeight.w600, color: AppColors.inkSoft, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback onTap;
  const _ToggleChip({required this.label, required this.on, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: on ? AppColors.orange : Colors.white,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: on ? AppColors.orangeDeep : const Color(0x1A3D2C1E),
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: on ? Colors.white : AppColors.line,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: on
                  ? const Icon(Icons.check, size: 10, color: AppColors.orange)
                  : null,
            ),
            const SizedBox(width: 6),
            Text(label,
                style: AppFonts.body(
                  size: 12,
                  weight: FontWeight.w800,
                  color: on ? Colors.white : AppColors.inkSoft,
                )),
          ],
        ),
      ),
    );
  }
}

class _AyatCard extends StatelessWidget {
  final Ayat ay;
  final int idx;
  final bool active;
  final bool loading;
  final int activeWord;
  final bool showArab;
  final bool showLatin;
  final bool showId;
  final bool showTajwid;
  final Color? Function(String?) tajwidColor;
  final VoidCallback onPlay;
  final VoidCallback onStop;
  final VoidCallback onHafal;

  const _AyatCard({
    required this.ay,
    required this.idx,
    required this.active,
    required this.loading,
    required this.activeWord,
    required this.showArab,
    required this.showLatin,
    required this.showId,
    required this.showTajwid,
    required this.tajwidColor,
    required this.onPlay,
    required this.onStop,
    required this.onHafal,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: active ? Border.all(color: AppColors.orange, width: 3) : null,
        boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [AppColors.yellow, AppColors.yellowDeep]),
                  boxShadow: [BoxShadow(color: Color(0xFFB07B00), offset: Offset(0, 2))],
                ),
                alignment: Alignment.center,
                child: Text('${ay.no}',
                    style: AppFonts.display(size: 13, weight: FontWeight.w800, color: Colors.white)),
              ),
              const SizedBox(width: 8),
              Text('Ayat ${ay.no}',
                  style: AppFonts.body(size: 12, color: AppColors.inkSoft, weight: FontWeight.w700)),
              const Spacer(),
              GestureDetector(
                onTap: loading ? null : (active ? onStop : onPlay),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: active ? AppColors.coral : AppColors.orange,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: active ? const Color(0xFFC8456A) : AppColors.orangeDeep,
                          offset: const Offset(0, 3))
                    ],
                  ),
                  alignment: Alignment.center,
                  child: loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : Icon(active ? Icons.pause : Icons.play_arrow,
                          color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onHafal,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.purple, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: const Text('🎯', style: TextStyle(fontSize: 14)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (showArab)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Wrap(
                  alignment: WrapAlignment.start,
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(ay.words.length, (i) {
                    final isAct = i == activeWord;
                    final c = tajwidColor(ay.words[i].tajwid);
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: isAct ? const Color(0xFFFFE3CC) : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        ay.words[i].ar,
                        style: AppFonts.arabic(
                          size: 30,
                          color: isAct ? AppColors.orangeDeep : (c ?? AppColors.ink),
                          height: 1.6,
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          if (showLatin)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                ay.latin,
                style: AppFonts.body(
                  size: 13.5,
                  weight: FontWeight.w700,
                  height: 1.5,
                  color: AppColors.purpleDeep,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          if (showId)
            Text(
              ay.id,
              style: AppFonts.body(size: 13, height: 1.5, color: AppColors.inkSoft, weight: FontWeight.w600),
            ),
          if (idx == 0 && showTajwid && showArab) ...[
            const SizedBox(height: 10),
            const Divider(color: AppColors.line, height: 1),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                _TajwidChip(color: AppColors.tajGhunnah, label: 'Ghunnah'),
                _TajwidChip(color: AppColors.tajMadd, label: 'Madd'),
                _TajwidChip(color: AppColors.tajQalqalah, label: 'Qalqalah'),
                _TajwidChip(color: AppColors.tajIdgham, label: 'Idgham'),
                _TajwidChip(color: AppColors.tajIkhfa, label: 'Ikhfa'),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TajwidChip extends StatelessWidget {
  final Color color;
  final String label;
  const _TajwidChip({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(label, style: AppFonts.body(size: 10, weight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}

class _DownloadCard extends StatelessWidget {
  final int total;
  final int cached;
  final bool downloading;
  final int dlDone;
  final int dlTotal;
  final String reciterShort;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  const _DownloadCard({
    required this.total,
    required this.cached,
    required this.downloading,
    required this.dlDone,
    required this.dlTotal,
    required this.reciterShort,
    required this.onDownload,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final fullyCached = cached >= total && total > 0;
    final progress = dlTotal > 0 ? dlDone / dlTotal : 0.0;

    final Color bg;
    final Color accent;
    final IconData icon;
    final String title;
    final String sub;

    if (downloading) {
      bg = Colors.white;
      accent = AppColors.purple;
      icon = Icons.cloud_download;
      title = 'Mengunduh $dlDone/$dlTotal ayat';
      sub = 'Tetap di halaman ini sampai selesai · $reciterShort';
    } else if (fullyCached) {
      bg = AppColors.green.withValues(alpha: 0.12);
      accent = AppColors.greenDeep;
      icon = Icons.cloud_done;
      title = 'Tersimpan offline ($cached/$total)';
      sub = 'Audio sudah ada di HP · $reciterShort';
    } else if (cached > 0) {
      bg = Colors.white;
      accent = AppColors.orangeDeep;
      icon = Icons.cloud_download_outlined;
      title = 'Unduh sisa audio ($cached/$total)';
      sub = 'Agar bisa diputar tanpa internet · $reciterShort';
    } else {
      bg = Colors.white;
      accent = AppColors.orangeDeep;
      icon = Icons.cloud_download_outlined;
      title = 'Unduh untuk offline';
      sub = '$total ayat · $reciterShort';
    }

    return GestureDetector(
      onTap: downloading ? null : (fullyCached ? null : onDownload),
      onLongPress: downloading || cached == 0 ? null : onDelete,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withValues(alpha: 0.25), width: 2),
          boxShadow: const [BoxShadow(color: Color(0x143D2C1E), offset: Offset(0, 4), blurRadius: 12)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: accent, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: AppFonts.body(size: 13, weight: FontWeight.w800, color: accent)),
                      const SizedBox(height: 2),
                      Text(sub,
                          style: AppFonts.body(
                              size: 11, weight: FontWeight.w600, color: AppColors.inkSoft),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                if (fullyCached && !downloading)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppColors.coral),
                    tooltip: 'Hapus audio tersimpan',
                    onPressed: onDelete,
                  )
                else if (!downloading)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text('Unduh',
                        style: AppFonts.body(
                            size: 12, weight: FontWeight.w800, color: Colors.white)),
                  ),
              ],
            ),
            if (downloading) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress > 0 ? progress : null,
                  minHeight: 6,
                  backgroundColor: accent.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation(accent),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
