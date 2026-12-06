import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

/// Best-effort live quote fetch from NSE's public website (no broker needed).
///
/// IMPORTANT / honest limits:
///  - Works ONLY on the installed app (native). On web it returns null because
///    browsers block cross-site calls to NSE (CORS). So web always falls back
///    to the built-in simulated ticks.
///  - Covers cash equities only (e.g. ALEMBICLTD, IDEA). F&O / MCX / CDS are
///    not fetched here.
///  - NSE actively changes its anti-bot rules, so this can break without
///    warning. Every call is wrapped so a failure just returns null and the
///    app keeps using simulated prices — it never looks broken.
class LiveQuoteService {
  static const _home = 'https://www.nseindia.com/';
  static const _ua =
      'Mozilla/5.0 (Linux; Android 12) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Mobile Safari/537.36';
  static String? _cookie;

  /// True only where a live fetch is even attempted (native, not web).
  static bool get supported => !kIsWeb;

  /// Is this an NSE cash-equity symbol we can fetch? (skip F&O / futures / MCX)
  static bool isEquitySymbol(String symbol, String exchange) {
    final s = symbol.trim().toUpperCase();
    if (exchange != 'NSE') return false;
    if (s.contains(' ')) return false;
    if (s.endsWith('FUT') || s.endsWith('CE') || s.endsWith('PE')) return false;
    return RegExp(r'^[A-Z0-9&-]+$').hasMatch(s);
  }

  static Future<void> _primeCookie() async {
    try {
      final r = await http
          .get(Uri.parse(_home), headers: {'User-Agent': _ua, 'Accept': 'text/html'})
          .timeout(const Duration(seconds: 6));
      final sc = r.headers['set-cookie'];
      if (sc != null && sc.isNotEmpty) {
        // keep only name=value pairs, joined
        _cookie = sc.split(RegExp(r',(?=[^ ;]+=)')).map((c) => c.split(';').first.trim()).join('; ');
      }
    } catch (_) {/* ignore */}
  }

  /// Returns the live last-traded price, or null on any failure.
  static Future<double?> fetchLtp(String symbol) async {
    if (kIsWeb) return null;
    final sym = Uri.encodeQueryComponent(symbol.trim().toUpperCase());
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        if (_cookie == null) await _primeCookie();
        final r = await http.get(
          Uri.parse('https://www.nseindia.com/api/quote-equity?symbol=$sym'),
          headers: {
            'User-Agent': _ua,
            'Accept': 'application/json',
            'Referer': 'https://www.nseindia.com/get-quotes/equity?symbol=$sym',
            if (_cookie != null) 'Cookie': _cookie!,
          },
        ).timeout(const Duration(seconds: 7));
        if (r.statusCode == 200) {
          final j = jsonDecode(r.body);
          final p = j['priceInfo']?['lastPrice'];
          if (p is num && p > 0) return p.toDouble();
        }
        // stale/blocked cookie -> clear and retry once
        _cookie = null;
      } catch (_) {
        _cookie = null;
      }
    }
    return null;
  }
}
