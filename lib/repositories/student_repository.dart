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

  /// All students of one class, live (for example to count them).
  Stream<List<StudentModel>> watchStudentsOfClass(String classId) {
    return _students
        .where('classId', isEqualTo: classId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => StudentModel.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  /// Creates or replaces the student record. The document ID is the
  /// student's UID, so set() works for both add and update.
  Future<void> saveStudent(StudentModel student) async {
    await _students.doc(student.id).set(student.toMap());
  }

  Future<void> deleteStudent(String uid) async {
    await _students.doc(uid).delete();
  }
}
