import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 550-E/2004 (ensino recorrente de nível secundário), batch 007: enrolment, change of attendance
# mode, avaliação diagnóstica globalizante, non-presential summative assessment, reappraisal of tests,
# pass threshold, class council voting, review of council deliberations, modules with too few classes

## Validity
Portaria 242/2012 [decreto] art. 32 revoked Portaria 550-E/2004, with effect from the school year
2012-2013 (art. 31). This module formalizes the text before the revocation. Under art. 30 n.º 1
b), students enrolled up to 2011/2012 could finish on the study plan they had begun, an option
open until 2014/2015; from 2015/2016 all follow the new plans (n.º 2).

## Articles formalized
Portaria 550-E/2004 [decreto] arts. 10 (enrolment requirements and deadline), 12 (change of attendance mode),
16 (avaliação diagnóstica globalizante: candidacy, panel, posting of matrices, duration, validity, calendar),
20 (non-presential summative assessment: one test per epoch, module coverage, sequential capitalisation,
deposit, durations, pass rule), 26 (consultation and reappraisal of tests: deadlines, deposit, refund, n.º 15
no-fail rule), 29 n.ºs 4–5 (module pass ≥ 10, no rounding), 33 (class council: voting, casting vote,
postponement ≤ 48 h, scale 0–20), 35 (review of council deliberations: deadlines, appeal), 37 (module with fewer
than six full weeks of classes).

Triaged: art. 3 (organisational: composition of curricula; the "referencial de três anos" is descriptive).

## Modelling choices and readings
* Day numbers are `Law.Date.toDays`; "dias úteis" are counted with `Law.Prazos.addC C.biz` (start day excluded,
  holidays from the calendar `C`). The portaria fixes no counting rule; for art. 35 n.º 2 "a contar da data da
  afixação" the start day is also excluded (CPA reading), noted.
* Art. 10 n.º 1 a): the minimum age "estabelecida na lei" is a parameter. "Ter completado" = age ≥ minimum.
  Art. 10 n.º 6 "até ao dia 31 de Dezembro" is inclusive; the school year is identified by its starting
  calendar year (Dec 31 of that year).
* Art. 12 n.º 2 "não tenham ultrapassado o limite de faltas injustificadas" (limit from Lei 30/2002, a parameter):
  absences ≤ limit. N.º 3 "até ao 5.º dia após o início" is counted in calendar days (start + 5, inclusive).
  N.º 1 "circunstâncias relevantes, devidamente comprovadas" is a `Bool` input.
* Art. 20: test grades are integer valores; n.º 18 "média aritmética simples ... arredondada às unidades" is read as
  rounding half up. A single test passes at ≥ 10 (n.º 17). Module numbering: by n.º 8, year `k` (0-based) of a
  discipline covers modules 3k+1, 3k+2, 3k+3.
* Art. 20 n.º 18 rounds the mean while art. 29 n.º 5 forbids rounding the instruments of a module's final grade:
  they differ at a mean of 9,5 (`rounding_readings_differ`). Art. 20 is the specific rule for the non-presential
  mode, so this is a note, not a finding.
* Art. 26 n.º 15: "a classificação final da reapreciação será a mínima necessária para garantir a aprovação" is
  10 for a single-test assessment (art. 20 n.º 17); for multi-test assessments the minimum depends on n.º 18 and is
  not modelled. Combined with n.º 10, the deposit is never refunded when a passed student is lowered
  (`no_refund_when_lowered`).
* Art. 33 n.ºs 9–11: everyone votes, no abstention; "maioria absoluta" of the votes cast (= of members, since all
  vote); tie decided by the president's casting vote. With an odd number of members the casting vote is never used
  (`odd_no_casting`).
* Art. 35 n.º 9: appeal admissible only when based on "vício de forma" (`Bool`), within 5 business days of receipt.
* Art. 37: "pode ser aprovado sem atribuição de classificação" is discretionary (`Bool` input); such modules are
  dropped from the list used for the discipline's final classification.

## Findings
None.

## Left out
Art. 10 n.ºs 4–5 (choice of mode, documents: modelled only as a `Bool` "documents presented"); art. 16 n.ºs 1,
3–7, 9–10, 12, 14–16 (content of the interview and test, records); art. 20 n.ºs 1, 9–11, 13–15, 19–24 except the
listed rules; art. 26 n.ºs 5, 7–8, 11–14, 16 (procedure, competence); art. 29 n.ºs 1–3; art. 33 n.ºs 1–3, 5–6, 8,
12 (composition, competence); art. 35 n.ºs 5–7, 10 (procedure). Art. 33 n.º 3 cites art. 19 n.ºs 8–9 (read:
n.º 8 formalises assessment in the council, n.º 9 records grades), consistent.
-/

namespace Law.Acts.Portaria_550_E_2004.P007

open Law Law.Prazos

/-! ## Art. 10 — enrolment -/

/-- Previous qualification of a candidate. -/
inductive Qualif where
  | below9          -- without the 9.º ano or equivalent
  | ninth           -- 9.º ano or equivalent
  | dl74Course      -- holder of a curso científico-humanístico / tecnológico (DL 74/2004) or artístico especializado
  | other12th       -- 12.º ano or equivalent outside DL 74/2004
  deriving DecidableEq, Repr

/-- Inputs of an enrolment request. -/
structure Enrolment where
  age : Nat
  qualif : Qualif
  adgApto : Bool          -- Apto in the avaliação diagnóstica globalizante (art. 16), still valid
  sameCourseNewSubjectsOrNewCourse : Bool  -- n.º 3 a): new subjects of the homonymous course, or a new course
  courseNotIdentical : Bool                -- n.º 3 b): new course "considerado não idêntico" to the one completed
  documentsPresented : Bool                -- n.º 5
  date : Date
  schoolYear : Nat                          -- starting calendar year of the school year

/-- Source: Portaria 550-E/2004 [decreto] art. 10 n.ºs 1–3 (vigor 1900-01-01). Substantive admissibility: minimum
legal age (parameter) and the 9.º ano, or Apto in the ADG for those without it (n.º 2), or the n.º 3 cases. -/
def qualifies (minAge : Nat) (e : Enrolment) : Bool :=
  decide (minAge ≤ e.age) &&
  (match e.qualif with
   | .ninth => true
   | .below9 => e.adgApto
   | .dl74Course => e.sameCourseNewSubjectsOrNewCourse
   | .other12th => e.courseNotIdentical)

/-- Source: Portaria 550-E/2004 [decreto] art. 10 n.ºs 5–6 (vigor 1900-01-01). The enrolment takes effect only with
the supporting documents and is made until 31 December (inclusive) of the school year's starting year. -/
def enrolmentValid (minAge : Nat) (e : Enrolment) : Bool :=
  qualifies minAge e && e.documentsPresented &&
  decide (e.date.toDays ≤ (Date.mk e.schoolYear 12 31).toDays)

/-- Without the 9.º ano, only the ADG opens enrolment. -/
theorem below9_needs_adg (minAge : Nat) (e : Enrolment) (h : e.qualif = .below9)
    (hv : enrolmentValid minAge e = true) : e.adgApto = true := by
  simp [enrolmentValid, qualifies, h] at hv; exact hv.1.1.2

/-! ## Art. 12 — change of attendance mode -/

/-- Source: Portaria 550-E/2004 [decreto] art. 12 n.ºs 1–2 (vigor 1900-01-01). Transition to non-presential
attendance in a subject: substantiated relevant grounds and unjustified absences not above the legal limit
(Lei 30/2002, parameter). -/
def mayGoNonPresential (absenceLimit : Nat) (groundsProven : Bool) (unjustifiedAbsences : Nat) : Bool :=
  groundsProven && decide (unjustifiedAbsences ≤ absenceLimit)

/-- Source: Portaria 550-E/2004 [decreto] art. 12 n.ºs 1, 3 (vigor 1900-01-01). Transition to presential
attendance: only until the 5th day after the start of each term, and only if there is a vacancy. -/
def mayGoPresential (groundsProven vacancy : Bool) (termStart request : Date) : Bool :=
  groundsProven && vacancy && decide (request.toDays ≤ termStart.toDays + 5)

/-- Source: Portaria 550-E/2004 [decreto] art. 12 n.º 4 (vigor 1900-01-01). A student who moved to non-presential
in a subject and abandoned it cannot enrol presentially in that subject the following school year. -/
def mayEnrolPresentialNextYear (movedToNonPresential abandoned : Bool) : Bool :=
  !(movedToNonPresential && abandoned)

/-! ## Art. 16 — avaliação diagnóstica globalizante -/

/-- Basic-education stage completed. -/
inductive Basic where
  | none | cycle1 | cycle2 | cycle3
  deriving DecidableEq, Repr

/-- Source: Portaria 550-E/2004 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Candidates: aged 18 or more, with the
2.º ciclo (or equivalent) and without the 3.º ciclo. -/
def adgCandidate (age : Nat) (b : Basic) : Bool :=
  decide (18 ≤ age) && b == .cycle2

/-- Source: Portaria 550-E/2004 [decreto] art. 16 n.º 8 (vigor 1900-01-01). Matrix and test drafted by at least
three teachers of different subjects, one of them of Português (`subjects` lists the subject of each teacher,
`portugues` is the code of Português). -/
def adgPanelOk (subjects : List Nat) (portugues : Nat) : Bool :=
  decide (3 ≤ subjects.length) && subjects.Nodup && subjects.contains portugues

/-- Source: Portaria 550-E/2004 [decreto] art. 16 n.º 11 (vigor 1900-01-01). Matrices posted at least 15 days
before the test. (Same rule for non-presential tests: art. 20 n.º 21.) -/
def matrixPostedInTime (posted test : Date) : Bool :=
  decide (posted.toDays + 15 ≤ test.toDays)

/-- Source: Portaria 550-E/2004 [decreto] art. 16 n.º 13 (vigor 1900-01-01). Written ADG test: 120 minutes plus
30 minutes of tolerance (maximum total). -/
def adgMaxMinutes : Nat := 120 + 30

/-- Source: Portaria 550-E/2004 [decreto] art. 16 n.ºs 17–19 (vigor 1900-01-01). Calendar: registration in July or
August, test in September; Apto is valid for two school years including the one in which it was obtained. -/
def adgRegistrationOk (d : Date) : Bool := d.m == 7 || d.m == 8
/-- See `adgRegistrationOk`. Source: Portaria 550-E/2004 [decreto] art. 16 n.º 19 (vigor 1900-01-01). -/
def adgTestMonthOk (d : Date) : Bool := d.m == 9
/-- See `adgRegistrationOk`. Source: Portaria 550-E/2004 [decreto] art. 16 n.º 17 (vigor 1900-01-01). -/
def adgValidFor (obtainedSchoolYear schoolYear : Nat) : Bool :=
  decide (obtainedSchoolYear ≤ schoolYear ∧ schoolYear ≤ obtainedSchoolYear + 1)

/-- The ADG candidates are exactly people lacking the 9.º ano (art. 10 n.º 2 route): no 3.º ciclo holder
qualifies. -/
theorem adg_excludes_cycle3 (age : Nat) : adgCandidate age .cycle3 = false := by
  simp [adgCandidate]

/-! ## Art. 20 — summative assessment in the non-presential mode -/

/-- What a test covers (n.º 8): one module, or the three modules of school year `k` (0-based). -/
inductive Coverage where
  | single (m : Nat)
  | yearBlock (k : Nat)
  deriving DecidableEq, Repr

/-- Modules covered (modules numbered from 1; year `k` covers 3k+1..3k+3). -/
def Coverage.modules : Coverage → List Nat
  | .single m => [m]
  | .yearBlock k => [3*k+1, 3*k+2, 3*k+3]

/-- Source: Portaria 550-E/2004 [decreto] art. 20 n.ºs 2, 8 (vigor 2006-08-14). Capitalisation is sequential: a
test is admissible only if every module before the first covered one is already capitalised (`capitalised` =
number of consecutive modules already capitalised from module 1), and nothing covered is already capitalised. -/
def sequentialOk (capitalised : Nat) (c : Coverage) : Bool :=
  match c with
  | .single m => m == capitalised + 1
  | .yearBlock k => 3 * k == capitalised

/-- Source: Portaria 550-E/2004 [decreto] art. 20 n.ºs 3–4 (vigor 2006-08-14). Epochs in January, April and June or
July; at most one test per epoch and per subject (`testsThisEpoch` = tests already taken in that subject). -/
def epochOk (month testsThisEpoch : Nat) : Bool :=
  (month == 1 || month == 4 || month == 6 || month == 7) && testsThisEpoch == 0

/-- Source: Portaria 550-E/2004 [decreto] art. 20 n.ºs 6–7 (vigor 2006-08-14). The deposit is returned after the
test; it is forfeited (school's own revenue) only on an unjustified absence. -/
def depositReturned (attended justifiedAbsence : Bool) : Bool := attended || justifiedAbsence

/-- Forms of test (n.º 11). -/
inductive Form where
  | written | oral | practical | writtenPractical | project | pat | paa
  deriving DecidableEq, Repr

/-- Source: Portaria 550-E/2004 [decreto] art. 20 n.º 16 (vigor 2006-08-14). Admissible duration in minutes
(min, max) by form and number of modules covered (written: 135 for three modules, 90 for one). -/
def durationRange : Form → Nat → Nat × Nat
  | .practical, _ | .writtenPractical, _ => (90, 180)
  | .written, 3 => (135, 135)
  | .written, _ => (90, 90)
  | .project, _ => (30, 45)
  | .pat, _ | .paa, _ => (0, 45)
  | .oral, _ => (15, 25)

/-- Source: Portaria 550-E/2004 [decreto] art. 20 n.º 12 (vigor 2006-08-14). Português and foreign languages
require both a written and an oral test. -/
def formsOk (isLanguage : Bool) (forms : List Form) : Bool :=
  !isLanguage || (forms.contains .written && forms.contains .oral)

/-- Rounding half up of `sum / k` to units. -/
def roundMean (sum k : Nat) : Nat := (2 * sum + k) / (2 * k)

/-- Source: Portaria 550-E/2004 [decreto] art. 20 n.ºs 17–18 (vigor 2006-08-14). Pass: a single test ≥ 10
valores; several tests: rounded simple mean ≥ 10 and no test below 8. -/
def nonPresentialPass : List Nat → Bool
  | [] => false
  | [g] => decide (10 ≤ g)
  | gs => decide (10 ≤ roundMean gs.sum gs.length) && gs.all (fun g => decide (8 ≤ g))

/-- The 8-valor floor is a cliff: 20 and 7 (mean 13,5) fail. -/
theorem floor_cliff : nonPresentialPass [20, 7] = false := by decide

/-- Rounding lets a 9 pass alongside a 10 (mean 9,5 → 10). -/
theorem rounding_rescue : nonPresentialPass [10, 9] = true := by decide

/-! ## Art. 29 — pass threshold without rounding -/

/-- Source: Portaria 550-E/2004 [decreto] art. 29 n.ºs 4–5 (vigor 2006-08-14). A module (or the área não
disciplinar, PAT, PAA) is passed with a final grade ≥ 10, the grade `num/den` (den > 0) not being rounded. -/
def modulePass (num den : Nat) : Bool := decide (10 * den ≤ num)

/-- Art. 29 n.º 5 (no rounding) and art. 20 n.º 18 (rounded mean) differ at a mean of 9,5. -/
theorem rounding_readings_differ :
    modulePass 19 2 = false ∧ nonPresentialPass [10, 9] = true := by decide

/-! ## Art. 26 — consultation and reappraisal of non-presential tests -/

/-- Source: Portaria 550-E/2004 [decreto] art. 26 n.ºs 2, 4, 6 (vigor 1900-01-01). Successive deadlines of two
business days: consultation request after publication; school grants consultation after receipt; reasoned
reappraisal request after the consultation. Last admissible day from a given day. -/
def twoBizDays (C : Cal) (from_ : Nat) : Nat := addC C.biz from_ 2

/-- Grounds of reappraisal (n.º 7). -/
inductive Ground where
  | scientific | criteria | procedural | sumError
  deriving DecidableEq, Repr

/-- Source: Portaria 550-E/2004 [decreto] art. 26 n.ºs 1, 3, 6, 9 (vigor 1900-01-01). Only tests with a paper
record or three-dimensional work; one test per request; a deposit is due unless the only ground is an error in
the sum of marks. -/
def depositDue (grounds : List Ground) : Bool := !(grounds.all (· == .sumError) && !grounds.isEmpty)

/-- Source: Portaria 550-E/2004 [decreto] art. 26 n.º 15 (vigor 1900-01-01). Final grade after reappraisal: the
proposed grade, except that a student passed on the initial grade (≥ 10) cannot fail: then the grade is the
minimum pass, 10. -/
def reappraisedGrade (initial proposed : Nat) : Nat :=
  if 10 ≤ initial ∧ proposed < 10 then 10 else proposed

/-- Source: Portaria 550-E/2004 [decreto] art. 26 n.º 10 (vigor 1900-01-01). The deposit is refunded only if the
reappraised grade is higher than the initial one. -/
def depositRefunded (initial proposed : Nat) : Bool := decide (initial < reappraisedGrade initial proposed)

/-- Reappraisal never fails a student who had passed. -/
theorem reappraisal_keeps_pass (i p : Nat) (h : 10 ≤ i) : 10 ≤ reappraisedGrade i p := by
  unfold reappraisedGrade; split <;> omega

/-- When a passed student is lowered, the deposit is kept, even if the floor of n.º 15 applies. -/
theorem no_refund_when_lowered (i p : Nat) (h : 10 ≤ i) (hp : p ≤ i) : depositRefunded i p = false := by
  simp [depositRefunded, reappraisedGrade]; split <;> omega

/-! ## Art. 33 — class council -/

/-- Source: Portaria 550-E/2004 [decreto] art. 33 n.º 7 (vigor 1900-01-01). Summative assessment scale 0–20. -/
def gradeInScale (g : Nat) : Bool := decide (g ≤ 20)

/-- Source: Portaria 550-E/2004 [decreto] art. 33 n.ºs 9–11 (vigor 1900-01-01). Vote with all `members` voting
(no abstention), `yes` in favour: absolute majority decides; a tie is decided by the president's casting vote. -/
def councilApproves (members yes : Nat) (presidentYes : Bool) : Bool :=
  if 2 * yes > members then true
  else if 2 * yes < members then false
  else presidentYes

/-- With an odd number of members the casting vote never matters. -/
theorem odd_no_casting (m y : Nat) (h : m % 2 = 1) :
    councilApproves m y true = councilApproves m y false := by
  unfold councilApproves; split
  · rfl
  · split
    · rfl
    · omega

/-- Source: Portaria 550-E/2004 [decreto] art. 33 n.ºs 4–5 (vigor 1900-01-01). On an unforeseen absence the meeting
is postponed by at most 48 hours; if the absence is presumably long it proceeds with the other members. -/
def postponementOk (presumablyLong : Bool) (postponedHours : Nat) : Bool :=
  if presumablyLong then true else decide (postponedHours ≤ 48)

/-! ## Art. 35 — review of class council deliberations -/

/-- Source: Portaria 550-E/2004 [decreto] art. 35 n.ºs 2–3 (vigor 1900-01-01). The review request is admitted only
if reasoned and filed within 3 business days of the posting of the grades. -/
def reviewAdmitted (C : Cal) (posting filing : Nat) (reasoned : Bool) : Bool :=
  reasoned && decide (filing ≤ addC C.biz posting 3)

/-- Source: Portaria 550-E/2004 [decreto] art. 35 n.ºs 4, 8 (vigor 1900-01-01). Extraordinary council convened
within 5 business days of acceptance; decision notified within 30 business days of receipt. -/
def conveneBy (C : Cal) (acceptance : Nat) : Nat := addC C.biz acceptance 5
/-- See `conveneBy`. Source: Portaria 550-E/2004 [decreto] art. 35 n.º 8 (vigor 1900-01-01). -/
def notifyBy (C : Cal) (receipt : Nat) : Nat := addC C.biz receipt 30

/-- Source: Portaria 550-E/2004 [decreto] art. 35 n.ºs 9–10 (vigor 1900-01-01). Hierarchical appeal to the
regional director only on grounds of vício de forma, within 5 business days of receiving the answer; no further
administrative challenge. -/
def appealAdmitted (C : Cal) (answerReceived filing : Nat) (vicioDeForma : Bool) : Bool :=
  vicioDeForma && decide (filing ≤ addC C.biz answerReceived 5)

/-- The 30-business-day notice deadline always comes after the 5-business-day convening deadline when the request
is accepted on the day of receipt. -/
theorem convene_before_notify (C : Cal) (d : Nat) : conveneBy C d < notifyBy C d :=
  addC_strict C.biz d (by decide)

/-! ## Art. 37 — modules with fewer than six full weeks of classes -/

/-- A module result for the purposes of the subject's final classification. -/
structure ModuleResult where
  fullWeeksTaught : Nat
  approvedWithoutGrade : Bool   -- discretionary option of art. 37 n.º 1
  grade : Nat

/-- Source: Portaria 550-E/2004 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Approval without a grade is possible
only when fewer than six full weeks were taught. -/
def noGradeAllowed (m : ModuleResult) : Bool := decide (m.fullWeeksTaught < 6)

/-- Source: Portaria 550-E/2004 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Modules approved without a grade (where
allowed) are not counted in the subject's final classification. -/
def countedModules (ms : List ModuleResult) : List ModuleResult :=
  ms.filter (fun m => !(m.approvedWithoutGrade && noGradeAllowed m))

/-- A module with six or more full weeks is always counted. -/
theorem six_weeks_counted (ms : List ModuleResult) (m : ModuleResult) (hm : m ∈ ms)
    (h : 6 ≤ m.fullWeeksTaught) : m ∈ countedModules ms := by
  simp [countedModules, noGradeAllowed]; exact ⟨hm, Or.inr h⟩

end Law.Acts.Portaria_550_E_2004.P007
