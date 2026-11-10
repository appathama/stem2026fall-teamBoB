import '../models/story_chapter.dart';
import '../models/story_page.dart';

// The whole story lives in this one file: eight chapters of the Chronicle.
// To add a page, add one makePage(...) line. To add a chapter, add one
// StoryChapter(...) to the list at the bottom.

// A name that starts with _ is private: only this file can use it.
const String _bobCalm = 'assets/images/bob_calm.png';
const String _bobWorried = 'assets/images/bob_worried.png';
const String _bobOverwhelmed = 'assets/images/bob_overwhelmed.png';

const String _castle = 'assets/images/building_castle.png';
const String _market = 'assets/images/building_market.png';
const String _library = 'assets/images/building_library.png';
const String _cottage = 'assets/images/building_cottage.png';
const String _blacksmith = 'assets/images/building_blacksmith.png';

// A small helper so each page is one short line.
// {bool gear = false, ...} are optional named parameters with defaults.
StoryPage makePage(
  String text,
  String bob, {
  bool gear = false,
  String scene = '',
  bool ruined = false,
}) {
  return StoryPage(
    text: text,
    bobImage: bob,
    wearsGear: gear,
    scene: scene,
    sceneIsRuined: ruined,
  );
}

// Builds all the chapters. We pass in the hero's name so the story can
// speak to the player directly. Some texts use "double quotes" because they
// contain an apostrophe, and $heroName puts the name into the text.
List<StoryChapter> makeChapters(String heroName) {
  return [
    // ---------- Chapter 1: unlocked from the start ----------
    StoryChapter(
      title: 'The Fallen Kingdom',
      teaser: 'Hear how the kingdom fell, and why Bob has waited for you.',
      levelNeeded: 1,
      pages: [
        makePage('Hear this. Long ago, a great kingdom stood upon a golden hill, its banners snapping in the wind.', _bobCalm, scene: _castle),
        makePage('Its markets were loud, its libraries were full, and its forge rang from dawn until dusk.', _bobCalm, scene: _market),
        makePage('In the castle lived a small, anxious fellow named Bob, the Royal Keeper of Deadlines.', _bobCalm),
        makePage('Each dawn, Bob rang the great bell, and every quest in the realm was done on time. The kingdom never worried.', _bobCalm, scene: _cottage),
        makePage('But one grey morning, a shadow rolled down from the mountains. The Dread Deadline had awakened.', _bobWorried, scene: _castle),
        makePage('It crept closer, day by day, and none noticed until the great bell rang... too late.', _bobWorried),
        makePage("Quests piled up. Banners drooped. One by one, the kingdom's buildings crumbled into shadow.", _bobOverwhelmed, scene: _blacksmith, ruined: true),
        makePage('The market shut its doors. The library went dark. Even the castle vanished into the mist.', _bobOverwhelmed, scene: _library, ruined: true),
        makePage('Bob searched every road and every tower for one brave enough to break the curse.', _bobWorried),
        makePage('"Come, $heroName," he whispered. "This kingdom bears your name. Only you can save it."', _bobCalm, scene: _castle, ruined: true),
        makePage('Every assignment is a quest on the Quest Board. Give it a due date, and Bob will warn you as the deadline draws near.', _bobCalm),
        makePage('Finish a quest on time, and the crown pays you in XP and gems. Finish it late, and the treasury stays shut.', _bobCalm),
        makePage('Spend gems at the Armory to dress Bob in boots, shield, wand and crown. A well-armed Keeper is a happy Keeper.', _bobCalm, gear: true),
        makePage('Or spend them to rebuild: a cottage, a market, a library, a blacksmith and a castle. Each gives the kingdom a new power.', _bobCalm, scene: _market),
        makePage('But beware. The kingdom feels every deadline. When quests run overdue, the Dread Deadline lays siege to the walls.', _bobOverwhelmed, scene: _castle, ruined: true),
        makePage('Rise in level, and new lore will be revealed in the Chronicle. Rise in rank: Peasant, Squire, Knight... King.', _bobCalm, gear: true),
        makePage('The bell is ready and the gates are open. Will you take up the quest, $heroName?', _bobCalm, gear: true, scene: _castle),
      ],
    ),

    // ---------- Chapter 2: level 2 ----------
    StoryChapter(
      title: 'The First Hearth',
      teaser: 'A single fire. A single promise.',
      levelNeeded: 2,
      pages: [
        makePage('A single cottage stands again. Smoke rises from its chimney for the first time in a long age.', _bobCalm, scene: _cottage),
        makePage('Bob warms his small hands at the hearth. "It remembers us," he murmurs. "Even stone remembers."', _bobCalm, scene: _cottage),
        makePage('Some say the Dread Deadline was never a beast, but a promise broken a thousand times, until it grew teeth.', _bobWorried),
        makePage('Light the next fire, $heroName. The dark is patient, but it is not clever.', _bobCalm, scene: _cottage),
      ],
    ),

    // ---------- Chapter 3: level 3 (Squire) ----------
    StoryChapter(
      title: 'Merchants of Tomorrow',
      teaser: 'Something is for sale in the market, and it is not goods.',
      levelNeeded: 3,
      pages: [
        makePage('The market stirs. A hooded merchant unrolls his wares, and every coin he takes is stamped with one word: TOMORROW.', _bobWorried, scene: _market),
        makePage('"Five more minutes," he whispers, "is a fine thing to buy. It costs only your whole evening."', _bobWorried, scene: _market),
        makePage('Bob will not meet his gaze. "Do not trade with him, $heroName. No one ever gets the minutes back."', _bobWorried),
        makePage('You turn from the stall. Behind you, the merchant\'s smile thins, and somewhere far off, a bell begins to hum.', _bobCalm, scene: _market),
      ],
    ),

    // ---------- Chapter 4: level 4 ----------
    StoryChapter(
      title: 'The Silent Library',
      teaser: 'Ledgers that no one has opened in an age.',
      levelNeeded: 4,
      pages: [
        makePage('The doors of the library groan open. Dust lies thick upon a thousand ledgers, each bound in grey.', _bobCalm, scene: _library),
        makePage('One ledger glows faintly. Its cover reads: The Book of Due Dates, kept by the First Keeper.', _bobCalm, scene: _library),
        makePage('"My master," Bob says quietly. "He kept every promise... until the day he did not."', _bobWorried),
        makePage('The final page is blank, waiting. Whatever is written there, $heroName, will be written by you.', _bobCalm, scene: _library),
      ],
    ),

    // ---------- Chapter 5: level 5 (Knight) ----------
    StoryChapter(
      title: 'The Forge of Resolve',
      teaser: 'Iron is cold until it is struck.',
      levelNeeded: 5,
      pages: [
        makePage('In the ruined smithy, the anvil still rings. The old smith says only: Resolve is cold iron until it is struck.', _bobCalm, scene: _blacksmith),
        makePage('Each quest you finish is a hammer blow. Each blow draws the kingdom back from the dark.', _bobCalm, gear: true, scene: _blacksmith),
        makePage('A Knight is not made by armor, but by the work done when no one is watching.', _bobCalm, gear: true),
        makePage('Rise, Knight $heroName. The forge is lit, and the road to the castle lies open.', _bobCalm, gear: true, scene: _blacksmith),
      ],
    ),

    // ---------- Chapter 6: level 7 ----------
    StoryChapter(
      title: 'The Lord of Tomorrow',
      teaser: 'A figure waits at the castle gates.',
      levelNeeded: 7,
      pages: [
        makePage('A tall figure waits at the castle gates, cloaked in a thousand unfinished tasks.', _bobWorried, scene: _castle, ruined: true),
        makePage('"I am Tomorrow," it says, "and I have never once been late."', _bobOverwhelmed, scene: _castle, ruined: true),
        makePage('Bob trembles, yet he does not run. "He grows stronger with every hour you leave a task undone."', _bobWorried),
        makePage('So leave nothing undone. Finish each quest as it comes, and the Lord of Tomorrow will fade.', _bobCalm, gear: true),
        makePage('The figure lingers a moment, then lets the dusk take it. It will return. They always do.', _bobCalm, gear: true, scene: _castle, ruined: true),
      ],
    ),

    // ---------- Chapter 7: level 9 ----------
    StoryChapter(
      title: 'The Long Siege',
      teaser: 'Drums in the mountains, slow as a failing heart.',
      levelNeeded: 9,
      pages: [
        makePage('The Dread Deadline lays siege to the castle. Drums sound from the mountains, slow as a failing heart.', _bobOverwhelmed, scene: _castle, ruined: true),
        makePage('Every overdue quest is a crack in the wall. Every finished quest, a stone set back in place.', _bobWorried, scene: _castle),
        makePage('Night after night you hold the gate. Bob counts the hours on trembling fingers, and the walls hold.', _bobWorried, gear: true),
        makePage('At dawn, the drums fall silent. The mountains are empty. For now.', _bobCalm, gear: true, scene: _castle),
      ],
    ),

    // ---------- Chapter 8: level 10 (King) ----------
    StoryChapter(
      title: 'The Last Bell',
      teaser: 'The final bell has not yet been rung.',
      levelNeeded: 10,
      pages: [
        makePage('At last, the castle stands whole. Its banners burn gold against the evening sky.', _bobCalm, gear: true, scene: _castle),
        makePage('The great bell hangs silent in its tower, waiting for the one hand that has earned the right to ring it.', _bobCalm, gear: true),
        makePage('"Ring it," Bob whispers. "Not for the kingdom. For every promise you kept."', _bobCalm, gear: true),
        makePage('The bell tolls. Far away, the Dread Deadline unravels like smoke, and the realm is, at last, on time.', _bobCalm, gear: true, scene: _castle),
        makePage('Hail, $heroName, King of the realm. The Keeper\'s long watch is ended... and yours has only just begun.', _bobCalm, gear: true, scene: _castle),
      ],
    ),
  ];
}
