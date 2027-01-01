import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// سؤال واحد في أي لعبة اختيار من متعدد.
class QuizQuestion {
  const QuizQuestion({
    required this.prompt,
    this.display,
    required this.options,
    this.correctMessage = 'برافو! ⭐',
    this.clip,
  });

  /// نص السؤال فوق.
  final String prompt;

  /// عنصر معروض (إيموجي كبير، سطر أرقام، نمط…).
  final Widget? display;

  final List<QuizOption> options;

  /// رسالة النجاح تحت.
  final String correctMessage;

  /// صوت بيتشغّل مع السؤال (اختياري) — زي صوت الحيوان.
  final String? clip;
}

/// اختيار واحد: ممكن يكون نص أو رسمة (لون، كروت عدّ).
class QuizOption {
  const QuizOption({
    required this.id,
    required this.isRight,
    this.label,
    this.art,
  });

  final String id;
  final bool isRight;
  final String? label;
  final Widget? art;
}

/// مولّد سؤال جديد لكل جولة.
typedef QuestionBuilder = QuizQuestion Function(Random random);
