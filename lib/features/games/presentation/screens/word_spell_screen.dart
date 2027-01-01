import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../arabic_learning/domain/arabic_content.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/activity_shell.dart';
import '../widgets/game_icons.dart';

/// لعبة كلمة واحدة من كلمتين:
/// - «رتّب الكلمة»: حروف الكلمة مبعترة والطفل يرتبها بالترتيب.
/// - «هجّي الكلمة»: نفس الترتيب بس مع حروف زيادة من الأبجدية تشوّش.
class WordSpellScreen extends ConsumerStatefulWidget {
  const WordSpellScreen({super.key, required this.spell, this.seed});

  final bool spell;
  final int? seed;

  @override
  ConsumerState<WordSpellScreen> createState() => _WordSpellScreenState();
}

class _WordSpellScreenState extends ConsumerState<WordSpellScreen> {
  static const int _rounds = 4;

  late final Random _rnd = Random(widget.seed);
  late final List<ArabicLetter> _items = _pickItems();
  int _index = 0;
  int _filled = 0;
  late List<String> _tiles = _buildTiles();
  String? _wrong;
  bool _flash = false;
  bool _finished = false;

  List<ArabicLetter> _pickItems() {
    final List<ArabicLetter> pool = arabicLetters.where((ArabicLetter l) {
      final String word = stripArabicDiacritics(l.word);
      return word.length >= 2 && word.length <= 5;
    }).toList()..shuffle(_rnd);
    return pool.take(_rounds).toList();
  }

  ArabicLetter get _item => _items[_index];

  List<String> get _target => arabicLettersOf(_item.word);

  List<String> _buildTiles() {
    final List<String> tiles = List<String>.of(_target);
    if (widget.spell) {
      for (int i = 0; i < 3; i++) {
        final ArabicLetter extra =
            arabicLetters[_rnd.nextInt(arabicLetters.length)];
        tiles.add(extra.letter);
      }
    }
    return tiles..shuffle(_rnd);
  }

  void _tapTile(int index) {
    if (_flash || _finished) return;
    final String tile = _tiles[index];
    final ClipAudioService audio = ref.read(clipAudioProvider);
    if (tile != _target[_filled]) {
      audio.play('feedback/wrong-1');
      setState(() => _wrong = '$index-$tile');
      Future<void>.delayed(const Duration(milliseconds: 450), () {
        if (mounted) setState(() => _wrong = null);
      });
      return;
    }

    audio.play('ui/tap');
    setState(() {
      _tiles.removeAt(index);
      _filled++;
    });
    if (_filled < _target.length) return;

    setState(() => _flash = true);
    ref.read(clipAudioProvider).play('feedback/praise-1');
    ref.read(gamesProgressProvider.notifier).addStar();
    Future<void>.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      if (_index + 1 >= _items.length) {
        ref
            .read(gamesProgressProvider.notifier)
            .recordPlay(widget.spell ? 'spell' : 'word');
        ref.read(clipAudioProvider).play('celebrate/celebrate-01');
        setState(() => _finished = true);
        return;
      }
      setState(() {
        _index++;
        _filled = 0;
        _tiles = _buildTiles();
        _flash = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final String title = widget.spell ? 'هجّي الكلمة' : 'رتّب الكلمة';
    return ActivityShell(
      title: title,
      icon: gameIcon(widget.spell ? 'spell' : 'word'),
      step: _finished ? _items.length : _index + 1,
      total: _items.length,
      onBack: () => Navigator.of(context).pop(),
      children: <Widget>[
        if (_finished)
          GameFinishedPanel(
            message: widget.spell ? 'هجّيت الكلمات! 🎉' : 'رتّبت الكلمات! 🎉',
            onBack: () => Navigator.of(context).pop(),
          )
        else ...<Widget>[
          Expanded(
            flex: 3,
            child: BrutalCard(
              color: AppColors.cream,
              padding: const EdgeInsets.all(12),
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(
                          _item.emoji,
                          style: const TextStyle(fontSize: 96),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.spell
                        ? 'هجّي كلمة ${_item.word}'
                        : 'رتّب حروف كلمة ${_item.word}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SpeakerPill(clip: _item.wordAudio, label: 'اسمع الكلمة'),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      for (int i = 0; i < _target.length; i++)
                        Container(
                          width: 40,
                          height: 46,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: i < _filled
                                ? AppColors.leaf
                                : AppColors.paper,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.ink, width: 3),
                          ),
                          child: Text(
                            i < _filled ? _target[i] : '',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: i < _filled ? Colors.white : AppColors.ink,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _filled == 0
                        ? 'لسه ما حطّيتش حروف'
                        : 'حطّيت ${arabicNumber(_filled)} من '
                              '${arabicNumber(_target.length)} حروف',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0x9914224A),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            flex: 2,
            child: Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (int i = 0; i < _tiles.length; i++)
                    SizedBox(
                      width: 66,
                      height: 66,
                      child: BrutalButton(
                        onPressed: () => _tapTile(i),
                        color: _wrong == '$i-${_tiles[i]}'
                            ? AppColors.bubble
                            : AppColors.paper,
                        radius: 14,
                        padding: EdgeInsets.zero,
                        child: Center(
                          child: Text(
                            _tiles[i],
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
