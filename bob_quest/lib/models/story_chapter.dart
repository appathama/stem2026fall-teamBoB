import 'story_page.dart';

// One chapter of the Chronicle (the book of the kingdom's story).
// A chapter is locked until the player reaches its level.
class StoryChapter {
  String title; // the chapter's name
  String teaser; // one mysterious line shown in the Chronicle list
  int levelNeeded; // the level that unlocks it
  List<StoryPage> pages; // the pages, in order

  StoryChapter({
    required this.title,
    required this.teaser,
    required this.levelNeeded,
    required this.pages,
  });
}
