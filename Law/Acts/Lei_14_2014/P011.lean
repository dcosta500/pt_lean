import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 14/2014 (regime jurídico do ensino da condução), arts. 7 to 56: tutor, driving schools, instructors, directors

## Articles formalized (Lei 14/2014 [corpo])
* art. 7 (tutor-accompanied practice: tutor requirements, prohibitions, responsibility, insurance recourse, 90-day wait,
  4-month wait after a failed self-proposed exam, limit of five candidates per ten years),
  8 (enrolment: six months before the minimum age, enrolment record, copy carried),
  14 (licence, 60-day tacit approval, EU companies), 15 (idoneidade and its five-year lapse), 19 (60-day cure),
  22 (60 days to start, content of the prior communication), 26 (five-year retention), 28 (transmission, 30/60 days, six months),
  31 (shared theory teaching, 30 days), 32 (revocation of the licence, 90-day cure), 33 (compulsory closure, 90-day cure, 20 days' notice),
  37 (instructor access), 38 (initial course, one-year practice), 39 (exam, 30 days, one restart within two years), 40 (10 and 30 days),
  41 (practical test, jury, categories B1 and B), 42 (other categories, exam equivalences), 44 (category E, BE exemption),
  47 (validity ages, revalidation window, two-year lapse), 49 (military monitors), 50 (revocation of the title, five years),
  51 (director: substitution of two days and 45 days a year), 53 (director access), 56 (director certificate: revocation, five years, caducity).

## Modelling choices and readings
* Time spans are naturals in the unit the statute uses (days, months, years); "dentro de N dias" is `≤ N`; "decorridos N anos"
  is `≥ N`; "pelo menos" is `≥`. The periods read from date to date are below.
* Art. 44 n.º 3: «há mais de três anos» is read from date to date (DL 47344/1966 [anexo] art. 279
  c)): from the day after the one on which the three years end.
* Arts. 28 n.º 5, 39 n.º 5, 47 n.º 5 and 49: the last day of the six months or two years counts.
  The heirs' transfer is a private act: its end passes from a Sunday or holiday to the next working
  day (art. 279 e)). The exam, the revalidation and the request of the monitor are before the IMT:
  the end passes from a Saturday too (DL 4/2015 [anexo] art. 87 f)). The other reading of the last
  three: it passes only from a Sunday or holiday.
* Art. 38 n.os 3 and 8: the one year of training runs from the day it began, date to date (DL
  47344/1966 [anexo] art. 279 c)). It is how long the training lasts, so its end does not move; in
  the other reading it does, as for an act. Finished late or still unfinished, the course restarts.
* Facts left to judgment or to other acts (a conviction, being an instructor, the medical aptitude of Group 2, a licence
  being issued by an EU State, the pedagogical certificate) are `Bool` inputs.
* Art. 7 n.º 3 a): the licence is either issued in Portugal or the EU at least 10 years ago, or recognised in Portugal at least
  five years ago and in that case also issued abroad at least 10 years ago. Art. 7 n.º 3 b): a conviction counts if it is
  less than five years old. Art. 7 n.º 9: "só pode ser proposto 90 dias após" is read as at least 90 days. Art. 7 n.º 11:
  four months are counted in whole months. Art. 7 n.º 13: the count is of candidates already followed in the ten-year period.
* Art. 14 n.º 4: tacit approval needs more than 60 days without decision and the fees paid.
* Art. 15 n.º 2: lapses when five years have passed, unless the decision fixes another period (then that period governs).
* Art. 32 n.º 1 c): the cure period of art. 19 n.º 2 (60 days) is not repeated there; `ceasedConditions` is the input.
* Art. 39 n.º 5: "no prazo máximo de dois anos" is read as two years from the exclusion.
* Art. 47 n.º 2: the limit is the next milestone age strictly above the holder's age; after 60 it follows the driving licence
  revalidation period, given as a parameter.
* Art. 47 n.º 3: the six months are counted back from the end of the validity, date to date
  (`mesesAntes`). N.º 5: two years of impediment are allowed, counted from that end; the title
  lapses after their last day, and a later revalidation does not save it.
* Art. 37 and 49 start with "sem prejuízo" of recognition of foreign qualifications (art. 48, not in this batch); only the national route is encoded.
* Art. 37 n.º 1 f): idoneidade is judged only on art. 15 n.º 1 a) and c).

## Findings
None. Observations that are not findings: art. 42 n.º 2 gives no exam route to category BE, which art. 44 n.º 3 reaches only for
licence holders of more than three years (`categoriaBE_not_enabled_by_exam`); art. 33 n.º 2 makes even a serious safety risk
(n.º 1 a)) wait 90 days after notification (`closure_a_needs_90_days`).

## Left out
Art. 7 n.º 12, 14 to 17 (vehicle marking by portaria, traffic planning, police removal, municipal regulations and portaria
road lists: no decidable condition), art. 7 n.º 8 c) and d) (beneficiaries and general insurance regime), art. 8 n.º 3, 6 (data
transmission, model), art. 14 n.º 3, 5, 6, 8, art. 26 n.º 1, 2, 4, 5, art. 33 n.º 3, 4, art. 38 n.º 2, 5, 6, 7, art. 39 n.º 1, 3, 6,
art. 40 n.º 1, art. 41 n.º 2, art. 42 n.º 1 c) and d) beyond the Boolean inputs, art. 47 n.º 4 (partly), 6, 7,
art. 51 n.º 1, 4 and 7, art. 53 n.º 2, 4 are organisational or refer to other acts.
-/

namespace Law.Acts.Lei_14_2014.P011

/-! ## Art. 7: tutor-accompanied driving -/

/-- Where the tutor's licence was issued. -/
inductive LicenceOrigin
  | portugalOrEU
  | recognisedInPortugal
  deriving DecidableEq, Repr

/-- Facts about a prospective tutor. `yearsSinceConviction = none` means no relevant conviction at all. -/
structure Tutor where
  origin : LicenceOrigin
  yearsSinceIssue : Nat
  yearsSinceRecognition : Nat
  yearsSinceConviction : Option Nat
  isInstructorOrExaminer : Bool
  remunerated : Bool

/-- Source: Lei 14/2014 [corpo] art. 7 n.º 3 a) (vigor 2026-07-05). Category B licence issued in PT or EU 10+ years ago, or recognised 5+ years ago and issued abroad 10+ years ago. -/
def licenceCondition (t : Tutor) : Bool :=
  match t.origin with
  | .portugalOrEU => decide (10 ≤ t.yearsSinceIssue)
  | .recognisedInPortugal => decide (5 ≤ t.yearsSinceRecognition) && decide (10 ≤ t.yearsSinceIssue)

/-- Source: Lei 14/2014 [corpo] art. 7 n.º 3 b) (vigor 2026-07-05). No conviction for a road crime or a serious/very serious road offence in the last five years. -/
def cleanRecord (t : Tutor) : Bool :=
  match t.yearsSinceConviction with
  | none => true
  | some y => decide (5 ≤ y)

/-- Source: Lei 14/2014 [corpo] art. 7 n.º 3 c) (vigor 2026-07-05). The tutor must not be a driving instructor or examiner. -/
def notInstructorOrExaminer (t : Tutor) : Bool := !t.isInstructorOrExaminer

/-- Source: Lei 14/2014 [corpo] art. 7 n.º 2 (vigor 2026-07-05). The tutor function cannot be remunerated in any way; n.º 3 a) to c): the three requirements are cumulative. -/
def canBeTutor (t : Tutor) : Bool :=
  !t.remunerated && licenceCondition t && cleanRecord t && notInstructorOrExaminer t

/-- Source: Lei 14/2014 [corpo] art. 7 n.º 5 (vigor 2026-07-05). Accompanied driving may neither carry passengers nor use motorways or equivalent roads. -/
def accompaniedDrivingPermitted (carriesPassengers onMotorway : Bool) : Bool :=
  !carriesPassengers && !onMotorway

/-- Source: Lei 14/2014 [corpo] art. 7 n.º 6 (vigor 2026-07-05). The tutor answers for damages and offences of the candidate unless they result from disobeying the tutor's instructions. -/
def tutorResponsible (resultsFromDisobedience : Bool) : Bool := !resultsFromDisobedience

/-- Source: Lei 14/2014 [corpo] art. 7 n.º 8 b) (vigor 2026-07-05). The insurer has recourse against the tutor when the conditions of n.º 5 were breached (n.º 8 a) excludes the recourse of art. 27 n.º 1 d) DL 291/2007 otherwise). -/
def insurerHasRecourseAgainstTutor (carriesPassengers onMotorway : Bool) : Bool :=
  !accompaniedDrivingPermitted carriesPassengers onMotorway

/-- Source: Lei 14/2014 [corpo] art. 7 n.º 4 (vigor 2026-07-05). The school must communicate the option to the IMT before the tutor-accompanied driving starts. -/
def communicationBeforeStart (communicationDay startDay : Nat) : Bool := decide (communicationDay ≤ startDay)

/-- Source: Lei 14/2014 [corpo] art. 7 n.º 9 (vigor 2026-07-05). The candidate can be put forward for the exam only 90 days after the declaration of n.º 4. -/
def canProposeForExam (daysSinceDeclaration : Nat) : Bool := decide (90 ≤ daysSinceDeclaration)

/-- Source: Lei 14/2014 [corpo] art. 7 n.º 11 (vigor 2026-07-05). A candidate who skipped the aptitude test and failed may propose again (self-proposal) only after four months. -/
def mayRetryAfterFailure (tookAptitudeTest : Bool) (monthsSinceFailure : Nat) : Bool :=
  tookAptitudeTest || decide (4 ≤ monthsSinceFailure)

/-- Source: Lei 14/2014 [corpo] art. 7 n.º 13 (vigor 2026-07-05). A tutor may follow at most five candidates per ten-year period: a new one is possible while fewer than five were followed. -/
def tutorCanTakeAnotherCandidate (candidatesInLastTenYears : Nat) : Bool :=
  decide (candidatesInLastTenYears < 5)

/-- A recognised foreign licence never qualifies a tutor unless it was issued at least 10 years ago. -/
theorem recognised_requires_ten_years (t : Tutor) (h : canBeTutor t = true)
    (ho : t.origin = .recognisedInPortugal) : 10 ≤ t.yearsSinceIssue := by
  simp only [canBeTutor, licenceCondition, ho, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- A tutor with a conviction less than five years old is excluded. -/
theorem recent_conviction_excludes (t : Tutor) (y : Nat) (hy : t.yearsSinceConviction = some y) (hlt : y < 5) :
    canBeTutor t = false := by
  have : cleanRecord t = false := by
    simp [cleanRecord, hy]; omega
  simp [canBeTutor, this]

/-- The four-month wait of n.º 11 does not apply to a candidate who took the aptitude test. -/
theorem retry_wait_only_without_test (m : Nat) : mayRetryAfterFailure true m = true := by
  simp [mayRetryAfterFailure]

/-! ## Art. 8: enrolment -/

/-- Source: Lei 14/2014 [corpo] art. 8 n.º 2 (vigor 1900-01-01). A candidate may enrol and start six months before reaching the minimum age of the category (ages in months). -/
def canEnrol (ageMonths minAgeMonths : Nat) : Bool := decide (minAgeMonths ≤ ageMonths + 6)

/-- Source: Lei 14/2014 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Teaching may start only after enrolment in a driving school. -/
def teachingMayStart (enrolled : Bool) : Bool := enrolled

/-- Source: Lei 14/2014 [corpo] art. 8 n.º 4 (vigor 1900-01-01). The enrolment form must contain identification, medical and (if applicable) psychological assessment information, and exam data. -/
def enrolmentFormComplete (hasIdentification hasMedical needsPsychological hasPsychological hasExamData : Bool) : Bool :=
  hasIdentification && hasMedical && (!needsPsychological || hasPsychological) && hasExamData

/-- Source: Lei 14/2014 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Exams are not booked and no licence is issued if the data sent to the IMT contain irregularities or inaccuracies. -/
def examsAndLicenceAllowed (dataHasIrregularities : Bool) : Bool := !dataHasIrregularities

/-- Source: Lei 14/2014 [corpo] art. 8 n.º 7 (vigor 1900-01-01). During practical teaching the candidate must carry a copy of the enrolment form. -/
def carriesEnrolmentCopyOk (practicalTeaching carriesCopy : Bool) : Bool := !practicalTeaching || carriesCopy

/-- Enrolment is possible exactly from the minimum age minus six months. -/
theorem canEnrol_threshold (minAge a : Nat) : canEnrol a minAge = true ↔ minAge ≤ a + 6 := by
  simp [canEnrol]

/-! ## Arts. 14 to 22: licence, idoneidade, start of activity -/

/-- Source: Lei 14/2014 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Operating a driving school requires a prior licence, except for EU/EEA companies acting under n.º 7. -/
def mayOperateSchool (hasLicence euEeaEstablished priorCommunicationMade meetsArts15to18And23 : Bool) : Bool :=
  hasLicence || (euEeaEstablished && priorCommunicationMade && meetsArts15to18And23)

/-- Source: Lei 14/2014 [corpo] art. 14 n.º 2 (vigor 1900-01-01). The licence is granted to companies meeting arts. 15 to 18. -/
def licenceGrantable (meetsArts15to18 : Bool) : Bool := meetsArts15to18

/-- Source: Lei 14/2014 [corpo] art. 14 n.º 4 (vigor 1900-01-01). Without an express decision within 60 days of the application and with the fees paid, the licence is tacitly granted. -/
def tacitlyGranted (daysSinceApplication : Nat) (expressDecision feesPaid : Bool) : Bool :=
  !expressDecision && feesPaid && decide (60 < daysSinceApplication)

/-- Facts that make a person (the company, or each partner, manager or director of a company) unfit. -/
structure Unfitness where
  suspendedByFinalDecision : Bool
  exploredCompulsorilyClosedSchool : Bool
  taughtUnlawfully : Bool
  yearsSinceDecision : Nat
  /-- Other period fixed by the decision or sentence, if any. -/
  otherPeriod : Option Nat

/-- Source: Lei 14/2014 [corpo] art. 15 n.º 2 (vigor 1900-01-01). The unfitness lapses five years after the decision, unless the decision fixes another period. -/
def unfitnessStillRuns (u : Unfitness) : Bool :=
  decide (u.yearsSinceDecision < u.otherPeriod.getD 5)

/-- Source: Lei 14/2014 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Unfit: suspended or barred by a final decision, explored a school closed under art. 33, or taught in unlicensed premises/vehicles/by unqualified persons; while the situation has not lapsed. -/
def unfit (u : Unfitness) : Bool :=
  (u.suspendedByFinalDecision || u.exploredCompulsorilyClosedSchool || u.taughtUnlawfully) && unfitnessStillRuns u

/-- Source: Lei 14/2014 [corpo] art. 15 n.º 1 (vigor 1900-01-01). For a legal person the situation of each partner, manager or administrator counts: the company is unfit if any member is. -/
def companyUnfit (members : List Unfitness) : Bool := members.any unfit

/-- One unfit member makes the company unfit. -/
theorem companyUnfit_of_member (members : List Unfitness) (u : Unfitness) (h : u ∈ members)
    (hu : unfit u = true) : companyUnfit members = true := by
  simp only [companyUnfit, List.any_eq_true]
  exact ⟨u, h, hu⟩

/-- An unfitness never revives: later in time it only lapses. -/
theorem unfit_antitone (u : Unfitness) (k : Nat) (h : unfit { u with yearsSinceDecision := u.yearsSinceDecision + k } = true) :
    unfit u = true := by
  simp only [unfit, unfitnessStillRuns, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  obtain ⟨h1, h2⟩ := h
  exact ⟨h1, by omega⟩

/-- Source: Lei 14/2014 [corpo] art. 19 n.º 2 (vigor 1900-01-01). A missing licensing condition must be supplied within 60 days of the IMT notification. -/
def conditionCuredInTime (daysSinceNotification : Nat) (cured : Bool) : Bool :=
  cured && decide (daysSinceNotification ≤ 60)

/-- Source: Lei 14/2014 [corpo] art. 22 n.º 1 (vigor 1900-01-01). After licensing (express or tacit) the company has 60 days to start, opening at least one school. -/
def startedInTime (daysSinceLicensing schoolsOpened : Nat) : Bool :=
  decide (1 ≤ schoolsOpened) && decide (daysSinceLicensing ≤ 60)

/-- Source: Lei 14/2014 [corpo] art. 22 n.º 2 (vigor 1900-01-01). The prior communication of opening or moving a school must identify the company, the location, and the scope, instructors and vehicles. -/
def openingCommunicationComplete (companyIdentified locationGiven scopeGiven instructorsGiven vehiclesGiven : Bool) : Bool :=
  companyIdentified && locationGiven && scopeGiven && instructorsGiven && vehiclesGiven

/-! ## Arts. 26 to 33: records, transmission, association, revocation, closure -/

/-- Source: Lei 14/2014 [corpo] art. 26 n.º 3 (vigor 1900-01-01). Registration data must be kept for at least five years. -/
def recordsRetainedLongEnough (yearsKept : Nat) : Bool := decide (5 ≤ yearsKept)

/-- Source: Lei 14/2014 [corpo] art. 28 n.º 1 (vigor 1900-01-01). A transfer is valid only to a company licensed under the law or operating under art. 14 n.º 7; otherwise void. -/
def transferValid (buyerLicensed buyerOperatesUnderArt14n7 : Bool) : Bool := buyerLicensed || buyerOperatesUnderArt14n7

/-- Source: Lei 14/2014 [corpo] art. 28 n.º 2 (vigor 1900-01-01). The transfer must be communicated to the IMT within 30 days after it takes effect. -/
def transferCommunicatedInTime (daysSinceTransfer : Nat) : Bool := decide (daysSinceTransfer ≤ 30)

/-- Source: Lei 14/2014 [corpo] art. 28 n.º 3 (vigor 1900-01-01). On the holder's death the head of the estate has 60 days to communicate the death and present proof of heirs or partition. -/
def deathCommunicatedInTime (daysSinceDeath : Nat) : Bool := decide (daysSinceDeath ≤ 60)

/-- Source: Lei 14/2014 [corpo] art. 28 n.º 4 (vigor 1900-01-01). Until partition the requirements of arts. 15 to 18 are ensured by the head of the estate or, if he does not meet them, by a manager he appoints. -/
def estateRequirementsEnsured (headMeets managerAppointedMeets : Bool) : Bool := headMeets || managerAppointedMeets

/-- Source: Lei 14/2014 [corpo] art. 28 n.º 5 (vigor 1900-01-01). Heirs who do not meet the
requirements have six months to transfer the school. -/
def heirsTransferredInTime (heirsMeetRequirements : Bool) (death today : Date)
    (transferred : Option Date) : Bool :=
  heirsMeetRequirements ||
    !Law.Prazos.emFalta (Law.Prazos.passaFim (Law.Prazos.addMonths death 6)) today transferred

/-- Death on 12 October 2025: the six months end on Sunday, 12 April 2026. A transfer of Monday the
13th is in time, one of the 30th is not. -/
example : heirsTransferredInTime false ⟨2025, 10, 12⟩ ⟨2026, 5, 2⟩ (some ⟨2026, 4, 13⟩) = true ∧
    heirsTransferredInTime false ⟨2025, 10, 12⟩ ⟨2026, 5, 2⟩ (some ⟨2026, 4, 30⟩) = false := by
  decide +kernel

/-- Source: Lei 14/2014 [corpo] art. 28 n.º 7 (vigor 1900-01-01). A transfer of shares must be communicated within 60 days, with proof that the new partners meet arts. 15 and 16. -/
def shareTransferCommunicatedOk (daysSinceTransfer : Nat) (newPartnersMeetArts15and16 : Bool) : Bool :=
  decide (daysSinceTransfer ≤ 60) && newPartnersMeetArts15and16

/-- Source: Lei 14/2014 [corpo] art. 31 n.º 2 (vigor 1900-01-01). The association is communicated to the IMT within 30 days; it allows heavy-vehicle theory in a light-vehicle school only if it has a suitably adapted theory room. -/
def sharedHeavyTheoryAllowed (daysSinceAssociation : Nat) (hasAdaptedRoom : Bool) : Bool :=
  decide (daysSinceAssociation ≤ 30) && hasAdaptedRoom

/-- Grounds for revoking the licence of the operating company (art. 32 n.º 1). -/
structure RevocationFacts where
  dissolved : Bool
  /-- Days since the licence was issued without the activity having started. -/
  notStartedAfterDays : Option Nat
  ceasedConditions : Bool
  /-- The exception of art. 17 n.º 2 b) applies. -/
  art17n2bException : Bool
  refusedAccess : Bool
  noSchoolAssociated : Bool
  heirsFailedToTransfer : Bool
  holderRequested : Bool
  /-- Days since the IMT notification to cure irregularities, if notified. -/
  daysSinceCureNotification : Option Nat

/-- Source: Lei 14/2014 [corpo] art. 32 n.º 2 (vigor 1900-01-01). Grounds d) and f) revoke only if the irregularities are not cured within 90 days after notification. -/
def uncuredAfter90 (daysSince : Option Nat) : Bool :=
  match daysSince with
  | none => false
  | some d => decide (90 < d)

/-- Source: Lei 14/2014 [corpo] art. 32 n.º 1 (vigor 1900-01-01). The IMT revokes the licence on dissolution, no start in 60 days, ceasing the art. 15 to 18 conditions (except art. 17 n.º 2 b)), refused access to records (uncured), no associated school, heirs' failure (uncured), or holder's request. -/
def licenceRevoked (f : RevocationFacts) : Bool :=
  f.dissolved
  || (match f.notStartedAfterDays with | none => false | some d => decide (60 < d))
  || (f.ceasedConditions && !f.art17n2bException)
  || (f.refusedAccess && uncuredAfter90 f.daysSinceCureNotification)
  || f.noSchoolAssociated
  || (f.heirsFailedToTransfer && uncuredAfter90 f.daysSinceCureNotification)
  || f.holderRequested

/-- Refusal of access to the records alone never revokes while the 90 days have not elapsed. -/
theorem refusal_within_90_days_not_revoked (f : RevocationFacts) (d : Nat) (hd : d ≤ 90)
    (hc : f.daysSinceCureNotification = some d)
    (h1 : f.dissolved = false) (h2 : f.notStartedAfterDays = none) (h3 : f.ceasedConditions = false)
    (h5 : f.noSchoolAssociated = false) (h6 : f.heirsFailedToTransfer = false) (h7 : f.holderRequested = false) :
    licenceRevoked f = false := by
  have hu : uncuredAfter90 f.daysSinceCureNotification = false := by
    simp [uncuredAfter90, hc]; omega
  simp [licenceRevoked, hu, h1, h2, h3, h5, h6, h7]

/-- Facts for compulsory closure of a school (art. 33 n.º 1). -/
structure ClosureFacts where
  seriousRisk : Bool
  uncorrectedOrBreaking : Bool
  buyerFailsConditions : Bool
  operationAssigned : Bool
  licenceRevoked : Bool
  daysSinceCureNotification : Option Nat

/-- Source: Lei 14/2014 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Closure under a) and b) can be decided only if the irregularities were not cured within 90 days after notification. -/
def closureNoticeElapsed (c : ClosureFacts) : Bool := uncuredAfter90 c.daysSinceCureNotification

/-- Source: Lei 14/2014 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Compulsory closure in cases a) and b) (after 90 days), c) buyer fails arts. 15 to 18, d) assignment of operation, e) licence revoked. -/
def mustClose (c : ClosureFacts) : Bool :=
  (c.seriousRisk && closureNoticeElapsed c) || (c.uncorrectedOrBreaking && closureNoticeElapsed c)
  || c.buyerFailsConditions || c.operationAssigned || c.licenceRevoked

/-- Source: Lei 14/2014 [corpo] art. 33 n.º 5 a) (vigor 1900-01-01). A company that wishes to close a school must notify the IMT 20 days in advance. -/
def voluntaryClosureNoticeOk (daysNotice : Nat) : Bool := decide (20 ≤ daysNotice)

/-- Even a serious risk to people's safety (art. 33 n.º 1 a)) does not by itself justify closure: the 90 days must elapse first. -/
theorem closure_a_needs_90_days (c : ClosureFacts) (d : Nat) (hd : d ≤ 90) (hc : c.daysSinceCureNotification = some d)
    (h2 : c.uncorrectedOrBreaking = false) (h3 : c.buyerFailsConditions = false) (h4 : c.operationAssigned = false)
    (h5 : c.licenceRevoked = false) : mustClose c = false := by
  have hu : closureNoticeElapsed c = false := by
    simp [closureNoticeElapsed, uncuredAfter90, hc]; omega
  simp [mustClose, hu, h2, h3, h4, h5]

/-! ## Arts. 37 to 50: instructors -/

/-- Facts about an instructor candidate. -/
structure InstructorCandidate where
  has12thGrade : Bool
  yearsWithFullB : Nat
  hasPedagogicalCertificate : Bool
  /-- Simultaneously attending the pedagogical course and proving completion before the exam (art. 37 n.º 2). -/
  pedagogicalCourseFinishedBeforeExam : Bool
  attendedInstructorCourse : Bool
  passedJuryExam : Bool
  unfitArt15a : Bool
  unfitArt15c : Bool
  medicalGroup2 : Bool

/-- Source: Lei 14/2014 [corpo] art. 37 n.º 1 (vigor 1900-01-01). Access to the profession of instructor: 12th grade, 2 years of full category B licence, pedagogical certificate, course, jury exam, fit under art. 15 n.º 1 a) and c), Group 2 aptitude. -/
def instructorAccess (c : InstructorCandidate) : Bool :=
  c.has12thGrade && decide (2 ≤ c.yearsWithFullB) && c.hasPedagogicalCertificate && c.attendedInstructorCourse
  && c.passedJuryExam && !c.unfitArt15a && !c.unfitArt15c && c.medicalGroup2

/-- Source: Lei 14/2014 [corpo] art. 37 n.º 2 (vigor 1900-01-01). Without the pedagogical certificate the candidate may follow both courses at once, proving completion before the exam proposal. -/
def instructorAccessWithSimultaneousCourse (c : InstructorCandidate) : Bool :=
  instructorAccess { c with hasPedagogicalCertificate := c.hasPedagogicalCertificate || c.pedagogicalCourseFinishedBeforeExam }

/-- Source: Lei 14/2014 [corpo] art. 38 n.º 3 (vigor 1900-01-01). The practical training in real
teaching context lasts at most one year. -/
def practicalTrainingWithinLimit (started ended : Date) : Bool :=
  decide (ended ≤ Law.Prazos.addMonths started 12)

/-- Begun on 10 January 2025: a year and twenty days are more than a year. -/
example : practicalTrainingWithinLimit ⟨2025, 1, 10⟩ ⟨2026, 1, 10⟩ = true ∧
    practicalTrainingWithinLimit ⟨2025, 1, 10⟩ ⟨2026, 1, 30⟩ = false := by decide

/-- Source: Lei 14/2014 [corpo] art. 38 n.º 4 (vigor 1900-01-01). Practical training is supervised by an instructor with at least five consecutive years of experience. -/
def supervisorQualified (consecutiveYears : Nat) : Bool := decide (5 ≤ consecutiveYears)

/-- Source: Lei 14/2014 [corpo] art. 38 n.º 8 (vigor 1900-01-01). A candidate who does not finish the practical training within one year must restart the course. -/
def mustRestartCourse (started today : Date) (finished : Option Date) : Bool :=
  Law.Prazos.emFalta (Law.Prazos.addMonths started 12) today finished

/-- Training begun on 10 January 2025, unfinished: the course restarts from 11 January 2026. -/
example : [10, 11].map (fun d => mustRestartCourse ⟨2025, 1, 10⟩ ⟨2026, 1, d⟩ none) =
    [false, true] := by decide

/-- Source: Lei 14/2014 [corpo] art. 39 n.º 2 (vigor 1900-01-01). After the theory the candidate must request the theory test within 30 days. -/
def theoryRequestInTime (daysSinceTheory : Nat) : Bool := decide (daysSinceTheory ≤ 30)

/-- Source: Lei 14/2014 [corpo] art. 39 n.º 4 (vigor 1900-01-01). After the practical training the candidate must request the practical test within 30 days. -/
def practicalRequestInTime (daysSincePractical : Nat) : Bool := decide (daysSincePractical ≤ 30)

/-- The end of a period of an administrative procedure, passed from a Saturday, Sunday or holiday
to the next working day. Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def passaFimAdm (fim : Date) : Date :=
  Date.ofDays (Law.Prazos.roll Law.Prazos.calendario.opn fim.toDays)

/-- Source: Lei 14/2014 [corpo] art. 39 n.º 5 (vigor 1900-01-01). After failure or absence the exam
may be restarted, exempt from the course, once only and within two years. -/
def examRestartAllowed (previousRestarts : Nat) (excluded restarted : Date) : Bool :=
  decide (previousRestarts = 0) &&
    decide (restarted ≤ passaFimAdm (Law.Prazos.addMonths excluded 24))

/-- Excluded on 12 April 2024: the two years end on Sunday, 12 April 2026. -/
example : examRestartAllowed 0 ⟨2024, 4, 12⟩ ⟨2026, 4, 13⟩ = true ∧
    examRestartAllowed 0 ⟨2024, 4, 12⟩ ⟨2026, 4, 30⟩ = false := by
  decide +kernel

/-- Source: Lei 14/2014 [corpo] art. 40 n.º 2 (vigor 1900-01-01). The theory result is communicated to the training entity within 10 days; the practical training must start within the 30 days after that. -/
def theoryResultFlowOk (daysToCommunicate daysToStartPractice : Nat) : Bool :=
  decide (daysToCommunicate ≤ 10) && decide (daysToStartPractice ≤ 30)

/-- Source: Lei 14/2014 [corpo] art. 41 n.º 1 (vigor 1900-01-01). The practical test comprises a theory lesson, a driving competence check and a category B practical lesson, all assessed by the jury. -/
def practicalTestPassed (theoryLessonOk competenceOk practicalLessonOk : Bool) : Bool :=
  theoryLessonOk && competenceOk && practicalLessonOk

/-- Source: Lei 14/2014 [corpo] art. 41 n.º 3 (vigor 1900-01-01). The jury must include an instructor with at least five years of experience (experience of each member in years). -/
def juryComposed (memberExperienceYears : List Nat) : Bool := memberExperienceYears.any (fun y => decide (5 ≤ y))

/-- Source: Lei 14/2014 [corpo] art. 41 n.º 4 (vigor 1900-01-01). Those who pass are qualified for categories B1 and B after requesting the title. -/
def qualifiedAfterPracticalTest (passed titleRequested : Bool) : Bool := passed && titleRequested

/-- Driving licence categories mentioned in arts. 42 and 44. -/
inductive Categoria
  | AM | A1 | A2 | A | B1 | B | BE | C1 | C1E | C | CE | D1 | D1E | D | DE
  deriving DecidableEq, Repr

/-- Categories whose teaching depends on art. 42 n.º 1. -/
def specificCategories : List Categoria :=
  [.AM, .A1, .A2, .A, .BE, .C1, .C1E, .C, .CE, .D1, .D1E, .D, .DE]

/-- Exam families of art. 42 n.º 2: A, C, D, E. -/
inductive ExamFamily
  | A | C | D | E
  deriving DecidableEq, Repr

/-- Source: Lei 14/2014 [corpo] art. 42 n.º 2 (vigor 1900-01-01). Categories whose teaching is enabled by approval in each exam family. -/
def enabledBy : ExamFamily → List Categoria
  | .A => [.AM, .A1, .A2, .A]
  | .C => [.C1, .C]
  | .D => [.D1, .D]
  | .E => [.C1E, .CE, .D1E, .DE]

/-- Source: Lei 14/2014 [corpo] art. 42 n.º 1 (vigor 1900-01-01). Teaching a category needs: category B instructor for 1+ year, 2+ years of the licence of that category, the specific course and the specific exams. -/
def mayTeachSpecific (yearsAsInstructorB yearsWithLicence : Nat) (attendedSpecificCourse passedSpecificExams : Bool) : Bool :=
  decide (1 ≤ yearsAsInstructorB) && decide (2 ≤ yearsWithLicence) && attendedSpecificCourse && passedSpecificExams

/-- Category BE is in the list of art. 42 n.º 1 but no exam family of n.º 2 enables it. -/
theorem categoriaBE_not_enabled_by_exam : ∀ f : ExamFamily, Categoria.BE ∉ enabledBy f := by
  intro f; cases f <;> decide

/-- All other categories of art. 42 n.º 1 are reached by some exam family. -/
theorem others_enabled_by_exam :
    ∀ c ∈ specificCategories, c ≠ Categoria.BE → ∃ f : ExamFamily, c ∈ enabledBy f := by
  intro c hc hne
  cases c <;> first
    | exact absurd rfl hne
    | exact ⟨.A, by decide⟩
    | exact ⟨.C, by decide⟩
    | exact ⟨.D, by decide⟩
    | exact ⟨.E, by decide⟩
    | (exfalso; simp [specificCategories] at hc)

/-- Source: Lei 14/2014 [corpo] art. 44 n.º 1 (vigor 1900-01-01). Teaching C1E and CE depends on being active as a category C instructor; D1E and DE on category D. -/
def mayTeachEAfterActivity (target : Categoria) (activeInstructorC activeInstructorD : Bool) : Bool :=
  match target with
  | .C1E | .CE => activeInstructorC
  | .D1E | .DE => activeInstructorD
  | _ => true

/-- Source: Lei 14/2014 [corpo] art. 44 n.º 2 (vigor 1900-01-01). Specific training and exam for category E are required only for the first qualification in the categories of art. 42 n.º 2 d). -/
def categoryETrainingRequired (firstQualification : Bool) : Bool := firstQualification

/-- Source: Lei 14/2014 [corpo] art. 44 n.º 3 (vigor 1900-01-01). Instructors holding the category BE licence for more than three years may teach BE without the specific course and exams. -/
def mayTeachBE (beSince : Option Date) (today : Date)
    (attendedSpecificCourse passedSpecificExams : Bool) : Bool :=
  beSince.any (fun d => decide (Law.Prazos.addMonths d 36 < today)) ||
    (attendedSpecificCourse && passedSpecificExams)

/-- BE licence since 10 January 2023: three years to the day are not enough; three years and twenty
days are. -/
example : mayTeachBE (some ⟨2023, 1, 10⟩) ⟨2026, 1, 10⟩ false false = false ∧
    mayTeachBE (some ⟨2023, 1, 10⟩) ⟨2026, 1, 30⟩ false false = true := by decide

/-- Source: Lei 14/2014 [corpo] art. 47 n.º 2 (vigor 1900-01-01). The title is valid until the holder turns 30, 35, 40, 45, 50, 55 and 60 and afterwards by the licence revalidation period (parameter `afterSixty`). Returns the age at which the title expires. -/
def titleExpiryAge (age afterSixty : Nat) : Nat :=
  if age < 30 then 30 else if age < 35 then 35 else if age < 40 then 40 else if age < 45 then 45
  else if age < 50 then 50 else if age < 55 then 55 else if age < 60 then 60 else age + afterSixty

/-- Between ages 25 and 60 the title lasts at most five years and always ends later than the issue age. -/
theorem titleExpiry_bounds (age afterSixty : Nat) (h : age < 60) (h0 : 25 ≤ age) :
    age < titleExpiryAge age afterSixty ∧ titleExpiryAge age afterSixty ≤ age + 5 := by
  unfold titleExpiryAge
  repeat' split
  all_goals omega

/-- Source: Lei 14/2014 [corpo] art. 47 n.º 3 (vigor 1900-01-01). The title must be
revalidated in the six months before the end of its validity, after a refresher course passed.

`expiry`: the last day of validity. -/
def revalidationWindowOpen (expiry today : Date) (coursePassed : Bool) : Bool :=
  decide (Law.Prazos.mesesAntes expiry 6 ≤ today) && decide (today ≤ expiry) && coursePassed

/-- Valid until 30 July 2026: the window opens on 30 January, and not twenty days before. -/
example : [10, 29, 30].map (fun d => revalidationWindowOpen ⟨2026, 7, 30⟩ ⟨2026, 1, d⟩ true) =
    [false, false, true] := by decide

/-- State of an instructor's professional title. -/
inductive TitleStatus
  | valid
  | impeded
  | lapsed
  deriving DecidableEq, Repr

/-- Source: Lei 14/2014 [corpo] art. 47 n.º 5 (vigor 1900-01-01). After expiry without revalidation
the instructor is barred from practising and has two years to revalidate, after which the title
lapses and cannot be revalidated.

`expiry`: the last day of validity; `revalidated`: the day of the revalidation, if any. -/
def titleStatus (revalidated : Option Date) (expiry today : Date) : TitleStatus :=
  let fim := passaFimAdm (Law.Prazos.addMonths expiry 24)
  if today ≤ expiry then .valid
  else if revalidated.any (fun d => decide (d ≤ fim) && decide (d ≤ today)) then .valid
  else if today ≤ fim then .impeded else .lapsed

/-- Expired on 12 April 2024: impeded up to Monday, 13 April 2026, lapsed after it. A revalidation
of the 13th is in time, and one of the 14th does not save the title. -/
example : titleStatus none ⟨2024, 4, 12⟩ ⟨2026, 4, 13⟩ = .impeded ∧
    titleStatus none ⟨2024, 4, 12⟩ ⟨2026, 4, 30⟩ = .lapsed ∧
    titleStatus (some ⟨2026, 4, 13⟩) ⟨2024, 4, 12⟩ ⟨2026, 4, 30⟩ = .valid ∧
    titleStatus (some ⟨2026, 4, 14⟩) ⟨2024, 4, 12⟩ ⟨2026, 4, 30⟩ = .lapsed := by
  decide +kernel

/-- Source: Lei 14/2014 [corpo] art. 47 n.º 1 (vigor 1900-01-01). Idoneidade (art. 37 n.º 1 f)) and medical/psychological aptitude (g)) are verified permanently. -/
def mayPractise (status : TitleStatus) (fitArt37f aptitudeArt37g : Bool) : Bool :=
  decide (status = .valid) && fitArt37f && aptitudeArt37g

/-- An instructor whose title has expired and is not revalidated may never practise. -/
theorem expired_not_practising (expiry today : Date) (h : expiry < today) (f g : Bool) :
    mayPractise (titleStatus none expiry today) f g = false := by
  have hn : ¬ today ≤ expiry := Nat.not_le.mpr h
  by_cases h2 : today ≤ passaFimAdm (Law.Prazos.addMonths expiry 24) <;>
    simp [mayPractise, titleStatus, hn, h2]

/-- Source: Lei 14/2014 [corpo] art. 49 (vigor 1900-01-01). Armed-forces and security-force driving
monitors may obtain an instructor title within two years, if they meet art. 37 n.º 1 a), b) and f).

`since`: the day the qualifying situation began; `requested`: the day of the request to the IMT. -/
def monitorMayGetTitle (inQualifyingSituation : Bool) (since requested : Date)
    (has12thGrade : Bool) (yearsWithFullB : Nat) (fitArt37f : Bool) : Bool :=
  inQualifyingSituation && decide (requested ≤ passaFimAdm (Law.Prazos.addMonths since 24)) &&
    has12thGrade && decide (2 ≤ yearsWithFullB) && fitArt37f

/-- In the reserve since 12 April 2024: a request of 30 April 2026 is late. -/
example : monitorMayGetTitle true ⟨2024, 4, 12⟩ ⟨2026, 4, 13⟩ true 2 true = true ∧
    monitorMayGetTitle true ⟨2024, 4, 12⟩ ⟨2026, 4, 30⟩ true 2 true = false := by
  decide +kernel

/-- Source: Lei 14/2014 [corpo] art. 50 n.º 1 (vigor 1900-01-01). The IMT revokes the title of an instructor who taught in unlicensed premises or in non-compliant vehicles, or was finally convicted of a crime in the exercise of the profession. -/
def instructorTitleRevoked (taughtUnlawfully convictedInProfession : Bool) : Bool := taughtUnlawfully || convictedInProfession

/-- Source: Lei 14/2014 [corpo] art. 50 n.º 2 (vigor 1900-01-01). A new title can be requested five years after the final revocation decision, by passing the art. 39 n.º 1 exam or recognition. -/
def newTitleRequestAllowed (yearsSinceRevocation : Nat) (passedExamOrRecognition : Bool) : Bool :=
  decide (5 ≤ yearsSinceRevocation) && passedExamOrRecognition

/-! ## Arts. 51 to 56: school directors -/

/-- Source: Lei 14/2014 [corpo] art. 51 n.º 6 (vigor 1900-01-01). Temporary substitution of the director may not exceed 45 days in each calendar year. -/
def substitutionWithinLimit (daysAlreadyInYear newDays : Nat) : Bool := decide (daysAlreadyInYear + newDays ≤ 45)

/-- Source: Lei 14/2014 [corpo] art. 51 n.º 5 (vigor 1900-01-01). Temporary substitution must be communicated to the IMT within two days of its start. -/
def substitutionCommunicatedInTime (daysSinceStart : Nat) : Bool := decide (daysSinceStart ≤ 2)

/-- Source: Lei 14/2014 [corpo] art. 51 n.º 2 (vigor 1900-01-01). The company must have at least one certified director qualified for the categories taught in all its schools. -/
def hasQualifiedDirector (directorsCertifiedAndQualified : Nat) : Bool := decide (1 ≤ directorsCertifiedAndQualified)

/-- Source: Lei 14/2014 [corpo] art. 51 n.º 3 (vigor 1900-01-01). The director may teach only in schools run by the company where he works. -/
def directorMayTeachAt (schoolIsOfHisCompany : Bool) : Bool := schoolIsOfHisCompany

/-- Source: Lei 14/2014 [corpo] art. 53 n.º 1 (vigor 1900-01-01). Access to director: 12th grade, valid instructor title for five years, pedagogical certificate, director course, IMT exam. -/
def directorAccess (has12thGrade : Bool) (yearsValidInstructorTitle : Nat) (pedagogicalCertificate directorCourse passedExam : Bool) : Bool :=
  has12thGrade && decide (5 ≤ yearsValidInstructorTitle) && pedagogicalCertificate && directorCourse && passedExam

/-- Source: Lei 14/2014 [corpo] art. 53 n.º 3 (vigor 1900-01-01). Candidates who fail or miss the exam may repeat it, exempt from the course, once only. -/
def directorExamRepeatExempt (previousRepeats : Nat) : Bool := decide (previousRepeats = 0)

/-- Source: Lei 14/2014 [corpo] art. 56 n.º 1 (vigor 1900-01-01). The director certificate is revoked if the director is finally convicted of a crime in the exercise of the profession. -/
def directorCertificateRevoked (convictedInProfession : Bool) : Bool := convictedInProfession

/-- Source: Lei 14/2014 [corpo] art. 56 n.º 2 (vigor 1900-01-01). A new certificate can be requested five years after the final revocation, observing art. 54 n.º 2 or through recognition (art. 55). -/
def newCertificateRequestAllowed (yearsSinceRevocation : Nat) (observesArt54n2OrRecognition : Bool) : Bool :=
  decide (5 ≤ yearsSinceRevocation) && observesArt54n2OrRecognition

/-- Source: Lei 14/2014 [corpo] art. 56 n.º 3 (vigor 1900-01-01). Revocation or caducity of the instructor title causes the director certificate to lapse. -/
def directorCertificateLapses (instructorTitleRevokedOrLapsed : Bool) : Bool := instructorTitleRevokedOrLapsed

/-- A director whose instructor title was revoked under art. 50 n.º 1 loses the certificate. -/
theorem revoked_title_ends_certificate (a b : Bool) (h : instructorTitleRevoked a b = true) :
    directorCertificateLapses (instructorTitleRevoked a b) = true := by
  simpa [directorCertificateLapses] using h

end Law.Acts.Lei_14_2014.P011
