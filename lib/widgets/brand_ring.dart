import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Zerodha Console-style ring: five even colored segments (blue / cyan /
/// green / orange / red) separated by small gaps, hollow centre.
/// Used consistently for Console / P&L / Analytics / View-statement marks.
class BrandRing extends StatelessWidget {
  final double size;
  const BrandRing({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _BrandRingPainter()),
    );
  }
}

class _BrandRingPainter extends CustomPainter {
  // Zerodha Console ring palette.
  static const List<Color> _colors = [
    Color(0xFF3884F5), // blue
    Color(0xFF35BCD5), // cyan
    Color(0xFF64B32F), // green
    Color(0xFFF7A800), // orange
    Color(0xFFE5401E), // red
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.28;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width / 2 - stroke / 2,
    );
    const gapDeg = 10.0; // degrees of empty space between segments
    final segDeg = 360 / _colors.length - gapDeg;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    double start = -90; // first segment starts at 12 o'clock
    for (final c in _colors) {
      p.color = c;
      canvas.drawArc(rect, start * math.pi / 180, segDeg * math.pi / 180, false, p);
      start += segDeg + gapDeg;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
