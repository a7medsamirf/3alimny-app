import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/ports/storage_port.dart';
import '../../../../core/services/service_providers.dart';

/// تقدّم الألعاب: عدد النجوم وعدد مرات لعب كل لعبة — محفوظ محليًا.
class GamesProgress {
  const GamesProgress({
    required this.stars,
    required this.plays,
    required this.days,
  });

  final int stars;
  final Map<String, int> plays;

  /// أيام اللعب (مفتاح YYYY-MM-DD) — للسلسلة وستيكر الأسبوع.
  final Set<String> days;

  static const GamesProgress empty = GamesProgress(
    stars: 0,
    plays: <String, int>{},
    days: <String>{},
  );
}

/// حالة تقدّم الألعاب.
final NotifierProvider<GamesProgressNotifier, GamesProgress> gamesProgressProvider =
    NotifierProvider<GamesProgressNotifier, GamesProgress>(GamesProgressNotifier.new);

class GamesProgressNotifier extends Notifier<GamesProgress> {
  static const String _key = 'games_progress_v1';

  @override
  GamesProgress build() {
    final StoragePort storage = ref.watch(storagePortProvider);
    final Map<String, dynamic>? raw = storage.readMap(_key);
    if (raw == null) return GamesProgress.empty;
    final Object? playsRaw = raw['plays'];
    final Map<String, int> plays = <String, int>{};
    if (playsRaw is Map) {
      playsRaw.forEach((Object? k, Object? v) {
        if (k is String && v is int) plays[k] = v;
      });
    }
    final Object? daysRaw = raw['days'];
    final Set<String> days = <String>{};
    if (daysRaw is List) {
      for (final Object? day in daysRaw) {
        if (day is String) days.add(day);
      }
    }
    final Object? starsRaw = raw['stars'];
    return GamesProgress(
      stars: starsRaw is int ? starsRaw : 0,
      plays: plays,
      days: days,
    );
  }

  Future<void> _save(GamesProgress next) async {
    state = next;
    await ref.read(storagePortProvider).writeMap(_key, <String, dynamic>{
      'stars': next.stars,
      'plays': next.plays,
      'days': next.days.toList(),
    });
  }

  /// نجمة جديدة (إجابة صح).
  Future<void> addStar() => _save(
        GamesProgress(
          stars: state.stars + 1,
          plays: state.plays,
          days: state.days,
        ),
      );

  /// تسجيل إن اللعبة اتلعبت لآخرها.
  Future<void> recordPlay(String gameKey) {
    final Map<String, int> plays = Map<String, int>.of(state.plays);
    plays[gameKey] = (plays[gameKey] ?? 0) + 1;
    final DateTime now = DateTime.now();
    final String day =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return _save(
      GamesProgress(
        stars: state.stars,
        plays: plays,
        days: <String>{...state.days, day},
      ),
    );
  }
}
