import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/utils/arabic_plural.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../arabic_learning/domain/arabic_content.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/activity_shell.dart';
import '../widgets/game_icons.dart';

/// دور على الحرف: الحرف المطلوب فوق، والطفل بيدور عليه أربع مرات وسط حروف
/// تانية. الغلط بيتهزّ أحمر، والصح بيتعلّم ويسمع اسم الحرف.
class FindLetterScreen extends ConsumerStatefulWidget {
  const FindLetterScreen({super.key, this.seed});

  final int? seed;

  @override
  ConsumerState<FindLetterScreen> createState() => _FindLetterScreenState();
}

class _FindLetterScreenState extends ConsumerState<FindLetterScreen> {
  static const int _totalRounds = 3;
  static const int _hitsNeeded = 4;
  static const int _cells = 12;

  late final Random _rnd = Random(widget.seed);
  late ArabicLetter _target = _pickTarget();
  late List<ArabicLetter> _grid = _buildGrid();
  final Set<int> _found = <int>{};
  int _round = 1;
  String? _wrongKey;
  bool _flash = false;
  bool _finished = false;

  ArabicLetter _pickTarget() =>
      arabicLetters[_rnd.nextInt(arabicLetters.length)];

  List<ArabicLetter> _buildGrid() {
    final List<ArabicLetter> others = arabicLetters
        .where((ArabicLetter l) => l.id != _target.id)
        .toList(growable: false);
    final List<ArabicLetter> cells = <ArabicLetter>[
      for (int i = 0; i < _hitsNeeded; i++) _target,
    ];
    int guard = 0;
    while (cells.length < _cells && guard < 200) {
      guard++;
      final ArabicLetter candidate = others[_rnd.nextInt(others.length)];
      // مانع تكرار نفس الحرف المشتّت أكتر من مرتين
      final int repeats = cells
          .where((ArabicLetter c) => c.id == candidate.id)
          .length;
      if (repeats >= 2) continue;
      cells.add(candidate);
    }
    for (int i = cells.length - 1; i > 0; i--) {
      final int j = _rnd.nextInt(i + 1);
      final ArabicLetter tmp = cells[i];
      cells[i] = cells[j];
      cells[j] = tmp;
    }
    return cells;
  }

  void _playTarget() {
    ref.read(clipAudioProvider).play(_target.audio);
  }

  void _tap(int index) {
    if (_flash || _finished) return;
    final ArabicLetter cell = _grid[index];
    if (cell.id != _target.id) {
      ref.read(clipAudioProvider).play('feedback/wrong-1');
      setState(() => _wrongKey = '$index');
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _wrongKey = null);
      });
      return;
    }
    if (_found.contains(index)) return;
    ref.read(clipAudioProvider).play('feedback/praise-${1 + _rnd.nextInt(5)}');
    setState(() => _found.add(index));

    if (_found.length != _hitsNeeded) return;

    setState(() => _flash = true);
    ref.read(gamesProgressProvider.notifier).addStar();
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      if (_round >= _totalRounds) {
        ref.read(gamesProgressProvider.notifier).recordPlay('find');
        ref.read(clipAudioProvider).play('celebrate/celebrate-01');
        setState(() => _finished = true);
        return;
      }
      setState(() {
        _round++;
        _target = _pickTarget();
        _grid = _buildGrid();
        _found.clear();
        _flash = false;
      });
      _playTarget();
    });
  }

  @override
  Widget build(BuildContext context) {
    final int columns = context.isCompact ? 4 : 6;

    return ActivityShell(
      title: 'دور على الحرف',
      icon: gameIcon('find'),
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
            color: AppColors.sun,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.ink, width: 3),
                  ),
                  child: Text(
                    _target.letter,
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'لاقي حرف ال${_target.name} ${arabicTimes(_hitsNeeded)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _found.isEmpty
                            ? 'لسه ما لقيتش ولا واحد'
                            : 'لقيت ${arabicNumber(_found.length)} من ${arabicNumber(_hitsNeeded)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0x9914224A),
                        ),
                      ),
                    ],
                  ),
                ),
                SpeakerPill(clip: _target.audio, label: 'اسمع'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _grid.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemBuilder: (BuildContext context, int index) {
              final ArabicLetter cell = _grid[index];
              final bool done = _found.contains(index);
              final bool isWrong = _wrongKey == '$index';
              return BrutalButton(
                onPressed: () => _tap(index),
                color: isWrong
                    ? AppColors.bubble
                    : (done ? AppColors.leaf : AppColors.paper),
                radius: 16,
                padding: const EdgeInsets.all(4),
                child: Center(
                  child: Text(
                    cell.letter,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: done || isWrong ? Colors.white : AppColors.ink,
                    ),
                  ),
                ),
              );
            },
          ),
          if (_flash) ...<Widget>[
            const SizedBox(height: 12),
            const Center(
              child: Pill(
                text: 'لقيته!',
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
