import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// The kingdom's look, kept in ONE file.
// The mood is a dark, ruined kingdom lit by old gold: near-black pages,
// aged gold lines and titles, and warm ivory writing.
// Change a shade here once and the whole app follows.

const Color ashBlack = Color(0xFF0E0D0B); // page background
const Color ashCard = Color(0xFF1A1712); // inside of the plaques
const Color ashBand = Color(0xFF26211A); // header strips
const Color agedGold = Color(0xFFC8A45C); // main gold: lines and icons
const Color brightGold = Color(0xFFEBD58F); // glowing gold: titles
const Color dimGold = Color(0xFF7D6436); // thin inner lines
const Color ivory = Color(0xFFE9E1CD); // normal writing
const Color mutedText = Color(0xFF9A927F); // quiet grey writing
const Color bloodRed = Color(0xFF6E1B1B); // buttons
const Color bossRed = Color(0xFFC0392B); // the boss's health bar and rage

// Titles: Cinzel is an old Roman-carving style font, with wide letter gaps.
// "{Color color = brightGold}" is an optional named parameter:
// royalTitle(20) is bright gold, royalTitle(20, color: ivory) is ivory.
TextStyle royalTitle(double size, {Color color = brightGold}) {
  return GoogleFonts.cinzel(
    fontSize: size,
    fontWeight: FontWeight.bold,
    letterSpacing: 1,
    color: color,
  );
}

// Lore: slanted old-book writing, used for stories and for Bob's words.
TextStyle loreText(double size, {Color color = ivory}) {
  return GoogleFonts.ebGaramond(
    fontSize: size,
    fontStyle: FontStyle.italic,
    height: 1.35,
    color: color,
  );
}
