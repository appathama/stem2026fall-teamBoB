import 'package:flutter/material.dart';
import '../theme/royal_style.dart';

// The banner that sweeps across the screen when you reach a new level.
// It is a black band that fades at the top and bottom, with gold writing.
// If a new chapter of the story was unlocked, it offers to read it.
class LevelUpBanner extends StatelessWidget {
  final int level;
  final String rank;
  final String chapterTitle; // '' means no new chapter this time
  final VoidCallback onRead; // VoidCallback = a function with no values
  final VoidCallback onClose;

  const LevelUpBanner({
    super.key,
    required this.level,
    required this.rank,
    required this.chapterTitle,
    required this.onRead,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    List<Widget> parts = [
      Text(
        'LEVEL UP',
        style: royalTitle(34).copyWith(letterSpacing: 6),
      ),
      const SizedBox(height: 6),
      Text('Level $level  -  $rank', style: loreText(22)),
      const SizedBox(height: 16),
    ];

    if (chapterTitle != '') {
      // A new chapter of the Chronicle was unlocked.
      parts.add(Container(height: 1, color: dimGold));
      parts.add(const SizedBox(height: 14));
      parts.add(
        Text('LORE DISCOVERED', style: royalTitle(14, color: agedGold)),
      );
      parts.add(const SizedBox(height: 4));
      parts.add(
        Text(
          chapterTitle,
          textAlign: TextAlign.center,
          style: loreText(20),
        ),
      );
      parts.add(const SizedBox(height: 14));
      parts.add(
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(onPressed: onClose, child: const Text('Later')),
            const SizedBox(width: 12),
            ElevatedButton(onPressed: onRead, child: const Text('Read now')),
          ],
        ),
      );
    } else {
      parts.add(
        ElevatedButton(onPressed: onClose, child: const Text('Continue')),
      );
    }

    // Dialog with a see-through background lets us draw our own band.
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.zero,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
        decoration: const BoxDecoration(
          // Clear at the very top and bottom, black in the middle.
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x00000000),
              Color(0xEE000000),
              Color(0xEE000000),
              Color(0x00000000),
            ],
            stops: [0.0, 0.2, 0.8, 1.0],
          ),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: parts),
      ),
    );
  }
}
