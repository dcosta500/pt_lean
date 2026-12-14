# Article-by-article formalization: state, findings and problems

As of 2026-12-13. Statute snapshot 2026-12-09, official DRE text only. This covers `Law/`; the earlier linter results
are in [`REPORT.md`](REPORT.md).

## State

Measured by `tools/coverage.py` after the fix described below, over the 45 060 in-force articles with formal content in
the consolidated diplomas.

| | Articles | Share |
|---|---:|---:|
| Formalized in Lean | 10 657 | 23.7 % |
| Reviewed, nothing to compute | 523 | 1.2 % |
| Only amend another act | 1 736 | 3.9 % |
| Superseded copies | 5 434 | 12.1 % |
| **Open** | **26 710** | **59.3 %** |

396 acts have no open article and 231 have at least one formalized article. 1 719 batches remain to be worked.

The count says that a `Source:` line cites the article. It does not say that the article is encoded completely or
correctly.

### Build

The full build of `Law` and all 498 article modules succeeds (598 jobs), with no `sorry`, `admit`, `axiom`,
`native_decide` or `unsafe` anywhere in `Law/`.

Before this wave it did not: five modules failed: Lei 23/2006 P001, Lei 2/2020 P001, Lei 64-B/2011 P003, Lei 82-B/2014 P002
and Regulamento 1128/2024 P002, mostly on proofs, and one still contained a `sorry`. The proofs were repaired without
changing any definition. **Two theorems were false and were deleted:**

- `art114n2_lo_le_hi_iff` (Lei 64-B/2011): the stated condition used a factor of 1000 where the definitions give 100.
- `art51_prorroga_sem_encurtar` (Lei 82-B/2014): false for an invalid date such as month 13, because `Date` allows it.

Lei 82-B/2014 P002 formalizes 3 of its 20 articles; P009 now covers another 15.

## Findings in the law

| Status | Claims |
|---|---:|
| Confirmed by an independent review agent | 20 (19 distinct) |
| Reviewed, depends on how the text is read | 129 |
| Reviewed, rejected | 8 |
| **Not reviewed** | **303** |

- The confirmed ones, with links to the articles, are in [`ISSUES.md`](../ISSUES.md).
- Every claim, including the unreviewed ones, is in [`FINDINGS_ACTS.md`](FINDINGS_ACTS.md).
- The reviewer's reasoning for each reviewed claim is in [`acts_reviews.jsonl`](acts_reviews.jsonl).

No lawyer has checked any of them. A Lean theorem shows that the problem follows from the rule **as transcribed**, not
that the transcription is right.

The review covered 75 batches. It confirmed 20 of 157 claims, rejected 8, and made 232 corrections to the Lean.
That is about three corrections per batch, so expect transcription errors in the batches that have not been reviewed.

## Problems found

### Source data (DRE)

- **Tables and formulas missing from the text.** 640 in-force articles in 221 diplomas say "ver documento original"
  where a table or formula should be. The affected rules take those values as parameters or are triaged as `data-gap`.
- **Garbled or truncated text**, reported by agents: CPP art. 398-N holds part of 398-P; DL 63/1985 art. 70 n.º 3,
  Lei 23/2007 art. 93 n.º 2, RAR 22/1985 art. 118 and DL 79/2011 art. 14 n.º 4 are garbled; a provision is missing
  from Lei 39/2009 art. 5 n.º 2 and the number of a directive from Lei 2/2014 art. 95 n.º 3.
- **Repeals not flagged.** EBF arts. 67, 68, 72 and 73 are shown as in force although budget laws repealed them.

These reports come from agents and were not each checked against the DRE site.

### Planner and coverage (fixed today)

- **Three texts under one annex.** The annex of Lei 15/2001 holds the RGIT (in force) and 2001 reprints of the CPPT and
  LGT, with repeating article numbers. A citation of one article was credited to all three. The same happens in other
  annexes (833 repeated keys in the corpus). An earlier attempt to separate them by section heading had no effect,
  because the three share the same headings.
  - Fix: `tools/coverage.py` now splits an annex where numbering restarts, and an ambiguous citation or triage line
    counts for one article only: the one its batch was planned for, otherwise the live text.
  - Effect: formalized went from 9 873 to 9 836. The hand-written triage of DL 198/2001 still covers every copy.
- **Re-planning dropped finished work.** `tools/batches.py plan` now keeps the ids and article lists of batches that
  already have a module or a triage file.
- **Act names the checker could not read** (fixed after the 40-batch wave). Citations of 445 acts, holding 3 915 articles with
  formal content, could never be matched: regional acts (`DLR 29/2011/A`), regulamentos, avisos and others.
  - Fix: `tools/coverage.py` matches the `/A` and `/M` suffix, and other unusual names literally. No earlier citation was
    lost, and 195 more articles count as formalized.
  - Effect on the wave: finished work in three acts had been queued again, so 8 of the 40 batches (146 articles) repeat
    committed modules: DLR 28/2011/A P006 repeats P001, DLR 29/2011/A P026–P030 repeat P001–P005, and Regulamento 1128/2024
    P011–P012 repeat P001–P002. Both versions are kept for now; comparing them is a cheap check of the transcription.
- **Still approximate.** The split is a heuristic on article numbers, and `batches.py check` still matches by label
  within a batch.

### Process

- **Shared temporary folder.** Agents running in parallel used the same file names and overwrote each other's statute
  dumps. Several noticed and re-ran. An agent that did not notice could have encoded the wrong batch, and only a review
  would catch it. Future runs should name files by batch id.
- **Batch plan changed during the run.** An agent re-ran the planner, so some agents found their batch id missing or
  different. At least one batch (`Lei_82_B_2014_002`) was skipped for this reason and left half-written.
- **Checks were per module.** `batches.py check` compiled one file at a time and many modules are not imported by
  `Law.lean`, so a later edit could break a file unnoticed. Build them all (command below).
- **Interrupted runs** left drafts on disk that did not compile. Later agents repaired many of them.
- **Cost.** A full pass is large: the remaining batches are likely to take well over 100 million tokens, even without
  review.

## Not done

- `Law.lean` does not import `Law/Acts/*`.
- Only 75 batches have been reviewed.

To build everything:

```bash
lake build Law $(find Law/Acts -name '*.lean' | sed 's/\.lean$//; s#/#.#g')
```
