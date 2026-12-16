import Law.Common

/-!
# DL 145/2000 — two- and three-wheel motor vehicles (anti-theft devices, inscriptions, plate space), batch 007

## Articles formalized
1 (scope and the seven exclusions of n.º 2), 21 (key-locking system: number of combinations, hidden code,
resistance torque, pin / plate gorge limits), 22 (protective device: no accidental locking, 20 m·daN static torque
for types 1-3, minimum 20º steering angle except tricycles / quadricycles, type 4 blocks the driving wheel),
28 (test cycle: operations a)-f), engagement torque 5,88 ± 0,25 Nm, ≥ 10 s between engagements),
31 (EC type-approval and registration of motorcycles > 50 cm3 subject to the inscription requirements),
35 (vehicle identification number: unique identification for 30 years), 46 (rear plate space dimensions by
category), 49 (maximum height 1,50 m), 50 (minimum height 0,20 m or the wheel radius if smaller).

## Modelling choices and readings
* Lengths are in millimetres, power in watts, displacement in cm3, time in seconds.
* Torques are in milli-newton-metres (mNm). Art. 22 n.º 2 writes "20 m da N" (metre-decanewton, 1 m·daN = 10 Nm),
  i.e. 200 000 mNm. Art. 21 n.º 4 writes "0,245 da N", a torque with the "m" dropped; we read it as
  0,245 m·daN = 2 450 mNm (see notes). Art. 28 c) is stated in Nm: 5,88 ± 0,25 Nm = 5 630 .. 6 130 mNm.
* Art. 21 n.º 1: the required number of combinations is `min 1000 annualProduction`. N.º 2 ("cerca de 1 por
  1000") is approximate and n.º 3 / n.º 1 of art. 22 are qualitative: they are `Bool` inputs.
* Art. 21 n.º 4 a)/b): a gorge is identified by (depth code, direction); "gargantas idênticas, operando no mesmo
  sentido, adjacentes" is the longest run of equal consecutive gorges (≤ 2); "60% / 50% de gargantas idênticas" is
  read as: the most frequent gorge accounts for at most 60% (pins) / 50% (plates) of all gorges.
* Art. 22 n.º 3: the 20º condition is "para a esquerda e ou para a direita"; we model the locking angle actually
  required by the device (in degrees, the smaller of the two sides if both) and require ≥ 20.
* Art. 46 c): the dimensions for private cars ("veículos particulares") are not in this batch; the function
  returns `none` (= apply the private-car rules) for those categories.
* Art. 50: the floor is `min 200 wheelRadius` (mm).
* Art. 35 n.º 2: modelled as a uniqueness predicate on a register of (VIN, production year) pairs of one manufacturer:
  no two distinct vehicles with the same VIN within a 30-year window.

## Notes (not findings)
* Art. 21 n.º 4 "um binário inferior a 0,245 da N" lacks the length unit (DB text); art. 22 n.º 2 uses "m da N",
  so the unit is read as m·daN. Theorem `engagement_torque_above_lock_threshold` shows the art. 28 engagement torque
  band lies above that threshold and far below the art. 22 resistance torque (`engagement_torque_below_resistance`).
* Art. 46 a) gives two alternative formats, neither of which contains the other (`moped_formats_incomparable`).
* Art. 46 b)/c) split tricycles at 15 kW with no gap or overlap (`plate_space_total`).
* Arts. 49 and 50 always leave a non-empty height window (`height_window_nonempty`).
* Art. 31 only mentions registration ("matrícula") of motorcycles above 50 cm3; other categories' registration is
  outside this article.

## Findings
None.

## Left out
The content of arts. 36.º-38.º (VIN structure, cited by art. 35 n.º 3), the annexes, and the test bench procedure
beyond the cycle steps of art. 28.
-/

namespace Law.Acts.DL_145_2000.P007

/-! ## Art. 1 — scope -/

/-- Facts about a vehicle relevant to the exclusions of art. 1 n.º 2. -/
structure ScopeFacts where
  designSpeedKmh : Nat
  pedestrianControlled : Bool
  forDisabled : Bool
  forCompetition : Bool
  inUseBeforeEntryIntoForce : Bool
  agriculturalOrOtherMachine : Bool
  offRoadLeisureThreeWheel1F2R : Bool   -- n.º 2 g): off-road leisure, three symmetric wheels, one front two rear
  isArt2Vehicle : Bool                  -- n.º 1: one of the vehicles listed in art. 2
deriving Repr

/-- Source: DL 145/2000 [decreto] art. 1 n.º 2 (vigor 1900-01-01). Excluded vehicles, alíneas a) to g). -/
def excluded (v : ScopeFacts) : Bool :=
  v.designSpeedKmh ≤ 6 || v.pedestrianControlled || v.forDisabled || v.forCompetition ||
  v.inUseBeforeEntryIntoForce || v.agriculturalOrOtherMachine || v.offRoadLeisureThreeWheel1F2R

/-- Source: DL 145/2000 [decreto] art. 1 n.º 1 (vigor 1900-01-01). The diploma applies to art. 2 vehicles not excluded by n.º 2. -/
def inScope (v : ScopeFacts) : Bool := v.isArt2Vehicle && !excluded v

theorem slow_vehicle_out_of_scope (v : ScopeFacts) (h : v.designSpeedKmh ≤ 6) : inScope v = false := by
  simp [inScope, excluded, h]

/-! ## Art. 21 — key-locking system -/

/-- Source: DL 145/2000 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Minimum number of key combinations: 1000, or the annual production if lower. -/
def requiredCombinations (annualProduction : Nat) : Nat := min 1000 annualProduction

theorem requiredCombinations_le_1000 (n : Nat) : requiredCombinations n ≤ 1000 := Nat.min_le_left _ _

theorem requiredCombinations_mono {a b : Nat} (h : a ≤ b) :
    requiredCombinations a ≤ requiredCombinations b := by
  unfold requiredCombinations; omega

/-- A gorge of the lock cylinder: depth code and operating direction. -/
structure Gorge where
  depth : Nat
  dir : Bool
deriving DecidableEq, Repr

inductive CylinderKind | pins | plates
deriving DecidableEq, Repr

/-- Longest run of equal adjacent gorges. -/
def maxRun : List Gorge → Nat
  | [] => 0
  | g :: gs =>
    let rec go (prev : Gorge) (cur best : Nat) : List Gorge → Nat
      | [] => max cur best
      | h :: hs => if h = prev then go h (cur + 1) best hs else go h 1 (max cur best) hs
    go g 1 0 gs

/-- Count of the most frequent gorge. -/
def maxIdentical (gs : List Gorge) : Nat :=
  gs.foldl (fun acc g => max acc (gs.count g)) 0

/-- Source: DL 145/2000 [decreto] art. 21 n.º 4 a) b) (vigor 1900-01-01). Identical-gorge share limit in percent: 60 for pins, 50 for plates. -/
def identicalShareLimit : CylinderKind → Nat
  | .pins => 60
  | .plates => 50

/-- Source: DL 145/2000 [decreto] art. 21 n.º 4 a) b) (vigor 1900-01-01). At most two identical adjacent gorges and at most 60% / 50% identical gorges. -/
def gorgesOk (k : CylinderKind) (gs : List Gorge) : Bool :=
  maxRun gs ≤ 2 && maxIdentical gs * 100 ≤ identicalShareLimit k * gs.length

/-- Source: DL 145/2000 [decreto] art. 21 n.º 4 (vigor 1900-01-01). Torque (mNm, read as 0,245 m·daN) below which the cylinder must not turn without the key. -/
def lockTurnThresholdmNm : Nat := 2450

/-- Inputs describing a key-locking system. -/
structure KeyLock where
  combinations : Nat
  annualProduction : Nat
  frequencyAbout1in1000 : Bool   -- n.º 2 (approximate, judged)
  codeHidden : Bool              -- n.º 3
  minTorqueToTurnWithoutKeymNm : Nat  -- smallest torque that turns the locked cylinder with anything but the key
  kind : CylinderKind
  gorges : List Gorge

/-- Source: DL 145/2000 [decreto] art. 21 n.os 1-4 (vigor 1900-01-01). Compliance of a key-locking system. -/
def keyLockOk (l : KeyLock) : Bool :=
  decide (l.combinations ≥ requiredCombinations l.annualProduction) && l.frequencyAbout1in1000 && l.codeHidden &&
  decide (l.minTorqueToTurnWithoutKeymNm ≥ lockTurnThresholdmNm) && gorgesOk l.kind l.gorges

/-- Pins tolerate a higher identical share than plates: plates-compliant gorges are pins-compliant. -/
theorem plates_ok_implies_pins_ok (gs : List Gorge) (h : gorgesOk .plates gs = true) :
    gorgesOk .pins gs = true := by
  simp [gorgesOk, identicalShareLimit] at *
  omega

/-- A 10-gorge plate cylinder with 6 identical (non-adjacent) gorges passes for pins but not for plates. -/
theorem pins_plates_differ :
    let a : Gorge := ⟨1, true⟩; let b : Gorge := ⟨2, true⟩; let c : Gorge := ⟨3, false⟩
    let gs := [a, b, a, c, a, b, a, c, a, a]
    gorgesOk .pins gs = true ∧ gorgesOk .plates gs = false := by decide

/-! ## Art. 22 — safety conditions of the protective device -/

inductive DeviceType | t1 | t2 | t3 | t4
deriving DecidableEq, Repr

inductive VehicleCat
  | ciclomotor | motociclo | triciclo | quadricicloLigeiro | quadriciclo
deriving DecidableEq, Repr

/-- Source: DL 145/2000 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Static torque (mNm) devices of types 1-3 must withstand: 20 m·daN. -/
def resistanceTorquemNm : Nat := 200000

/-- Source: DL 145/2000 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Minimum steering angle (degrees) for locking. -/
def minLockAngleDeg : Nat := 20

def isTriOrQuad : VehicleCat → Bool
  | .triciclo | .quadricicloLigeiro | .quadriciclo => true
  | _ => false

structure ProtectiveDevice where
  type : DeviceType
  cat : VehicleCat
  noAccidentalLockRisk : Bool        -- n.º 1 (judged)
  withstoodTorquemNm : Nat           -- n.º 2: torque withstood both ways, statically, without unsafe damage
  lockAngleDeg : Nat                 -- n.º 3: smallest steering angle at which it can lock
  blocksDrivingWheelAtMaxTorque : Bool  -- n.º 4

/-- Source: DL 145/2000 [decreto] art. 22 n.os 1-4 (vigor 1900-01-01). Safety conditions by device type; the 20º rule does not apply to devices for tricycles and quadricycles. -/
def deviceOk (d : ProtectiveDevice) : Bool :=
  d.noAccidentalLockRisk &&
  match d.type with
  | .t4 => d.blocksDrivingWheelAtMaxTorque
  | _ => decide (d.withstoodTorquemNm ≥ resistanceTorquemNm) &&
         (isTriOrQuad d.cat || decide (d.lockAngleDeg ≥ minLockAngleDeg))

/-- The angle condition is the only thing that differs between a motorcycle and a tricycle device. -/
theorem angle_exception_tricycle (d : ProtectiveDevice) (h : d.type ≠ .t4) (hc : d.cat = .triciclo) :
    deviceOk d = (d.noAccidentalLockRisk && decide (d.withstoodTorquemNm ≥ resistanceTorquemNm)) := by
  cases d with
  | mk t c _ _ _ _ =>
    simp only at h hc; subst hc
    cases t <;> simp_all [deviceOk, isTriOrQuad]

/-! ## Art. 28 — test cycle -/

inductive CycleStep | start | arm | engage | disengage | returnPos
deriving DecidableEq, Repr

/-- Source: DL 145/2000 [decreto] art. 28 a)-f) (vigor 1900-01-01). One test cycle: steps b)-e) are repeated in the opposite rotation. -/
def testCycle : List (CycleStep × Bool) :=  -- Bool: true = forward rotation
  [(.start, true), (.arm, true), (.engage, true), (.disengage, true), (.returnPos, true),
   (.arm, false), (.engage, false), (.disengage, false), (.returnPos, false)]

/-- Source: DL 145/2000 [decreto] art. 28 c) (vigor 1900-01-01). Engagement torque 5,88 ± 0,25 Nm, in mNm. -/
def engagementTorqueOk (tmNm : Nat) : Bool := 5630 ≤ tmNm && tmNm ≤ 6130

/-- Source: DL 145/2000 [decreto] art. 28 g) (vigor 1900-01-01). At least 10 s between two successive engagements (engagement instants in seconds). -/
def intervalsOk : List Nat → Bool
  | a :: b :: rest => decide (a + 10 ≤ b) && intervalsOk (b :: rest)
  | _ => true

theorem testCycle_two_engagements : (testCycle.filter (fun s => s.1 = .engage)).length = 2 := by decide

theorem engagement_torque_below_resistance (t : Nat) (h : engagementTorqueOk t = true) :
    t < resistanceTorquemNm := by
  simp [engagementTorqueOk, resistanceTorquemNm] at *; omega

theorem engagement_torque_above_lock_threshold (t : Nat) (h : engagementTorqueOk t = true) :
    lockTurnThresholdmNm < t := by
  simp [engagementTorqueOk, lockTurnThresholdmNm] at *; omega

/-! ## Art. 31 — type-approval and registration -/

/-- Source: DL 145/2000 [decreto] art. 31 (vigor 1900-01-01). EC type-approval of a two/three-wheel model by the DGV, subject to the inscription requirements. -/
def typeApprovalGranted (meetsInscriptionReqs : Bool) : Bool := meetsInscriptionReqs

/-- Source: DL 145/2000 [decreto] art. 31 (vigor 1900-01-01). Registration of motorcycles above 50 cm3, subject to the inscription requirements. -/
def motorcycleRegistrationGranted (cat : VehicleCat) (cc : Nat) (meetsInscriptionReqs : Bool) : Bool :=
  cat == .motociclo && decide (cc > 50) && meetsInscriptionReqs

/-! ## Art. 35 — VIN -/

/-- Source: DL 145/2000 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Identification period during which a VIN must be unique: 30 years. -/
def vinUniquenessYears : Nat := 30

/-- Source: DL 145/2000 [decreto] art. 35 n.º 2 (vigor 1900-01-01). A manufacturer register (vehicle id, VIN, year) identifies vehicles unambiguously over 30 years. -/
def vinRegisterOk (reg : List (Nat × String × Nat)) : Bool :=
  reg.all fun x => reg.all fun y =>
    x.1 == y.1 || x.2.1 != y.2.1 ||
      (decide (x.2.2 + vinUniquenessYears ≤ y.2.2) || decide (y.2.2 + vinUniquenessYears ≤ x.2.2))

theorem vin_reuse_within_30_years_bad :
    vinRegisterOk [(1, "ABC", 2000), (2, "ABC", 2029)] = false := by decide

/-! ## Art. 46 — plate space dimensions -/

/-- Category for art. 46, with tricycle power (W) and body. -/
inductive PlateCat
  | ciclomotor
  | quadLigeiro (body : Bool)
  | motociclo
  | triciclo (powerW : Nat)
  | quadNaoLigeiro (body : Bool)
deriving DecidableEq, Repr

/-- Source: DL 145/2000 [decreto] art. 46 a)-c) (vigor 1900-01-01). Admissible (width, height) formats in mm; `none` = private-car rules apply (c). -/
def plateSpace : PlateCat → Option (List (Nat × Nat))
  | .ciclomotor => some [(100, 175), (145, 125)]
  | .quadLigeiro false => some [(100, 175), (145, 125)]
  | .motociclo => some [(280, 210)]
  | .triciclo p => if p ≤ 15000 then some [(280, 210)] else none
  | .quadNaoLigeiro false => some [(280, 210)]
  | .quadLigeiro true => none
  | .quadNaoLigeiro true => none

theorem moped_formats_incomparable :
    ¬ (100 ≤ 145 ∧ 175 ≤ 125) ∧ ¬ (145 ≤ 100 ∧ 125 ≤ 175) := by decide

/-- Every tricycle falls in exactly one of b) (≤ 15 kW) or c) (> 15 kW). -/
theorem plate_space_total (p : Nat) :
    (plateSpace (.triciclo p) = some [(280, 210)]) ≠ (plateSpace (.triciclo p) = none) := by
  unfold plateSpace; by_cases h : p ≤ 15000 <;> simp [h]

/-! ## Arts. 49-50 — mounting height -/

/-- Source: DL 145/2000 [decreto] art. 49 (vigor 1900-01-01). Maximum height (mm) of any point of the plate space, unladen. -/
def maxPlateHeightMm : Nat := 1500

/-- Source: DL 145/2000 [decreto] art. 50 (vigor 1900-01-01). Minimum height (mm): 0,20 m, or the wheel radius if smaller, unladen. -/
def minPlateHeightMm (wheelRadiusMm : Nat) : Nat := min 200 wheelRadiusMm

/-- Source: DL 145/2000 [decreto] art. 49 (vigor 1900-01-01). The space (lowest and highest point, mm, unladen) is within the height window of arts. 49-50. -/
def plateHeightOk (wheelRadiusMm lowestMm highestMm : Nat) : Bool :=
  decide (lowestMm ≥ minPlateHeightMm wheelRadiusMm) && decide (highestMm ≤ maxPlateHeightMm)

theorem height_window_nonempty (r : Nat) : minPlateHeightMm r < maxPlateHeightMm := by
  unfold minPlateHeightMm maxPlateHeightMm; omega

theorem min_height_mono (r s : Nat) (h : r ≤ s) : minPlateHeightMm r ≤ minPlateHeightMm s := by
  unfold minPlateHeightMm; omega

end Law.Acts.DL_145_2000.P007
