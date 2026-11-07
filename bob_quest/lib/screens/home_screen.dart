import 'package:flutter/material.dart';

// StatefulWidget because Bob's mood changes while the app runs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Bob's current mood: 'calm', 'worried' or 'overwhelmed'.
  String mood = 'calm';

  // Gives back the picture file that matches the mood.
  String getBobImage() {
    if (mood == 'worried') {
      return 'assets/images/bob_worried.png';
    } else if (mood == 'overwhelmed') {
      return 'assets/images/bob_overwhelmed.png';
    } else {
      return 'assets/images/bob_calm.png';
    }
  }

  // Gives back what Bob says for the mood.
  String getBobMessage() {
    if (mood == 'worried') {
      return 'You still have quests to finish...';
    } else if (mood == 'overwhelmed') {
      return 'Your deadline has passed!';
    } else {
      return 'Welcome, adventurer! Your quests are on track.';
    }
  }

  // Saves the new mood, then redraws the screen.
  void changeMood(String newMood) {
    setState(() {
      mood = newMood;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('bob_quest')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Image.asset loads a picture from our assets folder.
            Image.asset(getBobImage(), height: 320),
            const SizedBox(height: 16),
            Text(getBobMessage(), style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 24),
            // Test buttons. () { ... } is a small function that runs when tapped.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    changeMood('calm');
                  },
                  child: const Text('Calm'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    changeMood('worried');
                  },
                  child: const Text('Worried'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    changeMood('overwhelmed');
                  },
                  child: const Text('Overwhelmed'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}