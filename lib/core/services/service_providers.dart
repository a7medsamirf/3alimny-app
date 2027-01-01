import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';
import 'ads/ad_port_factory.dart';
import 'audio/clip_audio_service.dart';
import 'audio/silent_audio_service.dart';
import 'ports/ad_port.dart';
import 'ports/audio_port.dart';
import 'ports/purchase_port.dart';
import 'ports/storage_port.dart';
import 'purchases/in_app_purchase_adapter.dart';

/// نقطة الوصول الوحيدة لخدمات المنصة من داخل الميزات.
///
/// القاعدة المعمارية: **لا تستورد أي ميزة مكتبة خارجية للخدمات مباشرة**.
/// الميزة تطلب `AudioPort` أو `AdPort` أو `PurchasePort` أو `StoragePort` من
/// هنا، ويحقن التطبيق التنفيذ الحقيقي في `main()` أو في الاختبارات.
/// كل مزوّد قابل للاستبدال عبر `ProviderScope.overrides`.

/// التخزين المحلي — يُحقن في `main()` (أو بتنفيذ وهمي في الاختبارات).
final Provider<StoragePort> storagePortProvider = Provider<StoragePort>(
  (ref) => throw UnimplementedError(
    'storagePortProvider must be overridden in main() with LocalStorageService',
  ),
);

/// النطق الصوتي.
final Provider<AudioPort> audioPortProvider = Provider<AudioPort>(
  (ref) => const SilentAudioService(),
);

/// الإعلانات: AdMob على أندرويد/آيفون، وتعطيل كامل على ويندوز.
final Provider<AdPort> adPortProvider = Provider<AdPort>(
  (ref) => createAdPort(),
);

/// الشراء والاشتراك.
final Provider<PurchasePort> purchasePortProvider = Provider<PurchasePort>(
  (ref) {
    final PurchasePort port = InAppPurchaseAdapter(
      storage: ref.watch(storagePortProvider),
      onEntitlementChanged: (bool value) =>
          ref.read(isSubscribedProvider.notifier).applyEntitlement(value),
    );
    ref.onDispose(port.dispose);
    return port;
  },
);

/// حالة الاشتراك: مصدر الحقيقة الوحيد للواجهة.
///
/// تُقرأ من التخزين عند أول بناء، وتُحفظ محليًا عند أي تغيير، وتُبلَّغ طبقة
/// الإعلانات فورًا عبر [AdPort.setSubscribed] فتُخفى الإعلانات بلا إعادة تشغيل.
final NotifierProvider<EntitlementsNotifier, bool> isSubscribedProvider =
    NotifierProvider<EntitlementsNotifier, bool>(EntitlementsNotifier.new);

/// إدارة استحقاق الاشتراك.
class EntitlementsNotifier extends Notifier<bool> {
  @override
  bool build() {
    return ref
        .watch(storagePortProvider)
        .readBool(AppConstants.storageKeySubscription);
  }

  /// تطبيق حالة اشتراك قادمة من المتجر أو من استعادة المشتريات.
  Future<void> applyEntitlement(bool value) async {
    if (state == value) return;
    state = value;
    ref.read(adPortProvider).setSubscribed(value);
    await ref
        .read(storagePortProvider)
        .writeBool(AppConstants.storageKeySubscription, value);
  }
}

/// تشغيل الأصوات المسجّلة (مسار العربي). نسخة واحدة في التطبيق كله حتى يكون
/// الصوت واحدًا في المرة، ونفس حالة الكتم في كل الشاشات.
final Provider<ClipAudioService> clipAudioProvider =
    Provider<ClipAudioService>((ref) {
  final ClipAudioService service = ClipAudioService();
  ref.onDispose(service.dispose);
  return service;
});
