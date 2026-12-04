import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/kite_text.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/kite_app_bar.dart';
import '../widgets/editors.dart';
import 'funds_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  static const Color _nameGrey = Color(0xFF464653);
  static const Color _emailGrey = Color(0xFF9D9DB1);

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'DU';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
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
            final s = AppState.I;
            return Column(
              children: [
                // Long-press the top "Account" title to edit demo details + app branding
                GestureDetector(
                  onLongPress: () => showAccountEditor(context),
                  behavior: HitTestBehavior.opaque,
                  child: const KiteAppBar(title: 'Account'),
                ),
                // "Demo User" + bell (plain — edit is via long-press on "Account")
                Container(
                  color: AppTheme.topSection,
                  padding: const EdgeInsets.fromLTRB(16.5, 2, 18, 12),
                  child: Row(
                    children: [
                      Text(s.accountName, style: inter(fontSize: 17.4, color: _nameGrey)),
                      const Spacer(),
                      const Icon(Icons.notifications_none, size: 26, color: AppTheme.textPrimary),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      Stack(
                        children: [
                          Positioned(
                            top: 0.0, left: 0.0, right: 0.0, height: 40,
                            child: Container(color: AppTheme.topSection),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: _profileCard(context, s),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20.5, 6, 20.5, 12),
                        child: Text('Account',
                            style: inter(fontSize: 14.5, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                      ),
                      const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
                      _row('Funds', Icons.currency_rupee,
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const FundsScreen()))),
                      _row('Mandates', Icons.event_repeat),
                      _row('App Code', Icons.lock_open_outlined),
                      _row('Profile', Icons.person_outline, onTap: () => showAccountEditor(context)),
                      _row('Settings', Icons.settings_outlined),
                      _row('Connected apps', Icons.view_in_ar_outlined),
                      _row('Logout', Icons.logout),

                      const SizedBox(height: 18),
                      _sectionHeader('Console', trailing: _consoleRing()),
                      _consoleLinks(),

                      const SizedBox(height: 14),
                      const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
                      _sectionHeader('Support'),
                      const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
                      _row('Support portal', Icons.support),
                      _row('User manual', Icons.help_outline),
                      _row('Contact', Icons.call),

                      const SizedBox(height: 14),
                      const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
                      _sectionHeader('Others'),
                      const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
                      _row('Invite friends', Icons.person_add_alt_outlined),
                      _row('Licenses', Icons.description_outlined),

                      _footer(),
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

  Widget _profileCard(BuildContext context, AppState s) {
    return GestureDetector(
      onTap: () => showAccountEditor(context),
      child: Material(
        elevation: 1,
        borderRadius: BorderRadius.circular(8),
        shadowColor: Colors.black.withOpacity(0.12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Column(
            children: [
              Container(
                color: AppTheme.surface,
                padding: const EdgeInsets.fromLTRB(20.5, 16, 20.6, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('DEMOUSER', style: inter(fontSize: 17.4, color: _nameGrey)),
                          const SizedBox(height: 6),
                          Text(s.accountEmail, style: inter(fontSize: 11.9, color: _emailGrey)),
                        ],
                      ),
                    ),
                    Container(
                      width: 79,
                      height: 79,
                      alignment: Alignment.center,
                      clipBehavior: Clip.antiAlias,
                      decoration: const BoxDecoration(color: AppTheme.chipBlueBg, shape: BoxShape.circle),
                      child: s.accountImage != null
                          ? Image.memory(s.accountImage!, fit: BoxFit.cover, width: 79, height: 79)
                          : Text(_initials(s.accountName),
                              style: inter(fontSize: 31.9, fontWeight: FontWeight.w500, color: AppTheme.avatarText)),
                    ),
                  ],
                ),
              ),
              Container(
                color: AppTheme.rowAltBg,
                padding: const EdgeInsets.fromLTRB(20.5, 12, 20.5, 12),
                child: Row(
                  children: [
                    Text('Privacy mode',
                        style: inter(fontSize: 14.5, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                    const SizedBox(width: 23.6),
                    _toggleOff(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toggleOff() {
    return SizedBox(
      width: 32,
      height: 20,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Container(
            height: 14,
            decoration: BoxDecoration(color: const Color(0xFFCFCFD6), borderRadius: BorderRadius.circular(7)),
          ),
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 2, offset: const Offset(0, 1))],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, IconData icon, {VoidCallback? onTap}) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20.5, 19.5, 22, 19.5),
            child: Row(
              children: [
                Expanded(child: Text(label, style: inter(fontSize: 14.5, color: AppTheme.textPrimary))),
                Icon(icon, size: 20, color: _emailGrey),
              ],
            ),
          ),
        ),
        const Divider(height: 0.6, thickness: 0.5, color: AppTheme.divider),
      ],
    );
  }

  Widget _sectionHeader(String title, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20.5, 16, 18, 12),
      child: Row(
        children: [
          Text(title, style: inter(fontSize: 14.5, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
          const Spacer(),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _consoleRing() {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.blue, width: 4),
      ),
    );
  }

  Widget _consoleLinks() {
    const links = ['Portfolio', 'Tradebook', 'P&L', 'Tax P&L', 'Gift stocks', 'Family', 'Downloads'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 0, 20, 18),
      child: Wrap(
        spacing: 38,
        runSpacing: 22,
        children: [
          for (final l in links) Text(l, style: inter(fontSize: 14.5, color: AppTheme.blue)),
        ],
      ),
    );
  }

  Widget _footer() {
    final s = AppState.I;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20.5, 20, 20.5, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // live app branding (name + icon set in the edit popup)
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: AppTheme.chipBlueBg, borderRadius: BorderRadius.circular(10)),
                clipBehavior: Clip.antiAlias,
                child: s.appIcon != null
                    ? Image.memory(s.appIcon!, fit: BoxFit.cover, width: 42, height: 42)
                    : const Icon(Icons.show_chart, color: AppTheme.blue, size: 24),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.appName,
                      style: inter(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                  const SizedBox(height: 2),
                  Text('Kite v3 b253', style: inter(fontSize: 11.9, color: _emailGrey)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset('assets/icons/brand_mark.svg', width: 26, height: 26),
                const SizedBox(width: 10),
                Text('ZERODHA',
                    style: inter(fontSize: 23, fontWeight: FontWeight.w700, letterSpacing: 2, color: const Color(0xFFCFCFD6))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
