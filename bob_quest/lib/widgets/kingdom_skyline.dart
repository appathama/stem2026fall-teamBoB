import 'package:flutter/material.dart';
import '../models/building.dart';
import '../theme/royal_style.dart';
import 'building_picture.dart';

// A row showing all the kingdom's buildings under a dusk sky.
// Built ones are in full color. The rest are pale golden shadows.
class KingdomSkyline extends StatelessWidget {
  final List<Building> buildings;
  final double height;

  const KingdomSkyline({
    super.key,
    required this.buildings,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    List<Widget> slots = [];

    for (Building building in buildings) {
      // Expanded gives every building the same share of the width.
      slots.add(
        Expanded(
          child: SizedBox(
            height: height,
            child: BuildingPicture(building: building),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        // A gradient fades from one color to another: night blue to bronze dusk.
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF10131F), Color(0xFF5A4727)],
        ),
        border: Border.all(color: agedGold, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: slots,
      ),
    );
  }
}
