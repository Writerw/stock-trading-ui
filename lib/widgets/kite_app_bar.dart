import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../theme/app_theme.dart';

/// Title row shared by every screen: big title + a custom thin down-chevron,
/// on the grey top band.
///
/// Sizes are the measured Kite values (reference device at system font scale
/// 0.85) converted to true logical dp by ×0.85, so the app renders the same
/// on a normal scale-1.0 device.
class KiteAppBar extends StatelessWidget {
  final String title;
  final Key? titleKey; // lets the tour spotlight just the title text
  const KiteAppBar({super.key, required this.title, this.titleKey});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.topSection,
      height: 55.6,
      padding: const EdgeInsets.only(left: 16.5, right: 21.7),
      child: Row(
        children: [
          Text(
            title,
            key: titleKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: inter(
              fontSize: 23.8, // F28 × 0.85
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
              letterSpacing: 0.3,
            ),
          ),
          const Spacer(),
          CustomPaint(
            size: const Size(21, 11.4),
            painter: _ChevronPainter(),
          ),
        ],
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
