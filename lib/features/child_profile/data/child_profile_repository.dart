import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/ports/storage_port.dart';
import '../../../core/services/service_providers.dart';
import '../domain/models/child_profile.dart';

/// مزوّد مستودع ملف الطفل.
final Provider<ChildProfileRepository> childProfileRepositoryProvider =
    Provider<ChildProfileRepository>(
  (ref) => ChildProfileRepository(ref.watch(storagePortProvider)),
);

/// قراءة/كتابة ملف الطفل في التخزين المحلي.
///
/// طبقة `data` لا تعرف شيئًا عن الواجهة ولا عن shared_preferences: تأخذ
/// [StoragePort] وتُرجع نماذج `domain`. هذا ما يسمح لاحقًا باستبدال التخزين
/// (قاعدة بيانات محلية مثلًا) أو باستخدام تنفيذ وهمي في الاختبارات دون لمس
/// الواجهة.
class ChildProfileRepository {
  ChildProfileRepository(this._storage);

  final StoragePort _storage;

  /// تحميل الملف، أو `null` إذا لم يُنشأ بعد (أول تشغيل).
  ChildProfile? load() {
    final Map<String, dynamic>? json =
        _storage.readMap(AppConstants.storageKeyChildProfile);
    if (json == null) return null;
    final ChildProfile profile = ChildProfile.fromJson(json);
    return profile.isOnboarded ? profile : null;
  }

  /// حفظ الملف.
  Future<void> save(ChildProfile profile) async {
    await _storage.writeMap(
      AppConstants.storageKeyChildProfile,
      profile.toJson(),
    );
    await _storage.writeBool(AppConstants.storageKeyFirstRunDone, true);
  }

  /// حذف الملف بالكامل (إعادة التطبيق لحالة أول تشغيل).
  Future<void> clear() async {
    await _storage.remove(AppConstants.storageKeyChildProfile);
    await _storage.writeBool(AppConstants.storageKeyFirstRunDone, false);
  }
}
