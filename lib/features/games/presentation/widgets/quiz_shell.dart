import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../domain/quiz_models.dart';
import '../providers/games_progress_provider.dart';

/// محرّك لعبة الاختيار من متعدد: جولات، تصحيح، نجوم، واحتفال في الآخر.
///
/// كل لعبة بتوصف نفسها بس: عنوانها وإيموجيها ومولّد أسئلتها، والمحرّك ده
/// بيتولّى الباقي — عشان إضافة لعبة جديدة تبقى مولّد واحد مش شاشة كاملة.
class QuizGameScreen extends ConsumerStatefulWidget {
  const QuizGameScreen({
    super.key,
    required this.gameKey,
    required this.title,
    required this.emoji,
    required this.builder,
    this.totalRounds = 4,
    this.seed,
  });

  final String gameKey;
  final String title;
  final String emoji;
  final QuestionBuilder builder;
  final int totalRounds;
  final int? seed;

  @override
  ConsumerState<QuizGameScreen> createState() => _QuizGameScreenState();
}

class _QuizGameScreenState extends ConsumerState<QuizGameScreen> {
  late final Random _rnd = Random(widget.seed);
  late QuizQuestion _question = widget.builder(_rnd);
  int _round = 0;
  int _stars = 0;
  String? _wrongId;
  bool _solved = false;
  bool _finished = false;

  void _answer(QuizOption option) {
    if (_solved) return;
    final ClipAudioService audio = ref.read(clipAudioProvider);
    if (!option.isRight) {
      setState(() => _wrongId = option.id);
      audio.play('feedback/wrong-1');
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _wrongId = null);
      });
      return;
    }

    setState(() {
      _solved = true;
      _wrongId = null;
      _stars++;
    });
    audio.play('feedback/praise-${1 + _rnd.nextInt(5)}');
    ref.read(gamesProgressProvider.notifier).addStar();

    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      if (_round + 1 >= widget.totalRounds) {
        ref.read(gamesProgressProvider.notifier).recordPlay(widget.gameKey);
        setState(() => _finished = true);
      } else {
        setState(() {
          _round++;
          _solved = false;
          _question = widget.builder(_rnd);
        });
      }
    });
  }

  void _restart() {
    setState(() {
      _round = 0;
      _stars = 0;
      _solved = false;
      _finished = false;
      _wrongId = null;
      _question = widget.builder(_rnd);
    });
  }

  @override
  Widget build(BuildContext context) {
    final double progress = (_round + (_solved ? 1 : 0)) / widget.totalRounds;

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
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.bubble,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.ink, width: 3),
                        ),
                        child: Text(widget.emoji,
                            style: const TextStyle(fontSize: 16)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.title,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      BrutalBackButton(
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _ProgressRow(
                    progress: progress,
                    label:
                        '${arabicNumber(_round + 1)} من ${arabicNumber(widget.totalRounds)}',
                  ),
                  const SizedBox(height: 14),
                  if (_finished)
                    _FinishedPanel(
                      title: widget.title,
                      stars: _stars,
                      onAgain: _restart,
                      onBack: () => Navigator.of(context).pop(),
                    )
                  else ...<Widget>[
                    Text(
                      _question.prompt,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_question.display != null) ...<Widget>[
                      BrutalCard(
                        padding: const EdgeInsets.all(14),
                        child: Center(child: _question.display),
                      ),
                      const SizedBox(height: 14),
                    ],
                    _OptionsGrid(
                      options: _question.options,
                      wrongId: _wrongId,
                      solved: _solved,
                      onTap: _answer,
                    ),
                    if (_solved) ...<Widget>[
                      const SizedBox(height: 12),
                      Center(
                        child: Pill(
                          text: _question.correctMessage,
                          background: AppColors.leaf,
                          foreground: Colors.white,
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({required this.progress, required this.label});

  final double progress;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
            color: Color(0x9914224A),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.paper,
                border: Border.all(color: AppColors.ink, width: 3),
                borderRadius: BorderRadius.circular(999),
              ),
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(color: AppColors.bubble),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OptionsGrid extends StatelessWidget {
  const _OptionsGrid({
    required this.options,
    required this.wrongId,
    required this.solved,
    required this.onTap,
  });

  final List<QuizOption> options;
  final String? wrongId;
  final bool solved;
  final void Function(QuizOption) onTap;

  @override
  Widget build(BuildContext context) {
    final int columns = options.length <= 2 ? options.length : 2;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: options.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: options.length <= 2 ? 1.1 : 1.35,
      ),
      itemBuilder: (BuildContext context, int index) {
        final QuizOption option = options[index];
        final bool isWrong = wrongId == option.id;
        final bool isRight = solved && option.isRight;
        final Color bg = isWrong
            ? AppColors.bubble
            : (isRight ? AppColors.leaf : AppColors.paper);
        return BrutalButton(
          onPressed: () => onTap(option),
          color: bg,
          radius: 18,
          padding: const EdgeInsets.all(8),
          child: Center(
            child: option.art != null
                ? (option.art is Text
                    ? Center(child: option.art)
                    : SizedBox.expand(child: option.art))
                : Text(
                    option.label ?? '',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: isWrong || isRight ? Colors.white : AppColors.ink,
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _FinishedPanel extends StatelessWidget {
  const _FinishedPanel({
    required this.title,
    required this.stars,
    required this.onAgain,
    required this.onBack,
  });

  final String title;
  final int stars;
  final VoidCallback onAgain;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return BrutalCard(
      color: AppColors.cream,
      padding: const EdgeInsets.all(18),
      child: Column(
        children: <Widget>[
          const Text('🏆', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 6),
          const Text(
            'خلصت اللعبة!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0x9914224A),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${arabicNumber(stars)} نجوم',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: BrutalButton(
                  onPressed: onAgain,
                  color: AppColors.sun,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: const Text(
                    'العب تاني',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BrutalButton(
                  onPressed: onBack,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: const Text(
                    'رجوع',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
