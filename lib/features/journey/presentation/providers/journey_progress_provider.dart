import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/ports/storage_port.dart';
import '../../../../core/services/service_providers.dart';
import '../../../games/presentation/providers/games_progress_provider.dart';

/// تقدّم «رحلتي»: أي مستويات الطفل خلّصها — محفوظ على الجهاز.
class JourneyProgress {
  const JourneyProgress({required this.completed});

  /// معرّفات المستويات المخلّصة.
  final Set<String> completed;

  static const JourneyProgress empty =
      JourneyProgress(completed: <String>{});

  bool isDone(String levelId) => completed.contains(levelId);
}

final NotifierProvider<JourneyProgressNotifier, JourneyProgress>
    journeyProgressProvider =
    NotifierProvider<JourneyProgressNotifier, JourneyProgress>(
  JourneyProgressNotifier.new,
);

class JourneyProgressNotifier extends Notifier<JourneyProgress> {
  static const String _key = 'journey_progress_v1';

  @override
  JourneyProgress build() {
    final StoragePort storage = ref.watch(storagePortProvider);
    final Map<String, dynamic>? raw = storage.readMap(_key);
    if (raw == null) return JourneyProgress.empty;
    return JourneyProgress(
      completed: <String>{
        for (final MapEntry<String, dynamic> entry in raw.entries)
          if (entry.value == true) entry.key,
      },
    );
  }

  /// تعليم مستوى إنه خلص. بيرجّع `true` لو ده أول مرة (عشان النجمة تتحسب
  /// مرة واحدة بس).
  Future<bool> complete(String levelId) async {
    if (state.completed.contains(levelId)) return false;
    final Set<String> next = <String>{...state.completed, levelId};
    state = JourneyProgress(completed: next);
    await ref.read(storagePortProvider).writeMap(_key, <String, dynamic>{
      for (final String id in next) id: true,
    });
    await ref.read(gamesProgressProvider.notifier).addStar();
    return true;
  }
}

/// عدد المستويات المخلّصة.
final Provider<int> journeyDoneCountProvider = Provider<int>((ref) {
  return ref.watch(journeyProgressProvider).completed.length;
});
