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

Follow the steps in order. You do not need to change any code.

**You need:** Flutter 3.47 or newer, Chrome, [Node.js](https://nodejs.org) and a Google account.

> **On Windows,** if PowerShell blocks these commands, use `firebase.cmd` instead of `firebase`, and `flutterfire.bat` instead of `flutterfire`.

### Step 1: Create a Firebase project

1. Open <https://console.firebase.google.com> and create a new project.
2. Open **Authentication › Sign-in method** and enable **Email/Password**.
3. Open **Firestore Database** and create a database in **production mode**.
4. Open **Project settings** and copy your **Project ID**. You need it in step 5.

You do not need to add an app in the console. Step 5 does it for you.

### Step 2: Get the code

```bash
git clone https://github.com/Gaas10/CampusHub.git
cd CampusHub
flutter pub get
```

### Step 3: Install the Firebase tools (once per computer)

Check if you already have them:

```bash
firebase --version
```

If you see a version number, go to step 4. If the command is not found, install them:

```bash
npm install -g firebase-tools
```

### Step 4: Log in to Firebase (once per computer)

See which account is logged in:

```bash
firebase login:list
```

| What you see | What to do |
|---|---|
| Your own email | Go to step 5. |
| No account | Run `firebase login`. |
| Another person's email | Run `firebase logout`, then `firebase login`. |

Use the same Google account that you used in step 1.

### Step 5: Connect the app to your project

Install the FlutterFire tool (once per computer):

```bash
dart pub global activate flutterfire_cli
```

Then run this inside the `CampusHub` folder. Write your own Project ID in place of `YOUR-PROJECT-ID`:

```bash
flutterfire configure --project=YOUR-PROJECT-ID --platforms=android,web
```

- `--project` is the Firebase project to connect to.
- `--platforms` is where the app will run: Android and the web.

If it asks to override `firebase_options.dart`, answer **yes**.

**Check it:** open `lib/firebase_options.dart`. Every `projectId` must be your Project ID. If you still see `campushub-eca31`, the app is not connected to your project, so run the command again.

### Step 6: Publish the security rules

1. Open the file [`firestore.rules`](firestore.rules) and copy everything in it.
2. In the Firebase console, open **Firestore Database › Rules**.
3. Delete the old text, paste the new rules and click **Publish**.

### Step 7: Create the first admin

Every user has two parts:

- a **login** in Authentication: the email and password;
- a **profile** in Firestore: the name and the role.

The **User UID** connects them: the ID of the profile document must be the same as the UID of the login.

**First, create the login:**

1. Open **Authentication › Users** and click **Add user**.
2. Write an email and a password, and save.
3. Copy the **User UID** of the new user.

**Then, create the profile:**

1. Open **Firestore Database › Data** and click **Start collection**.
2. In **Collection ID**, write `users`.
3. In **Document ID**, paste the **User UID**. Do not use Auto-ID.
4. Add these five fields and click **Save**:

| Field | Type | Value |
|---|---|---|
| `fullName` | string | your name, for example `Amina Yusuf` |
| `email` | string | the same email as the login |
| `universityId` | string | for example `A-001` |
| `role` | string | `admin` |
| `createdAt` | timestamp | today's date |

Write the field names exactly as in the table. Capital letters matter, and there must be no spaces before or after a name.

### Step 8: Run the app and log in

```bash
flutter run -d chrome
```

Log in with the email and password from step 7. You are an admin if you see these tabs: **Academic, People, Events, News, Profile**.

### Step 9: Add your data

You create the `users` collection by hand only once. The app creates all the other collections. As the admin, add things in this order:

1. a **faculty**
2. a **class**
3. the **people** (lecturers and students)
4. the **courses**

To add a person, first create their login in **Authentication › Users** and copy the UID. Then, in the app, open **People**, tap **+** and paste the UID.

After that, a lecturer can log in and add tasks, and the students of that class will see them.

## Check the code

```bash
flutter analyze
flutter test
```

The tests use a fake database in memory, so they never touch your Firebase project.

## If something goes wrong

| What you see | What to do |
|---|---|
| `flutterfire` is not found (Windows) | Add `%LOCALAPPDATA%\Pub\Cache\bin` to your PATH, then open a new terminal. |
| "Cannot reach the database" | The connection to Firestore failed. Check the internet, then tap **Try again**. If other websites work, try another network, for example a phone hotspot. |
| "Your account has no profile yet" | The login exists, but the profile does not. In the `users` collection, the document ID must be the User UID (step 7). |
| An admin sees the student app | Check the `role` field: the name must be exactly `role` and the value exactly `admin`. |
| "You do not have permission for this" | Publish `firestore.rules`, and check the role of the account. |

## More documents

- [`CLAUDE.md`](CLAUDE.md): the design, the database, the folders and the rules for changing the code
- [`docs/PROJECT_REPORT.md`](docs/PROJECT_REPORT.md): what is finished, how it was tested, and the known limits
- [`docs/01-project-and-firebase-setup.md`](docs/01-project-and-firebase-setup.md): the first setup, step by step
