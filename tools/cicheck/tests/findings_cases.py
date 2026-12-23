"""Self-test cases of the title of the findings: the lines that look like it (style.stray_findings), rule C5 and
tools/findings_acts.py, run in a temporary folder with one module."""
import json, os, subprocess, sys, tempfile

from .style_cases import ACTS, MODULE, messages, tags
from ..style import stray_findings

SCRIPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "findings_acts.py")
OUT = "results/FINDINGS_ACTS.md"
STRAY = ("Findings:", "Finding:", "## Finding", "## FINDING", "### Finding 1", "**Findings**", "Findings (one):", "Findings",
         " ## Findings", "## Notes and findings", "Finding: art. 1 is empty")
FINE = ("## Findings", "## FINDINGS", "# Findings (none)", "Findings: none.", "Findings: none claimed. Two readings differ.",
        "## Notes (not findings)", "## Theorems (no findings)", "## Remarks that are not findings", "Notes (not findings):",
        "finding: the longer case is the natural reading.", "(see Findings).", "Findings).", "The finding: see below")


def titled(title):
    return MODULE.replace("## Findings\n\nx\n", f"{title}\n\n* art. 1 is empty.\n")


def title_cases(case):
    for title in STRAY:
        case(f"findings: '{title}' looks like the title", stray_findings(f"a\n{title}\nb") == [(1, title.strip())])
    for title in FINE:
        case(f"findings: '{title}' is no other title", stray_findings(f"a\n{title}\nb") == [])
    case("findings: a title in a header with \\r\\n", stray_findings("a\r\nFindings:\r\nb") == [(1, "Findings:")])


def rule_cases(case):
    both = MODULE.replace("## Findings\n", "## Findings\n\nx\n\n## Finding\n")
    case("findings: C5 with '## Finding' fails", "C5" in tags(None, titled("## Finding"), ACTS))
    case("findings: C5 with '## Finding' after '## Findings' fails and gives the line",
         [m for m in messages(None, both, ACTS) if "C5" in m and m.endswith("(line 17)")] != [])
    case("findings: C5 with an old header passes next to a changed line",
         "C5" not in tags(both, both.replace("def taxa", "def taxas"), ACTS))


def run_script(title):
    """(exit status, errors, what it wrote or None) of findings_acts.py with one module whose findings have this title."""
    with tempfile.TemporaryDirectory() as tmp:
        files = {ACTS: titled(title), "results/acts_reviews.jsonl": "",
                 "results/batches.json": json.dumps([{"id": "X", "module": ACTS, "articles": [{"act": "DL 1/2000"}]}])}
        for path, text in files.items():
            os.makedirs(os.path.join(tmp, os.path.dirname(path)), exist_ok=True)
            with open(os.path.join(tmp, path), "w", encoding="utf-8") as f:
                f.write(text)
        r = subprocess.run([sys.executable, SCRIPT], cwd=tmp, capture_output=True, text=True, encoding="utf-8")
        out = os.path.join(tmp, OUT)
        return r.returncode, r.stderr, open(out, encoding="utf-8").read() if os.path.exists(out) else None


def script_cases(case):
    for title in ("Findings:", "## Finding", "Finding:"):
        status, err, written = run_script(title)
        case(f"findings: findings_acts.py with '{title}' warns and does not write",
             status == 1 and f"{ACTS}:13: {title}\n" in err and written is None)
    status, err, written = run_script("## Findings")
    case("findings: findings_acts.py with '## Findings' writes the finding",
         (status, err) == (0, "") and f"- **DL 1/2000** ([`{ACTS}`](../{ACTS})): art. 1 is empty." in (written or ""))


def all_cases(case):
    for group in (title_cases, rule_cases, script_cases):
        group(case)
