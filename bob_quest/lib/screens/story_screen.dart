import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/story_page.dart';
import '../widgets/bob_view.dart';
import 'main_screen.dart';

class StoryScreen extends StatefulWidget {
  // isReplay is true when the story is opened again from the Home tab
  final bool isReplay;

  const StoryScreen({super.key, this.isReplay = false});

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

  List<StoryPage> makePages() {
    const calm = 'assets/images/bob_calm.png';
    const worried = 'assets/images/bob_worried.png';
    const overwhelmed = 'assets/images/bob_overwhelmed.png';

    return [
      StoryPage('Long ago, in the quiet kingdom of bob_quest, there lived a small, jumpy fellow named Bob.', calm, false),
      StoryPage('Bob had one important job: making sure no deadline in the kingdom was ever forgotten.', calm, false),
      StoryPage('But the deadlines crept closer, one by one...', worried, false),
      StoryPage('...until the whole kingdom was buried under unfinished work!', overwhelmed, false),
      StoryPage('Bob cannot do it alone. He needs a hero. He needs you, $heroName.', worried, false),
      StoryPage('Finish your quests on time to earn XP and gems. Spend the gems on gear for Bob.', calm, false),
      StoryPage('But beware: a quest finished late earns nothing. Be on time, and Bob will rise.', calm, true),
      StoryPage('Together you will save the kingdom. Are you ready, $heroName?', calm, true),
    ];
  }

  void nextPage() {
    int lastIndex = makePages().length - 1;
    if (pageIndex < lastIndex) {
      setState(() {
        pageIndex = pageIndex + 1;
      });
    }
  }

  void finishStory() {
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
    List<StoryPage> pages = makePages();
    StoryPage page = pages[pageIndex];
    bool isLastPage = pageIndex == pages.length - 1;

    List<String> gear = [];
    if (page.wearsGear) {
      gear = allGear;
    }

    Widget bottomPart;
    if (isLastPage) {
      bottomPart = ElevatedButton(
        onPressed: finishStory,
        child: Text(widget.isReplay ? 'Back to Bob' : 'Begin your quest'),
      );
    } else {
      bottomPart = const Text(
        'Tap to continue',
        style: TextStyle(color: Colors.white54),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1B1030),
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: nextPage,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: finishStory,
                    child: const Text(
                      'Skip',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    // Fades when the picture changes
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 700),
                      child: BobView(
                        key: ValueKey('${page.bobImage}-${page.wearsGear}'),
                        bobImage: page.bobImage,
                        gearImages: gear,
                        height: 380,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  height: 170,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.black, width: 3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  // Typewriter: counts from 0 up to the number of letters.
                  // The key makes it start over on every new page.
                  child: TweenAnimationBuilder<int>(
                    key: ValueKey(pageIndex),
                    tween: IntTween(begin: 0, end: page.text.length),
                    duration: Duration(milliseconds: page.text.length * 35),
                    builder: (context, lettersShown, child) {
                      return Text(
                        page.text.substring(0, lettersShown),
                        style: const TextStyle(fontSize: 20),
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
    );
  }
}