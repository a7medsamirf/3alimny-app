import '../constants/app_constants.dart';

/// مستويات الصعوبة الثلاثة.
///
/// الصعوبة **سياسة على مستوى التطبيق** لا تخص قسمًا واحدًا: كل الأقسام تقرأ
/// منها، ولهذا تعيش في `core/domain` بدل أن تكون داخل ميزة بعينها. العمر يحدد
/// المستوى تلقائيًا ([DifficultyLevel.forAge])، ويمكن لولي الأمر تثبيته يدويًا
/// من الشاشة الرئيسية.
enum DifficultyLevel {
  /// 3–5 سنوات: أرقام 1–10، حروف أساسية، 4 بطاقات، عمود سوروبان واحد.
  easy,

  /// 6–8 سنوات: كلمات وجمل بسيطة، جمع وطرح، 8 بطاقات، عمودان.
  medium,

  /// 9+ سنوات: تحديات سريعة، حساب ذهني متقدم، 12 بطاقة، ثلاثة أعمدة.
  hard;

  /// الاسم العربي الظاهر في الواجهة.
  String get labelAr => switch (this) {
        DifficultyLevel.easy => 'سهل',
        DifficultyLevel.medium => 'متوسط',
        DifficultyLevel.hard => 'صعب',
      };

  /// نطاق العمر المرتبط بالمستوى (للعرض فقط).
  String get ageRangeAr => switch (this) {
        DifficultyLevel.easy => '٣ – ٥ سنوات',
        DifficultyLevel.medium => '٦ – ٨ سنوات',
        DifficultyLevel.hard => '٩ سنوات فأكثر',
      };

  /// يحوّل عمر الطفل إلى مستوى الصعوبة الافتراضي.
  ///
  /// 3–5 سهل، 6–8 متوسط، 9–12 صعب. أي عمر خارج النطاق يُقيَّد بأقرب طرف حتى
  /// لا يتعطل التطبيق بمدخل غير متوقع.
  static DifficultyLevel forAge(int age) {
    final int safeAge = age.clamp(
      AppConstants.minChildAge,
      AppConstants.maxChildAge,
    );
    if (safeAge <= 5) return DifficultyLevel.easy;
    if (safeAge <= 8) return DifficultyLevel.medium;
    return DifficultyLevel.hard;
  }

  /// المستوى التالي في الدورة (سهل ← متوسط ← صعب ← سهل).
  DifficultyLevel get next =>
      DifficultyLevel.values[(index + 1) % DifficultyLevel.values.length];

  /// يحوّل نصًا محفوظًا في التخزين إلى قيمة، مع افتراضي آمن.
  static DifficultyLevel fromName(String? value) {
    return DifficultyLevel.values.firstWhere(
      (DifficultyLevel level) => level.name == value,
      orElse: () => DifficultyLevel.easy,
    );
  }
}
