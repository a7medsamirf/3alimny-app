import '../../../../core/domain/difficulty_level.dart';

/// ملف الطفل: الاسم والعمر ومستوى الصعوبة.
///
/// البيانات محلية بالكامل (shared_preferences) ولا تُرسل لأي سيرفر، وهذا
/// مطلب أساسي في سياسة العائلات على Google Play.
///
/// [difficultyOverride] يسمح للأب/الأم بتثبيت مستوى مختلف عن مستوى العمر؛
/// إذا كان `null` فالمستوى يُحسب من العمر تلقائيًا.
class ChildProfile {
  const ChildProfile({
    required this.name,
    required this.age,
    this.difficultyOverride,
  });

  /// ملف فارغ يعني "أول تشغيل" — تُعرض نافذة الترحيب.
  const ChildProfile.empty()
      : name = '',
        age = 6,
        difficultyOverride = null;

  /// اسم الطفل كما كتبه ولي الأمر.
  final String name;

  /// عمر الطفل من 3 إلى 12.
  final int age;

  /// مستوى اختاره ولي الأمر يدويًا، أو `null` للاعتماد على العمر.
  final DifficultyLevel? difficultyOverride;

  /// هل تم إنشاء الملف فعليًا؟
  bool get isOnboarded => name.trim().isNotEmpty;

  /// المستوى الفعلي المستخدم في كل الأقسام.
  DifficultyLevel get effectiveDifficulty =>
      difficultyOverride ?? DifficultyLevel.forAge(age);

  /// هل المستوى مثبّت يدويًا؟
  bool get hasManualDifficulty => difficultyOverride != null;

  /// نسخة معدّلة من الملف.
  ChildProfile copyWith({
    String? name,
    int? age,
    DifficultyLevel? difficultyOverride,
    bool clearDifficultyOverride = false,
  }) {
    return ChildProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      difficultyOverride: clearDifficultyOverride
          ? null
          : (difficultyOverride ?? this.difficultyOverride),
    );
  }

  /// تحويل إلى خريطة لتُحفظ في shared_preferences.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'age': age,
        'difficulty_override': difficultyOverride?.name,
      };

  /// بناء الملف من بيانات محفوظة، مع قيم آمنة عند التلف أو النقص.
  factory ChildProfile.fromJson(Map<String, dynamic> json) {
    final Object? rawAge = json['age'];
    final int age = rawAge is int ? rawAge : int.tryParse('$rawAge') ?? 6;
    final Object? rawDifficulty = json['difficulty_override'];
    return ChildProfile(
      name: (json['name'] as String? ?? '').trim(),
      age: age.clamp(3, 12),
      difficultyOverride:
          rawDifficulty is String && rawDifficulty.isNotEmpty
              ? DifficultyLevel.fromName(rawDifficulty)
              : null,
    );
  }

  @override
  String toString() =>
      'ChildProfile(name: $name, age: $age, difficulty: ${effectiveDifficulty.name})';
}
