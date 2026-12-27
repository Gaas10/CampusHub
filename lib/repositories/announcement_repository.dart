import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/announcement_model.dart';

/// Reads and writes the announcements collection.
class AnnouncementRepository {
  AnnouncementRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _announcements =>
      _db.collection('announcements');

  /// All announcements, newest first, with the important ones on top, live.
  Stream<List<AnnouncementModel>> watchAnnouncements() {
    return _announcements
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => AnnouncementModel.fromFirestore(doc.id, doc.data()))
              .toList();
          // A stable sort keeps "newest first" inside each group.
          final important = list.where((a) => a.isImportant).toList();
          final others = list.where((a) => !a.isImportant).toList();
          return [...important, ...others];
        });
  }

  Future<void> addAnnouncement(AnnouncementModel announcement) async {
    await _announcements.add({
      ...announcement.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateAnnouncement(AnnouncementModel announcement) async {
    await _announcements.doc(announcement.id).update(announcement.toMap());
  }

  Future<void> deleteAnnouncement(String id) async {
    await _announcements.doc(id).delete();
  }
}
