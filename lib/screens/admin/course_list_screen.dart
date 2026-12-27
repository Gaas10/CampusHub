import 'package:flutter/material.dart';

import '../../models/class_model.dart';
import '../../models/course_model.dart';
import '../../models/user_model.dart';
import '../../repositories/class_repository.dart';
import '../../repositories/course_repository.dart';
import '../../repositories/user_repository.dart';
import '../../widgets/card_list.dart';
import '../../widgets/state_views.dart';
import 'course_form_screen.dart';

/// All courses, with the name of each course's class and lecturer.
///
/// A course stores only classId and lecturerId, so this screen also listens
/// to the classes and the lecturers and builds two maps  id → name.
class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  late Stream<List<CourseModel>> _courses;
  late Stream<List<ClassModel>> _classes;
  late Stream<List<UserModel>> _lecturers;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    _courses = CourseRepository().watchCourses();
    _classes = ClassRepository().watchClasses();
    _lecturers = UserRepository().watchLecturers();
  }

  void _retry() => setState(_listen);

  void _openForm([CourseModel? course]) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => CourseFormScreen(course: course)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Courses')),
      body: StreamBuilder<List<ClassModel>>(
        stream: _classes,
        builder: (context, classSnapshot) => StreamBuilder<List<UserModel>>(
          stream: _lecturers,
          builder: (context, lecturerSnapshot) =>
              StreamBuilder<List<CourseModel>>(
                stream: _courses,
                builder: (context, courseSnapshot) =>
                    _buildList(classSnapshot, lecturerSnapshot, courseSnapshot),
              ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add course',
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildList(
    AsyncSnapshot<List<ClassModel>> classSnapshot,
    AsyncSnapshot<List<UserModel>> lecturerSnapshot,
    AsyncSnapshot<List<CourseModel>> courseSnapshot,
  ) {
    final error =
        classSnapshot.error ?? lecturerSnapshot.error ?? courseSnapshot.error;
    if (error != null) return ErrorView(error: error, onRetry: _retry);
    if (!classSnapshot.hasData ||
        !lecturerSnapshot.hasData ||
        !courseSnapshot.hasData) {
      return const LoadingView();
    }

    final courses = courseSnapshot.data!;
    if (courses.isEmpty) {
      return const EmptyView(
        icon: Icons.menu_book_outlined,
        title: 'No courses yet',
        message:
            'Tap + to add one. A course needs a class and a lecturer, '
            'so add those first.',
      );
    }

    final classNames = {for (final c in classSnapshot.data!) c.id: c.name};
    final lecturerNames = {
      for (final user in lecturerSnapshot.data!) user.id: user.fullName,
    };

    return CardList(
      itemCount: courses.length,
      itemBuilder: (context, index) {
        final course = courses[index];
        final className = classNames[course.classId] ?? 'Unknown class';
        final lecturerName =
            lecturerNames[course.lecturerId] ?? 'Unknown lecturer';
        return Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: Text('${course.code} · ${course.name}'),
            subtitle: Text('$className · $lecturerName'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _openForm(course),
          ),
        );
      },
    );
  }
}
