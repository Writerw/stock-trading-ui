import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

/// Zerodha-style instrument detail sheet shown when a position/holding is
/// tapped. Market depth, circuits, volume and OI are generated automatically
/// and the live figures (LTP, P&L, depth prices) refresh on the price tick.
void showInstrumentDetail(
  BuildContext context, {
  required String symbol,
  required String exchange,
  required String product,
  required int qty,
  required double avg,
  required double Function() ltp,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => DraggableScrollableSheet(
      // opens at ~half like real Kite, drag/scroll up to full
      initialChildSize: 0.58,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
        clipBehavior: Clip.antiAlias,
        child: _InstrumentDetail(
          symbol: symbol,
          exchange: exchange,
          product: product,
          qty: qty,
          avg: avg,
          ltpGet: ltp,
          controller: scrollController,
        ),
      ),
    ),
  );
}

class _InstrumentDetail extends StatefulWidget {
  final String symbol;
  final String exchange;
  final String product;
  final int qty;
  final double avg;
  final double Function() ltpGet;
  final ScrollController? controller;
  const _InstrumentDetail({
    required this.symbol,
    required this.exchange,
    required this.product,
    required this.qty,
    required this.avg,
    required this.ltpGet,
    this.controller,
  });

  @override
  State<_InstrumentDetail> createState() => _InstrumentDetailState();
}

class _InstrumentDetailState extends State<_InstrumentDetail> {
  final _rng = Random();
  late final double _prevClose;
  late final double _open;
  late final int _volume;
  late final int _oi;
  late final double _lower;
  late final double _upper;
  late final double _dayLow;
  late final double _dayHigh;
  // live per-row [orders, qty] for the 5 depth levels (random-walked over time)
  late final List<List<int>> _bidMeta; // [orders, qty]
  late final List<List<int>> _offerMeta;
  Timer? _depthTimer;

  @override
  void initState() {
    super.initState();
    final ltp0 = widget.ltpGet();
    _prevClose = ltp0 * (1 - (_rng.nextDouble() * 0.01 - 0.003));
    _open = _prevClose * (1 + (_rng.nextDouble() * 0.006 - 0.003));
    _volume = _rng.nextInt(500000);
    _oi = _rng.nextInt(200000);
    _lower = _prevClose * 0.97;
    _upper = _prevClose * 1.03;
    _dayLow = min(_open, ltp0) * (1 - _rng.nextDouble() * 0.01);
    _dayHigh = max(_open, ltp0) * (1 + _rng.nextDouble() * 0.01);
    _bidMeta = List.generate(5, (_) => [_rng.nextInt(6) + 1, (_rng.nextInt(40) + 1) * 25]);
    _offerMeta = List.generate(5, (_) => [_rng.nextInt(6) + 1, (_rng.nextInt(40) + 1) * 25]);
    // Market depth comes alive: orders + quantity drift like a real order book.
    _depthTimer = Timer.periodic(const Duration(milliseconds: 850), (_) => _stepDepth());
  }

  @override
  void dispose() {
    _depthTimer?.cancel();
    super.dispose();
  }

  // Random-walk the 5 bid/offer levels so the book keeps moving without flicker.
  void _stepDepth() {
    if (!mounted) return;
    setState(() {
      for (final meta in [_bidMeta, _offerMeta]) {
        for (var i = 0; i < meta.length; i++) {
          if (_rng.nextDouble() < 0.12) {
            // a big order appears / clears at this level
            meta[i][0] = _rng.nextInt(9) + 1;
            meta[i][1] = (_rng.nextInt(60) + 1) * 25;
          } else {
            // gentle drift on quantity (±100, in lots of 25)
            final dq = (_rng.nextInt(9) - 4) * 25;
            meta[i][1] = (meta[i][1] + dq).clamp(25, 2000);
            // occasional nudge on order count
            if (_rng.nextDouble() < 0.4) {
              meta[i][0] = (meta[i][0] + (_rng.nextBool() ? 1 : -1)).clamp(1, 12);
            }
          }
        }
      }
    });
  }

  String _f(double v, {int dec = 4}) => groupInr(v, dec: dec);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
        animation: AppState.I,
        builder: (context, _) {
          final ltp = widget.ltpGet();
          final change = ltp - _prevClose;
          final changePct = _prevClose == 0 ? 0.0 : change / _prevClose * 100;
          final cc = change >= 0 ? AppTheme.green : AppTheme.red;
          final dayPnl = (ltp - _prevClose) * widget.qty;
          final pnl = (ltp - widget.avg) * widget.qty;
          final tick = max(0.05, ltp * 0.0006);

          return Column(
            children: [
              // grabber + header
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 8, bottom: 10),
                decoration: BoxDecoration(
                    color: const Color(0xFFD8D8E0), borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.symbol,
                        style: inter(fontSize: 19, fontWeight: FontWeight.w500, color: const Color(0xFF1A1A2E))),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(widget.exchange, style: inter(fontSize: 13.5, color: AppTheme.textSecondary)),
                        const SizedBox(width: 8),
                        Text(_f(ltp), style: inter(fontSize: 13.5, fontWeight: FontWeight.w500, color: cc)),
                        const SizedBox(width: 8),
                        Text('${signed(change, dec: 4)} (${signed(changePct, dec: 2)}%)',
                            style: inter(fontSize: 13.5, color: AppTheme.textPrimary)),
                        const Spacer(),
                        _chip(widget.product),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 0.6, color: AppTheme.divider),
              Expanded(
                child: ListView(
                  controller: widget.controller,
                  padding: EdgeInsets.zero,
                  physics: const ClampingScrollPhysics(),
                  children: [
                    const SizedBox(height: 16),
                    // ADD / EXIT
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        children: [
                          Expanded(child: _bigBtn('ADD', AppTheme.red, null)),
                          const SizedBox(width: 14),
                          Expanded(child: _bigBtn('EXIT', AppTheme.blue, Icons.logout)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        children: [
                          _linkIcon(Icons.bar_chart, 'View chart'),
                          const Spacer(),
                          _linkIcon(Icons.filter_list, 'Option chain'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1, thickness: 0.6, color: AppTheme.divider),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: _linkIcon(Icons.notifications_none, 'Set alert'),
                    ),
                    const SizedBox(height: 16),
                    // market depth
                    _depth(ltp, tick),
                    const SizedBox(height: 8),
                    const Divider(height: 1, thickness: 0.6, color: AppTheme.divider),
                    // Day's range
                    _dayRange(ltp),
                    const SizedBox(height: 8),
                    // stats grid
                    _stat('Open', _f(_open), true),
                    _stat('Prev. close', _f(_prevClose), false),
                    _stat('Volume', '$_volume', true),
                    _stat('Avg. trade price', _f(widget.avg), false),
                    _stat('Last traded quantity', '${_rng.nextInt(5) * 25}', true),
                    _stat('Lower circuit', _f(_lower), false),
                    _stat('Upper circuit', _f(_upper), true),
                    _stat('Open interest', '$_oi', false),
                    const SizedBox(height: 20),
                    // CONVERT POSITION
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: _bigBtn('CONVERT POSITION', AppTheme.blue, null, full: true),
                    ),
                    const SizedBox(height: 22),
                    // Current position
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                      child: Text('Current position',
                          style: inter(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E))),
                    ),
                    _stat('Avg. price', _f(widget.avg), true),
                    _stat('Net qty.', '${widget.qty}', false),
                    _stat('Carry forward qty.', '${widget.qty}', true),
                    _stat("Day's P&L", _f(dayPnl), false, color: dayPnl >= 0 ? AppTheme.green : AppTheme.red),
                    _stat('P&L', _f(pnl), true, color: pnl >= 0 ? AppTheme.green : AppTheme.red),
                    const SizedBox(height: 18),
                    // Sells / Buys
                    _tradeBlock(),
                    const SizedBox(height: 18),
                    // Apps
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                      child: Text('Apps',
                          style: inter(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E))),
                    ),
                    const Divider(height: 1, thickness: 0.6, color: AppTheme.divider),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                      child: Row(
                        children: [
                          const Icon(Icons.flash_on, color: AppTheme.blue, size: 26),
                          const SizedBox(width: 16),
                          Text('Technicals', style: inter(fontSize: 16, color: AppTheme.textPrimary)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          );
        },
      );
  }

  Widget _chip(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(color: AppTheme.chipPurpleBg, borderRadius: BorderRadius.circular(3)),
        child: Text(t, style: inter(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppTheme.chipPurpleText)),
      );

  Widget _bigBtn(String label, Color color, IconData? icon, {bool full = false}) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: inter(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
          if (icon != null) ...[
            const SizedBox(width: 10),
            Icon(icon, size: 20, color: Colors.white),
          ],
        ],
      ),
    );
  }

  Widget _linkIcon(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.blue),
        const SizedBox(width: 10),
        Text(label, style: inter(fontSize: 15.5, fontWeight: FontWeight.w500, color: AppTheme.blue)),
      ],
    );
  }

  Widget _depth(double ltp, double tick) {
    Widget head(String t, {bool right = false}) => Expanded(
          child: Text(t,
              textAlign: right ? TextAlign.right : TextAlign.left,
              style: inter(fontSize: 12.5, color: AppTheme.textSecondary)),
        );
    Widget cell(String t, Color c, {bool right = false}) => Expanded(
          child: Text(t,
              textAlign: right ? TextAlign.right : TextAlign.left,
              style: inter(fontSize: 13, color: c)),
        );
    var bidTot = 0, offTot = 0;
    for (final m in _bidMeta) {
      bidTot += m[1];
    }
    for (final m in _offerMeta) {
      offTot += m[1];
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          Row(children: [
            head('Bid'), head('Orders'), head('Qty', right: true),
            const SizedBox(width: 12),
            head('Offer'), head('Orders'), head('Qty', right: true),
          ]),
          const SizedBox(height: 8),
          for (var i = 0; i < 5; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                cell(_f(ltp - (i + 1) * tick, dec: 2), AppTheme.blue),
                cell('${_bidMeta[i][0]}', AppTheme.blue),
                cell('${_bidMeta[i][1]}', AppTheme.blue, right: true),
                const SizedBox(width: 12),
                cell(_f(ltp + (i + 1) * tick, dec: 2), AppTheme.red),
                cell('${_offerMeta[i][0]}', AppTheme.red),
                cell('${_offerMeta[i][1]}', AppTheme.red, right: true),
              ]),
            ),
          const SizedBox(height: 6),
          Row(children: [
            cell('Total', AppTheme.blue),
            const Spacer(),
            cell('$bidTot', AppTheme.blue, right: true),
            const SizedBox(width: 12),
            cell('Total', AppTheme.red),
            const Spacer(),
            cell('$offTot', AppTheme.red, right: true),
          ]),
        ],
      ),
    );
  }

  Widget _dayRange(double ltp) {
    final span = (_dayHigh - _dayLow);
    final frac = span <= 0 ? 0.5 : ((ltp - _dayLow) / span).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Day's range",
              style: inter(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E))),
          const SizedBox(height: 14),
          Row(
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Low', style: inter(fontSize: 12.5, color: AppTheme.textSecondary)),
                const SizedBox(height: 2),
                Text(_f(_dayLow), style: inter(fontSize: 14, color: AppTheme.textPrimary)),
              ]),
              const Spacer(),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('High', style: inter(fontSize: 12.5, color: AppTheme.textSecondary)),
                const SizedBox(height: 2),
                Text(_f(_dayHigh), style: inter(fontSize: 14, color: AppTheme.textPrimary)),
              ]),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(builder: (c, cons) {
            final w = cons.maxWidth;
            return Stack(children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                    color: const Color(0xFFE3E6EC), borderRadius: BorderRadius.circular(2)),
              ),
              Positioned(
                left: (w - 10) * frac,
                top: -4,
                child: Icon(Icons.arrow_drop_up, size: 18, color: AppTheme.textSecondary),
              ),
            ]);
          }),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, bool alt, {Color? color}) {
    return Container(
      color: alt ? const Color(0xFFF7F8FA) : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Expanded(child: Text(label, style: inter(fontSize: 15, color: AppTheme.textSecondary))),
          Text(value, style: inter(fontSize: 15, color: color ?? AppTheme.textPrimary)),
        ],
      ),
    );
  }

  Widget _tradeBlock() {
    final isSell = widget.qty < 0;
    final q = widget.qty.abs();
    final value = widget.avg * q;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
          child: Text(isSell ? 'Sells' : 'Buys',
              style: inter(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E))),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Expanded(child: Text('${isSell ? 'Sell' : 'Buy'} Qty.', style: inter(fontSize: 12.5, color: AppTheme.textSecondary))),
              Expanded(child: Text('${isSell ? 'Sell' : 'Buy'} price', textAlign: TextAlign.center, style: inter(fontSize: 12.5, color: AppTheme.textSecondary))),
              Expanded(child: Text('${isSell ? 'Sell' : 'Buy'} value', textAlign: TextAlign.right, style: inter(fontSize: 12.5, color: AppTheme.textSecondary))),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Expanded(child: Text('$q', style: inter(fontSize: 15, color: AppTheme.textPrimary))),
              Expanded(child: Text(_f(widget.avg), textAlign: TextAlign.center, style: inter(fontSize: 15, color: AppTheme.textPrimary))),
              Expanded(child: Text(_f(value, dec: 4), textAlign: TextAlign.right, style: inter(fontSize: 15, color: AppTheme.textPrimary))),
            ],
          ),
        ),
      ],
    );
  }
}
