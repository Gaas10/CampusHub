// lib/screens/lecturer/task_form_screen.dart
// PART B · TASK 3 (your task) — Tasks: add and edit
//
// What this screen must do:
//   1. Fields: title (required), a type drop-down from TaskType.values, and a
//      multi-line description.
//   2. Due date with showDatePicker (no past dates: firstDate is today) and due
//      time with showTimePicker.
//   3. courseId and classId come from widget.course. Copy classId: students find
//      their tasks with where('classId', isEqualTo: ...). Set createdBy to
//      AuthRepository().currentUser!.uid: the rules check it.
//   4. Save: TaskRepository().addTask(...) or updateTask(...). SnackBar, then pop.
//   5. When editing, a delete icon in the AppBar with confirmDelete(...).
//
// Example to follow: lib/screens/admin/class_form_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../models/course_model.dart';
import '../../models/task_model.dart';
import '../../widgets/todo_view.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, required this.course, this.task});

  final CourseModel course;

  final TaskModel? task;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  // Your streams, controllers and other state go here.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'New task' : 'Edit task'),
      ),
      body: const TodoView(
        task: 3,
        screen: 'Tasks: add and edit',
        file: 'lib/screens/lecturer/task_form_screen.dart',
        example: 'lib/screens/admin/class_form_screen.dart',
      ),
    );
  }
}
