import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../state/app_state.dart';

/// Mascot painter. The original prototype uses inline SVG; we recreate it
/// faithfully with CustomPainter so the kids get the same chunky Duolingo
/// expressions on Android. Animation: a gentle float on the body group.
class Mascot extends StatefulWidget {
  final MascotKind kind;
  final double size;
  final MascotMood mood;
  final bool floatAnim;

  const Mascot({
    super.key,
    required this.kind,
    this.size = 140,
    this.mood = MascotMood.happy,
    this.floatAnim = true,
  });

  @override
  State<Mascot> createState() => _MascotState();
}

enum MascotMood { happy, cheer, think, sleep }

class _MascotState extends State<Mascot> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
    if (widget.floatAnim) _ctrl.repeat();
  }

  @override
  void didUpdateWidget(covariant Mascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.floatAnim && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!widget.floatAnim && _ctrl.isAnimating) {
      _ctrl.stop();
      _ctrl.value = 0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final t = math.sin(_ctrl.value * math.pi * 2);
          final dy = -3 * t; // gentle float, ~6px peak-to-peak
          return Transform.translate(
            offset: Offset(0, dy),
            child: CustomPaint(
              painter: _MascotPainter(widget.kind, widget.mood),
            ),
          );
        },
      ),
    );
  }
}

class _MascotPainter extends CustomPainter {
  final MascotKind kind;
  final MascotMood mood;
  _MascotPainter(this.kind, this.mood);

  @override
  void paint(Canvas canvas, Size size) {
    // The original SVG uses a 200x200 viewbox — match that and scale.
    final s = size.width / 200.0;
    canvas.save();
    canvas.scale(s, s);

    // Soft shadow under the mascot
    final shadowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0x593D2C1E),
          const Color(0x003D2C1E),
        ],
      ).createShader(Rect.fromCircle(center: const Offset(100, 185), radius: 50));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 185), width: 100, height: 12),
      shadowPaint,
    );

    switch (kind) {
      case MascotKind.yusuf:
        _paintYusuf(canvas);
        break;
      case MascotKind.aisyah:
        _paintAisyah(canvas);
        break;
      case MascotKind.burpi:
        _paintBurpi(canvas);
        break;
      case MascotKind.mimi:
        _paintMimi(canvas);
        break;
    }
    canvas.restore();
  }

  Paint _fill(Color c) => Paint()..color = c;
  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..strokeWidth = w
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  void _paintYusuf(Canvas canvas) {
    // body — chunky purple thobe
    final body = Path()
      ..moveTo(60, 175)
      ..quadraticBezierTo(60, 130, 100, 130)
      ..quadraticBezierTo(140, 130, 140, 175)
      ..close();
    canvas.drawPath(body, _fill(const Color(0xFF7B5EA7)));
    canvas.drawPath(body, _stroke(const Color(0xFF5A3F86), 4));

    // arms
    final armL = Rect.fromCenter(center: const Offset(58, 155), width: 28, height: 36);
    final armR = Rect.fromCenter(center: const Offset(142, 155), width: 28, height: 36);
    canvas.drawOval(armL, _fill(const Color(0xFF7B5EA7)));
    canvas.drawOval(armL, _stroke(const Color(0xFF5A3F86), 4));
    canvas.drawOval(armR, _fill(const Color(0xFF7B5EA7)));
    canvas.drawOval(armR, _stroke(const Color(0xFF5A3F86), 4));

    // head
    canvas.drawCircle(const Offset(100, 92), 44, _fill(const Color(0xFFFFD9B3)));
    canvas.drawCircle(const Offset(100, 92), 44, _stroke(const Color(0xFFC99372), 4));

    // peci/kopiah
    final peci = Path()
      ..moveTo(60, 70)
      ..quadraticBezierTo(60, 48, 100, 48)
      ..quadraticBezierTo(140, 48, 140, 70)
      ..lineTo(140, 76)
      ..lineTo(60, 76)
      ..close();
    canvas.drawPath(peci, _fill(const Color(0xFF1B1840)));
    canvas.drawPath(peci, _stroke(const Color(0xFF0E0A2A), 4));
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(58, 74, 84, 6), const Radius.circular(3)),
      _fill(const Color(0xFF0E0A2A)),
    );

    // star on peci
    _drawStar(canvas, const Offset(100, 60), 6, _fill(const Color(0xFFFFC93C)));

    // cheeks
    _cheek(canvas, const Offset(72, 106));
    _cheek(canvas, const Offset(128, 106));

    _eyesAndMouth(canvas, const Offset(84, 98), const Offset(116, 98), 6, const Offset(86, 116), const Offset(114, 116));
  }

  void _paintAisyah(Canvas canvas) {
    // dress (gamis)
    final dress = Path()
      ..moveTo(56, 180)
      ..quadraticBezierTo(56, 128, 100, 128)
      ..quadraticBezierTo(144, 128, 144, 180)
      ..close();
    canvas.drawPath(dress, _fill(const Color(0xFFFF6F91)));
    canvas.drawPath(dress, _stroke(const Color(0xFFC8456A), 4));

    // arms
    canvas.drawOval(Rect.fromCenter(center: const Offset(56, 156), width: 28, height: 36),
        _fill(const Color(0xFFFF6F91)));
    canvas.drawOval(Rect.fromCenter(center: const Offset(56, 156), width: 28, height: 36),
        _stroke(const Color(0xFFC8456A), 4));
    canvas.drawOval(Rect.fromCenter(center: const Offset(144, 156), width: 28, height: 36),
        _fill(const Color(0xFFFF6F91)));
    canvas.drawOval(Rect.fromCenter(center: const Offset(144, 156), width: 28, height: 36),
        _stroke(const Color(0xFFC8456A), 4));

    // hijab back drape
    final back = Path()
      ..moveTo(52, 80)
      ..quadraticBezierTo(52, 38, 100, 38)
      ..quadraticBezierTo(148, 38, 148, 80)
      ..lineTo(148, 140)
      ..quadraticBezierTo(130, 132, 100, 132)
      ..quadraticBezierTo(70, 132, 52, 140)
      ..close();
    canvas.drawPath(back, _fill(const Color(0xFFFFB7C5)));
    canvas.drawPath(back, _stroke(const Color(0xFFC8456A), 4));

    // face
    canvas.drawOval(Rect.fromCenter(center: const Offset(100, 96), width: 72, height: 76),
        _fill(const Color(0xFFFFD9B3)));
    canvas.drawOval(Rect.fromCenter(center: const Offset(100, 96), width: 72, height: 76),
        _stroke(const Color(0xFFC99372), 4));

    // hijab front
    final front = Path()
      ..moveTo(64, 78)
      ..quadraticBezierTo(64, 48, 100, 48)
      ..quadraticBezierTo(136, 48, 136, 78)
      ..quadraticBezierTo(136, 96, 122, 96)
      ..lineTo(78, 96)
      ..quadraticBezierTo(64, 96, 64, 78)
      ..close();
    canvas.drawPath(front, _fill(const Color(0xFFFFB7C5)));
    canvas.drawPath(front, _stroke(const Color(0xFFC8456A), 4));

    // little flower
    canvas.save();
    canvas.translate(76, 64);
    canvas.drawCircle(Offset.zero, 6, _fill(const Color(0xFFFFC93C)));
    canvas.drawCircle(const Offset(-6, 0), 4, _fill(const Color(0xFFFFC93C)));
    canvas.drawCircle(const Offset(6, 0), 4, _fill(const Color(0xFFFFC93C)));
    canvas.drawCircle(const Offset(0, -6), 4, _fill(const Color(0xFFFFC93C)));
    canvas.drawCircle(const Offset(0, 6), 4, _fill(const Color(0xFFFFC93C)));
    canvas.drawCircle(Offset.zero, 3, _fill(const Color(0xFFE96A12)));
    canvas.restore();

    // cheeks
    _cheek(canvas, const Offset(78, 108), 6);
    _cheek(canvas, const Offset(122, 108), 6);

    _eyesAndMouth(canvas, const Offset(88, 102), const Offset(112, 102), 5.5,
        const Offset(90, 118), const Offset(110, 118), lashes: true);
  }

  void _paintBurpi(Canvas canvas) {
    // body
    canvas.drawOval(Rect.fromCenter(center: const Offset(100, 118), width: 116, height: 112),
        _fill(const Color(0xFF5BC8F7)));
    canvas.drawOval(Rect.fromCenter(center: const Offset(100, 118), width: 116, height: 112),
        _stroke(const Color(0xFF2A8FC4), 4));

    // belly
    canvas.drawOval(Rect.fromCenter(center: const Offset(100, 130), width: 72, height: 60),
        _fill(const Color(0xFFE8F7FF)));

    // wings
    void wing(Offset c, double angle) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(angle * math.pi / 180);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 28, height: 44),
          _fill(const Color(0xFF5BC8F7)));
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 28, height: 44),
          _stroke(const Color(0xFF2A8FC4), 4));
      canvas.restore();
    }
    wing(const Offset(50, 120), -20);
    wing(const Offset(150, 120), 20);

    // turban
    final turban = Path()
      ..moveTo(64, 72)
      ..quadraticBezierTo(64, 50, 100, 50)
      ..quadraticBezierTo(136, 50, 136, 72)
      ..quadraticBezierTo(130, 80, 100, 80)
      ..quadraticBezierTo(70, 80, 64, 72)
      ..close();
    canvas.drawPath(turban, _fill(const Color(0xFFFFFBEA)));
    canvas.drawPath(turban, _stroke(const Color(0xFFE8A916), 4));
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(62, 70, 76, 10), const Radius.circular(5)),
      _fill(const Color(0xFFFFC93C)),
    );

    // eyes
    canvas.drawCircle(const Offset(84, 106), 9, _fill(Colors.white));
    canvas.drawCircle(const Offset(84, 106), 9, _stroke(const Color(0xFF3D2C1E), 3));
    canvas.drawCircle(const Offset(116, 106), 9, _fill(Colors.white));
    canvas.drawCircle(const Offset(116, 106), 9, _stroke(const Color(0xFF3D2C1E), 3));
    canvas.drawCircle(const Offset(86, 108), 5, _fill(const Color(0xFF3D2C1E)));
    canvas.drawCircle(const Offset(118, 108), 5, _fill(const Color(0xFF3D2C1E)));

    // beak
    final beak = Path()
      ..moveTo(92, 124)
      ..lineTo(108, 124)
      ..lineTo(100, 134)
      ..close();
    canvas.drawPath(beak, _fill(const Color(0xFFFFC93C)));
    canvas.drawPath(beak, _stroke(const Color(0xFFE8A916), 3));

    // cheeks
    _cheek(canvas, const Offset(74, 124));
    _cheek(canvas, const Offset(126, 124));

    // feet
    final foot = _stroke(const Color(0xFFE8A916), 4);
    canvas.drawLine(const Offset(88, 172), const Offset(82, 180), foot);
    canvas.drawLine(const Offset(88, 172), const Offset(88, 180), foot);
    canvas.drawLine(const Offset(88, 172), const Offset(94, 180), foot);
    canvas.drawLine(const Offset(112, 172), const Offset(106, 180), foot);
    canvas.drawLine(const Offset(112, 172), const Offset(112, 180), foot);
    canvas.drawLine(const Offset(112, 172), const Offset(118, 180), foot);
  }

  void _paintMimi(Canvas canvas) {
    final tan = const Color(0xFFFFC993);
    final tanDeep = const Color(0xFFC58A4A);

    canvas.drawOval(Rect.fromCenter(center: const Offset(100, 138), width: 100, height: 84),
        _fill(tan));
    canvas.drawOval(Rect.fromCenter(center: const Offset(100, 138), width: 100, height: 84),
        _stroke(tanDeep, 4));

    canvas.drawCircle(const Offset(100, 90), 46, _fill(tan));
    canvas.drawCircle(const Offset(100, 90), 46, _stroke(tanDeep, 4));

    // ears
    void ear(List<Offset> pts) {
      final p = Path()..moveTo(pts[0].dx, pts[0].dy);
      for (var i = 1; i < pts.length; i++) {
        p.lineTo(pts[i].dx, pts[i].dy);
      }
      p.close();
      canvas.drawPath(p, _fill(tan));
      canvas.drawPath(p, _stroke(tanDeep, 4));
    }
    ear([const Offset(60, 62), const Offset(56, 30), const Offset(88, 52)]);
    ear([const Offset(140, 62), const Offset(144, 30), const Offset(112, 52)]);

    // ear pink centers
    final pinkPaint = _fill(const Color(0xFFFF8FA8));
    final earC1 = Path()
      ..moveTo(64, 56)
      ..lineTo(64, 38)
      ..lineTo(80, 50)
      ..close();
    final earC2 = Path()
      ..moveTo(136, 56)
      ..lineTo(136, 38)
      ..lineTo(120, 50)
      ..close();
    canvas.drawPath(earC1, pinkPaint);
    canvas.drawPath(earC2, pinkPaint);

    // stripes
    final stripe = _stroke(tanDeep, 3);
    final p1 = Path()..moveTo(70, 70)..quadraticBezierTo(76, 64, 82, 70);
    final p2 = Path()..moveTo(60, 86)..quadraticBezierTo(68, 82, 74, 86);
    final p3 = Path()..moveTo(130, 86)..quadraticBezierTo(122, 82, 116, 86);
    final p4 = Path()..moveTo(130, 70)..quadraticBezierTo(124, 64, 118, 70);
    canvas.drawPath(p1, stripe);
    canvas.drawPath(p2, stripe);
    canvas.drawPath(p3, stripe);
    canvas.drawPath(p4, stripe);

    // eyes
    canvas.drawOval(Rect.fromCenter(center: const Offset(84, 92), width: 12, height: 16),
        _fill(const Color(0xFF3D2C1E)));
    canvas.drawOval(Rect.fromCenter(center: const Offset(116, 92), width: 12, height: 16),
        _fill(const Color(0xFF3D2C1E)));
    canvas.drawCircle(const Offset(85, 90), 2, _fill(Colors.white));
    canvas.drawCircle(const Offset(117, 90), 2, _fill(Colors.white));

    // nose
    final nose = Path()
      ..moveTo(96, 104)
      ..lineTo(104, 104)
      ..lineTo(100, 110)
      ..close();
    canvas.drawPath(nose, _fill(const Color(0xFFFF8FA8)));
    canvas.drawPath(nose, _stroke(const Color(0xFF3D2C1E), 2));

    // mouth
    final mouth = _stroke(const Color(0xFF3D2C1E), 3);
    final m1 = Path()..moveTo(100, 110)..quadraticBezierTo(100, 116, 92, 118);
    final m2 = Path()..moveTo(100, 110)..quadraticBezierTo(100, 116, 108, 118);
    canvas.drawPath(m1, mouth);
    canvas.drawPath(m2, mouth);

    // whiskers
    final wh = _stroke(const Color(0xFF3D2C1E), 2);
    canvas.drawLine(const Offset(72, 108), const Offset(58, 106), wh);
    canvas.drawLine(const Offset(72, 112), const Offset(58, 114), wh);
    canvas.drawLine(const Offset(128, 108), const Offset(142, 106), wh);
    canvas.drawLine(const Offset(128, 112), const Offset(142, 114), wh);

    // tiny turban
    final turban = Path()
      ..moveTo(64, 50)
      ..quadraticBezierTo(64, 26, 100, 26)
      ..quadraticBezierTo(136, 26, 136, 50)
      ..quadraticBezierTo(130, 56, 100, 56)
      ..quadraticBezierTo(70, 56, 64, 50)
      ..close();
    canvas.drawPath(turban, _fill(const Color(0xFF7B5EA7)));
    canvas.drawPath(turban, _stroke(const Color(0xFF5A3F86), 4));
  }

  void _cheek(Canvas canvas, Offset c, [double r = 7]) {
    canvas.drawCircle(
      c,
      r,
      Paint()..color = const Color(0xB3FF8FA8),
    );
  }

  void _eyesAndMouth(
    Canvas canvas,
    Offset eyeL,
    Offset eyeR,
    double eyeR2,
    Offset mouthA,
    Offset mouthB, {
    bool lashes = false,
  }) {
    final eyeFill = _fill(const Color(0xFF3D2C1E));
    if (mood == MascotMood.sleep) {
      final p = _stroke(const Color(0xFF3D2C1E), 4);
      final a = Path()..moveTo(eyeL.dx - 6, eyeL.dy)..quadraticBezierTo(eyeL.dx, eyeL.dy - 6, eyeL.dx + 6, eyeL.dy);
      final b = Path()..moveTo(eyeR.dx - 6, eyeR.dy)..quadraticBezierTo(eyeR.dx, eyeR.dy - 6, eyeR.dx + 6, eyeR.dy);
      canvas.drawPath(a, p);
      canvas.drawPath(b, p);
    } else {
      canvas.drawCircle(eyeL, eyeR2, eyeFill);
      canvas.drawCircle(eyeR, eyeR2, eyeFill);
      canvas.drawCircle(Offset(eyeL.dx + 2, eyeL.dy - 2), 1.8, _fill(Colors.white));
      canvas.drawCircle(Offset(eyeR.dx + 2, eyeR.dy - 2), 1.8, _fill(Colors.white));
      if (lashes) {
        final l = _stroke(const Color(0xFF3D2C1E), 2.5);
        canvas.drawLine(Offset(eyeL.dx - 6, eyeL.dy - 6), Offset(eyeL.dx - 3, eyeL.dy - 9), l);
        canvas.drawLine(Offset(eyeR.dx + 6, eyeR.dy - 6), Offset(eyeR.dx + 3, eyeR.dy - 9), l);
      }
    }

    // mouth
    if (mood == MascotMood.cheer) {
      final m = Path()
        ..moveTo(mouthA.dx, mouthA.dy)
        ..quadraticBezierTo((mouthA.dx + mouthB.dx) / 2, mouthA.dy + 18, mouthB.dx, mouthB.dy)
        ..lineTo(mouthB.dx - 4, mouthB.dy)
        ..quadraticBezierTo((mouthA.dx + mouthB.dx) / 2, mouthA.dy + 10, mouthA.dx + 4, mouthA.dy)
        ..close();
      canvas.drawPath(m, _fill(const Color(0xFFE63946)));
      canvas.drawPath(m, _stroke(const Color(0xFF3D2C1E), 3));
    } else {
      final m = Path()
        ..moveTo(mouthA.dx + 2, mouthA.dy)
        ..quadraticBezierTo((mouthA.dx + mouthB.dx) / 2, mouthA.dy + 12, mouthB.dx - 2, mouthB.dy);
      canvas.drawPath(m, _stroke(const Color(0xFF3D2C1E), 4));
    }
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 5; i++) {
      final a1 = -math.pi / 2 + i * 2 * math.pi / 5;
      final a2 = a1 + math.pi / 5;
      final p1 = Offset(c.dx + r * math.cos(a1), c.dy + r * math.sin(a1));
      final p2 = Offset(c.dx + r * 0.5 * math.cos(a2), c.dy + r * 0.5 * math.sin(a2));
      if (i == 0) {
        path.moveTo(p1.dx, p1.dy);
      } else {
        path.lineTo(p1.dx, p1.dy);
      }
      path.lineTo(p2.dx, p2.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MascotPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.mood != mood;
}

class MascotAvatar extends StatelessWidget {
  final MascotKind kind;
  final double size;
  final Color bg;
  final Color? ring;

  const MascotAvatar({
    super.key,
    required this.kind,
    this.size = 56,
    this.bg = const Color(0xFFFFF4E6),
    this.ring,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: ring != null ? Border.all(color: ring!, width: 4) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Mascot(kind: kind, size: size - 6, floatAnim: false),
      ),
    );
  }
}
