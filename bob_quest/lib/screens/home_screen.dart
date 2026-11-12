import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/quest.dart';
import '../models/shop_item.dart';
import '../models/building.dart';
import '../helpers/mood_helper.dart';
import '../helpers/rank_helper.dart';
import '../theme/royal_style.dart';
import '../widgets/boss_card.dart';
import '../widgets/bob_view.dart';
import '../widgets/grace_glow.dart';
import '../widgets/kingdom_skyline.dart';
import '../widgets/quote_card.dart';
import '../widgets/royal_panel.dart';
import '../widgets/sound_dialog.dart';
import 'login_screen.dart';
import 'chronicle_screen.dart';

class HomeScreen extends StatelessWidget {
  final List<Quest> quests;
  final int totalXp;
  final int totalGems;
  final List<ShopItem> shopItems;
  final List<Building> buildings;
  final String kingdomName;
  final int bossesSlain; // how many times the weekly boss was beaten

  const HomeScreen({
    super.key,
    required this.quests,
    required this.totalXp,
    required this.totalGems,
    required this.shopItems,
    required this.buildings,
    required this.kingdomName,
    required this.bossesSlain,
  });

  final int xpPerLevel = 50;

  int getLevel() {
    return totalXp ~/ xpPerLevel + 1;
  }

  int getXpIntoLevel() {
    return totalXp % xpPerLevel;
  }

  // The unfinished quest with the nearest due date (null if there is none)
  Quest? findMostUrgent() {
    Quest? urgent;
    for (Quest quest in quests) {
      if (!quest.isDone) {
        if (urgent == null || quest.daysLeft() < urgent.daysLeft()) {
          urgent = quest;
        }
      }
    }
    return urgent;
  }

  // Extra line under Bob's message when several quests are waiting
  String getExtraLine() {
    int unfinished = 0;
    int overdue = 0;
    for (Quest quest in quests) {
      if (!quest.isDone) {
        unfinished = unfinished + 1;
        if (quest.daysLeft() < 0) {
          overdue = overdue + 1;
        }
      }
    }

    if (unfinished <= 1) return '';

    String line = '\n\nYou have $unfinished unfinished quests';
    if (overdue > 0) {
      line = '$line ($overdue overdue)';
    }
    return '$line.';
  }

  String getBobImage(String mood) {
    return 'assets/images/bob_$mood.png';
  }

  String getBobMessage(Quest? urgent) {
    if (quests.isEmpty) {
      return 'Welcome, my liege! Add your first quest to the Quest Board.';
    }
    if (urgent == null) {
      return 'All caught up! The kingdom rejoices.';
    }
    int days = urgent.daysLeft();
    if (days < 0) {
      return 'Your deadline has passed! "${urgent.title}" was due ${-days} day(s) ago.';
    }
    if (days == 0) {
      return 'You still have not completed "${urgent.title}"! It is due today.';
    }
    if (days == 1) {
      return '"${urgent.title}" is due tomorrow.';
    }
    return '"${urgent.title}" is due in $days days.';
  }

  Future<void> logout(BuildContext context) async {
    // Tells Firebase this person is no longer logged in.
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    Quest? urgent = findMostUrgent();
    String mood = getMood(quests);

    // Collect the pictures of the gear Bob owns
    List<String> ownedGear = [];
    for (ShopItem item in shopItems) {
      if (item.isOwned) {
        ownedGear.add(item.gearImage);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Royal Hall'),
        actions: [
          // The sound window: volume bars and music themes.
          IconButton(
            icon: const Icon(Icons.music_note),
            tooltip: 'Sound',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const SoundDialog(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.menu_book),
            tooltip: 'The Chronicle',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChronicleScreen(level: getLevel()),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: () {
              logout(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // The kingdom banner: its name, its buildings, and its mood.
              Text(kingdomName, style: royalTitle(26)),
              const SizedBox(height: 8),
              KingdomSkyline(buildings: buildings, height: 70),
              const SizedBox(height: 6),
              Text(
                'Kingdom status: ${getKingdomStatus(mood)}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: agedGold),
              ),
              const SizedBox(height: 12),
              RoyalPanel(
                child: Text(
                  getBobMessage(urgent) + getExtraLine(),
                  style: loreText(21),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),
              // The weekly boss: its health is the quests due this week.
              BossCard(quests: quests, bossesSlain: bossesSlain),
              const SizedBox(height: 8),
              GraceGlow(
                size: 360,
                child: BobView(
                  bobImage: getBobImage(mood),
                  gearImages: ownedGear,
                  height: 340,
                ),
              ),
              Text(
                'Level ${getLevel()} - ${getRankName(getLevel())}',
                style: royalTitle(22),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: getXpIntoLevel() / xpPerLevel,
                minHeight: 12,
                borderRadius: BorderRadius.circular(6),
              ),
              const SizedBox(height: 8),
              Text(
                'XP: $totalXp   |   Gems: $totalGems',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const QuoteCard(),
            ],
          ),
        ),
      ),
    );
  }
}
