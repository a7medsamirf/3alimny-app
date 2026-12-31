import 'package:flutter/foundation.dart';

import '../ports/ad_port.dart';
import 'mobile_ads_adapter.dart';
import 'no_ads_adapter.dart';

/// يختار تنفيذ الإعلانات المناسب للمنصة.
///
/// أندرويد وآيفون ← AdMob. أي منصة أخرى (ويندوز مثلًا) ← [NoAdsAdapter]،
/// فلا يُستدعى SDK الإعلانات إطلاقًا ولا تُحجز مساحة في الواجهة.
AdPort createAdPort() {
  if (kIsWeb) return const NoAdsAdapter();
  final bool mobile = defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
  return mobile ? MobileAdsAdapter() : const NoAdsAdapter();
}
