import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// نص عربي بخط خارجي كحلي (تأثير ستيكر كرتوني لكروت الدخول السريع).
class OutlinedStickerText extends StatelessWidget {
  const OutlinedStickerText({
    super.key,
    required this.text,
    this.fontSize = 44,
    this.strokeWidth = 5.5,
    this.fillColor = Colors.white,
    this.strokeColor = AppColors.ink,
    this.fontFamily = 'AppUI',
    this.fontWeight = FontWeight.w900,
  });

  final String text;
  final double fontSize;
  final double strokeWidth;
  final Color fillColor;
  final Color strokeColor;
  final String fontFamily;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    final TextStyle base = TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: const <String>['AppUI', 'Roboto'],
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.05,
    );
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        // ظل حاد خفيف أسفل الستيكر.
        Transform.translate(
          offset: const Offset(2.5, 3),
          child: Text(
            text,
            style: base.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = strokeWidth
                ..strokeJoin = StrokeJoin.round
                ..color = strokeColor,
            ),
          ),
        ),
        // الحد الكحلي السميك.
        Text(
          text,
          style: base.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..color = strokeColor,
          ),
        ),
        // التعبئة البيضاء النقية.
        Text(
          text,
          style: base.copyWith(color: fillColor),
        ),
      ],
    );
  }
}

/// نجمة "علّمني" المبتسمة في كارت الترحيب.
class StarMascot extends StatelessWidget {
  const StarMascot({super.key, this.size = 92});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _StarMascotPainter()),
    );
  }
}

class _StarMascotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w * 0.50, h * 0.55);

    // أشعة فرح صغيرة حول النجمة.
    final Paint rayPaint = Paint()
      ..color = AppColors.sun
      ..strokeWidth = w * 0.032
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.42, h * 0.08),
      Offset(w * 0.40, h * 0.01),
      rayPaint,
    );
    canvas.drawLine(
      Offset(w * 0.53, h * 0.09),
      Offset(w * 0.58, h * 0.03),
      rayPaint,
    );
    canvas.drawLine(
      Offset(w * 0.16, h * 0.24),
      Offset(w * 0.09, h * 0.19),
      rayPaint,
    );

    // ظل صلب خفيف خلف النجمة.
    final Path starPath = _buildRoundedStar(
      center: center,
      outerR: w * 0.41,
      innerR: w * 0.22,
      points: 5,
      tilt: -math.pi / 2 + 0.14,
    );
    canvas.save();
    canvas.translate(2.5, 3);
    canvas.drawPath(
      starPath,
      Paint()
        ..color = AppColors.inkShadow
        ..style = PaintingStyle.fill,
    );
    canvas.restore();

    // تعبئة النجمة الذهبية مع تدرّج دافئ خفيف.
    canvas.drawPath(
      starPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFFE15A), Color(0xFFFFC524)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // لمعة بيضاء ناعمة أعلى الذراع الأيمن.
    final Paint shinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.72)
      ..strokeWidth = w * 0.038
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.54, h * 0.25),
      Offset(w * 0.62, h * 0.34),
      shinePaint,
    );

    // حد كحلي سميك حول النجمة.
    canvas.drawPath(
      starPath,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.4, w * 0.034)
        ..strokeJoin = StrokeJoin.round,
    );

    // العيون السعيدة (قوسين مبتسمين).
    final Paint faceStroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.2, w * 0.034)
      ..strokeCap = StrokeCap.round;

    final Rect leftEye = Rect.fromCenter(
      center: Offset(center.dx - w * 0.115, center.dy - h * 0.02),
      width: w * 0.095,
      height: h * 0.08,
    );
    final Rect rightEye = Rect.fromCenter(
      center: Offset(center.dx + w * 0.105, center.dy - h * 0.055),
      width: w * 0.095,
      height: h * 0.08,
    );
    canvas.drawArc(leftEye, math.pi * 1.12, math.pi * 0.78, false, faceStroke);
    canvas.drawArc(rightEye, math.pi * 1.08, math.pi * 0.78, false, faceStroke);

    // الخدود الوردية اللطيفة.
    final Paint cheekPaint = Paint()..color = const Color(0xFFFF8F7A);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - w * 0.155, center.dy + h * 0.06),
        width: w * 0.095,
        height: h * 0.055,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + w * 0.155, center.dy + h * 0.015),
        width: w * 0.095,
        height: h * 0.055,
      ),
      cheekPaint,
    );

    // فم مبتسم مفتوح بلطف.
    canvas.save();
    canvas.translate(center.dx, center.dy + h * 0.05);
    canvas.rotate(-0.14);
    final Path mouth = Path()
      ..moveTo(-w * 0.085, -h * 0.01)
      ..quadraticBezierTo(0, h * 0.13, w * 0.085, -h * 0.01)
      ..close();
    canvas.drawPath(mouth, Paint()..color = const Color(0xFFFF5C5C));
    canvas.drawPath(
      mouth,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.8, w * 0.028)
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  Path _buildRoundedStar({
    required Offset center,
    required double outerR,
    required double innerR,
    required int points,
    required double tilt,
  }) {
    final List<Offset> vertices = <Offset>[];
    final double step = math.pi / points;
    for (int i = 0; i < points * 2; i++) {
      final double r = i.isEven ? outerR : innerR;
      final double angle = tilt + i * step;
      vertices.add(
        Offset(center.dx + math.cos(angle) * r, center.dy + math.sin(angle) * r),
      );
    }

    final Path path = Path();
    for (int i = 0; i < vertices.length; i++) {
      final Offset prev = vertices[(i - 1 + vertices.length) % vertices.length];
      final Offset curr = vertices[i];
      final Offset next = vertices[(i + 1) % vertices.length];
      final Offset start = Offset.lerp(prev, curr, 0.72)!;
      final Offset end = Offset.lerp(curr, next, 0.28)!;
      if (i == 0) {
        path.moveTo(start.dx, start.dy);
      } else {
        path.lineTo(start.dx, start.dy);
      }
      path.quadraticBezierTo(curr.dx, curr.dy, end.dx, end.dy);
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// أيقونة احتفال صغيرة بجانب عنوان "مسارات التعلّم".
class PartyPopperBadge extends StatelessWidget {
  const PartyPopperBadge({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PartyPopperPainter()),
    );
  }
}

class _PartyPopperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Path cone = Path()
      ..moveTo(w * 0.14, h * 0.86)
      ..lineTo(w * 0.34, h * 0.28)
      ..lineTo(w * 0.72, h * 0.66)
      ..close();
    canvas.drawPath(cone, Paint()..color = AppColors.sun);
    canvas.drawPath(
      cone,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round,
    );

    // شريط أحمر مائل على المخروط.
    canvas.drawLine(
      Offset(w * 0.28, h * 0.48),
      Offset(w * 0.52, h * 0.72),
      Paint()
        ..color = AppColors.bubble
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    // قصاصات ورقية ملوّنة.
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.24),
      w * 0.08,
      Paint()..color = AppColors.bubble,
    );
    canvas.drawCircle(
      Offset(w * 0.86, h * 0.44),
      w * 0.065,
      Paint()..color = AppColors.leaf,
    );
    canvas.drawLine(
      Offset(w * 0.54, h * 0.16),
      Offset(w * 0.60, h * 0.30),
      Paint()
        ..color = AppColors.aqua
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// يختار الرسمة الكرتونية المناسبة لكل مسار حسب مفتاحه، مع بديل نظيف لأي قسم جديد.
class PathIllustration extends StatelessWidget {
  const PathIllustration({
    super.key,
    required this.sectionKey,
    required this.fallbackIcon,
    this.size = 54,
  });

  final String sectionKey;
  final IconData fallbackIcon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return switch (sectionKey) {
      'arabic' => ArabicPathArt(size: size),
      'english' => EnglishPathArt(size: size),
      'games' => GamesPathArt(size: size),
      'ucmas' => UcMasPathArt(size: size),
      _ => Container(
          width: size * 0.84,
          height: size * 0.84,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.ink, width: 2.5),
            boxShadow: AppShadows.hardSm,
          ),
          child: Icon(fallbackIcon, size: size * 0.48, color: AppColors.ink),
        ),
    };
  }
}

/// رسمة مسار العربي: حرف "أ" أبيض بحد كحلي + قلم أصفر لطيف.
class ArabicPathArt extends StatelessWidget {
  const ArabicPathArt({super.key, this.size = 54});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            right: 0,
            top: -4,
            child: OutlinedStickerText(
              text: 'أ',
              fontSize: size * 0.72,
              strokeWidth: 4,
            ),
          ),
          Positioned(
            left: 2,
            bottom: 2,
            child: CustomPaint(
              size: Size(size * 0.56, size * 0.56),
              painter: _PencilPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _PencilPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width * 0.52, size.height * 0.48);
    canvas.rotate(math.pi / 4);

    final double bodyW = size.width * 0.30;
    final double bodyH = size.height * 0.72;
    final Rect body = Rect.fromCenter(
      center: Offset.zero,
      width: bodyW,
      height: bodyH,
    );

    // الممحاة أعلى القلم.
    final RRect eraser = RRect.fromRectAndCorners(
      Rect.fromLTWH(body.left, body.top - bodyH * 0.22, bodyW, bodyH * 0.24),
      topLeft: Radius.circular(bodyW * 0.35),
      topRight: Radius.circular(bodyW * 0.35),
    );
    canvas.drawRRect(eraser, Paint()..color = const Color(0xFFFF8AA1));

    // جسم القلم الأصفر.
    canvas.drawRect(body, Paint()..color = AppColors.sun);

    // سن القلم الخشبي.
    final Path tip = Path()
      ..moveTo(body.left, body.bottom)
      ..lineTo(body.right, body.bottom)
      ..lineTo(0, body.bottom + bodyH * 0.30)
      ..close();
    canvas.drawPath(tip, Paint()..color = const Color(0xFFFFE4C4));

    // رأس الرصاص.
    final Path lead = Path()
      ..moveTo(-bodyW * 0.16, body.bottom + bodyH * 0.20)
      ..lineTo(bodyW * 0.16, body.bottom + bodyH * 0.20)
      ..lineTo(0, body.bottom + bodyH * 0.30)
      ..close();
    canvas.drawPath(lead, Paint()..color = AppColors.ink);

    // حدود كحلية.
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    canvas.drawRRect(eraser, stroke);
    canvas.drawRect(body, stroke);
    canvas.drawPath(tip, stroke);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// رسمة مسار الإنجليزية: حروف ABC ملوّنة + نجمة صغيرة.
class EnglishPathArt extends StatelessWidget {
  const EnglishPathArt({super.key, this.size = 54});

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
          Positioned(
            left: 0,
            top: size * 0.12,
            child: Transform.rotate(
              angle: -0.18,
              child: OutlinedStickerText(
                text: 'A',
                fontSize: size * 0.44,
                strokeWidth: 3.6,
                fillColor: const Color(0xFFFF6B81),
                fontFamily: 'Roboto',
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            child: OutlinedStickerText(
              text: 'B',
              fontSize: size * 0.46,
              strokeWidth: 3.6,
              fillColor: const Color(0xFF4ADEFF),
              fontFamily: 'Roboto',
            ),
          ),
          Positioned(
            right: 0,
            top: size * 0.18,
            child: Transform.rotate(
              angle: 0.16,
              child: OutlinedStickerText(
                text: 'C',
                fontSize: size * 0.44,
                strokeWidth: 3.6,
                fillColor: const Color(0xFFFFE15A),
                fontFamily: 'Roboto',
              ),
            ),
          ),
          Positioned(
            right: size * 0.16,
            top: -1,
            child: CustomPaint(
              size: Size(size * 0.28, size * 0.28),
              painter: _TinyStarPainter(color: AppColors.sun),
            ),
          ),
        ],
      ),
    );
  }
}

class _TinyStarPainter extends CustomPainter {
  _TinyStarPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final double outer = size.width * 0.48;
    final double inner = size.width * 0.22;
    final Path p = Path();
    for (int i = 0; i < 10; i++) {
      final double r = i.isEven ? outer : inner;
      final double a = -math.pi / 2 + i * math.pi / 5;
      final Offset pt = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    p.close();
    canvas.drawPath(p, Paint()..color = color);
    canvas.drawPath(
      p,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// رسمة مسار الألعاب: ٤ قطع بازل ملوّنة بحد كحلي.
class GamesPathArt extends StatelessWidget {
  const GamesPathArt({super.key, this.size = 54});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PuzzlePainter()),
    );
  }
}

class _PuzzlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width * 0.37;
    final double ox = size.width * 0.13;
    final double oy = size.height * 0.13;
    final double kr = s * 0.21;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    // ٤ مربعات ملوّنة نظيفة.
    final Rect tl = Rect.fromLTWH(ox, oy, s, s);
    final Rect tr = Rect.fromLTWH(ox + s, oy, s, s);
    final Rect bl = Rect.fromLTWH(ox, oy + s, s, s);
    final Rect br = Rect.fromLTWH(ox + s, oy + s, s, s);

    // الخلفيات أولًا (أولًا المربعات ثم الألسنة البارزة فوق المجاور).
    canvas.drawRRect(
      RRect.fromRectAndCorners(tl, topLeft: const Radius.circular(6)),
      Paint()..color = const Color(0xFFFF6B6B),
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(tr, topRight: const Radius.circular(6)),
      Paint()..color = AppColors.sun,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(bl, bottomLeft: const Radius.circular(6)),
      Paint()..color = const Color(0xFF4D96FF),
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(br, bottomRight: const Radius.circular(6)),
      Paint()..color = const Color(0xFF36D399),
    );

    // خطوط الفصل الداخلية النظيفة.
    canvas.drawLine(
      Offset(ox + s, oy),
      Offset(ox + s, oy + s * 2),
      stroke,
    );
    canvas.drawLine(
      Offset(ox, oy + s),
      Offset(ox + s * 2, oy + s),
      stroke,
    );

    // ألسنة بازل ناعمة فوق الفواصل (بدون دوائر متداخلة).
    void drawKnob(Offset center, Color color, double startAngle) {
      final Rect r = Rect.fromCircle(center: center, radius: kr);
      canvas.drawArc(r, startAngle, math.pi, true, Paint()..color = color);
      canvas.drawArc(r, startAngle, math.pi, false, stroke);
    }

    drawKnob(Offset(tl.right, tl.center.dy), const Color(0xFFFF6B6B), -math.pi / 2);
    drawKnob(Offset(tr.center.dx, tr.bottom), AppColors.sun, 0);
    drawKnob(Offset(br.left, br.center.dy), const Color(0xFF36D399), math.pi / 2);
    drawKnob(Offset(bl.center.dx, bl.top), const Color(0xFF4D96FF), math.pi);

    // الإطار الخارجي الموحّد.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(ox, oy, s * 2, s * 2),
        const Radius.circular(6),
      ),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// رسمة مسار اليوسي ماس: عداد سوروبان صغير لطيف بخرزات ملوّنة.
class UcMasPathArt extends StatelessWidget {
  const UcMasPathArt({super.key, this.size = 54});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _AbacusPainter()),
    );
  }
}

class _AbacusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Rect frame = Rect.fromLTWH(w * 0.08, h * 0.14, w * 0.84, h * 0.72);
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    // إطار خشبي دافئ.
    canvas.drawRRect(
      RRect.fromRectAndRadius(frame, const Radius.circular(7)),
      Paint()..color = const Color(0xFFFFD8A8),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(frame, const Radius.circular(7)),
      stroke,
    );

    // الأعمدة الرأسية والعارضة الأفقية.
    final Paint rodPaint = Paint()
      ..color = AppColors.ink
      ..strokeWidth = 1.6;
    const int cols = 4;
    for (int i = 1; i <= cols; i++) {
      final double x = frame.left + frame.width * i / (cols + 1);
      canvas.drawLine(Offset(x, frame.top), Offset(x, frame.bottom), rodPaint);
    }
    final double barY = frame.top + frame.height * 0.36;
    canvas.drawLine(
      Offset(frame.left, barY),
      Offset(frame.right, barY),
      Paint()
        ..color = AppColors.ink
        ..strokeWidth = 2.4,
    );

    // خرزات ملوّنة (واحدة فوق + اثنتان تحت).
    const List<Color> beadColors = <Color>[
      Color(0xFFFF6B6B),
      Color(0xFF4D96FF),
      Color(0xFF17A97C),
      Color(0xFFFFD233),
    ];
    for (int c = 0; c < cols; c++) {
      final double x = frame.left + frame.width * (c + 1) / (cols + 1);
      final double topY =
          c.isEven ? frame.top + frame.height * 0.16 : barY - frame.height * 0.11;
      _drawBead(canvas, Offset(x, topY), w * 0.115, h * 0.09, beadColors[c]);
      final double lowerOffset = c.isOdd ? 0.56 : 0.62;
      _drawBead(
        canvas,
        Offset(x, frame.top + frame.height * lowerOffset),
        w * 0.115,
        h * 0.09,
        beadColors[(c + 1) % beadColors.length],
      );
      _drawBead(
        canvas,
        Offset(x, frame.top + frame.height * 0.80),
        w * 0.115,
        h * 0.09,
        beadColors[(c + 2) % beadColors.length],
      );
    }
  }

  void _drawBead(Canvas canvas, Offset center, double bw, double bh, Color color) {
    final Rect r = Rect.fromCenter(center: center, width: bw, height: bh);
    canvas.drawOval(r, Paint()..color = color);
    canvas.drawOval(
      r,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// أيقونة البيت اللطيفة لشريط التنقل السفلي (الرئيسية).
class HomeNavIcon extends StatelessWidget {
  const HomeNavIcon({super.key, this.active = false, this.size = 28});

  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _HomeIconPainter(active: active)),
    );
  }
}

class _HomeIconPainter extends CustomPainter {
  _HomeIconPainter({required this.active});

  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    final RRect body = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.20, h * 0.44, w * 0.60, h * 0.44),
      bottomLeft: const Radius.circular(4),
      bottomRight: const Radius.circular(4),
    );
    canvas.drawRRect(
      body,
      Paint()..color = active ? const Color(0xFFFFD88A) : const Color(0xFFF3EFE3),
    );
    canvas.drawRRect(body, stroke);

    final Path roof = Path()
      ..moveTo(w * 0.08, h * 0.48)
      ..lineTo(w * 0.50, h * 0.14)
      ..lineTo(w * 0.92, h * 0.48)
      ..close();
    canvas.drawPath(
      roof,
      Paint()..color = active ? AppColors.bubble : const Color(0xFFD5D2C8),
    );
    canvas.drawPath(roof, stroke);

    final RRect door = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.41, h * 0.60, w * 0.18, h * 0.28),
      topLeft: const Radius.circular(5),
      topRight: const Radius.circular(5),
    );
    canvas.drawRRect(
      door,
      Paint()..color = active ? AppColors.aqua : const Color(0xFFAFAEB8),
    );
    canvas.drawRRect(door, stroke);
  }

  @override
  bool shouldRepaint(covariant _HomeIconPainter oldDelegate) =>
      oldDelegate.active != active;
}

/// أيقونة النجمة لشريط التنقل السفلي (جوائزي).
class RewardsNavIcon extends StatelessWidget {
  const RewardsNavIcon({super.key, this.active = false, this.size = 28});

  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _TinyStarPainter(
          color: active ? AppColors.sun : const Color(0xFFFFDF6B),
        ),
      ),
    );
  }
}

/// أيقونة الكأس لشريط التنقل السفلي (لوحة الشرف).
class HonorNavIcon extends StatelessWidget {
  const HonorNavIcon({super.key, this.active = false, this.size = 28});

  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _TrophyIconPainter(active: active)),
    );
  }
}

class _TrophyIconPainter extends CustomPainter {
  _TrophyIconPainter({required this.active});

  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Color gold = active ? AppColors.sun : const Color(0xFFFFDE67);
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeJoin = StrokeJoin.round;

    canvas.drawOval(
      Rect.fromLTWH(w * 0.12, h * 0.22, w * 0.20, h * 0.24),
      stroke,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.68, h * 0.22, w * 0.20, h * 0.24),
      stroke,
    );

    final Path cup = Path()
      ..moveTo(w * 0.25, h * 0.16)
      ..lineTo(w * 0.75, h * 0.16)
      ..quadraticBezierTo(w * 0.74, h * 0.60, w * 0.50, h * 0.62)
      ..quadraticBezierTo(w * 0.26, h * 0.60, w * 0.25, h * 0.16)
      ..close();
    canvas.drawPath(cup, Paint()..color = gold);
    canvas.drawPath(cup, stroke);

    canvas.drawRect(
      Rect.fromLTWH(w * 0.44, h * 0.62, w * 0.12, h * 0.14),
      Paint()..color = gold,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.44, h * 0.62, w * 0.12, h * 0.14),
      stroke,
    );
    final RRect base = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.75, w * 0.44, h * 0.14),
      const Radius.circular(3),
    );
    canvas.drawRRect(base, Paint()..color = const Color(0xFFF5A623));
    canvas.drawRRect(base, stroke);
  }

  @override
  bool shouldRepaint(covariant _TrophyIconPainter oldDelegate) =>
      oldDelegate.active != active;
}
