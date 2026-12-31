import 'package:material_ui/material_ui.dart';

import '../../core/app/app_module.dart';
import '../../core/app/section_descriptor.dart';
import '../../core/domain/difficulty_config.dart';
import 'presentation/screens/english_learning_screen.dart';

/// وحدة قسم "تعلّم الإنجليزية" (Phonics، واجهة LTR).
class EnglishLearningModule implements AppModule {
  const EnglishLearningModule();

  @override
  SectionDescriptor get section => const SectionDescriptor(
        key: 'english',
        titleAr: 'تعلّم الإنجليزية',
        subtitleAr: 'Phonics وحروف وكلمات',
        icon: Icons.translate_rounded,
        color: Color(0xFF00A98F),
      );

  @override
  Widget buildScreen(BuildContext context) => const EnglishLearningScreen();

  @override
  String homeSummary(DifficultyConfig config) =>
      '${config.letterCount} حرفًا • Phonics';
}
