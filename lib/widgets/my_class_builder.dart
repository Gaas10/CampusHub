import 'package:flutter/material.dart';

import '../models/class_model.dart';
import '../repositories/class_repository.dart';
import '../repositories/student_repository.dart';
import 'state_views.dart';

/// Finds the class of the student [uid] and then builds [builder] with it.
///
/// Home, Tasks and Events all start from the student's class
/// (students/{uid}.classId → classes/{classId}), so the reading, the
/// spinner, the error and "no class yet" are written once, here.
class MyClassBuilder extends StatefulWidget {
  const MyClassBuilder({super.key, required this.uid, required this.builder});

  final String uid;
  final Widget Function(BuildContext context, ClassModel myClass) builder;

  @override
  State<MyClassBuilder> createState() => _MyClassBuilderState();
}

class _MyClassBuilderState extends State<MyClassBuilder> {
  late Future<ClassModel?> _myClass = _load();

  Future<ClassModel?> _load() async {
    final student = await StudentRepository().getStudent(widget.uid);
    if (student == null) return null;
    return ClassRepository().getClass(student.classId);
  }

  void _retry() {
    setState(() {
      _myClass = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ClassModel?>(
      future: _myClass,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView();
        }
        if (snapshot.hasError) {
          return ErrorView(error: snapshot.error, onRetry: _retry);
        }
        final myClass = snapshot.data;
        if (myClass == null) {
          return const EmptyView(
            icon: Icons.groups_outlined,
            title: 'Your class is not set yet',
            message: 'Ask the admin to add you to your class.',
          );
        }
        return widget.builder(context, myClass);
      },
    );
  }
}
