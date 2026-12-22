import Law.Common

/-!
# RCM 173/2008 (Regulamento do POAVG, albufeira) — batch 007

## Articles formalized
Context `anexo`: 10, 12, 13, 17, 18, 19, 21, 32. Nothing triaged.

## Modelling choices and readings
* Areas in m², heights in cm, distances in m, water levels in cm. Indices (índice de utilização) in thousandths:
  `built * 1000 ≤ index * terrain`.
* Judgment facts ("não constituir perigo", "casos justificados", "risco de contaminação", "boa qualidade e baixa
  reflexão solar") are `Bool` inputs.
* Art. 12 n.º 2 "limite máximo de 60" is read per anchoring zone. The "preferencialmente" management rules
  (n.º 6, 8) are not decidable and are left out.
* Art. 13 n.º 2 (6,5 m height) says "Para efeitos do disposto na alínea a)" but "qualquer tipo de embarcação". Both
  readings are given (`heightCapA`, `heightCapAll`); they differ exactly for non-a) boats above 6,5 m
  (`height_readings_differ`). The main rule uses the literal a)-only reading.
* Art. 13 n.º 8: the uses suspended for aircraft refuelling are read as a), b), c), d) and bathing (recreational);
  e), f), g) are services and are not suspended (reading).
* Art. 13 n.º 6: below cota 26 m the competent entities *may* restrict uses; modelled as a flag only
  (`restrictionsMayApply`, strict "abaixo").
* Art. 17 / 18: the index caps the single estabelecimento hoteleiro (and the hotéis rurais); beds are capped
  jointly by art. 21 n.º 4 (`bedsOk`).
* Art. 18: order of rules: RAN overlap (n.º 4) → other legislation; regadio (n.º 5) is RAN once implemented, before
  that n.º 6 sends it to n.º 1–2 (keep the current use; abandonment under n.º 3 is read as not available then);
  abandonment with preserved soil potential → art. 17 regime. Art. 17 has two indices (0,04 / 0,06): which one an
  abandoned agricultural parcel takes is not said, so it is an input (`abandoned_dryland_index_can_triple`, note).
* Art. 19 n.º 3 c): "um lugar por cada cinco quartos" read with rounding up (any started group of 5 rooms needs a
  place); the floor reading differs, e.g. for 4 rooms and 0 workers (`parking_readings_differ`).
* Art. 19 n.º 9 "alíneas a) a d) do n.os 6 e 7" read as n.º 6 a) to d) plus n.º 7 (modelling zone, jangada).
* Art. 21 n.º 1 r): the 100 m strip includes its edge (distance ≤ 100 m from the NPA line).
* Art. 21 n.º 1 v): the clause "que ... conduzam efluentes" is read as qualifying roads, paths and pipes; n.º 2 ("sem
  prejuízo" of v)) therefore permits soft paths only if they also carry no effluent. The alternative reading (all new
  roads banned, n.º 2 an exception) is not modelled.
* Art. 21 n.º 1 m): the extra reference to art. 2 of DL 218/95 is not read here and not modelled.
* Art. 21 n.º 4: 300 beds, plus RTe beds (art. 19 n.º 5 a): at most 56) and the beds of turismo no espaço rural,
  which have no cap in this article (`total_beds_bound`).
* Art. 32: "no prazo de cinco anos" → reassessment on or before the same day five years after the entry into force
  of the POAVG (an input; the date is not in this article).

## Findings
* Art. 21 n.º 1 n) (depends on the reading) bans «A permanência de gado» in the zona de protecção,
  where the forest spaces lie (art. 6 n.º 1 b) iii)), while art. 17 n.º 2 a) and n.º 4 a) require
  that pastoral and silvo-pastoral systems (pastures and montados) be «privilegiado» in those
  spaces.
  - If «permanência de gado» is any keeping of livestock on the land, every privileged grazing
    system is barred, because art. 6 n.º 4 makes the more restrictive rule prevail
    (`grazing_barred_if_presence_is_any_keeping`).
  - If it is only the livestock that stays at the water, grazing remains possible in the forest
    spaces and the conflict disappears. Art. 14 n.º 1 c), which bans «O acesso e a permanência de
    gado» in the plano de água, and art. 22 n.º 3, which admits «vedações que impeçam o acesso de
    gado à albufeira», suggest it. No definition encodes this reading.

## Notes (not findings)
* Art. 21 n.º 3 allows new buildings only if tied to empreendimentos turísticos, while art. 19 n.º 6 a) / 10 allow a
  centro náutico, restaurants and balneários; under art. 6 n.º 4 such buildings not tied to a tourism development
  are barred (`nautical_centre_needs_tourism_link`). Whether art. 19 is lex specialis is left open.
* Art. 18 n.º 3: abandonment of a dryland parcel can raise the hotel index from 0,02 to 0,06 under the
  production-forest reading.
* Art. 19 n.º 7 "O núcleo potencial de recreio e turismo" (singular) is read as RTa (it follows n.º 6).

## Left out
Art. 10 n.º 1–2, art. 12 n.º 1, 6, 8, art. 13 n.º 4 (biodegradable oils "sempre que possível"), n.º 7, art. 17 n.º 1,
2 b), 4 b), art. 18 n.º 1, art. 19 n.º 1, 11, 12, 14 (descriptive, programmatic or referring to other legislation).
-/

namespace Law.Acts.RCM_173_2008.P007

open Law

/-- Ceiling division. -/
def ceilDiv (n k : Nat) : Nat := (n + k - 1) / k

/-- Source: RCM 173/2008 [anexo] art. 6 n.º 4 (vigor 1900-01-01). Where conditions of different uses overlap, the
more restrictive prevails: an act is allowed only if every applicable rule allows it. -/
def mostRestrictive (rules : List Bool) : Bool := rules.all id

/-! ## Art. 10 — zonas de recreio e lazer: jangadas -/

/-- Source: RCM 173/2008 [anexo] art. 10 n.º 4 b) (vigor 1900-01-01). Maximum area of a jangada, m². -/
def maxJangadaAreaM2 : Nat := 150

structure Jangada where
  /-- n.º 3: in a context of tourist animation / support to recreation on the water -/
  touristOrRecreationSupport : Bool
  /-- n.º 4 a): linked to an initiative open to the general public, attached to tourist/recreational facilities,
  lodging, isolated tourist equipment or local authorities -/
  publicUseInitiative : Bool
  areaM2 : Nat
  /-- n.º 4 c): location is a danger to users or boats (judgment) -/
  dangerousLocation : Bool
  /-- n.º 4 d): light, easily removable, good-quality and low-reflection materials -/
  lightRemovableLowReflection : Bool

/-- Source: RCM 173/2008 [anexo] art. 10 n.º 3, 4 (vigor 1900-01-01). A jangada may be installed in a zona de
recreio e lazer iff all conditions a) to d) hold. -/
def jangadaAllowed (inRecreationZone : Bool) (j : Jangada) : Bool :=
  inRecreationZone && j.touristOrRecreationSupport && j.publicUseInitiative &&
  decide (j.areaM2 ≤ maxJangadaAreaM2) && !j.dangerousLocation && j.lightRemovableLowReflection

theorem jangada_area_cap (z : Bool) (j : Jangada) (h : jangadaAllowed z j = true) : j.areaM2 ≤ 150 := by
  simp [jangadaAllowed, maxJangadaAreaM2] at h
  omega

/-! ## Art. 12 — nautical infrastructure -/

/-- Source: RCM 173/2008 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Maximum boats in an anchoring zone. -/
def maxAnchoredBoats : Nat := 60

structure AnchoringZone where
  boats : Nat
  /-- n.º 4 -/
  publicUse : Bool
  /-- n.º 4: associated with a núcleo de recreio e turismo -/
  linkedToRTNucleus : Bool
  /-- n.º 3: floating moored structures linked to the bank (otherwise a delimited area) -/
  floatingStructures : Bool
  /-- n.º 5 -/
  qualityLowReflection : Bool

/-- Source: RCM 173/2008 [anexo] art. 12 n.º 2 a 5 (vigor 1900-01-01). An anchoring zone complies iff it holds at
most 60 boats, is open to the public, linked to an RT nucleus, and its floating structures (if any) are of
good-quality, low-reflection material. -/
def anchoringZoneOk (z : AnchoringZone) : Bool :=
  decide (z.boats ≤ maxAnchoredBoats) && z.publicUse && z.linkedToRTNucleus &&
  (!z.floatingStructures || z.qualityLowReflection)

structure MooringPoint where
  /-- n.º 7 -/
  publicUse : Bool
  /-- n.º 9: pontoons in removable structures -/
  removablePontoons : Bool
  /-- n.º 9 -/
  qualityLowReflection : Bool

/-- Source: RCM 173/2008 [anexo] art. 12 n.º 7, 9 (vigor 1900-01-01). A mooring point complies iff public, removable
and of good-quality, low-reflection material. -/
def mooringPointOk (p : MooringPoint) : Bool :=
  p.publicUse && p.removablePontoons && p.qualityLowReflection

/-! ## Art. 13 — permitted uses of the plano de água -/

inductive WaterUse
  | a_rowSailPedal | b_sportFishing | c_hunting | d_electricMotor | e_motorTouristCrossing
  | f_rescueMonitoring | g_publicUseSupport | bathing
  deriving DecidableEq, Repr

structure WaterReq where
  use : WaterUse
  /-- c): upstream of the planned rowing course -/
  upstreamOfRowingCourse : Bool := false
  /-- c): hunting management plan approved -/
  huntingPlanApproved : Bool := false
  /-- n.º 3: provided for in a DGRF hunting planning instrument -/
  inDGRFHuntingPlan : Bool := false
  /-- e): passenger capacity -/
  passengerCapacity : Nat := 0
  /-- n.º 4: licensed by the competent authorities (d, e, f) -/
  licensed : Bool := false
  boatHeightCm : Nat := 0
  /-- n.º 5 -/
  waterClassifiedBathing : Bool := false
  /-- n.º 8: refuelling of firefighting aircraft is needed -/
  aircraftRefuelling : Bool := false

/-- Source: RCM 173/2008 [anexo] art. 13 n.º 1 e) (vigor 1900-01-01). Maximum capacity of a motor tourist boat. -/
def maxTouristPassengers : Nat := 25

/-- Source: RCM 173/2008 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Maximum boat height, cm (6,5 m). -/
def maxBoatHeightCm : Nat := 650

/-- Source: RCM 173/2008 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Height cap, literal reading: only boats of
n.º 1 a). -/
def heightCapA (r : WaterReq) : Bool :=
  match r.use with
  | .a_rowSailPedal => decide (r.boatHeightCm ≤ maxBoatHeightCm)
  | _ => true

/-- Source: RCM 173/2008 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Height cap, "qualquer tipo de embarcação"
reading: all boats (bathing is not a boat use). -/
def heightCapAll (r : WaterReq) : Bool :=
  match r.use with
  | .bathing => true
  | _ => decide (r.boatHeightCm ≤ maxBoatHeightCm)

/-- Source: RCM 173/2008 [anexo] art. 13 n.º 8 (vigor 1900-01-01). Recreational uses (suspended for aircraft
refuelling); reading: a), b), c), d) and bathing. -/
def recreational : WaterUse → Bool
  | .a_rowSailPedal | .b_sportFishing | .c_hunting | .d_electricMotor | .bathing => true
  | _ => false

/-- Source: RCM 173/2008 [anexo] art. 13 n.º 1 a 5, 8 (vigor 1900-01-01). Whether a use of the plano de água is
permitted under this article (literal a)-only height cap). -/
def permittedArt13 (r : WaterReq) : Bool :=
  let base := match r.use with
    | .a_rowSailPedal => true
    | .b_sportFishing => true
    | .c_hunting => r.upstreamOfRowingCourse && r.huntingPlanApproved && r.inDGRFHuntingPlan
    | .d_electricMotor => r.licensed
    | .e_motorTouristCrossing => r.licensed && decide (r.passengerCapacity ≤ maxTouristPassengers)
    | .f_rescueMonitoring => r.licensed
    | .g_publicUseSupport => true
    | .bathing => r.waterClassifiedBathing
  base && heightCapA r && !(recreational r.use && r.aircraftRefuelling)

/-- Source: RCM 173/2008 [anexo] art. 13 n.º 6 (vigor 1900-01-01). Below cota 26 m (2600 cm) the competent
entities may restrict recreational uses. -/
def restrictionsMayApply (levelCm : Nat) : Bool := decide (levelCm < 2600)

/-- The two height readings differ exactly for a boat outside a) taller than 6,5 m. -/
theorem height_readings_differ (r : WaterReq) :
    heightCapA r ≠ heightCapAll r ↔
      (r.use ≠ .a_rowSailPedal ∧ r.use ≠ .bathing ∧ maxBoatHeightCm < r.boatHeightCm) := by
  cases r with
  | mk use _ _ _ _ _ h _ _ =>
    by_cases hh : h ≤ 650 <;>
      cases use <;> simp [heightCapA, heightCapAll, maxBoatHeightCm, hh] <;> omega

/-- A tourist crossing boat for 26 passengers is never permitted. -/
theorem tourist_boat_capacity_cliff (r : WaterReq) (hu : r.use = .e_motorTouristCrossing)
    (hp : r.passengerCapacity = 26) : permittedArt13 r = false := by
  simp [permittedArt13, hu, hp, maxTouristPassengers]

/-! ## Art. 17 / 18 — forest and agricultural spaces: hotel index -/

inductive LandSpace | forestProtection | forestProduction | agriDryland | agriIrrigated
  deriving DecidableEq, Repr

/-- Source: RCM 173/2008 [anexo] art. 17 n.º 3, 5 (vigor 1900-01-01) and art. 18 n.º 7 (vigor 1900-01-01). Maximum
net use index for the hotel establishment, thousandths (0,04 / 0,06 / 0,02); none in irrigated land. -/
def hotelIndexMilli : LandSpace → Option Nat
  | .forestProtection => some 40
  | .forestProduction => some 60
  | .agriDryland => some 20
  | .agriIrrigated => none

/-- Source: RCM 173/2008 [anexo] art. 17 n.º 3, 5 (vigor 1900-01-01) and art. 18 n.º 7 (vigor 1900-01-01). The
hotel's floor area respects the index of its space. -/
def hotelIndexOk (s : LandSpace) (builtM2 terrainM2 : Nat) : Bool :=
  match hotelIndexMilli s with
  | some k => decide (builtM2 * 1000 ≤ k * terrainM2)
  | none => false

inductive ForestSystem | pinewood | corkOakStand | permanentPasture | montado | fastGrowing
  deriving DecidableEq, Repr

/-- Source: RCM 173/2008 [anexo] art. 17 n.º 2 a), 4 a) (vigor 1900-01-01). Systems to be privileged: in protection
spaces pinhais, sobreirais, pastagens permanentes, montados; in production spaces pine, eucalyptus and other
fast-growing species, pastures and montados. -/
def privilegedArt17 : LandSpace → ForestSystem → Bool
  | .forestProtection, .fastGrowing => false
  | .forestProtection, _ => true
  | .forestProduction, .corkOakStand => false
  | .forestProduction, _ => true
  | _, _ => false

/-- Reading: pastagens permanentes and montados are grazing systems, i.e. they keep livestock on the land. -/
def keepsLivestock : ForestSystem → Bool
  | .permanentPasture | .montado => true
  | _ => false

inductive AgriRegime | keepCurrentUse | forestRegime (asSpace : LandSpace) | ranLegislation
  deriving DecidableEq, Repr

structure AgriParcel where
  irrigated : Bool
  /-- n.º 6: the irrigated area of the Alqueva plan has been implemented -/
  irrigationImplemented : Bool
  inRAN : Bool
  abandoned : Bool
  /-- n.º 3: the agricultural potential of the soil is not compromised (judgment) -/
  soilPotentialPreserved : Bool
  /-- n.º 3 → art. 17: which forest category the parcel is treated as (not stated; input) -/
  forestAnalogue : LandSpace

/-- Source: RCM 173/2008 [anexo] art. 18 n.º 2 a 6 (vigor 1900-01-01). Regime of an agricultural parcel. -/
def agriRegime (p : AgriParcel) : AgriRegime :=
  if p.inRAN || (p.irrigated && p.irrigationImplemented) then .ranLegislation
  else if p.irrigated then .keepCurrentUse
  else if p.abandoned && p.soilPotentialPreserved then .forestRegime p.forestAnalogue
  else .keepCurrentUse

/-- Hotel index actually applicable to an agricultural parcel (dryland or via art. 17). -/
def agriHotelIndex (p : AgriParcel) : Option Nat :=
  match agriRegime p with
  | .forestRegime s => if s = .forestProtection ∨ s = .forestProduction then hotelIndexMilli s else none
  | .keepCurrentUse => if p.irrigated then none else hotelIndexMilli .agriDryland
  | .ranLegislation => none

/-- Abandonment of a dryland parcel outside RAN can triple the hotel index (0,02 → 0,06). -/
theorem abandoned_dryland_index_can_triple :
    agriHotelIndex ⟨false, false, false, false, false, .forestProduction⟩ = some 20 ∧
    agriHotelIndex ⟨false, false, false, true, true, .forestProduction⟩ = some 60 := by
  decide

/-- Irrigated land not yet implemented keeps its current use whatever happens (abandonment does not open art. 17). -/
theorem unimplemented_irrigation_keeps_use (p : AgriParcel) (h1 : p.irrigated = true)
    (h2 : p.irrigationImplemented = false) (h3 : p.inRAN = false) : agriRegime p = .keepCurrentUse := by
  simp [agriRegime, h1, h2, h3]

/-! ## Art. 19 — recreational and tourist spaces -/

/-- Source: RCM 173/2008 [anexo] art. 19 n.º 3 a) (vigor 1900-01-01). Maximum use index in RTa/RTb, thousandths. -/
def rtMaxIndexMilli : Nat := 150

/-- Source: RCM 173/2008 [anexo] art. 19 n.º 3 b) (vigor 1900-01-01). Maximum building height, cm (8 m). -/
def rtMaxHeightCm : Nat := 800

/-- Source: RCM 173/2008 [anexo] art. 19 n.º 3 c) (vigor 1900-01-01). Minimum parking: one per (started) group of
five rooms plus one per (started) pair of jobs (rounding-up reading). -/
def minParking (rooms jobs : Nat) : Nat := ceilDiv rooms 5 + ceilDiv jobs 2

/-- Floor reading of art. 19 n.º 3 c). -/
def minParkingFloor (rooms jobs : Nat) : Nat := rooms / 5 + jobs / 2

inductive BasementUse | parking | technical | storage | other
  deriving DecidableEq, Repr

structure DetailPlan where
  builtM2 : Nat
  terrainM2 : Nat
  heightCm : Nat
  rooms : Nat
  jobs : Nat
  parkingPlaces : Nat
  basementFloors : Nat
  basementUses : List BasementUse

/-- Source: RCM 173/2008 [anexo] art. 19 n.º 3, 4 (vigor 1900-01-01). The plano de pormenor of RTa/RTb respects
index 0,15, height 8 m, minimum parking, and at most one basement floor used only for parking, technical areas or
storage. -/
def detailPlanOk (d : DetailPlan) : Bool :=
  decide (d.builtM2 * 1000 ≤ rtMaxIndexMilli * d.terrainM2) && decide (d.heightCm ≤ rtMaxHeightCm) &&
  decide (minParking d.rooms d.jobs ≤ d.parkingPlaces) && decide (d.basementFloors ≤ 1) &&
  d.basementUses.all (· != .other)

theorem parking_readings_differ : minParking 4 0 = 1 ∧ minParkingFloor 4 0 = 0 := by decide

/-- Source: RCM 173/2008 [anexo] art. 19 n.º 5 a) (vigor 1900-01-01). Maximum tourist beds of the existing RTe
nucleus after expansion. -/
def rteMaxBeds : Nat := 56

inductive Nucleus | RTa | RTb | RTe | RL
  deriving DecidableEq, Repr

inductive Facility
  | nauticalCentre | rowingSupport | infoCentre | sportsArea          -- n.º 6 a)–d)
  | parking | picnicPark                                              -- n.º 6 e), f); 8 b), c); 10 a), b)
  | touristDevelopment (touristApartments : Bool)                     -- n.º 6 g)
  | modelBoatZone | jangada                                           -- n.º 7; 10 g), h); 5 b)
  | ruralCampsite                                                     -- n.º 8 a)
  | caravanPark | restaurant | sanitary | changingRooms | mooring    -- n.º 10
  | sportsField                                                       -- n.º 5 b)
  | linkInfrastructure                                                -- n.º 5 c)
  deriving DecidableEq, Repr

/-- Source: RCM 173/2008 [anexo] art. 19 n.º 5 a 10 (vigor 1900-01-01). Facilities each nucleus may receive. -/
def facilityAllowed : Nucleus → Facility → Bool
  | .RTa, .touristDevelopment apts => !apts
  | .RTa, f => f ∈ [.nauticalCentre, .rowingSupport, .infoCentre, .sportsArea, .parking, .picnicPark,
                    .modelBoatZone, .jangada]
  | .RTb, f => f ∈ [.ruralCampsite, .parking, .picnicPark, .nauticalCentre, .rowingSupport, .infoCentre,
                    .sportsArea, .modelBoatZone, .jangada]
  | .RTe, f => f ∈ [.jangada, .sportsField, .linkInfrastructure]
  | .RL, f => f ∈ [.picnicPark, .parking, .caravanPark, .restaurant, .sanitary, .changingRooms, .jangada,
                   .modelBoatZone, .mooring]

/-- Tourist apartments are never allowed in RTa, and tourist developments nowhere else. -/
theorem no_tourist_apartments (n : Nucleus) : facilityAllowed n (.touristDevelopment true) = false := by
  cases n <;> decide

inductive RuralModality | turismoRural | agroTurismo | casaDeCampo | hotelRural
  deriving DecidableEq, Repr

inductive WorkKind | alteration | extension | conservation | newBuild
  deriving DecidableEq, Repr

structure RuralProject where
  /-- modality in each of the two rural-tourism nuclei -/
  modalities : List RuralModality
  floors : Nat
  work : WorkKind
  /-- n.º 17: building is one of the existing ones marked on the planta de síntese -/
  existingMarkedBuilding : Bool
  /-- n.º 13: located in a current assento de lavoura -/
  inAssentoDeLavoura : Bool

/-- Source: RCM 173/2008 [anexo] art. 19 n.º 13, 15 a 17 (vigor 1900-01-01). Rural tourism nuclei: in assentos de
lavoura, at most one hotel rural across the nuclei, at most two floors, only alteration/extension/conservation of
marked existing buildings. -/
def ruralProjectOk (p : RuralProject) : Bool :=
  p.inAssentoDeLavoura && decide ((p.modalities.filter (· == .hotelRural)).length ≤ 1) &&
  decide (p.floors ≤ 2) && p.work != .newBuild && p.existingMarkedBuilding

/-! ## Art. 21 — zona de protecção: prohibited activities -/

inductive Act21
  | a_industryOrIntensiveLivestock | b_storeAgrochemicals | c_usePesticides | d_useNPFertilizer
  | e_dumpPesticideSurplus | f_sewageDischarge | g_erosiveSoilWorks | h_tentsInPublicPlaces | i_camping
  | j_wasteDeposit | l_scrapOrDump | m_offTrackVehicle | n_livestockPresence | o_touristEvent | p_landfill
  | q_inertExtraction | r_organicFertilizer | s_heavyEffluent | t_untreatedEffluent | u_pollutingSport
  | v_roadOrPipe
  deriving DecidableEq, Repr

structure Req21 where
  act : Act21
  /-- b) -/
  forOwnFarm : Bool := false
  covered : Bool := false
  impermeableFloor : Bool := false
  /-- c) justified case, restricted to the area and products (judgment) -/
  justifiedRestricted : Bool := false
  /-- d) -/
  contaminationOrEutrophicationRisk : Bool := false
  /-- f) -/
  downstreamDischargeViable : Bool := false
  exceedsSetValues : Bool := false
  /-- h), o) -/
  licensedOrAuthorized : Bool := false
  /-- i) -/
  designatedSite : Bool := false
  /-- m) -/
  onDesignatedTrack : Bool := false
  inspectionMaintenanceRescue : Bool := false
  agriForestryActivity : Bool := false
  /-- r) horizontal distance from the NPA line, m -/
  distanceFromNPAm : Nat := 0
  /-- s) -/
  exceedsLegalValues : Bool := false
  /-- v) the road, path or pipe conducts effluents to the reservoir or into the soil -/
  conductsEffluent : Bool := false

/-- Source: RCM 173/2008 [anexo] art. 21 n.º 1 r) (vigor 1900-01-01). Width of the no-organic-fertilizer strip, m. -/
def fertilizerStripM : Nat := 100

/-- Source: RCM 173/2008 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Whether the activity is prohibited in the zona de
protecção, with the exceptions written into each item. -/
def prohibitedArt21 (r : Req21) : Bool :=
  match r.act with
  | .b_storeAgrochemicals => !(r.forOwnFarm && r.covered && r.impermeableFloor)
  | .c_usePesticides => !r.justifiedRestricted
  | .d_useNPFertilizer => r.contaminationOrEutrophicationRisk
  | .f_sewageDischarge => r.downstreamDischargeViable || r.exceedsSetValues
  | .h_tentsInPublicPlaces => !r.licensedOrAuthorized
  | .i_camping => !r.designatedSite
  | .m_offTrackVehicle => !(r.onDesignatedTrack || r.inspectionMaintenanceRescue || r.agriForestryActivity)
  | .o_touristEvent => !r.licensedOrAuthorized
  | .r_organicFertilizer => decide (r.distanceFromNPAm ≤ fertilizerStripM)
  | .s_heavyEffluent => r.exceedsLegalValues
  | .v_roadOrPipe => r.conductsEffluent
  | _ => true

structure SoftPath where
  /-- pedestrian, bicycle or horse path, pontoon access or boat ramp -/
  obstructsWater : Bool
  permeablePavement : Bool
  conductsEffluent : Bool

/-- Source: RCM 173/2008 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Soft paths and ramps are allowed if they do not
obstruct the water, are permeable, and (without prejudice to v)) carry no effluent. -/
def softPathAllowed (p : SoftPath) : Bool :=
  !p.obstructsWater && p.permeablePavement && !p.conductsEffluent

/-- Source: RCM 173/2008 [anexo] art. 21 n.º 3 (vigor 1900-01-01). New buildings only for empreendimentos
turísticos. -/
def newBuildingAllowedArt21 (forTouristDevelopment : Bool) : Bool := forTouristDevelopment

/-- Source: RCM 173/2008 [anexo] art. 21 n.º 4 (vigor 1900-01-01). Maximum beds, excluding RTe and rural tourism. -/
def maxBeds : Nat := 300

structure Beds where
  /-- beds counted against the 300 (art. 17 n.º 3, 5; 18 n.º 7; 19 n.º 6 g)) -/
  capped : Nat
  rte : Nat
  ruralTourism : Nat

/-- Source: RCM 173/2008 [anexo] art. 21 n.º 4 (vigor 1900-01-01) and art. 19 n.º 5 a) (vigor 1900-01-01). Bed
caps: 300 plus RTe (at most 56) plus rural tourism (uncapped here). -/
def bedsOk (b : Beds) : Bool := decide (b.capped ≤ maxBeds) && decide (b.rte ≤ rteMaxBeds)

theorem total_beds_bound (b : Beds) (h : bedsOk b = true) :
    b.capped + b.rte + b.ruralTourism ≤ 356 + b.ruralTourism := by
  simp [bedsOk, maxBeds, rteMaxBeds] at h
  omega

/-- Organic fertilizer exactly at 100 m is still banned; at 101 m it is not. -/
theorem fertilizer_strip_edge :
    prohibitedArt21 { act := .r_organicFertilizer, distanceFromNPAm := 100 } = true ∧
    prohibitedArt21 { act := .r_organicFertilizer, distanceFromNPAm := 101 } = false := by decide

/-- Finding that depends on the reading: if «permanência de gado» (art. 21 n.º 1 n)) is any keeping
of livestock on the land, the ban reaches every grazing system that art. 17 tells planners to
privilege, in either forest category, and prevails under art. 6 n.º 4. If it is only the livestock
that stays at the water, grazing remains possible. -/
theorem grazing_barred_if_presence_is_any_keeping :
    ∀ s : LandSpace, ∀ f : ForestSystem, keepsLivestock f = true →
      mostRestrictive [privilegedArt17 s f, !prohibitedArt21 { act := .n_livestockPresence }] = false := by
  intro s f _
  simp [mostRestrictive, prohibitedArt21]

/-- And such systems exist in both forest categories. -/
theorem grazing_privileged_in_both :
    privilegedArt17 .forestProtection .montado = true ∧ privilegedArt17 .forestProduction .montado = true ∧
    keepsLivestock .montado = true := by decide

/-- Note: under art. 6 n.º 4, a nautical-centre building in RTa allowed by art. 19 n.º 6 a) is barred by art. 21
n.º 3 unless tied to a tourism development. -/
theorem nautical_centre_needs_tourism_link (tour : Bool) :
    mostRestrictive [facilityAllowed .RTa .nauticalCentre, newBuildingAllowedArt21 tour] = tour := by
  cases tour <;> decide

/-! ## Art. 32 — reassessment of the execution programme -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Source: RCM 173/2008 [anexo] art. 32 (vigor 1900-01-01). Last day for reassessing the execution programme and
the financing plan: five years after the POAVG's entry into force. -/
def reassessmentDeadline (entryIntoForce : Date) : Date := addYears entryIntoForce 5

/-- Source: RCM 173/2008 [anexo] art. 32 (vigor 1900-01-01). The reassessment is on time. -/
def reassessmentOnTime (entryIntoForce reassessed : Date) : Bool :=
  decide (entryIntoForce ≤ reassessed) && decide (reassessed ≤ reassessmentDeadline entryIntoForce)

end Law.Acts.RCM_173_2008.P007
