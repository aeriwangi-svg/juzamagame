import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/surah_data.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/mascot.dart';
import '../widgets/ui_primitives.dart';
import 'reader_screen.dart';
import 'hafalan_screen.dart';
import 'streak_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenSurahList;
  final VoidCallback onOpenGames;
  final VoidCallback onOpenProfile;

  const HomeScreen({
    super.key,
    required this.onOpenSurahList,
    required this.onOpenGames,
    required this.onOpenProfile,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final missionCount = kMissions.take(3).length;
    final continueSurah = _resolveContinue(state);
    final continueProgress = state.progressOf(continueSurah.no);
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.bg),
      child: Stack(
        children: [
          const FloatBg(palette: [Color(0xFFFFD89A), Color(0xFFFFE5BA), Color(0xFFFFC993), Color(0xFFFFB07A)]),
          SafeArea(
            bottom: false,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _TopBar(
                  onProfile: onOpenProfile,
                  state: state,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)],
                    ),
                    child: XPBar(level: state.level, xp: state.xp, xpNext: state.xpNext),
                  ),
                ),
                _MascotGreeter(mascot: state.mascot, surah: continueSurah, progress: continueProgress),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                  child: _ContinueCard(
                    surah: continueSurah,
                    progress: continueProgress,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReaderScreen(surahNo: continueSurah.no),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.45,
                    children: [
                      _HomeTile(
                        bg: AppColors.purple,
                        deep: AppColors.purpleDeep,
                        emoji: '📚',
                        title: 'Daftar Surat',
                        sub: '${kJuz30.length} surat',
                        onTap: onOpenSurahList,
                      ),
                      _HomeTile(
                        bg: AppColors.pink,
                        deep: const Color(0xFFC8456A),
                        emoji: '🎯',
                        title: 'Mode Hafalan',
                        sub: 'fokus 1 ayat',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => HafalanScreen(
                              surahNo: continueSurah.no,
                              startAyat: state.lastAyatIdx,
                            ),
                          ),
                        ),
                      ),
                      _HomeTile(
                        bg: AppColors.mint,
                        deep: AppColors.mintDeep,
                        emoji: '🎮',
                        title: 'Mini Games',
                        sub: '5 game seru',
                        onTap: onOpenGames,
                      ),
                      _HomeTile(
                        bg: AppColors.yellow,
                        deep: AppColors.yellowDeep,
                        emoji: '🏆',
                        title: 'Hadiah',
                        sub: '$missionCount misi hari ini',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const StreakScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 8),
                  child: SectionHead(
                    title: 'Misi Hari Ini',
                    onSeeAll: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const StreakScreen()),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                  child: Column(
                    children: kMissions
                        .take(3)
                        .map((m) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: MissionRow(m: m),
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Surah _resolveContinue(AppState state) {
    final lastSurahNo = state.lastSurahNo;
    final completed = state.completedSurahs;
    final opened = state.openedSurahs;

    final byLast = kJuz30.where((s) => s.no == lastSurahNo && !s.locked).toList();
    if (byLast.isNotEmpty && !completed.contains(byLast.first.no)) return byLast.first;

    final inProgress = kJuz30.where((s) =>
        !s.locked && opened.contains(s.no) && !completed.contains(s.no)).toList();
    if (inProgress.isNotEmpty) return inProgress.first;

    final firstUnstarted = kJuz30.where((s) => !s.locked && !completed.contains(s.no)).toList();
    if (firstUnstarted.isNotEmpty) return firstUnstarted.first;

    return byLast.isNotEmpty ? byLast.first : kJuz30.first;
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onProfile;
  final AppState state;
  const _TopBar({required this.onProfile, required this.state});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: onProfile,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 3))],
              ),
              child: MascotAvatar(kind: state.mascot, size: 42),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Assalamu'alaikum 👋",
                    style: AppFonts.body(size: 12, color: AppColors.inkSoft, weight: FontWeight.w700)),
                Text(state.name, style: AppFonts.display(size: 18, weight: FontWeight.w800)),
              ],
            ),
          ),
          Pill(label: '${state.streak} hari', bg: const Color(0xFFFFE3CC), color: AppColors.orangeDeep, leadingEmoji: '🔥'),
          const SizedBox(width: 6),
          Pill(label: '${state.coins}', bg: const Color(0xFFFFF6D0), color: AppColors.yellowDeep, leadingEmoji: '🪙'),
        ],
      ),
    );
  }
}

class _MascotGreeter extends StatelessWidget {
  final MascotKind mascot;
  final Surah surah;
  final int progress;
  const _MascotGreeter({required this.mascot, required this.surah, required this.progress});

  @override
  Widget build(BuildContext context) {
    final greeting = progress >= 100
        ? '${surah.name} sudah selesai! Yuk ulangi 🌟'
        : 'Yuk mulai hafal ${surah.name}! 🌟';
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Mascot(kind: mascot, size: 110, mood: MascotMood.cheer),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)],
                ),
                child: Text(
                  greeting,
                  style: AppFonts.display(size: 15, weight: FontWeight.w800, height: 1.25),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  final Surah surah;
  final int progress;
  final VoidCallback onTap;
  const _ContinueCard({required this.surah, required this.progress, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pct = progress.clamp(0, 100) / 100;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.orange, Color(0xFFFF6B1A)],
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [BoxShadow(color: Color(0xFFC8470B), offset: Offset(0, 8))],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: Text('${surah.no}', style: AppFonts.arabic(size: 26, color: Colors.white)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('LANJUTKAN',
                      style: AppFonts.body(
                        size: 11,
                        weight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.85),
                        letterSpacing: 1,
                      )),
                  Text(surah.name,
                      style: AppFonts.display(size: 22, weight: FontWeight.w800, color: Colors.white)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: pct.toDouble(),
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.yellow,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text('$progress%',
                          style: AppFonts.body(size: 12, weight: FontWeight.w800, color: Colors.white)),
                    ],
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

class _HomeTile extends StatelessWidget {
  final Color bg;
  final Color deep;
  final String emoji;
  final String title;
  final String sub;
  final VoidCallback onTap;
  const _HomeTile({
    required this.bg,
    required this.deep,
    required this.emoji,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: deep, offset: const Offset(0, 6))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32, height: 1)),
            const SizedBox(height: 4),
            Text(title, style: AppFonts.display(size: 17, weight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 2),
            Text(sub,
                style: AppFonts.body(
                    size: 11,
                    weight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.85))),
          ],
        ),
      ),
    );
  }
}

class MissionRow extends StatelessWidget {
  final Mission m;
  const MissionRow({super.key, required this.m});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)],
      ),
      child: Opacity(
        opacity: m.done ? 0.7 : 1,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: m.done ? AppColors.green : AppColors.bgDeep,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: m.done
                  ? const Icon(Icons.check, color: Colors.white, size: 22)
                  : Text(m.icon, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.title,
                      style: AppFonts.body(
                        size: 14,
                        weight: FontWeight.w800,
                        decoration: m.done ? TextDecoration.lineThrough : null,
                      )),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: AppProgressBar(
                          value: m.target > 0 ? (m.progress / m.target) * 100 : 0,
                          color: m.done ? AppColors.green : AppColors.orange,
                          height: 8,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('${m.progress}/${m.target}',
                          style: AppFonts.body(size: 11, weight: FontWeight.w700, color: AppColors.inkSoft)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Pill(label: '${m.xp}', bg: const Color(0xFFFFF6D0), color: AppColors.yellowDeep, leadingEmoji: '⭐'),
          ],
        ),
      ),
    );
  }
}
