import 'package:firebase_auth/firebase_auth.dart';

// Small helpers about the person who is logged in.
// Several screens need them, so they live here once.

// The hero name the player typed when they signed up.
// Firebase stores it for us as the account's "display name".
String getHeroName() {
  // currentUser is the logged-in person, or null if nobody is logged in.
  // The ? means "only ask for displayName if currentUser is not null".
  String? name = FirebaseAuth.instance.currentUser?.displayName;
  if (name == null || name.isEmpty) {
    return 'Adventurer';
  }
  return name;
}

// Every account gets its own saved game. We do this by putting the account's
// unique id (the "uid" that Firebase gives each account) in front of the
// save name, so 'totalXp' becomes something like 'k3J9x..._totalXp'.
// Two people who log in on the same computer never share a kingdom.
String getSaveKey(String name) {
  String uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
  return '${uid}_$name';
}
