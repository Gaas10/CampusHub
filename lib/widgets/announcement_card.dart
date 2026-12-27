import 'package:flutter/material.dart';

import '../models/announcement_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'chip_label.dart';

/// One announcement: title, message, office and date.
/// Important ones have a dark "Important" chip and a darker border.
class AnnouncementCard extends StatelessWidget {
  const AnnouncementCard({super.key, required this.announcement, this.onTap});

  final AnnouncementModel announcement;

  /// Only the admin's list opens something (the form).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final createdAt = announcement.createdAt;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: announcement.isImportant
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.card),
              side: BorderSide(color: colors.primary),
            )
          : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (announcement.isImportant) ...[
                const Align(
                  alignment: Alignment.centerLeft,
                  child: ChipLabel(label: 'Important', strong: true),
                ),
                const SizedBox(height: AppSpacing.s),
              ],
              Text(announcement.title, style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(announcement.message, style: textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.s),
              Text(
                [
                  if (announcement.office.isNotEmpty) announcement.office,
                  // Null for a moment, until the server has set the time.
                  if (createdAt != null) formatDate(createdAt),
                ].join(' · '),
                style: textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
