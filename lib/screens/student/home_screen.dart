import 'package:flutter/material.dart';

import '../../models/announcement_model.dart';
import '../../models/class_model.dart';
import '../../models/course_model.dart';
import '../../models/event_model.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../repositories/announcement_repository.dart';
import '../../repositories/course_repository.dart';
import '../../repositories/event_repository.dart';
import '../../repositories/task_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/announcement_card.dart';
import '../../widgets/event_card.dart';
import '../../widgets/my_class_builder.dart';
import '../../widgets/state_views.dart';
import '../../widgets/tab_page.dart';
import '../../widgets/task_card.dart';
import 'event_details_screen.dart';
import 'task_details_screen.dart';

/// The student's Home: the next tasks, the next events and the latest
/// important announcement.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: 'Hello, ${user.firstName}',
      child: MyClassBuilder(
        uid: user.id,
        builder: (context, myClass) => _Summary(myClass: myClass),
      ),
    );
  }
}

class _Summary extends StatefulWidget {
  const _Summary({required this.myClass});

  final ClassModel myClass;

  @override
  State<_Summary> createState() => _SummaryState();
}

class _SummaryState extends State<_Summary> {
  late Stream<List<TaskModel>> _tasks;
  late Stream<List<CourseModel>> _courses;
  late Stream<List<EventModel>> _events;
  late Stream<List<AnnouncementModel>> _announcements;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    _tasks = TaskRepository().watchTasksForClass(widget.myClass.id);
    _courses = CourseRepository().watchCourses();
    _events = EventRepository().watchUpcomingEvents();
    _announcements = AnnouncementRepository().watchAnnouncements();
  }

  void _retry() => setState(_listen);

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.m),
          children: [
            _Section<AnnouncementModel>(
              title: 'Important',
              stream: _announcements,
              // Important ones come first, so one is enough.
              select: (list) => list.where((a) => a.isImportant).take(1),
              emptyText: 'No important announcements.',
              onRetry: _retry,
              itemBuilder: (item) => AnnouncementCard(announcement: item),
            ),
            // The course codes only decorate the cards, so the tasks do not
            // wait for them.
            StreamBuilder<List<CourseModel>>(
              stream: _courses,
              builder: (context, snapshot) {
                final codes = {
                  for (final c in snapshot.data ?? <CourseModel>[])
                    c.id: c.code,
                };
                return _Section<TaskModel>(
                  title: 'Upcoming tasks',
                  stream: _tasks,
                  select: (list) => list.where((t) => !t.isOverdue).take(3),
                  emptyText: 'No upcoming tasks. Enjoy your day!',
                  onRetry: _retry,
                  itemBuilder: (task) => TaskCard(
                    task: task,
                    courseCode: codes[task.courseId],
                    onTap: () => _open(TaskDetailsScreen(task: task)),
                  ),
                );
              },
            ),
            _Section<EventModel>(
              title: 'Upcoming events',
              stream: _events,
              select: (list) => list
                  .where(
                    (event) => event.isFor(
                      classId: widget.myClass.id,
                      facultyId: widget.myClass.facultyId,
                    ),
                  )
                  .take(2),
              emptyText: 'No coming events.',
              onRetry: _retry,
              itemBuilder: (event) => EventCard(
                event: event,
                onTap: () => _open(EventDetailsScreen(event: event)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One part of Home: a title and a few cards, with its own loading, error
/// and empty state, so one slow list does not hide the others.
class _Section<T> extends StatelessWidget {
  const _Section({
    required this.title,
    required this.stream,
    required this.select,
    required this.emptyText,
    required this.onRetry,
    required this.itemBuilder,
  });

  final String title;
  final Stream<List<T>> stream;

  /// Picks the few items Home shows from the full list.
  final Iterable<T> Function(List<T> list) select;
  final String emptyText;
  final VoidCallback onRetry;
  final Widget Function(T item) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          Text(title, style: textTheme.titleLarge),
          StreamBuilder<List<T>>(
            stream: stream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return ErrorView(error: snapshot.error, onRetry: onRetry);
              }
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.m),
                  child: LoadingView(),
                );
              }

              final items = select(snapshot.data!);
              if (items.isEmpty) {
                return Text(
                  emptyText,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s,
                children: [for (final item in items) itemBuilder(item)],
              );
            },
          ),
        ],
      ),
    );
  }
}
