import 'package:flutter/material.dart';
import '../models/shop_item.dart';
import '../widgets/bob_view.dart';

class HeroScreen extends StatelessWidget {
  final List<ShopItem> shopItems;

  const HeroScreen({super.key, required this.shopItems});

  @override
  Widget build(BuildContext context) {
    List<String> ownedGear = [];
    List<ShopItem> ownedItems = [];
    for (ShopItem item in shopItems) {
      if (item.isOwned) {
        ownedGear.add(item.gearImage);
        ownedItems.add(item);
      }
    }

    List<Widget> equipmentRows = [];
    if (ownedItems.isEmpty) {
      equipmentRows.add(const Text('No equipment yet. Visit the Shop!'));
    } else {
      for (ShopItem item in ownedItems) {
        equipmentRows.add(
          ListTile(leading: Icon(item.icon), title: Text(item.name)),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Hero')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              BobView(
                bobImage: 'assets/images/bob_calm.png',
                gearImages: ownedGear,
                height: 380,
              ),
              const Text(
                'Hero Bob',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              Text('Equipment: ${ownedItems.length} / ${shopItems.length}'),
              const SizedBox(height: 12),
              Column(children: equipmentRows),
            ],
          ),
        ),
      ),
    );
  }
}