import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../theme/app_theme.dart';
import '../state/access_service.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onSuccess;
  const LoginScreen({super.key, required this.onSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _ctrl = TextEditingController();
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    final key = _ctrl.text.trim();
    if (key.isEmpty) {
      setState(() => _error = 'Enter your access key');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final ok = await AccessService.validateKey(key);
    if (!mounted) return;
    if (ok) {
      await AccessService.saveKey(key);
      widget.onSuccess();
    } else {
      setState(() {
        _busy = false;
        _error = 'Invalid or expired access key';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: const Color(0xFF2163F3), borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.lock_outline, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 22),
                Text('Enter access key',
                    textAlign: TextAlign.center,
                    style: inter(fontSize: 22, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E))),
                const SizedBox(height: 8),
                Text('Access to this app is key-protected.',
                    textAlign: TextAlign.center,
                    style: inter(fontSize: 13.5, color: AppTheme.textSecondary)),
                const SizedBox(height: 26),
                TextField(
                  controller: _ctrl,
                  autocorrect: false,
                  enableSuggestions: false,
                  textCapitalization: TextCapitalization.characters,
                  onSubmitted: (_) => _submit(),
                  style: inter(fontSize: 16, color: const Color(0xFF1A1A2E)),
                  decoration: InputDecoration(
                    hintText: 'e.g. SK-ABCD-1234',
                    hintStyle: inter(fontSize: 16, color: const Color(0xFFB8B8C6)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                    filled: true,
                    fillColor: const Color(0xFFF7F8FA),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE3E6EC))),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF2163F3), width: 1.4)),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!, style: inter(fontSize: 13, color: AppTheme.red)),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  height: 50,
                  child: Material(
                    color: const Color(0xFF2163F3),
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: _busy ? null : _submit,
                      child: Center(
                        child: _busy
                            ? const SizedBox(
                                width: 22, height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                            : Text('Unlock',
                                style: inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                      ),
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
}
