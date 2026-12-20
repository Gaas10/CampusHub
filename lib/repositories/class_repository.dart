import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/class_model.dart';
import 'in_use_exception.dart';

/// Reads and writes the classes collection.
///
/// PART A: a finished repository with full CRUD, like FacultyRepository.
class ClassRepository {
  ClassRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _classes =>
      _db.collection('classes');

  /// All classes, A → Z, live.
  Stream<List<ClassModel>> watchClasses() {
    return _classes
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ClassModel.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  /// One class, or null if [id] is empty or the document does not exist.
  Future<ClassModel?> getClass(String id) async {
    // doc('') is not allowed, and an empty ID means "no class chosen".
    if (id.isEmpty) return null;
    final doc = await _classes.doc(id).get();
    final data = doc.data();
    if (data == null) return null;
    return ClassModel.fromFirestore(doc.id, data);
  }

  /// Creates a new class with the server's time as createdAt.
  Future<void> addClass(ClassModel schoolClass) async {
    await _classes.add({
      ...schoolClass.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Saves the changed fields of an existing class.
  Future<void> updateClass(ClassModel schoolClass) async {
    await _classes.doc(schoolClass.id).update(schoolClass.toMap());
  }

  /// Deletes a class, but only if no student and no course points to it.
  ///
  /// Throws [InUseException] (and deletes nothing) when a students or a
  /// courses document still has classId == [id].
  Future<void> deleteClass(String id) async {
    final students = await _db
        .collection('students')
        .where('classId', isEqualTo: id)
        .limit(1)
        .get();
    final courses = await _db
        .collection('courses')
        .where('classId', isEqualTo: id)
        .limit(1)
        .get();
    if (students.docs.isNotEmpty || courses.docs.isNotEmpty) {
      throw const InUseException('This class still has students or courses.');
    }
    await _classes.doc(id).delete();
  }
}
