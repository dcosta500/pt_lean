"""Self-test cases of the rules about a PR as a whole (tools/cicheck/pr_rules.py): gate, DCO, .claude/settings.json,
decisão-humana, sync PRs, agents and skills, Dependabot, and the groups that give each verdict to the case function of
cicheck.tests.self_test."""
import contextlib, io, json

from . import each
from .. import check as checker
from ..files import matches, outside_scope
from ..pr_rules import (AGENT_PATHS, CAP, DEPENDABOT_PATHS, GATE_AUTHOR, HUMAN, REPO, SETTINGS, agent_changes, dco_failures,
                        gate_failures, human_needed, human_reasons, is_dependabot, settings_weakened, size_failures,
                        sync_reasons)



def gate_cases(case):
    # gate
    sha, old = "a" * 40, "b" * 40
    both = {"gate:qa", "gate:revisor"}

    def gate(body, login=GATE_AUTHOR, n=1):
        return {"id": n, "created_at": f"2026-01-0{n}", "user": {"login": login}, "body": body}

    case("gate: labels and the SHA pass", gate_failures(both, [gate(f"## Gate QA\nhead {sha}")], sha) == [])
    case("gate: SHA missing fails", gate_failures(both, [gate("## Gate QA\nok")], sha) != [])
    case("gate: short SHA fails", gate_failures(both, [gate(f"## Gate QA\n{sha[:12]}")], sha) != [])
    case("gate: old SHA in the last comment fails", gate_failures(both, [gate(f"## Gate QA {sha}", n=1), gate(f"## Gate QA {old}", n=2)], sha) != [])
    case("gate: the last comment decides", gate_failures(both, [gate(f"## Gate QA {old}", n=1), gate(f"## Gate QA {sha}", n=2)], sha) == [])
    case("gate: another author does not count", gate_failures(both, [gate(f"## Gate QA {sha}", login="mallory")], sha) != [])
    case("gate: a later comment by another author is ignored", gate_failures(both, [gate(f"## Gate QA {sha}"), gate(f"## Gate QA {old}", login="mallory", n=2)], sha) == [])
    case("gate: a comment not starting with the heading fails", gate_failures(both, [gate(f"Gate QA {sha}")], sha) != [])
    case("gate: missing label fails", gate_failures({"gate:qa"}, [gate(f"## Gate QA {sha}")], sha) != [])



def dco_cases(case):
    # DCO
    def commit(msg, email="a@b.pt", parents=1):
        return {"sha": "0123456789abcdef", "parents": [{}] * parents, "commit": {"message": msg, "author": {"email": email}}}

    case("dco: signed-off passes", dco_failures([commit("feat: x\n\nSigned-off-by: Ana <a@b.pt>")]) == [])
    case("dco: email case is ignored", dco_failures([commit("x\n\nSigned-off-by: Ana <A@B.PT>")]) == [])
    case("dco: no sign-off fails", dco_failures([commit("feat: x")]) != [])
    case("dco: another email fails", dco_failures([commit("x\n\nSigned-off-by: Ana <c@d.pt>")]) != [])
    case("dco: a merge commit is skipped", dco_failures([commit("Merge branch", parents=2)]) == [])
    case("dco: one bad commit among good ones fails", len(dco_failures([commit("x\n\nSigned-off-by: A <a@b.pt>"), commit("y")])) == 1)


def cfg(allow=("Bash(ls:*)",), deny=("Bash(rm:*)", "Read(.env)"), hooks=None, mode=None):
    d = {"permissions": {"allow": list(allow), "deny": list(deny)}}
    if hooks is not None:
        d["hooks"] = hooks
    if mode:
        d["permissions"]["defaultMode"] = mode
    return json.dumps(d)


def with_(**extra):
    d = json.loads(cfg())
    for k, v in extra.items():
        d[k] = v
    return json.dumps(d)


def perms(**extra):
    d = json.loads(cfg())
    d["permissions"].update(extra)
    return json.dumps(d)


def settings_cases(case):
    # .claude/settings.json
    base = cfg()
    ask_base = perms(ask=["Bash(git push:*)", "Bash(gh:*)"])
    case("settings: unchanged passes", settings_weakened(base, base) == [])
    case("settings: absent on both sides passes", settings_weakened(None, None) == [])
    case("settings: one more allow fails", settings_weakened(base, cfg(allow=("Bash(ls:*)", "Bash(curl:*)"))) != [])
    case("settings: one less deny fails", settings_weakened(base, cfg(deny=("Bash(rm:*)",))) != [])
    case("settings: one less allow passes", settings_weakened(base, cfg(allow=())) == [])
    case("settings: one more deny passes", settings_weakened(base, cfg(deny=("Bash(rm:*)", "Read(.env)", "Bash(sudo:*)"))) == [])
    case("settings: one more ask passes", settings_weakened(base, perms(ask=["Bash(git push:*)"])) == [])
    case("settings: one more ask on top of others passes", settings_weakened(ask_base, perms(ask=["Bash(git push:*)", "Bash(gh:*)", "Bash(rm:*)"])) == [])
    case("settings: reordered passes", settings_weakened(cfg(allow=("a", "b"), deny=("c", "d")), cfg(allow=("b", "a"), deny=("d", "c"))) == [])
    case("settings: allow and deny together, tightened, pass", settings_weakened(cfg(allow=("a", "b")), cfg(allow=("a",), deny=("Bash(rm:*)", "Read(.env)", "x"))) == [])
    case("settings: one less ask fails", settings_weakened(ask_base, perms(ask=["Bash(gh:*)"])) != [])
    case("settings: all ask removed fails", settings_weakened(ask_base, base) != [])
    case("settings: hooks fail", settings_weakened(base, cfg(hooks={"Stop": []})) != [])
    case("settings: defaultMode fails", settings_weakened(base, cfg(mode="bypassPermissions")) != [])
    case("settings: top-level defaultMode fails", settings_weakened(base, with_(defaultMode="bypassPermissions")) != [])


def settings_more_cases(case):
    base = cfg()
    case("settings: statusLine added fails", settings_weakened(base, with_(statusLine={"type": "command", "command": "x"})) != [])
    case("settings: env added fails", settings_weakened(base, with_(env={"X": "1"})) != [])
    case("settings: apiKeyHelper fails", settings_weakened(base, with_(apiKeyHelper="./x.sh")) != [])
    case("settings: enableAllProjectMcpServers fails", settings_weakened(base, with_(enableAllProjectMcpServers=True)) != [])
    case("settings: additionalDirectories fails", settings_weakened(base, perms(additionalDirectories=["/"])) != [])
    case("settings: a new key fails and is named", any("statusLine" in r for r in settings_weakened(base, with_(statusLine=1))))
    case("settings: the reason names the allow entry", any("allow gains" in r for r in settings_weakened(base, cfg(allow=("Bash(ls:*)", "x")))))
    case("settings: deleted fails", settings_weakened(base, None) != [])
    case("settings: invalid JSON fails", settings_weakened(base, "{") != [])
    case("settings: not an object fails", settings_weakened(base, "[]") != [])
    case("settings: new file with only deny and ask passes", settings_weakened(None, json.dumps({"permissions": {"deny": ["x"], "ask": ["y"]}})) == [])
    case("settings: new file with an allow fails", settings_weakened(None, json.dumps({"permissions": {"allow": ["x"]}})) != [])
    case("settings: new file with hooks fails", settings_weakened(None, json.dumps({"hooks": {}, "permissions": {"deny": ["x"]}})) != [])
    case("settings: rewritten with the same entries passes", settings_weakened(base, json.dumps(json.loads(base), indent=4)) == [])


LABEL_PATHS = ["tools/ci_check.py", "tools/x.py", "tools/a/b.PY", ".github/workflows/policy.yml"]


def human_cases(case):
    # decisão-humana
    for path in LABEL_PATHS:
        r = human_reasons([path], [])
        case(f"human: {path} needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    r = human_reasons([SETTINGS], settings_weakened(cfg(), cfg(allow=("Bash(ls:*)", "Bash(curl:*)"))))
    case("human: a weaker settings.json needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    case("human: other files of tools/ and sensitive paths do not", human_reasons(["tools/worktree.sh", "tools/FORMALIZING.md", "CONTRIBUTING.md", ".github/CODEOWNERS", ".claude/roles/qa.md"], []) == [])


def sync_cases(case):
    # sync PRs: exempt from size, but not from decisão-humana
    for path in LABEL_PATHS:
        r = sync_reasons([path], [])
        case(f"sync: {path} still needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    r = sync_reasons([SETTINGS], settings_weakened(cfg(), cfg(allow=("Bash(ls:*)", "Bash(curl:*)"))))
    case("sync: a weaker settings.json still needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    case("sync: other paths pass without the label", sync_reasons(["Law/Acts/x.lean", "tools/FORMALIZING.md", "CONTRIBUTING.md"], []) == [])


def agent_cases(case):
    def fm(extra="", body="x"):
        return f"---\nname: a\ndescription: d\n{extra}---\n{body}\n"

    a1, ag = ".claude/agents/a.md", ".claude/skills/s/SKILL.md"
    case("agent: same text passes", agent_changes(a1, fm(), fm()) == [])
    case("agent: another body passes", agent_changes(a1, fm(), fm(body="y: z")) == [])
    case("agent: a key outside the list passes", agent_changes(a1, fm(), fm("model: opus\n")) == [])
    case("agent: a tools key in a new file fails", agent_changes(ag, None, fm("tools: Bash\n")) != [])
    case("agent: hooks added fails", agent_changes(a1, fm(), fm("hooks:\n  Stop:\n    - x\n")) != [])
    case("agent: a hook command changed fails", agent_changes(a1, fm("hooks:\n  Stop: a\n"), fm("hooks:\n  Stop: b\n")) != [])
    case("agent: allowed-tools widened fails", agent_changes(a1, fm("allowed-tools: Read\n"), fm("allowed-tools: Read, Bash\n")) != [])
    case("agent: permissionMode and mcpServers fail", len(agent_changes(a1, fm(), fm("permissionMode: bypassPermissions\nmcpServers:\n  - x\n"))) == 2)
    case("agent: .claude/commands is read", matches(".claude/commands/c.md", AGENT_PATHS)
         and agent_changes(".claude/commands/c.md", fm(), fm("allowed-tools: Bash\n")) != [])
    case("agent: a key after the frontmatter is body", agent_changes(a1, fm(), fm(body="tools: Bash")) == [])
    case("agent: a deleted file with tools fails", agent_changes(a1, fm("tools: Read\n"), None) != [])


def dependabot_cases(case):
    case("dependabot: bot, own branch, own repo", is_dependabot("dependabot[bot]", "dependabot/github_actions/x", REPO))
    case("dependabot: another author is not", not is_dependabot("mallory", "dependabot/x", REPO))
    case("dependabot: another branch is not", not is_dependabot("dependabot[bot]", "feat/x", REPO))
    case("dependabot: a fork is not", not is_dependabot("dependabot[bot]", "dependabot/x", "mallory/pt_lean"))
    case("dependabot: only workflows and dependabot.yml", outside_scope([".github/workflows/ci.yml", ".github/dependabot.yml"], DEPENDABOT_PATHS) == []
         and outside_scope(["tools/ci_check.py", ".github/CODEOWNERS"], DEPENDABOT_PATHS) != [])


LAKE_PATHS = ("lakefile.toml", "lakefile.lean", "lake-manifest.json", "lean-toolchain", ".lake/packages/x/y.lean")


def notation_cases(case):
    # a new notation needs the label; the lakefile, the toolchain and what is built; binaries, symlinks, submodules (round 4)
    r = human_reasons(["Law/Acts/x.lean"], [], decls=["Law/Acts/x.lean: notation or macro that main does not have"])
    case("human: a new notation needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    each(case, LAKE_PATHS, lambda path: f"human: {path} needs the label", lambda path: human_reasons([path], []) != [])
    r = human_reasons(["lakefile.toml", "p.dylib"], [])
    case("human: moreLeanArgs with a dylib in the PR needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])


def fake_change(size, labels=(), branch="feat/x", login="mallory", path="Law/Acts/x.lean", data=b"", base=None):
    """The change of a PR, as sources.pr_change gives it, without reading anything."""
    repo = {"full_name": checker.REPO}
    return {"pr": {"number": 9, "head": {"repo": repo}, "user": {"login": login}}, "labels": set(labels), "branch": branch,
            "added": {path: size}, "deleted": [], "paths": [path], "read_base": lambda p: base, "read_bytes": lambda p: data,
            "modes": lambda: {}, "clashes": lambda: []}


def run_quiet(function, *args):
    """What function(*args) gives, with its output thrown away."""
    with contextlib.redirect_stdout(io.StringIO()):
        return function(*args)


def cap_cases(case):
    # the cap on the added lines: the label does not lift it, and a sync PR has none
    case("cap: above the cap fails", size_failures(CAP + 1) != [] and "split" in size_failures(CAP + 1)[0])
    case("cap: at the cap passes", size_failures(CAP) == [])
    for labels in ((), (HUMAN,)):
        fails = []
        run_quiet(checker.human_check, fake_change(CAP + 1, labels), [], fails, [])
        case(f"cap: above the cap fails with the labels {sorted(labels)}", len(fails) == 1 and "above the cap" in fails[0])
    fails = []
    run_quiet(checker.human_check, fake_change(CAP), [], fails, [])
    case("cap: at the cap passes in the check", fails == [])
    sync = fake_change(CAP + 1, branch="sync/x", login=GATE_AUTHOR)
    fails = []
    case("cap: a sync PR is recognized", checker.is_sync(sync))
    case("cap: a sync PR above the cap passes", run_quiet(checker.sync_check, sync, fails, []) == 0 and fails == [])


def style_check_cases(case):
    # the style findings of content_check: failures go to fails and F3 to warns
    text = "theorem tiny : True := by \n  skip; skip\n"
    fails, warns = [], []
    run_quiet(checker.content_check, fake_change(2, path="Law/x.lean", data=text.encode()), fails, warns)
    case("style: content_check puts the failures in fails", any(": F2 " in f for f in fails) and not any(": F3 " in f for f in fails))
    case("style: content_check puts F3 in warns", any(": F3 " in w for w in warns))
    fails = []
    run_quiet(checker.content_check, fake_change(2, path="Law/x.lean", data=text.encode(), base=text), fails, [])
    case("style: content_check reads the base through read_base", fails == [])
