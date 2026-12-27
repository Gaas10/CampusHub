import 'package:campushub/models/event_model.dart';
import 'package:campushub/repositories/event_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

// The fake database lives in memory, so these tests need no internet.

EventModel event(String title, DateTime startAt, {String id = ''}) =>
    EventModel(
      id: id,
      title: title,
      category: EventCategory.workshop,
      description: '',
      startAt: startAt,
      endAt: startAt.add(const Duration(hours: 2)),
      place: 'Hall A',
      organizer: 'IT office',
      audience: EventAudience.everyone,
      createdBy: 'admin',
    );

void main() {
  late EventRepository repository;
  final now = DateTime.now();
  final yesterday = now.subtract(const Duration(days: 1));
  final tomorrow = now.add(const Duration(days: 1));
  final nextWeek = now.add(const Duration(days: 7));

  setUp(() => repository = EventRepository(firestore: FakeFirebaseFirestore()));

  test('watchEvents shows all, watchUpcomingEvents hides past ones', () async {
    await repository.addEvent(event('next week', nextWeek));
    await repository.addEvent(event('yesterday', yesterday));
    await repository.addEvent(event('tomorrow', tomorrow));

    final all = await repository.watchEvents().first;
    expect(all.map((e) => e.title), ['yesterday', 'tomorrow', 'next week']);
    expect(all.first.createdAt, isNotNull);
    final upcoming = await repository.watchUpcomingEvents().first;
    expect(upcoming.map((e) => e.title), ['tomorrow', 'next week']);
  });

  test('updateEvent and deleteEvent', () async {
    await repository.addEvent(event('Workshop', tomorrow));
    final id = (await repository.watchEvents().first).single.id;

    await repository.updateEvent(event('Flutter workshop', nextWeek, id: id));
    expect(
      (await repository.watchEvents().first).single.title,
      'Flutter workshop',
    );

    await repository.deleteEvent(id);
    expect(await repository.watchEvents().first, isEmpty);
  });
}
