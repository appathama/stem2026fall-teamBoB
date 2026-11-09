import 'package:flutter/material.dart';
import '../models/building.dart';

// Shows one building's picture.
// Built: full color. Not built yet: a dark purple shadow of the building,
// like a blueprint of what is still to come.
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
    // The color starts with 66 (about 40% see-through), so it looks like a shadow.
    return ColorFiltered(
      colorFilter: const ColorFilter.mode(Color(0x663B2A6B), BlendMode.srcIn),
      child: picture,
    );
  }
}
