// lib/screens/admin/course_list_screen.dart
// PART B · TASK 1 (your task) — Courses: the list
//
// What this screen must do:
//   1. Listen to CourseRepository().watchCourses() with a StreamBuilder.
//   2. Show loading, error (Try again), empty and data states
//      (LoadingView, ErrorView and EmptyView in lib/widgets/state_views.dart).
//   3. Each row: code, name, class name, lecturer name. A course stores only
//      classId and lecturerId, so also read ClassRepository().watchClasses() and
//      UserRepository().watchLecturers() and build id → name maps, the way
//      class_list_screen.dart shows the faculty name of each class.
//   4. Tap a row: open CourseFormScreen(course: course).
//   5. The + button already opens CourseFormScreen() to add a course.
//
// Example to follow: lib/screens/admin/class_list_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../widgets/todo_view.dart';
import 'course_form_screen.dart';

class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  // Your streams, controllers and other state go here.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Courses')),
      body: const TodoView(
        task: 1,
        screen: 'Courses: the list',
        file: 'lib/screens/admin/course_list_screen.dart',
        example: 'lib/screens/admin/class_list_screen.dart',
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add course',
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const CourseFormScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
