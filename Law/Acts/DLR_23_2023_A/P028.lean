import Law.Common

/-!
# DLR 23/2023/A (Azores teaching-career statute), annex arts. 163-218 (batch 028)

## Articles formalized
* 163: application for "equiparação a bolseiro" (deadline 15 May of the previous school year, required
  elements and documents, extra elements for specialisation/post-graduate/master/doctoral courses, proof of
  enrolment by the start of the school year on pain of revocation, specialist opinion for self-training,
  renewal for successive years conditioned on a new request and report within the n.º 1 deadline).
* 164: liminary rejection by 15 June (late request, art. 156 requirements, missing documents, other
  impediment); reclamação in 5 days decided in 10 days; optional hierarchical appeal in 30 days.
* 165: final decision by 20 June, communicated by 20 July; optional hierarchical appeal in 30 days.
* 166: final report within 60 days of the end of the period; unjustified failure means repaying all amounts.
* 170: conditions for accumulation of functions (a-e cumulative, e waived for the only school of that level in
  the concelho); 9 weekly teaching hours or, by express option, 150 annual hours of training; both limits
  reduced by the art. 117 teaching-load reduction unless waived.
* 173: 15-day compatibility check of an accumulation request; required elements and documents; reasoned refusal.
* 187: designation of the cooperating supervisor (at least five years of practice, teacher's agreement), the
  exceptional substitute requirement, replacement in prolonged absence.
* 189: gratification of 15 % of index 100 per trainee per month of effective supervision (once per group for
  group or multi-year traineeships), stopping from the month after an impeding fact; 2-hour weekly reduction per
  trainee or group; timetable in four days.
* 199: minimum duration of 15 hours for continuous-training actions, except short-duration and seminar.
* 203: certification needs at least 90 % participation plus the announced attendance/achievement conditions.
* 207: accreditation of training entities (automatic for HEIs and entities accredited by the central
  administration or Madeira; at least one accredited trainer; validity 3 years; 60-day tacit approval).
* 208: accreditation of training actions (30-day tacit approval).
* 209: trainer status (n.º 1 a-f qualifications, n.º 2 DESE or > 120 h trainer course for professionalised
  teachers, n.º 3 reasoned authorisation for relevant curriculum; 6 years, renewable, per area).
* 210: report to the Regional Education Council within 90 days of the end of each triennium / programme.
* 218: absences equated to effective service; counting by school year; extra service counted only for the
  professional ranking in competitions (n.º 5, n.º 6).

## Modelling choices and readings
* Calendar days throughout. The start of a period not given in the text (reclamação, appeals, 15-day check)
  is read as the notification / filing date. Counting rules of the general administrative procedure (which
  skip days) only move deadlines later, which strengthens `reclamation_outruns_final_decision`.
* For the 164/165 calendar, June days are numbered 1..30; 15 + 5 + 10 = 30 stays inside June.
* 163 n.º 1 "até 15 de maio do ano letivo anterior": for a bolsa in the school year that starts in the second
  half of year `y`, the deadline is 15 May of year `y`.
* Judgment facts (art. 156 requirements, "situação que prejudique", isenção, interesse público, "injustificada",
  "currículo relevante", "ausência prolongada") are `Bool` inputs. The index-100 value, the art. 117 reduction
  and the despacho normativo conditions of art. 198 n.º 5 are parameters.
* 189: money in cents; the gratification is kept exact as `scaled base 15000` (units of 10⁻⁵ cent), the statute
  does not round. The month of the impeding fact is still paid ("cessando a partir do mês seguinte").
* 218 n.º 5: "prestado até 31 de dezembro de 2011" is read as qualifying only the intercalary service just
  before it; the reading where it qualifies all the listed private/higher-education service is not modelled.

## Findings
* 164 n.º 1-2 vs 165 n.º 3 (`reclamation_outruns_final_decision`, `reclamation_fits_if_early`),
  depends on the reading: the liminary rejection may be issued up to 15 June, the reclamação has 5
  days and its decision 10 more, so a reclamação against a rejection issued after 5 June can be
  decided after 20 June, the date by which the final decision (graduation and ordering of all
  candidates) must be issued. If the services may use those periods in full, counted from the
  rejection (any later start only widens the window), and the final decision closes the ranking, a
  candidate whose reclamação succeeds is readmitted after that, and the text has no rule placing
  them in it. If the periods are maxima that the services must shorten to meet 20 June (a rejection
  by 5 June always fits), or if the final decision can still be corrected, as it is only
  communicated by 20 July, the defect disappears.

## Notes (not findings)
* 187 n.º 3 says bidisciplinary supervisors are designated "nos termos do número anterior" (n.º 2), which is the
  exceptional substitute requirement, not a designation procedure; n.º 1 is almost certainly meant. Read
  literally it gives no workable alternative rule, so `designated` applies n.º 1 (with n.º 2 as fallback).
* 209 n.º 2 adds nobody who is a licensed professionalised teacher, already covered by n.º 1 d)
  (`art209_n2_only_adds_unlicensed`).
* 189 n.º 1 per-trainee pay is displaced by n.º 3 for groups; one group of any size earns one gratification
  (`group_pay_independent_of_size`).
* 170 n.º 5: an art. 117 reduction of 9 hours or more removes all weekly accumulation (`reduction_can_zero_cap`).

## Left out
Content lists of the applications (163 n.º 1-2, 173 n.º 1-2, 207 n.º 3 a, b, d, 208 n.º 1) are modelled only
as completeness flags; competence and publication rules (165 n.º 1, 2, 5; 187 n.º 4 procedure; 199 n.º 2;
203 n.º 3 certificate contents; 207 n.º 5; 208 n.º 2, 4; 210 n.º 1-2; 218 n.º 1, 3 references to the general
regime and to arts. 58, 59, 69, 72-74).
-/

namespace Law.Acts.DLR_23_2023_A.P028

open Law

/-! ## Article 163 -/

/-- Source: DLR 23/2023/A [anexo] art. 163 n.º 1 (vigor 1900-01-01). Deadline for the bolsa application for the
school year starting in the second half of `y`: 15 May of `y` (the previous school year). -/
def art163_deadline (y : Nat) : Date := ⟨y, 5, 15⟩

/-- The kind of project of an equiparação request (163 n.º 3, n.º 5). -/
inductive ProjectKind
  | course          -- specialisation, post-graduate, master, doctoral course (n.º 3)
  | master
  | doctorate
  | selfTraining    -- autoformação outside n.º 3 (n.º 5)
  | other
  deriving DecidableEq, Repr

/-- Contents of an equiparação a bolseiro application. -/
structure BolsaApplication where
  filed : Date
  elementsN1 : Bool          -- n.º 1 a)-e) present
  documentsN2 : Bool         -- n.º 2 a)-d) present
  kind : ProjectKind
  enrolmentOrAcceptance : Bool  -- n.º 3 a)
  curricularPlan : Bool         -- n.º 3 b)
  supervisorOpinion : Bool      -- n.º 3 c)
  specialistOpinion : Bool      -- n.º 5
  successiveYear : Bool         -- n.º 6
  previousReport : Bool         -- n.º 6 report of the work done
  deriving Repr

/-- Source: DLR 23/2023/A [anexo] art. 163 n.º 1-3, 5, 6 (vigor 1900-01-01). The application for school year `y`
is complete and on time: filed by 15 May of `y`, with the n.º 1-2 contents, the n.º 3 extras for courses (with
the supervisor opinion for master and doctorate), the specialist opinion for self-training, and for successive
years the report of the work done. -/
def art163_complete (y : Nat) (a : BolsaApplication) : Bool :=
  decide (a.filed ≤ art163_deadline y) && a.elementsN1 && a.documentsN2 &&
  (match a.kind with
   | .course => a.enrolmentOrAcceptance && a.curricularPlan
   | .master | .doctorate => a.enrolmentOrAcceptance && a.curricularPlan && a.supervisorOpinion
   | .selfTraining => a.specialistOpinion
   | .other => true) &&
  (!a.successiveYear || a.previousReport)

/-- Source: DLR 23/2023/A [anexo] art. 163 n.º 4 (vigor 1900-01-01). A grant obtained on proof of acceptance is
revoked unless proof of enrolment is presented by the start of the school year. -/
def art163_revoked (grantedOnAcceptanceOnly : Bool) (enrolmentProof : Option Date) (schoolYearStart : Date) :
    Bool :=
  grantedOnAcceptanceOnly &&
    match enrolmentProof with
    | none => true
    | some d => decide (schoolYearStart < d)

/-! ## Article 164 -/

/-- Source: DLR 23/2023/A [anexo] art. 164 n.º 1 (vigor 1900-01-01). Liminary rejection is due when the request
is late (after the 163 n.º 1 deadline), the art. 156 requirements fail, documents are missing, or another
impediment exists. -/
def art164_liminaryRejection (y : Nat) (filed : Date) (art156Met documentsComplete otherImpediment : Bool) :
    Bool :=
  decide (art163_deadline y < filed) || !art156Met || !documentsComplete || otherImpediment

/-- Source: DLR 23/2023/A [anexo] art. 164 n.º 1 (vigor 1900-01-01). Latest day of June for the liminary
rejection. -/
def art164_rejectionByJune : Nat := 15

/-- Source: DLR 23/2023/A [anexo] art. 164 n.º 2 (vigor 1900-01-01). Days to file the reclamação. -/
def art164_reclamationDays : Nat := 5

/-- Source: DLR 23/2023/A [anexo] art. 164 n.º 2 (vigor 1900-01-01). Days to decide the reclamação. -/
def art164_reclamationDecisionDays : Nat := 10

/-- Source: DLR 23/2023/A [anexo] art. 164 n.º 3 (vigor 1900-01-01). Days for the optional hierarchical appeal
against the decision on the reclamação. -/
def art164_appealDays : Nat := 30

/-- Latest day (of June) on which a reclamação against a rejection issued on June `d` may be decided, filed on the
last day allowed. -/
def reclamationDecidedBy (d : Nat) : Nat := d + art164_reclamationDays + art164_reclamationDecisionDays

/-- Source: DLR 23/2023/A [anexo] art. 164 n.º 2 (vigor 1900-01-01). A reclamação filed on `filed` against a
rejection notified on `notified` is on time. -/
def art164_reclamationOnTime (notified filed : Date) : Bool :=
  decide (filed ≤ notified.addDays art164_reclamationDays)

/-! ## Article 165 -/

/-- Source: DLR 23/2023/A [anexo] art. 165 n.º 3 (vigor 1900-01-01). Day of June by which the final decision is
issued. -/
def art165_decisionByJune : Nat := 20

/-- Source: DLR 23/2023/A [anexo] art. 165 n.º 3 (vigor 1900-01-01). Date by which the final decision is
communicated: 20 July. -/
def art165_communicationBy (y : Nat) : Date := ⟨y, 7, 20⟩

/-- Source: DLR 23/2023/A [anexo] art. 165 n.º 4 (vigor 1900-01-01). Days for the optional hierarchical appeal
against the final decision. -/
def art165_appealDays : Nat := 30

/-- Finding (depends on the reading): a rejection issued on any June day from 6 to 15 (all allowed
by 164 n.º 1) leaves a reclamação that may be decided after 20 June, the date of the final decision
in 165 n.º 3. It is a defect if the periods can be used in full and that decision closes the
ranking; not if the services must shorten them or the decision can be corrected. -/
theorem reclamation_outruns_final_decision (d : Nat) (h1 : 5 < d) (h2 : d ≤ art164_rejectionByJune) :
    art165_decisionByJune < reclamationDecidedBy d ∧ reclamationDecidedBy d ≤ 30 := by
  simp [reclamationDecidedBy, art164_reclamationDays, art164_reclamationDecisionDays,
    art165_decisionByJune, art164_rejectionByJune] at *
  omega

/-- A rejection issued by 5 June leaves the reclamação inside the calendar. -/
theorem reclamation_fits_if_early (d : Nat) (h : d ≤ 5) :
    reclamationDecidedBy d ≤ art165_decisionByJune := by
  simp [reclamationDecidedBy, art164_reclamationDays, art164_reclamationDecisionDays,
    art165_decisionByJune]
  omega

/-- Concrete check with real dates: a rejection on 15 June 2024 allows a reclamação decision on 30 June 2024. -/
example : (Date.addDays ⟨2024, 6, 15⟩ (art164_reclamationDays + art164_reclamationDecisionDays)) = ⟨2024, 6, 30⟩ := by
  decide

/-- A request filed after 15 May is always liminarily rejected (163 n.º 1 with 164 n.º 1 a)). -/
theorem late_always_rejected (y : Nat) (filed : Date) (a b c : Bool)
    (h : art163_deadline y < filed) : art164_liminaryRejection y filed a b c = true := by
  simp [art164_liminaryRejection, h]

/-! ## Article 166 -/

/-- Source: DLR 23/2023/A [anexo] art. 166 n.º 1 (vigor 1900-01-01). Deadline for the final report: 60 days after
the end of the equiparação period. -/
def art166_reportDeadline (periodEnd : Date) : Date := periodEnd.addDays 60

/-- Source: DLR 23/2023/A [anexo] art. 166 n.º 2 (vigor 1900-01-01). Amount the teacher must repay: everything
received, if the report was not submitted by the deadline and the failure is unjustified; otherwise nothing. -/
def art166_repayment (received : Cents) (periodEnd : Date) (submitted : Option Date) (justified : Bool) : Cents :=
  let missing := match submitted with
    | none => true
    | some d => decide (art166_reportDeadline periodEnd < d)
  if missing && !justified then received else 0

/-! ## Article 170 -/

/-- Conditions of 170 n.º 1 (judgment facts are inputs). -/
structure AccumulationRequest where
  incompatible : Bool                 -- a) legally incompatible
  timetableOverlap : Bool             -- b)
  compromisesImpartiality : Bool      -- c)
  harmsPublicInterest : Bool          -- d)
  similarPrivateToOwnPupils : Bool    -- e) similar private activity directed at own school's pupils
  onlySchoolOfLevelInConcelho : Bool  -- n.º 2
  deriving Repr

/-- Source: DLR 23/2023/A [anexo] art. 170 n.º 1-2 (vigor 1900-01-01). Authorisation may be granted only if all
conditions a)-e) hold; e) does not apply to teachers of the only school of that level in the concelho. -/
def art170_mayAuthorise (r : AccumulationRequest) : Bool :=
  !r.incompatible && !r.timetableOverlap && !r.compromisesImpartiality && !r.harmsPublicInterest &&
  (r.onlySchoolOfLevelInConcelho || !r.similarPrivateToOwnPupils)

/-- Source: DLR 23/2023/A [anexo] art. 170 n.º 3, 5 (vigor 1900-01-01). Weekly cap on accumulated teaching hours:
9, reduced by the art. 117 teaching-load reduction unless the teacher waived it. -/
def art170_weeklyCap (art117Reduction : Nat) (waived : Bool) : Nat :=
  if waived then 9 else 9 - art117Reduction

/-- Source: DLR 23/2023/A [anexo] art. 170 n.º 4, 5 (vigor 1900-01-01). Alternative annual cap (express option) on
accumulated training hours: 150, reduced by the art. 117 reduction unless waived. -/
def art170_annualTrainingCap (art117Reduction : Nat) (waived : Bool) : Nat :=
  if waived then 150 else 150 - art117Reduction

/-- Source: DLR 23/2023/A [anexo] art. 170 n.º 3-5 (vigor 1900-01-01). Requested accumulation is within the limit
of the chosen regime (`annualOption` = n.º 4). -/
def art170_withinLimit (annualOption : Bool) (requested art117Reduction : Nat) (waived : Bool) : Bool :=
  if annualOption then decide (requested ≤ art170_annualTrainingCap art117Reduction waived)
  else decide (requested ≤ art170_weeklyCap art117Reduction waived)

/-- Note: a reduction of 9 hours or more, not waived, leaves no weekly accumulation. -/
theorem reduction_can_zero_cap (r : Nat) (h : 9 ≤ r) : art170_weeklyCap r false = 0 := by
  simp [art170_weeklyCap]; omega

/-- Condition e) never blocks the only school of its level in the concelho. -/
theorem only_school_exempt (r : AccumulationRequest) (h : r.onlySchoolOfLevelInConcelho = true) :
    art170_mayAuthorise r = art170_mayAuthorise { r with similarPrivateToOwnPupils := false } := by
  simp [art170_mayAuthorise, h]

/-! ## Article 173 -/

/-- Source: DLR 23/2023/A [anexo] art. 173 n.º 3 (vigor 1900-01-01). Deadline for the services to check
compatibility and forward the accumulation request: 15 days from its filing. -/
def art173_checkDeadline (filed : Date) : Date := filed.addDays 15

/-- Source: DLR 23/2023/A [anexo] art. 173 n.º 1-2, 4 (vigor 1900-01-01). A request is properly instructed with the
n.º 1 elements, the timetable copy where applicable and the declaration of honour; a refusal must be reasoned. -/
def art173_instructed (elementsN1 timetableNeeded timetableCopy honourDeclaration : Bool) : Bool :=
  elementsN1 && (!timetableNeeded || timetableCopy) && honourDeclaration

/-- Source: DLR 23/2023/A [anexo] art. 173 n.º 4 (vigor 1900-01-01). A refusal is valid only if reasoned. -/
def art173_refusalValid (reasoned : Bool) : Bool := reasoned

/-! ## Article 187 -/

/-- Source: DLR 23/2023/A [anexo] art. 187 n.º 1-2 (vigor 1900-01-01). A teacher may be designated cooperating
supervisor with at least five years of practice in the level, cycle and subjects and his agreement; where the
school lacks enough such teachers, the HEI's substitute requirement replaces the five years. -/
def art187_eligible (yearsPractice : Nat) (agrees insufficientTeachers meetsSubstitute : Bool) : Bool :=
  agrees && (decide (5 ≤ yearsPractice) || (insufficientTeachers && meetsSubstitute))

/-! ## Article 189 -/

/-- Source: DLR 23/2023/A [anexo] art. 189 n.º 1 (vigor 1900-01-01). Monthly gratification per trainee (or group,
n.º 3): 15 % (15000 milli-percent) of index 100 of the teaching-career pay scale, exact in 10⁻⁵ cent. -/
def art189_unitMonthly (index100 : Cents) : Int := scaled index100 15000

/-- Source: DLR 23/2023/A [anexo] art. 189 n.º 1, 3 (vigor 1900-01-01). Number of gratifications: one per trainee,
but one per group (whatever its size) for group or multi-year traineeships. -/
def art189_units (individualTrainees groups : Nat) : Nat := individualTrainees + groups

/-- Source: DLR 23/2023/A [anexo] art. 189 n.º 2 (vigor 1900-01-01). Month `m` is paid iff it was a month of
effective supervision and is not after the month of an impeding fact (the month of the fact is still paid). -/
def art189_monthPaid (m : Nat) (effective : Bool) (impedingMonth : Option Nat) : Bool :=
  effective && match impedingMonth with
    | none => true
    | some k => decide (m ≤ k)

/-- Source: DLR 23/2023/A [anexo] art. 189 n.º 1-3 (vigor 1900-01-01). Gratification due for month `m`. -/
def art189_monthly (index100 : Cents) (individualTrainees groups m : Nat) (effective : Bool)
    (impedingMonth : Option Nat) : Int :=
  if art189_monthPaid m effective impedingMonth then
    (art189_units individualTrainees groups : Int) * art189_unitMonthly index100
  else 0

/-- Source: DLR 23/2023/A [anexo] art. 189 n.º 4 (vigor 1900-01-01). Weekly teaching-load reduction: 2 hours per
trainee or group. -/
def art189_reductionHours (individualTrainees groups : Nat) : Nat := 2 * (individualTrainees + groups)

/-- Source: DLR 23/2023/A [anexo] art. 189 n.º 5 (vigor 1900-01-01). Teaching days per week of the cooperating
supervisor (the fifth day is reserved for supervision). -/
def art189_teachingDays : Nat := 4

/-- Note: a group earns one gratification whatever the number of trainees in it. -/
theorem group_pay_independent_of_size (base : Cents) (m : Nat) (e : Bool) (k : Option Nat) :
    art189_monthly base 0 1 m e k = (if art189_monthPaid m e k then art189_unitMonthly base else 0) := by
  simp [art189_monthly, art189_units]

/-- No gratification after the month of the impeding fact. -/
theorem no_pay_after_impediment (base : Cents) (n g m k : Nat) (e : Bool) (h : k < m) :
    art189_monthly base n g m e (some k) = 0 := by
  have : ¬ m ≤ k := by omega
  simp [art189_monthly, art189_monthPaid, this]

/-! ## Article 199 -/

/-- Training modalities, as far as art. 199 distinguishes them. -/
inductive Modality | shortDuration | seminar | other
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/A [anexo] art. 199 n.º 1 (vigor 1900-01-01). Duration is admissible: at least 15 hours, or
for short-duration and seminar actions the shorter duration allowed by the art. 198 n.º 5 despacho (input). -/
def art199_durationOk (m : Modality) (hours : Nat) (despachoAllows : Bool) : Bool :=
  decide (15 ≤ hours) || ((m == .shortDuration || m == .seminar) && despachoAllows)

/-! ## Article 203 -/

/-- Source: DLR 23/2023/A [anexo] art. 203 n.º 1-2 (vigor 1900-01-01). A training action may be certified for a
trainee only if the announced attendance/achievement conditions are met and participation reached at least 90 %
of its duration (`attended`, `duration` in minutes). -/
def art203_certifiable (conditionsMet : Bool) (attended duration : Nat) : Bool :=
  conditionsMet && decide (90 * duration ≤ 100 * attended)

/-! ## Article 207 -/

/-- Source: DLR 23/2023/A [anexo] art. 207 n.º 1-3 (vigor 1900-01-01). An entity may run continuous training if it is
automatically accredited (HEI, or accredited by the central administration or Madeira, with documentary proof) or
holds an accreditation; the application needs at least one accredited trainer. -/
def art207_accreditable (isHEI accreditedCentralOrMadeira documentaryProof otherElements : Bool)
    (accreditedTrainers : Nat) : Bool :=
  ((isHEI || accreditedCentralOrMadeira) && documentaryProof) ||
    (otherElements && decide (1 ≤ accreditedTrainers))

/-- Source: DLR 23/2023/A [anexo] art. 207 n.º 4 (vigor 1900-01-01). Accreditation valid for three years from
concession and registration: valid on `t` iff `t` is before the third anniversary. -/
def art207_valid (granted t : Date) : Bool :=
  decide (granted ≤ t) && decide (t < ⟨granted.y + 3, granted.m, granted.d⟩)

/-- Source: DLR 23/2023/A [anexo] art. 207 n.º 6 (vigor 1900-01-01). Entity accreditation is tacitly granted if
no decision is taken within 60 days of the request. -/
def art207_tacitDate (requested : Date) : Date := requested.addDays 60

/-! ## Article 208 -/

/-- Source: DLR 23/2023/A [anexo] art. 208 n.º 3 (vigor 1900-01-01). Accreditation of an action is tacitly granted
if no decision is taken within 30 days of the request. -/
def art208_tacitDate (requested : Date) : Date := requested.addDays 30

/-- Outcome of an accreditation request on day `t` given the date of an express decision (if any). -/
def tacitlyGranted (tacitDate : Date) (decision : Option Date) (t : Date) : Bool :=
  decide (tacitDate < t) && match decision with
    | none => true
    | some d => decide (tacitDate < d)

/-! ## Article 209 -/

/-- Qualifications relevant to trainer status. -/
structure TrainerProfile where
  doctorateRelevant : Bool        -- n.º 1 a)
  masterRelevant : Bool           -- n.º 1 b)
  aptitudeTestsHE : Bool          -- n.º 1 c)
  professionalised : Bool         -- teacher with professional qualification (n.º 1 d), n.º 2)
  licensed : Bool                 -- licenciado or equivalent (n.º 1 d))
  specialisedEducation : Bool     -- n.º 1 e)
  licenciaturaEducation : Bool    -- n.º 1 f)
  basicSecondaryOrPreschool : Bool -- n.º 2 scope
  dese : Bool                     -- n.º 2 a)
  trainerCourseHours : Nat        -- n.º 2 b) (in Education)
  relevantCurriculumAuthorised : Bool  -- n.º 3 reasoned authorisation
  deriving Repr

/-- Source: DLR 23/2023/A [anexo] art. 209 n.º 1 (vigor 1900-01-01). Accredited trainer by qualification. -/
def art209_n1 (p : TrainerProfile) : Bool :=
  p.doctorateRelevant || p.masterRelevant || p.aptitudeTestsHE || (p.professionalised && p.licensed) ||
  p.specialisedEducation || p.licenciaturaEducation

/-- Source: DLR 23/2023/A [anexo] art. 209 n.º 2 (vigor 1900-01-01). Professionalised basic/secondary teachers and
preschool educators with a DESE or a trainer course of more than 120 hours in Education. -/
def art209_n2 (p : TrainerProfile) : Bool :=
  p.professionalised && p.basicSecondaryOrPreschool && (p.dese || decide (120 < p.trainerCourseHours))

/-- Source: DLR 23/2023/A [anexo] art. 209 n.º 1-3 (vigor 1900-01-01). May be a trainer. -/
def art209_mayTrain (p : TrainerProfile) : Bool :=
  art209_n1 p || art209_n2 p || p.relevantCurriculumAuthorised

/-- Source: DLR 23/2023/A [anexo] art. 209 n.º 4 (vigor 1900-01-01). Trainer status lasts six years (renewable). -/
def art209_validUntil (granted : Date) : Date := ⟨granted.y + 6, granted.m, granted.d⟩

/-- Note: n.º 2 only matters for professionalised teachers without a licenciatura. -/
theorem art209_n2_only_adds_unlicensed (p : TrainerProfile) (h : art209_n2 p = true)
    (hn : art209_n1 p = false) : p.licensed = false := by
  cases hl : p.licensed <;> simp_all [art209_n1, art209_n2]

/-- An exactly 120-hour trainer course does not qualify under n.º 2 b) ("superior a 120 horas"). -/
theorem art209_n2_120h_not_enough (p : TrainerProfile) (h1 : p.dese = false)
    (h2 : p.trainerCourseHours = 120) : art209_n2 p = false := by
  simp [art209_n2, h1, h2]

/-! ## Article 210 -/

/-- Source: DLR 23/2023/A [anexo] art. 210 n.º 3 (vigor 1900-01-01). Deadline for the execution report to the
Regional Education Council: 90 days after the end of the triennium or programme. -/
def art210_reportDeadline (periodEnd : Date) : Date := periodEnd.addDays 90

/-! ## Article 218 -/

/-- Absence types listed in 218 n.º 2. -/
inductive Absence
  | childCare | illness | prolongedIllness | studentExams | trainingArt26 | competitionExams
  | otherEquatedByLaw     -- equated by own legislation
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/A [anexo] art. 218 n.º 2 (vigor 1900-01-01). Absences equated to effective service. -/
def art218_equated : Absence → Bool
  | .other => false
  | _ => true

/-- Kinds of service mentioned in 218 n.º 5-6. -/
inductive ExtraService
  | higherEducation | privateCooperative | ipss | creche | aec (projectEvaluated : Bool)
  | intercalary (endDate : Date)
  | foreignPublicNetwork (consularCertified : Bool)
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/A [anexo] art. 218 n.º 5-6 (vigor 1900-01-01). Service counted, only for the professional
ranking in competitions: higher education, private and cooperative, IPSS-dependent (including creches),
enrichment activities under an evaluated project, intercalary service up to 31 December 2011, and public-network
service in other systems if certified by the consular authority. -/
def art218_countsForRanking : ExtraService → Bool
  | .higherEducation | .privateCooperative | .ipss | .creche => true
  | .aec p => p
  | .intercalary d => decide (d ≤ ⟨2011, 12, 31⟩)
  | .foreignPublicNetwork c => c

/-- Source: DLR 23/2023/A [anexo] art. 218 n.º 5 (vigor 1900-01-01). The extra service of n.º 5-6 counts for
nothing else than the professional ranking. -/
def art218_counts (forRanking : Bool) (s : ExtraService) : Bool :=
  forRanking && art218_countsForRanking s

/-- Source: DLR 23/2023/A [anexo] art. 218 n.º 4 (vigor 1900-01-01). Service is counted by school year: the school
year index of a date, the school year starting in month `startMonth` of `y` having index `y` (the start month is
not in this article and is a parameter). -/
def art218_schoolYear (startMonth : Nat) (t : Date) : Nat := if startMonth ≤ t.m then t.y else t.y - 1

end Law.Acts.DLR_23_2023_A.P028
