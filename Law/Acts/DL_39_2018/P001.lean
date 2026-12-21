import Law.Common

/-!
# Decreto-Lei 39/2018 (emissões de poluentes para o ar: médias instalações de combustão e outras), batch 001

## Articles formalized
art. 2 (scope and exclusions), art. 3 (definitions that carry a numeric or decidable test), art. 6 (TEAR procedure
deadlines), art. 8 (operator obligations with deadlines), art. 11 n.ºs 3 to 5, art. 13, art. 14, art. 15 (monitoring
regimes by mass flow, MIC floors), art. 16 (reporting), art. 19 (derogations), art. 20 (exemptions), art. 21 (compliance
with the VLE), art. 22 (tolerances), art. 23, art. 25, art. 26 (chimneys), art. 34 (TEAR fee), art. 39 (reports to the
Commission), art. 42 (transitional deadlines).

## Modelling choices and readings
* Thermal power is a natural number of kW (1 MW = 1000 kW). Mass flows, emission values and VLE are naturals in one
  common unit chosen by the caller. The annex thresholds (annex II part 1 n.º 1) and the entry-into-force date of the
  decree-law are parameters: they are outside the articles of this batch.
* Administrative deadlines of art. 6, 14 and 23 are counted in plain days/hours by the caller (no calendar of working
  days, which the text does not specify); deadlines that the text fixes as dates use `Law.Date`.
* "até 1 de janeiro de 2030" (art. 20 n.º 1) is read as inclusive; "superior, em três metros" (art. 26 n.º 6) as
  "at least 3 m above"; "superior, em pelo menos um metro" (art. 26 n.ºs 8, 9) as "at least 1 m above".
* Moving averages (art. 15 n.º 6, art. 20 n.ºs 2 and 5): annual hours are listed most recent first; the average is taken
  over the years available, up to the 5 (existing) or 3 (new) years named in the text, so that a young installation
  can qualify. Art. 15 n.º 6 says "inferior a 500 horas" (strict) while art. 20 n.ºs 2 and 5 say "não ... mais de 500"
  (non-strict); both are kept as written (`boundary_500_hours_differs`).
* Art. 3 dd) iv: the condition "desde que entre em funcionamento até à entrada em vigor" is read as applying to both
  limbs (operating before, or licensed before 2017-12-19).
* Art. 3 r) ii and y) ii: a liquid petroleum fuel whose distillation cannot be determined by ASTM D86 is heavy fuel oil
  and never gasóleo (gasóleo ii requires measured distillation values).
* Art. 13 n.º 2: "a partir da data de obtenção do TEAR ou da data da sua entrada em funcionamento" is ambiguous; both
  readings are computed (`FirstMonitoringReading`).
* Art. 15 n.ºs 4 and 5 are permissions ("pode"); where a source is below the medium threshold and the relief does not
  apply, art. 15 says nothing on frequency (`Regime.unspecified`).
* Art. 15 n.º 10 ("pelo menos") is read in one variant as a floor on top of the flow regime (`micInterval`), the other
  variant ignores it for lack of an express override.
* Art. 21 n.º 2: "cumulativamente" is taken literally in `continuousCompliantLiteral`; the variant in which alínea d)
  replaces alínea b) for coal-fired MIC is `continuousCompliantOverride`.
* Art. 20 n.º 1: the exemption is from all VLE of annex III part 1 (SO2, NOx, particles); the caps the text gives (SO2
  1100, particles 150 mg/Nm3) bind the VLE that the authority then sets. Alínea c) is not restricted to existing MIC.

## Findings
* `d_redundant_literal` / `override_strictly_weaker`: art. 21 n.º 2 b) caps the daily average of an MIC at 110 % of the
  VLE and requires all of a) to d) "cumulativamente"; alínea d) allows 150 % for MIC with only coal boilers. Read
  cumulatively d) is implied by b) and can never bind, while on the override reading it widens the limit. The text does
  not say which. Depends on reading "cumulativamente" literally: if d) replaces b) for these
  MIC, there is no defect.

## Observations that are not findings
* `flow_class_partition`: the thresholds of art. 14 n.º 2 and art. 15 n.ºs 1, 4, 5 partition mass flows
  without gaps or overlaps (given min ≤ medium ≤ max).
* `mic_gap_closed_by_n10`, `mic_floor_changes_relief`: for MIC the floor of art. 15 n.º 10 fills the gap left by n.ºs 4
  and 5 or overrides their relief, depending on the reading.
* `tolerance_window_16_to_24`: after 16 consecutive hours the tolerance of art. 22 n.º 2 is exhausted, but the duty to
  reduce, stop or switch fuel of art. 11 n.º 4 only arises after 24 hours.
* `last_moment_request_pays_fee`: an existing MIC above 5 MW that files at the last moment allowed by art. 6 n.º 2 pays the fee.
* `readings_immediate_vs_48h`: art. 8 j) says "imediatamente" for the communication of a VLE breach while art. 23 n.º 1
  allows "no prazo máximo de 48 horas"; they are compatible if "imediatamente" is the stricter duty.

## Left out
Art. 3 alíneas other than those formalized (technical glossary); art. 8 a), b), c), e), l), m); art. 11 n.ºs 1 and 2;
art. 13 n.ºs 6 and 9 and 11 (cross-references to annexes); art. 14 n.º 1 beyond the link to continuous monitoring; art. 15
n.ºs 7 to 9 and 13 (rotation plans); art. 21 n.º 4; art. 23 n.º 4; art. 26 n.ºs 3 to 5 beyond the authorisation flag;
art. 34 n.º 4 (amounts set by portaria); art. 39 n.º 2.
-/

namespace Law.Acts.DL_39_2018.P001

open Law

/-! ## Helpers -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` days. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-- Last day of the month `m` of year `y`. -/
def lastDay (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

def onOrBefore (o : Option Date) (d : Date) : Bool :=
  match o with
  | some x => decide (x ≤ d)
  | none => false

def strictlyBefore (o : Option Date) (d : Date) : Bool :=
  match o with
  | some x => decide (x < d)
  | none => false

/-- Operating-hour limit shared by arts. 8 f) and 20: 500 h/year, or 1000 h/year for MIC used for heat in exceptional
cold or emergency. -/
def hourLimit (emergencyCold : Bool) : Nat := if emergencyCold then 1000 else 500

/-- Moving average test: the annual hours (most recent first), restricted to the last `n` years available, average at
most `limit` (`sum ≤ limit * count`). An empty history never qualifies. -/
def avgWithin (n limit : Nat) (hours : List Nat) : Bool :=
  !(hours.take n).isEmpty && decide ((hours.take n).sum ≤ limit * (hours.take n).length)

/-! ## Art. 2 — scope -/

/-- A source of emissions with the facts that art. 2 looks at. Power in kW. -/
structure Plant where
  isCombustion : Bool
  powerKW : Nat
  complexOfNewMIC : Bool              -- n.º 1 b): complex made of new MIC (annex III part 1 n.º 1)
  isDL127Chapter3Combustion : Bool    -- n.º 1 b): complex is a combustion installation under DL 127/2013 chapter III
  industrialActivityAnnexI2 : Bool    -- n.º 1 c): activity listed in annex I part 2
  isProcessFurnaceOrDryer : Bool
  wasteActivity : Bool                -- n.º 1 f)
  emergencyGenerator : Bool           -- n.º 2 a)
  researchTesting : Bool              -- n.º 2 b)
  crematorium : Bool                  -- n.º 2 c)
  blastFurnaceHeatExchanger : Bool    -- n.º 2 d)
  coveredByDL236or47 : Bool           -- n.º 2 e)
  onLivestockFarm : Bool              -- n.º 2 f)
  farmTotalKW : Nat
  onlyPoultryLitterSlurry : Bool
  directSpaceHeatingWorkplace : Bool  -- n.º 2 g)
  propulsionEquipment : Bool          -- n.º 2 h)
  offshoreTurbineOrEngine : Bool      -- n.º 2 i)

/-- Source: DL 39/2018 [decreto] art. 2 n.º 1 a) (vigor 2026-06-27). Medium combustion installation (MIC): combustion
installation with rated thermal input of at least 1 MW and less than 50 MW. -/
def isMIC (p : Plant) : Bool := p.isCombustion && 1000 ≤ p.powerKW && p.powerKW < 50000

/-- Source: DL 39/2018 [decreto] art. 2 n.º 1 (vigor 2026-06-27). Covered by one of the limbs a), b), c), f) of n.º 1
(d and e are revoked); c) excludes combustion installations, process furnaces and dryers below 1 MW, f) excludes
combustion installations below 1 MW. -/
def inScopeLimbs (p : Plant) : Bool :=
  isMIC p
  || (p.complexOfNewMIC && !p.isDL127Chapter3Combustion)
  || (p.industrialActivityAnnexI2 && !((p.isCombustion || p.isProcessFurnaceOrDryer) && p.powerKW < 1000))
  || (p.wasteActivity && !(p.isCombustion && p.powerKW < 1000))

/-- Source: DL 39/2018 [decreto] art. 2 n.º 2 (vigor 2026-06-27). Exclusions a) to i). -/
def excluded (p : Plant) : Bool :=
  p.emergencyGenerator || p.researchTesting || p.crematorium || p.blastFurnaceHeatExchanger || p.coveredByDL236or47
  || (p.onLivestockFarm && p.farmTotalKW ≤ 5000 && p.onlyPoultryLitterSlurry)
  || p.directSpaceHeatingWorkplace || p.propulsionEquipment || p.offshoreTurbineOrEngine

/-- Source: DL 39/2018 [decreto] art. 2 n.º 1 e n.º 2 (vigor 2026-06-27). The decree-law applies to a source covered by
n.º 1 that is not excluded by n.º 2. -/
def inScope (p : Plant) : Bool := inScopeLimbs p && !excluded p

/-- Source: DL 39/2018 [decreto] art. 2 n.º 3 (vigor 2026-06-27). The regime applies subsidiarily to installations under
DL 127/2013 in the matters that decree-law does not regulate. -/
def appliesSubsidiarily (coveredByDL127 matterRegulatedByDL127 : Bool) : Bool :=
  coveredByDL127 && !matterRegulatedByDL127

/-- Source: DL 39/2018 [decreto] art. 8 h) (vigor 2026-06-27). The record of operating hours of emergency generators is
kept even though they are excluded from the scope by art. 2 n.º 2 a). -/
def emergencyGeneratorHoursRecord (p : Plant) : Bool := p.emergencyGenerator

/-- A MIC shaped plant used in examples. -/
def exampleMIC (kw : Nat) : Plant :=
  { isCombustion := true, powerKW := kw, complexOfNewMIC := false, isDL127Chapter3Combustion := false,
    industrialActivityAnnexI2 := false, isProcessFurnaceOrDryer := false, wasteActivity := false,
    emergencyGenerator := false, researchTesting := false, crematorium := false, blastFurnaceHeatExchanger := false,
    coveredByDL236or47 := false, onLivestockFarm := false, farmTotalKW := 0, onlyPoultryLitterSlurry := false,
    directSpaceHeatingWorkplace := false, propulsionEquipment := false, offshoreTurbineOrEngine := false }

theorem mic_boundaries :
    isMIC (exampleMIC 999) = false ∧ isMIC (exampleMIC 1000) = true ∧ isMIC (exampleMIC 49999) = true
      ∧ isMIC (exampleMIC 50000) = false := by decide

/-- A bare combustion installation of exactly 50 MW is covered by no limb of n.º 1: neither a MIC nor, unless it is an
industrial or waste activity or a complex of new MIC, in scope. -/
theorem combustion_50MW_not_in_scope : inScope (exampleMIC 50000) = false := by decide

theorem emergency_generator_excluded (p : Plant) (h : p.emergencyGenerator = true) : inScope p = false := by
  simp [inScope, excluded, h]

theorem excluded_never_in_scope (p : Plant) (h : excluded p = true) : inScope p = false := by
  simp [inScope, h]

/-! ## Art. 3 — definitions with a decidable test -/

/-- Source: DL 39/2018 [decreto] art. 3 b) (vigor 2026-06-27). Seasonal activity: limited to a season of the year and
not totalling more than 6 months of operation in a calendar year. -/
def isSeasonal (limitedToSeason : Bool) (monthsOfOperation : Nat) : Bool := limitedToSeason && monthsOfOperation ≤ 6

/-- Source: DL 39/2018 [decreto] art. 3 x) (vigor 2026-06-27). Natural gas: free methane whose inert gases and other
constituents are at most 20 % by volume (`inertMilliPercent` in milli-percent, 20 % = 20000). -/
def isNaturalGas (freeMethane : Bool) (inertMilliPercent : Nat) : Bool := freeMethane && inertMilliPercent ≤ 20000

/-- A liquid fuel, with the data art. 3 r) and y) look at. Distillation shares are in milli-percent by volume. -/
structure Fuel where
  nc : Option Nat                 -- NC code as an 8-digit number, e.g. 2710 19 25 = 27101925
  liquidPetroleum : Bool
  heavyOilCategory : Bool         -- falls in the category of heavy oil for use as fuel (r ii)
  astmD86Determinable : Bool
  distilled250 : Nat              -- % by volume distilled at 250 ºC, losses included
  distilled350 : Nat              -- % by volume distilled at 350 ºC, losses included

def gasoilNC : List Nat := [27101925, 27101929, 27101947, 27101948, 27102017, 27102019]

/-- Source: DL 39/2018 [decreto] art. 3 y) (vigor 2026-06-27). Gasóleo: NC 2710 19 25, 29, 47, 48, 2710 20 17 or 19; or
a liquid petroleum fuel with less than 65 % distilled at 250 ºC and at least 85 % at 350 ºC (ASTM D86). -/
def isGasoil (f : Fuel) : Bool :=
  (match f.nc with | some c => gasoilNC.contains c | none => false)
  || (f.liquidPetroleum && f.astmD86Determinable && decide (f.distilled250 < 65000) && decide (85000 ≤ f.distilled350))

/-- Source: DL 39/2018 [decreto] art. 3 r) (vigor 2026-06-27). Heavy fuel oil: NC 2710 19 51 to 2710 19 68, 2710 20 31,
35 or 39; or a liquid petroleum fuel other than gasóleo that is in the heavy oil category with less than 65 % distilled at
250 ºC; a petroleum product whose distillation cannot be determined by ASTM D86 is also heavy fuel oil. -/
def isHeavyFuelOil (f : Fuel) : Bool :=
  (match f.nc with
    | some c => (decide (27101951 ≤ c) && decide (c ≤ 27101968)) || c == 27102031 || c == 27102035 || c == 27102039
    | none => false)
  || (f.liquidPetroleum && !isGasoil f
      && (!f.astmD86Determinable || (f.heavyOilCategory && decide (f.distilled250 < 65000))))

theorem gasoil_and_heavy_disjoint_without_nc (f : Fuel) (h : f.nc = none) :
    ¬ (isGasoil f = true ∧ isHeavyFuelOil f = true) := by
  intro ⟨hg, hh⟩
  simp [isHeavyFuelOil, h, hg] at hh

/-- Source: DL 39/2018 [decreto] art. 3 z) (vigor 2026-06-27). Emergency generator: stationary internal combustion engine
used only on power failures not controlled by the operator, running only in emergencies or tests. -/
def isEmergencyGenerator (stationaryICE onlyOnUncontrolledPowerFailure onlyEmergencyOrTest : Bool) : Bool :=
  stationaryICE && onlyOnUncontrolledPowerFailure && onlyEmergencyOrTest

/-- Source: DL 39/2018 [decreto] art. 3 j) (vigor 2026-06-27). Volatile organic compound: vapour pressure of at least
0,01 kPa (10 Pa) at 293,15 K (29315 centikelvin), or equivalent volatility in the conditions of use. -/
def isVOC (vapourPressurePa : Nat) (tCentiK : Nat) (equivalentVolatility : Bool) : Bool :=
  (decide (10 ≤ vapourPressurePa) && tCentiK == 29315) || equivalentVolatility

/-- Source: DL 39/2018 [decreto] art. 3 k) (vigor 2026-06-27). Normal conditions: 273,15 K (27315 centikelvin) and
101,3 kPa (1013 in units of 100 Pa). -/
def isNormalConditions (tCentiK pHectoPa : Nat) : Bool := tCentiK == 27315 && pHectoPa == 1013

/-- Source: DL 39/2018 [decreto] art. 3 ii) (vigor 2026-06-27). Isolated micro-grid: 1996 annual consumption below 500 GWh
and no connection to other grids. -/
def isMicroGrid (consumption1996GWh : Nat) (connectedToOtherGrid : Bool) : Bool :=
  decide (consumption1996GWh < 500) && !connectedToOtherGrid

/-- Source: DL 39/2018 [decreto] art. 3 uu) (vigor 2026-06-27). Small isolated grid: 1996 annual consumption below
3000 GWh and less than 5 % of annual consumption obtained by interconnection (`interconnectionMilliPercent`). -/
def isSmallIsolatedGrid (consumption1996GWh interconnectionMilliPercent : Nat) : Bool :=
  decide (consumption1996GWh < 3000) && decide (interconnectionMilliPercent < 5000)

/-- Source: DL 39/2018 [decreto] art. 3 pp) (vigor 2026-06-27). Nearby obstacle: an obstacle within 300 m of the source
(including the building where the chimney stands) that meets the conditions of art. 26 (`meetsArt26Conditions`). -/
def isNearbyObstacle (distanceM : Nat) (meetsArt26Conditions : Bool) : Bool :=
  decide (distanceM ≤ 300) && meetsArt26Conditions

/-- The facts art. 3 dd) looks at (dates are those of the file or event). -/
structure Installation where
  licensedOrAuthorised : Option Date
  applicationReadyToBeProcessed : Option Date
  favourableDecision : Bool
  startOfOperation : Option Date
  priorNotice : Option Date            -- mera comunicação prévia
  isMIC : Bool

/-- Source: DL 39/2018 [decreto] art. 3 dd) (vigor 2026-06-27). Existing installation, given the date `entry` of entry
into force of the decree-law: i) licensed by then; ii) application ready to be processed by then, favourable decision and
operating within 12 months after; iii) prior notice by then; iv) MIC operating before then or licensed before
2017-12-19 and operating by then. -/
def isExistingInstallation (entry : Date) (i : Installation) : Bool :=
  onOrBefore i.licensedOrAuthorised entry
  || (onOrBefore i.applicationReadyToBeProcessed entry && i.favourableDecision
      && onOrBefore i.startOfOperation (addMonths entry 12))
  || onOrBefore i.priorNotice entry
  || (i.isMIC && (strictlyBefore i.startOfOperation entry || strictlyBefore i.licensedOrAuthorised ⟨2017, 12, 19⟩)
      && onOrBefore i.startOfOperation entry)

/-- Source: DL 39/2018 [decreto] art. 3 ee) (vigor 2026-06-27). New installation: any installation that is not existing. -/
def isNewInstallation (entry : Date) (i : Installation) : Bool := !isExistingInstallation entry i

/-- The 2017-12-19 licence limb of art. 3 dd) iv adds nothing to dd) i: an installation licensed before 2017-12-19 was
licensed by the entry into force (which is later). -/
theorem dd_iv_licence_limb_subsumed (entry : Date) (i : Installation) (d : Date)
    (hl : i.licensedOrAuthorised = some d) (h1 : d < ⟨2017, 12, 19⟩) (h2 : (⟨2017, 12, 19⟩ : Date) ≤ entry) :
    onOrBefore i.licensedOrAuthorised entry = true := by
  have h1' : d.key < (⟨2017, 12, 19⟩ : Date).key := h1
  have h2' : (⟨2017, 12, 19⟩ : Date).key ≤ entry.key := h2
  have : d ≤ entry := Nat.le_of_lt (Nat.lt_of_lt_of_le h1' h2')
  simp [onOrBefore, hl, this]

/-! ## Art. 42 — transitional deadlines (needed by art. 6 n.º 2) -/

/-- Categories of existing installations of art. 42 n.ºs 1 to 4. -/
inductive TearCategory
  | micAbove5MW        -- n.º 1
  | mic1To5MW          -- n.º 2
  | dl127Chapter5Only  -- n.º 3
  | art2c_f            -- n.º 4: existing installations and activities of art. 2 n.º 1 c) and f)
  deriving DecidableEq, Repr

/-- Source: DL 39/2018 [decreto] art. 42 n.ºs 1 a 4 (vigor 2026-06-27). Date on which the TEAR must be valid: 2024-01-01
for existing MIC above 5 MW, 2029-01-01 for the other categories. -/
def tearValidBy : TearCategory → Date
  | .micAbove5MW => ⟨2024, 1, 1⟩
  | _ => ⟨2029, 1, 1⟩

/-- Source: DL 39/2018 [decreto] art. 42 n.ºs 1 e 2 (vigor 2026-06-27). Category of an existing MIC by thermal power in
kW: above 5 MW, or from 1 MW to 5 MW inclusive; below 1 MW or 50 MW and above are not MIC. -/
def micCategory (powerKW : Nat) : Option TearCategory :=
  if 5000 < powerKW && powerKW < 50000 then some .micAbove5MW
  else if 1000 ≤ powerKW && powerKW ≤ 5000 then some .mic1To5MW
  else none

theorem mic_category_partition (kw : Nat) (h1 : 1000 ≤ kw) (h2 : kw < 50000) :
    (micCategory kw = some .micAbove5MW ↔ 5000 < kw) ∧ (micCategory kw = some .mic1To5MW ↔ kw ≤ 5000) := by
  by_cases h : 5000 < kw
  · have : ¬ kw ≤ 5000 := by omega
    simp [micCategory, h, h2, this]
  · have h' : kw ≤ 5000 := by omega
    simp [micCategory, h, h1, h']

/-- Source: DL 39/2018 [decreto] art. 6 n.º 2 (vigor 2026-06-27). Latest date to apply for the TEAR: 60 days before the
date of art. 42 n.ºs 1 to 4 (art. 42 gives `tearValidBy`). -/
def latestTearRequest (c : TearCategory) : Date := subDays (tearValidBy c) 60

theorem latest_request_dates :
    latestTearRequest .micAbove5MW = ⟨2023, 11, 2⟩ ∧ latestTearRequest .mic1To5MW = ⟨2028, 11, 2⟩ := by
  constructor <;> (unfold latestTearRequest tearValidBy subDays; decide)

/-- Source: DL 39/2018 [decreto] art. 42 n.ºs 5 e 6 (vigor 2026-06-27). Whether the VLE of annex III part 2 still apply on
`today` to an existing MIC: until 2024-12-31 above 5 MW, until 2029-12-31 at 5 MW or below. -/
def part2VLEApply (powerKW : Nat) (existing : Bool) (today : Date) : Bool :=
  existing && (if 5000 < powerKW then decide (today ≤ ⟨2024, 12, 31⟩) else decide (today ≤ ⟨2029, 12, 31⟩))

/-- Source: DL 39/2018 [decreto] art. 42 n.º 7 (vigor 2026-06-27). Existing installations subject to the VLE of the portaria
have two years from its entry into force to adapt; until then the annexes IV, V and VI of Portaria 286/93 remain in force. -/
def portariaAdaptationEnd (portariaInForce : Date) : Date := addMonths portariaInForce 24

/-- Source: DL 39/2018 [decreto] art. 42 n.º 7 (vigor 2026-06-27). Old VLE (Portaria 286/93) still apply on `today`. -/
def oldPortariaVLEApply (portariaInForce today : Date) : Bool := decide (today ≤ portariaAdaptationEnd portariaInForce)

/-! ## Art. 6 — TEAR procedure (days counted by the caller) -/

/-- Source: DL 39/2018 [decreto] art. 6 n.º 3 (vigor 2026-06-27). The coordinating entity forwards the request to the
competent entity within 5 days of receiving it. -/
def forwardDeadline (receivedByCoordinator : Nat) : Nat := receivedByCoordinator + 5

/-- Source: DL 39/2018 [decreto] art. 6 n.º 4 (vigor 2026-06-27). The competent entity checks the instruction of the
request within 10 days (counted from its receipt by the competent entity, a reading: the text gives no trigger). -/
def instructionCheckDeadline (receivedByCompetent : Nat) : Nat := receivedByCompetent + 10

/-- The three decisions of art. 6 n.º 4. -/
inductive Step4
  | requestMore         -- a)
  | rejectLiminarily    -- b)
  | proceed             -- c)
  deriving DecidableEq, Repr

/-- Source: DL 39/2018 [decreto] art. 6 n.º 4 (vigor 2026-06-27). Which decisions are open to the competent entity:
a) request rectification or missing elements, only once, when the request is deficient but curable; b) reject outright when
the deficiency cannot be cured; c) proceed (read: when the request is duly instructed). -/
def step4Open (duly curable alreadyAskedOnce : Bool) : Step4 → Bool
  | .requestMore => !duly && curable && !alreadyAskedOnce
  | .rejectLiminarily => !duly && !curable
  | .proceed => duly

/-- Under this reading, a deficient but curable request after the single request already made has no decision open. -/
theorem step4_gap_after_single_request :
    step4Open false true true .requestMore = false ∧ step4Open false true true .rejectLiminarily = false
      ∧ step4Open false true true .proceed = false := by decide

/-- Source: DL 39/2018 [decreto] art. 6 n.º 5 (vigor 2026-06-27). The operator has 45 days to send what was requested,
without prejudice to deadlines of the specific regimes (`withinSpecificRegimes`); otherwise the competent entity rejects
the request outright. Returns `true` when outright rejection follows. -/
def liminarRejectionAfterRequest (requestedOn : Nat) (repliedOn : Option Nat) (withinSpecificRegimes : Bool) : Bool :=
  match repliedOn with
  | some r => decide (requestedOn + 45 < r) || !withinSpecificRegimes
  | none => true

/-- Source: DL 39/2018 [decreto] art. 6 n.ºs 7 e 8 (vigor 2026-06-27). Deadline for the decision: 30 days from receipt by
the coordinating entity, extended by each suspension from the request for information to the receipt of all the elements
(each suspension is a pair `(requestedOn, receivedOn)`). -/
def decisionDeadline (receivedByCoordinator : Nat) (suspensions : List (Nat × Nat)) : Nat :=
  receivedByCoordinator + 30 + (suspensions.map fun s => s.2 - s.1).sum

theorem decision_deadline_no_suspension (r : Nat) : decisionDeadline r [] = r + 30 := by
  simp [decisionDeadline]

theorem decision_deadline_ge (r : Nat) (s : List (Nat × Nat)) : r + 30 ≤ decisionDeadline r s := by
  unfold decisionDeadline; omega

/-- If the coordinating entity forwards on day 5 and the competent entity checks on day 10 after that, only 15 of the 30
days remain for the technical assessment (no suspension). -/
theorem remaining_after_check (r : Nat) :
    decisionDeadline r [] - instructionCheckDeadline (forwardDeadline r) = 15 := by
  simp [decisionDeadline, instructionCheckDeadline, forwardDeadline]

/-- Source: DL 39/2018 [decreto] art. 6 n.º 9 (vigor 2026-06-27). For a MIC the request must contain the information of
annex I part 1. -/
def requestComplete (isMICRequest containsAnnexIPart1 : Bool) : Bool := !isMICRequest || containsAnnexIPart1

/-! ## Art. 8 — operator obligations with a deadline or threshold -/

/-- Source: DL 39/2018 [decreto] art. 8 d) (vigor 2026-06-27). Malfunction or failure of the gas treatment system must be
notified to the CCDR within 48 hours. -/
def notifyFailureOnTime (hoursSinceFailure : Nat) : Bool := decide (hoursSinceFailure ≤ 48)

/-- Source: DL 39/2018 [decreto] art. 8 f) (vigor 2026-06-27). Operating hours (and, if required, fuel type and quantity)
must be recorded and communicated for installations operating at most 500 h/year, or 1000 h/year in the exceptional cold
or emergency case of art. 20. -/
def hoursRecordRequired (annualHours : Nat) (emergencyCold : Bool) : Bool := decide (annualHours ≤ hourLimit emergencyCold)

/-- Source: DL 39/2018 [decreto] art. 8 g) (vigor 2026-06-27). The data referred to must be kept for at least six years
(72 months from the date of the record). -/
def retainUntil (recordDate : Date) : Date := addMonths recordDate 72

/-- Source: DL 39/2018 [decreto] art. 8 i) (vigor 2026-06-27). Permanent total or partial cessation of activity that
deactivates emission sources is communicated within 30 days of the deactivation. -/
def cessationNoticeDeadline (deactivation : Date) : Date := Date.addDays deactivation 30

/-- Source: DL 39/2018 [decreto] art. 8 j) (vigor 2026-06-27). A breach of a VLE is communicated "imediatamente":
reading A, no delay at all. -/
def immediateNoticeOnTime (hoursSinceBreach : Nat) : Bool := hoursSinceBreach == 0

/-- Source: DL 39/2018 [decreto] art. 8 k) (vigor 2026-06-27). Corrective measures adopted after a VLE breach are reported
within 48 hours. -/
def correctiveMeasuresReportOnTime (hoursSinceBreach : Nat) : Bool := decide (hoursSinceBreach ≤ 48)

/-- Source: DL 39/2018 [decreto] art. 23 n.º 1 (vigor 1900-01-01). The operator communicates a VLE breach to the competent
entity within 48 hours at most and adopts at once corrective measures including a surveillance programme. -/
def breachNoticeOnTime (hoursSinceBreach : Nat) : Bool := decide (hoursSinceBreach ≤ 48)

/-- Source: DL 39/2018 [decreto] art. 23 n.º 1 (vigor 1900-01-01). The corrective measures must include a surveillance
programme (`hasSurveillanceProgramme`). -/
def correctiveMeasuresAdequate (adopted hasSurveillanceProgramme : Bool) : Bool := adopted && hasSurveillanceProgramme

/-- The two readings of art. 8 j) against art. 23 n.º 1 differ exactly for delays of 1 to 48 hours. -/
theorem readings_immediate_vs_48h (h : Nat) :
    (breachNoticeOnTime h = true ∧ immediateNoticeOnTime h = false) ↔ (1 ≤ h ∧ h ≤ 48) := by
  simp [breachNoticeOnTime, immediateNoticeOnTime]; omega

/-- Art. 15 n.º 6 says "inferior a 500 horas" and art. 20 n.º 2 "não ... mais do que 500 horas": a source with an average
of exactly 500 h/year is exempt under art. 20 but gets no relief under art. 15 n.º 6. -/
theorem boundary_500_hours_differs :
    avgWithin 5 500 [500, 500, 500, 500, 500] = true ∧ decide (500 < 500) = false := by decide

/-! ## Art. 11 n.ºs 3 to 5 — treatment systems -/

/-- Source: DL 39/2018 [decreto] art. 11 n.º 3 (vigor 2026-06-27). Unavailability of the abatement equipment must not
exceed 120 hours in a calendar year. -/
def unavailabilityWithinLimit (hoursInCalendarYear : Nat) : Bool := decide (hoursInCalendarYear ≤ 120)

/-- Source: DL 39/2018 [decreto] art. 11 n.º 4 (vigor 2026-06-27). If normal operation cannot be restored the operator must
within 24 hours reduce or stop, or run on cleaner fuels. Returns `true` when the operator is in breach. -/
def mustActBreach (cannotReturnToNormal : Bool) (hoursSinceFailure : Nat) (acted : Bool) : Bool :=
  cannotReturnToNormal && decide (24 < hoursSinceFailure) && !acted

/-- Source: DL 39/2018 [decreto] art. 11 n.º 5 (vigor 2026-06-27). MIC operators that use a gas treatment system to meet the
VLE must keep a record or information proving its continuous and effective operation. -/
def treatmentRecordRequired (isMICOperator usesTreatmentToMeetVLE : Bool) : Bool := isMICOperator && usesTreatmentToMeetVLE

/-! ## Art. 22 — tolerances -/

/-- Source: DL 39/2018 [decreto] art. 22 n.ºs 1 e 2 (vigor 1900-01-01). Exceptional and duly grounded exceedances of the VLE
during failure or malfunction of the treatment system: each episode at most 16 consecutive hours, total at most 120 hours
per calendar year and per point source (`episodes` in hours, one calendar year, one source). -/
def toleranceWithinLimits (exceptionalAndGrounded : Bool) (episodes : List Nat) : Bool :=
  exceptionalAndGrounded && episodes.all (· ≤ 16) && decide (episodes.sum ≤ 120)

/-- Source: DL 39/2018 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Tolerated situations must be communicated to the competent
entity within 48 hours. -/
def toleranceNoticeOnTime (hoursSince : Nat) : Bool := decide (hoursSince ≤ 48)

theorem seven_full_episodes_ok : toleranceWithinLimits true (List.replicate 7 16) = true := by decide
theorem eight_full_episodes_too_many : toleranceWithinLimits true (List.replicate 8 16) = false := by decide

/-- Between 16 and 24 hours into a failure that cannot be reversed, the tolerance of art. 22 n.º 2 is exhausted for that
episode, yet the duty to act of art. 11 n.º 4 has not yet arisen. -/
theorem tolerance_window_16_to_24 (h : Nat) (hh : 16 < h ∧ h ≤ 24) :
    toleranceWithinLimits true [h] = false ∧ mustActBreach true h false = false := by
  obtain ⟨h1, h2⟩ := hh
  simp [toleranceWithinLimits, mustActBreach]
  omega

/-! ## Art. 13, 14, 15 — monitoring -/

inductive Pollutant | so2 | nox | particles | co | other
  deriving DecidableEq, Repr

/-- Source: DL 39/2018 [decreto] art. 13 n.ºs 1 e 3 (vigor 2026-06-27). Monitoring is mandatory for emissions subject to a
VLE; MIC operators must also monitor CO. -/
def monitoringRequired (hasVLE isMICOperator : Bool) (p : Pollutant) : Bool :=
  hasVLE || (isMICOperator && p == .co)

/-- How the first monitoring deadline of art. 13 n.º 2 is anchored. -/
inductive FirstMonitoringReading
  | fromEarlier   -- the earlier of TEAR date and start of operation
  | fromLater     -- the later of the two
  deriving DecidableEq, Repr

/-- Source: DL 39/2018 [decreto] art. 13 n.º 2 (vigor 2026-06-27). New installations make their first monitoring within four
months of obtaining the TEAR or of entering into operation ("ou"): the two readings anchor on the earlier or the later date. -/
def firstMonitoringDeadline (r : FirstMonitoringReading) (tear start : Date) : Date :=
  match r with
  | .fromEarlier => addMonths (if tear ≤ start then tear else start) 4
  | .fromLater => addMonths (if tear ≤ start then start else tear) 4

theorem first_monitoring_readings_differ :
    firstMonitoringDeadline .fromEarlier ⟨2025, 1, 10⟩ ⟨2025, 3, 1⟩ = ⟨2025, 5, 10⟩
    ∧ firstMonitoringDeadline .fromLater ⟨2025, 1, 10⟩ ⟨2025, 3, 1⟩ = ⟨2025, 7, 1⟩ := by decide

/-- Source: DL 39/2018 [decreto] art. 13 n.º 5 (vigor 2026-06-27). Measurements must be taken in normal and representative
operating conditions, excluding start-up and shutdown. -/
def measurementValid (normalAndRepresentative duringStartupOrShutdown : Bool) : Bool :=
  normalAndRepresentative && !duringStartupOrShutdown

/-- Standards families of art. 13 n.ºs 7 and 8. -/
inductive Standard | cen | iso | nationalOrInternationalEquivalent | other
  deriving DecidableEq, Repr

/-- Source: DL 39/2018 [decreto] art. 13 n.ºs 7 e 8 (vigor 2026-06-27). Sampling, analysis, quality assurance and reference
methods follow CEN standards; only if none exists, ISO standards or national or international standards of equivalent
scientific quality. -/
def standardAcceptable (cenStandardExists : Bool) (s : Standard) : Bool :=
  if cenStandardExists then s == .cen else s == .iso || s == .nationalOrInternationalEquivalent

/-- Source: DL 39/2018 [decreto] art. 13 n.º 10 (vigor 2026-06-27). For MIC burning several fuels, monitoring is done on the
fuel or mixture likely to give the highest emissions and over a period representing normal operation. -/
def multiFuelMonitoringValid (worstEmittingFuelOrMixture representsNormalOperation : Bool) : Bool :=
  worstEmittingFuelOrMixture && representsNormalOperation

/-- Mass-flow thresholds of annex II part 1 n.º 1 (parameters). -/
structure Thresholds where
  min : Nat
  medium : Nat
  max : Nat

def Thresholds.ordered (th : Thresholds) : Prop := th.min ≤ th.medium ∧ th.medium ≤ th.max

/-- Classes of mass flow created by the thresholds. -/
inductive FlowClass
  | aboveMax        -- over the maximum threshold
  | mediumToMax     -- from the medium threshold up to and including the maximum
  | minToMedium     -- from the minimum threshold up to below the medium
  | belowMin
  deriving DecidableEq, Repr

/-- Source: DL 39/2018 [decreto] art. 13 n.º 4 (vigor 2026-06-27). The frequency of monitoring depends on the emitted mass
flow against the thresholds of annex II part 1 n.º 1. -/
def flowClass (th : Thresholds) (flow : Nat) : FlowClass :=
  if th.max < flow then .aboveMax
  else if th.medium ≤ flow then .mediumToMax
  else if th.min ≤ flow then .minToMedium
  else .belowMin

/-- The classes match the wording of art. 14 n.º 2 (flow over the maximum) and art. 15 n.º 1 (at most the maximum and at
least the medium): no gap and no overlap at the thresholds. -/
theorem flow_class_partition (th : Thresholds) (h : th.ordered) (flow : Nat) :
    (flowClass th flow = .aboveMax ↔ th.max < flow)
    ∧ (flowClass th flow = .mediumToMax ↔ flow ≤ th.max ∧ th.medium ≤ flow)
    ∧ (flowClass th flow = .minToMedium ↔ flow < th.medium ∧ th.min ≤ flow)
    ∧ (flowClass th flow = .belowMin ↔ flow < th.min) := by
  obtain ⟨h1, h2⟩ := h
  unfold flowClass
  by_cases a : th.max < flow <;> by_cases b : th.medium ≤ flow <;> by_cases c : th.min ≤ flow <;>
    simp [a, b, c] <;> omega

/-- Source: DL 39/2018 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Emissions whose mass flow exceeds the maximum threshold
are monitored continuously, with automatic measuring systems (art. 14 n.º 1 and art. 25). -/
def continuousMonitoringRequired (th : Thresholds) (flow : Nat) : Bool := decide (th.max < flow)

/-- Source: DL 39/2018 [decreto] art. 14 n.ºs 3 e 4 (vigor 1900-01-01). Where continuous monitoring is technically impossible
the operator submits an alternative plan, which APA decides within 30 days of receiving it (days counted by the caller). -/
def alternativePlanDecisionDeadline (receivedByAPA : Nat) : Nat := receivedByAPA + 30

/-- Frequency regimes of art. 14 and art. 15. -/
inductive Regime
  | continuous
  | twicePerYear           -- n.º 1: two measurements per calendar year, at least two months apart
  | everyThreeYears        -- n.º 4
  | everyFiveYears         -- n.º 5
  | unspecified            -- art. 15 gives no frequency (relief not available)
  deriving DecidableEq, Repr

/-- Source: DL 39/2018 [decreto] art. 15 n.ºs 1, 4, 5 e 9 (vigor 2026-06-27). Frequency regime of a pollutant: twice per
year from the medium threshold up to the maximum; at most once every 3 years below the medium threshold (not below the
minimum) and once every 5 years below the minimum, both only if the flow is consistently below, the operating conditions are
unchanged, and the source is not one of several identical sources (n.º 9). -/
def regime (th : Thresholds) (flow : Nat) (consistentlyBelow unchanged multipleSources : Bool) : Regime :=
  match flowClass th flow with
  | .aboveMax => .continuous
  | .mediumToMax => .twicePerYear
  | .minToMedium => if consistentlyBelow && unchanged && !multipleSources then .everyThreeYears else .unspecified
  | .belowMin => if consistentlyBelow && unchanged && !multipleSources then .everyFiveYears else .unspecified

/-- Source: DL 39/2018 [decreto] art. 15 n.º 1 (vigor 2026-06-27). Two point measurements in a calendar year must be at
least two months apart (`later` on or after `earlier` plus two months), within the same year. -/
def twiceInYearValid (earlier later : Date) : Bool :=
  decide (earlier.y = later.y) && decide (addMonths earlier 2 ≤ later)

/-- Source: DL 39/2018 [decreto] art. 15 n.º 3 (vigor 2026-06-27). For point sources of seasonal activities under n.º 1,
at least one measurement per year while they operate (instead of two). -/
def measurementsRequiredPerYear (seasonal : Bool) : Nat := if seasonal then 1 else 2

/-- Source: DL 39/2018 [decreto] art. 15 n.º 2 (vigor 2026-06-27). The competent entity may demand a different frequency
when it finds, with reasons, that n.º 1 monitoring is insufficient. -/
def differentFrequencyMayBeRequired (reasoned insufficient : Bool) : Bool := reasoned && insufficient

/-- Source: DL 39/2018 [decreto] art. 15 n.º 6 (vigor 2026-06-27). Point sources of installations operating less than
500 hours a year on a moving average over 5 years (existing) or 3 years (new) are monitored at least every 5 years. -/
def lowHoursFiveYearRegime (existing : Bool) (annualHours : List Nat) : Bool :=
  let n := if existing then 5 else 3
  !(annualHours.take n).isEmpty && decide ((annualHours.take n).sum < 500 * (annualHours.take n).length)

/-- Source: DL 39/2018 [decreto] art. 15 n.º 10 (vigor 2026-06-27). Minimum monitoring frequency for MIC, in months between
measurements: 36 for 1 MW to 20 MW inclusive, 12 above 20 MW. -/
def micFloorMonths (powerKW : Nat) : Option Nat :=
  if 1000 ≤ powerKW && powerKW ≤ 20000 then some 36 else if 20000 < powerKW then some 12 else none

/-- Interval between measurements, in months, of a regime (`none` when unspecified or continuous). -/
def Regime.months : Regime → Option Nat
  | .twicePerYear => some 6
  | .everyThreeYears => some 36
  | .everyFiveYears => some 60
  | _ => none

/-- Source: DL 39/2018 [decreto] art. 15 n.ºs 4, 5 e 10 (vigor 2026-06-27). Maximum months between measurements of a MIC,
with (`floorApplies`) or without n.º 10 acting as a floor on top of the flow regime. -/
def micInterval (floorApplies : Bool) (powerKW : Nat) (r : Regime) : Option Nat :=
  if floorApplies then
    match r.months, micFloorMonths powerKW with
    | some a, some b => some (min a b)
    | none, some b => if r == .continuous then none else some b
    | a, none => a
  else r.months

/-- For a MIC of 5 MW whose flow is consistently below the minimum threshold, art. 15 n.º 5 alone gives 5 years, but with
n.º 10 as a floor it is 3 years. -/
theorem mic_floor_changes_relief :
    micInterval false 5000 .everyFiveYears = some 60 ∧ micInterval true 5000 .everyFiveYears = some 36 := by decide

/-- Where art. 15 gives no frequency (n.º 4 or 5 relief unavailable), n.º 10 supplies one for a MIC. -/
theorem mic_gap_closed_by_n10 :
    micInterval false 5000 .unspecified = none ∧ micInterval true 5000 .unspecified = some 36 := by decide

/-- Source: DL 39/2018 [decreto] art. 15 n.º 11 (vigor 2026-06-27). Alternative to n.º 10 for MIC under art. 20 n.ºs 2 and 5:
periodic measurements at least whenever the hours exceed three times (1 MW to 20 MW) or once (above 20 MW) the average
maximum annual hours (`avgMaxHours`, 500 under art. 20). -/
def alternativeHoursThreshold (powerKW avgMaxHours : Nat) : Option Nat :=
  if 1000 ≤ powerKW && powerKW ≤ 20000 then some (3 * avgMaxHours)
  else if 20000 < powerKW then some avgMaxHours else none

/-- Source: DL 39/2018 [decreto] art. 15 n.º 12 (vigor 2026-06-27). Periodic measurements are never less frequent than once
every five years: a measurement is due when the hours since the previous one exceed the threshold of n.º 11 or five years
(60 months) have passed. -/
def alternativeMeasurementDue (powerKW avgMaxHours hoursSince monthsSince : Nat) : Bool :=
  decide (60 ≤ monthsSince)
  || (match alternativeHoursThreshold powerKW avgMaxHours with | some t => decide (t < hoursSince) | none => false)

theorem alternative_due_after_five_years (kw avg h : Nat) : alternativeMeasurementDue kw avg h 60 = true := by
  simp [alternativeMeasurementDue]

/-! ## Art. 16 — reporting -/

inductive Recipient | apa | ccdr
  deriving DecidableEq, Repr

/-- Source: DL 39/2018 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Results go to APA if at least one pollutant is monitored
continuously, otherwise to the territorially competent CCDR. -/
def resultsRecipient (atLeastOneContinuous : Bool) : Recipient := if atLeastOneContinuous then .apa else .ccdr

/-- Source: DL 39/2018 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Continuous monitoring results of month `m` of year `y` are
sent by the end of the following month. -/
def continuousReportDeadline (y m : Nat) : Date := if m = 12 then lastDay (y + 1) 1 else lastDay y (m + 1)

/-- Source: DL 39/2018 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Spot-measurement results are reported within 45 calendar
days of the measurement. -/
def spotReportDeadline (measured : Date) : Date := Date.addDays measured 45

/-- Source: DL 39/2018 [decreto] art. 16 n.º 4 (vigor 1900-01-01). The annual report for year `y` is due by 30 April of the
following year. -/
def annualReportDeadline (y : Nat) : Date := ⟨y + 1, 4, 30⟩

theorem december_report_due_january : continuousReportDeadline 2025 12 = ⟨2026, 1, 31⟩ := by decide
theorem february_report_leap : continuousReportDeadline 2024 1 = ⟨2024, 2, 29⟩ := by decide

/-! ## Art. 19 — derogations -/

inductive DerogationCase | lowSulphurShortage | gasSupplyInterruption
  deriving DecidableEq, Repr

/-- Source: DL 39/2018 [decreto] art. 19 n.º 1 (vigor 1900-01-01). a) a combustion installation that normally uses low-sulphur
fuel may skip the SO2 VLE when a serious shortage proven by the coordinating entity interrupts supply; b) an installation
using only gaseous fuel that exceptionally uses other fuels because of a sudden gas interruption. -/
def derogationEligible (c : DerogationCase)
    (normallyLowSulphur seriousShortageProven onlyGaseous suddenGasInterruption : Bool) : Bool :=
  match c with
  | .lowSulphurShortage => normallyLowSulphur && seriousShortageProven
  | .gasSupplyInterruption => onlyGaseous && suddenGasInterruption

/-- Source: DL 39/2018 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Maximum duration of a derogation: six months in case a),
10 days in case b), unless the operator demonstrates with reasons to APA that a longer period is justified (then the bound is
left to APA, `none`). -/
def derogationLatestEnd (c : DerogationCase) (start : Date) (longerJustified : Bool) : Option Date :=
  if longerJustified then none
  else match c with
    | .lowSulphurShortage => some (addMonths start 6)
    | .gasSupplyInterruption => some (Date.addDays start 10)

/-- Source: DL 39/2018 [decreto] art. 39 n.º 4 (vigor 1900-01-01). APA informs the European Commission of derogations
granted under art. 19 n.º 1 a) and b) within 30 days. -/
def commissionDerogationNoticeDeadline (granted : Date) : Date := Date.addDays granted 30

theorem gas_derogation_shorter :
    derogationLatestEnd .gasSupplyInterruption ⟨2025, 1, 1⟩ false = some ⟨2025, 1, 11⟩
    ∧ derogationLatestEnd .lowSulphurShortage ⟨2025, 1, 1⟩ false = some ⟨2025, 7, 1⟩ := by decide

/-! ## Art. 20 — exemptions -/

/-- A MIC with the facts art. 20 looks at. Power in kW; annual hours most recent first. -/
structure Mic where
  powerKW : Nat
  existing : Bool
  districtHeatMilliPercent : Nat   -- share of useful heat supplied to a public district heating network (5-year moving average)
  gasCompressionStation : Bool
  mainFuelSolidBiomass : Bool
  zoneComplies : Bool              -- air-quality limits of DL 102/2010 are met in the zone
  burnsSolidFuel : Bool
  emergencyCold : Bool             -- used for heat in exceptional cold or in emergency
  annualHours : List Nat

/-- Source: DL 39/2018 [decreto] art. 20 n.º 1 a) (vigor 1900-01-01). Existing MIC above 5 MW with at least 50 % of useful
heat supplied to a public district heating network. -/
def exemptA (m : Mic) : Bool := m.existing && decide (5000 < m.powerKW) && decide (50000 ≤ m.districtHeatMilliPercent)

/-- Source: DL 39/2018 [decreto] art. 20 n.º 1 b) (vigor 1900-01-01). Existing MIC above 5 MW powering gas compression stations
needed for the security of a national gas transport system (NOx VLE only). -/
def exemptB (m : Mic) : Bool := m.existing && decide (5000 < m.powerKW) && m.gasCompressionStation

/-- Source: DL 39/2018 [decreto] art. 20 n.º 1 c) (vigor 1900-01-01). MIC burning solid biomass as main fuel in zones where
the air-quality limits are met. -/
def exemptC (m : Mic) : Bool := m.mainFuelSolidBiomass && m.zoneComplies

/-- Source: DL 39/2018 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Exemption from the annex III part 1 VLE for a pollutant
until 2030-01-01 (inclusive, a reading): a) and c) for all pollutants, b) for NOx only. -/
def n1Exempt (m : Mic) (p : Pollutant) (today : Date) : Bool :=
  decide (today ≤ ⟨2030, 1, 1⟩) && (exemptA m || (exemptB m && p == .nox) || exemptC m)

/-- Source: DL 39/2018 [decreto] art. 20 n.º 1 a) e c) (vigor 1900-01-01). Cap (mg/Nm3) on the VLE the authorities may set
for an exempt MIC: SO2 1100 and particles 150 under a), particles 150 under c); smallest applicable cap. -/
def n1Cap (m : Mic) (p : Pollutant) : Option Nat :=
  ((if exemptA m && decide (p = Pollutant.so2) then [1100] else []) ++ (if (exemptA m || exemptC m) && decide (p = Pollutant.particles) then [150] else [])).min?

/-- Source: DL 39/2018 [decreto] art. 20 n.ºs 2 e 3 (vigor 1900-01-01). Existing MIC not operating more than 500 hours a year
(5-year moving average), or 1000 in emergency or exceptional cold: the VLE of annex III part 1 n.º 2 do not apply. -/
def n2Exempt (m : Mic) : Bool := m.existing && avgWithin 5 (hourLimit m.emergencyCold) m.annualHours

/-- Source: DL 39/2018 [decreto] art. 20 n.º 4 (vigor 1900-01-01). In the cases of n.ºs 2 and 3, solid-fuel MIC are subject to
a particles VLE of 200 mg/Nm3. -/
def n4ParticlesVLE (m : Mic) : Option Nat := if n2Exempt m && m.burnsSolidFuel then some 200 else none

/-- Source: DL 39/2018 [decreto] art. 20 n.º 5 (vigor 1900-01-01). New MIC not operating more than 500 hours a year (3-year
moving average) are exempt from the VLE of annex III part 1 n.º 3 (the 1000 hour case of n.º 3 does not extend to them). -/
def n5Exempt (m : Mic) : Bool := !m.existing && avgWithin 3 500 m.annualHours

/-- Source: DL 39/2018 [decreto] art. 20 n.º 6 (vigor 1900-01-01). In the case of n.º 5, solid-fuel MIC are subject to a
particles VLE of 100 mg/Nm3. -/
def n6ParticlesVLE (m : Mic) : Option Nat := if n5Exempt m && m.burnsSolidFuel then some 100 else none

/-- The 1000 hour limit of n.º 3 widens the exemption of n.º 2. -/
theorem n3_widens_n2 (m : Mic) (h : n2Exempt { m with emergencyCold := false } = true) :
    n2Exempt { m with emergencyCold := true } = true := by
  simp only [n2Exempt, hourLimit, avgWithin, Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq] at h ⊢
  simp only [if_true, if_false, Bool.false_eq_true] at h ⊢
  refine ⟨h.1, h.2.1, ?_⟩
  omega

/-- A MIC cannot be both an existing-MIC exempt (n.º 2) and a new-MIC exempt (n.º 5). -/
theorem n2_n5_disjoint (m : Mic) : ¬ (n2Exempt m = true ∧ n5Exempt m = true) := by
  intro ⟨h2, h5⟩
  have e2 : m.existing = true := by
    simp only [n2Exempt, Bool.and_eq_true] at h2; exact h2.1
  have e5 : m.existing = false := by
    simp only [n5Exempt, Bool.and_eq_true, Bool.not_eq_true'] at h5; exact h5.1
  rw [e2] at e5; exact Bool.noConfusion e5

/-! ## Art. 21 — compliance with the VLE -/

/-- Validated averages of one calendar year for one point source and one pollutant (same unit as the VLE). -/
structure YearData where
  monthly : List Nat
  daily : List Nat
  hourly : List Nat

/-- Source: DL 39/2018 [decreto] art. 21 n.º 2 b) (vigor 1900-01-01). Daily mean at most 130 % of the VLE (110 % for MIC). -/
def dailyB (isMIC : Bool) (vle v : Nat) : Bool := decide (v * 100 ≤ vle * (if isMIC then 110 else 130))

/-- Source: DL 39/2018 [decreto] art. 21 n.º 2 d) (vigor 1900-01-01). For MIC made only of coal boilers of 1 MW to below 50 MW,
no daily mean above 150 % of the VLE. -/
def dailyD (vle v : Nat) : Bool := decide (v * 100 ≤ vle * 150)

/-- Source: DL 39/2018 [decreto] art. 21 n.º 2 a) e c) (vigor 1900-01-01). No monthly mean above the VLE; at least 95 % of the
hourly means not above 200 % of the VLE. -/
def monthlyAndHourlyOk (vle : Nat) (d : YearData) : Bool :=
  d.monthly.all (· ≤ vle)
  && decide (95 * d.hourly.length ≤ 100 * (d.hourly.filter (· ≤ 2 * vle)).length)

/-- Source: DL 39/2018 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Literal reading: a) to d) hold "cumulativamente". -/
def continuousCompliantLiteral (isMIC coalOnlyMIC : Bool) (vle : Nat) (d : YearData) : Bool :=
  monthlyAndHourlyOk vle d && d.daily.all (dailyB isMIC vle) && (!coalOnlyMIC || d.daily.all (dailyD vle))

/-- Source: DL 39/2018 [decreto] art. 21 n.º 2 b) e d) (vigor 1900-01-01). Override reading: for coal-only MIC, d) replaces
the 110 % of b). -/
def continuousCompliantOverride (isMIC coalOnlyMIC : Bool) (vle : Nat) (d : YearData) : Bool :=
  monthlyAndHourlyOk vle d
  && (if isMIC && coalOnlyMIC then d.daily.all (dailyD vle) else d.daily.all (dailyB isMIC vle))

/-- Source: DL 39/2018 [decreto] art. 21 n.º 3 (vigor 1900-01-01). Spot monitoring: no measurement above the VLE. -/
def spotCompliant (vle : Nat) (measurements : List Nat) : Bool := measurements.all (· ≤ vle)

/-- Read cumulatively, alínea d) never adds anything for a MIC: b) already implies it. -/
theorem d_redundant_literal (coalOnly : Bool) (vle : Nat) (d : YearData) :
    continuousCompliantLiteral true coalOnly vle d = continuousCompliantLiteral true false vle d := by
  have key : d.daily.all (dailyB true vle) = true → d.daily.all (dailyD vle) = true := by
    simp only [List.all_eq_true]
    intro h v hv
    have := h v hv
    simp [dailyB, dailyD] at this ⊢
    omega
  unfold continuousCompliantLiteral
  cases coalOnly
  · rfl
  · by_cases hb : d.daily.all (dailyB true vle) = true
    · rw [hb, key hb]; simp
    · rw [Bool.not_eq_true] at hb; rw [hb]; simp

/-- On the override reading alínea d) strictly widens the limit for coal-only MIC: a daily mean at 140 % of the VLE passes
there and fails on the literal reading. -/
theorem override_strictly_weaker :
    continuousCompliantOverride true true 100 ⟨[], [140], []⟩ = true
    ∧ continuousCompliantLiteral true true 100 ⟨[], [140], []⟩ = false := by decide

/-! ## Art. 23 — CCDR measures -/

/-- Source: DL 39/2018 [decreto] art. 23 n.ºs 2 e 3 (vigor 1900-01-01). The CCDR may notify the operator to reduce capacity,
use a cleaner fuel or take another reduction measure when VLE breaches endanger air-quality limit values or alert thresholds
(n.º 2); and to suspend operation, within the time it sets, when danger to public health or the environment is proven (n.º 3).
Returns (n.º 2 notification possible, n.º 3 suspension possible). -/
def ccdrMeasures (endangersAirQuality provenDanger : Bool) : Bool × Bool := (endangersAirQuality, provenDanger)

/-! ## Art. 25 — automatic measuring systems -/

/-- Source: DL 39/2018 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Metrological control at least yearly, by a laboratory
accredited by IPAC for each test: the next control is due by twelve months after the last. -/
def metrologyOnTime (last next : Date) (accreditedLab : Bool) : Bool := accreditedLab && decide (next ≤ addMonths last 12)

/-- Source: DL 39/2018 [decreto] art. 25 n.ºs 4 e 5 (vigor 1900-01-01). Data acquisition polls the equipment at intervals of
at most one minute (`secondsBetweenReads`), and data unavailability due to malfunction, repair or maintenance totals at
most 10 days in a year. -/
def automaticSystemOk (secondsBetweenReads unavailableDays : Nat) : Bool :=
  decide (secondsBetweenReads ≤ 60) && decide (unavailableDays ≤ 10)

/-! ## Art. 26 — discharge to the atmosphere (heights in centimetres) -/

/-- Source: DL 39/2018 [decreto] art. 26 n.º 2 (vigor 2026-06-27). Where technically feasible, exit velocity in normal
operation at least 6 m/s if the flow exceeds 5000 m3/h, at least 4 m/s if it is 5000 m3/h or less (velocity in cm/s). -/
def exitVelocityOk (flowM3h velocityCmS : Nat) (technicallyFeasible : Bool) : Bool :=
  !technicallyFeasible || decide (velocityCmS ≥ (if 5000 < flowM3h then 600 else 400))

/-- Source: DL 39/2018 [decreto] art. 26 n.ºs 1, 3 e 4 (vigor 2026-06-27). The chimney height follows the methodology of the
portaria (`requiredCm`) unless a different height, or an exemption from a chimney, was authorised in the cases of n.ºs 3
and 4. -/
def heightFollowsMethod (heightCm requiredCm : Nat) (otherHeightAuthorised : Bool) : Bool :=
  otherHeightAuthorised || decide (requiredCm ≤ heightCm)

/-- Source: DL 39/2018 [decreto] art. 26 n.ºs 6 e 7 (vigor 2026-06-27). Chimneys are at least 10 m high, except where all
pollutant mass flows are below the medium thresholds and the top is at least 3 m above the top of the worst nearby obstacle
(n.º 6), and except mobile asphalt plants, whose chimney may be 8 m if the particles VLE of the portaria is met (n.º 7). -/
def minHeightOk (heightCm topCm obstacleTopCm : Nat) (allFlowsBelowMedium mobileAsphaltPlant particlesVLEMet : Bool) : Bool :=
  decide (1000 ≤ heightCm)
  || (allFlowsBelowMedium && decide (obstacleTopCm + 300 ≤ topCm))
  || (mobileAsphaltPlant && particlesVLEMet && decide (800 ≤ heightCm))

/-- Source: DL 39/2018 [decreto] art. 26 n.º 8 (vigor 2026-06-27). Laboratory hoods not subject to a VLE: the chimney top is at
least 1 m above the top of the building. -/
def labHoodOk (topCm buildingTopCm : Nat) : Bool := decide (buildingTopCm + 100 ≤ topCm)

/-- Source: DL 39/2018 [decreto] art. 26 n.º 9 (vigor 2026-06-27). Wood and veneer drying kilns not subject to a VLE: the chimney
top is at least 1 m above the top of the worst nearby obstacle. -/
def dryingKilnOk (topCm obstacleTopCm : Nat) : Bool := decide (obstacleTopCm + 100 ≤ topCm)

/-- Source: DL 39/2018 [decreto] art. 26 n.º 10 (vigor 2026-06-27). Dilution of the gaseous effluents is prohibited. -/
def dilutionAllowed : Bool := false

/-- Whether a laboratory hood must also meet the 10 m minimum (reading A: n.ºs 8 and 9 add to n.º 6; reading B: they replace
it, since they set their own height rule). The readings differ for a hood on a 6 m building. -/
theorem labHood_readings_differ :
    labHoodOk 700 600 = true ∧ minHeightOk 100 700 600 false false false = false := by decide

/-! ## Art. 34 — fee -/

/-- Source: DL 39/2018 [decreto] art. 34 n.ºs 1 a 3 (vigor 1900-01-01). The TEAR procedure carries a fee (part of the single
environmental fee), except for existing installations that apply by 2023-06-30; alterations under art. 5 n.º 2 always pay.
The amount is set by portaria (`amount` parameter, in cents). -/
def tearFee (existing : Bool) (requestDate : Date) (alterationOfArt5n2 : Bool) (amount : Cents) : Cents :=
  if alterationOfArt5n2 then amount
  else if existing && decide (requestDate ≤ ⟨2023, 6, 30⟩) then 0
  else amount

/-- An existing MIC above 5 MW that files at the last moment allowed by art. 6 n.º 2 pays the fee: the exemption window closes
four months earlier. -/
theorem last_moment_request_pays_fee (amount : Cents) :
    tearFee true (latestTearRequest .micAbove5MW) false amount = amount := by
  have : latestTearRequest .micAbove5MW = ⟨2023, 11, 2⟩ := latest_request_dates.1
  rw [this]
  have hd : decide ((⟨2023, 11, 2⟩ : Date) ≤ ⟨2023, 6, 30⟩) = false := by decide
  simp [tearFee, hd]

/-! ## Art. 39 — reports to the Commission -/

/-- Source: DL 39/2018 [decreto] art. 39 n.º 1 (vigor 1900-01-01). APA reports to the Commission by 2026-10-01 and by
2031-10-01 on the application of the decree-law to MIC. -/
def commissionReportDates : List Date := [⟨2026, 10, 1⟩, ⟨2031, 10, 1⟩]

/-- Source: DL 39/2018 [decreto] art. 39 n.º 3 (vigor 1900-01-01). APA presents by 2021-01-01 an estimate of annual total CO
emissions from MIC. -/
def coEstimateDue : Date := ⟨2021, 1, 1⟩

/-- Source: DL 39/2018 [decreto] art. 39 n.º 1 (vigor 1900-01-01). A report is on time if filed on or before the next due
date that has not yet passed relative to `due`. -/
def reportOnTime (filed due : Date) : Bool := decide (filed ≤ due)

end Law.Acts.DL_39_2018.P001
