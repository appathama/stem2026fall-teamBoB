import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/login_screen.dart';
import 'theme/royal_style.dart';

// main() is where every Dart app starts.
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'bob_quest',
      debugShowCheckedModeBanner: false,
      // The theme sets the look of the whole app in one place.
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: royalPurple,
          secondary: gold,
        ),
        scaffoldBackgroundColor: parchment,

        // The top bar: royal purple, gold title, and a gold line underneath.
        appBarTheme: AppBarThemeData(
          backgroundColor: royalPurple,
          foregroundColor: gold,
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: GoogleFonts.cinzel(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: gold,
          ),
          shape: const Border(bottom: BorderSide(color: gold, width: 3)),
        ),

        // The bottom tabs: dark purple with the chosen tab in gold.
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: royalPurple,
          selectedItemColor: gold,
          unselectedItemColor: const Color(0xFFB9A8E0),
          selectedLabelStyle: GoogleFonts.cinzel(
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: GoogleFonts.cinzel(fontSize: 11),
        ),

        // Buttons look like royal seals: crimson with pale gold writing.
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: crimson,
            foregroundColor: const Color(0xFFFFE9A8),
            side: const BorderSide(color: Colors.black, width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: GoogleFonts.cinzel(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: royalPurple),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: royalPurple,
            side: const BorderSide(color: darkGold, width: 2),
          ),
        ),

        // The XP bar is gold on a darker parchment track.
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: darkGold,
          linearTrackColor: parchmentDark,
        ),

        // The little messages at the bottom of the screen.
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: royalPurple,
          contentTextStyle: TextStyle(color: Colors.white, fontSize: 15),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}
