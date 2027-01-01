import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../colors/domain/color_item.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/activity_shell.dart';
import '../widgets/game_icons.dart';

/// كارت في لعبة بطاقات الألوان: يا لون (مربع ملوّن) يا اسم اللون.
class _ColorCard {
  const _ColorCard({required this.color, required this.isSwatch});

  final ColorItem color;
  final bool isSwatch;
}

/// بطاقات الألوان: ٤ ألوان، كل لون له كارتين (لون + اسمه)، والطفل بيقلّب
/// ويوصّل كل لون باسمه.
class ColorCardsScreen extends ConsumerStatefulWidget {
  const ColorCardsScreen({super.key, this.seed});

  final int? seed;

  @override
  ConsumerState<ColorCardsScreen> createState() => _ColorCardsScreenState();
}

class _ColorCardsScreenState extends ConsumerState<ColorCardsScreen> {
  static const int _pairs = 4;

  late final Random _rnd = Random(widget.seed);
  late final List<_ColorCard> _cards = _build();
  final List<int> _flipped = <int>[];
  final Set<int> _matched = <int>{};
  bool _lock = false;
  bool _finished = false;

  List<_ColorCard> _build() {
    final List<ColorItem> picks = (List<ColorItem>.of(
      appColors,
    )..shuffle(_rnd)).take(_pairs).toList();
    return <_ColorCard>[
      for (final ColorItem color in picks)
        _ColorCard(color: color, isSwatch: true),
      for (final ColorItem color in picks)
        _ColorCard(color: color, isSwatch: false),
    ]..shuffle(_rnd);
  }

  void _tap(int index) {
    if (_lock || _finished) return;
    if (_matched.contains(index) || _flipped.contains(index)) return;
    ref.read(clipAudioProvider).play('ui/tap');
    setState(() => _flipped.add(index));
    if (_flipped.length < 2) return;

    final int first = _flipped[0];
    final int second = _flipped[1];
    if (_cards[first].color.key == _cards[second].color.key) {
      setState(() {
        _matched.addAll(<int>[first, second]);
        _flipped.clear();
      });
      ref.read(clipAudioProvider).play(_cards[first].color.audio);
      ref.read(gamesProgressProvider.notifier).addStar();
      if (_matched.length == _cards.length) {
        Future<void>.delayed(const Duration(milliseconds: 900), () {
          if (!mounted) return;
          ref.read(gamesProgressProvider.notifier).recordPlay('colorcards');
          ref.read(clipAudioProvider).play('celebrate/celebrate-01');
          setState(() => _finished = true);
        });
      }
      return;
    }

    setState(() => _lock = true);
    Future<void>.delayed(const Duration(milliseconds: 850), () {
      if (!mounted) return;
      setState(() {
        _flipped.clear();
        _lock = false;
      });
    });
  }

  Widget _cardView(int index) {
    final bool done = _matched.contains(index);
    final bool open = done || _flipped.contains(index);
    final _ColorCard card = _cards[index];
    return BrutalButton(
      onPressed: () => _tap(index),
      color: done ? AppColors.leaf : (open ? AppColors.paper : AppColors.grape),
      radius: 14,
      padding: const EdgeInsets.all(6),
      child: Center(
        child: !open
            ? const Icon(
                Icons.question_mark_rounded,
                size: 22,
                color: Colors.white,
              )
            : (card.isSwatch
                  ? AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Color(card.color.hex),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.ink, width: 3),
                        ),
                      ),
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        card.color.name,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: done ? Colors.white : AppColors.ink,
                        ),
                      ),
                    )),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int found = _matched.length ~/ 2;
    return ActivityShell(
      title: 'بطاقات الألوان',
      icon: gameIcon('colorcards'),
      step: _finished ? _pairs : found,
      total: _pairs,
      onBack: () => Navigator.of(context).pop(),
      children: <Widget>[
        Text(
          _finished
              ? 'لقيت كل الألوان! 🎉'
              : 'اقلّب البطاقات ووصّل اللون باسمه',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          found == 0
              ? 'لسه ما وصّلتش ولا زوج، ابدأ'
              : 'لقيت ${arabicNumber(found)} من ${arabicNumber(_pairs)}',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: Color(0x9914224A),
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _cards.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.75,
          ),
          itemBuilder: (BuildContext context, int index) => _cardView(index),
        ),
        if (_finished) ...<Widget>[
          const SizedBox(height: 14),
          GameFinishedPanel(
            message: 'برافو! وصّلت كل الألوان',
            onBack: () => Navigator.of(context).pop(),
          ),
        ],
      ],
    );
  }
}
