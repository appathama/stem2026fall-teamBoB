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
        // brightness: dark makes writing light and backgrounds dark.
        colorScheme: ColorScheme.fromSeed(
          seedColor: agedGold,
          brightness: Brightness.dark,
          primary: agedGold,
          onPrimary: ashBlack,
          surface: ashCard,
          onSurface: ivory,
        ),
        scaffoldBackgroundColor: ashBlack,

        // The top bar: black, a gold title, and a thin gold line underneath.
        appBarTheme: AppBarThemeData(
          backgroundColor: ashBlack,
          foregroundColor: agedGold,
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: GoogleFonts.cinzel(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: brightGold,
          ),
          shape: const Border(bottom: BorderSide(color: dimGold, width: 2)),
        ),

        // The bottom tabs: black, with the chosen tab in bright gold.
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: ashBlack,
          selectedItemColor: brightGold,
          unselectedItemColor: mutedText,
          selectedLabelStyle: GoogleFonts.cinzel(
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: GoogleFonts.cinzel(fontSize: 11),
        ),

        // Buttons: dark red with a gold edge and almost square corners.
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: bloodRed,
            foregroundColor: brightGold,
            side: const BorderSide(color: agedGold, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            textStyle: GoogleFonts.cinzel(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: agedGold),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: agedGold,
            side: const BorderSide(color: dimGold, width: 1.5),
          ),
        ),

        // The XP bar is gold on a dark track.
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: agedGold,
          linearTrackColor: ashBand,
        ),

        // The little messages at the bottom of the screen.
        snackBarTheme: SnackBarThemeData(
          backgroundColor: ashCard,
          contentTextStyle: const TextStyle(color: ivory, fontSize: 15),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: const BorderSide(color: agedGold, width: 1),
          ),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}
