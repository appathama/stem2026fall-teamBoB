import 'package:flutter/material.dart';

// Draws Bob, then lays each piece of gear on top of him.
class BobView extends StatelessWidget {
  final String bobImage;
  final List<String> gearImages;
  final double height;

  const BobView({
    super.key,
    required this.bobImage,
    required this.gearImages,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    // First layer is Bob himself
    List<Widget> layers = [Image.asset(bobImage, height: height)];

    // Every gear picture goes on top of him
    for (String gear in gearImages) {
      layers.add(Image.asset(gear, height: height));
    }

    return Stack(children: layers);
  }
}