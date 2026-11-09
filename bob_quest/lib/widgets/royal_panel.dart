import 'package:flutter/material.dart';
import '../theme/royal_style.dart';

// A framed plaque: parchment inside, a thin gold line, then a gold frame
// with a black outline (the same comic outline as Bob).
// Every card in the app uses it, so they all look like they belong together.
class RoyalPanel extends StatelessWidget {
  final Widget child;
  final Color color; // the fill color inside the frame
  final double? height; // "double?" means this one is optional (can be null)
  final EdgeInsets padding;

  const RoyalPanel({
    super.key,
    required this.child,
    this.color = parchmentLight,
    this.height,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    // The OUTER box is the gold frame.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: gold,
        border: Border.all(color: Colors.black, width: 3),
        borderRadius: BorderRadius.circular(16),
      ),
      // The INNER box holds the content.
      child: Container(
        width: double.infinity,
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: darkGold, width: 1.5),
          borderRadius: BorderRadius.circular(11),
        ),
        child: child,
      ),
    );
  }
}
