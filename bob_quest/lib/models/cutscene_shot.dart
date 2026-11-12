// One "shot" of a cutscene: a single moment, like one frame of a film.
// A shot is either a normal picture with words underneath, or a big
// title card on a black screen (when title is not empty).
//
// The { } make these NAMED parameters. Values with "= something" are
// optional: if you leave them out, Dart uses the default.
class CutsceneShot {
  String text; // the narration shown at the bottom
  String title; // a big title ('' = this is a normal shot, not a title card)
  String bobImage; // which Bob picture ('' = Bob is not in this shot)
  bool bobWearsGear; // true = Bob wears all his gear
  bool showBoss; // true = the Dread Deadline appears
  double bossScale; // size of the boss: 0.6 = far away, 1.0 = close
  double bossOpacity; // 1.0 = solid, 0.3 = fading away
  String scene; // a building picture ('' = none)
  bool sceneIsRuined; // true = the building is drawn grey and faded
  bool redGlow; // true = the light turns red (danger)
  bool shake; // true = the screen trembles and flashes red
  String sound; // a sound effect when the shot starts ('' = none)

  CutsceneShot({
    required this.text,
    this.title = '',
    this.bobImage = '',
    this.bobWearsGear = false,
    this.showBoss = false,
    this.bossScale = 1.0,
    this.bossOpacity = 1.0,
    this.scene = '',
    this.sceneIsRuined = false,
    this.redGlow = false,
    this.shake = false,
    this.sound = '',
  });
}
