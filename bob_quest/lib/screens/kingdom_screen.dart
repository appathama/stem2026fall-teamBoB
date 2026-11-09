import 'package:flutter/material.dart';
import '../models/building.dart';
import '../helpers/mood_helper.dart';
import '../theme/royal_style.dart';
import '../widgets/building_picture.dart';
import '../widgets/kingdom_skyline.dart';
import '../widgets/royal_panel.dart';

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

    if (building.isBuilt) {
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

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RoyalPanel(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: BuildingPicture(building: building),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(building.name, style: royalTitle(17)),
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
    // statusColor is for the writing, statusFill is for the plaque behind it.
    Color statusColor = Colors.green.shade800;
    Color statusFill = const Color(0xFFE6F2CF);
    if (mood == 'worried') {
      statusColor = Colors.orange.shade900;
      statusFill = const Color(0xFFFFE9B0);
    } else if (mood == 'overwhelmed') {
      statusColor = Colors.red.shade900;
      statusFill = const Color(0xFFF5C9C3);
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
            style: royalTitle(26),
          ),
          const SizedBox(height: 8),
          KingdomSkyline(buildings: buildings, height: 90),
          const SizedBox(height: 8),
          Text(
            'Level $level   |   Gems: $totalGems   |   Built: $builtCount/${buildings.length}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          RoyalPanel(
            color: statusFill,
            child: Column(
              children: [
                Text(
                  'Kingdom status: ${getKingdomStatus(mood)}',
                  style: royalTitle(18, color: statusColor),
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
          Text('Build to grow stronger', style: royalTitle(18)),
          const SizedBox(height: 8),
          ...cards,
        ],
      ),
    );
  }
}
