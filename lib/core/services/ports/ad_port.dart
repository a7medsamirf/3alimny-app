import 'package:material_ui/material_ui.dart';

/// واجهة الإعلانات.
///
/// أي ميزة تحتاج مساحة إعلانية تستخدم `AdBannerSlot` الذي يقرأ هذا العقد، أو
/// تنادي [showInterstitial] في نقاط الانتقال الآمنة. لا تستورد أي ميزة
/// `google_mobile_ads` مباشرة؛ التنفيذ الحقيقي محصور في
/// `services/ads/mobile_ads_adapter.dart`، والتنفيذ المعطّل في
/// `services/ads/no_ads_adapter.dart` (ويندوز، والاختبارات).
abstract interface class AdPort {
  /// هل المنصة تدعم الإعلانات؟
  bool get isSupported;

  /// هل يجب عرض إعلانات الآن؟ (لا على منصة غير مدعومة، ولا لمشترك)
  bool get shouldShowAds;

  /// تهيئة SDK بإعدادات المحتوى الموجّه للأطفال.
  Future<void> initialize({bool isSubscribed});

  /// تحديث حالة الاشتراك: عند `true` تُخفى الإعلانات فورًا.
  void setSubscribed(bool value);

  /// بناء مساحة البانر. تُرجع `SizedBox.shrink()` عندما لا يجب عرض إعلانات.
  Widget buildBanner();

  /// عرض إعلان بيني إن كان متاحًا. تُرجع `true` إذا عُرض فعلًا.
  Future<bool> showInterstitial();
}
