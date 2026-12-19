import Law.Common

/-!
# Portaria 53/1971 — Regulamento Geral de Segurança e Higiene do Trabalho nos Estabelecimentos
# Industriais, batch 007

Articles formalized ([corpo]): 8, 9, 10, 12, 13, 13-A, 13-C, 22, 33, 38, 52, 71, 75, 79, 82, 88, 89, 97,
139, 140, 151. Nothing triaged.

Units (exact naturals): lengths in **centimetres**, areas in cm², volumes in cm³, durations in minutes,
temperatures in tenths of °C (`Int`), vapour pressure in hundredths of kg/cm², slopes in per-mille,
angles in tenths of a degree, liquid quantities in litres.

Modelling choices and readings:
* Everything the text leaves to judgment ("quando necessário", "suficiente", "casos especiais",
  "excepcionalmente", "posição inacessível", "outras precauções") is a named `Bool` input.
* "Recomendação" / "É recomendável" sentences (art. 10 n.º 1 and 3, art. 22 n.º 1, art. 97 n.º 1, 3, 6)
  are not binding; they are encoded as separate `recommended…` predicates, never folded into compliance.
* Heights "à altura de 0,9 m" (guard-rails, arts. 10, 12, 13-C) are read as minimum heights.
* Art. 8 n.º 1: the DB reads "pé-direito livre marítimo" — evidently "mínimo"; DB/drafting artefact, note.
  Art. 8 n.º 3: the 0,2 m² tolerance carries no condition, so the effective floor is 1,8 m² per worker
  (`area_effective_floor`); the nominal 2 m² never binds on its own. Drafting note, not a finding.
  `cubage_dominates_area`: since the height counted for cubage is capped at 3 m, meeting n.º 4 (even with
  the 1 m³ tolerance) requires ≥ 3,5 m² of floor per worker — n.º 4, not n.º 3, is the binding space rule
  (n.º 3 counts net area after deductions, n.º 4 the room volume, so they measure different things).
* Art. 10 n.º 1: the 1,20 m floor is stated only for ≤ 50 users; above 50 the width is left to
  "suficiente" (`width_floor_only_up_to_50`). A reader would not accept less than 1,20 m for more users,
  so this is a note, not a finding.
* Art. 13 n.º 8: "plataforma de descanso por cada 9 m ou fracção" read literally as ⌈h/9 m⌉ platforms for
  ladders over 9 m; this gives a cliff (9 m: none; 9,01 m: two) — `ladder_platform_cliff`. Reading B
  (intermediate platforms only, ⌈h/9⌉ − 1) is also encoded; the two differ by exactly one platform.
* Art. 33: "grandes quantidades" is read as quantities above the limit the competent entity fixes for
  n.º 2 (parameter `entityLimit`).
* Art. 88 n.º 1: the definitions leave a hole: a liquid with flash point < 60 °C and vapour pressure above
  2,8 kg/cm² at 35 °C is neither "inflamável" nor "combustível" nor "ininflamável", although it is
  "abrangido" (< 100 °C) and so still needs authorisation (`classification_gap`). Such liquids are in
  practice liquefied gases; the authorisation rule still reaches them, so this is a note, not a finding.
* Art. 89 n.º 1: the DB repeats the exemption sentence twice (DB artefact). Toe-boards there go up to
  0,15 m (vs. 0,14 m elsewhere); no conflict.
* Art. 139 n.º 3 c): "um por cada vinte daqueles aparelhos" has no "ou fracção" (unlike n.º 2); read
  literally (floor) a group of fewer than 20 WCs needs no antechamber wash-basin; the "fraction" reading
  (ceil) is also encoded (`antechamber_readings_differ`). Note only.
* Art. 140 n.º 1: the 1 m²-per-worker floor starts above 25 workers, a cliff from 0 to 26 m²
  (`vestiario_cliff`). Inherent to a threshold; note.

Findings: none.
-/

namespace Law.Acts.Portaria_53_1971.P007

/-! ## Art. 8 — ceiling height, floor area and cubage -/

/-- Source: Portaria 53/1971 [corpo] art. 8 n.º 1 (vigor 1980-10-01). Minimum free ceiling height:
3 m; 0,2 m tolerance, exceptionally, only for establishments already operating. -/
def ceilingOk (heightCm : Nat) (alreadyOperating exceptionGranted : Bool) : Prop :=
  heightCm ≥ 300 ∨ (alreadyOperating = true ∧ exceptionGranted = true ∧ heightCm ≥ 280)

/-- Source: Portaria 53/1971 [corpo] art. 8 n.º 2 (vigor 1980-10-01). Over boilers, furnaces, kilns or
equipment on whose top operations are routinely performed: at least 2 m to the ceiling. -/
def clearanceOverEquipmentOk (workOnTop : Bool) (clearanceCm : Nat) : Prop :=
  workOnTop = true → clearanceCm ≥ 200

/-- Source: Portaria 53/1971 [corpo] art. 8 n.º 3 (vigor 1980-10-01). Net floor area (after deducting
machines, materials, circulation, spacing and construction) of at least 2 m² per worker, with an
(unconditional) tolerance of 0,2 m². -/
def areaOk (netAreaCm2 workers : Nat) : Prop :=
  netAreaCm2 + workers * 2000 ≥ workers * 20000

theorem area_effective_floor (a w : Nat) : areaOk a w ↔ a ≥ w * 18000 := by
  unfold areaOk; omega

/-- Source: Portaria 53/1971 [corpo] art. 8 n.º 4 (vigor 1980-10-01). Height counted for cubage:
the ceiling height, capped at 3 m. -/
def cubageHeight (heightCm : Nat) : Nat := min heightCm 300

/-- Source: Portaria 53/1971 [corpo] art. 8 n.º 4 (vigor 1980-10-01). Minimum cubage 11,5 m³ per
worker; in particular cases a 1 m³ tolerance if the air is sufficiently renewed. -/
def cubageOk (floorAreaCm2 heightCm workers : Nat) (particularCase airRenewed : Bool) : Prop :=
  let v := floorAreaCm2 * cubageHeight heightCm
  v ≥ workers * 11500000 ∨
    (particularCase = true ∧ airRenewed = true ∧ v ≥ workers * 10500000)

/-- Meeting the cubage rule (even with its tolerance) forces ≥ 3,5 m² of floor per worker, because the
counted height is capped at 3 m: the cubage rule, not the 2 m² area rule, is the binding one. -/
theorem cubage_dominates_area (a h w : Nat) (pc ar : Bool) (hc : cubageOk a h w pc ar) :
    a ≥ w * 35000 := by
  have hcap : a * cubageHeight h ≤ a * 300 :=
    Nat.mul_le_mul_left a (Nat.min_le_right h 300)
  unfold cubageOk at hc
  simp only at hc
  rcases hc with hc | ⟨_, _, hc⟩ <;> omega

/-- Raising the ceiling above 3 m never helps with cubage. -/
theorem cubage_height_cap (a h w : Nat) (pc ar : Bool) (hh : h ≥ 300) :
    cubageOk a h w pc ar ↔ cubageOk a 300 w pc ar := by
  unfold cubageOk cubageHeight
  simp [Nat.min_eq_right hh]

/-! ## Art. 9 — walls -/

/-- Source: Portaria 53/1971 [corpo] art. 9 n.º 1 a 4 (vigor 1980-10-01). Walls: lining unless built
to stay exposed; impermeable lining up to at least 1,50 m when necessary; incombustible when necessary
(n.º 2 colour/smoothness is a preference, not a requirement). -/
def wallsOk (exposedMaterial lined : Bool) (imperviousNeeded : Bool) (imperviousHeightCm : Nat)
    (incombustibleNeeded incombustible : Bool) : Prop :=
  (exposedMaterial = false → lined = true) ∧
  (imperviousNeeded = true → imperviousHeightCm ≥ 150) ∧
  (incombustibleNeeded = true → incombustible = true)

/-! ## Art. 10 — passageways and exits -/

/-- Source: Portaria 53/1971 [corpo] art. 10 n.º 1 (vigor 1980-10-01). Circulation and exit width:
sufficient (judgment) and never below 1,20 m when users do not exceed fifty. -/
def passageWidthOk (users widthCm : Nat) (sufficient : Bool) : Prop :=
  sufficient = true ∧ (users ≤ 50 → widthCm ≥ 120)

/-- Source: Portaria 53/1971 [corpo] art. 10 n.º 1 (vigor 1980-10-01). Recommendation (not binding):
widths above the minimum should be multiples of 0,60 m. -/
def recommendedPassageWidth (widthCm : Nat) : Prop := widthCm > 120 → widthCm % 60 = 0

theorem width_floor_only_up_to_50 : passageWidthOk 51 100 true ∧ ¬ passageWidthOk 50 100 true := by
  unfold passageWidthOk; decide

/-- Source: Portaria 53/1971 [corpo] art. 10 n.º 3 (vigor 1980-10-01). Recommendation (not binding):
at least two exits per workshop or establishment. -/
def recommendedExits (exits : Nat) : Prop := exits ≥ 2

/-- Source: Portaria 53/1971 [corpo] art. 10 n.º 4 (vigor 1980-10-01). Gaps between machines,
installations or materials: at least 0,6 m. -/
def machineGapOk (gapCm : Nat) : Prop := gapCm ≥ 60

/-- Source: Portaria 53/1971 [corpo] art. 10 n.º 6 (vigor 1980-10-01). Where passageways or exits
present a free-fall danger: lateral guards 0,90 m high and, if necessary, toe-boards ≥ 0,14 m. -/
def passageGuardOk (fallDanger toeNeeded : Bool) (guardCm toeCm : Nat) : Prop :=
  fallDanger = true → guardCm ≥ 90 ∧ (toeNeeded = true → toeCm ≥ 14)

/-! ## Art. 12 — openings in floors and walls -/

/-- Source: Portaria 53/1971 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Floor openings: a resistant
cover, or guard-rails at 0,9 m with toe-boards ≥ 0,14 m; if neither is applicable, signalling. -/
def floorOpeningOk (guardsApplicable cover : Bool) (railCm toeCm : Nat) (signalled : Bool) : Prop :=
  if guardsApplicable then cover = true ∨ (railCm ≥ 90 ∧ toeCm ≥ 14) else signalled = true

/-- Source: Portaria 53/1971 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Window sills: height not below
0,9 m, thickness not above 0,28 m. -/
def sillOk (heightCm thicknessCm : Nat) : Prop := heightCm ≥ 90 ∧ thicknessCm ≤ 28

/-- Source: Portaria 53/1971 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Exterior doors open outwards
unless they give onto the public road; hinged doors, sliding doors only if authorised where fire risk
is low. -/
def exteriorDoorOk (ontoPublicRoad opensOutward sliding lowFireRisk authorised : Bool) : Prop :=
  (ontoPublicRoad = false → opensOutward = true) ∧
  (sliding = true → lowFireRisk = true ∧ authorised = true)

/-- Source: Portaria 53/1971 [corpo] art. 12 n.º 5 (vigor 1900-01-01). Fire-door: resists fire for at
least one hour and thirty minutes. -/
def isFireDoor (resistanceMin : Nat) : Prop := resistanceMin ≥ 90

/-- Source: Portaria 53/1971 [corpo] art. 12 n.º 5 e 6 (vigor 1900-01-01). A door may count as an
emergency exit only if it is a fire-door opening easily from both sides and is not a swing door. -/
def emergencyExitDoorOk (resistanceMin : Nat) (opensBothSides swingDoor : Bool) : Prop :=
  isFireDoor resistanceMin ∧ opensBothSides = true ∧ swingDoor = false

/-! ## Art. 13 — vertical communications -/

/-- Source: Portaria 53/1971 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Stair width ≥ 1,2 m; in special
cases (e.g. very few workers) less, but never below 0,9 m. -/
def stairWidthOk (widthCm : Nat) (specialCase : Bool) : Prop :=
  widthCm ≥ 120 ∨ (specialCase = true ∧ widthCm ≥ 90)

/-- Source: Portaria 53/1971 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Open sides of flights and
landings: guards ≥ 0,9 m; between two walls at least one handrail. -/
def stairGuardOk (openSide : Bool) (guardCm handrails : Nat) (betweenWalls : Bool) : Prop :=
  (openSide = true → guardCm ≥ 90) ∧ (betweenWalls = true → handrails ≥ 1)

/-- Source: Portaria 53/1971 [corpo] art. 13 n.º 4 (vigor 1900-01-01). Lifts and goods lifts never
count as emergency exits. -/
def countsAsEmergencyExit (isLift : Bool) : Bool := !isLift

/-- Source: Portaria 53/1971 [corpo] art. 13 n.º 5 (vigor 1900-01-01). Pedestrian ramps: slope at most
10 % (per-mille ≤ 100) and width/guards as for stairs. -/
def rampOk (slopePermille widthCm : Nat) (specialCase : Bool) : Prop :=
  slopePermille ≤ 100 ∧ stairWidthOk widthCm specialCase

/-- Source: Portaria 53/1971 [corpo] art. 13 n.º 6 (vigor 1900-01-01). Fixed stairs to machine service
platforms: width ≥ 0,6 m, slope < 60°, treads ≥ 0,15 m, guarded. -/
def serviceStairOk (widthCm slopeTenthDeg treadCm : Nat) (guarded : Bool) : Prop :=
  widthCm ≥ 60 ∧ slopeTenthDeg < 600 ∧ treadCm ≥ 15 ∧ guarded = true

/-- Source: Portaria 53/1971 [corpo] art. 13 n.º 7 (vigor 1900-01-01). Fixed ladders: ≥ 0,75 m in front
of the rungs on the climbing side, ≥ 0,15 m behind, 0,4 m free on each side of the axis. -/
def fixedLadderClearanceOk (frontCm backCm leftCm rightCm : Nat) : Prop :=
  frontCm ≥ 75 ∧ backCm ≥ 15 ∧ leftCm ≥ 40 ∧ rightCm ≥ 40

/-- Source: Portaria 53/1971 [corpo] art. 13 n.º 8 (vigor 1900-01-01). Fixed ladders above 9 m: one rest
platform per 9 m or fraction (reading A: ⌈h / 9 m⌉). -/
def restPlatforms (heightCm : Nat) : Nat :=
  if heightCm > 900 then (heightCm + 899) / 900 else 0

/-- Source: Portaria 53/1971 [corpo] art. 13 n.º 8 (vigor 1900-01-01). Reading B: only intermediate
platforms, ⌈h / 9 m⌉ − 1. -/
def restPlatformsIntermediate (heightCm : Nat) : Nat :=
  if heightCm > 900 then (heightCm + 899) / 900 - 1 else 0

/-- Source: Portaria 53/1971 [corpo] art. 13 n.º 8 (vigor 1900-01-01). Fixed ladders above 9 m need a
back guard from 2,5 m upward. -/
def backGuardRequiredAt (ladderHeightCm levelCm : Nat) : Prop :=
  ladderHeightCm > 900 ∧ levelCm ≥ 250

theorem ladder_platform_cliff : restPlatforms 900 = 0 ∧ restPlatforms 901 = 2 := by decide

theorem ladder_readings_differ (h : Nat) (hh : h > 900) :
    restPlatforms h = restPlatformsIntermediate h + 1 := by
  unfold restPlatforms restPlatformsIntermediate
  simp only [hh, if_true]
  omega

/-! ## Art. 13-A — portable ladders -/

structure PortableLadder where
  saferMeansAvailable : Bool
  sound : Bool              -- n.º 2: resistant, rigid, sound materials, good condition
  secured : Bool            -- n.º 3: cannot tip, sway or slip
  rungsEquallySpaced : Bool
  rungSpacingCm : Nat
  extensionAboveCm : Nat
  opaqueWoodFinish : Bool
  joined : Bool
  builtForJoining : Bool
  supportHorizontal : Bool
  supportResistant : Bool

/-- Source: Portaria 53/1971 [corpo] art. 13-A n.º 1 a 8 (vigor 1980-10-01). Use of a portable ladder:
only when no safer means; equal rung intervals ≤ 0,33 m; extends ≥ 1 m above the target; no opaque
finish on wood; no joining unless designed for it; horizontal and resistant support. -/
def portableLadderUseOk (l : PortableLadder) : Prop :=
  l.saferMeansAvailable = false ∧ l.sound = true ∧ l.secured = true ∧
  l.rungsEquallySpaced = true ∧ l.rungSpacingCm ≤ 33 ∧ l.extensionAboveCm ≥ 100 ∧
  l.opaqueWoodFinish = false ∧ (l.joined = true → l.builtForJoining = true) ∧
  l.supportHorizontal = true ∧ l.supportResistant = true

/-! ## Art. 13-C — work platforms -/

/-- Source: Portaria 53/1971 [corpo] art. 13-C n.º 5 (vigor 1980-10-01). Fixed platforms: every side
with a free-fall danger has a guard-rail at 0,90 m and a toe-board ≥ 0,14 m. -/
def fixedPlatformEdgeOk (fallDanger : Bool) (railCm toeCm : Nat) : Prop :=
  fallDanger = true → railCm ≥ 90 ∧ toeCm ≥ 14

/-- Source: Portaria 53/1971 [corpo] art. 13-C n.º 10 e 12 (vigor 1980-10-01). Suspended platforms:
maximum load displayed; metallic suspension cables with safety coefficient ≥ 8 on the maximum load;
two turns in reserve on the drum at the lowest position. -/
def suspensionOk (loadDisplayed metallic : Bool) (breakingLoad maxLoad reserveTurns : Nat) : Prop :=
  loadDisplayed = true ∧ metallic = true ∧ breakingLoad ≥ 8 * maxLoad ∧ reserveTurns ≥ 2

/-- Source: Portaria 53/1971 [corpo] art. 13-C n.º 3 (vigor 1980-10-01). No accumulation of people or
materials beyond what the work in progress strictly needs. -/
def platformLoadingOk (onPlatform strictlyNeeded : Nat) : Prop := onPlatform ≤ strictlyNeeded

/-! ## Art. 22 — ventilation -/

/-- Source: Portaria 53/1971 [corpo] art. 22 n.º 2 (vigor 1980-10-01). Where doors and windows must stay
closed for technological reasons: airing for one or more hours at the start and end of each period. -/
def airingOk (keptClosed : Bool) (airingStartMin airingEndMin : Nat) : Prop :=
  keptClosed = true → airingStartMin ≥ 60 ∧ airingEndMin ≥ 60

/-- Source: Portaria 53/1971 [corpo] art. 22 n.º 1 (vigor 1980-10-01). Recommendation (not binding):
fresh air flow of at least 30 to 50 m³ per hour per worker (read as at least 30 m³/h). -/
def recommendedAirFlow (m3PerHourPerWorker : Nat) : Prop := m3PerHourPerWorker ≥ 30

/-! ## Art. 33 — storage of flammable liquids with flash point below 21 °C -/

inductive Storage33 | workplace | fireResistantRoom | isolatedBuilding
  deriving DecidableEq, Repr

/-- Source: Portaria 53/1971 [corpo] art. 33 n.º 1 a 3 (vigor 1900-01-01). Liquids with flash point
< 21 °C: up to 20 l in the workplace (approved containers); above 20 l up to the limit fixed by the
competent entity, a fire-resistant room above ground; beyond it, an isolated building or reservoir. -/
def storage33 (litres entityLimit : Nat) : Storage33 :=
  if litres ≤ 20 then .workplace
  else if litres ≤ entityLimit then .fireResistantRoom
  else .isolatedBuilding

/-- Source: Portaria 53/1971 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Scope: flash point below 21 °C. -/
def inScope33 (flashTenthC : Int) : Prop := flashTenthC < 210

theorem storage33_monotone (a b L : Nat) (h : a ≤ b) :
    (storage33 a L = .isolatedBuilding → storage33 b L = .isolatedBuilding) := by
  unfold storage33
  intro ha
  by_cases h1 : a ≤ 20 <;> by_cases h2 : a ≤ L <;> simp [h1, h2] at ha
  have : ¬ b ≤ 20 := by omega
  have : ¬ b ≤ L := by omega
  simp [*]

/-! ## Art. 38 — removal of waste -/

/-- Source: Portaria 53/1971 [corpo] art. 38 n.º 1 e 2 (vigor 1900-01-01). Flammable waste removed at
least once a day; open-air burning at safety distances of at least 6 m. -/
def wasteOk (removalsPerDay : Nat) (openAirBurning : Bool) (burnDistanceCm : Nat) : Prop :=
  removalsPerDay ≥ 1 ∧ (openAirBurning = true → burnDistanceCm ≥ 600)

/-! ## Art. 52 — shafts, belts and transmission cables -/

/-- Source: Portaria 53/1971 [corpo] art. 52 (vigor 1900-01-01). Guarding is required when any part is at
a height not above 2 m and the element is not inaccessible. -/
def shaftGuardRequired (lowestPartCm : Nat) (inaccessible : Bool) : Prop :=
  lowestPartCm ≤ 200 ∧ inaccessible = false

/-- Source: Portaria 53/1971 [corpo] art. 52 (vigor 1900-01-01). A distant guard is ≥ 0,5 m from the
most salient parts, reducible to 0,3 m when the moving parts do not exceed the guard height, which is
then at least 1 m. -/
def distantGuardOk (distanceCm movingTopCm guardHeightCm : Nat) : Prop :=
  distanceCm ≥ 50 ∨ (distanceCm ≥ 30 ∧ movingTopCm ≤ guardHeightCm ∧ guardHeightCm ≥ 100)

/-! ## Art. 71 — walkways on overhead conveyors -/

/-- Source: Portaria 53/1971 [corpo] art. 71 (vigor 1900-01-01). Frequently accessed overhead conveyors:
walkways along the whole length, ≥ 0,45 m wide, guard-rails and toe-boards on both sides, kept clear. -/
def conveyorWalkwayOk (frequentAccess fullLength : Bool) (widthCm : Nat)
    (railsBothSides clear : Bool) : Prop :=
  frequentAccess = true → fullLength = true ∧ widthCm ≥ 45 ∧ railsBothSides = true ∧ clear = true

/-! ## Art. 75 — loading and unloading conveyors -/

/-- Source: Portaria 53/1971 [corpo] art. 75 n.º 1 (vigor 1900-01-01). Hoppers whose top is less than
0,9 m above the floor are guarded as floor openings under art. 12 (cover, or rail 0,9 m + toe 0,14 m). -/
def hopperOk (topCm : Nat) (cover : Bool) (railCm toeCm : Nat) : Prop :=
  topCm < 90 → floorOpeningOk true cover railCm toeCm false

/-- Source: Portaria 53/1971 [corpo] art. 75 n.º 2 (vigor 1900-01-01). Manual unloading of heavy or bulky
materials only with the conveyor stopped, except at designated places. -/
def manualUnloadOk (heavy moving designatedPlace : Bool) : Prop :=
  heavy = true ∧ moving = true → designatedPlace = true

/-! ## Art. 79 — roadways and railways -/

/-- Source: Portaria 53/1971 [corpo] art. 79 n.º 2 (vigor 1900-01-01). Minimum roadway width: widest
vehicle or load + 0,6 m one-way; twice that width + 0,9 m two-way. -/
def minRoadwayCm (vehicleCm : Nat) (twoWay : Bool) : Nat :=
  if twoWay then 2 * vehicleCm + 90 else vehicleCm + 60

/-- A two-way roadway may be 0,30 m narrower than two one-way roadways side by side. -/
theorem twoWay_narrower (w : Nat) :
    minRoadwayCm w true + 30 = 2 * minRoadwayCm w false := by
  unfold minRoadwayCm; simp; omega

/-- Source: Portaria 53/1971 [corpo] art. 79 n.º 3 (vigor 1900-01-01). Railway clearances: ≥ 0,75 m
horizontal from the loading gauge; ≥ 2,15 m vertical where workers climb onto wagons. -/
def railClearanceOk (horizontalCm verticalCm : Nat) (climbing : Bool) : Prop :=
  horizontalCm ≥ 75 ∧ (climbing = true → verticalCm ≥ 215)

/-! ## Art. 82 — pipework -/

/-- Source: Portaria 53/1971 [corpo] art. 82 n.º 3 (vigor 1900-01-01). Pipes carrying steam, gases or
liquids above 100 °C must be thermally insulated. -/
def insulationRequired (tempTenthC : Int) : Prop := tempTenthC > 1000

/-- Source: Portaria 53/1971 [corpo] art. 82 n.º 2 (vigor 1900-01-01). Fixed-stem taps and valves have
open/closed indicators; automatic valves have a by-pass and manual operation; each drain line ≥ 1 valve. -/
def valvesOk (fixedStem indicator automatic bypass : Bool) (drainValves : Nat) : Prop :=
  (fixedStem = true → indicator = true) ∧ (automatic = true → bypass = true) ∧ drainValves ≥ 1

/-! ## Art. 88 — storage of dangerous liquids -/

inductive Class88 | inflamavel | combustivel | ininflamavel | unclassified
  deriving DecidableEq, Repr

/-- Source: Portaria 53/1971 [corpo] art. 88 n.º 1 e 2 (vigor 1900-01-01). Classification by flash point
(tenths °C) and absolute vapour pressure at 35 °C (hundredths kg/cm²). -/
def class88 (flashTenthC : Int) (vapourCentiKg : Nat) : Class88 :=
  if flashTenthC < 600 ∧ vapourCentiKg ≤ 280 then .inflamavel
  else if 600 ≤ flashTenthC ∧ flashTenthC < 1000 then .combustivel
  else if flashTenthC ≥ 1000 then .ininflamavel
  else .unclassified

/-- Source: Portaria 53/1971 [corpo] art. 88 n.º 1 (vigor 1900-01-01). Tank storage of liquids with flash
point below 100 °C always needs authorisation from the competent entity. -/
def needsAuthorisation (flashTenthC : Int) : Prop := flashTenthC < 1000

/-- Source: Portaria 53/1971 [corpo] art. 88 n.º 1 (vigor 1900-01-01). Inflammable liquids with flash
point below 21 °C are stored under art. 33. -/
def routedToArt33 (flashTenthC : Int) (vapourCentiKg : Nat) : Prop :=
  class88 flashTenthC vapourCentiKg = .inflamavel ∧ flashTenthC < 210

/-- A liquid with flash point 50 °C and vapour pressure 3 kg/cm² falls in no class, yet needs
authorisation. -/
theorem classification_gap :
    class88 500 300 = .unclassified ∧ needsAuthorisation 500 := by
  unfold class88 needsAuthorisation; decide

/-- Every classified-as-inflammable or combustible liquid needs authorisation; non-inflammable ones never. -/
theorem authorisation_matches_classes (f : Int) (p : Nat) :
    (class88 f p = .inflamavel ∨ class88 f p = .combustivel → needsAuthorisation f) ∧
    (class88 f p = .ininflamavel → ¬ needsAuthorisation f) := by
  unfold class88 needsAuthorisation
  by_cases h1 : f < 600 ∧ p ≤ 280 <;> by_cases h2 : 600 ≤ f ∧ f < 1000 <;>
    by_cases h3 : f ≥ 1000 <;> simp [h1, h2, h3] <;> omega

/-- Source: Portaria 53/1971 [corpo] art. 88 n.º 3 (vigor 1900-01-01). Drums or barrels of inflammable
liquids: special fire-resistant compartment, impermeable sloped floor drained to a sump not connected to
sewers, drums on raised platforms. -/
def drumStorageOk (flashTenthC : Int) (vapourCentiKg : Nat)
    (fireResistant impermeableSloped sumpNotSewer raised : Bool) : Prop :=
  class88 flashTenthC vapourCentiKg = .inflamavel →
    fireResistant = true ∧ impermeableSloped = true ∧ sumpNotSewer = true ∧ raised = true

/-! ## Art. 89 — vats, tanks and reservoirs -/

/-- Source: Portaria 53/1971 [corpo] art. 89 n.º 1 (vigor 1900-01-01). Open vats with rim < 0,9 m above
the floor: cover, or fence/guard-rail; with a rail and rim < 0,15 m, toe-boards up to 0,15 m. Not
required when depth < 1 m, liquid harmless and other precautions adopted. -/
def vatOk (rimCm depthCm : Nat) (harmless otherPrecautions cover rail : Bool) (toeTopCm : Nat) : Prop :=
  (depthCm < 100 ∧ harmless = true ∧ otherPrecautions = true) ∨
  (rimCm < 90 → cover = true ∨ (rail = true ∧ (rimCm < 15 → toeTopCm ≥ 15)))

/-- Source: Portaria 53/1971 [corpo] art. 89 n.º 3 (vigor 1900-01-01). Walkways over open vats only when
indispensable; ≥ 0,45 m wide, rails and toe-boards on both sides, kept clean and dry. -/
def vatWalkwayOk (indispensable : Bool) (widthCm : Nat) (railsBothSides cleanDry : Bool) : Prop :=
  indispensable = true ∧ widthCm ≥ 45 ∧ railsBothSides = true ∧ cleanDry = true

/-- Source: Portaria 53/1971 [corpo] art. 89 n.º 4 (vigor 1900-01-01). Above-ground reservoirs of
corrosive, toxic or hot liquids: retention able to hold the whole content, plus overflow to an exterior
reservoir. -/
def retentionOk (dangerous : Bool) (retentionLitres contentLitres : Nat) (overflow : Bool) : Prop :=
  dangerous = true → retentionLitres ≥ contentLitres ∧ overflow = true

/-! ## Art. 97 — gas welding and cutting -/

structure GasWelding where
  cylindersAtWorkPlace : Bool
  oxygenSeparated : Bool
  inUseUpright : Bool        -- vertical or slightly inclined
  strapped : Bool
  awayFromFlames : Bool
  greasyHandling : Bool
  pipesColourCoded : Bool
  flashbackValve : Bool
  ppe : Bool                 -- footwear, leather apron, gloves, inactinic goggles/visor
  fullSeparateFromEmpty : Bool

/-- Source: Portaria 53/1971 [corpo] art. 97 n.º 1 a 9 (vigor 1980-10-01). Binding requirements for gas
welding and cutting installations (recommendations excluded). -/
def gasWeldingOk (g : GasWelding) : Prop :=
  g.cylindersAtWorkPlace = false ∧ g.oxygenSeparated = true ∧ g.inUseUpright = true ∧
  g.strapped = true ∧ g.awayFromFlames = true ∧ g.greasyHandling = false ∧ g.pipesColourCoded = true ∧
  g.flashbackValve = true ∧ g.ppe = true ∧ g.fullSeparateFromEmpty = true

/-- Source: Portaria 53/1971 [corpo] art. 97 n.º 1 (vigor 1980-10-01). Recommendation (not binding): a
mobile acetylene generator more than 5 m from the operations. -/
def recommendedGeneratorDistance (mobile : Bool) (distanceCm : Nat) : Prop :=
  mobile = true → distanceCm > 500

/-! ## Art. 139 — sanitary installations -/

/-- One per group of `g` or fraction. -/
def perGroupOrFraction (n g : Nat) : Nat := (n + g - 1) / g

/-- Source: Portaria 53/1971 [corpo] art. 139 n.º 2 a) e b) (vigor 1900-01-01). Wash-basins (and, when
exposed to heat, toxic substances, dirt or sweating work, showers): one per ten individuals or fraction
stopping work simultaneously, counted separately per sex. -/
def washBasins (sameSexSimultaneous : Nat) : Nat := perGroupOrFraction sameSexSimultaneous 10

/-- Source: Portaria 53/1971 [corpo] art. 139 n.º 2 b) (vigor 1900-01-01). Showers, only for exposed work. -/
def showers (sameSexSimultaneous : Nat) (exposed : Bool) : Nat :=
  if exposed then perGroupOrFraction sameSexSimultaneous 10 else 0

/-- Source: Portaria 53/1971 [corpo] art. 139 n.º 2 c) e d) (vigor 1900-01-01). Men: one WC and one urinal
per twenty-five men or fraction working simultaneously. -/
def menWCs (men : Nat) : Nat := perGroupOrFraction men 25

/-- Source: Portaria 53/1971 [corpo] art. 139 n.º 2 e) (vigor 1900-01-01). Women: one seated WC per
fifteen women or fraction working simultaneously. -/
def womenWCs (women : Nat) : Nat := perGroupOrFraction women 15

/-- The women's ratio is never less generous than the men's. -/
theorem women_ratio_stricter (n : Nat) : womenWCs n ≥ menWCs n := by
  unfold womenWCs menWCs perGroupOrFraction; omega

/-- Source: Portaria 53/1971 [corpo] art. 139 n.º 3 a) (vigor 1900-01-01). Collective wash-basins: each
0,6 m counts as one individual wash-basin. -/
def collectiveBasinEquivalent (lengthCm : Nat) : Nat := lengthCm / 60

/-- Source: Portaria 53/1971 [corpo] art. 139 n.º 3 c) (vigor 1900-01-01). Antechamber wash-basins: one
per twenty WCs (literal reading, no "ou fracção"). -/
def antechamberBasins (wcs : Nat) : Nat := wcs / 20

/-- Source: Portaria 53/1971 [corpo] art. 139 n.º 3 c) (vigor 1900-01-01). Alternative reading with
fractions counted, as in n.º 2. -/
def antechamberBasinsFraction (wcs : Nat) : Nat := perGroupOrFraction wcs 20

theorem antechamber_readings_differ :
    antechamberBasins 19 = 0 ∧ antechamberBasinsFraction 19 = 1 := by decide

/-- Source: Portaria 53/1971 [corpo] art. 139 n.º 1 f) e n.º 3 d) e e) (vigor 1900-01-01). Dimensional
requirements: impermeable wall lining ≥ 1,5 m; WC compartments ≥ 0,8 × 1,3 m, partitions ≥ 1,8 m high
with lower edge ≤ 0,2 m from the floor; urinal bays ≥ 0,6 m apart. -/
def sanitaryDimensionsOk (wallLiningCm wcWidthCm wcLengthCm partitionCm partitionGapCm urinalGapCm : Nat) :
    Prop :=
  wallLiningCm ≥ 150 ∧ wcWidthCm ≥ 80 ∧ wcLengthCm ≥ 130 ∧ partitionCm ≥ 180 ∧
  partitionGapCm ≤ 20 ∧ urinalGapCm ≥ 60

/-! ## Art. 140 — changing rooms -/

/-- Source: Portaria 53/1971 [corpo] art. 140 n.º 1 (vigor 1900-01-01). Establishments with more than
twenty-five workers: changing rooms, showers and annexed wash-basins together ≥ 1 m² per worker. -/
def changingAreaMinCm2 (workers : Nat) : Nat := if workers > 25 then workers * 10000 else 0

theorem vestiario_cliff : changingAreaMinCm2 25 = 0 ∧ changingAreaMinCm2 26 = 260000 := by decide

/-- Source: Portaria 53/1971 [corpo] art. 140 n.º 3 (vigor 1900-01-01). Lockers must be double when
workers are exposed to toxic, irritant or infectious substances. -/
def lockerCompartments (exposed : Bool) : Nat := if exposed then 2 else 1

/-! ## Art. 151 — safety harnesses -/

/-- Source: Portaria 53/1971 [corpo] art. 151 n.º 1 e 2 (vigor 1980-10-01). Workers exposed to free fall
wear harnesses; free fall at most 1 m unless a device limits a longer fall to the same effect. -/
def harnessOk (fallRisk wearing : Bool) (freeFallCm : Nat) (limitingDevice : Bool) : Prop :=
  fallRisk = true → wearing = true ∧ (freeFallCm ≤ 100 ∨ limitingDevice = true)

/-- Source: Portaria 53/1971 [corpo] art. 151 n.º 3 e 4 (vigor 1980-10-01). Work in reservoirs, silos,
collectors or similar: harness (or equivalent) tied to the outside, and supervision from the outside. -/
def confinedWorkOk (confined tiedOutside watched : Bool) : Prop :=
  confined = true → tiedOutside = true ∧ watched = true

end Law.Acts.Portaria_53_1971.P007
