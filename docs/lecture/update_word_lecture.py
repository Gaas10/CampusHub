"""Updates the Chapter 7 Word lecture with the new guiding sections.

Keeps the original document (text, styles, figures 1-6) and inserts, in the
document's own formatting:
  - two new learning objectives and an "updated edition" note
  - "Where We Start, Where We Finish" and "The Two Values You Change"
  - firebase login and Windows tips in step 2, android + web in step 3
  - Step 8: run the app and prove the connection (figure 7: real screenshots)
  - a new section "Connecting the UI to Firebase" (repository, screen, error
    messages, the same pattern for live data)
  - more common problems, summary points and review questions

    python docs/lecture/update_word_lecture.py "<original .docx>" "<output .docx>"
"""
import re
import shutil
import sys
import tempfile
import zipfile
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parents[2]
SPLASH = ROOT / "docs/lecture/images/splash.jpg"
LOGIN = ROOT / "docs/lecture/images/login-error.jpg"

CODE_FONT = '<w:rFonts w:ascii="Consolas" w:cs="Consolas" w:eastAsia="Consolas" w:hAnsi="Consolas"/>'
CALIBRI = '<w:rFonts w:ascii="Calibri" w:cs="Calibri" w:eastAsia="Calibri" w:hAnsi="Calibri"/>'


# ---------- runs ----------
def t(text):
    return f'<w:r><w:t xml:space="preserve">{escape(text)}</w:t></w:r>'


def b(text):
    return f'<w:r><w:rPr><w:b/><w:bCs/></w:rPr><w:t xml:space="preserve">{escape(text)}</w:t></w:r>'


def c(text):
    """Inline code, as the lecture writes commands and file names."""
    return (f'<w:r><w:rPr>{CODE_FONT}<w:color w:val="1D3C78"/><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr>'
            f'<w:t xml:space="preserve">{escape(text)}</w:t></w:r>')


def box_run(text, bold=False, code=False):
    if code:
        return c(text)
    bold_xml = "<w:b/><w:bCs/>" if bold else ""
    return (f'<w:r><w:rPr>{bold_xml}<w:color w:val="333333"/><w:sz w:val="21"/><w:szCs w:val="21"/></w:rPr>'
            f'<w:t xml:space="preserve">{escape(text)}</w:t></w:r>')


# ---------- paragraphs ----------
def para(*runs):
    return ('<w:p><w:pPr><w:spacing w:after="140" w:line="288" w:lineRule="auto"/><w:jc w:val="both"/></w:pPr>'
            + "".join(runs) + "</w:p>")


def h2(text):
    return f'<w:p><w:pPr><w:pStyle w:val="Heading2"/></w:pPr>{t(text)}</w:p>'


def h3(text):
    return f'<w:p><w:pPr><w:pStyle w:val="Heading3"/></w:pPr>{t(text)}</w:p>'


def li(num_id, *runs, level=0):
    after = 40 if level else 80
    return (f'<w:p><w:pPr><w:pStyle w:val="ListParagraph"/><w:numPr><w:ilvl w:val="{level}"/><w:numId w:val="{num_id}"/></w:numPr>'
            f'<w:spacing w:after="{after}" w:before="0" w:line="276" w:lineRule="auto"/></w:pPr>' + "".join(runs) + "</w:p>")


def note(label, colour, *runs):
    """TIP (navy) and CAUTION (red) boxes with a left border, as in the lecture."""
    return (f'<w:p><w:pPr><w:pBdr><w:left w:val="single" w:color="{colour}" w:sz="18" w:space="10"/></w:pBdr>'
            '<w:spacing w:after="160" w:before="120" w:line="276" w:lineRule="auto"/><w:ind w:left="567" w:right="284"/></w:pPr>'
            f'<w:r><w:rPr>{CALIBRI}<w:b/><w:bCs/><w:color w:val="{colour}"/><w:sz w:val="21"/><w:szCs w:val="21"/></w:rPr>'
            f'<w:t xml:space="preserve">{label}  </w:t></w:r>' + "".join(runs) + "</w:p>")


def tip(*runs):
    return note("TIP", "13284B", *runs)


def caution(*runs):
    return note("CAUTION", "B4122B", *runs)


KEYWORDS = {"import", "Future", "void", "async", "await", "final", "return", "try", "on", "catch", "throw",
            "required", "if", "finally", "const", "true", "false", "null", "Stream", "List", "String",
            "flutter", "firebase", "npm", "dart", "flutterfire", "cd"}


def code_line(number, text, last):
    """One line of a dark code box with simple colouring (keywords, strings, comments)."""
    def run(s, colour):
        return (f'<w:r><w:rPr>{CODE_FONT}<w:color w:val="{colour}"/><w:sz w:val="18"/><w:szCs w:val="18"/></w:rPr>'
                f'<w:t xml:space="preserve">{escape(s)}</w:t></w:r>')
    runs = [run(f"{number:2d}  ", "5C6584")]
    code, comment = text, ""
    if "//" in text and "://" not in text:
        k = text.index("//")
        code, comment = text[:k], text[k:]
    elif "  # " in text:
        k = text.index("  # ")
        code, comment = text[:k], text[k:]
    for token in re.split(r"('[^']*'|\w+)", code):
        if not token:
            continue
        if token.startswith("'"):
            runs.append(run(token, "C3E88D"))
        elif token in KEYWORDS:
            runs.append(run(token, "C792EA"))
        else:
            runs.append(run(token, "EEFFFF"))
    if comment:
        runs.append(run(comment, "7F8AA8"))
    keep = '<w:keepNext w:val="false"/>' if last else "<w:keepNext/>"
    after = 220 if last else 0
    return (f'<w:p><w:pPr>{keep}<w:shd w:fill="1E2233" w:color="auto" w:val="clear"/>'
            f'<w:spacing w:after="{after}" w:before="0" w:line="252" w:lineRule="auto"/><w:ind w:left="284" w:right="284"/></w:pPr>'
            + "".join(runs) + "</w:p>")


def code_box(label, lines):
    header = ('<w:p><w:pPr><w:keepNext/><w:shd w:fill="12151F" w:color="auto" w:val="clear"/>'
              '<w:spacing w:after="0" w:before="200" w:line="240" w:lineRule="auto"/><w:ind w:left="284" w:right="284"/></w:pPr>'
              f'<w:r><w:rPr>{CALIBRI}<w:b/><w:bCs/><w:color w:val="A6ACCD"/><w:sz w:val="17"/><w:szCs w:val="17"/></w:rPr>'
              f'<w:t xml:space="preserve">{escape(label)}</w:t></w:r></w:p>')
    return header + "".join(code_line(k, line, k == len(lines)) for k, line in enumerate(lines, start=1))


def table(widths, header, rows, head_fill="E8EDF5", head_color="13284B"):
    """A table in the same style as the lecture's Requirements table."""
    border = ('<w:tcBorders><w:top w:val="single" w:color="B8C0CC" w:sz="4"/><w:left w:val="single" w:color="B8C0CC" w:sz="4"/>'
              '<w:bottom w:val="single" w:color="B8C0CC" w:sz="4"/><w:right w:val="single" w:color="B8C0CC" w:sz="4"/></w:tcBorders>')
    margins = ('<w:tcMar><w:top w:type="dxa" w:w="60"/><w:left w:type="dxa" w:w="100"/>'
               '<w:bottom w:type="dxa" w:w="60"/><w:right w:type="dxa" w:w="100"/></w:tcMar>')

    def cell(width, content, head=False):
        fill = head_fill if head else None
        if isinstance(content, tuple):          # (runs, cell colour) for badges
            content, fill = content
        shade = f'<w:shd w:fill="{fill}" w:color="auto" w:val="clear"/>' if fill else ""
        if head:
            runs = (f'<w:r><w:rPr><w:b/><w:bCs/><w:color w:val="{head_color}"/><w:sz w:val="19"/><w:szCs w:val="19"/></w:rPr>'
                    f'<w:t xml:space="preserve">{escape(content)}</w:t></w:r>')
        else:
            runs = content
        return (f'<w:tc><w:tcPr><w:tcW w:type="dxa" w:w="{width}"/>{border}{shade}{margins}</w:tcPr>'
                f'<w:p><w:pPr><w:spacing w:after="0" w:line="252" w:lineRule="auto"/></w:pPr>{runs}</w:p></w:tc>')

    grid = "".join(f'<w:gridCol w:w="{w}"/>' for w in widths)
    out = (f'<w:tbl><w:tblPr><w:tblW w:type="dxa" w:w="{sum(widths)}"/><w:tblBorders>'
           '<w:top w:val="single" w:color="auto" w:sz="4"/><w:left w:val="single" w:color="auto" w:sz="4"/>'
           '<w:bottom w:val="single" w:color="auto" w:sz="4"/><w:right w:val="single" w:color="auto" w:sz="4"/>'
           '<w:insideH w:val="single" w:color="auto" w:sz="4"/><w:insideV w:val="single" w:color="auto" w:sz="4"/>'
           f'</w:tblBorders></w:tblPr><w:tblGrid>{grid}</w:tblGrid>')
    out += '<w:tr><w:trPr><w:cantSplit/><w:tblHeader/></w:trPr>' + "".join(
        cell(w, h, head=True) for w, h in zip(widths, header)) + "</w:tr>"
    for row in rows:
        out += '<w:tr><w:trPr><w:cantSplit/></w:trPr>' + "".join(cell(w, r) for w, r in zip(widths, row)) + "</w:tr>"
    return out + '</w:tbl><w:p><w:pPr><w:spacing w:after="120"/></w:pPr></w:p>'


def small(text, code=False):
    """Text for a table cell (9.5 pt, as in the original table)."""
    font = CODE_FONT + '<w:color w:val="1D3C78"/>' if code else ""
    return (f'<w:r><w:rPr>{font}<w:sz w:val="19"/><w:szCs w:val="19"/></w:rPr>'
            f'<w:t xml:space="preserve">{escape(text)}</w:t></w:r>')


def picture(rid, doc_id, cx, cy, name):
    return (f'<w:r><w:drawing><wp:inline distT="0" distB="0" distL="114300" distR="114300"><wp:extent cx="{cx}" cy="{cy}"/>'
            f'<wp:effectExtent t="0" r="0" b="0" l="0"/><wp:docPr id="{doc_id}" name="{name}" descr="{name}"/>'
            '<wp:cNvGraphicFramePr><a:graphicFrameLocks xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" noChangeAspect="1"/></wp:cNvGraphicFramePr>'
            '<a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">'
            f'<pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:nvPicPr><pic:cNvPr id="0" name="{name}"/><pic:cNvPicPr/></pic:nvPicPr>'
            f'<pic:blipFill><a:blip r:embed="{rid}"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>'
            f'<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="{cx}" cy="{cy}"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr>'
            '</pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r>')


def figure(number, title, caption_text):
    cx = 1690000                      # about 4.7 cm wide per phone
    cy = int(cx * 806 / 372)          # the screenshots are 372 x 806 px
    pics = picture("rIdLab1", 601, cx, cy, "CampusHub splash screen") + t("    ") + \
        picture("rIdLab2", 602, cx, cy, "CampusHub login screen with a Firebase error message")
    image_p = f'<w:p><w:pPr><w:keepNext/><w:spacing w:after="80" w:before="200"/><w:jc w:val="center"/></w:pPr>{pics}</w:p>'
    cap = ('<w:p><w:pPr><w:spacing w:after="240"/><w:jc w:val="center"/></w:pPr>'
           f'<w:r><w:rPr>{CALIBRI}<w:b/><w:bCs/><w:color w:val="13284B"/><w:sz w:val="19"/><w:szCs w:val="19"/></w:rPr>'
           f'<w:t xml:space="preserve">Figure {number}  </w:t></w:r>'
           '<w:r><w:rPr><w:i/><w:iCs/><w:color w:val="5A6270"/><w:sz w:val="19"/><w:szCs w:val="19"/></w:rPr>'
           f'<w:t xml:space="preserve">{escape(caption_text)}</w:t></w:r></w:p>')
    return image_p + cap


# ---------- coloured guide boxes (same colours as the slides) ----------
BLUE, BLUE_FILL = "3155F5", "EEF1FF"
GREEN, GREEN_FILL = "0A7F58", "E8F6EF"
RED, RED_FILL = "B42335", "FDECEE"
AMBER, AMBER_FILL = "B45309", "FFF4E6"


def callout(label, colour, fill, lines):
    """A coloured box: a label line, then one paragraph per line, with a thick left border."""
    def p(runs, first, last):
        keep = "" if last else "<w:keepNext/>"
        before = 160 if first else 0
        after = 200 if last else 40
        return (f'<w:p><w:pPr>{keep}<w:pBdr><w:left w:val="single" w:color="{colour}" w:sz="24" w:space="10"/></w:pBdr>'
                f'<w:shd w:fill="{fill}" w:color="auto" w:val="clear"/>'
                f'<w:spacing w:after="{after}" w:before="{before}" w:line="264" w:lineRule="auto"/><w:ind w:left="397" w:right="284"/></w:pPr>'
                + runs + "</w:p>")
    head = (f'<w:r><w:rPr>{CALIBRI}<w:b/><w:bCs/><w:color w:val="{colour}"/><w:spacing w:val="10"/><w:sz w:val="18"/><w:szCs w:val="18"/></w:rPr>'
            f'<w:t xml:space="preserve">{escape(label)}</w:t></w:r>')
    out = p(head, True, False)
    for k, runs in enumerate(lines):
        out += p("".join(runs), False, k == len(lines) - 1)
    return out


def where_any():
    return callout("WHERE  ·  ANY TERMINAL", BLUE, BLUE_FILL, [
        [box_run("Windows: press "), box_run("Start", bold=True), box_run(", type "), box_run("PowerShell", bold=True),
         box_run(", press Enter. Mac: open "), box_run("Terminal", bold=True), box_run(". The folder does not matter.")],
        [box_run("The prompt looks like  "), box_run("PS C:\\Users\\you>", code=True)]])


def where_project():
    return callout("WHERE  ·  TERMINAL IN YOUR PROJECT FOLDER", BLUE, BLUE_FILL, [
        [box_run("Open the project in VS Code ("), box_run("File › Open Folder", bold=True), box_run("), then "),
         box_run("Terminal › New Terminal", bold=True), box_run(" (Ctrl + `). It opens in the project folder.")],
        [box_run("The prompt looks like  "), box_run("PS C:\\Users\\you\\campushub>", code=True),
         box_run("  and "), box_run("dir", code=True), box_run(" shows "), box_run("pubspec.yaml", bold=True), box_run(".")]])


def check(*runs):
    return callout("CHECK", GREEN, GREEN_FILL, [list(runs)])


def fails(rows):
    """rows: (what you see, [runs for what to do])"""
    return callout("IF IT FAILS", RED, RED_FILL,
                   [[box_run(see, bold=True), box_run("  →  ")] + do for see, do in rows])


def cmd_table(rows):
    """Command | What it does | How you know it worked, with a coloured header."""
    return table([3300, 3470, 2300], ["Command", "What it does", "It worked when"], rows,
                 head_fill="1E2233", head_color="FFFFFF")


def badge(text, colour, fill):
    run = (f'<w:r><w:rPr><w:b/><w:bCs/><w:color w:val="{colour}"/><w:sz w:val="17"/><w:szCs w:val="17"/></w:rPr>'
           f'<w:t xml:space="preserve">{escape(text)}</w:t></w:r>')
    return (run, fill)


WHERE_SECTION = (
    h3("Where You Type the Commands") +
    para(t("Steps 1, 6 and 7 happen in the browser. The other steps are typed in a terminal, and it matters "),
         b("which"), t(" terminal you open:")) +
    table([2500, 1700, 4870], ["Terminal", "Used in", "How to open it"], [
        [small("Any terminal"), small("Step 2 only"), small("Windows: Start › type PowerShell › Enter. Mac: Terminal.")],
        [small("Terminal in your project folder"), small("Steps 3, 4 and 8"),
         small("VS Code: File › Open Folder (your project), then Terminal › New Terminal.")],
    ], head_fill="E8EEFC", head_color="1F3A8A") +
    check(box_run("In the project terminal, type "), box_run("dir", code=True), box_run(". If you do not see "),
          box_run("pubspec.yaml", bold=True), box_run(", you are in the wrong folder: type "),
          box_run("cd campushub", code=True), box_run(" (your project name) and try again.")))

STEP2_MORE = (
    para(t("What each command does:")) +
    cmd_table([
        [small("npm install -g firebase-tools", True), small("Installs the Firebase CLI, the firebase command. It needs Node.js."), small("firebase --version prints a number")],
        [small("firebase login", True), small("Links the CLI to your Google account in the browser."), small("Success! Logged in as …")],
        [small("dart pub global activate flutterfire_cli", True), small("Installs the FlutterFire CLI, used in step 3."), small("flutterfire --version prints a number")],
    ]) +
    fails([
        ("npm is not recognised", [box_run("Install Node.js (LTS) from nodejs.org, then open a new terminal.")]),
        ("Running scripts is disabled", [box_run("Type "), box_run("firebase.cmd login", code=True), box_run(". Later use "), box_run("flutterfire.bat", code=True), box_run(".")]),
        ("flutterfire is not recognised", [box_run("Add "), box_run("%LOCALAPPDATA%\\Pub\\Cache\\bin", code=True), box_run(" to PATH, then open a new terminal.")]),
        ("The browser never says Success", [box_run("Run "), box_run("firebase login --no-localhost", code=True), box_run(" and paste the code it gives you.")]),
    ]))

STEP3_MORE = (
    para(t("Use "), b("your"), t(" project ID, and name the platforms so the tool does not ask:")) +
    code_box("Terminal · in your project folder", ["flutterfire configure --project=campushub-eca31 --platforms=android,web"]) +
    check(box_run("It ends with "), box_run("lib/firebase_options.dart generated successfully", bold=True),
          box_run(". It also made "), box_run("firebase.json", code=True), box_run(" and "),
          box_run("android/app/google-services.json", code=True), box_run(".")) +
    fails([
        ("pubspec.yaml not found", [box_run("Wrong folder. "), box_run("cd", code=True), box_run(" into your project and run it again.")]),
        ("Your project is not in the list", [box_run("Run "), box_run("firebase login", code=True), box_run(" with the Google account that owns the project.")]),
        ("flutterfire is not recognised", [box_run("Finish step 2, or type "), box_run("flutterfire.bat configure …", code=True)]),
    ]))

STEP4_MORE = (
    cmd_table([
        [small("flutter pub add firebase_core firebase_auth cloud_firestore", True), small("Adds three lines under dependencies: in pubspec.yaml and downloads the packages."), small("Changed … dependencies!")],
        [small("flutterfire configure --project=campushub-eca31", True), small("Runs again so the new packages are set up on every platform. If it asks to reuse the values, answer yes."), small("generated successfully")],
    ]) +
    fails([
        ("Could not find a file named pubspec.yaml", [box_run("Wrong folder: "), box_run("cd", code=True), box_run(" into your project.")]),
        ("version solving failed", [box_run("Run "), box_run("flutter upgrade", code=True), box_run(", then the command again.")]),
    ]))

STEP5_BEFORE = (
    callout("WHERE  ·  IN VS CODE", BLUE, BLUE_FILL, [[box_run("Open "), box_run("lib/main.dart", bold=True), box_run(". Nothing is typed in the terminal in this step.")]]) +
    para(t("When "), c("flutter create"), t(" makes a new project, "), c("lib/main.dart"), t(" starts like this:")) +
    code_box("lib/main.dart · before (as flutter create made it)", [
        "import 'package:flutter/material.dart';",
        "",
        "void main() {",
        "  runApp(const MyApp());",
        "}",
        "",
        "class MyApp extends StatelessWidget {",
        "  // your app, theme and screens",
        "}",
    ]) +
    para(t("Keep the "), c("material.dart"), t(" import, your app class and the rest of the file. Add the two imports, make "), c("main"),
         t(" async, and add the two Firebase lines.")))

STEP5_MORE = (
    callout("KEEP YOUR OWN APP CLASS", AMBER, AMBER_FILL, [[
        box_run("A new project calls it "), box_run("MyApp", code=True), box_run("; CampusHub calls it "),
        box_run("CampusHubApp", code=True), box_run(" and keeps it in "), box_run("app.dart", code=True),
        box_run(". Write your own class in "), box_run("runApp(...)", code=True), box_run(". Your screens and theme do not change.")]]) +
    para(t("What each new line does:")) +
    table([4300, 4770], ["Line", "What it does"], [
        [small("import 'package:firebase_core/firebase_core.dart';", True), small("Gives you the Firebase class.")],
        [small("import 'firebase_options.dart';", True), small("The settings file step 3 made: your project ID and app keys.")],
        [small("Future<void> main() async", True), small("main must wait for Firebase, so it becomes async.")],
        [small("WidgetsFlutterBinding.ensureInitialized();", True), small("Starts Flutter's engine before Firebase uses it.")],
        [small("await Firebase.initializeApp(options: …);", True), small("Connects to your project. await waits until it is ready; then runApp shows the first screen.")],
    ], head_fill="1E2233", head_color="FFFFFF") +
    fails([
        ("Target of URI doesn't exist: 'firebase_options.dart'", [box_run("Step 3 was not run in this project folder. Run it, then save main.dart again.")]),
        ("Undefined name 'Firebase'", [box_run("Step 4 is missing: "), box_run("flutter pub add firebase_core", code=True)]),
        ("'await' can only be used in async functions", [box_run("Write "), box_run("Future<void> main() async", code=True), box_run(".")]),
        ("No Firebase App '[DEFAULT]' has been created", [box_run("await", bold=True), box_run(" is missing, or initializeApp comes after runApp.")]),
    ]))

DB_NAME = callout("ITS NAME", BLUE, BLUE_FILL, [[
    box_run("You do not name the database. Firestore calls it "), box_run("(default)", bold=True),
    box_run(". It lives in Google's cloud, so "), box_run("no file", bold=True),
    box_run(" is added to your project. The app finds it through the project ID inside "),
    box_run("firebase_options.dart", code=True), box_run(".")]])

WORKS_NOW = (
    h3("What Works Now, and What Comes Next") +
    table([2200, 6870], ["", "Answer"], [
        [badge("WORKS NOW", GREEN, GREEN_FILL), small("Real sign-in. The Login screen checks the email and password with Firebase Authentication. A wrong password shows the red message; a user from step 6 sees “Logged in as …”.")],
        [badge("NEXT LAB", AMBER, AMBER_FILL), small("Opening Home. After a correct login the app stays on Login for now. Next lab the AuthGate reads the user's role from Firestore and opens the Student, Lecturer or Admin home.")],
        [badge("THE DATABASE", BLUE, BLUE_FILL), small("Its name is (default). It lives in the Firebase console, not in your project folder.")],
    ], head_fill="E8EEFC", head_color="1F3A8A") +
    h3("What Changed in Your Project Folder") +
    para(t("Everything else, your screens and your design, stays as it was:")) +
    table([3700, 1300, 4070], ["File", "", "Why"], [
        [small("pubspec.yaml", True), badge("CHANGED", AMBER, AMBER_FILL), small("Step 4: three Firebase packages")],
        [small("firebase.json", True), badge("NEW", GREEN, GREEN_FILL), small("Step 3: made by flutterfire")],
        [small("android/app/google-services.json", True), badge("NEW", GREEN, GREEN_FILL), small("Step 3: Android settings, made by flutterfire")],
        [small("lib/firebase_options.dart", True), badge("NEW", GREEN, GREEN_FILL), small("Step 3: your project ID and keys. Never edit it by hand.")],
        [small("lib/main.dart", True), badge("CHANGED", AMBER, AMBER_FILL), small("Step 5: five lines")],
        [small("lib/data/auth_repository.dart", True), badge("YOU ADD", BLUE, BLUE_FILL), small("The only file that calls Firebase Authentication")],
        [small("lib/screens/auth/login_screen.dart", True), badge("CHANGED", AMBER, AMBER_FILL), small("The Log in button calls the repository")],
    ], head_fill="E8EEFC", head_color="1F3A8A"))

YOUR_LOGIN = (
    h3("Your Own Login Screen: What to Change") +
    para(t("Your design stays. You only connect the Log in button to the repository:")) +
    li(13, t("Copy "), c("lib/data/auth_repository.dart"), t(" from CampusHub into the same place in your project. Change nothing in it.")) +
    li(13, t("In your Login screen's State class, add the three fields below.")) +
    li(13, t("Paste the "), c("_logIn()"), t(" method from the previous code box.")) +
    li(13, t("Point your Log in button to "), c("_logIn"), t(".")) +
    li(13, t("Show "), c("_errorMessage"), t(" under the fields.")) +
    code_box("lib/screens/auth/login_screen.dart · your changes", [
        "// 1. at the top of the file",
        "import '../../data/auth_repository.dart';",
        "",
        "// 2. inside your _LoginScreenState class",
        "final _authRepository = AuthRepository();",
        "bool _loading = false;",
        "String? _errorMessage;",
        "",
        "// 4. your button",
        "FilledButton(",
        "  onPressed: _loading ? null : _logIn,",
        "  child: const Text('Log in'),",
        "),",
        "",
        "// 5. under your fields",
        "if (_errorMessage != null) Text(_errorMessage!),",
    ]) +
    callout("NEEDED", AMBER, AMBER_FILL, [[
        box_run("Your fields must sit in a "), box_run("Form", code=True), box_run(" with "), box_run("_formKey", code=True),
        box_run(" and two "), box_run("TextEditingController", code=True), box_run("s. Add them if your sample UI has none.")]]))


# ---------- the new content ----------
NEW_LISTS = {"run": 11, "layers": 12, "your_login": 13, "path": 14}

UPDATED_NOTE = para(
    t("This updated edition also follows CampusHub from setup to a working "), b("Login screen"),
    t(": you will run the app, prove that it is connected, and see how a screen talks to Firebase. "
      "Each student changes only two values, the "), b("Flutter project name"), t(" and the "),
    b("Firebase project ID"), t(". Everything else is the same for the whole class."))

NEW_OBJECTIVES = (
    li(2, t("Explain how a screen talks to Firebase through a "), b("repository"), t(".")) +
    li(2, t("Prove the connection from the Login screen, and fix the common setup errors.")))

INSTALL_MISSING = (
    h3("Installing What Is Missing") +
    para(t("Run each check in any terminal (Windows: Start › PowerShell). Install only what fails, and open a "),
         b("new"), t(" terminal after each install so it sees the new tool.")) +
    where_any() +
    para(b("Node.js and npm."), t(" Most students are missing this one. npm comes inside Node.js, so you install one thing:")) +
    code_box("Terminal · any folder", [
        "node -v                            # a version? Node.js is ready",
        "winget install OpenJS.NodeJS.LTS   # installs Node.js and npm",
        "npm -v                             # in a NEW terminal",
    ]) +
    callout("OR FROM THE WEBSITE", BLUE, BLUE_FILL, [
        [box_run("1.  Open "), box_run("nodejs.org", bold=True), box_run(" and download the "), box_run("LTS", bold=True),
         box_run(" version (Windows Installer .msi; Mac .pkg).")],
        [box_run("2.  Run it, click "), box_run("Next", bold=True), box_run(" and keep every default. "),
         box_run("Add to PATH", bold=True), box_run(" stays on.")],
        [box_run("3.  Click "), box_run("Finish", bold=True), box_run(". Close every terminal and VS Code, then open a new terminal.")]]) +
    fails([
        ("npm is not recognised after installing", [box_run("Close every terminal and VS Code. Still failing: restart the computer.")]),
        ("Running scripts is disabled (npm.ps1)", [box_run("Type "), box_run("npm.cmd -v", code=True), box_run(", and "),
                                                   box_run("npm.cmd install …", code=True), box_run(" in step 2.")]),
    ]) +
    para(b("The other tools."), t(" Install them in this order: Git, Flutter, VS Code, Node.js, Firebase CLI, FlutterFire CLI.")) +
    table([2000, 2600, 4470], ["You need", "Check", "If it is missing"], [
        [small("Git"), small("git --version", True), small("git-scm.com, or winget install Git.Git. Flutter needs it.")],
        [small("Flutter SDK"), small("flutter --version", True), small(r"docs.flutter.dev › Get started. Unzip to C:\src\flutter and add C:\src\flutter\bin to PATH.")],
        [small("VS Code"), small("code --version", True), small("code.visualstudio.com, then Extensions › Flutter.")],
        [small("Firebase CLI"), small("firebase --version", True), small("npm install -g firebase-tools, then firebase login (step 2).")],
        [small("FlutterFire CLI"), small("flutterfire --version", True), small("dart pub global activate flutterfire_cli (step 2).")],
        [small("A Flutter project"), small("dir shows pubspec.yaml", True), small("flutter create campushub, then cd campushub.")],
        [small("A test device"), small("flutter devices", True), small("Chrome is enough for this lecture. Android Studio can come later.")],
    ], head_fill="1E2233", head_color="FFFFFF") +
    h3("How to Add a Folder to PATH (Windows)") +
    para(t("PATH is the list of folders where Windows looks for commands. If a command is "), b("not recognised"),
         t(", its folder is missing from PATH:")) +
    li(14, t("Press "), b("Start"), t(", type "), b("environment"), t(", and open "), b("Edit the system environment variables"), t(".")) +
    li(14, t("Click "), b("Environment Variables…")) +
    li(14, t("Under "), b("User variables"), t(", select "), b("Path"), t(" and click "), b("Edit"), t(".")) +
    li(14, t("Click "), b("New"), t(" and paste the folder.")) +
    li(14, t("Click "), b("OK"), t(" three times.")) +
    li(14, t("Close every terminal and VS Code, open a new terminal, and check.")) +
    callout("FOLDERS TO ADD", AMBER, AMBER_FILL, [
        [box_run(r"C:\src\flutter\bin", code=True), box_run("   for flutter and dart")],
        [box_run(r"%LOCALAPPDATA%\Pub\Cache\bin", code=True), box_run("   for flutterfire")],
        [box_run("Node.js adds its own folder during install.")]]) +
    check(box_run("In a new terminal, "), box_run("flutter --version", code=True), box_run(" and "),
          box_run("flutterfire --version", code=True), box_run(" both print a version.")))

START_AND_VALUES = INSTALL_MISSING + (
    h3("Where We Start, Where We Finish") +
    para(t("Before this lecture, the CampusHub screens show tasks, events and news written as "), b("sample data"),
         t(" in the code. Nothing is saved, and every phone shows the same thing. After this lecture the app signs users in with "),
         b("Firebase Authentication"), t(" and is ready to read and write "), b("Cloud Firestore"),
         t(". The screens do not change. Only where the data comes from changes.")) +
    h3("The Two Values You Change") +
    para(t("Every student follows the same steps. Only two values are your own:")) +
    table([2600, 2400, 4070], ["Value", "Class example", "Where you find yours"], [
        [small("Flutter project name"), small("campushub", True), small("The name: line in pubspec.yaml")],
        [small("Firebase project ID"), small("campushub-eca31", True), small("Firebase console › Project settings › General")],
        [small("Android package (made from them)"), small("edu.eau.campushub", True), small("android/app/build.gradle.kts › applicationId")],
    ]) +
    caution(box_run("The project ID is "), box_run("not", bold=True), box_run(" the project name. "),
            box_run("campusHub", code=True), box_run(" is the name; "), box_run("campushub-eca31", code=True),
            box_run(" is the ID. The commands in this lecture always use the ID.")))

STEP2_EXTRA = (
    para(t("The first time, "), c("firebase login"), t(" asks one or two questions in the terminal. Answer them, sign in in the browser, and wait for "),
         b("Success! Logged in as …"), t(" Then check that your project is visible:")) +
    code_box("Terminal · check the login", ["firebase projects:list   # your project ID must appear"]) +
    tip(box_run("On Windows, if PowerShell says "), box_run("running scripts is disabled", bold=True),
        box_run(", type "), box_run("firebase.cmd", code=True), box_run(" and "), box_run("flutterfire.bat", code=True),
        box_run(" instead of "), box_run("firebase", code=True), box_run(" and "), box_run("flutterfire", code=True),
        box_run(". They are the same tools, and you do not need to change any security setting.")))

STEP8 = (
    h3("Step 8: Run the App and Prove the Connection") +
    para(t("Now check the whole chain, from the app to Firebase and back. If no Android emulator is installed yet, use Chrome: the steps are the same.")) +
    where_project() +
    code_box("Terminal · in your project folder", ["flutter analyze", "flutter run -d chrome"]) +
    cmd_table([
        [small("flutter analyze", True), small("Reads your code and lists mistakes, without running it."), small("No issues found!")],
        [small("flutter run -d chrome", True), small("Builds the app and opens it in Chrome. The first build takes one or two minutes. On a phone: flutter run."), small("Splash with the crest, then Login")],
    ]) +
    li(11, c("flutter analyze"), t(" says "), b("No issues found!")) +
    li(11, t("The splash screen shows the university crest, then the "), b("Login"), t(" screen opens.")) +
    li(11, t("Type an email and a "), b("wrong"), t(" password, then tap "), b("Log in"), t(".")) +
    li(11, t("The red message "), b("Email or password is incorrect."), t(" appears. This message is Firebase's answer, so your app and your Firebase project are connected.")) +
    figure(7, "", "The CampusHub splash and Login screens. The red message comes from Firebase Authentication") +
    check(box_run("Test 2: log in with a test account from step 6 (Authentication › Users › Add user) and the "),
          box_run("right", bold=True), box_run(" password. The message "), box_run("Logged in as …", bold=True),
          box_run(" appears at the bottom. That is a real sign-in.")) +
    WORKS_NOW
)

CONNECT_UI = (
    h2("Connecting the UI to Firebase") +
    para(t("A screen "), b("never"), t(" calls Firebase directly. It asks a "), b("repository"),
         t(", a small class in "), c("lib/data/"), t(", and the repository talks to Firebase. If Firebase changes, you change one file, and every screen that needs sign-in uses the same class. When you tap Log in, the request passes through four layers:")) +
    li(12, b("LoginScreen"), t(" checks the fields on the device, shows a spinner, and later shows the message.")) +
    li(12, b("AuthRepository"), t(" calls "), c("signIn(email, password)"), t(".")) +
    li(12, b("firebase_auth"), t(", Google's package, sends the request over HTTPS.")) +
    li(12, b("Firebase Authentication"), t(" checks the password and answers with a user or an error code.")) +
    h3("The Repository") +
    para(t("The repository tries to sign in. If Firebase refuses, it throws an "), c("AuthFailure"), t(" with a message a student can understand:")) +
    code_box("lib/data/auth_repository.dart", [
        "Future<User> signIn({required String email, required String password}) async {",
        "  try {",
        "    final result = await _auth.signInWithEmailAndPassword(",
        "      email: email.trim(),",
        "      password: password,",
        "    );",
        "    return result.user!;",
        "  } on FirebaseAuthException catch (e) {",
        "    throw AuthFailure(_messageFor(e.code));   // e.g. 'invalid-credential'",
        "  }",
        "}",
    ]) +
    h3("The Screen") +
    para(t("The screen knows nothing about Firebase. It only calls the repository and shows the result:")) +
    code_box("lib/screens/auth/login_screen.dart", [
        "Future<void> _logIn() async {",
        "  if (!_formKey.currentState!.validate()) return;   // 1. check on the device",
        "  setState(() { _loading = true; _errorMessage = null; });   // 2. spinner",
        "  try {",
        "    final user = await _authRepository.signIn(   // 3. ask the repository",
        "      email: _emailController.text,",
        "      password: _passwordController.text,",
        "    );",
        "    if (!mounted) return;",
        "    ScaffoldMessenger.of(context).showSnackBar(   // 4a. success",
        "      SnackBar(content: Text('Logged in as ${user.email}')),",
        "    );",
        "  } on AuthFailure catch (e) {",
        "    setState(() => _errorMessage = e.message);   // 4b. Firebase said no",
        "  } finally {",
        "    if (mounted) setState(() => _loading = false);",
        "  }",
        "}",
    ]) +
    YOUR_LOGIN +
    h3("From Error Codes to Clear Messages") +
    para(t("Firebase answers with a short code. The repository turns each code into one clear sentence:")) +
    table([3400, 5670], ["Firebase code", "What the student sees"], [
        [small("invalid-credential", True), small("Email or password is incorrect.")],
        [small("invalid-email", True), small("That email address is not valid.")],
        [small("user-disabled", True), small("This account has been disabled. Contact the registrar.")],
        [small("too-many-requests", True), small("Too many attempts. Please wait a minute and try again.")],
        [small("network-request-failed", True), small("No internet connection. Check your network and try again.")],
    ]) +
    tip(box_run("New Firebase projects answer "), box_run("invalid-credential", code=True),
        box_run(" for a wrong password "), box_run("and", bold=True),
        box_run(" for an unknown email, so nobody can test which emails exist.")) +
    h3("The Same Pattern for Data") +
    para(t("The sample data in your screens is replaced the same way. A "), c("TaskRepository"),
         t(" returns a live "), c("Stream"), t(" of tasks from Firestore:")) +
    code_box("lib/data/task_repository.dart", [
        "Stream<List<Task>> watchTasks(String classGroup) {",
        "  return FirebaseFirestore.instance",
        "      .collection('tasks')",
        "      .where('classGroup', isEqualTo: classGroup)",
        "      .orderBy('dueAt')",
        "      .snapshots()   // live updates",
        "      .map((snap) => snap.docs",
        "          .map((d) => Task.fromFirestore(d.id, d.data()))",
        "          .toList());",
        "}",
    ]) +
    para(t("The Tasks screen swaps its sample list for a "), c("StreamBuilder"), t(" with this stream, and shows four states: "),
         b("loading"), t(", "), b("error"), t(", "), b("empty"), t(" and "), b("data"),
         t(". A task added by a lecturer then appears on every student's phone at once."))
)

MORE_PROBLEMS = (
    li(7, b("Running scripts is disabled."), t(" PowerShell blocks the tools' scripts. Type "), c("firebase.cmd"), t(" and "), c("flutterfire.bat"), t(" instead.")) +
    li(7, b("No authorized accounts."), t(" "), c("firebase login"), t(" was not finished. Answer its questions and sign in until it says Success.")) +
    li(7, b("Your project is not in the list."), t(" You signed in with another Google account. Run "), c("firebase logout"), t(", then "), c("firebase login"), t(" with the account that owns the project.")) +
    li(7, b("Detected dubious ownership."), t(" Flutter was installed by an administrator account. Run "), c("git config --global --add safe.directory C:/src/flutter"), t(".")) +
    li(7, b("Unable to locate Android SDK."), t(" Android Studio is not installed yet. Run the app with "), c("flutter run -d chrome"), t(" and install Android Studio later.")) +
    li(7, b("Chrome shows an old version."), t(" The browser cached the last build. Press "), b("Ctrl + Shift + R"), t(".")))

MORE_SUMMARY = (
    li(8, t("Each student changes only two values: the "), b("Flutter project name"), t(" and the "), b("Firebase project ID"), t(".")) +
    li(8, t("Screens never call Firebase. They call a "), b("repository"), t(", which turns Firebase errors into clear messages. A Firebase error on the Login screen proves the connection.")))

MORE_QUESTIONS = (
    li(9, t("Where should the Login screen send the email and password?")) +
    li(9, c("FirebaseAuth.instance"), t(" directly"), level=1) +
    li(9, t("The Firebase console"), level=1) +
    li(9, c("AuthRepository.signIn()"), level=1) +
    li(9, c("main.dart"), level=1) +
    li(9, t("You type a wrong password and see “Email or password is incorrect.” What does this prove?")) +
    li(9, t("The app is not connected yet"), level=1) +
    li(9, t("Firebase Authentication received the request and answered"), level=1) +
    li(9, t("Firestore is in test mode"), level=1) +
    li(9, t("The password field is broken"), level=1))


def must_replace(xml, old, new, count=1):
    assert xml.count(old) == count, f"expected {count}x: {old[:70]}"
    return xml.replace(old, new)


def insert_after(xml, anchor, new):
    return must_replace(xml, anchor, anchor + new)


def insert_before(xml, anchor, new):
    return must_replace(xml, anchor, new + anchor)


def paragraph_containing(xml, text):
    """The whole <w:p> that contains text (must be unique)."""
    k = xml.index(text)
    assert xml.count(text) == 1, text
    start = xml.rindex("<w:p>", 0, k)
    end = xml.index("</w:p>", k) + len("</w:p>")
    return xml[start:end]


def update(src, dst):
    work = Path(tempfile.mkdtemp())
    with zipfile.ZipFile(src) as z:
        z.extractall(work)

    doc_path = work / "word/document.xml"
    x = doc_path.read_text(encoding="utf-8")

    # Intro and objectives
    x = must_replace(x, "and the clean steps to connect", "and the clear steps to connect")
    x = insert_after(x, paragraph_containing(x, "Firebase project made for this class."), UPDATED_NOTE)
    x = insert_after(x, paragraph_containing(x, "Turn on Email/Password sign-in and create a Cloud Firestore database."), NEW_OBJECTIVES)

    # Requirements → start/finish and the two values
    x = insert_before(x, paragraph_containing(x, "Step-by-Step: Connect Flutter to Firebase"), START_AND_VALUES)
    x = must_replace(x, "The only difference is step 0", "The only difference is the start")

    # Where to type, then each step: where / what / check / if it fails
    x = insert_before(x, paragraph_containing(x, "Step 1: Create the Firebase Project"), WHERE_SECTION)
    x = insert_after(x, paragraph_containing(x, "Step 2: Install the Command-Line Tools"), where_any())
    x = must_replace(x, "Do this once on each computer. Open a terminal and run:",
                     "Do this once on each computer, not once per project. Run these three commands:")
    x = insert_after(x, paragraph_containing(x, "Then close and reopen the terminal."), STEP2_EXTRA + STEP2_MORE)
    x = insert_after(x, paragraph_containing(x, "own guide inside the campusHub project"), where_project())
    x = insert_after(x, paragraph_containing(x, "The console gives the configure command"), STEP3_MORE)
    x = insert_after(x, paragraph_containing(x, "Step 4: Add the Firebase Packages"), where_project())
    x = insert_after(x, paragraph_containing(x, "again whenever you add a new Firebase package"), STEP4_MORE)
    x = insert_after(x, paragraph_containing(x, "Step 5: Initialise Firebase in main.dart"), STEP5_BEFORE)
    x = insert_after(x, paragraph_containing(x, "If the app opens with no Firebase error"), STEP5_MORE)
    p49 = paragraph_containing(x, "Choose the platforms you need, such as ")
    new49 = p49.replace('such as </w:t>', 'such as </w:t>', 1)
    new49 = new49.replace(">ios</w:t>", ">web</w:t>", 1)
    new49 = new49.replace(". The tool registers one Firebase app",
                          " (add ios only on a Mac). The tool registers one Firebase app", 1)
    x = must_replace(x, p49, new49)

    # Step 8 and the new section, after step 7's caution
    x = insert_after(x, paragraph_containing(x, "(Firestore Database"), DB_NAME + STEP8 + CONNECT_UI)

    # Lab sentence after the security rule
    x = must_replace(x, "The working sign-in screen, live task list and add-task form are built step by step in the lab file.",
                     "The sign-in screen is shown in this lecture. The live task list and the add-task form are built step by step in the next lab.")

    # Common problems, summary, review questions
    x = insert_after(x, paragraph_containing(x, "It works on Android but not iOS."), MORE_PROBLEMS)
    x = must_replace(x, ", enable Email/Password, create Firestore in production mode.",
                     ", enable Email/Password, create Firestore in production mode, then run the app and prove the connection.")
    x = insert_after(x, paragraph_containing(x, "test mode must be avoided."), MORE_SUMMARY)
    x = insert_before(x, paragraph_containing(x, "Short answer:"), MORE_QUESTIONS)
    x = must_replace(x, "list the requirements and the seven steps to connect", "list the requirements and the eight steps to connect")
    x = must_replace(x, "c   2. b   3. d   4. a", "c   2. b   3. d   4. a   5. c   6. b")
    doc_path.write_text(x, encoding="utf-8")

    # New list numbering (each list restarts at 1, like the original lists)
    num_path = work / "word/numbering.xml"
    n = num_path.read_text(encoding="utf-8")
    extra = "".join(
        f'<w:num w:numId="{i}"><w:abstractNumId w:val="4"/><w:lvlOverride w:ilvl="0"><w:startOverride w:val="1"/></w:lvlOverride></w:num>'
        for i in NEW_LISTS.values())
    n = must_replace(n, "</w:numbering>", extra + "</w:numbering>")
    num_path.write_text(n, encoding="utf-8")

    # The two screenshots for figure 7
    media = work / "word/media"
    shutil.copy(SPLASH, media / "campushub_splash.jpg")
    shutil.copy(LOGIN, media / "campushub_login.jpg")
    rels_path = work / "word/_rels/document.xml.rels"
    rels = rels_path.read_text(encoding="utf-8")
    img = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/image"
    rels = must_replace(rels, "</Relationships>",
                        f'<Relationship Id="rIdLab1" Type="{img}" Target="media/campushub_splash.jpg"/>'
                        f'<Relationship Id="rIdLab2" Type="{img}" Target="media/campushub_login.jpg"/></Relationships>')
    rels_path.write_text(rels, encoding="utf-8")

    # Zip without folder entries
    dst = Path(dst)
    if dst.exists():
        dst.unlink()
    with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as z:
        names = sorted(p for p in work.rglob("*") if p.is_file())
        # [Content_Types].xml first, as Word expects
        names.sort(key=lambda p: p.name != "[Content_Types].xml")
        for p in names:
            z.write(p, p.relative_to(work).as_posix())
    shutil.rmtree(work)
    print(f"Wrote {dst}")


if __name__ == "__main__":
    update(sys.argv[1], sys.argv[2])
