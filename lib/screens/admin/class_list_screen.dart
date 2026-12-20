import 'package:flutter/material.dart';

import '../../models/class_model.dart';
import '../../models/faculty_model.dart';
import '../../repositories/class_repository.dart';
import '../../repositories/faculty_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/state_views.dart';
import 'class_form_screen.dart';

/// PART A — the list of classes, with each class's semester and faculty.
///
/// A class stores only facultyId. To show the faculty's *name*, this screen
/// also listens to the faculties and builds a map  id → name.
/// Use the same idea for courses (class name, lecturer name).
class ClassListScreen extends StatefulWidget {
  const ClassListScreen({super.key});

  @override
  State<ClassListScreen> createState() => _ClassListScreenState();
}

class _ClassListScreenState extends State<ClassListScreen> {
  final _classRepository = ClassRepository();
  final _facultyRepository = FacultyRepository();

  late Stream<List<ClassModel>> _classes;
  late Stream<List<FacultyModel>> _faculties;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    _classes = _classRepository.watchClasses();
    _faculties = _facultyRepository.watchFaculties();
  }

  void _retry() => setState(_listen);

  void _openForm([ClassModel? schoolClass]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ClassFormScreen(schoolClass: schoolClass),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Classes')),
      // Two live lists: the faculties (for their names) and the classes.
      body: StreamBuilder<List<FacultyModel>>(
        stream: _faculties,
        builder: (context, facultySnapshot) {
          return StreamBuilder<List<ClassModel>>(
            stream: _classes,
            builder: (context, classSnapshot) {
              final error = facultySnapshot.error ?? classSnapshot.error;
              if (error != null) {
                return ErrorView(error: error, onRetry: _retry);
              }
              if (!facultySnapshot.hasData || !classSnapshot.hasData) {
                return const LoadingView();
              }

              final classes = classSnapshot.data!;
              if (classes.isEmpty) {
                return const EmptyView(
                  icon: Icons.groups_outlined,
                  title: 'No classes yet',
                  message:
                      'Tap + to add one, for example CS-7A. '
                      'Every class belongs to a faculty, so add a faculty first.',
                );
              }

              // id → name, built once per update of the faculties.
              final facultyNames = {
                for (final faculty in facultySnapshot.data!)
                  faculty.id: faculty.name,
              };

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.m,
                      AppSpacing.m,
                      AppSpacing.m,
                      96,
                    ),
                    itemCount: classes.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.s),
                    itemBuilder: (context, index) {
                      final schoolClass = classes[index];
                      final facultyName =
                          facultyNames[schoolClass.facultyId] ??
                          'Unknown faculty';
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          leading: const Icon(Icons.groups_outlined),
                          title: Text(schoolClass.name),
                          subtitle: Text(
                            'Semester ${schoolClass.semester} · $facultyName',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _openForm(schoolClass),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add class',
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
