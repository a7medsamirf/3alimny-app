import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/domain/difficulty_config.dart';
import '../../../../core/domain/difficulty_level.dart';
import '../../data/child_profile_repository.dart';
import '../../domain/models/child_profile.dart';

/// حالة ملف الطفل.
///
/// `build()` متزامن لأنه يقرأ من [ChildProfileRepository] الذي يقرأ من
/// shared_preferences المحمّلة مسبقًا في `main()`، فلا حاجة لشاشة تحميل.
/// ملف فارغ (`isOnboarded == false`) يعني أن التطبيق في أول تشغيل.
final NotifierProvider<ChildProfileNotifier, ChildProfile> childProfileProvider =
    NotifierProvider<ChildProfileNotifier, ChildProfile>(
  ChildProfileNotifier.new,
);

/// مستوى الصعوبة الفعلي (يدوي أو محسوب من العمر).
final Provider<DifficultyLevel> difficultyLevelProvider =
    Provider<DifficultyLevel>(
  (ref) => ref.watch(childProfileProvider).effectiveDifficulty,
);

/// إعدادات المحتوى المرتبطة بالصعوبة الحالية.
///
/// كل قسم يقرأ هذا المزوّد، فتبديل الصعوبة يحدّث محتوى الأقسام فورًا
/// دون أي منطق إضافي داخل الشاشات.
final Provider<DifficultyConfig> difficultyConfigProvider =
    Provider<DifficultyConfig>(
  (ref) => DifficultyConfig.forLevel(ref.watch(difficultyLevelProvider)),
);

/// إدارة ملف الطفل: الإنشاء، تعديل الاسم/العمر، تبديل الصعوبة، الحذف.
///
/// كل تعديل يُحفظ محليًا فورًا، فتستعيد الواجهة آخر حالة عند إعادة التشغيل.
class ChildProfileNotifier extends Notifier<ChildProfile> {
  ChildProfileRepository get _repository =>
      ref.read(childProfileRepositoryProvider);

  @override
  ChildProfile build() {
    return _repository.load() ?? const ChildProfile.empty();
  }

  /// إنشاء الملف من نافذة الترحيب.
  Future<void> createProfile({
    required String name,
    required int age,
  }) async {
    final ChildProfile profile = ChildProfile(
      name: name.trim(),
      age: age.clamp(AppConstants.minChildAge, AppConstants.maxChildAge),
    );
    state = profile;
    await _repository.save(profile);
  }

  /// تعديل اسم الطفل.
  Future<void> updateName(String name) async {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return;
    state = state.copyWith(name: trimmed);
    await _repository.save(state);
  }

  /// تعديل العمر.
  ///
  /// تغيير العمر يلغي التثبيت اليدوي للصعوبة حتى يعود المستوى ليتبع العمر
  /// الجديد — وهو السلوك المتوقع عند تصحيح عمر الطفل.
  Future<void> updateAge(int age) async {
    state = state.copyWith(
      age: age.clamp(AppConstants.minChildAge, AppConstants.maxChildAge),
      clearDifficultyOverride: true,
    );
    await _repository.save(state);
  }

  /// تبديل الصعوبة يدويًا من الشاشة الرئيسية أو الإعدادات.
  Future<void> setDifficulty(DifficultyLevel level) async {
    state = state.copyWith(difficultyOverride: level);
    await _repository.save(state);
  }

  /// إرجاع الصعوبة لتتبع العمر.
  Future<void> resetDifficultyToAge() async {
    state = state.copyWith(clearDifficultyOverride: true);
    await _repository.save(state);
  }

  /// حذف الملف (من داخل بوابة الوالدين فقط).
  Future<void> deleteProfile() async {
    state = const ChildProfile.empty();
    await _repository.clear();
  }
}
