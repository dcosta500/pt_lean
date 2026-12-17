"""Tests of the hook no_wait.py: python3 tools/hooks/test_no_wait.py"""
import json, os, subprocess, tempfile, unittest

from no_wait import is_wait

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

REFUSED = [
    "sleep 5",
    "/bin/sleep 0.5",
    "sleep 30 && gh pr checks 66",
    "git status; sleep 5; git status",
    "lake build Law & sleep 5",
    "X=1 sleep 5 2>&1",
    "echo a # don't\nsleep 5",
    "cat <<'EOF'\ntext\nEOF\nsleep 5",
    'echo "$(date; echo "x")"; sleep 5',
    "(cd tools && sleep 5)",
    "if true; then sleep 5; fi",
    "[ -f out ] || { sleep 5; cat out; }",
    "until [ -f out ]; do sleep 2; done",
    "while ! grep -q OK log; do\n  sleep 10\ndone\ncat log",
    "for i in 1 2 3; do gh run list; sleep 20; done",
    "for ((i=0; i<9; i++)); do sleep 1; done",
    "a=(1 2); sleep 5",
    "(sleep 5 &) ; sleep 5",
    "until [ -f out ]; do :; done",
    "while pgrep -q lake; do true; done",
    'while [ "$(cat state)" != done ]; do :; done',
]

ACCEPTED = [
    # the closed list of checks (.claude/roles/engenheiro.md)
    "python3 tools/ci_check.py --self-test",
    "python3 tools/ci_check.py --issue 63",
    "python3 tools/batches.py check DL_32_2018_003",
    "lake env lean Law/Acts/DR_84_2007/P001.lean",
    # sleep as text
    "grep -rn sleep tools; grep -n 'a; sleep 5' x",
    "echo sleep 5",
    "git commit -s -m 'refuse; sleep 5'",
    "git commit -m \"$(cat <<'EOF'\nfeat: a \"b\"\n\nsleep 5\nEOF\n)\"",
    "cat > x.lean <<EOF\nexample : True := by\n  sleep 5\nEOF",
    "cat <<A <<B\nsleep 1\nA\nsleep 2\nB",
    "ls # ; sleep 5",
    'echo "$(echo "a; sleep 5")"',
    "a=(sleep 5); echo ${a[0]}",
    "ls \\\n  sleep",
    # in the background of the command itself
    "sleep 60 &",
    "(sleep 60; kill 1) & lake env lean x.lean",
    "{ sleep 60; kill 1; } &",
    "while true; do sleep 60; done &",
    "sleep 5 && echo a &",
    # loops that do not wait
    "for f in *.lean; do lake env lean $f; done",
    "while read -r x; do echo $x; done < f",
    "while read -r x; do :; done < f",
    "while [ $i -lt 5 ]; do i=$((i + 1)); done",
    "while [ -f x ]; do (rm x); done",
    # in doubt, it passes
    'bash -c "sleep 5"',
    "timeout 9 sleep 5",
    "gh run watch 1",
    "f() { sleep 5; }",
    "case $x in a) sleep 5;; esac",
    "echo 'open; sleep 5",
    "sleep 5; )",
    "",
]


def hook_command():
    with open(os.path.join(ROOT, ".claude", "settings.json"), encoding="utf-8") as f:
        entry, = json.load(f)["hooks"]["PreToolUse"]
    return entry["hooks"][0]["command"]


def run_hook(stdin, project=ROOT):
    """The hook as .claude/settings.json runs it: (exit status, output)."""
    env = dict(os.environ, CLAUDE_PROJECT_DIR=project)
    done = subprocess.run(["sh", "-c", hook_command()], input=stdin, env=env, capture_output=True, text=True)
    return done.returncode, done.stdout


def bash(command, **args):
    return json.dumps({"tool_name": "Bash", "tool_input": dict(args, command=command)})


class NoWait(unittest.TestCase):
    def test_refused(self):
        for command in REFUSED:
            with self.subTest(command):
                self.assertTrue(is_wait(command))

    def test_accepted(self):
        for command in ACCEPTED:
            with self.subTest(command):
                self.assertFalse(is_wait(command))

    def test_hook_refuses_with_a_reason(self):
        status, out = run_hook(bash("sleep 5"))
        answer = json.loads(out)["hookSpecificOutput"]
        self.assertEqual((status, answer["permissionDecision"]), (0, "deny"))
        self.assertIn("run_in_background", answer["permissionDecisionReason"])

    def test_hook_is_silent_when_it_accepts(self):
        self.assertEqual(run_hook(bash("git status")), (0, ""))
        self.assertEqual(run_hook(bash("sleep 1200", run_in_background=True)), (0, ""))

    def test_a_failure_of_the_hook_does_not_block(self):
        for stdin in ("", "not json", "[]", "{}", bash(None), bash("(" * 100000)):
            with self.subTest(stdin[:60]):
                self.assertEqual(run_hook(stdin), (0, ""))
        with tempfile.TemporaryDirectory() as empty:        # a checkout without the script
            self.assertEqual(run_hook(bash("sleep 5"), empty), (0, ""))


if __name__ == "__main__":
    unittest.main()
