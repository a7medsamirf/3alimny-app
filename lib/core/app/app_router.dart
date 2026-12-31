import 'package:material_ui/material_ui.dart';

import '../../features/subscription/presentation/screens/subscription_screen.dart';
import 'app_module.dart';
import 'app_modules.dart';

/// الراوتر المركزي.
///
/// كل مسارات الأقسام تُبنى من [appModules] تلقائيًا: إضافة قسم جديد لا تعني
/// تعديل هذا الملف. أما الشاشات المساعدة (غير الأقسام) فتُعلَن في
/// [_utilityRoutes] في مكان واحد.
class AppRouter {
  AppRouter._();

  /// الشاشة الرئيسية.
  static const String homeRoute = '/';

  /// شاشة الاشتراك (تُفتح بعد بوابة الوالدين فقط).
  static const String subscriptionRoute = '/subscription';

  /// شاشات مساعدة ليست أقسامًا تعليمية.
  static final Map<String, WidgetBuilder> _utilityRoutes = <String, WidgetBuilder>{
    subscriptionRoute: (_) => const SubscriptionScreen(),
  };

  /// يبني المسار المطلوب، أو `null` إذا كان غير معروف.
  static Route<void>? onGenerateRoute(RouteSettings settings) {
    final String? name = settings.name;
    if (name == null) return null;

    final WidgetBuilder? utility = _utilityRoutes[name];
    if (utility != null) {
      return MaterialPageRoute<void>(builder: utility, settings: settings);
    }

    final AppModule? module = appModulesByKey[_keyOf(name)];
    if (module == null) return null;

    return MaterialPageRoute<void>(
      builder: module.buildScreen,
      settings: settings,
    );
  }

  /// اسم المسار لقسم بمفتاح معروف (مثال: `arabic` ← `/arabic`).
  static String routeFor(String sectionKey) => '/$sectionKey';

  static String _keyOf(String route) =>
      route.startsWith('/') ? route.substring(1) : route;
}
