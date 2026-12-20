// lib/screens/admin/event_list_screen.dart
// PART B · TASK 4 (your task) — Events: the list
//
// What this screen must do:
//   1. Listen to EventRepository().watchUpcomingEvents() (events that have not
//      ended yet, soonest first).
//   2. Show loading, error (Try again), empty and data states.
//   3. Each row: title, formatDateTime(event.startAt), place, and ChipLabels for
//      event.category.label and event.audience.label.
//   4. Tap a row: open EventFormScreen(event: event).
//   5. The + button already opens EventFormScreen() to add an event.
//
// Example to follow: lib/screens/admin/faculty_list_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/todo_view.dart';
import 'event_form_screen.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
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
                task: 4,
                screen: 'Events: the list',
                file: 'lib/screens/admin/event_list_screen.dart',
                example: 'lib/screens/admin/faculty_list_screen.dart',
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add event',
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const EventFormScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
