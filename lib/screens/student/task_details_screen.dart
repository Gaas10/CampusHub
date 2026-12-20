// lib/screens/student/task_details_screen.dart
// PART B · TASK 5 (your task) — Task details
//
// You designed this screen in your own project with demo data.
// Bring your design here and replace the demo list with the repository stream.
//
// What this screen must do:
//   1. Show the title, a type chip, the due date and time
//      (formatDateTime(task.dueAt)) and the description.
//   2. For the course code and name, read
//      CourseRepository().getCourse(task.courseId) with a FutureBuilder.
//      (Not the lecturer's name: the rules let a student read only their own
//      users document.)
//   3. Use InfoRow inside a Card for the details.
//
// Example to follow: lib/screens/common/profile_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../models/task_model.dart';
import '../../widgets/todo_view.dart';

class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({super.key, required this.task});

  final TaskModel task;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(task.title.isEmpty ? 'Task' : task.title)),
      body: const TodoView(
        task: 5,
        screen: 'Task details',
        file: 'lib/screens/student/task_details_screen.dart',
        example: 'lib/screens/common/profile_screen.dart',
      ),
    );
  }
}
