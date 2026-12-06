import 'package:flutter/material.dart';

/// Zerodha Console ring — the real Console donut mark, rendered from the
/// committed brand asset (`assets/brand/console ring .png`).
/// Used consistently for Console / P&L / Analytics / View-statement marks.
///
/// [size] is the VISIBLE ring diameter (same API as the previously drawn
/// ring). The asset carries transparent padding around the artwork (the ring
/// occupies 168/256 of the canvas), so the layout box is scaled by 256/168
/// so the visible ring diameter always equals [size].
class BrandRing extends StatelessWidget {
  final double size;
  const BrandRing({super.key, this.size = 22});

  // Artwork-to-canvas ratio in the committed asset.
  static const double _canvas = 256;
  static const double _art = 168;

  @override
  Widget build(BuildContext context) {
    final box = size * _canvas / _art;
    return Image.asset(
      'assets/brand/console ring .png',
      width: box,
      height: box,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
  }
}
