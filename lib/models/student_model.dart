// Collection: students/{uid}
// Fields: classId (string → classes).
//
// The document ID is the same UID as users/{uid}, so the 1 : 1 link between
// a user and their student record needs no extra field. The student's name
// and email live in users/{uid}; this document only adds their class.

class StudentModel {
  const StudentModel({required this.id, required this.classId});

  /// The same UID as the student's users document.
  final String id;

  /// The ID of the student's class document.
  final String classId;

  factory StudentModel.fromFirestore(String id, Map<String, dynamic> data) {
    return StudentModel(id: id, classId: data['classId'] as String? ?? '');
  }

  Map<String, dynamic> toMap() {
    return {'classId': classId};
  }
}
