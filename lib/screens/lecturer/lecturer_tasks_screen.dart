import 'package:flutter/material.dart';

import '../../models/course_model.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../repositories/course_repository.dart';
import '../../repositories/task_repository.dart';
import '../../widgets/card_list.dart';
import '../../widgets/state_views.dart';
import '../../widgets/tab_page.dart';
import '../../widgets/task_card.dart';
import 'task_form_screen.dart';

/// The Tasks tab: every task this lecturer created, in all courses.
class LecturerTasksScreen extends StatefulWidget {
  const LecturerTasksScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<LecturerTasksScreen> createState() => _LecturerTasksScreenState();
}

class _LecturerTasksScreenState extends State<LecturerTasksScreen> {
  late Stream<List<TaskModel>> _tasks;
  late Stream<List<CourseModel>> _courses;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    _tasks = TaskRepository().watchTasksByLecturer(widget.user.id);
    // All courses, not only mine: a task stays in this list even after its
    // course moved to another lecturer.
    _courses = CourseRepository().watchCourses();
  }

  void _retry() => setState(_listen);

  void _openForm(CourseModel course, TaskModel task) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(course: course, task: task),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: 'All my tasks',
      child: StreamBuilder<List<CourseModel>>(
        stream: _courses,
        builder: (context, courseSnapshot) => StreamBuilder<List<TaskModel>>(
          stream: _tasks,
          builder: (context, taskSnapshot) {
            final error = courseSnapshot.error ?? taskSnapshot.error;
            if (error != null) return ErrorView(error: error, onRetry: _retry);
            if (!courseSnapshot.hasData || !taskSnapshot.hasData) {
              return const LoadingView();
            }
            if (taskSnapshot.data!.isEmpty) {
              return const EmptyView(
                icon: Icons.assignment_outlined,
                title: 'No tasks yet',
                message: 'Open a course in My Courses and tap + to add one.',
              );
            }

            // Next task first; the overdue ones come after, latest first.
            final coming = taskSnapshot.data!.where((t) => !t.isOverdue);
            final overdue = taskSnapshot.data!.where((t) => t.isOverdue);
            final tasks = [...coming, ...overdue.toList().reversed];
            final courses = {for (final c in courseSnapshot.data!) c.id: c};

            return CardList(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final course = courses[task.courseId];
                return TaskCard(
                  task: task,
                  courseCode: course?.code ?? 'Unknown course',
                  onTap: () {
                    if (course != null) _openForm(course, task);
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
