import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../data/dummy_data.dart';
import '../theme/app_theme.dart';
import '../widgets/kite_app_bar.dart';
import '../widgets/kite_tabs.dart';
import '../widgets/stock_tile.dart';
import '../state/tour.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.topSection,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const KiteAppBar(title: 'Watchlist'),
            KiteTabs(
              tabs: const [
                KiteTab('Nifty 50'),
                KiteTab('Nifty 50 (Group...'),
                KiteTab('Major Indices', lock: true),
              ],
              selected: _selectedTab,
              onSelect: (i) => setState(() => _selectedTab = i),
              tabPadding: 13,
              underlineWidth: 35,
              trailing: _layersButton(),
            ),
            KeyedSubtree(key: TourKeys.watchSearch, child: _searchBand()),
            // White content panel holding the "+ New group" row and the box
            Expanded(
              child: Container(
                color: AppTheme.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _newGroupRow(),
                    Expanded(child: _defaultBox()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _layersButton() {
    return Padding(
      padding: const EdgeInsets.only(right: 11.8, left: 2),
      child: SizedBox(
        width: 38,
        height: 38,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                  color: AppTheme.layersBtn, shape: BoxShape.circle),
              child: const Icon(Icons.layers_outlined,
                  color: AppTheme.blue, size: 20),
            ),
            Positioned(
              right: 4,
              top: 4,
              child: Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                    color: AppTheme.layersBtn, shape: BoxShape.circle),
                child: const Icon(Icons.add, color: AppTheme.blue, size: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Search card floating over the grey band (no divider before the filter)
  Widget _searchBand() {
    return Container(
      color: AppTheme.topSection,
      padding: const EdgeInsets.fromLTRB(14.5, 4, 14.5, 7.6),
      child: Material(
        elevation: 1.5,
        borderRadius: BorderRadius.circular(5),
        shadowColor: Colors.black.withOpacity(0.12),
        child: Container(
          height: 45.3,
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Row(
            children: [
              const SizedBox(width: 13.7),
              const Icon(Icons.search, color: AppTheme.searchHint, size: 19.8),
              const SizedBox(width: 9.9),
              Expanded(
                child: Text(
                  'Search & add',
                  style: inter(
                      fontSize: 12.3, color: AppTheme.searchHint), // F14.5
                ),
              ),
              Text(
                '25/250',
                style: inter(
                    fontSize: 11.9, color: AppTheme.searchHint), // F14
              ),
              const SizedBox(width: 12),
              const Icon(Icons.tune, color: AppTheme.textPrimary, size: 19),
              const SizedBox(width: 10.7),
            ],
          ),
        ),
      ),
    );
  }

  Widget _newGroupRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10.7, 8, 15.2, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const Icon(Icons.add, size: 16, color: AppTheme.blue),
          const SizedBox(width: 3),
          Text(
            'New group',
            style: inter(
                fontSize: 12.75, fontWeight: FontWeight.w400, color: AppTheme.blue), // F15
          ),
        ],
      ),
    );
  }

  // Bordered "Default" box: blue left edge, pinned header, rows scroll inside.
  Widget _defaultBox() {
    return Container(
      margin: const EdgeInsets.fromLTRB(10.7, 0, 10.7, 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: const Color(0xFFE5E8F0), width: 1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 3.6, color: const Color(0xFFA7BBF9)),
            Expanded(
              child: Column(
                children: [
                  _boxHeader(),
                  const Divider(height: 0.6, thickness: 0.6, color: AppTheme.divider),
                  Expanded(
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      itemCount: dummyStocks.length,
                      separatorBuilder: (_, __) => const Divider(
                          height: 0.6, thickness: 0.6, color: AppTheme.divider),
                      itemBuilder: (_, i) => StockTile(stock: dummyStocks[i]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _boxHeader() {
    return SizedBox(
      height: 28.6,
      child: Padding(
        padding: const EdgeInsets.only(left: 11.4, right: 12.6),
        child: Row(
          children: [
            Text(
              'Default ',
              style: inter(
                  fontSize: 10.6, // F12.5
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF464654)),
            ),
            Text(
              '(25)',
              style: inter(
                  fontSize: 10.6,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF9E9EB1)),
            ),
            const Spacer(),
            const Icon(Icons.add, size: 17.7, color: AppTheme.textPrimary),
            const SizedBox(width: 12),
            const Icon(Icons.crop_free, size: 13.7, color: AppTheme.textPrimary),
          ],
        ),
      ),
    );
  }
}
