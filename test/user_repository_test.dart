import 'package:campushub/models/user_model.dart';
import 'package:campushub/repositories/user_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

// The fake database lives in memory, so these tests need no internet.

UserModel person(String id, String name, UserRole role) => UserModel(
  id: id,
  universityId: 'U-$id',
  fullName: name,
  email: '$id@campushub.test',
  role: role,
);

void main() {
  late FakeFirebaseFirestore db;
  late UserRepository repository;

  setUp(() {
    db = FakeFirebaseFirestore();
    repository = UserRepository(firestore: db);
  });

  test('addUser uses the UID as document ID and sets createdAt', () async {
    await repository.addUser(person('uid-1', 'Hodan Ali', UserRole.student));

    final doc = await db.collection('users').doc('uid-1').get();
    expect(doc.data()!['role'], 'student');
    expect(doc.data()!['createdAt'], isNotNull);
    expect((await repository.getUser('uid-1'))!.fullName, 'Hodan Ali');
    expect(await repository.getUser('nobody'), isNull);
  });

  test('watchAllUsers sorts by name, watchLecturers keeps lecturers', () async {
    await repository.addUser(person('1', 'Zahra', UserRole.lecturer));
    await repository.addUser(person('2', 'Hodan', UserRole.student));
    await repository.addUser(person('3', 'Ahmed', UserRole.lecturer));

    final all = await repository.watchAllUsers().first;
    expect(all.map((u) => u.fullName), ['Ahmed', 'Hodan', 'Zahra']);
    final lecturers = await repository.watchLecturers().first;
    expect(lecturers.map((u) => u.fullName), ['Ahmed', 'Zahra']);
  });

  test('updateUser keeps createdAt, deleteUser removes the profile', () async {
    await repository.addUser(person('1', 'Hodan', UserRole.student));
    await repository.updateUser(person('1', 'Hodan Ali', UserRole.student));

    final user = await repository.watchUser('1').first;
    expect(user!.fullName, 'Hodan Ali');
    expect(user.createdAt, isNotNull);

    await repository.deleteUser('1');
    expect(await repository.getUser('1'), isNull);
  });
}
