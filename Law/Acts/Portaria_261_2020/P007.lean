import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 261/2020: exceptional support after the CACE (Castelo de Paiva) fire, selected articles

## Articles formalized
* 4 (apoios à contratação): 33 % majoração of the Incentivo ATIVAR.PT base support, cumulable with the other
  majorações; two-instalment payment (75 % within 20 working days, then 25 % in the 25th month / remainder in the
  month after the 12th month); access conditions at 13 July 2020; duties (no profit distribution, no pay rise for
  corporate officers) and their sanction (immediate cessation, total restitution); vigência 12 + up to 12 months.
* 6: the two training measures and their vigência (12 months, extendable by at most 12).
* 8: monthly training grant of 30 % of the IAS, split equally between employer and worker.
* 10: application with training plan; decision by the IEFP within 10 days.
* 12: Termo de Aceitação obligations (grant of 15 % IAS to the worker, no profit distribution, no pay rise) and the
  (non-exhaustive) cessation/restitution triggers.
* 13: the worker's 15 % IAS grant and the loss of support on desistência.
* 15: exceptional training grant for unemployed persons: `Vbp = Nhf x Vb x 12 / (52 x 30)` with `Vb = IAS`, capped at
  the IAS (n.º 1); cumulable with expenses (parameter).
* 16 n.º 1: the IEFP regulations are due within 30 days of the portaria's entry into force.

## Modelling choices and readings
* Money in integer cents; the IAS is a parameter. Divisions floor (no rounding rule in the text).
* Art. 4 n.º 1 a): the base support of Portaria 207/2020 art. 11 n.º 1 is a parameter `base`; the other majorações
  (207 art. 11 n.os 2 a 5) are one aggregated `Rate` parameter (milli-percent). Cumulation is read as additive
  percentages on the base (each majoração in 207 art. 11 is "do apoio financeiro previsto no n.º 1").
* Art. 4 n.º 1 b)/c): the first instalment is `floor(75 %)`, the second is the remainder, so that the two always
  add up to the support (b) says "25 %", c) "o montante remanescente"; they differ from floor(25 %) by at most a cent).
  Months are counted as month indices; "n-th month of vigência" of a contract starting in month `m` is `m + n - 1`.
  The c) ii) exception (207 art. 11 n.º 9 b)) is a `Bool` input that routes to the acerto-de-contas month.
* Days are day numbers; "dias úteis" use `Law.Prazos.addC` with a business-day predicate passed as a parameter.
* Art. 10 n.º 3 and 16 n.º 1: whether the 10/30 days are continuous or working days is not stated in the article;
  the counting predicate is a parameter (`fun _ => true` gives continuous days).
* Judgment facts (quality and pertinence of the training, regularised situation, false declarations) are `Bool`.
* Art. 8 vs 12/13: `worker_share_matches` shows the worker half of the 30 % grant equals the 15 % IAS the employer
  must pay the worker under art. 12 n.º 1 a) and art. 13 n.º 1 b) up to one cent of flooring
  (`worker_share_exact`: exactly, when the IAS in cents is a multiple of 20).
* Art. 15: `formula_le_ias_iff` shows the formula alone exceeds the IAS exactly when more than 130 hours a month
  are attended (for any IAS of at least 1.30 euros); the n.º 1 cap then binds. Not a finding: n.º 1 resolves it.

## Notes (not findings)
* Art. 4 n.º 1 b) replaces the three instalments of 207 art. 15 n.º 1 with two, but (unlike c) ii)) does not say what
  happens to the suspension rule of 207 art. 15 n.º 2, which (in the DB text, version in force until 2024-02-02)
  refers to the "terceira prestação". Only one version of 207 is in the DB, so the 2020 text could not be checked.
* Art. 4 n.º 3 repeats for the hiring/internship measures the date (13 July 2020) art. 9 a)-b) uses for training.
* Art. 12 n.º 3 (restitution under DL 13/2015 art. 22) and art. 15 n.º 2 (amounts of Portaria 60-A/2015 art. 13)
  are left as references; the expense amount is a parameter.

## Left out
* Art. 4 n.º 2 (equiparação for Estágios ATIVAR.PT: no own amount), art. 16 n.º 2 (monitoring powers).

## Findings
None.
-/

namespace Law.Acts.Portaria_261_2020.P007
open Law

/-! ## Art. 4 — hiring support -/

/-- Source: Portaria 261/2020 [corpo] art. 4 n.º 1 a) (vigor 1900-01-01). Majoração of 33 % (milli-percent). -/
def fireMajoracao : Rate := 33000

/-- Source: Portaria 261/2020 [corpo] art. 4 n.º 1 a) (vigor 1900-01-01). Support = base x (100 % + 33 % + other
cumulable majorações of 207 art. 11 n.os 2-5), additive on the base. -/
def hiringSupport (base : Cents) (otherMaj : Rate) : Cents :=
  base * (100000 + fireMajoracao + otherMaj) / 100000

theorem hiringSupport_mono (base : Cents) (a b : Rate) (hb : 0 ≤ base) (h : a ≤ b) :
    hiringSupport base a ≤ hiringSupport base b := by
  unfold hiringSupport
  apply Int.ediv_le_ediv (by decide)
  exact Int.mul_le_mul_of_nonneg_left (Int.add_le_add_left h _) hb

theorem hiringSupport_ge_133 (base : Cents) (otherMaj : Rate) (hb : 0 ≤ base) (ho : 0 ≤ otherMaj) :
    base * 133000 / 100000 ≤ hiringSupport base otherMaj := by
  have := hiringSupport_mono base 0 otherMaj hb ho
  unfold hiringSupport fireMajoracao at *
  simpa using this

/-- Source: Portaria 261/2020 [corpo] art. 4 n.º 1 b) i) (vigor 1900-01-01). First instalment: 75 % of the support
(also c) i)). -/
def firstInstalment (support : Cents) : Cents := support * 75 / 100

/-- Source: Portaria 261/2020 [corpo] art. 4 n.º 1 b) ii) (vigor 1900-01-01). Second instalment: the remaining 25 %
(c) ii): "o montante remanescente"). -/
def secondInstalment (support : Cents) : Cents := support - firstInstalment support

theorem instalments_sum (s : Cents) : firstInstalment s + secondInstalment s = s := by
  simp only [secondInstalment, Cents] at *; omega

theorem second_near_quarter (s : Cents) :
    s * 25 / 100 ≤ secondInstalment s ∧ secondInstalment s ≤ s * 25 / 100 + 1 := by
  simp only [secondInstalment, firstInstalment, Cents] at *; constructor <;> omega

/-- Source: Portaria 261/2020 [corpo] art. 4 n.º 1 b) i) (vigor 1900-01-01). Latest day for the first instalment:
20 working days (`biz`) after the contracts are presented to the IEFP (`presented`), once all are in force. -/
def firstInstalmentDeadline (biz : Nat → Bool) (presented : Nat) : Nat := Law.Prazos.addC biz presented 20

/-- Source: Portaria 261/2020 [corpo] art. 4 n.º 1 b) ii) (vigor 1900-01-01). Open-ended contracts: the second
instalment is paid in the 25th month of vigência of the last contract started (`lastStartMonth` = month index). -/
def secondPaymentMonthOpenEnded (lastStartMonth : Nat) : Nat := lastStartMonth + 25 - 1

/-- Source: Portaria 261/2020 [corpo] art. 4 n.º 1 c) ii) (vigor 1900-01-01). Fixed-term contracts: remainder paid
in the month after the civil month in which the 12th month of vigência of the last contract completes, unless the
207 art. 11 n.º 9 b) situation occurs (then the acerto-de-contas month of 207 art. 15 n.º 3 b), an input).
`startDay` is the day of the month the last contract started: starting on day 1 the 12th month completes at the
end of month `m + 11`, otherwise in month `m + 12`. -/
def secondPaymentMonthFixedTerm (lastStartMonth startDay : Nat) (suspensionShortfall : Bool)
    (acertoMonth : Nat) : Nat :=
  if suspensionShortfall then acertoMonth
  else (if startDay ≤ 1 then lastStartMonth + 11 else lastStartMonth + 12) + 1

/-- Source: Portaria 261/2020 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Reference date for the access conditions. -/
def accessDate : Date := ⟨2020, 7, 13⟩

/-- Source: Portaria 261/2020 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Access: harmed by the fire (art. 1), and at
13 July 2020 regularised with Segurança Social, AT and IEFP supports. -/
def hiringAccess (harmedByFire ssRegular atRegular iefpRegular : Bool) : Bool :=
  harmedByFire && ssRegular && atRegular && iefpRegular

/-- Source: Portaria 261/2020 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Duties while the support lasts: no profit
distribution (incl. levantamento por conta) and no raise of corporate officers' pay. -/
def dutiesKept (distributedProfits raisedOfficersPay : Bool) : Bool :=
  !distributedProfits && !raisedOfficersPay

/-- Source: Portaria 261/2020 [corpo] art. 4 n.º 5 (vigor 1900-01-01). On violation of n.º 4: immediate cessation
and restitution of everything received. Returns (support continues, amount to restitute). -/
def onDuties (distributedProfits raisedOfficersPay : Bool) (received : Cents) : Bool × Cents :=
  if dutiesKept distributedProfits raisedOfficersPay then (true, 0) else (false, received)

theorem violation_total_restitution (d r : Bool) (rec : Cents) (h : d = true ∨ r = true) :
    onDuties d r rec = (false, rec) := by
  cases d <;> cases r <;> simp_all [onDuties, dutiesKept]

/-- Source: Portaria 261/2020 [corpo] art. 4 n.º 6 (vigor 1900-01-01). Vigência of the art. 4 regime: 12 months
plus an extension by despacho of at most 12 months (`none` if the extension exceeds the maximum). -/
def regimeMonths (extension : Nat) : Option Nat :=
  if extension ≤ 12 then some (12 + extension) else none

/-! ## Art. 6 — training measures -/

/-- Source: Portaria 261/2020 [corpo] art. 6 n.º 1 (vigor 1900-01-01). The two exceptional training measures. -/
inductive TrainingMeasure
  | workerQualification   -- a): training of workers within the SNQ
  | unemployedGrant       -- b): increased training grant and social support for unemployed persons
  deriving DecidableEq, Repr

/-- Source: Portaria 261/2020 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Vigência: 12 months, extendable by at most
12 months by despacho. -/
def trainingMonths (extension : Nat) : Option Nat :=
  if extension ≤ 12 then some (12 + extension) else none

theorem regimes_max_24 (e : Nat) (n : Nat) (h : regimeMonths e = some n ∨ trainingMonths e = some n) :
    12 ≤ n ∧ n ≤ 24 := by
  unfold regimeMonths trainingMonths at h
  by_cases he : e ≤ 12 <;> simp [he] at h <;> omega

/-! ## Arts. 8, 12, 13 — training grant for workers -/

/-- Source: Portaria 261/2020 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Monthly grant: 30 % of the IAS. -/
def monthlyGrant (ias : Cents) : Cents := ias * 30 / 100

/-- Source: Portaria 261/2020 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Equal shares (employer, worker); art. 8 n.º 2
makes the grant conditional on compliance (`compliant`). -/
def grantShares (ias : Cents) (compliant : Bool) : Cents × Cents :=
  if compliant then (monthlyGrant ias / 2, monthlyGrant ias - monthlyGrant ias / 2) else (0, 0)

/-- Source: Portaria 261/2020 [corpo] art. 12 n.º 1 a) (vigor 1900-01-01). Grant the employer must pay the worker
monthly: 15 % of the IAS (same amount in art. 13 n.º 1 b)). -/
def workerGrant (ias : Cents) : Cents := ias * 15 / 100

theorem worker_share_matches (ias : Cents) :
    (grantShares ias true).1 ≤ workerGrant ias + 1 ∧ workerGrant ias ≤ (grantShares ias true).1 + 1 ∧
    (grantShares ias true).2 ≤ workerGrant ias + 1 ∧ workerGrant ias ≤ (grantShares ias true).2 + 1 := by
  simp only [grantShares, monthlyGrant, workerGrant, Cents, if_true] at *; omega

theorem worker_share_exact (ias : Cents) (h20 : ias % 20 = 0) :
    (grantShares ias true).1 = workerGrant ias ∧ (grantShares ias true).2 = workerGrant ias := by
  simp only [grantShares, monthlyGrant, workerGrant, Cents, if_true] at *; omega

/-- Source: Portaria 261/2020 [corpo] art. 12 n.º 1 b) (vigor 1900-01-01). Termo de Aceitação duties: punctual
grant payment (a)), no profit distribution (b)), no pay raise of corporate officers (c)). -/
def termoKept (paidGrantPunctually distributedProfits raisedOfficersPay : Bool) : Bool :=
  paidGrantPunctually && !distributedProfits && !raisedOfficersPay

/-- Source: Portaria 261/2020 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Cessation and restitution of the amounts
received when, "designadamente": imputable breach of the assumed obligations within the deadlines (a)), breach of
legal, tax or contribution obligations (b)), false declarations (c)), or another comparable situation (`other`,
since the list is not exhaustive). -/
def termoCessation (imputableBreach legalBreach falseDecl other : Bool) : Bool :=
  imputableBreach || legalBreach || falseDecl || other

/-- Source: Portaria 261/2020 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Amount to restitute. -/
def termoRestitution (imputableBreach legalBreach falseDecl other : Bool) (received : Cents) : Cents :=
  if termoCessation imputableBreach legalBreach falseDecl other then received else 0

/-- Source: Portaria 261/2020 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The worker keeps the right to the section's
supports only while attending the training (n.º 1 a)); desistência forfeits it. Returns the worker's monthly grant
(n.º 1 b): 15 % IAS). -/
def workerMonthlyGrant (ias : Cents) (droppedOut : Bool) : Cents :=
  if droppedOut then 0 else workerGrant ias

/-! ## Art. 10 — application -/

/-- Source: Portaria 261/2020 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Admissible application: filed with the
Delegação Regional do Norte of the IEFP and accompanied by the training plan. -/
def applicationAdmissible (filedWithNorthDelegation hasTrainingPlan : Bool) : Bool :=
  filedWithNorthDelegation && hasTrainingPlan

/-- Source: Portaria 261/2020 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Decision due 10 days after filing; `count`
is the day-counting predicate (not fixed by the article). -/
def decisionDeadline (count : Nat → Bool) (filed : Nat) : Nat := Law.Prazos.addC count filed 10

/-- Source: Portaria 261/2020 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Approval: admissible, quality and pertinence
of the training judged sufficient, access conditions met. -/
def applicationApproved (admissible qualityPertinent accessOk : Bool) : Bool :=
  admissible && qualityPertinent && accessOk

/-! ## Art. 15 — grant for unemployed trainees -/

/-- Source: Portaria 261/2020 [corpo] art. 15 n.º 3 (vigor 1900-01-01). `Vbp = Nhf x Vb x 12 / (52 x 30)` with
`Vb = 100 % IAS`. -/
def grantFormula (ias : Cents) (hours : Nat) : Cents := (hours : Int) * ias * 12 / (52 * 30)

/-- Source: Portaria 261/2020 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Monthly grant for an unemployed trainee
(not receiving unemployment benefit, art. 14), capped at the IAS. -/
def unemployedGrant (ias : Cents) (hours : Nat) : Cents := min (grantFormula ias hours) ias

/-- Source: Portaria 261/2020 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Total monthly support: grant plus meal,
transport, care and lodging expenses (amounts of Portaria 60-A/2015 art. 13, a parameter). -/
def unemployedSupport (ias : Cents) (hours : Nat) (expenses : Cents) : Cents :=
  unemployedGrant ias hours + expenses

theorem formula_le_ias_iff (ias : Cents) (hours : Nat) (h : 130 ≤ ias) :
    grantFormula ias hours ≤ ias ↔ hours ≤ 130 := by
  unfold grantFormula; unfold Cents at *
  constructor
  · intro hle
    apply Classical.byContradiction; intro hn
    have : (131 : Int) * ias ≤ (hours : Int) * ias := Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
    have h2 : (hours : Int) * ias * 12 / (52 * 30) ≥ 131 * ias * 12 / (52 * 30) :=
      Int.ediv_le_ediv (by decide) (by omega)
    omega
  · intro hle
    have : (hours : Int) * ias ≤ 130 * ias := Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
    have h2 : (hours : Int) * ias * 12 / (52 * 30) ≤ 130 * ias * 12 / (52 * 30) :=
      Int.ediv_le_ediv (by decide) (by omega)
    omega

theorem unemployedGrant_le_ias (ias : Cents) (hours : Nat) : unemployedGrant ias hours ≤ ias :=
  Int.min_le_right _ _

/-! ## Art. 16 — regulations -/

/-- Source: Portaria 261/2020 [corpo] art. 16 n.º 1 (vigor 1900-01-01). The IEFP regulations are due 30 days after
the portaria's entry into force (`entry`, day number; `count` the counting predicate). -/
def regulationsDeadline (count : Nat → Bool) (entry : Nat) : Nat := Law.Prazos.addC count entry 30

end Law.Acts.Portaria_261_2020.P007
