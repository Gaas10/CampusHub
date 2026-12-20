import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/student_model.dart';

/// Reads and writes the students collection: students/{uid} holds the class
/// of the student whose users document has the same UID.
class StudentRepository {
  StudentRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _students =>
      _db.collection('students');

  /// The student record of [uid], or null if there is none yet.
  Future<StudentModel?> getStudent(String uid) async {
    final doc = await _students.doc(uid).get();
    final data = doc.data();
    if (data == null) return null;
    return StudentModel.fromFirestore(doc.id, data);
  }
}
