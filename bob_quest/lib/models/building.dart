import 'package:flutter/material.dart';

// A Building is something the player unlocks in the Kingdom.
class Building {
  String name; // what the building is called
  int levelNeeded; // the level the player must reach
  IconData icon; // the picture shown for it

  Building(this.name, this.levelNeeded, this.icon);
}