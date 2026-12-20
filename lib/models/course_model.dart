import 'package:cloud_firestore/cloud_firestore.dart';

// Collection: courses/{autoId}
// Fields: code (string, e.g. "CS-341"), name (string),
//         classId (string → classes), lecturerId (string → users UID),
//         createdAt (timestamp, server).

class CourseModel {
  const CourseModel({
    required this.id,
    required this.code,
    required this.name,
    required this.classId,
    required this.lecturerId,
    this.createdAt,
  });

  final String id;
  final String code;
  final String name;

  /// The class that takes this course.
  final String classId;

  /// The UID of the lecturer (a users document with role "lecturer").
  final String lecturerId;
  final DateTime? createdAt;

  factory CourseModel.fromFirestore(String id, Map<String, dynamic> data) {
    return CourseModel(
      id: id,
      code: data['code'] as String? ?? '',
      name: data['name'] as String? ?? '',
      classId: data['classId'] as String? ?? '',
      lecturerId: data['lecturerId'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'name': name,
      'classId': classId,
      'lecturerId': lecturerId,
    };
  }
}
