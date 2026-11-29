import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../theme/app_theme.dart';

class KiteTab {
  final String label;
  final int? badge; // count bubble, e.g. Open (6)
  final bool lock; // padlock icon, e.g. Major Indices
  const KiteTab(this.label, {this.badge, this.lock = false});
}

/// Horizontally scrollable tab row on the grey band, with a short blue
/// underline under the selected tab (left-aligned to the text start).
///
/// Sizes are the measured Kite values (reference device at system font scale
/// 0.85) converted to true logical dp by ×0.85.
class KiteTabs extends StatelessWidget {
  final List<KiteTab> tabs;
  final int selected;
  final ValueChanged<int> onSelect;
  final Widget? trailing; // e.g. the layers (+) button on the watchlist
  final bool centered; // center a small set of tabs (e.g. Portfolio)
  final double tabPadding; // half-gap between tabs
  final double underlineWidth;

  const KiteTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelect,
    this.trailing,
    this.centered = false,
    this.tabPadding = 19,
    this.underlineWidth = 23.6,
  });

  @override
  Widget build(BuildContext context) {
    final Widget inner;
    if (centered) {
      inner = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (int i = 0; i < tabs.length; i++) _tab(tabs[i], i)],
      );
    } else {
      inner = Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < tabs.length; i++) _tab(tabs[i], i),
                ],
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      );
    }
    return Container(color: AppTheme.topSection, height: 37.7, child: inner);
  }

  Widget _tab(KiteTab t, int i) {
    final sel = selected == i;
    return GestureDetector(
      onTap: () => onSelect(i),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: tabPadding),
        child: IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        t.label,
                        style: inter(
                          fontSize: 13.6, // F16 × 0.85
                          fontWeight: FontWeight.w600,
                          color: sel ? AppTheme.blue : AppTheme.textPrimary,
                        ),
                      ),
                      if (t.lock) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.lock_outline, size: 12, color: AppTheme.textPrimary),
                      ],
                      if (t.badge != null) ...[
                        const SizedBox(width: 5),
                        _badge(t.badge!, sel),
                      ],
                    ],
                  ),
                ),
              ),
              // short rounded underline, left-aligned to the text start
              Container(
                height: 2,
                width: underlineWidth,
                margin: const EdgeInsets.only(bottom: 2),
                decoration: BoxDecoration(
                  color: sel ? AppTheme.blue : Colors.transparent,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(int n, bool sel) {
    return Container(
      width: 19.8,
      height: 19.8,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: sel ? AppTheme.badgeActive : AppTheme.badgeInactive,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$n',
        style: inter(
          fontSize: 10.2, // F12 × 0.85
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
    );
  }
}
