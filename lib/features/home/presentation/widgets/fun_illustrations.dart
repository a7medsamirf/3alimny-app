import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// أيقونة الوجه المبتسم الصفراء لشريط التنقل السفلي (المرح).
class FunNavIcon extends StatelessWidget {
  const FunNavIcon({super.key, this.active = false, this.size = 28});

  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _FunNavIconPainter(active: active)),
    );
  }
}

class _FunNavIconPainter extends CustomPainter {
  _FunNavIconPainter({required this.active});

  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final double r = size.width * 0.42;

    canvas.drawCircle(
      c,
      r,
      Paint()..color = active ? AppColors.sun : const Color(0xFFFFE27A),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // عيون سعيدة مقوّسة.
    final Paint eyeStroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(c.dx - r * 0.36, c.dy - r * 0.14), width: r * 0.34, height: r * 0.30),
      math.pi * 1.1,
      math.pi * 0.8,
      false,
      eyeStroke,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(c.dx + r * 0.36, c.dy - r * 0.14), width: r * 0.34, height: r * 0.30),
      math.pi * 1.1,
      math.pi * 0.8,
      false,
      eyeStroke,
    );

    // ابتسامة عريضة لطيفة.
    final Path smile = Path()
      ..moveTo(c.dx - r * 0.44, c.dy + r * 0.14)
      ..lineTo(c.dx + r * 0.44, c.dy + r * 0.14)
      ..quadraticBezierTo(c.dx, c.dy + r * 0.72, c.dx - r * 0.44, c.dy + r * 0.14)
      ..close();
    canvas.drawPath(smile, Paint()..color = active ? AppColors.bubble : const Color(0xFFFF8C7A));
    canvas.drawPath(
      smile,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _FunNavIconPainter oldDelegate) =>
      oldDelegate.active != active;
}

/// نجمة مبتسمة ترتدي قبعة احتفال ملوّنة (بجانب عنوان «المرح»).
class PartyStarMascot extends StatelessWidget {
  const PartyStarMascot({super.key, this.size = 58});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PartyStarPainter()),
    );
  }
}

class _PartyStarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w * 0.46, h * 0.58);

    // قصاصات احتفال حول النجمة.
    canvas.drawCircle(Offset(w * 0.10, h * 0.32), w * 0.045, Paint()..color = AppColors.bubble);
    canvas.drawCircle(Offset(w * 0.88, h * 0.30), w * 0.04, Paint()..color = AppColors.aqua);
    canvas.drawCircle(Offset(w * 0.90, h * 0.66), w * 0.038, Paint()..color = AppColors.leaf);
    canvas.drawLine(
      Offset(w * 0.14, h * 0.16),
      Offset(w * 0.24, h * 0.24),
      Paint()
        ..color = AppColors.leaf
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(w * 0.74, h * 0.10),
      Offset(w * 0.80, h * 0.20),
      Paint()
        ..color = AppColors.tangerine
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // جسم النجمة الصفراء.
    final Path star = _roundedStar(center, w * 0.36, w * 0.20, 5, -math.pi / 2 + 0.08);
    canvas.drawPath(star, Paint()..color = AppColors.sun);
    canvas.drawPath(
      star,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );

    // قبعة الاحتفال أعلى النجمة.
    canvas.save();
    canvas.translate(w * 0.58, h * 0.24);
    canvas.rotate(0.42);
    final Path hat = Path()
      ..moveTo(-w * 0.13, h * 0.12)
      ..lineTo(0, -h * 0.17)
      ..lineTo(w * 0.13, h * 0.12)
      ..close();
    canvas.drawPath(hat, Paint()..color = AppColors.bubble);
    canvas.drawLine(
      Offset(-w * 0.08, h * 0.02),
      Offset(w * 0.08, h * 0.02),
      Paint()
        ..color = AppColors.sun
        ..strokeWidth = 2.4,
    );
    canvas.drawPath(
      hat,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(Offset(0, -h * 0.18), w * 0.048, Paint()..color = AppColors.sun);
    canvas.drawCircle(
      Offset(0, -h * 0.18),
      w * 0.048,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.restore();

    // الوجه السعيد.
    final Paint dot = Paint()..color = AppColors.ink;
    canvas.drawCircle(Offset(center.dx - w * 0.09, center.dy - h * 0.02), w * 0.032, dot);
    canvas.drawCircle(Offset(center.dx + w * 0.09, center.dy - h * 0.02), w * 0.032, dot);
    canvas.drawCircle(Offset(center.dx - w * 0.15, center.dy + h * 0.05), w * 0.036, Paint()..color = const Color(0xFFFF8F7A));
    canvas.drawCircle(Offset(center.dx + w * 0.15, center.dy + h * 0.05), w * 0.036, Paint()..color = const Color(0xFFFF8F7A));
    canvas.drawArc(
      Rect.fromCenter(center: Offset(center.dx, center.dy + h * 0.04), width: w * 0.16, height: h * 0.12),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// عجلة الحظ الملوّنة بـ ٨ شرائح، مركز مبتسم، ومؤشر علوي.
class LuckyWheelArt extends StatelessWidget {
  const LuckyWheelArt({
    super.key,
    required this.angle,
    this.size = 112,
  });

  final double angle;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: <Widget>[
          Transform.rotate(
            angle: angle,
            child: CustomPaint(
              size: Size(size * 0.88, size * 0.88),
              painter: _LuckyWheelPainter(),
            ),
          ),
          // مركز العجلة المبتسم الثابت.
          Container(
            width: size * 0.30,
            height: size * 0.30,
            decoration: BoxDecoration(
              color: AppColors.sun,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: 2.2),
            ),
            child: CustomPaint(painter: _MiniFacePainter()),
          ),
          // المؤشر العلوي.
          Positioned(
            top: 0,
            child: CustomPaint(
              size: Size(size * 0.18, size * 0.18),
              painter: _PointerPainter(),
            ),
          ),
          // نجمة صغيرة مبتسمة أسفل يمين العجلة.
          Positioned(
            right: -4,
            bottom: 2,
            child: CustomPaint(
              size: Size(size * 0.36, size * 0.36),
              painter: _CornerStarMascotPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _LuckyWheelPainter extends CustomPainter {
  static const List<Color> _sliceColors = <Color>[
    Color(0xFFFF5A65),
    Color(0xFF10B981),
    Color(0xFF3E6FC4),
    Color(0xFFFFD233),
    Color(0xFFFF9E3D),
    Color(0xFF17A97C),
    Color(0xFF2563EB),
    Color(0xFFFF6B6B),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width * 0.46;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    // الإطار الخارجي الذهبي السميك.
    canvas.drawCircle(center, radius + 4, Paint()..color = const Color(0xFFFFB703));
    canvas.drawCircle(
      center,
      radius + 4,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    final double sweep = (2 * math.pi) / _sliceColors.length;
    final Paint divider = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    for (int i = 0; i < _sliceColors.length; i++) {
      final double start = i * sweep - math.pi / 2;
      canvas.drawArc(rect, start, sweep, true, Paint()..color = _sliceColors[i]);
      canvas.drawArc(rect, start, sweep, true, divider);

      // نجمة بيضاء/ذهبية صغيرة داخل كل شريحة.
      final double mid = start + sweep / 2;
      final Offset iconPos = Offset(
        center.dx + math.cos(mid) * radius * 0.66,
        center.dy + math.sin(mid) * radius * 0.66,
      );
      final Path miniStar = _roundedStar(iconPos, radius * 0.16, radius * 0.075, 5, -math.pi / 2);
      canvas.drawPath(miniStar, Paint()..color = i.isEven ? AppColors.sun : Colors.white);
      canvas.drawPath(
        miniStar,
        Paint()
          ..color = AppColors.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MiniFacePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final Paint dot = Paint()..color = AppColors.ink;
    canvas.drawCircle(Offset(c.dx - 4.5, c.dy - 2.5), 1.8, dot);
    canvas.drawCircle(Offset(c.dx + 4.5, c.dy - 2.5), 1.8, dot);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(c.dx, c.dy + 2), width: 10, height: 7),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Path p = Path()
      ..moveTo(size.width * 0.15, 0)
      ..lineTo(size.width * 0.85, 0)
      ..lineTo(size.width * 0.50, size.height * 0.90)
      ..close();
    canvas.drawPath(p, Paint()..color = AppColors.bubble);
    canvas.drawPath(
      p,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CornerStarMascotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final Path star = _roundedStar(c, size.width * 0.44, size.width * 0.24, 5, -math.pi / 2 + 0.18);
    canvas.drawPath(star, Paint()..color = AppColors.sun);
    canvas.drawPath(
      star,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeJoin = StrokeJoin.round,
    );
    final Paint dot = Paint()..color = AppColors.ink;
    canvas.drawCircle(Offset(c.dx - 4.5, c.dy - 1), 1.6, dot);
    canvas.drawCircle(Offset(c.dx + 4.5, c.dy - 1), 1.6, dot);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(c.dx, c.dy + 3), width: 8, height: 6),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// رسمة كتاب القصص المصوّرة.
class StoryBookArt extends StatelessWidget {
  const StoryBookArt({super.key, this.size = 76});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.76,
      child: CustomPaint(painter: _StoryBookPainter()),
    );
  }
}

class _StoryBookPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeJoin = StrokeJoin.round;

    // الغلاف البني الداكن خلف الصفحات.
    final RRect cover = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.16, w * 0.84, h * 0.74),
      const Radius.circular(6),
    );
    canvas.drawRRect(cover, Paint()..color = const Color(0xFFFFD8A8));
    canvas.drawRRect(cover, stroke);

    // الصفحة اليسرى البيضاء.
    final Path leftPage = Path()
      ..moveTo(w * 0.50, h * 0.20)
      ..quadraticBezierTo(w * 0.30, h * 0.12, w * 0.14, h * 0.20)
      ..lineTo(w * 0.14, h * 0.80)
      ..quadraticBezierTo(w * 0.30, h * 0.72, w * 0.50, h * 0.82)
      ..close();
    canvas.drawPath(leftPage, Paint()..color = AppColors.paper);
    canvas.drawPath(leftPage, stroke);

    // الصفحة اليمنى البيضاء.
    final Path rightPage = Path()
      ..moveTo(w * 0.50, h * 0.20)
      ..quadraticBezierTo(w * 0.70, h * 0.12, w * 0.86, h * 0.20)
      ..lineTo(w * 0.86, h * 0.80)
      ..quadraticBezierTo(w * 0.70, h * 0.72, w * 0.50, h * 0.82)
      ..close();
    canvas.drawPath(rightPage, Paint()..color = AppColors.paper);
    canvas.drawPath(rightPage, stroke);

    // صورة صغيرة برتقالية في الصفحة اليسرى.
    final Rect picL = Rect.fromLTWH(w * 0.20, h * 0.28, w * 0.22, h * 0.28);
    canvas.drawRect(picL, Paint()..color = AppColors.tangerine);
    canvas.drawRect(picL, stroke);

    // صورة خضراء صغيرة في الصفحة اليمنى.
    final Rect picR = Rect.fromLTWH(w * 0.58, h * 0.44, w * 0.20, h * 0.24);
    canvas.drawRect(picR, Paint()..color = const Color(0xFF34D399));
    canvas.drawRect(picR, stroke);

    // سطور القصة.
    final Paint line = Paint()
      ..color = const Color(0xFF94A3B8)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.21, h * 0.65), Offset(w * 0.42, h * 0.63), line);
    canvas.drawLine(Offset(w * 0.58, h * 0.30), Offset(w * 0.78, h * 0.32), line);
    canvas.drawLine(Offset(w * 0.58, h * 0.37), Offset(w * 0.74, h * 0.39), line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// رسمة لوحة الألوان والفرشاة (ارسم ولون).
class PaintPaletteArt extends StatelessWidget {
  const PaintPaletteArt({super.key, this.size = 76});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.76,
      child: CustomPaint(painter: _PalettePainter()),
    );
  }
}

class _PalettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeJoin = StrokeJoin.round;

    // جسم الباليت الخشبي.
    final Rect oval = Rect.fromLTWH(w * 0.06, h * 0.14, w * 0.66, h * 0.72);
    canvas.drawOval(oval, Paint()..color = const Color(0xFFFFE0B2));
    canvas.drawOval(oval, stroke);

    // فتحة الإصبع.
    canvas.drawCircle(Offset(w * 0.22, h * 0.64), w * 0.065, Paint()..color = const Color(0xFF2B67D1));
    canvas.drawCircle(Offset(w * 0.22, h * 0.64), w * 0.065, stroke);

    // نقط الألوان المبهجة.
    final List<(double, double, Color)> dots = <(double, double, Color)>[
      (0.24, 0.36, const Color(0xFFFF5A65)),
      (0.39, 0.26, AppColors.sun),
      (0.55, 0.34, const Color(0xFF10B981)),
      (0.56, 0.56, const Color(0xFF8B5CF6)),
      (0.40, 0.68, AppColors.tangerine),
    ];
    for (final (double dx, double dy, Color c) in dots) {
      canvas.drawCircle(Offset(w * dx, h * dy), w * 0.068, Paint()..color = c);
      canvas.drawCircle(
        Offset(w * dx, h * dy),
        w * 0.068,
        Paint()
          ..color = AppColors.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    // الفرشاة المائلة.
    canvas.save();
    canvas.translate(w * 0.74, h * 0.50);
    canvas.rotate(0.58);
    final RRect handle = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(0, -h * 0.10), width: w * 0.11, height: h * 0.60),
      const Radius.circular(5),
    );
    canvas.drawRRect(handle, Paint()..color = const Color(0xFFFF7A3D));
    canvas.drawRRect(handle, stroke);
    final Path tip = Path()
      ..moveTo(-w * 0.06, h * 0.20)
      ..lineTo(w * 0.06, h * 0.20)
      ..quadraticBezierTo(w * 0.09, h * 0.38, 0, h * 0.44)
      ..quadraticBezierTo(-w * 0.09, h * 0.38, -w * 0.06, h * 0.20)
      ..close();
    canvas.drawPath(tip, Paint()..color = const Color(0xFFFF5A65));
    canvas.drawPath(tip, stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// رسمة الميكروفون والسماعات والنغمات الموسيقية (أناشيد وأغاني).
class SongsArt extends StatelessWidget {
  const SongsArt({super.key, this.size = 76});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.76,
      child: CustomPaint(painter: _SongsPainter()),
    );
  }
}

class _SongsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    // السماعات (يمين).
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.66, h * 0.56), width: w * 0.36, height: h * 0.54),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = AppColors.sun
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.66, h * 0.56), width: w * 0.36, height: h * 0.54),
      math.pi,
      math.pi,
      false,
      stroke,
    );
    final RRect cupL = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.48, h * 0.62), width: w * 0.13, height: h * 0.30),
      const Radius.circular(6),
    );
    final RRect cupR = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.84, h * 0.62), width: w * 0.13, height: h * 0.30),
      const Radius.circular(6),
    );
    canvas.drawRRect(cupL, Paint()..color = AppColors.tangerine);
    canvas.drawRRect(cupL, stroke);
    canvas.drawRRect(cupR, Paint()..color = AppColors.tangerine);
    canvas.drawRRect(cupR, stroke);

    // الميكروفون (يسار، مائل بلطف).
    canvas.save();
    canvas.translate(w * 0.28, h * 0.54);
    canvas.rotate(0.45);
    final RRect micBody = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(0, h * 0.14), width: w * 0.11, height: h * 0.40),
      const Radius.circular(4),
    );
    canvas.drawRRect(micBody, Paint()..color = const Color(0xFF475569));
    canvas.drawRRect(micBody, stroke);
    canvas.drawCircle(Offset(0, -h * 0.12), w * 0.12, Paint()..color = const Color(0xFFCBD5E1));
    canvas.drawCircle(Offset(0, -h * 0.12), w * 0.12, stroke);
    canvas.restore();

    // نغمتان ملوّنتان أعلى اليسار.
    canvas.drawCircle(Offset(w * 0.14, h * 0.24), w * 0.055, Paint()..color = AppColors.bubble);
    canvas.drawLine(
      Offset(w * 0.19, h * 0.24),
      Offset(w * 0.19, h * 0.06),
      Paint()
        ..color = AppColors.ink
        ..strokeWidth = 2.0,
    );
    canvas.drawCircle(Offset(w * 0.42, h * 0.22), w * 0.048, Paint()..color = AppColors.sun);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// رسمة قطع بازل مبتسمة (بازل وتحديات).
class SmilingPuzzleArt extends StatelessWidget {
  const SmilingPuzzleArt({super.key, this.size = 76});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.76,
      child: CustomPaint(painter: _SmilingPuzzlePainter()),
    );
  }
}

class _SmilingPuzzlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.height * 0.42;
    final double ox = size.width * 0.18;
    final double oy = size.height * 0.12;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    void piece(Rect r, Color c, bool smile) {
      final RRect rr = RRect.fromRectAndRadius(r, const Radius.circular(6));
      canvas.drawRRect(rr, Paint()..color = c);
      canvas.drawRRect(rr, stroke);
      if (smile) {
        final Offset mid = r.center;
        canvas.drawCircle(Offset(mid.dx - 4.5, mid.dy - 2.5), 1.6, Paint()..color = AppColors.ink);
        canvas.drawCircle(Offset(mid.dx + 4.5, mid.dy - 2.5), 1.6, Paint()..color = AppColors.ink);
        canvas.drawArc(
          Rect.fromCenter(center: Offset(mid.dx, mid.dy + 2), width: 9, height: 6),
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
    }

    piece(Rect.fromLTWH(ox, oy, s, s), AppColors.sun, true);
    piece(Rect.fromLTWH(ox + s * 1.15, oy - 2, s, s), const Color(0xFFFF5A65), true);
    piece(Rect.fromLTWH(ox, oy + s * 0.98, s, s), const Color(0xFF3E6FC4), false);
    piece(Rect.fromLTWH(ox + s * 0.98, oy + s * 0.98, s, s), const Color(0xFF10B981), true);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Path _roundedStar(Offset center, double outerR, double innerR, int points, double tilt) {
  final List<Offset> pts = <Offset>[];
  final double step = math.pi / points;
  for (int i = 0; i < points * 2; i++) {
    final double r = i.isEven ? outerR : innerR;
    final double a = tilt + i * step;
    pts.add(Offset(center.dx + math.cos(a) * r, center.dy + math.sin(a) * r));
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
  return p;
}
