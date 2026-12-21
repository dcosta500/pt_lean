import Law.Common

/-!
# Portaria 315/2024 — Reestruturação e conversão de vinhas (batch 007)

Text: `data/dre.sqlite3`, Portaria n.º 315/2024/1, DR n.º 236/2024, Série I de 2024-12-05
(consolidated text; some articles carry vigor 2026-08-26 / 2026-10-27 after amendments).

## Articles formalized
* [decreto] art. 3 — campaign (1 Aug–31 Jul) and financial year (16 Oct–15 Oct) as date intervals,
  vineyard area (buffer strip of half the row spacing, rounded to 4 decimals of a hectare), «vinha
  estreme» (≤ 20 scattered trees per hectare).
* art. 6 — the cumulative eligibility conditions (n.º 1 a)–k), n.º 2 for the organic intervention),
  including possession up to the end of the 5-year period after the planting campaign.
* art. 7 — eligible / excluded investments, the 60-day start rule with IVV exception, overlap ban.
* art. 8 — eligible actions (infrastructure only together with planting), excluded actions
  (vines < 15 years, second-hand materials except support system, …), origin of replanting
  authorizations (n.ºs 4–5).
* art. 10 — 5-year maintenance (normal / organic), 5-year delivery duty in «agrupadas», 60-day start.
* art. 13 — joint applications: group (≥ 3, contiguous, Anexo I minima, ≤ 50 % each), «agrupada»
  (≥ 5, ≥ 20 ha, or 10 ha for the organic intervention / cooperative delivery).
* art. 14 — annual notice window 15 Sep–5 Dec, submission period ≥ 30 days, optional caps.
* art. 17 — amendment windows, no increase in area/aid, transfer of holding, agrupada reformulation.
* art. 18 — execution deadlines (30 June of the campaign, or of the next one with an 80 % advance
  against an equal guarantee), payment request after the planting declaration, 45-day release.
* art. 20 — control sampling (≥ 5 % before, 100 % after), support of a non-coinciding area.
* art. 21 — late-request penalty (1 %/day to 30 Jul, 30 % to 30 Sep), restitution, agrupada
  devolution (⅓ of the 10 % increment per campaign), exclusion for early start, area shortfall,
  renunciation (guarantee released at 90 % / 80 %), support-system reductions (40/10/20 %), rescoring.
* art. 22 — 30-day repayment period, default interest after it.
* art. 24 — exemption from the Portaria 348/2015 guarantee below € 500.
* art. 26 — transitional rules for Portaria 54-J/2023 applications (n.º 2) and the 2024/2025 notice
  window set by the AGN (n.º 3).

## Modelling choices
* Dates use `Law.Date`; day counts use `Date.toDays`. Periods "de N dias" are calendar days with the
  start day excluded. Campaigns are named by their starting year `y` (campaign y/y+1).
* "Cinco anos após a campanha vitivinícola da plantação" (arts. 6 n.º 1 a), 10): the 5 years run
  from the end of the planting campaign, i.e. to 31 July of `y + 6` (`obligationEnd`).
* Areas are in units of 0,0001 ha (= 1 m²), the precision of art. 3 b). Rounding mode is not stated;
  half-up is used. The buffer strip is modelled on a rectangular parcel, clipped by the terrain as a
  whole (not side by side). Douro / Azores «curraletas» specifics are out of scope.
* Rates are milli-percent (`Rate`), amounts `Cents`; products are exact (`scaled`).
* Judgment calls («devidamente fundamentados», IVV authorizations, favourable opinions) are `Bool`
  inputs. Amounts of Anexos I, III, IV (not in this batch) are parameters.
* Where the article states no consequence, the function returns `none` (not regulated here).

## Findings
* Art. 13 n.º 4 (wrong reference) leaves to the Autonomous Regions "os limites referidos nas alíneas
  a) e c) do número anterior", but the previous number (n.º 3) only has alíneas a) and b). The
  alíneas a) and c) that set limits are those of n.º 2. The target is clear, so the Regions regulate
  the Anexo I minima, the 50 % share cap and the 20 ha agrupada threshold (`raDelegatedIntended`).
  `ra_delegation_readings` only illustrates what the reference would do if it were followed to n.º 3
  (`raDelegatedLiteral`).

## Notes (not findings)
* Start of works: art. 7 n.º 1 allows investments "iniciados a partir de 60 dias após o encerramento",
  art. 10 n.º 4 only "após o decurso de 60 dias contados" from it, and art. 21 n.º 4 excludes a start
  before the art. 10 n.º 4 period. The readings differ only on the 60th day itself
  (`start_day60_readings`); with the CPA-style reading of art. 7 as "on or after day 60" this day is
  both eligible and excluded. Left as a note (counting convention).
* `latePenalty_no_cliff`: the 1 %/day scale reaches 30 % exactly on 30 July (30 days after 30 June),
  so the switch to the flat 30 % is continuous. A request after 30 September is not covered by n.º 1
  (`latePenalty_none_after`); it falls under n.º 8 (non-submission within the art. 18 deadlines).
* `agrupadaDevolution_exceeds`: ⅓ of the 10 % increment per campaign over a 5-year duty means four or
  more campaigns in breach return more than the increment received (up to 5/3 of it).
* `secondHand_support_eligible_but_reduced`: art. 8 n.º 2 f) keeps second-hand support-system
  materials eligible, while art. 21 n.º 9 c) cuts 20 % "caso sejam utilizados materiais em segunda
  mão" — coherent as "eligible at a discount"; the maximum cut is 40 % (`supportReduction_le_40`).
* Art. 21 n.º 2 repeats the expropriation / sanitary-uprooting exceptions already built into the
  obligation of art. 10 n.º 1, so for those cases there is no breach to begin with (redundant).
* Art. 3 b) cites the Douro statute as approved by DL 106/2025, art. 3 i) by DL 173/2009: the second
  reference was not updated (no effect on any rule here).
* Art. 13 n.º 3 "O limiar … é igual ou superior a 10 hectares" read as "the threshold is 10 ha".
* Art. 8 n.ºs 4–5 regulate the origin of authorizations only for the conventional intervention and
  only for plantings *in* the Douro / RA; the organic intervention is not addressed (`none`).
* Art. 24 refers to the guarantee of Portaria 348/2015 art. 9 n.º 7, not the art. 18 advance guarantee.
* Art. 26 n.º 2 cites arts. 10 and 13 of Portaria 54-J/2023, which was not read; its thresholds are
  parameters.

## Left out
Definitions in art. 3 without a computable element (a, c, f–r, t); art. 14 n.ºs 3, 5–6 (procedure);
art. 20 n.ºs 1–2 (control methods); art. 22 n.º 3 (means of recovery); art. 26 n.º 1 (payment of
2019-2023 applications up to the FEAGA 2025 financial year — the labelling of financial years is not
in the DB text read here); Douro and Azores area specifics; regional rules (arts. 6 n.º 3, 13 n.º 4).
-/

namespace Law.Acts.Portaria_315_2024.P007

open Law

/-! ## [decreto] art. 3 — definitions -/

/-- Source: Portaria 315/2024 [decreto] art. 3 d) (vigor 2026-10-27). First day of campaign `y`/`y+1`
(1 August). -/
def campaignStart (y : Nat) : Date := ⟨y, 8, 1⟩

/-- Source: Portaria 315/2024 [decreto] art. 3 d) (vigor 2026-10-27). Last day of campaign `y`/`y+1`
(31 July of the following year). -/
def campaignEnd (y : Nat) : Date := ⟨y + 1, 7, 31⟩

/-- Source: Portaria 315/2024 [decreto] art. 3 d) (vigor 2026-10-27). Starting year of the campaign
containing `t`. -/
def campaignOf (t : Date) : Nat := if 8 ≤ t.m then t.y else t.y - 1

/-- Source: Portaria 315/2024 [decreto] art. 3 e) (vigor 2026-10-27). Financial year starting on
16 October of `y` and ending on 15 October of `y + 1`. -/
def finYearStart (y : Nat) : Date := ⟨y, 10, 16⟩

/-- Source: Portaria 315/2024 [decreto] art. 3 e) (vigor 2026-10-27). Last day of the financial year
starting in `y`. -/
def finYearEnd (y : Nat) : Date := ⟨y + 1, 10, 15⟩

/-- Source: Portaria 315/2024 [decreto] art. 3 e) (vigor 2026-10-27). Starting year of the financial
year containing `t`. -/
def finYearOf (t : Date) : Nat := if t.m > 10 ∨ (t.m = 10 ∧ t.d ≥ 16) then t.y else t.y - 1

/-- Every valid date lies in the campaign `campaignOf` assigns to it (campaigns tile the calendar). -/
theorem campaignOf_contains (t : Date) (hy : 1 ≤ t.y) (hm1 : 1 ≤ t.m) (hm2 : t.m ≤ 12)
    (hd1 : 1 ≤ t.d) (hd2 : t.d ≤ 31) :
    campaignStart (campaignOf t) ≤ t ∧ t ≤ campaignEnd (campaignOf t) := by
  unfold campaignStart campaignEnd campaignOf
  show Date.key _ ≤ Date.key _ ∧ Date.key _ ≤ Date.key _
  simp only [Date.key]
  split <;> omega

/-- Every valid date lies in the financial year `finYearOf` assigns to it. -/
theorem finYearOf_contains (t : Date) (hy : 1 ≤ t.y) (hm1 : 1 ≤ t.m) (hm2 : t.m ≤ 12)
    (hd1 : 1 ≤ t.d) (hd2 : t.d ≤ 31) :
    finYearStart (finYearOf t) ≤ t ∧ t ≤ finYearEnd (finYearOf t) := by
  unfold finYearStart finYearEnd finYearOf
  show Date.key _ ≤ Date.key _ ∧ Date.key _ ≤ Date.key _
  simp only [Date.key]
  split <;> omega

/-- A rectangular vineyard: extents of the outer vine perimeter and row spacing in cm, and the
terrain extents (cm) that cap the buffer strip. -/
structure RectVineyard where
  across : Nat
  along : Nat
  rowSpacing : Nat
  terrainAcross : Nat
  terrainAlong : Nat

/-- Source: Portaria 315/2024 [decreto] art. 3 b) (vigor 2026-10-27). Area in cm² of the vine contour
widened by a buffer of half the row spacing on each side, "até ao limite do terreno" (trees in the
buffer are not deducted). -/
def RectVineyard.bufferedCm2 (v : RectVineyard) : Nat :=
  min (v.across + v.rowSpacing) v.terrainAcross * min (v.along + v.rowSpacing) v.terrainAlong

/-- Source: Portaria 315/2024 [decreto] art. 3 b) (vigor 2026-10-27). «Área de vinha» in units of
0,0001 ha (= 1 m² = 10 000 cm²), rounded half-up to four decimals of a hectare. -/
def RectVineyard.areaHa4 (v : RectVineyard) : Nat := (v.bufferedCm2 + 5000) / 10000

/-- Source: Portaria 315/2024 [decreto] art. 3 s) (vigor 2026-10-27). «Vinha estreme»: at most 20
scattered trees per hectare; `area` in 0,0001 ha. -/
def vinhaEstreme (trees area : Nat) : Bool := trees * 10000 ≤ 20 * area

/-! ## Five-year obligations (arts. 6 n.º 1 a), 10) -/

/-- Source: Portaria 315/2024 [decreto] art. 10 n.º 1 a) (vigor 2026-08-26). End of the minimum
5-year period "após a campanha vitivinícola da plantação" for a planting in campaign `y`/`y+1`.
Source: Portaria 315/2024 [decreto] art. 6 n.º 1 a) (vigor 1900-01-01). Same period for possession. -/
def obligationEnd (plantCampaign : Nat) : Date := ⟨plantCampaign + 6, 7, 31⟩

/-! ## [decreto] art. 6 — eligibility -/

/-- Inputs to art. 6 (judgments and registry facts). -/
structure Applicant where
  ownerOrTitleHolder : Bool
  titleUntil : Date
  possessionProvenBeforeSubmission : Bool
  parcelsCompliant : Bool          -- b) DL 176/2015 + Portaria 348/2015, grapes for wine
  sivvUpdated : Bool               -- c)
  irregularParcels : Nat           -- d) any holding
  validEligibleAuthorizations : Bool  -- e) and f)
  ifapRegisteredAndUpdated : Bool  -- g)
  isipUpdated : Bool               -- h)
  opinionsNeeded : Bool            -- i) "quando aplicável"
  opinionsPresented : Bool
  environmentalDeclaration : Bool  -- j)
  familyFarmingNeeded : Bool       -- k) "quando aplicável"
  familyFarmingTitle : Bool
  organic : Bool                   -- n.º 2: organic intervention
  dgadrConversionNotified : Bool

/-- Source: Portaria 315/2024 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Cumulative eligibility
conditions a)–k), with possession lasting to the end of the 5-year period; and n.º 2: the organic
intervention also needs the DGADR conversion notification at the date of application. -/
def eligible (a : Applicant) (plantCampaign : Nat) : Bool :=
  a.ownerOrTitleHolder && decide (obligationEnd plantCampaign ≤ a.titleUntil)
    && a.possessionProvenBeforeSubmission && a.parcelsCompliant && a.sivvUpdated
    && a.irregularParcels == 0 && a.validEligibleAuthorizations && a.ifapRegisteredAndUpdated
    && a.isipUpdated && (!a.opinionsNeeded || a.opinionsPresented) && a.environmentalDeclaration
    && (!a.familyFarmingNeeded || a.familyFarmingTitle)
    && (!a.organic || a.dgadrConversionNotified)

/-- A single irregular parcel anywhere in the applicant's holdings bars eligibility. -/
theorem irregular_bars (a : Applicant) (c : Nat) (h : a.irregularParcels ≠ 0) :
    eligible a c = false := by
  unfold eligible
  have : (a.irregularParcels == 0) = false := by simp [h]
  simp [this]

/-! ## [decreto] art. 7 — investments -/

/-- Investment types of art. 7 n.ºs 2–3. -/
inductive Investment
  | reconversionReplanting | reconversionGrafting (estreme : Bool) | relocation
  | viticultureSystem | landInfrastructure
  | newPlantingAuthorization | normalRenewal | abandonedVineyard | routineManagement
  deriving DecidableEq, Repr

/-- Source: Portaria 315/2024 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Eligible investment types
(grafting only when it forms «estreme» plots); n.º 3: the four excluded types. -/
def investmentEligible : Investment → Bool
  | .reconversionReplanting => true
  | .reconversionGrafting e => e
  | .relocation => true
  | .viticultureSystem => true
  | .landInfrastructure => true
  | _ => false

/-- Source: Portaria 315/2024 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Start day (day number) is
eligible if "a partir de 60 dias após o encerramento" of the application period, or IVV-authorized. -/
def startEligibleArt7 (closeDay startDay : Nat) (ivvAuthorized : Bool) : Bool :=
  ivvAuthorized || decide (closeDay + 60 ≤ startDay)

/-- Source: Portaria 315/2024 [decreto] art. 10 n.º 4 (vigor 2026-08-26). Works start only "após o
decurso de 60 dias contados" from the close, "sem prejuízo do n.º 1 do artigo 7.º" (IVV exception). -/
def startAllowedArt10 (closeDay startDay : Nat) (ivvAuthorized : Bool) : Bool :=
  ivvAuthorized || decide (closeDay + 60 < startDay)

/-- Source: Portaria 315/2024 [decreto] art. 21 n.º 4 (vigor 2026-08-26). A start before the period of
art. 10 n.º 4 excludes the aid for the parcel. -/
def excludedEarlyStart (closeDay startDay : Nat) (ivvAuthorized : Bool) : Bool :=
  !startAllowedArt10 closeDay startDay ivvAuthorized

/-- Art. 7 n.º 1 and art. 10 n.º 4 / 21 n.º 4 disagree exactly on day 60 after the close. -/
theorem start_day60_readings (c s : Nat) :
    (startEligibleArt7 c s false = true ∧ excludedEarlyStart c s false = true) ↔ s = c + 60 := by
  simp [startEligibleArt7, excludedEarlyStart, startAllowedArt10]
  omega

/-- Source: Portaria 315/2024 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Applications overlapping
approved, unexecuted PNASV 2019-2023 / PEPAC applications are not admitted save IVV-authorized
exceptions. -/
def admissibleOverlap (overlapsUnexecuted ivvException : Bool) : Bool :=
  !overlapsUnexecuted || ivvException

/-! ## [decreto] art. 8 — actions -/

/-- Actions applied for (art. 8 n.º 1). -/
structure Actions where
  uprooting : Bool
  planting : Bool
  landInfrastructure : Bool
  grafting : Bool

/-- Source: Portaria 315/2024 [decreto] art. 8 n.º 1 a) iii) (vigor 1900-01-01). Land infrastructure
is eligible only together with the action «plantação da vinha». -/
def infrastructureEligible (a : Actions) : Bool := a.landInfrastructure && a.planting

/-- Excluded items of art. 8 n.º 2. -/
structure ExcludedItems where
  gameBirdHailProtection : Bool
  windbreaks : Bool
  accessRoadsElevators : Bool
  irrigation : Bool
  vineAgeYears : Nat
  youngVineIvvException : Bool
  secondHandOutsideSupport : Bool

/-- Source: Portaria 315/2024 [decreto] art. 8 n.º 2 (vigor 1900-01-01). None of the excluded actions:
no protection, windbreaks, roads/elevators, irrigation; vines aged < 15 years only by IVV exception;
second-hand materials only in the support system. -/
def noExcludedAction (e : ExcludedItems) : Bool :=
  !e.gameBirdHailProtection && !e.windbreaks && !e.accessRoadsElevators && !e.irrigation
    && (decide (15 ≤ e.vineAgeYears) || e.youngVineIvvException) && !e.secondHandOutsideSupport

/-- Wine regions relevant to art. 8 n.ºs 4–5. -/
inductive Region | douro | azores | madeira | mainlandOther (id : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 315/2024 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Conventional intervention:
any eligible replanting authorization may be used across continental regions; n.º 5: plantings in
the Douro or an Autonomous Region need an authorization originating in that same region. The organic
intervention is not addressed (`none`). -/
def authorizationUsable (organic : Bool) (origin dest : Region) : Option Bool :=
  if organic then none else
  match dest with
  | .douro => some (origin == .douro)
  | .azores => some (origin == .azores)
  | .madeira => some (origin == .madeira)
  | .mainlandOther _ => some (match origin with | .azores | .madeira => false | _ => true)

/-- Read literally, a Douro authorization may be used outside the Douro (n.º 5 only binds plantings in
the Douro). -/
theorem douro_authorization_can_leave (r : Nat) :
    authorizationUsable false .douro (.mainlandOther r) = some true := rfl

/-! ## [decreto] art. 10 — obligations -/

/-- Source: Portaria 315/2024 [decreto] art. 10 n.º 1 a) (vigor 2026-08-26). Breach of the
maintenance duty: the parcel (organic: in conversion/organic mode, n.º 1 b)) stopped being kept
before the end of the 5-year period, absent expropriation or confirmed sanitary uprooting. -/
def maintenanceBreach (plantCampaign : Nat) (keptUntil : Date) (expropriated sanitaryUprooting : Bool) :
    Bool :=
  decide (keptUntil < obligationEnd plantCampaign) && !expropriated && !sanitaryUprooting

/-- Source: Portaria 315/2024 [decreto] art. 10 n.º 2 (vigor 2026-08-26). Members of an «agrupada»
must deliver their production to the representative for 5 years after the planting campaign:
campaigns `y+1 … y+5` (by starting year) are covered. -/
def deliveryDutyCampaign (plantCampaign c : Nat) : Bool :=
  decide (plantCampaign < c ∧ c ≤ plantCampaign + 5)

/-! ## [decreto] art. 13 — joint applications -/

/-- Source: Portaria 315/2024 [decreto] art. 13 n.º 2 a) (vigor 1900-01-01). Group of ≥ 3 growers,
contiguous parcels, each parcel meeting the Anexo I minima (input), no grower above 50 % of the total
area to restructure (`areas` per grower, 0,0001 ha). -/
def groupApplicationOk (areas : List Nat) (contiguous annexIMinimaMet : Bool) : Bool :=
  decide (3 ≤ areas.length) && contiguous && annexIMinimaMet
    && areas.all (fun a => decide (2 * a ≤ areas.foldl (· + ·) 0))

/-- Source: Portaria 315/2024 [decreto] art. 13 n.º 2 c) (vigor 1900-01-01). Minimum total area of an
«agrupada» (0,0001 ha): 20 ha; n.º 3: 10 ha for the organic intervention (a)) or for the conventional
one when production goes to a wine cooperative (b)). -/
def agrupadaThreshold (organic coopDelivery : Bool) : Nat :=
  if organic || coopDelivery then 100000 else 200000

/-- Source: Portaria 315/2024 [decreto] art. 13 n.º 2 c) (vigor 1900-01-01). «Agrupada»: ≥ 5 growers,
any parcels, total ≥ threshold, production supplied to a representative structure that vinifies it. -/
def agrupadaOk (growers totalArea : Nat) (organic coopDelivery deliversToRepresentative : Bool) : Bool :=
  decide (5 ≤ growers) && decide (agrupadaThreshold organic coopDelivery ≤ totalArea)
    && deliversToRepresentative

/-- The limits art. 13 could delegate to the Autonomous Regions. -/
inductive Art13Limit | annexIMinima | maxShare50 | agrupada20ha | organic10ha | coop10ha
  deriving DecidableEq, Repr

/-- Source: Portaria 315/2024 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Illustration of the wrong
reference: "alíneas a) e c) do número anterior" followed to n.º 3 a) (organic 10 ha); n.º 3 has no
alínea c). -/
def raDelegatedLiteral : Art13Limit → Bool
  | .organic10ha => true
  | _ => false

/-- Source: Portaria 315/2024 [decreto] art. 13 n.º 4 (vigor 1900-01-01). The rule meant: the limits
of n.º 2 a) (Anexo I minima, 50 % cap) and c) (20 ha, as lowered by n.º 3). -/
def raDelegatedIntended : Art13Limit → Bool
  | .organic10ha => true
  | .coop10ha => true
  | .annexIMinima => true
  | .maxShare50 => true
  | .agrupada20ha => true

/-- Illustration of the wrong reference of art. 13 n.º 4: followed to n.º 3, it would change every
limit but the organic 10 ha one. -/
theorem ra_delegation_readings (l : Art13Limit) :
    raDelegatedLiteral l ≠ raDelegatedIntended l ↔ l ≠ .organic10ha := by
  cases l <;> decide

/-! ## [decreto] art. 14 — notices -/

/-- Source: Portaria 315/2024 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Publication date within the
annual window 15 September – 5 December; n.º 2 b): a second period may be opened outside it;
art. 26 n.º 3 governs campaign 2024/2025 (window fixed by the AGN: input). -/
def noticeDateOk (t : Date) (secondPeriod : Bool) (agnWindowOk : Bool) (campaign : Nat) : Bool :=
  if campaign = 2024 then agnWindowOk || secondPeriod
  else secondPeriod || decide (⟨t.y, 9, 15⟩ ≤ t ∧ t ≤ (⟨t.y, 12, 5⟩ : Date))

/-- Source: Portaria 315/2024 [decreto] art. 14 n.º 1 b) (vigor 1900-01-01). The submission period is
at least 30 days (IVV may extend it, n.º 2 a)). -/
def submissionPeriodOk (openDay closeDay : Nat) : Bool := decide (openDay + 30 ≤ closeDay)

/-- Source: Portaria 315/2024 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Optional caps per
beneficiary, campaign and intervention fixed in the notice (area / income-loss amount). -/
def applyCap (cap : Option Nat) (x : Nat) : Nat := match cap with | none => x | some c => min x c

/-- Source: Portaria 315/2024 [decreto] art. 26 n.º 3 (vigor 2026-08-26). For campaign 2024/2025 the
notice deadline is defined by the AGN instead of the 15 Sep–5 Dec window. -/
theorem notice_2024_agn (t : Date) : noticeDateOk t false false 2024 = false := rfl

/-! ## [decreto] art. 17 — amendments -/

/-- Source: Portaria 315/2024 [decreto] art. 17 n.º 1 (vigor 2026-08-26). Submitted applications may be
amended until the end of the submission period. -/
def preDecisionAmendOk (submissionEnd t : Date) : Bool := decide (t ≤ submissionEnd)

/-- Source: Portaria 315/2024 [decreto] art. 17 n.º 2 (vigor 2026-08-26). Amendment of an approved
application (campaign `y`): by 15 June of the campaign (save justified exceptions, or the extended
date of n.º 3), always before the on-site control, never increasing area or aid. -/
def approvedAmendOk (campaign : Nat) (t : Date) (exceptional : Bool) (extendedTo : Option Date)
    (beforeOnSiteControl areaIncrease aidIncrease : Bool) : Bool :=
  let limit := (extendedTo.getD ⟨campaign + 1, 6, 15⟩)
  (exceptional || decide (t ≤ limit)) && beforeOnSiteControl && !areaIncrease && !aidIncrease

/-- Source: Portaria 315/2024 [decreto] art. 17 n.º 4 a) (vigor 2026-08-26). Transfer of the holding:
the transferee's application must reach a score class at least the pro rata class (higher rank =
better); the aid changes only if the new score is below the initial one. -/
def transferAid (newClassRank proRataRank newScore initScore : Nat) (orig recomputed : Cents) :
    Option Cents :=
  if newClassRank < proRataRank then none
  else if newScore < initScore then some recomputed else some orig

/-- Outcome of a drop-out in an «agrupada». -/
inductive DropOutcome | stillCompliant | reformulated | conditionsMaintained
  deriving DecidableEq, Repr

/-- Source: Portaria 315/2024 [decreto] art. 17 n.º 4 b) (vigor 2026-08-26). After exclusions,
withdrawals or area reductions before the payment request, an agrupada below the minimum area of
art. 13 n.º 2 c)/n.º 3 may be reformulated by unpaid members restoring the missing area; c): if that
is impossible for reasons not attributable to the remaining members, the approval conditions stand.
Otherwise not regulated (`none`). -/
def agrupadaAfterDrop (remaining restored threshold : Nat) (notImputable : Bool) : Option DropOutcome :=
  if threshold ≤ remaining then some .stillCompliant
  else if threshold ≤ remaining + restored then some .reformulated
  else if notImputable then some .conditionsMaintained else none

/-! ## [decreto] art. 18 — execution and payment -/

/-- Source: Portaria 315/2024 [decreto] art. 18 n.º 1 a) (vigor 2026-10-27). Execution and payment
request deadline: 30 June of the campaign `y`/`y+1`. -/
def executionDeadline (campaign : Nat) : Date := ⟨campaign + 1, 6, 30⟩

/-- Execution routes of art. 18 n.º 1. -/
inductive Route | fullExecution | advance
  deriving DecidableEq, Repr

/-- Source: Portaria 315/2024 [decreto] art. 18 n.º 1 b) (vigor 2026-10-27). With an advance request
(by 30 June of the campaign) the final deadline is 30 June of the following campaign. -/
def finalDeadline (campaign : Nat) : Route → Date
  | .fullExecution => executionDeadline campaign
  | .advance => executionDeadline (campaign + 1)

/-- Source: Portaria 315/2024 [decreto] art. 18 n.º 1 b) (vigor 2026-10-27). Advance = 80 % of the
approved aid; the guarantee in favour of IFAP is of the same amount (units 10⁻⁵ cent). -/
def advanceScaled (aid : Cents) : Int := scaled aid 80000

/-- Source: Portaria 315/2024 [decreto] art. 18 n.º 2 (vigor 2026-10-27). Payment request admissible
only after the planting declarations are submitted in the SIVV. -/
def paymentRequestAdmissible (declarationDay requestDay : Nat) : Bool := decide (declarationDay ≤ requestDay)

/-- Source: Portaria 315/2024 [decreto] art. 18 n.º 3 b) (vigor 2026-10-27). The guarantee is released
at most 45 days after the on-site control, if the investment is fully executed. -/
def guaranteeReleaseBy (controlDate : Date) (fullyExecuted : Bool) : Option Date :=
  if fullyExecuted then some (controlDate.addDays 45) else none

/-! ## [decreto] art. 20 — controls -/

/-- Source: Portaria 315/2024 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Pre-operation on-site checks
may be limited to 5 % of applications; n.º 4: after execution, 100 % of payment requests. -/
def controlSampleOk (afterExecution : Bool) (checked total : Nat) : Bool :=
  if afterExecution then decide (total ≤ checked) else decide (5 * total ≤ 100 * checked)

/-- Source: Portaria 315/2024 [decreto] art. 20 n.º 5 (vigor 1900-01-01). A planted area outside the
iSIP reference parcel is supported only if both parcels are contiguous or in the application, in the
same wine region, and (in a protected area) with a favourable opinion. -/
def nonCoincidingSupported (contiguous inApplication sameRegion protectedArea favourable : Bool) : Bool :=
  (contiguous || inApplication) && sameRegion && (!protectedArea || favourable)

/-! ## [decreto] art. 21 — reductions and exclusions -/

/-- Source: Portaria 315/2024 [decreto] art. 21 n.º 1 (vigor 2026-08-26). Penalty rate (milli-percent)
for a payment request `daysLate` after 30 June: 1 % per day up to 30 July (day 30), 30 % from 31 July
to 30 September (day 92); later requests are not covered by n.º 1 (`none`). -/
def latePenalty (daysLate : Nat) : Option Rate :=
  if daysLate ≤ 30 then some (1000 * daysLate)
  else if daysLate ≤ 92 then some 30000 else none

/-- Days from the 30 June deadline to a submission date in the same year. -/
def daysLate (y : Nat) (sub : Date) : Nat := sub.toDays - (Date.toDays ⟨y, 6, 30⟩)

theorem jul30_is_day30 (y : Nat) : daysLate y ⟨y, 7, 30⟩ = 30 := by
  simp [daysLate, Date.toDays] <;> omega

theorem sep30_is_day92 (y : Nat) : daysLate y ⟨y, 9, 30⟩ = 92 := by
  simp [daysLate, Date.toDays] <;> omega

/-- The 1 %/day scale meets the flat 30 % exactly at the switch; no cliff. -/
theorem latePenalty_no_cliff : latePenalty 30 = some 30000 ∧ latePenalty 31 = some 30000 := by decide

/-- The penalty never exceeds 30 % and is monotone where defined. -/
theorem latePenalty_mono (a b : Nat) (h : a ≤ b) (hb : b ≤ 92) :
    ∃ ra rb, latePenalty a = some ra ∧ latePenalty b = some rb ∧ ra ≤ rb ∧ rb ≤ 30000 := by
  unfold latePenalty Rate
  by_cases ha : a ≤ 30 <;> by_cases hb' : b ≤ 30
  · exact ⟨1000 * (a : Int), 1000 * (b : Int), if_pos ha, if_pos hb', by omega, by omega⟩
  · exact ⟨1000 * (a : Int), 30000, if_pos ha, by rw [if_neg hb', if_pos hb], by omega, by omega⟩
  · omega
  · exact ⟨30000, 30000, by rw [if_neg ha, if_pos (by omega)], by rw [if_neg hb', if_pos hb],
      by omega, by omega⟩

theorem latePenalty_none_after (d : Nat) (h : 92 < d) : latePenalty d = none := by
  unfold latePenalty; rw [if_neg (by omega), if_neg (by omega)]

/-- Source: Portaria 315/2024 [decreto] art. 21 n.º 2 (vigor 2026-08-26). Breach of art. 10 n.º 1:
full restitution of the aid paid for the parcel, save expropriation, sanitary uprooting or other
exceptional situations proven to the IVV. Returns the amount to restitute. -/
def maintenanceRestitution (paid : Cents) (breach exceptional : Bool) : Cents :=
  if breach && !exceptional then paid else 0

/-- Source: Portaria 315/2024 [decreto] art. 21 n.º 3 (vigor 2026-08-26). Breach of the delivery duty
of art. 10 n.º 2 (unless imputable to the representative): per campaign in breach, ⅓ of the 10 %
increment on the Anexo III/IV amounts (`base`). Result ×30 (exact): `base * campaigns`. -/
def agrupadaDevolutionTimes30 (base : Cents) (campaignsInBreach : Nat) (imputableToRep : Bool) : Int :=
  if imputableToRep then 0 else base * campaignsInBreach

/-- With 4 or more campaigns in breach (of the 5 covered) the devolution exceeds the 10 % increment
(`base / 10`, i.e. `3 * base` in the ×30 scale). -/
theorem agrupadaDevolution_exceeds (base : Cents) (k : Nat) (hb : 0 < base) (hk : 4 ≤ k) :
    agrupadaDevolutionTimes30 base k false > 3 * base := by
  show (if false = true then 0 else base * (k : Int)) > 3 * base
  rw [if_neg (by decide)]
  unfold Cents at *
  have : (4 : Int) ≤ k := by exact_mod_cast hk
  have := Int.mul_le_mul_of_nonneg_left this (Int.le_of_lt hb)
  omega

/-- Source: Portaria 315/2024 [decreto] art. 21 n.º 5 (vigor 2026-08-26). Determined area below the
approved one: aid on the planted area if the minimum areas are met (with an advance, the unexecuted
part is recovered); n.º 6: same for the income-loss compensation; n.º 7: per grower. Returns the area
to pay; `none` if the minima fail (not regulated here). -/
def paidArea (approved determined : Nat) (minimaMet : Bool) : Option Nat :=
  if approved ≤ determined then some approved
  else if minimaMet then some determined else none

/-- Source: Portaria 315/2024 [decreto] art. 21 n.º 5 (vigor 2026-08-26). Advance to recover for the
unexecuted part, pro rata, times `approved` (exact). -/
def advanceRecoveryTimesApproved (advance : Cents) (approved determined : Nat) : Int :=
  advance * ((approved - determined : Nat) : Int)

/-- Simple month addition clamped to month end (for "três meses contados"). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 315/2024 [decreto] art. 21 n.º 8 b) (vigor 2026-08-26). On renunciation the
advance is reimbursed and the guarantee released at 90 %, or 80 % if renunciation comes after three
months from the payment date (milli-percent of the guarantee). -/
def guaranteeReleasedShare (paymentDate renunciation : Date) : Rate :=
  if addMonths paymentDate 3 < renunciation then 80000 else 90000

/-- Support-system status (art. 10 n.º 6 / art. 21 n.º 9). -/
inductive SupportStatus | notInstalled | incomplete | complete
  deriving DecidableEq, Repr

/-- Source: Portaria 315/2024 [decreto] art. 21 n.º 9 (vigor 2026-08-26). Reduction of the
«Instalação da vinha» aid: 40 % without support system; 10 % if incomplete; 20 % for second-hand
materials, cumulative with the 10 %. -/
def supportReduction (s : SupportStatus) (secondHand : Bool) : Rate :=
  match s with
  | .notInstalled => 40000
  | .incomplete => 10000 + (if secondHand then 20000 else 0)
  | .complete => if secondHand then 20000 else 0

theorem supportReduction_le_40 (s : SupportStatus) (b : Bool) : supportReduction s b ≤ 40000 := by
  cases s <;> cases b <;> decide

/-- Second-hand support materials: not an excluded action under art. 8 n.º 2 f), yet cut by 20 %. -/
theorem secondHand_support_eligible_but_reduced :
    noExcludedAction ⟨false, false, false, false, 20, false, false⟩ = true
      ∧ supportReduction .complete true = 20000 := by decide

/-- Score-class status after rescoring (art. 21 n.º 10). -/
inductive ClassStatus | approvedClass | proRataClass | unfundedClass
  deriving DecidableEq, Repr

/-- Source: Portaria 315/2024 [decreto] art. 21 n.º 10 (vigor 2026-08-26). After a failed priority
criterion: approved class → aid paid; pro rata class → aid at the pro rata rate (milli-percent);
class without funding → ineligible (`none`). -/
def rescoredAidScaled (aid : Cents) (proRata : Rate) : ClassStatus → Option Int
  | .approvedClass => some (scaled aid 100000)
  | .proRataClass => some (scaled aid proRata)
  | .unfundedClass => none

/-! ## [decreto] art. 22 — recovery -/

/-- Source: Portaria 315/2024 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Undue amounts are repaid to
IFAP within 30 days of the notification; default interest runs on day `t` after that period. -/
def defaultInterestRuns (notified t : Date) (outstanding : Bool) : Bool :=
  outstanding && decide ((notified.addDays 30).toDays < t.toDays)

/-! ## [decreto] art. 24 — guarantee exemption -/

/-- Source: Portaria 315/2024 [decreto] art. 24 n.º 1 (vigor 1900-01-01). No guarantee under
Portaria 348/2015 art. 9 n.º 7 when its amount is below € 500; n.º 2: a written undertaking instead. -/
def guaranteeExempt (amount : Cents) : Bool := decide (amount < 50000)

/-! ## [decreto] art. 26 — transitional -/

/-- Source: Portaria 315/2024 [decreto] art. 26 n.º 2 a) (vigor 2026-08-26). Portaria 54-J/2023
agrupadas: same reformulation (a)) and maintenance (b)) rule as art. 17 n.º 4 b)–c), with that
portaria's minimum area as `threshold`. -/
def legacyAgrupadaAfterDrop (remaining restored threshold : Nat) (notImputable : Bool) :
    Option DropOutcome := agrupadaAfterDrop remaining restored threshold notImputable

/-- Source: Portaria 315/2024 [decreto] art. 26 n.º 2 c) (vigor 2026-08-26). Delivery-duty breach under
Portaria 54-J/2023: ⅓ of the 10 % increment on that portaria's Anexo III/IV amounts per campaign
(×30, exact), unless imputable to the representative. -/
def legacyDevolutionTimes30 (base : Cents) (campaignsInBreach : Nat) (imputableToRep : Bool) : Int :=
  agrupadaDevolutionTimes30 base campaignsInBreach imputableToRep

end Law.Acts.Portaria_315_2024.P007
