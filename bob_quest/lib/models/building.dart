// A Building is something the player can build in the Kingdom.
//
// NEW IDEA - named parameters: the constructor below uses { } so that
// when we create a Building we write the NAME of each value
// (name: 'Cottage'). That is easier to read than a long row of values,
// and we can skip the bonuses a building does not have.
class Building {
  String name; // what the building is called
  int levelNeeded; // the level the player must reach before building it
  int cost; // how many gems it costs to build
  String image; // the picture of the building
  String perk; // plain-English description of what it does

  // The bonuses it gives once it is built. 0 means "no bonus of this kind".
  int gemBonus; // extra gems on every quest
  int xpBonus; // extra XP on every quest
  int limitBonus; // extra quests per day that can give rewards
  int discount; // percent off the Armory prices

  bool isBuilt = false;

  Building({
    required this.name,
    required this.levelNeeded,
    required this.cost,
    required this.image,
    required this.perk,
    this.gemBonus = 0,
    this.xpBonus = 0,
    this.limitBonus = 0,
    this.discount = 0,
  });
}
