import 'difficulty_level.dart';

/// الإعدادات الرقمية لكل مستوى صعوبة.
///
/// هذا هو "العقد" بين العمر ومحتوى الأقسام: كل قسم يقرأ من هنا بدل أن يكتب
/// أرقامًا ثابتة، فتتغير الأرقام وعدد البطاقات وعدد أعمدة السوروبان فورًا عند
/// تبديل الصعوبة. أي تعديل على صعوبة المحتوى يتم في هذا الملف فقط.
class DifficultyConfig {
  const DifficultyConfig({
    required this.level,
    required this.numbersMax,
    required this.letterCount,
    required this.memoryCardCount,
    required this.sorobanColumns,
    required this.mentalMathSeconds,
    required this.maxOperand,
    required this.allowSubtraction,
    required this.descriptionAr,
  });

  /// المستوى الذي تنتمي إليه هذه الإعدادات.
  final DifficultyLevel level;

  /// أكبر رقم في تمارين الأرقام والعدّ.
  final int numbersMax;

  /// عدد الحروف المعروضة في درس الحروف.
  final int letterCount;

  /// عدد بطاقات لعبة الذاكرة (رقم زوجي دائمًا).
  final int memoryCardCount;

  /// عدد أعمدة السوروبان الظاهرة والقابلة للتفاعل.
  final int sorobanColumns;

  /// زمن الجولة في تحديات الحساب الذهني (بالثواني).
  final int mentalMathSeconds;

  /// أكبر عدد مستخدم في عمليات الجمع/الطرح.
  final int maxOperand;

  /// هل يُسمح بالطرح في التمارين؟
  final bool allowSubtraction;

  /// وصف عربي مختصر يُعرض للطفل في بطاقة القسم.
  final String descriptionAr;

  /// عدد الأزواج في لعبة الذاكرة (بطاقتان لكل زوج).
  int get memoryPairs => memoryCardCount ~/ 2;

  /// إعدادات مستوى محدد.
  factory DifficultyConfig.forLevel(DifficultyLevel level) {
    return switch (level) {
      // أرقام 1–10، حروف أساسية، 4 بطاقات، عمود سوروبان واحد.
      DifficultyLevel.easy => const DifficultyConfig(
          level: DifficultyLevel.easy,
          numbersMax: 10,
          letterCount: 10,
          memoryCardCount: 4,
          sorobanColumns: 1,
          mentalMathSeconds: 15,
          maxOperand: 10,
          allowSubtraction: false,
          descriptionAr: 'أرقام ١–١٠ • ٤ بطاقات • عمود واحد',
        ),
      // كلمات وجمل بسيطة، جمع وطرح، 8 بطاقات، عمودان.
      DifficultyLevel.medium => const DifficultyConfig(
          level: DifficultyLevel.medium,
          numbersMax: 100,
          letterCount: 18,
          memoryCardCount: 8,
          sorobanColumns: 2,
          mentalMathSeconds: 10,
          maxOperand: 20,
          allowSubtraction: true,
          descriptionAr: 'جمع وطرح • ٨ بطاقات • عمودان',
        ),
      // تحديات سريعة، حساب ذهني متقدم، 12 بطاقة، ثلاثة أعمدة.
      DifficultyLevel.hard => const DifficultyConfig(
          level: DifficultyLevel.hard,
          numbersMax: 1000,
          letterCount: 28,
          memoryCardCount: 12,
          sorobanColumns: 3,
          mentalMathSeconds: 6,
          maxOperand: 100,
          allowSubtraction: true,
          descriptionAr: 'تحديات سريعة • ١٢ بطاقة • ٣ أعمدة',
        ),
    };
  }

  /// إعدادات مشتقة من عمر الطفل مباشرة.
  factory DifficultyConfig.forAge(int age) =>
      DifficultyConfig.forLevel(DifficultyLevel.forAge(age));
}
