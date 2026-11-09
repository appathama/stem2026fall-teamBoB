import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// The kingdom's look, kept in ONE file.
// Every screen imports this file, so if you want a different shade of gold,
// you change it here once and the whole app changes.

// "const" at the top of a file makes a value that never changes.
const Color royalPurple = Color(0xFF2B1655); // app bars, titles
const Color gold = Color(0xFFF2C14E); // trim and highlights
const Color darkGold = Color(0xFFB8860B); // thin gold lines
const Color crimson = Color(0xFF8E1B2E); // buttons, like a royal seal
const Color parchment = Color(0xFFF1DFB0); // page background
const Color parchmentLight = Color(0xFFFFF4D6); // cards
const Color parchmentDark = Color(0xFFE2C98E); // header bands

// A function that gives back a title style in the medieval-looking
// Cinzel font. "{Color color = royalPurple}" is an optional named parameter:
// royalTitle(20) is purple, royalTitle(20, color: gold) is gold.
TextStyle royalTitle(double size, {Color color = royalPurple}) {
  return GoogleFonts.cinzel(
    fontSize: size,
    fontWeight: FontWeight.bold,
    color: color,
  );
}
