import Law.Common

/-!
# RCM 11-A/2011 — Regulamento do POPNPG (Plano de Ordenamento do Parque Nacional da Peneda-Gerês), batch 007

## Articles formalized ([decreto])
8 (acts under ICNB parecer / authorisation / comunicação prévia, 40-day tacit admission),
16 (protecção parcial tipo II: free, parecer and authorisation lists, 15-person threshold),
20 (protecção complementar tipo II: new-construction ban and its exceptions, 250 m garages,
extension of existing buildings 50 % / 200 m² / 500 m² / sealed ≤ 2×, parecer exemption),
29 (hunting: ordered regime, transition in parcial areas, 50 ha per hunter, boar, training fields July–March),
30 (forestry: 30 m buffer, 20 m corridors, 3 ha / April–June, 15 % slope, 5 ha resinous / 200 m, 35 cm cuts,
priority habitats),
31 (fishing: zones, rods, seasons, bag limits, non-indigenous species),
32 (buildings: parecer and its criteria: 200/500 m², 2 floors, annexes 30 m² / 3,5 m, agricultural buildings
1 ha cliff, 30 % extension, cattle-perimeter table, 3 000 m² landscape project),
34 (apiaries: total ban, authorisation, 800 m, 30 colonies, 250 m², July–March, transhumance),
35 (wild fruit and mushrooms: zones, residents, cap diameters, night, tools, scientific exemption),
40 (binding parecer, tacit approval, AIA dispensation, two-year lapse, nullity).
Nothing is triaged.

## Units and modelling choices
* Lengths in m, heights in cm, diameters (DAP, mushroom caps) in mm or cm as stated, areas in m²
  (`ha = 10 000 m²`), slopes in whole percent, altitude in feet, months 1–12.
* Judgments ("adequado", "demonstrada", "menor aptidão", "compatibilização") and facts outside the text
  (plan framing, ICNB favourable opinion, art. 7.º / 26.º cases, legal deadline) are Bool inputs.
* Art. 8 n.º 2 e): main reading — the "mais de 15 participantes" qualifier attaches only to tourist activities,
  and the two "excepto" clauses are alternatives (existing equipment, or foreseen in the Carta de Desporto de
  Natureza). The other grouping is encoded; `art8_2e_readings_differ`.
* Art. 8 n.º 4 / art. 40 n.º 3: the 40 days (and the "prazo legal") are counted by the caller; the day index
  is an input.
* Art. 16: activities not in n.º 1–3 are read as not allowed in protecção parcial tipo II (closed list).
  Overlaps between n.º 1 and n.º 2 are resolved in favour of the stricter (parecer) regime.
* Art. 20 n.º 1 "autorizadas nos termos do artigo 8.º": art. 8 gives an ICNB *parecer* (n.º 1 a), binding under
  art. 40 n.º 2) for construction, not an authorisation; read as "with a favourable ICNB decision under art. 8".
* Art. 20 n.º 3 / art. 32 n.º 4 e): the 200 / 500 m² and the art. 32 n.º 4 c)/d) limits are caps on the total
  implantation area after the works; extension percentages are on the pre-existing implantation area.
* Art. 29 n.º 3 / art. 31 n.º 3: hunting / fishing in protecção parcial areas is read as allowed only while the
  concession in force at publication (DR of 2011-02-04) lasts.
* Art. 29 n.º 8 "dois dias não consecutivos por semana": main reading — the week is cyclic (Sunday and Monday
  are consecutive); `art29_week_readings_differ` gives the case where the linear reading parts.
* Art. 31 n.º 6 "entre 31 de Março e 31 de Julho": both ends inclusive.
* Art. 40 n.º 5: a tacit decision (n.º 3 "equivale à emissão") is deemed issued on the day the legal deadline
  ends, so it lapses like an express one. The decision lapses on the second anniversary of issue
  (valid while `t < anniversary`).

## Findings
None.

## Notes (not findings)
* Art. 8 n.º 2 b) iii) needs authorisation for individual native trees with DAP "superior a 35 cm"; art. 30
  n.º 6 c) exempts only DAP "inferior a 35 cm". A 35 cm tree in a protecção complementar native stand needs
  authorisation under art. 30 but not art. 8 (`dap35_boundary`); the regimes are cumulative, so nothing is lost.
* Art. 16 n.º 2 d) puts afforestation projects in protecção parcial tipo II under parecer, but art. 30 n.º 5 c)
  bans new afforestation there except the conversion to natural habitat of n.º 5 b). Read together, the
  parecer route is open only for that conversion (`art16_afforestation_only_conversion`).
* Art. 16 n.º 2 f) puts new apiaries in protecção parcial tipo II under parecer, art. 34 n.º 3 under
  authorisation; both from ICNB and cumulative, so authorisation governs.
* Art. 16 n.º 1 d) frees groups of up to 15, n.º 2 h) puts "visitação, organizada ou em grupos com mais de 15"
  under parecer: an organised group of 10 is in both (`art16_organised_small_group_overlap`).
* Art. 29 n.º 8 (firing practice), art. 34 n.º 4 d) (scrub cutting) use July–March, exactly the complement of
  the April–June nesting season of art. 30 n.º 5 a) (`july_march_is_complement_of_nesting`).
* Art. 29 n.º 5: a plan with less than 50 ha of hunting ground gets a contingent of 0 hunters
  (`hunters_zero_below_50ha`). Art. 32 n.º 5 b) gives areas only for 10/15/20/30/45 cows; other herd sizes
  have no listed range. Art. 32 n.º 4: crossing 1 ha moves the agricultural building cap from 50 to 200 m²
  (`agri_building_cliff_1ha`). Art. 20 n.º 3 is consistent with art. 32 n.º 2 a)/b) (`art20_within_art32`).

## Left out
Art. 30 n.º 2, n.º 3 a), b), d), n.º 4 c)–e) (management guidance and recommendations), art. 32 n.º 2 a) first
part, f), n.º 3, 6–8, 10, 11 (aesthetic / qualitative criteria, taken as one Bool), art. 34 n.º 1, art. 35 n.º 1,
art. 31 n.º 1, art. 29 n.º 1, art. 30 n.º 1 (programmatic).
-/

namespace Law.Acts.RCM_11_A_2011.P007

open Law

/-- One hectare in m². -/
def ha : Nat := 10000

/-- What the regulation requires before an act may be carried out. -/
inductive Req | free | parecer | authorisation | priorCommunication | banned
  deriving DecidableEq, Repr

/-- Protection zones of the POPNPG. -/
inductive Zone | total | parcialI | parcialII | complementarI | complementarII | none
  deriving DecidableEq, Repr

def Zone.isParcial : Zone → Bool
  | .parcialI | .parcialII => true
  | _ => false

def Zone.isComplementar : Zone → Bool
  | .complementarI | .complementarII => true
  | _ => false

def Zone.isProtected : Zone → Bool
  | .none => false
  | _ => true

/-- Months April–June (1 = January). -/
def nestingMonth (m : Nat) : Bool := 4 ≤ m && m ≤ 6

/-- Months July–March inclusive. -/
def julyToMarch (m : Nat) : Bool := (7 ≤ m && m ≤ 12) || (1 ≤ m && m ≤ 3)

/-! ## Art. 8 — conditioned acts -/

/-- Acts of art. 8 n.º 1 (ICNB parecer in protection areas), with the exception flags of the text. -/
inductive Act8p
  | works (conservationOrFacadeKeepingRebuild : Bool)                     -- a)
  | tourismSportStructuresOrShops                                          -- b)
  | roads (maintenanceNoPlatformChangeOrSNDFCI : Bool)                     -- c)
  | energyTelecomInfra                                                     -- d)
  | geologicalResearch (inComplementar : Bool)                             -- e)
  | saibroOrHydromineralLicensed                                           -- f)
  | fire (designatedInfraOrCounterfire : Bool)                             -- g)
  | overflight (alt_ft : Nat) (inspectionFireRescue : Bool)                -- h)
  | agriLivestockRANAquaculture                                            -- i)
  | forestry (framedByPlanWithFavourableParecerOrSNDFCI : Bool)            -- j)
  | huntingFishingPlans                                                    -- l)
  | noisyActivity (traditionalFestivalOrFairInPlace : Bool)                -- m)

/-- Source: RCM 11-A/2011 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Whether the act needs an ICNB parecer: only in areas under a protection regime, save the listed exceptions. -/
def needsParecer8 (inProtectionArea : Bool) (a : Act8p) : Bool :=
  inProtectionArea && match a with
  | .works ex => !ex
  | .tourismSportStructuresOrShops => true
  | .roads ex => !ex
  | .energyTelecomInfra => true
  | .geologicalResearch c => c
  | .saibroOrHydromineralLicensed => true
  | .fire ex => !ex
  | .overflight alt ex => decide (alt < 1000) && !ex
  | .agriLivestockRANAquaculture => true
  | .forestry ex => !ex
  | .huntingFishingPlans => true
  | .noisyActivity ex => !ex

/-- Acts of art. 8 n.º 2 (ICNB authorisation, whole plan area), with the exception flags of the text. -/
inductive Act8a
  | soilMorphology (forestPlanOrSNDFCI : Bool)                                -- a)
  | clearCut (forestPlanOrSNDFCI : Bool)                                      -- b) i)
  | nativeCoverReduction (forestPlanOrSNDFCI scrubCutForFarming : Bool)       -- b) ii)
  | nativeTreeCut (forestPlanOrSNDFCI : Bool) (dap_cm : Nat)                  -- b) iii)
  | water (forestPlanWithParecerOrSNDFCI : Bool)                              -- c)
  | demolishHeritageBuilding                                                  -- d)
  | sportRecreation (participants : Nat) (tourist : Bool)
      (existingEquipment inCarta : Bool)                                      -- e)
  | advertising                                                               -- f)
  | overnightHiking                                                           -- g)
  | lightStructure                                                            -- h)
  | commercialFilming (credentialedByICNB : Bool)                             -- i)
  | geologicalSampling (scientificOnly : Bool)                                -- j)

/-- Source: RCM 11-A/2011 [decreto] art. 8 n.º 2 e) (vigor 1900-01-01). Sports/tourism: the ">15 participants" qualifier read on tourist activities only; the two exceptions read as alternatives. -/
def sportNeedsAuth (participants : Nat) (tourist existingEquipment inCarta : Bool) : Bool :=
  (!tourist || decide (participants > 15)) && !existingEquipment && !inCarta

/-- Source: RCM 11-A/2011 [decreto] art. 8 n.º 2 e) (vigor 1900-01-01). Alternative reading: ">15" qualifies sports too; the Carta clause is an exception to the equipment exception. -/
def sportNeedsAuthAlt (participants : Nat) (_tourist existingEquipment inCarta : Bool) : Bool :=
  decide (participants > 15) && (!existingEquipment || inCarta)

/-- Source: RCM 11-A/2011 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Whether the act needs ICNB authorisation (DAP > 35 cm for individual native trees). -/
def needsAuth8 : Act8a → Bool
  | .soilMorphology ex => !ex
  | .clearCut ex => !ex
  | .nativeCoverReduction ex scrub => !ex && !scrub
  | .nativeTreeCut ex dap => !ex && decide (dap > 35)
  | .water ex => !ex
  | .demolishHeritageBuilding => true
  | .sportRecreation p t eq c => sportNeedsAuth p t eq c
  | .advertising => true
  | .overnightHiking => true
  | .lightStructure => true
  | .commercialFilming c => c
  | .geologicalSampling s => s

/-- Source: RCM 11-A/2011 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Works of minor urban relevance (RJUE) need prior communication to the ICNB. -/
def minorWorksReq (minorUrbanRelevance : Bool) : Req :=
  if minorUrbanRelevance then .priorCommunication else .free

inductive CommStatus | pending | rejected | admitted
  deriving DecidableEq, Repr

/-- Source: RCM 11-A/2011 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Prior communication: rejection only if notified within 40 days; otherwise admitted and works may start. -/
def commStatus (rejectionNotifiedDay : Option Nat) (today : Nat) : CommStatus :=
  match rejectionNotifiedDay with
  | some r => if r ≤ 40 && r ≤ today then .rejected
              else if today > 40 then .admitted else .pending
  | none => if today > 40 then .admitted else .pending

theorem comm_silence_admits (today : Nat) (h : today > 40) : commStatus none today = .admitted := by
  simp [commStatus, h]

/-- A rejection notified after day 40 is ineffective: the communication is admitted. -/
theorem comm_late_rejection_void (r today : Nat) (hr : r > 40) (ht : today > 40) :
    commStatus (some r) today = .admitted := by
  have : ¬ (r ≤ 40) := by omega
  simp [commStatus, this, ht]

/-- The two readings of art. 8 n.º 2 e) differ: a 5-person climbing outing outside equipment and Carta. -/
theorem art8_2e_readings_differ :
    sportNeedsAuth 5 false false false = true ∧ sportNeedsAuthAlt 5 false false false = false := by decide

/-! ## Art. 16 — protecção parcial tipo II -/

/-- Activities in protecção parcial tipo II. -/
inductive Act16
  | traditional                                   -- n.º 1 a) pastoralism, beekeeping (existing), scrub, firewood, wild fruit
  | residentTraffic                               -- b)
  | publicRoadTraffic                             -- c)
  | nonResidentForestRoadTraffic                  -- d) first part
  | visitation (people : Nat) (organised : Bool) (onTrailsOrAuthorised : Bool) -- d) / n.º 2 h)
  | inspection                                    -- e)
  | existingFarming                               -- f)
  | emergency                                     -- g)
  | demolitionOrSupportBuildings                  -- n.º 2 a)
  | pathModification                              -- n.º 2 b)
  | radioOrPublicInterestInfra (aiaNoImpactOrMitigated : Bool) -- n.º 2 c)
  | afforestationOrForestPlans                    -- n.º 2 d)
  | pastureImprovement                            -- n.º 2 e)
  | newApiary                                     -- n.º 2 f)
  | culturalSignage                               -- n.º 2 g)
  | landUseChange (forestFramedWithParecer : Bool) -- n.º 3 a) / n.º 4
  | geologicalSampling                            -- n.º 3 b)
  | research (forestFramedWithParecer : Bool)     -- n.º 3 c) / n.º 4
  | monitoring                                    -- n.º 3 d)
  | other

/-- Source: RCM 11-A/2011 [decreto] art. 16 (vigor 1900-01-01). Requirement in protecção parcial tipo II: n.º 1 free, n.º 2 parecer, n.º 3 authorisation (n.º 4: parecer when forest-framed); others not allowed. -/
def req16 : Act16 → Req
  | .traditional | .residentTraffic | .publicRoadTraffic | .nonResidentForestRoadTraffic
  | .inspection | .existingFarming | .emergency => .free
  | .visitation n org trails =>
      if !trails then .banned
      else if org || decide (n > 15) then .parecer else .free
  | .demolitionOrSupportBuildings | .pathModification | .afforestationOrForestPlans
  | .pastureImprovement | .newApiary | .culturalSignage => .parecer
  | .radioOrPublicInterestInfra ok => if ok then .parecer else .banned
  | .landUseChange f => if f then .parecer else .authorisation
  | .research f => if f then .parecer else .authorisation
  | .geologicalSampling | .monitoring => .authorisation
  | .other => .banned

/-- Unorganised visitation: up to 15 free, 16 or more under parecer — a clean partition. -/
theorem art16_visitation_threshold (n : Nat) :
    req16 (.visitation n false true) = (if n ≤ 15 then .free else .parecer) := by
  by_cases h : n ≤ 15
  · have : ¬ (n > 15) := by omega
    simp [req16, h, this]
  · have : n > 15 := by omega
    simp [req16, h, this]

/-- An organised group of 10 fits n.º 1 d) (≤ 15) and n.º 2 h) ("organizada"); the parecer governs. -/
theorem art16_organised_small_group_overlap : req16 (.visitation 10 true true) = .parecer := by decide

/-! ## Art. 20 — protecção complementar tipo II -/

/-- Purposes for which new construction may be authorised in protecção complementar tipo II. -/
inductive Purpose20
  | agriForestLivestock
  | garage (inAglomerado : Bool) (distToAglomerado_m : Nat)
  | publicInfra
  | localIndustry
  | tourism (plannedAreaOrUrbanOrCampingInfra : Bool)
  | housing (urbanSoilOrRuralAglomOrDispersed : Bool)
  | other

/-- Source: RCM 11-A/2011 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Purposes that can lift the ban; garages in or less than 250 m from an existing aglomerado. -/
def purposeQualifies : Purpose20 → Bool
  | .agriForestLivestock | .publicInfra | .localIndustry => true
  | .garage inA d => inA || decide (d < 250)
  | .tourism ok | .housing ok => ok
  | .other => false

/-- Source: RCM 11-A/2011 [decreto] art. 20 n.º 1 (vigor 1900-01-01). New construction in protecção complementar II: banned unless art. 7 allows, the purpose qualifies and ICNB decides favourably under art. 8. -/
def newConstructionAllowed20 (art7Bars : Bool) (p : Purpose20) (icnbFavourable : Bool) : Bool :=
  !art7Bars && purposeQualifies p && icnbFavourable

/-- Source: RCM 11-A/2011 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Converting natural meadows and lameiros needs ICNB authorisation. -/
def meadowConversionReq (convertsMeadowOrLameiro : Bool) : Req :=
  if convertsMeadowOrLameiro then .authorisation else .free

/-- Use of an existing building being extended. -/
inductive Use20 | housing | tourism
  deriving DecidableEq, Repr

def cap20 : Use20 → Nat
  | .housing => 200
  | .tourism => 500

/-- Source: RCM 11-A/2011 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Works on buildings existing at entry into force: extension ≤ 50 % of prior implantation, total ≤ 200 m² (housing) / 500 m² (tourism), sealed ≤ 2 × implantation. -/
def extensionOK20 (u : Use20) (prior_m2 ext_m2 sealed_m2 : Nat) : Bool :=
  decide (2 * ext_m2 ≤ prior_m2) && decide (prior_m2 + ext_m2 ≤ cap20 u)
    && decide (sealed_m2 ≤ 2 * (prior_m2 + ext_m2))

/-- Source: RCM 11-A/2011 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Those works are exempt from ICNB parecer inside an urban perimeter or rural aglomerado defined by PMOT. -/
def exemptFromParecer20 (inUrbanPerimeterOrRuralAglom : Bool) : Bool := inUrbanPerimeterOrRuralAglom

/-- A building already at the cap cannot be extended at all. -/
theorem art20_no_extension_at_cap (u : Use20) (prior ext s : Nat) (hp : prior ≥ cap20 u) (he : ext > 0) :
    extensionOK20 u prior ext s = false := by
  cases u <;> simp [extensionOK20, cap20] at * <;> omega

/-! ## Art. 29 — hunting -/

/-- Date of publication of the regulation (DR n.º 25/2011, 1.º Suplemento, 2011-02-04). -/
def publication : Date := ⟨2011, 2, 4⟩

/-- Source: RCM 11-A/2011 [decreto] art. 29 n.º 2, 3, 7 (vigor 1900-01-01). Hunting only in ordered regime; in parcial I/II only until the end of the concession in force at publication; no "caça de salto" to wild boar. -/
def huntingAllowed (z : Zone) (ordered : Bool) (concessionInForceAtPublication : Bool)
    (concessionEnd today : Date) (saltoJavali : Bool) : Bool :=
  ordered && !saltoJavali &&
    (if z.isParcial then concessionInForceAtPublication && decide (today ≤ concessionEnd) else true)

/-- Source: RCM 11-A/2011 [decreto] art. 29 n.º 5 (vigor 1900-01-01). Maximum hunters per hunting day: at least 50 ha of hunting ground per hunter. -/
def maxHunters (ground_m2 : Nat) : Nat := ground_m2 / (50 * ha)

theorem hunters_zero_below_50ha (g : Nat) (h : g < 50 * ha) : maxHunters g = 0 := by
  simp only [maxHunters]; exact Nat.div_eq_of_lt h

theorem hunters_ratio (g n : Nat) : n ≤ maxHunters g ↔ n * (50 * ha) ≤ g := by
  simp only [maxHunters, ha]; exact Nat.le_div_iff_mul_le (by decide)

/-- Source: RCM 11-A/2011 [decreto] art. 29 n.º 4 (vigor 1900-01-01). ICNB parecer/authorisation dispensed when the act is in a hunting plan that had a favourable ICNB parecer. -/
def huntingPlanDispenses (actInPlan planFavourableParecer : Bool) : Bool := actInPlan && planFavourableParecer

/-- Source: RCM 11-A/2011 [decreto] art. 29 n.º 6 (vigor 1900-01-01). Fox drives, montarias, esperas and big-game stalking need prior communication (ICNB may refuse or condition). -/
def bigGameReq (foxDriveOrBigGame : Bool) : Req := if foxDriveOrBigGame then .priorCommunication else .free

/-- Weekdays 0 = Monday … 6 = Sunday. Cyclic adjacency (Sunday–Monday consecutive). -/
def consecutiveCyclic (a b : Nat) : Bool := (a + 1) % 7 == b || (b + 1) % 7 == a

def consecutiveLinear (a b : Nat) : Bool := a + 1 == b || b + 1 == a

/-- Source: RCM 11-A/2011 [decreto] art. 29 n.º 8 (vigor 1900-01-01). Hunting training fields only in protecção complementar I/II; firing only July–March, on at most two non-consecutive days a week. -/
def firingAllowed (z : Zone) (month : Nat) (days : List Nat) : Bool :=
  z.isComplementar && julyToMarch month && decide (days.length ≤ 2) && days.all (· < 7)
    && (match days with
        | [a, b] => a != b && !consecutiveCyclic a b
        | _ => true)

def firingAllowedLinear (z : Zone) (month : Nat) (days : List Nat) : Bool :=
  z.isComplementar && julyToMarch month && decide (days.length ≤ 2) && days.all (· < 7)
    && (match days with
        | [a, b] => a != b && !consecutiveLinear a b
        | _ => true)

theorem art29_week_readings_differ :
    firingAllowed .complementarI 10 [0, 6] = false ∧ firingAllowedLinear .complementarI 10 [0, 6] = true := by
  decide

theorem july_march_is_complement_of_nesting :
    ∀ m : Fin 12, julyToMarch (m.val + 1) = !nestingMonth (m.val + 1) := by decide

/-! ## Art. 30 — forestry -/

/-- Source: RCM 11-A/2011 [decreto] art. 30 n.º 3 c) (vigor 1900-01-01). Ecological corridors along main watercourses: width at least 20 m. -/
def corridorWidthOK (width_m : Nat) : Bool := decide (width_m ≥ 20)

/-- Source: RCM 11-A/2011 [decreto] art. 30 n.º 4 a), b) (vigor 1900-01-01). Soil mobilisation: none where invasive species are present; mechanised mobilisation banned within 30 m of main watercourses. -/
def mobilisationAllowed (invasivePresent mechanised : Bool) (distWatercourse_m : Nat) : Bool :=
  !invasivePresent && (!mechanised || decide (distWatercourse_m ≥ 30))

/-- Source: RCM 11-A/2011 [decreto] art. 30 n.º 5 a), c), d) (vigor 1900-01-01). Protecção parcial II: disturbing works on parcels > 3 ha outside April–June; no new afforestation except conversion to natural habitat; native cuts marked. -/
def forestryOK30_parcialII (parcel_m2 month : Nat) (disturbing newAfforestation conversionToHabitat
    nativeCut authorisedAndMarked : Bool) : Bool :=
  !(decide (parcel_m2 > 3 * ha) && disturbing && nestingMonth month)
    && (!newAfforestation || conversionToHabitat)
    && (!nativeCut || authorisedAndMarked)

/-- Source: RCM 11-A/2011 [decreto] art. 30 n.º 5 b) (vigor 1900-01-01). Non-indigenous resinous stands must be converted after final cut or when maladapted, stagnant or unmanaged. -/
def mustConvertResinous (finalCut maladapted stagnant unmanaged : Bool) : Bool :=
  finalCut || maladapted || stagnant || unmanaged

/-- Source: RCM 11-A/2011 [decreto] art. 30 n.º 6 b) (vigor 1900-01-01). Two stands are part of one continuous stand when less than 200 m apart. -/
def standsContinuous (dist_m : Nat) : Bool := decide (dist_m < 200)

/-- Source: RCM 11-A/2011 [decreto] art. 30 n.º 6 a)–c) (vigor 1900-01-01). Protecção complementar: full mobilisation of agricultural soil only up to 15 % slope; resinous afforestation ≤ 5 ha continuous; native cuts authorised and marked unless single tree DAP < 35 cm. -/
def forestryOK30_complementar (agriFullMobilisation : Bool) (slope_pct : Nat)
    (resinousAfforestation : Bool) (continuousStand_m2 : Nat)
    (nativeCut singleTree : Bool) (dap_cm : Nat) (authorisedAndMarked : Bool) : Bool :=
  (!agriFullMobilisation || decide (slope_pct ≤ 15))
    && (!resinousAfforestation || decide (continuousStand_m2 ≤ 5 * ha))
    && (!nativeCut || (singleTree && decide (dap_cm < 35)) || authorisedAndMarked)

/-- Source: RCM 11-A/2011 [decreto] art. 30 n.º 7 (vigor 1900-01-01). In Natura 2000 priority habitats: no afforestation of non-wooded habitats, no conversion to another habitat. -/
def priorityHabitatOK (priority nonWooded afforests convertsHabitat : Bool) : Bool :=
  !priority || (!(nonWooded && afforests) && !convertsHabitat)

/-- A single native tree of exactly 35 cm DAP: no authorisation under art. 8 n.º 2 b) iii), but required under
art. 30 n.º 6 c) in protecção complementar. -/
theorem dap35_boundary :
    needsAuth8 (.nativeTreeCut false 35) = false ∧
    forestryOK30_complementar false 0 false 0 true true 35 false = false := by decide

/-- In protecção parcial tipo II, afforestation (parecer under art. 16 n.º 2 d)) is compatible with art. 30
n.º 5 c) only as conversion to natural habitat. -/
theorem art16_afforestation_only_conversion (p m : Nat) (d nc am : Bool) :
    req16 .afforestationOrForestPlans = .parecer ∧
    forestryOK30_parcialII p m d true false nc am = false := by
  simp [req16, forestryOK30_parcialII]

/-! ## Art. 31 — fishing -/

inductive FishZone | reserved | sportConcession | other
  deriving DecidableEq, Repr

inductive Water | salmonid | cyprinid
  deriving DecidableEq, Repr

/-- Source: RCM 11-A/2011 [decreto] art. 31 n.º 2, 3 (vigor 1900-01-01). Fishing only in reserved zones or sport concessions; in parcial I/II concessions only until the end of the concession in force at publication. -/
def fishingZoneOK (z : Zone) (fz : FishZone) (concessionInForceAtPublication : Bool)
    (concessionEnd today : Date) : Bool :=
  fz != .other &&
    (if z.isParcial && fz == .sportConcession then
      concessionInForceAtPublication && decide (today ≤ concessionEnd) else true)

/-- Source: RCM 11-A/2011 [decreto] art. 31 n.º 5 (vigor 1900-01-01). Rod only: one rod in salmonid waters, two in cyprinid waters. -/
def rodsOK (w : Water) (rods : Nat) : Bool :=
  match w with
  | .salmonid => decide (rods ≤ 1)
  | .cyprinid => decide (rods ≤ 2)

/-- Source: RCM 11-A/2011 [decreto] art. 31 n.º 6 (vigor 1900-01-01). Salmonid season 31 March–31 July; Paradela reservoir 1 March–30 September (inclusive). -/
def salmonidSeasonOK (paradela : Bool) (month day : Nat) : Bool :=
  let k := month * 100 + day
  if paradela then decide (301 ≤ k ∧ k ≤ 930) else decide (331 ≤ k ∧ k ≤ 731)

/-- Source: RCM 11-A/2011 [decreto] art. 31 n.º 7 (vigor 1900-01-01). Per day and stretch: at most 10 trout and 20 of each other species; non-indigenous species unlimited. -/
def bagOK (trout : Nat) (othersIndigenous : List Nat) : Bool :=
  decide (trout ≤ 10) && othersIndigenous.all (· ≤ 20)

/-- Source: RCM 11-A/2011 [decreto] art. 31 n.º 8 (vigor 1900-01-01). Non-indigenous specimens caught may not be returned to the water nor kept alive. -/
def nonIndigenousHandlingOK (returned keptAlive : Bool) : Bool := !returned && !keptAlive

/-- Source: RCM 11-A/2011 [decreto] art. 31 n.º 4 (vigor 1900-01-01). Fishing competitions: authorisation of the competent bodies and binding favourable ICNB parecer. -/
def competitionOK (authorised icnbFavourable : Bool) : Bool := authorised && icnbFavourable

/-! ## Art. 32 — buildings and infrastructure -/

/-- Source: RCM 11-A/2011 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Prior control of buildings in protection areas needs ICNB parecer, except art. 20 n.º 4 and art. 26 cases. -/
def needsParecer32 (inProtectionArea art20n4 art26 : Bool) : Bool :=
  inProtectionArea && !art20n4 && !art26

/-- Source: RCM 11-A/2011 [decreto] art. 32 n.º 2 a), b) (vigor 1900-01-01). Sealed area ≤ 2 × implantation; implantation ≤ 200 m² (housing) / 500 m² (tourism), unless a POAA sets its own cap. -/
def areaOK32 (u : Use20) (poaaCap : Option Nat) (impl_m2 sealed_m2 : Nat) : Bool :=
  decide (sealed_m2 ≤ 2 * impl_m2) &&
    decide (impl_m2 ≤ (match poaaCap with | some c => c | none => cap20 u))

/-- Source: RCM 11-A/2011 [decreto] art. 32 n.º 2 c), d) (vigor 1900-01-01). Height ≤ 2 floors, save silos/tanks/justified special installations or matching adjoining buildings. -/
def heightOK32 (floors : Nat) (specialInstallation matchesNeighbours : Bool) : Bool :=
  decide (floors ≤ 2) || specialInstallation || matchesNeighbours

/-- Source: RCM 11-A/2011 [decreto] art. 32 n.º 2 e) (vigor 1900-01-01). Annexes and garages: implantation ≤ 30 m², height ≤ 3,5 m (1 floor). -/
def annexOK32 (impl_m2 height_cm : Nat) : Bool := decide (impl_m2 ≤ 30) && decide (height_cm ≤ 350)

/-- Source: RCM 11-A/2011 [decreto] art. 32 n.º 4 c), d) (vigor 1900-01-01). Agricultural building limits: farm > 1 ha → 200 m², 6,5 m, 1 floor; otherwise 50 m², 5 m, 1 floor. -/
def agriCap (farm_m2 : Nat) : Nat × Nat := if farm_m2 > ha then (200, 650) else (50, 500)

/-- Source: RCM 11-A/2011 [decreto] art. 32 n.º 4 (vigor 1900-01-01). Favourable parecer for agricultural buildings: access, no nearby livestock perimeter (livestock), area/height/floor caps, extension ≤ 30 % of existing. -/
def agriBuildingOK32 (adequateAccess livestock nearbyPerimeter lowAptitudeSoil : Bool)
    (farm_m2 existing_m2 ext_m2 height_cm floors : Nat) : Bool :=
  adequateAccess && !(livestock && nearbyPerimeter) && lowAptitudeSoil
    && decide (10 * ext_m2 ≤ 3 * existing_m2)
    && decide (existing_m2 + ext_m2 ≤ (agriCap farm_m2).1)
    && decide (height_cm ≤ (agriCap farm_m2).2) && decide (floors ≤ 1)

/-- Source: RCM 11-A/2011 [decreto] art. 32 n.º 5 b) (vigor 1900-01-01). Livestock-perimeter building area range per herd size (cows); none listed for other sizes. -/
def cattleRange : Nat → Option (Nat × Nat)
  | 10 => some (90, 100)
  | 15 => some (125, 150)
  | 20 => some (180, 200)
  | 30 => some (250, 300)
  | 45 => some (375, 450)
  | _ => none

/-- Source: RCM 11-A/2011 [decreto] art. 32 n.º 5 (vigor 1900-01-01). Livestock perimeter: global project, area within the table range, height 6,5 m and one floor, collective infrastructure. -/
def perimeterOK32 (globalProject collectiveInfra : Bool) (cows impl_m2 height_cm floors : Nat) : Bool :=
  globalProject && collectiveInfra && decide (height_cm = 650) && decide (floors = 1) &&
    match cattleRange cows with
    | some (lo, hi) => decide (lo ≤ impl_m2 ∧ impl_m2 ≤ hi)
    | none => false

/-- Source: RCM 11-A/2011 [decreto] art. 32 n.º 9 a) (vigor 1900-01-01). Landscape-integration project required, except housing on parcels under 3 000 m². -/
def needsLandscapeProject (housing : Bool) (parcel_m2 : Nat) : Bool :=
  !(housing && decide (parcel_m2 < 3000))

theorem agri_building_cliff_1ha : (agriCap ha).1 = 50 ∧ (agriCap (ha + 1)).1 = 200 := by decide

/-- Upper end of every cattle range is 10 m² per cow. -/
theorem cattle_upper_10_per_cow :
    ∀ c ∈ [10, 15, 20, 30, 45], (cattleRange c).map Prod.snd = some (10 * c) := by decide

/-- Extensions permitted by art. 20 n.º 3 also meet the area criteria of art. 32 n.º 2 a), b). -/
theorem art20_within_art32 (u : Use20) (prior ext s : Nat) (h : extensionOK20 u prior ext s = true) :
    areaOK32 u none (prior + ext) s = true := by
  cases u <;> simp [extensionOK20, areaOK32, cap20] at * <;> omega

/-! ## Art. 34 — beekeeping -/

/-- Source: RCM 11-A/2011 [decreto] art. 34 n.º 2, 3 (vigor 1900-01-01). New apiaries: banned in protecção total, ICNB authorisation in parcial I/II. -/
def newApiaryReq (z : Zone) : Req :=
  match z with
  | .total => .banned
  | .parcialI | .parcialII => .authorisation
  | _ => .free

/-- Source: RCM 11-A/2011 [decreto] art. 34 n.º 4 (vigor 1900-01-01). Apiaries in parcial I/II: ≥ 800 m apart, ≤ 30 colonies, scrub/grass cut ≤ 250 m², removable base, scrub cut July–March, manual or moto-manual. -/
def apiaryRulesOK (distNearest_m colonies cut_m2 : Nat) (removableBase : Bool)
    (scrubCut : Bool) (scrubMonth : Nat) (manualMeans : Bool) : Bool :=
  decide (distNearest_m ≥ 800) && decide (colonies ≤ 30) && decide (cut_m2 ≤ 250) && removableBase
    && (!scrubCut || julyToMarch scrubMonth) && manualMeans

/-- Source: RCM 11-A/2011 [decreto] art. 34 n.º 5 (vigor 1900-01-01). Apiary transhumance: banned in protecção total, authorisation in parcial I/II. -/
def transhumanceReq (z : Zone) : Req := newApiaryReq z

/-! ## Art. 35 — wild fruit and mushrooms -/

/-- Source: RCM 11-A/2011 [decreto] art. 35 n.º 2, 3 (vigor 1900-01-01). Collection banned in protecção total except research; elsewhere only traditional collection by residents or research. -/
def collectionAllowed (z : Zone) (research residentTraditional : Bool) : Bool :=
  if z == .total then research else residentTraditional || research

inductive Genus | amanitaCaesareaEgg | boletus | cantharellus | otherGenus
  deriving DecidableEq, Repr

/-- Source: RCM 11-A/2011 [decreto] art. 35 n.º 4 a) (vigor 1900-01-01). Banned specimens: Amanita caesarea in egg, Boletus cap < 3 cm, Cantharellus cap < 2 cm. -/
def specimenBanned (g : Genus) (cap_mm : Nat) : Bool :=
  match g with
  | .amanitaCaesareaEgg => true
  | .boletus => decide (cap_mm < 30)
  | .cantharellus => decide (cap_mm < 20)
  | .otherGenus => false

/-- Source: RCM 11-A/2011 [decreto] art. 35 n.º 4, 5 (vigor 1900-01-01). Mushroom-picking practices; authorised research is exempt from a), d), e) but not from b) (night) or c) (tools). -/
def pickingOK (authorisedResearch : Bool) (g : Genus) (cap_mm : Nat) (atNight destructiveTools hypogeous
    destroysSpecimens sealedContainer : Bool) : Bool :=
  !atNight && !(destructiveTools && !hypogeous) &&
    (authorisedResearch || (!specimenBanned g cap_mm && !destroysSpecimens && !sealedContainer))

/-! ## Art. 40 — authorisations and opinions -/

inductive Response | none | favourable | unfavourable
  deriving DecidableEq, Repr

inductive DIA | absent | favourable | favourableConditioned | unfavourable
  deriving DecidableEq, Repr

/-- Source: RCM 11-A/2011 [decreto] art. 40 n.º 4 (vigor 1900-01-01). ICNB decision dispensed for AIA projects with a favourable or conditionally favourable DIA (express or tacit). -/
def aiaDispenses (subjectToAIA : Bool) (d : DIA) : Bool :=
  subjectToAIA && (d == .favourable || d == .favourableConditioned)

/-- Source: RCM 11-A/2011 [decreto] art. 40 n.º 5 (vigor 1900-01-01). Decisions lapse two years after issue (tacit ones deemed issued when the legal deadline ends). -/
def stillValid (issued today : Date) : Bool := decide (today < ⟨issued.y + 2, issued.m, issued.d⟩)

/-- Source: RCM 11-A/2011 [decreto] art. 40 n.º 2, 3, 5 (vigor 1900-01-01). Effect of the ICNB decision: binding; silence after the legal deadline counts as favourable; validity two years from (deemed) issue. -/
def decisionEffective (r : Response) (deadlineEnd issued today : Date) : Bool :=
  match r with
  | .favourable => stillValid issued today
  | .unfavourable => false
  | .none => decide (deadlineEnd < today) && stillValid deadlineEnd today

/-- Source: RCM 11-A/2011 [decreto] art. 40 n.º 1, 6 (vigor 1900-01-01). An act may proceed if the ICNB step is not required, dispensed or effective, and other legal licences exist; acts in breach are null. -/
def mayProceed (required dispensed : Bool) (r : Response) (deadlineEnd issued today : Date)
    (otherLicencesOK : Bool) : Bool :=
  otherLicencesOK && (!required || dispensed || decisionEffective r deadlineEnd issued today)

/-- Source: RCM 11-A/2011 [decreto] art. 40 n.º 6 (vigor 1900-01-01). Acts carried out in breach of the regulation are null. -/
def isNull (breachesRegulation : Bool) : Bool := breachesRegulation

/-- An unfavourable parecer always blocks unless the step is dispensed (binding, n.º 2). -/
theorem unfavourable_blocks (dl i t : Date) (o : Bool) :
    mayProceed true false .unfavourable dl i t o = false := by
  simp [mayProceed, decisionEffective]

/-- Tacit approval also lapses: two years after the deadline, silence no longer suffices. -/
theorem tacit_lapses (dl : Date) (t : Date) (h : t.key ≥ (Date.mk (dl.y + 2) dl.m dl.d).key) :
    decisionEffective .none dl dl t = false := by
  simp only [decisionEffective, stillValid]
  have : ¬ (t < Date.mk (dl.y + 2) dl.m dl.d) := by
    show ¬ (t.key < _); omega
  simp [this]

end Law.Acts.RCM_11_A_2011.P007
