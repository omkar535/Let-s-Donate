import 'package:flutter/material.dart';
// Import the Firebase options
import 'auth/auth_page.dart'; // Import Auth Page
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Initialize Firebase
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NGO & Donor App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: AuthPage(), // Your login/auth page here
    );
  }
}
