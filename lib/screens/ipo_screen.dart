import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../data/ipo_data.dart';
import '../theme/app_theme.dart';
import '../widgets/kite_app_bar.dart';
import '../widgets/kite_tabs.dart';

class IpoScreen extends StatefulWidget {
  const IpoScreen({super.key});

  @override
  State<IpoScreen> createState() => _IpoScreenState();
}

class _IpoScreenState extends State<IpoScreen> {
  int _tab = 0;
  int _seg = 0; // Ongoing / Applied / Upcoming

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.topSection,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const KiteAppBar(title: 'IPO & Bids'),
            KiteTabs(
              tabs: const [
                KiteTab('IPO', badge: 1),
                KiteTab('Govt. securities'),
                KiteTab('Auctions'),
                KiteTab('Corporate actions'),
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
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          for (final ipo in ongoingIpos) ...[
                            _ipoRow(ipo),
                            const Divider(
                                height: 0.6, thickness: 0.5, color: AppTheme.divider),
                          ],
                          _viewUpcoming(),
                        ],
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
      padding: const EdgeInsets.fromLTRB(16.4, 9, 12, 9),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppTheme.blue, size: 20),
          const SizedBox(width: 18),
          const RotatedBox(
            quarterTurns: 1,
            child: Icon(Icons.tune, color: AppTheme.blue, size: 19),
          ),
          const Spacer(),
          _seg0('Ongoing', 0),
          _seg0('Applied', 1),
          _seg0('Upcoming', 2),
        ],
      ),
    );
  }

  Widget _seg0(String label, int i) {
    final sel = _seg == i;
    return GestureDetector(
      onTap: () => setState(() => _seg = i),
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(left: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12.6, vertical: 7),
        decoration: BoxDecoration(
          color: sel ? AppTheme.topSection : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: inter(
            fontSize: 11.9, // F14
            fontWeight: sel ? FontWeight.w500 : FontWeight.w400,
            color: sel ? AppTheme.blue : AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _ipoRow(IpoItem ipo) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20.5, 14, 20.2, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ipo.company,
            style: inter(fontSize: 11.9, color: AppTheme.indicesGrey), // F14 #9D9DB1
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                ipo.symbol,
                style: inter(fontSize: 14, color: AppTheme.textPrimary), // F16.5
              ),
              if (ipo.sme) ...[
                const SizedBox(width: 9.9),
                Text(
                  'SME',
                  style: inter(
                      fontSize: 9.8, fontWeight: FontWeight.w500, color: AppTheme.blue), // F11.5
                ),
              ],
              const Spacer(),
              if (ipo.openForApply)
                Container(
                  width: 48.4,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: AppTheme.blue, borderRadius: BorderRadius.circular(3)),
                  child: Text(
                    'Apply',
                    style: inter(
                        fontSize: 12.3, fontWeight: FontWeight.w500, color: Colors.white), // F14.5
                  ),
                )
              else
                Container(
                  width: 64,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: AppTheme.chipGreyBg,
                      borderRadius: BorderRadius.circular(3)),
                  child: Text(
                    'CLOSED',
                    style: inter(
                        fontSize: 11.9, fontWeight: FontWeight.w500, color: AppTheme.textPrimary), // F14
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  ipo.priceBand,
                  style: inter(fontSize: 11.9, color: AppTheme.textPrimary),
                ),
              ),
              Text(
                ipo.dates,
                style: inter(fontSize: 11.9, color: AppTheme.textPrimary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _viewUpcoming() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.4, 16, 16.4, 16),
      child: Row(
        children: [
          Text(
            'View upcoming IPOs',
            style: inter(
                fontSize: 14.5, fontWeight: FontWeight.w500, color: AppTheme.blue), // F17
          ),
          const SizedBox(width: 12),
          const Icon(Icons.arrow_forward, size: 17.7, color: AppTheme.blue),
        ],
      ),
    );
  }
}
