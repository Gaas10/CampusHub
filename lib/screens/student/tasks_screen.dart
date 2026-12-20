// lib/screens/student/tasks_screen.dart
// PART B · TASK 5 (your task) — Tasks
//
// You designed this screen in your own project with demo data.
// Bring your design here and replace the demo list with the repository stream.
//
// What this screen must do:
//   1. Read my class: StudentRepository().getStudent(widget.user.id) → classId.
//   2. Listen to TaskRepository().watchTasksForClass(classId): live, ordered by
//      dueAt.
//   3. Show loading, error (Try again), empty and data states.
//   4. Each task card: type chip, title, and formatRelativeDay(task.dueAt).
//   5. Tap a card: open TaskDetailsScreen(task: task).
//
// Example to follow: lib/screens/admin/class_list_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/todo_view.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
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
                'Tasks',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            const Expanded(
              child: TodoView(
                task: 5,
                screen: 'Tasks',
                file: 'lib/screens/student/tasks_screen.dart',
                example: 'lib/screens/admin/class_list_screen.dart',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
