import 'package:campushub/models/task_model.dart';
import 'package:campushub/repositories/task_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

// The fake database lives in memory, so these tests need no internet.

TaskModel task(
  String title,
  int day, {
  String id = '',
  String courseId = 'k1',
  String classId = 'c1',
  String createdBy = 'l1',
}) => TaskModel(
  id: id,
  courseId: courseId,
  classId: classId,
  type: TaskType.quiz,
  title: title,
  description: '',
  dueAt: DateTime(2026, 12, day, 10),
  createdBy: createdBy,
);

void main() {
  late TaskRepository repository;

  setUp(() => repository = TaskRepository(firestore: FakeFirebaseFirestore()));

  test('the three lists filter, and show the nearest due date first', () async {
    await repository.addTask(task('late', 20));
    await repository.addTask(task('early', 10));
    await repository.addTask(
      task('other', 15, courseId: 'k2', classId: 'c2', createdBy: 'l2'),
    );

    for (final stream in [
      repository.watchTasksForClass('c1'),
      repository.watchTasksForCourse('k1'),
      repository.watchTasksByLecturer('l1'),
    ]) {
      final tasks = await stream.first;
      expect(tasks.map((t) => t.title), ['early', 'late']);
      expect(tasks.first.createdAt, isNotNull);
    }
  });

  test('updateTask and deleteTask', () async {
    await repository.addTask(task('Quiz 1', 10));
    final id = (await repository.watchTasksForClass('c1').first).single.id;

    await repository.updateTask(task('Quiz 2', 11, id: id));
    final saved = (await repository.watchTasksForClass('c1').first).single;
    expect(saved.title, 'Quiz 2');
    expect(saved.dueAt, DateTime(2026, 12, 11, 10));

    await repository.deleteTask(id);
    expect(await repository.watchTasksForClass('c1').first, isEmpty);
  });
}
