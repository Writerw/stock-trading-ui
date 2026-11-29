import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../widgets/kite_app_bar.dart';
import '../widgets/kite_tabs.dart';

/// Portfolio = Holdings + Positions. Sizes are the measured Kite values
/// (reference device at system font scale 0.85) with font sizes ×0.85 so the
/// app renders identically on a normal scale-1.0 device.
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
        child: Column(
          children: [
            const KiteAppBar(title: 'Portfolio'),
            KiteTabs(
              centered: true,
              tabPadding: 26,
              tabs: const [
                KiteTab('Holdings', badge: 17),
                KiteTab('Positions', badge: 8),
              ],
              selected: _tab,
              onSelect: (i) => setState(() => _tab = i),
            ),
            Expanded(child: _tab == 0 ? _holdings() : _positions()),
          ],
        ),
      ),
    );
  }

  Widget _panel({required Widget card, required Widget body}) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
          child: card,
        ),
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            clipBehavior: Clip.antiAlias,
            child: body,
          ),
        ),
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
    return _panel(
      card: _cardShell(
        Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Invested', style: _grey(12.3)), // F14.5
                    const SizedBox(height: 5),
                    Text(holdingsInvested,
                        style: inter(fontSize: 15.3, color: AppTheme.textPrimary)), // F18
                  ],
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Current', style: _grey(12.3)),
                    const SizedBox(height: 5),
                    Text(holdingsCurrent,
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
                Text('P&L', style: _grey(14.9)), // F17.5
                const Spacer(),
                Text(holdingsPnl,
                    style: inter(fontSize: 15.7, color: AppTheme.green)), // F18.5
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8.8, vertical: 3),
                  decoration: BoxDecoration(
                      color: AppTheme.pillGreenBg,
                      borderRadius: BorderRadius.circular(4)),
                  child: Text(holdingsPnlPct,
                      style: inter(fontSize: 10.2, color: AppTheme.green)), // F12
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          _holdingsToolbar(),
          const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: holdings.length,
              separatorBuilder: (_, __) => const Divider(
                  height: 0.6, thickness: 0.5, color: AppTheme.divider),
              itemBuilder: (context, i) => _holdingRow(holdings[i]),
            ),
          ),
          const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
          Padding(
            padding: const EdgeInsets.fromLTRB(20.6, 12, 21.3, 12),
            child: Row(
              children: [
                Text("Day's P&L",
                    style: inter(fontSize: 12.75, color: AppTheme.textPrimary)), // F15
                const Spacer(),
                Text(holdingsDayPnl,
                    style: inter(fontSize: 12.3, color: AppTheme.red)),
                const SizedBox(width: 12),
                Text(holdingsDayPct,
                    style: inter(fontSize: 11.5, color: AppTheme.red)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _holdingsToolbar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20.6, 13, 21.3, 13),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppTheme.blue, size: 20),
          const SizedBox(width: 18),
          const RotatedBox(
              quarterTurns: 1,
              child: Icon(Icons.tune, color: AppTheme.blue, size: 19)),
          const SizedBox(width: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
                color: AppTheme.rowAltBg,
                borderRadius: BorderRadius.circular(4)),
            child: Row(
              children: [
                Text('Equity',
                    style: inter(fontSize: 10.6, color: AppTheme.textPrimary)), // F12.5
                const SizedBox(width: 2),
                const Icon(Icons.keyboard_arrow_down,
                    size: 16, color: AppTheme.textPrimary),
              ],
            ),
          ),
          const Spacer(),
          _toolAction(Icons.people_outline, 'Family'),
          const SizedBox(width: 14),
          _toolAction(Icons.donut_large, 'Analytics'),
        ],
      ),
    );
  }

  Widget _holdingRow(Holding h) {
    final c = h.up ? AppTheme.green : AppTheme.red;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20.6, 12, 21.3, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _qtyAvg(h.qty, h.avg, colorQty: false)),
              Text('${h.pnlPct >= 0 ? '+' : ''}${h.pnlPct.toStringAsFixed(2)}%',
                  style: inter(fontSize: 10.6, color: c)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(h.symbol,
                    style: inter(fontSize: 12.3, color: AppTheme.textPrimary)), // F14.5
              ),
              Text(h.pnlAbs, style: inter(fontSize: 12.3, color: c)),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: Text('Invested ${h.invested}',
                    style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
              ),
              Text.rich(TextSpan(children: [
                TextSpan(text: 'LTP ', style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
                TextSpan(text: '${h.ltp} ', style: inter(fontSize: 10.6, color: AppTheme.textPrimary)),
                TextSpan(text: h.ltpPct, style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
              ])),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────── POSITIONS ─────────────────────────
  Widget _positions() {
    return _panel(
      card: _cardShell(
        Column(
          children: [
            Text('Total P&L', style: _grey(12.3)),
            const SizedBox(height: 6),
            Text(positionsTotalPnl,
                style: inter(fontSize: 15.7, color: AppTheme.red)), // F18.5
          ],
        ),
        padding: const EdgeInsets.fromLTRB(21, 14, 21, 14),
      ),
      body: Column(
        children: [
          _positionsToolbar(),
          const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: positions.length,
              separatorBuilder: (_, __) => const Divider(
                  height: 0.6, thickness: 0.5, color: AppTheme.divider),
              itemBuilder: (context, i) => _positionRow(positions[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _positionsToolbar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.8, 13, 12.5, 13),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppTheme.blue, size: 20),
          const SizedBox(width: 18),
          const RotatedBox(
              quarterTurns: 1,
              child: Icon(Icons.tune, color: AppTheme.blue, size: 19)),
          const SizedBox(width: 16),
          _toolAction(Icons.segment, 'Group'),
          const Spacer(),
          _toolAction(Icons.candlestick_chart_outlined, 'Analyze'),
          const SizedBox(width: 14),
          _toolAction(Icons.donut_large, 'P&L'),
        ],
      ),
    );
  }

  Widget _positionRow(Position p) {
    final c = p.up ? AppTheme.green : AppTheme.red;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.8, 12, 12.5, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _qtyAvg(p.qty, p.avg, colorQty: true)),
              Row(children: [for (final ch in p.chips) _prodChip(ch)]),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: Text(p.symbol,
                    style: inter(fontSize: 12.3, color: AppTheme.textPrimary)),
              ),
              Text(p.pnl, style: inter(fontSize: 12.3, color: c)),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: Text(p.exchange,
                    style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
              ),
              Text.rich(TextSpan(children: [
                TextSpan(text: 'LTP ', style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
                TextSpan(text: p.ltp, style: inter(fontSize: 10.6, color: AppTheme.textPrimary)),
              ])),
            ],
          ),
        ],
      ),
    );
  }

  // shared bits
  Widget _qtyAvg(int qty, String avg, {required bool colorQty}) {
    final qtyColor = !colorQty
        ? AppTheme.textPrimary
        : (qty < 0 ? AppTheme.red : AppTheme.blue);
    return Row(
      children: [
        Text('Qty. ', style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
        Text('$qty', style: inter(fontSize: 10.6, color: qtyColor)),
        const SizedBox(width: 6),
        if (!colorQty) ...[
          Text('• ', style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
        ],
        Text('Avg. ', style: inter(fontSize: 10.6, color: AppTheme.metaGrey)),
        Text(avg, style: inter(fontSize: 10.6, color: AppTheme.textPrimary)),
      ],
    );
  }

  Widget _prodChip(ProdChip ch) {
    late Color bg, fg;
    late String text;
    switch (ch) {
      case ProdChip.nrml:
        bg = AppTheme.chipPurpleBg;
        fg = AppTheme.chipPurpleText;
        text = 'NRML';
        break;
      case ProdChip.holding:
        bg = AppTheme.chipBlueBg;
        fg = AppTheme.blue;
        text = 'HOLDING';
        break;
      case ProdChip.cnc:
        bg = AppTheme.chipGreyBg;
        fg = AppTheme.textPrimary;
        text = 'CNC';
        break;
    }
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(2)),
      child: Text(text,
          style: inter(fontSize: 10.2, fontWeight: FontWeight.w500, color: fg)), // F12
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
}
