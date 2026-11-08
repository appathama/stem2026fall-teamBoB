import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/bob_view.dart';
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

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
                  const Text(
                    'bob_quest',
                    style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold),
                  ),
                  const Text('Turn your to-do list into a quest.'),
                  const SizedBox(height: 8),
                  const BobView(
                    bobImage: 'assets/images/bob_calm.png',
                    gearImages: [],
                    height: 260,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isSignUp ? 'Create your adventurer' : 'Welcome back, adventurer',
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Adventurer name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(errorText, style: const TextStyle(color: Colors.red)),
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
                    child: Text(isSignUp ? 'I already have an adventurer - Log In' : 'New here? Sign Up'),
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
          ),
        ),
      ),
    );
  }
}