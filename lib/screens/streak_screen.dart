import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/surah_data.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/ui_primitives.dart';
import 'home_screen.dart';

class StreakScreen extends StatelessWidget {
  const StreakScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final days = const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    // DateTime.weekday: 1=Mon … 7=Sun, our array starts at 'Sen' so subtract 1.
    final todayIdx = DateTime.now().weekday - 1;
    final streakDisplay = state.streak.clamp(0, 7);
    // A day shows the fire only if it is one of the most recent `streak` days
    // up to (and not including) today — so a 2-day streak on Friday lights up
    // Wednesday & Thursday, not Monday-Thursday.
    final fireFromIdx = (todayIdx - state.streak).clamp(0, 7);
    final missionsDone = kMissions.where((m) => m.done).length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 30),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.orange, AppColors.orangeDeep],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        IconBtn(
                          bg: Colors.white.withValues(alpha: 0.25),
                          color: Colors.white,
                          onTap: () => Navigator.maybePop(context),
                          child: const Icon(Icons.arrow_back),
                        ),
                        Expanded(
                          child: Center(
                            child: Text('🔥 Streak',
                                style: AppFonts.display(size: 19, weight: FontWeight.w800, color: Colors.white)),
                          ),
                        ),
                        const SizedBox(width: 44),
                      ],
                    ),
                  ),
                  Text(
                    '${state.streak}',
                    style: AppFonts.display(
                      size: 64,
                      weight: FontWeight.w800,
                      color: Colors.white,
                      height: 1,
                      shadows: const [Shadow(color: Color(0x26000000), offset: Offset(0, 4))],
                    ),
                  ),
                  Text('hari berturut-turut!',
                      style: AppFonts.body(
                        size: 14,
                        weight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.95),
                      )),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(days.length, (i) {
                        final today = i == todayIdx;
                        final past = !today && i >= fireFromIdx && i < todayIdx;
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: today
                                    ? AppColors.yellow
                                    : past
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.25),
                                shape: BoxShape.circle,
                                border: today ? Border.all(color: Colors.white, width: 3) : null,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                past ? '🔥' : today ? '⭐' : '·',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(days[i],
                                style: AppFonts.body(
                                  size: 11,
                                  weight: FontWeight.w700,
                                  color: Colors.white.withValues(alpha: today ? 1 : 0.8),
                                )),
                          ],
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHead(title: 'Misi Hari Ini', sub: '$missionsDone/${kMissions.length} selesai'),
                ...kMissions.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: MissionRow(m: m),
                    )),
                const SizedBox(height: 14),
                const SectionHead(title: 'Hadiah Streak', sub: 'Mingguan'),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)],
                  ),
                  child: Row(
                    children: [
                      const Text('🎁', style: TextStyle(fontSize: 50)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hadiah 7 Hari',
                                style: AppFonts.display(size: 15, weight: FontWeight.w800)),
                            Text('Tema Ramadhan + 100 ⭐',
                                style: AppFonts.body(size: 12, color: AppColors.inkSoft, weight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            AppProgressBar(value: (streakDisplay / 7) * 100, color: AppColors.orange),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(state.streak >= 7 ? '✓ 7/7' : '$streakDisplay/7',
                          style: AppFonts.display(
                              size: 18, weight: FontWeight.w800, color: AppColors.orangeDeep)),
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
}
