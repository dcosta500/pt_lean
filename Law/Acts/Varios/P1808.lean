import Law.Common

/-!
# Varios 1808: DRR 26/2012/M (Madeira teacher appraisal), Lei 13/2023 (Agenda do Trabalho Digno, transitional
provisions), Lei 88/2017 (European Investigation Order, DEI) and Portaria 246/2022 (Emprego + Digital training)

## Articles formalized
* DRR 26/2012/M art. 5: who is appraised (half of the cycle; 180 days for fixed-term teachers, without the
  art. 93 equivalence), fallback to art. 29 n.º 2-3, evaluating school for several contracts (latest end, tie ->
  teacher's choice), split timetable (school with the larger teaching load).
* art. 20: 1-10 scale and conversion into qualitative mentions (percentiles, floors, observed classes, 95 % of the
  teaching load for Muito bom / Excelente).
* art. 21: weighted final grade (60/20/20; 70 % of the 60 % external when there is observation; 6,5 floor for
  fixed-term teachers without training).
* art. 23: effects of each mention (bonus months, vacancy waiver at 4.º and 6.º escalões, counting of time,
  probation, renewal, two consecutive Insuficiente) and the 50 % weight of the training plan (n.º 7).
* art. 24 and 25: reclamation (10 / 15 working days, silence = acceptance) and appeal timeline (10, 10, 5, 2, 10, 5
  working days).
* art. 34: transitional option for the more favourable grade; 180-day regulation deadline.
* Lei 13/2023 art. 28 (labour-law check for private beneficiaries above 25 000 EUR per application), art. 32
  (suspensions of FGCT / FCT obligations; 60-day government deadlines), art. 35 (application in time).
* Lei 88/2017 art. 12 (issuing authority; 10-day MP validation in contraordenação), 22 (refusal grounds),
  25 (acknowledgement within a week), 26 (30 + 30 / 90 days), 34 (immunity ends after 15 days), 43 (96 h / 48 h),
  44 (provisional measures, 24 h when practicable).
* Portaria 246/2022 art. 6, 14, 26 (course durations), 7, 15, 27 (group sizes), 37 (10 / 60 days for regulations).

## Modelling choices and readings
* Grades: dimension scores in hundredths of a value (6,5 = 650); the weighted final grade of art. 21 is kept exact
  in ten-thousandths of a value (6,5 = 65000), so no rounding is introduced. Percentile position is an input.
* Working-day deadlines (art. 24, 25) are on working-day indices (`Nat`): the calendar is outside the text.
  Calendar-day deadlines use `Date.addDays` or day indices; hours are `Nat` hours.
* Entry-into-force dates of the acts are parameters (not stated in the batch articles).
* art. 21 n.º 2 c): «é atribuída a classificação mínima de 6,5 valores» is read as: the fixed-term teacher without
  training gets 6,5 in that dimension, while a teacher who trained is scored on the 1-10 scale of art. 20.
* art. 23 n.º 7: «ponderação de 50 % na classificação final» read as final = (plan + art. 21 grade) / 2 (floor).
* art. 25 n.º 7: the 10 days run from the end of the 5-day period (agreement) or of the 2-day designation period.
* Lei 13/2023 art. 35 n.º 2: the amounts under the old and new wording of CT art. 366 n.º 1 are parameters
  (CT art. 366 was not read in this session).
* Lei 88/2017 art. 26 n.º 2: «inexistindo motivo de adiamento ou estando os elementos de prova na posse» is
  encoded literally (disjunction).

## Notes (not findings)
* Lei 88/2017 art. 12 n.º 6 says «No caso previsto no artigo anterior»; art. 11 (read) is about issuing conditions;
  the content of n.º 6 (MP at the court competent for the impugnação of the administrative decision) only fits
  n.º 5, so it is encoded as referring to n.º 5.
* Lei 88/2017 art. 44 n.º 7 refers to «as condições referidas no n.º 5»; the conditions are in n.º 6. Encoded as n.º 6.
* Portaria 246/2022 art. 14 n.º 3 c) says «preferencialmente»: 80-200 hours is a preference, not a validity limit.
* DRR 26/2012/M art. 34 n.º 2 (2011-2012 regime) is spent; n.º 3 (review in the fourth year) is encoded as a date.

## Findings
* DRR 26/2012/M art. 21 n.º 2 c) (depends on the reading): a fixed-term teacher who does no training
  «é atribuída a classificação mínima de 6,5 valores nesta dimensão». If the 6,5 is only for those
  who did no training (`trainingScore`), one who trains and is scored below 6,5 ends with a strictly
  lower final grade than if they had not trained (`noTraining_beats_weak_training`), and can lose
  the mention Bom (`noTraining_can_save_bom`). If «classificação mínima» is a floor of the dimension
  that also protects those who trained, nobody is below 6,5 and the inversion disappears; no
  definition encodes that reading, and the article does not say which one holds.

## Left out
Competences and procedures with no decidable condition (art. 6 n.º 2-3, 6-11, art. 14 n.º 2, 4-9, art. 26 n.º 2-4
of the Portaria; art. 12 n.º 1-4 beyond the issuer choice; art. 25 n.º 2-5 and art. 43 n.º 2, 4-5 of Lei 88/2017;
art. 20 n.º 3-4 of DRR 26/2012/M on who fixes the percentile universe).
-/

namespace Law.Acts.Varios.P1808

open Law

/-! ## DRR 26/2012/M art. 5 -/

/-- Source: DRR 26/2012/M [corpo] art. 5 n.º 2 (vigor 2018-11-16). A career teacher is appraised only with
effective teaching service of at least half of the cycle. -/
def careerAppraisable (serviceDays cycleDays : Nat) : Bool := decide (2 * serviceDays ≥ cycleDays)

/-- Source: DRR 26/2012/M [corpo] art. 5 n.º 3 (vigor 2018-11-16). A fixed-term teacher is appraised at the end of
the contract only with at least 180 days of effective service; days equated under art. 93 do not count. -/
def fixedTermAppraisable (effectiveDays equatedDays : Nat) : Bool :=
  let _ := equatedDays  -- art. 93 equivalence is irrelevant
  decide (effectiveDays ≥ 180)

/-- Outcome of the time requirement (art. 5 n.º 4 -> art. 29 n.º 2-3: last mention kept, or appraisal on request). -/
inductive TimeOutcome | appraised | lastMentionOrRequest
  deriving DecidableEq, Repr

/-- Source: DRR 26/2012/M [corpo] art. 5 n.º 4 (vigor 2018-11-16). Teachers failing the minimum time go to
art. 29 n.º 2-3. -/
def timeOutcome (fixedTerm : Bool) (serviceDays cycleDays equatedDays : Nat) : TimeOutcome :=
  let ok := if fixedTerm then fixedTermAppraisable serviceDays equatedDays
            else careerAppraisable serviceDays cycleDays
  if ok then .appraised else .lastMentionOrRequest

/-- Source: DRR 26/2012/M [corpo] art. 5 n.º 5 (vigor 2018-11-16). With several fixed-term contracts (pairs
`(school, end day)`), the candidates are the schools whose contract ends last; n.º 6: on a tie the teacher picks. -/
def evaluatorCandidates (contracts : List (Nat × Nat)) : List Nat :=
  let last := contracts.foldl (fun m c => max m c.2) 0
  (contracts.filter (fun c => c.2 == last)).map (·.1)

/-- Source: DRR 26/2012/M [corpo] art. 5 n.º 6 (vigor 2018-11-16). Evaluating school: the unique candidate, or the
teacher's choice among tied candidates (none if the choice is not one of them). -/
def evaluatorSchool (contracts : List (Nat × Nat)) (choice : Nat) : Option Nat :=
  match evaluatorCandidates contracts with
  | [s] => some s
  | cs => if cs.contains choice then some choice else none

/-- Source: DRR 26/2012/M [corpo] art. 5 n.º 8 (vigor 2018-11-16). A teacher completing the timetable in another
school is appraised at the school with the larger teaching component (`true` = main school). On equal loads the
text gives no rule (`none`). -/
def splitTimetableSchool (mainLoad otherLoad : Nat) : Option Bool :=
  if mainLoad > otherLoad then some true else if otherLoad > mainLoad then some false else none

example : evaluatorSchool [(1, 100), (2, 200), (3, 150)] 9 = some 2 := by decide
example : evaluatorSchool [(1, 200), (2, 200)] 1 = some 1 := by decide
example : evaluatorSchool [(1, 200), (2, 200)] 3 = none := by decide

/-- 180 days of real service always suffice for a fixed-term teacher, however many equated days there are. -/
theorem fixedTerm_ignores_equivalence (e q q' : Nat) :
    fixedTermAppraisable e q = fixedTermAppraisable e q' := rfl

/-! ## DRR 26/2012/M art. 20 -/

inductive Mention | excelente | muitoBom | bom | regular | insuficiente
  deriving DecidableEq, Repr

/-- Rank of a mention (higher is better). -/
def Mention.rank : Mention → Nat
  | .excelente => 4 | .muitoBom => 3 | .bom => 2 | .regular => 1 | .insuficiente => 0

/-- Source: DRR 26/2012/M [corpo] art. 20 n.º 2 (vigor 1900-01-01). Conversion of the final grade `g` (in
ten-thousandths of a value; 9 = 90000) into a mention: Excelente at percentile >= 95, g >= 9 and observed classes;
Muito bom at percentile >= 75 and g >= 8; Bom at g >= 6,5; Regular at 5 <= g < 6,5; Insuficiente below 5.
n.º 5: Muito bom and Excelente also require 95 % of the assigned teaching load fulfilled (`load95`). -/
def mention (g pct : Nat) (observed load95 : Bool) : Mention :=
  if pct ≥ 95 ∧ g ≥ 90000 ∧ observed = true ∧ load95 = true then .excelente
  else if pct ≥ 75 ∧ g ≥ 80000 ∧ load95 = true then .muitoBom
  else if g ≥ 65000 then .bom
  else if g ≥ 50000 then .regular
  else .insuficiente

/-- Without 95 % of the teaching load, the best possible mention is Bom. -/
theorem no_load95_caps_at_bom (g pct : Nat) (obs : Bool) :
    (mention g pct obs false).rank ≤ 2 := by
  unfold mention; simp
  split <;> (try split) <;> simp [Mention.rank]

/-- A grade of 6,5 or more is never below Bom, whatever the percentile. -/
theorem bom_floor (g pct : Nat) (obs l : Bool) (h : g ≥ 65000) : (mention g pct obs l).rank ≥ 2 := by
  unfold mention
  split
  · simp [Mention.rank]
  · split
    · simp [Mention.rank]
    · simp [Mention.rank]

/-- Excelente requires observed classes. -/
theorem excelente_needs_observation (g pct : Nat) (l : Bool) : mention g pct false l ≠ .excelente := by
  unfold mention; simp
  split <;> (try split) <;> (try split) <;> simp

/-! ## DRR 26/2012/M art. 21 -/

/-- Source: DRR 26/2012/M [corpo] art. 21 n.º 2 c) (vigor 2018-11-16). Score of the training dimension
(hundredths): a fixed-term teacher who did no training gets 6,5; otherwise the assessed score. -/
def trainingScore (fixedTerm trained : Bool) (assessed : Nat) : Nat :=
  if fixedTerm = true ∧ trained = false then 650 else assessed

/-- Source: DRR 26/2012/M [corpo] art. 21 n.º 1-3 (vigor 2018-11-16). Final grade (ten-thousandths of a value,
dimension scores in hundredths): 60 % scientific-pedagogical, 20 % participation, 20 % training; with observation
the external appraisal is 70 % of the 60 % (42 %), the internal 30 % of it (18 %). -/
def finalGrade (observed : Bool) (sciInternal sciExternal participation training : Nat) : Nat :=
  if observed then 42 * sciExternal + 18 * sciInternal + 20 * participation + 20 * training
  else 60 * sciInternal + 20 * participation + 20 * training

/-- The weights sum to 100 %: equal scores give that score back. -/
theorem finalGrade_uniform (obs : Bool) (s : Nat) : finalGrade obs s s s s = 100 * s := by
  unfold finalGrade; split <;> omega

/-- Finding (depends on the reading): if the 6,5 is only for those who did no training, for a
fixed-term teacher training with an assessed score below 6,5 gives a strictly lower final grade than
not training at all. If it is a floor for every fixed-term teacher, it does not. -/
theorem noTraining_beats_weak_training (obs : Bool) (si se p t : Nat) (ht : t < 650) :
    finalGrade obs si se p (trainingScore true true t) <
      finalGrade obs si se p (trainingScore true false t) := by
  unfold finalGrade trainingScore; simp; split <;> omega

/-- Finding (depends on the reading, as above; concrete case): 6,5 in every other dimension;
training scored 6,0 yields Regular, no training Bom. -/
theorem noTraining_can_save_bom :
    mention (finalGrade false 650 0 650 (trainingScore true true 600)) 0 false true = .regular ∧
    mention (finalGrade false 650 0 650 (trainingScore true false 600)) 0 false true = .bom := by
  decide

/-! ## DRR 26/2012/M art. 23 -/

/-- Source: DRR 26/2012/M [corpo] art. 23 n.º 1 a)-b) (vigor 1900-01-01). Bonus in career progression (months,
enjoyed in the next escalão): Excelente 12, Muito bom 6. -/
def bonusMonths : Mention → Nat
  | .excelente => 12 | .muitoBom => 6 | _ => 0

/-- Source: DRR 26/2012/M [corpo] art. 23 n.º 1 c) (vigor 1900-01-01). Excelente or Muito bom in the 4.º and 6.º
escalões waives the vacancy requirement for moving to the next escalão. -/
def vacancyWaived (m : Mention) (escalao : Nat) : Bool :=
  (m == .excelente || m == .muitoBom) && (escalao == 4 || escalao == 6)

/-- Source: DRR 26/2012/M [corpo] art. 23 n.º 2 a), 3, 4 a) (vigor 1900-01-01). Whether the cycle counts for
progression: Bom or better yes; Regular only after a successful one-year training plan; Insuficiente never
(and the cycle restarts). -/
def cycleCounts (m : Mention) (planCompleted : Bool) : Bool :=
  match m with
  | .regular => planCompleted
  | .insuficiente => false
  | _ => true

/-- Source: DRR 26/2012/M [corpo] art. 23 n.º 2 b)-c), 4 c) (vigor 1900-01-01). Bom or better ends probation
successfully and allows renewal of a fixed-term contract; Insuficiente ends the probationary contract. -/
def probationPassed (m : Mention) : Bool := decide (m.rank ≥ 2)

/-- Source: DRR 26/2012/M [corpo] art. 23 n.º 2 c) (vigor 1900-01-01). Renewal of a fixed-term contract possible. -/
def renewalPossible (m : Mention) : Bool := decide (m.rank ≥ 2)

/-- Source: DRR 26/2012/M [corpo] art. 23 n.º 4 d) (vigor 1900-01-01). After Insuficiente in probation, no new
candidacy to teaching in the same school year or the next one (`y` = probation year). -/
def probationCandidacyBarred (m : Mention) (y candidacyYear : Nat) : Bool :=
  m == .insuficiente && (candidacyYear == y || candidacyYear == y + 1)

/-- Source: DRR 26/2012/M [corpo] art. 23 n.º 5-6 (vigor 1900-01-01). Two consecutive Insuficiente: for a career
teacher, an inquiry; for a fixed-term teacher, exclusion from recruitment competitions in the three following school
years (`y` = year of the second mention). -/
def excludedFromCompetition (prev cur : Mention) (y competitionYear : Nat) : Bool :=
  prev == .insuficiente && cur == .insuficiente && y < competitionYear && competitionYear ≤ y + 3

/-- Source: DRR 26/2012/M [corpo] art. 23 n.º 5 (vigor 1900-01-01). Inquiry for a career teacher after two
consecutive Insuficiente. -/
def inquiryOpened (prev cur : Mention) : Bool := prev == .insuficiente && cur == .insuficiente

/-- Source: DRR 26/2012/M [corpo] art. 23 n.º 7 (vigor 1900-01-01). The training plan weighs 50 % in the art. 21
final grade (both in ten-thousandths; floor). -/
def gradeWithPlan (base plan : Nat) : Nat := (base + plan) / 2

/-- The bonus is monotone in the mention. -/
theorem bonus_monotone (a b : Mention) (h : a.rank ≤ b.rank) : bonusMonths a ≤ bonusMonths b := by
  cases a <;> cases b <;> simp_all [Mention.rank, bonusMonths]

/-! ## DRR 26/2012/M art. 24-25 (working-day indices) -/

/-- Source: DRR 26/2012/M [corpo] art. 24 n.º 1 (vigor 1900-01-01). Reclamation within 10 working days from
notification of the final appraisal. -/
def reclamationInTime (notified filed : Nat) : Bool := decide (notified ≤ filed ∧ filed ≤ notified + 10)

/-- Source: DRR 26/2012/M [corpo] art. 24 n.º 1 (vigor 1900-01-01). Decision on the reclamation due 15 working days
after it is filed. -/
def reclamationDecisionDue (filed : Nat) : Nat := filed + 15

/-- Source: DRR 26/2012/M [corpo] art. 24 n.º 3 (vigor 1900-01-01). No reclamation (in time) = acceptance. -/
def appraisalAccepted (reclamation : Option Nat) (notified : Nat) : Bool :=
  match reclamation with
  | none => true
  | some f => !reclamationInTime notified f

/-- Source: DRR 26/2012/M [corpo] art. 25 n.º 1 (vigor 1900-01-01). Appeal within 10 working days from
notification of the decision on the reclamation. -/
def appealInTime (notified filed : Nat) : Bool := decide (notified ≤ filed ∧ filed ≤ notified + 10)

/-- Source: DRR 26/2012/M [corpo] art. 25 n.º 4-8 (vigor 1900-01-01). Latest homologation day, counted from the
notification of the respondent (`respNotified`): 10 days to counter-allege, 5 to notify the arbiters, on
disagreement 2 more to designate the third (counted from knowledge of the disagreement, here at the end of the 5),
10 for the proposal, 5 for homologation. -/
def homologationDue (respNotified : Nat) (agreed : Bool) : Nat :=
  respNotified + 10 + 5 + (if agreed then 0 else 2) + 10 + 5

theorem homologation_window (r : Nat) (a : Bool) :
    r + 30 ≤ homologationDue r a ∧ homologationDue r a ≤ r + 32 := by
  unfold homologationDue; split <;> omega

/-! ## DRR 26/2012/M art. 34 -/

/-- Source: DRR 26/2012/M [corpo] art. 34 n.º 1 (vigor 1900-01-01). For the first progression, the teacher opts for
the most favourable of the grades under DLR 17/2010/M and the first grade under this decree. -/
def firstProgressionGrade (oldGrades : List Nat) (firstNew : Nat) : Nat :=
  oldGrades.foldl max firstNew

/-- Source: DRR 26/2012/M [corpo] art. 34 n.º 4 (vigor 1900-01-01). Regulations due 180 days after entry into force. -/
def regulationDue (entry : Date) : Date := entry.addDays 180

/-- Source: DRR 26/2012/M [corpo] art. 34 n.º 3 (vigor 1900-01-01). The regime is reviewed during the fourth year of
validity: year index (from entry into force, 1-based) in which the review takes place. -/
def reviewYear : Nat := 4

theorem firstProgression_ge_new (l : List Nat) (n : Nat) : n ≤ firstProgressionGrade l n := by
  unfold firstProgressionGrade
  induction l generalizing n with
  | nil => simp
  | cons x xs ih => simp [List.foldl]; exact Nat.le_trans (Nat.le_max_left n x) (ih _)

/-! ## Lei 13/2023 -/

/-- Source: Lei 13/2023 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Private entities benefiting from European funds
above 25 000 EUR per application are subject to the specific labour-law check (cents). -/
def labourCheckRequired (privateEntity : Bool) (fundsPerApplication : Cents) : Bool :=
  privateEntity && decide (fundsPerApplication > 2500000)

theorem labourCheck_threshold_exclusive : labourCheckRequired true 2500000 = false := by decide

/-- Source: Lei 13/2023 [decreto] art. 32 n.º 2, 6 (vigor 1900-01-01). Government deadlines: 60 days. -/
def governmentDeadline (entry : Date) : Date := entry.addDays 60

/-- Source: Lei 13/2023 [decreto] art. 32 n.º 4-5 (vigor 1900-01-01). FGCT obligations suspended while the
medium-term income agreement is in force; FCT obligations suspended until the amendments to the FCT regime enter
into force. -/
def obligationSuspended (fgct : Bool) (agreementInForce fctAmendmentInForce : Bool) : Bool :=
  if fgct then agreementInForce else !fctAmendmentInForce

/-- Source: Lei 13/2023 [decreto] art. 32 n.º 1 (vigor 1900-01-01). DL 260/2009 art. 11 n.º 2 stays in force until
the regulatory decree enters into force. -/
def dl260Art11n2InForce (regulatoryDecreeInForce : Bool) : Bool := !regulatoryDecreeInForce

/-- Aspects of a pre-existing contract. -/
inductive Aspect | validity | priorFacts | fixedTermAdmissibilityRenewalDuration | other
  deriving DecidableEq, Repr

/-- Source: Lei 13/2023 [decreto] art. 35 n.º 1, 6 (vigor 1900-01-01). Whether the new CT wording governs an aspect
of a contract (`true` = new): contracts concluded before entry into force are subject to the new wording, except
validity, effects of earlier facts and, for fixed-term (and temporary-work renewal), admissibility, renewal and
duration. -/
def newRegimeApplies (concludedBefore : Bool) (fixedTermOrTemp : Bool) (a : Aspect) : Bool :=
  if !concludedBefore then true
  else match a with
    | .validity | .priorFacts => false
    | .fixedTermAdmissibilityRenewalDuration => !fixedTermOrTemp
    | .other => true

/-- Source: Lei 13/2023 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Compensation under CT art. 366 n.º 1: the new
wording only for the period after entry into force; the rules per period are parameters. -/
def compensation (oldRule newRule : Nat → Cents) (daysBefore daysAfter : Nat) : Cents :=
  oldRule daysBefore + newRule daysAfter

/-- Source: Lei 13/2023 [decreto] art. 35 n.º 3 (vigor 1900-01-01). IRCT clauses contrary to mandatory CT rules
must be amended at the first revision within 12 months after entry into force, else they are null. -/
def irctClauseNull (entry : Date) (revision : Option Date) (amended : Bool) : Bool :=
  let limit : Date := ⟨entry.y + 1, entry.m, entry.d⟩
  match revision with
  | some r => decide (r ≤ limit) && !amended
  | none => false

/-- Source: Lei 13/2023 [decreto] art. 35 n.º 5 (vigor 1900-01-01). Transitional period for IRCT overtime pay
clauses until 1 January 2024. -/
def overtimeTransitionEnd : Date := ⟨2024, 1, 1⟩

/-- For a 2023 entry into force later than 1 January, the overtime transition (n.º 5) ends before the end of the
12-month window of n.º 3. -/
theorem overtime_transition_shorter (e : Date) (hy : e.y = 2023) (hm : 1 ≤ e.m) (hl : e.m > 1 ∨ e.d > 1) :
    overtimeTransitionEnd < (⟨e.y + 1, e.m, e.d⟩ : Date) := by
  show Date.key _ < Date.key _
  simp only [Date.key, overtimeTransitionEnd]; omega

/-- A contract started after entry into force is governed only by the new rule. -/
theorem compensation_new_only (o n : Nat → Cents) (ho : o 0 = 0) (d : Nat) :
    compensation o n 0 d = n d := by simp [compensation, ho]

/-! ## Lei 88/2017 -/

/-- Source: Lei 88/2017 [decreto] art. 12 n.º 5-6 (vigor 1900-01-01). In contraordenação proceedings the DEI issued
by the administrative entity must be validated by the MP within 10 days of receipt (day indices). -/
def validationInTime (received validated : Nat) : Bool := decide (received ≤ validated ∧ validated ≤ received + 10)

/-- Issuers. -/
inductive Issuer | judicialAuthority | eurojustMember | adminEntityWithMP
  deriving DecidableEq, Repr

/-- Source: Lei 88/2017 [decreto] art. 12 n.º 1, 3, 5 (vigor 1900-01-01). Who may issue: in contraordenação only the
administrative entity (with MP validation); otherwise the judicial authority directing the phase, or the national
EUROJUST member in the cases of Lei 36/2003 art. 8 n.º 3-4 (`eurojustCase`). -/
def mayIssue (contraordenacao eurojustCase : Bool) : Issuer → Bool
  | .adminEntityWithMP => contraordenacao
  | .judicialAuthority => !contraordenacao
  | .eurojustMember => !contraordenacao && eurojustCase

/-- Grounds of art. 22 n.º 1. -/
structure Grounds where
  notOffenceInPT : Bool        -- a)
  annexIV : Bool               -- a) exception
  maxPenaltyYears : Nat        -- a) exception, in the issuing State
  secrecyImmunity : Bool       -- b)
  nationalSecurity : Bool      -- c)
  measureNotAdmittedArt5bc : Bool -- d)
  neBisInIdem : Bool           -- e)
  territorialNoOffence : Bool  -- f)
  fundamentalRights : Bool     -- g)
  thresholdNotMet : Bool       -- h)
  differentTaxRegime : Bool    -- n.º 3: never a ground

/-- Source: Lei 88/2017 [decreto] art. 22 n.º 1-3 (vigor 1900-01-01). Recognition/execution may be refused. a) is
excluded for annex IV offences punishable with at least 3 years; a) and h) do not apply to the art. 21 n.º 2
measures (`art21n2Measure`); a different tax/customs/exchange regime is not a ground. -/
def mayRefuse (g : Grounds) (art21n2Measure : Bool) : Bool :=
  let a := g.notOffenceInPT && !(g.annexIV && decide (g.maxPenaltyYears ≥ 3)) && !art21n2Measure
  let h := g.thresholdNotMet && !art21n2Measure
  a || g.secrecyImmunity || g.nationalSecurity || g.measureNotAdmittedArt5bc || g.neBisInIdem ||
    g.territorialNoOffence || g.fundamentalRights || h

/-- Source: Lei 88/2017 [decreto] art. 22 n.º 4 (vigor 1900-01-01). Prior consultation of the issuing authority is
required before refusing on grounds b), c), e), f) or g). -/
def consultationRequired (g : Grounds) : Bool :=
  g.secrecyImmunity || g.nationalSecurity || g.neBisInIdem || g.territorialNoOffence || g.fundamentalRights

/-- For art. 21 n.º 2 measures, absence of double criminality alone never allows refusal. -/
theorem art21n2_no_double_criminality (g : Grounds)
    (h : g.secrecyImmunity = false ∧ g.nationalSecurity = false ∧ g.measureNotAdmittedArt5bc = false ∧
      g.neBisInIdem = false ∧ g.territorialNoOffence = false ∧ g.fundamentalRights = false) :
    mayRefuse g true = false := by
  obtain ⟨h1, h2, h3, h4, h5, h6⟩ := h
  simp [mayRefuse, h1, h2, h3, h4, h5, h6]

/-- Source: Lei 88/2017 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Acknowledgement of receipt within one week
(7 days) of receipt. -/
def acknowledgementInTime (received ack : Nat) : Bool := decide (received ≤ ack ∧ ack ≤ received + 7)

/-- Source: Lei 88/2017 [decreto] art. 26 n.º 1, 4-5 (vigor 1900-01-01). Recognition decision due 30 days after
receipt, extended by at most 30 days when the issuing authority is informed of the delay. -/
def recognitionDue (received : Nat) (delayInformed : Bool) : Nat :=
  received + 30 + (if delayInformed then 30 else 0)

/-- Source: Lei 88/2017 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Execution within 90 days of the recognition
decision when there is no ground for postponement or the evidence is held by national authorities. -/
def executionDue (decision : Nat) (noPostponement evidenceHeld : Bool) : Option Nat :=
  if noPostponement || evidenceHeld then some (decision + 90) else none

/-- The longest path from receipt to execution under art. 26 n.º 1-5 is 150 days. -/
theorem max_receipt_to_execution (r : Nat) (inf : Bool) (d : Nat) (hd : d ≤ recognitionDue r inf) :
    ∀ t, executionDue d true false = some t → t ≤ r + 150 := by
  intro t ht
  simp [executionDue] at ht
  unfold recognitionDue at hd
  split at hd <;> omega

/-- Source: Lei 88/2017 [decreto] art. 34 n.º 1-2 (vigor 1900-01-01). Immunity of a transferred person ends when,
for 15 consecutive days from the date their presence ceased to be required, they could leave voluntarily and stayed
or, having left, returned. -/
def immunityCeased (consecutiveDaysCouldLeave : Nat) (stayed returned : Bool) : Bool :=
  decide (consecutiveDaysCouldLeave ≥ 15) && (stayed || returned)

/-- Source: Lei 88/2017 [decreto] art. 43 n.º 3 (vigor 1900-01-01). Notified State answers within at most 96 hours
of the notification. -/
def notifiedStateAnswerInTime (hoursAfter : Nat) : Bool := decide (hoursAfter ≤ 96)

/-- Source: Lei 88/2017 [decreto] art. 43 n.º 6 (vigor 1900-01-01). The DCCI transmits the notification to DIAP
Lisboa within at most 48 hours. -/
def dcciTransmissionInTime (hours : Nat) : Bool := decide (hours ≤ 48)

/-- If the DCCI uses its full 48 hours, DIAP and the judge still have 48 of the 96 hours. -/
theorem judge_time_left (h : Nat) (hh : dcciTransmissionInTime h = true) : 96 - h ≥ 48 := by
  simp [dcciTransmissionInTime] at hh; omega

/-- Source: Lei 88/2017 [decreto] art. 43 n.º 1 (vigor 1900-01-01). When the intercepting State notifies: before
the interception if it knows the target is (will be) in the notified State, else as soon as it learns it. -/
def notifyBeforeInterception (knownInNotifiedState : Bool) : Bool := knownInNotifiedState

/-- Source: Lei 88/2017 [decreto] art. 44 n.º 4 (vigor 1900-01-01). Decision on a provisional measure: as soon as
possible and, whenever practicable, within 24 hours of receipt. -/
def provisionalDecisionInTime (practicable : Bool) (hours : Nat) : Bool :=
  !practicable || decide (hours ≤ 24)

/-- Source: Lei 88/2017 [decreto] art. 44 n.º 6-8 (vigor 1900-01-01). The provisional measure is maintained unless
the issuing authority ends it (n.º 8), or the executing authority ends it under conditions set after consultation
(n.º 6) and after informing the issuing authority (n.º 7). -/
def provisionalMeasureMaintained (issuerEnded conditionExpired issuerInformed : Bool) : Bool :=
  !(issuerEnded || (conditionExpired && issuerInformed))

/-! ## Portaria 246/2022 -/

/-- Source: Portaria 246/2022 [corpo] art. 6 n.º 4-5 (vigor 2024-01-16). A Formação Emprego + Digital course lasts
25 to 200 hours; tailor-made courses are exempt from the minimum. -/
def empregoCourseValid (hours : Nat) (tailorMade : Bool) : Bool :=
  decide (hours ≤ 200) && (tailorMade || decide (hours ≥ 25))

/-- Source: Portaria 246/2022 [corpo] art. 6 n.º 5 (vigor 2024-01-16). At most 50 % of the project in tailor-made
courses (shares measured in the same unit, e.g. hours). -/
def empregoProjectValid (courses : List (Nat × Bool)) : Bool :=
  let total : Nat := (courses.map (·.1)).foldl (· + ·) 0
  let tailored : Nat := ((courses.filter (·.2)).map (·.1)).foldl (· + ·) 0
  courses.all (fun c => empregoCourseValid c.1 c.2) && decide (2 * tailored ≤ total)

/-- Source: Portaria 246/2022 [corpo] art. 14 n.º 3 c) (vigor 2024-01-16). Líder + Digital courses preferably last
80 to 200 hours (a preference, not a validity condition). -/
def liderPreferredDuration (hours : Nat) : Bool := decide (80 ≤ hours ∧ hours ≤ 200)

/-- Source: Portaria 246/2022 [corpo] art. 26 n.º 1 b) (vigor 2024-01-16). Formador + Digital courses for highly
specialised digital professionals last 20 to 30 hours. -/
def formadorTechDurationValid (hours : Nat) : Bool := decide (20 ≤ hours ∧ hours ≤ 30)

/-- Uniform group-size rule: within `[lo, hi]`, or outside with justification, adequate conditions and IEFP
authorisation. -/
def groupValid (lo hi n : Nat) (justified adequate authorised : Bool) : Bool :=
  decide (lo ≤ n ∧ n ≤ hi) || (justified && adequate && authorised)

/-- Source: Portaria 246/2022 [corpo] art. 7 n.º 1-2 (vigor 1900-01-01). Formação Emprego + Digital groups: 12-30. -/
def empregoGroupValid := groupValid 12 30

/-- Source: Portaria 246/2022 [corpo] art. 15 n.º 1-2 (vigor 1900-01-01). Líder + Digital groups: 12-30. -/
def liderGroupValid := groupValid 12 30

/-- Source: Portaria 246/2022 [corpo] art. 27 n.º 1-2 (vigor 1900-01-01). Formador + Digital groups: 12-20. -/
def formadorGroupValid := groupValid 12 20

/-- Every group admissible for Formador + Digital is admissible for the other two measures; 21-30 is the gap. -/
theorem formador_stricter (n : Nat) (j a u : Bool) :
    formadorGroupValid n j a u = true → empregoGroupValid n j a u = true := by
  cases j <;> cases a <;> cases u <;> simp [formadorGroupValid, empregoGroupValid, groupValid] <;> omega

theorem formador_gap : formadorGroupValid 25 false false false = false ∧
    empregoGroupValid 25 false false false = true := by decide

/-- The Líder preferred range lies inside the Emprego + Digital validity range. -/
theorem lider_within_emprego (h : Nat) (hp : liderPreferredDuration h = true) :
    empregoCourseValid h false = true := by
  simp [liderPreferredDuration, empregoCourseValid] at *; omega

/-- Source: Portaria 246/2022 [corpo] art. 37 n.º 1 (vigor 2024-01-16). Specific regulations approved within 10 days
(measure of art. 1 n.º 2 a)) or 60 days (b)-d)) of entry into force. -/
def regulationDeadline (entry : Date) (measureA : Bool) : Date :=
  entry.addDays (if measureA then 10 else 60)

end Law.Acts.Varios.P1808
