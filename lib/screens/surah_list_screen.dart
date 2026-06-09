import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/surah_data.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/ui_primitives.dart';
import 'reader_screen.dart';

class SurahListScreen extends StatefulWidget {
  const SurahListScreen({super.key});

  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends State<SurahListScreen> {
  String _tab = 'all';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final completed = state.completedSurahs;
    final filtered = switch (_tab) {
      // No partial-progress state in v1 yet; "Sedang Hafal" shows surahs the
      // user has opened but not finished.
      'progress' => kJuz30.where((s) => state.openedSurahs.contains(s.no) && !completed.contains(s.no)).toList(),
      'done' => kJuz30.where((s) => completed.contains(s.no)).toList(),
      _ => kJuz30,
    };
    final done = completed.length;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFE3B8), Colors.transparent],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Center(
                      child: Text('Daftar Surat',
                          style: AppFonts.display(size: 19, weight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [AppColors.purple, AppColors.purpleDeep],
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.center,
                          child: Text('٣٠', style: AppFonts.arabic(size: 24, color: Colors.white)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Juz Amma',
                                  style: AppFonts.display(size: 16, weight: FontWeight.w800)),
                              Text('${kJuz30.length} surat · $done selesai',
                                  style: AppFonts.body(size: 12, color: AppColors.inkSoft, weight: FontWeight.w600)),
                              const SizedBox(height: 6),
                              AppProgressBar(value: (done / kJuz30.length) * 100, color: AppColors.purple, height: 8),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
          sliver: SliverToBoxAdapter(
            child: Wrap(
              spacing: 8,
              children: [
                _TabBtn(label: 'Semua', active: _tab == 'all', onTap: () => setState(() => _tab = 'all')),
                _TabBtn(
                    label: 'Sedang Hafal',
                    active: _tab == 'progress',
                    onTap: () => setState(() => _tab = 'progress')),
                _TabBtn(label: 'Selesai', active: _tab == 'done', onTap: () => setState(() => _tab = 'done')),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
          sliver: SliverList.separated(
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) => _SurahCard(
              s: filtered[i],
              progress: state.progressOf(filtered[i].no),
              onTap: filtered[i].locked
                  ? null
                  : () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReaderScreen(surahNo: filtered[i].no),
                        ),
                      ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _TabBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.orange : Colors.white,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: active ? AppColors.orangeDeep : const Color(0x1A3D2C1E),
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Text(label,
            style: AppFonts.body(
              size: 12,
              weight: FontWeight.w800,
              color: active ? Colors.white : AppColors.ink,
            )),
      ),
    );
  }
}

class _SurahCard extends StatelessWidget {
  final Surah s;
  final int progress;
  final VoidCallback? onTap;
  const _SurahCard({required this.s, required this.progress, this.onTap});

  @override
  Widget build(BuildContext context) {
    final done = progress == 100;
    final hasProgress = progress > 0;
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: s.locked ? 0.55 : 1,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)],
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: done
                        ? const [AppColors.green, AppColors.greenDeep]
                        : hasProgress
                            ? const [AppColors.orange, AppColors.orangeDeep]
                            : const [Color(0xFFFFE3B8), Color(0xFFFFC993)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: s.locked
                    ? const Text('🔒', style: TextStyle(fontSize: 22))
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('SURAT',
                              style: AppFonts.body(
                                size: 9,
                                weight: FontWeight.w800,
                                color: hasProgress ? Colors.white.withValues(alpha: 0.9) : AppColors.ink,
                              )),
                          Text('${s.no}',
                              style: AppFonts.display(
                                size: 14,
                                weight: FontWeight.w800,
                                color: hasProgress ? Colors.white : AppColors.ink,
                                height: 1,
                              )),
                        ],
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(s.name,
                              style: AppFonts.display(size: 16, weight: FontWeight.w800)),
                        ),
                        Text(s.arabic,
                            textDirection: TextDirection.rtl,
                            style: AppFonts.arabic(size: 20)),
                      ],
                    ),
                    Text('${s.meaning} · ${s.ayatCount} ayat',
                        style: AppFonts.body(size: 12, color: AppColors.inkSoft, weight: FontWeight.w600)),
                    if (hasProgress) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: AppProgressBar(
                              value: progress.toDouble(),
                              color: done ? AppColors.green : AppColors.orange,
                              height: 6,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(done ? '✓ Hafal' : '$progress%',
                              style: AppFonts.body(
                                size: 11,
                                weight: FontWeight.w800,
                                color: done ? AppColors.greenDeep : AppColors.orangeDeep,
                              )),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
