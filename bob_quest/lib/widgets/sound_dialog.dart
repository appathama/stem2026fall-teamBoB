import 'package:flutter/material.dart';
import '../helpers/sound_manager.dart';
import '../theme/royal_style.dart';
import 'royal_panel.dart';

// The "Sound of the Realm" window: a volume bar for the music, a volume
// bar for the effects, and a list of music themes to choose from.
//
// It is a StatefulWidget because the sliders move: every time the player
// drags one, setState() redraws the window with the new position.
class SoundDialog extends StatefulWidget {
  const SoundDialog({super.key});

  @override
  State<SoundDialog> createState() => _SoundDialogState();
}

class _SoundDialogState extends State<SoundDialog> {
  // The speaker icon changes with the volume.
  IconData volumeIcon(double volume) {
    if (volume == 0) return Icons.volume_off;
    if (volume < 0.5) return Icons.volume_down;
    return Icons.volume_up;
  }

  // A row with an icon, a slider and the percentage.
  Widget makeVolumeRow({
    required String label,
    required double value,
    required void Function(double) onChanged,
    required void Function(double) onChangeEnd,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: royalTitle(14, color: agedGold)),
        Row(
          children: [
            Icon(volumeIcon(value), color: agedGold),
            // A Slider gives a number between min and max (0.0 to 1.0).
            Expanded(
              child: Slider(
                value: value,
                onChanged: onChanged,
                onChangeEnd: onChangeEnd,
              ),
            ),
            SizedBox(
              width: 44,
              child: Text(
                '${(value * 100).round()}%',
                textAlign: TextAlign.right,
                style: const TextStyle(color: ivory),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // One tappable box for a music theme.
  Widget makeThemeTile(int index) {
    MusicTheme theme = musicThemes[index];
    bool isChosen = soundManager.themeIndex == index;

    IconData radioIcon = Icons.radio_button_unchecked;
    Color borderColor = dimGold;
    Color fillColor = ashBlack;
    if (isChosen) {
      radioIcon = Icons.radio_button_checked;
      borderColor = brightGold;
      fillColor = ashBand;
    }

    return GestureDetector(
      onTap: () {
        soundManager.chooseTheme(index); // saves it and plays it now
        setState(() {});
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: fillColor,
          border: Border.all(color: borderColor, width: isChosen ? 1.5 : 1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Icon(radioIcon, color: agedGold),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(theme.name, style: royalTitle(15)),
                  Text(
                    theme.description,
                    style: loreText(15, color: mutedText),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> themeTiles = [];
    for (int i = 0; i < musicThemes.length; i++) {
      themeTiles.add(makeThemeTile(i));
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: RoyalPanel(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SOUND OF THE REALM',
                  textAlign: TextAlign.center,
                  style: royalTitle(20).copyWith(letterSpacing: 3),
                ),
                const SizedBox(height: 12),
                makeVolumeRow(
                  label: 'Music volume',
                  value: soundManager.musicVolume,
                  onChanged: (value) {
                    soundManager.setMusicVolume(value); // live
                    setState(() {});
                  },
                  onChangeEnd: (value) {
                    soundManager.saveSettings();
                  },
                ),
                makeVolumeRow(
                  label: 'Effects volume',
                  value: soundManager.effectsVolume,
                  onChanged: (value) {
                    soundManager.setEffectsVolume(value);
                    setState(() {});
                  },
                  onChangeEnd: (value) {
                    soundManager.saveSettings();
                    // Play a small sound so you can hear the new volume.
                    soundManager.playEffect('coin');
                  },
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Music theme', style: royalTitle(14, color: agedGold)),
                ),
                const SizedBox(height: 8),
                ...themeTiles,
                const SizedBox(height: 4),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
