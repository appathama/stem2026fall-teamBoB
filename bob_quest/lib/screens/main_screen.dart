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

  // The most quests per day that can give rewards. Change it to test!
  int dailyRewardLimit = 3;

  List<Quest> quests = [];
  int totalXp = 0;
  int totalGems = 0;

  // These track how many rewards were earned today.
  int rewardedToday = 0;
  String rewardDay = '';

    List<ShopItem> shopItems = [
    ShopItem('Leather Boots', 5, Icons.hiking, 'assets/images/gear_boots.png'),
    ShopItem('Iron Shield', 10, Icons.shield, 'assets/images/gear_shield.png'),
    ShopItem('Magic Wand', 15, Icons.auto_fix_high, 'assets/images/gear_wand.png'),
    ShopItem('Golden Crown', 30, Icons.workspace_premium, 'assets/images/gear_crown.png'),
    ShopItem('Dragon Gem', 50, Icons.diamond, 'assets/images/gear_gem.png'),
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> saveData() async {
    SharedPreferencesAsync prefs = SharedPreferencesAsync();

    // Each quest becomes one line: title|xp|gems|isDone|dueDate
    List<String> lines = [];
    for (Quest quest in quests) {
      String dueText = quest.dueDate.toIso8601String();
      lines.add(
          '${quest.title}|${quest.xp}|${quest.gems}|${quest.isDone}|$dueText');
    }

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
    await prefs.setInt('rewardedToday', rewardedToday);
    await prefs.setString('rewardDay', rewardDay);
  }

  Future<void> loadData() async {
    SharedPreferencesAsync prefs = SharedPreferencesAsync();

    List<String>? lines = await prefs.getStringList('quests');
    int? savedXp = await prefs.getInt('totalXp');
    int? savedGems = await prefs.getInt('totalGems');
    List<String>? ownedNames = await prefs.getStringList('ownedItems');
    int? savedRewarded = await prefs.getInt('rewardedToday');
    String? savedRewardDay = await prefs.getString('rewardDay');

    // First time opening the app: nothing saved yet.
    if (lines == null) {
      return;
    }

    List<Quest> loadedQuests = [];
    for (String line in lines) {
      List<String> parts = line.split('|');

      // Older saves have no due date, so we use today for those.
      DateTime due = DateTime.now();
      if (parts.length > 4) {
        due = DateTime.parse(parts[4]);
      }

      Quest quest =
          Quest(parts[0], int.parse(parts[1]), int.parse(parts[2]), due);
      quest.isDone = parts[3] == 'true';
      loadedQuests.add(quest);
    }

    setState(() {
      quests = loadedQuests;
      totalXp = savedXp ?? 0;
      totalGems = savedGems ?? 0;
      rewardedToday = savedRewarded ?? 0;
      rewardDay = savedRewardDay ?? '';

      if (ownedNames != null) {
        for (ShopItem item in shopItems) {
          item.isOwned = ownedNames.contains(item.name);
        }
      }
    });
  }

  // Today's date as text, like 2026-11-7.
  String getTodayText() {
    DateTime now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  // Shows a small message at the bottom of the screen.
  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  // Every quest is worth the same, so players can't make up huge rewards.
  void addQuest(String title, DateTime dueDate) {
    String cleanTitle = title.replaceAll('|', ' ');
    setState(() {
      quests.add(Quest(cleanTitle, 20, 5, dueDate));
    });
    saveData();
  }

  void completeQuest(Quest quest) {
    // A new day? Start counting rewards again from 0.
    String today = getTodayText();
    if (rewardDay != today) {
      rewardDay = today;
      rewardedToday = 0;
    }

    // Decide whether this quest earns rewards.
    bool earnsReward = false;
    String message = '';
    if (quest.daysLeft() < 0) {
      message = 'Late! Overdue quests give no rewards.';
    } else if (rewardedToday >= dailyRewardLimit) {
      message = 'Daily reward limit reached. No rewards this time.';
    } else {
      earnsReward = true;
      message = 'Quest complete! +${quest.xp} XP, +${quest.gems} gems';
    }

    setState(() {
      quest.isDone = true;
      if (earnsReward) {
        totalXp = totalXp + quest.xp;
        totalGems = totalGems + quest.gems;
        rewardedToday = rewardedToday + 1;
      }
    });

    showMessage(message);
    saveData();
  }

  void deleteQuest(Quest quest) {
    setState(() {
      quests.remove(quest);
    });
    saveData();
  }

  void buyItem(ShopItem item) {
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
    int level = totalXp ~/ 50 + 1;

    List<Widget> screens = [
      HomeScreen(quests: quests, totalXp: totalXp, totalGems: totalGems, shopItems: shopItems,),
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