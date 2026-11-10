import 'package:flutter/material.dart';
import '../models/building.dart';

// Shows one building's picture.
// Built: full color. Not built yet: a pale golden ghost of the building,
// like a memory of what the kingdom used to be.
class BuildingPicture extends StatelessWidget {
  final Building building;

  const BuildingPicture({super.key, required this.building});

  @override
  Widget build(BuildContext context) {
    Widget picture = Image.asset(building.image, fit: BoxFit.contain);

    if (building.isBuilt) {
      return picture;
    }

    // ColorFiltered repaints the picture. BlendMode.srcIn means
    // "use this one color everywhere the picture has something drawn".
    // The color starts with 55 (about 33% see-through), so it looks like a ghost.
    return ColorFiltered(
      colorFilter: const ColorFilter.mode(Color(0x55D8C79A), BlendMode.srcIn),
      child: picture,
    );
  }
}
