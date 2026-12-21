import Law.Common

/-!
# Portaria 235-A/2018 — Cursos profissionais (organisation, assessment, attendance), batch 007

## Articles formalized (all, [decreto])
6 (base curricular matrix: four components, 2–3 scientific disciplines, EMR ≥ 81 h on top of the matrix,
3–4 technological disciplines in courses under the CNQ provisional regime),
7 (load management: 35 h/week and 7 h/day, FCT capped by the course maximum, per-component totals not below
the matrix, 0–25 % redistribution inside the sociocultural and scientific components),
15 (own path: substitution of one scientific discipline by one with equal or larger load, deadline = 5th
working day of the 2nd period; curriculum complement counted for the average up to 2 disciplines and 4 UFCD),
16 (FCT: simulation only partial and authorised, individual plan signatures and contents, 35 h / 7 h reference
with grounded excess and refusal right, orientador chosen among technological-component teachers),
34 (approval thresholds of 10 valores), 37 (assessment class council: ≥ 3 meetings, new meeting within 48 h,
consensus of the voting members), 40 (attendance 90 % / 90 % / 95 % and the n.º 2 rounding rule, remedies for
justified absences), 44 (school year interruptions: 6 / 6 / 22 working days).

## Modelling choices and readings
* Hours are natural numbers (hours of training); grades are valores 0–20 (Nat).
* Art. 7 n.º 7: "gerir … num intervalo entre 0 % e 25 % o resultado da soma das cargas horárias" is read as:
  the component total is preserved and the hours moved (sum of the decreases) are at most 25 % of that total.
  Consequence (`redistribution_can_zero_discipline`): a discipline whose load is ≤ 25 % of its component can be
  reduced to 0 h. Noted, not a finding: n.º 7 sets no per-discipline floor, and whether a programme floor exists
  elsewhere was not checked.
* Art. 7 n.º 3 / art. 16 n.º 8–9: the 35 h / 7 h cap yields for FCT when the protocol and the plan state the
  grounds and the student (or the parents, if a minor) did not refuse. "sempre que possível" is a Bool input.
* Art. 15 n.º 3: working days = Monday–Friday minus a holiday predicate (input); the start of the 2nd period is
  an input (set by the calendar despacho). "até ao quinto dia útil" is inclusive.
* Art. 15 n.º 7 / art. 16 n.º 5: "maior / menor de idade" is a Bool input (the age of majority is not in this
  batch).
* Art. 40 n.º 2: two readings of the absence limit (see finding). Main reading A: minimum attendance =
  ⌊p·H/100⌋, absence limit = ⌈(100−p)·H/100⌉ (rounding applied to the complementary percentage).
* Art. 40 n.º 1 b): the 90 % for the technological component is computed on the set of UFCD, so a single UFCD may
  be missed entirely (`tech_aggregate_allows_missing_unit`). Deliberate design (contrast with "cada disciplina" in
  a)), noted only.
* Art. 44 n.º 2: "entre a segunda semana do mês de julho e a primeira do mês de setembro" — the window bounds
  are inputs; `summer_window_2026_feasible` checks that even a narrow 2026 window fits 22 weekdays.
* Art. 34: a discipline with an empty module list is vacuously approved (n.º 7 covers non-modular disciplines).

## Findings
* Art. 40 n.º 2 (depends on the reading): the result of the percentages «é arredondado por defeito à
  unidade imediatamente anterior, para o cálculo da assiduidade, e é arredondado por excesso à
  unidade imediatamente seguinte, para determinar o limite de faltas».
  - Reading B, literal: the *same* result p·H/100 is rounded down for attendance and up for the
    absence limit (limit = H − ⌈p·H/100⌉, `absenceLimitB`). Whenever p·H is not a multiple of 100, a
    student attending exactly the minimum ⌊p·H/100⌋ meets n.º 1 yet exceeds the absence limit by one
    hour (`readingB_conflict`, `readingB_example_25h`).
  - Reading A: each rounding applies to its own result, the limit being the complementary percentage
    rounded up (`absenceLimitA`). The two add up to the whole load and the defect disappears
    (`readingA_coherent`).

## Left out
Art. 6 n.º 1 and 4 (references to DL 55/2018 annex VIII, DL 396/2007, Portaria 256/2005), art. 7 n.º 1, 6, 8–12
(school autonomy, desdobramento by despacho, aggregation authorisation, information to parents), art. 15 n.º 4–5,
art. 16 n.º 1–2, 4, 6, 10–13 (descriptive), art. 34 n.º 4–5 (internal regulation), art. 37 n.º 2–3, 5, 8,
art. 40 n.º 3, 5–6, art. 44 n.º 1, 3 (open-textured). The annex II substitution table is an input (`inAnnexII`).
-/

namespace Law.Acts.Portaria_235_A_2018.P007

open Law

/-! ## Art. 6 — base curricular matrix -/

/-- Source: Portaria 235-A/2018 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The four training components. -/
inductive Component | sociocultural | cientifica | tecnologica | fct
  deriving DecidableEq, Repr

/-- Source: Portaria 235-A/2018 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Minimum EMR load over the
three-year cycle (hours). -/
def emrMinHours : Nat := 81

/-- A course's curricular plan, as far as art. 6 constrains it. -/
structure Plan where
  scientificDisciplines : Nat
  /-- course under the CNQ provisional regime (art. 6 n.º 5) -/
  provisionalCNQ : Bool
  /-- number of technological disciplines (only meaningful in the provisional regime) -/
  techDisciplines : Nat
  /-- technological component organised in UFCD -/
  techInUFCD : Bool
  emrHours : Nat
  /-- EMR offered (mandatory offer, optional attendance) -/
  emrOffered : Bool
  matrixTotal : Nat

/-- Source: Portaria 235-A/2018 [decreto] art. 6 n.º 2 b), 3, 5 (vigor 1900-01-01). Structural validity:
2 or 3 scientific disciplines; technology in UFCD, or in 3–4 disciplines under the provisional regime; EMR offered
with at least 81 h. -/
def Plan.valid (p : Plan) : Bool :=
  (2 ≤ p.scientificDisciplines && p.scientificDisciplines ≤ 3) &&
  (if p.provisionalCNQ then !p.techInUFCD && 3 ≤ p.techDisciplines && p.techDisciplines ≤ 4
   else p.techInUFCD) &&
  p.emrOffered && emrMinHours ≤ p.emrHours

/-- Source: Portaria 235-A/2018 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Total load of a student attending
EMR: EMR hours accrue to the matrix total. -/
def totalWithEMR (p : Plan) (attendsEMR : Bool) : Nat :=
  p.matrixTotal + (if attendsEMR then p.emrHours else 0)

/-- A student attending EMR in a valid plan carries at least 81 h above the matrix total. -/
theorem emr_adds_at_least_81 (p : Plan) (h : p.valid = true) :
    p.matrixTotal + 81 ≤ totalWithEMR p true := by
  simp [Plan.valid, emrMinHours] at h
  simp [totalWithEMR]; omega

/-! ## Art. 7 — management of the load -/

/-- Source: Portaria 235-A/2018 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Weekly cap (hours). -/
def weeklyCap : Nat := 35
/-- Source: Portaria 235-A/2018 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Daily cap (hours). -/
def dailyCap : Nat := 7

/-- Source: Portaria 235-A/2018 [decreto] art. 7 n.º 3 (vigor 1900-01-01). A week (list of daily hours) respects
the caps, unless the art. 16 n.º 8–9 FCT exception applies (`fctExceptionApplies`). -/
def weekOk (days : List Nat) (fctExceptionApplies : Bool) : Bool :=
  fctExceptionApplies || (days.foldl (· + ·) 0 ≤ weeklyCap && days.all (· ≤ dailyCap))

/-- Source: Portaria 235-A/2018 [decreto] art. 7 n.º 2 (vigor 1900-01-01). FCT load adjusted so the course
does not exceed the maximum total load. -/
def fctLoadOk (fct otherComponents maxTotal : Nat) : Bool := fct + otherComponents ≤ maxTotal

/-- Source: Portaria 235-A/2018 [decreto] art. 7 n.º 5 (vigor 1900-01-01). The three yearly loads of a
component add up to at least the matrix load of that component. -/
def yearsCoverMatrix (y1 y2 y3 matrix : Nat) : Bool := matrix ≤ y1 + y2 + y3

def sumL (l : List Nat) : Nat := l.foldr (· + ·) 0

/-- Hours removed from disciplines (sum of the decreases), pairwise on the two lists. -/
def decreases : List Nat → List Nat → Nat
  | a :: as, b :: bs => (a - b) + decreases as bs
  | _, _ => 0

/-- Source: Portaria 235-A/2018 [decreto] art. 7 n.º 7 (vigor 1900-01-01). Redistribution inside the
sociocultural or scientific component: same disciplines, same component total, moved hours ≤ 25 % of the total.
The technological component and FCT are not open to it. -/
def redistributionOk (c : Component) (before after : List Nat) : Bool :=
  (c == .sociocultural || c == .cientifica) &&
  before.length == after.length && sumL before == sumL after &&
  4 * decreases before after ≤ sumL before

/-- Art. 7 n.º 7 never breaks n.º 5: a valid redistribution keeps the component total. -/
theorem redistribution_keeps_total (c : Component) (b a : List Nat)
    (h : redistributionOk c b a = true) : sumL a = sumL b := by
  simp [redistributionOk] at h
  omega

/-- A discipline holding at most 25 % of its component can be reduced to zero hours (no per-discipline floor). -/
theorem redistribution_can_zero_discipline (x y : Nat) (h : 4 * x ≤ x + y) :
    redistributionOk .sociocultural [x, y] [0, x + y] = true := by
  simp [redistributionOk, sumL, decreases]
  omega

/-! ## Art. 15 — own path and curriculum complement -/

/-- Monday–Friday and not a holiday. -/
def isWorkingDay (holiday : Date → Bool) (d : Date) : Bool := d.weekday < 5 && !holiday d

/-- Working days in `[start, start + n)`. -/
def workingDaysFrom (holiday : Date → Bool) (start : Date) (n : Nat) : Nat :=
  (List.range n).countP (fun i => isWorkingDay holiday (start.addDays i))

/-- Source: Portaria 235-A/2018 [decreto] art. 15 n.º 3 (vigor 1900-01-01). The substitution request date is
in time: at enrolment in the 1st year, or any day up to (inclusive) the 5th working day of the 2nd period,
i.e. fewer than 5 working days of that period have elapsed before it. -/
def substitutionInTime (holiday : Date → Bool) (atFirstYearEnrolment : Bool)
    (secondPeriodStart req : Date) : Bool :=
  atFirstYearEnrolment || decide (req.toDays < secondPeriodStart.toDays) ||
  decide (workingDaysFrom holiday secondPeriodStart (req.toDays - secondPeriodStart.toDays) < 5)

/-- Source: Portaria 235-A/2018 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Origin of the replacement
discipline. -/
inductive ReplacementSource | artisticSpecialised | scientificHumanisticSpecific | other
  deriving DecidableEq, Repr

structure Substitution where
  /-- number of scientific disciplines replaced -/
  replacedCount : Nat
  originalHours : Nat
  replacementHours : Nat
  source : ReplacementSource
  /-- the pair appears in the annex II table (affinity) -/
  inAnnexII : Bool
  /-- requested by the encarregado de educação, or by the student when of age -/
  requestedByEE : Bool
  requestedByStudent : Bool
  studentOfAge : Bool
  inTime : Bool

/-- Source: Portaria 235-A/2018 [decreto] art. 15 n.º 1, 2, 3, 7 (vigor 1900-01-01). Admissible substitution:
one scientific discipline, by an annex II discipline of the artistic or scientific-humanistic courses, with equal or
larger load, requested in time by the EE or by the adult student. -/
def Substitution.ok (s : Substitution) : Bool :=
  s.replacedCount == 1 && s.inAnnexII && s.source != .other &&
  s.originalHours ≤ s.replacementHours && s.inTime &&
  (s.requestedByEE || (s.requestedByStudent && s.studentOfAge))

/-- A minor cannot request the own path himself. -/
theorem minor_cannot_self_request (s : Substitution) (h : s.studentOfAge = false)
    (hee : s.requestedByEE = false) : s.ok = false := by
  simp [Substitution.ok, h, hee]

/-- Source: Portaria 235-A/2018 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Complement units the student opts
to count for the final average: at most 2 disciplines and 4 UFCD, all within the course's training referential.
(They never count for completion.) -/
def complementForAverageOk (disciplines ufcd : Nat) (allInReferential studentOpts : Bool) : Bool :=
  studentOpts && allInReferential && disciplines ≤ 2 && ufcd ≤ 4

/-! ## Art. 16 — FCT -/

/-- Source: Portaria 235-A/2018 [decreto] art. 16 n.º 3 (vigor 1900-01-01). FCT by simulation: only exceptional,
for supervening reasons, with prior authorisation, and only partially. -/
def simulationOk (simulatedHours totalFct : Nat) (supervening authorised : Bool) : Bool :=
  simulatedHours == 0 || (supervening && authorised && simulatedHours < totalFct)

/-- Source: Portaria 235-A/2018 [decreto] art. 16 n.º 5 (vigor 1900-01-01). Signatures of the individual plan:
school, host entity, student, and parents/EE when the student is a minor. -/
def planSigned (school host student parents minor : Bool) : Bool :=
  school && host && student && (!minor || parents)

/-- Source: Portaria 235-A/2018 [decreto] art. 16 n.º 7 (vigor 1900-01-01). Mandatory contents a)–d). -/
def planContentsOk (objectives schedule monitoring rights : Bool) : Bool :=
  objectives && schedule && monitoring && rights

/-- Source: Portaria 235-A/2018 [decreto] art. 16 n.º 8, 9 (vigor 1900-01-01). FCT schedule: within 35 h/week
and 7 h/day, unless it is not possible and the protocol and the plan state the grounds and the student (or the
parents, for a minor) did not refuse. -/
def fctScheduleOk (weekly daily : Nat) (possibleWithinCap groundsStated refused : Bool) : Bool :=
  (weekly ≤ weeklyCap && daily ≤ dailyCap) || (!possibleWithinCap && groundsStated && !refused)

/-- A refusal always brings the FCT back within the 35 h / 7 h reference. -/
theorem fct_refusal_forces_cap (w d : Nat) (p g : Bool) (h : fctScheduleOk w d p g true = true) :
    w ≤ 35 ∧ d ≤ 7 := by
  cases p <;> cases g <;> simp [fctScheduleOk, weeklyCap, dailyCap] at h <;> omega

/-- Source: Portaria 235-A/2018 [decreto] art. 16 n.º 14 (vigor 1900-01-01). The FCT orientador is designated
by the school board, after hearing the course director, among the teachers of the technological component. -/
def orientadorOk (teachesTechnological designatedByBoard courseDirectorHeard : Bool) : Bool :=
  teachesTechnological && designatedByBoard && courseDirectorHeard

/-! ## Art. 34 — approval -/

/-- Source: Portaria 235-A/2018 [decreto] art. 34 n.º 1, 2, 3, 6, 7 (vigor 1900-01-01). Pass mark (valores). -/
def passMark : Nat := 10

/-- Source: Portaria 235-A/2018 [decreto] art. 34 n.º 1, 8 (vigor 1900-01-01). A modular discipline (incl. a
substituted one) is approved iff every module has ≥ 10. -/
def disciplineApproved (modules : List Nat) : Bool := modules.all (passMark ≤ ·)

/-- Source: Portaria 235-A/2018 [decreto] art. 34 n.º 2 (vigor 1900-01-01). Technological component approved iff
every UFCD (or module) has ≥ 10. -/
def techApproved (units : List Nat) : Bool := units.all (passMark ≤ ·)

/-- Source: Portaria 235-A/2018 [decreto] art. 34 n.º 3, 6, 7 (vigor 1900-01-01). FCT, PAP, EMR and
non-modular disciplines: final grade ≥ 10. -/
def finalApproved (grade : Nat) : Bool := passMark ≤ grade

/-- One module below 10 sinks the discipline whatever the other grades. -/
theorem one_failed_module_fails (pre post : List Nat) (g : Nat) (h : g < 10) :
    disciplineApproved (pre ++ g :: post) = false := by
  have : decide (10 ≤ g) = false := by simp; omega
  simp [disciplineApproved, passMark, List.all_append, List.all_cons, this]

/-! ## Art. 37 — assessment class council -/

/-- Source: Portaria 235-A/2018 [decreto] art. 37 n.º 1 (vigor 1900-01-01). At least three meetings per
school year. -/
def councilMeetingsOk (meetings : Nat) : Bool := 3 ≤ meetings

/-- Source: Portaria 235-A/2018 [decreto] art. 37 n.º 4 (vigor 1900-01-01). When a meeting fails (no quorum or
missing assessment elements) the new one is called within at most 48 hours. -/
def reconveneOk (failed : Bool) (hoursUntilNew : Nat) : Bool := !failed || hoursUntilNew ≤ 48

/-- Source: Portaria 235-A/2018 [decreto] art. 37 n.º 6, 7 (vigor 1900-01-01). A deliberation stands only by
consensus of the class teachers/trainers; other participants have no vote. -/
def deliberationAdopted (teacherVotes : List Bool) : Bool := teacherVotes.all id

/-! ## Art. 40 — attendance -/

/-- Source: Portaria 235-A/2018 [decreto] art. 40 n.º 1 a), b) (vigor 1900-01-01). Attendance threshold for
sociocultural/scientific disciplines and the UFCD set (percent). -/
def attPctTheory : Nat := 90
/-- Source: Portaria 235-A/2018 [decreto] art. 40 n.º 1 c) (vigor 1900-01-01). FCT attendance threshold. -/
def attPctFct : Nat := 95

/-- Source: Portaria 235-A/2018 [decreto] art. 40 n.º 2 (vigor 1900-01-01). Minimum attendance: p % of the
load rounded down. -/
def minAttendance (pct load : Nat) : Nat := pct * load / 100

/-- Source: Portaria 235-A/2018 [decreto] art. 40 n.º 2 (vigor 1900-01-01). Absence limit, reading A: the
complementary percentage applied to the load, rounded up. -/
def absenceLimitA (pct load : Nat) : Nat := ((100 - pct) * load + 99) / 100

/-- Source: Portaria 235-A/2018 [decreto] art. 40 n.º 2 (vigor 1900-01-01). Absence limit, reading B (literal):
p % of the load rounded up gives the hours to attend, the limit is the remainder. -/
def absenceLimitB (pct load : Nat) : Nat := load - (pct * load + 99) / 100

/-- Under reading A the two roundings are exactly complementary. -/
theorem readingA_coherent (pct load : Nat) (hp : pct ≤ 100) :
    minAttendance pct load + absenceLimitA pct load = load := by
  unfold minAttendance absenceLimitA
  have h1 : (100 - pct) * load = 100 * load - pct * load := Nat.sub_mul _ _ _
  have h2 : pct * load ≤ 100 * load := Nat.mul_le_mul_right _ hp
  rw [h1]; generalize pct * load = a at *
  omega

/-- Finding (depends on the reading): under reading B, when p·H is not a multiple of 100, attending
exactly the minimum satisfies n.º 1 but leaves one absence hour above the limit. Under reading A it
does not (`readingA_coherent`). -/
theorem readingB_conflict (pct load : Nat) (hp : pct ≤ 100) (hfrac : pct * load % 100 ≠ 0) :
    load - minAttendance pct load = absenceLimitB pct load + 1 := by
  unfold minAttendance absenceLimitB
  have h2 : pct * load ≤ 100 * load := Nat.mul_le_mul_right _ hp
  generalize pct * load = a at *
  omega

/-- 25 h discipline: 22 h attended meets 90 % (⌊22,5⌋), 3 absences, but the reading-B limit is 2. -/
theorem readingB_example_25h :
    minAttendance 90 25 = 22 ∧ absenceLimitB 90 25 = 2 ∧ absenceLimitA 90 25 = 3 := by decide

/-- Attendance record: per-discipline (load, attended) for sociocultural+scientific, per-UFCD for technology. -/
structure Attendance where
  theory : List (Nat × Nat)
  techUnits : List (Nat × Nat)
  fctLoad : Nat
  fctAttended : Nat

def sumFst (l : List (Nat × Nat)) : Nat := l.foldr (fun p s => p.1 + s) 0
def sumSnd (l : List (Nat × Nat)) : Nat := l.foldr (fun p s => p.2 + s) 0

/-- Source: Portaria 235-A/2018 [decreto] art. 40 n.º 1, 2, 7 (vigor 1900-01-01). Cumulative attendance
requirement for completion: 90 % of each sociocultural/scientific discipline, 90 % of the UFCD set (modules of the
technological disciplines in the provisional regime), 95 % of the FCT, each rounded down. -/
def attendanceOk (a : Attendance) : Bool :=
  a.theory.all (fun p => minAttendance attPctTheory p.1 ≤ p.2) &&
  decide (minAttendance attPctTheory (sumFst a.techUnits) ≤ sumSnd a.techUnits) &&
  decide (minAttendance attPctFct a.fctLoad ≤ a.fctAttended)

/-- The technological 90 % is on the UFCD set: one 25 h UFCD can be missed entirely among 250 h. -/
theorem tech_aggregate_allows_missing_unit :
    attendanceOk ⟨[], [(25, 0), (225, 225)], 0, 0⟩ = true := by decide

/-- Source: Portaria 235-A/2018 [decreto] art. 40 n.º 4 (vigor 1900-01-01). Remedies the school must ensure for
justified absences. -/
inductive Remedy | prolongation | recovery
  deriving DecidableEq, Repr

/-- Source: Portaria 235-A/2018 [decreto] art. 40 n.º 4 (vigor 1900-01-01). For justified absences: in the
disciplines and UFCD, prolongation or recovery mechanisms (alternatives); in the FCT, only prolongation. -/
def remedyAdmissible (isFct : Bool) (r : Remedy) : Bool :=
  if isFct then r == .prolongation else true

/-! ## Art. 44 — school year -/

structure Interruption where
  start : Date
  workingDays : Nat

/-- Source: Portaria 235-A/2018 [decreto] art. 44 n.º 2 (vigor 1900-01-01). Christmas and Easter breaks of
at least 6 consecutive working days, and a summer break of at least 22 consecutive working days starting
inside the window [second week of July, first week of September] (window bounds are inputs). -/
def schoolYearOk (christmas easter summer : Interruption) (winStart winEnd : Date) : Bool :=
  6 ≤ christmas.workingDays && 6 ≤ easter.workingDays && 22 ≤ summer.workingDays &&
  decide (winStart ≤ summer.start) && decide (summer.start ≤ winEnd)

/-- Weekdays in `[start, start + n)` (no holidays), cheap kernel form. -/
def weekdaysFrom (start : Date) (n : Nat) : Nat :=
  (List.range n).countP (fun i => (start.toDays + i + 2) % 7 < 5)

/-- Even a narrow 2026 window (Mon 13 July – Fri 4 September, 54 days) holds well over 22 weekdays, so the
summer requirement is satisfiable inside it. -/
theorem summer_window_2026_feasible :
    Date.weekday ⟨2026, 7, 13⟩ = 0 ∧ 22 < weekdaysFrom ⟨2026, 7, 13⟩ 54 := by decide

end Law.Acts.Portaria_235_A_2018.P007
