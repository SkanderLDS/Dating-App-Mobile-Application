import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/signup_email.dart';
import 'screens/gender_selection.dart';
import 'screens/birthday_selection.dart';
import 'screens/profile_photo_upload.dart';
import 'screens/interests_selection.dart';
import 'screens/profile_details_review.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
//import 'screens/debug_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 🔹 Verify Firebase initialization
  print('Firebase apps: ${Firebase.apps}');

  // 🔹 Optional: Quick test of Firebase Auth


  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dating App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/signup': (context) => const SignupScreen(),
        '/signup_email': (context) => const SignupEmailScreen(),
        '/gender_selection': (context) => const GenderSelectionScreen(),
        '/birthday_selection': (context) => const BirthdaySelectionScreen(),
        '/profile_photo_upload': (context) => const ProfilePhotoUploadScreen(),
        '/interests_selection': (context) => const InterestsSelectionScreen(),
        '/profile_details_review': (context) => const ProfileDetailsReviewScreen(),
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        //'/debug': (context) => const DebugScreen(),
      },
    );
  }
}









































































/*
import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/signup_email.dart';
import 'screens/gender_selection.dart';
import 'screens/birthday_selection.dart';
import 'screens/profile_photo_upload.dart';
import 'screens/interests_selection.dart';
import 'screens/profile_details_review.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

//import 'screens/debug_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dating App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/signup': (context) => const SignupScreen(),
        '/signup_email': (context) => const SignupEmailScreen(),
        '/gender_selection': (context) => const GenderSelectionScreen(),
        '/birthday_selection': (context) => const BirthdaySelectionScreen(),
        '/profile_photo_upload': (context) => const ProfilePhotoUploadScreen(),
        '/interests_selection': (context) => const InterestsSelectionScreen(),
        '/profile_details_review': (context) => const ProfileDetailsReviewScreen(),
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        //'/debug': (context) => const DebugScreen(),
      },
    );
  }
}*/
