import 'package:material_ui/material_ui.dart';

/// مشهد بازل: اسم + دالة رسم بترسم المشهد كامل في مساحة ٢٠٠×٢٠٠.
///
/// المشاهد في علّمني SVG (src/features/games/play.jsx → SCENES)، وهنا
/// بترسم بنفس الفيكتور، فالقطعة بتتقص من الصورة نفسها من غير أي ملف صورة.
class PuzzleScene {
  const PuzzleScene({required this.name, required this.paint});

  final String name;
  final void Function(Canvas canvas) paint;
}

const Color _ink = Color(0xFF14224A);

Paint _fill(int value) => Paint()
  ..color = Color(value)
  ..style = PaintingStyle.fill;

Paint _line() => Paint()
  ..color = _ink
  ..style = PaintingStyle.stroke
  ..strokeWidth = 3
  ..strokeJoin = StrokeJoin.round;

void _shape(Canvas canvas, Path path, int fill, {bool stroke = true}) {
  canvas.drawPath(path, _fill(fill));
  if (stroke) canvas.drawPath(path, _line());
}

Path _rect(double x, double y, double w, double h, [double radius = 0]) =>
    Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        Radius.circular(radius),
      ),
    );

Path _oval(double cx, double cy, double rx, double ry) => Path()
  ..addOval(
    Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2),
  );

Path _poly(List<Offset> points) {
  final Path path = Path()..moveTo(points.first.dx, points.first.dy);
  for (final Offset point in points.skip(1)) {
    path.lineTo(point.dx, point.dy);
  }
  return path..close();
}

void _paintHouse(Canvas canvas) {
  canvas.drawRect(const Rect.fromLTWH(0, 0, 200, 200), _fill(0xFFCDEBFF));
  _shape(canvas, _rect(0, 156, 200, 44), 0xFF8FD98A, stroke: false);
  _shape(canvas, _oval(162, 34, 22, 22), 0xFFFFD233);
  _shape(canvas, _rect(42, 96, 116, 70), 0xFFFFE1B0);
  _shape(
    canvas,
    _poly(const <Offset>[Offset(100, 34), Offset(182, 100), Offset(18, 100)]),
    0xFFE8543F,
  );
  _shape(canvas, _rect(86, 122, 30, 44), 0xFF8B5A2B);
  _shape(canvas, _rect(56, 110, 24, 24), 0xFF3E6FC4);
  _shape(canvas, _rect(124, 110, 24, 24), 0xFF3E6FC4);
}

void _paintFish(Canvas canvas) {
  canvas.drawRect(const Rect.fromLTWH(0, 0, 200, 200), _fill(0xFF9BE0F0));
  final Path waves = Path()
    ..moveTo(0, 168)
    ..quadraticBezierTo(30, 150, 60, 168)
    ..quadraticBezierTo(90, 186, 120, 168)
    ..quadraticBezierTo(150, 150, 180, 168)
    ..quadraticBezierTo(200, 180, 200, 200)
    ..lineTo(0, 200)
    ..close();
  _shape(canvas, waves, 0xFF3E6FC4, stroke: false);
  _shape(
    canvas,
    _poly(const <Offset>[Offset(150, 100), Offset(192, 72), Offset(192, 128)]),
    0xFFFF9E3D,
  );
  _shape(canvas, _oval(92, 100, 62, 40), 0xFFFFD233);
  final Path fin = Path()
    ..moveTo(92, 62)
    ..quadraticBezierTo(112, 40, 128, 68)
    ..close();
  _shape(canvas, fin, 0xFFFF9E3D);
  canvas.drawCircle(const Offset(60, 90), 6, _fill(0xFF14224A));
  canvas.drawCircle(const Offset(168, 40), 8, _fill(0xFFFFFFFF));
  canvas.drawCircle(const Offset(182, 22), 5, _fill(0xFFFFFFFF));
}

void _paintCar(Canvas canvas) {
  canvas.drawRect(const Rect.fromLTWH(0, 0, 200, 200), _fill(0xFFCDEBFF));
  _shape(canvas, _rect(0, 150, 200, 50), 0xFF6E7A8F, stroke: false);
  _shape(canvas, _rect(0, 168, 200, 6), 0xFFFFD233, stroke: false);
  _shape(canvas, _rect(22, 104, 156, 44, 12), 0xFFE8543F);
  _shape(
    canvas,
    _poly(const <Offset>[
      Offset(62, 104),
      Offset(78, 70),
      Offset(126, 70),
      Offset(146, 104),
    ]),
    0xFFE8543F,
  );
  _shape(canvas, _rect(80, 76, 20, 22, 3), 0xFFBEE3FF);
  _shape(canvas, _rect(106, 76, 20, 22, 3), 0xFFBEE3FF);
  _shape(canvas, _oval(60, 150, 18, 18), 0xFF14224A);
  _shape(canvas, _oval(140, 150, 18, 18), 0xFF14224A);
  canvas.drawCircle(const Offset(60, 150), 7, _fill(0xFFFFFFFF));
  canvas.drawCircle(const Offset(140, 150), 7, _fill(0xFFFFFFFF));
}

void _paintRocket(Canvas canvas) {
  canvas.drawRect(const Rect.fromLTWH(0, 0, 200, 200), _fill(0xFF111A38));
  canvas.drawCircle(const Offset(40, 40), 4, _fill(0xFFFFFFFF));
  canvas.drawCircle(const Offset(160, 60), 3, _fill(0xFFFFFFFF));
  canvas.drawCircle(const Offset(70, 26), 3, _fill(0xFFFFFFFF));
  _shape(
    canvas,
    _poly(const <Offset>[Offset(74, 118), Offset(42, 168), Offset(74, 152)]),
    0xFFFF6B6B,
  );
  _shape(
    canvas,
    _poly(const <Offset>[Offset(126, 118), Offset(158, 168), Offset(126, 152)]),
    0xFFFF6B6B,
  );
  final Path body = Path()
    ..moveTo(100, 20)
    ..quadraticBezierTo(132, 66, 132, 140)
    ..lineTo(68, 140)
    ..quadraticBezierTo(68, 66, 100, 20)
    ..close();
  _shape(canvas, body, 0xFFF4F6FA);
  final Path nose = Path()
    ..moveTo(100, 20)
    ..quadraticBezierTo(112, 34, 118, 50)
    ..lineTo(82, 50)
    ..quadraticBezierTo(88, 34, 100, 20)
    ..close();
  _shape(canvas, nose, 0xFFE8543F);
  _shape(canvas, _oval(100, 88, 17, 17), 0xFF3E6FC4);
  _shape(
    canvas,
    _poly(const <Offset>[Offset(84, 142), Offset(100, 196), Offset(116, 142)]),
    0xFFFFD233,
  );
}

/// المشاهد الأربعة بترتيب الجولات.
const List<PuzzleScene> puzzleScenes = <PuzzleScene>[
  PuzzleScene(name: 'بيت', paint: _paintHouse),
  PuzzleScene(name: 'سمكة', paint: _paintFish),
  PuzzleScene(name: 'عربية', paint: _paintCar),
  PuzzleScene(name: 'صاروخ', paint: _paintRocket),
];

/// بترسم قطعة واحدة: المشهد كامل مقصوص على مكان القطعة الأصلي.
class PuzzlePiecePainter extends CustomPainter {
  const PuzzlePiecePainter({
    required this.scene,
    required this.piece,
    required this.cols,
    required this.rows,
  });

  final PuzzleScene scene;
  final int piece;
  final int cols;
  final int rows;

  @override
  void paint(Canvas canvas, Size size) {
    final int col = piece % cols;
    final int row = piece ~/ cols;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    // كل قطعة بترسم الصورة كاملة بمقاس اللوحة، وبتزحزحها عشان الجزء
    // بتاعها هو اللي يبان في الخانة.
    canvas.scale(size.width * cols / 200, size.height * rows / 200);
    canvas.translate(-col * 200 / cols, -row * 200 / rows);
    scene.paint(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PuzzlePiecePainter oldDelegate) =>
      oldDelegate.scene != scene ||
      oldDelegate.piece != piece ||
      oldDelegate.cols != cols ||
      oldDelegate.rows != rows;
}
