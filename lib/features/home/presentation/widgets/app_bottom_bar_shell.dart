import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../child_profile/presentation/providers/child_profile_provider.dart';
import '../providers/home_tab_provider.dart';
import 'home_bottom_nav.dart';

/// غلاف عام يثبّت شريط التنقل السفلي في كل شاشات التطبيق.
///
/// يُركَّب داخل `MaterialApp.builder` حتى يظهر تلقائيًا فوق كل مسار
/// (`Navigator.push` / `pushNamed`) دون تكراره في كل شاشة.
/// عند فتح لوحة المفاتيح يختفي الشريط مؤقتًا لمنع تداخل الواجهة.
class AppBottomBarShell extends ConsumerWidget {
  const AppBottomBarShell({super.key, required this.child});

  final Widget child;

  void _onTabSelected(WidgetRef ref, int index) {
    // لا نسمح بتخطي نافذة الترحيب في أول تشغيل.
    if (!ref.read(childProfileProvider).isOnboarded) return;
    ref.read(homeTabProvider.notifier).select(index);
    appNavigatorKey.currentState?.popUntil((Route<dynamic> route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int currentIndex = ref.watch(homeTabProvider);
    final bool keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return ColoredBox(
      color: AppColors.cream,
      child: Column(
        children: <Widget>[
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: !keyboardOpen,
              child: child,
            ),
          ),
          if (!keyboardOpen)
            Material(
              color: Colors.transparent,
              child: HomeBottomNav(
                currentIndex: currentIndex,
                onChanged: (int index) => _onTabSelected(ref, index),
              ),
            ),
        ],
      ),
    );
  }
}
