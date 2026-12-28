# CampusHub

CampusHub is the university app of the course **Mobile Application Development with Flutter** (East Africa University, Galkayo Campus). It is the finished reference project: students compare their own CampusHub with it.

It answers two questions for every student: **What is happening on campus?** and **What do I need to do?**

| Role | What they do in the app |
|---|---|
| **Admin** | Manages faculties, classes, courses, people, events and news |
| **Lecturer** | Sees their own courses, and adds, edits and deletes tasks for them |
| **Student** | Sees the tasks of their class, the events for them, the news and their profile |

Built with Flutter, Firebase Authentication and Cloud Firestore. It runs on the web and is set up for Android. The data is live: a task saved by a lecturer appears on the student's screen by itself.

## Screenshots

The people and data are examples.

| Login | Student: Home | Student: Tasks | Student: Events |
|---|---|---|---|
| ![Login](docs/screenshots/login.png) | ![Home](docs/screenshots/student-home.png) | ![Tasks](docs/screenshots/student-tasks.png) | ![Events](docs/screenshots/student-events.png) |

| Lecturer: Course tasks | Lecturer: Task form | Admin: Academic | Admin: People |
|---|---|---|---|
| ![Course tasks](docs/screenshots/lecturer-course-tasks.png) | ![Task form](docs/screenshots/lecturer-task-form.png) | ![Academic](docs/screenshots/admin-academic.png) | ![People](docs/screenshots/admin-people.png) |

| Admin: Event form | Admin: News |
|---|---|
| ![Event form](docs/screenshots/admin-event-form.png) | ![News](docs/screenshots/admin-news.png) |

## Run it with your own Firebase project

You need Flutter 3.47 or newer, Chrome, Node.js and a Google account.

**1. Get the code**

```bash
git clone https://github.com/Gaas10/CampusHub.git
cd CampusHub
flutter pub get
```

**2. Create a Firebase project** at <https://console.firebase.google.com>. In it:

- open **Authentication › Sign-in method** and enable **Email/Password**;
- open **Firestore Database** and create a database in **production mode**.

**3. Connect the app to your project.** This replaces `lib/firebase_options.dart` with your own keys.

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --platforms=android,web
```

Choose **your own** project in the list, and answer **yes** if it asks to replace `firebase_options.dart`. If it asks to **reuse** the values in `firebase.json`, answer **no**: that file still points to the project of this repository.

Then check it: open `lib/firebase_options.dart`. Every `projectId` must be the ID of your project. If it still says `campushub-eca31`, the app is using the lecturer's database.

On Windows, if `flutterfire` is not found, add `%LOCALAPPDATA%\Pub\Cache\bin` to your PATH and open a new terminal.

**4. Publish the security rules.** Copy everything in [`firestore.rules`](firestore.rules) into **Firestore › Rules** in the console and click **Publish**. No indexes are needed.

**5. Create the first admin.** The app cannot do this, because only an admin may create profiles.

1. In **Authentication › Users**, click **Add user** (email and password) and copy the **User UID**.
2. In **Firestore › Data**, create the collection `users` with a document whose **ID is that UID** and these fields:

| Field | Type | Example |
|---|---|---|
| `fullName` | string | `Amina Yusuf` |
| `email` | string | `amina@campushub.test` |
| `universityId` | string | `A-001` |
| `role` | string | `admin` |
| `createdAt` | timestamp | now |

Type the field names exactly like this: capital letters count, and there must be no space before or after the name. If `role` is misspelled, the app opens as a student.

**6. Run it**

```bash
flutter run -d chrome
```

**7. Add the rest in the app,** logged in as the admin, in this order: faculty → class → people → courses. For each new person, first create the login in **Authentication › Users**, then paste the UID into **People › +**.

## Check the code

```bash
flutter analyze
flutter test
```

The tests use a fake database in memory, so they never touch your Firebase project.

## If something goes wrong

| What you see | What to do |
|---|---|
| "Cannot reach the database" | The connection to Firestore failed. Check the internet, then tap **Try again**. If other websites work, try another network, for example a phone hotspot. |
| "Your account has no profile yet" | The login exists, but `users/{uid}` does not. Check that the document ID is the UID. |
| An admin sees the student app | Check the `role` field: the name must be exactly `role` and the value exactly `admin`. |
| "You do not have permission for this" | Publish `firestore.rules`, and check the role of the account. |

## More documents

- [`CLAUDE.md`](CLAUDE.md): the design, the database, the folders and the rules for changing the code
- [`docs/PROJECT_REPORT.md`](docs/PROJECT_REPORT.md): what is finished, how it was tested, and the known limits
- [`docs/01-project-and-firebase-setup.md`](docs/01-project-and-firebase-setup.md): the first setup, step by step
