import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/ports/storage_port.dart';
import '../../../../core/services/service_providers.dart';
import '../../domain/arabic_content.dart';

/// الحروف اللي الطفل سمعها — محفوظة محليًا على الجهاز.
///
/// مفتاح لكل حرف (bool) بدل ملف JSON واحد: القراءة متزامنة، وملف تالف في
/// المستقبل ما يضيّعش التقدّم كله.
final NotifierProvider<ArabicHeardNotifier, Set<int>> arabicHeardProvider =
    NotifierProvider<ArabicHeardNotifier, Set<int>>(ArabicHeardNotifier.new);

class ArabicHeardNotifier extends Notifier<Set<int>> {
  static const String _keyPrefix = 'arabic_heard_letter_';

  @override
  Set<int> build() {
    final StoragePort storage = ref.watch(storagePortProvider);
    return <int>{
      for (final ArabicLetter letter in arabicLetters)
        if (storage.readBool('$_keyPrefix${letter.id}')) letter.id,
    };
  }

  /// تسجيل إن الطفل سمع الحرف (مرة واحدة تكفي).
  Future<void> markHeard(int id) async {
    if (state.contains(id)) return;
    state = <int>{...state, id};
    await ref.read(storagePortProvider).writeBool('$_keyPrefix$id', true);
  }
}
