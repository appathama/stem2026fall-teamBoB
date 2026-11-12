import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../helpers/account_helper.dart';
import '../helpers/boss_helper.dart';
import '../helpers/boss_story_data.dart';
import '../helpers/sound_manager.dart';
import '../models/quest.dart';
import '../models/shop_item.dart';
import '../models/building.dart';
import '../helpers/mood_helper.dart';
import '../helpers/rank_helper.dart';
import '../helpers/story_data.dart';
import '../models/story_chapter.dart';
import '../widgets/level_up_banner.dart';
import 'home_screen.dart';
import 'quests_screen.dart';
import 'hero_screen.dart';
import 'shop_screen.dart';
import 'kingdom_screen.dart';
import 'story_screen.dart';
import 'cutscene_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  // How many quests per day can give rewards BEFORE any buildings help.
  // Change it to 30 to test, then change it back to 3!
  int baseRewardLimit = 3;

  List<Quest> quests = [];
  int totalXp = 0;
  int totalGems = 0;

  // These track how many rewards were earned today.
  int rewardedToday = 0;
  String rewardDay = '';

  // The weekly boss record: how many times it was beaten, and the week
  // (its Monday) in which the player last beat it.
  int bossesSlain = 0;
  String bossWeekWon = '';

  // The name the player typed when they signed up. It names the kingdom.
  // The hero name saved in the player's Firebase account.
  String heroName = getHeroName();

  List<ShopItem> shopItems = [
    ShopItem('Leather Boots', 5, Icons.hiking, 'assets/images/gear_boots.png'),
    ShopItem('Iron Shield', 10, Icons.shield, 'assets/images/gear_shield.png'),
    ShopItem('Magic Wand', 15, Icons.auto_fix_high, 'assets/images/gear_wand.png'),
    ShopItem('Golden Crown', 30, Icons.workspace_premium, 'assets/images/gear_crown.png'),
    ShopItem('Dragon Gem', 50, Icons.diamond, 'assets/images/gear_gem.png'),
  ];

  // Every building the player can build, what it costs, and what it gives.
  List<Building> buildings = [
    Building(
      name: 'Cottage',
      levelNeeded: 1,
      cost: 10,
      image: 'assets/images/building_cottage.png',
      perk: '+1 gem on every quest',
      gemBonus: 1,
    ),
    Building(
      name: 'Market',
      levelNeeded: 2,
      cost: 20,
      image: 'assets/images/building_market.png',
      perk: '20% off everything in the Armory',
      discount: 20,
    ),
    Building(
      name: 'Library',
      levelNeeded: 3,
      cost: 30,
      image: 'assets/images/building_library.png',
      perk: '+5 XP on every quest',
      xpBonus: 5,
    ),
    Building(
      name: 'Blacksmith',
      levelNeeded: 4,
      cost: 40,
      image: 'assets/images/building_blacksmith.png',
      perk: 'One more rewarded quest per day',
      limitBonus: 1,
    ),
    Building(
      name: 'Castle',
      levelNeeded: 5,
      cost: 60,
      image: 'assets/images/building_castle.png',
      perk: '+2 gems and +5 XP on every quest',
      gemBonus: 2,
      xpBonus: 5,
    ),
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> saveData() async {
    SharedPreferencesAsync prefs = SharedPreferencesAsync();

    // Each quest becomes one line: title|xp|gems|isDone|dueDate
    List<String> lines = [];
    for (Quest quest in quests) {
      String dueText = quest.dueDate.toIso8601String();
      lines.add(
          '${quest.title}|${quest.xp}|${quest.gems}|${quest.isDone}|$dueText');
    }

    List<String> ownedNames = [];
    for (ShopItem item in shopItems) {
      if (item.isOwned) {
        ownedNames.add(item.name);
      }
    }

    // Save the names of the buildings the player has built.
    List<String> builtNames = [];
    for (Building building in buildings) {
      if (building.isBuilt) {
        builtNames.add(building.name);
      }
    }

    await prefs.setStringList(getSaveKey('quests'), lines);
    await prefs.setInt(getSaveKey('totalXp'), totalXp);
    await prefs.setInt(getSaveKey('totalGems'), totalGems);
    await prefs.setStringList(getSaveKey('ownedItems'), ownedNames);
    await prefs.setStringList(getSaveKey('builtBuildings'), builtNames);
    await prefs.setInt(getSaveKey('rewardedToday'), rewardedToday);
    await prefs.setString(getSaveKey('rewardDay'), rewardDay);
    await prefs.setInt(getSaveKey('bossesSlain'), bossesSlain);
    await prefs.setString(getSaveKey('bossWeekWon'), bossWeekWon);
  }

  Future<void> loadData() async {
    SharedPreferencesAsync prefs = SharedPreferencesAsync();

    List<String>? lines = await prefs.getStringList(getSaveKey('quests'));
    int? savedXp = await prefs.getInt(getSaveKey('totalXp'));
    int? savedGems = await prefs.getInt(getSaveKey('totalGems'));
    List<String>? ownedNames = await prefs.getStringList(getSaveKey('ownedItems'));
    List<String>? builtNames = await prefs.getStringList(getSaveKey('builtBuildings'));
    int? savedRewarded = await prefs.getInt(getSaveKey('rewardedToday'));
    String? savedRewardDay = await prefs.getString(getSaveKey('rewardDay'));
    int? savedSlain = await prefs.getInt(getSaveKey('bossesSlain'));
    String? savedWeekWon = await prefs.getString(getSaveKey('bossWeekWon'));

    // The screen may have closed while we were waiting for the data.
    if (!mounted) return;

    // The boss record loads even if no quests were saved yet.
    setState(() {
      bossesSlain = savedSlain ?? 0;
      bossWeekWon = savedWeekWon ?? '';
    });

    // First time opening the app: nothing else saved yet.
    if (lines == null) {
      return;
    }

    List<Quest> loadedQuests = [];
    for (String line in lines) {
      List<String> parts = line.split('|');

      // Older saves have no due date, so we use today for those.
      DateTime due = DateTime.now();
      if (parts.length > 4) {
        due = DateTime.parse(parts[4]);
      }

      Quest quest =
          Quest(parts[0], int.parse(parts[1]), int.parse(parts[2]), due);
      quest.isDone = parts[3] == 'true';
      loadedQuests.add(quest);
    }

    setState(() {
      quests = loadedQuests;
      totalXp = savedXp ?? 0;
      totalGems = savedGems ?? 0;
      rewardedToday = savedRewarded ?? 0;
      rewardDay = savedRewardDay ?? '';

      if (ownedNames != null) {
        for (ShopItem item in shopItems) {
          item.isOwned = ownedNames.contains(item.name);
        }
      }

      if (builtNames != null) {
        for (Building building in buildings) {
          building.isBuilt = builtNames.contains(building.name);
        }
      }
    });
  }

  // ---------- Kingdom perks ----------
  // Each function adds up the bonus of every building that is built.

  int getXpBonus() {
    int total = 0;
    for (Building building in buildings) {
      if (building.isBuilt) {
        total = total + building.xpBonus;
      }
    }
    return total;
  }

  int getGemBonus() {
    int total = 0;
    for (Building building in buildings) {
      if (building.isBuilt) {
        total = total + building.gemBonus;
      }
    }
    return total;
  }

  // How many quests per day can give rewards, counting the Blacksmith.
  int getDailyLimit() {
    int total = baseRewardLimit;
    for (Building building in buildings) {
      if (building.isBuilt) {
        total = total + building.limitBonus;
      }
    }
    return total;
  }

  // The Armory discount in percent (the Market gives 20).
  int getShopDiscount() {
    int total = 0;
    for (Building building in buildings) {
      if (building.isBuilt) {
        total = total + building.discount;
      }
    }
    return total;
  }

  int getLevel() {
    return totalXp ~/ 50 + 1;
  }

  // How many rewarded quests the player can still finish today.
  int getRewardsLeft() {
    int used = rewardedToday;
    // A new day has not started counting yet, so nothing is used.
    if (rewardDay != getTodayText()) {
      used = 0;
    }
    return getDailyLimit() - used;
  }

  // Today's date as text, like 2026-11-7.
  String getTodayText() {
    DateTime now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  // Shows a small message at the bottom of the screen.
  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  // Every quest is worth the same, so players can't make up huge rewards.
  void addQuest(String title, DateTime dueDate) {
    String cleanTitle = title.replaceAll('|', ' ');
    setState(() {
      quests.add(Quest(cleanTitle, 20, 5, dueDate));
    });
    saveData();
  }

  Future<void> completeQuest(Quest quest) async {
    // A new day? Start counting rewards again from 0.
    String today = getTodayText();
    if (rewardDay != today) {
      rewardDay = today;
      rewardedToday = 0;
    }

    // The quest's own reward plus the bonuses from the kingdom.
    int xpGain = quest.xp + getXpBonus();
    int gemGain = quest.gems + getGemBonus();

    // Decide whether this quest earns rewards.
    bool earnsReward = false;
    String message = '';
    if (quest.daysLeft() < 0) {
      message = 'Late! Overdue quests give no rewards.';
    } else if (rewardedToday >= getDailyLimit()) {
      message = 'Daily reward limit reached. No rewards this time.';
    } else {
      earnsReward = true;
      message = 'Quest complete! +$xpGain XP, +$gemGain gems';
    }

    // Remember the level BEFORE the reward, so we can tell if it went up.
    int levelBefore = getLevel();

    setState(() {
      quest.isDone = true;
      if (earnsReward) {
        totalXp = totalXp + xpGain;
        totalGems = totalGems + gemGain;
        rewardedToday = rewardedToday + 1;
      }
    });

    showMessage(message);
    saveData();

    // A happy chime when it paid a reward, a dull thud when it was late.
    if (earnsReward) {
      soundManager.playEffect('quest_done');
    } else {
      soundManager.playEffect('quest_late');
    }

    // Did this quest finish off the Dread Deadline? If so, the victory
    // cutscene plays. "await" waits until the player has watched it.
    await checkBossVictory();
    if (!mounted) return;

    // A new level? Show the banner.
    int levelAfter = getLevel();
    if (levelAfter > levelBefore) {
      showLevelUp(levelBefore, levelAfter);
    }
  }

  // The boss is beaten when every quest due this week is finished.
  // bossWeekWon makes sure it only counts once per week.
  Future<void> checkBossVictory() async {
    BossStatus boss = getBossStatus(quests);
    if (!boss.isDefeated()) return;
    if (bossWeekWon == getWeekKey()) return;

    setState(() {
      bossWeekWon = getWeekKey();
      bossesSlain = bossesSlain + 1;
    });
    saveData();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CutsceneScreen(
          shots: makeBossVictory(heroName, bossesSlain),
        ),
      ),
    );
  }

  // The "LEVEL UP" banner. If a chapter of the Chronicle unlocks at the new
  // level, it also offers to read it right away.
  void showLevelUp(int oldLevel, int newLevel) {
    soundManager.playEffect('level_up');
    List<StoryChapter> chapters = makeChapters(heroName);

    // Find the chapter that unlocked, if there is one (-1 means none).
    int unlockedIndex = -1;
    for (int i = 0; i < chapters.length; i++) {
      bool isNowUnlocked = chapters[i].levelNeeded > oldLevel &&
          chapters[i].levelNeeded <= newLevel;
      if (isNowUnlocked) {
        unlockedIndex = i;
      }
    }

    String chapterTitle = '';
    if (unlockedIndex >= 0) {
      chapterTitle = 'Chapter ${unlockedIndex + 1}: ${chapters[unlockedIndex].title}';
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return LevelUpBanner(
          level: newLevel,
          rank: getRankName(newLevel),
          chapterTitle: chapterTitle,
          onClose: () {
            Navigator.pop(dialogContext);
          },
          onRead: () {
            Navigator.pop(dialogContext);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    StoryScreen(chapterIndex: unlockedIndex, isReplay: true),
              ),
            );
          },
        );
      },
    );
  }

  void deleteQuest(Quest quest) {
    setState(() {
      quests.remove(quest);
    });
    saveData();
  }

  void buyItem(ShopItem item) {
    // The Market makes everything cheaper.
    int price = item.priceWithDiscount(getShopDiscount());

    if (item.isOwned == false && totalGems >= price) {
      setState(() {
        totalGems = totalGems - price;
        item.isOwned = true;
      });
      saveData();
      soundManager.playEffect('coin');
    }
  }

  // Builds a building if the player has the level and the gems.
  void buildBuilding(Building building) {
    if (building.isBuilt) return;
    if (getLevel() < building.levelNeeded) return;
    if (totalGems < building.cost) return;

    setState(() {
      totalGems = totalGems - building.cost;
      building.isBuilt = true;
    });

    showMessage('${building.name} built! ${building.perk}');
    soundManager.playEffect('build');
    saveData();
  }

  @override
  Widget build(BuildContext context) {
    int level = getLevel();

    List<Widget> screens = [
      HomeScreen(
        quests: quests,
        totalXp: totalXp,
        totalGems: totalGems,
        shopItems: shopItems,
        buildings: buildings,
        kingdomName: 'Kingdom of $heroName',
        bossesSlain: bossesSlain,
      ),
      QuestsScreen(
        quests: quests,
        totalXp: totalXp,
        totalGems: totalGems,
        xpBonus: getXpBonus(),
        gemBonus: getGemBonus(),
        rewardsLeft: getRewardsLeft(),
        dailyLimit: getDailyLimit(),
        onAddQuest: addQuest,
        onCompleteQuest: completeQuest,
        onDeleteQuest: deleteQuest,
      ),
      HeroScreen(shopItems: shopItems),
      ShopScreen(
        shopItems: shopItems,
        totalGems: totalGems,
        discountPercent: getShopDiscount(),
        onBuyItem: buyItem,
      ),
      KingdomScreen(
        level: level,
        totalGems: totalGems,
        buildings: buildings,
        kingdomName: 'Kingdom of $heroName',
        mood: getMood(quests),
        onBuild: buildBuilding,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (int index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Quests'),
          BottomNavigationBarItem(icon: Icon(Icons.shield), label: 'Hero'),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Armory'),
          BottomNavigationBarItem(icon: Icon(Icons.castle), label: 'Kingdom'),
        ],
      ),
    );
  }
}
