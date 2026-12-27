# CampusHub Phase 3: Complete the Project (Brief for Claude Code)

How to use this file:

1. Save it in the project as `docs/PHASE3_BRIEF.md`, on the branch `phase2-wip`.
2. Paste the **Starter prompt** below into Claude Code, opened in the CampusHub folder.
3. Check and approve each milestone before Claude Code starts the next one.

---

## Starter prompt (paste into Claude Code)

> Read `docs/PHASE3_BRIEF.md` and `CLAUDE.md`. CampusHub Phase 2 is on the branch `phase2-wip` (last commit "Milestone 3: Faculties and Classes CRUD"). We now finish the **whole app**: every repository and every screen works with real Firestore data, for all three roles.
> Work milestone by milestone (section 9). After each milestone run `flutter analyze` and `flutter test`, run the app in Chrome, show me what changed, commit on `phase2-wip`, and wait for my OK.
> Use the exact collection names, field names and repository method names in this brief: students use the same names in their own projects.
> Keep the existing theme, widgets and the Faculties and Classes screens as the style to follow. Ask me before any command that changes the Firebase project. Never use test mode or admin keys.
> At the end, merge `phase2-wip` into `main`, tag it `v1.0`, and push only after I say so.

---

## 1. Goal

CampusHub is the university app of the course *Mobile Application Development with Flutter*. The repository https://github.com/Gaas10/CampusHub becomes the **complete, working reference project**: the lecturer shows it in class, and students compare their own apps with it.

The plan changed since Phase 2: each student now builds **their own** CampusHub project. So the repository no longer needs "Part B" starter files for students. Every starter screen is now built completely, and the "Part B / TodoView" teaching text is removed.

The code is still teaching material: simple and readable, with short comments that explain *why*. Use only what the course teaches: `StatefulWidget` + `setState`, `StreamBuilder` / `FutureBuilder`, `Navigator` with `MaterialPageRoute`. No Provider, Riverpod, Bloc, GetX or code generation.

## 2. What already exists (branch `phase2-wip`, commit 2de6fdc)

| Part | Status |
|---|---|
| Firebase connection, Splash, Login, theme (`lib/theme/app_theme.dart`) | Done |
| AuthGate: `users/{uid}` → role → `StudentShell`, `LecturerShell`, `AdminShell` | Done |
| Three shells with bottom bars, Profile with Log out | Done |
| Widgets: `LoadingView`, `ErrorView`, `EmptyView` (`state_views.dart`), `confirm_dialog.dart`, `ChipLabel`, `info_row.dart`, `role_shell.dart`; `utils/formatters.dart` | Done |
| The 8 models in `lib/models/` | Done (do not change field names) |
| Repositories: `auth`, `faculty`, `class`, `in_use_exception` | Done |
| Repositories: `user`, `student` | Only `getUser`, `watchUser`, `getStudent` |
| Faculties and Classes: list + form, add, edit, safe delete | Done: **the pattern to follow** |
| `firestore.rules` for the 8 collections | Done |
| Tests: models, formatters, widgets, shells | Done |

**Left:** 4 repositories missing, 2 incomplete, 18 screens are placeholders (`TodoView`), `main` is still at Milestone 1, and `CLAUDE.md` still describes the old Phase 1 fields (classGroup, lecturerName, faculty strings).

## 3. The database (do not change)

| Collection | Document ID | Fields |
|---|---|---|
| `faculties` | auto | `name`, `createdAt` |
| `classes` | auto | `name`, `semester` (number), `facultyId`, `createdAt` |
| `users` | **Auth UID** | `universityId`, `fullName`, `email`, `role` (`student` / `lecturer` / `admin`), `createdAt` |
| `students` | **same UID** | `classId` |
| `courses` | auto | `code`, `name`, `classId`, `lecturerId` (users UID), `createdAt` |
| `tasks` | auto | `courseId`, `classId` (copied from the course on save), `type` (`assignment` / `quiz` / `exam` / `project` / `presentation`), `title`, `description`, `dueAt`, `createdBy` (lecturer UID), `createdAt` |
| `events` | auto | `title`, `category` (`workshop` / `seminar` / `sports` / `cultural` / `exam` / `other`), `description`, `startAt`, `endAt`, `place`, `organizer`, `audience` (`everyone` / `faculty` / `class`), `facultyId?`, `classId?`, `createdBy`, `createdAt` |
| `announcements` | auto | `title`, `message`, `office`, `isImportant` (bool), `createdBy`, `createdAt` |

`createdAt` is always `FieldValue.serverTimestamp()`, added by the repository on create, never in `toMap()`.

## 4. Repositories (Milestone 4)

The students' setup guide already gives them these repositories. The repo must use **the same files, classes and method names**. The reference code is in the **Appendix**: copy it, compile it, and fix only what `flutter analyze` or the tests show (keep the method names).

| File | Methods |
|---|---|
| `user_repository.dart` | `getUser`, `watchUser`, `watchAllUsers` (by fullName), `watchLecturers` (role lecturer, sorted in Dart), `addUser` (set with the UID as ID + createdAt), `updateUser`, `deleteUser` |
| `student_repository.dart` | `getStudent`, `watchStudentsOfClass`, `saveStudent` (set), `deleteStudent` |
| `course_repository.dart` | `watchCourses`, `watchCoursesForLecturer`, `getCourse`, `addCourse`, `updateCourse`, `deleteCourse` (refuse with `InUseException` if tasks exist) |
| `task_repository.dart` | `watchTasksForClass`, `watchTasksForCourse`, `watchTasksByLecturer` (all sorted by `dueAt` in Dart), `addTask`, `updateTask`, `deleteTask` |
| `event_repository.dart` | `watchEvents` (by startAt), `watchUpcomingEvents` (startAt ≥ now), `addEvent`, `updateEvent`, `deleteEvent` |
| `announcement_repository.dart` | `watchAnnouncements` (newest first, important first), `addAnnouncement`, `updateAnnouncement`, `deleteAnnouncement` |

Rules for queries: a `where` on one field plus `orderBy` on another field needs a composite index. Avoid it: filter with `where`, then **sort in Dart** (as in the Appendix). If `firestore.indexes.json` lists indexes that are no longer needed, empty it and say so.

Also keep the Faculty and Class repositories as they are, and update the screen starter comments that mention `saveUser` to `addUser` / `updateUser`.

**Tests:** add `fake_cloud_firestore` as a dev dependency and write one test file per new repository: add, read the stream, update, delete, and the `InUseException` case for `deleteCourse`.

## 5. Screen rules (all milestones)

Follow `faculty_list_screen.dart`, `faculty_form_screen.dart`, `class_list_screen.dart` and `class_form_screen.dart` exactly:

1. Lists: `StreamBuilder` created once in `initState`; the four states with `LoadingView`, `ErrorView` (Try again), `EmptyView` (with a hint) and the data; tap a row to open the form or the details; `FloatingActionButton` (+) to add (admin and lecturer only).
2. Show **names, not IDs**: read the related collection once (e.g. `watchClasses()`) and build an `id → name` map, as `class_list_screen.dart` does for faculties.
3. Forms: one screen for add and edit (`XModel? item`); `Form` + validators; drop-downs for links; date and time pickers for timestamps; a saving spinner on the button; `Navigator.pop` after saving; errors in a SnackBar.
4. Delete: only in edit mode, from the app bar icon, with `confirm_dialog.dart`; catch `InUseException` and show its message.
5. Dates with `utils/formatters.dart`; chips with `ChipLabel`; details rows with `info_row.dart`.
6. No `cloud_firestore` import in any screen: screens call repositories only.

## 6. Admin screens (Milestones 5 and 6)

| Screen | File (`lib/screens/admin/`) | What it does |
|---|---|---|
| Course list | `course_list_screen.dart` | Code, name, class name and lecturer name per row; tap = edit; + = add |
| Course form | `course_form_screen.dart` | Code, name, class drop-down (`watchClasses`), lecturer drop-down (`watchLecturers`); delete refused if the course has tasks |
| People | `user_list_screen.dart` | All users (`watchAllUsers`), grouped or filtered by role with chips (All · Students · Lecturers · Admins); shows name, university ID, role chip |
| User form | `user_form_screen.dart` | **Add:** UID (pasted from Authentication › Users, with a short help text), university ID, full name, email, role; if role is student, a class drop-down and `saveStudent(StudentModel(id: uid, classId: ...))`. **Edit:** UID read-only. **Delete:** deletes `users/{uid}` (and `students/{uid}`); explain in a comment and in the dialog that the login account stays in Authentication |
| Event list | `event_list_screen.dart` | `watchEvents()`, next first; category chip, date and place |
| Event form | `event_form_screen.dart` | Title, category, description, start and end (date + time pickers, end after start), place, organizer, audience; faculty drop-down only for `faculty`, class drop-down only for `class`; the other ID saved as null; `createdBy` = current UID |
| Announcement list | `announcement_list_screen.dart` | Important first, then newest; "Important" chip |
| Announcement form | `announcement_form_screen.dart` | Title, message, office, Important switch; `createdBy` = current UID |

## 7. Lecturer screens (Milestone 7)

| Screen | File (`lib/screens/lecturer/`) | What it does |
|---|---|---|
| My Courses | `my_courses_screen.dart` | `watchCoursesForLecturer(uid)`; code, name, class name; tap opens Course Tasks |
| Course Tasks | `course_tasks_screen.dart` | `watchTasksForCourse(courseId)`; type chip, title, due date; overdue in red; + adds a task; tap = edit |
| Task form | `task_form_screen.dart` | Title, type drop-down, description, due date + time; `courseId` and **`classId` copied from the course**, `createdBy` = current UID; delete with confirm |
| All my tasks | `lecturer_tasks_screen.dart` | The Tasks tab: `watchTasksByLecturer(uid)`, next first, with the course code |

## 8. Student screens (Milestone 8)

The student's class comes from `StudentRepository().getStudent(uid)` → `classId`, and the faculty from the class → `facultyId`. If the student has no `students` document, show a friendly message ("Your class is not set yet. Ask the admin.").

| Screen | File (`lib/screens/student/`) | What it does |
|---|---|---|
| Home | `home_screen.dart` | Greeting with the first name; the next 3 tasks of my class; the next 2 events for me; the latest important announcement |
| Tasks | `tasks_screen.dart` | `watchTasksForClass(classId)`; filter chips All · Upcoming · Overdue; course code, type chip, due date |
| Task details | `task_details_screen.dart` | Title, course name, type, due date with "in 3 days" or "overdue", description |
| Events | `events_screen.dart` | `watchUpcomingEvents()`, then keep only events where audience is `everyone`, or `faculty` with my facultyId, or `class` with my classId (filter in Dart) |
| Event details | `event_details_screen.dart` | All event fields, with start and end dates and times |
| News | `news_screen.dart` | `watchAnnouncements()`; important first; office and date |

## 9. Milestones (one at a time; wait for my OK after each)

4. **Repositories.** The 6 repository files from the Appendix, `fake_cloud_firestore` tests. *Done when:* analyze is clean and all tests pass.
5. **Admin: Courses and People.** *Done when:* as Amina (admin) I add a course with a class and a lecturer, add a lecturer profile and a student profile with a class, edit and delete them, and deleting a course with tasks shows the message.
6. **Admin: Events and News.** *Done when:* I add an event for each audience type and an important announcement, and edit and delete them.
7. **Lecturer.** *Done when:* as the lecturer I see only my courses, add, edit and delete tasks, and the Tasks tab lists all my tasks. A task saved by the lecturer has `classId` and `createdBy` set (check in the console).
8. **Student.** *Done when:* as the student I see my class's tasks, only the events for everyone, my faculty or my class, the news, and Home shows the summary.
9. **Clean-up and release.**
   - Delete `widgets/todo_view.dart` and every "PART B" comment; keep short *why* comments.
   - Update `CLAUDE.md` to the real design: the 8 collections, folders, repositories, screens, and the test accounts below.
   - Update `README.md`: what CampusHub is, screenshots list, how to run it with your own Firebase project (`flutterfire configure`, rules, first admin).
   - Update `docs/PROJECT_REPORT.md` to the final state.
   - Final run through every tab for all three roles; list anything unfinished.
   - After my OK: merge `phase2-wip` into `main`, tag `v1.0`, push both.

## 10. Test accounts on `campushub-eca31` (check only; I create them in the console)

| Name | Email | Role | Notes |
|---|---|---|---|
| Amina Yusuf | amina@campushub.test | admin | exists (users document with role admin) |
| a lecturer | e.g. ibrahim@campushub.test | lecturer | I add the Auth account; the profile is added from the People screen |
| a student | e.g. hodan@campushub.test | student | same; the People form also saves `students/{uid}` with the class |

If an account is missing when you need it, stop and tell me exactly what to create. Do not change the Firebase project from the CLI.

The `tasks` collection may still hold two old test documents (with a field `lecture`). They are not in the new design: tell me, and I will delete them in the console.

## 11. Final report

At the end, print: the files added and changed per milestone, the test results, and any known limits (for example: deleting a user profile does not delete the Authentication account).

---

## Appendix: reference repository code

These are the repository files from the students' setup guide (CampusHub - Setup Guide Code.zip). They were written without a Flutter compiler: compile them, fix any error without renaming methods, and keep the comments.

### `lib/repositories/user_repository.dart`

```dart
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

/// Reads and writes the users collection (one document per login account).
///
/// The document ID is the Firebase Authentication UID, so the profile of the
/// signed-in user is simply users/{currentUser.uid}.
class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  /// The profile of [uid], or null when the account has no users document
  /// yet (the AuthGate then shows "Your account has no profile yet").
  Future<UserModel?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    final data = doc.data();
    if (data == null) return null;
    return UserModel.fromFirestore(doc.id, data);
  }

  /// The same profile, live: it emits again whenever the document changes.
  Stream<UserModel?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      final data = doc.data();
      return data == null ? null : UserModel.fromFirestore(doc.id, data);
    });
  }

  /// All users, A → Z by full name, live (for the admin's People screen).
  Stream<List<UserModel>> watchAllUsers() {
    return _users
        .orderBy('fullName')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => UserModel.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  /// Only the lecturers, A → Z (for the lecturer drop-down of a course).
  ///
  /// We filter by role in Firestore and sort here in Dart: where() plus
  /// orderBy() on two different fields would need a composite index.
  Stream<List<UserModel>> watchLecturers() {
    return _users
        .where('role', isEqualTo: UserRole.lecturer.name)
        .snapshots()
        .map((snapshot) {
          final lecturers = snapshot.docs
              .map((doc) => UserModel.fromFirestore(doc.id, doc.data()))
              .toList();
          lecturers.sort((a, b) => a.fullName.compareTo(b.fullName));
          return lecturers;
        });
  }

  /// Creates the profile of an account that already exists in
  /// Authentication. [user.id] must be that account's UID, so we use set()
  /// with our own document ID instead of add().
  Future<void> addUser(UserModel user) async {
    await _users.doc(user.id).set({
      ...user.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Saves the changed fields of an existing profile.
  Future<void> updateUser(UserModel user) async {
    await _users.doc(user.id).update(user.toMap());
  }

  /// Deletes the profile only. The login account stays in Authentication:
  /// the person can still sign in, but the AuthGate shows "no profile".
  Future<void> deleteUser(String uid) async {
    await _users.doc(uid).delete();
  }
}
```

### `lib/repositories/student_repository.dart`

```dart
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/student_model.dart';

/// Reads and writes the students collection: students/{uid} holds the class
/// of the student whose users document has the same UID.
class StudentRepository {
  StudentRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _students =>
      _db.collection('students');

  /// The student record of [uid], or null if there is none yet.
  Future<StudentModel?> getStudent(String uid) async {
    final doc = await _students.doc(uid).get();
    final data = doc.data();
    if (data == null) return null;
    return StudentModel.fromFirestore(doc.id, data);
  }

  /// All students of one class, live (for example to count them).
  Stream<List<StudentModel>> watchStudentsOfClass(String classId) {
    return _students
        .where('classId', isEqualTo: classId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => StudentModel.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  /// Creates or replaces the student record. The document ID is the
  /// student's UID, so set() works for both add and update.
  Future<void> saveStudent(StudentModel student) async {
    await _students.doc(student.id).set(student.toMap());
  }

  Future<void> deleteStudent(String uid) async {
    await _students.doc(uid).delete();
  }
}
```

### `lib/repositories/course_repository.dart`

```dart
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
    return _courses
        .where('lecturerId', isEqualTo: lecturerId)
        .snapshots()
        .map((snapshot) {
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
```

### `lib/repositories/task_repository.dart`

```dart
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task_model.dart';

/// Reads and writes the tasks collection.
///
/// Each list filters with where() and is sorted by due date here in Dart,
/// so these queries work without creating composite indexes.
class TaskRepository {
  TaskRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _tasks =>
      _db.collection('tasks');

  /// Turns a query result into tasks, nearest due date first.
  List<TaskModel> _toTasks(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final tasks = snapshot.docs
        .map((doc) => TaskModel.fromFirestore(doc.id, doc.data()))
        .toList();
    tasks.sort((a, b) => a.dueAt.compareTo(b.dueAt));
    return tasks;
  }

  /// The tasks of one class, live (the student's Tasks screen).
  Stream<List<TaskModel>> watchTasksForClass(String classId) {
    return _tasks
        .where('classId', isEqualTo: classId)
        .snapshots()
        .map(_toTasks);
  }

  /// The tasks of one course, live (the lecturer's Course Tasks screen).
  Stream<List<TaskModel>> watchTasksForCourse(String courseId) {
    return _tasks
        .where('courseId', isEqualTo: courseId)
        .snapshots()
        .map(_toTasks);
  }

  /// Every task one lecturer created, live (the lecturer's Tasks tab).
  Stream<List<TaskModel>> watchTasksByLecturer(String lecturerId) {
    return _tasks
        .where('createdBy', isEqualTo: lecturerId)
        .snapshots()
        .map(_toTasks);
  }

  /// Creates a task. Before calling this, the screen sets courseId and
  /// classId from the course, and createdBy to the lecturer's UID
  /// (the rules refuse a task created in someone else's name).
  Future<void> addTask(TaskModel task) async {
    await _tasks.add({
      ...task.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateTask(TaskModel task) async {
    await _tasks.doc(task.id).update(task.toMap());
  }

  Future<void> deleteTask(String id) async {
    await _tasks.doc(id).delete();
  }
}
```

### `lib/repositories/event_repository.dart`

```dart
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
```

### `lib/repositories/announcement_repository.dart`

```dart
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
```
