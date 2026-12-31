import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../constants/app_constants.dart';
import '../../domain/subscription_plan.dart';
import '../ports/purchase_port.dart';
import '../ports/storage_port.dart';

/// تنفيذ [PurchasePort] عبر in_app_purchase.
///
/// هذا هو **الملف الوحيد** الذي يستورد `in_app_purchase`. الشاشات تتعامل مع
/// [SubscriptionPlan] فقط.
///
/// في المرحلة الأولى الخدمة **جاهزة لكن غير مفعّلة في المتاجر**: تحتاج منتجات
/// معرّفة في Google Play Console و App Store Connect (المعرّفات في
/// [AppConstants]). كل نداءات المتجر محمية بـ try/catch لأن ويندوز لا يدعم
/// الشراء داخل التطبيق، وقد لا يكون المتجر متاحًا أصلًا.
class InAppPurchaseAdapter implements PurchasePort {
  InAppPurchaseAdapter({
    required this.storage,
    required this.onEntitlementChanged,
  });

  /// يُستخدم لحفظ حالة الاشتراك محليًا (مصدر الحقيقة للواجهة).
  final StoragePort storage;

  /// يُنادى عند تأكيد أو استعادة اشتراك.
  final void Function(bool value) onEntitlementChanged;

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  bool _available = false;

  /// معرّفات منتجات الاشتراك.
  static const Set<String> productIds = <String>{
    AppConstants.subscriptionMonthlyId,
    AppConstants.subscriptionYearlyId,
  };

  @override
  bool get isAvailable => _available;

  @override
  Future<void> initialize() async {
    try {
      _available = await _iap.isAvailable();
      if (!_available) {
        debugPrint('PurchasePort: المتجر غير متاح على هذه المنصة.');
        return;
      }
      _subscription ??= _iap.purchaseStream.listen(
        _handlePurchaseUpdates,
        onError: (Object error) =>
            debugPrint('PurchasePort: خطأ في مجرى الشراء: $error'),
      );
      await restorePurchases();
    } catch (error, stack) {
      _available = false;
      debugPrint('PurchasePort: فشل التهيئة: $error\n$stack');
    }
  }

  @override
  Future<List<SubscriptionPlan>> loadPlans() async {
    if (!_available) return const <SubscriptionPlan>[];
    try {
      final ProductDetailsResponse response =
          await _iap.queryProductDetails(productIds);
      if (response.error != null) {
        debugPrint('PurchasePort: ${response.error?.message}');
      }
      return response.productDetails.map(_toPlan).toList(growable: false);
    } catch (error) {
      debugPrint('PurchasePort: فشل تحميل المنتجات: $error');
      return const <SubscriptionPlan>[];
    }
  }

  @override
  Future<bool> buy(SubscriptionPlan plan) async {
    if (!_available) return false;
    try {
      final ProductDetailsResponse response =
          await _iap.queryProductDetails(<String>{plan.id});
      if (response.productDetails.isEmpty) {
        debugPrint('PurchasePort: المنتج ${plan.id} غير معرّف في المتجر.');
        return false;
      }
      return await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(
          productDetails: response.productDetails.first,
        ),
      );
    } catch (error) {
      debugPrint('PurchasePort: فشل بدء الشراء: $error');
      return false;
    }
  }

  @override
  Future<void> restorePurchases() async {
    if (!_available) return;
    try {
      await _iap.restorePurchases();
    } catch (error) {
      debugPrint('PurchasePort: فشل استعادة المشتريات: $error');
    }
  }

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  /// تحويل منتج المتجر إلى نموذج الواجهة.
  SubscriptionPlan _toPlan(ProductDetails product) {
    final bool yearly = product.id == AppConstants.subscriptionYearlyId;
    return SubscriptionPlan(
      id: product.id,
      titleAr: yearly ? 'سنوي' : 'شهري',
      priceLabel: product.price,
      isYearly: yearly,
    );
  }

  /// معالجة تحديثات الشراء القادمة من المتجر.
  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final PurchaseDetails purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          onEntitlementChanged(true);
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
        case PurchaseStatus.error:
          debugPrint('PurchasePort: خطأ شراء: ${purchase.error}');
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
        case PurchaseStatus.canceled:
        case PurchaseStatus.pending:
          break;
      }
    }
  }
}
