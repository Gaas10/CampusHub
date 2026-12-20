import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/class_model.dart';

/// Reads and writes the classes collection.
class ClassRepository {
  ClassRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _classes =>
      _db.collection('classes');

  /// One class, or null if [id] is empty or the document does not exist.
  Future<ClassModel?> getClass(String id) async {
    // doc('') is not allowed, and an empty ID means "no class chosen".
    if (id.isEmpty) return null;
    final doc = await _classes.doc(id).get();
    final data = doc.data();
    if (data == null) return null;
    return ClassModel.fromFirestore(doc.id, data);
  }
}
