import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/faculty_model.dart';
import 'in_use_exception.dart';

/// Reads and writes the faculties collection.
///
/// The simplest repository with full CRUD: watch, get, add, update, delete.
/// The other repositories have the same shape.
class FacultyRepository {
  FacultyRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _faculties =>
      _db.collection('faculties');

  /// All faculties, A → Z, live: the list updates by itself when a
  /// faculty is added, changed or deleted (here or in the console).
  Stream<List<FacultyModel>> watchFaculties() {
    return _faculties
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => FacultyModel.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  /// One faculty, or null if [id] is empty or the document does not exist.
  Future<FacultyModel?> getFaculty(String id) async {
    // doc('') is not allowed, and an empty ID means "no faculty chosen".
    if (id.isEmpty) return null;
    final doc = await _faculties.doc(id).get();
    final data = doc.data();
    if (data == null) return null;
    return FacultyModel.fromFirestore(doc.id, data);
  }

  /// Creates a new faculty. Firestore chooses the document ID, and the
  /// server's clock sets createdAt (the phone's clock may be wrong).
  Future<void> addFaculty(FacultyModel faculty) async {
    await _faculties.add({
      ...faculty.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Saves the changed fields of an existing faculty. createdAt is not in
  /// toMap(), so update() leaves it as it was.
  Future<void> updateFaculty(FacultyModel faculty) async {
    await _faculties.doc(faculty.id).update(faculty.toMap());
  }

  /// Deletes a faculty, but only if no class belongs to it.
  ///
  /// Throws [InUseException] (and deletes nothing) when a class still has
  /// facultyId == [id]. limit(1) is enough: we only need to know if one exists.
  Future<void> deleteFaculty(String id) async {
    final classes = await _db
        .collection('classes')
        .where('facultyId', isEqualTo: id)
        .limit(1)
        .get();
    if (classes.docs.isNotEmpty) {
      throw const InUseException(
        'This faculty still has classes. Move or delete them first.',
      );
    }
    await _faculties.doc(id).delete();
  }
}
