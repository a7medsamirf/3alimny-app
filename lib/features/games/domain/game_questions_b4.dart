import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/arabic_text.dart';
import '../../arabic_learning/domain/arabic_content.dart';
import 'game_questions_b1.dart';
import 'game_questions_b2.dart';
import 'game_questions_b3.dart';
import 'quiz_models_v2.dart';

/// الدفعة الرابعة من مولّدات الألعاب — نفس علّمني
/// (src/features/games/phonics.jsx وquiz.jsx وpositions.jsx).

/// أول صوت: الطفل بيسمع الكلمة المسجّلة ويختار الحرف اللي بتبدأ بيه.
QuizQuestion buildFirstSound(Random random) {
  final ArabicLetter target =
      arabicLetters[random.nextInt(arabicLetters.length)];
  final List<ArabicLetter> others =
      arabicLetters.where((ArabicLetter l) => l.id != target.id).toList()
        ..shuffle(random);
  final List<ArabicLetter> options = <ArabicLetter>[target, ...others.take(2)]
    ..shuffle(random);
  return QuizQuestion(
    prompt: 'اسمع الكلمة واختار الحرف اللي بتبدأ بيه',
    clip: target.wordAudio,
    options: <QuizOption>[
      for (final ArabicLetter letter in options)
        QuizOption(
          id: 'l${letter.id}',
          isRight: letter.id == target.id,
          label: letter.letter,
        ),
    ],
    correctMessage: '${target.word} بتبدأ بحرف ${target.letter}',
  );
}

/// صوت الحرف: الطفل بيسمع صوت الحرف ويختار الكلمة اللي بتبدأ بيه.
QuizQuestion buildSoundHunt(Random random) {
  final ArabicLetter target =
      arabicLetters[random.nextInt(arabicLetters.length)];
  final List<ArabicLetter> others =
      arabicLetters.where((ArabicLetter l) => l.id != target.id).toList()
        ..shuffle(random);
  final List<ArabicLetter> options = <ArabicLetter>[target, ...others.take(2)]
    ..shuffle(random);
  return QuizQuestion(
    prompt: 'اسمع صوت الحرف واختار الكلمة اللي بتبدأ بيه',
    clip: target.audio,
    options: <QuizOption>[
      for (final ArabicLetter letter in options)
        QuizOption(
          id: 'w${letter.id}',
          isRight: letter.id == target.id,
          label: letter.word,
          art: Text(letter.emoji, style: const TextStyle(fontSize: 34)),
        ),
    ],
    correctMessage: '${target.word} بتبدأ بحرف ${target.letter}',
  );
}

/// الحرف فين؟ — الطفل يشوف الكلمة والحرف ملوّن جواها ويقول مكانه.
QuizQuestion buildPosition(Random random) {
  for (int attempt = 0; attempt < 60; attempt++) {
    final ArabicLetter letter =
        arabicLetters[random.nextInt(arabicLetters.length)];
    final String word = stripArabicDiacritics(letter.word);
    final int index = word.indexOf(letter.letter);
    if (index < 0) continue;
    // لو الحرف متكرر المكان مش واضح، فبنجرب حرف تاني.
    if (word.indexOf(letter.letter, index + 1) >= 0) continue;
    final String where = index == 0
        ? 'أول الكلمة'
        : (index == word.length - 1 ? 'آخر الكلمة' : 'في النص');
    return QuizQuestion(
      prompt: 'حرف ${letter.letter} فين في كلمة ${letter.word}؟',
      clip: letter.wordAudio,
      display: _PositionWord(word: word, letter: letter.letter),
      options: <QuizOption>[
        for (final String option in <String>[
          'أول الكلمة',
          'في النص',
          'آخر الكلمة',
        ])
          QuizOption(id: option, isRight: option == where, label: option),
      ],
      correctMessage: 'صح! حرف ${letter.letter} $where',
    );
  }
  // خطة احتياطية: أول حرف في المنهج.
  const ArabicLetter fallback = ArabicLetter(
    id: 1,
    letter: 'أ',
    name: 'أَلِف',
    sound: 'أَ',
    word: 'أَسَد',
    emoji: '🦁',
    audio: 'letter-alif',
    wordAudio: 'word-alif',
  );
  return QuizQuestion(
    prompt: 'حرف أ فين في كلمة أَسَد؟',
    clip: fallback.wordAudio,
    display: const _PositionWord(word: 'أسد', letter: 'أ'),
    options: const <QuizOption>[
      QuizOption(id: 'أول الكلمة', isRight: true, label: 'أول الكلمة'),
      QuizOption(id: 'في النص', isRight: false, label: 'في النص'),
      QuizOption(id: 'آخر الكلمة', isRight: false, label: 'آخر الكلمة'),
    ],
  );
}

/// الكلمة مكتوبة وحرفها ملوّن في مكانه.
class _PositionWord extends StatelessWidget {
  const _PositionWord({required this.word, required this.letter});

  final String word;
  final String letter;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = DefaultTextStyle.of(context).style.merge(
      const TextStyle(
        fontSize: 34,
        height: 1,
        fontWeight: FontWeight.w900,
        color: AppColors.ink,
      ),
    );
    final TextPainter painter = TextPainter(
      text: TextSpan(text: word, style: style),
      textDirection: TextDirection.rtl,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();

    // حدود الحرف نفسه من الـTextPainter، فالتظليل بيقف على الحرف بالظبط
    // والكلمة بتفضل متوصلة زي ما بتتكتب.
    final int index = word.indexOf(letter);
    final List<TextBox> boxes = index < 0
        ? const <TextBox>[]
        : painter.getBoxesForSelection(
            TextSelection(
              baseOffset: index,
              extentOffset: index + letter.length,
            ),
            boxHeightStyle: ui.BoxHeightStyle.tight,
            boxWidthStyle: ui.BoxWidthStyle.tight,
          );

    Rect bounds = Rect.fromLTWH(0, 0, painter.width, painter.height);
    for (final TextBox box in boxes) {
      bounds = bounds.expandToInclude(box.toRect().inflate(2));
    }

    return SizedBox(
      width: bounds.width,
      height: bounds.height,
      child: CustomPaint(
        painter: _WordHighlight(
          text: painter,
          boxes: boxes,
          origin: bounds.topLeft,
        ),
      ),
    );
  }
}

/// بيرسم تظليل ورا حدود الحرف، وبعده الكلمة نفسها.
class _WordHighlight extends CustomPainter {
  _WordHighlight({
    required this.text,
    required this.boxes,
    required this.origin,
  });

  final TextPainter text;
  final List<TextBox> boxes;
  final Offset origin;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = AppColors.sun;
    for (final TextBox box in boxes) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          box.toRect().inflate(2).shift(-origin),
          const Radius.circular(6),
        ),
        paint,
      );
    }
    text.paint(canvas, -origin);
  }

  @override
  bool shouldRepaint(covariant _WordHighlight old) =>
      old.boxes != boxes || old.text.text != text.text;
}

/// امتحان صغير: أسئلة من كل الألعاب اللي الطفل اتعلمها.
QuizQuestion buildQuizMix(Random random) {
  final List<QuestionBuilder> builders = <QuestionBuilder>[
    buildOdd,
    buildSeq,
    buildAdd,
    buildMoreLess,
    buildCountMatch,
    buildShapes,
    buildSizeCompare,
    buildMissing,
    buildBalloons,
  ];
  return builders[random.nextInt(builders.length)](random);
}
