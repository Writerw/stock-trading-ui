import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/kite_app_bar.dart';
import '../widgets/kite_tabs.dart';
import '../widgets/editors.dart';
import '../state/tour.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  int _tab = 0; // 0 Open, 1 Executed, 2 GTT, 3 Baskets, 4 SIP

  bool get _isExecuted => _tab == 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.topSection,
      body: SafeArea(
        bottom: false,
        child: AnimatedBuilder(
          animation: AppState.I,
          builder: (context, _) {
            final s = AppState.I;
            final List<OrderEntry> list =
                _tab == 0 ? s.openOrders : (_tab == 1 ? s.executedOrders : const []);
            return Column(
              children: [
                GestureDetector(
                  key: TourKeys.ordersTitle,
                  behavior: HitTestBehavior.opaque,
                  onLongPress: () {
                    if (_tab <= 1) showOrderEditor(context, executedTab: _isExecuted);
                  },
                  child: const KiteAppBar(title: 'Orders'),
                ),
                KiteTabs(
                  tabs: [
                    KiteTab('Open', badge: s.openOrders.length),
                    KiteTab('Executed', badge: s.executedOrders.length),
                    const KiteTab('GTT'),
                    const KiteTab('Baskets'),
                    const KiteTab('SIP'),
                  ],
                  selected: _tab,
                  onSelect: (i) => setState(() => _tab = i),
                ),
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
                          ConstrainedBox(
                            constraints: BoxConstraints(minHeight: constraints.maxHeight),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: AppTheme.surface,
                                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  _toolbar(),
                                  const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
                                  if (_tab > 1)
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(24, 70, 24, 24),
                                      child: _empty('Nothing here yet.'),
                                    )
                                  else if (list.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(24, 70, 24, 24),
                                      child: _empty('No orders.\nLong-press the title to add one.'),
                                    )
                                  else
                                    for (int i = 0; i < list.length; i++) ...[
                                      if (i > 0)
                                        const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
                                      _orderRow(list[i], i),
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
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _empty(String msg) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(msg,
              textAlign: TextAlign.center,
              style: inter(fontSize: 13.5, color: AppTheme.textSecondary)),
        ),
      );

  Widget _toolbar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20.2, 11, 20.5, 11),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppTheme.blue, size: 20),
          const SizedBox(width: 18),
          const RotatedBox(
            quarterTurns: 1,
            child: Icon(Icons.tune, color: AppTheme.blue, size: 19),
          ),
          const Spacer(),
          const Icon(Icons.radio_button_checked, color: AppTheme.blue, size: 16),
          const SizedBox(width: 6),
          Text('Tradebook',
              style: inter(fontSize: 12.75, fontWeight: FontWeight.w500, color: AppTheme.blue)),
        ],
      ),
    );
  }

  Widget _chip(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(2)),
      child: Text(text, style: inter(fontSize: 11.5, fontWeight: FontWeight.w500, color: fg)),
    );
  }

  Widget _orderRow(OrderEntry o, int i) {
    final statusBg = o.executed ? AppTheme.pillGreenBg : AppTheme.chipGreyBg;
    final statusFg = o.executed ? AppTheme.green : AppTheme.textPrimary;
    return InkWell(
      onLongPress: () =>
          showOrderEditor(context, existing: o, index: i, executedTab: _isExecuted),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20.2, 13, 20.5, 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _chip(
                  o.buy ? 'BUY' : 'SELL',
                  o.buy ? AppTheme.chipBlueBg : AppTheme.chipRedBg,
                  o.buy ? AppTheme.blue : AppTheme.red,
                ),
                const SizedBox(width: 9.9),
                Text(o.qtyStr, style: inter(fontSize: 11.9, color: AppTheme.textPrimary)),
                const Spacer(),
                const Icon(Icons.access_time, size: 14, color: AppTheme.metaGrey),
                const SizedBox(width: 4),
                Text(o.time, style: inter(fontSize: 11.9, color: AppTheme.metaGrey)),
                const SizedBox(width: 9.5),
                _chip(o.status, statusBg, statusFg),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(o.symbol, style: inter(fontSize: 14, color: AppTheme.textPrimary)),
                ),
                Text(o.priceStr, style: inter(fontSize: 14, color: AppTheme.textPrimary)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(o.tags,
                      overflow: TextOverflow.ellipsis,
                      style: inter(fontSize: 11.5, color: AppTheme.metaGrey)),
                ),
                Text.rich(TextSpan(children: [
                  TextSpan(text: 'LTP ', style: inter(fontSize: 11.9, color: AppTheme.metaGrey)),
                  TextSpan(text: groupInr(o.ltp), style: inter(fontSize: 11.9, color: AppTheme.textPrimary)),
                ])),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
