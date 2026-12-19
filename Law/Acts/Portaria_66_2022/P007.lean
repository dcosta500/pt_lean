import Law.Common

/-!
# Portaria 66/2022 — certified modular training (formações modulares certificadas), batch 007

## Articles formalized ([decreto])
3 (recipients: 18 or over at the start; exceptional under-18 access if in the labour market or a vulnerable
public, with ministerial authorisation routed by the art. 11 n.º 4 entity type),
4 (access conditions by CNQ / QNQ level: level 2 priority, levels 3–4 need the 3.º ciclo unless RVCC
complementary training, level 5 needs secondary or 3.º ciclo while enrolled, short/medium paths unconditioned),
5 (attendance: ≥ 90 % of total hours incl. FCT and, with two or more units, ≥ 50 % of each unit;
otherwise case-by-case decision of the training entity),
7 (summative assessment «Com aproveitamento»; qualification needs every unit and FCT passed),
8 (certificate per passed unit; qualification needs CAC validation at a school or IEFP centre; level 5 needs
completed secondary; path certificate issued by the entity where the path was concluded),
11 (partnership duty n.º 3, training entities n.º 4, base-component cap of one third n.º 7, archive custody
by ANQEP on extinction n.º 9),
12 (FCT compulsory for adults without corresponding activity; dispensation for labour-market adults;
FCT minimum hours as parameter; distance training conditions),
13 (group size 15–30, minimum only for publicly funded actions, justified and authorised exceptions),
14 (trainer requirements for base and technological components and short/medium paths),
19 (transitional rule: courses running at entry into force or starting up to 90 days after stay under
Portaria 230/2008 until concluded),
21 (entry into force on the first business day after publication; SIGO effects 90 days later).

Triaged: art. 2 (programmatic list of objectives).

## Data taken from outside the batch (read from the DB in this session)
* Art. 20 (same act): revokes Portaria 230/2008 in the part on modular training; art. 19 keeps it applicable
  to transitional courses "sem prejuízo" of art. 20 — used only in the note below.
* Art. 1 n.º 4 (same act): modular training capitalises for QNQ levels 1 to 5 — used for the note on level 1.

## Modelling choices and readings
* Judgment facts (exceptional circumstances, "devidamente fundamentadas", adequate pedagogical conditions,
  technical competence, ministerial authorisation, the entity's decision on justifications) are Bool inputs.
* Attendance is in whole hours per unit; percentages are cross-multiplied exactly (10·att ≥ 9·total,
  2·att ≥ total). FCT counts in the 90 % total but is not a "UC e ou UFCD" for the 50 % per-unit floor.
* Art. 4 n.º 4 "pelo menos, o nível de ensino secundário ou 3.º ciclo do ensino básico, desde que o adulto
  esteja a frequentar ..." is read with the proviso attached to the 3.º ciclo branch only (`level5Access`);
  the other reading (proviso on both branches) is `level5AccessStrict`; they differ exactly for a secondary-level
  adult not enrolled (`level5_readings_differ`).
* Art. 12 n.º 4: FCT is compulsory only when the qualification provides for it and the adult does not exercise
  the corresponding (or a related) activity; n.º 6 dispensation needs labour-market insertion and the
  employer's declaration or other proof. The minimum hours of n.º 5 come from other regulation: parameter.
* Art. 21 n.º 1: business days are Monday–Friday minus an input holiday predicate. With no holiday on
  2022-02-02 the entry into force is 2022-02-02, matching the DB vigor date.
* Art. 19 "até 90 dias após aquela data" is inclusive; "em funcionamento à data da entrada em vigor" is
  covered by any start on or before that day.

## Findings
none.

## Notes (not findings)
* Art. 5 n.º 3 (single unit, 90 %) adds nothing to n.º 2, which already requires 90 % of the total
  (`single_unit_n3_is_n2`). With several units the 50 % floor is not implied by the 90 % total
  (`total_does_not_imply_per_unit`).
* Art. 13 n.º 2: an action without public funding has no minimum group size (`unfunded_single_trainee_ok`).
* Art. 3 n.º 3 b) restates the art. 11 n.º 4 b) entity list ("tratando-se de estabelecimentos ...") — redundant.
* Art. 4 sets no access condition for level 1 qualifications (art. 1 n.º 4 mentions level 1); encoded as open.
* Art. 8 n.º 4 (level 5 qualification needs completed secondary) is stricter than art. 4 n.º 4 access (3.º ciclo
  while enrolled): access and qualification are different stages, so this is consistent
  (`level5_access_without_qualification`).
* Art. 19 window and art. 21 n.º 2 SIGO date are both entry + 90 days = 2022-05-03; a course starting on that
  day is still under Portaria 230/2008 (`transition_end_eq_sigo_effects`).
* Art. 12 n.ºs 2–3 (preferences) and n.º 1, art. 11 n.ºs 1–2, 5, 8, 10 and art. 14 n.º 1 are organisational
  duties with no decidable condition and are not encoded.
-/

namespace Law.Acts.Portaria_66_2022.P007

open Law

/-! ## Entity types (art. 11 n.º 4) -/

/-- Source: Portaria 66/2022 [decreto] art. 11 n.º 4 (vigor 1900-01-01). The five kinds of entity that may develop certified modular training. -/
inductive TrainingEntity
  | iefpCentre          -- a) IEFP direct or participated management centres
  | school              -- b) public, private or cooperative schools and vocational schools
  | dgertCertified      -- c) DGERT-certified training entities
  | exemptByStatute     -- d) entities not needing certification under their founding acts
  | sectoralCertified   -- e) entities certified under sectoral legislation
  deriving DecidableEq, Repr

/-! ## Art. 3 — recipients -/

/-- Government member to whom an under-18 authorisation request goes. -/
inductive Minister
  | vocationalTraining
  | education
  deriving DecidableEq, Repr

/-- Source: Portaria 66/2022 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Ministers competent to authorise under-18 access, by art. 11 n.º 4 entity type. -/
def competentMinisters : TrainingEntity → List Minister
  | .iefpCentre | .dgertCertified => [.vocationalTraining]
  | .school => [.education]
  | .exemptByStatute | .sectoralCertified => [.vocationalTraining, .education]

/-- Source: Portaria 66/2022 [decreto] art. 3 n.º 1-2 (vigor 1900-01-01). Eligibility: 18 or over at the start; under 18 only exceptionally, if in the labour market or a vulnerable public, and authorised by a competent minister. -/
def eligibleRecipient (ageAtStart : Nat) (exceptionalCircumstances inLabourMarket vulnerablePublic : Bool)
    (entity : TrainingEntity) (authorisedBy : Option Minister) : Bool :=
  18 ≤ ageAtStart ||
    (exceptionalCircumstances && (inLabourMarket || vulnerablePublic) &&
      match authorisedBy with
      | some m => (competentMinisters entity).contains m
      | none => false)

/-- An under-18 request authorised by the wrong minister does not qualify. -/
theorem minor_wrong_minister (a : Nat) (h : a < 18) (b c : Bool) :
    eligibleRecipient a true b c .school (some .vocationalTraining) = false := by
  unfold eligibleRecipient
  have : ¬ 18 ≤ a := by omega
  simp [this, competentMinisters]

/-! ## Art. 4 — access conditions -/

/-- School attainment, ordered. -/
inductive Schooling
  | belowThirdCycle
  | thirdCycle
  | secondary
  | higher
  deriving DecidableEq, Repr

def Schooling.rank : Schooling → Nat
  | .belowThirdCycle => 0 | .thirdCycle => 1 | .secondary => 2 | .higher => 3

/-- What the UC / UFCD belongs to. -/
inductive Target
  | level (n : Nat)        -- a CNQ qualification at QNQ level n
  | shortMediumPath        -- a CNQ short or medium duration path
  deriving DecidableEq, Repr

/-- Source: Portaria 66/2022 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Level-2 units are directed with priority to adults below the 3.º ciclo. -/
def level2Priority (s : Schooling) : Bool := s.rank < 1

/-- Source: Portaria 66/2022 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Level 5 access, reading the enrolment proviso on the 3.º ciclo branch only. -/
def level5Access (s : Schooling) (enrolled : Bool) : Bool :=
  2 ≤ s.rank || (1 ≤ s.rank && enrolled)

/-- Source: Portaria 66/2022 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Alternative reading: the enrolment proviso applies to both branches. -/
def level5AccessStrict (s : Schooling) (enrolled : Bool) : Bool :=
  1 ≤ s.rank && enrolled

/-- Source: Portaria 66/2022 [decreto] art. 4 n.º 1-5 (vigor 1900-01-01). Access to a UC / UFCD: levels 3–4 need the 3.º ciclo unless for RVCC complementary training; level 5 per n.º 4; paths only programme-specific conditions. -/
def accessAllowed (t : Target) (s : Schooling) (rvccComplementary enrolled programmeConditionsMet : Bool) : Bool :=
  match t with
  | .level 3 | .level 4 => 1 ≤ s.rank || rvccComplementary
  | .level 5 => level5Access s enrolled
  | .level _ => true
  | .shortMediumPath => programmeConditionsMet

theorem level5_readings_differ (s : Schooling) (e : Bool) :
    level5Access s e ≠ level5AccessStrict s e ↔ (2 ≤ s.rank ∧ e = false) := by
  cases s <;> cases e <;> decide

/-! ## Art. 5 — attendance -/

/-- Hours attended and total hours of one unit (or of the FCT). -/
structure Hours where
  attended : Nat
  total : Nat
  deriving Repr

/-- Source: Portaria 66/2022 [decreto] art. 5 n.º 2-3 (vigor 1900-01-01). ≥ 90 % of total hours incl. FCT, and with two or more units ≥ 50 % of each unit. -/
def attendanceLimitsMet (units : List Hours) (fct : Hours) : Bool :=
  let att := (units.map (·.attended)).sum + fct.attended
  let tot := (units.map (·.total)).sum + fct.total
  10 * att ≥ 9 * tot &&
    (units.length < 2 || units.all (fun u => 2 * u.attended ≥ u.total))

/-- Source: Portaria 66/2022 [decreto] art. 5 n.º 4 (vigor 1900-01-01). If the limits fail, the entity decides case by case on the adult's justifications (with recovery). -/
def attendanceOk (units : List Hours) (fct : Hours) (entityAcceptsJustificationAndRecovery : Bool) : Bool :=
  attendanceLimitsMet units fct || entityAcceptsJustificationAndRecovery

theorem total_does_not_imply_per_unit :
    attendanceLimitsMet [⟨0, 10⟩, ⟨100, 100⟩] ⟨0, 0⟩ = false ∧
      10 * (0 + 100) ≥ 9 * (10 + 100) := by decide

theorem single_unit_n3_is_n2 (u : Hours) :
    attendanceLimitsMet [u] ⟨0, 0⟩ = decide (10 * u.attended ≥ 9 * u.total) := by
  simp [attendanceLimitsMet]

/-! ## Arts. 7, 8, 12 — assessment, FCT, certification -/

/-- Source: Portaria 66/2022 [decreto] art. 12 n.º 4 and n.º 6 (vigor 1900-01-01). FCT is compulsory when the qualification provides for it and the adult lacks a corresponding/related activity, unless dispensed (labour-market adult with proof). -/
def fctCompulsory (qualificationProvidesFct exercisesCorrespondingActivity inLabourMarket hasProof : Bool) : Bool :=
  qualificationProvidesFct && !exercisesCorrespondingActivity && !(inLabourMarket && hasProof)

/-- Source: Portaria 66/2022 [decreto] art. 12 n.º 5 (vigor 1900-01-01). FCT meets the minimum hours of the corresponding adult education modality (parameter). -/
def fctHoursOk (hours minimumForModality : Nat) : Bool := minimumForModality ≤ hours

/-- Source: Portaria 66/2022 [decreto] art. 12 n.º 7 (vigor 1900-01-01). Distance training allowed only with proven technical and pedagogical conditions. -/
def distanceAllowed (conditionsProven : Bool) : Bool := conditionsProven

/-- Summative result (art. 7 n.º 1 b)). -/
inductive Mention
  | comAproveitamento
  | semAproveitamento
  deriving DecidableEq, Repr

/-- Source: Portaria 66/2022 [decreto] art. 7 n.º 1 b) and n.º 2 (vigor 1900-01-01). «Com aproveitamento» iff objectives reached; only that mention certifies. -/
def mention (objectivesReached : Bool) : Mention :=
  if objectivesReached then .comAproveitamento else .semAproveitamento

/-- Source: Portaria 66/2022 [decreto] art. 8 n.º 1 (vigor 1900-01-01). A unit concluded «Com aproveitamento» gives a certificate of qualifications. -/
def certificateIssued (m : Mention) : Bool := m == .comAproveitamento

/-- Source: Portaria 66/2022 [decreto] art. 8 n.º 2 (vigor 1900-01-01). The validating CAC must sit in a school or an IEFP centre. -/
def cacHostAllowed : TrainingEntity → Bool
  | .school | .iefpCentre => true
  | _ => false

/-- Source: Portaria 66/2022 [decreto] art. 7 n.º 3 and art. 8 n.º 2-4 (vigor 1900-01-01). Qualification: all units passed, FCT passed when compulsory, final CAC validation at an allowed host, and completed secondary for level 5. -/
def qualificationObtained (level : Nat) (units : List Mention) (fctRequired fctPassed : Bool)
    (cacValidated : Bool) (cacHost : TrainingEntity) (secondaryCompleted : Bool) : Bool :=
  units.all (· == .comAproveitamento) && (!fctRequired || fctPassed) &&
    cacValidated && cacHostAllowed cacHost && (level != 5 || secondaryCompleted)

/-- Source: Portaria 66/2022 [decreto] art. 8 n.º 5 (vigor 1900-01-01). A path run across several entities is certified by the entity where it was concluded (the last one). -/
def pathCertificateIssuer {α : Type} (entitiesInOrder : List α) : Option α := entitiesInOrder.getLast?

/-- A 3.º-ciclo adult enrolled in a modality may access level-5 units but cannot obtain the level-5 qualification
until completing secondary. -/
theorem level5_access_without_qualification (us : List Mention) (f p c : Bool) (h : TrainingEntity) :
    accessAllowed (.level 5) .thirdCycle false true false = true ∧
      qualificationObtained 5 us f p c h false = false := by
  constructor
  · decide
  · simp [qualificationObtained]

/-! ## Art. 11 — promoters and training entities -/

/-- Source: Portaria 66/2022 [decreto] art. 11 n.º 3 (vigor 1900-01-01). A promoter needs a partnership with an authorised training entity unless it is itself one. -/
def partnershipRequired (promoterIsTrainingEntity : Bool) : Bool := !promoterIsTrainingEntity

/-- Source: Portaria 66/2022 [decreto] art. 11 n.º 7 (vigor 1900-01-01). Outside schools and IEFP centres, base-component training ≤ one third of the annual modular volume. -/
def baseComponentCapOk (e : TrainingEntity) (baseHours totalAnnualHours : Nat) : Bool :=
  match e with
  | .school | .iefpCentre => true
  | _ => 3 * baseHours ≤ totalAnnualHours

/-- Source: Portaria 66/2022 [decreto] art. 11 n.º 9 (vigor 1900-01-01). On extinction, archives go to ANQEP unless the entity is a school or an IEFP centre. -/
def archivesToAnqep (e : TrainingEntity) : Bool :=
  match e with
  | .school | .iefpCentre => false
  | _ => true

/-- Source: Portaria 66/2022 [decreto] art. 11 n.º 6 (vigor 1900-01-01). Technological-component training only in areas the entity is certified or legally qualified for. -/
def technologicalAreaAllowed (certifiedOrQualifiedForArea : Bool) : Bool := certifiedOrQualifiedForArea

/-! ## Art. 13 — group size -/

/-- Source: Portaria 66/2022 [decreto] art. 13 n.º 1-3 (vigor 1900-01-01). 15–30 trainees (minimum only for publicly funded actions), unless justified, pedagogically adequate and ministerially authorised. -/
def groupSizeOk (n : Nat) (publiclyFunded justified adequateConditions authorised : Bool) : Bool :=
  ((!publiclyFunded || 15 ≤ n) && n ≤ 30) || (justified && adequateConditions && authorised)

theorem unfunded_single_trainee_ok : groupSizeOk 1 false false false false = true := by decide

theorem funded_bounds (n : Nat) :
    groupSizeOk n true false false false = true ↔ 15 ≤ n ∧ n ≤ 30 := by
  simp [groupSizeOk]

/-! ## Art. 14 — trainers -/

inductive Component
  | base
  | technological
  deriving DecidableEq, Repr

/-- Source: Portaria 66/2022 [decreto] art. 14 n.º 2-4 (vigor 1900-01-01). Base: teaching qualification in the key-competence area; technological: CCP (or exemption) plus technical competence and experience; paths: also the programme requirements. -/
def trainerQualified (c : Component) (teachingQualification hasCcp ccpExempt technicalCompetence
    adequateExperience : Bool) (isPath programmeRequirementsMet : Bool) : Bool :=
  (match c with
   | .base => teachingQualification
   | .technological => (hasCcp || ccpExempt) && technicalCompetence && adequateExperience) &&
  (!isPath || programmeRequirementsMet)

/-! ## Arts. 19 and 21 — transition and entry into force -/

/-- Publication date of the portaria (DR n.º 22/2022, Série I, 2022-02-01). -/
def publication : Date := ⟨2022, 2, 1⟩

/-- Next business day strictly after `d` (Mon–Fri, not a holiday), searching up to `fuel` days. -/
def firstBusinessDayAfterAux (isHoliday : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | n + 1 =>
    let d' := d.addDays 1
    if d'.weekday < 5 && !isHoliday d' then d' else firstBusinessDayAfterAux isHoliday d' n

/-- Source: Portaria 66/2022 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Entry into force on the first business day after publication. -/
def entryIntoForce (isHoliday : Date → Bool) : Date := firstBusinessDayAfterAux isHoliday publication 14

/-- Source: Portaria 66/2022 [decreto] art. 21 n.º 2 (vigor 1900-01-01). SIGO-related operation takes effect 90 days after entry into force (art. 9 electronic certificates excepted). -/
def sigoEffects (isHoliday : Date → Bool) : Date := (entryIntoForce isHoliday).addDays 90

/-- Applicable regime. -/
inductive Regime
  | portaria230_2008
  | portaria66_2022
  deriving DecidableEq, Repr

/-- Source: Portaria 66/2022 [decreto] art. 19 (vigor 2022-02-02). Courses running at entry into force or starting up to 90 days after stay, until concluded, under Portaria 230/2008. -/
def regimeFor (isHoliday : Date → Bool) (courseStart : Date) : Regime :=
  if courseStart ≤ (entryIntoForce isHoliday).addDays 90 then .portaria230_2008 else .portaria66_2022

theorem entry_into_force_no_holiday : entryIntoForce (fun _ => false) = ⟨2022, 2, 2⟩ := by decide +kernel

theorem sigo_effects_no_holiday : sigoEffects (fun _ => false) = ⟨2022, 5, 3⟩ := by decide +kernel

theorem transition_end_eq_sigo_effects :
    regimeFor (fun _ => false) (sigoEffects (fun _ => false)) = .portaria230_2008 ∧
      regimeFor (fun _ => false) ⟨2022, 5, 4⟩ = .portaria66_2022 := by decide +kernel

end Law.Acts.Portaria_66_2022.P007
