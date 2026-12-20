"""Builds the Flutter and Firebase Student Handbook (HTML and PDF).

Fills the image placeholders in handbook.src.html with the EAU crest, the
CampusHub screenshots and the real Firebase console screenshots from the
lecture deck, then prints the page to PDF with Microsoft Edge.

    python docs/handbook/build_handbook.py "<path to the original lecture deck .html>"

Output: docs/handbook/flutter-firebase-student-handbook.html and .pdf
"""
import base64
import pathlib
import re
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "docs" / "lecture"))
import build_full_lecture as lecture  # noqa: E402  (reads the deck's slides)

EDGE = pathlib.Path(r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe")
HTML_OUT = HERE / "flutter-firebase-student-handbook.html"
PDF_OUT = HERE / "flutter-firebase-student-handbook.pdf"


def file_uri(path, mime):
    return f"data:{mime};base64," + base64.b64encode(path.read_bytes()).decode()


def deck_image(slides, n):
    return re.search(r'<img src="(data:image/[^"]+)"', slides[n]).group(1)


def build(deck_path):
    slides = lecture.original_slides(pathlib.Path(deck_path).read_text(encoding="utf-8"))
    images = {
        "LOGO": file_uri(ROOT / "assets/images/eau_logo.png", "image/png"),
        "IMG_SPLASH": file_uri(ROOT / "docs/lecture/images/splash.jpg", "image/jpeg"),
        "IMG_LOGIN": file_uri(ROOT / "docs/lecture/images/login-error.jpg", "image/jpeg"),
        "IMG_CREATE": deck_image(slides, 8),      # Step 1: create the project
        "IMG_FFGUIDE": deck_image(slides, 11),    # Add app › Flutter guide
        "IMG_AUTH": deck_image(slides, 14),       # Email/Password enabled
        "IMG_FIRESTORE": deck_image(slides, 15),  # Firestore: production mode
    }
    html = (HERE / "handbook.src.html").read_text(encoding="utf-8")
    for key, value in images.items():
        assert "{{" + key + "}}" in html, key
        html = html.replace("{{" + key + "}}", value)
    assert "{{" not in html
    HTML_OUT.write_text(html, encoding="utf-8")

    subprocess.run([str(EDGE), "--headless=new", "--disable-gpu", "--no-pdf-header-footer",
                    f"--print-to-pdf={PDF_OUT}", HTML_OUT.as_uri()],
                   check=True, capture_output=True, timeout=180)
    print(f"Wrote {HTML_OUT.name} and {PDF_OUT.name} ({PDF_OUT.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    build(sys.argv[1])
