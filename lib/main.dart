import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  // Firebase uses platform channels, so the Flutter engine must be ready
  // before we call it.
  WidgetsFlutterBinding.ensureInitialized();

  // Connect to the campushub-eca31 project using the options that
  // `flutterfire configure` generated for this platform.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const CampusHubApp());
}
