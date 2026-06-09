import 'package:flutter/material.dart';
import '../theme.dart';

enum NavTab { home, surah, games, profile, parent }

class AppBottomNav extends StatelessWidget {
  final NavTab active;
  final ValueChanged<NavTab> onChange;
  const AppBottomNav({super.key, required this.active, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final items = const [
      _NavItem(NavTab.home, 'Beranda', _NavIconKind.home),
      _NavItem(NavTab.surah, 'Surat', _NavIconKind.book),
      _NavItem(NavTab.games, 'Bermain', _NavIconKind.game),
      _NavItem(NavTab.profile, 'Profil', _NavIconKind.star),
      _NavItem(NavTab.parent, 'Ortu', _NavIconKind.shield),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
        boxShadow: [BoxShadow(color: Color(0x0D3D2C1E), offset: Offset(0, -2), blurRadius: 12)],
      ),
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: items.map((it) {
            final a = it.id == active;
            return Expanded(
              child: InkWell(
                onTap: () => onChange(it.id),
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 32,
                      decoration: BoxDecoration(
                        color: a ? const Color(0xFFFFE3CC) : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: CustomPaint(
                        size: const Size(22, 22),
                        painter: _NavIconPainter(kind: it.kind, active: a),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      it.label,
                      style: AppFonts.body(
                        size: 11,
                        weight: a ? FontWeight.w800 : FontWeight.w600,
                        color: a ? AppColors.orangeDeep : AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NavItem {
  final NavTab id;
  final String label;
  final _NavIconKind kind;
  const _NavItem(this.id, this.label, this.kind);
}

enum _NavIconKind { home, book, game, star, shield }

class _NavIconPainter extends CustomPainter {
  final _NavIconKind kind;
  final bool active;
  _NavIconPainter({required this.kind, required this.active});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.scale(s, s);
    final c = active ? AppColors.orangeDeep : AppColors.inkMuted;
    final fill = active ? const Color(0xFFFFB87A) : null;
    final stroke = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final fillPaint = fill == null ? null : (Paint()..color = fill);
    Path path;

    switch (kind) {
      case _NavIconKind.home:
        path = Path()
          ..moveTo(3, 11)
          ..lineTo(12, 3)
          ..lineTo(21, 11)
          ..lineTo(21, 20)
          ..arcToPoint(const Offset(20, 21), radius: const Radius.circular(1))
          ..lineTo(15, 21)
          ..lineTo(15, 15)
          ..lineTo(11, 15)
          ..lineTo(11, 21)
          ..lineTo(4, 21)
          ..arcToPoint(const Offset(3, 20), radius: const Radius.circular(1))
          ..close();
        break;
      case _NavIconKind.book:
        path = Path()
          ..moveTo(4, 5)
          ..arcToPoint(const Offset(6, 3), radius: const Radius.circular(2))
          ..lineTo(18, 3)
          ..arcToPoint(const Offset(20, 5), radius: const Radius.circular(2))
          ..lineTo(20, 19)
          ..arcToPoint(const Offset(18, 21), radius: const Radius.circular(2))
          ..lineTo(6, 21)
          ..arcToPoint(const Offset(4, 19), radius: const Radius.circular(2))
          ..close();
        if (fillPaint != null) canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, stroke);
        final line = Paint()
          ..color = c
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(8, 7), const Offset(16, 7), line);
        canvas.drawLine(const Offset(8, 11), const Offset(16, 11), line);
        canvas.drawLine(const Offset(8, 15), const Offset(13, 15), line);
        return;
      case _NavIconKind.game:
        path = Path()
          ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(3, 7, 18, 11), const Radius.circular(3)));
        if (fillPaint != null) canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, stroke);
        final p = Paint()
          ..color = c
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(8, 12), const Offset(6, 12), p);
        canvas.drawLine(const Offset(7, 11), const Offset(7, 13), p);
        canvas.drawLine(const Offset(16, 12), const Offset(18, 12), p);
        canvas.drawCircle(const Offset(14, 12), 0.5, Paint()..color = c);
        return;
      case _NavIconKind.star:
        path = Path()
          ..moveTo(12, 3)
          ..lineTo(14.6, 8.6)
          ..lineTo(20.6, 9.3)
          ..lineTo(16.1, 13.4)
          ..lineTo(17.4, 19.4)
          ..lineTo(12, 16.3)
          ..lineTo(6.6, 19.4)
          ..lineTo(7.9, 13.4)
          ..lineTo(3.4, 9.3)
          ..lineTo(9.4, 8.6)
          ..close();
        break;
      case _NavIconKind.shield:
        path = Path()
          ..moveTo(12, 3)
          ..lineTo(20, 6)
          ..lineTo(20, 12)
          ..cubicTo(20, 16.5, 16.5, 20, 12, 21)
          ..cubicTo(7.5, 20, 4, 16.5, 4, 12)
          ..lineTo(4, 6)
          ..close();
        if (fillPaint != null) canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, stroke);
        final check = Path()
          ..moveTo(9, 12)
          ..lineTo(11, 14)
          ..lineTo(15, 10);
        canvas.drawPath(check, stroke);
        return;
    }
    if (fillPaint != null) canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant _NavIconPainter old) => old.kind != kind || old.active != active;
}
