import 'package:flutter/material.dart';
import '../models/building.dart';

class KingdomScreen extends StatelessWidget {
  // The player's current level.
  final int level;

  const KingdomScreen({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    // Every building and the level needed to unlock it.
    List<Building> buildings = [
      Building('Cottage', 1, Icons.cottage),
      Building('Market', 2, Icons.storefront),
      Building('Library', 3, Icons.local_library),
      Building('Blacksmith', 4, Icons.hardware),
      Building('Castle', 5, Icons.castle),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Kingdom')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.deepPurple.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Your level: $level',
                    style: const TextStyle(fontSize: 20)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: buildings.length,
              itemBuilder: (context, index) {
                Building building = buildings[index];

                // true if the player has reached the level this building needs.
                bool isUnlocked = level >= building.levelNeeded;

                if (isUnlocked) {
                  return ListTile(
                    leading: Icon(building.icon,
                        size: 36, color: Colors.deepPurple),
                    title: Text(building.name),
                    subtitle: const Text('Unlocked!'),
                  );
                } else {
                  return ListTile(
                    leading:
                        const Icon(Icons.lock, size: 36, color: Colors.grey),
                    title: Text(building.name,
                        style: const TextStyle(color: Colors.grey)),
                    subtitle: Text('Unlocks at level ${building.levelNeeded}'),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}