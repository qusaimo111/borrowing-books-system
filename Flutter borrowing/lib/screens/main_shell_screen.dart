import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';

class MainShellScreen extends StatefulWidget {
  final String role;
  final int initialIndex;

  const MainShellScreen({super.key, this.role = 'user', this.initialIndex = 0});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  static const Color _primaryTeal = Color(0xFF00A8B5);
  late int _currentIndex;
  // التبويبات التي فتحها المستخدم فقط هي التي تُبنى
  final Set<int> _visited = {};
  final GlobalKey<FavoritesScreenState> _favoritesKey =
      GlobalKey<FavoritesScreenState>();
  final GlobalKey<OrdersScreenState> _ordersKey =
      GlobalKey<OrdersScreenState>();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _visited.add(_currentIndex);
  }

  void _onTabSelected(int index) {
    final wasVisited = _visited.contains(index);
    setState(() {
      _currentIndex = index;
      _visited.add(index);
    });
    // أول فتح للتبويب يحمّل بياناته لوحده
    if (!wasVisited) return;
    if (index == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _favoritesKey.currentState?.refresh();
      });
    } else if (index == 2) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _ordersKey.currentState?.refresh();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(role: widget.role),
      FavoritesScreen(key: _favoritesKey),
      OrdersScreen(key: _ordersKey),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          for (var i = 0; i < pages.length; i++)
            _visited.contains(i) ? pages[i] : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: _primaryTeal,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: _onTabSelected,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: 'home_tab'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.favorite_border),
            activeIcon: const Icon(Icons.favorite),
            label: 'favorites_tab'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.receipt_long_outlined),
            activeIcon: const Icon(Icons.receipt_long),
            label: 'orders_tab'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person_rounded),
            label: 'profile_tab'.tr(),
          ),
        ],
      ),
    );
  }
}
