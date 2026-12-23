import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 58/2005 (Lei da Água), batch 001

## Formalized (ctx `corpo`)
arts. 4 (definitions with a decidable content), 28, 29, 30, 40, 44, 45, 49, 51, 54, 61.

## Modelling choices and readings
* Art. 4: only the definitions that fix a number, a threshold, a combination rule or a closed list are encoded: alíneas
  b), h) (1 and 12 nautical miles), n), o), z), aa) (overall status is the worst component), r) (all four conditions),
  s), uu) (arithmetic), dd), eee), gg) (width of the margin and where it is measured from), ggg) (flood zone) and jjj)
  (protected zones). The other alíneas are pure definitions of terms and are not encoded. Ecological/chemical/
  quantitative status is a rank (`Nat`, higher is better) and the rank that counts as "bom" is a parameter, since the
  scale lives in "legislação específica". Distances are in thousandths of a nautical mile or in
  metres, areas in square metres, and flood and floor levels in centimetres (all `Nat`).
  Art. 4 gg): the margin is "50 m" for sea and navigable/floatable waters under maritime or port authority, 30 m for the
  other navigable or floatable waters, 10 m for non-navigable ones; where the terrain is beach over a longer
  extension, the margin goes as far as the beach. The width is counted from the limit of the leito, or from the crest
  of the cliff when the limit reaches steep cliffs.
* Art. 28 n.º 5: "até final de 2010" is read as: the first revision is on time if it occurs in a year ≤ 2010.
  Art. 28 n.º 3 (ten themes) and art. 29 n.º 1 (contents of the plan) are completeness checks over closed lists.
* Art. 29 n.º 3: six-year review is `last adoption year + 6`. The periods in months and years of
  arts. 30 n.º 7 and 44 n.º 5 run between dates (`Law.Prazos.addMonths`, CC art. 279 c)): the end is
  the corresponding day.
* Art. 30 n.º 3 r) and n.º 4: the prohibition of direct discharge into groundwater has exceptions
  only for the seven listed situations and only if they do not compromise the environmental
  objectives (Bool input). In those the discharge «pode ser autorizada»:
  `directGroundwaterDischargeAuthorisable` says whether it can be, not that it was.
* Art. 30 n.º 5: the final exception («salvo se a omissão de tais medidas causar o aumento da
  poluição ambiental no seu todo») is read with the prohibition it follows, that of increasing the
  pollution of surface waters. The duty to take the provisions needed not to increase the pollution
  of marine waters has no exception. The reading that applies it to both is
  `measuresPollutionConditionMetWide`.
* Art. 40 n.º 7: the "parecer vinculativo" is required only while the zones have not been delimited and the licence
  concerns an urbanisation or building operation located inside the 100-year flood limit, or, when that limit is
  unknown, inside 100 m of the watercourse ("faixa de 100 m para cada lado": distance ≤ 100 m, inclusive).
  Art. 40 n.º 5: "superiores à cota local da máxima cheia conhecida" is strict.
* Art. 44: declaration of the state of emergency needs a catastrophe or accident that damages, or
  creates a very significant danger of grave and irreparable damage to, the goods protected, and
  that normal means cannot restore the previous state; it is a declaration of the Primeiro-Ministro
  on proposal of the Minister. The text joins the goods with «e» («da saúde humana, da segurança de
  pessoas e bens e do estado de qualidade das águas»). It is read as a list of what is protected, so
  harm to one is enough (`protectedGoodHarmed`); the reading that asks for the three is
  `allProtectedGoodsHarmed`. Maximum duration three months. The powers of the ARH exist only while
  the state is in force; the statute does not say what happens to an act that is not ratified, so
  `arhActCompliant` only records the two conditions.
* Art. 45 n.º 2 with arts. 50 and 51: the goal is due by the end of 2015, or of the year of an
  extension that art. 50 allows. Art. 50 opens two ways, «em alternativa»: no further deterioration,
  or all of a) to d). It is read as written. Only the second has the limit of c), «duas
  actualizações do plano», read as twice the six years of art. 29 n.º 3 after 2015, that is 2027,
  save for natural conditions. In the first the law sets no limit, and the end is the year the
  extension fixes. A derogation of art. 51 is a different thing: it has no new deadline, and excuses
  the goal while its requirements hold (Bool input). Art. 45 n.º 4: among several objectives for the
  same water body the most demanding prevails; demandingness is a rank.
* Art. 49: both conditions are cumulative; condition a) holds if the hydromorphological changes needed for good
  ecological status would have significant adverse effects on at least one of the four listed interests.
* Art. 51: the less stringent objectives of n.º 1 require the premise (so affected or natural state such that reaching
  them is infeasible or disproportionately expensive), art. 52 requirements (input), a) and e) for all waters, b) for
  surface waters, c) for groundwater, and d) for all. Temporary deterioration (n.º 2/3) and non-compliance (n.º 4/5)
  are each a cause plus the listed requirements. Art. 51 n.º 2 requires "os requisitos dos n.os 3 e 4": read literally
  this adds the n.º 4 triggers (recent physical changes, or new sustainable-development activity) to the temporary
  deterioration of n.º 2; `temporaryDeterioration` uses the literal reading and `temporaryDeteriorationN3Only` the
  other, and `readings_differ` gives the case where they differ. A third reading takes the
  "requisitos" of n.º 4 to be those it names itself, «os requisitos do n.º 5 e do artigo 52.º»,
  without the cases a) and b) (`temporaryDeteriorationN5`). No finding is claimed: the third reading
  gives the reference a sense.
* Art. 54 n.º 2: "até 2006" is read as operational in a year ≤ 2006.
* Art. 61: irrigation needs a concession only above 50 ha (strictly); infrastructure (alínea e) needs one when it is
  for one of the purposes of alíneas a) to d), so infrastructure for irrigation of 50 ha or less does not.

## Findings
* `art30_4_cites_missing_alinea`: art. 30 n.º 4 lists the cases in which the direct discharge into
  groundwater may be authorised «nos termos da alínea r) do n.º 2», but n.º 2 has no alíneas. The
  evident reading is n.º 3 r), which has the prohibition and refers back to the «situações
  específicas indicadas no n.º 4».

## Left out
Pure definitions of art. 4 (terms without number or rule), the content of the Plano Nacional da Água beyond the closed
lists, art. 28 n.º 1 (nature of the plan), art. 29 n.º 2 (rules on the content, approved under
art. 102 n.º 3) and n.º 4 (coordination with Spain), art. 30 n.º 1, n.º 2 (kinds of measures) and
n.º 6 (supplementary measures), art. 30 n.º 3 a)-q) and s)-x) (lists of measure types, no decidable
condition), art. 40 n.º 2-4, 6, 8, art. 44 n.º 2 (composition), art. 45 n.º 1, 3, 5-7, art. 49 n.º 2
beyond the six-year review, art. 54 n.º 1, 5, 6.
-/

namespace Law.Acts.Lei_58_2005.P001

open Law.Prazos (addMonths)

/-! ## Art. 4.º — Definições -/

/-- Source: Lei 58/2005 [corpo] art. 4 b) (vigor 1900-01-01). Águas costeiras: a point is within the
coastal strip when it lies at most 1 nautical mile from the baseline (extension to the outer limit
of transitional waters not modelled). The distance is in thousandths of a nautical mile. -/
def inCoastalStrip (milliMilesFromBaseline : Nat) : Bool := milliMilesFromBaseline ≤ 1000

/-- Source: Lei 58/2005 [corpo] art. 4 h) (vigor 1900-01-01). Águas territoriais: between the baseline and a line 12
nautical miles from it, in thousandths of a nautical mile. -/
def inTerritorialWaters (milliMilesFromBaseline : Nat) : Bool := milliMilesFromBaseline ≤ 12000

/-- Source: Lei 58/2005 [corpo] art. 4 o) (vigor 1900-01-01). Bom estado das águas superficiais: ecological and chemical
status both at least good (`good` is the rank of "bom"). -/
def goodSurfaceStatus (good ecological chemical : Nat) : Bool := good ≤ ecological && good ≤ chemical

/-- Source: Lei 58/2005 [corpo] art. 4 aa) (vigor 1900-01-01). Estado das águas superficiais: the worse of the ecological and
chemical status. -/
def surfaceStatus (ecological chemical : Nat) : Nat := min ecological chemical

/-- Source: Lei 58/2005 [corpo] art. 4 n) (vigor 1900-01-01). Bom estado das águas subterrâneas: quantitative and chemical
status both at least good. -/
def goodGroundwaterStatus (good quantitative chemical : Nat) : Bool := good ≤ quantitative && good ≤ chemical

/-- Source: Lei 58/2005 [corpo] art. 4 z) (vigor 1900-01-01). Estado das águas subterrâneas: the worse of the quantitative and
chemical status. -/
def groundwaterStatus (quantitative chemical : Nat) : Nat := min quantitative chemical

/-- Source: Lei 58/2005 [corpo] art. 4 r) (vigor 1900-01-01). Bom estado químico das águas subterrâneas: all four conditions
i) to iv) hold (no significant saline or other intrusion; quality standards met; associated surface objectives not
impeded nor quality significantly reduced; no significant damage to dependent terrestrial ecosystems). -/
def goodGroundwaterChemicalStatus (noSignificantIntrusion qualityStandardsMet surfaceObjectivesNotImpeded
    noEcosystemDamage : Bool) : Bool :=
  noSignificantIntrusion && qualityStandardsMet && surfaceObjectivesNotImpeded && noEcosystemDamage

/-- Source: Lei 58/2005 [corpo] art. 4 s) (vigor 1900-01-01). Bom estado quantitativo: long-term average annual abstraction
does not exceed the available groundwater resources and there are no anthropogenic alterations that would prevent surface
objectives, significantly deteriorate those waters or damage dependent ecosystems, nor a clear and constant
anthropogenic trend towards intrusion (temporary or locally limited changes of flow direction are tolerated when they
cause no intrusion). -/
def goodQuantitativeStatus (avgAnnualAbstraction availableResources : Nat)
    (alterationsPreventObjectivesOrDamage intrusionOrIntrusionTrend : Bool) : Bool :=
  avgAnnualAbstraction ≤ availableResources && !alterationsPreventObjectivesOrDamage && !intrusionOrIntrusionTrend

/-- Source: Lei 58/2005 [corpo] art. 4 uu) (vigor 1900-01-01). Recursos disponíveis de águas subterrâneas: long-term mean
annual total recharge minus the long-term annual flow needed to reach the ecological quality objectives of associated
surface waters (and avoid degradation and damage to terrestrial ecosystems). Integer, since the difference may be
negative. -/
def availableGroundwaterResources (annualRecharge flowNeeded : Int) : Int := annualRecharge - flowNeeded

/-- Source: Lei 58/2005 [corpo] art. 4 dd) (vigor 1900-01-01). Impacte significativo sobre o estado da água: a human
activity that changes the state of the waters, or endangers it, or meets the requirements set by the competent bodies. -/
def significantImpact (changesState endangersState meetsCompetentBodyRequirements : Bool) : Bool :=
  changesState || endangersState || meetsCompetentBodyRequirements

/-- Source: Lei 58/2005 [corpo] art. 4 eee) (vigor 1900-01-01). Utilização da água: a water service or any other activity
with a significant impact on the state of the water. -/
def isWaterUse (isWaterService otherActivityWithSignificantImpact : Bool) : Bool :=
  isWaterService || otherActivityWithSignificantImpact

/-- Classes of water for the width of the margin (art. 4 gg). -/
inductive MarginClass
  /-- Sea waters and navigable or floatable waters under maritime or port authority. -/
  | maritimeOrPort
  /-- Other navigable or floatable waters. -/
  | otherNavigable
  /-- Non-navigable, non-floatable waters (torrentes, barrancos, córregos). -/
  | nonNavigable
  deriving DecidableEq, Repr

/-- Source: Lei 58/2005 [corpo] art. 4 gg) (vigor 1900-01-01). Basic width of the margin in metres: 50, 30 or 10. -/
def baseMarginWidth : MarginClass → Nat
  | .maritimeOrPort => 50
  | .otherNavigable => 30
  | .nonNavigable => 10

/-- Source: Lei 58/2005 [corpo] art. 4 gg) (vigor 1900-01-01). Width of the margin in metres. `beachExtent` is the
extension (in metres) over which the terrain has the nature of beach, if it does: when larger than the basic width the
margin extends as far as the beach. -/
def marginWidth (c : MarginClass) (beachExtent : Option Nat) : Nat :=
  match beachExtent with
  | some e => if baseMarginWidth c < e then e else baseMarginWidth c
  | none => baseMarginWidth c

/-- Source: Lei 58/2005 [corpo] art. 4 gg) (vigor 1900-01-01). Point from which the width of the margin is counted
(position along a landward transect, in metres): the limit of the leito, except that when this line reaches steep cliffs
it is the crest of the cliff. -/
def marginStart (bedLimit : Nat) (cliffCrest : Option Nat) : Nat :=
  match cliffCrest with
  | some c => c
  | none => bedLimit

/-- Source: Lei 58/2005 [corpo] art. 4 ggg) (vigor 1900-01-01). Level (cm) reached by the line bounding the zona ameaçada
pelas cheias: the 100-year-return flood, or the greatest known flood when no data allows identifying the former. -/
def floodZoneLimit (hasReturnPeriodData : Bool) (flood100 greatestKnown : Nat) : Nat :=
  if hasReturnPeriodData then flood100 else greatestKnown

/-- Source: Lei 58/2005 [corpo] art. 4 ggg) (vigor 1900-01-01). A point contiguous to the margin is in the zona ameaçada
pelas cheias when its level does not exceed the limit. -/
def inFloodThreatenedZone (contiguousToMargin : Bool) (pointLevel limit : Nat) : Bool :=
  contiguousToMargin && pointLevel ≤ limit

/-- Source: Lei 58/2005 [corpo] art. 4 jjj) (vigor 1900-01-01). Zonas protegidas: a zone is protected if it falls in at
least one of the five categories i) to v) (drinking-water abstraction or economic aquatic species; recreation/bathing
waters; nutrient-sensitive zones; habitat/species/bird conservation zones; zonas de infiltração máxima). -/
def isProtectedZone (drinkingOrEconomicSpecies recreationWaters nutrientSensitive habitatConservation
    maxInfiltration : Bool) : Bool :=
  drinkingOrEconomicSpecies || recreationWaters || nutrientSensitive || habitatConservation || maxInfiltration

/-- The coastal strip is contained in the territorial waters (1 mile ≤ 12 miles). -/
theorem coastal_subset_territorial (m : Nat) : inCoastalStrip m = true → inTerritorialWaters m = true := by
  simp [inCoastalStrip, inTerritorialWaters]; omega

/-- The margin is never narrower than the basic width of its class. -/
theorem marginWidth_ge_base (c : MarginClass) (b : Option Nat) : baseMarginWidth c ≤ marginWidth c b := by
  cases b <;> simp [marginWidth] <;> split <;> omega

/-- The margin is never narrower than the beach, when the terrain is a beach. -/
theorem marginWidth_ge_beach (c : MarginClass) (e : Nat) : e ≤ marginWidth c (some e) := by
  simp [marginWidth]; split <;> omega

/-- Overall status is good exactly when both components are good (art. 4 o) agrees with aa)). -/
theorem goodSurface_iff_status (g e c : Nat) : goodSurfaceStatus g e c = true ↔ g ≤ surfaceStatus e c := by
  simp [goodSurfaceStatus, surfaceStatus]; omega

/-- Same for groundwater (art. 4 n) agrees with z)). -/
theorem goodGroundwater_iff_status (g q c : Nat) :
    goodGroundwaterStatus g q c = true ↔ g ≤ groundwaterStatus q c := by
  simp [goodGroundwaterStatus, groundwaterStatus]; omega

/-- When the abstraction exceeds the available resources the quantitative status is not good (art. 4 s) and uu)). -/
theorem overabstraction_not_good (a r : Nat) (x y : Bool) (h : r < a) : goodQuantitativeStatus a r x y = false := by
  simp [goodQuantitativeStatus]; omega

/-! ## Art. 28.º — Plano Nacional da Água -/

/-- The ten themes of art. 28 n.º 3. -/
inductive NPATheme
  | ecosystemServices | energyClimate | agriculture | forests | economy | sharedBasins
  | urbanWaterCycle | riversCoast | riskManagement | speciesHabitats
  deriving DecidableEq, Repr

/-- Source: Lei 58/2005 [corpo] art. 28 n.º 3 (vigor 2012-06-23). The Plano Nacional da Água must cover all ten themes. -/
def npaCoversAllThemes (covers : NPATheme → Bool) : Bool :=
  covers .ecosystemServices && covers .energyClimate && covers .agriculture && covers .forests && covers .economy
    && covers .sharedBasins && covers .urbanWaterCycle && covers .riversCoast && covers .riskManagement
    && covers .speciesHabitats

/-- Source: Lei 58/2005 [corpo] art. 28 n.º 2 (vigor 2012-06-23). The plan consists of the five parts a) to e): analysis of
problems, diagnosis, objectives, synthesis of measures and investment programmes, and a model for promotion, monitoring
and evaluation. -/
def npaComplete (analysis diagnosis objectives measuresAndInvestment followUpModel : Bool) : Bool :=
  analysis && diagnosis && objectives && measuresAndInvestment && followUpModel

/-- Source: Lei 58/2005 [corpo] art. 28 n.º 4 (vigor 2012-06-23). The plan is approved by decree-law (and its content also
made available on the APA website). -/
def npaProperlyApproved (approvedByDecreeLaw publishedOnAPASite : Bool) : Bool :=
  approvedByDecreeLaw && publishedOnAPASite

/-- Source: Lei 58/2005 [corpo] art. 28 n.º 5 (vigor 2012-06-23). The first revision of the existing plan had to occur by the
end of 2010 (year ≤ 2010). -/
def firstRevisionOnTime (revisionYear : Nat) : Bool := revisionYear ≤ 2010

/-! ## Art. 29.º — Planos de gestão de bacia hidrográfica -/

/-- The contents a) to r) (there is no alínea k) of art. 29 n.º 1. -/
structure BasinPlanContent where
  characterisation : Bool
  pressuresAndImpacts : Bool
  artificialOrModifiedDesignation : Bool
  protectedZones : Bool
  subBasinsRequiringSpecificPlans : Bool
  monitoringNetworks : Bool
  economicAnalysis : Bool
  costRecoveryInformation : Bool
  environmentalObjectives : Bool
  derogationConditions : Bool
  competentEntitiesAndInformation : Bool
  publicConsultation : Bool
  qualityStandards : Bool
  measuresProgrammes : Bool
  climateAndDroughtStrategy : Bool
  obsoleteInfrastructureRemovalProgramme : Bool
  organicFarmingConversionIncentives : Bool

/-- Source: Lei 58/2005 [corpo] art. 29 n.º 1 (vigor 2024-01-01). A basin management plan is
preceded by environmental assessment and comprises all the seventeen contents of alíneas a) to r).
Each six-yearly review needs the same (n.º 3). -/
def basinPlanValid (environmentalAssessmentDone : Bool) (c : BasinPlanContent) : Bool :=
  environmentalAssessmentDone && c.characterisation && c.pressuresAndImpacts && c.artificialOrModifiedDesignation
    && c.protectedZones && c.subBasinsRequiringSpecificPlans && c.monitoringNetworks && c.economicAnalysis
    && c.costRecoveryInformation && c.environmentalObjectives && c.derogationConditions
    && c.competentEntitiesAndInformation && c.publicConsultation && c.qualityStandards && c.measuresProgrammes
    && c.climateAndDroughtStrategy && c.obsoleteInfrastructureRemovalProgramme && c.organicFarmingConversionIncentives

/-- Source: Lei 58/2005 [corpo] art. 29 n.º 3 (vigor 2024-01-01). Basin plans are reviewed every six years: the latest year
by which the next review must be done. -/
def nextBasinPlanReviewYear (lastAdoptionYear : Nat) : Nat := lastAdoptionYear + 6

/-- Source: Lei 58/2005 [corpo] art. 29 n.º 5 (vigor 2024-01-01). Plans must be published in the Diário da República and made
available on the website of the national water authority. -/
def basinPlanPublicationDone (publishedInDR onAuthoritySite : Bool) : Bool := publishedInDR && onAuthoritySite

/-! ## Art. 30.º — Programas de medidas -/

/-- The specific situations of art. 30 n.º 4 in which direct discharge of pollutants into groundwater may be authorised. -/
inductive GroundwaterDischargeCase
  | hydrocarbonOrMiningInjection      -- a)
  | mineOrConstructionWaterReinjection -- b)
  | lpgStorageInUnsuitableFormations  -- c)
  | gasStorageForSupplySecurity       -- d)
  | civilEngineeringContact           -- e)
  | smallScientificQuantities         -- f)
  | co2Storage                        -- g)
  deriving DecidableEq, Repr

/-- Source: Lei 58/2005 [corpo] art. 30 n.º 3 r) e n.º 4 (vigor 2012-03-15). Whether a direct
discharge of pollutants into groundwater «pode ser autorizada»: in one of the seven situations
(`some`), and without compromising the objectives.

`some` takes for granted the conditions that its alínea sets, such as «limitadas ao volume
estritamente necessário para os fins em causa» of f): they are not checked here. It does not say
that it was authorised. -/
def directGroundwaterDischargeAuthorisable (situation : Option GroundwaterDischargeCase)
    (compromisesObjectives : Bool) : Bool :=
  situation.isSome && !compromisesObjectives

/-- Whether number `n` of art. 30 is divided into alíneas: only n.ºs 3 and 4 are. -/
def art30HasAlineas (n : Nat) : Bool := n = 3 || n = 4

/-- FINDING: art. 30 n.º 4 cites the «alínea r) do n.º 2», and n.º 2 has no alíneas. The prohibition
is in n.º 3 r). -/
theorem art30_4_cites_missing_alinea :
    art30HasAlineas 2 = false ∧ art30HasAlineas 3 = true := by decide

/-- Source: Lei 58/2005 [corpo] art. 30 n.º 7 (vigor 2012-03-15). New or revised measures included in a plan revision must be
fully operational «no prazo máximo de três anos a partir da sua adopção»: the last day. -/
def measuresOperationalDeadline (adoption : Date) : Date := addMonths adoption 36

/-- Source: Lei 58/2005 [corpo] art. 30 n.º 7 (vigor 2012-03-15). The measures meet the deadline.
The text asks for a state, «estar plenamente operacionais», so measures already operational at the
adoption meet it. -/
def measuresOnTime (adoption operational : Date) : Bool :=
  decide (operational ≤ measuresOperationalDeadline adoption)

/-- Three years to the day: measures adopted on 2024-01-01 are late on 2027-01-31. -/
theorem measures_deadline_example :
    measuresOnTime ⟨2024, 1, 1⟩ ⟨2027, 1, 1⟩ = true ∧
    measuresOnTime ⟨2024, 1, 1⟩ ⟨2027, 1, 31⟩ = false := by decide

/-- Source: Lei 58/2005 [corpo] art. 30 n.º 5 (vigor 2012-03-15). The measures of n.º 3 are
accompanied by the provisions needed not to increase the pollution of marine waters
(`marineProvisionsTaken`), and must not, directly or indirectly, increase that of surface waters,
unless omitting them would increase the environmental pollution as a whole. -/
def measuresPollutionConditionMet (marineProvisionsTaken increasesSurfacePollution
    omissionWouldIncreaseOverallPollution : Bool) : Bool :=
  marineProvisionsTaken && (!increasesSurfacePollution || omissionWouldIncreaseOverallPollution)

/-- The other reading of n.º 5: the exception covers the marine waters too. -/
def measuresPollutionConditionMetWide (marineProvisionsTaken increasesSurfacePollution
    omissionWouldIncreaseOverallPollution : Bool) : Bool :=
  (marineProvisionsTaken && !increasesSurfacePollution) || omissionWouldIncreaseOverallPollution

/-- The readings differ exactly when the marine provisions are missing and the omission of the
measures would increase the pollution as a whole. -/
theorem marine_readings_differ_iff (m s o : Bool) :
    measuresPollutionConditionMet m s o ≠ measuresPollutionConditionMetWide m s o ↔
      m = false ∧ o = true := by
  revert m s o
  decide

/-- With no listed situation, direct discharge can never be authorised. -/
theorem groundwater_discharge_prohibited_without_case (c : Bool) :
    directGroundwaterDischargeAuthorisable none c = false := by
  simp [directGroundwaterDischargeAuthorisable]

/-- Nor in a listed situation that compromises the objectives. -/
theorem groundwater_discharge_needs_noncompromise (s : GroundwaterDischargeCase) :
    directGroundwaterDischargeAuthorisable (some s) true = false := by
  simp [directGroundwaterDischargeAuthorisable]

/-! ## Art. 40.º — Cheias e inundações -/

/-- Source: Lei 58/2005 [corpo] art. 40 n.º 1 (vigor 2012-06-23). A zone is inundável or ameaçada pelas cheias when it is
contiguous to the margin of a watercourse or the sea and does not exceed the level reached by the greatest flood with a
return period of one century. -/
def isFloodProneZone (contiguousToMargin : Bool) (level flood100 : Nat) : Bool :=
  contiguousToMargin && level ≤ flood100

/-- Source: Lei 58/2005 [corpo] art. 40 n.º 5 (vigor 2012-06-23). Where the zones are not delimited and classified, territorial
planning instruments must require the floors below to be at a level above the local greatest known flood (strict). -/
def lowerFloorLevelOk (lowerFloorLevel greatestKnownFlood : Nat) : Bool := greatestKnownFlood < lowerFloorLevel

/-- Source: Lei 58/2005 [corpo] art. 40 n.º 7 (vigor 2012-06-23). A binding opinion of the river-basin administration is
required for licensing urbanisation or building operations until the flood-prone zones are delimited, when the operation is
within the limit of the 100-year flood or, if that limit is unknown, within a 100 m strip on each side of the watercourse. -/
def bindingOpinionRequired (zonesDelimited isUrbanisationOrBuilding : Bool)
    (limit100Known : Bool) (insideFloodLimit : Bool) (distanceToWatercourseM : Nat) : Bool :=
  !zonesDelimited && isUrbanisationOrBuilding &&
    (if limit100Known then insideFloodLimit else distanceToWatercourseM ≤ 100)

/-- Once the zones are delimited the n.º 7 opinion is no longer required. -/
theorem no_opinion_after_delimitation (a b c : Bool) (d : Nat) :
    bindingOpinionRequired true a b c d = false := by
  simp [bindingOpinionRequired]

/-- When the limit is unknown, 100 m exactly is still covered, 101 m is not. -/
theorem opinion_strip_boundary :
    bindingOpinionRequired false true false false 100 = true ∧
    bindingOpinionRequired false true false false 101 = false := by decide

/-! ## Art. 44.º — Estado de emergência ambiental -/

/-- Source: Lei 58/2005 [corpo] art. 44 n.º 1 (vigor 1900-01-01). Damage, or very significant danger
of grave and irreparable damage, «da saúde humana, da segurança de pessoas e bens e do estado de
qualidade das águas»: here, to any of the three. -/
def protectedGoodHarmed (health safety waterQuality : Bool) : Bool :=
  health || safety || waterQuality

/-- The other reading of art. 44 n.º 1: the «e» asks for harm to the three goods together. -/
def allProtectedGoodsHarmed (health safety waterQuality : Bool) : Bool :=
  health && safety && waterQuality

/-- Source: Lei 58/2005 [corpo] art. 44 n.º 1 (vigor 1900-01-01). The state of environmental
emergency may be declared (in all or part of the territory) by the Primeiro-Ministro, on the
proposal of the Minister of the Environment, after a natural catastrophe or man-made accident with
the harm of n.º 1 (`harm`, see `protectedGoodHarmed`), if the previous state cannot be restored by
normal means. -/
def mayDeclareEmergency (catastropheOrAccident harm normalMeansCanRestore : Bool)
    (declaredByPrimeMinister proposedByMinister : Bool) : Bool :=
  catastropheOrAccident && harm && !normalMeansCanRestore && declaredByPrimeMinister
    && proposedByMinister

/-- Source: Lei 58/2005 [corpo] art. 44 n.º 5 (vigor 1900-01-01). The state of emergency, from
`start` to `last`, «tem a duração máxima de três meses». -/
def emergencyDurationValid (start last : Date) : Bool :=
  decide (start ≤ last) && decide (last ≤ addMonths start 3)

/-- Source: Lei 58/2005 [corpo] art. 44 n.º 3 e 4 (vigor 1900-01-01). An act of the ARH under n.º 3 (suspending plans or
authorisations, changing authorisations proportionately, redefining priorities, imposing conduct, recommending) is within
the power only while the state is in force, and must be ratified by the Minister. -/
def arhActCompliant (stateInForce ratifiedByMinister : Bool) : Bool := stateInForce && ratifiedByMinister

/-- A state of emergency of exactly three months is valid; one of three months and ten days is not.
-/
theorem emergency_duration_boundary :
    emergencyDurationValid ⟨2024, 1, 1⟩ ⟨2024, 4, 1⟩ = true ∧
    emergencyDurationValid ⟨2024, 1, 1⟩ ⟨2024, 4, 11⟩ = false := by decide

/-- If normal means can restore the previous state the emergency cannot be declared. -/
theorem no_emergency_if_normal_means (a b c d : Bool) : mayDeclareEmergency a b true c d = false := by
  simp [mayDeclareEmergency]

/-! ## Art. 45.º — Objectivos ambientais -/

/-- An extension of the deadline of art. 45 n.º 2, with the facts art. 50 asks about. -/
structure Extension where
  /-- Last year of the extended deadline. -/
  untilYear : Nat
  /-- The requirements of art. 52. -/
  art52Met : Bool
  /-- First way: no further deterioration of the water body. -/
  noFurtherDeterioration : Bool
  /-- a) The improvements cannot reasonably be achieved in time, for one of the reasons i) to iii).
  -/
  improvementsNotAchievable : Bool
  /-- b) The extension and its reasons are explained in the basin plan. -/
  explainedInPlan : Bool
  /-- c) The natural conditions do not allow the objectives within the limit. -/
  naturalConditionsPrevent : Bool
  /-- d) The measures, the delays and the calendar are in the plan and its update. -/
  measuresInPlan : Bool

/-- Source: Lei 58/2005 [corpo] art. 50 c), art. 29 n.º 3 (vigor 1900-01-01). Last year of the
limit: «duas actualizações do plano de gestão de bacia hidrográfica», of six years each, after 2015.
-/
def extensionLimitYear : Nat := nextBasinPlanReviewYear (nextBasinPlanReviewYear 2015)

/-- Source: Lei 58/2005 [corpo] art. 50 (vigor 1900-01-01). The extension is allowed with the
requirements of art. 52 and, «em alternativa», if there is no further deterioration or if all of a)
to d) hold. Only c) limits the period. -/
def Extension.allowed (e : Extension) : Bool :=
  e.art52Met &&
    (e.noFurtherDeterioration ||
      (e.improvementsNotAchievable && e.explainedInPlan && e.measuresInPlan &&
        (e.naturalConditionsPrevent || decide (e.untilYear ≤ extensionLimitYear))))

/-- Source: Lei 58/2005 [corpo] art. 45 n.º 2, art. 50 (vigor 1900-01-01). Last year to reach the
good status or potential: 2015, or the year of an extension art. 50 allows. -/
def goalDeadlineYear (ext : Option Extension) : Nat :=
  match ext with
  | some e => if e.allowed then max 2015 e.untilYear else 2015
  | none => 2015

/-- Source: Lei 58/2005 [corpo] art. 45 n.º 2 (vigor 1900-01-01). Good status or potential reached
«o mais tarde até 2015», or by the end of the extended deadline. -/
def environmentalGoalOnTime (yearReached : Nat) (ext : Option Extension) : Bool :=
  decide (yearReached ≤ goalDeadlineYear ext)

/-- Source: Lei 58/2005 [corpo] art. 45 n.º 2, art. 51 (vigor 1900-01-01). No breach of the goal:
reached in time, or excused by a derogation of art. 51 in force (`derogated`), which sets no new
deadline. `none` means never reached, and not «not yet»: while the deadline (2015 or an extended
one) still runs there is no breach, and the function is not to be asked. -/
def goalNotBreached (yearReached : Option Nat) (ext : Option Extension) (derogated : Bool) : Bool :=
  derogated || (match yearReached with
    | some y => environmentalGoalOnTime y ext
    | none => false)

/-- An extension does not make every year timely: nothing after its last year is. -/
theorem extension_has_an_end (e : Extension) (y : Nat) (h : max 2015 e.untilYear < y) :
    environmentalGoalOnTime y (some e) = false := by
  simp only [environmentalGoalOnTime, goalDeadlineYear, decide_eq_false_iff_not]
  split <;> omega

/-- By the second way (further deterioration, conditions a) to d)) and without natural conditions
that prevent it, no extension goes beyond 2027. -/
theorem second_way_until_2027 (e : Extension) (hd : e.noFurtherDeterioration = false)
    (hn : e.naturalConditionsPrevent = false) (h : e.allowed = true) : e.untilYear ≤ 2027 := by
  simp only [Extension.allowed, hd, hn, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.2.2

/-- The first way has no limit in the law: without further deterioration, the year is the one fixed.
-/
theorem first_way_has_no_limit (y : Nat) :
    Extension.allowed ⟨y, true, true, false, false, false, false⟩ = true := by
  simp [Extension.allowed]

/-- Source: Lei 58/2005 [corpo] art. 45 n.º 4 (vigor 1900-01-01). When several objectives are set for the same water body,
the most demanding prevails (demandingness is a rank, higher is more demanding; `none` when there is none). -/
def prevailingObjective : List Nat → Option Nat
  | [] => none
  | x :: t => some (match prevailingObjective t with
    | none => x
    | some y => max x y)

/-- The prevailing objective is at least as demanding as every one of them. -/
theorem prevailing_ge (l : List Nat) (x : Nat) (hx : x ∈ l) :
    ∃ m, prevailingObjective l = some m ∧ x ≤ m := by
  induction l with
  | nil => cases hx
  | cons a t ih =>
    rcases List.mem_cons.mp hx with rfl | hx'
    · cases h : prevailingObjective t with
      | none => exact ⟨x, by simp [prevailingObjective, h], Nat.le_refl _⟩
      | some y => exact ⟨max x y, by simp [prevailingObjective, h], Nat.le_max_left _ _⟩
    · obtain ⟨m, hm, hle⟩ := ih hx'
      exact ⟨max a m, by simp [prevailingObjective, hm], Nat.le_trans hle (Nat.le_max_right _ _)⟩

/-! ## Art. 49.º — Massas de água artificiais ou fortemente modificadas -/

/-- Source: Lei 58/2005 [corpo] art. 49 n.º 1 (vigor 1900-01-01). A surface water body may be designated artificial or heavily
modified when both conditions hold: a) the hydromorphological changes needed for good ecological status would have
significant adverse effects on at least one of the environment in general, flow regulation/flood protection/drainage,
specific uses, or other equally important sustainable-development activities; b) the benefits of the artificial or modified
character cannot, for technical feasibility or disproportionate cost, reasonably be obtained by other means that are a
better environmental option. -/
def mayDesignateArtificialOrModified (adverseOnEnvironment adverseOnFlowFloodDrainage adverseOnSpecificUses
    adverseOnOtherActivities : Bool) (benefitsObtainableByBetterMeans : Bool) : Bool :=
  (adverseOnEnvironment || adverseOnFlowFloodDrainage || adverseOnSpecificUses || adverseOnOtherActivities)
    && !benefitsObtainableByBetterMeans

/-- Source: Lei 58/2005 [corpo] art. 49 n.º 2 (vigor 1900-01-01). The designation and its grounds are in the basin plan and are
reviewed every six years: latest review year. -/
def designationReviewDueYear (lastReviewYear : Nat) : Nat := lastReviewYear + 6

/-- The two conditions are cumulative: without any adverse effect no designation is possible. -/
theorem no_designation_without_adverse_effect (x : Bool) :
    mayDesignateArtificialOrModified false false false false x = false := by
  simp [mayDesignateArtificialOrModified]

/-- ... and if the benefits are obtainable by better means, none either. -/
theorem no_designation_if_better_means (a b c d : Bool) :
    mayDesignateArtificialOrModified a b c d true = false := by
  simp [mayDesignateArtificialOrModified]

/-! ## Art. 51.º — Derrogações -/

/-- Kind of water body. -/
inductive WaterBodyKind | surface | groundwater
  deriving DecidableEq, Repr

/-- Source: Lei 58/2005 [corpo] art. 51 n.º 1 (vigor 1900-01-01). Less stringent environmental objectives may be adopted when
the water body is so affected by human activity (per the analyses of art. 30 n.º 2) or its natural state is such that
reaching the objectives is infeasible or disproportionately expensive, and, besides the requirements of art. 52, all of:
a) the needs served by the activity cannot be met by a better environmental option without disproportionate cost; b) for
surface water, the highest possible ecological and chemical status is ensured; c) for groundwater, the least possible
change of status; d) no further deterioration; e) the less stringent objectives and their justification are in the plan and
reviewed every six years. -/
def lessStringentObjectivesAllowed (kind : WaterBodyKind) (infeasibleOrDisproportionate art52Met
    needsMeetableByBetterOption highestPossibleStatusEnsured leastPossibleChangeEnsured noFurtherDeterioration
    inPlanAndReviewedSixYearly : Bool) : Bool :=
  infeasibleOrDisproportionate && art52Met && !needsMeetableByBetterOption
    && (match kind with
        | .surface => highestPossibleStatusEnsured
        | .groundwater => leastPossibleChangeEnsured)
    && noFurtherDeterioration && inPlanAndReviewedSixYearly

/-- Requirements of art. 51 n.º 3 a) to e) for a temporary deterioration to be justified. -/
def temporaryDeteriorationJustified (allMeasuresToAvoidFurtherDeterioration conditionsIndicatedInPlan
    measuresInProgramme analysedAnnuallyAndRestorationSought summaryInNextPlanUpdate : Bool) : Bool :=
  allMeasuresToAvoidFurtherDeterioration && conditionsIndicatedInPlan && measuresInProgramme
    && analysedAnnuallyAndRestorationSought && summaryInNextPlanUpdate

/-- Requirements of art. 51 n.º 5 a) to d) for permitted non-compliance. -/
def nonComplianceRequirements (allFeasibleMitigation reasonsInPlanReviewedSixYearly overridingPublicInterestOrBenefits
    notAchievableByBetterMeans : Bool) : Bool :=
  allFeasibleMitigation && reasonsInPlanReviewedSixYearly && overridingPublicInterestOrBenefits
    && notAchievableByBetterMeans

/-- Source: Lei 58/2005 [corpo] art. 51 n.º 4 e 5 (vigor 1900-01-01). Non-compliance with the objectives is admissible when it
results from recent physical changes or level changes (a) or, for a water body of Excelente class, from new sustainable
development activities (b), and the requirements of n.º 5 and of art. 52 are observed. -/
def nonComplianceAdmissible (recentPhysicalOrLevelChanges newSustainableActivityExcelenteToGood art52Met : Bool)
    (n5 : Bool) : Bool :=
  (recentPhysicalOrLevelChanges || newSustainableActivityExcelenteToGood) && n5 && art52Met

/-- Source: Lei 58/2005 [corpo] art. 51 n.º 2 e 3 (vigor 1900-01-01). Temporary deterioration is not a failure to meet the
objectives when it results from unforeseen or exceptional circumstances, exceptional natural causes or force majeure, or
unforeseeable accidents; art. 52 is observed; and, read literally, "os requisitos dos n.os 3 e 4" are observed, i.e. both
the justification of n.º 3 and an admissibility trigger of n.º 4 a) or b) (with n.º 5 and art. 52, for which `n4Admissible`
stands). -/
def temporaryDeterioration (cause : Bool) (art52Met n3Justified n4Admissible : Bool) : Bool :=
  cause && art52Met && n3Justified && n4Admissible

/-- Alternative reading of art. 51 n.º 2: only the requirements of n.º 3 apply (the reference to n.º 4 being ignored). -/
def temporaryDeteriorationN3Only (cause : Bool) (art52Met n3Justified : Bool) : Bool :=
  cause && art52Met && n3Justified

/-- Third reading of art. 51 n.º 2: the requirements of n.º 4 are those it names, «os requisitos do
n.º 5 e do artigo 52.º» (`n5Met`), without the cases of its alíneas a) and b). -/
def temporaryDeteriorationN5 (cause : Bool) (art52Met n3Justified n5Met : Bool) : Bool :=
  cause && art52Met && n3Justified && n5Met

/-- The third reading lies between the other two: the literal one implies it, and it implies the one
of n.º 3 only. -/
theorem third_reading_between (c a j p s n5 : Bool) :
    (temporaryDeterioration c a j (nonComplianceAdmissible p s a n5) = true →
      temporaryDeteriorationN5 c a j n5 = true) ∧
    (temporaryDeteriorationN5 c a j n5 = true → temporaryDeteriorationN3Only c a j = true) := by
  revert c a j p s n5
  decide

/-- The two readings of art. 51 n.º 2 differ: a flood (cause), art. 52 and n.º 3 observed, but no recent physical change nor
new sustainable activity (so n.º 4 not admissible), is a justified temporary deterioration only on the n.º 3 reading. -/
theorem readings_differ :
    temporaryDeterioration true true true false = false ∧ temporaryDeteriorationN3Only true true true = true := by
  decide

/-- The literal reading implies the n.º 3-only reading: it is strictly stricter, never more permissive. -/
theorem literal_implies_n3only (c a j n : Bool) :
    temporaryDeterioration c a j n = true → temporaryDeteriorationN3Only c a j = true := by
  cases c <;> cases a <;> cases j <;> cases n <;> simp [temporaryDeterioration, temporaryDeteriorationN3Only]

/-- For groundwater, the surface-only condition b) is irrelevant (and conversely). -/
theorem kind_selects_condition (i a n d p : Bool) :
    lessStringentObjectivesAllowed .surface i a n true false d p
      = lessStringentObjectivesAllowed .surface i a n true true d p
    ∧ lessStringentObjectivesAllowed .groundwater i a n false true d p
      = lessStringentObjectivesAllowed .groundwater i a n true true d p := by
  cases i <;> cases a <;> cases n <;> cases d <;> cases p <;> simp [lessStringentObjectivesAllowed]

/-! ## Art. 54.º — Monitorização -/

/-- Source: Lei 58/2005 [corpo] art. 54 n.º 2 (vigor 1900-01-01). The national monitoring programme had to be operational
by 2006 (year ≤ 2006). -/
def monitoringProgrammeOnTime (operationalYear : Nat) : Bool := operationalYear ≤ 2006

/-- Source: Lei 58/2005 [corpo] art. 54 n.º 3 e 4 (vigor 1900-01-01). Content of the programme: for surface waters volume,
level or flow (as relevant to ecological and chemical status and ecological potential) and the parameters of ecological
state, chemical state and ecological potential; for groundwater the chemical and quantitative status. -/
def monitoringProgrammeContentOk (surfaceVolumeLevelFlow surfaceStateParameters groundwaterChemical
    groundwaterQuantitative : Bool) : Bool :=
  surfaceVolumeLevelFlow && surfaceStateParameters && groundwaterChemical && groundwaterQuantitative

/-! ## Art. 61.º — Utilizações sujeitas a concessão -/

/-- Purposes of private use of public-domain water resources (art. 61 a) to d)). -/
inductive ConcessionPurpose
  | publicSupply
  /-- irrigation of an area, in square metres -/
  | irrigation (squareMetres : Nat)
  | tourismBuildingOnHydricDomainLand
  | energy
  deriving DecidableEq, Repr

/-- Source: Lei 58/2005 [corpo] art. 61 a) a d) (vigor 1900-01-01). Prior concession is required for
abstraction for public supply, abstraction for irrigation of an area above 50 ha (500 000 m²), use
of public hydric domain land for tourist developments and similar, and abstraction for energy
production. -/
def purposeNeedsConcession : ConcessionPurpose → Bool
  | .publicSupply => true
  | .irrigation m2 => 500000 < m2
  | .tourismBuildingOnHydricDomainLand => true
  | .energy => true

/-- Source: Lei 58/2005 [corpo] art. 61 e) (vigor 1900-01-01). Construction of hydraulic infrastructure intended for the
purposes of alíneas a) to d) needs prior concession (only when the purpose served is itself one of those, so irrigation of
50 ha or less is not). -/
def infrastructureNeedsConcession (servedPurpose : ConcessionPurpose) : Bool := purposeNeedsConcession servedPurpose

/-- Irrigation cliff: exactly 50 ha needs no concession, 50.5 ha does, and the same for the
infrastructure serving it. -/
theorem irrigation_threshold :
    purposeNeedsConcession (.irrigation 500000) = false ∧
    purposeNeedsConcession (.irrigation 505000) = true ∧
    infrastructureNeedsConcession (.irrigation 500000) = false := by decide

/-- Irrigation need for concession is monotone in the area. -/
theorem irrigation_monotone (a b : Nat) (h : a ≤ b) :
    purposeNeedsConcession (.irrigation a) = true → purposeNeedsConcession (.irrigation b) = true := by
  simp [purposeNeedsConcession]; omega

end Law.Acts.Lei_58_2005.P001
