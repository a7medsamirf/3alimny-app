import 'package:flutter_test/flutter_test.dart';
import 'package:kids_edu_app/core/domain/difficulty_config.dart';
import 'package:kids_edu_app/core/domain/difficulty_level.dart';
import 'package:kids_edu_app/features/child_profile/domain/models/child_profile.dart';

void main() {
  group('ربط العمر بمستوى الصعوبة', () {
    test('3–5 سهل، 6–8 متوسط، 9+ صعب', () {
      expect(DifficultyLevel.forAge(3), DifficultyLevel.easy);
      expect(DifficultyLevel.forAge(5), DifficultyLevel.easy);
      expect(DifficultyLevel.forAge(6), DifficultyLevel.medium);
      expect(DifficultyLevel.forAge(8), DifficultyLevel.medium);
      expect(DifficultyLevel.forAge(9), DifficultyLevel.hard);
      expect(DifficultyLevel.forAge(12), DifficultyLevel.hard);
    });

    test('الأعمار خارج النطاق تُقيَّد بأقرب طرف', () {
      expect(DifficultyLevel.forAge(1), DifficultyLevel.easy);
      expect(DifficultyLevel.forAge(30), DifficultyLevel.hard);
    });
  });

  group('إعدادات المحتوى', () {
    test('القيم الرقمية لكل مستوى', () {
      final DifficultyConfig easy =
          DifficultyConfig.forLevel(DifficultyLevel.easy);
      final DifficultyConfig medium =
          DifficultyConfig.forLevel(DifficultyLevel.medium);
      final DifficultyConfig hard =
          DifficultyConfig.forLevel(DifficultyLevel.hard);

      expect(easy.numbersMax, 10);
      expect(easy.memoryCardCount, 4);
      expect(easy.sorobanColumns, 1);

      expect(medium.memoryCardCount, 8);
      expect(medium.sorobanColumns, 2);
      expect(medium.allowSubtraction, isTrue);

      expect(hard.memoryCardCount, 12);
      expect(hard.sorobanColumns, 3);
      expect(hard.mentalMathSeconds, lessThan(medium.mentalMathSeconds));
    });

    test('عدد أزواج الذاكرة نصف عدد البطاقات', () {
      expect(DifficultyConfig.forAge(4).memoryPairs, 2);
      expect(DifficultyConfig.forAge(7).memoryPairs, 4);
      expect(DifficultyConfig.forAge(10).memoryPairs, 6);
    });
  });

  group('ChildProfile', () {
    test('الملف الفارغ ليس مُهيأ', () {
      expect(const ChildProfile.empty().isOnboarded, isFalse);
    });

    test('المستوى يتبع العمر عندما لا يوجد تثبيت يدوي', () {
      const ChildProfile profile = ChildProfile(name: 'يوسف', age: 7);
      expect(profile.effectiveDifficulty, DifficultyLevel.medium);
      expect(profile.hasManualDifficulty, isFalse);
    });

    test('التثبيت اليدوي يتغلب على العمر', () {
      const ChildProfile profile = ChildProfile(
        name: 'يوسف',
        age: 7,
        difficultyOverride: DifficultyLevel.hard,
      );
      expect(profile.effectiveDifficulty, DifficultyLevel.hard);
      expect(profile.hasManualDifficulty, isTrue);
    });

    test('copyWith يحذف التثبيت عند الطلب', () {
      const ChildProfile profile = ChildProfile(
        name: 'يوسف',
        age: 7,
        difficultyOverride: DifficultyLevel.easy,
      );
      final ChildProfile updated =
          profile.copyWith(age: 9, clearDifficultyOverride: true);
      expect(updated.age, 9);
      expect(updated.difficultyOverride, isNull);
      expect(updated.effectiveDifficulty, DifficultyLevel.hard);
    });

    test('التحويل إلى JSON والعودة يحفظ البيانات', () {
      const ChildProfile original = ChildProfile(
        name: 'مريم',
        age: 10,
        difficultyOverride: DifficultyLevel.medium,
      );
      final ChildProfile restored =
          ChildProfile.fromJson(original.toJson());
      expect(restored.name, 'مريم');
      expect(restored.age, 10);
      expect(restored.difficultyOverride, DifficultyLevel.medium);
    });

    test('JSON تالف أو ناقص لا يعطّل التطبيق', () {
      final ChildProfile restored = ChildProfile.fromJson(
        <String, dynamic>{'name': '  سارة  ', 'age': '6'},
      );
      expect(restored.name, 'سارة');
      expect(restored.age, 6);
      expect(restored.difficultyOverride, isNull);
    });
  });
}
