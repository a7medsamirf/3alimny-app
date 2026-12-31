import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../ports/ad_port.dart';

/// تنفيذ [AdPort] عبر google_mobile_ads.
///
/// هذا هو **الملف الوحيد** الذي يستورد `google_mobile_ads`. القواعد المطبقة
/// هنا هي قواعد سياسة العائلات على Google Play:
///
/// 1. **محتوى موجّه للأطفال**: إعدادات الطلب على مستوى التطبيق تُضبط بـ
///    [AgeRestrictedTreatment.child] — وهو المكافئ الحديث لـ
///    `TagForChildDirectedTreatment.yes` الذي أصبح مهجورًا في الإصدار 9 من
///    الحزمة — مع [MaxAdContentRating.g]، فلا يُعرض إلا محتوى مصنّف G ولا
///    تُستخدم بيانات شخصية للاستهداف.
/// 2. **إعلانات غير مخصصة** صراحةً في كل طلب ([AdRequest.nonPersonalizedAds]).
/// 3. **لا إعلانات على ويندوز**: المنصة غير مدعومة، والخدمة ترفض التهيئة
///    والعرض، فلا يظهر أي عنصر إعلاني.
/// 4. **إخفاء فوري عند الاشتراك**: [setSubscribed] يوقف كل الطلبات، و
///    [buildBanner] يعيد عنصرًا فارغًا فيختفي البانر من الشجرة ويُحرَّر.
/// 5. **لا إعلانات بينية أثناء اللعب أو داخل بوابة الوالدين**.
class MobileAdsAdapter implements AdPort {
  bool _initialized = false;
  bool _isSubscribed = false;
  InterstitialAd? _interstitialAd;

  @override
  bool get isSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  bool get shouldShowAds => isSupported && !_isSubscribed;

  /// معرّف البانر حسب المنصة.
  String get bannerAdUnitId =>
      defaultTargetPlatform == TargetPlatform.iOS
          ? AppConstants.iosBannerAdUnitId
          : AppConstants.androidBannerAdUnitId;

  /// معرّف الإعلان البيني حسب المنصة.
  String get interstitialAdUnitId =>
      defaultTargetPlatform == TargetPlatform.iOS
          ? AppConstants.iosInterstitialAdUnitId
          : AppConstants.androidInterstitialAdUnitId;

  /// طلب آمن للأطفال: بلا استهداف شخصي.
  AdRequest get childSafeAdRequest => const AdRequest(nonPersonalizedAds: true);

  @override
  Future<void> initialize({bool isSubscribed = false}) async {
    _isSubscribed = isSubscribed;
    if (!isSupported) {
      debugPrint('AdPort: AdMob غير مدعوم على هذه المنصة — تم تخطي التهيئة.');
      return;
    }
    if (_initialized) return;
    try {
      await MobileAds.instance.initialize();
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          maxAdContentRating: MaxAdContentRating.g,
          ageRestrictedTreatment: AgeRestrictedTreatment.child,
        ),
      );
      _initialized = true;
      debugPrint('AdPort: تمّت التهيئة بإعدادات محتوى موجّه للأطفال.');
    } catch (error, stack) {
      // فشل التهيئة لا يجب أن يمنع تشغيل التطبيق.
      debugPrint('AdPort: فشل تهيئة AdMob: $error\n$stack');
    }
  }

  @override
  void setSubscribed(bool value) {
    if (_isSubscribed == value) return;
    _isSubscribed = value;
    if (value) {
      _interstitialAd?.dispose();
      _interstitialAd = null;
    }
  }

  @override
  Widget buildBanner() {
    if (!shouldShowAds) return const SizedBox.shrink();
    return _MobileBannerAd(
      adUnitId: bannerAdUnitId,
      request: childSafeAdRequest,
    );
  }

  @override
  Future<bool> showInterstitial() async {
    if (!shouldShowAds) return false;
    final InterstitialAd? ad = _interstitialAd ?? await _loadInterstitial();
    if (ad == null) return false;
    _interstitialAd = null;
    await ad.show();
    return true;
  }

  Future<InterstitialAd?> _loadInterstitial() async {
    final Completer<InterstitialAd?> completer = Completer<InterstitialAd?>();
    await InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: childSafeAdRequest,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (InterstitialAd ad) {
              ad.dispose();
              _interstitialAd = null;
            },
            onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError e) {
              ad.dispose();
              _interstitialAd = null;
            },
          );
          if (!completer.isCompleted) completer.complete(ad);
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint('AdPort: فشل تحميل الإعلان البيني: $error');
          if (!completer.isCompleted) completer.complete(null);
        },
      ),
    );
    return completer.future;
  }
}

/// عنصر البانر: يحمّل إعلانًا واحدًا ويعرضه، ويحرّره عند الخروج.
class _MobileBannerAd extends StatefulWidget {
  const _MobileBannerAd({required this.adUnitId, required this.request});

  final String adUnitId;
  final AdRequest request;

  @override
  State<_MobileBannerAd> createState() => _MobileBannerAdState();
}

class _MobileBannerAdState extends State<_MobileBannerAd> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final BannerAd banner = BannerAd(
      size: AdSize.banner,
      adUnitId: widget.adUnitId,
      request: widget.request,
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _bannerAd = ad as BannerAd;
            _isLoaded = true;
          });
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          debugPrint('AdPort: فشل تحميل البانر: $error');
          ad.dispose();
          if (mounted) setState(() => _isLoaded = false);
        },
      ),
    );
    try {
      await banner.load();
    } catch (error) {
      // جهاز بلا خدمات Google Play أو بيئة اختبار: نخفي المساحة بهدوء.
      debugPrint('AdPort: تعذّر طلب البانر: $error');
      banner.dispose();
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final BannerAd? banner = _bannerAd;
    if (!_isLoaded || banner == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Center(
        child: SizedBox(
          width: banner.size.width.toDouble(),
          height: banner.size.height.toDouble(),
          child: AdWidget(ad: banner),
        ),
      ),
    );
  }
}
