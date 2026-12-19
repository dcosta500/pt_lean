import Law.Common

/-!
# Recreational craft regulation (DL 93/2018), batch 013

## Articles formalized
DL 93/2018 arts. 2 (scope and exclusions), 3 (definitions: sheltered waters, new craft, jet ski), 7 (design
categories A-D), 8 (navigation-zone types 1-5, type-5 limits, night ban for jet skis), 13 (exterior markings),
16 (auxiliary craft exemption, craft on trial), 18 (registration routing and deadlines), 19 (alteration of the
register), 20 (cancellation), 24 (exemptions from the initial survey), 25 (periodic survey cadence), 33 (compulsory
liability insurance), 35 (licence categories, scope and eligibility), 37 (renewal of licences), 38 (equivalence),
39 (recognition of foreign licences), 41 (accreditation of training bodies, training sign), 42 (renewal, suspension
and cancellation of accreditation), 44 (exams), 45 (navigation near beaches), 51 (station licence), 54 (coima frames),
55 (competence and distribution of coimas), 56 (distribution of survey fees). Nothing triaged.

## Modelling choices and readings
* Lengths in cm, power in W, wave heights in cm, beach distances in m, sea distances in nautical miles rounded up
  to a whole mile (every threshold in the text is a whole number of miles, so `≤ n` is exact on the ceiling).
  Money in cents, shares in milli-percent (`Law.Common`). Day counts are kept as plain numbers; the calendar rule for
  counting administrative deadlines is not modelled. Ages and periods in completed years or months.
* Judgment calls ("devidamente fundamentadas", "à vista da costa", "potência adequada à sua certificação",
  "requisitos análogos", safety assessments) are named `Bool` inputs.
* Art. 3 j): "com lotação de mais um ou dois tripulantes" is read as at most two persons besides the rider
  (`extraSeats ≤ 2`); the literal "one or two" would leave single-seat craft outside the definition.
* Art. 8 n.º 1 e): type-5 area = sheltered waters (art. 3 a)) or interior waters within 3 miles of a shelter port.
* Art. 35 n.º 2 d): "dos 16 aos 18 anos" / "com mais de 18 anos" read on completed years, limit i) below 18 and
  limit ii) from 18 (the age at which the other licences open, n.º 3 a) iii)). Under limit i) a minor may command a
  jet ski of any power, whereas an adult holder is limited by "potência instalada adequada à sua certificação"
  (`minor_jetski_any_power`); depends on how that judgment input is filled, note only.
* Art. 37 n.º 1: read as validity until 70, then 5 years per renewal from 70 and 2 years from 80, keyed on the age at
  renewal. A renewal at 79 then runs to 84 (`renewal_at_79_runs_past_80`); the text does not say whether the 5-year
  period is cut at 80. Note only.
* Art. 25 n.º 2: periodicity 10 years, or 5 years for length > 24 m, wooden hull > 12 m, or more than 20 years since
  first registration. Two readings of when c) bites: (A) the cadence is fixed by the status at the last survey,
  (B) the 5-year cadence applies from the moment the craft passes 20 years. For a plain craft surveyed at exactly
  20 years (months 120 and 240 under the 10-year rule), the next survey is due at 30 years under (A) and at 25 under
  (B) (`survey_readings_differ_at_twenty`). Ambiguity, note only. N.º 4 keys the underwater option on the craft's age,
  n.º 2 c) on the time since first registration: different bases, kept as separate inputs.
* Art. 25 n.º 3 ends "e quando a ER não se destine a ser colocada no mercado"; kept as a conjunctive `Bool`.
* Art. 41 n.º 3 counts the 20 days from submission "com entrega de toda a documentação prevista no número anterior";
  the documents are listed in n.º 1, not n.º 2. Wrong cross-reference that changes nothing; note only.
* Art. 2 n.º 2 b) / art. 45 n.º 1 a): beach craft without motor or sail are outside the decree while within 300 m of
  the shore, which is exactly the bathing strip where art. 45 bans navigation; so that ban never reaches them
  (`beach_craft_outside_bathing_ban`). Plausibly intended (pedalos and canoes are beach craft); note only, reading
  "margem" and "borda de água" as the same line.
* Art. 20 n.º 1 b) (sale as a ground for cancellation at the owner's request) sits beside art. 19 n.º 1 (change of
  ownership); both are optional requests, no conflict.
* Art. 55 n.º 4 and art. 56 n.º 2 shares each sum to exactly 100 % (`fineShares_total`, `surveyFeeShares_total`).

## Findings
None.

## Left out
Art. 3 b), c), e)-g), i), k)-m) (pure definitions with nothing to decide, used only through the inputs); art. 13 n.º 7
content of art. 11 (not in this batch); art. 18 n.º 1, art. 41 n.º 1 document list beyond completeness `Bool`s;
art. 44 n.os 1-3, 9 (procedure, fees to be set by despacho); art. 56 n.os 1, 3 (taxes fixed by portaria).
-/

namespace Law.Acts.DL_93_2018.P013

open Law

/-! ## Art. 2: scope -/

/-- Facts deciding whether a craft falls outside the decree (art. 2 n.º 2). -/
structure ScopeFacts where
  competitionRegistered : Bool   -- n.º 2 a): competition/training craft registered by a federation
  beachCraftNoMotorSail : Bool   -- n.º 2 b): canoes, kayaks, pedalos ... without motor or sail
  distFromShoreM : Nat           -- distance from the shore, metres
  board : Bool                   -- n.º 2 c)
  experimental : Bool            -- n.º 2 d)
  traditionalRecognised : Bool   -- n.º 2 e)
  deriving Repr

/-- Source: DL 93/2018 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Exclusions from the decree; beach craft only within 300 m. -/
def excluded (s : ScopeFacts) : Bool :=
  s.competitionRegistered || (s.beachCraftNoMotorSail && decide (s.distFromShoreM ≤ 300)) ||
  s.board || s.experimental || s.traditionalRecognised

/-- Source: DL 93/2018 [decreto] art. 2 n.º 2 e) (vigor 1900-01-01). Recognised traditional craft keep the duties of registration, maintenance and safety equipment. -/
def traditionalKeepsBasicDuties (s : ScopeFacts) : Bool := s.traditionalRecognised

/-- Purpose of use of a recreational craft (art. 2 n.os 1, 3, 4). -/
inductive Use | leisure | researchOrOtherNonCommercial | commercial
  deriving DecidableEq, Repr

/-- Source: DL 93/2018 [decreto] art. 2 n.os 3-4 (vigor 1900-01-01). Use governed by this decree: leisure; non-commercial research etc. only with DGRM authorisation; commercial use is left to other legislation (`none`). -/
def useAllowedHere : Use → (dgrmAuth : Bool) → Option Bool
  | .leisure, _ => some true
  | .researchOrOtherNonCommercial, a => some a
  | .commercial, _ => none

/-! ## Art. 3: definitions -/

/-- Source: DL 93/2018 [decreto] art. 3 a) (vigor 1900-01-01). Sheltered waters: within 3 miles of a shelter port near the coast, or a small bay/lake/lagoon/river/canal/reservoir, with wind ≤ Beaufort 4 and significant wave ≤ 0,3 m. -/
def shelteredWaters (milesFromShelter : Nat) (bayLakeRiverEtc : Bool) (beaufort waveCm : Nat) : Bool :=
  (decide (milesFromShelter ≤ 3) || bayLakeRiverEtc) && decide (beaufort ≤ 4) && decide (waveCm ≤ 30)

/-- Source: DL 93/2018 [decreto] art. 3 h) (vigor 1900-01-01). New craft: built less than eight years ago, never registered nor used. -/
def newCraft (ageMonths : Nat) (registered used : Bool) : Bool :=
  decide (ageMonths < 8 * 12) && !registered && !used

/-- Source: DL 93/2018 [decreto] art. 3 j) (vigor 1900-01-01). Jet ski: hull < 4 m, water-jet main propulsion, rider on (not in) the hull, at most two persons besides the rider. -/
def jetSki (hullCm : Nat) (waterJet ridesOnHull : Bool) (extraSeats : Nat) : Bool :=
  decide (hullCm < 400) && waterJet && ridesOnHull && decide (extraSeats ≤ 2)

/-! ## Art. 7: design categories -/

inductive DesignCat | A | B | C | D
  deriving DecidableEq, Repr

/-- Source: DL 93/2018 [decreto] art. 7 (vigor 1900-01-01). Maximum wind (Beaufort) and significant wave (cm) for each design category; A has no upper limit. -/
def catLimits : DesignCat → Option (Nat × Nat)
  | .A => none
  | .B => some (8, 400)
  | .C => some (6, 200)
  | .D => some (4, 30)

/-- Source: DL 93/2018 [decreto] art. 7 d) (vigor 1900-01-01). Category D also tolerates only occasional waves up to 0,5 m. -/
def catDMaxOccasionalWaveCm : Nat := 50

/-- Source: DL 93/2018 [decreto] art. 7 (vigor 1900-01-01). Whether a craft of the category is adequate for given wind, significant wave and maximum occasional wave. -/
def catSuitable (c : DesignCat) (beaufort waveCm maxWaveCm : Nat) : Bool :=
  match catLimits c with
  | none => true
  | some (w, h) => decide (beaufort ≤ w) && decide (waveCm ≤ h) &&
      (c != .D || decide (maxWaveCm ≤ catDMaxOccasionalWaveCm))

/-- Categories are nested: anything a lower category tolerates, the next one up tolerates. -/
theorem cat_nested (bf w mw : Nat) :
    (catSuitable .D bf w mw → catSuitable .C bf w mw) ∧
    (catSuitable .C bf w mw → catSuitable .B bf w mw) ∧
    (catSuitable .B bf w mw → catSuitable .A bf w mw) := by
  simp [catSuitable, catLimits, catDMaxOccasionalWaveCm]
  refine ⟨fun h1 h2 _ => ⟨by omega, by omega⟩, fun h1 h2 => ⟨by omega, by omega⟩⟩

/-- The weather limits of category D are exactly those of the sheltered-waters definition (art. 3 a)). -/
theorem catD_matches_sheltered (bf w : Nat) :
    catSuitable .D bf w 0 = shelteredWaters 0 false bf w := by
  simp [catSuitable, catLimits, shelteredWaters, catDMaxOccasionalWaveCm]

/-! ## Art. 8: navigation-zone types -/

inductive ErType | t1 | t2 | t3 | t4 | t5
  deriving DecidableEq, Repr

/-- Source: DL 93/2018 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Design categories admissible for each navigation type. -/
def typeAllowsCat : ErType → DesignCat → Bool
  | .t1, c => c == .A
  | .t2, c => c == .A || c == .B
  | .t3, c => c != .D
  | .t4, c => c != .D
  | .t5, _ => true

/-- Where a craft is (sea distances rounded up to whole miles). -/
structure Position where
  milesFromCoast : Nat
  milesFromShelter : Nat
  inShelteredWaters : Bool   -- art. 3 a)
  inInteriorWaters : Bool
  deriving Repr

/-- Source: DL 93/2018 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Area limit for each type: none; 200 miles; 40 miles; 25 miles of a shelter and 6 of the coast; sheltered or interior waters within 3 miles of a shelter. -/
def withinArea : ErType → Position → Bool
  | .t1, _ => true
  | .t2, p => decide (p.milesFromCoast ≤ 200)
  | .t3, p => decide (p.milesFromCoast ≤ 40)
  | .t4, p => decide (p.milesFromShelter ≤ 25) && decide (p.milesFromCoast ≤ 6)
  | .t5, p => p.inShelteredWaters || (p.inInteriorWaters && decide (p.milesFromShelter ≤ 3))

/-- Source: DL 93/2018 [decreto] art. 8 n.º 2 b) (vigor 1900-01-01). Navigation allowed: within the type's area, and a type-5 craft moved only by oars not beyond one mile of the coast. -/
def navigationAllowed (t : ErType) (p : Position) (oarsOnly : Bool) : Bool :=
  withinArea t p && (t != .t5 || !oarsOnly || decide (p.milesFromCoast ≤ 1))

/-- Source: DL 93/2018 [decreto] art. 8 n.º 2 a) (vigor 1900-01-01). Navigation lights are required unless a type-5 craft sails between sunrise and sunset. -/
def lightsRequired (t : ErType) (daytime : Bool) : Bool := !(t == .t5 && daytime)

/-- Source: DL 93/2018 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Jet skis and motorised boards may not navigate between sunset and sunrise, save exceptional AMN authorisation requested via BMar with safety safeguarded. -/
def nightNavigationAllowed (jetSkiOrBoard daytime amnAuthorised safetyEnsured : Bool) : Bool :=
  !jetSkiOrBoard || daytime || (amnAuthorised && safetyEnsured)

/-- The ocean-going area chain is nested: type 4 ⊆ type 3 ⊆ type 2 ⊆ type 1. -/
theorem area_nested (p : Position) :
    (withinArea .t4 p → withinArea .t3 p) ∧ (withinArea .t3 p → withinArea .t2 p) ∧
    (withinArea .t2 p → withinArea .t1 p) := by
  simp [withinArea]; refine ⟨fun _ h => by omega, fun h => by omega⟩

/-! ## Art. 13: exterior markings -/

/-- Source: DL 93/2018 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Minimum character height of the identification set: 6 cm for type 5, 10 cm otherwise. -/
def minCharHeightCm : ErType → Nat
  | .t5 => 6
  | _ => 10

/-- Source: DL 93/2018 [decreto] art. 13 n.º 5 (vigor 1900-01-01). Auxiliary craft: name of the main craft followed by «AUX», characters ≥ 6 cm. -/
def auxMinCharHeightCm : Nat := 6

inductive MarkPlace | stern | bothQuarters
  deriving DecidableEq, Repr

/-- Source: DL 93/2018 [decreto] art. 13 n.os 1-2 (vigor 1900-01-01). The identification set goes on the stern, or on both quarters when the stern cannot carry it legibly. -/
def markPlace (sternLegible : Bool) : MarkPlace := if sternLegible then .stern else .bothQuarters

/-- Source: DL 93/2018 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Types 1 to 4 must show only the name on both sides (or dodgers). -/
def nameOnSidesRequired (t : ErType) : Bool := t != .t5

/-- Source: DL 93/2018 [decreto] art. 13 n.os 3, 7, 8 (vigor 1900-01-01). Marking compliance: characters high enough; jet skis/motorised boards need only the art. 11 n.º 1 b), c) elements (`reducedSetShown`); traditional craft may adapt the markings only with DGRM authorisation. -/
def markingsCompliant (t : ErType) (charHeightCm : Nat) (jetSkiOrBoard reducedSetShown : Bool)
    (adaptedTraditional dgrmAuth : Bool) : Bool :=
  if jetSkiOrBoard then reducedSetShown
  else if adaptedTraditional then dgrmAuth
  else decide (charHeightCm ≥ minCharHeightCm t)

/-! ## Art. 16: craft without prior registration -/

/-- Source: DL 93/2018 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Auxiliary craft ≤ 2,5 m and ≤ 4,5 kW need no registration, survey, inspection or fee. -/
def auxExempt (auxiliary : Bool) (lenCm powerW : Nat) : Bool :=
  auxiliary && decide (lenCm ≤ 250) && decide (powerW ≤ 4500)

/-- Source: DL 93/2018 [decreto] art. 16 n.º 3 (vigor 1900-01-01). DGRM deadline (days) to issue a trial-navigation authorisation. -/
def trialAuthDeadlineDays : Nat := 5

/-- Source: DL 93/2018 [decreto] art. 16 n.os 2, 4, 5 (vigor 1900-01-01). A trial navigation of an unregistered craft is lawful when authorised, for one voyage or for at most six months, and only in restricted coastal (type 4) or sheltered (type 5) areas, whatever the craft's classification. -/
def trialNavigationLawful (authorised singleVoyage : Bool) (periodMonths : Nat) (p : Position) : Bool :=
  authorised && (singleVoyage || decide (periodMonths ≤ 6)) &&
  (withinArea .t4 p || withinArea .t5 p)

/-- Even a craft designed for ocean navigation cannot go beyond the type-4/type-5 areas on trial. -/
theorem trial_beyond_six_miles_unlawful (p : Position) (h : p.milesFromCoast > 6)
    (hs : p.inShelteredWaters = false) (hi : p.inInteriorWaters = false) (a s : Bool) (m : Nat) :
    trialNavigationLawful a s m p = false := by
  simp [trialNavigationLawful, withinArea, hs, hi]; intros; omega

/-! ## Arts. 18-20, 24: registration -/

inductive Authority | DGRM | AMN
  deriving DecidableEq, Repr

/-- Source: DL 93/2018 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The request goes to DGRM for types 1-3 and to AMN for types 4-5. -/
def registrationAuthority : ErType → Authority
  | .t1 | .t2 | .t3 => .DGRM
  | .t4 | .t5 => .AMN

/-- Source: DL 93/2018 [decreto] art. 24 n.º 2 (vigor 1900-01-01). No initial survey for craft assessed under the Directive, or CE-marked with EU declaration from a post-construction assessment less than 10 years old. -/
def initialSurveyExempt (assessedUnderDirective coveredByDirective ceMarked euDeclaration : Bool)
    (postConstructionAgeMonths : Nat) : Bool :=
  assessedUnderDirective ||
  (coveredByDirective && ceMarked && euDeclaration && decide (postConstructionAgeMonths < 10 * 12))

/-- Source: DL 93/2018 [decreto] art. 18 n.os 3-4 (vigor 1900-01-01). Deadline (days) for the technical information: 15, reduced to 5 when no initial survey is needed. -/
def technicalInfoDays (surveyNeeded : Bool) : Nat := if surveyNeeded then 15 else 5

/-- Source: DL 93/2018 [decreto] art. 18 n.os 5-7 (vigor 1900-01-01). Name approval 2 days, registration 5 days, booklet 1 day. -/
def registrationTailDays : Nat := 2 + 5 + 1

/-- Source: DL 93/2018 [decreto] art. 18 n.os 3-7 (vigor 1900-01-01). Maximum total of the successive deadlines from request to booklet. -/
def registrationMaxDays (surveyNeeded : Bool) : Nat := technicalInfoDays surveyNeeded + registrationTailDays

theorem registration_total :
    registrationMaxDays true = 23 ∧ registrationMaxDays false = 13 := by decide

inductive Alteration | ownership | characteristicsOrZone
  deriving DecidableEq, Repr

/-- Source: DL 93/2018 [decreto] art. 19 (vigor 1900-01-01). Maximum days for an alteration: ownership 10 days (new booklet); characteristics or zone follow the art. 18 procedure. -/
def alterationMaxDays : Alteration → (surveyNeeded : Bool) → Nat
  | .ownership, _ => 10
  | .characteristicsOrZone, s => registrationMaxDays s

inductive CancelGround | transferAbroad | sale | dismantling | loss
  deriving DecidableEq, Repr

/-- Source: DL 93/2018 [decreto] art. 20 n.os 1-3 (vigor 1900-01-01). Cancellation by the AMN local bodies: on request on one of the listed grounds (within 10 days), or ex officio when duly reasoned. Returns the deadline when cancellation is due on request. -/
def cancellation (onRequest : Option CancelGround) (exOfficioReasoned : Bool) : Option Nat × Bool :=
  (onRequest.map (fun _ => 10), exOfficioReasoned)

/-! ## Art. 25: periodic survey -/

/-- Source: DL 93/2018 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Survey periodicity (years): 10 in general; 5 for length > 24 m, wooden hull > 12 m, or more than 20 years since first registration. -/
def surveyPeriodYears (lenCm : Nat) (woodHull : Bool) (monthsSinceFirstReg : Nat) : Nat :=
  if decide (lenCm > 2400) || (woodHull && decide (lenCm > 1200)) || decide (monthsSinceFirstReg > 240)
  then 5 else 10

/-- Source: DL 93/2018 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Reading A: next survey (months since first registration) fixed by the status at the last survey. -/
def nextSurveyA (lenCm : Nat) (wood : Bool) (lastMonth : Nat) : Nat :=
  lastMonth + 12 * surveyPeriodYears lenCm wood lastMonth

/-- Source: DL 93/2018 [decreto] art. 25 n.º 2 c) (vigor 1900-01-01). Reading B: once the craft passes 20 years since first registration the 5-year cadence applies, counted from the last survey. -/
def nextSurveyB (lenCm : Nat) (wood : Bool) (lastMonth : Nat) : Nat :=
  if surveyPeriodYears lenCm wood 0 = 5 then lastMonth + 60
  else if lastMonth + 120 ≤ 240 then lastMonth + 120
  else max (lastMonth + 60) 241

/-- A plain 10 m plastic craft surveyed at exactly 20 years: next due at 30 years (A) or 25 years (B). -/
theorem survey_readings_differ_at_twenty :
    nextSurveyA 1000 false 240 = 360 ∧ nextSurveyB 1000 false 240 = 300 := by decide

/-- Source: DL 93/2018 [decreto] art. 25 n.º 3 (vigor 1900-01-01). Extra periodic survey required on an alteration of main characteristics or zone that changes technical characteristics (and the craft is not to be placed on the market). -/
def alterationSurveyRequired (technicalChange notForMarket : Bool) : Bool := technicalChange && notForMarket

/-- Source: DL 93/2018 [decreto] art. 25 n.º 4 (vigor 1900-01-01). The owner may ask for an underwater survey instead of the dry one if the craft is under 20 years old and nothing at the last survey or otherwise casts doubt on the hull. -/
def underwaterSubstitutionAllowed (craftAgeMonths : Nat) (relevantObservation otherDoubt : Bool) : Bool :=
  decide (craftAgeMonths < 240) && !relevantObservation && !otherDoubt

/-! ## Art. 33: insurance -/

/-- Source: DL 93/2018 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Compulsory third-party liability insurance: types 1-4; type 5 with engine; type 5 under sail longer than 7 m. -/
def insuranceRequired (t : ErType) (engine sail : Bool) (lenCm : Nat) : Bool :=
  match t with
  | .t5 => engine || (sail && decide (lenCm > 700))
  | _ => true

/-! ## Art. 35: licences -/

inductive Licence | altoMar | costa | patraoLocal | marinheiro | marinheiroJunior
  deriving DecidableEq, Repr

/-- A voyage to be commanded. -/
structure Voyage where
  milesFromCoast : Nat       -- for the júnior licence: from the low-water line
  milesFromShelter : Nat
  daytime : Bool
  inSightOfCoast : Bool
  lenCm : Nat
  powerW : Nat
  jetSkiOrBoard : Bool
  deriving Repr

/-- Source: DL 93/2018 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Whether a licence entitles its holder (of the given age) to command the voyage; `powerAdequate` is the judgment of d) ii). -/
def licenceCovers (l : Licence) (age : Nat) (v : Voyage) (powerAdequate : Bool) : Bool :=
  match l with
  | .altoMar => true
  | .costa => decide (v.milesFromCoast ≤ 40)
  | .patraoLocal => v.inSightOfCoast && decide (v.milesFromShelter ≤ 25) && decide (v.milesFromCoast ≤ 6)
  | .marinheiro =>
      v.daytime && decide (v.milesFromCoast ≤ 3) && decide (v.milesFromShelter ≤ 10) &&
      (if age < 18 then v.jetSkiOrBoard || (decide (v.lenCm ≤ 600) && decide (v.powerW ≤ 22500))
       else decide (v.lenCm ≤ 1200) && powerAdequate)
  | .marinheiroJunior =>
      v.daytime && decide (v.milesFromCoast ≤ 1) && decide (v.milesFromShelter ≤ 3) &&
      decide (v.lenCm ≤ 600) && decide (v.powerW ≤ 4500)

/-- A 17-year-old marinheiro may command a 150 kW jet ski; an adult holder whose certification is not judged adequate for that power may not. -/
theorem minor_jetski_any_power :
    let v : Voyage := ⟨1, 1, true, true, 350, 150000, true⟩
    licenceCovers .marinheiro 17 v false = true ∧ licenceCovers .marinheiro 19 v false = false := by
  decide

/-- Patrão de costa does not reach the whole type-2 area (200 miles): only alto-mar does. -/
theorem costa_short_of_type2 :
    let v : Voyage := ⟨100, 100, true, false, 1500, 0, false⟩
    withinArea .t2 ⟨100, 100, false, false⟩ = true ∧ licenceCovers .costa 40 v true = false ∧
    licenceCovers .altoMar 40 v true = true := by decide

/-- Patrão local covers every in-sight position of the type-4 area, and patrão de costa every type-3 position. -/
theorem local_covers_type4 (p : Position) (v : Voyage) (hc : v.milesFromCoast = p.milesFromCoast)
    (hs : v.milesFromShelter = p.milesFromShelter) (hv : v.inSightOfCoast = true) (a : Nat) (pa : Bool) :
    (withinArea .t4 p = true → licenceCovers .patraoLocal a v pa = true) ∧
    (withinArea .t3 p = true → licenceCovers .costa a v pa = true) := by
  simp [withinArea, licenceCovers, hc, hs, hv]

/-- Source: DL 93/2018 [decreto] art. 35 n.º 3 a) (vigor 1900-01-01). Minimum age: 8 (júnior), 16 (marinheiro), 18 (others). -/
def minAge : Licence → Nat
  | .marinheiroJunior => 8
  | .marinheiro => 16
  | _ => 18

/-- An applicant for a licence. -/
structure Applicant where
  age : Nat
  literate : Bool
  compulsorySchooling : Bool
  canSwim : Bool
  parentalAuth : Bool
  medicallyFit : Bool
  certAgeMonths : Nat     -- age of the medical certificate at admission to the exam
  trainingPassed : Bool
  deriving Repr

/-- Source: DL 93/2018 [decreto] art. 35 n.º 3 (vigor 1900-01-01). Cumulative requirements: minimum age, literacy (compulsory schooling for costa/alto-mar exams), swimming, parental authorisation under 18, fitness certified within six months before the exam, training passed. -/
def eligible (l : Licence) (a : Applicant) : Bool :=
  decide (a.age ≥ minAge l) && a.literate &&
  (!(l == .costa || l == .altoMar) || a.compulsorySchooling) &&
  a.canSwim && (decide (a.age ≥ 18) || a.parentalAuth) &&
  a.medicallyFit && decide (a.certAgeMonths < 6) && a.trainingPassed

/-- Parental authorisation can matter only for the júnior and marinheiro licences. -/
theorem parental_auth_only_for_young (l : Licence) (a : Applicant)
    (h : l ≠ .marinheiroJunior ∧ l ≠ .marinheiro) :
    eligible l a = eligible l { a with parentalAuth := true } := by
  cases l <;> simp only [eligible, minAge] at h ⊢ <;> cases decide (18 ≤ a.age) <;> simp_all

/-- Source: DL 93/2018 [decreto] art. 35 n.º 4 (vigor 1900-01-01). A júnior holder acquires the marinheiro licence at 16 by passing an assessment exam. -/
def juniorUpgrade (age : Nat) (examPassed : Bool) : Bool := decide (age ≥ 16) && examPassed

/-- Source: DL 93/2018 [decreto] art. 35 n.º 6 (vigor 1900-01-01). Alto-mar, costa and local licences entitle the holder to operate GMDSS radio equipment. -/
def gmdssOperator (l : Licence) : Bool := l == .altoMar || l == .costa || l == .patraoLocal

/-- Source: DL 93/2018 [decreto] art. 35 n.º 7 (vigor 1900-01-01). A holder may steer a craft beyond his licence only under the command of someone whose licence suffices. -/
def mayHelm (ownCovers commanderCovers : Bool) : Bool := ownCovers || commanderCovers

/-- Source: DL 93/2018 [decreto] art. 35 n.º 8 (vigor 1900-01-01). In the Azores and Madeira a costa or local holder may make an inter-island voyage beyond his limits when the regional service authorises it on safety grounds. -/
def interIslandAllowed (l : Licence) (covers regionalAuthorisation : Bool) : Bool :=
  covers || ((l == .costa || l == .patraoLocal) && regionalAuthorisation)

/-! ## Art. 37: renewal -/

/-- Source: DL 93/2018 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Age at which a licence issued or renewed at `ageAtIssue` must be renewed: 70, then every 5 years from 70, every 2 years from 80. -/
def renewalDueAge (ageAtIssue : Nat) : Nat :=
  if ageAtIssue < 70 then 70 else if ageAtIssue < 80 then ageAtIssue + 5 else ageAtIssue + 2

theorem renewal_at_79_runs_past_80 : renewalDueAge 79 = 84 := by decide

/-- Source: DL 93/2018 [decreto] art. 37 n.º 2 (vigor 1900-01-01). The renewal request must be made at least 30 days before expiry. -/
def renewalRequestTimely (daysBeforeExpiry : Nat) : Bool := decide (daysBeforeExpiry ≥ 30)

/-- Source: DL 93/2018 [decreto] art. 37 n.os 3, 7 (vigor 1900-01-01). Renewal requires a medical certificate; after expiry it also requires passing an exam. -/
def renewalGranted (expired medicalCert examPassed : Bool) : Bool :=
  medicalCert && (!expired || examPassed)

/-- Source: DL 93/2018 [decreto] art. 37 n.º 6 (vigor 1900-01-01). Changes of identity/residence or loss of a requirement must be reported to DGRM within 90 days. -/
def changeReportedInTime (daysAfter : Nat) : Bool := decide (daysAfter ≤ 90)

/-! ## Arts. 38-39: equivalence and recognition -/

/-- Source: DL 93/2018 [decreto] art. 38 n.os 1-2 (vigor 1900-01-01). Exam-free licence for seafarers and listed students: proof of category/training and fitness certificate obtained within six months before the request. -/
def equivalenceGranted (seafarerOrStudent proofGiven : Bool) (certAgeMonths : Nat) : Bool :=
  seafarerOrStudent && proofGiven && decide (certAgeMonths < 6)

/-- Source: DL 93/2018 [decreto] art. 38 n.º 3 (vigor 1900-01-01). Exam-free licence for holders of a third-country licence still valid and issued under analogous conditions. -/
def thirdCountryExchange (stillValid analogous : Bool) : Bool := stillValid && analogous

/-- Source: DL 93/2018 [decreto] art. 38 n.º 4 (vigor 1900-01-01). School-sport pupils may be exempted from training (never from the exam), only for the júnior and marinheiro licences. -/
def trainingWaiver (l : Licence) (schoolSport compatibleContent : Bool) : Bool :=
  (l == .marinheiroJunior || l == .marinheiro) && schoolSport && compatibleContent

inductive Issuer | eu | thirdCountry
  deriving DecidableEq, Repr

/-- Source: DL 93/2018 [decreto] art. 39 n.os 1-3, 5 (vigor 1900-01-01). Recognition: automatic for EU licences; for third countries by DGRM if issued under analogous requirements (declaration within 5 days). No national licence is issued in either case. -/
def recognised : Issuer → (analogous dgrmDecides : Bool) → Bool
  | .eu, _, _ => true
  | .thirdCountry, a, d => a && d

/-- Source: DL 93/2018 [decreto] art. 39 n.º 5 (vigor 1900-01-01). DGRM deadline (days) for the third-country recognition declaration. -/
def recognitionDeclarationDays : Nat := 5

/-! ## Arts. 41-42: training bodies -/

/-- Source: DL 93/2018 [decreto] art. 41 n.os 1-4 (vigor 1900-01-01). Accreditation requires the full file (identification, courses, premises, craft and material, coordinator and certified trainers) and the compulsory insurance. -/
def accreditable (fileComplete insurance : Bool) : Bool := fileComplete && insurance

/-- Source: DL 93/2018 [decreto] art. 41 n.os 2-3 (vigor 1900-01-01). DGRM deadlines (days): 5 for the conformity check, 20 for accreditation from submission of the complete file. -/
def accreditationDeadlines : Nat × Nat := (5, 20)

/-- Source: DL 93/2018 [decreto] art. 41 n.º 5 (vigor 1900-01-01). «formação» rectangle (height × width, cm): 10 × 90 for craft under 6 m, 20 × 180 otherwise. -/
def trainingSignCm (lenCm : Nat) : Nat × Nat := if lenCm < 600 then (10, 90) else (20, 180)

/-- Source: DL 93/2018 [decreto] art. 42 n.os 1-2 (vigor 1900-01-01). Accreditation lasts 5 years; a renewal request made less than 30 days before expiry is processed as a new application (`false`). -/
def treatedAsRenewal (daysBeforeExpiry : Nat) : Bool := decide (daysBeforeExpiry ≥ 30)

/-- Source: DL 93/2018 [decreto] art. 42 n.º 1 (vigor 1900-01-01). Accreditation period in years. -/
def accreditationYears : Nat := 5

/-- Source: DL 93/2018 [decreto] art. 42 n.os 3-4 (vigor 1900-01-01). Suspension lasts until regularisation, at most 6 months; failure to cure within the set period leads to cancellation. Returns (suspension months, cancelled). -/
def suspensionOutcome (monthsNeeded : Nat) (curedInTime : Bool) : Nat × Bool :=
  (min monthsNeeded 6, !curedInTime)

/-! ## Art. 44: exams -/

/-- Rank of licences for art. 44 n.º 5. -/
def rank : Licence → Nat
  | .altoMar => 5 | .costa => 4 | .patraoLocal => 3 | .marinheiro => 2 | .marinheiroJunior => 1

/-- Source: DL 93/2018 [decreto] art. 44 n.º 4 (vigor 2019-06-29). Theory and practical tests, each eliminatory. -/
def examPassed (theory practical : Bool) : Bool := theory && practical

/-- Source: DL 93/2018 [decreto] art. 44 n.os 5-7 (vigor 2019-06-29). Valid examining panel: DGRM examiner holding a licence of equal or higher category, at most two supporting members meeting the same condition, and for patrão exams GMDSS general-operator training in the examiner or a supporter. -/
def panelValid (target lead : Licence) (assistants : List Licence) (leadGmdss assistantGmdss : Bool) : Bool :=
  decide (rank lead ≥ rank target) && decide (assistants.length ≤ 2) &&
  assistants.all (fun a => decide (rank a ≥ rank target)) &&
  (!(target == .altoMar || target == .costa || target == .patraoLocal) || leadGmdss || assistantGmdss)

/-- Source: DL 93/2018 [decreto] art. 44 n.º 8 (vigor 2019-06-29). DGRM issues the electronic licence within 5 days of the result. -/
def licenceIssueDays : Nat := 5

/-! ## Art. 45: beaches -/

inductive Beach | bathing | other
  deriving DecidableEq, Repr

/-- Source: DL 93/2018 [decreto] art. 45 n.os 1-2 (vigor 1900-01-01). Near bathing beaches no navigation within 300 m of the water's edge except in access corridors at reduced speed, perpendicular to the coast; other beaches free; a portaria may restrict either. -/
def beachNavigationAllowed (b : Beach) (distM : Nat) (inCorridor reducedSpeed perpendicular portariaBan : Bool) : Bool :=
  !portariaBan &&
  match b with
  | .other => true
  | .bathing => decide (distM > 300) || (inCorridor && reducedSpeed && perpendicular)

/-- A beach craft without motor or sail inside the 300 m bathing strip is outside the decree, so the art. 45 ban
never reaches it. -/
theorem beach_craft_outside_bathing_ban (s : ScopeFacts) (hb : s.beachCraftNoMotorSail = true)
    (hd : s.distFromShoreM ≤ 300) :
    excluded s = true ∧ beachNavigationAllowed .bathing s.distFromShoreM false false false false = false := by
  simp [excluded, beachNavigationAllowed, hb, hd]

/-! ## Art. 51: station licence -/

/-- Source: DL 93/2018 [decreto] art. 51 n.º 2 (vigor 1900-01-01). Station licence issued by DGRM within 5 days, with no expiry (`none`). -/
def stationLicence : Nat × Option Nat := (5, none)

/-! ## Arts. 54-56: coimas and revenue -/

inductive Tier | minor | serious
  deriving DecidableEq, Repr

/-- Offences of art. 54 (n.º 1 a)-h) and n.º 2 a)-r)). -/
inductive Offence
  | idElements | exteriorMarkings | jetSkiId | traditionalMarkings | nationalFlag | clubFlags | waterSkiCrew | marinaInfo
  | navLimits | noRegistration | trialUnauthorised | unauthorisedSurveyor | periodicSurvey | extraordinarySurvey
  | construction | equipment | overcapacity | navRules | rescue | noInsurance | noLicence | unaccreditedTraining
  | trainingInsurance | beaches | reservoirs | specialVoyages
  deriving DecidableEq, Repr

/-- Source: DL 93/2018 [decreto] art. 54 n.os 1-2 (vigor 1900-01-01). Tier of each offence. -/
def tier : Offence → Tier
  | .idElements | .exteriorMarkings | .jetSkiId | .traditionalMarkings | .nationalFlag | .clubFlags
  | .waterSkiCrew | .marinaInfo => .minor
  | _ => .serious

/-- Source: DL 93/2018 [decreto] art. 54 n.os 1-3 (vigor 1900-01-01). Coima frame in cents: € 50-1 500 / € 250-2 500 (minor), € 300-3 000 / € 600-12 000 (serious), for natural/legal persons; limits halved for negligence or attempt. -/
def coimaFrame (o : Offence) (legalPerson negligentOrAttempt : Bool) : Cents × Cents :=
  let (lo, hi) : Cents × Cents :=
    match tier o, legalPerson with
    | .minor, false => (5000, 150000)
    | .minor, true => (25000, 250000)
    | .serious, false => (30000, 300000)
    | .serious, true => (60000, 1200000)
  if negligentOrAttempt then (lo / 2, hi / 2) else (lo, hi)

/-- Every frame is non-empty, and halving is exact (all limits are even numbers of cents). -/
theorem coimaFrame_wellFormed (o : Offence) (lp n : Bool) :
    (coimaFrame o lp n).1 ≤ (coimaFrame o lp n).2 ∧
    (coimaFrame o lp true).1 * 2 = (coimaFrame o lp false).1 ∧
    (coimaFrame o lp true).2 * 2 = (coimaFrame o lp false).2 := by
  cases o <;> cases lp <;> cases n <;> decide

/-- Source: DL 93/2018 [decreto] art. 55 n.os 1-3 (vigor 1900-01-01). DGRM files and instructs offences n.º 2 d)-f) and n); otherwise the authority of art. 53 that learns of it (`false`). -/
def dgrmInstructs (o : Offence) : Bool :=
  o == .unauthorisedSurveyor || o == .periodicSurvey || o == .extraordinarySurvey || o == .unaccreditedTraining

/-- Source: DL 93/2018 [decreto] art. 55 n.º 4 (vigor 1900-01-01). Shares of coima proceeds (milli-percent): State, instructing entity, DGRM, AMN, IRN, Fundo Azul, GAMA. -/
def fineShares : List Rate := [60000, 10000, 10000, 5000, 2500, 10000, 2500]

/-- Source: DL 93/2018 [decreto] art. 56 n.º 2 (vigor 1900-01-01). Shares of survey fees (milli-percent): surveying entity, DGRM, Fundo Azul, AMN, GAMA. -/
def surveyFeeShares : List Rate := [70000, 10000, 10000, 7500, 2500]

theorem fineShares_total : fineShares.foldl (· + ·) 0 = 100000 := by decide
theorem surveyFeeShares_total : surveyFeeShares.foldl (· + ·) 0 = 100000 := by decide

end Law.Acts.DL_93_2018.P013
