import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Two-tone ring (dark-blue main arc + cyan accent on the right, hollow centre)
/// used consistently for Console / P&L / Analytics / View-statement marks.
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
  static const Color _main = Color(0xFF1565D8);
  static const Color _accent = Color(0xFF3DBDF5);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.28;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width / 2 - stroke / 2,
    );
    double rad(double d) => d * math.pi / 180;
    final mainP = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = _main;
    final accP = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = _accent;
    canvas.drawArc(rect, rad(35), rad(290), false, mainP);
    canvas.drawArc(rect, rad(-40), rad(72), false, accP);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
