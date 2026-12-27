import 'package:campushub/models/announcement_model.dart';
import 'package:campushub/models/class_model.dart';
import 'package:campushub/models/course_model.dart';
import 'package:campushub/models/event_model.dart';
import 'package:campushub/models/faculty_model.dart';
import 'package:campushub/models/student_model.dart';
import 'package:campushub/models/task_model.dart';
import 'package:campushub/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

// Round trips: model → toMap() → fromFirestore() must give the same values.
// No Firebase connection is needed: these are plain Dart maps.

/// What Firestore sends back after a save: the saved fields plus the
/// server's createdAt.
Map<String, dynamic> savedWithCreatedAt(Map<String, dynamic> map) {
  return {...map, 'createdAt': Timestamp.fromDate(createdAt)};
}

final createdAt = DateTime(2026, 12, 1, 9, 30);
final dueAt = DateTime(2026, 12, 16, 10, 0);

void main() {
  test('toMap never contains id or createdAt', () {
    final maps = [
      const FacultyModel(id: 'f1', name: 'Computer Science').toMap(),
      const StudentModel(id: 'u1', classId: 'c1').toMap(),
      AnnouncementModel(
        id: 'a1',
        title: 'Exams',
        message: 'Timetable is out.',
        office: 'Registrar',
        isImportant: true,
        createdBy: 'admin1',
        createdAt: createdAt,
      ).toMap(),
    ];
    for (final map in maps) {
      expect(map.containsKey('id'), isFalse);
      expect(map.containsKey('createdAt'), isFalse);
    }
  });

  test('FacultyModel round trip', () {
    const faculty = FacultyModel(id: 'f1', name: 'Computer Science');
    final copy = FacultyModel.fromFirestore(
      'f1',
      savedWithCreatedAt(faculty.toMap()),
    );

    expect(copy.id, 'f1');
    expect(copy.name, 'Computer Science');
    expect(copy.createdAt, createdAt);
    expect(copy.toMap(), faculty.toMap());
  });

  test('ClassModel round trip, and a semester saved as 7.0 reads as 7', () {
    const cls = ClassModel(
      id: 'c1',
      name: 'CS-7A',
      semester: 7,
      facultyId: 'f1',
    );
    final copy = ClassModel.fromFirestore(
      'c1',
      savedWithCreatedAt(cls.toMap()),
    );

    expect(copy.name, 'CS-7A');
    expect(copy.semester, 7);
    expect(copy.facultyId, 'f1');
    expect(copy.toMap(), cls.toMap());

    final fromConsole = ClassModel.fromFirestore('c2', {'semester': 7.0});
    expect(fromConsole.semester, 7);
  });

  test('UserModel round trip', () {
    const user = UserModel(
      id: 'uid123',
      universityId: '20240153',
      fullName: 'Hodan Ali',
      email: 'hodan@campushub.test',
      role: UserRole.student,
    );
    final map = user.toMap();
    final copy = UserModel.fromFirestore('uid123', savedWithCreatedAt(map));

    expect(map['role'], 'student');
    expect(map.containsKey('password'), isFalse);
    expect(copy.id, 'uid123');
    expect(copy.fullName, 'Hodan Ali');
    expect(copy.firstName, 'Hodan');
    expect(copy.role, UserRole.student);
    expect(copy.createdAt, createdAt);
    expect(copy.toMap(), map);
  });

  test(
    'UserRole: every role survives a round trip; unknown becomes student',
    () {
      for (final role in UserRole.values) {
        expect(UserRole.fromName(role.name), role);
      }
      expect(UserRole.fromName('Admin'), UserRole.student); // wrong case
      expect(UserRole.fromName(null), UserRole.student);
      expect(UserRole.admin.label, 'Admin');
    },
  );

  test('StudentModel round trip', () {
    const student = StudentModel(id: 'uid123', classId: 'c1');
    final copy = StudentModel.fromFirestore('uid123', student.toMap());

    expect(copy.id, 'uid123');
    expect(copy.classId, 'c1');
    expect(copy.toMap(), {'classId': 'c1'});
  });

  test('CourseModel round trip', () {
    const course = CourseModel(
      id: 'k1',
      code: 'CS-341',
      name: 'Mobile Application Development',
      classId: 'c1',
      lecturerId: 'lect1',
    );
    final copy = CourseModel.fromFirestore(
      'k1',
      savedWithCreatedAt(course.toMap()),
    );

    expect(copy.code, 'CS-341');
    expect(copy.lecturerId, 'lect1');
    expect(copy.toMap(), course.toMap());
  });

  test('TaskModel round trip keeps the date and the type', () {
    final task = TaskModel(
      id: 't1',
      courseId: 'k1',
      classId: 'c1',
      type: TaskType.quiz,
      title: 'Quiz 2',
      description: 'Chapters 4 and 5.',
      dueAt: dueAt,
      createdBy: 'lect1',
    );
    final map = task.toMap();
    final copy = TaskModel.fromFirestore('t1', savedWithCreatedAt(map));

    expect(map['type'], 'quiz');
    expect(map['dueAt'], isA<Timestamp>());
    expect(copy.type, TaskType.quiz);
    expect(copy.dueAt, dueAt);
    expect(copy.classId, 'c1');
    expect(copy.toMap(), map);
    expect(TaskType.fromName('homework'), TaskType.assignment);
  });

  test('EventModel round trip, with audience class saved as "class"', () {
    final event = EventModel(
      id: 'e1',
      title: 'Flutter workshop',
      category: EventCategory.workshop,
      description: 'Bring your laptop.',
      startAt: dueAt,
      endAt: dueAt.add(const Duration(hours: 2)),
      place: 'Lab 3',
      organizer: 'CS Faculty',
      audience: EventAudience.class_,
      classId: 'c1',
      createdBy: 'admin1',
    );
    final map = event.toMap();
    final copy = EventModel.fromFirestore('e1', savedWithCreatedAt(map));

    expect(map['audience'], 'class');
    expect(map['facultyId'], isNull);
    expect(copy.audience, EventAudience.class_);
    expect(copy.classId, 'c1');
    expect(copy.facultyId, isNull);
    expect(copy.startAt, dueAt);
    expect(copy.endAt, dueAt.add(const Duration(hours: 2)));
    expect(copy.toMap(), map);
  });

  test(
    'Event enums: every value survives; unknown values get safe defaults',
    () {
      for (final audience in EventAudience.values) {
        expect(EventAudience.fromValue(audience.value), audience);
      }
      for (final category in EventCategory.values) {
        expect(EventCategory.fromName(category.name), category);
      }
      expect(EventAudience.fromValue('class_'), EventAudience.everyone);
      expect(EventCategory.fromName('party'), EventCategory.other);
      expect(EventAudience.class_.label, 'Class');
    },
  );

  test('EventModel without endAt ends when it starts', () {
    final event = EventModel.fromFirestore('e2', {
      'startAt': Timestamp.fromDate(dueAt),
    });
    expect(event.endAt, dueAt);
  });

  test('AnnouncementModel round trip', () {
    const announcement = AnnouncementModel(
      id: 'a1',
      title: 'Exam timetable',
      message: 'The final exam timetable is on the notice board.',
      office: 'Registrar',
      isImportant: true,
      createdBy: 'admin1',
    );
    final copy = AnnouncementModel.fromFirestore(
      'a1',
      savedWithCreatedAt(announcement.toMap()),
    );

    expect(copy.isImportant, isTrue);
    expect(copy.office, 'Registrar');
    expect(copy.createdAt, createdAt);
    expect(copy.toMap(), announcement.toMap());
  });

  test('A document with missing fields still reads without crashing', () {
    expect(FacultyModel.fromFirestore('x', {}).name, '');
    expect(UserModel.fromFirestore('x', {}).role, UserRole.student);
    expect(AnnouncementModel.fromFirestore('x', {}).isImportant, isFalse);
    expect(EventModel.fromFirestore('x', {}).audience, EventAudience.everyone);
  });

  test('EventModel.isFor checks the audience', () {
    EventModel event(EventAudience audience) => EventModel(
      id: 'e1',
      title: 'Workshop',
      category: EventCategory.workshop,
      description: '',
      startAt: DateTime(2026),
      endAt: DateTime(2026),
      place: 'Hall A',
      organizer: 'IT office',
      audience: audience,
      facultyId: audience == EventAudience.faculty ? 'f1' : null,
      classId: audience == EventAudience.class_ ? 'c1' : null,
      createdBy: 'admin',
    );
    bool sees(EventAudience audience, String classId, String facultyId) =>
        event(audience).isFor(classId: classId, facultyId: facultyId);

    expect(sees(EventAudience.everyone, 'c9', 'f9'), isTrue);
    expect(sees(EventAudience.faculty, 'c9', 'f1'), isTrue);
    expect(sees(EventAudience.faculty, 'c1', 'f9'), isFalse);
    expect(sees(EventAudience.class_, 'c1', 'f9'), isTrue);
    expect(sees(EventAudience.class_, 'c9', 'f1'), isFalse);
  });
}
