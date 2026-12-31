import 'package:material_ui/material_ui.dart';

import '../../core/app/app_module.dart';
import '../../core/app/section_descriptor.dart';
import '../../core/domain/difficulty_config.dart';
import 'presentation/screens/arabic_learning_screen.dart';

/// وحدة قسم "تعلّم العربية".
///
/// هذا الملف هو الواجهة الوحيدة للقسم مع بقية التطبيق: منه تُبنى البطاقة في
/// الشاشة الرئيسية، ومنه يعرف الراوتر أي شاشة يفتح. كل التفاصيل (البيانات،
/// المنطق، الواجهة) داخل هذا المجلد.
class ArabicLearningModule implements AppModule {
  const ArabicLearningModule();

  @override
  SectionDescriptor get section => const SectionDescriptor(
        key: 'arabic',
        titleAr: 'تعلّم العربية',
        subtitleAr: 'حروف وكلمات ونطق صوتي',
        icon: Icons.abc_rounded,
        color: Color(0xFF3F8CFF),
      );

  @override
  Widget buildScreen(BuildContext context) => const ArabicLearningScreen();

  @override
  String homeSummary(DifficultyConfig config) =>
      '${config.letterCount} حرفًا • نطق صوتي';
}
