import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 424-F/2008 (PROMAR: investimentos a bordo e selectividade), arts. 5, 7, 8, 10–19

## Articles formalized
5 (projects outside the regime: minimum investment 1000 € / 5000 €, vessel less than five years old, fish holds),
7 (engine replacement: which vessels; power of the new engine), 8 (power reduction achieved by a group of at most 10
vessels; main gear classes; aided exits not counted; 12-month commitment; no later power increase), 10 (eligible
expenses: 3 % cap on studies and guarantees; per-vessel ceiling of anexo II with the n.º 4 derogation), 11 (ineligible
expenses, incl. the five-year rule of e)), 12 (final score PF, its three formulas, the 50-point floor, the two regional
groups), 13 (public co-financing rates 60 / 50 / 40 / 40 / 20 %), 14 (10-day reply or archive; closing on 31-12-2013
unless the Gestor fixes another date), 15 (competence threshold 2 500 000 €; 50-day decision period with suspensions;
IFAP 10 + 10 days), 16 (payments: first instalment after 5 %, proportional payment, last instalment ≥ 10 %, group case),
17 (advance up to 50 %; six months to show 50 % execution; penalty and 30-day recovery; cap on advance + payments),
18 (pro rata temporis reduction of the ceiling and refund on cancellation within five years), 19 (180 days to start,
18 months to finish, extension; insurance and financial-situation duties).

## Modelling choices and readings
* Money in cents (`Law.Cents`), rates in milli-percent (`Law.Rate`); lengths "fora a fora" in centimetres; engine power
  in any fixed unit (the portaria compares ratios only). Scores of art. 12 are naturals; `PF` is kept ×10 so the
  weights 0,3 / 0,4 / 0,5 stay exact.
* "Comprimento fora a fora inferior a 12 m" is `lengthCm < 1200`; "igual ou inferior a 24 m" is `lengthCm ≤ 2400`.
* Five years / six / 18 months are computed with `Law.Prazos.addMonths` (60 / 6 / 18 months); day periods are plain
  calendar days (`Date.addDays`). The portaria gives no counting rule: this is a modelling choice.
* Art. 7 n.º 3 "inferior em, pelo menos, 20 %" is `100 · new ≤ 80 · old`.
* Art. 8 n.º 3: each member declares the part of its power reduction that left the fleet with public aid; that part is
  subtracted before testing the 20 % reduction of the group's total former power.
* Art. 10 n.º 2: studies and guarantee costs together are capped at 3 % of the other eligible expenses; the eligible
  amount is floored to the cent (the portaria does not round). Anexo II (quadro n.º 1) is "ver documento original" in
  the DB, so the per-vessel ceiling of n.º 3 is a parameter.
* Art. 12: the cases of n.os 3 and 4 are read cumulatively (`pfCumulative`): when n.º 4 applies AE is dropped and, since
  every n.º 4 case is also an n.º 3 case (`n4_implies_n3`), VE too, so PF = AT. See the finding below for the literal
  reading. Anexo III (how AT / VE / AE are scored) is outside this batch: the scores are inputs.
* Art. 15 n.º 2: the 50 days run from entry of a complete file; suspended days are added.
* Art. 16 n.º 3: a non-last payment must leave at least 10 % of the aid unpaid, so that the last instalment can meet
  the 10 % floor; payments are capped by aid × realised / eligible.
* Art. 17 n.º 4 a): the legal interest rate and the number of days are parameters; the penalty is returned unscaled
  (cents × milli-percent × days, to be divided by 100000 · 365). The portaria does not say from which day it runs.
* Art. 18 n.º 1 "diminuído pro rata temporis" is read as: ceiling × (days elapsed since the last invoice of the earlier
  project) / (days in the five years after it), floored. N.º 2 refund: aid × (days missing to five years) / (days in
  the five years).
* Judgment calls ("condições técnicas", "justificada", "força maior", "dispensáveis", "manutenção corrente", …) are
  `Bool` inputs.

## Notes (not findings)
* Art. 5 c) and art. 11 b) both exclude fish-hold enlargements (project vs expense level): redundant, harmless.
* Art. 7 n.º 2 uses "não estejam autorizadas a utilizar artes rebocadas" while art. 13 uses "não utilizem artes
  rebocadas": a vessel under 12 m authorised for towed gear but not using it gets the small-vessel engine rate (40 %)
  yet must cut power by 20 % (`authorised_not_using_mismatch`). Different criteria, no contradiction.
* Art. 8 alone lets the candidate vessel keep or even raise its own power while the others cut theirs
  (`group_allows_candidate_increase`); art. 1 n.º 2 (read this session: "Os investimentos a apoiar não podem aumentar as
  capacidades de captura das embarcações") and art. 11 c) close that, so it is not a finding.
* Art. 10 n.º 4 points to "subalínea iii) da alínea b) do n.º 1 do artigo 6.º", which (read this session) is the
  protection of catches and gear against protected wild predators. A plausible derogation; kept as written.
* Art. 13 n.º 3 b) "nos termos do n.º 1 do artigo 7.º": engine aid is zero for vessels outside art. 7 n.º 1
  (`motorSupport`); every small vessel is inside it (`small_vessel_motor_eligible`).
* Art. 17 n.º 7 binds whenever an advance is outstanding at full execution: proportional payment under art. 16 n.º 3 then
  reaches the whole aid (`advance_must_be_offset`), so the advance has to be deducted. Not a gap.
* Art. 18 n.º 2 force-majeure exemption needs "o promotor não estivesse obrigado a constituir seguro"; under art. 19 n.º 1
  f) only local-fishing vessels are exempt from insurance, so only they can benefit (`refund_exempt_only_local`).
* Art. 14 n.º 3 fixes 31-12-2013 "se outra data não for fixada pelo Gestor"; the date is a default, so the article is
  formalized rather than triaged.

## Findings
* Art. 12 n.os 3 and 4 (`art12_overlap_conflict`, `n4_implies_n3`; depends on the reading) overlap
  for projects "que visem exclusivamente a melhoria da segurança a bordo" (and for any investment
  under 25 000 €): n.º 3 says «PF = 0,5 AT + 0,5 AE», n.º 4 says «PF = AT». If each formula applies
  whenever its own case does, the two give different scores and, through the 50-point floor of n.º
  5, different admission results, and the text does not say which formula prevails. If the
  exemptions add up, n.º 4 («A apreciação estratégica não é exigível») also waives AE in those
  cases, only PF = AT is left (`pfCumulative`) and the defect disappears.

## Left out
Art. 12 n.º 2 and anexo III scoring; art. 12 n.º 6 dotations (only the split into two groups is encoded); art. 14 n.º 4
(Gestor's powers); art. 16 n.º 1, art. 17 n.os 5–6, art. 19 n.º 1 b)–e) (documentary / discretionary duties, kept as
flags at most); anexo II amounts (data gap); anexo IV (financial balance test) is an input.
-/

namespace Law.Acts.Portaria_424_F_2008.P007

open Law

/-! ## Vessels -/

structure Vessel where
  /-- comprimento fora a fora, in cm -/
  lengthCm : Nat
  /-- licensed / authorised to use towed gear -/
  towedAuthorised : Bool
  /-- actually uses towed gear -/
  usesTowed : Bool
  isTrawler : Bool
  /-- subject to an emergency and restructuring plan (community guidelines) -/
  restructuringPlan : Bool
  /-- switches to a fishing method that reduces fuel consumption -/
  fuelSavingMethod : Bool
  /-- pesca local -/
  localFishing : Bool
  deriving Repr

/-- Five years after `t` (60 months, end-of-month clamp). -/
def fiveYearsAfter (t : Date) : Date := Law.Prazos.addMonths t 60

/-! ## Art. 5 — projects outside the regime -/

/-- Source: Portaria 424-F/2008 [decreto] art. 5 a) (vigor 1900-01-01). Minimum global eligible investment:
1000 € for vessels under 12 m, 5000 € for the others. -/
def minInvestment (v : Vessel) : Cents := if v.lengthCm < 1200 then 100000 else 500000

/-- Source: Portaria 424-F/2008 [decreto] art. 5 (vigor 1900-01-01). A project is outside the regime if the eligible
investment is below the minimum (a), the vessel was built less than five years before the application (b), or it
aims at enlarging fish holds (c). -/
def notEnquadravel (v : Vessel) (investment : Cents) (built application : Date) (enlargesHolds : Bool) : Bool :=
  decide (investment < minInvestment v) || decide (application < fiveYearsAfter built) || enlargesHolds

/-! ## Art. 7 — engine replacement -/

/-- Source: Portaria 424-F/2008 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Engine-replacement aid only for vessels of
at most 24 m, or trawlers above 24 m under a restructuring plan that switch to a fuel-saving method. -/
def motorEligible (v : Vessel) : Bool :=
  decide (v.lengthCm ≤ 2400) ||
    (decide (2400 < v.lengthCm) && v.isTrawler && v.restructuringPlan && v.fuelSavingMethod)

/-- Source: Portaria 424-F/2008 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Vessels under 12 m not authorised to use
towed gear (only these may keep the same power). -/
def art7SmallClass (v : Vessel) : Bool := decide (v.lengthCm < 1200) && !v.towedAuthorised

/-- Source: Portaria 424-F/2008 [decreto] art. 7 n.os 2 e 3 (vigor 1900-01-01). New engine power: not above the old one
for the n.º 2 class; at least 20 % below it for all others. -/
def newPowerOk (v : Vessel) (oldP newP : Nat) : Bool :=
  if art7SmallClass v then decide (newP ≤ oldP) else decide (100 * newP ≤ 80 * oldP)

/-! ## Art. 8 — power reduction by a group -/

inductive Gear | towed | mobile | passive
  deriving DecidableEq, Repr

/-- Source: Portaria 424-F/2008 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Main gear class; vessels licensed for both
towed and passive gear are classed as towed. -/
def mainGear (towed mobile passive : Bool) : Option Gear :=
  if towed then some .towed else if mobile then some .mobile else if passive then some .passive else none

structure Member where
  /-- alínea of art. 7 n.º 1 the vessel falls under (true = alínea a), false = b)) -/
  art7a : Bool
  zone : Nat
  gear : Option Gear
  oldP : Nat
  newP : Nat
  /-- part of the reduction corresponding to capacity that left the fleet with public aid -/
  aidedExit : Nat
  deriving Repr

def sumOld (g : List Member) : Nat := (g.map (·.oldP)).foldr (· + ·) 0
def sumNew (g : List Member) : Nat := (g.map (·.newP)).foldr (· + ·) 0
def sumAided (g : List Member) : Nat := (g.map (·.aidedExit)).foldr (· + ·) 0

/-- Source: Portaria 424-F/2008 [decreto] art. 8 n.os 1 e 3 (vigor 1900-01-01). The 20 % reduction of art. 7 n.º 3 is
met by a group of at most 10 vessels of the same art. 7 n.º 1 alínea, same zone and same main gear; capacity that left
the fleet with public aid is not counted. -/
def groupOk (g : List Member) : Bool :=
  match g with
  | [] => false
  | m :: _ =>
    decide (g.length ≤ 10) &&
    g.all (fun x => x.art7a == m.art7a && x.zone == m.zone && x.gear == m.gear && x.gear.isSome) &&
    decide (100 * (sumNew g + sumAided g) ≤ 80 * sumOld g)

/-- Source: Portaria 424-F/2008 [decreto] art. 8 n.º 5 (vigor 1900-01-01). Each member's reduction must be carried out
within 12 months of the decision granting the aid. -/
def reductionDeadline (decision : Date) : Date := Law.Prazos.addMonths decision 12

/-- Source: Portaria 424-F/2008 [decreto] art. 8 n.º 6 (vigor 1900-01-01). A vessel whose power was reduced under art. 8
may not undergo modernisation that increases engine power. -/
def modernisationAllowed (reducedUnderArt8 increasesPower : Bool) : Bool := !(reducedUnderArt8 && increasesPower)

/-- A one-vessel group (no aided exits) is exactly the individual 20 % rule of art. 7 n.º 3. -/
theorem group_of_one (m : Member) (h : m.aidedExit = 0) (hg : m.gear.isSome = true) :
    groupOk [m] = decide (100 * m.newP ≤ 80 * m.oldP) := by
  simp [groupOk, sumNew, sumOld, sumAided, h, hg]

/-- Art. 8 by itself lets the candidate raise its own power if the other members compensate. -/
theorem group_allows_candidate_increase :
    ∃ g : List Member, groupOk g = true ∧ ∃ m ∈ g, m.oldP < m.newP :=
  ⟨[⟨true, 1, some .passive, 100, 120, 0⟩, ⟨true, 1, some .passive, 100, 40, 0⟩],
    by decide, ⟨true, 1, some .passive, 100, 120, 0⟩, by simp, by decide⟩

/-! ## Art. 10 — eligible expenses -/

/-- Source: Portaria 424-F/2008 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Studies plus guarantee costs are eligible up
to 3 % of the other eligible expenses (floored to the cent). -/
def studiesEligible (other studies guarantees : Cents) : Cents :=
  min (studies + guarantees) (other * 3 / 100)

/-- Source: Portaria 424-F/2008 [decreto] art. 10 n.os 3 e 4 (vigor 1900-01-01). Over the programming period the eligible
expenses of all projects on the same vessel may not exceed the anexo II ceiling (parameter: the table is missing in the
DB); expenses of art. 6 n.º 1 b) iii) projects are not counted. Each project: (eligible amount, is b) iii)). -/
def withinVesselCeiling (ceiling : Cents) (projects : List (Cents × Bool)) : Bool :=
  decide (((projects.filter (fun p => !p.2)).map (·.1)).foldr (· + ·) 0 ≤ ceiling)

theorem studies_le_3pct (o s g : Cents) : 100 * studiesEligible o s g ≤ 3 * o := by
  unfold studiesEligible; unfold Cents at *; omega

/-! ## Art. 11 — ineligible expenses -/

structure Expense where
  onlyRoutineMaintenance : Bool
  enlargesHolds : Bool
  increasesCatchCapacityOrDispensable : Bool
  /-- date of earlier public aid for works / equipment of the same nature, if any -/
  sameNatureAidedOn : Option Date
  financialOrLegalOverhead : Bool

/-- Source: Portaria 424-F/2008 [decreto] art. 11 (vigor 2013-10-22). Ineligible: routine maintenance only (a), fish-hold
enlargement (b), capacity-increasing or dispensable items (c), items of the same nature aided less than five years
before (e), pre-financing / loan / legal advice / working-capital costs (f). (d) is revoked. -/
def notEligible (e : Expense) (asOf : Date) : Bool :=
  e.onlyRoutineMaintenance || e.enlargesHolds || e.increasesCatchCapacityOrDispensable ||
  (match e.sameNatureAidedOn with
   | some d => decide (asOf < fiveYearsAfter d)
   | none => false) ||
  e.financialOrLegalOverhead

/-! ## Art. 12 — selection -/

/-- Source: Portaria 424-F/2008 [decreto] art. 12 n.º 1 (vigor 1900-01-01). PF ×10 = 3 AT + 3 VE + 4 AE. -/
def pfFull (aT ve ae : Nat) : Nat := 3 * aT + 3 * ve + 4 * ae

/-- Source: Portaria 424-F/2008 [decreto] art. 12 n.º 3 (vigor 1900-01-01). PF ×10 = 5 AT + 5 AE when VE is waived. -/
def pfN3 (aT ae : Nat) : Nat := 5 * aT + 5 * ae

/-- Source: Portaria 424-F/2008 [decreto] art. 12 n.º 4 (vigor 1900-01-01). PF ×10 = 10 AT when AE is waived. -/
def pfN4 (aT : Nat) : Nat := 10 * aT

/-- Source: Portaria 424-F/2008 [decreto] art. 12 n.º 3 (vigor 1900-01-01). VE is waived below 150 000 € or for
safety-only projects. -/
def veWaived (investment : Cents) (safetyOnly : Bool) : Bool := decide (investment < 15000000) || safetyOnly

/-- Source: Portaria 424-F/2008 [decreto] art. 12 n.º 4 (vigor 1900-01-01). AE is waived below 25 000 € or for
safety-only projects. -/
def aeWaived (investment : Cents) (safetyOnly : Bool) : Bool := decide (investment < 2500000) || safetyOnly

/-- Every case of n.º 4 is also a case of n.º 3, so the two formulas always meet there. It is a
defect only if the exemptions do not add up (see the finding). -/
theorem n4_implies_n3 (i : Cents) (s : Bool) : aeWaived i s = true → veWaived i s = true := by
  unfold aeWaived veWaived; unfold Cents at *; cases s <;> simp <;> omega

/-- Source: Portaria 424-F/2008 [decreto] art. 12 n.os 1, 3, 4 e 5 (vigor 1900-01-01). Cumulative reading: `none` if
excluded (some required valência below 50), else `some (PF × 10)`. -/
def pfCumulative (investment : Cents) (safetyOnly : Bool) (aT ve ae : Nat) : Option Nat :=
  if aeWaived investment safetyOnly then
    if 50 ≤ aT then some (pfN4 aT) else none
  else if veWaived investment safetyOnly then
    if 50 ≤ aT ∧ 50 ≤ ae then some (pfN3 aT ae) else none
  else if 50 ≤ aT ∧ 50 ≤ ve ∧ 50 ≤ ae then some (pfFull aT ve ae) else none

/-- Literal reading of n.º 3 alone for a case that n.º 4 also covers: AE assessed, PF = 0,5 AT + 0,5 AE. -/
def pfLiteralN3 (aT ae : Nat) : Option Nat :=
  if 50 ≤ aT ∧ 50 ≤ ae then some (pfN3 aT ae) else none

/-- FINDING (depends on the reading): for a safety-only project n.º 3 and n.º 4 prescribe different
formulas; with AT = 60, AE = 40 one excludes the candidacy and the other admits it with PF = 60. If
the exemptions add up, only the formula of n.º 4 applies and there is no conflict. -/
theorem art12_overlap_conflict :
    pfLiteralN3 60 40 = none ∧ pfCumulative 20000000 true 60 0 40 = some 600 := by decide

/-- An admitted candidacy always has PF ≥ 50. -/
theorem admitted_pf_ge_50 (i : Cents) (s : Bool) (aT ve ae p : Nat) (h : pfCumulative i s aT ve ae = some p) :
    500 ≤ p := by
  unfold pfCumulative at h
  split at h
  · split at h <;> simp_all [pfN4]; omega
  · split at h
    · split at h <;> simp_all [pfN3]; omega
    · split at h <;> simp_all [pfFull]; omega

/-- Source: Portaria 424-F/2008 [decreto] art. 12 n.º 6 (vigor 1900-01-01). Selected candidacies are ranked by PF within
two groups: Lisbon region vs the other mainland regions. -/
def rankedBefore (lisbonA : Bool) (pfA : Nat) (lisbonB : Bool) (pfB : Nat) : Bool :=
  lisbonA == lisbonB && decide (pfB < pfA)

/-! ## Art. 13 — co-financing rates -/

inductive ExpenseKind | safety | other | motor
  deriving DecidableEq, Repr

/-- Source: Portaria 424-F/2008 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Small vessel for the rates: under 12 m and
not using towed gear. -/
def art13Small (v : Vessel) : Bool := decide (v.lengthCm < 1200) && !v.usesTowed

/-- Source: Portaria 424-F/2008 [decreto] art. 13 n.os 2 e 3 (vigor 1900-01-01). Rate (milli-percent): safety 60 % and
other 50 % for small vessels, 40 % otherwise; engine 40 % for small vessels, 20 % otherwise. -/
def rate (v : Vessel) : ExpenseKind → Rate
  | .safety => if art13Small v then 60000 else 40000
  | .other => if art13Small v then 50000 else 40000
  | .motor => if art13Small v then 40000 else 20000

/-- Source: Portaria 424-F/2008 [decreto] art. 13 n.os 1 e 3 b) (vigor 1900-01-01). Non-repayable grant, unscaled
(cents × milli-percent); engine aid only within art. 7 n.º 1. -/
def support (v : Vessel) (k : ExpenseKind) (amount : Cents) : Int :=
  if k = .motor ∧ motorEligible v = false then 0 else scaled amount (rate v k)

theorem small_vessel_motor_eligible (v : Vessel) (h : art13Small v = true) : motorEligible v = true := by
  simp [art13Small, motorEligible] at *; omega

/-- Under 12 m, authorised for towed gear but not using it: 40 % engine rate, yet the 20 % power cut applies. -/
theorem authorised_not_using_mismatch :
    let v : Vessel := ⟨1000, true, false, false, false, false, false⟩
    rate v .motor = 40000 ∧ newPowerOk v 100 100 = false := by decide

/-! ## Art. 14 — applications -/

/-- Source: Portaria 424-F/2008 [decreto] art. 14 n.º 2 (vigor 2014-05-23). The promoter must answer a request within 10
days unless another period is fixed; without answer the file is archived. -/
def archived (requestDay : Date) (fixedDays : Option Nat) (answeredOn : Option Date) (today : Date) : Bool :=
  let limit := requestDay.addDays (fixedDays.getD 10)
  match answeredOn with
  | some a => decide (limit < a) && decide (limit < today)
  | none => decide (limit < today)

/-- Source: Portaria 424-F/2008 [decreto] art. 14 n.os 1 e 3 (vigor 2014-05-23). Applications may be filed at any time
up to the closing date: 31-12-2013 unless the Gestor fixes another. -/
def applicationOpen (gestorDate : Option Date) (filed : Date) : Bool :=
  decide (filed ≤ gestorDate.getD ⟨2013, 12, 31⟩)

/-! ## Art. 15 — decision -/

inductive Decider | gestor | minister
  deriving DecidableEq, Repr

/-- Source: Portaria 424-F/2008 [decreto] art. 15 n.º 1 (vigor 2013-10-22). Gestor below 2 500 000 € of eligible
expense, the member of Government for fisheries otherwise. -/
def decider (eligible : Cents) : Decider := if eligible < 250000000 then .gestor else .minister

/-- Source: Portaria 424-F/2008 [decreto] art. 15 n.º 2 (vigor 2013-10-22). Decision within 50 days from entry of the
complete file, plus the days suspended by requests. -/
def decisionDeadline (completeEntry : Date) (suspendedDays : Nat) : Date :=
  completeEntry.addDays (50 + suspendedDays)

/-- Source: Portaria 424-F/2008 [decreto] art. 15 n.os 3 e 4 (vigor 2013-10-22). IFAP notifies within 10 days of
knowing the decision, and executes the signed contract within 10 days of receiving it. -/
def ifapDeadlines (knowsDecision receivesSigned : Date) : Date × Date :=
  (knowsDecision.addDays 10, receivesSigned.addDays 10)

/-! ## Art. 16 — payments -/

/-- Source: Portaria 424-F/2008 [decreto] art. 16 n.os 2, 3 e 4 (vigor 2013-10-22). Whether a payment bringing the
cumulative paid aid to `paidAfter` is allowed, given realised eligible investment `realised` of `eligible`, total aid
`aid`, and whether it is the last instalment. In the art. 8 group case n.os 2 and 3 do not apply and engine expenses
are paid only after all group reductions are confirmed. -/
def paymentOk (eligible realised aid paidBefore paidAfter : Cents) (last group allConfirmed : Bool) : Bool :=
  if group then allConfirmed && decide (paidAfter ≤ aid)
  else
    decide (100 * realised ≥ 5 * eligible) &&
    decide (paidAfter * eligible ≤ aid * realised) &&
    (if last then decide (10 * (paidAfter - paidBefore) ≥ aid) else decide (10 * (aid - paidAfter) ≥ aid))

/-! ## Art. 17 — advances -/

/-- Source: Portaria 424-F/2008 [decreto] art. 17 n.º 1 (vigor 2013-10-22). Advance of at most 50 % of the aid. -/
def advanceOk (aid advance : Cents) : Bool := decide (0 ≤ advance) && decide (2 * advance ≤ aid)

/-- Source: Portaria 424-F/2008 [decreto] art. 17 n.os 3 e 4 (vigor 2013-10-22). Six months after the advance to prove 50 %
execution; after that, a penalty; from 30 days after that deadline, return of the advance may be demanded. -/
def executionDeadline (advanceDate : Date) : Date := Law.Prazos.addMonths advanceDate 6
def recoveryFrom (advanceDate : Date) : Date := (executionDeadline advanceDate).addDays 30

inductive AdvanceStatus | ok | penalty | recoverable
  deriving DecidableEq, Repr

/-- Source: Portaria 424-F/2008 [decreto] art. 17 n.os 3 e 4 (vigor 2013-10-22). Status on `today` given the date
(if any) 50 % of the eligible investment was proved. -/
def advanceStatus (advanceDate today : Date) (proved50On : Option Date) : AdvanceStatus :=
  let late (t : Date) := decide (executionDeadline advanceDate < t)
  let breached := match proved50On with
    | some p => late p && late today
    | none => late today
  if !breached then .ok
  else if decide (recoveryFrom advanceDate < today) && (proved50On.isNone || match proved50On with
      | some p => decide (today < p) | none => true) then .recoverable
  else .penalty

/-- Source: Portaria 424-F/2008 [decreto] art. 17 n.º 4 a) (vigor 2013-10-22). Penalty = legal interest on the advance,
unscaled (cents × milli-percent × days; divide by 100000 · 365). -/
def penaltyScaled (advance : Cents) (legalRate : Rate) (days : Nat) : Int := advance * legalRate * days

/-- Source: Portaria 424-F/2008 [decreto] art. 17 n.º 7 (vigor 2013-10-22). Advance plus art. 16 payments never exceed
the total aid. -/
def capOk (aid advance paid : Cents) : Bool := decide (advance + paid ≤ aid)

/-- At full execution proportional payment reaches the whole aid, so any outstanding advance breaks the cap of n.º 7
unless it is offset. -/
theorem advance_must_be_offset (aid adv : Cents) (h : 0 < adv) : capOk aid adv aid = false := by
  unfold capOk; unfold Cents at *; simp; omega

/-! ## Art. 18 — financial corrections -/

/-- Days in the five years after `t`. -/
def fiveYearDays (t : Date) : Nat := (fiveYearsAfter t).toDays - t.toDays

/-- Source: Portaria 424-F/2008 [decreto] art. 18 n.º 1 (vigor 2013-10-22). If the vessel had modernisation aid less
than five years before, the ceiling is reduced pro rata temporis between the last paid invoice of that project and
the application to PROMAR. -/
def reducedCeiling (ceiling : Cents) (lastInvoice application : Date) : Cents :=
  if application < fiveYearsAfter lastInvoice then
    ceiling * ((application.toDays - lastInvoice.toDays : Nat) : Int) / (fiveYearDays lastInvoice : Int)
  else ceiling

/-- Source: Portaria 424-F/2008 [decreto] art. 18 n.º 2 (vigor 2013-10-22). Refund pro rata temporis when the vessel is
deregistered within five years of the last paid invoice, unless force majeure and no duty to insure. -/
def refund (aid : Cents) (lastInvoice cancelled : Date) (forceMajeure obligedToInsure : Bool) : Cents :=
  if cancelled < fiveYearsAfter lastInvoice ∧ ¬(forceMajeure = true ∧ obligedToInsure = false) then
    aid * (((fiveYearsAfter lastInvoice).toDays - cancelled.toDays : Nat) : Int) / (fiveYearDays lastInvoice : Int)
  else 0

/-! ## Art. 19 — beneficiaries' obligations -/

/-- Source: Portaria 424-F/2008 [decreto] art. 19 n.º 1 f) (vigor 2013-10-22). Hull insurance (with dry dock cover) of at
least the public aid, except for local-fishing vessels. -/
def mustInsure (v : Vessel) : Bool := !v.localFishing

def insuranceOk (v : Vessel) (aid insured : Cents) : Bool := !mustInsure v || decide (aid ≤ insured)

/-- Under art. 19 f), the force-majeure exemption of art. 18 n.º 2 can only help local-fishing vessels. -/
theorem refund_exempt_only_local (v : Vessel) (aid : Cents) (li c : Date) (fm : Bool)
    (hin : c < fiveYearsAfter li) (hz : refund aid li c fm (mustInsure v) = 0)
    (hpos : 0 < aid * (((fiveYearsAfter li).toDays - c.toDays : Nat) : Int) / (fiveYearDays li : Int)) :
    v.localFishing = true := by
  unfold refund at hz
  cases hl : v.localFishing <;> simp_all [mustInsure]

/-- Source: Portaria 424-F/2008 [decreto] art. 19 n.º 1 a) e n.º 2 (vigor 2013-10-22). Start within 180 days and finish
within 18 months of receiving the executed contract; both may be extended if justified and not imputable to the
promoter (the extension is an input). -/
def executionOk (received started finished : Date) (justified notImputable : Bool) (extensionDays : Nat) : Bool :=
  let ext := if justified && notImputable then extensionDays else 0
  decide (started ≤ received.addDays (180 + ext)) &&
  decide (finished ≤ (Law.Prazos.addMonths received 18).addDays ext)

/-- Source: Portaria 424-F/2008 [decreto] art. 19 n.º 1 g) (vigor 2013-10-22). Balanced financial situation (anexo IV,
an input) must be proved, except where art. 12 waives the economic-financial appraisal. -/
def financialSituationOk (investment : Cents) (safetyOnly balanced : Bool) : Bool :=
  veWaived investment safetyOnly || balanced

end Law.Acts.Portaria_424_F_2008.P007
