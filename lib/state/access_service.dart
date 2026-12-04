import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Talks to Supabase (PostgREST) for the access-key gate + admin panel.
/// The publishable key is safe to embed in a client app.
class AccessService {
  static const String _url = 'https://sjqomdndmndzzdhcbkdq.supabase.co';
  static const String _key =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNqcW9tZG5kbW5kenpkaGNia2RxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODMwMTI5NTMsImV4cCI6MjA5ODU4ODk1M30.Lg1oWS0JFuApMmXiVT_gWaUYriPH8GXfo144aINSTHg';
  static const String _rest = '$_url/rest/v1';
  static const String adminPin = '0099';

  static Map<String, String> get _h => {
        'apikey': _key,
        'Authorization': 'Bearer $_key',
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      };

  // ── Config: skip toggle ──
  static Future<bool> fetchSkip() async {
    try {
      final r = await http.get(
        Uri.parse('$_rest/stockapp_config?id=eq.1&select=skip_access_key'),
        headers: _h,
      );
      if (r.statusCode == 200) {
        final list = jsonDecode(r.body) as List;
        if (list.isNotEmpty) return list.first['skip_access_key'] == true;
      }
    } catch (_) {}
    return false;
  }

  static Future<bool> setSkip(bool v) async {
    try {
      final r = await http.patch(
        Uri.parse('$_rest/stockapp_config?id=eq.1'),
        headers: _h,
        body: jsonEncode({
          'skip_access_key': v,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        }),
      );
      return r.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  // ── Validation ──
  static Future<bool> validateKey(String key) async {
    try {
      final r = await http.get(
        Uri.parse('$_rest/stockapp_access_keys?key=eq.${Uri.encodeQueryComponent(key)}&select=*'),
        headers: _h,
      );
      if (r.statusCode == 200) {
        final list = jsonDecode(r.body) as List;
        if (list.isNotEmpty) {
          final k = list.first as Map<String, dynamic>;
          if (k['active'] != true) return false;
          final exp = k['expires_at'];
          if (exp != null) {
            final e = DateTime.tryParse(exp.toString());
            if (e != null && e.toUtc().isBefore(DateTime.now().toUtc())) return false;
          }
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  // ── Admin CRUD ──
  static Future<List<Map<String, dynamic>>> listKeys() async {
    try {
      final r = await http.get(
        Uri.parse('$_rest/stockapp_access_keys?select=*&order=created_at.desc'),
        headers: _h,
      );
      if (r.statusCode == 200) {
        return (jsonDecode(r.body) as List).cast<Map<String, dynamic>>();
      }
    } catch (_) {}
    return [];
  }

  static Future<bool> createKey(String key, String name, String note, DateTime? expiry) async {
    try {
      final r = await http.post(
        Uri.parse('$_rest/stockapp_access_keys'),
        headers: _h,
        body: jsonEncode({
          'key': key,
          'name': name,
          'note': note,
          'expires_at': expiry?.toUtc().toIso8601String(),
          'active': true,
        }),
      );
      return r.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> deleteKey(String id) async {
    try {
      final r = await http.delete(
        Uri.parse('$_rest/stockapp_access_keys?id=eq.$id'),
        headers: _h,
      );
      return r.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> setKeyActive(String id, bool active) async {
    try {
      final r = await http.patch(
        Uri.parse('$_rest/stockapp_access_keys?id=eq.$id'),
        headers: _h,
        body: jsonEncode({'active': active}),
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
