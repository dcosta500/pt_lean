import Law.Common

/-!
# Lei 4/1984 — protection of maternity and paternity (consolidated text), batch 007

## Articles formalized ([corpo])
1-A (definitions of pregnant / puérpera / lactante worker), 4 (free pregnancy and post-partum care),
9 (maternity leave: 120 days, +30 per extra twin, 90 after birth, risk leave, hospital interruption,
abortion 14–30 days, 6 mandatory weeks), 10 (paternity: 5 working days; father's substitute leave),
10-A (5 h/week reduction for a disabled newborn), 11 (adoption leave: 100 days; 60-day rules),
12 (prenatal, breastfeeding and bottle-feeding dispensations; part-time proration), 13 (30 days/year for
children under 10; hospitalisation), 14 (parental leave options, special leave of 2 / 3 years, 30-day notice),
14-A (leave for disabled / chronically ill child), 15 (eligibility for reduced or flexible hours),
17 (night-work dispensation), 18-A (dismissal protection), 19 (pay / subsidy during leave),
19-A (grandparents' absences), 23 (15 days/year for other family members).

## Triaged
7 (duties of the State, organisational), 24 (120-day regulatory deadline, spent).

## Modelling choices and readings
* Time is counted in whole days relative to the birth (`daysAfterBirth`, 0 = day of birth) or in completed
  years of age; months in art. 14 / 14-A are whole months. Calendar placement is left to the caller.
* Art. 1-A b): "durante os 98 dias imediatamente posteriores ao parto" read as days 0..98 inclusive.
* Art. 9 n.º 1: the 90 days "necessariamente a seguir ao parto" constrain placement (at most total − 90 days
  before birth); n.º 6 is the part that must actually be taken (42 days). With twins (n.º 2) the text does not
  say where the extra 30 days go; we let them be placed either side (pre-birth cap = total − 90).
* Art. 10 n.º 2 "ressalvado o disposto no n.º 6 desse preceito": applied to the joint-decision case c) only
  (the mother keeps her 6 mandatory weeks, so the father gets at most 120 − 42 = 78 days); in a) / b) the
  mother cannot take leave. Father's leave = what remains of the mother's 120 days; in case a) also capped by
  the duration of the incapacity; in case b) floored at 14 days (n.º 3).
* Art. 11 n.º 2: in the "confirmation" case the leave runs only until 60 days of de facto care are completed.
* Art. 12 n.º 4: proration is exact in minutes, floor (the text gives no rounding).
* Art. 14 n.º 1: the three options are compared in "half-months of absence" (3 months full = 6, 6 months at
  half time = 6); option c) must also total 6.
* Art. 19-A n.º 4: "o outro ascendente" read as the other grandparent; when there is none the text is silent,
  we treat the condition as satisfied (input `none`).
* Judgment (medical prescription, "inadiável e imprescindível", "necessários e justificados", court findings,
  parecer content) are Bool inputs.

## Notes (not findings)
* Art. 10 n.º 2 measures the father's leave by art. 9 **n.º 1** only (120 days); read literally the twin
  increment of art. 9 n.º 2 does not pass to the father (`father_misses_twin_increment`). The reference may be
  meant as "the leave of art. 9"; recorded as a note, since the drafting may be intentional.
* Art. 9 n.º 6 (42 mandatory days) is weaker than n.º 1's 90 placed days; they govern different things
  (placement vs. obligation), no conflict (`mandatory_within_post_birth`).
* Art. 11: a confirmation case with exactly 60 days of prior care gets nothing under n.º 2 ("há menos de 60
  dias"), while n.º 4 only excludes "mais de 60 dias"; in the ordinary n.º 1 case 60 days still gives 100 days
  (`adoption_sixty_day_split`). Different cases, so no conflict; noted only.
* Art. 18-A n.º 3: the effect of a parecer not given within 30 days is not stated.
* Art. 19 n.º 3 says "os direitos referidos no número anterior" (n.º 2); n.º 2 itself only extends n.º 1, so
  the result is the same.
* Art. 4: free care ends at day 60 after birth, while puérpera status (art. 1-A) runs to day 98.
* `art13_art23_both_false_at_age_ten`: art. 13 n.º 1 covers children «menores de 10 anos» and art.
  23 n.º 1 descendants «com mais de 10 anos de idade»; with the age in completed years, a child aged
  10 is under neither. It is not a finding because both articles are revoked. Lei 99/2003 (approving
  law) art. 21.º n.º 2 d) revokes «Lei n.º 4/84, de 5 de Abril», «Com a entrada em vigor das normas
  regulamentares», and Lei 35/2004 art. 10.º n.º 2 keeps only «os artigos 3.º a 8.º e 31.º da Lei
  n.º 4/84». The same revocation covers the other articles of this batch, save those that Lei
  35/2004 keeps. The DB prints arts. 13 and 23 without marking the revocation. The numbers kept are
  those of DL 70/2000, which is not in the present DB, so which articles of the DB they match is not
  checked.

## Findings
None.

## Left out
Art. 4 n.º 3 beyond the input "exam deemed indispensable"; art. 11 n.º 5 and 10-A n.º 3 "necessárias
adaptações"; the subsidy amounts (diploma próprio); art. 18-A n.º 7 (DL 69-A/87) and n.º 9; art. 15's content
("em condições a regulamentar") beyond eligibility.
-/

namespace Law.Acts.Lei_4_1984.P007

/-! ## Art. 1-A — definitions -/

/-- Facts about a worker relevant to art. 1-A. -/
structure Worker where
  informedInWriting : Bool
  medicalCertificate : Bool
  pregnant : Bool
  /-- `some d`: gave birth `d` days ago. -/
  daysAfterBirth : Option Nat
  breastfeeding : Bool
  deriving Repr

/-- Source: Lei 4/1984 [corpo] art. 1-A (vigor 1999-09-30). Common condition: written notice to the employer with a medical certificate. -/
def Worker.notified (w : Worker) : Bool := w.informedInWriting && w.medicalCertificate

/-- Source: Lei 4/1984 [corpo] art. 1-A a) (vigor 1999-09-30). 'Trabalhadora grávida'. -/
def Worker.gravida (w : Worker) : Bool := w.pregnant && w.notified

/-- Source: Lei 4/1984 [corpo] art. 1-A b) (vigor 1999-09-30). 'Trabalhadora puérpera': up to 98 days after birth. -/
def Worker.puerpera (w : Worker) : Bool :=
  w.notified && match w.daysAfterBirth with
    | some d => decide (d ≤ 98)
    | none => false

/-- Source: Lei 4/1984 [corpo] art. 1-A c) (vigor 1999-09-30). 'Trabalhadora lactante'. -/
def Worker.lactante (w : Worker) : Bool := w.breastfeeding && w.notified

/-- Source: Lei 4/1984 [corpo] art. 1-A (vigor 1999-09-30). Protected status used by art. 18-A. -/
def Worker.protectedStatus (w : Worker) : Bool := w.gravida || w.puerpera || w.lactante

/-- Without written notice and certificate, none of the protected statuses arises. -/
theorem no_status_without_notice (w : Worker) (h : w.notified = false) :
    w.protectedStatus = false := by
  simp [Worker.protectedStatus, Worker.gravida, Worker.puerpera, Worker.lactante, h]

/-! ## Art. 4 — free medical care -/

/-- Source: Lei 4/1984 [corpo] art. 4 n.º 1 (vigor 1999-09-30). Free consultations and exams: during pregnancy and up to 60 days after birth. Also n.º 2 (free hospitalisation, same periods). -/
def freeMaternalCare (pregnant : Bool) (daysAfterBirth : Option Nat) : Bool :=
  pregnant || match daysAfterBirth with
    | some d => decide (d ≤ 60)
    | none => false

/-- Source: Lei 4/1984 [corpo] art. 4 n.º 3 (vigor 1999-09-30). Exams for the other parent: in preparation for / during pregnancy, related to it, deemed indispensable by the woman's doctor. -/
def otherParentExamCovered (prepOrPregnancy relatedToPregnancy indispensableByDoctor : Bool) : Bool :=
  prepOrPregnancy && relatedToPregnancy && indispensableByDoctor

/-- Free care ends (day 61) while puérpera status (art. 1-A) still runs (to day 98). -/
theorem free_care_ends_before_puerpera :
    freeMaternalCare false (some 61) = false ∧
    (Worker.puerpera ⟨true, true, false, some 61, false⟩) = true := by decide

/-! ## Art. 9 — maternity leave -/

/-- Source: Lei 4/1984 [corpo] art. 9 n.º 1 (vigor 1999-09-30). Total maternity leave: 120 days, plus (n.º 2) 30 per child beyond the first. -/
def maternityTotal (babies : Nat) : Nat := 120 + 30 * (babies - 1)

/-- Source: Lei 4/1984 [corpo] art. 9 n.º 1 (vigor 1999-09-30). A plan of `pre` days before and `post` after birth: within the total, at most total − 90 before birth, and (n.º 6) at least 42 days after. -/
def validMaternityPlan (babies pre post : Nat) : Bool :=
  decide (pre + post ≤ maternityTotal babies) &&
  decide (pre ≤ maternityTotal babies - 90) &&
  decide (42 ≤ post)

/-- Source: Lei 4/1984 [corpo] art. 9 n.º 3 (vigor 1999-09-30). Pre-birth risk leave: clinical risk preventing work and no compatible duties/place offered → medically prescribed days, on top of the n.º 1 leave. -/
def riskLeave (clinicalRiskImpeding compatibleWorkOffered : Bool) (prescribedDays : Nat) : Nat :=
  if clinicalRiskImpeding && !compatibleWorkOffered then prescribedDays else 0

/-- Source: Lei 4/1984 [corpo] art. 9 n.º 4 (vigor 1999-09-30). Hospitalisation of mother or child during post-birth leave suspends it, at her request: calendar span of the post-birth leave. -/
def postBirthLeaveSpan (post hospitalDays : Nat) (requested : Bool) : Nat :=
  post + (if requested then hospitalDays else 0)

/-- Source: Lei 4/1984 [corpo] art. 9 n.º 5 (vigor 1999-09-30). Leave after abortion: 14 to 30 days. -/
def validAbortionLeave (days : Nat) : Bool := decide (14 ≤ days) && decide (days ≤ 30)

/-- Each extra child adds exactly 30 days. -/
theorem maternity_twin_step (n : Nat) (h : 1 ≤ n) :
    maternityTotal (n + 1) = maternityTotal n + 30 := by
  unfold maternityTotal
  have : n + 1 - 1 = (n - 1) + 1 := by omega
  rw [this]; omega

/-- The 6 mandatory weeks fit inside the 90 placed days; for a single birth the pre-birth share is at most 30. -/
theorem mandatory_within_post_birth (pre post : Nat) (h : validMaternityPlan 1 pre post = true) :
    pre ≤ 30 ∧ 42 ≤ post ∧ post ≤ 120 := by
  simp [validMaternityPlan, maternityTotal] at h
  omega

/-! ## Art. 10 — paternity -/

/-- Source: Lei 4/1984 [corpo] art. 10 n.º 1 (vigor 1999-09-30). Father's own leave: 5 working days, consecutive or not, within the first month after birth. -/
def fatherShortLeaveOk (workingDaysTaken : Nat) (allWithinFirstMonth : Bool) : Bool :=
  decide (workingDaysTaken ≤ 5) && allWithinFirstMonth

inductive FatherCase | motherIncapacity | motherDeath | jointDecision
  deriving DecidableEq, Repr

/-- Source: Lei 4/1984 [corpo] art. 10 n.º 2 (vigor 1999-09-30). Father's substitute leave: the remainder of the mother's art. 9 n.º 1 leave (120 days); joint decision keeps the mother's 42 mandatory days; incapacity capped by its duration; death floored at 14 days (n.º 3). -/
def fatherLeave (c : FatherCase) (motherUsed incapacityDays : Nat) : Nat :=
  match c with
  | .motherIncapacity => min (maternityTotal 1 - motherUsed) incapacityDays
  | .motherDeath => max (maternityTotal 1 - motherUsed) 14
  | .jointDecision => maternityTotal 1 - max motherUsed 42

/-- Source: Lei 4/1984 [corpo] art. 10 n.º 4 (vigor 1999-09-30). Death or incapacity of a non-working mother within 98 days after birth gives the father the n.º 2 / 3 rights. -/
def fatherRightsNonWorkingMother (c : FatherCase) (daysAfterBirth : Nat) : Bool :=
  c != .jointDecision && decide (daysAfterBirth ≤ 98)

/-- On the mother's death the father always gets at least 14 days. -/
theorem father_death_floor (u i : Nat) : 14 ≤ fatherLeave .motherDeath u i := by
  simp [fatherLeave]; omega

/-- Under joint decision the father gets at most 78 days. -/
theorem father_joint_cap (u i : Nat) : fatherLeave .jointDecision u i ≤ 78 := by
  simp [fatherLeave, maternityTotal]; omega

/-- Note: with twins the mother's leave is 150 days, but the father's substitute leave (measured by art. 9
n.º 1 only) is at most 120. -/
theorem father_misses_twin_increment (u i : Nat) :
    fatherLeave .motherIncapacity u i < maternityTotal 2 ∧ maternityTotal 2 = 150 := by
  simp [fatherLeave, maternityTotal]; omega

/-! ## Art. 10-A — reduced hours for a disabled newborn -/

/-- Source: Lei 4/1984 [corpo] art. 10-A n.º 1 (vigor 2000-06-03). Weekly reduction (hours) for a working parent of a child with a deficiency (n.º 2: delay or arrest of normal development) until age 1; n.º 3 extends to tutela, confiança and adoption. -/
def disabledInfantReduction (parentWorks delaysDevelopment : Bool) (ageYears : Nat) : Nat :=
  if parentWorks && delaysDevelopment && decide (ageYears < 1) then 5 else 0

/-! ## Art. 11 — adoption -/

/-- Source: Lei 4/1984 [corpo] art. 11 n.º 1 (vigor 1999-09-30). Adoption leave (days) from confiança: 100 days for a child under 15; n.º 2 confirmation case: only until 60 days of de facto care; n.º 4 none for a spouse's child or care over 60 days. -/
def adoptionLeave (childAge : Nat) (childOfSpouse confirmationOnly : Bool) (daysInCare : Nat) : Nat :=
  if 15 ≤ childAge || childOfSpouse || decide (60 < daysInCare) then 0
  else if confirmationOnly then (if daysInCare < 60 then 60 - daysInCare else 0)
  else 100

/-- Source: Lei 4/1984 [corpo] art. 11 n.º 3 (vigor 1999-09-30). Both spouses working: either takes it all, or both share it (part-time or successively) by joint decision. -/
def adoptionSplitOk (bothWork jointDecision : Bool) (a b total : Nat) : Bool :=
  if bothWork && jointDecision then decide (a + b ≤ total) else decide (b = 0 ∧ a ≤ total)

/-- With exactly 60 days of prior care, the confirmation case gives nothing, the ordinary case 100 days. -/
theorem adoption_sixty_day_split :
    adoptionLeave 5 false true 60 = 0 ∧ adoptionLeave 5 false false 60 = 100 := by decide

/-- The confirmation route never exceeds 60 days. -/
theorem adoption_confirmation_le_60 (a d : Nat) (s : Bool) :
    adoptionLeave a s true d ≤ 60 := by
  unfold adoptionLeave
  split
  · omega
  · simp only [if_true]; split <;> omega

/-! ## Art. 12 — dispensations -/

/-- Source: Lei 4/1984 [corpo] art. 12 n.º 2 (vigor 1999-09-30). Daily breastfeeding dispensation in minutes: two periods of up to one hour; n.º 3 bottle-feeding (mother or father, joint decision, child under 1); n.º 4 prorated for part-time work. -/
def feedingDispensaMinutes (provenBreastfeeding jointDecision : Bool) (childAgeYears : Nat)
    (weeklyHours fullTimeHours : Nat) : Nat :=
  let eligible := provenBreastfeeding || (jointDecision && decide (childAgeYears < 1))
  if eligible then 2 * 60 * min weeklyHours fullTimeHours / fullTimeHours else 0

/-- Source: Lei 4/1984 [corpo] art. 12 n.º 1 (vigor 1999-09-30). Prenatal consultations: time and number necessary and justified. -/
def prenatalDispensa (pregnantWorker necessaryAndJustified : Bool) : Bool :=
  pregnantWorker && necessaryAndJustified

/-- Source: Lei 4/1984 [corpo] art. 12 n.º 5 (vigor 1999-09-30). Dispensations carry no loss of pay: pay during a dispensation equals normal pay. -/
def payDuringDispensa (normalPay : Cents) : Cents := normalPay

/-- Full-time breastfeeding dispensation is exactly two hours a day; part-time never more. -/
theorem feeding_bounds (w f : Nat) (hf : 0 < f) :
    feedingDispensaMinutes true false 0 f f = 120 ∧ feedingDispensaMinutes true false 0 w f ≤ 120 := by
  constructor
  · simp [feedingDispensaMinutes, Nat.mul_div_cancel _ hf]
  · simp only [feedingDispensaMinutes, Bool.true_or, if_true]
    have : min w f ≤ f := Nat.min_le_right _ _
    exact Nat.le_trans (Nat.div_le_div_right (Nat.mul_le_mul_left _ this))
      (by rw [Nat.mul_div_cancel _ hf]; decide)

/-! ## Art. 13 — absences to assist children -/

/-- Source: Lei 4/1984 [corpo] art. 13 n.º 1 (vigor 1999-09-30). Absence for urgent assistance to a child, adopted child or stepchild (n.º 3: or under court tutela / guarda) under 10: up to 30 days a year; n.º 2: hospitalisation extends it, but not for both parents at once. -/
def childAssistanceAbsenceOk (eligibleRelation urgentNeed : Bool) (childAge daysUsedThisYear : Nat)
    (hospitalised otherParentAbsentSameDay : Bool) : Bool :=
  eligibleRelation && urgentNeed && decide (childAge < 10) &&
    (if hospitalised then !otherParentAbsentSameDay else decide (daysUsedThisYear < 30))

/-! ## Art. 23 — other family members -/

inductive Relative | spouseOrPartner | ascendant | descendant | affineDirect
  deriving DecidableEq, Repr

/-- Source: Lei 4/1984 [corpo] art. 23 n.º 1 (vigor 1999-09-30). Absence for urgent assistance to spouse / partner, ascendant, descendant over 10, or direct-line affine: up to 15 days a year (n.º 2: also tutela / guarda). -/
def familyAssistanceAbsenceOk (r : Relative) (age daysUsedThisYear : Nat) (urgentNeed : Bool) : Bool :=
  urgentNeed && decide (daysUsedThisYear < 15) &&
    match r with
    | .descendant => decide (10 < age)
    | _ => true

/-- Not a finding: a child aged 10 (completed years) is covered neither by art. 13 («menores de 10
anos») nor by art. 23 («com mais de 10 anos de idade»), but both articles were revoked by Lei
99/2003 art. 21.º n.º 2 d), «Com a entrada em vigor das normas regulamentares». -/
theorem art13_art23_both_false_at_age_ten (h : Bool) (o : Bool) :
    childAssistanceAbsenceOk true true 10 0 h o = false ∧
    familyAssistanceAbsenceOk .descendant 10 0 true = false := by
  cases h <;> cases o <;> decide

/-- Every other age is covered by one of the two articles. -/
theorem only_age_ten_gap (a : Nat) (ha : a ≠ 10) :
    childAssistanceAbsenceOk true true a 0 false false = true ∨
    familyAssistanceAbsenceOk .descendant a 0 true = true := by
  simp [childAssistanceAbsenceOk, familyAssistanceAbsenceOk]; omega

/-! ## Art. 14 — parental leave and special leave -/

inductive ParentalOption
  | fullLeave            -- a) 3 months
  | partTime             -- b) 6 months at half time
  | mixed (leaveMonths partTimeMonths : Nat)  -- c)
  deriving DecidableEq, Repr

/-- Absence measured in half-months of normal work. -/
def ParentalOption.absenceHalfMonths : ParentalOption → Nat
  | .fullLeave => 3 * 2
  | .partTime => 6
  | .mixed l p => 2 * l + p

/-- Source: Lei 4/1984 [corpo] art. 14 n.º 1 (vigor 1999-09-30). Parental leave option valid: child under 6, parent not wholly barred from parental authority, c) totalling 3 months of absence; n.º 2 at most three periods; n.º 6 30 days' notice. -/
def parentalLeaveOk (o : ParentalOption) (childAge : Nat) (parentBarred : Bool)
    (periods noticeDays : Nat) : Bool :=
  decide (childAge < 6) && !parentBarred && decide (1 ≤ periods ∧ periods ≤ 3) &&
    decide (30 ≤ noticeDays) && decide (o.absenceHalfMonths = 6)

/-- Source: Lei 4/1984 [corpo] art. 14 n.º 3 (vigor 1999-09-30). Special leave cap (months) after exhausting n.º 1: 2 years, extendable to 3 years from the third child (n.º 4). -/
def specialLeaveCapMonths (childOrder : Nat) : Nat := if 3 ≤ childOrder then 36 else 24

/-- Source: Lei 4/1984 [corpo] art. 14 n.º 3 (vigor 1999-09-30). Special leave allowed: n.º 1 right exhausted, within cap, 30 days' notice (n.º 6). -/
def specialLeaveOk (n1Exhausted : Bool) (childOrder monthsTaken noticeDays : Nat) : Bool :=
  n1Exhausted && decide (monthsTaken ≤ specialLeaveCapMonths childOrder) && decide (30 ≤ noticeDays)

/-- Options a) and b) are the same amount of absence. -/
theorem parental_options_equal :
    ParentalOption.fullLeave.absenceHalfMonths = ParentalOption.partTime.absenceHalfMonths := rfl

/-! ## Art. 14-A — disabled or chronically ill child -/

/-- Source: Lei 4/1984 [corpo] art. 14-A n.º 1 (vigor 1998-01-01). Leave for a disabled / chronically ill child (own, adopted, cohabiting spouse's) in its first 12 years: periods of up to 6 months, total up to 4 years; n.º 2: art. 14's exercise rules (30 days' notice). -/
def chronicChildLeaveOk (eligibleChild : Bool) (childAge periodMonths totalMonths noticeDays : Nat) : Bool :=
  eligibleChild && decide (childAge < 12) && decide (periodMonths ≤ 6) &&
    decide (totalMonths ≤ 48) && decide (30 ≤ noticeDays)

/-! ## Art. 15 — reduced or flexible hours -/

/-- Source: Lei 4/1984 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Eligible for reduced / flexible hours: a child under 12, or (n.º 2) a disabled child of any age in the situations of the cited DLs (input). -/
def flexibleHoursEligible (childAges : List Nat) (disabledChildInListedSituation : Bool) : Bool :=
  childAges.any (· < 12) || disabledChildInListedSituation

/-! ## Art. 17 — night work -/

/-- Source: Lei 4/1984 [corpo] art. 17 n.º 1 a) (vigor 1900-01-01). The 112-day window around birth: `before` + `after` = 112, at least half before the presumed date. -/
def nightWindowOk (before after : Nat) : Bool := decide (before + after = 112) && decide (56 ≤ before)

/-- Source: Lei 4/1984 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Dispensed from night work: inside the window, or (b) pregnant with a certificate, or (c) breastfeeding with a certificate. -/
def nightWorkDispensed (inWindow pregnantWithCert breastfeedingWithCert : Bool) : Bool :=
  inWindow || pregnantWithCert || breastfeedingWithCert

inductive NightOutcome | normal | dayShift | dispensedFromWork
  deriving DecidableEq, Repr

/-- Source: Lei 4/1984 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Dispensed workers get a compatible day schedule when possible; otherwise (n.º 3) they are dispensed from work. -/
def nightOutcome (dispensed dayShiftPossible : Bool) : NightOutcome :=
  if !dispensed then .normal else if dayShiftPossible then .dayShift else .dispensedFromWork

/-! ## Art. 18-A — dismissal protection -/

inductive DismissalOutcome
  | ordinaryRules
  | null                 -- n.º 5
  | needsCourtDecision   -- n.º 4
  | allowedPresumedWithoutJustCause  -- n.º 2
  deriving DecidableEq, Repr

/-- Source: Lei 4/1984 [corpo] art. 18-A n.º 1 (vigor 1999-09-30). Employer-initiated termination of a protected worker: no parecer requested → null (n.º 5); unfavourable parecer → only after a court decision (n.º 4); otherwise presumed without just cause (n.º 2). -/
def dismissalOutcome (protectedWorker parecerRequested : Bool) (parecerFavourable : Option Bool)
    (courtRecognisedMotive : Bool) : DismissalOutcome :=
  if !protectedWorker then .ordinaryRules
  else if !parecerRequested then .null
  else if parecerFavourable = some false && !courtRecognisedMotive then .needsCourtDecision
  else .allowedPresumedWithoutJustCause

/-- Source: Lei 4/1984 [corpo] art. 18-A n.º 3 (vigor 1999-09-30). The parecer is due within 30 days of receipt of the file. -/
def parecerTimely (daysSinceReceipt : Nat) : Bool := decide (daysSinceReceipt ≤ 30)

/-- Source: Lei 4/1984 [corpo] art. 18-A n.º 6 (vigor 1999-09-30). Judicial suspension is refused only if the parecer was favourable and the court sees a serious probability of the motive. -/
def suspensionDecreed (parecerFavourable seriousProbability : Bool) : Bool :=
  !(parecerFavourable && seriousProbability)

/-- Source: Lei 4/1984 [corpo] art. 18-A n.º 8 (vigor 1999-09-30). Invalid dismissal: as an alternative to reinstatement, double the general (or collective-agreement) indemnity; non-pecuniary damages extra. -/
def invalidDismissalIndemnity (generalIndemnity nonPecuniary : Cents) : Cents :=
  2 * generalIndemnity + nonPecuniary

/-- Without the parecer request the dismissal is null whatever else happens. -/
theorem no_request_null (p : Option Bool) (c : Bool) :
    dismissalOutcome true false p c = .null := by simp [dismissalOutcome]

/-- An unfavourable parecer always leads to suspension. -/
theorem unfavourable_suspends (s : Bool) : suspensionDecreed false s = true := by simp [suspensionDecreed]

/-! ## Art. 19 — pay or subsidy -/

inductive Absence
  | art9 | art10 | art11 | art13 | art16n4c | art17n3 | art19A
  | fatherParental (daysIntoLeave : Nat) (immediatelyAfterMatOrPat : Bool)
  | other
  deriving DecidableEq, Repr

inductive Regime | generalSocialSecurity | civilServant
  deriving DecidableEq, Repr

inductive Support | subsidy | remuneration | remunerationLessExercise | none
  deriving DecidableEq, Repr

/-- Source: Lei 4/1984 [corpo] art. 19 n.º 1 (vigor 2000-06-03). Absence covered: arts. 9, 10, 11, 13, 16 n.º 4 c), 17 n.º 3; n.º 2 first 15 days of the father's parental leave immediately after maternity / paternity leave; n.º 3 lactante dispensations only until one year after birth. Art. 19-A absences via 19-A n.º 3. -/
def absenceCovered (a : Absence) (childAgeYears : Nat) : Bool :=
  match a with
  | .art9 | .art10 | .art11 | .art13 | .art19A => true
  | .art16n4c | .art17n3 => decide (childAgeYears < 1)
  | .fatherParental d imm => imm && decide (d < 15)
  | .other => false

/-- Source: Lei 4/1984 [corpo] art. 19 n.º 1 a) (vigor 2000-06-03). Support: subsidy under the general regime, full remuneration for civil servants, except (n.º 4) art. 13 absences count toward the discount of the "remuneração de exercício". -/
def support (r : Regime) (a : Absence) (childAgeYears : Nat) : Support :=
  if !absenceCovered a childAgeYears then .none
  else match r with
    | .generalSocialSecurity => .subsidy
    | .civilServant => if a = .art13 then .remunerationLessExercise else .remuneration

/-- Source: Lei 4/1984 [corpo] art. 19 n.º 4 (vigor 2000-06-03). For civil servants, art. 23 absences are treated as the worker's own sick leave. -/
def art23TreatedAsOwnSickness (r : Regime) : Bool := r == .civilServant

/-! ## Art. 19-A — grandparents -/

/-- Source: Lei 4/1984 [corpo] art. 19-A n.º 1 (vigor 1999-09-30). Grandparent's absence: up to 30 consecutive days after the birth of a grandchild whose parent is an adolescent aged up to 16 living with them; n.º 2 one of the two by joint decision if both work; n.º 4 not if the other grandparent does not work, unless physically or mentally unable. -/
def grandparentAbsenceOk (adolescentParentAge consecutiveDays : Nat) (cohabiting : Bool)
    (otherGrandparent : Option (Bool × Bool)) (otherAlsoTaking : Bool) : Bool :=
  decide (adolescentParentAge ≤ 16) && cohabiting && decide (consecutiveDays ≤ 30) &&
    match otherGrandparent with
    | none => true
    | some (works, unable) => (works && !otherAlsoTaking) || (!works && unable)

end Law.Acts.Lei_4_1984.P007
