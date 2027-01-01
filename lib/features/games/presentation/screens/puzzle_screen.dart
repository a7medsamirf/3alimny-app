import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';
import '../../domain/puzzle_scenes.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/activity_shell.dart';
import '../widgets/game_icons.dart';

/// البازل: صورة مقسومة قطع، والطفل بيدوس على قطعتين عشان يبدلهم، والقطعة
/// اللي توصل مكانها بتتقفل. ٤ جولات (٢×٢ ثم ٣×٢) بأربع صور مرسومة فيكتور.
class PuzzleScreen extends ConsumerStatefulWidget {
  const PuzzleScreen({super.key, this.seed});

  final int? seed;

  @override
  ConsumerState<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends ConsumerState<PuzzleScreen> {
  /// (أعمدة، صفوف) لكل جولة.
  static const List<List<int>> _rounds = <List<int>>[
    <int>[2, 2],
    <int>[2, 2],
    <int>[3, 2],
    <int>[3, 2],
  ];

  late final Random _rnd = Random(widget.seed);
  int _round = 0;
  late List<int> _order = _shuffled(_cols * _rows);
  final Set<int> _locked = <int>{};
  int? _selected;
  bool _solved = false;
  bool _finished = false;

  int get _cols => _rounds[_round][0];

  int get _rows => _rounds[_round][1];

  PuzzleScene get _scene => puzzleScenes[_round % puzzleScenes.length];

  /// ترتيب مبدئي: مفيش قطعة في مكانها، ومش انعكاس/دوران للّوحة — لأن
  /// الصور فيها تماثل، فانعكاس بسيط بيبان كأن الصورة متحلّة من الأول.
  List<int> _shuffled(int total) {
    final List<int> identity = List<int>.generate(total, (int i) => i);
    final List<List<int>> symmetries = <List<int>>[
      identity,
      List<int>.generate(total, _mirrorCols),
      List<int>.generate(total, _mirrorRows),
      List<int>.generate(total, _rotate180),
    ];
    List<int> order = identity;
    for (int tries = 0; tries < 200; tries++) {
      order = List<int>.generate(total, (int i) => i)..shuffle(_rnd);
      bool looksSolved = false;
      for (final List<int> sym in symmetries) {
        if (_sameOrder(order, sym)) {
          looksSolved = true;
          break;
        }
      }
      if (!looksSolved) break;
    }
    return order;
  }

  int _mirrorCols(int cell) =>
      (cell ~/ _cols) * _cols + (_cols - 1 - cell % _cols);

  int _mirrorRows(int cell) =>
      (_rows - 1 - cell ~/ _cols) * _cols + cell % _cols;

  int _rotate180(int cell) => _mirrorRows(_mirrorCols(cell));

  bool _sameOrder(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _tapCell(int cell) {
    if (_finished || _solved || _locked.contains(cell)) return;
    if (_selected == null) {
      ref.read(clipAudioProvider).play('ui/tap');
      setState(() => _selected = cell);
      return;
    }
    if (_selected == cell) {
      setState(() => _selected = null);
      return;
    }

    final int from = _selected!;
    setState(() {
      final int tmp = _order[from];
      _order[from] = _order[cell];
      _order[cell] = tmp;
      _selected = null;
      for (int i = 0; i < _order.length; i++) {
        if (_order[i] == i) _locked.add(i);
      }
    });
    ref.read(clipAudioProvider).play('ui/ok');

    if (_locked.length >= _order.length) _win();
  }

  void _win() {
    setState(() => _solved = true);
    ref.read(clipAudioProvider).play('feedback/praise-${1 + _rnd.nextInt(5)}');
    ref.read(gamesProgressProvider.notifier).addStar();

    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      if (_round + 1 >= _rounds.length) {
        ref.read(gamesProgressProvider.notifier).recordPlay('puzzle');
        ref.read(clipAudioProvider).play('celebrate/celebrate-01');
        setState(() => _finished = true);
        return;
      }
      setState(() {
        _round++;
        _order = _shuffled(_cols * _rows);
        _locked.clear();
        _selected = null;
        _solved = false;
      });
    });
  }

  Widget _cell(int index) {
    final bool selected = _selected == index;
    return GestureDetector(
      onTap: () => _tapCell(index),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? AppColors.sun : const Color(0x5514224A),
            width: selected ? 4 : 1,
          ),
        ),
        child: CustomPaint(
          painter: PuzzlePiecePainter(
            scene: _scene,
            piece: _order[index],
            cols: _cols,
            rows: _rows,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }

  Widget _board(double side) {
    final double cellWidth = side / _cols;
    final double cellHeight = side / _rows;
    return Container(
      width: side,
      height: side,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.ink, width: 3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Stack(
          children: <Widget>[
            for (int i = 0; i < _order.length; i++)
              Positioned(
                left: (i % _cols) * cellWidth,
                top: (i ~/ _cols) * cellHeight,
                width: cellWidth,
                height: cellHeight,
                child: _cell(i),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ActivityShell(
      title: 'البازل',
      icon: gameIcon('puzzle'),
      step: _finished ? _rounds.length : _round + 1,
      total: _rounds.length,
      onBack: () => Navigator.of(context).pop(),
      children: <Widget>[
        if (_finished)
          GameFinishedPanel(
            message: 'كمّلت كل الصور! 🎉',
            onBack: () => Navigator.of(context).pop(),
          )
        else ...<Widget>[
          BrutalCard(
            color: AppColors.cream,
            padding: const EdgeInsets.all(12),
            child: Column(
              children: <Widget>[
                const Text(
                  'دوس على قطعتين عشان تبدلهم لحد ما الصورة تكمل',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xCC14224A),
                  ),
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final double side = min(constraints.maxWidth, 300);
                    return Center(child: _board(side));
                  },
                ),
              ],
            ),
          ),
          if (_solved) ...<Widget>[
            const SizedBox(height: 12),
            const Center(
              child: Pill(
                text: 'الصورة كملت! ⭐',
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
