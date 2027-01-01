import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/arabic_digits.dart';
import 'quiz_models_v2.dart';

/// الدفعة التالتة من مولّدات الألعاب — نفس علّمني (games2.jsx).
/// بالونات الأرقام: الطفل بيعد البالونات ويختار الرقم.
QuizQuestion buildBalloons(Random random) {
  final int count = 3 + random.nextInt(6); // ٣..٨
  final Set<int> picks = <int>{count};
  while (picks.length < 3) {
    final int candidate = (count + random.nextInt(5) - 2).clamp(1, 10);
    if (candidate != count) picks.add(candidate);
  }
  final List<int> options = picks.toList()..shuffle(random);
  return QuizQuestion(
    prompt: 'عد البالونات واختار الرقم',
    display: _Balloons(count: count),
    options: <QuizOption>[
      for (final int n in options)
        QuizOption(id: 'n$n', isRight: n == count, label: arabicNumber(n)),
    ],
    correctMessage: 'عدّيتهم صح! ⭐',
  );
}

/// صف بالونات مرسومة (مش إيموجي) — العدد اللي الطفل بيعدّه.
class _Balloons extends StatelessWidget {
  const _Balloons({required this.count});

  final int count;

  static const List<int> _palette = <int>[
    0xFFFF6B6B,
    0xFFFFD233,
    0xFF3E6FC4,
    0xFF17A97C,
    0xFFB4A4EE,
    0xFFFF9E3D,
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 4,
      children: <Widget>[
        for (int i = 0; i < count; i++)
          _Balloon(color: Color(_palette[i % _palette.length])),
      ],
    );
  }
}

class _Balloon extends StatelessWidget {
  const _Balloon({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      height: 46,
      child: Column(
        children: <Widget>[
          Container(
            width: 30,
            height: 32,
            alignment: const Alignment(-0.35, -0.45),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.ink, width: 2.5),
            ),
            child: Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Container(width: 2, height: 12, color: AppColors.ink),
        ],
      ),
    );
  }
}
