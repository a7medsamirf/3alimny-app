import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../arabic_learning/domain/arabic_content.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/activity_shell.dart';
import '../widgets/game_icons.dart';

/// اسمع واختار: بيتشغّل صوت مدّ مسجّل، والطفل يختار شكله الصح من أربعة.
class ListenChooseScreen extends ConsumerStatefulWidget {
  const ListenChooseScreen({super.key, this.seed});

  final int? seed;

  @override
  ConsumerState<ListenChooseScreen> createState() => _ListenChooseScreenState();
}

class _ListenChooseScreenState extends ConsumerState<ListenChooseScreen> {
  static const int _totalRounds = 6;

  late final Random _rnd = Random(widget.seed);
  late MaddItem _target = _pick();
  late List<MaddItem> _options = _buildOptions();
  int _round = 1;
  String? _wrongKey;
  bool _flash = false;
  bool _finished = false;

  MaddItem _pick() => maddItems[_rnd.nextInt(maddItems.length)];

  List<MaddItem> _buildOptions() {
    final List<MaddItem> others = List<MaddItem>.of(
      maddItems.where((MaddItem m) => m.id != _target.id),
    )..shuffle(_rnd);
    return <MaddItem>[_target, ...others.take(3)]..shuffle(_rnd);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(clipAudioProvider).play(_target.audio);
    });
  }

  void _tap(MaddItem option) {
    if (_flash || _finished) return;
    if (option.id != _target.id) {
      ref.read(clipAudioProvider).play('feedback/wrong-1');
      setState(() => _wrongKey = '${option.id}');
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _wrongKey = null);
      });
      return;
    }
    ref.read(clipAudioProvider).play('feedback/praise-${1 + _rnd.nextInt(5)}');
    setState(() => _flash = true);
    ref.read(gamesProgressProvider.notifier).addStar();

    Future<void>.delayed(const Duration(milliseconds: 950), () {
      if (!mounted) return;
      if (_round >= _totalRounds) {
        ref.read(gamesProgressProvider.notifier).recordPlay('listen');
        ref.read(clipAudioProvider).play('celebrate/celebrate-01');
        setState(() => _finished = true);
        return;
      }
      setState(() {
        _round++;
        _target = _pick();
        _options = _buildOptions();
        _flash = false;
      });
      ref.read(clipAudioProvider).play(_target.audio);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ActivityShell(
      title: 'اسمع واختار',
      icon: gameIcon('listen'),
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
            padding: const EdgeInsets.all(16),
            child: Column(
              children: <Widget>[
                const Text(
                  'اسمع واختار الحرف الصح',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                BrutalButton(
                  onPressed: () =>
                      ref.read(clipAudioProvider).play(_target.audio),
                  color: AppColors.sun,
                  radius: 999,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.volume_up_rounded,
                        size: 18,
                        color: AppColors.ink,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'اسمع تاني',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _options.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.5,
            ),
            itemBuilder: (BuildContext context, int index) {
              final MaddItem option = _options[index];
              final bool isWrong = _wrongKey == '${option.id}';
              final bool isRight = _flash && option.id == _target.id;
              return BrutalButton(
                onPressed: () => _tap(option),
                color: isWrong
                    ? AppColors.bubble
                    : (isRight ? AppColors.leaf : AppColors.paper),
                radius: 18,
                padding: const EdgeInsets.all(6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      option.letter,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: isWrong || isRight
                            ? Colors.white
                            : AppColors.ink,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      option.forms.join(' · '),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: isWrong || isRight
                            ? Colors.white
                            : const Color(0x9914224A),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
