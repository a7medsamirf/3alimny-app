import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../arabic_learning/domain/arabic_content.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/activity_shell.dart';
import '../widgets/game_icons.dart';

/// عنصر واحد للتتبّع: النص اللي بيتكتب + صوته.
class _TraceItem {
  const _TraceItem({required this.text, required this.audio});

  final String text;
  final String audio;
}

/// تتبّع الحرف / اكتب الرقم: الحرف بيظهر كبير باهت، والطفل بيرسم فوقه
/// بصباعه. النجاح بيتقاس بتغطية الحرف نفسه — بنعمل قناع من رسم الحرف
/// وبنشوف كام نقطة منه الصباع عدّى عليها.
class TraceScreen extends ConsumerStatefulWidget {
  const TraceScreen({super.key, required this.numbers, this.seed});

  /// true = أرقام، false = حروف.
  final bool numbers;
  final int? seed;

  @override
  ConsumerState<TraceScreen> createState() => _TraceScreenState();
}

class _TraceScreenState extends ConsumerState<TraceScreen> {
  static const int _rounds = 4;

  late final Random _rnd = Random(widget.seed);
  late final List<_TraceItem> _items = _pickItems();
  int _index = 0;
  final List<List<Offset>> _strokes = <List<Offset>>[];
  List<Offset>? _mask;
  Size _boardSize = Size.zero;
  double _coverage = 0;
  bool _solved = false;
  bool _finished = false;

  List<_TraceItem> _pickItems() {
    if (widget.numbers) {
      final List<ArabicNumber> pool = arabicNumbers
          .where((ArabicNumber n) => n.value >= 1 && n.value <= 9)
          .toList();
      pool.shuffle(_rnd);
      return <_TraceItem>[
        for (final ArabicNumber n in pool.take(_rounds))
          _TraceItem(text: arabicNumber(n.value), audio: n.audio),
      ];
    }
    final List<ArabicLetter> pool = List<ArabicLetter>.of(arabicLetters)
      ..shuffle(_rnd);
    return <_TraceItem>[
      for (final ArabicLetter letter in pool.take(_rounds))
        _TraceItem(text: letter.letter, audio: letter.audio),
    ];
  }

  _TraceItem get _item => _items[_index];

  @override
  void initState() {
    super.initState();
    _playItem();
  }

  void _playItem() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(clipAudioProvider).play(_item.audio);
    });
  }

  /// قناع الحرف: النقط اللي جوه رسم الحرف في مساحة اللوحة.
  Future<List<Offset>> _buildMask(String text, double side) async {
    final int pixels = side.round();
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'AppUI',
          fontSize: side * 0.7,
          fontWeight: FontWeight.w900,
          color: const Color(0xFF000000),
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    )..layout(maxWidth: side);
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    // الحرف بيقعد على السطر فبينزل تحت، فبنرفعه شوية عشان يبان في النص.
    painter.paint(
      canvas,
      Offset(
        (side - painter.width) / 2,
        (side - painter.height) / 2 - side * 0.07,
      ),
    );
    final ui.Image image = await recorder.endRecording().toImage(
      pixels,
      pixels,
    );
    final ByteData? bytes = await image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    image.dispose();
    final List<Offset> points = <Offset>[];
    if (bytes == null) return points;
    const int step = 8;
    for (int y = 0; y < pixels; y += step) {
      for (int x = 0; x < pixels; x += step) {
        final int offset = (y * pixels + x) * 4 + 3;
        if (offset < bytes.lengthInBytes && bytes.getUint8(offset) > 128) {
          points.add(Offset(x.toDouble(), y.toDouble()));
        }
      }
    }
    return points;
  }

  Future<void> _ensureMask(double side) async {
    if (_boardSize == Size(side, side) && _mask != null) return;
    _boardSize = Size(side, side);
    final List<Offset> mask = await _buildMask(_item.text, side);
    if (!mounted) return;
    setState(() => _mask = mask);
  }

  void _start(Offset point) {
    if (_solved || _finished) return;
    setState(() => _strokes.add(<Offset>[point]));
  }

  void _extend(Offset point) {
    if (_solved || _finished || _strokes.isEmpty) return;
    setState(() => _strokes.last.add(point));
  }

  void _finishStroke() {
    if (_solved || _finished) return;
    _evaluate();
  }

  /// نسبة تغطية الحرف بالرسم.
  void _evaluate() {
    final List<Offset>? mask = _mask;
    if (mask == null || mask.isEmpty) return;
    final List<Offset> drawn = <Offset>[
      for (final List<Offset> stroke in _strokes)
        for (int i = 0; i < stroke.length; i += 2) stroke[i],
    ];
    if (drawn.isEmpty) return;
    int hit = 0;
    for (final Offset point in mask) {
      for (final Offset ink in drawn) {
        if ((ink - point).distance <= 16) {
          hit++;
          break;
        }
      }
    }
    final double ratio = hit / mask.length;
    setState(() => _coverage = ratio);
    if (ratio >= 0.55) _win();
  }

  void _clear() {
    if (_solved || _finished) return;
    setState(() {
      _strokes.clear();
      _coverage = 0;
    });
  }

  void _win() {
    if (_solved) return;
    setState(() => _solved = true);
    ref.read(clipAudioProvider).play('feedback/praise-${1 + _rnd.nextInt(5)}');
    ref.read(gamesProgressProvider.notifier).addStar();
    Future<void>.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      if (_index + 1 >= _items.length) {
        ref
            .read(gamesProgressProvider.notifier)
            .recordPlay(widget.numbers ? 'ntrace' : 'trace');
        ref.read(clipAudioProvider).play('celebrate/celebrate-01');
        setState(() => _finished = true);
        return;
      }
      setState(() {
        _index++;
        _strokes.clear();
        _mask = null;
        _boardSize = Size.zero;
        _coverage = 0;
        _solved = false;
      });
      _playItem();
    });
  }

  @override
  Widget build(BuildContext context) {
    final String title = widget.numbers
        ? 'اكتب الرقم'
        : 'تتبّع حرف ${_item.text}';
    return ActivityShell(
      title: title,
      icon: gameIcon(widget.numbers ? 'ntrace' : 'trace'),
      step: _finished ? _items.length : _index + 1,
      total: _items.length,
      onBack: () => Navigator.of(context).pop(),
      children: <Widget>[
        if (_finished)
          GameFinishedPanel(
            message: widget.numbers ? 'كتبت الأرقام! 🎉' : 'كتبت الحروف! 🎉',
            onBack: () => Navigator.of(context).pop(),
          )
        else ...<Widget>[
          Text(
            widget.numbers
                ? 'ارسم الرقم ${_item.text} بصباعك جوه الشكل'
                : 'ارسم حرف ${_item.text} بصباعك جوه الشكل',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Color(0xB314224A),
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double side = constraints.maxWidth.clamp(0.0, 330.0);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _ensureMask(side);
              });
              return Center(child: _board(side));
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: BrutalButton(
                  onPressed: _clear,
                  color: AppColors.paper,
                  child: const Text(
                    'امسح',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BrutalButton(
                  onPressed: _evaluate,
                  color: AppColors.leaf,
                  child: const Text(
                    'خلصت',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: SpeakerPill(
              clip: _item.audio,
              label: widget.numbers ? 'اسمع الرقم' : 'اسمع الحرف',
            ),
          ),
          if (_solved) ...<Widget>[
            const SizedBox(height: 10),
            const Center(
              child: Pill(
                text: 'برافو! ⭐',
                background: AppColors.leaf,
                foreground: Colors.white,
              ),
            ),
          ] else if (_coverage > 0) ...<Widget>[
            const SizedBox(height: 10),
            Center(
              child: Text(
                'غطّيت ${arabicNumber((_coverage * 100).round())}٪ من الشكل',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Color(0x9914224A),
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _board(double side) {
    return SizedBox(
      width: side,
      height: side,
      child: BrutalCard(
        padding: EdgeInsets.zero,
        radius: 18,
        color: AppColors.paper,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Listener(
            onPointerDown: (PointerDownEvent event) =>
                _start(event.localPosition),
            onPointerMove: (PointerMoveEvent event) =>
                _extend(event.localPosition),
            onPointerUp: (PointerUpEvent event) => _finishStroke(),
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: Center(
                    child: Transform.translate(
                      offset: Offset(0, -side * 0.07),
                      child: Text(
                        _item.text,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontSize: side * 0.7,
                          fontWeight: FontWeight.w900,
                          color: const Color(0x8CB4A4EE),
                        ),
                      ),
                    ),
                  ),
                ),
                if (_mask != null && _mask!.isNotEmpty)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _StartGuidePainter(
                        mask: _mask!,
                        numbers: widget.numbers,
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: CustomPaint(
                    painter: _TraceInkPainter(strokes: _strokes),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// حبر الرسم: خطوط الصباع.
class _TraceInkPainter extends CustomPainter {
  const _TraceInkPainter({required this.strokes});

  final List<List<Offset>> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppColors.aqua
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final List<Offset> stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 7, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        continue;
      }
      final Path path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final Offset point in stroke.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TraceInkPainter oldDelegate) => true;
}

/// نقطة بداية الرسم + سهم الاتجاه، عشان الطفل يعرف يبدأ منين.
///
/// نقطة البداية بتتحدد من قناع الحرف: أعلى نقطة على اليمين في الحروف
/// (العربي بيتكتب من اليمين) وأعلى نقطة على الشمال في الأرقام.
class _StartGuidePainter extends CustomPainter {
  const _StartGuidePainter({required this.mask, required this.numbers});

  final List<Offset> mask;
  final bool numbers;

  @override
  void paint(Canvas canvas, Size size) {
    double minY = double.infinity;
    double maxY = -double.infinity;
    for (final Offset point in mask) {
      if (point.dy < minY) minY = point.dy;
      if (point.dy > maxY) maxY = point.dy;
    }
    final double limit = minY + (maxY - minY) * 0.3;
    Offset? start;
    for (final Offset point in mask) {
      if (point.dy > limit) continue;
      if (start == null) {
        start = point;
        continue;
      }
      final bool better = numbers ? point.dx < start.dx : point.dx > start.dx;
      if (better) start = point;
    }
    if (start == null) return;

    final double dir = numbers ? 1 : -1;
    final Paint fill = Paint()..color = AppColors.sun;
    final Paint border = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(start, 9, fill);
    canvas.drawCircle(start, 9, border);

    // سهم صغير جنب النقطة في اتجاه الكتابة
    final Offset tip = start + Offset(dir * 26, 0);
    final Path arrow = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - dir * 10, tip.dy - 7)
      ..lineTo(tip.dx - dir * 10, tip.dy + 7)
      ..close();
    canvas.drawPath(arrow, fill);
    canvas.drawPath(arrow, border);
  }

  @override
  bool shouldRepaint(covariant _StartGuidePainter oldDelegate) =>
      oldDelegate.mask != mask || oldDelegate.numbers != numbers;
}
