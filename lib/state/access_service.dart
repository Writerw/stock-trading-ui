import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Talks to the Cloudflare Pages Function API (_worker.js) backed by KV.
/// Public reads: /api/config, /api/validate. Admin writes require the PIN header.
class AccessService {
  static const String _base = 'https://stock-trading-ui.pages.dev/api';
  static const String adminPin = '0099';

  static Map<String, String> get _h => {'Content-Type': 'application/json'};
  static Map<String, String> get _adminH =>
      {'Content-Type': 'application/json', 'x-admin-pin': adminPin};

  // ── Config: skip toggle ──
  static Future<bool> fetchSkip() async {
    try {
      final r = await http.get(Uri.parse('$_base/config'), headers: _h);
      if (r.statusCode == 200) {
        return jsonDecode(r.body)['skip'] == true;
      }
    } catch (_) {}
    return false;
  }

  static Future<bool> setSkip(bool v) async {
    try {
      final r = await http.post(Uri.parse('$_base/skip'),
          headers: _adminH, body: jsonEncode({'skip': v}));
      return r.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ── Validation ──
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

  // ── Admin CRUD ──
  static Future<List<Map<String, dynamic>>> listKeys() async {
    try {
      final r = await http.get(Uri.parse('$_base/keys'), headers: _adminH);
      if (r.statusCode == 200) {
        final body = jsonDecode(r.body);
        return (body['keys'] as List).cast<Map<String, dynamic>>();
      }
    } catch (_) {}
    return [];
  }

  static Future<bool> createKey(String key, String name, String note, DateTime? expiry) async {
    try {
      final r = await http.post(
        Uri.parse('$_base/keys'),
        headers: _adminH,
        body: jsonEncode({
          'key': key,
          'name': name,
          'note': note,
          'expires_at': expiry?.toUtc().toIso8601String(),
        }),
      );
      return r.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> deleteKey(String key) async {
    try {
      final r = await http.delete(
        Uri.parse('$_base/keys?key=${Uri.encodeQueryComponent(key)}'),
        headers: _adminH,
      );
      return r.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> setKeyActive(String key, bool active) async {
    try {
      final r = await http.post(
        Uri.parse('$_base/keys-active'),
        headers: _adminH,
        body: jsonEncode({'key': key, 'active': active}),
      );
      return r.statusCode < 300;
    } catch (_) {
      return false;
    }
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
