import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/event_model.dart';

/// Reads and writes the events collection.
class EventRepository {
  EventRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _events =>
      _db.collection('events');

  List<EventModel> _toEvents(QuerySnapshot<Map<String, dynamic>> snapshot) {
    return snapshot.docs
        .map((doc) => EventModel.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  /// All events, soonest first, live (the admin's list).
  Stream<List<EventModel>> watchEvents() {
    return _events.orderBy('startAt').snapshots().map(_toEvents);
  }

  /// Events that have not started yet, soonest first, live.
  ///
  /// The screen then keeps only the events for this student: audience
  /// everyone, or their faculty, or their class.
  Stream<List<EventModel>> watchUpcomingEvents() {
    return _events
        .where('startAt', isGreaterThanOrEqualTo: Timestamp.now())
        .orderBy('startAt')
        .snapshots()
        .map(_toEvents);
  }

  Future<void> addEvent(EventModel event) async {
    await _events.add({
      ...event.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateEvent(EventModel event) async {
    await _events.doc(event.id).update(event.toMap());
  }

  Future<void> deleteEvent(String id) async {
    await _events.doc(id).delete();
  }
}
