// lib/screens/student/event_details_screen.dart
// PART B · TASK 5 (your task) — Event details
//
// You designed this screen in your own project with demo data.
// Bring your design here and replace the demo list with the repository stream.
//
// What this screen must do:
//   1. Show the title, category and audience chips, start and end
//      (formatDateTime), place, organizer and the description.
//   2. Use InfoRow inside a Card for the details.
//
// Example to follow: lib/screens/common/profile_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../models/event_model.dart';
import '../../widgets/todo_view.dart';

class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(event.title.isEmpty ? 'Event' : event.title)),
      body: const TodoView(
        task: 5,
        screen: 'Event details',
        file: 'lib/screens/student/event_details_screen.dart',
        example: 'lib/screens/common/profile_screen.dart',
      ),
    );
  }
}
