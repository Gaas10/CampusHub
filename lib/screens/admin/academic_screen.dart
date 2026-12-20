import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/chip_label.dart';
import 'class_list_screen.dart';
import 'course_list_screen.dart';
import 'faculty_list_screen.dart';

/// The Academic tab: the way into faculties, classes and courses.
///
/// They are listed in the order they must be created: a class needs a
/// faculty, and a course needs a class.
class AcademicScreen extends StatelessWidget {
  const AcademicScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.m),
          children: [
            const SizedBox(height: AppSpacing.s),
            Text('Academic', style: textTheme.headlineLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Faculties, classes and courses of the university.',
              style: textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            _HubCard(
              icon: Icons.account_balance_outlined,
              title: 'Faculties',
              subtitle: 'For example Computer Science',
              onTap: () => _open(context, const FacultyListScreen()),
            ),
            const SizedBox(height: AppSpacing.m),
            _HubCard(
              icon: Icons.groups_outlined,
              title: 'Classes',
              subtitle: 'For example CS-7A, semester 7',
              onTap: () => _open(context, const ClassListScreen()),
            ),
            const SizedBox(height: AppSpacing.m),
            _HubCard(
              icon: Icons.menu_book_outlined,
              title: 'Courses',
              subtitle: 'A course belongs to a class and has a lecturer',
              badge: 'Part B',
              onTap: () => _open(context, const CourseListScreen()),
            ),
          ],
        ),
      ),
    );
  }
}

class _HubCard extends StatelessWidget {
  const _HubCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                child: Icon(icon, color: colors.primary),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: AppSpacing.s),
                ChipLabel(label: badge!),
              ],
              const SizedBox(width: AppSpacing.s),
              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
