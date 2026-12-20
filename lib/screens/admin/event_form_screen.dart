// lib/screens/admin/event_form_screen.dart
// PART B · TASK 4 (your task) — Events: add and edit
//
// What this screen must do:
//   1. Fields: title, category drop-down (EventCategory.values), description,
//      place and organizer.
//   2. Start and end: showDatePicker + showTimePicker for each. The end must be
//      after the start.
//   3. An audience drop-down (EventAudience.values). Show a faculty drop-down
//      only when the audience is faculty, and a class drop-down only when it is
//      class. Save null for the one that is not used.
//   4. Save: EventRepository().addEvent(...) or updateEvent(...), with
//      createdBy = AuthRepository().currentUser!.uid. SnackBar, then pop.
//   5. When editing, a delete icon in the AppBar with confirmDelete(...).
//
// Example to follow: lib/screens/admin/class_form_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../models/event_model.dart';
import '../../widgets/todo_view.dart';

class EventFormScreen extends StatefulWidget {
  const EventFormScreen({super.key, this.event});

  final EventModel? event;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  // Your streams, controllers and other state go here.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.event == null ? 'New event' : 'Edit event'),
      ),
      body: const TodoView(
        task: 4,
        screen: 'Events: add and edit',
        file: 'lib/screens/admin/event_form_screen.dart',
        example: 'lib/screens/admin/class_form_screen.dart',
      ),
    );
  }
}
