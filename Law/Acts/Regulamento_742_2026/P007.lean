import Law.Common

/-!
# Regulamento n.º 742/2026 (INA, I. P. internship rules) — batch 007

## Articles formalized (context `anexo`)
4, 5, 6, 9, 10, 16, 19, 20, 21. Nothing triaged.

## Modelling choices and readings
* Durations are a `Span` of whole months plus extra days (the caller keeps `days` below one month). The statute's
  thresholds are whole months, so "não superior a três meses" is `atMost 3`, "inferior a três meses" is `below 3`,
  "superior a três meses" is `¬ atMost 3`, "duração de seis meses" is `exactly 6`.
* Art. 20 n.º 1 "tem a duração de seis meses" is read as a fixed length; the only other admissible length is the
  exceptional short internship of n.º 2 (`atMost 3`). Hence durations strictly between three and six months are not
  admissible, and the stipend of art. 6 n.º 4 / art. 21 n.º 2 ("superior a três meses") in fact reaches only six-month
  internships (`stipend_iff_six_months`). This is a note, not a finding.
* Art. 5 n.º 5 / n.º 6 "15 dias" / "30 dias" are read as calendar days (`Date.addDays`); the deadline day counts.
* Art. 9 n.º 2 / art. 10: the working-day calendar is an input `workday : Date → Bool`. Art. 10 "antecedência de
  10 dias úteis" is counted back from the effective date: at least 10 working days in the interval
  [notice date, effective date).
* Art. 9: the suspension caps ("não superior a um mês" / "seis meses") are encoded as the condition for the suspension
  regime to apply; the regulation does not say what happens beyond the cap. Causes are open-ended ("nomeadamente"), so
  only the side they relate to (INA or trainee) is an input.
* Art. 10 n.º 4 lists causes "designadamente" and n.º 1 lets INA end the internship "a qualquer momento": the causes
  are not a condition of INA's power, so they are not encoded. N.º 3 (no compensation) is encoded in `Termination`.
* Art. 19 "com mais de dezoito anos de idade" is encoded literally (age > 18, in completed years); the colloquial
  reading (18 or over) differs only at age 18 (`age_readings_differ_only_at_18`).
* Art. 21 n.º 3: each day of the internship has a `DayStatus`. All justified absences (accident ones included) count
  towards the 15-day tally of al. d); an accident absence not covered by the art. 7 n.º 2 insurance is `justifiedOther`.
  The same exclusions apply to the meal and the stipend. The regulation does not say how a non-due day reduces the
  monthly stipend, so the daily deduction is a parameter. Amounts: meal value is the INA workers' value (parameter);
  the stipend is `Law.scaled rmmg 80000` (80 % of the RMMG, exact, in 10⁻⁵ cent; RMMG is a parameter).
* Art. 5 n.º 6 "à IES (se aplicável)" is read as: for curricular internships.

## Findings
* `three_month_short_internship_needs_no_reasons` (depends on the reading): art. 20 n.º 2 makes
  short internships those whose duration «não seja superior a três meses», while n.º 3 wants in the
  contract «Os motivos que justificam a duração inferior a três meses, prevista no número anterior»,
  and art. 4 n.º 3 i) speaks of «duração inferior a três meses». If "inferior" is strict, an
  exceptional internship of exactly three months is admitted without any stated reasons. If
  «prevista no número anterior» covers every short internship of n.º 2, its contract must state them
  too and the defect disappears (the list of art. 4 n.º 3 is introduced by «designadamente», so it
  does not exclude that duty).

## Left out
Art. 4 n.º 3 g) and n.º 4 are encoded only as presence of each listed item; art. 5 n.º 2, 3 (duty to accompany and to
secure conditions) and the archiving in n.º 4, 5; art. 6 n.º 1 (no employment relationship) is encoded only as the
absence of remuneration (n.º 2).
-/

namespace Law.Acts.Regulamento_742_2026.P007

open Law

/-! ## Common vocabulary -/

/-- Internship modality (Capítulo II curricular, Capítulo III extracurricular). -/
inductive Modality | curricular | extracurricular
  deriving DecidableEq, Repr

/-- A duration: whole months plus extra days (`days` below one month). -/
structure Span where
  months : Nat
  days : Nat
  deriving DecidableEq, Repr

/-- "não superior a `n` meses". -/
def Span.atMost (s : Span) (n : Nat) : Bool := s.months < n || (s.months == n && s.days == 0)
/-- "inferior a `n` meses". -/
def Span.below (s : Span) (n : Nat) : Bool := decide (s.months < n)
/-- "duração de `n` meses". -/
def Span.exactly (s : Span) (n : Nat) : Bool := s.months == n && s.days == 0

/-! ## Art. 4 — Formalization and internship plan -/

/-- Legal instrument and its parties. -/
inductive Instrument | protocolInaIes | contractInaTrainee
  deriving DecidableEq, Repr

/-- Source: Regulamento 742/2026 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Curricular internships are formalized by
a protocol INA–IES; extracurricular ones (n.º 2) by an internship contract INA–trainee. -/
def instrument : Modality → Instrument
  | .curricular => .protocolInaIes
  | .extracurricular => .contractInaTrainee

/-- Items present in a protocol or contract (art. 4 n.º 3 a) to i)). -/
structure AgreementContents where
  parties : Bool
  duration : Bool
  units : Bool
  supervisorAndAcademicAdvisor : Bool
  inaOrientador : Bool
  plan : Bool
  operatingRules : Bool
  allowances : Bool
  shortDurationReasons : Bool

/-- Source: Regulamento 742/2026 [anexo] art. 4 n.º 3 (vigor 1900-01-01). Required content of the protocol or
contract: a), b), c), f), g) always; d) for curricular; e), h) for extracurricular; i) for extracurricular internships
shorter than three months. -/
def agreementComplete (m : Modality) (dur : Span) (c : AgreementContents) : Bool :=
  c.parties && c.duration && c.units && c.plan && c.operatingRules &&
  (match m with
   | .curricular => c.supervisorAndAcademicAdvisor
   | .extracurricular => c.inaOrientador && c.allowances &&
       (!dur.below 3 || c.shortDurationReasons))

/-- Items present in the internship plan (art. 4 n.º 4 a) to h)). -/
structure PlanContents where
  names : Bool
  qualificationLevel : Bool
  units : Bool
  objectives : Bool
  actions : Bool
  workload : Bool
  dates : Bool
  evaluationCriteria : Bool

/-- Source: Regulamento 742/2026 [anexo] art. 4 n.º 4 (vigor 1900-01-01). Required plan content; h) evaluation
criteria only "se aplicável". -/
def planComplete (evaluationApplicable : Bool) (p : PlanContents) : Bool :=
  p.names && p.qualificationLevel && p.units && p.objectives && p.actions && p.workload && p.dates &&
  (!evaluationApplicable || p.evaluationCriteria)

/-! ## Art. 5 — Supervisor and orientador -/

inductive Role | supervisor | orientador
  deriving DecidableEq, Repr

/-- Source: Regulamento 742/2026 [anexo] art. 5 n.º 1 (vigor 1900-01-01). The Conselho Diretivo designates a
supervisor for curricular internships and an orientador for extracurricular ones. -/
def designatedRole : Modality → Role
  | .curricular => .supervisor
  | .extracurricular => .orientador

/-- Source: Regulamento 742/2026 [anexo] art. 5 n.º 4 (vigor 1900-01-01). Curricular: the supervisor revises the plan
if necessary (with the academic advisor and the trainee); a copy of the plan goes to the Conselho Diretivo. -/
def curricularPlanComplies (revisionNeeded revised copySentToBoard : Bool) : Bool :=
  (!revisionNeeded || revised) && copySentToBoard

/-- Source: Regulamento 742/2026 [anexo] art. 5 n.º 5 (vigor 1900-01-01). Extracurricular: the orientador and the
trainee draw up the plan within 15 days after the start; a copy goes to the Conselho Diretivo. -/
def extracurricularPlanComplies (start drafted : Date) (copySentToBoard : Bool) : Bool :=
  decide (drafted ≤ start.addDays 15) && copySentToBoard

/-- Final report delivered to the trainee. -/
structure Report where
  delivered : Date
  copyToBoard : Bool
  copyToIes : Bool
  mentionsEachUnit : Bool

/-- Source: Regulamento 742/2026 [anexo] art. 5 n.º 6 (vigor 1900-01-01). Report within 30 days after the end, copy to
the Conselho Diretivo and (curricular) to the IES; n.º 7: if the trainee worked with more than one unit, the report
covers each unit. -/
def reportComplies (m : Modality) (endDate : Date) (multipleUnits : Bool) (r : Report) : Bool :=
  decide (r.delivered ≤ endDate.addDays 30) && r.copyToBoard &&
  (m != .curricular || r.copyToIes) && (!multipleUnits || r.mentionsEachUnit)

/-! ## Art. 6 and 21 — Charges borne by INA -/

/-- What INA pays. -/
structure Charges where
  remuneration : Bool
  mealAllowance : Bool
  accidentInsurance : Bool
  stipend : Bool
  deriving DecidableEq, Repr

/-- Source: Regulamento 742/2026 [anexo] art. 6 n.º 2 (vigor 1900-01-01). No remuneration in any internship; n.º 3:
in extracurricular internships INA bears the meal allowance and work-accident insurance; n.º 4: and a stipend when
the duration exceeds three months. -/
def inaCharges (m : Modality) (dur : Span) : Charges :=
  match m with
  | .curricular => ⟨false, false, false, false⟩
  | .extracurricular => ⟨false, true, true, !dur.atMost 3⟩

/-- No internship ever carries remuneration, and the stipend only comes on top of the meal allowance. -/
theorem no_remuneration_and_stipend_implies_meal (m : Modality) (dur : Span) :
    (inaCharges m dur).remuneration = false ∧
    ((inaCharges m dur).stipend = true → (inaCharges m dur).mealAllowance = true) := by
  cases m <;> simp [inaCharges]

/-- Status of one internship day for art. 21 n.º 3. -/
inductive DayStatus
  | present
  | suspended                  -- al. a): suspension under art. 9
  | unjustified                -- al. b)
  | justifiedAccidentCovered   -- al. c): accident covered by the art. 7 n.º 2 insurance
  | justifiedOther             -- other justified absences, subject to al. d)
  deriving DecidableEq, Repr

/-- Source: Regulamento 742/2026 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Number of days for which the allowances
are due: not for suspension days, unjustified absences, covered accident absences, nor justified absences beyond the
15th (consecutive or not) in the internship. `j` = justified absences so far. -/
def dueDays : List DayStatus → Nat → Nat
  | [], _ => 0
  | .present :: r, j => 1 + dueDays r j
  | .suspended :: r, j => dueDays r j
  | .unjustified :: r, j => dueDays r j
  | .justifiedAccidentCovered :: r, j => dueDays r (j + 1)
  | .justifiedOther :: r, j => (if j < 15 then 1 else 0) + dueDays r (j + 1)

/-- Source: Regulamento 742/2026 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Meal allowance (extracurricular only):
the INA workers' daily meal value for each due day of internship. -/
def mealAllowance (m : Modality) (workerMealValue : Cents) (days : List DayStatus) : Cents :=
  match m with
  | .curricular => 0
  | .extracurricular => workerMealValue * (dueDays days 0 : Int)

/-- Source: Regulamento 742/2026 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Monthly stipend: 80 % of the RMMG, exact,
in 10⁻⁵ cent, for extracurricular internships longer than three months. -/
def monthlyStipend (m : Modality) (dur : Span) (rmmg : Cents) : Int :=
  if m = .extracurricular && !dur.atMost 3 then scaled rmmg 80000 else 0

/-- Source: Regulamento 742/2026 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Stipend for one month after removing the
non-due days of n.º 3; the regulation gives no daily quantum, so `dailyDeduction` (10⁻⁵ cent) is a parameter. -/
def stipendForMonth (m : Modality) (dur : Span) (rmmg : Cents) (dailyDeduction : Int)
    (days : List DayStatus) : Int :=
  max 0 (monthlyStipend m dur rmmg - ((days.length - dueDays days 0 : Nat) : Int) * dailyDeduction)

/-- Due days never exceed internship days. -/
theorem dueDays_le_length (l : List DayStatus) (j : Nat) : dueDays l j ≤ l.length := by
  induction l generalizing j with
  | nil => simp [dueDays]
  | cons s r ih =>
    cases s <;> simp only [dueDays, List.length_cons]
    all_goals first
      | (have := ih j; omega)
      | (have := ih (j + 1); split <;> omega)
      | (have := ih (j + 1); omega)

/-- The 15-day cap of al. d): a run of `n` other justified absences, after `j` earlier ones, pays exactly the days
still under the cap. -/
theorem dueDays_justified_run (n j : Nat) :
    dueDays (List.replicate n .justifiedOther) j = min (j + n) 15 - min j 15 := by
  induction n generalizing j with
  | zero => simp [dueDays]
  | succ n ih =>
    simp only [List.replicate_succ, dueDays, ih]
    split <;> omega

/-- So however long the justified absences, at most 15 of them are ever paid. -/
theorem justified_absences_paid_at_most_15 (n : Nat) :
    dueDays (List.replicate n .justifiedOther) 0 = min n 15 := by
  rw [dueDays_justified_run]; omega

/-! ## Art. 9 — Suspension -/

inductive SuspensionCause | inaFact | traineeFact
  deriving DecidableEq, Repr

/-- Source: Regulamento 742/2026 [anexo] art. 9 n.º 1 (vigor 1900-01-01). The contract is suspended for a fact
relating to INA for at most one month, or to the trainee (illness, parenthood, ...) for at most six months. -/
def suspends (c : SuspensionCause) (period : Span) : Bool :=
  match c with
  | .inaFact => period.atMost 1
  | .traineeFact => period.atMost 6

/-- First working day strictly after `t`, searched within `fuel` days. -/
def firstWorkingDayAfter (workday : Date → Bool) (t : Date) (fuel : Nat := 31) : Option Date :=
  ((List.range fuel).map (fun k => t.addDays (k + 1))).find? workday

/-- Source: Regulamento 742/2026 [anexo] art. 9 n.º 2 (vigor 1900-01-01). After a trainee-side impediment ends, the
trainee reports back to INA on the first working day after its cessation (INA-side suspensions impose no such duty). -/
def returnOnTime (workday : Date → Bool) (c : SuspensionCause) (impedimentEnd presented : Date) : Bool :=
  match c with
  | .inaFact => true
  | .traineeFact =>
    match firstWorkingDayAfter workday impedimentEnd with
    | some d => decide (presented ≤ d)
    | none => false

/-! ## Art. 10 — Early termination -/

/-- Working days in the interval [a, b). -/
def workingDaysIn (workday : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter (fun k => workday (a.addDays k))).length

/-- A written notice given on `notice` for a termination effective on `effective` respects the
10-working-day advance of n.ºs 1, 2 and 5, counted back from `effective`.

Source: Regulamento 742/2026 [anexo] art. 10 n.ºs 1, 2, 5 (vigor 1900-01-01); DL 4/2015 [anexo]
art. 87 b), c) (vigor 1900-01-01), counted back. -/
def noticeOk (workday : Date → Bool) (notice effective : Date) : Bool :=
  decide (10 ≤ workingDaysIn workday notice effective)

/-- For a termination on Friday 27 March 2026 (no holidays), Sunday the 15th is too late and Friday
the 13th is in time. -/
example :
    let noticed := fun notice : Date =>
      noticeOk (fun day => decide (1 ≤ day.weekday ∧ day.weekday ≤ 5)) notice ⟨2026, 3, 27⟩
    noticed ⟨2026, 3, 15⟩ = false ∧ noticed ⟨2026, 3, 13⟩ = true := by decide +kernel

inductive Party | ina | trainee | ies
  deriving DecidableEq, Repr

/-- An early termination: who ends it, written notices given (if any), effective date. -/
structure Termination where
  by_ : Party
  noticeToTrainee : Option Date
  noticeToIes : Option Date
  noticeToIna : Option Date
  effective : Date

/-- Source: Regulamento 742/2026 [anexo] art. 10 n.º 5 (vigor 1900-01-01). INA may end any internship (n.º 1); the
trainee may; the IES only in curricular internships. -/
def mayTerminate (m : Modality) : Party → Bool
  | .ina => true
  | .trainee => true
  | .ies => m == .curricular

/-- Source: Regulamento 742/2026 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Validity of an early termination: INA
notifies the trainee 10 working days ahead, and (n.º 2) also the IES in curricular internships; the trainee or IES
(n.º 5) notifies INA at least 10 working days ahead. -/
def terminationValid (workday : Date → Bool) (m : Modality) (t : Termination) : Bool :=
  let ok : Option Date → Bool := fun o => match o with
    | some n => noticeOk workday n t.effective
    | none => false
  mayTerminate m t.by_ &&
  match t.by_ with
  | .ina => ok t.noticeToTrainee && (m != .curricular || ok t.noticeToIes)
  | .trainee | .ies => ok t.noticeToIna

/-- Source: Regulamento 742/2026 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Early termination gives neither the trainee
nor the IES any compensation, whoever terminates. -/
def compensationDue (_m : Modality) (_t : Termination) : Cents := 0

/-- An IES can never validly end an extracurricular internship. -/
theorem ies_cannot_end_extracurricular (w : Date → Bool) (t : Termination) (h : t.by_ = .ies) :
    terminationValid w .extracurricular t = false := by
  simp [terminationValid, mayTerminate, h]

/-! ## Art. 16 — Curricular duration -/

/-- Source: Regulamento 742/2026 [anexo] art. 16 (vigor 1900-01-01). A curricular internship lasts at most six months,
is not renewable, and matches the study plan approved by the IES. -/
def curricularDurationOk (dur : Span) (renewed matchesStudyPlan : Bool) : Bool :=
  dur.atMost 6 && !renewed && matchesStudyPlan

/-! ## Art. 19 — Eligibility for extracurricular internships -/

/-- Source: Regulamento 742/2026 [anexo] art. 19 (vigor 1900-01-01). Open to anyone over eighteen ("mais de dezoito
anos", literal), fluent in Portuguese, holding a licenciatura from a Portuguese or foreign IES. -/
def eligibleExtracurricular (ageYears : Nat) (fluentPortuguese hasLicenciatura : Bool) : Bool :=
  decide (18 < ageYears) && fluentPortuguese && hasLicenciatura

/-- The literal reading and the "18 or over" reading disagree exactly at age 18. -/
theorem age_readings_differ_only_at_18 (a : Nat) (f l : Bool) :
    eligibleExtracurricular a f l ≠ (decide (18 ≤ a) && f && l) ↔ (a = 18 ∧ f = true ∧ l = true) := by
  cases f <;> cases l <;> simp [eligibleExtracurricular] <;> omega

/-! ## Art. 20 — Extracurricular duration -/

/-- Source: Regulamento 742/2026 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Six months, not extendable; n.º 2:
exceptionally, a short internship of at most three months. -/
def extracurricularDurationOk (dur : Span) (exceptional extended : Bool) : Bool :=
  !extended && (dur.exactly 6 || (exceptional && dur.atMost 3))

/-- Source: Regulamento 742/2026 [anexo] art. 20 n.º 3 (vigor 1900-01-01). The contract must state the reasons for a
duration below three months. -/
def shortReasonsRequired (dur : Span) : Bool := dur.below 3

/-- Source: Regulamento 742/2026 [anexo] art. 20 n.º 4 (vigor 1900-01-01). Full-time whenever possible. -/
def regimeOk (fullTimePossible fullTime : Bool) : Bool := !fullTimePossible || fullTime

/-- Durations strictly between three and six months are never admissible. -/
theorem no_duration_between_three_and_six (dur : Span) (e x : Bool)
    (h3 : dur.atMost 3 = false) (h6 : dur.exactly 6 = false) :
    extracurricularDurationOk dur e x = false := by
  simp [extracurricularDurationOk, h3, h6]

/-- For an admissible extracurricular internship the stipend (art. 6 n.º 4, art. 21 n.º 2) is paid exactly when it
lasts six months. -/
theorem stipend_iff_six_months (dur : Span) (e x : Bool) (h : extracurricularDurationOk dur e x = true) :
    (inaCharges .extracurricular dur).stipend = dur.exactly 6 := by
  cases dur with
  | mk mo d =>
    simp only [extracurricularDurationOk, Span.exactly, Span.atMost, inaCharges] at h ⊢
    cases e <;> cases x <;> simp at h ⊢
    · obtain ⟨rfl, rfl⟩ := h; decide
    · rcases h with ⟨rfl, rfl⟩ | h | ⟨rfl, rfl⟩
      · decide
      · have : mo ≠ 6 := by omega
        simp [h, this]
      · decide

/-- Finding (depends on the reading): with "inferior" strict, an exceptional extracurricular
internship of exactly three months is admissible, its contract is complete without stating any
reasons, and art. 20 n.º 3 requires none; one day less and it does. There is no defect if n.º 3
covers every short internship of n.º 2. -/
theorem three_month_short_internship_needs_no_reasons :
    let c : AgreementContents := ⟨true, true, true, false, true, true, true, true, false⟩
    extracurricularDurationOk ⟨3, 0⟩ true false = true ∧
    agreementComplete .extracurricular ⟨3, 0⟩ c = true ∧
    shortReasonsRequired ⟨3, 0⟩ = false ∧
    agreementComplete .extracurricular ⟨2, 29⟩ c = false ∧
    shortReasonsRequired ⟨2, 29⟩ = true := by
  decide

end Law.Acts.Regulamento_742_2026.P007
