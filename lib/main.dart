import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'theme/app_theme.dart';
import 'state/app_state.dart';
import 'screens/watchlist_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/portfolio_screen.dart';
import 'screens/ipo_screen.dart';
import 'screens/account_screen.dart';

void main() {
  AppState.I; // start the live price ticker
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  /// initialIndex / portfolioTab let the render tests open any screen directly.
  final int initialIndex;
  final int portfolioTab;
  const MyApp({super.key, this.initialIndex = 0, this.portfolioTab = 0});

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
      title: 'Stock Trading App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: HomeScreen(initialIndex: initialIndex, portfolioTab: portfolioTab),
    );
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
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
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
            _navItem('profile', 'DEMOUSER'),
          ],
        ),
      ),
    );
  }
}
