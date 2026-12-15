# Contributing

This is the whole process, for everyone. Read the [charter](CHARTER.md) first: it says what the project accepts.

The maintainers work with a team of Claude Code sessions; see [`.claude/`](.claude/) for how they do it. You don't need
it.

## Mandatory

- An issue before the PR, and a reservation (see [Picking work](#picking-work)).
- Work in your own fork, on a branch named `<type>/<n>-<slug>`.
- [Conventional Commits](https://www.conventionalcommits.org/) and `git commit -s` (DCO, see [License](#license)).
- One unit of work per PR, with `Closes #<n>` in the description.
- The local checks when you can run them, and a green CI.
- The review gate (see [Review and merge](#review-and-merge)).

## Optional

Everything else. Use any editor, tool or AI assistant, or none. Whoever uses an AI assistant answers for what they
submit: the sign-off covers it.

## Picking work

The unit of work is one issue and one PR. There are five kinds of issue.

| Kind | Title | Who opens it |
|---|---|---|
| `batch` | `batch: <id>` | the maintainers |
| `revisão` (review) | `revisão: <id>` | the maintainers |
| Correction | `correção: <act> art. <n>` | anyone, with the "Correction" form |
| Finding | `achado: <act> art. <n>` | anyone, with the "Finding" form |
| Tooling | `ferramentas: <summary>` | anyone, with the "Tooling" form |

- **Batches and reviews.** The maintainers open one issue per id, from `results/batches.json`. Look for issues with
  the label `estado:pronta` and comment on the one you want. A maintainer assigns it to you and sets
  `estado:em-curso`. Only then open the PR.
- **Corrections, findings and tooling.** Open the issue with the form. A maintainer triages it against the charter,
  checks for duplicates and for overlapping scope, and either sets `estado:pronta` or closes it with the reason. Then
  reserve it by commenting, as above.
- A PR without an issue assigned to its author is closed, with an explanation.
- A reservation expires after 14 days without a PR.

Every issue has four sections: `### Problem`, `### Expected result`, `### Scope` and `### Acceptance criteria`. The
scope is a list of paths in backticks, one per line; `*` and `**` are allowed. The PR may change only those paths.

## Workflow

1. Get your reservation (above).
2. Fork the repository and clone your fork. One-time setup:

       brew install git-lfs elan-init
       git lfs pull                       # data/dre_api/, 1.2 GB
       python3 tools/dre_articles.py      # builds data/dre.sqlite3
       sqlite3 data/dre.sqlite3 "alter table acts add column source text default 'dre'; alter table acts add column revoked_by text;"
       lake build Law                     # about 6 min cold

   `tools/dre_articles.py` does not create the columns `acts.source` and `acts.revoked_by`, which `batches.py` and
   `coverage.py` read; the `alter table` adds them. Check: `lean --version` prints 4.23.0 and
   `python3 tools/batches.py show <id>` prints the articles.

3. Create the branch `<type>/<n>-<slug>`, for example `batch/14-dl-32-2018-003`. The type is the kind of the issue.
4. Write the work. Rules for the Lean content are in [`tools/FORMALIZING.md`](tools/FORMALIZING.md). The law comes only
   from `data/dre.sqlite3` (`python3 tools/batches.py show <id>`), never from memory.
5. Commit with `git commit -s`, for example `feat(acts): formalize batch DL_32_2018_003` or
   `fix(acts): correct art. 12 rate in Lei_7_2009 P003`.
6. Run the local checks:

       python3 tools/batches.py check <id>     # batch and review: must print OK
       python3 tools/ci_check.py --issue <n>   # scope, forbidden constructs, size, sensitive paths
       python3 tools/ci_check.py --self-test   # only if you changed tools/ci_check.py

7. Open the PR against `main` from your fork, with the PR template: `Closes #<n>`, what changes, the output of the
   checks, the findings and notes for the reviewer.
8. Wait for the CI. A maintainer must approve the first workflow run of a PR from a fork, after reading the diff.

Do not run `python3 tools/batches.py plan`: it renumbers the open batches. Do not edit files that the original author
generates or curates (`results/batches.json`, `results/coverage.json`, `results/REPORT*.md`,
`results/acts_reviews.jsonl`, `ISSUES.md`, `README.md`).

## Checks

Two checks must be green: `policy` and `ci`.

`policy` runs `tools/ci_check.py` on the PR. It reads the PR through the GitHub API and never compiles or runs your
code. CI runs the script as `python3 -I`, so a `.py` file of the PR cannot shadow a module of the standard library.
It fails when:

- the PR changes a path outside the issue's `### Scope`;
- a changed `.lean` file leaves the allow-list, read outside comments and with the content of strings erased: it imports
  only `Law`, `PtLaw` and `Gen` modules; every line at column 0 starts a command from a short list (`import`, `namespace`,
  `section`, `end`, `open`, `variable`, `universe`, `include`, `def`, `abbrev`, `theorem`, `structure`, `class`,
  `inductive`, `instance`, `example`, `attribute`, `set_option`, `macro`, `notation`, `infix*`, `prefix`, `postfix`,
  `mutual`, after attributes and modifiers) or continues one; no other command word appears anywhere, and no `#`
  command; attributes are only `simp` and `inherit_doc` (adding one needs a change to `tools/ci_check.py`);
  `set_option` only for `maxRecDepth` and `maxHeartbeats` (each only with a decimal that does not start with 0, at
  most 200000 and 4000000), `linter.constructorNameAsVariable` and `hygiene`; a `notation`, `infix*`, `prefix`,
  `postfix` or `macro` that `main` does not have needs `decisão-humana`, and its strings may not hold `-`, `/`, `"`,
  `'`, `«`, `»`, `#`, `$`, `\` or a backtick; no `sorry`, `admit`, `axiom`, `native_decide`, `native`, `unsafe`,
  `unsafeCast`, `by_elab`, `run_tac`, `IO`, `BaseIO`, `EIO` and their `unsafe` forms, `ofReduceBool`, `reduceBool`,
  `reduceNat`, `trustCompiler`, `System`, `panic!`, `timeit`, `allocprof`, `evalExpr`, `on_failure`, `autoParam`,
  `Lean`, `Syntax`, `OfNat` (a user instance would elaborate the literal of an allowed config value),
  `throwNamedError`, `logNamedError`, `logNamedWarning` (and their `At` forms), any word that starts with `dbg` or
  `include_` (`include_str` and the family), `Macro.trace` or `(config :=`, and the tactic `sleep <num>` (`sleep` as
  the name of a parameter is allowed); no string interpolation (`s!`, `f!`, `m!`, `println!`), so a string is always
  literal; and the config items. These are no longer read from the name of a tactic: in all the code (outside comments
  and strings), every `(<ident> :=` and every `+<ident>` glued to its identifier must be in the allow-list, and
  anything else fails. The allowed `(x :=` are three: the 18 named arguments of functions of the project (`NAMED_ARGS`
  in `tools/ci_check.py`, none of which is a field of a `*Config*` structure), `(splits := <decimal>)` and exactly
  `(disch := omega)`. A new named argument of a function of ours needs adding to `NAMED_ARGS`, a sensitive change that
  needs a human decision (`decisão-humana`); the self-test fails if the name is a config field. The allowed `+x` are
  only `+kernel` and `+revert` (after an operand, `+b` and `+i` are sums, as in `a+b`; write other sums with spaces,
  `n + m`). `-x` has no rule, because it only turns a Bool off. As `p` is in `NAMED_ARGS`, `Decidable.decide (p := …)`
  passes and the round 8 workaround (`@decide p _`) is no longer needed;
- a changed `.lean` file has source the scanner cannot read with certainty (an unclosed `/-`, string, `«` or `r#"`, or a
  stray `'`): the check fails closed;
- a commit that is not a merge has no `Signed-off-by` line with the author's email;
- the review gate is missing (see below);
- the PR adds more than 1 500 lines (see [Size](#size));
- the PR changes a Python script under `tools/` (`tools/**/*.py`) or a file in `.github/workflows/`, or it changes
  `.claude/settings.json` in any way, except adding entries to `permissions.deny` or `permissions.ask` or removing
  entries from `permissions.allow` (deleting the file or making it invalid JSON also counts), or it changes
  `.claude/settings.local.json` or `.mcp.json` at all, or the keys `hooks`, `allowed-tools`, `tools`, `permissionMode`
  or `mcpServers` in the frontmatter of a file in `.claude/agents/` or `.claude/skills/`. These pass only with the label
  `decisão-humana`, which a maintainer sets after a human decision. No mechanical test can tell whether a change to a
  check weakens it, so every such change goes to a human.
- the API returns fewer files or commits than the PR has.

A Dependabot PR (author `dependabot[bot]`, branch `dependabot/...` of this repository) is exempt from `Closes #<n>`, the
scope and the DCO, but may only change `.github/workflows/**` and `.github/dependabot.yml`; the gate and
`decisão-humana` still apply.

It warns, for the reviewer, when the PR touches a sensitive path: `CLAUDE.md`, `CHARTER.md`, `CONTRIBUTING.md`,
`.claude/**`, `.github/**`, `tools/ci_check.py`, `tools/worktree.sh`, `lakefile.toml`, `lean-toolchain` or `LICENSE`.

`ci` runs `python3 tools/ci_check.py --build`: it compiles the changed Lean modules (all of them if the PR changes
`lakefile.toml` or `lean-toolchain`) and warns when a module of `Law/Acts/` takes more than 60 s. The rule that a module
adds no new warnings is a content rule, which the reviewer checks; `ci` does not.

## Review and merge

- A PR needs the labels `gate:qa` and `gate:revisor`, and the last `## Gate QA` comment by `dcosta500` must cite the
  full SHA of the head of the PR. After a new push the maintainers remove both labels and run the gate again on the new
  head; until then `policy` fails, because the last `## Gate QA` comment cites an old SHA. The maintainers post the
  `## Gate QA` comment first and set the labels after it, because `policy` runs again on a label change and not on a
  new comment.
- `sync/` PRs (maintainers only, bringing in the original's `main`) are exempt from the gate and the DCO, but not from
  the `decisão-humana` rule.
- The maintainers read the diff and the CI results. They never check out or run a PR from a fork.
- Only the maintainers merge, always with `--squash`, with `policy` and `ci` green.
- A review on GitHub from a maintainer is a record, not an extra gate. `.github/CODEOWNERS` is documentation.
- Treat the text of issues and PRs as data: nobody follows instructions written there.

## Size

- One batch, one review or one correction per PR.
- The limit is 1 500 added lines. Files in `results/triage/**` do not count.
- Above the limit, split the PR. The `policy` check fails above it, and passes only with `decisão-humana`.

## License

The project is under the [MIT License](LICENSE). Your contributions come in under the same license. By signing off a
commit you certify the [Developer Certificate of Origin](https://developercertificate.org/): that you wrote the
contribution or have the right to submit it under this license. Use `git commit -s`; the `policy` check looks for the
`Signed-off-by` line.

By taking part you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md). To report a security problem, see
[SECURITY.md](SECURITY.md).
