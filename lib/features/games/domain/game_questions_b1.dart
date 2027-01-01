import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../arabic_learning/domain/arabic_content.dart';
import '../../colors/domain/color_item.dart';
import 'quiz_models_v2.dart';

/// مولّدات أسئلة الألعاب — كل دالة بترجّع [QuizQuestion] جديد كل جولة.
///
/// القواعد منقولة من علّمني (src/features/games/activities.jsx وgames2.jsx):
/// نفس عدد الجولات، ونفس نوع السؤال، ونفس شكل الاختيارات.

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

Widget _bigText(String text, {double size = 40, Color color = AppColors.ink}) {
  return Text(
    text,
    style: TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w900,
      color: color,
      height: 1.2,
    ),
  );
}

/// خيارات أرقام: الرقم الصح + اختيارين قريبين منه.
List<QuizOption> _numberOptions(int answer, Random rnd, {int max = 20}) {
  final Set<int> picks = <int>{answer};
  int guard = 0;
  while (picks.length < 3 && guard < 40) {
    guard++;
    final int delta = rnd.nextInt(5) - 2;
    final int candidate = answer + delta;
    if (candidate < 0 || candidate > max) continue;
    picks.add(candidate);
  }
  return <QuizOption>[
    for (final int n in _shuffle(picks.toList(), rnd))
      QuizOption(id: '$n', isRight: n == answer, label: arabicNumber(n)),
  ];
}

/* ------------------------------------------------------------- المختلف */

const List<List<String>> _oddSets = <List<String>>[
  <String>['🦁', '🐴', '🐑', '🐘', '🦒', '🐸'],
  <String>['🍎', '🍌', '🍇', '🍋', '🍉', '🍓'],
  <String>['🚗', '✈️', '🚕', '🚌', '🚲', '🚂'],
  <String>['🎈', '🧸', '🪀', '⚽', '🎮', '🪁'],
  <String>['🌹', '🌻', '🌷', '🌼', '🌺', '🌸'],
];

/// المختلف: تلاتة من مجموعة وواحد من مجموعة تانية.
QuizQuestion buildOdd(Random rnd) {
  final List<List<String>> sets = _shuffle(_oddSets, rnd);
  final List<String> group = _shuffle(sets[0], rnd).take(3).toList();
  final String odd = sets[1][rnd.nextInt(sets[1].length)];
  final List<String> items = _shuffle(<String>[...group, odd], rnd);
  return QuizQuestion(
    prompt: 'دوس على الحاجة اللي مش زي الباقي 👇',
    correctMessage: 'برافو! ⭐',
    options: <QuizOption>[
      for (int i = 0; i < items.length; i++)
        QuizOption(
          id: 'o$i',
          isRight: items[i] == odd,
          art: Text(items[i], style: const TextStyle(fontSize: 46)),
        ),
    ],
  );
}

/* --------------------------------------------------------- مين أكتر؟ */

/// مين أكتر / أقل: كرتين فيهما عددين مختلفين من الرموز.
QuizQuestion buildMoreLess(Random rnd) {
  int a = 2 + rnd.nextInt(5);
  int b = 2 + rnd.nextInt(5);
  while (b == a) {
    b = 2 + rnd.nextInt(5);
  }
  final bool wantMore = rnd.nextBool();
  final int right = wantMore ? (a > b ? a : b) : (a < b ? a : b);

  Widget card(int count, String emoji) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 2,
      runSpacing: 2,
      children: <Widget>[
        for (int i = 0; i < count; i++)
          Text(emoji, style: const TextStyle(fontSize: 22)),
      ],
    );
  }

  return QuizQuestion(
    prompt: 'دوس على اللي فيه ${wantMore ? 'أكتر' : 'أقل'}',
    correctMessage: 'صح! ⭐',
    options: <QuizOption>[
      QuizOption(id: 'a', isRight: a == right, art: card(a, '🍓')),
      QuizOption(id: 'b', isRight: b == right, art: card(b, '🐝')),
    ],
  );
}

/* ------------------------------------------------------ الأرقام الناقصة */

/// سطر أرقام متتالي فيه خانة ناقصة.
QuizQuestion buildSeq(Random rnd) {
  final int start = rnd.nextInt(8);
  final List<int> seq = <int>[start, start + 1, start + 2, start + 3];
  final int hole = 1 + rnd.nextInt(2);
  final int missing = seq[hole];
  return QuizQuestion(
    prompt: 'كمّل السطر — مين الرقم الناقص؟',
    correctMessage: 'كمّلت السطر! ⭐',
    display: Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          for (int i = 0; i < seq.length; i++)
            Container(
              width: 52,
              height: 62,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: i == hole ? AppColors.sun : AppColors.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.ink, width: 3),
              ),
              child: Text(
                i == hole ? '؟' : arabicNumber(seq[i]),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
            ),
        ],
      ),
    ),
    options: _numberOptions(missing, rnd),
  );
}

/* ------------------------------------------------------------- اجمع */

/// جمع بسيط: تفاح + موز = ؟
QuizQuestion buildAdd(Random rnd) {
  final int a = 1 + rnd.nextInt(4);
  final int b = 1 + rnd.nextInt(4);
  return QuizQuestion(
    prompt: 'اجمع الرقمين',
    correctMessage: 'مجموع صح! ⭐',
    display: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Wrap(
          spacing: 1,
          children: <Widget>[
            for (int i = 0; i < a; i++)
              const Text('🍎', style: TextStyle(fontSize: 24)),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            '+',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
        ),
        Wrap(
          spacing: 1,
          children: <Widget>[
            for (int i = 0; i < b; i++)
              const Text('🍌', style: TextStyle(fontSize: 24)),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            '=',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
        ),
        const Text(
          '؟',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
        ),
      ],
    ),
    options: _numberOptions(a + b, rnd, max: 12),
  );
}

/* ------------------------------------------------------- الحرف الأول */

/// الحرف الأول: صورة وكلمة، اختار الحرف اللي بتبدأ بيه.
QuizQuestion buildFirst(Random rnd) {
  final ArabicLetter target = arabicLetters[rnd.nextInt(arabicLetters.length)];
  final List<ArabicLetter> others = _shuffle(
    arabicLetters.where((ArabicLetter l) => l.letter != target.letter).toList(),
    rnd,
  ).take(3).toList();

  return QuizQuestion(
    prompt: 'الكلمة دي بتبدأ بإيه؟',
    correctMessage: 'برافو! ⭐',
    display: Column(
      children: <Widget>[
        Text(target.emoji, style: const TextStyle(fontSize: 54)),
        const SizedBox(height: 6),
        _bigText(target.word, size: 30),
      ],
    ),
    options: <QuizOption>[
      for (final ArabicLetter l in _shuffle(<ArabicLetter>[
        target,
        ...others,
      ], rnd))
        QuizOption(id: 'l${l.id}', isRight: l.id == target.id, label: l.letter),
    ],
  );
}

/* -------------------------------------------------------- لاقي اللون */

/// لاقي اللون: اسم اللون فوق، واختار المربّع الصح.
QuizQuestion buildFindColor(Random rnd) {
  final ColorItem target = appColors[rnd.nextInt(appColors.length)];
  final List<ColorItem> others = _shuffle(
    appColors.where((ColorItem c) => c.key != target.key).toList(),
    rnd,
  ).take(3).toList();

  return QuizQuestion(
    prompt: 'فين لون ${target.name}؟',
    correctMessage: 'لقيته! ⭐',
    options: <QuizOption>[
      for (final ColorItem c in _shuffle(<ColorItem>[target, ...others], rnd))
        QuizOption(
          id: c.key,
          isRight: c.key == target.key,
          art: SizedBox.expand(
            child: Container(
              decoration: BoxDecoration(
                color: Color(c.hex),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.ink, width: 3),
              ),
            ),
          ),
        ),
    ],
  );
}

/* ------------------------------------------------------------- الأنماط */

const List<List<String>> _patternSets = <List<String>>[
  <String>['🍎', '🍌', '🍇'],
  <String>['⭐', '🌙', '☀️'],
  <String>['🔴', '🔵', '🟡'],
  <String>['🐟', '🐙', '🦀'],
];

/// الأنماط: سطر بيكرّر نفسه، اختار اللي يكمّله.
QuizQuestion buildPatterns(Random rnd) {
  final List<String> set = _patternSets[rnd.nextInt(_patternSets.length)];
  final List<String> cycle = _shuffle(
    set,
    rnd,
  ).take(rnd.nextBool() ? 2 : 3).toList();
  final List<String> shown = <String>[
    for (int i = 0; i < 4; i++) cycle[i % cycle.length],
  ];
  final String answer = cycle[4 % cycle.length];

  return QuizQuestion(
    prompt: 'كمّل النمط',
    correctMessage: 'نمط صح! ⭐',
    display: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (final String emoji in shown)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Text(emoji, style: const TextStyle(fontSize: 34)),
          ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            '؟',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
          ),
        ),
      ],
    ),
    options: <QuizOption>[
      for (int i = 0; i < cycle.length; i++)
        QuizOption(
          id: 'p$i',
          isRight: cycle[i] == answer,
          art: Text(cycle[i], style: const TextStyle(fontSize: 40)),
        ),
    ],
  );
}

/* -------------------------------------------------------- إيه الناقص؟ */

/// إيه الناقص: سطر فيه عنصر واحد مكانه علامة استفهام.
QuizQuestion buildMissing(Random rnd) {
  final List<String> set = _patternSets[rnd.nextInt(_patternSets.length)];
  final List<String> row = _shuffle(set, rnd);
  final int hole = 1 + rnd.nextInt(row.length - 1);
  final String answer = row[hole];

  return QuizQuestion(
    prompt: 'إيه اللي ناقص في السطر؟',
    correctMessage: 'صح! ⭐',
    display: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int i = 0; i < row.length; i++)
          Container(
            width: 54,
            height: 54,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: i == hole ? AppColors.sun : AppColors.paper,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.ink, width: 3),
            ),
            child: Text(
              i == hole ? '؟' : row[i],
              style: const TextStyle(fontSize: 26),
            ),
          ),
      ],
    ),
    options: <QuizOption>[
      for (int i = 0; i < row.length; i++)
        QuizOption(
          id: 'm$i',
          isRight: row[i] == answer,
          art: Text(row[i], style: const TextStyle(fontSize: 38)),
        ),
    ],
  );
}
