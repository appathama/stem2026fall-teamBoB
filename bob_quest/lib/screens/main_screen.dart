import 'package:flutter/material.dart';
import '../models/quest.dart';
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

  // The app's data lives HERE so every screen can share it.
  List<Quest> quests = [
    Quest('Finish homework', 20, 5),
    Quest('Study for 30 minutes', 15, 3),
    Quest('Clean your room', 10, 2),
    Quest('Go for a walk', 10, 2),
  ];
  int totalXp = 0;
  int totalGems = 0;

  // Adds a new quest worth 10 XP and 2 gems.
  void addQuest(String title) {
    setState(() {
      quests.add(Quest(title, 10, 2));
    });
  }

  // Marks a quest done and gives the rewards.
  void completeQuest(Quest quest) {
    setState(() {
      quest.isDone = true;
      totalXp = totalXp + quest.xp;
      totalGems = totalGems + quest.gems;
    });
  }

  // Removes a quest from the list.
  void deleteQuest(Quest quest) {
    setState(() {
      quests.remove(quest);
    });
  }

  @override
  Widget build(BuildContext context) {
    // The screens are made here so they always get the newest data.
    List<Widget> screens = [
      HomeScreen(quests: quests, totalXp: totalXp, totalGems: totalGems),
      QuestsScreen(
        quests: quests,
        totalXp: totalXp,
        totalGems: totalGems,
        onAddQuest: addQuest,
        onCompleteQuest: completeQuest,
        onDeleteQuest: deleteQuest,
      ),
      const HeroScreen(),
      const ShopScreen(),
      const KingdomScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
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