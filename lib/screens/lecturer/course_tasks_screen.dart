import 'package:flutter/material.dart';

import '../../models/course_model.dart';
import '../../models/task_model.dart';
import '../../repositories/task_repository.dart';
import '../../widgets/card_list.dart';
import '../../widgets/state_views.dart';
import '../../widgets/task_card.dart';
import 'task_form_screen.dart';

/// The tasks of one course, nearest due date first.
class CourseTasksScreen extends StatefulWidget {
  const CourseTasksScreen({super.key, required this.course});

  final CourseModel course;

  @override
  State<CourseTasksScreen> createState() => _CourseTasksScreenState();
}

class _CourseTasksScreenState extends State<CourseTasksScreen> {
  late Stream<List<TaskModel>> _tasks;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() =>
      _tasks = TaskRepository().watchTasksForCourse(widget.course.id);

  void _retry() => setState(_listen);

  void _openForm([TaskModel? task]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(course: widget.course, task: task),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.course.code} · ${widget.course.name}'),
      ),
      body: StreamBuilder<List<TaskModel>>(
        stream: _tasks,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error, onRetry: _retry);
          }
          if (!snapshot.hasData) return const LoadingView();

          final tasks = snapshot.data!;
          if (tasks.isEmpty) {
            return const EmptyView(
              icon: Icons.assignment_outlined,
              title: 'No tasks yet',
              message: 'Tap + to add an assignment, a quiz or an exam.',
            );
          }
          return CardList(
            itemCount: tasks.length,
            itemBuilder: (context, index) => TaskCard(
              task: tasks[index],
              onTap: () => _openForm(tasks[index]),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add task',
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
