# Formalizing a batch of articles

Repo root: `/Users/luistb/repos/pt_lean`. Lean 4 core only (no Mathlib). Statute text: only the official DRE data in
`data/dre.sqlite3` (read-only). Never use another source for the law, and never fill in a number from memory.

Commands (from the repo root):

    python3 tools/batches.py show <id>      # full text of every article in your batch, module path, namespace
    python3 tools/show_article.py "<act>" <ctx>:<art>     # any other article you need to read
    lake env lean <module path>             # compile only your file
    python3 tools/batches.py check <id>     # compile + every article accounted for; must print OK

Write ONLY your module file and your triage file. Other agents work in this checkout at the same time: do not touch
other files, do not run `lake build`, do not run git commands that change anything, and stop only processes you started.

## For every article, one of two outcomes

**Formalize** when the article states a rule that can be computed or decided: an amount, rate, formula, table,
deadline, penalty or coima frame, majority, age, threshold, eligibility condition, ordering or exception.
- Encode the whole operative rule (conditions, exceptions, which party, what starts the period, what happens on
  failure), not just the number. `def prazo := 30` on its own is not a formalization.
- Facts the statute leaves to judgment ("motivo atendível", "adequado") become named `Bool`/`Prop` inputs, never
  silently dropped or decided. Values outside the text (IAS, UC, RMMG) are parameters.
- Put the citation in the docstring of each definition, exactly in this form, on one line where possible:
  `/-- Source: DL 102/2008 [anexo4] art. 9 n.º 27 e) (vigor 2024-01-01). <one line saying what it encodes> -/`
  `vigor` is the date shown by `show`. The checker counts an article only through such a line. Cite an article only on
  a definition that really encodes it.
- Reuse `Law.Common` (`Cents`, `Rate` in milli-percent, `Date`) and existing modules; import rather than redefine.
  Do not import other files under `Law/Acts/`.

**Triage** when there is nothing to compute. One JSON line per article in the triage file:
`{"act": "...", "ctx": "...", "label": "...", "code": "...", "why": "<specific reason, one sentence>"}` with code:
- `open-textured`: the number is incidental and the rule turns wholly on judgment
- `organisational`: competence, composition, internal procedure with no decidable condition
- `reference-only`: only points to another provision or act
- `superseded`: an old reprint or spent/expired rule (say which text replaced it, or when it expired)
- `data-gap`: the decisive table or formula is missing from the DB text ("ver documento original", image)
Triage is not a way to save effort: a deadline with a trigger, or a coima with bounds, is a rule.

## Theorems

Prove properties that tell a reader something: bounds, monotonicity, cliffs, gaps or overlaps between cases, conflicts
with another article, unreachable branches, two readings that differ (with the exact cases). Aim for the few that
matter; an article with a plain rule needs only a correct definition. Do not pad with restatements
(`x = 30 := rfl`), and do not phrase a definitional fact as a discovery. Quantify over all inputs where possible;
`decide` on finite tables is fine. Forbidden: `sorry`, `admit`, `axiom`, `native_decide`, `unsafe`, `maxHeartbeats 0`.
Keep each file compiling in under about a minute.

## Findings

A finding is an inconsistency, loophole or error in the law itself. For each: quote the words, give the theorem that
shows it, and say what reading it depends on. Before claiming one, check the article's other paragraphs and the
articles it cites for a rule that resolves it, and check that it is not an artefact of the DB text. Most batches have
none or one. Reporting none is a good result; a false finding is worse than a missed one.

## Module header

`/-! ... -/` listing: articles formalized, modelling choices and readings, findings (theorem names), what is left out.
Definitions and docstrings in English, statute quotes in Portuguese, names descriptive.
