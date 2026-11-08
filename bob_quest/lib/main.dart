import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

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
      // The theme sets colors for the whole app from one purple.
            theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6A4BBC)),
        scaffoldBackgroundColor: const Color(0xFFFFF8E7),
        appBarTheme: const AppBarThemeData(
        backgroundColor: Color(0xFF3B2A6B),
        foregroundColor: Colors.white,
        centerTitle: true,
        ), // parchment paper
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6A4BBC),
            foregroundColor: Colors.white,
          ),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}