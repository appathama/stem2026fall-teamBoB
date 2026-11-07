import 'package:flutter/material.dart';
import '../models/shop_item.dart';

class HeroScreen extends StatelessWidget {
  // The shop items. We check which ones the player owns.
  final List<ShopItem> shopItems;

  const HeroScreen({super.key, required this.shopItems});

  @override
  Widget build(BuildContext context) {
    // Build one row for every item the player owns.
    List<Widget> equipmentRows = [];
    int ownedCount = 0;

    for (ShopItem item in shopItems) {
      if (item.isOwned) {
        ownedCount = ownedCount + 1;
        equipmentRows.add(
          ListTile(
            leading: Icon(item.icon, size: 32),
            title: Text(item.name),
          ),
        );
      }
    }

    // If the player owns nothing yet, show a hint instead.
    if (ownedCount == 0) {
      equipmentRows.add(
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('No equipment yet. Visit the Shop!'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Hero')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Image.asset('assets/images/bob_calm.png', height: 220),
            const SizedBox(height: 8),
            const Text(
              'Hero Bob',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Equipment: $ownedCount of ${shopItems.length} items',
              style: const TextStyle(fontSize: 16),
            ),
            const Divider(),
            // This Column holds the rows we built above.
            Column(children: equipmentRows),
          ],
        ),
      ),
    );
  }
}