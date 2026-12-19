import Law.Common

/-!
# Varios — batch 1802

## Articles formalized
* DL 79/2014 art. 15 (120-credit master's structures not covered by art. 14, component minima; recognition of
  prior master's/doctoral credits).
* DL 79/2014 art. 18 (access routes to the teaching master's by speciality number of the anexo: n.ºs 2, 4, 5,
  6, and the 75 % route of n.º 7).
* DL 79/2014 art. 23 (orientador cooperante: five years of practice or the exceptional substitute requirement;
  two students, up to four when reasoned; the 3 + 1 hour teaching-load reduction as alternative to the
  supplement; accumulation cap of 6 hours a week or 150 hours a year).
* DL 79/2014 art. 23-A (at least 8 supervised teaching hours a week; autonomous practice of at least 70 % of that
  minimum over the period; bursary during the last two semesters coinciding with supervised practice).
* DL 32-A/2023 art. 44 (contracted teachers: index 167, 188 after 1460 days, 205 after 2920 days with the
  cumulative requirements; pay proportional to weekly hours).
* DL 84-A/2022 art. 5 (2021 strategic noise maps due 15 December 2022).
* DL 10/2024 art. 22 n.º 3 (measures b), c), e) due by 3 June 2024).
* Lei 44/1986 arts. 2, 5, 29 (rights never affected; 24-hour communication to the judge; two witnesses; periods of
  at most 15 days, renewable; report within 15 days of the end of each period).
* Portaria 63/2023 art. 5 (late applications until 31 March 2023 for transfers more than 180 days before the
  entry into force; oficious reopening).
* DL 270/2003 arts. 66-S, 77, 79 (alternative ECM measures and the five-year cap on derogations for case c);
  coima frames 10 000–44 800 € and 1 000–5 000 €; 40/60 split of coima proceeds).

Triaged: DL 84-A/2022 art. 2 (`superseded`), DL 10/2024 art. 1 (`reference-only`).

## Modelling choices and readings
* Credits, hours and days are `Nat`; teaching hours in art. 23-A are kept in minutes so that 70 % of 8 hours
  (336 minutes) is exact. Amounts are `Cents`.
* DL 79/2014 art. 18: specialities are the numbers of the anexo. The anexo itself (the credit minima per
  speciality) is not read here: whether a candidate meets the minima is an input. n.º 6 lists a) and b) without
  a conjunction; it is read cumulatively (`n6Cumulative`), the alternative reading is `n6Alternative`, and
  `n6_readings_differ` gives the exact case where they part. n.º 7 is read as relaxing only the credit
  requirement (75 % of the minima); the general access condition of DL 74/2006 art. 17 n.º 1, to which art. 18
  n.º 1 points, is kept as an input `generalAccess` that n.º 7 does not dispense.
* DL 79/2014 art. 23 n.º 8: the reduction is 3 hours for the first student and 1 per additional one, so with the
  n.º 6 cap of four students it never exceeds 6 hours (`reduction_le_six`). n.º 10: the two limits are
  alternatives (a weekly or an annual regime), modelled as a chosen `AccumRegime`.
* DL 79/2014 art. 23-A n.º 2 b): the 70 % is of the weekly minimum of a), totalled over the weeks of the period
  ("distribuição ... flexível").
* DL 32-A/2023 art. 44: the transition requirements are inputs observed at the moment of transition; with 2920
  days but only the 188 requirements the teacher stays at 188. The money value of each index (ECD anexo) is a
  parameter. Proportional pay is floored to the cent.
* Lei 44/1986 art. 5: periods are measured in hours (n.º 2 fixes day and hour of start and end); each period is
  at most 15 × 24 hours and renewals follow without gap. Art. 29: the report is due 15 days after the last day
  of each period (calendar days).
* Portaria 63/2023 art. 5 n.º 1: "há mais de 180 dias consecutivos a contar da data de entrada em vigor" is read
  as more than 180 days between the transfer and the entry into force (2023-03-03, art. 8 and publication date).
* DL 270/2003 art. 79: the 40 % share is floored to the cent and the State receives the remainder.

## Findings
None.

## Notes (not findings)
* DL 79/2014 art. 18: n.ºs 4 and 5 partition specialities 6–34 exactly (`n4_n5_partition`); n.º 6 covers all
  of them as an extra route. n.º 6 b) refers to art. 11 n.ºs 3–4 as "condições de acesso à prática de ensino
  supervisionada", although art. 11 n.º 3 gives an alternative to that practice (report after 6 years of service);
  the condition is kept as an input.
* DL 79/2014 art. 15: the minima add up to 111, leaving 9 free credits (`art15_free_credits`).
* DL 79/2014 art. 23 n.º 8 b) "sem prejuízo do limite máximo previsto no n.º 6" caps the reduction at 6 hours.
* DL 32-A/2023 art. 44: the 205 requirements include those of 188 (`req205_implies_req188`); time alone never
  moves a teacher off index 167 (`time_alone_insufficient`).
* Lei 44/1986 art. 5: total duration is at most 15 days times the number of periods (`total_le`).
* DL 270/2003 art. 77: the two frames do not overlap (`frames_disjoint`).
* DL 84-A/2022 art. 2 is an amending article; the current text of DL 146/2006 arts. 9 and 15 in the DB has since
  moved the 2026 map deadlines to 2027 and corrects the art. 15 n.º 5 e) reference to "n.os 9 e 10".

## Left out
DL 79/2014 art. 18 n.ºs 1, 8, 9 (competence and choice of curricular units); art. 23 n.ºs 1, 4, 5, 7, 9, 11;
art. 23-A n.ºs 1, 7, 15, 17 (organisation); DL 32-A/2023 art. 44 n.ºs 6, 7 (renvois; anexo II table);
DL 10/2024 art. 22 n.ºs 1, 5, 6 (list of measures, competence); Lei 44/1986 art. 2 n.º 2 c), d), n.º 3,
art. 29 n.ºs 2–3 (organisational); DL 270/2003 art. 66-S n.ºs 2, 3, 6.
-/

namespace Law.Acts.Varios.P1802

open Law Law.Date

/-! ## DL 79/2014 art. 15 — 120-credit structures -/

/-- Credits of a study plan by component. -/
structure Plan where
  docencia : Nat      -- área de docência
  educGeral : Nat     -- área educacional geral
  didaticas : Nat     -- didáticas específicas
  pratica : Nat       -- iniciação à prática profissional / PES
  deriving DecidableEq, Repr

def Plan.total (p : Plan) : Nat := p.docencia + p.educGeral + p.didaticas + p.pratica

/-- Source: DL 79/2014 [decreto] art. 15 n.º 1 (vigor 2025-02-15). A master's of the anexo not covered by art. 14
has 120 credits with minima 12 / 9 / 30 / 60 per component. -/
def art15PlanOk (p : Plan) : Bool :=
  p.total == 120 && 12 ≤ p.docencia && 9 ≤ p.educGeral && 30 ≤ p.didaticas && 60 ≤ p.pratica

/-- The minima leave 9 credits free, and every valid plan spends exactly that slack. -/
theorem art15_free_credits (p : Plan) (h : art15PlanOk p = true) :
    (p.docencia - 12) + (p.educGeral - 9) + (p.didaticas - 30) + (p.pratica - 60) = 9 := by
  simp [art15PlanOk, Plan.total] at h
  omega

/-- No component may take more than its minimum plus the 9 free credits. -/
theorem art15_component_cap (p : Plan) (h : art15PlanOk p = true) :
    p.docencia ≤ 21 ∧ p.educGeral ≤ 18 ∧ p.didaticas ≤ 39 ∧ p.pratica ≤ 69 := by
  simp [art15PlanOk, Plan.total] at h
  omega

/-- Source: DL 79/2014 [decreto] art. 15 n.º 2 (vigor 2025-02-15). Holders of a master's or doctorate at the date
of entry must have the credits of those degrees considered (in the respective scientific areas). -/
def mustConsiderPriorCredits (holdsMasterOrDoctorAtEntry : Bool) : Bool := holdsMasterOrDoctorAtEntry

/-! ## DL 79/2014 art. 18 — access to the teaching master's -/

/-- Candidate profile (all judgments of the institution are inputs). -/
structure Candidate where
  licEducacaoBasica : Bool   -- n.º 2 a)
  otherLicenciatura : Bool   -- n.º 2 b)
  degree17abc : Bool         -- n.º 4 a): DL 74/2006 art. 17 n.º 1 a)–c)
  curriculum17d : Bool       -- n.º 6 a): DL 74/2006 art. 17 n.º 1 d)
  higherEducation : Bool     -- n.º 5: "formação superior"
  meetsAnexoMinima : Bool    -- 100 % of the anexo minima for the speciality
  meetsInstitutionMinima : Bool  -- n.º 5: minima fixed by the institution
  pesAccess : Bool           -- n.º 6 b): art. 11 n.ºs 3–4
  creditsObtained : Nat      -- credits of the anexo minima obtained
  creditsRequired : Nat      -- credits of the anexo minima for the speciality
  generalAccess : Bool       -- DL 74/2006 art. 17 n.º 1 (general access to the master's)
  deriving Repr

/-- Source: DL 79/2014 [decreto] art. 18 n.º 4 (vigor 2026-01-15). Specialities 6–7, 9–29, 31, 33. -/
def n4Speciality (s : Nat) : Bool :=
  (6 ≤ s && s ≤ 7) || (9 ≤ s && s ≤ 29) || s == 31 || s == 33

/-- Source: DL 79/2014 [decreto] art. 18 n.º 5 (vigor 2026-01-15). Specialities 8, 30, 32, 34. -/
def n5Speciality (s : Nat) : Bool := s == 8 || s == 30 || s == 32 || s == 34

theorem n4_n5_partition :
    ∀ s : Fin 40, ((6 ≤ s.val && s.val ≤ 34) = (n4Speciality s.val || n5Speciality s.val)) ∧
      ¬ (n4Speciality s.val = true ∧ n5Speciality s.val = true) := by decide

/-- Source: DL 79/2014 [decreto] art. 18 n.º 6 (vigor 2026-01-15). Cumulative reading of a) and b). -/
def n6Cumulative (c : Candidate) : Bool := (c.curriculum17d && c.meetsAnexoMinima) && c.pesAccess

/-- Source: DL 79/2014 [decreto] art. 18 n.º 6 (vigor 2026-01-15). Alternative reading of a) or b). -/
def n6Alternative (c : Candidate) : Bool := (c.curriculum17d && c.meetsAnexoMinima) || c.pesAccess

/-- Source: DL 79/2014 [decreto] art. 18 n.º 7 (vigor 2026-01-15). At least 75 % of the credits of the anexo
minima for the speciality. -/
def n7Credits (c : Candidate) : Bool := 75 * c.creditsRequired ≤ 100 * c.creditsObtained

/-- Source: DL 79/2014 [decreto] art. 18 n.ºs 2, 4, 5, 6, 7 (vigor 2026-01-15). May the candidate apply to
speciality `s` (1–34)? `cumulative` selects the reading of n.º 6. -/
def mayApply (cumulative : Bool) (s : Nat) (c : Candidate) : Bool :=
  let n2 := (1 ≤ s && s ≤ 5) && (c.licEducacaoBasica || (c.otherLicenciatura && c.meetsAnexoMinima))
  let n4 := n4Speciality s && c.degree17abc && c.meetsAnexoMinima
  let n5 := n5Speciality s && c.higherEducation && c.meetsInstitutionMinima
  let n6 := (6 ≤ s && s ≤ 34) && (if cumulative then n6Cumulative c else n6Alternative c)
  let n7 := (1 ≤ s && s ≤ 34) && c.generalAccess && n7Credits c
  n2 || n4 || n5 || n6 || n7

/-- The two readings of n.º 6 part exactly for a candidate with only one of a), b). -/
theorem n6_readings_differ (c : Candidate) :
    n6Cumulative c ≠ n6Alternative c ↔
      ((c.curriculum17d && c.meetsAnexoMinima) != c.pesAccess) = true := by
  rcases c with ⟨_, _, _, a, _, m, _, p, _, _, _⟩
  unfold n6Cumulative n6Alternative
  cases a <;> cases m <;> cases p <;> simp

/-- Meeting the full minima implies meeting the 75 % route. -/
theorem full_credits_meet_n7 (c : Candidate) (h : c.creditsRequired ≤ c.creditsObtained) :
    n7Credits c = true := by
  simp [n7Credits]; omega

/-! ## DL 79/2014 art. 23 — orientadores cooperantes -/

/-- Source: DL 79/2014 [decreto] art. 23 n.ºs 2, 3 (vigor 2026-01-15). Requirements: adequate training and
experience and at least five years of practice in the level, cycle and subject; where the cooperating schools
lack enough such teachers, the institution may substitute an adequate requirement (exceptional, transitional). -/
def orientadorEligible (adequateTraining : Bool) (yearsPractice : Nat)
    (shortageOfTeachers substituteRequirementMet : Bool) : Bool :=
  adequateTraining && (5 ≤ yearsPractice || (shortageOfTeachers && substituteRequirementMet))

/-- Source: DL 79/2014 [decreto] art. 23 n.º 6 (vigor 2026-01-15). Up to two students; up to four in duly
reasoned cases. -/
def studentsAllowed (reasoned : Bool) (n : Nat) : Bool := if reasoned then n ≤ 4 else n ≤ 2

/-- Source: DL 79/2014 [decreto] art. 23 n.º 8 (vigor 2026-01-15). Weekly teaching-load reduction (hours): 3 for
one student, plus 1 per additional student. -/
def reductionHours (students : Nat) : Nat := if students = 0 then 0 else 3 + (students - 1)

/-- Source: DL 79/2014 [decreto] art. 23 n.ºs 7, 8 (vigor 2026-01-15). The reduction is available only in public
establishments, without inconvenience for the service, and instead of the supplement. -/
def reductionGranted (publicEstablishment noInconvenience choseReduction : Bool) (students : Nat) : Nat :=
  if publicEstablishment && noInconvenience && choseReduction then reductionHours students else 0

/-- With the n.º 6 cap the reduction never exceeds 6 hours. -/
theorem reduction_le_six (reasoned : Bool) (n : Nat) (h : studentsAllowed reasoned n = true) :
    reductionHours n ≤ 6 := by
  cases reasoned <;> simp [studentsAllowed, reductionHours] at * <;> split <;> omega

inductive AccumRegime | weekly | annual
  deriving DecidableEq, Repr

/-- Source: DL 79/2014 [decreto] art. 23 n.º 10 (vigor 2026-01-15). Accumulation of teaching in the higher
education institution: up to 6 teaching hours a week, or up to 150 a year. -/
def accumulationOk : AccumRegime → Nat → Bool
  | .weekly, h => h ≤ 6
  | .annual, h => h ≤ 150

/-! ## DL 79/2014 art. 23-A — supervised teaching practice -/

/-- Source: DL 79/2014 [decreto] art. 23-A n.º 2 a) (vigor 2025-02-15). At least 8 teaching hours a week
(480 minutes) with the supervisor. -/
def supervisedWeekOk (minutes : Nat) : Bool := 480 ≤ minutes

/-- Source: DL 79/2014 [decreto] art. 23-A n.º 2 b) (vigor 2025-02-15). Autonomous practice over the period of at
least 70 % of the weekly minimum per week (336 minutes a week), freely distributed. -/
def autonomousOk (weeks totalAutonomousMinutes : Nat) : Bool :=
  100 * totalAutonomousMinutes ≥ 70 * (480 * weeks)

theorem autonomous_flexible (weeks m : Nat) : autonomousOk weeks m = true ↔ 336 * weeks ≤ m := by
  simp [autonomousOk]; omega

/-- Source: DL 79/2014 [decreto] art. 23-A n.º 16 (vigor 2025-02-15). Bursary in a semester that is one of the
last two of the master's and coincides with supervised practice in pre-school, basic or secondary education. -/
def bursaryDue (semester totalSemesters : Nat) (pesInSchoolThisSemester : Bool) : Bool :=
  semester ≤ totalSemesters && totalSemesters ≤ semester + 1 && pesInSchoolThisSemester

/-- At most two semesters of bursary. -/
theorem bursary_at_most_two (s t : Nat) (h : bursaryDue s t true = true) : s = t ∨ s + 1 = t := by
  simp [bursaryDue] at h; omega

/-! ## DL 32-A/2023 art. 44 — remuneration of contracted teachers -/

/-- Source: DL 32-A/2023 [decreto] art. 44 n.º 3 (vigor 1900-01-01). Requirements for index 188. -/
def req188 (bomLastTwoYears : Bool) (trainingHours : Nat) : Bool := bomLastTwoYears && 50 ≤ trainingHours

/-- Source: DL 32-A/2023 [decreto] art. 44 n.º 5 (vigor 1900-01-01). Requirements for index 205. -/
def req205 (bomLastTwoYears observation : Bool) (trainingHours : Nat) : Bool :=
  bomLastTwoYears && observation && 50 ≤ trainingHours

/-- Source: DL 32-A/2023 [decreto] art. 44 n.ºs 1–5 (vigor 1900-01-01). Index: 167; 188 after 1460 days of
service with the n.º 3 requirements; 205 after 2920 days with the n.º 5 requirements. -/
def index (days : Nat) (bom observation : Bool) (training : Nat) : Nat :=
  if 2920 ≤ days && req205 bom observation training then 205
  else if 1460 ≤ days && req188 bom training then 188
  else 167

/-- Source: DL 32-A/2023 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Monthly pay in proportion to the weekly
working hours (`fullPay` = monthly value of the index for the normal period). -/
def monthlyPay (fullPay : Cents) (weeklyHours normalHours : Nat) : Cents :=
  fullPay * weeklyHours / normalHours

theorem req205_implies_req188 (b o : Bool) (t : Nat) (h : req205 b o t = true) : req188 b t = true := by
  cases b <;> cases o <;> simp_all [req205, req188]

theorem time_alone_insufficient (days t : Nat) (o : Bool) : index days false o t = 167 := by
  simp [index, req205, req188]

theorem index_mono (d d' : Nat) (b o : Bool) (t : Nat) (h : d ≤ d') : index d b o t ≤ index d' b o t := by
  unfold index req205 req188
  cases b <;> cases o <;> simp <;> (repeat' split) <;> omega

/-! ## DL 84-A/2022 art. 5 — 2021 strategic noise maps -/

/-- Source: DL 84-A/2022 [decreto] art. 5 (vigor 2023-04-06). Maps for 2021 due at APA by 15 December 2022. -/
def maps2021Deadline : Date := ⟨2022, 12, 15⟩

def maps2021InTime (sent : Date) : Bool := decide (sent ≤ maps2021Deadline)

/-- Source: DL 146/2006 [decreto] art. 15 n.º 5 e) (vigor 2023-04-06). APA sends the information of the maps of
DL 84-A/2022 art. 5 to the Commission by 30 December 2022. -/
def commissionMapsDeadline : Date := ⟨2022, 12, 30⟩

/-- APA has exactly 15 days between the transitional deadline and the Commission deadline. -/
theorem commission_slack : maps2021Deadline.addDays 15 = commissionMapsDeadline := by decide +kernel

/-! ## DL 10/2024 art. 22 — administrative execution -/

inductive Measure | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- Source: DL 10/2024 [corpo] art. 22 n.º 3 (vigor 2026-06-01). Measures b), c) and e) of n.º 1 must be
executed by 3 June 2024; no deadline is set for the others (n.ºs 2 and 4 revoked). -/
def measureDeadline : Measure → Option Date
  | .b | .c | .e => some ⟨2024, 6, 3⟩
  | _ => none

def measureLate (m : Measure) (done : Date) : Bool :=
  match measureDeadline m with
  | some d => decide (d < done)
  | none => false

/-! ## Lei 44/1986 — state of siege or emergency -/

inductive Right
  | life | integrity | identity | civilCapacity | citizenship
  | nonRetroactivityCriminal | defence | conscienceReligion
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 44/1986 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Rights that a declaration can in no case
affect. -/
def mayBeAffected : Right → Bool
  | .other => true
  | _ => false

/-- Source: Lei 44/1986 [corpo] art. 2 n.º 2 a) (vigor 1900-01-01). Residence order or detention communicated to
the investigating judge within 24 hours of the occurrence (times in hours). -/
def detentionCommunicatedInTime (occurrence communication : Nat) : Bool :=
  occurrence ≤ communication && communication ≤ occurrence + 24

/-- Source: Lei 44/1986 [corpo] art. 2 n.º 2 b) (vigor 1900-01-01). Searches recorded in the presence of two
witnesses and communicated to the judge. -/
def searchRecordOk (witnesses : Nat) (communicatedToJudge : Bool) : Bool :=
  2 ≤ witnesses && communicatedToJudge

/-- Source: Lei 44/1986 [corpo] art. 2 n.º 2 e) (vigor 1900-01-01). Meetings of statutory bodies of parties,
unions and professional associations are never prohibited, dissolved or subject to prior authorisation. -/
def statutoryMeetingMayBeRestricted : Bool := false

/-- Source: Lei 44/1986 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Maximum length of one period: 15 days, in
hours. -/
def maxPeriodHours : Nat := 15 * 24

/-- Source: Lei 44/1986 [corpo] art. 5 n.ºs 1, 2 (vigor 1900-01-01). A declaration and its renewals: periods
(start, end) in hours, each non-empty and at most 15 days, each renewal starting when the previous ends. -/
def periodsOk : List (Nat × Nat) → Bool
  | [] => false
  | [(s, e)] => s < e && e - s ≤ maxPeriodHours
  | (s, e) :: (s', e') :: rest => s < e && e - s ≤ maxPeriodHours && s' == e && periodsOk ((s', e') :: rest)

def totalHours : List (Nat × Nat) → Nat
  | [] => 0
  | (s, e) :: rest => (e - s) + totalHours rest

theorem total_le : ∀ ps : List (Nat × Nat), periodsOk ps = true → totalHours ps ≤ maxPeriodHours * ps.length
  | [], h => by simp [periodsOk] at h
  | [(s, e)], h => by
      simp [periodsOk, totalHours, maxPeriodHours] at h ⊢; omega
  | (s, e) :: (s', e') :: rest, h => by
      simp only [periodsOk, Bool.and_eq_true, decide_eq_true_eq] at h
      obtain ⟨⟨⟨_, h2⟩, _⟩, h3⟩ := h
      have ih := total_le ((s', e') :: rest) h3
      simp only [totalHours, List.length_cons, maxPeriodHours] at ih h2 ⊢
      rw [Nat.mul_succ]; omega

/-- Kind of exceptional state. -/
inductive State | siege | emergency
  deriving DecidableEq, Repr

/-- Source: Lei 44/1986 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Lawful kind of a renewal. -/
def renewalKindOk (previous renewal : State) (circumstancesPermit : Bool) : Bool :=
  match previous, renewal with
  | .siege, .siege => !circumstancesPermit
  | _, _ => true

/-- Source: Lei 44/1986 [corpo] art. 29 n.º 1 (vigor 1900-01-01). Report to the Assembleia within 15 days after
the end of the state or of each renewed period. -/
def reportDeadline (periodEnd : Date) : Date := periodEnd.addDays 15

/-- Source: Lei 44/1986 [corpo] art. 29 n.º 1 (vigor 1900-01-01). One report per period. -/
def reportsDue (periodEnds : List Date) : List Date := periodEnds.map reportDeadline

/-! ## Portaria 63/2023 art. 5 — transitional applications -/

/-- Source: Portaria 63/2023 [decreto] art. 8 (vigor 1900-01-01). Entry into force the day after publication
(2023-03-02). -/
def portariaEntry : Date := (⟨2023, 3, 2⟩ : Date).addDays 1

/-- Source: Portaria 63/2023 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Late application for a transfer made more
than 180 consecutive days before the entry into force: admissible until 31 March 2023. -/
def lateApplicationAdmissible (transfer submitted : Date) : Bool :=
  decide (transfer.toDays + 180 < portariaEntry.toDays) && decide (submitted ≤ ⟨2023, 3, 31⟩)

/-- The cut-off: a transfer on 2022-09-03 qualifies, one on 2022-09-04 does not. -/
theorem transfer_cutoff :
    lateApplicationAdmissible ⟨2022, 9, 3⟩ ⟨2023, 3, 31⟩ = true ∧
    lateApplicationAdmissible ⟨2022, 9, 4⟩ ⟨2023, 3, 31⟩ = false := by decide +kernel

/-- Source: Portaria 63/2023 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Rejected applications are reopened
oficiously when the listed provisions of the amended Portaria 174/2020 apply to them. -/
def reopenOficiously (rejected listedProvisionApplies : Bool) : Bool := rejected && listedProvisionApplies

/-! ## DL 270/2003 art. 66-S — maintenance certification -/

inductive EcmCase
  | thirdCountry       -- a)
  | differentGauge     -- b)
  | historicMilitary   -- c)
  deriving DecidableEq, Repr

/-- Source: DL 270/2003 [decreto] art. 66-S n.º 4 (vigor 2011-02-22). Derogation granting alternative measures;
for historic vehicles, military equipment and special transport (case c)) at most five years (60 months). -/
def derogationOk (c : EcmCase) (months : Nat) : Bool :=
  match c with
  | .historicMilitary => months ≤ 60
  | _ => true

inductive DerogationAct | registration | safetyCertificate
  deriving DecidableEq, Repr

/-- Source: DL 270/2003 [decreto] art. 66-S n.º 5 (vigor 2011-02-22). At registration the derogation covers only
the identification of the ECM; at the issue of safety certificates and authorisations, identification or
certification. -/
def derogationCovers (act : DerogationAct) (certification : Bool) : Bool :=
  match act with
  | .registration => !certification
  | .safetyCertificate => true

/-! ## DL 270/2003 art. 77 — contra-ordenações -/

inductive Offence
  | unlicensedPassengerService   -- n.º 1 a)
  | obstructsInspection          -- n.º 1 r)
  | ignoresAmtDecision           -- n.º 1 u)
  | informationDuty              -- n.º 2
  deriving DecidableEq, Repr

/-- Source: DL 270/2003 [decreto] art. 77 n.ºs 1, 2 (vigor 2020-10-14). Coima frame (min, max) in cents. -/
def frame : Offence → Cents × Cents
  | .informationDuty => (100000, 500000)
  | _ => (1000000, 4480000)

/-- Source: DL 270/2003 [decreto] art. 77 n.ºs 1–3 (vigor 2020-10-14). A coima within the frame; negligence is
punishable (same frame, the text sets no other). -/
def coimaLawful (o : Offence) (_negligent : Bool) (c : Cents) : Bool :=
  (frame o).1 ≤ c && c ≤ (frame o).2

theorem frames_disjoint (c : Cents) :
    ¬ (coimaLawful .informationDuty false c = true ∧ coimaLawful .unlicensedPassengerService false c = true) := by
  intro ⟨h1, h2⟩
  simp [coimaLawful, frame] at h1 h2
  unfold Cents at *
  omega

/-! ## DL 270/2003 art. 79 — proceeds of coimas -/

/-- Source: DL 270/2003 [decreto] art. 79 (vigor 2014-11-12). 40 % to the entity that applied the coima, 60 % to
the State (State takes the rounding remainder). -/
def proceeds (c : Cents) : Cents × Cents := (c * 40 / 100, c - c * 40 / 100)

theorem proceeds_sum (c : Cents) : (proceeds c).1 + (proceeds c).2 = c := by
  simp only [proceeds]
  generalize c * 40 / 100 = a
  unfold Cents at *
  omega

end Law.Acts.Varios.P1802
