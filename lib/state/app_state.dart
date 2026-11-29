import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';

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
  DateTime nextTick;

  HoldingItem({
    required this.symbol,
    required this.qty,
    required this.avg,
    required this.prevClose,
    required this.ltp,
    required this.ltpMin,
    required this.ltpMax,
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
  }) : nextTick = DateTime.now();

  double get pnl => (ltp - avg) * qty;
  bool get up => pnl >= 0;
}

/// Single app-wide mutable store. Access via AppState.I.
class AppState extends ChangeNotifier {
  AppState._() {
    _seed();
    _startTicker();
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

  final List<HoldingItem> holdings = [];
  final List<PositionItem> positions = [];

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
  void setAccount(String name, String email) {
    accountName = name;
    accountEmail = email;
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

  Duration _randGap() =>
      Duration(milliseconds: 1500 + _rng.nextInt(8500)); // 1.5s–10s

  double _randIn(double a, double b) {
    if (b <= a) return a;
    return a + _rng.nextDouble() * (b - a);
  }

  void _tick() {
    final now = DateTime.now();
    var changed = false;
    for (final h in holdings) {
      if (now.isAfter(h.nextTick)) {
        h.ltp = _randIn(h.ltpMin, h.ltpMax);
        h.nextTick = now.add(_randGap());
        changed = true;
      }
    }
    for (final p in positions) {
      if (now.isAfter(p.nextTick)) {
        p.ltp = _randIn(p.ltpMin, p.ltpMax);
        p.nextTick = now.add(_randGap());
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
      PositionItem(symbol: 'NIFTY2351118700CE', exchange: 'NFO', qty: -50, avg: 1.65, ltp: 2.65, ltpMin: 1.0, ltpMax: 4.0, product: 'NRML'),
      PositionItem(symbol: 'GOLDPETAL23MAYFUT', exchange: 'MCX', qty: 1, avg: 6134.00, ltp: 6138.00, ltpMin: 6120, ltpMax: 6160, product: 'NRML'),
      PositionItem(symbol: 'IDFCFIRSTB', exchange: 'NSE', qty: 1, avg: 64.70, ltp: 64.45, ltpMin: 64.0, ltpMax: 66.0, product: 'CNC'),
    ]);
  }
}
