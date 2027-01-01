import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/responsive.dart';
import '../../domain/game_catalog.dart';
import '../../domain/game_questions.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/games_illustrations.dart';
import '../widgets/neo_brutal_game_card.dart';
import '../widgets/quiz_shell.dart';
import 'memory_game_screen.dart';

/// خلفية شاشة الألعاب: كريمي فاتح `#FFFDF5`.
const Color _kGamesBg = Color(0xFFFFFDF5);

/// شاشة الألعاب بأسلوب Neo-Brutalism نظيف ومقسّم:
/// Models (`game_catalog.dart`) + Reusable Widget (`NeoBrutalGameCard`) + Screen (`GamesHubScreen`).
class GamesHubScreen extends ConsumerStatefulWidget {
  const GamesHubScreen({super.key});

  @override
  ConsumerState<GamesHubScreen> createState() => _GamesHubScreenState();
}

class _GamesHubScreenState extends ConsumerState<GamesHubScreen> {
  String _selectedCategory = 'all';

  List<GameInfo> get _visibleGames => _selectedCategory == 'all'
      ? gameCatalog
      : gameCatalog
          .where((GameInfo g) => g.category == _selectedCategory)
          .toList(growable: false);

  void _selectCategory(String key) {
    if (_selectedCategory == key) return;
    setState(() => _selectedCategory = key);
  }

  void _openGame(GameInfo game) {
    if (!game.isReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: kNeoInk,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Text(
            '${game.name} قريباً — جرّب لعبة تانية!',
            style: const TextStyle(
              fontFamily: 'AppUI',
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final Widget? screen = switch (game.key) {
      'memory' => const MemoryGameScreen(),
      'odd' => const QuizGameScreen(
          gameKey: 'odd',
          title: 'اكتشف المختلف',
          emoji: '🔍',
          builder: buildOdd,
          totalRounds: 6,
        ),
      'moreless' => const QuizGameScreen(
          gameKey: 'moreless',
          title: 'مين أكتر؟',
          emoji: '⚖️',
          builder: buildMoreLess,
        ),
      'seq' => const QuizGameScreen(
          gameKey: 'seq',
          title: 'الأرقام الناقصة',
          emoji: '🪜',
          builder: buildSeq,
        ),
      'add' => const QuizGameScreen(
          gameKey: 'add',
          title: 'اجمع',
          emoji: '➕',
          builder: buildAdd,
        ),
      'first' => const QuizGameScreen(
          gameKey: 'first',
          title: 'الحرف الأول',
          emoji: '🖼️',
          builder: buildFirst,
        ),
      'findcolor' => const QuizGameScreen(
          gameKey: 'findcolor',
          title: 'لاقي اللون',
          emoji: '🎨',
          builder: buildFindColor,
        ),
      'patterns' => const QuizGameScreen(
          gameKey: 'patterns',
          title: 'إكمال الأنماط',
          emoji: '🔁',
          builder: buildPatterns,
        ),
      'missing' => const QuizGameScreen(
          gameKey: 'missing',
          title: 'إيه الناقص؟',
          emoji: '❓',
          builder: buildMissing,
        ),
      _ => null,
    };

    if (screen == null) return;
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 260),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, _, _) => screen,
        transitionsBuilder: (_, Animation<double> anim, _, Widget child) {
          final Animation<double> curved =
              CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final GamesProgress progress = ref.watch(gamesProgressProvider);
    final List<GameInfo> visible = _visibleGames;

    final List<GameCategory> filters = <GameCategory>[
      const GameCategory(key: 'all', label: 'الكل', color: 0xFFFFD233),
      ...gameCategories,
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _kGamesBg,
        body: SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  context.horizontalPadding,
                  10,
                  context.horizontalPadding,
                  0,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      // Header: شعار علّمني | شارة النجوم | زر رجوع.
                      _GamesHeader(
                        stars: progress.stars,
                        onBack: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: 12),
                      // عنوان القسم.
                      const Row(
                        children: <Widget>[
                          GamesPuzzleBadge(size: 34),
                          SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'الألعاب',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: kNeoInk,
                                  height: 1.15,
                                ),
                              ),
                              Text(
                                'ألعاب لتنمية المهارات',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0x990F172A),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              // فلاتر أفقية بأزرار Neo-Brutalism دائرية (ListView أفقي).
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    padding: EdgeInsets.symmetric(
                      horizontal: context.horizontalPadding,
                    ),
                    itemCount: filters.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (BuildContext context, int i) {
                      final GameCategory cat = filters[i];
                      return _NeoFilterChip(
                        label: cat.label,
                        icon: _categoryIcon(cat.key),
                        color: Color(cat.color),
                        selected: _selectedCategory == cat.key,
                        onTap: () => _selectCategory(cat.key),
                      );
                    },
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 14)),
              // شبكة الألعاب (عمودين، مسافة 14px).
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  context.horizontalPadding,
                  0,
                  context.horizontalPadding,
                  22,
                ),
                sliver: SliverToBoxAdapter(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeIn,
                    child: GridView.builder(
                      key: ValueKey<String>(_selectedCategory),
                      shrinkWrap: true,
                      clipBehavior: Clip.none,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: visible.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 0.90,
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final GameInfo game = visible[index];
                        final GameCategory? cat = gameCategories
                            .where((GameCategory c) => c.key == game.category)
                            .firstOrNull;
                        final Color cardColor =
                            Color(game.cardColor ?? cat?.color ?? 0xFFFFB020);
                        return NeoBrutalGameCard(
                          title: game.name,
                          subtitle: game.subtitle,
                          backgroundColor: cardColor,
                          imageAsset: game.imageAsset,
                          fallbackEmoji: game.emoji,
                          isComingSoon: !game.isReady,
                          animationIndex: index,
                          onTap: () => _openGame(game),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData? _categoryIcon(String key) => switch (key) {
        'thinking' => Icons.lightbulb_rounded,
        'math' => Icons.calculate_rounded,
        'colors' => Icons.palette_rounded,
        'puzzles' => Icons.extension_rounded,
        'review' => Icons.menu_book_rounded,
        _ => null,
      };
}

/// ترويسة شاشة الألعاب: شعار علّمني + شارة النجوم + زر رجوع.
class _GamesHeader extends StatelessWidget {
  const _GamesHeader({
    required this.stars,
    required this.onBack,
  });

  final int stars;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFFFD233),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kNeoInk, width: 3),
            boxShadow: const <BoxShadow>[
              BoxShadow(color: kNeoInk, offset: Offset(2.5, 2.5), blurRadius: 0),
            ],
          ),
          child: const Text(
            'ع',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: kNeoInk,
              height: 1,
            ),
          ),
        ),
        const SizedBox(width: 9),
        const Text(
          'علّمني',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: kNeoInk,
          ),
        ),
        const Spacer(),
        // شارة النجوم.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFFD233),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: kNeoInk, width: 2.5),
            boxShadow: const <BoxShadow>[
              BoxShadow(color: kNeoInk, offset: Offset(2.5, 2.5), blurRadius: 0),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                arabicNumber(stars),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: kNeoInk,
                  height: 1.1,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.star_rounded, size: 16, color: kNeoInk),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // زر رجوع RTL.
        GestureDetector(
          onTap: onBack,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: kNeoInk, width: 2.5),
              boxShadow: const <BoxShadow>[
                BoxShadow(color: kNeoInk, offset: Offset(2.5, 2.5), blurRadius: 0),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.arrow_back_rounded, size: 16, color: kNeoInk),
                SizedBox(width: 4),
                Text(
                  'رجوع',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: kNeoInk,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// زر فلتر دائري بأسلوب Neo-Brutalism.
class _NeoFilterChip extends StatelessWidget {
  const _NeoFilterChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        transform: Matrix4.translationValues(
          selected ? 1.5 : 0,
          selected ? 1.5 : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: kNeoInk, width: 2.5),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: kNeoInk,
              offset: selected ? const Offset(1, 1) : const Offset(3, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 15, color: kNeoInk),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: kNeoInk,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
