/// واجهة التخزين المحلي.
///
/// الميزات لا تعرف `shared_preferences`: تطلب [StoragePort] من المزوّدات فقط.
/// في الاختبارات نحقن تنفيذًا وهميًا في الذاكرة، ويمكن لاحقًا استبدال
/// shared_preferences بقاعدة بيانات محلية دون تعديل أي ميزة.
abstract interface class StoragePort {
  /// قراءة خريطة JSON محفوظة، أو `null` إن لم توجد أو كانت تالفة.
  Map<String, dynamic>? readMap(String key);

  /// حفظ خريطة كـ JSON.
  Future<void> writeMap(String key, Map<String, dynamic> value);

  /// قراءة قيمة منطقية.
  bool readBool(String key, {bool defaultValue = false});

  /// حفظ قيمة منطقية.
  Future<void> writeBool(String key, bool value);

  /// حذف مفتاح واحد.
  Future<void> remove(String key);

  /// حذف كل بيانات التطبيق.
  Future<void> clearAll();
}
