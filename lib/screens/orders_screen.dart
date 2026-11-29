import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../data/orders_data.dart';
import '../theme/app_theme.dart';
import '../widgets/kite_app_bar.dart';
import '../widgets/kite_tabs.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.topSection,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const KiteAppBar(title: 'Orders'),
            KiteTabs(
              tabs: const [
                KiteTab('Open', badge: 6),
                KiteTab('Executed', badge: 5),
                KiteTab('GTT'),
                KiteTab('Baskets'),
                KiteTab('SIP'),
              ],
              selected: _tab,
              onSelect: (i) => setState(() => _tab = i),
            ),
            Expanded(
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
                    Expanded(
                      child: ListView.separated(
                        padding: EdgeInsets.zero,
                        itemCount: openOrders.length,
                        separatorBuilder: (_, __) => const Divider(
                            height: 0.6, thickness: 0.5, color: AppTheme.divider),
                        itemBuilder: (context, i) => _orderRow(openOrders[i]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
          Text(
            'Tradebook',
            style: inter(fontSize: 12.75, fontWeight: FontWeight.w500, color: AppTheme.blue),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(2)),
      child: Text(
        text,
        style: inter(fontSize: 11.5, fontWeight: FontWeight.w500, color: fg), // F13.5
      ),
    );
  }

  Widget _orderRow(OrderItem o) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20.2, 13, 20.5, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // line 1: BUY/SELL chip, qty, time, status
          Row(
            children: [
              _chip(
                o.isBuy ? 'BUY' : 'SELL',
                o.isBuy ? AppTheme.chipBlueBg : AppTheme.chipRedBg,
                o.isBuy ? AppTheme.blue : AppTheme.red,
              ),
              const SizedBox(width: 9.9),
              Text(o.qty, style: inter(fontSize: 11.9, color: AppTheme.textPrimary)), // F14
              const Spacer(),
              const Icon(Icons.access_time, size: 14, color: AppTheme.metaGrey),
              const SizedBox(width: 4),
              Text(o.time, style: inter(fontSize: 11.9, color: AppTheme.metaGrey)),
              const SizedBox(width: 9.5),
              _chip(o.status, AppTheme.chipGreyBg, AppTheme.textPrimary),
            ],
          ),
          const SizedBox(height: 10),
          // line 2: symbol + price
          Row(
            children: [
              Expanded(
                child: Text(o.symbol,
                    style: inter(fontSize: 14, color: AppTheme.textPrimary)), // F16.5
              ),
              Text(o.price, style: inter(fontSize: 14, color: AppTheme.textPrimary)),
            ],
          ),
          const SizedBox(height: 8),
          // line 3: tags + LTP
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(o.tags,
                          overflow: TextOverflow.ellipsis,
                          style: inter(fontSize: 11.5, color: AppTheme.metaGrey)), // F13.5
                    ),
                    if (o.noteIcon != null) ...[
                      const SizedBox(width: 9.5),
                      Icon(o.noteIcon, size: 13, color: AppTheme.metaGrey),
                    ],
                    if (o.noteText != null) ...[
                      const SizedBox(width: 3),
                      Text(o.noteText!,
                          style: inter(fontSize: 11.5, color: AppTheme.metaGrey)),
                    ],
                  ],
                ),
              ),
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: 'LTP ', style: inter(fontSize: 11.9, color: AppTheme.metaGrey)),
                  TextSpan(text: o.ltp, style: inter(fontSize: 11.9, color: AppTheme.textPrimary)),
                ]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
