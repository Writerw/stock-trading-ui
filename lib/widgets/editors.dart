import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/kite_text.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import 'instrument_picker.dart';

// ─────────────────────────── shared field widgets ───────────────────────────

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType keyboard;
  final bool numeric; // only numeric fields filter to digits
  final bool allowNegative;
  final ValueChanged<String>? onChanged;
  const _Field({
    required this.label,
    required this.controller,
    this.hint,
    this.keyboard = TextInputType.text,
    this.numeric = false,
    this.allowNegative = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isNum = numeric;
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

Widget _speedField(int value, ValueChanged<int> onChanged) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text('Price change speed',
              style: inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: AppTheme.chipBlueBg, borderRadius: BorderRadius.circular(4)),
            child: Text('$value / 10',
                style: inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.blue)),
          ),
        ],
      ),
      Row(
        children: [
          Text('Slow', style: inter(fontSize: 11, color: AppTheme.textSecondary)),
          Expanded(
            child: Slider(
              value: value.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              activeColor: AppTheme.blue,
              label: '$value',
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
          Text('Fast', style: inter(fontSize: 11, color: AppTheme.textSecondary)),
        ],
      ),
    ],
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
  late final _clientId = TextEditingController(text: AppState.I.clientId);
  late final _appName = TextEditingController(text: AppState.I.appName);
  Uint8List? _image = AppState.I.accountImage;
  Uint8List? _appIcon = AppState.I.appIcon;
  bool _live = AppState.I.liveData;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _clientId.dispose();
    _appName.dispose();
    super.dispose();
  }

  Future<Uint8List?> _pickImage() async {
    try {
      final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 90);
      if (x != null) return x.readAsBytes();
    } catch (_) {/* cancelled or unavailable */}
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return _sheetShell('Edit profile & app', [
      // profile photo
      Center(
        child: GestureDetector(
          onTap: () async {
            final b = await _pickImage();
            if (b != null) setState(() => _image = b);
          },
          child: Column(
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(color: AppTheme.chipBlueBg, shape: BoxShape.circle),
                clipBehavior: Clip.antiAlias,
                child: _image != null
                    ? Image.memory(_image!, fit: BoxFit.cover)
                    : const Icon(Icons.person, size: 44, color: AppTheme.avatarText),
              ),
              const SizedBox(height: 8),
              Text('Upload photo',
                  style: inter(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.blue)),
            ],
          ),
        ),
      ),
      const SizedBox(height: 18),
      _Field(label: 'Name', controller: _name, hint: 'Your name', keyboard: TextInputType.name),
      const SizedBox(height: 14),
      _Field(label: 'Client ID', controller: _clientId, hint: 'e.g. AB1234'),
      const SizedBox(height: 14),
      _Field(label: 'Email', controller: _email, hint: 'you@example.com', keyboard: TextInputType.emailAddress),
      const SizedBox(height: 20),
      const Divider(height: 1, color: Color(0xFFE3E6EC)),
      const SizedBox(height: 16),
      // Live market data toggle (beta)
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Live market data (beta)',
                    style: inter(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E))),
                const SizedBox(height: 3),
                Text('Real NSE prices for cash stocks. Works on the installed app only; falls back to demo prices if unavailable.',
                    style: inter(fontSize: 11.5, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Switch(
            value: _live,
            activeColor: AppTheme.blue,
            onChanged: (v) => setState(() => _live = v),
          ),
        ],
      ),
      const SizedBox(height: 12),
      GestureDetector(
        onTap: () {
          if (_live != AppState.I.liveData) AppState.I.setLiveData(_live);
          AppState.I.loadPopular();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Added popular stocks to Holdings')),
          );
          Navigator.pop(context);
        },
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.chipBlueBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.playlist_add, size: 19, color: AppTheme.blue),
              const SizedBox(width: 8),
              Text('Auto-load popular stocks',
                  style: inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.blue)),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      const Divider(height: 1, color: Color(0xFFE3E6EC)),
      const SizedBox(height: 16),
      Text('App branding',
          style: inter(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E))),
      const SizedBox(height: 12),
      Row(
        children: [
          GestureDetector(
            onTap: () async {
              final b = await _pickImage();
              if (b != null) setState(() => _appIcon = b);
            },
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE3E6EC)),
              ),
              clipBehavior: Clip.antiAlias,
              child: _appIcon != null
                  ? Image.memory(_appIcon!, fit: BoxFit.cover)
                  : const Icon(Icons.add_a_photo_outlined, size: 24, color: AppTheme.textSecondary),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('App icon',
                    style: inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                const SizedBox(height: 3),
                Text('Tap to upload · PNG or JPG · square · 512×512 recommended',
                    style: inter(fontSize: 11.5, color: AppTheme.textSecondary)),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      _Field(label: 'App name', controller: _appName, hint: 'Stock App'),
      const SizedBox(height: 22),
      _submitBtn('Save', () {
        AppState.I.setAccount(
          _name.text.trim().isEmpty ? AppState.I.accountName : _name.text.trim(),
          _email.text.trim().isEmpty ? AppState.I.accountEmail : _email.text.trim(),
          clientId: _clientId.text,
          image: _image,
        );
        AppState.I.setApp(_appName.text, _appIcon);
        if (_live != AppState.I.liveData) AppState.I.setLiveData(_live);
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
  late int _speed = widget.existing?.speed ?? 5;

  double _d(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;
  int _i(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final qty = _i(_qty), avg = _d(_avg), ltp = _d(_ltp);
    final invested = avg * qty, current = ltp * qty, pnl = current - invested;
    final c = pnl >= 0 ? AppTheme.green : AppTheme.red;
    return _sheetShell(widget.existing == null ? 'Add holding' : 'Edit holding', [
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: _Field(label: 'Symbol', controller: _symbol, hint: 'e.g. RELIANCE')),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () async {
              final picked = await showInstrumentPicker(context);
              if (picked != null) setState(() => _symbol.text = picked.symbol);
            },
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(color: AppTheme.chipBlueBg, borderRadius: BorderRadius.circular(8)),
              child: Row(children: [
                const Icon(Icons.search, size: 18, color: AppTheme.blue),
                const SizedBox(width: 6),
                Text('Search', style: inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.blue)),
              ]),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Field(label: 'Quantity', controller: _qty, hint: '0', numeric: true, keyboard: TextInputType.number, onChanged: (_) => setState(() {}))),
        const SizedBox(width: 12),
        Expanded(child: _Field(label: 'Avg price', controller: _avg, hint: '0.00', numeric: true, keyboard: TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}))),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Field(label: 'LTP', controller: _ltp, hint: '0.00', numeric: true, keyboard: TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}))),
        const SizedBox(width: 12),
        Expanded(child: _Field(label: 'Prev close', controller: _prev, hint: '0.00', numeric: true, keyboard: TextInputType.numberWithOptions(decimal: true))),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Field(label: 'LTP min', controller: _min, hint: '0.00', numeric: true, keyboard: TextInputType.numberWithOptions(decimal: true))),
        const SizedBox(width: 12),
        Expanded(child: _Field(label: 'LTP max', controller: _max, hint: '0.00', numeric: true, keyboard: TextInputType.numberWithOptions(decimal: true))),
      ]),
      const SizedBox(height: 14),
      _speedField(_speed, (v) => setState(() => _speed = v)),
      const SizedBox(height: 10),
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
          speed: _speed,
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
  late bool _weekly = widget.existing?.weekly ?? false;
  late int _speed = widget.existing?.speed ?? 5;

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
      const SizedBox(height: 10),
      GestureDetector(
        onTap: () async {
          final picked = await showInstrumentPicker(context);
          if (picked != null) {
            setState(() {
              _symbol.text = picked.symbol;
              if (picked.segment == 'EQ') _exchange.text = 'NSE';
            });
          }
        },
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: AppTheme.chipBlueBg, borderRadius: BorderRadius.circular(8)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.search, size: 18, color: AppTheme.blue),
            const SizedBox(width: 6),
            Text('Search instrument', style: inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.blue)),
          ]),
        ),
      ),
      const SizedBox(height: 14),
      Text('Product', style: inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
      const SizedBox(height: 6),
      _Segmented(options: const ['NRML', 'MIS', 'CNC'], value: _product, onChanged: (v) => setState(() => _product = v)),
      const SizedBox(height: 12),
      GestureDetector(
        onTap: () => setState(() => _weekly = !_weekly),
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: AppTheme.blue, shape: BoxShape.circle),
              child: Text('W', style: inter(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
            const SizedBox(width: 10),
            Text('Weekly expiry (show W badge)',
                style: inter(fontSize: 13, color: AppTheme.textPrimary)),
            const Spacer(),
            Switch(
              value: _weekly,
              activeColor: AppTheme.blue,
              onChanged: (v) => setState(() => _weekly = v),
            ),
          ],
        ),
      ),
      const SizedBox(height: 4),
      Row(children: [
        Expanded(child: _Field(label: 'Quantity (- for sell)', controller: _qty, hint: '0', numeric: true, keyboard: TextInputType.number, allowNegative: true, onChanged: (_) => setState(() {}))),
        const SizedBox(width: 12),
        Expanded(child: _Field(label: 'Avg price', controller: _avg, hint: '0.00', numeric: true, keyboard: TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}))),
      ]),
      const SizedBox(height: 12),
      _Field(label: 'LTP', controller: _ltp, hint: '0.00', numeric: true, keyboard: TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {})),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Field(label: 'LTP min', controller: _min, hint: '0.00', numeric: true, keyboard: TextInputType.numberWithOptions(decimal: true))),
        const SizedBox(width: 12),
        Expanded(child: _Field(label: 'LTP max', controller: _max, hint: '0.00', numeric: true, keyboard: TextInputType.numberWithOptions(decimal: true))),
      ]),
      const SizedBox(height: 14),
      _speedField(_speed, (v) => setState(() => _speed = v)),
      const SizedBox(height: 10),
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
          weekly: _weekly,
          speed: _speed,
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

// ─────────────────────────── Order editor ───────────────────────────

/// [executedTab] = which tab the add/edit was launched from.
void showOrderEditor(BuildContext context,
    {OrderEntry? existing, int? index, required bool executedTab}) {
  _open(context, _OrderSheet(existing: existing, index: index, executedTab: executedTab));
}

class _OrderSheet extends StatefulWidget {
  final OrderEntry? existing;
  final int? index;
  final bool executedTab;
  const _OrderSheet({this.existing, this.index, required this.executedTab});
  @override
  State<_OrderSheet> createState() => _OrderSheetState();
}

class _OrderSheetState extends State<_OrderSheet> {
  late final _symbol = TextEditingController(text: widget.existing?.symbol ?? '');
  late final _exchange = TextEditingController(text: widget.existing?.exchange ?? 'NSE');
  late final _qf = TextEditingController(text: widget.existing?.qtyFilled.toString() ?? '0');
  late final _qt = TextEditingController(text: widget.existing?.qtyTotal.toString() ?? '1');
  late final _price = TextEditingController(text: widget.existing?.price.toString() ?? '');
  late final _trigger = TextEditingController(text: widget.existing?.trigger.toString() ?? '0');
  late final _ltp = TextEditingController(text: widget.existing?.ltp.toString() ?? '');
  late final _time = TextEditingController(text: widget.existing?.time ?? '09:15:00');
  late bool _buy = widget.existing?.buy ?? true;
  late String _product = widget.existing?.product ?? 'CNC';
  late String _type = widget.existing?.orderType ?? 'LIMIT';
  late bool _executed = widget.existing?.executed ?? widget.executedTab;

  double _d(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;
  int _i(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    return _sheetShell(widget.existing == null ? 'Add order' : 'Edit order', [
      Row(children: [
        Expanded(flex: 3, child: _Field(label: 'Symbol', controller: _symbol, hint: 'e.g. INFY')),
        const SizedBox(width: 12),
        Expanded(flex: 2, child: _Field(label: 'Exchange', controller: _exchange, hint: 'NSE')),
      ]),
      const SizedBox(height: 14),
      Text('Side', style: inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
      const SizedBox(height: 6),
      _Segmented(options: const ['BUY', 'SELL'], value: _buy ? 'BUY' : 'SELL', onChanged: (v) => setState(() => _buy = v == 'BUY')),
      const SizedBox(height: 14),
      Text('Product', style: inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
      const SizedBox(height: 6),
      _Segmented(options: const ['CNC', 'MIS', 'NRML', 'CO'], value: _product, onChanged: (v) => setState(() => _product = v)),
      const SizedBox(height: 14),
      Text('Order type', style: inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
      const SizedBox(height: 6),
      _Segmented(options: const ['LIMIT', 'MARKET', 'SL', 'SL-M'], value: _type, onChanged: (v) => setState(() => _type = v)),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: _Field(label: 'Qty filled', controller: _qf, hint: '0', numeric: true, keyboard: TextInputType.number)),
        const SizedBox(width: 12),
        Expanded(child: _Field(label: 'Qty total', controller: _qt, hint: '1', numeric: true, keyboard: TextInputType.number)),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Field(label: 'Price', controller: _price, hint: '0.00', numeric: true, keyboard: TextInputType.numberWithOptions(decimal: true))),
        const SizedBox(width: 12),
        Expanded(child: _Field(label: 'Trigger (0 = none)', controller: _trigger, hint: '0.00', numeric: true, keyboard: TextInputType.numberWithOptions(decimal: true))),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _Field(label: 'LTP', controller: _ltp, hint: '0.00', numeric: true, keyboard: TextInputType.numberWithOptions(decimal: true))),
        const SizedBox(width: 12),
        Expanded(child: _Field(label: 'Time', controller: _time, hint: '09:15:00')),
      ]),
      const SizedBox(height: 14),
      Text('Status', style: inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
      const SizedBox(height: 6),
      _Segmented(options: const ['Open', 'Executed'], value: _executed ? 'Executed' : 'Open', onChanged: (v) => setState(() => _executed = v == 'Executed')),
      const SizedBox(height: 20),
      _submitBtn(widget.existing == null ? 'Add' : 'Save', () {
        if (_symbol.text.trim().isEmpty) return;
        final o = OrderEntry(
          symbol: _symbol.text.trim().toUpperCase(),
          exchange: _exchange.text.trim().isEmpty ? 'NSE' : _exchange.text.trim().toUpperCase(),
          buy: _buy,
          qtyFilled: _i(_qf),
          qtyTotal: _i(_qt) == 0 ? 1 : _i(_qt),
          product: _product,
          orderType: _type,
          price: _d(_price),
          trigger: _d(_trigger),
          ltp: _d(_ltp),
          time: _time.text.trim().isEmpty ? '09:15:00' : _time.text.trim(),
          executed: _executed,
        );
        if (widget.index != null) {
          AppState.I.updateOrder(widget.executedTab, widget.index!, o);
        } else {
          AppState.I.addOrder(o);
        }
        Navigator.pop(context);
      }),
      if (widget.index != null) ...[
        const SizedBox(height: 10),
        _submitBtn('Delete', () {
          AppState.I.removeOrder(widget.executedTab, widget.index!);
          Navigator.pop(context);
        }, color: AppTheme.red),
      ],
    ]);
  }
}
