import 'package:flutter/material.dart';
import '../models/quest.dart';
import '../theme/royal_style.dart';

class QuestsScreen extends StatefulWidget {
  final List<Quest> quests;
  final int totalXp;
  final int totalGems;
  final int xpBonus; // extra XP from buildings
  final int gemBonus; // extra gems from buildings
  final int rewardsLeft; // rewarded quests the player can still finish today
  final int dailyLimit; // the most rewarded quests per day
  final void Function(String title, DateTime dueDate) onAddQuest;
  final void Function(Quest quest) onCompleteQuest;
  final void Function(Quest quest) onDeleteQuest;

  const QuestsScreen({
    super.key,
    required this.quests,
    required this.totalXp,
    required this.totalGems,
    required this.xpBonus,
    required this.gemBonus,
    required this.rewardsLeft,
    required this.dailyLimit,
    required this.onAddQuest,
    required this.onCompleteQuest,
    required this.onDeleteQuest,
  });

  @override
  State<QuestsScreen> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends State<QuestsScreen> {
  TextEditingController questController = TextEditingController();

  // The due date the player picked. It starts as today.
  DateTime selectedDate = DateTime.now();

  // Turns a date into text like 11/9/2026.
  String formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  // Opens a calendar. "await" waits until the player picks a date.
  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    // picked is null if the player closed the calendar without choosing.
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void addQuest() {
    String title = questController.text.trim();

    if (title.isEmpty) {
      return;
    }

    widget.onAddQuest(title, selectedDate);
    questController.clear();
  }

  @override
  Widget build(BuildContext context) {
    // Show a hint when there are no quests, otherwise the list.
    Widget questList;
    if (widget.quests.isEmpty) {
      questList = const Center(
        child: Text('No quests yet. Add your first assignment above!'),
      );
    } else {
      questList = ListView.builder(
        itemCount: widget.quests.length,
        itemBuilder: (context, index) {
          Quest quest = widget.quests[index];

          TextDecoration lineStyle = TextDecoration.none;
          if (quest.isDone) {
            lineStyle = TextDecoration.lineThrough;
          }

          // Overdue quests that are not finished are shown in red.
          String dueText = 'Due ${formatDate(quest.dueDate)}';
          Color dueColor = Colors.grey.shade700;
          if (quest.isDone == false && quest.daysLeft() < 0) {
            dueText = 'OVERDUE - $dueText';
            dueColor = Colors.red;
          }

          // The reward includes the bonuses from the kingdom's buildings.
          int xpReward = quest.xp + widget.xpBonus;
          int gemReward = quest.gems + widget.gemBonus;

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
            subtitle: Text(
              '$dueText  |  +$xpReward XP, +$gemReward gems',
              style: TextStyle(color: dueColor),
            ),
            trailing: rightSide,
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Quest Board')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: parchmentDark,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text('XP: ${widget.totalXp}',
                        style: const TextStyle(fontSize: 20)),
                    Text('Gems: ${widget.totalGems}',
                        style: const TextStyle(fontSize: 20)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Rewards left today: ${widget.rewardsLeft} of ${widget.dailyLimit}',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: questController,
                        decoration: const InputDecoration(
                          hintText: 'Assignment or task...',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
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
                const SizedBox(height: 8),
                // This button opens the calendar to pick a due date.
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        pickDate();
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: Text('Due: ${formatDate(selectedDate)}'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(child: questList),
        ],
      ),
    );
  }
}
