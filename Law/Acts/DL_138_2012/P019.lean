import Law.Common

/-!
# DL 138/2012 — driving-licence decree and Regulamento da Habilitação Legal para Conduzir (RHLC), batch 019

## Articles formalized
[decreto] 4 (exam providers; moped/≤ 50 cm3 exams only at IMT), 5 (10 % fee per booked practical test),
7 (one-year conformity period), 8 (old carta model for cartas issued up to 2013-01-02),
9 (validity and revalidation ages of older cartas, tractor titles before 1998-07-20),
10 (n.º 6-7: two-year retention of medical/psychological documents), 11 (exam vehicles licensed up to
2008-07-18 usable until 2013-09-30), 12 (new medical certificate two years after enrolment),
14-A (manual certificates, 72-hour transmission, language exemption), 16 (entry into force).
[anexo] (RHLC) 3 (vehicle categories and extensions), 5 (military/security-force certificates, two-year window),
7 (agricultural tractor licence categories I-III), 8 (international licence ≤ 1 year), 9 (learner licence),
10 (AM at 14-16, restriction 790), 12 (special authorisation ≤ 185 days per civil year),
13 (recognition of EU/EEA titles), 14 (exchange of foreign titles), 15 (60-day residence communication),
16 (validity periods), 17 (revalidation requirements).

## Triaged
[decreto] 6 (transitional moped-licence exam, spent with the new carta model of 2013-01-02),
[decreto] 15 (revocation list).

## Modelling choices and readings
* Ages are whole completed years (`Nat`); "maior de 25 / 21 anos" (anexo 3 n.º 4 e)) is read as "has completed".
* Masses in kg, lengths in decimetres, power in watts. "relação peso/potência ≤ 0,1 kW/kg" becomes
  `P_W ≤ 100 · m_kg`; "< 0,2 kW/kg" becomes `P_W < 200 · m_kg`.
* Dates use `Law.Date`; "n anos" is the same calendar day n years later (`addYears`), "seis meses" is the same
  day six months earlier (`subMonths`; day not normalised, immaterial for comparisons). Publication date
  2012-07-05 is from the DB header of the act; entry into force = publication + 120 days = 2012-11-02.
* Validity under anexo 16 is computed on ages (years) at the date of habilitation/revalidation.
  Anexo 16 n.º 2 b) "5 anos, quando o condutor perfizer 60" does not say whether the 5-year term is capped at
  70; both readings are encoded (`g1EndCapped`, `g1EndUncapped`) and `g1_readings_differ` shows the gap (a
  revalidation at 67 runs to 70 or to 72).
* Judgment elements ("motivo", "dúvida fundamentada", training attended, documents presented) are Bool inputs.
* Anexo 3 n.º 4: extensions are of *vehicles of the category* named, not of that category's own extensions;
  `extension_not_transitive` shows an A holder does not get agricultural type I although AM does. Read literally.

## Findings
1. Anexo 3 n.º 2 l): «D1 - veículos a motor concebidos e construídos para o transporte de um número de
   passageiros não superior a 16» has no lower bound (D has «superior a oito»). Every passenger-designed vehicle
   ≤ 8 m with ≤ 8 passengers is D1, and since C1/C are defined as «diferentes dos das categorias D1 ou D», an
   8-passenger 5 000 kg passenger vehicle of 7 m is literally D1 only, not C1 (`d1_swallows_heavy_8_seater`,
   `b_car_is_d1`); with the lower bound > 8 it is C1 (`with_lower_bound_is_c1`).
2. Anexo 16 n.º 9: the reduction to the residence-document date for non-EU residents covers only «as alíneas a)
   e b) do n.º 2 e na alínea a) do n.º 4»; D1/D1E/D/DE cartas (n.º 5) and drivers over 70 keep their full term
   regardless of the residence permit (`d_not_capped_by_residence`). Depends on reading n.º 9 as exhaustive.

## Notes (not findings)
* Anexo 3 n.º 2 h): C1 is «inferior a 7500 kg», C is «exceda 3500 kg»: a 7 500 kg vehicle is C, no gap.
* Anexo 17 n.º 1 a) already requires a medical certificate for every revalidation, so n.º 3-4 (certificate from
  25 / 60) add nothing literal; we follow n.º 1 a).
* Anexo 17 n.º 2 (no revalidation at 60 if obtained at ≥ 58) leaves the end of validity unstated, since n.º 2 a)
  of art. 16 caps the term at 60 (`obtained_at_58`).
* Anexo 7 n.º 6 (and anexo 3 n.º 4 n)) give category III "veículos das categorias I e II" only, so the
  industrial-machine extension of category I (n.º 4) is not inherited (`cat3_no_industrial`); literal, noted only.
* Decreto art. 9 n.º 2 b) (40, 45, …, 68, then every two years) differs from current anexo 16 n.º 4 (5 years to
  70, then 2): a transitional regime, intended.

## Left out
Decreto art. 10 n.º 1-4 (service channels, protocols), art. 12 n.º 1 and 3 (document models), anexo 3 n.º 3
definitions beyond the classifiers, anexo 8 n.º 2 and anexo 9 n.º 5 (models), anexo 14 n.º 2-3, 5-7, 9, 11-12
procedural content, anexo 15 n.º 1, anexo 17 n.º 9-13 (EU titles, automatic revalidation).
-/

namespace Law.Acts.DL_138_2012.P019

open Law

/-! ## Date helpers -/

def addYears (t : Date) (n : Nat) : Date := { t with y := t.y + n }

def subMonths (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) - k
  ⟨tot / 12, tot % 12 + 1, t.d⟩

/-- Publication of DL 138/2012 (DR n.º 129/2012, Série I, 2012-07-05), from the DB header. -/
def publication : Date := ⟨2012, 7, 5⟩

/-! ## Decreto art. 16 — entry into force -/

/-- Source: DL 138/2012 [decreto] art. 16 n.º 1 (vigor 1900-01-01). General entry into force: 120 days after publication. -/
def entryIntoForce : Date := publication.addDays 120

/-- Source: DL 138/2012 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Art. 5 enters into force the day after publication. -/
def entryArt5 : Date := publication.addDays 1

/-- Source: DL 138/2012 [decreto] art. 16 n.º 3 e n.º 4 (vigor 1900-01-01). Art. 12 and RHLC art. 1 n.º 1-2 and art. 39 enter into force on 2013-01-02. -/
def entryDeferred : Date := ⟨2013, 1, 2⟩

theorem entryIntoForce_eq : entryIntoForce = ⟨2012, 11, 2⟩ := by decide +kernel
theorem entryArt5_eq : entryArt5 = ⟨2012, 7, 6⟩ := by decide +kernel

/-! ## Decreto art. 4 — exam providers -/

inductive Examiner | imt | authorisedPrivate | unauthorisedPrivate
  deriving DecidableEq, Repr

inductive ExamKind | mopedUpTo50 | other
  deriving DecidableEq, Repr

/-- Source: DL 138/2012 [decreto] art. 4 n.º 1-2 (vigor 1900-01-01). Exams by IMT or authorised private entities; the moped / motorcycle ≤ 50 cm3 exam only at IMT. -/
def mayHandleExam : Examiner → ExamKind → Bool
  | .imt, _ => true
  | .authorisedPrivate, .other => true
  | _, _ => false

/-! ## Decreto art. 5 — fee per booked practical test -/

/-- Source: DL 138/2012 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Private examiners pay IMT 10 % of the carta-emission value per booked practical test (exact, 10⁻⁵ cent). -/
def examFee (emissionValue : Cents) (bookedPracticalTests : Nat) : Int :=
  scaled emissionValue 10000 * bookedPracticalTests

theorem examFee_linear (v : Cents) (n : Nat) : examFee v (n + 1) = examFee v n + scaled v 10000 := by
  unfold examFee; push_cast; rw [Int.mul_add, Int.mul_one]

/-! ## Decreto art. 7 — conformity period for existing training entities -/

/-- Source: DL 138/2012 [decreto] art. 7 (vigor 1900-01-01). Entities training/examining for special moped or tractor licences keep competence but must conform with the RHLC within one year of entry into force. -/
def conformityDeadline : Date := addYears entryIntoForce 1

def keepsCompetence (activeAtEntry conformed : Bool) (today : Date) : Bool :=
  activeAtEntry && (decide (today ≤ conformityDeadline) || conformed)

theorem conformityDeadline_eq : conformityDeadline = ⟨2013, 11, 2⟩ := by decide +kernel

/-! ## Decreto art. 8 — old carta model -/

/-- Source: DL 138/2012 [decreto] art. 8 (vigor 1900-01-01). The DL 45/2005 carta model stays in force for cartas issued up to 2013-01-02. -/
def oldModelApplies (issued : Date) : Bool := decide (issued ≤ ⟨2013, 1, 2⟩)

/-! ## Decreto art. 9 — older cartas -/

/-- Source: DL 138/2012 [decreto] art. 9 n.º 1 (vigor 2016-07-30). Cartas first issued/revalidated before entry into force keep the validity registered on them. -/
def keepsRegisteredValidity (lastIssueOrRevalidation : Date) : Bool :=
  decide (lastIssueOrRevalidation < entryIntoForce)

/-- Source: DL 138/2012 [decreto] art. 9 n.º 2 a) e n.º 3 (vigor 2016-07-30). A1/A/B1/B/BE cartas registered until 65: revalidation still at 50 and 60; after 60 the RHLC art. 16 terms apply (`afterSixty`). -/
def oldRevalAgeA (age : Nat) (afterSixty : Bool) : Bool :=
  age == 50 || age == 60 || (decide (60 < age) && afterSixty)

/-- Source: DL 138/2012 [decreto] art. 9 n.º 2 b) (vigor 2016-07-30). B/BE professional drivers (ambulance, fire, patients, school, taxi): revalidation at 40, 45, 50, 55, 60, 65, 68 and then every two years. -/
def oldRevalAgeB (age : Nat) : Bool :=
  [40, 45, 50, 55, 60, 65, 68].contains age || (decide (68 < age) && (age - 68) % 2 == 0)

/-- After 68 the cycle is 70, 72, …: no revalidation at 69 or 71. -/
theorem oldRevalB_after68 : oldRevalAgeB 70 = true ∧ oldRevalAgeB 69 = false ∧ oldRevalAgeB 71 = false := by decide

/-- Source: DL 138/2012 [decreto] art. 9 n.º 4 (vigor 2016-07-30). Tractor titles obtained before 1998-07-20 cover every tractor category. -/
def oldTractorTitleAllCategories (obtained : Date) : Bool := decide (obtained < ⟨1998, 7, 20⟩)

/-! ## Decreto art. 10 n.º 6-7 — retention of documents -/

/-- Source: DL 138/2012 [decreto] art. 10 n.º 6 b) (vigor 2020-01-15). Documents are kept two years, by IMT electronically, or by their holders when issued manually. -/
def retentionByHolder (issuedManually : Bool) : Bool := issuedManually

def mustStillRetain (issued today : Date) : Bool := decide (today ≤ addYears issued 2)

/-- Source: DL 138/2012 [decreto] art. 10 n.º 7 (vigor 2020-01-15). Failure to present the documents when asked may (IMT's choice) lead to a new medical or psychological assessment. -/
def mayOrderNewAssessment (requestedByIMT presented : Bool) : Bool := requestedByIMT && !presented

/-! ## Decreto art. 11 — exam vehicles -/

inductive Cat
  | AM | A1 | A2 | A | B1 | B | BE | C1 | C1E | C | CE | D1 | D1E | D | DE | T1 | T2 | T3
  deriving DecidableEq, Repr

/-- Source: DL 138/2012 [decreto] art. 11 (vigor 1900-01-01). Exam vehicles for BE, C1, C, C1E, CE, D1, D1E, D, DE not meeting the minimum criteria, licensed up to 2008-07-18, usable until 2013-09-30. -/
def examVehicleUsable (c : Cat) (meetsCriteria : Bool) (licensed today : Date) : Bool :=
  meetsCriteria ||
    ([Cat.BE, .C1, .C, .C1E, .CE, .D1, .D1E, .D, .DE].contains c &&
      decide (licensed ≤ ⟨2008, 7, 18⟩) && decide (today ≤ ⟨2013, 9, 30⟩))

/-! ## Decreto art. 12 — new certificates after two years of training -/

/-- Source: DL 138/2012 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Two years after enrolment without habilitation, the candidate needs a new medical certificate (and psychological report if required) to continue training or take exams. -/
def mayContinueTraining (enrolled today : Date) (newCertificatesPresented : Bool) : Bool :=
  decide (today < addYears enrolled 2) || newCertificatesPresented

/-! ## Decreto art. 14-A — manual certificates -/

inductive ManualGround | systemFailure | foreignProfessional (viaIMTOnlineOrConsulate : Bool) | none
  deriving DecidableEq, Repr

/-- Source: DL 138/2012 [decreto] art. 14-A n.º 1-2 (vigor 2021-01-08). Certificates are electronic; manual issue only on system failure (then transmitted within 72 h) or by professionals licensed only abroad for IMT Online / consulate requests. -/
def manualIssueValid (g : ManualGround) (hoursToTransmit : Nat) : Bool :=
  match g with
  | .systemFailure => decide (hoursToTransmit ≤ 72)
  | .foreignProfessional ch => ch
  | .none => false

inductive Lang | pt | en | fr | es | otherDefinedByDGACCP | other
  deriving DecidableEq, Repr

/-- Source: DL 138/2012 [decreto] art. 14-A n.º 3 (vigor 2021-01-08). Foreign certificates need a certified translation unless written in Portuguese, English, French, Spanish or a language defined by the DGACCP. -/
def needsTranslation : Lang → Bool
  | .other => true
  | _ => false

/-! ## RHLC art. 3 — vehicle categories -/

structure Vehicle where
  mmaKg : Nat
  passengers : Nat          -- excluding the driver
  lengthDm : Nat
  passengerDesign : Bool    -- "concebidos e construídos para o transporte de passageiros"
  deriving Repr

/-- Source: DL 138/2012 [anexo] art. 3 n.º 2 f) (vigor 2026-06-09). B: MMA ≤ 3 500 kg and ≤ 8 passengers. -/
def isB (v : Vehicle) : Bool := decide (v.mmaKg ≤ 3500) && decide (v.passengers ≤ 8)

/-- Source: DL 138/2012 [anexo] art. 3 n.º 2 f) (vigor 2026-06-09). B trailer: MMA ≤ 750 kg, or heavier if the combination ≤ 3 500 kg. -/
def bTrailerOk (tractorMma trailerMma : Nat) : Bool :=
  decide (trailerMma ≤ 750) || decide (tractorMma + trailerMma ≤ 3500)

/-- Source: DL 138/2012 [anexo] art. 3 n.º 2 l) (vigor 2026-06-09). D1: designed for ≤ 16 passengers, length ≤ 8 m (no lower bound in the text). -/
def isD1 (v : Vehicle) : Bool := v.passengerDesign && decide (v.passengers ≤ 16) && decide (v.lengthDm ≤ 80)

/-- Source: DL 138/2012 [anexo] art. 3 n.º 2 n) (vigor 2026-06-09). D: designed for more than 8 passengers. -/
def isD (v : Vehicle) : Bool := v.passengerDesign && decide (8 < v.passengers)

/-- Source: DL 138/2012 [anexo] art. 3 n.º 2 h) (vigor 2026-06-09). C1: not D1/D, 3 500 < MMA < 7 500 kg, ≤ 8 passengers. -/
def isC1 (v : Vehicle) : Bool :=
  !isD1 v && !isD v && decide (3500 < v.mmaKg) && decide (v.mmaKg < 7500) && decide (v.passengers ≤ 8)

/-- Source: DL 138/2012 [anexo] art. 3 n.º 2 j) (vigor 2026-06-09). C: not D1/D, MMA > 3 500 kg, ≤ 8 passengers. -/
def isC (v : Vehicle) : Bool :=
  !isD1 v && !isD v && decide (3500 < v.mmaKg) && decide (v.passengers ≤ 8)

/-- Finding 1: an 8-passenger, 5 000 kg, 7 m passenger vehicle is only D1. -/
theorem d1_swallows_heavy_8_seater :
    let v : Vehicle := ⟨5000, 8, 70, true⟩
    isD1 v = true ∧ isC1 v = false ∧ isC v = false ∧ isD v = false ∧ isB v = false := by decide

/-- Finding 1: every passenger-designed B vehicle up to 8 m is also D1. -/
theorem b_car_is_d1 (v : Vehicle) (h : isB v = true) (hp : v.passengerDesign = true)
    (hl : v.lengthDm ≤ 80) : isD1 v = true := by
  simp only [isB, isD1, Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨⟨hp, by omega⟩, hl⟩

/-- The D1 definition of Directive-style drafting, with "superior a oito": then the same vehicle is C1. -/
def isD1LowerBound (v : Vehicle) : Bool := isD1 v && decide (8 < v.passengers)

def isC1LowerBound (v : Vehicle) : Bool :=
  !isD1LowerBound v && !isD v && decide (3500 < v.mmaKg) && decide (v.mmaKg < 7500) && decide (v.passengers ≤ 8)

theorem with_lower_bound_is_c1 : isC1LowerBound ⟨5000, 8, 70, true⟩ = true := by decide

/-- 7 500 kg is not C1 but is C: no gap between C1 and C. -/
theorem c1_c_no_gap (v : Vehicle) (h : isC1 v = true) : isC v = true := by
  simp only [isC1, isC, Bool.and_eq_true] at *
  exact ⟨h.1.1, h.2⟩

structure TwoWheeler where
  ccm : Nat
  powerW : Nat
  massKg : Nat
  maxSpeedKmh : Nat
  sparkIgnition : Bool
  derivedFromW : Nat   -- power of the version it derives from (= powerW if none)

/-- Source: DL 138/2012 [anexo] art. 3 n.º 2 a) i) (vigor 2026-06-09). AM two-wheeler: ≤ 45 km/h, ≤ 4 kW, ≤ 50 cm3 if spark-ignition. -/
def isAM2 (m : TwoWheeler) : Bool :=
  decide (m.maxSpeedKmh ≤ 45) && decide (m.powerW ≤ 4000) && (!m.sparkIgnition || decide (m.ccm ≤ 50))

/-- Source: DL 138/2012 [anexo] art. 3 n.º 2 b) (vigor 2026-06-09). A1 motorcycle: ≤ 125 cm3, ≤ 11 kW, ≤ 0,1 kW/kg. -/
def isA1moto (m : TwoWheeler) : Bool :=
  decide (m.ccm ≤ 125) && decide (m.powerW ≤ 11000) && decide (m.powerW ≤ 100 * m.massKg)

/-- Source: DL 138/2012 [anexo] art. 3 n.º 2 c) (vigor 2026-06-09). A2 motorcycle: ≤ 35 kW, < 0,2 kW/kg, not derived from a version of more than double power. -/
def isA2moto (m : TwoWheeler) : Bool :=
  decide (m.powerW ≤ 35000) && decide (m.powerW < 200 * m.massKg) && decide (m.derivedFromW ≤ 2 * m.powerW)

/-- Source: DL 138/2012 [anexo] art. 3 n.º 2 p) (vigor 2026-06-09). T type I: combination ≤ 2 500 kg (motocultivadores, tratocarros); type II: simple tractor ≤ 3 500 kg or with trailer ≤ 6 000 kg; type III: any. -/
def tTypeNeeded (isMotocultivadorOrTratocarro withTrailer : Bool) (comboKg : Nat) : Cat :=
  if isMotocultivadorOrTratocarro && decide (comboKg ≤ 2500) then .T1
  else if (!withTrailer && decide (comboKg ≤ 3500)) || (withTrailer && decide (comboKg ≤ 6000)) then .T2
  else .T3

/-! ### RHLC art. 3 n.º 4, 5, 7 — extensions -/

inductive Grant
  | cat (c : Cat)
  | moto50 | tricycleOver15kW | lightIndustrial | heavyIndustrial | industrialUpTo2500
  | agriForestLightUpTo3500 | tratocarroUpTo3500 | tractorTrailerUpTo6000 | industrialCombo12000
  | tractor4wUpTo450
  deriving DecidableEq, Repr

structure Holder where
  age : Nat
  holdsAMorMopedLicence : Bool
  holdsD : Bool
  trainingTypeII : Bool
  trainingTypeIII : Bool

/-- Source: DL 138/2012 [anexo] art. 3 n.º 4 e n.º 7 (vigor 2026-06-09). What a carta of category `c` additionally allows the holder to drive. -/
def grants (c : Cat) (h : Holder) : Grant → Bool
  | g => match c, g with
    | .AM, .moto50 | .AM, .cat .T1 => true
    | .A1, .cat .AM => true
    | .A2, .cat .AM | .A2, .cat .A1 => true
    | .A, .cat .AM | .A, .cat .A1 | .A, .cat .A2 => true
    | .B, .cat .AM => true
    | .B, .cat .A1 => decide (25 ≤ h.age) || h.holdsAMorMopedLicence
    | .B, .tricycleOver15kW => decide (21 ≤ h.age)
    | .B, .cat .B1 | .B, .cat .T1 | .B, .lightIndustrial | .B, .tractor4wUpTo450 => true
    | .B, .cat .T2 => h.trainingTypeII
    | .C, .cat .C1 | .C, .cat .T1 | .C, .cat .T2 | .C, .heavyIndustrial => true
    | .C, .cat .T3 => h.trainingTypeIII
    | .D, .cat .D1 | .D, .cat .T1 | .D, .cat .T2 | .D, .heavyIndustrial => true
    | .D, .cat .T3 => h.trainingTypeIII
    | .BE, .tractorTrailerUpTo6000 => true
    | .C1E, .cat .BE | .C1E, .industrialCombo12000 => true
    | .D1E, .cat .BE | .D1E, .industrialCombo12000 => true
    | .CE, .cat .C1E => true
    | .CE, .cat .DE => h.holdsD
    | .DE, .cat .D1E => true
    | .T1, .industrialUpTo2500 => true
    | .T2, .cat .T1 | .T2, .agriForestLightUpTo3500 | .T2, .tratocarroUpTo3500 => true
    | .T3, .cat .T1 | .T3, .cat .T2 => true
    | .B1, .cat .T1 | .B1, .tractor4wUpTo450 => true
    | _, _ => false

/-- Source: DL 138/2012 [anexo] art. 3 n.º 5 (vigor 2026-06-09). Extended categories are registered on the carta, except AM, A1, T1, T2 obtained from B and T3 obtained from C or D. -/
def registeredOnCarta (base : Cat) : Grant → Bool
  | .cat .AM | .cat .A1 | .cat .T1 | .cat .T2 => base != .B
  | .cat .T3 => base != .C && base != .D
  | .cat _ => true
  | _ => false

/-- B → A1 at 25 for a holder without AM / moped licence: a cliff at the 25th birthday. -/
theorem b_a1_age_cliff (h : Holder) (hn : h.holdsAMorMopedLicence = false) :
    grants .B h (.cat .A1) = true ↔ 25 ≤ h.age := by
  show (decide (25 ≤ h.age) || h.holdsAMorMopedLicence) = true ↔ _
  simp [hn]

/-- Extensions do not chain: AM gives T1 but A (which gives AM vehicles) does not. -/
theorem extension_not_transitive (h : Holder) :
    grants .A h (.cat .AM) = true ∧ grants .AM h (.cat .T1) = true ∧ grants .A h (.cat .T1) = false :=
  ⟨rfl, rfl, rfl⟩

/-! ## RHLC art. 5 — military and security-force certificates -/

/-- Source: DL 138/2012 [anexo] art. 5 (vigor 2014-03-19). A carta may be requested from obtaining the certificate until two years after discharge, leaving service, reserve or retirement (`exit`, if any). -/
def militaryMayRequest (certObtained : Date) (exit : Option Date) (today : Date) : Bool :=
  decide (certObtained ≤ today) &&
    match exit with
    | none => true
    | some e => decide (today ≤ addYears e 2)

/-! ## RHLC art. 7 — agricultural tractor licence -/

inductive TractorJob
  | motocultivadorOrTratocarro (comboKg : Nat)
  | simpleTractor (comboKg : Nat)
  | tractorWithTrailer (comboKg : Nat)
  | heavyOrOther
  | industrialMachine (mmaKg : Nat)
  | agriForestLightMachine (mmaKg : Nat)
  | tratocarro (mmaKg : Nat)

/-- Source: DL 138/2012 [anexo] art. 7 n.º 3-6 (vigor 2016-07-30). Which jobs a tractor licence of category 1, 2 or 3 covers (directly or by extension). -/
def tractorLicenceCovers : Nat → TractorJob → Bool
  | 1, .motocultivadorOrTratocarro k => decide (k ≤ 2500)
  | 1, .industrialMachine k => decide (k ≤ 2500)
  | 2, .simpleTractor k => decide (k ≤ 3500)
  | 2, .tractorWithTrailer k => decide (k ≤ 6000)
  | 2, .motocultivadorOrTratocarro k => decide (k ≤ 2500)
  | 2, .agriForestLightMachine k => decide (k ≤ 3500)
  | 2, .tratocarro k => decide (k ≤ 3500)
  | 3, .simpleTractor _ | 3, .tractorWithTrailer _ | 3, .heavyOrOther => true
  | 3, .motocultivadorOrTratocarro k => decide (k ≤ 2500)
  | _, _ => false

/-- Category III does not inherit category I's industrial-machine extension (n.º 4 vs n.º 6, read literally). -/
theorem cat3_no_industrial : tractorLicenceCovers 1 (.industrialMachine 2000) = true ∧
    tractorLicenceCovers 3 (.industrialMachine 2000) = false := by decide

/-! ## RHLC art. 8 — international licence -/

/-- Source: DL 138/2012 [anexo] art. 8 n.º 1 e n.º 3 (vigor 2014-03-19). Issued to holders of a national or EU/EEA carta; valid at most one year from issue and never beyond the carta. -/
def intlLicenceEnd (issued cartaEnd : Date) : Date :=
  if addYears issued 1 ≤ cartaEnd then addYears issued 1 else cartaEnd

def intlEligible (nationalOrEUEEACarta requested : Bool) : Bool := nationalOrEUEEACarta && requested

theorem intlLicenceEnd_le (i c : Date) : intlLicenceEnd i c ≤ c := by
  unfold intlLicenceEnd; split
  · assumption
  · show c.key ≤ c.key; exact Nat.le_refl _

/-! ## RHLC art. 9 — learner licence -/

/-- Source: DL 138/2012 [anexo] art. 9 n.º 3 (vigor 2021-01-08). Two years' validity, revalidable once for the same period while still valid, with new medical (and psychological, if required) certificate. -/
def learnerEnd (issued : Date) (revalidated : Bool) : Date :=
  addYears issued (if revalidated then 4 else 2)

def mayRevalidateLearner (issued today : Date) (alreadyRevalidated newCertificates : Bool) : Bool :=
  !alreadyRevalidated && decide (today ≤ addYears issued 2) && newCertificates

/-- Source: DL 138/2012 [anexo] art. 9 n.º 4 (vigor 2021-01-08). The learner licence replaces the carta until 90 days after passing the practical test. -/
def learnerReplacesCarta (passedPractical today : Date) : Bool :=
  decide (passedPractical ≤ today) && decide (today ≤ passedPractical.addDays 90)

/-! ## RHLC art. 10 — AM between 14 and 16 -/

/-- Source: DL 138/2012 [anexo] art. 10 n.º 1 (vigor 2017-12-08). AM with restriction 790 for ages 14-15 with parental authorisation, medical certificate, 7th grade attended with success, special training and exam. -/
def amYoungEligible (age : Nat) (parental medical grade7 examAfterTraining : Bool) : Bool :=
  decide (14 ≤ age) && decide (age < 16) && parental && medical && grade7 && examAfterTraining

/-- Source: DL 138/2012 [anexo] art. 10 n.º 4-5 (vigor 2017-12-08). Restriction 790 lapses at 16; the carta remains valid. -/
def restriction790Active (age : Nat) : Bool := decide (age < 16)

/-! ## RHLC art. 12 — special authorisation -/

/-- Source: DL 138/2012 [anexo] art. 12 n.º 2-3 (vigor 1900-01-01). For non-domiciled foreigners whose country has no mutual-recognition agreement: at most 185 days per civil year, never beyond the foreign title. -/
def specialAuthOk (nonDomiciledForeigner noAgreement : Bool) (daysInYear : Nat) (authEnd foreignEnd : Date) : Bool :=
  nonDomiciledForeigner && noAgreement && decide (daysInYear ≤ 185) && decide (authEnd ≤ foreignEnd)

/-! ## RHLC art. 13 — EU/EEA titles -/

structure ForeignTitle where
  valid : Bool
  holderMeetsPTAge : Bool
  seizedSuspendedLapsedRevoked : Bool
  unservedPTInhibitionOrRevokedPT : Bool

/-- Source: DL 138/2012 [anexo] art. 13 n.º 1, 2 e 6 (vigor 2016-07-30). Recognised if valid and the holder has the Portuguese age, unless seized/suspended/lapsed/revoked or under an unserved Portuguese inhibition. -/
def recognised (t : ForeignTitle) : Bool :=
  t.valid && t.holderMeetsPTAge && !t.seizedSuspendedLapsedRevoked && !t.unservedPTInhibitionOrRevokedPT

/-- Source: DL 138/2012 [anexo] art. 13 n.º 4-5 (vigor 2016-07-30). EU/EEA titles without expiry get an administrative validity of two years from taking residence; then they must be revalidated. -/
def openEndedEUTitleEnd (residenceFrom : Date) : Date := addYears residenceFrom 2

/-! ## RHLC art. 14 — exchange of foreign titles -/

inductive ExchangeCase
  | euWithExpiry (titleEnd : Date)
  | euLifetime (residenceFrom : Date)
  | ceArt125 (residenceFrom : Date)   -- titles of CE art. 125 n.º 1 c) / d), as cited

/-- Source: DL 138/2012 [anexo] art. 14 n.º 1 (vigor 2026-06-09). Exchange without exam: EU titles until their expiry (later under revalidation conditions, `meetsRevalidation`); lifetime EU titles within two years after the art. 13 n.º 4 period; CE art. 125 titles within two years of residence. -/
def exchangeWithoutExam (c : ExchangeCase) (today : Date) (meetsRevalidation : Bool) : Bool :=
  match c with
  | .euWithExpiry e => decide (today ≤ e) || meetsRevalidation
  | .euLifetime r => decide (openEndedEUTitleEnd r ≤ today) && decide (today ≤ addYears (openEndedEUTitleEnd r) 2)
  | .ceArt125 r => decide (r ≤ today) && decide (today ≤ addYears r 2)

/-- Source: DL 138/2012 [anexo] art. 14 n.º 4 (vigor 2026-06-09). A title seized in Portugal for a crime or offence is exchangeable only after the driving ban is served. -/
def seizedExchangeable (seizedInPT banServed : Bool) : Bool := !seizedInPT || banServed

/-- Source: DL 138/2012 [anexo] art. 14 n.º 10 (vigor 2026-06-09). When exchange needs exam tests, failing any one test twice leaves the driver not habilitated. -/
def exchangeFailed (failuresPerTest : List Nat) : Bool := failuresPerTest.any (fun f => decide (2 ≤ f))

/-! ## RHLC art. 15 — residence communication -/

/-- Source: DL 138/2012 [anexo] art. 15 n.º 3 (vigor 2026-06-09). EU/EEA title holders taking
residence must tell IMT within 60 days, and not before: «devem, nos 60 dias subsequentes, comunicar
esse facto». -/
def residenceCommunicationOnTime (residenceFrom communicated : Date) : Bool :=
  decide (residenceFrom ≤ communicated) && decide (communicated ≤ residenceFrom.addDays 60)

/-- Residence from 1 September 2026: a notice of 31 August does not count. -/
example : residenceCommunicationOnTime ⟨2026, 9, 1⟩ ⟨2026, 8, 31⟩ = false ∧
    residenceCommunicationOnTime ⟨2026, 9, 1⟩ ⟨2026, 9, 1⟩ = true ∧
    residenceCommunicationOnTime ⟨2026, 9, 1⟩ ⟨2026, 10, 31⟩ = true := by decide +kernel

/-! ## RHLC art. 16 — validity -/

/-- Source: DL 138/2012 [anexo] art. 16 n.º 2 (vigor 2026-06-09). Group 1 (AM, A1, A2, A, B1, B, BE, T), age at habilitation `a` → age at expiry; reading with the 5-year term capped at 70. -/
def g1EndCapped (a : Nat) : Nat :=
  if a < 60 then min (a + 15) 60 else if a < 70 then min (a + 5) 70 else a + 2

/-- Source: DL 138/2012 [anexo] art. 16 n.º 2 (vigor 2026-06-09). Same, reading the 5-year term as uncapped. -/
def g1EndUncapped (a : Nat) : Nat :=
  if a < 60 then min (a + 15) 60 else if a < 70 then a + 5 else a + 2

theorem g1_readings_differ : g1EndCapped 67 = 70 ∧ g1EndUncapped 67 = 72 := by decide

theorem g1_readings_agree_at (a : Nat) (h : a < 60 ∨ a = 60 ∨ a = 65 ∨ 70 ≤ a) :
    g1EndCapped a = g1EndUncapped a := by
  unfold g1EndCapped g1EndUncapped
  by_cases h1 : a < 60 <;> by_cases h2 : a < 70 <;> simp only [h1, h2, if_true, if_false] <;> omega

/-- Source: DL 138/2012 [anexo] art. 16 n.º 4 (vigor 2026-06-09). Group 2 (C1, C1E, C, CE and professional B/BE): 5 years up to 70, then 2. -/
def g2End (a : Nat) : Nat := if a < 70 then min (a + 5) 70 else a + 2

/-- Source: DL 138/2012 [anexo] art. 16 n.º 5 (vigor 2026-06-09). D1, D1E, D, DE: 5 years up to 67; no revalidation from 67. -/
def dEnd (a : Nat) : Option Nat := if a < 67 then some (min (a + 5) 67) else none

theorem d_never_past_67 (a e : Nat) (h : dEnd a = some e) : e ≤ 67 := by
  unfold dEnd at h; split at h <;> simp at h; omega

/-- Validity is never longer than 15 years in group 1 (either reading). -/
theorem g1_le_15 (a : Nat) : g1EndCapped a ≤ a + 15 ∧ g1EndUncapped a ≤ a + 15 := by
  unfold g1EndCapped g1EndUncapped
  by_cases h1 : a < 60 <;> by_cases h2 : a < 70 <;> simp only [h1, h2, if_true, if_false] <;> omega

/-- Source: DL 138/2012 [anexo] art. 16 n.º 8 (vigor 2026-06-09). Special licences: validity of the foreign title, at most three years (here in days from issue). -/
def specialLicenceEnd (issued foreignEnd : Date) : Date :=
  if foreignEnd ≤ addYears issued 3 then foreignEnd else addYears issued 3

inductive ValidityRule | g1a | g1b | g1c | g2a | g2b | dRule
  deriving DecidableEq, Repr

/-- Source: DL 138/2012 [anexo] art. 16 n.º 9-10 (vigor 2026-06-09). Non-EU residents: only n.º 2 a)-b) and n.º 4 a) are cut to the residence-document date (restriction 794). -/
def cappedByResidence : ValidityRule → Bool
  | .g1a | .g1b | .g2a => true
  | _ => false

def nonEUEnd (r : ValidityRule) (computed residenceDocEnd : Date) : Date :=
  if cappedByResidence r && residenceDocEnd < computed then residenceDocEnd else computed

/-- Finding 2: a D carta of a non-EU resident runs its full term past the residence document. -/
theorem d_not_capped_by_residence (computed resEnd : Date) :
    nonEUEnd .dRule computed resEnd = computed ∧ nonEUEnd .g1c computed resEnd = computed := by
  simp [nonEUEnd, cappedByResidence]

/-! ## RHLC art. 17 — revalidation -/

inductive Residence | portugal | nonEUState | other
  deriving DecidableEq, Repr

structure RevalCase where
  medicalCert : Bool
  psychRequired : Bool
  psychCert : Bool
  residence : Residence
  firstObtainedInPT : Bool
  portuguese : Bool
  studentDaysInPT : Nat

/-- Source: DL 138/2012 [anexo] art. 17 n.º 1 (vigor 2026-06-09). Medical aptitude, psychological aptitude when required, and residence in Portugal, or in a non-EU/EEA state for Portuguese nationals first licensed here, or student status in Portugal for ≥ 185 days. -/
def revalidationRequirementsMet (c : RevalCase) : Bool :=
  c.medicalCert && (!c.psychRequired || c.psychCert) &&
    (c.residence == .portugal ||
     (c.residence == .nonEUState && c.firstObtainedInPT && c.portuguese) ||
     decide (185 ≤ c.studentDaysInPT))

/-- Source: DL 138/2012 [anexo] art. 17 n.º 2 (vigor 2026-06-09). Group-1 holders who obtained the carta at 58 or more need not revalidate at 60. -/
def dispensedAt60 (ageObtained : Nat) : Bool := decide (58 ≤ ageObtained)

/-- Art. 16 n.º 2 a) caps such a carta at 60 while art. 17 n.º 2 dispenses that revalidation. -/
theorem obtained_at_58 : g1EndCapped 58 = 60 ∧ dispensedAt60 58 = true := by decide

/-- Source: DL 138/2012 [anexo] art. 17 n.º 5 (vigor 2026-06-09). Group 2 / D categories: psychological certificate only from the revalidation due at 50. -/
def g2PsychRequired (revalidationAge : Nat) : Bool := decide (50 ≤ revalidationAge)

/-- Source: DL 138/2012 [anexo] art. 17 n.º 6 (vigor 2026-06-09). Revalidation may be done in the six months before expiry. -/
def inRevalidationWindow (expiry today : Date) : Bool :=
  decide (subMonths expiry 6 ≤ today) && decide (today ≤ expiry)

/-- Source: DL 138/2012 [anexo] art. 17 n.º 7-8 (vigor 2026-06-09). Revalidating C/D-family categories revalidates B; D-family also revalidates the C-family categories held. -/
def cascades (revalidated : Cat) (held : Cat) : Bool :=
  let cFam := [Cat.C1, .C1E, .C, .CE]
  let dFam := [Cat.D1, .D1E, .D, .DE]
  (held == .B && (cFam.contains revalidated || dFam.contains revalidated)) ||
  (cFam.contains held && dFam.contains revalidated)

theorem window_example : inRevalidationWindow ⟨2027, 3, 15⟩ ⟨2026, 9, 15⟩ = true ∧
    inRevalidationWindow ⟨2027, 3, 15⟩ ⟨2026, 9, 14⟩ = false := by decide

end Law.Acts.DL_138_2012.P019
