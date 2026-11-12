import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_config.dart';
import 'helpers/sound_manager.dart';
import 'screens/login_screen.dart';
import 'screens/setup_needed_screen.dart';
import 'theme/royal_style.dart';

// main() is where every Dart app starts.
// It is now "async" because starting Firebase takes a moment, and we must
// "await" (wait for) it BEFORE the first screen appears.
Future<void> main() async {
  // Needed when we do work before runApp(). It gets Flutter ready first.
  WidgetsFlutterBinding.ensureInitialized();

  // If you have not pasted your Firebase details yet, skip Firebase and show
  // a friendly message instead of crashing.
  bool isSetUp = !firebaseConfig.apiKey.startsWith('PASTE');
  if (isSetUp) {
    await Firebase.initializeApp(options: firebaseConfig);
  }

  // Load the saved music volume and theme before the first screen.
  await soundManager.loadSettings();

  runApp(MyApp(firebaseReady: isSetUp));
}

class MyApp extends StatelessWidget {
  final bool firebaseReady;

  const MyApp({super.key, this.firebaseReady = true});

  @override
  Widget build(BuildContext context) {
    // The first screen is the login, unless Firebase still needs setting up.
    Widget firstScreen = const LoginScreen();
    if (!firebaseReady) {
      firstScreen = const SetupNeededScreen();
    }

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
      // builder wraps EVERY screen of the app. The Listener notices any touch
      // anywhere, and the first touch starts the music. (Browsers only allow
      // sound after the player has touched the page.)
      builder: (context, child) {
        return Listener(
          onPointerUp: (event) {
            soundManager.onUserTouch();
          },
          child: child,
        );
      },
      home: firstScreen,
    );
  }
}
