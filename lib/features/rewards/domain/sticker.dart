/// ستيكرات المكافآت — كل ستيكر ليه شرط واحد واضح ومكتوب للطفل.
///
/// الشروط مبنية على تقدّم اللعب الحقيقي (نجوم، ألعاب اتلعبت، أيام لعب)،
/// والمقفول بيقول للطفل ناقصه إيه بالظبط.
library;

import '../../../core/utils/arabic_digits.dart';
import '../../games/presentation/providers/games_progress_provider.dart';

/// ستيكر واحد في الألبوم.
class Sticker {
  const Sticker({
    required this.id,
    required this.emoji,
    required this.name,
    required this.color,
    required this.isUnlocked,
    required this.hint,
  });

  final String id;
  final String emoji;
  final String name;
  final int color;
  final bool Function(GamesProgress progress) isUnlocked;
  final String Function(GamesProgress progress) hint;
}

String _starsLeft(int n) {
  if (n <= 0) return 'نجمة';
  if (n == 1) return 'نجمة واحدة';
  if (n == 2) return 'نجمتين';
  return '${arabicNumber(n)} نجوم';
}

String _gamesLeft(int n) {
  if (n <= 0) return 'لعبة';
  if (n == 1) return 'لعبة واحدة';
  if (n == 2) return 'لعبتين';
  return '${arabicNumber(n)} ألعاب';
}

String _daysLeft(int n) {
  if (n <= 0) return 'يوم';
  if (n == 1) return 'يوم واحد';
  if (n == 2) return 'يومين';
  return '${arabicNumber(n)} أيام';
}

/// أطول سلسلة أيام متتالية لعب فيها الطفل (بتنتهي النهارده أو إمبارح).
int streakDays(GamesProgress progress) {
  final DateTime today = DateTime.now();
  DateTime cursor = DateTime(today.year, today.month, today.day);
  String key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  if (!progress.days.contains(key(cursor))) {
    cursor = cursor.subtract(const Duration(days: 1));
  }
  int count = 0;
  for (int i = 0; i < 400; i++) {
    if (!progress.days.contains(key(cursor))) break;
    count++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return count;
}

/// كل الستيكرات بترتيب الألبوم.
final List<Sticker> stickers = <Sticker>[
  Sticker(
    id: 'first-step',
    emoji: '🎈',
    name: 'أول خطوة',
    color: 0xFFFFD233,
    isUnlocked: (GamesProgress p) =>
        p.plays.values.fold<int>(0, (int a, int b) => a + b) >= 1,
    hint: (GamesProgress p) => 'العب أول لعبة',
  ),
  Sticker(
    id: 'stars-5',
    emoji: '⭐',
    name: 'بداية النجوم',
    color: 0xFFFFD233,
    isUnlocked: (GamesProgress p) => p.stars >= 5,
    hint: (GamesProgress p) => 'كمان ${_starsLeft(5 - p.stars)}',
  ),
  Sticker(
    id: 'stars-25',
    emoji: '🌟',
    name: 'نجم لامع',
    color: 0xFFFF9E3D,
    isUnlocked: (GamesProgress p) => p.stars >= 25,
    hint: (GamesProgress p) => 'كمان ${_starsLeft(25 - p.stars)}',
  ),
  Sticker(
    id: 'stars-60',
    emoji: '🏅',
    name: 'بطل النجوم',
    color: 0xFFB4A4EE,
    isUnlocked: (GamesProgress p) => p.stars >= 60,
    hint: (GamesProgress p) => 'كمان ${_starsLeft(60 - p.stars)}',
  ),
  Sticker(
    id: 'games-3',
    emoji: '🎲',
    name: 'يلا نلعب',
    color: 0xFF3E6FC4,
    isUnlocked: (GamesProgress p) => p.plays.length >= 3,
    hint: (GamesProgress p) => 'كمان ${_gamesLeft(3 - p.plays.length)}',
  ),
  Sticker(
    id: 'games-all',
    emoji: '🎮',
    name: 'كل الألعاب',
    color: 0xFF17A97C,
    isUnlocked: (GamesProgress p) => p.plays.length >= 9,
    hint: (GamesProgress p) => 'كمان ${_gamesLeft(9 - p.plays.length)}',
  ),
  Sticker(
    id: 'days-3',
    emoji: '🔥',
    name: 'تلات أيام',
    color: 0xFFFF6B6B,
    isUnlocked: (GamesProgress p) => p.days.length >= 3,
    hint: (GamesProgress p) => 'كمان ${_daysLeft(3 - p.days.length)}',
  ),
  Sticker(
    id: 'week-streak',
    emoji: '📅',
    name: 'أسبوع ورا بعض',
    color: 0xFFFFD233,
    isUnlocked: (GamesProgress p) => streakDays(p) >= 7,
    hint: (GamesProgress p) => 'كمان ${_daysLeft(7 - streakDays(p))}',
  ),
];

/// الستيكرات المفتوحة حاليًا.
List<Sticker> unlockedStickers(GamesProgress progress) =>
    stickers.where((Sticker s) => s.isUnlocked(progress)).toList(growable: false);
