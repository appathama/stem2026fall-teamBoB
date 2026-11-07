import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'quests_screen.dart';
import 'hero_screen.dart';
import 'shop_screen.dart';
import 'kingdom_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Which tab is selected. 0 = Home, 1 = Quests, and so on.
  int selectedIndex = 0;

  // The five screens, in the same order as the tabs.
  final List<Widget> screens = [
    const HomeScreen(),
    const QuestsScreen(),
    const HeroScreen(),
    const ShopScreen(),
    const KingdomScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Show the screen that matches the selected tab.
      body: screens[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        // When a tab is tapped, save its number and redraw.
        onTap: (int index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Quests'),
          BottomNavigationBarItem(icon: Icon(Icons.shield), label: 'Hero'),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Shop'),
          BottomNavigationBarItem(icon: Icon(Icons.castle), label: 'Kingdom'),
        ],
      ),
    );
  }
}