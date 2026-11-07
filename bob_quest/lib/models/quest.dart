// A Quest is one task the player can complete.
class Quest {
  String title; // the name of the quest
  int xp; // experience points earned
  int gems; // gems earned
  bool isDone = false; // becomes true when completed

  // The constructor runs when we create a Quest.
  // "this.title" is a shortcut that saves the value we pass in.
  Quest(this.title, this.xp, this.gems);
}