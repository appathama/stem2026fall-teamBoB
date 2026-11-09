// One page of the story.
//
// The { } in the constructor make these NAMED parameters (you write the name
// when you make a page). Values with "= something" are optional: if you leave
// them out, Dart uses the default after the equals sign.
class StoryPage {
  String chapter; // the chapter title shown above the picture
  String text; // the words that are typed out
  String bobImage; // which Bob picture to show
  bool wearsGear; // true = Bob wears all of his gear
  String scene; // a building picture shown next to Bob ('' = none)
  bool sceneIsRuined; // true = the scene is drawn grey and faded

  StoryPage({
    required this.chapter,
    required this.text,
    required this.bobImage,
    this.wearsGear = false,
    this.scene = '',
    this.sceneIsRuined = false,
  });
}
