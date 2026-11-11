import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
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
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  bool isChecking = true; // true while we ask Firebase "is someone logged in?"
  bool isSignUp = false; // false = Log In mode, true = Sign Up mode
  bool isWorking = false; // true while we wait for Firebase to answer
  String errorText = '';
  String infoText = '';

  @override
  void initState() {
    super.initState();
    checkSignedIn();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Firebase remembers who is logged in, even after you close the app.
  // authStateChanges() is a stream (a pipe that delivers answers over time).
  // .first means "just give me the first answer": a user, or null if nobody
  // is logged in.
  Future<void> checkSignedIn() async {
    User? user = await FirebaseAuth.instance.authStateChanges().first;
    if (!mounted) return;

    if (user != null) {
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
      infoText = '';
      errorText = message;
    });
  }

  // Firebase reports problems as short codes like 'wrong-password'.
  // This turns each code into a sentence a person can understand.
  String friendlyError(String code) {
    if (code == 'email-already-in-use') {
      return 'That email already has a kingdom. Tap "Log In" below.';
    }
    if (code == 'weak-password') {
      return 'Password needs at least 6 characters.';
    }
    if (code == 'invalid-email') {
      return 'That email address does not look right.';
    }
    if (code == 'user-not-found' ||
        code == 'wrong-password' ||
        code == 'invalid-credential') {
      return 'Wrong email or password.';
    }
    if (code == 'user-disabled') {
      return 'This account has been disabled.';
    }
    if (code == 'too-many-requests') {
      return 'Too many tries. Wait a minute and try again.';
    }
    if (code == 'network-request-failed') {
      return 'No internet connection. Check it and try again.';
    }
    if (code == 'operation-not-allowed') {
      return 'Email login is not switched on in your Firebase project yet.';
    }
    return 'Something went wrong ($code).';
  }

  Future<void> submit() async {
    String name = nameController.text.trim();
    String email = emailController.text.trim();
    String password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      showError('Please fill in your email and password.');
      return;
    }
    if (isSignUp && name.isEmpty) {
      showError('Please tell us your hero name.');
      return;
    }
    if (isSignUp && password.length < 6) {
      showError('Password needs at least 6 characters.');
      return;
    }

    setState(() {
      isWorking = true;
      errorText = '';
      infoText = '';
    });

    // try { ... } catch { ... } means: "try this, and if it fails, don't
    // crash, run the catch part instead". Talking to Firebase can fail (wrong
    // password, no internet), so we always wrap it.
    try {
      if (isSignUp) {
        // Creates a real account on Firebase's servers.
        UserCredential result = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);
        // Save the hero name inside the account, then refresh our copy of it.
        await result.user?.updateDisplayName(name);
        await result.user?.reload();
      } else {
        // Firebase checks the email and password against the real account.
        await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);
      }
    } on FirebaseAuthException catch (e) {
      // e.code is the short code, like 'wrong-password'.
      if (!mounted) return;
      setState(() {
        isWorking = false;
      });
      showError(friendlyError(e.code));
      return;
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isWorking = false;
      });
      showError('Something went wrong. Please try again.');
      return;
    }

    if (!mounted) return;

    // New players hear the story first. Returning players go straight in.
    Widget nextScreen = const MainScreen();
    if (isSignUp) {
      nextScreen = const StoryScreen();
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => nextScreen),
    );
  }

  // Firebase emails the player a link to choose a new password.
  Future<void> resetPassword() async {
    String email = emailController.text.trim();
    if (email.isEmpty) {
      showError('Type your email in the email box first, then tap "Forgot password?" again.');
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      setState(() {
        errorText = '';
        infoText = 'If $email has a kingdom, a reset link is on its way. Check your inbox (and spam).';
      });
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      showError(friendlyError(e.code));
    } catch (e) {
      if (!mounted) return;
      showError('Something went wrong. Please try again.');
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

    // The hero-name box only appears when signing up.
    List<Widget> nameBox = [];
    if (isSignUp) {
      nameBox = [
        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Your hero name',
            border: OutlineInputBorder(),
            filled: true,
            fillColor: ashBlack,
          ),
        ),
        const SizedBox(height: 12),
      ];
    }

    // While waiting for Firebase, the button shows a small spinner.
    Widget buttonLabel = Text(isSignUp ? 'Sign Up' : 'Log In');
    if (isWorking) {
      buttonLabel = const SizedBox(
        height: 18,
        width: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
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
                  Text(
                    'Turn your to-do list into a kingdom.',
                    style: loreText(18),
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
                        ...nameBox,
                        TextField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: ashBlack,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: passwordController,
                          obscureText: true,
                          // Pressing Enter on the keyboard works like the button.
                          onSubmitted: (value) {
                            if (!isWorking) {
                              submit();
                            }
                          },
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: ashBlack,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          errorText,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.red.shade300),
                        ),
                        Text(
                          infoText,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: brightGold),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          // onPressed: null switches the button off.
                          child: ElevatedButton(
                            onPressed: isWorking ? null : submit,
                            child: buttonLabel,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              isSignUp = !isSignUp;
                              errorText = '';
                              infoText = '';
                            });
                          },
                          child: Text(isSignUp ? 'I already have a kingdom - Log In' : 'New here? Sign Up'),
                        ),
                        // "Forgot password?" only makes sense when logging in.
                        if (!isSignUp)
                          TextButton(
                            onPressed: resetPassword,
                            child: const Text(
                              'Forgot password?',
                              style: TextStyle(fontSize: 13),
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
