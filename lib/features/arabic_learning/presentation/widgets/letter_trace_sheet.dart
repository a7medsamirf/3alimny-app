import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';
import '../../domain/arabic_content.dart';

/// نافذة «تدريب الكتابة»: لوحة رسم بسيطة بإصبع الطفل فوق الحرف الشفاف.
class LetterTraceSheet extends StatefulWidget {
  const LetterTraceSheet({
    super.key,
    required this.letter,
    required this.accentColor,
  });

  final ArabicLetter letter;
  final Color accentColor;

  static Future<void> show(
    BuildContext context, {
    required ArabicLetter letter,
    required Color accentColor,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LetterTraceSheet(
        letter: letter,
        accentColor: accentColor,
      ),
    );
  }

  @override
  State<LetterTraceSheet> createState() => _LetterTraceSheetState();
}

class _LetterTraceSheetState extends State<LetterTraceSheet> {
  final List<List<Offset>> _strokes = <List<Offset>>[];

  void _startStroke(Offset pos) {
    setState(() => _strokes.add(<Offset>[pos]));
  }

  void _appendStroke(Offset pos) {
    if (_strokes.isEmpty) return;
    setState(() => _strokes.last.add(pos));
  }

  void _clear() {
    setState(() => _strokes.clear());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.ink, width: 3),
        boxShadow: AppShadows.hard,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.sun,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.ink, width: 2.2),
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    size: 19,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'اكتب حرف ${widget.letter.name}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                BrutalButton(
                  onPressed: () => Navigator.of(context).pop(),
                  color: AppColors.paper,
                  radius: 12,
                  borderWidth: 2.2,
                  shadows: AppShadows.hardSm,
                  padding: const EdgeInsets.all(6),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // لوحة التتبع بإصبع الطفل.
            Container(
              height: 260,
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.ink, width: 2.8),
                boxShadow: AppShadows.hardSm,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  // سطر إرشادي أفقي في المنتصف.
                  const IgnorePointer(
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _GuideLinesPainter(),
                    ),
                  ),
                  // الحرف الشفاف للتتبّع.
                  IgnorePointer(
                    child: Text(
                      widget.letter.letter,
                      style: TextStyle(
                        fontFamily: 'AppUI',
                        fontSize: 168,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink.withValues(alpha: 0.14),
                        height: 1.0,
                      ),
                    ),
                  ),
                  // طبقة الرسم بالإصبع.
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanStart: (DragStartDetails d) =>
                        _startStroke(d.localPosition),
                    onPanUpdate: (DragUpdateDetails d) =>
                        _appendStroke(d.localPosition),
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _StrokesPainter(
                        strokes: _strokes,
                        color: widget.accentColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: BrutalButton(
                    onPressed: _clear,
                    color: AppColors.paper,
                    radius: 14,
                    borderWidth: 2.4,
                    shadows: AppShadows.hardSm,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.refresh_rounded,
                          size: 18,
                          color: AppColors.ink,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'امسح وجرّب تاني',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BrutalButton(
                    onPressed: () => Navigator.of(context).pop(),
                    color: AppColors.sun,
                    radius: 14,
                    borderWidth: 2.4,
                    shadows: AppShadows.hardSm,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: AppColors.ink,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'أحسنت!',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideLinesPainter extends CustomPainter {
  const _GuideLinesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint dashed = Paint()
      ..color = const Color(0x2814224A)
      ..strokeWidth = 1.6;
    final double midY = size.height * 0.68;
    for (double x = 16; x < size.width - 16; x += 14) {
      canvas.drawLine(Offset(x, midY), Offset(x + 7, midY), dashed);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StrokesPainter extends CustomPainter {
  _StrokesPainter({required this.strokes, required this.color});

  final List<List<Offset>> strokes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final List<Offset> stroke in strokes) {
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 7, Paint()..color = color);
        continue;
      }
      final Path path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (int i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StrokesPainter oldDelegate) => true;
}
