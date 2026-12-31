/// خطة اشتراك كما تعرضها الواجهة، مستقلة عن أي مكتبة متجر.
///
/// الواجهة لا تعرف `ProductDetails` من in_app_purchase ولا أي تفاصيل متجر:
/// [PurchasePort] يحوّل منتجات المتجر إلى هذا النموذج، فيمكن استبدال المتجر
/// بنسخة تجريبية أو بإخفاء الشراء كليًا دون لمس الشاشات.
class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.titleAr,
    required this.priceLabel,
    required this.isYearly,
  });

  /// معرّف المنتج في المتجر (نفس المعرّف المعرّف في Google Play / App Store).
  final String id;

  /// اسم الخطة بالعربية.
  final String titleAr;

  /// السعر كما يعيده المتجر، جاهزًا للعرض (مثال: "EGP 199.00").
  final String priceLabel;

  /// هل الخطة سنوية؟ (للعرض فقط)
  final bool isYearly;
}
