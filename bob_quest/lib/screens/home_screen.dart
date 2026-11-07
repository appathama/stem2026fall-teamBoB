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

  // How much XP it takes to go up one level.
  final int xpPerLevel = 50;

  // ~/ is "integer division": 120 ~/ 50 is 2 (decimals are dropped).
  // We add 1 because everyone starts at level 1.
  int getLevel() {
    return totalXp ~/ xpPerLevel + 1;
  }

  // % gives the remainder: 120 % 50 is 20.
  // That is the XP the player has earned inside the current level.
  int getXpIntoLevel() {
    return totalXp % xpPerLevel;
  }

  // A fun title that changes as the level goes up.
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

  // Counts how many quests are not finished yet.
  int countUnfinished() {
    int count = 0;
    for (Quest quest in quests) {
      if (quest.isDone == false) {
        count = count + 1;
      }
    }
    return count;
  }

  // Picks Bob's mood from the number of unfinished quests.
  String getMood(int unfinished) {
    if (unfinished <= 2) {
      return 'calm';
    } else if (unfinished <= 4) {
      return 'worried';
    } else {
      return 'overwhelmed';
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

  String getBobMessage(String mood, int unfinished) {
    if (mood == 'worried') {
      return 'You still have $unfinished quests to finish...';
    } else if (mood == 'overwhelmed') {
      return "$unfinished quests?! Let's start with just one!";
    } else if (unfinished == 0) {
      return 'All quests complete. Great work!';
    } else {
      return 'You are on track, adventurer!';
    }
  }

  @override
  Widget build(BuildContext context) {
    int unfinished = countUnfinished();
    String mood = getMood(unfinished);

    int level = getLevel();
    int xpIntoLevel = getXpIntoLevel();
    String levelTitle = getLevelTitle(level);
    // A number from 0.0 (empty bar) to 1.0 (full bar).
    double progress = xpIntoLevel / xpPerLevel;

    return Scaffold(
      appBar: AppBar(title: const Text('bob_quest')),
      // SingleChildScrollView lets the screen scroll if it is too tall.
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Image.asset(getBobImage(mood), height: 260),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                getBobMessage(mood, unfinished),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Level $level - $levelTitle',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            // The progress bar shows how close we are to the next level.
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