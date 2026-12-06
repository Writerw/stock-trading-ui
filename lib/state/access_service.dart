import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Talks to the Cloudflare Pages Function API (_worker.js) backed by KV.
/// The app only does PUBLIC reads: /api/config (skip flag) and /api/validate
/// (is this access key valid). There is NO admin code or PIN in the app —
/// admin lives only on the server at a secret URL.
class AccessService {
  static const String _base = 'https://stock-trading-ui.pages.dev/api';

  static Map<String, String> get _h => {'Content-Type': 'application/json'};

  // ── Config: skip toggle (public read) ──
  static Future<bool> fetchSkip() async {
    try {
      final r = await http.get(Uri.parse('$_base/config'), headers: _h);
      if (r.statusCode == 200) {
        return jsonDecode(r.body)['skip'] == true;
      }
    } catch (_) {}
    return false;
  }

  // ── Validation (public read; expiry/active checked on the server) ──
  static Future<bool> validateKey(String key) async {
    try {
      final r = await http.get(
        Uri.parse('$_base/validate?key=${Uri.encodeQueryComponent(key)}'),
        headers: _h,
      );
      if (r.statusCode == 200) return jsonDecode(r.body)['valid'] == true;
    } catch (_) {}
    return false;
  }

  // ── Local persistence of the entered key ──
  static Future<void> saveKey(String key) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('access_key', key);
  }

  static Future<String?> savedKey() async {
    final p = await SharedPreferences.getInstance();
    return p.getString('access_key');
  }

  static Future<void> clearKey() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('access_key');
  }
}
