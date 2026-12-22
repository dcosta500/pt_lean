import Law.Common

/-!
# RCM 103/2005 (Regulamento do POOC Vilamoura–Vila Real de Santo António) — batch 014

## Articles formalized
Context `decreto`: 58, 70, 71, 72, 73, 75, 76, 84, 91, 92, 98.
Triaged: none.

## Modelling choices and readings
* Units: lengths in centimetres, areas in cm² (9 m² = 90 000), times of day in minutes since 0 h, percentages
  by cross-multiplication (exact, no rounding).
* Art. 58: each activity is a constructor carrying the facts its item depends on; matters of judgment ("passíveis
  de constituir perigo", licensing, demarcated areas) are `Bool` inputs. Only the art. 58 list is encoded; arts. 11,
  22 and 23 n.º 4, which art. 58 adds to, are not. B): "entre as 0 horas e o nascer do Sol" is `t < sunrise`;
  o): "entre o nascer e o pôr-do-sol" is `sunrise ≤ t < sunset` (endpoint choices are readings). M): "a menos de
  100 m" is strict (`dist < 10000` cm).
* Art. 70 n.º 5 "50 % da área licenciada" is read as the licensed area of the arrecadação; with n.º 2 a) the
  commercial share is then below 4,5 m² (`art70_commercial_share_below_half_max`).
* Art. 71 n.º 3 b) caps an *area* of sand by 10 % of a *frontage* (a length). Read as: the frontage length taken
  by equipment parking is at most 10 % of the unit's beach front.
* Art. 72 n.º 5 table is "ver documento original": the base maximum area per type of apoio is a parameter
  (`baseMaxArea`); n.º 7 (+10 m² when apoio balnear and apoio de praia are associated) is encoded on top of it.
* Art. 72 n.º 1, 98: the POOC entry-into-force date is an input. Deadlines are anniversaries (same month and day,
  year + k), inclusive (reading; a 29 February start is not treated specially).
* Art. 73: a building is a record of its features; `art73Compliant` checks n.º 1, 2, 4, 5 (n.º 3 lists of materials
  and n.º 6 supply routes are not decidable from the text and are left out).
* Art. 75 n.º 6: the access point splits the unit's extent into two sides, each ≤ 250 m, total ≤ 500 m.
* Art. 84 n.º 4 b): "descendentes até ao segundo grau" = degree 1 or 2 in the direct line; "há mais de 10 anos"
  strict.
* Art. 92 n.º 1: renewal term 10 years when the required changes are done within 1 year, 7 years when within 2;
  n.º 2 revocation when the works are not done in time; n.º 3 definitive licence when no change is needed (the text
  gives no term for it, so none is modelled).

## Findings
* Art. 58 f) (depends on the reading) bans «Estacionamento de veículos fora dos limites dos parques
  de estacionamento e das áreas expressamente demarcadas para esse fim» and writes no exception,
  while art. 11 s) bans the same parking «com excepção de veículos de emergência e segurança».
  Art. 58 applies «Para além do disposto nos artigos 11.º e 22.º».
  - If f) is a further ban that stands alone, an emergency vehicle that parks outside the demarcated
    areas in this subcategory is banned (`art58_alone_bans_emergency_parking`), although m) excepts
    the emergency craft on the water (`art58_emergency_craft_exempt`).
  - If the exception of art. 11 s) goes on applying to the parking of f), the emergency vehicle may
    park there and the defect disappears. No definition encodes this reading.

## Notes (not findings)
* Art. 84 n.º 4 b) covers only descendants of fishermen, not a resident fisherman himself
  (`art84_fisherman_himself_excluded`); he may still be covered by the realojamento actions of n.º 3.
* Art. 70 n.º 4 lets an apoio balnear sell packaged food only while the unit has no licensed apoio de praia; this
  matches the art. 72 n.º 8 range for apoios mínimos (`art70_commerce_lapses`).
* Art. 75 n.º 6: an extent of exactly 500 m forces the access point to the midpoint (`art75_full_length_centred`).
* Art. 92: a longer adaptation period gives a shorter term (`art92_faster_adaptation_longer_term`).
* Art. 75 n.º 6: the 500 m total cap is implied by the two 250 m caps (`art75_total_cap_redundant`).

## Left out
Art. 70 n.º 1, 3; art. 71 n.º 1, 4, 5; art. 72 n.º 2, 4, 6, 9 (procedure / plan-dependent); art. 75 n.º 1, 3–5;
art. 76 n.º 5, 6; art. 84 n.º 1, 2 (objectives); art. 91 n.º 1, 2, 4, 5 beyond the ordering of steps.
-/

namespace Law.Acts.RCM_103_2005.P014

open Law

/-! ## Art. 58 — prohibited activities -/

/-- An activity in the art. 58 subcategory, with the facts its item turns on. -/
inductive Activity where
  | leisureOverflight (inAuthorisedChannel : Bool)
  | motorhomeStay (inParking : Bool) (minuteOfDay sunrise : Nat)
  | ballGame (inConcession : Bool) (inDesignatedArea : Bool) (bathingSeason : Bool)
  | noise (inherentToEventInProperVenueWithinLimits : Bool)
  | litterOutsideBins
  | vehicleParking (inParkOrDemarcated : Bool) (emergency : Bool)
  | parkingOtherUse (licensed : Bool)
  | streetVending (licensed : Bool)
  | advertising (licensed : Bool) (inDemarcatedArea : Bool)
  | commercialHarvest (inStipulatedPlaceAndSeason : Bool)
  | recreationalCraft (inChannelOrDemarcated : Bool)
  | nauticalInBathingArea (bathingSeason : Bool) (distCm : Nat) (inChannel : Bool) (emergencyOrService : Bool)
  | dangerousBoardSport (inBathingUnit : Bool) (dangerToBathers : Bool)
  | recreationalFishing (bathingBeach : Bool) (bathingSeason : Bool) (minuteOfDay sunrise sunset : Nat)
  | biocideCleaning (nearSand : Bool)
  | mechanisedCleaning (beachType : Nat) (inRiaFormosaPark : Bool)
  | maritimeEdict (listedInApprovedEdict : Bool)

open Activity in
/-- Source: RCM 103/2005 [decreto] art. 58 (vigor 2016-10-24). Whether the activity is banned by items a) to r). -/
def art58Banned : Activity → Bool
  | leisureOverflight ch => !ch
  | motorhomeStay p t sr => p && decide (t < sr)
  | ballGame conc des season => conc && season && !des
  | noise ok => !ok
  | litterOutsideBins => true
  | vehicleParking ok _ => !ok
  | parkingOtherUse lic => !lic
  | streetVending lic => !lic
  | advertising lic dem => !lic && !dem
  | commercialHarvest ok => !ok
  | recreationalCraft ok => !ok
  | nauticalInBathingArea season d ch em => season && decide (d < 10000) && !ch && !em
  | dangerousBoardSport u dg => u && dg
  | recreationalFishing b season t sr ss => b && season && decide (sr ≤ t) && decide (t < ss)
  | biocideCleaning near => near
  | mechanisedCleaning ty prf => prf && (ty == 4 || ty == 5)
  | maritimeEdict l => l

/-- Finding that depends on the reading: if art. 58 f) stands alone, it also bans the parking of an
emergency vehicle, because it writes no exception (unlike art. 11 s) and art. 58 m)). If the
exception of art. 11 s) goes on applying, that parking is not banned. -/
theorem art58_alone_bans_emergency_parking :
    art58Banned (.vehicleParking false true) = true := rfl

theorem art58_emergency_craft_exempt (season ch : Bool) (d : Nat) :
    art58Banned (.nauticalInBathingArea season d ch true) = false := by
  simp [art58Banned]

/-- Item m) stops exactly at 100 m. -/
theorem art58_m_boundary :
    art58Banned (.nauticalInBathingArea true 9999 false false) = true ∧
    art58Banned (.nauticalInBathingArea true 10000 false false) = false := by decide

/-- Item i) needs both conditions to fail: licensed advertising, or advertising in a demarcated area, is not
    caught (the text joins them with "e"). -/
theorem art58_advertising_needs_both (lic dem : Bool) :
    art58Banned (.advertising lic dem) = true ↔ lic = false ∧ dem = false := by
  cases lic <;> cases dem <;> decide

/-! ## Art. 70 — apoios balneares -/

/-- Source: RCM 103/2005 [decreto] art. 70 n.º 2 a) (vigor 2016-10-24). Maximum storage area, 9 m² (cm²). -/
def art70StorageMax : Nat := 90000

/-- Source: RCM 103/2005 [decreto] art. 70 n.º 2 c) (vigor 2016-10-24). Minimum walkway width, 1,2 m (cm). -/
def art70WalkwayMin : Nat := 120

/-- Source: RCM 103/2005 [decreto] art. 70 n.º 2 (vigor 2016-10-24). Parameters a), c), d): storage area within the
    cap, every walkway of the beach at least 1,2 m wide and all of the same width. -/
def art70Compliant (storageArea : Nat) (walkwayWidths : List Nat) : Bool :=
  decide (storageArea ≤ art70StorageMax) &&
  walkwayWidths.all (fun w => decide (art70WalkwayMin ≤ w)) &&
  (match walkwayWidths with
   | [] => true
   | w :: ws => ws.all (· == w))

/-- Source: RCM 103/2005 [decreto] art. 70 n.º 4 (vigor 2016-10-24). The apoio balnear may sell packaged food
    not prepared or handled on site only while no apoio de praia is licensed for its bathing unit. -/
def art70MaySellPackagedFood (licensedApoioDePraiaInUnit : Bool) : Bool := !licensedApoioDePraiaInUnit

/-- Source: RCM 103/2005 [decreto] art. 70 n.º 5 (vigor 2016-10-24). Commercial use of the storage is allowed only
    when n.º 4 allows commerce, and on an area always below 50 % of the licensed area. -/
def art70CommercialStorageOk (licensedApoioDePraiaInUnit : Bool) (licensedArea commercialArea : Nat) : Bool :=
  art70MaySellPackagedFood licensedApoioDePraiaInUnit && decide (commercialArea * 2 < licensedArea)

theorem art70_commerce_lapses (a c : Nat) : art70CommercialStorageOk true a c = false := rfl

/-- With n.º 2 a), the commercial part of the storage is under 4,5 m². -/
theorem art70_commercial_share_below_half_max (lic : Bool) (a c : Nat) (ha : a ≤ art70StorageMax)
    (h : art70CommercialStorageOk lic a c = true) : c * 2 < 90000 := by
  simp [art70CommercialStorageOk, art70StorageMax] at *
  omega

/-! ## Art. 71 — apoios recreativos -/

/-- Source: RCM 103/2005 [decreto] art. 71 n.º 2, 3 (vigor 2016-10-24). Seasonal, at an end of the bathing unit,
    storage ≤ 15 m², equipment parking front ≤ 10 % of the unit's beach front (reading for b)). -/
def art71Compliant (seasonal atUnitEnd : Bool) (storageArea parkingFront unitFront : Nat) : Bool :=
  seasonal && atUnitEnd && decide (storageArea ≤ 150000) && decide (parkingFront * 100 ≤ unitFront * 10)

/-- The recreational storage cap (15 m²) is larger than the bathing one (9 m²). -/
theorem art71_storage_exceeds_art70 (a : Nat) (h : art70Compliant a [] = true) :
    art71Compliant true true a 0 0 = true := by
  simp [art70Compliant, art71Compliant, art70StorageMax] at *
  omega

/-! ## Art. 72 — apoios and equipamentos -/

/-- Anniversary date `k` years after `d`. -/
def yearsAfter (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-- Source: RCM 103/2005 [decreto] art. 72 n.º 1 (vigor 2016-10-24). Demolitions are on time when done within one
    year of the POOC's entry into force. -/
def art72DemolitionOnTime (poocInForce done : Date) : Bool := decide (done ≤ yearsAfter poocInForce 1)

inductive ApoioType | minimo | simples | completo
  deriving DecidableEq, Repr

/-- Source: RCM 103/2005 [decreto] art. 72 n.º 7 (vigor 2016-10-24). Maximum area (cm²) of an apoio de praia: the
    n.º 5 table value (parameter, table missing from the DB), plus 10 m² when associated with an apoio balnear;
    n.º 6 lets the plan fiche impose a lower cap. -/
def art72MaxArea (baseMaxArea : ApoioType → Nat) (fichaCap : Option Nat) (t : ApoioType)
    (associatedWithBalnear : Bool) : Nat :=
  let m := baseMaxArea t + (if associatedWithBalnear then 100000 else 0)
  match fichaCap with
  | some c => min c m
  | none => m

/-- Kinds of trade an apoio de praia may carry on. -/
inductive Trade | packagedNoCooking | drinksWithPreparedFood
  deriving DecidableEq, Repr

/-- Source: RCM 103/2005 [decreto] art. 72 n.º 8, 9 (vigor 2016-10-24). Mínimo: only packaged food not cooked on
    site; simples and completo: also the drinks establishment with prepared food. -/
def art72TradeAllowed : ApoioType → Trade → Bool
  | .minimo, .packagedNoCooking => true
  | .minimo, .drinksWithPreparedFood => false
  | _, _ => true

/-! ## Art. 73 — construction -/

structure Building where
  isNew : Bool
  remodelled : Bool
  hasBasement : Bool
  usableFloors : Nat
  /-- ceiling height in cm, excluding retractable shading and its supports -/
  ceilingCm : Nat
  inDuneSystem : Bool
  light : Bool
  /-- clearance above mean ground level on piles, cm (0 if not raised) -/
  raisedCm : Nat
  /-- apoio balnear, apoio recreativo or apoio mínimo -/
  smallApoio : Bool
  onSand : Bool
  seasonalRemovable : Bool

/-- Source: RCM 103/2005 [decreto] art. 73 n.º 1, 2, 4, 5 (vigor 2016-10-24). No basement in new or remodelled
    buildings; new ones one usable floor and ceiling ≤ 3 m; in dunes, light construction raised ≥ 0,5 m;
    apoio balnear / recreativo / mínimo on the sand, seasonal, removable and light. -/
def art73Compliant (b : Building) : Bool :=
  !((b.isNew || b.remodelled) && b.hasBasement) &&
  (!b.isNew || (decide (b.usableFloors ≤ 1) && decide (b.ceilingCm ≤ 300))) &&
  (!b.inDuneSystem || (b.light && decide (50 ≤ b.raisedCm))) &&
  (!b.smallApoio || (b.onSand && b.seasonalRemovable && b.light))

/-- A mixed (non-light) construction is never compliant in a dune system. -/
theorem art73_no_mixed_in_dunes (b : Building) (hd : b.inDuneSystem = true) (hl : b.light = false) :
    art73Compliant b = false := by
  simp [art73Compliant, hd, hl]

/-! ## Art. 75 — bathing units -/

/-- Source: RCM 103/2005 [decreto] art. 75 n.º 2 (vigor 2016-10-24). Each unit holds at least 350 users, unless the
    whole beach holds fewer, in which case the beach is a single unit. -/
def art75UnitsOk (beachCapacity : Nat) (units : List Nat) : Bool :=
  if beachCapacity < 350 then units.length == 1
  else units.all (fun u => decide (350 ≤ u))

/-- Source: RCM 103/2005 [decreto] art. 75 n.º 6 (vigor 2016-10-24). Extent along the sea front ≤ 500 m, each side
    of the access point ≤ 250 m (cm). -/
def art75ExtentOk (leftCm rightCm : Nat) : Bool :=
  decide (leftCm + rightCm ≤ 50000) && decide (leftCm ≤ 25000) && decide (rightCm ≤ 25000)

/-- The 500 m cap is implied by the two 250 m caps. -/
theorem art75_total_cap_redundant (l r : Nat) (hl : l ≤ 25000) (hr : r ≤ 25000) :
    art75ExtentOk l r = true := by
  simp [art75ExtentOk]; omega

theorem art75_full_length_centred (l r : Nat) (h : art75ExtentOk l r = true) (hf : l + r = 50000) :
    l = 25000 ∧ r = 25000 := by
  simp [art75ExtentOk] at h; omega

/-! ## Art. 76 — zoning of the unit -/

/-- Source: RCM 103/2005 [decreto] art. 76 n.º 1, 4 (vigor 2016-10-24). Awnings/huts ≤ 30 % of the unit's sand and
    ≤ 50 % of its sea front; parasol area ≥ awning area. -/
def art76Ok (sandArea seaFront awningArea awningFront parasolArea : Nat) : Bool :=
  decide (awningArea * 100 ≤ sandArea * 30) && decide (awningFront * 100 ≤ seaFront * 50) &&
  decide (awningArea ≤ parasolArea)

/-- Awnings plus the minimum parasol area take at most 60 % of the sand. -/
theorem art76_min_shading_within_60pct (s f a af : Nat) (h : art76Ok s f a af a = true) :
    (a + a) * 100 ≤ s * 60 := by
  simp [art76Ok] at h; omega

/-! ## Art. 84 — Núcleo da Culatra -/

/-- Source: RCM 103/2005 [decreto] art. 84 n.º 3, 4 (vigor 1900-01-01). New construction or extension: allowed for
    rehousing actions; otherwise only after the rehousing areas are approved and all four n.º 4 conditions hold. -/
def art84BuildAllowed (rehousing rehousingAreasApproved inAlignment : Bool) (descentDegree : Nat)
    (ancestorFishermanResidentYears : Nat) (fishingActivity ownPermanentHome : Bool) : Bool :=
  rehousing ||
  (rehousingAreasApproved && inAlignment &&
    decide (1 ≤ descentDegree ∧ descentDegree ≤ 2) && decide (10 < ancestorFishermanResidentYears) &&
    fishingActivity && ownPermanentHome)

theorem art84_fisherman_himself_excluded (y : Nat) :
    art84BuildAllowed false true true 0 y true true = false := by
  simp [art84BuildAllowed]

theorem art84_ten_years_not_enough :
    art84BuildAllowed false true true 1 10 true true = false ∧
    art84BuildAllowed false true true 1 11 true true = true := by decide

/-! ## Art. 91 — licensing of apoios de praia -/

/-- Steps of the art. 91 renewal procedure. -/
inductive Step | documentsPresented | projectsRequested | projectsApproved | provisionalLicence | definitiveLicence
  deriving DecidableEq, Repr

def Step.rank : Step → Nat
  | .documentsPresented => 0 | .projectsRequested => 1 | .projectsApproved => 2
  | .provisionalLicence => 3 | .definitiveLicence => 4

/-- Source: RCM 103/2005 [decreto] art. 91 n.º 1-4 (vigor 1900-01-01). The steps must occur in order (documents,
    projects requested, projects approved, provisional licence, definitive licence). -/
def art91Ordered : List Step → Bool
  | a :: b :: rest => decide (a.rank < b.rank) && art91Ordered (b :: rest)
  | _ => true

/-- Source: RCM 103/2005 [decreto] art. 91 n.º 3 (vigor 1900-01-01). The works period set in the provisional
    licence may not exceed two years (in months). -/
def art91WorksPeriodOk (months : Nat) : Bool := decide (months ≤ 24)

/-! ## Art. 92 — fishing supports, nurseries, yards -/

/-- Source: RCM 103/2005 [decreto] art. 92 n.º 1-3 (vigor 1900-01-01). Renewal term in years: no change needed →
    definitive licence (`none` term in the text); changes done within 1 year → 10; within 2 years → 7; otherwise
    revoked (n.º 2). Result: `some (some k)` = term k, `some none` = definitive with no term stated,
    `none` = revoked. -/
def art92Term (changesNeeded : Bool) (yearsToComplete : Nat) (completed : Bool) : Option (Option Nat) :=
  if !changesNeeded then some none
  else if !completed then none
  else if yearsToComplete ≤ 1 then some (some 10)
  else if yearsToComplete ≤ 2 then some (some 7)
  else none

/-- A shorter adaptation never gives a shorter term (monotone, 10 vs 7 years). -/
theorem art92_faster_adaptation_longer_term (y₁ y₂ k₁ k₂ : Nat) (hy : y₁ ≤ y₂)
    (h₁ : art92Term true y₁ true = some (some k₁)) (h₂ : art92Term true y₂ true = some (some k₂)) :
    k₂ ≤ k₁ := by
  simp only [art92Term] at h₁ h₂
  by_cases a : y₁ ≤ 1 <;> by_cases b : y₁ ≤ 2 <;> by_cases c : y₂ ≤ 1 <;> by_cases d : y₂ ≤ 2 <;>
    simp [a, b, c, d] at h₁ h₂ <;> omega

theorem art92_late_is_revoked (y : Nat) (h : 2 < y) : art92Term true y true = none := by
  have h1 : ¬ y ≤ 1 := by omega
  have h2 : ¬ y ≤ 2 := by omega
  simp [art92Term, h1, h2]

/-! ## Art. 98 — revision -/

/-- Source: RCM 103/2005 [decreto] art. 98 (vigor 1900-01-01). The POOC must be revised within 10 years of its
    entry into force. -/
def art98RevisionOnTime (poocInForce revised : Date) : Bool := decide (revised ≤ yearsAfter poocInForce 10)

/-- The demolition deadline (art. 72 n.º 1) always falls before the revision deadline (art. 98). -/
theorem art72_before_art98 (d : Date) : yearsAfter d 1 < yearsAfter d 10 := by
  show (yearsAfter d 1).key < (yearsAfter d 10).key
  simp [yearsAfter, Date.key]

end Law.Acts.RCM_103_2005.P014
