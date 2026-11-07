import 'package:flutter/material.dart';

class KingdomScreen extends StatelessWidget {
  const KingdomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kingdom')),
      body: const Center(child: Text('Kingdom buildings go here')),
    );
  }
}