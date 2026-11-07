import 'package:flutter/material.dart';
import '../models/quest.dart';

// HomeScreen no longer remembers anything itself.
// It just shows the data that MainScreen gives it.
class HomeScreen extends StatelessWidget {
  final List<Quest> quests;
  final int totalXp;
  final int totalGems;

  // "required" means we MUST give these values when we create a HomeScreen.
  const HomeScreen({
    super.key,
    required this.quests,
    required this.totalXp,
    required this.totalGems,
  });

  // Counts how many quests are not finished yet.
  int countUnfinished() {
    int count = 0;
    // A for-in loop visits every quest in the list, one at a time.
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

  // Gives back the picture file that matches the mood.
  String getBobImage(String mood) {
    if (mood == 'worried') {
      return 'assets/images/bob_worried.png';
    } else if (mood == 'overwhelmed') {
      return 'assets/images/bob_overwhelmed.png';
    } else {
      return 'assets/images/bob_calm.png';
    }
  }

  // Gives back what Bob says.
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

    return Scaffold(
      appBar: AppBar(title: const Text('bob_quest')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(getBobImage(mood), height: 320),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                getBobMessage(mood, unfinished),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'XP: $totalXp     Gems: $totalGems',
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}