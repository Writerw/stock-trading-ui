import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

// Simple back + centered title bar on the grey band.
class _BackBar extends StatelessWidget {
  final String title;
  const _BackBar({required this.title});
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.topSection,
      height: 55.6,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            behavior: HitTestBehavior.opaque,
            child: const Icon(Icons.arrow_back_ios_new, size: 20, color: AppTheme.textPrimary),
          ),
          Expanded(
            child: Center(
              child: Text(title,
                  style: inter(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            ),
          ),
          const SizedBox(width: 20),
        ],
      ),
    );
  }
}

class FundsScreen extends StatelessWidget {
  const FundsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.topSection,
      body: SafeArea(
        bottom: false,
        child: AnimatedBuilder(
          animation: AppState.I,
          builder: (context, _) {
            final s = AppState.I;
            return Column(
              children: [
                const _BackBar(title: 'Funds'),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      // available margin card
                      Container(
                        margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6)],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Available margin (Cash + Collateral)',
                                    style: inter(fontSize: 13, color: AppTheme.textSecondary)),
                                const SizedBox(width: 6),
                                const Icon(Icons.info_outline, size: 16, color: AppTheme.blue),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text('₹${groupInr(s.availableMargin)}',
                                style: inter(fontSize: 27, fontWeight: FontWeight.w700, color: AppTheme.blue)),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _ring(),
                                const SizedBox(width: 8),
                                Text('View statement',
                                    style: inter(fontSize: 15, fontWeight: FontWeight.w500, color: AppTheme.blue)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // action buttons
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: _bigBtn('Add funds', Icons.add, AppTheme.green,
                                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddFundsScreen()))),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _bigBtn('Withdraw', Icons.replay, AppTheme.blue,
                                  () => _withdrawSheet(context)),
                            ),
                          ],
                        ),
                      ),
                      // available cash / used margin
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                        child: Row(
                          children: [
                            Expanded(child: _twoLine('Available cash', groupInr(s.availableCash))),
                            Expanded(child: _twoLine('Used margin', groupInr(s.usedMargin))),
                          ],
                        ),
                      ),
                      const Divider(height: 1, thickness: 0.6, color: AppTheme.divider),
                      const SizedBox(height: 4),
                      _breakRow('Opening balance', s.openingBalance, alt: true),
                      _breakRow('Payin', s.payin, alt: false),
                      _breakRow('Payout', s.payout, alt: true),
                      _breakRow('SPAN', 0, alt: false),
                      _breakRow('Delivery margin', 0, alt: true),
                      _breakRow('Exposure', 0, alt: false),
                      _breakRow('Option premium', 0, alt: true),
                      const SizedBox(height: 18),
                      const Divider(height: 1, thickness: 0.6, color: AppTheme.divider),
                      _breakRow('Collateral (Liquid funds)', 0, alt: true),
                      _breakRow('Collateral (Equity)', 0, alt: false),
                      _breakRow('Total collateral', 0, alt: true),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _ring() => Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
            shape: BoxShape.circle, border: Border.all(color: AppTheme.blue, width: 3.5)),
      );

  Widget _bigBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: Colors.white),
              const SizedBox(width: 10),
              Text(label, style: inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _twoLine(String label, String value) {
    return Column(
      children: [
        Text(label, style: inter(fontSize: 13.5, color: AppTheme.textSecondary)),
        const SizedBox(height: 8),
        Text(value, style: inter(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
      ],
    );
  }

  Widget _breakRow(String label, double value, {required bool alt}) {
    return Container(
      color: alt ? const Color(0xFFF7F8FA) : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Expanded(child: Text(label, style: inter(fontSize: 15, color: AppTheme.textPrimary))),
          Text(groupInr(value), style: inter(fontSize: 15, color: AppTheme.textPrimary)),
        ],
      ),
    );
  }
}

void _withdrawSheet(BuildContext context) {
  final ctrl = TextEditingController();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
          left: 18, right: 18, top: 18, bottom: 18 + MediaQuery.of(ctx).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Withdraw funds',
              style: inter(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E))),
          const SizedBox(height: 4),
          Text('Available cash ₹${groupInr(AppState.I.availableCash)}',
              style: inter(fontSize: 13, color: AppTheme.textSecondary)),
          const SizedBox(height: 16),
          TextField(
            controller: ctrl,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            autofocus: true,
            style: inter(fontSize: 18, color: const Color(0xFF1A1A2E)),
            decoration: InputDecoration(
              prefixText: '₹ ',
              hintText: 'Enter amount',
              hintStyle: inter(fontSize: 18, color: const Color(0xFFB8B8C6)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              filled: true,
              fillColor: const Color(0xFFF7F8FA),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE3E6EC))),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppTheme.blue, width: 1.4)),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: AppTheme.blue,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  final amt = double.tryParse(ctrl.text.trim()) ?? 0;
                  AppState.I.withdraw(amt);
                  Navigator.pop(ctx);
                  if (amt > 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('₹${groupInr(amt)} withdrawn')),
                    );
                  }
                },
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text('Withdraw',
                      style: inter(fontSize: 15.5, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ─────────────────────────── Add funds ───────────────────────────

class AddFundsScreen extends StatefulWidget {
  const AddFundsScreen({super.key});
  @override
  State<AddFundsScreen> createState() => _AddFundsScreenState();
}

class _AddFundsScreenState extends State<AddFundsScreen> {
  final _amount = TextEditingController();

  void _commit() {
    final amt = double.tryParse(_amount.text.trim()) ?? 0;
    if (amt <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter an amount first')),
      );
      return;
    }
    AppState.I.addFunds(amt);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('₹${groupInr(amt)} added to your balance')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: SafeArea(
        bottom: false,
        child: AnimatedBuilder(
          animation: AppState.I,
          builder: (context, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _BackBar(title: 'Add funds'),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                        child: Row(
                          children: [
                            Text('Balance ',
                                style: inter(fontSize: 18, color: AppTheme.textPrimary)),
                            Text('₹${groupInr(AppState.I.availableMargin)}',
                                style: inter(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                          ],
                        ),
                      ),
                      const Divider(height: 1, thickness: 0.6, color: AppTheme.divider),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                        child: Text('Amount',
                            style: inter(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TextField(
                          controller: _amount,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          style: inter(fontSize: 22, color: const Color(0xFF1A1A2E)),
                          decoration: InputDecoration(
                            prefixText: '₹  ',
                            prefixStyle: inter(fontSize: 22, color: const Color(0xFFB8B8C6)),
                            hintText: 'Enter amount',
                            hintStyle: inter(fontSize: 22, color: const Color(0xFFCFCFD6)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Color(0xFFE3E6EC))),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppTheme.blue, width: 1.4)),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                        child: Text('Select bank account',
                            style: inter(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                      ),
                      const Divider(height: 1, thickness: 0.6, color: AppTheme.divider),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text('ICICI BANK  *1234',
                                  style: inter(fontSize: 18, color: AppTheme.textPrimary)),
                            ),
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle, border: Border.all(color: AppTheme.blue, width: 2)),
                              child: Center(
                                child: Container(
                                  width: 11,
                                  height: 11,
                                  decoration: const BoxDecoration(color: AppTheme.blue, shape: BoxShape.circle),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        child: Text('Manage bank accounts',
                            style: inter(fontSize: 15, color: AppTheme.blue)),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                        child: Text('Pay with',
                            style: inter(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                      ),
                      const Divider(height: 1, thickness: 0.6, color: AppTheme.divider),
                      _payRow('UPI', _badge('UPI')),
                      _payRow('BHIM', _badge('BHIM')),
                      _payRow('Google Pay', _badge('G Pay')),
                      _payRow('Net Banking', _badge('NET')),
                      _payRow('Others', const Icon(Icons.account_balance, size: 26, color: AppTheme.blue)),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _badge(String t) => Container(
        width: 44,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3), border: Border.all(color: const Color(0xFFBFC4CC))),
        child: Text(t,
            style: inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
      );

  Widget _payRow(String label, Widget leading) {
    return Column(
      children: [
        InkWell(
          onTap: _commit,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                SizedBox(width: 48, child: Center(child: leading)),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(label, style: inter(fontSize: 18, color: AppTheme.textPrimary)),
                ),
                const Icon(Icons.chevron_right, size: 24, color: AppTheme.blue),
              ],
            ),
          ),
        ),
        const Divider(height: 1, thickness: 0.6, color: AppTheme.divider),
      ],
    );
  }
}
