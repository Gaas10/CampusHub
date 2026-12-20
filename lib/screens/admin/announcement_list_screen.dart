// lib/screens/admin/announcement_list_screen.dart
// PART B · TASK 4 (your task) — News: the list of announcements
//
// What this screen must do:
//   1. Listen to AnnouncementRepository().watchAnnouncements() (newest first).
//   2. Show loading, error (Try again), empty and data states.
//   3. Important first: put the isImportant announcements at the top and mark
//      them with ChipLabel(label: 'Important', strong: true).
//   4. Each row: title, office and the date (formatDate(createdAt)).
//   5. Tap a row: open AnnouncementFormScreen(announcement: announcement).
//   6. The + button already opens AnnouncementFormScreen() to add one.
//
// Example to follow: lib/screens/admin/faculty_list_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/todo_view.dart';
import 'announcement_form_screen.dart';

class AnnouncementListScreen extends StatefulWidget {
  const AnnouncementListScreen({super.key});

  @override
  State<AnnouncementListScreen> createState() => _AnnouncementListScreenState();
}

class _AnnouncementListScreenState extends State<AnnouncementListScreen> {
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
                task: 4,
                screen: 'News: the list of announcements',
                file: 'lib/screens/admin/announcement_list_screen.dart',
                example: 'lib/screens/admin/faculty_list_screen.dart',
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add announcement',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AnnouncementFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
