import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/ports/storage_port.dart';
import '../../../../core/services/service_providers.dart';
import '../../../games/presentation/providers/games_progress_provider.dart';
import '../../domain/sticker.dart';

/// الستيكرات اللي الطفل شافها في الألبوم — عشان نعرف نعلّم على «جديد».
final NotifierProvider<StickersSeenNotifier, Set<String>> stickersSeenProvider =
    NotifierProvider<StickersSeenNotifier, Set<String>>(
  StickersSeenNotifier.new,
);

class StickersSeenNotifier extends Notifier<Set<String>> {
  static const String _key = 'stickers_seen_v1';

  @override
  Set<String> build() {
    final StoragePort storage = ref.watch(storagePortProvider);
    final Map<String, dynamic>? raw = storage.readMap(_key);
    if (raw == null) return <String>{};
    return <String>{
      for (final MapEntry<String, dynamic> entry in raw.entries)
        if (entry.value == true) entry.key,
    };
  }

  /// تعليم كل المفتوح حاليًا إنه اتشاف.
  Future<void> markAllSeen() async {
    final GamesProgress progress = ref.read(gamesProgressProvider);
    final Set<String> unlocked =
        unlockedStickers(progress).map((Sticker s) => s.id).toSet();
    if (unlocked.isEmpty || state.containsAll(unlocked)) return;
    state = <String>{...state, ...unlocked};
    await ref.read(storagePortProvider).writeMap(_key, <String, dynamic>{
      for (final String id in state) id: true,
    });
  }
}

/// عدد الستيكرات المفتوحة اللي لسه الطفل مشافاهاش.
final Provider<int> newStickersCountProvider = Provider<int>((ref) {
  final GamesProgress progress = ref.watch(gamesProgressProvider);
  final Set<String> seen = ref.watch(stickersSeenProvider);
  return unlockedStickers(progress)
      .where((Sticker s) => !seen.contains(s.id))
      .length;
});
