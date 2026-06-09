import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';

/// Chunky kid-style button with offset-down shadow that "presses in" on tap.
class ChunkyBtn extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final Color? deep;
  final IconData? leadingIcon;
  final String? leadingEmoji;
  final bool fullWidth;
  final ChunkySize size;
  final bool uppercase;

  const ChunkyBtn({
    super.key,
    required this.label,
    this.onTap,
    this.color = AppColors.orange,
    this.deep,
    this.leadingIcon,
    this.leadingEmoji,
    this.fullWidth = false,
    this.size = ChunkySize.md,
    this.uppercase = true,
  });

  @override
  State<ChunkyBtn> createState() => _ChunkyBtnState();
}

enum ChunkySize { sm, md, lg }

class _ChunkyBtnState extends State<ChunkyBtn> {
  bool _pressed = false;

  Color _deepColor() {
    if (widget.deep != null) return widget.deep!;
    if (widget.color == AppColors.orange) return AppColors.orangeDeep;
    if (widget.color == AppColors.pink) return const Color(0xFFC8456A);
    if (widget.color == AppColors.purple) return AppColors.purpleDeep;
    if (widget.color == AppColors.mint) return AppColors.mintDeep;
    if (widget.color == AppColors.yellow) return AppColors.yellowDeep;
    if (widget.color == AppColors.green) return AppColors.greenDeep;
    return Colors.black.withValues(alpha: 0.4);
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null;
    final deep = _deepColor();
    final pad = switch (widget.size) {
      ChunkySize.lg => const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
      ChunkySize.sm => const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ChunkySize.md => const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
    };
    final fs = switch (widget.size) {
      ChunkySize.lg => 20.0,
      ChunkySize.sm => 14.0,
      ChunkySize.md => 17.0,
    };
    final dy = _pressed ? 2.0 : 6.0;

    final btn = AnimatedContainer(
      duration: const Duration(milliseconds: 80),
      transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
      padding: pad,
      decoration: BoxDecoration(
        color: disabled ? widget.color.withValues(alpha: 0.5) : widget.color,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: disabled ? [] : [BoxShadow(color: deep, offset: Offset(0, dy))],
      ),
      child: Row(
        mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.leadingIcon != null) ...[
            Icon(widget.leadingIcon, color: Colors.white, size: fs + 2),
            const SizedBox(width: 8),
          ],
          if (widget.leadingEmoji != null) ...[
            Text(widget.leadingEmoji!, style: TextStyle(fontSize: fs + 2)),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              widget.uppercase ? widget.label.toUpperCase() : widget.label,
              style: AppFonts.display(
                size: fs,
                weight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );

    return GestureDetector(
      onTap: disabled ? null : widget.onTap,
      onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
      onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
      onTapCancel: disabled ? null : () => setState(() => _pressed = false),
      child: widget.fullWidth ? SizedBox(width: double.infinity, child: btn) : btn,
    );
  }
}

class IconBtn extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color bg;
  final Color color;
  final double size;
  const IconBtn({
    super.key,
    required this.child,
    this.onTap,
    this.bg = Colors.white,
    this.color = AppColors.ink,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: const Color(0x1F3D2C1E), offset: const Offset(0, 4))],
        ),
        alignment: Alignment.center,
        child: IconTheme(
          data: IconThemeData(color: color, size: size * 0.45),
          child: DefaultTextStyle(
            style: TextStyle(color: color, fontSize: size * 0.42, fontWeight: FontWeight.w800),
            child: child,
          ),
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color color;
  final String? leadingEmoji;
  final Widget? leading;
  const Pill({
    super.key,
    required this.label,
    this.bg = AppColors.surface,
    this.color = AppColors.ink,
    this.leadingEmoji,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 3))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 6)],
          if (leadingEmoji != null) ...[
            Text(leadingEmoji!, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
          ],
          Text(label, style: AppFonts.body(size: 13, weight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

class AppProgressBar extends StatelessWidget {
  final double value; // 0..100
  final Color color;
  final double height;
  final Color bg;
  final bool glow;

  const AppProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.orange,
    this.height = 14,
    this.bg = const Color(0xFFF2DBB6),
    this.glow = false,
  });

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0, 100) / 100;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [BoxShadow(color: Color(0x1A3D2C1E), offset: Offset(0, 2), blurRadius: 4, spreadRadius: -1)],
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(builder: (context, c) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutBack,
          width: c.maxWidth * v,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [color, color, Colors.white.withValues(alpha: 0.4), color],
              stops: const [0.0, 0.55, 0.55, 0.56],
            ),
            borderRadius: BorderRadius.circular(999),
            boxShadow: glow ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 12)] : null,
          ),
        );
      }),
    );
  }
}

class XPBar extends StatelessWidget {
  final int level;
  final int xp;
  final int xpNext;
  const XPBar({super.key, required this.level, required this.xp, required this.xpNext});

  @override
  Widget build(BuildContext context) {
    final pct = xpNext > 0 ? (xp / xpNext) * 100 : 0.0;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.yellow, AppColors.yellowDeep],
            ),
            boxShadow: [BoxShadow(color: Color(0xFFB07B00), offset: Offset(0, 3))],
          ),
          alignment: Alignment.center,
          child: Text('$level', style: AppFonts.display(size: 16, color: Colors.white, weight: FontWeight.w800)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('LEVEL $level', style: AppFonts.body(size: 11, color: AppColors.inkSoft, weight: FontWeight.w700)),
                  Text('$xp/$xpNext XP', style: AppFonts.body(size: 11, color: AppColors.inkSoft, weight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 4),
              AppProgressBar(value: pct, color: AppColors.yellow, height: 10, bg: const Color(0xFFFFE9A8), glow: true),
            ],
          ),
        ),
      ],
    );
  }
}

class Stars extends StatelessWidget {
  final int count;
  final int filled;
  final double size;
  final double gap;
  const Stars({super.key, this.count = 3, this.filled = 0, this.size = 24, this.gap = 4});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final on = i < filled;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: gap / 2),
          child: CustomPaint(
            size: Size(size, size),
            painter: _StarPainter(filled: on),
          ),
        );
      }),
    );
  }
}

class _StarPainter extends CustomPainter {
  final bool filled;
  _StarPainter({required this.filled});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.scale(s, s);
    final path = Path();
    final pts = const [
      Offset(12, 2),
      Offset(14.6, 8),
      Offset(21, 8.6),
      Offset(16.2, 13),
      Offset(17.6, 19.4),
      Offset(12, 16),
      Offset(6.4, 19.4),
      Offset(7.8, 13),
      Offset(3, 8.6),
      Offset(9.4, 8),
    ];
    path.moveTo(pts[0].dx, pts[0].dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = filled ? AppColors.yellow : const Color(0xFFF2DBB6));
    canvas.drawPath(
      path,
      Paint()
        ..color = filled ? AppColors.yellowDeep : const Color(0xFFD6BB94)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _StarPainter old) => old.filled != filled;
}

/// Floating decorative background with sparkles and drifting clouds.
class FloatBg extends StatefulWidget {
  final List<Color> palette;
  final Widget? child;
  const FloatBg({super.key, required this.palette, this.child});

  @override
  State<FloatBg> createState() => _FloatBgState();
}

class _FloatBgState extends State<FloatBg> with TickerProviderStateMixin {
  late final AnimationController _twinkle;
  late final AnimationController _cloud;

  @override
  void initState() {
    super.initState();
    _twinkle = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();
    _cloud = AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();
  }

  @override
  void dispose() {
    _twinkle.dispose();
    _cloud.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Clouds drift across the screen.
          AnimatedBuilder(
            animation: _cloud,
            builder: (context, _) {
              return Stack(children: [
                Positioned(
                  left: -160 + _cloud.value * 800,
                  top: MediaQuery.sizeOf(context).height * 0.12,
                  child: _cloud2(160, 90, 0.5),
                ),
                Positioned(
                  left: -130 + ((_cloud.value + 0.3) % 1) * 800,
                  top: MediaQuery.sizeOf(context).height * 0.46,
                  child: _cloud2(130, 70, 0.4),
                ),
              ]);
            },
          ),
          // Sparkles.
          AnimatedBuilder(
            animation: _twinkle,
            builder: (context, _) {
              return CustomPaint(
                painter: _SparklesPainter(_twinkle.value, widget.palette),
                child: const SizedBox.expand(),
              );
            },
          ),
          if (widget.child != null) widget.child!,
        ],
      ),
    );
  }

  Widget _cloud2(double w, double h, double op) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: op),
          borderRadius: BorderRadius.circular(80),
        ),
      );
}

class _SparklesPainter extends CustomPainter {
  final double t;
  final List<Color> palette;
  _SparklesPainter(this.t, this.palette);

  static const _spots = [
    [0.08, 0.06, 22.0, 0.0],
    [0.86, 0.10, 14.0, 0.5],
    [0.12, 0.32, 18.0, 1.1],
    [0.78, 0.38, 22.0, 0.3],
    [0.22, 0.78, 14.0, 1.6],
    [0.82, 0.86, 20.0, 0.9],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < _spots.length; i++) {
      final s = _spots[i];
      final x = size.width * s[0];
      final y = size.height * s[1];
      final r = s[2];
      final phase = (t + (s[3] / 2.4)) % 1.0;
      final wave = (math.sin(phase * math.pi * 2) + 1) / 2;
      final scale = 0.7 + wave * 0.5;
      final opacity = 0.35 + wave * 0.65;
      final color = palette[i % palette.length].withValues(alpha: opacity);
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale);
      canvas.rotate(phase * math.pi * 2);
      final path = Path()
        ..moveTo(0, -r / 1.8)
        ..lineTo(r / 6, -r / 8)
        ..lineTo(r / 1.8, 0)
        ..lineTo(r / 6, r / 8)
        ..lineTo(0, r / 1.8)
        ..lineTo(-r / 6, r / 8)
        ..lineTo(-r / 1.8, 0)
        ..lineTo(-r / 6, -r / 8)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SparklesPainter old) => old.t != t;
}

/// Falling confetti — bursts at top of stack when active = true.
class Confetti extends StatefulWidget {
  final bool active;
  final int pieces;
  const Confetti({super.key, this.active = false, this.pieces = 80});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late List<_ConfettiPiece> _items;
  final _rand = math.Random();

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 3));
    _items = _gen();
    if (widget.active) _ctrl.forward();
  }

  @override
  void didUpdateWidget(covariant Confetti oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _items = _gen();
      _ctrl.forward(from: 0);
    } else if (!widget.active && oldWidget.active) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<_ConfettiPiece> _gen() {
    const colors = [
      AppColors.orange,
      AppColors.pink,
      AppColors.purple,
      AppColors.mint,
      AppColors.yellow,
      AppColors.sky,
      AppColors.green,
    ];
    return List.generate(widget.pieces, (i) {
      return _ConfettiPiece(
        color: colors[i % colors.length],
        x: _rand.nextDouble(),
        duration: 1.6 + _rand.nextDouble() * 1.6,
        delay: _rand.nextDouble() * 0.4,
        rotation: _rand.nextDouble() * 2 * math.pi,
        size: 8 + _rand.nextDouble() * 8,
        sway: 20 + _rand.nextDouble() * 40,
        isCircle: _rand.nextBool(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) => CustomPaint(
          painter: _ConfettiPainter(_items, _ctrl.value),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _ConfettiPiece {
  final Color color;
  final double x; // 0..1
  final double duration; // seconds (relative)
  final double delay;
  final double rotation;
  final double size;
  final double sway;
  final bool isCircle;
  _ConfettiPiece({
    required this.color,
    required this.x,
    required this.duration,
    required this.delay,
    required this.rotation,
    required this.size,
    required this.sway,
    required this.isCircle,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiPiece> items;
  final double t; // 0..1
  _ConfettiPainter(this.items, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in items) {
      final localT = ((t * 3) - p.delay) / p.duration;
      if (localT < 0) continue;
      final clamped = localT.clamp(0.0, 1.0);
      final y = -30 + (size.height + 60) * clamped;
      final x = size.width * p.x + p.sway * clamped;
      final rot = p.rotation + clamped * math.pi * 4;
      final opacity = 1.0 - clamped * 0.6;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rot);
      final paint = Paint()..color = p.color.withValues(alpha: opacity.clamp(0.0, 1.0));
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        final r = Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size);
        canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}

class ScreenHeader extends StatelessWidget {
  final Widget? leading;
  final String title;
  final Widget? trailing;
  final bool transparent;
  const ScreenHeader({
    super.key,
    this.leading,
    this.title = '',
    this.trailing,
    this.transparent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      color: transparent ? Colors.transparent : AppColors.bgSoft,
      child: Row(
        children: [
          leading ?? const SizedBox(width: 44),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppFonts.display(size: 19, weight: FontWeight.w800, color: transparent ? Colors.white : AppColors.ink),
            ),
          ),
          trailing ?? const SizedBox(width: 44),
        ],
      ),
    );
  }
}

class SectionHead extends StatelessWidget {
  final String title;
  final String? sub;
  final VoidCallback? onSeeAll;
  final String? seeAllLabel;
  const SectionHead({super.key, required this.title, this.sub, this.onSeeAll, this.seeAllLabel});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(title, style: AppFonts.display(size: 17, weight: FontWeight.w800)),
          const Spacer(),
          if (sub != null)
            Text(sub!, style: AppFonts.body(size: 12, color: AppColors.inkSoft, weight: FontWeight.w700)),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 0)),
              child: Text(seeAllLabel ?? 'Lihat →',
                  style: AppFonts.body(size: 13, color: AppColors.orangeDeep, weight: FontWeight.w800)),
            ),
        ],
      ),
    );
  }
}
