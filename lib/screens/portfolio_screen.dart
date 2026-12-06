import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/kite_app_bar.dart';
import '../widgets/kite_tabs.dart';
import '../widgets/editors.dart';
import '../widgets/instrument_detail.dart';
import '../widgets/brand_ring.dart';
import '../state/tour.dart';

/// Portfolio = Holdings + Positions, driven by the live AppState store.
/// Long-press the title to add a new entry; tap a row to edit it.
class PortfolioScreen extends StatefulWidget {
  final int initialTab;
  const PortfolioScreen({super.key, this.initialTab = 0});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  late int _tab = widget.initialTab; // 0 = Holdings, 1 = Positions

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.topSection,
      body: SafeArea(
        bottom: false,
        child: AnimatedBuilder(
          animation: AppState.I,
          builder: (context, _) {
            return Column(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onLongPress: () {
                    if (_tab == 0) {
                      showHoldingEditor(context);
                    } else {
                      showPositionEditor(context);
                    }
                  },
                  child: KiteAppBar(title: 'Portfolio', titleKey: TourKeys.portfolioTitle),
                ),
                KiteTabs(
                  centered: true,
                  tabPadding: 26,
                  tabs: [
                    KiteTab('Holdings', badge: AppState.I.holdings.length),
                    KiteTab('Positions', badge: AppState.I.positions.length),
                  ],
                  selected: _tab,
                  onSelect: (i) => setState(() => _tab = i),
                ),
                Expanded(child: _tab == 0 ? _holdings() : _positions()),
              ],
            );
          },
        ),
      ),
    );
  }

  // Card + toolbar + rows all scroll together inside ONE RefreshIndicator, so
  // the pull-to-refresh indicator comes from the very top (over the card),
  // not from inside the list. Footer (Day's P&L) stays pinned below.
  Widget _scrollPanel({
    required Widget card,
    required Widget toolbar,
    required int count,
    required Widget Function(int) rowBuilder,
    required String emptyMsg,
    Widget? footer,
  }) {
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            color: AppTheme.blue,
            backgroundColor: Colors.white,
            displacement: 34,
            onRefresh: () async {
              AppState.I.refreshNow();
              await Future<void>.delayed(const Duration(milliseconds: 700));
            },
            child: LayoutBuilder(builder: (ctx, constraints) {
              return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                Padding(key: TourKeys.portfolioCard, padding: const EdgeInsets.fromLTRB(12, 6, 12, 8), child: card),
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        toolbar,
                        const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
                        if (count == 0)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 70, 24, 24),
                            child: _empty(emptyMsg),
                          )
                        else
                          for (int i = 0; i < count; i++) ...[
                            if (i > 0)
                              const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
                            rowBuilder(i),
                          ],
                      ],
                    ),
                  ),
                ),
              ],
              );
            }),
          ),
        ),
        if (footer != null) footer,
      ],
    );
  }

  Widget _cardShell(Widget child, {EdgeInsets? padding}) {
    return Material(
      elevation: 1.5,
      borderRadius: BorderRadius.circular(6),
      shadowColor: Colors.black.withOpacity(0.12),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(6),
        ),
        padding: padding ?? const EdgeInsets.fromLTRB(21, 15, 21, 15),
        child: child,
      ),
    );
  }

  TextStyle _grey(double size, {FontWeight w = FontWeight.w400}) =>
      inter(fontSize: size, fontWeight: w, color: AppTheme.metaGrey);

  // ───────────────────────── HOLDINGS ─────────────────────────
  Widget _holdings() {
    final s = AppState.I;
    final pnl = s.holdingsPnl;
    final pnlC = pnl >= 0 ? AppTheme.green : AppTheme.red;
    final day = s.holdingsDayPnl;
    final dayC = day >= 0 ? AppTheme.green : AppTheme.red;
    return _scrollPanel(
      card: _cardShell(
        Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Invested', style: _grey(12.3)),
                    const SizedBox(height: 5),
                    Text(groupInr(s.holdingsInvested),
                        style: inter(fontSize: 15.3, color: AppTheme.textPrimary)),
                  ],
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Current', style: _grey(12.3)),
                    const SizedBox(height: 5),
                    Text(groupInr(s.holdingsCurrent),
                        style: inter(fontSize: 15.3, color: AppTheme.textPrimary)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 13),
            const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('P&L', style: _grey(14.9)),
                const Spacer(),
                Text(signed(pnl), style: inter(fontSize: 15.7, color: pnlC)),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8.8, vertical: 3),
                  decoration: BoxDecoration(
                      color: pnl >= 0 ? AppTheme.pillGreenBg : AppTheme.chipRedBg,
                      borderRadius: BorderRadius.circular(4)),
                  child: Text('${signed(s.holdingsPnlPct)}%',
                      style: inter(fontSize: 10.2, color: pnlC)),
                ),
              ],
            ),
          ],
        ),
      ),
      toolbar: _toolbar(forPositions: false),
      count: s.holdings.length,
      rowBuilder: (i) => _holdingRow(s.holdings[i], i),
      emptyMsg: 'No holdings yet.\nLong-press the title to add one.',
      footer: Container(
        color: AppTheme.surface,
        child: Column(
          children: [
            const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
            Padding(
              padding: const EdgeInsets.fromLTRB(20.6, 12, 21.3, 12),
              child: Row(
                children: [
                  Text("Day's P&L", style: inter(fontSize: 12.75, color: AppTheme.textPrimary)),
                  const Spacer(),
                  Text(signed(day), style: inter(fontSize: 12.3, color: dayC)),
                  const SizedBox(width: 12),
                  Text('${signed(s.holdingsDayPct)} %',
                      style: inter(fontSize: 11.5, color: dayC)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _holdingRow(HoldingItem h, int i) {
    final c = h.up ? AppTheme.green : AppTheme.red;
    final dayC = h.dayPct >= 0 ? AppTheme.green : AppTheme.red;
    return InkWell(
      key: i == 0 ? TourKeys.portfolioRow : null,
      onTap: () => showInstrumentDetail(context,
          symbol: h.symbol, exchange: 'NSE', product: 'CNC', qty: h.qty, avg: h.avg, ltp: () => h.ltp),
      onLongPress: () => showHoldingEditor(context, existing: h, index: i),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20.6, 12, 21.3, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: _qtyAvg(h.qty, h.avg, colorQty: false)),
                Text('${signed(h.pnlPct)}%', style: inter(fontSize: 10.6, color: c)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(h.symbol, style: inter(fontSize: 12.3, color: AppTheme.textPrimary)),
                ),
                Text(signed(h.pnl), style: inter(fontSize: 12.3, color: c)),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Expanded(
                  child: Text('Invested ${groupInr(h.invested)}',
                      style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
                ),
                Text.rich(TextSpan(children: [
                  TextSpan(text: 'LTP ', style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
                  TextSpan(text: '${groupInr(h.ltp)} ', style: inter(fontSize: 10.6, color: AppTheme.textPrimary)),
                  TextSpan(text: '(${signed(h.dayPct)}%)', style: inter(fontSize: 10.6, color: dayC)),
                ])),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── POSITIONS ─────────────────────────
  Widget _positions() {
    final s = AppState.I;
    final tot = s.positionsTotalPnl;
    final c = tot >= 0 ? AppTheme.green : AppTheme.red;
    return _scrollPanel(
      card: _cardShell(
        Column(
          children: [
            Text('Total P&L', style: _grey(12.3)),
            const SizedBox(height: 6),
            Text(signed(tot), style: inter(fontSize: 15.7, color: c)),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(21, 14, 21, 14),
      ),
      toolbar: _toolbar(forPositions: true),
      count: s.positions.length,
      rowBuilder: (i) => _positionRow(s.positions[i], i),
      emptyMsg: 'No positions yet.\nLong-press the title to add one.',
    );
  }

  Widget _positionRow(PositionItem p, int i) {
    final c = p.up ? AppTheme.green : AppTheme.red;
    return InkWell(
      onTap: () => showInstrumentDetail(context,
          symbol: p.symbol, exchange: p.exchange, product: p.product, qty: p.qty, avg: p.avg, ltp: () => p.ltp),
      onLongPress: () => showPositionEditor(context, existing: p, index: i),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.8, 12, 12.5, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: _qtyAvg(p.qty, p.avg, colorQty: true)),
                _prodChip(p.product),
              ],
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                Expanded(child: _symbolRich(p)),
                Text(signed(p.pnl), style: inter(fontSize: 12.3, color: c)),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Expanded(
                  child: Text(p.exchange, style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
                ),
                Text.rich(TextSpan(children: [
                  TextSpan(text: 'LTP ', style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
                  TextSpan(text: groupInr(p.ltp), style: inter(fontSize: 10.6, color: AppTheme.textPrimary)),
                ])),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // shared toolbar with the real centered refresh button
  Widget _toolbar({required bool forPositions}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(forPositions ? 16.8 : 20.6, 10, forPositions ? 12.5 : 21.3, 10),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppTheme.blue, size: 20),
          const SizedBox(width: 18),
          const RotatedBox(
              quarterTurns: 1, child: Icon(Icons.tune, color: AppTheme.blue, size: 19)),
          const SizedBox(width: 14),
          if (!forPositions)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                  color: AppTheme.rowAltBg, borderRadius: BorderRadius.circular(4)),
              child: Row(
                children: [
                  Text('Equity', style: inter(fontSize: 10.6, color: AppTheme.textPrimary)),
                  const SizedBox(width: 2),
                  const Icon(Icons.keyboard_arrow_down, size: 16, color: AppTheme.textPrimary),
                ],
              ),
            )
          else
            _toolAction(Icons.segment, 'Group'),
          const Spacer(),
          if (!forPositions) ...[
            _toolAction(Icons.people_outline, 'Family'),
            const SizedBox(width: 14),
            _toolActionRing('Analytics'),
          ] else ...[
            _toolMark(const _AnalyzeMark(), 'Analyze'),
            const SizedBox(width: 14),
            _toolActionRing('P&L'),
          ],
        ],
      ),
    );
  }

  // Renders e.g. "NIFTY 14th [W] MAR 24200 PE": the ordinal suffix is
  // superscripted and the blue W badge marks a weekly expiry.
  Widget _symbolRich(PositionItem p) {
    final base = inter(fontSize: 12.3, color: AppTheme.textPrimary);
    final tokens = p.symbol.split(' ');
    final spans = <InlineSpan>[];
    final ord = RegExp(r'^(\d+)(st|nd|rd|th)$', caseSensitive: false);
    var badgeAdded = false;
    for (var t = 0; t < tokens.length; t++) {
      if (t > 0) spans.add(TextSpan(text: ' ', style: base));
      final tok = tokens[t];
      final m = ord.firstMatch(tok);
      if (m != null) {
        spans.add(TextSpan(text: m.group(1), style: base));
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.top,
          child: Transform.translate(
            offset: const Offset(0.5, -1),
            child: Text(m.group(2)!.toLowerCase(),
                style: inter(fontSize: 8, color: AppTheme.textPrimary)),
          ),
        ));
        if (p.weekly && !badgeAdded) {
          spans.add(const WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(padding: EdgeInsets.symmetric(horizontal: 4), child: _WBadge()),
          ));
          badgeAdded = true;
        }
      } else {
        spans.add(TextSpan(text: tok, style: base));
      }
    }
    if (p.weekly && !badgeAdded) {
      spans.add(const WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Padding(padding: EdgeInsets.only(left: 4), child: _WBadge()),
      ));
    }
    return Text.rich(TextSpan(children: spans), maxLines: 1, overflow: TextOverflow.ellipsis);
  }

  Widget _empty(String msg) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(msg,
              textAlign: TextAlign.center,
              style: inter(fontSize: 13.5, color: AppTheme.textSecondary)),
        ),
      );

  Widget _qtyAvg(int qty, double avg, {required bool colorQty}) {
    final qtyColor = !colorQty
        ? AppTheme.textPrimary
        : (qty < 0 ? AppTheme.red : AppTheme.blue);
    return Row(
      children: [
        Text('Qty. ', style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
        Text('$qty', style: inter(fontSize: 10.6, color: qtyColor)),
        const SizedBox(width: 6),
        if (!colorQty) Text('• ', style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
        Text('Avg. ', style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
        Text(groupInr(avg), style: inter(fontSize: 10.6, color: AppTheme.textPrimary)),
      ],
    );
  }

  Widget _prodChip(String product) {
    Color bg, fg;
    switch (product) {
      case 'NRML':
        bg = AppTheme.chipPurpleBg;
        fg = AppTheme.chipPurpleText;
        break;
      case 'CNC':
        bg = AppTheme.chipGreyBg;
        fg = AppTheme.textPrimary;
        break;
      case 'MIS':
        bg = AppTheme.chipBlueBg;
        fg = AppTheme.blue;
        break;
      default:
        bg = AppTheme.chipGreyBg;
        fg = AppTheme.textPrimary;
    }
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(2)),
      child: Text(product,
          style: inter(fontSize: 10.2, fontWeight: FontWeight.w500, color: fg)),
    );
  }

  Widget _toolAction(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.blue),
        const SizedBox(width: 5),
        Text(label,
            style: inter(fontSize: 10.6, fontWeight: FontWeight.w500, color: AppTheme.blue)),
      ],
    );
  }

  // Same layout as _toolAction but with a brand mark instead of a plain icon
  // (used for the Sensibull-style Analyze button in the Positions toolbar).
  Widget _toolMark(Widget mark, String label) {
    return Row(
      children: [
        mark,
        const SizedBox(width: 5),
        Text(label,
            style: inter(fontSize: 10.6, fontWeight: FontWeight.w500, color: AppTheme.blue)),
      ],
    );
  }

  Widget _toolActionRing(String label) {
    return Row(
      children: [
        const BrandRing(size: 16),
        const SizedBox(width: 5),
        Text(label,
            style: inter(fontSize: 10.6, fontWeight: FontWeight.w500, color: AppTheme.blue)),
      ],
    );
  }
}

/// Blue circular "W" badge marking a weekly-expiry instrument.
/// Same style as the editor's Weekly toggle so they match after saving.
class _WBadge extends StatelessWidget {
  const _WBadge();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 15,
      height: 15,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: AppTheme.blue, shape: BoxShape.circle),
      child: Text('W',
          style: inter(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white)),
    );
  }
}

/// Sensibull-style "Analyze" mark: orange→red rounded square with a white
/// swoosh, matching the logo shown in the real Positions toolbar.
class _AnalyzeMark extends StatelessWidget {
  const _AnalyzeMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 15,
      height: 15,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF8A3C), Color(0xFFF04E23)],
        ),
      ),
      child: const CustomPaint(painter: _SensibullSwooshPainter()),
    );
  }
}

class _SensibullSwooshPainter extends CustomPainter {
  const _SensibullSwooshPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.56);
    final r = size.width * 0.34;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.16
      ..strokeCap = StrokeCap.round
      ..color = Colors.white;
    // Open white arc (swoosh) sweeping over the orange square.
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), -2.45, 3.35, false, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
