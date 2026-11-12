import 'dart:math'; // gives us sin(), used for the screen shake
import 'package:flutter/material.dart';
import '../helpers/sound_manager.dart';
import '../models/cutscene_shot.dart';
import '../theme/royal_style.dart';
import '../widgets/bob_view.dart';

// A cutscene plays a list of shots like a short film: black bars at the top
// and bottom, a picture in the middle, and the narration typed out below.
// Tap to go to the next shot. When the last shot ends, the screen closes.
//
// WHY ANIMATIONS HERE: a cutscene needs movement (a slow creeping zoom, a
// trembling roar). We use TweenAnimationBuilder, the same tool as the
// typewriter text in the story. A "tween" is a number that glides from a
// start value to an end value over some time.
class CutsceneScreen extends StatefulWidget {
  final List<CutsceneShot> shots;

  const CutsceneScreen({super.key, required this.shots});

  @override
  State<CutsceneScreen> createState() => _CutsceneScreenState();
}

class _CutsceneScreenState extends State<CutsceneScreen> {
  int shotIndex = 0;

  List<String> allGear = [
    'assets/images/gear_boots.png',
    'assets/images/gear_shield.png',
    'assets/images/gear_wand.png',
    'assets/images/gear_crown.png',
    'assets/images/gear_gem.png',
  ];

  @override
  void initState() {
    super.initState();
    playShotSound();
  }

  // Plays the sound effect of the current shot, if it has one.
  void playShotSound() {
    String name = widget.shots[shotIndex].sound;
    if (name != '') {
      soundManager.playEffect(name);
    }
  }

  void nextShot() {
    if (shotIndex < widget.shots.length - 1) {
      setState(() {
        shotIndex = shotIndex + 1;
      });
      playShotSound();
    } else {
      finish();
    }
  }

  void finish() {
    Navigator.pop(context);
  }

  // A black screen with a big title that fades in slowly.
  Widget makeTitleCard(CutsceneShot shot) {
    Color titleColor = brightGold;
    if (shot.redGlow) {
      titleColor = const Color(0xFFE05A47);
    }

    return Container(
      // The key tells AnimatedSwitcher "this is a different shot".
      key: ValueKey(shotIndex),
      color: Colors.black,
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 2200),
          // child is built once and handed to the builder, so Flutter
          // doesn't rebuild the text on every animation step.
          builder: (context, t, child) {
            return Opacity(
              opacity: t,
              child: Transform.scale(scale: 0.9 + 0.1 * t, child: child),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  shot.title,
                  textAlign: TextAlign.center,
                  style: royalTitle(34, color: titleColor)
                      .copyWith(letterSpacing: 5),
                ),
                const SizedBox(height: 14),
                Container(width: 120, height: 1, color: dimGold),
                const SizedBox(height: 14),
                Text(
                  shot.text,
                  textAlign: TextAlign.center,
                  style: loreText(22),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // A normal shot: light in the background, pictures in the middle.
  Widget makePicture(CutsceneShot shot) {
    List<Widget> picture = [];

    if (shot.scene != '') {
      Widget sceneImage = Image.asset(shot.scene, height: 200);
      if (shot.sceneIsRuined) {
        // Grey and faded, like a building lost to the Dread Deadline.
        sceneImage = ColorFiltered(
          colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.saturation),
          child: Opacity(opacity: 0.6, child: sceneImage),
        );
      }
      picture.add(sceneImage);
    }

    if (shot.bobImage != '') {
      List<String> gear = [];
      if (shot.bobWearsGear) {
        gear = allGear;
      }
      // Bob is drawn smaller when the boss stands next to him.
      double bobHeight = 300;
      if (shot.showBoss) {
        bobHeight = 220;
      }
      picture.add(
        BobView(bobImage: shot.bobImage, gearImages: gear, height: bobHeight),
      );
    }

    if (shot.showBoss) {
      // The boss creeps slowly closer: it grows from a little smaller to
      // its final size over 6 seconds.
      picture.add(
        TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: shot.bossScale - 0.12,
            end: shot.bossScale,
          ),
          duration: const Duration(seconds: 6),
          curve: Curves.easeOut,
          builder: (context, scale, child) {
            return Transform.scale(scale: scale, child: child);
          },
          child: Opacity(
            opacity: shot.bossOpacity,
            child: Image.asset(
              'assets/images/boss_dread_deadline.png',
              height: 340,
            ),
          ),
        ),
      );
    }

    // FittedBox shrinks the row so it always fits, even on a small window.
    Widget content = Center(
      child: FittedBox(
        fit: BoxFit.contain,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: picture,
        ),
      ),
    );

    // The roar: the picture trembles side to side and a red flash fades out.
    // t glides from 0 to 1. sin() swings back and forth, and (1 - t) makes
    // the shaking fade away.
    if (shot.shake) {
      Widget calmContent = content;
      content = TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 1000),
        builder: (context, t, child) {
          double offset = sin(t * 50) * (1 - t) * 18;
          return Stack(
            fit: StackFit.expand,
            children: [
              Transform.translate(offset: Offset(offset, 0), child: child),
              Opacity(
                opacity: (1 - t) * 0.4,
                child: Container(color: bossRed),
              ),
            ],
          );
        },
        child: calmContent,
      );
    }

    // The light behind the picture: warm gold, or red when danger is near.
    Color glowColor = const Color(0xFF2A2218);
    if (shot.redGlow) {
      glowColor = const Color(0xFF3F1010);
    }

    return Container(
      key: ValueKey(shotIndex),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.1),
          radius: 1.0,
          colors: [glowColor, const Color(0xFF050404)],
        ),
      ),
      child: content,
    );
  }

  @override
  Widget build(BuildContext context) {
    CutsceneShot shot = widget.shots[shotIndex];
    bool isLast = shotIndex == widget.shots.length - 1;
    bool isTitleCard = shot.title != '';

    Widget stage;
    if (isTitleCard) {
      stage = makeTitleCard(shot);
    } else {
      stage = makePicture(shot);
    }

    // The words at the bottom are typed out letter by letter.
    // Title cards already show their words, so the bottom stays empty.
    Widget subtitle = const SizedBox();
    if (!isTitleCard) {
      subtitle = TweenAnimationBuilder<int>(
        key: ValueKey(shotIndex),
        tween: IntTween(begin: 0, end: shot.text.length),
        duration: Duration(milliseconds: shot.text.length * 30),
        builder: (context, lettersShown, child) {
          int shown = lettersShown;
          if (shown > shot.text.length) {
            shown = shot.text.length;
          }
          return Text(
            shot.text.substring(0, shown),
            textAlign: TextAlign.center,
            style: loreText(22),
          );
        },
      );
    }

    String hint = 'Tap to continue   ${shotIndex + 1} / ${widget.shots.length}';
    if (isLast) {
      hint = 'Tap to finish';
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: nextShot,
          child: Column(
            children: [
              // The top black bar, with a Skip button on the right.
              SizedBox(
                height: 48,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: finish,
                    child: const Text(
                      'Skip',
                      style: TextStyle(color: mutedText, fontSize: 16),
                    ),
                  ),
                ),
              ),
              Container(height: 1, color: dimGold),
              // The picture. AnimatedSwitcher fades between shots.
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 800),
                  child: stage,
                ),
              ),
              Container(height: 1, color: dimGold),
              // The bottom black bar: the narration and a small hint.
              SizedBox(
                height: 170,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Column(
                    children: [
                      Expanded(child: Center(child: subtitle)),
                      Text(hint, style: const TextStyle(color: mutedText)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
