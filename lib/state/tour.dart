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
      body: 'Take a quick 60-second tour to learn how to add positions and get around the app.',
    ),
    TourStep(
      tab: 2,
      target: TourKeys.portfolioTitle,
      title: 'Add a position',
      body: 'Long-press the screen title to add a new position or holding.',
      hint: 'Long-press here',
      onInteract: (c) => showHoldingEditor(c),
    ),
    TourStep(
      tab: 2,
      target: TourKeys.portfolioRow,
      title: 'Open details',
      body: 'Tap any row to see its full detail page — depth, day range and P&L.',
      hint: 'Tap here',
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
      title: 'Edit or delete',
      body: 'Long-press a row to edit its values or delete it.',
      hint: 'Long-press here',
      onInteract: (c) async {
        final h = firstHolding();
        if (h != null) showHoldingEditor(c, existing: h, index: 0);
      },
    ),
    const TourStep(
      tab: 2,
      target: TourKeys.portfolioCard,
      title: 'Refresh prices',
      body: 'Pull the list down from the top to refresh live prices anytime.',
    ),
    const TourStep(
      tab: 1,
      target: TourKeys.ordersTitle,
      title: 'Orders',
      body: 'Long-press the title to add an order; long-press any order to edit it. Open & Executed are separate tabs.',
    ),
    const TourStep(
      tab: 4,
      target: TourKeys.accountTitle,
      title: 'Your profile',
      body: "Long-press the \"Account\" title to edit your name, email and photo.",
    ),
    const TourStep(
      tab: 4,
      target: TourKeys.fundsRow,
      title: 'Add funds',
      body: 'Open Funds to add money to your balance and see your margin breakdown.',
    ),
    const TourStep(
      isFinish: true,
      title: "You're all set! ✅",
      body: 'You can replay this tour anytime from Account → How to use.',
    ),
  ];
}
