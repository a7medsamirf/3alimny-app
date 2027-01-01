import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../home/presentation/widgets/home_illustrations.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/memory_card_art.dart';

const Color _kMemBg = Color(0xFFFFFDF5);

/// لعبة الذاكرة الجديدة بأسلوب Neo-Brutalism:
/// - ترويسة علّمني مع رصيد النجوم وزر الرجوع.
/// - شريط حالة واحد: إعادة اللعب | أزواج | حركات.
/// - شبكة ٣×٤ (١٢ بطاقة = ٦ أزواج) مع أنيميشن قلب ثلاثي الأبعاد (3D Flip).
/// - بانر تحفيزي أصفر في الأسفل.
class MemoryGameScreen extends ConsumerStatefulWidget {
  const MemoryGameScreen({
    super.key,
    this.seed,
    this.demoReveal = false,
  });

  final int? seed;

  /// للعرض/الاختبارات البصرية فقط: يكشف زوجين لبيان شكل البطاقات المكشوفة.
  final bool demoReveal;

  @override
  ConsumerState<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends ConsumerState<MemoryGameScreen> {
  late List<MemoryPairItem> _cards = _buildCards();
  final Set<int> _open = <int>{};
  final Set<int> _done = <int>{};
  int _moves = 0;
  bool _busy = false;
  bool _finished = false;
  ClipAudioService? _audio;

  List<MemoryPairItem> _buildCards() {
    final Random rnd = Random(widget.seed);
    final List<MemoryPairItem> deck = <MemoryPairItem>[
      ...kMemoryPairs,
      ...kMemoryPairs,
    ];
    for (int i = deck.length - 1; i > 0; i--) {
      final int j = rnd.nextInt(i + 1);
      final MemoryPairItem tmp = deck[i];
      deck[i] = deck[j];
      deck[j] = tmp;
    }
    return deck;
  }

  @override
  void initState() {
    super.initState();
    _audio = ref.read(clipAudioProvider);
    if (widget.demoReveal) {
      for (int i = 0; i < _cards.length; i++) {
        if (_cards[i].id == 'apple' || _cards[i].id == 'fish') {
          _done.add(i);
        }
      }
      _moves = 2;
    }
  }

  @override
  void dispose() {
    _audio?.stop();
    super.dispose();
  }

  void _tap(int index) {
    if (_busy || _done.contains(index) || _open.contains(index)) return;
    setState(() {
      _open.add(index);
      _moves++;
    });
    _audio?.play('ui/tap');

    if (_open.length == 2) {
      final List<int> pair = _open.toList();
      if (_cards[pair[0]].id == _cards[pair[1]].id) {
        setState(() {
          _done.addAll(pair);
          _open.clear();
        });
        _audio?.play('feedback/praise-1');
        ref.read(gamesProgressProvider.notifier).addStar();
        if (_done.length == _cards.length) {
          ref.read(gamesProgressProvider.notifier).recordPlay('memory');
          setState(() => _finished = true);
        }
      } else {
        _busy = true;
        Future<void>.delayed(const Duration(milliseconds: 750), () {
          if (!mounted) return;
          setState(() {
            _open.clear();
            _busy = false;
          });
        });
      }
    }
  }

  void _restart() {
    setState(() {
      _open.clear();
      _done.clear();
      _moves = 0;
      _busy = false;
      _finished = false;
      _cards = _buildCards();
    });
  }

  @override
  Widget build(BuildContext context) {
    final int stars = ref.watch(gamesProgressProvider).stars;
    final int matchedPairs = _done.length ~/ 2;
    final int totalPairs = kMemoryPairs.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _kMemBg,
        body: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              context.horizontalPadding,
              8,
              context.horizontalPadding,
              10,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // الترويسة: ع علّمني + شارة النجوم يمينًا، رجوع يسارًا.
                    Row(
                      children: <Widget>[
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD233),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: kMemInk, width: 2.5),
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: kMemInk,
                                offset: Offset(2, 2),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: const Text(
                            'ع',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: kMemInk,
                              height: 1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        const Text(
                          'علّمني',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: kMemInk,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD233),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: kMemInk, width: 2.4),
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: kMemInk,
                                offset: Offset(2, 2),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                arabicNumber(stars),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: kMemInk,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(width: 3),
                              const Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: kMemInk,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: kMemInk, width: 2.4),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: kMemInk,
                                  offset: Offset(2, 2),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  Icons.arrow_back_rounded,
                                  size: 16,
                                  color: kMemInk,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'رجوع',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: kMemInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // العنوان: أيقونة البطاقة + «لعبة الذاكرة».
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        MemoryTitleBadge(size: 38),
                        SizedBox(width: 6),
                        Text(
                          'لعبة الذاكرة',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            color: kMemInk,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // شريط الإحصائيات والتحكم الواحد.
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: kMemInk, width: 2.6),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: kMemInk,
                            offset: Offset(3, 3),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Row(
                        children: <Widget>[
                          // إعادة اللعب (يمين - أصفر).
                          Expanded(
                            child: GestureDetector(
                              onTap: _restart,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                  horizontal: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD233),
                                  borderRadius: BorderRadius.circular(11),
                                  border: Border.all(color: kMemInk, width: 2),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Icon(
                                      Icons.refresh_rounded,
                                      size: 14,
                                      color: kMemInk,
                                    ),
                                    SizedBox(width: 3),
                                    Flexible(
                                      child: Text(
                                        'إعادة اللعب',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          color: kMemInk,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // أزواج (وسط - وردي مرجاني).
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF6B7A),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(color: kMemInk, width: 2),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: Color(0xFFFFD233),
                                  ),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(
                                      'أزواج: ${arabicNumber(matchedPairs)} / ${arabicNumber(totalPairs)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // حركات (يسار - أزرق سماوي فاتح).
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFCDE7FE),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(color: kMemInk, width: 2),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  const Icon(
                                    Icons.format_list_numbered_rounded,
                                    size: 14,
                                    color: kMemInk,
                                  ),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(
                                      'حركات: ${arabicNumber(_moves)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w900,
                                        color: kMemInk,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // شبكة ٣×٤ تملأ المساحة المتاحة بدون قصّ.
                    Expanded(
                      child: LayoutBuilder(
                        builder: (BuildContext context, BoxConstraints c) {
                          const int cols = 3;
                          const int rows = 4;
                          const double spacing = 10;
                          final double cellW =
                              (c.maxWidth - spacing * (cols - 1)) / cols;
                          final double cellH =
                              (c.maxHeight - spacing * (rows - 1)) / rows;
                          final double ratio =
                              (cellW / max(1.0, cellH)).clamp(0.68, 1.35);

                          return GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            clipBehavior: Clip.none,
                            itemCount: _cards.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              crossAxisSpacing: spacing,
                              mainAxisSpacing: spacing,
                              childAspectRatio: ratio,
                            ),
                            itemBuilder: (BuildContext context, int i) {
                              final bool revealed =
                                  _open.contains(i) || _done.contains(i);
                              final bool matched = _done.contains(i);
                              return _FlipMemoryCard(
                                item: _cards[i],
                                revealed: revealed,
                                matched: matched,
                                onTap: () => _tap(i),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    // بانر تحفيزي أصفر في الأسفل (أو تهنئة عند الفوز).
                    GestureDetector(
                      onTap: _finished ? _restart : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 14,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD233),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: kMemInk, width: 2.8),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: kMemInk,
                              offset: Offset(3, 3),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              _finished
                                  ? Icons.emoji_events_rounded
                                  : Icons.auto_awesome_rounded,
                              size: 19,
                              color: kMemInk,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              _finished
                                  ? 'مبروك! لقيت كل الأزواج — العب تاني!'
                                  : 'طابق البطاقات واكسب نجوم!',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                                color: kMemInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// بطاقة ذاكرة بأنيميشن قلب ثلاثي الأبعاد (3D Flip) وأسلوب Neo-Brutalism.
class _FlipMemoryCard extends StatefulWidget {
  const _FlipMemoryCard({
    required this.item,
    required this.revealed,
    required this.matched,
    required this.onTap,
  });

  final MemoryPairItem item;
  final bool revealed;
  final bool matched;
  final VoidCallback onTap;

  @override
  State<_FlipMemoryCard> createState() => _FlipMemoryCardState();
}

class _FlipMemoryCardState extends State<_FlipMemoryCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final Offset pressShift = _pressed ? const Offset(2.5, 2.5) : Offset.zero;
    final Offset shadowShift =
        _pressed ? const Offset(1, 1) : const Offset(3, 3);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        transform: Matrix4.translationValues(pressShift.dx, pressShift.dy, 0),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: widget.revealed ? 1.0 : 0.0),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double value, _) {
            final double angle = value * pi;
            final bool showFace = value >= 0.5;
            final Matrix4 transform = Matrix4.identity()
              ..setEntry(3, 2, 0.0014)
              ..rotateY(angle);

            return Transform(
              alignment: Alignment.center,
              transform: transform,
              child: showFace
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(pi),
                      child: _buildFace(shadowShift),
                    )
                  : _buildBack(shadowShift),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBack(Offset shadowOffset) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF3B73DB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kMemInk, width: 2.8),
        boxShadow: <BoxShadow>[
          BoxShadow(color: kMemInk, offset: shadowOffset, blurRadius: 0),
        ],
      ),
      child: const Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(top: 10, left: 10, child: CardSparkleDot(size: 11)),
          Positioned(top: 14, right: 12, child: CardSparkleDot(size: 9)),
          Positioned(bottom: 12, right: 12, child: CardSparkleDot(size: 11)),
          Positioned(bottom: 16, left: 14, child: CardSparkleDot(size: 8)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: EdgeInsets.all(6),
              child: OutlinedStickerText(
                text: '؟',
                fontSize: 44,
                strokeWidth: 4.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFace(Offset shadowOffset) {
    final bool lightBg = widget.item.cardColor.computeLuminance() > 0.56;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: widget.item.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kMemInk, width: 2.8),
        boxShadow: <BoxShadow>[
          BoxShadow(color: kMemInk, offset: shadowOffset, blurRadius: 0),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: FittedBox(
                fit: BoxFit.contain,
                child: MemoryFaceArt(id: widget.item.id, size: 54),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            widget.item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
              color: lightBg ? kMemInk : Colors.white,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}
