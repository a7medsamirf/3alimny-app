import 'package:material_ui/material_ui.dart';

import '../ports/ad_port.dart';

/// تنفيذ [AdPort] بلا إعلانات.
///
/// يُستخدم على ويندوز (AdMob غير مدعوم أصلًا) وفي الاختبارات. يعيد
/// `SizedBox.shrink()` فلا تُحجز أي مساحة في الواجهة.
class NoAdsAdapter implements AdPort {
  const NoAdsAdapter();

  @override
  bool get isSupported => false;

  @override
  bool get shouldShowAds => false;

  @override
  Future<void> initialize({bool isSubscribed = false}) async {}

  @override
  void setSubscribed(bool value) {}

  @override
  Widget buildBanner() => const SizedBox.shrink();

  @override
  Future<bool> showInterstitial() async => false;
}
