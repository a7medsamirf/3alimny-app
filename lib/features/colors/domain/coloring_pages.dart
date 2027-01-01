import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// منطقة بتتلوّن في صفحة تلوين.
class ColorRegion {
  ColorRegion.rect(double x, double y, double w, double h, [double radius = 0])
      : path = (Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w, h),
              Radius.circular(radius),
            ),
          ));

  ColorRegion.circle(double cx, double cy, double r)
      : path = (Path()
          ..addOval(
            Rect.fromCircle(center: Offset(cx, cy), radius: r),
          ));

  ColorRegion.ellipse(double cx, double cy, double rx, double ry)
      : path = (Path()
          ..addOval(
            Rect.fromCenter(
              center: Offset(cx, cy),
              width: rx * 2,
              height: ry * 2,
            ),
          ));

  ColorRegion.poly(List<Offset> points) : path = _polyPath(points);

  ColorRegion.raw(this.path);

  final Path path;

  static Path _polyPath(List<Offset> points) {
    final Path path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final Offset point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }
}

/// صفحة تلوين: اسم + مناطق + خطوط تفاصيل بتترسم فوق.
class ColoringPage {
  const ColoringPage({
    required this.name,
    required this.regions,
    this.lines = const <Path>[],
  });

  final String name;
  final List<ColorRegion> regions;
  final List<Path> lines;
}

/// أشعة الشمس (زي rays في علّمني).
Path _rays(
  double cx,
  double cy,
  double r1,
  double r2,
  int count,
  double spread,
) {
  final Path path = Path();
  for (int i = 0; i < count; i++) {
    final double a = math.pi * 2 * i / count - math.pi / 2;
    final double a1 = a - spread;
    final double a2 = a + spread;
    path.moveTo(cx + r1 * math.cos(a1), cy + r1 * math.sin(a1));
    path.lineTo(cx + r2 * math.cos(a), cy + r2 * math.sin(a));
    path.lineTo(cx + r1 * math.cos(a2), cy + r1 * math.sin(a2));
    path.close();
  }
  return path;
}

/// صفحات التلوين — نفس PAGES في علّمني (src/features/colors/ColorsFeature.jsx).
final List<ColoringPage> coloringPages = <ColoringPage>[
  ColoringPage(
    name: 'بيت',
    regions: <ColorRegion>[
      ColorRegion.rect(132, 46, 18, 34, 3),
      ColorRegion.rect(34, 92, 132, 84, 5),
      ColorRegion.poly(const <Offset>[
        Offset(100, 26),
        Offset(178, 94),
        Offset(22, 94),
      ]),
      ColorRegion.rect(82, 126, 34, 50, 4),
      ColorRegion.rect(50, 106, 26, 26, 4),
      ColorRegion.rect(126, 106, 26, 26, 4),
    ],
    lines: <Path>[
      Path()
        ..moveTo(63, 106)
        ..lineTo(63, 132)
        ..moveTo(50, 119)
        ..lineTo(76, 119),
      Path()
        ..moveTo(139, 106)
        ..lineTo(139, 132)
        ..moveTo(126, 119)
        ..lineTo(152, 119),
      Path()
        ..moveTo(99, 126)
        ..lineTo(99, 176),
    ],
  ),
  ColoringPage(
    name: 'شمس',
    regions: <ColorRegion>[
      ColorRegion.raw(_rays(100, 100, 52, 84, 8, 0.13)),
      ColorRegion.circle(100, 100, 46),
    ],
    lines: <Path>[
      Path()
        ..moveTo(84, 92)
        ..quadraticBezierTo(90, 84, 96, 92),
      Path()
        ..moveTo(104, 92)
        ..quadraticBezierTo(110, 84, 116, 92),
      Path()
        ..moveTo(88, 112)
        ..quadraticBezierTo(100, 124, 112, 112),
    ],
  ),
  ColoringPage(
    name: 'سمكة',
    regions: <ColorRegion>[
      ColorRegion.poly(const <Offset>[
        Offset(150, 100),
        Offset(190, 70),
        Offset(190, 130),
      ]),
      ColorRegion.poly(const <Offset>[
        Offset(92, 66),
        Offset(112, 42),
        Offset(128, 70),
      ]),
      ColorRegion.ellipse(96, 100, 62, 40),
      ColorRegion.circle(176, 46, 9),
      ColorRegion.circle(190, 24, 6),
    ],
    lines: <Path>[
      Path()
        ..moveTo(56, 92)
        ..quadraticBezierTo(63, 85, 70, 92),
      Path()
        ..moveTo(84, 100)
        ..quadraticBezierTo(94, 110, 106, 100),
    ],
  ),
];
