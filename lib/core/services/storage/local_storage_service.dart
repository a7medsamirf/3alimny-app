import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../ports/storage_port.dart';

/// تنفيذ [StoragePort] فوق shared_preferences.
///
/// هذا هو **الملف الوحيد** في التطبيق الذي يستورد shared_preferences. كل
/// بيانات الطفل محلية على الجهاز فقط — لا شبكة ولا حسابات.
class LocalStorageService implements StoragePort {
  LocalStorageService(this._prefs);

  /// تُنشئ الخدمة بعد تحميل shared_preferences.
  ///
  /// هذه هي الطريقة الوحيدة التي يلمس بها التطبيق shared_preferences من
  /// الخارج: `main()` ينادي `LocalStorageService.create()` فقط.
  static Future<LocalStorageService> create() async {
    return LocalStorageService(await SharedPreferences.getInstance());
  }

  final SharedPreferences _prefs;

  @override
  Map<String, dynamic>? readMap(String key) {
    final String? raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } on FormatException {
      // بيانات تالفة: نتعامل معها كأنها غير موجودة بدل أن نتعطل.
      return null;
    }
  }

  @override
  Future<void> writeMap(String key, Map<String, dynamic> value) async {
    await _prefs.setString(key, jsonEncode(value));
  }

  @override
  bool readBool(String key, {bool defaultValue = false}) =>
      _prefs.getBool(key) ?? defaultValue;

  @override
  Future<void> writeBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  @override
  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
