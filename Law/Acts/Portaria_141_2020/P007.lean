import Law.Common

/-!
# Portaria 141/2020 (continuous training for revalidation of the TPTD, sports coach licence)

## Articles formalized
2 (definitions; g) the credit unit: 5 hours in person or 10 hours at a distance), 3 (the four forms of continuous
training that earn UC), 4 (actions abroad: quality criteria plus a request by the coach; also for formadores),
5 (3 UC in three years for grades i to iv; suspension otherwise; higher-education degree gives 3 UC; no carry-over;
the period is suspended while coaching abroad), 6 (formadores and tutors: at most 50 % of the required UC; formador credit
pro rata of hours; tutor 1 UC per trainee), 8 (advance notice of each action: 60 / 90 days; IPDJ answer 30 days before
start; exceptional late notice up to 15 days before), 10 (registration of the UC on the platform), 12 (entry into force
15 days after publication on 2020-06-16).

## Modelling choices and readings
* Credit is counted in milli-UC (`Nat`, 1000 = 1 UC), so the 50 % cap of art. 6 (1.5 UC) and the per-hour credit of
  art. 2 g) are exact.
* Art. 2 g) / art. 3 n.º 1: E-learning is "à distância" (art. 2 b)) and counts as distance hours; B-learning combines
  both (art. 2 a)), so its in-person and distance hours are counted separately. This split is our reading; art. 8 n.º 5
  leaves the UC of each action to the IPDJ, so `ucOfHours` is the ceiling the definition implies, not the IPDJ's decision.
* Art. 6 n.º 1 a): "na proporção do número de horas de formação da sua responsabilidade" is read as the UC assigned to the
  action times the formador's share of its hours. The 50 % cap applies to formador and tutor credit together.
* Art. 5: the three-year period ends at the same calendar day three years later (29 February clamped to 28), extended by
  the days spent coaching abroad when proved to the IPDJ (n.º 6). UC count only if obtained inside the period (n.º 5).
* Art. 10 together with Lei 40/2012 [corpo] art. 8 n.º 4 (read this session: revalidation "é automática" through the
  platform once the requirement is met, "salvo em caso de condenação por ilícito contraordenacional") is read as: the
  automatic revalidation requires the UC to be registered and no such conviction.
* Facts left to judgment (quality criteria of art. 4, "casos excecionais e devidamente fundamentados" of art. 8 n.º 7,
  pertinence and quality of art. 8 n.º 2) are `Bool` inputs.

## Notes (not findings)
* A formador or tutor credit can never revalidate on its own (`trainer_credit_alone_insufficient`): at least 1.5 UC must
  come from ordinary training or a degree. A tutor reaches the cap with two trainees; a third adds nothing
  (`tutor_saturates_at_two`).
* Art. 8 n.º 7 allows a notice up to 15 days before the start, while n.º 6 has the IPDJ answer by 30 days before the start.
  For a notice given less than 30 days before the start no answer can meet n.º 6 (`late_notice_defeats_reply_deadline`).
  Read as n.º 7 derogating n.º 6 in the exceptional case; not a finding.
* Art. 8 n.º 1 incorporates the "mera comunicação prévia" of Lei 40/2012 art. 9 n.º 4, whose n.º 5 (read this session)
  limits that article to "ações de formação iniciais". The portaria extends the duty to continuous actions by its own
  force; harmless.
* The DB gives "vigor 1900-01-01" for every article; art. 12 gives 2020-07-01 (`entryIntoForce`).

## Findings
None.

## Left out
Art. 3 n.º 2 (list of content- and skill-centred modalities, illustrative), art. 4 n.º 2 identification duties, art. 8 n.º 3
a) to c) (contents of the notice), n.º 4 (platform), art. 6 n.º 2 only as the `inInitialCourseStage` input.
-/

namespace Law.Acts.Portaria_141_2020.P007

open Law

/-! ## Credit units (art. 2 g), art. 3) -/

/-- 1 UC in milli-UC. -/
def oneUC : Nat := 1000

/-- Source: Portaria 141/2020 [corpo] art. 3 n.º 1 (vigor 1900-01-01). The four forms of continuous training that earn UC. -/
inductive Form where
  | presencial
  | distancia
  | eLearning
  | bLearning
  deriving DecidableEq, Repr

/-- Source: Portaria 141/2020 [corpo] art. 2 g) (vigor 1900-01-01). Milli-UC of `inPerson` in-person hours and `remote`
distance hours: 1 UC = 5 in-person hours = 10 distance hours. -/
def ucOfHours (inPerson remote : Nat) : Nat := inPerson * (oneUC / 5) + remote * (oneUC / 10)

/-- Source: Portaria 141/2020 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Milli-UC implied by an action of the given form;
presencial counts only in-person hours, distance and E-learning only distance hours, B-learning both. -/
def ucOfAction : Form → (inPerson remote : Nat) → Nat
  | .presencial, h, _ => ucOfHours h 0
  | .distancia, _, r => ucOfHours 0 r
  | .eLearning, _, r => ucOfHours 0 r
  | .bLearning, h, r => ucOfHours h r

theorem distance_half_of_inPerson (h : Nat) : ucOfHours 0 (2 * h) = ucOfHours h 0 := by
  unfold ucOfHours oneUC; omega

/-! ## Actions abroad (art. 4) -/

/-- Source: Portaria 141/2020 [corpo] art. 4 n.os 1 a 3 (vigor 1900-01-01). An action abroad earns UC iff it meets the
quality criteria of validated actions and the coach (or formador, n.º 3) asked the IPDJ for validation. -/
def foreignActionCounts (meetsQualityCriteria requestedByInterested : Bool) : Bool :=
  meetsQualityCriteria && requestedByInterested

/-! ## Formadores and tutors (art. 6) -/

/-- Source: Portaria 141/2020 [corpo] art. 5 n.º 1 (vigor 1900-01-01). UC required for revalidation of the TPTD of grades
i, ii, iii and iv (milli-UC); `none` outside those grades. -/
def requiredUC (grade : Nat) : Option Nat :=
  if 1 ≤ grade ∧ grade ≤ 4 then some (3 * oneUC) else none

/-- 3 UC in milli-UC. -/
def required : Nat := 3 * oneUC

/-- Source: Portaria 141/2020 [corpo] art. 6 n.º 1 a) (vigor 1900-01-01). Formador credit: the action's UC in proportion
to the hours of the formador's responsibility. -/
def formadorCredit (actionUC ownHours totalHours : Nat) : Nat :=
  if totalHours = 0 then 0 else actionUC * ownHours / totalHours

/-- Source: Portaria 141/2020 [corpo] art. 6 n.º 1 b) e n.º 2 (vigor 1900-01-01). Tutor credit: 1 UC per trainee guided in
in-service training of coach courses, including stages under Lei 40/2012 art. 6 n.º 1 a) and b). -/
def tutorCredit (trainees : Nat) : Nat := trainees * oneUC

/-- Source: Portaria 141/2020 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Formador and tutor credit together is capped at
50 % of the UC required for revalidation. -/
def capTrainerCredit (raw : Nat) : Nat := min raw (required / 2)

theorem tutor_saturates_at_two (n : Nat) (h : 2 ≤ n) :
    capTrainerCredit (tutorCredit n) = capTrainerCredit (tutorCredit 2) := by
  unfold capTrainerCredit tutorCredit required oneUC; omega

/-! ## Revalidation (art. 5, art. 10) -/

/-- Credits obtained in one revalidation period. -/
structure PeriodRecord where
  /-- milli-UC from continuous training actions obtained inside the period (art. 3, 4) -/
  ordinary : Nat
  /-- raw formador credit (art. 6 n.º 1 a)) -/
  asFormador : Nat
  /-- number of trainees guided as tutor (art. 6 n.º 1 b)) -/
  traineesAsTutor : Nat
  /-- completed higher education in sport or physical education inside the period (art. 5 n.º 4) -/
  degreeInPeriod : Bool
  /-- UC registered on the platform (art. 10) -/
  registered : Bool
  /-- conviction for an administrative offence (Lei 40/2012 art. 8 n.º 4) -/
  convicted : Bool

/-- Source: Portaria 141/2020 [corpo] art. 5 n.os 4 e 5 (vigor 1900-01-01). Credit counted for one period: ordinary UC,
capped trainer credit, plus 3 UC for a degree completed in the period. Nothing is carried over from the previous period
(n.º 5): the record only holds UC of this period. -/
def periodCredit (r : PeriodRecord) : Nat :=
  r.ordinary + capTrainerCredit (r.asFormador + tutorCredit r.traineesAsTutor) +
    (if r.degreeInPeriod then required else 0)

/-- Source: Portaria 141/2020 [corpo] art. 10 (vigor 1900-01-01). Revalidation is automatic when at least 3 UC are counted,
registered on the platform, and there is no conviction (Lei 40/2012 art. 8 n.º 4). -/
def revalidated (r : PeriodRecord) : Bool :=
  decide (required ≤ periodCredit r) && r.registered && !r.convicted

/-- Source: Portaria 141/2020 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Failing to obtain the UC in the period suspends the
TPTD. -/
def suspended (r : PeriodRecord) : Bool := decide (periodCredit r < required)

/-- Source: Portaria 141/2020 [corpo] art. 5 n.os 2 e 6 (vigor 1900-01-01). End of the three-year period starting at
`start`, extended by the proved days of coaching abroad. -/
def periodEnd (start : Date) (daysAbroadProved : Nat) : Date :=
  let y := start.y + 3
  let d := min start.d (Date.daysInMonth y start.m)
  Date.addDays ⟨y, start.m, d⟩ daysAbroadProved

/-- A UC obtained on day `t` counts for the period iff it falls inside it (art. 5 n.os 2 and 5). -/
def inPeriod (start : Date) (daysAbroadProved : Nat) (t : Date) : Bool :=
  decide (start ≤ t) && decide (t.toDays < (periodEnd start daysAbroadProved).toDays)

/-- Trainer credit alone (formador and tutor, without degree) never reaches the 3 UC. -/
theorem trainer_credit_alone_insufficient (f n : Nat) (reg conv : Bool) :
    revalidated ⟨0, f, n, false, reg, conv⟩ = false := by
  have : ¬ (3 * 1000 ≤ 0 + min (f + tutorCredit n) (3 * 1000 / 2) + 0) := by omega
  simp only [revalidated, periodCredit, capTrainerCredit, required, oneUC]
  simp only [Bool.false_eq_true, if_false, decide_eq_false this, Bool.false_and]

/-- A degree completed in the period suffices on its own (given registration and no conviction). -/
theorem degree_suffices (r : PeriodRecord) (h : r.degreeInPeriod = true) (hr : r.registered = true)
    (hc : r.convicted = false) : revalidated r = true := by
  simp only [revalidated, periodCredit, h, hr, hc, if_true]
  simp

/-- With at least 1.5 UC of ordinary training, two trainees as tutor complete the 3 UC. -/
theorem half_ordinary_plus_two_trainees (o : Nat) (h : 1500 ≤ o) :
    suspended ⟨o, 0, 2, false, true, false⟩ = false := by
  simp only [suspended, periodCredit, capTrainerCredit, tutorCredit, required, oneUC]
  simp; omega

/-! ## Advance notice of actions (art. 8) -/

/-- Days between the notice date and the start of the action. -/
def daysBefore (notice start : Date) : Int := (start.toDays : Int) - notice.toDays

/-- Source: Portaria 141/2020 [corpo] art. 8 n.os 1, 2, 3 e 7 (vigor 1900-01-01). The notice is admissible: entities of
art. 7 at least 60 days before; other entities (exceptional admission, n.º 2, needs pertinence and quality) at least 90
days; in exceptional, duly reasoned cases the IPDJ may validate a late notice given at least 15 days before. -/
def noticeAdmissible (isArt7Entity pertinentAndQuality exceptionalReasoned : Bool) (notice start : Date) : Bool :=
  let ordinaryOk :=
    if isArt7Entity then decide (60 ≤ daysBefore notice start)
    else pertinentAndQuality && decide (90 ≤ daysBefore notice start)
  let entityOk := isArt7Entity || pertinentAndQuality
  ordinaryOk || (entityOk && exceptionalReasoned && decide (15 ≤ daysBefore notice start))

/-- Source: Portaria 141/2020 [corpo] art. 8 n.º 6 (vigor 1900-01-01). The IPDJ informs the entity of the UC assigned at
least 30 days before the start of the action. -/
def replyOnTime (reply start : Date) : Bool := decide (30 ≤ daysBefore reply start)

/-- A notice given less than 30 days before the start (allowed by n.º 7) cannot be answered within the n.º 6 deadline by a
reply on or after the notice. -/
theorem late_notice_defeats_reply_deadline (notice reply start : Date)
    (hlate : daysBefore notice start < 30) (hafter : notice.toDays ≤ reply.toDays) :
    replyOnTime reply start = false := by
  unfold replyOnTime daysBefore at *
  simp only [decide_eq_false_iff_not]; omega

/-- Without an exceptional decision, the n.º 7 window (15 to 59 days) is closed to art. 7 entities. -/
theorem exceptional_window (notice start : Date) (h1 : 15 ≤ daysBefore notice start)
    (h2 : daysBefore notice start < 60) :
    noticeAdmissible true false false notice start = false ∧
    noticeAdmissible true false true notice start = true := by
  have hn : ¬ (60 ≤ daysBefore notice start) := by omega
  unfold noticeAdmissible
  constructor
  · simp only [if_true, Bool.and_false, Bool.or_false, decide_eq_false hn, Bool.false_and]
  · simp only [if_true, Bool.true_or, Bool.true_and, decide_eq_true h1, Bool.or_true]

/-! ## Entry into force (art. 12) -/

/-- Publication date (Diário da República n.º 115/2020, Série I, 2020-06-16). -/
def publication : Date := ⟨2020, 6, 16⟩

/-- Source: Portaria 141/2020 [corpo] art. 12 (vigor 1900-01-01). Entry into force 15 days after publication. -/
def entryIntoForce : Date := Date.addDays publication 15

example : entryIntoForce = ⟨2020, 7, 1⟩ := by decide +kernel

end Law.Acts.Portaria_141_2020.P007
