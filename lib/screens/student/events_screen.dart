// lib/screens/student/events_screen.dart
// PART B · TASK 5 (your task) — Events
//
// You designed this screen in your own project with demo data.
// Bring your design here and replace the demo list with the repository stream.
//
// What this screen must do:
//   1. Listen to EventRepository().watchUpcomingEvents().
//   2. Keep only the events for me: audience everyone, or faculty with my
//      facultyId, or class with my classId. Get classId from
//      StudentRepository().getStudent(...) and facultyId from
//      ClassRepository().getClass(classId). Filter the list in Dart: Firestore
//      cannot ask "this OR that" across three fields in one simple query.
//   3. Show loading, error (Try again), empty and data states.
//   4. Each event card: a date box, the time, the place, and category and
//      audience chips.
//   5. Tap a card: open EventDetailsScreen(event: event).
//
// Example to follow: lib/screens/admin/class_list_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/todo_view.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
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
                'Events',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            const Expanded(
              child: TodoView(
                task: 5,
                screen: 'Events',
                file: 'lib/screens/student/events_screen.dart',
                example: 'lib/screens/admin/class_list_screen.dart',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
