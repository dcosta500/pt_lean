import Law.Common

/-!
# Decreto 39987/1954 — Regulamento do Código da Estrada (1954), batch 014

## Articles formalized ([decreto])
31 (vehicles admitted to paid driving instruction, fine 200$), 32 (bicycles: capacity by pedal pairs,
95 fons exhaust-noise ceiling, trailer ≤ 70 cm, fines 200$ / 100$), 37 (registration plates: height, colours,
rear layout by plate size, fine 100$), 39 (medical inspection: day-25 deadline, late fee 100$, guia rules,
10 working days of justification, 2-day periods, junta médica triggers), 40 (unfitness: visual acuity,
visual field, hearing; judgment grounds as inputs), 41 (tolerances by driver category, junta médica +
psicotécnico list, monocular conditions), 48 (driving schools: alvará name, classroom area/volume per student,
≥ 2 vehicles per class, fines, disciplinary frame), 44 (driving test: exam vehicles, motorcycle 250 cm³ rule,
objective failure causes), 45 (seizure of licences: 24 h, 5 / 10 / 30-day periods, psicotécnico after ≥ 3 months),
47 (correspondence rules, 60-day archiving, single consolidated licence numbered after the oldest, forms tables).

## Triaged
Art. 49 (transitional rules, all spent by 1 July 1955).

## Modelling choices and readings
* Fines in escudos (`Escudos := Nat`); 1954 amounts are kept as written, no conversion.
* Visual acuity in tenths (0–10); hearing as the distance (dm) at which whispered voice is heard
  (art. 40 h) equates acuity 1/2 with whispered voice at 3 m).
* Art. 40 e) "abaixo de 8/10 em cada olho, ou 7/10 ou 6/10 num com 9/10 ou 10/10, respectivamente, noutro":
  read as the admitted pairs {≥8,≥8}, {≥7,≥9}, {≥6,≥10}. The literal alternative "unfit only if both eyes are
  below 8/10" would make the 7/9 and 6/10 clauses idle, so it is rejected (`vision_exceptions_needed`).
* Art. 41 last paragraph: an eye with ≤ 1/10 is "monocular"; monocular candidates then fall under n.º 2
  (junta + psicotécnico) and n.º 3 a) (useful eye ≥ 8/10, or 10/10 if corrected; loss ≥ 1 year; 50 km/h;
  3-yearly review; fixed windscreen).
* Art. 39 n.º 2: the request is dated within the month before the one in which the certificate is due; the last
  working day of that month and the holiday calendar are inputs. "até às 12 horas" = hour < 12.
* Art. 41 n.º 1 limb/spine tolerances depend on "potência funcional suficiente", "presa suficiente",
  "eficientemente adaptado": Bool inputs. Art. 40 a)–d), g), i), j) and the open clause are Bool inputs.
* The labels follow the DB: the article labelled 48 sits in Secção II between arts. 41 and 44 and is the
  driving-school article to which art. 49 n.º 3 refers as "artigo 43.º" (DB label artefact, not a finding).

## Notes (not findings)
* Art. 31 n.º 7 fines only breaches of n.º 2 and n.º 6; breaches of n.º 3–5 (body, seats, weight, cm³) carry no
  fine in this article (`fine31_misses_body_rules`); n.º 1 still bars their use, so it is an enforcement gap only.
* Art. 44 n.º 1 requires exam cars to meet only art. 31 n.º 2 a) and n.º 3–4: an exam car need not have dual
  controls (`exam_car_without_dual_controls`). Deliberate.
* Art. 39 n.º 2: "até ao dia 25" (guia unless certificate within 2 days) and "entre o dia 25 e as 12 horas…"
  (guia always) overlap on day 25 if "entre" is inclusive (`guia_readings_differ_only_day25`); immaterial since
  the certificate is then issued within 2 days anyway.
* Art. 37 n.º 4 says painted numbers are white on black without excepting provisional / diplomatic colours of
  n.º 3; read as the general case.
* Art. 41: a 7/10 + 2/10 candidate passes unconditionally, 7/10 + 1/10 (monocular) fails, 9/10 + 1/10 passes
  only with the monocular restrictions (`vision_cliff_bad_eye`). Intended design.
* Art. 41 n.º 1 b) "pesados, com excepção dos referidos na alínea e)" (tractors) is a dangling exclusion; harmless.
* Quadro n.º 9 (instruction plate) and the plate models of art. 37 are not in the DB text; dimensions left out.

## Findings
None.

## Left out
Form-filling and paper rules of art. 47 n.º 1–3, 6–7 beyond the counts; DGTT discretion (art. 48 n.º 5 equipment,
n.º 6 exact vehicle number); content of the technical test (art. 44 n.º 4–5); commission composition (art. 45 n.º 3).
-/

namespace Law.Acts.Decreto_39987_1954.P014

open Law

abbrev Escudos := Nat

/-! ## Art. 31 — vehicles for paid instruction -/

inductive InstrKind | ligeiro | pesadoPassageiros | pesadoCarga | motociclo | motocicloComCarro
  deriving DecidableEq, Repr

def InstrKind.isCar : InstrKind → Bool
  | .ligeiro | .pesadoPassageiros | .pesadoCarga => true
  | _ => false

structure InstrVehicle where
  kind : InstrKind
  parkBrakeForInstructor : Bool
  dualControls : Bool      -- direcção, travão de serviço, engate, acelerador
  twoMirrors : Bool
  twoWipers : Bool
  closedBody : Bool        -- caixa / cabina fechada
  seats : Nat
  grossKg : Nat
  lengthCm : Nat
  widthCm : Nat
  cc : Nat
  instructionPlates : Bool -- front and rear «Instrução» plate (quadro n.º 9)
  deriving Repr

/-- Source: Decreto 39987/1954 [decreto] art. 31 n.º 2 (vigor 1975-01-19). Cars: instructor's parking brake, dual controls, two mirrors, two wipers. -/
def equipmentOk (v : InstrVehicle) : Bool :=
  !v.kind.isCar || (v.parkBrakeForInstructor && v.dualControls && v.twoMirrors && v.twoWipers)

/-- Source: Decreto 39987/1954 [decreto] art. 31 n.º 3 (vigor 1975-01-19). Body, seat, weight, size and cm³ minima by kind (n.º 3–5). -/
def bodyOk (v : InstrVehicle) : Bool :=
  match v.kind with
  | .ligeiro => v.closedBody && 5 ≤ v.seats
  | .pesadoPassageiros => v.closedBody && 28 ≤ v.seats
  | .pesadoCarga => v.closedBody && 8000 ≤ v.grossKg && 700 ≤ v.lengthCm && 220 ≤ v.widthCm
  | .motociclo => 120 ≤ v.cc
  | .motocicloComCarro => 350 ≤ v.cc

/-- Source: Decreto 39987/1954 [decreto] art. 31 n.º 1 (vigor 1975-01-19). Only vehicles meeting n.º 2–6 may be used in paid instruction. -/
def admittedForInstruction (v : InstrVehicle) : Bool :=
  equipmentOk v && bodyOk v && v.instructionPlates

/-- Source: Decreto 39987/1954 [decreto] art. 31 n.º 7 (vigor 1975-01-19). Fine 200$ for breach of n.º 2 or n.º 6. -/
def fine31 (v : InstrVehicle) : Escudos :=
  if equipmentOk v && v.instructionPlates then 0 else 200

/-- A light car with only four seats is barred from instruction, yet art. 31 n.º 7 sets no fine for it. -/
theorem fine31_misses_body_rules :
    ∃ v : InstrVehicle, admittedForInstruction v = false ∧ fine31 v = 0 :=
  ⟨⟨.ligeiro, true, true, true, true, true, 4, 0, 0, 0, 0, true⟩, by decide, by decide⟩

/-! ## Art. 32 — bicycles -/

/-- Source: Decreto 39987/1954 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Capacity of a bicycle = number of pedal pairs. -/
def bicycleCapacity (pedalPairs : Nat) : Nat := pedalPairs

/-- Source: Decreto 39987/1954 [decreto] art. 32 n.º 2 (vigor 1900-01-01). Auxiliary-engine exhaust ≤ 95 fons at 10 m, full throttle; fine 200$. -/
def noiseFine (fonsAt10m : Nat) : Escudos := if fonsAt10m ≤ 95 then 0 else 200

structure BikeTrailer where
  balancedCoupling : Bool
  noWeightOnBicycle : Bool    -- b): no load on the bicycle; single axle: centre of gravity over the axle
  widthWithLoadCm : Nat
  redLightAndReflectorIfHidden : Bool
  loadKg : Nat

/-- Source: Decreto 39987/1954 [decreto] art. 32 n.º 3 (vigor 1900-01-01). Trailer for the 50 kg payload on a two-wheel bicycle: a)–d), width ≤ 70 cm. -/
def trailerOk (t : BikeTrailer) : Bool :=
  t.loadKg ≤ 50 && t.balancedCoupling && t.noWeightOnBicycle && t.widthWithLoadCm ≤ 70 &&
    t.redLightAndReflectorIfHidden

/-- Source: Decreto 39987/1954 [decreto] art. 32 n.º 3 (vigor 1900-01-01). Fine 100$ for breach of n.º 3. -/
def trailerFine (t : BikeTrailer) : Escudos := if trailerOk t then 0 else 100

/-! ## Art. 37 — registration plates -/

inductive Colour | black | white | red
  deriving DecidableEq, Repr

inductive PlateStatus | ordinary | provisional | diplomatic
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 37 n.º 2 (vigor 1900-01-01). (background, characters): black/white; provisional red/white; diplomatic white/red (n.º 3). -/
def plateColours : PlateStatus → Colour × Colour
  | .ordinary => (.black, .white)
  | .provisional => (.red, .white)
  | .diplomatic => (.white, .red)

/-- Source: Decreto 39987/1954 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Plate height above ground ≥ 25 cm front, ≥ 30 cm rear. -/
def plateHeightOk (frontCm rearCm : Nat) : Bool := 25 ≤ frontCm && 30 ≤ rearCm

inductive RearLayout | oneLine | lettersAbove
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 37 n.º 2 (vigor 1900-01-01). Rear car plate 52×12 cm: letters on the digit line; 34×23 cm: letters above. -/
def rearLayout (wCm hCm : Nat) : Option RearLayout :=
  if wCm = 52 ∧ hCm = 12 then some .oneLine
  else if wCm = 34 ∧ hCm = 23 then some .lettersAbove
  else none

/-- Source: Decreto 39987/1954 [decreto] art. 37 n.º 5 (vigor 1900-01-01). Any breach of art. 37: fine 100$. -/
def plateFine (st : PlateStatus) (colours : Colour × Colour) (frontCm rearCm : Nat) (otherwiseOk : Bool) :
    Escudos :=
  if colours = plateColours st ∧ plateHeightOk frontCm rearCm = true ∧ otherwiseOk = true then 0 else 100

theorem plate_colours_distinct : ∀ a b, plateColours a = plateColours b → a = b := by
  intro a b; cases a <;> cases b <;> decide

/-! ## Art. 39 — medical inspection procedure -/

inductive ReqWindow | onTime | late | tooLate
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Request day/hour in the month before the certificate is due: ≤ day 25, before 12h of the last working day, or after. -/
def window (lastWorkingDay day hour : Nat) : ReqWindow :=
  if day ≤ 25 then .onTime
  else if day < lastWorkingDay ∨ (day = lastWorkingDay ∧ hour < 12) then .late
  else .tooLate

/-- Source: Decreto 39987/1954 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Additional fee 100$ for any request after day 25. -/
def lateFee (lastWorkingDay day hour : Nat) : Escudos :=
  if window lastWorkingDay day hour = .onTime then 0 else 100

/-- Source: Decreto 39987/1954 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Guia: on time unless the certificate can be issued within 2 days; late: always; after 12h of the last working day: never. -/
def guiaIssued (lastWorkingDay day hour : Nat) (certWithin2Days : Bool) : Bool :=
  match window lastWorkingDay day hour with
  | .onTime => !certWithin2Days
  | .late => true
  | .tooLate => false

/-- Alternative reading: "entre o dia 25" inclusive, so a day-25 request always gets the guia. -/
def guiaIssuedInclusive (lastWorkingDay day hour : Nat) (certWithin2Days : Bool) : Bool :=
  if day = 25 then true else guiaIssued lastWorkingDay day hour certWithin2Days

theorem guia_readings_differ_only_day25 (L d h : Nat) (c : Bool) :
    guiaIssued L d h c ≠ guiaIssuedInclusive L d h c ↔ d = 25 ∧ c = true := by
  unfold guiaIssuedInclusive guiaIssued window
  by_cases hd : d = 25
  · subst hd; cases c <;> simp
  · simp [hd]

theorem tooLate_no_guia_but_fee (L d h : Nat) (c : Bool) (hw : window L d h = .tooLate) :
    guiaIssued L d h c = false ∧ lateFee L d h = 100 := by
  simp [guiaIssued, lateFee, hw]

def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !holiday t

def nextWorkingFrom (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | f + 1 => if isWorkingDay holiday t then t else nextWorkingFrom holiday (t.addDays 1) f

def addWorkingDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextWorkingFrom holiday ((addWorkingDays holiday t k).addDays 1) 366

/-- Source: Decreto 39987/1954 [decreto] art. 39 n.º 2 (vigor 1900-01-01). The guia justifies non-renewal of the licence up to 10 working days after the inspection date it names. -/
def guiaJustifies (holiday : Date → Bool) (inspectionDate today : Date) : Bool :=
  decide (today ≤ addWorkingDays holiday inspectionDate 10)

/-- Source: Decreto 39987/1954 [decreto] art. 39 n.º 7 (vigor 1900-01-01). Certificate within 2 days of the inspection (n.º 8: notice of failure to the DGS also within 2 days). -/
def certificateInTime (daysAfterInspection : Nat) : Bool := daysAfterInspection ≤ 2

/-- Source: Decreto 39987/1954 [decreto] art. 39 n.º 4 (vigor 1900-01-01). Junta médica when the candidate declares a prior failure, or (n.º 6) the examiner has doubts. -/
def juntaRequired (declaredPriorFailure examinerDoubts : Bool) : Bool :=
  declaredPriorFailure || examinerDoubts

/-- Source: Decreto 39987/1954 [decreto] art. 39 n.º 9 (vigor 1900-01-01). Psychotechnical exam in the art. 41 n.º 2 cases or when the junta finds vehicle adaptation or a practical test necessary. -/
def psychotechRequested (art41n2Case juntaAdaptationOrPractical : Bool) : Bool :=
  art41n2Case || juntaAdaptationOrPractical

/-! ## Art. 40 / 41 — fitness, tolerances -/

/-- Source: Decreto 39987/1954 [decreto] art. 40 e) (vigor 1900-01-01). Corrected acuity (tenths) is sufficient: ≥8/≥8, ≥7/≥9 or ≥6/10. -/
def visionStandard (a b : Nat) : Bool :=
  (8 ≤ a && 8 ≤ b) || (7 ≤ a && 9 ≤ b) || (9 ≤ a && 7 ≤ b) || (6 ≤ a && 10 ≤ b) || (10 ≤ a && 6 ≤ b)

theorem visionStandard_symm (a b : Nat) : visionStandard a b = visionStandard b a := by
  unfold visionStandard
  cases (8 ≤ a : Bool) <;> cases (8 ≤ b : Bool) <;> cases (7 ≤ a : Bool) <;> cases (9 ≤ b : Bool) <;>
    cases (9 ≤ a : Bool) <;> cases (7 ≤ b : Bool) <;> cases (6 ≤ a : Bool) <;> cases (10 ≤ b : Bool) <;>
    cases (10 ≤ a : Bool) <;> cases (6 ≤ b : Bool) <;> rfl

theorem visionStandard_mono (a b a' b' : Nat) (ha : a ≤ a') (hb : b ≤ b')
    (h : visionStandard a b = true) : visionStandard a' b' = true := by
  simp only [visionStandard, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-- The 7/9 and 6/10 clauses matter: under "unfit only if both eyes < 8/10", 9/10 + 1/10 would pass. -/
theorem vision_exceptions_needed : visionStandard 9 1 = false ∧ visionStandard 9 7 = true := by decide

/-- Source: Decreto 39987/1954 [decreto] art. 40 h) (vigor 1900-01-01). Hearing below 1/2 (whispered voice at 3 m) in either ear is unfitting; prostheses ignored. -/
def hearingStandard (leftDm rightDm : Nat) : Bool := 30 ≤ leftDm && 30 ≤ rightDm

structure Candidate where
  acuityL : Nat            -- tenths, after tolerated correction
  acuityR : Nat
  corrected : Bool         -- lenses needed
  hearingL : Nat           -- whispered voice, dm, without prosthesis
  hearingR : Nat
  hearingBinaural : Nat
  fieldDeg : Nat           -- horizontal binocular field
  otherGround : Bool       -- a)–d), f) other items, g), i), j) or the open clause (judgment)

/-- Source: Decreto 39987/1954 [decreto] art. 40 f) (vigor 1900-01-01). Unfit on the grounds of art. 40 (field < 150° included), before tolerances. -/
def unfit40 (c : Candidate) : Bool :=
  !visionStandard c.acuityL c.acuityR || !hearingStandard c.hearingL c.hearingR || c.fieldDeg < 150 ||
    c.otherGround

/-- Source: Decreto 39987/1954 [decreto] art. 40 (vigor 1900-01-01). Correction allowed under e) must be recorded on the certificate and the licence. -/
def lensesOnLicence (c : Candidate) : Bool := c.corrected

inductive DriverCat | ligeiro | pesado | motociclo | ligeiroProfissional | tractor
  deriving DecidableEq, Repr

inductive Tolerance
  | threeFingers | handProsthesis | syndactyly | twoFingersNoThumb | legAdapted | toes | spine
  | hearingReduced | deafOneEar | vision62 | monocular
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Which tolerances exist for each category (a) ligeiros, b) pesados, c) motociclos, d) profissionais, e) tractores). -/
def tolerated : DriverCat → Tolerance → Bool
  | .ligeiro, t => t ∈ [.threeFingers, .handProsthesis, .syndactyly, .legAdapted, .spine, .hearingReduced,
      .deafOneEar, .vision62, .monocular]
  | .pesado, t => t ∈ [.twoFingersNoThumb, .syndactyly, .toes]
  | .motociclo, t => t ∈ [.threeFingers, .syndactyly, .toes, .spine, .hearingReduced, .deafOneEar,
      .vision62, .monocular]
  | .ligeiroProfissional, t => t ∈ [.twoFingersNoThumb, .syndactyly, .toes]
  | .tractor, t => t ∈ [.threeFingers, .handProsthesis, .syndactyly, .toes, .hearingReduced, .deafOneEar,
      .vision62, .monocular]

/-- Source: Decreto 39987/1954 [decreto] art. 41 n.º 2 (vigor 1900-01-01). Tolerances requiring junta médica preceded by psychotechnical exam (dispensable for deafness). -/
def needsJunta : DriverCat → Tolerance → Bool
  | .ligeiro, t => t ∈ [.handProsthesis, .legAdapted, .spine, .deafOneEar, .monocular]
  | .motociclo, t => t ∈ [.spine, .deafOneEar, .monocular]
  | .tractor, t => t ∈ [.handProsthesis, .monocular]
  | _, _ => false

def psychotechDispensable (t : Tolerance) : Bool := t == .deafOneEar

/-- Every n.º 2 case is a tolerance actually granted by n.º 1 for that category. -/
theorem junta_cases_are_tolerances : ∀ c t, needsJunta c t = true → tolerated c t = true := by
  intro c t; cases c <;> cases t <;> decide

/-- Heavy and professional drivers have no vision or hearing tolerance at all. -/
theorem no_sensory_tolerance_pro :
    ∀ c t, (c = .pesado ∨ c = .ligeiroProfissional) →
      t ∈ [Tolerance.hearingReduced, .deafOneEar, .vision62, .monocular] → tolerated c t = false := by
  intro c t hc ht
  rcases hc with rfl | rfl <;> cases t <;> simp_all [tolerated]

/-- Source: Decreto 39987/1954 [decreto] art. 41 n.º 1 (vigor 1900-01-01). An eye with ≤ 1/10 counts as having no vision. -/
def isMonocular (a b : Nat) : Bool := a ≤ 1 || b ≤ 1

/-- Source: Decreto 39987/1954 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Binocular tolerance: ≥ 6/10 in one eye and ≥ 2/10 in the other. -/
def vision62 (a b : Nat) : Bool := (6 ≤ a && 2 ≤ b) || (2 ≤ a && 6 ≤ b)

structure MonocularFacts where
  ophthalmologicalExamDone : Bool
  lossDate : Date
  examDate : Date
  sensesNormal : Bool      -- luminous / chromatic sense, field, depth (4.º)

/-- Source: Decreto 39987/1954 [decreto] art. 41 n.º 3 a) (vigor 1900-01-01). Monocular conditions: exam, loss ≥ 1 year old, useful eye ≥ 8/10 (10/10 if corrected), normal senses. -/
def monocularConditionsMet (usefulEye : Nat) (corrected : Bool) (m : MonocularFacts) : Bool :=
  m.ophthalmologicalExamDone &&
    decide ((⟨m.lossDate.y + 1, m.lossDate.m, m.lossDate.d⟩ : Date) ≤ m.examDate) &&
    (if corrected then 10 ≤ usefulEye else 8 ≤ usefulEye) && m.sensesNormal

structure Restrictions where
  maxKmh : Option Nat
  reviewYears : Option Nat
  fixedWindscreenOnly : Bool
  juntaAndPsychotech : Bool
  deriving DecidableEq, Repr

def noRestrictions : Restrictions := ⟨none, none, false, false⟩

/-- Source: Decreto 39987/1954 [decreto] art. 41 n.º 3 a) (vigor 1900-01-01). Vision outcome (arts. 40 e) and 41): `none` = unfit; otherwise restrictions (monocular: 50 km/h, junta review every 3 years, fixed windscreen). -/
def visionOutcome (cat : DriverCat) (a b : Nat) (corrected : Bool) (m : MonocularFacts) : Option Restrictions :=
  if visionStandard a b then some noRestrictions
  else if tolerated cat .vision62 && vision62 a b && !isMonocular a b then some noRestrictions
  else if tolerated cat .monocular && isMonocular a b &&
      monocularConditionsMet (max a b) corrected m then
    some ⟨some 50, some 3, true, true⟩
  else none

def sampleMono : MonocularFacts := ⟨true, ⟨1950, 1, 1⟩, ⟨1955, 1, 1⟩, true⟩

/-- Cliff on the weak eye: 7+2 passes free, 7+1 fails, 9+1 passes only with the monocular restrictions. -/
theorem vision_cliff_bad_eye :
    visionOutcome .ligeiro 7 2 false sampleMono = some noRestrictions ∧
    visionOutcome .ligeiro 7 1 false sampleMono = none ∧
    visionOutcome .ligeiro 9 1 false sampleMono = some ⟨some 50, some 3, true, true⟩ := by
  decide

/-- Source: Decreto 39987/1954 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Hearing outcome: standard, or binaural ≥ 2 m / 3 m + 1 m, or one deaf ear with the other normal (ligeiros: steering position condition). -/
def hearingTolerated (cat : DriverCat) (l r bin : Nat) (steeringPositionOk : Bool) : Bool :=
  hearingStandard l r ||
    (tolerated cat .hearingReduced && (20 ≤ bin || (30 ≤ l && 10 ≤ r) || (10 ≤ l && 30 ≤ r))) ||
    (tolerated cat .deafOneEar && ((l = 0 && 30 ≤ r) || (r = 0 && 30 ≤ l)) &&
      (cat != .ligeiro || steeringPositionOk))

/-- Source: Decreto 39987/1954 [decreto] art. 41 n.º 3 b) (vigor 1900-01-01). Partial deafness (hearing passed only by tolerance) entails periodic medical review. -/
def partialDeafnessReview (l r : Nat) (passed : Bool) : Bool := passed && !hearingStandard l r

/-- Source: Decreto 39987/1954 [decreto] art. 41 n.º 3 c) (vigor 1900-01-01). Limb mutilation: one or more of prosthesis, adaptation, 50 km/h cap, review, other (chosen by the junta). -/
structure LimbConditions where
  prosthesis : Bool
  adaptation : Bool
  cap50 : Bool
  review : Bool
  other : Bool

/-! ## Art. 48 — driving schools -/

/-- Source: Decreto 39987/1954 [decreto] art. 48 n.º 4 (vigor 1900-01-01). The school's name must contain «Escola de Condução» (preceded or followed). -/
def schoolNameOk (name : String) : Bool := (name.splitOn "Escola de Condução").length > 1

/-- Source: Decreto 39987/1954 [decreto] art. 48 n.º 5 (vigor 1900-01-01). Classroom ≥ 1,25 m² and ≥ 3,5 m³ per student (dm² / dm³). -/
def classroomOk (areaDm2 volumeDm3 students : Nat) : Bool :=
  125 * students ≤ areaDm2 && 3500 * students ≤ volumeDm3

/-- Largest admissible class for a room. -/
def maxStudents (areaDm2 volumeDm3 : Nat) : Nat := min (areaDm2 / 125) (volumeDm3 / 3500)

theorem classroomOk_iff (A V s : Nat) : classroomOk A V s = true ↔ s ≤ maxStudents A V := by
  simp only [classroomOk, maxStudents, Bool.and_eq_true, decide_eq_true_eq, Nat.le_min]
  constructor
  · rintro ⟨h1, h2⟩
    exact ⟨(Nat.le_div_iff_mul_le (by decide)).2 (by rw [Nat.mul_comm]; exact h1),
           (Nat.le_div_iff_mul_le (by decide)).2 (by rw [Nat.mul_comm]; exact h2)⟩
  · rintro ⟨h1, h2⟩
    exact ⟨by have := (Nat.le_div_iff_mul_le (by decide)).1 h1; rw [Nat.mul_comm]; exact this,
           by have := (Nat.le_div_iff_mul_le (by decide)).1 h2; rw [Nat.mul_comm]; exact this⟩

/-- Source: Decreto 39987/1954 [decreto] art. 48 n.º 6 (vigor 1900-01-01). DGTT minimum is never below 2 vehicles per class taught; the school must reach it. -/
def fleetOk (dgttMinimum vehiclesInClass : Nat) : Bool :=
  max dgttMinimum 2 ≤ vehiclesInClass

/-- Source: Decreto 39987/1954 [decreto] art. 48 n.º 2 (vigor 1900-01-01). Fines: n.º 2 (student record copy) 1.000$, n.º 5 (premises) 5.000$, n.º 7 (statistics) 1.000$. -/
def schoolFine (breachN2 breachN5 breachN7 : Bool) : Escudos :=
  (if breachN2 then 1000 else 0) + (if breachN5 then 5000 else 0) + (if breachN7 then 1000 else 0)

inductive SchoolPenalty
  | warning
  | fine (escudos : Nat)
  | suspension (days : Nat)
  | permanentBan

/-- Source: Decreto 39987/1954 [decreto] art. 48 n.º 8 (vigor 1900-01-01). Disciplinary frame for directors/instructors: fine 1.000$–5.000$, suspension ≥ 30 days. -/
def penaltyLawful : SchoolPenalty → Bool
  | .warning => true
  | .fine e => 1000 ≤ e && e ≤ 5000
  | .suspension d => 30 ≤ d
  | .permanentBan => true

/-! ## Art. 44 — driving test -/

/-- Source: Decreto 39987/1954 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Exam car: instructor's parking brake (art. 31 n.º 2 a)) and art. 31 n.º 3–4. -/
def examCarOk (v : InstrVehicle) : Bool := v.kind.isCar && v.parkBrakeForInstructor && bodyOk v

theorem exam_car_without_dual_controls :
    ∃ v, examCarOk v = true ∧ admittedForInstruction v = false :=
  ⟨⟨.ligeiro, true, false, true, true, true, 5, 0, 0, 0, 0, true⟩, by decide, by decide⟩

/-- Source: Decreto 39987/1954 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Motorcycle exam ≥ 250 cm³; a smaller one only on request, then the licence is capped at that cm³ (`some cap`). `none` in the outer option = exam not admissible. -/
def motoExam (examCc : Nat) (requestedSmaller : Bool) : Option (Option Nat) :=
  if 250 ≤ examCc then some none
  else if requestedSmaller then some (some examCc) else none

theorem motoExam_cap_below_250 (cc : Nat) (cap : Nat) (h : motoExam cc true = some (some cap)) :
    cap = cc ∧ cc < 250 := by
  unfold motoExam at h
  by_cases hc : 250 ≤ cc
  · simp [hc] at h
  · simp [hc] at h; omega

structure TestRun where
  hitObstacle : Bool
  rampAttemptsNeeded : Option Nat   -- none = never started on the ramp
  rollbackCm : Nat
  stalls : Nat
  otherFault : Bool                 -- e)–h) and general imperícia / imprudência (judgment)

/-- Source: Decreto 39987/1954 [decreto] art. 44 n.º 3 (vigor 1900-01-01). Failure: obstacle, no ramp start within 3 attempts, rollback > 1 m, more than 3 stalls, or other fault. -/
def testFailed (r : TestRun) : Bool :=
  r.hitObstacle ||
    (match r.rampAttemptsNeeded with | none => true | some n => decide (3 < n)) ||
    decide (100 < r.rollbackCm) || decide (3 < r.stalls) || r.otherFault

/-! ## Art. 45 — seizure of licences -/

/-- Source: Decreto 39987/1954 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Seized licence sent to the DGTT within 24 hours. -/
def forwardedInTime (hoursAfterSeizure : Nat) : Bool := hoursAfterSeizure ≤ 24

/-- Source: Decreto 39987/1954 [decreto] art. 45 n.º 2 (vigor 1900-01-01). Written complaint within 5 days of seizure. -/
def complaintInTime (daysAfterSeizure : Nat) : Bool := daysAfterSeizure ≤ 5

/-- Source: Decreto 39987/1954 [decreto] art. 45 n.º 2 (vigor 1900-01-01). Interim guia valid 30 days for an art. 61 n.º 2 b) infraction without serious accident. -/
def interimGuiaDays (infractionB seriousAccident : Bool) : Option Nat :=
  if infractionB && !seriousAccident then some 30 else none

/-- Source: Decreto 39987/1954 [decreto] art. 45 n.º 4 (vigor 1900-01-01). Appeal to the Minister within 10 days of notification of the driving ban. -/
def appealInTime (daysAfterNotification : Nat) : Bool := daysAfterNotification ≤ 10

/-- Source: Decreto 39987/1954 [decreto] art. 45 n.º 5 (vigor 1900-01-01). Return after a b)/c) seizure of ≥ 3 months requires a psychotechnical exam paid by the driver. -/
def psychotechForReturn (infractionBorC : Bool) (seizureMonths : Nat) : Bool :=
  infractionBorC && 3 ≤ seizureMonths

/-! ## Art. 47 — paperwork -/

/-- Source: Decreto 39987/1954 [decreto] art. 47 n.º 5 (vigor 1900-01-01). Requests idle over 60 days through the applicant's inertia are archived without notice. -/
def archived (idleDays : Nat) (applicantsInertia : Bool) : Bool := applicantsInertia && 60 < idleDays

/-- Source: Decreto 39987/1954 [decreto] art. 47 n.º 4 (vigor 1900-01-01). Several licences merge into one bearing the number of the oldest; licences given as (issue date, number). -/
def consolidatedNumber (l : List (Date × Nat)) : Option Nat :=
  (l.foldl (fun acc p => match acc with
    | none => some p
    | some q => if p.1.key < q.1.key then some p else some q) none).map (·.2)

/-- Source: Decreto 39987/1954 [decreto] art. 47 n.º 6 (vigor 1900-01-01). Forms (model, quantity) per procedure, a)–c) and g). -/
def formsFor : Char → List (String × Nat)
  | 'a' => [("762", 1), ("767", 4), ("768", 2), ("769", 2)]
  | 'b' => [("844", 1), ("845", 4), ("846", 2), ("847", 2)]
  | 'c' => [("848", 1), ("849", 4), ("850", 2), ("851", 2), ("852", 1)]
  | 'g' => [("769", 1), ("770", 1), ("771", 1), ("772", 1), ("773", 1), ("774", 3), ("775", 1)]
  | _ => []

/-- Source: Decreto 39987/1954 [decreto] art. 47 n.º 7 (vigor 1900-01-01). Medical-inspection forms: candidates 842/862/863/864, periodic 842-A/862/863-A/864. -/
def medicalForms (periodic : Bool) : List String :=
  if periodic then ["842-A", "862", "863-A", "864"] else ["842", "862", "863", "864"]

theorem consolidated_example :
    consolidatedNumber [(⟨1960, 5, 1⟩, 200), (⟨1950, 1, 1⟩, 100), (⟨1970, 1, 1⟩, 300)] = some 100 := by
  decide

end Law.Acts.Decreto_39987_1954.P014
