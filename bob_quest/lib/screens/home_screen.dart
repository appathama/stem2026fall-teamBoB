import 'package:flutter/material.dart';
import '../models/quest.dart';

class HomeScreen extends StatelessWidget {
  final List<Quest> quests;
  final int totalXp;
  final int totalGems;

  const HomeScreen({
    super.key,
    required this.quests,
    required this.totalXp,
    required this.totalGems,
  });

  final int xpPerLevel = 50;

  int getLevel() {
    return totalXp ~/ xpPerLevel + 1;
  }

  int getXpIntoLevel() {
    return totalXp % xpPerLevel;
  }

  String getLevelTitle(int level) {
    if (level >= 10) {
      return 'Legend';
    } else if (level >= 5) {
      return 'Hero';
    } else if (level >= 3) {
      return 'Adventurer';
    } else {
      return 'Rookie';
    }
  }

  // Finds the unfinished quest with the nearest due date.
  // "Quest?" means the answer can be null (no unfinished quests).
  Quest? findMostUrgent() {
    Quest? urgent;
    for (Quest quest in quests) {
      if (quest.isDone == false) {
        if (urgent == null || quest.daysLeft() < urgent.daysLeft()) {
          urgent = quest;
        }
      }
    }
    return urgent;
  }

  // Bob's mood depends on the deadline of the most urgent quest.
  String getMood(Quest? urgent) {
    if (urgent == null) {
      return 'calm';
    }
    int days = urgent.daysLeft();
    if (days < 0) {
      return 'overwhelmed'; // the deadline has passed
    } else if (days == 0) {
      return 'worried'; // due today and not finished
    } else {
      return 'calm'; // still have time
    }
  }

  String getBobImage(String mood) {
    if (mood == 'worried') {
      return 'assets/images/bob_worried.png';
    } else if (mood == 'overwhelmed') {
      return 'assets/images/bob_overwhelmed.png';
    } else {
      return 'assets/images/bob_calm.png';
    }
  }

  // What Bob says when the player opens the app.
  String getBobMessage(Quest? urgent) {
    if (quests.isEmpty) {
      return 'Welcome, adventurer! Add your first quest to begin.';
    }
    if (urgent == null) {
      return 'All caught up! Great work.';
    }

    int days = urgent.daysLeft();
    String title = urgent.title;

    if (days < 0) {
      return 'Your deadline has passed! "$title" was due ${-days} day(s) ago.';
    } else if (days == 0) {
      return 'You still have not completed "$title"! It is due today.';
    } else if (days == 1) {
      return '"$title" is due tomorrow.';
    } else {
      return '"$title" is due in $days days.';
    }
  }

  @override
  Widget build(BuildContext context) {
    Quest? urgent = findMostUrgent();
    String mood = getMood(urgent);

    int level = getLevel();
    int xpIntoLevel = getXpIntoLevel();
    String levelTitle = getLevelTitle(level);
    double progress = xpIntoLevel / xpPerLevel;

    return Scaffold(
      appBar: AppBar(title: const Text('bob_quest')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Bob's speech bubble, like in the comic.
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.black, width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                getBobMessage(urgent),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, color: Colors.black),
              ),
            ),
            const SizedBox(height: 8),
            Image.asset(getBobImage(mood), height: 260),
            const SizedBox(height: 12),
            Text(
              'Level $level - $levelTitle',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  LinearProgressIndicator(value: progress, minHeight: 12),
                  const SizedBox(height: 4),
                  Text('$xpIntoLevel / $xpPerLevel XP to next level'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'XP: $totalXp     Gems: $totalGems',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}