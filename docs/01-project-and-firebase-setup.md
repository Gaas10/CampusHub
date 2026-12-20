# CampusHub · Guide 1 — Create the Flutter project and connect Firebase

This guide records every step of Milestone 1, in the order we did it, so students can repeat it on their own machine.

---

## 1. The tools and what each one does

| Tool | What it is for | How to check it |
|---|---|---|
| **Flutter SDK** (3.47, stable) | Builds the app. Includes Dart 3.13. | `flutter --version` |
| **Android Studio + Android SDK** | Runs the app on an Android phone or emulator. | `flutter doctor` → "Android toolchain" |
| **Chrome** | Runs the app as a web app. Quickest way to test. | `flutter devices` |
| **Node.js** (LTS) | Needed only to install the Firebase CLI. | `node --version` |
| **Firebase CLI** (`firebase`) | Logs you in to Google and talks to your Firebase project. | `firebase --version` |
| **FlutterFire CLI** (`flutterfire`) | Registers the app in Firebase and writes `lib/firebase_options.dart`. | `flutterfire --version` |
| **Firebase console** | Website for Auth users, Firestore data and rules. | https://console.firebase.google.com |

> **Windows tip.** If `flutter` says *"detected dubious ownership in repository"*, the SDK folder was installed by an admin account. Fix it once with:
> ```powershell
> git config --global --add safe.directory C:/src/flutter
> ```

---

## 2. Create the Flutter project

```powershell
flutter create --org edu.eau --platforms android,ios,web --project-name campushub .
```

- `--org edu.eau` makes the Android package `edu.eau.campushub`. Firebase uses this ID to recognise the app.
- `--platforms android,ios,web`: we also add **web** so the app can run in Chrome when no Android SDK is installed yet.
- The `.` at the end creates the project in the current folder.

---

## 3. Add the packages

```powershell
flutter pub add firebase_core firebase_auth cloud_firestore intl google_fonts
```

| Package | Why we need it |
|---|---|
| `firebase_core` | Starts the connection to Firebase. Every other Firebase package needs it. |
| `firebase_auth` | Email/password log in, log out, "who is logged in?" |
| `cloud_firestore` | Reads and writes the database (users, tasks, events, news). |
| `intl` | Formats dates ("Mon, 12 Jan · 10:00"). |
| `google_fonts` | The Inter font from the design system. |

> **Note on `google_fonts` 9.0.** Version 9 is built on the new `material_ui` package, so `GoogleFonts.interTextTheme()` no longer returns Flutter's own `TextTheme`. In `app_theme.dart` we build the text theme ourselves and wrap each style with `GoogleFonts.inter(textStyle: …)`, which still works.

---

## 4. Install the Firebase command-line tools

```powershell
npm install -g firebase-tools
```

```powershell
dart pub global activate flutterfire_cli
```

`dart pub global activate` installs `flutterfire` into `%LOCALAPPDATA%\Pub\Cache\bin`. Add that folder to your **Path** (Windows: *Edit the system environment variables → Environment Variables → Path → New*), then open a new terminal.

---

## 5. Log in to Firebase (one time per computer)

```powershell
firebase login
```

A browser window opens. Sign in with the Google account that owns the `campushub-eca31` project and allow access. Check it worked:

```powershell
firebase projects:list
```

You should see `campushub-eca31` in the list.

> **Windows tip.** If PowerShell says *"running scripts is disabled on this system"*, use the `.cmd` versions instead: `firebase.cmd login`, `flutterfire.bat configure …`. They do the same thing and don't need a change to your security settings.

---

## 6. Connect the app with FlutterFire

```powershell
flutterfire configure --project=campushub-eca31 --platforms=android,web --android-package-name=edu.eau.campushub --yes
```

We register **Android and web only**. iOS cannot be built on Windows; add it later with `--platforms=android,ios,web` on a Mac.

What this command does:

1. **Registers** an Android app (`edu.eau.campushub`) and a web app inside the Firebase project (if they don't exist yet). You can see them in the console under **Project settings › Your apps**.
2. **Writes `lib/firebase_options.dart`**, a file with the API key, app ID and project ID for each platform.
3. **Writes `android/app/google-services.json`** and updates the Android Gradle files.

> `firebase_options.dart` is **not a secret**. The API key in it only identifies the project. What protects the data is **Firebase Authentication + Firestore security rules** (`firestore.rules`). Never put a *service-account* or *Admin SDK* key in the app.
>
> Never edit `firebase_options.dart` by hand. Run `flutterfire configure` again after adding a Firebase package or a platform.

---

## 7. Start Firebase in `main.dart`

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();          // 1. engine ready
  await Firebase.initializeApp(                         // 2. connect
    options: DefaultFirebaseOptions.currentPlatform,    //    to campushub-eca31
  );
  runApp(const CampusHubApp());                         // 3. show the UI
}
```

- **Step 1** is needed because Firebase talks to native code through platform channels, which only work once the Flutter engine is ready.
- **Step 2** is `await`ed: the app does not draw anything until the connection is set up. If it fails, `runApp` is never called and the error is printed in the console.
- `DefaultFirebaseOptions.currentPlatform` picks the Android, iOS or web settings automatically.

`main.dart` only does this. The `MaterialApp`, theme and first screen live in `app.dart`.

---

## 8. How the UI connects to Firebase (the big picture)

```
┌──────────────┐    calls     ┌──────────────────┐    uses    ┌───────────────────┐       ┌─────────────┐
│   Screen     │ ───────────▶ │   Repository     │ ─────────▶ │  Firebase SDK     │ ────▶ │  Firebase   │
│ (lib/screens)│ ◀─────────── │   (lib/data)     │ ◀───────── │ firebase_auth,    │ ◀──── │  (cloud)    │
│ StreamBuilder│  Stream<T> / │ returns models   │  snapshots │ cloud_firestore   │       │ Auth + DB   │
└──────────────┘  Future<T>   └──────────────────┘            └───────────────────┘       └─────────────┘
                                      │
                                      ▼
                              ┌──────────────────┐
                              │ Model (lib/models)│  Task.fromFirestore(id, data) / task.toMap()
                              └──────────────────┘
```

Three rules keep this clean:

1. **Screens never call Firebase directly.** A screen asks a repository: `taskRepository.watchTasksForClass('CS-7A')`.
2. **Repositories turn Firestore documents into Dart models.** They return `Stream<List<Task>>` (live data) or `Future<…>` (one-time actions like log in or save).
3. **Screens show the data with `StreamBuilder` / `FutureBuilder`** and always handle four states: **loading**, **error** (with *Try again*), **empty**, and **data**.

A preview of what Milestone 3 will look like:

```dart
// lib/data/task_repository.dart
Stream<List<Task>> watchTasksForClass(String classGroup) {
  return FirebaseFirestore.instance
      .collection('tasks')
      .where('classGroup', isEqualTo: classGroup)
      .orderBy('dueAt')
      .snapshots()                                      // live updates
      .map((snap) => snap.docs
          .map((doc) => Task.fromFirestore(doc.id, doc.data()))
          .toList());
}

// lib/screens/student/tasks_screen.dart
StreamBuilder<List<Task>>(
  stream: _tasksStream,
  builder: (context, snapshot) {
    if (snapshot.hasError) return ErrorView(onRetry: _reload);
    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
    final tasks = snapshot.data!;
    if (tasks.isEmpty) return const EmptyView(message: 'No tasks yet');
    return ListView(children: [for (final t in tasks) TaskCard(task: t)]);
  },
);
```

Because `snapshots()` is a live stream, a task added by a lecturer appears on the student's screen at once, with no refresh.

---

## 9. Design system in one file

All colours, fonts, radii and button shapes are in `lib/theme/app_theme.dart` (`AppTheme.light`). Screens read them with `Theme.of(context)`, never with hard-coded colours.

| Token | Value |
|---|---|
| ink | `#0E1726` (text, primary buttons) |
| navy | `#1F3A5F` (accent) |
| page | `#F7F7F4` (background) |
| line | `#E9E9E4` (borders) |
| cards | white, radius 20, 1 px border, no shadow |
| buttons | height 56, pill shape |
| inputs | white, radius 14 |
| font | Inter |

---

## 10. Security rules and indexes (files ready, not published yet)

- `firestore.rules`: who can read and write each collection. Students read, lecturers create tasks, admins manage events and news.
- `firestore.indexes.json`: two composite indexes on `tasks`, needed for "filter by class/course **and** sort by due date".

Publish them later (Milestone 6) by pasting the rules into **Firestore › Rules › Publish**, or with `firebase deploy --only firestore:rules,firestore:indexes`.

---

## 11. Run and check

```powershell
flutter analyze
```

```powershell
flutter run -d chrome
```

Result on this machine: Firebase registered the apps `1:1080663219216:android:…` and `1:1080663219216:web:…`, and `flutter analyze` reported **No issues found**.

**Done when:** the splash shows the university crest, then Login opens; a wrong password shows *"Email or password is incorrect."* (that message comes from Firebase Auth).

### Web tips

- **Old version still showing?** Flutter web builds share the `build/web` folder, and the browser caches `main.dart.js`. After a new build, press **Ctrl + Shift + R**, or open DevTools → Application → *Clear site data*.

## Folder structure after Milestone 1

```
lib/
  main.dart                    Firebase init + runApp
  app.dart                     MaterialApp + theme
  firebase_options.dart        generated by flutterfire
  theme/app_theme.dart         colours, fonts, shapes
  widgets/app_logo.dart        dark square + graduation cap
  screens/auth/splash_screen.dart
  models/  data/  screens/student/  screens/lecturer/  screens/admin/   (filled in later milestones)
firestore.rules
firestore.indexes.json
docs/01-project-and-firebase-setup.md   (this guide)
```
