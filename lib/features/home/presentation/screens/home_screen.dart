import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app/app_module.dart';
import '../../../../core/app/app_modules.dart';
import '../../../../core/app/app_router.dart';
import '../../../../core/domain/difficulty_config.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/widgets/ad_banner_slot.dart';
import '../../../../core/widgets/difficulty_selector_widget.dart';
import '../../../../core/widgets/parental_gate_dialog.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/widgets/welcome_child_dialog.dart';
import '../../../child_profile/domain/models/child_profile.dart';
import '../../../child_profile/presentation/providers/child_profile_provider.dart';
import '../widgets/parent_zone_sheet.dart';
import '../widgets/section_card.dart';

/// الشاشة الرئيسية (قشرة التطبيق).
///
/// تعرض: ترحيبًا باسم الطفل، أداة تبديل الصعوبة، وبطاقات الأقسام. البطاقات
/// **تُبنى من [appModules]**، فالشاشة لا تعرف أي أقسام موجودة ولا تحتوي أي
/// `switch` عليها: إضافة قسم جديد لا تلمس هذا الملف.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _welcomeRequested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowWelcome());
  }

  /// يعرض نافذة الترحيب مرة واحدة عند أول تشغيل (لا ملف محفوظ).
  Future<void> _maybeShowWelcome() async {
    if (_welcomeRequested || !mounted) return;
    final ChildProfile profile = ref.read(childProfileProvider);
    if (profile.isOnboarded) return;
    _welcomeRequested = true;
    final ChildProfileDraft? draft = await WelcomeChildDialog.show(
      context,
      barrierDismissible: false,
    );
    if (draft == null || !mounted) return;
    await ref
        .read(childProfileProvider.notifier)
        .createProfile(name: draft.name, age: draft.age);
  }

  /// فتح منطقة الآباء بعد بوابة حسابية.
  Future<void> _openParentZone() async {
    final bool allowed = await ParentalGateDialog.show(
      context,
      title: 'منطقة الآباء',
      message: 'للدخول إلى إعدادات الحساب والاشتراك، حل المسألة:',
    );
    if (!allowed || !mounted) return;
    await ParentZoneSheet.show(context);
  }

  /// فتح شاشة الاشتراك بعد بوابة حسابية (مطلب سياسة العائلات).
  Future<void> _openSubscription() async {
    final bool allowed = await ParentalGateDialog.show(
      context,
      title: 'الاشتراك',
      message: 'الاشتراك يتم بمعرفة أحد الوالدين. حل المسألة للمتابعة:',
    );
    if (!allowed || !mounted) return;
    await Navigator.of(context).pushNamed(AppRouter.subscriptionRoute);
  }

  void _openModule(AppModule module) {
    Navigator.of(context).pushNamed(module.section.route);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ChildProfile profile = ref.watch(childProfileProvider);
    final DifficultyConfig config = ref.watch(difficultyConfigProvider);
    final bool isSubscribed = ref.watch(isSubscribedProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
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
                  _Header(
                    profile: profile,
                    config: config,
                    onParentZone: _openParentZone,
                  ),
                  const SizedBox(height: 20),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: DifficultySelectorWidget(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: <Widget>[
                      Text('الأقسام', style: theme.textTheme.headlineMedium),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          config.descriptionAr,
                          style:
                              theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SectionGrid(
                    modules: appModules,
                    config: config,
                    onOpen: _openModule,
                  ),
                  const SizedBox(height: 20),
                  if (!isSubscribed) _UpgradeCard(onTap: _openSubscription),
                  const SizedBox(height: 12),
                  const AdBannerSlot(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ترويسة الشاشة: ترحيب + زر منطقة الآباء.
class _Header extends StatelessWidget {
  const _Header({
    required this.profile,
    required this.config,
    required this.onParentZone,
  });

  final ChildProfile profile;
  final DifficultyConfig config;
  final VoidCallback onParentZone;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String greeting = profile.isOnboarded
        ? 'أهلًا ${profile.name} 👋'
        : 'أهلًا بك 👋';

    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(greeting, style: theme.textTheme.displaySmall),
              const SizedBox(height: 4),
              Text(
                'مستوى اليوم: ${config.level.labelAr}',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: onParentZone,
          tooltip: 'منطقة الآباء',
          iconSize: 26,
          padding: const EdgeInsets.all(14),
          icon: const Icon(Icons.settings_rounded),
        ),
      ],
    );
  }
}

/// شبكة بطاقات الأقسام — تتجاوب مع عرض الشاشة وتُبنى من سجل الأقسام.
class _SectionGrid extends StatelessWidget {
  const _SectionGrid({
    required this.modules,
    required this.config,
    required this.onOpen,
  });

  final List<AppModule> modules;
  final DifficultyConfig config;
  final void Function(AppModule) onOpen;

  @override
  Widget build(BuildContext context) {
    final int columns = context.sectionGridColumns;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double spacing = 12;
        final double itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        // الارتفاع محسوب ليتّسع للأيقونة والنصين وشريحة الملخص دون overflow.
        final double targetHeight = switch (columns) {
          1 => 132,
          2 => 208,
          _ => 224,
        };
        return GridView.count(
          crossAxisCount: columns,
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          childAspectRatio: itemWidth / targetHeight,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          children: <Widget>[
            for (final AppModule module in modules)
              SectionCard(
                section: module.section,
                detail: module.homeSummary(config),
                isCompact: columns == 1,
                onTap: () => onOpen(module),
              ),
          ],
        );
      },
    );
  }
}

/// بطاقة دعوة للاشتراك (تظهر لغير المشتركين فقط).
class _UpgradeCard extends StatelessWidget {
  const _UpgradeCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              const Icon(Icons.workspace_premium_rounded, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('نسخة بدون إعلانات',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      'اشتراك شهري أو سنوي يخفي كل الإعلانات فورًا.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
