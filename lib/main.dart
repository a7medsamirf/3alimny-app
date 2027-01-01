import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'core/services/service_providers.dart';
import 'core/services/storage/local_storage_service.dart';

/// نقطة تشغيل التطبيق.
///فقى
/// الترتيب:
/// 1. تهيئة روابط المنصة.
/// 2. إنشاء التخزين المحلي وحقنه في الحاوية — كل قراءات ملف الطفل بعده
///    متزامنة، فلا شاشات تحميل.
/// 3. تهيئة الإعلانات عبر [AdPort] (لا عبر مكتبة الإعلانات مباشرة)، مع تمرير
///    حالة الاشتراك المحفوظة حتى لا يظهر أي إعلان لمشترك من أول لحظة.
/// 4. تسليم الحاوية للواجهة.
///
/// لاحظ أن `main` لا يستورد أي مكتبة خارجية للخدمات: كل شيء يمر من `core/`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final LocalStorageService storage = await LocalStorageService.create();

  final ProviderContainer container = ProviderContainer(
    overrides: [
      storagePortProvider.overrideWithValue(storage),
    ],
  );

  final bool isSubscribed =
      storage.readBool(AppConstants.storageKeySubscription);
  await container.read(adPortProvider).initialize(isSubscribed: isSubscribed);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const KidsEduApp(),
    ),
  );
}
