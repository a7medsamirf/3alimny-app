import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../arabic_learning/domain/arabic_content.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/activity_shell.dart';
import '../widgets/game_icons.dart';

/// لوحة الأرقام: الطفل بيشوف الرقم المطلوب ويدوس عليه في لوحة زي لوحة
/// التليفون. ٤ جولات، وكل جولة بتبدأ بصوت الرقم المسجّل.
class NumpadScreen extends ConsumerStatefulWidget {
  const NumpadScreen({super.key, this.seed});

  final int? seed;

  @override
  ConsumerState<NumpadScreen> createState() => _NumpadScreenState();
}

class _NumpadScreenState extends ConsumerState<NumpadScreen> {
  static const int _totalRounds = 4;
  static const List<String> _keys = <String>[
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
    '٠',
  ];

  late final Random _rnd = Random(widget.seed);
  late int _target = 1 + _rnd.nextInt(10);
  int _round = 1;
  String? _wrongKey;
  bool _solved = false;
  bool _finished = false;

  String get _targetKey => arabicNumber(_target);

  ArabicNumber get _number => arabicNumbers[_target];

  @override
  void initState() {
    super.initState();
    _playTarget();
  }

  void _playTarget() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(clipAudioProvider).play(_number.audio);
    });
  }

  void _tap(String key) {
    if (_solved || _finished) return;
    final ClipAudioService audio = ref.read(clipAudioProvider);
    if (key != _targetKey) {
      audio.play('feedback/wrong-1');
      setState(() => _wrongKey = key);
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _wrongKey = null);
      });
      return;
    }

    setState(() {
      _solved = true;
      _wrongKey = null;
    });
    audio.play('feedback/praise-${1 + _rnd.nextInt(5)}');
    ref.read(gamesProgressProvider.notifier).addStar();

    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      if (_round >= _totalRounds) {
        ref.read(gamesProgressProvider.notifier).recordPlay('numpad');
        ref.read(clipAudioProvider).play('celebrate/celebrate-01');
        setState(() => _finished = true);
        return;
      }
      setState(() {
        _round++;
        _target = 1 + _rnd.nextInt(10);
        _solved = false;
      });
      _playTarget();
    });
  }

  Widget _keyButton(String key) {
    final bool wrong = _wrongKey == key;
    final bool right = _solved && key == _targetKey;
    final Color fg = wrong || right ? Colors.white : AppColors.ink;
    return SizedBox(
      height: 54,
      child: BrutalButton(
        onPressed: () => _tap(key),
        color: wrong
            ? AppColors.bubble
            : (right ? AppColors.leaf : AppColors.paper),
        radius: 16,
        padding: EdgeInsets.zero,
        // الصفر العربي (٠) الخط العريض بيرسمه معيّن مش نقطة، فبنرسمه
        // بنفسنا: نقطة صريحة وتحتها كلمة «صفر» عشان تبقى مفهومة.
        child: Center(
          child: key == '٠'
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: fg,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'صفر',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: fg,
                      ),
                    ),
                  ],
                )
              : Text(
                  key,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: fg,
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ActivityShell(
      title: 'لوحة الأرقام',
      icon: gameIcon('numpad'),
      step: _finished ? _totalRounds : _round,
      total: _totalRounds,
      onBack: () => Navigator.of(context).pop(),
      children: <Widget>[
        if (_finished)
          GameFinishedPanel(
            message: 'خلّصت لوحة الأرقام! 🎉',
            onBack: () => Navigator.of(context).pop(),
          )
        else ...<Widget>[
          BrutalCard(
            color: AppColors.aqua,
            padding: const EdgeInsets.all(14),
            child: Column(
              children: <Widget>[
                const Text(
                  'دوس على الرقم ده',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Color(0xCCFFFFFF),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      _targetKey,
                      style: const TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _number.word,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SpeakerPill(clip: _number.audio, color: AppColors.sun),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // ١..٩ في تلات صفوف، و٠ لوحده في النص تحت — زي لوحة التليفون.
          for (final List<String> row in <List<String>>[
            _keys.sublist(0, 3),
            _keys.sublist(3, 6),
            _keys.sublist(6, 9),
            const <String>['', '٠', ''],
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: <Widget>[
                  for (final String key in row)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: key.isEmpty
                            ? const SizedBox(height: 54)
                            : _keyButton(key),
                      ),
                    ),
                ],
              ),
            ),
          if (_solved) ...<Widget>[
            const SizedBox(height: 12),
            Center(
              child: Pill(
                text: 'تمام! ${_number.word}',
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
