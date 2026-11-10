import 'package:flutter/material.dart';

// A soft golden light behind whatever you put inside it, like a
// resting place glowing in the dark. Used behind Bob.
class GraceGlow extends StatelessWidget {
  final Widget child;
  final double size;

  const GraceGlow({super.key, required this.child, required this.size});

  @override
  Widget build(BuildContext context) {
    // A Stack puts widgets on top of each other. The first one is at the back.
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            // A radial gradient fades from the middle outwards.
            // The colors begin with 55 and 00: about 33% see-through, then invisible.
            gradient: RadialGradient(
              colors: [Color(0x55EBD58F), Color(0x00EBD58F)],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
