"""PreToolUse hook of Claude Code (.claude/settings.json): refuses a Bash command that waits in the foreground.

A wait is a `sleep`, or a `while`/`until` loop with an empty body that only tests whether something ended. With
run_in_background, or put in the background by the command itself (`(sleep 60; kill 1) &`), it passes.

A wrong refusal is worse than a wait that gets through. So what this small reader of shell syntax cannot read with
certainty passes (Unsure), and so does every command when the hook itself fails: the exit status is always 0, because
2 would block the command. It never answers "allow", which would skip the normal permission prompts.

Tests: python3 tools/hooks/test_no_wait.py
"""
import json, os, re, sys

REASON = (
    "Refused: this command waits in the foreground (sleep, or a loop that polls until something ends). "
    "Instead, run the long command itself with run_in_background: true and go on with other work, or end the turn: "
    "you are notified when it ends. Do not poll. If a delay is really needed, run it with run_in_background: true."
)
HEREDOC = re.compile(r"(?<!<)<<(?!<)-?[ \t]*\\?(['\"]?)([\w.-]+)\1([^\n]*\n)(?:.*?\n)??\t*\2(?=\n|\Z)", re.S)
OPERATOR = re.compile(r"&&|\|[|&]?|&(?!>)|;;?&?|[\n()]")
ASSIGNMENT = re.compile(r"\w+(\[[^\]]*\])?\+?=")
QUOTES = "'\"`"
CLOSER = {"(": ")", "{": "}", "if": "fi", "for": "done", "while": "done", "until": "done"}
PREFIXES = {"do", "then", "else", "elif", "!", "time"}      # a command follows them
PROBES = {"[", "[[", "test", "true", ":", "kill", "pgrep", "ps"}    # a `while` on these alone only looks


class Unsure(Exception):
    """The command has syntax that this reader does not follow."""


class Group:
    """A list of commands: the whole text, a subshell, a `{ }`, an `if` or a loop."""

    def __init__(self, opener):
        self.opener = opener
        self.condition, self.names = [], []     # the commands before `do`, and the ones since
        self.found = False                      # a wait in the foreground of the group
        self.pending = False                    # a wait in the current list, which a final `&` would put in background

    def end_list(self, background):
        self.found |= self.pending and not background
        self.pending = False

    def polls(self):
        looks = self.opener == "until" or self.opener == "while" and (
            "!" in self.condition or set(self.condition) <= PROBES)
        return looks and bool(self.condition) and set(self.names) <= {":", "true"}


def skip(text, i, close, raw=False):
    """The index after the `close` that ends what was opened just before i. In raw text a backslash is literal."""
    while i < len(text):
        c = text[i]
        if c == close:
            return i + 1
        if raw:
            i += 1
        elif c == "\\":
            i += 2
        elif text[i:i + 2] in ("$(", "${"):
            i = skip(text, i + 2, ")" if text[i + 1] == "(" else "}")
        elif close in ")}" and c in QUOTES:
            i = skip_quote(text, i)
        elif close == ")" and c == "(":
            i = skip(text, i + 1, ")")
        else:
            i += 1
    raise Unsure


def skip_quote(text, i):
    return skip(text, i + 1, text[i], raw=text[i] == "'" and text[i - 1:i] != "$")


def word_end(text, i):
    start = i
    while i < len(text):
        c, before = text[i], text[i - 1] if i > start else ""
        if c == "\\":
            i += 2
        elif c in QUOTES:
            i = skip_quote(text, i)
        elif text.startswith("${", i):
            i = skip(text, i + 2, "}")
        elif c == "(" and before and before in "$=<>":      # $(…), a=(…), <(…)
            i = skip(text, i + 1, ")")
        elif c == "&" and (before and before in "<>" or text.startswith("&>", i)):      # 2>&1, &>file
            i += 1
        elif c in " \t\r\n;|&()":
            break
        else:
            i += 1
    return i


def tokens(text):
    """The operators and words of a command, without comments and heredocs. A quoted word keeps its quotes."""
    while HEREDOC.search(text):
        text = HEREDOC.sub(r"\3", text, count=1)
    i = 0
    while i < len(text):
        operator = OPERATOR.match(text, i)
        if text[i] in " \t\r":
            i += 1
        elif text.startswith("\\\n", i):
            i += 2
        elif text[i] == "#":
            i = text.find("\n", i) if "\n" in text[i:] else len(text)
        elif operator:
            yield operator.group()
            i = operator.end()
        else:
            end = word_end(text, i)
            yield text[i:end]
            i = end


def close_group(stack, token):
    group = stack.pop()
    if not stack or CLOSER[group.opener] != token:
        raise Unsure
    group.end_list(background=False)
    stack[-1].pending |= group.found or group.polls()
    stack[-1].names.append(group.opener)


def scan(command):
    """Whether the command waits in the foreground. Raises Unsure when it cannot tell."""
    stack = [Group(None)]
    start = True                                # the next word is the name of a command
    for token in tokens(command):
        group = stack[-1]
        if token in ("\n", "&") or token[0] == ";":
            group.end_list(background=token == "&")
            start = True
        elif token in ("&&", "||", "|", "|&"):
            start = True
        elif token == "(" and not start or token == "case" and start:
            raise Unsure
        elif token == ")" or start and token in CLOSER.values():
            close_group(stack, token)
            start = False
        elif start and token in CLOSER:
            stack.append(Group(token))
        elif start and token in PREFIXES:
            if token == "do":
                group.condition, group.names = group.names, []
            elif token == "!":
                group.names.append(token)
        elif start:
            name = os.path.basename(token)
            group.names.append(name)
            group.pending |= name == "sleep"
            start = bool(ASSIGNMENT.match(token))
    if len(stack) != 1:
        raise Unsure
    stack[0].end_list(background=False)
    return stack[0].found


def is_wait(command):
    try:
        return scan(command)
    except Unsure:
        return False


def main():
    try:
        call = json.loads(sys.stdin.buffer.read())
        args = call["tool_input"]
        if call["tool_name"] == "Bash" and not args.get("run_in_background") and is_wait(args["command"]):
            print(json.dumps({"hookSpecificOutput": {
                "hookEventName": "PreToolUse", "permissionDecision": "deny", "permissionDecisionReason": REASON}}))
    except Exception:       # a failure of the hook never stops a command
        pass


if __name__ == "__main__":
    main()
