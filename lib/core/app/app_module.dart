import 'package:material_ui/material_ui.dart';

import '../domain/difficulty_config.dart';
import 'section_descriptor.dart';

/// وحدة قسم: كل ميزة تعليمية تُصدّر وحدة واحدة تنفّذ هذا العقد.
///
/// الفائدة: إضافة قسم جديد = إنشاء مجلد ميزة + كتابة وحدة واحدة + سطر واحد في
/// `app_modules.dart`. لا تُعدَّل الشاشة الرئيسية ولا الراوتر ولا أي قسم آخر.
///
/// كل ميزة تحتوي طبقاتها الثلاث (data / domain / presentation) بنفسها، ولا
/// تستورد شيئًا من ميزة أخرى؛ ما تحتاجه مشتركًا (الصعوبة، الخدمات، الثيم،
/// الأدوات) يأتي من `core/`.
abstract interface class AppModule {
  /// وصف القسم: المفتاح والعنوان والأيقونة واللون.
  SectionDescriptor get section;

  /// بناء شاشة القسم. تُستدعى من الراوتر فقط.
  Widget buildScreen(BuildContext context);

  /// ملخص قصير يظهر على بطاقة القسم في الشاشة الرئيسية، بحسب الصعوبة الحالية.
  ///
  /// كل ميزة تعرف ما يهمها (حروف؟ بطاقات؟ أعمدة؟)، فلا تحتاج الشاشة الرئيسية
  /// إلى `switch` على أنواع الأقسام.
  String homeSummary(DifficultyConfig config);
}
