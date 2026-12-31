import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../services/ports/ad_port.dart';
import '../services/service_providers.dart';

/// مساحة البانر الإعلاني.
///
/// لا تعرف هذه الأداة شيئًا عن AdMob: تسأل [AdPort] فقط. النتيجة:
/// - على ويندوز (أو في الاختبارات) لا تُحجز أي مساحة،
/// - للمشترك تختفي المساحة فورًا عند تغيّر [isSubscribedProvider]،
/// - عند فشل التحميل يبقى العنصر فارغًا بدل مساحة مكسورة.
class AdBannerSlot extends ConsumerWidget {
  const AdBannerSlot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isSubscribed = ref.watch(isSubscribedProvider);
    final AdPort adPort = ref.watch(adPortProvider);

    if (isSubscribed || !adPort.shouldShowAds) {
      return const SizedBox.shrink();
    }
    return adPort.buildBanner();
  }
}
