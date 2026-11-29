import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/kite_text.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

// ─────────────────────────── shared field widgets ───────────────────────────

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType keyboard;
  final bool allowNegative;
  final ValueChanged<String>? onChanged;
  const _Field({
    required this.label,
    required this.controller,
    this.hint,
    this.keyboard = TextInputType.text,
    this.allowNegative = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isNum = keyboard != TextInputType.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboard,
          onChanged: onChanged,
          inputFormatters: isNum
              ? [
                  FilteringTextInputFormatter.allow(
                      RegExp(allowNegative ? r'[0-9.\-]' : r'[0-9.]')),
                ]
              : null,
          style: inter(fontSize: 15, color: const Color(0xFF1A1A2E)),
          decoration: InputDecoration(
            isDense: true,
            hintText: hint,
            hintStyle: inter(fontSize: 15, color: const Color(0xFFB8B8C6)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            filled: true,
            fillColor: const Color(0xFFF7F8FA),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: Color(0xFFE3E6EC)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: AppTheme.blue, width: 1.4),
            ),
          ),
        ),
      ],
    );
  }
}

class _Segmented extends StatelessWidget {
  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;
  const _Segmented({required this.options, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F2),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        children: [
          for (final o in options)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(o),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: o == value ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(5),
                    boxShadow: o == value
                        ? [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 3)]
                        : null,
                  ),
                  child: Text(o,
                      style: inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: o == value ? AppTheme.blue : AppTheme.textPrimary)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Widget _sheetShell(String title, List<Widget> children) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
                color: const Color(0xFFD8D8E0), borderRadius: BorderRadius.circular(2)),
          ),
        ),
        Row(
          children: [
            Text(title,
                style: inter(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E))),
            const Spacer(),
            Builder(
              builder: (c) => GestureDetector(
                onTap: () => Navigator.pop(c),
                child: const Icon(Icons.close, size: 22, color: AppTheme.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    ),
  );
}

Widget _previewTile(String label, String value, Color color) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: inter(fontSize: 11, color: AppTheme.textSecondary)),
      const SizedBox(height: 3),
      Text(value, style: inter(fontSize: 14.5, fontWeight: FontWeight.w600, color: color)),
    ],
  );
}

Widget _submitBtn(String label, VoidCallback onTap, {Color color = AppTheme.blue}) {
  return SizedBox(
    width: double.infinity,
    child: Material(
      color: color,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(label,
              style: inter(fontSize: 15.5, fontWeight: FontWeight.w600, color: Colors.white)),
        ),
      ),
    ),
  );
}

Future<T?> _open<T>(BuildContext context, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: SingleChildScrollView(child: child),
    ),
  );
}

// ─────────────────────────── Account editor ───────────────────────────

void showAccountEditor(BuildContext context) {
  _open(context, const _AccountSheet());
}

class _AccountSheet extends StatefulWidget {
  const _AccountSheet();
  @override
  State<_AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends State<_AccountSheet> {
  late final _name = TextEditingController(text: AppState.I.accountName);
  late final _email = TextEditingController(text: AppState.I.accountEmail);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _sheetShell('Edit profile', [
      _Field(label: 'Name', controller: _name, hint: 'Your name'),
      const SizedBox(height: 14),
      _Field(label: 'Email', controller: _email, hint: 'you@example.com', keyboard: TextInputType.emailAddress),
      const SizedBox(height: 22),
      _submitBtn('Save', () {
        AppState.I.setAccount(
          _name.text.trim().isEmpty ? AppState.I.accountName : _name.text.trim(),
          _email.text.trim().isEmpty ? AppState.I.accountEmail : _email.text.trim(),
        );
        Navigator.pop(context);
      }),
    ]);
  }
}

// ─────────────────────────── Holding editor ───────────────────────────

void showHoldingEditor(BuildContext context, {HoldingItem? existing, int? index}) {
  _open(context, _HoldingSheet(existing: existing, index: index));
}

class _HoldingSheet extends StatefulWidget {
  final HoldingItem? existing;
  final int? index;
  const _HoldingSheet({this.existing, this.index});
  @override
  State<_HoldingSheet> createState() => _HoldingSheetState();
}

class _HoldingSheetState extends State<_HoldingSheet> {
  late final _symbol = TextEditingController(text: widget.existing?.symbol ?? '');
  late final _qty = TextEditingController(text: widget.existing?.qty.toString() ?? '');
  late final _avg = TextEditingController(text: widget.existing?.avg.toString() ?? '');
  late final _ltp = TextEditingController(text: widget.existing?.ltp.toString() ?? '');
  late final _prev = TextEditingController(text: widget.existing?.prevClose.toString() ?? '');
  late final _min = TextEditingController(text: widget.existing?.ltpMin.toString() ?? '');
  late final _max = TextEditingController(text: widget.existing?.ltpMax.toString() ?? '');

  double _d(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;
  int _i(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final qty = _i(_qty), avg = _d(_avg), ltp = _d(_ltp);
    final invested = avg * qty, current = ltp * qty, pnl = current - invested;
    final c = pnl >= 0 ? AppTheme.green : AppTheme.red;
    return _sheetShell(widget.existing == null ? 'Add holding' : 'Edit holding', [
      _Field(label: 'Symbol', controller: _symbol, hint: 'e.g. RELIANCE'),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Field(label: 'Quantity', controller: _qty, hint: '0', keyboard: TextInputType.number, onChanged: (_) => setState(() {}))),
        const SizedBox(width: 12),
        Expanded(child: _Field(label: 'Avg price', controller: _avg, hint: '0.00', keyboard: TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}))),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Field(label: 'LTP', controller: _ltp, hint: '0.00', keyboard: TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}))),
        const SizedBox(width: 12),
        Expanded(child: _Field(label: 'Prev close', controller: _prev, hint: '0.00', keyboard: TextInputType.numberWithOptions(decimal: true))),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Field(label: 'LTP min', controller: _min, hint: '0.00', keyboard: TextInputType.numberWithOptions(decimal: true))),
        const SizedBox(width: 12),
        Expanded(child: _Field(label: 'LTP max', controller: _max, hint: '0.00', keyboard: TextInputType.numberWithOptions(decimal: true))),
      ]),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFFF7F8FA), borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _previewTile('Invested', groupInr(invested), AppTheme.textPrimary),
            _previewTile('Current', groupInr(current), AppTheme.textPrimary),
            _previewTile('P&L', signed(pnl), c),
          ],
        ),
      ),
      const SizedBox(height: 18),
      _submitBtn(widget.existing == null ? 'Add' : 'Save', () {
        if (_symbol.text.trim().isEmpty) return;
        final ltpV = _d(_ltp);
        final item = HoldingItem(
          symbol: _symbol.text.trim().toUpperCase(),
          qty: _i(_qty),
          avg: _d(_avg),
          prevClose: _d(_prev) == 0 ? ltpV : _d(_prev),
          ltp: ltpV,
          ltpMin: _d(_min) == 0 ? ltpV * 0.98 : _d(_min),
          ltpMax: _d(_max) == 0 ? ltpV * 1.02 : _d(_max),
        );
        if (widget.index != null) {
          AppState.I.updateHolding(widget.index!, item);
        } else {
          AppState.I.addHolding(item);
        }
        Navigator.pop(context);
      }),
      if (widget.index != null) ...[
        const SizedBox(height: 10),
        _submitBtn('Delete', () {
          AppState.I.removeHolding(widget.index!);
          Navigator.pop(context);
        }, color: AppTheme.red),
      ],
    ]);
  }
}

// ─────────────────────────── Position editor ───────────────────────────

void showPositionEditor(BuildContext context, {PositionItem? existing, int? index}) {
  _open(context, _PositionSheet(existing: existing, index: index));
}

class _PositionSheet extends StatefulWidget {
  final PositionItem? existing;
  final int? index;
  const _PositionSheet({this.existing, this.index});
  @override
  State<_PositionSheet> createState() => _PositionSheetState();
}

class _PositionSheetState extends State<_PositionSheet> {
  late final _symbol = TextEditingController(text: widget.existing?.symbol ?? '');
  late final _exchange = TextEditingController(text: widget.existing?.exchange ?? 'NFO');
  late final _qty = TextEditingController(text: widget.existing?.qty.toString() ?? '');
  late final _avg = TextEditingController(text: widget.existing?.avg.toString() ?? '');
  late final _ltp = TextEditingController(text: widget.existing?.ltp.toString() ?? '');
  late final _min = TextEditingController(text: widget.existing?.ltpMin.toString() ?? '');
  late final _max = TextEditingController(text: widget.existing?.ltpMax.toString() ?? '');
  late String _product = widget.existing?.product ?? 'NRML';

  double _d(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;
  int _i(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final qty = _i(_qty), avg = _d(_avg), ltp = _d(_ltp);
    final pnl = (ltp - avg) * qty;
    final c = pnl >= 0 ? AppTheme.green : AppTheme.red;
    return _sheetShell(widget.existing == null ? 'Add position' : 'Edit position', [
      Row(children: [
        Expanded(flex: 3, child: _Field(label: 'Symbol', controller: _symbol, hint: 'NIFTY 19500 CE')),
        const SizedBox(width: 12),
        Expanded(flex: 2, child: _Field(label: 'Exchange', controller: _exchange, hint: 'NFO')),
      ]),
      const SizedBox(height: 14),
      Text('Product', style: inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
      const SizedBox(height: 6),
      _Segmented(options: const ['NRML', 'MIS', 'CNC'], value: _product, onChanged: (v) => setState(() => _product = v)),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Field(label: 'Quantity (- for sell)', controller: _qty, hint: '0', keyboard: TextInputType.number, allowNegative: true, onChanged: (_) => setState(() {}))),
        const SizedBox(width: 12),
        Expanded(child: _Field(label: 'Avg price', controller: _avg, hint: '0.00', keyboard: TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}))),
      ]),
      const SizedBox(height: 12),
      _Field(label: 'LTP', controller: _ltp, hint: '0.00', keyboard: TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {})),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Field(label: 'LTP min', controller: _min, hint: '0.00', keyboard: TextInputType.numberWithOptions(decimal: true))),
        const SizedBox(width: 12),
        Expanded(child: _Field(label: 'LTP max', controller: _max, hint: '0.00', keyboard: TextInputType.numberWithOptions(decimal: true))),
      ]),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFFF7F8FA), borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _previewTile('Value', groupInr((ltp * qty).abs()), AppTheme.textPrimary),
            _previewTile('Side', qty < 0 ? 'SELL' : 'BUY', qty < 0 ? AppTheme.red : AppTheme.blue),
            _previewTile('P&L', signed(pnl), c),
          ],
        ),
      ),
      const SizedBox(height: 18),
      _submitBtn(widget.existing == null ? 'Add' : 'Save', () {
        if (_symbol.text.trim().isEmpty) return;
        final ltpV = _d(_ltp);
        final item = PositionItem(
          symbol: _symbol.text.trim(),
          exchange: _exchange.text.trim().isEmpty ? 'NFO' : _exchange.text.trim().toUpperCase(),
          qty: _i(_qty),
          avg: _d(_avg),
          ltp: ltpV,
          ltpMin: _d(_min) == 0 ? ltpV * 0.9 : _d(_min),
          ltpMax: _d(_max) == 0 ? ltpV * 1.1 : _d(_max),
          product: _product,
        );
        if (widget.index != null) {
          AppState.I.updatePosition(widget.index!, item);
        } else {
          AppState.I.addPosition(item);
        }
        Navigator.pop(context);
      }),
      if (widget.index != null) ...[
        const SizedBox(height: 10),
        _submitBtn('Delete', () {
          AppState.I.removePosition(widget.index!);
          Navigator.pop(context);
        }, color: AppTheme.red),
      ],
    ]);
  }
}
