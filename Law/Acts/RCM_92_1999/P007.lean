import Law.Common

/-!
# RCM 92/1999 (Regulamento do Plano de Urbanização da Cidade de Viana do Castelo, PUC) — batch 007

## Articles formalized
Context `decreto`: 15, 16, 19, 23, 27, 28, 31, 35, 46, 53, 58, 91, 94, 97, 98, 119, 122, 204, 214.
Triaged: none.

## Modelling choices and readings
* Units: lengths and heights in cm, areas in m², volumes in m³, pipe diameters in mm (all `Nat`).
  Indices are compared by cross-multiplication: `ic ≤ 0,8` is `10 * pavements ≤ 8 * plot`.
* Judgement conditions ("devidamente justificadas", "estudo de enquadramento", "a Câmara assim o entenda") are
  `Bool` inputs, never decided.
* Art. 15 n.º 2: for buildings with a floor whose pé-direito exceeds 3 m, the volumetric index 2,4 m³/m² is read
  as *replacing* ("índice ... equivalente") the construction index 0,8. 0,8 × 3 m = 2,4 m, so the two coincide for
  a building whose every floor is 3 m high (`art15_iv_equivalent_at_3m`).
* Art. 19: setback ≥ max(height/2, 5 m) both to non-road boundaries (n.º 1) and to the road axis (n.º 2).
  The reservations to art. 18 and chapter IX (n.º 2) are not read here: `art19RoadOk` encodes only art. 19.
* Art. 23 n.º 2 ("outro tipo de soluções") is read as an exception to the 1,2 m projection cap of n.º 1 only;
  the 3 m clearance over the public road (n.º 3) has no exception.
* Art. 27 n.º 1: "não podendo ultrapassar 50 m2 ou 25 m2 por fogo no caso de edifícios multifamiliares" read as
  a cap of 50 m² for other buildings and 25 m² × number of fogos for multifamily buildings.
* Art. 97 n.º 1 / n.º 4: "um lugar ... por cada 100 m2" is read as rounding up (every started 100 m² needs a
  place). N.º 4 a) and b) both apply to housing; whether they add up or the larger governs is not said, so both
  readings are encoded (`publicHousingCumulative`, `publicHousingMax`) and shown to differ (`art97_readings_differ`).
* Art. 53 n.º 6 / 58 n.º 2: "se implante totalmente dentro de uma faixa de 50 m" = the farthest point of the
  building lies at most 50 m from the limit of the adjoining urban space.
* Art. 204: "antes de decorrido o prazo de 10 anos" — the start of the period is not stated (entry into force of
  the plan is an input); the deadline is the same calendar day 10 years later, revision strictly before it.
* Art. 91: the protection area is "nunca inferior a 50 m": the actual radius is a parameter, constrained ≥ 50 m.

## Findings
* Art. 122 n.º 4 (depends on the reading): a) protects the «colectores e condutas elevatórias com
  diâmetro igual ou inferior a 200 mm», and only b) names the interceptors: «colectores, condutas
  elevatórias e interceptores com diâmetro superior a 200 mm».
  - If the list of pipe types in each alínea is exhaustive (`art122HalfWidthCm`), an interceptor of
    200 mm or less has no non aedificandi zone (`art122_half_width_small_interceptor_none`), while
    art. 119 protects every water main of any diameter. N.º 2 defines the interceptors apart, and b)
    names them beside the collectors.
  - If «colectores» in a) is used in a broad sense that takes in the interceptor, which collects the
    effluents of the «redes de colectores» (n.º 2), the small interceptor has the 2 m per side of a)
    and the gap disappears. No definition encodes this reading.

## Notes (not findings)
* Art. 119 and art. 122 use the same widths (2 m / 3 m per side, threshold 200 mm) for every protected pipe
  (`art119_art122_agree`); the stated total widths equal twice the half-widths in art. 94, 119 and 122
  (`art94_widths_consistent`).
* Art. 46 n.º 2: once the footprint is at most 70 % of the lot (and justified), the volumetric index has no upper
  bound at all (`art46_unbounded_volume`). Art. 15 n.º 3 likewise lets the indices be exceeded without a ceiling.
* Art. 58 n.º 2: the index 0,2 binds below 1000 m² (single-family) / 1500 m² (two-family) plots; above that the
  200/300 m² caps decide (`art58_index_binds_below`).
* Art. 27: the multifamily cap exceeds the general 50 m² only from 3 fogos on (`art27_multifamily_cap_cliff`).
* Art. 94 n.º 3–6: the protection widths fall with the hierarchy (primary 25 m, secondary 15 m, tertiary 10 m per
  side) and lapse when the execution project (or, for EN 13, the ZIP 5/6 study) is approved (n.º 7).

## Left out
Art. 16 n.º 1 (list of areas to cede) and n.º 3 (sports equipment per Despacho Normativo 78/85: a parameter),
art. 23 n.º 4, art. 28 n.º 3 (preference), art. 53 n.º 4 and art. 58 n.º 3–5 (judgement: `Bool` inputs where
they condition a licence), art. 94 n.º 1, 7, art. 97 n.º 2, 3, 6, art. 98 n.º 3 a) and n.º 4 (qualitative
requirements), art. 119 n.º 1–2 and art. 122 n.º 1–3 (definitions, used only as the pipe kinds).
-/

namespace Law.Acts.RCM_92_1999.P007

/-! ## Art. 15 — urban indices (Capítulo III, category of art. 13) -/

/-- Source: RCM 92/1999 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Construction index ic ≤ 0,8. -/
def art15IcOk (pavements plot : Nat) : Bool := 10 * pavements ≤ 8 * plot

/-- Source: RCM 92/1999 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Volumetric index iv ≤ 2,4 m³/m². -/
def art15IvOk (volume plot : Nat) : Bool := 10 * volume ≤ 24 * plot

/-- Facts of a building relevant to art. 15. -/
structure Art15Case where
  pavements : Nat          -- total pavement area, m²
  volume : Nat             -- construction volume, m³
  plot : Nat               -- plot area, m²
  tallFloor : Bool         -- some floor has pé-direito > 3 m
  inHistoricCentre : Bool  -- n.º 3 a)
  justified : Bool         -- n.º 3 a) "devidamente justificadas"
  constrainedSite : Bool   -- n.º 3 b) location, pre-existing buildings, configuration
  framingStudy : Bool      -- n.º 3 b) / n.º 4 estudo de enquadramento
  singleFamilyHouse : Bool -- n.º 4

/-- Source: RCM 92/1999 [decreto] art. 15 n.º 1-4 (vigor 1900-01-01). Building admissible under the indices:
iv for tall-floor buildings, ic otherwise; exceptions of n.º 3 a) b); single-family house ≤ 100 m² (n.º 4). -/
def art15Ok (c : Art15Case) : Bool :=
  let indices := if c.tallFloor then art15IvOk c.volume c.plot else art15IcOk c.pavements c.plot
  indices
  || (c.inHistoricCentre && c.justified)
  || (c.constrainedSite && c.framingStudy)
  || (c.singleFamilyHouse && decide (c.pavements ≤ 100) && c.framingStudy)

/-- With every floor exactly 3 m high (volume = 3 × pavements), the volumetric index of n.º 2 is equivalent to
the construction index of n.º 1. -/
theorem art15_iv_equivalent_at_3m (p plot : Nat) :
    art15IvOk (3 * p) plot = art15IcOk p plot := by
  unfold art15IvOk art15IcOk
  by_cases h : 10 * p ≤ 8 * plot
  · have : 10 * (3 * p) ≤ 24 * plot := by omega
    simp [h, this]
  · have : ¬ 10 * (3 * p) ≤ 24 * plot := by omega
    simp [h, this]

/-- N.º 4: a 100 m² single-family house with a study is admissible on any plot, even one of 0 m². -/
theorem art15_house_any_plot (c : Art15Case) (h1 : c.singleFamilyHouse = true)
    (h2 : c.pavements ≤ 100) (h3 : c.framingStudy = true) : art15Ok c = true := by
  simp [art15Ok, h1, h2, h3]

/-! ## Art. 16 — cessions -/

/-- Source: RCM 92/1999 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Area ceded for leisure and collective
equipment ≥ 20 % of the total pavement area, whatever its use. -/
def art16MinCessionOk (ceded totalPavements : Nat) : Bool := 5 * ceded ≥ totalPavements

/-- Source: RCM 92/1999 [decreto] art. 16 n.º 2, 4 (vigor 1900-01-01). Cession duty met: either the 20 %
minimum, or substitution by a municipal fee / equivalent compensation in a justified case the Câmara accepts. -/
def art16Ok (ceded totalPavements : Nat) (justified camaraAgrees compensationPaid : Bool) : Bool :=
  art16MinCessionOk ceded totalPavements || (justified && camaraAgrees && compensationPaid)

/-! ## Art. 19 — setbacks -/

/-- Source: RCM 92/1999 [decreto] art. 19 n.º 1, 2 (vigor 1900-01-01). Minimum setback (cm): half the
building height, never less than 5 m. -/
def art19MinSetback (heightCm : Nat) : Nat := max (heightCm / 2) 500

/-- Source: RCM 92/1999 [decreto] art. 19 n.º 1, 3 (vigor 1900-01-01). Distance to a plot boundary not on the
public road; other setbacks (even zero) admitted if lawful and justified by a framing study. -/
def art19BoundaryOk (heightCm distCm : Nat) (lawful framingStudy : Bool) : Bool :=
  decide (art19MinSetback heightCm ≤ distCm) || (lawful && framingStudy)

/-- Source: RCM 92/1999 [decreto] art. 19 n.º 2, 3 (vigor 1900-01-01). Distance from the building to the axis
of an adjoining public road; n.º 3 exception as above. -/
def art19RoadOk (heightCm distAxisCm : Nat) (lawful framingStudy : Bool) : Bool :=
  decide (art19MinSetback heightCm ≤ distAxisCm) || (lawful && framingStudy)

/-- The 5 m floor binds exactly for buildings up to 10 m high (heights in cm). -/
theorem art19_floor_binds (h : Nat) : art19MinSetback h = 500 ↔ h < 1002 := by
  unfold art19MinSetback; omega

/-! ## Art. 23 — overhangs -/

/-- Source: RCM 92/1999 [decreto] art. 23 n.º 1, 2, 3 (vigor 1900-01-01). Overhang admissible: projection
≤ 1,2 m (unless another justified solution of quality); over the public road at least 3 m above it and
without interfering with its use. -/
def art23Ok (projectionCm : Nat) (overRoad : Bool) (clearanceCm : Nat) (noInterference
    justifiedOtherSolution : Bool) : Bool :=
  (decide (projectionCm ≤ 120) || justifiedOtherSolution)
  && (!overRoad || (decide (300 ≤ clearanceCm) && noInterference))

/-- Source: RCM 92/1999 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Overhang areas count for the
construction index. -/
def art23IndexArea (pavements overhangArea : Nat) : Nat := pavements + overhangArea

/-! ## Art. 27 — annexes -/

/-- Source: RCM 92/1999 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Absolute area cap (m²): 50 m², or 25 m²
per fogo for multifamily buildings. -/
def art27Cap (multifamily : Bool) (fogos : Nat) : Nat := if multifamily then 25 * fogos else 50

/-- Source: RCM 92/1999 [decreto] art. 27 n.º 1-3 (vigor 1900-01-01). Annexes admissible: ≤ 20 % of the lot,
within the cap, one storey, exterior height ≤ 3 m; otherwise only with a framing study and with the annex
area added to the pavements for the construction index. -/
def art27Ok (annexArea lot : Nat) (multifamily : Bool) (fogos storeys heightCm : Nat)
    (framingStudy addedToIndex : Bool) : Bool :=
  (decide (5 * annexArea ≤ lot) && decide (annexArea ≤ art27Cap multifamily fogos)
    && decide (storeys ≤ 1) && decide (heightCm ≤ 300))
  || (framingStudy && addedToIndex)

theorem art27_multifamily_cap_cliff (n : Nat) : art27Cap true n > art27Cap false n ↔ 3 ≤ n := by
  simp [art27Cap]; omega

/-! ## Art. 28 and 35 — yards -/

/-- Source: RCM 92/1999 [decreto] art. 28 n.º 1, 2 (vigor 1900-01-01). Occupied or sealed part of a yard
≤ two thirds of it, unless another solution is justified by a framing study. -/
def art28Ok (occupied yard : Nat) (framingStudy : Bool) : Bool :=
  decide (3 * occupied ≤ 2 * yard) || framingStudy

/-- Source: RCM 92/1999 [decreto] art. 35 (vigor 1900-01-01). Occupied or sealed yard areas ≤ 10 % of the
total area of the lot. -/
def art35Ok (occupied lot : Nat) : Bool := 10 * occupied ≤ lot

/-! ## Art. 31 and 46 — indices in other categories -/

/-- Source: RCM 92/1999 [decreto] art. 31 (vigor 1900-01-01). Zonas de enquadramento paisagístico:
construction index ic ≤ 0,2. -/
def art31Ok (pavements plot : Nat) : Bool := 5 * pavements ≤ plot

/-- Source: RCM 92/1999 [decreto] art. 46 n.º 1, 2 (vigor 1900-01-01). Volumetric index ≤ 2,4 m³/m², which may
be exceeded only if the footprint is ≤ 70 % of the lot and a framing study justifies it. -/
def art46Ok (volume footprint lot : Nat) (framingStudy : Bool) : Bool :=
  decide (10 * volume ≤ 24 * lot) || (decide (10 * footprint ≤ 7 * lot) && framingStudy)

theorem art46_unbounded_volume (footprint lot : Nat) (h : 10 * footprint ≤ 7 * lot) (v : Nat) :
    art46Ok v footprint lot true = true := by
  simp [art46Ok, h]

/-! ## Art. 53 — RAN -/

inductive RanArea | highValueOrUncommitted | other
  deriving DecidableEq, Repr

inductive Art53Work
  | traditionalRecovery (keepsVolumeFootprintFormMaterials : Bool)   -- n.º 2 a)
  | publicInfraOrEquipment (municipalInterest noAlternative : Bool)  -- n.º 2 b) / n.º 3 c)
  | farmBuilding                                                      -- n.º 3 a)
  | housing                                                           -- n.º 3 b)
  | privateEquipment (municipalInterest : Bool)                       -- n.º 3 c)
  | otherConstruction                                                 -- greenhouses, signs, walls, ...
  deriving DecidableEq, Repr

structure Art53Case where
  area : RanArea
  work : Art53Work
  nonAgriUseAuthorized : Bool  -- prior authorisation of non-agricultural use (n.º 2 b), n.º 3)
  framingStudy : Bool
  landscapeKept : Bool         -- n.º 4
  servicesGuaranteed : Bool    -- n.º 5: water, power, sewage, car access, at the applicant's cost
  storeys : Nat
  soilUse : Nat                -- área de inutilização do solo, m²
  parcel : Nat                 -- m²
  pavementsNoBasement : Nat    -- m²
  farthestFromUrbanCm : Nat    -- farthest point of the building from the urban-space limit

/-- Source: RCM 92/1999 [decreto] art. 53 n.º 6 (vigor 1900-01-01). Limits for housing in RAN: ≤ 2 storeys,
soil use ≤ 20 % of the parcel, pavements ≤ 200 m² (basements excluded), wholly within 50 m of the urban limit. -/
def art53HousingLimitsOk (c : Art53Case) : Bool :=
  decide (c.storeys ≤ 2) && decide (5 * c.soilUse ≤ c.parcel) && decide (c.pavementsNoBasement ≤ 200)
  && decide (c.farthestFromUrbanCm ≤ 5000)

/-- Source: RCM 92/1999 [decreto] art. 53 n.º 1, 2, 3, 4, 5, 6 (vigor 1900-01-01). Construction admissible in
RAN: non aedificandi high-value / uncommitted areas save the n.º 2 exceptions; elsewhere only the n.º 3
purposes after authorisation of non-agricultural use; always landscape (n.º 4) and services (n.º 5). -/
def art53Ok (c : Art53Case) : Bool :=
  let allowed :=
    match c.area, c.work with
    | .highValueOrUncommitted, .traditionalRecovery keep => keep
    | .highValueOrUncommitted, .publicInfraOrEquipment mi na =>
        mi && na && c.nonAgriUseAuthorized && c.framingStudy
    | .highValueOrUncommitted, _ => false
    | .other, .farmBuilding => c.nonAgriUseAuthorized
    | .other, .housing => c.nonAgriUseAuthorized && art53HousingLimitsOk c
    | .other, .publicInfraOrEquipment mi _ => c.nonAgriUseAuthorized && mi && c.framingStudy
    | .other, .privateEquipment mi => c.nonAgriUseAuthorized && mi && c.framingStudy
    | .other, _ => false
  allowed && c.landscapeKept && c.servicesGuaranteed

theorem art53_no_walls_in_high_value (c : Art53Case) (h1 : c.area = .highValueOrUncommitted)
    (h2 : c.work = .otherConstruction) : art53Ok c = false := by
  simp [art53Ok, h1, h2]

/-! ## Art. 58 — detached houses -/

/-- Source: RCM 92/1999 [decreto] art. 58 n.º 2 (vigor 1900-01-01). Pavement cap for houses (m², basements
excluded): 200 m² single-family, 300 m² two-family. -/
def art58PavementCap (twoFamily : Bool) : Nat := if twoFamily then 300 else 200

/-- Source: RCM 92/1999 [decreto] art. 58 n.º 1, 2, 5, 6 (vigor 1900-01-01). House admissible: framing study,
≤ 2 storeys, ic ≤ 0,2, within the pavement cap, wholly within 50 m of the urban limit, landscape kept, services
guaranteed. -/
def art58HouseOk (twoFamily : Bool) (storeys pavementsNoBasement plot farthestFromUrbanCm : Nat)
    (framingStudy landscapeKept servicesGuaranteed : Bool) : Bool :=
  framingStudy && decide (storeys ≤ 2) && decide (5 * pavementsNoBasement ≤ plot)
  && decide (pavementsNoBasement ≤ art58PavementCap twoFamily) && decide (farthestFromUrbanCm ≤ 5000)
  && landscapeKept && servicesGuaranteed

/-- The index binds (the cap is unreachable) exactly on plots below 5 × the cap: 1000 m² / 1500 m². -/
theorem art58_index_binds_below (tf : Bool) (plot : Nat) :
    art58HouseOk tf 2 (art58PavementCap tf) plot 0 true true true = true ↔
      5 * art58PavementCap tf ≤ plot := by
  cases tf <;> simp [art58HouseOk, art58PavementCap]

/-! ## Art. 91 — archaeological finds -/

/-- Source: RCM 92/1999 [decreto] art. 91 n.º 1 (vigor 1900-01-01). Minimum radius (cm) of the protection
area around a find, measured from its outer limit. -/
def art91MinRadiusCm : Nat := 5000

/-- Source: RCM 92/1999 [decreto] art. 91 n.º 1 (vigor 1900-01-01). A point at `distCm` from the outer limit
of the finds lies in the protection area of radius `radiusCm` (a valid radius is ≥ 50 m). -/
def art91Protected (radiusCm distCm : Nat) : Bool :=
  decide (art91MinRadiusCm ≤ radiusCm) && decide (distCm ≤ radiusCm)

/-- Source: RCM 92/1999 [decreto] art. 91 n.º 2 (vigor 1900-01-01). Undeclared movable finds are seized. -/
def art91Seizure (found declaredImmediately : Bool) : Bool := found && !declaredImmediately

theorem art91_within_50m_always (r d : Nat) (hr : 5000 ≤ r) (hd : d ≤ 5000) :
    art91Protected r d = true := by
  simp [art91Protected, art91MinRadiusCm]; omega

/-! ## Art. 94 — road corridors -/

inductive Road | ic1 | en13 | primary | secondary | tertiary
  deriving DecidableEq, Repr

/-- Source: RCM 92/1999 [decreto] art. 94 n.º 2-6 (vigor 1900-01-01). Half-width (cm, each side of the axis)
of the reserved corridor / protection area; `none` once the study (EN 13) or execution project (new roads) is
approved, the corridor then being defined by that project (n.º 7). -/
def art94HalfWidthCm (r : Road) (projectApproved : Bool) : Option Nat :=
  match r with
  | .ic1 => some 3500
  | .en13 => if projectApproved then none else some 2500
  | .primary => if projectApproved then none else some 2500
  | .secondary => if projectApproved then none else some 1500
  | .tertiary => if projectApproved then none else some 1000

/-- Source: RCM 92/1999 [decreto] art. 94 n.º 3-6 (vigor 1900-01-01). Total widths as stated (cm). -/
def art94StatedWidthCm : Road → Option Nat
  | .ic1 => none | .en13 => some 5000 | .primary => some 5000 | .secondary => some 3000
  | .tertiary => some 2000

/-- Source: RCM 92/1999 [decreto] art. 94 n.º 1, 2 (vigor 1900-01-01). A point is non aedificandi for IC 1
if within 35 m of the axis or within 15 m of the road zone. -/
def art94Ic1NonAedificandi (distAxisCm distRoadZoneCm : Nat) : Bool :=
  decide (distAxisCm ≤ 3500) || decide (distRoadZoneCm ≤ 1500)

theorem art94_widths_consistent :
    ∀ r ∈ [Road.en13, .primary, .secondary, .tertiary],
      (art94HalfWidthCm r false).map (2 * ·) = art94StatedWidthCm r := by decide

/-! ## Art. 97 — parking -/

def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-- Source: RCM 92/1999 [decreto] art. 97 n.º 1 (vigor 1900-01-01). Private places (12,5 m² each) in
basements: one per started 100 m² gross construction area, never fewer than one per fogo/unit. -/
def art97PrivatePlaces (grossArea units : Nat) : Nat := max (ceilDiv grossArea 100) units

/-- Source: RCM 92/1999 [decreto] art. 97 n.º 4 a), b) (vigor 1900-01-01). Reading A: housing public places
= one per fogo of ≤ 100 m² plus one per 100 m² of housing area (cumulative). -/
def publicHousingCumulative (smallFogos housingArea : Nat) : Nat :=
  smallFogos + ceilDiv housingArea 100

/-- Source: RCM 92/1999 [decreto] art. 97 n.º 4 a), b) (vigor 1900-01-01). Reading B: the larger of the two
counts governs. -/
def publicHousingMax (smallFogos housingArea : Nat) : Nat :=
  max smallFogos (ceilDiv housingArea 100)

/-- Source: RCM 92/1999 [decreto] art. 97 n.º 4 c) (vigor 1900-01-01). Public places for commerce/services:
one per started 50 m². -/
def art97PublicCommerce (commerceArea : Nat) : Nat := ceilDiv commerceArea 50

/-- Source: RCM 92/1999 [decreto] art. 97 n.º 5 (vigor 1900-01-01). Commerce/services ≥ 500 m² requires a
specific parking study (with own loading areas), never below the n.º 1 and 4 values. -/
def art97StudyRequired (commerceArea : Nat) : Bool := 500 ≤ commerceArea

theorem art97_readings_differ :
    publicHousingCumulative 4 400 = 8 ∧ publicHousingMax 4 400 = 4 := by decide

theorem art97_private_at_least_units (g u : Nat) : u ≤ art97PrivatePlaces g u := by
  unfold art97PrivatePlaces; omega

/-! ## Art. 98 — road network management -/

/-- Source: RCM 92/1999 [decreto] art. 98 n.º 1, 2 (vigor 1900-01-01). Access of warehouses, industries,
garages etc. with significant traffic impact: waiting zone, approved access project, own parking (and a traffic
study with the licence application). -/
def art98AccessOk (significantImpact trafficStudy waitingZone accessProjectApproved ownParking : Bool) : Bool :=
  !significantImpact || (trafficStudy && waitingZone && accessProjectApproved && ownParking)

/-- Source: RCM 92/1999 [decreto] art. 98 n.º 3 a), b), c) (vigor 1900-01-01). Fuel station: approved
project; on existing roads more than 50 m from junctions (on new roads the despacho n.º 5.2 distance, a
parameter); if on a pavement, free pavement width over 2 m. -/
def art98FuelStationOk (projectApproved existingRoad : Bool) (distJunctionCm newRoadMinCm : Nat)
    (onPavement : Bool) (freePavementCm : Nat) : Bool :=
  projectApproved
  && (if existingRoad then decide (5000 < distJunctionCm) else decide (newRoadMinCm ≤ distJunctionCm))
  && (!onPavement || decide (200 < freePavementCm))

/-! ## Art. 119 and 122 — water and sewer pipe corridors -/

/-- Source: RCM 92/1999 [decreto] art. 119 n.º 3, 4 (vigor 1900-01-01). Half-width (cm) of the non
aedificandi corridor of water mains (adutoras and distribuidoras): 3 m if diameter > 200 mm, else 2 m. -/
def art119HalfWidthCm (diamMm : Nat) : Nat := if 200 < diamMm then 300 else 200

inductive SewerPipe | collector | risingMain | interceptor
  deriving DecidableEq, Repr

/-- Source: RCM 92/1999 [decreto] art. 122 n.º 4 a), b) (vigor 1900-01-01). Half-width (cm) of the non
aedificandi zone: a) collectors and rising mains ≤ 200 mm: 2 m; b) collectors, rising mains and interceptors
> 200 mm: 3 m. Interceptors ≤ 200 mm are in neither list. -/
def art122HalfWidthCm (p : SewerPipe) (diamMm : Nat) : Option Nat :=
  if 200 < diamMm then some 300
  else match p with
    | .interceptor => none
    | _ => some 200

/-- Finding that depends on the reading: if the lists of pipe types of art. 122 n.º 4 are
exhaustive, an interceptor of 200 mm or less has no non aedificandi zone. If «colectores» in a)
takes in the interceptor, it has the 2 m per side of a). -/
theorem art122_half_width_small_interceptor_none (d : Nat) (h : d ≤ 200) :
    art122HalfWidthCm .interceptor d = none := by
  simp [art122HalfWidthCm]; omega

theorem art119_art122_agree (p : SewerPipe) (d : Nat) (hp : p ≠ .interceptor ∨ 200 < d) :
    art122HalfWidthCm p d = some (art119HalfWidthCm d) := by
  unfold art122HalfWidthCm art119HalfWidthCm
  by_cases h : 200 < d
  · simp [h]
  · cases p <;> simp [h] at hp ⊢

/-! ## Art. 204 — revision -/

/-- Source: RCM 92/1999 [decreto] art. 204 (vigor 1900-01-01). End of the 10-year period from the start date
(same calendar day; a 29 February start is moved to 28 February in a non-leap year). -/
def art204Deadline (start : Law.Date) : Law.Date :=
  let y := start.y + 10
  ⟨y, start.m, min start.d (Law.Date.daysInMonth y start.m)⟩

/-- Source: RCM 92/1999 [decreto] art. 204 (vigor 1900-01-01). Revision in time: strictly before the 10 years
elapse. -/
def art204RevisionInTime (start revision : Law.Date) : Bool := decide (revision < art204Deadline start)

/-! ## Art. 214 — basements -/

/-- Source: RCM 92/1999 [decreto] art. 214 (vigor 1900-01-01). A floor is a cave if below the reference
threshold level and at least 60 % of its built volume is buried. -/
def art214IsCave (belowThreshold : Bool) (buriedVolume totalVolume : Nat) : Bool :=
  belowThreshold && decide (60 * totalVolume ≤ 100 * buriedVolume)

end Law.Acts.RCM_92_1999.P007
