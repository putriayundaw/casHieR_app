import 'package:flutter/material.dart';
import 'package:cashier_app/product/product_screen.dart';
import 'package:cashier_app/product/report_screen.dart';
import 'package:cashier_app/screen/setting.dart';
import 'package:cashier_app/utils/constans/colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    _buildHomeContent(),
    buildCustomerScreen(),
    const ProductScreen(),
    StrukPage(),
    const SettingsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.Blue,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Customer'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Product'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Report'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  static Widget _buildHomeContent() {
    return const Center(child: Text('Home'));
  }

  static Widget buildCustomerScreen() {
    return const Center(child: Text('Customer'));
  }
}
