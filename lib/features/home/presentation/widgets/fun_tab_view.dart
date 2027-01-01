import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../arabic_learning/presentation/widgets/letters_illustrations.dart';
import '../../../fun/presentation/screens/draw_color_screen.dart';
import '../../../fun/presentation/screens/songs_screen.dart';
import '../../../fun/presentation/screens/stories_screen.dart';
import 'fun_illustrations.dart';
import 'home_illustrations.dart';

/// شاشة تبويب «المرح»: عنوان بالنجمة الاحتفالية، عجلة الحظ اليومية التفاعلية،
/// وشبكة ٢×٢ للأنشطة (قصص مصورة، ارسم ولون، أناشيد وأغاني، بازل وتحديات).
class FunTabView extends StatefulWidget {
  const FunTabView({super.key, required this.onOpenGames});

  final VoidCallback onOpenGames;

  @override
  State<FunTabView> createState() => _FunTabViewState();
}

class _FunTabViewState extends State<FunTabView>
    with SingleTickerProviderStateMixin {
  static const List<String> _rewards = <String>[
    '٥ نجوم ذهبية!',
    'وسام البطل السعيد!',
    '١٠ نجوم لامعة!',
    'ملصق مفاجأة رائع!',
    'تحدّي يومي جديد!',
    '٣ نجوم إضافية!',
    'لقب نجم المرح!',
    'مكافأة المستكشف!',
  ];

  late final AnimationController _spinController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  double _currentAngle = 0;
  double _targetAngle = 0;
  bool _spinning = false;

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  void _spinWheel() {
    if (_spinning) return;
    final math.Random rng = math.Random();
    final int rewardIndex = rng.nextInt(_rewards.length);
    final double extraTurns = (3 + rng.nextInt(3)) * 2 * math.pi;
    final double sliceOffset =
        (rewardIndex / _rewards.length) * 2 * math.pi;

    final double startAngle = _currentAngle;
    _targetAngle = startAngle + extraTurns + sliceOffset;
    setState(() => _spinning = true);

    _spinController
      ..reset()
      ..addListener(() {
        final double eased = Curves.easeOutCubic.transform(_spinController.value);
        setState(() {
          _currentAngle = startAngle + (_targetAngle - startAngle) * eased;
        });
      })
      ..forward().whenComplete(() {
        if (!mounted) return;
        setState(() => _spinning = false);
        _showRewardDialog(_rewards[rewardIndex]);
      });
  }

  void _showRewardDialog(String reward) {
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => Dialog(
        backgroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: AppColors.ink, width: 3),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const PartyStarMascot(size: 72),
              const SizedBox(height: 10),
              const Text(
                'مبروك يا بطل!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Pill(
                text: reward,
                background: AppColors.sun,
                fontSize: 13.5,
              ),
              const SizedBox(height: 16),
              BrutalButton(
                onPressed: () => Navigator.of(ctx).pop(),
                color: AppColors.sun,
                expand: true,
                shadows: AppShadows.hardSm,
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: const Center(
                  child: Text(
                    'رائع!',
                    style: TextStyle(
                      fontSize: 15,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // عنوان الشاشة: النجمة بقبعة الاحتفال يمينًا وكلمة «المرح» يسارًا (RTL).
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            PartyStarMascot(size: 46),
            SizedBox(width: 8),
            Text(
              'المرح',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
                height: 1.15,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // كارت عجلة الحظ اليومية (صفراء بحد كحلي وظل حاد).
        BrutalCard(
          color: AppColors.sun,
          radius: 24,
          borderWidth: 2.8,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  LuckyWheelArt(angle: _currentAngle, size: 92),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            MiniSparkle(size: 18),
                            SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'عجلة الحظ اليومية!',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 17.5,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.ink,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5),
                        Text(
                          'لف العجلة واكسب جوائز كل يوم',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xCC14224A),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              BrutalButton(
                onPressed: _spinning ? null : _spinWheel,
                color: const Color(0xFFFF7A3D),
                radius: 16,
                borderWidth: 2.6,
                shadows: AppShadows.hardSm,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: _spinning
                      ? const Text(
                          'بتدور... استنّى المفاجأة!',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        )
                      : const OutlinedStickerText(
                          text: 'لف العجلة!',
                          fontSize: 20,
                          strokeWidth: 4,
                        ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'ألعاب وأنشطة',
          style: TextStyle(
            fontSize: 18.5,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        // شبكة الأنشطة ٢×٢ مطابقة للصورة واتجاه RTL.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _FunActivityCard(
                  title: 'قصص مصورة',
                  subtitle: 'حكايات شيّقة للأطفال',
                  color: const Color(0xFFFF5A65),
                  art: const StoryBookArt(size: 62),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const StoriesScreen(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: _FunActivityCard(
                  title: 'ارسم ولون',
                  subtitle: 'ألوان وتلوين حرّ',
                  color: const Color(0xFF2B67D1),
                  art: const PaintPaletteArt(size: 62),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const DrawColorScreen(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _FunActivityCard(
                  title: 'أناشيد وأغاني',
                  subtitle: 'موسيقى ونغمات مرحة',
                  color: const Color(0xFF10B981),
                  art: const SongsArt(size: 62),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SongsScreen(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: _FunActivityCard(
                  title: 'بازل وتحديات',
                  subtitle: 'مطابقة وألعاب ذكاء',
                  color: const Color(0xFFFF9E3D),
                  art: const SmilingPuzzleArt(size: 62),
                  onTap: widget.onOpenGames,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FunActivityCard extends StatelessWidget {
  const _FunActivityCard({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.art,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Color color;
  final Widget art;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BrutalButton(
      onPressed: onTap,
      color: color,
      radius: 22,
      borderWidth: 2.8,
      shadows: AppShadows.hard,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 9),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Column(
            children: <Widget>[
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: 0.92),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          art,
        ],
      ),
    );
  }
}
