import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'instruments.dart';

/// Best-effort live quotes + instrument search from NSE's public website
/// (no broker needed).
///
/// HONEST LIMITS:
///  - Works only on the installed app (native). On web, browsers block
///    cross-site calls to NSE (CORS), so every fetch returns null and the
///    search falls back to the bundled list. The app then uses simulated ticks.
///  - Coverage, in order of reliability: cash equities (good) > index spot >
///    index/stock options (experimental) > futures/MCX (not fetched -> demo).
///  - NSE changes anti-bot rules often, so any of this can break; on failure we
///    just return null and the app keeps simulated prices. It never crashes.
class LiveQuoteService {
  static const _home = 'https://www.nseindia.com/';
  static const _ua =
      'Mozilla/5.0 (Linux; Android 12) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Mobile Safari/537.36';
  static String? _cookie;

  static const _indexNames = {'NIFTY', 'BANKNIFTY', 'FINNIFTY'};

  static bool get supported => !kIsWeb;

  static bool isEquitySymbol(String symbol, String exchange) {
    final s = symbol.trim().toUpperCase();
    if (exchange != 'NSE') return false;
    if (s.contains(' ')) return false;
    if (s.endsWith('FUT') || s.endsWith('CE') || s.endsWith('PE')) return false;
    if (_indexNames.contains(s)) return false;
    return RegExp(r'^[A-Z0-9&-]+$').hasMatch(s);
  }

  // ───────────────────────── cookie priming ─────────────────────────
  static Future<void> _primeCookie() async {
    try {
      final r = await http
          .get(Uri.parse(_home), headers: {'User-Agent': _ua, 'Accept': 'text/html'})
          .timeout(const Duration(seconds: 6));
      final sc = r.headers['set-cookie'];
      if (sc != null && sc.isNotEmpty) {
        _cookie = sc.split(RegExp(r',(?=[^ ;]+=)')).map((c) => c.split(';').first.trim()).join('; ');
      }
    } catch (_) {}
  }

  static Future<dynamic> _getJson(String url, {String? referer}) async {
    if (kIsWeb) return null;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        if (_cookie == null) await _primeCookie();
        final r = await http.get(Uri.parse(url), headers: {
          'User-Agent': _ua,
          'Accept': 'application/json',
          if (referer != null) 'Referer': referer,
          if (_cookie != null) 'Cookie': _cookie!,
        }).timeout(const Duration(seconds: 8));
        if (r.statusCode == 200 && r.body.isNotEmpty) return jsonDecode(r.body);
        _cookie = null;
      } catch (_) {
        _cookie = null;
      }
    }
    return null;
  }

  // ───────────────────────── search ─────────────────────────
  /// Merge the bundled list with NSE's live autocomplete (native only).
  static Future<List<Instrument>> search(String q) async {
    final local = searchLocal(q);
    if (kIsWeb || q.trim().length < 2) return local;
    try {
      final j = await _getJson(
        'https://www.nseindia.com/api/search/autocomplete?q=${Uri.encodeQueryComponent(q.trim())}',
        referer: 'https://www.nseindia.com/',
      );
      final syms = (j?['symbols'] as List?) ?? const [];
      final seen = local.map((e) => e.symbol).toSet();
      final merged = <Instrument>[...local];
      for (final s in syms) {
        final sym = (s['symbol'] ?? '').toString().toUpperCase();
        final name = (s['symbol_info'] ?? s['symbol'] ?? '').toString();
        if (sym.isEmpty || seen.contains(sym)) continue;
        seen.add(sym);
        merged.add(Instrument(sym, name));
      }
      return merged.take(40).toList();
    } catch (_) {
      return local;
    }
  }

  // ───────────────────────── quotes ─────────────────────────
  static Future<double?> fetchLtp(String symbol) async {
    final sym = Uri.encodeQueryComponent(symbol.trim().toUpperCase());
    final j = await _getJson(
      'https://www.nseindia.com/api/quote-equity?symbol=$sym',
      referer: 'https://www.nseindia.com/get-quotes/equity?symbol=$sym',
    );
    final p = j?['priceInfo']?['lastPrice'];
    if (p is num && p > 0) return p.toDouble();
    return null;
  }

  static Future<double?> fetchIndexLtp(String name) async {
    final j = await _getJson('https://www.nseindia.com/api/allIndices', referer: _home);
    final data = (j?['data'] as List?) ?? const [];
    final want = _indexLabel(name);
    for (final d in data) {
      if ((d['index'] ?? '').toString().toUpperCase() == want) {
        final p = d['last'];
        if (p is num && p > 0) return p.toDouble();
      }
    }
    return null;
  }

  static String _indexLabel(String sym) {
    switch (sym.toUpperCase()) {
      case 'NIFTY':
        return 'NIFTY 50';
      case 'BANKNIFTY':
        return 'NIFTY BANK';
      case 'FINNIFTY':
        return 'NIFTY FINANCIAL SERVICES';
    }
    return sym.toUpperCase();
  }

  /// Experimental option LTP via the option-chain. underlying like NIFTY or a
  /// stock symbol; type is 'CE'/'PE'; strike is the strike price.
  static Future<double?> fetchOptionLtp(String underlying, double strike, String type) async {
    final u = underlying.trim().toUpperCase();
    final isIndex = _indexNames.contains(u);
    final url = isIndex
        ? 'https://www.nseindia.com/api/option-chain-indices?symbol=$u'
        : 'https://www.nseindia.com/api/option-chain-equities?symbol=${Uri.encodeQueryComponent(u)}';
    final j = await _getJson(url, referer: 'https://www.nseindia.com/option-chain');
    final records = (j?['records']?['data'] as List?) ?? const [];
    // nearest matching strike (records are ordered by expiry then strike)
    for (final row in records) {
      final sp = row['strikePrice'];
      if (sp is num && (sp.toDouble() - strike).abs() < 0.5) {
        final leg = row[type.toUpperCase()];
        final p = leg?['lastPrice'];
        if (p is num && p > 0) return p.toDouble();
      }
    }
    return null;
  }
}
