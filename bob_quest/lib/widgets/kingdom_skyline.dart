import 'package:flutter/material.dart';
import '../models/building.dart';
import 'building_picture.dart';

// A row showing all the kingdom's buildings under a blue sky.
// Built ones are in full color. The rest are dark shadows.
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
        // A gradient fades from one color to another: deep sky to pale sky.
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7EC3EE), Color(0xFFE4F3FB)],
        ),
        border: Border.all(color: Colors.black, width: 3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: slots,
      ),
    );
  }
}
