// lib/screens/lecturer/course_tasks_screen.dart
// PART B · TASK 3 (your task) — Course Tasks
//
// What this screen must do:
//   1. Listen to TaskRepository().watchTasksForCourse(widget.course.id),
//      ordered by dueAt.
//   2. Show loading, error (Try again), empty and data states.
//   3. Each row: a ChipLabel with task.type.label, the title, and
//      formatRelativeDay(task.dueAt) ("Tomorrow", "In 5 days").
//   4. Tap a row: open TaskFormScreen(course: widget.course, task: task).
//   5. The + button already opens TaskFormScreen(course: widget.course).
//
// Example to follow: lib/screens/admin/class_list_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../models/course_model.dart';
import '../../widgets/todo_view.dart';
import 'task_form_screen.dart';

class CourseTasksScreen extends StatefulWidget {
  const CourseTasksScreen({super.key, required this.course});

  final CourseModel course;

  @override
  State<CourseTasksScreen> createState() => _CourseTasksScreenState();
}

class _CourseTasksScreenState extends State<CourseTasksScreen> {
  // Your streams, controllers and other state go here.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.course.code.isEmpty ? 'Course tasks' : widget.course.code,
        ),
      ),
      body: const TodoView(
        task: 3,
        screen: 'Course Tasks',
        file: 'lib/screens/lecturer/course_tasks_screen.dart',
        example: 'lib/screens/admin/class_list_screen.dart',
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add task',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TaskFormScreen(course: widget.course),
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
