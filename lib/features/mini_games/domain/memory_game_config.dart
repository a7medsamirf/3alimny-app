import '../../../core/domain/difficulty_config.dart';
import '../../../core/domain/difficulty_level.dart';

/// إعدادات لعبة مطابقة البطاقات حسب الصعوبة.
///
/// الصعوبة تغيّر شيئين: عدد البطاقات، وسرعة قلب البطاقات الخاطئة.
class MemoryGameConfig {
  const MemoryGameConfig({
    required this.pairs,
    required this.flipBackDelay,
  });

  /// عدد الأزواج (كل زوج = بطاقتان).
  final int pairs;

  /// المدة قبل قلب البطاقتين الخاطئتين مرة أخرى — أقل = أصعب.
  final Duration flipBackDelay;

  /// عدد البطاقات الكلي.
  int get cardCount => pairs * 2;

  /// يشتق الإعدادات من إعدادات الصعوبة العامة.
  factory MemoryGameConfig.fromDifficulty(DifficultyConfig config) {
    return MemoryGameConfig(
      pairs: config.memoryPairs,
      flipBackDelay: switch (config.level) {
        DifficultyLevel.easy => const Duration(milliseconds: 1300),
        DifficultyLevel.medium => const Duration(milliseconds: 950),
        DifficultyLevel.hard => const Duration(milliseconds: 650),
      },
    );
  }
}
