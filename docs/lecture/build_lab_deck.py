"""Builds the Chapter 7 lab slide deck.

Reuses the look, fonts and slide controls of the Chapter 7 lecture deck
(the HTML file given as the first argument) and fills it with the lab slides
below. Run:

    python docs/lecture/build_lab_deck.py "<path to the lecture deck .html>"

Output: docs/lecture/campushub-firebase-lab-slides.html
"""
import base64
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "docs" / "lecture" / "campushub-firebase-lab-slides.html"
FOOT = "Chapter 7 · Firebase Lab · Connecting CampusHub"
TOPICS = ["Before you start", "Setup", "Connect the UI", "Check and fix"]


def data_uri(path, mime):
    return f"data:{mime};base64," + base64.b64encode(path.read_bytes()).decode()


LOGO = data_uri(ROOT / "assets/images/eau_logo.png", "image/png")
SPLASH = data_uri(ROOT / "docs/lecture/images/splash.jpg", "image/jpeg")
LOGIN = data_uri(ROOT / "docs/lecture/images/login-error.jpg", "image/jpeg")


def head(topic, title, lead="", extra=""):
    tags = f'<span class="tag tag-recap">Topic {topic} · {TOPICS[topic - 1]}</span>'
    if extra:
        tags += f'<span class="tag ">{extra}</span>'
    lead_html = f'<p class="lead">{lead}</p>' if lead else ""
    return f'<header class="sh"><div class="tags">{tags}</div><h2>{title}</h2>{lead_html}</header>'


# Each slide: (data-title, topic number or 0, kind, inner html)
SLIDES = []


def add(title, topic, inner, kind=""):
    SLIDES.append((title, topic, kind, inner))


# ---------- 1. Cover ----------
add("Cover", 0, f"""
<div class="cover-top"><span class="crest"><img src="{LOGO}" alt="East Africa University logo">Mobile Application Development with Flutter</span><span>Chapter 7 · Firebase Lab</span></div>
<div class="cover-mid"><p class="kicker">Chapter 7 · Firebase Lab</p><h1 class="long">Connecting CampusHub to Firebase</h1>
<p class="cover-sub">Your CampusHub screens already work with sample data. In this lab you connect the same app to a real Firebase project, and you see the Login screen talk to Firebase for the first time.</p></div>
<div class="cover-row"><div><b>6</b><span>steps</span></div><div><b>2</b><span>values you change</span></div><div><b>1</b><span>command does the connection</span></div></div>
""", kind="is-cover")

# ---------- 2. Plan ----------
add("Plan", 0, """<header class="sh"><div class="tags"><span class="tag tag-recap">Introduction</span></div><h2>Today's plan</h2></header><div class="bc">
<ol class="agenda" style="grid-template-columns:repeat(4,1fr)">
<li><span class="an">01</span><b>Before you start</b><span>What you already have, and the two values you change.</span></li>
<li><span class="an">02</span><b>Setup</b><span>Six steps from the Firebase console to a running app.</span></li>
<li><span class="an">03</span><b>Connect the UI</b><span>How the Login screen talks to Firebase through a repository.</span></li>
<li><span class="an">04</span><b>Check and fix</b><span>Prove the connection, and fix the errors we met.</span></li>
</ol></div>""")

# ---------- 3. Objectives ----------
add("Objectives", 0, """<header class="sh"><div class="tags"><span class="tag tag-recap">Introduction</span></div><h2>Learning objectives</h2><p class="lead">By the end of this lab you will be able to:</p></header><div class="bc">
<ol class="sfull">
<li><span class="sn">1</span><span>Prepare a Firebase project with <b>Email/Password</b> sign-in and a <b>Firestore</b> database in production mode.</span></li>
<li><span class="sn">2</span><span>Connect an <b>existing</b> Flutter project to Firebase with <code>flutterfire configure</code>.</span></li>
<li><span class="sn">3</span><span>Explain how a screen talks to Firebase through a <b>repository</b>.</span></li>
<li><span class="sn">4</span><span><b>Prove</b> the connection from the Login screen, and fix the common setup errors.</span></li>
</ol></div>""")

# ---------- 4. Before and after ----------
add("Start and finish", 1, head(1, "Where we start, where we finish", "The screens do not change. Only where the data comes from changes.") + """<div class="bc">
<div class="cards c2">
<div class="cd"><span class="k">Before this lab</span><b class="t">Sample data</b><p>The screens show tasks, events and news written in the code. Nothing is saved, and every phone shows the same thing.</p></div>
<div class="cd ink"><span class="k">After this lab</span><b class="t">Firebase</b><p>The app signs users in with <em>Firebase Authentication</em> and is ready to read and write <em>Cloud Firestore</em>. Data is shared and live.</p></div>
</div>
<div class="rule"><span>Remember</span><p>Connecting to Firebase is a setup job, done once per project. Your screen code stays as it is.</p></div></div>""")

# ---------- 5. Two values ----------
add("Your two values", 1, head(1, "The two values you change", "Everything else in this lab is the same for every student.") + """<div class="bc">
<table class="vs" style="font-size:19px"><thead><tr><th>Value</th><th>Class example</th><th>Where you find yours</th></tr></thead><tbody>
<tr><td><b style="color:var(--ink)">Flutter project name</b></td><td><code>campushub</code></td><td>The <code>name:</code> line in <b>pubspec.yaml</b></td></tr>
<tr><td><b style="color:var(--ink)">Firebase project ID</b></td><td><code>campushub-eca31</code></td><td>Firebase console › <b>Project settings</b> › General</td></tr>
<tr><td>Android package (made from them)</td><td><code>edu.eau.campushub</code></td><td><b>android/app/build.gradle.kts</b> › applicationId</td></tr>
</tbody></table>
<div class="rule warn"><span>Caution</span><p>The project ID is <b>not</b> the project name. <code>campusHub</code> is the name; <code>campushub-eca31</code> is the ID.</p></div></div>""")

# ---------- 6. Requirements ----------
add("Requirements", 1, head(1, "Check before you start", "Each check takes a few seconds. All of them were covered in the Chapter 7 lecture.") + """<div class="bc">
<ul class="chk">
<li><span><b>Flutter SDK</b>: <code>flutter doctor</code> shows Flutter with a tick</span></li>
<li><span><b>Node.js</b>: <code>node --version</code> prints a version</span></li>
<li><span><b>Google account</b>: you can open console.firebase.google.com</span></li>
<li><span><b>A device</b>: <code>flutter devices</code> lists Chrome or a phone</span></li>
<li><span><b>Your CampusHub project</b> runs with sample data</span></li>
<li><span><b>A terminal</b> open in the project folder (where pubspec.yaml is)</span></li>
</ul>
<div class="rule"><span>Tip</span><p>No Android emulator yet? Use <b>Chrome</b> today. The steps are the same, and Android can be added later.</p></div></div>""")

# ---------- 7. Step 1 ----------
add("Step 1", 2, head(2, "Step 1: prepare the Firebase project", "console.firebase.google.com. Skip anything you already did in the lecture.", "In the browser") + """<div class="bc">
<ol class="sfull sm">
<li><span class="sn">1</span><span><b>Create a new Firebase project</b> and give it a name, for example <b>campusHub</b>. Copy the <b>project ID</b> it shows.</span></li>
<li><span class="sn">2</span><span><b>Authentication</b> › Get started › <b>Email/Password</b> › Enable › Save.</span></li>
<li><span class="sn">3</span><span><b>Users</b> › Add user: create one test account to log in with.</span></li>
<li><span class="sn">4</span><span><b>Firestore</b> › Create database › Standard › a location › <b>production mode</b>.</span></li>
</ol>
<div class="rule warn"><span>Caution</span><p>Never choose <b>test mode</b>. It lets anyone on the internet read and change your data for 30 days.</p></div></div>""")

# ---------- 8. Step 2 ----------
add("Step 2", 2, head(2, "Step 2: install the command-line tools", "Once per computer, not once per project.", "In the terminal") + """<div class="bc"><div class="code" style="font-size:18px"><span class="m">$</span> npm install -g firebase-tools
<span class="m">$</span> firebase login
<span class="m">$</span> dart pub global activate flutterfire_cli
<span class="m">$</span> firebase projects:list   <span class="c"># your project must appear here</span></div>
<div class="cards c2 tight">
<div class="cd"><span class="k">firebase login</span><b class="t">Answer, then sign in</b><p>It asks one or two questions first. Answer them, sign in in the browser, and wait for <em>Success! Logged in as …</em></p></div>
<div class="cd"><span class="k">Windows</span><b class="t">"Running scripts is disabled"</b><p>Type <em>firebase.cmd</em> and <em>flutterfire.bat</em> instead. They are the same tools.</p></div>
</div></div>""")

# ---------- 9. Step 3 ----------
add("Step 3", 2, head(2, "Step 3: add the Firebase packages", "", "In the project folder") + """<div class="bc"><div class="code" style="font-size:18px"><span class="m">$</span> cd <span class="y">campushub</span>          <span class="c"># your Flutter project name</span>
<span class="m">$</span> flutter pub add firebase_core firebase_auth cloud_firestore</div>
<div class="cards c3 tight"><div class="cd "><span class="k">Always</span><b class="t">firebase_core</b><p>Connects the app to your Firebase project.</p></div><div class="cd "><span class="k">Sign-in</span><b class="t">firebase_auth</b><p>Log in, log out, and who is logged in now.</p></div><div class="cd "><span class="k">Data</span><b class="t">cloud_firestore</b><p>The database for users, tasks, events and news.</p></div></div></div>""")

# ---------- 10. Step 4 ----------
add("Step 4", 2, head(2, "Step 4: run flutterfire configure", "The one command that connects the project. Use <b>your</b> project ID.", "In the project folder") + """<div class="bc"><div class="code" style="font-size:18px"><span class="m">$</span> flutterfire configure --project=<span class="y">campushub-eca31</span> --platforms=android,web</div>
<div class="cards c3 tight">
<div class="cd"><span class="k">1 · Registers</span><b class="t">Android and web apps</b><p>You see them in Project settings › Your apps.</p></div>
<div class="cd"><span class="k">2 · Writes</span><b class="t">firebase_options.dart</b><p>In <em>lib/</em>. It tells the app which project to use.</p></div>
<div class="cd"><span class="k">3 · Writes</span><b class="t">google-services.json</b><p>In <em>android/app/</em>, for Android builds.</p></div>
</div>
<div class="rule"><span>Rule</span><p>Never edit <code>firebase_options.dart</code> by hand. Run the command again after adding a platform or a Firebase package.</p></div></div>""")

# ---------- 11. Step 5 ----------
add("Step 5", 2, head(2, "Step 5: start Firebase in main.dart", "Firebase must be ready before the first screen appears.", "lib/main.dart") + """<div class="sidefig w" style="grid-template-columns:1.35fr 1fr"><div><div class="code" style="font-size:16px;line-height:1.7"><span class="y">import</span> <span class="g">'package:firebase_core/firebase_core.dart'</span>;
<span class="y">import</span> <span class="g">'package:flutter/material.dart'</span>;
<span class="y">import</span> <span class="g">'app.dart'</span>;
<span class="y">import</span> <span class="g">'firebase_options.dart'</span>;

<span class="y">Future</span>&lt;<span class="y">void</span>&gt; main() <span class="y">async</span> {
  <span class="m">WidgetsFlutterBinding</span>.ensureInitialized();
  <span class="y">await</span> <span class="m">Firebase</span>.initializeApp(
    options: <span class="m">DefaultFirebaseOptions</span>.currentPlatform,
  );
  runApp(<span class="y">const</span> <span class="m">CampusHubApp</span>());
}</div></div>
<ol class="sfull xs">
<li><span class="sn">1</span><span><b>ensureInitialized</b> gets the Flutter engine ready. Firebase needs it.</span></li>
<li><span class="sn">2</span><span><b>await initializeApp</b> connects to your project. No screen appears until it finishes.</span></li>
<li><span class="sn">3</span><span><b>currentPlatform</b> picks the Android or web settings for you.</span></li>
<li><span class="sn">4</span><span>Keep <b>your own</b> app class in <code>runApp</code>, for example <code>MyApp</code>.</span></li>
</ol></div>""")

# ---------- 12. Step 6 ----------
add("Step 6", 2, head(2, "Step 6: run the app and prove the connection", "", "Chrome or a phone") + f"""<div class="sidefig" style="grid-template-columns:1.1fr 1fr">
<div><div class="code" style="font-size:17px;margin-bottom:18px"><span class="m">$</span> flutter analyze
<span class="m">$</span> flutter run -d chrome</div>
<ol class="sfull xs">
<li><span class="sn">1</span><span><code>flutter analyze</code> says <b>No issues found!</b></span></li>
<li><span class="sn">2</span><span>The splash shows the crest, then <b>Login</b> opens.</span></li>
<li><span class="sn">3</span><span>Type an email and a <b>wrong</b> password, then tap <b>Log in</b>.</span></li>
<li><span class="sn">4</span><span>The red message <b>"Email or password is incorrect."</b> comes from Firebase. You are connected.</span></li>
</ol></div>
<div class="fig"><div class="phones"><img src="{SPLASH}" alt="CampusHub splash screen with the university crest"><img src="{LOGIN}" alt="CampusHub login screen showing Email or password is incorrect"></div><p class="cap"><span class="real">Real screenshots</span>&nbsp;&nbsp;Our CampusHub, running in Chrome</p></div>
</div>""")

# ---------- 13. Flow ----------
add("How the UI talks to Firebase", 3, head(3, "How the Login screen talks to Firebase", "A screen <b>never</b> calls Firebase directly. It asks a repository, and the repository talks to Firebase.") + """<div class="bc">
<ol class="flow" style="grid-template-columns:repeat(4,1fr)">
<li><span class="fn">1</span><b>LoginScreen</b><span>Checks the fields, shows the spinner and the message.</span></li>
<li><span class="fn">2</span><b>AuthRepository</b><span><code>signIn(email, password)</code> in <em>lib/data/</em>.</span></li>
<li><span class="fn">3</span><b>firebase_auth</b><span>Google's package sends the request over HTTPS.</span></li>
<li class="hl"><span class="fn">4</span><b>Firebase Authentication</b><span>Checks the password and answers: a user, or an error code.</span></li>
</ol>
<div class="cards c2 tight">
<div class="cd"><span class="k">Why a repository?</span><b class="t">One place for Firebase code</b><p>If Firebase changes, you change one file. Every screen that needs sign-in uses the same class.</p></div>
<div class="cd"><span class="k">Why it matters later</span><b class="t">The same pattern for data</b><p>Tasks, events and news use <em>TaskRepository</em>, <em>EventRepository</em> and more, built the same way.</p></div>
</div></div>""")

# ---------- 14. Repository code ----------
add("AuthRepository", 3, head(3, "The repository: lib/data/auth_repository.dart", "It calls Firebase and turns Firebase errors into sentences a student understands.") + """<div class="code" style="font-size:16.5px;line-height:1.7"><span class="y">Future</span>&lt;<span class="m">User</span>&gt; signIn({<span class="y">required</span> <span class="m">String</span> email, <span class="y">required</span> <span class="m">String</span> password}) <span class="y">async</span> {
  <span class="y">try</span> {
    <span class="y">final</span> result = <span class="y">await</span> _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    <span class="y">return</span> result.user!;
  } <span class="y">on</span> <span class="m">FirebaseAuthException</span> <span class="y">catch</span> (e) {
    <span class="y">throw</span> <span class="m">AuthFailure</span>(_messageFor(e.code));   <span class="c">// e.g. 'invalid-credential'</span>
  }
}</div><div class="rule"><span>In words</span><p>Try to sign in. If Firebase refuses, throw an <b>AuthFailure</b> with a clear message for the screen.</p></div>""")

# ---------- 15. Screen code ----------
add("LoginScreen", 3, head(3, "The screen: lib/screens/auth/login_screen.dart", "The screen knows nothing about Firebase. It only calls the repository.") + """<div class="code" style="font-size:16.5px;line-height:1.7"><span class="y">Future</span>&lt;<span class="y">void</span>&gt; _logIn() <span class="y">async</span> {
  <span class="y">if</span> (!_formKey.currentState!.validate()) <span class="y">return</span>;   <span class="c">// 1. check on the device first</span>
  setState(() { _loading = <span class="y">true</span>; _errorMessage = <span class="y">null</span>; });  <span class="c">// 2. show the spinner</span>
  <span class="y">try</span> {
    <span class="y">await</span> _authRepository.signIn(                        <span class="c">// 3. ask the repository</span>
      email: _emailController.text,
      password: _passwordController.text,
    );
  } <span class="y">on</span> <span class="m">AuthFailure</span> <span class="y">catch</span> (e) {
    setState(() =&gt; _errorMessage = e.message);            <span class="c">// 4. show Firebase's answer</span>
  } <span class="y">finally</span> {
    <span class="y">if</span> (mounted) setState(() =&gt; _loading = <span class="y">false</span>);
  }
}</div>""")

# ---------- 16. Error codes ----------
add("Error messages", 3, head(3, "From Firebase error codes to clear messages", "Firebase answers with a short code. The repository turns each code into one sentence.") + """<div class="bc">
<table class="vs" style="font-size:18.5px"><thead><tr><th>Firebase code</th><th>What the student sees</th></tr></thead><tbody>
<tr><td><code>invalid-credential</code></td><td>Email or password is incorrect.</td></tr>
<tr><td><code>invalid-email</code></td><td>That email address is not valid.</td></tr>
<tr><td><code>user-disabled</code></td><td>This account has been disabled. Contact the registrar.</td></tr>
<tr><td><code>too-many-requests</code></td><td>Too many attempts. Please wait a minute and try again.</td></tr>
<tr><td><code>network-request-failed</code></td><td>No internet connection. Check your network and try again.</td></tr>
</tbody></table>
<div class="rule"><span>Note</span><p>New Firebase projects answer <code>invalid-credential</code> for a wrong password <b>and</b> an unknown email, so nobody can test which emails exist.</p></div></div>""")

# ---------- 17. Same pattern for data ----------
add("Next: live data", 3, head(3, "The same pattern replaces your sample data", "Next lab, the Tasks screen reads Firestore instead of a list in the code.") + """<div class="sidefig w" style="grid-template-columns:1.4fr 1fr"><div><div class="code" style="font-size:15.5px;line-height:1.7"><span class="c">// lib/data/task_repository.dart</span>
<span class="m">Stream</span>&lt;<span class="m">List</span>&lt;<span class="m">Task</span>&gt;&gt; watchTasks(<span class="m">String</span> classGroup) {
  <span class="y">return</span> <span class="m">FirebaseFirestore</span>.instance
      .collection(<span class="g">'tasks'</span>)
      .where(<span class="g">'classGroup'</span>, isEqualTo: classGroup)
      .orderBy(<span class="g">'dueAt'</span>)
      .snapshots()                       <span class="c">// live updates</span>
      .map((snap) =&gt; snap.docs
          .map((d) =&gt; <span class="m">Task</span>.fromFirestore(d.id, d.data()))
          .toList());
}</div></div>
<ol class="sfull xs">
<li><span class="sn">1</span><span>The screen swaps its sample list for <b>StreamBuilder</b> with this stream.</span></li>
<li><span class="sn">2</span><span>It shows four states: <b>loading</b>, <b>error</b>, <b>empty</b> and <b>data</b>.</span></li>
<li><span class="sn">3</span><span>A task added by a lecturer appears on every student's phone <b>at once</b>.</span></li>
</ol></div>""")

# ---------- 18. Problems ----------
add("Problems we met", 4, head(4, "Problems we met while building this, and the fix", "All of these happened on a Windows laptop during this setup.") + """<div class="bc">
<ol class="mist" style="grid-template-columns:1fr 1fr;gap:10px 16px">
<li><span class="x">Running scripts is disabled</span><span class="ar">→</span><span class="ok">Use firebase.cmd and flutterfire.bat</span></li>
<li><span class="x">flutterfire is not recognised</span><span class="ar">→</span><span class="ok">Add %LOCALAPPDATA%\\Pub\\Cache\\bin to PATH</span></li>
<li><span class="x">Detected dubious ownership (Flutter)</span><span class="ar">→</span><span class="ok">git config --global --add safe.directory C:/src/flutter</span></li>
<li><span class="x">No authorized accounts</span><span class="ar">→</span><span class="ok">Finish firebase login until it says Success</span></li>
<li><span class="x">No Firebase App '[DEFAULT]'</span><span class="ar">→</span><span class="ok">Await initializeApp before runApp</span></li>
<li><span class="x">Unable to locate Android SDK</span><span class="ar">→</span><span class="ok">Run in Chrome today; install Android Studio later</span></li>
<li><span class="x">Chrome shows the old version</span><span class="ar">→</span><span class="ok">Press Ctrl + Shift + R</span></li>
<li><span class="x">PERMISSION_DENIED</span><span class="ar">→</span><span class="ok">Sign in first; check the Security Rule</span></li>
</ol></div>""")

# ---------- 19–21. Quick checks ----------
QUIZ = [
    ("Which two values change from one student's project to another?",
     ["The Flutter version and the Dart version", "The Flutter project name and the Firebase project ID", "The package names in pubspec.yaml", "The code in main.dart"],
     1, "<b>Answer b.</b> The <b>project name</b> and the <b>Firebase project ID</b>. All other steps are the same."),
    ("Where should the Login screen send the email and password?",
     ["Straight to FirebaseAuth.instance", "To the Firebase console", "To AuthRepository.signIn()", "To main.dart"],
     2, "<b>Answer c.</b> Screens call a <b>repository</b>; only the repository talks to Firebase."),
    ("You type a wrong password and see \"Email or password is incorrect.\" What does it prove?",
     ["The app is not connected yet", "Firebase Authentication received the request and answered", "Firestore is in test mode", "The password field is broken"],
     1, "<b>Answer b.</b> The message is Firebase's answer, so the app and the project are <b>talking</b>."),
]
for q, (question, options, ok, why) in enumerate(QUIZ, start=1):
    opts = "".join(
        f'<li data-ok="{1 if k == ok else 0}"><span class="ol">{"abcd"[k]}</span><span>{o}</span></li>'
        for k, o in enumerate(options)
    )
    add(f"Quick check {q}", 0, f"""<header class="sh"><div class="tags"><span class="tag tag-exam">Quick check</span><span class="tag ">Question {q} of {len(QUIZ)}</span></div><h2>{question}</h2></header><ol class="opts">{opts}</ol><div class="mcq-foot"><button type="button" class="show mcq-show">Show answer</button><p class="why" hidden>{why}</p></div>""", kind="is-q")

# ---------- 22. Summary ----------
add("Summary", 0, """<header class="sh"><div class="tags"><span class="tag tag-recap">Summary</span></div><h2>Summary</h2></header><div class="bc"><ol class="sfull sm">
<li><span class="sn">1</span><span>You change only two values: your <b>Flutter project name</b> and your <b>Firebase project ID</b>.</span></li>
<li><span class="sn">2</span><span>Six steps: prepare the console → install the CLIs → add packages → <b>flutterfire configure</b> → initializeApp in main → run and test.</span></li>
<li><span class="sn">3</span><span>Screens never call Firebase. They call a <b>repository</b> in <em>lib/data/</em>, which turns Firebase errors into clear messages.</span></li>
<li><span class="sn">4</span><span>A Firebase error message on the Login screen <b>proves</b> the connection. Firestore stays in <b>production mode</b>.</span></li>
</ol></div>""")

# ---------- 23. End ----------
add("Next", 0, """
<div class="cover-top"><span>Firebase Lab complete</span><span>Mobile Application Development</span></div>
<div class="cover-mid"><p class="kicker">Next lab</p><h1 class="long">The AuthGate and the three roles</h1>
<p class="cover-sub">After log in, the app reads the user's profile from Firestore and opens the Student, Lecturer or Admin screens for that role.</p></div>
<div class="cover-row"><div><b>Homework</b><span>Connect your own CampusHub (steps 1–6) and show the Firebase error message on your Login screen</span></div></div>
""", kind="is-cover end")


def footer(k, n, topic):
    track = "".join(
        f'<i class="{"on" if t == topic else ("done" if topic and t < topic else "")}">{t}</i>'
        for t in range(1, 5)
    )
    return (f'<footer class="sf"><span>{FOOT}</span><span class="track">{track}</span>'
            f'<span class="sf-n">{k:02d}<em>/{n}</em></span></footer>')


def build(source_deck):
    src = pathlib.Path(source_deck).read_text(encoding="utf-8")
    start = src.index('<div class="stage" id="stage">') + len('<div class="stage" id="stage">')
    end = src.index('    </div>\n  </div>\n  <div class="progress"')
    n = len(SLIDES)
    parts = []
    for k, (title, topic, kind, inner) in enumerate(SLIDES, start=1):
        wrap_cls = "cover" if "is-cover" in kind else ("q-slide mcq" if kind == "is-q" else "")
        parts.append(
            f'<section class="slide {kind}" id="s{k}" data-title="{title}" aria-label="Slide {k}">'
            f'<div class="slide-in {wrap_cls}">{inner}</div>{footer(k, n, topic)}</section>'
        )
    out = src[:start] + "\n" + "\n".join(parts) + "\n" + src[end:]

    # Lab-specific additions: crest on the cover, phone screenshots.
    extra_css = """<style>
.crest{display:inline-flex;align-items:center;gap:12px}
.crest img{width:40px;height:40px;border-radius:50%;background:#fff;border:1px solid var(--line)}
.phones{display:flex;gap:18px;height:100%;max-height:430px;min-height:0;justify-content:center}
.phones img{height:100%;width:auto;border-radius:26px;border:6px solid #0E1726;background:#F7F7F4}
.deck.scroll .phones{height:430px}
</style>
</head>"""
    out = out.replace("</head>", extra_css, 1)
    out = re.sub(r"<title>.*?</title>", "<title>CampusHub Firebase Lab</title>", out, count=1)
    out = out.replace("<b>Firebase with Flutter</b>", "<b>CampusHub Firebase Lab</b>", 1)
    out = re.sub(r'<span class="count" id="count" aria-live="polite">1 / \d+</span>',
                 f'<span class="count" id="count" aria-live="polite">1 / {n}</span>', out, count=1)
    OUT.write_text(out, encoding="utf-8")
    print(f"Wrote {OUT} ({n} slides, {len(out) // 1024} KB)")


if __name__ == "__main__":
    build(sys.argv[1])
