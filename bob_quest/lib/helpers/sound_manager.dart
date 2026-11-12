import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

// All the sound in the app is handled by this one file.
//
// There are two kinds of sound:
//  - MUSIC: a long loop that plays in the background (you pick the theme).
//  - EFFECTS: short sounds like a quest chime or the boss's roar.
// Each has its own volume.
//
// IMPORTANT WEB RULE: browsers do not allow sound until the person has
// touched the page once. So the music starts on the FIRST touch (see
// onUserTouch below and the Listener in main.dart).

// One music theme the player can choose.
class MusicTheme {
  String name;
  String description;
  String file; // the file inside assets/ (audioplayers adds "assets/" itself)

  MusicTheme({
    required this.name,
    required this.description,
    required this.file,
  });
}

List<MusicTheme> musicThemes = [
  MusicTheme(
    name: 'The Royal Hall',
    description: 'Slow, grand and calm. Harps, choir and bells.',
    file: 'audio/music_royal_hall.ogg',
  ),
  MusicTheme(
    name: 'The Hearth',
    description: 'Warm and cozy. A lute and a little flute.',
    file: 'audio/music_hearth.ogg',
  ),
  MusicTheme(
    name: 'The Long Watch',
    description: 'Dark and brooding. Drones, drums and far-off bells.',
    file: 'audio/music_long_watch.ogg',
  ),
];

// The boss music is not a theme you pick. It plays by itself on the boss screen.
const String bossMusicFile = 'audio/music_boss.ogg';

class SoundManager {
  AudioPlayer musicPlayer = AudioPlayer();

  double musicVolume = 0.5; // 0.0 = silent, 1.0 = full
  double effectsVolume = 0.7;
  int themeIndex = 0; // which music theme is chosen

  bool musicStarted = false;
  bool isSwitching = false;
  String currentFile = ''; // the music file that is playing right now
  String wantedFile = ''; // the music file that was asked for last
  int touchCount = 0;

  // The saved volume and theme load when the app starts.
  Future<void> loadSettings() async {
    SharedPreferencesAsync prefs = SharedPreferencesAsync();
    double? savedMusic = await prefs.getDouble('musicVolume');
    double? savedEffects = await prefs.getDouble('effectsVolume');
    int? savedTheme = await prefs.getInt('musicTheme');

    if (savedMusic != null) {
      musicVolume = savedMusic;
    }
    if (savedEffects != null) {
      effectsVolume = savedEffects;
    }
    if (savedTheme != null && savedTheme >= 0 && savedTheme < musicThemes.length) {
      themeIndex = savedTheme;
    }
  }

  Future<void> saveSettings() async {
    SharedPreferencesAsync prefs = SharedPreferencesAsync();
    await prefs.setDouble('musicVolume', musicVolume);
    await prefs.setDouble('effectsVolume', effectsVolume);
    await prefs.setInt('musicTheme', themeIndex);
  }

  // Plays one music file over and over.
  // If two requests arrive at the same moment, only the LAST one wins:
  // we remember it in wantedFile and keep going until the music matches it.
  Future<void> playMusic(String file) async {
    wantedFile = file;
    if (isSwitching) return; // the running loop will pick up the new wish
    isSwitching = true;

    while (currentFile != wantedFile) {
      String target = wantedFile;
      // try / catch: if the browser refuses to play, we don't crash.
      // We just try again on the next touch.
      try {
        await musicPlayer.setReleaseMode(ReleaseMode.loop); // loop = repeat forever
        await musicPlayer.setVolume(musicVolume);
        await musicPlayer.play(AssetSource(target));
        currentFile = target;
        musicStarted = true;
      } catch (e) {
        currentFile = '';
        musicStarted = false;
        break;
      }
    }

    isSwitching = false;
  }

  // Starts the music: whatever was asked for last, or else the chosen theme.
  Future<void> startMusic() async {
    String file = wantedFile;
    if (file == '') {
      file = musicThemes[themeIndex].file;
    }
    await playMusic(file);
  }

  // Called on every touch of the app. The first touch starts the music.
  Future<void> onUserTouch() async {
    touchCount = touchCount + 1;
    if (!musicStarted) {
      await startMusic();
    } else if (touchCount <= 4) {
      // A safety net for browsers: ask the player to keep playing.
      // It does nothing if the music is already playing.
      try {
        await musicPlayer.resume();
      } catch (e) {
        // ignore
      }
    }
  }

  // The boss screen swaps the music, and swaps back when you leave it.
  Future<void> playBossMusic() async {
    await playMusic(bossMusicFile);
  }

  Future<void> playThemeMusic() async {
    await playMusic(musicThemes[themeIndex].file);
  }

  // The player picks a theme: it is saved and starts playing right away.
  Future<void> chooseTheme(int index) async {
    themeIndex = index; // runs at once, before any waiting
    saveSettings();
    await playMusic(musicThemes[index].file);
  }

  // Called while the slider moves, so the volume changes live.
  void setMusicVolume(double volume) {
    musicVolume = volume;
    musicPlayer.setVolume(volume);
  }

  void setEffectsVolume(double volume) {
    effectsVolume = volume;
  }

  // Plays a short sound effect once, like 'quest_done' or 'roar'.
  // The names match the files assets/audio/sfx_<name>.ogg
  Future<void> playEffect(String name) async {
    if (effectsVolume <= 0) return;
    try {
      // A new player for each effect lets sounds overlap.
      AudioPlayer player = AudioPlayer();
      await player.setVolume(effectsVolume);
      // When the sound ends, we give the player's memory back.
      player.onPlayerComplete.listen((event) {
        player.dispose();
      });
      await player.play(AssetSource('audio/sfx_$name.ogg'));
    } catch (e) {
      // A missing sound must never crash the game.
    }
  }
}

// ONE sound manager for the whole app. Any file can import this one and
// use it, so the music never restarts when you change screens.
final SoundManager soundManager = SoundManager();
