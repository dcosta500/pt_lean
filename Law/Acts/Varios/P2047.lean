import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 2047: transitional regime of nuclear-medicine units (Portaria 93/2024), community mental-health
# support (Portaria 9/2025), family benefit amounts for 2026 (Portaria 60/2026), bluetongue sheep-death support
# (Portaria 227/2026), Bar Association dues (Regulamento 791/2018), forest-regime exclusion (Decreto 21/2006),
# Madeira asset declarations (DLR 1/1984/M) and Azores seed potato (DLR 24/1984/A)

## Articles formalized
* Portaria 93/2024 art. 19 (five-year adaptation from entry into force; licence request for licensed units; new
  licence without prior inspection for ERS-licensed units of the ordinary procedure; IPSS, military institutions and
  public bodies: adaptation only; option for pending processes).
* Portaria 9/2025 [anexo] art. 6 (100 % of eligible value, ceiling 50 000 € per institution, VAT included), 7
  (eligible expenses: effective payment; vehicles ≤ 35 000 €, equipment ≤ 15 000 €, works ≤ 50 000 €), 10 (complete
  the application within 5 working days of notice), 12 (priority for SLSM without prior PRR investment; 10 working
  days to answer), 13 (ranking by score, tie-breaks, 10-day hearing, 5 working days for claims), 15 (evaluation
  ≤ 15 working days), 20 (execution report by the end of the 2nd month of the transfer).
* Portaria 60/2026 art. 2–6 (2026 amounts of abono de família, pre-natal abono, funeral grant, large-family and
  single-parent majorações, child-guarantee reference value, disability bonus and third-person assistance).
* Portaria 227/2026 art. 2 (budget 500 000 €), 5 (eligibility), 6 (48 € per dead sheep in the window, proportional
  reduction above the budget, no overcompensation).
* Regulamento 791/2018 art. 3 (monthly, annual and half-yearly payment deadlines and discounts), 4 (second notice
  with 15 days, default interest from that notice), 6 (over 12 months unpaid: report, suspension if culpable;
  voluntary payment extinguishes).
* Decreto 21/2006 art. 2 (timber removal only after sale; re-inclusion if the use is not realised within 5 years).
* DLR 1/1984/M art. 3 (declaration within 90 days of entry into force), 4 (entry into force 5 days after
  publication).
* DLR 24/1984/A art. 3 (production zones at altitude ≥ 300 m), 13 (coima 1000$00–50000$00 for selling uncertified
  seed potato; registered producers also struck off the list).

## Modelling choices and readings
* The quotas are unpaid since a given day, and «superior a 12 meses» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): more than twelve months from the day after the last one of
  them, and not only when one more month is complete.
* Money in cents (`Cents`); escudo coimas in centavos. Rates in milli-percent (`Rate`).
* Day counts on `Date.addDays` (trigger day excluded). Working days skip Saturday, Sunday and a `holiday` predicate
  supplied by the caller (holidays are outside these texts).
* Publication dates are the DB headers (Portaria 93/2024: 2024-03-11, entry into force the following day under its
  art. 23; Decreto 21/2006: 2006-09-14; DLR 1/1984/M: 1984-02-27; Portaria 227/2026: 2026-05-20). Five years are added
  on the calendar label.
* Portaria 9/2025 art. 20 «até ao final do 2.º mês da transferência»: read as the last day of the month after the
  transfer month (the transfer month being the 1st); the reading "two months after the transfer month" is also given
  (`report_readings_differ`).
* Regulamento 791/2018 art. 3: the discounts are printed «17,77 (8)%» and «7,77 (8)%». Whether «(8)» is a periodic
  digit or a footnote marker is not resolvable from the DB; the rules take the rate as a parameter and the theorems
  hold for any rate between 17,77 % and 17,78 % (resp. 7,77 % and 7,78 %).
* Portaria 60/2026 art. 6 a): «até aos 14 anos», «dos 14 aos 18», «dos 18 aos 24» share their end points; read as
  completed years in [0,14), [14,18), [18,24]. Age limits of entitlement themselves are in DL 133-B/97, not encoded.
* Portaria 60/2026 arts. 2 and 3 «idade igual ou inferior a 36 meses» (and the other age bounds in
  months): the age is read in completed months, so 36 months and 20 days is still 36. The other
  reading: a month begun after the 36th is already not «igual ou inferior a 36 meses».
* Judgments (soundness of the reason, culpability, «sobrecompensação» assessment) are Boolean or numeric inputs.

## Findings
None.

## Notes (not findings)
* Portaria 60/2026 art. 2 n.º 3–4: 268,57 € «corresponde a 50 % do IAS» and 1611,39 € «a 3 IAS». Exact doubling and
  tripling would give different IAS values (537,14 / 537,13), but with the 2026 IAS of 537,13 € read from Portaria
  480-A/2025 art. 2 both figures are the IAS multiple rounded to the cent (`funeral_consistent_with_ias`).
* Portaria 9/2025: the category ceilings add up to 100 000 € while the support is capped at 50 000 € per institution,
  so the works heading alone can exhaust the cap (`works_alone_exhaust_cap`). Art. 6 n.º 2 speaks of support «a cada
  projeto» but caps it «por instituição»; modelled per institution.
* DLR 1/1984/M art. 4 reads «apsó» (typo for «após»). The DB gives art. 3 a vigor of 1984-03-31, which does not match
  the 5-day rule (1984-03-03); DB artefact, the computed date is used.
* Portaria 227/2026 art. 5 n.º 2 lets vaccination up to 2025-11-30 replace vaccination before the outbreak; this is an
  express alternative, not a gap.
* Portaria 60/2026 art. 2 a)–d): the 4th income bracket has no amount above 72 months, and the 1st and 2nd brackets
  have a single amount above 36 months; modelled as `none` where the table is silent.

## Left out
Portaria 9/2025 art. 12 n.º 1 assessment dimensions and art. 10 n.º 1–3 document list (Boolean completeness only);
DLR 24/1984/A art. 13 n.º 3 (competence); the 1984 escudo amounts are not converted.
-/

namespace Law.Acts.Varios.P2047

open Law

/-- Calendar-label year addition (29 February edge not treated). -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-- Last day of the month `k` months after the month of `t`. -/
def endOfMonthAfter (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, Date.daysInMonth y m⟩

/-- Working day: Monday–Friday and not a holiday. -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !holiday t

/-- First working day on or after `t` (bounded search). -/
def nextWorking (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | f + 1 => if isWorkingDay holiday t then t else nextWorking holiday (t.addDays 1) f

/-- The date `n` working days after `t` (the trigger day excluded). -/
def addWorkingDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => addWorkingDays holiday (nextWorking holiday (t.addDays 1) 31) n

def noHoliday : Date → Bool := fun _ => false

/-! ## Portaria 93/2024 art. 19 — transitional regime of nuclear-medicine units -/

/-- Entry into force: day after publication (2024-03-11). -/
def p93EntryIntoForce : Date := Date.addDays ⟨2024, 3, 11⟩ 1

inductive P93Unit
  | licensed            -- n.º 1: licensed unit
  | ersLicensedOrdinary -- n.º 2: ERS licence under DL 127/2014 whose renewal follows the ordinary procedure
  | ipssMilitaryPublic  -- n.º 3: IPSS, military institutions, public bodies in operation
  | pendingProcess      -- n.º 4: licensing process pending at entry into force
  deriving DecidableEq, Repr

/-- What art. 19 imposes on each unit. -/
structure P93Duty where
  adaptBy : Option Date       -- deadline to meet the technical requirements
  requestLicence : Bool       -- must request a licence attesting conformity through the ERS portal
  inspectionWaived : Bool     -- new licence issued with dispensa de vistoria prévia on a reasoned request
  optional : Bool             -- adaptation to the new requirements only on request
  deriving DecidableEq, Repr

/-- Source: Portaria 93/2024 [decreto] art. 19 (vigor 1900-01-01). Five years from entry into force to adapt
(n.º 1, n.º 3); licensed units must request the conformity licence in the same period (n.º 1), ERS-licensed units of
the ordinary procedure get it without prior inspection on a reasoned request (n.º 2); IPSS, military and public
bodies only adapt (n.º 3); pending processes may opt in, the ERS reusing the acts already done (n.º 4–5). -/
def p93Duty : P93Unit → P93Duty
  | .licensed            => ⟨some (plusYears p93EntryIntoForce 5), true, false, false⟩
  | .ersLicensedOrdinary => ⟨some (plusYears p93EntryIntoForce 5), true, true, false⟩
  | .ipssMilitaryPublic  => ⟨some (plusYears p93EntryIntoForce 5), false, false, false⟩
  | .pendingProcess      => ⟨none, false, false, true⟩

theorem p93_adaptation_deadline :
    (p93Duty .licensed).adaptBy = some ⟨2029, 3, 12⟩ ∧ (p93Duty .ipssMilitaryPublic).adaptBy = some ⟨2029, 3, 12⟩ := by
  decide

/-- IPSS, military and public bodies share the deadline but carry no licence-request duty under art. 19. -/
theorem p93_public_bodies_no_licence_duty :
    (p93Duty .ipssMilitaryPublic).requestLicence = false ∧ (p93Duty .licensed).requestLicence = true := by decide

/-! ## Portaria 9/2025 — support for community mental-health teams -/

/-- Eligible expenses by heading (cents), each counted only if effectively paid (art. 7 n.º 2). -/
structure P9Expenses where
  vehicles : Cents
  equipment : Cents
  works : Cents
  paid : Bool

/-- Source: Portaria 9/2025 [anexo] art. 7 (vigor 1900-01-01). Eligible value: effectively paid expenses (n.º 2),
electric vehicles up to 35 000 €, equipment up to 15 000 €, works for out-of-hospital ECSM up to 50 000 € (n.º 3). -/
def p9Eligible (e : P9Expenses) : Cents :=
  if e.paid then min e.vehicles 3500000 + min e.equipment 1500000 + min e.works 5000000 else 0

/-- Source: Portaria 9/2025 [anexo] art. 6 (vigor 1900-01-01). Non-reimbursable support of 100 % of the global
eligible value (sum of eligible expenses, n.º 3), at most 50 000 € per institution, VAT included (n.º 5). -/
def p9Support (e : P9Expenses) : Cents := min (p9Eligible e) 5000000

theorem p9_support_le_cap (e : P9Expenses) : p9Support e ≤ 5000000 := by
  unfold p9Support; exact Int.min_le_right _ _

theorem works_alone_exhaust_cap :
    p9Support ⟨0, 0, 5000000, true⟩ = 5000000 ∧ p9Support ⟨3500000, 1500000, 5000000, true⟩ = 5000000 := by decide

theorem unpaid_not_supported (v q w : Cents) : p9Support ⟨v, q, w, false⟩ = 0 := by
  simp [p9Support, p9Eligible]; decide

/-- Source: Portaria 9/2025 [anexo] art. 10 n.º 4 (vigor 1900-01-01). Missing documents must be delivered within five
working days of the CNPSM notice. -/
def p9CompletionTimely (holiday : Date → Bool) (notice delivered : Date) : Bool :=
  delivered ≤ addWorkingDays holiday notice 5

/-- Source: Portaria 9/2025 [anexo] art. 12 n.º 2, n.º 4 (vigor 1900-01-01). SLSM without prior PRR investment come
first; requests for clarification must be answered within 10 working days. -/
def p9Priority (priorPRR : Bool) : Nat := if priorPRR then 1 else 0

def p9ClarificationTimely (holiday : Date → Bool) (request answer : Date) : Bool :=
  answer ≤ addWorkingDays holiday request 10

/-- A ranked application: score, geographic dispersion / access difficulty (tie-break), lottery number. -/
structure P9Rank where
  score : Nat
  dispersion : Nat
  lot : Nat

/-- Source: Portaria 9/2025 [anexo] art. 13 n.º 2–3 (vigor 1900-01-01). Descending score; on a tie, geographic
dispersion and access difficulty; if the tie persists, lottery. `before a b` = a ranks ahead of b. -/
def p9Before (a b : P9Rank) : Bool :=
  a.score > b.score ||
  (a.score == b.score && (a.dispersion > b.dispersion || (a.dispersion == b.dispersion && a.lot < b.lot)))

theorem p9_ranking_total (a b : P9Rank) (h : ¬ (a.score = b.score ∧ a.dispersion = b.dispersion ∧ a.lot = b.lot)) :
    p9Before a b = true ∨ p9Before b a = true := by
  simp only [p9Before, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
  omega

/-- Source: Portaria 9/2025 [anexo] art. 13 n.º 4–5 (vigor 1900-01-01). Prior hearing for 10 days from sending the
preliminary list; claims decided by the jury within 5 working days. -/
def p9HearingEnd (sent : Date) : Date := sent.addDays 10

def p9ClaimDecisionTimely (holiday : Date → Bool) (received decided : Date) : Bool :=
  decided ≤ addWorkingDays holiday received 5

/-- Source: Portaria 9/2025 [anexo] art. 15 (vigor 1900-01-01). Evaluation within 15 working days of the deadline for
complete applications. -/
def p9EvaluationTimely (holiday : Date → Bool) (applicationDeadline evaluated : Date) : Bool :=
  evaluated ≤ addWorkingDays holiday applicationDeadline 15

/-- Source: Portaria 9/2025 [anexo] art. 20 n.º 2 (vigor 1900-01-01). Execution report «até ao final do 2.º mês da
transferência»: `k = 1` (transfer month counted as the 1st, adopted) or `k = 2` (alternative reading). -/
def p9ReportDeadline (transfer : Date) (k : Nat := 1) : Date := endOfMonthAfter transfer k

theorem report_readings_differ :
    p9ReportDeadline ⟨2025, 11, 20⟩ = ⟨2025, 12, 31⟩ ∧ p9ReportDeadline ⟨2025, 11, 20⟩ 2 = ⟨2026, 1, 31⟩ := by decide

example : addWorkingDays noHoliday ⟨2025, 1, 10⟩ 5 = ⟨2025, 1, 17⟩ := by decide +kernel

/-! ## Portaria 60/2026 — 2026 family benefit amounts (effects from 2026-01-01, art. 8) -/

inductive AgeBand | upTo36 | m37to72 | over72
  deriving DecidableEq, Repr

def ageBand (months : Nat) : AgeBand :=
  if months ≤ 36 then .upTo36 else if months ≤ 72 then .m37to72 else .over72

/-- Source: Portaria 60/2026 [corpo] art. 2 n.º 1 (vigor 2026-06-03). Monthly abono de família by income bracket
(1–4) and age in months; `none` where the table gives no amount. -/
def abono (bracket months : Nat) : Option Cents :=
  match bracket, ageBand months with
  | 1, .upTo36 => some 19098
  | 1, _       => some 7513
  | 2, .upTo36 => some 16165
  | 2, _       => some 7513
  | 3, .upTo36 => some 13207
  | 3, .m37to72 => some 5933
  | 3, .over72 => some 5435
  | 4, .upTo36 => some 8843
  | 4, .m37to72 => some 4477
  | _, _ => none

/-- Source: Portaria 60/2026 [corpo] art. 2 n.º 2 (vigor 2026-06-03). Monthly pre-natal abono by bracket. -/
def abonoPreNatal : Nat → Option Cents
  | 1 => some 19098 | 2 => some 16165 | 3 => some 13207 | 4 => some 8843 | _ => none

/-- Source: Portaria 60/2026 [corpo] art. 2 n.º 3–4 (vigor 2026-06-03). Funeral grant 268,57 € (50 % IAS); 1611,39 €
(3 IAS) in the cases of DL 176/2003 art. 16 n.º 2. -/
def funeralGrant (art16n2 : Bool) : Cents := if art16n2 then 161139 else 26857

/-- Source: Portaria 480-A/2025/1 [decreto] art. 2 (vigor 2025-12-30). IAS for 2026: 537,13 €. Read from the DB
(the act has no key in `acts`) to check the IAS multiples of Portaria 60/2026 art. 2. -/
def ias2026 : Cents := 53713

/-- Both funeral amounts are the stated IAS multiples rounded half-up to the cent. -/
theorem funeral_consistent_with_ias :
    funeralGrant false = (ias2026 * 50 + 50) / 100 ∧ funeralGrant true = ias2026 * 3 ∧
    funeralGrant false * 2 ≠ ias2026 := by decide

theorem prenatal_equals_infant_abono (b : Nat) (hb : 1 ≤ b ∧ b ≤ 4) : abonoPreNatal b = abono b 0 := by
  obtain ⟨h1, h4⟩ := hb
  match b, h1, h4 with
  | 1, _, _ => decide
  | 2, _, _ => decide
  | 3, _, _ => decide
  | 4, _, _ => decide

/-- The infant amount falls strictly with each higher income bracket. -/
theorem infant_abono_decreasing :
    abono 1 0 = some 19098 ∧ abono 2 0 = some 16165 ∧ abono 3 0 = some 13207 ∧ abono 4 0 = some 8843 ∧
    (19098 : Int) > 16165 ∧ (16165 : Int) > 13207 ∧ (13207 : Int) > 8843 := by decide

theorem bracket4_none_over72 : abono 4 73 = none := by decide

/-- Source: Portaria 60/2026 [corpo] art. 3 (vigor 1900-01-01). Monthly large-family majoração for a child ≤ 36
months, with two titulars (`moreThanTwo = false`) or more than two, by bracket. -/
def majoracaoNumerosa (moreThanTwo : Bool) (bracket months : Nat) : Option Cents :=
  if months > 36 then none else
  match moreThanTwo, bracket with
  | false, 1 => some 6496 | false, 2 => some 5764 | false, 3 => some 5435 | false, 4 => some 3928
  | true, 1 => some 10696 | true, 2 => some 9232 | true, 3 => some 8576 | true, 4 => some 5570
  | _, _ => none

theorem more_titulars_higher_majoracao (b : Nat) (hb : 1 ≤ b ∧ b ≤ 4) :
    ∃ x y, majoracaoNumerosa false b 0 = some x ∧ majoracaoNumerosa true b 0 = some y ∧ x < y := by
  obtain ⟨h1, h4⟩ := hb
  match b, h1, h4 with
  | 1, _, _ => exact ⟨6496, 10696, rfl, rfl, by decide⟩
  | 2, _, _ => exact ⟨5764, 9232, rfl, rfl, by decide⟩
  | 3, _, _ => exact ⟨5435, 8576, rfl, rfl, by decide⟩
  | 4, _, _ => exact ⟨3928, 5570, rfl, rfl, by decide⟩

/-- Source: Portaria 60/2026 [corpo] art. 4 (vigor 1900-01-01). Single-parent majoração: 50 % of the abono plus its
majorações and disability bonus (n.º 1); 35 % of the pre-natal abono (n.º 2). Exact, in 10⁻⁵ cent. -/
def monoparental (base majoracoes bonificacao : Cents) : Int := scaled (base + majoracoes + bonificacao) 50000

def monoparentalPreNatal (preNatal : Cents) : Int := scaled preNatal 35000

/-- Source: Portaria 60/2026 [corpo] art. 5 (vigor 1900-01-01). Reference value of the child guarantee: 1528,00 €. -/
def garantiaInfanciaRef : Cents := 152800

/-- Source: Portaria 60/2026 [corpo] art. 6 (vigor 1900-01-01). Disability bonus by completed age (read as [0,14),
[14,18), [18,24]) and third-person assistance 128,24 € (n.º 1); same amounts in the non-contributory scheme (n.º 2). -/
def bonificacaoDeficiencia (age : Nat) : Option Cents :=
  if age < 14 then some 7419 else if age < 18 then some 10806 else if age ≤ 24 then some 14463 else none

def assistenciaTerceiraPessoa (_nonContributory : Bool) : Cents := 12824

theorem bonus_increases_with_age :
    bonificacaoDeficiencia 13 = some 7419 ∧ bonificacaoDeficiencia 14 = some 10806 ∧
    bonificacaoDeficiencia 18 = some 14463 := by decide

/-! ## Portaria 227/2026 — bluetongue: support per dead sheep -/

/-- Source: Portaria 227/2026 [corpo] art. 2 (vigor 1900-01-01). Budget allocation 500 000 €. -/
def p227Budget : Nat := 50000000

def outbreakStart : Date := ⟨2025, 6, 1⟩
def outbreakEnd : Date := ⟨2026, 1, 16⟩

structure Applicant where
  sheepInSNIRA : Bool
  notified : Option Date          -- date of notification of suspicion to the DGAV
  suspicionStart : Date
  deathsRegisteredInTime : Bool   -- deaths registered within the DL 142/2006 art. 7 n.º 8 deadline
  vaccinatedBeforeOutbreak : Bool -- per RCM, recorded in PISA.Net
  vaccinationDate : Option Date   -- whole flock vaccinated per RCM and recorded
  legalPerson : Bool
  legallyConstituted : Bool

/-- Source: Portaria 227/2026 [corpo] art. 5 (vigor 2026-08-05). Eligible: sheep in SNIRA (a); suspicion between
2025-06-01 and 2026-01-16 notified by the eve of publication, 2026-05-19 (b); deaths registered in time (c);
vaccination against serotypes 3 or 8 before the outbreak (d) or, alternatively, of the flock by 2025-11-30 (n.º 2);
legal persons legally constituted (e). -/
def p227Eligible (a : Applicant) : Bool :=
  a.sheepInSNIRA &&
  (match a.notified with
   | some n => decide (n ≤ ⟨2026, 5, 19⟩) && decide (outbreakStart ≤ a.suspicionStart) &&
               decide (a.suspicionStart ≤ outbreakEnd)
   | none => false) &&
  a.deathsRegisteredInTime &&
  (a.vaccinatedBeforeOutbreak ||
    match a.vaccinationDate with | some v => decide (v ≤ ⟨2025, 11, 30⟩) | none => false) &&
  (!a.legalPerson || a.legallyConstituted)

/-- Dead sheep counted: registered from the suspicion start (inclusive) to 2026-01-16. -/
def countedDeaths (suspicionStart : Date) (deaths : List Date) : Nat :=
  (deaths.filter fun d => decide (suspicionStart ≤ d) && decide (d ≤ outbreakEnd)).length

/-- Source: Portaria 227/2026 [corpo] art. 6 n.º 1 (vigor 2026-08-05). Fixed 48,00 € per counted dead sheep. -/
def p227Request (suspicionStart : Date) (deaths : List Date) : Nat := 4800 * countedDeaths suspicionStart deaths

/-- Source: Portaria 227/2026 [corpo] art. 6 n.º 2–3 (vigor 2026-08-05). Proportional reduction when the eligible
requests (`total`) exceed the budget; then capped so that support plus other aid and insurance does not exceed the
loss. -/
def p227Reduced (req total : Nat) : Nat := if total ≤ p227Budget then req else req * p227Budget / total

def p227Grant (req total otherAid loss : Nat) : Nat := min (p227Reduced req total) (loss - otherAid)

theorem p227_reduced_le_request (req total : Nat) : p227Reduced req total ≤ req := by
  unfold p227Reduced
  split
  · exact Nat.le_refl _
  · rename_i h
    apply Nat.div_le_of_le_mul
    have : p227Budget ≤ total := by omega
    calc req * p227Budget ≤ req * total := Nat.mul_le_mul_left _ this
      _ = total * req := Nat.mul_comm _ _

theorem p227_grant_le_request (req total o l : Nat) : p227Grant req total o l ≤ req :=
  Nat.le_trans (Nat.min_le_left _ _) (p227_reduced_le_request req total)

theorem p227_no_overcompensation (req total o l : Nat) (h : o ≤ l) : p227Grant req total o l + o ≤ l := by
  have := Nat.min_le_right (p227Reduced req total) (l - o)
  unfold p227Grant; omega

/-- Late vaccination (by 2025-11-30) is an express alternative to vaccination before the outbreak. -/
example : p227Eligible ⟨true, some ⟨2025, 9, 1⟩, ⟨2025, 8, 20⟩, true, false, some ⟨2025, 11, 30⟩, false, false⟩ = true :=
  by decide

/-! ## Regulamento 791/2018 — Bar Association dues -/

/-- Source: Regulamento 791/2018 [decreto] art. 3 n.º 1 (vigor 1900-01-01). The monthly due is paid by the last day of
the month it refers to. -/
def monthlyTimely (y m : Nat) (paid : Date) : Bool := paid ≤ ⟨y, m, Date.daysInMonth y m⟩

/-- Source: Regulamento 791/2018 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Annual advance payment by 31 December of
the previous year, with a discount `r` (printed «17,77 (8)%») on the twelve dues. Price in 10⁻⁵ cent. -/
def annualPrice (q : Cents) (r : Rate) : Int := scaled (12 * q) (100000 - r)

def annualTimely (y : Nat) (paid : Date) : Bool := paid ≤ ⟨y - 1, 12, 31⟩

/-- Source: Regulamento 791/2018 [decreto] art. 3 n.º 3–4 (vigor 1900-01-01). Half-yearly advance payment: 1st
semester by 31 December of the previous year, 2nd by 30 June; discount `r` (printed «7,77 (8)%») on the six dues. -/
def semesterPrice (q : Cents) (r : Rate) : Int := scaled (6 * q) (100000 - r)

def semesterTimely (y semester : Nat) (paid : Date) : Bool :=
  if semester = 1 then paid ≤ ⟨y - 1, 12, 31⟩ else paid ≤ ⟨y, 6, 30⟩

/-- Whatever «(8)» means, annual payment is cheaper than two half-year payments, which are cheaper than twelve. -/
theorem annual_cheaper (q : Cents) (hq : 0 < q) (ra rs : Rate)
    (ha : 17770 ≤ ra ∧ ra ≤ 17780) (hs : 7770 ≤ rs ∧ rs ≤ 7780) :
    annualPrice q ra < 2 * semesterPrice q rs ∧ 2 * semesterPrice q rs < scaled (12 * q) 100000 := by
  unfold annualPrice semesterPrice scaled
  unfold Cents Rate at *
  constructor
  · have : 12 * q * (100000 - ra) < 12 * q * (100000 - rs) :=
      Int.mul_lt_mul_of_pos_left (by omega) (by omega)
    have e : 2 * (6 * q * (100000 - rs)) = 12 * q * (100000 - rs) := by
      rw [← Int.mul_assoc, ← Int.mul_assoc]; congr 1
    omega
  · have : 12 * q * (100000 - rs) < 12 * q * 100000 := Int.mul_lt_mul_of_pos_left (by omega) (by omega)
    have e : 2 * (6 * q * (100000 - rs)) = 12 * q * (100000 - rs) := by
      rw [← Int.mul_assoc, ← Int.mul_assoc]; congr 1
    omega

/-- Source: Regulamento 791/2018 [decreto] art. 4 n.º 2–3 (vigor 1900-01-01). After a missed deadline a new notice
gives 15 days to pay; default interest runs from that new notice. -/
def secondNoticeDeadline (notice : Date) : Date := notice.addDays 15

def interestDue (newNotice d : Option Date) : Bool :=
  match newNotice, d with
  | some n, some t => n ≤ t
  | _, _ => false

/-- Source: Regulamento 791/2018 [decreto] art. 6 (vigor 1900-01-01). More than 12 months unpaid must be reported for
disciplinary proceedings (n.º 1); suspension is possible only if the default is culpable and lasts over 12 months
(n.º 2); voluntary payment extinguishes the proceedings or the sanction (n.º 3). -/
def mustReport (unpaidSince today : Date) : Bool :=
  decide (Law.Prazos.addMonths unpaidSince 12 < today)

def suspensionAvailable (unpaidSince today : Date) (culpable paidVoluntarily : Bool) : Bool :=
  mustReport unpaidSince today && culpable && !paidVoluntarily

/-- Unpaid since 10 January 2025: no suspension on 10 January 2026, the last day of the twelve
months; from the 11th on there may be one, although only twelve are complete. -/
theorem no_suspension_on_last_day_of_12 :
    [10, 11].map (fun d => suspensionAvailable ⟨2025, 1, 10⟩ ⟨2026, 1, d⟩ true false) =
      [false, true] := by
  decide

/-! ## Decreto 21/2006 art. 2 -/

def d21Publication : Date := ⟨2006, 9, 14⟩

/-- Source: Decreto 21/2006 [decreto] art. 2 (vigor 1900-01-01). Timber may be removed only after the DGRF sale and
distribution of revenue (n.º 1); if the planned use is not realised within five years of publication the area returns
to the partial forest regime (n.º 2). -/
def timberRemovalAllowed (soldAndDistributed : Bool) : Bool := soldAndDistributed

def reincluded (useRealised : Option Date) (today : Date) : Bool :=
  decide (plusYears d21Publication 5 < today) &&
    match useRealised with
    | some u => !decide (u ≤ plusYears d21Publication 5)
    | none => true

theorem d21_deadline : plusYears d21Publication 5 = ⟨2011, 9, 14⟩ := rfl

/-! ## DLR 1/1984/M -/

/-- Source: DLR 1/1984/M [corpo] art. 4 (vigor 1900-01-01). Entry into force 5 days after publication (1984-02-27). -/
def dlr1EntryIntoForce : Date := Date.addDays ⟨1984, 2, 27⟩ 5

/-- Source: DLR 1/1984/M [corpo] art. 3 (vigor 1984-03-31). Holders of political office in Madeira file the
declaration within 90 days of entry into force. -/
def dlr1DeclarationTimely (politicalOffice : Bool) (filed : Date) : Bool :=
  !politicalOffice || filed ≤ dlr1EntryIntoForce.addDays 90

theorem dlr1_dates : dlr1EntryIntoForce = ⟨1984, 3, 3⟩ ∧ dlr1EntryIntoForce.addDays 90 = ⟨1984, 6, 1⟩ := by decide +kernel

/-! ## DLR 24/1984/A — Azores seed potato -/

/-- Source: DLR 24/1984/A [corpo] art. 3 (vigor 1900-01-01). Production zones lie at altitudes ≥ 300 m. -/
def inProductionZone (altitudeM : Nat) : Bool := altitudeM ≥ 300

/-- Source: DLR 24/1984/A [corpo] art. 13 (vigor 1900-01-01). Selling uncertified seed potato (art. 10): coima
1000$00–50000$00 (in centavos, n.º 1); a registered producer is also struck off the list (n.º 2). -/
def coimaMin : Nat := 100000
def coimaMax : Nat := 5000000

def coimaInFrame (c : Nat) : Bool := coimaMin ≤ c && c ≤ coimaMax

def struckOff (soldUncertified registeredProducer : Bool) : Bool := soldUncertified && registeredProducer

theorem coima_frame_ratio : coimaMax = 50 * coimaMin := rfl

end Law.Acts.Varios.P2047
