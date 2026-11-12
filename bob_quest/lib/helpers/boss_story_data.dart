import '../models/cutscene_shot.dart';

// The two boss cutscenes live in this file.
// To add a shot, add one CutsceneShot(...) to a list.

// A name that starts with _ is private: only this file can use it.
const String _bobCalm = 'assets/images/bob_calm.png';
const String _bobWorried = 'assets/images/bob_worried.png';
const String _bobOverwhelmed = 'assets/images/bob_overwhelmed.png';
const String _castle = 'assets/images/building_castle.png';

// Plays the first time the player visits the boss, and from its button.
List<CutsceneShot> makeBossIntro(String heroName) {
  return [
    CutsceneShot(
      title: 'THE DREAD DEADLINE',
      text: 'Every week, it returns.',
      redGlow: true,
    ),
    CutsceneShot(
      text: 'The great bell hangs silent. Beyond the walls, something is stirring.',
      scene: _castle,
      sceneIsRuined: true,
    ),
    CutsceneShot(
      text: 'Do you feel it, $heroName? The ground trembles each time a deadline draws near.',
      bobImage: _bobWorried,
    ),
    // The boss appears far away, faint and small.
    CutsceneShot(
      text: 'It was never a beast. It is every promise left until tomorrow, grown tall.',
      bobImage: _bobWorried,
      showBoss: true,
      bossScale: 0.55,
      bossOpacity: 0.55,
      redGlow: true,
    ),
    // Now it is close, and the screen shakes.
    CutsceneShot(
      text: '"I AM THE DEADLINE," it roars. "AND I HAVE NEVER ONCE BEEN LATE."',
      sound: 'roar',
      showBoss: true,
      bossScale: 1.0,
      redGlow: true,
      shake: true,
    ),
    CutsceneShot(
      text: 'Bob trembles, yet he stands his ground. "Its strength is every quest due this week," he whispers.',
      bobImage: _bobOverwhelmed,
      showBoss: true,
      bossScale: 0.85,
      redGlow: true,
    ),
    CutsceneShot(
      text: '"Finish them one by one, and each blow will wound it. Finish them all... and it falls."',
      bobImage: _bobCalm,
      bobWearsGear: true,
      showBoss: true,
      bossScale: 0.7,
      bossOpacity: 0.8,
      redGlow: true,
    ),
    CutsceneShot(
      title: 'THE BATTLE BEGINS',
      sound: 'bell',
      text: 'Strike it down with deeds, not swords.',
    ),
  ];
}

// Plays the moment the last quest of the week is finished.
// timesSlain is how many times the player has now beaten the boss.
List<CutsceneShot> makeBossVictory(String heroName, int timesSlain) {
  String count = 'You have vanquished the Dread Deadline $timesSlain times.';
  if (timesSlain == 1) {
    count = 'You have vanquished the Dread Deadline once.';
  }

  return [
    CutsceneShot(
      text: '"No... every quest... finished?" The Dread Deadline shudders.',
      sound: 'roar',
      showBoss: true,
      bossScale: 1.0,
      redGlow: true,
      shake: true,
    ),
    CutsceneShot(
      text: 'Cracks of golden light split its cloak, and the thousand unfinished pages burn away.',
      showBoss: true,
      bossScale: 0.85,
      bossOpacity: 0.6,
      redGlow: true,
      shake: true,
    ),
    CutsceneShot(
      text: '"I am... never... late..." it whispers, and then there is only smoke.',
      showBoss: true,
      bossScale: 0.6,
      bossOpacity: 0.2,
    ),
    CutsceneShot(
      text: 'Bob peeks out from behind his hands. "Is it... gone?"',
      bobImage: _bobWorried,
    ),
    CutsceneShot(
      text: 'The great bell tolls across the kingdom. For one whole week, the realm is on time.',
      sound: 'bell',
      bobImage: _bobCalm,
      bobWearsGear: true,
      scene: _castle,
    ),
    CutsceneShot(
      text: '"Rise, $heroName," says Bob, "Slayer of the Dread Deadline. It will return next week. They always do."',
      bobImage: _bobCalm,
      bobWearsGear: true,
      scene: _castle,
    ),
    CutsceneShot(
      title: 'DREAD SLAYER',
      sound: 'victory',
      text: count,
    ),
  ];
}
