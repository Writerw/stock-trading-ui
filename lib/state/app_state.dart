import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'live_quote_service.dart';
import 'instruments.dart';

/// Indian-grouped number formatting: 1,00,000.00 / 13,228.55 / 64.25
String groupInr(double v, {int dec = 2}) {
  final neg = v < 0;
  final s = v.abs().toStringAsFixed(dec);
  final dot = s.indexOf('.');
  final intp = dot >= 0 ? s.substring(0, dot) : s;
  final frac = dot >= 0 ? s.substring(dot) : '';
  String out;
  if (intp.length <= 3) {
    out = intp;
  } else {
    final last3 = intp.substring(intp.length - 3);
    var rest = intp.substring(0, intp.length - 3);
    rest = rest.replaceAllMapped(RegExp(r'(\d)(?=(\d\d)+$)'), (m) => '${m[1]},');
    out = '$rest,$last3';
  }
  return '${neg ? '-' : ''}$out$frac';
}

/// "+605.15" / "-4.80"  (signed)
String signed(double v, {int dec = 2}) =>
    '${v >= 0 ? '+' : '-'}${groupInr(v.abs(), dec: dec)}';

class HoldingItem {
  String symbol;
  int qty;
  double avg;
  double prevClose;
  double ltp;
  double ltpMin;
  double ltpMax;
  int speed; // 1 (slow) .. 10 (fast)
  DateTime nextTick;

  HoldingItem({
    required this.symbol,
    required this.qty,
    required this.avg,
    required this.prevClose,
    required this.ltp,
    required this.ltpMin,
    required this.ltpMax,
    this.speed = 5,
  }) : nextTick = DateTime.now();

  double get invested => avg * qty;
  double get current => ltp * qty;
  double get pnl => current - invested;
  double get pnlPct => invested == 0 ? 0 : pnl / invested * 100;
  double get dayChange => (ltp - prevClose) * qty;
  double get dayPct => prevClose == 0 ? 0 : (ltp - prevClose) / prevClose * 100;
  bool get up => pnl >= 0;
}

class PositionItem {
  String symbol;
  String exchange;
  int qty;
  double avg;
  double ltp;
  double ltpMin;
  double ltpMax;
  String product; // NRML / MIS / CNC / HOLDING
  bool weekly; // shows the blue "W" badge after the expiry day
  int speed; // 1 (slow) .. 10 (fast)
  DateTime nextTick;

  PositionItem({
    required this.symbol,
    required this.exchange,
    required this.qty,
    required this.avg,
    required this.ltp,
    required this.ltpMin,
    required this.ltpMax,
    required this.product,
    this.weekly = false,
    this.speed = 5,
  }) : nextTick = DateTime.now();

  double get pnl => (ltp - avg) * qty;
  bool get up => pnl >= 0;
}

/// An order row (Open or Executed tab).
class OrderEntry {
  String symbol;
  String exchange; // NSE / BSE / CDS / NFO / MCX
  bool buy;
  int qtyFilled;
  int qtyTotal;
  String product; // CNC / MIS / NRML / CO
  String orderType; // LIMIT / MARKET / SL / SL-M
  double price;
  double trigger;
  double ltp;
  String time; // "13:39:12"
  bool executed; // false = Open tab, true = Executed tab

  OrderEntry({
    required this.symbol,
    required this.exchange,
    required this.buy,
    required this.qtyFilled,
    required this.qtyTotal,
    required this.product,
    required this.orderType,
    required this.price,
    required this.trigger,
    required this.ltp,
    required this.time,
    this.executed = false,
  });

  String get status => executed ? 'COMPLETE' : 'OPEN';
  String get qtyStr => '$qtyFilled/$qtyTotal';
  String get priceStr => trigger > 0
      ? '${price.toStringAsFixed(2)} / ${trigger.toStringAsFixed(2)} trg.'
      : price.toStringAsFixed(2);
  String get tags => '$exchange   $product   $orderType';
}

/// Single app-wide mutable store. Access via AppState.I.
class AppState extends ChangeNotifier {
  AppState._() {
    _seed();
    _startTicker();
    _loadPrefs();
  }
  static final AppState I = AppState._();

  // ── Funds ──
  double availableMargin = 100000;
  double availableCash = 100000;
  double usedMargin = 0;
  double openingBalance = 100000;
  double payin = 0;
  double payout = 0;

  // ── Account ──
  String accountName = 'Demo User';
  String accountEmail = 'demo@zerodha.com';
  String clientId = 'AB1234';
  Uint8List? accountImage; // profile picture from gallery

  // ── Live market data (beta) ──
  bool liveData = false;
  final Set<String> _liveSymbols = {}; // symbols currently driven by real prices
  Timer? _liveTimer;

  // ── App branding (in-app only; Android launcher icon is build-time) ──
  String appName = 'Stock App';
  Uint8List? appIcon;

  final List<HoldingItem> holdings = [];
  final List<PositionItem> positions = [];
  final List<OrderEntry> openOrders = [];
  final List<OrderEntry> executedOrders = [];

  Timer? _timer;
  final Random _rng = Random();

  // ── Funds actions ──
  void addFunds(double amt) {
    if (amt <= 0) return;
    availableMargin += amt;
    availableCash += amt;
    openingBalance += amt;
    payin += amt;
    notifyListeners();
  }

  void withdraw(double amt) {
    if (amt <= 0) return;
    final take = amt > availableCash ? availableCash : amt;
    availableMargin -= take;
    availableCash -= take;
    payout += take;
    notifyListeners();
  }

  // ── Account actions ──
  void setAccount(String name, String email, {String? clientId, Uint8List? image}) {
    accountName = name;
    accountEmail = email;
    if (clientId != null && clientId.trim().isNotEmpty) {
      this.clientId = clientId.trim();
      SharedPreferences.getInstance().then((p) => p.setString('client_id', this.clientId)).ignore();
    }
    if (image != null) accountImage = image;
    notifyListeners();
  }

  // ── Live data (beta): toggle + background fetch ──
  Future<void> _loadPrefs() async {
    try {
      final p = await SharedPreferences.getInstance();
      liveData = p.getBool('live_data') ?? false;
      final cid = p.getString('client_id');
      if (cid != null && cid.isNotEmpty) clientId = cid;
    } catch (_) {}
    if (liveData) _startLive();
    notifyListeners();
  }

  Future<void> setLiveData(bool v) async {
    liveData = v;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool('live_data', v);
    } catch (_) {}
    if (v) {
      _startLive();
    } else {
      _liveTimer?.cancel();
      _liveSymbols.clear(); // simulated ticks resume for everything
    }
    notifyListeners();
  }

  void _startLive() {
    if (!LiveQuoteService.supported) return; // web: no real fetch, stays simulated
    _liveTimer?.cancel();
    _fetchLive(); // immediate
    _liveTimer = Timer.periodic(const Duration(seconds: 20), (_) => _fetchLive());
  }

  Future<void> _fetchLive() async {
    if (!liveData || !LiveQuoteService.supported) return;
    var changed = false;
    for (final h in holdings) {
      final p = await _quoteFor(h.symbol, 'NSE');
      if (p != null) {
        h.ltp = p;
        _liveSymbols.add(h.symbol);
        changed = true;
      }
    }
    for (final pos in positions) {
      final p = await _quoteFor(pos.symbol, pos.exchange);
      if (p != null) {
        pos.ltp = p;
        _liveSymbols.add(pos.symbol);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  // Route a symbol to the right NSE fetch; null => keep simulated.
  Future<double?> _quoteFor(String symbol, String exchange) async {
    final s = symbol.trim().toUpperCase();
    if (exchange == 'MCX' || exchange == 'CDS') return null; // no free live source
    // index spot
    if (const {'NIFTY', 'BANKNIFTY', 'FINNIFTY'}.contains(s)) {
      return LiveQuoteService.fetchIndexLtp(s);
    }
    // options (… CE / … PE)
    if (s.endsWith('CE') || s.endsWith('PE')) {
      final o = _parseOption(s);
      if (o != null) return LiveQuoteService.fetchOptionLtp(o.$1, o.$2, o.$3);
      return null;
    }
    // futures — no reliable free parse, keep simulated
    if (s.endsWith('FUT')) return null;
    // cash equity
    if (LiveQuoteService.isEquitySymbol(symbol, exchange)) {
      return LiveQuoteService.fetchLtp(symbol);
    }
    return null;
  }

  // "NIFTY 14th MAR 24200 PE" / "RELIANCE24200CE" -> (underlying, strike, type)
  (String, double, String)? _parseOption(String sym) {
    final type = sym.endsWith('CE') ? 'CE' : (sym.endsWith('PE') ? 'PE' : null);
    if (type == null) return null;
    final body = sym.substring(0, sym.length - 2);
    final um = RegExp(r'^([A-Z]+)').firstMatch(body);
    final nums = RegExp(r'(\d{2,6})').allMatches(body).toList();
    if (um == null || nums.isEmpty) return null;
    final strike = double.tryParse(nums.last.group(1)!);
    if (strike == null) return null;
    return (um.group(1)!, strike, type);
  }

  // Auto-load a curated set of popular NSE stocks (for the Live list).
  void loadPopular() {
    final have = holdings.map((h) => h.symbol.toUpperCase()).toSet();
    for (final sym in kPopular) {
      if (have.contains(sym)) continue;
      holdings.add(HoldingItem(
        symbol: sym,
        qty: 1,
        avg: 100,
        prevClose: 100,
        ltp: 100,
        ltpMin: 98,
        ltpMax: 102,
      ));
    }
    notifyListeners();
    if (liveData) _fetchLive(); // pull real prices right away (native)
  }

  void setApp(String name, Uint8List? icon) {
    if (name.trim().isNotEmpty) appName = name.trim();
    if (icon != null) appIcon = icon;
    notifyListeners();
  }

  // ── Orders actions ──
  List<OrderEntry> ordersFor(bool executed) => executed ? executedOrders : openOrders;

  void addOrder(OrderEntry o) {
    (o.executed ? executedOrders : openOrders).add(o);
    notifyListeners();
  }

  void updateOrder(bool executed, int i, OrderEntry o) {
    final from = executed ? executedOrders : openOrders;
    // allow moving between Open/Executed if the flag changed
    if (o.executed != executed) {
      from.removeAt(i);
      (o.executed ? executedOrders : openOrders).add(o);
    } else {
      from[i] = o;
    }
    notifyListeners();
  }

  void removeOrder(bool executed, int i) {
    (executed ? executedOrders : openOrders).removeAt(i);
    notifyListeners();
  }

  // ── Holdings / Positions actions ──
  void addHolding(HoldingItem h) {
    holdings.add(h);
    notifyListeners();
  }

  void updateHolding(int i, HoldingItem h) {
    holdings[i] = h;
    notifyListeners();
  }

  void removeHolding(int i) {
    holdings.removeAt(i);
    notifyListeners();
  }

  void addPosition(PositionItem p) {
    positions.add(p);
    notifyListeners();
  }

  void updatePosition(int i, PositionItem p) {
    positions[i] = p;
    notifyListeners();
  }

  void removePosition(int i) {
    positions.removeAt(i);
    notifyListeners();
  }

  // ── Holdings totals (live) ──
  double get holdingsInvested =>
      holdings.fold(0.0, (s, h) => s + h.invested);
  double get holdingsCurrent => holdings.fold(0.0, (s, h) => s + h.current);
  double get holdingsPnl => holdingsCurrent - holdingsInvested;
  double get holdingsPnlPct =>
      holdingsInvested == 0 ? 0 : holdingsPnl / holdingsInvested * 100;
  double get holdingsDayPnl => holdings.fold(0.0, (s, h) => s + h.dayChange);
  double get holdingsPrevValue =>
      holdings.fold(0.0, (s, h) => s + h.prevClose * h.qty);
  double get holdingsDayPct =>
      holdingsPrevValue == 0 ? 0 : holdingsDayPnl / holdingsPrevValue * 100;

  double get positionsTotalPnl => positions.fold(0.0, (s, p) => s + p.pnl);

  // ── Live ticker: each instrument updates at its own random 1.5–10s cadence ──
  void _startTicker() {
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  // Interval between ticks for one instrument, driven by its speed (1..10).
  Duration _randGap(int speed) {
    final t = ((speed.clamp(1, 10)) - 1) / 9.0; // 0 slow .. 1 fast
    final lo = (6000 + (300 - 6000) * t).round(); // 6s slow -> 0.3s fast
    final hi = (14000 + (1200 - 14000) * t).round(); // 14s slow -> 1.2s fast
    final span = (hi - lo).clamp(1, 1 << 30);
    // ÷1.5 => ~50% faster updates across the board
    return Duration(milliseconds: ((lo + _rng.nextInt(span)) / 1.5).round());
  }

  double _randIn(double a, double b) {
    if (b <= a) return a;
    return a + _rng.nextDouble() * (b - a);
  }

  // Immediately re-roll every price (used by pull-to-refresh).
  void refreshNow() {
    for (final h in holdings) {
      h.ltp = _randIn(h.ltpMin, h.ltpMax);
    }
    for (final p in positions) {
      p.ltp = _randIn(p.ltpMin, p.ltpMax);
    }
    notifyListeners();
  }

  void _tick() {
    final now = DateTime.now();
    var changed = false;
    for (final h in holdings) {
      if (_liveSymbols.contains(h.symbol)) continue; // real price owns this one
      if (now.isAfter(h.nextTick)) {
        h.ltp = _randIn(h.ltpMin, h.ltpMax);
        h.nextTick = now.add(_randGap(h.speed));
        changed = true;
      }
    }
    for (final p in positions) {
      if (_liveSymbols.contains(p.symbol)) continue; // real price owns this one
      if (now.isAfter(p.nextTick)) {
        p.ltp = _randIn(p.ltpMin, p.ltpMax);
        p.nextTick = now.add(_randGap(p.speed));
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void _seed() {
    holdings.addAll([
      HoldingItem(symbol: 'ALEMBICLTD', qty: 2, avg: 66.65, prevClose: 64.75, ltp: 64.25, ltpMin: 63.5, ltpMax: 65.2),
      HoldingItem(symbol: 'BHEL', qty: 43, avg: 64.92, prevClose: 81.62, ltp: 79.00, ltpMin: 77.5, ltpMax: 80.8),
      HoldingItem(symbol: 'GAIL', qty: 16, avg: 98.17, prevClose: 107.46, ltp: 106.95, ltpMin: 105.5, ltpMax: 108.5),
      HoldingItem(symbol: 'IDEA', qty: 11, avg: 6.98, prevClose: 6.92, ltp: 6.83, ltpMin: 6.6, ltpMax: 7.1),
      HoldingItem(symbol: 'IDFC', qty: 11, avg: 80.24, prevClose: 90.38, ltp: 90.03, ltpMin: 88.5, ltpMax: 92.0),
    ]);
    positions.addAll([
      PositionItem(symbol: 'NIFTY 14th MAR 24200 PE', exchange: 'NFO', qty: 50, avg: 45.20, ltp: 49.00, ltpMin: 40, ltpMax: 55, product: 'NRML', weekly: true),
      PositionItem(symbol: 'GOLDPETAL23MAYFUT', exchange: 'MCX', qty: 1, avg: 6134.00, ltp: 6138.00, ltpMin: 6120, ltpMax: 6160, product: 'NRML'),
      PositionItem(symbol: 'IDFCFIRSTB', exchange: 'NSE', qty: 1, avg: 64.70, ltp: 64.45, ltpMin: 64.0, ltpMax: 66.0, product: 'CNC'),
    ]);
    openOrders.addAll([
      OrderEntry(symbol: 'PNB', exchange: 'NSE', buy: false, qtyFilled: 0, qtyTotal: 1, product: 'CO', orderType: 'SL-M', price: 0.00, trigger: 48.50, ltp: 49.30, time: '13:39:12'),
      OrderEntry(symbol: 'INFY', exchange: 'NSE', buy: true, qtyFilled: 0, qtyTotal: 1, product: 'CO', orderType: 'LIMIT', price: 49.50, trigger: 48.50, ltp: 1246.90, time: '13:39:12'),
      OrderEntry(symbol: 'SBIN', exchange: 'BSE', buy: true, qtyFilled: 0, qtyTotal: 1, product: 'MIS', orderType: 'SL', price: 585.00, trigger: 585.00, ltp: 586.50, time: '13:32:12'),
      OrderEntry(symbol: 'VEDL', exchange: 'NSE', buy: true, qtyFilled: 0, qtyTotal: 1, product: 'CNC', orderType: 'SL-M', price: 0.00, trigger: 290.00, ltp: 279.45, time: '13:29:52'),
    ]);
    executedOrders.addAll([
      OrderEntry(symbol: 'RELIANCE', exchange: 'NSE', buy: true, qtyFilled: 5, qtyTotal: 5, product: 'CNC', orderType: 'MARKET', price: 2456.75, trigger: 0, ltp: 2460.10, time: '09:45:02', executed: true),
      OrderEntry(symbol: 'TATAMOTORS', exchange: 'NSE', buy: false, qtyFilled: 10, qtyTotal: 10, product: 'MIS', orderType: 'LIMIT', price: 512.30, trigger: 0, ltp: 511.80, time: '10:12:44', executed: true),
    ]);
  }
}
