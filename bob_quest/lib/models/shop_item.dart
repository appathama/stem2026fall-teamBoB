import 'package:flutter/material.dart';

class ShopItem {
  String name;
  int price;
  IconData icon;
  String gearImage; // the picture drawn on Bob when he owns this
  bool isOwned = false;

  ShopItem(this.name, this.price, this.icon, this.gearImage);
}