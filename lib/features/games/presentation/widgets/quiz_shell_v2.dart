import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../domain/quiz_models_v2.dart';
import 'card_rows.dart';
import '../providers/games_progress_provider.dart';

/// محرّك لعبة الاختيار من متعدد: جولات، تصحيح، نجوم، واحتفال في الآخر.
///
/// كل لعبة بتوصف نفسها بس: عنوانها وأيقونتها ومولّد أسئلتها، والمحرّك ده
/// بيتولّى الباقي — عشان إضافة لعبة جديدة تبقى مولّد واحد مش شاشة كاملة.
class QuizGameScreen extends ConsumerStatefulWidget {
  const QuizGameScreen({
    super.key,
    required this.gameKey,
    required this.title,
    required this.icon,
    required this.builder,
    this.totalRounds = 4,
    this.seed,
    this.optionColumns,
  });

  final String gameKey;
  final String title;
  final IconData icon;
  final QuestionBuilder builder;
  final int totalRounds;
  final int? seed;

  /// عدد أعمدة الاختيارات لو اللعبة عايزة غير الافتراضي (٢).
  final int? optionColumns;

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

  @override
  void initState() {
    super.initState();
    _playClip();
  }

  /// تشغيل صوت السؤال لو ليه صوت (زي صوت الحيوان).
  void _playClip() {
    final String? clip = _question.clip;
    if (clip == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(clipAudioProvider).play(clip);
    });
  }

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
        _playClip();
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
        child: Padding(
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
                        child: Icon(
                          widget.icon,
                          size: 18,
                          color: AppColors.ink,
                        ),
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
                  Expanded(
                    child: _finished
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              _FinishedPanel(
                                title: widget.title,
                                stars: _stars,
                                onAgain: _restart,
                                onBack: () => Navigator.of(context).pop(),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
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
                                Expanded(
                                  flex: 3,
                                  child: BrutalCard(
                                    padding: const EdgeInsets.all(14),
                                    child: SizedBox.expand(
                                      child: FittedBox(
                                        fit: BoxFit.contain,
                                        child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: _question.display,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                              ],
                              Expanded(
                                flex: 5,
                                child: _OptionsGrid(
                                  options: _question.options,
                                  wrongId: _wrongId,
                                  solved: _solved,
                                  onTap: _answer,
                                  columns: widget.optionColumns,
                                ),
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
                          ),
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
    this.columns,
  });

  final List<QuizOption> options;
  final String? wrongId;
  final bool solved;
  final void Function(QuizOption) onTap;
  final int? columns;

  /// محتوى الاختيار: رسم لوحده، أو رسم مع اسم تحته، أو نص كبير.
  Widget _optionChild(QuizOption option, bool highlighted) {
    final Color textColor = highlighted ? Colors.white : AppColors.ink;
    final Widget? art = option.art;
    if (art == null) {
      return SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.contain,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              option.label ?? '',
              style: TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
          ),
        ),
      );
    }
    if (option.label == null) {
      // الرسم بيكبر مع الكارت: النقط والإيموجي بتاخد حجم الخانة بدل ما
      // تفضل صغيرة في نصها. لون اللوح بيتمدّد لوحده فمش محتاج تكبير.
      final bool fills = art is SizedBox && art.width == double.infinity;
      if (fills) return art;
      return Center(
        child: FractionallySizedBox(
          widthFactor: 0.72,
          heightFactor: 0.72,
          child: FittedBox(fit: BoxFit.contain, child: art),
        ),
      );
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: FittedBox(
            fit: BoxFit.contain,
            child: Padding(padding: const EdgeInsets.all(8), child: art),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          option.label!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: textColor,
          ),
        ),
      ],
    );
  }

  Widget _tile(BuildContext context, QuizOption option) {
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
      child: Center(child: _optionChild(option, isWrong || isRight)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int count = columns ?? (options.length <= 2 ? options.length : 2);
    final List<List<Widget>> rows = <List<Widget>>[];
    for (int i = 0; i < options.length; i += count) {
      rows.add(<Widget>[
        for (final QuizOption option in options.skip(i).take(count))
          _tile(context, option),
      ]);
    }
    return CardRows(rows: rows, gap: 10);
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
