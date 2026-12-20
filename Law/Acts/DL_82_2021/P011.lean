import Law.Common

/-!
# DL 82/2021 (Sistema de Gestão Integrada de Fogos Rurais), arts. 3, 30, 37, 44 to 67

## Articles formalized (DL 82/2021 [decreto])
* art. 3 n.º 1 (numeric definitions: áreas edificadas, confinante, envolvente, queima de amontoados, queimada, territórios rurais),
* art. 30 n.º 4 (action programmes assessed by 31 October of the previous year),
* art. 37 (burnt-area mapping: 0.5 ha, 10 ha, 30 days, 31 December / 31 March),
* art. 44 n.º 3 (50 ha continuous stands), art. 45 (assessment thresholds 10 / 500 / 2500 ha, 30 / 15 days, 25 m strip),
* art. 47 n.º 4, 5, 6, 8, 9, 10, 11 (consent waiver, compatible occupation, AIGP triggers, deposits near strips),
* art. 49 (secondary network widths, plus or minus 50 % flexibility, coercive execution 30 / 60 days),
* art. 56 n.º 1 b), c) iii), d) iii) iv) (10 working days notice, 15 April, 30 m),
* art. 57 (10 days notice, 7 days collection period, opposition),
* art. 60 (building ban in APPS and its exceptions, tripled gas strip), art. 61 (building conditions outside APPS, 10 m floor),
* art. 63 n.º 3, art. 64 n.º 2, 3 (technical fire and fuel-management fire), art. 65 (queimadas), art. 66 (piles, bonfires),
  art. 67 (balloons, pyrotechnics, smoking).

## Modelling choices and readings
* Lengths are `Nat` metres, areas `Nat` hectares (0.5 ha is 5 tenths of a hectare), days are `Nat`, dates are `Law.Date`.
* Fire danger level (art. 43, not in this batch) is the type `DangerLevel`: only the levels the text names are
  distinguished (`belowVeryHigh`, `veryHigh`, `maximum`). The "perigosidade" classes of art. 49 n.º 13 are a different scale.
* Judgment facts (interesse municipal recognised, no relocation alternative, parecer favourable, "devidamente justificados")
  are `Bool` inputs. Notification mechanics are inputs, not decided.
* Art. 3 n.º 1 m) and n): a pile counts as "queima de amontoados" only up to 4 m² and 1.3 m; a queimada is a burn of
  cut residues "não amontoados". The literal reading leaves out piles larger than the limits (see Findings).
* Art. 65: the authorisation of n.º 2, the accompaniment of n.º 3 and (for credentialed technicians) the prior
  communication of n.º 4 are read as cumulative. n.º 6 "sem autorização e sem o acompanhamento" is read as both missing
  (`intentionalFire`); the alternative "either missing" is `intentionalFireEither` and the two differ (theorem).
* Art. 60 n.º 2 b) ii: the 50 m setback is waived only by absolute impossibility with no housing alternative recognised
  by the câmara. n.º 3: the binding parecer of the CMGIFR is a `Bool` input (favourable); its 30-day term is a constant.
* Art. 61 n.º 2: the credited area of non-forest land or secondary network counts towards the required distance, read as
  added to the managed width. n.º 3: reduced width at least 10 m, with the other conditions of n.º 1 (c and d) kept.
* Art. 49 n.º 2: flexible width between half and one and a half of the standard, only if justified.
* Art. 47 n.º 8 a): "período de retorno inferior a cinco anos" is the return period in years, strictly below 5.
* Art. 64 n.º 2: "ardidas nos cinco anos anteriores" is read as burnt at most 5 years ago.
* Art. 66 n.º 2 a): the season 1 June to 31 October is inclusive on both ends.

## Findings
* `Law.Acts.DL_82_2021.P011.pile_neither_amontoados_nor_queimada`: depends on the reading. Art. 3
  n.º 1 m) defines «Queima de amontoados» by residues piled «num espaço limitado que não ultrapasse
  4 m2 e uma altura de 1,3 m», and n) defines «Queimada» by residues «cortados, mas não amontoados».
  - «amontoados» in n) is any pile: a pile above 4 m² or 1.3 m is in neither definition, so arts. 65
    and 66 do not govern burning it;
  - «amontoados» in n) refers to the piles of m): a larger pile is a «queimada». No defect.

## Left out
Art. 3 n.º 1 a), d), f) to l), o) to r) and n.º 2 (no numeric or decidable content beyond what is encoded), art. 30 n.º 1 to 3, 5, 6,
art. 37 n.º 1, 3, 4, 5, 7 to 9 beyond the thresholds (who maps), art. 44 n.º 1, 2, 4 to 6, art. 45 n.º 1 d), e), n.º 2, 4, 5,
art. 47 n.º 1 to 3, 7, 12, art. 49 n.º 1, 3, 9, 11, 12, art. 56 n.º 1 a), c) i), ii), d) i), ii), n.º 2, art. 63 n.º 1, 2, 4,
art. 64 n.º 1, 4 to 9, art. 66 n.º 5 are competence, planning or reporting rules.
-/

namespace Law.Acts.DL_82_2021.P011

open Law

/-! ## Fire danger level -/

/-- Rural-fire danger level of the concelho (art. 43, not in this batch); only the levels the text distinguishes. -/
inductive DangerLevel where
  | belowVeryHigh
  | veryHigh
  | maximum
  deriving DecidableEq, Repr

/-- The level is «muito elevado» or «máximo». -/
def DangerLevel.atLeastVeryHigh : DangerLevel → Bool
  | .belowVeryHigh => false
  | _ => true

/-! ## Art. 3 -/

/-- Source: DL 82/2021 [decreto] art. 3 n.º 1 b) (vigor 2023-07-15). A cluster of buildings is an "área edificada": 10 or more dwellings, neighbouring buildings at most 50 m apart. -/
def isBuiltUpArea (dwellings maxGapBetweenBuildingsM : Nat) : Bool :=
  decide (10 ≤ dwellings) && decide (maxGapBetweenBuildingsM ≤ 50)

/-- Kind of separator that may lie between "confinante" plots. -/
inductive Separator where
  | linearInfrastructure | road | path | headland | slope | ditch | waterCourseWithBed
  deriving DecidableEq, Repr

/-- Source: DL 82/2021 [decreto] art. 3 n.º 1 c) (vigor 2023-07-15). "Confinante": a common boundary, or separated only by one of the listed separators up to 5 m wide. -/
def isAdjacent (commonBoundary : Bool) (separator : Option Separator) (separatorWidthM : Nat) : Bool :=
  commonBoundary || (separator.isSome && decide (separatorWidthM ≤ 5))

/-- Source: DL 82/2021 [decreto] art. 3 n.º 1 e) (vigor 2023-07-15). A point is in the "envolvente de áreas edificadas" when outside the built-up area and within 100 m of its interface. -/
def inSurroundings (insideBuiltUpArea : Bool) (distanceFromInterfaceM : Nat) : Bool :=
  !insideBuiltUpArea && decide (distanceFromInterfaceM ≤ 100)

/-- Source: DL 82/2021 [decreto] art. 3 n.º 1 m) (vigor 2023-07-15). "Queima de amontoados": fire on cut and piled residues in a limited space of at most 4 m² and 1.3 m (130 cm) high. -/
def isPileBurning (cutAndPiled : Bool) (pileAreaM2 pileHeightCm : Nat) : Bool :=
  cutAndPiled && decide (pileAreaM2 ≤ 4) && decide (pileHeightCm ≤ 130)

/-- Source: DL 82/2021 [decreto] art. 3 n.º 1 n) (vigor 2023-07-15). "Queimada": fire on cut residues that are not piled. -/
def isQueimada (cutResidues piled : Bool) : Bool :=
  cutResidues && !piled

/-- Source: DL 82/2021 [decreto] art. 3 n.º 1 s) (vigor 2023-07-15). "Territórios rurais" are forest territories and agricultural territories. -/
def isRuralTerritory (forest agricultural : Bool) : Bool :=
  forest || agricultural

/-- Finding that depends on the reading (art. 3 n.º 1 m), n)): if «amontoados» in n) is any pile, as
`isQueimada` encodes, cut residues piled beyond 4 m² or 1.3 m are neither "queima de amontoados" nor
a "queimada". No defect if n) refers to the piles of m): the larger pile is then a "queimada". -/
theorem pile_neither_amontoados_nor_queimada (areaM2 heightCm : Nat) (h : 4 < areaM2 ∨ 130 < heightCm) :
    isPileBurning true areaM2 heightCm = false ∧ isQueimada true true = false := by
  unfold isPileBurning isQueimada
  refine ⟨?_, by decide⟩
  rcases h with h | h <;> simp <;> omega

/-! ## Art. 30 -/

/-- Source: DL 82/2021 [decreto] art. 30 n.º 4 (vigor 1900-01-01). Action programmes are assessed by their commissions by 31 October of the year before. -/
def assessedInTime (programmeYear : Nat) (assessment : Date) : Bool :=
  decide (assessment.key ≤ (Date.mk (programmeYear - 1) 10 31).key)

/-! ## Art. 37 -/

/-- Who carries out the cartographic survey of a rural fire (art. 37 n.º 3, 4). -/
inductive Surveyor where
  | municipality | icnf
  deriving DecidableEq, Repr

/-- Source: DL 82/2021 [decreto] art. 37 n.º 3, 4 (vigor 1900-01-01). Rural fires below 10 ha are surveyed by the municipality (with GNR), 10 ha or more by ICNF. Area in hectares. -/
def surveyorOfRuralFire (burntAreaHa : Nat) : Surveyor :=
  if burntAreaHa < 10 then .municipality else .icnf

/-- Source: DL 82/2021 [decreto] art. 37 n.º 2 (vigor 1900-01-01). Burnt areas of 0.5 ha or more (given in tenths of a hectare) must be surveyed. -/
def mappingRequired (burntAreaTenthsHa : Nat) : Bool :=
  decide (5 ≤ burntAreaTenthsHa)

/-- Source: DL 82/2021 [decreto] art. 37 n.º 2 (vigor 1900-01-01). The municipality loads the survey into ICNF's system within 30 days after the occurrence is closed. -/
def loadedInTime (closure loaded : Date) : Bool :=
  decide (loaded.key ≤ (closure.addDays 30).key)

/-- Source: DL 82/2021 [decreto] art. 37 n.º 6 (vigor 1900-01-01). Burnt areas are referenced to 31 December of the year and validated by 31 March of the next. -/
def validatedInTime (referenceYear : Nat) (validation : Date) : Bool :=
  decide (validation.key ≤ (Date.mk (referenceYear + 1) 3 31).key)

/-- Art. 37 n.º 2, 3, 4 combined: every rural fire of at least 0.5 ha has exactly one responsible surveyor; below 0.5 ha mapping is not required but n.º 3 still assigns it to the municipality. -/
theorem surveyor_total (a : Nat) : surveyorOfRuralFire a = .municipality ∨ surveyorOfRuralFire a = .icnf := by
  unfold surveyorOfRuralFire; split <;> simp

/-! ## Art. 44 -/

/-- Source: DL 82/2021 [decreto] art. 44 n.º 3 (vigor 1900-01-01). Mono-specific even-aged stands of afforestation, reafforestation or conversion have no continuous area over 50 ha: compartmented by a), b) or c) when the stand is larger. -/
def standCompliant (totalAreaHa largestContinuousHa : Nat) (byFuelStrips byWaterCourses byDenseTreeStrips : Bool) : Bool :=
  decide (largestContinuousHa ≤ 50) &&
    (decide (totalAreaHa ≤ 50) || byFuelStrips || byWaterCourses || byDenseTreeStrips)

/-- A stand of over 50 ha without any compartmentation is never compliant. -/
theorem large_stand_needs_compartment (t c : Nat) (h : 50 < t) :
    standCompliant t c false false false = false := by
  unfold standCompliant; simp; omega

/-! ## Art. 45 -/

/-- Who assesses the need for recovery of a burnt area (art. 45 n.º 1 a), c)). -/
inductive RecoveryAssessor where
  | none | municipality | icnf
  deriving DecidableEq, Repr

/-- Source: DL 82/2021 [decreto] art. 45 n.º 1 a), c) (vigor 1900-01-01). Municipality: rural fire of at least 10 ha and under 500 ha; ICNF: 500 ha or more; none below 10 ha. -/
def recoveryAssessor (burntAreaHa : Nat) : RecoveryAssessor :=
  if burntAreaHa < 10 then .none
  else if burntAreaHa < 500 then .municipality
  else .icnf

/-- Source: DL 82/2021 [decreto] art. 45 n.º 1 b), c) (vigor 1900-01-01). Days to finish the assessment: 15 days for emergency stabilisation or for fires of 500 ha or more (ICNF), otherwise 30 days. -/
def recoveryAssessmentDays (burntAreaHa : Nat) (emergencyStabilisation : Bool) : Nat :=
  if burntAreaHa ≥ 500 then 15 else if emergencyStabilisation then 15 else 30

/-- Source: DL 82/2021 [decreto] art. 45 n.º 2 a) (vigor 1900-01-01). Needs are set out in a relatório de estabilização de emergência only above 2500 ha, otherwise in a ficha. -/
def needsEmergencyReport (burntAreaHa : Nat) : Bool :=
  decide (2500 < burntAreaHa)

/-- Source: DL 82/2021 [decreto] art. 45 n.º 3 (vigor 1900-01-01). Burnt trees and material must be removed in a strip of at least 25 m on each side of roads and railways. -/
def burntMaterialStripCompliant (removedWidthEachSideM : Nat) : Bool :=
  decide (25 ≤ removedWidthEachSideM)

/-- Source: DL 82/2021 [decreto] art. 45 n.º 4 (vigor 1900-01-01). An integrated landscape management area may be set up for fires of 500 ha or more. -/
def mayCreateAigp (burntAreaHa : Nat) : Bool :=
  decide (500 ≤ burntAreaHa)

/-- Art. 45 n.º 1 a) to c): exactly one regime for every fire size, and a 500 ha fire is handled by ICNF. -/
theorem recovery_assessor_cases (a : Nat) :
    (a < 10 → recoveryAssessor a = .none) ∧
    (10 ≤ a → a < 500 → recoveryAssessor a = .municipality) ∧
    (500 ≤ a → recoveryAssessor a = .icnf) := by
  unfold recoveryAssessor
  refine ⟨fun h => by simp [h], fun h1 h2 => by simp [h2]; omega, fun h => by rw [if_neg (by omega), if_neg (by omega)]⟩

/-! ## Art. 47 -/

/-- Source: DL 82/2021 [decreto] art. 47 n.º 4 (vigor 1900-01-01). ICNF authorisation is waived for the prevention measures in strips and mosaics within classified areas or with protected trees, if approved in the sub-regional programmes with ICNF approval. -/
def icnfAuthorisationWaived (inClassifiedAreaOrProtectedTrees approvedInSubRegionalProgramme icnfApproved : Bool) : Bool :=
  inClassifiedAreaOrProtectedTrees && approvedInSubRegionalProgramme && icnfApproved

/-- Source: DL 82/2021 [decreto] art. 47 n.º 5, 6 (vigor 1900-01-01). Fuel removal may be replaced by a compatible occupation that manages the understorey and keeps the n.º 2 functions, recognised only if inscribed in the sub-regional programmes. -/
def compatibleOccupationAccepted (managesUndergrowth fulfilsFunctions inscribedInProgramme : Bool) : Bool :=
  managesUndergrowth && fulfilsFunctions && inscribedInProgramme

/-- Source: DL 82/2021 [decreto] art. 47 n.º 8 (vigor 1900-01-01). Grounds for an integrated landscape management area in APPS, given proven need: a) fire return period under 5 years in the last 20, b) maritime pine stands over 20 years with no intervention, c) eucalyptus coppice with over 3 rotations and neither residue removal nor stool selection in the 3 years after the last cut, d) works in the primary network or strategic mosaics. -/
def aigpInAppsGround (provenNeed : Bool)
    (returnPeriodYearsLast20 : Option Nat) (pineStandAgeYears : Option Nat) (pineAnyIntervention : Bool)
    (eucalyptusRotations : Option Nat) (residueRemovedOrSelection : Bool)
    (primaryNetworkOrMosaicWorks : Bool) : Bool :=
  provenNeed &&
    ((match returnPeriodYearsLast20 with | some p => decide (p < 5) | none => false) ||
     (match pineStandAgeYears with | some a => decide (20 < a) && !pineAnyIntervention | none => false) ||
     (match eucalyptusRotations with | some r => decide (3 < r) && !residueRemovedOrSelection | none => false) ||
     primaryNetworkOrMosaicWorks)

/-- Source: DL 82/2021 [decreto] art. 47 n.º 9 (vigor 1900-01-01). Depositing forest or agricultural products, plant material or highly flammable products inside, or within 20 m of, a fuel-management strip is forbidden. -/
def depositForbiddenNearStrip (distanceToStripM : Nat) (insideStrip : Bool) : Bool :=
  insideStrip || decide (distanceToStripM ≤ 20)

/-- Source: DL 82/2021 [decreto] art. 47 n.º 10 (vigor 1900-01-01). Loading bays and deposits keep a 10 m vegetation-free area all round and manage fuel in the remaining 40 m. -/
def depositSurroundingsCompliant (vegetationFreeM managedBeyondM : Nat) : Bool :=
  decide (10 ≤ vegetationFreeM) && decide (40 ≤ managedBeyondM)

/-- Source: DL 82/2021 [decreto] art. 47 n.º 11 (vigor 1900-01-01). Exception to n.º 9 and 10: deposit from ongoing fuel management for at most 10 consecutive days, GNR notified at least 48 hours ahead, never inside a strip. -/
def depositException (daysDeposited notifiedHoursAhead : Nat) (insideStrip : Bool) : Bool :=
  decide (daysDeposited ≤ 10) && decide (48 ≤ notifiedHoursAhead) && !insideStrip

/-- Art. 47 n.º 9 and 11: a deposit inside a strip is never excepted, so it is forbidden. -/
theorem deposit_inside_strip_never_excepted (d h : Nat) (dist : Nat) :
    depositException d h true = false ∧ depositForbiddenNearStrip dist true = true := by
  simp [depositException, depositForbiddenNearStrip]

/-! ## Art. 49 -/

/-- Infrastructure kind with a standard strip width in the secondary network (art. 49 n.º 4, 5). -/
inductive Infrastructure where
  | road | railway
  | powerVeryHighOrHigh | powerMedium | powerLowBare
  | gasOrPetroleum
  | siresp
  | economicEstablishment
  deriving DecidableEq, Repr

/-- Source: DL 82/2021 [decreto] art. 49 n.º 4, 5 (vigor 1900-01-01). Standard width in metres: roads and railways 10; very high/high voltage lines 10 each side beyond the conductors; medium voltage 7; bare low voltage 3; gas and petroleum 7; SIRESP 7; hotels, camping, industry and other n.º 5 sites 100. -/
def standardStripWidth : Infrastructure → Nat
  | .road => 10
  | .railway => 10
  | .powerVeryHighOrHigh => 10
  | .powerMedium => 7
  | .powerLowBare => 3
  | .gasOrPetroleum => 7
  | .siresp => 7
  | .economicEstablishment => 100

/-- Territory the strip around a building covers (art. 49 n.º 7). -/
inductive StripTerritory where
  | forest | agricultural
  deriving DecidableEq, Repr

/-- Source: DL 82/2021 [decreto] art. 49 n.º 6 (vigor 1900-01-01). Around built-up areas bordering forest territories, fuel is managed in a 100 m strip from the interface. -/
def builtUpAreaStripWidth : Nat := 100

/-- Source: DL 82/2021 [decreto] art. 49 n.º 6 (vigor 1900-01-01). The duty falls on land holders when the built-up area borders forest territory. -/
def builtUpAreaStripDuty (borderingForest : Bool) : Bool := borderingForest

/-- Source: DL 82/2021 [decreto] art. 49 n.º 7, 8 (vigor 1900-01-01). Buildings used for housing or economic activity (not n.º 5) have a strip measured from the outer masonry: 50 m over forest territory, 10 m over agricultural; none for annexes and works of minor urban relevance, and only for land less than 50 m from the building. -/
def buildingStripWidth (usedForHousingOrActivity annexOrMinorWork : Bool) (t : StripTerritory) : Nat :=
  if usedForHousingOrActivity && !annexOrMinorWork then
    (match t with | .forest => 50 | .agricultural => 10)
  else 0

/-- Source: DL 82/2021 [decreto] art. 49 n.º 7 (vigor 1900-01-01). The holder of land less than 50 m from such a building must manage fuel. -/
def buildingStripDuty (distanceToBuildingM : Nat) (usedForHousingOrActivity annexOrMinorWork : Bool) : Bool :=
  decide (distanceToBuildingM < 50) && usedForHousingOrActivity && !annexOrMinorWork

/-- Source: DL 82/2021 [decreto] art. 49 n.º 2 (vigor 1900-01-01). The sub-regional programme may adopt a width up to 50 % above or below the standard of n.º 4 to 7, in duly justified cases; otherwise the standard applies. -/
def adoptedWidthAllowed (standard adopted : Nat) (justified : Bool) : Bool :=
  decide (adopted = standard) || (justified && decide (2 * adopted ≥ standard) && decide (2 * adopted ≤ 3 * standard))

/-- Source: DL 82/2021 [decreto] art. 49 n.º 13 (vigor 1900-01-01). Coercive execution within 30 days on land of «alta» or «muito alta» fire hazard, otherwise 60 days. -/
def coerciveExecutionDays (hazardHighOrVeryHigh : Bool) : Nat :=
  if hazardHighOrVeryHigh then 30 else 60

/-- Art. 49 n.º 2: the allowed adopted widths are exactly the interval [standard/2, 3 standard/2] when justified. -/
theorem flexible_width_bounds (s w : Nat) :
    adoptedWidthAllowed s w true = true ↔ (w = s ∨ (2 * w ≥ s ∧ 2 * w ≤ 3 * s)) := by
  simp [adoptedWidthAllowed]

/-- Art. 49 n.º 7: forest is the stricter strip. -/
theorem forest_strip_wider (h a : Bool) :
    buildingStripWidth h a .agricultural ≤ buildingStripWidth h a .forest := by
  unfold buildingStripWidth; split <;> simp

/-- Art. 49 n.º 13: hazard cliff, the deadline halves. -/
theorem coercive_deadline_cliff : coerciveExecutionDays true < coerciveExecutionDays false := by decide

/-! ## Art. 56 -/

/-- Source: DL 82/2021 [decreto] art. 56 n.º 1 b) (vigor 1900-01-01). Access to land for secondary-network works is owed upon notification at least 10 working days ahead. -/
def accessDutyArises (notifiedWorkingDaysAhead : Nat) : Bool :=
  decide (10 ≤ notifiedWorkingDaysAhead)

/-- Source: DL 82/2021 [decreto] art. 56 n.º 1 c) iii), d) iii) (vigor 1900-01-01). Tree cutting or removal of structures at water points and lookout posts, after GNR notification, must be completed by 15 April of each year. -/
def cuttingCompletedInTime (year : Nat) (completion : Date) : Bool :=
  decide (completion.key ≤ (Date.mk year 4 15).key)

/-- Source: DL 82/2021 [decreto] art. 56 n.º 1 d) iv) (vigor 1900-01-01). Radio equipment or unpowered aircraft within 30 m of a lookout post requires GNR prior authorisation. -/
def lookoutAuthorisationRequired (distanceToPostM : Nat) : Bool :=
  decide (distanceToPostM ≤ 30)

/-! ## Art. 57 -/

/-- Source: DL 82/2021 [decreto] art. 57 n.º 3 (vigor 2023-07-15). Valid owner notification: at least 10 days before the works, stating the period, the right to collect wood, a collection period of at least 7 days after completion, and both warnings. -/
def ownerNoticeValid (daysAhead collectionDaysAfterCompletion : Nat)
    (statesWorkPeriod statesCollectionRight statesNonCollectionWarning statesOppositionWarning : Bool) : Bool :=
  decide (10 ≤ daysAhead) && statesWorkPeriod && statesCollectionRight &&
    decide (7 ≤ collectionDaysAfterCompletion) && statesNonCollectionWarning && statesOppositionWarning

/-- Source: DL 82/2021 [decreto] art. 57 n.º 1 (vigor 2023-07-15). The owner may collect wood with commercial value from works on land not held by the responsible entity. -/
def ownerMayCollectWood (landHeldByResponsibleEntity : Bool) : Bool := !landHeldByResponsibleEntity

/-- Source: DL 82/2021 [decreto] art. 57 n.º 2, 4, 5 (vigor 2023-07-15). If the owner (or another holder) opposes, they become responsible for the works within the GNR summons period; if the summons is not complied with, GNR notifies the câmara for coercive execution (art. 58). -/
def coerciveExecutionTriggered (opposed summonsIssued summonsComplied : Bool) : Bool :=
  opposed && summonsIssued && !summonsComplied

/-! ## Art. 60 -/

/-- Days for the binding parecer of the municipal commission, art. 60 n.º 3. -/
def parecerDays : Nat := 30

/-- Source: DL 82/2021 [decreto] art. 60 n.º 3 (vigor 2023-07-15). The binding parecer of the municipal commission must be issued within 30 days. -/
def parecerInTime (daysTaken : Nat) : Bool := decide (daysTaken ≤ parecerDays)

/-- Facts of a reconstruction under art. 60 n.º 2 b). -/
structure Reconstruction where
  forOwnPermanentHousing : Bool
  forEconomicActivityOfMunicipalInterest : Bool
  noRelocationAlternativeOutsideApps : Bool
  setbackToBoundaryM : Nat
  absoluteImpossibilityRecognised : Bool
  fuelStripWidthM : Nat
  fireResistanceMeasures : Bool
  ignitionSourceMeasures : Bool

/-- Source: DL 82/2021 [decreto] art. 60 n.º 2 b) (vigor 2023-07-15). Reconstruction exception: housing or recognised economic activity and all of i) to v) cumulatively (setback at least 50 m unless absolute impossibility recognised; strip of 50 m). -/
def reconstructionException (r : Reconstruction) : Bool :=
  (r.forOwnPermanentHousing || r.forEconomicActivityOfMunicipalInterest) &&
  r.noRelocationAlternativeOutsideApps &&
  (decide (50 ≤ r.setbackToBoundaryM) || r.absoluteImpossibilityRecognised) &&
  decide (50 ≤ r.fuelStripWidthM) && r.fireResistanceMeasures && r.ignitionSourceMeasures

/-- Facts of a rural-use work under art. 60 n.º 2 d). -/
structure RuralWork where
  exclusivelyRuralUse : Bool
  municipalInterestRecognised : Bool
  noAdequateAlternativeOutsideApps : Bool
  fuelStripWidthM : Nat
  ignitionAndFireResistanceMeasures : Bool
  unsuitableForHousingOrTourism : Bool

/-- Source: DL 82/2021 [decreto] art. 60 n.º 2 d) (vigor 2023-07-15). Agricultural, livestock, aquaculture, forest or resource works: municipal interest recognised and all of i) to iv) cumulatively (strip of 100 m). -/
def ruralWorkException (w : RuralWork) : Bool :=
  w.exclusivelyRuralUse && w.municipalInterestRecognised && w.noAdequateAlternativeOutsideApps &&
  decide (100 ≤ w.fuelStripWidthM) && w.ignitionAndFireResistanceMeasures && w.unsuitableForHousingOrTourism

/-- The exception relied on for an operation in an APPS with building restrictions. -/
inductive Exception where
  | none
  | conservationOrMinorWork
  | reconstruction (r : Reconstruction) (parecerFavourable : Bool)
  | noLocationAlternative
  | ruralWork (w : RuralWork) (parecerFavourable : Bool)

/-- Source: DL 82/2021 [decreto] art. 60 n.º 1, 2, 3 (vigor 2023-07-15). Loteamento and building works in an APPS with building restrictions (outside rural agglomerations) are forbidden, unless an exception of n.º 2 holds (b and d also need the binding parecer). -/
def buildingAllowedInApps (inAppsWithRestrictions inRuralAgglomeration : Bool) (e : Exception) : Bool :=
  if !inAppsWithRestrictions || inRuralAgglomeration then true
  else match e with
    | .none => false
    | .conservationOrMinorWork => true
    | .reconstruction r p => reconstructionException r && p
    | .noLocationAlternative => true
    | .ruralWork w p => ruralWorkException w && p

/-- Source: DL 82/2021 [decreto] art. 60 n.º 5 (vigor 2023-07-15). For gas and petroleum transport works under n.º 2 c) the strip of art. 49 n.º 4 c) iv) (7 m) is tripled. -/
def gasStripWidthInApps : Nat := 3 * standardStripWidth .gasOrPetroleum

/-- Art. 60 n.º 5: the tripled strip is 21 m. -/
theorem gas_strip_tripled : gasStripWidthInApps = 21 := by decide

/-- Art. 60 n.º 1, 2: with no exception, building in an APPS with restrictions is forbidden outside agglomerations. -/
theorem forbidden_without_exception : buildingAllowedInApps true false .none = false := by decide

/-- Art. 60 n.º 2 b) ii: a reconstruction 49 m from the boundary without recognised impossibility is not excepted. -/
theorem reconstruction_setback_cliff :
    reconstructionException ⟨true, false, true, 49, false, 50, true, true⟩ = false ∧
    reconstructionException ⟨true, false, true, 50, false, 50, true, true⟩ = true := by decide

/-! ## Art. 61 -/

/-- Kind of works outside APPS under art. 61. -/
inductive WorkKind where
  | construction | enlargement | reconstruction
  deriving DecidableEq, Repr

/-- Source: DL 82/2021 [decreto] art. 61 n.º 1 (vigor 2023-07-15). The conditions apply to construction or enlargement in rustic land outside rural agglomerations, in forest territory or less than 50 m from forest territories. -/
def art61Applies (k : WorkKind) (ruralLand inRuralAgglomeration inForest : Bool) (distanceToForestM : Nat) : Bool :=
  (k != .reconstruction) && ruralLand && !inRuralAgglomeration && (inForest || decide (distanceToForestM < 50))

/-- Facts for the conditions of art. 61 n.º 1. -/
structure Outside where
  fuelStripM : Nat
  creditedAreaM : Nat
  setbackM : Nat
  fireResistanceMeasures : Bool
  ignitionMeasures : Bool

/-- Source: DL 82/2021 [decreto] art. 61 n.º 1, 2 (vigor 2023-07-15). Cumulative conditions: strip of 50 m (credited area counts), setback at least 50 m for construction, fire-resistance and ignition-source measures. -/
def art61Conditions (k : WorkKind) (o : Outside) : Bool :=
  decide (50 ≤ o.fuelStripM + o.creditedAreaM) &&
  (k != .construction || decide (50 ≤ o.setbackM)) &&
  o.fireResistanceMeasures && o.ignitionMeasures

/-- Source: DL 82/2021 [decreto] art. 61 n.º 3 (vigor 2023-07-15). The municipality may reduce the strip and setback of n.º 1 a), b) to no less than 10 m for eligible buildings, on request, with a risk analysis by a level 6 or higher technician and a favourable municipal commission parecer; the other conditions stay. -/
def art61ReducedConditions (k : WorkKind) (o : Outside)
    (eligibleBuilding requested riskAnalysisLevel6 parecerFavourable : Bool) : Bool :=
  eligibleBuilding && requested && riskAnalysisLevel6 && parecerFavourable &&
  decide (10 ≤ o.fuelStripM + o.creditedAreaM) &&
  (k != .construction || decide (10 ≤ o.setbackM)) &&
  o.fireResistanceMeasures && o.ignitionMeasures

/-- Source: DL 82/2021 [decreto] art. 61 n.º 4 (vigor 2023-07-15). Reconstructions of buildings must satisfy only n.º 1 c) and d). -/
def art61ReconstructionConditions (o : Outside) : Bool :=
  o.fireResistanceMeasures && o.ignitionMeasures

/-- Art. 61 n.º 1, 3: the reduced conditions are never stricter than the ordinary ones on the strip and setback. -/
theorem reduced_weaker_on_distances (k : WorkKind) (o : Outside) :
    art61Conditions k o = true →
    (decide (10 ≤ o.fuelStripM + o.creditedAreaM) && (k != .construction || decide (10 ≤ o.setbackM))) = true := by
  unfold art61Conditions
  cases k <;> simp <;> omega

/-- Art. 61 n.º 1 b) with n.º 3: a 10 m setback passes only the reduced test, a 9 m one neither. -/
theorem reduced_setback_floor :
    art61ReducedConditions .construction ⟨50, 0, 10, true, true⟩ true true true true = true ∧
    art61Conditions .construction ⟨50, 0, 10, true, true⟩ = false ∧
    art61ReducedConditions .construction ⟨50, 0, 9, true, true⟩ true true true true = false := by decide

/-! ## Arts. 63 to 67 -/

/-- Source: DL 82/2021 [decreto] art. 63 n.º 3 (vigor 1900-01-01). Controlled fire may not be carried out in concelhos at «muito elevado» or «máximo» danger. -/
def controlledFireAllowed (level : DangerLevel) : Bool := !level.atLeastVeryHigh

/-- Source: DL 82/2021 [decreto] art. 64 n.º 2 (vigor 1900-01-01). Outside delineated areas, fuel-management fire may be classified only on areas with no tree cover burnt at most 5 years earlier. -/
def fuelManagementFireOutsideProgrammeAreas (noTreeCover : Bool) (yearsSinceBurnt : Nat) : Bool :=
  noTreeCover && decide (yearsSinceBurnt ≤ 5)

/-- Source: DL 82/2021 [decreto] art. 64 n.º 3 (vigor 1900-01-01). Fuel-management fire cannot take place at «muito elevado» or «máximo» danger, and otherwise only if weather conditions fit the prescription of controlled fire in scrub or the technical-fire regulation. -/
def fuelManagementFireAllowed (level : DangerLevel) (weatherWithinPrescription : Bool) : Bool :=
  !level.atLeastVeryHigh && weatherWithinPrescription

/-- Source: DL 82/2021 [decreto] art. 64 n.º 1, 2 (vigor 1900-01-01). The classification may be adopted in delineated areas (n.º 1) or on qualifying areas outside them (n.º 2), then subject to n.º 3. -/
def fuelManagementFireClassifiable (inDelineatedArea : Bool) (noTreeCover : Bool) (yearsSinceBurnt : Nat)
    (level : DangerLevel) (weatherWithinPrescription : Bool) : Bool :=
  (inDelineatedArea || fuelManagementFireOutsideProgrammeAreas noTreeCover yearsSinceBurnt) &&
  fuelManagementFireAllowed level weatherWithinPrescription

/-- Facts for a queimada (art. 65). -/
structure QueimadaFacts where
  municipalAuthorisation : Bool
  accompaniedByCredentialedTechnician : Bool
  accompaniedByListedTeam : Bool
  priorCommunication : Bool

/-- Source: DL 82/2021 [decreto] art. 65 n.º 1 to 4 (vigor 2023-07-15). A queimada is permitted below «muito elevado»; then only with municipal authorisation, accompaniment by a credentialed technician or, absent one, a listed team, and prior communication when a credentialed technician carries it out. -/
def queimadaPermitted (level : DangerLevel) (q : QueimadaFacts) : Bool :=
  !level.atLeastVeryHigh && q.municipalAuthorisation &&
  (q.accompaniedByCredentialedTechnician || q.accompaniedByListedTeam) &&
  (!q.accompaniedByCredentialedTechnician || q.priorCommunication)

/-- Source: DL 82/2021 [decreto] art. 65 n.º 6 (vigor 2023-07-15). A queimada without authorisation and without the accompaniment is intentional use of fire (both absent). -/
def intentionalFire (q : QueimadaFacts) : Bool :=
  !q.municipalAuthorisation && !q.accompaniedByCredentialedTechnician && !q.accompaniedByListedTeam

/-- Source: DL 82/2021 [decreto] art. 65 n.º 6 (vigor 2023-07-15). Alternative reading of n.º 6: either authorisation or accompaniment missing. -/
def intentionalFireEither (q : QueimadaFacts) : Bool :=
  !q.municipalAuthorisation || (!q.accompaniedByCredentialedTechnician && !q.accompaniedByListedTeam)

/-- Art. 65 n.º 6: the two readings differ on an authorised but unaccompanied queimada. -/
theorem intentional_fire_readings_differ :
    ∃ q : QueimadaFacts, intentionalFire q = false ∧ intentionalFireEither q = true :=
  ⟨⟨true, false, false, false⟩, by decide, by decide⟩

/-- Art. 65 n.º 1: no queimada is ever permitted at the two highest levels. -/
theorem queimada_forbidden_high (q : QueimadaFacts) :
    queimadaPermitted .veryHigh q = false ∧ queimadaPermitted .maximum q = false := by
  simp [queimadaPermitted, DangerLevel.atLeastVeryHigh]

/-- Art. 65 n.º 6 (strict) implies the permitted test fails: an intentional fire is never permitted. -/
theorem intentional_not_permitted (l : DangerLevel) (q : QueimadaFacts) :
    intentionalFire q = true → queimadaPermitted l q = false := by
  unfold intentionalFire queimadaPermitted
  cases q; simp_all

/-- What a pile burn needs, art. 66 n.º 1 c), n.º 2. -/
inductive PileRegime where
  | municipalAuthorisation
  | priorCommunicationOnly
  deriving DecidableEq, Repr

/-- Source: DL 82/2021 [decreto] art. 66 n.º 1 c), n.º 2 (vigor 2023-07-15). Pile burning needs municipal authorisation at «muito elevado» or «máximo» danger; below that, authorisation from 1 June to 31 October and mere prior communication in the rest of the year. Month 1 to 12. -/
def pileRegime (level : DangerLevel) (month : Nat) : PileRegime :=
  if level.atLeastVeryHigh then .municipalAuthorisation
  else if 6 ≤ month ∧ month ≤ 10 then .municipalAuthorisation
  else .priorCommunicationOnly

/-- Source: DL 82/2021 [decreto] art. 66 n.º 1 a), b) (vigor 2023-07-15). At «muito elevado» or «máximo» danger, bonfires for leisure or festivities are forbidden; fire only to cook food, in places expressly provided. -/
def bonfireAllowed (level : DangerLevel) (leisureOrFestivity cookingInDesignatedPlace : Bool) : Bool :=
  if level.atLeastVeryHigh then (!leisureOrFestivity && cookingInDesignatedPlace) else true

/-- Source: DL 82/2021 [decreto] art. 66 n.º 3, 4 (vigor 2023-07-15). Pile burning without authorisation and without accompaniment is intentional use of fire; the person responsible must remain until it is out. -/
def pileBurningLawful (authorisedOrCommunicated accompanied responsibleStays : Bool) : Bool :=
  authorisedOrCommunicated && accompanied && responsibleStays

/-- Source: DL 82/2021 [decreto] art. 67 n.º 1 a) (vigor 1900-01-01). At «muito elevado» or «máximo» danger, lighting-fuse balloons and any rockets are forbidden. -/
def balloonsOrRocketsAllowed (level : DangerLevel) : Bool := !level.atLeastVeryHigh

/-- Pyrotechnic categories of art. 6 of DL 135/2015 mentioned in art. 67 n.º 1 b). -/
inductive PyroCategory where
  | F1 | P1 | P2 | other
  deriving DecidableEq, Repr

/-- Source: DL 82/2021 [decreto] art. 67 n.º 1 b), n.º 2 (vigor 1900-01-01). Pyrotechnics other than F1, P1, P2 need a municipal or parish licence at high danger, obtained at least 15 days ahead and confirmed within the 48 hours before use. -/
def pyrotechnicsAllowed (level : DangerLevel) (c : PyroCategory) (licensed : Bool)
    (licenseDaysAhead confirmationHoursBefore : Nat) : Bool :=
  if !level.atLeastVeryHigh then true
  else match c with
    | .F1 | .P1 | .P2 => true
    | .other => licensed && decide (15 ≤ licenseDaysAhead) && decide (confirmationHoursBefore ≤ 48)

/-- Source: DL 82/2021 [decreto] art. 67 n.º 1 c), d) (vigor 1900-01-01). At high danger, apiary fumigation with fire and smoking or making fire in rural territories and their roads are forbidden. -/
def apiaryFireOrSmokingAllowed (level : DangerLevel) : Bool := !level.atLeastVeryHigh

/-- Art. 66 n.º 1 c), n.º 2: authorisation is needed at every level in the June to October season, so only winter below very high danger is lighter. -/
theorem pile_communication_only_in_winter (l : DangerLevel) (m : Nat) :
    pileRegime l m = .priorCommunicationOnly → l = .belowVeryHigh ∧ (m < 6 ∨ 10 < m) := by
  unfold pileRegime
  intro h
  cases l
  · refine ⟨rfl, ?_⟩
    simp [DangerLevel.atLeastVeryHigh] at h
    omega
  · simp [DangerLevel.atLeastVeryHigh] at h
  · simp [DangerLevel.atLeastVeryHigh] at h

/-- Art. 63 n.º 3, 64 n.º 3, 65 n.º 1, 66 n.º 1, 67 n.º 1: at the two highest levels all these fire uses are barred. -/
theorem highest_levels_bar_fire (l : DangerLevel) (h : l.atLeastVeryHigh = true) (w : Bool) :
    controlledFireAllowed l = false ∧ fuelManagementFireAllowed l w = false ∧
    balloonsOrRocketsAllowed l = false := by
  simp [controlledFireAllowed, fuelManagementFireAllowed, balloonsOrRocketsAllowed, h]

end Law.Acts.DL_82_2021.P011
