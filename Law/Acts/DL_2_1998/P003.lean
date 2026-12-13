import Law.Common

/-!
# Código da Estrada (DL 2/98, anexo), arts. 55 to 80: carriage of children and loads, lights, emergency vehicles,
# level crossings, intersections, parking, motorways, reserved lanes, pollution and noise

## Articles formalized
55, 56, 57, 58, 59, 60 (n.os 1 ranges, 3, 4), 61, 62, 63, 64, 65, 67, 68, 69, 70, 71, 72, 73, 74, 76, 77, 78, 79, 80.

## Modelling choices and readings
* Coimas are in the original currency, **escudos** (5000$00 = `5000`), as the 1998 text states them; `Coima` is a frame
  `lo ≤ hi`. No conversion to euro is applied (the text in the DB is the 1998 wording).
* Facts left to judgment ("perigo ou embaraço", "ruídos incómodos", "avaria", visibility "insuficiente", the load
  "equilibrado") are `Bool` inputs. Limits fixed "em regulamento" (weights, dimensions, emissions, noise) are parameters.
* "se sanção mais grave não for aplicável" (arts. 59 n.º 4, 80 n.º 6) is not decided here: the frame is that of the
  article itself.
* art. 55: "por cada passageiro" is modelled as `n` times the frame, for `n` children carried improperly.
* art. 56 n.º 5 sanctions n.os 1 to 3 (so also the n.º 2 prohibition); n.º 4 is a definition (planes through the
  extreme points) and is not computed.
* art. 58: n.º 2 (definition of indivisible object) and n.º 3 (security "ou outras garantias necessárias") turn on
  judgment and are not encoded; n.º 4 is encoded in `authorisedTransit` (breach of conditions = no authorisation).
  n.º 5: the eight days are counted from the inspection, nominally (`≤ 8`).
* art. 61 n.º 1: the cases a), b), c) overlap (parked outside built-up areas with well-lit surroundings; waiting at a
  level crossing is also a halt). The module resolves by the order of the letters (a before b before c);
  `reading_order_matters` shows that the reverse order gives a different answer.
* art. 62 n.º 1 a): the text has two commas and one "ou" and can be parsed two ways. `faultyLightsPermitted` takes
  the front condition (two low beams, or left low beam plus two front presence lights) AND the rear condition (left
  presence indicator and a brake light when mandatory); `faultyLightsPermittedLiteral` takes the alternative where the
  rear items belong only to the second alternative. `readings_differ_62` gives the case.
* art. 63: the coima of n.º 5 names n.os 2, 3 and 4 only; a breach of n.º 1 has no sanction in this article
  (`coima63_n1_none`); the situation of n.º 1 first alternative is already caught by art. 62 n.º 1 b).
* art. 65 n.º 1: "sem prejuízo do disposto na alínea b) do n.º 1 e no n.º 2 do artigo 31.º" is read as: where those
  provisions apply and prevail (input `art31Prevails`), the duty to yield to the emergency vehicle does not arise.
* art. 74 n.º 1: "cujo comprimento exceda 7 m" is read as qualifying both heavy goods vehicles and combinations.
* art. 60 n.º 3: the exception for reversing and plate lights is read as covering lights only, not reflectors.

## Findings
None.

## Left out
art. 58 n.os 2 and 3; art. 60 n.º 2 (characteristics fixed by regulation); art. 70 n.º 2 (power to restrict parks);
art. 80 n.º 4 (power to regulate alarms).
-/

namespace Law.Acts.DL_2_1998.P003

open Law

/-- A coima frame in escudos (the currency of the 1998 text). -/
structure Coima where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Well-formed frame. -/
def Coima.ok (c : Coima) : Prop := c.lo ≤ c.hi

/-! ## Art. 55: carriage of children -/

/-- Source: DL 2/1998 [anexo] art. 55 n.º 1 (vigor 1900-01-01). Child under 12 in the front seat is prohibited unless the vehicle has no rear seat or an approved restraint adapted to size and weight is used. -/
def childFrontSeatProhibited (ageYears : Nat) (inFrontSeat vehicleHasRearSeat approvedAdaptedRestraint : Bool) : Bool :=
  ageYears < 12 && inFrontSeat && vehicleHasRearSeat && !approvedAdaptedRestraint

/-- Source: DL 2/1998 [anexo] art. 55 n.º 2 (vigor 1900-01-01). Coima of 5000$00 to 25000$00 for each passenger carried improperly, so `n` times the frame. -/
def coima55 (n : Nat) : Coima := ⟨5000 * n, 25000 * n⟩

/-- A child of 12 or more, or in a vehicle without a rear seat, or in an approved restraint, is never caught. -/
theorem child_exceptions (age : Nat) (f r : Bool) :
    (12 ≤ age → childFrontSeatProhibited age f r false = false) ∧
    (∀ a f' x, childFrontSeatProhibited a f' false x = false) ∧
    (∀ a f' r', childFrontSeatProhibited a f' r' true = false) := by
  refine ⟨fun h => ?_, fun a f' x => ?_, fun a f' r' => ?_⟩
  · simp [childFrontSeatProhibited, Nat.not_lt.mpr h]
  · simp [childFrontSeatProhibited]
  · simp [childFrontSeatProhibited]

/-! ## Art. 56: carriage of loads -/

/-- What the vehicle is for, for art. 56 n.º 3 g), h) and i). -/
inductive VehicleUse
  | passengersOrMixed
  | goods
  | goodsBulk
  | other
  deriving DecidableEq, Repr

/-- Facts about a load for art. 56 n.º 3. -/
structure Load where
  vehicleUse : VehicleUse
  /-- a) balance of the vehicle, stopped or moving, is assured. -/
  balanceAssured : Bool
  /-- b) the load cannot fall on the road, sway dangerously or discharge debris. -/
  noFallSwayOrDebris : Bool
  /-- c) the load does not reduce the driver's visibility. -/
  visibilityNotReduced : Bool
  /-- d) the load does not drag on the pavement. -/
  notDragging : Bool
  /-- e) animals' capacity is not exceeded. -/
  animalCapacityNotExceeded : Bool
  /-- f) height in centimetres from the ground. -/
  heightCm : Nat
  /-- g) within the enveloping contours of the vehicle, without hiding lights, signals or plate. -/
  withinContours : Bool
  /-- h) within the length and width of the box. -/
  withinBox : Bool
  /-- h) exceptional condition defined in regulation applies. -/
  regulationExceptionForBox : Bool
  /-- i) bulk load does not exceed the top edge of the sides. -/
  belowSideTop : Bool

/-- Source: DL 2/1998 [anexo] art. 56 n.º 3 (vigor 1900-01-01). All the provisions a) to i) on the arrangement of the load, with the height limit of 4 m (400 cm). -/
def loadArrangementOk (l : Load) : Bool :=
  l.balanceAssured && l.noFallSwayOrDebris && l.visibilityNotReduced && l.notDragging &&
  l.animalCapacityNotExceeded && decide (l.heightCm ≤ 400) &&
  (match l.vehicleUse with
   | .passengersOrMixed => l.withinContours
   | .goods => l.withinBox || l.regulationExceptionForBox
   | .goodsBulk => (l.withinBox || l.regulationExceptionForBox) && l.belowSideTop
   | .other => true)

/-- Source: DL 2/1998 [anexo] art. 56 n.º 1 (vigor 1900-01-01). Loading and unloading is done from the rear or from the side of the carriageway next to whose edge the vehicle is stopped or parked. -/
def loadingPlaceOk (fromRear fromSideAtStoppedEdge : Bool) : Bool := fromRear || fromSideAtStoppedEdge

/-- Source: DL 2/1998 [anexo] art. 56 n.º 2 (vigor 1900-01-01). Moving vehicles or animals loaded so as to endanger or obstruct others or damage pavements, installations, works of art or adjoining buildings is prohibited. -/
def loadedMovementProhibited (dangerOrObstruction damageToRoadOrProperty : Bool) : Bool :=
  dangerOrObstruction || damageToRoadOrProperty

/-- Source: DL 2/1998 [anexo] art. 56 n.º 5 (vigor 1900-01-01). Breach of n.os 1 to 3 is sanctioned with coima of 10000$00 to 50000$00; this decides whether there is a breach. -/
def breach56 (placeOk : Bool) (dangerOrObstruction damage : Bool) (l : Load) : Bool :=
  !placeOk || loadedMovementProhibited dangerOrObstruction damage || !loadArrangementOk l

/-- Source: DL 2/1998 [anexo] art. 56 n.º 5 (vigor 1900-01-01). The frame 10000$00 to 50000$00. -/
def coima56 : Coima := ⟨10000, 50000⟩

/-- A load 4 m high is allowed, 4 m and 1 cm is not (other conditions satisfied). -/
theorem height_limit_cliff (use : VehicleUse) :
    let l : Load := ⟨use, true, true, true, true, true, 400, true, true, false, true⟩
    loadArrangementOk l = true ∧ loadArrangementOk { l with heightCm := 401 } = false := by
  cases use <;> simp [loadArrangementOk]

/-! ## Art. 57 and 58: weights, dimensions and special authorisation -/

/-- Measured weight and dimensions of a vehicle, in kilograms and centimetres. -/
structure Dimensions where
  grossWeightKg : Nat
  lengthCm : Nat
  widthCm : Nat
  heightCm : Nat

/-- Source: DL 2/1998 [anexo] art. 57 n.º 1 (vigor 1900-01-01). A vehicle whose gross weight or dimensions exceed the general limits fixed in regulation (parameter `limit`) may not travel on public roads. -/
def exceedsGeneralLimits (v limit : Dimensions) : Bool :=
  decide (limit.grossWeightKg < v.grossWeightKg) || decide (limit.lengthCm < v.lengthCm) ||
  decide (limit.widthCm < v.widthCm) || decide (limit.heightCm < v.heightCm)

/-- Source: DL 2/1998 [anexo] art. 57 n.º 2 (vigor 1900-01-01). Coima of 100000$00 to 500000$00. -/
def coima57 : Coima := ⟨100000, 500000⟩

/-- Source: DL 2/1998 [anexo] art. 58 n.º 1 (vigor 1900-01-01). A vehicle over the limits, or carrying indivisible objects beyond the box, may transit only with the competent authority's authorisation; by n.º 4 non-compliance with its conditions is equated to having no authorisation. -/
def authorisedTransit (overLimitsOrBeyondBox authorisationGranted conditionsComplied : Bool) : Bool :=
  !overLimitsOrBeyondBox || (authorisationGranted && conditionsComplied)

/-- Source: DL 2/1998 [anexo] art. 58 n.º 5 (vigor 1900-01-01). At inspection, failure to show the authorisation document: coima 10000$00 to 50000$00 if it is presented within eight days, 100000$00 to 500000$00 if it is not presented or there is no authorisation; `none` if shown. -/
def coima58 (shownAtInspection hasAuthorisation : Bool) (daysToPresent : Option Nat) : Option Coima :=
  if shownAtInspection then none
  else if hasAuthorisation && (match daysToPresent with | some d => decide (d ≤ 8) | none => false)
  then some ⟨10000, 50000⟩
  else some ⟨100000, 500000⟩

/-- The two frames of art. 58 n.º 5 do not touch: presenting on day 8 versus day 9 moves the whole frame up
(the maximum of the lenient frame is below the minimum of the heavy one). -/
theorem coima58_cliff :
    coima58 false true (some 8) = some ⟨10000, 50000⟩ ∧ coima58 false true (some 9) = some ⟨100000, 500000⟩ ∧
    (50000 < 100000) := by
  decide

/-! ## Art. 59: general rules on lights -/

/-- Whether the vehicle is moving or stopped/parked. -/
inductive Motion
  | moving
  | stoppedOrParked
  deriving DecidableEq, Repr

/-- Circumstances for art. 59. -/
structure Circumstances59 where
  motion : Motion
  /-- From dusk to dawn. -/
  duskToDawn : Bool
  inTunnel : Bool
  /-- Insufficient visibility (fog, heavy rain, snow, smoke, dust). -/
  insufficientVisibility : Bool
  /-- n.º 2 a): lighting allows easy recognition of the vehicle at 100 m. -/
  recognisableAt100m : Bool
  /-- n.º 2 b): outside the carriageway. -/
  outsideCarriageway : Bool
  /-- n.º 2 c): on roads inside built-up areas. -/
  insideBuiltUpArea : Bool
  /-- n.º 3: in a reversible-direction lane. -/
  reversibleLane : Bool

/-- Source: DL 2/1998 [anexo] art. 59 n.os 1, 2 and 3 (vigor 1900-01-01). Lights are mandatory when moving at night, in tunnels or in poor visibility; when stopped or parked in those circumstances unless a), b) or c) applies; always in a reversible-direction lane. -/
def lightsRequired (c : Circumstances59) : Bool :=
  let circ := c.duskToDawn || c.inTunnel || c.insufficientVisibility
  match c.motion with
  | .moving => c.reversibleLane || circ
  | .stoppedOrParked => circ && !(c.recognisableAt100m || c.outsideCarriageway || c.insideBuiltUpArea)

/-- Source: DL 2/1998 [anexo] art. 59 n.º 4 (vigor 1900-01-01). Coima of 5000$00 to 25000$00, if no graver sanction applies under a special provision. -/
def coima59 : Coima := ⟨5000, 25000⟩

/-- In a reversible lane a moving vehicle must have lights in any circumstance, even by day. -/
theorem reversible_lane_always (c : Circumstances59) (h : c.motion = .moving) (r : c.reversibleLane = true) :
    lightsRequired c = true := by
  simp [lightsRequired, h, r]

/-- A vehicle stopped inside a built-up area is never required to show lights. -/
theorem stopped_in_town_exempt (c : Circumstances59) (h : c.motion = .stoppedOrParked) (b : c.insideBuiltUpArea = true) :
    lightsRequired c = false := by
  simp [lightsRequired, h, b]

/-! ## Art. 60: kinds of lights -/

/-- The kinds of lights in art. 60 n.º 1 a) to i). -/
inductive LightKind
  | highBeam | lowBeam | position | indicator | hazard | brake | reversing | plate | fog
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 60 n.º 1 (vigor 1998-01-31). Reach of the headlamps: the high beam lights the road at least 100 m ahead, the low beam up to 30 m; other kinds have no range in the text. -/
def reachOk : LightKind → Nat → Bool
  | .highBeam, m => decide (100 ≤ m)
  | .lowBeam, m => decide (m ≤ 30)
  | _, _ => true

/-- Source: DL 2/1998 [anexo] art. 60 n.º 1 (vigor 1998-01-31). Hazard lights consist of the simultaneous operation of all the direction indicators. -/
def hazardActive (indicatorsOn : List Bool) : Bool := !indicatorsOn.isEmpty && indicatorsOn.all id

/-- Colour of a light or reflector. -/
inductive Colour
  | red | white | other
  deriving DecidableEq, Repr

/-- Direction towards which the device points. -/
inductive Facing
  | front | rear
  deriving DecidableEq, Repr

/-- A lamp of a given kind or a reflector. -/
inductive Device
  | light (k : LightKind)
  | reflector
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 60 n.º 3 (vigor 1998-01-31). In no case may a red light or reflector point forward, nor, except for reversing and plate lights, a white one point to the rear. -/
def forbiddenColour (d : Device) (c : Colour) (f : Facing) : Bool :=
  (c == .red && f == .front) ||
  (c == .white && f == .rear &&
    (match d with | .light .reversing => false | .light .plate => false | _ => true))

/-- Source: DL 2/1998 [anexo] art. 60 n.º 4 (vigor 1998-01-31). Coima of 10000$00 to 50000$00 for breach of n.º 3. -/
def coima60 : Coima := ⟨10000, 50000⟩

/-- A red light pointing forward is forbidden whatever the kind. -/
theorem red_front_always_forbidden (d : Device) : forbiddenColour d .red .front = true := by
  simp [forbiddenColour]

/-! ## Art. 61: use of lights -/

/-- Headlight selected among presence, low and high beam. -/
inductive Headlight
  | presence | low | high
  deriving DecidableEq, Repr

/-- Situation for art. 61 n.º 1. -/
structure Situation61 where
  /-- Parked (estacionamento) outside built-up areas. -/
  parkedOutsideBuiltUp : Bool
  /-- Waiting for a level crossing to open. -/
  waitingAtLevelCrossing : Bool
  /-- Visibility given to the driver by the lighting of the place, in metres. -/
  visibilityFromLightingM : Nat
  /-- Crossing other vehicles, persons or animals. -/
  crossingOthers : Bool
  /-- Distance to the vehicle ahead, if any, in metres. -/
  distanceToVehicleAheadM : Option Nat
  /-- Approaching a closed level crossing. -/
  approachingClosedCrossing : Bool
  /-- Stopped or halted (paragem ou detenção da marcha). -/
  halted : Bool

/-- Source: DL 2/1998 [anexo] art. 61 n.º 1 a) (vigor 1900-01-01). Presence lights while parked outside built-up areas or waiting for a level crossing to open. -/
def caseA (s : Situation61) : Bool := s.parkedOutsideBuiltUp || s.waitingAtLevelCrossing

/-- Source: DL 2/1998 [anexo] art. 61 n.º 1 b) (vigor 1900-01-01). Low beam where lighting gives at least 100 m of visibility, when crossing others, when less than 100 m behind the vehicle ahead, approaching a closed level crossing, or when halted. -/
def caseB (s : Situation61) : Bool :=
  decide (100 ≤ s.visibilityFromLightingM) || s.crossingOthers ||
  (match s.distanceToVehicleAheadM with | some d => decide (d < 100) | none => false) ||
  s.approachingClosedCrossing || s.halted

/-- Source: DL 2/1998 [anexo] art. 61 n.º 1 a), b) and c) (vigor 1900-01-01). The headlight to be used where lights are mandatory under art. 59: presence in case a), low beam in case b), high beam in all remaining cases (reading: order of the letters). -/
def requiredHeadlight (s : Situation61) : Headlight :=
  if caseA s then .presence else if caseB s then .low else .high

/-- Alternative reading: b) takes precedence over a). -/
def requiredHeadlightBFirst (s : Situation61) : Headlight :=
  if caseB s then .low else if caseA s then .presence else .high

/-- Source: DL 2/1998 [anexo] art. 61 n.º 1 d) (vigor 1900-01-01). Rear fog light required when conditions impose it, on vehicles that must be equipped with it. -/
def rearFogRequired (conditionsImposeIt vehicleMustBeEquipped : Bool) : Bool := conditionsImposeIt && vehicleMustBeEquipped

/-- Source: DL 2/1998 [anexo] art. 61 n.º 2 (vigor 1900-01-01). Fog lights may not be used when weather or environment do not justify it. -/
def fogLightUseProhibited (fogLightOn conditionsJustify : Bool) : Bool := fogLightOn && !conditionsJustify

/-- Source: DL 2/1998 [anexo] art. 61 n.º 3 (vigor 1900-01-01). Vehicles carrying dangerous goods must travel with the low beam on, in addition to n.º 1. -/
def dangerousGoodsLowBeamBreach (carriesDangerousGoods lowBeamOn : Bool) : Bool := carriesDangerousGoods && !lowBeamOn

/-- Source: DL 2/1998 [anexo] art. 61 n.os 4 and 5 (vigor 1900-01-01). High beam used when crossing others, less than 100 m behind the vehicle ahead, or halted: 10000$00 to 50000$00; any other breach of n.os 1 to 3: 5000$00 to 25000$00. -/
def coima61 (s : Situation61) (highBeamOn : Bool) : Coima :=
  let misuse := highBeamOn && (s.crossingOthers ||
    (match s.distanceToVehicleAheadM with | some d => decide (d < 100) | none => false) || s.halted)
  if misuse then ⟨10000, 50000⟩ else ⟨5000, 25000⟩

/-- The cases a) and b) overlap, e.g. halted at a level crossing, so the order in which they are read matters. -/
theorem reading_order_matters :
    ∃ s : Situation61, requiredHeadlight s ≠ requiredHeadlightBFirst s := by
  refine ⟨⟨false, true, 0, false, none, false, true⟩, ?_⟩
  decide

/-- Where neither a) nor b) applies the high beam is required. -/
theorem high_beam_residual (s : Situation61) (a : caseA s = false) (b : caseB s = false) :
    requiredHeadlight s = .high := by
  simp [requiredHeadlight, a, b]

/-! ## Art. 62: lights out of order -/

/-- Working lights of a vehicle with a fault. -/
structure WorkingLights where
  lowBeamCount : Nat
  leftLowBeam : Bool
  frontPositionCount : Nat
  leftPositionIndicator : Bool
  brakeLightCount : Nat
  brakeLightMandatory : Bool
  hazardWorking : Bool

/-- Source: DL 2/1998 [anexo] art. 62 n.º 1 a) (vigor 1900-01-01). Driving with faulty lights is permitted with at least: two low beams, or left low beam and two front presence lights; and a left presence indicator and one brake light at the rear when brake lights are mandatory (reading: rear items required in both alternatives). -/
def faultyLightsPermitted (w : WorkingLights) : Bool :=
  (decide (2 ≤ w.lowBeamCount) || (w.leftLowBeam && decide (2 ≤ w.frontPositionCount))) &&
  w.leftPositionIndicator && (decide (1 ≤ w.brakeLightCount) || !w.brakeLightMandatory)

/-- Source: DL 2/1998 [anexo] art. 62 n.º 1 a) (vigor 1900-01-01). Literal alternative: two low beams alone suffice; or left low beam, two front presence lights, left presence indicator and brake light. -/
def faultyLightsPermittedLiteral (w : WorkingLights) : Bool :=
  decide (2 ≤ w.lowBeamCount) ||
  (w.leftLowBeam && decide (2 ≤ w.frontPositionCount) && w.leftPositionIndicator &&
    (decide (1 ≤ w.brakeLightCount) || !w.brakeLightMandatory))

/-- Source: DL 2/1998 [anexo] art. 62 n.º 1 b) (vigor 1900-01-01). With hazard lights, the vehicle may travel only for the time strictly necessary to reach a place to stop or park. -/
def hazardOnlyPermitted (w : WorkingLights) (strictlyNecessaryToReachStop : Bool) : Bool :=
  w.hazardWorking && strictlyNecessaryToReachStop

/-- Source: DL 2/1998 [anexo] art. 62 n.os 1 and 2 (vigor 1900-01-01). Whether driving with faulty lights is allowed (a or b); otherwise coima of 10000$00 to 50000$00. -/
def drivingWithFaultAllowed (w : WorkingLights) (strictlyNecessaryToReachStop : Bool) : Bool :=
  faultyLightsPermitted w || hazardOnlyPermitted w strictlyNecessaryToReachStop

/-- Source: DL 2/1998 [anexo] art. 62 n.º 2 (vigor 1900-01-01). The frame 10000$00 to 50000$00. -/
def coima62 : Coima := ⟨10000, 50000⟩

/-- The two parsings of n.º 1 a) differ: two working low beams and nothing at the rear is permitted by the literal one only. -/
theorem readings_differ_62 :
    ∃ w : WorkingLights, faultyLightsPermittedLiteral w = true ∧ faultyLightsPermitted w = false :=
  ⟨⟨2, false, 0, false, 0, true, false⟩, by decide, by decide⟩

/-- The rear-items reading is stricter: it implies the literal one. -/
theorem stricter_implies_literal (w : WorkingLights) :
    faultyLightsPermitted w = true → faultyLightsPermittedLiteral w = true := by
  unfold faultyLightsPermitted faultyLightsPermittedLiteral
  cases w with
  | mk a b c d e f g =>
    cases b <;> cases d <;> cases f <;> simp <;> omega

/-! ## Art. 63: danger signalling -/

/-- Situation for art. 63. -/
structure Situation63 where
  /-- Travelling under art. 62 n.º 1 b) (with hazard lights only). -/
  travellingOnHazardOnly : Bool
  specialDanger : Bool
  /-- n.º 2: sudden slow-down due to unforeseen obstacle or special weather/environment. -/
  suddenSlowdown : Bool
  /-- n.º 3 a): forced immobilisation by accident or breakdown representing danger. -/
  immobilisedDangerous : Bool
  /-- n.º 3 b): being towed. -/
  beingTowed : Bool
  hazardLightsWork : Bool

/-- Source: DL 2/1998 [anexo] art. 63 n.os 1, 2 and 3 (vigor 1900-01-01). Hazard lights must be used: n.º 1 (travelling under the faulty-light exception or special danger), n.º 2 (sudden slow-down), n.º 3 (dangerous immobilisation, towing) provided they work. -/
def mustUseHazard (s : Situation63) : Bool :=
  s.travellingOnHazardOnly || s.specialDanger || s.suddenSlowdown ||
  ((s.immobilisedDangerous || s.beingTowed) && s.hazardLightsWork)

/-- Source: DL 2/1998 [anexo] art. 63 n.º 4 (vigor 1900-01-01). In the cases of n.º 3, presence lights must be used if hazard lights cannot. -/
def mustUsePresenceInstead (s : Situation63) : Bool :=
  (s.immobilisedDangerous || s.beingTowed) && !s.hazardLightsWork

/-- Provisions of art. 63 that can be breached. -/
inductive Prov63
  | n1 | n2 | n3 | n4
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 63 n.º 5 (vigor 1900-01-01). Coima of 10000$00 to 50000$00 for breach of n.os 2, 3 and 4 (not n.º 1). -/
def coima63 : Prov63 → Option Coima
  | .n1 => none
  | _ => some ⟨10000, 50000⟩

/-- Breach of n.º 1 carries no coima in this article. -/
theorem coima63_n1_none : coima63 .n1 = none := rfl

/-! ## Art. 64 and 65: emergency vehicles -/

/-- Source: DL 2/1998 [anexo] art. 64 n.º 1 (vigor 1900-01-01). Drivers on an urgent rescue or police mission, signalling adequately, may disregard traffic rules and signs when the mission requires it; orders of traffic agents must always be obeyed. -/
def mayDisregardRules (urgentMission signallingAdequate missionRequires : Bool) : Bool :=
  urgentMission && signallingAdequate && missionRequires

/-- Source: DL 2/1998 [anexo] art. 64 n.º 2 (vigor 1900-01-01). Such drivers must suspend their march at a red regulating light or a mandatory stop sign at an intersection; at the red light they may proceed after due precautions without waiting for the light to change. They may never endanger others. -/
def mustSuspendMarch (redLight stopSign : Bool) : Bool := redLight || stopSign

/-- Source: DL 2/1998 [anexo] art. 64 n.º 2 a) (vigor 1900-01-01). After suspending at a red light the emergency driver may proceed without waiting for the change once precautions are taken. -/
def mayProceedAtRed (redLight precautionsTaken : Bool) : Bool := redLight && precautionsTaken

/-- Source: DL 2/1998 [anexo] art. 64 n.º 3 (vigor 1900-01-01). Use of the signals identifying emergency vehicles is prohibited when not on an urgent mission. -/
def identifyingSignalsProhibited (urgentMission signalsUsed : Bool) : Bool := signalsUsed && !urgentMission

/-- Source: DL 2/1998 [anexo] art. 64 n.º 4 (vigor 1900-01-01). Coima of 10000$00 to 50000$00. -/
def coima64 : Coima := ⟨10000, 50000⟩

/-- Without an urgent mission there is no licence to disregard rules, whatever the other facts. -/
theorem no_mission_no_licence (a b : Bool) : mayDisregardRules false a b = false := by
  simp [mayDisregardRules]

/-- Source: DL 2/1998 [anexo] art. 65 n.os 1, 2 and 3 (vigor 1900-01-01). Every driver must yield to emergency vehicles (unless art. 31 prevails); on congested roads, other drivers must keep as far right as possible, using the shoulder if need be, except on roads with circulation corridors, and on motorways where the shoulder must stay free. -/
structure Yield where
  mustYield : Bool
  keepRight : Bool
  useShoulderIfNeeded : Bool
  keepShoulderFree : Bool
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 65 n.os 1, 2 and 3 (vigor 1900-01-01). What a driver must do when an emergency vehicle approaches (`art31Prevails`: art. 31 n.º 1 b) or n.º 2 applies and prevails). -/
def yieldDuty (art31Prevails roadCongested hasCirculationCorridors isMotorway : Bool) : Yield :=
  let y := !art31Prevails
  let cong := roadCongested && !hasCirculationCorridors
  { mustYield := y
    keepRight := cong && !isMotorway
    useShoulderIfNeeded := cong && !isMotorway
    keepShoulderFree := roadCongested && isMotorway }

/-- Source: DL 2/1998 [anexo] art. 65 n.º 4 (vigor 1900-01-01). Coima of 10000$00 to 50000$00 for breach of n.os 1 and 2. -/
def coima65 : Coima := ⟨10000, 50000⟩

/-! ## Arts. 67 to 69: level crossings and intersections -/

/-- Source: DL 2/1998 [anexo] art. 67 n.os 1 to 3 (vigor 1900-01-01). A driver may start crossing a level crossing only after making sure traffic will not stop them on it; not while barriers are across or moving or when agents or signs forbid; if no protection or signs, only after making sure no train approaches. -/
def mayEnterLevelCrossing (trafficWillNotImmobilise barriersDownOrMoving forbiddenByAgentOrSign : Bool)
    (hasProtectionOrSignals noTrainApproaching : Bool) : Bool :=
  trafficWillNotImmobilise && !barriersDownOrMoving && !forbiddenByAgentOrSign &&
  (hasProtectionOrSignals || noTrainApproaching)

/-- Source: DL 2/1998 [anexo] art. 67 n.º 4 (vigor 1900-01-01). Coima of 20000$00 to 100000$00. -/
def coima67 : Coima := ⟨20000, 100000⟩

/-- Source: DL 2/1998 [anexo] art. 68 n.º 1 (vigor 1900-01-01). After forced immobilisation of a vehicle or animal, or the fall of its load, on a level crossing, the driver must immediately remove it or, if impossible, take measures so that approaching train drivers notice the obstacle. -/
def levelCrossingObstacleDutyMet (removedImmediately removalImpossible warnedTrains : Bool) : Bool :=
  removedImmediately || (removalImpossible && warnedTrains)

/-- Source: DL 2/1998 [anexo] art. 68 n.º 2 (vigor 1900-01-01). Coima of 20000$00 to 100000$00. -/
def coima68 : Coima := ⟨20000, 100000⟩

/-- Source: DL 2/1998 [anexo] art. 69 n.º 1 (vigor 1900-01-01). A driver may not enter an intersection, even where yield rules or lights allow, if it is foreseeable (given traffic intensity) that they will be immobilised in it, disturbing transverse traffic. -/
def intersectionEntryProhibited (foreseeablyImmobilised disturbsCrossTraffic : Bool) : Bool :=
  foreseeablyImmobilised && disturbsCrossTraffic

/-- Source: DL 2/1998 [anexo] art. 69 n.º 2 (vigor 1900-01-01). A driver immobilised in a light-regulated intersection may leave without waiting for their direction to be opened, provided no other users are disturbed. -/
def mayLeaveImmobilised (lightRegulated disturbsOthers : Bool) : Bool := lightRegulated && !disturbsOthers

/-- Source: DL 2/1998 [anexo] art. 69 n.º 3 (vigor 1900-01-01). Coima of 5000$00 to 25000$00 for breach of n.º 1. -/
def coima69 : Coima := ⟨5000, 25000⟩

/-! ## Arts. 70 and 71: parking -/

/-- Source: DL 2/1998 [anexo] art. 70 n.º 1 (vigor 1900-01-01). In signed parking places, drivers may not cross the demarcation lines for purposes other than parking. -/
def crossingParkingLinesProhibited (placeSigned crossesLines forParkingPurpose : Bool) : Bool :=
  placeSigned && crossesLines && !forParkingPurpose

/-- Source: DL 2/1998 [anexo] art. 70 n.º 3 (vigor 1900-01-01). Coima of 5000$00 to 25000$00. -/
def coima70 : Coima := ⟨5000, 25000⟩

/-- Facts about a vehicle in a parking park or zone, for art. 71. -/
structure ParkedVehicle where
  /-- a) used to sell articles or for advertising. -/
  forSaleOrAdvertising : Bool
  /-- b) public-transport vehicle not for hire. -/
  publicTransportNotHired : Bool
  /-- b) exception in local regulation. -/
  localRegulationException : Bool
  /-- c) vehicle category, and the category the park is exclusively assigned to, if any. -/
  category : Nat
  parkExclusiveCategory : Option Nat
  /-- d) time parked and time allowed, in minutes, if limited. -/
  minutesParked : Nat
  timeLimitMinutes : Option Nat
  feeRequired : Bool
  feePaid : Bool

/-- Source: DL 2/1998 [anexo] art. 71 n.º 1 (vigor 1900-01-01). Parking in parks and zones is prohibited for vehicles in cases a) to d): for sale or advertising; public transport not for hire (save local exceptions); category different from the exclusive one; longer than allowed or without paying the fee. -/
def parkingProhibited (v : ParkedVehicle) : Bool :=
  v.forSaleOrAdvertising ||
  (v.publicTransportNotHired && !v.localRegulationException) ||
  (match v.parkExclusiveCategory with | some c => decide (c ≠ v.category) | none => false) ||
  (match v.timeLimitMinutes with | some t => decide (t < v.minutesParked) | none => false) ||
  (v.feeRequired && !v.feePaid)

/-- Source: DL 2/1998 [anexo] art. 71 n.º 2 (vigor 1900-01-01). Coima of 5000$00 to 25000$00. -/
def coima71 : Coima := ⟨5000, 25000⟩

/-! ## Arts. 72 to 74: motorways -/

/-- Kind of road user for art. 72 n.º 1. -/
inductive RoadUser
  | pedestrian | animal | animalDrawn | bicycle | moped
  /-- cylinder capacity in cm3. -/
  | motorcycle (cc : Nat)
  | agricultural | touristTrain
  | otherVehicle
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 72 n.º 1 (vigor 1900-01-01). On signed motorways and accesses the following are prohibited: pedestrians, animals, animal-drawn vehicles, cycles, mopeds, motorcycles up to 50 cm3, agricultural vehicles, tourist trains, and vehicles or combinations unable to reach 40 km/h on the level. -/
def roadUserProhibited (u : RoadUser) (canReach40OnLevel signposted : Bool) : Bool :=
  signposted &&
  (match u with
   | .pedestrian | .animal | .animalDrawn | .bicycle | .moped | .agricultural | .touristTrain => true
   | .motorcycle cc => decide (cc ≤ 50) || !canReach40OnLevel
   | .otherVehicle => !canReach40OnLevel)

/-- Acts prohibited on signed motorways by n.º 2. -/
inductive Act72
  | drivingWithoutRegulationLights
  | stopOrPark (inDesignatedPlace : Bool)
  | uTurn
  | reverse
  | crossDivider
  | teachDriving (legallyAllowed : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 72 n.º 2 (vigor 1900-01-01). On signed motorways and accesses it is prohibited to drive without the regulation lights, to stop or park (even off the carriageway) outside the places designed for it, to turn round, to reverse, to cross the dividers or openings in them, and to teach driving outside the legal cases. -/
def actProhibited (signposted : Bool) : Act72 → Bool
  | .drivingWithoutRegulationLights => signposted
  | .stopOrPark inPlace => signposted && !inPlace
  | .uTurn => signposted
  | .reverse => signposted
  | .crossDivider => signposted
  | .teachDriving legal => signposted && !legal

/-- Source: DL 2/1998 [anexo] art. 72 n.os 3 and 4 (vigor 1900-01-01). Coima for breach of n.º 2: a) and b) 10000$00 to 50000$00; c) to f) 40000$00 to 200000$00. -/
def coima72Act : Act72 → Coima
  | .drivingWithoutRegulationLights => ⟨10000, 50000⟩
  | .stopOrPark _ => ⟨10000, 50000⟩
  | _ => ⟨40000, 200000⟩

/-- Source: DL 2/1998 [anexo] art. 72 n.os 3 and 4 (vigor 1900-01-01). Coima for breach of n.º 1: 10000$00 to 50000$00, or 5000$00 to 25000$00 for a pedestrian; driving in the opposite direction: 40000$00 to 200000$00. -/
def coima72User (u : RoadUser) : Coima :=
  match u with
  | .pedestrian => ⟨5000, 25000⟩
  | _ => ⟨10000, 50000⟩

/-- Source: DL 2/1998 [anexo] art. 72 n.º 4 (vigor 1900-01-01). Driving against the legal direction: coima of 40000$00 to 200000$00. -/
def coima72Opposite : Coima := ⟨40000, 200000⟩

/-- A 50 cm3 motorcycle is excluded, a 51 cm3 one only if it cannot reach 40 km/h. -/
theorem motorcycle_cliff :
    roadUserProhibited (.motorcycle 50) true true = true ∧ roadUserProhibited (.motorcycle 51) true true = false ∧
    roadUserProhibited (.motorcycle 51) false true = true := by
  decide

/-- Source: DL 2/1998 [anexo] art. 73 n.os 1, 2 and 3 (vigor 1900-01-01). Motorways are entered and left only by the intended accesses; where an acceleration lane exists, it must be used, adjusting speed to join the adjacent lane without danger; to leave, the driver must take the rightmost lane in good time and enter the deceleration lane, if any, as soon as possible. -/
def motorwayAccessDutyMet (usesDesignatedAccess : Bool) (accelerationLaneExists usesAccelerationLane joinsWithoutDanger : Bool)
    (leaving : Bool) (rightmostLaneInTime : Bool) (decelerationLaneExists entersDecelerationAsap : Bool) : Bool :=
  usesDesignatedAccess &&
  (!accelerationLaneExists || (usesAccelerationLane && joinsWithoutDanger)) &&
  (!leaving || (rightmostLaneInTime && (!decelerationLaneExists || entersDecelerationAsap)))

/-- Source: DL 2/1998 [anexo] art. 73 n.º 4 (vigor 1900-01-01). Coima of 40000$00 to 200000$00. -/
def coima73 : Coima := ⟨40000, 200000⟩

/-- Source: DL 2/1998 [anexo] art. 74 n.º 1 (vigor 1900-01-01). On motorways or sections with three or more lanes in the same direction, heavy goods vehicles or combinations longer than 7 m may use only the two rightmost lanes (`laneFromRight` counts from 1 = rightmost). -/
def laneAllowedHeavy (lanesInDirection laneFromRight lengthCm : Nat) (heavyGoodsOrCombination : Bool) : Bool :=
  !(heavyGoodsOrCombination && decide (700 < lengthCm) && decide (3 ≤ lanesInDirection)) ||
  decide (laneFromRight ≤ 2)

/-- Source: DL 2/1998 [anexo] art. 74 n.º 2 (vigor 1900-01-01). Coima of 20000$00 to 100000$00. -/
def coima74 : Coima := ⟨20000, 100000⟩

/-- A 7 m vehicle is not caught, a 7,01 m one is, in the third lane of three. -/
theorem length_cliff :
    laneAllowedHeavy 3 3 700 true = true ∧ laneAllowedHeavy 3 3 701 true = false ∧
    laneAllowedHeavy 2 2 2000 true = true ∧ laneAllowedHeavy 3 2 2000 true = true := by
  decide

/-! ## Arts. 76 to 78: reserved lanes, corridors, special tracks -/

/-- Source: DL 2/1998 [anexo] art. 76 n.º 1 (vigor 1900-01-01). Where carriageways are signed as reserved for certain kinds of vehicle or transports, any other driver may not use them. -/
def reservedLaneBreach (signed userIsOfReservedKind usesLane : Bool) : Bool := signed && usesLane && !userIsOfReservedKind

/-- Source: DL 2/1998 [anexo] art. 76 n.º 2 (vigor 1900-01-01). Coima of 20000$00 to 100000$00. -/
def coima76 : Coima := ⟨20000, 100000⟩

/-- Source: DL 2/1998 [anexo] art. 77 n.os 1 and 2 (vigor 1900-01-01). Circulation corridors are reserved to certain vehicles; others may use them only for access to garages, properties and parking or, where signs allow, to turn at the nearest intersection. -/
def corridorBreach (userIsOfReservedKind usesCorridor accessToGarageOrParking turnAllowedBySign : Bool) : Bool :=
  usesCorridor && !userIsOfReservedKind && !accessToGarageOrParking && !turnAllowedBySign

/-- Source: DL 2/1998 [anexo] art. 77 n.º 3 (vigor 1900-01-01). Coima of 20000$00 to 100000$00. -/
def coima77 : Coima := ⟨20000, 100000⟩

/-- Facts for art. 78 n.os 1 to 4. -/
structure Track where
  /-- A track exists for the kind of animal or vehicle in question. -/
  trackExistsForKind : Bool
  userIsOfThatKind : Bool
  usesTrack : Bool
  accessToGarageOrParking : Bool
  turnAllowedBySign : Bool
  /-- Cycle track: user is a cycle with more than two wheels not in line, or with a trailer. -/
  oversizedCycle : Bool
  isCycleTrack : Bool
  isPedestrian : Bool
  /-- Places specially for pedestrians exist. -/
  pedestrianPlacesExist : Bool

/-- Source: DL 2/1998 [anexo] art. 78 n.º 1 (vigor 1900-01-01). Where tracks exist for animals or vehicles of certain kinds, their traffic must use them. -/
def mustUseTrackBreach (t : Track) : Bool := t.trackExistsForKind && t.userIsOfThatKind && !t.usesTrack

/-- Source: DL 2/1998 [anexo] art. 78 n.º 2 (vigor 1900-01-01). Use of those tracks by other vehicles is prohibited, except for access to garages, properties and parking or turning at the nearest intersection where signs allow. -/
def otherUsesTrackBreach (t : Track) : Bool :=
  t.trackExistsForKind && !t.userIsOfThatKind && t.usesTrack && !t.accessToGarageOrParking && !t.turnAllowedBySign

/-- Source: DL 2/1998 [anexo] art. 78 n.º 3 (vigor 1900-01-01). Cycle tracks may not be used by cycles with more than two wheels not in line or with a trailer. -/
def oversizedCycleBreach (t : Track) : Bool := t.isCycleTrack && t.usesTrack && t.oversizedCycle

/-- Source: DL 2/1998 [anexo] art. 78 n.º 4 (vigor 1900-01-01). Pedestrians may use cycle tracks only where there are no places specially for them. -/
def pedestrianOnCycleTrackBreach (t : Track) : Bool :=
  t.isCycleTrack && t.isPedestrian && t.usesTrack && t.pedestrianPlacesExist

/-- Source: DL 2/1998 [anexo] art. 78 n.os 5 and 6 (vigor 1900-01-01). Coima of 5000$00 to 25000$00 for breach of n.os 1 to 3; 1000$00 to 5000$00 for breach of n.º 4 (pedestrians). -/
def coima78 (pedestrianProvision : Bool) : Coima :=
  if pedestrianProvision then ⟨1000, 5000⟩ else ⟨5000, 25000⟩

/-! ## Arts. 79 and 80: pollution and noise -/

/-- Source: DL 2/1998 [anexo] art. 79 n.º 1 (vigor 1900-01-01). Motor vehicles emitting fumes or gases above the regulation limit, or spilling oil or other substances, may not travel. -/
def pollutionProhibited (emissionLevel regulationLimit : Nat) (spillsSubstances : Bool) : Bool :=
  decide (regulationLimit < emissionLevel) || spillsSubstances

/-- Source: DL 2/1998 [anexo] art. 79 n.º 2 (vigor 1900-01-01). Coima of 10000$00 to 50000$00. -/
def coima79 : Coima := ⟨10000, 50000⟩

/-- Source: DL 2/1998 [anexo] art. 80 n.º 1 (vigor 1900-01-01). Driving and loading operations must avoid bothersome noise (judgment: `bothersome`). -/
def bothersomeNoiseBreach (bothersome : Bool) : Bool := bothersome

/-- Source: DL 2/1998 [anexo] art. 80 n.os 2 and 3 (vigor 1900-01-01). Motor vehicles may not emit noise above the limits fixed in separate legislation, nor may on-board audio equipment exceed the maximum sound limits. -/
def noiseLimitBreach (vehicleNoise vehicleLimit audioLevel audioLimit : Nat) : Bool :=
  decide (vehicleLimit < vehicleNoise) || decide (audioLimit < audioLevel)

/-- Source: DL 2/1998 [anexo] art. 80 n.os 5 and 6 (vigor 1900-01-01). Coima of 5000$00 to 25000$00 for breach of n.º 1; 10000$00 to 50000$00 for n.os 2 and 3 (if no graver sanction applies by another law). -/
def coima80 (noiseLimit : Bool) : Coima := if noiseLimit then ⟨10000, 50000⟩ else ⟨5000, 25000⟩

/-- Every coima frame in this module is well-formed (minimum not above maximum). -/
theorem frames_wellformed :
    (coima56.ok ∧ coima57.ok ∧ coima59.ok ∧ coima60.ok ∧ coima62.ok ∧ coima64.ok ∧ coima65.ok ∧ coima67.ok ∧
     coima68.ok ∧ coima69.ok ∧ coima70.ok ∧ coima71.ok ∧ coima73.ok ∧ coima74.ok ∧ coima76.ok ∧ coima77.ok ∧
     coima79.ok ∧ coima72Opposite.ok) ∧
    (∀ n, (coima55 n).ok) ∧
    (∀ b, (coima78 b).ok ∧ (coima80 b).ok) := by
  refine ⟨?_, fun n => ?_, fun b => ?_⟩
  · simp [Coima.ok, coima56, coima57, coima59, coima60, coima62, coima64, coima65, coima67, coima68, coima69,
      coima70, coima71, coima73, coima74, coima76, coima77, coima79, coima72Opposite]
  · simp [Coima.ok, coima55]; omega
  · cases b <;> simp [Coima.ok, coima78, coima80]

end Law.Acts.DL_2_1998.P003
