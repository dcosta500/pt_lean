import Law.Common

/-!
# RCM 11-B/2011 — Regulamento do POPNSACV (Parque Natural do Sudoeste Alentejano e Costa Vicentina), batch 013

## Articles formalized ([corpo])
4 (definitions with metric content: marine area, orla costeira, zona costeira, removable construction),
8 (acts banned in protection areas, incl. industrial thresholds and overflight ceiling),
9 (acts subject to ICNB parecer / authorisation / comunicação prévia, 40-day tacit admission),
21 (protecção complementar tipo II: parecer / authorisation, 5 cv wells, wind farms),
46 (Perímetro de Rega do Mira: storage, fences, stocking, drainage, greenhouses, orchards, rotation area,
agricultural buildings, dwelling extension, 50 m pond buffer, transition period),
49 (forestry: afforestation by zone, slope 35 %, resinous patches 5 ha, cuts, timing),
52 (carta de desporto de natureza deadline, authorisation of activities outside it),
55 (buildings: parecer, area / floors / facade caps by zone, taipa/adobe bonus, aquaculture tiers, golf).
Art. 5 is triaged (reference-only).

## Units and modelling choices
* Lengths in cm, areas in m² (`ha = 10 000 m²`), slopes in whole percent, altitude in feet, power in kVA / cv.
  Livestock density in hundredths of CN.
* Judgments ("adequada", "justificada", "necessidade comprovada", ICNB favourable parecer) are Bool inputs.
* Art. 9 n.º 4: the 40 "dias" are counted in whatever unit the general procedural regime gives; the day index
  is an input (day 1 = first day of the period). Art. 46 n.º 3 m): working days elapsed are an input.
* Art. 46 n.º 3 h) "malha não pode ser inferior à malha com 15 cm/20 cm": both mesh sides compared.
  d) "excepto no caso de depósitos de fertirrega ...": read as lifting the whole storage condition for such tanks.
* Art. 46 n.º 5 a) ii) indices read as maxima on the farm area (implantation ≤ 0,005, sealed ≤ 0,01).
* Art. 49 n.º 2 parecer read as needing to be favourable (or a PGF with a favourable parecer); n.º 9 c) is then
  redundant (noted).
* Art. 52 n.º 3: main reading "not in the carta AND (outside urban areas OR off trails in protecção complementar)";
  the alternative grouping is encoded and `art52_readings_differ` gives the cases where they part.
* Art. 55 n.º 7 b) i) "ampliação até 50 % da área existente, desde que não exceda 150 m2": the 150 m² is read as
  a cap on the total area after the works.

## Findings
* `art55_bonus_readings_differ` (wrong reference): art. 55 n.º 9 grants the 10 % taipa/adobe bonus
  to the areas «referidas na subalínea i) da alínea b) do n.º 8 e na subalínea i) da alínea b) do
  número anterior». For n.º 9 the «número anterior» is n.º 8 again, so the text cites n.º 8 twice
  and leaves n.º 7 out. Only the wrong reference is claimed. The «e» joins two areas, and the only
  other «Área de construção máxima» of a subalínea i) of an alínea b) is that of n.º 7 b) i) (150
  m²), so the bonus also reaches those dwellings, in protecção parcial tipo II.

## Notes (not findings)
* Art. 8 c) bans type 2 plants with "> 50 trabalhadores OU > 250 kVA"; art. 9 n.º 1 u) puts under parecer type 2
  plants with "≤ 50 OU ≤ 250 kVA". The two sets overlap (e.g. 60 workers, 100 kVA: `industry_overlap`); the
  complement would need "e". Inside protection areas the ban governs, so nothing changes in practice.
* Art. 55 n.º 10 aquaculture tiers: "entre os 2,50 ha e os 7 ha" / "entre os 7 ha e os 15 ha". Neither a uniformly
  inclusive nor a uniformly exclusive reading of "entre" gives one tier at 7 ha (`aquaculture_7ha_no_uniform_reading`);
  the half-open reading (2,5 < a ≤ 7, 7 < a ≤ 15) partitions cleanly (`aquaculture_halfopen_partition`).
* Art. 46 n.º 3 q) refers to free areas of "subalínea vi) da alínea n)" and "subalínea iii) da alínea o)"; the free
  areas are in o) vi) and p) iii) (lettering shifted by one). Since o) vi) and p) iii) already allow the free
  areas to be cultivated, the slip changes nothing.
* Art. 49: a native resinous stand of 10 ha contiguous on a gentle slope fits n.º 8 (protecção parcial II) but not
  n.º 9 b) (protecção complementar), an inversion of the protection gradient (`resinous_inversion`); it is
  mitigated by the n.º 2 parecer, so only noted.
* Art. 46 n.º 15: long-lived investments existing at entry into force adapt only on alteration / reinstallation,
  so the 5-year transition never binds them (`longlived_never_forced`).
* Art. 46 n.º 5 a): crossing 5 ha moves the cap from 100 m² construction to the index regime
  (`agri_building_cliff_5ha`); dwelling extension under n.º 5 c) is at most 66 m² (`dwelling_extension_le_66`).

## Left out
Art. 4 b), d) (purely geographic delimitations), art. 9 n.º 5 / 21 n.º 4 (discretionary environmental assessment),
art. 46 n.º 1, 2, 6, 11–13 (scope, objectives, legal nature of wind screens, programmes), n.º 3
a)–c), f), g), l), o) ix), r) (qualitative duties, removable crossings and removal of greenhouses,
an exemption from the parecer) and
n.º 7, 8, 10 (references to arts. 15, 17 and 21), art. 49 n.º 1 and 3 (objectives), art. 52 n.º 2,
4–7 (competences), art. 55 n.º 11 (reference) and n.º 12 (parecer for a change of use). Art. 55
n.º 2 a)–h) are taken as one Bool each (all judgments).
-/

namespace Law.Acts.RCM_11_B_2011.P013

open Law

/-- One hectare in m². -/
def ha : Nat := 10000

/-! ## Art. 4 — definitions -/

/-- Source: RCM 11-B/2011 [corpo] art. 4 a) (vigor 1900-01-01). Sports, recreational or cultural activity: organised regime and not nature tourism. -/
def isSportsRecCultural (organised natureTourism : Bool) : Bool := organised && !natureTourism

/-- Source: RCM 11-B/2011 [corpo] art. 4 c) (vigor 1900-01-01). Marine area: seaward, within 2 km of the nearest baseline point, inside the São Torpes–Burgau stretch. -/
def inMarineArea (seaward withinStretch : Bool) (distBaseline_m : Nat) : Bool :=
  seaward && withinStretch && distBaseline_m ≤ 2000

/-- Source: RCM 11-B/2011 [corpo] art. 4 e) (vigor 1900-01-01). Removable or light construction: light/prefab, easily removed, no soil sealing, no concrete foundations. -/
def isRemovableLight (lightOrPrefab easyRemoval sealsSoil concreteFoundations : Bool) : Bool :=
  lightOrPrefab && easyRemoval && !sealsSoil && !concreteFoundations

/-- Source: RCM 11-B/2011 [corpo] art. 4 f) (vigor 1900-01-01). Existing construction: legal building whose state allows identifying area and volume. -/
def isExistingConstruction (legal identifiable : Bool) : Bool := legal && identifiable

/-- Source: RCM 11-B/2011 [corpo] art. 4 g) (vigor 1900-01-01). Orla costeira: landward up to 500 m from the margin; seaward down to the 30 m isobath. -/
def inOrlaCosteira (landward : Bool) (distFromMargin_m depth_m : Nat) : Bool :=
  if landward then distFromMargin_m ≤ 500 else depth_m ≤ 30

/-- Source: RCM 11-B/2011 [corpo] art. 4 h) (vigor 1900-01-01). Zona costeira: landward 2 km from the máxima preia-mar line; seaward up to the limit of territorial waters. -/
def inZonaCosteira (landward : Bool) (distFromHighTide_m : Nat) (withinTerritorialWaters : Bool) : Bool :=
  if landward then distFromHighTide_m ≤ 2000 else withinTerritorialWaters

/-! ## Art. 8 — banned acts in protection areas -/

inductive IndustrialType | t1 | t2 | t3
  deriving DecidableEq, Repr

inductive FlightException | none | emergency | scientificAuthorised | forestProtection | agriPRMOutsideNesting
  deriving DecidableEq, Repr

/-- Source: RCM 11-B/2011 [corpo] art. 8 c) (vigor 1900-01-01). Industrial ban: every type 1; type 2 with more than 50 workers or more than 250 kVA. -/
def industryBanned8 : IndustrialType → Nat → Nat → Bool
  | .t1, _, _ => true
  | .t2, w, kva => decide (w > 50) || decide (kva > 250)
  | .t3, _, _ => false

/-- Source: RCM 11-B/2011 [corpo] art. 8 p) (vigor 1900-01-01). Overflight below 1 000 ft is banned, save the Sines aerodrome corridor and the listed flights. -/
def overflightBanned (alt_ft : Nat) (sinesCorridor : Bool) (e : FlightException) : Bool :=
  decide (alt_ft < 1000) && !sinesCorridor && (match e with | .none => true | _ => false)

/-- Source: RCM 11-B/2011 [corpo] art. 8 s) (vigor 1900-01-01). Hunting banned outside the ordered regime, or outside sunrise–sunset unless the big-game rules allow it. -/
def huntingBanned (ordered daylight bigGameNightRule : Bool) : Bool :=
  !ordered || (!daylight && !bigGameNightRule)

/-- The acts listed in art. 8, each with the exception flags the text gives. -/
inductive Act8
  | protectedSpeciesTake (conservationOrScienceByICNB : Bool)          -- a)
  | nonIndigenousIntro (legalException : Bool)                         -- b)
  | industry (t : IndustrialType) (workers kva : Nat)                  -- c)
  | pipelineCablewayLift                                               -- d)
  | intensiveGreenhouse (inPRMArea : Bool)                             -- e)
  | landlessLivestock                                                  -- f)
  | untreatedDischarge                                                 -- g)
  | wasteFacility (uncontaminatedSedimentsOrRegulationCase : Bool)     -- h)
  | dumpingOutsideLegalSites                                           -- i)
  | aggregateExtractionOutsideLicensed                                 -- j)
  | excavationFillMining (duneWorksPOOCOrRegulationWorks : Bool)       -- l)
  | newFastGrowingForest                                               -- m)
  | geologicalSampling (scientificAuthorised : Bool)                   -- n)
  | motorVehicleOffSigned (exemptMissionOrAgriForestOrFire : Bool)     -- o)
  | overflight (alt_ft : Nat) (sinesCorridor : Bool) (e : FlightException) -- p)
  | motorCompetition (expresslyAdmitted : Bool)                        -- q)
  | campingOutsideSites                                                -- r)
  | hunting (ordered daylight bigGameNightRule : Bool)                 -- s)

/-- Source: RCM 11-B/2011 [corpo] art. 8 (vigor 1900-01-01). Whether an act is banned in the land area of the Park; the ban applies only in areas under a protection regime. -/
def banned8 (inProtectionArea : Bool) (a : Act8) : Bool :=
  inProtectionArea && match a with
  | .protectedSpeciesTake ex => !ex
  | .nonIndigenousIntro ex => !ex
  | .industry t w k => industryBanned8 t w k
  | .pipelineCablewayLift => true
  | .intensiveGreenhouse prm => !prm
  | .landlessLivestock => true
  | .untreatedDischarge => true
  | .wasteFacility ex => !ex
  | .dumpingOutsideLegalSites => true
  | .aggregateExtractionOutsideLicensed => true
  | .excavationFillMining ex => !ex
  | .newFastGrowingForest => true
  | .geologicalSampling ex => !ex
  | .motorVehicleOffSigned ex => !ex
  | .overflight alt c e => overflightBanned alt c e
  | .motorCompetition ex => !ex
  | .campingOutsideSites => true
  | .hunting o d b => huntingBanned o d b

/-! ## Art. 9 — conditioned acts -/

/-- Source: RCM 11-B/2011 [corpo] art. 9 n.º 1 u) (vigor 1900-01-01). Parecer for type 2 plants with ≤ 50 workers or ≤ 250 kVA, and type 3, except local production and crafts. -/
def industryNeedsParecer9 (t : IndustrialType) (w kva : Nat) (localOrCraft : Bool) : Bool :=
  !localOrCraft && match t with
  | .t1 => false
  | .t2 => decide (w ≤ 50) || decide (kva ≤ 250)
  | .t3 => true

/-- Acts of art. 9 n.º 1 (ICNB parecer, land area, outside urban perimeters), with their exception flags. -/
inductive Act9p
  | allotmentOrWorks                                       -- a)
  | estrutura (normalAgriForestOrArts45_46 : Bool)         -- b)
  | aerodromeHeliport                                      -- c)
  | golfCourse                                             -- d)
  | marineCulture                                          -- e)
  | roadAccess (maintenanceWithoutPlatformChange : Bool)   -- f)
  | railAccess                                             -- g)
  | infrastructure (prmWorksOrEmergency : Bool)            -- h)
  | weirOrDam                                              -- i)
  | drainageDitch (arts45_46 : Bool)                       -- j)
  | watercourseCleaning (emergency : Bool)                 -- l)
  | dredgedDeposit                                         -- m)
  | sludgeOnFarmland                                       -- n)
  | newIntensiveAgri (inPRMAgriArea : Bool)                -- o)
  | soilOrCoverChange (normalManagement : Bool)            -- p)
  | huntingManagement                                      -- q)
  | forestOperation (pgfWithFavourableParecer : Bool)      -- r)
  | fire (designatedInfraOrPestOrPreventionOrEmergency : Bool) -- s)
  | natureTourismOrTouristDev (inCarta : Bool)             -- t)
  | industry (t : IndustrialType) (w kva : Nat) (localOrCraft : Bool) -- u)

/-- Source: RCM 11-B/2011 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Whether the act needs an ICNB parecer (land area, outside urban perimeters). -/
def needsParecer9 (outsideUrban : Bool) (a : Act9p) : Bool :=
  outsideUrban && match a with
  | .allotmentOrWorks => true
  | .estrutura ex => !ex
  | .aerodromeHeliport => true
  | .golfCourse => true
  | .marineCulture => true
  | .roadAccess ex => !ex
  | .railAccess => true
  | .infrastructure ex => !ex
  | .weirOrDam => true
  | .drainageDitch ex => !ex
  | .watercourseCleaning ex => !ex
  | .dredgedDeposit => true
  | .sludgeOnFarmland => true
  | .newIntensiveAgri ex => !ex
  | .soilOrCoverChange ex => !ex
  | .huntingManagement => true
  | .forestOperation ex => !ex
  | .fire ex => !ex
  | .natureTourismOrTouristDev c => !c
  | .industry t w k l => industryNeedsParecer9 t w k l

/-- Acts of art. 9 n.º 2 (ICNB authorisation, Park area, outside urban perimeters). -/
inductive Act9a
  | scrubOrHedgeOrRiparianCut (inPartialProtection forestInstrumentOrDL124 : Bool) -- a)
  | signage (legalOrMunicipal : Bool)                                -- b)
  | fence (meshBelowSheepMesh : Bool) (height_cm : Nat) (inPRMAgriArea : Bool) -- c)
  | organisedSportsOffRoads (existingEquipment inCarta : Bool)       -- d)
  | researchWithCaptureOrKill                                        -- e)
  | wildlifePhoto (motionDetectorOrBait : Bool)                      -- f)
  | noisyActivity (traditionalException : Bool)                      -- g)
  | militaryOrCivilProtectionExercise                                -- h)
  | explosives                                                       -- i)
  | pyrotechnics                                                     -- j)

/-- Source: RCM 11-B/2011 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Whether the act needs ICNB authorisation; c) fences need it when mesh is finer than sheep mesh and height exceeds 1,5 m, outside the PRM agricultural area (arts. 45–46 govern there). -/
def needsAuth9 (outsideUrban : Bool) (a : Act9a) : Bool :=
  outsideUrban && match a with
  | .scrubOrHedgeOrRiparianCut pp ex => pp && !ex
  | .signage ex => !ex
  | .fence fine h prm => fine && decide (h > 150) && !prm
  | .organisedSportsOffRoads eq c => !eq && !c
  | .researchWithCaptureOrKill => true
  | .wildlifePhoto m => m
  | .noisyActivity ex => !ex
  | .militaryOrCivilProtectionExercise => true
  | .explosives => true
  | .pyrotechnics => true

inductive CommStatus | pending | rejected | admitted
  deriving DecidableEq, Repr

/-- Source: RCM 11-B/2011 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Works of minor urban relevance (RJUE) need prior communication to ICNB. -/
def needsPriorCommunication (minorRelevanceWorks : Bool) : Bool := minorRelevanceWorks

/-- Source: RCM 11-B/2011 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Status of the prior communication on day `day` of the period: rejection must be notified within 40 days; otherwise it counts as admitted and works may start. -/
def commStatus (rejectionNotifiedDay : Option Nat) (day : Nat) : CommStatus :=
  match rejectionNotifiedDay with
  | some r => if r ≤ 40 ∧ r ≤ day then .rejected else if day > 40 then .admitted else .pending
  | none => if day > 40 then .admitted else .pending

/-- A rejection notified after the 40th day does not prevent tacit admission. -/
theorem late_rejection_ineffective (r day : Nat) (hr : r > 40) (hd : day > 40) :
    commStatus (some r) day = .admitted := by
  simp only [commStatus]
  have : ¬ (r ≤ 40 ∧ r ≤ day) := by omega
  simp [this, hd]

/-- The ban (art. 8 c)) and the parecer list (art. 9 n.º 1 u)) overlap for type 2 plants. -/
theorem industry_overlap :
    industryBanned8 .t2 60 100 = true ∧ industryNeedsParecer9 .t2 60 100 false = true := by decide

/-- No type 2 plant falls through both lists. -/
theorem industry_no_gap (w kva : Nat) :
    industryBanned8 .t2 w kva = true ∨ industryNeedsParecer9 .t2 w kva false = true := by
  simp only [industryBanned8, industryNeedsParecer9]
  by_cases h : w > 50 <;> simp [h] <;> omega

/-! ## Art. 21 — protecção complementar do tipo II -/

inductive Regime | free | parecer | authorisation
  deriving DecidableEq, Repr

inductive Act21
  | agriForest | hunting | roadOpeningOrWidening | buildingWorks | golfCourse | windFarm
  | wellOrBorehole (power_cv : Nat) | earthMoving
  | organisedSportsRec | natureTourism (motorised : Bool)

/-- Source: RCM 11-B/2011 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Wind turbines: parecer can be favourable only with adequate location by bird-migration study, off the migratory route and within carrying capacity. -/
def windParecerCanBeFavourable (studyShowsAdequate offMigratoryRoute withinCapacity : Bool) : Bool :=
  studyShowsAdequate && offMigratoryRoute && withinCapacity

/-- Source: RCM 11-B/2011 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Regime in protecção complementar II (parecer list n.º 1, authorisation list n.º 2, both without prejudice to art. 9); not applicable in the PRM specific area (n.º 3). Wells need parecer only above 5 cv. -/
def regime21 (inPRMArea : Bool) (a : Act21) : Regime :=
  if inPRMArea then .free else
  match a with
  | .agriForest | .hunting | .roadOpeningOrWidening | .buildingWorks | .golfCourse | .windFarm
  | .earthMoving => .parecer
  | .wellOrBorehole p => if p > 5 then .parecer else .free
  | .organisedSportsRec => .authorisation
  | .natureTourism m => if m then .authorisation else .free

/-- Wells: the art. 21 parecer is triggered strictly above 5 cv. -/
theorem well_threshold (p : Nat) : regime21 false (.wellOrBorehole p) = .parecer ↔ p > 5 := by
  simp only [regime21]; by_cases h : p > 5 <;> simp [h]

/-! ## Art. 46 — Perímetro de Rega do Mira -/

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 3 d) (vigor 1900-01-01). Fertiliser / plant-protection storage: sheltered, dry, ventilated, no direct sun, sealed floor and more than 10 m from water lines, ditches, wells or springs; fertigation tanks with leak protection excepted. -/
def storageOK (sheltered dry ventilated noDirectSun sealedFloor : Bool) (distWater_cm : Nat)
    (fertigationTankWithLeakProtection : Bool) : Bool :=
  fertigationTankWithLeakProtection ||
    (sheltered && dry && ventilated && noDirectSun && sealedFloor && decide (distWater_cm > 1000))

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 3 e) (vigor 1900-01-01). Riparian strip to be kept: 5 m from each margin (or from the top of the bank). -/
def inRiparianStrip (distFromMarginOrTop_cm : Nat) : Bool := distFromMarginOrTop_cm ≤ 500

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 4 (vigor 1900-01-01). Derogation to n.º 3 h), i), j), o) i)–vi) and p): sustainable, energy-efficient farm using best available techniques, after environmental assessment, authorised by ICNB. -/
def derogation46 (sustainable efficient bestTechniques assessmentDone icnbAuthorises : Bool) : Bool :=
  sustainable && efficient && bestTechniques && assessmentDone && icnbAuthorises

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 3 h) (vigor 1900-01-01). Fences (with i)): height ≤ 1,8 m and mesh not finer than 15 cm × 20 cm unless near social areas or required by the process; no barbed wire on new fences except for livestock. -/
def fenceOK46 (derog : Bool) (height_cm meshW_cm meshH_cm : Nat)
    (socialOrProcessNeed newFence barbed forLivestock : Bool) : Bool :=
  (derog || socialOrProcessNeed || (decide (height_cm ≤ 180) && decide (meshW_cm ≥ 15) && decide (meshH_cm ≥ 20))) &&
  (derog || !newFence || !barbed || forLivestock)

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 3 j) (vigor 1900-01-01). Stocking ≤ 2 CN per ha of forage area (cn100 = CN × 100), except grouping centres and farms existing at entry into force. -/
def stockingOK (derog groupingCentreOrExisting : Bool) (cn100 sf_m2 : Nat) : Bool :=
  derog || groupingCentreOrExisting || decide (cn100 * 10000 ≤ 200 * sf_m2)

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 3 m) (vigor 1900-01-01). Field drains at most 1,0 m deep unless the PRM concessionaire authorises (after ICNB consultation). -/
def drainDepthOK (depth_cm : Nat) (concessionaireAuthorised : Bool) : Bool :=
  decide (depth_cm ≤ 100) || concessionaireAuthorised

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 3 m) (vigor 1900-01-01). ICNB must answer the consultation within 20 working days. -/
def icnbDrainReplyOnTime (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 20

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 3 n) (vigor 1900-01-01). Chemical soil disinfection only with no technical alternative certified this year, an annual ICNB parecer and a farm use plan. -/
def soilDisinfectionOK (noAlternativeCertifiedThisYear annualParecer usePlan : Bool) : Bool :=
  noAlternativeCertifiedThisYear && annualParecer && usePlan

structure GreenhouseBlock where
  height_cm : Nat
  length_cm : Nat
  area_m2 : Nat
  gapToOtherBlocks_cm : Nat
  roadBoundary : Bool        -- the plot boundary is a national or municipal road
  gapToRoad_cm : Nat
  stormwaterSystem : Bool
  dischargesDrainage : Bool  -- discharges substrate drainage into water lines or soil

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 3 o) (vigor 1900-01-01). Greenhouse block: height 6 m, length 400 m, block 5 ha, 20 m between blocks, 10 m from a road boundary (i–v, derogable), stormwater system and no drainage discharge (vii–viii, not derogable). -/
def blockOK (derog : Bool) (b : GreenhouseBlock) : Bool :=
  (derog || (decide (b.height_cm ≤ 600) && decide (b.length_cm ≤ 40000) && decide (b.area_m2 ≤ 5 * ha) &&
    decide (b.gapToOtherBlocks_cm ≥ 2000) && (!b.roadBoundary || decide (b.gapToRoad_cm ≥ 1000)))) &&
  b.stormwaterSystem && !b.dischargesDrainage

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 3 o) vi) (vigor 1900-01-01). Farm greenhouses: every block OK and free area at least equal to the greenhouse area (derogable). -/
def farmGreenhousesOK (derog : Bool) (blocks : List GreenhouseBlock) (free_m2 : Nat) : Bool :=
  blocks.all (blockOK derog) && (derog || decide (free_m2 ≥ (blocks.map (·.area_m2)).sum))

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 3 o) x) (vigor 1900-01-01). Greenhouses may not exceed 30 % of the total PRM area (not derogable). -/
def prmGreenhouseCapOK (totalGreenhouse_m2 prm_m2 : Nat) : Bool :=
  totalGreenhouse_m2 * 100 ≤ 30 * prm_m2

inductive CoverKind | orchard | protectedCrop
  deriving DecidableEq, Repr

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 3 p) (vigor 1900-01-01). Orchards / protected crops: contiguous area ≤ 20 ha / 15 ha, 15 m between areas, free area ≥ 20 % of the occupied area (derogable). -/
def coverOK (derog : Bool) (k : CoverKind) (maxContiguous_m2 gap_cm free_m2 occupied_m2 : Nat) : Bool :=
  derog || (decide (maxContiguous_m2 ≤ (match k with | .orchard => 20 * ha | .protectedCrop => 15 * ha)) &&
    decide (gap_cm ≥ 1500) && decide (free_m2 * 100 ≥ 20 * occupied_m2))

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 3 q) (vigor 1900-01-01). Horticulture/ornamentals over 10 ha: an area of 20 % of it under soil-improving, pest-preventing, wildlife or fallow use. -/
def rotationAreaOK (horti_m2 improving_m2 : Nat) : Bool :=
  decide (horti_m2 ≤ 10 * ha) || decide (improving_m2 * 100 ≥ 20 * horti_m2)

/-- Cliff at 10 ha: nothing required at exactly 10 ha, more than 2 ha just above. -/
theorem rotation_cliff : rotationAreaOK 100000 0 = true ∧ rotationAreaOK 100001 20000 = false := by decide

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 5 a) (vigor 1900-01-01). Agricultural support building: farms ≤ 5 ha → 100 m² construction; > 5 ha → 3 000 m², implantation index 0,005, sealing index 0,01; height ≤ 6,5 m save technical installations. -/
def agriBuildingOK (farm_m2 construction_m2 implant_m2 sealed_m2 height_cm : Nat)
    (justifiedByOwnProduction technicalException : Bool) : Bool :=
  justifiedByOwnProduction &&
  (if farm_m2 ≤ 5 * ha then decide (construction_m2 ≤ 100)
   else decide (construction_m2 ≤ 3000) && decide (implant_m2 * 1000 ≤ 5 * farm_m2) &&
     decide (sealed_m2 * 100 ≤ farm_m2)) &&
  (decide (height_cm ≤ 650) || technicalException)

/-- Crossing 5 ha by one m² lets a 250 m² single-storey building through that is refused at exactly 5 ha. -/
theorem agri_building_cliff_5ha :
    agriBuildingOK 50000 250 250 250 400 true false = false ∧
    agriBuildingOK 50001 250 250 250 400 true false = true := by decide

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 5 b) (vigor 1900-01-01). Housing for temporary farm workers: removable/light construction under a written commitment (farm, concessionaire, ICNB) fixing the period of use. -/
def seasonalHousingOK (seasonalityJustifies removableLight writtenCommitment : Bool) : Bool :=
  seasonalityJustifies && removableLight && writtenCommitment

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 5 c) (vigor 1900-01-01). Dwelling works for the principal farmer: total implantation ≤ 200 m², extension ≤ 50 % of existing, licensed, justified; d) no new extension within 10 years of an authorisation. -/
def dwellingExtensionOK (existing_m2 extension_m2 : Nat) (licensed justified principalFarmer : Bool)
    (yearsSinceLastAuth : Option Nat) : Bool :=
  licensed && justified && principalFarmer && decide (existing_m2 + extension_m2 ≤ 200) &&
  decide (2 * extension_m2 ≤ existing_m2) &&
  (match yearsSinceLastAuth with | none => true | some y => decide (y ≥ 10))

/-- The two caps together never allow more than 66 m² of extension. -/
theorem dwelling_extension_le_66 (e x : Nat) (l j p : Bool) (y : Option Nat)
    (h : dwellingExtensionOK e x l j p y = true) : x ≤ 66 := by
  simp only [dwellingExtensionOK, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

inductive PondBufferAct | drainage | tillageDestroyingHardpan | levelling | soilDisinfection
  | greenhouse | orchard | other

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 9 (vigor 1900-01-01). In the 50 m buffer around temporary ponds (protecção complementar I) drainage, hardpan-destroying tillage, levelling, disinfection, greenhouses and orchards are not allowed. -/
def pondBufferBanned (distToPond_cm : Nat) (a : PondBufferAct) : Bool :=
  decide (distToPond_cm ≤ 5000) && (match a with | .other => false | _ => true)

/-- Source: RCM 11-B/2011 [corpo] art. 46 n.º 14 (vigor 1900-01-01). Must already comply: new farms always; farms existing at entry into force after 5 years; long-lived investments (n.º 15) only once altered or reinstalled. -/
def mustComply46 (existingAtEntry : Bool) (yearsSinceEntry : Nat) (longLivedInvestment alteredOrReinstalled : Bool) : Bool :=
  if !existingAtEntry then true
  else if longLivedInvestment then alteredOrReinstalled
  else decide (yearsSinceEntry ≥ 5)

/-- A long-lived investment existing at entry into force is never forced to adapt without alteration. -/
theorem longlived_never_forced (y : Nat) : mustComply46 true y true false = false := rfl

/-! ## Art. 49 — forestry -/

inductive ForestZone | ppI | ppII | pc | otherPark
  deriving DecidableEq, Repr

structure Afforestation where
  autoctone : Bool
  resinous : Bool
  fastGrowing : Bool
  slope_pct : Nat
  maxContiguousResinous_m2 : Nat
  affectsHabitat : Bool
  terraces : Bool
  /-- favourable ICNB parecer, or conformity with an effective PGF that had one (n.º 2) -/
  favourableParecer : Bool

/-- Source: RCM 11-B/2011 [corpo] art. 49 n.º 7 (vigor 1900-01-01). New afforestation by zone (with n.º 2, 4, 8, 9): never fast-growing; none in PP I; PP II native, slope < 35 %, no habitat affected; PC resinous patches ≤ 5 ha, slope > 35 % only with favourable parecer, no terraces. -/
def afforestationAllowed (z : ForestZone) (a : Afforestation) : Bool :=
  !a.fastGrowing && a.favourableParecer && match z with
  | .ppI => false
  | .ppII => a.autoctone && decide (a.slope_pct < 35) && !a.affectsHabitat
  | .pc => (!a.resinous || decide (a.maxContiguousResinous_m2 ≤ 5 * ha)) &&
           (decide (a.slope_pct ≤ 35) || a.favourableParecer) && !a.terraces
  | .otherPark => true

/-- A native resinous 10 ha stand passes in protecção parcial II but not in protecção complementar. -/
theorem resinous_inversion :
    let a : Afforestation := ⟨true, true, false, 10, 100000, false, false, true⟩
    afforestationAllowed .ppII a = true ∧ afforestationAllowed .pc a = false := by decide

/-- Source: RCM 11-B/2011 [corpo] art. 49 n.º 5 (vigor 1900-01-01). Cutting native groves only with favourable parecer, under a forest instrument with favourable parecer, or for maritime pine. -/
def bosqueteAutoctoneCutAllowed (favourableParecer forestInstrument maritimePine : Bool) : Bool :=
  favourableParecer || forestInstrument || maritimePine

/-- Source: RCM 11-B/2011 [corpo] art. 49 n.º 6 (vigor 1900-01-01). Scrub clearing, thinning, pruning and cutting outside the bird breeding season, save fire-protection works. -/
def silvicultureTimingOK (inBreedingSeason fireProtection : Bool) : Bool :=
  !inBreedingSeason || fireProtection

/-- Source: RCM 11-B/2011 [corpo] art. 49 n.º 10 (vigor 1900-01-01). Forestry support buildings and infrastructure in protecção complementar I and II need ICNB parecer. -/
def forestBuildingNeedsParecer (inPC : Bool) : Bool := inPC

/-! ## Art. 52 — sports, recreational and cultural activities -/

/-- Source: RCM 11-B/2011 [corpo] art. 52 n.º 1 (vigor 1900-01-01). The carta de desporto de natureza must be published within two years of the plan's entry into force. -/
def cartaOnTime (entry published : Date) : Bool := decide (published ≤ ⟨entry.y + 2, entry.m, entry.d⟩)

/-- Source: RCM 11-B/2011 [corpo] art. 52 n.º 3 (vigor 1900-01-01). Authorisation needed (main reading): not in the carta, and outside urban areas or off existing trails in protecção complementar. -/
def needsAuth52 (inCarta outsideUrban offTrailsInPC : Bool) : Bool :=
  !inCarta && (outsideUrban || offTrailsInPC)

/-- Source: RCM 11-B/2011 [corpo] art. 52 n.º 3 (vigor 1900-01-01). Alternative grouping: (not in carta and outside urban areas) or off trails in protecção complementar. -/
def needsAuth52Alt (inCarta outsideUrban offTrailsInPC : Bool) : Bool :=
  (!inCarta && outsideUrban) || offTrailsInPC

/-- The readings differ exactly for activities in the carta held off trails in protecção complementar. -/
theorem art52_readings_differ (c u t : Bool) :
    needsAuth52 c u t ≠ needsAuth52Alt c u t ↔ (c = true ∧ t = true) := by
  cases c <;> cases u <;> cases t <;> decide

/-! ## Art. 55 — buildings and equipment -/

inductive Zone55 | total | ppI | ppII | pc | other
  deriving DecidableEq, Repr

/-- Source: RCM 11-B/2011 [corpo] art. 55 n.º 1 (vigor 1900-01-01). Outside urban perimeters, allotments, construction, support buildings and works on existing buildings need ICNB parecer. -/
def needsParecer55 (outsideUrban isWorks : Bool) : Bool := outsideUrban && isWorks

/-- Source: RCM 11-B/2011 [corpo] art. 55 n.º 2 (vigor 1900-01-01). Favourable parecer for n.º 1 a)/c) works: the judgment requirements a)–h) met, and basements without a free front used only as technical areas (i). -/
def parecer55n2OK (requirementsAtoH basementWithoutFreeFront technicalUseOnly : Bool) : Bool :=
  requirementsAtoH && (!basementWithoutFreeFront || technicalUseOnly)

/-- Source: RCM 11-B/2011 [corpo] art. 55 n.º 3 (vigor 1900-01-01). Favourable parecer for support buildings: integration, need confirmed by sector services and no pre-existing building for the same purpose (removable is only preferred). -/
def parecer55n3OK (integrated needConfirmed preExistingSamePurpose : Bool) : Bool :=
  integrated && needConfirmed && !preExistingSamePurpose

/-- Source: RCM 11-B/2011 [corpo] art. 55 n.º 4 (vigor 1900-01-01). Support buildings authorised under n.º 1 b) may not change use (other buildings: parecer, n.º 12). -/
def changeOfUseAllowed (isN1bBuilding favourableParecer : Bool) : Bool :=
  !isN1bBuilding && favourableParecer

/-- Source: RCM 11-B/2011 [corpo] art. 55 n.º 5 (vigor 1900-01-01). Conservation and reconstruction (and, n.º 6, POOC beach equipment works) allowed in every protection area except protecção total. -/
def conservationAllowed (z : Zone55) : Bool := z != .total

/-- 10 % bonus on a cap (m²) when taipa or adobe are used: `area ≤ cap · 1,1`. -/
def withBonus (rammedEarth : Bool) (cap area : Nat) : Bool :=
  if rammedEarth then decide (area * 10 ≤ cap * 11) else decide (area ≤ cap)

structure Works55 where
  existing_m2 : Nat
  final_m2 : Nat
  floors : Nat
  facade_cm : Nat
  existingFacade_cm : Nat
  technicalException : Bool  -- silos, water tanks, special installations
  provenNeed : Bool          -- subalínea iv): other areas proved necessary
  rammedEarth : Bool         -- taipa or adobe

/-- Reading of the n.º 9 cross-reference: literal (both references are n.º 8) or intended (n.º 7 and
n.º 8), which is the one to follow (see Findings). -/
inductive BonusReading | literal | intended
  deriving DecidableEq, Repr

/-- Source: RCM 11-B/2011 [corpo] art. 55 n.º 7 (vigor 1900-01-01). PP II reconstruction/extension: support buildings 30 m², one floor, facade not above existing; dwellings +50 % of existing, total ≤ 150 m², one floor, facade ≤ 3,0 m (bonus per n.º 9 reading). -/
def ppIIOK (r : BonusReading) (residential : Bool) (w : Works55) : Bool :=
  if residential then
    decide (2 * w.final_m2 ≤ 3 * w.existing_m2) &&
    withBonus (r == .intended && w.rammedEarth) 150 w.final_m2 &&
    decide (w.floors ≤ 1) && decide (w.facade_cm ≤ 300)
  else
    (decide (w.final_m2 ≤ 30) || w.provenNeed) && decide (w.floors ≤ 1) &&
    (decide (w.facade_cm ≤ w.existingFacade_cm) || w.technicalException)

/-- Source: RCM 11-B/2011 [corpo] art. 55 n.º 8 (vigor 1900-01-01). Protecção complementar: support buildings 30 m², one floor, facade 4,5 m; dwellings 200 m², one floor, facade 3,5 m; n.º 9 bonus on the dwelling cap. -/
def pcOK (residential : Bool) (w : Works55) : Bool :=
  if residential then
    withBonus w.rammedEarth 200 w.final_m2 && decide (w.floors ≤ 1) && decide (w.facade_cm ≤ 350)
  else
    (decide (w.final_m2 ≤ 30) || w.provenNeed) && decide (w.floors ≤ 1) && decide (w.facade_cm ≤ 450)

/-- Source: RCM 11-B/2011 [corpo] art. 55 n.º 9 (vigor 1900-01-01). Finding (wrong reference): n.º 9
cites n.º 8 twice and leaves n.º 7 out. A 160 m² taipa house (from 120 m²) in PP II passes with the
intended reference and would fail with the printed one; that effect is not claimed. -/
theorem art55_bonus_readings_differ :
    let w : Works55 := ⟨120, 160, 1, 300, 300, false, false, true⟩
    ppIIOK .literal true w = false ∧ ppIIOK .intended true w = true := by decide

/-- Readings of "entre X e Y" in art. 55 n.º 10. -/
inductive EntreReading | inclusive | exclusive | halfOpen
  deriving DecidableEq, Repr

/-- Source: RCM 11-B/2011 [corpo] art. 55 n.º 10 (vigor 1900-01-01). Aquaculture support implantation caps (m²) whose tier matches the exploitation area: ≤ 2,5 ha → 35; 2,5–7 ha → 60; 7–15 ha → 110; > 15 ha → 150. -/
def aquacultureCaps (r : EntreReading) (a_m2 : Nat) : List Nat :=
  let lo := 25000; let mid := 70000; let hi := 150000
  let inB := match r with
    | .inclusive => decide (lo ≤ a_m2 ∧ a_m2 ≤ mid)
    | .exclusive => decide (lo < a_m2 ∧ a_m2 < mid)
    | .halfOpen => decide (lo < a_m2 ∧ a_m2 ≤ mid)
  let inC := match r with
    | .inclusive => decide (mid ≤ a_m2 ∧ a_m2 ≤ hi)
    | .exclusive => decide (mid < a_m2 ∧ a_m2 < hi)
    | .halfOpen => decide (mid < a_m2 ∧ a_m2 ≤ hi)
  (if a_m2 ≤ lo then [35] else []) ++ (if inB then [60] else []) ++ (if inC then [110] else []) ++
  (if a_m2 > hi then [150] else [])

/-- At exactly 7 ha neither uniform reading of "entre" yields one cap (two under inclusive, none under exclusive). -/
theorem aquaculture_7ha_no_uniform_reading :
    aquacultureCaps .inclusive 70000 = [60, 110] ∧ aquacultureCaps .exclusive 70000 = [] := by decide

/-- The half-open reading gives exactly one cap for every exploitation area. -/
theorem aquaculture_halfopen_partition (a : Nat) : (aquacultureCaps .halfOpen a).length = 1 := by
  rcases Nat.lt_or_ge 25000 a with h1 | h1 <;> rcases Nat.lt_or_ge 70000 a with h2 | h2 <;>
    rcases Nat.lt_or_ge 150000 a with h3 | h3 <;>
    simp [aquacultureCaps, h1, h2, h3, Nat.not_le_of_lt, Nat.not_lt_of_le] <;> omega

/-- Source: RCM 11-B/2011 [corpo] art. 55 n.º 13 (vigor 1900-01-01). Golf courses: environmental certification, reuse of wastewater for irrigation when tied to a tourist development, optimised irrigation, biological control. -/
def golfOK (certified touristLinked reusesWastewater optimisedIrrigation biologicalControl : Bool) : Bool :=
  certified && (!touristLinked || reusesWastewater) && optimisedIrrigation && biologicalControl

end Law.Acts.RCM_11_B_2011.P013
