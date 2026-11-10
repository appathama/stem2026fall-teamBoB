import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../helpers/story_data.dart';
import '../models/story_chapter.dart';
import '../models/story_page.dart';
import '../theme/royal_style.dart';
import '../widgets/bob_view.dart';
import '../widgets/grace_glow.dart';
import '../widgets/royal_panel.dart';
import 'main_screen.dart';

class StoryScreen extends StatefulWidget {
  // Which chapter of the Chronicle to play (0 = the first one)
  final int chapterIndex;
  // isReplay is true when a chapter is opened from the Chronicle
  final bool isReplay;

  const StoryScreen({
    super.key,
    this.chapterIndex = 0,
    this.isReplay = false,
  });

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  int pageIndex = 0;
  String heroName = 'Adventurer';

  List<String> allGear = [
    'assets/images/gear_boots.png',
    'assets/images/gear_shield.png',
    'assets/images/gear_wand.png',
    'assets/images/gear_crown.png',
    'assets/images/gear_gem.png',
  ];

  @override
  void initState() {
    super.initState();
    loadName();
  }

  Future<void> loadName() async {
    SharedPreferencesAsync prefs = SharedPreferencesAsync();
    String? savedName = await prefs.getString('accountName');
    if (!mounted) return;
    if (savedName != null) {
      setState(() {
        heroName = savedName;
      });
    }
  }

  // The chapter being played, with the hero's name inside its text.
  StoryChapter getChapter() {
    return makeChapters(heroName)[widget.chapterIndex];
  }

  // Remembers that this chapter was read, so the Chronicle can drop "NEW".
  Future<void> markRead() async {
    SharedPreferencesAsync prefs = SharedPreferencesAsync();
    List<String>? saved = await prefs.getStringList('readChapters');

    List<String> read = [];
    if (saved != null) {
      read.addAll(saved);
    }

    String thisChapter = '${widget.chapterIndex}';
    if (!read.contains(thisChapter)) {
      read.add(thisChapter);
      await prefs.setStringList('readChapters', read);
    }
  }

  void nextPage() {
    int lastIndex = getChapter().pages.length - 1;
    if (pageIndex < lastIndex) {
      setState(() {
        pageIndex = pageIndex + 1;
      });
    }
  }

  void finishStory() {
    markRead(); // we don't need to wait for the saving to finish
    if (widget.isReplay) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    StoryChapter chapter = getChapter();
    StoryPage page = chapter.pages[pageIndex];
    bool isLastPage = pageIndex == chapter.pages.length - 1;

    List<String> gear = [];
    if (page.wearsGear) {
      gear = allGear;
    }

    // The picture area: an optional building on the left, Bob on the right.
    List<Widget> picture = [];
    if (page.scene != '') {
      Widget sceneImage = Image.asset(page.scene, height: 200);
      if (page.sceneIsRuined) {
        // Grey and faded, like a building lost to the Dread Deadline.
        sceneImage = ColorFiltered(
          colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.saturation),
          child: Opacity(opacity: 0.6, child: sceneImage),
        );
      }
      picture.add(sceneImage);
    }
    // Bob stands in a soft golden light.
    picture.add(
      GraceGlow(
        size: 340,
        child: BobView(bobImage: page.bobImage, gearImages: gear, height: 320),
      ),
    );

    Widget bottomPart;
    if (isLastPage) {
      String buttonText = 'Close the Chronicle';
      if (!widget.isReplay) {
        buttonText = 'Begin your quest';
      }
      bottomPart = ElevatedButton(
        onPressed: finishStory,
        child: Text(buttonText),
      );
    } else {
      bottomPart = Text(
        'Tap to continue   ${pageIndex + 1} / ${chapter.pages.length}',
        style: const TextStyle(color: mutedText),
      );
    }

    return Scaffold(
      backgroundColor: ashBlack,
      body: Container(
        // A radial gradient glows from the middle: warm brown into black.
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.2),
            radius: 1.1,
            colors: [Color(0xFF2A2218), Color(0xFF070605)],
          ),
        ),
        child: SafeArea(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: nextPage,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Chapter number and name on the left, Skip on the right.
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CHAPTER ${widget.chapterIndex + 1}',
                              style: royalTitle(11, color: agedGold)
                                  .copyWith(letterSpacing: 3),
                            ),
                            Text(chapter.title, style: royalTitle(18)),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: finishStory,
                        child: const Text(
                          'Skip',
                          style: TextStyle(color: mutedText, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  // A thin gold line, like the frames in the menus.
                  Container(height: 1, color: dimGold),
                  Expanded(
                    child: Center(
                      // Fades when the page changes.
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 700),
                        // FittedBox shrinks its child so it always fits the space,
                        // even on a short window.
                        child: FittedBox(
                          key: ValueKey(pageIndex),
                          fit: BoxFit.contain,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: picture,
                          ),
                        ),
                      ),
                    ),
                  ),
                  RoyalPanel(
                    height: 190,
                    // Typewriter: counts from 0 up to the number of letters.
                    // The key makes it start over on every new page.
                    child: TweenAnimationBuilder<int>(
                      key: ValueKey(pageIndex),
                      tween: IntTween(begin: 0, end: page.text.length),
                      duration: Duration(milliseconds: page.text.length * 30),
                      builder: (context, lettersShown, child) {
                        // Never show more letters than the text has.
                        int shown = lettersShown;
                        if (shown > page.text.length) {
                          shown = page.text.length;
                        }
                        return Text(
                          page.text.substring(0, shown),
                          style: loreText(22),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  bottomPart,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
