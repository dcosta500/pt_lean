import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1951: DL 113/2021, DL 122/2021, DL 119/2026, DR 6/2019, Lei 14/1987, Lei 114/1997, Lei 79/1998

## Articles formalized
* DL 113/2021 art. 32 (local mental-health integration concluded by the end of 2025).
* DL 122/2021 art. 5 (deputy coordinator of the Gabinete Nacional SIRENE: GNR/PSP/PJ origin, three-year renewable
  commission, substitution of the coordinator), art. 19 (15-day cessation, 10-day opposition, 30-day revision).
* DL 119/2026 art. 4 (250/150-hour annual thresholds, ten-step 48-hour block table, pro-rata last block),
  art. 5 (majoração: +20 % table and its conditions), art. 8 (120 % compensation, quarterly check, carry-over except
  in the 4.º trimestre).
* DR 6/2019 art. 6 (validity of non-conforming signs, replacement by 2030-01-01, ban on new non-conforming signs from
  2020-04-01, exception for signs acquired before entry into force), art. 9 (entry into force 180 days after
  publication).
* Lei 14/1987 art. 7 (60-day notice), art. 9-A (declaration of non-national candidates, five working days, acceptance
  by default, later ineligibility and loss of mandate), art. 12 n.º 3-4 (15th day, 9 h; five voting members with
  casting vote), art. 14-A / 14-B (penalty frames), art. 14-D (five working days), art. 17 (five-year conservation).
* Lei 114/1997 art. 2 (12 500$00 threshold, 10 working days, two-year ban and BdP exception, penalty frames, six-year
  interdiction, one-month edital, coima frames and raised minima), art. 3 (30 consecutive days, legal rate + 10 p.p.,
  complaint and PGR authorisation), art. 4 (one-year civil action window, 15-day request), art. 6 (90 days).
* Lei 79/1998 art. 9 (31 October), art. 14 (15 December, five days after distribution), art. 15 (prior-year budget,
  duodécimos, 90-day new proposal, 45-day vote), art. 24 (quarterly accounts +90 days, Conta by 30 June, approval by
  31 December), art. 30 (Assembly account by 30 April).

## Modelling choices and readings
* Dates use `Law.Date`; day periods are calendar days (`Date.addDays`); "N anos/meses" use `addMonths` (same day
  number, clamped to month end). Working days skip Saturday/Sunday and an input holiday predicate `hol`.
* Lei 114/1997 art. 4 n.ºs 1 and 2: the end of the period to sue passes from a Sunday, a holiday or
  the judicial holidays (Código Civil, arts. 279 e) and 296). The other reading: the application may
  be filed during the judicial holidays, so they are not equated to Sundays. The judicial holidays
  are those of today's calendar (Lei 62/2013, art. 28), in every year.
* Lei 114/1997 art. 4 n.º 4: the 15 days run in a criminal case at trial, so they are a procedural
  period (Código de Processo Penal, art. 104 n.º 1, and Lei 41/2013, art. 138), suspended during the
  judicial holidays. The other reading applies Código Civil, art. 279, by which they run through
  them and only the end passes.
* Money: DL 119/2026 amounts in cents × milli-percent × 48 (exact: the pro-rata block is `rem/48` of a block, and the
  statute does not say how to round). Lei 114/1997 amounts are kept in escudos (`Nat`), as in the text.
* DL 119/2026 art. 4 n.º 3: blocks are counted only over the hours above the n.º 2 threshold ("quando excedidos os
  limites"). Block index is 0-based (`k = 0` is the 1.º bloco; `k ≥ 9` is the 10.º "e seguintes").
  Art. 5 applies per block, so the majoração is a per-block flag function.
* DL 119/2026 art. 5 n.º 3 grants the majoração for a last block that was not performed; the text does not say on
  which hours the majorated percentage is then paid, so only the entitlement (`majoracaoDue`) is modelled.
* DL 119/2026 art. 8 n.º 1: "compensada em 120 %" read as: reduction in prestadores fees ≥ 1,2 × incentive spending.
* Entry-into-force dates of DL 122/2021 and Lei 114/1997 are not in this batch: parameters. The start of the 10-day
  opposition period (DL 122/2021 art. 19 n.º 2-3) is not stated: parameter.
* Lei 14/1987 art. 7 "com a antecedência de 60 dias": two readings, exact (60 days) and minimum (≥ 60 days);
  `exact_implies_minimum`.
* Lei 114/1997 art. 2 n.º 13: "valor elevado" is defined by Código Penal art. 202 a), which is outside the batch, so
  the threshold is a parameter. Art. 2 n.º 12 gives no maximum for the basic multa: `none`.
* DR 6/2019 art. 6 n.º 3 ("Sem prejuízo do disposto no número anterior ... podem utilizar") is read as an exception
  to n.º 2, since n.º 3 extends to the n.º 1 deadline of 2030.

## Findings
None.

## Notes
* DR 6/2019: the n.º 2 ban date 2020-04-01 is earlier than the decree's own entry into force under art. 9
  (2020-04-19, `ban_date_before_entry_into_force`). With n.º 3 read as an exception, every sign acquired before entry
  into force is exempt, so the 2020-04-01 date has no operative effect: moving it to the entry-into-force date
  changes no outcome (`ban_date_inoperative`). A drafting slip, not a finding.
* DL 119/2026 art. 5: the majorated table is exactly 1,2 × the art. 4 table for every block (`majorated_is_120pct`);
  both tables strictly increase up to the 10.º bloco (`baseRate_strictMono`).
* DL 119/2026 art. 8 n.º 3: a 4.º trimestre shortfall has no carry-over (`no_carry_after_q4`); the compensation duty
  is closed within the year. Read as deliberate (annual horizon), so a note.
* Lei 79/1998: art. 9 (31 Oct) to art. 14 (15 Dec) is 45 days, the same 45 days art. 15 n.º 6 gives for a new
  proposal (`ordinary_window_45_days`).
* DL 113/2021 art. 32 deadline has passed at the DB snapshot (`integration_deadline_passed`).

## Left out
DL 122/2021 art. 5 n.º 1-2 (designation by reference and list of competences); Lei 14/1987 art. 12 n.º 1-2, 5-6
(competence of assemblies, references to other electoral laws), art. 14-D n.º 2-3 (collaboration and data
minimisation, judgment); Lei 114/1997 art. 2 n.º 1-2, 8-10, 19-20, 24 and art. 3 n.º 2, 5-6 (qualitative content of
the authorised decree); Lei 79/1998 art. 9 n.º 2-3, art. 14 n.º 3, art. 15 n.º 2, 4, 7, art. 24 n.º 4, art. 30 n.º 1
(priorities, form, hearings, references to art. 20).
-/

namespace Law.Acts.Varios.P1951

open Law
open Law.Prazos (ateFimEmJuizo calendario cpcEnd)

/-! ## Calendar helpers -/

/-- Add `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Monday–Friday and not a holiday (`hol` is an input). -/
def isWorkingDay (hol : Date → Bool) (t : Date) : Bool := Date.weekday t < 5 && !hol t

/-- First working day strictly after `t` (search bounded at 31 days). -/
def nextWorkingDay (hol : Date → Bool) (t : Date) : Date :=
  let rec go : Nat → Nat → Date
    | 0, k => Date.addDays t k
    | fuel + 1, k => if isWorkingDay hol (Date.addDays t k) then Date.addDays t k else go fuel (k + 1)
  go 31 1

/-- The `k`-th working day after `t`. -/
def addWorkingDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextWorkingDay hol (addWorkingDays hol t k)

/-! ## DL 113/2021 art. 32 -/

/-- Source: DL 113/2021 [corpo] art. 32 (vigor 1900-01-01). Integration of local mental-health care must be concluded
"até ao final de 2025". -/
def integrationDeadline : Date := ⟨2025, 12, 31⟩

/-- Source: DL 113/2021 [corpo] art. 32 (vigor 1900-01-01). Integration concluded on `d` is on time. -/
def integrationOnTime (d : Date) : Bool := decide (d ≤ integrationDeadline)

theorem integration_deadline_passed : integrationDeadline < snapshot := by decide

/-! ## DL 122/2021 art. 5 and art. 19 -/

inductive Force | GNR | PSP | PJ | other
  deriving DecidableEq, Repr

/-- Source: DL 122/2021 [corpo] art. 5 n.º 3 (vigor 2023-10-29). The deputy coordinator is chosen from GNR, PSP or
PJ elements, on proposal of their heads, appointed by despacho of the Secretário-Geral do SSI. -/
def deputyEligible (f : Force) (proposedByHead appointedBySG : Bool) : Bool :=
  (f == .GNR || f == .PSP || f == .PJ) && proposedByHead && appointedBySG

/-- Source: DL 122/2021 [corpo] art. 5 n.º 3 (vigor 2023-10-29). Commission of service of three years, renewable:
end of the current term started on `start`. -/
def deputyTermEnd (start : Date) : Date := addMonths start 36

/-- Source: DL 122/2021 [corpo] art. 5 n.º 4 (vigor 2023-10-29). The deputy replaces the coordinator in absences and
impediments, in matters of the Gabinete. -/
def deputyActsAsCoordinator (coordinatorAbsentOrImpeded gabineteMatter : Bool) : Bool :=
  coordinatorAbsentOrImpeded && gabineteMatter

theorem deputy_only_from_three_forces (p a : Bool) : deputyEligible .other p a = false := by
  cases p <;> cases a <;> rfl

/-- Source: DL 122/2021 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Current coordinators' commissions cease within 15
days after the entry into force (`eif`, a parameter). -/
def cessationDeadline (eif : Date) : Date := Date.addDays eif 15

/-- Source: DL 122/2021 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Also n.º 3 (vigor 1900-01-01). Elements in
functions at entry into force transit to the art. 9 commission of service by despacho of the SG SSI, unless the
person or the head of their entity expressly opposes within 10 days of `start` (start not stated: parameter). -/
def transits (despacho : Bool) (start : Date) (opposition : Option Date) : Bool :=
  despacho &&
    match opposition with
    | none => true
    | some d => decide (Date.addDays start 10 < d)

/-- Source: DL 122/2021 [corpo] art. 19 n.º 4 (vigor 1900-01-01). Art. 17 applies only once the internal regulation
is revised; revision due within at most 30 days of entry into force. -/
def art17Applies (regulationRevised : Bool) : Bool := regulationRevised

/-- Source: DL 122/2021 [corpo] art. 19 n.º 4 (vigor 1900-01-01). Deadline for revising the internal regulation. -/
def revisionDeadline (eif : Date) : Date := Date.addDays eif 30

/-- A timely opposition blocks the transition. -/
theorem timely_opposition_blocks (start d : Date) (h : d ≤ Date.addDays start 10) :
    transits true start (some d) = false := by
  simp only [transits, Bool.true_and, decide_eq_false_iff_not]
  intro h'
  exact absurd h (Nat.not_le.mpr h')

/-! ## DL 119/2026 art. 4, 5 and 8 -/

/-- Source: DL 119/2026 [corpo] art. 4 n.º 2 (vigor 2026-08-18). Annual supplementary-work threshold: 250 h for
doctors in the regime of DL 103/2023 art. 13 n.º 1 c), 150 h otherwise. -/
def annualThreshold (regime13_1c : Bool) : Nat := if regime13_1c then 250 else 150

/-- Source: DL 119/2026 [corpo] art. 4 n.º 3 (vigor 2026-08-18). Percentage of monthly base pay per 48-hour block
(milli-percent), 0-based: `k = 0` is the 1.º bloco, `k ≥ 9` is the 10.º bloco e seguintes. -/
def baseRate (k : Nat) : Rate :=
  if 9 ≤ k then 85500 else
  match k with
  | 0 => 45000 | 1 => 47500 | 2 => 50000 | 3 => 52500 | 4 => 56000
  | 5 => 59500 | 6 => 63000 | 7 => 68000 | _ => 75500

/-- Source: DL 119/2026 [corpo] art. 5 n.º 1 (vigor 2026-08-18). Majorated percentage per block (milli-percent). -/
def majRate (k : Nat) : Rate :=
  if 9 ≤ k then 102600 else
  match k with
  | 0 => 54000 | 1 => 57000 | 2 => 60000 | 3 => 63000 | 4 => 67200
  | 5 => 71400 | 6 => 75600 | 7 => 81600 | _ => 90600

/-- Source: DL 119/2026 [corpo] art. 5 n.º 1 (vigor 2026-08-18). Also n.º 2-3 (vigor 2026-08-18). The majoração is
due if the doctor did ≥ 48 weekend hours in the eight-week reference period and made themselves available for a new
block, and either performed it with authorisation (n.º 2) or, for the last block of the year, it was not needed for
service reasons and the availability was previously registered and accepted (n.º 3). -/
structure MajInputs where
  weekendHours8w : Nat
  availableNewBlock : Bool
  hoursDone : Bool
  authorised : Bool
  lastBlockOfYear : Bool
  notNeededForService : Bool
  availabilityRegisteredAccepted : Bool

/-- Source: DL 119/2026 [corpo] art. 5 n.º 1 (vigor 2026-08-18). Also n.º 2-3. Entitlement to the majoração. -/
def majoracaoDue (i : MajInputs) : Bool :=
  decide (48 ≤ i.weekendHours8w) && i.availableNewBlock &&
    ((i.hoursDone && i.authorised) ||
     (i.lastBlockOfYear && i.notNeededForService && i.availabilityRegisteredAccepted))

/-- Source: DL 119/2026 [corpo] art. 4 n.º 3 (vigor 2026-08-18). Also art. 5 n.º 1. Rate of block `k`, majorated when
`maj k` holds. -/
def blockRate (maj : Nat → Bool) (k : Nat) : Rate := if maj k then majRate k else baseRate k

/-- Pay of the first `n` full blocks, in cents × milli-percent × 48. -/
def fullBlocksPay (base : Cents) (maj : Nat → Bool) : Nat → Int
  | 0 => 0
  | n + 1 => fullBlocksPay base maj n + base * blockRate maj n * 48

/-- Source: DL 119/2026 [corpo] art. 4 n.º 1-4 (vigor 2026-08-18). Incentive for `hours` of urgency work beyond the
normal period in the year, monthly base pay `base` (cents). Only hours above the threshold count; full 48-hour
blocks are paid at the block rate; the incomplete last block is paid pro rata only if it was duly authorised and the
shortfall is not imputable to the doctor (n.º 4). Not cumulative with DL 62/79 (n.º 6): `underDL62_79` gives 0.
Result in cents × milli-percent × 48 (divide by 4 800 000 for cents). -/
def incentive (base : Cents) (regime13_1c : Bool) (maj : Nat → Bool) (hours : Nat)
    (lastBlockAuthorisedNotImputable underDL62_79 : Bool) : Int :=
  if underDL62_79 then 0 else
  let excess := hours - annualThreshold regime13_1c
  let full := excess / 48
  let rem := excess % 48
  fullBlocksPay base maj full +
    (if lastBlockAuthorisedNotImputable then base * blockRate maj full * rem else 0)

theorem majorated_is_120pct : ∀ k, majRate k * 100 = baseRate k * 120 := by
  intro k
  by_cases h : 9 ≤ k
  · simp [majRate, baseRate, h]
  · have hk : k < 9 := by omega
    have key : ∀ j, j < 9 → majRate j * 100 = baseRate j * 120 := by decide
    exact key k hk

theorem baseRate_strictMono : ∀ k, k < 9 → baseRate k < baseRate (k + 1) := by decide

theorem baseRate_pos (k : Nat) : 0 < baseRate k := by
  by_cases h : 9 ≤ k
  · simp [baseRate, h]
  · have key : ∀ j, j < 9 → 0 < baseRate j := by decide
    exact key k (by omega)

/-- Up to the annual threshold there is no incentive at all. -/
theorem no_incentive_up_to_threshold (base : Cents) (r : Bool) (maj : Nat → Bool) (hours : Nat) (p d : Bool)
    (h : hours ≤ annualThreshold r) : incentive base r maj hours p d = 0 := by
  have : hours - annualThreshold r = 0 := by omega
  cases d <;> simp [incentive, this, fullBlocksPay]

/-- With positive pay and no majoração, every extra full block adds a positive amount. -/
theorem fullBlocksPay_strict (base : Cents) (hb : 0 < base) (n : Nat) :
    fullBlocksPay base (fun _ => false) n < fullBlocksPay base (fun _ => false) (n + 1) := by
  simp only [fullBlocksPay, blockRate]
  have := baseRate_pos n
  have : 0 < base * baseRate n := Int.mul_pos hb this
  simp only [Bool.false_eq_true, ↓reduceIte]
  unfold Cents Rate at *
  omega

/-- Source: DL 119/2026 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Spending on the incentives must be offset at 120 %
by a reduction in fees paid to doctors who are service providers. -/
def compensated (incentiveSpend feeReduction : Cents) : Bool :=
  decide (incentiveSpend * 120 ≤ feeReduction * 100)

/-- Source: DL 119/2026 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Shortfall still to offset, in cents/100. -/
def shortfall (incentiveSpend feeReduction : Cents) : Int :=
  max 0 (incentiveSpend * 120 - feeReduction * 100)

/-- Source: DL 119/2026 [corpo] art. 8 n.º 2-3 (vigor 1900-01-01). Checked quarterly; a shortfall in quarter `q` is
compensated in the next quarter of the year, except in the 4.º trimestre. -/
def carryQuarter (q : Nat) : Option Nat := if 1 ≤ q ∧ q ≤ 3 then some (q + 1) else none

theorem no_carry_after_q4 : carryQuarter 4 = none := by decide

theorem compensated_iff_no_shortfall (s r : Cents) : compensated s r = true ↔ shortfall s r = 0 := by
  simp only [compensated, shortfall, decide_eq_true_eq]
  unfold Cents at *
  omega

/-! ## DR 6/2019 art. 6 and art. 9 -/

/-- Source: DR 6/2019 [decreto] art. 9 (vigor 1900-01-01). Publication date (DB header: DR n.º 203/2019,
2019-10-22). -/
def dr6Publication : Date := ⟨2019, 10, 22⟩

/-- Source: DR 6/2019 [decreto] art. 9 (vigor 1900-01-01). Entry into force 180 days after publication. -/
def dr6EntryIntoForce : Date := Date.addDays dr6Publication 180

theorem dr6_entry_into_force : dr6EntryIntoForce = ⟨2020, 4, 19⟩ := by decide +kernel

/-- Source: DR 6/2019 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Replacement deadline for non-conforming signs. -/
def replacementDeadline : Date := ⟨2030, 1, 1⟩

/-- Source: DR 6/2019 [decreto] art. 6 n.º 1 (vigor 1900-01-01). A non-conforming sign stays valid until replaced. -/
def oldSignValid (replaced : Bool) : Bool := !replaced

/-- Source: DR 6/2019 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Replacement is overdue after 2030-01-01. -/
def replacementOverdue (replaced : Bool) (d : Date) : Bool := !replaced && decide (replacementDeadline < d)

/-- Source: DR 6/2019 [decreto] art. 6 n.º 2 (vigor 1900-01-01). From this date new non-conforming signs may not be
placed. -/
def newSignBanStart : Date := ⟨2020, 4, 1⟩

/-- Source: DR 6/2019 [decreto] art. 6 n.º 2-3 (vigor 1900-01-01). May a non-conforming sign acquired on `acq` be
placed on `d`? Before the ban date, yes; afterwards only if acquired before entry into force (n.º 3), up to the n.º 1
deadline. `banStart` is a parameter so the stated date can be compared with entry into force. -/
def mayPlaceNonConforming (banStart d acq : Date) : Bool :=
  decide (d < banStart) || (decide (acq < dr6EntryIntoForce) && decide (d ≤ replacementDeadline))

theorem ban_date_before_entry_into_force : newSignBanStart < dr6EntryIntoForce := by decide

/-- The ban date of n.º 2 has no operative effect: replacing it by the entry-into-force date changes nothing for any
sign placed after its acquisition and by the n.º 1 deadline. -/
theorem ban_date_inoperative (d acq : Date) (h1 : acq ≤ d) (h2 : d ≤ replacementDeadline) :
    mayPlaceNonConforming newSignBanStart d acq = mayPlaceNonConforming dr6EntryIntoForce d acq := by
  rw [dr6_entry_into_force] at *
  simp only [mayPlaceNonConforming, dr6_entry_into_force, h2, decide_true, Bool.and_true]
  have e : ∀ x : Date, x < (⟨2020, 4, 19⟩ : Date) ↔ x.key < 20200419 := fun _ => Iff.rfl
  have e2 : ∀ x : Date, x < newSignBanStart ↔ x.key < 20200401 := fun _ => Iff.rfl
  have h1' : acq.key ≤ d.key := h1
  by_cases a : acq.key < 20200419 <;> by_cases b : d.key < 20200401 <;> by_cases c : d.key < 20200419 <;>
    simp [e, e2, a, b, c] <;> omega

/-! ## Lei 14/1987 (European Parliament elections) -/

/-- Source: Lei 14/1987 [corpo] art. 7 (vigor 1900-01-01). Election marked on `marking` for `election`, exact reading
of "com a antecedência de 60 dias". -/
def noticeExact (marking election : Date) : Bool := Date.addDays marking 60 == election

/-- Source: Lei 14/1987 [corpo] art. 7 (vigor 1900-01-01). Minimum reading: at least 60 days in advance. -/
def noticeMinimum (marking election : Date) : Bool := decide (Date.addDays marking 60 ≤ election)

theorem exact_implies_minimum (m e : Date) (h : noticeExact m e = true) : noticeMinimum m e = true := by
  simp only [noticeExact, beq_iff_eq] at h
  simp only [noticeMinimum, h, decide_eq_true_eq]
  exact Nat.le_refl _

/-- Source: Lei 14/1987 [corpo] art. 9-A n.º 1 (vigor 2014-02-08). The non-national candidate's formal declaration:
a), b) and d) always; c) only when the origin state has electoral rolls. -/
structure Declaration where
  identityAndAddresses : Bool
  notCandidateElsewhere : Bool
  rollsExistInOrigin : Bool
  rollRegistration : Bool
  notDeprivedOfRight : Bool

/-- Source: Lei 14/1987 [corpo] art. 9-A n.º 1 (vigor 2014-02-08). Declaration complete. -/
def declarationComplete (x : Declaration) : Bool :=
  x.identityAndAddresses && x.notCandidateElsewhere && (!x.rollsExistInOrigin || x.rollRegistration) &&
    x.notDeprivedOfRight

/-- Source: Lei 14/1987 [corpo] art. 9-A n.º 3 (vigor 2014-02-08). Information sought within five working days of the
SGMAI transmission on `t`. -/
def infoTarget (hol : Date → Bool) (t : Date) : Date := addWorkingDays hol t 5

inductive CandStatus | accepted | ineligible | mandateLost
  deriving DecidableEq, Repr

/-- Source: Lei 14/1987 [corpo] art. 9-A n.º 5-7 (vigor 2014-02-08). `deprived` is the origin-state information on
alínea d) (`none` = not received). Without information by the end of the rejection period, the candidacy is accepted
(n.º 5); once deprivation is known the candidate is ineligible (n.º 6) or, if already elected or in office, loses the
mandate (n.º 7). Replacement follows (n.º 8). -/
def candStatus (deprived : Option Bool) (electedOrInOffice : Bool) : CandStatus :=
  match deprived with
  | some true => if electedOrInOffice then .mandateLost else .ineligible
  | _ => .accepted

/-- Acceptance for lack of information (n.º 5) is not final: later information overturns it. -/
theorem default_acceptance_revocable :
    candStatus none false = .accepted ∧ candStatus (some true) false = .ineligible ∧
    candStatus (some true) true = .mandateLost := by decide

/-- Source: Lei 14/1987 [corpo] art. 12 n.º 3 (vigor 1900-01-01). The general counting assembly starts at 9 h on the
15th day after the election. -/
def generalAssemblyStart (election : Date) : Date := Date.addDays election 15

/-- Source: Lei 14/1987 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Start hour. -/
def generalAssemblyHour : Nat := 9

/-- Source: Lei 14/1987 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Voting members: president of the TC, two TC judges,
two mathematics teachers (the secretary has no vote). -/
def votingMembers : Nat := 1 + 2 + 2

/-- Source: Lei 14/1987 [corpo] art. 12 n.º 4 a) (vigor 1900-01-01). Decision with the president's casting vote. -/
def assemblyDecides (yes no : Nat) (presidentYes : Bool) : Bool :=
  if yes > no then true else if no > yes then false else presidentYes

theorem full_attendance_no_tie (yes no : Nat) (h : yes + no = votingMembers) : yes ≠ no := by
  simp [votingMembers] at h; omega

/-- A penalty frame: maximum prison (months) and maximum fine (days). -/
structure Frame where
  prisonMaxMonths : Nat
  fineMaxDays : Option Nat
  deriving DecidableEq, Repr

/-- Source: Lei 14/1987 [corpo] art. 14-A n.º 1 (vigor 1994-03-10). Multiple candidacy: prison up to 2 years and fine
up to 100 days. -/
def multipleCandidacy : Frame := ⟨24, some 100⟩

/-- Source: Lei 14/1987 [corpo] art. 14-A n.º 2 (vigor 1994-03-10). Optional accessory penalty: ineligibility at the
immediately following EP elections, if the court so determines. -/
def ineligibleNextEP (courtImposes : Bool) : Bool := courtImposes

/-- Source: Lei 14/1987 [corpo] art. 14-B (vigor 1994-03-10). Multiple voting: prison up to 1 year and fine up to 50
days. -/
def multipleVoting : Frame := ⟨12, some 50⟩

theorem voting_frame_half_of_candidacy :
    multipleVoting.prisonMaxMonths * 2 = multipleCandidacy.prisonMaxMonths ∧
    multipleVoting.fineMaxDays.map (· * 2) = multipleCandidacy.fineMaxDays := by decide

/-- Source: Lei 14/1987 [corpo] art. 14-D n.º 1 b) (vigor 2014-02-08). SGMAI transmits information within five working
days of receiving the request. -/
def sgmaiReplyDeadline (hol : Date → Bool) (received : Date) : Date := addWorkingDays hol received 5

/-- Source: Lei 14/1987 [corpo] art. 17 (vigor 1900-01-01). Candidacy documents kept by the TC for five years from
the proclamation of results. -/
def conservationEnd (proclamation : Date) : Date := addMonths proclamation 60

/-! ## Lei 114/1997 (legislative authorisation on cheques; amounts in escudos) -/

/-- Source: Lei 114/1997 [corpo] art. 2 n.º 6 d) (vigor 1997-11-25). Also n.º 7 and n.º 11 a). Cheque threshold
12 500$00. -/
def chequeThreshold : Nat := 12500

/-- Source: Lei 114/1997 [corpo] art. 2 n.º 7 (vigor 1997-11-25). Refusal to pay a cheque not above 12 500$00 must be
justified (e.g. serious signs of forgery, theft, breach of trust). -/
def refusalMustBeJustified (value : Nat) : Bool := decide (value ≤ chequeThreshold)

/-- Source: Lei 114/1997 [corpo] art. 2 n.º 11 a) (vigor 1997-11-25). Also n.º 14. Crime of issuing a cheque without
funds: amount above 12 500$00, not fully paid for lack of funds or irregular drawing, causing loss, and not
post-dated (n.º 14). -/
def chequeCrime (value : Nat) (notPaidForLackOfFunds causesLoss postDated : Bool) : Bool :=
  decide (chequeThreshold < value) && notPaidForLackOfFunds && causesLoss && !postDated

/-- The guaranteed-payment zone (n.º 6 d), 7) and the crime zone (n.º 11 a)) never overlap. -/
theorem threshold_disjoint (v : Nat) (a b p : Bool) (h : refusalMustBeJustified v = true) :
    chequeCrime v a b p = false := by
  simp only [refusalMustBeJustified, decide_eq_true_eq] at h
  simp only [chequeCrime, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  left; left; left; omega

/-- Source: Lei 114/1997 [corpo] art. 2 n.º 12 (vigor 1997-11-25). Also n.º 13. Penalty frame: prison up to 3 years
or fine; if "valor elevado" (above the Código Penal art. 202 a) value, a parameter), prison up to 5 years or fine up
to 600 days. -/
def chequePenalty (value valorElevado : Nat) : Frame :=
  if valorElevado < value then ⟨60, some 600⟩ else ⟨36, none⟩

/-- Source: Lei 114/1997 [corpo] art. 2 n.º 3 (vigor 1997-11-25). Unused cheque forms returned within 10 working days
of the rescission decision. -/
def returnFormsDeadline (hol : Date → Bool) (decision : Date) : Date := addWorkingDays hol decision 10

/-- Source: Lei 114/1997 [corpo] art. 2 n.º 4 (vigor 1997-11-25). Also n.º 5. A new cheque convention with the same
entity is barred for two years from the rescission decision, unless the Banco de Portugal authorises it (especially
weighty circumstances and proof of regularisation). -/
def newConventionAllowed (rescission d : Date) (bdpAuthorises weightyCircumstances regularised : Bool) : Bool :=
  decide (addMonths rescission 24 ≤ d) || (bdpAuthorises && weightyCircumstances && regularised)

/-- Source: Lei 114/1997 [corpo] art. 2 n.º 17 (vigor 1997-11-25). Maximum accessory interdiction of cheque use: six
years (months). -/
def interdictionMaxMonths : Nat := 72

/-- Source: Lei 114/1997 [corpo] art. 2 n.º 18 (vigor 1997-11-25). Edital posted for no less than one month from
`posted`. -/
def editalMinEnd (posted : Date) : Date := addMonths posted 1

/-- A coima frame in escudos. -/
structure Coima where
  min : Nat
  max : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 114/1997 [corpo] art. 2 n.º 21 (vigor 1997-11-25). Also n.º 23. Coima frames for credit institutions:
a) duties of n.º 6) and 10): 150 000$00 to 2 500 000$00; b) the listed infractions: 300 000$00 to 5 000 000$00. When
committed by organs of a legal person in office, the minima rise to 400 000/800 000 (dolo) and 200 000/400 000
(negligence; punishable under n.º 22). -/
def coimaFrame (typeB organ negligent : Bool) : Coima :=
  let mx := if typeB then 5000000 else 2500000
  let mnBase := if typeB then 300000 else 150000
  let mnOrgan := if negligent then (if typeB then 400000 else 200000) else (if typeB then 800000 else 400000)
  ⟨if organ then mnOrgan else mnBase, mx⟩

theorem coima_frames_nonempty : ∀ b o n : Bool, (coimaFrame b o n).min < (coimaFrame b o n).max := by decide

theorem organ_minima_raise : ∀ b n : Bool, (coimaFrame b false n).min < (coimaFrame b true n).min := by decide

/-- Source: Lei 114/1997 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Also n.º 3. The drawer is notified to regularise
within 30 consecutive days, by deposit or direct payment of the cheque value plus moratorium interest. -/
def regularisedInTime (notified paid : Date) : Bool := decide (paid ≤ Date.addDays notified 30)

/-- Source: Lei 114/1997 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Interest rate: legal rate + 10 p.p. (milli-percent;
the legal rate is a parameter). -/
def regularisationRate (legalRate : Rate) : Rate := legalRate + 10000

/-- Source: Lei 114/1997 [corpo] art. 3 n.º 4 (vigor 1900-01-01). The crime depends on complaint; withdrawal where the
State is the offended party needs authorisation of the Procurador-Geral da República. -/
def withdrawalEffective (stateOffended pgrAuthorises : Bool) : Bool := !stateOffended || pgrAuthorises

/-- Civil action may be brought within one year of the notification of the archiving / extinction;
time since the complaint does not count against it.
Source: Lei 114/1997 [corpo] art. 4 n.º 1-2 (vigor 1997-11-25). -/
def civilActionInTime (notification filed : Date) : Bool :=
  ateFimEmJuizo (addMonths notification 12) filed

/-- The year ends on 3 August 1999, in the judicial holidays: with today's calendar of them, the
last day is 1 September. -/
example : [⟨1999, 9, 1⟩, ⟨1999, 9, 2⟩].map (civilActionInTime ⟨1998, 8, 3⟩) = [true, false] := by
  decide +kernel

/-- Source: Lei 114/1997 [corpo] art. 4 n.º 4 (vigor 1997-11-25). In a pending trial with a civil claim, the injured
party must request continuation within 15 days of notification, or the proceedings are extinguished.
Counted as a period of the processo civil (Lei 41/2013 [anexo] art. 138). -/
def civilClaimContinues (notification : Date) (request : Option Date) : Bool :=
  match request with
  | none => false
  | some r => decide (r.toDays ≤ cpcEnd calendario false notification.toDays 15)

/-- Notified on 10 July 1998, the 15 days stop from 16 July to 31 August: the last day is 10
September. -/
example : [10, 11].map (fun d => civilClaimContinues ⟨1998, 7, 10⟩ (some ⟨1998, 9, d⟩)) =
    [true, false] := by
  decide +kernel

/-- Source: Lei 114/1997 [corpo] art. 6 (vigor 1900-01-01). The authorisation lasts 90 days from `start` (start not
stated in the article: parameter). -/
def authorisationEnd (start : Date) : Date := Date.addDays start 90

/-! ## Lei 79/1998 (Azores budget framework) -/

/-- Source: Lei 79/1998 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Budget proposal for year `y + 1` due by 31 October
of year `y`. -/
def proposalDeadline (y : Nat) : Date := ⟨y, 10, 31⟩

/-- Source: Lei 79/1998 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Vote by 15 December. -/
def voteDeadline (y : Nat) : Date := ⟨y, 12, 15⟩

/-- Source: Lei 79/1998 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Plenary debate may start only five days after
distribution to deputies (and after the committee opinion). -/
def debateMayStart (distribution d : Date) (committeeOpinion : Bool) : Bool :=
  committeeOpinion && decide (Date.addDays distribution 5 ≤ d)

theorem ordinary_window_45_days (y : Nat) (hy : y = 2026) :
    Date.addDays (proposalDeadline y) 45 = voteDeadline y := by subst hy; decide +kernel

/-- Source: Lei 79/1998 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Also n.º 2. If the budget is not voted or not
approved in time for the start of the year, the prior year's budget (with its execution changes) stays in force. -/
def priorBudgetContinues (votedAndApprovedInTime : Bool) : Bool := !votedAndApprovedInTime

/-- Source: Lei 79/1998 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Duodécimos: by the end of month `m` spending may not
exceed m/12 of the appropriation. -/
def withinDuodecimos (appropriation spentToDate : Cents) (m : Nat) : Bool :=
  decide (spentToDate * 12 ≤ appropriation * m)

inductive NoBudgetCause | rejected | governmentResigned | elections | other
  deriving DecidableEq, Repr

/-- Source: Lei 79/1998 [corpo] art. 15 n.º 5 (vigor 1900-01-01). New proposal within 90 days of: the rejection; the
approval of the new government's programme (resignation, and also the elections case); or the fact that prevented
the vote (other cases). `trigger` is that date for the cause. -/
def newProposalDeadline (trigger : Date) : Date := Date.addDays trigger 90

/-- Source: Lei 79/1998 [corpo] art. 15 n.º 5 (vigor 1900-01-01). Which event starts the 90 days. -/
def triggerEvent : NoBudgetCause → String
  | .rejected => "rejeição"
  | .governmentResigned => "aprovação do programa do novo governo"
  | .elections => "aprovação do Programa do Governo"
  | .other => "facto que determinou a não votação"

/-- Source: Lei 79/1998 [corpo] art. 15 n.º 6 (vigor 1900-01-01). The Assembly votes the new budget within 45 days of
its presentation. -/
def newBudgetVoteDeadline (presented : Date) : Date := Date.addDays presented 45

/-- Within duodécimos, cumulative spending never exceeds the annual appropriation. -/
theorem duodecimos_bounded (a s : Cents) (m : Nat) (hm : m ≤ 12) (ha : 0 ≤ a)
    (h : withinDuodecimos a s m = true) : s ≤ a := by
  simp only [withinDuodecimos, decide_eq_true_eq] at h
  unfold Cents at *
  have : a * (m : Int) ≤ a * 12 := Int.mul_le_mul_of_nonneg_left (by omega) ha
  omega

/-- Source: Lei 79/1998 [corpo] art. 24 n.º 2 (vigor 2008-11-01). Provisional quarterly accounts published 90 days
after the end of the quarter. -/
def quarterlyAccountsDeadline (quarterEnd : Date) : Date := Date.addDays quarterEnd 90

/-- Source: Lei 79/1998 [corpo] art. 24 n.º 2 (vigor 2008-11-01). Conta da Região for year `y` presented by 30 June
of `y + 1`. -/
def contaRegiaoDeadline (y : Nat) : Date := ⟨y + 1, 6, 30⟩

/-- Source: Lei 79/1998 [corpo] art. 24 n.º 3 (vigor 2008-11-01). Assembly approves the Conta by 31 December of
`y + 1`, after the Secção Regional do Tribunal de Contas opinion. -/
def contaApprovalDeadline (y : Nat) : Date := ⟨y + 1, 12, 31⟩

/-- Source: Lei 79/1998 [corpo] art. 30 n.º 2 (vigor 2008-11-01). The Assembly's report and account for year `y` go to
the Secção Regional do Tribunal de Contas by 30 April of `y + 1`. -/
def assemblyAccountDeadline (y : Nat) : Date := ⟨y + 1, 4, 30⟩

theorem account_deadlines_ordered (y : Nat) :
    assemblyAccountDeadline y < contaRegiaoDeadline y ∧ contaRegiaoDeadline y < contaApprovalDeadline y := by
  constructor <;> show Date.key _ < Date.key _ <;> simp [Date.key, assemblyAccountDeadline, contaRegiaoDeadline,
    contaApprovalDeadline] <;> omega

end Law.Acts.Varios.P1951
