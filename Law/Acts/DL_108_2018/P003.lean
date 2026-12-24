import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 108/2018 (proteção contra radiações ionizantes), batch 003

## Articles formalized
Art. 88 (ficha médica: retention period and content), 93 (air crew), 105 (equipment requirements), 107 (accidental
and unintended medical exposures: recipients, 90-day analysis), 123 n.os 5-8 (internal emergency plan: approval,
annual test, 10 days' notice, full test every three years), 126 (public reference levels in emergency exposure),
128 (emergency workers' dose criteria), 134 (public reference levels in existing exposure), 143 (default on the
remediation plan: 90 and 40 days), 147 and 148 (radon at workplaces), 150 n.º 3 (national radon plan deadline),
157-A (recognition of the radiation protection expert), 159 (radiation protection officer: 12 hours, 4 ECTS),
159-A (trainers: 30 % cap), 161 (medical physicist: five-year recognition), 162 (professional liability insurance),
165 (application of service entities: contents and 90 days), 166 (five-year recognition, renewal 90 days before),
167 (accreditation: which valências, two-year deadline, lapse), 174 (mandatory communications),
184 (environmental offences: the whole classification table, negligence, publicity, accessory sanctions),
184-A (simple offences: coima frame), 184-B (labour offences: classification).

## Modelling choices and readings
* Doses are natural numbers in microsievert (1 mSv = 1000 µSv). Limits of other articles (art. 67 for workers, the
  national radon reference level, the reference level for crews) are parameters.
* Dates use `Law.Date`. Where a period in years is counted in days (150 n.º 3, 167 n.º 4, and the
  term of 166 n.º 1 for the notice of n.º 2), it ends on the corresponding day, or on the last day
  of the month when there is none (DL 47344/1966 [anexo] art. 279 c), `Law.Prazos.addMonths`).
  `addYears` keeps month and day, and only serves to compare dates (88 n.º 1, 161 n.º 2, 166 n.º 1).
* General rule, art. 189 (vigor 1900-01-01): «Os prazos previstos no presente decreto-lei contam-se
  nos termos previstos no Código do Procedimento Administrativo.» By DL 4/2015 [anexo] art. 87, the
  day of the event is not counted (b)), the period is suspended on Saturdays, Sundays and holidays
  (c)) unless it has more than six months (d)), and an end on a day on which the service is closed
  moves to the next working day (f)).
* So the periods in days are counted by `cpaEnd C false` from the day of the trigger. The notices of
  123 n.º 7, 166 n.º 2 and 174 n.º 1 ("antecedência", "dias antes") count the same days, back from
  the event, whose day is not counted; the day of the notice can be one of them (`noticeGiven`).
  There is no transfer, nor in the 10 days of 174 n.º 3, given to correct a non-conformity and not
  to act before a service.
* The transfer also applies to the acts before a service with a period in years or a fixed last day:
  the plan of 150 n.º 3 (three years), the accreditation certificate of 167 n.º 4 (two years) and
  the report of 174 n.º 2 (31 January).
* The other times are not periods for an act before a service, so their end is not transferred and
  may be a Sunday or a holiday: the keeping of the medical file (88) and the validity of the
  recognitions (161 n.º 2, 166 n.º 1). The tests of 123 n.os 7 and 8 and the measurements of 147 are
  frequencies.
* Judgment facts ("todos os esforços razoáveis", "sempre que apropriado", "clinicamente significativa",
  "exceção" circumstances) are Bool inputs.
* Art. 88 n.º 1: the retention end is the later of the 75th birthday (or the day the worker would have turned 75) and
  40 years after the end of the exposing activity.
* Art. 93 n.º 1: "permanecem abaixo do nível de referência" is read as strictly below.
* Art. 105: "novos equipamentos" and the device duties are Bool facts of the equipment; the kinds are a record.
* Art. 123 n.º 7-8: years are calendar years; "testado anualmente" means some test in every year of the span; a full
  test in every window of three consecutive years. A full test is also a test for the annual rule.
* Art. 128 n.º 3: the 100 and 500 mSv ceilings are inclusive ("não deve ultrapassar", "não superior a"), the art. 67
  preference is strict ("abaixo"). The 500 mSv ceiling is for external radiation only.
* Art. 159 n.º 7 can be read (A) as an alternative route that replaces the 12-hour training of n.º 6 or (B) as only
  clarifying what "formação adequada" means, the 12 hours still being required. Both are defined
  (`dprTrainingReadingA`, `dprTrainingReadingB`) and `dpr_readings_differ` gives the case where they differ.
* Art. 159-A n.º 1 a): the 30 % is of all trainers, so with fewer than four trainers no non-qualified one is allowed.
* Art. 166/167: recognition lapses at the first of: five years, two years without accreditation (when the valência
  needs it), withdrawal. Accreditation counts when obtained by the end of the two-year period.
* Art. 184: each listed offence is stored with the article and the numbers it refers to (empty list = the whole
  article); an offence is classified by provision, ignoring distinctions of conduct inside one number (art. 95 n.º 1
  has "falta de monitorização" very serious and "não comunicação" light; art. 24 is grave for licensed holders and
  light for registered ones). `classes` therefore returns a list.
* Art. 184 n.º 6, publicity: the half-maximum condition is read as attached to the serious (grave) offences only
  (`publicityEligible`); `publicityBothReading` applies it to both and `publicity_readings_differ` shows the case.
* Art. 184-A n.º 2: "reduzidos para metade" halves both the minimum and the maximum.
* The amounts of CT art. 554 (184-B) and Lei 50/2006 art. 22 are outside this batch: only the classification is encoded.

## Findings
* `literal_publicity_vacuous` and `art184_n8_points_to_apreensao` (art. 184 n.os 6 and 8): n.º 6
  speaks of «infrações muito graves previstas no n.º 1, bem como de infrações graves previstas no
  n.º 2», but the very serious offences are listed in n.º 2 and the serious ones in n.º 3 (n.º 1
  only classifies: «estas classificam-se em leves, graves e muito graves»). n.º 8 speaks of
  «infrações muito graves e graves previstas no artigo anterior», but the previous article (art.
  183) is «Apreensão cautelar» and lists no offence. Both cross-references point to provisions that
  do not contain what they name; the table of n.os 2 and 3 of the same article is the one the words
  describe. The literal effect (no offence could be published) is not taken as the rule: it is the
  rejected reading.

## Left out
Art. 93 n.º 3-6 duties without a decidable condition beyond the flags used; art. 105 "nos termos a fixar"; art. 107
n.º 1 manner of the registry; art. 123 n.os 1-4; art. 128 n.os 1, 5; art. 134 n.os 2; art. 150 n.os 1, 2, 4 (content
list of the plan, "regularmente"); art. 157-A n.º 5; art. 159 n.os 1-5, 8; art. 159-A n.º 1 b)-f) and n.º 2; art. 161 n.os
1, 3, 4; art. 162 n.º 2; art. 174 n.º 4; art. 184 n.º 7.
-/

namespace Law.Acts.DL_108_2018.P003

open Law
open Law.Prazos (Cal cpaEnd roll addC pt addMonths)

/-- Add whole years to a date (29 February is not corrected). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DL 108/2018 [decreto] art. 189 (vigor 1900-01-01). At least `n` days of the CPA from the
notice, its day included if it is a working day, to the eve of `due`. -/
def noticeGiven (C : Cal) (notice : Date) (n : Nat) (due : Date) : Bool :=
  decide (addC C.biz (notice.toDays - 1) n < due.toDays)

/-! ## Art. 88: ficha médica -/

/-- Source: DL 108/2018 [decreto] art. 88 n.º 1 (vigor 2023-01-01). The medical file is kept until the worker's 75th
birthday (or the day it would have been) and never less than 40 years after the end of the exposing activity: the later of the two. -/
def retentionEnd (birth activityEnd : Date) : Date :=
  if addYears birth 75 ≤ addYears activityEnd 40 then addYears activityEnd 40 else addYears birth 75

/-- The file may be destroyed on `d` only after the retention end. -/
def mayDiscardFile (birth activityEnd d : Date) : Bool := decide (retentionEnd birth activityEnd < d)

theorem retention_ge_75 (b e : Date) : addYears b 75 ≤ retentionEnd b e := by
  unfold retentionEnd
  split
  · rename_i h; exact h
  · exact Nat.le_refl _

theorem retention_ge_40 (b e : Date) : addYears e 40 ≤ retentionEnd b e := by
  unfold retentionEnd
  split
  · exact Nat.le_refl _
  · rename_i h
    have h' : ¬ (addYears b 75).key ≤ (addYears e 40).key := h
    show (addYears e 40).key ≤ (addYears b 75).key
    omega

/-- A worker exposed until at least age 35 has the 40-year limb governing, so the 75-year rule never binds. -/
theorem retention_forty_governs (b e : Date) (h : addYears b 35 ≤ e) : retentionEnd b e = addYears e 40 := by
  have h' : (addYears b 35).key ≤ e.key := h
  have : addYears b 75 ≤ addYears e 40 := by
    show (addYears b 75).key ≤ (addYears e 40).key
    simp only [addYears, Date.key] at h' ⊢
    omega
  simp [retentionEnd, this]

/-- Source: DL 108/2018 [decreto] art. 88 n.º 2 (vigor 2023-01-01). The content the medical file must have. -/
structure FichaMedica where
  riskAssessmentCriteriaProceduresResults : Bool
  exposedWorkersIdentifiedWithNatureAgentDegree : Bool
  healthSurveillanceResultsPerPost : Bool
  accidentAndIncidentRecords : Bool
  responsibleDoctorIdentified : Bool
  doseRecordsOfArt75 : Bool

/-- Source: DL 108/2018 [decreto] art. 88 n.º 2 (vigor 2023-01-01). The file is complete only if every listed element is present. -/
def FichaMedica.complete (f : FichaMedica) : Bool :=
  f.riskAssessmentCriteriaProceduresResults && f.exposedWorkersIdentifiedWithNatureAgentDegree &&
  f.healthSurveillanceResultsPerPost && f.accidentAndIncidentRecords && f.responsibleDoctorIdentified &&
  f.doseRecordsOfArt75

/-! ## Art. 93: air crew -/

/-- Source: DL 108/2018 [decreto] art. 93 n.º 1 (vigor 1900-01-01). Crew doses must stay below the reference level (strictly). -/
def crewDoseBelowReference (dose reference : Nat) : Bool := decide (dose < reference)

/-- Source: DL 108/2018 [decreto] art. 93 n.º 2 (vigor 1900-01-01). If despite all reasonable efforts the dose stays at or above
the reference level, the occupational-exposure requirements apply. -/
def occupationalRegimeApplies (allReasonableEffortsMade : Bool) (dose reference : Nat) : Bool :=
  allReasonableEffortsMade && decide (reference ≤ dose)

/-- Source: DL 108/2018 [decreto] art. 93 n.º 7 (vigor 1900-01-01). After the pregnancy is declared, the additional dose to the
embryo or foetus must not exceed 1 mSv per year of gestation (µSv). -/
def pregnancyConditionsOk (declared : Bool) (additionalFoetalDoseMicroSv : Nat) : Bool :=
  !declared || decide (additionalFoetalDoseMicroSv ≤ 1000)

/-- Source: DL 108/2018 [decreto] art. 93 n.º 5-6 (vigor 1900-01-01). The crew member must notify the pregnancy at once
(delay in days is 0). -/
def pregnancyNotifiedImmediately (delayDays : Nat) : Bool := decide (delayDays = 0)

/-- Exactly one of the two outcomes for a dose with all efforts made: below reference (n.º 1 met) or the occupational regime. -/
theorem crew_dose_dichotomy (dose ref : Nat) :
    (crewDoseBelowReference dose ref = true) ≠ (occupationalRegimeApplies true dose ref = true) := by
  simp [crewDoseBelowReference, occupationalRegimeApplies]; omega

/-! ## Art. 105: equipment -/

/-- Facts about a piece of medical radiological equipment. -/
structure Equipment where
  isFluoroscopy : Bool
  hasAutoDoseRateControl : Bool
  hasImageIntensifierOrEquivalent : Bool
  isExternalBeamRadiotherapy : Bool
  nominalEnergyKeV : Nat
  hasParameterVerificationDevice : Bool
  isInterventional : Bool
  isCT : Bool
  isNew : Bool
  isPlanningGuidanceVerification : Bool
  isMedicalRadiodiagnosis : Bool
  informsPersonResponsibleOfRadiationQuantity : Bool
  informsParametersAtEndOfProcedure : Bool
  transfersInfoToExamReport : Bool
  hasPatientDoseParametersDevice : Bool
  canTransferToReportWhereAppropriate : Bool
  transferAppropriate : Bool

/-- Source: DL 108/2018 [decreto] art. 105 n.º 1 (vigor 1900-01-01). Fluoroscopy equipment is prohibited unless it has both the automatic dose-rate control and an image intensifier (or equivalent). -/
def art105n1 (e : Equipment) : Bool :=
  !e.isFluoroscopy || (e.hasAutoDoseRateControl && e.hasImageIntensifierOrEquivalent)

/-- Source: DL 108/2018 [decreto] art. 105 n.º 2 (vigor 1900-01-01). External-beam radiotherapy equipment above 1 MeV (strictly) needs a verification device for the main therapeutic parameters. -/
def art105n2 (e : Equipment) : Bool :=
  !(e.isExternalBeamRadiotherapy && decide (1000 < e.nominalEnergyKeV)) || e.hasParameterVerificationDevice

/-- Source: DL 108/2018 [decreto] art. 105 n.º 3 (vigor 1900-01-01). All interventional radiology equipment must inform of the radiation quantity produced. -/
def art105n3 (e : Equipment) : Bool := !e.isInterventional || e.informsPersonResponsibleOfRadiationQuantity

/-- Source: DL 108/2018 [decreto] art. 105 n.º 4 (vigor 1900-01-01). Interventional and CT equipment, and all new planning/guidance/verification equipment, must report the parameters for patient dose at the end of each procedure. -/
def art105n4 (e : Equipment) : Bool :=
  !(e.isInterventional || e.isCT || (e.isNew && e.isPlanningGuidanceVerification)) || e.informsParametersAtEndOfProcedure

/-- Source: DL 108/2018 [decreto] art. 105 n.º 5 (vigor 1900-01-01). Interventional and CT equipment must transfer that information to the exam report. -/
def art105n5 (e : Equipment) : Bool := !(e.isInterventional || e.isCT) || e.transfersInfoToExamReport

/-- Source: DL 108/2018 [decreto] art. 105 n.º 6 (vigor 1900-01-01). New medical radiodiagnosis equipment needs a device informing of the patient-dose parameters (a) and, where appropriate, the ability to transfer them to the report (b). -/
def art105n6 (e : Equipment) : Bool :=
  !(e.isNew && e.isMedicalRadiodiagnosis) ||
    (e.hasPatientDoseParametersDevice && (!e.transferAppropriate || e.canTransferToReportWhereAppropriate))

/-- Source: DL 108/2018 [decreto] art. 105 n.º 1-6 (vigor 1900-01-01). The equipment may be used only if every paragraph is met. -/
def mayUseEquipment (e : Equipment) : Bool :=
  art105n1 e && art105n2 e && art105n3 e && art105n4 e && art105n5 e && art105n6 e

/-- Exactly 1 MeV is not "superior a 1 MeV": the radiotherapy device duty starts above 1000 keV. -/
theorem radiotherapy_exactly_1MeV_exempt (e : Equipment) (h1 : e.isExternalBeamRadiotherapy = true)
    (h2 : e.nominalEnergyKeV = 1000) : art105n2 e = true := by
  simp [art105n2, h1, h2]

/-- A CT scanner needs the end-of-procedure information and the transfer to the report, but n.º 3 (quantity during the
procedure) is imposed on interventional radiology only. -/
theorem ct_not_under_n3 (e : Equipment) (h : e.isInterventional = false) : art105n3 e = true := by
  simp [art105n3, h]

/-! ## Art. 107: accidental exposures -/

inductive Recipient | prescribingDoctor | personPerformingExposure | patientOrRepresentative
  deriving DecidableEq, Repr

/-- Source: DL 108/2018 [decreto] art. 107 n.º 1 (vigor 1900-01-01). Who must be told of the event and the analysis: only if clinically significant, the prescriber, the person performing the exposure and the patient or representative. -/
def mustInform (clinicallySignificant : Bool) : List Recipient :=
  if clinicallySignificant then [.prescribingDoctor, .personPerformingExposure, .patientOrRepresentative] else []

/-- Source: DL 108/2018 [decreto] art. 107 n.º 2 (vigor 1900-01-01). The event is communicated to the authority at once (delay 0 days). -/
def eventCommunicatedInTime (delayDays : Nat) : Bool := decide (delayDays = 0)

/-- Source: DL 108/2018 [decreto] art. 107 n.º 3 and art. 189 (vigor 1900-01-01). Analysis and
corrective measures must be concluded and communicated to the authority within 90 days of detection.
-/
def analysisDeadline (C : Cal) (detection : Date) : Nat := cpaEnd C false detection.toDays 90

/-- Source: DL 108/2018 [decreto] art. 107 n.º 3 and art. 189 (vigor 1900-01-01). Compliance:
communication from the detection to the last day. -/
def analysisInTime (C : Cal) (detection communication : Date) : Bool :=
  decide (detection.toDays ≤ communication.toDays) &&
    decide (communication.toDays ≤ analysisDeadline C detection)

theorem not_significant_nobody_informed : mustInform false = [] := rfl

/-! ## Art. 123: internal emergency plan -/

/-- Source: DL 108/2018 [decreto] art. 123 n.º 5 (vigor 2024-01-01). For a licensed practice the internal emergency plan must be approved by the authority, and approval is a prior condition for licensing. -/
def mayLicense (licensedPractice planApproved : Bool) : Bool := !licensedPractice || planApproved

/-- Source: DL 108/2018 [decreto] art. 123 n.º 6 (vigor 2024-01-01). The approved plan is sent to the ANPC when the authority identified a risk of exposure or contamination beyond the installation perimeter. -/
def sendToANPC (riskBeyondPerimeter : Bool) : Bool := riskBeyondPerimeter

/-- Source: DL 108/2018 [decreto] art. 123 n.º 7 (vigor 2024-01-01). The plan is tested every year of the span (partially at least). A full test also counts. -/
def annualTestsOk (tested full : Nat → Bool) (first last : Nat) : Bool :=
  (List.range (last + 1 - first)).all fun i => tested (first + i) || full (first + i)

/-- Source: DL 108/2018 [decreto] art. 123 n.º 8 (vigor 2024-01-01). A full test at least once in every window of three consecutive years within the span. -/
def triennialFullTestOk (full : Nat → Bool) (first last : Nat) : Bool :=
  (List.range (last + 1 - first)).all fun i =>
    first + i + 2 > last || full (first + i) || full (first + i + 1) || full (first + i + 2)

/-- Source: DL 108/2018 [decreto] art. 123 n.º 7 (vigor 2024-01-01) and art. 189 (vigor 1900-01-01).
The authority (and, if an external plan is approved, the territorial civil protection authority and
ANPC) must be notified 10 days before the test. -/
def testNoticeOk (C : Cal) (notified testDate : Date) : Bool := noticeGiven C notified 10 testDate

/-- Source: DL 108/2018 [decreto] art. 123 n.º 7 (vigor 2024-01-01). Recipients of the notice. -/
def noticeRecipients (externalPlanApproved : Bool) : Nat := if externalPlanApproved then 3 else 1

/-- Annual partial tests alone never satisfy n.º 8: with a test but no full test in a three-year span the rule fails. -/
theorem partial_tests_not_enough :
    annualTestsOk (fun _ => true) (fun _ => false) 2024 2026 = true ∧
    triennialFullTestOk (fun _ => false) 2024 2026 = false := by decide

/-- For a test on Monday 17 March 2025, a notice on Monday 3 March is in time (10 working days); on
the 4th it is not, although 13 calendar days are left. -/
theorem notice_boundary :
    testNoticeOk pt ⟨2025, 3, 3⟩ ⟨2025, 3, 17⟩ = true ∧
      testNoticeOk pt ⟨2025, 3, 4⟩ ⟨2025, 3, 17⟩ = false := by decide +kernel

/-- A notice on Sunday, 27 April 2025, is not in time for a test on Monday, 12 May: 1 May is a
holiday, and only nine working days come before the test. It is in time for the 13th. -/
theorem aviso_ao_domingo :
    testNoticeOk pt ⟨2025, 4, 27⟩ ⟨2025, 5, 12⟩ = false ∧
      testNoticeOk pt ⟨2025, 4, 27⟩ ⟨2025, 5, 13⟩ = true := by decide +kernel

/-! ## Art. 126 and 134: reference levels for the public -/

inductive PublicInfo | general | specific | individualAssessment
  deriving DecidableEq, Repr

/-- Source: DL 108/2018 [decreto] art. 126 n.º 1 (vigor 1900-01-01). In emergency exposure the public reference level is fixed below 100 mSv (µSv, strict). -/
def emergencyPublicLevelValid (levelMicroSv : Nat) : Bool := decide (levelMicroSv < 100000)

/-- Source: DL 108/2018 [decreto] art. 126 n.º 2 (vigor 1900-01-01). Information owed to the public by annual dose band: up to 1 mSv general; above 1 up to 20 mSv specific; above 20 up to 100 mSv individual assessment and specific risk information. Above 100 mSv no band. -/
def emergencyInfo (annualMicroSv : Nat) : Option PublicInfo :=
  if annualMicroSv ≤ 1000 then some .general
  else if annualMicroSv ≤ 20000 then some .specific
  else if annualMicroSv ≤ 100000 then some .individualAssessment
  else none

/-- Source: DL 108/2018 [decreto] art. 134 n.º 1 (vigor 1900-01-01). In existing exposure the public reference level is fixed below 10 mSv per year for the representative person (strict). -/
def existingPublicLevelValid (levelMicroSv : Nat) : Bool := decide (levelMicroSv < 10000)

/-- Source: DL 108/2018 [decreto] art. 134 n.º 3-4 (vigor 1900-01-01). Information by band in existing exposure: up to 1 mSv general; above 1 up to 10 mSv specific; above 10 mSv no band. -/
def existingInfo (annualMicroSv : Nat) : Option PublicInfo :=
  if annualMicroSv ≤ 1000 then some .general
  else if annualMicroSv ≤ 10000 then some .specific
  else none

/-- The bands of art. 126 cover every dose up to 100 mSv exactly once and nothing above. -/
theorem emergencyInfo_total (d : Nat) : (emergencyInfo d).isSome = true ↔ d ≤ 100000 := by
  by_cases h1 : d ≤ 1000 <;> by_cases h2 : d ≤ 20000 <;> by_cases h3 : d ≤ 100000 <;>
    simp [emergencyInfo, h1, h2, h3] <;> omega

theorem existingInfo_total (d : Nat) : (existingInfo d).isSome = true ↔ d ≤ 10000 := by
  by_cases h1 : d ≤ 1000 <;> by_cases h2 : d ≤ 10000 <;> simp [existingInfo, h1, h2] <;> omega

/-- Cliff at 1 mSv: exactly 1 mSv gets general information, one µSv more gets specific information (both articles). -/
theorem info_cliff_1mSv :
    emergencyInfo 1000 = some .general ∧ emergencyInfo 1001 = some .specific ∧
    existingInfo 1000 = some .general ∧ existingInfo 1001 = some .specific := by decide

/-- The two regimes agree up to 10 mSv and differ only above it, where emergency still has a band and existing none. -/
theorem info_regimes_agree_to_10mSv (d : Nat) (h : d ≤ 10000) : emergencyInfo d = existingInfo d := by
  by_cases h1 : d ≤ 1000
  · simp [emergencyInfo, existingInfo, h1]
  · have h2 : d ≤ 20000 := by omega
    simp [emergencyInfo, existingInfo, h1, h2, h]

/-! ## Art. 128: emergency workers -/

/-- Source: DL 108/2018 [decreto] art. 128 n.º 2-3 (vigor 1900-01-01). Dose acceptable for an emergency worker: preferably below the art. 67 limit; else at most 100 mSv; in exceptional circumstances (saving lives, preventing serious effects or catastrophes) external effective dose up to 500 mSv. -/
def emergencyDoseAllowed (art67LimitMicroSv : Nat) (limitFeasible exceptional : Bool) (doseMicroSv : Nat) : Bool :=
  if limitFeasible then decide (doseMicroSv < art67LimitMicroSv)
  else decide (doseMicroSv ≤ 100000) || (exceptional && decide (doseMicroSv ≤ 500000))

/-- Source: DL 108/2018 [decreto] art. 128 n.º 4 (vigor 1900-01-01). Workers who may exceed 100 mSv must have been clearly informed of the risks and protective measures beforehand and must act voluntarily. -/
def mayAssignAbove100 (mayExceed100 informed voluntary : Bool) : Bool := !mayExceed100 || (informed && voluntary)

theorem emergency_never_above_500 (lim : Nat) (f e : Bool) (d : Nat) (h : 500000 < d) (hl : f = false) :
    emergencyDoseAllowed lim f e d = false := by
  subst hl; simp [emergencyDoseAllowed]; omega

/-- Above 100 mSv a dose is allowed (when the limit is not feasible) only in exceptional circumstances. -/
theorem above100_needs_exception (lim : Nat) (d : Nat) (h : 100000 < d) :
    emergencyDoseAllowed lim false false d = false := by
  simp [emergencyDoseAllowed]; omega

/-- If the limit is feasible, any dose at or above it is refused, even below 100 mSv. -/
theorem feasible_limit_binds (lim d : Nat) (e : Bool) (h : lim ≤ d) : emergencyDoseAllowed lim true e d = false := by
  simp [emergencyDoseAllowed]; omega

/-! ## Art. 143: default on the remediation plan -/

/-- Source: DL 108/2018 [decreto] art. 143 n.º 1 and art. 189 (vigor 1900-01-01). The State may take
the entity's place if the remediation plan has not been presented within 90 days of notification. -/
def mayTakeOverNoPlan (C : Cal) (notified today : Date) (planPresented : Bool) : Bool :=
  !planPresented && decide (cpaEnd C false notified.toDays 90 < today.toDays)

/-- Source: DL 108/2018 [decreto] art. 143 n.º 2 (vigor 1900-01-01). The State may also take over if the plan is not concluded in the time foreseen. -/
def mayTakeOverNotConcluded (plannedEnd today : Date) (concluded : Bool) : Bool :=
  !concluded && decide (plannedEnd < today)

/-- Source: DL 108/2018 [decreto] art. 143 n.º 3-4 and art. 189 (vigor 1900-01-01). The entity
reimburses the State on notification; unpaid after 40 days, collection proceeds by tax execution. -/
def mayCollectCoercively (C : Cal) (notified today : Date) (paid : Bool) : Bool :=
  !paid && decide (cpaEnd C false notified.toDays 40 < today.toDays)

/-- For want of a plan, the State can never take over in the first 124 calendar days after the
notification: 90 days of the CPA always take in at least 34 days of weekends. -/
theorem no_takeover_in_first_124_days (C : Cal) (n t : Date) (p : Bool)
    (h : t.toDays ≤ n.toDays + 124) : mayTakeOverNoPlan C n t p = false := by
  have := Law.Prazos.cpa_weekend_floor C n.toDays 90 (by decide)
  have h' : ¬ cpaEnd C false n.toDays 90 < t.toDays := by omega
  simp [mayTakeOverNoPlan, h']

/-! ## Art. 147 and 148: radon at workplaces -/

/-- Source: DL 108/2018 [decreto] art. 147 n.º 1 (vigor 1900-01-01). Employers must measure radon where the place is in an identified zone at ground or basement level (taking the plan's parameters into account) or is of a type identified in the plan. -/
def radonMeasurementRequired (inIdentifiedZone groundOrBasement planParametersMet specificTypeInPlan : Bool) : Bool :=
  (inIdentifiedZone && groundOrBasement && planParametersMet) || specificTypeInPlan

/-- Source: DL 108/2018 [decreto] art. 147 n.º 1 (vigor 1900-01-01). Measurements at intervals of at most 12 months. -/
def radonIntervalOk (monthsBetween : Nat) : Bool := decide (monthsBetween ≤ 12)

/-- Source: DL 108/2018 [decreto] art. 147 n.º 2 (vigor 1900-01-01). If the annual mean concentration still exceeds the national reference level despite optimisation, the planned-exposure provisions apply. -/
def plannedRegimeByRadonLevel (optimisationApplied : Bool) (annualMeanBqM3 nationalLevelBqM3 : Nat) : Bool :=
  optimisationApplied && decide (nationalLevelBqM3 < annualMeanBqM3)

/-- Source: DL 108/2018 [decreto] art. 148 n.º 1 (vigor 1900-01-01). Workplaces of art. 147 n.º 2 are managed as planned exposure when the worker dose may exceed 6 mSv/year, or the radon exposure may exceed the corresponding integrated value. -/
def managedAsPlanned (art147n2Place : Bool) (doseMicroSv : Nat) (radonExposureAboveValue : Bool) : Bool :=
  art147n2Place && (decide (6000 < doseMicroSv) || radonExposureAboveValue)

/-- Source: DL 108/2018 [decreto] art. 148 n.º 2 (vigor 1900-01-01). For the same places, with dose at most 6 mSv/year or radon exposure below the corresponding value, the authority requires exposures to be kept under observation. -/
def keptUnderObservation (art147n2Place : Bool) (doseMicroSv : Nat) (radonExposureBelowValue : Bool) : Bool :=
  art147n2Place && (decide (doseMicroSv ≤ 6000) || radonExposureBelowValue)

/-- Reading note, not a finding: if dose and radon exposure are treated as two independent measurements, they can put the
same place in both n.º 1 and n.º 2 (dose above 6 mSv but radon exposure below the value). The text calls the radon value
"correspondente" to 6 mSv, so the two are meant to move together and the overlap does not arise. -/
theorem n1_n2_overlap_if_independent :
    managedAsPlanned true 7000 false = true ∧
    keptUnderObservation true 7000 true = true := by decide

/-- Dose exactly 6 mSv is not "superior": the planned regime does not start at 6000 µSv, observation applies. -/
theorem six_mSv_boundary :
    managedAsPlanned true 6000 false = false ∧ keptUnderObservation true 6000 false = true := by decide

/-! ## Art. 150 n.º 3: national radon plan -/

/-- Source: DL 108/2018 [decreto] art. 150 n.º 3 and art. 189 (vigor 1900-01-01). The national radon
plan must be presented within three years of the decree-law's entry into force (a parameter: the
date is not in these articles); an end on a closed day moves to the next working day. -/
def radonPlanDeadline (C : Cal) (entryIntoForce : Date) : Nat :=
  roll C.opn (addMonths entryIntoForce 36).toDays

/-- From 29 February 2020 the three years end on Tuesday, 28 February 2023. -/
example : radonPlanDeadline pt ⟨2020, 2, 29⟩ = Date.toDays ⟨2023, 2, 28⟩ := by
  decide +kernel

/-- Source: DL 108/2018 [decreto] art. 150 n.º 3 and art. 189 (vigor 1900-01-01). Compliance with
the three-year deadline.

«no prazo de três anos após a entrada em vigor» has two readings. Here the plan is presented after
the entry into force, because the duty only exists from then on. In the other, the period only fixes
the end, and a plan presented before also complies. -/
def radonPlanOnTime (C : Cal) (entryIntoForce presented : Date) : Bool :=
  decide (entryIntoForce.toDays ≤ presented.toDays) &&
    decide (presented.toDays ≤ radonPlanDeadline C entryIntoForce)

/-! ## Art. 157-A, 159, 159-A, 161, 162: experts and officers -/

inductive ExpertCategory | withoutMedicalExposure | withMedicalExposure
  deriving DecidableEq, Repr

/-- Qualifications of a candidate expert. -/
structure ExpertCandidate where
  eqfLevel : Nat
  inPhysicsEngineeringMathsOrExactScienceWithStrongPhysicsMaths : Bool
  ects : Nat
  experienceMonths : Nat

/-- Source: DL 108/2018 [decreto] art. 157-A n.º 2 (vigor 2024-01-01). Recognition requires a degree of EQF level 6 or above in the listed areas with at least 60 ECTS, and at least three years (36 months) of professional experience in radiation protection. -/
def meetsRequirements (c : ExpertCandidate) : Bool :=
  decide (6 ≤ c.eqfLevel) && c.inPhysicsEngineeringMathsOrExactScienceWithStrongPhysicsMaths &&
  decide (60 ≤ c.ects) && decide (36 ≤ c.experienceMonths)

/-- Source: DL 108/2018 [decreto] art. 157-A n.º 1-3 (vigor 2024-01-01). A candidate may be recognised (by the authority, which is a Bool decision) in a category only if the requirements are met. -/
def mayBeRecognised (c : ExpertCandidate) (authorityRecognises : Bool) : Bool := authorityRecognises && meetsRequirements c

/-- Source: DL 108/2018 [decreto] art. 161 n.º 2 (vigor 2024-01-01). The recognition of a medical physicist is valid for five years: `d` is inside if before the fifth anniversary. -/
def mpRecognitionValid (recognitionDate d : Date) : Bool := decide (recognitionDate ≤ d ∧ d < addYears recognitionDate 5)

/-- Source: DL 108/2018 [decreto] art. 157-A n.º 4 (vigor 2024-01-01). A medical physicist recognised by ACSS is automatically recognised as expert in the category with medical exposure for as long as the physicist recognition lasts. -/
def autoRecognisedMedicalExposure (mpRecognitionDate d : Date) : Bool := mpRecognitionValid mpRecognitionDate d

theorem auto_recognition_lapses_with_mp (r d : Date) (h : addYears r 5 ≤ d) : autoRecognisedMedicalExposure r d = false := by
  simp only [autoRecognisedMedicalExposure, mpRecognitionValid, decide_eq_false_iff_not]
  intro ⟨_, h2⟩; exact absurd h2 (Nat.not_lt.mpr h)

/-- Source: DL 108/2018 [decreto] art. 159 n.º 6 (vigor 2024-01-01). Reading B: the radiation protection officer needs at least 12 hours of training in the adequate area. -/
def dprTrainingReadingB (hours : Nat) (areaAdequate : Bool) : Bool := decide (12 ≤ hours) && areaAdequate

/-- Source: DL 108/2018 [decreto] art. 159 n.º 7 (vigor 2024-01-01). Academic training counts as adequate when a higher-education plan in the listed health areas has at least one radiation protection course unit of at least 4 ECTS in the respective area and meets art. 103 (Bool). -/
def academicTrainingAdequate (ectsInRadiationProtection : Nat) (areaMatches meetsArt103 : Bool) : Bool :=
  decide (4 ≤ ectsInRadiationProtection) && areaMatches && meetsArt103

/-- Source: DL 108/2018 [decreto] art. 159 n.º 6-7 (vigor 2024-01-01). Reading A: the academic route of n.º 7 replaces the 12 hours of n.º 6. -/
def dprTrainingReadingA (hours : Nat) (areaAdequate : Bool) (ects : Nat) (areaMatches meetsArt103 : Bool) : Bool :=
  dprTrainingReadingB hours areaAdequate || academicTrainingAdequate ects areaMatches meetsArt103

/-- The two readings differ for someone with a qualifying degree and no course hours. -/
theorem dpr_readings_differ :
    dprTrainingReadingA 0 true 4 true true = true ∧ dprTrainingReadingB 0 true = false := by decide

/-- Source: DL 108/2018 [decreto] art. 159 n.º 2-3 (vigor 2024-01-01). Workers' employers designate their own officer for external workers; the officer answers to the holder. Here: external workers need a designation by the employer. -/
def externalWorkerOfficerOk (isExternalWorker employerDesignated : Bool) : Bool := !isExternalWorker || employerDesignated

/-- Source: DL 108/2018 [decreto] art. 159-A n.º 1 a) (vigor 2024-01-01). Trainers without the base training of radiation protection experts may not exceed 30 % of all trainers. -/
def trainersCompositionOk (totalTrainers othersWithoutBaseTraining : Nat) : Bool :=
  decide (othersWithoutBaseTraining ≤ totalTrainers ∧ othersWithoutBaseTraining * 100 ≤ 30 * totalTrainers)

/-- With fewer than four trainers, no outsider is allowed (30 % of 3 is 0.9). -/
theorem few_trainers_no_outsiders (n : Nat) (h : n < 4) : trainersCompositionOk n 1 = false := by
  simp only [trainersCompositionOk, decide_eq_false_iff_not]; omega

theorem four_trainers_one_outsider : trainersCompositionOk 4 1 = true ∧ trainersCompositionOk 4 2 = false := by decide

/-- Source: DL 108/2018 [decreto] art. 162 n.º 1-3 (vigor 1900-01-01). A medical physicist must hold professional liability insurance unless already covered by the health unit's policy. -/
def insuranceRequired (coveredByUnitPolicy : Bool) : Bool := !coveredByUnitPolicy

/-- Source: DL 108/2018 [decreto] art. 162 n.º 4 and art. 189 (vigor 1900-01-01). The policy number
must be communicated within 30 days of the recognition.

«no prazo de 30 dias após o reconhecimento» has two readings. Here the recognition only fixes the
end, and an earlier communication complies: the policy can exist before the recognition, and the
authority already has its number. In the other, «após» leaves out what is communicated before.
`Law.Acts.DL_69_2011.P001.foreignDocumentsOk` takes the other one, because there the 30 days run
from a request, and the documents delivered are the answer to it. -/
def policyCommunicatedInTime (C : Cal) (recognition communicated : Date) : Bool :=
  decide (communicated.toDays ≤ cpaEnd C false recognition.toDays 30)

/-! ## Art. 165 to 167, 174: service entities -/

/-- Facts of an application for recognition of a service entity. -/
structure Application where
  activities : Bool
  priorAccreditationIndicated : Bool
  priorActivitiesIndicated : Bool
  facilitiesEquipment : Bool
  radiologicalProtectionProcedures : Bool
  fees : Bool
  declarationToComply : Bool
  testProtocols : Bool
  dgertCertificate : Bool
  iefpPedagogicalCertificate : Bool

/-- Source: DL 108/2018 [decreto] art. 165 n.º 1 (vigor 1900-01-01). The application must contain all items a) to j); b) and c) only where applicable, i) and j) only when the training valência (d of art. 163 n.º 2) is requested. -/
def applicationComplete (a : Application) (priorAccreditationApplicable priorActivitiesApplicable trainingRequested : Bool) : Bool :=
  a.activities && (!priorAccreditationApplicable || a.priorAccreditationIndicated) &&
  (!priorActivitiesApplicable || a.priorActivitiesIndicated) && a.facilitiesEquipment &&
  a.radiologicalProtectionProcedures && a.fees && a.declarationToComply && a.testProtocols &&
  (!trainingRequested || (a.dgertCertificate && a.iefpPedagogicalCertificate))

/-- Source: DL 108/2018 [decreto] art. 165 n.º 3 and art. 189 (vigor 1900-01-01). The authority
decides from the request to at most 90 days after it. The text does not say what happens if it does
not. -/
def decisionInTime (C : Cal) (request decision : Date) : Bool :=
  decide (request.toDays ≤ decision.toDays) &&
    decide (decision.toDays ≤ cpaEnd C false request.toDays 90)

/-- Source: DL 108/2018 [decreto] art. 166 n.º 1 (vigor 1900-01-01). Recognition lasts five years, renewable for equal periods: the term is the fifth anniversary. -/
def recognitionTerm (recognition : Date) : Date := addYears recognition 5

/-- Source: DL 108/2018 [decreto] art. 166 n.º 2 and art. 189 (vigor 1900-01-01). Renewal must be
requested at least 90 days before the end of the term.

Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01). A `term` on a day that does not exist
(`recognitionTerm` of a 29 February) is the last day of that month before counting back. -/
def renewalRequestInTime (C : Cal) (request term : Date) : Bool :=
  noticeGiven C request 90 (addMonths term 0)

/-- Recognised on 29 February 2024, the term is 28 February 2029: the last day for the renewal
request is 18 October 2028. -/
example : [18, 19].map (fun d =>
    renewalRequestInTime pt ⟨2028, 10, d⟩ (recognitionTerm ⟨2024, 2, 29⟩)) = [true, false] := by
  decide +kernel

/-- Valências of art. 163 n.º 2, named by letter. -/
inductive Valencia | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: DL 108/2018 [decreto] art. 167 n.º 1-2 (vigor 1900-01-01). Valências a) and e) need ISO/IEC 17020 accreditation, c) ISO/IEC 17025; b) and d) are not accredited. -/
def needsAccreditation : Valencia → Bool
  | .a | .e | .c => true
  | .b | .d => false

/-- Source: DL 108/2018 [decreto] art. 167 n.º 4-5 and art. 189 (vigor 1900-01-01). Two years from
the recognition to present accreditation to the authority; without it by then the recognition
lapses. An end on a closed day moves to the next working day. -/
def accreditationDeadline (C : Cal) (recognition : Date) : Nat :=
  roll C.opn (addMonths recognition 24).toDays

/-- From 29 February 2020 the two years end on Monday, 28 February 2022. -/
example : accreditationDeadline pt ⟨2020, 2, 29⟩ = Date.toDays ⟨2022, 2, 28⟩ := by
  decide +kernel

/-- Source: DL 108/2018 [decreto] art. 166 n.º 3; DL 108/2018 [decreto] art. 167 n.º 5;
DL 108/2018 [decreto] art. 189 (vigor 1900-01-01). Whether the recognition for a valência is in
force on `today`: not withdrawn, inside the five-year term, and (if accreditation is needed)
accredited by the end of the two-year period.

An accreditation from before the recognition counts: art. 167 n.º 5 has the recognition lapse only
«sem que a entidade se encontre acreditada». -/
def recognitionInForce (C : Cal) (v : Valencia) (recognition today : Date) (withdrawn : Bool)
    (accreditedOn : Option Date) : Bool :=
  !withdrawn && decide (today < recognitionTerm recognition) &&
  (!needsAccreditation v ||
    match accreditedOn with
    | some d => decide (d.toDays ≤ accreditationDeadline C recognition)
    | none => decide (today.toDays ≤ accreditationDeadline C recognition))

/-- For an accredited valência, the effective validity is the two-year deadline when accreditation
never arrives: the five-year term is never reached. -/
theorem unaccredited_lapses_before_term (C : Cal) (r today : Date) (v : Valencia)
    (hv : needsAccreditation v = true) (h : accreditationDeadline C r < today.toDays) :
    recognitionInForce C v r today false none = false := by
  simp [recognitionInForce, hv, h]

theorem not_accredited_valencias_unaffected (C : Cal) (r today : Date) :
    recognitionInForce C .b r today false none = decide (today < recognitionTerm r) := by
  simp [recognitionInForce, needsAccreditation]

/-- Source: DL 108/2018 [decreto] art. 174 n.º 1 and art. 189 (vigor 1900-01-01). An entity that
ceases activity communicates it at least 60 days before the planned cessation date. -/
def cessationNoticeOk (C : Cal) (communicated plannedCessation : Date) : Bool :=
  noticeGiven C communicated 60 plannedCessation

/-- Source: DL 108/2018 [decreto] art. 174 n.º 2 and art. 189 (vigor 1900-01-01). The activity
report is due by 31 January of each year, or the next working day if the authority's service is
closed then (read as the report for the previous year, listing all installations served). -/
def annualReportDeadline (C : Cal) (year : Nat) : Nat := roll C.opn (Date.toDays ⟨year, 1, 31⟩)

/-- Source: DL 108/2018 [decreto] art. 174 n.º 2 and art. 189 (vigor 1900-01-01). Compliance with
the 31 January deadline. -/
def annualReportInTime (C : Cal) (year : Nat) (sent : Date) : Bool :=
  decide (sent.toDays ≤ annualReportDeadline C year)

/-- Source: DL 108/2018 [decreto] art. 174 n.º 3 and art. 189 (vigor 1900-01-01). A copy of a
verification or quality-control report must go to the authority when its non-conformities are not
corrected within 10 days of notification. -/
def mustSendCopy (C : Cal) (notified today : Date) (nonConformitiesCorrected : Bool) : Bool :=
  !nonConformitiesCorrected && decide (addC C.biz notified.toDays 10 < today.toDays)

/-! ## Art. 184, 184-A, 184-B: offences -/

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- One offence item: letter, paragraph of the article where it is listed, gravity, the provision violated
(`nums = []` means the whole article). -/
structure Item where
  letter : String
  para : Nat
  cls : Gravity
  art : Nat
  nums : List Nat

def Item.matches (i : Item) (art num : Nat) : Bool := i.art == art && (i.nums.isEmpty || i.nums.contains num)

/-- Classes under which a violation of article `art`, number `num`, is listed in the table. -/
def classes (tbl : List Item) (art num : Nat) : List Gravity := (tbl.filter (·.matches art num)).map (·.cls)

private def mp (l : String) (a : Nat) (n : List Nat) : Item := ⟨l, 2, .muitoGrave, a, n⟩
private def gr (l : String) (a : Nat) (n : List Nat) : Item := ⟨l, 3, .grave, a, n⟩
private def lv (l : String) (a : Nat) (n : List Nat) : Item := ⟨l, 4, .leve, a, n⟩

/-- Source: DL 108/2018 [decreto] art. 184 n.º 2 (vigor 2024-01-01). Very serious environmental offences (alíneas f, g, h, i, j, k, m, n, o, p, q, r, t, u, w, y revoked). -/
def veryGrave : List Item :=
  [mp "a" 9 [1], mp "b" 9 [2], mp "c" 9 [3], mp "d" 17 [1], mp "e" 17 [2], mp "l" 28 [4], mp "s" 57 [3],
   mp "v" 57 [1], mp "x" 95 [1], mp "z" 95 [2]]

/-- Source: DL 108/2018 [decreto] art. 184 n.º 3 (vigor 2024-01-01). Serious environmental offences (alíneas d, e, f, g, i, k, l, m, r, s, v-ac revoked). -/
def serious : List Item :=
  [gr "a" 10 [2], gr "b" 18 [1], gr "c" 19 [1], gr "h" 19 [4], gr "j" 22 [4], gr "n" 24 [], gr "o" 28 [1],
   gr "p" 44 [1, 2], gr "q" 49 [1], gr "t" 51 [], gr "u" 61 [1], gr "ad" 65 [2, 3],
   gr "ae" 79 [1, 5, 6, 7, 8, 9], gr "af" 80 [], gr "ag" 82 [], gr "ah" 83 [1, 2, 4], gr "ai" 87 [],
   gr "aj" 90 [1, 2, 3], gr "ak" 91 [1, 2], gr "al" 95 [2]]

/-- Source: DL 108/2018 [decreto] art. 184 n.º 4 (vigor 2024-01-01). Light environmental offences (alíneas h-t revoked). -/
def light : List Item :=
  [lv "a" 10 [1], lv "b" 10 [3], lv "c" 21 [], lv "d" 22 [2, 3], lv "e" 24 [], lv "f" 25 [1], lv "g" 25 [2, 3, 4],
   lv "u" 26 [1], lv "v" 27 [1], lv "w" 29 [1, 2, 3], lv "x" 39 [1], lv "y" 40 [2], lv "z" 40 [4],
   lv "aa" 45 [1], lv "bb" 45 [4], lv "cc" 46 [1], lv "dd" 47 [1], lv "ee" 52 [1], lv "ff" 95 [1],
   lv "gg" 123 [7, 8], lv "hh" 125 [1], lv "ii" 139 [1], lv "ii" 140 [2], lv "jj" 155 [1, 2], lv "kk" 176 [1],
   lv "ll" 179 []]

/-- Source: DL 108/2018 [decreto] art. 184 n.º 2-4 (vigor 2024-01-01). The whole environmental offence table. -/
def envTable : List Item := veryGrave ++ serious ++ light

/-- Source: DL 108/2018 [decreto] art. 184 n.º 1 (vigor 2024-01-01). Classes under which a violation is an environmental offence (coima by art. 22 of Lei 50/2006, outside this batch). -/
def envClasses (art num : Nat) : List Gravity := classes envTable art num

/-- Source: DL 108/2018 [decreto] art. 184 n.º 5 (vigor 2024-01-01). Attempt and negligence are punishable: both always. -/
def punishable (_attempt _negligence : Bool) : Bool := true

/-- Source: DL 108/2018 [decreto] art. 184 n.º 6 (vigor 2024-01-01). Publicity of the conviction: very serious offences always; serious ones when the coima applied exceeds half the abstract maximum (the half-maximum condition read as attached to the serious ones only). Coima in cents. -/
def publicityEligible (g : Gravity) (applied maxCoima : Cents) : Bool :=
  match g with
  | .muitoGrave => true
  | .grave => decide (maxCoima < 2 * applied)
  | .leve => false

/-- Alternative reading of art. 184 n.º 6: the half-maximum condition applies to both classes. -/
def publicityBothReading (g : Gravity) (applied maxCoima : Cents) : Bool :=
  match g with
  | .leve => false
  | _ => decide (maxCoima < 2 * applied)

theorem publicity_readings_differ :
    publicityEligible .muitoGrave 100 1000 = true ∧ publicityBothReading .muitoGrave 100 1000 = false := by decide

/-- Exactly half the maximum is not "ultrapassa": a serious offence fined at half the maximum is not published. -/
theorem publicity_half_boundary : publicityEligible .grave 500 1000 = false ∧ publicityEligible .grave 501 1000 = true := by decide

/-- Literal reading of art. 184 n.º 6: "muito graves previstas no n.º 1" and "graves previstas no n.º 2". -/
def literalPublicityTarget (i : Item) : Bool :=
  (i.cls == .muitoGrave && i.para == 1) || (i.cls == .grave && i.para == 2)

/-- Read literally, n.º 6 of art. 184 matches no offence of the table: the very serious ones are
listed in n.º 2 and the serious in n.º 3, and n.º 1 lists none. This is the rejected reading, which
shows the cross-reference is off. -/
theorem literal_publicity_vacuous : envTable.all (fun i => !literalPublicityTarget i) = true := by decide

/-- Intended reading: the same classes, taken from n.os 2 and 3. -/
theorem intended_publicity_nonvacuous : veryGrave.length = 10 ∧ serious.length = 20 := by decide

/-- Source: DL 108/2018 [decreto] art. 184 n.º 8 (vigor 2024-01-01). The IGAMAOT may add accessory sanctions to very serious and serious offences only. -/
def accessorySanctionsPossible (g : Gravity) : Bool := g != .leve

/-- n.º 8 refers to the offences «previstas no artigo anterior», but art. 183 (the previous article)
is «Apreensão cautelar» and contains no offence; the classes are in the same article. The theorem
records only the effect read with the classes of art. 184 (leve excluded, grave included), not the
cross-reference itself. -/
theorem art184_n8_points_to_apreensao : accessorySanctionsPossible .leve = false ∧ accessorySanctionsPossible .grave = true := by decide

theorem env_table_counts :
    veryGrave.length = 10 ∧ serious.length = 20 ∧ light.length = 26 := by decide

theorem env_art95_two_classes : envClasses 95 1 = [.muitoGrave, .leve] ∧ envClasses 95 2 = [.muitoGrave, .grave] := by decide

theorem env_art24_two_classes : envClasses 24 1 = [.grave, .leve] := by decide

theorem env_art123_n7_light : envClasses 123 7 = [.leve] ∧ envClasses 123 5 = [] := by decide

/-- Source: DL 108/2018 [decreto] art. 184-A n.º 1 (vigor 1900-01-01). Simple offences: violations of the listed provisions. -/
def simpleTable : List Item :=
  [⟨"a", 1, .leve, 97, [4]⟩, ⟨"b", 1, .leve, 98, [2]⟩, ⟨"c", 1, .leve, 101, [1, 2, 3]⟩, ⟨"d", 1, .leve, 102, []⟩,
   ⟨"e", 1, .leve, 104, [1, 2, 3, 4]⟩, ⟨"f", 1, .leve, 105, []⟩]

/-- Source: DL 108/2018 [decreto] art. 184-A n.º 1-2 (vigor 1900-01-01). Coima frame in cents: natural person 200 to 2000 euros, legal person 2500 to 25 000 euros; halved (both bounds) for negligence. -/
def simpleFrame (legalPerson negligent : Bool) : Cents × Cents :=
  let (lo, hi) : Cents × Cents := if legalPerson then (250000, 2500000) else (20000, 200000)
  if negligent then (lo / 2, hi / 2) else (lo, hi)

theorem simpleFrame_negligence_exact (lp : Bool) :
    (simpleFrame lp true).1 * 2 = (simpleFrame lp false).1 ∧ (simpleFrame lp true).2 * 2 = (simpleFrame lp false).2 := by
  cases lp <;> decide

/-- Every number of art. 105 is sanctioned by art. 184-A f). -/
theorem art105_all_numbers_simple_offence : [1, 2, 3, 4, 5, 6].all (fun n => classes simpleTable 105 n == [.leve]) = true := by decide

/-- Source: DL 108/2018 [decreto] art. 184-B n.º 1 (vigor 1900-01-01). Serious labour offences (CT art. 554 n.º 3). -/
def labourSerious : List Item :=
  [⟨"a", 1, .grave, 55, [2]⟩, ⟨"b", 1, .grave, 64, []⟩, ⟨"c", 1, .grave, 66, []⟩, ⟨"d", 1, .grave, 67, [2, 3, 4]⟩,
   ⟨"e", 1, .grave, 68, [2, 3, 4]⟩, ⟨"f", 1, .grave, 69, [1]⟩, ⟨"g", 1, .grave, 74, [1]⟩,
   ⟨"h", 1, .grave, 84, [2, 3]⟩, ⟨"i", 1, .grave, 87, []⟩, ⟨"j", 1, .grave, 90, [1, 2, 3]⟩,
   ⟨"k", 1, .grave, 93, [1, 2, 3, 4, 5, 7]⟩, ⟨"l", 1, .grave, 100, [1]⟩]

/-- Source: DL 108/2018 [decreto] art. 184-B n.º 2 (vigor 1900-01-01). Light labour offences (CT art. 554 n.º 2). -/
def labourLight : List Item :=
  [⟨"a", 2, .leve, 74, [3]⟩, ⟨"b", 2, .leve, 75, [1, 2, 4, 5]⟩, ⟨"c", 2, .leve, 78, [1, 2, 4, 5, 6]⟩,
   ⟨"d", 2, .leve, 81, [2]⟩, ⟨"e", 2, .leve, 88, [1, 2]⟩, ⟨"f", 2, .leve, 89, [1, 2]⟩, ⟨"g", 2, .leve, 148, [1]⟩]

/-- Source: DL 108/2018 [decreto] art. 184-B n.º 1-2 (vigor 1900-01-01). The labour offence table. -/
def labourTable : List Item := labourSerious ++ labourLight

/-- Source: DL 108/2018 [decreto] art. 184-B n.º 3 (vigor 1900-01-01). With negligence the amounts of the coima are halved. -/
def labourNegligentAmount (amount : Cents) : Cents := amount / 2

theorem labour_art93_n6_unsanctioned : classes labourTable 93 6 = [] ∧ envClasses 93 6 = [] := by decide

theorem labour_art88_n3_unsanctioned : classes labourTable 88 3 = [] := by decide

theorem labour_art88_n1_light : classes labourTable 88 1 = [.leve] := by decide

/-- Art. 87 is an offence in both regimes (environmental serious and labour serious). -/
theorem art87_both_regimes : envClasses 87 1 = [.grave] ∧ classes labourTable 87 1 = [.grave] := by decide

theorem labour_table_counts : labourSerious.length = 12 ∧ labourLight.length = 7 := by decide

end Law.Acts.DL_108_2018.P003
