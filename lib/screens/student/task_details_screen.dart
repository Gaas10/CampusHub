import 'package:flutter/material.dart';

import '../../models/course_model.dart';
import '../../models/task_model.dart';
import '../../repositories/course_repository.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/chip_label.dart';
import '../../widgets/info_row.dart';

/// Everything about one task. The course name is read with its courseId.
class TaskDetailsScreen extends StatefulWidget {
  const TaskDetailsScreen({super.key, required this.task});

  final TaskModel task;

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late final Future<CourseModel?> _course = CourseRepository().getCourse(
    widget.task.courseId,
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final task = widget.task;

    return Scaffold(
      appBar: AppBar(title: const Text('Task')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.m),
            children: [
              Text(task.title, style: textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.s),
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.xs,
                children: [
                  ChipLabel(label: task.type.label),
                  ChipLabel(
                    label: task.isOverdue
                        ? 'Overdue'
                        : formatRelativeDay(task.dueAt),
                    strong: task.isOverdue,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.l),
              Card(
                child: Column(
                  children: [
                    FutureBuilder<CourseModel?>(
                      future: _course,
                      builder: (context, snapshot) {
                        final course = snapshot.data;
                        return InfoRow(
                          icon: Icons.menu_book_outlined,
                          label: 'Course',
                          // Empty shows as "—" while loading or if missing.
                          value: course == null
                              ? ''
                              : '${course.code} · ${course.name}',
                        );
                      },
                    ),
                    const Divider(),
                    InfoRow(
                      icon: Icons.event_outlined,
                      label: 'Due',
                      value: formatDateTime(task.dueAt),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.l),
              Text('Description', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.s),
              Text(
                task.description.isEmpty ? 'No description.' : task.description,
                style: textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
