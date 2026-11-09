import 'package:flutter/material.dart';
import '../models/building.dart';

// A row showing all the kingdom's buildings.
// Built ones are in full color. Buildings not built yet are faded.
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
      // Opacity: 1.0 = normal, 0.0 = invisible.
      double fade = 0.2;
      if (building.isBuilt) {
        fade = 1.0;
      }

      // Expanded gives every building the same share of the width.
      slots.add(
        Expanded(
          child: SizedBox(
            height: height,
            child: Opacity(
              opacity: fade,
              child: Image.asset(building.image, fit: BoxFit.contain),
            ),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFBFE3FA), // sky blue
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
