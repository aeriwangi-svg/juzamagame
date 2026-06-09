import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/surah_data.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/ui_primitives.dart';

class ParentScreen extends StatefulWidget {
  const ParentScreen({super.key});

  @override
  State<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends State<ParentScreen> {
  bool _unlocked = false;

  @override
  Widget build(BuildContext context) {
    // ParentScreen can be rendered as the body of an AppShell Scaffold OR
    // pushed standalone. Wrap with Material so TextField / InkWell descendants
    // always find a Material ancestor regardless of how we are mounted.
    return Material(
      color: AppColors.bg,
      child: _unlocked
          ? _ParentContent(onLock: () => setState(() => _unlocked = false))
          : _ParentLockGate(onUnlock: () => setState(() => _unlocked = true)),
    );
  }
}

/// Simple parent-area lock: shows a math challenge for younger kids and a
/// 4-digit PIN entry for parents. Kid-proof, not security-grade.
class _ParentLockGate extends StatefulWidget {
  final VoidCallback onUnlock;
  const _ParentLockGate({required this.onUnlock});

  @override
  State<_ParentLockGate> createState() => _ParentLockGateState();
}

class _ParentLockGateState extends State<_ParentLockGate> {
  final _pinCtrl = TextEditingController();
  String? _error;

  // Two simple operands the child is unlikely to compute fast.
  static const _a = 17;
  static const _b = 25;
  static const _answer = _a + _b; // 42

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final input = _pinCtrl.text.trim();
    if (input.isEmpty) return;
    final state = context.read<AppState>();
    final pinMatches = state.hasParentPin && input == state.parentPin;
    if (pinMatches || input == _answer.toString()) {
      widget.onUnlock();
      return;
    }
    setState(() => _error = 'PIN atau jawaban salah, coba lagi');
    _pinCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2B7CD9), AppColors.purpleDeep],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.center,
                  child: const Text('🛡️', style: TextStyle(fontSize: 36)),
                ),
                const SizedBox(height: 16),
                Text('Mode Orang Tua',
                    style: AppFonts.display(size: 22, weight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 6),
                Text(
                  'Untuk membuka, hitung soal ini\natau masukkan PIN orang tua',
                  textAlign: TextAlign.center,
                  style: AppFonts.body(
                    size: 13,
                    weight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.85),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [BoxShadow(color: Color(0x40000000), offset: Offset(0, 8), blurRadius: 24)],
                  ),
                  child: Column(
                    children: [
                      Text('$_a + $_b = ?',
                          style: AppFonts.display(size: 26, weight: FontWeight.w800, color: AppColors.ink)),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _pinCtrl,
                        autofocus: false,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        obscureText: false,
                        maxLength: 6,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        onSubmitted: (_) => _submit(),
                        style: AppFonts.display(size: 22, weight: FontWeight.w800),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: 'Jawaban atau PIN',
                          hintStyle: AppFonts.body(
                            size: 14,
                            color: AppColors.inkMuted,
                            weight: FontWeight.w600,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.line, width: 2),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.line, width: 2),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.orange, width: 2),
                          ),
                        ),
                      ),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            _error!,
                            style: AppFonts.body(
                              size: 12,
                              color: AppColors.coral,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      ChunkyBtn(
                        fullWidth: true,
                        size: ChunkySize.lg,
                        color: AppColors.orange,
                        label: 'Buka',
                        onTap: _submit,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'PIN default: 1234 — ubah di dalam pengaturan',
                  style: AppFonts.body(
                    size: 11,
                    weight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ParentContent extends StatelessWidget {
  final VoidCallback onLock;
  const _ParentContent({required this.onLock});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Hero
        Container(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2B7CD9), AppColors.purpleDeep],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: const Text('🛡️', style: TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MODE ORANG TUA',
                          style: AppFonts.body(
                            size: 11,
                            weight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.8),
                            letterSpacing: 1,
                          )),
                      Text('Progress ${state.name}',
                          style: AppFonts.display(size: 20, weight: FontWeight.w800, color: Colors.white)),
                    ],
                  ),
                ),
                IconBtn(
                  bg: Colors.white.withValues(alpha: 0.2),
                  color: Colors.white,
                  onTap: onLock,
                  child: const Icon(Icons.lock_outline),
                ),
              ],
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.5,
              children: [
                _ParentStat(
                  icon: '📖',
                  label: 'Surat selesai',
                  value: '${state.completedCount} / ${kJuz30.length}',
                  color: AppColors.purple,
                ),
                _ParentStat(
                  icon: '📖',
                  label: 'Surat dibuka',
                  value: '${state.openedSurahs.length}',
                  color: AppColors.orange,
                ),
                _ParentStat(
                  icon: '🔥',
                  label: 'Streak',
                  value: '${state.streak} hari',
                  color: AppColors.coral,
                ),
                _ParentStat(
                  icon: '⭐',
                  label: 'Total XP',
                  value: '${(state.level - 1) * state.xpNext + state.xp}',
                  color: AppColors.green,
                ),
              ],
            ),
          ),
        ),
        // Surat completion summary (real data).
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHead(title: 'Progres Hafalan'),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${state.completedCount} dari ${kJuz30.length} surat',
                                  style: AppFonts.display(size: 16, weight: FontWeight.w800)),
                              Text(
                                state.completedCount == 0
                                    ? 'Belum ada surat yang selesai dihafal'
                                    : 'Anak Anda sedang membangun hafalan!',
                                style: AppFonts.body(
                                  size: 12,
                                  color: AppColors.inkSoft,
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${((state.completedCount / kJuz30.length) * 100).toInt()}%',
                          style: AppFonts.display(
                            size: 22,
                            weight: FontWeight.w800,
                            color: AppColors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    AppProgressBar(
                      value: (state.completedCount / kJuz30.length) * 100,
                      color: AppColors.green,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHead(title: 'Pengaturan'),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)],
                ),
                child: Column(
                  children: [
                    _SettingRow(
                      icon: '🔔',
                      title: 'Pengingat belajar',
                      sub: 'Notifikasi harian',
                      on: state.prefReminders,
                      onChanged: (v) => state.setPref(reminders: v),
                    ),
                    _SettingRow(
                      icon: '⏰',
                      title: 'Batas screen time',
                      sub: '45 menit/hari',
                      on: state.prefScreenLimit,
                      onChanged: (v) => state.setPref(screenLimit: v),
                    ),
                    _SettingRow(
                      icon: '📵',
                      title: 'Mode tidak ganggu',
                      sub: '20:00 - 06:00',
                      on: state.prefDoNotDisturb,
                      onChanged: (v) => state.setPref(doNotDisturb: v),
                    ),
                    _SettingRow(
                      icon: '🎁',
                      title: 'Hadiah dunia nyata',
                      sub: 'Atur poin → hadiah',
                      on: state.prefRealRewards,
                      onChanged: (v) => state.setPref(realRewards: v),
                    ),
                    _PinChangeRow(currentPin: state.parentPin),
                    _ResetDataRow(),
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

class _ResetDataRow extends StatelessWidget {
  const _ResetDataRow();

  Future<void> _confirm(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reset progres anak?',
            style: AppFonts.display(size: 18, weight: FontWeight.w800)),
        content: Text(
          'Semua streak, koin, XP, level, hafalan selesai, dan riwayat permainan '
          'akan dihapus. Nama, umur, dan PIN tetap. Lanjutkan?',
          style: AppFonts.body(size: 13, weight: FontWeight.w600),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset', style: TextStyle(color: AppColors.coral)),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await context.read<AppState>().resetAllProgress();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Progres anak sudah direset.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _confirm(context),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.coral.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Text('🗑️', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Reset progres anak',
                      style: AppFonts.display(size: 14, weight: FontWeight.w800, color: AppColors.coral)),
                  Text('Hapus streak, koin, XP, dan riwayat hafalan',
                      style: AppFonts.body(size: 12, color: AppColors.inkSoft, weight: FontWeight.w600)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.inkSoft),
          ],
        ),
      ),
    );
  }
}

class _ParentStat extends StatelessWidget {
  final String icon, label, value;
  final Color color;
  const _ParentStat({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 8), blurRadius: 24)],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(icon, style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: AppFonts.display(size: 15, weight: FontWeight.w800)),
                Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.body(size: 10, color: AppColors.inkSoft, weight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PinChangeRow extends StatelessWidget {
  final String currentPin;
  const _PinChangeRow({required this.currentPin});

  Future<void> _open(BuildContext context) async {
    final ctrl = TextEditingController();
    final newPin = await showDialog<String>(
      context: context,
      builder: (ctx) {
        String? error;
        return StatefulBuilder(builder: (ctx, setStateDialog) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Ubah PIN',
                style: AppFonts.display(size: 18, weight: FontWeight.w800)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('PIN baru harus 4-6 digit angka',
                    style: AppFonts.body(size: 12, color: AppColors.inkSoft, weight: FontWeight.w600)),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: AppFonts.display(size: 22, weight: FontWeight.w800),
                  decoration: const InputDecoration(
                    counterText: '',
                    hintText: 'PIN baru',
                  ),
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(error!,
                        style: AppFonts.body(
                          size: 12,
                          color: AppColors.coral,
                          weight: FontWeight.w700,
                        )),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Batal',
                    style: AppFonts.body(size: 13, color: AppColors.inkSoft, weight: FontWeight.w800)),
              ),
              ChunkyBtn(
                color: AppColors.orange,
                label: 'Simpan',
                onTap: () {
                  final v = ctrl.text.trim();
                  if (v.length < 4) {
                    setStateDialog(() => error = 'Minimal 4 digit');
                    return;
                  }
                  Navigator.pop(ctx, v);
                },
              ),
            ],
          );
        });
      },
    );
    ctrl.dispose();
    if (newPin != null && context.mounted) {
      await context.read<AppState>().setParentPin(newPin);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PIN diperbarui ke $newPin')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _open(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: AppColors.bgDeep, borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: const Text('🔑', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ubah PIN orang tua',
                      style: AppFonts.body(size: 13, weight: FontWeight.w800)),
                  Text('PIN saat ini: $currentPin',
                      style: AppFonts.body(size: 11, color: AppColors.inkSoft, weight: FontWeight.w600)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.inkMuted),
          ],
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String icon, title, sub;
  final bool on;
  final ValueChanged<bool> onChanged;
  const _SettingRow({
    required this.icon,
    required this.title,
    required this.sub,
    required this.on,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!on),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: AppColors.bgDeep, borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: Text(icon, style: const TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppFonts.body(size: 13, weight: FontWeight.w800)),
                  Text(sub,
                      style: AppFonts.body(size: 11, color: AppColors.inkSoft, weight: FontWeight.w600)),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 40,
              height: 22,
              decoration: BoxDecoration(
                color: on ? AppColors.green : AppColors.inkMuted,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 180),
                    top: 2,
                    left: on ? 20 : 2,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 2))],
                      ),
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
