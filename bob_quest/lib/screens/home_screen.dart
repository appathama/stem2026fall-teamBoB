import 'package:flutter/material.dart';
import '../models/quest.dart';
import '../models/shop_item.dart';
import '../widgets/bob_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'story_screen.dart';
import '../widgets/quote_card.dart';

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

      // Every unfinished quest adds stress points. Closer deadlines add more.
    // Every unfinished quest adds stress points. Closer deadlines add more.
  int getStress() {
    int stress = 0;
    for (Quest quest in quests) {
      if (!quest.isDone) {
        int days = quest.daysLeft();
        if (days < 0) {
          stress = stress + 6; // overdue
        } else if (days == 0) {
          stress = stress + 2; // due today
        } else if (days <= 7) {
          stress = stress + 1; // due this week
        }
      }
    }
    return stress;
  }

  String getMood() {
    int stress = getStress();
    if (stress >= 6) return 'overwhelmed';
    if (stress >= 2) return 'worried';
    return 'calm';
  }
  // Extra line under Bob's message when several quests are waiting
  String getExtraLine() {
    int unfinished = 0;
    int overdue = 0;
    for (Quest quest in quests) {
      if (!quest.isDone) {
        unfinished = unfinished + 1;
        if (quest.daysLeft() < 0) {
          overdue = overdue + 1;
        }
      }
    }

    if (unfinished <= 1) return '';

    String line = '\n\nYou have $unfinished unfinished quests';
    if (overdue > 0) {
      line = '$line ($overdue overdue)';
    }
    return '$line.';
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
    Future<void> logout(BuildContext context) async {
    SharedPreferencesAsync prefs = SharedPreferencesAsync();
    await prefs.remove('loggedInUser');
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }
  @override
  Widget build(BuildContext context) {
    Quest? urgent = findMostUrgent();
    String mood = getMood();

    // Collect the pictures of the gear Bob owns
    List<String> ownedGear = [];
    for (ShopItem item in shopItems) {
      if (item.isOwned) {
        ownedGear.add(item.gearImage);
      }
    }

    return Scaffold(
            appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_stories),
            tooltip: 'Replay story',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const StoryScreen(isReplay: true),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: () {
              logout(context);
            },
          ),
        ],
      ),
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
                getBobMessage(urgent) + getExtraLine(),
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
              Text('XP: $totalXp   |   Gems: $totalGems'), const QuoteCard(),
            ],
          ),
        ),
      ),
    );
  }
}