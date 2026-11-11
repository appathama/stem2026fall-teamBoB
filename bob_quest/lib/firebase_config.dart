import 'package:firebase_core/firebase_core.dart';

// Your Firebase project's address card.
//
// Firebase is the free Google service that keeps the list of real accounts
// (email + password) and checks logins for us.
//
// HOW TO FILL THIS IN:
// 1. Go to https://console.firebase.google.com and open your project.
// 2. Click the gear icon > Project settings > scroll to "Your apps".
// 3. Click the web icon </>, register the app, and Firebase shows you a
//    block called "firebaseConfig" with these six values.
// 4. Copy each value between the quotes below, replacing the PASTE... text.
//
// These values are NOT secrets. They only say WHICH Firebase project to talk
// to (every website that uses Firebase shows them in its page source), so it
// is safe to commit this file to GitHub. Your account passwords are never in
// here.
const FirebaseOptions firebaseConfig = FirebaseOptions(
  apiKey: 'AIzaSyBbWC4npOG1QasMQHl7NMKHB_ReTUXikNU',
  authDomain: 'bobquest-c5656.firebaseapp.com',
  projectId: 'bobquest-c5656',
  storageBucket: 'bobquest-c5656.firebasestorage.app',
  messagingSenderId: '782940565168',
  appId: '1:782940565168:web:b0c7778aa77bbdc23d5575',
);
