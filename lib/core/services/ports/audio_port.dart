/// واجهة الصوت (النطق).
///
/// الأقسام تنادي `speakArabic` / `speakEnglish` فقط، ولا تستورد أي مكتبة
/// نطق. هذا يسمح بتنفيذ وهمي في الاختبارات، أو استبدال محرك النطق بملفات
/// صوت مسجّلة لاحقًا، دون تغيير أي شاشة.
abstract interface class AudioPort {
  /// هل النطق مدعوم على هذه المنصة؟
  bool get isSupported;

  /// نطق نص عربي.
  Future<void> speakArabic(String text);

  /// نطق نص إنجليزي.
  Future<void> speakEnglish(String text);

  /// إيقاف أي نطق جارٍ.
  Future<void> stop();
}
