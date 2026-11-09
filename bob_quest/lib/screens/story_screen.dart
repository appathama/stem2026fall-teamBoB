import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/story_page.dart';
import '../theme/royal_style.dart';
import '../widgets/bob_view.dart';
import '../widgets/royal_panel.dart';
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

  // The whole story, page by page.
  // Some texts use double quotes "..." because they contain an apostrophe '.
  List<StoryPage> makePages() {
    const calm = 'assets/images/bob_calm.png';
    const worried = 'assets/images/bob_worried.png';
    const overwhelmed = 'assets/images/bob_overwhelmed.png';

    const castle = 'assets/images/building_castle.png';
    const market = 'assets/images/building_market.png';
    const library = 'assets/images/building_library.png';
    const cottage = 'assets/images/building_cottage.png';
    const blacksmith = 'assets/images/building_blacksmith.png';

    const chapter1 = 'Chapter I: The Golden Age';
    const chapter2 = 'Chapter II: The Dread Deadline';
    const chapter3 = 'Chapter III: The Last Keeper';
    const chapter4 = 'Chapter IV: Your Royal Duties';
    const chapter5 = 'Chapter V: The Oath';

    return [
      // ----- Chapter I -----
      StoryPage(
        chapter: chapter1,
        text: 'Hear ye, hear ye! Long ago, a great kingdom stood on a green hill, its banners snapping in the wind.',
        bobImage: calm,
        scene: castle,
      ),
      StoryPage(
        chapter: chapter1,
        text: 'Its markets were loud, its libraries were full, and its forge rang from sunrise to sunset.',
        bobImage: calm,
        scene: market,
      ),
      StoryPage(
        chapter: chapter1,
        text: 'In the castle lived a small, jumpy fellow named Bob, the Royal Keeper of Deadlines.',
        bobImage: calm,
      ),
      StoryPage(
        chapter: chapter1,
        text: 'Every dawn, Bob rang the great bell, and every quest in the realm was finished on time. The kingdom never worried.',
        bobImage: calm,
        scene: cottage,
      ),

      // ----- Chapter II -----
      StoryPage(
        chapter: chapter2,
        text: 'But one grey morning, a shadow rolled down from the mountains. The Dread Deadline had awakened.',
        bobImage: worried,
        scene: castle,
      ),
      StoryPage(
        chapter: chapter2,
        text: 'It crept closer, day by day, and nobody noticed until the great bell rang... too late.',
        bobImage: worried,
      ),
      StoryPage(
        chapter: chapter2,
        text: "Quests piled up. Banners drooped. One by one, the kingdom's proud buildings crumbled into shadow.",
        bobImage: overwhelmed,
        scene: blacksmith,
        sceneIsRuined: true,
      ),
      StoryPage(
        chapter: chapter2,
        text: 'The market shut its doors. The library went dark. Even the mighty castle vanished into the mist.',
        bobImage: overwhelmed,
        scene: library,
        sceneIsRuined: true,
      ),

      // ----- Chapter III -----
      StoryPage(
        chapter: chapter3,
        text: 'Bob searched every road and every tower for someone brave enough to break the curse.',
        bobImage: worried,
      ),
      StoryPage(
        chapter: chapter3,
        text: '"Come, $heroName," he whispered. "This kingdom bears your name. Only you can save it."',
        bobImage: calm,
        scene: castle,
        sceneIsRuined: true,
      ),

      // ----- Chapter IV -----
      StoryPage(
        chapter: chapter4,
        text: 'Every assignment is a quest on the Quest Board. Give it a due date, and Bob will warn you as the deadline draws near.',
        bobImage: calm,
      ),
      StoryPage(
        chapter: chapter4,
        text: 'Finish a quest on time, and the crown pays you in XP and gems. Finish it late, and the treasury stays shut.',
        bobImage: calm,
      ),
      StoryPage(
        chapter: chapter4,
        text: 'Spend gems at the Armory to dress Bob in boots, shield, wand and crown. A well-armed Keeper is a happy Keeper!',
        bobImage: calm,
        wearsGear: true,
      ),
      StoryPage(
        chapter: chapter4,
        text: 'Or spend them to rebuild: a cottage, a market, a library, a blacksmith and a castle. Each gives the kingdom a new power.',
        bobImage: calm,
        scene: market,
      ),
      StoryPage(
        chapter: chapter4,
        text: 'But beware! The kingdom feels every deadline. When quests run overdue, the Dread Deadline lays siege to the walls!',
        bobImage: overwhelmed,
        scene: castle,
        sceneIsRuined: true,
      ),
      StoryPage(
        chapter: chapter4,
        text: 'Finish your quests and rise in rank: Peasant, Squire, Knight... and one day, King of the realm.',
        bobImage: calm,
        wearsGear: true,
      ),

      // ----- Chapter V -----
      StoryPage(
        chapter: chapter5,
        text: 'The bell is ready and the gates are open. Will you take up the quest, $heroName?',
        bobImage: calm,
        wearsGear: true,
        scene: castle,
      ),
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
    picture.add(
      BobView(bobImage: page.bobImage, gearImages: gear, height: 320),
    );

    Widget bottomPart;
    if (isLastPage) {
      bottomPart = ElevatedButton(
        onPressed: finishStory,
        child: Text(widget.isReplay ? 'Back to the Royal Hall' : 'Begin your quest'),
      );
    } else {
      bottomPart = Text(
        'Tap to continue   ${pageIndex + 1} / ${pages.length}',
        style: const TextStyle(color: Colors.white54),
      );
    }

    return Scaffold(
      backgroundColor: royalPurple,
      body: Container(
        // A gradient from royal purple down to near-black, like a night sky.
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3A2370), Color(0xFF140A28)],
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
                  // Chapter title on the left, Skip on the right.
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          page.chapter,
                          style: royalTitle(16, color: gold),
                        ),
                      ),
                      TextButton(
                        onPressed: finishStory,
                        child: const Text(
                          'Skip',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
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
                    height: 170,
                    // Typewriter: counts from 0 up to the number of letters.
                    // The key makes it start over on every new page.
                    child: TweenAnimationBuilder<int>(
                      key: ValueKey(pageIndex),
                      tween: IntTween(begin: 0, end: page.text.length),
                      duration: Duration(milliseconds: page.text.length * 30),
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
      ),
    );
  }
}
