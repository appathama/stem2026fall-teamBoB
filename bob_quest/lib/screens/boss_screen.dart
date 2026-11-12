import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quest.dart';
import '../helpers/account_helper.dart';
import '../helpers/boss_helper.dart';
import '../helpers/boss_story_data.dart';
import '../helpers/sound_manager.dart';
import '../theme/royal_style.dart';
import '../widgets/bob_view.dart';
import '../widgets/royal_panel.dart';
import 'cutscene_screen.dart';

// The boss screen: the Dread Deadline, its health, and this week's quests.
class BossScreen extends StatefulWidget {
  final List<Quest> quests;
  final int bossesSlain; // how many times the player has beaten the boss

  const BossScreen({
    super.key,
    required this.quests,
    required this.bossesSlain,
  });

  @override
  State<BossScreen> createState() => _BossScreenState();
}

class _BossScreenState extends State<BossScreen> {
  List<String> dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    soundManager.playBossMusic(); // the boss has its own dark music
    checkIntro();
  }

  @override
  void dispose() {
    soundManager.playThemeMusic(); // back to the music the player chose
    super.dispose();
  }

  // The first time the player visits the boss, the intro cutscene plays.
  Future<void> checkIntro() async {
    SharedPreferencesAsync prefs = SharedPreferencesAsync();
    bool? seen = await prefs.getBool(getSaveKey('bossIntroSeen'));
    if (!mounted) return;
    if (seen == true) return;

    // Remember it first, so it never plays twice by accident.
    await prefs.setBool(getSaveKey('bossIntroSeen'), true);
    if (!mounted) return;
    playIntro();
  }

  void playIntro() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CutsceneScreen(shots: makeBossIntro(getHeroName())),
      ),
    );
  }

  void playVictory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CutsceneScreen(
          shots: makeBossVictory(getHeroName(), widget.bossesSlain),
        ),
      ),
    );
  }

  // One row for each quest due this week: its state, its name, and its day.
  Widget makeQuestRow(Quest quest) {
    IconData icon = Icons.radio_button_unchecked;
    Color color = mutedText;
    String note = 'due ${dayNames[quest.dueDate.weekday - 1]}';
    TextStyle titleStyle = const TextStyle(color: ivory, fontSize: 16);

    if (quest.isDone) {
      icon = Icons.check_circle;
      color = agedGold;
      note = 'struck';
      titleStyle = const TextStyle(
        color: mutedText,
        fontSize: 16,
        decoration: TextDecoration.lineThrough,
      );
    } else if (quest.daysLeft() < 0) {
      icon = Icons.warning_amber;
      color = Colors.red.shade300;
      note = 'overdue';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(quest.title, style: titleStyle)),
          Text(note, style: TextStyle(color: color)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    BossStatus boss = getBossStatus(widget.quests);
    List<Quest> weekQuests = getWeekQuests(widget.quests);

    // The boss picture. Asleep = grey and faint. Awake = it fades as its
    // health drops, until only a ghost is left.
    Widget bossPicture = Image.asset(
      'assets/images/boss_dread_deadline.png',
      height: 300,
    );
    if (!boss.isAwake()) {
      bossPicture = ColorFiltered(
        colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.saturation),
        child: Opacity(opacity: 0.35, child: bossPicture),
      );
    } else {
      double strength = 0.35 + 0.65 * boss.hpFraction();
      if (boss.isDefeated()) {
        strength = 0.15;
      }
      bossPicture = Opacity(opacity: strength, child: bossPicture);
    }

    // The health bar, or a message when the boss is asleep or beaten.
    Widget healthPart;
    if (!boss.isAwake()) {
      healthPart = Text('Sleeping', style: royalTitle(16, color: mutedText));
    } else if (boss.isDefeated()) {
      healthPart = Text('VANQUISHED', style: royalTitle(18));
    } else {
      healthPart = Column(
        children: [
          Text('HP ${boss.hp} / ${boss.total}', style: royalTitle(16)),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: boss.hpFraction(),
            minHeight: 14,
            color: bossRed,
            borderRadius: BorderRadius.circular(7),
          ),
        ],
      );
    }

    // This week's quests, as a list of rows.
    List<Widget> questRows = [];
    for (Quest quest in weekQuests) {
      questRows.add(makeQuestRow(quest));
    }
    if (questRows.isEmpty) {
      questRows.add(
        Text('No quests are due this week yet.', style: loreText(18, color: mutedText)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('The Dread Deadline')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // The boss stands in a dim red light.
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 330,
                  height: 330,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [Color(0x66C0392B), Color(0x00C0392B)],
                    ),
                  ),
                ),
                bossPicture,
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'THE DREAD DEADLINE',
            textAlign: TextAlign.center,
            style: royalTitle(24).copyWith(letterSpacing: 3),
          ),
          Text(
            'The weekly boss. It returns every Monday.',
            textAlign: TextAlign.center,
            style: loreText(17, color: mutedText),
          ),
          const SizedBox(height: 16),
          healthPart,
          const SizedBox(height: 16),
          // Bob comments on the fight.
          RoyalPanel(
            child: Row(
              children: [
                BobView(
                  bobImage: 'assets/images/bob_${getBossBobMood(boss)}.png',
                  gearImages: const [],
                  height: 110,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(getBossLine(boss), style: loreText(20))),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Your strikes this week', style: royalTitle(16)),
          const SizedBox(height: 4),
          ...questRows,
          const SizedBox(height: 20),
          // The badge you earn for beating the boss.
          RoyalPanel(
            child: Row(
              children: [
                const Icon(Icons.military_tech, color: agedGold, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.bossesSlain == 0
                        ? 'Dread Slayer: not yet earned'
                        : 'Dread Slayer x${widget.bossesSlain}',
                    style: royalTitle(16),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Buttons to watch the cutscenes again.
          OutlinedButton.icon(
            onPressed: playIntro,
            icon: const Icon(Icons.movie),
            label: const Text('Watch: The Awakening'),
          ),
          // The victory scene is only a replay once you have earned it.
          if (widget.bossesSlain > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OutlinedButton.icon(
                onPressed: playVictory,
                icon: const Icon(Icons.movie),
                label: const Text('Watch: The Fall'),
              ),
            ),
        ],
      ),
    );
  }
}
