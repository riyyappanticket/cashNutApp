import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/mobileandpincode_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDJSnfcbRzRqdVSiA-lkWYwagX5XtjKTGs",
      authDomain: "cashnut-bd1b5.firebaseapp.com",
      projectId: "cashnut-bd1b5",
      storageBucket: "cashnut-bd1b5.firebasestorage.app",
      messagingSenderId: "657901481977",
      appId: "1:657901481977:web:7cb03798ab39e4dfbd1728",
      measurementId: "G-Q1RZ6P9SFW",
    ),
  );

  // ✅ Automatically sign in anonymously if not signed in
  final auth = FirebaseAuth.instance;
  if (auth.currentUser == null) {
    await auth.signInAnonymously();
    print("✅ Signed in anonymously as ${auth.currentUser?.uid}");
  } else {
    print("✅ Already signed in as ${auth.currentUser?.uid}");
  }

  runApp(const MyCounterApp());
}

class MyCounterApp extends StatelessWidget {
  const MyCounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return  MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MobileEntryScreen(),
    );
  }
}
