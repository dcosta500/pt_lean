"""Mechanical checks for a pull request of the dcosta500/pt_lean repository (.claude/processo.md, part 1, section "Checks").

    python3 tools/ci_check.py --issue <n>            # locally, in a worktree: committed and uncommitted changes vs origin/main
    python3 tools/ci_check.py --pr <n>               # in CI (policy workflow): everything comes from the GitHub API
    python3 tools/ci_check.py --self-test            # the rules against fixed cases, no network
    python3 tools/ci_check.py --build --base <ref>   # compile the changed Lean modules
    python3 tools/ci_check.py --build-all            # lake build Law and every module under Law/Acts
    python3 tools/ci_check.py --decls <files>        # hash and first line of each notation/macro declaration (MIXFIX_OK)

The --pr mode never checks out, compiles or runs anything of the PR: files, commits and comments are read through the
API, and a changed .py file is only compile()d, never executed.
CI runs it as python3 -I: it imports only the standard library, and a new tools/*.py cannot shadow a module of it.

Checks: the PR names its issue (Closes #n); every changed file is in the issue's scope ('### Scope' or '### Âmbito');
no forbidden construct in changed Lean files; no binary file, symlink or submodule; Law/Acts modules have a header;
triage lines are valid; the gate (labels
gate:qa and gate:revisor, and a '## Gate QA' comment by the maintainer citing the head SHA); the DCO sign-off of every
commit; and the label decisão-humana for a size above the cap, a notation or macro that main does not have, a change to .claude/settings.json (except more deny or
ask entries, or fewer allow entries), to .claude/settings.local.json, .mcp.json or the permission keys of an agent or
skill frontmatter, or to a tools/**/*.py script, the lakefile and toolchain or .github/workflows/. Lean source the scanner cannot read fails closed. Sensitive paths only warn,
for the reviewer. With --issue the gate, the DCO and decisão-humana are warnings; with --pr they fail. Exit status 1
when any check fails.

A Dependabot PR (dependabot[bot], branch dependabot/... here) is exempt from Closes, the scope and the DCO, but may
only change .github/workflows/** and .github/dependabot.yml. A sync PR (branch sync/... in this repository, by GATE_AUTHOR) is exempt from the scope, the size, the content, the gate
and the DCO, but not from decisão-humana: it still needs the label when it changes tools/ci_check.py or
.github/workflows/, or changes .claude/settings.json.
"""
import argparse, hashlib, json, os, re, subprocess, sys, time, urllib.parse

REPO = os.environ.get("GITHUB_REPOSITORY", "dcosta500/pt_lean")
SENSITIVE = ["CLAUDE.md", "CHARTER.md", "CONTRIBUTING.md", ".claude/**", ".github/**", "tools/ci_check.py",
             "tools/worktree.sh", "lakefile.toml", "lean-toolchain", "LICENSE"]
CAP = 1500                                   # added lines, .claude/processo.md part 1, section "Size"
UNCAPPED = ["results/triage/**"]
GATE_AUTHOR = "dcosta500"                    # the only author whose '## Gate QA' comment counts
GATE_LABELS = ("gate:qa", "gate:revisor")
HUMAN = "decisão-humana"                     # set by the coordinator after the human's yes
DCO_FROM_PR = 7                              # PRs from #7 on (the PR of issue #5 is #6)
SETTINGS = ".claude/settings.json"
HUMAN_PATHS = ["tools/**/*.py", ".github/workflows/**", ".claude/settings.local.json", ".mcp.json", "lakefile.toml",
               "lakefile.lean", "lake-manifest.json", "lean-toolchain", ".lake/**"]
BINARY_EXT = (".so", ".dylib", ".dll", ".a", ".o", ".olean", ".ilean", ".c", ".h")   # compiled or loadable, never in a PR
SPECIAL_MODES = {"120000": "a symlink", "160000": "a submodule"}
AGENT_PATHS = [".claude/agents/**/*.md", ".claude/skills/**/*.md", ".claude/commands/**/*.md"]
AGENT_KEYS = ("hooks", "allowed-tools", "tools", "permissionMode", "mcpServers")   # frontmatter keys that grant power
DEPENDABOT_PATHS = [".github/workflows/**", ".github/dependabot.yml"]
ATTRIBUTES = {"simp", "inherit_doc"}         # the attributes main uses; adding one is a change to this file (decisão-humana)
TRIAGE_CODES = {"open-textured", "organisational", "reference-only", "superseded", "data-gap"}  # tools/FORMALIZING.md
# Lean is read against allow-lists in a closed universe: no import but Law, PtLaw and Gen (they import nothing else, so
# only Init is loaded). A word of COMMAND_WORDS may only start an allowed command at column 0; the rest is checked by
# command_findings. The first words are the same rule as tools/batches.py check; the rest runs code when the module
# compiles (IO in any form, the parsers with an interpolated string, whose {...} is code).
BANNED = set("sorry admit axiom native_decide unsafe unsafeCast by_elab run_tac IO BaseIO EIO unsafeIO unsafeBaseIO unsafeEIO s! f! m! println!"
             " throwNamedError throwNamedErrorAt logNamedError logNamedErrorAt logNamedWarning"
             " logNamedWarningAt native ofReduceBool reduceBool reduceNat trustCompiler panic! timeit allocprof evalExpr System on_failure autoParam Lean Syntax OfNat".split())
# and every word that starts with dbg or include_ (include_str reads any file when the module compiles); System is the
# whole namespace of System.FilePath and the like. measured in main, in code outside comments and strings: none of them.
# autoParam T c runs c, a Lean.Syntax, in the interpreter when an argument is elaborated, with no command or tactic; Lean and
# Syntax are its ingredients (main has none of the three). `sleep` is not here: main has a parameter of that name, so only the
# tactic `sleep <num>` fails (SLEEP).
# OfNat: the decimal of (splits := 200) is elaborated as OfNat.ofNat Nat 200 inst (Lean/Elab/BuiltinTerm.lean:192-210, class in
# Init/Prelude.lean:1219), and a user instance `OfNat Nat 200` is the one found: the interpreter then evaluates the config with
# it (round 9 gate). Of the classes of literals and coercions, only OfNat enters a value that is allowed (main has no use of
# it): `true` of +x is the constant Bool.true (Lean/Elab/Tactic/Config.lean:36), OfScientific is for 200.0 (not matched by
# SPLITS), String and Char literals have no class, and NatCast and Coe* need a type mismatch, which `200 : Nat` does not have.
FORBIDDEN = re.compile(r"Macro\.trace|\(\s*config\s*:=")    # (config := t) is a term the interpreter evaluates
INTEGER = re.compile(r"[1-9][0-9]*")            # the value of maxHeartbeats and maxRecDepth: decimal, so 00, 0x0, 0b0 and 0_0 fail
# Config items are not read from the name of a tactic (an atom, a ' or a letter-like character between the name and the item
# cut that reading short, and Lean's identifier has more characters than a regex of words): everywhere in the code, outside
# comments and strings, each `(x :=` and each `+x` is read and checked. An identifier is Lean's: isIdFirst, isIdRest and
# isLetterLike of Init/Meta.lean (letters, letter-likes, _, digits, ', !, ? and sub-scripts), with dots, and «...».
# letter-like characters of Lean's isLetterLike (Init/Meta.lean): Greek but lambda, Pi and Sigma, Coptic, Latin-1 and Extended-A, ...
LETTERLIKE = "\u03b1-\u03ba\u03bc-\u03c9\u0391-\u039f\u03a1\u03a2\u03a4-\u03a9\u03ca-\u03fb\u1f00-\u1ffe\u2100-\u214f\U0001d49c-\U0001d59f\u00c0-\u00d6\u00d8-\u00f6\u00f8-\u017f"
IDENT_FIRST = f"[A-Za-z_{LETTERLIKE}]"
IDENT_REST = f"[A-Za-z0-9_'!?{LETTERLIKE}\u2080-\u2089\u2090-\u209c\u1d62-\u1d6a\u2c7c]"
IDENT_PART = f"(?:{IDENT_FIRST}{IDENT_REST}*|«x»)"
IDENT = f"{IDENT_PART}(?:\\s*\\.\\s*{IDENT_PART})*"       # spaces around the dots: Lean rejects them, so they fail instead of passing
NAMED_ARG = re.compile(rf"\(\s*({IDENT})\s*:=")
SIGN_PLUS = re.compile(rf"\+(?:({IDENT})|\s*(«x»))")           # + glued to an identifier (or to a «...» that had blanks before it)
OPERAND = re.compile(rf"[A-Za-z0-9_'!?)\]}}⟩»{LETTERLIKE}\u2080-\u2089\u2090-\u209c\u1d62-\u1d6a\u2c7c]")
# The named arguments of functions of the project itself (measured in main: 22 identifiers of `(x :=`, 18 of them here): names
# of arguments of functions and lemmas of the project (and of Init's, as in Nat.lt_of_mul_lt_mul_right (a := d)), allowed by name
# anywhere. None coincides with a field of a *Config* structure of the Init, Std or Lean of 4.23.0 (CONFIG_FIELDS: the
# self-test fails if one does, because `decide (n := 1)` would then be a config item the interpreter evaluates). Not here:
# `have` (3 uses in main) is the keyword of a tactic in parentheses, accepted apart in config_findings: the scanner writes
# «have» as «x», so the escaped identifier cannot pass as the keyword.
NAMED_ARGS = set("L R a b c d d1 d2 f j k l m n n1 n2 p rs".split())
SPLITS = re.compile(r"\s*(0|[1-9][0-9]*)\s*\)")          # grind (splits := 200): the only config item of a tactic that main uses
DISCH = re.compile(r"\s*omega\s*\)")                     # simp (disch := omega): the only discharger of main; any other is a tactic
# `+x` sets a Bool field to true: +kernel and +revert are what main uses, and the only ones allowed after the name of a tactic
# or another item; `+native` would run the compiled code. After an operand a `+x` is a sum (`a+b`, `n+1+i`), and passes only
# for the x of main, SUM_NAMES (b, i): `decide+h` is the tactic with a config item, so it fails. No config field has one letter. `-x` has no rule: it only sets a Bool field to false, evaluates no term, and is
# a negation `-x` in 35 places of main; a config item with a term, `(x := term)`, is caught by NAMED_ARG wherever it is.
PLUS_OPTIONS = {"kernel", "revert"}
SUM_NAMES = {"b", "i"}                         # after an operand, as measured in main: a+b, 1+i
SLEEP = re.compile(r"(?<![\w'!?])sleep\s+[0-9]")           # the tactic `sleep <num>` (IO.sleep); num is decimal, 0x, 0b or 0o
HEARTBEATS_MAX = 4000000                       # the largest maxHeartbeats of main
RECDEPTH_MAX = 200000                          # the largest maxRecDepth of main
# The fields of the 29 structures whose name has Config in Init/, Std/ and Lean/ of 4.23.0, with the fields they inherit by
# `extends`: Simp.Config 27, Grind.Config 29, DecideConfig 4 (kernel, native, revert, zetaReduce), Rewrite.Config 4, OmegaConfig 4,
# Contradiction.Config 4, ... (160 names). Generated by a script over ~/.elan/toolchains/leanprover--lean4---v4.23.0/src/lean: it
# strips the comments (so a docstring is not read as a field), tracks namespace/section/end to name each structure, reads the
# header up to `where` for `extends` (resolved by namespace), and takes the names of the lines at the indentation of the body
# (`name : T`, `name := v`, `(a b : T)`, several lines per field included), less `mk` and `private`. Checked by hand against
# the source for the five of the self-test. Used by the +x of one letter and by the self-test (which also checks the fields).
CONFIG_FIELDS = set("""
abstractProof acNf allowLeapSeconds allowSynthFailures andFlattening approx arith assignSyntheticOpaque autoUnfold
backtracking beta binaryProofs bitVecOfNat bool caller canonHeartbeats catchRuntime checkTypes clean commitIndependentGoals
config configKey congrConsts constApprox constructor contextual ctxApprox cutsat decide descend discharge dsimp elimLets
ematch embeddedConstraintSubst emptyType enums eq? eta etaPoly etaStruct exfalso exp expr ext extAll extractClosed
failIfUnchanged filter fixedInt foApprox funext gen genDiseq generalize goal graphviz ground harder hint implementedBy
implicitDefEqProofs implicits index inlineDefs inlinePartial instances intro iota isDefEqStuckEx jp kernel key leave
letToHave lift linarith lookahead main matchEqs max maxDepth maxDischargeDepth maxRecInline maxRecInlineIfReduce maxSteps
maxSuggestions mbtc mctx memoize merge minHeartbeats missing name native newGoals nondep occs offsetCnstrs only
onlyGivenNames option postponeValue preserveBinderNames proc proj proofIrrelevance proofs qlia quasiPatternApprox ref revert
ring ringNull ringSteps searchFuel shortCircuit side singlePass smallThreshold splitDisjunctions splitImp splitIndPred
splitIte splitMatch splitMinMax splitNatAbs splitNatSub splits stderr stdin stdout stepLimit stopAtRfl structures suspend
symm synthAssignedInstances target targetOnly timeout trace transparency trimProofs trivial types underBinder
unfoldPartialApp unificationHints univApprox useContext useDecide usedOnly value verbose zeta zetaDelta zetaHave zetaReduce
zetaUnused
""".split())
OPTIONS = {"maxRecDepth", "maxHeartbeats", "linter.constructorNameAsVariable", "hygiene"}
HEADS = set("import namespace section end open variable universe include def abbrev theorem structure class inductive"
            " instance example attribute set_option macro notation infix infixl infixr prefix postfix mutual where"
            " deriving".split())
MIXFIX = set("notation infix infixl infixr prefix postfix macro".split())   # they add tokens, which the scanner cannot know
HEAD = re.compile(r"(?:@\[[^\]]*\][ \t]*|(?:private|protected|noncomputable|partial|nonrec|local|scoped)\b[ \t]*)*")
IMPORT = re.compile(r"import(?:[ \t]+(?:Law|PtLaw|Gen)(?:\.[A-Za-z_][\w']*)*)+[ \t]*")
TOKEN = re.compile(r"\d+|[^\W\d][\w'!?]*")
# The words that start a command in Lean 4.23.0 (not the # ones, nor the modifiers, nor seal and unseal, which only change
# reducibility): first literal of each `syntax|macro|elab ... : command` of Init/ and Lean/, of each @[builtin_command_parser]
# and of the parsers of Lean/Parser/Command.lean, plus prelude, module and the mixfix words (scratch script over src/lean).
COMMAND_WORDS = set("""
abbrev add_decl_doc attribute aux_def axiom binder_predicate builtin_dsimproc builtin_dsimproc_decl
builtin_grind_propagator builtin_initialize builtin_simproc builtin_simproc_decl builtin_simproc_pattern
class declare_bitwise_int_theorems declare_bitwise_uint_theorems declare_command_config_elab
declare_config_elab declare_int_theorems declare_simp_like_tactic declare_sint_simprocs declare_syntax_cat
declare_uint_simprocs declare_uint_theorems def deriving dsimproc dsimproc_decl elab elab_rules
elab_stx_quot end example export gen_injective_theorems grind_pattern grind_propagator import include
inductive infix infixl infixr init_grind_norm init_quot initialize instance macro macro_rules module mutual
namespace norm_cast_add_elim notation omit opaque open postfix prefix prelude recommended_spelling
register_builtin_option register_error_explanation register_label_attr register_linter_set register_option
register_simp_attr register_tactic_tag reset_grind_attrs run_cmd run_elab run_meta section set_option
set_premise_selector show_panel_widgets simproc simproc_decl simproc_pattern structure syntax
tactic_extension test_extern theorem unif_hint universe variable
""".split())
# sha256 of each notation, infix..., macro declaration of main (the text of mixfix_decls), so a copy passes and anything else
# needs the label decisão-humana. Regenerate: git ls-files -z '*.lean' | xargs -0 python3 tools/ci_check.py --decls
MIXFIX_OK = set("""
0902346d403595f96832781874fd8d08c3633f05eb349a9b811ab521cf3c29e4
1a9a4954d9d3aa94a2d11c8354efc69893ab3e54f15b1e38adcfd0f18ff5e3b2
1e1469ec711c8419833795fe09c391ecca63a58e04704b70b025b9e11c253b53
1fc80822680049849a6ce17b3a82fe40c64f6c37f9092fd0f7327932f0de44f9
201930f777fdc759690bcc774f9f102bd46c98036cbe1be4fc50d26b91d69e09
2a73f91b1c98f5417f170d3d1a4da2974e2295a0632e96ca143dc8b93765c9ed
3c66668ca4fdaa97ed5c6f0106eb9b29f55c4e44ad241ce805fd8e1f82dcd160
3ca6050bc2752b7a0bd3b9912c9c6ed825b01d04a5a1f5fd932576704e71bee7
44f20e118024cc038d55d5b686626f4eea0094690a00da13487a01cc3e981978
49fd6271033c453e027cae20488cfd31090ca66cdeedc556da9c0524ff87f796
54ac34f5958b795bea7de02e277e821a678f95e546e233543a1ec03834e93c17
664f03eb41ac91a30526dbe8ce007c2e7b3175522a27800d976221d4e193dda1
69203ad545101d52ea7801ad9cb2d2990ae2c77e64abd38b5a89dde0acafd0e5
77ce544a6c37793985d7d1117a235e36d9cb53bec09cfb51e168151d0d7c7624
7bd2668116fac61d21071de7e8ad37e6aa2f48a42be4a9c0b2b829dc0e51074e
7fbf8fda262571cd652ccab99a454795ed3aea8a763952d4ed0ace6b4ae6de3b
81ea1980a0d7db55dd895284dbea2a2c638b17cf68c8862b2bf2a5ea4ce91c5a
896882093f5841102176daf3004ee679e4c427a2f4873a2a0e112938e59158bc
8c23ac657f606eedf52436aa00644bf9571ff788c8534c12f6ea598ac291e321
95cb4e50d6b20f4b53cc82bfd02b8cf9af557f6d28b3e9c8f27737bab876a3e2
b3d6a35b985e2115c6a947358856a0f13bd58a35efda4a4cb8b374562d87fe83
ba68cc5700b01478fda2cadcd0ccf605266b2991daa09c7eea0a5a02ffedbb96
c0712d32e1da58825dad7f783bd14553d2ff1f8a2da9f3c2e7d3ebc9029538e8
cd0a330c172195f25decffa3468de3249adcb938b7c7f58a3658aff94430811b
d105362d725de5912cc98ba1ed20a66c9f1d4b440f6591f0184b701c4732e3f0
d7affc3aea155ea0f930773f1961ebbdffb9a59d8ca610bde4df7f34c613b4bc
dec6da47950e8946f0e1e2c7097eab4443bdae0a6af5a20fb0345f19fb628077
fe3b8a051e8d8588a0d26d1a3b7fd316f45bdebc0b28b932bfe640e141d29b6d
""".split())
CHAR_LITERAL = re.compile(r"""'(?:\\x[0-9a-fA-F]{2}|\\u[0-9a-fA-F]{4}|\\[\\"'rnt]|[^\\'\n])'""")
STRING_ESCAPE = re.compile(r"""\\(?:[\\"'rnt\n]|x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4})""")      # with the gap: a \ before a line break
RAW_STRING = re.compile(r'r(#*)"')
# Where the scanner may open something. A comment, string or character begins only at the start of a Lean token (the longest
# match in its token table), so the scanner opens them only after the characters measured in main, and anything else is
# Unreadable. No token of Init, the builtin parsers or the notations of main has "--" or "/-" after them (but <-, \/ and
# /\ have), a " (no token has one), a ' (but ]' ×' ⊕' have), nor letters after them (but #check, #eval): so only BLANK
# before -- and /-, OPEN_OK before " r" and a character, and IDENT_AFTER before the first letter of an identifier x'.
# Lean's isIdFirst and isIdRest (Init/Meta.lean): ASCII, the letter-like ranges and the subscripts; nothing else continues one.
ID_FIRST = re.compile(f"[A-Za-z_{LETTERLIKE}]")
ID_REST = re.compile(f"[A-Za-z0-9_'!?{LETTERLIKE}\u2080-\u2089\u2090-\u209c\u1d62-\u1d6a\u2c7c]")
RISKY_ATOM = re.compile(r"[-/\"'«»#`$\\]")        # in the string of a notation or macro that main does not have: it fails, label or not
BLANK = " \r\n"
OPEN_OK = BLANK + "⟨(,["
IDENT_AFTER = BLANK + "([⟨.|"
SIGNED_OFF = re.compile(r"^Signed-off-by:[ \t]*(.+?)[ \t]*<([^<>\s]+)>[ \t\r]*$", re.M | re.I)


def sh(*args, check=True):
    return subprocess.run(args, capture_output=True, text=True, check=check).stdout


def glob_re(pattern):
    out, i = "", 0
    while i < len(pattern):
        if pattern.startswith("**", i):
            out, i = out + ".*", i + 2
            if pattern.startswith("/", i):
                out, i = out + "/?", i + 1
        elif pattern[i] == "*":
            out, i = out + "[^/]*", i + 1
        else:
            out, i = out + re.escape(pattern[i]), i + 1
    return re.compile(out + r"\Z", re.I)         # APFS and NTFS read Settings.json as settings.json


def matches(path, patterns):
    return any(glob_re(p).match(path) for p in patterns)


def changes(base, worktree):
    """{path: added lines} for files added or modified, and the list of deleted paths."""
    if worktree:
        ref = sh("git", "merge-base", base, "HEAD").strip()
        numstat = sh("git", "diff", "--numstat", "-M", ref)
        status = sh("git", "diff", "--name-status", "-M", ref)
    else:
        numstat = sh("git", "diff", "--numstat", "-M", f"{base}...HEAD")
        status = sh("git", "diff", "--name-status", "-M", f"{base}...HEAD")
    added, deleted = {}, []
    for line in numstat.splitlines():
        a, _, path = line.split("\t", 2)
        if " => " in path:                   # rename: keep the new name
            path = re.sub(r"\{(.*) => (.*)\}", r"\2", path) if "{" in path else path.split(" => ")[1]
            path = path.replace("//", "/")
        added[path] = int(a) if a != "-" else 0
    for line in status.splitlines():
        parts = line.split("\t")
        if parts[0] == "D":
            deleted.append(parts[1])
            added.pop(parts[1], None)
    if worktree:
        for path in sh("git", "ls-files", "--others", "--exclude-standard").splitlines():
            try:
                added[path] = sum(1 for _ in open(path, encoding="utf-8", errors="replace"))
            except OSError:
                added[path] = 0
    return added, deleted


class ApiError(Exception):
    pass


def complete(what, items, want):
    """The pages of the API are cut silently (3000 files, 250 commits): fail when the PR says there are more."""
    if len(items) != want:
        raise ApiError(f"the API returned {len(items)} of {want} {what}")
    return items


def gh_api(path, paginate=False, raw=False, repo=None, binary=False):
    """Text (bytes with binary) of GET repos/<repo>/<path> through gh; only reads."""
    cmd = ["gh", "api"] + (["-H", "Accept: application/vnd.github.raw"] if raw else []) \
        + (["--paginate"] if paginate else []) + [f"repos/{repo or REPO}/{path}"]
    r = subprocess.run(cmd, capture_output=True, **({} if binary else {"text": True, "encoding": "utf-8", "errors": "replace"}))
    if r.returncode:
        err = r.stderr or r.stdout
        raise ApiError(f"{path}: {(err.decode('utf-8', 'replace') if binary else err).strip()}")
    return r.stdout


def json_pages(text):
    """Concatenated JSON documents (one per page of --paginate) as one list."""
    dec, i, out = json.JSONDecoder(), 0, []
    while True:
        while i < len(text) and text[i].isspace():
            i += 1
        if i >= len(text):
            return out
        v, i = dec.raw_decode(text, i)
        out += v if isinstance(v, list) else [v]


def gh_json(path, paginate=False, repo=None):
    pages = json_pages(gh_api(path, paginate, repo=repo))
    return pages if paginate else pages[0]


def gh_file(path, ref, repos, binary=False):
    """Text (bytes with binary) of a file at a commit, read through the API; None when it does not exist there."""
    last = None
    for repo in repos:
        try:
            return gh_api(f"contents/{urllib.parse.quote(path)}?ref={ref}", raw=True, repo=repo, binary=binary)
        except ApiError as e:
            last = e
    if "HTTP 404" in str(last):
        return None
    raise last


# ---- the rules, as pure functions (exercised by --self-test) ----

def scope_of(body):
    m = re.search(r"^###\s+(?:Scope|Âmbito)\s*$(.*?)(?=^###\s|\Z)", body or "", re.M | re.S | re.I)
    if not m:
        return None
    text = m.group(1)
    ticked = re.findall(r"`([^`]+)`", text)
    if ticked:
        return [t.strip() for t in ticked if t.strip()]
    return [re.sub(r"^[-*]\s*", "", l).strip() for l in text.splitlines() if l.strip() and l.strip() != "_No response_"]


def outside_scope(paths, scope):
    return [p for p in paths if not matches(p, scope)]


class Unreadable(Exception):
    """Lean source the scanner cannot read with certainty: the check fails closed."""


def strip_comments(src):
    """Lean source without comments (nested /- -/, and -- to the end of the line) and with the content of every string
    erased: "" stays, and so do the line breaks. No string is read as interpolated, because forbidden_lean forbids the
    parsers that interpolate. A «simple identifier» is its text between spaces, any other «...» the atom «x». Raises
    Unreadable for what Lean would reject or the scanner cannot tell: an unclosed /-, string, r#" or «, a stray '."""
    out, i, n = [], 0, len(src)

    def erased(i, j):               # a multiline string ends on a line that does not start at column 0
        k = src.count("\n", i, j)
        return '"' + "\n" * k + " " * (k > 0) + '"'

    while i < n:
        two, c, prev = src[i:i + 2], src[i], src[i - 1] if i else " "
        j = i + 1
        if two in ("/-", "--") and prev not in BLANK:
            raise Unreadable(f"{two} after {prev!r}: Lean may read a token that ends in it")
        if two == "/-":
            depth, j = 1, i + 3                   # Lean skips the character after /- (/-- and /-! are doc tokens): /-/ is not closed
            while depth:
                if j >= n:
                    raise Unreadable("unclosed /-")
                t = src[j:j + 2]
                depth += 1 if t == "/-" else -1 if t == "-/" else 0
                j += 2 if t in ("/-", "-/") else 1
            nl = "\n" * src.count("\n", i, j)
            if not out or out[-1].endswith("\n"):      # a comment at column 0: what follows stays at column 0
                while j < n and src[j] in " \t":
                    j += 1
                out += [nl] if nl else []
            else:
                out.append(" " + nl)
        elif two == "--":
            j = src.find("\n", i)
            j = n if j < 0 else j
        elif c == "«":
            j = src.find("»", i + 1) + 1
            if not j:
                raise Unreadable("unclosed «")
            # a simple «name» is its text between spaces (so BANNED sees «IO».println; IDENT reads `a. b ` as a.b), except `have`
            # (it must not pass as the tactic) and after a + (SIGN_PLUS needs the item glued to the sign, a space would hide it)
            name, last = src[i + 1:j - 1], next((x.strip()[-1] for x in reversed(out) if x.strip()), "")
            out.append(f" {name} " if re.fullmatch(r"[A-Za-z_][\w']*", name) and name != "have" and last != "+" else "«x»")
        elif c == '"':
            if prev not in OPEN_OK:
                raise Unreadable(f"a \" after {prev!r}")
            while j < n and src[j] != '"':
                m = STRING_ESCAPE.match(src, j) if src[j] == "\\" else None
                if src[j] == "\\" and not m:           # Lean fails in the middle of the string and reads tokens from there
                    raise Unreadable("invalid escape in a string")
                j = m.end() if m else j + 1
            if j >= n:
                raise Unreadable("unclosed string")
            j += 1
            out.append(erased(i, j))
        elif c == "r" and RAW_STRING.match(src, i) and prev in OPEN_OK:
            m = RAW_STRING.match(src, i)
            j = src.find('"' + m.group(1), m.end()) + len(m.group(1)) + 1
            if j <= len(m.group(1)):
                raise Unreadable('unclosed r#"')
            out.append(erased(i, j))
        elif c == "'":
            k = i                                   # the identifier characters before the ', less a leading ! or ?
            while k and ID_REST.match(src[k - 1]):
                k -= 1
            before, k = src[k - 1] if k else " ", k + len(re.match(r"[!?]*", src[k:i]).group())
            if k < i:                               # x' is an identifier, not a number (1') and not after a token (#check')
                if not (ID_FIRST.match(src[k]) and before in IDENT_AFTER):
                    raise Unreadable("a ' that continues neither an identifier nor a token start")
                out.append(c)
            else:
                m = CHAR_LITERAL.match(src, i)
                if not m or prev not in OPEN_OK:
                    raise Unreadable("a ' that is neither part of an identifier nor a character literal at a token start")
                j = m.end()
                out.append("'x' ")
        else:
            out.append(c)
        i = j
    out = "".join(out)
    if out.count("\n") != src.count("\n"):
        raise Unreadable("a line break inside a «...»")      # the line numbers of the two texts must agree
    return out


def command_heads(text):
    """(start of the line, start of the word, word) of each command head: a line at column 0, after attributes and
    modifiers. Blank lines, closing brackets and termination_by or decreasing_by continue the declaration before."""
    for m in re.finditer(r"^\S", text, re.M):
        e = HEAD.match(text, m.start()).end()
        c, t = text[e:e + 1], TOKEN.match(text, e)
        w = t.group() if t else c
        if not (c.isspace() or not c or c in "])}⟩|" or w in ("termination_by", "decreasing_by")):
            yield m.start(), e, w


def mixfix_decls(src):
    """[(first line, text)] of each notation, infix, infixl, infixr, prefix, postfix and macro declaration of src. The text
    is the raw lines (no comment or string erased, trailing blanks off) from the head to the line before the next head,
    without the blank ones at the end: with the strings erased, "q--" and "Dia" would look the same. Raises Unreadable."""
    text = strip_comments(src)
    raw, clean = src.split("\n"), text.split("\n")
    heads = [(text.count("\n", 0, st), w) for st, _, w in command_heads(text)]
    out = []
    for k, (s, w) in enumerate(heads):
        if w in MIXFIX:
            t = heads[k + 1][0] if k + 1 < len(heads) else len(clean)
            while t > s + 1 and not clean[t - 1].strip():
                t -= 1
            lines = [l.rstrip() for l in raw[s:t]]
            out.append((lines[0].strip(), "\n".join(lines)))
    return out


def new_mixfix(src):
    """[(first line, text)] of the notation and macro declarations of src that main does not have (MIXFIX_OK)."""
    return [(first, body) for first, body in mixfix_decls(src) if hashlib.sha256(body.encode()).hexdigest() not in MIXFIX_OK]


def new_decls(src):
    """The notation and macro declarations of src that main does not have (MIXFIX_OK): they need the label decisão-humana.
    An occurrence that is not at the head of a command, or with a risky string, is a finding of forbidden_lean, label or not."""
    try:
        return [first for first, _ in new_mixfix(src)]
    except Unreadable:
        return []                                       # forbidden_lean reports it


def attribute_findings(text):
    """R9: every attribute of @[...] and attribute [...] is in ATTRIBUTES, after local/scoped/-; a nested [ is not read."""
    found = []
    for m in re.finditer(r"(?:@|\battribute\s*)\[([^\]]*)\]", text):
        if "[" in m.group(1):
            found.append("attribute not allowed: nested [")
        for part in m.group(1).split(","):
            name = (re.match(r"(?:(?:local|scoped)\s+|-)?\s*(\S*)", part.strip()).group(1))
            if name not in ATTRIBUTES:
                found.append(f"attribute not allowed: {name}")
    return found


def config_findings(text):
    """The config items of tactics, read wherever they are (not from the name of a tactic): `(x := v)` with x outside NAMED_ARGS,
    splits (a decimal) and disch (omega), and `+x` with x outside PLUS_OPTIONS (or the b and i of a sum after an operand).
    text is without comments and the content of strings."""
    found = set()
    for m in NAMED_ARG.finditer(text):
        name, rest = "".join(m.group(1).split()), text[m.end():]
        if name == "splits":
            ok = SPLITS.match(rest)
        elif name == "disch":
            ok = DISCH.match(rest)
        else:
            ok = name in NAMED_ARGS or name == "have"       # `(have := h; t)`: the keyword, a tactic in parentheses (never «have»)
        if not ok:
            found.add(f"named argument or tactic config not allowed: ({name} := ...)")
    for m in SIGN_PLUS.finditer(text):
        name, before = "".join((m.group(1) or "«x»").split()), text[m.start() - 1:m.start()]
        if name in PLUS_OPTIONS or before and OPERAND.match(before) and name in SUM_NAMES and name not in CONFIG_FIELDS:
            continue
        found.add(f"glued +{name} is read as a tactic option and is not allowed (only +kernel, +revert); "
                  f'for a sum write it with spaces, e.g. "a + {name}"')
    return found


def command_findings(text):
    """R9: the allow-list of commands. A line at column 0 starts an allowed command (after attributes and modifiers) or
    continues one; a word of COMMAND_WORDS is accepted only at such a head, except end, deriving instance and the
    `open ... in` and `set_option ... in` of a term; imports are Law, PtLaw and Gen; # and a letter, a set_option
    outside OPTIONS, a maxHeartbeats or maxRecDepth that is not a decimal or is above the largest of main, a config item
    outside the allow-lists (config_findings), the tactic `sleep <num>` and the words of BANNED are not. text is already without comments and the content of strings."""
    found, heads = set(), set()
    for start, e, w in command_heads(text):
        if w not in HEADS:
            found.add(f"command not allowed at line {text.count(chr(10), 0, e) + 1}: {w}")
        elif w == "import" and not IMPORT.fullmatch(text[start:].split("\n", 1)[0].rstrip()):
            found.add("import outside Law, PtLaw and Gen")
        heads.add(e)
    prev = ""
    for t in TOKEN.finditer(text):
        w = t.group()
        if w in BANNED or w.startswith(("dbg", "include_")):
            found.add(w)
        elif w in COMMAND_WORDS and t.start() not in heads and not (
                w in ("end", "deriving") or w == "instance" and prev == "deriving"
                or w in ("open", "set_option") and "in" in TOKEN.findall(text[t.end():text.find("\n", t.end()) % (len(text) + 1)])):
            found.add(f"{w} outside the head of a command")
        prev = w
    found |= {"set_option " + m.group(1) for m in re.finditer(r"set_option\s+(\S+)", text) if m.group(1) not in OPTIONS}
    found |= {m.group(0) for m in FORBIDDEN.finditer(text)}
    found |= {f"set_option {m.group(1)} {m.group(2)}" for m in re.finditer(r"set_option\s+(maxHeartbeats|maxRecDepth)\s+(\S*)", text)
              if not INTEGER.fullmatch(m.group(2)) or int(m.group(2)) > (HEARTBEATS_MAX if m.group(1) == "maxHeartbeats" else RECDEPTH_MAX)}
    found |= {"sleep <num>" for _ in SLEEP.finditer(text)}
    found |= config_findings(text)
    return found | ({"# command"} if re.search(r"#[A-Za-z_]", text) else set())


def forbidden_lean(src):
    """The forbidden constructs found in Lean source outside comments (R9); one finding if it cannot be read."""
    try:
        text, decls = strip_comments(src), new_mixfix(src)
    except Unreadable as e:
        return [f"unreadable Lean source ({e})"]
    risky = {f"notation or macro with a string Lean may read as a comment or part of a token: {first[:40]}" for first, body in decls
             if any(RISKY_ATOM.search(a) for a in re.findall(r'"((?:[^"\\]|\\.)*)"', body))}
    return sorted(command_findings(text) | set(attribute_findings(text)) | risky)


def triage_failures(path, text):
    fails = []
    for n, line in enumerate(text.splitlines(), 1):
        if not line.strip():
            continue
        try:
            r = json.loads(line)
        except ValueError as e:
            fails.append(f"{path}:{n}: not JSON ({e})")
            continue
        if not isinstance(r, dict) or set(r) != {"act", "ctx", "label", "code", "why"}:
            fails.append(f"{path}:{n}: keys must be act, ctx, label, code, why")
        elif r["code"] not in TRIAGE_CODES:
            fails.append(f"{path}:{n}: unknown code {r['code']!r}")
        elif len(str(r["why"]).strip()) < 15:
            fails.append(f"{path}:{n}: 'why' is not a specific reason")
    return fails


def content_failures(path, text):
    """Failures from the content of one added or modified file; text is read, never run."""
    fails, low = [], path.lower()
    if low.endswith(".lean"):
        if not path.endswith(".lean"):
            fails.append(f"{path}: the extension must be exactly .lean (Lake compiles Q.LEAN as the module Q on a case-insensitive disk)")
        bad = forbidden_lean(text)
        if bad:
            fails.append(f"{path}: forbidden construct outside comments: " + ", ".join(bad))
        if low.startswith("law/acts/") and "/-!" not in text:
            fails.append(f"{path}: no module header /-! ... -/")
    if low.startswith("results/triage/") and low.endswith(".jsonl"):
        fails += triage_failures(path, text)
    if low.endswith(".py"):
        try:
            compile(text, path, "exec")          # parses only, nothing runs
        except Exception as e:
            fails.append(f"{path}: does not compile: {e}")
    return fails


def binary_failures(path, data):
    """A compiled or loadable file, or one that is not UTF-8 text (a NUL byte, bytes that do not decode); data is bytes."""
    if path.lower().endswith(BINARY_EXT):
        return [f"{path}: a compiled or loadable file ({path.rsplit('.', 1)[-1]})"]
    try:
        data.decode("utf-8")
    except UnicodeDecodeError:
        return [f"{path}: not UTF-8 text"]
    return [f"{path}: a NUL byte, so not text"] if b"\0" in data else []


def mode_failures(modes):
    """{path: git mode} of the files added or modified: a symlink (120000) or a submodule (160000) fails."""
    return [f"{p}: is {SPECIAL_MODES[m]} (mode {m})" for p, m in sorted(modes.items()) if m in SPECIAL_MODES]


def case_clashes(paths, names):
    """The paths spelled, in the file or in a folder of it, like another entry of the tree but for the case (the same file on
    APFS or NTFS); names(parts) are the entries of the folder at the path parts."""
    return [p for p in paths for ps in [p.split("/")]
            if any(n != ps[k] and n.lower() == ps[k].lower() for k in range(len(ps)) for n in names(ps[:k]))]


def head_modes(paths, head, repos, clashes=None):
    """{path: git mode} read through the trees API, as the contents API follows symlinks: from the tree of the head
    commit down the folders of the paths, one call for each folder."""
    last = None
    for repo in repos:
        try:
            root = gh_json(f"git/commits/{head}", repo=repo)["tree"]["sha"]
            break
        except ApiError as e:
            last = e
    else:
        raise last
    cache = {}

    def folder(parts):                       # {name: (mode, sha)} of the folder at the path `parts`
        key = "/".join(parts)
        if key not in cache:
            sha = root if not parts else folder(parts[:-1]).get(parts[-1], ("", ""))[1]
            tree = gh_json(f"git/trees/{sha}", repo=repo) if sha else {"tree": []}
            if tree.get("truncated"):
                raise ApiError(f"git/trees/{sha}: the folder is too big to read")
            cache[key] = {e["path"]: (e["mode"], e["sha"]) for e in tree["tree"]}
        return cache[key]

    if clashes is not None:
        clashes += case_clashes(paths, folder)
    return {p: folder(p.split("/")[:-1]).get(p.split("/")[-1], ("", ""))[0] for p in paths}


def gate_failures(labels, comments, sha):
    """R4: both gate labels, and the last '## Gate QA' comment by GATE_AUTHOR cites the full head SHA."""
    fails = [f"missing the label {l}" for l in GATE_LABELS if l not in labels]
    gates = sorted((c for c in comments if (c.get("user") or {}).get("login", "").lower() == GATE_AUTHOR
                    and (c.get("body") or "").lstrip().startswith("## Gate QA")),
                   key=lambda c: (c.get("created_at", ""), c.get("id", 0)))
    if not re.fullmatch(r"[0-9a-f]{40}", sha or ""):
        fails.append(f"the head SHA {sha!r} is not 40 hex digits")
    elif not gates:
        fails.append(f"no '## Gate QA' comment by {GATE_AUTHOR}")
    elif not re.search(r"(?<![0-9a-f])" + sha + r"(?![0-9a-f])", gates[-1]["body"].lower()):
        fails.append(f"the last '## Gate QA' comment does not cite the head SHA {sha}")
    return fails


def dco_failures(commits):
    """R10: every commit with at most one parent has a Signed-off-by line with the author's email."""
    fails = []
    for c in commits:
        if len(c.get("parents", [])) > 1:
            continue
        email = (((c.get("commit") or {}).get("author") or {}).get("email") or "").lower()
        signed = [e.lower() for _, e in SIGNED_OFF.findall((c.get("commit") or {}).get("message") or "")]
        short = c.get("sha", "")[:9]
        if not signed:
            fails.append(f"commit {short} has no Signed-off-by line (git commit -s)")
        elif not email or email not in signed:
            fails.append(f"commit {short}: the Signed-off-by email is not the author's ({email or 'none'})")
    return fails


def settings_weakened(base, head):
    """R6: why .claude/settings.json went from base to head (texts, None when absent) needs the human. Any difference
    does, except more entries in permissions.deny or permissions.ask, and fewer in permissions.allow (as sets)."""
    if head is None:
        return [] if base is None else [f"{SETTINGS} deleted"]
    if head == base:
        return []
    try:
        h = json.loads(head)
    except ValueError:
        h = None
    if not isinstance(h, dict):
        return [f"{SETTINGS} is not a valid JSON object"]
    try:
        b = json.loads(base) if base is not None else {}
    except ValueError:
        b = {}
    b = b if isinstance(b, dict) else {}

    def split(cfg):
        """cfg without the three permission lists, and those lists (None when absent)."""
        rest, lists = dict(cfg), {}
        p = rest.get("permissions")
        if isinstance(p, dict):
            p = dict(p)
            for key in ("allow", "deny", "ask"):
                lists[key] = p.pop(key, None)
            rest["permissions"] = p
            if not p:
                del rest["permissions"]
        return rest, lists

    def entries(v):
        return {json.dumps(x, sort_keys=True) for x in v} if isinstance(v, list) else set()

    (brest, blists), (hrest, hlists) = split(b), split(h)
    reasons = []
    for key in sorted(set(brest) | set(hrest)):
        if key == "permissions" and isinstance(brest.get(key), dict) and isinstance(hrest.get(key), dict):
            bp, hp = brest[key], hrest[key]
            reasons += [f"permissions.{k} changed" for k in sorted(set(bp) | set(hp)) if bp.get(k) != hp.get(k)]
        elif brest.get(key) != hrest.get(key):
            reasons.append(f"{key} changed")
    for key in ("allow", "deny", "ask"):
        bv, hv = blists.get(key), hlists.get(key)
        if (bv is not None and not isinstance(bv, list)) or (hv is not None and not isinstance(hv, list)):
            if bv != hv:
                reasons.append(f"permissions.{key} changed")
            continue
        gained, lost = entries(hv) - entries(bv), entries(bv) - entries(hv)
        if key == "allow" and gained:
            reasons.append("permissions.allow gains: " + ", ".join(sorted(gained)))
        if key != "allow" and lost:
            reasons.append(f"permissions.{key} loses: " + ", ".join(sorted(lost)))
    return reasons


def frontmatter(text):
    """{key: lines} of the AGENT_KEYS in the YAML frontmatter (between the '---' lines at the top); None gives {}."""
    lines = (text or "").lstrip("\ufeff").splitlines()
    out, key = {}, None
    if lines and lines[0].strip() == "---":
        for l in lines[1:]:
            if l.strip() == "---":
                break
            m = re.match(r"""["']?([\w-]+)["']?\s*:""", l)
            key = m.group(1) if m else key
            if key in AGENT_KEYS and l.strip() and not l.lstrip().startswith("#"):
                out.setdefault(key, []).append(l.rstrip())
    return out


def agent_changes(path, base, head):
    """R6: the AGENT_KEYS whose frontmatter differs between base and head of an agent or skill file."""
    b, h = frontmatter(base), frontmatter(head)
    return [f"{path}: frontmatter key {k} changed" for k in AGENT_KEYS if b.get(k) != h.get(k)]


def human_reasons(paths, size, settings, agents=(), decls=()):
    """R6 and R7: what needs the label decisão-humana (decls: the notations and macros that main does not have)."""
    reasons = [f"{s} in {SETTINGS}" for s in settings] + list(agents) + list(decls)
    changed = [p for p in paths if matches(p, HUMAN_PATHS)]
    if changed:
        reasons.append("changes the verification: " + ", ".join(changed))
    if size > CAP:
        reasons.append(f"{size} added lines, above the cap of {CAP}")
    return reasons


def sync_reasons(paths, settings, agents=()):
    """R6 for a sync PR: the same as human_reasons, without the size (a sync PR has no cap)."""
    return human_reasons(paths, 0, settings, agents)


def is_dependabot(login, branch, head_repo):
    return login == "dependabot[bot]" and branch.startswith("dependabot/") and head_repo == REPO


def human_needed(reasons, labels):
    return [] if HUMAN in labels else reasons


# ---- reading a change: from the API (PR) or from git (local) ----

def pr_change(n):
    """Everything about PR n, read through the API; nothing of the PR is checked out or run."""
    pr = gh_json(f"pulls/{n}")
    head, base = pr["head"]["sha"], pr["base"]["sha"]
    repos = [r for r in dict.fromkeys([(pr["head"].get("repo") or {}).get("full_name"), REPO]) if r]
    added, deleted, paths, clashes = {}, [], set(), []
    for f in complete("files", gh_json(f"pulls/{n}/files", paginate=True), pr["changed_files"]):
        paths.add(f["filename"])
        if f.get("previous_filename"):
            paths.add(f["previous_filename"])
            deleted.append(f["previous_filename"])
        if f["status"] == "removed":
            deleted.append(f["filename"])
        else:
            added[f["filename"]] = f["additions"]
    return {
        "pr": pr, "labels": {l["name"] for l in pr["labels"]}, "branch": pr["head"]["ref"], "head": head,
        "added": added, "deleted": deleted, "paths": sorted(paths),
        "read": lambda p: gh_file(p, head, repos),
        "read_bytes": lambda p: gh_file(p, head, repos, binary=True),
        "modes": lambda: head_modes(sorted(added), head, repos, clashes), "clashes": lambda: clashes,
        "read_base": lambda p: gh_file(p, base, [REPO]),
        "commits": lambda: complete("commits", gh_json(f"pulls/{n}/commits", paginate=True), pr["commits"]),
        "comments": lambda: gh_json(f"issues/{n}/comments", paginate=True),
    }


def local_change(base):
    ref = sh("git", "merge-base", base, "HEAD").strip()
    added, deleted = changes(base, worktree=True)

    def read(p):
        try:
            return open(p, encoding="utf-8").read()
        except OSError:
            return None

    def read_bytes(p):
        try:
            return open(p, "rb").read()
        except OSError:
            return None

    def modes():
        out = {}
        for line in sh("git", "-c", "core.quotepath=off", "diff", "--raw", "-M", ref).splitlines():
            meta, *names = line.split("\t")
            out[names[-1]] = meta.split()[1]
        return {**{p: "120000" for p in added if os.path.islink(p)}, **out}

    def clashes():
        tree = {}
        for q in sh("git", "-c", "core.quotepath=off", "ls-files").splitlines():
            for k, name in enumerate(q.split("/")):
                tree.setdefault(tuple(q.split("/")[:k]), set()).add(name)
        return case_clashes(sorted(added), lambda parts: tree.get(tuple(parts), ()))

    def read_base(p):
        r = subprocess.run(["git", "show", f"{ref}:{p}"], capture_output=True, text=True)
        return r.stdout if r.returncode == 0 else None

    def commits():
        out = []
        for rec in sh("git", "log", "--format=%H%x1f%P%x1f%ae%x1f%B%x1e", f"{ref}..HEAD").split("\x1e"):
            if rec.strip():
                sha, parents, email, msg = rec.strip("\n").split("\x1f", 3)
                out.append({"sha": sha, "parents": parents.split(), "commit": {"message": msg, "author": {"email": email}}})
        return out

    return {"pr": None, "labels": set(), "branch": "", "head": None, "added": added, "deleted": deleted,
            "paths": sorted(set(added) | set(deleted)), "read": read, "read_bytes": read_bytes, "modes": modes, "clashes": clashes, "read_base": read_base, "commits": commits,
            "comments": lambda: []}


def settings_reasons(ch, paths):
    """Why .claude/settings.json is weaker in this change, [] when it is not touched."""
    other = [f"{p} is {SETTINGS} on a case-insensitive disk" for p in paths if p.lower() == SETTINGS and p != SETTINGS]
    if SETTINGS not in paths:
        return other
    return other + settings_weakened(ch["read_base"](SETTINGS), None if SETTINGS in ch["deleted"] else ch["read"](SETTINGS))


def agent_reasons(ch, paths):
    """Why the permissions of an agent or a skill (.claude/agents, .claude/skills) change in this change."""
    return [r for p in paths if matches(p, AGENT_PATHS)
            for r in agent_changes(p, ch["read_base"](p), None if p in ch["deleted"] else ch["read"](p))]


def report_human(reasons, labels, pr, fails, warns):
    for reason in reasons:
        if not human_needed([reason], labels):
            print(f"decided by the human ({HUMAN}): {reason}")
        else:
            (fails if pr else warns).append(f"needs the label {HUMAN}: {reason}" if pr
                                            else f"the PR will need the label {HUMAN}: {reason}")


def check(args):
    fails, warns = [], []
    ch = pr_change(args.pr) if args.pr else local_change(args.base)
    pr, labels, issue = ch["pr"], ch["labels"], args.issue
    if pr:
        m = re.search(r"(?i)\b(?:closes|fixes|resolves)\s+#(\d+)", pr["body"] or "")
        issue = int(m.group(1)) if m else None
        # a fork cannot claim the exemption just by naming its branch sync/...
        if ch["branch"].startswith("sync/") and (pr["head"].get("repo") or {}).get("full_name") == REPO \
                and pr["user"]["login"] == GATE_AUTHOR:
            print("sync PR: scope, size, content, gate and DCO checks do not apply; decisão-humana still does")
            report_human(sync_reasons(ch["paths"], settings_reasons(ch, ch["paths"]), agent_reasons(ch, ch["paths"])),
                         labels, pr, fails, warns)
            for w in warns:
                print("WARN", w)
            for f in fails:
                print("FAIL", f)
            print("OK" if not fails else f"{len(fails)} failed")
            return 1 if fails else 0
    added, paths = ch["added"], ch["paths"]
    print(f"{len(paths)} files changed against {args.base if not pr else 'the base of the PR'}")

    bot = bool(pr) and is_dependabot(pr["user"]["login"], ch["branch"], (pr["head"].get("repo") or {}).get("full_name"))
    if bot:
        out = outside_scope(paths, DEPENDABOT_PATHS)
        if out:
            fails.append("a Dependabot PR may only change " + ", ".join(DEPENDABOT_PATHS) + ": " + ", ".join(out))
    elif issue is None:
        fails.append("the PR body does not name its issue (Closes #<n>)")
    else:
        issue_json = gh_json(f"issues/{issue}")
        scope = scope_of(issue_json["body"])
        if not scope:
            fails.append(f"issue #{issue} has no '### Scope' or '### Âmbito' section with paths")
        else:
            out = outside_scope(paths, scope)
            if out:
                fails.append(f"outside the scope of #{issue}: " + ", ".join(out))
        if pr and pr["user"]["login"] not in [a["login"] for a in issue_json.get("assignees") or []]:
            warns.append(f"issue #{issue} is not assigned to {pr['user']['login']} (R1)")

    modes, decls = ch["modes"](), []
    fails += mode_failures(modes) + [f"{p}: spelled like another path of the tree, but for the case" for p in ch["clashes"]()]
    for path in sorted(added):
        if modes.get(path) in SPECIAL_MODES:
            continue
        data = ch["read_bytes"](path)
        bad = [] if data is None else binary_failures(path, data)
        if data is None:
            (fails if pr else warns).append(f"{path}: cannot be read")
        elif bad:
            fails += bad
        elif path.lower().endswith((".lean", ".py", ".jsonl")):
            text = data.decode("utf-8")
            fails += content_failures(path, text)
            if path.lower().endswith(".lean"):
                decls += [f"{path}: notation or macro that main does not have: {d[:60]}" for d in new_decls(text)]

    size = sum(n for p, n in added.items() if not matches(p, UNCAPPED))
    print(f"{size} added lines counted against the cap of {CAP}")
    report_human(human_reasons(paths, size, settings_reasons(ch, paths), agent_reasons(ch, paths), decls), labels, pr, fails, warns)
    sensitive = [p for p in paths if matches(p, SENSITIVE)]
    if sensitive:
        warns.append("sensitive paths, for the reviewer: " + ", ".join(sensitive))

    if pr:
        gate = gate_failures(labels, ch["comments"](), ch["head"])
        dco = dco_failures(ch["commits"]()) if pr["number"] >= DCO_FROM_PR and not bot else []
        fails += ["gate: " + g for g in gate] + ["DCO: " + d for d in dco]
    else:
        warns += ["the PR will need the gate (R4): labels " + " and ".join(GATE_LABELS)
                  + f", and a '## Gate QA' comment by {GATE_AUTHOR} citing the head SHA"]
        warns += ["DCO: " + d for d in dco_failures(ch["commits"]())]

    for w in warns:
        print("WARN", w)
    for f in fails:
        print("FAIL", f)
    print("OK" if not fails else f"{len(fails)} failed")
    return 1 if fails else 0


def self_test():
    results = []

    def case(name, ok):
        results.append(ok)
        print("PASS" if ok else "FAIL", name)

    # scope: both headings are read, a path outside the scope is found
    case("scope: '### Scope'", scope_of("### Scope\n\n- `Law/Acts/x.lean`\n\n### Other\n") == ["Law/Acts/x.lean"])
    case("scope: '### Âmbito'", scope_of("### Âmbito\n`Law/Acts/**` `results/*.jsonl`") == ["Law/Acts/**", "results/*.jsonl"])
    case("scope: no section", scope_of("### Problem\nx") is None)
    case("scope: path outside is a failure", outside_scope(["Law/Acts/x.lean", "tools/ci_check.py"], ["Law/Acts/**"]) == ["tools/ci_check.py"])
    case("scope: paths inside pass", outside_scope(["Law/Acts/a/b.lean"], ["Law/Acts/**"]) == [])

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

    # DCO
    def commit(msg, email="a@b.pt", parents=1):
        return {"sha": "0123456789abcdef", "parents": [{}] * parents, "commit": {"message": msg, "author": {"email": email}}}

    case("dco: signed-off passes", dco_failures([commit("feat: x\n\nSigned-off-by: Ana <a@b.pt>")]) == [])
    case("dco: email case is ignored", dco_failures([commit("x\n\nSigned-off-by: Ana <A@B.PT>")]) == [])
    case("dco: no sign-off fails", dco_failures([commit("feat: x")]) != [])
    case("dco: another email fails", dco_failures([commit("x\n\nSigned-off-by: Ana <c@d.pt>")]) != [])
    case("dco: a merge commit is skipped", dco_failures([commit("Merge branch", parents=2)]) == [])
    case("dco: one bad commit among good ones fails", len(dco_failures([commit("x\n\nSigned-off-by: A <a@b.pt>"), commit("y")])) == 1)

    # Lean: what runs at compile time or hides what does
    typical = ("import Law.Common\nimport Gen.X\n\n/-! module -/\nnamespace Foo\nopen Nat in\nstructure S where\n  a : Nat\n"
               "  deriving Repr\n\ndef xs : List Nat := [\n  1,\n  2\n]\n\ndef doc : String := \"\nArtigo 1\ntext\"\n"
               "set_option maxRecDepth 2000 in\n@[simp] theorem t : True := trivial\nlocal notation \"ε\" => 0\n"
               "infixr:25 \" ⊕⊕ \" => Nat.add\nprivate theorem p : True := trivial\nnoncomputable def n : Nat := 0\n"
               "def «Transferências correntes» := 1\nderiving instance Repr for S\nend Foo\n")
    case("lean: a typical file of main passes", forbidden_lean(typical) == [])
    for src in ("import «Lean»\nopen Lean Meta Simp\ndef foo (n : Nat) : Nat := n\nsimproc [simp] boom (foo _) := fun _ => do\n"
                "  «IO».println \"RAN\"\n  return .continue\nexample : foo 1 = 1 := by simp",
                "def s : String := \"{ /- \"\n#eval IO.println \"RAN3\"\ndef t : String := \"-/ }\"", "dbg_trace \"x\"",
                "def s := s!\"a\"", "def s := f!\"a\"", "def c := 'a's!\"x\"", "def s := m! \"a\"", "def s := Macro.trace[x] \"a\"",
                "def foo := 1 simproc [simp] boom (foo _) := fun _ => 1", "def a := 1 run_cmd foo", "def a := 1initialize x : Nat := 1",
                "def a := 1 open IO", "#guard true", "/- c -/ #eval 1", "example : True := by_elab pure ()",
                "def a : Nat := unsafeCast (1 : Nat)", "macro \"t\" : tactic => `(tactic| exact $(dbgTrace \"x\" fun _ => 1))", "export IO (println)", "opaque f : Nat", "import Init", "import Law.«X»",
                "import Law.Common Lean", "prelude", "module", "set_option trace.Meta true", "foo bar", "def f := 1\n(foo)\n.x",
                "def f := IO.println \"x\"", "#eval 1 + 1", "syntax \"foo\" : term", "theorem t : True := sorry", "-- note\n#eval 1",
                "def s := \"--\"; #eval 1", "def s := \"/-\"\n#eval 1\ndef t := \"-/\"", "/- a /- b -/ #eval 1 -/ #eval 2",
                "import Lean", "import Lean.Elab.Command", "run_cmd foo", "@[extern \"c\"] def f := 1",
                "@[inline, extern \"c\"] def f := 1", "initialize x : IO.Ref Nat <- IO.mkRef 0", "elab \"foo\" : term => pure x",
                "axiom a : False", "unsafe def f := 1", "set_option maxHeartbeats 0 in\nexample := rfl", "def c := '\"'\n#eval 1",
                "def «--» := 1; #eval IO.println \"x\"", "def «/-» := 1\n#eval 1\ndef «-/» := 2", "def «\"» := 1\n#eval 1",
                "def «'» := 1\n#eval 1", "def «x» := 1\n#eval 1", "def «x» := 1; sorry", "def «a b» := 1\n  initialize x := 1",
                "attribute [extern \"c\"] f", "attribute  [ inline, extern ] f", "attribute [local simp, extern \"c\"] f",
                "open IO in\ndef foo : IO Unit := do let _ ← Process.output {cmd := \"sh\"}\n@[init foo] opaque bar : Unit",
                "attribute [init foo] bar", "def f : Nat := (unsafeBaseIO (pure 1))", "@[simp, builtin_init x] def f := 1",
                "@[implemented_by g] def f := 1", "@[csimp] theorem t : f = g := rfl", "attribute [instance] foo",
                "@[reducible, macro x] def f := 1", "@[simp, simp [x], extern \"c\"] def f := 1", "@[] def f := 1",
                "import Lake", "import Lake.DSL", "def «x := 1\n#eval 1", "def s := \"abc\n#eval 1", "def s := r#\"abc\n#eval 1",
                "/- #eval 1", "def «a := 1", "def s := 'ab'", "def x := 1 ''",
                "notation \"q\\\"\" => 1\ndef x := q\" #eval 1",
                "macro \"boom\" : command => do let t ← `((2 + 2 : Nat)); pure ⟨Lean.Syntax.node Lean.SourceInfo.none `Lean.Parser.Command.eval"
                " #[Lean.mkAtom (\"#ev\" ++ \"al\"), t.raw]⟩\nboom", "macro \"x\" : tactic => do skip", "macro \"x\" : term => `(1)",
                "macro_rules\n  | `(x) => `(y)", "macro \"x\" : tactic => `(tactic| skip) <|> pure (Lean.mkIdent `x)",
                "macro \"x\" : tactic =>\n  `(tactic| exact $(Lean.quote 1))", "macro \"x\" : tactic => `(tactic| exact t.raw)",
                "macro \"x\" v:term : command => `(tactic| skip)", "macro \"x\" v:foo : tactic => `(tactic| skip)",
                "open Lean in macro \"x\" : tactic => `(tactic| skip)", "@[macro foo] def f := 1", "notation \"x\" => Lean.mkAtom",
                "infixl:65 \" +++ \" => Syntax.mk",
                'def s : String := include_str "x"', 'def s := include_bytes "x"', 'def s := «include_str» "x"',
                'theorem t : True := by decide (config := { kernel := true, x := System.FilePath.mk "a" })',
                'theorem t : True := by decide\n  (config := { kernel := true })', 'theorem t : True := by simp ( config:= {})',
                'def x := timeit "a" (pure ())', 'def x := allocprof "a" (pure ())', 'def x := panic! "x"',
                'def x := Lean.Elab.evalExpr', 'def x := System.FilePath.mk "a"', 'open System in\ndef x := 1',
                'theorem t : True := by simp +foo', 'theorem t : True := by decide +kernel +foo',
                'theorem t : True := by decide +native', 'theorem t : True := by omega +x',
                'theorem t : True := by\n  simp_all?\n    +arith\n  trivial', 'theorem t : True := by simp +«x y»',
                'theorem t : True := by decide (kernel := true)', 'theorem t : True := by simp (maxSteps := 10) [h]',
                'theorem t : True := by omega (splitDisjunctions := false)', 'theorem t : True := by norm_num1 +foo',
                'theorem t : True := by simp +«foo»', 'theorem t : True := by simp + «foo»',
                'theorem t : True := by simp (maxSteps := 10)', 'theorem t : True := by grind (splits := x)',
                'theorem t : True := by grind (splits := 0x10)', 'theorem t : True := by grind (splits := 1 + 1)',
                'theorem t : True := by grind (splits := 200) (maxSteps := 5)', 'theorem t : True := by grind (splits := 200) +foo',
                'theorem t : True := by decide +kernel (zeta := true)', 'theorem t : True := by simp?! (x := 1)',
                'theorem t : True := by simp_arith! +foo', 'theorem t : True := by decide(kernel := true)',
                'theorem t : True := by decide+foo', 'theorem t : True := by grind? (ematch := 1)',
                'theorem t : True := by mvcgen +foo', 'theorem t : True := by try? +foo',
                'set_option maxHeartbeats 00 in\nexample := rfl', 'set_option maxHeartbeats 0x0 in\nexample := rfl',
                'set_option maxHeartbeats 0b0 in\nexample := rfl', 'set_option maxHeartbeats 0_0 in\nexample := rfl',
                'set_option maxRecDepth 0 in\nexample := rfl', 'set_option maxRecDepth 0400 in\nexample := rfl',
                'set_option maxRecDepth 1e3 in\nexample := rfl', 'set_option maxHeartbeats\nexample := rfl',
                'theorem t : x := by\n  .decide (kernel := (panic "x" : Bool))', 'theorem t : x := by\n  .simp (maxSteps := 1)',
                'theorem t : x := by · .decide +foo', 'theorem t : x := by grind on_failure x',
                # gate of round 8, 1-4 (text only): an atom, a ' or a letter-like character before the item, autoParam
                'theorem t : x := by simp? ! (maxSteps := (panic "RAN" : Nat))', 'theorem t : x := by simpa ? (x := (panic "RAN" : Nat))',
                'theorem t : x := by decide (disch\' := 1) (kernel := (panic "RAN" : Bool))',
                'theorem t : x := by decide (disch! := 1) (kernel := (panic "RAN" : Bool))',
                'theorem t : x := by decide +kernel! (kernel := (panic "RAN" : Bool))',
                'theorem t : x := by decide (№ := 1) (kernel := (panic "RAN" : Bool))',
                'theorem t : x := by decide (disch.x := 1) (kernel := (panic "RAN" : Bool))',
                'theorem t : x := by decide (discharger := 1) (kernel := (panic "RAN" : Bool))',
                'theorem t : x := by decide+native', 'theorem t : x := by decide +kernel+native', 'theorem t : x := by decide + «native»',
                'theorem t : x := by decide +«native»', 'theorem t : x := by decide +native!', 'theorem t : x := by decide +h', 'theorem t : x := by decide+h', 'theorem t : x := by decide+c', 'def x := a+h', 'def x := a+bb',
                'theorem t : x := by decide (a.«b» := 1)', 'theorem t : x := by decide («a».b := 1)', 'theorem t : x := by decide (a. b := 1)',
                'theorem t : x := by decide ( a .b := 1)', 'theorem t : x := by decide («have» := 1)', 'theorem t : x := by decide («x y» := 1)',
                'theorem t : x := by decide (kernel := true)', 'theorem t : x := by simp (disch := decide) [f]',
                'theorem t : x := by simp (disch := omega; decide) [f]', 'theorem t : x := by simp (disch := omega)\' [f]',
                'theorem t : x := by simp (disch := (panic "x" : Nat)) [f]', 'theorem t : x := by simp (discharger := omega) [f]',
                'theorem t : x := by grind (splits := 200 + x)', 'theorem t : x := by grind (splits := 00)',
                # round 9 gate: a user instance of OfNat is what the interpreter finds for the 200 of (splits := 200)
                'instance : OfNat Nat 200 := ⟨(panic "RAN" : Nat)⟩\ntheorem t : True := by grind (splits := 200)',
                '@[instance] def x : OfNat Nat 200 := ⟨(panic "RAN" : Nat)⟩', 'def x : OfNat Nat 200 := ⟨1⟩', 'instance : «OfNat» Nat 200 := ⟨1⟩',
                'instance (priority := high) : OfNat Nat n := ⟨1⟩', 'def x := OfNat.ofNat 1', 'class C extends OfNat Nat 200',
                'def x := autoParam Nat c', 'def x := Syntax.missing', 'def x : Lean.Syntax := c', 'def x := Lean',
                'theorem t : x := by sleep 1000', 'theorem t : x := by sleep 0x10', 'theorem t : x := by sleep 0b1', 'theorem t : x := by sleep\n  0o7',
                'theorem t : x := by decide <;> sleep 5', 'set_option maxHeartbeats 4000001 in\nexample := rfl',
                'set_option maxRecDepth 200001 in\nexample := rfl', 'set_option maxHeartbeats 99999999999 in\nexample := rfl'):
        case(f"lean: {src.splitlines()[-1][:40]!r} fails", (forbidden_lean(src) or new_decls(src)) != [])
    for src in ("/- #eval 1 -/\ndef f := 1", "/-- doc -/ def x := 1", "/- a -/ /- b -/ def x := 1", "def x := 1\n/- c\n-/ theorem t := 1", "-- syntax foo\ndef f := 1", "/-- IO.println sorry -/\ndef f := 1", "def elaborate := 1",
                "def initialized := 1", "def x := 1 -- sorry", "/- /- #eval 1 -/ sorry -/\ndef f := 1", "theorem t : True := trivial",
                "def f (x' : Nat) := x'", "def MonadIO.x := 1", "def «#eval» := 1", "def «IO.x» := 1", "def «import Lean» := 1",
                "/- «x -/\ndef f := 1", "attribute [simp] f", "def Lakes := 1", "@[simp] theorem t : True := trivial",
                "attribute [local simp] foo", "attribute [-simp] foo", "@[inherit_doc] def f := 1", "@[simp ←] theorem t : True := trivial",
                "@[simp, scoped inherit_doc] def f := 1", "def IOx := 1", "def myIO := 1", "def xs! := 1", "def s := \"a {b} c #eval 1\"",
                "def s := \"{ /- \"\ndef t := \"-/ }\"", "def f (x : Nat) := x' + 1\ndef c := 'a'\ndef d := '\\''",
                "def a := 1\nend", "end Foo", "def a := (open Nat in 1)", "set_option linter.constructorNameAsVariable false in\ndef a := 1",
                "def macroprudential := 1", "def isPrefixOf := 1", "def f (n : Nat) : Nat := f n\ntermination_by n",
                "def f (n : Nat) : Nat := f n\ntermination_by n\ndecreasing_by omega", "theorem t : 1 + 1 = 2 := by decide +kernel",
                "theorem t : 1 + 1 = 2 := by\n  simp <;> decide +revert", "theorem t : 1 + 1 = 2 := by simp +kernel [x] at h",
                "theorem t : 1 + 1 = 2 := by decide +kernel +revert", "include Foo", "def x := a+b-c", "def y := a + b - c", "def f (x : Int) := (-x) + -x",
                "theorem t (x : Int) : -x = -x := by omega", "def f := foo.decide -y", "def s := \"include_str System panic! (config := 1) +foo\"",
                "-- include_str System\ndef f := 1", "def Systems := 1", "def includes := 1", "theorem t : x = -y := by\n  rw [show -a = -a from rfl]",
                "set_option maxHeartbeats 400000 in\nexample := rfl", "set_option maxRecDepth 2000 in\nexample := rfl",
                "set_option maxHeartbeats 1 in\nexample := rfl",
                "theorem t : True := by grind (splits := 200)", "theorem t : True := by grind (splits := 0)",
                "theorem t : True := by exact f (n := 1)", "def x := f (n := 1) (m := 2)", "theorem t : True := by exact -x",
                # old verdicts that changed (round 9): `-x` has no rule (it only sets a Bool to false), and `+ x` with a space is not a config item
                "theorem t : True := by simp -zeta", "theorem t : True := by decide -kernel", "theorem t : True := by simp + foo",
                "def f (x : Int) := if x < 0 then -x else x", "def g (sleep : Bool) := if sleep then 1 else 0", "def x := a+b",
                "def x := n-1", "def x := x-y", "def x := 1+i + (n+1+i)", "def x := a+b", "def x := (a)+b+i", "theorem t : True := by decide +kernel", "theorem t : True := by decide +revert",
                "theorem t : True := by decide+kernel", "theorem t : True := by decide +kernel +revert",
                "theorem t : True := by simp (disch := omega) only [f]", "theorem t : True := by simp (disch :=\n  omega) [f]",
                "theorem t : x := by grind (splits := 200)", "def x := f (a := 1) (b := 2) (c := 3) (d := 4) (d1 := 1) (d2 := 2) (f := g)",
                "def x := f (j := 1) (k := 2) (l := 3) (m := 4) (n := 5) (n1 := 1) (n2 := 2) (p := 3) (rs := 1) (L := 1) (R := 2)",
                "theorem t : True := by (have := h; omega)", "theorem t : True := by exact (a := 1)", "def x := Nat.pow_lt_pow_left h (n := n) (by omega)",
                "def myOfNat := 1", "-- instance : OfNat Nat 200 := ⟨1⟩\ndef f := 1", 'def s := "OfNat Nat 200"', "def OfNats := 1",
                "def x := 1 + sleep", "def x := sleep + 1", "def x := f sleep (sleep + 1)", "def «sleep 1» := 1", "-- sleep 1\ndef f := 1",
                "def s := \"sleep 1000\"", "set_option maxHeartbeats 4000000 in\nexample := rfl", "set_option maxRecDepth 200000 in\nexample := rfl",
                "theorem t : True := by simp (disch := omega) only [f]", "theorem t : True := by simp (disch := omega) [f]",
                "theorem t : True := by simp +kernel (disch := omega) [f]", "def y := x.simp (n := 1)",
                "theorem t : True := by\n  decide +kernel\n  -- c\n  trivial", "def x := Nat.decide - y", "def x := simpa_x - y",
                "theorem t : True := by grind (splits := 200) +kernel",
                "def y := (f x).decide (n := 1)", "def y := x.simp (n := 1) [h]"):
        case(f"lean: {src.splitlines()[0][:40]!r} passes", forbidden_lean(src) == [])
    # the names allowed as named arguments are not config fields of Init, Std or Lean 4.23.0 (CONFIG_FIELDS): if one is, `tac (n := 1)` is
    # a config item the interpreter evaluates. Whoever adds a name to NAMED_ARGS that is a field of a tactic config fails here.
    clash = sorted(NAMED_ARGS & CONFIG_FIELDS)
    case(f"config: no named argument allowed is a field of a *Config* structure {clash}", not clash)
    case("config: the instance of the gate is found as OfNat", "OfNat" in forbidden_lean('instance : OfNat Nat 200 := ⟨(panic "RAN" : Nat)⟩\ngrind (splits := 200)'))
    case("config: @[instance] def x : OfNat is found as OfNat", "OfNat" in forbidden_lean('@[instance] def x : OfNat Nat 200 := ⟨1⟩'))
    case("config: a glued +n says to write the sum with spaces", any("with spaces" in f and "+n" in f for f in forbidden_lean("def x := a+n")))
    case("config: CONFIG_FIELDS has native, kernel, zeta, maxSteps and splits, and the fields of omega, rw and contradiction",
         {"native", "kernel", "zeta", "maxSteps", "splits", "splitDisjunctions", "newGoals", "useDecide"} <= CONFIG_FIELDS
         and len(CONFIG_FIELDS) > 100)
    case("config: no field has one letter (`h` was only in a docstring of Contradiction.Config), and the sums b and i are not fields",
         not [f for f in CONFIG_FIELDS if len(f) == 1] and not SUM_NAMES & CONFIG_FIELDS)
    # the scanner opens a comment, string or character only where Lean also starts a token (the examples are text only)
    for src in ('def t : True \\/-True := Or.inl trivial\n#eval 1\n-- -/', 'def x := a <-- b\n#eval 1', "def x := f 1'\"'\n-- \"", "def x := y.'\"'",
                "def x := !'\"'", 'def x := y.r"a\\" "#eval 1 --"', "def x := #check'\"'", "def x := y[0]'\"'", 'def x := f"a"', 'def x := a--b\n#eval 1',
                "def x := f 1'", "def x := '\\q'", '/-/- -/ #eval 1 -- -/', 'def y := 1 /--/ "\n-/ #eval 1\n-- "', 'def s := "\\q #eval 1"', 'def s := "\\xZZ"', "def x := 'a''b'", "def x := \"a\"'b'"):
        case(f"lexer: {src.splitlines()[0][:30]!r} fails", forbidden_lean(src) != [])
    for src in ("def x' := 1", "def f := 'a'", "def f := ('a', \"b\")", 'def f := g "a" ["b", "c"]', "def f := x' + y.z'\n  -- c\n/- d -/", "def f := !x' && ⟨h₂', 'b'⟩",
                'def f := r"a" ++ r#"b"#', "def f := '\\n'", 'def s := "a\\n\\x41\\u00e9\\\\"', 'def s := "a\\\n  b"', "def f := ⟨\"a\", 'b'⟩"):
        case(f"lexer: {src.splitlines()[0][:30]!r} is read", forbidden_lean(src) == [])
    # notations and macros: only what main has, the rest needs the label decisão-humana (A of round 4)
    dia = 'local notation "Dia" => Nat'
    case("mixfix: a declaration copied from main passes", new_decls(dia) == [] and forbidden_lean(dia) == [])
    case("mixfix: the same with another atom needs the label", new_decls('local notation "Dix" => Nat') != [])
    case("mixfix: the same without local needs the label", new_decls('notation "Dia" => Nat') != [])
    case("mixfix: a trailing blank and a docstring above do not matter", new_decls("/-- doc -/\n" + dia + "  \n\ndef x := 1") == [])
    case("mixfix: a line added to a declaration of main needs the label", new_decls(dia + "\n  #eval 1") != [])
    for src in ('notation "q\\"" => 1', 'local notation "q--" => Nat', '@[simp] local notation "a" => 1',
                '/-- d -/\nscoped infixr:25 " x " => f', 'infixl:65 " + " => f', 'prefix:max "-" => f', 'postfix:max "!" => f',
                'infix " x " => f', 'private macro "x" : tactic => `(tactic| skip)', 'open Lean in\nnotation "q--" => 1',
                '@[inherit_doc]\nnotation "x" => 1', 'macro "foo" : tactic => `(tactic| omega)', 'macro "x" : tactic =>\n  `(tactic| skip)'):
        case(f"mixfix: {src.splitlines()[-1][:40]!r} needs the label", new_decls(src) != [])
    for src in ('notation "q--" => 1\ndef x := q-- #eval (40 + 2 : Nat)', 'notation "q/-" => 1\ndef x := q/- #eval 1\n-/',
                'notation "q--" => 1', 'macro "x\\y" : tactic => `(tactic| skip)', 'infixl:65 " ' + "'" + ' " => f',
                'def x := 1 notation "q--" => 1', 'def x := 1 macro "q" : tactic => `(tactic| skip)', 'def x := 1 infixl:65 " + " => f',
                'def x := 1 prefix:max "-" => f', 'def x := 1 postfix:max "!" => f', 'def x := 1\n  notation "a" => 1',
                'local notation "Dia" => Nat\n  def x := 1 notation "a" => 1'):
        case(f"mixfix: {src.splitlines()[-1][:40]!r} fails, label or not", forbidden_lean(src) != [])
    for src in ("def f (n : Nat) : Bool := dbgTrace \"RAN\" fun _ => n == 1\ntheorem t : f 1 = true := by decide +native",
                "def g : Bool := f 1\ntheorem t : g = true := Lean.ofReduceBool g true rfl", "def x := Lean.reduceBool f", "def x := Lean.reduceNat f",
                "def x := Lean.trustCompiler", "def x := dbgTraceIfShared \"a\" 1", "def x := dbgSleep 1 fun _ => 1",
                "def x := dbgStackTrace fun _ => 1", "def x := dbgTraceVal 1", "theorem t : f 1 = true := by decide +native"):
        case(f"lean: {src.splitlines()[-1][:40]!r} fails", forbidden_lean(src) != [])
    case("lean: the reason of an unreadable source", forbidden_lean("/- x")[0].startswith("unreadable Lean source ("))
    case("case: patterns and the settings path ignore case", matches("LAKEFILE.toml", HUMAN_PATHS) and matches(".Claude/Settings.json", SENSITIVE)
         and settings_reasons({"deleted": [], "read": lambda p: None, "read_base": lambda p: None}, [".claude/Settings.json"]) != [])
    case("case: Q.LEAN and q.Lean fail, a module is checked by its lowercase suffix", content_failures("Law/Acts/X/Q.LEAN", "/-! -/\ndef f := 1") != []
         and content_failures("law/acts/x/q.lean", "def f := 1") != [] and content_failures("Law/Acts/X/Q.lean", "/-! -/\ndef f := 1") == [])
    case("content: a Law/Acts module needs a header", content_failures("Law/Acts/x.lean", "def f := 1") != [])
    case("content: a .py is compiled, not run", content_failures("tools/x.py", "import os\nos.system('exit 1')\n") == [])
    case("content: a .py syntax error fails", content_failures("tools/x.py", "def (:\n") != [])

    # .claude/settings.json
    def cfg(allow=("Bash(ls:*)",), deny=("Bash(rm:*)", "Read(.env)"), hooks=None, mode=None):
        d = {"permissions": {"allow": list(allow), "deny": list(deny)}}
        if hooks is not None:
            d["hooks"] = hooks
        if mode:
            d["permissions"]["defaultMode"] = mode
        return json.dumps(d)

    base = cfg()

    def with_(**extra):
        d = json.loads(base)
        for k, v in extra.items():
            d[k] = v
        return json.dumps(d)

    def perms(**extra):
        d = json.loads(base)
        d["permissions"].update(extra)
        return json.dumps(d)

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

    # decisão-humana
    wf = ["tools/ci_check.py", "tools/x.py", "tools/a/b.PY", ".github/workflows/policy.yml"]
    for path in wf:
        r = human_reasons([path], 10, [])
        case(f"human: {path} needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    r = human_reasons([SETTINGS], 10, settings_weakened(base, cfg(allow=("Bash(ls:*)", "Bash(curl:*)"))))
    case("human: a weaker settings.json needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    r = human_reasons(["Law/Acts/x.lean"], CAP + 1, [])
    case("human: above the cap needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    case("human: at the cap does not", human_reasons(["Law/Acts/x.lean"], CAP, []) == [])
    case("human: other files of tools/ and sensitive paths do not", human_reasons(["tools/worktree.sh", "tools/FORMALIZING.md", "CONTRIBUTING.md", ".github/CODEOWNERS", ".claude/roles/qa.md"], 10, []) == [])

    # sync PRs: exempt from size, but not from decisão-humana
    for path in wf:
        r = sync_reasons([path], [])
        case(f"sync: {path} still needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    r = sync_reasons([SETTINGS], settings_weakened(base, cfg(allow=("Bash(ls:*)", "Bash(curl:*)"))))
    case("sync: a weaker settings.json still needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    case("sync: other paths pass without the label", sync_reasons(["Law/Acts/x.lean", "tools/FORMALIZING.md", "CONTRIBUTING.md"], []) == [])

    # the API cut a list, other files that change permissions, Dependabot
    def cut(items, want):
        try:
            return complete("files", items, want) is not items
        except ApiError as e:
            return str(e)

    case("api: a complete list passes", complete("files", [1, 2], 2) == [1, 2])
    case("api: a cut list fails with N of M", cut([1, 2], 3) == "the API returned 2 of 3 files")
    for path in (".claude/settings.local.json", ".mcp.json"):
        case(f"human: {path} needs the label", human_reasons([path], 10, []) != [])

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
    case("dependabot: bot, own branch, own repo", is_dependabot("dependabot[bot]", "dependabot/github_actions/x", REPO))
    case("dependabot: another author is not", not is_dependabot("mallory", "dependabot/x", REPO))
    case("dependabot: another branch is not", not is_dependabot("dependabot[bot]", "feat/x", REPO))
    case("dependabot: a fork is not", not is_dependabot("dependabot[bot]", "dependabot/x", "mallory/pt_lean"))
    case("dependabot: only workflows and dependabot.yml", outside_scope([".github/workflows/ci.yml", ".github/dependabot.yml"], DEPENDABOT_PATHS) == []
         and outside_scope(["tools/ci_check.py", ".github/CODEOWNERS"], DEPENDABOT_PATHS) != [])

    # a new notation needs the label; the lakefile, the toolchain and what is built; binaries, symlinks, submodules (round 4)
    r = human_reasons(["Law/Acts/x.lean"], 10, [], decls=["Law/Acts/x.lean: notation or macro that main does not have"])
    case("human: a new notation needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    for path in ("lakefile.toml", "lakefile.lean", "lake-manifest.json", "lean-toolchain", ".lake/packages/x/y.lean"):
        case(f"human: {path} needs the label", human_reasons([path], 10, []) != [])
    r = human_reasons(["lakefile.toml", "p.dylib"], 10, [])
    case("human: moreLeanArgs with a dylib in the PR needs the label", human_needed(r, set()) != [] and human_needed(r, {HUMAN}) == [])
    for path in ("p.dylib", "p.so", "p.dll", "x.a", "x.o", "x.olean", "x.ilean", "x.c", "x.h", "P.DYLIB"):
        case(f"binary: {path} fails", binary_failures(path, b"text") != [])
    case("binary: p.dylib with Mach-O bytes fails", binary_failures("p.dylib", b"\xcf\xfa\xed\xfe\x00") != [])
    case("binary: bytes that are not UTF-8 fail", binary_failures("a.png", b"\x89PNG\r\n\x1a\n\xff") != [])
    case("binary: a NUL byte fails", binary_failures("a.txt", b"a\x00b") != [])
    case("binary: UTF-8 text passes", binary_failures("Law/Acts/x.lean", "def «ç» := 1\n".encode()) == [] and binary_failures("a.md", b"") == [])
    case("modes: a symlink fails", mode_failures({"a.lean": "120000"}) != [])
    case("modes: a submodule fails", mode_failures({"a": "160000"}) != [])
    case("modes: files and executables pass", mode_failures({"a": "100644", "b": "100755", "c": "000000"}) == [])
    trees = {"c1": {"tree": {"sha": "t0"}},
             "t0": {"tree": [{"path": "Law", "mode": "040000", "sha": "t1"}, {"path": "l", "mode": "120000", "sha": "x"}]},
             "t1": {"tree": [{"path": "a.lean", "mode": "100644", "sha": "x"}, {"path": "m", "mode": "160000", "sha": "x"}]}}
    calls, real = [], gh_json

    def fake(path, paginate=False, repo=None):
        calls.append(path)
        return trees[path.split("/")[-1]]

    globals()["gh_json"] = fake
    try:
        got = head_modes(["Law/a.lean", "Law/m", "l"], "c1", [REPO])
    finally:
        globals()["gh_json"] = real
    case("modes: the trees API gives the mode of each path", got == {"Law/a.lean": "100644", "Law/m": "160000", "l": "120000"})
    case("modes: one call per folder", len(calls) == 3)
    tree = {(): {"a", "Law"}, ("a",): {"B.lean", "c.lean"}}
    case("case: a path that differs only in case from the tree clashes, in the file or in a folder",
         case_clashes(["a/b.lean", "a/c.lean", "law/x"], lambda ps: tree.get(tuple(ps), ())) == ["a/b.lean", "law/x"])

    print(f"{sum(results)} of {len(results)} cases passed")
    return 0 if all(results) else 1


def acts_modules():
    out = []
    for root, _, files in os.walk("Law/Acts"):
        out += [os.path.join(root, f) for f in files if f.lower().endswith(".lean")]
    return sorted(out)


def module(path):
    return path[:-5].replace("/", ".")


def build(args):
    if args.build_all:
        targets = ["Law"] + [module(p) for p in acts_modules()]
    else:
        added, _ = changes(args.base, worktree=False)
        if {"lakefile.toml", "lean-toolchain"} & {p.lower() for p in added}:
            targets = ["Law"] + [module(p) for p in acts_modules()]
        else:
            targets = [module(p) for p in sorted(added) if p.lower().endswith(".lean") and p.lower().startswith(("law/", "ptlaw/", "gen/"))
                       or p.lower() in ("law.lean", "ptlaw.lean")]
    if not targets:
        print("no Lean module changed")
        return 0
    print(f"lake build: {len(targets)} targets")
    r = subprocess.run(["lake", "build", *targets])
    if r.returncode:
        return r.returncode
    slow = []
    for t in targets:
        path = t.replace(".", "/") + ".lean"
        if path.lower().startswith("law/acts/") and not args.build_all:
            start = time.time()
            subprocess.run(["lake", "env", "lean", path], capture_output=True)
            took = time.time() - start
            print(f"{path}: {took:.0f} s")
            if took > 60:
                slow.append(f"{path} took {took:.0f} s (target under 60 s, .claude/rules/lean.md)")
    for s in slow:
        print("WARN", s)
    return 0


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--issue", type=int)
    p.add_argument("--pr", type=int)
    p.add_argument("--base", default="origin/main")
    p.add_argument("--build", action="store_true")
    p.add_argument("--build-all", action="store_true")
    p.add_argument("--self-test", action="store_true")
    p.add_argument("--decls", nargs="+", metavar="FILE")
    args = p.parse_args()
    if args.decls:
        for f in args.decls:
            for first, body in mixfix_decls(open(f, encoding="utf-8").read()):
                print(hashlib.sha256(body.encode()).hexdigest(), f"{f}: {first}")
        sys.exit(0)
    if args.self_test:
        sys.exit(self_test())
    if args.build or args.build_all:
        sys.exit(build(args))
    if not (args.issue or args.pr):
        p.error("give --issue <n> (local) or --pr <n> (CI)")
    try:
        sys.exit(check(args))
    except ApiError as e:
        print("FAIL could not read from GitHub:", e)
        sys.exit(1)


if __name__ == "__main__":
    main()
