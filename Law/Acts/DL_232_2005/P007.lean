import Law.Common

/-!
# DL 232/2005 — Complemento solidário para idosos (CSI), batch 007

## Articles formalized ([corpo])
3 (legal residents, 270 days per calendar year, equated foreigners), 4 (eligibility: situations a)–c),
cumulative d)–e), the six-year residence exception for nationals returning from work abroad, the n.º 4
authorisations), 5 (household: spouse or união de facto for more than two years), 11 (suspension grounds, start
month, undue payments, 30 working-day notification, resumption month), 12 (loss of the right, two years after the
suspension starts), 13 (beneficiaries' duties, 15 working days), 14 (exercise of other rights within 60 working days
or the longer statutory period; subrogation), 15 (accessory sanction up to two years), 19 (monthly payment over 12
months; who may be paid), 24 (progressive minimum age 2006–2008).

## Triaged
Art. 23 (deadline for the Government to issue the regulation; organisational).

## Modelling choices and readings
* Months are absolute month indices (`year * 12 + month`), so "mês seguinte" is `+ 1` and "dois anos" is `+ 24`.
* Durations of residence in art. 4 are counted in whole months (n.º 3 leaves the computation to regulation):
  "seis anos" = 72 months.
* Art. 3 n.º 1: the relative clause «que permaneçam em território nacional pelo menos 270 dias em cada ano civil»
  can attach to every listed category (reading A, `legalResidentA`) or only to the refugees and stateless persons
  just before it (reading B, `legalResidentB`). Because n.º 2 already equates every foreigner holding a valid title,
  the readings differ only for nationals (and for protected persons whose title is not a title under the
  foreigners regime): `art3_readings_differ_national`. Noted, not a finding: the text does not settle it and both
  are encoded.
* Art. 3 n.º 3 (international instruments prevail) is a Bool input that, when true, deems residence satisfied.
* Art. 4 n.º 1 e): the reference value of art. 9 is a parameter (article outside the batch); resources must be
  strictly below it.
* Art. 4 n.º 1 a): "idade normal de pensão de velhice" is a parameter (fixed outside this act).
* Art. 11 / 12: if the suspending situation ends in the very month in which the two years elapse, we let the loss of
  the right prevail (resumption needs `cease + 1 < start + 24`). The boundary is not settled by the text.
* Working days: Monday–Friday minus a holiday predicate (input); the deadline is the n-th working day after the
  trigger date.
* Judgment calls (gravity and guilt in art. 15, "idóneas" in art. 19 n.º 3, incapacity in art. 4 n.º 1 c)) are
  Bool inputs.

## Notes (not findings)
* Art. 4 n.º 2 can never require more residence than n.º 1 d): its condition c) caps the required period at six
  years (`art4_exception_never_stricter`), so it only helps those with less than six years of residence.
* Art. 12 d) ends the right on attribution of the prestação social para a inclusão for every titular, while art. 4
  n.º 1 excludes PSI holders only in situation b). Consistent as an event-based loss; noted only.
* Art. 11 n.º 1 a) refers to art. 20 (outside the batch) for the resources check; not modelled.
* Art. 24 is spent: its last year is 2008 and d) is revoked; art. 4 n.º 1 a) now uses the normal pension age. It is
  still encoded as the historical age table (`art24_age_decreasing`).

## Findings
None.

## Left out
Art. 4 n.º 3 (regulation of the computation), art. 13 n.º 3 (refers to other liability regimes), the coima itself
(art. 15 only adds the accessory sanction), the amount of the complement (art. 9 and following, outside the batch).
-/

namespace Law.Acts.DL_232_2005.P007

open Law

/-! ## Art. 3 — legal residence -/

/-- Status of a person for art. 3. -/
structure ResidenceFacts where
  national : Bool
  /-- foreigner with a valid residence permit -/
  residencePermit : Bool
  /-- refugee or stateless person with a valid temporary-protection title -/
  protectedPerson : Bool
  /-- foreigner holding any valid title under the foreigners' entry/stay regime (n.º 2) -/
  validForeignTitle : Bool
  /-- days spent in national territory in the calendar year -/
  daysInYear : Nat
  /-- an international instrument binding Portugal deems the person resident (n.º 3) -/
  treatyRule : Bool

/-- Source: DL 232/2005 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Minimum stay: 270 days in each calendar year. -/
def minDaysPerYear : Nat := 270

/-- Source: DL 232/2005 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Reading A: the 270-day stay applies to all
listed categories; plus n.º 2 (equated foreigners) and n.º 3 (international instruments). -/
def legalResidentA (f : ResidenceFacts) : Bool :=
  ((f.national || f.residencePermit || f.protectedPerson) && decide (minDaysPerYear ≤ f.daysInYear))
    || f.validForeignTitle || f.treatyRule

/-- Source: DL 232/2005 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Reading B: the 270-day stay applies only to
refugees and stateless persons; plus equated foreigners (n.º 2) and international instruments (n.º 3). -/
def legalResidentB (f : ResidenceFacts) : Bool :=
  f.national || f.residencePermit || (f.protectedPerson && decide (minDaysPerYear ≤ f.daysInYear))
    || f.validForeignTitle || f.treatyRule

/-- Reading A is never more generous than reading B. -/
theorem art3_A_implies_B (f : ResidenceFacts) : legalResidentA f = true → legalResidentB f = true := by
  cases f with
  | mk n r p v d t =>
    cases n <;> cases r <;> cases p <;> cases v <;> cases t <;> simp [legalResidentA, legalResidentB]

/-- The readings part for a national (with no other title) who stays fewer than 270 days in the year. -/
theorem art3_readings_differ_national (d : Nat) (h : d < 270) :
    let f : ResidenceFacts := ⟨true, false, false, false, d, false⟩
    legalResidentA f = false ∧ legalResidentB f = true := by
  simp [legalResidentA, legalResidentB, minDaysPerYear]
  omega

/-- For a foreigner holding a valid title under the foreigners regime, the 270-day clause is irrelevant
under both readings (n.º 2). -/
theorem art3_equated_foreigner (f : ResidenceFacts) (h : f.validForeignTitle = true) :
    legalResidentA f = true ∧ legalResidentB f = true := by
  simp [legalResidentA, legalResidentB, h]

/-! ## Art. 5 — household -/

/-- Partner of the applicant. -/
inductive Partner where
  | none
  | spouse
  /-- união de facto, with its duration in months -/
  | unionDeFacto (months : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 232/2005 [corpo] art. 5 (vigor 1900-01-01). The partner belongs to the household if spouse, or
in união de facto for more than two years (> 24 months). -/
def partnerInHousehold : Partner → Bool
  | .none => false
  | .spouse => true
  | .unionDeFacto m => decide (24 < m)

/-- Source: DL 232/2005 [corpo] art. 5 (vigor 1900-01-01). Household size: the applicant plus the partner if
included. -/
def householdSize (p : Partner) : Nat := if partnerInHousehold p then 2 else 1

/-- Exactly two years of união de facto is not enough ("há mais de dois anos"). -/
theorem art5_two_years_exact_excluded : partnerInHousehold (.unionDeFacto 24) = false := by decide

/-! ## Art. 4 — conditions -/

/-- Facts for art. 4. Durations in months; money in cents. -/
structure Applicant where
  oldAgeOrSurvivorPensioner : Bool
  /-- titular da prestação social única -/
  psuHolder : Bool
  invalidityPensioner : Bool
  /-- titular da prestação social para a inclusão -/
  psiHolder : Bool
  /-- permanent incapacity for work certified under the special invalidity regime -/
  certifiedPermanentIncapacity : Bool
  ageYears : Nat
  national : Bool
  /-- last professional activity exercised abroad -/
  lastActivityAbroad : Bool
  residesNow : Bool
  /-- months of continuous residence immediately before the application -/
  residenceMonths : Nat
  /-- months between the award of the old-age/survivor/equivalent pension and the application -/
  monthsSincePensionAward : Nat
  resources : Cents
  /-- n.º 4 a)–c) -/
  authorisesFiscalBankAccess : Bool
  declaresOtherBenefits : Bool
  declaresCreditRights : Bool

/-- Source: DL 232/2005 [corpo] art. 4 n.º 1 d) (vigor 2026-08-14). Residence in the last six years (72 months). -/
def minResidenceMonths : Nat := 72

/-- Source: DL 232/2005 [corpo] art. 4 n.º 1 a) b) c) (vigor 2026-08-14). One of the alternative situations. -/
def situationABC (normalPensionAge : Nat) (a : Applicant) : Bool :=
  ((a.oldAgeOrSurvivorPensioner || a.psuHolder) && decide (normalPensionAge ≤ a.ageYears))
    || (a.invalidityPensioner && !a.psiHolder)
    || (a.psuHolder && a.certifiedPermanentIncapacity)

/-- Source: DL 232/2005 [corpo] art. 4 n.º 2 (vigor 2026-08-14). Exception to d) for nationals whose last
activity was abroad: reside now, have resided for as long as since the pension award, and the award was no more
than six years ago. -/
def returnException (a : Applicant) : Bool :=
  a.national && a.lastActivityAbroad && a.residesNow
    && decide (a.monthsSincePensionAward ≤ a.residenceMonths)
    && decide (a.monthsSincePensionAward ≤ minResidenceMonths)

/-- Source: DL 232/2005 [corpo] art. 4 n.º 1 d) (vigor 2026-08-14). Residence condition, with the n.º 2
exception. -/
def residenceOk (a : Applicant) : Bool :=
  decide (minResidenceMonths ≤ a.residenceMonths) || returnException a

/-- Source: DL 232/2005 [corpo] art. 4 n.º 1 e) (vigor 2026-08-14). Resources strictly below the reference value
of art. 9 (parameter). -/
def resourcesOk (referenceValue : Cents) (a : Applicant) : Bool := decide (a.resources < referenceValue)

/-- Source: DL 232/2005 [corpo] art. 4 n.º 4 (vigor 2026-08-14). Authorisation and declarations; by n.º 5 the
same is required of the partner included in the household (art. 5). -/
def declarationsOk (a : Applicant) (partner : Partner) (partnerDeclarations : Bool) : Bool :=
  a.authorisesFiscalBankAccess && a.declaresOtherBenefits && a.declaresCreditRights
    && (!partnerInHousehold partner || partnerDeclarations)

/-- Source: DL 232/2005 [corpo] art. 4 n.º 1 (vigor 2026-08-14). Recognition of the right to the CSI. -/
def eligible (normalPensionAge : Nat) (referenceValue : Cents) (a : Applicant) (partner : Partner)
    (partnerDeclarations : Bool) : Bool :=
  situationABC normalPensionAge a && residenceOk a && resourcesOk referenceValue a
    && declarationsOk a partner partnerDeclarations

/-- The n.º 2 exception never asks for more than six years of residence. -/
theorem art4_exception_never_stricter (a : Applicant) (h : returnException a = true) :
    a.monthsSincePensionAward ≤ minResidenceMonths := by
  simp [returnException] at h
  exact h.2

/-- Anyone with six years of residence meets d) regardless of the exception. -/
theorem art4_six_years_suffice (a : Applicant) (h : 72 ≤ a.residenceMonths) : residenceOk a = true := by
  simp [residenceOk, minResidenceMonths, h]

/-- An invalidity pensioner who holds the PSI is not covered by b). -/
theorem art4_b_excludes_psi (a : Applicant) (h : a.psiHolder = true) (hpsu : a.psuHolder = false)
    (hoa : a.oldAgeOrSurvivorPensioner = false) (n : Nat) : situationABC n a = false := by
  simp [situationABC, h, hpsu, hoa]

/-! ## Working days -/

/-- Monday–Friday and not a holiday. -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !holiday t

/-- The n-th working day after `t` (scanning at most `fuel` calendar days per step). -/
def addWorkingDays (holiday : Date → Bool) : Date → Nat → Date
  | t, 0 => t
  | t, n + 1 =>
    let rec next (u : Date) : Nat → Date
      | 0 => u.addDays 1
      | fuel + 1 => let v := u.addDays 1; if isWorkingDay holiday v then v else next v fuel
    addWorkingDays holiday (next t 366) n

/-! ## Art. 11 / 12 — suspension, resumption, loss -/

/-- Grounds of suspension (art. 11 n.º 1; c) revoked). -/
inductive SuspensionGround where
  /-- resources condition fails (art. 4 n.º 1 e), checked under art. 20) -/
  | resources
  /-- breach of art. 3 (residence) or art. 13 n.º 1 (duties) -/
  | residenceOrDuties
  /-- final custodial criminal sentence -/
  | custodialSentence
  deriving DecidableEq, Repr

/-- Source: DL 232/2005 [corpo] art. 11 n.º 2 (vigor 2026-08-14). Suspension starts the month after the facts. -/
def suspensionStart (factMonth : Nat) : Nat := factMonth + 1

/-- Source: DL 232/2005 [corpo] art. 11 n.º 3 (vigor 2026-08-14). A payment for month `m` is undue if it
falls at or after the suspension start. -/
def undulyPaid (factMonth m : Nat) : Bool := decide (suspensionStart factMonth ≤ m)

/-- Source: DL 232/2005 [corpo] art. 11 n.º 5 (vigor 2026-08-14). Deadline to notify the suspension and ask for
repayment: 30 working days after knowledge of the facts (n.º 4: no prior hearing). -/
def notificationDeadline (holiday : Date → Bool) (knowledge : Date) : Date :=
  addWorkingDays holiday knowledge 30

/-- Outcome of a suspension. -/
inductive SuspensionOutcome where
  | resumesAt (month : Nat)
  | ceasesAt (month : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 232/2005 [corpo] art. 12 a) (vigor 2019-09-07). The right ceases two years after the suspension
starts. -/
def lossMonth (factMonth : Nat) : Nat := suspensionStart factMonth + 24

/-- Source: DL 232/2005 [corpo] art. 11 n.º 6 (vigor 2026-08-14). Resumption the month after the suspending
situation ends (`ceaseMonth`, `none` if it never ends), subject to the loss under art. 12 a). -/
def suspensionOutcome (factMonth : Nat) (ceaseMonth : Option Nat) : SuspensionOutcome :=
  match ceaseMonth with
  | some c => if c + 1 < lossMonth factMonth then .resumesAt (c + 1) else .ceasesAt (lossMonth factMonth)
  | none => .ceasesAt (lossMonth factMonth)

/-- Source: DL 232/2005 [corpo] art. 12 (vigor 2019-09-07). Other grounds of loss ("designadamente"): death,
withdrawal, PSI award, accessory sanction. -/
def ceasesByEvent (death withdrawal psiAwarded accessorySanction : Bool) : Bool :=
  death || withdrawal || psiAwarded || accessorySanction

/-- Resumption always happens strictly before the loss month, and never before the suspension starts plus one. -/
theorem art11_resume_window (f c r : Nat) (h : suspensionOutcome f (some c) = .resumesAt r) :
    r < lossMonth f ∧ r = c + 1 := by
  simp only [suspensionOutcome] at h
  split at h
  · cases h; constructor <;> omega
  · cases h

/-- A suspension lasting the full two years ends in loss of the right. -/
theorem art12_long_suspension_ceases (f c : Nat) (h : lossMonth f ≤ c + 1) :
    suspensionOutcome f (some c) = .ceasesAt (lossMonth f) := by
  simp only [suspensionOutcome]
  rw [if_neg (by omega)]

/-! ## Art. 13 / 14 — duties and exercise of other rights -/

/-- Source: DL 232/2005 [corpo] art. 13 n.º 2 (vigor 2024-05-22). Duties of n.º 1 a)–b) must be met within 15
working days of the facts or of the notification. -/
def dutyDeadline (holiday : Date → Bool) (trigger : Date) : Date := addWorkingDays holiday trigger 15

/-- Source: DL 232/2005 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Working days to claim another social-security
benefit: 60, or the benefit's own period if longer. -/
def otherBenefitPeriod (regimePeriod : Option Nat) : Nat :=
  match regimePeriod with
  | some p => max 60 p
  | none => 60

/-- Source: DL 232/2005 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Working days to exercise credit rights against
third parties: 60 from the notification. -/
def creditRightsPeriod : Nat := 60

/-- Source: DL 232/2005 [corpo] art. 14 n.º 3 (vigor 1900-01-01). The managing entity is subrogated when the
titular has not exercised the right within the period. -/
def subrogated (period workingDaysElapsed : Nat) (exercised : Bool) : Bool :=
  !exercised && decide (period < workingDaysElapsed)

theorem art14_at_least_60 (p : Option Nat) : 60 ≤ otherBenefitPeriod p := by
  cases p with
  | none => simp [otherBenefitPeriod]
  | some q => exact Nat.le_max_left 60 q

/-! ## Art. 15 — accessory sanction -/

/-- Source: DL 232/2005 [corpo] art. 15 (vigor 1900-01-01). Deprivation of the benefit for up to two years
(24 months) may be imposed for false declarations when gravity and guilt justify it. -/
def sanctionAllowed (falseDeclarations justified : Bool) (months : Nat) : Bool :=
  falseDeclarations && justified && decide (0 < months) && decide (months ≤ 24)

/-! ## Art. 19 — payment -/

/-- Source: DL 232/2005 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Paid monthly, by reference to 12 months. -/
def annualAmount (monthly : Cents) : Cents := 12 * monthly

/-- Possible payees. -/
inductive Payee where
  | titular
  | legalRepresentative
  | assistant
  deriving DecidableEq, Repr

/-- Source: DL 232/2005 [corpo] art. 19 n.º 2 n.º 3 (vigor 1900-01-01). Payment to an assisting person or entity
only if deemed suitable and the titular is incapable awaiting a representative, or unable to receive it through
illness or institutionalisation. -/
def payeeAllowed (p : Payee) (idoneous incapableAwaitingRep unableIllOrInstitutionalised : Bool) : Bool :=
  match p with
  | .titular | .legalRepresentative => true
  | .assistant => idoneous && (incapableAwaitingRep || unableIllOrInstitutionalised)

/-! ## Art. 24 — progressive application -/

/-- Source: DL 232/2005 [corpo] art. 24 (vigor 2007-01-01). Minimum age by year: 80 in 2006, 70 in 2007, 65 in
2008 (d) revoked; no transitional age for other years). -/
def transitionalMinAge (y : Nat) : Option Nat :=
  if y = 2006 then some 80 else if y = 2007 then some 70 else if y = 2008 then some 65 else none

theorem art24_age_decreasing :
    transitionalMinAge 2006 = some 80 ∧ transitionalMinAge 2007 = some 70 ∧ transitionalMinAge 2008 = some 65
      ∧ ∀ y, 2008 < y → transitionalMinAge y = none := by
  refine ⟨rfl, rfl, rfl, ?_⟩
  intro y hy
  simp only [transitionalMinAge]
  rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]

end Law.Acts.DL_232_2005.P007
