import 'package:flutter/material.dart';

import '../../models/event_model.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/chip_label.dart';
import '../../widgets/info_row.dart';

/// Everything about one event. It arrives complete from the list, so this
/// screen reads nothing from Firestore.
class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Event')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.m),
            children: [
              Text(event.title, style: textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.s),
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.xs,
                children: [
                  ChipLabel(label: event.category.label),
                  ChipLabel(
                    label: event.audience.label,
                    icon: Icons.groups_outlined,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.l),
              Card(
                child: Column(
                  children: [
                    InfoRow(
                      icon: Icons.schedule_rounded,
                      label: 'Starts',
                      value: formatDateTime(event.startAt),
                    ),
                    const Divider(),
                    InfoRow(
                      icon: Icons.timer_off_outlined,
                      label: 'Ends',
                      value: formatDateTime(event.endAt),
                    ),
                    const Divider(),
                    InfoRow(
                      icon: Icons.place_outlined,
                      label: 'Place',
                      value: event.place,
                    ),
                    const Divider(),
                    InfoRow(
                      icon: Icons.person_outline,
                      label: 'Organizer',
                      value: event.organizer,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.l),
              Text('Description', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.s),
              Text(
                event.description.isEmpty
                    ? 'No description.'
                    : event.description,
                style: textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
