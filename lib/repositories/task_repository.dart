import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task_model.dart';

/// Reads and writes the tasks collection.
///
/// Each list filters with where() and is sorted by due date here in Dart,
/// so these queries work without creating composite indexes.
class TaskRepository {
  TaskRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _tasks =>
      _db.collection('tasks');

  /// Turns a query result into tasks, nearest due date first.
  List<TaskModel> _toTasks(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final tasks = snapshot.docs
        .map((doc) => TaskModel.fromFirestore(doc.id, doc.data()))
        .toList();
    tasks.sort((a, b) => a.dueAt.compareTo(b.dueAt));
    return tasks;
  }

  /// The tasks of one class, live (the student's Tasks screen).
  Stream<List<TaskModel>> watchTasksForClass(String classId) {
    return _tasks
        .where('classId', isEqualTo: classId)
        .snapshots()
        .map(_toTasks);
  }

  /// The tasks of one course, live (the lecturer's Course Tasks screen).
  Stream<List<TaskModel>> watchTasksForCourse(String courseId) {
    return _tasks
        .where('courseId', isEqualTo: courseId)
        .snapshots()
        .map(_toTasks);
  }

  /// Every task one lecturer created, live (the lecturer's Tasks tab).
  Stream<List<TaskModel>> watchTasksByLecturer(String lecturerId) {
    return _tasks
        .where('createdBy', isEqualTo: lecturerId)
        .snapshots()
        .map(_toTasks);
  }

  /// Creates a task. Before calling this, the screen sets courseId and
  /// classId from the course, and createdBy to the lecturer's UID
  /// (the rules refuse a task created in someone else's name).
  Future<void> addTask(TaskModel task) async {
    await _tasks.add({
      ...task.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateTask(TaskModel task) async {
    await _tasks.doc(task.id).update(task.toMap());
  }

  Future<void> deleteTask(String id) async {
    await _tasks.doc(id).delete();
  }
}
