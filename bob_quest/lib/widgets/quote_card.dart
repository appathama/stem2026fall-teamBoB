import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// A card where Bob shows a random quote from the internet (an API).
class QuoteCard extends StatefulWidget {
  const QuoteCard({super.key});

  @override
  State<QuoteCard> createState() => _QuoteCardState();
}

class _QuoteCardState extends State<QuoteCard> {
  String quoteText = '';
  String quoteAuthor = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadQuote(); // ask the API as soon as the card appears
  }

  Future<void> loadQuote() async {
    try {
      // 1. Send the request to the API
      Uri url = Uri.parse('https://dummyjson.com/quotes/random');
      http.Response response = await http.get(url);

      // 2. Status code 200 means "OK, here is your data"
      if (response.statusCode == 200) {
        // 3. Turn the JSON text into a Map we can read from
        Map<String, dynamic> data = jsonDecode(response.body);

        if (!mounted) return;
        setState(() {
          quoteText = data['quote'];
          quoteAuthor = data['author'];
          isLoading = false;
        });
      } else {
        showBackupQuote();
      }
    } catch (error) {
      // No internet, or the site is down
      debugPrint('Quote failed: $error');
      showBackupQuote();
    }
  }

  void showBackupQuote() {
    if (!mounted) return;
    setState(() {
      quoteText = 'Even the smallest quest is a step toward the castle.';
      quoteAuthor = 'Bob (offline mode)';
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '"$quoteText"',
            style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 6),
          Text(
            '- $quoteAuthor',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3ECFF),
        border: Border.all(color: Colors.black, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  "Bob's pep talk",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Another quote',
                onPressed: () {
                  setState(() {
                    isLoading = true;
                  });
                  loadQuote();
                },
              ),
            ],
          ),
          content,
        ],
      ),
    );
  }
}