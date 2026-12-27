# CampusHub: project report

Date: 28 December 2026. State of the branch `phase2-wip` after Phase 3, Milestones 4 to 9, before the release.

**In one sentence:** the app is complete for all three roles, with live Firestore data on every screen, and it still has to be checked once on the real Firebase project before `v1.0`.

## 1. What is finished

| Part | Content |
|---|---|
| Login | Splash, Login, and the AuthGate, which opens the app for the user's role |
| Admin | Faculties, classes, courses, people, events and news: list, add, edit and delete |
| Lecturer | My Courses, the tasks of a course, the task form, and all my tasks |
| Student | Home, Tasks with filters, task details, Events, event details, News |
| Everyone | Profile with Log out; a bottom bar on phones and a rail from 600 px |
| Data | 8 models and 9 repositories. No screen imports `cloud_firestore` |
| Protection | `firestore.rules` for the 8 collections. No composite indexes are needed |

The folders, the database and the repository methods are described in [`CLAUDE.md`](../CLAUDE.md).

## 2. How it was tested

**Automated:** `flutter analyze` shows no issues, and all 43 tests pass (Flutter 3.50.4). They cover the models, the date texts, the theme, the shared widgets, every tab of the three apps, and the six repositories added in Milestone 4.

**In the browser:** the web app was run against the local Firebase emulator with the project's own `firestore.rules`. All of these worked:

| Role | Checked |
|---|---|
| Admin | Add a faculty, a class, a lecturer, a student and a course. Add an event for everyone and for one class; edit and delete an event. Add, edit and delete an announcement. Edit and delete a profile |
| Admin | Deleting a course that has tasks is refused. An event that ends before it starts is refused |
| Lecturer | Sees only their own courses. Adds and edits a task; it is saved with the right `classId` and `createdBy` |
| Student | Sees the tasks of their class, and only the events for everyone, their faculty or their class |
| Student | Cannot create a task or an event, or change their own role: the rules refuse it |
| Connection lost | The app shows a clear message, and **Try again** works when the connection is back |

## 3. Not tested yet

- **The admin, lecturer and student screens on the real project `campushub-eca31`.** The emulator uses the same rules, but this check should be done before the release.
- **Android.** The project is set up for it, but no Android build was made in Phase 3.
- **The largest system text size,** and a screen reader.
- `FacultyRepository` and `ClassRepository` have no tests of their own.

## 4. Known limits

- **The app cannot create or delete login accounts.** The admin does that in the Firebase console. After a profile is deleted, the person can still sign in, but sees only "Your account has no profile yet".
- **Deleting a lecturer does not check their courses.** Those courses then show "Unknown lecturer" until the admin chooses another one.
- **Changing the class of a course does not move its old tasks.** `classId` is copied when a task is saved, so save each old task again to move it.
- **A profile without `fullName` is missing from People,** because the list is sorted by that field. This only happens to profiles typed by hand in the console.
- **Any signed-in user can read all tasks and events.** The app shows each student only their own, but the rules do not hide the others.
- **Only web and Android are connected to Firebase.** On other platforms the app stops at start.

## 5. Left before `v1.0`

1. Check every tab on the real project with an admin, a lecturer and a student account.
2. Merge `phase2-wip` into `main`, tag it `v1.0` and push both.
