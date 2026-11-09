import 'package:flutter/material.dart';
import '../models/shop_item.dart';
import '../theme/royal_style.dart';

class ShopScreen extends StatelessWidget {
  // The data and function that MainScreen gives to this screen.
  final List<ShopItem> shopItems;
  final int totalGems;
  final int discountPercent; // 0 normally, 20 once the Market is built
  final void Function(ShopItem item) onBuyItem;

  const ShopScreen({
    super.key,
    required this.shopItems,
    required this.totalGems,
    required this.discountPercent,
    required this.onBuyItem,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('The Armory')),
      body: Column(
        children: [
          // Top bar showing how many gems the player has.
          Container(
            padding: const EdgeInsets.all(16),
            color: parchmentDark,
            child: Column(
              children: [
                Text('Your gems: $totalGems',
                    style: const TextStyle(fontSize: 20)),
                // Only shown when the Market is built.
                if (discountPercent > 0)
                  Text('Market discount: $discountPercent% off!',
                      style: const TextStyle(color: Colors.green)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: shopItems.length,
              itemBuilder: (context, index) {
                ShopItem item = shopItems[index];

                // The price the player really pays.
                int price = item.priceWithDiscount(discountPercent);

                // The text under the item's name.
                String priceText = '$price gems';
                if (discountPercent > 0) {
                  priceText = '$price gems (was ${item.price})';
                }

                // Decide what to show on the right side of the row.
                Widget rightSide;
                if (item.isOwned) {
                  // Already bought: show a green check.
                  rightSide = const Icon(Icons.check_circle, color: Colors.green);
                } else if (totalGems >= price) {
                  // Enough gems: show a working Buy button.
                  rightSide = ElevatedButton(
                    onPressed: () {
                      onBuyItem(item);
                    },
                    child: const Text('Buy'),
                  );
                } else {
                  // Not enough gems: onPressed: null makes the button gray.
                  rightSide = const ElevatedButton(
                    onPressed: null,
                    child: Text('Buy'),
                  );
                }

                return ListTile(
                  leading: Icon(item.icon, size: 32),
                  title: Text(item.name),
                  subtitle: Text(priceText),
                  trailing: rightSide,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
