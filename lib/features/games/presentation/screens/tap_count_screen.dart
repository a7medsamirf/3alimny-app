import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/utils/arabic_plural.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/activity_shell.dart';
import '../widgets/game_icons.dart';

/// عدّ باللمس: الطفل بيدوس على العناصر ويعدّهم، ولما يوصل للعدد المطلوب
/// بيسمع الرقم نفسه مسجّل، وبعد ٦ جولات اللعبة تخلص.
class TapCountScreen extends ConsumerStatefulWidget {
  const TapCountScreen({super.key, this.seed});

  final int? seed;

  @override
  ConsumerState<TapCountScreen> createState() => _TapCountScreenState();
}

class _TapCountScreenState extends ConsumerState<TapCountScreen> {
  static const int _totalRounds = 6;
  static const int _cells = 10;

  late final Random _rnd = Random(widget.seed);
  late int _target = _nextTarget();
  final Set<int> _tapped = <int>{};
  int _round = 1;
  bool _flash = false;
  bool _finished = false;

  int _nextTarget() => 1 + _rnd.nextInt(5);

  void _tap(int index) {
    if (_flash || _finished || _tapped.contains(index)) return;
    ref.read(clipAudioProvider).play('ui/tap');
    setState(() => _tapped.add(index));

    if (_tapped.length != _target) return;

    setState(() => _flash = true);
    ref
        .read(clipAudioProvider)
        .play('num-${_target.toString().padLeft(2, '0')}');
    ref.read(gamesProgressProvider.notifier).addStar();

    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      if (_round >= _totalRounds) {
        ref.read(gamesProgressProvider.notifier).recordPlay('tapcount');
        ref.read(clipAudioProvider).play('celebrate/celebrate-01');
        setState(() => _finished = true);
        return;
      }
      setState(() {
        _round++;
        _target = _nextTarget();
        _tapped.clear();
        _flash = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final int columns = context.isCompact ? 5 : 5;

    return ActivityShell(
      title: 'عدّ باللمس',
      icon: gameIcon('tapcount'),
      step: _round,
      total: _totalRounds,
      onBack: () => Navigator.of(context).pop(),
      children: <Widget>[
        if (_finished)
          BrutalCard(
            color: AppColors.sun,
            padding: const EdgeInsets.all(18),
            child: Column(
              children: <Widget>[
                const Text(
                  'خلصت اللعبة! 🎉',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                BrutalButton(
                  onPressed: () => Navigator.of(context).pop(),
                  color: AppColors.paper,
                  child: const Text(
                    'رجوع للألعاب',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          )
        else ...<Widget>[
          BrutalCard(
            color: AppColors.aqua,
            padding: const EdgeInsets.all(14),
            child: Column(
              children: <Widget>[
                Text(
                  'دوس على ${arabicCount(_target, singular: 'حاجة', dual: 'حاجتين', plural: 'حاجات')} '
                  'وعدّ${arabicPronoun(_target)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _tapped.isEmpty
                      ? 'لسه ما عدّتش ولا حاجة'
                      : 'عدّيت ${arabicNumber(_tapped.length)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: Color(0xCCFFFFFF),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _cells,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemBuilder: (BuildContext context, int index) {
              final bool done = _tapped.contains(index);
              return BrutalButton(
                onPressed: () => _tap(index),
                color: done ? AppColors.leaf : AppColors.paper,
                radius: 18,
                padding: const EdgeInsets.all(4),
                child: Center(
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: done ? Colors.white : AppColors.tangerine,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.ink, width: 2.5),
                    ),
                  ),
                ),
              );
            },
          ),
          if (_flash) ...<Widget>[
            const SizedBox(height: 12),
            Center(
              child: Pill(
                text: 'صح! ${arabicNumber(_target)}',
                background: AppColors.leaf,
                foreground: Colors.white,
              ),
            ),
          ],
        ],
      ],
    );
  }
}
