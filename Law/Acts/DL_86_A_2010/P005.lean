import Law.Common

/-!
# Type-approval of two- and three-wheel vehicles (DL 86-A/2010, annex): immunity tests and noise tests

## Articles formalized
Immunity of technical units (UT) to electromagnetic fields: 269 (frequencies and durations), 271 (stripline), 272 (800 mm
stripline), 274 (TEM cell), 276 (free field, substitution method). Noise of mopeds: 281, 282, 283 (moving), 286, 287
(stationary), 289, 290 (fibrous silencers and their conditioning), 297 (documents and samples), 302 (replacement silencer).
Noise of motorcycles: 307, 308, 309 (moving), 312, 313 (stationary), 315, 316 (fibrous silencers and their conditioning).

## Units
Lengths in mm (sieve meshes and fibres in µm, the 272 distances in tenths of mm), speeds in m/h (30 km/h = 30000), engine
speeds in r.p.m., sound levels in tenths of dB(A), pressures in mbar, frequencies in kHz, temperatures in °C.

## Modelling choices and readings
* Technical facts and judgments ("condições atmosféricas desfavoráveis", "praticamente plana") are named `Bool` inputs.
* The annexes of the Regulation (graphs, figures, tables) are not in the DB: the correction graph, the minimum distances,
  the numbers of cycles and the conditions of the six phases are parameters. So are the limits of art. 279.
* "entre 10 dB e 16 dB" (282, 308) includes both ends.
* 269: "± 10 %" is relative to each frequency and to the 2 s.
* 271 n.º 4: the sentence on perpendicular branches belongs to the exception for short harnesses ("devendo neste caso"),
  and n.º 5 is an alternative to the length rule of n.º 4.
* 272: "a 2 mm de distância" is read as an exact distance; see the findings.
* 283 n.º 3 e): "a mais elevada das relações" is the highest gear.
* 289 and 315 n.º 3 b): "caso tenha sido ensaiado em conformidade com a norma ISO 2599" is read as the way the test has
  to be done, not as a condition that switches the requirement off when another method is used.
* 290 n.º 2 b): "50 % (mais ou menos) 10 % deste ciclo" is read as percentage points (40 % to 60 %);
  `urban_readings_differ` gives the exact cases where the relative reading (45 % to 55 %) differs.
* 297 c) ii) does not name the test; the limit at first registration is compared with the level in the moving test.
* 309 n.º 6 a): 75 % of the maximum speed replaces each of 30, 40 and 50 km/h that is higher than it.
* 287 and 313 n.º 2 d) and e): d) needs every pair of outlets within 0,3 m, e) every pair beyond it. A mixed
  layout of three outlets is then covered by neither (`outlets_mixed_layout`); with two outlets this cannot happen.

## Findings
* 289 n.º 3 b) has a wrong unit: 98 % of the fibre must be retained by a sieve with «uma dimensão
  nominal das malhas de 250 mm», while art. 315 n.º 3 b), the same test for motorcycles, says «250
  (mi)m»; art. 342 n.º 3 b) repeats the «mm». It is not claimed that only the alternative of art.
  290 is left for mopeds: the theorems show what the printed unit gives to the letter
  (`moped_sieve_rejects_ordinary_fibre`, and `same_fibre_motorcycle_yes_moped_no` for the same
  material under both articles), and that is why it cannot be the right one.
* 272 n.ºs 2 and 6 (`stripline_chamber_cannot_hold_accessory`): depends on the reading. N.º 2 puts
  the stripline «a 2 mm de distância das respectivas paredes» of the chamber, and n.º 6 the
  accessory equipment outside the field, «nomeadamente no solo da câmara isoladora, e a uma
  distância longitudinal de 1 m do stripline».
  - 2 mm is the actual distance and the accessory stands in the chamber, the example of the text:
    the two cannot hold inside one chamber;
  - 2 mm is a minimum (or a slip in the unit), or the accessory stands elsewhere, as «nomeadamente»
    allows. No conflict.
* 283 n.º 3 f) sends mopeds with automatic transmission to "às velocidades referidas na alínea anterior", but the
  preceding alínea e) deals only with manual gearboxes and sets no speed; the speeds are in d)
  (`automatic_moped_literal_reference_empty`). d) applies to every moped, so only the reference is wrong.

## Left out
The descriptive sentences on what each method is (271 n.º 1, 274 n.º 1, 272 n.º 1 a) as to the figures), the calculation of
the TEM cell field (274 n.º 2, annex LXXVII), and the rounding and evaluation of readings (arts. 284, 288, 310, 314, not
in this batch).
-/

namespace Law.Acts.DL_86_A_2010.P005

/-! ## Generic measures -/

/-- `x` lies within `tol` of `nominal`. -/
def within (nominal tol x : Int) : Prop := nominal - tol ≤ x ∧ x ≤ nominal + tol

instance (n t x : Int) : Decidable (within n t x) := by unfold within; infer_instance

/-- `x` deviates from `ref` by at most `pct` per cent of `ref`. -/
def withinPct (pct : Nat) (ref x : Int) : Prop := 100 * (x - ref) ≤ pct * ref ∧ 100 * (ref - x) ≤ pct * ref

instance (p : Nat) (r x : Int) : Decidable (withinPct p r x) := by unfold withinPct; infer_instance

/-! ## Immunity tests (arts. 269 to 276) -/

/-- Source: DL 86-A/2010 [anexo] art. 269 n.º 1 (vigor 1900-01-01). Measurements are made between 20 and 1000 MHz (kHz here). -/
def inMeasuringRange (f : Int) : Prop := 20000 ≤ f ∧ f ≤ 1000000

/-- Source: DL 86-A/2010 [anexo] art. 269 n.º 2 (vigor 1900-01-01). The 12 nominal test frequencies, in kHz. -/
def testFrequencies : List Int :=
  [27000, 45000, 65000, 90000, 150000, 180000, 220000, 300000, 450000, 600000, 750000, 900000]

/-- One exposure: the nominal frequency it stands for, the frequency used (kHz) and its duration (ms). -/
structure Exposure where
  nominal : Int
  freq : Int
  durationMs : Int

/-- Source: DL 86-A/2010 [anexo] art. 269 n.ºs 1 and 2 (vigor 1900-01-01). An exposure is valid for a listed frequency
when it is within ±10 % of it, inside the measuring range, and lasts 2 s ± 10 %. -/
def validExposure (e : Exposure) : Prop :=
  e.nominal ∈ testFrequencies ∧ inMeasuringRange e.freq ∧ withinPct 10 e.nominal e.freq ∧ withinPct 10 2000 e.durationMs

/-- Source: DL 86-A/2010 [anexo] art. 269 n.º 2 (vigor 1900-01-01). The series is complete when each of the 12 frequencies
has a valid exposure. -/
def completeSeries (es : List Exposure) : Prop :=
  ∀ f ∈ testFrequencies, ∃ e ∈ es, e.nominal = f ∧ validExposure e

/-- The ±10 % tolerance never leads out of the 20–1000 MHz range: n.º 1 adds no constraint to n.º 2. -/
theorem tolerance_stays_in_range (f x : Int) (hf : f ∈ testFrequencies) (h : withinPct 10 f x) : inMeasuringRange x := by
  simp only [testFrequencies, List.mem_cons, List.not_mem_nil, or_false] at hf
  unfold withinPct at h
  unfold inMeasuringRange
  omega

/-- The bands from 20 to 24,3 MHz and from 990 to 1000 MHz, though inside the range of n.º 1, can never be tested. -/
theorem band_ends_never_tested (f x : Int) (hf : f ∈ testFrequencies) (h : withinPct 10 f x) :
    24300 ≤ x ∧ x ≤ 990000 := by
  simp only [testFrequencies, List.mem_cons, List.not_mem_nil, or_false] at hf
  unfold withinPct at h
  omega

/-- The tolerance bands of 150 and 180 MHz overlap exactly between 162 and 165 MHz, so two of the 12 tests may be run at
one and the same frequency. -/
theorem overlap_150_180 (x : Int) :
    (withinPct 10 150000 x ∧ withinPct 10 180000 x) ↔ (162000 ≤ x ∧ x ≤ 165000) := by
  unfold withinPct; omega

/-- Calibration of a field generator without the UT. `field f` is the field obtained at the test point and `recorded f`
says that the power and the other settings for `f` are in the test report. -/
structure Calibration where
  field : Int → Int
  recorded : Int → Bool
  withoutUT : Bool
  modifiedSince : Bool
  repeatedAfterModification : Bool

/-- Source: DL 86-A/2010 [anexo] art. 271 n.º 2 a) and b) (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 272 n.º 3 b) to d);
DL 86-A/2010 [anexo] art. 276 n.º 1 b). For each test frequency the power that gives the required field is found with no UT
in place and recorded; the calibration is repeated if the installation or the equipment is modified. -/
def calibrationOk (c : Calibration) (freqs : List Int) (required : Int) : Prop :=
  c.withoutUT = true ∧ (∀ f ∈ freqs, c.field f = required ∧ c.recorded f = true) ∧
  (c.modifiedSince = true → c.repeatedAfterModification = true)

/-- Installation of the UT in the stripline circuit (lengths in mm). -/
structure StriplineSetup where
  unitOnGroundPlate : Bool
  unitOutsideStripline : Bool
  unitEdgeParallelToConductor : Bool
  /-- From that edge to the line on the ground plate directly under the edge of the active conductor. -/
  unitEdgeToLine : Int
  /-- From any edge of the active conductor to the nearest other peripheral used for the measurement. -/
  nearestPeripheral : Int
  harnessHorizontalBetweenConductorAndPlate : Bool

/-- Source: DL 86-A/2010 [anexo] art. 271 n.º 3 (vigor 1900-01-01). Position of the control unit (200 ± 10 mm from the line
under the conductor edge), of the peripherals (at least 200 mm) and of the harness. -/
def striplineSetupOk (s : StriplineSetup) : Prop :=
  s.unitOnGroundPlate = true ∧ s.unitOutsideStripline = true ∧ s.unitEdgeParallelToConductor = true ∧
  within 200 10 s.unitEdgeToLine ∧ 200 ≤ s.nearestPeripheral ∧ s.harnessHorizontalBetweenConductorAndPlate = true

/-- Harness used in the stripline test (lengths in mm). -/
structure Harness where
  /-- Length under the stripline, supply cables of the control unit included. -/
  underStripline : Nat
  /-- Length of the harness in the vehicle. -/
  inVehicle : Nat
  /-- Longest harness of the vehicle installation. -/
  longestInVehicle : Nat
  branchesPerpendicular : Bool
  /-- Total length, longest branch included. -/
  totalWithLongestBranch : Nat

/-- Source: DL 86-A/2010 [anexo] art. 271 n.º 4 (vigor 1900-01-01). At least 1,5 m under the stripline; if the harness is
shorter than that in the vehicle, the length of the longest harness of the vehicle, with perpendicular branches. -/
def harnessBasic (h : Harness) : Prop :=
  if h.inVehicle < 1500 then h.underStripline = h.longestInVehicle ∧ h.branchesPerpendicular = true
  else 1500 ≤ h.underStripline

/-- Source: DL 86-A/2010 [anexo] art. 271 n.ºs 4 and 5 (vigor 1900-01-01). The rule of n.º 4 or, as a variant, a total
length of 1,5 m including the longest branch. -/
def harnessOk (h : Harness) : Prop := harnessBasic h ∨ h.totalWithLongestBranch = 1500

/-- Source: DL 86-A/2010 [anexo] art. 271 n.ºs 2 to 5 (vigor 1900-01-01). All requirements of the stripline test. -/
def striplineTestOk (c : Calibration) (required : Int) (s : StriplineSetup) (h : Harness) : Prop :=
  calibrationOk c testFrequencies required ∧ striplineSetupOk s ∧ harnessOk h

/-- Source: DL 86-A/2010 [anexo] art. 272 n.º 1 b) (vigor 1900-01-01). The 800 mm method suits apparatus whose largest
dimension (mm) is less than one third of the distance between the plates. -/
def suitsStripline800 (largestDimension : Nat) : Prop := 3 * largestDimension < 800

/-- Arrangement of the 800 mm stripline test. -/
structure Stripline800 where
  /-- Distance between the two parallel plates, mm. -/
  plateGap : Nat
  inScreenedChamber : Bool
  /-- Distance to the walls and to metal structures, tenths of mm. -/
  toWallsAndMetal : Nat
  onNonConductingSupport : Bool
  /-- Height above the floor, tenths of mm. -/
  aboveFloor : Nat
  /-- Before the test piece is placed, the field probe is in the intersection of the central longitudinal, vertical
  and transversal thirds of the space between the plates. -/
  probeInCentralThirds : Bool
  measuringEquipmentOutsideChamber : Bool
  mainUnitInCentralThirds : Bool
  mainUnitOnNonConductingSupport : Bool
  /-- Main harness and sensor and actuator cables rise vertically to the upper plate, follow its lower face to a free
  edge, pass to the upper face and go on to the supply connections. -/
  cablesRoutedByUpperPlate : Bool
  accessoryOutsideField : Bool
  /-- Longitudinal distance from the stripline to the accessory equipment, mm. -/
  accessoryDistance : Nat

/-- Source: DL 86-A/2010 [anexo] art. 272 n.ºs 1 to 6 (vigor 1900-01-01). Requirements of the 800 mm stripline test: chamber,
2 mm to the walls, at least 0,4 mm above the floor, calibration, position of the unit, cables and accessory equipment. -/
def stripline800Ok (s : Stripline800) (largestDimension : Nat) (c : Calibration) (required : Int) : Prop :=
  s.plateGap = 800 ∧ suitsStripline800 largestDimension ∧
  s.inScreenedChamber = true ∧ s.toWallsAndMetal = 20 ∧ s.onNonConductingSupport = true ∧ 4 ≤ s.aboveFloor ∧
  s.probeInCentralThirds = true ∧ s.measuringEquipmentOutsideChamber = true ∧
  calibrationOk c testFrequencies required ∧
  s.mainUnitInCentralThirds = true ∧ s.mainUnitOnNonConductingSupport = true ∧ s.cablesRoutedByUpperPlate = true ∧
  s.accessoryOutsideField = true ∧ s.accessoryDistance = 1000

/-- Positions (mm) along the longitudinal axis: the walls of the chamber, the ends of the stripline, the accessory. -/
structure ChamberAxis where
  wall1 : Int
  strip1 : Int
  strip2 : Int
  wall2 : Int
  accessory : Int

/-- Source: DL 86-A/2010 [anexo] art. 272 n.º 2 (vigor 1900-01-01). The stripline is 2 mm from the end walls of its chamber. -/
def nearWalls (a : ChamberAxis) : Prop := a.strip1 - a.wall1 = 2 ∧ a.wall2 - a.strip2 = 2 ∧ a.strip1 ≤ a.strip2

/-- Source: DL 86-A/2010 [anexo] art. 272 n.º 6 (vigor 1900-01-01). The accessory stands on the floor of the chamber, at a
longitudinal distance of 1 m from the stripline. -/
def accessoryInChamber (a : ChamberAxis) : Prop :=
  (a.accessory = a.strip1 - 1000 ∨ a.accessory = a.strip2 + 1000) ∧ a.wall1 ≤ a.accessory ∧ a.accessory ≤ a.wall2

/-- **Finding that depends on the reading.** A stripline at exactly 2 mm from the walls leaves no
place in the chamber for equipment 1 m away from it. No conflict if the 2 mm are a minimum or a slip
in the unit, or if the accessory stands outside the chamber («nomeadamente»). -/
theorem stripline_chamber_cannot_hold_accessory (a : ChamberAxis) : ¬ (nearWalls a ∧ accessoryInChamber a) := by
  unfold nearWalls accessoryInChamber; omega

/-- How external components (sensors, supply units, controls) may be connected in the TEM cell test. -/
inductive TemConnection
  | screenedPeripheral
  | throughVehicleNearCell
  | directToScreenedPanel
  | other
  deriving DecidableEq

/-- Arrangement of the TEM cell test (heights in mm). -/
structure TemSetup where
  utHeight : Nat
  cellInnerHeight : Nat
  /-- Cell fixed to a mounting panel with a coaxial socket and connected as close as possible to a connector with enough pins. -/
  cellOnPanelCloseToConnector : Bool
  cablesFromWallConnectorDirectToUT : Bool
  external : TemConnection
  screenedCablesToPeripheralsOrVehicle : Bool

/-- Source: DL 86-A/2010 [anexo] art. 274 n.ºs 3 and 4 (vigor 1900-01-01). The UT is at most one third of the inner height of
the cell, and the cell, cables and external components are connected in one of the three ways allowed. -/
def temOk (t : TemSetup) : Prop :=
  3 * t.utHeight ≤ t.cellInnerHeight ∧ t.cellOnPanelCloseToConnector = true ∧
  t.cablesFromWallConnectorDirectToUT = true ∧ t.external ≠ .other ∧ t.screenedCablesToPeripheralsOrVehicle = true

/-- Free-field test by the substitution method (lengths in mm). -/
structure FreeField where
  /-- The UT is placed under art. 275 n.ºs 2 to 6, after the calibration. -/
  utPlacedUnderArt275 : Bool
  /-- Distance from the bench ground plate to a second ground plate, if there is one, and whether they are connected. -/
  secondPlate : Option (Nat × Bool)
  /-- Power applied at each frequency during the test and power found in the calibration. -/
  appliedPower : Int → Int
  calibratedPower : Int → Int
  /-- Distance to the reference point of the nearest apparatus during calibration. -/
  nearestApparatus : Nat
  sameParameterThroughout : Bool
  compactIsotropicProbe : Bool
  probePhaseCentreAtReference : Bool
  nominalField : Int
  /-- Field during calibration at a signed distance from the reference point, on the line through it perpendicular to the
  edge of the ground plate nearest to the antenna. -/
  fieldAt : Int → Int

/-- Source: DL 86-A/2010 [anexo] art. 276 n.º 2 (vigor 1900-01-01). With no UT in place, the field at 1,00 ± 0,05 m on each side
of the reference point is at least half the nominal field; `d1` and `d2` are the two distances used. -/
def fieldContourOk (t : FreeField) (d1 d2 : Int) : Prop :=
  within 1000 50 d1 ∧ within 1000 50 d2 ∧ t.nominalField ≤ 2 * t.fieldAt d1 ∧ t.nominalField ≤ 2 * t.fieldAt (-d2)

/-- Source: DL 86-A/2010 [anexo] art. 276 n.ºs 1 and 2 (vigor 1900-01-01). Conditions of the free-field test: calibration by
substitution, placing of the UT, second plate within 5 mm and connected, same power at each frequency, probe, contour. -/
def freeFieldOk (t : FreeField) (c : Calibration) (required d1 d2 : Int) : Prop :=
  calibrationOk c testFrequencies required ∧ t.utPlacedUnderArt275 = true ∧
  (∀ p, t.secondPlate = some p → p.1 ≤ 5 ∧ p.2 = true) ∧
  (∀ f ∈ testFrequencies, t.appliedPower f = t.calibratedPower f) ∧
  1000 ≤ t.nearestApparatus ∧ t.sameParameterThroughout = true ∧ t.compactIsotropicProbe = true ∧
  t.probePhaseCentreAtReference = true ∧ fieldContourOk t d1 d2

/-! ## Noise of the moving vehicle (arts. 281 to 283 and 307 to 309) -/

/-- The sound level meter and the instruments for speed. -/
structure Instruments where
  precisionMeterIEC179 : Bool
  fastResponse : Bool
  weightingA : Bool
  calibratedAtStartOfSeries : Bool
  calibratedAtEndOfSeries : Bool
  /-- Calibrated as the manufacturer says, with a suitable sound source. -/
  calibratedWithSuitableSource : Bool
  engineSpeedTrue : Int
  engineSpeedMeasured : Int
  vehicleSpeedTrue : Int
  vehicleSpeedMeasured : Int

/-- Source: DL 86-A/2010 [anexo] art. 281 n.ºs 2 to 4 (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 307 n.º 2. Precision meter
(IEC 179), fast response, weighting A, calibrated before and after each series; speeds accurate to ±3 %. -/
def instrumentsOk (i : Instruments) : Prop :=
  i.precisionMeterIEC179 = true ∧ i.fastResponse = true ∧ i.weightingA = true ∧
  i.calibratedAtStartOfSeries = true ∧ i.calibratedAtEndOfSeries = true ∧ i.calibratedWithSuitableSource = true ∧
  withinPct 3 i.engineSpeedTrue i.engineSpeedMeasured ∧ withinPct 3 i.vehicleSpeedTrue i.vehicleSpeedMeasured

/-- Source: DL 86-A/2010 [anexo] art. 281 n.º 1 (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 307 n.º 1. At type-approval the
result of the moving test may not exceed the limit of art. 279 (annex LIII, given as a parameter). -/
def movingLevelOk (result limit279 : Int) : Prop := result ≤ limit279

/-- State of the vehicle for the moving test. -/
structure VehicleState where
  /-- Coolant, lubricants, fuel, tools, spare wheel and rider on board. -/
  inRunningOrder : Bool
  atNormalTemperature : Bool
  automaticFans : Bool
  fansInterferedWith : Bool
  drivenWheels : Nat
  normalRoadTransmissionOnly : Bool
  hasSidecar : Bool
  sidecarRemoved : Bool

/-- Source: DL 86-A/2010 [anexo] art. 282 n.º 1 b) to f) (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 308 n.º 1. Running order,
normal temperature, automatic fans left alone, normal road transmission, sidecar removed. -/
def vehicleStateOk (v : VehicleState) : Prop :=
  v.inRunningOrder = true ∧ v.atNormalTemperature = true ∧
  (v.automaticFans = true → v.fansInterferedWith = false) ∧
  (1 < v.drivenWheels → v.normalRoadTransmissionOnly = true) ∧
  (v.hasSidecar = true → v.sidecarRemoved = true)

/-- Source: DL 86-A/2010 [anexo] art. 282 n.º 1 a) (vigor 1900-01-01). Mass (kg) to add to a moped when rider and equipment
weigh `m`: none from 70 to 90 kg, the difference up to 70 kg below that (the least that complies); above 90 kg the test may
not be done (`none`). -/
def mopedBallast (m : Nat) : Option Nat := if 90 < m then none else some (70 - m)

/-- With the prescribed ballast the mass is always within 70 to 90 kg. -/
theorem mopedBallast_in_range (m b : Nat) (h : mopedBallast m = some b) : 70 ≤ m + b ∧ m + b ≤ 90 := by
  unfold mopedBallast at h
  split at h
  · cases h
  · cases h; omega

/-- Test ground for the moving test (distances in mm, sound in tenths of dB). -/
structure TestGround where
  centralTrackInNearlyFlatArea : Bool
  trackFlat : Bool
  trackDry : Bool
  lowRollingNoise : Bool
  freeFieldDeviation : Int
  /-- Distance from the centre of the acceleration track to the nearest large sound-reflecting panel, if any. -/
  nearestReflector : Option Nat
  surfaceMeetsSectionVII : Bool
  noObstacleNearMicrophone : Bool
  nobodyBetweenMicrophoneAndSource : Bool
  observerDoesNotAffectReadings : Bool

/-- Source: DL 86-A/2010 [anexo] art. 282 n.º 2 c) (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 308 n.º 2 b) and c). Free acoustic
field within 1 dB, deemed to exist when there is no large reflecting panel within 50 m of the centre of the track. -/
def freeSoundField (g : TestGround) : Prop :=
  within 0 10 g.freeFieldDeviation ∨ ∀ d, g.nearestReflector = some d → 50000 < d

/-- Source: DL 86-A/2010 [anexo] art. 282 n.º 2 (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 308 n.º 2. Requirements of the test
ground. -/
def testGroundOk (g : TestGround) : Prop :=
  g.centralTrackInNearlyFlatArea = true ∧ g.trackFlat = true ∧ g.trackDry = true ∧ g.lowRollingNoise = true ∧
  freeSoundField g ∧ g.surfaceMeetsSectionVII = true ∧ g.noObstacleNearMicrophone = true ∧
  g.nobodyBetweenMicrophoneAndSource = true ∧ g.observerDoesNotAffectReadings = true

/-- Weather and wind screen. -/
structure Weather where
  unfavourable : Bool
  gustsAffectResults : Bool
  windScreenUsed : Bool
  screenInfluenceConsidered : Bool

/-- Source: DL 86-A/2010 [anexo] art. 282 n.º 3 a) and c) (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 308 n.º 3 a) and c). No
measurement in bad weather or with gusts affecting the results; a wind screen is allowed if its influence on sensitivity and
direction is taken into account. -/
def weatherOk (w : Weather) : Prop :=
  w.unfavourable = false ∧ w.gustsAffectResults = false ∧ (w.windScreenUsed = true → w.screenInfluenceConsidered = true)

/-- Source: DL 86-A/2010 [anexo] art. 282 n.º 3 b) and d) (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 308 n.º 3 b) and d). Value
to use for a reading: none if other sources or the wind are less than 10 dB below it; corrected by the graph of the annex if
the ambient noise is 10 to 16 dB below it; the reading itself beyond that. -/
def movingReading (measured ambient wind : Int) (graph : Int → Int) : Option Int :=
  if measured - ambient < 100 ∨ measured - wind < 100 then none
  else if measured - ambient ≤ 160 then some (measured - graph (measured - ambient))
  else some measured

/-- The correction cannot save a reading taken with too much ambient noise: below a 10 dB margin no graph gives a value,
and every reading with a 10 dB margin to both ambient noise and wind has one. -/
theorem movingReading_usable_iff (m a w : Int) (g : Int → Int) :
    (movingReading m a w g).isSome = true ↔ 100 ≤ m - a ∧ 100 ≤ m - w := by
  unfold movingReading
  split
  · simp; omega
  · split <;> simp <;> omega

/-- Source: DL 86-A/2010 [anexo] art. 282 n.ºs 1 to 3 (vigor 1900-01-01). Conditions for measuring a moving moped; `ballast` is
the mass added. The margins of n.º 3 b) and d) are in `movingReading`. -/
def mopedMovingConditions (riderAndEquipment ballast : Nat) (v : VehicleState) (g : TestGround) (w : Weather) : Prop :=
  70 ≤ riderAndEquipment + ballast ∧ riderAndEquipment + ballast ≤ 90 ∧ vehicleStateOk v ∧ testGroundOk g ∧ weatherOk w

/-- Source: DL 86-A/2010 [anexo] art. 308 n.ºs 1 to 3 (vigor 1900-01-01). Conditions for measuring a moving motorcycle; unlike
art. 282 there is no limit on the mass of the rider. The margins of n.º 3 b) and d) are in `movingReading`. -/
def motorcycleMovingConditions (v : VehicleState) (g : TestGround) (w : Weather) : Prop :=
  vehicleStateOk v ∧ testGroundOk g ∧ weatherOk w

inductive Side
  | left
  | right
  deriving DecidableEq

/-- One pass of the vehicle between the lines AA' and BB'. -/
structure Pass where
  side : Side
  /-- Maximum A-weighted level, tenths of dB. -/
  maxLevel : Int
  /-- A peak was recorded that departs abnormally from the general sound level. -/
  abnormalPeak : Bool

/-- Source: DL 86-A/2010 [anexo] art. 283 n.º 1 (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 309 n.º 1. At least two valid
measurements on each side; a measurement with an abnormal peak is not valid. -/
def enoughPasses (ps : List Pass) : Prop :=
  ∀ s : Side, 2 ≤ (ps.filter fun p => p.side = s && !p.abnormalPeak).length

/-- Source: DL 86-A/2010 [anexo] art. 283 n.º 2 (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 309 n.º 2. Microphone 7,5 ± 0,2 m from
the line CC' and 1,2 ± 0,1 m above the ground. -/
def movingMicrophoneOk (toLineCC height : Int) : Prop := within 7500 200 toLineCC ∧ within 1200 100 height

inductive Throttle
  | steadyApproach
  | full
  | idle
  deriving DecidableEq

/-- Source: DL 86-A/2010 [anexo] art. 283 n.º 3 a) and b) (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 309 n.ºs 3 and 4 a) to c).
Throttle by position: steady approach, full load from the moment the front reaches AA', idle from the moment the rear reaches
BB' (each change as quick as possible). Positions grow in the direction of travel. -/
def throttleAt (aa bb front rear : Int) : Throttle :=
  if bb ≤ rear then .idle else if aa ≤ front then .full else .steadyApproach

/-- Source: DL 86-A/2010 [anexo] art. 283 n.º 3 c) (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 309 n.º 4 c). The vehicle is ridden in
a straight line with its median plane as close as possible to the line CC'. -/
def pathOk (straight asCloseAsPossibleToCC : Bool) : Prop := straight = true ∧ asCloseAsPossibleToCC = true

/-- Source: DL 86-A/2010 [anexo] art. 283 n.º 3 d) (vigor 1900-01-01). Approach speed of a moped (m/h): 30 km/h, or its maximum
speed if lower. -/
def mopedApproachSpeed (maxSpeed : Nat) : Nat := if maxSpeed < 30000 then maxSpeed else 30000

/-- Highest gear, counting from 1, whose engine speed at AA' is at least half of `s`. `rpms` lists the engine speed at the line
AA' in each gear, first gear first. -/
def highestGear : List Nat → Nat → Option Nat
  | [], _ => none
  | r :: rs, s =>
    match highestGear rs s with
    | some g => some (g + 1)
    | none => if s ≤ 2 * r then some 1 else none

inductive Gearbox
  | manual (rpms : List Nat)
  | automatic

/-- Source: DL 86-A/2010 [anexo] art. 283 n.º 3 e) (vigor 1900-01-01). With a manual gearbox, the highest gear that lets the moped
cross AA' at no less than half the engine speed of maximum power `s`. It says nothing for automatic transmissions. -/
def mopedGear (g : Gearbox) (s : Nat) : Option Nat :=
  match g with
  | .manual rpms => highestGear rpms s
  | .automatic => none

/-- Alínea e) gives no gear exactly when in every gear the engine is below half the speed of maximum power at AA'. -/
theorem mopedGear_none_iff (rpms : List Nat) (s : Nat) :
    mopedGear (.manual rpms) s = none ↔ ∀ r ∈ rpms, 2 * r < s := by
  simp only [mopedGear]
  induction rpms with
  | nil => simp [highestGear]
  | cons r rs ih =>
    unfold highestGear
    cases h : highestGear rs s with
    | some g =>
      have h' : ¬ ∀ r ∈ rs, 2 * r < s := fun hc => by rw [ih.mpr hc] at h; cases h
      simp only [reduceCtorEq, false_iff]
      exact fun hc => h' fun x hx => hc x (List.mem_cons_of_mem _ hx)
    | none =>
      have h' := ih.mp h
      by_cases hr : s ≤ 2 * r
      · simp only [hr, if_true, reduceCtorEq, false_iff]
        exact fun hc => by have := hc r List.mem_cons_self; omega
      · simp only [hr, if_false, true_iff]
        intro x hx
        rcases List.mem_cons.mp hx with rfl | hx
        · omega
        · exact h' x hx

/-- The approach speed set by each alínea of art. 283 n.º 3 that a reference could point to. -/
inductive SpeedSource
  | alineaD
  | alineaE

/-- Source: DL 86-A/2010 [anexo] art. 283 n.º 3 d) and e) (vigor 1900-01-01). Speed (m/h) set by each alínea: d) sets one, e) only
selects a gear. -/
def speedSetBy (a : SpeedSource) (maxSpeed : Nat) : Option Nat :=
  match a with
  | .alineaD => some (mopedApproachSpeed maxSpeed)
  | .alineaE => none

/-- Source: DL 86-A/2010 [anexo] art. 283 n.º 3 f) (vigor 1900-01-01). Speed for a moped with automatic transmission: "às velocidades
referidas na alínea anterior". `target` is the alínea the reference is taken to mean: literally e), sensibly d). -/
def automaticMopedSpeed (target : SpeedSource) (maxSpeed : Nat) : Option Nat := speedSetBy target maxSpeed

/-- **Finding.** Followed literally, the reference in f) leads to an alínea that sets neither a speed nor, for an automatic
transmission, a gear; read as pointing to d), it always gives a speed of at most 30 km/h. -/
theorem automatic_moped_literal_reference_empty (maxSpeed s : Nat) :
    automaticMopedSpeed .alineaE maxSpeed = none ∧ mopedGear .automatic s = none ∧
    ∃ v, automaticMopedSpeed .alineaD maxSpeed = some v ∧ v ≤ 30000 := by
  refine ⟨rfl, rfl, _, rfl, ?_⟩
  unfold mopedApproachSpeed; split <;> omega

/-- Source: DL 86-A/2010 [anexo] art. 309 n.º 5 a) (vigor 1900-01-01). Approach speed (m/h) of a motorcycle with a non-automatic
gearbox: the lower of 50 km/h and the speed `v75` at which the engine turns at 75 % of the speed S of the information form. -/
def motorcycleApproachSpeed (v75 : Nat) : Nat := min 50000 v75

/-- The gears in which a motorcycle is tested. -/
inductive GearTest
  | second
  | third
  | secondAndThird
  deriving DecidableEq

/-- Source: DL 86-A/2010 [anexo] art. 309 n.º 5 b) i) to iii) (vigor 1900-01-01). Up to four gears: second; five or more: third if the
engine does not exceed 175 cm³, second and third if it does. -/
def gearTest (gears cc : Nat) : GearTest :=
  if gears ≤ 4 then .second else if cc ≤ 175 then .third else .secondAndThird

/-- Source: DL 86-A/2010 [anexo] art. 309 n.º 5 b) i) to iv) (vigor 1900-01-01). Twice the test result, from the levels `l2` and `l3`
in second and third gear: the level in the single gear, or the average of the two. If in second gear the engine goes beyond
100 % of S near the exit line, the result is the level in third gear. -/
def twiceMotorcycleResult (gears cc : Nat) (overrevsInSecond : Bool) (l2 l3 : Int) : Int :=
  match gearTest gears cc with
  | .third => 2 * l3
  | .second => if overrevsInSecond then 2 * l3 else 2 * l2
  | .secondAndThird => if overrevsInSecond then 2 * l3 else l2 + l3

/-- Over-revving in second gear lowers the result exactly when that gear counts and is the louder one: a motorcycle whose engine
passes 100 % of S is then judged on its quieter gear alone. -/
theorem overrev_lowers_result_iff (gears cc : Nat) (l2 l3 : Int) :
    twiceMotorcycleResult gears cc true l2 l3 < twiceMotorcycleResult gears cc false l2 l3 ↔
      l3 < l2 ∧ (gears ≤ 4 ∨ 175 < cc) := by
  unfold twiceMotorcycleResult gearTest
  by_cases h : gears ≤ 4
  · simp [h] <;> omega
  · by_cases h' : cc ≤ 175
    · simp [h, h'] <;> omega
    · simp [h, h'] <;> omega

/-- Source: DL 86-A/2010 [anexo] art. 309 n.º 6 a) (vigor 1900-01-01). Approach speeds (m/h) for an automatic motorcycle without manual
selector: 30, 40 and 50 km/h, each replaced by 75 % of the maximum road speed when that is lower (rounded down to 1 m/h). -/
def automaticSpeeds (maxSpeed : Nat) : List Nat := [30000, 40000, 50000].map fun v => min v (3 * maxSpeed / 4)

/-- Source: DL 86-A/2010 [anexo] art. 309 n.º 6 a) (vigor 1900-01-01). The condition used is one with the highest sound level. -/
def selectsLoudest (levelAt : Nat → Int) (maxSpeed chosen : Nat) : Prop :=
  chosen ∈ automaticSpeeds maxSpeed ∧ ∀ v ∈ automaticSpeeds maxSpeed, levelAt v ≤ levelAt chosen

/-- Source: DL 86-A/2010 [anexo] art. 309 n.º 6 b) i) (vigor 1900-01-01). Approach of an automatic motorcycle with a manual selector:
below 50 km/h with the engine at 75 % of `s`, or at 50 km/h with the engine below 75 % of `s`; if at 50 km/h the gearbox shifts
down to first, the speed may be raised to at most 60 km/h. -/
def selectorApproachOk (speed rpm s : Nat) (shiftsToFirstAt50 : Bool) : Prop :=
  (speed < 50000 ∧ 4 * rpm = 3 * s) ∨ (speed = 50000 ∧ 4 * rpm < 3 * s) ∨
  (shiftsToFirstAt50 = true ∧ 50000 < speed ∧ speed ≤ 60000)

/-- The two approach conditions of n.º 6 b) i) leave out one point, which the "menor destas velocidades" of n.º 5 a) covers for manual
gearboxes: exactly 50 km/h with the engine at exactly 75 % of S. -/
theorem selector_approach_boundary (rpm s : Nat) (b : Bool) (h : 4 * rpm = 3 * s) :
    ¬ selectorApproachOk 50000 rpm s b ∧ motorcycleApproachSpeed 50000 = 50000 := by
  refine ⟨?_, rfl⟩
  unfold selectorApproachOk; omega

/-- Source: DL 86-A/2010 [anexo] art. 309 n.º 6 b) ii) (vigor 1900-01-01). Selector position for the test, among `x` forward positions:
the highest; if the gearbox shifts down by itself after AA', the highest minus 1, then minus 2. `shiftsDown p` is the behaviour in
position `p`; kick-down is not used. `none` if it shifts down in all three or the position does not exist. -/
def selectorPosition (x : Nat) (shiftsDown : Nat → Bool) : Option Nat :=
  [x, x - 1, x - 2].find? fun p => decide (0 < p) && !shiftsDown p

inductive Charge
  | maximum
  | minimum
  | other
  deriving DecidableEq

/-- A hybrid mode of the vehicle: how large its electric and its combustion components are. -/
structure HybridMode where
  electric : Nat
  combustion : Nat

/-- Source: DL 86-A/2010 [anexo] art. 309 n.º 7 (vigor 1900-01-01). A hybrid is tested twice: condition A with the batteries fully charged and
the mode with the largest electric component; condition B with the batteries at minimum charge and the mode with the largest
combustion component. -/
def hybridTestsOk (modes : List HybridMode) (chargeA chargeB : Charge) (modeA modeB : HybridMode) : Prop :=
  chargeA = .maximum ∧ modeA ∈ modes ∧ (∀ m ∈ modes, m.electric ≤ modeA.electric) ∧
  chargeB = .minimum ∧ modeB ∈ modes ∧ (∀ m ∈ modes, m.combustion ≤ modeB.combustion)

/-! ## Noise of the stationary vehicle (arts. 286, 287, 312 and 313) -/

/-- Vehicle, ground and surroundings in the stationary test (distances in mm, sound in tenths of dB). -/
structure StationaryConditions where
  atNormalTemperature : Bool
  automaticFans : Bool
  fansInterferedWith : Bool
  gearInNeutral : Bool
  majorAcousticDisturbance : Bool
  rolledEarthTrack : Bool
  /-- Smallest distance from the sides of the rectangular ground to the outline of the vehicle, handlebar excluded. -/
  sidesToOutline : Nat
  vehicleInsideRectangle : Bool
  /-- A large obstacle, or a person other than the observer and the rider, is inside the rectangle. -/
  obstacleInside : Bool
  /-- Distance from the microphone to the nearest stone kerb, if any. -/
  kerb : Option Nat
  level : Int
  ambientAndWind : Int
  windScreenUsed : Bool
  screenInfluenceConsidered : Bool

/-- Source: DL 86-A/2010 [anexo] art. 286 n.ºs 1 to 3 (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 312 n.ºs 1 to 3. Conditions of the stationary
test, the same for mopeds and motorcycles. The advice to let the driven wheel turn freely if the transmission cannot be disengaged
("é conveniente"), and the surfaces called especially suitable, are not conditions. -/
def stationaryConditionsOk (c : StationaryConditions) : Prop :=
  c.atNormalTemperature = true ∧ (c.automaticFans = true → c.fansInterferedWith = false) ∧ c.gearInNeutral = true ∧
  c.majorAcousticDisturbance = false ∧ c.rolledEarthTrack = false ∧ 3000 ≤ c.sidesToOutline ∧
  c.vehicleInsideRectangle = true ∧ c.obstacleInside = false ∧ (∀ d, c.kerb = some d → 1000 ≤ d) ∧
  100 ≤ c.level - c.ambientAndWind ∧ (c.windScreenUsed = true → c.screenInfluenceConsidered = true)

/-- Position of the microphone in the stationary test (mm and degrees). -/
structure StationaryMicrophone where
  outletHeight : Nat
  height : Nat
  facesOutlet : Bool
  toOutlet : Nat
  axisParallelToTrack : Bool
  angleToExhaustPlane : Int
  /-- On the side of the exhaust plane that gives the greatest distance to the outline of the vehicle, handlebar excluded. -/
  onFarSide : Bool

/-- Source: DL 86-A/2010 [anexo] art. 287 n.º 2 a) to c) (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 313 n.º 2 a) to d). Microphone at the height
of the outlet but never below 0,2 m, facing it at 0,5 m, axis parallel to the track and at 45° ± 10° to the exhaust plane, on
the far side. -/
def stationaryMicrophoneOk (m : StationaryMicrophone) : Prop :=
  m.height = max m.outletHeight 200 ∧ m.facesOutlet = true ∧ m.toOutlet = 500 ∧ m.axisParallelToTrack = true ∧
  within 45 10 m.angleToExhaustPlane ∧ m.onFarSide = true

/-- What to do with several exhaust outlets. -/
inductive OutletRule
  /-- One microphone position, at the outlet nearest to the outline or at the highest one. -/
  | single
  /-- Measure at each outlet and keep the highest value. -/
  | eachKeepHighest
  /-- Neither alínea applies. -/
  | notCovered
  deriving DecidableEq

/-- Source: DL 86-A/2010 [anexo] art. 287 n.º 2 d) and e) (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 313 n.º 2 d) and e). `gaps` lists the
distances (mm) between the centres of every two outlets: none above 0,3 m, one position; all above, separate measurements. -/
def outletRule (gaps : List Nat) : OutletRule :=
  if gaps.all (· ≤ 300) then .single else if gaps.all (300 < ·) then .eachKeepHighest else .notCovered

/-- Two outlets (one distance) are always covered, but three outlets in a row, 0,2 m apart, are not: the outer two are 0,4 m apart.
This depends on reading "as distâncias" in e) as all of them. -/
theorem outlets_mixed_layout :
    (∀ g : Nat, outletRule [g] ≠ .notCovered) ∧ outletRule [200, 200, 400] = .notCovered := by
  refine ⟨fun g => ?_, by decide⟩
  unfold outletRule
  by_cases h : g ≤ 300
  · simp [h]
  · simp [h] <;> omega

/-- Source: DL 86-A/2010 [anexo] art. 287 n.º 3 a) and b) (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 313 n.º 3 a) and b). Four times the steady
engine speed of the test: half of `s` above 5000 r.p.m., three quarters of `s` up to 5000. -/
def fourTimesTestRpm (s : Nat) : Nat := if 5000 < s then 2 * s else 3 * s

/-- The rule drops at 5000 r.p.m.: an engine rated between 5001 and 7499 r.p.m. is tested at a lower speed than one rated at
5000, and no other rating above 5000 is. -/
theorem testRpm_drop_iff (s : Nat) (h : 5000 < s) : fourTimesTestRpm s < fourTimesTestRpm 5000 ↔ s < 7500 := by
  simp [fourTimesTestRpm, h]; omega

/-- One stationary measurement: what the recorded period covers and the sound meter's maximum over it. -/
structure StationaryMeasurement where
  steadyRpmTimesFour : Nat
  /-- From the steady speed the throttle is quickly released to idle. -/
  throttleQuicklyToIdle : Bool
  coversBriefSteadyPeriod : Bool
  coversWholeDeceleration : Bool
  readings : List Int
  result : Int

/-- Source: DL 86-A/2010 [anexo] art. 287 n.º 3 (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 313 n.º 3. The measurement covers a short steady period and
the whole deceleration, and its result is the highest indication of the meter. -/
def stationaryMeasurementOk (s : Nat) (m : StationaryMeasurement) : Prop :=
  m.steadyRpmTimesFour = fourTimesTestRpm s ∧ m.throttleQuicklyToIdle = true ∧ m.coversBriefSteadyPeriod = true ∧
  m.coversWholeDeceleration = true ∧ m.result ∈ m.readings ∧ ∀ r ∈ m.readings, r ≤ m.result

/-- Source: DL 86-A/2010 [anexo] art. 287 n.º 1 (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 313 n.º 1. At least three measurements at each
measuring point. -/
def stationarySeriesOk (s : Nat) (points : List (List StationaryMeasurement)) : Prop :=
  points ≠ [] ∧ ∀ ms ∈ points, 3 ≤ ms.length ∧ ∀ m ∈ ms, stationaryMeasurementOk s m

/-! ## Silencers with fibrous absorbent material (arts. 289, 290, 315 and 316) -/

/-- Tests on the fibrous material (temperatures in °C, sizes in µm). -/
structure FibreTests where
  placedWhereGasesPass : Bool
  /-- a): four-hour conditioning in the furnace. -/
  tempA : Int
  hoursA : Nat
  fibresShrank : Bool
  /-- b): one-hour conditioning, then sieving. -/
  tempB : Int
  hoursB : Nat
  sieveISO3310 : Bool
  testedISO2599 : Bool
  /-- The size that decides passage through the sieve, one entry for each unit of equal mass of the sample. -/
  sizes : List Nat
  /-- c): immersion in the synthetic condensate of the article (10 ml HBr 1 N, 10 ml H₂SO₄ 1 N, water up to 1000 ml). -/
  condensateAsPrescribed : Bool
  tempC : Int
  hoursC : Nat
  /-- Loss of mass, in tenths of a per cent. -/
  lossPermille : Nat
  /-- d): before weighing, washed in distilled water and dried for one hour at 105 °C. -/
  washedAndDried105For1h : Bool

/-- Units of mass retained by a sieve of the given mesh. -/
def retained (mesh : Nat) (sizes : List Nat) : Nat := (sizes.filter (mesh < ·)).length

/-- Source: DL 86-A/2010 [anexo] art. 289 n.º 3 (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 315 n.º 3. Conditions on the material, for a sieve of
nominal mesh `mesh` (µm): not in the path of the gases, 650 ± 5 °C for 4 h without shrinking, 98 % retained after 1 h at 650 ± 5 °C, at most
10,5 % loss after 24 h at 90 ± 5 °C in the condensate. -/
def fibreOk (mesh : Nat) (t : FibreTests) : Prop :=
  t.placedWhereGasesPass = false ∧
  within 650 5 t.tempA ∧ t.hoursA = 4 ∧ t.fibresShrank = false ∧
  within 650 5 t.tempB ∧ t.hoursB = 1 ∧ t.sieveISO3310 = true ∧ t.testedISO2599 = true ∧
  t.sizes ≠ [] ∧ 98 * t.sizes.length ≤ 100 * retained mesh t.sizes ∧
  t.condensateAsPrescribed = true ∧ within 90 5 t.tempC ∧ t.hoursC = 24 ∧ t.lossPermille ≤ 105 ∧
  t.washedAndDried105For1h = true

/-- Source: DL 86-A/2010 [anexo] art. 289 n.º 3 b) (vigor 1900-01-01). Mesh for mopeds as written: "250 mm" (in µm). -/
def mopedMesh : Nat := 250000

/-- Source: DL 86-A/2010 [anexo] art. 315 n.º 3 b) (vigor 1900-01-01). Mesh for motorcycles as written: "250 (mi)m", that is 250 µm. -/
def motorcycleMesh : Nat := 250

/-- A silencer with fibrous absorbent material. -/
structure FibrousSilencer where
  containsAsbestos : Bool
  /-- Suitable devices keep the material in place during the whole use of the silencer. -/
  heldInPlace : Bool
  /-- Result of the moving test after the fibrous material is removed, tenths of dB. -/
  levelWithoutFibre : Int
  tests : FibreTests

/-- Source: DL 86-A/2010 [anexo] art. 289 n.ºs 1 to 3 (vigor 1900-01-01). Fibrous material in a moped silencer: no asbestos, held in place, and either
n.ºs 2 and 3 (sound level of art. 281 n.º 1 without the fibre, and material tests) or the conditioning of art. 290. -/
def mopedFibrousOk (x : FibrousSilencer) (limit279 : Int) (conditionedUnder290 : Prop) : Prop :=
  x.containsAsbestos = false ∧ x.heldInPlace = true ∧
  ((movingLevelOk x.levelWithoutFibre limit279 ∧ fibreOk mopedMesh x.tests) ∨ conditionedUnder290)

/-- Source: DL 86-A/2010 [anexo] art. 315 n.ºs 1 to 3 (vigor 1900-01-01). The same rule for motorcycles: n.ºs 2 (level of art. 279 without the fibre)
and 3, or the conditioning of art. 316. -/
def motorcycleFibrousOk (x : FibrousSilencer) (limit279 : Int) (conditionedUnder316 : Prop) : Prop :=
  x.containsAsbestos = false ∧ x.heldInPlace = true ∧
  ((x.levelWithoutFibre ≤ limit279 ∧ fibreOk motorcycleMesh x.tests) ∨ conditionedUnder316)

/-- **Finding**, a wrong unit: with the mesh printed in art. 289 («250 mm»), material whose fibres
are all 250 mm or smaller would fail the test, and the silencer would be lawful only through the
conditioning of art. 290. That is only what the printed unit gives to the letter, as the header
says. With the micrometres of art. 315 the test is an ordinary one. -/
theorem moped_sieve_rejects_ordinary_fibre (x : FibrousSilencer) (limit : Int) (p : Prop)
    (hs : ∀ d ∈ x.tests.sizes, d ≤ 250000) (h : mopedFibrousOk x limit p) : p := by
  obtain ⟨_, _, h | h⟩ := h
  · obtain ⟨_, hf⟩ := h
    unfold fibreOk at hf
    obtain ⟨_, _, _, _, _, _, _, _, hne, hr, _⟩ := hf
    have h0 : retained mopedMesh x.tests.sizes = 0 := by
      unfold retained mopedMesh
      rw [List.length_eq_zero_iff, List.filter_eq_nil_iff]
      intro d hd
      have := hs d hd
      simp; omega
    have : x.tests.sizes.length ≠ 0 := fun hl => hne (List.length_eq_zero_iff.mp hl)
    omega
  · exact h

/-- A material with fibres of 1 cm that meets every other condition. -/
def sampleFibre : FibreTests where
  placedWhereGasesPass := false
  tempA := 650
  hoursA := 4
  fibresShrank := false
  tempB := 650
  hoursB := 1
  sieveISO3310 := true
  testedISO2599 := true
  sizes := [10000]
  condensateAsPrescribed := true
  tempC := 90
  hoursC := 24
  lossPermille := 50
  washedAndDried105For1h := true

/-- The same wrong unit: to the letter, one material complies with art. 315 for motorcycles and
fails art. 289 for mopeds, because of the mesh alone. -/
theorem same_fibre_motorcycle_yes_moped_no : fibreOk motorcycleMesh sampleFibre ∧ ¬ fibreOk mopedMesh sampleFibre := by
  constructor <;> simp [fibreOk, sampleFibre, within, retained, motorcycleMesh, mopedMesh]

/-- Conditioning of a moped silencer by continuous road driving. -/
structure RoadConditioning where
  totalKm : Nat
  urbanKm : Nat
  /-- The rest of the cycle consists of long journeys. -/
  restIsLongJourneys : Bool
  alternations : Nat
  /-- Duration of each stop, in minutes. -/
  stops : List Nat
  onRoad : Bool
  correspondingTrackProgramme : Bool

/-- Share of urban driving, "50 % (mais ou menos) 10 %", read in percentage points. -/
def urbanSharePoints (urban total : Nat) : Prop := 40 * total ≤ 100 * urban ∧ 100 * urban ≤ 60 * total

/-- The same words read as 50 % with a tolerance of one tenth of it. -/
def urbanShareRelative (urban total : Nat) : Prop := 45 * total ≤ 100 * urban ∧ 100 * urban ≤ 55 * total

/-- The relative reading is stricter; the two differ exactly from 40 % to 45 % and from 55 % to 60 % of urban driving. -/
theorem urban_readings_differ (u t : Nat) :
    (urbanShareRelative u t → urbanSharePoints u t) ∧
    ((urbanSharePoints u t ∧ ¬ urbanShareRelative u t) ↔
      (40 * t ≤ 100 * u ∧ 100 * u < 45 * t) ∨ (55 * t < 100 * u ∧ 100 * u ≤ 60 * t)) := by
  unfold urbanShareRelative urbanSharePoints; omega

/-- Source: DL 86-A/2010 [anexo] art. 290 n.º 2 (vigor 1900-01-01). At least 2000 km, 50 ± 10 % urban and the rest in long journeys, at least 6
alternations, at least 10 stops of at least 3 hours; a corresponding programme on a test track may replace the road. -/
def mopedRoadOk (r : RoadConditioning) : Prop :=
  2000 ≤ r.totalKm ∧ urbanSharePoints r.urbanKm r.totalKm ∧ r.urbanKm ≤ r.totalKm ∧ r.restIsLongJourneys = true ∧
  6 ≤ r.alternations ∧ 10 ≤ (r.stops.filter (180 ≤ ·)).length ∧
  (r.onRoad = true ∨ r.correspondingTrackProgramme = true)

/-- Where the exhaust system is mounted for the conditioning by pulses. -/
inductive Mounting
  | onVehicleOnRollers
  | onEngineOnTestBench
  | other
  deriving DecidableEq

/-- Conditioning by pulses (pressures in mbar, distances in mm, times in minutes). -/
structure PulseConditioning where
  mounting : Mounting
  rigAtExhaustOutlet : Bool
  /-- The rig is that of the figure in the annex or one that gives comparable results. -/
  rigAsFigureOrComparable : Bool
  fastValve : Bool
  interruptions : Nat
  /-- Where the back-pressure is measured, downstream of the inlet flange. -/
  gaugeDownstream : Nat
  openingPressure : Nat
  /-- Highest back-pressure that can be measured before the engine stops. -/
  maxPressure : Nat
  closingPressure : Int
  /-- Stabilized back-pressure with the valve open. -/
  stabilizedPressure : Int
  /-- The time relay is set for the gas evacuation time that results from the valve rule. -/
  relaySetForEvacuation : Bool
  rpm : Nat
  power : Nat
  /-- Power at full throttle at 75 % of `S`. -/
  fullThrottlePower : Nat
  drainHolesClosed : Bool
  durationMinutes : Nat

/-- Source: DL 86-A/2010 [anexo] art. 290 n.º 3 c) (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 316 n.º 1 b) iv). The valve opens at 0,35 to 0,40 bar or,
if the engine cannot reach that, at 90 % of the highest back-pressure measurable before it stops. -/
def valveOpensAt (maxPressure p : Nat) : Prop :=
  if 350 ≤ maxPressure then 350 ≤ p ∧ p ≤ 400 else 10 * p = 9 * maxPressure

/-- The fallback leaves a jump: an engine that cannot reach 0,35 bar has its valve opened below 0,315 bar, never in between. -/
theorem valve_fallback_jump (mx p : Nat) (h : valveOpensAt mx p) : p < 315 ∨ 350 ≤ p := by
  unfold valveOpensAt at h
  split at h <;> omega

/-- Source: DL 86-A/2010 [anexo] art. 290 n.º 3 (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 316 n.º 1 b). Conditioning by pulses, for an engine with maximum
power at `s` r.p.m.: 2500 interruptions by a fast valve, opening and closing pressures (gauge at least 100 mm downstream), engine at
75 % of `s`, 50 % of the full-throttle power, drains closed, done within 48 hours. Hourly cooling is allowed, not required. -/
def pulseOk (s : Nat) (p : PulseConditioning) : Prop :=
  p.mounting ≠ .other ∧ p.rigAtExhaustOutlet = true ∧ p.rigAsFigureOrComparable = true ∧ p.fastValve = true ∧
  p.interruptions = 2500 ∧ 100 ≤ p.gaugeDownstream ∧ valveOpensAt p.maxPressure p.openingPressure ∧
  withinPct 10 p.stabilizedPressure p.closingPressure ∧ p.relaySetForEvacuation = true ∧
  4 * p.rpm = 3 * s ∧ 2 * p.power = p.fullThrottlePower ∧ p.drainHolesClosed = true ∧ p.durationMinutes ≤ 48 * 60

/-- One cycle on the test bench. -/
structure BenchCycle where
  phases : Nat
  /-- The engine conditions and the duration of each phase are those of the table in the annex. -/
  phasesFollowAnnexTable : Bool
  /-- Stop after the cycle, in minutes. -/
  stopAfter : Nat

/-- Cooling of engine and silencer during the bench conditioning. -/
structure Cooling where
  requestedByManufacturer : Bool
  /-- Distance from the exhaust outlet to the point where the temperature is recorded, mm. -/
  pointToOutlet : Nat
  temperature : Int

/-- Conditioning on the test bench. -/
structure BenchConditioning where
  engineRepresentativeOnBench : Bool
  cycles : List BenchCycle
  cooling : Option Cooling
  rpmTrue : Int
  rpmMeasured : Int
  vehicleSpeedTrue : Int
  vehicleSpeedMeasured : Int

/-- Source: DL 86-A/2010 [anexo] art. 290 n.º 4 (vigor 1900-01-01); DL 86-A/2010 [anexo] art. 316 n.º 1 c). Bench conditioning with `n` cycles of six phases, each
followed by a stop of at least 6 hours. Cooling needs a request of the manufacturer, and the temperature, within 100 mm of the
outlet, may not exceed one of `refTemps`, recorded on the road. Vehicle speed or engine speed ("e ou") known to ±3 %. -/
def benchOk (n : Nat) (refTemps : List Int) (b : BenchConditioning) : Prop :=
  b.engineRepresentativeOnBench = true ∧ b.cycles.length = n ∧
  (∀ c ∈ b.cycles, c.phases = 6 ∧ c.phasesFollowAnnexTable = true ∧ 360 ≤ c.stopAfter) ∧
  (∀ k, b.cooling = some k → k.requestedByManufacturer = true ∧ k.pointToOutlet ≤ 100 ∧ ∃ t ∈ refTemps, k.temperature ≤ t) ∧
  (withinPct 3 b.rpmTrue b.rpmMeasured ∨ withinPct 3 b.vehicleSpeedTrue b.vehicleSpeedMeasured)

/-- Source: DL 86-A/2010 [anexo] art. 290 n.ºs 1 to 4 (vigor 1900-01-01). Before the tests of arts. 281 to 284 the moped silencer is brought to its normal
state by one of three methods; three bench cycles, cooling limit at 75 % of S in the highest gear (`tempAt75`). -/
def mopedConditioned (s : Nat) (tempAt75 : Int) (r : Option RoadConditioning) (p : Option PulseConditioning)
    (b : Option BenchConditioning) : Prop :=
  (∃ x, r = some x ∧ mopedRoadOk x) ∨ (∃ x, p = some x ∧ pulseOk s x) ∨ (∃ x, b = some x ∧ benchOk 3 [tempAt75] x)

/-- Source: DL 86-A/2010 [anexo] art. 316 n.º 1 (vigor 1900-01-01). The same for motorcycles before the tests of arts. 307 to 310: the minimum road distance
`minKm` and the number of bench cycles `cycles` depend on the category (annex LVI n.ºs 5 and 6, not in the DB); cooling limit at 110 km/h
or at 75 % of S in the highest gear. `km` is the distance driven. -/
def motorcycleConditioned {Category : Type} (minKm cycles : Category → Nat) (cat : Category) (s : Nat)
    (tempAt110 tempAt75 : Int) (km : Option Nat) (p : Option PulseConditioning) (b : Option BenchConditioning) : Prop :=
  (∃ x, km = some x ∧ minKm cat ≤ x) ∨ (∃ x, p = some x ∧ pulseOk s x) ∨
  (∃ x, b = some x ∧ benchOk (cycles cat) [tempAt110, tempAt75] x)

/-! ## Replacement silencers for mopeds (arts. 297 and 302) -/

/-- The moped supplied with the application, fitted with a silencer of the type originally mounted (tenths of dB). -/
structure ReferenceMoped where
  representativeOfModel : Bool
  approvedUnderThisChapter : Bool
  movingLevel : Int
  limit279 : Int
  stationaryLevel : Int
  /-- Value found at the type-approval of the moped and shown on the manufacturer's plate. -/
  plateLevel : Int
  /-- Limit that applied to the model when first registered. -/
  limitAtFirstRegistration : Int

/-- Source: DL 86-A/2010 [anexo] art. 297 c) (vigor 1900-01-01). If its model was approved under this chapter: at most 1 dB above the limit of art. 279
moving and 3 dB above the plate value stationary; otherwise at most 1 dB above the limit at its first registration. -/
def referenceMopedOk (m : ReferenceMoped) : Prop :=
  m.representativeOfModel = true ∧
  (if m.approvedUnderThisChapter then m.movingLevel ≤ m.limit279 + 10 ∧ m.stationaryLevel ≤ m.plateLevel + 30
   else m.movingLevel ≤ m.limitAtFirstRegistration + 10)

/-- What the applicant supplies for the approval of a replacement exhaust. -/
structure Submission where
  samples : Nat
  originalExhaustSupplied : Bool
  moped : Option ReferenceMoped
  separateIdenticalEngine : Bool

/-- Source: DL 86-A/2010 [anexo] art. 297 (vigor 1900-01-01). On request of the technical service the applicant supplies two samples, an exhaust like the
original one, a moped that meets c) and, if the authorities find it necessary, a separate identical engine. -/
def submissionOk (requested engineNeeded : Bool) (s : Submission) : Prop :=
  requested = true →
    2 ≤ s.samples ∧ s.originalExhaustSupplied = true ∧ (∃ m, s.moped = some m ∧ referenceMopedOk m) ∧
    (engineNeeded = true → s.separateIdenticalEngine = true)

/-- Comparison of a replacement silencer with the original one on the moped of art. 297 c). -/
structure Comparison where
  originalIsNew : Bool
  replacementIsNew : Bool
  bothOnArt297Moped : Bool
  byPowerCurve : Bool
  /-- Operation of the moped comparable to that with the original silencer or a component of it. -/
  comparableOperation : Bool
  powerOriginal : Int
  powerReplacement : Int
  speedOriginal : Int
  speedReplacement : Int

/-- Source: DL 86-A/2010 [anexo] art. 302 n.ºs 1 to 3 (vigor 1900-01-01). Both silencers new, fitted in turn to the moped of art. 297 c) and compared by the
power curve; maximum power and maximum speed within ±5 % of those with the original silencer. -/
def replacementPerformanceOk (c : Comparison) : Prop :=
  c.comparableOperation = true ∧ c.originalIsNew = true ∧ c.replacementIsNew = true ∧ c.bothOnArt297Moped = true ∧ c.byPowerCurve = true ∧
  withinPct 5 c.powerOriginal c.powerReplacement ∧ withinPct 5 c.speedOriginal c.speedReplacement

end Law.Acts.DL_86_A_2010.P005
