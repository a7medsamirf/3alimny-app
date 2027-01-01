import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../colors/domain/color_item.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/activity_shell.dart';
import '../widgets/game_icons.dart';

/// قطار الألوان: الطفل بيسمع اسم اللون ويدوس على العربية اللي بيه.
class ColorTrainScreen extends ConsumerStatefulWidget {
  const ColorTrainScreen({super.key, this.seed});

  final int? seed;

  @override
  ConsumerState<ColorTrainScreen> createState() => _ColorTrainScreenState();
}

class _ColorTrainScreenState extends ConsumerState<ColorTrainScreen> {
  static const int _totalRounds = 4;

  late final Random _rnd = Random(widget.seed);
  late ColorItem _target;
  late List<ColorItem> _cars;
  int _round = 1;
  String? _wrongKey;
  bool _solved = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _pick();
    _playTarget();
  }

  /// لون مستهدف + ٣ عربيات تانية.
  void _pick() {
    _target = appColors[_rnd.nextInt(appColors.length)];
    final List<ColorItem> others =
        appColors.where((ColorItem c) => c.key != _target.key).toList()
          ..shuffle(_rnd);
    _cars = <ColorItem>[_target, ...others.take(3)]..shuffle(_rnd);
  }

  void _playTarget() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(clipAudioProvider).play(_target.audio);
    });
  }

  void _tap(ColorItem color) {
    if (_solved || _finished) return;
    final ClipAudioService audio = ref.read(clipAudioProvider);
    if (color.key != _target.key) {
      audio.play('feedback/wrong-1');
      setState(() => _wrongKey = color.key);
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _wrongKey = null);
      });
      return;
    }

    setState(() {
      _solved = true;
      _wrongKey = null;
    });
    audio.play(_target.audio);
    ref.read(gamesProgressProvider.notifier).addStar();

    Future<void>.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      if (_round >= _totalRounds) {
        ref.read(gamesProgressProvider.notifier).recordPlay('colortrain');
        ref.read(clipAudioProvider).play('celebrate/celebrate-01');
        setState(() => _finished = true);
        return;
      }
      setState(() {
        _round++;
        _solved = false;
        _pick();
      });
      _playTarget();
    });
  }

  Widget _wheel() => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.ink, width: 2.5),
    ),
  );

  Widget _car(ColorItem color) {
    final bool good = _solved && color.key == _target.key;
    final bool wrong = _wrongKey == color.key;
    return GestureDetector(
      onTap: () => _tap(color),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              height: 50,
              decoration: BoxDecoration(
                color: Color(color.hex),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: good
                      ? AppColors.leaf
                      : (wrong ? AppColors.bubble : AppColors.ink),
                  width: good || wrong ? 4 : 3,
                ),
                boxShadow: AppShadows.hardSm,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[_wheel(), _wheel()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ActivityShell(
      title: 'قطار الألوان',
      icon: gameIcon('colortrain'),
      step: _finished ? _totalRounds : _round,
      total: _totalRounds,
      onBack: () => Navigator.of(context).pop(),
      children: <Widget>[
        if (_finished)
          GameFinishedPanel(
            message: 'خلّصت قطار الألوان! 🎉',
            onBack: () => Navigator.of(context).pop(),
          )
        else ...<Widget>[
          BrutalCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: <Widget>[
                Text(
                  'دوس على العربية اللي لونها ${_target.name}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                SpeakerPill(clip: _target.audio, label: 'اسمع اللون'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          BrutalCard(
            color: AppColors.cream,
            padding: const EdgeInsets.all(12),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.night,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.ink, width: 3),
                      ),
                      child: const Icon(
                        Icons.train_rounded,
                        size: 22,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 6),
                    for (final ColorItem color in _cars)
                      Expanded(child: _car(color)),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: const Color(0x3314224A),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ],
            ),
          ),
          if (_solved) ...<Widget>[
            const SizedBox(height: 12),
            Center(
              child: Pill(
                text: 'عربية صح! ${_target.name}',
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
