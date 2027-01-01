import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../arabic_learning/domain/arabic_content.dart';
import '../../../arabic_learning/presentation/providers/arabic_progress_provider.dart';
import '../../../child_profile/domain/models/child_profile.dart';
import '../../../child_profile/presentation/providers/child_profile_provider.dart';
import 'home_illustrations.dart';
import '../../../games/presentation/providers/games_progress_provider.dart';
import '../../../rewards/domain/sticker.dart';
import '../../../rewards/presentation/providers/stickers_seen_provider.dart';

/// شاشة "جوائزي" (بيانات حقيقية من تقدّم الطفل المحفوظ محليًا).
class RewardsTabView extends ConsumerWidget {
  const RewardsTabView({super.key, required this.onStartLetters});

  final VoidCallback onStartLetters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ChildProfile profile = ref.watch(childProfileProvider);
    final int heardCount = ref.watch(arabicHeardProvider).length;
    final GamesProgress games = ref.watch(gamesProgressProvider);
    final int openedStickers = unlockedStickers(games).length;
    final int newStickers = ref.watch(newStickersCountProvider);
    final int totalLetters = arabicLetters.length;
    final double progress =
        totalLetters == 0 ? 0 : (heardCount / totalLetters).clamp(0, 1);

    final List<_BadgeData> badges = <_BadgeData>[
      _BadgeData(
        title: 'أول خطوة',
        subtitle: 'سمعت أول حرف',
        unlocked: heardCount >= 1,
        color: AppColors.sun,
        icon: Icons.star_rounded,
      ),
      _BadgeData(
        title: 'قارئ شاطر',
        subtitle: 'سمعت ٥ حروف',
        unlocked: heardCount >= 5,
        color: const Color(0xFF10B981),
        icon: Icons.menu_book_rounded,
      ),
      _BadgeData(
        title: 'نجم الأسبوع',
        subtitle: 'سمعت ١٤ حرفًا',
        unlocked: heardCount >= 14,
        color: AppColors.aqua,
        icon: Icons.auto_awesome_rounded,
      ),
      _BadgeData(
        title: 'بطل الحروف',
        subtitle: 'سمعت كل الحروف',
        unlocked: heardCount >= totalLetters,
        color: AppColors.bubble,
        icon: Icons.emoji_events_rounded,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BrutalCard(
          radius: 24,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              const StarMascot(size: 74),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      profile.isOnboarded
                          ? 'جوائز ${profile.name}'
                          : 'جوائزي',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'سمعت ${arabicNumber(heardCount)} من ${arabicNumber(totalLetters)} حرف',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xB314224A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.ink, width: 2),
                        ),
                        child: FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: progress == 0 ? 0.04 : progress,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.sun,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const BrutalSectionTitle(
          title: 'أوسمة التعلّم',
          sub: 'كل ما تتعلّم أكتر تفتح أوسمة جديدة',
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.25,
          ),
          itemCount: badges.length,
          itemBuilder: (BuildContext context, int i) {
            final _BadgeData badge = badges[i];
            return BrutalCard(
              color: badge.unlocked ? badge.color : const Color(0xFFEBE7DC),
              radius: 20,
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.ink, width: 2.2),
                    ),
                    child: Icon(
                      badge.unlocked ? badge.icon : Icons.lock_outline_rounded,
                      size: 22,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    badge.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: badge.unlocked ? Colors.white : AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    badge.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: badge.unlocked
                          ? Colors.white.withValues(alpha: 0.92)
                          : const Color(0x9914224A),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const BrutalSectionTitle(
          title: 'ستيكرات الألعاب',
          sub: 'بتفتح لما تلعب وتكسب نجوم',
        ),
        BrutalButton(
          onPressed: () => Navigator.of(context).pushNamed('/stickers'),
          color: AppColors.grape,
          expand: true,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              const Text('🎈', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'ألبوم الستيكرات',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      'فتحت ${arabicNumber(openedStickers)} من ${arabicNumber(stickers.length)} ستيكر',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xCC14224A),
                      ),
                    ),
                  ],
                ),
              ),
              if (newStickers > 0)
                Pill(
                  text: '${arabicNumber(newStickers)} جديد',
                  background: AppColors.bubble,
                  foreground: Colors.white,
                  fontSize: 9,
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        BrutalButton(
          onPressed: onStartLetters,
          color: AppColors.sun,
          expand: true,
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: const Center(
            child: Text(
              'كمّل رحلة الحروف واكسب نجوم أكتر',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// شاشة "لوحة الشرف" المحلية (بدون إنترنت: تعرض إنجازات الطفل وتدرّج المستويات).
class HonorBoardTabView extends ConsumerWidget {
  const HonorBoardTabView({super.key, required this.onStartLetters});

  final VoidCallback onStartLetters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ChildProfile profile = ref.watch(childProfileProvider);
    final int stars = ref.watch(arabicHeardProvider).length;
    final String name = profile.isOnboarded ? profile.name : 'بطل علّمني';

    final String rankTitle = switch (stars) {
      >= 28 => 'بطل العربية الذهبي',
      >= 14 => 'نجم الحروف المضيء',
      >= 5 => 'مستكشف ذكي',
      >= 1 => 'بداية جميلة',
      _ => 'جاهز للانطلاق',
    };

    final List<(int, String, Color)> milestones = <(int, String, Color)>[
      (5, 'مستوى ١: مستكشف الحروف', const Color(0xFF10B981)),
      (14, 'مستوى ٢: قارئ ممتاز', AppColors.aqua),
      (28, 'مستوى ٣: بطل علّمني', AppColors.bubble),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BrutalCard(
          color: AppColors.sun,
          radius: 24,
          padding: const EdgeInsets.all(18),
          child: Column(
            children: <Widget>[
              const HonorNavIcon(active: true, size: 52),
              const SizedBox(height: 8),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Pill(
                text: rankTitle,
                background: AppColors.paper,
                fontSize: 12,
              ),
              const SizedBox(height: 10),
              Text(
                'رصيدك الحالي: ${arabicNumber(stars)} نجمة',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
        const BrutalSectionTitle(
          title: 'طريق الأبطال',
          sub: 'كل إنجازاتك محفوظة على جهازك فقط',
        ),
        for (final (int goal, String label, Color color)
            in milestones) ...<Widget>[
          BrutalCard(
            radius: 20,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: stars >= goal ? color : AppColors.cream,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.ink, width: 2.4),
                  ),
                  child: Icon(
                    stars >= goal
                        ? Icons.emoji_events_rounded
                        : Icons.flag_rounded,
                    color: stars >= goal ? Colors.white : AppColors.ink,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        stars >= goal
                            ? 'أحسنت! تم الإنجاز'
                            : 'محتاج ${arabicNumber(goal - stars)} نجمة كمان',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0x9914224A),
                        ),
                      ),
                    ],
                  ),
                ),
                Pill(
                  text: '${arabicNumber(goal)} ★',
                  background: stars >= goal ? AppColors.sun : AppColors.cream,
                  fontSize: 11,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 6),
        BrutalButton(
          onPressed: onStartLetters,
          color: AppColors.aqua,
          expand: true,
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: const Center(
            child: Text(
              'ابدأ تحدّي جديد دلوقتي',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BadgeData {
  const _BadgeData({
    required this.title,
    required this.subtitle,
    required this.unlocked,
    required this.color,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final bool unlocked;
  final Color color;
  final IconData icon;
}
