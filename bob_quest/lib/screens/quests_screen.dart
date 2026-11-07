import 'package:flutter/material.dart';
import '../models/quest.dart';

class QuestsScreen extends StatefulWidget {
  // The data and functions that MainScreen gives to this screen.
  final List<Quest> quests;
  final int totalXp;
  final int totalGems;
  // "void Function(String title)" means: a function that receives a String.
  final void Function(String title) onAddQuest;
  final void Function(Quest quest) onCompleteQuest;
  final void Function(Quest quest) onDeleteQuest;

  const QuestsScreen({
    super.key,
    required this.quests,
    required this.totalXp,
    required this.totalGems,
    required this.onAddQuest,
    required this.onCompleteQuest,
    required this.onDeleteQuest,
  });

  @override
  State<QuestsScreen> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends State<QuestsScreen> {
  // Holds whatever the player types in the text box.
  TextEditingController questController = TextEditingController();

  // Sends the typed text to MainScreen to be added.
  void addQuest() {
    String title = questController.text.trim();

    if (title.isEmpty) {
      return;
    }

    // "widget." lets this class reach the values listed above.
    widget.onAddQuest(title);

    questController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quests')),
      body: Column(
        children: [
          // Top bar showing XP and gems.
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.deepPurple.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('XP: ${widget.totalXp}',
                    style: const TextStyle(fontSize: 20)),
                Text('Gems: ${widget.totalGems}',
                    style: const TextStyle(fontSize: 20)),
              ],
            ),
          ),
          // The row where the player types a new quest.
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: questController,
                    decoration: const InputDecoration(
                      hintText: 'Type a new quest...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (text) {
                      addQuest();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    addQuest();
                  },
                  child: const Text('Add'),
                ),
              ],
            ),
          ),
          // The list of quests fills the rest of the screen.
          Expanded(
            child: ListView.builder(
              itemCount: widget.quests.length,
              itemBuilder: (context, index) {
                Quest quest = widget.quests[index];

                TextDecoration lineStyle = TextDecoration.none;
                if (quest.isDone) {
                  lineStyle = TextDecoration.lineThrough;
                }

                Widget rightSide;
                if (quest.isDone) {
                  rightSide = const Icon(Icons.check_circle, color: Colors.green);
                } else {
                  rightSide = ElevatedButton(
                    onPressed: () {
                      widget.onCompleteQuest(quest);
                    },
                    child: const Text('Complete'),
                  );
                }

                return ListTile(
                  leading: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      widget.onDeleteQuest(quest);
                    },
                  ),
                  title: Text(
                    quest.title,
                    style: TextStyle(decoration: lineStyle),
                  ),
                  subtitle: Text('+${quest.xp} XP, +${quest.gems} gems'),
                  trailing: rightSide,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}