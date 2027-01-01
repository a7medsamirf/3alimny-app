import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../games/presentation/providers/games_progress_provider.dart';
import '../../../rewards/domain/sticker.dart';
import '../../domain/level.dart';
import '../providers/journey_progress_provider.dart';
import 'level_screen.dart';

/// «رحلتي»: مسار المستويات بالترتيب، من حروف العربي للأرقام.
///
/// الطفل بيمشي مستوى مستوى، وكل مستوى بيعلّم عليه بنجمة لما يخلّصه.
class JourneyScreen extends ConsumerWidget {
  const JourneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final JourneyProgress progress = ref.watch(journeyProgressProvider);
    final GamesProgress games = ref.watch(gamesProgressProvider);
    final int done = progress.completed.length;
    final int openedStickers = unlockedStickers(games).length;
    final double ratio = levels.isEmpty ? 0 : done / levels.length;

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
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'رحلتي',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'مسار من ١٠ مستويات — حروف ومدود وأرقام',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0x9914224A),
                              ),
                            ),
                          ],
                        ),
                      ),
                      BrutalBackButton(
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  BrutalCard(
                    color: AppColors.cream,
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            const Text('🗺️', style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'خلصت ${arabicNumber(done)} من ${arabicNumber(levels.length)} مستويات',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            Pill(
                              text: 'نجوم ${arabicNumber(games.stars)}',
                              background: AppColors.sun,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: double.infinity,
                            height: 12,
                            decoration: BoxDecoration(
                              color: AppColors.paper,
                              border:
                                  Border.all(color: AppColors.ink, width: 2.5),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: FractionallySizedBox(
                              alignment: AlignmentDirectional.centerStart,
                              widthFactor: ratio.clamp(0.0, 1.0),
                              child: Container(color: AppColors.leaf),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  BrutalButton(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRouter.stickersRoute),
                    color: AppColors.grape,
                    expand: true,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.paper,
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: AppColors.ink, width: 2.5),
                          ),
                          child: const Text('🏅', style: TextStyle(fontSize: 18)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Text(
                                'ألبوم الستيكرات',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.ink,
                                ),
                              ),
                              Text(
                                'فتحت ${arabicNumber(openedStickers)} من ${arabicNumber(stickers.length)}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0x9914224A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded,
                            size: 18, color: AppColors.ink),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (int i = 0; i < levels.length; i++) ...<Widget>[
                    _LevelCard(
                      level: levels[i],
                      index: i,
                      done: progress.isDone(levels[i].id),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LevelScreen(level: levels[i]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// كارت مستوى واحد في المسار.
class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.index,
    required this.done,
    required this.onTap,
  });

  final Level level;
  final int index;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BrutalButton(
      onPressed: onTap,
      color: done ? AppColors.paper : Color(level.color),
      expand: true,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 62,
            height: 62,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Container(
                  width: 62,
                  height: 62,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.ink, width: 3),
                  ),
                  child: Text(
                    level.emoji,
                    style: const TextStyle(fontSize: 26),
                  ),
                ),
                Positioned(
                  top: -8,
                  right: -8,
                  child: Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.sun,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.ink, width: 2.5),
                    ),
                    child: Text(
                      arabicNumber(index + 1),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  level.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  level.sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xCC14224A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  level.activity,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: Color(0x9914224A),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: done ? AppColors.sun : AppColors.paper,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.ink, width: 2.5),
            ),
            child: Text(
              done ? 'خلص' : 'ابدأ',
              style: const TextStyle(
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
