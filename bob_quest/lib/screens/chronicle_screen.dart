import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../helpers/account_helper.dart';
import '../helpers/story_data.dart';
import '../models/story_chapter.dart';
import '../theme/royal_style.dart';
import '../widgets/royal_panel.dart';
import 'story_screen.dart';

// The Chronicle: the book of the kingdom's story.
// A chapter unlocks when the player reaches its level.
class ChronicleScreen extends StatefulWidget {
  final int level;

  const ChronicleScreen({super.key, required this.level});

  @override
  State<ChronicleScreen> createState() => _ChronicleScreenState();
}

class _ChronicleScreenState extends State<ChronicleScreen> {
  // The numbers of the chapters the player has already read, as text.
  List<String> readChapters = [];

  @override
  void initState() {
    super.initState();
    loadRead();
  }

  Future<void> loadRead() async {
    SharedPreferencesAsync prefs = SharedPreferencesAsync();
    List<String>? saved = await prefs.getStringList(getSaveKey('readChapters'));
    if (!mounted) return;
    setState(() {
      readChapters = [];
      if (saved != null) {
        readChapters.addAll(saved);
      }
    });
  }

  // The card for a chapter the player can read.
  Widget makeOpenCard(StoryChapter chapter, int index) {
    // Chapter 1 is read right after sign-up, so it is never "new".
    bool isNew = index > 0 && !readChapters.contains('$index');

    List<Widget> titleRow = [
      Text(
        'CHAPTER ${index + 1}',
        style: royalTitle(12, color: agedGold).copyWith(letterSpacing: 3),
      ),
    ];
    if (isNew) {
      titleRow.add(const SizedBox(width: 10));
      titleRow.add(
        Text('NEW', style: royalTitle(12, color: Colors.red.shade300)),
      );
    }

    return GestureDetector(
      onTap: () async {
        // "await" waits until the player comes back from the story.
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                StoryScreen(chapterIndex: index, isReplay: true),
          ),
        );
        loadRead(); // now this chapter counts as read
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: RoyalPanel(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: titleRow),
                    const SizedBox(height: 4),
                    Text(chapter.title, style: royalTitle(19)),
                    const SizedBox(height: 4),
                    Text(chapter.teaser, style: loreText(17, color: mutedText)),
                  ],
                ),
              ),
              const Icon(Icons.menu_book, color: agedGold),
            ],
          ),
        ),
      ),
    );
  }

  // The card for a chapter that is still locked. Its name stays secret.
  Widget makeLockedCard(StoryChapter chapter, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RoyalPanel(
        color: ashBlack,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CHAPTER ${index + 1}',
                    style: royalTitle(12, color: dimGold).copyWith(letterSpacing: 3),
                  ),
                  const SizedBox(height: 4),
                  Text('? ? ? ? ?', style: royalTitle(19, color: dimGold)),
                  const SizedBox(height: 4),
                  Text(
                    'Reach level ${chapter.levelNeeded} to uncover this lore.',
                    style: loreText(17, color: mutedText),
                  ),
                ],
              ),
            ),
            const Icon(Icons.lock, color: dimGold),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The names are not needed for the list, so we pass an empty name.
    List<StoryChapter> chapters = makeChapters('');

    int unlockedCount = 0;
    List<Widget> cards = [];
    for (int i = 0; i < chapters.length; i++) {
      if (widget.level >= chapters[i].levelNeeded) {
        unlockedCount = unlockedCount + 1;
        cards.add(makeOpenCard(chapters[i], i));
      } else {
        cards.add(makeLockedCard(chapters[i], i));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('The Chronicle')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Lore discovered: $unlockedCount / ${chapters.length}',
            textAlign: TextAlign.center,
            style: royalTitle(16),
          ),
          const SizedBox(height: 4),
          Text(
            'Gain levels to reveal the next chapter.',
            textAlign: TextAlign.center,
            style: loreText(17, color: mutedText),
          ),
          const SizedBox(height: 16),
          ...cards,
        ],
      ),
    );
  }
}
