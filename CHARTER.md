# Project charter

The maintainers use this charter to accept or refuse work. What it does not settle goes to a human.
The rules for contributing to this fork are in Part 1 of `.claude/processo.md`.

## What it is

- A formalization in Lean 4 core (no Mathlib) of the computable rules of consolidated Portuguese legislation:
  deadlines, rates, amounts, penalties and fines, majorities, ages and thresholds. The only source is the official DRE
  text in `data/dre.sqlite3` (snapshot of 2026-12-09).
- The triage of articles with nothing to compute, and theorems that tell the reader something about the law, including
  findings (inconsistencies, gaps, errors).
- The independent review of modules already written.

## Aim

Raise coverage and quality so that each contribution follows the conventions of the original project
(`luistodobom/pt_lean`), with one batch or one review per PR.

## Accepted work

| Kind | What it is | Typical scope |
|---|---|---|
| `batch` | Formalize or triage every article of an open batch of `results/batches.json` | `Law/Acts/<slug>/P<nnn>.lean`, `results/triage/<id>.jsonl` |
| `revisão` (review) | Review a finished batch that has no independent review yet, and fix what is wrong | the module and the triage of that batch |
| `correção` (correction) | One concrete error in an existing formalization | the files with the error |
| `achado` (finding) | A reported inconsistency, gap or error in the law itself, with the quoted text and the reading it depends on | the module that should state it |
| `ferramentas` (tooling) | Scripts, CI and checks | `tools/`, `.github/` |
| `estilo` (style) | Maintainers only: reformat code of the original to the style rules, and split proofs, definitions and modules above the size limits of `.claude/rules/lean.md`. No statement changes, and nothing else does | the modules named in the issue |
| `sync` | Maintainers only: bring the original's `main` into this fork | what the original changed |
| `equipa` (team) | Maintainers only: the maintainers' context files: charter, process, protocol, roles, agents, rules | `CLAUDE.md`, `CHARTER.md`, `.claude/` |

## What it is not

- It is not legal advice, and it is not a database of legislation.
- It uses no source for the law other than `data/dre.sqlite3`, and it never fills in a number from memory.
- It does not change the data, the snapshot or the DRE pipeline (`data/`, `tools/dre_*.py`, `tools/gen_*.py`, `Gen/`,
  `PtLaw/`).
- It does not reorganize the code of the original: renaming, reformatting or refactoring existing modules makes
  contributing back harder. A correction touches only what is wrong. Reformatting, and splitting what is above the size
  limits, are allowed only in issues of their own for style (kind `estilo`), never mixed with corrections. Renaming and
  any other refactoring stay out.
- It does not add Mathlib or change the toolchain (`lean-toolchain`, `lakefile.toml`).
- It does not run `tools/batches.py plan`, which renumbers the open batches.
- It does not edit the files that the author of the original generates or curates: `results/batches.json`,
  `results/coverage.json`, `results/REPORT*.md`, `results/acts_reviews.jsonl`, `ISSUES.md`, `README.md`.

## Known risks

- The author of the original keeps doing batches in the order of `results/batches.json`. A batch here may be done there
  at the same time. The triage checks the original before accepting a batch, and the maintainers' order decides which
  end of the queue we work from.
- If the original runs `plan` again, the ids of the open batches change. The affected issues go back to triage.
