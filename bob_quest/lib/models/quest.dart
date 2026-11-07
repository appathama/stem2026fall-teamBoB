// A Quest is one assignment or task the player must finish.
class Quest {
  String title;
  int xp;
  int gems;
  DateTime dueDate; // the day the quest is due
  bool isDone = false;

  Quest(this.title, this.xp, this.gems, this.dueDate);

  // A method is a function that belongs to a class.
  // Returns how many days are left: 0 = due today, -2 = two days overdue.
  int daysLeft() {
    DateTime now = DateTime.now();
    // Using UTC dates avoids daylight-saving surprises.
    DateTime today = DateTime.utc(now.year, now.month, now.day);
    DateTime due = DateTime.utc(dueDate.year, dueDate.month, dueDate.day);
    return due.difference(today).inDays;
  }
}