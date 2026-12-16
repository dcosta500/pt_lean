import Law.Common

/-!
# Portaria 1/2024 (training of driving examiners, instructors and driving-school directors), arts. 2 to 30

## Articles formalized
2 (certification requirements of training entities), 3 (application elements; 10 working days after an approved
inspection), 4 (training manager and pedagogical coordinator; exclusivity; no double role in one action; first aid),
7 (annual report by 31 March), 8 (90 days to cure a lost requirement, else revocation), 9 (sanctions; suspension of at
most one year), 10 (20 trainees, 7 h/day presential or 1 to 4 h/day synchronous distance, 90 % attendance, five-year
file retention), 11 (prior communication 10 / 3 working days; contents; invalidity), 12 (10 working days to report the end
of theory), 13 (examiner theory test: 100 questions, pass at 80; 2 and 10 working days), 14 (30 days to request the
practical test; 30-minute interview and dexterity test), 15 (modes of the specific examiner course), 18 (EU examiners:
request and compensation measures), 19 (November candidacy for supervisors; 2 working days to report), 20 (one-year
window for examiners not in service; categories recovered), 21 (instructor initial course: B licence, 325 = 200 + 125 h,
pedagogy exemption, one year of practice), 22 (instructor theory test; 20 working days for the review), 23 (practical
hours of the instructor course; 8 working days notice to change school), 24 (practical test 90 to 120 minutes; 10 / 30
working days), 27 (update course: 25 h, 90 %, every four years over 70), 28 (revalidation request in the six months before
expiry, elements), 29 (EU instructors: compensation measures and request), 30 (director course: 125 h, certified entity).

## Modelling choices and readings
* Working days ("dias úteis"): Monday to Friday that are not holidays; holidays are a parameter `hol : Date → Bool`
  (the portaria does not list them). The n-th working day after a trigger is `addWorkingDays hol t n`; the trigger day
  itself is not counted. "Antecedência mínima de n dias úteis" (art. 11 n.º 1, art. 23 n.º 4) is read as: the n-th
  working day after the notice falls before the start/change date.
* Calendar-day periods (art. 8, art. 14 n.º 2) use `Date.addDays`; month and year periods use `addMonths` (day clamped to
  the end of the target month). These counting rules are modelling choices: the portaria gives none.
* Entry into force (art. 35, read this session): "30 dias após a data de publicação"; publication 2024-01-02 (DB header),
  hence 2024-02-01. Art. 20 n.º 1: the one-year window starts the next day (2024-02-02); we take its last day as
  2025-02-01.
* Art. 11 n.º 1 "10 e 3 dias úteis, respetivamente" is read as 10 for the communication of a course and 3 for the
  communication of an alteration; no alteration may be communicated later than that.
* Art. 13 / art. 22: the score is the number of right answers (1 value each, 100 questions).
* Art. 2 n.º 1 and the requirements of other acts it cites, "regularmente criadas", "adequado", whether distance training
  is offered, etc. are `Bool` inputs. The content of Lei 45/2012 art. 24 n.º 2 (art. 19) and of Lei 14/2014 art. 53
  (art. 30) was not read and is an input.
* Annex I (instructor initial course) and Annex IV (director course) block hours, read this session, are defined locally
  to check the totals in arts. 21, 23 and 30. Art. 34 n.º 3 (read this session) applies the annexes until the UC/UFCD are
  in the CNQ.

## Findings
* Art. 27 n.º 5 «Os instrutores com mais de 70 anos apenas frequentam o curso de formação de atualização de quatro em
  quatro anos» against art. 28 c) (revalidation request must carry the update-course certificate) and Lei 14/2014 art. 47
  n.º 3 (revalidation «mediante a frequência com aproveitamento de curso de atualização»). After 70 the instructor title
  follows the driving-licence periods (Lei 14/2014 art. 47 n.º 2), and a category B licence is then valid for 2 years
  (DL 138/2012 [anexo] art. 16 n.º 2 c)). So an instructor revalidates every 2 years but, under art. 27 n.º 5, attends the
  course only every 4: at every second revalidation the portaria exempts from the course that the Lei and art. 28 c)
  require (`finding_over70_exempt_but_blocked`). Depends on reading art. 28 c) / Lei art. 47 n.º 3 as requiring a course
  attended for the current revalidation (not a certificate from an earlier cycle).

## Notes (not findings)
* Art. 11 n.º 2 g) speaks of distance teaching "em modo assíncrono", while art. 10 n.º 3 and art. 15 n.º 1 only allow
  synchronous distance training (`asynchronous_never_allowed`): the clause is dead, harmless.
* Art. 23 minima (4 × 25 h + 15 h + 10 h) add up exactly to the 125 practical hours of art. 21 n.º 2 and Annex I
  (`art23_minima_exhaust_125`): any plan within 125 h sits exactly at every minimum.
* Art. 21 n.º 1 lets any holder of a definitive B licence attend the course; Lei 14/2014 art. 37 n.º 1 b) (read this
  session) asks for two years of B only for access to the profession. Different stages, no conflict.
* Art. 22 n.º 5 fixes 20 working days for the IMT to decide a review, art. 24 n.º 3 30 working days; for examiners
  (art. 13 n.º 6, art. 14 n.º 4) no decision deadline is set.
* Art. 27 n.º 3 repeats for the case of Lei 14/2014 art. 47 n.º 5 what art. 47 n.º 3 already requires generally.
* Art. 18 n.º 2 does not say whether the measures can be cumulated (art. 29 n.º 1 says "singular ou cumulativamente");
  we allow any non-empty choice in both.

## Left out
Art. 2 n.º 1 procedure (Portaria 851/2010), art. 3 n.os 3 and 4, art. 4 n.º 1 and n.º 4 a) to c) (duties), art. 9 n.os 1
and 3, art. 10 n.os 1, 2 and 6, art. 11 n.º 4 contents beyond presence, art. 12 n.os 1, 2 and 4, art. 13 n.os 3 and 4,
art. 15 n.º 2, art. 19 n.º 3, art. 21 n.º 3, art. 23 n.os 5 and 6, art. 25 (triaged), art. 27 n.º 1, art. 29 n.º 4 beyond
presence of translations.
-/

namespace Law.Acts.Portaria_1_2024.P013

open Law

/-! ## Calendar helpers -/

/-- Add `k` months, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` months (k ≤ 12 · year), clamping the day. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.y * 12 + (t.m - 1) - k
  let y := m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Working day: Monday–Friday and not a holiday. -/
def isWorkingDay (hol : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !hol t

/-- First working day from `t` on (bounded search). -/
def firstWorkingFrom (hol : Date → Bool) : Date → Nat → Date
  | t, 0 => t
  | t, fuel + 1 => if isWorkingDay hol t then t else firstWorkingFrom hol (t.addDays 1) fuel

/-- The `n`-th working day after `t` (the day `t` itself not counted). -/
def addWorkingDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => firstWorkingFrom hol ((addWorkingDays hol t n).addDays 1) 31

/-- Done within `n` working days of `trigger`. -/
def withinWorkingDays (hol : Date → Bool) (trigger done : Date) (n : Nat) : Bool :=
  decide (done ≤ addWorkingDays hol trigger n)

/-- Notice given at least `n` working days before `start`. -/
def leadWorkingDays (hol : Date → Bool) (notice start : Date) (n : Nat) : Bool :=
  decide (addWorkingDays hol notice n < start)

def noHolidays : Date → Bool := fun _ => false

/-! ## Entry into force (outside the batch) -/

/-- Source: Portaria 1/2024 [decreto] art. 35 (vigor 1900-01-01). Entry into force 30 days after publication (2024-01-02). -/
def publication : Date := ⟨2024, 1, 2⟩
/-- Source: Portaria 1/2024 [decreto] art. 35 (vigor 1900-01-01). "Entra em vigor 30 dias após a data de publicação". -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2024, 2, 1⟩ := by decide +kernel

/-! ## Art. 2 — certification requirements -/

structure EntityFacts where
  followsPortaria851Procedure : Bool   -- n.º 1
  meetsLei45_2012_art31_1 : Bool       -- n.º 1
  meetsLei14_2014_art57_1 : Bool       -- n.º 1
  legalPerson : Bool                   -- n.º 2 a)
  taxAndSocialSecurityRegular : Bool   -- b)
  technicalCapacity : Bool             -- c) (art. 4)
  premises : Bool                      -- d) (art. 5)
  courseModelPerCNQ : Bool             -- e)
  electronicRecords : Bool             -- f)
  qualitySystem : Bool                 -- g)
  trainerUpdating : Bool               -- h)
  updatedMethods : Bool                -- i)
  offersDistance : Bool                -- j) "quando aplicável"
  distanceSupportStaff : Bool          -- j)

/-- Source: Portaria 1/2024 [decreto] art. 2 n.º 1, n.º 2 a)-j) (vigor 1900-01-01). All requirements; j) only with distance training. -/
def art2_certifiable (e : EntityFacts) : Bool :=
  e.followsPortaria851Procedure && e.meetsLei45_2012_art31_1 && e.meetsLei14_2014_art57_1 &&
  e.legalPerson && e.taxAndSocialSecurityRegular && e.technicalCapacity && e.premises &&
  e.courseModelPerCNQ && e.electronicRecords && e.qualitySystem && e.trainerUpdating && e.updatedMethods &&
  (!e.offersDistance || e.distanceSupportStaff)

/-! ## Art. 3 — application -/

structure Application where
  electronic : Bool
  request : Bool             -- a)
  certidaoCode : Bool        -- b)
  criminalRecords : Bool     -- c)
  taxCodes : Bool            -- d)
  competenceDeclaration : Bool -- e)
  staffList : Bool           -- f)
  centreDeclaration : Bool   -- g)

/-- Source: Portaria 1/2024 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Electronic application with every element a)-g). -/
def art3_complete (a : Application) : Bool :=
  a.electronic && a.request && a.certidaoCode && a.criminalRecords && a.taxCodes &&
  a.competenceDeclaration && a.staffList && a.centreDeclaration

/-- Source: Portaria 1/2024 [decreto] art. 3 n.º 2 (vigor 1900-01-01). IMT decides within 10 working days of the approved inspection of the centre. -/
def art3_decisionOnTime (hol : Date → Bool) (inspectionApproved : Bool) (inspection decision : Date) : Bool :=
  inspectionApproved && withinWorkingDays hol inspection decision 10

/-! ## Art. 4 — technical capacity -/

structure Manager where
  higherEducation : Bool
  hasCCP : Bool
  ccpExempt : Bool           -- Portaria 214/2011 art. 2 n.º 2 (input)
  experienceMonths : Nat     -- management/coordination, teaching or training
  entitiesServed : Nat

/-- Source: Portaria 1/2024 [decreto] art. 4 n.º 2 a)-c), n.º 3 (vigor 1900-01-01). Cumulative requirements; two years; one entity only. -/
def art4_managerOk (g : Manager) : Bool :=
  g.higherEducation && (g.hasCCP || g.ccpExempt) && decide (24 ≤ g.experienceMonths) && g.entitiesServed == 1

structure Coordinator where
  higherEducation : Bool
  adequateExperienceOrTraining : Bool
  hasCCP : Bool
  ccpExempt : Bool

/-- Source: Portaria 1/2024 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Pedagogical coordinator requirements. -/
def art4_coordinatorOk (c : Coordinator) : Bool :=
  c.higherEducation && c.adequateExperienceOrTraining && (c.hasCCP || c.ccpExempt)

/-- Source: Portaria 1/2024 [decreto] art. 4 n.º 5 (vigor 1900-01-01). The coordinator may train, but not in the action he coordinates. -/
def art4_coordinatorMayTrain (coordinatesThisAction trainsThisAction : Bool) : Bool :=
  !(coordinatesThisAction && trainsThisAction)

/-- Source: Portaria 1/2024 [decreto] art. 4 n.º 6 (vigor 1900-01-01). First-aid content needs a trainer trained in first aid or BLS. -/
def art4_trainerOk (teachesFirstAid firstAidOrBLSTraining : Bool) : Bool :=
  !teachesFirstAid || firstAidOrBLSTraining

/-- Source: Portaria 1/2024 [decreto] art. 4 n.º 4 c) (vigor 1900-01-01). Certificates signed by the coordinator unless the entity assigns all to the manager. -/
inductive Signer | coordinator | manager deriving DecidableEq, Repr

/-- Source: Portaria 1/2024 [decreto] art. 4 n.º 4 c) (vigor 1900-01-01). Who signs the training certificates. -/
def art4_certificateSigner (entityAssignsAllToManager : Bool) : Signer :=
  if entityAssignsAllToManager then .manager else .coordinator

/-! ## Art. 7 — annual report -/

/-- Source: Portaria 1/2024 [decreto] art. 7 (vigor 1900-01-01). Report on year `y` due by 31 March of year `y+1`. -/
def art7_reportDue (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Portaria 1/2024 [decreto] art. 7 (vigor 1900-01-01). Report on time and with elements a)-d). -/
def art7_reportOk (y : Nat) (sent : Date) (courses trainees results appraisal : Bool) : Bool :=
  decide (sent ≤ art7_reportDue y) && courses && trainees && results && appraisal

/-! ## Art. 8 — supervening loss of a requirement -/

/-- Source: Portaria 1/2024 [decreto] art. 8 (vigor 1900-01-01). Last day to cure: 90 days after the loss. -/
def art8_cureDeadline (lost : Date) : Date := lost.addDays 90

/-- Source: Portaria 1/2024 [decreto] art. 8 (vigor 1900-01-01). Revocation unless cured within 90 days (`none` = not cured). -/
def art8_revocation (lost : Date) (cured : Option Date) : Bool :=
  match cured with
  | none => true
  | some c => decide (art8_cureDeadline lost < c)

/-! ## Art. 9 — sanctions -/

inductive Sanction
  | warning
  | nonRecognition (total : Bool)
  | suspension (months : Nat)
  | revocation
  deriving DecidableEq, Repr

/-- Source: Portaria 1/2024 [decreto] art. 9 n.º 2 a)-d) (vigor 1900-01-01). Admissible sanctions; suspension at most one year. -/
def art9_admissible : Sanction → Bool
  | .suspension m => decide (0 < m ∧ m ≤ 12)
  | _ => true

/-- Source: Portaria 1/2024 [decreto] art. 9 n.º 2 c) (vigor 1900-01-01). Suspension ends at regularisation, at most one year after start. -/
def art9_suspensionEnd (start : Date) (regularised : Option Date) : Date :=
  let cap := addMonths start 12
  match regularised with
  | some r => if r < cap then r else cap
  | none => cap

/-! ## Art. 10 and art. 15 — course rules and modes -/

inductive Mode | presential | distanceSync | distanceAsync deriving DecidableEq, Repr

/-- Source: Portaria 1/2024 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Theory may be presential or synchronous distance. -/
def art10_theoryModeAllowed : Mode → Bool
  | .presential => true
  | .distanceSync => true
  | .distanceAsync => false

/-- Source: Portaria 1/2024 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Specific examiner course (A, C, CE, D, DE): presential or synchronous distance. -/
def art15_modeAllowed (m : Mode) : Bool := art10_theoryModeAllowed m

/-- Source: Portaria 1/2024 [decreto] art. 10 n.º 5 (vigor 1900-01-01). At most 20 trainees; 7 h/day presential, 1 to 4 h/day synchronous distance. -/
def art10_sessionOk (m : Mode) (trainees hoursPerDay : Nat) : Bool :=
  decide (trainees ≤ 20) &&
  match m with
  | .presential => hoursPerDay == 7
  | .distanceSync => decide (1 ≤ hoursPerDay ∧ hoursPerDay ≤ 4)
  | .distanceAsync => false

/-- Source: Portaria 1/2024 [decreto] art. 10 n.º 7 (vigor 1900-01-01). Completion declaration only with attendance of at least 90 % of the hours of each UC/UFCD. -/
def art10_attendanceOk (attended total : Nat) : Bool := decide (9 * total ≤ 10 * attended)

/-- Source: Portaria 1/2024 [decreto] art. 10 n.º 4 (vigor 1900-01-01). File kept for five years after the end of the course. -/
def art10_retainUntil (courseEnd : Date) : Date := addMonths courseEnd 60

/-- Days needed to give `h` hours at `perDay` hours a day. -/
def daysNeeded (h perDay : Nat) : Nat := (h + perDay - 1) / perDay

/-! ## Art. 11 — prior communication -/

inductive Communication | course | alteration deriving DecidableEq, Repr

/-- Source: Portaria 1/2024 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Minimum lead: 10 working days for a course, 3 for an alteration. -/
def art11_lead : Communication → Nat
  | .course => 10
  | .alteration => 3

structure CommunicationContents where
  coordinatorAndTrainers : Bool   -- a)
  ucPerTrainer : Bool             -- b)
  practicalVenue : Bool           -- c) if applicable
  schedule : Bool                 -- d)
  examCentre : Bool               -- e) if applicable
  theoryMethod : Bool             -- f)
  asyncPlatformAccess : Bool      -- g) only for asynchronous distance

/-- Source: Portaria 1/2024 [decreto] art. 11 n.os 1, 2, 3, 5 and 6 (vigor 1900-01-01). Training is valid only with timely, complete communication and a valid (signed) file. -/
def art11_trainingValid (hol : Date → Bool) (k : Communication) (notice start : Date)
    (c : CommunicationContents) (practicalApplies examCentreApplies async : Bool)
    (fileAvailable digitalFile signedSameDay : Bool) : Bool :=
  leadWorkingDays hol notice start (art11_lead k) &&
  c.coordinatorAndTrainers && c.ucPerTrainer && (!practicalApplies || c.practicalVenue) && c.schedule &&
  (!examCentreApplies || c.examCentre) && c.theoryMethod && (!async || c.asyncPlatformAccess) &&
  fileAvailable && (!digitalFile || signedSameDay)

/-! ## Art. 12 and art. 21 n.º 6 — reporting the end of theory -/

/-- Source: Portaria 1/2024 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Examiner course: end of theory reported within 10 working days. -/
def art12_reportOnTime (hol : Date → Bool) (theoryEnd report : Date) : Bool :=
  withinWorkingDays hol theoryEnd report 10

/-! ## Art. 13 and art. 22 — theory tests -/

/-- Source: Portaria 1/2024 [decreto] art. 13 n.º 1 a), d) (vigor 1900-01-01). 100 questions, 1 value each. -/
def theoryQuestions : Nat := 100

/-- Source: Portaria 1/2024 [decreto] art. 13 n.º 1 b) (vigor 1900-01-01). Duration two hours (minutes). -/
def theoryMinutes : Nat := 120

/-- Source: Portaria 1/2024 [decreto] art. 13 n.os 1 d), 2 (vigor 1900-01-01). Examiner candidate passes with at least 80 right answers. -/
def art13_pass (right : Nat) : Bool := decide (80 ≤ min right theoryQuestions)

/-- Source: Portaria 1/2024 [decreto] art. 22 n.os 1 e), 2 (vigor 1900-01-01). Instructor candidate passes with at least 80 of 100. -/
def art22_pass (right : Nat) : Bool := decide (80 ≤ min right theoryQuestions)

/-- Source: Portaria 1/2024 [decreto] art. 13 n.º 5 (vigor 1900-01-01). After failing, view wrong questions within 2 working days. -/
def art13_viewOnTime (hol : Date → Bool) (failed viewing : Date) : Bool :=
  withinWorkingDays hol failed viewing 2

/-- Source: Portaria 1/2024 [decreto] art. 13 n.º 6 (vigor 1900-01-01). Reasoned complaint within 10 working days of the failure. -/
def art13_complaintOnTime (hol : Date → Bool) (failed complaint : Date) (reasoned : Bool) : Bool :=
  reasoned && withinWorkingDays hol failed complaint 10

/-- Source: Portaria 1/2024 [decreto] art. 22 n.º 4 (vigor 1900-01-01). Art. 13 n.os 5 and 6 apply to instructor candidates. -/
def art22_complaintOnTime (hol : Date → Bool) (failed complaint : Date) (reasoned : Bool) : Bool :=
  art13_complaintOnTime hol failed complaint reasoned

/-- Source: Portaria 1/2024 [decreto] art. 22 n.º 5 (vigor 1900-01-01). IMT decides the review within 20 working days of receipt. -/
def art22_reviewDecisionOnTime (hol : Date → Bool) (received decided : Date) : Bool :=
  withinWorkingDays hol received decided 20

/-! ## Art. 14 — examiner practical test -/

/-- Source: Portaria 1/2024 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Practical test requested within 30 days of the communication of completion. -/
def art14_requestOnTime (communicated requested : Date) : Bool :=
  decide (requested ≤ communicated.addDays 30)

/-- Source: Portaria 1/2024 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Interview and driving dexterity test at most 30 minutes each. -/
def art14_durationsOk (interviewMin dexterityMin : Nat) : Bool :=
  decide (interviewMin ≤ 30 ∧ dexterityMin ≤ 30)

/-- Source: Portaria 1/2024 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Complaint about the practical test as in art. 13 n.º 6. -/
def art14_complaintOnTime (hol : Date → Bool) (failed complaint : Date) (reasoned : Bool) : Bool :=
  art13_complaintOnTime hol failed complaint reasoned

/-! ## Art. 18 and art. 29 — EU professionals -/

structure CompensationChoice where
  internshipOrMaterials : Bool  -- art. 18 a) six-month internship / art. 29 a) missing training
  theoryTest : Bool             -- art. 18 b) / art. 29 c) access exam
  practicalTest : Bool          -- art. 18 b) / art. 29 b)

/-- Source: Portaria 1/2024 [decreto] art. 18 n.º 2 a) (vigor 1900-01-01). Internship with a national examiner: 6 months. -/
def art18_internshipMonths : Nat := 6

/-- Source: Portaria 1/2024 [decreto] art. 18 n.º 1, n.º 2 (vigor 1900-01-01). Request with identification/residence and categories; any non-empty set of measures. -/
def art18_ok (identification categories : Bool) (m : CompensationChoice) : Bool :=
  identification && categories && (m.internshipOrMaterials || m.theoryTest || m.practicalTest)

/-- Source: Portaria 1/2024 [decreto] art. 18 n.º 2 a) (vigor 1900-01-01). End of the internship. -/
def art18_internshipEnd (start : Date) : Date := addMonths start art18_internshipMonths

/-- Source: Portaria 1/2024 [decreto] art. 29 n.os 1-4 (vigor 1900-01-01). Request elements, documents and certified translation; measures singly or cumulatively. -/
def art29_ok (identification categories titles experience : Bool)
    (titleCopies programmeDoc programmeInTitle employmentProof translated : Bool) (m : CompensationChoice) : Bool :=
  identification && categories && titles && experience &&
  titleCopies && (programmeInTitle || programmeDoc) && employmentProof && translated &&
  (m.internshipOrMaterials || m.theoryTest || m.practicalTest)

/-! ## Art. 19 — national pool of supervisors -/

/-- Source: Portaria 1/2024 [decreto] art. 19 n.os 1, 2 (vigor 1900-01-01). Candidacy in November; admitted if the Lei 45/2012 art. 24 n.º 2 conditions hold (input). -/
def art19_admitted (application : Date) (meetsLeiConditions : Bool) : Bool :=
  application.m == 11 && meetsLeiConditions

/-- Source: Portaria 1/2024 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Report to the centre and communication to IMT within 2 working days. -/
def art19_reportOnTime (hol : Date → Bool) (supervision reportToCentre commToIMT : Date) : Bool :=
  withinWorkingDays hol supervision reportToCentre 2 && withinWorkingDays hol supervision commToIMT 2

/-! ## Art. 20 — examiners not in service -/

/-- Source: Portaria 1/2024 [decreto] art. 20 n.º 1 (vigor 1900-01-01). The one-year window opens the day after entry into force. -/
def art20_windowStart : Date := entryIntoForce.addDays 1

/-- Source: Portaria 1/2024 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Last day of the window (modelling choice: anniversary of entry into force). -/
def art20_windowEnd : Date := addMonths entryIntoForce 12

/-- Source: Portaria 1/2024 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Credential request within the window. -/
def art20_inWindow (request : Date) : Bool :=
  decide (art20_windowStart ≤ request ∧ request ≤ art20_windowEnd)

/-- Source: Portaria 1/2024 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Passing the practical test qualifies in every category previously passed under DL 175/91. -/
def art20_categories (passedNow : Bool) (previous : List String) : List String :=
  if passedNow then previous else []

theorem art20_window : art20_windowStart = ⟨2024, 2, 2⟩ ∧ art20_windowEnd = ⟨2025, 2, 1⟩ := by decide +kernel

/-! ## Art. 21, 23 and Annex I — instructor initial course -/

/-- Source: Portaria 1/2024 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Total 325 hours. -/
def art21_totalHours : Nat := 325
/-- Source: Portaria 1/2024 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Theory 200 hours. -/
def art21_theoryHours : Nat := 200
/-- Source: Portaria 1/2024 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Practice 125 hours. -/
def art21_practiceHours : Nat := 125

/-- Source: Portaria 1/2024 [anexo] art. Anexo I (vigor 1900-01-01). Theory blocks: traffic 25, legislation 50, vehicle 50, psychology 50, pedagogy 25. -/
def annexI_theoryBlocks : List Nat := [25, 50, 50, 50, 25]
/-- Source: Portaria 1/2024 [anexo] art. Anexo I (vigor 1900-01-01). Practice blocks: driving and secretariat 25, teaching period 100. -/
def annexI_practiceBlocks : List Nat := [25, 100]

/-- Source: Portaria 1/2024 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Access to the course: definitive category B licence. -/
def art21_mayAttend (definitiveB : Bool) : Bool := definitiveB

/-- Source: Portaria 1/2024 [decreto] art. 21 n.º 4 (vigor 1900-01-01). CCP holders or exempt are dispensed from the pedagogy UC/UFCD. -/
def art21_pedagogyDispensed (hasCCP ccpExempt : Bool) : Bool := hasCCP || ccpExempt

/-- Source: Portaria 1/2024 [decreto] art. 21 n.º 5 (vigor 1900-01-01). Lei 14/2014 art. 37 c) met by CCP-type title or by the pedagogy UC/UFCD. -/
def art21_pedagogicalRequirement (hasPedagogicalTitle attendedPedagogyUC : Bool) : Bool :=
  hasPedagogicalTitle || attendedPedagogyUC

/-- Source: Portaria 1/2024 [decreto] art. 21 n.º 6 (vigor 1900-01-01). End of theory reported within 10 working days. -/
def art21_reportOnTime (hol : Date → Bool) (theoryEnd report : Date) : Bool :=
  withinWorkingDays hol theoryEnd report 10

structure PracticalPlan where
  attendTheory : Nat     -- hours
  attendDriving : Nat
  giveTheory : Nat
  giveDriving : Nat
  examAccompMin : Nat    -- minutes of real exam accompaniment
  driving : Nat          -- n.º 3 a)
  simulator : Nat        -- part of `driving`
  admin : Nat            -- n.º 3 b)
  tutorConsecutiveYears : Nat
  months : Nat           -- duration of the practical training
  atDrivingSchool : Bool
  supervisedByDirector : Bool

/-- Source: Portaria 1/2024 [decreto] art. 23 n.º 2 (vigor 1900-01-01). 25 h each of attending/giving theory and driving lessons, tutor with ≥ 5 consecutive years, ≥ 1h30 exam accompaniment. -/
def art23_teachingOk (p : PracticalPlan) : Bool :=
  decide (25 ≤ p.attendTheory ∧ 25 ≤ p.attendDriving ∧ 25 ≤ p.giveTheory ∧ 25 ≤ p.giveDriving ∧
    5 ≤ p.tutorConsecutiveYears ∧ 90 ≤ p.examAccompMin)

/-- Source: Portaria 1/2024 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Remaining 25 h: 15 h driving (≤ 5 h simulator) and 10 h administration. -/
def art23_remainingOk (p : PracticalPlan) : Bool :=
  decide (p.driving = 15 ∧ p.simulator ≤ 5 ∧ p.admin = 10)

/-- Source: Portaria 1/2024 [decreto] art. 21 n.º 7 (vigor 1900-01-01) and art. 23 n.º 1 (vigor 1900-01-01). Practice at a driving school, supervised by the director, at most one year. -/
def art23_frameOk (p : PracticalPlan) : Bool :=
  p.atDrivingSchool && p.supervisedByDirector && decide (p.months ≤ 12)

def PracticalPlan.total (p : PracticalPlan) : Nat :=
  p.attendTheory + p.attendDriving + p.giveTheory + p.giveDriving + p.driving + p.admin

/-- Source: Portaria 1/2024 [decreto] art. 23 n.º 4 (vigor 1900-01-01). Changing school: 8 working days notice and written consent of the trainees. -/
def art23_changeSchoolOk (hol : Date → Bool) (notice change : Date) (writtenConsent : Bool) : Bool :=
  leadWorkingDays hol notice change 8 && writtenConsent

/-! ## Art. 24 — instructor practical test -/

/-- Source: Portaria 1/2024 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Duration between 90 and 120 minutes. -/
def art24_durationOk (minutes : Nat) : Bool := decide (90 ≤ minutes ∧ minutes ≤ 120)

/-- Source: Portaria 1/2024 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Reasoned complaint within 10 working days of the failure. -/
def art24_complaintOnTime (hol : Date → Bool) (failed complaint : Date) (reasoned : Bool) : Bool :=
  reasoned && withinWorkingDays hol failed complaint 10

/-- Source: Portaria 1/2024 [decreto] art. 24 n.º 3 (vigor 1900-01-01). IMT decides within 30 working days of receipt. -/
def art24_decisionOnTime (hol : Date → Bool) (received decided : Date) : Bool :=
  withinWorkingDays hol received decided 30

/-! ## Art. 27 and art. 28 — update course and revalidation -/

/-- Source: Portaria 1/2024 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Minimum duration 25 hours. -/
def art27_minHours : Nat := 25

/-- Source: Portaria 1/2024 [decreto] art. 27 n.º 4 (vigor 1900-01-01). Certificate to trainees who attended 90 % of a course of at least 25 h. -/
def art27_certificate (courseHours attended : Nat) : Bool :=
  decide (art27_minHours ≤ courseHours) && decide (9 * courseHours ≤ 10 * attended)

/-- Source: Portaria 1/2024 [decreto] art. 27 n.º 5 (vigor 1900-01-01). Over 70: the course is attended only every four years (years since the last course). -/
def art27_mustAttend (age yearsSinceLastCourse : Nat) : Bool :=
  if 70 < age then decide (4 ≤ yearsSinceLastCourse) else true

/-- Source: Portaria 1/2024 [decreto] art. 27 n.º 3 (vigor 1900-01-01). In the Lei 14/2014 art. 47 n.º 5 case (late revalidation) the course is required. -/
def art27_lateRevalidationNeedsCourse (late attended : Bool) : Bool := !late || attended

/-- Source: Portaria 1/2024 [decreto] art. 28 (vigor 1900-01-01). Request in the six months before expiry. -/
def art28_inWindow (expiry request : Date) : Bool :=
  decide (subMonths expiry 6 ≤ request ∧ request < expiry)

/-- Source: Portaria 1/2024 [decreto] art. 28 a)-c) (vigor 1900-01-01). Request with group 2 medical certificate, criminal record and update-course certificate. -/
def art28_ok (expiry request : Date) (medicalGroup2 criminalRecord updateCertificate : Bool) : Bool :=
  art28_inWindow expiry request && medicalGroup2 && criminalRecord && updateCertificate

/-- Source: DL 138/2012 [anexo] art. 16 n.º 2 c) (vigor 2026-06-09). After 70 a category B licence is valid for 2 years. -/
def bLicenceYearsAfter70 : Nat := 2

/-! ## Art. 30 and Annex IV — director course -/

/-- Source: Portaria 1/2024 [decreto] art. 30 n.os 1, 2 (vigor 1900-01-01). Director course: certified entity, at least 125 hours. -/
def art30_courseOk (certifiedEntity : Bool) (hours : Nat) : Bool := certifiedEntity && decide (125 ≤ hours)

/-- Source: Portaria 1/2024 [decreto] art. 30 n.º 3 (vigor 1900-01-01). Lei 14/2014 art. 53 n.º 1 c) met directly or by the pedagogy UC/UFCD. -/
def art30_requirementC (metDirectly attendedPedagogyUC : Bool) : Bool := metDirectly || attendedPedagogyUC

/-- Source: Portaria 1/2024 [anexo4] art. Anexo IV (vigor 1900-01-01). Five blocks of 25 hours. -/
def annexIV_blocks : List Nat := [25, 25, 25, 25, 25]

/-! ## Theorems -/

/-- 80 of 100 means at most 20 wrong answers. -/
theorem art13_pass_iff (right : Nat) (h : right ≤ 100) :
    art13_pass right = true ↔ theoryQuestions - right ≤ 20 := by
  simp [art13_pass, theoryQuestions, Nat.min_def]; split <;> omega

/-- Examiner and instructor theory tests have the same pass rule. -/
theorem art13_art22_same (r : Nat) : art13_pass r = art22_pass r := rfl

/-- Annex I adds up to the hours of art. 21 n.º 2. -/
theorem annexI_matches_art21 :
    annexI_theoryBlocks.foldl (· + ·) 0 = art21_theoryHours ∧
    annexI_practiceBlocks.foldl (· + ·) 0 = art21_practiceHours ∧
    art21_theoryHours + art21_practiceHours = art21_totalHours := by decide

/-- Annex IV adds up to the 125-hour minimum of art. 30 n.º 2. -/
theorem annexIV_matches_art30 : art30_courseOk true (annexIV_blocks.foldl (· + ·) 0) = true := by decide

/-- The art. 23 minima exhaust the 125 practical hours: a compliant plan within 125 h is exactly at every minimum. -/
theorem art23_minima_exhaust_125 (p : PracticalPlan)
    (h1 : art23_teachingOk p = true) (h2 : art23_remainingOk p = true) (h3 : p.total ≤ art21_practiceHours) :
    p.attendTheory = 25 ∧ p.attendDriving = 25 ∧ p.giveTheory = 25 ∧ p.giveDriving = 25 ∧ p.total = 125 := by
  simp [art23_teachingOk, art23_remainingOk] at h1 h2
  simp [PracticalPlan.total, art21_practiceHours] at *
  omega

/-- Asynchronous distance training is never allowed, so art. 11 n.º 2 g) never applies to a lawful course. -/
theorem asynchronous_never_allowed (n h : Nat) :
    art10_theoryModeAllowed .distanceAsync = false ∧ art10_sessionOk .distanceAsync n h = false := by
  simp [art10_theoryModeAllowed, art10_sessionOk]

/-- At most 4 h/day, the 200 theory hours of art. 21 take at least 50 days at a distance, against 29 presential. -/
theorem art10_theory_days :
    daysNeeded art21_theoryHours 7 = 29 ∧ daysNeeded art21_theoryHours 4 = 50 := by decide

/-- Art. 8: curing on day 90 avoids revocation, day 91 does not (example with no holidays involved). -/
theorem art8_cliff :
    art8_revocation ⟨2024, 3, 1⟩ (some ((⟨2024, 3, 1⟩ : Date).addDays 90)) = false ∧
    art8_revocation ⟨2024, 3, 1⟩ (some ((⟨2024, 3, 1⟩ : Date).addDays 91)) = true := by decide

/-- Suspension never exceeds one year. -/
theorem art9_suspension_capped (m : Nat) (h : art9_admissible (.suspension m) = true) : m ≤ 12 := by
  simp [art9_admissible] at h; omega

/-- Working-day example: 10 working days from Friday 2024-03-01 (no holidays) end on Friday 2024-03-15. -/
theorem workingDays_example : addWorkingDays noHolidays ⟨2024, 3, 1⟩ 10 = ⟨2024, 3, 15⟩ := by decide +kernel

/-- Finding: an instructor over 70, with a two-year title, revalidates two years after the last course. Art. 27 n.º 5
does not require the course, but without it there is no certificate for art. 28 c), so the request fails. -/
theorem finding_over70_exempt_but_blocked :
    art27_mustAttend 74 bLicenceYearsAfter70 = false ∧
    art28_ok ⟨2026, 6, 1⟩ ⟨2026, 3, 1⟩ true true false = false ∧
    art28_ok ⟨2026, 6, 1⟩ ⟨2026, 3, 1⟩ true true true = true := by decide

/-- Under 70 the course is always required. -/
theorem art27_under70_always (a y : Nat) (h : a ≤ 70) : art27_mustAttend a y = true := by
  simp [art27_mustAttend]; omega

end Law.Acts.Portaria_1_2024.P013
