import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../arabic_learning/domain/arabic_content.dart';
import '../../domain/level.dart';
import '../providers/journey_progress_provider.dart';

/// عنصر واحد داخل المستوى.
class _LevelItem {
  const _LevelItem({
    required this.key,
    required this.main,
    required this.audio,
    this.sub,
    this.wordAudio,
    this.emoji,
  });

  final String key;

  /// النص الكبير (الحرف أو الرقم أو المد).
  final String main;
  final String? sub;
  final String audio;
  final String? wordAudio;
  final String? emoji;
}

/// شاشة المستوى: عناصره واحد واحد، كل عنصر بيتسمع بضغطة، ولما الطفل يسمع
/// كلهم بيقدر يعلّم المستوى إنه خلص.
class LevelScreen extends ConsumerStatefulWidget {
  const LevelScreen({super.key, required this.level});

  final Level level;

  @override
  ConsumerState<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends ConsumerState<LevelScreen> {
  final Set<String> _heard = <String>{};
  bool _saving = false;

  List<_LevelItem> get _items => switch (widget.level.kind) {
        LevelKind.letters => <_LevelItem>[
            for (final ArabicLetter letter in arabicLetters)
              if (widget.level.letters.contains(letter.id))
                _LevelItem(
                  key: 'l${letter.id}',
                  main: letter.letter,
                  sub: '${letter.name} · ${letter.word}',
                  audio: letter.audio,
                  wordAudio: letter.wordAudio,
                  emoji: letter.emoji,
                ),
          ],
        LevelKind.madd => <_LevelItem>[
            for (final MaddItem madd in maddItems)
              if (widget.level.madd.contains(madd.id))
                _LevelItem(
                  key: 'm${madd.id}',
                  main: madd.forms.join(' · '),
                  sub: 'حرف ${madd.letter}',
                  audio: madd.audio,
                ),
          ],
        LevelKind.numbers => <_LevelItem>[
            for (final ArabicNumber number in arabicNumbers)
              if (widget.level.numbers.contains(number.value))
                _LevelItem(
                  key: 'n${number.value}',
                  main: arabicNumber(number.value),
                  sub: number.word,
                  audio: number.audio,
                ),
          ],
      };

  void _hear(_LevelItem item) {
    ref.read(clipAudioProvider).play(item.audio);
    setState(() => _heard.add(item.key));
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    ref.read(clipAudioProvider).play('celebrate/celebrate-01');
    await ref.read(journeyProgressProvider.notifier).complete(widget.level.id);
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final List<_LevelItem> items = _items;
    final int heard = items.where((_LevelItem i) => _heard.contains(i.key)).length;
    final bool allHeard = heard == items.length;
    final double ratio = items.isEmpty ? 0 : heard / items.length;
    final int columns = context.isCompact ? 2 : 3;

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
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Color(widget.level.color),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.ink, width: 2.5),
                        ),
                        child: Text(
                          widget.level.emoji,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              widget.level.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            Text(
                              widget.level.activity,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0x9914224A),
                              ),
                            ),
                          ],
                        ),
                      ),
                      BrutalBackButton(
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  BrutalCard(
                    color: AppColors.cream,
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: <Widget>[
                        Text(
                          'سمعت ${arabicNumber(heard)} من ${arabicNumber(items.length)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: double.infinity,
                            height: 12,
                            decoration: BoxDecoration(
                              color: AppColors.paper,
                              border:
                                  Border.all(color: AppColors.ink, width: 2.5),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: FractionallySizedBox(
                              alignment: AlignmentDirectional.centerStart,
                              widthFactor: ratio.clamp(0.0, 1.0),
                              child: Container(color: AppColors.bubble),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.02,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      final _LevelItem item = items[index];
                      final bool done = _heard.contains(item.key);
                      return BrutalButton(
                        onPressed: () => _hear(item),
                        color: done ? AppColors.paper : Color(widget.level.color),
                        radius: 18,
                        padding: const EdgeInsets.all(8),
                        child: Stack(
                          children: <Widget>[
                            Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    item.main,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 40,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.ink,
                                      height: 1.1,
                                    ),
                                  ),
                                  if (item.sub != null) ...<Widget>[
                                    const SizedBox(height: 2),
                                    Text(
                                      item.sub!,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xCC14224A),
                                      ),
                                    ),
                                  ],
                                  if (item.wordAudio != null) ...<Widget>[
                                    const SizedBox(height: 4),
                                    SpeakerPill(
                                      clip: item.wordAudio!,
                                      label: 'الكلمة',
                                      color: AppColors.paper,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (done)
                              const Positioned(
                                top: 0,
                                left: 0,
                                child: Text('✅', style: TextStyle(fontSize: 14)),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  BrutalButton(
                    onPressed: allHeard && !_saving ? _finish : null,
                    color: allHeard ? AppColors.leaf : AppColors.paper,
                    expand: true,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    enabled: allHeard && !_saving,
                    child: Text(
                      allHeard
                          ? 'خلصت المستوى ⭐'
                          : 'اسمع كل العناصر الأول (${arabicNumber(heard)} من ${arabicNumber(items.length)})',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: allHeard ? Colors.white : const Color(0x9914224A),
                      ),
                    ),
                  ),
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
