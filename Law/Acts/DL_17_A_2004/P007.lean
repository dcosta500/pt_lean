import Law.Common

/-!
# Decreto-Lei n.º 17-A/2004 (licensing of civil aviation personnel and training organisations) — batch 007

## Articles formalized
Articles formalized (context `decreto`): 3 (licensed activities, maintenance categories and subcategories,
presentation within 5 years, validity tied to integral qualifications), 11 (PPL privileges and requirements), 12 (CPL),
13 (ATPL), 14 (flight engineer, supervised first 100 hours), 15 (maintenance certifying staff A/B1/B2/C privileges and
requirements), 18 (instrument rating: decision height 200 ft), 20 (monitor qualification), 21 (student
authorizations), 24 (examiner authorizations), 25 (authorized PPL training organisations), 26 (certified flight and
type-rating training organisations), 27 (certified maintenance training organisations), 29 (accessory sanctions),
30 (precautionary seizure), 31–33 (transitional rules).
Triaged: none (`results/triage/DL_17_A_2004_007.jsonl` is empty).

Outside the batch, read from the DB and defined locally: art. 28 n.ºs 1–2 (the alíneas of the very serious and
serious offences, only as the index of art. 29), art. 23 n.º 3 (pedagogical certificate of trainers, only for the
date in art. 33 n.º 4), art. 37 (entry into force the day after publication; publication 2004-01-16 per the DB
diploma header).

## Modelling choices and readings
* Ages, hours, weeks and years are `Nat` inputs computed by the caller. "Ter completado N anos à data de emissão" is
  `ageAtIssue ≥ N`.
* "N anos após / a contar de" a date is the same day and month N years later (`plusYears`); a requirement "só é
  exigível N anos após a entrada em vigor" applies from that date inclusive. 29 February is not handled specially.
* Everything the act leaves to the annexes (JAR-FCL / JAR 66 detail), to INAC's appraisal ("adequado", "considerado
  adequado", "circunstâncias excepcionais e devidamente fundamentadas") or to complementary regulation is a `Bool`
  input.
* Art. 12 n.º 2 f): simulator time "parcialmente" substitutes flight time; the credit allowed comes from the annex
  (input), and "partially" is read as strictly less than the whole requirement.
* Art. 14 n.º 2 has two readings of "das quais cinquenta horas podem ser realizadas num dispositivo de treino
  artificial, podendo, em alternativa, efectuar metade das cinquenta horas como piloto": (combined) of the 50 hours
  that may be outside real supervised flight, at most 25 may be as pilot; (exclusive) either up to 50 in a simulator
  or up to 25 as pilot, not both. `fe_readings_differ` gives the case (25 h simulator + 25 h as pilot).
* Art. 15: the maintenance action is abstracted to line/base, own/others' work, "simple", and a scope class.
  "Eléctricos" appears in both the B1 (propulsion "mecânicos ou eléctricos") and B2 ("aviónicos ou eléctricos")
  scopes; the scope classes keep them apart, so B1 and B2 overlap only where the caller classifies the action so.
* Art. 24 n.º 5 a) "autorização de formador ou de uma licença de âmbito igual ou superior ... e de uma qualificação
  de monitor" has two readings: the monitor qualification is required with either title (`wide`), or only with the
  licence (`narrow`). `examiner5_readings_differ`: they differ for a trainer-authorization holder without a monitor
  qualification. Ambiguity noted, not a finding.
* Art. 25 n.º 6, 26 n.º 11, 27 n.º 10: "pelo prazo de 10 anos" is counted from the training date (start not stated).
* Art. 26 n.º 8–9: first certificate valid 1 year; each revalidation 3 years, except 1 year for flight training
  organisations seated in non-JAA countries (n.º 9 names only "organizações de formação de voo", so type-rating
  organisations keep 3 years). Art. 27 n.º 8 gives no revalidation period: it is a parameter.
* Art. 29 indexes art. 28's alíneas; the index type lists those alíneas (n.º 1 a)–u) without k), n.º 2 a)–d)).
  Light offences (art. 28 n.º 3) carry no accessory sanction and no seizure.
* Art. 31: "finalizadas antes do prazo de três anos a contar da data de publicação" = finished on or before
  2007-01-16. Arts. 31–33 are spent transitional rules; they are encoded with their dates (`trainingDeadline31`,
  `monitorRequiredFrom`, ...).

## Notes (not findings)
* Art. 32 n.º 3 applies to renewals "dos ... certificados previstos no artigo anterior": art. 31 deals with training,
  not with licences; the sense is the previous número (n.º 2). Harmless: n.º 1 already applies the new rules to every
  revalidation and renewal.
* Art. 28 n.º 3 f) (outside the batch) punishes record-keeping failures "em violação do disposto ... no n.º 10 do
  artigo 26.º"; in the DB text of art. 26 the 10-year record duty is n.º 11 (n.º 10 is INAC's power to limit or
  cancel). The offence's own description covers the conduct, so this is noted only.
* Art. 20 n.º 5 a) requires a maintenance licence held "há pelo menos cinco anos"; with art. 15 n.º 6 a) a monitor is
  therefore at least 26 (`monitor_at_least_26`). The licence was created by this act (art. 32 n.º 4 converts earlier
  certifying authorizations), and art. 33 does not relax n.º 5 a); whether time under the earlier authorization
  counts is not said. Noted only.
* Art. 21 n.º 3 lets a 17-year-old fly solo as a student, one year before the PPL age of art. 11 n.º 3 a)
  (`student_solo_before_ppl_age`). Intended, noted only.

## Findings
* `seizure_exceeds_max_sanction`: depends on the reading. Art. 30 lets INAC seize a licence, for
  every offence of art. 28 n.ºs 1 and 2, «até ao termo do processo contra-ordenacional e por prazo
  não superior a um ano»; art. 29 n.º 2 b) limits the accessory suspension for the offence of
  art. 28 n.º 2 b) to «até seis meses». DL 10/2004 is not in the database: whether its art. 27 n.º 3
  discounts the seizure from the sanction is not confirmed here.
  - the one-year limit is the same for every offence: the precautionary seizure can last twice as
    long as the heaviest suspension that can follow it;
  - the seizure has another purpose, and proportionality limits it to the sanction that can follow:
    it does not go beyond six months in this case. No defect.

## Left out
Art. 11 n.º 4, 12 n.º 3, 13 n.º 3, 14 n.º 4, 15 n.º 7, 18 n.º 3, 24 n.º 2 (refer to annexes 1–2 / JAR-FCL detail);
art. 25 n.ºs 2–3, 26 n.ºs 4–6, 27 n.ºs 4–6 (complementary regulation); art. 25 n.º 7 (INAC register); art. 29 n.º 3
(publicity under DL 10/2004 art. 13).
-/

namespace Law.Acts.DL_17_A_2004.P007

open Law

/-- Same day and month `k` years later (no special case for 29 February). -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-- Publication date of DL 17-A/2004 (DR n.º 13/2004, 1.º Suplemento, Série I-A de 2004-01-16, from the DB header). -/
def publication : Date := ⟨2004, 1, 16⟩

/-- Source: DL 17-A/2004 [decreto] art. 37 (vigor 1900-01-01). Entry into force the day after publication. -/
def entryIntoForce : Date := Date.addDays publication 1

theorem entryIntoForce_eq : entryIntoForce = ⟨2004, 1, 17⟩ := by decide +kernel

/-! ## Art. 3 — licences -/

/-- Activities subject to INAC licensing. -/
inductive Activity | ppl | cpl | atpl | flightEngineer | maintCertifying
  deriving DecidableEq, Repr

/-- Source: DL 17-A/2004 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Each of the five activities needs an INAC licence. -/
def requiresLicence : Activity → Bool
  | .ppl | .cpl | .atpl | .flightEngineer | .maintCertifying => true

/-- Maintenance certifying licence categories. -/
inductive MaintCat | A | B1 | B2 | C
  deriving DecidableEq, Repr

/-- Subcategories (A1/B1.1 aeroplane turbine, A2/B1.2 aeroplane piston, A3/B1.3 helicopter turbine,
A4/B1.4 helicopter piston). -/
inductive Subcat | aeroTurbine | aeroPiston | heliTurbine | heliPiston
  deriving DecidableEq, Repr

/-- Source: DL 17-A/2004 [decreto] art. 3 n.º 2–3 (vigor 1900-01-01). Only categories A and B1 are divided into
subcategories. -/
def hasSubcats : MaintCat → Bool
  | .A | .B1 => true
  | .B2 | .C => false

/-- A maintenance licence entry: category, and subcategory when the category has them. -/
structure MaintLicence where
  cat : MaintCat
  sub : Option Subcat
  deriving DecidableEq, Repr

/-- Source: DL 17-A/2004 [decreto] art. 3 n.º 3 (vigor 1900-01-01). A subcategory is present iff the category is A or
B1. -/
def MaintLicence.wellFormed (l : MaintLicence) : Bool := l.sub.isSome == hasSubcats l.cat

/-- Source: DL 17-A/2004 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Licences must be presented to INAC for
verification and reissue within at most five years of the last (re)issue. -/
def presentedInTime (lastIssue presentation : Date) : Bool := decide (presentation ≤ plusYears lastIssue 5)

/-- Source: DL 17-A/2004 [decreto] art. 3 n.º 5 (vigor 1900-01-01). A licence is valid only while every
qualification that is part of it is valid (without prejudice to n.º 4). -/
def licenceValid (ownConditionsMet : Bool) (integralQuals : List Bool) : Bool :=
  ownConditionsMet && integralQuals.all id

theorem one_invalid_qual_voids (c : Bool) (qs : List Bool) : licenceValid c (false :: qs) = false := by
  simp [licenceValid]

/-! ## Common requirement pieces -/

inductive MedicalClass | one | two
  deriving DecidableEq, Repr

inductive Aircraft | aeroplane | helicopter
  deriving DecidableEq, Repr

/-- Source: DL 17-A/2004 [decreto] art. 12 n.º 2 b) (vigor 1900-01-01). 12th year with Maths and Physics, or an INAC
Maths/Physics exam plus at least compulsory schooling (same wording in arts. 13 n.º 2 b), 14 n.º 3 b), 15 n.º 6 b)). -/
def advancedSchooling (year12MathPhys mathPhysExam compulsorySchooling : Bool) : Bool :=
  year12MathPhys || (mathPhysExam && compulsorySchooling)

/-! ## Art. 11 — private pilot -/

/-- Source: DL 17-A/2004 [decreto] art. 11 n.º 1 (vigor 1900-01-01). A PPL holder may act as pilot only unpaid, in
unpaid flights, within his qualifications. -/
def pplMayFly (pilotPaid flightPaid qualified : Bool) : Bool := !pilotPaid && !flightPaid && qualified

/-- Source: DL 17-A/2004 [decreto] art. 11 n.º 2 (vigor 1900-01-01). A PPL holder may instruct, unpaid and qualified,
only for licences/qualifications of scope equal to his own. -/
def pplMayInstruct (scopeEqualToOwn paid instructorQualified : Bool) : Bool :=
  scopeEqualToOwn && !paid && instructorQualified

structure PplApplicant where
  ageAtIssue : Nat
  compulsorySchooling : Bool
  englishExam : Bool
  approvedCourse : Bool
  theoryExam : Bool
  instructionHours : Nat
  skillTest : Bool
  medical : Option MedicalClass

/-- Source: DL 17-A/2004 [decreto] art. 11 n.º 3 (vigor 1900-01-01). PPL requirements: 18 years at issue, compulsory
schooling, English exam, approved course, theory exam, 45 h of instruction, skill test, class 1 or 2 medical. -/
def pplEligible (a : PplApplicant) : Bool :=
  decide (a.ageAtIssue ≥ 18) && a.compulsorySchooling && a.englishExam && a.approvedCourse && a.theoryExam &&
  decide (a.instructionHours ≥ 45) && a.skillTest && a.medical.isSome

/-- Source: DL 17-A/2004 [decreto] art. 11 n.º 5 (vigor 1900-01-01). Meeting art. 11 (and the annex) also qualifies
for the type/class rating of the aircraft used in the skill test. -/
def pplGivesTestAircraftRating (a : PplApplicant) (annexMet : Bool) : Bool := pplEligible a && annexMet

/-! ## Art. 12 — commercial pilot -/

/-- What a CPL holder may do. -/
inductive CplRole
  | pplPrivileges | pilotNonCommercial | commanderCommercialSinglePilot | copilotCommercialWhereRequired
  | commanderCommercialMultiPilot
  deriving DecidableEq, Repr

/-- Source: DL 17-A/2004 [decreto] art. 12 n.º 1 (vigor 1900-01-01). CPL privileges: PPL privileges, pilot outside
commercial air transport, commander in single-pilot CAT, co-pilot in CAT; not commander of multi-pilot CAT. -/
def cplMay : CplRole → Bool
  | .commanderCommercialMultiPilot => false
  | _ => true

inductive Course | integrated | modular
  deriving DecidableEq, Repr

/-- Source: DL 17-A/2004 [decreto] art. 12 n.º 2 f) (vigor 1900-01-01). Required flight hours: aeroplane 150
(integrated) / 200 (modular); helicopter 135 / 185. -/
def cplHours : Aircraft → Course → Nat
  | .aeroplane, .integrated => 150
  | .aeroplane, .modular => 200
  | .helicopter, .integrated => 135
  | .helicopter, .modular => 185

structure CplApplicant where
  ageAtIssue : Nat
  year12MathPhys : Bool
  mathPhysExam : Bool
  compulsorySchooling : Bool
  englishExam : Bool
  approvedCourse : Bool
  theoryExam : Bool
  aircraft : Aircraft
  course : Course
  flightHours : Nat
  /-- Simulator time credited under the annex. -/
  simCredit : Nat
  skillTest : Bool
  medical : Option MedicalClass

/-- Source: DL 17-A/2004 [decreto] art. 12 n.º 2 (vigor 1900-01-01). CPL requirements: 18 years, advanced schooling,
English, course, theory, hours (simulator credit only partial), skill test, class 1 medical. -/
def cplEligible (a : CplApplicant) : Bool :=
  let req := cplHours a.aircraft a.course
  decide (a.ageAtIssue ≥ 18) && advancedSchooling a.year12MathPhys a.mathPhysExam a.compulsorySchooling &&
  a.englishExam && a.approvedCourse && a.theoryExam &&
  decide (a.simCredit < req) && decide (a.flightHours + a.simCredit ≥ req) &&
  a.skillTest && a.medical == some .one

theorem modular_needs_50_more (k : Aircraft) : cplHours k .modular = cplHours k .integrated + 50 := by
  cases k <;> rfl

/-- Source: DL 17-A/2004 [decreto] art. 12 n.º 4 (vigor 1900-01-01). The type/class rating of the test aircraft also
requires an instrument rating course and exam. -/
def cplGivesTestAircraftRating (a : CplApplicant) (annexMet irCourseAndExam : Bool) : Bool :=
  cplEligible a && annexMet && irCourseAndExam

/-- A class 2 medical suffices for the PPL (art. 11 n.º 3 h)) but never for the CPL (art. 12 n.º 2 h)). -/
theorem class2_ppl_not_cpl (a : CplApplicant) (h : a.medical = some .two) : cplEligible a = false := by
  simp [cplEligible, h]

/-! ## Art. 13 — airline transport pilot -/

/-- Source: DL 17-A/2004 [decreto] art. 13 n.º 1 (vigor 1900-01-01). ATPL holders have every CPL privilege, may be
commander or co-pilot in any CAT aircraft, and have instrument-rating privileges. -/
def atplMay (_r : CplRole) : Bool := true

theorem atpl_extends_cpl (r : CplRole) : cplMay r = true → atplMay r = true := fun _ => rfl

/-- Source: DL 17-A/2004 [decreto] art. 13 n.º 2 i) (vigor 1900-01-01). Total hours and multi-crew hours required:
aeroplane 1500 of which 500 multi-crew; helicopter 1000 of which 350. -/
def atplHours : Aircraft → Nat × Nat
  | .aeroplane => (1500, 500)
  | .helicopter => (1000, 350)

structure AtplApplicant where
  ageAtIssue : Nat
  year12MathPhys : Bool
  mathPhysExam : Bool
  compulsorySchooling : Bool
  englishExam : Bool
  approvedCourse : Bool
  theoryExam : Bool
  aircraft : Aircraft
  holdsCplSameKind : Bool
  multiEngineIrOrEligible : Bool
  mccCourse : Bool
  totalHours : Nat
  multiCrewHours : Nat
  instructionAndSkillTest : Bool
  medical : Option MedicalClass

/-- Source: DL 17-A/2004 [decreto] art. 13 n.º 2 (vigor 1900-01-01). ATPL requirements: 21 years, schooling, English,
course, theory, CPL of the same kind, multi-engine IR (or eligibility), MCC course, hours, skill test, class 1. -/
def atplEligible (a : AtplApplicant) : Bool :=
  let (tot, mc) := atplHours a.aircraft
  decide (a.ageAtIssue ≥ 21) && advancedSchooling a.year12MathPhys a.mathPhysExam a.compulsorySchooling &&
  a.englishExam && a.approvedCourse && a.theoryExam && a.holdsCplSameKind && a.multiEngineIrOrEligible &&
  a.mccCourse && decide (a.totalHours ≥ tot) && decide (a.multiCrewHours ≥ mc) &&
  a.instructionAndSkillTest && a.medical == some .one

/-- Source: DL 17-A/2004 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Meeting art. 13 also qualifies for the type
rating of the test aircraft. -/
def atplGivesTestTypeRating (a : AtplApplicant) (annexMet : Bool) : Bool := atplEligible a && annexMet

/-- The ATPL hour floor is always above the CPL floor for the same aircraft kind and any course. -/
theorem atpl_hours_exceed_cpl (k : Aircraft) (c : Course) : (atplHours k).1 > cplHours k c := by
  cases k <;> cases c <;> decide

/-! ## Art. 14 — flight engineer -/

/-- Source: DL 17-A/2004 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Flight engineers operate on multi-pilot aircraft
whose type certificate requires them, within their qualifications. -/
def feMayOperate (multiPilot tcRequiresFE qualified : Bool) : Bool := multiPilot && tcRequiresFE && qualified

/-- Readings of art. 14 n.º 2. -/
inductive FeReading | combined | exclusive
  deriving DecidableEq, Repr

/-- Source: DL 17-A/2004 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The first 100 supervised hours: `real` hours in
real flight as FE, `sim` in a training device, `asPilot` as pilot. -/
def feSupervisionComplete (rd : FeReading) (real sim asPilot : Nat) : Bool :=
  decide (real + sim + asPilot ≥ 100) &&
  match rd with
  | .combined => decide (sim + asPilot ≤ 50 ∧ asPilot ≤ 25)
  | .exclusive => decide ((sim ≤ 50 ∧ asPilot = 0) ∨ (sim = 0 ∧ asPilot ≤ 25))

theorem fe_readings_differ :
    feSupervisionComplete .combined 50 25 25 = true ∧ feSupervisionComplete .exclusive 50 25 25 = false := by
  decide

/-- Under both readings at least 50 hours are real flight as FE. -/
theorem fe_real_at_least_50 (rd : FeReading) (r s p : Nat) (h : feSupervisionComplete rd r s p = true) : r ≥ 50 := by
  cases rd <;> simp [feSupervisionComplete] at h <;> omega

structure FeApplicant where
  ageAtIssue : Nat
  year12MathPhys : Bool
  mathPhysExam : Bool
  compulsorySchooling : Bool
  englishExam : Bool
  atplTheoryOrIcaoExam : Bool
  maintCourse : Bool
  aeroEngineeringDegreeWithExperience : Bool
  holdsMaintLicence : Bool
  familiarisationCourse : Bool
  typeRatingCourse : Bool
  skillTest : Bool
  medical : Option MedicalClass

/-- Source: DL 17-A/2004 [decreto] art. 14 n.º 3 (vigor 1900-01-01). FE requirements; e) is satisfied by any of three
routes (maintenance course, aeronautical engineering degree with experience, maintenance licence). -/
def feEligible (a : FeApplicant) : Bool :=
  decide (a.ageAtIssue ≥ 18) && advancedSchooling a.year12MathPhys a.mathPhysExam a.compulsorySchooling &&
  a.englishExam && a.atplTheoryOrIcaoExam &&
  (a.maintCourse || a.aeroEngineeringDegreeWithExperience || a.holdsMaintLicence) &&
  a.familiarisationCourse && a.typeRatingCourse && a.skillTest && a.medical == some .one

/-- Source: DL 17-A/2004 [decreto] art. 14 n.º 5 (vigor 1900-01-01). Meeting art. 14 also qualifies for the type
rating of the test aircraft. -/
def feGivesTestTypeRating (a : FeApplicant) (annexMet : Bool) : Bool := feEligible a && annexMet

/-! ## Art. 15 — maintenance certifying staff -/

/-- Scope of a maintenance action. -/
inductive MaintScope
  | structureOrPropulsion     -- structure, propulsion, mechanical or electrical systems (B1)
  | modularAvionicsSimpleTest -- replacement of modular avionics checked by simple tests (B1)
  | avionicsOrElectrical      -- avionic or electrical systems (B2)
  | wholeAircraftAfterB       -- whole aircraft after base maintenance certified by B1/B2 (C)
  deriving DecidableEq, Repr

structure MaintAction where
  base : Bool     -- base (true) or line (false) maintenance
  bySelf : Bool   -- executed by the certifier himself
  simple : Bool   -- simple scheduled line maintenance or simple defect rectification
  scope : MaintScope
  deriving DecidableEq, Repr

/-- Source: DL 17-A/2004 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Category A: simple line maintenance done by the
holder himself. -/
def catAMay (x : MaintAction) : Bool := !x.base && x.simple && x.bySelf && x.scope != .wholeAircraftAfterB

/-- Source: DL 17-A/2004 [decreto] art. 15 n.º 2–5 (vigor 1900-01-01). Certification privileges by category (within
the organisation's credential and the licence's subcategories): B1 = structure/propulsion/modular avionics, plus
category A privileges (n.º 3); B2 = avionic/electrical systems; C = whole aircraft after B1/B2-certified base
maintenance. -/
def mayCertify : MaintCat → MaintAction → Bool
  | .A, x => catAMay x
  | .B1, x => x.scope == .structureOrPropulsion || x.scope == .modularAvionicsSimpleTest || catAMay x
  | .B2, x => x.scope == .avionicsOrElectrical
  | .C, x => x.base && x.scope == .wholeAircraftAfterB

theorem b1_includes_a (x : MaintAction) : mayCertify .A x = true → mayCertify .B1 x = true := by
  intro h; simp [mayCertify] at *; simp [h]

theorem a_never_others_work (x : MaintAction) (h : x.bySelf = false) : mayCertify .A x = false := by
  simp [mayCertify, catAMay, h]

theorem c_never_line (x : MaintAction) (h : x.base = false) : mayCertify .C x = false := by
  simp [mayCertify, h]

structure MaintApplicant where
  ageAtIssue : Nat
  year12MathPhys : Bool
  mathPhysExam : Bool
  compulsorySchooling : Bool
  englishExam : Bool
  annex2Experience : Bool
  theoryExams : Bool

/-- Source: DL 17-A/2004 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Requirements: 21 years, schooling, English,
annex-2 experience for the category, theory exams. -/
def maintEligible (a : MaintApplicant) : Bool :=
  decide (a.ageAtIssue ≥ 21) && advancedSchooling a.year12MathPhys a.mathPhysExam a.compulsorySchooling &&
  a.englishExam && a.annex2Experience && a.theoryExams

/-! ## Art. 18 — instrument rating -/

/-- Source: DL 17-A/2004 [decreto] art. 18 n.º 1–2 (vigor 1900-01-01). Approaches down to a decision height of 200 ft
(60 m); lower only for multi-engine IR holders authorized by INAC. -/
def decisionHeightAllowed (dhFeet : Nat) (multiEngineIR inacAuth : Bool) : Bool :=
  decide (dhFeet ≥ 200) || (multiEngineIR && inacAuth)

theorem below200_needs_multi (dh : Nat) (h : dh < 200) (a : Bool) : decisionHeightAllowed dh false a = false := by
  simp [decisionHeightAllowed]; omega

/-! ## Art. 20 and 33 — monitor qualification -/

/-- Source: DL 17-A/2004 [decreto] art. 33 n.º 1 (vigor 1900-01-01). The monitor qualification is required only from
one year after entry into force. -/
def monitorRequiredFrom : Date := plusYears entryIntoForce 1

/-- Source: DL 17-A/2004 [decreto] art. 20 n.º 1 (vigor 1900-01-01). On-the-job practical instruction for maintenance
licences needs a monitor qualification (from the date of art. 33 n.º 1). -/
def ojtInstructionLawful (today : Date) (holdsMonitor : Bool) : Bool :=
  holdsMonitor || decide (today < monitorRequiredFrom)

/-- Source: DL 17-A/2004 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Monitor qualifications are valid for 2 years. -/
def monitorExpiry (issue : Date) : Date := plusYears issue 2

/-- Source: DL 17-A/2004 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Revalidation: initial requirements still met,
monitor duty at least once in each year of validity, and a refresher programme of at least 35 hours. -/
def monitorRevalidable (initialMet exercisedYear1 exercisedYear2 : Bool) (refresherHours : Nat) : Bool :=
  initialMet && exercisedYear1 && exercisedYear2 && decide (refresherHours ≥ 35)

/-- Source: DL 17-A/2004 [decreto] art. 20 n.º 3–4 (vigor 1900-01-01). Licence the monitor applicant must hold: for
training to A or B1 (subcategory `s`), a B1 licence of that subcategory; for B2 or C, a licence of the same
category. -/
def monitorNeedsLicence (target : MaintLicence) : MaintLicence :=
  match target.cat with
  | .A | .B1 => ⟨.B1, target.sub⟩
  | .B2 => ⟨.B2, none⟩
  | .C => ⟨.C, none⟩

/-- Source: DL 17-A/2004 [decreto] art. 33 n.º 2 (vigor 1900-01-01). The pedagogical certificate of art. 20 n.º 5 b)
is required from two years after entry into force. -/
def monitorCapRequiredFrom : Date := plusYears entryIntoForce 2

/-- Source: DL 17-A/2004 [decreto] art. 33 n.º 3 (vigor 1900-01-01). During one year from entry into force, the
supervised-training requirement of art. 20 n.º 5 d) is waived for applicants with prior monitor experience. -/
def supervisedWeeksWaived (application : Date) (priorMonitorExperience : Bool) : Bool :=
  priorMonitorExperience && decide (application < plusYears entryIntoForce 1)

structure MonitorApplicant where
  holdsRequiredLicence : Bool
  yearsLicensed : Nat
  yearsInCategory : Nat
  pedagogicalCertificate : Bool
  yearsPracticalExperience : Nat
  supervisedWeeks : Nat
  favourableReport : Bool
  formallyProposed : Bool
  priorMonitorExperience : Bool

/-- Source: DL 17-A/2004 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Monitor requirements: licence held ≥ 5 years
(≥ 3 in the category), pedagogical certificate, ≥ 5 years' practical experience, ≥ 3 weeks of supervised training
with favourable report, formal proposal; with the transitional relaxations of art. 33 n.ºs 2–3. -/
def monitorEligible (a : MonitorApplicant) (application : Date) : Bool :=
  a.holdsRequiredLicence && decide (a.yearsLicensed ≥ 5) && decide (a.yearsInCategory ≥ 3) &&
  (a.pedagogicalCertificate || decide (application < monitorCapRequiredFrom)) &&
  decide (a.yearsPracticalExperience ≥ 5) &&
  ((decide (a.supervisedWeeks ≥ 3) && a.favourableReport) ||
    supervisedWeeksWaived application a.priorMonitorExperience) &&
  a.formallyProposed

/-- Source: DL 17-A/2004 [decreto] art. 33 n.º 7 (vigor 1900-01-01). A qualification issued under a transitional
waiver is valid only until the end of that transitional period (otherwise the normal expiry applies). -/
def monitorValidUntil (issue : Date) (usedCapWaiver usedWeeksWaiver : Bool) : Date :=
  let normal := monitorExpiry issue
  let cap := if usedCapWaiver && decide (monitorCapRequiredFrom < normal) then monitorCapRequiredFrom else normal
  if usedWeeksWaiver && decide (plusYears entryIntoForce 1 < cap) then plusYears entryIntoForce 1 else cap

/-- With a licence obtained at the minimum age 21 (art. 15 n.º 6 a)), a monitor is at least 26. -/
theorem monitor_at_least_26 (ageAtLicence yearsLicensed : Nat) (h1 : ageAtLicence ≥ 21) (h2 : yearsLicensed ≥ 5) :
    ageAtLicence + yearsLicensed ≥ 26 := by omega

/-! ## Art. 21 — student authorizations -/

/-- Source: DL 17-A/2004 [decreto] art. 21 n.º 3 (vigor 1900-01-01). Applicant for a student authorization: 17 years
and the medical certificate required for the target licence. -/
def studentAuthEligible (age : Nat) (medicalForTargetLicence : Bool) : Bool :=
  decide (age ≥ 17) && medicalForTargetLicence

/-- Source: DL 17-A/2004 [decreto] art. 21 n.º 1, 2 e 4 (vigor 1900-01-01). A student's real flight (solo pilot, or
operational FE position) needs INAC authorization and the instructor's prior authorization for that flight; an
international solo flight only under an agreement between Portugal and the other State. -/
def studentFlightLawful (inacAuth instructorAuthThisFlight internationalSolo agreement : Bool) : Bool :=
  inacAuth && instructorAuthThisFlight && (!internationalSolo || agreement)

theorem student_solo_before_ppl_age (a : PplApplicant) (h : a.ageAtIssue = 17) :
    studentAuthEligible 17 true = true ∧ pplEligible a = false := by
  simp [studentAuthEligible, pplEligible, h]

/-! ## Art. 24 and 33 — examiner authorizations -/

/-- Source: DL 17-A/2004 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Conducting exams and proficiency checks needs
INAC authorization. -/
def mayExamine (examinerAuth : Bool) : Bool := examinerAuth

/-- Source: DL 17-A/2004 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Maintenance examiner authorization: validity
fixed by INAC, at most 3 years; revalidation if conditions still met and monitor/examiner duty in each year. -/
def maintExaminerValidity (yearsSetByInac : Nat) : Bool := decide (yearsSetByInac ≤ 3)

/-- Source: DL 17-A/2004 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Revalidation condition. -/
def maintExaminerRevalidable (initialMet : Bool) (exercisedEachYear : List Bool) : Bool :=
  initialMet && exercisedEachYear.all id

/-- Source: DL 17-A/2004 [decreto] art. 33 n.º 5 (vigor 1900-01-01). Recent experience of art. 24 n.º 4 c) required from
two years after entry into force. -/
def examiner4RecentFrom : Date := plusYears entryIntoForce 2

/-- Source: DL 17-A/2004 [decreto] art. 33 n.º 6 (vigor 1900-01-01). Recent experience of art. 24 n.º 5 b) required from
three years after entry into force. -/
def examiner5RecentFrom : Date := plusYears entryIntoForce 3

/-- Source: DL 17-A/2004 [decreto] art. 24 n.º 6 (vigor 1900-01-01). Recent experience does not apply to INAC staff
and may be waived exceptionally for others. -/
def recentExperienceApplies (inacStaff exceptionalWaiver : Bool) : Bool := !inacStaff && !exceptionalWaiver

/-- Source: DL 17-A/2004 [decreto] art. 24 n.º 4 (vigor 1900-01-01). Practical-exam examiner for maintenance
licences: licence of equal or higher scope, monitor qualification for the same qualification, and ≥ 2 training
cycles as monitor in the 3 preceding years (subject to n.º 6 and art. 33 n.º 5). -/
def maintPracticalExaminerEligible (licenceScopeOk monitorSame : Bool) (cyclesLast3Years : Nat)
    (inacStaff waiver : Bool) (application : Date) : Bool :=
  licenceScopeOk && monitorSame &&
  (decide (cyclesLast3Years ≥ 2) || !recentExperienceApplies inacStaff waiver ||
    decide (application < examiner4RecentFrom))

/-- Readings of art. 24 n.º 5 a). -/
inductive Ex5Reading | wide | narrow
  deriving DecidableEq, Repr

/-- Source: DL 17-A/2004 [decreto] art. 24 n.º 5 (vigor 1900-01-01). Examiner for trainer authorizations: title
(trainer authorization or licence of equal/higher scope, with monitor qualification — see readings) and ≥ 60 hours
of training experience in the 2 preceding years (subject to n.º 6 and art. 33 n.º 6). -/
def trainerExaminerEligible (rd : Ex5Reading) (trainerAuth licenceScopeOk monitorSame : Bool) (hoursLast2Years : Nat)
    (inacStaff waiver : Bool) (application : Date) : Bool :=
  let title := match rd with
    | .wide => (trainerAuth || licenceScopeOk) && monitorSame
    | .narrow => trainerAuth || (licenceScopeOk && monitorSame)
  title && (decide (hoursLast2Years ≥ 60) || !recentExperienceApplies inacStaff waiver ||
    decide (application < examiner5RecentFrom))

theorem examiner5_readings_differ :
    trainerExaminerEligible .narrow true false false 60 false false ⟨2010, 1, 1⟩ = true ∧
    trainerExaminerEligible .wide true false false 60 false false ⟨2010, 1, 1⟩ = false := by decide

/-! ## Art. 25–27 — training organisations -/

/-- Source: DL 17-A/2004 [decreto] art. 25 n.º 1, 4 e 5 (vigor 1900-01-01). An organisation training exclusively for
PPL licences/ratings needs INAC authorization and registration, applied for before it starts operating; INAC may
suspend or cancel it when maintenance requirements fail. -/
def pplOrgMayOperate (authorizedAndRegistered appliedBeforeStart suspendedOrCancelled : Bool) : Bool :=
  authorizedAndRegistered && appliedBeforeStart && !suspendedOrCancelled

/-- Source: DL 17-A/2004 [decreto] art. 25 n.º 6 (vigor 1900-01-01). Individual training records are kept 10 years
(same period in art. 26 n.º 11 and art. 27 n.º 10). -/
def recordMayBeDiscarded (training today : Date) : Bool := decide (plusYears training 10 ≤ today)

inductive TrainingOrg | flight | typeRating
  deriving DecidableEq, Repr

inductive Course26
  | pilotOrFeLicence | classOrTypeRatingForLicence | instrument | mcc | mccInstructor | flightInstructor
  | simulatorInstructor | feInstructor | typeRating | typeRatingInstructor | specificProgramme
  deriving DecidableEq, Repr

/-- Source: DL 17-A/2004 [decreto] art. 26 n.º 1–3 (vigor 1900-01-01). Courses a certified flight training
organisation (n.º 2) or type-rating training organisation (n.º 3) may give. -/
def mayTeach : TrainingOrg → Course26 → Bool
  | .flight, c => c ∈ [.pilotOrFeLicence, .classOrTypeRatingForLicence, .instrument, .mcc, .mccInstructor,
      .flightInstructor, .simulatorInstructor, .feInstructor]
  | .typeRating, c => c ∈ [.typeRating, .mcc, .mccInstructor, .typeRatingInstructor, .simulatorInstructor,
      .specificProgramme]

theorem only_fto_licences : mayTeach .typeRating .pilotOrFeLicence = false ∧ mayTeach .flight .pilotOrFeLicence = true :=
  by decide

/-- Source: DL 17-A/2004 [decreto] art. 26 n.º 8–9 (vigor 1900-01-01). Certificate validity: 1 year at issue, each
revalidation 3 years, but 1 year for flight training organisations seated outside JAA member countries
(INAC may still reduce it, n.º 10). -/
def orgCertExpiry (kind : TrainingOrg) (nonJaa : Bool) (issue : Date) (revalidations : Nat) : Date :=
  let step := if kind == .flight && nonJaa then 1 else 3
  plusYears issue (1 + step * revalidations)

/-- Source: DL 17-A/2004 [decreto] art. 26 n.º 7 (vigor 1900-01-01). Certification needs inspection, adequate
financial capacity and the approved manuals and quality system (n.º 6). -/
def orgCertifiable (inspectionOk financialCapacity manualsAndQuality : Bool) : Bool :=
  inspectionOk && financialCapacity && manualsAndQuality

theorem nonJaa_fto_shorter (issue : Date) (n : Nat) (h : n ≥ 1) :
    (orgCertExpiry .flight true issue n).y < (orgCertExpiry .flight false issue n).y := by
  simp [orgCertExpiry, plusYears]; omega

/-- Source: DL 17-A/2004 [decreto] art. 27 n.º 2–3 (vigor 1900-01-01). A certified maintenance training organisation
may give basic/type training and train trainers and monitors, and, by INAC delegation, examine students (its own or
from non-certified courses) and issue certificates. -/
def maintOrgMayExamine (certified inacDelegation : Bool) : Bool := certified && inacDelegation

/-- Source: DL 17-A/2004 [decreto] art. 27 n.º 7–8 (vigor 1900-01-01). Certificate after inspection and financial
capacity, valid 1 year, revalidable (revalidation period not fixed by the article: parameter). -/
def maintOrgCertExpiry (issue : Date) (revalPeriodYears revalidations : Nat) : Date :=
  plusYears issue (1 + revalPeriodYears * revalidations)

/-! ## Art. 28 index, art. 29 — accessory sanctions, art. 30 — seizure -/

/-- Source: DL 17-A/2004 [decreto] art. 28 n.º 1–3 (vigor 2004-08-24). The offences of art. 28, by número and alínea
(n.º 1 very serious a)–u) without k); n.º 2 serious a)–d); n.º 3 light). Used only as the index of arts. 29–30. -/
inductive Offence
  | vg (alinea : Char)
  | grave (alinea : Char)
  | leve (alinea : Char)
  deriving DecidableEq, Repr

inductive Accessory | interdiction | suspension
  deriving DecidableEq, Repr

/-- Source: DL 17-A/2004 [decreto] art. 29 n.º 1–2 (vigor 2004-08-24). Accessory sanction INAC may add and its maximum
in months: n.º 1 a), m), o) interdiction ≤ 24; other n.º 1 alíneas suspension ≤ 24; n.º 2 a), c), d) suspension ≤ 12;
n.º 2 b) suspension ≤ 6; light offences none. -/
def accessory : Offence → Option (Accessory × Nat)
  | .vg c => if c = 'a' ∨ c = 'm' ∨ c = 'o' then some (.interdiction, 24) else some (.suspension, 24)
  | .grave c => if c = 'b' then some (.suspension, 6) else some (.suspension, 12)
  | .leve _ => none

/-- Source: DL 17-A/2004 [decreto] art. 30 (vigor 1900-01-01). Precautionary seizure of licences only for offences of
art. 28 n.ºs 1–2, until the end of the proceedings and at most 12 months. -/
def seizureLawful (o : Offence) (months : Nat) (proceedingsOpen : Bool) : Bool :=
  match o with
  | .leve _ => false
  | _ => proceedingsOpen && decide (months ≤ 12)

/-- Finding that depends on the reading: if the one-year limit of art. 30 is the same for every
offence, for art. 28 n.º 2 b) the seizure may last 12 months, twice the 6-month maximum suspension.
No defect if proportionality limits the seizure to the sanction that can follow. -/
theorem seizure_exceeds_max_sanction :
    seizureLawful (.grave 'b') 12 true = true ∧ accessory (.grave 'b') = some (.suspension, 6) := by decide

/-- For very serious offences the seizure never exceeds the accessory maximum. -/
theorem vg_seizure_within_sanction (c : Char) (m : Nat) (h : seizureLawful (.vg c) m true = true) :
    ∃ k s, accessory (.vg c) = some (k, s) ∧ m ≤ s := by
  simp [seizureLawful] at h
  by_cases hc : c = 'a' ∨ c = 'm' ∨ c = 'o'
  · exact ⟨.interdiction, 24, by simp [accessory, hc], by omega⟩
  · exact ⟨.suspension, 24, by simp [accessory, hc], by omega⟩

/-! ## Art. 31–32 — transitional rules -/

/-- Source: DL 17-A/2004 [decreto] art. 31 (vigor 1900-01-01). Training begun before entry into force under the rules
accepted by INAC counts if training and tests end within three years of publication. -/
def trainingDeadline31 : Date := plusYears publication 3

/-- Source: DL 17-A/2004 [decreto] art. 31 (vigor 1900-01-01). Validity of earlier training for the new titles. -/
def earlierTrainingCounts (started finished : Date) (compliantAtStart : Bool) : Bool :=
  decide (started < entryIntoForce) && compliantAtStart && decide (finished ≤ trainingDeadline31)

theorem trainingDeadline31_eq : trainingDeadline31 = ⟨2007, 1, 16⟩ := rfl

inductive Regime | previous | thisAct
  deriving DecidableEq, Repr

/-- Source: DL 17-A/2004 [decreto] art. 32 n.º 1–3 (vigor 1900-01-01). Rules for revalidating/renewing a title
existing at entry into force: a valid title keeps its scope and the new rules apply to its revalidation (n.º 1);
an invalid one may be renewed under the rules of its first issue if requested within one year of entry into force
(n.º 2), with later renewals under this act (n.º 3); `none` = no transitional right (request too late). -/
def renewalRegime (validAtEntry firstRenewal : Bool) (request : Date) : Option Regime :=
  if validAtEntry then some .thisAct
  else if !firstRenewal then some .thisAct
  else if decide (request ≤ plusYears entryIntoForce 1) then some .previous
  else none

/-- Source: DL 17-A/2004 [decreto] art. 32 n.º 5 (vigor 1900-01-01). Applications filed up to the publication date are
decided under the rules in force when filed. -/
def applicationRegime (filed : Date) : Regime :=
  if decide (filed ≤ publication) then .previous else .thisAct

/-- Source: DL 17-A/2004 [decreto] art. 32 n.º 4 (vigor 1900-01-01). Technicians authorized to certify maintenance at
publication may request a maintenance licence with the same scope as their authorization. -/
def conversionScope (authorizedAtPublication : Bool) (authScope : MaintLicence) : Option MaintLicence :=
  if authorizedAtPublication then some authScope else none

/-- No day falls between the old-rules window of art. 32 n.º 5 and the entry into force. -/
theorem no_gap_publication_entry (d : Date) (h : publication < d) (h2 : d < entryIntoForce) : False := by
  rw [entryIntoForce_eq] at h2
  change Date.key publication < Date.key d at h
  change Date.key d < Date.key ⟨2004, 1, 17⟩ at h2
  simp only [Date.key, publication] at h h2; omega

/-- Source: DL 17-A/2004 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Trainer authorization applicants need a
pedagogical certificate and adequate knowledge (curricular analysis and INAC test); the certificate is required only
from one year after entry into force (art. 33 n.º 4). -/
def trainerAuthEligible (pedagogicalCertificate knowledgeTestPassed : Bool) (application : Date) : Bool :=
  (pedagogicalCertificate || decide (application < plusYears entryIntoForce 1)) && knowledgeTestPassed

/-- The pedagogical certificate of art. 23 n.º 3 bites only from one year after entry into force (art. 33 n.º 4). -/
theorem trainer_cap_waived_first_year :
    trainerAuthEligible false true ⟨2004, 6, 1⟩ = true ∧ trainerAuthEligible false true ⟨2005, 1, 17⟩ = false := by
  decide

end Law.Acts.DL_17_A_2004.P007
