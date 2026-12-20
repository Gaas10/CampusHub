// lib/screens/student/home_screen.dart
// PART B · TASK 5 (your task) — Home
//
// You designed this screen in your own project with demo data.
// Bring your design here and replace the demo list with the repository stream.
//
// What this screen must do:
//   1. A greeting with widget.user.firstName (already in the title).
//   2. Read my class: StudentRepository().getStudent(widget.user.id) → classId.
//   3. "Upcoming tasks": the next 3 from TaskRepository().watchTasksForClass(classId).
//   4. "Upcoming events": the next 2 events for me (see events_screen.dart).
//   5. The latest important announcement from
//      AnnouncementRepository().watchAnnouncements().
//   6. Each section shows its own loading and empty state.
//
// Example to follow: lib/screens/common/profile_screen.dart (Part A), which also
//   follows the IDs students → classes.

import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/todo_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
                'Hello, ${widget.user.firstName}',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            const Expanded(
              child: TodoView(
                task: 5,
                screen: 'Home',
                file: 'lib/screens/student/home_screen.dart',
                example: 'lib/screens/common/profile_screen.dart',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
