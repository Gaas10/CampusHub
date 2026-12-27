import 'package:flutter/material.dart';

import '../../models/course_model.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../repositories/course_repository.dart';
import '../../repositories/task_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/card_list.dart';
import '../../widgets/my_class_builder.dart';
import '../../widgets/state_views.dart';
import '../../widgets/tab_page.dart';
import '../../widgets/task_card.dart';
import 'task_details_screen.dart';

enum _TaskFilter {
  all('All'),
  upcoming('Upcoming'),
  overdue('Overdue');

  const _TaskFilter(this.label);

  final String label;

  bool accepts(TaskModel task) => switch (this) {
    _TaskFilter.all => true,
    _TaskFilter.upcoming => !task.isOverdue,
    _TaskFilter.overdue => task.isOverdue,
  };
}

/// The student's Tasks tab: the tasks of their class.
class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: 'Tasks',
      child: MyClassBuilder(
        uid: user.id,
        builder: (context, myClass) => _TaskList(classId: myClass.id),
      ),
    );
  }
}

class _TaskList extends StatefulWidget {
  const _TaskList({required this.classId});

  final String classId;

  @override
  State<_TaskList> createState() => _TaskListState();
}

class _TaskListState extends State<_TaskList> {
  late Stream<List<TaskModel>> _tasks;
  late Stream<List<CourseModel>> _courses;
  _TaskFilter _filter = _TaskFilter.all;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    _tasks = TaskRepository().watchTasksForClass(widget.classId);
    _courses = CourseRepository().watchCourses();
  }

  void _retry() => setState(_listen);

  void _openDetails(TaskModel task) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => TaskDetailsScreen(task: task)));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.m,
            AppSpacing.m,
            AppSpacing.m,
            0,
          ),
          child: Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.xs,
            children: [
              for (final filter in _TaskFilter.values)
                ChoiceChip(
                  label: Text(filter.label),
                  selected: _filter == filter,
                  onSelected: (_) => setState(() => _filter = filter),
                ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<CourseModel>>(
            stream: _courses,
            builder: (context, courseSnapshot) =>
                StreamBuilder<List<TaskModel>>(
                  stream: _tasks,
                  builder: (context, taskSnapshot) =>
                      _buildList(courseSnapshot, taskSnapshot),
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildList(
    AsyncSnapshot<List<CourseModel>> courseSnapshot,
    AsyncSnapshot<List<TaskModel>> taskSnapshot,
  ) {
    final error = courseSnapshot.error ?? taskSnapshot.error;
    if (error != null) return ErrorView(error: error, onRetry: _retry);
    if (!courseSnapshot.hasData || !taskSnapshot.hasData) {
      return const LoadingView();
    }

    final tasks = taskSnapshot.data!.where(_filter.accepts).toList();
    if (tasks.isEmpty) {
      return EmptyView(
        icon: Icons.assignment_outlined,
        title: _filter == _TaskFilter.overdue
            ? 'Nothing is overdue'
            : 'No tasks here',
        message: 'New tasks from your lecturers appear here by themselves.',
      );
    }

    final codes = {for (final c in courseSnapshot.data!) c.id: c.code};
    return CardList(
      itemCount: tasks.length,
      itemBuilder: (context, index) => TaskCard(
        task: tasks[index],
        courseCode: codes[tasks[index].courseId],
        onTap: () => _openDetails(tasks[index]),
      ),
    );
  }
}
