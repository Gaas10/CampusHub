import 'package:campushub/models/announcement_model.dart';
import 'package:campushub/repositories/announcement_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

// The fake database lives in memory, so these tests need no internet.

AnnouncementModel news(
  String title, {
  String id = '',
  bool important = false,
}) => AnnouncementModel(
  id: id,
  title: title,
  message: 'Message',
  office: 'Registrar',
  isImportant: important,
  createdBy: 'admin',
);

void main() {
  late FakeFirebaseFirestore db;
  late AnnouncementRepository repository;

  setUp(() {
    db = FakeFirebaseFirestore();
    repository = AnnouncementRepository(firestore: db);
  });

  test('important first, then newest first', () async {
    // Saved directly, so each one can have its own fixed date.
    Future<void> save(String title, int day, {bool important = false}) =>
        db.collection('announcements').add({
          ...news(title, important: important).toMap(),
          'createdAt': Timestamp.fromDate(DateTime(2026, 12, day)),
        });
    await save('old', 1);
    await save('old important', 2, important: true);
    await save('new', 3);
    await save('new important', 4, important: true);

    final list = await repository.watchAnnouncements().first;
    expect(list.map((a) => a.title), [
      'new important',
      'old important',
      'new',
      'old',
    ]);
  });

  test('add, update and delete', () async {
    await repository.addAnnouncement(news('Exams'));
    final added = (await repository.watchAnnouncements().first).single;
    expect(added.createdAt, isNotNull);

    await repository.updateAnnouncement(
      news('Exam timetable', id: added.id, important: true),
    );
    final saved = (await repository.watchAnnouncements().first).single;
    expect(saved.title, 'Exam timetable');
    expect(saved.isImportant, isTrue);

    await repository.deleteAnnouncement(added.id);
    expect(await repository.watchAnnouncements().first, isEmpty);
  });
}
