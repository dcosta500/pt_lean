import Law.Common

/-!
# Lei 51/2012 (Estatuto do Aluno e Ética Escolar), batch 001: absences, corrective and disciplinary measures, procedure

## Articles formalized
* art. 8 (representação dos alunos): n.º 5 (disqualification from representing students).
* art. 16 (justificação de faltas): n.ºs 1, 2, 4 (reasons, illness proof, request, deadline).
* art. 17 (faltas injustificadas): n.ºs 1, 3.
* art. 18 (excesso grave de faltas): n.ºs 1, 2, 3, 5.
* art. 20 (medidas de recuperação): n.ºs 1, 5, 7, 8, 10, 11.
* art. 21 (incumprimento ou ineficácia): n.ºs 1, 3, 4, 5.
* art. 23 (participação de ocorrência): n.ºs 1, 2.
* art. 26 (medidas corretivas): n.ºs 2, 4, 5, 7, 8, 10.
* art. 28 (medidas sancionatórias): n.ºs 2, 3, 4, 6, 8 to 12.
* art. 30 (procedimento disciplinar): n.ºs 1, 2, 4, 5, 6, 9, 10.
* art. 31 (celeridade): n.ºs 1 to 3, 5, 6.
* art. 32 (suspensão preventiva): n.ºs 1, 2, 4.
* art. 33 (decisão final): n.ºs 1, 3, 4, 6, 8.
* art. 36 (recursos): n.ºs 1, 2, 5, 6.
* art. 37 (salvaguarda da convivência escolar): n.ºs 1 to 3.
* art. 38 (responsabilidade civil e criminal): n.ºs 2, 3.
* art. 42 (autoridade do professor): n.ºs 3, 4.
* art. 45 (contraordenações): n.ºs 1 to 6, 9, 10.

## Modelling choices and readings
* Working days ("dias úteis") are plain naturals counted by the caller, with no calendar. A deadline "no prazo
  máximo de n dias úteis" is `elapsed ≤ n`; a minimum notice "com a antecedência de um dia útil" is `notice ≥ 1`.
* Ages are completed years. "Maior de 12 anos" / "idade superior a 12 anos" is read as `12 < age`, "menos de 12" as
  `age < 12`, "menores de 16" as `age < 16`, "igual ou superior a 16" as `16 ≤ age`. "Maior" (art. 28 n.º 11) is
  legal majority, 18 years (the Estatuto does not define it; it is a parameter, default 18).
* Facts the statute leaves to judgment ("gravemente perturbadora", "atendível", "notoriamente impeditivos", "grave
  constrangimento") are `Bool` inputs. Amounts left to other acts (the escalão B maxima of art. 45) are parameters.
* Art. 16 n.º 1 a): a written statement of the guardian suffices for illness of at most three working days, a medical
  statement for longer; a medical statement is also accepted for the short case (the text does not forbid it).
  A standing declaration for chronic or recurrent illness is a `Bool` input.
* Art. 16 n.º 1 m): "medida não suspensiva da escola" is read as any final outcome other than a suspension (so
  repreensão, transferência and expulsão all justify every preventive day); for a suspension of d days only the
  preventive days beyond day d are justified. Days up to d are the ones absorbed by the measure (art. 32 n.º 4).
* Art. 21 n.º 4: "Quando a medida ... não for possível ou o aluno for encaminhado ... e o encaminhamento ocorra após
  31 de janeiro" is read as `notPossible ∨ (redirected ∧ after 31 January)`. The stricter reading
  `(notPossible ∨ redirected) ∧ after 31 January` is also defined (`n4TriggerStrict`) and compared. "After 31
  January" is read inside a school year running September to August, i.e. months 2 to 8.
* Art. 26 n.º 7: "pela terceira vez ... ou pela quinta vez" is read as "at least" (once the review is due it stays
  due).
* Art. 28 n.º 11: "aplicada ao aluno maior quando ..." is read as a necessary condition (expulsion only for adults,
  and only when no other measure is notoriously adequate).
* Art. 30 / 33: the working-day periods are chained one after another (knowledge, despacho, instruction, report,
  decision) and none is suspended; the bounds in `maxBdToDecision` are therefore worst cases of that chain.
* Art. 45: the coima for the first child is the escalão B maximum of the child's cycle; with several children the
  sum is capped at the 3.º ciclo escalão B maximum (n.º 4). Both are parameters (Cents).

## Findings
* `age12_uncovered`, `age12_uncovered_any`: depends on the reading. Art. 38 n.º 2 is about the pupil
  «maior de 12 anos e menor de 16 anos» and n.º 3 about the one with «menos de 12 anos de idade».
  - ages in completed years and «maior de 12» as 13 or more: a pupil aged 12 is in neither number,
    and no duty to communicate is stated;
  - «maior de 12 anos» is whoever has already turned 12, so a pupil aged 12 is in n.º 2. No defect,
    or at most an instant, the birthday itself.

## Observations that are not defects
* Art. 20 n.º 10 applies from 16 and n.º 11 only to "maiores de 16": a pupil of exactly 16 whose regulation is
  silent gets neither (`age16_gap_when_regulation_silent`); the regulation measures of n.º 10 are still open to
  the school, so this is not claimed as a finding.
* Art. 21 n.º 4: the two readings of the 31 January condition differ (`n4_readings_differ_*`).
* Only the suspension of 9 to 12 working days can ground a class transfer under art. 37 (`art37_only_long_suspensions`).

## Left out
Art. 8 n.ºs 1 to 4 (rights to request meetings), art. 16 n.ºs 3, 5, 6, art. 17 n.º 2, art. 18 n.º 4, art. 20 n.ºs 2 to 4,
6, 9, art. 21 n.ºs 2, 6 to 8, art. 26 n.ºs 1, 3, 6, 9, 11, art. 28 n.ºs 1, 5, 7, art. 30 n.ºs 3, 7, 8, art. 31 n.ºs 4, 7,
8, art. 32 n.ºs 3, 5 to 7, art. 33 n.ºs 2, 5, 7, art. 36 n.ºs 3, 4, art. 38 n.ºs 1, 4, 5, art. 42 n.ºs 1, 2, art. 45
n.ºs 7, 8, 11: purely organisational, informational, or referring to the regulation of the school.
-/

namespace Law.Acts.Lei_51_2012.P001

open Law

/-! ## Common vocabulary -/

/-- School level, as far as the absence limits and consequences distinguish it. -/
inductive Level where
  | cycle1       -- 1.º ciclo do ensino básico
  | otherBasic   -- 2.º and 3.º ciclos
  | secondary    -- ensino secundário
  deriving DecidableEq, Repr

/-- The disciplinary sanctioning measures of art. 28 n.º 2, with the number of working days where relevant. -/
inductive Measure where
  | repreensaoRegistada
  | suspensaoAte3 (dias : Nat)
  | suspensaoEscola (dias : Nat)
  | transferencia
  | expulsao
  deriving DecidableEq, Repr

/-- Who can act under the Estatuto. -/
inductive Actor where
  | teacherOfClass
  | otherTeacher
  | nonTeachingStaff
  | director
  | directorGeral
  deriving DecidableEq, Repr

/-- Age of majority (parameter: not stated in the Estatuto). -/
def majorityAge : Nat := 18

/-! ## Art. 28 n.º 2: the measures -/

/-- Source: Lei 51/2012 [corpo] art. 28 n.º 2 (vigor 1900-01-01). A measure is well formed when a suspension "até 3
dias úteis" lasts 1 to 3 days and a "suspensão da escola" lasts 4 to 12 working days. -/
def Measure.valid : Measure → Bool
  | .repreensaoRegistada => true
  | .suspensaoAte3 d => 1 ≤ d && d ≤ 3
  | .suspensaoEscola d => 4 ≤ d && d ≤ 12
  | .transferencia => true
  | .expulsao => true

/-- A measure is a suspension (from school or "até 3 dias"). -/
def Measure.isSuspension : Measure → Bool
  | .suspensaoAte3 _ => true
  | .suspensaoEscola _ => true
  | _ => false

/-- Days of suspension, 0 for the other measures. -/
def Measure.days : Measure → Nat
  | .suspensaoAte3 d => d
  | .suspensaoEscola d => d
  | _ => 0

/-- Source: Lei 51/2012 [corpo] art. 28 n.º 2 (vigor 1900-01-01). The measures of alíneas c), d) and e) (suspensão
da escola, transferência, expulsão), which are the ones that need the full disciplinary procedure. -/
def Measure.needsProcedure : Measure → Bool
  | .suspensaoEscola _ => true
  | .transferencia => true
  | .expulsao => true
  | _ => false

/-- Every suspension length from 1 to 12 days falls in exactly one of the two suspension measures. -/
theorem suspension_lengths_partition (d : Nat) (h1 : 1 ≤ d) (h2 : d ≤ 12) :
    (Measure.suspensaoAte3 d).valid = true ↔ ¬ (Measure.suspensaoEscola d).valid = true := by
  simp [Measure.valid]; omega

/-! ## Art. 8 n.º 5: who may represent students -/

/-- Source: Lei 51/2012 [corpo] art. 8 n.º 5 (vigor 1900-01-01). A student may be elected or keep representing students
unless in the last two school years a sanctioning measure above the repreensão registada was applied, or the student
was excluded from a subject or retained for excessive absences. -/
def mayRepresentStudents (measuresLast2Years : List Measure)
    (excludedFromSubjectLast2Years retainedForAbsencesLast2Years : Bool) : Bool :=
  measuresLast2Years.all (fun m => m == .repreensaoRegistada) &&
    !excludedFromSubjectLast2Years && !retainedForAbsencesLast2Years

/-- A single suspension of any length disqualifies the student for two school years. -/
theorem suspension_disqualifies (m : Measure) (hm : m ≠ .repreensaoRegistada) (rest : List Measure) (e r : Bool) :
    mayRepresentStudents (m :: rest) e r = false := by
  cases m <;> simp_all [mayRepresentStudents]

/-! ## Art. 16: justification of absences -/

/-- Kind of illness proof presented. -/
inductive IllnessProof where
  | guardianWritten  -- informação escrita do encarregado de educação (or of the adult student)
  | doctor
  | none
  deriving DecidableEq, Repr

/-- Source: Lei 51/2012 [corpo] art. 16 n.º 1 a) (vigor 1900-01-01). Illness: written information by the guardian for
at most three working days of impediment, a doctor for more than three; a standing declaration for chronic or
recurrent illness may cover the whole school year. -/
def illnessProofOk (businessDays : Nat) (proof : IllnessProof) (standingDeclaration : Bool) : Bool :=
  standingDeclaration || proof == .doctor || (businessDays ≤ 3 && proof == .guardianWritten)

/-- The reasons of art. 16 n.º 1, with the facts each one needs. -/
inductive Reason where
  | illness (businessDays : Nat) (proof : IllnessProof) (standingDeclaration : Bool)       -- a)
  | prophylacticIsolation (healthAuthorityDeclaration : Bool)                               -- b)
  | familyDeath (withinLegalPeriod : Bool)                                                  -- c)
  | siblingBirth (daysAfterBirth : Nat)                                                     -- d)
  | outpatientTreatment (cannotBeOutsideLessons : Bool)                                     -- e)
  | familyCare (provenNoOtherPerson : Bool)                                                 -- f)
  | prenatalBirthBreastfeeding (underLegislation : Bool)                                    -- g)
  | religiousAct (cannotBeOutsideLessons commonlyRecognised : Bool)                         -- h)
  | recognisedActivity (publicInterestOrRelevant : Bool)                                    -- i)
  | highCompetition (underLegalTerms : Bool)                                                -- j)
  | legalObligation (cannotBeOutsideLessons : Bool)                                         -- k)
  | otherImpediment (provenNotImputable deemedAttendable : Bool)                            -- l)
  | preventiveSuspensionDay (dayIndex : Nat) (finalMeasure : Option Measure)                -- m)
  | studyVisit (subjectNotInvolved : Bool)                                                  -- n)
  | internalRegulation (provided : Bool)                                                    -- o)

/-- Source: Lei 51/2012 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Whether the reason gives a justified absence. For
alínea m) the preventive-suspension day number `dayIndex` (1-based) is justified when no sanctioning measure is
applied, the measure is not a suspension, or the day lies beyond the days of the suspension actually applied. -/
def Reason.justifies : Reason → Bool
  | .illness d p s => illnessProofOk d p s
  | .prophylacticIsolation h => h
  | .familyDeath w => w
  | .siblingBirth n => n ≤ 1
  | .outpatientTreatment c => c
  | .familyCare p => p
  | .prenatalBirthBreastfeeding u => u
  | .religiousAct c r => c && r
  | .recognisedActivity p => p
  | .highCompetition u => u
  | .legalObligation c => c
  | .otherImpediment p a => p && a
  | .preventiveSuspensionDay i m =>
      match m with
      | none => true
      | some meas => !meas.isSuspension || meas.days < i
  | .studyVisit s => s
  | .internalRegulation p => p

/-- Source: Lei 51/2012 [corpo] art. 16 n.º 2 (vigor 1900-01-01). The request: written, by the guardian (or the adult
student), to the class teacher or class director, stating the day and lesson, and entered in the caderneta (basic
education) or in the proper form (secondary). -/
def requestFormOk (level : Level) (written bySenderEntitled indicatesDayAndLesson addressedToTeacherOrDirector
    recordedInCaderneta recordedInForm : Bool) : Bool :=
  written && bySenderEntitled && indicatesDayAndLesson && addressedToTeacherOrDirector &&
    (match level with
     | .secondary => recordedInForm
     | _ => recordedInCaderneta)

/-- Source: Lei 51/2012 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Timeliness: when the reason is foreseeable the
justification is presented beforehand; otherwise by the 3rd working day after the absence. -/
def justificationOnTime (foreseeable : Bool) (presentedBeforehand : Bool) (bdAfterAbsence : Nat) : Bool :=
  if foreseeable then presentedBeforehand else bdAfterAbsence ≤ 3

/-- A preventive-suspension day beyond a suspension of d days is justified; a day inside it is not. -/
theorem preventive_day_boundary (d i : Nat) :
    (Reason.preventiveSuspensionDay i (some (.suspensaoEscola d))).justifies = decide (d < i) := by
  simp [Reason.justifies, Measure.isSuspension, Measure.days]

/-- A medical statement suffices for any length; a guardian's statement stops at three working days. -/
theorem guardian_proof_cliff :
    illnessProofOk 3 .guardianWritten false = true ∧ illnessProofOk 4 .guardianWritten false = false := by
  decide

/-! ## Art. 17: unjustified absences -/

/-- Facts about how an absence was handled. -/
structure AbsenceHandling where
  justificationPresented : Bool
  presentedInTime : Bool
  accepted : Bool
  markedByOrderOutOrSanction : Bool

/-- Source: Lei 51/2012 [corpo] art. 17 n.º 1 (vigor 1900-01-01). An absence is unjustified when no justification was
presented, it was late, it was not accepted, or the absence was marked because of an order out of the classroom or a
sanctioning measure. -/
def AbsenceHandling.unjustified (h : AbsenceHandling) : Bool :=
  !h.justificationPresented || !h.presentedInTime || !h.accepted || h.markedByOrderOutOrSanction

/-- Source: Lei 51/2012 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Unjustified absences are communicated to the
guardian (or adult student) by the class director or class teacher within three working days. -/
def communicationInTime (bdElapsed : Nat) : Bool := bdElapsed ≤ 3

/-- An absence is justified only if all three steps succeed and it was not caused by a sanction or order out. -/
theorem justified_iff (h : AbsenceHandling) :
    h.unjustified = false ↔
      (h.justificationPresented = true ∧ h.presentedInTime = true ∧ h.accepted = true ∧
        h.markedByOrderOutOrSanction = false) := by
  cases h with | mk a b c d => cases a <;> cases b <;> cases c <;> cases d <;> simp [AbsenceHandling.unjustified]

/-! ## Art. 18: excessive absences -/

/-- How the absence limit is fixed. -/
inductive AbsenceRegime where
  /-- n.º 1: counts unjustified absences only. -/
  | general (level : Level) (weeklyLessonsOfSubject : Nat)
  /-- n.º 2: vocational and similar offers: limit in the specific regulation or school regulation; `countsJustified`
  says whether justified absences count against it. -/
  | qualifying (limit : Nat) (countsJustified : Bool)

/-- Source: Lei 51/2012 [corpo] art. 18 n.º 1 a), n.º 1 b), n.º 2 (vigor 1900-01-01). The limit: 10 days in the 1.º
ciclo, twice the weekly lessons per subject otherwise, or the regulated limit for qualifying offers. -/
def absenceLimit : AbsenceRegime → Nat
  | .general .cycle1 _ => 10
  | .general _ w => 2 * w
  | .qualifying l _ => l

/-- Absences counted against the limit. -/
def countedAbsences (r : AbsenceRegime) (unjustified justified : Nat) : Nat :=
  match r with
  | .qualifying _ true => unjustified + justified
  | _ => unjustified

/-- Source: Lei 51/2012 [corpo] art. 18 n.º 1, n.º 2 (vigor 1900-01-01). The student is in excess when the counted
absences exceed the limit ("não podem exceder"). -/
def excessiveAbsences (r : AbsenceRegime) (unjustified justified : Nat) : Bool :=
  absenceLimit r < countedAbsences r unjustified justified

/-- Source: Lei 51/2012 [corpo] art. 18 n.º 3 (vigor 1900-01-01). When half the limit is reached the guardian (or the
adult student) is summoned to the school. -/
def halfLimitReached (r : AbsenceRegime) (unjustified justified : Nat) : Bool :=
  absenceLimit r ≤ 2 * countedAbsences r unjustified justified

/-- Source: Lei 51/2012 [corpo] art. 18 n.º 5 (vigor 1900-01-01). The comissão de proteção must be told of the excess
when summoning proved impracticable for reasons not imputable to the school, the situation is specially serious, and
the student is a minor. -/
def informCPCJ (minor summoningImpracticable notImputableToSchool speciallySerious : Bool) : Bool :=
  minor && summoningImpracticable && notImputableToSchool && speciallySerious

/-- Excess implies the half-limit summons was already due (for a positive limit). -/
theorem excess_implies_half (r : AbsenceRegime) (u j : Nat) :
    excessiveAbsences r u j = true → halfLimitReached r u j = true := by
  simp only [excessiveAbsences, halfLimitReached, decide_eq_true_eq]
  omega

/-- Outside the 1.º ciclo the half-limit is exactly the weekly number of lessons of the subject. -/
theorem general_half_is_weekly (level : Level) (hl : level ≠ .cycle1) (w u : Nat) :
    halfLimitReached (.general level w) u 0 = decide (w ≤ u) := by
  cases level <;> simp_all [halfLimitReached, absenceLimit, countedAbsences] <;> omega

/-- The 1.º ciclo cliff: 10 unjustified days are allowed, the 11th is excessive; the summons comes at 5. -/
theorem cycle1_cliff :
    excessiveAbsences (.general .cycle1 0) 10 0 = false ∧ excessiveAbsences (.general .cycle1 0) 11 0 = true ∧
    halfLimitReached (.general .cycle1 0) 4 0 = false ∧ halfLimitReached (.general .cycle1 0) 5 0 = true := by
  decide

/-! ## Art. 20: recovery and integration measures -/

/-- Source: Lei 51/2012 [corpo] art. 20 n.º 1, n.º 5 (vigor 1900-01-01). Recovery activities may be required of a
student under 16 who violated the absence limits, and only once in each school year. -/
def recoveryActivitiesMayBeRequired (age : Nat) (limitViolated alreadyAppliedThisYear : Bool) : Bool :=
  decide (age < 16) && limitViolated && !alreadyAppliedThisYear

/-- Source: Lei 51/2012 [corpo] art. 20 n.º 8 (vigor 1900-01-01). The duty to carry out the activities ceases when
the absences that made the limit be exceeded were determined by absences recorded after an order out of the
classroom or a suspension: without them the limit would not have been exceeded. -/
def determinedByOrderOutOrSuspension (limit total fromOrderOutOrSuspension : Nat) : Bool :=
  decide (limit < total) && decide (total - fromOrderOutOrSuspension ≤ limit)

/-- The duty ceases exactly when those absences are decisive for the excess. -/
theorem determinant_iff (limit total fromOut : Nat) :
    determinedByOrderOutOrSuspension limit total fromOut = true ↔
      (limit < total ∧ ¬ (limit < total - fromOut)) := by
  simp [determinedByOrderOutOrSuspension]

/-- Source: Lei 51/2012 [corpo] art. 20 n.º 10, n.º 11 (vigor 1900-01-01). Which regime follows a violation of the
limits: the recovery activities (under 16, or by adaptation for older students when the school regulation is silent)
or the measures of the school regulation (from 16). Result: (recovery activities, regulation measures). -/
def regimeForViolation (age : Nat) (regulationCoversMatter : Bool) : Bool × Bool :=
  (decide (age < 16) || (decide (16 < age) && !regulationCoversMatter), decide (16 ≤ age) && regulationCoversMatter)

/-- Observation: a student of exactly 16 under a regulation silent on the matter has neither regime. -/
theorem age16_gap_when_regulation_silent : regimeForViolation 16 false = (false, false) := by decide

/-- Source: Lei 51/2012 [corpo] art. 20 n.º 7 (vigor 1900-01-01). When the non-compliance with the duty of
attendance ends, the absences in excess are disregarded: the counted total drops to at most the limit. -/
def absencesAfterCessation (limit total : Nat) (ceased : Bool) : Nat :=
  if ceased then min total limit else total

/-! ## Art. 21: non-compliance or ineffectiveness -/

/-- Recipients of a communication. -/
inductive Recipient where
  | cpcj
  | ministerioPublico
  deriving DecidableEq, Repr

/-- Source: Lei 51/2012 [corpo] art. 21 n.º 1 (vigor 1900-01-01). For a minor, non-compliance, ineffectiveness or
impossibility of the measures must be communicated to the comissão de proteção, or to the Ministério Público when
there is none. -/
def communicationOnNonCompliance (minor : Bool) (cpcjExists : Bool) : Option Recipient :=
  if minor then (if cpcjExists then some .cpcj else some .ministerioPublico) else none

/-- Source: Lei 51/2012 [corpo] art. 21 n.º 3 (vigor 1900-01-01). The director may extend the corrective measure to
the end of the school year for a student over 12 who attended the same year in the previous school year. -/
def extensionPossible (age : Nat) (attendedSameYearLastYear directorDecides : Bool) : Bool :=
  decide (12 < age) && attendedSameYearLastYear && directorDecides

/-- "After 31 January" inside a school year running September to August (months 2 to 8). -/
def afterJan31 (d : Date) : Bool := 2 ≤ d.m && d.m ≤ 8

/-- Source: Lei 51/2012 [corpo] art. 21 n.º 4 (vigor 1900-01-01). The retention/exclusion consequences apply when the
measure of n.os 1 and 2 is not possible, or the student is redirected to another offer after 31 January, and the
non-compliance or ineffectiveness is not due to the school. Reading: `notPossible ∨ (redirected ∧ after 31 January)`. -/
def n4Trigger (notPossible redirected : Bool) (redirectionDate : Option Date) (nonCompliance notDueToSchool : Bool) : Bool :=
  (notPossible || (redirected && (redirectionDate.map afterJan31).getD false)) && nonCompliance && notDueToSchool

/-- Stricter reading of the same sentence: `(notPossible ∨ redirected) ∧ redirection after 31 January`. -/
def n4TriggerStrict (notPossible redirected : Bool) (redirectionDate : Option Date) (nonCompliance notDueToSchool : Bool) : Bool :=
  (notPossible || redirected) && (redirectionDate.map afterJan31).getD false && nonCompliance && notDueToSchool

/-- Outcomes of art. 21 n.º 4. -/
inductive Consequence where
  | retentionWithAttendance
  | retention
  | exclusionFromSubjects
  deriving DecidableEq, Repr

/-- Source: Lei 51/2012 [corpo] art. 21 n.º 4 a), n.º 4 b) (vigor 1900-01-01). 1.º ciclo: retention with the duty to
attend until the end of the year or redirection; other basic education: retention; secondary: exclusion from the
subjects with excess absences. -/
def n4Consequence : Level → Consequence
  | .cycle1 => .retentionWithAttendance
  | .otherBasic => .retention
  | .secondary => .exclusionFromSubjects

/-- Source: Lei 51/2012 [corpo] art. 21 n.º 4 b) (vigor 1900-01-01). Except in the 1.º ciclo, the student must still
attend school until the end of the year and until 18, or until redirection if earlier; this is the age bound. -/
def attendanceDutyContinues (level : Level) (age : Nat) (redirectedAlready : Bool) : Bool :=
  (level != .cycle1) && decide (age < 18) && !redirectedAlready

/-- Source: Lei 51/2012 [corpo] art. 21 n.º 5 (vigor 1900-01-01). In qualifying offers non-compliance or
ineffectiveness leads to exclusion of the modules or training units in progress, whatever the age. -/
def qualifyingConsequenceExcludesModules (nonComplianceOrIneffective : Bool) : Bool := nonComplianceOrIneffective

/-- The two readings differ when the measure is simply impossible and there is no redirection at all. -/
theorem n4_readings_differ_not_possible :
    n4Trigger true false none true true = true ∧ n4TriggerStrict true false none true true = false := by decide

/-- They also differ when the measure is impossible but the student is redirected before 31 January. -/
theorem n4_readings_differ_early_redirect :
    n4Trigger true true (some ⟨2025, 12, 1⟩) true true = true ∧
    n4TriggerStrict true true (some ⟨2025, 12, 1⟩) true true = false := by decide

/-- The strict reading implies the main reading, so they differ only in the two cases above. -/
theorem n4_strict_implies_main (a b : Bool) (d : Option Date) (c e : Bool) :
    n4TriggerStrict a b d c e = true → n4Trigger a b d c e = true := by
  revert c e
  cases a <;> cases b <;> cases d <;> intro c e <;> cases c <;> cases e <;> simp [n4Trigger, n4TriggerStrict]

/-! ## Art. 23: reporting an occurrence -/

/-- Source: Lei 51/2012 [corpo] art. 23 n.º 1 (vigor 1900-01-01). A teacher or non-teaching staff member reports
conduct that may be a disciplinary offence to the director immediately (zero working days of delay). -/
def staffReportDelayOk (bdDelay : Nat) : Bool := bdDelay = 0

/-- Source: Lei 51/2012 [corpo] art. 23 n.º 2 (vigor 1900-01-01). A student tells the class teacher or class director
immediately; the latter, if the conduct is serious or very serious, reports to the director within one working day. -/
def studentWitnessChainOk (studentDelay : Nat) (grave : Bool) (directorForwardingBd : Nat) : Bool :=
  decide (studentDelay = 0) && (!grave || decide (directorForwardingBd ≤ 1))

/-! ## Art. 26: corrective measures -/

/-- The corrective measures of art. 26 n.º 2. -/
inductive Corrective where
  | advertencia
  | ordemDeSaida
  | tarefasIntegracao
  | condicionamentoAcesso
  | mudancaDeTurma
  deriving DecidableEq, Repr

/-- Source: Lei 51/2012 [corpo] art. 26 n.º 4, n.º 5, n.º 8 (vigor 1900-01-01). Who may apply the measure. Advertência:
in the classroom only the teacher, outside any teacher or non-teaching staff member; order out: only the teacher of
the class; tarefas, condicionamento and mudança de turma: the director. -/
def correctiveCompetent (m : Corrective) (inClassroom : Bool) (a : Actor) : Bool :=
  match m with
  | .advertencia =>
      if inClassroom then a == .teacherOfClass
      else a == .teacherOfClass || a == .otherTeacher || a == .nonTeachingStaff
  | .ordemDeSaida => a == .teacherOfClass
  | _ => a == .director

/-- Source: Lei 51/2012 [corpo] art. 26 n.º 5 (vigor 1900-01-01). An order out of the classroom implies an
unjustified absence mark for the student (and the student stays in school). -/
def orderOutMarksUnjustified : Bool := true

/-- Source: Lei 51/2012 [corpo] art. 26 n.º 7 (vigor 1900-01-01). The class council must analyse the situation when,
in the same school year, the order out was applied at least three times by the same teacher or at least five times by
any teachers. -/
def orderOutReviewDue (timesBySameTeacher timesInTotal : Nat) : Bool :=
  3 ≤ timesBySameTeacher || 5 ≤ timesInTotal

/-- Source: Lei 51/2012 [corpo] art. 26 n.º 10 (vigor 1900-01-01). The restriction of access to spaces or equipment
may not exceed one school year. -/
def accessRestrictionDurationOk (days schoolYearDays : Nat) : Bool := days ≤ schoolYearDays

/-- Two orders out from each of two teachers do not trigger the review; a fifth from anyone does. -/
theorem order_out_review_cases :
    orderOutReviewDue 2 4 = false ∧ orderOutReviewDue 2 5 = true ∧ orderOutReviewDue 3 3 = true := by decide

/-- The review is monotone in both counts. -/
theorem order_out_review_mono (a b c d : Nat) (h1 : a ≤ c) (h2 : b ≤ d) :
    orderOutReviewDue a b = true → orderOutReviewDue c d = true := by
  simp only [orderOutReviewDue, Bool.or_eq_true, decide_eq_true_eq]; omega

/-- Advertência in the classroom is exclusive to the teacher. -/
theorem advertencia_in_class_exclusive (a : Actor) :
    correctiveCompetent .advertencia true a = true ↔ a = .teacherOfClass := by
  cases a <;> simp [correctiveCompetent]

/-! ## Art. 28: sanctioning measures -/

/-- Source: Lei 51/2012 [corpo] art. 28 n.º 3, n.º 4, n.º 6, n.º 8, n.º 10 (vigor 1900-01-01). The competent actor:
repreensão by the class teacher when the offence was in the classroom, else the director; both suspensions by the
director; transferência and expulsão by the director-geral da educação (delegable). -/
def sanctionCompetent (m : Measure) (offenceInClassroom : Bool) : Actor :=
  match m with
  | .repreensaoRegistada => if offenceInClassroom then .teacherOfClass else .director
  | .suspensaoAte3 _ => .director
  | .suspensaoEscola _ => .director
  | .transferencia => .directorGeral
  | .expulsao => .directorGeral

/-- Source: Lei 51/2012 [corpo] art. 28 n.º 9 (vigor 1900-01-01). Transfer only for a student aged at least 10 and,
during compulsory schooling, only if attendance at another school in the same or nearest locality, served by public
or school transport, is assured. -/
def transferAdmissible (age : Nat) (compulsorySchooling alternativeSchoolAssured : Bool) : Bool :=
  decide (10 ≤ age) && (!compulsorySchooling || alternativeSchoolAssured)

/-- Source: Lei 51/2012 [corpo] art. 28 n.º 10 (vigor 1900-01-01). Expulsion retains the student in the year and bans
access to the school for the rest of that school year and the next two (`k` = school years after the year of
application; 0 is the year itself). -/
def expulsionBansAccess (k : Nat) : Bool := k ≤ 2

/-- Source: Lei 51/2012 [corpo] art. 28 n.º 11 (vigor 1900-01-01). Expulsion is applied only to an adult student and
only when it is notorious that no other measure or form of accountability will achieve compliance. -/
def expulsionAdmissible (age : Nat) (notoriouslyNoOtherMeasure : Bool) : Bool :=
  decide (majorityAge ≤ age) && notoriouslyNoOtherMeasure

/-- Source: Lei 51/2012 [corpo] art. 28 n.º 4 (vigor 1900-01-01). The suspension of up to three days is applied by the
director with reasons, after the student's rights of audiência and defesa. -/
def shortSuspensionRegular (reasoned audienceAndDefenceHeard : Bool) : Bool := reasoned && audienceAndDefenceHeard

/-- Source: Lei 51/2012 [corpo] art. 28 n.º 12 (vigor 1900-01-01). Reparation of damage: the calculated value may be
reduced by a proportion (in milli-percent, at most 100 000 = 100 %) set by the director; result in units of 10⁻⁵ cent
as in `Law.scaled`. -/
def reparationValue (calculated : Cents) (reductionMilliPercent : Rate) : Int :=
  scaled calculated (100000 - reductionMilliPercent)

/-- A valid reduction never raises the value and never makes it negative. -/
theorem reparation_bounds (c : Int) (r : Int) (hc : 0 ≤ c) (h0 : 0 ≤ r) (h1 : r ≤ 100000) :
    0 ≤ reparationValue c r ∧ reparationValue c r ≤ scaled c 100000 := by
  unfold reparationValue scaled
  have h0' : (0 : Int) ≤ r := h0
  have h1' : r ≤ (100000 : Int) := h1
  constructor
  · exact Int.mul_nonneg hc (by omega)
  · exact Int.mul_le_mul_of_nonneg_left (by omega) hc

/-- Expulsion and transfer are decided above the school level, never by the teacher or the director. -/
theorem heavy_measures_by_directorGeral (m : Measure) (inClass : Bool) (h : m = .transferencia ∨ m = .expulsao) :
    sanctionCompetent m inClass = .directorGeral := by
  rcases h with rfl | rfl <;> rfl

/-- Transfer is impossible below age 10, whatever else holds. -/
theorem transfer_needs_age10 (age : Nat) (c a : Bool) (h : age < 10) : transferAdmissible age c a = false := by
  simp [transferAdmissible]; omega

/-! ## Art. 30 and 31: disciplinary procedure -/

/-- Source: Lei 51/2012 [corpo] art. 30 n.º 1 (vigor 1900-01-01). The director opens the procedure when the conduct may
lead to a suspension from school, transferência or expulsão. -/
def procedureRequired (m : Measure) : Bool := m.needsProcedure

/-- The working-day delays actually observed in a procedure. -/
structure Timeline where
  despachoAfterKnowledge : Nat
  instructorNotifiedAfterDespacho : Nat
  instructionAfterNotification : Nat
  reportAfterInstruction : Nat
  communicationToDGEAfterReport : Nat

/-- Source: Lei 51/2012 [corpo] art. 30 n.º 2, n.º 4, n.º 5, n.º 9, n.º 10 (vigor 1900-01-01). Despacho within 2
working days of knowledge, the instructor notified the same day, instruction within 6, final report within 3, and
for a proposed transfer or expulsion the communication to the director-geral within 2. -/
def Timeline.compliant (t : Timeline) (toDGE : Bool) : Bool :=
  t.despachoAfterKnowledge ≤ 2 && t.instructorNotifiedAfterDespacho = 0 && t.instructionAfterNotification ≤ 6 &&
    t.reportAfterInstruction ≤ 3 && (!toDGE || t.communicationToDGEAfterReport ≤ 2)

/-- Source: Lei 51/2012 [corpo] art. 30 n.º 6 (vigor 1900-01-01). The interested parties are summoned with at least
one working day's notice. -/
def hearingNoticeOk (noticeBd : Nat) : Bool := 1 ≤ noticeBd

/-- Source: Lei 51/2012 [corpo] art. 33 n.º 1, n.º 4 (vigor 1900-01-01). Decision deadline after receiving the
report (2 working days) or, for transferência and expulsão, after the file reaches the Direção-Geral (5). -/
def decisionDeadlineBd (m : Measure) : Nat :=
  match m with
  | .transferencia => 5
  | .expulsao => 5
  | _ => 2

/-- Longest chain from the school learning of the facts to the final decision when every deadline is used in full
(art. 30 n.ºs 2, 4, 5, 9, 10 and art. 33 n.ºs 1, 4). -/
def maxBdToDecision (m : Measure) : Nat :=
  2 + 0 + 6 + 3 + (if m.needsProcedure && (m == .transferencia || m == .expulsao) then 2 else 0) + decisionDeadlineBd m

/-- A suspension from school is decided at the latest 13 working days after the school learns of the facts. -/
theorem suspension_decided_within_13 (d : Nat) : maxBdToDecision (.suspensaoEscola d) = 13 := by
  simp [maxBdToDecision, Measure.needsProcedure, decisionDeadlineBd]

/-- Transfer or expulsion take up to 18 working days: five more than a suspension. -/
theorem transfer_expulsion_decided_within_18 :
    maxBdToDecision .transferencia = 18 ∧ maxBdToDecision .expulsao = 18 := by decide

/-- Source: Lei 51/2012 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Recognition of the facts may replace the instruction
when the student is over 12, asks for it, the hearing is held within two working days of the instructor's
nomination, and at least 24 hours after the facts. -/
def recognitionMayReplaceInstruction (age : Nat) (atStudentRequest : Bool) (bdAfterNomination hoursSinceFacts : Nat) : Bool :=
  decide (12 < age) && atStudentRequest && decide (bdAfterNomination ≤ 2) && decide (24 ≤ hoursSinceFacts)

/-- Source: Lei 51/2012 [corpo] art. 31 n.º 2, n.º 3 (vigor 1900-01-01). Persons present at the hearing: instructor,
student, the guardian of a minor (whose absence, if duly summoned, does not prevent it), the class director or tutor
or a substitute, and a teacher chosen by the student. -/
def recognitionHearingComposed (minor : Bool) (instructor student guardianPresent guardianDulySummoned
    classDirectorOrSubstitute teacherChosen : Bool) : Bool :=
  instructor && student && (!minor || guardianPresent || guardianDulySummoned) && classDirectorOrSubstitute && teacherChosen

/-- Source: Lei 51/2012 [corpo] art. 31 n.º 5, n.º 6 (vigor 1900-01-01). The facts are validly recognised only if the
record was read aloud and explained with the information that signing is not compulsory, and every person present
signs, the student before anyone else. -/
def recognitionValid (recordReadAndExplained notObligedToSign allPresentSigned studentSignedFirst : Bool) : Bool :=
  recordReadAndExplained && notObligedToSign && allPresentSigned && studentSignedFirst

/-- A student of exactly 12 cannot use the shortcut (completed-years reading). -/
theorem no_shortcut_at_12 (r : Bool) (b h : Nat) : recognitionMayReplaceInstruction 12 r b h = false := by
  simp [recognitionMayReplaceInstruction]

/-! ## Art. 32: preventive suspension -/

/-- Source: Lei 51/2012 [corpo] art. 32 n.º 1 (vigor 1900-01-01). The director may suspend preventively, by reasoned
order, when the presence is seriously disruptive, or necessary and adequate for peace and tranquillity, or harms
the instruction of the procedure. -/
def preventiveSuspensionAllowed (reasoned seriouslyDisruptive publicPeace harmsInstruction : Bool) : Bool :=
  reasoned && (seriouslyDisruptive || publicPeace || harmsInstruction)

/-- Source: Lei 51/2012 [corpo] art. 32 n.º 2 (vigor 1900-01-01). Duration as the director finds adequate, extendable
until the final decision, but never more than 10 working days. -/
def preventiveDurationOk (workingDays : Nat) : Bool := workingDays ≤ 10

/-- Source: Lei 51/2012 [corpo] art. 32 n.º 4 (vigor 1900-01-01). Days of preventive suspension are deducted from a
suspension from school (4 to 12 days) finally imposed. -/
def remainingSuspensionDays (imposed servedPreventively : Nat) : Nat := imposed - servedPreventively

/-- Days out of school in total are the longer of the two periods, hence never more than 12. -/
theorem total_exclusion_le_12 (imposed served : Nat) (h : imposed ≤ 12) (hs : preventiveDurationOk served = true) :
    served + remainingSuspensionDays imposed served ≤ 12 := by
  simp [preventiveDurationOk, remainingSuspensionDays] at *; omega

/-- A preventive suspension longer than a short imposed suspension is fully absorbed and the excess days are the
ones that art. 16 n.º 1 m) justifies. -/
theorem preventive_excess_is_justified (imposed served : Nat) (h : imposed ≤ served) :
    remainingSuspensionDays imposed served = 0 := by
  simp [remainingSuspensionDays]; omega

/-! ## Art. 33: final decision -/

/-- Source: Lei 51/2012 [corpo] art. 33 n.º 3 (vigor 1900-01-01). The execution may be suspended for every measure
except transferência and expulsão. -/
def executionMaybeSuspended (m : Measure) : Bool :=
  match m with
  | .transferencia => false
  | .expulsao => false
  | _ => true

/-- Source: Lei 51/2012 [corpo] art. 33 n.º 6 (vigor 1900-01-01). The student is personally notified on the next
working day after the decision, or, for a minor, the guardian within two working days. -/
def notificationDeadlineBd (minor : Bool) : Nat := if minor then 2 else 1

/-- Source: Lei 51/2012 [corpo] art. 33 n.º 8 (vigor 1900-01-01). For a minor, a measure at least as heavy as a
suspension from school for more than five working days, with execution not suspended, must be communicated by the
director to the comissão de proteção. -/
def mustCommunicateToCPCJ (minor : Bool) (m : Measure) (executionSuspended : Bool) : Bool :=
  minor && !(executionSuspended && executionMaybeSuspended m) &&
    (match m with
     | .suspensaoEscola d => 5 < d
     | .transferencia => true
     | .expulsao => true
     | _ => false)

/-- For a minor, transfer and expulsion are always communicated, since their execution cannot be suspended. -/
theorem heavy_always_communicated (m : Measure) (s : Bool) (h : m = .transferencia ∨ m = .expulsao) :
    mustCommunicateToCPCJ true m s = true := by
  rcases h with rfl | rfl <;> simp [mustCommunicateToCPCJ, executionMaybeSuspended]

/-- A suspension of up to 3 days is never communicated under this rule. -/
theorem short_suspension_not_communicated (d : Nat) (s : Bool) :
    mustCommunicateToCPCJ true (.suspensaoAte3 d) s = false := by
  simp [mustCommunicateToCPCJ]

/-! ## Art. 36: appeals -/

/-- Recipient of an appeal. -/
inductive AppealTo where
  | conselhoGeral
  | membroDoGoverno
  deriving DecidableEq, Repr

/-- Source: Lei 51/2012 [corpo] art. 36 n.º 1 (vigor 1900-01-01). The appeal is filed within 5 working days at the
school's administrative services, to the conselho geral for measures applied by teachers or the director, and to the
member of the government for measures applied by the director-geral. -/
def appealRecipient (applier : Actor) : Option AppealTo :=
  match applier with
  | .directorGeral => some .membroDoGoverno
  | .teacherOfClass => some .conselhoGeral
  | .director => some .conselhoGeral
  | _ => none

/-- Deadline to file the appeal, in working days. -/
def appealFilingDeadlineBd : Nat := 5

/-- Source: Lei 51/2012 [corpo] art. 36 n.º 2 (vigor 1900-01-01). The appeal has only devolutive effect, except
against the measures of art. 28 n.º 2 c) to e) (suspension from school, transfer, expulsion), where it suspends. -/
def appealSuspendsMeasure (m : Measure) : Bool := m.needsProcedure

/-- Source: Lei 51/2012 [corpo] art. 36 n.º 5, n.º 6 (vigor 1900-01-01). The conselho geral decides within 15 working
days; a ministerial ruling is sent to the school within 5 working days. -/
def appealDecisionDeadlineBd (to : AppealTo) : Nat :=
  match to with
  | .conselhoGeral => 15
  | .membroDoGoverno => 5

/-- The appeal against the two lighter measures never suspends them. -/
theorem light_measures_not_suspended_by_appeal (d : Nat) :
    appealSuspendsMeasure .repreensaoRegistada = false ∧ appealSuspendsMeasure (.suspensaoAte3 d) = false := by
  simp [appealSuspendsMeasure, Measure.needsProcedure]

/-- The appeal against a measure that requires the disciplinary procedure always suspends it, the same set that
needs the procedure of art. 30. -/
theorem suspending_iff_procedure (m : Measure) : appealSuspendsMeasure m = procedureRequired m := rfl

/-! ## Art. 37: transfer to another class -/

/-- Source: Lei 51/2012 [corpo] art. 37 n.º 1 (vigor 1900-01-01). A teacher or classmate who suffered moral or
physical aggression may ask the director to move the aggressor to a class the teacher does not teach or the
requester does not attend, when the aggressor was effectively suspended from school for more than eight working days
and the return could cause serious constraint and disturbance. -/
def classTransferRequestAdmissible (requesterIsTeacherOrClassmateVictim aggressionMoralOrPhysical : Bool)
    (m : Measure) (executionSuspended returnWouldCauseGraveConstraint : Bool) : Bool :=
  requesterIsTeacherOrClassmateVictim && aggressionMoralOrPhysical &&
    (match m with
     | .suspensaoEscola d => 8 < d && !executionSuspended
     | _ => false) &&
    returnWouldCauseGraveConstraint

/-- Source: Lei 51/2012 [corpo] art. 37 n.º 2, n.º 3 (vigor 1900-01-01). The director decides within 5 working days with
reasons; the request may be refused only because the school has no other class where the student can attend the
subject, or because granting it would gravely harm the student's training path. -/
def classTransferRefusalAllowed (noOtherClass wouldGravelyPrejudiceTraining : Bool) : Bool :=
  noOtherClass || wouldGravelyPrejudiceTraining

/-- Decision deadline in working days. -/
def classTransferDecisionBd : Nat := 5

/-- Only a valid suspension from school of 9 to 12 working days can ground the request. -/
theorem art37_only_long_suspensions (a b : Bool) (m : Measure) (s c : Bool) (hv : m.valid = true)
    (h : classTransferRequestAdmissible a b m s c = true) : ∃ d, m = .suspensaoEscola d ∧ 9 ≤ d ∧ d ≤ 12 := by
  cases m <;> simp_all [classTransferRequestAdmissible, Measure.valid]
  omega

/-! ## Art. 38: communication of facts that may be crimes -/

/-- Source: Lei 51/2012 [corpo] art. 38 n.º 2, n.º 3 (vigor 1900-01-01). The school management must report conduct
that may be a crime: for a student over 12 and under 16 to the Ministério Público at the juvenile court; for a student
under 12 to the comissão de proteção, or the Ministério Público when there is none. -/
def reportCrimeRecipient (age : Nat) (mayBeCrime cpcjExists : Bool) : Option Recipient :=
  if !mayBeCrime then none
  else if 12 < age && age < 16 then some .ministerioPublico
  else if age < 12 then (if cpcjExists then some .cpcj else some .ministerioPublico)
  else none

/-- Finding that depends on the reading: in completed years, a student aged 12 is neither «maior de
12 anos e menor de 16 anos» nor has «menos de 12 anos», so no duty to communicate is stated. No
defect if «maior de 12 anos» is whoever has already turned 12. -/
theorem age12_uncovered : reportCrimeRecipient 12 true true = none ∧ reportCrimeRecipient 12 true false = none := by
  decide

/-- The gap is exactly age 12 between the lowest age and 16: every other age below 16 has a recipient. -/
theorem age12_uncovered_any (age : Nat) (c : Bool) (h : age < 16) :
    reportCrimeRecipient age true c = none ↔ age = 12 := by
  by_cases h1 : age < 12
  · have h4 : ¬ (12 < age) := by omega
    cases c <;> simp [reportCrimeRecipient, h1, h4] <;> omega
  · by_cases h2 : age = 12
    · subst h2; simp [reportCrimeRecipient]
    · have h3 : 12 < age := by omega
      simp [reportCrimeRecipient, h3, h]; omega

/-! ## Art. 42: authority of the teacher -/

/-- Source: Lei 51/2012 [corpo] art. 42 n.º 3 (vigor 1900-01-01). A teacher's evaluation proposal or decision is
sufficiently reasoned when presented and justified orally to the class council and briefly recorded in the minutes;
it is deemed ratified by the council's approval unless the minutes say otherwise. -/
def evaluationSufficientlyReasoned (orallyPresentedAndJustified recordedInMinutes : Bool) : Bool :=
  orallyPresentedAndJustified && recordedInMinutes

/-- Ratification by approval unless the minutes expressly record the contrary. -/
def evaluationRatified (approvedByCouncil minutesExpresslyContrary : Bool) : Bool :=
  approvedByCouncil && !minutesExpresslyContrary

/-- Source: Lei 51/2012 [corpo] art. 42 n.º 4 (vigor 1900-01-01). Crimes against a teacher's person or property in
or because of their functions are aggravated by one third in both limits of the penalty. Value in thirds of the
original unit: the aggravated limit is `aggravatedThirds x / 3`; the statute gives no rounding. -/
def aggravatedThirds (limit : Nat) : Nat := 4 * limit

/-- The aggravation applies to crimes against a teacher in or because of their functions. -/
def aggravationApplies (victimIsTeacher inOrBecauseOfFunctions : Bool) : Bool :=
  victimIsTeacher && inOrBecauseOfFunctions

/-- The aggravated frame keeps min ≤ max and every limit strictly grows unless it is zero. -/
theorem aggravation_monotone (lo hi : Nat) (h : lo ≤ hi) :
    aggravatedThirds lo ≤ aggravatedThirds hi ∧ (0 < lo → 3 * lo < aggravatedThirds lo) := by
  unfold aggravatedThirds; omega

/-! ## Art. 45: coimas -/

/-- Source: Lei 51/2012 [corpo] art. 45 n.º 1 (vigor 1900-01-01). The offence: guardians of minors persist consciously
and repeatedly in non-compliance with their duties and refuse, fail to attend or render ineffective the offered parental
capacitation. -/
def isContraordenacao (minorStudent consciousAndReiterated refusedOrIneffectiveCapacitation : Bool) : Bool :=
  minorStudent && consciousAndReiterated && refusedOrIneffectiveCapacitation

/-- Source: Lei 51/2012 [corpo] art. 45 n.º 6 (vigor 1900-01-01). Negligence is punishable. -/
def negligencePunishable : Bool := true

/-- Source: Lei 51/2012 [corpo] art. 45 n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). Total coimas: one per child, each equal
to the escalão B maximum for the child's cycle (`maxB`); for several children in the same school and school year the
sum may not exceed the highest escalão B maximum of the 3.º ciclo (`cap3`). -/
def totalCoimas (maxB : List Cents) (cap3 : Cents) : Cents :=
  match maxB with
  | [_] => maxB.foldl (· + ·) 0
  | _ => min (maxB.foldl (· + ·) 0) cap3

/-- Source: Lei 51/2012 [corpo] art. 45 n.º 9 (vigor 1900-01-01). Default on a coima: double its value; where the
alternative sanction of n.º 5 was used, loss of manual support in the next school year instead. Result: (doubled
coima, loses support next year). -/
def defaultConsequence (coima : Cents) (alternativeSanctionApplied : Bool) : Cents × Bool :=
  if alternativeSanctionApplied then (0, true) else (2 * coima, false)

/-- Source: Lei 51/2012 [corpo] art. 45 n.º 5, n.º 10 (vigor 1900-01-01). For families receiving school social action,
privation of school support and its restitution may replace the coima, for at most one school year. -/
def alternativeSanctionOk (receivesActionSocial : Bool) (schoolYearsDuration : Nat) : Bool :=
  receivesActionSocial && decide (schoolYearsDuration ≤ 1)

/-- With two or more children the total never exceeds the 3.º ciclo cap. -/
theorem multi_child_cap (a b : Cents) (rest : List Cents) (cap : Cents) :
    totalCoimas (a :: b :: rest) cap ≤ cap := by
  simp only [totalCoimas]
  exact Int.min_le_right _ _

/-- Doubling after default can exceed the cap: the cap bounds the original coimas, not the doubled amount. -/
theorem doubled_can_exceed_cap : ∃ cap, (defaultConsequence (totalCoimas [10, 10] cap) false).1 > cap := by
  exact ⟨5, by decide⟩

end Law.Acts.Lei_51_2012.P001
