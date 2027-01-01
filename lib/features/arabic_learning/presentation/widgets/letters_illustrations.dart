import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// نجمة بريق صغيرة ذهبية بحد كحلي (بجانب عنوان «الحروف العربية» والبانر السفلي).
class MiniSparkle extends StatelessWidget {
  const MiniSparkle({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MiniSparklePainter()),
    );
  }
}

class _MiniSparklePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // النجمة الكبيرة المائلة قليلًا.
    final Path big = _fourPointStar(
      Offset(w * 0.48, h * 0.54),
      rx: w * 0.36,
      ry: h * 0.42,
    );
    canvas.drawPath(big, Paint()..color = AppColors.sun);
    canvas.drawPath(
      big,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );

    // نقطة بريق صغيرة أعلى اليمين.
    final Path dot = _fourPointStar(
      Offset(w * 0.84, h * 0.22),
      rx: w * 0.12,
      ry: h * 0.14,
    );
    canvas.drawPath(dot, Paint()..color = AppColors.sun);
  }

  Path _fourPointStar(Offset c, {required double rx, required double ry}) {
    return Path()
      ..moveTo(c.dx, c.dy - ry)
      ..quadraticBezierTo(c.dx + rx * 0.18, c.dy - ry * 0.18, c.dx + rx, c.dy)
      ..quadraticBezierTo(c.dx + rx * 0.18, c.dy + ry * 0.18, c.dx, c.dy + ry)
      ..quadraticBezierTo(c.dx - rx * 0.18, c.dy + ry * 0.18, c.dx - rx, c.dy)
      ..quadraticBezierTo(c.dx - rx * 0.18, c.dy - ry * 0.18, c.dx, c.dy - ry)
      ..close();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// شارة علامة الصح الصفراء التي تظهر أعلى يسار كارت الحرف بعد سماعه.
class LetterCheckBadge extends StatelessWidget {
  const LetterCheckBadge({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.sun,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: 2),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: AppColors.inkShadow, offset: Offset(1, 1.5)),
        ],
      ),
      child: Icon(
        Icons.check_rounded,
        size: size * 0.64,
        color: AppColors.ink,
      ),
    );
  }
}

/// قلم أصفر مبتسم بجانب كأس صغير ذهبي في كارت التقدّم لشاشة الحروف.
class SmilingPencilArt extends StatelessWidget {
  const SmilingPencilArt({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SmilingPencilPainter()),
    );
  }
}

class _SmilingPencilPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // كأس ذهبي صغير لطيف خلف القلم.
    _drawMiniTrophy(canvas, Offset(w * 0.24, h * 0.26), w * 0.28);

    // بريقان صغيران.
    final Paint sparkPaint = Paint()
      ..color = AppColors.sun
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.88, h * 0.72),
      Offset(w * 0.88, h * 0.84),
      sparkPaint,
    );
    canvas.drawLine(
      Offset(w * 0.82, h * 0.78),
      Offset(w * 0.94, h * 0.78),
      sparkPaint,
    );

    // القلم المبتسم المائل.
    canvas.save();
    canvas.translate(w * 0.60, h * 0.50);
    canvas.rotate(0.42);

    final double bw = w * 0.34;
    final double bh = h * 0.56;
    final Rect body = Rect.fromCenter(center: Offset.zero, width: bw, height: bh);
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    // الممحاة الوردية.
    final RRect eraser = RRect.fromRectAndCorners(
      Rect.fromLTWH(body.left, body.top - bh * 0.22, bw, bh * 0.22),
      topLeft: Radius.circular(bw * 0.35),
      topRight: Radius.circular(bw * 0.35),
    );
    canvas.drawRRect(eraser, Paint()..color = const Color(0xFFFF85A1));
    canvas.drawRRect(eraser, stroke);

    // شريط معدني رمادي فاتح.
    final Rect ferrule = Rect.fromLTWH(body.left, body.top - bh * 0.05, bw, bh * 0.11);
    canvas.drawRect(ferrule, Paint()..color = const Color(0xFFE2E8F0));
    canvas.drawRect(ferrule, stroke);

    // جسم القلم الذهبي.
    canvas.drawRect(body, Paint()..color = AppColors.sun);
    canvas.drawRect(body, stroke);

    // السن الخشبي.
    final Path tip = Path()
      ..moveTo(body.left, body.bottom)
      ..lineTo(body.right, body.bottom)
      ..lineTo(0, body.bottom + bh * 0.32)
      ..close();
    canvas.drawPath(tip, Paint()..color = const Color(0xFFFFE4C4));
    canvas.drawPath(tip, stroke);

    // رأس الرصاص.
    final Path lead = Path()
      ..moveTo(-bw * 0.18, body.bottom + bh * 0.20)
      ..lineTo(bw * 0.18, body.bottom + bh * 0.20)
      ..lineTo(0, body.bottom + bh * 0.32)
      ..close();
    canvas.drawPath(lead, Paint()..color = AppColors.ink);

    // وجه القلم المبتسم.
    final Paint eyePaint = Paint()..color = AppColors.ink;
    canvas.drawCircle(Offset(-bw * 0.20, bh * 0.04), bw * 0.08, eyePaint);
    canvas.drawCircle(Offset(bw * 0.20, bh * 0.04), bw * 0.08, eyePaint);

    // خدود وردية.
    final Paint cheekPaint = Paint()..color = const Color(0xFFFF8F7A);
    canvas.drawCircle(Offset(-bw * 0.30, bh * 0.12), bw * 0.075, cheekPaint);
    canvas.drawCircle(Offset(bw * 0.30, bh * 0.12), bw * 0.075, cheekPaint);

    // ابتسامة صغيرة.
    canvas.drawArc(
      Rect.fromCenter(center: Offset(0, bh * 0.10), width: bw * 0.28, height: bh * 0.16),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  void _drawMiniTrophy(Canvas canvas, Offset center, double size) {
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round;

    final Rect cupRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy - size * 0.08),
      width: size * 0.68,
      height: size * 0.56,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cupRect.left, cupRect.center.dy),
        width: size * 0.28,
        height: size * 0.30,
      ),
      stroke,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cupRect.right, cupRect.center.dy),
        width: size * 0.28,
        height: size * 0.30,
      ),
      stroke,
    );
    final Path cup = Path()
      ..moveTo(cupRect.left, cupRect.top)
      ..lineTo(cupRect.right, cupRect.top)
      ..quadraticBezierTo(cupRect.right, cupRect.bottom, cupRect.center.dx, cupRect.bottom)
      ..quadraticBezierTo(cupRect.left, cupRect.bottom, cupRect.left, cupRect.top)
      ..close();
    canvas.drawPath(cup, Paint()..color = AppColors.sun);
    canvas.drawPath(cup, stroke);

    final RRect base = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, cupRect.bottom + size * 0.22),
        width: size * 0.52,
        height: size * 0.20,
      ),
      const Radius.circular(2),
    );
    canvas.drawRRect(base, Paint()..color = const Color(0xFFF5A623));
    canvas.drawRRect(base, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// شريط تقدّم بألوان قوس قزح مع نجمة صغيرة مبتسمة تتحرك مع التقدّم (RTL).
class RainbowProgressBar extends StatelessWidget {
  const RainbowProgressBar({super.key, required this.progress});

  /// نسبة الإنجاز بين 0.0 و 1.0.
  final double progress;

  @override
  Widget build(BuildContext context) {
    final double clamped = progress.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        const double starSize = 28;
        final double effective = clamped == 0 ? 0.06 : clamped;
        final double fillWidth = (width * effective).clamp(starSize * 0.5, width);
        // في اتجاه RTL: النجمة تبدأ من اليمين وتتحرك لليسار مع زيادة الإنجاز.
        final double starRight = (fillWidth - starSize * 0.5).clamp(
          0.0,
          math.max(0.0, width - starSize),
        );

        return SizedBox(
          height: starSize,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: <Widget>[
              // مسار الخلفية الرمادي الفاتح بحد كحلي.
              Container(
                width: width,
                height: 13,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7EDF5),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.ink, width: 2.1),
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    width: fillWidth,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: const LinearGradient(
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                        colors: <Color>[
                          Color(0xFF17A97C),
                          Color(0xFF2CC493),
                          Color(0xFFFFD233),
                          Color(0xFFFF9E3D),
                          Color(0xFFFF5A65),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // النجمة المبتسمة فوق نهاية شريط التقدّم.
              PositionedDirectional(
                start: starRight,
                child: const _MiniSmilingStar(size: starSize),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MiniSmilingStar extends StatelessWidget {
  const _MiniSmilingStar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MiniSmilingStarPainter()),
    );
  }
}

class _MiniSmilingStarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final double outer = size.width * 0.48;
    final double inner = size.width * 0.27;
    final List<Offset> pts = <Offset>[];
    for (int i = 0; i < 10; i++) {
      final double r = i.isEven ? outer : inner;
      final double a = -math.pi / 2 + i * math.pi / 5;
      pts.add(Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r));
    }
    final Path p = Path();
    for (int i = 0; i < pts.length; i++) {
      final Offset prev = pts[(i - 1 + pts.length) % pts.length];
      final Offset curr = pts[i];
      final Offset next = pts[(i + 1) % pts.length];
      final Offset s = Offset.lerp(prev, curr, 0.72)!;
      final Offset e = Offset.lerp(curr, next, 0.28)!;
      if (i == 0) {
        p.moveTo(s.dx, s.dy);
      } else {
        p.lineTo(s.dx, s.dy);
      }
      p.quadraticBezierTo(curr.dx, curr.dy, e.dx, e.dy);
    }
    p.close();

    canvas.drawPath(p, Paint()..color = AppColors.sun);
    canvas.drawPath(
      p,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..strokeJoin = StrokeJoin.round,
    );

    final Paint dot = Paint()..color = AppColors.ink;
    canvas.drawCircle(Offset(c.dx - size.width * 0.11, c.dy - size.height * 0.03), 1.4, dot);
    canvas.drawCircle(Offset(c.dx + size.width * 0.11, c.dy - size.height * 0.03), 1.4, dot);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(c.dx, c.dy + size.height * 0.04), width: 7, height: 5),
      0.2,
      math.pi - 0.4,
      false,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
