import 'package:material_ui/material_ui.dart';

/// أحجام الشاشة الثلاثة المستخدمة في التصميم المتجاوب.
enum ScreenSize {
  /// هاتف
  compact,

  /// تابلت صغير / نافذة ويندوز متوسطة
  medium,

  /// تابلت كبير / شاشة ويندوز كاملة
  expanded,
}

/// أدوات تجاوب مشتركة بين كل الشاشات.
///
/// التطبيق يعمل على الهاتف والتابلت وويندوز بالكود نفسه: الشاشات تختار عدد
/// الأعمدة والحشو من هنا بدل كتابة أرقام ثابتة.
extension ResponsiveContext on BuildContext {
  /// عرض الشاشة الحالي.
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// حجم الشاشة الحالي.
  ScreenSize get screenSize {
    final double width = screenWidth;
    if (width < 600) return ScreenSize.compact;
    if (width < 1024) return ScreenSize.medium;
    return ScreenSize.expanded;
  }

  /// هل الشاشة هاتف؟
  bool get isCompact => screenSize == ScreenSize.compact;

  /// هل الشاشة واسعة (تابلت كبير أو ويندوز)؟
  bool get isExpanded => screenSize == ScreenSize.expanded;

  /// حشو أفقي مناسب لحجم الشاشة.
  double get horizontalPadding => switch (screenSize) {
        ScreenSize.compact => 16,
        ScreenSize.medium => 28,
        ScreenSize.expanded => 48,
      };

  /// عدد أعمدة شبكة بطاقات الأقسام.
  int get sectionGridColumns => switch (screenSize) {
        ScreenSize.compact => 1,
        ScreenSize.medium => 2,
        ScreenSize.expanded => 4,
      };

  /// أقصى عرض للمحتوى على شاشات سطح المكتب حتى لا يتمدد النص بلا حد.
  double get contentMaxWidth => isExpanded ? 1200 : double.infinity;
}
