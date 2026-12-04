import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/kite_text.dart';
import '../theme/app_theme.dart';
import '../state/access_service.dart';

const Color _blue = Color(0xFF2163F3);
const Color _ink = Color(0xFF1A1A2E);

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  bool _authed = false;
  final _pin = TextEditingController();
  String? _pinError;

  @override
  Widget build(BuildContext context) {
    return _authed ? const _AdminPanel() : _pinGate();
  }

  Widget _pinGate() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Admin', textAlign: TextAlign.center,
                    style: inter(fontSize: 24, fontWeight: FontWeight.w700, color: _ink)),
                const SizedBox(height: 6),
                Text('Enter admin PIN', textAlign: TextAlign.center,
                    style: inter(fontSize: 13.5, color: AppTheme.textSecondary)),
                const SizedBox(height: 22),
                TextField(
                  controller: _pin,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  onSubmitted: (_) => _check(),
                  style: inter(fontSize: 22, letterSpacing: 8, color: _ink),
                  decoration: InputDecoration(
                    hintText: '••••',
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    filled: true,
                    fillColor: const Color(0xFFF7F8FA),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE3E6EC))),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: _blue, width: 1.4)),
                  ),
                ),
                if (_pinError != null) ...[
                  const SizedBox(height: 10),
                  Text(_pinError!, textAlign: TextAlign.center, style: inter(fontSize: 13, color: AppTheme.red)),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  height: 50,
                  child: Material(
                    color: _blue,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: _check,
                      child: Center(
                          child: Text('Enter',
                              style: inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white))),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _check() {
    if (_pin.text.trim() == AccessService.adminPin) {
      setState(() => _authed = true);
    } else {
      setState(() => _pinError = 'Wrong PIN');
    }
  }
}

class _AdminPanel extends StatefulWidget {
  const _AdminPanel();
  @override
  State<_AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<_AdminPanel> {
  bool _skip = false;
  bool _loading = true;
  List<Map<String, dynamic>> _keys = [];

  final _name = TextEditingController();
  final _note = TextEditingController();
  DateTime? _expiry;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final skip = await AccessService.fetchSkip();
    final keys = await AccessService.listKeys();
    if (!mounted) return;
    setState(() {
      _skip = skip;
      _keys = keys;
      _loading = false;
    });
  }

  String _genKey() {
    const chars = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    String seg(int n) => List.generate(n, (_) => chars[r.nextInt(chars.length)]).join();
    return 'SK-${seg(4)}-${seg(4)}';
  }

  Future<void> _generate() async {
    final key = _genKey();
    final ok = await AccessService.createKey(
        key, _name.text.trim(), _note.text.trim(), _expiry);
    if (!mounted) return;
    if (ok) {
      _name.clear();
      _note.clear();
      setState(() => _expiry = null);
      await _load();
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Access key created', style: inter(fontSize: 17, fontWeight: FontWeight.w700, color: _ink)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(key, style: inter(fontSize: 20, fontWeight: FontWeight.w700, color: _blue)),
              const SizedBox(height: 8),
              Text('Share this key with the user.', style: inter(fontSize: 13, color: AppTheme.textSecondary)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: key));
                Navigator.pop(context);
              },
              child: Text('Copy', style: inter(fontSize: 14, fontWeight: FontWeight.w600, color: _blue)),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to create key')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Text('Admin', style: inter(fontSize: 18, fontWeight: FontWeight.w700, color: _ink)),
        iconTheme: const IconThemeData(color: _ink),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _blue))
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
              children: [
                // skip toggle
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                      color: const Color(0xFFF7F8FA), borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Skip access key',
                                style: inter(fontSize: 15, fontWeight: FontWeight.w600, color: _ink)),
                            Text('When ON, the app opens without a key (development).',
                                style: inter(fontSize: 11.5, color: AppTheme.textSecondary)),
                          ],
                        ),
                      ),
                      Switch(
                        value: _skip,
                        activeColor: _blue,
                        onChanged: (v) async {
                          setState(() => _skip = v);
                          await AccessService.setSkip(v);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text('Generate access key',
                    style: inter(fontSize: 16, fontWeight: FontWeight.w700, color: _ink)),
                const SizedBox(height: 12),
                _field('Name', _name, 'e.g. Rahul / Trial user'),
                const SizedBox(height: 12),
                _field('Note', _note, 'optional note'),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _expiry ?? DateTime.now().add(const Duration(days: 30)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (d != null) {
                      // expire at end of the chosen day
                      setState(() => _expiry = DateTime(d.year, d.month, d.day, 23, 59, 59));
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F8FA),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE3E6EC)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.event, size: 18, color: AppTheme.textSecondary),
                        const SizedBox(width: 10),
                        Text(
                          _expiry == null ? 'No expiry (tap to set)' : 'Expires: ${_fmtDate(_expiry!)}',
                          style: inter(fontSize: 14, color: _expiry == null ? AppTheme.textSecondary : _ink),
                        ),
                        const Spacer(),
                        if (_expiry != null)
                          GestureDetector(
                            onTap: () => setState(() => _expiry = null),
                            child: const Icon(Icons.clear, size: 18, color: AppTheme.textSecondary),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 48,
                  child: Material(
                    color: _blue,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: _generate,
                      child: Center(
                          child: Text('Generate key',
                              style: inter(fontSize: 15.5, fontWeight: FontWeight.w600, color: Colors.white))),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Text('Keys (${_keys.length})',
                        style: inter(fontSize: 16, fontWeight: FontWeight.w700, color: _ink)),
                    const Spacer(),
                    TextButton(
                        onPressed: _load,
                        child: Text('Refresh', style: inter(fontSize: 13, fontWeight: FontWeight.w600, color: _blue))),
                  ],
                ),
                const SizedBox(height: 4),
                if (_keys.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text('No keys yet.', style: inter(fontSize: 13.5, color: AppTheme.textSecondary)),
                  )
                else
                  for (final k in _keys) _keyTile(k),
              ],
            ),
    );
  }

  Widget _field(String label, TextEditingController c, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: c,
          style: inter(fontSize: 15, color: _ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: inter(fontSize: 15, color: const Color(0xFFB8B8C6)),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            filled: true,
            fillColor: const Color(0xFFF7F8FA),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE3E6EC))),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _blue, width: 1.4)),
          ),
        ),
      ],
    );
  }

  Widget _keyTile(Map<String, dynamic> k) {
    final id = k['id'].toString();
    final key = k['key']?.toString() ?? '';
    final name = (k['name']?.toString() ?? '').trim();
    final note = (k['note']?.toString() ?? '').trim();
    final active = k['active'] == true;
    final exp = k['expires_at'];
    DateTime? expDt = exp == null ? null : DateTime.tryParse(exp.toString());
    final expired = expDt != null && expDt.toUtc().isBefore(DateTime.now().toUtc());

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE3E6EC)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: SelectableText(key,
                          style: inter(fontSize: 15, fontWeight: FontWeight.w700, color: _blue)),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: key));
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Key copied'), duration: Duration(seconds: 1)));
                      },
                      child: const Icon(Icons.copy, size: 15, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  [
                    if (name.isNotEmpty) name,
                    expDt == null ? 'No expiry' : (expired ? 'Expired ${_fmtDate(expDt)}' : 'Expires ${_fmtDate(expDt)}'),
                  ].join('  •  '),
                  style: inter(fontSize: 12, color: expired ? AppTheme.red : AppTheme.textSecondary),
                ),
                if (note.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(note, style: inter(fontSize: 12, color: AppTheme.textSecondary)),
                  ),
              ],
            ),
          ),
          Column(
            children: [
              Switch(
                value: active,
                activeColor: _blue,
                onChanged: (v) async {
                  setState(() => k['active'] = v);
                  await AccessService.setKeyActive(id, v);
                },
              ),
              GestureDetector(
                onTap: () async {
                  await AccessService.deleteKey(id);
                  await _load();
                },
                child: const Icon(Icons.delete_outline, size: 20, color: AppTheme.red),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _fmtDate(DateTime d) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }
}
