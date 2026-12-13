import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'theme/app_theme.dart';
import 'state/app_state.dart';
import 'state/access_service.dart';
import 'screens/watchlist_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/portfolio_screen.dart';
import 'screens/ipo_screen.dart';
import 'screens/account_screen.dart';
import 'screens/login_screen.dart';
import 'state/tour.dart';
import 'widgets/tour_overlay.dart';

void main() {
  AppState.I; // start the live price ticker
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  /// initialIndex / portfolioTab let the render tests open any screen directly.
  /// bypassGate skips the access-key gate (used by render tests).
  final int initialIndex;
  final int portfolioTab;
  final bool bypassGate;
  const MyApp({super.key, this.initialIndex = 0, this.portfolioTab = 0, this.bypassGate = false});

  @override
  Widget build(BuildContext context) {
    // White status bar + white system navigation bar for light theme
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ));

    return MaterialApp(
      title: 'Kite',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // Fixed text scale so the app ignores the device's font-size setting:
      // web stays 1.0 (already perfect); mobile is 15% larger.
      builder: (context, child) {
        final scale = kIsWeb ? 1.0 : 1.15;
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: bypassGate
          ? HomeScreen(initialIndex: initialIndex, portfolioTab: portfolioTab)
          : const _RootGate(),
    );
  }
}

enum _Mode { loading, login, app }

/// Decides what to show on launch: the app (skip ON or a valid stored key),
/// or the access-key login screen. Admin lives only on the server now.
class _RootGate extends StatefulWidget {
  const _RootGate();
  @override
  State<_RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<_RootGate> {
  _Mode _mode = _Mode.loading;

  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    final skip = await AccessService.fetchSkip();
    if (!mounted) return;
    if (skip) {
      setState(() => _mode = _Mode.app);
      return;
    }
    final saved = await AccessService.savedKey();
    if (saved != null && saved.isNotEmpty) {
      final ok = await AccessService.validateKey(saved);
      if (!mounted) return;
      if (ok) {
        setState(() => _mode = _Mode.app);
        return;
      }
    }
    setState(() => _mode = _Mode.login);
  }

  @override
  Widget build(BuildContext context) {
    switch (_mode) {
      case _Mode.loading:
        return const Scaffold(
          backgroundColor: Colors.white,
          body: Center(child: CircularProgressIndicator(color: Color(0xFF2163F3))),
        );
      case _Mode.login:
        return LoginScreen(onSuccess: () => setState(() => _mode = _Mode.app));
      case _Mode.app:
        return const HomeScreen();
    }
  }
}

class HomeScreen extends StatefulWidget {
  final int initialIndex;
  final int portfolioTab;
  const HomeScreen({super.key, this.initialIndex = 0, this.portfolioTab = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _currentIndex = widget.initialIndex;

  @override
  void initState() {
    super.initState();
    TourController.I.switchTab = (t) {
      if (mounted) setState(() => _currentIndex = t);
    };
    // Start the guided tour on first launch.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (!await TourController.seen()) {
        TourController.I.start(buildTourSteps());
      }
    });
  }

  static const Color _inactiveColor = Color(0xFF424250); // exact grey from the Kite screenshot
  static const Color _activeColor = Color(0xFF4385F3); // Kite active nav blue

  // Builds a nav item using the traced SVG icon: blue when selected, grey when not.
  BottomNavigationBarItem _navItem(String name, String label) {
    return BottomNavigationBarItem(
      icon: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: SvgPicture.asset(
          'assets/icons/$name.svg',
          width: 24,
          height: 24,
          colorFilter: const ColorFilter.mode(_inactiveColor, BlendMode.srcIn),
        ),
      ),
      activeIcon: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: SvgPicture.asset(
          'assets/icons/$name.svg',
          width: 24,
          height: 24,
          colorFilter: const ColorFilter.mode(_activeColor, BlendMode.srcIn),
        ),
      ),
      label: label,
    );
  }

  late final List<Widget> _screens = [
    const WatchlistScreen(),
    const OrdersScreen(),
    PortfolioScreen(initialTab: widget.portfolioTab),
    const IpoScreen(),
    const AccountScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      // Listen to AppState too: the profile tab in the bottom nav shows the
      // current Client ID, so it must refresh the moment the user edits it
      // (Profile editor -> setAccount -> notifyListeners).
      animation: Listenable.merge([TourController.I, AppState.I]),
      builder: (context, _) {
        return Stack(
          children: [
            _shell(),
            if (TourController.I.active) const Positioned.fill(child: TourOverlay()),
          ],
        );
      },
    );
  }

  Widget _shell() {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        key: TourKeys.bottomNav,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: AppTheme.divider,
              width: 0.5,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: _activeColor,
          unselectedItemColor: _inactiveColor,
          selectedFontSize: 11.9,
          unselectedFontSize: 11.9,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w400),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w400),
          items: [
            _navItem('watchlist', 'Watchlist'),
            _navItem('orders', 'Orders'),
            _navItem('portfolio', 'Portfolio'),
            _navItem('ipo', 'IPO & Bids'),
            // Bottom profile tab mirrors the live Client ID (default AB1234,
            // persisted; updates instantly when edited in the Profile editor).
            _navItem('profile', AppState.I.clientId),
          ],
        ),
      ),
    );
  }
}
