import Law.Common

/-!
# DL 39/2000 (polícia municipal): careers, internships, transition, working week, financing annex

## Articles formalized
* [decreto] 9: recruitment into the carreira técnica superior de polícia municipal (four rules a-d).
* [decreto] 10: internship for that career: compulsory selection methods (three eliminatory), one-year length,
  120-hour CEFA course plus at most 100 hours at the ISCPSI, consequence of failure, pay index 310, ranking and
  definitive appointment within the vacancies.
* [decreto] 11: recruitment into the carreira de polícia municipal (n.º 1 a-d) and the condition for creating the
  graduado-coordenador category (at least 10 agents to coordinate, n.º 2).
* [decreto] 12: internship for that career: admission (12.º ano, age under 28 at the closing of applications,
  military-service preference), selection methods, one-semester course and its dispensation, failure, pay index 165,
  definitive appointment within the vacancies.
* [decreto] 13: transition of fiscais municipais (four cumulative conditions, category mapping, fiscal municipal
  principal to agente graduado, seniority).
* [decreto] 17: 35-hour week, every day a working day, monthly programme with at least one Saturday+Sunday rest,
  notice of changes (one week, 48 hours in exceptional cases).
* [anexo] 3: central-government share of at most 90 % of total investment costs.
* [anexo] 4 n.º 1: 60-day deadline to appraise the contrato-programa proposal.
* [anexo] 8: the PIDDAC appropriation for year Y covers municipalities with a favourable Council of Ministers
  resolution by 30 June of year Y-1.

## Modelling choices and readings
* Service evaluations are a list of yearly ratings in the relevant category. "três anos ... classificados de Muito
  bom ou cinco anos classificados de Bom" is read inclusively (a Muito bom year also counts as a Bom year,
  `inclusive := true`); the literal reading (exactly Bom) is kept as the other value of the flag.
  `bom_reading_differs` gives the case where they part (2 Muito bom + 3 Bom). Years need not be consecutive.
* "Bom (14 valores)" is read as a final internship grade of at least 14 on the 0-20 scale.
* Judgment facts ("área de formação adequada", "casos excepcionais", "igualdade de circunstâncias", the medical and
  psychological results) are `Bool` inputs.
* Age (12 n.º 2) is completed years on the closing date of applications; a candidate turning 28 that day is out.
* 13 n.º 1: the fiscal municipal career is modelled with the five categories named in n.º 2 and n.º 3-4. The
  mapping is non-decreasing but sends both fiscal municipal principal and especialista to agente graduado
  (`principal_and_especialista_collide`); n.º 5 regulates the principal case by remission to DL 353-A/89, not
  formalized here. n.º 6 (seniority counts) applies only to the n.º 2 situations, so it excludes principais.
* 17 n.º 3: "pelo menos uma vez por mês" is read as: some Saturday of the month whose following Sunday is in the
  same month, with both days rest days in the programme.
* 17 n.º 4: notice in hours (one week = 168 h); the exceptional case is a `Bool`.
* Anexo 4 n.º 1: the 60 days are counted as calendar days from receipt of the proposal; the act states no counting
  rule, so this is a reading.
* Anexo 3: money in cents, rate in milli-percent; the ceiling is compared exactly (no rounding).

## Findings
None.

## Notes
* 11 a) asks three years of Bom (plus a course) for graduado-coordenador, while 11 b) asks three Muito bom or five
  Bom for the lower step agente graduado principal (`coordinator_threshold_lower`). This is a policy choice (the
  course compensates), not a finding.
* 12 n.º 5 "Sem prejuízo do disposto no n.º 3" (selection methods) keeps the selection tests for those dispensed
  from the course; it is consistent.

## Left out
The remissions in 10 n.º 1 and 12 n.º 1 (DL 265/88 art. 5, DL 427/89 art. 6, DL 409/91), the remission in 13 n.º 5,
the content of the courses, who programmes the service (17 n.º 3), and anexo 4 n.º 2 and 8 n.º 2 (competence and
purpose of the appropriation, organisational).
-/

namespace Law.Acts.DL_39_2000.P007

open Law

/-! ## Shared: service ratings -/

inductive Rating
  | insuficiente | regular | bom | muitoBom
  deriving DecidableEq, Repr

/-- Rating counts as "Bom": inclusive reading (Bom or Muito bom) or literal (exactly Bom). -/
def countsAsBom (inclusive : Bool) : Rating → Bool
  | .bom => true
  | .muitoBom => inclusive
  | _ => false

def countMB (rs : List Rating) : Nat := (rs.filter (· == .muitoBom)).length
def countBom (inclusive : Bool) (rs : List Rating) : Nat := (rs.filter (countsAsBom inclusive)).length

/-- Source: DL 39/2000 [decreto] art. 9 a) (vigor 1900-01-01). Seniority test "três anos ... Muito bom ou cinco
anos ... Bom", also used in art. 9 b) and art. 11 n.º 1 b). -/
def threeMBorFiveBom (inclusive : Bool) (rs : List Rating) : Bool :=
  3 ≤ countMB rs || 5 ≤ countBom inclusive rs

/-- "três anos ... classificados de Bom" (art. 9 c), art. 11 n.º 1 a) c)). -/
def threeBom (inclusive : Bool) (rs : List Rating) : Bool := 3 ≤ countBom inclusive rs

/-- Internship approval "com classificação não inferior a Bom (14 valores)" on the 0-20 scale. -/
def internshipBom (grade : Nat) : Bool := 14 ≤ grade

/-! ## Article 9: carreira técnica superior de polícia municipal -/

inductive TecCat
  | tecnico | tecnicoPrincipal | tecnicoEspecialista | assessor | assessorPrincipal
  deriving DecidableEq, Repr

/-- A candidate for a technical-superior category. `fromCat = none` means an outside candidate. -/
structure TecCandidate where
  fromCat : Option TecCat
  ratings : List Rating            -- yearly ratings in the current category
  licenciaturaAdequada : Bool      -- "licenciatura em área de formação adequada" (judgment)
  internshipGrade : Option Nat     -- final internship grade, 0-20
  passedPublicExam : Bool          -- "concurso de provas públicas" (curriculum discussion), art. 9 b)

/-- Source: DL 39/2000 [decreto] art. 9 (vigor 1900-01-01). Eligibility for each category of the técnica superior
career: a) assessor principal, b) assessor (with public exam), c) especialista / principal, d) entry. -/
def tecEligible (inclusive : Bool) (target : TecCat) (c : TecCandidate) : Bool :=
  match target with
  | .assessorPrincipal => c.fromCat == some .assessor && threeMBorFiveBom inclusive c.ratings
  | .assessor => c.fromCat == some .tecnicoEspecialista && threeMBorFiveBom inclusive c.ratings
                  && c.passedPublicExam
  | .tecnicoEspecialista => c.fromCat == some .tecnicoPrincipal && threeBom inclusive c.ratings
  | .tecnicoPrincipal => c.fromCat == some .tecnico && threeBom inclusive c.ratings
  | .tecnico => c.licenciaturaAdequada && (match c.internshipGrade with
                  | some g => internshipBom g
                  | none => false)

/-- Four Bom years never suffice for the assessor steps; three Muito bom always do. -/
theorem four_bom_insufficient :
    threeMBorFiveBom true [.bom, .bom, .bom, .bom] = false ∧
    threeMBorFiveBom true [.muitoBom, .muitoBom, .muitoBom] = true := by decide

/-- The inclusive and literal readings of "cinco anos classificados de Bom" differ: 2 Muito bom + 3 Bom passes only
under the inclusive reading. -/
theorem bom_reading_differs :
    threeMBorFiveBom true [.muitoBom, .muitoBom, .bom, .bom, .bom] = true ∧
    threeMBorFiveBom false [.muitoBom, .muitoBom, .bom, .bom, .bom] = false := by decide

/-- The inclusive reading is always at least as generous as the literal one. -/
theorem literal_implies_inclusive (rs : List Rating) :
    threeMBorFiveBom false rs = true → threeMBorFiveBom true rs = true := by
  have h : countBom false rs ≤ countBom true rs := by
    unfold countBom
    induction rs with
    | nil => simp
    | cons r t ih => cases r <;> simp [List.filter, countsAsBom] <;> omega
  unfold threeMBorFiveBom
  simp only [Bool.or_eq_true, decide_eq_true_eq]
  omega

/-! ## Article 10: internship, técnica superior career -/

/-- Selection methods of the internship competition (art. 10 n.º 2, art. 12 n.º 3). -/
structure SelectionResults where
  knowledgeTestPassed : Bool
  psychologicalPassed : Bool
  medicalPassed : Bool
  interviewDone : Bool

/-- Source: DL 39/2000 [decreto] art. 10 n.º 2 (vigor 1900-01-01). All four methods are compulsory; the knowledge
test, psychological and medical exams are eliminatory (the interview is not). -/
def admittedToInternshipTec (s : SelectionResults) : Bool :=
  s.knowledgeTestPassed && s.psychologicalPassed && s.medicalPassed && s.interviewDone

/-- Source: DL 39/2000 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Internship length one year (12 months); the CEFA
course lasts 120 hours; the ISCPSI complementary training lasts at most 100 hours. -/
def tecInternshipMonths : Nat := 12
def tecCefaCourseHours : Nat := 120
def tecComplementaryOk (hours : Nat) : Bool := hours ≤ 100

/-- Outcome of failing the internship or its training. -/
inductive FailureOutcome
  | returnToOrigin          -- "regresso do estagiário ao lugar de origem"
  | contractRescinded       -- "imediata rescisão do contrato, sem direito a qualquer indemnização"
  deriving DecidableEq, Repr

/-- Source: DL 39/2000 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Failure in the training or at the end of the
internship: return to origin if definitively appointed, otherwise rescission without compensation. Same rule in
art. 12 n.º 6. -/
def failureOutcome (definitivelyAppointed : Bool) : FailureOutcome :=
  if definitivelyAppointed then .returnToOrigin else .contractRescinded

/-- Source: DL 39/2000 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Successful internship: CEFA course and ISCPSI
training passed and the internship itself passed. -/
def tecInternshipPassed (cefaPassed complementaryPassed finalPassed : Bool) : Bool :=
  cefaPassed && complementaryPassed && finalPassed

/-- Source: DL 39/2000 [decreto] art. 10 n.º 5 (vigor 1900-01-01). Interns paid at index 310 of the general scale,
or at the pay of their original post if definitively appointed and they opt for it. Returns the index used, given
the index of the original post. -/
def tecInternPayIndex (definitive : Bool) (originIndex : Option Nat) (opts : Bool) : Nat :=
  match originIndex with
  | some o => if definitive && opts then o else 310
  | none => 310

/-- Source: DL 39/2000 [decreto] art. 10 n.º 6 (vigor 1900-01-01). After the internship candidates are ranked by
grade; those within the vacancies (rank 1..vagas among the approved) are definitively appointed, and the internship
time counts for promotion and progression. -/
def tecAppointed (approved : Bool) (rank vagas : Nat) : Bool :=
  approved && 1 ≤ rank && rank ≤ vagas

/-- Approval in the internship is necessary for appointment, whatever the vacancies. -/
theorem appointment_needs_approval (rank vagas : Nat) : tecAppointed false rank vagas = false := rfl

/-! ## Article 11: carreira de polícia municipal -/

inductive PolCat
  | agente2 | agente1 | graduado | graduadoPrincipal | coordenador
  deriving DecidableEq, Repr

structure PolCandidate where
  fromCat : Option PolCat
  ratings : List Rating
  complementaryCourse : Bool       -- "curso de formação complementar na área de polícia municipal"
  has12ano : Bool
  internshipGrade : Option Nat

/-- Source: DL 39/2000 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Eligibility for each category of the polícia
municipal career: a) coordenador (Bom, 3 years, course), b) graduado principal / graduado, c) agente 1.ª classe,
d) agente 2.ª classe (12.º ano, internship at least Bom 14). -/
def polEligible (inclusive : Bool) (target : PolCat) (c : PolCandidate) : Bool :=
  match target with
  | .coordenador => c.fromCat == some .graduadoPrincipal && threeBom inclusive c.ratings
                      && c.complementaryCourse
  | .graduadoPrincipal => c.fromCat == some .graduado && threeMBorFiveBom inclusive c.ratings
  | .graduado => c.fromCat == some .agente1 && threeMBorFiveBom inclusive c.ratings
  | .agente1 => c.fromCat == some .agente2 && threeBom inclusive c.ratings
  | .agente2 => c.has12ano && (match c.internshipGrade with
                  | some g => internshipBom g
                  | none => false)

/-- Source: DL 39/2000 [decreto] art. 11 n.º 1 d) (vigor 1900-01-01). Tie-break among equal candidates: preference
for those with at least one year of voluntary or contract military service in the Armed Forces (also art. 12 n.º 2). -/
def militaryPreference (monthsVoluntaryOrContract : Nat) : Bool := 12 ≤ monthsVoluntaryOrContract

/-- Source: DL 39/2000 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The graduado-coordenador category may be created
only when at least 10 agents need coordinating. -/
def coordinatorCategoryAllowed (agentsToCoordinate : Nat) : Bool := 10 ≤ agentsToCoordinate

/-- The step to graduado-coordenador asks less seniority (three Bom years, plus a course) than the step below it
(three Muito bom or five Bom years): a graduado principal with three Bom years and the course qualifies for
coordenador although the same record would not have qualified for graduado principal. -/
theorem coordinator_threshold_lower :
    polEligible true .coordenador ⟨some .graduadoPrincipal, [.bom, .bom, .bom], true, true, none⟩ = true ∧
    polEligible true .graduadoPrincipal ⟨some .graduado, [.bom, .bom, .bom], true, true, none⟩ = false := by
  decide

/-! ## Article 12: internship, polícia municipal career -/

/-- Completed years of age on `t`, born `b` (month/day comparison spelt out). -/
def ageYears (b t : Date) : Nat :=
  if t.m < b.m ∨ (t.m = b.m ∧ t.d < b.d) then t.y - b.y - 1 else t.y - b.y

/-- Source: DL 39/2000 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Admission to the internship: 12.º ano or
equivalent, general and specific requirements, and age under 28 at the closing date of applications. -/
def polInternshipAdmissible (has12ano meetsRequirements : Bool) (birth closing : Date) : Bool :=
  has12ano && meetsRequirements && decide (ageYears birth closing < 28)

/-- A candidate whose 28th birthday falls on the closing date is already excluded; the day before, admitted. -/
theorem age_cliff :
    polInternshipAdmissible true true ⟨1990, 5, 10⟩ ⟨2018, 5, 10⟩ = false ∧
    polInternshipAdmissible true true ⟨1990, 5, 10⟩ ⟨2018, 5, 9⟩ = true := by decide

/-- Source: DL 39/2000 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Same compulsory methods as art. 10 n.º 2, the
first three eliminatory. -/
def admittedToInternshipPol (s : SelectionResults) : Bool := admittedToInternshipTec s

/-- Source: DL 39/2000 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Internship length one year; the course lasts one
semester (6 months), given jointly by CEFA and the Escola Prática de Polícia. -/
def polInternshipMonths : Nat := 12
def polCourseMonths : Nat := 6

/-- Source: DL 39/2000 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Course requirement met by passing it or by proof
of having previously passed it (dispensation); the selection methods of n.º 3 still apply. Combined with the end of
internship assessment (n.º 6). -/
def polInternshipPassed (selection : SelectionResults) (coursePassed previouslyPassed finalPassed : Bool) : Bool :=
  admittedToInternshipPol selection && (coursePassed || previouslyPassed) && finalPassed

/-- Source: DL 39/2000 [decreto] art. 12 n.º 7 (vigor 1900-01-01). Interns paid at index 165, or at the pay of
their original post if definitively appointed and they opt for it. -/
def polInternPayIndex (definitive : Bool) (originIndex : Option Nat) (opts : Bool) : Nat :=
  match originIndex with
  | some o => if definitive && opts then o else 165
  | none => 165

/-- Source: DL 39/2000 [decreto] art. 12 n.º 8 (vigor 1900-01-01). Approved interns within the vacancies are
definitively appointed (internship time counts for promotion and progression). -/
def polAppointed (approved : Bool) (rank vagas : Nat) : Bool := tecAppointed approved rank vagas

/-- The course fits inside the internship in both careers (120 + at most 100 hours; one semester in a year). -/
theorem course_inside_internship : polCourseMonths < polInternshipMonths := by decide

/-! ## Article 13: transition of fiscais municipais -/

inductive FiscalCat
  | segunda | primeira | principal | especialista | especialistaPrincipal
  deriving DecidableEq, Repr

structure FiscalCandidate where
  municipalityCreatedService : Bool
  has12ano : Bool
  courseMonths : Nat               -- length of the polícia municipal course passed (CEFA + EPP)
  coursePassed : Bool
  medicallyFit : Bool              -- "robustez física ... mediante exame médico de selecção"
  psychFavourable : Bool           -- "relatório favorável em exame psicológico de selecção"

/-- Source: DL 39/2000 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Fiscais municipais may transition, in a
municipality that created the service, only if all four conditions hold (course of at least three months). -/
def mayTransition (c : FiscalCandidate) : Bool :=
  c.municipalityCreatedService && c.has12ano && c.coursePassed && 3 ≤ c.courseMonths
    && c.medicallyFit && c.psychFavourable

/-- Source: DL 39/2000 [decreto] art. 13 n.º 2-4 (vigor 1900-01-01). Category of arrival (same escalão); fiscal
municipal principal goes to agente graduado under n.º 4 rather than n.º 2. -/
def transitionCat : FiscalCat → PolCat
  | .especialistaPrincipal => .graduadoPrincipal
  | .especialista => .graduado
  | .primeira => .agente1
  | .segunda => .agente2
  | .principal => .graduado

/-- Source: DL 39/2000 [decreto] art. 13 n.º 6 (vigor 1900-01-01). Previous seniority counts for promotion and
progression in the n.º 2 situations, i.e. for every category except fiscal municipal principal. -/
def seniorityCountsUnderN6 : FiscalCat → Bool
  | .principal => false
  | _ => true

/-- Two fiscal categories land in the same police category. -/
theorem principal_and_especialista_collide :
    transitionCat .principal = transitionCat .especialista := rfl

/-- No transition reaches graduado-coordenador. -/
theorem no_transition_to_coordinator (f : FiscalCat) : transitionCat f ≠ .coordenador := by
  cases f <;> decide

/-! ## Article 17: working week and weekly rest -/

/-- Source: DL 39/2000 [decreto] art. 17 n.º 1-2 (vigor 1900-01-01). 35 hours a week; every day of the week,
including Saturdays, Sundays and holidays, is a normal working day. -/
def weeklyHours : Nat := 35
def isNormalWorkingDay (_t : Date) : Bool := true

/-- Source: DL 39/2000 [decreto] art. 17 n.º 3 (vigor 1900-01-01). The monthly programme (rest days as days of
month `m` of year `y`) must make the rest days fall on a Saturday and the following Sunday at least once that
month. -/
def programmeHasWeekendRest (y m : Nat) (restDays : List Nat) : Bool :=
  (List.range (Date.daysInMonth y m)).any fun i =>
    let d := i + 1
    Date.weekday ⟨y, m, d⟩ == 5 && d + 1 ≤ Date.daysInMonth y m
      && restDays.contains d && restDays.contains (d + 1)

/-- Example: December 2026 (Saturday the 5th). -/
example : programmeHasWeekendRest 2026 12 [5, 6, 16, 23] = true := by decide
example : programmeHasWeekendRest 2026 12 [6, 7, 16, 23] = false := by decide

/-- Source: DL 39/2000 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Changes to the programme must be notified one
week (168 hours) ahead, or 48 hours ahead in exceptional cases. -/
def requiredNoticeHours (exceptional : Bool) : Nat := if exceptional then 48 else 7 * 24

def changeNoticeOk (exceptional : Bool) (noticeHours : Nat) : Bool :=
  requiredNoticeHours exceptional ≤ noticeHours

/-! ## Anexo I -/

/-- Source: DL 39/2000 [anexo] art. 3 (vigor 1900-01-01). Central-government share of the investment for setting up
or equipping the service may reach 90 % (90000 milli-percent) of total costs. -/
def maxShare : Rate := 90000

def shareWithinCeiling (share total : Cents) : Bool :=
  decide (0 ≤ share ∧ share * 100000 ≤ total * maxShare)

/-- The municipality always bears at least 10 % of the total when the ceiling is respected. -/
theorem municipal_part_at_least_ten (share total : Cents) (h : shareWithinCeiling share total = true) :
    (total - share) * 100000 ≥ total * 10000 := by
  unfold shareWithinCeiling maxShare at h
  simp only [decide_eq_true_eq] at h
  unfold Cents at *
  omega

/-- Source: DL 39/2000 [anexo] art. 4 n.º 1 (vigor 1900-01-01). The ministry of internal administration must
appraise the contrato-programa proposal within 60 days (calendar days from receipt, a reading). -/
def appraisalDeadline (received : Date) : Date := received.addDays 60

def appraisalOnTime (received decided : Date) : Bool := decide (decided ≤ appraisalDeadline received)

/-- Source: DL 39/2000 [anexo] art. 8 n.º 1 (vigor 1900-01-01). The PIDDAC appropriation of year `y` covers
municipalities whose creation process got a favourable Council of Ministers resolution by 30 June of year `y - 1`. -/
def coveredInBudgetYear (resolution : Date) (y : Nat) : Bool :=
  decide (resolution ≤ (⟨y - 1, 6, 30⟩ : Date))

/-- Cliff: a resolution on 30 June 2025 enters the 2026 budget, one on 1 July 2025 waits until 2027. -/
theorem budget_cutoff_cliff :
    coveredInBudgetYear ⟨2025, 6, 30⟩ 2026 = true ∧
    coveredInBudgetYear ⟨2025, 7, 1⟩ 2026 = false ∧
    coveredInBudgetYear ⟨2025, 7, 1⟩ 2027 = true := by decide

end Law.Acts.DL_39_2000.P007
