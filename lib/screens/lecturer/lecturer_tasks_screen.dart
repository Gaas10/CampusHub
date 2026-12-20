// lib/screens/lecturer/lecturer_tasks_screen.dart
// PART B · TASK 3 (your task) — All my tasks
//
// What this screen must do:
//   1. Add a method to TaskRepository: watchTasksCreatedBy(uid), with
//      where('createdBy', isEqualTo: uid).orderBy('dueAt'). The index for it is
//      already in firestore.indexes.json.
//   2. Listen to it with widget.user.id. Next task first.
//   3. Show loading, error (Try again), empty and data states.
//   4. Each row: type chip, title, due label (formatRelativeDay).
//   5. Tap a row: read the course with CourseRepository().getCourse(task.courseId),
//      then open TaskFormScreen(course: course, task: task).
//
// Example to follow: lib/screens/admin/faculty_list_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/todo_view.dart';

class LecturerTasksScreen extends StatefulWidget {
  const LecturerTasksScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<LecturerTasksScreen> createState() => _LecturerTasksScreenState();
}

class _LecturerTasksScreenState extends State<LecturerTasksScreen> {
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
                task: 3,
                screen: 'All my tasks',
                file: 'lib/screens/lecturer/lecturer_tasks_screen.dart',
                example: 'lib/screens/admin/faculty_list_screen.dart',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
