import 'package:flutter/material.dart';
import '../theme/royal_style.dart';
import '../widgets/royal_panel.dart';

// Shown only if lib/firebase_config.dart still has the PASTE... placeholders.
// It is a friendly message instead of a confusing crash.
class SetupNeededScreen extends StatelessWidget {
  const SetupNeededScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: RoyalPanel(
                child: Column(
                  children: [
                    Text('One last step', style: royalTitle(24)),
                    const SizedBox(height: 12),
                    Text(
                      'The login needs your Firebase project details.\n\n'
                      'Open lib/firebase_config.dart, replace each PASTE... '
                      'value with the one from your Firebase console, then '
                      'stop the app and run it again.',
                      textAlign: TextAlign.center,
                      style: loreText(19),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
