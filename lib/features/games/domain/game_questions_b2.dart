import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../animals/domain/animal.dart';
import '../../arabic_learning/domain/arabic_content.dart';
import 'quiz_models_v2.dart';

/// الدفعة التانية من مولّدات الألعاب — نفس قواعد علّمني
/// (src/features/games/games2.jsx وactivities.jsx).

List<T> _shuffle<T>(List<T> items, Random rnd) {
  final List<T> copy = List<T>.of(items);
  for (int i = copy.length - 1; i > 0; i--) {
    final int j = rnd.nextInt(i + 1);
    final T tmp = copy[i];
    copy[i] = copy[j];
    copy[j] = tmp;
  }
  return copy;
}

/* ------------------------------------------------- الكبير والصغير */

/// الكبير والصغير: نفس الشكل بتلات أحجام، دوس على الأكبر أو الأصغر.
///
/// الشكل دايرة فيكتور مش إيموجي: الحجم هو اللي بيتقارن، والدايرة بتفضل
/// واضحة بنفس الشكل على أي جهاز.
QuizQuestion buildSizeCompare(Random rnd) {
  final List<int> sizes = _shuffle(<int>[30, 52, 78], rnd);
  final bool wantBig = rnd.nextBool();
  final int rightSize = wantBig
      ? sizes.reduce((int a, int b) => a > b ? a : b)
      : sizes.reduce((int a, int b) => a < b ? a : b);

  return QuizQuestion(
    prompt: 'دوس على الشكل ${wantBig ? 'الكبير' : 'الصغير'}',
    correctMessage: 'صح! ⭐',
    options: <QuizOption>[
      for (int i = 0; i < sizes.length; i++)
        QuizOption(
          id: 'sz$i',
          isRight: sizes[i] == rightSize,
          art: SizedBox(
            height: 96,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: sizes[i].toDouble(),
                height: sizes[i].toDouble(),
                decoration: BoxDecoration(
                  color: AppColors.aqua,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink, width: 4),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/* ------------------------------------------------------------- الأشكال */

/// شكل واحد: اسمه ولونه.
class _ShapeSpec {
  const _ShapeSpec(this.key, this.name, this.color);

  final String key;
  final String name;
  final int color;
}

const List<_ShapeSpec> _shapes = <_ShapeSpec>[
  _ShapeSpec('circle', 'دايرة', 0xFFFF6B6B),
  _ShapeSpec('square', 'مربع', 0xFF3E6FC4),
  _ShapeSpec('triangle', 'مثلث', 0xFFFFD233),
  _ShapeSpec('star', 'نجمة', 0xFF17A97C),
  _ShapeSpec('heart', 'قلب', 0xFFB4A4EE),
];

/// الأشكال: دوس على الشكل المطلوب من بين أربعة.
QuizQuestion buildShapes(Random rnd) {
  final _ShapeSpec target = _shapes[rnd.nextInt(_shapes.length)];
  final List<_ShapeSpec> others = _shuffle(
    _shapes.where((_ShapeSpec s) => s.key != target.key).toList(),
    rnd,
  ).take(3).toList();

  return QuizQuestion(
    prompt: 'دوس على ${target.name}',
    correctMessage: 'شكل صح! ⭐',
    options: <QuizOption>[
      for (final _ShapeSpec shape in _shuffle(<_ShapeSpec>[
        target,
        ...others,
      ], rnd))
        QuizOption(
          id: shape.key,
          isRight: shape.key == target.key,
          art: SizedBox(
            width: 74,
            height: 74,
            child: CustomPaint(
              painter: _ShapePainter(shape.key, Color(shape.color)),
            ),
          ),
        ),
    ],
  );
}

/// رسم الأشكال الخمسة بحد كحلي سميك زي علّمني.
class _ShapePainter extends CustomPainter {
  const _ShapePainter(this.kind, this.fill);

  final String kind;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = fill
      ..style = PaintingStyle.fill;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeJoin = StrokeJoin.round;
    final Rect rect = Offset.zero & size;

    switch (kind) {
      case 'circle':
        final Path path = Path()..addOval(rect);
        canvas.drawPath(path, paint);
        canvas.drawPath(path, stroke);
      case 'square':
        final Path path = Path()
          ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)));
        canvas.drawPath(path, paint);
        canvas.drawPath(path, stroke);
      case 'triangle':
        final Path path = Path()
          ..moveTo(size.width / 2, 2)
          ..lineTo(size.width - 2, size.height - 2)
          ..lineTo(2, size.height - 2)
          ..close();
        canvas.drawPath(path, paint);
        canvas.drawPath(path, stroke);
      case 'star':
        final Path path = Path();
        final Offset center = rect.center;
        final double outer = size.width / 2 - 2;
        final double inner = outer * 0.45;
        for (int i = 0; i < 10; i++) {
          final double radius = i.isEven ? outer : inner;
          final double angle = -pi / 2 + i * pi / 5;
          final Offset point =
              center + Offset(radius * cos(angle), radius * sin(angle));
          if (i == 0) {
            path.moveTo(point.dx, point.dy);
          } else {
            path.lineTo(point.dx, point.dy);
          }
        }
        path.close();
        canvas.drawPath(path, paint);
        canvas.drawPath(path, stroke);
      case 'heart':
        final double w = size.width;
        final double h = size.height;
        final Path path = Path()
          ..moveTo(w / 2, h * 0.9)
          ..cubicTo(w * 0.05, h * 0.55, w * 0.12, h * 0.08, w / 2, h * 0.3)
          ..cubicTo(w * 0.88, h * 0.08, w * 0.95, h * 0.55, w / 2, h * 0.9)
          ..close();
        canvas.drawPath(path, paint);
        canvas.drawPath(path, stroke);
      default:
        canvas.drawRect(rect, paint);
        canvas.drawRect(rect, stroke);
    }
  }

  @override
  bool shouldRepaint(_ShapePainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.fill != fill;
}

/* ------------------------------------------- وصّل الرقم بالمجموعة */

/// وصّل الرقم بالمجموعة: رقم فوق، واختار المجموعة اللي فيها العدد ده.
///
/// العدّ بنقط فيكتور (زي النرد) بدل إيموجي: الطفل بيعدّ نقط واضحة، ومفيش
/// احتمال إن الإيموجي يطلع مربع فاضي على جهاز مش لاقي خط الإيموجي.
QuizQuestion buildCountMatch(Random rnd) {
  final int target = rnd.nextInt(11);
  final Set<int> picks = <int>{target};
  int guard = 0;
  while (picks.length < 4 && guard < 60) {
    guard++;
    final int candidate = target + (rnd.nextInt(7) - 3);
    if (candidate < 0 || candidate > 10) continue;
    picks.add(candidate);
  }

  return QuizQuestion(
    prompt: 'دوس على المجموعة اللي فيها ${arabicNumber(target)}',
    correctMessage: 'عدّيت صح! ⭐',
    options: <QuizOption>[
      for (final int count in _shuffle(picks.toList(), rnd))
        QuizOption(
          id: 'c$count',
          isRight: count == target,
          art: _DotGroup(count: count),
        ),
    ],
  );
}

/// مجموعة نقط بحجمها بيتحسب من المساحة المتاحة، فبتكبر مع الكارت.
class _DotGroup extends StatelessWidget {
  const _DotGroup({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count == 0) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.inbox_rounded, size: 30, color: AppColors.ink),
          Text(
            'فاضي',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
        ],
      );
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        // توزيع متوازن: الصفوف بتتحسب من الإجمالي الأول، والفرق بين
        // الصفوف ما يزيدش عن نقطة، عشان الطفل يعدّ صفوف متساوية.
        final int perRow;
        if (count <= 3) {
          perRow = count;
        } else if (count == 4) {
          perRow = 2;
        } else if (count == 5 || count == 6 || count == 9) {
          perRow = 3;
        } else if (count <= 8) {
          perRow = 4;
        } else {
          perRow = 5;
        }
        final int rows = (count / perRow).ceil();
        final double width = c.maxWidth.isFinite ? c.maxWidth : 200;
        final double height = c.maxHeight.isFinite ? c.maxHeight : width;
        final double byWidth = width / (perRow * 1.35);
        final double byHeight = height / (rows * 1.35);
        final double dot = byWidth < byHeight ? byWidth : byHeight;
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            for (int r = 0; r < rows; r++)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (int i = 0; i < perRow && r * perRow + i < count; i++)
                    Container(
                      width: dot,
                      height: dot,
                      margin: EdgeInsets.all(dot * 0.16),
                      decoration: BoxDecoration(
                        color: AppColors.tangerine,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.ink,
                          width: dot * 0.1 > 2 ? dot * 0.1 : 2,
                        ),
                      ),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}

/* ------------------------------------------ اسمع الصوت واختار الحيوان */

/// اسمع الصوت واختار: بيتشغّل صوت حيوان مسجّل، والطفل يختار صاحبه.
QuizQuestion buildAnimalSound(Random rnd) {
  final List<Animal> withSound = animals
      .where((Animal a) => a.sound != null)
      .toList(growable: false);
  final Animal target = withSound[rnd.nextInt(withSound.length)];
  final List<Animal> others = _shuffle(
    withSound.where((Animal a) => a.slug != target.slug).toList(),
    rnd,
  ).take(3).toList();

  return QuizQuestion(
    prompt: 'اسمع الصوت واختار الحيوان',
    correctMessage: 'سمعته صح! ⭐',
    clip: target.sound,
    options: <QuizOption>[
      for (final Animal animal in _shuffle(<Animal>[target, ...others], rnd))
        QuizOption(
          id: animal.slug,
          isRight: animal.slug == target.slug,
          label: animal.name,
          art: Text(animal.emoji, style: const TextStyle(fontSize: 34)),
        ),
    ],
  );
}

/* ------------------------------------------------- حرف وكلمة */

/// حرف وكلمة: الحرف فوق، والطفل يختار الكلمة اللي بتبدأ بيه.
QuizQuestion buildWordPic(Random rnd) {
  final ArabicLetter target = arabicLetters[rnd.nextInt(arabicLetters.length)];
  final List<ArabicLetter> others = _shuffle(
    arabicLetters
        .where((ArabicLetter l) => l.id != target.id && l.word != target.word)
        .toList(),
    rnd,
  ).take(2).toList();

  return QuizQuestion(
    prompt: 'إيه اللي يبدأ بحرف ${target.letter}؟',
    correctMessage: 'أيوه! ⭐',
    options: <QuizOption>[
      for (final ArabicLetter letter in _shuffle(<ArabicLetter>[
        target,
        ...others,
      ], rnd))
        QuizOption(
          id: 'w${letter.id}',
          isRight: letter.id == target.id,
          label: letter.word,
          art: Text(letter.emoji, style: const TextStyle(fontSize: 34)),
        ),
    ],
  );
}

/* ------------------------------------------ البرية والمزرعة */

/// البرية والمزرعة: اختار حيوان من المكان المطلوب.
QuizQuestion buildWildFarm(Random rnd) {
  final bool wantFarm = rnd.nextBool();
  final List<Animal> pool = animals
      .where((Animal a) => a.isFarm == wantFarm)
      .toList();
  final List<Animal> others = animals
      .where((Animal a) => a.isFarm != wantFarm)
      .toList();
  final Animal target = pool[rnd.nextInt(pool.length)];
  final List<Animal> distractors = _shuffle(others, rnd).take(2).toList();

  return QuizQuestion(
    prompt: 'دوس على حيوان من ${wantFarm ? 'المزرعة' : 'البرية'}',
    correctMessage: 'صح! ⭐',
    options: <QuizOption>[
      for (final Animal animal in _shuffle(<Animal>[
        target,
        ...distractors,
      ], rnd))
        QuizOption(
          id: animal.slug,
          isRight: animal.slug == target.slug,
          label: animal.name,
          art: Text(animal.emoji, style: const TextStyle(fontSize: 34)),
        ),
    ],
  );
}

/* ------------------------------------------ الأم وصغيرها */

/// صغير الحيوان واسمه.
class BabyPair {
  const BabyPair(this.mother, this.baby, this.emoji, this.babyEmoji);

  final String mother;
  final String baby;
  final String emoji;
  final String babyEmoji;
}

/// أزواج الأم والصغير — منقولة من BABY_PAIRS في علّمني، من غير زوج
/// الماعز/جدي: «جدي» في المصري بتتقرأ «جَدّي» (الجد)، فالكارت الصح كان
/// بيلخبط الطفل.
const List<BabyPair> babyPairs = <BabyPair>[
  BabyPair('بقرة', 'عجل', '🐄', '🐄'),
  BabyPair('دجاجة', 'كتكوت', '🐔', '🐥'),
  BabyPair('قطة', 'قطة صغيرة', '🐈', '🐱'),
  BabyPair('كلب', 'جرو', '🐕', '🐶'),
  BabyPair('خروف', 'حمل', '🐑', '🐑'),
  BabyPair('حصان', 'مهر', '🐴', '🐴'),
  BabyPair('بطة', 'بطة صغيرة', '🦆', '🦆'),
];

/// الأم وصغيرها: مين صغير الأم دي؟
QuizQuestion buildBabyMatch(Random rnd) {
  final BabyPair target = babyPairs[rnd.nextInt(babyPairs.length)];
  final List<BabyPair> others = _shuffle(
    babyPairs.where((BabyPair p) => p.mother != target.mother).toList(),
    rnd,
  ).take(2).toList();

  return QuizQuestion(
    prompt: 'مين صغير ال${target.mother}؟',
    correctMessage: 'صح! ⭐',
    options: <QuizOption>[
      for (final BabyPair pair in _shuffle(<BabyPair>[target, ...others], rnd))
        QuizOption(
          id: pair.mother,
          isRight: pair.mother == target.mother,
          label: pair.baby,
          art: Text(pair.babyEmoji, style: const TextStyle(fontSize: 34)),
        ),
    ],
  );
}
