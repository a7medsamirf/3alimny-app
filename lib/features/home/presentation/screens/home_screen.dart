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
import '../widgets/parent_zone_sheet.dart';
import '../widgets/path_card.dart';

/// الشاشة الرئيسية بريديزاين v2 (نفس لغة تصميم علّمني على الويب):
/// كارت ترحيب، مسارات تعلّم ملوّنة، ودخول سريع للحروف والأرقام والمدود.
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
    await ParentZoneSheet.show(context);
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
    final List<AppModule> modules = appModules;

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
                  _TopBar(onParentZone: _openParentZone),
                  const SizedBox(height: 12),
                  _HeroCard(
                    profile: profile,
                    onStart: () => _openArabicSection('letters'),
                    onQuickGame: () => Navigator.of(context).pushNamed('/games'),
                  ),
                  const SizedBox(height: 12),
                  BrutalCard(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                    child: const DifficultySelectorWidget(),
                  ),
                  const BrutalSectionTitle(
                    title: 'مسارات التعلّم',
                    sub: 'اختار مسارك المفضل',
                  ),
                  if (modules.length >= 2)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: PathCard(
                            section: modules[0].section,
                            tag: modules[0].homeSummary(config),
                            onTap: () => _openModule(modules[0]),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PathCard(
                            section: modules[1].section,
                            tag: modules[1].homeSummary(config),
                            onTap: () => _openModule(modules[1]),
                          ),
                        ),
                      ],
                    ),
                  for (final AppModule module in modules.skip(2)) ...<Widget>[
                    const SizedBox(height: 12),
                    PathCard(
                      section: module.section,
                      tag: module.homeSummary(config),
                      wide: true,
                      onTap: () => _openModule(module),
                    ),
                  ],
                  const BrutalSectionTitle(
                    title: 'دخول سريع',
                    sub: 'دوس وابدأ على طول',
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: <Widget>[
                        _QuickCard(
                          art: 'أ',
                          label: 'الحروف',
                          color: const Color(0xFFFF5A65),
                          onTap: () => _openArabicSection('letters'),
                        ),
                        const SizedBox(width: 10),
                        _QuickCard(
                          art: '١',
                          label: 'الأرقام',
                          color: const Color(0xFF2563EB),
                          onTap: () => _openArabicSection('numbers'),
                        ),
                        const SizedBox(width: 10),
                        _QuickCard(
                          art: 'با',
                          label: 'المدود',
                          color: const Color(0xFF10B981),
                          onTap: () => _openArabicSection('madd'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (!isSubscribed) _UpgradeCard(onTap: _openSubscription),
                  const SizedBox(height: 12),
                  const AdBannerSlot(),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// الترويسة: اسم التطبيق + كتم الصوت + منطقة الآباء.
class _TopBar extends ConsumerWidget {
  const _TopBar({required this.onParentZone});

  final VoidCallback onParentZone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ClipAudioService audio = ref.watch(clipAudioProvider);
    return Row(
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.sun,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.ink, width: 2.5),
            boxShadow: AppShadows.hardSm,
          ),
          child: const Text(
            'ع',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          'علّمني',
          style: TextStyle(
            fontSize: 20,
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
              shadows: AppShadows.hardSm,
              padding: const EdgeInsets.all(8),
              child: Text(muted ? '🔇' : '🔊', style: const TextStyle(fontSize: 14)),
            );
          },
        ),
        const SizedBox(width: 8),
        BrutalButton(
          onPressed: onParentZone,
          radius: 999,
          shadows: AppShadows.hardSm,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.lock_rounded, size: 14, color: AppColors.ink),
              SizedBox(width: 4),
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

/// كارت الترحيب: بادج + عنوان + زرّين.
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
    return BrutalCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Pill(text: '🎓 رياض الأطفال', background: AppColors.sun, fontSize: 11),
          const SizedBox(height: 10),
          Text(
            profile.isOnboarded ? 'أهلًا ${profile.name} 👋' : 'أهلًا بيك 👋',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'تعلّم باللعب واكتشف كل يوم',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '٢٨ حرف و٢١ رقم بصوت مصري حقيقي — من غير نت.',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0x9914224A),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: BrutalButton(
                  onPressed: onStart,
                  color: AppColors.sun,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text('✨', style: TextStyle(fontSize: 14)),
                      SizedBox(width: 5),
                      Text(
                        'يلا نبدأ',
                        style: TextStyle(
                          fontSize: 14,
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
                  color: AppColors.cream,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text('🎲', style: TextStyle(fontSize: 14)),
                      SizedBox(width: 5),
                      Text(
                        'لعبة سريعة',
                        style: TextStyle(
                          fontSize: 14,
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

/// كارت صغير في شريط الدخول السريع.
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
    return SizedBox(
      width: 92,
      child: BrutalButton(
        onPressed: onTap,
        color: color,
        radius: 18,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.ink, width: 2.5),
              ),
              child: Text(
                art,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ],
        ),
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
          const Text('⭐', style: TextStyle(fontSize: 24)),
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
