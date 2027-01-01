import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// شريط ترويسة مشترك لصفحات المرح الفرعية (قصص مصورة، أناشيد وأغاني، ارسم ولون).
class FunSubTopBar extends StatelessWidget {
  const FunSubTopBar({
    super.key,
    required this.title,
    required this.onBack,
    required this.muted,
    required this.onToggleMute,
    this.leadingIcon,
    this.showBrand = true,
  });

  final String title;
  final VoidCallback onBack;
  final bool muted;
  final VoidCallback onToggleMute;
  final Widget? leadingIcon;
  final bool showBrand;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        if (showBrand) ...<Widget>[
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.sun,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppColors.ink, width: 2.5),
              boxShadow: AppShadows.hardSm,
            ),
            child: const Text(
              'ع',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
                height: 1,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (leadingIcon != null) ...<Widget>[
          leadingIcon!,
          const SizedBox(width: 6),
        ],
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: onToggleMute,
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: muted ? AppColors.bubble : AppColors.leaf,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: 2.4),
              boxShadow: AppShadows.hardSm,
            ),
            child: Icon(
              muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              size: 18,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onBack,
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppColors.ink, width: 2.4),
              boxShadow: AppShadows.hardSm,
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              size: 19,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

/// أيقونة القصة المصغّرة بجانب العنوان.
class MiniBookIcon extends StatelessWidget {
  const MiniBookIcon({super.key, this.size = 24});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MiniBookPainter()),
    );
  }
}

class _MiniBookPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.24, w * 0.84, h * 0.62),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFB4A4EE),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.18, w * 0.36, h * 0.60),
        const Radius.circular(3),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.50, h * 0.18, w * 0.36, h * 0.60),
        const Radius.circular(3),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.18, w * 0.36, h * 0.60),
        const Radius.circular(3),
      ),
      stroke,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.50, h * 0.18, w * 0.36, h * 0.60),
        const Radius.circular(3),
      ),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// مشهد الأسد الصغير الشجاع (قصة اليوم).
class LionStoryArt extends StatelessWidget {
  const LionStoryArt({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _LionStoryPainter());
  }
}

class _LionStoryPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round;

    // السماء والعشب.
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFFBDE6FA));
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.68, w, h * 0.32),
      Paint()..color = const Color(0xFF91D168),
    );
    // جذع الشجرة وأوراقها (يسار).
    canvas.drawRect(
      Rect.fromLTWH(w * 0.08, h * 0.25, w * 0.16, h * 0.48),
      Paint()..color = const Color(0xFFB87F50),
    );
    canvas.drawCircle(Offset(w * 0.18, h * 0.18), w * 0.26, Paint()..color = const Color(0xFF56A84C));

    // عصفور أزرق لطيف يطير.
    final Offset bird = Offset(w * 0.78, h * 0.22);
    canvas.drawOval(
      Rect.fromCenter(center: bird, width: w * 0.20, height: h * 0.14),
      Paint()..color = const Color(0xFF5AB6E8),
    );
    canvas.drawOval(
      Rect.fromCenter(center: bird, width: w * 0.20, height: h * 0.14),
      stroke,
    );

    // الأسد الصغير المبتسم.
    final Offset lionCenter = Offset(w * 0.50, h * 0.48);
    // الذيل.
    canvas.drawArc(
      Rect.fromLTWH(w * 0.26, h * 0.60, w * 0.18, h * 0.22),
      math.pi * 0.5,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFE09F3E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
    // الجسم.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.72), width: w * 0.32, height: h * 0.28),
      Paint()..color = const Color(0xFFF6C25B),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.72), width: w * 0.32, height: h * 0.28),
      stroke,
    );
    // عرف الأسد المتموّج.
    for (int i = 0; i < 8; i++) {
      final double a = i * math.pi / 4;
      canvas.drawCircle(
        Offset(lionCenter.dx + math.cos(a) * w * 0.16, lionCenter.dy + math.sin(a) * h * 0.14),
        w * 0.10,
        Paint()..color = const Color(0xFFD9772B),
      );
    }
    canvas.drawCircle(lionCenter, w * 0.19, Paint()..color = const Color(0xFFD9772B));
    canvas.drawCircle(lionCenter, w * 0.19, stroke);
    // الوجه.
    canvas.drawCircle(lionCenter, w * 0.14, Paint()..color = const Color(0xFFF9D076));
    canvas.drawCircle(lionCenter, w * 0.14, stroke);
    // العيون والأنف والابتسامة.
    final Paint dot = Paint()..color = AppColors.ink;
    canvas.drawCircle(Offset(lionCenter.dx - w * 0.05, lionCenter.dy - h * 0.02), 2.0, dot);
    canvas.drawCircle(Offset(lionCenter.dx + w * 0.05, lionCenter.dy - h * 0.02), 2.0, dot);
    canvas.drawCircle(Offset(lionCenter.dx, lionCenter.dy + h * 0.02), 2.4, dot);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(lionCenter.dx, lionCenter.dy + h * 0.04), width: 10, height: 7),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// مشهد السلحفاة والأرنب في السباق.
class TurtleRabbitArt extends StatelessWidget {
  const TurtleRabbitArt({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _TurtleRabbitPainter());
  }
}

class _TurtleRabbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFFCFF2FC));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.62, w, h * 0.38), Paint()..color = const Color(0xFFF3D59B));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.56, w, h * 0.12), Paint()..color = const Color(0xFF93D16A));

    // السلحفاة (يسار).
    final Offset tPos = Offset(w * 0.34, h * 0.58);
    canvas.drawOval(Rect.fromCenter(center: tPos, width: w * 0.28, height: h * 0.24), Paint()..color = const Color(0xFF3E9B52));
    canvas.drawOval(Rect.fromCenter(center: tPos, width: w * 0.28, height: h * 0.24), stroke);
    canvas.drawCircle(Offset(tPos.dx + w * 0.16, tPos.dy - h * 0.04), w * 0.08, Paint()..color = const Color(0xFF8CD17D));
    canvas.drawCircle(Offset(tPos.dx + w * 0.16, tPos.dy - h * 0.04), w * 0.08, stroke);
    canvas.drawCircle(Offset(tPos.dx + w * 0.18, tPos.dy - h * 0.05), 1.6, Paint()..color = AppColors.ink);

    // الأرنب (يمين).
    final Offset rPos = Offset(w * 0.72, h * 0.56);
    canvas.drawOval(Rect.fromCenter(center: Offset(rPos.dx - w * 0.03, rPos.dy - h * 0.22), width: w * 0.07, height: h * 0.22), Paint()..color = const Color(0xFFEDE2D0));
    canvas.drawOval(Rect.fromCenter(center: Offset(rPos.dx + w * 0.04, rPos.dy - h * 0.20), width: w * 0.07, height: h * 0.20), Paint()..color = const Color(0xFFEDE2D0));
    canvas.drawOval(Rect.fromCenter(center: Offset(rPos.dx, rPos.dy + h * 0.05), width: w * 0.22, height: h * 0.24), Paint()..color = const Color(0xFFEDE2D0));
    canvas.drawOval(Rect.fromCenter(center: Offset(rPos.dx, rPos.dy + h * 0.05), width: w * 0.22, height: h * 0.24), stroke);
    canvas.drawCircle(Offset(rPos.dx, rPos.dy - h * 0.08), w * 0.10, Paint()..color = const Color(0xFFEDE2D0));
    canvas.drawCircle(Offset(rPos.dx, rPos.dy - h * 0.08), w * 0.10, stroke);
    canvas.drawCircle(Offset(rPos.dx - w * 0.03, rPos.dy - h * 0.09), 1.5, Paint()..color = AppColors.ink);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// مشهد العصفور والأفراخ في العش.
class BirdNestArt extends StatelessWidget {
  const BirdNestArt({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _BirdNestPainter());
  }
}

class _BirdNestPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFFCDEFFD));
    canvas.drawCircle(Offset(w * 0.85, h * 0.22), w * 0.30, Paint()..color = const Color(0xFF6BBF59));
    // غصن الشجرة.
    canvas.drawLine(
      Offset(0, h * 0.66),
      Offset(w, h * 0.72),
      Paint()
        ..color = const Color(0xFF9C6644)
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );
    // العصفورة الأم (يسار).
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.30, h * 0.44), width: w * 0.28, height: h * 0.24), Paint()..color = const Color(0xFF4BA3E3));
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.30, h * 0.44), width: w * 0.28, height: h * 0.24), stroke);
    canvas.drawCircle(Offset(w * 0.36, h * 0.39), 1.8, Paint()..color = AppColors.ink);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.43, h * 0.40)
        ..lineTo(w * 0.50, h * 0.43)
        ..lineTo(w * 0.43, h * 0.46)
        ..close(),
      Paint()..color = AppColors.sun,
    );
    // العش والأفراخ الصغيرة (يمين).
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.68, h * 0.62), width: w * 0.38, height: h * 0.20), Paint()..color = const Color(0xFFC08457));
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.68, h * 0.62), width: w * 0.38, height: h * 0.20), stroke);
    canvas.drawCircle(Offset(w * 0.61, h * 0.50), w * 0.085, Paint()..color = const Color(0xFF60B6F2));
    canvas.drawCircle(Offset(w * 0.74, h * 0.51), w * 0.08, Paint()..color = const Color(0xFF60B6F2));
    canvas.drawCircle(Offset(w * 0.61, h * 0.50), w * 0.085, stroke);
    canvas.drawCircle(Offset(w * 0.74, h * 0.51), w * 0.08, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// مشهد رحلة الفضاء والصاروخ.
class SpaceRocketArt extends StatelessWidget {
  const SpaceRocketArt({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _SpaceRocketPainter());
  }
}

class _SpaceRocketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeJoin = StrokeJoin.round;

    // سماء الفضاء البنفسجية.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF2B1B54), Color(0xFF4F3482)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    // نجوم صغيرة.
    for (final Offset s in <Offset>[
      Offset(w * 0.16, h * 0.22),
      Offset(w * 0.56, h * 0.18),
      Offset(w * 0.84, h * 0.30),
      Offset(w * 0.22, h * 0.78),
      Offset(w * 0.80, h * 0.78),
    ]) {
      canvas.drawCircle(s, 2.2, Paint()..color = AppColors.sun);
    }
    // كوكب بحلقة.
    canvas.drawCircle(Offset(w * 0.22, h * 0.34), w * 0.11, Paint()..color = const Color(0xFFF6AE55));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.22, h * 0.34), width: w * 0.30, height: h * 0.08),
      Paint()
        ..color = const Color(0xFFFFD88A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    // الصاروخ المبتسم.
    canvas.save();
    canvas.translate(w * 0.56, h * 0.54);
    canvas.rotate(-0.65);
    // لهب.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, h * 0.28), width: w * 0.16, height: h * 0.22),
      Paint()..color = const Color(0xFFFF7A3D),
    );
    // الجسم.
    final RRect body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w * 0.28, height: h * 0.52),
      Radius.circular(w * 0.14),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFFEAF2F8));
    canvas.drawRRect(body, stroke);
    // الرأس الأحمر.
    final Path nose = Path()
      ..moveTo(-w * 0.12, -h * 0.18)
      ..quadraticBezierTo(0, -h * 0.38, w * 0.12, -h * 0.18)
      ..close();
    canvas.drawPath(nose, Paint()..color = const Color(0xFFFF5A65));
    canvas.drawPath(nose, stroke);
    // النافذة المبتسمة.
    canvas.drawCircle(Offset.zero, w * 0.085, Paint()..color = const Color(0xFF93E1FF));
    canvas.drawCircle(Offset.zero, w * 0.085, stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// مشهد الفيل الصغير فرحان في البركة مع الكرة.
class ElephantArt extends StatelessWidget {
  const ElephantArt({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _ElephantPainter());
  }
}

class _ElephantPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFFE4D8FA));
    // البركة الزرقاء.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.80), width: w * 0.92, height: h * 0.38),
      Paint()..color = const Color(0xFF8FD3F4),
    );
    // الفيل الصغير.
    final Offset ePos = Offset(w * 0.44, h * 0.50);
    canvas.drawCircle(Offset(ePos.dx - w * 0.15, ePos.dy - h * 0.06), w * 0.13, Paint()..color = const Color(0xFFAAB8C5));
    canvas.drawCircle(Offset(ePos.dx - w * 0.15, ePos.dy - h * 0.06), w * 0.13, stroke);
    canvas.drawOval(Rect.fromCenter(center: Offset(ePos.dx, ePos.dy + h * 0.10), width: w * 0.34, height: h * 0.30), Paint()..color = const Color(0xFFB8C4D0));
    canvas.drawOval(Rect.fromCenter(center: Offset(ePos.dx, ePos.dy + h * 0.10), width: w * 0.34, height: h * 0.30), stroke);
    canvas.drawCircle(Offset(ePos.dx + w * 0.04, ePos.dy - h * 0.05), w * 0.16, Paint()..color = const Color(0xFFB8C4D0));
    canvas.drawCircle(Offset(ePos.dx + w * 0.04, ePos.dy - h * 0.05), w * 0.16, stroke);
    canvas.drawCircle(Offset(ePos.dx + w * 0.10, ePos.dy - h * 0.08), 2.0, Paint()..color = AppColors.ink);
    // كرة شاطئ ملوّنة.
    final Offset ball = Offset(w * 0.78, h * 0.58);
    canvas.drawCircle(ball, w * 0.10, Paint()..color = const Color(0xFFFF5A65));
    canvas.drawArc(
      Rect.fromCircle(center: ball, radius: w * 0.10),
      -math.pi / 2,
      math.pi,
      true,
      Paint()..color = AppColors.sun,
    );
    canvas.drawCircle(ball, w * 0.10, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// عصفور لطيف بسماعات بجانب عنوان «أناشيد وأغاني».
class SingingBirdBadge extends StatelessWidget {
  const SingingBirdBadge({super.key, this.size = 42});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SingingBirdPainter()),
    );
  }
}

class _SingingBirdPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeJoin = StrokeJoin.round;

    final Offset c = Offset(w * 0.46, h * 0.56);
    canvas.drawOval(Rect.fromCenter(center: c, width: w * 0.56, height: h * 0.48), Paint()..color = const Color(0xFFFF9E6D));
    canvas.drawOval(Rect.fromCenter(center: c, width: w * 0.56, height: h * 0.48), stroke);
    // السماعات الخضراء.
    canvas.drawArc(
      Rect.fromCenter(center: Offset(c.dx, c.dy - h * 0.06), width: w * 0.46, height: h * 0.42),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    canvas.drawCircle(Offset(c.dx + w * 0.14, c.dy - h * 0.02), w * 0.10, Paint()..color = const Color(0xFF10B981));
    canvas.drawCircle(Offset(c.dx + w * 0.14, c.dy - h * 0.02), w * 0.10, stroke);
    // العين والمنقار.
    canvas.drawCircle(Offset(c.dx - w * 0.12, c.dy - h * 0.04), 2.1, Paint()..color = AppColors.ink);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - w * 0.28, c.dy)
        ..lineTo(c.dx - w * 0.40, c.dy + h * 0.05)
        ..lineTo(c.dx - w * 0.26, c.dy + h * 0.10)
        ..close(),
      Paint()..color = AppColors.sun,
    );
    // نغمة موسيقية صغيرة.
    canvas.drawCircle(Offset(w * 0.80, h * 0.28), 3.0, Paint()..color = AppColors.aqua);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// نجمة مبتسمة تغنّي بالميكروفون في كارت مشغّل الأناشيد.
class SingingStarArt extends StatelessWidget {
  const SingingStarArt({super.key, this.size = 92});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SingingStarPainter()),
    );
  }
}

class _SingingStarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w * 0.46, h * 0.54);

    // نغمات ملوّنة حول النجمة.
    canvas.drawCircle(Offset(w * 0.16, h * 0.26), 4, Paint()..color = const Color(0xFF4ADEFF));
    canvas.drawCircle(Offset(w * 0.84, h * 0.22), 4, Paint()..color = AppColors.sun);
    canvas.drawCircle(Offset(w * 0.86, h * 0.58), 3.5, Paint()..color = const Color(0xFFA855F7));

    // جسم النجمة الصفراء.
    final List<Offset> pts = <Offset>[];
    for (int i = 0; i < 10; i++) {
      final double r = i.isEven ? w * 0.39 : w * 0.21;
      final double a = -math.pi / 2 + i * math.pi / 5 - 0.12;
      pts.add(Offset(center.dx + math.cos(a) * r, center.dy + math.sin(a) * r));
    }
    final Path star = Path();
    for (int i = 0; i < pts.length; i++) {
      final Offset prev = pts[(i - 1 + pts.length) % pts.length];
      final Offset curr = pts[i];
      final Offset next = pts[(i + 1) % pts.length];
      final Offset s = Offset.lerp(prev, curr, 0.72)!;
      final Offset e = Offset.lerp(curr, next, 0.28)!;
      if (i == 0) {
        star.moveTo(s.dx, s.dy);
      } else {
        star.lineTo(s.dx, s.dy);
      }
      star.quadraticBezierTo(curr.dx, curr.dy, e.dx, e.dy);
    }
    star.close();
    canvas.drawPath(star, Paint()..color = AppColors.sun);
    canvas.drawPath(
      star,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round,
    );

    // عيون سعيدة وفم يغنّي.
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(center.dx - w * 0.09, center.dy - h * 0.04), width: 10, height: 8),
      math.pi * 1.1,
      math.pi * 0.8,
      false,
      stroke,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(center.dx + w * 0.09, center.dy - h * 0.06), width: 10, height: 8),
      math.pi * 1.1,
      math.pi * 0.8,
      false,
      stroke,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(center.dx + 1, center.dy + h * 0.07), width: 12, height: 11),
      Paint()..color = const Color(0xFFFF5A65),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(center.dx + 1, center.dy + h * 0.07), width: 12, height: 11),
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // ميكروفون صغير في يد النجمة.
    canvas.save();
    canvas.translate(w * 0.68, h * 0.68);
    canvas.rotate(-0.55);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(0, 8), width: 8, height: 22), const Radius.circular(3)),
      Paint()..color = const Color(0xFF334155),
    );
    canvas.drawCircle(const Offset(0, -6), 7, Paint()..color = const Color(0xFFCBD5E1));
    canvas.drawCircle(
      const Offset(0, -6),
      7,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// مصغّرات قائمة الأناشيد الثلاث.
class NumbersSongThumb extends StatelessWidget {
  const NumbersSongThumb({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFF3B82F6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.ink, width: 2.2),
      ),
      alignment: Alignment.center,
      child: const Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          '1 2 3\n4 5 6',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 13.5,
            fontWeight: FontWeight.w900,
            color: AppColors.sun,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

class FarmSongThumb extends StatelessWidget {
  const FarmSongThumb({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFF81C766),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.ink, width: 2.2),
      ),
      alignment: Alignment.center,
      child: const Text(
        '🐮🐔\n🐑🐴',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 16, height: 1.2),
      ),
    );
  }
}

class MorningSongThumb extends StatelessWidget {
  const MorningSongThumb({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFFFB74D),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.ink, width: 2.2),
      ),
      child: CustomPaint(painter: _MorningThumbPainter()),
    );
  }
}

class _MorningThumbPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height * 0.45);
    canvas.drawCircle(c, 14, Paint()..color = AppColors.sun);
    canvas.drawCircle(
      c,
      14,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawCircle(Offset(c.dx - 4, c.dy - 2), 1.6, Paint()..color = AppColors.ink);
    canvas.drawCircle(Offset(c.dx + 4, c.dy - 2), 1.6, Paint()..color = AppColors.ink);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(c.dx, c.dy + 2), width: 9, height: 6),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.72, size.width, size.height * 0.28),
      Paint()..color = const Color(0xFF4ADE80),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
