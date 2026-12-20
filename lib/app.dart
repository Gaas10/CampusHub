import 'package:flutter/material.dart';

import 'screens/auth/splash_screen.dart';
import 'theme/app_theme.dart';

class CampusHubApp extends StatelessWidget {
  const CampusHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Firebase.initializeApp() in main.dart has already succeeded here.
      // Milestone 2 replaces the Splash → Login step with the AuthGate.
      home: const SplashScreen(),
    );
  }
}
