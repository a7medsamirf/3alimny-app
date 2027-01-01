import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

const Color kMemInk = Color(0xFF0F172A);

/// أيقونة بطاقة الذاكرة الصغيرة بجانب عنوان «لعبة الذاكرة».
class MemoryTitleBadge extends StatelessWidget {
  const MemoryTitleBadge({super.key, this.size = 44});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MemoryTitlePainter()),
    );
  }
}

class _MemoryTitlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = kMemInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    // قصاصات احتفال صغيرة حول الأيقونة.
    canvas.drawCircle(Offset(w * 0.14, h * 0.24), 2.5, Paint()..color = const Color(0xFF38BDF8));
    canvas.drawCircle(Offset(w * 0.88, h * 0.22), 2.5, Paint()..color = const Color(0xFFFF5A65));
    canvas.drawCircle(Offset(w * 0.86, h * 0.68), 2.2, Paint()..color = const Color(0xFF10B981));

    canvas.save();
    canvas.translate(w * 0.50, h * 0.54);
    canvas.rotate(0.16);
    final RRect card = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w * 0.56, height: h * 0.66),
      const Radius.circular(6),
    );
    canvas.drawRRect(card, Paint()..color = const Color(0xFFFFD233));
    canvas.drawRRect(card, stroke);
    // شرائح ذهبية أعلى البطاقة.
    for (int i = -1; i <= 1; i++) {
      canvas.drawRect(
        Rect.fromCenter(center: Offset(i * 5.0, -h * 0.18), width: 3.2, height: 6),
        Paint()..color = kMemInk,
      );
    }
    // وجه مبتسم لطيف.
    final Paint dot = Paint()..color = kMemInk;
    canvas.drawCircle(const Offset(-4.5, 2), 1.8, dot);
    canvas.drawCircle(const Offset(4.5, 2), 1.8, dot);
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, 6), width: 8, height: 5),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = kMemInk
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// نجمة بريق صفراء صغيرة تُرسم على ظهر البطاقات المقلوبة.
class CardSparkleDot extends StatelessWidget {
  const CardSparkleDot({super.key, this.size = 11});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _CardSparklePainter()),
    );
  }
}

class _CardSparklePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final double rx = size.width * 0.48;
    final double ry = size.height * 0.48;
    final Path p = Path()
      ..moveTo(c.dx, c.dy - ry)
      ..quadraticBezierTo(c.dx + rx * 0.2, c.dy - ry * 0.2, c.dx + rx, c.dy)
      ..quadraticBezierTo(c.dx + rx * 0.2, c.dy + ry * 0.2, c.dx, c.dy + ry)
      ..quadraticBezierTo(c.dx - rx * 0.2, c.dy + ry * 0.2, c.dx - rx, c.dy)
      ..quadraticBezierTo(c.dx - rx * 0.2, c.dy - ry * 0.2, c.dx, c.dy - ry)
      ..close();
    canvas.drawPath(p, Paint()..color = const Color(0xFFFFD233));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// نموذج زوج واحد في لعبة الذاكرة.
class MemoryPairItem {
  const MemoryPairItem({
    required this.id,
    required this.label,
    required this.cardColor,
  });

  final String id;
  final String label;
  final Color cardColor;
}

/// الأزواج الستة (١٢ بطاقة في شبكة ٣×٤ مطابقة للتصميم).
const List<MemoryPairItem> kMemoryPairs = <MemoryPairItem>[
  MemoryPairItem(id: 'apple', label: 'تفاحة', cardColor: Color(0xFFFF8861)),
  MemoryPairItem(id: 'fish', label: 'سمكة', cardColor: Color(0xFF17A97C)),
  MemoryPairItem(id: 'lion', label: 'أسد', cardColor: Color(0xFFFFD233)),
  MemoryPairItem(id: 'moon', label: 'قمر', cardColor: Color(0xFF8B5CF6)),
  MemoryPairItem(id: 'duck', label: 'بطة', cardColor: Color(0xFF38BDF8)),
  MemoryPairItem(id: 'star', label: 'نجمة', cardColor: Color(0xFFF472B6)),
];

/// رسمة كل عنصر على وجه البطاقة المكشوفة (الصورة الحقيقية للتفاحة + فيكتور نقي للباقي).
class MemoryFaceArt extends StatelessWidget {
  const MemoryFaceArt({super.key, required this.id, this.size = 56});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (id == 'apple') {
      return Image.asset(
        'assets/images/games/smiling_apple.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const Icon(
          Icons.apple_rounded,
          size: 46,
          color: Color(0xFFE53935),
        ),
      );
    }
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MemoryItemPainter(id: id)),
    );
  }
}

class _MemoryItemPainter extends CustomPainter {
  _MemoryItemPainter({required this.id});
  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = kMemInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    switch (id) {
      case 'fish':
        // فقاعات صغيرة.
        canvas.drawCircle(Offset(w * 0.20, h * 0.24), 3.0, Paint()..color = const Color(0xFFCDEFFD));
        canvas.drawCircle(Offset(w * 0.28, h * 0.14), 2.0, Paint()..color = const Color(0xFFCDEFFD));
        // الذيل.
        final Path tail = Path()
          ..moveTo(w * 0.68, h * 0.52)
          ..lineTo(w * 0.92, h * 0.30)
          ..lineTo(w * 0.88, h * 0.74)
          ..close();
        canvas.drawPath(tail, Paint()..color = const Color(0xFF4FC3F7));
        canvas.drawPath(tail, stroke);
        // الجسم.
        final Rect body = Rect.fromCenter(
          center: Offset(w * 0.44, h * 0.54),
          width: w * 0.58,
          height: h * 0.46,
        );
        canvas.drawOval(body, Paint()..color = const Color(0xFF7DD3FC));
        canvas.drawOval(body, stroke);
        // زعنفة علوية.
        final Path fin = Path()
          ..moveTo(w * 0.36, h * 0.32)
          ..quadraticBezierTo(w * 0.48, h * 0.16, w * 0.58, h * 0.34);
        canvas.drawPath(fin, Paint()..color = const Color(0xFF38BDF8));
        canvas.drawPath(fin, stroke);
        // عين وابتسامة.
        canvas.drawCircle(Offset(w * 0.28, h * 0.50), 2.6, Paint()..color = kMemInk);
        canvas.drawArc(
          Rect.fromCenter(center: Offset(w * 0.26, h * 0.58), width: 10, height: 7),
          0.1,
          math.pi * 0.85,
          false,
          stroke,
        );
      case 'lion':
        final Offset c = Offset(w * 0.50, h * 0.52);
        canvas.drawCircle(c, w * 0.40, Paint()..color = const Color(0xFFD9772B));
        canvas.drawCircle(c, w * 0.40, stroke);
        canvas.drawCircle(c, w * 0.29, Paint()..color = const Color(0xFFFBD38D));
        canvas.drawCircle(c, w * 0.29, stroke);
        canvas.drawCircle(Offset(c.dx - w * 0.10, c.dy - h * 0.04), 2.5, Paint()..color = kMemInk);
        canvas.drawCircle(Offset(c.dx + w * 0.10, c.dy - h * 0.04), 2.5, Paint()..color = kMemInk);
        canvas.drawCircle(Offset(c.dx, c.dy + h * 0.05), 3.0, Paint()..color = kMemInk);
        canvas.drawArc(
          Rect.fromCenter(center: Offset(c.dx, c.dy + h * 0.10), width: 12, height: 8),
          0.1,
          math.pi - 0.2,
          false,
          stroke,
        );
      case 'moon':
        final Offset c = Offset(w * 0.48, h * 0.52);
        final Path moon = Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: c, radius: w * 0.36)),
          Path()..addOval(Rect.fromCircle(center: Offset(c.dx + w * 0.18, c.dy - h * 0.08), radius: w * 0.30)),
        );
        canvas.drawPath(moon, Paint()..color = AppColors.sun);
        canvas.drawPath(moon, stroke);
        canvas.drawCircle(Offset(w * 0.72, h * 0.28), 3.5, Paint()..color = Colors.white);
      case 'duck':
        // الجسم والرأس الأصفر.
        final Rect body = Rect.fromCenter(center: Offset(w * 0.50, h * 0.62), width: w * 0.56, height: h * 0.40);
        canvas.drawOval(body, Paint()..color = AppColors.sun);
        canvas.drawOval(body, stroke);
        final Offset head = Offset(w * 0.40, h * 0.36);
        canvas.drawCircle(head, w * 0.22, Paint()..color = AppColors.sun);
        canvas.drawCircle(head, w * 0.22, stroke);
        // المنقار البرتقالي.
        final Path beak = Path()
          ..moveTo(head.dx - w * 0.18, head.dy - 2)
          ..lineTo(head.dx - w * 0.36, head.dy + 3)
          ..lineTo(head.dx - w * 0.18, head.dy + 8)
          ..close();
        canvas.drawPath(beak, Paint()..color = const Color(0xFFFF7A3D));
        canvas.drawPath(beak, stroke);
        canvas.drawCircle(Offset(head.dx - 5, head.dy - 3), 2.4, Paint()..color = kMemInk);
      default:
        // نجمة ذهبية مبتسمة.
        final Offset c = Offset(w * 0.50, h * 0.52);
        final Path star = Path();
        for (int i = 0; i < 10; i++) {
          final double r = i.isEven ? w * 0.42 : w * 0.21;
          final double a = -math.pi / 2 + i * math.pi / 5;
          final Offset p = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
          if (i == 0) {
            star.moveTo(p.dx, p.dy);
          } else {
            star.lineTo(p.dx, p.dy);
          }
        }
        star.close();
        canvas.drawPath(star, Paint()..color = AppColors.sun);
        canvas.drawPath(star, stroke);
        canvas.drawCircle(Offset(c.dx - 6, c.dy - 2), 2.2, Paint()..color = kMemInk);
        canvas.drawCircle(Offset(c.dx + 6, c.dy - 2), 2.2, Paint()..color = kMemInk);
        canvas.drawArc(
          Rect.fromCenter(center: Offset(c.dx, c.dy + 3), width: 10, height: 7),
          0.15,
          math.pi - 0.3,
          false,
          stroke,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _MemoryItemPainter oldDelegate) =>
      oldDelegate.id != id;
}
