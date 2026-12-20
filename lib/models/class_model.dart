import 'package:cloud_firestore/cloud_firestore.dart';

// Collection: classes/{autoId}
// Fields: name (string, e.g. "CS-7A"), semester (number),
//         facultyId (string → faculties), createdAt (timestamp, server).
// The class is called ClassModel because `class` is a Dart keyword.

class ClassModel {
  const ClassModel({
    required this.id,
    required this.name,
    required this.semester,
    required this.facultyId,
    this.createdAt,
  });

  final String id;
  final String name;
  final int semester;

  /// The ID of the faculty document this class belongs to.
  final String facultyId;
  final DateTime? createdAt;

  factory ClassModel.fromFirestore(String id, Map<String, dynamic> data) {
    return ClassModel(
      id: id,
      name: data['name'] as String? ?? '',
      // The console may save a number as 7 or 7.0, so read any number.
      semester: (data['semester'] as num?)?.toInt() ?? 1,
      facultyId: data['facultyId'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'semester': semester, 'facultyId': facultyId};
  }
}
