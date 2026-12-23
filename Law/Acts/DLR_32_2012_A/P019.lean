import Law.Common

/-!
# DLR 32/2012/A — Azores air-quality regime, batch 019 (arts. 2, 3, 9, 11, 14, 16, 17)

## Articles formalized (all [decreto])
* art. 2 — scope: the n.º 3 exclusions from the prevention measures of arts. 39.º ff. (≤ 200 kWth combustion
  installations, emergency generators save art. 55.º n.º 4, HVAC / indoor air under DLR 16/2009/A, R&D-only
  installations) and the n.º 5 precedence of the PCIP licence for emissions.
* art. 3 — the definitions that carry a decidable test: a) seasonal activity (≤ 6 months), g) «aglomeração»,
  j) «alteração substancial» (25 %), k) AOT40, x) «caudal de gasolina», dd) COV (0,01 kPa), iii) «gasolina»
  (27,6 kPa), kkk) large combustion plant (≥ 50 MWth), pppp) near obstacle (≤ 300 m), sss)/ttt) existing / new
  installation (12 months), vv)/ww) existing / new service station (1 January 2012).
* art. 9 — single zone for the whole land territory, and the three agglomeration criteria of n.º 3.
* art. 11 — pollutants with assessment thresholds, and when the zone classification must be reviewed.
* art. 14 — minimum number of sampling points (annex VI A) and the at most 50 % reduction of n.º 3.
* art. 16 — when fixed ozone measurements are compulsory.
* art. 17 — ozone sampling points: annex X A minimum, reduction conditions, NO₂ at ≥ 50 % of the points,
  annex X B regime, at least one precursor point in the Azores.

## Modelling choices and readings
* Annex values (annex III thresholds, annex VI A / X A / X B minimum point counts, annex VIII C long-term
  objectives) are not in this batch: they are parameters.
* Densities are never rounded: "densidade > D hab./km²" is `pop * 1 000 000 > D * area_m²`.
* Art. 3 j): "um aumento em 25 % da capacidade nominal" is read as an increase of at least 25 %; the mass-flow
  branch says "superior a 25 %" (strict) and counts both increases and decreases ("variação").
* Art. 3 k): "entre as 8 e as 20 horas" is read as the hourly values whose start hour h satisfies 8 ≤ h < 20
  (12 values a day); hours are given already in Central European Time.
* Art. 3 sss): the entry-into-force date of the diploma is a parameter (it is not in this batch); "12 meses após"
  is the same calendar day one year later.
* Art. 11 n.º 2 "pelo menos de cinco em cinco anos": the review is due once five calendar years have passed
  since the last classification.
* Judgment calls (significant change, sufficiency of supplementary methods, "tecnicamente justificado") are
  `Bool` inputs.

## Notes (not findings)
* Art. 3 g) and art. 9 n.º 3 give two different tests for «aglomeração» (150 000 / 25 000 inhabitants with
  > 500 hab./km² against a city of > 15 000 inhabitants or ≥ / > 2 500 hab./km²). Art. 9 n.º 3 is expressly
  "para efeitos da avaliação e gestão da qualidade do ar" and is the designation rule actually applied, so it
  governs as the special rule; `aglomeracao_tests_diverge` shows the two tests part in both directions.
* Art. 16 n.º 1 (some year *above* the long-term objective) and art. 17 n.º 7 (every year *below* it) leave the
  case of a year exactly at the objective to the general rule of art. 17 n.º 2 (`ozone_boundary_year`). Harmless.
* Art. 14 n.º 3 caps the reduction of points at 50 %; art. 17 n.º 3 for ozone has no cap beyond one point per
  agglomeration (`ozone_reduction_uncapped`). This follows the different texts, not an error.
* Art. 2 n.º 3 d) cites "Diretiva n.º 2002/91/CE" and c) "Diretiva n.º 2009/91/CE" for the same DLR 16/2009/A;
  a citation slip that changes no rule.

## Findings
* Art. 3 vv)/ww): a station is «existente» by a fact «antes de 1 de janeiro de 2012» and «nova» by
  one «após 1 de janeiro de 2012». As written, both leave out the day itself
  (`station_jan1_2012_neither`). Only this gap in the words is claimed. That a station escapes the
  Stage II duties of arts. 71 and 100 n.º 3 is not: each alínea lists several alternative facts
  (construction, planning authorisation, building licence, licence of use), and one of them before
  or after the day is enough. The module gives each station a single date, so
  `single_date_jan1_2012_no_stageII` is about a station whose every fact falls on that day. If
  «após» means "from that day on", there is no gap; no definition encodes this reading.

## Left out
Pure definitions with no test (most of art. 3), art. 2 n.os 1, 2 and 4 (scope statements and savings clauses),
art. 9 n.º 4 / art. 17 n.º 9 (by portaria / per annex XI), art. 14 n.º 1 and art. 17 n.º 1 (location per annexes).
-/

namespace Law.Acts.DLR_32_2012_A.P019

open Law

/-! ## Art. 2 — scope -/

/-- Source: DLR 32/2012/A [decreto] art. 2 n.º 3 a) (vigor 1900-01-01). Combustion installations of ≤ 200 kWth are outside the prevention measures. -/
def smallCombustionExcluded (thermalKW : Nat) : Bool := thermalKW ≤ 200

/-- A source of emissions, with the facts that art. 2 n.º 3 turns on. -/
structure Source where
  isCombustionInstallation : Bool
  thermalKW : Nat
  isEmergencyGenerator : Bool
  /-- HVAC system to which DLR 16/2009/A applies (n.º 3 c). -/
  hvacUnderDLR16 : Bool
  /-- indoor air of a building under art. 51.º of DLR 16/2009/A (n.º 3 d). -/
  indoorAirUnderArt51 : Bool
  /-- used exclusively for research, development or testing of new products or processes (n.º 3 e). -/
  exclusivelyRnD : Bool

/-- Which prevention provision (arts. 39.º ff.) is being applied. -/
inductive PreventionProvision
  | art55n4      -- record of operating hours and fuel use (art. 55.º n.º 4)
  | otherArt39ff
  deriving DecidableEq, Repr

/-- Source: DLR 32/2012/A [decreto] art. 2 n.º 3 (vigor 1900-01-01). Whether a prevention provision of arts. 39.º ff. applies to a source; emergency generators keep art. 55.º n.º 4. -/
def preventionApplies (s : Source) (p : PreventionProvision) : Bool :=
  let generatorOut := s.isEmergencyGenerator && p != .art55n4
  !((s.isCombustionInstallation && smallCombustionExcluded s.thermalKW) || generatorOut ||
    s.hvacUnderDLR16 || s.indoorAirUnderArt51 || s.exclusivelyRnD)

/-- Which regime governs emissions to air. -/
inductive EmissionsRegime | pcipLicence | thisDiploma
  deriving DecidableEq, Repr

/-- Source: DLR 32/2012/A [decreto] art. 2 n.º 5 (vigor 1900-01-01). Installations with a PCIP environmental licence under DLR 30/2010/A: that regime prevails for emissions to air. -/
def emissionsRegime (pcipLicensed : Bool) : EmissionsRegime :=
  if pcipLicensed then .pcipLicence else .thisDiploma

/-- An emergency generator that is otherwise in scope is still bound by art. 55.º n.º 4 and by nothing else. -/
theorem generator_only_art55n4 (s : Source) (hg : s.isEmergencyGenerator = true)
    (hc : s.isCombustionInstallation = false) (h1 : s.hvacUnderDLR16 = false)
    (h2 : s.indoorAirUnderArt51 = false) (h3 : s.exclusivelyRnD = false) :
    preventionApplies s .art55n4 = true ∧ preventionApplies s .otherArt39ff = false := by
  simp [preventionApplies, hg, hc, h1, h2, h3]

/-! ## Art. 3 — definitions with a test -/

/-- Source: DLR 32/2012/A [decreto] art. 3 a) (vigor 2026-04-10). Seasonal activity: confined to a season of the year and not more than six months of operation in a calendar year. -/
def isSeasonal (confinedToSeason : Bool) (monthsInCalendarYear : Nat) : Bool :=
  confinedToSeason && monthsInCalendarYear ≤ 6

/-- Source: DLR 32/2012/A [decreto] art. 3 g) (vigor 2026-04-10). «Aglomeração»: conurbation with > 150 000 inhabitants, or 25 000–150 000 inhabitants with density > 500 hab./km² (area in m²). -/
def aglomeracaoArt3 (pop areaM2 : Nat) : Bool :=
  pop > 150000 || (25000 ≤ pop && pop ≤ 150000 && pop * 1000000 > 500 * areaM2)

/-- Source: DLR 32/2012/A [decreto] art. 3 j) (vigor 2026-04-10). «Alteração substancial» for installations outside PCIP: capacity +25 % or more, mass flow of any pollutant varying by more than 25 %, or the licensing entity's technically justified judgement. PCIP installations use their own regime (input). -/
def alteracaoSubstancial (pcip : Bool) (pcipDefinitionMet : Bool)
    (oldCap newCap : Nat) (oldFlow newFlow : Nat) (judgedSignificant : Bool) : Bool :=
  if pcip then pcipDefinitionMet
  else 4 * newCap ≥ 5 * oldCap ||
       4 * ((newFlow : Int) - oldFlow).natAbs > 1 * oldFlow ||
       judgedSignificant

/-- Source: DLR 32/2012/A [decreto] art. 3 k) (vigor 2026-04-10). AOT40 (µg/m³·h): sum of (c − 80) over hourly ozone values c > 80 µg/m³ taken between 8 and 20 h CET. Each entry is (start hour, concentration). -/
def aot40 (hourly : List (Nat × Nat)) : Nat :=
  hourly.foldr (fun (h, c) acc => if 8 ≤ h ∧ h < 20 then (c - 80) + acc else acc) 0

/-- AOT40 ignores every hour at or below 80 µg/m³. -/
theorem aot40_zero_below (hourly : List (Nat × Nat)) (h : ∀ p ∈ hourly, p.2 ≤ 80) : aot40 hourly = 0 := by
  induction hourly with
  | nil => rfl
  | cons p t ih =>
    obtain ⟨hh, c⟩ := p
    have hc : c ≤ 80 := h (hh, c) (List.mem_cons_self ..)
    have ht := ih (fun q hq => h q (List.mem_cons_of_mem _ hq))
    simp only [aot40, List.foldr] at ht ⊢
    split <;> omega

/-- Source: DLR 32/2012/A [decreto] art. 3 x) (vigor 2026-04-10). «Caudal de gasolina»: the largest annual quantity loaded into mobile containers in one of the three preceding years. -/
def caudalGasolina (y1 y2 y3 : Nat) : Nat := max y1 (max y2 y3)

/-- Source: DLR 32/2012/A [decreto] art. 3 dd) (vigor 2026-04-10). COV: organic compound other than methane with vapour pressure ≥ 0,01 kPa (10 Pa) at 293,15 K, or equivalent volatility in the conditions of use. -/
def isCOV (organic isMethane : Bool) (vapourPressurePa : Nat) (equivalentVolatility : Bool) : Bool :=
  organic && !isMethane && (vapourPressurePa ≥ 10 || equivalentVolatility)

/-- Source: DLR 32/2012/A [decreto] art. 3 iii) (vigor 2026-04-10). «Gasolina»: petroleum derivative for motor vehicles with Reid vapour pressure ≥ 27,6 kPa, LPG excluded. -/
def isGasolina (petroleumDerivative forMotorVehicles isLPG : Bool) (reidPa : Nat) : Bool :=
  petroleumDerivative && forMotorVehicles && !isLPG && reidPa ≥ 27600

/-- Source: DLR 32/2012/A [decreto] art. 3 kkk) (vigor 2026-04-10). Large combustion plant: energy production with thermal input ≥ 50 MWth (in kW), whatever the fuel. -/
def isLargeCombustionPlant (forEnergyProduction : Bool) (thermalKW : Nat) : Bool :=
  forEnergyProduction && thermalKW ≥ 50000

/-- The art. 2 n.º 3 a) exclusion never touches a large combustion plant. -/
theorem large_plant_never_small_excluded (e : Bool) (kw : Nat) (h : isLargeCombustionPlant e kw = true) :
    smallCombustionExcluded kw = false := by
  simp [isLargeCombustionPlant, smallCombustionExcluded] at *; omega

/-- Source: DLR 32/2012/A [decreto] art. 3 pppp) (vigor 2026-04-10). Near obstacle: any obstacle within 300 m of the source, the stack's own building included. -/
def isNearObstacle (isStackBuilding : Bool) (distanceM : Nat) : Bool :=
  isStackBuilding || distanceM ≤ 300

/-- Same date one calendar year later (used for "12 meses após"). -/
def plusOneYear (d : Date) : Date := { d with y := d.y + 1 }

/-- Source: DLR 32/2012/A [decreto] art. 3 sss) (vigor 2026-04-10). Existing installation: licensed by the entry into force (`eif`), or with an admissible application filed by then that is granted and starts operating within 12 months of that date. -/
def isExistingInstallation (eif : Date) (licensedOn : Option Date)
    (appFiledOn : Option Date) (appAdmissible granted : Bool) (startedOn : Option Date) : Bool :=
  (match licensedOn with | some d => decide (d ≤ eif) | none => false) ||
  (match appFiledOn, startedOn with
   | some f, some s => decide (f ≤ eif) && appAdmissible && granted && decide (s ≤ plusOneYear eif)
   | _, _ => false)

/-- Source: DLR 32/2012/A [decreto] art. 3 ttt) (vigor 2026-04-10). New installation: any installation that is not existing. -/
def isNewInstallation (eif : Date) (licensedOn appFiledOn : Option Date) (appAdmissible granted : Bool)
    (startedOn : Option Date) : Bool :=
  !isExistingInstallation eif licensedOn appFiledOn appAdmissible granted startedOn

/-- 1 January 2012, the cut-off of art. 3 vv)/ww). -/
def stationCutoff : Date := ⟨2012, 1, 1⟩

/-- Source: DLR 32/2012/A [decreto] art. 3 vv) (vigor 2026-04-10). Existing service station: built or authorised/licensed before 1 January 2012. -/
def isExistingStation (authorisedOn : Date) : Bool := decide (authorisedOn < stationCutoff)

/-- Source: DLR 32/2012/A [decreto] art. 3 ww) (vigor 2026-04-10). New service station: built or authorised/licensed after 1 January 2012. -/
def isNewStation (authorisedOn : Date) : Bool := decide (stationCutoff < authorisedOn)

/-- Finding, in the words only: «antes de» and «após» leave out 1 January 2012 itself. A station
with another fact of art. 3 vv) or ww) before or after that day is classified by it. -/
theorem station_jan1_2012_neither :
    isExistingStation ⟨2012, 1, 1⟩ = false ∧ isNewStation ⟨2012, 1, 1⟩ = false := by decide

/-- And that is the only date that falls through. -/
theorem station_classes_cover_other_dates (d : Date) (h : d.key ≠ stationCutoff.key) :
    isExistingStation d = true ∨ isNewStation d = true := by
  simp only [isExistingStation, isNewStation, decide_eq_true_eq]
  show d.key < stationCutoff.key ∨ stationCutoff.key < d.key
  omega

/-- Source: DLR 32/2012/A [decreto] art. 71 (vigor 1900-01-01). Stage II duty: new stations, or existing ones under substantial renovation, not used solely for new-vehicle manufacture/supply, with annual throughput > 500 m³, or > 100 m³ if inside a permanent residential/work building. -/
def stageIIDutyArt71 (authorisedOn : Date) (substantialRenovation onlyNewVehicles : Bool)
    (annualM3 : Nat) (inHabitedBuilding : Bool) : Bool :=
  (isNewStation authorisedOn || (isExistingStation authorisedOn && substantialRenovation)) &&
  !onlyNewVehicles && (annualM3 > 500 || (annualM3 > 100 && inHabitedBuilding))

/-- Source: DLR 32/2012/A [decreto] art. 100 n.º 3 (vigor 1900-01-01). Existing stations with annual throughput > 3 000 m³ must have Stage II by 31 December 2018. -/
def stageIIDutyArt100 (authorisedOn : Date) (annualM3 : Nat) : Bool :=
  isExistingStation authorisedOn && annualM3 > 3000

/-- A station whose only date is 1 January 2012 has no Stage II duty here. Not a finding: one of the
other facts of art. 3 vv) or ww) (construction, planning authorisation, licences) on another day is
enough to bring the station under art. 71 or art. 100 n.º 3. -/
theorem single_date_jan1_2012_no_stageII (ren onlyNew inB : Bool) (q : Nat) :
    stageIIDutyArt71 ⟨2012, 1, 1⟩ ren onlyNew q inB = false ∧
    stageIIDutyArt100 ⟨2012, 1, 1⟩ q = false := by
  simp [stageIIDutyArt71, stageIIDutyArt100, station_jan1_2012_neither]

/-! ## Art. 9 — zones and agglomerations -/

inductive Zone | azores
  deriving DecidableEq, Repr

/-- Source: DLR 32/2012/A [decreto] art. 9 n.º 2 (vigor 1900-01-01). The whole land territory of the Azores is a single assessment zone. -/
def zoneOf (_place : α) : Zone := .azores

/-- A candidate area under art. 9 n.º 3. -/
structure Area where
  isCity : Bool
  /-- resident population at the last available census -/
  pop : Nat
  areaM2 : Nat
  /-- (parishes) whether it lies inside a city qualifying under alínea a) -/
  insideQualifyingCity : Bool
  isParish : Bool
  /-- population of the densest square kilometre of the locality -/
  densestKm2Pop : Nat

/-- Source: DLR 32/2012/A [decreto] art. 9 n.º 3 (vigor 1900-01-01). Agglomeration: a) city with > 15 000 residents; b) parish outside such cities with density ≥ 2 500 hab./km²; c) locality with at least one km² above 2 500 hab./km². -/
def aglomeracaoArt9 (a : Area) : Bool :=
  (a.isCity && a.pop > 15000) ||
  (a.isParish && !a.insideQualifyingCity && a.pop * 1000000 ≥ 2500 * a.areaM2) ||
  a.densestKm2Pop > 2500

/-- Note: the art. 3 g) and art. 9 n.º 3 tests part in both directions: a sparse 20 000-resident city is an
agglomeration only under art. 9; a sparse 200 000-resident conurbation that is not a city and has no km²
above 2 500 hab. is one only under art. 3 g). -/
theorem aglomeracao_tests_diverge :
    (aglomeracaoArt9 ⟨true, 20000, 100000000, false, false, 300⟩ = true ∧
      aglomeracaoArt3 20000 100000000 = false) ∧
    (aglomeracaoArt9 ⟨false, 200000, 1000000000, false, false, 2000⟩ = false ∧
      aglomeracaoArt3 200000 1000000000 = true) := by decide

/-! ## Art. 11 — assessment regime -/

inductive Pollutant
  | SO2 | NO2 | NOx | PM10 | PM25 | Pb | benzene | CO | ozone
  deriving DecidableEq, Repr

/-- Source: DLR 32/2012/A [decreto] art. 11 n.º 1 (vigor 1900-01-01). Pollutants to which the upper/lower assessment thresholds of annex III A apply (ozone is not one of them). -/
def hasAssessmentThresholds : Pollutant → Bool
  | .ozone => false
  | _ => true

/-- Source: DLR 32/2012/A [decreto] art. 11 n.os 2-3 (vigor 1900-01-01). The classification of the zone and each agglomeration must be reviewed at least every five years, and whenever activities relevant to those pollutants change significantly. -/
def classificationReviewDue (lastReview today : Date) (significantChange : Bool) : Bool :=
  decide (⟨lastReview.y + 5, lastReview.m, lastReview.d⟩ ≤ today) || significantChange

/-! ## Art. 14 — sampling points (SO₂, NOx, PM, Pb, benzene, CO) -/

/-- Source: DLR 32/2012/A [decreto] art. 14 n.os 2-3 (vigor 1900-01-01). Per pollutant in an agglomeration: at least the annex VI A minimum; if fixed measurements are supplemented and conditions a) and b) hold, a reduction of at most 50 %. -/
def pointsCompliantArt14 (supplemented condA condB : Bool) (annexMin points : Nat) : Bool :=
  if supplemented && condA && condB then 2 * points ≥ annexMin else points ≥ annexMin

/-- The reduction never goes below half of the annex minimum. -/
theorem art14_at_least_half (s a b : Bool) (m p : Nat) (h : pointsCompliantArt14 s a b m p = true) :
    2 * p ≥ m := by
  unfold pointsCompliantArt14 at h; split at h <;> simp at h <;> omega

/-! ## Art. 16 — ozone assessment criteria -/

/-- Source: DLR 32/2012/A [decreto] art. 16 (vigor 1900-01-01). Fixed ozone measurements are compulsory if the annex VIII C long-term objective was exceeded in one of the last five years; with fewer years of data, the exceedance is established by combining campaigns, inventories and modelling (input). -/
def fixedOzoneMandatory (yearlyMax : List Nat) (lto : Nat) (estimatedExceedance : Bool) : Bool :=
  if yearlyMax.length ≥ 5 then (yearlyMax.take 5).any (· > lto) else estimatedExceedance

/-! ## Art. 17 — ozone sampling points -/

/-- Inputs for checking an agglomeration's ozone network. -/
structure OzoneNetwork where
  points : Nat
  no2Points : Nat
  /-- fixed measurements supplemented by modelling / indicative measurements -/
  supplemented : Bool
  condA : Bool
  condB : Bool
  /-- NO₂ measured at every point other than rural background stations (n.º 3 d) -/
  no2AtAllNonRural : Bool
  /-- the last five yearly maxima, most recent first -/
  lastFive : List Nat
  annexAMin : Nat
  annexBMin : Nat

/-- Source: DLR 32/2012/A [decreto] art. 17 n.º 7 (vigor 1900-01-01). Annex X B applies where in each of the five previous years concentrations were below the long-term objective. -/
def annexBRegime (lastFive : List Nat) (lto : Nat) : Bool :=
  lastFive.length = 5 && lastFive.all (· < lto)

/-- Source: DLR 32/2012/A [decreto] art. 17 n.os 2, 3, 5, 7 (vigor 1900-01-01). Number of ozone points: annex X B regime if n.º 7 applies; otherwise annex X A minimum, which may be reduced (no cap) if supplemented, a)–b) hold, at least one point per agglomeration and NO₂ at all non-rural points; NO₂ at ≥ 50 % of the annex X A points. -/
def ozoneNetworkCompliant (n : OzoneNetwork) (lto : Nat) : Bool :=
  let count :=
    if annexBRegime n.lastFive lto then n.points ≥ n.annexBMin
    else if n.supplemented && n.condA && n.condB && n.no2AtAllNonRural then n.points ≥ 1
    else n.points ≥ n.annexAMin
  count && 2 * n.no2Points ≥ n.annexAMin

/-- Source: DLR 32/2012/A [decreto] art. 17 n.º 8 (vigor 1900-01-01). At least one sampling point for ozone precursors must operate in the Azores. -/
def precursorNetworkCompliant (precursorPoints : Nat) : Bool := precursorPoints ≥ 1

/-- Note: a year exactly at the long-term objective triggers neither art. 16 n.º 1 nor art. 17 n.º 7. -/
theorem ozone_boundary_year (lto : Nat) :
    fixedOzoneMandatory [lto, 0, 0, 0, 0] lto false = false ∧ annexBRegime [lto, 0, 0, 0, 0] lto = false := by
  simp [fixedOzoneMandatory, annexBRegime]

/-- Outside the boundary case the two triggers are complementary. -/
theorem ozone_triggers_complementary (l : List Nat) (lto : Nat) (h5 : l.length = 5) (hb : ∀ x ∈ l, x ≠ lto) :
    fixedOzoneMandatory l lto false = !annexBRegime l lto := by
  have ht : l.take 5 = l := List.take_of_length_le (by omega)
  simp only [fixedOzoneMandatory, annexBRegime, h5, ht, Nat.le_refl, if_true, decide_true, Bool.true_and]
  cases hany : l.any (· > lto) with
  | true =>
    obtain ⟨x, hx, hgt⟩ := List.any_eq_true.mp hany
    have : l.all (· < lto) = false := by
      apply Bool.eq_false_iff.mpr; intro hall
      have := List.all_eq_true.mp hall x hx; simp at this hgt; omega
    simp [this]
  | false =>
    have : l.all (· < lto) = true := by
      apply List.all_eq_true.mpr; intro x hx
      have h1 : ¬ x > lto := by
        intro hgt; have := List.any_eq_false.mp hany x hx; simp at this; omega
      have := hb x hx; simp; omega
    simp [this]

/-- Note: with supplementary methods the ozone network may shrink to one point, whereas art. 14 stops at half. -/
theorem ozone_reduction_uncapped :
    ozoneNetworkCompliant ⟨1, 5, true, true, true, true, [100, 0, 0, 0, 0], 10, 2⟩ 50 = true ∧
    pointsCompliantArt14 true true true 10 1 = false := by decide

end Law.Acts.DLR_32_2012_A.P019
