import Law.Common

/-!
# DLR 15/2018/M — Madeira special career of green-space technician (técnico de espaços verdes), batch 007

## Articles formalized ([decreto])
3 (two categories; posts of "encarregado" only where at least 5 technicians must be coordinated),
8 (recruitment: compulsory schooling, LTFP art. 17 requirements, age ≤ 40 completed in the year of the
procedure; 1-year experimental period, success with ≥ 12 on the 0–20 scale),
9 (training course of at least six months, theory + practice, during the experimental period; continuous
training provided by the service or an accredited entity),
10 (3-year compulsory stay from the approved end of the course; release by refund of the course cost; no refund
on just-cause termination or unlawful dismissal without reinstatement),
11 (recruitment of "encarregado": ≥ 6 years of effective service in the category, assessment ≥ adequado over
that period; no experimental period),
12 (every day is a normal working day; monthly schedule posted ≥ one week before, rest on Saturday + Sunday at
least once a month; changes only in exceptional cases, notified ≥ one week before unless manifestly impossible),
19-A (hardship supplement 100,00 € × 12 per year, kept only in three absences),
20 (transition: more than 5 years of green-space work and ≥ 35 hours of training; prior service counts for
the "encarregado" recruitment),
21 (repositioning on transition: next position above current pay; one extra position if the gain is below
28,00 €; floor at the first position, TRU level 4),
23 (portarias of arts. 8, 9 and 16 due within one year of entry into force).

Nothing triaged.

## Data taken from outside the batch (read from the DB in this session)
* Art. 24: the act enters into force "no primeiro dia do terceiro mês seguinte ao da sua publicação";
  publication date 2018-08-20 is the DR reference of the act in the DB (DR n.º 159/2018, Série I de 2018-08-20).

## Modelling choices and readings
* Money in integer cents. The TRU amounts of the category's positions and the course cost are parameters.
* Art. 8 n.º 1 "idade igual ou inferior a 40 anos, completados no ano do procedimento" is read as the age
  reached during the calendar year of the procedure: `procYear - birthYear ≤ 40`.
* Art. 8 n.º 4 and art. 9 n.º 1: success of the experimental period requires a final score ≥ 12 and the course
  approval that art. 9 n.º 1 makes compulsory ("obrigatória a frequência e aproveitamento").
* Art. 21 is modelled on the ascending list of the category's position amounts (first = TRU level 4, so n.º 3's
  floor is built in): n.º 1 takes the first position paying strictly more than the current base pay; n.º 2 moves
  one position up if the gain is below 2 800 cents and a further position exists. If the current pay is at or above
  every position, the article gives no target (`reposition = none`). n.º 4 (payment schedule by reference to
  Lei 114/2017 art. 18 n.º 8) is not modelled.
* Art. 19-A amount is the base value; the updates by the regional supplements diploma are a parameter (`monthly`).
* Months are whole months; one year = 12 months; one week = 7 days.

## Findings
none.

## Notes (not findings)
* Art. 19-A in the DB carries a second "2 -" ("A alteração aprovada nos termos do número anterior entra em
  vigor …"), which is text of the amending act merged into the article: a DB artefact, ignored.
* Art. 21 n.º 2 cliff: one cent more of base pay can move a worker a whole position up
  (`reposition_cliff`); final pay is still strictly above the current pay (`reposition_above_base`).
* Art. 21 n.º 2 bumps only once: the gain after the bump is not guaranteed to reach 28,00 € (depends on the TRU).
* Art. 20 requires "há mais de 5 anos" (strict): exactly 5 years does not qualify (`transition_strict_five`).
* Art. 10: the refund is the full course cost, not prorated, up to the last day of the stay (`refund_not_prorated`).
* The 6-month course fits in the 12-month experimental period (`course_fits_probation`).
* Art. 23 is spent: the one-year deadline (2019-11-01) lies before the DB snapshot (`portaria_deadline_past`).
-/

namespace Law.Acts.DLR_15_2018_M.P007

open Law

/-! ## Art. 3 — Career structure -/

/-- The two categories of the career. -/
inductive Category where
  | technician
  | foreman   -- técnico de espaços verdes encarregado
  deriving DecidableEq, Repr

/-- Source: DLR 15/2018/M [decreto] art. 3 n.º 2 (vigor 1900-01-01). Minimum number of technicians to coordinate for a foreman post. -/
def minCoordinated : Nat := 5

/-- Source: DLR 15/2018/M [decreto] art. 3 n.º 2 (vigor 1900-01-01). A foreman post may be provided in the staff map only if ≥ 5 technicians must be coordinated. -/
def foremanPostAllowed (techniciansToCoordinate : Nat) : Bool := minCoordinated ≤ techniciansToCoordinate

/-! ## Art. 8 — Recruitment as technician -/

/-- Source: DLR 15/2018/M [decreto] art. 8 n.º 1 (vigor 1900-01-01). Maximum age, counted in the year of the procedure. -/
def maxAge : Nat := 40

/-- Source: DLR 15/2018/M [decreto] art. 8 n.º 1 (vigor 1900-01-01). Age "completados no ano do procedimento" within the limit. -/
def ageOk (birthYear procYear : Nat) : Bool := procYear - birthYear ≤ maxAge

/-- Source: DLR 15/2018/M [decreto] art. 8 n.º 1 (vigor 1900-01-01). Admission: compulsory schooling, LTFP art. 17 requirements, age; bond constituted in the technician category after a competition. -/
def admissible (compulsorySchooling ltfpArt17 : Bool) (birthYear procYear : Nat) : Bool :=
  compulsorySchooling && ltfpArt17 && ageOk birthYear procYear

/-- Source: DLR 15/2018/M [decreto] art. 8 n.º 2 (vigor 1900-01-01). Experimental period length in months (one year). -/
def probationMonths : Nat := 12

/-- Source: DLR 15/2018/M [decreto] art. 8 n.º 4 (vigor 1900-01-01). Pass mark on the 0–20 scale. -/
def passMark : Nat := 12

/-- Source: DLR 15/2018/M [decreto] art. 8 n.º 4 (vigor 1900-01-01). Experimental period succeeded (score on 0–20; course approval per art. 8 n.º 3 a) and art. 9 n.º 1). -/
def probationPassed (score : Nat) (courseApproved : Bool) : Bool :=
  score ≤ 20 && passMark ≤ score && courseApproved

theorem age_counted_by_year (b p : Nat) (h : p = b + 41) : ageOk b p = false := by
  simp [ageOk, maxAge]; omega

theorem probation_needs_course (s : Nat) : probationPassed s false = false := by
  simp [probationPassed]

/-! ## Art. 9 — Training -/

/-- Source: DLR 15/2018/M [decreto] art. 9 n.º 1 (vigor 1900-01-01). Minimum course length in months during the experimental period. -/
def minCourseMonths : Nat := 6

/-- Source: DLR 15/2018/M [decreto] art. 9 n.º 1 (vigor 1900-01-01). Course valid: theoretical and practical parts, ≥ 6 months, within the experimental period. -/
def courseValid (months startMonth : Nat) (theory practice : Bool) : Bool :=
  theory && practice && minCourseMonths ≤ months && startMonth + months ≤ probationMonths

/-- Source: DLR 15/2018/M [decreto] art. 9 n.º 3 (vigor 1900-01-01). Training (n.os 1–2) is lawfully provided by the service itself or an accredited entity. -/
def trainingProviderOk (byService byAccreditedEntity : Bool) : Bool := byService || byAccreditedEntity

theorem course_fits_probation : courseValid minCourseMonths 0 true true = true := by decide

theorem course_latest_start (m s : Nat) (t p : Bool) (h : courseValid m s t p = true) : s ≤ 6 := by
  simp [courseValid, minCourseMonths, probationMonths] at h; omega

/-! ## Art. 10 — Compulsory stay -/

/-- Source: DLR 15/2018/M [decreto] art. 10 n.º 1 (vigor 1900-01-01). Minimum stay in years, from the approved end of the course. -/
def stayYears : Nat := 3

/-- Source: DLR 15/2018/M [decreto] art. 10 n.º 1 (vigor 1900-01-01). End date of the stay (anniversary of the course end). -/
def stayEnd (courseEnd : Date) : Date := ⟨courseEnd.y + stayYears, courseEnd.m, courseEnd.d⟩

/-- How the bond ended, for art. 10. -/
inductive Exit where
  | workerResigns                     -- worker ends the bond without just cause
  | workerJustCause                   -- n.º 3, first case
  | unlawfulDismissalNoReinstatement  -- n.º 3, second case
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 15/2018/M [decreto] art. 10 n.º 2 (vigor 1900-01-01). Refund (full course cost) due when the worker leaves before the stay ends; none under n.º 3. -/
def refundDue (courseEnd exitDate : Date) (e : Exit) (courseCost : Cents) : Cents :=
  if exitDate < stayEnd courseEnd then
    match e with
    | .workerResigns => courseCost
    | _ => 0
  else 0

theorem no_refund_just_cause (c x : Date) (k : Cents) : refundDue c x .workerJustCause k = 0 := by
  unfold refundDue; split <;> rfl

theorem no_refund_after_stay (c x : Date) (e : Exit) (k : Cents) (h : ¬ x < stayEnd c) :
    refundDue c x e k = 0 := by
  simp [refundDue, h]

/-- Leaving on any day before the end of the stay costs the same full amount. -/
theorem refund_not_prorated (c x₁ x₂ : Date) (k : Cents)
    (h₁ : x₁ < stayEnd c) (h₂ : x₂ < stayEnd c) :
    refundDue c x₁ .workerResigns k = refundDue c x₂ .workerResigns k := by
  simp [refundDue, h₁, h₂]

/-! ## Art. 11 — Recruitment as foreman -/

/-- Source: DLR 15/2018/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Minimum years of effective service as technician. -/
def foremanMinYears : Nat := 6

/-- Source: DLR 15/2018/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Eligible for the foreman competition: technician, ≥ 6 years effective service (art. 20 n.º 6: prior service counts), assessment ≥ adequado throughout. -/
def foremanEligible (isTechnician : Bool) (yearsService : Nat) (assessmentAtLeastAdequate : Bool) : Bool :=
  isTechnician && foremanMinYears ≤ yearsService && assessmentAtLeastAdequate

/-- Source: DLR 15/2018/M [decreto] art. 11 n.º 2 (vigor 1900-01-01). Experimental period in months by category of recruitment (none for foreman). -/
def experimentalMonths : Category → Nat
  | .technician => probationMonths
  | .foreman => 0

theorem foreman_not_before_six (y : Nat) (b : Bool) (h : y < 6) : foremanEligible true y b = false := by
  simp [foremanEligible, foremanMinYears]; omega

/-! ## Art. 12 — Working time -/

/-- Source: DLR 15/2018/M [decreto] art. 12 n.º 2 (vigor 1900-01-01). Every weekday, weekend day and holiday is a normal working day. -/
def normalWorkingDay (_weekday : Nat) (_holiday : Bool) : Bool := true

/-- Source: DLR 15/2018/M [decreto] art. 12 n.º 3 (vigor 1900-01-01). Minimum notice in days for posting the monthly schedule (also n.º 4 for changes). -/
def scheduleNoticeDays : Nat := 7

/-- Source: DLR 15/2018/M [decreto] art. 12 n.º 3 (vigor 1900-01-01). Monthly schedule lawful: posted ≥ 1 week ahead, at least one Saturday+Sunday rest per month. -/
def scheduleOk (noticeDays weekendRestsInMonth : Nat) : Bool :=
  scheduleNoticeDays ≤ noticeDays && 1 ≤ weekendRestsInMonth

/-- Source: DLR 15/2018/M [decreto] art. 12 n.º 4 (vigor 1900-01-01). Schedule change lawful: exceptional case, ≥ 1 week notice unless manifestly impossible. -/
def changeOk (exceptional : Bool) (noticeDays : Nat) (manifestlyImpossible : Bool) : Bool :=
  exceptional && (scheduleNoticeDays ≤ noticeDays || manifestlyImpossible)

theorem schedule_needs_weekend (n : Nat) : scheduleOk n 0 = false := by
  simp [scheduleOk]

/-! ## Art. 19-A — Hardship supplement -/

/-- Source: DLR 15/2018/M [decreto] art. 19-A n.º 1 (vigor 2025-08-01). Monthly hardship supplement (base value, before updates). -/
def hardshipMonthly : Cents := 10000

/-- Source: DLR 15/2018/M [decreto] art. 19-A n.º 1 (vigor 2025-08-01). Paid 12 times a year. -/
def hardshipAnnual (monthly : Cents) : Cents := 12 * monthly

/-- A worker's status in a month, for art. 19-A n.º 2. -/
inductive Status where
  | working
  | holidays
  | workAccidentOrOccupationalDisease
  | prophylacticIsolation
  | otherAbsence
  deriving DecidableEq, Repr

/-- Source: DLR 15/2018/M [decreto] art. 19-A n.º 2 (vigor 2025-08-01). Supplement kept only when working or in the three listed absences. -/
def keepsHardship : Status → Bool
  | .otherAbsence => false
  | _ => true

/-- Source: DLR 15/2018/M [decreto] art. 19-A n.º 1 (vigor 2025-08-01). Supplement due for a month: career members only, subject to n.º 2. -/
def hardshipDue (inCareer : Bool) (s : Status) (monthly : Cents := hardshipMonthly) : Cents :=
  if inCareer && keepsHardship s then monthly else 0

theorem hardship_annual_value : hardshipAnnual hardshipMonthly = 120000 := by decide

/-! ## Art. 20 — Transition -/

/-- Source: DLR 15/2018/M [decreto] art. 20 n.º 1 (vigor 1900-01-01). Years of green-space work that must be exceeded. -/
def transitionYears : Nat := 5

/-- Source: DLR 15/2018/M [decreto] art. 20 n.º 1 (vigor 1900-01-01). Minimum training hours (floriculture, phytosanitary, gardening). -/
def transitionTrainingHours : Nat := 35

/-- Origin category of a worker of the operational-assistant career. -/
inductive Origin where
  | operationalAssistant
  | operationalForeman        -- encarregado operacional
  | generalOperationalForeman -- encarregado geral operacional
  deriving DecidableEq, Repr

/-- Source: DLR 15/2018/M [decreto] art. 20 n.º 1 (vigor 1900-01-01). Target category on transition (n.º 1 assistants → technician; n.º 2 foremen → foreman), if the conditions hold: > 5 years of certified green-space work at entry into force and ≥ 35 hours training. -/
def transition (o : Origin) (yearsWork : Nat) (certifiedByHead : Bool) (trainingHours : Nat) : Option Category :=
  if transitionYears < yearsWork && certifiedByHead && transitionTrainingHours ≤ trainingHours then
    match o with
    | .operationalAssistant => some .technician
    | _ => some .foreman
  else none

/-- Source: DLR 15/2018/M [decreto] art. 20 n.º 6 (vigor 1900-01-01). Service counted for the foreman recruitment: prior service plus service in the new career. -/
def countedService (priorYears careerYears : Nat) : Nat := priorYears + careerYears

theorem transition_strict_five (o : Origin) (b : Bool) (h : Nat) : transition o 5 b h = none := by
  simp [transition, transitionYears]

/-! ## Art. 21 — Repositioning -/

/-- Source: DLR 15/2018/M [decreto] art. 21 n.º 2 (vigor 1900-01-01). Gain below which the worker moves one more position (28,00 €). -/
def minGain : Cents := 2800

/-- First position (ascending list of amounts) paying strictly more than `base`, with the positions above it. -/
def firstAbove (base : Cents) : List Cents → Option (Cents × List Cents)
  | [] => none
  | x :: xs => if base < x then some (x, xs) else firstAbove base xs

/-- Source: DLR 15/2018/M [decreto] art. 21 n.º 1 (vigor 1900-01-01). New pay: next position above the current pay (n.º 3 floor: list starts at level 4); n.º 2: one position more if the gain is below 28,00 € and that position exists. -/
def reposition (positions : List Cents) (base : Cents) : Option Cents :=
  match firstAbove base positions with
  | none => none
  | some (x, xs) =>
    if x - base < minGain then
      match xs with
      | [] => some x
      | y :: _ => some y
    else some x

theorem firstAbove_gt (b : Cents) : ∀ (l : List Cents) (x : Cents) (xs : List Cents),
    firstAbove b l = some (x, xs) → b < x
  | [], _, _, h => by simp [firstAbove] at h
  | y :: ys, x, xs, h => by
    unfold firstAbove at h
    split at h
    · rename_i hlt
      simp only [Option.some.injEq, Prod.mk.injEq] at h
      rw [← h.1]; exact hlt
    · exact firstAbove_gt b ys x xs h

theorem firstAbove_skip (b : Cents) (l : List Cents) :
    ∀ (pre : List Cents), (∀ p ∈ pre, p ≤ b) → firstAbove b (pre ++ l) = firstAbove b l
  | [], _ => rfl
  | p :: ps, h => by
    have hp : ¬ b < p := Int.not_lt.mpr (h p (by simp))
    simp only [List.cons_append, firstAbove, hp, if_false]
    exact firstAbove_skip b l ps (fun q hq => h q (by simp [hq]))

/-- The new pay is always above the current pay (when a target exists), for any ascending table. -/
theorem reposition_above_base (pos : List Cents) (b r : Cents)
    (hasc : ∀ x xs, firstAbove b pos = some (x, xs) → ∀ y ∈ xs, x ≤ y)
    (h : reposition pos b = some r) : b < r := by
  unfold reposition at h
  split at h
  · simp at h
  · rename_i x xs hfa
    have hx := firstAbove_gt b pos x xs hfa
    split at h
    · split at h
      · simp at h; unfold Cents at *; omega
      · rename_i y ys
        simp at h
        have := hasc x (y :: ys) hfa y (by simp)
        unfold Cents at *; omega
    · simp at h; unfold Cents at *; omega

/-- Art. 21 n.º 2 cliff: at a gain of exactly 28,00 € the worker stays; one cent more of base pay
moves him a full position up. -/
theorem reposition_cliff (pre rest : List Cents) (a c b : Cents)
    (hpre : ∀ p ∈ pre, p ≤ b) (ha : a = b + 2800) :
    reposition (pre ++ a :: c :: rest) b = some a ∧
    reposition (pre ++ a :: c :: rest) (b + 1) = some c := by
  have hpre' : ∀ p ∈ pre, p ≤ b + 1 := fun p hp => by
    have := hpre p hp; unfold Cents at *; omega
  constructor
  · unfold reposition
    rw [firstAbove_skip b _ pre hpre]
    have h1 : b < a := by unfold Cents at *; omega
    have h2 : ¬ a - b < minGain := by unfold minGain Cents at *; omega
    simp [firstAbove, h1, h2]
  · unfold reposition
    rw [firstAbove_skip (b + 1) _ pre hpre']
    have h1 : b + 1 < a := by unfold Cents at *; omega
    have h2 : a - (b + 1) < minGain := by unfold minGain Cents at *; omega
    simp [firstAbove, h1, h2]

/-! ## Art. 23 — Transitional deadline -/

/-- Source: DLR 15/2018/M [decreto] art. 24 (vigor 1900-01-01). Entry into force: first day of the third month after publication (2018-08-20). -/
def entryIntoForce : Date := ⟨2018, 8 + 3, 1⟩

/-- Source: DLR 15/2018/M [decreto] art. 23 (vigor 1900-01-01). Deadline for the portarias of arts. 8, 9 and 16: one year from entry into force. -/
def portariaDeadline : Date := ⟨entryIntoForce.y + 1, entryIntoForce.m, entryIntoForce.d⟩

theorem portaria_deadline_value : portariaDeadline = ⟨2019, 11, 1⟩ := by decide

theorem portaria_deadline_past : portariaDeadline < snapshot := by decide

end Law.Acts.DLR_15_2018_M.P007
