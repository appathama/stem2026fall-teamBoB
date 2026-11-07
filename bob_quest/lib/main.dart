import 'package:flutter/material.dart';
import 'screens/main_screen.dart';

import 'package:flutter/material.dart';
import 'screens/main_screen.dart';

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6A4BBC),
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}