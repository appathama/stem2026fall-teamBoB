import 'package:flutter/material.dart';
import '../models/quest.dart';
import '../models/shop_item.dart';
import '../widgets/bob_view.dart';

class HomeScreen extends StatelessWidget {
  final List<Quest> quests;
  final int totalXp;
  final int totalGems;
  final List<ShopItem> shopItems;

  const HomeScreen({
    super.key,
    required this.quests,
    required this.totalXp,
    required this.totalGems,
    required this.shopItems,
  });

  final int xpPerLevel = 50;

  int getLevel() {
    return totalXp ~/ xpPerLevel + 1;
  }

  int getXpIntoLevel() {
    return totalXp % xpPerLevel;
  }

  String getLevelTitle() {
    int level = getLevel();
    if (level >= 10) return 'Legend';
    if (level >= 5) return 'Hero';
    if (level >= 3) return 'Adventurer';
    return 'Rookie';
  }

  // The unfinished quest with the nearest due date (null if there is none)
  Quest? findMostUrgent() {
    Quest? urgent;
    for (Quest quest in quests) {
      if (!quest.isDone) {
        if (urgent == null || quest.daysLeft() < urgent.daysLeft()) {
          urgent = quest;
        }
      }
    }
    return urgent;
  }

  String getMood(Quest? urgent) {
    if (urgent == null) return 'calm';
    int days = urgent.daysLeft();
    if (days < 0) return 'overwhelmed';
    if (days == 0) return 'worried';
    return 'calm';
  }

  String getBobImage(String mood) {
    return 'assets/images/bob_$mood.png';
  }

  String getBobMessage(Quest? urgent) {
    if (quests.isEmpty) {
      return 'Welcome, adventurer! Add your first quest to begin.';
    }
    if (urgent == null) {
      return 'All caught up! Great work.';
    }
    int days = urgent.daysLeft();
    if (days < 0) {
      return 'Your deadline has passed! "${urgent.title}" was due ${-days} day(s) ago.';
    }
    if (days == 0) {
      return 'You still have not completed "${urgent.title}"! It is due today.';
    }
    if (days == 1) {
      return '"${urgent.title}" is due tomorrow.';
    }
    return '"${urgent.title}" is due in $days days.';
  }

  @override
  Widget build(BuildContext context) {
    Quest? urgent = findMostUrgent();
    String mood = getMood(urgent);

    // Collect the pictures of the gear Bob owns
    List<String> ownedGear = [];
    for (ShopItem item in shopItems) {
      if (item.isOwned) {
        ownedGear.add(item.gearImage);
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.black, width: 3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  getBobMessage(urgent),
                  style: const TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              BobView(
                bobImage: getBobImage(mood),
                gearImages: ownedGear,
                height: 340,
              ),
              Text(
                'Level ${getLevel()} - ${getLevelTitle()}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: getXpIntoLevel() / xpPerLevel,
                minHeight: 10,
              ),
              const SizedBox(height: 8),
              Text('XP: $totalXp   |   Gems: $totalGems'),
            ],
          ),
        ),
      ),
    );
  }
}