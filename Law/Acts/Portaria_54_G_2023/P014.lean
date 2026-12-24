import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Portaria 54-G/2023 (apoio ao setor apícola 2023-2027): art. 70 (comunicações) and art. 71
(disposições transitórias para os anos apícolas de 2023 e 2024)

## Articles formalized
* art. 70 — reporting duties to the GPP: deadline 15 February of the year following execution
  (n.º 1, DGADR and IFAP reports), end of each calendar year (n.º 2, IFAP control report), annual
  update of lists (n.º 3, DGAV / INIAV), union/federation association list sent with the last
  payment request (n.º 4). `art70Compliant`.
* art. 71 n.º 1 — 2023: shortened apícola year 1 Jan – 31 Jul 2023 (a); application window from
  the day after entry into force, 25 dias úteis (b); expenses admitted from 1 Jan 2023 (c);
  hive-counting and multi-entity conflict criteria i)–iii) (d, `resolveBeekeeper`); varroose: one
  treatment instead of two, annex III unit amounts reduced by 40 % (e); halved technical-assistance
  thresholds (f)–(i) (`TAThresholds`, `ta2023`).
* art. 71 n.º 2 — 2024: application window 1–31 May 2023 (a); same conflict criteria (b).

Context read from the DB (same act, outside the batch), defined locally with its own `Source:`:
art. 3 n.º 1 (apícola year 1 Aug – 31 Jul), art. 12 n.ºs 1–2 (normal TA thresholds),
art. 18 n.º 2 (support level 70 %, up to 90 %), art. 57 n.º 3 (normal window 15 Jan – 15 Feb before
the apícola year), art. 62 (execution 1 Aug – 31 Jul), art. 72 (in force the day after publication,
effects from 1 Jan 2023). Publication date 2023-02-27 is from the DB header of the act.

## Modelling choices and readings
* Rates in milli-percent (`Rate`, 100 % = 100000). Percent thresholds are checked exactly on
  integers (`count * 100 ≥ pct * total`). The rounding of the 40 % reduction is not stated; amounts
  are kept as exact products (cents × milli-percent) to avoid choosing one.
* Art. 71 b): "inicia-se no dia seguinte à entrada em vigor" — the window's first day is counted as
  the 1st dia útil (`addC` from the entry-into-force day); dias úteis = Mon–Fri minus national
  holidays (`Law.Prazos.pt.biz`). Result: 1 Mar – 4 Apr 2023 (`window2023_dates`).
* Criteria i)–iii) are resolved per intervention (applications are "por intervenção", art. 57
  n.º 2); `none` = the text gives no answer.
* Arts. 57 n.º 3 and 70 n.os 1 and 2: a last day on a Sunday or holiday passes to the next
  working day (Código Civil, art. 279 e), `passaFim`).

## Theorems
* `normal_windows_closed_before_vigor`: the art. 57 n.º 3 windows for 2023 (Jan–Feb 2022) and 2024
  (Jan–Feb 2023) had both closed before the portaria entered into force (28 Feb 2023): the
  derogations in n.º 1 b) and n.º 2 a) are what make any application possible for those years.
* `year2023_contiguous`: the shortened 2023 year ends the day before the normal 2024 year starts;
  `windows_disjoint`: the 2023 window ends before the 2024 window opens.
* `ta2023_half`, `ta_normal_implies_2023`: every 2023 TA threshold is exactly half the normal one,
  so meeting art. 12 always meets art. 71.
* `varroa_2023_below_normal_floor`: with the 40 % cut, even the 90 % maximum level gives at most
  54 % of the annex III amount, below the normal 70 % floor.
* `conflict_gap` (finding, see below), `multiple_auth_excludes`.

## Findings
* `conflict_gap` (depends on the reading): art. 71 n.º 1 d) ii) / n.º 2 b) ii) «prevalece a
  candidatura para a qual exista a autorização referida na alínea anterior» only resolves a
  beekeeper included in two or more entities' applications when exactly one authorisation exists;
  iii) handles more than one.
  - If i) («deve aquele garantir a não integração em candidaturas de entidades distintas, através de
    autorização expressa por escrito») is a duty with no stated consequence, then when he is in two
    or more applications and **no** authorisation exists (or the only one is for an entity whose
    application does not include him), neither ii) nor iii) says which application counts or whether
    he is excluded.
  - If the authorisation is a condition for him to count in an application, without it he counts in
    none and the defect disappears. No definition encodes that second reading.

## Notes (not findings)
* Varroose 2023: the number of treatments is halved (two → one) but the unit amounts are cut by
  40 %, not 50 % — a policy choice, recorded only.
* ii) does not repeat i)'s "à mesma intervenção"; read literally it could also catch a beekeeper in
  applications of different entities for different interventions. Modelled per intervention.
* The article's rules are spent (years 2023 and 2024 only); formalized because they carry
  computable rules.

## Left out
Content of reports and lists (art. 70); OTE / declaração de existências mechanics (art. 5, SNIRA).
-/

namespace Law.Acts.Portaria_54_G_2023.P014

open Law Law.Date
open Law.Prazos (passaFim)

/-! ## Context from the same act (outside the batch) -/

/-- Source: Portaria 54-G/2023 [decreto] art. 72 (vigor 1900-01-01). In force the day after
publication (published 2023-02-27, DR n.º 41/2023, 1.º Suplemento). -/
def publication : Date := ⟨2023, 2, 27⟩

/-- Source: Portaria 54-G/2023 [decreto] art. 72 (vigor 1900-01-01). Entry into force: day after
publication. -/
def entryIntoForce : Date := publication.addDays 1

/-- Source: Portaria 54-G/2023 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Normal apícola year `y`:
1 August of `y - 1` to 31 July of `y`. -/
def normalYearStart (y : Nat) : Date := ⟨y - 1, 8, 1⟩
def normalYearEnd (y : Nat) : Date := ⟨y, 7, 31⟩

/-- Source: Portaria 54-G/2023 [decreto] art. 57 n.º 3 (vigor 1900-01-01). Normal application
window: 15 January to 15 February before the start of the apícola year (so of year `y - 1`). -/
def normalWindow (y : Nat) : Date × Date :=
  (⟨y - 1, 1, 15⟩, passaFim ⟨y - 1, 2, 15⟩)

/-- 15 February 2026 is a Sunday. -/
example : (normalWindow 2027).2 = ⟨2026, 2, 16⟩ := by decide +kernel

/-! ## Art. 70 — reporting -/

/-- Source: Portaria 54-G/2023 [decreto] art. 70 n.º 1 (vigor 1900-01-01). Deadline for the DGADR
analysis report (a) and the IFAP financial-execution report (b): 15 Feb of the following year. -/
def reportDeadline (executionYear : Nat) : Date := passaFim ⟨executionYear + 1, 2, 15⟩

/-- 15 February 2026 is a Sunday. -/
example : reportDeadline 2025 = ⟨2026, 2, 16⟩ := by decide +kernel

/-- Source: Portaria 54-G/2023 [decreto] art. 70 n.º 2 (vigor 1900-01-01). IFAP global control
report: at the end of each calendar year (modelled as 31 December). -/
def controlReportDeadline (calendarYear : Nat) : Date := passaFim ⟨calendarYear, 12, 31⟩

/-- 31 December 2023 is a Sunday. -/
example : controlReportDeadline 2023 = ⟨2024, 1, 2⟩ := by decide +kernel

/-- Reporting facts for one execution year. -/
structure Art70Facts where
  executionYear : Nat
  dgadrSent : Option Date          -- n.º 1 a)
  ifapFinancialSent : Option Date  -- n.º 1 b)
  ifapIncludesAudits : Bool        -- n.º 1 b): beneficiaries, amounts, all audit reports
  ifapControlSent : Option Date    -- n.º 2 (for calendar year `executionYear`)
  listsUpdatedThisYear : Bool      -- n.º 3 (DGAV and INIAV)
  unionListWithLastPayment : Bool  -- n.º 4 (only relevant for union/federation TA beneficiaries)

def sentBy (s : Option Date) (d : Date) : Bool :=
  match s with
  | some t => decide (t ≤ d)
  | none => false

/-- Source: Portaria 54-G/2023 [decreto] art. 70 n.ºs 1-4 (vigor 1900-01-01). All reporting duties
met. -/
def art70Compliant (f : Art70Facts) (isUnionTA : Bool) : Bool :=
  sentBy f.dgadrSent (reportDeadline f.executionYear) &&
  sentBy f.ifapFinancialSent (reportDeadline f.executionYear) && f.ifapIncludesAudits &&
  sentBy f.ifapControlSent (controlReportDeadline f.executionYear) &&
  f.listsUpdatedThisYear && (!isUnionTA || f.unionListWithLastPayment)

/-! ## Art. 71 n.º 1 — 2023 -/

/-- Source: Portaria 54-G/2023 [decreto] art. 71 n.º 1 a) (vigor 1900-01-01). Apícola year 2023:
1 January to 31 July 2023 (instead of art. 3). -/
def year2023 : Date × Date := (⟨2023, 1, 1⟩, ⟨2023, 7, 31⟩)

/-- Source: Portaria 54-G/2023 [decreto] art. 71 n.º 1 b) (vigor 1900-01-01). 2023 application
window: starts the day after entry into force, lasts 25 dias úteis (as day numbers). -/
def window2023Days : Nat × Nat :=
  let s := entryIntoForce.toDays
  (Law.Prazos.addC Law.Prazos.pt.biz s 1, Law.Prazos.addC Law.Prazos.pt.biz s 25)

/-- Source: Portaria 54-G/2023 [decreto] art. 71 n.º 1 c) (vigor 1900-01-01). Expenses admitted if
made from 1 Jan 2023 (instead of art. 62's 1 August start) up to the end of the 2023 year. -/
def expenseEligible2023 (d : Date) : Bool := decide (year2023.1 ≤ d) && decide (d ≤ year2023.2)

/-- Source: Portaria 54-G/2023 [decreto] art. 62 (vigor 1900-01-01). Normal execution: 1 August to
31 July of the apícola year. -/
def expenseEligibleNormal (y : Nat) (d : Date) : Bool :=
  decide (normalYearStart y ≤ d) && decide (d ≤ normalYearEnd y)

/-- Source: Portaria 54-G/2023 [decreto] art. 71 n.º 1 d) i)-iii) (vigor 1900-01-01); also
art. 71 n.º 2 b) i)-iii) for 2024. For one beekeeper and one intervention: `apps` = entities whose
application includes him, `auths` = entities holding his written authorisation. Returns the
applications he stays in, or `none` when the text gives no answer. -/
def resolveBeekeeper (apps auths : List Nat) : Option (List Nat) :=
  let ap := apps.eraseDups
  let au := auths.eraseDups
  if 2 ≤ au.length then some []                 -- iii) excluded from all
  else if ap.length ≤ 1 then some ap            -- no conflict
  else match au with                           -- ii)
    | [a] => if a ∈ ap then some [a] else none
    | _ => none

/-- Source: Portaria 54-G/2023 [decreto] art. 17 n.º 1 a) i), b) i) (vigor 1900-01-01) and
art. 71 n.º 1 e). Varroose treatments to supply per hive: two normally, one in 2023. -/
def varroaTreatments (is2023 : Bool) : Nat := if is2023 then 1 else 2

/-- Source: Portaria 54-G/2023 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Support level: 70 % of
the annex III amounts, up to 90 % (milli-percent). -/
def levelMin : Rate := 70000
def levelMax : Rate := 90000
def levelOk (r : Rate) : Prop := levelMin ≤ r ∧ r ≤ levelMax

/-- Source: Portaria 54-G/2023 [decreto] art. 71 n.º 1 e) (vigor 1900-01-01). 2023: the annex III
amounts «Colmeia fora de zona controlada» / «Colmeia em zona controlada» are reduced by 40 %.
Support per hive, exact, in units of cents × milli-percent × 100 (no rounding chosen). -/
def varroaSupportScaled (annex : Cents) (level : Rate) (is2023 : Bool) : Int :=
  annex * level * (if is2023 then 60 else 100)

/-- Technical-assistance thresholds (art. 12 / art. 71 f)-i)). Percentages in whole percent. -/
structure TAThresholds where
  minHours : Nat          -- total divulgation/demonstration hours
  participationPct : Nat  -- % of covered beekeepers participating
  visitPct : Nat          -- % of beekeepers with at least one apiary visited
  establishmentPct : Nat  -- % of extraction/processing establishments visited
  uppPct : Nat            -- % of UPP visited
  unionActions : Nat      -- union/federation: training actions for technicians
  unionHoursEach : Nat    -- … minimum hours of each
  deriving DecidableEq, Repr

/-- Source: Portaria 54-G/2023 [decreto] art. 12 n.º 1 a)-c), n.º 2 a) (vigor 1900-01-01). Normal
thresholds: 8 h, 50 %, 90 %, 50 %, 50 %; unions two actions of 4 h each. -/
def taNormal : TAThresholds := ⟨8, 50, 90, 50, 50, 2, 4⟩

/-- Source: Portaria 54-G/2023 [decreto] art. 71 n.º 1 f)-i) (vigor 1900-01-01). 2023 thresholds:
4 h, 25 %, 45 %, 25 %, 25 %; unions one action of at least 4 h. -/
def ta2023 : TAThresholds := ⟨4, 25, 45, 25, 25, 1, 4⟩

/-- What a beneficiary actually did. -/
structure TAPerformance where
  hours : Nat
  covered : Nat
  participants : Nat
  visitedBeekeepers : Nat
  establishments : Nat
  visitedEstablishments : Nat
  upps : Nat
  visitedUpps : Nat
  unionActionsDone : Nat   -- actions with at least `unionHoursEach` hours

def pctOk (k total pct : Nat) : Bool := decide (pct * total ≤ k * 100)

/-- Source: Portaria 54-G/2023 [decreto] art. 12 n.ºs 1-2 (vigor 1900-01-01) and art. 71 n.º 1
f)-i). Compliance with a threshold set (associations; `isUnion` adds the union duty). -/
def taMeets (t : TAThresholds) (p : TAPerformance) (isUnion : Bool) : Bool :=
  if isUnion then decide (t.unionActions ≤ p.unionActionsDone)
  else decide (t.minHours ≤ p.hours) && pctOk p.participants p.covered t.participationPct &&
    pctOk p.visitedBeekeepers p.covered t.visitPct &&
    pctOk p.visitedEstablishments p.establishments t.establishmentPct &&
    pctOk p.visitedUpps p.upps t.uppPct

/-! ## Art. 71 n.º 2 — 2024 -/

/-- Source: Portaria 54-G/2023 [decreto] art. 71 n.º 2 a) (vigor 1900-01-01). 2024 application
window: 1 to 31 May 2023. -/
def window2024 : Date × Date := (⟨2023, 5, 1⟩, ⟨2023, 5, 31⟩)

/-! ## Theorems -/

theorem window2023_dates :
    ofDays window2023Days.1 = ⟨2023, 3, 1⟩ ∧ ofDays window2023Days.2 = ⟨2023, 4, 4⟩ := by
  decide +kernel

/-- The normal art. 57 n.º 3 windows for 2023 and 2024 both ended before the portaria was in force. -/
theorem normal_windows_closed_before_vigor :
    (normalWindow 2023).2 < entryIntoForce ∧ (normalWindow 2024).2 < entryIntoForce ∧
    entryIntoForce = ⟨2023, 2, 28⟩ := by decide +kernel

/-- The shortened 2023 year ends exactly the day before the normal 2024 year starts, and keeps the
normal end date. -/
theorem year2023_contiguous :
    year2023.2.addDays 1 = normalYearStart 2024 ∧ year2023.2 = normalYearEnd 2023 := by
  decide +kernel

/-- The 2023 window closes before the 2024 window opens. -/
theorem windows_disjoint : window2023Days.2 < window2024.1.toDays := by decide +kernel

/-- Art. 71 n.º 1 c) narrows art. 62 for 2023: every expense eligible under the transitional rule
was within the normal 2023 execution period, but August–December 2022 expenses are not. -/
theorem expense2023_narrower (d : Date) :
    expenseEligible2023 d = true → expenseEligibleNormal 2023 d = true := by
  simp only [expenseEligible2023, expenseEligibleNormal, year2023, normalYearStart, normalYearEnd,
    Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨h1, h2⟩
  refine ⟨?_, h2⟩
  show (⟨2022, 8, 1⟩ : Date).key ≤ d.key
  have : (⟨2023, 1, 1⟩ : Date).key ≤ d.key := h1
  simp only [Date.key] at *; omega

theorem expense2023_excludes_autumn2022 :
    expenseEligibleNormal 2023 ⟨2022, 9, 1⟩ = true ∧ expenseEligible2023 ⟨2022, 9, 1⟩ = false := by
  decide

/-- Every 2023 TA threshold is exactly half of the normal one (union hours per action unchanged). -/
theorem ta2023_half :
    2 * ta2023.minHours = taNormal.minHours ∧ 2 * ta2023.participationPct = taNormal.participationPct ∧
    2 * ta2023.visitPct = taNormal.visitPct ∧ 2 * ta2023.establishmentPct = taNormal.establishmentPct ∧
    2 * ta2023.uppPct = taNormal.uppPct ∧ 2 * ta2023.unionActions = taNormal.unionActions ∧
    ta2023.unionHoursEach = taNormal.unionHoursEach := by decide

/-- Meeting the normal art. 12 thresholds always meets the 2023 ones. -/
theorem ta_normal_implies_2023 (p : TAPerformance) (u : Bool) :
    taMeets taNormal p u = true → taMeets ta2023 p u = true := by
  cases u <;> simp only [taMeets, taNormal, ta2023, pctOk, Bool.and_eq_true, decide_eq_true_eq,
    if_true, if_false, Bool.false_eq_true] <;> omega

/-- With the 40 % cut, even the maximum 90 % level yields at most 54 % of the annex III amount,
below the normal 70 % floor (for every non-negative amount). -/
theorem varroa_2023_below_normal_floor (a : Cents) (l : Rate) (ha : 0 ≤ a) (hl : levelOk l) :
    varroaSupportScaled a l true ≤ a * 54000 * 100 ∧
    varroaSupportScaled a l true ≤ varroaSupportScaled a levelMin false := by
  unfold levelOk levelMin levelMax at hl
  unfold varroaSupportScaled levelMin
  simp only [if_true, if_false, Bool.false_eq_true]
  simp only [Cents, Rate] at ha hl ⊢
  have h1 : a * l ≤ a * 90000 := Int.mul_le_mul_of_nonneg_left hl.2 ha
  constructor
  · have := Int.mul_le_mul_of_nonneg_right h1 (show (0:Int) ≤ 60 by decide)
    rw [Int.mul_assoc a 90000 60] at this; rw [Int.mul_assoc a 54000 100]; omega
  · have := Int.mul_le_mul_of_nonneg_right h1 (show (0:Int) ≤ 60 by decide)
    rw [Int.mul_assoc a 90000 60] at this; rw [Int.mul_assoc a 70000 100]; omega

/-- Finding (depends on the reading): in two applications with no authorisation (or one for an
entity whose application does not include him), criteria ii)–iii) give no answer. If the
authorisation is a condition to count in an application, he counts in none and the defect
disappears. -/
theorem conflict_gap :
    resolveBeekeeper [1, 2] [] = none ∧ resolveBeekeeper [1, 2] [3] = none ∧
    resolveBeekeeper [1, 2] [2] = some [2] := by decide

/-- iii) overrides everything: authorisations for two distinct entities exclude the beekeeper even
from a single application that would otherwise be undisputed. -/
theorem multiple_auth_excludes : resolveBeekeeper [1] [1, 2] = some [] := by decide

/-- ii) never keeps more than one application. -/
theorem resolve_at_most_one (apps auths : List Nat) (r : List Nat)
    (h : resolveBeekeeper apps auths = some r) : r.length ≤ 1 := by
  unfold resolveBeekeeper at h
  simp only at h
  split at h
  · cases h; simp
  · split at h
    · cases h; assumption
    · split at h
      · split at h
        · cases h; simp
        · cases h
      · cases h

end Law.Acts.Portaria_54_G_2023.P014
