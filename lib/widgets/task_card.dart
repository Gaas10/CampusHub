import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'chip_label.dart';

/// One task in a list: type, course code, title and due date.
/// An overdue task says "Overdue" in red.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    this.courseCode,
  });

  final TaskModel task;
  final VoidCallback onTap;
  final String? courseCode;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final overdue = task.isOverdue;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.s,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ChipLabel(label: task.type.label),
                        if (courseCode != null)
                          Text(courseCode!, style: textTheme.labelMedium),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s),
                    Text(task.title, style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${overdue ? 'Overdue' : formatRelativeDay(task.dueAt)}'
                      ' · ${formatDateTime(task.dueAt)}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: overdue ? colors.error : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
