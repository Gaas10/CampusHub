import 'package:cloud_firestore/cloud_firestore.dart';

// Collection: tasks/{autoId}
// Fields: courseId (string → courses), classId (string → classes),
//         type ("assignment" | "quiz" | "exam" | "project" | "presentation"),
//         title, description, dueAt (timestamp), createdBy (UID),
//         createdAt (timestamp, server).
//
// classId is copied from the course when the task is saved. Firestore cannot
// filter tasks by a field of their course, and the student's Tasks screen
// needs where('classId', isEqualTo: myClassId).

enum TaskType {
  assignment,
  quiz,
  exam,
  project,
  presentation;

  String get label => switch (this) {
    TaskType.assignment => 'Assignment',
    TaskType.quiz => 'Quiz',
    TaskType.exam => 'Exam',
    TaskType.project => 'Project',
    TaskType.presentation => 'Presentation',
  };

  /// An unknown or missing type becomes [assignment].
  static TaskType fromName(String? name) {
    return TaskType.values.asNameMap()[name] ?? TaskType.assignment;
  }
}

class TaskModel {
  const TaskModel({
    required this.id,
    required this.courseId,
    required this.classId,
    required this.type,
    required this.title,
    required this.description,
    required this.dueAt,
    required this.createdBy,
    this.createdAt,
  });

  final String id;
  final String courseId;

  /// Copied from the course, so students can query their tasks directly.
  final String classId;
  final TaskType type;
  final String title;
  final String description;
  final DateTime dueAt;

  /// The UID of the lecturer who saved the task. The rules check it.
  final String createdBy;
  final DateTime? createdAt;

  bool get isOverdue => dueAt.isBefore(DateTime.now());

  factory TaskModel.fromFirestore(String id, Map<String, dynamic> data) {
    return TaskModel(
      id: id,
      courseId: data['courseId'] as String? ?? '',
      classId: data['classId'] as String? ?? '',
      type: TaskType.fromName(data['type'] as String?),
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      // A task saved without a date shows as due now instead of crashing.
      dueAt: (data['dueAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdBy: data['createdBy'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'courseId': courseId,
      'classId': classId,
      'type': type.name,
      'title': title,
      'description': description,
      'dueAt': Timestamp.fromDate(dueAt),
      'createdBy': createdBy,
    };
  }
}
