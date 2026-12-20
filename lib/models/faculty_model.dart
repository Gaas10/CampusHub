import 'package:cloud_firestore/cloud_firestore.dart';

// Collection: faculties/{autoId}
// Fields: name (string), createdAt (timestamp, set by the server).
// A class points to its faculty with classes.facultyId.

class FacultyModel {
  const FacultyModel({required this.id, required this.name, this.createdAt});

  /// The Firestore document ID.
  final String id;
  final String name;

  /// Null until the server has written the time (just after a create).
  final DateTime? createdAt;

  factory FacultyModel.fromFirestore(String id, Map<String, dynamic> data) {
    return FacultyModel(
      id: id,
      name: data['name'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  /// The fields to save. `id` is the document ID, not a field, and the
  /// repository adds `createdAt` with the server's clock.
  Map<String, dynamic> toMap() {
    return {'name': name};
  }
}
