import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quest.dart';
import '../models/shop_item.dart';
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
  int selectedIndex = 0;

  // Starter quests, used the first time the app opens.
  List<Quest> quests = [
    Quest('Finish homework', 20, 5),
    Quest('Study for 30 minutes', 15, 3),
    Quest('Clean your room', 10, 2),
    Quest('Go for a walk', 10, 2),
  ];
  int totalXp = 0;
  int totalGems = 0;

  // Items the player can buy in the shop.
  List<ShopItem> shopItems = [
    ShopItem('Leather Boots', 5, Icons.hiking),
    ShopItem('Iron Shield', 10, Icons.shield),
    ShopItem('Magic Wand', 15, Icons.auto_fix_high),
    ShopItem('Golden Crown', 30, Icons.workspace_premium),
    ShopItem('Dragon Gem', 50, Icons.diamond),
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // SAVE: turns our data into text and stores it on the device.
  Future<void> saveData() async {
    SharedPreferencesAsync prefs = SharedPreferencesAsync();

    // Each quest becomes one line of text: title|xp|gems|isDone
    List<String> lines = [];
    for (Quest quest in quests) {
      lines.add('${quest.title}|${quest.xp}|${quest.gems}|${quest.isDone}');
    }

    // Save the NAMES of the items the player owns.
    List<String> ownedNames = [];
    for (ShopItem item in shopItems) {
      if (item.isOwned) {
        ownedNames.add(item.name);
      }
    }

    await prefs.setStringList('quests', lines);
    await prefs.setInt('totalXp', totalXp);
    await prefs.setInt('totalGems', totalGems);
    await prefs.setStringList('ownedItems', ownedNames);
  }

  // LOAD: reads the saved text and turns it back into our data.
  Future<void> loadData() async {
    SharedPreferencesAsync prefs = SharedPreferencesAsync();

    List<String>? lines = await prefs.getStringList('quests');
    int? savedXp = await prefs.getInt('totalXp');
    int? savedGems = await prefs.getInt('totalGems');
    List<String>? ownedNames = await prefs.getStringList('ownedItems');

    // First time opening the app: keep the starter data and stop.
    if (lines == null) {
      return;
    }

    List<Quest> loadedQuests = [];
    for (String line in lines) {
      List<String> parts = line.split('|');
      Quest quest = Quest(parts[0], int.parse(parts[1]), int.parse(parts[2]));
      quest.isDone = parts[3] == 'true';
      loadedQuests.add(quest);
    }

    setState(() {
      quests = loadedQuests;
      totalXp = savedXp ?? 0;
      totalGems = savedGems ?? 0;

      // If we saved owned items, mark those items as owned again.
      if (ownedNames != null) {
        for (ShopItem item in shopItems) {
          // contains() checks if the name is in the saved list.
          item.isOwned = ownedNames.contains(item.name);
        }
      }
    });
  }

  void addQuest(String title) {
    String cleanTitle = title.replaceAll('|', ' ');
    setState(() {
      quests.add(Quest(cleanTitle, 10, 2));
    });
    saveData();
  }

  void completeQuest(Quest quest) {
    setState(() {
      quest.isDone = true;
      totalXp = totalXp + quest.xp;
      totalGems = totalGems + quest.gems;
    });
    saveData();
  }

  void deleteQuest(Quest quest) {
    setState(() {
      quests.remove(quest);
    });
    saveData();
  }

  // Buys an item if the player can afford it and doesn't own it yet.
  void buyItem(ShopItem item) {
    // && means "and": both parts must be true.
    if (item.isOwned == false && totalGems >= item.price) {
      setState(() {
        totalGems = totalGems - item.price;
        item.isOwned = true;
      });
      saveData();
    }
  }

  @override
  Widget build(BuildContext context) {
 // Same level formula as the Home screen.
    int level = totalXp ~/ 50 + 1;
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
      HeroScreen(shopItems: shopItems),
      ShopScreen(
        shopItems: shopItems,
        totalGems: totalGems,
        onBuyItem: buyItem,
      ),
      KingdomScreen(level: level),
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