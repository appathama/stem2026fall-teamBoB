import 'package:flutter/material.dart';
import '../models/building.dart';
import '../widgets/kingdom_skyline.dart';
import '../helpers/mood_helper.dart';

class KingdomScreen extends StatelessWidget {
  // The data and function that MainScreen gives to this screen.
  final int level;
  final int totalGems;
  final List<Building> buildings;
  final String kingdomName;
  final String mood; // 'calm', 'worried' or 'overwhelmed'
  final void Function(Building building) onBuild;

  const KingdomScreen({
    super.key,
    required this.level,
    required this.totalGems,
    required this.buildings,
    required this.kingdomName,
    required this.mood,
    required this.onBuild,
  });

  // Builds ONE card for ONE building. A method is a function inside a class.
  Widget makeBuildingCard(Building building) {
    // What to show on the right side, and the small line under the perk.
    Widget rightSide;
    Widget statusLine;
    double imageFade = 0.35;

    if (building.isBuilt) {
      imageFade = 1.0;
      rightSide = const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 30),
          Text('Built'),
        ],
      );
      statusLine = const Text(
        'Active now!',
        style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
      );
    } else if (level < building.levelNeeded) {
      // Not high enough level yet.
      rightSide = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock, color: Colors.grey, size: 30),
          Text('Level ${building.levelNeeded}'),
        ],
      );
      statusLine = Text(
        'Reach level ${building.levelNeeded} to build',
        style: const TextStyle(color: Colors.grey),
      );
    } else if (totalGems >= building.cost) {
      // Level is high enough AND the player has enough gems.
      rightSide = ElevatedButton(
        onPressed: () {
          onBuild(building);
        },
        child: Text('Build\n${building.cost} gems', textAlign: TextAlign.center),
      );
      statusLine = const Text('Ready to build!');
    } else {
      // Level is fine, but not enough gems: a gray button.
      rightSide = ElevatedButton(
        onPressed: null,
        child: Text('Build\n${building.cost} gems', textAlign: TextAlign.center),
      );
      statusLine = Text(
        'Need ${building.cost - totalGems} more gems',
        style: const TextStyle(color: Colors.grey),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: Opacity(
              opacity: imageFade,
              child: Image.asset(building.image, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  building.name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(building.perk),
                const SizedBox(height: 4),
                statusLine,
              ],
            ),
          ),
          const SizedBox(width: 8),
          rightSide,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Count how many buildings are built.
    int builtCount = 0;
    for (Building building in buildings) {
      if (building.isBuilt) {
        builtCount = builtCount + 1;
      }
    }

    // The kingdom's mood follows Bob's mood, so it follows your deadlines.
    Color statusColor = Colors.green.shade700;
    if (mood == 'worried') {
      statusColor = Colors.orange.shade800;
    } else if (mood == 'overwhelmed') {
      statusColor = Colors.red;
    }

    // One card for each building.
    List<Widget> cards = [];
    for (Building building in buildings) {
      cards.add(makeBuildingCard(building));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Your Kingdom')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            kingdomName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          KingdomSkyline(buildings: buildings, height: 90),
          const SizedBox(height: 8),
          Text(
            'Level $level   |   Gems: $totalGems   |   Built: $builtCount/${buildings.length}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: statusColor, width: 3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  'Kingdom status: ${getKingdomStatus(mood)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'The kingdom feels your deadlines. Finish your quests to keep the realm calm!',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Build to grow stronger',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...cards,
        ],
      ),
    );
  }
}
