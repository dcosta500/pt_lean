import Law.Common

/-!
# DL 66/2011: regime dos estágios profissionais, selected articles

## Articles formalized
* 3 (contrato de estágio): written form, two copies, the eight mandatory contents (a-h); violation of n.º 3 is a
  contra-ordenação grave.
* 4 (duração): ceiling of 12 months, extendable to 18 for mandatory stages giving access to a profession; default
  duration 12 months when neither law nor contract fixes it; violation grave.
* 5 (muito curta duração): at most 3 months, written contract with stated grounds; without grounds it is an ordinary
  stage and the subsidy waiver (n.º 5) is excluded; at most one such contract per pair; n.º 2, 3, 6 grave.
* 7 (orientação): one orientador for at most three trainees; n.º 5 displaces the regime for mandatory stages.
* 8 (subsídio de estágio): monthly floor (a parameter: the amount of CT art. 275 n.º 1 a), not read here), the four
  cases in which it is not due (per day), more favourable IRCT; violation of n.º 1 muito grave.
* 9 (subsídio de refeição e seguro): per stage day, equal to the workers' food allowance, alternative meal in kind,
  same exclusions as 8 n.º 2, work-accident insurance; n.º 1 and 4 grave.
* 11 (suspensão): promoter-side events up to one month, trainee-side events up to six months; return the next day.
* 12 (cessação): caducidade (term, impossibility, 30 days of absences of any kind not counting suspension, 5 days of
  unjustified absences), agreement, resolution with at least 15 days' notice by registered letter.
* 16: adaptation by the professional associations within 90 days of entry into force.
* 17: temporal application (stages starting after entry into force; mandatory stages from 90 days after).

## Modelling choices and readings
* Durations in whole months, absences and notice in days, dates as day numbers (`Date.toDays`).
* Fines: art. 14 only remits to CT arts. 548-566; the module records the severity class (`Severity`) of each
  violation, not amounts.
* The entry-into-force date of the DL is not in the DB text of this act; it is a parameter (`entry`).
* 8 n.º 2 is read per day of stage: a day's subsidy is due unless one of a)-d) applies. d) "faltas justificadas que
  excedam 15 dias" is read as: justified absences from the 16th cumulative one onwards. How the monthly amount is
  prorated per day is not stated and is left out.
* 8 n.º 3 and 9: a more favourable IRCT displaces the rule; modelled as a `Bool` that turns the exclusions off
  (the most favourable displacement possible).
* 11: what happens when the suspension cause lasts longer than the caps is not said; `suspends` is simply false
  outside the caps (the general rules of 12 then apply).
* 17 n.º 1 "após" is read strictly; 17 n.º 2 "que se iniciem 90 dias após" is read as starting on or after day 90.
  Mandatory stages starting in between are outside the DL (`mandatory_transition_gap`): a deliberate transition,
  aligned with the art. 16 adaptation deadline (`adaptation_deadline_eq_application`). Not a finding.
* 7 n.º 5: whether the remission displaces the three-trainee cap of n.º 1 for mandatory stages is not clear; flag
  `ownRulesDisplaceCap`.

## Notes (not findings)
* 5 n.º 5 says the subsidy may be waived "nos termos do artigo 8.º", but art. 8 has no waiver provision; read as a
  pointer to the subsidy of art. 8. Changes nothing.
* 12 n.º 2 d) always precedes c) for unjustified absences (5 < 30): `unjustified_cap_first`.
* Between the 16th and the 29th justified absence the trainee loses the subsidy but keeps the contract
  (`unpaid_but_alive`).

## Findings
None.

## Left out
The form/signature content of 3 n.º 3 beyond presence checks; the patrono rule of 7 n.º 2; the specific regulations
remitted to in 11 n.º 3 and 12 n.º 6.
-/

namespace Law.Acts.DL_66_2011.P007

open Law

/-- Severity classes used by the DL (fines themselves via CT arts. 548-566, art. 14). -/
inductive Severity | grave | muitoGrave
  deriving DecidableEq, Repr

/-! ## Article 3 -/

/-- The mandatory contents of the contract, art. 3 n.º 3 a)-h). -/
structure ContractContents where
  partiesIdSignaturesDomicile : Bool
  qualificationLevel : Bool
  durationAndStart : Bool
  areaAndTasks : Bool
  placeAndDailyWeeklyHours : Bool
  subsidyAndMealValues : Bool
  signingDate : Bool
  insurancePolicyCopy : Bool
  deriving DecidableEq, Repr

/-- The stage contract as concluded. -/
structure Contract where
  written : Bool
  copies : Nat
  contents : ContractContents
  deriving DecidableEq, Repr

/-- Source: DL 66/2011 [corpo] art. 3 n.º 3 (vigor 1900-01-01). All eight items a)-h) are in the contract. -/
def contentsComplete (c : ContractContents) : Bool :=
  c.partiesIdSignaturesDomicile && c.qualificationLevel && c.durationAndStart && c.areaAndTasks &&
  c.placeAndDailyWeeklyHours && c.subsidyAndMealValues && c.signingDate && c.insurancePolicyCopy

/-- Source: DL 66/2011 [corpo] art. 3 n.º 1-2 (vigor 1900-01-01). Written form, in two copies, one per party. -/
def formValid (k : Contract) : Bool := k.written && k.copies == 2

/-- Source: DL 66/2011 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Violation of n.º 3 is a contra-ordenação grave. -/
def art3Violation (k : Contract) : Option Severity :=
  if contentsComplete k.contents then none else some .grave

/-! ## Article 4 -/

/-- Source: DL 66/2011 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Maximum duration in months: 12, or up to 18 if
the stage is mandatory for a legally required professional qualification. -/
def maxMonths (mandatoryForProfession : Bool) : Nat := if mandatoryForProfession then 18 else 12

/-- Source: DL 66/2011 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Effective duration: the specific legal duration,
else the stipulated one, else 12 months (always within the n.º 1 ceiling: `legal`/`stipulated` are checked
separately by `durationLawful`). -/
def effectiveMonths (legal stipulated : Option Nat) : Nat :=
  match legal, stipulated with
  | some n, _ => n
  | none, some n => n
  | none, none => 12

/-- Source: DL 66/2011 [corpo] art. 4 n.º 1 e 3 (vigor 1900-01-01). Duration lawful; else contra-ordenação grave. -/
def durationLawful (mandatory : Bool) (months : Nat) : Bool := months ≤ maxMonths mandatory

/-- Source: DL 66/2011 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Severity of exceeding the ceiling. -/
def art4Violation (mandatory : Bool) (months : Nat) : Option Severity :=
  if durationLawful mandatory months then none else some .grave

/-- The default duration is lawful for every stage. -/
theorem default_within_ceiling (mand : Bool) : durationLawful mand (effectiveMonths none none) = true := by
  cases mand <;> decide

/-! ## Article 5 -/

/-- A proposed very short stage. -/
structure ShortStage where
  months : Nat
  writtenContract : Bool
  groundsStated : Bool
  /-- Earlier very-short-stage contracts between the same promoter and trainee. -/
  priorShortContracts : Nat
  deriving DecidableEq, Repr

/-- Source: DL 66/2011 [corpo] art. 5 n.º 1, 3-4 (vigor 1900-01-01). A stage counts as "muito curta duração" only
if it lasts at most three months and the contract states the grounds. -/
def isVeryShort (s : ShortStage) : Bool := s.months ≤ 3 && s.groundsStated

/-- Source: DL 66/2011 [corpo] art. 5 n.º 4-5 (vigor 1900-01-01). The stage subsidy may be waived only for a
genuine very short stage. -/
def subsidyWaivable (s : ShortStage) : Bool := isVeryShort s

/-- Source: DL 66/2011 [corpo] art. 5 n.º 2, 3, 6, 7 (vigor 1900-01-01). Grave infraction: no written contract,
no stated grounds, or a second very short contract between the same parties. -/
def art5Violation (s : ShortStage) : Option Severity :=
  if s.months ≤ 3 && (!s.writtenContract || !s.groundsStated || s.priorShortContracts ≥ 1) then some .grave
  else none

/-- Without stated grounds the subsidy can never be waived, whatever the duration. -/
theorem no_grounds_no_waiver (s : ShortStage) (h : s.groundsStated = false) :
    subsidyWaivable s = false := by
  simp [subsidyWaivable, isVeryShort, h]

/-! ## Article 7 -/

/-- Source: DL 66/2011 [corpo] art. 7 n.º 1, 4-5 (vigor 1900-01-01). The orientador's load is lawful if at most
three trainees; for mandatory stages the profession's own rules may displace this (flag). -/
def orientadorLoadOk (trainees : Nat) (mandatory ownRulesDisplaceCap : Bool) : Bool :=
  (mandatory && ownRulesDisplaceCap) || trainees ≤ 3

/-- Source: DL 66/2011 [corpo] art. 7 n.º 4 (vigor 1900-01-01). No orientador, or overload, or missing
orientation tasks (n.º 3 a-c), is a grave infraction. -/
def art7Violation (designated : Bool) (trainees : Nat) (mandatory displace tasksDone : Bool) :
    Option Severity :=
  if designated && orientadorLoadOk trainees mandatory displace && tasksDone then none else some .grave

/-! ## Articles 8 and 9 -/

/-- Status of one stage day for the purposes of art. 8 n.º 2. -/
inductive DayStatus
  | worked
  | suspended
  | unjustifiedAbsence
  /-- Justified absence; `accidentInsured`: due to an accident covered by the art. 9 n.º 4 insurance. -/
  | justifiedAbsence (accidentInsured : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 66/2011 [corpo] art. 8 n.º 2-3 (vigor 2023-05-01). Whether the stage subsidy is due for a day,
given the number of justified absences already taken before it; a more favourable IRCT removes the exclusions. -/
def subsidyDueOnDay (status : DayStatus) (priorJustified : Nat) (favourableIRCT : Bool) : Bool :=
  favourableIRCT ||
  match status with
  | .worked => true
  | .suspended => false
  | .unjustifiedAbsence => false
  | .justifiedAbsence insured => !insured && priorJustified < 15

/-- Source: DL 66/2011 [corpo] art. 8 n.º 1, 4 (vigor 2023-05-01). The monthly subsidy must reach the floor of
CT art. 275 n.º 1 a) (parameter `floor`); paying less is a muito grave infraction. -/
def art8Violation (paid floor : Cents) : Option Severity :=
  if paid < floor then some .muitoGrave else none

/-- Meal arrangement under art. 9 n.º 1-2. -/
inductive Meal | allowance | inKind
  deriving DecidableEq, Repr

/-- Source: DL 66/2011 [corpo] art. 9 n.º 1-3 (vigor 2023-05-01). Meal allowance due for a day: the workers'
food allowance, unless the trainee chose meals in kind (allowed only if that is the practice for workers) or an
art. 8 n.º 2 exclusion applies. -/
def mealAllowanceForDay (workersAllowance : Cents) (choice : Meal) (inKindIsPractice : Bool)
    (status : DayStatus) (priorJustified : Nat) (favourableIRCT : Bool) : Cents :=
  if choice = .inKind && inKindIsPractice then 0
  else if subsidyDueOnDay status priorJustified favourableIRCT then workersAllowance else 0

/-- Source: DL 66/2011 [corpo] art. 9 n.º 4-5 (vigor 2023-05-01). Failing to pay the meal allowance or to take out
work-accident insurance is a grave infraction. -/
def art9Violation (mealPaidAsDue insured : Bool) : Option Severity :=
  if mealPaidAsDue && insured then none else some .grave

/-- Meals in kind cannot be imposed where they are not the practice: the allowance is then paid. -/
theorem inKind_requires_practice (w : Cents) (st : DayStatus) (p : Nat) (f : Bool) :
    mealAllowanceForDay w .inKind false st p f = mealAllowanceForDay w .allowance false st p f := by
  simp [mealAllowanceForDay]

/-! ## Article 11 -/

/-- Cause of suspension. -/
inductive SuspCause | promoter | trainee
  deriving DecidableEq, Repr

/-- Source: DL 66/2011 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The contract is suspended for a promoter-side
event of at most one month or a trainee-side event (illness, parenthood…) of at most six months. -/
def suspends (c : SuspCause) (months : Nat) : Bool :=
  match c with
  | .promoter => months ≤ 1
  | .trainee => months ≤ 6

/-- Source: DL 66/2011 [corpo] art. 11 n.º 2 (vigor 1900-01-01). After a trainee-side impediment ends on day `e`,
the trainee must present himself on day `e + 1`. -/
def returnDay (impedimentEnd : Nat) : Nat := impedimentEnd + 1

/-! ## Article 12 -/

/-- Absence counters, excluding days of suspension under art. 11 (art. 12 n.º 3). -/
structure Absences where
  justified : Nat
  unjustified : Nat
  deriving DecidableEq, Repr

/-- Source: DL 66/2011 [corpo] art. 12 n.º 2 c)-d), 3 (vigor 1900-01-01). Grounds for caducidade by absences
(written communication to the trainee still required): 30 days of absences of any kind, or 5 unjustified. -/
def caducityByAbsences (a : Absences) : Bool := a.justified + a.unjustified ≥ 30 || a.unjustified ≥ 5

/-- Source: DL 66/2011 [corpo] art. 12 n.º 2 a)-b) (vigor 1900-01-01). Caducidade: term elapsed (also for
mandatory stages) or supervening absolute and definitive impossibility, or absences. -/
def caducity (monthsElapsed duration : Nat) (impossible : Bool) (a : Absences) : Bool :=
  monthsElapsed ≥ duration || impossible || caducityByAbsences a

/-- Source: DL 66/2011 [corpo] art. 12 n.º 5 (vigor 1900-01-01). Resolution by either party: registered letter
received at least 15 days before the end date (unless specific regulation provides otherwise). -/
def resolutionValid (registeredLetter : Bool) (sentDay endDay : Nat) (specificRegOverrides : Bool) : Bool :=
  specificRegOverrides || (registeredLetter && sentDay + 15 ≤ endDay)

/-- Source: DL 66/2011 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Termination by agreement: signed by both, stating
the date of the agreement and the date it takes effect. -/
def agreementValid (signedByBoth statesAgreementDate statesEffectDate : Bool) : Bool :=
  signedByBoth && statesAgreementDate && statesEffectDate

/-- Five unjustified absences end the contract whatever the justified count; ground c) alone would need 30. -/
theorem unjustified_cap_first (j u : Nat) (h : 5 ≤ u) : caducityByAbsences ⟨j, u⟩ = true := by
  simp [caducityByAbsences]; omega

/-- Between the 16th and the 29th justified absence (no unjustified ones) the subsidy is lost but the contract
survives. -/
theorem unpaid_but_alive (j : Nat) (h1 : 15 ≤ j) (h2 : j < 29) :
    subsidyDueOnDay (.justifiedAbsence false) j false = false ∧
    caducityByAbsences ⟨j + 1, 0⟩ = false := by
  constructor
  · simp [subsidyDueOnDay]; omega
  · simp [caducityByAbsences]; omega

/-! ## Articles 16 and 17 -/

/-- Source: DL 66/2011 [corpo] art. 16 (vigor 1900-01-01). Last day for the professional associations to adapt
their stage regulations: 90 days after entry into force (`entry` as a day number). -/
def adaptationDeadline (entry : Nat) : Nat := entry + 90

/-- Source: DL 66/2011 [corpo] art. 17 n.º 1-2 (vigor 1900-01-01). Whether the DL applies to a stage starting on
day `start`: after entry into force; for mandatory stages, from 90 days after it. -/
def applies (entry start : Nat) (mandatory : Bool) : Bool :=
  if mandatory then entry + 90 ≤ start else entry < start

/-- The DL starts governing mandatory stages exactly on the art. 16 adaptation deadline. -/
theorem adaptation_deadline_eq_application (entry start : Nat) :
    applies entry start true = decide (adaptationDeadline entry ≤ start) := by
  simp [applies, adaptationDeadline]

/-- Mandatory stages starting in the first 89 days after entry into force are outside the DL, while an ordinary
stage starting the same day is inside. -/
theorem mandatory_transition_gap (entry start : Nat) (h1 : entry < start) (h2 : start < entry + 90) :
    applies entry start true = false ∧ applies entry start false = true := by
  simp [applies]; omega

end Law.Acts.DL_66_2011.P007
