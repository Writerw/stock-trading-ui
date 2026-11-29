import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../theme/app_theme.dart';
import '../version.dart';

/// Title row shared by every screen: big title + yellow "Exit demo" pill +
/// a custom thin down-chevron, on the grey top band.
///
/// Sizes are the measured Kite values (reference device at system font scale
/// 0.85) converted to true logical dp by ×0.85, so the app renders the same
/// on a normal scale-1.0 device.
class KiteAppBar extends StatelessWidget {
  final String title;
  const KiteAppBar({super.key, required this.title});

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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: inter(
              fontSize: 23.8, // F28 × 0.85
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(width: 17),
          // Exit-demo pill
          Container(
            height: 30.5,
            padding: const EdgeInsets.only(left: 13.3, right: 12.6),
            decoration: BoxDecoration(
              color: AppTheme.exitDemo,
              borderRadius: BorderRadius.circular(15.25),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.logout, size: 16, color: AppTheme.textPrimary),
                const SizedBox(width: 6.9),
                Text(
                  'Exit demo $kBuildVersion',
                  style: inter(
                    fontSize: 14, // F16.5 × 0.85
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                    letterSpacing: 0.45,
                  ),
                ),
              ],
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
