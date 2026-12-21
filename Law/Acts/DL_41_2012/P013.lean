import Law.Common

/-!
# DL 41/2012 (Estatuto da Carreira Docente, annex): articles 22 to 94 (batch 013)

## Articles formalized
* 22: general admission requirements (n.º 1 b) to e)), physical and psychic requirements (n.os 2 to 4), the
  two-year impediment for proven alcoholism or drug dependence (n.º 6).
* 27: which absences the quadros de zona pedagógica cover (n.º 2), compared with the short absences of 82 n.º 5.
* 31, 32: probation period: early probation (31 n.º 3), mentor eligibility (n.º 4), no accumulation (n.º 6),
  suspension (n.º 9) and repetition (n.º 11), outcomes by mention (n.os 12 to 14), candidature bar (n.º 15),
  counting of time (n.os 16, 17); conversion into definitive appointment (32: start of school year, 1 September,
  promotion at least 20 days before the term).
* 37: progression requirements (n.os 2 to 4), module lengths (n.º 5), progression moment and pay start (n.º 8).
* 39: technical-pedagogical functions counted for progression (two-year limit, ≥ Bom).
* 42: who is evaluated (n.os 4, 6), cycle length (n.º 3), when external evaluation is obligatory (n.º 10).
* 46: conversion of the 1–10 classification into mentions (n.º 3) and the 95 % lective-component condition (n.º 10).
* 47: reclamação / recurso periods and the three-arbiter commission.
* 48: effects of each mention (bonus months, time counting, inquiry, three-year bar, +1 valor in the concurso).
* 54: one / two-year reduction for a master / doctorate.
* 62, 83: overtime pay (125 % / 150 %, nocturnal × 1,25), the 5-hour weekly cap, who should not get overtime,
  hourly basis on the lective component of art. 77.
* 63: performance prize: entitlement and year of payment.
* 69: duration of requisição / destacamento (4 or 9 school years), the four-year bars of n.os 4 a) and 6.
* 76, 77, 78, 79, 82: weekly hours (35), lective component (25 / 22), at most six consecutive lective periods,
  age/service reductions and full dispensation, the non-lective component, substitution in short absences.
* 87, 88, 89: holidays of contracted teachers with < 1 year (2,5 days × 0,833, rounded up), split into two periods,
  accumulation up to 30 working days.
* 94: what counts as a day of absence, period units, meetings, grounds that can justify an absence from exams.

## Modelling choices and readings
* Mentions are an ordered type `Mencao`; "igual ou superior a Bom" is `atLeast .bom`.
* The 46 classification is in hundredths (1,00 to 10,00 → 100..1000). The percentile position is an input (it
  depends on the universe set by despacho, n.º 4), as is whether classes were observed.
* Career time is counted in months. 48 n.º 1 a) / b) bonuses and 54 reductions are subtracted from the module of
  37 n.º 5 with truncation at 0; the statute does not say what happens to an excess (`art54_48_excess_in_5th`).
* 39: read as "the first two years count if ≥ Bom during the period; the excess counts only if the first evaluation
  after the return is ≥ Bom".
* 62 n.º 2: the nocturnal hour is 1,25 × the diurnal overtime hour of the same rank (first hour or subsequent).
* 83 n.º 6: read as "the hourly value is the weekly lective pay divided by the art. 77 lective hours"; the pay figure
  comes from the general law and is an input.
* 87 n.º 2: integer part of 2,5 × complete months, times 0,833, rounded up; n.º 3 counts a residual > 15 days as a
  month.
* Periods in days (47, 82 n.º 6) take elapsed days as inputs; working-day calendars are left to the caller.
* Judgment facts (fitness, "motivos atendíveis", "conveniência de serviço", agreement) are `Bool` inputs.

## Notes (not findings)
* 79 n.º 1: 2 + 2 + 4 = 8, so the "limite de oito horas" never binds (`art79_cap_never_binds`).
* 37 n.º 2 c): 25 hours in the two-year 5.º escalão and 50 hours in the four-year others are the same yearly rate
  (`art37_training_proportional`); 42 n.º 10 b) (external evaluation in the 2.º and 4.º escalões) matches 37 n.º 3 a)
  (observation to reach the 3.º and 5.º) (`art42_external_matches_art37`); 37 n.º 4 = 48 n.º 1 c).
* 37 n.º 8 b) fixes the moment of progression to the 5.º / 7.º escalões at "a data em que o docente obteve vaga";
  a teacher exempt from the vacancy by n.º 4 (Excelente / Muito Bom) has no moment under the literal text
  (`art37_n8_no_date_for_exempt`). Read as a gap filled by n.º 8 a) by analogy; a note, as the right to progress is
  not removed.
* 27 n.º 2 c) covers every temporary absence in secondary education, so absences of 1–10 days there are both a QZP
  case and a short absence of 82 n.º 5 (`art27_art82_overlap_secundario`); 27 n.º 2 c) itself reserves the school's
  tasks "nos casos de ausências de curta duração". For basic education the two articles partition absences exactly
  (`art27_art82_partition_basic`).
* Educação especial is covered by 77 n.º 2 and 79 n.º 1 but has no period unit in 94 n.º 2 and no threshold in
  27 n.º 2 / 82 n.º 5 (`art94_periodMinutes` returns `none`).
* 79 n.º 2 covers pre-school / 1.º ciclo teachers only "em regime de monodocência"; others in those levels have no
  reduction rule here.
* Cross-references that drifted after renumbering of art. 31: 32 n.º 3 cites "n.os 8 a 10" for the extension (now
  n.os 9 to 11; n.º 8 is the regulation of evaluation); 32 n.º 4 cites n.º 16 (time counted for progression) where
  the automatic conversion fits n.º 17 (contract time). Read literally neither changes the outcome (n.º 16's ≥ Bom
  condition already yields conversion by 32 n.º 1). 69 n.º 6 cites "alínea c) do n.º 3", which has no alíneas;
  the licence is 69 n.º 4 c). 46 n.º 9 speaks of "percentagens referidas no n.º 4", which states percentiles.
* 31 n.º 9 / n.º 11: illness is an absence equiparated to service (art. 103 b), read from the DB), so a long sick
  leave could fall under both; n.º 11 opens with "Para além dos motivos referidos no n.º 9", read as excluding them.
* 54: whether a master and later a doctorate stack is not said; 63: whether an evaluation already used for a prize
  can count again is not said (the history input is "since the last prize").
* The national statute cannot be compared here with the regional statutes (block 8); a cross-block comparison issue
  can be opened after both are merged.

## Findings
* 48 n.º 7: depends on the reading. For contracted teachers, the «menção qualitativa de Muito Bom ou
  Bom» in the last evaluation adds «1 valor à graduação dos candidatos». Excelente is not named.
  - The two mentions are the only ones that count: read literally, an Excelente gets less than a Bom
    (`art48_n7_excelente_gets_less`). Contracted teachers are evaluated (42 n.º 6) on the same scale
    (46 n.º 3), and 48 n.º 1 e) (no bonus for Excelente / Muito Bom in the concurso) applies only to
    «docentes da carreira», so no other number gives them the value.
  - Excelente, which is above Muito Bom in 46 n.º 3, is covered a fortiori: it also adds 1 valor. No
    defect. No theorem encodes this reading.

## Left out
* 22 n.º 5 (verification "nos termos da lei geral"), 27 n.os 1 and 3, 31 n.os 5, 7, 8, 32 procedure, 37 n.os 7, 9
  (portaria, listing), 39 n.os 3 to 5, 42 n.os 1, 2, 8, 9, 46 n.º 4, 54 n.º 4, 78 n.os 1, 2, 82 n.os 1 to 4, 88 n.os 3
  and 4: definitions, purposes or procedure with no decidable condition.
-/

namespace Law.Acts.DL_41_2012.P013

open Law

/-! ## Shared types -/

/-- Qualitative mentions of the performance evaluation (46 n.º 3), lowest first. -/
inductive Mencao
  | insuficiente | regular | bom | muitoBom | excelente
  deriving DecidableEq, Repr

def Mencao.rank : Mencao → Nat
  | .insuficiente => 0 | .regular => 1 | .bom => 2 | .muitoBom => 3 | .excelente => 4

/-- `m.atLeast n`: mention `m` is equal to or higher than `n`. -/
def Mencao.atLeast (m n : Mencao) : Bool := decide (n.rank ≤ m.rank)

/-- Teaching levels used by the statute (77, 79, 82, 94). -/
inductive Level
  | preEscolar | ciclo1 | ciclo2 | ciclo3 | secundario | especial
  deriving DecidableEq, Repr

/-- Same day and month `n` years later (a 29 February start is left to the caller). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-! ## Art. 22 — admission requirements -/

structure Candidate where
  /-- b) professional qualification for the level and recruitment group. -/
  qualified : Bool
  /-- c) military or civic duties met, or not obligatory. -/
  militaryOrCivicMet : Bool
  /-- d) not barred from public functions nor interdicted for these functions. -/
  notBarred : Bool
  /-- e) physical robustness, psychic profile and personality (judgment). -/
  fitForFunction : Bool
  /-- e) mandatory vaccinations complied with. -/
  vaccinated : Bool

/-- Source: DL 41/2012 [anexo] art. 22 n.º 1 (vigor 2016-06-18). General admission requirements b) to e); a) was
declared unconstitutional and f) is revoked, so they impose nothing. -/
def art22_generalRequirements (c : Candidate) : Bool :=
  c.qualified && c.militaryOrCivicMet && c.notBarred && c.fitForFunction && c.vaccinated

/-- Source: DL 41/2012 [anexo] art. 22 n.º 2 (vigor 2016-06-18). Physical requirement: no lesion or illness
(certified) that prevents teaching or would be aggravated by it; n.º 3: a disability is no impediment while it is
compatible with the recruitment group's requirements. -/
def art22_physicalOk (disablingLesion hasDisability disabilityCompatible : Bool) : Bool :=
  !disablingLesion && (!hasDisability || disabilityCompatible)

/-- Source: DL 41/2012 [anexo] art. 22 n.º 4 (vigor 2016-06-18). Psychic requirement: no personality trait or
neuropsychiatric condition endangering the relation with pupils, hindering teaching or aggravated by it. -/
def art22_psychicOk (riskyCondition : Bool) : Bool := !riskyCondition

/-- Source: DL 41/2012 [anexo] art. 22 n.º 6 (vigor 2016-06-18). Proven alcoholism or drug dependence prevents
teaching for two years, counted from the proof. -/
def art22_dependencyImpediment (proof today : Date) : Bool :=
  decide (proof ≤ today) && decide (today < addYears proof 2)

/-! ## Art. 27 and 82 n.º 5 — absences covered by the QZP and short absences -/

/-- Source: DL 41/2012 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Absences for which QZP teachers substitute:
annual absences; temporary absences above 5 (pre-school, 1.º ciclo) or 10 (2.º, 3.º ciclos) lective days; any
temporary absence in secondary education. -/
def art27_qzpSubstitution (lvl : Level) (annual : Bool) (lectiveDays : Nat) : Bool :=
  annual ||
  match lvl with
  | .preEscolar | .ciclo1 => decide (lectiveDays > 5)
  | .ciclo2 | .ciclo3 => decide (lectiveDays > 10)
  | .secundario => decide (lectiveDays > 0)
  | .especial => false

/-- Source: DL 41/2012 [anexo] art. 82 n.º 5 (vigor 1900-01-01). Short absence (for internal substitution under
n.º 3 e)): at most 5 lective days in pre-school and 1.º ciclo, at most 10 in the 2.º, 3.º ciclos and secondary. -/
def art82_shortAbsence (lvl : Level) (lectiveDays : Nat) : Bool :=
  match lvl with
  | .preEscolar | .ciclo1 => decide (lectiveDays ≤ 5)
  | .ciclo2 | .ciclo3 | .secundario => decide (lectiveDays ≤ 10)
  | .especial => false

/-- In basic education every non-annual absence is exactly one of: QZP case, short absence. -/
theorem art27_art82_partition_basic (lvl : Level) (d : Nat)
    (h : lvl = .preEscolar ∨ lvl = .ciclo1 ∨ lvl = .ciclo2 ∨ lvl = .ciclo3) :
    (art27_qzpSubstitution lvl false d = true ↔ art82_shortAbsence lvl d = false) := by
  rcases h with h | h | h | h <;> subst h <;>
    simp only [art27_qzpSubstitution, art82_shortAbsence, Bool.false_or, decide_eq_true_eq,
      decide_eq_false_iff_not] <;> omega

/-- In secondary education absences of 1 to 10 days are both a QZP case and a short absence. -/
theorem art27_art82_overlap_secundario (d : Nat) (h1 : 1 ≤ d) (h2 : d ≤ 10) :
    art27_qzpSubstitution .secundario false d = true ∧ art82_shortAbsence .secundario d = true := by
  simp [art27_qzpSubstitution, art82_shortAbsence]; omega

/-! ## Art. 31 and 32 — probation period -/

/-- Source: DL 41/2012 [anexo] art. 31 n.º 3 (vigor 2023-12-30). On request, probation in the first year before
entering the career, if cumulatively: recruited in the external competition or for transitory needs before the
school year; the full school year; a timetable of at least twenty weekly hours. -/
def art31_earlyProbationAllowed (requested recruitedBeforeYear fullYear : Bool) (weeklyHours : Nat) : Bool :=
  requested && recruitedBeforeYear && fullYear && decide (20 ≤ weeklyHours)

/-- Source: DL 41/2012 [anexo] art. 31 n.º 4 (vigor 2023-12-30). The mentor is in the 4.º escalão or higher and had
at least Bom in the last evaluation (same recruitment group and the preferences of a), b) only "sempre que
possível" / "preferencialmente"). -/
def art31_mentorEligible (escalao : Nat) (lastEval : Mencao) : Bool :=
  decide (4 ≤ escalao) && lastEval.atLeast .bom

/-- Source: DL 41/2012 [anexo] art. 31 n.º 6 (vigor 2023-12-30). A teacher in probation cannot accumulate other
public or private functions. -/
def art31_mayAccumulate (inProbation : Bool) : Bool := !inProbation

/-- Source: DL 41/2012 [anexo] art. 31 n.º 9 (vigor 2023-12-30). Probation is suspended when absences equiparated
to effective service exceed six weeks (42 days), consecutive or not. -/
def art31_suspended (equiparatedAbsenceDays : Nat) : Bool := decide (equiparatedAbsenceDays > 6 * 7)

/-- Source: DL 41/2012 [anexo] art. 31 n.º 11 (vigor 2023-12-30). Justified absences for 20 days of lective
activity (other than those of n.º 9) make the probation be repeated in the next school year. -/
def art31_repeatNextYear (justifiedLectiveDaysAbsent : Nat) : Bool := decide (20 ≤ justifiedLectiveDaysAbsent)

inductive ProbationOutcome
  | definitiveAppointment | repeatWithTrainingPlan | exoneration
  deriving DecidableEq, Repr

/-- Source: DL 41/2012 [anexo] art. 31 n.º 12 (vigor 2023-12-30). Outcome of a completed probation: ≥ Bom gives a
definitive appointment (n.º 12), Regular a repetition with a training plan (n.º 13), Insuficiente automatic
exoneration at the term (n.º 14). -/
def art31_outcome (m : Mencao) : ProbationOutcome :=
  if m.atLeast .bom then .definitiveAppointment
  else if m = .regular then .repeatWithTrainingPlan
  else .exoneration

/-- Source: DL 41/2012 [anexo] art. 31 n.º 15 (vigor 2023-12-30). Insuficiente bars any candidature to teaching in
the same school year and the next. -/
def art31_candidatureBarred (insuficienteYear schoolYear : Nat) : Bool :=
  decide (schoolYear = insuficienteYear ∨ schoolYear = insuficienteYear + 1)

/-- Source: DL 41/2012 [anexo] art. 31 n.º 16 (vigor 2023-12-30). Probation time counts for progression when
classified at least Bom. -/
def art31_probationTimeCounts (m : Mencao) : Bool := m.atLeast .bom

/-- Source: DL 41/2012 [anexo] art. 31 n.º 17 (vigor 2023-12-30). Qualified fixed-term service of at least two
school years classified at least Bom counts for completing probation. -/
def art31_contractTimeCompletesProbation (qualified : Bool) (schoolYears : Nat) (m : Mencao) : Bool :=
  qualified && decide (2 ≤ schoolYears) && m.atLeast .bom

/-- Source: DL 41/2012 [anexo] art. 32 n.º 1 (vigor 1900-01-01). Provisional appointment converts into definitive
at the start of the next school year after probation with ≥ Bom; n.º 2: effects from 1 September in any case. -/
def art32_conversionDate (m : Mencao) (nextSchoolYearStart : Nat) : Option Date :=
  if m.atLeast .bom then some ⟨nextSchoolYearStart, 9, 1⟩ else none

/-- Source: DL 41/2012 [anexo] art. 32 n.º 2 (vigor 1900-01-01). The executive body promotes the conversion at
least 20 days before the term of the provisional appointment (day indices). -/
def art32_promotedOnTime (promotionDay termDay : Nat) : Bool := decide (promotionDay + 20 ≤ termDay)

/-- 31 n.º 12 and 32 n.º 1 agree: every probation outcome of definitive appointment has a conversion date. -/
theorem art31_art32_agree (m : Mencao) (y : Nat) :
    (art31_outcome m = .definitiveAppointment) ↔ (art32_conversionDate m y).isSome := by
  cases m <;> simp [art31_outcome, art32_conversionDate, Mencao.atLeast, Mencao.rank]

/-! ## Art. 37, 48 n.º 1, 54 — progression -/

/-- Source: DL 41/2012 [anexo] art. 37 n.º 5 (vigor 1900-01-01). Module of each escalão: four years, two in the
5.º escalão (also the evaluation cycle, 42 n.º 3). -/
def art37_moduleYears (escalao : Nat) : Nat := if escalao = 5 then 2 else 4

/-- Source: DL 41/2012 [anexo] art. 37 n.º 2 c) (vigor 1900-01-01). Training hours needed: 25 in the 5.º escalão,
50 in the others. -/
def art37_trainingHours (escalao : Nat) : Nat := if escalao = 5 then 25 else 50

/-- Source: DL 41/2012 [anexo] art. 48 n.º 1 a) (vigor 1900-01-01). Bonus in the next escalão: one year for
Excelente, six months for Muito Bom (b)), in months. -/
def art48_bonusMonths : Mencao → Nat
  | .excelente => 12
  | .muitoBom => 6
  | _ => 0

inductive Degree | none | mestre | doutor
  deriving DecidableEq, Repr

/-- Source: DL 41/2012 [anexo] art. 54 n.º 1 (vigor 2023-12-30). Reduction of the time for the next escalão: one
year for a related master (n.º 1), two for a doctorate (n.º 2), only if every evaluation was ≥ Bom; n.º 3 extends it
to teachers exempted from professionalisation, n.º 5 to fixed-term teachers. -/
def art54_reductionMonths (d : Degree) (alwaysAtLeastBom : Bool) : Nat :=
  if alwaysAtLeastBom then (match d with | .none => 0 | .mestre => 12 | .doutor => 24) else 0

/-- Months required in `escalao` after the 48 bonus and the 54 reduction (truncated at 0). -/
def requiredMonths (escalao bonus reduction : Nat) : Nat :=
  art37_moduleYears escalao * 12 - bonus - reduction

structure ProgressionCase where
  /-- current escalão (1..9) -/
  escalao : Nat
  monthsServed : Nat
  lastEval : Mencao
  trainingHoursDone : Nat
  /-- in effective service in non-higher education for at least half the cycle (37 n.º 2 c)) -/
  inServiceHalfCycle : Bool
  classesObserved : Bool
  gotVacancy : Bool

/-- Source: DL 41/2012 [anexo] art. 37 n.º 2 (vigor 1900-01-01). Right to the next escalão: minimum time, last
mention ≥ Bom, training hours; n.º 3: class observation to reach the 3.º and 5.º, a vacancy to reach the 5.º and
7.º; n.º 4: Excelente or Muito Bom in the 4.º / 6.º escalão dispenses the vacancy. -/
def art37_mayProgress (c : ProgressionCase) (required : Nat) : Bool :=
  let next := c.escalao + 1
  decide (1 ≤ c.escalao ∧ c.escalao ≤ 9) &&
  decide (required ≤ c.monthsServed) &&
  c.lastEval.atLeast .bom &&
  (!c.inServiceHalfCycle || decide (art37_trainingHours c.escalao ≤ c.trainingHoursDone)) &&
  (!(decide (next = 3 ∨ next = 5)) || c.classesObserved) &&
  (!(decide (next = 5 ∨ next = 7)) || c.gotVacancy || c.lastEval.atLeast .muitoBom)

/-- First day of the following month. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: DL 41/2012 [anexo] art. 37 n.º 8 (vigor 1900-01-01). Moment of progression: the date the time is
completed (a), escalões 2, 3, 4, 6, 8, 9, 10) or the date the vacancy was obtained (b), escalões 5 and 7); pay of the
new escalão from the first day of the following month. Returns (moment, pay start). -/
def art37_progressionMoment (target : Nat) (timeCompleted : Date) (vacancy : Option Date) :
    Option (Date × Date) :=
  if target = 5 ∨ target = 7 then vacancy.map (fun v => (v, firstOfNextMonth v))
  else some (timeCompleted, firstOfNextMonth timeCompleted)

/-- Minimum years to reach the 10.º escalão without bonuses: 8 × 4 + 2 = 34. -/
theorem art37_career_length :
    ((List.range 9).map (fun i => art37_moduleYears (i + 1))).foldl (· + ·) 0 = 34 := by decide

/-- 25 hours over two years and 50 hours over four years are the same yearly training rate. -/
theorem art37_training_proportional (e : Nat) : art37_trainingHours e * 4 = 50 * art37_moduleYears e := by
  unfold art37_trainingHours art37_moduleYears; split <;> rfl

/-- Note: a teacher in the 4.º escalão with Muito Bom and no vacancy may progress (n.º 4) but n.º 8 b) gives no
moment of progression. -/
theorem art37_n8_no_date_for_exempt (t : Date) :
    art37_mayProgress ⟨4, 48, .muitoBom, 50, true, true, false⟩ 48 = true ∧
    art37_progressionMoment 5 t none = none :=
  ⟨by decide, rfl⟩

/-- In the two-year 5.º escalão a doctorate (24) plus an Excelente bonus (12) exceed the module: 12 months are
lost under truncation, and the statute does not say how they are used. -/
theorem art54_48_excess_in_5th :
    requiredMonths 5 (art48_bonusMonths .excelente) (art54_reductionMonths .doutor true) = 0 ∧
    art48_bonusMonths .excelente + art54_reductionMonths .doutor true = art37_moduleYears 5 * 12 + 12 := by
  decide

/-! ## Art. 39 — technical-pedagogical functions -/

/-- Source: DL 41/2012 [anexo] art. 39 n.º 1 (vigor 1900-01-01). Months of requisição / destacamento / comissão in
technical-pedagogical functions counted for progression: up to two years if ≥ Bom during the period; n.º 2: the
excess counts if the first evaluation after the return is ≥ Bom. -/
def art39_countedMonths (techPedMonths : Nat) (bomDuring firstAfterReturnBom : Bool) : Nat :=
  (if bomDuring then min techPedMonths 24 else 0) + (if firstAfterReturnBom then techPedMonths - 24 else 0)

theorem art39_bounded (m : Nat) (a b : Bool) : art39_countedMonths m a b ≤ m := by
  unfold art39_countedMonths
  cases a <;> cases b <;> simp only [ite_true, ite_false, Bool.false_eq_true] <;> omega

/-! ## Art. 42 — scope and periodicity of evaluation -/

/-- Source: DL 41/2012 [anexo] art. 42 n.º 4 (vigor 1900-01-01). A career teacher is evaluated when effective
service covers at least half of the cycle (whose length is the escalão module, n.º 3). -/
def art42_careerEvaluated (effectiveDays cycleDays : Nat) : Bool := decide (cycleDays ≤ 2 * effectiveDays)

/-- Source: DL 41/2012 [anexo] art. 42 n.º 6 (vigor 1900-01-01). A fixed-term teacher is evaluated at the end of
the contract if effective service was at least 180 days. -/
def art42_contractEvaluated (effectiveDays : Nat) : Bool := decide (180 ≤ effectiveDays)

/-- Source: DL 41/2012 [anexo] art. 42 n.º 10 (vigor 1900-01-01). External evaluation (class observation) is
obligatory for teachers in probation, in the 2.º and 4.º escalões, for Excelente, and for career teachers with
Insuficiente. -/
def art42_externalObligatory (inProbation : Bool) (escalao : Nat) (seeksExcelente careerInsuficiente : Bool) :
    Bool :=
  inProbation || decide (escalao = 2 ∨ escalao = 4) || seeksExcelente || careerInsuficiente

/-- 42 n.º 10 b) matches 37 n.º 3 a): observation is obligatory exactly in the escalões whose next step needs it. -/
theorem art42_external_matches_art37 (e : Nat) :
    art42_externalObligatory false e false false = decide (e + 1 = 3 ∨ e + 1 = 5) := by
  simp [art42_externalObligatory]

/-! ## Art. 46 — classification -/

/-- Source: DL 41/2012 [anexo] art. 46 n.º 10 (vigor 1900-01-01). Muito Bom and Excelente need 95 % of the
distributed lective component to have been delivered (absences equiparated to service count as delivered). -/
def art46_lective95 (deliveredHours assignedHours : Nat) : Bool := decide (95 * assignedHours ≤ 100 * deliveredHours)

/-- Source: DL 41/2012 [anexo] art. 46 n.º 2 (vigor 1900-01-01). The final result is on a 1 to 10 scale (here in
hundredths). -/
def art46_validScore (score : Nat) : Bool := decide (100 ≤ score ∧ score ≤ 1000)

/-- Source: DL 41/2012 [anexo] art. 46 n.º 3 (vigor 1900-01-01). Conversion into mentions: Excelente (≥ p95, ≥ 9,
observed classes), Muito Bom (≥ p75, ≥ 8), Bom (≥ 6,5), Regular (≥ 5, < 6,5), Insuficiente (< 5); score in
hundredths, `pct` the percentile position; n.º 10 gates the two top mentions. -/
def art46_mencao (score pct : Nat) (observed lective95 : Bool) : Mencao :=
  if 95 ≤ pct ∧ 900 ≤ score ∧ observed = true ∧ lective95 = true then .excelente
  else if 75 ≤ pct ∧ 800 ≤ score ∧ lective95 = true then .muitoBom
  else if 650 ≤ score then .bom
  else if 500 ≤ score then .regular
  else .insuficiente

/-- Any score of 6,5 or more yields at least Bom; the cut-offs below 6,5 depend on the score only. -/
theorem art46_bands (s p : Nat) (o l : Bool) :
    (650 ≤ s → (art46_mencao s p o l).atLeast .bom = true) ∧
    (500 ≤ s → s < 650 → art46_mencao s p o l = .regular) ∧
    (s < 500 → art46_mencao s p o l = .insuficiente) := by
  cases o <;> cases l <;> refine ⟨fun h => ?_, fun h1 h2 => ?_, fun h => ?_⟩ <;> unfold art46_mencao <;>
    repeat' split
  all_goals (simp_all [Mencao.atLeast, Mencao.rank]; try omega)

/-- The mention is monotone in the score. -/
theorem art46_monotone_score (s s' p : Nat) (o l : Bool) (h : s ≤ s') :
    (art46_mencao s p o l).rank ≤ (art46_mencao s' p o l).rank := by
  cases o <;> cases l <;> unfold art46_mencao <;> repeat' split
  all_goals (simp_all [Mencao.rank]; try omega)

/-! ## Art. 47 — reclamação and recurso -/

/-- Source: DL 41/2012 [anexo] art. 47 n.º 1 (vigor 1900-01-01). Written reclamação within 10 working days of
notification; decision due within 15 working days. -/
def art47_reclamacaoTimely (workingDaysSinceNotice : Nat) : Bool := decide (workingDaysSinceNotice ≤ 10)

def art47_decisionDeadline : Nat := 15

/-- Source: DL 41/2012 [anexo] art. 47 n.º 2 (vigor 1900-01-01). Recurso to the president of the conselho geral
within 10 working days of notification of the decision; n.º 3: proposal by three arbiters, all teachers. -/
def art47_recursoTimely (workingDaysSinceDecisionNotice : Nat) : Bool := decide (workingDaysSinceDecisionNotice ≤ 10)

def art47_arbiters : Nat := 3

/-! ## Art. 48 — effects of evaluation -/

/-- Source: DL 41/2012 [anexo] art. 48 n.º 2 (vigor 1900-01-01). Whether the cycle's time counts for progression:
≥ Bom yes (n.º 2 a)); Regular only after a one-year training plan is completed (n.º 3); Insuficiente never, and the
cycle restarts (n.º 4 a)). -/
def art48_cycleCounts (m : Mencao) (trainingPlanCompleted : Bool) : Bool :=
  match m with
  | .regular => trainingPlanCompleted
  | .insuficiente => false
  | _ => true

/-- Source: DL 41/2012 [anexo] art. 48 n.º 5 (vigor 1900-01-01). Two consecutive Insuficiente for a career teacher
open an inquiry (processo de averiguações). -/
def art48_inquiry (previous current : Mencao) : Bool :=
  decide (previous = .insuficiente ∧ current = .insuficiente)

/-- Source: DL 41/2012 [anexo] art. 48 n.º 6 (vigor 1900-01-01). Two consecutive Insuficiente for a fixed-term
teacher bar any recruitment competition in the three following school years. -/
def art48_contractBarred (previous current : Mencao) (yearsSince : Nat) : Bool :=
  decide (previous = .insuficiente ∧ current = .insuficiente) && decide (1 ≤ yearsSince ∧ yearsSince ≤ 3)

/-- Source: DL 41/2012 [anexo] art. 48 n.º 7 (vigor 1900-01-01). Fixed-term teachers with Muito Bom or Bom in the
last evaluation get 1 valor added to their graduation in the next competition. -/
def art48_graduationBonus (m : Mencao) : Nat :=
  if m = .muitoBom ∨ m = .bom then 1 else 0

/-- Finding that depends on the reading: if 48 n.º 7 covers only the two mentions that it names,
Excelente gets no bonus while Bom gets 1 valor. If Excelente is covered a fortiori, there is no
defect. -/
theorem art48_n7_excelente_gets_less :
    art48_graduationBonus .excelente < art48_graduationBonus .bom := by decide

/-! ## Art. 62 and 83 — overtime -/

/-- Source: DL 41/2012 [anexo] art. 62 n.º 1 (vigor 1900-01-01). Pay of the k-th weekly diurnal overtime hour, as a
rate (milli-percent) of the normal hourly pay: +25 % for the first, +50 % for the following. -/
def art62_diurnalRate (k : Nat) : Rate := if k ≤ 1 then 125000 else 150000

/-- Source: DL 41/2012 [anexo] art. 62 n.º 2 (vigor 1900-01-01). A nocturnal overtime hour is the diurnal overtime
hour times 1,25. -/
def art62_nocturnalRate (k : Nat) : Rate := art62_diurnalRate k * 125 / 100

/-- Total diurnal overtime pay for `n` hours in a week, in 10⁻⁵ cent (exact). -/
def art62_weeklyDiurnalPay (hourly : Cents) (n : Nat) : Int :=
  if n = 0 then 0
  else scaled hourly (art62_diurnalRate 1) + ((n - 1 : Nat) : Int) * scaled hourly (art62_diurnalRate 2)

/-- Source: DL 41/2012 [anexo] art. 83 n.º 4 (vigor 1900-01-01). Overtime may not exceed five hours a week, save
reasoned exceptional cases authorised by the director regional. -/
def art83_overtimeAllowed (hours : Nat) (authorisedException : Bool) : Bool :=
  decide (hours ≤ 5) || authorisedException

/-- Source: DL 41/2012 [anexo] art. 83 n.º 7 (vigor 1900-01-01). No overtime for student-workers, teachers
supporting disabled children, or teachers with an art. 79 reduction or dispensation, unless needed to complete the
weekly timetable for the subject's load. -/
def art83_mayAssignOvertime (studentWorker disabledChildSupport hasArt79Reduction neededToComplete : Bool) : Bool :=
  !(studentWorker || disabledChildSupport || hasArt79Reduction) || neededToComplete

/-- Source: DL 41/2012 [anexo] art. 77 n.º 1 (vigor 1900-01-01). Lective component: 25 weekly hours in pre-school
and the 1.º ciclo, 22 in the other cycles and levels including special education (n.º 2). -/
def art77_lectiveHours : Level → Nat
  | .preEscolar | .ciclo1 => 25
  | _ => 22

/-- Source: DL 41/2012 [anexo] art. 83 n.º 6 (vigor 1900-01-01). The extra lective hour's value is based on the
duration of the art. 77 lective component (read: weekly lective pay divided by those hours). -/
def art83_hourValue (weeklyLectivePay : Cents) (lvl : Level) : Int :=
  weeklyLectivePay / (art77_lectiveHours lvl : Int)

/-- Within the 5-hour cap, diurnal overtime pays at most 725 % of the hourly pay (125 + 4 × 150). -/
theorem art62_max_weekly (h : Cents) : art62_weeklyDiurnalPay h 5 = h * 725000 := by
  simp [art62_weeklyDiurnalPay, art62_diurnalRate, scaled]; omega

theorem art62_nocturnal_values : art62_nocturnalRate 1 = 156250 ∧ art62_nocturnalRate 2 = 187500 := by decide

/-! ## Art. 63 — performance prize -/

def twoConsecutiveAtLeastMB : List Mencao → Bool
  | a :: b :: t => (a.atLeast .muitoBom && b.atLeast .muitoBom) || twoConsecutiveAtLeastMB (b :: t)
  | _ => false

/-- Source: DL 41/2012 [anexo] art. 63 n.º 1 (vigor 1900-01-01). A quadro teacher in effective service earns the
prize for two consecutive, or three non-consecutive, evaluations of at least Muito Bom (history since the last
prize, oldest first). -/
def art63_prizeEarned (quadroInService : Bool) (hist : List Mencao) : Bool :=
  quadroInService &&
  (twoConsecutiveAtLeastMB hist || decide (3 ≤ (hist.filter (·.atLeast .muitoBom)).length))

/-- Source: DL 41/2012 [anexo] art. 63 n.º 2 (vigor 1900-01-01). Paid at the end of the year the right is acquired;
n.º 4: in the following year if the teacher progressed in the same civil year. -/
def art63_paymentYear (acquisitionYear : Nat) (progressedSameYear : Bool) : Nat :=
  if progressedSameYear then acquisitionYear + 1 else acquisitionYear

/-- Source: DL 41/2012 [anexo] art. 63 n.º 3 (vigor 1900-01-01). The school promotes the prize within 30 days of the
end of the evaluation period. -/
def art63_promotedOnTime (daysAfterEvaluationPeriod : Nat) : Bool := decide (daysAfterEvaluationPeriod ≤ 30)

/-! ## Art. 69 — requisição and destacamento -/

/-- Source: DL 41/2012 [anexo] art. 69 n.º 1 (vigor 1900-01-01). Limit of requisição / destacamento: four school
years including the first; nine for teaching in the European schools (n.º 2). -/
def art69_limitYears (europeanSchools : Bool) : Nat := if europeanSchools then 9 else 4

/-- Source: DL 41/2012 [anexo] art. 69 n.º 1 (vigor 1900-01-01). Whether another school year may be granted after
`yearsDone` (n.º 3 allows ending it at any time). -/
def art69_mayExtend (yearsDone : Nat) (europeanSchools : Bool) : Bool :=
  decide (yearsDone < art69_limitYears europeanSchools)

/-- Source: DL 41/2012 [anexo] art. 69 n.º 4 a) (vigor 1900-01-01). After returning at the end of the limit (or
from the long unpaid leave of n.º 4 c), n.º 6), no new requisição / destacamento for four school years. -/
def art69_mayBeRequisitionedAgain (schoolYearsSinceReturn : Nat) : Bool := decide (4 ≤ schoolYearsSinceReturn)

/-! ## Art. 76 to 79 — working time -/

/-- Source: DL 41/2012 [anexo] art. 76 n.º 1 (vigor 1900-01-01). Thirty-five weekly hours of service, over five
days (n.º 2). -/
def art76_weeklyHours : Nat := 35

/-- Source: DL 41/2012 [anexo] art. 78 n.º 3 (vigor 1900-01-01). At most six consecutive lective periods (of the
art. 94 n.º 2 length). -/
def art78_consecutiveOk (consecutivePeriods : Nat) : Bool := decide (consecutivePeriods ≤ 6)

/-- Source: DL 41/2012 [anexo] art. 79 n.º 1 (vigor 1900-01-01). Reduction of the lective component: 2.º, 3.º
ciclos, secondary and special education: 2 h at 50 years of age and 15 of service, 2 more at 55 / 20, 4 more at
60 / 25, up to 8 h; n.º 2: 5 h on request at 60 for pre-school / 1.º ciclo monodocência. -/
def art79_reduction (lvl : Level) (age service : Nat) (monodocencia requested : Bool) : Nat :=
  match lvl with
  | .ciclo2 | .ciclo3 | .secundario | .especial =>
      min 8 ((if 50 ≤ age ∧ 15 ≤ service then 2 else 0) + (if 55 ≤ age ∧ 20 ≤ service then 2 else 0) +
             (if 60 ≤ age ∧ 25 ≤ service then 4 else 0))
  | .preEscolar | .ciclo1 => if monodocencia = true ∧ requested = true ∧ 60 ≤ age then 5 else 0

/-- Source: DL 41/2012 [anexo] art. 79 n.º 4 (vigor 1900-01-01). Reductions and dispensation take effect at the
start of the school year after the one in which the requirements are met. -/
def art79_effectiveSchoolYear (verificationSchoolYear : Nat) : Nat := verificationSchoolYear + 1

/-- Source: DL 41/2012 [anexo] art. 79 n.º 3 (vigor 1900-01-01). Pre-school / 1.º ciclo monodocência teachers may
ask for a full one-year dispensation on reaching 25 and 33 years of service; n.º 5: in one of the five school years
after the year the requirement is met. -/
def art79_dispensationYearOk (reachedYear schoolYear : Nat) : Bool :=
  decide (reachedYear < schoolYear ∧ schoolYear ≤ reachedYear + 5)

def art79_dispensationMilestone (monodocenciaYears : Nat) : Bool := decide (monodocenciaYears = 25 ∨ monodocenciaYears = 33)

/-- Source: DL 41/2012 [anexo] art. 79 n.º 6 (vigor 1900-01-01). The reduction moves to the establishment
non-lective component; the 35 weekly hours stay. Returns (lective, non-lective) hours. -/
def art79_split (lvl : Level) (reduction : Nat) : Nat × Nat :=
  (art77_lectiveHours lvl - reduction, art76_weeklyHours - (art77_lectiveHours lvl - reduction))

/-- Source: DL 41/2012 [anexo] art. 79 n.º 7 (vigor 1900-01-01). During the dispensation of n.º 3 the establishment
non-lective component is at most twenty-five weekly hours. -/
def art79_dispensationEstablishmentOk (establishmentHours : Nat) : Bool := decide (establishmentHours ≤ 25)

/-- The 8-hour cap of 79 n.º 1 never binds: the three steps add up to 8. -/
theorem art79_cap_never_binds (a s : Nat) :
    ((if 50 ≤ a ∧ 15 ≤ s then 2 else 0) + (if 55 ≤ a ∧ 20 ≤ s then 2 else 0) +
      (if 60 ≤ a ∧ 25 ≤ s then 4 else 0) : Nat) ≤ 8 := by
  split <;> split <;> split <;> omega

/-- The weekly total stays 35 under any applicable reduction. -/
theorem art79_total_35 (lvl : Level) (a s : Nat) (m r : Bool) :
    (art79_split lvl (art79_reduction lvl a s m r)).1 + (art79_split lvl (art79_reduction lvl a s m r)).2 = 35 := by
  cases lvl <;> simp only [art79_split, art79_reduction, art77_lectiveHours, art76_weeklyHours] <;>
    repeat (first | split | skip) <;> omega

/-! ## Art. 82 — non-lective component: substitution -/

/-- Source: DL 41/2012 [anexo] art. 82 n.º 6 (vigor 1900-01-01). The substitute is warned at least on the day before
the activity begins. -/
def art82_noticeOk (noticeDay startDay : Nat) : Bool := decide (noticeDay < startDay)

inductive SubstitutionMode | permuta | quadroTeacher | enrichmentActivities
  deriving DecidableEq, Repr

/-- Source: DL 41/2012 [anexo] art. 82 n.º 7 (vigor 1900-01-01). Order of substitution: preferably a swap of
lessons (a)); else a quadro teacher with adequate training and incomplete lective component (b)); else enrichment
activities (c)). -/
def art82_substitutionMode (swapPossible quadroTeacherAvailable : Bool) : SubstitutionMode :=
  if swapPossible then .permuta else if quadroTeacherAvailable then .quadroTeacher else .enrichmentActivities

/-! ## Art. 87 to 89 — holidays -/

/-- Source: DL 41/2012 [anexo] art. 87 n.º 3 (vigor 1900-01-01). A residual period above 15 days counts as a
complete month. -/
def art87_completeMonths (fullMonths residualDays : Nat) : Nat :=
  fullMonths + if residualDays > 15 then 1 else 0

/-- Source: DL 41/2012 [anexo] art. 87 n.º 2 (vigor 1900-01-01). Contracted teachers in service at the end of the
school year with less than one year of teaching: integer part of 2,5 days per complete month to 31 August, times
0,833, rounded up. -/
def art87_holidayDays (completeMonths : Nat) : Nat :=
  let base := 5 * completeMonths / 2
  (base * 833 + 999) / 1000

theorem art87_full_year : art87_holidayDays 12 = 25 := by decide

theorem art87_bounded (m : Nat) (h : m ≤ 12) : art87_holidayDays m ≤ 25 := by
  show (5 * m / 2 * 833 + 999) / 1000 ≤ 25
  omega

/-- Source: DL 41/2012 [anexo] art. 88 n.º 2 (vigor 1900-01-01). Holidays in one period or two, one of which has at
least eight consecutive working days (n.º 1: between the end of a school year and the start of the next). -/
def art88_splitOk (periods : List Nat) : Bool :=
  match periods with
  | [_] => true
  | [a, b] => decide (8 ≤ a ∨ 8 ≤ b)
  | _ => false

/-- Source: DL 41/2012 [anexo] art. 89 (vigor 1900-01-01). Holidays of one year may be taken in the next civil year
together with that year's, up to 30 working days, with the agreement of the management body. -/
def art89_accumulationOk (carried current : Nat) (agreement : Bool) : Bool :=
  agreement && decide (carried + current ≤ 30)

/-! ## Art. 94 — absences -/

/-- Source: DL 41/2012 [anexo] art. 94 n.º 2 (vigor 1900-01-01). Absences are counted in periods of one hour
(pre-school, 1.º ciclo) or 45 minutes (2.º, 3.º ciclos, secondary); one half of a 90-minute lesson is one 45-minute
period (n.º 3). Special education has no unit here. -/
def art94_periodMinutes : Level → Option Nat
  | .preEscolar | .ciclo1 => some 60
  | .ciclo2 | .ciclo3 | .secundario => some 45
  | .especial => none

/-- Source: DL 41/2012 [anexo] art. 94 n.º 5 (vigor 1900-01-01). One day of absence is an absence equal to one fifth
of the weekly registered hours; partial absences are added over the school year (n.º 8). Whole days, in minutes. -/
def art94_absenceDays (absentMinutesInYear registeredWeeklyMinutes : Nat) : Nat :=
  absentMinutesInYear * 5 / registeredWeeklyMinutes

inductive AbsenceEvent | exams | summativeMeeting | otherPedagogicalMeeting
  deriving DecidableEq, Repr

/-- Source: DL 41/2012 [anexo] art. 94 n.º 6 (vigor 1900-01-01). Missing exams or a summative-assessment meeting is
one day of absence; missing another pedagogical meeting is two lective periods (n.º 7). Result in minutes given the
weekly registered minutes and the period length. -/
def art94_eventMinutes (e : AbsenceEvent) (registeredWeeklyMinutes period : Nat) : Nat :=
  match e with
  | .exams | .summativeMeeting => registeredWeeklyMinutes / 5
  | .otherPedagogicalMeeting => 2 * period

inductive AbsenceGround
  | casamento | parentalidade | nascimento | falecimentoFamiliar | doenca | doencaProlongada
  | acidenteServico | isolamentoProfilatico | obrigacoesLegais | other
  deriving DecidableEq, Repr

/-- Source: DL 41/2012 [anexo] art. 94 n.º 9 (vigor 1900-01-01). Absences from exams or summative meetings can be
justified only by the listed grounds; n.º 10: an absence needing authorisation needs the lesson plan first. -/
def art94_justifiable (e : AbsenceEvent) (g : AbsenceGround) : Bool :=
  match e with
  | .exams | .summativeMeeting => g != .other
  | .otherPedagogicalMeeting => true

end Law.Acts.DL_41_2012.P013
