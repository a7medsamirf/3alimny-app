import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/ports/storage_port.dart';
import '../../../../core/services/service_providers.dart';
import '../../domain/english_content.dart';

/// الحروف الإنجليزية اللي الطفل سمعها — محفوظة محليًا على الجهاز.
final NotifierProvider<EnglishHeardNotifier, Set<int>> englishHeardProvider =
    NotifierProvider<EnglishHeardNotifier, Set<int>>(EnglishHeardNotifier.new);

class EnglishHeardNotifier extends Notifier<Set<int>> {
  static const String _keyPrefix = 'english_heard_letter_';

  @override
  Set<int> build() {
    final StoragePort storage = ref.watch(storagePortProvider);
    return <int>{
      for (final EnglishLetter letter in englishLetters)
        if (storage.readBool('$_keyPrefix${letter.id}')) letter.id,
    };
  }

  /// تسجيل إن الطفل سمع الحرف.
  Future<void> markHeard(int id) async {
    if (state.contains(id)) return;
    state = <int>{...state, id};
    await ref.read(storagePortProvider).writeBool('$_keyPrefix$id', true);
  }
}
