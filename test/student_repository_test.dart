import 'package:campushub/models/student_model.dart';
import 'package:campushub/repositories/student_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

// The fake database lives in memory, so these tests need no internet.

void main() {
  late StudentRepository repository;

  setUp(() {
    repository = StudentRepository(firestore: FakeFirebaseFirestore());
  });

  test('saveStudent adds, then replaces, the same document', () async {
    await repository.saveStudent(const StudentModel(id: 'a', classId: 'c1'));
    expect((await repository.getStudent('a'))!.classId, 'c1');

    await repository.saveStudent(const StudentModel(id: 'a', classId: 'c2'));
    expect((await repository.getStudent('a'))!.classId, 'c2');
  });

  test('watchStudentsOfClass returns only that class', () async {
    await repository.saveStudent(const StudentModel(id: 'a', classId: 'c1'));
    await repository.saveStudent(const StudentModel(id: 'b', classId: 'c2'));

    final students = await repository.watchStudentsOfClass('c1').first;
    expect(students.map((s) => s.id), ['a']);
  });

  test('deleteStudent removes the record', () async {
    await repository.saveStudent(const StudentModel(id: 'a', classId: 'c1'));
    await repository.deleteStudent('a');
    expect(await repository.getStudent('a'), isNull);
  });
}
