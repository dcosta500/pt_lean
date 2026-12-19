import Law.Common

/-!
# Portaria 242/2012 (ensino secundário recorrente, cursos científico-humanísticos), batch 007

Formalized:
* art. 3: structure of the specific training component (one three-year, two two-year from the 10.º ano, one one-year
  in the 12.º ano), three-year modular reference, 45-minute periods, preferred 17h–22h class window.
* art. 5: when complement-of-curriculum disciplines and post-conclusion disciplines count for the final average
  (n.os 2, 3, 5) and when the foreign-language diagnostic assessment may be used (n.º 8, 10).
* art. 9: enrolment requirements (n.os 1–3, 5) and the 31 December enrolment deadline (n.º 6).
* art. 11: change of attendance regime (n.os 2–4), incl. the 5th-day window per school period.
* art. 12: who may sit the avaliação diagnóstica globalizante (n.º 3), test duration (n.º 14), two-school-year validity
  of Apto (n.º 18), registration in July/August and test in September (n.os 19–20).
* art. 15: non-attendance assessment: one test per discipline per season (n.º 4), deposit forfeiture (n.º 7), weight 3
  for three-module tests (n.º 10), test durations (n.º 13), pass mark 10 and the average-with-floor-8 rule (n.os 14–15).
* art. 16: re-appraisal deadlines (5/5/3 business days), deposit waiver and refund (n.os 6, 9, 10).
* art. 19 n.º 4: discipline pass mark 10.
* art. 23: class-council voting (no abstention, absolute majority, casting vote) and 48-hour postponement cap.
* art. 25: review of class-council decisions (5 business days to file, liminary rejection, 5/30/5-day deadlines).
* art. 27: CFCEPE = (7,5 × CFC + 2,5 × CE)/10 rounded (n.º 1), CE alone for prior graduates (n.º 2), threshold 95
  (n.º 4), choice of two exam disciplines or one plus Filosofia (n.º 5).
* art. 28: modules with fewer than six complete weeks of classes.
* art. 30: transitional regime (option up to 2014/2015, compulsory integration from 2015/2016).

Modelling choices:
* School years are identified by their starting calendar year (2011 = 2011/2012).
* Business-day periods (arts. 16, 25) take the number of business days elapsed as an input; holidays are outside the DB.
* "Arredondado às unidades" is read as round-half-up. CFC (art. 27) is taken as an integer on 0–200 obtained from the
  value to the tenth (art. 26, not in this batch, is a parameter); CE is the rounded exam mean on 0–200.
  Then (7,5·CFC + 2,5·CE)/10 = (3·CFC + CE)/4, rounded half-up = (3·CFC + CE + 2)/4.
* The compulsory-schooling age (art. 9 n.º 1 a)) and the DL 176/2012 / DL 139/2012 conditions are Bool/Nat inputs.
* Judgment-laden items (circumstâncias relevantes, fundamentação, vaga, não idêntico) are Bool inputs.
* art. 23 n.º 10: "maioria absoluta" read as more than half of the members voting; since abstention is barred (n.º 9)
  everyone votes, and with the casting vote a binary vote always produces a decision (`council_always_decides`).

Notes (not findings):
* art. 27 n.º 1 combined with n.º 4: with CFC = 100 (10 valores) an exam mean CE of 78 already certifies, 77 does not
  (`cfcepe_threshold_at_cfc100`); under n.º 2 (prior graduates) CE itself must reach 95 (`prior_graduate_needs_ce95`).
* art. 12 n.º 3 lets 16-year-olds sit the diagnostic test while art. 9 n.º 2 keeps the age requirement of n.º 1 a)
  (only b) is waived "sem prejuízo do disposto no número seguinte"); a 16-year-old found Apto therefore enrols via n.º 1
  only if the compulsory-schooling age is ≤ 16, otherwise via n.º 3 a). The compulsory age is not read here, so this is
  only noted (`diagnostic_route_needs_age`).
* art. 23 n.º 3 cites n.os 9 and 10 of art. 14, not in this batch; not checked.
* art. 30 is spent (window closed in 2014/2015) but encoded since it is a dated rule.

Findings: none.
-/

namespace Law.Acts.Portaria_242_2012.P007

open Law

/-! ## Art. 3 — organização dos cursos -/

/-- Kinds of discipline in the specific training component. -/
inductive SpecificKind | trienal | bienal | anual
  deriving DecidableEq, Repr

/-- Source: Portaria 242/2012 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Number of disciplines of each kind in the specific component: 1 three-year, 2 two-year, 1 one-year. -/
def specificCount : SpecificKind → Nat
  | .trienal => 1
  | .bienal => 2
  | .anual => 1

/-- Source: Portaria 242/2012 [decreto] art. 3 n.os 4–5 (vigor 1900-01-01). Whether a discipline of the kind runs in school grade `g` (10, 11 or 12): three-year in all, two-year from the 10.º ano (10–11), one-year in the 12.º ano. -/
def runsInGrade : SpecificKind → Nat → Bool
  | .trienal, g => 10 ≤ g && g ≤ 12
  | .bienal, g => g == 10 || g == 11
  | .anual, g => g == 12

/-- Number of specific-component disciplines running in grade `g`. -/
def specificLoad (g : Nat) : Nat :=
  [SpecificKind.trienal, .bienal, .anual].foldl
    (fun acc k => acc + if runsInGrade k g then specificCount k else 0) 0

/-- Source: Portaria 242/2012 [decreto] art. 3 n.º 6 (vigor 1900-01-01). Length of a timetable period, in minutes. -/
def periodMinutes : Nat := 45

/-- Source: Portaria 242/2012 [decreto] art. 3 n.º 6 (vigor 1900-01-01). Weekly load in minutes for a number of 45-minute periods. -/
def weeklyMinutes (periods : Nat) : Nat := periods * periodMinutes

/-- Source: Portaria 242/2012 [decreto] art. 3 n.º 7 (vigor 1900-01-01). Whether a class from hour `start` to hour `stop` lies in the preferred 17h–22h window (a preference, not a requirement). -/
def inPreferredWindow (start stop : Nat) : Bool := 17 ≤ start && start ≤ stop && stop ≤ 22

/-- The specific component has 4 disciplines, 3 in the 10.º and 11.º anos and 2 in the 12.º ano;
    no grade is left without a specific discipline. -/
theorem specific_load_per_grade :
    specificCount .trienal + specificCount .bienal + specificCount .anual = 4 ∧
    specificLoad 10 = 3 ∧ specificLoad 11 = 3 ∧ specificLoad 12 = 2 := by decide

/-! ## Art. 5 — gestão do currículo -/

/-- Source: Portaria 242/2012 [decreto] art. 5 n.os 2–3 (vigor 1900-01-01). A complement-of-curriculum discipline counts for the final average only if the student opts so and it belongs to the course's study plan. -/
def complementCountsForAverage (studentOpts inStudyPlan : Bool) : Bool := studentOpts && inStudyPlan

/-- Source: Portaria 242/2012 [decreto] art. 5 n.º 3 (vigor 1900-01-01). A complement-of-curriculum discipline never counts for course completion. -/
def complementCountsForCompletion : Bool := false

/-- Source: Portaria 242/2012 [decreto] art. 5 n.º 5 (vigor 1900-01-01). A discipline taken after concluding a course counts for that course's final average iff the student opts so, attendance started in the school year following conclusion, and it belongs to the concluded course's plan. -/
def postConclusionCountsForAverage (studentOpts : Bool) (conclusionYear startYear : Nat)
    (inConcludedPlan : Bool) : Bool :=
  studentOpts && startYear == conclusionYear + 1 && inConcludedPlan

/-- Source: Portaria 242/2012 [decreto] art. 5 n.º 8 (vigor 1900-01-01). A diagnostic assessment for the foreign language may be used if prior attendance cannot be proven or the language was abandoned at least five years ago. -/
def languageDiagnosticAllowed (attendanceProven : Bool) (yearsSinceAbandon : Option Nat) : Bool :=
  !attendanceProven || match yearsSinceAbandon with
    | some n => decide (5 ≤ n)
    | none => false

/-- Source: Portaria 242/2012 [decreto] art. 5 n.º 10 (vigor 1900-01-01). The language diagnostic only places the student (iniciação / continuação); it capitalises no modules. -/
def languageDiagnosticModulesCapitalised : Nat := 0

/-- A discipline started two or more years after conclusion never counts (n.º 5 requires the following year). -/
theorem late_post_conclusion_never_counts (o : Bool) (c s : Nat) (p : Bool) (h : s ≥ c + 2) :
    postConclusionCountsForAverage o c s p = false := by
  unfold postConclusionCountsForAverage
  have : (s == c + 1) = false := by simp; omega
  simp [this]

/-! ## Art. 9 — matrícula -/

/-- Facts about an applicant relevant to enrolment. -/
structure Applicant where
  /-- Age completed by 31 August of the enrolment year. -/
  ageAtAug31 : Nat
  has9thGrade : Bool
  diagnosticApto : Bool
  /-- Wants the modular system under DL 176/2012 art. 7 n.º 3. -/
  modularDL176 : Bool
  holdsRecorrenteCH : Bool
  holdsSecondary : Bool
  /-- The new course is considered not identical to the one concluded. -/
  newCourseNotIdentical : Bool
  documentsPresented : Bool
  deriving Repr

/-- Source: Portaria 242/2012 [decreto] art. 9 n.os 1–3 (vigor 1900-01-01). Substantive eligibility to enrol; `compulsoryAge` is the age set for completing compulsory schooling. -/
def eligibleToEnrol (compulsoryAge : Nat) (a : Applicant) : Bool :=
  (decide (compulsoryAge ≤ a.ageAtAug31) && (a.has9thGrade || a.diagnosticApto))   -- n.os 1, 2
  || (decide (16 ≤ a.ageAtAug31) && a.modularDL176)                               -- n.º 3 a)
  || a.holdsRecorrenteCH                                                          -- n.º 3 b)
  || (a.holdsSecondary && a.newCourseNotIdentical)                                -- n.º 3 c)

/-- Source: Portaria 242/2012 [decreto] art. 9 n.º 6 (vigor 1900-01-01). Enrolment for school year starting in `y` is made by 31 December. The calendar year of the deadline is taken as `y`. -/
def enrolmentDeadline (y : Nat) : Date := ⟨y, 12, 31⟩

/-- Source: Portaria 242/2012 [decreto] art. 9 n.os 5–6 (vigor 1900-01-01). Enrolment is effective iff eligible, documents are presented, and it is made by 31 December. -/
def enrolmentEffective (compulsoryAge : Nat) (a : Applicant) (y : Nat) (on : Date) : Bool :=
  eligibleToEnrol compulsoryAge a && a.documentsPresented && decide (on ≤ enrolmentDeadline y)

/-- A diagnostic Apto without the 9.º ano opens enrolment via n.º 2 only at the compulsory age;
    below it, only n.º 3 routes remain. -/
theorem diagnostic_route_needs_age (ca : Nat) (a : Applicant) (hAge : a.ageAtAug31 < ca)
    (hm : a.modularDL176 = false) (hr : a.holdsRecorrenteCH = false) (hs : a.holdsSecondary = false) :
    eligibleToEnrol ca a = false := by
  unfold eligibleToEnrol
  have : decide (ca ≤ a.ageAtAug31) = false := by simp; omega
  simp [this, hm, hr, hs]

/-! ## Art. 11 — alteração dos regimes de frequência -/

/-- Source: Portaria 242/2012 [decreto] art. 11 n.os 1–2 (vigor 1900-01-01). A request to move to non-attendance in a discipline may be granted if grounded on relevant, proven circumstances and the unjustified-absence limit of the Estatuto do Aluno is not exceeded. -/
def toNonAttendanceAllowed (relevantProvenGrounds : Bool) (unjustifiedAbsences limit : Nat) : Bool :=
  relevantProvenGrounds && decide (unjustifiedAbsences ≤ limit)

/-- Source: Portaria 242/2012 [decreto] art. 11 n.os 1, 3 (vigor 1900-01-01). Move back to attendance: only up to the 5th day after the start of a school period, and only if there is a vacancy. -/
def toAttendanceAllowed (relevantProvenGrounds : Bool) (periodStart request : Date) (vacancy : Bool) : Bool :=
  relevantProvenGrounds && decide (request ≤ periodStart.addDays 5) && vacancy

/-- Source: Portaria 242/2012 [decreto] art. 11 n.º 4 (vigor 1900-01-01). A student who switched to non-attendance in a discipline and abandoned it may not enrol in it under attendance in the following school year. -/
def barredFromAttendanceNextYear (switchedToNonAttendance abandoned : Bool)
    (switchYear enrolYear : Nat) : Bool :=
  switchedToNonAttendance && abandoned && enrolYear == switchYear + 1

/-! ## Art. 12 — avaliação diagnóstica globalizante -/

/-- Source: Portaria 242/2012 [decreto] art. 12 n.º 3 (vigor 1900-01-01). May sit the diagnostic test: aged 18 or more, or aged 16 by 31 August, authorised by the guardian and without the 3.º ciclo. -/
def mayCandidateDiagnostic (age ageAtAug31 : Nat) (guardianAuthorises completed3rdCycle : Bool) : Bool :=
  decide (18 ≤ age) || (decide (16 ≤ ageAtAug31) && guardianAuthorises && !completed3rdCycle)

/-- Source: Portaria 242/2012 [decreto] art. 12 n.º 14 (vigor 1900-01-01). Maximum duration of the written diagnostic test: 90 minutes plus 30 minutes' tolerance. -/
def diagnosticTestMaxMinutes : Nat := 90 + 30

/-- Source: Portaria 242/2012 [decreto] art. 12 n.º 18 (vigor 1900-01-01). An Apto obtained in school year `obtained` is valid in school year `y` for two school years including the one obtained, regardless of enrolment. -/
def aptoValid (obtained y : Nat) : Bool := obtained ≤ y && y ≤ obtained + 1

/-- Source: Portaria 242/2012 [decreto] art. 12 n.os 19–20 (vigor 1900-01-01). Registration for the diagnostic test takes place in July or August. -/
def diagnosticRegistrationOpen (d : Date) : Bool := d.m == 7 || d.m == 8

/-- Source: Portaria 242/2012 [decreto] art. 12 n.º 20 (vigor 1900-01-01). The diagnostic test takes place in September. -/
def diagnosticTestMonthOk (d : Date) : Bool := d.m == 9

theorem apto_valid_exactly_two_years (o y : Nat) :
    aptoValid o y = true ↔ (y = o ∨ y = o + 1) := by
  unfold aptoValid; simp; omega

/-! ## Art. 15 — avaliação sumativa interna, regime não presencial -/

/-- Source: Portaria 242/2012 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Assessment seasons fall in January, April and June or July. -/
def assessmentMonthOk (m : Nat) : Bool := m == 1 || m == 4 || m == 6 || m == 7

/-- Source: Portaria 242/2012 [decreto] art. 15 n.º 4 (vigor 1900-01-01). At most one assessment test per discipline in each season. -/
def maxTestsPerDisciplinePerSeason : Nat := 1

/-- Source: Portaria 242/2012 [decreto] art. 15 n.os 6–7 (vigor 1900-01-01). The deposit is returned after the test, unless the student missed it without justification (then it is school revenue). -/
def depositReturned (attended absenceJustified : Bool) : Bool := attended || absenceJustified

/-- Source: Portaria 242/2012 [decreto] art. 15 n.os 8, 10 (vigor 1900-01-01). A test covers one module or the three modules of a year; a three-module test counts 3 times in the discipline's final classification. -/
def testWeight (threeModules : Bool) : Nat := if threeModules then 3 else 1

/-- Kinds of test (n.º 11). -/
inductive TestForm | escrita | oral | pratica | escritaComPratica
  deriving DecidableEq, Repr

/-- Source: Portaria 242/2012 [decreto] art. 15 n.º 13 (vigor 1900-01-01). Allowed duration range (min, max) in minutes, by form and number of modules. -/
def durationRange : TestForm → (threeModules : Bool) → Nat × Nat
  | .pratica, _ => (90, 180)
  | .escritaComPratica, _ => (90, 180)
  | .escrita, true => (135, 135)
  | .escrita, false => (90, 90)
  | .oral, _ => (15, 25)

/-- Source: Portaria 242/2012 [decreto] art. 15 n.º 12 (vigor 1900-01-01). Português and foreign languages require both a written and an oral test. -/
def requiredForms (languageOrPortuguese : Bool) : List TestForm :=
  if languageOrPortuguese then [.escrita, .oral] else []

/-- Round-half-up of the arithmetic mean of a non-empty list of grades (0–20). -/
def meanRounded (gs : List Nat) : Nat := (2 * gs.foldl (· + ·) 0 + gs.length) / (2 * gs.length)

/-- Source: Portaria 242/2012 [decreto] art. 15 n.os 14–15 (vigor 1900-01-01). Pass in a non-attendance assessment made of one or more tests: rounded simple mean ≥ 10 and no test below 8. -/
def nonAttendancePass (gs : List Nat) : Bool :=
  !gs.isEmpty && decide (10 ≤ meanRounded gs) && gs.all (fun g => decide (8 ≤ g))

/-- A single test passes iff its grade is at least 10 (n.º 14). -/
theorem single_test_pass (g : Nat) : nonAttendancePass [g] = true ↔ 10 ≤ g := by
  simp [nonAttendancePass, meanRounded]
  constructor
  · intro h; omega
  · intro h; omega

/-- The floor of 8 bites: a mean of 10 with one test at 7 fails, while 12 and 8 passes. -/
theorem floor_eight_cliff : nonAttendancePass [13, 7] = false ∧ nonAttendancePass [12, 8] = true := by decide

/-- The rounding helps: 9.5 rounds to 10, so tests 11 and 8 pass. -/
theorem rounding_lifts_9_5 : nonAttendancePass [11, 8] = true := by decide

/-! ## Art. 16 — reapreciação de provas, regime não presencial -/

/-- Source: Portaria 242/2012 [decreto] art. 16 n.os 1–2 (vigor 1900-01-01). A consultation request is admissible iff the test is on paper and filed within 5 business days after publication of the grade. -/
def consultationRequestTimely (paperTest : Bool) (businessDaysAfterPublication : Nat) : Bool :=
  paperTest && decide (businessDaysAfterPublication ≤ 5)

/-- Source: Portaria 242/2012 [decreto] art. 16 n.º 4 (vigor 1900-01-01). The director must give access to the test within 5 business days of receiving the request. -/
def consultationGrantedInTime (businessDaysAfterReceipt : Nat) : Bool :=
  decide (businessDaysAfterReceipt ≤ 5)

/-- Source: Portaria 242/2012 [decreto] art. 16 n.º 6 (vigor 1900-01-01). The reasoned re-appraisal request is due within 3 business days after the test was made available. -/
def reappraisalRequestTimely (businessDaysAfterAccess : Nat) (reasoned : Bool) : Bool :=
  reasoned && decide (businessDaysAfterAccess ≤ 3)

/-- Source: Portaria 242/2012 [decreto] art. 16 n.os 6, 9 (vigor 1900-01-01). A deposit is due unless the request is grounded exclusively on an error in summing the marks. -/
def depositDue (onlySumError : Bool) : Bool := !onlySumError

/-- Source: Portaria 242/2012 [decreto] art. 16 n.º 10 (vigor 1900-01-01). The deposit is refunded iff the re-appraised grade is higher than the initial one; otherwise it becomes school revenue. -/
def depositRefunded (initial reappraised : Nat) : Bool := decide (initial < reappraised)

/-- A re-appraisal that leaves the grade unchanged (or lowers it) costs the student the deposit. -/
theorem no_improvement_forfeits (i r : Nat) (h : r ≤ i) : depositRefunded i r = false := by
  simp [depositRefunded]; omega

/-! ## Art. 19 — critérios de avaliação -/

/-- Source: Portaria 242/2012 [decreto] art. 19 n.º 4 (vigor 1900-01-01). A student passes a discipline iff the final classification is at least 10 valores. -/
def disciplinePassed (finalGrade : Nat) : Bool := decide (10 ≤ finalGrade)

/-- The non-attendance single-test pass mark (art. 15 n.º 14) coincides with the discipline pass mark (art. 19 n.º 4). -/
theorem pass_marks_agree (g : Nat) : nonAttendancePass [g] = disciplinePassed g := by
  cases h : disciplinePassed g
  · have : ¬ 10 ≤ g := by simpa [disciplinePassed] using h
    cases h2 : nonAttendancePass [g]
    · rfl
    · exact absurd ((single_test_pass g).1 h2) this
  · have : 10 ≤ g := by simpa [disciplinePassed] using h
    exact (single_test_pass g).2 this

/-! ## Art. 23 — conselho de turma -/

/-- Source: Portaria 242/2012 [decreto] art. 23 n.º 4 (vigor 1900-01-01). Maximum postponement, in hours, when a member is unexpectedly absent. -/
def maxPostponementHours : Nat := 48

/-- Source: Portaria 242/2012 [decreto] art. 23 n.os 4–5 (vigor 1900-01-01). The council may meet without a member only if the absence is presumably long; otherwise it postpones (at most 48 h). -/
def mayMeetWithoutMember (absencePresumablyLong : Bool) : Bool := absencePresumablyLong

/-- Outcome of a binary vote. -/
inductive VoteOutcome | approved | rejected
  deriving DecidableEq, Repr

/-- Source: Portaria 242/2012 [decreto] art. 23 n.os 8–10 (vigor 1900-01-01). Nominal vote, no abstention: every member votes; absolute majority decides; on a tie the president's casting vote decides. -/
def councilVote (yes no : Nat) (presidentYes : Bool) : VoteOutcome :=
  if 2 * yes > yes + no then .approved
  else if 2 * no > yes + no then .rejected
  else if presidentYes then .approved else .rejected

/-- Source: Portaria 242/2012 [decreto] art. 23 n.º 9 (vigor 1900-01-01). A vote is valid only if every member voted (no abstention). -/
def voteValid (members yes no : Nat) : Bool := yes + no == members

/-- With no abstention and the casting vote, a tie goes the president's way and a majority is never overridden. -/
theorem council_always_decides (y n : Nat) (p : Bool) :
    (y > n → councilVote y n p = .approved) ∧ (n > y → councilVote y n p = .rejected) ∧
    (y = n → councilVote y n p = (if p then .approved else .rejected)) := by
  refine ⟨fun h => ?_, fun h => ?_, fun h => ?_⟩
  · simp [councilVote]; intro; omega
  · have h1 : ¬ (2 * y > y + n) := by omega
    have h2 : 2 * n > y + n := by omega
    simp only [councilVote, if_neg h1, if_pos h2]
  · subst h
    have h1 : ¬ (2 * y > y + y) := by omega
    simp only [councilVote, if_neg h1]

/-! ## Art. 25 — revisão das deliberações do conselho de turma -/

/-- Source: Portaria 242/2012 [decreto] art. 25 n.os 2–3 (vigor 1900-01-01). A review request is admitted iff it is reasoned and filed within 5 business days of posting the grades; otherwise it is liminarily rejected. -/
def reviewAdmitted (reasoned : Bool) (businessDaysAfterPosting : Nat) : Bool :=
  reasoned && decide (businessDaysAfterPosting ≤ 5)

/-- Source: Portaria 242/2012 [decreto] art. 25 n.º 4 (vigor 1900-01-01). The extraordinary council must be convened within 5 business days of accepting the request. -/
def councilConvenedInTime (businessDaysAfterAcceptance : Nat) : Bool :=
  decide (businessDaysAfterAcceptance ≤ 5)

/-- Source: Portaria 242/2012 [decreto] art. 25 n.os 6–7 (vigor 1900-01-01). If the council keeps its decision the case goes to the conselho pedagógico; the decision must be notified within 30 business days of receipt of the request. -/
def goesToPedagogicalCouncil (councilMaintains : Bool) : Bool := councilMaintains

/-- Source: Portaria 242/2012 [decreto] art. 25 n.º 7 (vigor 1900-01-01). The decision is notified in time iff within 30 business days of receipt of the request. -/
def reviewNotifiedInTime (businessDaysAfterReceipt : Nat) : Bool := decide (businessDaysAfterReceipt ≤ 30)

/-- Source: Portaria 242/2012 [decreto] art. 25 n.º 8 (vigor 1900-01-01). Hierarchical appeal to the minister is timely iff filed within 5 business days of receiving the answer. -/
def appealTimely (businessDaysAfterAnswer : Nat) : Bool := decide (businessDaysAfterAnswer ≤ 5)

/-! ## Art. 27 — classificação final para prosseguimento de estudos -/

/-- Source: Portaria 242/2012 [decreto] art. 27 n.º 1 (vigor 2025-01-30). CFCEPE = (7,5 × CFC + 2,5 × CE)/10 rounded half-up, CFC and CE on 0–200 (CFC from tenths, CE rounded mean of the exams). -/
def cfcepe (cfc ce : Nat) : Nat := (3 * cfc + ce + 2) / 4

/-- Source: Portaria 242/2012 [decreto] art. 27 n.º 2 (vigor 2025-01-30). For a student who had already concluded a secondary course, CFCEPE is the rounded mean of the national exams alone. -/
def cfcepePriorGraduate (ce : Nat) : Nat := ce

/-- Source: Portaria 242/2012 [decreto] art. 27 n.os 1, 2, 3 (vigor 2025-01-30). CFCEPE applicable to a student: n.º 2 for prior graduates, n.º 1 for students under DL 139/2012 art. 29 n.º 2 b); `none` otherwise. -/
def cfcepeFor (priorGraduate underArt29_2b : Bool) (cfc ce : Nat) : Option Nat :=
  if priorGraduate then some (cfcepePriorGraduate ce)
  else if underArt29_2b then some (cfcepe cfc ce)
  else none

/-- Source: Portaria 242/2012 [decreto] art. 27 n.º 4 (vigor 2025-01-30). Certification for higher-education access requires CFCEPE ≥ 95. -/
def certifiable (v : Nat) : Bool := decide (95 ≤ v)

/-- Source: Portaria 242/2012 [decreto] art. 27 n.º 5 (vigor 2025-01-30). Number of two-year specific disciplines whose national exam the student chooses: two, or one when the student opts for the Filosofia exam. -/
def specificExamsChosen (optsFilosofia : Bool) : Nat := if optsFilosofia then 1 else 2

/-- The weighted value lies between the two inputs. -/
theorem cfcepe_between (a b : Nat) :
    min a b ≤ cfcepe a b ∧ cfcepe a b ≤ max a b := by
  unfold cfcepe
  constructor
  · rcases Nat.le_total a b with h | h
    · rw [Nat.min_eq_left h]; omega
    · rw [Nat.min_eq_right h]; omega
  · rcases Nat.le_total a b with h | h
    · rw [Nat.max_eq_right h]; omega
    · rw [Nat.max_eq_left h]; omega

theorem cfcepe_monotone (a a' b b' : Nat) (ha : a ≤ a') (hb : b ≤ b') :
    cfcepe a b ≤ cfcepe a' b' := by
  unfold cfcepe; omega

/-- With CFC = 100 (10 valores), an exam mean of 78 suffices for certification; 77 does not. -/
theorem cfcepe_threshold_at_cfc100 :
    certifiable (cfcepe 100 78) = true ∧ certifiable (cfcepe 100 77) = false := by decide

/-- Under n.º 2 the exam mean alone must reach 95: the same 100/78 student is not certifiable. -/
theorem prior_graduate_needs_ce95 (cfc ce : Nat) (u : Bool) :
    (cfcepeFor true u cfc ce).map certifiable = some (decide (95 ≤ ce)) := rfl

/-! ## Art. 28 — situações especiais de classificação -/

/-- Source: Portaria 242/2012 [decreto] art. 28 n.º 1 (vigor 1900-01-01). With fewer than six complete weeks of classes in a module, the student may be passed without a classification. -/
def mayPassUnclassified (completeWeeksTaught : Nat) : Bool := decide (completeWeeksTaught < 6)

/-- Source: Portaria 242/2012 [decreto] art. 28 n.os 1–2 (vigor 1900-01-01). A module counts for the discipline's final classification iff it was classified (an unclassified pass is excluded unless later repeated or sat in the non-attendance tests). -/
def moduleCountsForFinal (completeWeeksTaught : Nat) (passedUnclassified obtainedClassificationLater : Bool) : Bool :=
  !(mayPassUnclassified completeWeeksTaught && passedUnclassified) || obtainedClassificationLater

/-! ## Art. 30 — regime transitório -/

/-- Source: Portaria 242/2012 [decreto] art. 30 n.º 1 (vigor 1900-01-01). A student who entered by 2011/2012 and has not concluded may, in school year `y` up to 2014/2015, choose between the new plan and the old one. -/
def mayChoosePlan (entryYear y : Nat) : Bool := entryYear ≤ 2011 && 2012 ≤ y && y ≤ 2014

/-- Source: Portaria 242/2012 [decreto] art. 30 n.º 2 (vigor 1900-01-01). From 2015/2016 students are compulsorily in the new plans. -/
def compulsorilyNewPlan (y : Nat) : Bool := decide (2015 ≤ y)

/-- Source: Portaria 242/2012 [decreto] art. 30 n.º 4 (vigor 1900-01-01). Students who entered by 2011/2012, opted for the new plans and passed TIC may count TIC as complement of curriculum. -/
def ticAsComplement (entryYear : Nat) (optedNewPlan passedTIC : Bool) : Bool :=
  decide (entryYear ≤ 2011) && optedNewPlan && passedTIC

/-- For a transitional student, from 2012/2013 on, every school year is either in the choice window or under compulsory integration, never both. -/
theorem transition_no_gap_no_overlap (e y : Nat) (he : e ≤ 2011) (hy : 2012 ≤ y) :
    (mayChoosePlan e y = true) ≠ (compulsorilyNewPlan y = true) := by
  simp [mayChoosePlan, compulsorilyNewPlan]
  omega

end Law.Acts.Portaria_242_2012.P007
