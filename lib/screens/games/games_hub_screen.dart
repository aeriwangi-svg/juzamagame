import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/mascot.dart';
import '../../widgets/ui_primitives.dart';
import 'susun_ayat_screen.dart';
import 'tebak_surat_screen.dart';
import 'memory_hijaiyah_screen.dart';

class GamesHubScreen extends StatelessWidget {
  const GamesHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mascot = context.watch<AppState>().mascot;
    final games = [
      _GameTile('Susun Ayat', 'Urutkan kata yang acak', '🧩', AppColors.orange, const Color(0xFFC8470B), playable: true,
          builder: (_) => const SusunAyatScreen()),
      _GameTile('Tebak Surat', 'Tebak dari ayat pertama', '🔍', AppColors.purple, AppColors.purpleDeep, playable: true,
          builder: (_) => const TebakSuratScreen()),
      _GameTile('Memory Hijaiyah', 'Cocokkan huruf hijaiyah', '🎴', AppColors.pink, const Color(0xFFC8456A),
          playable: true, builder: (_) => const MemoryHijaiyahScreen()),
      _GameTile('Puzzle Masjid', 'Susun gambar masjid', '🕌', AppColors.mint, AppColors.mintDeep, playable: false),
      _GameTile('Sambung Ayat', 'Lengkapi potongan ayat', '🔗', AppColors.yellow, AppColors.yellowDeep, playable: false),
    ];

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFE3B8), Colors.transparent],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Center(child: Text('Bermain & Belajar',
                    style: AppFonts.display(size: 19, weight: FontWeight.w800))),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Mascot(kind: mascot, size: 80),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)],
                        ),
                        child: Text(
                          'Yuk main! Setiap menang dapat ⭐ bintang!',
                          style: AppFonts.display(size: 14, weight: FontWeight.w800, height: 1.3),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.95,
            children: games.map((g) {
              return GestureDetector(
                onTap: g.playable
                    ? () => Navigator.push(context, MaterialPageRoute(builder: g.builder!))
                    : null,
                child: Opacity(
                  opacity: g.playable ? 1 : 0.6,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: g.bg,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [BoxShadow(color: g.deep, offset: const Offset(0, 6))],
                    ),
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(g.icon, style: const TextStyle(fontSize: 38, height: 1)),
                            const SizedBox(height: 6),
                            Text(g.title,
                                style: AppFonts.display(
                                    size: 16, weight: FontWeight.w800, color: Colors.white)),
                            const SizedBox(height: 2),
                            Text(g.sub,
                                style: AppFonts.body(
                                    size: 11,
                                    weight: FontWeight.w700,
                                    color: Colors.white.withValues(alpha: 0.9))),
                          ],
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: g.playable
                                  ? Colors.white.withValues(alpha: 0.25)
                                  : Colors.black.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              g.playable ? 'MAIN ▸' : 'SEGERA',
                              style: AppFonts.body(
                                size: 10,
                                weight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHead(title: 'Statistik Bermain'),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.yellow,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: const Text('🎮', style: TextStyle(fontSize: 22)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total game dimainkan',
                              style: AppFonts.body(
                                  size: 12,
                                  color: AppColors.inkSoft,
                                  weight: FontWeight.w700)),
                          Text('${context.watch<AppState>().gamesPlayed} kali',
                              style: AppFonts.display(size: 20, weight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GameTile {
  final String title, sub, icon;
  final Color bg, deep;
  final bool playable;
  final WidgetBuilder? builder;
  _GameTile(this.title, this.sub, this.icon, this.bg, this.deep, {required this.playable, this.builder});
}

