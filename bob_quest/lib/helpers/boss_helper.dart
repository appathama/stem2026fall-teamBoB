import '../models/quest.dart';

// The Dread Deadline: a boss that returns every week.
// Its health is the number of quests due THIS WEEK (Monday to Sunday) that
// are not finished yet. Finish a quest and the boss loses 1 HP.
// Both the Home card, the boss screen and MainScreen need these rules,
// so they live here once.

// The boss only wakes when at least this many quests are due this week.
// Change it to 1 to test, then change it back to 3!
const int bossMinQuests = 3;

// A small class that bundles everything we know about the boss right now.
class BossStatus {
  int total; // quests due this week, finished or not
  int hp; // quests due this week that are NOT finished yet
  int overdue; // how many of those are already late

  BossStatus({required this.total, required this.hp, required this.overdue});

  // True when enough quests are due this week to wake the boss.
  bool isAwake() {
    return total >= bossMinQuests;
  }

  // True when the boss is awake and every quest of the week is finished.
  bool isDefeated() {
    return isAwake() && hp == 0;
  }

  // 1.0 = full health, 0.0 = no health left.
  // (int / int gives a number with decimals in Dart.)
  double hpFraction() {
    if (total == 0) return 1.0;
    return hp / total;
  }

  // How many more quests must be due this week to wake the boss.
  int questsToWake() {
    int missing = bossMinQuests - total;
    if (missing < 0) return 0;
    return missing;
  }
}

// The Monday of the current week, as a date at midnight.
// Using UTC dates avoids daylight-saving surprises (same trick as daysLeft).
DateTime getWeekStart() {
  DateTime now = DateTime.now();
  DateTime today = DateTime.utc(now.year, now.month, now.day);
  // weekday counts Monday as 1 and Sunday as 7.
  return today.subtract(Duration(days: today.weekday - 1));
}

// A short name for this week, like 2026-11-9 (its Monday).
// MainScreen saves it so the boss can only be beaten once per week.
String getWeekKey() {
  DateTime monday = getWeekStart();
  return '${monday.year}-${monday.month}-${monday.day}';
}

// Every quest whose due date falls in the current week.
List<Quest> getWeekQuests(List<Quest> quests) {
  DateTime weekStart = getWeekStart();
  DateTime nextMonday = weekStart.add(const Duration(days: 7));

  List<Quest> found = [];
  for (Quest quest in quests) {
    DateTime due =
        DateTime.utc(quest.dueDate.year, quest.dueDate.month, quest.dueDate.day);
    // On or after Monday, and before next Monday.
    bool dueThisWeek = !due.isBefore(weekStart) && due.isBefore(nextMonday);
    if (dueThisWeek) {
      found.add(quest);
    }
  }
  return found;
}

BossStatus getBossStatus(List<Quest> quests) {
  List<Quest> weekQuests = getWeekQuests(quests);

  int hp = 0;
  int overdue = 0;
  for (Quest quest in weekQuests) {
    if (!quest.isDone) {
      hp = hp + 1;
      if (quest.daysLeft() < 0) {
        overdue = overdue + 1;
      }
    }
  }

  return BossStatus(total: weekQuests.length, hp: hp, overdue: overdue);
}

// What Bob says about the boss.
String getBossLine(BossStatus boss) {
  if (!boss.isAwake()) {
    int more = boss.questsToWake();
    return 'The Dread Deadline sleeps. Add $more more quest(s) due this week and it will wake.';
  }
  if (boss.isDefeated()) {
    return 'It has fallen! The realm is on time this week.';
  }
  if (boss.overdue > 0) {
    return 'It is enraged! ${boss.overdue} overdue quest(s) feed its fury. Strike back!';
  }
  if (boss.hpFraction() <= 0.34) {
    return 'It staggers! One more push, my liege!';
  }
  if (boss.hpFraction() <= 0.67) {
    return 'It is wounded. Keep finishing quests to strike it!';
  }
  return 'It looms over the realm. Every quest you finish is a blow against it.';
}

// Bob's mood on the boss screen.
String getBossBobMood(BossStatus boss) {
  if (boss.isDefeated() || !boss.isAwake()) return 'calm';
  if (boss.overdue > 0) return 'overwhelmed';
  if (boss.hpFraction() > 0.34) return 'worried';
  return 'calm';
}
