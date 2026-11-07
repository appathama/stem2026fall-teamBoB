import 'package:flutter/material.dart';

// A ShopItem is one thing the player can buy.
class ShopItem {
  String name; // what the item is called
  int price; // how many gems it costs
  IconData icon; // the picture shown next to it
  bool isOwned = false; // becomes true after buying

  ShopItem(this.name, this.price, this.icon);
}