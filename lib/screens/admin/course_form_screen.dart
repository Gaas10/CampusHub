// lib/screens/admin/course_form_screen.dart
// PART B · TASK 1 (your task) — Courses: add and edit
//
// What this screen must do:
//   1. A Form with code (required, e.g. "CS-341") and name (required).
//   2. A class drop-down filled from ClassRepository().watchClasses().
//   3. A lecturer drop-down filled from UserRepository().watchLecturers()
//      (users whose role is lecturer).
//   4. Save: validate, then CourseRepository().addCourse(...) when widget.course is
//      null, or updateCourse(...) when editing. Show a SnackBar and pop.
//   5. When editing, a delete icon (with a tooltip) in the AppBar asks
//      confirmDelete(context, 'this course') and then calls deleteCourse(id).
//
// Example to follow: lib/screens/admin/class_form_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../models/course_model.dart';
import '../../widgets/todo_view.dart';

class CourseFormScreen extends StatefulWidget {
  const CourseFormScreen({super.key, this.course});

  final CourseModel? course;

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  // Your streams, controllers and other state go here.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.course == null ? 'New course' : 'Edit course'),
      ),
      body: const TodoView(
        task: 1,
        screen: 'Courses: add and edit',
        file: 'lib/screens/admin/course_form_screen.dart',
        example: 'lib/screens/admin/class_form_screen.dart',
      ),
    );
  }
}
