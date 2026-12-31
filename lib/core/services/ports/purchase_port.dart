import '../../domain/subscription_plan.dart';

/// واجهة الشراء والاشتراك.
///
/// الشاشات ترى [SubscriptionPlan] فقط، لا `ProductDetails` ولا أي تفصيل متجر.
/// التنفيذ الحقيقي في `services/purchases/in_app_purchase_adapter.dart`، ويمكن
/// حقن تنفيذ وهمي في الاختبارات أو تعطيله على منصة بلا متجر.
abstract interface class PurchasePort {
  /// هل المتجر متاح على هذه المنصة/الجهاز؟
  bool get isAvailable;

  /// تهيئة الخدمة والاستماع لنتائج الشراء.
  Future<void> initialize();

  /// تحميل الخطط المتاحة من المتجر.
  Future<List<SubscriptionPlan>> loadPlans();

  /// بدء شراء خطة. تُرجع `false` إذا لم تبدأ العملية.
  Future<bool> buy(SubscriptionPlan plan);

  /// استعادة المشتريات السابقة.
  Future<void> restorePurchases();

  /// تحرير الموارد (إلغاء الاستماع).
  Future<void> dispose();
}
