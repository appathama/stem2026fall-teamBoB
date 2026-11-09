import '../models/quest.dart';

// These are "top-level functions": functions that live in a file on their
// own, outside any class. Any screen can import this file and use them.
// Both the Home screen and the Kingdom screen need Bob's mood, so we keep
// the rules in ONE place instead of copying them.

// Every unfinished quest adds stress points. Closer deadlines add more.
int getStress(List<Quest> quests) {
  int stress = 0;
  for (Quest quest in quests) {
    if (!quest.isDone) {
      int days = quest.daysLeft();
      if (days < 0) {
        stress = stress + 6; // overdue
      } else if (days == 0) {
        stress = stress + 2; // due today
      } else if (days <= 7) {
        stress = stress + 1; // due this week
      }
    }
  }
  return stress;
}

// Turns the stress points into a mood word.
String getMood(List<Quest> quests) {
  int stress = getStress(quests);
  if (stress >= 6) return 'overwhelmed';
  if (stress >= 2) return 'worried';
  return 'calm';
}

// The kingdom feels the same way Bob does.
String getKingdomStatus(String mood) {
  if (mood == 'overwhelmed') return 'Under siege!';
  if (mood == 'worried') return 'Uneasy';
  return 'Peaceful';
}
