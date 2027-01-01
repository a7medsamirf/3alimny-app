import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../games/presentation/providers/games_progress_provider.dart';
import '../../../games/presentation/widgets/activity_shell.dart';
import '../../../games/presentation/widgets/game_icons.dart';
import '../../domain/color_item.dart';
import '../../domain/coloring_pages.dart';

/// لوّن: صفحات تلوين مرسومة فيكتور، الطفل بيدوس على المنطقة فتتلوّن باللون
/// المختار. ٣ صفحات، وكل صفحة بتخلص لما كل مناطقها تتلوّن.
class ColoringScreen extends ConsumerStatefulWidget {
  const ColoringScreen({super.key});

  @override
  ConsumerState<ColoringScreen> createState() => _ColoringScreenState();
}

class _ColoringScreenState extends ConsumerState<ColoringScreen> {
  int _pageIndex = 0;
  int _colorIndex = 0;
  bool _eraser = false;
  final Map<String, int> _fills = <String, int>{};
  final Set<int> _celebrated = <int>{};

  ColoringPage get _page => coloringPages[_pageIndex];

  int get _paintedCount {
    int count = 0;
    for (int i = 0; i < _page.regions.length; i++) {
      if (_fills.containsKey('$_pageIndex-$i')) count++;
    }
    return count;
  }

  void _paint(int regionIndex) {
    final String key = '$_pageIndex-$regionIndex';
    final ClipAudioService audio = ref.read(clipAudioProvider);
    setState(() {
      if (_eraser) {
        _fills.remove(key);
      } else {
        _fills[key] = appColors[_colorIndex].hex;
      }
    });
    if (_eraser) {
      audio.play('ui/tap');
      return;
    }
    audio.play(appColors[_colorIndex].audio);
    if (_paintedCount < _page.regions.length) return;
    if (_celebrated.contains(_pageIndex)) return;
    _celebrated.add(_pageIndex);
    ref.read(gamesProgressProvider.notifier).addStar();
    audio.play('feedback/praise-1');
    if (_celebrated.length >= coloringPages.length) {
      ref.read(gamesProgressProvider.notifier).recordPlay('color');
      audio.play('celebrate/celebrate-01');
    }
  }

  void _tapBoard(Offset local, double side) {
    final Offset point = Offset(local.dx * 200 / side, local.dy * 200 / side);
    for (int i = _page.regions.length - 1; i >= 0; i--) {
      if (_page.regions[i].path.contains(point)) {
        _paint(i);
        return;
      }
    }
  }

  Widget _swatch(int i) {
    final bool selected = _colorIndex == i && !_eraser;
    return GestureDetector(
      onTap: () => setState(() {
        _colorIndex = i;
        _eraser = false;
        ref.read(clipAudioProvider).play(appColors[i].audio);
      }),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Color(appColors[i].hex),
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.ink : const Color(0x5514224A),
            width: selected ? 4 : 2,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ActivityShell(
      title: 'لوّن ${_page.name}',
      icon: gameIcon('color'),
      step: _pageIndex + 1,
      total: coloringPages.length,
      onBack: () => Navigator.of(context).pop(),
      children: <Widget>[
        Text(
          _paintedCount == 0
              ? 'اختار لون ودوس على أي جزء في الرسمة'
              : 'لوّنت ${arabicNumber(_paintedCount)} من '
                  '${arabicNumber(_page.regions.length)} أجزاء',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            color: Color(0x9914224A),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final double side = math.min(c.maxWidth, c.maxHeight);
              return Center(
                child: SizedBox(
                  width: side,
                  height: side,
                  child: BrutalCard(
                    padding: EdgeInsets.zero,
                    radius: 18,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: GestureDetector(
                        onTapDown: (TapDownDetails details) =>
                            _tapBoard(details.localPosition, side),
                        child: CustomPaint(
                          painter: _ColoringPainter(
                            page: _page,
                            fills: _fills,
                            pageIndex: _pageIndex,
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int row = 0; row < 2; row++)
              Padding(
                padding: EdgeInsets.only(top: row == 0 ? 0 : 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (
                      int i = row * 6;
                      i < math.min(appColors.length, row * 6 + 6);
                      i++
                    )
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: _swatch(i),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                GestureDetector(
                  onTap: () => setState(() => _eraser = !_eraser),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _eraser ? AppColors.sun : AppColors.paper,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.ink, width: 2.5),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.cleaning_services_rounded,
                          size: 16,
                          color: AppColors.ink,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'مسح',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                BrutalButton(
                  onPressed: () => setState(() {
                    _pageIndex = (_pageIndex + 1) % coloringPages.length;
                    _eraser = false;
                  }),
                  color: AppColors.aqua,
                  child: const Text(
                    'صفحة تانية',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// بيرسم صفحة التلوين: كل منطقة بلونها (أو أبيض)، وحدود كحلية فوقها.
class _ColoringPainter extends CustomPainter {
  const _ColoringPainter({
    required this.page,
    required this.fills,
    required this.pageIndex,
  });

  final ColoringPage page;
  final Map<String, int> fills;
  final int pageIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final double side = math.min(size.width, size.height);
    canvas.save();
    canvas.scale(side / 200, side / 200);
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < page.regions.length; i++) {
      final ColorRegion region = page.regions[i];
      final int? fill = fills['$pageIndex-$i'];
      canvas.drawPath(
        region.path,
        Paint()
          ..color = fill == null ? Colors.white : Color(fill)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(region.path, stroke);
    }
    for (final Path line in page.lines) {
      canvas.drawPath(line, stroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ColoringPainter oldDelegate) =>
      oldDelegate.pageIndex != pageIndex ||
      oldDelegate.fills.length != fills.length ||
      oldDelegate.fills.toString() != fills.toString();
}
