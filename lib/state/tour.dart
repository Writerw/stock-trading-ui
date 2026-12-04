import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_state.dart';
import '../widgets/editors.dart';
import '../widgets/instrument_detail.dart';

/// GlobalKeys attached to real widgets so the tour can spotlight them.
class TourKeys {
  static final portfolioTitle = GlobalKey();
  static final portfolioRow = GlobalKey();
  static final portfolioCard = GlobalKey();
  static final ordersTitle = GlobalKey();
  static final accountTitle = GlobalKey();
  static final fundsRow = GlobalKey();
  static final watchSearch = GlobalKey();
  static final bottomNav = GlobalKey();
}

class TourStep {
  final int? tab; // bottom-nav index to switch to first (null = keep)
  final GlobalKey? target; // widget to spotlight (null = centered card)
  final String title;
  final String body;
  final String? hint; // action hint, e.g. "Long-press here"
  final bool circle;
  final Future<void> Function(BuildContext)? onInteract; // runs when the user taps the spotlight
  final bool isWelcome;
  final bool isFinish;
  final int? navIndex; // highlight a specific bottom-nav item (0..4)
  final bool pullDemo; // show the animated pull-down hint

  const TourStep({
    this.tab,
    this.target,
    required this.title,
    required this.body,
    this.hint,
    this.circle = false,
    this.onInteract,
    this.isWelcome = false,
    this.isFinish = false,
    this.navIndex,
    this.pullDemo = false,
  });
}

class TourController extends ChangeNotifier {
  TourController._();
  static final TourController I = TourController._();

  bool active = false;
  int index = 0;
  List<TourStep> steps = const [];

  /// HomeScreen registers this so the tour can change tabs.
  void Function(int tab)? switchTab;

  TourStep get step => steps[index];

  void start(List<TourStep> s) {
    steps = s;
    index = 0;
    active = true;
    _applyTab();
    notifyListeners();
  }

  void next() {
    if (index < steps.length - 1) {
      index++;
      _applyTab();
      notifyListeners();
    } else {
      finish();
    }
  }

  Future<void> finish() async {
    active = false;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool('tour_done', true);
  }

  void _applyTab() {
    final t = steps[index].tab;
    if (t != null) switchTab?.call(t);
  }

  static Future<bool> seen() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool('tour_done') ?? false;
  }
}

/// The full guided tour.
List<TourStep> buildTourSteps() {
  HoldingItem? firstHolding() =>
      AppState.I.holdings.isNotEmpty ? AppState.I.holdings.first : null;

  return [
    const TourStep(
      isWelcome: true,
      title: 'Welcome to the demo 👋',
      body: 'A quick guided tour. At each step the highlighted spot is live — do the real action (long-press / tap) and the tour moves on, or use Next.',
    ),
    TourStep(
      tab: 0,
      target: TourKeys.bottomNav,
      title: 'Your 5 sections',
      body: 'These tabs switch between Watchlist, Orders, Portfolio, IPO & Bids and your Account.',
    ),
    TourStep(
      tab: 0,
      target: TourKeys.watchSearch,
      title: 'Your watchlist',
      body: 'Search and add instruments to track here. Tap any stock to see details.',
    ),
    const TourStep(
      tab: 2,
      navIndex: 2,
      title: 'Portfolio tab',
      body: 'Your holdings & positions live here — their live P&L updates in real time.',
      circle: true,
    ),
    TourStep(
      tab: 2,
      target: TourKeys.portfolioTitle,
      title: '1. Add a position',
      body: 'Long-press the "Portfolio" title to open the Add form. Try it now.',
      hint: 'Long-press the title',
      onInteract: (c) async {
        showHoldingEditor(c);
      },
    ),
    TourStep(
      tab: 2,
      target: TourKeys.portfolioRow,
      title: '2. Open details',
      body: 'Tap a row to open its detail page — market depth, day range and live P&L.',
      hint: 'Tap the row',
      onInteract: (c) async {
        final h = firstHolding();
        if (h != null) {
          showInstrumentDetail(c,
              symbol: h.symbol, exchange: 'NSE', product: 'CNC', qty: h.qty, avg: h.avg, ltp: () => h.ltp);
        }
      },
    ),
    TourStep(
      tab: 2,
      target: TourKeys.portfolioRow,
      title: '3. Edit everything',
      body: 'Long-press a row to edit it: quantity, avg price, LTP min/max, product (NRML/MIS/CNC) and the 1–10 price-change speed — or delete it.',
      hint: 'Long-press the row',
      onInteract: (c) async {
        final h = firstHolding();
        if (h != null) showHoldingEditor(c, existing: h, index: 0);
      },
    ),
    TourStep(
      tab: 2,
      target: TourKeys.portfolioCard,
      title: '4. Refresh prices',
      body: 'Pull the list down from the top to refresh. Each stock moves on its own within the min/max you set.',
      pullDemo: true,
    ),
    const TourStep(
      tab: 1,
      navIndex: 1,
      title: 'Orders tab',
      body: 'All your orders — Open and Executed — live here.',
      circle: true,
    ),
    TourStep(
      tab: 1,
      target: TourKeys.ordersTitle,
      title: '5. Add an order',
      body: 'Long-press the "Orders" title to add an order — side, product, order type, price and trigger.',
      hint: 'Long-press the title',
      onInteract: (c) async {
        showOrderEditor(c, executedTab: false);
      },
    ),
    TourStep(
      tab: 1,
      target: TourKeys.ordersTitle,
      title: '6. Open vs Executed',
      body: 'Orders has Open and Executed tabs. Long-press any order row to edit or delete it.',
    ),
    const TourStep(
      tab: 4,
      navIndex: 4,
      title: 'Account tab',
      body: 'Your profile, funds, settings — and you can replay this tour from here.',
      circle: true,
    ),
    TourStep(
      tab: 4,
      target: TourKeys.accountTitle,
      title: '7. Your profile',
      body: 'Long-press the "Account" title to edit your name, email and profile photo.',
      hint: 'Long-press the title',
      onInteract: (c) async {
        showAccountEditor(c);
      },
    ),
    TourStep(
      tab: 4,
      target: TourKeys.fundsRow,
      title: '8. Add funds',
      body: 'Open Funds to add money to your balance and see the full margin breakdown.',
    ),
    const TourStep(
      isFinish: true,
      title: "You're all set! ✅",
      body: 'Replay this tour anytime from Account → How to use.',
    ),
  ];
}
