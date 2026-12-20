# CampusHub Phase 2 — Build Brief for Claude Code

How to use this file:

1. Save it in the project as `docs/PHASE2_BRIEF.md`.
2. Paste the **Starter prompt** below into Claude Code, opened in the CampusHub folder.
3. Approve each milestone when Claude Code shows you the result.

---

## Starter prompt (paste into Claude Code)

> Read `docs/PHASE2_BRIEF.md` and `CLAUDE.md`. We are building **Phase 2** of CampusHub: the shared class project that every student will clone tomorrow.
> Follow the brief exactly: the 8 collections, the model and repository names, the folder structure, the screens, what is **Part A (fully built)** and what is **Part B (starter files only)**.
> Work milestone by milestone (section 12). After each milestone run `flutter analyze` and `flutter test`, run the app in Chrome, show me what changed, and wait for my OK.
> Keep the existing theme, logo, Splash and Login design. Ask me before any command that changes the Firebase project (for example `firebase deploy`). Do not use Firestore test mode and never add service-account or admin keys.
> At the end, update `CLAUDE.md` to this new design, then commit and push to `main` only after I say so.

---

## 1. Goal of Phase 2

CampusHub is the university app of the course *Mobile Application Development with Flutter*. Phase 1 (done) connected the Flutter project to Firebase and made a real login screen.

Phase 2 produces **one shared project** for the whole class:

- **Part A (built by us, complete and working):** login with role routing, all 8 models, the three role shells with their bottom bars, the Profile screen, and full CRUD for **Faculties** and **Classes** as the worked example.
- **Part B (left for the students):** every other screen and repository exists as a **starter file** that compiles, opens from the navigation, and says what to build. Students finish them alone.

Each student will clone the repository, connect it to **their own** Firebase project with `flutterfire configure`, and run it. So the code must not depend on any data that only exists in our Firebase project.

The code is teaching material: simple, readable, well named, short comments that explain *why*. Use only what the course has taught: `StatefulWidget` + `setState`, `StreamBuilder` / `FutureBuilder`, `Navigator` with `MaterialPageRoute`. No Provider, Riverpod, Bloc or routing packages. Packages stay as they are: `firebase_core`, `firebase_auth`, `cloud_firestore`, `intl`, `google_fonts`.

---

## 2. The database: 8 collections

This design comes from the students' own database diagram (faculties, classes, students, users, courses, tasks, events, announcements). Field names in Firestore are camelCase. IDs are Firestore document IDs (strings). A "foreign key" is a string field that holds another document's ID.

| Collection | Document ID | Fields (type) |
|---|---|---|
| `faculties` | auto | `name` (string), `createdAt` (timestamp, server) |
| `classes` | auto | `name` (string, e.g. "CS-7A"), `semester` (number), `facultyId` (string → faculties), `createdAt` |
| `users` | **Auth UID** | `universityId` (string), `fullName` (string), `email` (string), `role` (string: `student` / `lecturer` / `admin`), `createdAt` |
| `students` | **same UID as the user** | `classId` (string → classes) |
| `courses` | auto | `code` (string, e.g. "CS-341"), `name` (string), `classId` (string → classes), `lecturerId` (string → users UID), `createdAt` |
| `tasks` | auto | `courseId` (string → courses), `classId` (string, **copied from the course** when the task is saved), `type` (string: `assignment` / `quiz` / `exam` / `project` / `presentation`), `title`, `description`, `dueAt` (timestamp), `createdBy` (UID), `createdAt` |
| `events` | auto | `title`, `category` (string: `workshop` / `seminar` / `sports` / `cultural` / `exam` / `other`), `description`, `startAt` (timestamp), `endAt` (timestamp), `place`, `organizer`, `audience` (string: `everyone` / `faculty` / `class`), `facultyId` (string or null), `classId` (string or null), `createdBy`, `createdAt` |
| `announcements` | auto | `title`, `message`, `office` (string, e.g. "Registrar"), `isImportant` (bool), `createdBy`, `createdAt` |

Notes to keep in comments where they matter:

- **No password field** in `users`: Firebase Authentication stores the password.
- `students/{uid}` uses the same ID as `users/{uid}`, so the 1 : 1 link needs no extra field.
- `tasks.classId` is the one copied field: Firestore cannot filter tasks by a field of their course, and the student's Tasks screen needs `where('classId', isEqualTo: myClassId)`.
- The diagram's `event_date + start_time + end_time` become two timestamps, `startAt` and `endAt`.
- Lecturers have no own collection: a lecturer is a `users` document with `role: lecturer`.

---

## 3. Models (`lib/models/`)

One table = one model class. Every model class name ends with `Model` (this avoids `class`, a Dart keyword, and `User`, a Firebase Auth class).

| File | Class | Enums in the same file |
|---|---|---|
| `faculty_model.dart` | `FacultyModel` | — |
| `class_model.dart` | `ClassModel` | — |
| `user_model.dart` | `UserModel` | `UserRole { student, lecturer, admin }` |
| `student_model.dart` | `StudentModel` | — |
| `course_model.dart` | `CourseModel` | — |
| `task_model.dart` | `TaskModel` | `TaskType { assignment, quiz, exam, project, presentation }` |
| `event_model.dart` | `EventModel` | `EventCategory`, `EventAudience { everyone, faculty, class_ }` with a `label` getter |
| `announcement_model.dart` | `AnnouncementModel` | — |

Every model:

- has `final String id;` plus its fields, all `final`, with a `const` constructor;
- has `factory XModel.fromFirestore(String id, Map<String, dynamic> data)` and `Map<String, dynamic> toMap()`;
- converts `Timestamp` ↔ `DateTime`, and enums with `.name` / `values.byName()` (fall back to a safe default for unknown values);
- does **not** put `id` or `createdAt` in `toMap()` (the repository adds `createdAt` with `FieldValue.serverTimestamp()` on create).

All 8 models are **Part A**: write them completely, with a short comment at the top that names the collection and its fields.

---

## 4. Repositories (`lib/repositories/`)

A repository is the only class that talks to Firebase for one collection. Screens call repositories; screens never import `cloud_firestore` themselves. Move the existing `lib/data/auth_repository.dart` here and delete the empty `lib/data/` folder.

| File | Class | Part A (write fully) | Part B (method stubs) |
|---|---|---|---|
| `auth_repository.dart` | `AuthRepository` | signIn, signOut, authStateChanges, currentUser, friendly errors (keep the existing code) | — |
| `user_repository.dart` | `UserRepository` | `Future<UserModel?> getUser(uid)`, `Stream<UserModel?> watchUser(uid)` | `watchAllUsers()`, `saveUser(UserModel)` (set with the UID as ID), `watchLecturers()` |
| `student_repository.dart` | `StudentRepository` | `Future<StudentModel?> getStudent(uid)` | `saveStudent(StudentModel)` |
| `faculty_repository.dart` | `FacultyRepository` | `watchFaculties()` (ordered by name), `getFaculty(id)`, `addFaculty`, `updateFaculty`, `deleteFaculty` (see 4.1) | — |
| `class_repository.dart` | `ClassRepository` | `watchClasses()` (ordered by name), `getClass(id)`, `addClass`, `updateClass`, `deleteClass` (see 4.1) | — |
| `course_repository.dart` | `CourseRepository` | — | `watchCourses()`, `watchCoursesForLecturer(uid)`, `getCourse(id)`, `addCourse`, `updateCourse`, `deleteCourse` |
| `task_repository.dart` | `TaskRepository` | — | `watchTasksForClass(classId)`, `watchTasksForCourse(courseId)`, `addTask`, `updateTask`, `deleteTask` |
| `event_repository.dart` | `EventRepository` | — | `watchUpcomingEvents()`, `addEvent`, `updateEvent`, `deleteEvent` |
| `announcement_repository.dart` | `AnnouncementRepository` | — | `watchAnnouncements()` (newest first), `addAnnouncement`, `updateAnnouncement`, `deleteAnnouncement` |

**Part B stubs** compile but are not implemented. Each stub has a comment block that says what the method must do, the Firestore call to use, and which Part A method to copy, then:

```dart
throw UnimplementedError('Part B · Task 1: write addCourse()');
```

### 4.1 Safe delete (Part A teaching point)

Firestore does not check foreign keys. So before deleting, the repository checks for documents that still point to it, and the screen shows a clear message instead of deleting:

- `deleteFaculty(id)`: refuse if any `classes` document has `facultyId == id` → "This faculty still has classes. Move or delete them first."
- `deleteClass(id)`: refuse if any `students` or `courses` document has `classId == id` → "This class still has students or courses."

Use `.where(...).limit(1).get()`. Throw a small custom exception (for example `InUseException`) that the screen turns into a SnackBar.

---

## 5. Navigation and screens

Design: keep `CLAUDE.md` §4 (warm white page, ink colour, white rounded cards, Inter, no coloured app bars on main tab screens). Main tab screens show a **large title** in the body. Form and detail screens use a plain white `AppBar` with a back arrow, the title, and a delete icon (with a tooltip) when editing. Lists add items with a `FloatingActionButton` (+). Log out is on the Profile screen. **No drawer.** Under 600 px use `NavigationBar` at the bottom; at 600 px and wider use `NavigationRail` (one shared `RoleShell` widget does both).

Every list has four states: loading, error (with **Try again**), empty (with a hint), data.

### 5.1 Start and login (Part A)

| Screen | File | What it does |
|---|---|---|
| Splash | `screens/auth/splash_screen.dart` | Keep the design. After the short animation it opens the **AuthGate** (not Login). |
| Login | `screens/auth/login_screen.dart` | Keep the design and errors. After a successful sign-in do nothing else: the AuthGate reacts to the auth state. |
| AuthGate | `screens/auth/auth_gate.dart` | `StreamBuilder` on `authStateChanges()`. No user → Login. User → `UserRepository.getUser(uid)` → exhaustive `switch` on `role` → `StudentShell`, `LecturerShell` or `AdminShell`. No `users` document → a friendly message ("Your account has no profile yet. Ask the admin.") with a **Log out** button. |

### 5.2 Shared

| Screen | File | Part | What it does |
|---|---|---|---|
| Profile | `screens/common/profile_screen.dart` | A | `CircleAvatar` with the first letter, full name, a role chip, info rows (University ID, email, role). For a **student** it also reads `students/{uid}`, then the class, then the faculty, and shows Class, Semester and Faculty (this shows students how to follow IDs). Outlined **Log out** button. |
| Part B card | `widgets/todo_view.dart` | A | The view every starter screen shows: a dashed card with "Part B · Task N", the screen name, and "Open `lib/screens/...` and build this screen." |

### 5.3 Admin — bottom bar: **Academic · People · Events · News · Profile**

| # | Screen | File (`lib/screens/admin/`) | Part |
|---|---|---|---|
| 1 | Admin shell | `admin_shell.dart` | A |
| 2 | Academic hub: three cards Faculties, Classes, Courses (no counts needed) | `academic_screen.dart` | A |
| 3 | Faculty list (live, ordered by name; tap = edit; + = add) | `faculty_list_screen.dart` | **A** |
| 4 | Faculty form (add and edit in one screen; delete in edit mode with a confirm dialog and the safe-delete message) | `faculty_form_screen.dart` | **A** |
| 5 | Class list (shows name, semester and the **faculty name**; read the faculties once with `watchFaculties()` and build an id → name map) | `class_list_screen.dart` | **A** |
| 6 | Class form (name, semester as a number, faculty **drop-down** from the faculties collection; validation; delete with confirm) | `class_form_screen.dart` | **A** |
| 7 | Course list | `course_list_screen.dart` | B · Task 1 |
| 8 | Course form (code, name, class drop-down, lecturer drop-down) | `course_form_screen.dart` | B · Task 1 |
| 9 | People: list of users by role | `user_list_screen.dart` | B · Task 2 |
| 10 | User form: UID (pasted from Firebase Authentication when adding), university ID, full name, email, role; for role student also the class (saves `students/{uid}` too) | `user_form_screen.dart` | B · Task 2 |
| 11 | Event list | `event_list_screen.dart` | B · Task 4 |
| 12 | Event form (category, start and end date-time pickers, place, organizer; faculty drop-down only for audience faculty, class drop-down only for audience class) | `event_form_screen.dart` | B · Task 4 |
| 13 | Announcement list (important first) | `announcement_list_screen.dart` | B · Task 4 |
| 14 | Announcement form (title, message, office, Important switch) | `announcement_form_screen.dart` | B · Task 4 |

The **News** tab opens the announcement list; **Events** opens the event list; **People** opens the user list.

### 5.4 Lecturer — bottom bar: **My Courses · Tasks · Profile**

| # | Screen | File (`lib/screens/lecturer/`) | Part |
|---|---|---|---|
| 1 | Lecturer shell | `lecturer_shell.dart` | A |
| 2 | My Courses (courses where `lecturerId == uid`) | `my_courses_screen.dart` | B · Task 3 |
| 3 | Course Tasks (tasks of one course; + to add; tap to edit) | `course_tasks_screen.dart` | B · Task 3 |
| 4 | Task form (title, type drop-down, description, due date and time; `courseId` and `classId` come from the opened course; delete with confirm) | `task_form_screen.dart` | B · Task 3 |
| 5 | All my tasks (the Tasks tab: tasks created by me, next first) | `lecturer_tasks_screen.dart` | B · Task 3 |

### 5.5 Student — bottom bar: **Home · Tasks · Events · News · Profile**

| # | Screen | File (`lib/screens/student/`) | Part |
|---|---|---|---|
| 1 | Student shell | `student_shell.dart` | A |
| 2 | Home (greeting, next 3 tasks, next 2 events, latest important announcement) | `home_screen.dart` | B · Task 5 |
| 3 | Tasks (live, `classId == my class`, ordered by `dueAt`) | `tasks_screen.dart` | B · Task 5 |
| 4 | Task details | `task_details_screen.dart` | B · Task 5 |
| 5 | Events (upcoming; for everyone, my faculty or my class) | `events_screen.dart` | B · Task 5 |
| 6 | Event details | `event_details_screen.dart` | B · Task 5 |
| 7 | News (announcements, important first) | `news_screen.dart` | B · Task 5 |

Comment in each Task 5 starter: "You designed this screen in your own project with demo data. Bring your design here and replace the demo list with the repository stream."

### 5.6 Starter file format (every Part B screen)

```dart
// lib/screens/admin/course_list_screen.dart
// PART B · TASK 1 (your task) — Courses: the list
//
// What this screen must do:
//   1. Listen to CourseRepository().watchCourses() with a StreamBuilder.
//   2. Show loading, error (Try again), empty and data states.
//   3. Each row: code, name, class name, lecturer name. Tap opens CourseFormScreen(course: ...).
//   4. A FloatingActionButton (+) opens CourseFormScreen() to add.
//
// Example to follow: lib/screens/admin/class_list_screen.dart (Part A)
```

followed by a small `StatelessWidget` (or `StatefulWidget` where the screen will need state) whose `build` returns a `Scaffold` with the screen title and `TodoView(task: 1, ...)`. Constructor parameters must already match how other screens will open it (for example `CourseFormScreen({super.key, this.course})`), so students do not need to change the navigation.

---

## 6. Widgets, theme and utils

- `lib/theme/app_theme.dart`: keep. Add only what new widgets need, as tokens.
- `lib/widgets/`: keep `app_logo.dart`. Add `role_shell.dart` (bottom bar / rail), `state_views.dart` (`LoadingView`, `ErrorView` with retry, `EmptyView`), `todo_view.dart`, `info_row.dart`, `confirm_dialog.dart` (`Future<bool> confirmDelete(context, what)`), and `chip_label.dart` if needed.
- `lib/utils/formatters.dart`: friendly dates with `intl` ("Today", "Tomorrow", "In 5 days", "Tue, 16 Dec 2026 · 10:00").

---

## 7. Folder structure (final)

```
lib/
  main.dart                 Firebase init + runApp only (unchanged)
  app.dart                  MaterialApp, theme, home: SplashScreen
  firebase_options.dart     generated by FlutterFire; each student regenerates it
  theme/app_theme.dart
  models/                   8 model files (section 3)
  repositories/             9 repository files (section 4)
  utils/formatters.dart
  widgets/                  app_logo, role_shell, state_views, todo_view, info_row, confirm_dialog
  screens/
    auth/                   splash_screen, login_screen, auth_gate
    common/                 profile_screen
    admin/                  admin_shell, academic_screen, faculty_*, class_*, course_*, user_*, event_*, announcement_*
    lecturer/               lecturer_shell, my_courses_screen, course_tasks_screen, task_form_screen, lecturer_tasks_screen
    student/                student_shell, home_screen, tasks_screen, task_details_screen, events_screen,
                            event_details_screen, news_screen
firestore.rules
firestore.indexes.json
docs/STUDENT_SETUP.md       new (section 10)
```

---

## 8. Security rules (`firestore.rules`)

Rewrite for the 8 collections. Keep it readable, with one comment per collection.

- Helpers: `signedIn()`, `role()` (reads `users/$(request.auth.uid).role`), `isAdmin()`, `isLecturer()`.
- `faculties`, `classes`, `courses`, `events`, `announcements`: read if signed in; write if admin.
- `users/{uid}`: read if it is your own document or you are an admin; write if admin.
- `students/{uid}`: read if your own, or admin, or lecturer; write if admin.
- `tasks`: read if signed in; create if lecturer and `request.resource.data.createdBy == request.auth.uid`; update and delete if lecturer and `resource.data.createdBy == request.auth.uid`.
- Everything else is denied.

Also add a `firestore` section to `firebase.json` that points to `firestore.rules` and `firestore.indexes.json`. Do **not** deploy: students paste the rules in the console.

## 9. Indexes (`firestore.indexes.json`)

Composite indexes the Part B queries will need (create them now so students meet fewer index errors):

1. `tasks`: `classId` ASC, `dueAt` ASC
2. `tasks`: `courseId` ASC, `dueAt` ASC
3. `tasks`: `createdBy` ASC, `dueAt` ASC
4. `courses`: `lecturerId` ASC, `code` ASC

Explain in `docs/STUDENT_SETUP.md` that if Firestore still asks for an index, the error message contains a link that creates it.

---

## 10. `docs/STUDENT_SETUP.md` (new, for students)

Short numbered steps, in simple English:

1. Clone: `git clone https://github.com/Gaas10/CampusHub.git`, open the folder in VS Code, `flutter pub get`.
2. Create your own Firebase project (Spark plan).
3. Authentication › Sign-in method › enable **Email/Password**.
4. Firestore › Create database › Standard edition › production mode.
5. Connect your project: `flutterfire configure --project=YOUR-PROJECT-ID --platforms=android,web` (on Windows PowerShell: `flutterfire.bat`). This replaces `firebase_options.dart` and `google-services.json` with yours.
6. Firestore › Rules: paste `firestore.rules`, click **Publish**.
7. Make yourself the admin: Authentication › Users › Add user (email + password), copy the **User UID**; Firestore › Start collection `users` › Document ID = that UID › fields `universityId`, `fullName`, `email`, `role` = `admin`.
8. `flutter run -d chrome`, log in, and add faculties and classes.
9. To test the other roles later: add a lecturer and a student in Authentication, then create their profiles from the app (Part B · Task 2) or in the console (`users` + `students`).

---

## 11. Test data on our own project (for checking only)

On `campushub-eca31`, check with an admin account. If a test account and its `users` document are missing, tell me what to create in the console; do not change the Firebase project from the CLI.

---

## 12. Milestones (one at a time, wait for my OK)

1. **Structure and models.** Folders, the 8 models with enums, `formatters.dart`, the widgets of section 6, `repositories/` with `AuthRepository` moved. Unit tests for every model's `fromFirestore` / `toMap` round trip (no Firebase needed). *Done when:* `flutter analyze` is clean and the tests pass.
2. **Login and roles.** AuthGate, the three shells with their bottom bars and rail, Profile for every role, Log out, and all Part B screens as starter files so every tab and button already opens something. *Done when:* the admin logs in, sees Academic · People · Events · News · Profile, and every tab opens; Log out returns to Login; a user with no profile sees the friendly message.
3. **Faculties and Classes CRUD (Part A).** Repositories, list and form screens, safe delete, confirm dialogs, SnackBars, all four list states. *Done when:* as admin I can add, edit and delete faculties and classes; a class shows its faculty name; deleting a faculty that has classes shows the message and deletes nothing; the changes appear live in the Firebase console.
4. **Part B starters, rules, indexes and docs.** All Part B repository stubs and screen starters with their comment blocks; `firestore.rules`; `firestore.indexes.json`; `firebase.json` firestore section; `docs/STUDENT_SETUP.md`; `README.md` (what CampusHub is, how to start, Part A vs Part B); update `CLAUDE.md` (sections on data model, folders, screens, milestones) to this design. *Done when:* `flutter analyze` is clean, `flutter test` passes, and the app runs in Chrome.
5. **Final check and push.** Run through every tab as admin. List any warning or unfinished point. After my OK: one commit `Phase 2: shared class project (Part A complete, Part B starters)`, push to `main`, and create the tag `phase-2`.

At the end, print a short report: the files added and changed, what is Part A, the list of Part B starters with their task numbers, and the test results.

---

## 13. Screenshots for the lecture guide (I take these myself)

After milestone 5, remind me to take these in Chrome (window about 420 × 860) and save them in `docs/screenshots/`, then push:

`01_login.png`, `02_admin_academic.png`, `03_faculty_list.png`, `04_faculty_form.png`, `05_class_list.png`, `06_class_form.png`, `07_delete_blocked.png`, `08_profile_admin.png`, `09_todo_screen.png`, `10_console_classes.png` (the classes collection in the Firebase console).
