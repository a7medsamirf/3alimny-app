/// ثوابت التطبيق: مفاتيح التخزين المحلي ومعرّفات الإعلانات.
///
/// ملاحظة مهمة: كل معرّفات AdMob هنا هي **معرّفات اختبار رسمية من Google**
/// (Test Ad Units). التطبيق يعمل بها دون أي إعداد، لكنها تعرض إعلانات تجريبية
/// فقط. قبل النشر يجب استبدالها بمعرّفاتك الحقيقية، مع معرّف التطبيق في
/// AndroidManifest.xml و Info.plist.
class AppConstants {
  AppConstants._();

  /// اسم التطبيق كما يظهر في الواجهة.
  static const String appName = 'تعلّم وألعب';

  /// مفاتيح shared_preferences — كل بيانات الطفل محلية على الجهاز فقط.
  static const String storageKeyChildProfile = 'child_profile_v1';
  static const String storageKeySubscription = 'is_subscribed_v1';
  static const String storageKeyFirstRunDone = 'first_run_done_v1';

  /// معرّفات اختبار AdMob (استبدلها قبل النشر).
  static const String androidBannerAdUnitId =
      'ca-app-pub-3940256099942544/9214589741';
  static const String androidInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String iosBannerAdUnitId =
      'ca-app-pub-3940256099942544/2435281174';
  static const String iosInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/4411468910';

  /// معرّفات منتجات الاشتراك في المتجرين.
  static const String subscriptionMonthlyId = 'kids_edu_premium_monthly';
  static const String subscriptionYearlyId = 'kids_edu_premium_yearly';

  /// أقصى عمر/أدنى عمر مسموح به في ملف الطفل (سياسة العائلات: 3–12).
  static const int minChildAge = 3;
  static const int maxChildAge = 12;
}
