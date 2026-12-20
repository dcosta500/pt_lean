import Law.Common

/-!
# DL 191/1998 — Lifesaving appliances regulation (annex), batch 028

Rescue boats (arts. 140–142), stowage of survival craft (art. 143), launching appliances (arts. 145–146),
embarkation ladders (art. 151), line-throwing appliances (art. 152) and rigid buoyant apparatus (art. 153).

## Articles formalized ([anexo])
140 (rescue boat: 3,8 m < L < 8,5 m, 5 seated + 1 lying, bow cover ≥ 15 %, 6 kn for 4 h, tow at 2 kn, engine rules,
petrol outboard condition), 141 (equipment list, thermal aids = max(2, 10 % of capacity), rigid / inflated extras),
142 (inflated rescue boats: exemption from art. 86 n.os 3 and 5, load tests 4× at 20 ± 3 °C and 1,1× at −30 °C,
buoyancy subdivision, 75 kg per person, 0,17 m³ per person, transom ≤ 20 % of length), 143 (stowage: 2 m above
waterline at heel min(20°, deck-edge immersion), < 5 min launch by two crew, lifeboat distances from propeller /
ship's stern by ship type and length, raft transfer when one side lacks capacity), 145 (launching at trim 10° /
heel 20°, gravity or stored energy, winch tests 1,5× / 1,1×, system test 2,2×, safety factors 4,5 / 6),
146 (lowering speed S ≥ 0,4 + 0,02 H, hoisting ≥ 0,3 m/s, cut-outs, brakes), 151 (ladder steps and side ropes),
152 (≥ 4 rockets of ≥ 230 m, ≥ 4 lines of ≥ 2 kN), 153 (drop test max(h, 6 m), iron weight max(22,5 kg/m, 29 kg),
grablines, ≤ 60 kg).

## Modelling choices and readings
* Lengths in mm, masses in g, speeds in mm/s or tenths of a knot, load factors in tenths, angles in degrees (Nat).
* Requirements of other articles that these articles incorporate by reference (arts. 86–92, 94 in art. 140 n.º 1;
  chapters 19–23 in art. 143 n.º 7; chapter 9 in art. 141 m); arts. 88 and 113 in art. 145 n.º 12) are Bool inputs:
  their content is not stated here.
* Judgment words ("suficiente", "adequado", "o mais possível", "sempre que possível") are Bool inputs.
* Art. 140 n.º 5 "manobrar a uma velocidade até 6 nós": read as able to make 6 knots, sustained ≥ 4 h.
* Art. 141 m): "ajudas térmicas suficientes para 10 %" read as ⌈10 % of capacity⌉.
* Art. 142 n.º 2 c) "temperatura ambiente de -30ºC": the test is at exactly −30 °C (literal).
* Art. 143 n.º 3 "entre 80 m e 120 m": inclusive; at exactly 120 m both n.º 3 and n.º 4 apply (cumulative, they
  measure different distances: `cargo120_both_rules`).
* Art. 146 n.º 6 in mm and mm/s: S ≥ 400 + H/50, i.e. 50·S ≥ 20000 + H (exact).
* Art. 153 n.º 3: required iron weight in g is ⌈22,5 · L(mm)⌉ with a 29 kg floor.

## Findings
* `twin_symmetric_unsatisfiable`, `twin_smaller_reading_excludes_equal`,
  `twin_smaller_reading_larger_dominates`: depends on the reading. Art. 142 n.º 5 admits two tubes
  «em que o volume total de uma não deve ser superior a 60% do volume da outra».
  - the limit binds each tube in relation to the other: no pair of positive volumes meets it, and
    the option of two tubes cannot be used;
  - it binds only the smaller tube: the option can be used, and no defect of that kind exists. Equal
    tubes are excluded and the larger one holds at least 62,5 % of the total volume, an unusual rule
    but not an impossible one. The compliance check uses this reading.
  DL 155/2003 (anexo2, Parte C) has the same limit, «não seja superior a 60% do volume da outra».
  The international rule from which the article comes is not in the database, so whether the
  sentence is a translation error is not settled here.

## Notes (not findings)
* Art. 141 n.os 4–5 list extras for "rígidas" and "insufláveis" boats; art. 140 n.º 2 also allows combined
  rigid/inflated boats, for which neither list applies literally (`combined_kit_ignores_extras`); art. 140 n.º 3
  ("requisitos específicos da presente regra") may be meant to cover them. Art. 141 says "insufláveis" where
  art. 142 says "pneumáticas" (terminology only).
* Art. 142 n.º 5 "se um dos compartimentos se avariar, o outro possa suportar": "o outro" fits the twin-tube case
  only; for the five-compartment case we read it as "the remaining compartments".
* Art. 153 n.º 6: thickness > 305 mm → two grablines, < 305 mm → one at mid-height; exactly 305 mm is not
  regulated (`grabline_gap_305`), a measure-zero gap.
* Art. 145 n.º 7 says "carga máxima de carregamento" where n.º 6 says "carga máxima de funcionamento"; read as the
  same load.

## Left out
Pure design-quality requirements without a decidable condition beyond a Bool (e.g. art. 145 n.º 5 maintenance,
art. 146 n.º 7 how the maximum lowering speed is set — a parameter here).
-/

namespace Law.Acts.DL_191_1998.P028

/-! ## Art. 140 — rescue boats, general requirements -/

inductive HullType | rigid | inflated | combined
  deriving DecidableEq, Repr

inductive Engine | none | inboard | outboard
  deriving DecidableEq, Repr

/-- Source: DL 191/1998 [anexo] art. 140 n.º 2 a) (vigor 1900-01-01). Length strictly above 3,8 m and below 8,5 m (mm). -/
def rescueBoatLengthOk (lenMm : Nat) : Bool := 3800 < lenMm && lenMm < 8500

/-- Source: DL 191/1998 [anexo] art. 140 n.º 4 (vigor 1900-01-01). Without sufficient sheer, a bow cover over ≥ 15 % of the length. -/
def bowCoverOk (sufficientSheer : Bool) (lenMm coverMm : Nat) : Bool :=
  sufficientSheer || 15 * lenMm ≤ 100 * coverMm

structure RescueBoat where
  /-- n.º 1: requirements of arts. 86–92 (listed paragraphs) and 94 n.os 1–2, judged elsewhere. -/
  meetsReferencedArticles : Bool
  hull : HullType
  /-- n.º 3: specific requirements for combined boats. -/
  combinedSpecificOk : Bool
  lengthMm : Nat
  seated : Nat
  lying : Nat
  sufficientSheer : Bool
  bowCoverMm : Nat
  /-- n.º 5: speed the boat can sustain (tenths of a knot) and for how long (minutes). -/
  speedTenthsKn : Nat
  enduranceMin : Nat
  /-- n.º 6: open-sea mobility (judgment) and speed towing the largest liferaft fully loaded. -/
  openSeaManoeuvrable : Bool
  towSpeedTenthsKn : Nat
  engine : Engine
  rudderIntegralWithOutboard : Bool
  petrol : Bool
  approvedFuelSystem : Bool
  tankFireExplosionProtection : Bool
  permanentTowingDevices : Bool
  watertightLockers : Bool

/-- Source: DL 191/1998 [anexo] art. 140 n.º 9 (vigor 1900-01-01). A petrol outboard is allowed only with an approved fuel system and fire/explosion-protected tanks (fixed engines stay under art. 91, an input). -/
def petrolOutboardOk (b : RescueBoat) : Bool :=
  match b.engine with
  | .outboard => !b.petrol || (b.approvedFuelSystem && b.tankFireExplosionProtection)
  | _ => true

/-- Source: DL 191/1998 [anexo] art. 140 n.º 7 (vigor 1900-01-01). Fixed or outboard engine; n.º 8: an outboard carries the rudder and tiller. -/
def engineOk (b : RescueBoat) : Bool :=
  match b.engine with
  | .none => false
  | .inboard => true
  | .outboard => b.rudderIntegralWithOutboard

/-- Source: DL 191/1998 [anexo] art. 140 n.º 1 (vigor 1900-01-01). Whole-article compliance of a rescue boat (n.os 1–11). -/
def rescueBoatOk (b : RescueBoat) : Bool :=
  b.meetsReferencedArticles
  && (match b.hull with | .combined => b.combinedSpecificOk | _ => true)
  && rescueBoatLengthOk b.lengthMm
  && 5 ≤ b.seated && 1 ≤ b.lying
  && bowCoverOk b.sufficientSheer b.lengthMm b.bowCoverMm
  && 60 ≤ b.speedTenthsKn && 240 ≤ b.enduranceMin
  && b.openSeaManoeuvrable && 20 ≤ b.towSpeedTenthsKn
  && engineOk b && petrolOutboardOk b
  && b.permanentTowingDevices && b.watertightLockers

/-- Both length bounds are strict: exactly 3,8 m and 8,5 m fail. -/
theorem length_bounds_strict : rescueBoatLengthOk 3800 = false ∧ rescueBoatLengthOk 8500 = false := by decide

/-- A compliant rescue boat is within the length window, accommodates at least six people and has an engine. -/
theorem rescueBoatOk_spec (b : RescueBoat) (h : rescueBoatOk b = true) :
    3800 < b.lengthMm ∧ b.lengthMm < 8500 ∧ 6 ≤ b.seated + b.lying ∧ b.engine ≠ .none := by
  simp only [rescueBoatOk, rescueBoatLengthOk, Bool.and_eq_true, decide_eq_true_eq, and_assoc] at h
  obtain ⟨_, _, h1, h2, h3, h4, _, _, _, _, _, he, _⟩ := h
  refine ⟨h1, h2, by omega, ?_⟩
  intro hn; simp [engineOk, hn] at he

/-- The bow cover never needs to exceed 1 275 mm (15 % of the longest admissible boat). -/
theorem bowCover_at_most_1275 (len : Nat) (hl : rescueBoatLengthOk len = true) :
    bowCoverOk false len 1275 = true := by
  simp [rescueBoatLengthOk, bowCoverOk] at *; omega

/-! ## Art. 141 — rescue boat equipment -/

/-- Source: DL 191/1998 [anexo] art. 141 n.º 3 m) (vigor 1900-01-01). Thermal aids: at least two, or enough for 10 % of capacity if more. -/
def thermalAidsRequired (capacity : Nat) : Nat := max 2 ((capacity + 9) / 10)

structure Searchlight where
  /-- range (m) at which a light-coloured 18 m-wide object is lit at night -/
  rangeM : Nat
  totalHours : Nat
  continuousHours : Nat

/-- Source: DL 191/1998 [anexo] art. 141 n.º 3 k) (vigor 1900-01-01). Searchlight: 18 m object at 180 m, 6 h total, 3 h continuous. -/
def searchlightOk (s : Searchlight) : Bool :=
  180 ≤ s.rangeM && 6 ≤ s.totalHours && 3 ≤ s.continuousHours

structure RescueKit where
  /-- n.os 1–2: secured with lanyards, boathooks free, stowed without hampering launch (judgment). -/
  stowedProperly : Bool
  oarsSufficient : Bool
  rowlockPerOarSecured : Bool
  floatingBailers : Nat
  litCompass : Bool
  seaAnchorWithLines : Bool
  seaAnchorLineM : Nat
  /-- e): painter attached to the release device of art. 92 n.º 11, at the forward end. -/
  painterOk : Bool
  buoyantLineM : Nat
  buoyantLineTowsRaft : Bool
  morseTorchWithSpares : Bool
  whistle : Bool
  firstAidKit : Bool
  lifebuoys : Nat
  lifebuoyLineM : Nat
  searchlight : Searchlight
  radarReflector : Bool
  /-- m): thermal aids meeting chapter 9 -/
  thermalAids : Nat
  -- n.º 4, rigid boats
  boathook : Bool
  bucket : Bool
  knifeAndHatchet : Bool
  -- n.º 5, inflated boats
  buoyantKnife : Bool
  sponges : Nat
  manualPump : Bool
  repairKit : Bool
  safetyBoathook : Bool

/-- Source: DL 191/1998 [anexo] art. 141 n.º 3 (vigor 1900-01-01). The common equipment list a)–m) for a boat of the given capacity. -/
def commonKitOk (capacity : Nat) (k : RescueKit) : Bool :=
  k.stowedProperly && k.oarsSufficient && k.rowlockPerOarSecured
  && 2 ≤ k.floatingBailers && k.litCompass
  && k.seaAnchorWithLines && 10 ≤ k.seaAnchorLineM
  && k.painterOk && 50 ≤ k.buoyantLineM && k.buoyantLineTowsRaft
  && k.morseTorchWithSpares && k.whistle && k.firstAidKit
  && 2 ≤ k.lifebuoys && 30 ≤ k.lifebuoyLineM
  && searchlightOk k.searchlight && k.radarReflector
  && thermalAidsRequired capacity ≤ k.thermalAids

/-- Source: DL 191/1998 [anexo] art. 141 n.º 4 (vigor 1900-01-01). Extras for rigid boats; n.º 5 extras for inflated boats; combined boats: no list applies literally. -/
def extraKitOk (hull : HullType) (k : RescueKit) : Bool :=
  match hull with
  | .rigid => k.boathook && k.bucket && k.knifeAndHatchet
  | .inflated => k.buoyantKnife && 2 ≤ k.sponges && k.manualPump && k.repairKit && k.safetyBoathook
  | .combined => true

/-- Source: DL 191/1998 [anexo] art. 141 n.º 1 (vigor 1900-01-01). Full equipment compliance (n.os 1–5). -/
def rescueKitOk (hull : HullType) (capacity : Nat) (k : RescueKit) : Bool :=
  commonKitOk capacity k && extraKitOk hull k

/-- The two-aid floor governs every boat accommodating up to 20 persons. -/
theorem thermalAids_floor (c : Nat) (h : c ≤ 20) : thermalAidsRequired c = 2 := by
  simp only [thermalAidsRequired]; omega

/-- Thermal aids are monotone in capacity. -/
theorem thermalAids_mono (a b : Nat) (h : a ≤ b) : thermalAidsRequired a ≤ thermalAidsRequired b := by
  simp only [thermalAidsRequired]; omega

/-- Note: for a combined rigid/inflated boat, kit compliance does not depend on any n.º 4 / n.º 5 extra. -/
theorem combined_kit_ignores_extras (c : Nat) (k : RescueKit) :
    rescueKitOk .combined c k = commonKitOk c k := by
  simp [rescueKitOk, extraKitOk]

/-! ## Art. 142 — inflated rescue boats -/

/-- Source: DL 191/1998 [anexo] art. 142 n.º 1 (vigor 1900-01-01). Inflated rescue boats are exempt from art. 86 n.os 3 and 5. -/
def art86ParagraphApplies (hull : HullType) (n : Nat) : Bool :=
  match hull with
  | .inflated => !(n == 3 || n == 5)
  | _ => true

structure LoadTest where
  tempC : Int
  factorTenths : Nat
  valvesOperative : Bool
  held : Bool

/-- Source: DL 191/1998 [anexo] art. 142 n.º 2 b) (vigor 1900-01-01). Test at 20 ± 3 °C with 4× the fully loaded weight, relief valves operative. -/
def warmTestOk (t : LoadTest) : Bool :=
  decide (17 ≤ t.tempC) && decide (t.tempC ≤ 23) && 40 ≤ t.factorTenths && t.valvesOperative && t.held

/-- Source: DL 191/1998 [anexo] art. 142 n.º 2 c) (vigor 1900-01-01). Test at −30 °C with 1,1× the fully loaded weight, relief valves operative. -/
def coldTestOk (t : LoadTest) : Bool :=
  decide (t.tempC = -30) && 11 ≤ t.factorTenths && t.valvesOperative && t.held

inductive Buoyancy
  | single (compartments : Nat) (approxEqualVolumes : Bool)
  | twin (volA volB : Nat)

/-- Literal symmetric reading of art. 142 n.º 5: neither tube exceeds 60 % of the other. -/
def twinOkSymmetric (a b : Nat) : Bool := 100 * a ≤ 60 * b && 100 * b ≤ 60 * a

/-- Source: DL 191/1998 [anexo] art. 142 n.º 5 (vigor 1900-01-01). Satisfiable reading for twin tubes: the smaller is ≤ 60 % of the larger. -/
def twinOkSmallerVsLarger (a b : Nat) : Bool := 100 * min a b ≤ 60 * max a b

/-- Source: DL 191/1998 [anexo] art. 142 n.º 5 (vigor 1900-01-01). Subdivision: one tube with ≥ 5 near-equal compartments, or two tubes (satisfiable reading). -/
def subdivisionOk : Buoyancy → Bool
  | .single n eq => 5 ≤ n && eq
  | .twin a b => 0 < a && 0 < b && twinOkSmallerVsLarger a b

structure InflatedRescueBoat where
  launchRecoveryStrength : Bool
  warmTest : LoadTest
  coldTest : LoadTest
  weatherOnOpenDeck : Bool
  daysAfloatWithstood : Nat
  /-- n.º 4: serial number, maker, date of manufacture (besides art. 94 n.os 1–2) -/
  marked : Bool
  buoyancy : Buoyancy
  persons : Nat
  /-- n.º 5: buoyancy left (kg) after loss of the worst compartment / tube, and positive freeboard all round -/
  residualBuoyancyKg : Nat
  positiveFreeboard : Bool
  tubeVolumeLitres : Nat
  valvesPerCompartment : Bool
  abrasionProtection : Bool
  /-- n.º 9: transom distance from the stern end (mm), if a transom exists -/
  transomFromSternMm : Option Nat
  lengthMm : Nat
  reinforcementsAndLifelines : Bool
  keptInflated : Bool

/-- Source: DL 191/1998 [anexo] art. 142 n.º 6 (vigor 1900-01-01). Tube volume ≥ 0,17 m³ (170 l) per person. -/
def tubeVolumeOk (persons litres : Nat) : Bool := 170 * persons ≤ litres

/-- Source: DL 191/1998 [anexo] art. 142 n.º 9 (vigor 1900-01-01). A transom, if any, at most 20 % of the overall length from the stern. -/
def transomOk (lenMm : Nat) : Option Nat → Bool
  | none => true
  | some d => 100 * d ≤ 20 * lenMm

/-- Source: DL 191/1998 [anexo] art. 142 n.º 2 (vigor 1900-01-01). Whole-article compliance of an inflated rescue boat (n.os 2–11). -/
def inflatedRescueBoatOk (b : InflatedRescueBoat) : Bool :=
  b.launchRecoveryStrength && warmTestOk b.warmTest && coldTestOk b.coldTest
  && b.weatherOnOpenDeck && 30 ≤ b.daysAfloatWithstood && b.marked
  && subdivisionOk b.buoyancy
  && 75 * b.persons ≤ b.residualBuoyancyKg && b.positiveFreeboard
  && tubeVolumeOk b.persons b.tubeVolumeLitres
  && b.valvesPerCompartment && b.abrasionProtection
  && transomOk b.lengthMm b.transomFromSternMm
  && b.reinforcementsAndLifelines && b.keptInflated

/-- Finding that depends on the reading: if the 60 % limit of art. 142 n.º 5 binds each tube in
relation to the other, no pair of positive volumes meets it. No such defect if it binds only the
smaller tube. -/
theorem twin_symmetric_unsatisfiable (a b : Nat) (h : twinOkSymmetric a b = true) : a = 0 ∧ b = 0 := by
  simp [twinOkSymmetric] at h; omega

/-- The other reading of art. 142 n.º 5, in which the limit binds only the smaller tube: two equal
tubes are excluded. -/
theorem twin_smaller_reading_excludes_equal (a : Nat) (h : 0 < a) : twinOkSmallerVsLarger a a = false := by
  simp [twinOkSmallerVsLarger]; omega

/-- Under that same reading the larger tube holds at least 62,5 % of the total volume. -/
theorem twin_smaller_reading_larger_dominates (a b : Nat) (h : twinOkSmallerVsLarger a b = true) :
    5 * (a + b) ≤ 8 * max a b := by
  simp only [twinOkSmallerVsLarger, decide_eq_true_eq] at h
  rcases Nat.le_total a b with hab | hab
  · rw [Nat.min_eq_left hab, Nat.max_eq_right hab] at h; rw [Nat.max_eq_right hab]; omega
  · rw [Nat.min_eq_right hab, Nat.max_eq_left hab] at h; rw [Nat.max_eq_left hab]; omega

/-- The exemption from art. 86 n.os 3 and 5 touches no other paragraph and no other hull type. -/
theorem art86_exemption_scope (h : HullType) (n : Nat) :
    art86ParagraphApplies h n = false ↔ h = .inflated ∧ (n = 3 ∨ n = 5) := by
  cases h <;> by_cases h3 : n = 3 <;> simp_all [art86ParagraphApplies]

/-! ## Art. 143 — stowage of survival craft -/

/-- Source: DL 191/1998 [anexo] art. 143 n.º 1 b) (vigor 1900-01-01). Heel to be considered: 20° or the deck-edge immersion angle, whichever is less. -/
def stowageHeelDeg (deckEdgeImmersionDeg : Nat) : Nat := min 20 deckEdgeImmersionDeg

/-- Source: DL 191/1998 [anexo] art. 143 n.º 1 b) (vigor 1900-01-01). Embarkation position ≥ 2 m above the waterline (worst case up to `stowageHeelDeg`), except throw-overboard rafts. -/
def embarkationHeightOk (throwOverboardRaft : Bool) (minClearanceMm : Nat) : Bool :=
  throwOverboardRaft || 2000 ≤ minClearanceMm

/-- Source: DL 191/1998 [anexo] art. 143 n.º 1 c) (vigor 1900-01-01). Two crew embark and launch in less than five minutes. -/
def launchTimeOk (seconds : Nat) : Bool := seconds < 300

inductive ShipKind | cargo | passenger
  deriving DecidableEq, Repr

/-- Source: DL 191/1998 [anexo] art. 143 n.º 3 (vigor 1900-01-01). Cargo ships 80–120 m: lifeboat stern at least one boat length from the propeller. -/
def propellerRuleApplies (k : ShipKind) (shipLenMm : Nat) : Bool :=
  k == .cargo && 80000 ≤ shipLenMm && shipLenMm ≤ 120000

/-- Source: DL 191/1998 [anexo] art. 143 n.º 4 (vigor 1900-01-01). Cargo ships ≥ 120 m and passenger ships ≥ 80 m: lifeboat stern ≥ 1,5 boat lengths forward of the ship's stern. -/
def sternRuleApplies (k : ShipKind) (shipLenMm : Nat) : Bool :=
  match k with
  | .cargo => 120000 ≤ shipLenMm
  | .passenger => 80000 ≤ shipLenMm

/-- Source: DL 191/1998 [anexo] art. 143 n.º 3 (vigor 1900-01-01). Lifeboat position against n.os 3 and 4. -/
def lifeboatPositionOk (k : ShipKind) (shipLenMm boatLenMm boatSternToPropellerMm boatSternToShipSternMm : Nat) :
    Bool :=
  (!propellerRuleApplies k shipLenMm || boatLenMm ≤ boatSternToPropellerMm)
  && (!sternRuleApplies k shipLenMm || 15 * boatLenMm ≤ 10 * boatSternToShipSternMm)

/-- Source: DL 191/1998 [anexo] art. 143 n.º 9 (vigor 1900-01-01). Throw-overboard rafts must be easily transferable unless each side has raft capacity for all on board. -/
def raftTransferRequired (portCapacity starboardCapacity personsOnBoard : Nat) : Bool :=
  !(personsOnBoard ≤ portCapacity && personsOnBoard ≤ starboardCapacity)

/-- Source: DL 191/1998 [anexo] art. 143 n.º 8 (vigor 1900-01-01). Davit rafts within reach of the hooks, unless transfer means stay operative within the n.º 1 b) limits. -/
def davitRaftReachOk (withinHookReach transferMeansOperative : Bool) : Bool :=
  withinHookReach || transferMeansOperative

/-- The heel considered never exceeds 20°. -/
theorem stowageHeel_le_20 (d : Nat) : stowageHeelDeg d ≤ 20 := Nat.min_le_left _ _

/-- At exactly 120 m a cargo ship is under both n.º 3 and n.º 4 (cumulative, different distances). -/
theorem cargo120_both_rules : propellerRuleApplies .cargo 120000 = true ∧ sternRuleApplies .cargo 120000 = true := by
  decide

/-- Cargo ships under 80 m and passenger ships under 80 m have no numeric lifeboat-position rule (only n.º 2). -/
theorem small_ships_no_distance_rule (k : ShipKind) (L b p s : Nat) (h : L < 80000) :
    lifeboatPositionOk k L b p s = true := by
  cases k <;> simp [lifeboatPositionOk, propellerRuleApplies, sternRuleApplies] <;> omega

/-! ## Art. 145 — launching appliances, general -/

/-- Source: DL 191/1998 [anexo] art. 145 n.º 1 (vigor 1998-08-09). Safe launching at trim up to 10° and heel up to 20°, loaded or not (capability angles). -/
def launchAnglesOk (trimCapDeg heelCapDeg : Nat) : Bool := 10 ≤ trimCapDeg && 20 ≤ heelCapDeg

/-- Source: DL 191/1998 [anexo] art. 145 n.º 6 (vigor 1998-08-09). Winch tests: static ≥ 1,5× and dynamic ≥ 1,1× the maximum working load (tenths). -/
def winchTestsOk (staticTenths dynamicAtMaxSpeedTenths : Nat) : Bool :=
  15 ≤ staticTenths && 11 ≤ dynamicAtMaxSpeedTenths

/-- Source: DL 191/1998 [anexo] art. 145 n.º 7 (vigor 1998-08-09). Launching system and fittings other than winches: static proof load ≥ 2,2×. -/
def systemTestOk (staticTenths : Nat) : Bool := 22 ≤ staticTenths

inductive LaunchComponent | davitOrWinchStructure | fallOrBlockOrLink
  deriving DecidableEq, Repr

/-- Source: DL 191/1998 [anexo] art. 145 n.º 9 (vigor 1998-08-09). Minimum safety factor (tenths) on maximum working load against breaking load: 4,5 structure, 6 falls/blocks/links. -/
def minSafetyFactorTenths : LaunchComponent → Nat
  | .davitOrWinchStructure => 45
  | .fallOrBlockOrLink => 60

inductive PowerSource | gravity | storedMechanical | shipPower
  deriving DecidableEq, Repr

structure LaunchingAppliance where
  trimCapDeg : Nat
  heelCapDeg : Nat
  /-- n.º 2: tankers, chemical and gas carriers: operates at the 20° MARPOL heel on the lower side -/
  tankerKind : Bool
  operatesAtMarpolHeel : Bool
  power : PowerSource
  handlesFullAndLight : Bool
  onePersonOperable : Bool
  winchStaticTenths : Nat
  winchDynamicTenths : Nat
  systemStaticTenths : Nat
  structureFactorTenths : Nat
  fallFactorTenths : Nat
  iceProof : Bool
  recoversWithCrew : Bool

/-- Source: DL 191/1998 [anexo] art. 145 n.º 3 (vigor 1998-08-09). Whole-article compliance (n.os 1–4, 6–11). -/
def launchingApplianceOk (a : LaunchingAppliance) : Bool :=
  launchAnglesOk a.trimCapDeg a.heelCapDeg
  && (!a.tankerKind || a.operatesAtMarpolHeel)
  && (a.power != .shipPower) && a.handlesFullAndLight && a.onePersonOperable
  && winchTestsOk a.winchStaticTenths a.winchDynamicTenths
  && systemTestOk a.systemStaticTenths
  && minSafetyFactorTenths .davitOrWinchStructure ≤ a.structureFactorTenths
  && minSafetyFactorTenths .fallOrBlockOrLink ≤ a.fallFactorTenths
  && a.iceProof && a.recoversWithCrew

/-- Fittings other than winches face a heavier static proof (2,2×) than winches (1,5×): passing n.º 7 implies the n.º 6 a) static level. -/
theorem system_test_dominates_winch_static (t : Nat) (h : systemTestOk t = true) : 15 ≤ t := by
  simp [systemTestOk] at h; omega

/-! ## Art. 146 — launching appliances using falls and a winch -/

/-- Source: DL 191/1998 [anexo] art. 146 n.º 6 (vigor 1998-08-09). Lowering speed S ≥ 0,4 + 0,02·H (S in mm/s, H in mm from davit head to light waterline). -/
def loweringSpeedOk (heightMm speedMmS : Nat) : Bool := 20000 + heightMm ≤ 50 * speedMmS

/-- Source: DL 191/1998 [anexo] art. 146 n.º 9 (vigor 1998-08-09). Rescue boats hoisted fully loaded at ≥ 0,3 m/s. -/
def rescueHoistSpeedOk (speedMmS : Nat) : Bool := 300 ≤ speedMmS

/-- Source: DL 191/1998 [anexo] art. 146 n.º 8 (vigor 1998-08-09). The appliance keeps the speed within [minimum of n.º 6, design maximum of n.º 7]. -/
def loweringEnvelopeOk (heightMm maxSpeedMmS speedMmS : Nat) : Bool :=
  loweringSpeedOk heightMm speedMmS && speedMmS ≤ maxSpeedMmS

/-- Source: DL 191/1998 [anexo] art. 146 n.º 5 (vigor 1998-08-09). Automatic cut-outs before the davit arms reach the stops, unless the motor is designed to avoid the stresses. -/
def cutoutRequired (poweredDavitRecovery motorPreventsOverstress : Bool) : Bool :=
  poweredDavitRecovery && !motorPreventsOverstress

/-- Source: DL 191/1998 [anexo] art. 146 n.º 11 (vigor 1998-08-09). A manual brake is applied unless the operator (or a mechanism he works) holds it off. -/
def manualBrakeApplied (heldOffByOperator : Bool) : Bool := !heldOffByOperator

structure FallsWinch where
  fallsRotationCorrosionResistant : Bool
  /-- n.º 2: multiple drum without compensation: falls pay out evenly at hoisting speed -/
  multipleDrumUncompensated : Bool
  evenPayout : Bool
  forRescueBoat : Bool
  poweredWinch : Bool
  manualRecovery : Bool
  handlesStillUnderPower : Bool
  poweredDavitRecovery : Bool
  motorPreventsOverstress : Bool
  hasCutouts : Bool
  heightMm : Nat
  minAchievedLoweringMmS : Nat
  maxLoweringMmS : Nat
  overspeedLimiter : Bool
  hoistMmS : Nat
  brakesHoldFullLoad : Bool
  brakesProtected : Bool

/-- Source: DL 191/1998 [anexo] art. 146 n.º 1 (vigor 1998-08-09). Whole-article compliance (n.os 1–6, 8–10; n.º 11 via `manualBrakeApplied`). -/
def fallsWinchOk (w : FallsWinch) : Bool :=
  w.fallsRotationCorrosionResistant
  && (!w.multipleDrumUncompensated || w.evenPayout)
  && (!w.forRescueBoat || w.poweredWinch)
  && w.manualRecovery && w.handlesStillUnderPower
  && (!cutoutRequired w.poweredDavitRecovery w.motorPreventsOverstress || w.hasCutouts)
  && loweringEnvelopeOk w.heightMm w.maxLoweringMmS w.minAchievedLoweringMmS
  && w.overspeedLimiter
  && (!w.forRescueBoat || rescueHoistSpeedOk w.hoistMmS)
  && w.brakesHoldFullLoad && w.brakesProtected

/-- The minimum lowering speed is monotone in height. -/
theorem loweringSpeed_mono (h1 h2 s : Nat) (hh : h1 ≤ h2) (ok : loweringSpeedOk h2 s = true) :
    loweringSpeedOk h1 s = true := by
  simp [loweringSpeedOk] at *; omega

/-- Even at zero height the minimum lowering speed (0,4 m/s) exceeds the rescue-boat hoisting minimum (0,3 m/s). -/
theorem lowering_min_exceeds_hoist_min (h s : Nat) (ok : loweringSpeedOk h s = true) : 400 ≤ s := by
  simp [loweringSpeedOk] at ok; omega

/-- The n.º 6 / n.º 7 envelope is feasible exactly when the design maximum itself meets the n.º 6 minimum. -/
theorem envelope_feasible_iff (h m : Nat) :
    (∃ s, loweringEnvelopeOk h m s = true) ↔ loweringSpeedOk h m = true := by
  constructor
  · rintro ⟨s, hs⟩
    simp [loweringEnvelopeOk, loweringSpeedOk] at *; omega
  · intro hm; exact ⟨m, by simp [loweringEnvelopeOk, hm]⟩

/-! ## Art. 151 — embarkation ladders -/

/-- Source: DL 191/1998 [anexo] art. 151 n.º 2 c) (vigor 1998-08-09). Step at least 480 × 115 × 25 mm (excluding non-slip coating). -/
def stepDimsOk (lenMm widthMm thickMm : Nat) : Bool := 480 ≤ lenMm && 115 ≤ widthMm && 25 ≤ thickMm

/-- Source: DL 191/1998 [anexo] art. 151 n.º 2 d) (vigor 1998-08-09). Step spacing between 300 mm and 380 mm. -/
def stepSpacingOk (gapMm : Nat) : Bool := 300 ≤ gapMm && gapMm ≤ 380

/-- Source: DL 191/1998 [anexo] art. 151 n.º 3 (vigor 1998-08-09). Side ropes: unsheathed manila ≥ 65 mm, whole from the top step, spliced ends; n.º 4: other material at least equivalent. -/
def sideRopeOk (manila : Bool) (sizeMm : Nat) (atLeastEquivalent wholeFromTop splicedEnds : Bool) : Bool :=
  (if manila then 65 ≤ sizeMm else atLeastEquivalent) && wholeFromTop && splicedEnds

structure Ladder where
  handholds : Bool
  stepMaterialOk : Bool
  nonSlip : Bool
  steps : List (Nat × Nat × Nat)
  gaps : List Nat
  stepsHorizontal : Bool
  ropes : List (Bool × Nat × Bool × Bool × Bool)

/-- Source: DL 191/1998 [anexo] art. 151 n.º 1 (vigor 1998-08-09). Whole-article compliance of an embarkation ladder. -/
def ladderOk (l : Ladder) : Bool :=
  l.handholds && l.stepMaterialOk && l.nonSlip && l.stepsHorizontal
  && l.steps.all (fun (a, b, c) => stepDimsOk a b c)
  && l.gaps.all stepSpacingOk
  && l.ropes.length == 2
  && l.ropes.all (fun (m, s, e, w, sp) => sideRopeOk m s e w sp)

/-! ## Art. 152 — line-throwing appliances -/

structure LineThrower where
  reasonablyAccurate : Bool
  rocketRangesM : List Nat
  lineBreakingN : List Nat
  instructions : Bool
  stowedWeatherproof : Bool

/-- Source: DL 191/1998 [anexo] art. 152 n.º 1 (vigor 1900-01-01). ≥ 4 rockets of ≥ 230 m in good weather, ≥ 4 lines of ≥ 2 kN, instructions; n.º 2 weatherproof stowage. -/
def lineThrowerOk (t : LineThrower) : Bool :=
  t.reasonablyAccurate
  && 4 ≤ (t.rocketRangesM.filter (230 ≤ ·)).length
  && 4 ≤ (t.lineBreakingN.filter (2000 ≤ ·)).length
  && t.instructions && t.stowedWeatherproof

/-! ## Art. 153 — rigid buoyant apparatus -/

/-- Source: DL 191/1998 [anexo] art. 153 n.º 2 (vigor 1900-01-01). Drop-test height: stowage height above waterline, but at least 6 m (mm). -/
def dropTestHeightMm (stowageHeightMm : Nat) : Nat := max stowageHeightMm 6000

/-- Source: DL 191/1998 [anexo] art. 153 n.º 3 (vigor 1900-01-01). Iron weight on either side: 22,5 kg per metre of length (g, rounded up), never below 29 kg. -/
def ironWeightG (lengthMm : Nat) : Nat := max ((45 * lengthMm + 1) / 2) 29000

inductive GrablineLayout | twoLines | oneAtMidHeight | unregulated
  deriving DecidableEq, Repr

/-- Source: DL 191/1998 [anexo] art. 153 n.º 6 (vigor 1900-01-01). Thickness > 305 mm: two grablines; < 305 mm: one at mid-height. -/
def grablineLayout (thickMm : Nat) : GrablineLayout :=
  if 305 < thickMm then .twoLines else if thickMm < 305 then .oneAtMidHeight else .unregulated

/-- Source: DL 191/1998 [anexo] art. 153 n.º 5 (vigor 1900-01-01). Loops = persons supported, fixing points ≤ 300 mm apart, sag 150–200 mm (dry). -/
def grablineLoopsOk (persons loops maxFixGapMm sagMm : Nat) (floatPerLoop : Bool) : Bool :=
  loops == persons && maxFixGapMm ≤ 300 && 150 ≤ sagMm && sagMm ≤ 200 && floatPerLoop

structure BuoyantApparatus where
  keepsShapeNoAdjust : Bool
  stowageHeightMm : Nat
  droppedFromMm : Nat
  stableBothSides : Bool
  lengthMm : Nat
  /-- n.º 3: largest iron weight (g) carried from the lifelines on one side without immersing the top -/
  ironWeightCarriedG : Nat
  airCasesNearSides : Bool
  buoyancyNotByInflation : Bool
  persons : Nat
  loops : Nat
  maxFixGapMm : Nat
  sagMm : Nat
  floatPerLoop : Bool
  thicknessMm : Nat
  layout : GrablineLayout
  lifelineDiameterMm : Nat
  lifelinesSecuredAndStrong : Bool
  painter : Bool
  orangeReflective : Bool
  markings : Bool
  massG : Nat
  approvalPlate : Bool

/-- Source: DL 191/1998 [anexo] art. 153 n.º 1 (vigor 1900-01-01). Whole-article compliance of a rigid buoyant apparatus (n.os 1–13). -/
def buoyantApparatusOk (a : BuoyantApparatus) : Bool :=
  a.keepsShapeNoAdjust
  && dropTestHeightMm a.stowageHeightMm ≤ a.droppedFromMm
  && a.stableBothSides && ironWeightG a.lengthMm ≤ a.ironWeightCarriedG
  && a.airCasesNearSides && a.buoyancyNotByInflation
  && grablineLoopsOk a.persons a.loops a.maxFixGapMm a.sagMm a.floatPerLoop
  && (match grablineLayout a.thicknessMm with
      | .unregulated => true
      | l => a.layout == l)
  && 14 ≤ a.lifelineDiameterMm && a.lifelinesSecuredAndStrong
  && a.painter && a.orangeReflective && a.markings
  && a.massG ≤ 60000 && a.approvalPlate

/-- The drop test is never from less than 6 m. -/
theorem dropTest_ge_6m (h : Nat) : 6000 ≤ dropTestHeightMm h := Nat.le_max_right _ _

/-- The 29 kg floor binds exactly for apparatus shorter than about 1,289 m. -/
theorem ironWeight_floor_binds (L : Nat) : ironWeightG L = 29000 ↔ 45 * L ≤ 58000 := by
  simp only [ironWeightG]; omega

/-- Note: exactly 305 mm thickness falls between the two grabline rules. -/
theorem grabline_gap_305 : grablineLayout 305 = .unregulated := by decide

end Law.Acts.DL_191_1998.P028
