import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/domain/subscription_plan.dart';
import '../../../../core/services/ports/purchase_port.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/widgets/responsive.dart';

/// شاشة الاشتراك.
///
/// تُفتح **بعد** بوابة الوالدين دائمًا (من الشاشة الرئيسية أو من لوحة الآباء)،
/// لأنها منطقة تجارية — وهذا مطلب سياسة العائلات.
///
/// الشاشة لا تعرف أي مكتبة متجر: تتعامل مع [PurchasePort] و[SubscriptionPlan]
/// فقط. في المرحلة الأولى تعمل الشاشة كاملة، لكن المنتجات تحتاج تعريفًا في
/// Google Play Console و App Store Connect قبل أن تُرجع أسعارًا حقيقية.
class SubscriptionScreen extends ConsumerStatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  ConsumerState<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends ConsumerState<SubscriptionScreen> {
  bool _loading = true;
  List<SubscriptionPlan> _plans = const <SubscriptionPlan>[];

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    final PurchasePort port = ref.read(purchasePortProvider);
    await port.initialize();
    final List<SubscriptionPlan> plans = await port.loadPlans();
    if (!mounted) return;
    setState(() {
      _plans = plans;
      _loading = false;
    });
  }

  Future<void> _buy(SubscriptionPlan plan) async {
    final bool started = await ref.read(purchasePortProvider).buy(plan);
    if (!started && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذّر بدء عملية الشراء. تأكد من إعداد المنتج في المتجر.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _restore() async {
    await ref.read(purchasePortProvider).restorePurchases();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('جارٍ استعادة المشتريات السابقة...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isSubscribed = ref.watch(isSubscribedProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('الاشتراك')),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: context.horizontalPadding,
          vertical: 12,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (isSubscribed)
                  const _SubscribedCard()
                else
                  _IntroCard(theme: theme),
                const SizedBox(height: 20),
                if (_loading)
                  const Center(child: CircularProgressIndicator())
                else if (_plans.isEmpty)
                  const _StoreUnavailableCard()
                else
                  for (final SubscriptionPlan plan in _plans) ...<Widget>[
                    _PlanCard(plan: plan, onBuy: () => _buy(plan)),
                    const SizedBox(height: 12),
                  ],
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _restore,
                  icon: const Icon(Icons.restore_rounded),
                  label: const Text('استعادة المشتريات'),
                ),
                const SizedBox(height: 24),
                Text(
                  'الأسعار تُعرض من المتجر الرسمي، ويُدار الإلغاء من حساب '
                  'Google Play أو App Store. الإعلانات تُخفى تلقائيًا بمجرد '
                  'تأكيد الاشتراك.',
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// مقدمة الشاشة.
class _IntroCard extends StatelessWidget {
  const _IntroCard({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.workspace_premium_rounded, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppConstants.appName,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '• إزالة كل الإعلانات فورًا\n'
              '• دعم استمرار تطوير المحتوى التعليمي\n'
              '• نفس الملف والمحتوى على كل الأجهزة',
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

/// حالة "مشترك بالفعل".
class _SubscribedCard extends StatelessWidget {
  const _SubscribedCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: <Widget>[
            Icon(Icons.verified_rounded, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'اشتراكك مفعّل — لا تظهر إعلانات.',
                style: theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// بطاقة خطة اشتراك.
class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.onBuy});

  final SubscriptionPlan plan;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(plan.titleAr, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(plan.priceLabel, style: theme.textTheme.headlineMedium),
              ],
            ),
            const Spacer(),
            FilledButton(
              onPressed: onBuy,
              style: FilledButton.styleFrom(minimumSize: const Size(120, 48)),
              child: const Text('اشترك'),
            ),
          ],
        ),
      ),
    );
  }
}

/// عندما لا يعيد المتجر أي خطط (غالبًا: المنتجات غير معرّفة بعد).
class _StoreUnavailableCard extends StatelessWidget {
  const _StoreUnavailableCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.info_outline_rounded, color: theme.colorScheme.error),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('المتجر غير متاح حاليًا',
                      style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'لم تُرجع المتجر أي منتجات. هذا متوقع قبل تعريف منتجات الاشتراك '
              'في Google Play Console / App Store Connect، أو على ويندوز حيث '
              'لا يوجد متجر مدعوم.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 10),
            Text(
              'معرّفات المنتجات المطلوبة:\n'
              '${AppConstants.subscriptionMonthlyId}\n'
              '${AppConstants.subscriptionYearlyId}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFamily: 'monospace',
                fontSize: 12.5,
              ),
            ),
            if (kDebugMode) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                'وضع التطوير: استخدم حسابات اختبار المتجر (License Testers).',
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
