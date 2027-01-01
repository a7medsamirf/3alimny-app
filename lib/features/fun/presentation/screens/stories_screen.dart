import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../arabic_learning/presentation/widgets/letters_illustrations.dart';
import '../widgets/fun_sub_illustrations.dart';

class _StoryData {
  const _StoryData({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.badgeIcon,
    required this.color,
    required this.art,
    required this.body,
    required this.moral,
    required this.soundClip,
  });

  final String title;
  final String subtitle;
  final String badge;
  final IconData badgeIcon;
  final Color color;
  final Widget art;
  final String body;
  final String moral;
  final String soundClip;
}

/// شاشة «قصص مصورة» الكاملة: قصة اليوم المميّزة + شبكة القصص ٢×٢ + قارئ القصة.
class StoriesScreen extends ConsumerWidget {
  const StoriesScreen({super.key});

  static const _StoryData _featured = _StoryData(
    title: 'الأسد الصغير الشجاع',
    subtitle: 'حكاية ممتعة عن الصداقة والشجاعة',
    badge: 'قصة اليوم',
    badgeIcon: Icons.auto_awesome_rounded,
    color: Color(0xFF3B77E8),
    art: LionStoryArt(),
    body: 'في غابة جميلة، كان يعيش أسد صغير اسمه شجاع. في يوم من الأيام، '
        'ساعد عصفورًا صغيرًا تاه عن عشه، فأصبحا أفضل صديقين وتعلّم أن '
        'الشجاعة الحقيقية هي مساعدة الآخرين بلطف.',
    moral: 'العبرة: الصداقة والشجاعة تصنعان المعجزات!',
    soundClip: 'word-alif',
  );

  static const List<_StoryData> _stories = <_StoryData>[
    _StoryData(
      title: 'السلحفاة السريعة',
      subtitle: 'استمع واقرأ',
      badge: 'صوتية',
      badgeIcon: Icons.headphones_rounded,
      color: Color(0xFFFF5A65),
      art: TurtleRabbitArt(),
      body: 'تحدى الأرنب السلحفاة في سباق. جرى الأرنب بسرعة ثم نام تحت '
          'شجرة، أما السلحفاة فمشت بهدوء وثبات حتى وصلت خط النهاية وفازت!',
      moral: 'العبرة: المثابرة والهدوء أهم من التسرّع.',
      soundClip: 'feedback/praise-1',
    ),
    _StoryData(
      title: 'عصفور المغامرة',
      subtitle: 'مغامرة مشوقة',
      badge: 'صوتية',
      badgeIcon: Icons.headphones_rounded,
      color: Color(0xFF10B981),
      art: BirdNestArt(),
      body: 'تعلّم العصفور الصغير كيف يطير فوق الأشجار الخضراء ليجد الطعام '
          'لإخوته في العش. كان سعيدًا جدًا لأنه حاول ولم يستسلم أبدًا!',
      moral: 'العبرة: المحاولة المستمرة توصّلك لأحلامك.',
      soundClip: 'feedback/praise-2',
    ),
    _StoryData(
      title: 'رحلة إلى الفضاء',
      subtitle: 'رحلة خيالية',
      badge: 'تفاعلية',
      badgeIcon: Icons.auto_awesome_rounded,
      color: Color(0xFFFFD233),
      art: SpaceRocketArt(),
      body: 'ركب آدم صاروخه الفضائي الملوّن وطار بين النجوم اللامعة والكواكب! '
          'سلّم على القمر المبتسم وعاد إلى الأرض محمّلًا بالأسئلة الجميلة.',
      moral: 'العبرة: الخيال والفضول باب التعلّم والإبداع.',
      soundClip: 'feedback/praise-3',
    ),
    _StoryData(
      title: 'الفيل الصغير فرحان',
      subtitle: 'قصة مضحكة',
      badge: 'صوتية',
      badgeIcon: Icons.headphones_rounded,
      color: Color(0xFFFF9E3D),
      art: ElephantArt(),
      body: 'أحبّ الفيل الصغير فرحان اللعب بالكرة الملوّنة في بركة الماء! '
          'رشّ أصدقاءه بالماء بضحك ولعبوا معًا يومًا كاملًا بسعادة.',
      moral: 'العبرة: مشاركة اللعب تضاعف الفرح والضحك.',
      soundClip: 'feedback/praise-4',
    ),
  ];

  void _openStory(BuildContext context, WidgetRef ref, _StoryData story) {
    ref.read(clipAudioProvider).play(story.soundClip);
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => Dialog(
        backgroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: AppColors.ink, width: 3),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    height: 150,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.ink, width: 2.5),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: story.art,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  story.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.ink, width: 2.2),
                  ),
                  child: Text(
                    story.body,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                      height: 1.65,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Pill(
                    text: story.moral,
                    background: AppColors.sun,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 14),
                BrutalButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  color: AppColors.sun,
                  expand: true,
                  shadows: AppShadows.hardSm,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: const Center(
                    child: Text(
                      'حكاية جميلة!',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ClipAudioService audio = ref.watch(clipAudioProvider);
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
                  ValueListenableBuilder<bool>(
                    valueListenable: audio.muted,
                    builder: (BuildContext context, bool muted, _) =>
                        FunSubTopBar(
                      title: 'قصص مصورة',
                      leadingIcon: const MiniBookIcon(size: 24),
                      muted: muted,
                      onToggleMute: audio.toggleMuted,
                      onBack: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // كارت قصة اليوم المميّزة (أزرق).
                  BrutalCard(
                    color: _featured.color,
                    radius: 24,
                    borderWidth: 2.8,
                    padding: const EdgeInsets.all(13),
                    child: Row(
                      children: <Widget>[
                        // صورة الأسد على اليمين (RTL).
                        Container(
                          width: 112,
                          height: 120,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.ink, width: 2.4),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _featured.art,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Pill(
                                text: 'قصة اليوم',
                                background: Color(0xFFFFF6D6),
                                fontSize: 10.5,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _featured.title,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _featured.subtitle,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white.withValues(alpha: 0.92),
                                ),
                              ),
                              const SizedBox(height: 10),
                              BrutalButton(
                                onPressed: () =>
                                    _openStory(context, ref, _featured),
                                color: AppColors.sun,
                                radius: 14,
                                borderWidth: 2.4,
                                shadows: AppShadows.hardSm,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Icon(
                                      Icons.headphones_rounded,
                                      size: 16,
                                      color: AppColors.ink,
                                    ),
                                    SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        'اقرأ واسمع الآن',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 2),
                                    Icon(
                                      Icons.play_arrow_rounded,
                                      size: 17,
                                      color: AppColors.ink,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: <Widget>[
                      MiniSparkle(size: 20),
                      SizedBox(width: 6),
                      Text(
                        'اختر قصة واستمتع!',
                        style: TextStyle(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // شبكة القصص ٢×٢ (RTL).
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _stories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.86,
                    ),
                    itemBuilder: (BuildContext context, int i) {
                      final _StoryData story = _stories[i];
                      final bool darkText = story.color.computeLuminance() > 0.55;
                      return _StoryGridCard(
                        story: story,
                        darkText: darkText,
                        onTap: () => _openStory(context, ref, story),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StoryGridCard extends StatelessWidget {
  const _StoryGridCard({
    required this.story,
    required this.darkText,
    required this.onTap,
  });

  final _StoryData story;
  final bool darkText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color textColor = darkText ? AppColors.ink : Colors.white;
    return BrutalButton(
      onPressed: onTap,
      color: story.color,
      radius: 22,
      borderWidth: 2.6,
      shadows: AppShadows.hard,
      padding: const EdgeInsets.fromLTRB(9, 9, 9, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.ink, width: 2.1),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: story.art,
                  ),
                ),
                PositionedDirectional(
                  top: 6,
                  end: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.ink, width: 1.8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(story.badgeIcon, size: 12, color: AppColors.ink),
                        const SizedBox(width: 3),
                        Text(
                          story.badge,
                          style: const TextStyle(
                            fontSize: 9.5,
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
          ),
          const SizedBox(height: 8),
          Text(
            story.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: textColor,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            story.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: darkText
                  ? const Color(0xCC14224A)
                  : Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
