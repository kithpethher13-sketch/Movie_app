import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'about_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    SearchScreen(),
    AboutScreen(),
  ];

  final List<_NavItem> _navItems = const [
    _NavItem(label: 'Home',   icon: Icons.home_outlined,   activeIcon: Icons.home),
    _NavItem(label: 'Search', icon: Icons.search_outlined,  activeIcon: Icons.search),
    _NavItem(label: 'About',  icon: Icons.info_outline,     activeIcon: Icons.info),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: _screens[_currentIndex],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: _navItems
              .map((n) => BottomNavigationBarItem(
                    icon: Icon(n.icon),
                    activeIcon: Icon(n.activeIcon),
                    label: n.label,
                  ))
              .toList(),
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _NavItem({required this.label, required this.icon, required this.activeIcon});
}