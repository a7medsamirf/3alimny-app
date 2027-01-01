import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/activity_shell.dart';
import '../widgets/game_icons.dart';

/// شكل نقط: اسم + نقط في مساحة ١٠٠×١٠٠.
class _DotShape {
  const _DotShape({required this.name, required this.points});

  final String name;
  final List<Offset> points;
}

/// نفس DOT_SHAPES في علّمني (src/features/games/activities.jsx).
const List<_DotShape> _shapes = <_DotShape>[
  _DotShape(
    name: 'سداسي',
    points: <Offset>[
      Offset(50, 6),
      Offset(88, 28),
      Offset(88, 72),
      Offset(50, 94),
      Offset(12, 72),
      Offset(12, 28),
    ],
  ),
  _DotShape(
    name: 'بيت',
    points: <Offset>[
      Offset(50, 8),
      Offset(88, 42),
      Offset(76, 42),
      Offset(76, 92),
      Offset(24, 92),
      Offset(24, 42),
      Offset(12, 42),
    ],
  ),
  _DotShape(
    name: 'خط متعرج',
    points: <Offset>[
      Offset(12, 82),
      Offset(37, 24),
      Offset(62, 82),
      Offset(88, 24),
    ],
  ),
];

/// وصّل النقط: الطفل بيدوس على النقط بالترتيب بالأرقام، والخط بيترسم وراه.
class DotsScreen extends ConsumerStatefulWidget {
  const DotsScreen({super.key});

  @override
  ConsumerState<DotsScreen> createState() => _DotsScreenState();
}

class _DotsScreenState extends ConsumerState<DotsScreen> {
  int _shapeIndex = 0;
  int _tapped = 0;
  int? _wrongIndex;
  bool _flash = false;
  bool _finished = false;

  _DotShape get _shape => _shapes[_shapeIndex];

  /// أرقام النقط بتبدأ من ١١ وتزيد ٣ مع كل شكل (زي علّمني).
  List<int> get _numbers {
    final int start = 11 + _shapeIndex * 3;
    return <int>[for (int i = 0; i < _shape.points.length; i++) start + i];
  }

  void _tapDot(int index) {
    if (_flash || _finished) return;
    final List<int> numbers = _numbers;
    if (numbers[index] != numbers[_tapped]) {
      ref.read(clipAudioProvider).play('feedback/wrong-1');
      setState(() => _wrongIndex = index);
      Future<void>.delayed(const Duration(milliseconds: 450), () {
        if (mounted) setState(() => _wrongIndex = null);
      });
      return;
    }

    ref.read(clipAudioProvider).play('ui/tap');
    final int next = _tapped + 1;
    setState(() => _tapped = next);
    if (next < numbers.length) return;

    setState(() => _flash = true);
    ref.read(clipAudioProvider).play('feedback/praise-1');
    ref.read(gamesProgressProvider.notifier).addStar();
    Future<void>.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      if (_shapeIndex + 1 >= _shapes.length) {
        ref.read(gamesProgressProvider.notifier).recordPlay('dots');
        ref.read(clipAudioProvider).play('celebrate/celebrate-01');
        setState(() => _finished = true);
        return;
      }
      setState(() {
        _shapeIndex++;
        _tapped = 0;
        _flash = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<int> numbers = _numbers;
    return ActivityShell(
      title: 'وصّل النقط',
      icon: gameIcon('dots'),
      step: _finished ? _shapes.length : _shapeIndex + 1,
      total: _shapes.length,
      onBack: () => Navigator.of(context).pop(),
      children: <Widget>[
        if (_finished)
          GameFinishedPanel(
            message: 'وصّلت كل الأشكال! 🎉',
            onBack: () => Navigator.of(context).pop(),
          )
        else ...<Widget>[
          Text(
            'دوس على النقط بالترتيب من ${arabicNumber(numbers.first)} '
            'لـ ${arabicNumber(numbers.last)}',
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
              return Center(
                child: SizedBox(
                  width: side,
                  height: side,
                  child: BrutalCard(
                    padding: EdgeInsets.zero,
                    radius: 18,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Stack(
                        children: <Widget>[
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _LinePainter(
                                points: _shape.points
                                    .take(_tapped)
                                    .toList(growable: false),
                                side: side,
                                pad: side * 0.12,
                              ),
                            ),
                          ),
                          for (int i = 0; i < _shape.points.length; i++)
                            _dot(i, side, numbers),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          if (_flash) ...<Widget>[
            const SizedBox(height: 12),
            Center(
              child: Pill(
                text: 'رسمت ${_shape.name}! ⭐',
                background: AppColors.leaf,
                foreground: Colors.white,
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _dot(int index, double side, List<int> numbers) {
    final Offset point = _shape.points[index];
    final bool done = index < _tapped;
    final bool isNext = numbers[index] == numbers[_tapped];
    final bool wrong = _wrongIndex == index;
    final double radius = isNext ? side * 0.075 : side * 0.06;
    // النقط بتترسم جوه هامش، عشان اللي على الحرف ما يتقصّش.
    final double pad = side * 0.12;
    final double usable = side - pad * 2;
    return Positioned(
      left: pad + point.dx / 100 * usable - radius,
      top: pad + point.dy / 100 * usable - radius,
      child: GestureDetector(
        onTap: () => _tapDot(index),
        child: Container(
          width: radius * 2,
          height: radius * 2,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done
                ? const Color(0xFFB8F35B)
                : (isNext ? AppColors.sun : Colors.white),
            shape: BoxShape.circle,
            border: Border.all(
              color: wrong ? AppColors.bubble : AppColors.ink,
              width: wrong ? 3 : 2.5,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Text(
                arabicNumber(numbers[index]),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// الخط اللي بيرسم بين النقط اللي اتلمست بالترتيب.
class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.points,
    required this.side,
    required this.pad,
  });

  final List<Offset> points;
  final double side;
  final double pad;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final Paint paint = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final double usable = side - pad * 2;
    final Path path = Path()
      ..moveTo(
        pad + points.first.dx / 100 * usable,
        pad + points.first.dy / 100 * usable,
      );
    for (final Offset point in points.skip(1)) {
      path.lineTo(pad + point.dx / 100 * usable, pad + point.dy / 100 * usable);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) =>
      oldDelegate.points.length != points.length ||
      oldDelegate.side != side ||
      oldDelegate.pad != pad;
}
