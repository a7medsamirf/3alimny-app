import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app/app_module.dart';
import '../../../../core/app/app_modules.dart';
import '../../../../core/app/app_router.dart';
import '../../../../core/domain/difficulty_config.dart';
import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ad_banner_slot.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/difficulty_selector_widget.dart';
import '../../../../core/widgets/parental_gate_dialog.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/widgets/welcome_child_dialog.dart';
import '../../../child_profile/domain/models/child_profile.dart';
import '../../../child_profile/presentation/providers/child_profile_provider.dart';
import '../providers/home_tab_provider.dart';
import '../widgets/fun_tab_view.dart';
import '../widgets/home_illustrations.dart';
import '../widgets/path_card.dart';
import '../widgets/rewards_views.dart';

/// الشاشة الرئيسية بريديزاين v2 المحسّن:
/// ترويسة بسيطة، كارت ترحيب مع النجمة المبتسمة، شبكة مسارات تعلّم ٢×٢ برسوم
/// كرتونية، ٣ كروت دخول سريع بعرض متساوٍ، وشريط تنقل سفلي متكامل.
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

  /// نافذة الترحيب مرة واحدة عند أول تشغيل (مفيش ملف محفوظ).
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

  Future<void> _openParentZone() async {
    final bool allowed = await ParentalGateDialog.show(
      context,
      title: 'منطقة الآباء',
      message: 'للدخول إلى إعدادات الحساب والاشتراك، حل المسألة:',
    );
    if (!allowed || !mounted) return;
    await Navigator.of(context).pushNamed(AppRouter.parentsRoute);
  }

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

  void _openArabicSection(String section) {
    Navigator.of(context).pushNamed('/arabic', arguments: section);
  }

  @override
  Widget build(BuildContext context) {
    final ChildProfile profile = ref.watch(childProfileProvider);
    final DifficultyConfig config = ref.watch(difficultyConfigProvider);
    final bool isSubscribed = ref.watch(isSubscribedProvider);
    final int selectedTab = ref.watch(homeTabProvider);
    final List<AppModule> modules = appModules;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            context.horizontalPadding,
            10,
            context.horizontalPadding,
            18,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _TopBar(onParentZone: _openParentZone),
                  const SizedBox(height: 12),
                  if (selectedTab == 0) ...<Widget>[
                    _HeroCard(
                      profile: profile,
                      onStart: () => _openArabicSection('letters'),
                      onQuickGame: () =>
                          Navigator.of(context).pushNamed('/games'),
                    ),
                    const _SectionHeader(
                      title: 'مسارات التعلّم',
                      sub: 'اختار مسارك المفضل',
                      showPartyPopper: true,
                    ),
                    _ModulesGrid(
                      modules: modules,
                      config: config,
                      onOpen: _openModule,
                    ),
                    const _SectionHeader(
                      title: 'دخول سريع',
                      sub: 'دوس وابدأ على طول',
                    ),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _QuickCard(
                            art: 'أ',
                            label: 'الحروف',
                            color: const Color(0xFFFF5A65),
                            onTap: () => _openArabicSection('letters'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickCard(
                            art: '١',
                            label: 'الأرقام',
                            color: const Color(0xFF2563EB),
                            onTap: () => _openArabicSection('numbers'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickCard(
                            art: 'با',
                            label: 'المدود',
                            color: const Color(0xFF10B981),
                            onTap: () => _openArabicSection('madd'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const BrutalCard(
                      color: AppColors.paper,
                      radius: 18,
                      shadows: AppShadows.hardSm,
                      borderWidth: 2.4,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: DifficultySelectorWidget(
                        compact: true,
                        showHelperText: false,
                      ),
                    ),
                    if (!isSubscribed) ...<Widget>[
                      const SizedBox(height: 14),
                      _UpgradeCard(onTap: _openSubscription),
                    ],
                    const SizedBox(height: 10),
                    const AdBannerSlot(),
                  ] else if (selectedTab == 1) ...<Widget>[
                    FunTabView(
                      onOpenGames: () =>
                          Navigator.of(context).pushNamed('/games'),
                    ),
                  ] else if (selectedTab == 2) ...<Widget>[
                    RewardsTabView(
                      onStartLetters: () => _openArabicSection('letters'),
                    ),
                  ] else ...<Widget>[
                    HonorBoardTabView(
                      onStartLetters: () => _openArabicSection('letters'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// عنوان قسم أنيق بجانب أيقونة احتفال اختيارية.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.sub,
    this.showPartyPopper = false,
  });

  final String title;
  final String sub;
  final bool showPartyPopper;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (showPartyPopper) ...<Widget>[
                const PartyPopperBadge(size: 22),
                const SizedBox(width: 6),
              ],
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18.5,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                  height: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Color(0x9914224A),
            ),
          ),
        ],
      ),
    );
  }
}

/// شبكة مسارات التعلّم ٢×٢ بارتفاع موحّد لكل صف.
class _ModulesGrid extends StatelessWidget {
  const _ModulesGrid({
    required this.modules,
    required this.config,
    required this.onOpen,
  });

  final List<AppModule> modules;
  final DifficultyConfig config;
  final ValueChanged<AppModule> onOpen;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < modules.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 11));
      if (i + 1 < modules.length) {
        final AppModule first = modules[i];
        final AppModule second = modules[i + 1];
        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: PathCard(
                    section: first.section,
                    tag: first.homeSummary(config),
                    onTap: () => onOpen(first),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: PathCard(
                    section: second.section,
                    tag: second.homeSummary(config),
                    onTap: () => onOpen(second),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        final AppModule last = modules[i];
        rows.add(
          PathCard(
            section: last.section,
            tag: last.homeSummary(config),
            wide: true,
            onTap: () => onOpen(last),
          ),
        );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

/// الترويسة: شعار التطبيق (علّمني) + زر كتم الصوت الدائري + زر للأهل.
class _TopBar extends ConsumerWidget {
  const _TopBar({required this.onParentZone});

  final VoidCallback onParentZone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ClipAudioService audio = ref.watch(clipAudioProvider);
    return Row(
      children: <Widget>[
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.sun,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.ink, width: 2.6),
            boxShadow: AppShadows.hardSm,
          ),
          child: const Text(
            'ع',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
              height: 1,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'علّمني',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const Spacer(),
        ValueListenableBuilder<bool>(
          valueListenable: audio.muted,
          builder: (BuildContext context, bool muted, _) {
            return BrutalButton(
              onPressed: audio.toggleMuted,
              color: muted ? AppColors.bubble : AppColors.leaf,
              radius: 999,
              borderWidth: 2.5,
              shadows: AppShadows.hardSm,
              padding: const EdgeInsets.all(8),
              child: Icon(
                muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                size: 19,
                color: Colors.white,
              ),
            );
          },
        ),
        const SizedBox(width: 8),
        BrutalButton(
          onPressed: onParentZone,
          radius: 999,
          borderWidth: 2.5,
          shadows: AppShadows.hardSm,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.lock_rounded, size: 15, color: AppColors.ink),
              SizedBox(width: 5),
              Text(
                'للأهل',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// كارت الترحيب: نصوص ودودة + النجمة المبتسمة + زرّين أساسيين.
class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.profile,
    required this.onStart,
    required this.onQuickGame,
  });

  final ChildProfile profile;
  final VoidCallback onStart;
  final VoidCallback onQuickGame;

  @override
  Widget build(BuildContext context) {
    final String greeting = profile.isOnboarded
        ? 'أهلًا يا ${profile.name}!'
        : 'أهلًا يا بطل!';

    return BrutalCard(
      radius: 24,
      borderWidth: 2.8,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              const StarMascot(size: 84),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      greeting,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'تعلّم باللعب واكتشف كل يوم',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '٢٨ حرف و٢١ رقم بصوت مصري حقيقي',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0x9914224A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: BrutalButton(
                  onPressed: onStart,
                  color: AppColors.sun,
                  radius: 16,
                  borderWidth: 2.6,
                  shadows: AppShadows.hardSm,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 17,
                        color: AppColors.ink,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'يلا نبدأ',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BrutalButton(
                  onPressed: onQuickGame,
                  color: AppColors.paper,
                  radius: 16,
                  borderWidth: 2.6,
                  shadows: AppShadows.hardSm,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        Icons.casino_rounded,
                        size: 17,
                        color: AppColors.ink,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'لعبة سريعة',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// كارت كبير متساوي العرض في صف الدخول السريع.
class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.art,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String art;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BrutalButton(
      onPressed: onTap,
      color: color,
      radius: 22,
      borderWidth: 2.8,
      shadows: AppShadows.hard,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            height: 52,
            child: Center(
              child: OutlinedStickerText(
                text: art,
                fontSize: art.length > 1 ? 36 : 42,
                strokeWidth: 4.8,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// بطاقة دعوة للاشتراك (تظهر لغير المشتركين فقط).
class _UpgradeCard extends StatelessWidget {
  const _UpgradeCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BrutalCard(
      color: AppColors.grape,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.sun,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: 2.2),
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              size: 22,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'نسخة بدون إعلانات',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'اشتراك شهري أو سنوي يخفي كل الإعلانات فورًا.',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xCC14224A),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          BrutalButton(
            onPressed: onTap,
            shadows: AppShadows.hardSm,
            borderWidth: 2.4,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: const Text(
              'اعرف أكتر',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
