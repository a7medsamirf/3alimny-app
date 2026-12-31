import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/responsive.dart';
import '../../../../core/domain/difficulty_config.dart';
import '../../../child_profile/presentation/providers/child_profile_provider.dart';
import '../../domain/memory_game_config.dart';

/// لعبة مطابقة البطاقات.
///
/// عدد البطاقات وسرعة القلب تتبعان مستوى الصعوبة: 4 بطاقات (سهل)،
/// 8 (متوسط)، 12 (صعب)، مع تقليل زمن القلب تدريجيًا. تغيير الصعوبة من
/// الشاشة الرئيسية أو من الإعدادات يبدأ جولة جديدة فورًا.
class MemoryMatchScreen extends ConsumerStatefulWidget {
  const MemoryMatchScreen({super.key});

  @override
  ConsumerState<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

/// بطاقة واحدة في اللعبة.
class _MemoryTile {
  _MemoryTile({required this.emoji});

  final String emoji;
  bool isFaceUp = false;
  bool isMatched = false;
}

class _MemoryMatchScreenState extends ConsumerState<MemoryMatchScreen> {
  static const List<String> _emojiPool = <String>[
    '🐶', '🐱', '🦊', '🐼', '🦁', '🐸',
    '🐵', '🦄', '🐙', '🐝', '🦋', '🐳',
  ];

  final Random _random = Random();
  final List<_MemoryTile> _tiles = <_MemoryTile>[];
  MemoryGameConfig _config = const MemoryGameConfig(
    pairs: 2,
    flipBackDelay: Duration(milliseconds: 900),
  );
  int? _firstIndex;
  int _moves = 0;
  bool _busy = false;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _config = MemoryGameConfig.fromDifficulty(
      ref.read(difficultyConfigProvider),
    );
    _deal();
  }

  /// توزيع البطاقات من جديد.
  void _deal() {
    final List<String> chosen =
        _emojiPool.take(_config.pairs).toList(growable: false);
    final List<_MemoryTile> deck = <_MemoryTile>[
      for (final String emoji in chosen) ...<_MemoryTile>[
        _MemoryTile(emoji: emoji),
        _MemoryTile(emoji: emoji),
      ],
    ]..shuffle(_random);

    setState(() {
      _tiles
        ..clear()
        ..addAll(deck);
      _firstIndex = null;
      _moves = 0;
      _busy = false;
      _completed = false;
    });
  }

  /// معالجة لمس بطاقة.
  Future<void> _onTileTap(int index) async {
    if (_busy || _completed) return;
    final _MemoryTile tile = _tiles[index];
    if (tile.isMatched || tile.isFaceUp) return;

    setState(() => tile.isFaceUp = true);

    final int? firstIndex = _firstIndex;
    if (firstIndex == null) {
      _firstIndex = index;
      return;
    }

    final _MemoryTile first = _tiles[firstIndex];
    if (first.emoji == tile.emoji) {
      setState(() {
        first.isMatched = true;
        tile.isMatched = true;
        _firstIndex = null;
        _moves++;
      });
      if (_tiles.every((_MemoryTile t) => t.isMatched)) {
        setState(() => _completed = true);
        _celebrate();
      }
      return;
    }

    // غير متطابقتين: نتركهما ظاهرتين قليلًا ثم نقلبهما.
    setState(() {
      _busy = true;
      _moves++;
    });
    await Future<void>.delayed(_config.flipBackDelay);
    if (!mounted) return;
    setState(() {
      first.isFaceUp = false;
      tile.isFaceUp = false;
      _firstIndex = null;
      _busy = false;
    });
  }

  void _celebrate() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('أحسنت! أنهيت الجولة في $_moves محاولة 🎉'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // إعادة التوزيع تلقائيًا عند تغيّر الصعوبة.
    ref.listen<DifficultyConfig>(difficultyConfigProvider,
        (DifficultyConfig? previous, DifficultyConfig next) {
      final MemoryGameConfig newConfig =
          MemoryGameConfig.fromDifficulty(next);
      if (newConfig.pairs != _config.pairs) {
        _config = newConfig;
        _deal();
      } else {
        _config = newConfig;
      }
    });

    final ThemeData theme = Theme.of(context);
    final int columns = _tiles.length <= 4
        ? 2
        : (context.isCompact ? 3 : 4);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ألعاب تفاعلية'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: Center(
              child: Chip(
                label: Text('البطاقات: ${_tiles.length}'),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
          IconButton(
            onPressed: _deal,
            tooltip: 'جولة جديدة',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: context.horizontalPadding,
          vertical: 8,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  _completed
                      ? '🎉 أكملت كل الأزواج في $_moves محاولة'
                      : 'اقلب بطاقتين متشابهتين. المحاولات: $_moves',
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _tiles.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    final _MemoryTile tile = _tiles[index];
                    return _TileView(
                      tile: tile,
                      onTap: () => _onTileTap(index),
                    );
                  },
                ),
                const SizedBox(height: 20),
                if (_completed)
                  FilledButton.icon(
                    onPressed: _deal,
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('العب مرة أخرى'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// شكل البطاقة: مغلقة أو مقلوبة.
class _TileView extends StatelessWidget {
  const _TileView({required this.tile, required this.onTap});

  final _MemoryTile tile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool revealed = tile.isFaceUp || tile.isMatched;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: revealed
            ? (tile.isMatched
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.surface)
            : theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: tile.isMatched
              ? theme.colorScheme.primary
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Center(
          child: revealed
              ? Text(tile.emoji, style: const TextStyle(fontSize: 40))
              : Icon(
                  Icons.question_mark_rounded,
                  size: 34,
                  color: theme.colorScheme.onPrimary,
                ),
        ),
      ),
    );
  }
}
