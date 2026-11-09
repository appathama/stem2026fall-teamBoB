import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/royal_style.dart';
import '../widgets/bob_view.dart';
import '../widgets/royal_panel.dart';
import 'main_screen.dart';
import 'story_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  bool isChecking = true; // true while we look for a saved login
  bool isSignUp = false; // false = Log In mode, true = Sign Up mode
  String errorText = '';

  @override
  void initState() {
    super.initState();
    checkSavedLogin();
  }

  @override
  void dispose() {
    nameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // If you were already logged in last time, skip straight to the app
  Future<void> checkSavedLogin() async {
    SharedPreferencesAsync prefs = SharedPreferencesAsync();
    String? loggedInUser = await prefs.getString('loggedInUser');
    if (!mounted) return;

    if (loggedInUser != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    } else {
      setState(() {
        isChecking = false;
      });
    }
  }

  void showError(String message) {
    setState(() {
      errorText = message;
    });
  }

  Future<void> submit() async {
    String name = nameController.text.trim();
    String password = passwordController.text;

    if (name.isEmpty || password.isEmpty) {
      showError('Please fill in both boxes.');
      return;
    }

    SharedPreferencesAsync prefs = SharedPreferencesAsync();
    String? savedName = await prefs.getString('accountName');
    String? savedPassword = await prefs.getString('accountPassword');
    if (!mounted) return;

    if (isSignUp) {
      if (savedName != null) {
        showError('An adventurer already exists on this device. Tap "Log In" below.');
        return;
      }
      if (password.length < 4) {
        showError('Password needs at least 4 characters.');
        return;
      }
      await prefs.setString('accountName', name);
      await prefs.setString('accountPassword', password);
    } else {
      if (savedName == null) {
        showError('No adventurer found yet. Tap "Sign Up" below.');
        return;
      }
      if (savedName.toLowerCase() != name.toLowerCase() || savedPassword != password) {
        showError('Wrong name or password.');
        return;
      }
    }

    // Remember that we are logged in, so the app opens straight to Home next time
    await prefs.setString('loggedInUser', name);
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const StoryScreen()),
    );
  }

  // A pop-up that asks "are you sure?" before deleting everything
  Future<void> askToReset() async {
    bool? sure = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reset everything?'),
          content: const Text(
            'This deletes your adventurer, quests, gems and gear on this device. It cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Delete everything'),
            ),
          ],
        );
      },
    );

    if (sure == true) {
      SharedPreferencesAsync prefs = SharedPreferencesAsync();
      await prefs.clear();
      if (!mounted) return;
      setState(() {
        isSignUp = true;
        errorText = 'Everything was deleted. Create a new adventurer!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isChecking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // The five kingdom buildings, shown along the top of the screen.
    List<String> buildingPictures = [
      'assets/images/building_cottage.png',
      'assets/images/building_market.png',
      'assets/images/building_library.png',
      'assets/images/building_blacksmith.png',
      'assets/images/building_castle.png',
    ];
    List<Widget> skyline = [];
    for (String path in buildingPictures) {
      skyline.add(
        Expanded(
          child: SizedBox(
            height: 60,
            child: Image.asset(path, fit: BoxFit.contain),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
                  Text('bob_quest', style: royalTitle(40)),
                  const SizedBox(height: 4),
                  const Text(
                    'Turn your to-do list into a kingdom.',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Row(children: skyline),
                  const BobView(
                    bobImage: 'assets/images/bob_calm.png',
                    gearImages: [],
                    height: 220,
                  ),
                  const SizedBox(height: 8),
                  // The form sits on a royal plaque.
                  RoyalPanel(
                    child: Column(
                      children: [
                        Text(
                          isSignUp ? 'Claim your kingdom' : 'Welcome back, my liege',
                          style: royalTitle(18),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Your name',
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(errorText, style: TextStyle(color: Colors.red.shade800)),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: submit,
                            child: Text(isSignUp ? 'Sign Up' : 'Log In'),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              isSignUp = !isSignUp;
                              errorText = '';
                            });
                          },
                          child: Text(isSignUp ? 'I already have a kingdom - Log In' : 'New here? Sign Up'),
                        ),
                        TextButton(
                          onPressed: askToReset,
                          child: const Text(
                            'Forgot password? Reset everything',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
