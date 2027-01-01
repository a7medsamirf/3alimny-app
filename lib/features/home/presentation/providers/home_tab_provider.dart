import 'package:flutter_riverpod/flutter_riverpod.dart';

/// التبويب النشط في شريط التنقل السفلي الموحّد لكل الشاشات:
/// 0 = الرئيسية، 1 = المرح، 2 = جوائزي، 3 = لوحة الشرف.
final NotifierProvider<HomeTabNotifier, int> homeTabProvider =
    NotifierProvider<HomeTabNotifier, int>(HomeTabNotifier.new);

class HomeTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) {
    if (index < 0 || index > 3 || state == index) return;
    state = index;
  }
}
