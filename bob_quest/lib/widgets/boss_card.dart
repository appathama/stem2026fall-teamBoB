import 'package:flutter/material.dart';
import '../models/quest.dart';
import '../helpers/boss_helper.dart';
import '../screens/boss_screen.dart';
import '../theme/royal_style.dart';
import 'royal_panel.dart';

// The small boss card on the Home screen. Tap it to open the boss screen.
class BossCard extends StatelessWidget {
  final List<Quest> quests;
  final int bossesSlain;

  const BossCard({super.key, required this.quests, required this.bossesSlain});

  @override
  Widget build(BuildContext context) {
    BossStatus boss = getBossStatus(quests);

    // A small picture of the boss. Grey while it sleeps.
    Widget picture = Image.asset(
      'assets/images/boss_dread_deadline.png',
      height: 84,
    );
    if (!boss.isAwake()) {
      picture = ColorFiltered(
        colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.saturation),
        child: Opacity(opacity: 0.45, child: picture),
      );
    }

    // The lines of information next to the picture.
    List<Widget> info = [
      Text(
        'WEEKLY BOSS',
        style: royalTitle(11, color: agedGold).copyWith(letterSpacing: 3),
      ),
      Text('The Dread Deadline', style: royalTitle(18)),
      const SizedBox(height: 6),
    ];

    if (!boss.isAwake()) {
      info.add(
        Text(
          'Sleeping. Add ${boss.questsToWake()} more quest(s) due this week to wake it.',
          style: loreText(16, color: mutedText),
        ),
      );
    } else if (boss.isDefeated()) {
      info.add(Text('Vanquished this week!', style: loreText(18)));
    } else {
      String status = 'HP ${boss.hp} / ${boss.total}';
      if (boss.overdue > 0) {
        status = '$status  -  enraged!';
      }
      info.add(Text(status, style: loreText(17)));
      info.add(const SizedBox(height: 4));
      info.add(
        LinearProgressIndicator(
          value: boss.hpFraction(),
          minHeight: 10,
          color: bossRed,
          borderRadius: BorderRadius.circular(5),
        ),
      );
    }

    if (bossesSlain > 0) {
      info.add(const SizedBox(height: 4));
      info.add(
        Text(
          'Dread Slayer x$bossesSlain',
          style: const TextStyle(color: agedGold, fontSize: 13),
        ),
      );
    }

    // GestureDetector makes the whole card tappable.
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                BossScreen(quests: quests, bossesSlain: bossesSlain),
          ),
        );
      },
      child: RoyalPanel(
        child: Row(
          children: [
            picture,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: info,
              ),
            ),
            const Icon(Icons.chevron_right, color: agedGold),
          ],
        ),
      ),
    );
  }
}
