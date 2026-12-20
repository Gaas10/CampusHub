import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/faculty_model.dart';

/// Reads and writes the faculties collection.
class FacultyRepository {
  FacultyRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _faculties =>
      _db.collection('faculties');

  /// One faculty, or null if [id] is empty or the document does not exist.
  Future<FacultyModel?> getFaculty(String id) async {
    // doc('') is not allowed, and an empty ID means "no faculty chosen".
    if (id.isEmpty) return null;
    final doc = await _faculties.doc(id).get();
    final data = doc.data();
    if (data == null) return null;
    return FacultyModel.fromFirestore(doc.id, data);
  }
}
