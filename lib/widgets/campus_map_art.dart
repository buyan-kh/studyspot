import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// An offline campus diagram. Artwork and study spots share the same relative
/// coordinate space, so a pin placed on one screen lines up on every screen.
class CampusMapArt extends CustomPainter {
  const CampusMapArt({required this.plot, required this.showLabels});

  final Rect plot;
  final bool showLabels;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = math.min(plot.width, plot.height);
    Offset point(double x, double y) =>
        Offset(plot.left + x * plot.width, plot.top + y * plot.height);
    Rect block(double x, double y, double w, double h) => Rect.fromLTWH(
      point(x, y).dx,
      point(x, y).dy,
      plot.width * w,
      plot.height * h,
    );
    void fill(Rect rect, Color color, {double radius = 5}) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        Paint()..color = color,
      );
    }

    void line(List<(double, double)> points, double width, Color color) {
      final path =
          Path()
            ..addPolygon(points.map((p) => point(p.$1, p.$2)).toList(), false);
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.drawColor(const Color(0xFFF0EEE5), BlendMode.src);
    fill(block(0.28, 0.11, 0.69, 0.85), const Color(0xFFE5EDE0), radius: 14);
    fill(block(0.35, 0.40, 0.28, 0.22), const Color(0xFFD2E5C9), radius: 12);
    fill(block(0.70, 0.65, 0.23, 0.24), const Color(0xFFD8E8CD), radius: 13);
    fill(block(0.03, 0.16, 0.21, 0.12), const Color(0xFFE0E7D6));
    fill(block(0.03, 0.69, 0.19, 0.20), const Color(0xFFE0E7D6));

    // Keep the surrounding city quieter than campus. These blocks and three
    // landmarks provide context without suggesting a street-accurate map.
    const cityBlocks = [
      (-0.08, -0.05, 0.20, 0.09),
      (0.34, -0.12, 0.16, 0.08),
      (0.57, -0.12, 0.19, 0.08),
      (0.80, -0.12, 0.13, 0.08),
      (-0.08, 0.29, 0.09, 0.08),
      (-0.08, 0.42, 0.08, 0.10),
      (0.16, 0.53, 0.06, 0.11),
      (0.99, 0.14, 0.15, 0.14),
      (1.02, 0.34, 0.10, 0.15),
      (0.99, 0.56, 0.15, 0.12),
      (1.01, 0.76, 0.12, 0.13),
      (0.28, 0.98, 0.15, 0.09),
      (0.47, 0.98, 0.19, 0.09),
      (0.70, 0.98, 0.20, 0.09),
    ];
    for (final (x, y, width, height) in cityBlocks) {
      fill(block(x, y, width, height), const Color(0xFFE4E0D4));
    }
    fill(block(0.04, 0.14, 0.16, 0.13), const Color(0xFFE3DFD8));
    fill(block(0.055, 0.153, 0.076, 0.051), const Color(0xFFD0CDD0));
    canvas.drawOval(
      block(0.13, 0.15, 0.043, 0.046),
      Paint()..color = const Color(0xFFD0CDD0),
    );
    fill(block(0.01, 0.546, 0.14, 0.128), const Color(0xFFDCE6D2));
    canvas.drawOval(
      block(0.064, 0.553, 0.035, 0.036),
      Paint()..color = const Color(0xFFADC5C1),
    );
    fill(block(0.01, 0.97, 0.20, 0.10), const Color(0xFFEAE0D8));

    const roads = [
      [(-1.0, 0.09), (2.0, 0.09)],
      [(-1.0, 0.93), (2.0, 0.93)],
      [(0.25, -1.0), (0.25, 2.0)],
      [(0.95, -1.0), (0.95, 2.0)],
    ];
    for (final road in roads) {
      line(road, unit * 0.047, const Color(0xFFDDDCCD));
    }
    for (final road in roads) {
      line(road, unit * 0.034, const Color(0xFFFFFDF6));
    }
    const paths = [
      [(0.25, 0.39), (0.40, 0.39), (0.49, 0.32), (0.95, 0.32)],
      [(0.25, 0.67), (0.54, 0.67), (0.65, 0.58), (0.95, 0.58)],
      [(0.43, 0.09), (0.43, 0.39), (0.42, 0.49), (0.42, 0.93)],
      [(0.72, 0.09), (0.72, 0.39), (0.64, 0.49), (0.64, 0.93)],
      [(0.42, 0.53), (0.64, 0.53)],
    ];
    for (final path in paths) {
      line(path, unit * 0.023, const Color(0xFFFBF9EF));
    }

    const buildings = [
      (0.05, 0.32, 0.15, 0.15), // Voyager
      (0.47, 0.15, 0.22, 0.17), // Library
      (0.76, 0.17, 0.15, 0.22), // Engineering
      (0.66, 0.43, 0.17, 0.12), // Computer lab
      (0.27, 0.48, 0.12, 0.15), // Student Union
      (0.45, 0.72, 0.15, 0.14), // Clark Hall
      (0.08, 0.72, 0.13, 0.12),
      (0.30, 0.17, 0.10, 0.15),
      (0.30, 0.72, 0.09, 0.13),
      (0.78, 0.69, 0.12, 0.12),
    ];
    for (final (x, y, w, h) in buildings) {
      final roof = block(x, y, w, h);
      fill(roof.shift(const Offset(1, 2)), const Color(0xFFD2CEC1));
      fill(roof, const Color(0xFFE6DCCD));
      fill(roof.deflate(unit * 0.012), const Color(0xFFF3EBDD), radius: 3);
    }

    const trees = [
      (0.31, 0.43),
      (0.46, 0.42),
      (0.52, 0.43),
      (0.57, 0.55),
      (0.48, 0.58),
      (0.86, 0.48),
      (0.89, 0.52),
      (0.74, 0.72),
      (0.74, 0.79),
      (0.82, 0.85),
      (0.88, 0.85),
      (0.35, 0.87),
      (0.52, 0.89),
      (0.58, 0.89),
    ];
    for (var i = 0; i < trees.length; i++) {
      final (x, y) = trees[i];
      final center = point(x, y);
      final radius = unit * (i.isEven ? 0.017 : 0.013);
      canvas.drawCircle(
        center.translate(1, 2),
        radius,
        Paint()..color = const Color(0xFFD0DDCA),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = const Color(0xFFA8C49D),
      );
    }

    if (!showLabels || unit < 115) return;
    void label(
      String text,
      double x,
      double y, {
      bool campus = false,
      bool landmark = false,
    }) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: nunito(
            size:
                campus
                    ? (unit * 0.057).clamp(10.0, 20.0)
                    : (unit * (landmark ? 0.029 : 0.034)).clamp(8.0, 13.0),
            weight: landmark ? FontWeight.w700 : FontWeight.w800,
            color: switch ((campus, landmark)) {
              (true, _) => const Color(0xFF526B59),
              (_, true) => const Color(0xFF666055),
              _ => const Color(0xFF4E5F56),
            },
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        point(x, y) - Offset(painter.width / 2, painter.height / 2),
      );
      painter.dispose();
    }

    label('City Hall', 0.12, 0.234, landmark: true);
    label('Plaza de\nCésar Chávez', 0.08, 0.623, landmark: true);
    label('SoFA District', 0.11, 1.02, landmark: true);
    label('San José State University', 0.48, 0.01, campus: true);
    label('King Library', 0.57, 0.175);
    label('Engineering', 0.83, 0.21);
    label('Voyager', 0.12, 0.51);
    label('Student Union', 0.33, 0.72);
    label('Tower Lawn', 0.51, 0.47);
    label('Clark Hall', 0.52, 0.86);
  }

  @override
  bool shouldRepaint(covariant CampusMapArt oldDelegate) =>
      plot != oldDelegate.plot || showLabels != oldDelegate.showLabels;
}
