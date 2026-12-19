import Law.Common

/-!
# RCM 117/2007 (Regulamento do PORNLSAS, Reserva Natural das Lagoas de Santo André e da Sancha) — batch 007

Articles formalized (context `anexo`): 8, 9, 17, 19, 38, 39, 41, 43, 53, 60, 66.
Triaged: 24 (organisational).

## Modelling choices and readings
* Art. 8 / 9: each request is one listed act with the facts its exception clauses depend on (`Bool` inputs, areas
  in m²). The outcome is `prohibited` (art. 8), `needsICNB` (art. 9 authorization or binding opinion) or `free`
  (neither article catches it; other law may still apply).
* Art. 8 n.º 2 excepts art. 9 e), m), z), ac), ad), ae) from n.º 1. Which art. 8 item each of these displaces is a
  reading: 9 e) → 8 q) (controlled burns); 9 m) → 8 f) and g) (collection of specimens and geological samples);
  9 z) → 8 j) (intensive farming under 1 ha per prédio rústico); 9 ac) → 8 h) (fill for beach nourishment / dune
  reinforcement); 9 ad) → 8 o) (non-native species for threatened-species conservation); 9 ae) → 8 s), t), u), v)
  (overflight, camping, lagoon navigation linked to research, monitoring or environmental education). Excepted acts
  fall under art. 9, never become free (`art8_exception_lands_in_art9`).
* Art. 9 z) "inferiores a 1 ha" is strict: below 10 000 m² → ICNB; at or above → art. 8 j) ban (`intensive_farming_cliff`).
* Night (art. 8 v), art. 38 n.º 6): minutes of the day; night is `t ≥ sunset + 60` or `t + 60 ≤ sunrise`
  (both ends inclusive, reading).
* Art. 38: the ZPP is read as lying inside the lagoa de Santo André (n.º 4 "ZPP da lagoa de Santo André").
  Commercial fishing (n.º 1) is further confined to the ZPP by art. 8 x).
* Art. 41 n.º 1: "aumento ... superior a 50 % da área inicial" → increase * 2 ≤ initial; and increase ≤ 200 m².
  N.º 9: a new extension is barred while the date is before the 10th anniversary of the last authorized one.
* Art. 17 n.º 2 c), 66 n.º 3: day counts are calendar days via `Date.addDays` (the text does not say; reading).
  Art. 66 n.º 4: an authorization is valid strictly before the 2nd anniversary of issue, or after it if licensing
  happened within those two years.
* Art. 19 n.º 2, art. 43 n.º 1: the start date is an input (art. 43: entry into force of the Regulamento; art. 19
  states no trigger).
* Art. 53 / 60: distances in metres; the length of a quarter mile is a parameter `quarterMileM` (the text does not
  say which mile). "Costa" in art. 60 is read as the art. 53 baseline (linha de máxima preia-mar de águas vivas
  equinociais).

## Notes (not findings)
* Art. 9 o) and x) are word-for-word the same item (duplicate).
* Art. 9 a) subjects every change of the current land use to ICNB; the "superior a 1 ha" thresholds of art. 17 n.º 1,
  19 n.º 1 and 39 n.º 3 therefore never decide anything on their own (`art9a_subsumes_area_thresholds`).
* Art. 38 n.º 4 (recreational fishing only in the ZPP) adds nothing to art. 8 x), which already bars all commercial
  and recreational fishing outside the ZPP (`fishing_zones_same_for_both_kinds`). Art. 38 n.º 2 (no restocking)
  restates part of art. 8 z).
* Art. 8 n.º 1 speaks of the "área terrestre" but items u), v), x), z) govern the lagoons; read as covering them.
* Art. 53 / 60 meet exactly at the quarter-mile line: passage under art. 60 is always outside the art. 53 strip
  (`art60_passage_outside_art53_strip`). In the beach-adjacent areas excluded by art. 53 n.º 2, art. 60 still gives
  no permission within a quarter mile.
* Art. 19 n.º 4 says "são permitidas" (not "só", as art. 17 n.º 5): new housing/tourism buildings are in any case
  banned by art. 8 e).

## Findings
None.

## Left out
Art. 17 n.º 3, 4 and 19 n.º 3 (duties "quando tal seja necessário" / "tecnicamente possível"), art. 38 n.º 7,
art. 39 n.º 1, 2, art. 41 n.º 2, 5 to 8, 10, art. 53 n.º 1, 3, art. 66 n.º 1, 2, 5 (descriptive or programmatic).
-/

namespace Law.Acts.RCM_117_2007.P007

open Law

/-! ## Calendar helpers -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- 1 ha in m². -/
def oneHectareM2 : Nat := 10000

/-! ## Art. 8 and 9 — prohibited and conditioned acts -/

inductive Outcome | prohibited | needsICNB | free
  deriving DecidableEq, Repr

/-- The items of art. 8 n.º 1 (letters a) to aa)). -/
inductive Item8
  | a_industryType1or2 | b_untreatedDischarge | c_windTurbine | d_golf | e_newHousingTourism
  | f_protectedSpecies | g_geologicalSamples | h_excavationFillMining | i_newDrainage | j_intensiveFarming
  | l_hedgesWalls | m_intensiveLivestock | n_scrapDeposits | o_nonNativeSpecies | p_eucalyptus
  | q_burning | r_motorSports | s_lowOverflight | t_camping | u_motorNavigation | v_nightNavigation
  | x_fishingOutsideZPP | z_aquaculture | aa_hunting
  deriving DecidableEq, Repr

/-- Facts the exception clauses of art. 8 n.º 1 and the art. 9 items named in art. 8 n.º 2 depend on. -/
structure Req8 where
  item : Item8
  /-- c) supply of an existing building inside the RNLSAS -/
  privateSupplyExistingBuilding : Bool := false
  /-- f) action carried out by the RNLSAS for nature conservation -/
  byReserveForConservation : Bool := false
  /-- i) results from the specific interventions of art. 29 / 32 -/
  specificInterventionArt29or32 : Bool := false
  /-- q) emergency for fighting fires -/
  fireEmergency : Bool := false
  /-- s) surveillance, firefighting or rescue -/
  surveillanceFireRescue : Bool := false
  /-- u) urgency, rescue or inspection missions -/
  urgencyRescueInspection : Bool := false
  /-- art. 9 e): burn for forest-pest control or fire prevention -/
  pestOrPreventionBurn : Bool := false
  /-- art. 9 m): scientific study / monitoring with field work -/
  scientificFieldwork : Bool := false
  /-- art. 9 z): area of the holding per prédio rústico, m² -/
  holdingAreaM2 : Nat := 0
  /-- art. 9 ac): beach nourishment or dune reinforcement in coastal management -/
  coastalNourishment : Bool := false
  /-- art. 9 ad): conservation of threatened species -/
  threatenedSpeciesConservation : Bool := false
  /-- art. 9 ae): linked to scientific research, monitoring or environmental education -/
  researchMonitoringEducation : Bool := false

/-- Source: RCM 117/2007 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Whether the act is caught by the n.º 1 ban, after
the exceptions written into the items themselves (c, f, i, q, s, u). -/
def caughtByArt8n1 (r : Req8) : Bool :=
  match r.item with
  | .c_windTurbine => !r.privateSupplyExistingBuilding
  | .f_protectedSpecies => !r.byReserveForConservation
  | .i_newDrainage => !r.specificInterventionArt29or32
  | .q_burning => !r.fireEmergency
  | .s_lowOverflight => !r.surveillanceFireRescue
  | .u_motorNavigation => !r.urgencyRescueInspection
  | _ => true

/-- Source: RCM 117/2007 [anexo] art. 8 n.º 2 (vigor 1900-01-01). The act matches one of art. 9 e), m), z), ac), ad),
ae), which n.º 2 takes out of the n.º 1 ban (item mapping is a reading, see header). -/
def exceptedByArt8n2 (r : Req8) : Bool :=
  match r.item with
  | .q_burning => r.pestOrPreventionBurn
  | .f_protectedSpecies | .g_geologicalSamples => r.scientificFieldwork
  | .j_intensiveFarming => decide (r.holdingAreaM2 < oneHectareM2)
  | .h_excavationFillMining => r.coastalNourishment
  | .o_nonNativeSpecies => r.threatenedSpeciesConservation
  | .s_lowOverflight | .t_camping | .u_motorNavigation | .v_nightNavigation => r.researchMonitoringEducation
  | _ => false

/-- Source: RCM 117/2007 [anexo] art. 8 (vigor 1900-01-01). Outcome of art. 8: banned, or (if excepted under n.º 2)
subject to ICNB under art. 9, or not caught. -/
def art8Outcome (r : Req8) : Outcome :=
  if exceptedByArt8n2 r then .needsICNB
  else if caughtByArt8n1 r then .prohibited
  else .free

/-- An art. 8 n.º 2 exception never frees the act: it is moved to the art. 9 regime. -/
theorem art8_exception_lands_in_art9 (r : Req8) (h : exceptedByArt8n2 r = true) :
    art8Outcome r = .needsICNB := by simp [art8Outcome, h]

/-- Intensive farming: below 1 ha per prédio → ICNB; from exactly 1 ha → banned. -/
theorem intensive_farming_cliff :
    art8Outcome { item := .j_intensiveFarming, holdingAreaM2 := 9999 } = .needsICNB ∧
    art8Outcome { item := .j_intensiveFarming, holdingAreaM2 := 10000 } = .prohibited := by decide

/-- Night navigation in the lagoons is banned, unless linked to research, monitoring or education (art. 9 ae)). -/
theorem night_navigation (b : Bool) :
    art8Outcome { item := .v_nightNavigation, researchMonitoringEducation := b } =
      (if b then .needsICNB else .prohibited) := by cases b <;> rfl

/-- Golf, aquaculture and hunting have no exception at all. -/
theorem absolute_bans (r : Req8)
    (h : r.item = .d_golf ∨ r.item = .z_aquaculture ∨ r.item = .aa_hunting) :
    art8Outcome r = .prohibited := by
  rcases h with h | h | h <;> simp [art8Outcome, exceptedByArt8n2, caughtByArt8n1, h]

/-- Night window (art. 8 v), art. 38 n.º 6): from one hour after sunset to one hour before sunrise; minutes of day. -/
def isNight (sunsetMin sunriseMin tMin : Nat) : Bool :=
  decide (sunsetMin + 60 ≤ tMin) || decide (tMin + 60 ≤ sunriseMin)

/-- The items of art. 9 n.º 1 (letters a) to af)). `o` and `x` are identical in the text. -/
inductive Item9
  | a_landUseChange | b_newExtensiveFarm | c_soilOrCoverChange | d_forestry | e_controlledBurn | f_advertising
  | g_soundAmplification | h_organisedSports | i_streetVending | j_dredging | l_nativeReintroduction
  | m_fieldResearch | n_openingLagoonToSea | o_populationControl | p_construction | q_farmSupportStructures
  | r_vernacularHeritage | s_roads | t_infrastructure | u_groundwater | v_organisedFishing
  | x_populationControl | z_smallIntensiveFarming | aa_militaryCivilProtection | ab_commercialFilming
  | ac_beachNourishment | ad_nonNativeForConservation | ae_researchCampingOverflightNavigation
  | af_commercialMushrooms
  deriving DecidableEq, Repr

/-- Facts for the exception clauses inside the art. 9 items. -/
structure Req9 where
  item : Item9
  /-- b) only a change of ownership -/
  onlyOwnershipChange : Bool := false
  /-- c) previously authorized or in the farming/forestry typology at PORNLSAS approval -/
  previouslyAuthorizedOrTypology : Bool := false
  /-- d) firefighting or emergency for safety of persons and goods -/
  fireOrSafetyEmergency : Bool := false
  /-- f) Reserve signage or legally required -/
  reserveOrLegalSignage : Bool := false
  /-- p) simple conservation, repair or cleaning works -/
  simpleConservation : Bool := false
  /-- s) for maintenance works: liable to affect natural values negatively -/
  maintenanceAdverse : Bool := false
  /-- s) the work is only maintenance/conservation (not new road, widening or alteration) -/
  onlyMaintenance : Bool := false
  /-- z) holding area per prédio rústico, m² -/
  holdingAreaM2 : Nat := 0

/-- Source: RCM 117/2007 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Whether the act needs ICNB authorization or binding
opinion, after the exceptions written into the items (b, c, d, f, p, s, z). -/
def needsICNBArt9 (r : Req9) : Bool :=
  match r.item with
  | .b_newExtensiveFarm => !r.onlyOwnershipChange
  | .c_soilOrCoverChange => !r.previouslyAuthorizedOrTypology
  | .d_forestry => !r.fireOrSafetyEmergency
  | .f_advertising => !r.reserveOrLegalSignage
  | .p_construction => !r.simpleConservation
  | .s_roads => !r.onlyMaintenance || r.maintenanceAdverse
  | .z_smallIntensiveFarming => decide (r.holdingAreaM2 < oneHectareM2)
  | _ => true

/-! ## Land-use changes: art. 9 a), 17 n.º 1, 19 n.º 1, 39 n.º 3 -/

inductive Zone | partialII | complementaryI | other
  deriving DecidableEq, Repr

/-- Source: RCM 117/2007 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Partial protection type II: land-use change over 1 ha
needs ICNB. -/
def art17n1 (z : Zone) (areaM2 : Nat) : Bool := z == .partialII && decide (areaM2 > oneHectareM2)

/-- Source: RCM 117/2007 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Complementary protection type I: land-use change over
1 ha needs ICNB. -/
def art19n1 (z : Zone) (areaM2 : Nat) : Bool := z == .complementaryI && decide (areaM2 > oneHectareM2)

/-- Source: RCM 117/2007 [anexo] art. 39 n.º 3 (vigor 1900-01-01). Private land: any change of the current farming or
grazing regime over 1 ha needs ICNB. -/
def art39n3 (privateLand : Bool) (areaM2 : Nat) : Bool := privateLand && decide (areaM2 > oneHectareM2)

/-- Whether a land-use change needs ICNB under any of the four provisions. -/
def landUseChangeNeedsICNB (z : Zone) (privateLand : Bool) (areaM2 : Nat) : Bool :=
  needsICNBArt9 { item := .a_landUseChange } || art17n1 z areaM2 || art19n1 z areaM2 || art39n3 privateLand areaM2

/-- Art. 9 a) catches every land-use change, so the 1 ha thresholds never change the answer. -/
theorem art9a_subsumes_area_thresholds (z : Zone) (p : Bool) (a : Nat) :
    landUseChangeNeedsICNB z p a = true := by simp [landUseChangeNeedsICNB, needsICNBArt9]

/-! ## Art. 17 and 19 — specific provisions for the zones -/

/-- Source: RCM 117/2007 [anexo] art. 17 n.º 2 c) (vigor 1900-01-01). Last day for the tenant to give land-use
information after a formal ICNB request (30 days). -/
def art17InfoDeadline (request : Date) : Date := request.addDays 30

/-- Activities listed in art. 17 n.º 6 / 19 n.º 5. -/
inductive ZoneActivity | forestOps | accessNetwork | organisedTours
  deriving DecidableEq, Repr

structure ZoneReq where
  act : ZoneActivity
  /-- firefighting or emergency for safety of persons (19 n.º 5 a)) -/
  fireOrPersonEmergency : Bool := false
  /-- earth movement or removal/degradation of roadside vegetation (19 n.º 5 b)) -/
  earthOrVegetation : Bool := false

/-- Source: RCM 117/2007 [anexo] art. 17 n.º 6 (vigor 1900-01-01). Partial protection II: forestry operations, access
network works and organised tours always need ICNB. -/
def art17n6 (r : ZoneReq) : Bool := match r.act with
  | .forestOps | .accessNetwork | .organisedTours => true

/-- Source: RCM 117/2007 [anexo] art. 19 n.º 5 (vigor 1900-01-01). Complementary protection I: same list, but forestry
is exempt in fire/safety emergencies and access works only when they move earth or remove roadside vegetation. -/
def art19n5 (r : ZoneReq) : Bool := match r.act with
  | .forestOps => !r.fireOrPersonEmergency
  | .accessNetwork => r.earthOrVegetation
  | .organisedTours => true

/-- The complementary-I list is never stricter than the partial-II list, and is strictly laxer in some cases. -/
theorem art19n5_le_art17n6 (r : ZoneReq) : art19n5 r = true → art17n6 r = true := by
  cases h : r.act <;> simp [art17n6, h]

theorem art19n5_strictly_laxer :
    art17n6 { act := .accessNetwork } = true ∧ art19n5 { act := .accessNetwork } = false := by decide

/-- Source: RCM 117/2007 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Latest date for subjecting State-owned farming,
grazing and forestry in complementary-I areas to the chapter III interventions (two years from an input start date). -/
def art19n2Deadline (start : Date) : Date := addYears start 2

/-! ## Art. 41 — works on existing buildings (and art. 17 n.º 5, 19 n.º 4) -/

inductive WorkKind | newBuilding | reconstruction | alteration | conservation | extension
  deriving DecidableEq, Repr

/-- Source: RCM 117/2007 [anexo] art. 41 n.º 1 (vigor 1900-01-01). Largest permitted increase of the footprint (m²):
at most 50 % of the initial footprint and at most 200 m². -/
def maxIncreaseM2 (initialM2 : Nat) : Nat := min (initialM2 / 2) 200

/-- Source: RCM 117/2007 [anexo] art. 41 n.º 1, 9 (vigor 1900-01-01). Works on an existing building: ICNB authorization,
increase within the art. 41 n.º 1 caps, and no extension within 10 years of a previously authorized one. -/
def art41WorksOk (kind : WorkKind) (icnbAuthorized : Bool) (initialM2 increaseM2 : Nat)
    (lastExtensionAuth : Option Date) (today : Date) : Bool :=
  icnbAuthorized && decide (increaseM2 * 2 ≤ initialM2) && decide (increaseM2 ≤ 200) &&
    (kind != .extension ||
      match lastExtensionAuth with
      | none => true
      | some d => decide (addYears d 10 ≤ today))

/-- Source: RCM 117/2007 [anexo] art. 17 n.º 5 (vigor 1900-01-01). In partial protection II only reconstruction,
extension, alteration or conservation of existing buildings, under art. 41, are allowed. -/
def art17n5WorksOk (kind : WorkKind) (existing icnbAuthorized : Bool) (initialM2 increaseM2 : Nat)
    (lastExtensionAuth : Option Date) (today : Date) : Bool :=
  kind != .newBuilding && existing && art41WorksOk kind icnbAuthorized initialM2 increaseM2 lastExtensionAuth today

/-- Source: RCM 117/2007 [anexo] art. 19 n.º 4 (vigor 1900-01-01). In complementary protection I, works on existing
buildings are allowed under art. 41 (permissive clause; see header). -/
def art19n4WorksOk (kind : WorkKind) (existing icnbAuthorized : Bool) (initialM2 increaseM2 : Nat)
    (lastExtensionAuth : Option Date) (today : Date) : Bool :=
  existing && kind != .newBuilding &&
    art41WorksOk kind icnbAuthorized initialM2 increaseM2 lastExtensionAuth today

/-- The 50 % cap binds up to an initial footprint of 400 m² (and 401 m²); above that the 200 m² cap binds. -/
theorem maxIncrease_switch (a : Nat) :
    (a ≤ 401 → maxIncreaseM2 a = a / 2) ∧ (400 ≤ a → maxIncreaseM2 a = 200) := by
  unfold maxIncreaseM2; constructor <;> intro h <;> omega

/-- `maxIncreaseM2` is exactly the art. 41 n.º 1 area test. -/
theorem maxIncrease_exact (a i : Nat) : (i * 2 ≤ a ∧ i ≤ 200) ↔ i ≤ maxIncreaseM2 a := by
  unfold maxIncreaseM2; omega

/-- Source: RCM 117/2007 [anexo] art. 41 n.º 3, 4 (vigor 1900-01-01). Walls at most 1.2 m high, fences at most 1.5 m
(heights in cm). -/
def wallOk (heightCm : Nat) : Bool := decide (heightCm ≤ 120)

/-- Source: RCM 117/2007 [anexo] art. 41 n.º 4 (vigor 1900-01-01). Fences of treated wood (optionally with wire mesh),
at most 1.5 m high. -/
def fenceOk (treatedWood : Bool) (heightCm : Nat) : Bool := treatedWood && decide (heightCm ≤ 150)

/-! ## Art. 38 — fishing -/

inductive Water | santoAndreZPP | santoAndreOutsideZPP | sancha | watercourse | ditch
  deriving DecidableEq, Repr

inductive FishingKind | commercial | recreational
  deriving DecidableEq, Repr

/-- Source: RCM 117/2007 [anexo] art. 38 n.º 1, 3, 4, 5, 6 (vigor 1900-01-01). Whether fishing is allowed: commercial
only in the lagoa de Santo André (n.º 1, and inside the ZPP by art. 8 x)), boats entering through the designated
points (n.º 3); recreational only in the ZPP (n.º 4, 5); never at night (n.º 6). -/
def fishingAllowed (k : FishingKind) (w : Water) (night byBoat viaDesignatedAccess : Bool) : Bool :=
  !night &&
  match k with
  | .commercial => w == .santoAndreZPP && (!byBoat || viaDesignatedAccess)
  | .recreational => w == .santoAndreZPP

/-- Source: RCM 117/2007 [anexo] art. 8 n.º 1 x) (vigor 1900-01-01). Art. 8 x) alone: any fishing outside the ZPP is
banned. -/
def art8xAllows (w : Water) : Bool := w == .santoAndreZPP

/-- Both kinds of fishing are confined to the same zone; art. 38 n.º 4 adds nothing to art. 8 x). -/
theorem fishing_zones_same_for_both_kinds (k : FishingKind) (w : Water) :
    fishingAllowed k w false false false = art8xAllows w := by
  cases k <;> cases w <;> rfl

/-- No fishing at night, whatever the kind or place. -/
theorem no_night_fishing (k : FishingKind) (w : Water) (b v : Bool) :
    fishingAllowed k w true b v = false := rfl

/-! ## Art. 43 — sports and recreation -/

/-- Source: RCM 117/2007 [anexo] art. 43 n.º 1 (vigor 1900-01-01). Last day for ICNB to publish the carta de desporto
de natureza: two years from the entry into force of the Regulamento (input). -/
def cartaDesportoDeadline (entryIntoForce : Date) : Date := addYears entryIntoForce 2

structure GroupEventRequest where
  activityPeriodObjectives : Bool
  expectedParticipants : Bool
  sitesOnMaps : Bool
  publicAndParking : Bool

/-- Source: RCM 117/2007 [anexo] art. 43 n.º 2, 3 (vigor 1900-01-01). A competition / group recreational event may go
ahead only if the request states all four elements and the binding ICNB opinion is favourable. -/
def groupEventOk (r : GroupEventRequest) (icnbFavourable : Bool) : Bool :=
  r.activityPeriodObjectives && r.expectedParticipants && r.sitesOnMaps && r.publicAndParking && icnbFavourable

/-! ## Art. 53 and 60 — marine area -/

/-- Source: RCM 117/2007 [anexo] art. 53 n.º 2 (vigor 1900-01-01). Point at `distM` metres from the high-water line is
in the partial protection area: within a quarter mile, and not adjacent to the Monte Velho, Fonte do Cortiço or Costa
de Santo André beaches. -/
def inPartialProtection (quarterMileM distM : Nat) (adjacentToExcludedBeach : Bool) : Bool :=
  decide (distM ≤ quarterMileM) && !adjacentToExcludedBeach

/-- Source: RCM 117/2007 [anexo] art. 60 (vigor 1900-01-01). Boats may pass parallel to the beach at more than a
quarter mile from the coast. -/
def passageAllowed (quarterMileM distM : Nat) (parallel : Bool) : Bool :=
  parallel && decide (distM > quarterMileM)

/-- Art. 60 passage is always outside the art. 53 strip (same baseline reading). -/
theorem art60_passage_outside_art53_strip (q d : Nat) (p e : Bool) :
    passageAllowed q d p = true → inPartialProtection q d e = false := by
  simp [passageAllowed, inPartialProtection]; omega

/-! ## Art. 66 — authorizations and opinions -/

/-- Source: RCM 117/2007 [anexo] art. 66 n.º 3 (vigor 1900-01-01). Last day for ICNB to issue an authorization or
opinion: 45 days, unless a special provision sets another period. -/
def icnbDecisionDeadline (filed : Date) (specialDays : Option Nat) : Date :=
  filed.addDays (specialDays.getD 45)

/-- Source: RCM 117/2007 [anexo] art. 66 n.º 4 (vigor 1900-01-01). An ICNB authorization/opinion lapses two years after
issue, unless the competent licensing took place within those two years. -/
def icnbActValid (issued today : Date) (licensedOn : Option Date) : Bool :=
  decide (today < addYears issued 2) ||
    match licensedOn with
    | some l => decide (l < addYears issued 2)
    | none => false

/-- Without licensing, an authorization issued on 2024-03-01 is dead on 2026-03-01. -/
theorem icnb_lapse_example :
    icnbActValid ⟨2024, 3, 1⟩ ⟨2026, 2, 28⟩ none = true ∧
    icnbActValid ⟨2024, 3, 1⟩ ⟨2026, 3, 1⟩ none = false ∧
    icnbActValid ⟨2024, 3, 1⟩ ⟨2030, 1, 1⟩ (some ⟨2025, 6, 1⟩) = true := by decide

end Law.Acts.RCM_117_2007.P007
