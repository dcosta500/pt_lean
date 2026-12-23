"""The check of a change (--issue, --pr): reads the change through the sources, runs the rules and prints WARN and FAIL."""
import re

from . import sources
from .files import SPECIAL_MODES, binary_failures, content_failures, matches, mode_failures, outside_scope, scope_of
from .lean_rules import new_decls
from .pr_rules import (AGENT_PATHS, CAP, DCO_FROM_PR, DEPENDABOT_PATHS, GATE_AUTHOR, GATE_LABELS, HUMAN, SENSITIVE,
                       SETTINGS, UNCAPPED, agent_changes, dco_failures, gate_failures, human_needed, human_reasons,
                       is_dependabot, settings_weakened, size_failures)
from .style import style_findings


def since_bases(ch, path, compare):
    """What compare(base, head) finds in the file at path, from each base of the permissions to the head, without repeats."""
    head = None if path in ch["deleted"] else ch["read"](path)
    return list(dict.fromkeys(r for read in ch["read_bases"] for r in compare(read(path), head)))


def settings_reasons(ch, paths):
    """Why .claude/settings.json is weaker in this change, [] when it is not touched."""
    other = [f"{p} is {SETTINGS} on a case-insensitive disk" for p in paths if p.lower() == SETTINGS and p != SETTINGS]
    if SETTINGS not in paths:
        return other
    return other + since_bases(ch, SETTINGS, settings_weakened)


def agent_reasons(ch, paths):
    """Why the permissions of an agent or a skill (.claude/agents, .claude/skills) change in this change."""
    return [r for p in paths if matches(p, AGENT_PATHS)
            for r in since_bases(ch, p, lambda base, head: agent_changes(p, base, head))]


def report_human(reasons, labels, pr, fails, warns):
    for reason in reasons:
        if not human_needed([reason], labels):
            print(f"decided by the human ({HUMAN}): {reason}")
        else:
            (fails if pr else warns).append(f"needs the label {HUMAN}: {reason}" if pr
                                            else f"the PR will need the label {HUMAN}: {reason}")


def finish(fails, warns):
    """Print the warnings, the failures and the verdict; the exit status."""
    for w in warns:
        print("WARN", w)
    for f in fails:
        print("FAIL", f)
    print("OK" if not fails else f"{len(fails)} failed")
    return 1 if fails else 0


def scope_check(ch, issue, bot, fails, warns):
    """The issue named by the PR and the scope of its paths; a Dependabot PR may only change DEPENDABOT_PATHS."""
    pr, paths = ch["pr"], ch["paths"]
    if bot:
        out = outside_scope(paths, DEPENDABOT_PATHS)
        if out:
            fails.append("a Dependabot PR may only change " + ", ".join(DEPENDABOT_PATHS) + ": " + ", ".join(out))
    elif issue is None:
        fails.append("the PR body does not name its issue (Closes #<n>)")
    else:
        issue_json = sources.gh_json(f"issues/{issue}")
        scope = scope_of(issue_json["body"])
        if not scope:
            fails.append(f"issue #{issue} has no '### Scope' or '### Âmbito' section with paths")
        else:
            out = outside_scope(paths, scope)
            if out:
                fails.append(f"outside the scope of #{issue}: " + ", ".join(out))
        if pr and pr["user"]["login"] not in [a["login"] for a in issue_json.get("assignees") or []]:
            warns.append(f"issue #{issue} is not assigned to {pr['user']['login']} (R1)")


def content_check(ch, fails, warns):
    """Modes, case clashes, binary files, the content and the style of the Lean, Python and triage files; the new notations."""
    added = ch["added"]
    modes, decls = ch["modes"](), []
    fails += mode_failures(modes) + [f"{p}: spelled like another path of the tree, but for the case" for p in ch["clashes"]()]
    for path in sorted(added):
        if modes.get(path) in SPECIAL_MODES:
            continue
        data = ch["read_bytes"](path)
        bad = [] if data is None else binary_failures(path, data)
        if data is None:
            fails.append(f"{path}: cannot be read")
        elif bad:
            fails += bad
        elif path.lower().endswith((".lean", ".py", ".jsonl")):
            text = data.decode("utf-8")
            fails += content_failures(path, text)
            if path.lower().endswith(".lean"):
                found, noted = style_findings(path, ch["read_style_base"](path), text)
                fails += found
                warns += noted
                decls += [f"{path}: notation or macro that main does not have: {d[:60]}" for d in new_decls(text)]
    return decls


def human_check(ch, decls, fails, warns):
    """The size against the cap (the label does not lift it), decisão-humana and the sensitive paths."""
    added, paths = ch["added"], ch["paths"]
    size = sum(n for p, n in added.items() if not matches(p, UNCAPPED))
    print(f"{size} added lines counted against the cap of {CAP}")
    fails += size_failures(size)
    report_human(human_reasons(paths, settings_reasons(ch, paths), agent_reasons(ch, paths), decls),
                 ch["labels"], ch["pr"], fails, warns)
    sensitive = [p for p in paths if matches(p, SENSITIVE)]
    if sensitive:
        warns.append("sensitive paths, for the reviewer: " + ", ".join(sensitive))


def gate_check(ch, bot, fails, warns):
    """The gate and the DCO: failures for a PR, warnings for the local check."""
    pr = ch["pr"]
    if pr:
        gate = gate_failures(ch["labels"], ch["comments"](), ch["head"])
        dco = dco_failures(ch["commits"]()) if pr["number"] >= DCO_FROM_PR and not bot else []
        fails += ["gate: " + g for g in gate] + ["DCO: " + d for d in dco]
    else:
        warns += ["the PR will need the gate (R4): labels " + " and ".join(GATE_LABELS)
                  + f", and a '## Gate QA' comment by {GATE_AUTHOR} citing the head SHA"]
        warns += ["DCO: " + d for d in dco_failures(ch["commits"]())]


def sync_check(ch, issue, fails, warns):
    """A sync PR: the files that are as in the main of the original need only decisão-humana, the rest follows the rules."""
    rest, decls = {**ch, "paths": ch["rest"]}, []
    print(f"sync PR: {len(ch['paths']) - len(ch['rest'])} files are as in the main of the original, {len(ch['rest'])} are not")
    if ch["rest"]:
        scope_check(rest, issue, False, fails, warns)
        decls = content_check(rest, fails, warns)
        gate_check(rest, False, fails, warns)
    human_check(ch, decls, fails, warns)
    return finish(fails, warns)


def check_change(args):
    fails, warns = [], []
    ch = sources.pr_change(args.pr) if args.pr else sources.local_change(args.base)
    pr, issue = ch["pr"], args.issue
    if pr:
        m = re.search(r"(?i)\b(?:closes|fixes|resolves)\s+#(\d+)", pr["body"] or "")
        issue = int(m.group(1)) if m else None
    print(f"{len(ch['paths'])} files changed against {args.base if not pr else 'the base of the PR'}")
    if ch["sync"]:
        return sync_check(ch, issue, fails, warns)

    bot = bool(pr) and is_dependabot(pr["user"]["login"], ch["branch"], (pr["head"].get("repo") or {}).get("full_name"))
    scope_check(ch, issue, bot, fails, warns)
    decls = content_check(ch, fails, warns)
    human_check(ch, decls, fails, warns)
    gate_check(ch, bot, fails, warns)
    return finish(fails, warns)


def check(args):
    """The exit status of the check; a path of git that cannot be read fails, because its file would not be checked."""
    try:
        return check_change(args)
    except sources.PathError as e:
        return finish([str(e)], [])
