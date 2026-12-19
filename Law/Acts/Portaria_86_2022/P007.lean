import Law.Common

/-!
# Portaria 86/2022 (cursos de educação e formação de adultos, EFA), part 7

## Articles formalized
3 (recipients: 18+ at the start, 21+ for secondary Type A day/full-time courses, under-18 exception, who authorises),
6 (curricular structure: principles of on-the-job training, reflexive component per level),
8 (on-the-job training mandatory / dispensable, distance learning),
9 (extra hours for the reflexive component, daily and weekly hour caps),
10 (group size 15-30, minimum only for publicly funded actions, aggregation, authorised exceptions),
11 (attendance: 90 % of the total and 50 % of each UC/UFCD, justification by the training entity),
13 (mediator qualifications, at most three courses, no trainer role save CPSA/PRA, trainer qualifications),
15 (qualification needs every UC/UFCD and the on-the-job training; partial certification),
16 (homologation of certificates by the listed entity types),
22 n.º 1 (transitional: old Portaria 230/2008 regime for courses running or authorised and starting within 150 days),
24 (entry into force on the first working day after publication, SIGO effects 90 days later, art. 17 exception).
Triaged: none.

## Modelling choices and readings
* Ages are whole years computed at the start date of the training (`ageAt`). Art. 3 n.º 3 is read as an exception to
  the age floor of n.º 1 only; the lack of adequate qualification (n.º 1) is still required. "Sempre que as condições o
  aconselhem" and the authorisation of n.º 4 are `Bool` inputs.
* Art. 3 n.º 2 ("só podem ser frequentados por adultos com idade igual ou superior a 21 anos") is read as prevailing
  over the n.º 3 exception (main reading `eligible3`). Under the other reading (n.º 3 also opens Type A day courses,
  `eligible3Alt`) a 17-year-old could enter while a 19-year-old could not (`alt_reading_admits_17_not_19`); the word
  "só" and the absurd result support the main reading, so this is a note, not a finding.
* Training entities are the four alíneas of art. 4 n.º 4 (defined locally); the competent minister(s) of art. 3 n.º 4
  are a list (`competentMinisters`); art. 10 n.º 4 reuses it.
* Hours are whole hours (`Nat`), percentages compared exactly (`attended * 100 ≥ 90 * total`).
* Art. 9 n.º 2 is read literally: básico courses add at least 50 h (no ceiling), secundário courses at most 85 h (no
  floor). Anexo iii (professional) courses are outside n.º 2.
* Art. 9 n.º 3: a week is the list of hours on each working day. With at most five working days the 7 h daily cap
  already implies the 35 h weekly cap (`laboral_weekly_cap_implied`): the weekly cap is redundant (note).
* Art. 10 n.º 3 is read literally: the 15-trainee minimum in the technological component of aggregated groups applies
  whether or not the action is publicly funded, although n.º 2 limits the n.º 1 minimum to funded actions
  (`aggregation_stricter_than_single`). Aggregation is an optional facility, so this is a note.
* Art. 11 n.º 3: when the limits fail, the entity's acceptance of the justification (with recovery) is a `Bool` input.
  The two attendance limits are independent (`total_90_does_not_imply_unit_50`).
* Art. 13 n.º 5: "habilitação de nível superior e … formação específica … ou de experiência relevante" is read as
  higher education ∧ (specific training ∨ relevant experience). n.º 6: the "salvo em casos excecionais" clause covers
  both the three-course cap and the trainer ban. n.º 7 lifts the trainer ban for CPSA (básico) and PRA (secundário).
* Art. 16 n.º 3: issuer kinds are modelled explicitly. "Escolas … dos ensinos básico e secundários públicos" does not
  cover public establishments of other levels, which are training entities under art. 4 n.º 4 b) and so need
  homologation, while "estabelecimento de ensino particular ou cooperativo" carries no level restriction
  (`public_other_level_needs_homologation`). Noted as an asymmetry, not a finding.
* Art. 22 n.º 1 / 24: publication 2022-02-04 (DB header). "Dia útil" is a weekday that is not a holiday; holidays are
  an input. The entry date 2022-02-07 (also the DB vigor of art. 22) is the first working day if 2022-02-07 is not a
  holiday (`entry_is_first_working_day`). "150 dias" and "90 dias" are read as calendar days.
  Courses already running at entry follow the old regime regardless of their start.

## Notes (not findings)
* Art. 8 n.º 6 makes on-the-job training mandatory unless the adult works in the corresponding or a related area;
  n.º 8 lets any adult proven to be in the labour market be dispensed (`dispensation_reaches_unrelated_job`).
* Art. 22 n.º 2 ("antes da entrada em vigor da referida portaria") is ambiguous between Portaria 782/2009 and the
  present Portaria; n.º 2 and n.º 3 only point to other acts and are not encoded.
* Art. 6 n.º 1 and art. 8 n.º 1-5, 7 only place the adult in or point to the annexes (not in this batch).

## Findings
None.
-/

namespace Law.Acts.Portaria_86_2022.P007

open Law

/-! ### Ages -/

/-- Whole years of age on date `t` for someone born on `birth`. -/
def ageAt (birth t : Date) : Nat :=
  if t.m > birth.m ∨ (t.m = birth.m ∧ t.d ≥ birth.d) then t.y - birth.y else t.y - birth.y - 1

/-! ### Training entities (art. 4 n.º 4) and competent ministers (art. 3 n.º 4) -/

/-- Source: Portaria 86/2022 [decreto] art. 4 n.º 4 (vigor 1900-01-01). The four kinds of training entity:
a) IEFP centres, b) public/private/cooperative schools and professional schools, c) DGERT-certified, d) others. -/
inductive EntityAlinea | a | b | c | d
  deriving DecidableEq, Repr

inductive Minister | vocationalTraining | education
  deriving DecidableEq, Repr

/-- Source: Portaria 86/2022 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Member(s) of the Government to whom the
under-18 authorisation request is submitted, by kind of training entity. -/
def competentMinisters : EntityAlinea → List Minister
  | .a => [.vocationalTraining]
  | .b => [.education]
  | .c => [.vocationalTraining]
  | .d => [.vocationalTraining, .education]

/-! ### Art. 3 — recipients -/

structure Candidate where
  birth : Date
  start : Date
  /-- "sem a qualificação adequada para efeitos de inserção ou progressão no mercado de trabalho" -/
  lacksAdequateQualification : Bool
  /-- without completion of basic or secondary education (priority) -/
  withoutBasicOrSecondary : Bool
  /-- "comprovadamente inseridas no mercado de trabalho" -/
  provenEmployed : Bool
  /-- "públicos específicos … em situação de particular vulnerabilidade social" -/
  vulnerablePublic : Bool
  /-- "sempre que as condições o aconselhem" -/
  conditionsAdvise : Bool
  /-- authorisation granted by a minister of `competentMinisters` -/
  authorised : Bool

structure Course where
  /-- secondary-level Type A course of anexo ii -/
  secondaryTypeA : Bool
  /-- "ministrados em regime diurno ou a tempo integral" -/
  dayOrFullTime : Bool

/-- Source: Portaria 86/2022 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Under-18 exception: conditions advise it,
the candidate is proven employed or a particularly vulnerable public, and the authorisation of n.º 4 was granted. -/
def under18Exception (c : Candidate) : Bool :=
  c.conditionsAdvise && (c.provenEmployed || c.vulnerablePublic) && c.authorised

/-- Source: Portaria 86/2022 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Priority recipients: without basic or
secondary education completed. -/
def priority (c : Candidate) : Bool := c.lacksAdequateQualification && c.withoutBasicOrSecondary

/-- Source: Portaria 86/2022 [decreto] art. 3 n.º 1-3 (vigor 1900-01-01). Eligibility, age at the start of the
training; secondary Type A day/full-time courses need 21 regardless of the n.º 3 exception (main reading). -/
def eligible3 (c : Candidate) (k : Course) : Bool :=
  let age := ageAt c.birth c.start
  c.lacksAdequateQualification &&
    (if k.secondaryTypeA && k.dayOrFullTime then decide (age ≥ 21)
     else decide (age ≥ 18) || under18Exception c)

/-- Alternative reading of art. 3: the n.º 3 exception also opens secondary Type A day courses. -/
def eligible3Alt (c : Candidate) (k : Course) : Bool :=
  let age := ageAt c.birth c.start
  c.lacksAdequateQualification &&
    (if k.secondaryTypeA && k.dayOrFullTime then decide (age ≥ 21) || (decide (age < 18) && under18Exception c)
     else decide (age ≥ 18) || under18Exception c)

/-- Main reading: nobody under 21 enters a secondary Type A day course, exception or not. -/
theorem typeA_day_needs_21 (c : Candidate) (k : Course) (hk : k.secondaryTypeA = true ∧ k.dayOrFullTime = true)
    (h : eligible3 c k = true) : ageAt c.birth c.start ≥ 21 := by
  simp [eligible3, hk.1, hk.2] at h
  exact h.2

/-- Under the alternative reading a 17-year-old with the exception is admitted to a Type A day course while a
19-year-old (no exception available, being over 18) is not. -/
theorem alt_reading_admits_17_not_19 :
    let k : Course := ⟨true, true⟩
    let base : Candidate := ⟨⟨2005, 1, 1⟩, ⟨2022, 9, 1⟩, true, true, true, false, true, true⟩
    eligible3Alt base k = true ∧ eligible3Alt { base with birth := ⟨2003, 1, 1⟩ } k = false ∧
      eligible3 base k = false := by
  decide

/-! ### Art. 6 — curricular structure -/

inductive Level | basic | secondary | professional
  deriving DecidableEq, Repr

inductive ReflexiveComponent | cpsa | pra
  deriving DecidableEq, Repr

/-- Source: Portaria 86/2022 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Reflexive component included in the training
process: CPSA UC for basic-level courses, Portefólio Reflexivo de Aprendizagens for secondary-level courses. -/
def reflexiveComponent : Level → Option ReflexiveComponent
  | .basic => some .cpsa
  | .secondary => some .pra
  | .professional => none

structure WorkplaceTraining where
  /-- n.º 2 b): prior assessment of the host's technical capacity by the training entity -/
  hostAssessed : Bool
  /-- n.º 2 c): individual plan agreed by the training entity, the trainee and the host -/
  agreedByTrainingEntity : Bool
  agreedByTrainee : Bool
  agreedByHost : Bool
  /-- n.º 2 d): tutor with adequate professional experience designated by the host -/
  tutorDesignatedByHost : Bool

/-- Source: Portaria 86/2022 [decreto] art. 6 n.º 2 (vigor 1900-01-01). On-the-job training complies with the
principles: host assessed beforehand, individual plan agreed by all three parties, tutor designated by the host. -/
def workplaceTrainingConforms (w : WorkplaceTraining) : Bool :=
  w.hostAssessed && w.agreedByTrainingEntity && w.agreedByTrainee && w.agreedByHost && w.tutorDesignatedByHost

/-! ### Art. 8 — on-the-job training, distance learning -/

/-- Source: Portaria 86/2022 [decreto] art. 8 n.º 6 (vigor 1900-01-01). On-the-job training is mandatory in
dual-certification and professional courses for an adult not working in the corresponding or a related area. -/
def workplaceTrainingMandatory (dualOrProfessional worksInCorrespondingArea : Bool) : Bool :=
  dualOrProfessional && !worksInCorrespondingArea

/-- Source: Portaria 86/2022 [decreto] art. 8 n.º 8 (vigor 1900-01-01). Whether the adult must still attend: an adult
proven (employer declaration or other document) to be in the labour market may be dispensed (discretionary). -/
def mustAttendWorkplaceTraining (dualOrProfessional worksInCorrespondingArea provenEmployed dispensed : Bool) :
    Bool :=
  workplaceTrainingMandatory dualOrProfessional worksInCorrespondingArea && !(provenEmployed && dispensed)

/-- n.º 8 reaches an adult whose job is in an unrelated area, for whom n.º 6 makes the training mandatory. -/
theorem dispensation_reaches_unrelated_job :
    workplaceTrainingMandatory true false = true ∧ mustAttendWorkplaceTraining true false true true = false := by
  decide

/-- Source: Portaria 86/2022 [decreto] art. 8 n.º 9 (vigor 1900-01-01). A course may run (fully or partly) at a
distance only if the technical and pedagogical conditions are proven. -/
def distanceAllowed (conditionsProven : Bool) : Bool := conditionsProven

/-! ### Art. 9 — hours -/

/-- Source: Portaria 86/2022 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Hours added for the reflexive component:
at least 50 h (basic, CPSA), at most 85 h (secondary, PRA); professional courses are not covered. -/
def reflexiveHoursOk : Level → Nat → Bool
  | .basic, h => decide (h ≥ 50)
  | .secondary, h => decide (h ≤ 85)
  | .professional, _ => true

inductive Schedule | laboral | postLaboral
  deriving DecidableEq, Repr

/-- Source: Portaria 86/2022 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Daily cap on training hours on working days:
7 h in the working-hours regime, 4 h after working hours. -/
def dailyCap : Schedule → Nat
  | .laboral => 7
  | .postLaboral => 4

/-- Source: Portaria 86/2022 [decreto] art. 9 n.º 3 (vigor 1900-01-01). A week (hours per working day) respects the
caps: daily cap, plus 35 h per week in the working-hours regime. -/
def weekOk (s : Schedule) (week : List Nat) : Bool :=
  week.all (· ≤ dailyCap s) && (s != .laboral || decide (week.sum ≤ 35))

theorem sum_le_of_all_le (week : List Nat) (c : Nat) (h : ∀ x ∈ week, x ≤ c) : week.sum ≤ c * week.length := by
  induction week with
  | nil => simp
  | cons x xs ih =>
    simp only [List.sum_cons, List.length_cons]
    have hx := h x (by simp)
    have := ih (fun y hy => h y (by simp [hy]))
    rw [Nat.mul_succ]; omega

/-- With at most five working days, the 7 h daily cap already implies the 35 h weekly cap. -/
theorem laboral_weekly_cap_implied (week : List Nat) (hlen : week.length ≤ 5)
    (hd : week.all (· ≤ dailyCap .laboral) = true) : weekOk .laboral week = true := by
  have h : ∀ x ∈ week, x ≤ 7 := by
    intro x hx; have := List.all_eq_true.mp hd x hx; simpa [dailyCap] using this
  have := sum_le_of_all_le week 7 h
  simp [weekOk, hd]
  omega

/-! ### Art. 10 — training groups -/

/-- Source: Portaria 86/2022 [decreto] art. 10 n.º 1, 2, 4 (vigor 1900-01-01). Group size: at most 30, at least 15
only for publicly funded actions; a justified, authorised exception (n.º 4) lifts both limits. -/
def groupOk (size : Nat) (publiclyFunded authorisedException : Bool) : Bool :=
  authorisedException || (decide (size ≤ 30) && (!publiclyFunded || decide (15 ≤ size)))

/-- Source: Portaria 86/2022 [decreto] art. 10 n.º 3, 4 (vigor 1900-01-01). Aggregation of several dual-certification
courses in the base component: at most 30 in the aggregated base group and at least 15 in each technological group
(literal reading: whatever the funding), unless an authorised exception applies. -/
def aggregationOk (baseSize : Nat) (techSizes : List Nat) (authorisedException : Bool) : Bool :=
  authorisedException || (decide (baseSize ≤ 30) && techSizes.all (15 ≤ ·))

/-- An unfunded group of 10 is fine alone, but cannot be a technological group in an aggregation. -/
theorem aggregation_stricter_than_single :
    groupOk 10 false false = true ∧ aggregationOk 20 [10, 10] false = false := by decide

/-! ### Art. 11 — attendance -/

/-- Source: Portaria 86/2022 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Attendance for completion: at least 90 % of
the total hours (on-the-job training included) and at least 50 % of each UC/UFCD (`(hours, attended)` pairs). -/
def attendanceOk (totalHours attendedHours : Nat) (units : List (Nat × Nat)) : Bool :=
  decide (attendedHours * 100 ≥ 90 * totalHours) && units.all (fun u => decide (u.2 * 100 ≥ 50 * u.1))

/-- Source: Portaria 86/2022 [decreto] art. 11 n.º 3 (vigor 1900-01-01). When the limits fail, the training entity
decides case by case on the justifications (and recovery); the outcome is an input. -/
def attendanceAccepted (totalHours attendedHours : Nat) (units : List (Nat × Nat)) (justificationAccepted : Bool) :
    Bool :=
  attendanceOk totalHours attendedHours units || justificationAccepted

/-- 90 % of the total does not imply 50 % of each unit: one 10 h unit of ten wholly missed. -/
theorem total_90_does_not_imply_unit_50 :
    let units := List.replicate 9 (10, 10) ++ [(10, 0)]
    units.foldl (fun s u => s + u.2) 0 = 90 ∧
      attendanceOk 100 90 units = false := by decide

/-! ### Art. 13 — technical-pedagogical team -/

/-- Source: Portaria 86/2022 [decreto] art. 13 n.º 5 (vigor 1900-01-01). Mediator qualifications: higher education
and (specific training or relevant experience in adult education and training). -/
def mediatorQualified (higherEducation specificTraining relevantExperience : Bool) : Bool :=
  higherEducation && (specificTraining || relevantExperience)

inductive Area | cpsa | pra | other
  deriving DecidableEq, Repr

/-- Source: Portaria 86/2022 [decreto] art. 13 n.º 7 (vigor 1900-01-01). Areas a mediator may teach without the
exception: CPSA in basic-level courses, PRA in secondary-level courses. -/
def mediatorMayTeach : Level → Area → Bool
  | .basic, .cpsa => true
  | .secondary, .pra => true
  | _, _ => false

/-- Source: Portaria 86/2022 [decreto] art. 13 n.º 6 (vigor 1900-01-01). Mediator assignment: at most three EFA
courses and no trainer role (save n.º 7), unless an exceptional, justified case authorised by the authorising entity. -/
def mediatorAssignmentOk (coursesAsMediator : Nat) (level : Level) (areasTaught : List Area)
    (authorisedException : Bool) : Bool :=
  authorisedException || (decide (coursesAsMediator ≤ 3) && areasTaught.all (mediatorMayTeach level))

/-- Source: Portaria 86/2022 [decreto] art. 13 n.º 8, 11 (vigor 1900-01-01). Base-component trainers need a
professional teaching qualification in the key-competence area (experience is only preferred), or the n.º 11
exceptional authorisation. -/
def baseTrainerOk (teachingQualification exceptionalAuthorisation : Bool) : Bool :=
  teachingQualification || exceptionalAuthorisation

/-- Source: Portaria 86/2022 [decreto] art. 13 n.º 10, 11 (vigor 1900-01-01). Technological trainers: CCP holder or
exempt, with adequate technical competence and experience, or the n.º 11 exceptional authorisation. -/
def techTrainerOk (hasCCP exemptCCP competenceAndExperience exceptionalAuthorisation : Bool) : Bool :=
  ((hasCCP || exemptCCP) && competenceAndExperience) || exceptionalAuthorisation

/-! ### Art. 15 — assessment and certification -/

/-- Source: Portaria 86/2022 [decreto] art. 15 n.º 2, 3 (vigor 1900-01-01). Qualification: every UC/UFCD of the path
completed "com aproveitamento", and the on-the-job training when applicable. -/
def qualifies (units : List Bool) (workplaceApplicable workplacePassed : Bool) : Bool :=
  units.all id && (!workplaceApplicable || workplacePassed)

/-- Source: Portaria 86/2022 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Partial certification for one or more
UC/UFCD completed "com aproveitamento". -/
def partialCertification (units : List Bool) : Bool := units.any id

/-- Passing every unit but failing the required on-the-job training yields only partial certification. -/
theorem failed_workplace_only_partial (units : List Bool) (hne : units ≠ []) (hall : units.all id = true) :
    qualifies units true false = false ∧ partialCertification units = true := by
  refine ⟨by simp [qualifies], ?_⟩
  cases units with
  | nil => exact absurd rfl hne
  | cons x xs => simp_all [partialCertification]

/-! ### Art. 16 — certificates and homologation -/

inductive Issuer
  | publicBasicSecondarySchool | iefpCentre | privateOrCoopEstablishment | professionalSchool
  | publicOtherLevelEstablishment | dgertCertified | otherEntity
  deriving DecidableEq, Repr

/-- Source: Portaria 86/2022 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Training-entity alínea of each issuer kind. -/
def issuerAlinea : Issuer → EntityAlinea
  | .iefpCentre => .a
  | .publicBasicSecondarySchool | .privateOrCoopEstablishment | .professionalSchool
  | .publicOtherLevelEstablishment => .b
  | .dgertCertified => .c
  | .otherEntity => .d

/-- Source: Portaria 86/2022 [decreto] art. 16 n.º 3, 4 (vigor 1900-01-01). Certificates and diplomas need homologation
(by protocol with a competent entity) unless issued by a public basic/secondary school, an IEFP centre of direct or
participated management, a private or cooperative establishment, or a professional school. -/
def needsHomologation : Issuer → Bool
  | .publicBasicSecondarySchool | .iefpCentre | .privateOrCoopEstablishment | .professionalSchool => false
  | _ => true

/-- Within art. 4 n.º 4 b), a public establishment of another level needs homologation, a private one does not. -/
theorem public_other_level_needs_homologation :
    issuerAlinea .publicOtherLevelEstablishment = issuerAlinea .privateOrCoopEstablishment ∧
      needsHomologation .publicOtherLevelEstablishment = true ∧
      needsHomologation .privateOrCoopEstablishment = false := by decide

/-! ### Art. 24 and 22 — entry into force and transitional regime -/

/-- Publication date (DR n.º 25/2022, Série I, 2022-02-04). -/
def publication : Date := ⟨2022, 2, 4⟩

def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !holiday t

/-- First working day strictly after `t`, searching at most `fuel` days. -/
def firstWorkingDayAfter (holiday : Date → Bool) (t : Date) : Date := go 14 1
where
  go : Nat → Nat → Date
  | 0, k => t.addDays k
  | fuel + 1, k => if isWorkingDay holiday (t.addDays k) then t.addDays k else go fuel (k + 1)

/-- Source: Portaria 86/2022 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Entry into force on the first working day
after publication: 2022-02-07. -/
def entryIntoForce : Date := ⟨2022, 2, 7⟩

theorem entry_is_first_working_day (holiday : Date → Bool) (h : holiday ⟨2022, 2, 7⟩ = false) :
    firstWorkingDayAfter holiday publication = entryIntoForce := by
  have h1 : publication.addDays 1 = ⟨2022, 2, 5⟩ := by decide +kernel
  have h2 : publication.addDays 2 = ⟨2022, 2, 6⟩ := by decide +kernel
  have h3 : publication.addDays 3 = ⟨2022, 2, 7⟩ := by decide +kernel
  have w1 : Date.weekday ⟨2022, 2, 5⟩ = 5 := by decide +kernel
  have w2 : Date.weekday ⟨2022, 2, 6⟩ = 6 := by decide +kernel
  have w3 : Date.weekday ⟨2022, 2, 7⟩ = 0 := by decide +kernel
  simp [firstWorkingDayAfter, firstWorkingDayAfter.go, isWorkingDay, h1, h2, h3, w1, w2, w3, h, entryIntoForce]

/-- Source: Portaria 86/2022 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Whether a SIGO-dependent provision produces
effects on `t`: 90 days after entry into force, except electronic certificates (art. 17), which start once SIGO is
ready (input). -/
def sigoEffective (t : Date) (electronicCertificates sigoReady : Bool) : Bool :=
  if electronicCertificates then sigoReady else decide (entryIntoForce.addDays 90 ≤ t)

theorem sigo_date : entryIntoForce.addDays 90 = ⟨2022, 5, 8⟩ := by decide +kernel

inductive Regime | portaria230_2008 | portaria86_2022
  deriving DecidableEq, Repr

/-- Source: Portaria 86/2022 [decreto] art. 22 n.º 1 (vigor 2022-02-07). Courses running at entry into force, or
authorised at that date and starting within 150 days after it, follow Portaria 230/2008 until their conclusion. -/
def applicableRegime (runningAtEntry authorisedAtEntry : Bool) (start : Date) : Regime :=
  if runningAtEntry || (authorisedAtEntry && decide (start ≤ entryIntoForce.addDays 150)) then .portaria230_2008
  else .portaria86_2022

/-- The 150-day window ends on 2022-07-07: an authorised course starting that day keeps the old regime, one starting
the next day does not. -/
theorem transitional_cliff :
    entryIntoForce.addDays 150 = ⟨2022, 7, 7⟩ ∧
      applicableRegime false true ⟨2022, 7, 7⟩ = .portaria230_2008 ∧
      applicableRegime false true ⟨2022, 7, 8⟩ = .portaria86_2022 := by decide +kernel

end Law.Acts.Portaria_86_2022.P007
