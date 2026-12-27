import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/course_model.dart';
import 'in_use_exception.dart';

/// Reads and writes the courses collection.
class CourseRepository {
  CourseRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _courses =>
      _db.collection('courses');

  List<CourseModel> _toCourses(QuerySnapshot<Map<String, dynamic>> snapshot) {
    return snapshot.docs
        .map((doc) => CourseModel.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  /// All courses, ordered by code, live (for the admin).
  Stream<List<CourseModel>> watchCourses() {
    return _courses.orderBy('code').snapshots().map(_toCourses);
  }

  /// The courses of one lecturer, ordered by code, live (My Courses).
  /// Sorted in Dart, so no composite index is needed.
  Stream<List<CourseModel>> watchCoursesForLecturer(String lecturerId) {
    return _courses.where('lecturerId', isEqualTo: lecturerId).snapshots().map((
      snapshot,
    ) {
      final courses = _toCourses(snapshot);
      courses.sort((a, b) => a.code.compareTo(b.code));
      return courses;
    });
  }

  /// One course, or null if [id] is empty or the document does not exist.
  Future<CourseModel?> getCourse(String id) async {
    if (id.isEmpty) return null;
    final doc = await _courses.doc(id).get();
    final data = doc.data();
    if (data == null) return null;
    return CourseModel.fromFirestore(doc.id, data);
  }

  Future<void> addCourse(CourseModel course) async {
    await _courses.add({
      ...course.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateCourse(CourseModel course) async {
    await _courses.doc(course.id).update(course.toMap());
  }

  /// Deletes a course, but only if it has no tasks.
  Future<void> deleteCourse(String id) async {
    final tasks = await _db
        .collection('tasks')
        .where('courseId', isEqualTo: id)
        .limit(1)
        .get();
    if (tasks.docs.isNotEmpty) {
      throw const InUseException('This course still has tasks.');
    }
    await _courses.doc(id).delete();
  }
}
