import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../theme/app_theme.dart';
import '../state/instruments.dart';
import '../state/live_quote_service.dart';

/// Search + pick an NSE instrument. Filters the bundled list instantly and,
/// on the installed app, merges NSE's live autocomplete. Returns the picked
/// Instrument, or null if dismissed.
Future<Instrument?> showInstrumentPicker(BuildContext context) {
  return showModalBottomSheet<Instrument>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
        clipBehavior: Clip.antiAlias,
        child: _PickerBody(controller: controller),
      ),
    ),
  );
}

class _PickerBody extends StatefulWidget {
  final ScrollController controller;
  const _PickerBody({required this.controller});
  @override
  State<_PickerBody> createState() => _PickerBodyState();
}

class _PickerBodyState extends State<_PickerBody> {
  final _c = TextEditingController();
  List<Instrument> _results = searchLocal('');
  Timer? _debounce;
  bool _loading = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _c.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    setState(() => _results = searchLocal(q));
    _debounce?.cancel();
    if (!LiveQuoteService.supported || q.trim().length < 2) return;
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      setState(() => _loading = true);
      final merged = await LiveQuoteService.search(q);
      if (!mounted) return;
      setState(() {
        _results = merged;
        _loading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.only(top: 8, bottom: 10),
          decoration: BoxDecoration(color: const Color(0xFFD8D8E0), borderRadius: BorderRadius.circular(2)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: TextField(
            controller: _c,
            autofocus: true,
            onChanged: _onChanged,
            style: inter(fontSize: 15.5, color: const Color(0xFF1A1A2E)),
            decoration: InputDecoration(
              hintText: 'Search stock or index…',
              hintStyle: inter(fontSize: 15.5, color: AppTheme.textSecondary),
              prefixIcon: const Icon(Icons.search, color: AppTheme.blue, size: 22),
              suffixIcon: _loading
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                          width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.blue)),
                    )
                  : null,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFCDD2DC)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFCDD2DC)),
              ),
            ),
          ),
        ),
        const Divider(height: 1, thickness: 0.6, color: AppTheme.divider),
        Expanded(
          child: _results.isEmpty
              ? Center(child: Text('No matches', style: inter(fontSize: 14, color: AppTheme.textSecondary)))
              : ListView.separated(
                  controller: widget.controller,
                  itemCount: _results.length,
                  separatorBuilder: (_, __) => const Divider(height: 1, thickness: 0.5, color: AppTheme.divider),
                  itemBuilder: (_, i) {
                    final it = _results[i];
                    return ListTile(
                      onTap: () => Navigator.pop(context, it),
                      title: Text(it.symbol,
                          style: inter(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A2E))),
                      subtitle: Text(it.name, style: inter(fontSize: 12.5, color: AppTheme.textSecondary)),
                      trailing: Text(it.segment == 'INDEX' ? 'INDEX' : 'NSE',
                          style: inter(fontSize: 11.5, color: AppTheme.textSecondary)),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
