import 'package:campushub/models/course_model.dart';
import 'package:campushub/repositories/course_repository.dart';
import 'package:campushub/repositories/in_use_exception.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

// The fake database lives in memory, so these tests need no internet.

CourseModel course(String code, {String id = '', String lecturer = 'l1'}) =>
    CourseModel(
      id: id,
      code: code,
      name: 'Course $code',
      classId: 'c1',
      lecturerId: lecturer,
    );

void main() {
  late FakeFirebaseFirestore db;
  late CourseRepository repository;

  setUp(() {
    db = FakeFirebaseFirestore();
    repository = CourseRepository(firestore: db);
  });

  test('watchCourses and watchCoursesForLecturer sort by code', () async {
    await repository.addCourse(course('CS-3'));
    await repository.addCourse(course('CS-2', lecturer: 'l2'));
    await repository.addCourse(course('CS-1'));

    final all = await repository.watchCourses().first;
    expect(all.map((c) => c.code), ['CS-1', 'CS-2', 'CS-3']);
    expect(all.first.createdAt, isNotNull);
    final mine = await repository.watchCoursesForLecturer('l1').first;
    expect(mine.map((c) => c.code), ['CS-1', 'CS-3']);
  });

  test('updateCourse saves, getCourse reads', () async {
    await repository.addCourse(course('CS-1'));
    final id = (await repository.watchCourses().first).single.id;

    await repository.updateCourse(course('CS-9', id: id));
    expect((await repository.getCourse(id))!.code, 'CS-9');
    expect(await repository.getCourse(''), isNull);
    expect(await repository.getCourse('missing'), isNull);
  });

  test('deleteCourse refuses while the course has tasks', () async {
    await repository.addCourse(course('CS-1'));
    final id = (await repository.watchCourses().first).single.id;
    final task = await db.collection('tasks').add({'courseId': id});

    await expectLater(
      repository.deleteCourse(id),
      throwsA(isA<InUseException>()),
    );
    expect(await repository.getCourse(id), isNotNull);

    await task.delete();
    await repository.deleteCourse(id);
    expect(await repository.getCourse(id), isNull);
  });
}
