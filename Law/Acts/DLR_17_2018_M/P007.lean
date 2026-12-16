import Law.Common

/-!
# DLR 17/2018/M — Madeira special career of forest sapper (sapador florestal), batch 007

## Articles formalized ([decreto])
5 (recruitment: compulsory schooling, LTFP art. 17 requirements, age ≤ 28 completed in the year of the
procedure, licence for categories a) and b) shown at the constitution of the bond; compulsory selection methods;
1-year experimental period, success with ≥ 12 on the 0–20 scale),
6 (training course of at least six months during the experimental period),
7 (3-year compulsory stay from the approved end of the course; release by refund; no refund on just-cause
termination or unlawful dismissal without reinstatement),
8 (one coordinator per team of five including him; 2-year renewable commissions; coordinator supplement of
25 % of the regional RMMG, kept only in three absences; general coordinator at level 42 of the TRU, eligibility,
option for the base pay of origin capped by the base salary of the President of the Regional Government),
9 (substitution only for absences expected to last more than 60 days; cessation; full remuneration),
10 (every day is a normal working day; monthly schedule posted ≥ one week before, rest on Saturday + Sunday at
least once a month; changes notified ≥ one week before unless manifestly impossible),
11 (coordinators exempt from working-time limits; no supplement for that exemption),
20 (risk supplement 130,00 € × 12 per year, kept only in three absences),
20-A (hardship supplement 115,00 € × 12 per year, effective from 2026-01-01),
22 (portarias of arts. 5, 6 and 15 due within one year of entry into force).

Nothing triaged.

## Data taken from outside the batch (read from the DB in this session)
* Art. 23: the act enters into force on the day after publication; publication date 2018-08-20 is the DR
  reference of the act in the DB (DR n.º 159/2018, Série I de 2018-08-20).

## Modelling choices and readings
* Money in integer cents. RMMG of the Region, the TRU level-42 amount, the President's base salary and the
  base pay of origin are parameters.
* Art. 5 n.º 1 "idade igual ou inferior a 28 anos, completados no ano do procedimento" is read as the age
  reached during the calendar year of the procedure: `procYear - birthYear ≤ 28`.
* Art. 5 n.º 3 categories a) and b) are encoded as two Bool inputs (the descriptions match B and C1 of the
  national licence rules, but the act does not name them; we do not rely on that).
* Art. 5 n.º 7 and art. 6 n.º 1: success of the experimental period requires a final score ≥ 12 and the
  course approval that art. 6 n.º 1 makes compulsory ("obrigatória a frequência e aproveitamento").
* Months are counted as whole months; one year = 12 months; one week = 7 days.
* Art. 8 n.º 1 "um coordenador por cada equipa de cinco sapadores florestais, incluindo aquele" is read as a
  maximum of `n / 5` coordinators for `n` sapadores (floor).
* Art. 8 n.º 12: the President's base-salary cap is applied to the opted pay of origin, the only pay the
  sentence speaks of; "outro limite legalmente aplicável" is an optional further cap input.
* Art. 11 n.º 3 (recovery rest) is judgment-based and left as text.

## Findings
none.

## Notes (not findings)
* Art. 8 n.º 5 and art. 20 n.º 2 list the same three absences; a coordinator keeps the coordinator supplement
  exactly when he keeps the risk supplement (`coordinator_supplement_iff_risk`).
* Art. 20 n.º 1 grants the risk supplement to the general coordinator too, while art. 20-A n.º 1 grants the
  hardship supplement only to workers "integrados na carreira especial de sapador florestal"; the general
  coordinator is recruited from grade-3 careers (art. 8 n.º 8) and so is outside 20-A unless he belongs to the
  career (`general_coordinator_risk_not_hardship`). This looks deliberate and is not reported as a finding.
* Art. 5 n.º 1 age cliff: a candidate who is still 28 on the application day but turns 29 later that year is
  excluded (`age_counted_by_year`).
* The 6-month course fits in the 12-month experimental period (`course_fits_probation`), so the 3-year stay of
  art. 7 can start before the end of the experimental period.
* Art. 22 is spent: the one-year deadline (2019-08-21) lies before the DB snapshot (`portaria_deadline_past`).
* Art. 5 n.º 3 c) is revoked.
-/

namespace Law.Acts.DLR_17_2018_M.P007

open Law

/-! ## Art. 5 — Recruitment -/

/-- Source: DLR 17/2018/M [decreto] art. 5 n.º 1 (vigor 2023-08-01). Maximum age, counted in the year of the procedure. -/
def maxAge : Nat := 28

/-- Source: DLR 17/2018/M [decreto] art. 5 n.º 1 (vigor 2023-08-01). Age "completados no ano do procedimento" within the limit. -/
def ageOk (birthYear procYear : Nat) : Bool := procYear - birthYear ≤ maxAge

/-- Candidate data relevant to art. 5. -/
structure Candidate where
  compulsorySchooling : Bool
  ltfpArt17Requirements : Bool
  birthYear : Nat
  licenceCatA : Bool   -- art. 5 n.º 3 a)
  licenceCatB : Bool   -- art. 5 n.º 3 b)
  licenceShownAtConstitution : Bool  -- art. 5 n.º 4

/-- Source: DLR 17/2018/M [decreto] art. 5 n.º 1 (vigor 2023-08-01). Admission requirements to the competition. -/
def admissible (c : Candidate) (procYear : Nat) : Bool :=
  c.compulsorySchooling && c.ltfpArt17Requirements && ageOk c.birthYear procYear

/-- Source: DLR 17/2018/M [decreto] art. 5 n.º 2 (vigor 2023-08-01). Compulsory selection methods are present. -/
def selectionMethodsOk (psychologicalAssessment physicalTests : Bool) : Bool :=
  psychologicalAssessment && physicalTests

/-- Source: DLR 17/2018/M [decreto] art. 5 n.º 3 (vigor 2023-08-01). Licence for categories a) and b) (n.º 4: proven at constitution of the bond). -/
def licenceOk (c : Candidate) : Bool :=
  c.licenceCatA && c.licenceCatB && c.licenceShownAtConstitution

/-- Source: DLR 17/2018/M [decreto] art. 5 n.º 1 (vigor 2023-08-01). The bond can be constituted: admitted, selected, licensed. -/
def canConstituteBond (c : Candidate) (procYear : Nat) (selected psych phys : Bool) : Bool :=
  admissible c procYear && selectionMethodsOk psych phys && selected && licenceOk c

/-- Source: DLR 17/2018/M [decreto] art. 5 n.º 5 (vigor 2023-08-01). Experimental period length in months (one year). -/
def probationMonths : Nat := 12

/-- Source: DLR 17/2018/M [decreto] art. 5 n.º 7 (vigor 2023-08-01). Pass mark on the 0–20 scale. -/
def passMark : Nat := 12

/-- Source: DLR 17/2018/M [decreto] art. 5 n.º 7 (vigor 2023-08-01). Experimental period succeeded (score ≤ 20 assumed; course approval per art. 6 n.º 1). -/
def probationPassed (score : Nat) (courseApproved : Bool) : Bool :=
  score ≤ 20 && passMark ≤ score && courseApproved

/-- Age is counted by calendar year: turning 29 at any point of the procedure year excludes. -/
theorem age_counted_by_year (b p : Nat) (h : p = b + 29) : ageOk b p = false := by
  simp [ageOk, maxAge]; omega

theorem age_ok_iff (b p : Nat) (h : b ≤ p) : ageOk b p = true ↔ p ≤ b + 28 := by
  simp [ageOk, maxAge]; omega

/-- Without the licence (either category) no bond is constituted, whatever the score. -/
theorem no_bond_without_licence (c : Candidate) (y : Nat) (s p q : Bool)
    (h : c.licenceCatA = false ∨ c.licenceCatB = false) : canConstituteBond c y s p q = false := by
  rcases h with h | h <;> simp [canConstituteBond, licenceOk, h]

/-! ## Art. 6 — Training -/

/-- Source: DLR 17/2018/M [decreto] art. 6 n.º 1 (vigor 1900-01-01). Minimum course length in months during the experimental period. -/
def minCourseMonths : Nat := 6

/-- Source: DLR 17/2018/M [decreto] art. 6 n.º 1 (vigor 1900-01-01). Course valid: theoretical and practical parts, ≥ 6 months, within the experimental period. -/
def courseValid (months startMonth : Nat) (theory practice : Bool) : Bool :=
  theory && practice && minCourseMonths ≤ months && startMonth + months ≤ probationMonths

theorem course_fits_probation : courseValid minCourseMonths 0 true true = true := by decide

/-- A course can start no later than month 6 of the experimental period. -/
theorem course_latest_start (m s : Nat) (t p : Bool) (h : courseValid m s t p = true) : s ≤ 6 := by
  simp [courseValid, minCourseMonths, probationMonths] at h; omega

/-! ## Art. 7 — Compulsory stay -/

/-- Source: DLR 17/2018/M [decreto] art. 7 n.º 1 (vigor 1900-01-01). Minimum stay in years, from the approved end of the course. -/
def stayYears : Nat := 3

/-- Source: DLR 17/2018/M [decreto] art. 7 n.º 1 (vigor 1900-01-01). End date of the stay (anniversary of the course end). -/
def stayEnd (courseEnd : Date) : Date := ⟨courseEnd.y + stayYears, courseEnd.m, courseEnd.d⟩

/-- How the bond ended, for art. 7. -/
inductive Exit where
  | workerResigns          -- worker ends the bond, no just cause
  | workerJustCause        -- art. 7 n.º 3, first case
  | unlawfulDismissalNoReinstatement  -- art. 7 n.º 3, second case
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 17/2018/M [decreto] art. 7 n.º 2 (vigor 1900-01-01). Refund due (course cost) when the worker leaves before the stay ends; none under n.º 3. -/
def refundDue (courseEnd exitDate : Date) (e : Exit) (courseCost : Cents) : Cents :=
  if exitDate < stayEnd courseEnd then
    match e with
    | .workerResigns => courseCost
    | .workerJustCause => 0
    | .unlawfulDismissalNoReinstatement => 0
    | .other => 0
  else 0

theorem no_refund_just_cause (c x : Date) (k : Cents) :
    refundDue c x .workerJustCause k = 0 := by
  unfold refundDue; split <;> rfl

theorem no_refund_after_stay (c x : Date) (e : Exit) (k : Cents) (h : ¬ x < stayEnd c) :
    refundDue c x e k = 0 := by
  simp [refundDue, h]

/-! ## Art. 8 — Coordinators -/

/-- Source: DLR 17/2018/M [decreto] art. 8 n.º 1 (vigor 2023-08-01). Maximum coordinators for `n` sapadores (one per team of five, including him). -/
def maxCoordinators (n : Nat) : Nat := n / 5

/-- Source: DLR 17/2018/M [decreto] art. 8 n.º 2 (vigor 2023-08-01). Commission length in years (also n.º 8 for the general coordinator). -/
def commissionYears : Nat := 2

/-- Source: DLR 17/2018/M [decreto] art. 8 n.º 3 (vigor 2023-08-01). The commission is renewed for 2 years only on an express will manifested before its end (also n.º 9). -/
def renewed (expressWillBeforeEnd proposalByPresidentIFCN : Bool) : Bool :=
  expressWillBeforeEnd && proposalByPresidentIFCN

/-- Source: DLR 17/2018/M [decreto] art. 8 n.º 2 (vigor 2023-08-01). Coordinator eligibility: indefinite public bond, member of the sapador career. -/
def coordinatorEligible (indefiniteBond inSapadorCareer : Bool) : Bool :=
  indefiniteBond && inSapadorCareer

/-- Source: DLR 17/2018/M [decreto] art. 8 n.º 4 (vigor 2023-08-01). Coordinator monthly supplement: 25 % of the regional RMMG (exact, in 10⁻⁵ cent). -/
def coordinatorSupplementScaled (rmmg : Cents) : Int := scaled rmmg 25000

/-- Absence types relevant to arts. 8 n.º 5 and 20 n.º 2. -/
inductive Absence where
  | holidays
  | workAccidentOrOccupationalDisease
  | prophylacticIsolation
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 17/2018/M [decreto] art. 8 n.º 5 (vigor 2023-08-01). Absences that keep the coordinator supplement. -/
def keepsCoordinatorSupplement : Absence → Bool
  | .holidays => true
  | .workAccidentOrOccupationalDisease => true
  | .prophylacticIsolation => true
  | .other => false

/-- Source: DLR 17/2018/M [decreto] art. 8 n.º 8 (vigor 2023-08-01). General coordinator eligibility. -/
def generalCoordinatorEligible (indefiniteBond grade3Career degreeInForestry evalAtLeastAdequate : Bool) : Bool :=
  indefiniteBond && grade3Career && degreeInForestry && evalAtLeastAdequate

/-- Source: DLR 17/2018/M [decreto] art. 8 n.º 12 (vigor 2023-08-01). General coordinator pay: TRU level 42 (n.º 6), or opted base pay of origin capped by the President's base salary and any other cap. -/
def generalCoordinatorPay (level42 originPay presidentBase : Cents) (otherCap : Option Cents)
    (optsForOrigin : Bool) : Cents :=
  if optsForOrigin then
    let c := min originPay presidentBase
    match otherCap with
    | some k => min c k
    | none => c
  else level42

theorem opted_pay_capped (l o p : Cents) (k : Option Cents) :
    generalCoordinatorPay l o p k true ≤ p := by
  unfold generalCoordinatorPay
  unfold Cents at *
  cases k <;> simp only [ite_true] <;> omega

theorem max_coordinators_small_team (n : Nat) (h : n < 5) : maxCoordinators n = 0 := by
  unfold maxCoordinators; omega

/-! ## Art. 9 — Substitution -/

/-- Source: DLR 17/2018/M [decreto] art. 9 n.º 1 (vigor 1900-01-01). Threshold in days the absence must be expected to exceed. -/
def substitutionThresholdDays : Nat := 60

/-- Source: DLR 17/2018/M [decreto] art. 9 n.º 1 (vigor 1900-01-01). Substitution allowed: expected absence > 60 days and the appointment requirements met (n.º 2). -/
def substitutionAllowed (expectedAbsenceDays : Nat) (meetsRequirements : Bool) : Bool :=
  substitutionThresholdDays < expectedAbsenceDays && meetsRequirements

/-- Source: DLR 17/2018/M [decreto] art. 9 n.º 3 (vigor 1900-01-01). Substitution ends on the holder's return, a decision of the competent entity, or a granted request (n.º 4). -/
def substitutionEnds (holderReturns competentDecision requestGranted : Bool) : Bool :=
  holderReturns || competentDecision || requestGranted

/-- Source: DLR 17/2018/M [decreto] art. 9 n.º 6 (vigor 1900-01-01). The substitute receives the full remuneration of the post. -/
def substitutePay (postPay : Cents) : Cents := postPay

theorem no_substitution_at_60 (r : Bool) : substitutionAllowed 60 r = false := by decide +revert

/-! ## Art. 10 — Working time -/

/-- Source: DLR 17/2018/M [decreto] art. 10 n.º 3 (vigor 1900-01-01). Minimum notice in days for posting the monthly schedule (also n.º 4 for changes). -/
def scheduleNoticeDays : Nat := 7

/-- Source: DLR 17/2018/M [decreto] art. 10 n.º 3 (vigor 1900-01-01). Monthly schedule lawful: posted ≥ 1 week ahead, at least one Saturday+Sunday rest per month. -/
def scheduleOk (noticeDays weekendRestsInMonth : Nat) : Bool :=
  scheduleNoticeDays ≤ noticeDays && 1 ≤ weekendRestsInMonth

/-- Source: DLR 17/2018/M [decreto] art. 10 n.º 4 (vigor 1900-01-01). A schedule change lawful: exceptional case, ≥ 1 week notice unless manifestly impossible. -/
def changeOk (exceptional : Bool) (noticeDays : Nat) (manifestlyImpossible : Bool) : Bool :=
  exceptional && (scheduleNoticeDays ≤ noticeDays || manifestlyImpossible)

/-- Source: DLR 17/2018/M [decreto] art. 10 n.º 2 (vigor 1900-01-01). Every weekday, weekend day and holiday is a normal working day. -/
def normalWorkingDay (_weekday : Nat) (_holiday : Bool) : Bool := true

/-! ## Art. 11 — Working-time exemption -/

/-- Source: DLR 17/2018/M [decreto] art. 11 n.º 2 (vigor 1900-01-01). Coordinators and the general coordinator are exempt from the maximum normal working-time limits. -/
def exemptFromLimits (isCoordinator isGeneralCoordinator : Bool) : Bool :=
  isCoordinator || isGeneralCoordinator

/-- Source: DLR 17/2018/M [decreto] art. 11 n.º 4 (vigor 1900-01-01). Supplement for that exemption: none. -/
def exemptionSupplement (_isCoordinator _isGeneralCoordinator : Bool) : Cents := 0

/-! ## Arts. 20 and 20-A — Supplements -/

/-- Source: DLR 17/2018/M [decreto] art. 20 n.º 1 (vigor 1900-01-01). Monthly risk supplement (before updates). -/
def riskMonthly : Cents := 13000

/-- Source: DLR 17/2018/M [decreto] art. 20 n.º 1 (vigor 1900-01-01). Beneficiaries: career members, coordinators and the general coordinator. -/
def riskEntitled (inCareer isCoordinator isGeneralCoordinator : Bool) : Bool :=
  inCareer || isCoordinator || isGeneralCoordinator

/-- Source: DLR 17/2018/M [decreto] art. 20 n.º 2 (vigor 1900-01-01). Absences that keep the risk supplement. -/
def keepsRisk : Absence → Bool
  | .holidays => true
  | .workAccidentOrOccupationalDisease => true
  | .prophylacticIsolation => true
  | .other => false

/-- Source: DLR 17/2018/M [decreto] art. 20 n.º 1 (vigor 1900-01-01). Annual risk supplement: 12 payments. -/
def riskAnnual (monthly : Cents) : Cents := 12 * monthly

/-- Source: DLR 17/2018/M [decreto] art. 20-A n.º 1 (vigor 2025-12-31). Monthly hardship supplement. -/
def hardshipMonthly : Cents := 11500

/-- Source: DLR 17/2018/M [decreto] art. 20-A n.º 2 (vigor 2025-12-31). Date from which the hardship supplement is due. -/
def hardshipStart : Date := ⟨2026, 1, 1⟩

/-- Source: DLR 17/2018/M [decreto] art. 20-A n.º 1 (vigor 2025-12-31). Hardship supplement for a month starting at `d`: career members only, from 2026-01-01. -/
def hardshipDue (inCareer : Bool) (d : Date) : Cents :=
  if inCareer && decide (hardshipStart ≤ d) then hardshipMonthly else 0

theorem coordinator_supplement_iff_risk (a : Absence) :
    keepsCoordinatorSupplement a = keepsRisk a := by cases a <;> rfl

theorem general_coordinator_risk_not_hardship (d : Date) :
    riskEntitled false false true = true ∧ hardshipDue false d = 0 := by
  simp [riskEntitled, hardshipDue]

theorem risk_annual_value : riskAnnual riskMonthly = 156000 := by decide

theorem hardship_none_in_2025 (b : Bool) : hardshipDue b ⟨2025, 12, 1⟩ = 0 := by
  cases b <;> decide

/-! ## Art. 22 — Transitional deadline -/

/-- Source: DLR 17/2018/M [decreto] art. 23 (vigor 1900-01-01). Entry into force: day after publication (2018-08-20). -/
def entryIntoForce : Date := Date.addDays ⟨2018, 8, 20⟩ 1

/-- Source: DLR 17/2018/M [decreto] art. 22 (vigor 1900-01-01). Deadline for the portarias of arts. 5, 6 and 15: one year from entry into force. -/
def portariaDeadline : Date := ⟨entryIntoForce.y + 1, entryIntoForce.m, entryIntoForce.d⟩

theorem portaria_deadline_value : portariaDeadline = ⟨2019, 8, 21⟩ := by decide

theorem portaria_deadline_past : portariaDeadline < snapshot := by decide

end Law.Acts.DLR_17_2018_M.P007
