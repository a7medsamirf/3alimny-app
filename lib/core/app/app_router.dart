import 'package:material_ui/material_ui.dart';

import '../../features/audio_library/presentation/screens/audio_library_screen.dart';
import '../../features/journey/presentation/screens/journey_screen.dart';
import '../../features/parents/presentation/screens/certificate_screen.dart';
import '../../features/parents/presentation/screens/parents_screen.dart';
import '../../features/rewards/presentation/screens/sticker_album_screen.dart';
import '../../features/subscription/presentation/screens/subscription_screen.dart';
import 'app_module.dart';
import 'app_modules.dart';

/// مفتاح التنقل العام لاستخدام شريط التنقل السفلي الموحّد من أي شاشة.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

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

  /// ألبوم الستيكرات (يُفتح من تبويب «جوائزي»).
  static const String stickersRoute = '/stickers';

  /// تقرير الأهل (يُفتح بعد بوابة الوالدين).
  static const String parentsRoute = '/parents';

  /// شهادة التقدّم (تُفتح من تقرير الأهل).
  static const String certificateRoute = '/certificate';

  /// مكتبة الصوت (تُفتح من تقرير الأهل).
  static const String audioLibraryRoute = '/audio-library';

  /// «رحلتي» — مسار المستويات (يُفتح من قسم العربي).
  static const String journeyRoute = '/journey';

  /// شاشات مساعدة ليست أقسامًا تعليمية.
  static final Map<String, WidgetBuilder> _utilityRoutes = <String, WidgetBuilder>{
    subscriptionRoute: (_) => const SubscriptionScreen(),
    stickersRoute: (_) => const StickerAlbumScreen(),
    parentsRoute: (_) => const ParentsScreen(),
    certificateRoute: (_) => const CertificateScreen(),
    audioLibraryRoute: (_) => const AudioLibraryScreen(),
    journeyRoute: (_) => const JourneyScreen(),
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
