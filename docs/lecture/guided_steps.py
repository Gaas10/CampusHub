"""Guided setup slides for the Chapter 7 lecture deck.

Every terminal step says WHERE to type the command, WHAT each command does,
how to CHECK it worked, and WHAT TO DO if it fails. Used by
build_full_lecture.py.
"""

TOPIC = "Topic 3 · Step-by-step setup"
UI_TOPIC = "Topic 4 · Connect the UI"
PROJECT_ID = "campushub-eca31"


def head(title, lead="", where_tag="", topic=TOPIC):
    tags = f'<span class="tag tag-recap">{topic}</span>'
    if where_tag:
        tags += f'<span class="tag ">{where_tag}</span>'
    lead_html = f'<p class="lead">{lead}</p>' if lead else ""
    return f'<header class="sh"><div class="tags">{tags}</div><h2>{title}</h2>{lead_html}</header>'


def where(kind):
    """The 'Where' bar under the title: which terminal to open."""
    if kind == "any":
        return ('<div class="where"><span class="wk">Where</span><b>Any terminal</b>'
                '<span>Windows: press <em>Start</em>, type <em>PowerShell</em>, press Enter. Mac: open <em>Terminal</em>.</span>'
                '<code class="pr">PS C:\\Users\\you&gt;</code></div>')
    if kind == "project":
        return ('<div class="where"><span class="wk">Where</span><b>Terminal in your project folder</b>'
                '<span>VS Code: <em>Terminal › New Terminal</em> (Ctrl + `)</span>'
                '<code class="pr">PS C:\\Users\\you\\campushub&gt;</code></div>')
    if kind == "main":
        return ('<div class="where"><span class="wk">Where</span><b>In VS Code</b>'
                '<span>Open <em>lib/main.dart</em>. Nothing to type in the terminal.</span></div>')
    raise ValueError(kind)


def cmds(rows):
    """rows: (command html, what it does html, check html or '')."""
    items = []
    for k, (cmd, what, check) in enumerate(rows, 1):
        ck = f'<span class="ck">✓ {check}</span>' if check else ""
        items.append(f'<li><span class="cn">{k}</span><code class="cl"><span class="m">$</span> {cmd}</code>'
                     f'<p>{what}{ck}</p></li>')
    return f'<ol class="cmds">{"".join(items)}</ol>'


def fails(rows, row=False):
    """rows: (what you see, what to do)."""
    items = "".join(f"<li><b>{see}</b><span>{do}</span></li>" for see, do in rows)
    cls = "fails row" if row else "fails"
    return f'<div class="{cls}"><span class="fk">If it fails</span><ul>{items}</ul></div>'


def term(lines):
    return ('<div class="term"><div class="bar"><i></i><i></i><i></i></div>'
            f'<pre>{lines}</pre></div>')


# ---------------------------------------------------------------- slides

def where_slide():
    return head("Where you type the commands",
                "Steps 1, 3a, 6 and 7 happen in the browser. The other steps use one of these two terminals.") + f"""<div class="bc">
<div class="cards c2 tight">
<div class="cd"><span class="k">Step 2 only · once per computer</span><b class="t">Any terminal</b>
<p>Windows: press <em>Start</em>, type <em>PowerShell</em>, press Enter. Mac: open <em>Terminal</em>. The folder does not matter.</p>
{term('<span class="g">PS C:\\Users\\hodan&gt;</span> npm install -g firebase-tools')}</div>
<div class="cd"><span class="k">Steps 3, 4 and 8 · every project</span><b class="t">Terminal in your project folder</b>
<p>Open the project in VS Code (<em>File › Open Folder</em>), then <em>Terminal › New Terminal</em>. Type <em>dir</em> to check.</p>
{term('<span class="g">PS C:\\Users\\hodan\\campushub&gt;</span> dir\nandroid  lib  web  <span class="y">pubspec.yaml</span>')}</div>
</div>
<div class="rule" style="margin-top:0"><span>Check</span><p>If <code>dir</code> does not show <b>pubspec.yaml</b>, you are in the wrong folder. Type <code>cd campushub</code> (your project name).</p></div>
</div>"""


def step2():
    return head("Step 2: install the command-line tools", "Do this once per computer, not once per project.", "Once per computer") + where("any") + f"""<div class="cols">
{cmds([
    ("npm install -g firebase-tools",
     "Installs the Firebase CLI, the <b>firebase</b> command. It needs Node.js.",
     "Check: <code>firebase --version</code> prints a number"),
    ("firebase login",
     "Links the CLI to your Google account. Answer the question, then sign in in the browser that opens.",
     "Wait for: Success! Logged in as …"),
    ("dart pub global activate flutterfire_cli",
     "Installs the FlutterFire CLI, the <b>flutterfire</b> command you use in step 3.",
     "Check: <code>flutterfire --version</code> prints a number"),
])}
{fails([
    ("npm is not recognised", "Install Node.js (LTS) from nodejs.org. Close the terminal and open a new one."),
    ("Running scripts is disabled on this system", "Type <code>firebase.cmd login</code>. Later use <code>flutterfire.bat</code> the same way."),
    ("flutterfire is not recognised", "Add <code>%LOCALAPPDATA%\\Pub\\Cache\\bin</code> to PATH, then open a new terminal."),
    ("The browser never says Success", "Run <code>firebase login --no-localhost</code> and paste the code it gives you."),
])}
</div>"""


def step3(fig):
    return head("Step 3: run flutterfire configure", "", "In the project folder") + where("project") + f"""<div class="sidefig w" style="grid-template-columns:minmax(0,1.15fr) minmax(0,1fr);gap:28px;align-items:start">
<div class="stack">
{cmds([
    (f"flutterfire configure --project=<span class=\"y\">{PROJECT_ID}</span> <span class=\"nw\">--platforms=android,web</span>",
     "Put <b>your</b> project ID in place of the yellow part (Project settings › Project ID). It registers an Android app and a web app in Firebase, then writes their settings into your project. On a Mac add <b>ios</b>.",
     "Ends with: lib/firebase_options.dart generated successfully"),
])}
{fails([
    ("pubspec.yaml not found", "Wrong folder. <code>cd</code> into your project and run it again."),
    ("Your project is not in the list", "<code>firebase login</code> with the Google account that owns the project."),
    ("flutterfire is not recognised", "Finish step 2, or type <code>flutterfire.bat configure …</code>"),
])}
</div>
{fig}
</div>"""


def step4():
    return head("Step 4: add the Firebase packages", "", "In the project folder") + where("project") + f"""<div class="cols" style="grid-template-columns:minmax(0,1.5fr) minmax(0,1fr)">
<div class="stack">
{cmds([
    ("flutter pub add firebase_core firebase_auth cloud_firestore",
     "Adds three lines under <b>dependencies:</b> in pubspec.yaml and downloads the packages.",
     "Ends with: Changed … dependencies!"),
    (f"flutterfire configure --project=<span class=\"y\">{PROJECT_ID}</span> <span class=\"nw\">--platforms=android,web</span>",
     "Runs again so the new packages are set up on every platform. If it asks to reuse the existing values, answer <b>yes</b>.",
     "Ends with: generated successfully"),
])}
<div class="rule"><span>Rule</span><p>Run <code>flutterfire configure</code> again whenever you add a Firebase package or a platform.</p></div>
</div>
<div class="stack">
<div class="pk"><span class="k">Always</span><b>firebase_core</b><p>Connects the app to the project.</p></div>
<div class="pk"><span class="k">Sign-in</span><b>firebase_auth</b><p>Email and password accounts.</p></div>
<div class="pk"><span class="k">Data</span><b>cloud_firestore</b><p>The database and live updates.</p></div>
{fails([
    ("Could not find pubspec.yaml", "Wrong folder: <code>cd</code> into your project."),
    ("version solving failed", "Run <code>flutter upgrade</code>, then the command again."),
])}
</div>
</div>"""


def step5_change():
    before = """<span class="c">// as flutter create made it</span>
<span class="y">import</span> <span class="g">'package:flutter/material.dart'</span>;

<span class="y">void</span> main() {
  runApp(<span class="y">const</span> <span class="m">MyApp</span>());
}

<span class="y">class</span> <span class="m">MyApp</span> <span class="y">extends</span> <span class="m">StatelessWidget</span> {
  <span class="c">// your app, theme and screens</span>
}"""
    after = """<span class="c">// connected to Firebase</span>
  <span class="y">import</span> <span class="g">'package:flutter/material.dart'</span>;
<span class="pl">+</span> <span class="y">import</span> <span class="g">'package:firebase_core/firebase_core.dart'</span>;
<span class="pl">+</span> <span class="y">import</span> <span class="g">'firebase_options.dart'</span>;

<span class="pl">~</span> <span class="y">Future</span>&lt;<span class="y">void</span>&gt; main() <span class="y">async</span> {
<span class="pl">+</span>   <span class="m">WidgetsFlutterBinding</span>.ensureInitialized();
<span class="pl">+</span>   <span class="y">await</span> <span class="m">Firebase</span>.initializeApp(
<span class="pl">+</span>     options: <span class="m">DefaultFirebaseOptions</span>.currentPlatform,
<span class="pl">+</span>   );
    runApp(<span class="y">const</span> <span class="m">MyApp</span>());       <span class="c">// your own app class</span>
  }

  <span class="y">class</span> <span class="m">MyApp</span> <span class="y">extends</span> <span class="m">StatelessWidget</span> {
    <span class="c">// unchanged</span>
  }"""
    return head("Step 5: change lib/main.dart",
                "A new project's main.dart looks like the left side. Add the lines marked <b>+</b>, change the line marked <b>~</b>, keep everything else.",
                "lib/main.dart") + f"""<div class="ba">
<div><span class="bk">Before</span><div class="code">{before}</div><div class="note"><b>Keep your own app class.</b> New projects call it <code>MyApp</code>; CampusHub calls it <code>CampusHubApp</code>. Your screens and theme do not change.</div></div>
<div><span class="bk on">After</span><div class="code">{after}</div></div>
</div>"""


def step5_explain():
    return head("Step 5: what each new line does", "", "lib/main.dart") + f"""<div class="cols">
<ol class="cmds lines">
<li><span class="cn">1</span><code class="cl">import 'package:firebase_core/firebase_core.dart';</code><p>Gives you the <b>Firebase</b> class.</p></li>
<li><span class="cn">2</span><code class="cl">import 'firebase_options.dart';</code><p>The settings file step 3 made: your project ID and app keys.</p></li>
<li><span class="cn">3</span><code class="cl">Future&lt;void&gt; main() async {{</code><p>main must <b>wait</b> for Firebase, so it becomes <b>async</b>.</p></li>
<li><span class="cn">4</span><code class="cl">WidgetsFlutterBinding.ensureInitialized();</code><p>Starts Flutter's engine before Firebase uses it.</p></li>
<li><span class="cn">5</span><code class="cl">await Firebase.initializeApp(options: …);</code><p>Connects to <b>your</b> project. <b>await</b> waits until it is ready, then runApp shows the first screen.</p></li>
</ol>
{fails([
    ("Target of URI doesn't exist: 'firebase_options.dart'", "Step 3 was not run in this project folder. Run it, then save main.dart again."),
    ("Undefined name 'Firebase'", "Step 4 is missing: <code>flutter pub add firebase_core</code>"),
    ("'await' can only be used in async functions", "Write <code>Future&lt;void&gt; main() async</code> (line 3)."),
    ("No Firebase App '[DEFAULT]' has been created", "<b>await</b> is missing, or initializeApp comes after runApp."),
])}
</div>"""


def step8(splash, login):
    return head("Step 8: run the app and prove the connection", "", "In the project folder") + where("project") + f"""<div class="sidefig" style="grid-template-columns:minmax(0,1.25fr) minmax(0,1fr);gap:28px;align-items:start">
<div class="stack">
{cmds([
    ("flutter analyze", "Reads your code and lists mistakes, without running it.", "Says: No issues found!"),
    ("flutter run -d chrome", "Builds the app and opens it in Chrome. The first build takes one or two minutes. On a phone: <code>flutter run</code>.", "Splash with the crest, then Login"),
])}
<div class="tests">
<div><span class="k bad">Test 1 · wrong password</span><p>Red message <b>"Email or password is incorrect."</b> Firebase checked it.</p></div>
<div><span class="k okk">Test 2 · a user from step 6</span><p>The right password shows <b>"Logged in as …"</b> at the bottom.</p></div>
</div>
</div>
<div class="fig"><div class="phones"><img src="{splash}" alt="CampusHub splash screen with the university crest"><img src="{login}" alt="CampusHub login screen showing Email or password is incorrect"></div><p class="cap"><span class="real">Real screenshots</span>&nbsp;&nbsp;Our CampusHub in Chrome</p></div>
</div>"""


def works_now():
    return head("What works now, and what comes next", "Answers to the three questions students always ask after step 8.") + """<div class="bc"><div class="cards c3 tight">
<div class="cd"><span class="k">Works now</span><b class="t">Real sign-in</b><p>The Login screen checks the email and password with <em>Firebase Authentication</em>. A wrong password shows the red message. A user you added in step 6 sees <em>Logged in as …</em></p></div>
<div class="cd"><span class="k">Next lab</span><b class="t">Opening Home</b><p>After a correct login the app stays on Login for now. Next lab the <em>AuthGate</em> reads the user's role from Firestore and opens the Student, Lecturer or Admin home.</p></div>
<div class="cd"><span class="k">The database</span><b class="t">Its name is (default)</b><p>You do not name it. Firestore calls the first database <em>(default)</em>. It lives in Google's cloud, <em>not</em> in your project folder. The app finds it through the project ID in firebase_options.dart.</p></div>
</div></div>"""


def files_changed():
    rows = [
        ("pubspec.yaml", "chg", "Changed", "Step 4: three Firebase packages"),
        ("firebase.json", "new", "New", "Step 3: made by flutterfire"),
        ("android/app/google-services.json", "new", "New", "Step 3: Android settings, made by flutterfire"),
        ("lib/firebase_options.dart", "new", "New", "Step 3: your project ID and keys. <b>Never edit by hand</b>"),
        ("lib/main.dart", "chg", "Changed", "Step 5: five lines"),
        ("lib/data/auth_repository.dart", "you", "You add", "Topic 4: the only file that calls Firebase Auth"),
        ("lib/screens/auth/login_screen.dart", "chg", "Changed", "Topic 4: the button calls the repository"),
    ]
    li = "".join(f'<li><code>{p}</code><span class="bd {c}">{b}</span><span>{n}</span></li>' for p, c, b, n in rows)
    return head("What changed in your project folder", "Everything else, your screens and your design, stays as it was.") + f"""<div class="bc">
<ul class="tree">{li}</ul>
<div class="rule"><span>No database file</span><p>Steps 6 and 7 add nothing to your folder. Authentication and Firestore live in the Firebase console.</p></div>
</div>"""


def your_login():
    code = """<span class="c">// 1. at the top of your login screen file</span>
<span class="y">import</span> <span class="g">'../../data/auth_repository.dart'</span>;

<span class="c">// 2. inside your _LoginScreenState class</span>
<span class="y">final</span> _authRepository = <span class="m">AuthRepository</span>();
<span class="y">bool</span> _loading = <span class="y">false</span>;
<span class="m">String</span>? _errorMessage;

<span class="c">// 3. paste _logIn() from the last slide</span>

<span class="c">// 4. your button</span>
<span class="m">FilledButton</span>(
  onPressed: _loading ? <span class="y">null</span> : _logIn,
  child: <span class="y">const</span> <span class="m">Text</span>(<span class="g">'Log in'</span>),
),

<span class="c">// 5. under your fields</span>
<span class="y">if</span> (_errorMessage != <span class="y">null</span>) <span class="m">Text</span>(_errorMessage!),"""
    return head("Your own Login screen: what to change", "Your design stays. You only connect the button to the repository.", topic=UI_TOPIC) + f"""<div class="cols" style="grid-template-columns:minmax(0,1fr) minmax(0,1.15fr)">
<ol class="sfull xs">
<li><span class="sn">1</span><span>Copy <b>lib/data/auth_repository.dart</b> from CampusHub into the same place in your project. Change nothing in it.</span></li>
<li><span class="sn">2</span><span>In your Login screen's State class, add the <b>three fields</b>.</span></li>
<li><span class="sn">3</span><span>Paste the <b>_logIn()</b> method from the last slide.</span></li>
<li><span class="sn">4</span><span>Point your Log in button to <b>_logIn</b>.</span></li>
<li><span class="sn">5</span><span>Show <b>_errorMessage</b> under the fields.</span></li>
<div class="note"><b>Needed:</b> your fields sit in a <code>Form</code> with <code>_formKey</code> and two <code>TextEditingController</code>s. Add them if your sample UI has none.</div>
</ol>
<div class="code sm">{code}</div>
</div>"""


def login_code():
    """The LoginScreen code slide, now including the success message."""
    return head("The screen: lib/screens/auth/login_screen.dart", "The screen knows nothing about Firebase. It only calls the repository.", topic=UI_TOPIC) + """<div class="code sm"><span class="y">Future</span>&lt;<span class="y">void</span>&gt; _logIn() <span class="y">async</span> {
  <span class="y">if</span> (!_formKey.currentState!.validate()) <span class="y">return</span>;          <span class="c">// 1. check on the device first</span>
  setState(() { _loading = <span class="y">true</span>; _errorMessage = <span class="y">null</span>; });  <span class="c">// 2. show the spinner</span>
  <span class="y">try</span> {
    <span class="y">final</span> user = <span class="y">await</span> _authRepository.signIn(           <span class="c">// 3. ask the repository</span>
      email: _emailController.text,
      password: _passwordController.text,
    );
    <span class="y">if</span> (!mounted) <span class="y">return</span>;
    <span class="m">ScaffoldMessenger</span>.of(context).showSnackBar(                <span class="c">// 4a. success</span>
      <span class="m">SnackBar</span>(content: <span class="m">Text</span>(<span class="g">'Logged in as ${user.email}'</span>)),
    );
  } <span class="y">on</span> <span class="m">AuthFailure</span> <span class="y">catch</span> (e) {
    setState(() =&gt; _errorMessage = e.message);                   <span class="c">// 4b. Firebase said no</span>
  } <span class="y">finally</span> {
    <span class="y">if</span> (mounted) setState(() =&gt; _loading = <span class="y">false</span>);
  }
}</div>"""


def repo_code():
    return head("The repository: lib/data/auth_repository.dart", "It calls Firebase and turns Firebase errors into sentences a student understands.", topic=UI_TOPIC) + """<div class="code sm"><span class="c">// final _auth = FirebaseAuth.instance;  (a field of AuthRepository)</span>
<span class="y">Future</span>&lt;<span class="m">User</span>&gt; signIn({<span class="y">required</span> <span class="m">String</span> email, <span class="y">required</span> <span class="m">String</span> password}) <span class="y">async</span> {
  <span class="y">try</span> {
    <span class="y">final</span> result = <span class="y">await</span> _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    <span class="y">return</span> result.user!;
  } <span class="y">on</span> <span class="m">FirebaseAuthException</span> <span class="y">catch</span> (e) {
    <span class="y">throw</span> <span class="m">AuthFailure</span>(_messageFor(e.code));   <span class="c">// e.g. 'invalid-credential'</span>
  }
}</div><div class="rule"><span>In words</span><p>Try to sign in. If Firebase refuses, throw an <b>AuthFailure</b> with a clear message for the screen.</p></div>"""


CSS = r"""
/* Guided steps */
.where{display:flex;flex-wrap:wrap;align-items:center;gap:8px 16px;padding:12px 18px;border-radius:14px;border:1px solid var(--accent-line);background:var(--accent-soft);font-size:16.5px;line-height:1.4}
.where .wk{font:600 11.5px var(--font-body);letter-spacing:.12em;text-transform:uppercase;color:var(--accent)}
.where b{font-weight:600}
.where span{color:var(--muted)}
.where em{font-style:normal;font-weight:600;color:var(--ink)}
.slide .where .pr{margin-left:auto;font:500 14px var(--font-mono);background:#1E2233;color:#C3E88D;padding:6px 12px;border-radius:8px;white-space:nowrap}
.cols{display:grid;grid-template-columns:minmax(0,1.4fr) minmax(0,1fr);gap:24px;flex:1;min-height:0;align-items:start}
.stack{display:flex;flex-direction:column;gap:14px;min-width:0}
.stack .rule{margin-top:0;padding:14px 20px}.stack .rule p{font-size:17px}
.cmds{list-style:none;display:flex;flex-direction:column;gap:10px;margin:0;padding:0;min-width:0}
.cmds li{display:grid;grid-template-columns:28px minmax(0,1fr);column-gap:14px;padding:10px 16px;border-radius:16px;background:var(--raised)}
.cmds .cn{grid-row:span 2;width:28px;height:28px;border-radius:50%;background:var(--accent);color:var(--accent-ink);display:grid;place-items:center;font:600 13px var(--font-body)}
.slide .cmds .cl{display:block;font:500 15px/1.5 var(--font-mono);background:#1E2233;color:#EEFFFF;padding:7px 12px;border-radius:9px;white-space:pre-wrap;word-break:break-word}
.cmds .cl .m{color:#82AAFF}.cmds .nw{white-space:nowrap}
.slide .code,.slide .cmds .cl,.term pre{font-variant-ligatures:none}.cmds .cl .y{color:#FFCB6B}
.cmds p{font-size:15.5px;line-height:1.4;color:var(--muted);margin:5px 0 0}
.cmds p b{color:var(--ink);font-weight:600}
.cmds .ck{display:block;color:var(--ok);font-weight:500;margin-top:3px}
.cmds.lines li{padding:8px 14px}
.fails{border-radius:16px;background:var(--warn-soft);padding:16px 18px;display:flex;flex-direction:column;gap:10px;min-width:0}
.fails .fk{font:600 11.5px var(--font-body);letter-spacing:.12em;text-transform:uppercase;color:var(--warn)}
.fails ul{list-style:none;margin:0;padding:0;display:flex;flex-direction:column;gap:10px}
.fails li{display:flex;flex-direction:column;gap:2px;font-size:15px;line-height:1.4}
.fails li b{font-weight:600;color:var(--ink)}
.fails li span{color:var(--muted)}
.fails.row ul{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:12px}
.term{background:#1E2233;border-radius:12px;overflow:hidden;margin-top:6px}
.term .bar{display:flex;gap:6px;padding:9px 12px;background:#161a28}
.term .bar i{width:9px;height:9px;border-radius:50%;background:#3b4262}
.term pre{margin:0;padding:12px 14px;font:500 14.5px/1.6 var(--font-mono);color:#EEFFFF;white-space:pre-wrap}
.term .g{color:#C3E88D}.term .y{color:#FFCB6B}
.pk{padding:12px 16px;border-radius:14px;background:var(--raised);display:grid;grid-template-columns:auto 1fr;column-gap:12px;align-items:baseline}
.pk .k{grid-column:1/-1;font:600 11px var(--font-body);letter-spacing:.12em;text-transform:uppercase;color:var(--accent)}
.pk b{font:600 19px var(--font-display);letter-spacing:-.01em}
.pk p{font-size:14.5px;color:var(--muted);margin:0}
.ba{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1.25fr);gap:20px;flex:1;min-height:0}
.ba>div{display:flex;flex-direction:column;gap:8px;min-width:0}
.ba .bk{font:600 11.5px var(--font-body);letter-spacing:.12em;text-transform:uppercase;color:var(--faint)}
.ba .bk.on{color:var(--ok)}
.ba .code{flex:1;font-size:14px;line-height:1.55;padding:16px 20px}
.code .pl{color:#5cdca6;font-weight:700}
.slide .code.sm{font-size:14px;line-height:1.5;padding:16px 22px}
.slide.is-guided .slide-in{gap:16px}
.slide.is-guided .sh h2{font-size:40px}
.slide.is-guided .lead{font-size:19px}
.note{padding:12px 16px;border-radius:14px;background:var(--accent-soft);font-size:15px;line-height:1.45;color:var(--muted);list-style:none}
.note b{color:var(--ink)}
.slide[data-title="First rule"] .code{font-size:14.5px;line-height:1.55}
.tests{display:grid;grid-template-columns:1fr 1fr;gap:10px}
.tests>div{padding:12px 16px;border-radius:14px;background:var(--raised)}
.tests .k{font:600 11px var(--font-body);letter-spacing:.1em;text-transform:uppercase}
.tests .k.bad{color:var(--warn)}.tests .k.okk{color:var(--ok)}
.tests p{font-size:15px;line-height:1.4;color:var(--muted);margin:4px 0 0}
.tests p b{color:var(--ink)}
.slide .phones{max-height:380px}
.tree{list-style:none;margin:0;padding:0;display:flex;flex-direction:column;gap:8px}
.tree li{display:grid;grid-template-columns:minmax(0,1.1fr) 96px minmax(0,1.3fr);gap:16px;align-items:center;padding:8px 18px;border-radius:14px;background:var(--raised);font-size:16px;color:var(--muted)}
.tree li b{color:var(--ink)}
.slide .tree code{font:500 15px var(--font-mono);background:none;padding:0;color:var(--ink)}
.bd{justify-self:start;font:600 11px var(--font-body);letter-spacing:.08em;text-transform:uppercase;padding:4px 10px;border-radius:999px}
.bd.new{background:var(--ok-soft);color:var(--ok)}
.bd.chg{background:var(--exam-soft);color:var(--exam)}
.bd.you{background:var(--accent-soft);color:var(--accent)}
@media (max-width:899px){
 .cols,.ba,.tests,.fails.row ul{grid-template-columns:minmax(0,1fr)!important}
 .slide .where .pr{margin-left:0}
 .tree li{grid-template-columns:minmax(0,1fr)}
 .slide .tree code{word-break:break-all}
 .slide .code.sm,.ba .code{white-space:pre-wrap;word-break:break-word;font-size:12.5px;padding:14px}
}
"""


# ------------------------------------------------ installing what is missing
REQ_TOPIC = "Topic 2 · Requirements"


def install_node():
    web = """<div class="stack">
<div class="howto"><span class="k">Or from the website</span><ol>
<li>Open <b>nodejs.org</b> and download the <b>LTS</b> version (Windows Installer, <em>.msi</em>; Mac: <em>.pkg</em>).</li>
<li>Run it. Click <b>Next</b> and keep every default. <em>Add to PATH</em> stays on.</li>
<li>Click <b>Finish</b>. Close every terminal and VS Code, then open a new terminal.</li>
</ol></div>
""" + fails([
        ("npm is not recognised after installing", "Close <b>every</b> terminal and VS Code. Still failing: restart."),
        ("Running scripts is disabled (npm.ps1)", "Type <code>npm.cmd -v</code>, and <code>npm.cmd install …</code> in step 2."),
    ]) + "</div>"
    return head("Install what is missing: Node.js and npm",
                "Most students are missing this one. npm comes inside Node.js.",
                "Before step 2", topic=REQ_TOPIC) + where("any") + f"""<div class="cols" style="grid-template-columns:minmax(0,1.15fr) minmax(0,1fr)">
{cmds([
    ("node -v", "Is Node.js already installed? If it prints a version, such as <b>v22.12.0</b>, skip this slide.", ""),
    ("winget install OpenJS.NodeJS.LTS", "Installs Node.js LTS, with npm, on Windows 10 or 11. No winget? Use the website instead.", ""),
    ("npm -v", "Type it in a <b>new</b> terminal to check that npm is ready.", "Prints a version, such as 10.9.0"),
])}
{web}
</div>"""


def install_rest():
    rows = [
        ("Git", "git --version", "git-scm.com, or <code>winget install Git.Git</code>. Flutter needs it."),
        ("Flutter SDK", "flutter --version", r"docs.flutter.dev › Get started. Unzip to <code>C:\src\flutter</code>, add <code>C:\src\flutter\bin</code> to PATH."),
        ("VS Code", "code --version", "code.visualstudio.com, then <b>Extensions › Flutter</b>."),
        ("Firebase CLI", "firebase --version", "<code>npm install -g firebase-tools</code>, then <code>firebase login</code> (step 2)."),
        ("FlutterFire CLI", "flutterfire --version", "<code>dart pub global activate flutterfire_cli</code> (step 2)."),
        ("A Flutter project", "dir shows pubspec.yaml", "<code>flutter create campushub</code>, then <code>cd campushub</code>."),
        ("A test device", "flutter devices", "Chrome is enough for this lecture. Android: Android Studio, later."),
    ]
    trs = "".join(f"<tr><td><b>{a}</b></td><td><code>{b}</code></td><td>{c}</td></tr>" for a, b, c in rows)
    return head("Install what is missing: the other tools",
                "Run the check in any terminal. Only install what fails.",
                "Before step 1", topic=REQ_TOPIC) + f"""<div class="bc" style="gap:14px">
<table class="vs inst"><thead><tr><th>You need</th><th>Check</th><th>If it is missing</th></tr></thead><tbody>{trs}</tbody></table>
<div class="rule"><span>Order</span><p>Git → Flutter → VS Code → Node.js → Firebase CLI → FlutterFire CLI. Open a <b>new</b> terminal after each install.</p></div>
</div>"""


def add_to_path():
    prompt = r'<span class="g">PS C:\Users\hodan&gt;</span>'
    t1 = term("\n".join([f"{prompt} flutter --version", "Flutter 3.x • channel stable",
                         f"{prompt} flutterfire --version", "1.x.x"]))
    return head("How to add a folder to PATH (Windows)",
                "PATH is the list of folders where Windows looks for commands. If a command is <em>not recognised</em>, its folder is missing.",
                "Windows", topic=REQ_TOPIC) + rf"""<div class="cols" style="grid-template-columns:minmax(0,1.2fr) minmax(0,1fr)">
<ol class="sfull xs">
<li><span class="sn">1</span><span>Press <b>Start</b>, type <b>environment</b>, open <b>Edit the system environment variables</b>.</span></li>
<li><span class="sn">2</span><span>Click <b>Environment Variables…</b></span></li>
<li><span class="sn">3</span><span>Under <b>User variables</b>, select <b>Path</b>, click <b>Edit</b>.</span></li>
<li><span class="sn">4</span><span>Click <b>New</b> and paste the folder (right).</span></li>
<li><span class="sn">5</span><span>Click <b>OK</b> three times.</span></li>
<li><span class="sn">6</span><span>Close <b>every</b> terminal and VS Code, open a new terminal, and check.</span></li>
</ol>
<div class="stack">
<div class="howto"><span class="k">Folders to add</span><ul class="paths">
<li><code>C:\src\flutter\bin</code><span>flutter and dart</span></li>
<li><code>%LOCALAPPDATA%\Pub\Cache\bin</code><span>flutterfire</span></li>
</ul><p>Node.js adds its own folder during install.</p></div>
<div><span class="k okk">Check in a new terminal</span>{t1}</div>
</div>
</div>"""


CSS += r"""
.howto{padding:14px 18px;border-radius:16px;background:var(--raised);display:flex;flex-direction:column;gap:8px}
.howto .k,.stack .k{font:600 11.5px var(--font-body);letter-spacing:.12em;text-transform:uppercase;color:var(--accent)}
.stack .k.okk{color:var(--ok)}
.howto ol{list-style:decimal;margin:0;padding-left:22px;display:flex;flex-direction:column;gap:6px;font-size:15.5px;line-height:1.45;color:var(--muted)}
.howto ol b,.howto em{color:var(--ink);font-style:normal;font-weight:600}
.howto p{margin:0;font-size:14.5px;color:var(--muted)}
.paths{list-style:none;margin:0;padding:0;display:flex;flex-direction:column;gap:6px}
.paths li{display:flex;flex-wrap:wrap;align-items:baseline;gap:4px 12px;font-size:14.5px;color:var(--muted)}
.slide .paths code{font:500 15px var(--font-mono);color:var(--ink);background:var(--surface);padding:3px 8px;border-radius:6px}
.slide .vs.inst{font-size:16px}
.slide .vs.inst td{padding:9px 14px;vertical-align:top;line-height:1.4}
.slide .vs.inst th{padding:0 14px 10px}
.slide .vs.inst td:first-child{width:18%;color:var(--ink)}
.slide .vs.inst td:nth-child(2){width:24%}
.slide .vs.inst td:nth-child(3){color:var(--muted)}
@media (max-width:899px){.slide .vs.inst td:first-child,.slide .vs.inst td:nth-child(2){width:auto}}
"""
