// lib/screens/lecturer/my_courses_screen.dart
// PART B · TASK 3 (your task) — My Courses
//
// What this screen must do:
//   1. Listen to CourseRepository().watchCoursesForLecturer(widget.user.id):
//      the courses where lecturerId is my UID, ordered by code.
//   2. Show loading, error (Try again), empty and data states. Empty hint:
//      "No courses yet. The admin assigns courses to lecturers."
//   3. Each row: code and name.
//   4. Tap a row: open CourseTasksScreen(course: course).
//
// Example to follow: lib/screens/admin/faculty_list_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/todo_view.dart';

class MyCoursesScreen extends StatefulWidget {
  const MyCoursesScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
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
                'My Courses',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            const Expanded(
              child: TodoView(
                task: 3,
                screen: 'My Courses',
                file: 'lib/screens/lecturer/my_courses_screen.dart',
                example: 'lib/screens/admin/faculty_list_screen.dart',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
