import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/orders_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';

class CustomBottomNav extends StatelessWidget {
  final int activeIndex;
  const CustomBottomNav({super.key, required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryOrange = isDark
        ? const Color(0xFFFF9E79)
        : const Color(0xFFFF6B35);

    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: activeIndex,
      selectedItemColor: primaryOrange, // DYNAMIC ACCENT
      unselectedItemColor: Colors.grey,
      onTap: (index) {
        if (index == activeIndex) return;
        Widget screen;
        switch (index) {
          case 0:
            screen = const HomeScreen();
            break;
          case 1:
            screen = const OrdersScreen();
            break;
          case 2:
            screen = const CartScreen();
            break;
          case 3:
            screen = const ProfileScreen();
            break;
          case 4:
            screen = const SettingsScreen();
            break;
          default:
            screen = const HomeScreen();
        }
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation1, animation2) => screen,
            transitionDuration: Duration.zero,
          ),
        );
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          label: 'Orders',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_bag_outlined),
          label: 'Cart',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Profile',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings_outlined),
          label: 'Settings',
        ),
      ],
    );
  }
}
