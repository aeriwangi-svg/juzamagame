import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/surah_data.dart' as data;
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/mascot.dart';
import '../widgets/ui_primitives.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final earnedSet = _earnedBadgeIds(state);
    final earned = earnedSet.length;
    final hafalCount = state.completedCount;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _Hero(state: state, onEdit: () => _showEditSheet(context, state)),

        // XP / Level card overlapping the hero.
        Transform.translate(
          offset: const Offset(0, -22),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: const [
                  BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)
                ],
              ),
              child: XPBar(level: state.level, xp: state.xp, xpNext: state.xpNext),
            ),
          ),
        ),

        // Stats
        Transform.translate(
          offset: const Offset(0, -10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Expanded(
                    child: _StatCard(
                        icon: '📖',
                        value: '$hafalCount',
                        label: 'Surat hafal',
                        color: AppColors.purple)),
                const SizedBox(width: 10),
                Expanded(
                    child: _StatCard(
                        icon: '🪙',
                        value: '${state.coins}',
                        label: 'Koin',
                        color: AppColors.yellow)),
                const SizedBox(width: 10),
                Expanded(
                    child: _StatCard(
                        icon: '🏅',
                        value: '$earned',
                        label: 'Lencana',
                        color: AppColors.pink)),
              ],
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Mascots
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHead(title: 'Koleksi Teman', sub: 'Pilih untuk menemanimu'),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.82,
                children: MascotKind.values
                    .map((k) => _MascotTile(
                          kind: k,
                          selected: k == state.mascot,
                          onTap: () => state.setMascot(k),
                        ))
                    .toList(),
              ),
            ],
          ),
        ),

        // Badges
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHead(
                title: 'Lencana',
                sub: '$earned dari ${data.kBadges.length}',
              ),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.78,
                children: data.kBadges
                    .map((b) => _BadgeTile(badge: b, earned: earnedSet.contains(b.id)))
                    .toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 96),
      ],
    );
  }

  void _showEditSheet(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditProfileSheet(initialName: state.name, initialAge: state.age),
    );
  }

  // Derives which badge IDs are earned from real app state. Adding a badge or
  // unlock condition only requires editing this function.
  Set<String> _earnedBadgeIds(AppState state) {
    final out = <String>{};
    if (state.openedSurahs.length >= 5) out.add('b1');         // Sahabat Quran
    if (state.streak >= 3) out.add('b2');                       // Bintang Subuh (approximate)
    if (state.completedCount * 6 >= 10) out.add('b3');          // Hafal 10 Ayat (~2 short surahs)
    if (state.streak >= 7) out.add('b4');                       // Streak 7 Hari
    if (state.completedCount >= 1) out.add('b6');               // Hafal 1 Surat
    if (state.gamesPlayed >= 1) out.add('b7');                  // Master Hijaiyah (any game)
    if (state.streak >= 30) out.add('b8');                      // Anak Sholeh
    return out;
  }
}

class _Hero extends StatelessWidget {
  final AppState state;
  final VoidCallback onEdit;
  const _Hero({required this.state, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 40),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFB87A), AppColors.orange],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top bar: title + edit button.
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  const Spacer(),
                  Text(
                    'PROFILKU',
                    style: AppFonts.body(
                      size: 12,
                      weight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  const Spacer(),
                  IconBtn(
                    bg: Colors.white.withValues(alpha: 0.25),
                    color: Colors.white,
                    onTap: onEdit,
                    size: 38,
                    child: const Icon(Icons.edit, size: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),

            // Avatar with edit pencil overlay.
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Color(0x55C8470B), offset: Offset(0, 6), blurRadius: 0),
                    ],
                  ),
                  child: Mascot(kind: state.mascot, size: 96),
                ),
                Positioned(
                  right: -2,
                  bottom: 4,
                  child: GestureDetector(
                    onTap: onEdit,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        color: AppColors.purple,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: AppColors.purpleDeep, offset: Offset(0, 3))],
                        border: Border.fromBorderSide(BorderSide(color: Colors.white, width: 2.5)),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.edit, color: Colors.white, size: 14),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Text(
              state.name,
              style: AppFonts.display(
                size: 24,
                weight: FontWeight.w800,
                color: Colors.white,
                shadows: const [Shadow(color: Color(0x33000000), offset: Offset(0, 2), blurRadius: 4)],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                Pill(
                    label: '${state.age} tahun',
                    bg: const Color(0x40FFFFFF),
                    color: Colors.white,
                    leadingEmoji: '🎂'),
                Pill(
                    label: 'Streak ${state.streak} hari',
                    bg: const Color(0x40FFFFFF),
                    color: Colors.white,
                    leadingEmoji: '🔥'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String icon;
  final String value;
  final String label;
  final Color color;
  const _StatCard({required this.icon, required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x143D2C1E), offset: Offset(0, 6), blurRadius: 18)
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: AppFonts.display(size: 22, weight: FontWeight.w800, color: color)),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.body(size: 11, weight: FontWeight.w700, color: AppColors.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _MascotTile extends StatelessWidget {
  final MascotKind kind;
  final bool selected;
  final VoidCallback onTap;
  const _MascotTile({required this.kind, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: selected ? Colors.white : const Color(0xFFFFEAC8),
          border: Border.all(
            color: selected ? AppColors.orange : Colors.transparent,
            width: 3,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: selected ? AppColors.orangeDeep : const Color(0x143D2C1E),
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Center(
                    child: Mascot(kind: kind, size: 54, floatAnim: false),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mascotLabel(kind),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
                    size: 11,
                    weight: FontWeight.w800,
                    color: selected ? AppColors.orangeDeep : AppColors.ink,
                  ),
                ),
              ],
            ),
            if (selected)
              Positioned(
                top: -8,
                right: -8,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: AppColors.green,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: AppColors.greenDeep, offset: Offset(0, 2))],
                    border: Border.fromBorderSide(BorderSide(color: Colors.white, width: 2)),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.check, color: Colors.white, size: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final data.Badge badge;
  final bool earned;
  const _BadgeTile({required this.badge, required this.earned});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showBadgeDetail(context),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: earned ? Colors.white : const Color(0xFFF2DBB6),
          borderRadius: BorderRadius.circular(16),
          boxShadow: earned
              ? const [BoxShadow(color: Color(0x143D2C1E), offset: Offset(0, 6), blurRadius: 18)]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: earned ? Color(badge.color) : const Color(0xFFD6BB94),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Opacity(
                    opacity: earned ? 1.0 : 0.5,
                    child: Text(badge.icon, style: const TextStyle(fontSize: 22)),
                  ),
                ),
                if (!earned)
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFF2DBB6), width: 2),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.lock, color: Colors.white, size: 11),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              badge.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.body(
                size: 10.5,
                weight: FontWeight.w800,
                height: 1.15,
                color: earned ? AppColors.ink : AppColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBadgeDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(14),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: earned ? Color(badge.color) : const Color(0xFFD6BB94),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Opacity(
                opacity: earned ? 1.0 : 0.5,
                child: Text(badge.icon, style: const TextStyle(fontSize: 38)),
              ),
            ),
            const SizedBox(height: 12),
            Text(badge.name,
                textAlign: TextAlign.center,
                style: AppFonts.display(size: 20, weight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(
              badge.desc,
              textAlign: TextAlign.center,
              style: AppFonts.body(
                size: 13,
                weight: FontWeight.w600,
                color: AppColors.inkSoft,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Pill(
              label: earned ? 'Sudah didapat ✨' : 'Belum didapat',
              bg: earned ? AppColors.green.withValues(alpha: 0.15) : AppColors.line,
              color: earned ? AppColors.greenDeep : AppColors.inkSoft,
            ),
          ],
        ),
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  final String initialName;
  final int initialAge;
  const _EditProfileSheet({required this.initialName, required this.initialAge});

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameCtl;
  late int _age;

  @override
  void initState() {
    super.initState();
    _nameCtl = TextEditingController(text: widget.initialName);
    _age = widget.initialAge;
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.read<AppState>().updateProfile(name: _nameCtl.text, age: _age);
    if (!mounted) return;
    Navigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        margin: const EdgeInsets.all(14),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Ganti Profil',
              textAlign: TextAlign.center,
              style: AppFonts.display(size: 20, weight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            Text('Nama panggilan',
                style: AppFonts.body(
                    size: 12, weight: FontWeight.w800, color: AppColors.inkSoft)),
            const SizedBox(height: 6),
            TextField(
              controller: _nameCtl,
              textCapitalization: TextCapitalization.words,
              maxLength: 16,
              inputFormatters: [LengthLimitingTextInputFormatter(16)],
              style: AppFonts.body(size: 15, weight: FontWeight.w700),
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: AppColors.bgSoft,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                hintText: 'Mis. Hafidz',
              ),
            ),
            const SizedBox(height: 14),
            Text('Umur',
                style: AppFonts.body(
                    size: 12, weight: FontWeight.w800, color: AppColors.inkSoft)),
            const SizedBox(height: 6),
            Row(
              children: [
                _AgeStepperBtn(
                  icon: Icons.remove,
                  onTap: _age > 3 ? () => setState(() => _age--) : null,
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      '$_age tahun',
                      style: AppFonts.display(size: 20, weight: FontWeight.w800),
                    ),
                  ),
                ),
                _AgeStepperBtn(
                  icon: Icons.add,
                  onTap: _age < 17 ? () => setState(() => _age++) : null,
                ),
              ],
            ),
            const SizedBox(height: 20),
            ChunkyBtn(
              fullWidth: true,
              color: AppColors.orange,
              deep: AppColors.orangeDeep,
              leadingEmoji: '✅',
              label: 'Simpan',
              onTap: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _AgeStepperBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _AgeStepperBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: enabled ? AppColors.orange : AppColors.line,
          shape: BoxShape.circle,
          boxShadow: enabled
              ? const [BoxShadow(color: AppColors.orangeDeep, offset: Offset(0, 3))]
              : null,
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
