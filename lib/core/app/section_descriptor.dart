import 'package:material_ui/material_ui.dart';

/// وصف قسم في التطبيق.
///
/// هذا هو العقد الوحيد بين الشاشة الرئيسية والراوتر والأقسام: كل قسم يعلن
/// [SectionDescriptor] واحدًا، ومنه تُبنى بطاقة الشاشة الرئيسية ومسار التنقل
/// دون أي كود مكتوب يدويًا لكل قسم.
@immutable
class SectionDescriptor {
  const SectionDescriptor({
    required this.key,
    required this.titleAr,
    required this.subtitleAr,
    required this.icon,
    required this.color,
  });

  /// مفتاح ثابت لا يتغير (يُستخدم في المسار وفي أي تحليلات لاحقًا).
  final String key;

  /// عنوان القسم في الواجهة.
  final String titleAr;

  /// سطر توضيحي تحت العنوان.
  final String subtitleAr;

  /// أيقونة البطاقة.
  final IconData icon;

  /// اللون المميز للقسم (يُستخدم في البطاقة والشاشة).
  final Color color;

  /// مسار التنقل المشتق من المفتاح: `/arabic` مثلًا.
  String get route => '/$key';
}
