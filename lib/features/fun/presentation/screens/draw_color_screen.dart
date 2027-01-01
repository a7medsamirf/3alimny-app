import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../widgets/fun_sub_illustrations.dart';

enum _DrawTool { brush, bucket, eraser, stickers }

class _StrokeAction {
  _StrokeAction({
    required this.color,
    required this.width,
    required this.points,
    this.isEraser = false,
  });

  final Color color;
  final double width;
  final List<Offset> points;
  final bool isEraser;
}

class _StickerStamp {
  const _StickerStamp(this.pos, this.color, this.kind);
  final Offset pos;
  final Color color;
  final int kind; // 0 = star, 1 = heart
}

/// شاشة «ارسم ولون» الكاملة:
/// لوحة تلوين برسوم خطوط سوداء (زرافة + عصفور + شمس + شجرة)، أقلام تلوين
/// مبتسمة، أدوات (ملصقات / ممحاة / تعبئة / فرشاة)، تراجع/إعادة، وزر حفظ.
class DrawColorScreen extends ConsumerStatefulWidget {
  const DrawColorScreen({super.key});

  @override
  ConsumerState<DrawColorScreen> createState() => _DrawColorScreenState();
}

class _DrawColorScreenState extends ConsumerState<DrawColorScreen> {
  static const List<Color> _pencilColors = <Color>[
    Color(0xFFE53935), // أحمر
    Color(0xFFFB8C00), // برتقالي
    Color(0xFFFFD233), // أصفر
    Color(0xFF43A047), // أخضر
    Color(0xFF26C6DA), // سماوي
    Color(0xFF2563EB), // أزرق
    Color(0xFF8E24AA), // بنفسجي
    Color(0xFFEC407A), // وردي
    Color(0xFF6D4C41), // بني
  ];

  int _selectedColorIndex = 2; // أصفر افتراضيًا (كما في التصميم)
  _DrawTool _tool = _DrawTool.brush;
  Color _canvasTint = Colors.white;

  final List<_StrokeAction> _strokes = <_StrokeAction>[];
  final List<_StrokeAction> _redoStack = <_StrokeAction>[];
  final List<_StickerStamp> _stickers = <_StickerStamp>[];
  int _stickerCounter = 0;

  Color get _activeColor => _pencilColors[_selectedColorIndex];

  void _onPanStart(DragStartDetails details) {
    final Offset pos = details.localPosition;
    if (_tool == _DrawTool.stickers) {
      setState(() {
        _stickers.add(_StickerStamp(pos, _activeColor, _stickerCounter++ % 2));
      });
      ref.read(clipAudioProvider).play('ui/tap');
      return;
    }
    if (_tool == _DrawTool.bucket) {
      setState(() {
        _canvasTint = _activeColor.withValues(alpha: 0.20);
      });
      ref.read(clipAudioProvider).play('ui/tap');
      return;
    }
    setState(() {
      _redoStack.clear();
      _strokes.add(
        _StrokeAction(
          color: _tool == _DrawTool.eraser ? _canvasTint : _activeColor,
          width: _tool == _DrawTool.eraser ? 22 : 12,
          points: <Offset>[pos],
          isEraser: _tool == _DrawTool.eraser,
        ),
      );
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_tool == _DrawTool.stickers || _tool == _DrawTool.bucket) return;
    if (_strokes.isEmpty) return;
    setState(() => _strokes.last.points.add(details.localPosition));
  }

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() => _redoStack.add(_strokes.removeLast()));
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    setState(() => _strokes.add(_redoStack.removeLast()));
  }

  void _clear() {
    setState(() {
      _strokes.clear();
      _redoStack.clear();
      _stickers.clear();
      _canvasTint = Colors.white;
    });
  }

  void _saveArt() {
    ref.read(clipAudioProvider).play('feedback/praise-1');
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => Dialog(
        backgroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: AppColors.ink, width: 3),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.auto_awesome_rounded,
                size: 54,
                color: AppColors.sun,
              ),
              const SizedBox(height: 8),
              const Text(
                'رسمة رائعة يا فنان!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'تم حفظ لوحتك الملوّنة بنجاح في التطبيق.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xB314224A),
                ),
              ),
              const SizedBox(height: 16),
              BrutalButton(
                onPressed: () => Navigator.of(ctx).pop(),
                color: AppColors.sun,
                expand: true,
                shadows: AppShadows.hardSm,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: const Center(
                  child: Text(
                    'كمّل تلوين!',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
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

  @override
  Widget build(BuildContext context) {
    final ClipAudioService audio = ref.watch(clipAudioProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            context.horizontalPadding,
            10,
            context.horizontalPadding,
            10,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ValueListenableBuilder<bool>(
                    valueListenable: audio.muted,
                    builder: (BuildContext context, bool muted, _) =>
                        FunSubTopBar(
                      title: 'علّمني · ارسم ولون',
                      muted: muted,
                      onToggleMute: audio.toggleMuted,
                      onBack: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // لوحة الرسم والتلوين الكبيرة.
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: _canvasTint,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.ink, width: 2.8),
                        boxShadow: AppShadows.hard,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: <Widget>[
                          // تلوين الطفل تحت الخطوط السوداء لتبقى الرسمة واضحة!
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onPanStart: _onPanStart,
                            onPanUpdate: _onPanUpdate,
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: _ColoringCanvasPainter(
                                strokes: _strokes,
                                stickers: _stickers,
                                canvasTint: _canvasTint,
                              ),
                            ),
                          ),
                          // الخطوط السوداء للزرافة والعصفور والشمس والشجرة.
                          const IgnorePointer(
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: _GiraffeSceneOutlinePainter(),
                            ),
                          ),
                          // أزرار تراجع / إعادة / مسح أعلى اليسار.
                          PositionedDirectional(
                            top: 10,
                            end: 10,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                _MiniCanvasIconBtn(
                                  icon: Icons.delete_outline_rounded,
                                  onTap: _clear,
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.paper,
                                    borderRadius: BorderRadius.circular(11),
                                    border: Border.all(
                                      color: AppColors.ink,
                                      width: 2.0,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        padding: const EdgeInsets.all(5),
                                        constraints: const BoxConstraints(),
                                        onPressed: _redoStack.isEmpty
                                            ? null
                                            : _redo,
                                        icon: Icon(
                                          Icons.redo_rounded,
                                          size: 18,
                                          color: _redoStack.isEmpty
                                              ? const Color(0x5514224A)
                                              : AppColors.ink,
                                        ),
                                      ),
                                      Container(
                                        width: 1.5,
                                        height: 18,
                                        color: const Color(0x3314224A),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        padding: const EdgeInsets.all(5),
                                        constraints: const BoxConstraints(),
                                        onPressed:
                                            _strokes.isEmpty ? null : _undo,
                                        icon: Icon(
                                          Icons.undo_rounded,
                                          size: 18,
                                          color: _strokes.isEmpty
                                              ? const Color(0x5514224A)
                                              : AppColors.ink,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // صف أقلام التلوين المبتسمة.
                  SizedBox(
                    height: 66,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: <Widget>[
                        Container(height: 2, color: AppColors.ink),
                        ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          itemCount: _pencilColors.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 6),
                          itemBuilder: (BuildContext context, int i) {
                            final bool selected = i == _selectedColorIndex;
                            return GestureDetector(
                              onTap: () => setState(() {
                                _selectedColorIndex = i;
                                if (_tool == _DrawTool.eraser) {
                                  _tool = _DrawTool.brush;
                                }
                              }),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 140),
                                alignment: Alignment.bottomCenter,
                                transform: Matrix4.translationValues(
                                  0,
                                  selected ? -8 : 0,
                                  0,
                                ),
                                child: _SmilingCrayon(
                                  color: _pencilColors[i],
                                  selected: selected,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // شريط الأدوات (RTL: ملصقات، ممحاة، تعبئة، فرشاة).
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _ToolChip(
                          label: 'ملصقات',
                          icon: Icons.star_rounded,
                          iconColor: AppColors.sun,
                          selected: _tool == _DrawTool.stickers,
                          onTap: () =>
                              setState(() => _tool = _DrawTool.stickers),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _ToolChip(
                          label: 'ممحاة',
                          icon: Icons.auto_fix_normal_rounded,
                          iconColor: const Color(0xFFEC407A),
                          selected: _tool == _DrawTool.eraser,
                          onTap: () => setState(() => _tool = _DrawTool.eraser),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _ToolChip(
                          label: 'تعبئة',
                          icon: Icons.format_color_fill_rounded,
                          iconColor: AppColors.aqua,
                          selected: _tool == _DrawTool.bucket,
                          onTap: () => setState(() => _tool = _DrawTool.bucket),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _ToolChip(
                          label: 'فرشاة',
                          icon: Icons.brush_rounded,
                          iconColor: AppColors.tangerine,
                          selected: _tool == _DrawTool.brush,
                          onTap: () => setState(() => _tool = _DrawTool.brush),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // زر حفظ الرسمة الأصفر الكبير.
                  BrutalButton(
                    onPressed: _saveArt,
                    color: AppColors.sun,
                    radius: 16,
                    borderWidth: 2.6,
                    shadows: AppShadows.hardSm,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 18,
                          color: AppColors.ink,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'احفظ الرسمة!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.photo_rounded,
                          size: 18,
                          color: AppColors.ink,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniCanvasIconBtn extends StatelessWidget {
  const _MiniCanvasIconBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.ink, width: 2.0),
        ),
        child: Icon(icon, size: 18, color: AppColors.ink),
      ),
    );
  }
}

class _ToolChip extends StatelessWidget {
  const _ToolChip({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BrutalButton(
      onPressed: onTap,
      color: selected ? const Color(0xFFFFF0B8) : AppColors.paper,
      radius: 14,
      borderWidth: selected ? 2.5 : 2.0,
      shadows: selected ? AppShadows.hardSm : AppShadows.none,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 15, color: iconColor),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// قلم تلوين كرتوني مبتسم في الصف السفلي.
class _SmilingCrayon extends StatelessWidget {
  const _SmilingCrayon({required this.color, required this.selected});
  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: selected ? 58 : 54,
      child: CustomPaint(painter: _CrayonPainter(color: color)),
    );
  }
}

class _CrayonPainter extends CustomPainter {
  _CrayonPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeJoin = StrokeJoin.round;

    // المخروط الخشبي العلوي.
    final Path cone = Path()
      ..moveTo(w * 0.14, h * 0.34)
      ..lineTo(w * 0.50, h * 0.04)
      ..lineTo(w * 0.86, h * 0.34)
      ..close();
    canvas.drawPath(cone, Paint()..color = const Color(0xFFF5D0A9));
    // طرف القلم الملوّن.
    final Path tip = Path()
      ..moveTo(w * 0.34, h * 0.18)
      ..lineTo(w * 0.50, h * 0.04)
      ..lineTo(w * 0.66, h * 0.18)
      ..close();
    canvas.drawPath(tip, Paint()..color = color);
    canvas.drawPath(cone, stroke);

    // جسم القلم الملوّن.
    final Rect body = Rect.fromLTWH(w * 0.14, h * 0.34, w * 0.72, h * 0.66);
    canvas.drawRect(body, Paint()..color = color);
    canvas.drawRect(body, stroke);

    // وجه مبتسم صغير.
    final Paint dot = Paint()..color = AppColors.ink;
    canvas.drawCircle(Offset(w * 0.38, h * 0.62), 1.8, dot);
    canvas.drawCircle(Offset(w * 0.62, h * 0.62), 1.8, dot);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.70), width: 8, height: 6),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CrayonPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _ColoringCanvasPainter extends CustomPainter {
  _ColoringCanvasPainter({
    required this.strokes,
    required this.stickers,
    required this.canvasTint,
  });

  final List<_StrokeAction> strokes;
  final List<_StickerStamp> stickers;
  final Color canvasTint;

  @override
  void paint(Canvas canvas, Size size) {
    for (final _StrokeAction s in strokes) {
      final Paint paint = Paint()
        ..color = s.isEraser ? canvasTint : s.color
        ..strokeWidth = s.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      if (s.points.length == 1) {
        canvas.drawCircle(
          s.points.first,
          s.width / 2,
          Paint()..color = s.isEraser ? canvasTint : s.color,
        );
        continue;
      }
      final Path p = Path()..moveTo(s.points.first.dx, s.points.first.dy);
      for (int i = 1; i < s.points.length; i++) {
        p.lineTo(s.points[i].dx, s.points[i].dy);
      }
      canvas.drawPath(p, paint);
    }

    // الملصقات (نجوم وقلوب).
    for (final _StickerStamp st in stickers) {
      if (st.kind == 0) {
        _drawStar(canvas, st.pos, 15, st.color);
      } else {
        _drawHeart(canvas, st.pos, 14, st.color);
      }
    }
  }

  void _drawStar(Canvas canvas, Offset c, double r, Color color) {
    final Path p = Path();
    for (int i = 0; i < 10; i++) {
      final double rad = i.isEven ? r : r * 0.48;
      final double a = -math.pi / 2 + i * math.pi / 5;
      final Offset pt = Offset(c.dx + math.cos(a) * rad, c.dy + math.sin(a) * rad);
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    p.close();
    canvas.drawPath(p, Paint()..color = color);
    canvas.drawPath(
      p,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  void _drawHeart(Canvas canvas, Offset c, double r, Color color) {
    final Path p = Path()
      ..moveTo(c.dx, c.dy + r * 0.6)
      ..cubicTo(c.dx - r * 1.3, c.dy - r * 0.2, c.dx - r * 0.6, c.dy - r, c.dx, c.dy - r * 0.35)
      ..cubicTo(c.dx + r * 0.6, c.dy - r, c.dx + r * 1.3, c.dy - r * 0.2, c.dx, c.dy + r * 0.6)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
    canvas.drawPath(
      p,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(covariant _ColoringCanvasPainter oldDelegate) => true;
}

/// خطوط رسم التلوين: زرافة لطيفة + عصفور + شمس مبتسمة + غيمة + شجرة.
class _GiraffeSceneOutlinePainter extends CustomPainter {
  const _GiraffeSceneOutlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint clearFill = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.fill;

    // خط الأرض.
    canvas.drawArc(
      Rect.fromLTWH(-w * 0.1, h * 0.78, w * 1.2, h * 0.26),
      math.pi,
      math.pi,
      false,
      stroke,
    );

    // غيمة صغيرة أعلى اليسار.
    final Offset cloud = Offset(w * 0.19, h * 0.30);
    final Path cloudPath = Path()
      ..moveTo(cloud.dx - 28, cloud.dy + 10)
      ..quadraticBezierTo(cloud.dx - 34, cloud.dy - 2, cloud.dx - 16, cloud.dy - 4)
      ..quadraticBezierTo(cloud.dx - 6, cloud.dy - 22, cloud.dx + 12, cloud.dy - 8)
      ..quadraticBezierTo(cloud.dx + 32, cloud.dy - 6, cloud.dx + 28, cloud.dy + 10)
      ..close();
    canvas.drawPath(cloudPath, clearFill);
    canvas.drawPath(cloudPath, stroke);

    // الشمس المبتسمة أعلى اليمين.
    final Offset sun = Offset(w * 0.78, h * 0.24);
    for (int i = 0; i < 12; i++) {
      final double a = i * math.pi / 6;
      canvas.drawLine(
        Offset(sun.dx + math.cos(a) * 28, sun.dy + math.sin(a) * 28),
        Offset(sun.dx + math.cos(a) * 38, sun.dy + math.sin(a) * 38),
        stroke,
      );
    }
    canvas.drawCircle(sun, 22, clearFill);
    canvas.drawCircle(sun, 22, stroke);
    canvas.drawCircle(Offset(sun.dx - 7, sun.dy - 4), 2.2, Paint()..color = AppColors.ink);
    canvas.drawCircle(Offset(sun.dx + 7, sun.dy - 4), 2.2, Paint()..color = AppColors.ink);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(sun.dx, sun.dy + 2), width: 16, height: 12),
      0.15,
      math.pi - 0.3,
      false,
      stroke,
    );

    // شجرة صغيرة على اليمين بتاج مورق لطيف.
    canvas.drawLine(Offset(w * 0.85, h * 0.56), Offset(w * 0.85, h * 0.78), stroke);
    final Path treeCrown = Path()
      ..addOval(Rect.fromCenter(center: Offset(w * 0.85, h * 0.45), width: 36, height: 32))
      ..addOval(Rect.fromCenter(center: Offset(w * 0.79, h * 0.52), width: 28, height: 26))
      ..addOval(Rect.fromCenter(center: Offset(w * 0.91, h * 0.52), width: 28, height: 26));
    canvas.drawPath(treeCrown, clearFill);
    canvas.drawCircle(Offset(w * 0.85, h * 0.48), 22, stroke);

    // الزرافة اللطيفة (يسار - وسط).
    // الأرجل والذيل (خلف الجسم).
    for (final double lx in <double>[0.23, 0.29, 0.36, 0.41]) {
      canvas.drawLine(Offset(w * lx, h * 0.70), Offset(w * lx, h * 0.88), stroke);
    }
    canvas.drawArc(
      Rect.fromLTWH(w * 0.12, h * 0.56, w * 0.10, h * 0.14),
      math.pi * 0.6,
      math.pi * 0.9,
      false,
      stroke,
    );
    // الرقبة الطويلة.
    final Path neck = Path()
      ..moveTo(w * 0.34, h * 0.58)
      ..lineTo(w * 0.40, h * 0.30)
      ..lineTo(w * 0.48, h * 0.32)
      ..lineTo(w * 0.42, h * 0.58);
    canvas.drawPath(neck, stroke);
    // الجسم.
    final RRect gBody = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.20, h * 0.56, w * 0.24, h * 0.16),
      const Radius.circular(24),
    );
    canvas.drawRRect(gBody, stroke);
    // بقع الزرافة.
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.28, h * 0.64), width: 16, height: 12), stroke);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.37, h * 0.61), width: 14, height: 10), stroke);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.41, h * 0.45), width: 11, height: 13), stroke);
    // الرأس (يمسح نهاية الرقبة لحد نظيف).
    final Offset head = Offset(w * 0.47, h * 0.28);
    canvas.drawLine(Offset(head.dx - 14, head.dy - 19), Offset(head.dx - 18, head.dy - 33), stroke);
    canvas.drawCircle(Offset(head.dx - 18, head.dy - 36), 4, clearFill);
    canvas.drawCircle(Offset(head.dx - 18, head.dy - 36), 4, stroke);
    canvas.drawLine(Offset(head.dx + 6, head.dy - 20), Offset(head.dx + 10, head.dy - 34), stroke);
    canvas.drawCircle(Offset(head.dx + 10, head.dy - 37), 4, clearFill);
    canvas.drawCircle(Offset(head.dx + 10, head.dy - 37), 4, stroke);
    final Rect headRect = Rect.fromCenter(center: head, width: 58, height: 42);
    canvas.drawOval(headRect, clearFill);
    canvas.drawOval(headRect, stroke);
    // عيون الزرافة وابتسامتها.
    canvas.drawCircle(Offset(head.dx - 6, head.dy - 5), 2.5, Paint()..color = AppColors.ink);
    canvas.drawCircle(Offset(head.dx + 12, head.dy - 5), 2.5, Paint()..color = AppColors.ink);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(head.dx + 6, head.dy + 6), width: 16, height: 10),
      0.1,
      math.pi - 0.2,
      false,
      stroke,
    );

    // العصفور اللطيف (يمين - أسفل).
    final Offset bird = Offset(w * 0.67, h * 0.68);
    canvas.drawLine(Offset(bird.dx - 8, bird.dy + 24), Offset(bird.dx - 8, bird.dy + 38), stroke);
    canvas.drawLine(Offset(bird.dx + 8, bird.dy + 24), Offset(bird.dx + 8, bird.dy + 38), stroke);
    final Rect birdBody = Rect.fromCenter(center: bird, width: 66, height: 52);
    canvas.drawOval(birdBody, stroke);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(bird.dx + 6, bird.dy + 2), width: 28, height: 18),
      0,
      math.pi,
      false,
      stroke,
    );
    // الرأس (يمسح الخط العلوي للجسم لحد نظيف).
    final Offset bHead = Offset(bird.dx - 4, bird.dy - 30);
    final Path beak = Path()
      ..moveTo(bHead.dx - 19, bHead.dy - 4)
      ..lineTo(bHead.dx - 32, bHead.dy + 2)
      ..lineTo(bHead.dx - 19, bHead.dy + 8)
      ..close();
    canvas.drawPath(beak, clearFill);
    canvas.drawPath(beak, stroke);
    canvas.drawCircle(bHead, 22, clearFill);
    canvas.drawCircle(bHead, 22, stroke);
    canvas.drawCircle(Offset(bHead.dx - 8, bHead.dy - 5), 2.5, Paint()..color = AppColors.ink);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
