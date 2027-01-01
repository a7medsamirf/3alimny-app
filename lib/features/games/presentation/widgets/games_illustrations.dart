import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/home_illustrations.dart';

/// أيقونة قطعة البازل الصفراء اللطيفة بجانب عنوان «الألعاب».
class GamesPuzzleBadge extends StatelessWidget {
  const GamesPuzzleBadge({super.key, this.size = 36});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _YellowPuzzleBadgePainter()),
    );
  }
}

class _YellowPuzzleBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    final RRect body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.24, w * 0.62, h * 0.62),
      const Radius.circular(6),
    );
    final Paint fill = Paint()..color = AppColors.sun;
    canvas.drawRRect(body, fill);
    canvas.drawCircle(Offset(w * 0.45, h * 0.24), w * 0.14, fill);
    canvas.drawCircle(Offset(w * 0.76, h * 0.55), w * 0.14, fill);

    canvas.drawRRect(body, stroke);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w * 0.45, h * 0.24), radius: w * 0.14),
      math.pi,
      math.pi,
      false,
      stroke,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w * 0.76, h * 0.55), radius: w * 0.14),
      -math.pi / 2,
      math.pi,
      false,
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// يختار الرسمة المناسبة لكل لعبة حسب مفتاحها، مع بديل أنيق لباقي ألعاب الكتالوج.
class GameCardArtwork extends StatelessWidget {
  const GameCardArtwork({
    super.key,
    required this.gameKey,
    required this.emoji,
    this.height = 84,
  });

  final String gameKey;
  final String emoji;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Center(
        child: switch (gameKey) {
          'memory' => const _MemoryCardsArt(),
          'odd' => const _OddOneOutMonkeyArt(),
          'patterns' => const _PatternsCycleArt(),
          'missing' => const _MissingPuzzleArt(),
          'sizecmp' => const _SizeCompareArt(),
          'shapes' => const _ShapesTrioArt(),
          'trace' => const _TracePencilArt(),
          'match' => const _MatchLetterPuzzleArt(),
          'first' => const _MatchLetterPuzzleArt(),
          'findcolor' => const _PaintSplashesArt(),
          'seq' || 'add' || 'moreless' => const _MathBlocksArt(),
          _ => Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.ink, width: 2.3),
                boxShadow: AppShadows.hardSm,
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 32)),
            ),
        },
      ),
    );
  }
}

/// ١. لعبة الذاكرة: كروت بطاقات مائلة وبريق ذهبي.
class _MemoryCardsArt extends StatelessWidget {
  const _MemoryCardsArt();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 82,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            left: 10,
            top: 12,
            child: Transform.rotate(
              angle: -0.22,
              child: _miniCard(
                const Color(0xFFE0F2FE),
                const Icon(Icons.favorite_rounded, size: 22, color: Color(0xFFFF5A65)),
              ),
            ),
          ),
          Positioned(
            right: 10,
            top: 8,
            child: Transform.rotate(
              angle: 0.20,
              child: _miniCard(
                const Color(0xFFFCE7F3),
                const Icon(Icons.pets_rounded, size: 22, color: Color(0xFFD946EF)),
              ),
            ),
          ),
          Positioned(
            left: 34,
            top: 4,
            child: Transform.rotate(
              angle: -0.05,
              child: _miniCard(
                const Color(0xFFFEF9C3),
                const Icon(Icons.star_rounded, size: 25, color: Color(0xFFF59E0B)),
              ),
            ),
          ),
          Positioned(
            right: 26,
            bottom: 4,
            child: Transform.rotate(
              angle: 0.14,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.sun,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink, width: 1.8),
                ),
                child: const Icon(
                  Icons.sync_rounded,
                  size: 14,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniCard(Color bg, Widget icon) {
    return Container(
      width: 40,
      height: 50,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.ink, width: 2.1),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: AppColors.inkShadow, offset: Offset(1.5, 2)),
        ],
      ),
      child: icon,
    );
  }
}

/// ٢. اكتشف المختلف: صورة القرد المحقّق الشفافة التي أرسلها المستخدم!
class _OddOneOutMonkeyArt extends StatelessWidget {
  const _OddOneOutMonkeyArt();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 84,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Image.asset(
            'assets/images/games/detective_monkey.png',
            width: 82,
            height: 82,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Text('🐵', style: TextStyle(fontSize: 48)),
          ),
          const Positioned(
            right: 4,
            top: 6,
            child: Icon(Icons.auto_awesome_rounded, size: 18, color: AppColors.sun),
          ),
        ],
      ),
    );
  }
}

/// ٣. إكمال الأنماط: نجمة - تفاحة (الصورة الحقيقية!) - مثلث - نجمة + أسهم دائرية.
class _PatternsCycleArt extends StatelessWidget {
  const _PatternsCycleArt();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 118,
      height: 82,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          CustomPaint(
            size: const Size(110, 74),
            painter: _CycleArrowsPainter(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(Icons.star_rounded, size: 28, color: AppColors.sun),
              const SizedBox(width: 2),
              Image.asset(
                'assets/images/games/smiling_apple.png',
                width: 30,
                height: 30,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Text('🍎', style: TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 2),
              Transform.rotate(
                angle: -math.pi / 2,
                child: const Icon(Icons.play_arrow_rounded, size: 28, color: Color(0xFF2563EB)),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.star_rounded, size: 24, color: AppColors.sun),
            ],
          ),
        ],
      ),
    );
  }
}

class _CycleArrowsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint arcPaint = Paint()
      ..color = AppColors.bubble
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromLTWH(size.width * 0.16, 2, size.width * 0.68, size.height * 0.45),
      math.pi * 1.15,
      math.pi * 0.70,
      false,
      arcPaint,
    );
    final Paint bottomArc = Paint()
      ..color = AppColors.sun
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromLTWH(size.width * 0.16, size.height * 0.50, size.width * 0.68, size.height * 0.45),
      math.pi * 0.15,
      math.pi * 0.70,
      false,
      bottomArc,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ٤. إيه الناقص؟ قطع بازل بيضاء مع علامة استفهام صفراء كبيرة.
class _MissingPuzzleArt extends StatelessWidget {
  const _MissingPuzzleArt();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 74,
      height: 74,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2FE),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.ink, width: 2.5),
        boxShadow: AppShadows.hardSm,
      ),
      child: const OutlinedStickerText(
        text: '؟',
        fontSize: 44,
        strokeWidth: 4.5,
        fillColor: AppColors.sun,
      ),
    );
  }
}

/// ٥. الكبير والصغير: مسطرة صفراء مقارنةً بين كائنين.
class _SizeCompareArt extends StatelessWidget {
  const _SizeCompareArt();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 82,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Text('🐭', style: TextStyle(fontSize: 26)),
          ),
          const SizedBox(width: 4),
          Container(
            width: 18,
            height: 68,
            decoration: BoxDecoration(
              color: AppColors.sun,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.ink, width: 2.0),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List<Widget>.generate(
                5,
                (_) => Align(
                  alignment: Alignment.centerLeft,
                  child: Container(width: 7, height: 2, color: AppColors.ink),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          const Text('🐻', style: TextStyle(fontSize: 46)),
        ],
      ),
    );
  }
}

/// ٦. تعلّم الأشكال: مثلث + دائرة + نجمة مبتسمة.
class _ShapesTrioArt extends StatelessWidget {
  const _ShapesTrioArt();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 114,
      height: 78,
      child: CustomPaint(painter: _ShapesTrioPainter()),
    );
  }
}

class _ShapesTrioPainter extends CustomPainter {
  const _ShapesTrioPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    // مثلث أزرق فاتح (يسار).
    final Path tri = Path()
      ..moveTo(22, 18)
      ..lineTo(42, 58)
      ..lineTo(2, 58)
      ..close();
    canvas.drawPath(tri, Paint()..color = const Color(0xFF38BDF8));
    canvas.drawPath(tri, stroke);
    _drawCuteFace(canvas, const Offset(22, 46));

    // دائرة حمراء مرجانية (وسط فوق).
    const Offset circleC = Offset(58, 28);
    canvas.drawCircle(circleC, 19, Paint()..color = const Color(0xFFFF6B6B));
    canvas.drawCircle(circleC, 19, stroke);
    _drawCuteFace(canvas, circleC);

    // نجمة صفراء (يمين).
    final Offset starC = const Offset(92, 48);
    final Path star = Path();
    for (int i = 0; i < 10; i++) {
      final double r = i.isEven ? 22 : 11;
      final double a = -math.pi / 2 + i * math.pi / 5;
      final Offset p = Offset(starC.dx + math.cos(a) * r, starC.dy + math.sin(a) * r);
      if (i == 0) {
        star.moveTo(p.dx, p.dy);
      } else {
        star.lineTo(p.dx, p.dy);
      }
    }
    star.close();
    canvas.drawPath(star, Paint()..color = AppColors.sun);
    canvas.drawPath(star, stroke);
    _drawCuteFace(canvas, starC);
  }

  void _drawCuteFace(Canvas canvas, Offset c) {
    final Paint dot = Paint()..color = AppColors.ink;
    canvas.drawCircle(Offset(c.dx - 5, c.dy - 2), 1.8, dot);
    canvas.drawCircle(Offset(c.dx + 5, c.dy - 2), 1.8, dot);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(c.dx, c.dy + 2), width: 8, height: 6),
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

/// ٧. تتبّع الحرف: قلم أصفر مبتسم يرسم خطًا منقّطًا لحرف «أ».
class _TracePencilArt extends StatelessWidget {
  const _TracePencilArt();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            right: 22,
            top: 6,
            child: Text(
              'أ',
              style: TextStyle(
                fontFamily: 'AppUI',
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: AppColors.ink.withValues(alpha: 0.38),
                height: 1,
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: 8,
            child: Transform.rotate(
              angle: 0.52,
              child: Container(
                width: 24,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFDE59),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.ink, width: 2.2),
                  boxShadow: AppShadows.hardSm,
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(Icons.sentiment_satisfied_alt_rounded, size: 17, color: AppColors.ink),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ٨. وصّل الحرف / الحرف الأول: قطعتا بازل مع «أ» وتفاحة مبتسمة حقيقية!
class _MatchLetterPuzzleArt extends StatelessWidget {
  const _MatchLetterPuzzleArt();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 46,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.ink, width: 2.2),
            boxShadow: AppShadows.hardSm,
          ),
          child: const Text(
            'أ',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 50,
          height: 52,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF6D6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.ink, width: 2.2),
            boxShadow: AppShadows.hardSm,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Image.asset(
                'assets/images/games/smiling_apple.png',
                width: 28,
                height: 28,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Text('🍎', style: TextStyle(fontSize: 20)),
              ),
              const Text(
                'أسد/تفاح',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 7.5,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PaintSplashesArt extends StatelessWidget {
  const _PaintSplashesArt();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(Icons.palette_rounded, size: 52, color: Colors.white),
      ],
    );
  }
}

class _MathBlocksArt extends StatelessWidget {
  const _MathBlocksArt();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          _numBox('1', AppColors.sun),
          const SizedBox(width: 5),
          _numBox('+', Colors.white),
          const SizedBox(width: 5),
          _numBox('2', const Color(0xFF4ADE80)),
        ],
      ),
    );
  }

  Widget _numBox(String t, Color c) {
    return Container(
      width: 32,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.ink, width: 2.1),
        boxShadow: AppShadows.hardSm,
      ),
      child: Text(
        t,
        style: const TextStyle(
          fontFamily: 'Roboto',
          fontSize: 19,
          fontWeight: FontWeight.w900,
          color: AppColors.ink,
        ),
      ),
    );
  }
}
