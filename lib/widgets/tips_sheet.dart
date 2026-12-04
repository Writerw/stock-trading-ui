import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/kite_text.dart';
import '../theme/app_theme.dart';

const Color _blue = Color(0xFF2163F3);
const Color _ink = Color(0xFF1A1A2E);

class _Tip {
  final IconData icon;
  final String title;
  final String body;
  const _Tip(this.icon, this.title, this.body);
}

const _tips = [
  _Tip(Icons.touch_app, 'Tap to view details',
      'Tap any holding or position to open its full detail page (depth, day range, P&L).'),
  _Tip(Icons.add_circle_outline, 'Long-press the title to add',
      'On Holdings, Positions or Orders, long-press the screen title to add a new entry.'),
  _Tip(Icons.edit_outlined, 'Long-press a row to edit',
      'Long-press any row to edit its values or delete it.'),
  _Tip(Icons.swipe_down, 'Pull down to refresh',
      'Pull the list down from the top to refresh live prices.'),
  _Tip(Icons.speed, 'Set per-stock speed',
      'In the add/edit popup, use the 1–10 slider to control how fast that stock’s price moves.'),
  _Tip(Icons.account_balance_wallet_outlined, 'Funds & profile',
      'Account → Funds to add money. Long-press the "Account" title to edit your profile.'),
];

Future<void> maybeShowTips(BuildContext context) async {
  final p = await SharedPreferences.getInstance();
  if (p.getBool('tips_seen') ?? false) return;
  if (!context.mounted) return;
  await showTips(context);
  await p.setBool('tips_seen', true);
}

Future<void> showTips(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
    builder: (ctx) => const _TipsBody(),
  );
}

class _TipsBody extends StatelessWidget {
  const _TipsBody();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                    color: const Color(0xFFD8D8E0), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Text('Quick tips',
                style: inter(fontSize: 20, fontWeight: FontWeight.w700, color: _ink)),
            const SizedBox(height: 4),
            Text('A few gestures to get around the app.',
                style: inter(fontSize: 13.5, color: AppTheme.textSecondary)),
            const SizedBox(height: 18),
            for (final t in _tips) _row(t),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: Material(
                color: _blue,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => Navigator.pop(context),
                  child: Center(
                      child: Text('Got it',
                          style: inter(fontSize: 15.5, fontWeight: FontWeight.w600, color: Colors.white))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(_Tip t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38, height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: AppTheme.chipBlueBg, borderRadius: BorderRadius.circular(10)),
            child: Icon(t.icon, size: 20, color: _blue),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.title,
                    style: inter(fontSize: 14.5, fontWeight: FontWeight.w600, color: _ink)),
                const SizedBox(height: 2),
                Text(t.body, style: inter(fontSize: 12.8, color: AppTheme.textSecondary, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
