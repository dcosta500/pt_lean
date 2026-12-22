import Law.Common

/-!
# DL 38382/1951 — Regulamento Geral das Edificações Urbanas (RGEU), batch 013

## Articles formalized ([anexo])
9 (eight-year periodic repair), 10 (extraordinary works / demolition after vistoria, 3-day notification),
19 (continuous foundations), 25 §§ 1–5 (masonry walls: brick tolerance, hollow/mixed brick by group and floor,
hard stone), 27 (when wall strength justification may be required), 29 (cellar walls), 31 (impermeable wall
lining 1,50 m), 37 (timber floor joists), 43 (flat concrete roofs, slope ≥ 1 %), 44 (gutters), 50 (lifts),
56 (anti-pollution floors, 100 m rural radius), 59 (45° height rule, slope tolerance, corner buildings,
gaps in a row), 60 (10 m between facades), 62 (rear yards), 65 (ceiling heights), 66 n.º 2–7 (compartments,
laundry share, typology, fused kitchens), 67 n.º 2 (gross / useful / habitable area), 69 (room dimensions),
71 (windows, glazed balconies), 73 (window clearances), 76 (impermeable strip), 78 (storage cellars).

Triaged: art. 38 (`data-gap`: the table of timber roof sections is "ver documento original").

## Modelling choices and readings
* Lengths in centimetres (art. 69: millimetres, to express the literal "2,70 cm"), areas in cm²
  (1 m² = 10 000 cm²) unless stated; all `Nat`.
* Judgment clauses ("sempre que necessário", "comprovadamente equivalentes", "justifiquem por cálculos",
  "manifesta a ausência de perigo") are `Bool` inputs.
* Art. 9: "uma vez em cada período de oito anos" read as: no more than eight years between the last repair
  (or completion) and the next; the anniversary date is the deadline.
* Art. 10 § 2: "três dias" counted as calendar days from the approval of the minutes (no other rule stated).
  The vistoria under Código Administrativo art. 51 § 1 is taken as a `Bool` input (not read).
* Art. 25: the thickness table itself is missing from the DB ("ver documento original"); its value is a
  parameter. Floors are counted from the top (1 = topmost floor).
* Art. 59: in each vertical plane, the 45° line from the opposite alignment means the element height above
  ground may not exceed its horizontal distance to that alignment.
* Art. 25 §§ 2–3: mixed solid/hollow brick in groups C–E is taken as allowed wherever § 3 allows pure hollow
  brick (a fortiori); the text does not address it otherwise.
* Art. 65 n.º 4 applied to the pé-direito; the residual part (≤ 20 % of the ceiling) may go down to 2,20 m
  (habitação) / 2,70 m (comércio).
* Art. 66: the table of n.º 1 is missing; the table areas enter as parameters (n.º 7).
* Art. 73: distances are measured from the outer limits of projecting balconies etc. (art. 75, read from the
  DB); the caller supplies the measured distance.

## Notes (not findings)
* Art. 69 n.º 3 "Exceptua-se do preceituado no número anterior o compartimento destinado a cozinha, em que a
  dimensão mínima admitida será de 1,70 m": the reference points to n.º 2, but the content (a minimum
  dimension) matches n.º 1 a). We read n.º 3 as a lex specialis replacing the 2,10 m minimum for kitchens
  (`kitchen_readings_differ` shows that the two readings differ for kitchens between 1,70 m and 2,10 m wide).
* Art. 25 § 3: the hollow-brick permissions are nested C ⊆ D ⊆ E (`hollow_nested`).
* Art. 65 n.º 4: the residual habitação minimum (2,20 m) coincides with n.º 2 (`residual_eq_exception`).
* Art. 56 § único / art. 10 / art. 60 § único / art. 62 § 3 leave the decisive call to the câmara.

## Findings
* `art50_n1_n3_both_false_at_11_5_m`: no number of art. 50 covers a last floor at exactly 11,5 m.
  Lifts are mandatory when its height «exceder 11,5 m» (n.º 1), and space for a future lift is
  required when it «for inferior a 11,5 m» (n.º 3). Only this error in the limits is claimed. That
  such a building has no duty to install a lift or to provide for one is not claimed, because the
  anexo of DL 163/2006 also governs residential buildings. With fewer than five floors and a
  difference of levels «não superior a 11,5 m», it may be built without lifts (3.2.1), but then
  «deve ser prevista no projecto a possibilidade de todos os pisos serem servidos por meios
  mecânicos de comunicação vertical instalados a posteriori» (3.2.2). With five floors or more the
  permission of 3.2.1 does not apply. The two acts do not measure the height in the same way.
* Art. 69 n.º 1 d) (depends on the reading): "um círculo de diâmetro não inferior a 2,70 cm",
  against metres in a) to c) ("2,70 m" in c)). Read in metres, like the rest of the article, there
  is no problem: this is a slip of unit in the consolidated text. It was not checked against the
  publication of 1986, which is not in the DB, so it may come from the transcription. Only to the
  letter would a room of ≥ 15 m² with openings on both far walls be allowed to be narrower than a 9
  m² room (`room_literal_nonmonotone`).

## Left out
Art. 19 n.º 2 (admissible soil pressure: engineering data, inputs only), art. 44 last paragraph and art. 76
second paragraph (qualitative drainage duties), art. 50 n.º 2 sizing "de acordo com o número de habitantes",
art. 67 n.º 1 (table missing), art. 78 § único (council may add rules).
-/

namespace Law.Acts.DL_38382_1951.P013

open Law

/-! ## Art. 9 — periodic repair -/

/-- Source: DL 38382/1951 [anexo] art. 9 (vigor 1900-01-01). Latest date for the next repair: eight years after
the last one. -/
def repairDeadline (last : Date) : Date := ⟨last.y + 8, last.m, last.d⟩

/-- Source: DL 38382/1951 [anexo] art. 9 (vigor 1900-01-01). Building in breach on `today` if no repair since `last`
and the eight-year period has elapsed. -/
def repairOverdue (last today : Date) : Bool := decide ((repairDeadline last).key < today.key)

theorem repair_ok_within_period (last : Date) : repairOverdue last (repairDeadline last) = false := by
  simp [repairOverdue]

/-! ## Art. 10 — extraordinary works and demolition -/

/-- Grounds for an art. 10 order. -/
structure Art10Case where
  vistoriaDone : Bool          -- vistoria preceded (art. 51 § 1 Código Administrativo / § 1)
  badSanitation : Bool
  badSolidity : Bool
  fireRisk : Bool
  threatensRuin : Bool
  publicHealthDanger : Bool

/-- Source: DL 38382/1951 [anexo] art. 10 (vigor 1900-01-01). The câmara may order corrective works
(salubridade, solidez, incêndio) only after a vistoria. -/
def mayOrderWorks (c : Art10Case) : Bool :=
  c.vistoriaDone && (c.badSanitation || c.badSolidity || c.fireRisk)

/-- Source: DL 38382/1951 [anexo] art. 10 § 1 (vigor 1900-01-01). Total or partial demolition after vistoria when the
building threatens ruin or endangers public health. -/
def mayOrderDemolition (c : Art10Case) : Bool :=
  c.vistoriaDone && (c.threatensRuin || c.publicHealthDanger)

/-- Source: DL 38382/1951 [anexo] art. 10 § 2 (vigor 1900-01-01). Deliberation notified to the owner within three
days of approval of the minutes. -/
def notificationTimely (minutesApproved notified : Date) : Bool :=
  decide (minutesApproved.key ≤ notified.key && notified.key ≤ (minutesApproved.addDays 3).key)

theorem no_order_without_vistoria (c : Art10Case) (h : c.vistoriaDone = false) :
    mayOrderWorks c = false ∧ mayOrderDemolition c = false := by
  simp [mayOrderWorks, mayOrderDemolition, h]

example : notificationTimely ⟨1952, 12, 30⟩ ⟨1953, 1, 2⟩ = true := by decide
example : notificationTimely ⟨1952, 12, 30⟩ ⟨1953, 1, 3⟩ = false := by decide

/-! ## Art. 19 — continuous foundations -/

structure Foundation where
  depthInFirmGround : Nat      -- cm
  hardRock : Bool
  depthEnsuresEvenPressure : Bool
  pressureWithinAdmissible : Bool
  hydrophobicNeeded : Bool
  hydrophobicLayer : Bool
  hydraulicMasonryUpTo : Nat   -- cm above exterior ground
  maxStepProjection : Nat      -- cm, largest step projection (0 if single width)
  minStepHeight : Nat          -- cm, matching step height
  stepsJustifiedByCalc : Bool

/-- Source: DL 38382/1951 [anexo] art. 19 (vigor 1900-01-01). Compliance of a continuous foundation: ≥ 50 cm into firm
ground (less on hard rock), soil pressure, hydrophobic layer when needed, hydraulic masonry up to 50 cm above
ground, step projection ≤ step height unless justified by calculation. -/
def foundationOk (f : Foundation) : Bool :=
  (f.hardRock || decide (50 ≤ f.depthInFirmGround)) && f.depthEnsuresEvenPressure
  && f.pressureWithinAdmissible && (!f.hydrophobicNeeded || f.hydrophobicLayer)
  && decide (50 ≤ f.hydraulicMasonryUpTo)
  && (f.stepsJustifiedByCalc || decide (f.maxStepProjection ≤ f.minStepHeight))

/-! ## Art. 25 — masonry walls -/

inductive WallGroup | A | B | C | D | E
  deriving DecidableEq, Repr

inductive Masonry | solidBrick | mixedBrick | hollowBrick | irregularStone | hardIrregularStone | dressedStone
  deriving DecidableEq, Repr

/-- Source: DL 38382/1951 [anexo] art. 25 § 1 (vigor 1900-01-01). Minimum thickness for bricks of other dimensions:
table thickness less up to 10 % (table value is a parameter: missing from the DB). -/
def minThicknessOtherBrick (tableCm : Nat) : Nat := (tableCm * 90 + 99) / 100

/-- Source: DL 38382/1951 [anexo] art. 25 §§ 2–3 (vigor 1900-01-01). Whether a masonry kind is permitted in a wall
of the group on floor `fromTop` (1 = topmost floor; `aboveGround` false for floors below ground). -/
def masonryPermitted (g : WallGroup) (m : Masonry) (fromTop : Nat) (aboveGround : Bool)
    (holesOnOuterFace : Bool := false) : Bool :=
  match m with
  | .mixedBrick => (g = .A || g = .B) && decide (fromTop ≤ 2) && !holesOnOuterFace
                   || (g = .C || g = .D || g = .E) && hollowAllowed g
  | .hollowBrick => hollowAllowed g
  | _ => true
where
  hollowAllowed (g : WallGroup) : Bool :=
    match g with
    | .C => decide (fromTop ≤ 2)
    | .D => decide (fromTop ≤ 4)
    | .E => aboveGround
    | _ => false

/-- Source: DL 38382/1951 [anexo] art. 25 § 4 (vigor 1900-01-01). Irregular stone walls below the four top floors,
when the minimum thicknesses are used, must be of hard stone. -/
def stoneOk (m : Masonry) (fromTop : Nat) (usesMinimumThickness : Bool) : Bool :=
  !(m = .irregularStone && decide (4 < fromTop) && usesMinimumThickness)

/-- § 3 permissions are nested: C ⊆ D ⊆ E (for floors above ground). -/
theorem hollow_nested (k : Nat) :
    (masonryPermitted .C .hollowBrick k true = true → masonryPermitted .D .hollowBrick k true = true) ∧
    (masonryPermitted .D .hollowBrick k true = true → masonryPermitted .E .hollowBrick k true = true) := by
  simp [masonryPermitted, masonryPermitted.hollowAllowed]; omega

theorem hollow_never_AB (k : Nat) (ag : Bool) :
    masonryPermitted .A .hollowBrick k ag = false ∧ masonryPermitted .B .hollowBrick k ag = false := by
  simp [masonryPermitted, masonryPermitted.hollowAllowed]

/-! ## Art. 27 — strength justification -/

/-- Source: DL 38382/1951 [anexo] art. 27 (vigor 1900-01-01). Justification of wall strength may be required when
free height > 3,50 m, loads exceed ordinary dwellings (in particular > 300 kg/m² or considerable dynamic loads). -/
def justificationMayBeRequired (freeHeightCm overloadKgM2 : Nat) (aboveOrdinary dynamicLoads : Bool) : Bool :=
  decide (350 < freeHeightCm) || aboveOrdinary || decide (300 < overloadKgM2) || dynamicLoads

/-! ## Art. 29 — cellar walls -/

/-- Source: DL 38382/1951 [anexo] art. 29 (vigor 1900-01-01). Habitable cellars: walls ≥ 60 cm and impermeable coating
up to ≥ 20 cm above ground, unless a proven-equivalent solution; walls touching ground follow art. 19 n.º 3. -/
def habitableCellarOk (wallCm coatingAboveGroundCm : Nat) (equivalentSolution art19n3 : Bool) : Bool :=
  art19n3 && (equivalentSolution || (decide (60 ≤ wallCm) && decide (20 ≤ coatingAboveGroundCm)))

/-! ## Art. 31 — wet-room linings -/

inductive WetRoom | bathroom | toilet | pantry | kitchen | laundry
  deriving DecidableEq, Repr

/-- Source: DL 38382/1951 [anexo] art. 31 (vigor 2024-01-01). Walls of wet rooms lined with impermeable, easy-clean
material up to at least 1,50 m. -/
def wetRoomLiningOk (_r : WetRoom) (liningHeightCm : Nat) (impermeableEasyClean : Bool) : Bool :=
  impermeableEasyClean && decide (150 ≤ liningHeightCm)

/-! ## Art. 37 — timber floor joists -/

/-- Source: DL 38382/1951 [anexo] art. 37 (vigor 1900-01-01). Joists: section not below 16 × 8 cm (or equivalent in
strength and stiffness), with spacing ≤ 40 cm for that section; strutted (tarugadas) if span > 2,5 m. -/
def joistsOk (heightCm widthCm spacingCm spanCm : Nat) (equivalent strutted : Bool) : Bool :=
  (equivalent || (decide (16 ≤ heightCm) && decide (8 ≤ widthCm))) && decide (spacingCm ≤ 40)
  && (decide (spanCm ≤ 250) || strutted)

/-! ## Arts. 43–44 — roofs and gutters -/

/-- Source: DL 38382/1951 [anexo] art. 43 § 2 (vigor 1900-01-01). Terrace drainage slope not below 1 % (slope in
per mille). -/
def terraceSlopeOk (slopePerMille : Nat) : Bool := decide (10 ≤ slopePerMille)

/-- Source: DL 38382/1951 [anexo] art. 44 (vigor 1900-01-01). Gutters: protective flap ≥ 25 cm, longitudinal slope
≥ 2 mm/m, useful section ≥ 2 cm² per m² of horizontal covered area. -/
def gutterOk (flapCm slopeMmPerM sectionCm2 coveredM2 : Nat) : Bool :=
  decide (25 ≤ flapCm) && decide (2 ≤ slopeMmPerM) && decide (2 * coveredM2 ≤ sectionCm2)

/-- Gutter section requirement is monotone in the covered area. -/
theorem gutter_mono (f s c c' a : Nat) (h : c' ≤ c) (hg : gutterOk f s a c = true) :
    gutterOk f s a c' = true := by
  simp [gutterOk] at *; omega

/-! ## Art. 50 — lifts -/

structure LiftCase where
  collective : Bool
  floors : Nat
  lastFloorHeightCm : Nat   -- measured from lowest start of interior access steps/ramps
  lifts : Nat
  minCapacityPersons : Nat
  serveAllFloors : Bool
  futureLiftSpace : Bool

/-- Source: DL 38382/1951 [anexo] art. 50 n.º 1 (vigor 1986-07-05). Lifts mandatory in collective housing when the
last residential floor is above 11,5 m. -/
def liftsMandatory (c : LiftCase) : Bool := c.collective && decide (1150 < c.lastFloorHeightCm)

/-- Source: DL 38382/1951 [anexo] art. 50 n.º 3 (vigor 1986-07-05). Space for at least one future lift: collective
housing, more than three floors, height below 11,5 m. -/
def futureSpaceRequired (c : LiftCase) : Bool :=
  c.collective && decide (3 < c.floors) && decide (c.lastFloorHeightCm < 1150)

/-- Source: DL 38382/1951 [anexo] art. 50 (vigor 1986-07-05). Compliance: n.º 2 (at least two lifts, ≥ 4 persons,
serving all floors) when mandatory; n.º 3 space otherwise. -/
def liftsOk (c : LiftCase) : Bool :=
  (!liftsMandatory c || (decide (2 ≤ c.lifts) && decide (4 ≤ c.minCapacityPersons) && c.serveAllFloors))
  && (!futureSpaceRequired c || c.futureLiftSpace || decide (1 ≤ c.lifts))

/-- Finding: at exactly 11,5 m neither n.º 1 nor n.º 3 of art. 50 applies, whatever the number of
floors. Only this error in the limits is claimed: the building is not without a rule on lifts,
because of the anexo of DL 163/2006 (3.2.1 and 3.2.2). -/
theorem art50_n1_n3_both_false_at_11_5_m (c : LiftCase) (h : c.lastFloorHeightCm = 1150) :
    liftsMandatory c = false ∧ futureSpaceRequired c = false := by
  simp [liftsMandatory, futureSpaceRequired, h]

/-- n.º 1 and n.º 3 never overlap. -/
theorem lift_cases_disjoint (c : LiftCase) :
    ¬ (liftsMandatory c = true ∧ futureSpaceRequired c = true) := by
  simp [liftsMandatory, futureSpaceRequired]; intros; omega

/-! ## Art. 56 — anti-pollution floors -/

/-- Source: DL 38382/1951 [anexo] art. 56 (vigor 1900-01-01). Whether impermeable floors and anti-pollution measures
are required: filth-producing facilities in urban zones; agricultural/industrial ones in rural zones with protected
waters closer than 100 m, or farther unless absence of danger is manifest. -/
def antiPollutionRequired (urban filthFacility agriIndustrial : Bool) (waterDistM : Option Nat)
    (noDangerManifest : Bool) : Bool :=
  (urban && filthFacility) ||
  (!urban && agriIndustrial &&
    match waterDistM with
    | none => false
    | some d => decide (d < 100) || !noDangerManifest)

theorem rural_within_100_always (d : Nat) (hd : d < 100) (b : Bool) :
    antiPollutionRequired false false true (some d) b = true := by
  simp [antiPollutionRequired, hd]

/-! ## Arts. 59–60, 62 — heights and spacing -/

/-- Source: DL 38382/1951 [anexo] art. 59 §§ 1–2 (vigor 1900-01-01). Maximum height (cm) of an element at horizontal
distance `distCm` from the fronting alignment (45° rule), plus up to 1,50 m on the descending part of sloping
ground; on a corner, within 15 m of the corner, the narrower/lower street facade may reach the height allowed on
the other street. -/
def maxHeight (distCm : Nat) (descendingSlope : Bool) (corner : Option (Nat × Nat)) : Nat :=
  let base := distCm + (if descendingSlope then 150 else 0)
  match corner with
  | some (otherAllowedCm, fromCornerCm) => if fromCornerCm ≤ 1500 then max base otherAllowedCm else base
  | none => base

/-- Source: DL 38382/1951 [anexo] art. 59 § 4 and art. 60 (vigor 1900-01-01). Minimum interval at a simple break in a
row of buildings: mean of the two heights, but never below 10 m between facades with habitable-room openings. -/
def rowGapMin (h1 h2 : Nat) (habitableOpenings : Bool) : Nat :=
  max ((h1 + h2 + 1) / 2) (if habitableOpenings then 1000 else 0)

/-- Source: DL 38382/1951 [anexo] art. 60 (vigor 1900-01-01). Minimum distance between facades with habitable-room
openings: 10 m; on streets already lined, the câmara may fix less, not below the existing interval. -/
def facadeDistanceMin (councilReduced : Option Nat) (existingCm : Nat) : Nat :=
  match councilReduced with
  | none => 1000
  | some r => max r existingCm |> min 1000

theorem facade_min_never_above_10m (r : Option Nat) (e : Nat) : facadeDistanceMin r e ≤ 1000 := by
  cases r <;> simp [facadeDistanceMin]; omega

theorem maxHeight_mono (d d' : Nat) (s : Bool) (c : Option (Nat × Nat)) (h : d ≤ d') :
    maxHeight d s c ≤ maxHeight d' s c := by
  unfold maxHeight
  cases c with
  | none => cases s <;> simp <;> omega
  | some p => obtain ⟨a, b⟩ := p; cases s <;> simp <;> split <;> omega

/-- Source: DL 38382/1951 [anexo] art. 62 §§ 1–3 (vigor 1900-01-01). Own rear yard (when no common yard): depth at
every point ≥ half the adjacent facade height, min 6 m, free uncovered area ≥ 40 m²; corner plots may be exempted
if light, ventilation and sun are assured. -/
def rearYardOk (commonYard cornerExempt : Bool) (minDepthCm facadeHeightCm freeAreaCm2 : Nat) : Bool :=
  commonYard || cornerExempt ||
  (decide (2 * minDepthCm ≥ facadeHeightCm) && decide (600 ≤ minDepthCm) && decide (400000 ≤ freeAreaCm2))

/-! ## Art. 65 — ceiling heights -/

inductive Space | habitable | service | commercial
  deriving DecidableEq, Repr
-- service = vestíbulos, corredores, instalações sanitárias, despensas, arrecadações

/-- Source: DL 38382/1951 [anexo] art. 65 n.º 1–3 (vigor 1975-11-23). Minimum free ceiling height (cm). -/
def minCeiling : Space → Nat
  | .habitable => 240
  | .service => 220
  | .commercial => 300

/-- Source: DL 38382/1951 [anexo] art. 65 n.º 1 (vigor 1975-11-23). Minimum floor-to-floor height in housing. -/
def minFloorToFloor : Nat := 270

/-- Source: DL 38382/1951 [anexo] art. 65 n.º 4 (vigor 1975-11-23). Irregular ceilings: the minimum is kept over
≥ 80 % of the ceiling area; on the rest it may fall to 2,20 m (housing) / 2,70 m (commerce). -/
def irregularCeilingOk (s : Space) (ceilingArea areaAtMin lowestRest : Nat) : Bool :=
  let residual := if s = .commercial then 270 else 220
  decide (5 * areaAtMin ≥ 4 * ceilingArea) && (decide (areaAtMin = ceilingArea) || decide (residual ≤ lowestRest))

theorem residual_eq_exception : (if Space.habitable = .commercial then 270 else 220) = minCeiling .service := rfl

/-! ## Arts. 66–67 — compartments and areas -/

/-- Source: DL 38382/1951 [anexo] art. 66 n.º 5 (vigor 2024-01-01). Dwelling type T_x, x = number of bedrooms. -/
def typology (bedrooms : Nat) : String := "T" ++ toString bedrooms

/-- Source: DL 38382/1951 [anexo] art. 66 n.º 4 (vigor 2024-01-01). A delimited laundry space takes at least 2 m² of
the area supplement. -/
def laundryOk (delimited : Bool) (laundryCm2 : Nat) : Bool := !delimited || decide (20000 ≤ laundryCm2)

/-- Source: DL 38382/1951 [anexo] art. 66 n.º 6–7 (vigor 2024-01-01). Non-autonomous kitchen (kitchenette etc.)
may fuse with other rooms except sanitary ones; the fused area must reach the sum of the table areas
(table of n.º 1 missing in the DB: parameters). -/
def fusedKitchenOk (withSanitary : Bool) (fusedAreaCm2 : Nat) (tableAreasCm2 : List Nat) : Bool :=
  !withSanitary && decide (tableAreasCm2.foldl (· + ·) 0 ≤ fusedAreaCm2)

inductive RoomKind | habitable | vestibule | circulation | sanitary | storage | similar | wardrobe
  deriving DecidableEq, Repr

/-- Source: DL 38382/1951 [anexo] art. 67 n.º 2 b) (vigor 1975-12-01). Useful area: sum of all compartments. -/
def usefulArea (rooms : List (RoomKind × Nat)) : Nat := (rooms.map (·.2)).foldr (· + ·) 0

/-- Source: DL 38382/1951 [anexo] art. 67 n.º 2 c) (vigor 1975-12-01). Habitable area: excludes vestibules,
circulation, sanitary, storage and similar compartments. -/
def habitableArea (rooms : List (RoomKind × Nat)) : Nat :=
  ((rooms.filter (fun r => r.1 = .habitable)).map (·.2)).foldr (· + ·) 0

theorem habitable_le_useful (rooms : List (RoomKind × Nat)) : habitableArea rooms ≤ usefulArea rooms := by
  induction rooms with
  | nil => simp [habitableArea, usefulArea]
  | cons r rs ih =>
    simp only [habitableArea, usefulArea] at *
    by_cases h : r.1 = .habitable <;> simp [List.filter, h] <;> omega

/-! ## Art. 69 — room dimensions (lengths in mm, areas in cm²) -/

structure Room where
  areaCm2 : Nat
  minDimMm : Nat
  circleMm : Nat      -- largest inscribed circle diameter
  lengthMm : Nat
  widthMm : Nat
  openingsBothFarWalls : Bool

/-- Source: DL 38382/1951 [anexo] art. 69 n.º 1 (vigor 1986-07-05). Dimension rule by area band; `dCircleMm` is the
band d) circle diameter (27 mm literally, "2,70 cm"; 2700 mm on the intended reading). -/
def roomOk (dCircleMm : Nat) (r : Room) : Bool :=
  if r.areaCm2 < 95000 then decide (2100 ≤ r.minDimMm)
  else if r.areaCm2 < 120000 then decide (2400 ≤ r.circleMm)
  else if r.areaCm2 < 150000 then decide (2700 ≤ r.circleMm)
  else (r.openingsBothFarWalls || decide (r.lengthMm ≤ 2 * r.widthMm)) && decide (dCircleMm ≤ r.circleMm)

def roomOkLiteral := roomOk 27
def roomOkIntended := roomOk 2700

/-- Effect of the slip of unit in art. 69 n.º 1 d) ("cm" for "m"), only to the letter: a 15 m² room
1,5 m wide with openings on both far walls passes, while a 9 m² room of the same width fails. In
metres the first fails too. -/
theorem room_literal_nonmonotone :
    roomOkLiteral ⟨150000, 1500, 1500, 10000, 1500, true⟩ = true ∧
    roomOkIntended ⟨150000, 1500, 1500, 10000, 1500, true⟩ = false ∧
    roomOkLiteral ⟨90000, 1500, 1500, 6000, 1500, true⟩ = false := by decide

/-- Source: DL 38382/1951 [anexo] art. 69 n.º 2 (vigor 1986-07-05). Two non-autonomous spaces: contact dimension
≥ 2/3 of the smaller dimension of the larger space, with a 2,10 m minimum. -/
def articulationOk (contactMm smallerDimOfLargerMm : Nat) : Bool :=
  decide (3 * contactMm ≥ 2 * smallerDimOfLargerMm) && decide (2100 ≤ contactMm)

/-- Source: DL 38382/1951 [anexo] art. 69 n.º 3 (vigor 1986-07-05). Kitchen dimension check: ≥ 1,70 m minimum
dimension, ≥ 1,10 m between opposite worktops (if any). -/
def kitchenDimOk (minDimMm : Nat) (worktopGapMm : Option Nat) : Bool :=
  decide (1700 ≤ minDimMm) && (match worktopGapMm with | none => true | some g => decide (1100 ≤ g))

/-- Alternative literal reading: n.º 3 excepts kitchens only from n.º 2, so a small kitchen still needs n.º 1 a). -/
def kitchenDimOkLiteral (areaCm2 minDimMm : Nat) (g : Option Nat) : Bool :=
  kitchenDimOk minDimMm g && (decide (95000 ≤ areaCm2) || decide (2100 ≤ minDimMm))

theorem kitchen_readings_differ :
    kitchenDimOk 1800 none = true ∧ kitchenDimOkLiteral 60000 1800 none = false := by decide

/-! ## Art. 71 — windows -/

/-- Source: DL 38382/1951 [anexo] art. 71 n.º 1, 3 (vigor 1975-12-01). Openings to the exterior (frestas onto
neighbouring land excluded) with total area ≥ 1/10 of the room, min 1,08 m² (rough). -/
def windowsOk (roomCm2 openingsCm2 frestasCm2 : Nat) : Bool :=
  let a := openingsCm2 - frestasCm2
  decide (roomCm2 ≤ 10 * a) && decide (10800 ≤ a)

/-- Source: DL 38382/1951 [anexo] art. 71 n.º 2 (vigor 1975-12-01). Glazed balcony counted as exterior: width
≤ 1,80 m; room openings ≥ 1/5 of room and ≥ 3 m²; glazing ≥ 1/3 of balcony area and ≥ 4,3 m²; opening part
≥ half the glazing. -/
def glazedBalconyOk (justified : Bool) (widthCm roomCm2 roomOpeningsCm2 balconyCm2 glazingCm2 ventCm2 : Nat) : Bool :=
  justified && decide (widthCm ≤ 180)
  && decide (roomCm2 ≤ 5 * roomOpeningsCm2) && decide (30000 ≤ roomOpeningsCm2)
  && decide (balconyCm2 ≤ 3 * glazingCm2) && decide (43000 ≤ glazingCm2)
  && decide (glazingCm2 ≤ 2 * ventCm2)

/-- Glazed balcony demands at least the n.º 1 window area for the room. -/
theorem balcony_stricter (j : Bool) (w r o b g v : Nat) (h : glazedBalconyOk j w r o b g v = true) :
    windowsOk r o 0 = true := by
  simp [glazedBalconyOk, windowsOk] at *; omega

/-! ## Art. 73 — window clearances -/

/-- Source: DL 38382/1951 [anexo] art. 73 (vigor 1900-01-01). Distance (per art. 75) from a window to the facing
wall ≥ half its height above the room floor, min 3 m; no obstacle closer than 2 m on either side of the window
axis, with 3 m guaranteed over that width. -/
def windowClearanceOk (distCm wallAboveFloorCm sideClearCm minDistOverWidthCm : Nat) : Bool :=
  decide (wallAboveFloorCm ≤ 2 * distCm) && decide (300 ≤ distCm)
  && decide (200 ≤ sideClearCm) && decide (300 ≤ minDistOverWidthCm)

/-! ## Arts. 76, 78 -/

/-- Source: DL 38382/1951 [anexo] art. 76 (vigor 1900-01-01). Impermeable strip ≥ 1 m along the building in yards
(or equally efficient arrangement). -/
def stripOk (stripCm : Nat) (impermeable equivalent : Bool) : Bool :=
  equivalent || (impermeable && decide (100 ≤ stripCm))

/-- Source: DL 38382/1951 [anexo] art. 78 (vigor 1900-01-01). Storage cellars: exclusively storage of tenants or of
the building's shops, ceiling ≥ 2,20 m, ventilated, damp-protected, no direct link to the dwellings. -/
def storageCellarOk (storageOnly ventilated dampProtected directLinkToDwellings : Bool) (ceilingCm : Nat) : Bool :=
  storageOnly && decide (220 ≤ ceilingCm) && ventilated && dampProtected && !directLinkToDwellings

end Law.Acts.DL_38382_1951.P013
