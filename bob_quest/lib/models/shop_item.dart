import 'package:flutter/material.dart';

class ShopItem {
  String name;
  int price;
  IconData icon;
  String gearImage; // the picture drawn on Bob when he owns this
  bool isOwned = false;

  ShopItem(this.name, this.price, this.icon, this.gearImage);

  // The price after a discount. 20 means "20% cheaper".
  // Example: price 10 with 20 -> 10 * 80 ~/ 100 = 8
  int priceWithDiscount(int discountPercent) {
    return price * (100 - discountPercent) ~/ 100;
  }
}
