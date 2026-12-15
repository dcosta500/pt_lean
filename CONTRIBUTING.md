# Contributing: the eight work blocks

About 60 % of the in-force articles with formal content are still open: **26 710 articles in 1 719 batches** (as of
2026-12-13). That work is split into **eight blocks**, one per subject, so that eight people or teams can work in parallel
without touching the same files and without needing anyone else's results.

| Block | Subject | Batches | Articles | Acts |
|---:|---|---:|---:|---:|
| [1](#block-1--budget-tax-and-public-finance) | Budget, tax and public finance | 190 | 3 291 | 412 |
| [2](#block-2--labour-public-employment-pensions-and-professional-orders) | Labour, public employment, pensions and professional orders | 195 | 3 336 | 413 |
| [3](#block-3--justice-security-defence-elections-and-state-institutions) | Justice, security, defence, elections and State institutions | 217 | 3 378 | 299 |
| [4](#block-4--economy-and-finance) | Economy and finance: markets, banking, insurance, companies, EU and State funding | 223 | 3 374 | 483 |
| [5](#block-5--energy-environment-water-sea-agriculture-and-fisheries) | Energy, environment, water, sea, agriculture and fisheries | 260 | 3 380 | 229 |
| [6](#block-6--territory-construction-technical-safety-transport-and-communications) | Territory, construction, technical safety, transport and communications | 214 | 3 317 | 434 |
| [7](#block-7--health-education-science-culture-and-social-protection) | Health, education, science, culture and social protection | 223 | 3 400 | 583 |
| [8](#block-8--autonomous-regions-of-the-azores-and-madeira) | Autonomous Regions of the Azores and Madeira | 197 | 3 234 | 498 |

The full assignment, batch by batch, is in [`results/blocks.json`](results/blocks.json). `tools/blocks.py` reads it:

    python3 tools/blocks.py status        # progress of every block
    python3 tools/blocks.py list 3        # every batch of block 3: open or started, and its acts
    python3 tools/blocks.py next 3        # the next batch of block 3 that nobody has started

## Why the blocks are independent

- **Every batch is in exactly one block.** A batch writes exactly two files, both named after its id:
  `Law/Acts/<slug>/P<nnn>.lean` and `results/triage/<batch id>.jsonl`. Two blocks therefore never write the same file.
- **Every act is in one block only.** The exception is 155 small acts (fewer than 8 open articles each) that the plan had
  already split across two adjacent `Varios_*` batches. Each batch still covers only its own articles, so no coordination
  is needed.
- **No module imports another `Law/Acts/` module.** You may import the shared subject modules (`Law.Common`,
  `Law/IRS/…`, `Law/Trabalho/…` etc.), which nobody changes during this round. When you need something from an act in
  another block, define it locally in your own module, with its own `Source:` line.
- **Everyone uses the same snapshot of the law** (DRE, 2026-12-09), which is tracked in git.

## One-time setup

1. Install [elan](https://github.com/leanprover/elan) (the toolchain in `lean-toolchain`, Lean 4.23.0, is fetched
   automatically), Python ≥ 3.10 and [Git LFS](https://git-lfs.com).
2. Clone with LFS (the DRE snapshot under `data/dre_api/` is about 1.1 GB):

       git lfs install
       git clone <repo url> pt_lean && cd pt_lean

3. Build the statute database from the tracked snapshot (a few minutes, about 370 MB). `data/dre.sqlite3` is not in git:

       python3 tools/dre_articles.py

4. Build the shared library once, so that your modules can import it:

       lake build Law

5. Check that your setup matches the maintainer's: `python3 tools/coverage.py` must report **26 710 open** articles at
   commit `ad37a0d`.

**Do not** run `tools/dre_api.py` (it downloads a newer snapshot and changes article numbering and dates),
`tools/batches.py plan` (it renumbers every open batch and breaks the block assignment) or `tools/blocks.py assign`.

## Workflow

1. **Claim.** Each block has one GitHub issue, "Block N: <subject>". The block's lead is assigned to it. If several people
   share a block, each claims batches by commenting with their batch ids before starting. Take batches in the order
   `tools/blocks.py list N` shows them: acts that more of the corpus cites come first.
   Batch numbers often do not start at 001 (`Lei_14_1979_025` is the first batch of that act). The numbers continue from
   earlier plans. Use exactly the module path `tools/batches.py show` gives.
2. **Branch.** One branch per pull request, named `block<N>/<first batch id>`, e.g. `block3/Lei_14_1979_025`.
3. **Formalize each batch** by following [`tools/FORMALIZING.md`](tools/FORMALIZING.md). It is the specification for
   what counts as a formalization, how to cite, when to triage, what theorems are worth proving and how to report a
   finding:

       python3 tools/batches.py show <batch id>     # statute text of every article, module path, namespace
       python3 tools/show_article.py "<act>" <ctx>:<art>   # any other article you need
       lake env lean Law/Acts/<slug>/P<nnn>.lean   # compile your module
       python3 tools/batches.py check <batch id>    # must print OK

   `FORMALIZING.md` was written for automated agents that share one checkout. Its bans on `lake build` and on git
   commands apply only to that setup: in your own clone you can use both normally.
4. **Open a pull request** with 1 to 5 batches of your block. It may add or change only:
   - `Law/Acts/<slug>/P<nnn>.lean` for those batches;
   - `results/triage/<batch id>.jsonl` for those batches.

   Do **not** edit `Law.lean`, `Law/Common.lean`, the subject modules under `Law/` other than `Law/Acts/`, `tools/`,
   `README.md`, `ISSUES.md` or the generated files in `results/` (`batches.json`, `blocks.json`, `coverage.json`, the
   reports). The maintainer regenerates those after merging, so nobody gets merge conflicts in them. If you need a change
   to shared code, open a separate issue.
5. **Describe the pull request** with this template:

   ```
   Block: N
   Batches: <id>, <id>
   `tools/batches.py check` output: <paste the line per batch, all OK>
   Formalized / triaged: <counts per batch>
   Findings (or "none"):
   - <act> [ctx] art. N n.º k: «quoted words» — <claim> — theorem `Namespace.name` — depends on reading <…>
   ```

6. **Review.** Every pull request is reviewed by someone outside the block: block N's pull requests are reviewed by block
   N+1's contributors (block 8 by block 1). That keeps review independent, as it was in the earlier rounds. The reviewer
   checks:
   - every number, date and cross-reference against `show_article.py`, not against memory or another source;
   - that each `Source:` line cites the article the definition really encodes, with the right `[ctx]` and `vigor`;
   - that each triage reason is specific, and that nothing computable was triaged (a deadline with a trigger, or a coima
     with bounds, is a rule);
   - that each finding quotes the text, names its theorem and reading, and is not resolved by another paragraph or by a
     cited article. Mark it *confirmed*, *depends on reading* or *rejected* in the review. A false finding is worse than a
     missed one;
   - that `tools/batches.py check` passes on the merged branch.
7. **Merge.** The maintainer merges, then reruns `tools/coverage.py` and updates the README, `results/REPORT_ACTS.md`
   and, for confirmed findings, `ISSUES.md`.

You may use AI coding agents. `FORMALIZING.md` works as a brief for them, one batch per agent. You remain responsible for
everything in your pull request, including checking every number against the database.

## The blocks

For each block: what it covers, the biggest acts by open articles, the existing modules to read and import before you
define anything again, and the pitfalls known so far. `tools/batches.py show` also lists, for every batch, the existing
modules that already cite its acts. Every block also holds `Varios_*` batches: small acts on its subject pooled together.

### Block 1 — Budget, tax and public finance

190 batches, 3 291 articles, 412 acts. Starts with `Lei_151_2015_007`.

- **Covers:** the annual State Budget laws (Orçamento do Estado), the decree-laws that execute them, the budget framework
  law (Lei 151/2015), municipal financial recovery (Lei 53/2014), and the remaining tax, fee and customs regimes.
- **Biggest acts:** the Budget laws Lei 75-B/2020 (2021), Lei 45-A/2024 (2025), Lei 12/2022, Lei 71/2018, Lei 82/2023,
  Lei 24-D/2022, Lei 7-A/2016 and Lei 114/2017; the budget-execution decree-laws DL 84/2019, DL 33/2018, DL 53/2022,
  DL 17/2024, DL 25/2017 and DL 10/2023.
- **Reuse:** `Law/IRS`, `Law/IRC`, `Law/IVA`, `Law/IMT`, `Law/Fiscal`, `Law/LGT`, `Law/EBF`, `Law/Publico/FinancasLocais`.
- **Pitfalls:** many Budget articles are one-year measures. Triage them as `superseded` only when the text itself limits
  them to that year, and give the year. The Budget laws repeat the same article family year after year (borrowing
  limits, extraordinary contributions, hiring and pay rules). Formalize each year's version and prove how they differ:
  that comparison is the most useful result this block can give.

### Block 2 — Labour, public employment, pensions and professional orders

195 batches, 3 336 articles, 413 acts. Starts with `Lei_140_2015_019`.

- **Covers:** the statutes of the professional orders adapted to Lei 2/2013 in 2015 and later; public-sector careers,
  pay and staff statutes; pensions (CGA, pension funds); employment schemes.
- **Biggest acts:** the statutes of the professional orders Lei 117/2015, Lei 140/2015 (statutory auditors), Lei 139/2015
  (certified accountants), Lei 126/2015, Lei 124/2015, Lei 123/2015, Lei 125/2015, Lei 101/2015, Lei 122/2019
  (physiotherapists) and Lei 57/2008 (psychologists); also DL 452/1999 and DL 21/2025.
- **Reuse:** `Law/Profissoes/Ordens` (it already compares OROC, OSAE and the Bar), `Law/Trabalho`, `Law/Trabalho/LTFP`,
  `Law/SegSocial`, `Law/Majorias`.
- **Pitfalls:** the order statutes share one framework (Lei 2/2013). Encode their fees, majorities, terms of office,
  disciplinary penalties and limitation periods in a uniform shape, so that theorems can compare one order with another,
  as `Ordens.lean` does.

### Block 3 — Justice, security, defence, elections and State institutions

217 batches, 3 378 articles, 299 acts. Starts with `Lei_14_1979_025`.

- **Covers:** electoral laws, referendums, the Rules of Procedure of the Assembleia da República, the courts and
  prosecution service, the Bar, youth justice, police and security forces, defence, private security, local-authority
  organisation.
- **Biggest acts:** Lei 14/1979 (election of the Assembleia da República), LO 1/2006 (Madeira regional assembly
  elections), Regimento da AR 1/2023, Lei 166/1999 (youth justice, Lei Tutelar Educativa), DL 243/2015, Lei 68/2019
  (statute of the Ministério Público), Lei 15-A/1998 (referendum), Lei 145/2015 (Bar statute), DL 119/2015 (CPAS),
  DL 319-A/1976 (presidential election), Lei 75/2013 (local authorities).
- **Reuse:** `Law/Eleicoes`, `Law/CRP`, `Law/Majorias`, `Law/Justica/Magistrados`, `Law/Penal`, `Law/Processo`,
  `Law/Idades`, `Law/Militar/EMFAR`, `Law/Armas`.
- **Pitfalls:** the electoral laws repeat deadlines and penalty frames across elections. Compare them with each other and
  with the CRP. The D'Hondt seat allocation of Lei 14/1979 is already in `Law/Eleicoes/Hondt`: import it.

### Block 4 — Economy and finance

Markets, banking, insurance, companies, EU and State funding. 223 batches, 3 374 articles, 483 acts. Starts with
`DL_291_2007_013`.

- **Covers:** CMVM and Banco de Portugal regulations, investment firms, insurance, the EU-funds programme regulations and
  State incentive schemes (Portugal 2020 / 2030), private security, gaming, commerce and industry, consumer protection.
- **Biggest acts:** Portaria 186/2023 (Mar 2030), Regulamento da CMVM 2/2015 (collective investment undertakings),
  DL 109-H/2021 (investment firms), Portaria 103-A/2023 (incentives for innovation and digital transition), Portaria
  325/2023 (general rules for EU funds), DL 169/2012, DL 291/2007, DL 66/2015, Portaria 450/2001, Portaria 325-A/2019.
- **Reuse:** `Law/Financeiro`, `Law/Societario/CSC`, `Law/Concorrencia`, `Law/Insolvencia/CIRE`, `Law/Fiscal/Jogo`,
  `Law/Publico/Contratos`.
- **Pitfalls:** the funding regulations are mostly eligibility conditions, co-financing rates, caps and deadlines, and
  they are formalizable. Compare caps and rates across programmes and periods. The annexes often hold the decisive
  tables: if the DB text says "ver documento original" or only has an image, triage as `data-gap`.

### Block 5 — Energy, environment, water, sea, agriculture and fisheries

260 batches, 3 380 articles, 229 acts. Starts with `DL_226_A_2007_013`. This block has many regulations (portarias), so
its batches are smaller.

- **Covers:** the gas and electricity systems, water and wastewater, waste, geological resources and oil, maritime spatial
  planning, inland fisheries, rural development and agricultural aid, animal health.
- **Biggest acts:** DL 62/2020 (national gas system), DL 76/2019 (electricity system), DR 23/1995 (water distribution and
  drainage systems), Portaria 232-A/2008 and Portaria 57-A/2015 (rural development aid), DL 112/2017 (inland aquatic
  resources), DL 38/2015 (maritime spatial planning), DL 226-A/2007 (water use permits), DL 30/2021 (geological
  resources), Regulamento 594/2018 (ERSAR), DL 194/2009 (water and waste services), DL 3/2004 (hazardous waste).
- **Reuse:** `Law/Energia/SEN` (DL 15/2022), `Law/Coimas/Ambiente` (Lei 50/2006), `Law/Coimas/Frames`,
  `Law/Prazos/Counting`.
- **Pitfalls:** many coimas here refer to the environmental framework law (Lei 50/2006). Use `Law/Coimas/Ambiente`
  instead of redefining it. Technical parameters (flows, pressures, distances) are statutory numbers like any other: keep
  their units explicit.

### Block 6 — Territory, construction, technical safety, transport and communications

214 batches, 3 317 articles, 434 acts. Starts with `Lei_168_1999_007`.

- **Covers:** technical regulations (vehicles, reinforced concrete, electrical installations, lifts, building hygiene),
  driving licences, road and bridge concessions, rail safety, ships' lifesaving equipment and harbour-master regulations,
  land registry, urban planning, electronic communications, expropriations.
- **Biggest acts:** DL 132/2002 (lighting of two- and three-wheel vehicles), DL 349-C/1983 (reinforced and prestressed
  concrete, REBAP), DL 191/1998 (lifesaving appliances), DR 90/1984 (safety of electrical installations), DL 138/2012
  (driving-licence regulation), DL 248-A/1999, DL 215-B/2004 and DL 393-A/1998 (road concessions), Decreto 513/1970
  (lifts), DL 168/1994 (Vasco da Gama bridge concession), DL 231/2007 (rail safety), DL 38382/1951 (RGEU).
- **Reuse:** `Law/Estrada/Codigo`, `Law/Urbanismo/RJUE`, `Law/Urbanismo/Expropriacoes`, `Law/Comunicacoes`,
  `Law/Publico/Contratos`, `Law/Idades`.
- **Pitfalls:** technical regulations are long tables of engineering values. Encode them as tables and prove consistency
  (monotone in load or size, classes nested, no gaps between ranges). Formulas or tables that exist only as images are
  `data-gap`. In the concession decree-laws, the deadlines, tariffs and revenue-sharing thresholds are the rules to
  formalize.

### Block 7 — Health, education, science, culture and social protection

223 batches, 3 400 articles, 583 acts. Starts with `DL_64_2007_007`. This block has the most acts, many of them short.

- **Covers:** child protection and adoption, the national health service, teacher and university careers, access to
  higher education and national exams, mutual associations, arts and youth funding, sport, disability, social services.
- **Biggest acts:** Lei 147/1999 (children and young people at risk), Lei 143/2015 (adoption), DL 1/1998 and DL 41/2012
  (teaching-career statute), DL 59/2018 (code of mutual associations), Portaria 207/2025 (access to higher education),
  Portaria 345-A/2026 (arts funding), DN 3/2026 (national exams), DL 448/1979 (university teaching career), DL 52/2022
  (statute of the SNS).
- **Reuse:** `Law/Saude/Medicamento`, `Law/Educacao/RJIES`, `Law/Desporto/Antidopagem`, `Law/Civil/Familia2`,
  `Law/Idades/Ages`, `Law/SegSocial`.
- **Pitfalls:** the career statutes (index scales, steps, years of service per step) are tables that suit consistency
  theorems. The national statute (DL 41/2012) and the regional statutes (block 8) cannot import each other: if you want
  to compare them, note it in your module header and open an issue for a cross-block comparison after both are merged.

### Block 8 — Autonomous Regions of the Azores and Madeira

197 batches, 3 234 articles, 498 acts. Starts with `DLR_27_2009_M_007`.

- **Covers:** every regional legislative decree (`DLR …/A`, `DLR …/M`) and regional regulatory decree (`DRR`), and the
  resolutions of the Madeira regional assembly.
- **Biggest acts:** DLR 23/2023/A (Azores teaching-career statute), Resolução ALRAM 17/2007/M (Rules of Procedure of the
  Madeira assembly), DLR 29/2010/A (Azores fisheries), the Madeira budgets DLR 6/2024/M, DLR 2/2025/M and DLR 18/2020/M,
  the Azores budget DLR 15-A/2021/A, DLR 32/2012/A (Azores air quality), DLR 18/2017/M (Madeira land-use management),
  DLR 6/2008/M (Madeira teaching-career statute), DLR 27/2015/A (Azores public contracts), DLR 23/2010/A (Azores noise
  regulation).
- **Reuse:** the national subject modules the regional act adapts: `Law/Publico/Contratos` for public contracts,
  `Law/IVA/Rates` and `Law/IRS` for regional tax differentials, `Law/Eleicoes/PresidenteRegioes`, `Law/Coimas/Ambiente`.
- **Pitfalls:** a regional act usually adapts a national one. The most useful theorems compare the two: thresholds that
  differ, deadlines that are longer or shorter, coima frames outside the national bounds. Act keys keep their suffix
  (`DLR 23/2023/A`), and the module folder is `Law/Acts/DLR_23_2023_A/`. The regional budgets are annual, as in block 1.

## When a block is finished

`python3 tools/blocks.py status` shows every batch of the block as started, and every pull request is merged with
`tools/batches.py check` passing. Then the lead closes the block's issue. Comparisons across blocks (for example the
national and regional teaching-career statutes, or Budget laws of different years against the tax codes) come after
that, as new issues.
