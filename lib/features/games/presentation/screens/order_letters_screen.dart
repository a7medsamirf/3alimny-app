import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../arabic_learning/domain/arabic_content.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/activity_shell.dart';
import '../widgets/game_icons.dart';

/// رتّب الحروف: تلات حروف مبعوترة، الطفل يدوس عليهم بترتيب المنهج (أ، ب، ت…).
class OrderLettersScreen extends ConsumerStatefulWidget {
  const OrderLettersScreen({super.key, this.seed});

  final int? seed;

  @override
  ConsumerState<OrderLettersScreen> createState() => _OrderLettersScreenState();
}

class _OrderLettersScreenState extends ConsumerState<OrderLettersScreen> {
  static const int _totalRounds = 3;
  static const int _perRound = 3;

  late final Random _rnd = Random(widget.seed);
  late List<ArabicLetter> _round = _buildRound();
  final List<int> _picked = <int>[];
  int _index = 1;
  String? _wrongKey;
  bool _flash = false;
  bool _finished = false;

  List<ArabicLetter> _buildRound() {
    final List<ArabicLetter> pool = List<ArabicLetter>.of(arabicLetters)
      ..shuffle(_rnd);
    final List<ArabicLetter> picked = pool.take(_perRound).toList()
      ..sort((ArabicLetter a, ArabicLetter b) => a.id.compareTo(b.id));
    return List<ArabicLetter>.of(picked)..shuffle(_rnd);
  }

  void _tap(ArabicLetter letter) {
    if (_flash || _finished || _picked.contains(letter.id)) return;
    final ArabicLetter next = _round[_picked.length];
    if (letter.id != next.id) {
      ref.read(clipAudioProvider).play('feedback/wrong-1');
      setState(() => _wrongKey = '${letter.id}');
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _wrongKey = null);
      });
      return;
    }
    ref.read(clipAudioProvider).play(letter.audio);
    setState(() => _picked.add(letter.id));

    if (_picked.length != _round.length) return;

    setState(() => _flash = true);
    ref.read(gamesProgressProvider.notifier).addStar();
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      if (_index >= _totalRounds) {
        ref.read(gamesProgressProvider.notifier).recordPlay('order');
        ref.read(clipAudioProvider).play('celebrate/celebrate-01');
        setState(() => _finished = true);
        return;
      }
      setState(() {
        _index++;
        _round = _buildRound();
        _picked.clear();
        _flash = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<ArabicLetter> sorted = List<ArabicLetter>.of(_round)
      ..sort((ArabicLetter a, ArabicLetter b) => a.id.compareTo(b.id));

    return ActivityShell(
      title: 'رتّب الحروف',
      icon: gameIcon('order'),
      step: _index,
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
            color: AppColors.grape,
            padding: const EdgeInsets.all(14),
            child: Column(
              children: <Widget>[
                const Text(
                  'دوس على الحروف بالترتيب',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (final ArabicLetter letter in sorted)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _picked.contains(letter.id)
                              ? AppColors.leaf
                              : AppColors.paper,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.ink, width: 2.5),
                        ),
                        child: Text(
                          _picked.contains(letter.id) ? letter.letter : '؟',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: _picked.contains(letter.id)
                                ? Colors.white
                                : const Color(0x6614224A),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _round.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemBuilder: (BuildContext context, int index) {
              final ArabicLetter letter = _round[index];
              final bool done = _picked.contains(letter.id);
              final bool isWrong = _wrongKey == '${letter.id}';
              return BrutalButton(
                onPressed: () => _tap(letter),
                color: isWrong
                    ? AppColors.bubble
                    : (done ? AppColors.leaf : AppColors.paper),
                radius: 18,
                padding: const EdgeInsets.all(6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      letter.letter,
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: done || isWrong ? Colors.white : AppColors.ink,
                      ),
                    ),
                    Text(
                      letter.name,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: done || isWrong
                            ? Colors.white
                            : const Color(0x9914224A),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              _picked.isEmpty
                  ? 'ابدأ بالحرف الأول'
                  : 'حطيت ${arabicNumber(_picked.length)} من ${arabicNumber(_round.length)}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Color(0x9914224A),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
