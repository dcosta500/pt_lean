import Law.Common

/-!
# Decreto 44220/1962 (cemetery construction rules), part 7

The DB labels most articles of this act `º` or `.º` (the article number is lost in the label); the real
article number is taken from the DB path ("Ato > II) > Artigo 8.º") and given in brackets in each docstring.

## Articles formalized
* [Artigo 2.º] (label `º`): site selection factors: soil (f), excavability to 2 m (h), 10 m buffer (§ 1.º).
* [Artigo 3.º] (label `º`): mandatory contents of the vistoria auto, excavation conditions down to 2 m.
* [Artigo 6.º] (label `º`): project pieces and minimum drawing scales, large-centre relaxations, extra pieces when
  State co-financing (comparticipação) is requested.
* [Artigo 8.º] (label `º`): burial-zone area (population at year a+50, average mortality, 2 m² per grave, 5-year
  inhumation), the census projection formula of § 1.º, grave intervals (0,40 m) and access (0,60 m) of § 3.º.
* [Artigo 10.º] (label `.º`): roads 30 % to 50 % of the grave and jazigo area.
* [Artigo 11.º] (label `.º`): green zones generally at most 30 % of that area.
* 13: talhões of at most 90 bodies (300 graves in large urban centres), terraces when slope above 5 %.
* [Artigo 17.º] (label `.º`): main gate at least 2,50 m wide.
* [Artigo 18.º] (label `.º`): two main roads at least 3 m, other roads at least 2 m, inner perimeter road 1 m.
* [Artigo 23.º] (label `.º`): no opening of a grave within 5 years of burial, except judicial order or the
  perpetual-grave exception (lead/zinc coffin below the art. 12 depth).
* 24: reopening after 5 years, disposal of bones, successive 5-year periods until the body is consumed.

## Modelling choices and readings
* Lengths in centimetres, areas in m², drawing scales as the denominator of 1/x ("escala não inferior a 1/1000"
  means denominator ≤ 1000). Percentages of art. 10 and 11 are checked by cross-multiplication (no rounding).
* Judgment facts ("suficiente", "excessivamente afastados", "dimensões suficientes", "casos" of "grandes centros
  populacionais") are `Bool` inputs. Art. 2 lists "factores" to be taken into account: a)-e), g) are judgment
  inputs; f), h) and § 1.º are encoded as conditions.
* Art. 8 § 1.º: the DB rendering of the formula is garbled
  («P(índice 2)(1 + (P(índice 2) - P(índice 1)/P(índice 1)) (a + 50)/n»). It is read as linear extrapolation of the
  intercensal growth, `P₂ · (1 + (P₂ − P₁)/P₁ · (a+50)/n)`, rounded up ("arredondado por excesso"). An original
  exponent `(a+50)/n` (geometric growth) may have been lost in the DB text; that reading is not encoded.
  The formula is optional ("Pode adoptar-se"); any "processo devidamente justificado" is allowed.
* Art. 8: "mortalidade média" is read as an annual death rate (milli-percent, 1 % = 1000) applied to the projected
  population; the number of graves is rounded up (rounding not stated). The expedite computation is
  `graves × 2 m²` with graves = annual deaths × 5 years. Perpetual graves (§ 2.º) come from local data: a parameter.
* Art. 13: the base rule counts "corpos" (90), § 1.º counts "sepulturas" (300); both are read as the talhão
  capacity in graves.
* Art. 12 depths (1,15 m adult, 1 m child), needed by art. 23 § único and 24, are defined locally with their source.
  "abaixo da profundidade fixada" is read as strictly deeper.
* Art. 23 § único speaks of "abertura de sepultura perpétua para mais um enterramento"; the exception is
  modelled only for that purpose.

## Notes (not findings)
* Art. 6 § único e) relaxes the expropriation plan scale for "grandes cemitérios", while d) and e) of the main text
  use "cemitérios de grandes centros populacionais": two different triggers, kept as two flags.
* Art. 24 § único: "verificas" is a typo for "verifique"; harmless.
* Art. 24 places bones below the art. 12 depth (> 1,15 m) and art. 2 h) asks for ground excavable to 2 m:
  `bone_depth_room` shows the window is non-empty.

## Findings
None.

## Left out
The comparison with neighbouring terrains (art. 3) is only a required item; § 2.º of art. 2 (water sources) defers
to unstated "condicionamentos aconselhados"; the layout of art. 8 § 2.º perpetual areas is a parameter.
-/

namespace Law.Acts.Decreto_44220_1962.P007

/-! ## Artigo 2.º: choice of the terrain -/

/-- Subsoil types named in art. 2 f). -/
inductive Soil
  | calcareoSiliciosa | calcareoArgilosa | silicoArgilosa | silicoCalcarea   -- "convindo"
  | humosa | calcarea | fortementeArgilosa                                    -- "devendo rejeitar-se"
  | other
  deriving DecidableEq, Repr

/-- Source: Decreto 44220/1962 [corpo] art. º (Artigo 2.º f)) (vigor 1900-01-01). The soils to reject unless corrected. -/
def Soil.rejected : Soil → Bool
  | .humosa | .calcarea | .fortementeArgilosa => true
  | _ => false

/-- Facts about a candidate terrain. `obstacleDepthCm` is the depth of the first rock, rock block or water
(none = not found). -/
structure Terrain where
  areaSufficient : Bool          -- a)
  regularShape : Bool            -- b) (preference only)
  notTooFar : Bool               -- c)
  easyAccess : Bool              -- d)
  flatOrGentle : Bool            -- e)
  permeableInBurialArea : Bool   -- f)
  soil : Soil                    -- f)
  correctedWithSandEtc : Bool    -- f) "salvo se forem corrigidos com areia, produtos calcáreos ou outros"
  drainable : Bool               -- g) natural drainage or simple artificial drainage
  obstacleDepthCm : Option Nat   -- h)

/-- Source: Decreto 44220/1962 [corpo] art. º (Artigo 2.º h)) (vigor 1900-01-01). Excavable, without rock, blocks or water, to 2 m. -/
def excavableDepthCm : Nat := 200

/-- Source: Decreto 44220/1962 [corpo] art. º (Artigo 2.º a)-h)) (vigor 1900-01-01). The terrain meets the selection factors; b) is a
preference only and does not decide. -/
def terrainSuitable (t : Terrain) : Bool :=
  t.areaSufficient && t.notTooFar && t.easyAccess && t.flatOrGentle &&
  t.permeableInBurialArea && (!t.soil.rejected || t.correctedWithSandEtc) &&
  t.drainable &&
  (match t.obstacleDepthCm with
   | none => true
   | some d => decide (excavableDepthCm ≤ d))

/-- Source: Decreto 44220/1962 [corpo] art. º (Artigo 2.º § 1.º) (vigor 1900-01-01). Separation strip (cm) between the cemetery and
nearby buildings: 10 m only when there are buildings nearby AND construction gives rise to complaints; the strip
may still be used for any purpose. -/
def bufferCm (buildingsNearby complaints : Bool) : Nat :=
  if buildingsNearby && complaints then 1000 else 0

/-- Regular shape (b) never decides suitability. -/
theorem regular_shape_irrelevant (t : Terrain) (b : Bool) :
    terrainSuitable { t with regularShape := b } = terrainSuitable t := rfl

/-- A rejected soil is acceptable once corrected. -/
theorem corrected_soil_ok (t : Terrain) (h : t.correctedWithSandEtc = true) :
    terrainSuitable t = terrainSuitable { t with soil := .other } := by
  simp [terrainSuitable, h, Soil.rejected]

/-! ## Artigo 3.º: the vistoria auto -/

/-- What the auto records. `excavationSurveyedToCm` is the depth to which digging conditions were recorded. -/
structure Auto where
  geography : Bool
  dimensions : Bool
  boundaries : Bool
  accesses : Bool
  natureComposition : Bool
  topography : Bool
  drainage : Bool
  excavationSurveyedToCm : Nat
  comparisonWithNearbyTerrains : Bool

/-- Source: Decreto 44220/1962 [corpo] art. º (Artigo 3.º) (vigor 1900-01-01). The auto contains every mandatory item ("obrigatòriamente"),
including the excavation conditions down to 2 m and the comparison with other nearby terrains. -/
def autoComplete (a : Auto) : Bool :=
  a.geography && a.dimensions && a.boundaries && a.accesses && a.natureComposition && a.topography &&
  a.drainage && decide (200 ≤ a.excavationSurveyedToCm) && a.comparisonWithNearbyTerrains

/-- The survey depth of art. 3 matches the excavability depth of art. 2 h). -/
theorem auto_depth_matches_site_rule (a : Auto) (h : autoComplete a = true) :
    excavableDepthCm ≤ a.excavationSurveyedToCm := by
  simp [autoComplete] at h
  simp [excavableDepthCm]; omega

/-! ## Artigo 6.º: pieces of the project -/

/-- A project for construction, enlargement or remodelling. Scales are denominators (1/x); `none` = piece missing. -/
structure Project where
  memory : Bool                      -- a)
  costEstimate : Bool                -- b)
  locationScale : Option Nat         -- c)
  locationBandM : Nat                -- c) width of the surrounding strip shown
  generalPlanScale : Option Nat      -- d)
  profileLengthScale : Option Nat    -- e)
  profileHeightScale : Option Nat    -- e)
  elevationScale : Option Nat        -- f)
  roadProfileScale : Option Nat      -- g)
  -- § único (only when State co-financing is requested)
  measurementsBudget : Bool          -- a)
  tenderDocuments : Bool             -- b)
  fenceDetailScale : Option Nat      -- c)
  entranceDetailScale : Option Nat   -- c)
  buildingPlansScale : Option Nat    -- d)
  expropriationPlanScale : Option Nat -- e)
  expropriationOwnersList : Bool     -- e)

/-- At least as detailed as 1/`max`. -/
def scaleOk (s : Option Nat) (max : Nat) : Bool :=
  match s with
  | none => false
  | some d => decide (0 < d ∧ d ≤ max)

/-- Exactly 1/`d0`. -/
def scaleIs (s : Option Nat) (d0 : Nat) : Bool := s == some d0

/-- Source: Decreto 44220/1962 [corpo] art. º (Artigo 6.º a)-g)) (vigor 1900-01-01). Mandatory pieces and minimum scales; for large
population centres the general plan and the profile lengths may be at 1/500. -/
def basePiecesOk (p : Project) (largeCentre : Bool) : Bool :=
  p.memory && p.costEstimate &&
  scaleOk p.locationScale 1000 && decide (100 ≤ p.locationBandM) &&
  scaleOk p.generalPlanScale (if largeCentre then 500 else 200) &&
  scaleOk p.profileLengthScale (if largeCentre then 500 else 200) &&
  scaleOk p.profileHeightScale 50 &&
  scaleOk p.elevationScale 200 &&
  scaleIs p.roadProfileScale 50

/-- Source: Decreto 44220/1962 [corpo] art. º (Artigo 6.º § único) (vigor 1900-01-01). Extra pieces when State co-financing is requested;
the expropriation plan may be at 1/500 in "grandes cemitérios". -/
def extraPiecesOk (p : Project) (largeCemetery : Bool) : Bool :=
  p.measurementsBudget && p.tenderDocuments &&
  scaleOk p.fenceDetailScale 100 && scaleOk p.entranceDetailScale 50 &&
  scaleIs p.buildingPlansScale 100 &&
  scaleOk p.expropriationPlanScale (if largeCemetery then 500 else 200) && p.expropriationOwnersList

/-- Source: Decreto 44220/1962 [corpo] art. º (Artigo 6.º) (vigor 1900-01-01). The project is complete. -/
def projectComplete (p : Project) (largeCentre largeCemetery stateCofinancing : Bool) : Bool :=
  basePiecesOk p largeCentre && (!stateCofinancing || extraPiecesOk p largeCemetery)

/-- The large-centre relaxation only widens what is accepted. -/
theorem large_centre_relaxes (p : Project) (h : basePiecesOk p false = true) : basePiecesOk p true = true := by
  unfold basePiecesOk scaleOk at *
  simp only [Bool.and_eq_true, decide_eq_true_eq, if_true] at *
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩, h8⟩, h9⟩ := h
  refine ⟨⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, ?_⟩, ?_⟩, h7⟩, h8⟩, h9⟩
  · revert h5; cases p.generalPlanScale <;> simp; omega
  · revert h6; cases p.profileLengthScale <;> simp; omega

/-! ## Artigo 8.º: area of the burial zone -/

/-- Source: Decreto 44220/1962 [corpo] art. º (Artigo 8.º) (vigor 1900-01-01). Projection horizon: 50 years from the year of the project. -/
def horizonYears : Nat := 50

/-- Source: Decreto 44220/1962 [corpo] art. º (Artigo 8.º) (vigor 1900-01-01). Expedite computation: 2 m² per grave. -/
def m2PerGrave : Nat := 2

/-- Source: Decreto 44220/1962 [corpo] art. .º (Artigo 23.º) (vigor 1900-01-01). Legal inhumation period, five years (also art. 8 and 24). -/
def inhumationYears : Nat := 5

/-- Ceiling of an integer division by a positive integer. -/
def ceilDivInt (x d : Int) : Int := -((-x) / d)

/-- Source: Decreto 44220/1962 [corpo] art. º (Artigo 8.º § 1.º) (vigor 1900-01-01). Population at the end of 50 years:
`P₂ · (1 + (P₂ − P₁)/P₁ · (a+50)/n)` (linear reading), rounded up; `p1` penultimate census, `p2` last census,
`a` years from the last census to the project year, `n` years between the two censuses. -/
def projectedPopulation (p1 p2 a n : Nat) : Nat :=
  if p1 = 0 ∨ n = 0 then p2 else
  (p2 + ceilDivInt ((p2 : Int) * ((p2 : Int) - p1) * (a + horizonYears)) (p1 * n)).toNat

/-- Source: Decreto 44220/1962 [corpo] art. º (Artigo 8.º) (vigor 1900-01-01). Expedite burial-zone area (m²) for temporary graves:
annual deaths (projected population × average mortality, milli-percent) × 5-year inhumation × 2 m², graves rounded
up; plus the perpetual-grave area justified from local data (§ 2.º). -/
def burialAreaM2 (population mortalityMilliPct perpetualAreaM2 : Nat) : Nat :=
  let graves := (population * mortalityMilliPct * inhumationYears + 99999) / 100000
  graves * m2PerGrave + perpetualAreaM2

/-- Source: Decreto 44220/1962 [corpo] art. º (Artigo 8.º § 3.º) (vigor 1900-01-01). Intervals between graves and to the talhão sides
at least 0,40 m; each grave has an access at least 0,60 m wide. -/
def graveLayoutOk (minIntervalCm accessCm : Nat) : Bool :=
  decide (40 ≤ minIntervalCm ∧ 60 ≤ accessCm)

/-- A stationary population projects to itself. -/
theorem projection_stationary (p a n : Nat) : projectedPopulation p p a n = p := by
  unfold projectedPopulation ceilDivInt
  split
  · rfl
  · simp

/-- More population never yields less burial area. -/
theorem burial_area_monotone (p q m s : Nat) (h : p ≤ q) : burialAreaM2 p m s ≤ burialAreaM2 q m s := by
  simp only [burialAreaM2]
  have : p * m * inhumationYears ≤ q * m * inhumationYears :=
    Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ h)
  have := Nat.div_le_div_right (c := 100000) (Nat.add_le_add_right this 99999)
  have := Nat.mul_le_mul_right m2PerGrave this
  omega

/-- Example: 10 000 inhabitants with 1 % mortality need 100 deaths × 5 years × 2 m² = 1000 m². -/
example : burialAreaM2 10000 1000 0 = 1000 := by decide

/-! ## Artigos 10.º and 11.º: roads and green zones -/

/-- Source: Decreto 44220/1962 [corpo] art. .º (Artigo 10.º) (vigor 1900-01-01). Road area between 30 % and 50 % of the area for graves
and jazigos. -/
def roadAreaOk (roadM2 gravesAndJazigosM2 : Nat) : Bool :=
  decide (30 * gravesAndJazigosM2 ≤ 100 * roadM2 ∧ 100 * roadM2 ≤ 50 * gravesAndJazigosM2)

/-- Source: Decreto 44220/1962 [corpo] art. .º (Artigo 11.º) (vigor 1900-01-01). Green zones, if any, should "geralmente" not exceed 30 %
of the grave and jazigo area; `justifiedException` stands for the cases outside "geralmente". -/
def greenAreaOk (greenM2 gravesAndJazigosM2 : Nat) (justifiedException : Bool) : Bool :=
  justifiedException || decide (100 * greenM2 ≤ 30 * gravesAndJazigosM2)

/-- Under the general rules, roads plus greens take at most 80 % of the grave and jazigo area. -/
theorem roads_plus_greens_le_80 (r g s : Nat) (hr : roadAreaOk r s = true) (hg : greenAreaOk g s false = true) :
    100 * (r + g) ≤ 80 * s := by
  simp [roadAreaOk, greenAreaOk] at hr hg; omega

/-! ## Artigo 13.º: talhões -/

/-- Source: Decreto 44220/1962 [corpo] art. 13 (vigor 1900-01-01). Talhão capacity: at most 90 bodies; 300 graves in cemeteries of
large urban agglomerations (§ 1.º). -/
def talhaoMax (largeUrban : Bool) : Nat := if largeUrban then 300 else 90

/-- Source: Decreto 44220/1962 [corpo] art. 13 § 2.º (vigor 1900-01-01). Terrain slope (in tenths of a percent) above 5 % requires terraces at
least 10 m wide, with slope at most 5 %, retaining walls or slopes at most 2 m high. -/
def terracingOk (terrainSlopePermille : Nat) (terraced : Bool) (terraceWidthCm terraceSlopePermille wallHeightCm : Nat) :
    Bool :=
  if terrainSlopePermille ≤ 50 then true
  else terraced && decide (1000 ≤ terraceWidthCm ∧ terraceSlopePermille ≤ 50 ∧ wallHeightCm ≤ 200)

/-- Source: Decreto 44220/1962 [corpo] art. 13 (vigor 1900-01-01). A talhão is valid: capacity, intervals of art. 8 § 3.º, terracing. -/
def talhaoOk (graves : Nat) (largeUrban : Bool) (minIntervalCm accessCm : Nat) : Bool :=
  decide (graves ≤ talhaoMax largeUrban) && graveLayoutOk minIntervalCm accessCm

/-- Exactly 5 % does not trigger terracing; 5,1 % does. -/
theorem terracing_cliff : terracingOk 50 false 0 0 0 = true ∧ terracingOk 51 false 0 0 0 = false := by decide

/-! ## Artigos 17.º and 18.º: gate and roads -/

/-- Source: Decreto 44220/1962 [corpo] art. .º (Artigo 17.º) (vigor 1900-01-01). Main gate at least 2,50 m wide, opening on a square
with "dimensões suficientes" for vehicles and funeral processions (judgment input). -/
def gateOk (widthCm : Nat) (squareSufficient : Bool) : Bool :=
  decide (250 ≤ widthCm) && squareSufficient

/-- Road kinds of art. 18. -/
inductive RoadKind | main | secondary | perimeter
  deriving DecidableEq, Repr

/-- Source: Decreto 44220/1962 [corpo] art. .º (Artigo 18.º) (vigor 1900-01-01). Minimum width (cm): the two main roads 3 m, the others
2 m (and compatible with the talhões served), the inner road along the fence 1 m (§ único). -/
def roadMinWidthCm : RoadKind → Nat
  | .main => 300
  | .secondary => 200
  | .perimeter => 100

/-- Source: Decreto 44220/1962 [corpo] art. .º (Artigo 18.º) (vigor 1900-01-01). Road network check: exactly two main roads crossing about
mid-cemetery, every road at least its minimum width, the perimeter road continuous around buildings. -/
def roadNetworkOk (roads : List (RoadKind × Nat)) (mainCrossMid perimeterContinuous : Bool) : Bool :=
  (roads.filter (·.1 == .main)).length == 2 && mainCrossMid && perimeterContinuous &&
  roads.all (fun r => decide (roadMinWidthCm r.1 ≤ r.2))

/-! ## Artigos 23.º and 24.º: opening of graves -/

/-- Source: Decreto 44220/1962 [corpo] art. .º (Artigo 12.º) (vigor 1900-01-01). Minimum depth of the burial excavation (cm): 1,15 m for
adults, 1 m for children; referred to by art. 23 § único and 24. -/
def art12DepthCm (adult : Bool) : Nat := if adult then 115 else 100

/-- A request to open a grave. -/
structure Opening where
  yearsSinceBurial : Nat
  judicialOrder : Bool
  perpetual : Bool
  forAnotherBurial : Bool
  leadOrZincCoffin : Bool
  existingAdult : Bool
  coffinDepthCm : Nat

/-- Source: Decreto 44220/1962 [corpo] art. .º (Artigo 23.º) (vigor 1900-01-01). Opening is forbidden before the 5-year inhumation period,
except by judicial order, or (§ único) a perpetual grave opened for one more burial when the existing body is in a
lead or zinc coffin buried below the art. 12 depth. -/
def mayOpen (o : Opening) : Bool :=
  decide (inhumationYears ≤ o.yearsSinceBurial) || o.judicialOrder ||
  (o.perpetual && o.forAnotherBurial && o.leadOrZincCoffin &&
    decide (art12DepthCm o.existingAdult < o.coffinDepthCm))

/-- What to do with bones found (art. 24). -/
inductive BoneDisposal | removed | buriedAt (depthCm : Nat)

/-- Source: Decreto 44220/1962 [corpo] art. 24 (vigor 1900-01-01). Bones are removed or buried at the bottom of the same grave, below the
art. 12 depth. -/
def boneDisposalOk (adult : Bool) : BoneDisposal → Bool
  | .removed => true
  | .buriedAt d => decide (art12DepthCm adult < d)

/-- Source: Decreto 44220/1962 [corpo] art. 24 (vigor 1900-01-01). After the 5-year period a temporary or perpetual grave may be opened for a
new burial; if the soft parts are not consumed, the body is covered again and kept for successive 5-year periods,
and no new burial happens until consumption. Returns whether the new burial may take place now. -/
def newBurialAllowed (yearsSinceBurial : Nat) (softPartsConsumed : Bool) : Bool :=
  decide (inhumationYears ≤ yearsSinceBurial) && softPartsConsumed

/-- Source: Decreto 44220/1962 [corpo] art. 24 § único (vigor 1900-01-01). When the body is not consumed at an inspection, the next one is
due a further five years later. -/
def nextInspectionYear (yearsSinceBurial : Nat) : Nat := yearsSinceBurial + inhumationYears

/-- A temporary grave can never be opened before five years without a judicial order. -/
theorem temporary_closed_five_years (o : Opening) (hp : o.perpetual = false) (hj : o.judicialOrder = false)
    (hy : o.yearsSinceBurial < 5) : mayOpen o = false := by
  simp [mayOpen, hp, hj, inhumationYears]; omega

/-- Art. 24 never allows a new burial in a period where art. 23 forbids the opening. -/
theorem art24_within_art23 (o : Opening) (c : Bool) (h : newBurialAllowed o.yearsSinceBurial c = true) :
    mayOpen o = true := by
  simp [newBurialAllowed, mayOpen] at *; omega

/-- Bones placed below the art. 12 adult depth fit within the 2 m excavable depth required by art. 2 h). -/
theorem bone_depth_room : ∃ d, boneDisposalOk true (.buriedAt d) = true ∧ d ≤ excavableDepthCm :=
  ⟨116, by decide⟩

end Law.Acts.Decreto_44220_1962.P007
