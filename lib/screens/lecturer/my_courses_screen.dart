import 'package:flutter/material.dart';

import '../../models/class_model.dart';
import '../../models/course_model.dart';
import '../../models/user_model.dart';
import '../../repositories/class_repository.dart';
import '../../repositories/course_repository.dart';
import '../../widgets/card_list.dart';
import '../../widgets/state_views.dart';
import '../../widgets/tab_page.dart';
import 'course_tasks_screen.dart';

/// The courses the admin gave to this lecturer. Tap one to see its tasks.
class MyCoursesScreen extends StatefulWidget {
  const MyCoursesScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
  late Stream<List<CourseModel>> _courses;
  late Stream<List<ClassModel>> _classes;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    _courses = CourseRepository().watchCoursesForLecturer(widget.user.id);
    _classes = ClassRepository().watchClasses();
  }

  void _retry() => setState(_listen);

  void _openTasks(CourseModel course) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CourseTasksScreen(course: course)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: 'My Courses',
      child: StreamBuilder<List<ClassModel>>(
        stream: _classes,
        builder: (context, classSnapshot) => StreamBuilder<List<CourseModel>>(
          stream: _courses,
          builder: (context, courseSnapshot) {
            final error = classSnapshot.error ?? courseSnapshot.error;
            if (error != null) return ErrorView(error: error, onRetry: _retry);
            if (!classSnapshot.hasData || !courseSnapshot.hasData) {
              return const LoadingView();
            }

            final courses = courseSnapshot.data!;
            if (courses.isEmpty) {
              return const EmptyView(
                icon: Icons.menu_book_outlined,
                title: 'No courses yet',
                message: 'The admin assigns courses to lecturers.',
              );
            }

            final classNames = {
              for (final c in classSnapshot.data!) c.id: c.name,
            };
            return CardList(
              itemCount: courses.length,
              itemBuilder: (context, index) {
                final course = courses[index];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: Text(course.name),
                    subtitle: Text(
                      '${course.code} · '
                      '${classNames[course.classId] ?? 'Unknown class'}',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _openTasks(course),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
