// lib/screens/student/news_screen.dart
// PART B · TASK 5 (your task) — News
//
// You designed this screen in your own project with demo data.
// Bring your design here and replace the demo list with the repository stream.
//
// What this screen must do:
//   1. Listen to AnnouncementRepository().watchAnnouncements().
//   2. Show loading, error (Try again), empty and data states.
//   3. Important announcements first, highlighted with
//      ChipLabel(label: 'Important', strong: true).
//   4. Each card: title, office, date and the message.
//
// Example to follow: lib/screens/admin/faculty_list_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/todo_view.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  // Your streams, controllers and other state go here.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.m,
                AppSpacing.l,
                AppSpacing.m,
                0,
              ),
              child: Text(
                'News',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            const Expanded(
              child: TodoView(
                task: 5,
                screen: 'News',
                file: 'lib/screens/student/news_screen.dart',
                example: 'lib/screens/admin/faculty_list_screen.dart',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
