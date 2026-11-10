import 'package:flutter/material.dart';
import '../theme/royal_style.dart';

// A framed plaque: a dark panel with a thin gold line, a small gap, and a
// second dimmer gold line inside. The corners are almost square, like the
// frames in old fantasy games. Every card in the app uses it.
class RoyalPanel extends StatelessWidget {
  final Widget child;
  final Color color; // the fill color inside the frame
  final double? height; // "double?" means this one is optional (can be null)
  final EdgeInsets padding;

  const RoyalPanel({
    super.key,
    required this.child,
    this.color = ashCard,
    this.height,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    // The OUTER box has the bright gold line.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border.all(color: agedGold, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      // The INNER box holds the content and has the dimmer line.
      child: Container(
        width: double.infinity,
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: dimGold, width: 1),
          borderRadius: BorderRadius.circular(2),
        ),
        child: child,
      ),
    );
  }
}
