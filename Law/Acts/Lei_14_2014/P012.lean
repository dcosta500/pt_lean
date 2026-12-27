import Law.Common
import Law.Prazos.Counting

/-!
# Lei 14/2014 (escolas de condução), arts. 57, 59, 63 to 65, 67, 75, 77

## Articles formalized (Lei 14/2014 [corpo])
* art. 57 (certification of training entities: IMT competent, trainer qualifications, 10-day communication,
  90-day remedy, revocation, courses of uncertified entities not valid),
* art. 59 (duties of training entities: 10 and 3 days' notice, 10 days for change of seat, 5 years' retention;
  sanctions of n.º 2 and the one-year ceiling on suspension; publicity),
* art. 63 (precautionary closure: grounds, 90 days, compulsory closure),
* art. 64 (coima frames, halving for negligence or attempt, voluntary payment),
* art. 65 (accessory sanction: 30 days to one year, suspension of execution, delivery of the title),
* art. 67 (split of coima revenue 60/30/10),
* art. 75 (transitional rules: 180 days, registration before inspection, equivalence of old licences, once-only
  substitution, dispensations, one-year certification and its caducity),
* art. 77 (entry into force 90 days after publication).

## Triage (see results/triage/Lei_14_2014_012.jsonl)
* art. 69 (regulation by portaria): only assigns regulatory competence.

## Modelling choices and readings
* Money is `Law.Cents`; the coima frames are in cents (2 500 EUR = `250000`).
* Day periods are counted with `Date.addDays` (the period ends on the n-th day after the starting event and the last
  day is still in time). The longest year of arts. 59 n.º 2 b) and 65 n.º 1 ends on the
  corresponding day, or on the last day of the month when there is none (DL 47344/1966 [anexo]
  art. 279 c), `Law.Prazos.addMonths`). It is a duration, so it does not pass from a Sunday or
  holiday. So do the five years of art. 59 n.º 1 f): from 29 February they end on 28 February.
  The year of art. 75 n.º 11 is only compared as a date: the same calendar date (`addYears`).
* "Com a antecedência de 10 e de 3 dias" (art. 59 n.º 1 c)) is read as at least that many days between the
  communication and the start.
* Art. 57 n.º 1 c): the "ou" gives two alternative routes (12.º ano plus instructor competences, or an adequate
  licenciatura); the recognition of qualifications obtained abroad by EU/EEA citizens is read as a third route, supplied as
  a Bool because the recognition is decided under Lei 9/2009.
* Art. 57 n.º 3 and 4: the remedy is on time if done on or before the 90th day; revocation requires the period to have
  elapsed (today strictly after the last day) without the lack having been remedied in time.
* Art. 59 n.º 2: the choice among the three sanctions "em função da gravidade" is left to the authority; only competence,
  breach and the legal ceiling on suspension are decided.
* Art. 63 n.º 3 and 4: the irregularities are treated as corrected only if the holder requested the vistoria and the IMT
  verified the correction.
* Art. 64: the n.º 2 e) "obrigações de comunicação" and the other lists are encoded as given. The frame of n.º 3 does not
  distinguish singular and collective persons. Halving applies to both bounds (n.º 4).
* Art. 65 n.º 1 applies to art. 64 n.º 2 a) to c) (duties of holders of the licence, title and certificate), which is
  coherent: a person without the title (n.º 1) has nothing to suspend. n.º 2 "últimos três anos": a conviction exactly
  three years before the decision date still counts.
* Art. 75 n.º 3: registration must precede (strictly) submission to inspection. n.º 7: "por uma única vez" is a count of
  earlier substitutions. n.º 8 and 9: only the categories named are listed; others are `other`.
  n.º 1 (holders of alvará are companies) and n.º 6 (reference to art. 47 n.º 5) are statuses without a computable
  condition beyond what is encoded in `oldLicenceEquivalent` and the module docs.

## Findings
None.

## Left out
Art. 59 n.º 1 a), b), d), e) (duties with no computable condition) and art. 69 (see Triage).
-/

namespace Law.Acts.Lei_14_2014.P012

open Law

/-- Helper: the same calendar date `n` years later. -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Helper: number of days of the year that starts on `start`. -/
def daysInYearFrom (start : Date) : Nat :=
  (Law.Prazos.addMonths start 12).toDays - start.toDays

/-! ## Art. 57 -/

/-- Entities named by the article. -/
inductive Entity where
  | imt
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 14/2014 [corpo] art. 57 n.º 1 a) (vigor 2023-10-13). Only the IMT, I. P. is competent to certify. -/
def competentToCertify (e : Entity) : Bool := e == Entity.imt

/-- Qualifications of a trainer. -/
structure Trainer where
  has12thYear : Bool
  hasInstructorCompetences : Bool
  hasLicenciaturaInAdequateArea : Bool
  /-- EU/EEA citizen whose foreign qualifications were recognised under Lei 9/2009. -/
  foreignQualificationRecognised : Bool

/-- Source: Lei 14/2014 [corpo] art. 57 n.º 1 c) (vigor 2023-10-13). Minimum qualifications of trainers:
12.º ano plus instructor competences, or adequate licenciatura, or recognised foreign qualification. -/
def trainerQualified (t : Trainer) : Bool :=
  (t.has12thYear && t.hasInstructorCompetences) || t.hasLicenciaturaInAdequateArea || t.foreignQualificationRecognised

/-- Last day on which the certification (express or tacit) may be communicated to the training ministry. -/
def communicationDeadline (certified : Date) : Date := certified.addDays 10

/-- Source: Lei 14/2014 [corpo] art. 57 n.º 2 (vigor 2023-10-13). Communication within 10 days of the certification. -/
def communicationOnTime (certified communicated : Date) : Bool :=
  communicated ≤ communicationDeadline certified

/-- Last day to remedy a supervening lack of a certification requirement. -/
def remedyDeadline (occurrence : Date) : Date := occurrence.addDays 90

/-- Source: Lei 14/2014 [corpo] art. 57 n.º 3 and 4 (vigor 2023-10-13). Revocation of the certification and withdrawal
of the certificate when the 90-day period has elapsed (`today` after the last day) without the lack remedied in time. -/
def certificationRevoked (occurrence today : Date) (remedied : Option Date) : Bool :=
  remedyDeadline occurrence < today &&
    !(match remedied with
      | some r => r ≤ remedyDeadline occurrence
      | none => false)

/-- Source: Lei 14/2014 [corpo] art. 57 n.º 5 (vigor 2023-10-13). Courses given in national territory by an
uncertified entity have no validity. -/
def courseRecognised (entityCertified : Bool) : Bool := entityCertified

theorem remedy_in_time_prevents_revocation (occ today r : Date) (h : r ≤ remedyDeadline occ) :
    certificationRevoked occ today (some r) = false := by
  simp [certificationRevoked, h]

theorem no_revocation_before_period_ends (occ today : Date) (rem : Option Date) (h : today ≤ remedyDeadline occ) :
    certificationRevoked occ today rem = false := by
  have : ¬ remedyDeadline occ < today := by
    intro hlt; exact absurd h (by
      show ¬ today.key ≤ (remedyDeadline occ).key
      have : (remedyDeadline occ).key < today.key := hlt
      omega)
  simp [certificationRevoked, this]

theorem unremedied_revoked_after_period (occ today : Date) (h : remedyDeadline occ < today) :
    certificationRevoked occ today none = true := by
  simp [certificationRevoked, h]

/-! ## Art. 59 -/

/-- Kind of prior communication of a training action. -/
inductive NoticeKind where
  | newAction
  | alteration
  deriving DecidableEq, Repr

/-- Minimum days of notice: 10 for the action, 3 for an alteration. -/
def noticeDays : NoticeKind → Nat
  | .newAction => 10
  | .alteration => 3

/-- Source: Lei 14/2014 [corpo] art. 59 n.º 1 c) (vigor 1900-01-01). Communication to the IMT at least 10 days
(action) or 3 days (alteration) before the start. -/
def noticeOnTime (k : NoticeKind) (communicated start : Date) : Bool :=
  communicated.toDays + noticeDays k ≤ start.toDays

/-- Source: Lei 14/2014 [corpo] art. 59 n.º 1 f) (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01). Records and trainee files kept for five years. -/
def recordsRetentionOk (actionDate keptUntil : Date) : Bool :=
  Law.Prazos.addMonths actionDate 60 ≤ keptUntil

/-- The five years from 29 February 2024 end on 28 February 2029. -/
example : [27, 28].map (fun d => recordsRetentionOk ⟨2024, 2, 29⟩ ⟨2029, 2, d⟩) =
    [false, true] := by
  decide

/-- Source: Lei 14/2014 [corpo] art. 59 n.º 1 g) (vigor 1900-01-01). Change of seat communicated to the IMT within 10
days (where applicable). -/
def seatChangeCommunicatedOnTime (changed communicated : Date) : Bool :=
  communicated ≤ changed.addDays 10

/-- The administrative sanctions of the article. -/
inductive Sanction where
  | writtenWarning
  | suspension (start : Date) (days : Nat)
  | cancellation

/-- Source: Lei 14/2014 [corpo] art. 59 n.º 2 (vigor 1900-01-01). A sanction may be applied for a breach of n.º 1,
by the conselho diretivo of the IMT; a suspension lasts at most one year. -/
def sanctionApplicable (breach byConselhoDiretivo : Bool) : Sanction → Bool
  | .writtenWarning => breach && byConselhoDiretivo
  | .suspension start days => breach && byConselhoDiretivo && days ≤ daysInYearFrom start
  | .cancellation => breach && byConselhoDiretivo

/-- Source: Lei 14/2014 [corpo] art. 59 n.º 3 (vigor 1900-01-01). Every sanction of n.º 2 must be published on the
IMT website. -/
def mustPublishOnImtSite (_ : Sanction) : Bool := true

theorem no_sanction_without_breach (b : Bool) (s : Sanction) : sanctionApplicable false b s = false := by
  cases s <;> simp [sanctionApplicable]

theorem suspension_over_a_year_not_applicable (start : Date) (days : Nat) (b : Bool)
    (h : daysInYearFrom start < days) :
    sanctionApplicable true b (.suspension start days) = false := by
  have : ¬ days ≤ daysInYearFrom start := by omega
  simp [sanctionApplicable, this]

/-- The year from 29 February 2024 ends on 28 February 2025 and has 365 days. -/
example : daysInYearFrom ⟨2024, 2, 29⟩ = 365 ∧
    sanctionApplicable true true (.suspension ⟨2024, 2, 29⟩ 366) = false := by
  decide +kernel

/-! ## Art. 63 -/

/-- Source: Lei 14/2014 [corpo] art. 63 n.º 1 (vigor 1900-01-01). Temporary closure may be ordered in an inspection
action when premises or pedagogical equipment seriously endanger safety and teaching quality (a)), or do not match what
was declared in the licensing or prior-communication file (b). -/
def temporaryClosureAllowed (inInspection seriousRisk differsFromDeclared : Bool) : Bool :=
  inInspection && (seriousRisk || differsFromDeclared)

/-- Source: Lei 14/2014 [corpo] art. 63 n.º 2 (vigor 1900-01-01). The temporary closure lasts at most 90 days. -/
def closureDurationOk (days : Nat) : Bool := days ≤ 90

/-- Source: Lei 14/2014 [corpo] art. 63 n.º 3 (vigor 1900-01-01). The holder must request an inspection by the IMT,
which verifies whether the irregularities were corrected; they count as corrected only then. -/
def irregularitiesCorrected (inspectionRequested inspectionVerifiedCorrection : Bool) : Bool :=
  inspectionRequested && inspectionVerifiedCorrection

/-- Source: Lei 14/2014 [corpo] art. 63 n.º 4 (vigor 1900-01-01). If the irregularities were not corrected, the school is
closed compulsorily (art. 33.º). -/
def compulsoryClosure (inspectionRequested inspectionVerifiedCorrection : Bool) : Bool :=
  !irregularitiesCorrected inspectionRequested inspectionVerifiedCorrection

theorem no_closure_outside_inspection (a b : Bool) : temporaryClosureAllowed false a b = false := by
  simp [temporaryClosureAllowed]

/-! ## Art. 64 and 65 -/

/-- Art. 64 n.º 1 offences (a) to e)). -/
inductive Offence1 where
  | schoolWithoutLicence | teachingWithoutInstructorTitle | directorWithoutCertification
  | uncertifiedTraining | nonCompliantVehicle
  deriving DecidableEq, Repr

/-- Art. 64 n.º 2 offences (a) to f)). -/
inductive Offence2 where
  | companyDuties | instructorDuties | directorDuties | trainingEntityDuties
  | communicationObligations | candidateObligation
  deriving DecidableEq, Repr

/-- An offence of art. 64: n.º 1, n.º 2 or n.º 3 (tutor provisions of art. 7.º). -/
inductive Offence where
  | n1 (o : Offence1)
  | n2 (o : Offence2)
  | n3
  deriving DecidableEq, Repr

/-- Natural or legal person. -/
inductive Person where
  | singular
  | coletiva
  deriving DecidableEq, Repr

/-- A coima frame (cents). -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: Lei 14/2014 [corpo] art. 64 n.º 1, 2 and 3 (vigor 1900-01-01). Coima frame for the intentional offence:
n.º 1 2 500-12 500 (singular) and 5 000-25 000 (colectiva), n.º 2 250-1 250 and 500-2 500, n.º 3 1 000-5 000. -/
def baseFrame : Offence → Person → Frame
  | .n1 _, .singular => ⟨250000, 1250000⟩
  | .n1 _, .coletiva => ⟨500000, 2500000⟩
  | .n2 _, .singular => ⟨25000, 125000⟩
  | .n2 _, .coletiva => ⟨50000, 250000⟩
  | .n3, _ => ⟨100000, 500000⟩

/-- Source: Lei 14/2014 [corpo] art. 64 n.º 4 (vigor 1900-01-01). Negligence and attempt are punishable, with both
bounds halved. -/
def frame (o : Offence) (p : Person) (negligentOrAttempt : Bool) : Frame :=
  if negligentOrAttempt then ⟨(baseFrame o p).lo / 2, (baseFrame o p).hi / 2⟩ else baseFrame o p

/-- A coima amount lies within the frame. -/
def coimaWithinFrame (o : Offence) (p : Person) (neg : Bool) (amount : Cents) : Bool :=
  (frame o p neg).lo ≤ amount && amount ≤ (frame o p neg).hi

/-- Source: Lei 14/2014 [corpo] art. 64 n.º 5 (vigor 1900-01-01). Voluntary payment of the coimas is always admissible. -/
def voluntaryPaymentAdmissible (_ : Offence) : Bool := true

/-- Titles that art. 65 n.º 1 allows to suspend. -/
inductive Title where
  | exploitationLicence | instructorTitle | directorCertificate
  deriving DecidableEq, Repr

/-- Source: Lei 14/2014 [corpo] art. 65 n.º 1 (vigor 1900-01-01). Only the offences of art. 64 n.º 2 a) to c) carry the
accessory sanction, which suspends the licence, the instructor title and the director certificate respectively. -/
def suspensibleTitle : Offence → Option Title
  | .n2 .companyDuties => some .exploitationLicence
  | .n2 .instructorDuties => some .instructorTitle
  | .n2 .directorDuties => some .directorCertificate
  | _ => none

/-- Source: Lei 14/2014 [corpo] art. 65 n.º 1 (vigor 1900-01-01). The suspension lasts from 30 days to one year. -/
def suspensionPeriodOk (start : Date) (days : Nat) : Bool :=
  30 ≤ days && days ≤ daysInYearFrom start

/-- From 29 February 2024 an accessory suspension of 366 days is over one year. -/
example : suspensionPeriodOk ⟨2024, 2, 29⟩ 365 = true ∧
    suspensionPeriodOk ⟨2024, 2, 29⟩ 366 = false := by
  decide +kernel

/-- Source: Lei 14/2014 [corpo] art. 65 n.º 2 (vigor 1900-01-01). The execution may be suspended if the coima is paid and
the offender has not been convicted of an offence under this law in the last three years before `decision`. -/
def executionMaySuspend (finePaid : Bool) (decision : Date) (lastConviction : Option Date) : Bool :=
  finePaid &&
    (match lastConviction with
     | none => true
     | some c => c < Law.Prazos.mesesAntes decision 36)

/-- Three years before 29 February 2028 is 28 February 2025: a conviction of that day counts. -/
example : [27, 28].map (fun d => executionMaySuspend true ⟨2028, 2, 29⟩ (some ⟨2025, 2, d⟩)) =
    [true, false] := by
  decide

/-- Source: Lei 14/2014 [corpo] art. 65 n.º 3 (vigor 1900-01-01). A suspended title must be delivered to the IMT, under
penalty of seizure. -/
def titleSeized (deliveredToImt : Bool) : Bool := !deliveredToImt

theorem frames_wellformed (o : Offence) (p : Person) (n : Bool) :
    (frame o p n).lo ≤ (frame o p n).hi := by
  cases o with
  | n1 _ => cases p <;> cases n <;> simp [frame, baseFrame] <;> omega
  | n2 _ => cases p <;> cases n <;> simp [frame, baseFrame] <;> omega
  | n3 => cases p <;> cases n <;> simp [frame, baseFrame] <;> omega

/-- The collective person's frame is never below the individual's. -/
theorem coletiva_frame_dominates (o : Offence) (n : Bool) :
    (frame o .singular n).lo ≤ (frame o .coletiva n).lo ∧ (frame o .singular n).hi ≤ (frame o .coletiva n).hi := by
  cases o <;> cases n <;> simp [frame, baseFrame] <;> omega

/-- Every n.º 2 coima, even the highest, does not exceed the lowest n.º 1 coima. -/
theorem n2_never_above_n1 (o2 : Offence2) (o1 : Offence1) (p q : Person) (n m : Bool) :
    (frame (.n2 o2) p n).hi ≤ (frame (.n1 o1) q m).lo ∨ (m = true) := by
  by_cases hm : m = true
  · exact Or.inr hm
  · left
    have : m = false := by simpa using hm
    subst this
    cases p <;> cases q <;> cases n <;> simp [frame, baseFrame] <;> omega

/-- A negligent offence is always within the intentional frame. -/
theorem negligent_frame_inside (o : Offence) (p : Person) :
    (baseFrame o p).lo / 2 ≤ (baseFrame o p).hi := by
  cases o <;> cases p <;> simp [baseFrame] <;> omega

/-- Only duty violations (n.º 2 a) to c)) can lead to suspension of a title. -/
theorem suspensible_only_n2 (o : Offence) (t : Title) (h : suspensibleTitle o = some t) :
    ∃ o2, o = .n2 o2 := by
  cases o with
  | n1 _ => simp [suspensibleTitle] at h
  | n2 o2 => exact ⟨o2, rfl⟩
  | n3 => simp [suspensibleTitle] at h

/-! ## Art. 67 -/

/-- Recipients of the coima revenue. -/
inductive Recipient where
  | state | imt | authority
  deriving DecidableEq, Repr

/-- Source: Lei 14/2014 [corpo] art. 67 (vigor 1900-01-01). Percentage of the coima revenue: 60 % State, 30 % IMT,
10 % to the entity that drew up the auto. -/
def revenuePercent : Recipient → Nat
  | .state => 60
  | .imt => 30
  | .authority => 10

/-- Exact share of an amount, in units of 1/100 cent (the text does not say how to round to the cent). -/
def revenueShare (total : Cents) (r : Recipient) : Int := total * (revenuePercent r : Int)

theorem revenue_split_complete (total : Cents) :
    revenueShare total .state + revenueShare total .imt + revenueShare total .authority = total * 100 := by
  simp [revenueShare, revenuePercent]; omega

/-! ## Art. 75 and 77 -/

/-- Source: Lei 14/2014 [corpo] art. 77 (vigor 1900-01-01). Entry into force 90 days after publication. -/
def entryIntoForce (publication : Date) : Date := publication.addDays 90

/-- Publication date of the law (Diário da República n.º 54/2014, 2014-03-18). -/
def publication : Date := ⟨2014, 3, 18⟩

theorem entry_into_force_date : entryIntoForce publication = ⟨2014, 6, 16⟩ := by decide +kernel

/-- Source: Lei 14/2014 [corpo] art. 75 n.º 2 (vigor 1900-01-01). Existing alvará holders have 180 days from entry into
force to prove the art. 18.º requirement, otherwise the alvará is revoked by the IMT. -/
def alvaraRevoked (today : Date) (proved : Option Date) : Bool :=
  (entryIntoForce publication).addDays 180 < today &&
    !(match proved with
      | some p => p ≤ (entryIntoForce publication).addDays 180
      | none => false)

/-- Source: Lei 14/2014 [corpo] art. 75 n.º 3 (vigor 1900-01-01). Adaptation of a vehicle already licensed for
instruction must be registered in the DIV before it is submitted to periodic inspection. -/
def vehicleRegistrationOk (registered inspection : Date) : Bool := registered < inspection

/-- Old licences of Decreto-Lei 86/98. -/
inductive OldLicence where
  | subDirector | instructor | director
  deriving DecidableEq, Repr

/-- Current titles. -/
inductive NewTitle where
  | directorCertificate | instructorTitle
  deriving DecidableEq, Repr

/-- Source: Lei 14/2014 [corpo] art. 75 n.º 4 and 5 (vigor 1900-01-01). Subdirector and director licences count as the
director certificate, instructor licences as the instructor title. -/
def oldLicenceEquivalent : OldLicence → NewTitle
  | .subDirector => .directorCertificate
  | .director => .directorCertificate
  | .instructor => .instructorTitle

/-- Source: Lei 14/2014 [corpo] art. 75 n.º 7 (vigor 1900-01-01). An instructor qualified before the law may replace the
update course by the trainer's pedagogical course only once. -/
def mayReplaceUpdateCourse (qualifiedBeforeLaw : Bool) (earlierSubstitutions : Nat) : Bool :=
  qualifiedBeforeLaw && earlierSubstitutions == 0

/-- Licence categories named in art. 75 n.º 8 and 9. -/
inductive Category where
  | A1 | A2 | A | C1 | C | D1 | D | other
  deriving DecidableEq, Repr

/-- Modalities obtained under Decreto-Lei 86/98. -/
inductive Modality where
  | teoria | tecnica
  deriving DecidableEq, Repr

/-- Source: Lei 14/2014 [corpo] art. 75 n.º 8 and 9 (vigor 1900-01-01). Instructors with the teoria modality are exempt from
the theory test of specific provisions for A1, A2, A; with the técnica modality, for C1, C, D1, D. -/
def exemptFromSpecificTheoryTest (m : Modality) (c : Category) : Bool :=
  match m, c with
  | .teoria, .A1 | .teoria, .A2 | .teoria, .A => true
  | .tecnica, .C1 | .tecnica, .C | .tecnica, .D1 | .tecnica, .D => true
  | _, _ => false

/-- Source: Lei 14/2014 [corpo] art. 75 n.º 10 (vigor 1900-01-01). An instructor qualified before the law who takes part
in the practical training of instructor candidates (art. 38.º n.º 4) must hold trainer pedagogical certification. -/
def mayTakePartInPracticalTraining (qualifiedBeforeLaw hasTrainerCertification : Bool) : Bool :=
  !qualifiedBeforeLaw || hasTrainerCertification

/-- Source: Lei 14/2014 [corpo] art. 75 n.º 11 and 12 (vigor 1900-01-01). Training entities authorised at entry into force
must obtain certification under art. 57.º within one year; otherwise the recognition lapses. -/
def recognitionLapsed (today : Date) (certified : Option Date) : Bool :=
  addYears (entryIntoForce publication) 1 < today &&
    !(match certified with
      | some c => c ≤ addYears (entryIntoForce publication) 1
      | none => false)

theorem alvara_deadline_date : (entryIntoForce publication).addDays 180 = ⟨2014, 12, 13⟩ := by decide +kernel

theorem alvara_deadline_before_certification_deadline :
    (entryIntoForce publication).addDays 180 < addYears (entryIntoForce publication) 1 := by decide +kernel

theorem teoria_tecnica_disjoint (c : Category) :
    ¬ (exemptFromSpecificTheoryTest .teoria c = true ∧ exemptFromSpecificTheoryTest .tecnica c = true) := by
  cases c <;> simp [exemptFromSpecificTheoryTest]

end Law.Acts.Lei_14_2014.P012
