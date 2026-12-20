"""Builds the updated Chapter 7 lecture deck.

Takes the original lecture deck (first argument), keeps its slides, design and
real console screenshots, and adds the new guiding slides from build_lab_deck.py:
the two values to change, step 8 (run and prove the connection), how the UI
talks to Firebase, and the problems met while building CampusHub.

    python docs/lecture/build_full_lecture.py "<path to the original lecture deck .html>"

Output: docs/lecture/firebase-with-flutter-lecture-updated.html
"""
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import build_lab_deck as lab  # noqa: E402  (reuses the new slides and images)
import guided_steps as gs  # noqa: E402  (where / what / if it fails, per step)

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "docs" / "lecture" / "firebase-with-flutter-lecture-updated.html"
FOOT = "Chapter 7 · Firebase Lecture · Connecting CampusHub"


def original_slides(src):
    """Returns {n: inner html of slide n} from the original deck."""
    found = {}
    for m in re.finditer(r'<section class="slide[^"]*" id="s(\d+)"[^>]*>(.*?)<footer class="sf">', src, re.S):
        found[int(m.group(1))] = m.group(2)
    return found


def lab_slide(title):
    for t, _topic, kind, inner in lab.SLIDES:
        if t == title:
            return kind, inner
    raise KeyError(title)


# Lab topic tags → topics of the full lecture.
RETAG = {
    "Topic 1 · Before you start": "Topic 2 · Requirements",
    "Topic 2 · Setup": "Topic 3 · Step-by-step setup",
    "Topic 3 · Connect the UI": "Topic 4 · Connect the UI",
    "Topic 4 · Check and fix": "Topic 5 · Security and problems",
}


def retag(html):
    for old, new in RETAG.items():
        html = html.replace(old, new)
    return html


def must_replace(html, old, new):
    assert old in html, f"not found: {old[:60]}"
    return html.replace(old, new)


def build(source_deck):
    src = pathlib.Path(source_deck).read_text(encoding="utf-8")
    orig = original_slides(src)
    assert len(orig) == 23, len(orig)
    slides = []  # (data-title, topic 0-5, kind, inner)

    def keep(n, title, topic, kind=""):
        inner = orig[n].split(">", 1)[1]  # drop the opening <div class="slide-in ...">
        inner = inner[: inner.rindex("</div>")]
        inner = inner.replace("Topic 4 · Security and problems", "Topic 5 · Security and problems")
        slides.append((title, topic, kind, inner))

    def new(title, topic, inner, kind=""):
        slides.append((title, topic, kind, retag(inner)))

    # ---- Introduction ----
    cover = f"""
<div class="cover-top"><span>Mobile Application Development with Flutter</span><span>Chapter 7 · Firebase Lecture</span></div>
<div class="cv">
  <div class="cv-text">
    <p class="kicker">Chapter 7 · Firebase Lecture</p>
    <h1 class="cv-title">Firebase with Flutter<span>Connecting CampusHub</span></h1>
    <p class="cv-sub">What Firebase is, what you need, and the clear steps to connect a Flutter project, then prove the connection from the Login screen.</p>
    <div class="cv-facts">
      <div><b>8</b><span>steps, from the console to a running app</span></div>
      <div><b>2</b><span>services: Authentication and Firestore</span></div>
      <div><code>campushub-eca31</code><span>our real Firebase project</span></div>
    </div>
  </div>
  <div class="cv-art">
    <div class="cv-ring"><img src="{lab.LOGO}" alt="East Africa University logo"></div>
    <p><b>East Africa University</b>Galkayo Campus</p>
  </div>
</div>"""
    slides.append(("Cover", 0, "is-cover", cover))

    new("Plan", 0, """<header class="sh"><div class="tags"><span class="tag tag-recap">Introduction</span></div><h2>Today's plan</h2></header><div class="bc">
<ol class="agenda">
<li><span class="an">01</span><b>What is Firebase?</b><span>How it works and what it offers.</span></li>
<li><span class="an">02</span><b>Requirements</b><span>What you need, and the two values you change.</span></li>
<li><span class="an">03</span><b>Eight steps</b><span>Where to type each command, what it does, and what to do if it fails.</span></li>
<li><span class="an">04</span><b>Connect the UI</b><span>How a screen talks to Firebase through a repository.</span></li>
<li><span class="an">05</span><b>Security and problems</b><span>A first rule, and the errors we met.</span></li>
</ol></div>""")

    new("Objectives", 0, """<header class="sh"><div class="tags"><span class="tag tag-recap">Introduction</span></div><h2>Learning objectives</h2><p class="lead">By the end of this lecture you will be able to:</p></header><div class="bc">
<ol class="sfull sm">
<li><span class="sn">1</span><span>Explain what Firebase is, how a Flutter app talks to it, and what it offers.</span></li>
<li><span class="sn">2</span><span>List the requirements, and the two values that change from one project to another.</span></li>
<li><span class="sn">3</span><span>Connect a new or existing Flutter project to Firebase <b>step by step</b>, and prove the connection.</span></li>
<li><span class="sn">4</span><span>Turn on Email/Password sign-in and create a Cloud Firestore database in <b>production mode</b>.</span></li>
<li><span class="sn">5</span><span>Explain how a screen talks to Firebase through a <b>repository</b>, and fix the common setup errors.</span></li>
</ol></div>""")

    # ---- Topic 1: What is Firebase? ----
    keep(3, "What is Firebase?", 1)
    keep(4, "How it works", 1)
    keep(5, "What it offers", 1)

    # ---- Topic 2: Requirements ----
    keep(6, "Requirements", 2)
    new("Install Node.js", 2, gs.install_node(), kind="is-guided")
    new("Install the other tools", 2, gs.install_rest(), kind="is-guided")
    new("Add to PATH", 2, gs.add_to_path(), kind="is-guided")
    keep(7, "New or existing", 2)
    new("Start and finish", 2, lab_slide("Start and finish")[1])
    new("Your two values", 2, lab_slide("Your two values")[1])

    # ---- Topic 3: Step-by-step setup (original 7 steps + step 8) ----
    keep(8, "Step 1", 3)
    new("Where to type", 3, gs.where_slide(), kind="is-guided")
    new("Step 2", 3, gs.step2(), kind="is-guided")
    keep(10, "Step 3a", 3)
    fig3 = re.search(r'<div class="fig">.*?<p class="cap">.*?</p></div>', orig[11], re.S).group(0)
    new("Step 3b", 3, gs.step3(fig3), kind="is-guided")
    new("Step 4", 3, gs.step4(), kind="is-guided")
    new("Step 5", 3, gs.step5_change(), kind="is-guided")
    new("Step 5 explained", 3, gs.step5_explain(), kind="is-guided")
    keep(14, "Step 6", 3)
    step7 = must_replace(orig[15],
        '<div class="rule warn"><span>Caution</span><p>Never choose <b>test mode</b>: anyone on the internet can read and write your data for 30 days.</p></div>',
        '<div class="duo"><div class="rule warn"><span>Caution</span><p>Never choose <b>test mode</b>: anyone on the internet can read and write your data for 30 days.</p></div>'
        '<div class="rule"><span>Its name</span><p>You do not name it. Firestore calls it <b>(default)</b>. No file is added to your project.</p></div></div>')
    orig[15] = step7
    keep(15, "Step 7", 3)
    new("Step 8", 3, gs.step8(lab.SPLASH, lab.LOGIN), kind="is-guided")
    new("What works now", 3, gs.works_now(), kind="is-guided")
    new("Files changed", 3, gs.files_changed(), kind="is-guided")

    # ---- Topic 4: Connect the UI ----
    new("How the UI talks to Firebase", 4, lab_slide("How the UI talks to Firebase")[1], kind="is-guided")
    new("AuthRepository", 4, gs.repo_code(), kind="is-guided")
    new("LoginScreen", 4, gs.login_code(), kind="is-guided")
    new("Your Login screen", 4, gs.your_login(), kind="is-guided")
    for t in ["Error messages", "Next: live data"]:
        new(t, 4, lab_slide(t)[1], kind="is-guided")

    # ---- Topic 5: Security and problems ----
    orig[16] = orig[16].replace('<div class="code" style="font-size:16px;line-height:1.6">', '<div class="code" style="font-size:14.5px;line-height:1.5">')
    keep(16, "First rule", 5)
    new("Common problems", 5, """<header class="sh"><div class="tags"><span class="tag tag-recap">Topic 5 · Security and problems</span></div><h2>Common problems and fixes</h2><p class="lead">Most of these happened while we built CampusHub on a Windows laptop.</p></header><div class="bc">
<ol class="mist" style="grid-template-columns:1fr 1fr;gap:10px 16px">
<li><span class="x">"No Firebase App '[DEFAULT]' has been created"</span><span class="ar">→</span><span class="ok">Await Firebase.initializeApp() before runApp</span></li>
<li><span class="x">flutterfire is not recognised</span><span class="ar">→</span><span class="ok">Add %LOCALAPPDATA%\\Pub\\Cache\\bin to PATH</span></li>
<li><span class="x">Running scripts is disabled</span><span class="ar">→</span><span class="ok">Use firebase.cmd and flutterfire.bat</span></li>
<li><span class="x">No authorized accounts</span><span class="ar">→</span><span class="ok">Finish firebase login until it says Success</span></li>
<li><span class="x">Detected dubious ownership (Flutter)</span><span class="ar">→</span><span class="ok">git config --global --add safe.directory C:/src/flutter</span></li>
<li><span class="x">Your project is not in the list</span><span class="ar">→</span><span class="ok">firebase login with the account that owns it</span></li>
<li><span class="x">PERMISSION_DENIED</span><span class="ar">→</span><span class="ok">Sign the user in; check the rule allows the action</span></li>
<li><span class="x">Unable to locate Android SDK</span><span class="ar">→</span><span class="ok">Run in Chrome; install Android Studio later</span></li>
<li><span class="x">Works on Android, fails on iOS</span><span class="ar">→</span><span class="ok">Run flutterfire configure again with ios (on a Mac)</span></li>
<li><span class="x">Chrome shows the old version</span><span class="ar">→</span><span class="ok">Press Ctrl + Shift + R</span></li>
</ol></div>""")

    # ---- Quick checks: original 4 + 2 new ----
    for n in (18, 19, 20, 21):
        keep(n, f"Quick check {n - 17}", 0, "is-q")
    for t in ("Quick check 2", "Quick check 3"):
        kind, inner = lab_slide(t)
        slides.append((f"Quick check {len([s for s in slides if s[2] == 'is-q']) + 1}", 0, kind, inner))
    total_q = len([s for s in slides if s[2] == "is-q"])
    q = 0
    for k, s in enumerate(slides):
        if s[2] == "is-q":
            q += 1
            inner = re.sub(r"Question \d+ of \d+", f"Question {q} of {total_q}", s[3])
            slides[k] = (s[0], s[1], s[2], inner)

    new("Summary", 0, """<header class="sh"><div class="tags"><span class="tag tag-recap">Summary</span></div><h2>Summary</h2></header><div class="bc"><ol class="sfull sm">
<li><span class="sn">1</span><span>Firebase is Google's Backend as a Service: FlutterFire packages instead of an API, protected by Security Rules.</span></li>
<li><span class="sn">2</span><span>Requirements: Google account, Flutter, Node.js, Firebase CLI, FlutterFire CLI, a test device. You change only your <b>project name</b> and <b>Firebase project ID</b>.</span></li>
<li><span class="sn">3</span><span>Eight steps: create project → install CLIs → flutterfire configure → add packages → initializeApp in main → enable Email/Password → create Firestore → <b>run and prove</b>.</span></li>
<li><span class="sn">4</span><span>Screens never call Firebase. They call a <b>repository</b>, which turns Firebase errors into clear messages.</span></li>
<li><span class="sn">5</span><span>The Firestore location cannot change; never use test mode.</span></li>
</ol></div>""")

    new("Next", 0, """
<div class="cover-top"><span>Firebase Lecture complete</span><span>Mobile Application Development</span></div>
<div class="cover-mid"><p class="kicker">Next lab</p><h1 class="long">The AuthGate and the three roles</h1>
<p class="cover-sub">After log in, the app reads the user's profile from Firestore and opens the Student, Lecturer or Admin screens for that role. Then the task list updates live from Firestore.</p></div>
<div class="cover-row"><div><b>Homework</b><span>Connect your own CampusHub (steps 1–8) and show the Firebase error message on your Login screen</span></div></div>
""", kind="is-cover end")

    # ---- Assemble ----
    n = len(slides)
    parts = []
    for k, (title, topic, kind, inner) in enumerate(slides, start=1):
        wrap_cls = "cover" if "is-cover" in kind else ("q-slide mcq" if kind == "is-q" else "")
        track = "".join(
            f'<i class="{"on" if t == topic else ("done" if topic and t < topic else "")}">{t}</i>' for t in range(1, 6)
        )
        foot = (f'<footer class="sf"><span>{FOOT}</span><span class="track">{track}</span>'
                f'<span class="sf-n">{k:02d}<em>/{n}</em></span></footer>')
        parts.append(f'<section class="slide {kind}" id="s{k}" data-title="{title}" aria-label="Slide {k}">'
                     f'<div class="slide-in {wrap_cls}">{inner}</div>{foot}</section>')

    start = src.index('<div class="stage" id="stage">') + len('<div class="stage" id="stage">')
    end = src.index('    </div>\n  </div>\n  <div class="progress"')
    out = src[:start] + "\n" + "\n".join(parts) + "\n" + src[end:]
    out = out.replace("</head>", """<style>
.crest{display:inline-flex;align-items:center;gap:12px}
.crest img{width:40px;height:40px;border-radius:50%;background:#fff;border:1px solid var(--line)}
.phones{display:flex;gap:18px;height:100%;max-height:430px;min-height:0;justify-content:center}
.phones img{height:100%;width:auto;border-radius:26px;border:6px solid #0E1726;background:#F7F7F4}
.deck.scroll .phones{height:430px}
/* Cover: two columns, text left, crest right */
.cv{flex:1;min-height:0;display:grid;grid-template-columns:minmax(0,1fr) 340px;gap:56px;align-items:center;padding:8px 0 4px}
.cv-text{display:flex;flex-direction:column;gap:22px;min-width:0}
.slide .cv .cv-title,.cv-title{font:600 64px/1.02 var(--font-display);letter-spacing:-.04em;margin:0}
.slide .cv .cv-title span,.cv-title span{display:block;color:var(--accent)}
.cv-sub{font-size:20px;line-height:1.5;color:var(--muted);max-width:44ch;margin:0}
.cv-facts{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:12px;margin-top:6px}
.cv-facts div{display:flex;flex-direction:column;gap:6px;padding:16px 18px;border-radius:16px;background:var(--raised);min-width:0}
.cv-facts b{font:600 34px/1 var(--font-display);letter-spacing:-.03em}
.cv-facts code{font:500 16px/34px var(--font-mono);background:none;padding:0;color:var(--ink);white-space:nowrap}
.cv-facts span{font-size:13.5px;line-height:1.35;color:var(--muted)}
.cv-art{height:100%;max-height:470px;border-radius:28px;background:var(--accent-soft);display:flex;flex-direction:column;align-items:center;justify-content:center;gap:26px;padding:28px}
.cv-ring{width:220px;height:220px;border-radius:50%;background:#fff;display:grid;place-items:center;box-shadow:0 0 0 12px color-mix(in srgb,var(--surface) 60%,transparent),0 24px 48px -24px rgba(11,16,32,.35)}
.cv-ring img{width:190px;height:190px;object-fit:contain}
.cv-art p{text-align:center;font-size:14px;color:var(--muted);line-height:1.45;margin:0}
.cv-art p b{display:block;font:600 17px var(--font-display);color:var(--ink);letter-spacing:-.01em}
@media (max-width:899px){.cv{grid-template-columns:minmax(0,1fr);gap:24px}.slide .cv .cv-title{font-size:40px}.cv-sub{font-size:17px}.cv-facts{grid-template-columns:minmax(0,1fr)}.cv-art{order:-1;max-height:none;padding:22px}.cv-ring{width:140px;height:140px}.cv-ring img{width:120px;height:120px}}
.duo{display:grid;grid-template-columns:1.35fr 1fr;gap:14px;margin-top:auto}.duo .rule{margin-top:0;padding:16px 22px}.duo .rule p{font-size:17px}
@media (max-width:899px){.duo{grid-template-columns:1fr}}
""" + gs.CSS + """</style>
</head>""", 1)
    out = re.sub(r'<span class="count" id="count" aria-live="polite">1 / \d+</span>',
                 f'<span class="count" id="count" aria-live="polite">1 / {n}</span>', out, count=1)
    OUT.write_text(out, encoding="utf-8")
    print(f"Wrote {OUT.name}: {n} slides, {len(out) // 1024} KB")
    for k, s in enumerate(slides, 1):
        print(f"{k:02d} [{s[1]}] {s[0]}")


if __name__ == "__main__":
    build(sys.argv[1])
