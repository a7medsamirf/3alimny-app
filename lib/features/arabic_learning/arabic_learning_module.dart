import 'package:material_ui/material_ui.dart';

import '../../core/app/app_module.dart';
import '../../core/app/section_descriptor.dart';
import '../../core/domain/difficulty_config.dart';
import 'presentation/screens/arabic_hub_screen.dart';

/// وحدة قسم "العربي": الحروف والأرقام والمدود بأصوات مسجّلة.
///
/// الشاشة تقرأ القسم الفرعي المطلوب من `arguments` لو موجود (زي ما الشاشة
/// الرئيسية بتبعت `letters`)، وإلا بتفتح البانر والمداخل.
class ArabicLearningModule implements AppModule {
  const ArabicLearningModule();

  @override
  SectionDescriptor get section => const SectionDescriptor(
        key: 'arabic',
        titleAr: 'العربي',
        subtitleAr: 'حروف وأرقام ونطق',
        icon: Icons.abc_rounded,
        color: Color(0xFFFF6B6B),
      );

  @override
  Widget buildScreen(BuildContext context) {
    final Object? arguments = ModalRoute.of(context)?.settings.arguments;
    return ArabicHubScreen(
      initialSection: arguments is String ? arguments : null,
    );
  }

  @override
  String homeSummary(DifficultyConfig config) => '٢٨ حرف · ٢١ رقم';
}
