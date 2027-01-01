import 'package:material_ui/material_ui.dart';

import 'core/app/app_router.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/home/presentation/widgets/app_bottom_bar_shell.dart';

/// جذر التطبيق.
///
/// اللغة الافتراضية عربية، فيكون اتجاه الواجهة RTL تلقائيًا. قسم الإنجليزية
/// يلفّ محتواه بـ `Directionality.ltr` فقط، وباقي التطبيق يبقى عربيًا.
///
/// لا يعرف هذا الملف أي قسم: كل المسارات تأتي من [AppRouter] الذي يبنيها من
/// سجل الأقسام [appModules] — فإضافة قسم جديد لا تعني تعديل هذا الملف.
class KidsEduApp extends StatelessWidget {
  const KidsEduApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      // التعريب الكامل لنصوص Material (أزرار الرجوع، الحوارات، إلخ).
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (BuildContext context, Widget? child) {
        if (child == null) return const SizedBox.shrink();
        return AppBottomBarShell(child: child);
      },
      home: const HomeScreen(),
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
