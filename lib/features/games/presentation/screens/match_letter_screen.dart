import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../arabic_learning/domain/arabic_content.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/activity_shell.dart';
import '../widgets/card_rows.dart';
import '../widgets/game_icons.dart';

/// وصّل الحرف بالصورة: ٣ حروف و٣ صور في كل لوحة، الطفل يدوس على الحرف
/// وبعدين على صورته.
class MatchLetterScreen extends ConsumerStatefulWidget {
  const MatchLetterScreen({super.key, this.seed});

  final int? seed;

  @override
  ConsumerState<MatchLetterScreen> createState() => _MatchLetterScreenState();
}

class _MatchLetterScreenState extends ConsumerState<MatchLetterScreen> {
  static const int _perBoard = 3;

  late final Random _rnd = Random(widget.seed);
  late final List<List<ArabicLetter>> _boards = _buildBoards();
  late List<ArabicLetter> _pictures = _shuffledPictures(0);
  int _board = 0;
  int? _picked;
  final Set<int> _matched = <int>{};
  int? _wrongId;
  bool _finished = false;

  List<List<ArabicLetter>> _buildBoards() {
    final List<ArabicLetter> pool = List<ArabicLetter>.of(arabicLetters)
      ..shuffle(_rnd);
    return <List<ArabicLetter>>[
      for (int i = 0; i + _perBoard <= pool.length && i < 6; i += _perBoard)
        pool.sublist(i, i + _perBoard),
    ];
  }

  /// صور اللوحة بترتيب عشوائي، بس مش عمود تحت عمود: مفيش حرف بيقف فوق
  /// صورته، عشان مايبقاش فيه إجابة مجانية.
  List<ArabicLetter> _shuffledPictures(int board) {
    final List<ArabicLetter> letters = _boards[board];
    final List<ArabicLetter> pictures = List<ArabicLetter>.of(letters);
    for (int attempt = 0; attempt < 40; attempt++) {
      pictures.shuffle(_rnd);
      bool clash = false;
      for (int i = 0; i < letters.length; i++) {
        if (pictures[i].id == letters[i].id) {
          clash = true;
          break;
        }
      }
      if (!clash) return pictures;
    }
    return pictures;
  }

  void _tapLetter(ArabicLetter letter) {
    if (_finished || _matched.contains(letter.id)) return;
    ref.read(clipAudioProvider).play(letter.audio);
    setState(() => _picked = letter.id);
  }

  void _tapPicture(ArabicLetter letter) {
    if (_finished || _matched.contains(letter.id)) return;
    if (_picked == null) return;
    final ClipAudioService audio = ref.read(clipAudioProvider);
    if (_picked != letter.id) {
      audio.play('feedback/wrong-1');
      setState(() => _wrongId = letter.id);
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _wrongId = null);
      });
      return;
    }

    audio.play('feedback/praise-1');
    ref.read(gamesProgressProvider.notifier).addStar();
    setState(() {
      _matched.add(letter.id);
      _picked = null;
    });
    if (_matched.length < _boards[_board].length) return;

    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      if (_board + 1 >= _boards.length) {
        ref.read(gamesProgressProvider.notifier).recordPlay('match');
        ref.read(clipAudioProvider).play('celebrate/celebrate-01');
        setState(() => _finished = true);
        return;
      }
      setState(() {
        _board++;
        _pictures = _shuffledPictures(_board);
        _matched.clear();
      });
    });
  }

  Widget _letterTile(ArabicLetter letter) {
    final bool done = _matched.contains(letter.id);
    final bool picked = _picked == letter.id;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: BrutalButton(
        onPressed: () => _tapLetter(letter),
        color: done
            ? AppColors.leaf
            : (picked ? AppColors.sun : AppColors.paper),
        radius: 16,
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Center(
          child: Text(
            letter.letter,
            style: TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.w900,
              color: done ? Colors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }

  Widget _pictureTile(ArabicLetter letter) {
    final bool done = _matched.contains(letter.id);
    final bool wrong = _wrongId == letter.id;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: BrutalButton(
        onPressed: () => _tapPicture(letter),
        color: done
            ? AppColors.leaf
            : (wrong ? AppColors.bubble : AppColors.paper),
        radius: 16,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Expanded(
              child: FittedBox(
                fit: BoxFit.contain,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    letter.emoji,
                    style: const TextStyle(fontSize: 56),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                letter.word,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: done ? Colors.white : AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<ArabicLetter> letters = _boards[_board];
    return ActivityShell(
      title: 'وصّل الحرف بالصورة',
      icon: gameIcon('match'),
      step: _finished ? _boards.length : _board + 1,
      total: _boards.length,
      onBack: () => Navigator.of(context).pop(),
      children: <Widget>[
        if (_finished)
          GameFinishedPanel(
            message: 'وصّلت كل الحروف بصورها! 🎉',
            onBack: () => Navigator.of(context).pop(),
          )
        else ...<Widget>[
          const Text(
            'دوس على الحرف وبعدين على صورته',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Color(0xB314224A),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: CardRows(
              gap: 10,
              rows: <List<Widget>>[
                <Widget>[
                  for (final ArabicLetter letter in letters)
                    _letterTile(letter),
                ],
                <Widget>[
                  for (final ArabicLetter letter in _pictures)
                    _pictureTile(letter),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
