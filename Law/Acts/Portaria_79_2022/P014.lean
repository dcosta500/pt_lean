import Law.Common

/-!
# Portaria 79/2022 (livestock effluents and other animal by-products) — arts. 13, 14, 16, 18, 19, 20, 21, 28

## Articles formalized
* art. 13 — situations in which agricultural spreading (valorização agrícola) of livestock effluents is prohibited;
* art. 14 — conditions on spreading: regime precedence (n.º 1), DGAV prior authorisation (n.º 3), incorporation
  deadlines (n.º 4 b)–d), n.º 5), buffer strips and protection radii (n.º 4 e)), safety interval (n.º 6), temporary
  manure heaps (n.º 8);
* art. 16 — e-GAS transport record deadlines (n.º 2, 3, 4, 5, 7, 8);
* art. 18 — start of the activity, APA binding opinion, record retention;
* art. 19 — 21-day safety interval and livestock access ban;
* art. 20, 21 — cumulative requirements for intra-EU trade / import, third-country import ban and its exception;
* art. 28 — 90-day adaptation period for pending Portaria 631/2009 processes.

## Modelling choices and readings
Units: lengths in decimetres (plain `Nat`), so 2,5 m = 25; durations in hours or days as named; probabilities in
milli-percent (`Rate`, 15 % = 15000); areas in m² (1 ha = 10 000 m²). Judgment facts ("agronomicamente
justificável", "dias ventosos", "tecnicamente adequadas") are `Bool` inputs.

* art. 13 a): the 8-day window counts the planned date as day 0 ("inclusive"), i.e. offsets 0..7.
* art. 13 c)/d): the interdiction band is 100 m unless the plan/programme regulation fixes a wider band; a
  narrower plan value cannot reduce it (`reservoirBand_ge_100m`).
* art. 14 n.º 4 e) i): two readings of the buffer table are kept, `bufferSpecial` and
  `bufferCumulative` (see the finding). `terraced_iqfp4_buffer_gap_if_special` is a consequence of
  the first, not a finding. The DB text writes "2.5 m" in a) and "2,5 m" in b): a typographical
  artefact, read as 2,5 m in both.
* art. 14 n.º 6 (three weeks) and art. 19 n.º 1 a) / n.º 2 (21 days) coincide (`safety_intervals_agree`).
* art. 16: the e-GAS deadlines run in consecutive days from receipt of the consignment (n.º 3 b), n.º 4 c)); the
  n.º 5 confirmation period has no stated trigger: we take the transport date. The destinatário's 10 days fit inside
  the origin's 15-day closure window (`destination_fits_closure`).
* art. 20 n.º 1 d) and art. 21 n.º 1 d) send transport to "n.os 2 a 5 e 7 a 10 do artigo 16.º", but art. 16 has
  only 9 numbers; n.º 10 does not exist. Read literally, n.os 2–5 and 7–9 still apply, so no rule is lost (note,
  not a finding). Art. 20 n.º 1 d) also applies the e-GAS regime of art. 16 (other SPA) to livestock effluents,
  rather than the e-GTEP regime of art. 9; we encode the text as written.
* art. 21 n.º 3 only refers the infractions to art. 12 of DL 33/2017 (not encoded: no frame given here).
* art. 28: the text does not say how the 90 days are counted; we use consecutive days (the unit used elsewhere in
  this portaria) from a start date given as a parameter (the portaria's entry into force).

## Findings
* `buffer_readings_differ`, `cumulative_ignores_terraces` (art. 14 n.º 4 e) i); depends on the
  reading): a parcel with IQFP above 1 «quando armadas em socalcos ou terraços» falls under b) or
  d) (2,5 m or 5 m), and its IQFP also places it under e) or f) (10 m or 15 m). First reading:
  every minimum that matches applies (`bufferCumulative`). Then the largest decides and b) and d)
  never decide anything for those parcels. Second reading: b) and d) are the special rule for
  terraces and várzeas (`bufferSpecial`), and e) and f) are for the other parcels. Then there is no
  overlap. Art. 13 e) supports the second reading, since it makes the same exception to the
  prohibition for an IQFP of 4 or more: «exceto em parcelas armadas em socalcos ou terraços e nas
  áreas integradas em várzeas destas parcelas». No provision was found that chooses between the
  two.

## Left out
Content of e-GAS (art. 16 n.º 1 b)), PGEP elements (art. 18 n.º 2), labelling (art. 19 n.º 1 b)),
irrigation design (art. 14 n.º 7) and references to EU regulations, all non-computable.
-/

namespace Law.Acts.Portaria_79_2022.P014

open Law

/-! ## Art. 13 — interdictions -/

/-- Inputs for one planned spreading operation (art. 13). -/
structure SpreadingCase where
  /-- IPMA precipitation probability (milli-percent) for day offset `k` from the planned date (0 = planned date). -/
  rainProb : Nat → Nat
  cropInstalled : Bool
  agronomicallyJustified : Bool
  floodedOrFloodable : Bool
  waterExcessDuringCycle : Bool
  /-- Horizontal distance (dm) from the full-storage line of a public-service reservoir, if any. -/
  reservoirDist : Option Nat
  /-- Wider band (dm) fixed by the reservoir plan/programme regulation, if any. -/
  reservoirPlanBand : Option Nat
  /-- Horizontal distance (dm) from the bed limit line of a listed public lagoon or lake, if any. -/
  lakeDist : Option Nat
  lakePlanBand : Option Nat
  iqfp : Nat
  terracedOrVarzea : Bool
  coordinatorDeemsAdequate : Bool
  cropPlannedForNutrientUse : Bool
  windyOrHot : Bool
  directInjection : Bool

/-- Source: Portaria 79/2022 [decreto] art. 13 a) (vigor 1900-01-01). Forecast probability above 15 % on any of the
8 consecutive days starting at the planned date (inclusive). -/
def rainRisk (p : Nat → Nat) : Bool := (List.range 8).any (fun k => decide (15000 < p k))

/-- Source: Portaria 79/2022 [decreto] art. 13 c) (vigor 1900-01-01). Interdiction band around reservoirs/lakes:
100 m, or the wider band fixed by the plan or programme regulation. -/
def reservoirBand (plan : Option Nat) : Nat :=
  match plan with
  | some w => if 1000 < w then w else 1000
  | none => 1000

/-- Within the band, given an optional distance. -/
def inBand (dist plan : Option Nat) : Bool :=
  match dist with
  | some d => decide (d < reservoirBand plan)
  | none => false

/-- Source: Portaria 79/2022 [decreto] art. 13 (vigor 1900-01-01). Spreading of livestock effluents is prohibited
when any of a)–g) holds, with their exceptions. -/
def spreadingProhibited (c : SpreadingCase) : Bool :=
  -- a) rain risk, unless crop installed and agronomically justified
  (rainRisk c.rainProb && !(c.cropInstalled && c.agronomicallyJustified))
  -- b) flooded / floodable soils, water excess during the crop cycle
  || c.floodedOrFloodable || c.waterExcessDuringCycle
  -- c) reservoir reserved zone; d) lagoon/lake reserved zone
  || inBand c.reservoirDist c.reservoirPlanBand
  || inBand c.lakeDist c.lakePlanBand
  -- e) IQFP ≥ 4, unless terraces/várzeas or deemed technically adequate
  || (decide (4 ≤ c.iqfp) && !(c.terracedOrVarzea || c.coordinatorDeemsAdequate))
  -- f) no crop installed nor planned
  || (!c.cropInstalled && !c.cropPlannedForNutrientUse)
  -- g) windy or hot days, unless direct soil injection
  || (c.windyOrHot && !c.directInjection)

/-- The plan can only widen the 100 m band, never narrow it. -/
theorem reservoirBand_ge_100m (plan : Option Nat) : 1000 ≤ reservoirBand plan := by
  cases plan with
  | none => decide
  | some w => simp only [reservoirBand]; split <;> omega

/-- The a) exception needs an installed crop: on bare soil with rain risk spreading is always prohibited. -/
theorem rain_no_crop_prohibited (c : SpreadingCase) (h : rainRisk c.rainProb = true)
    (hc : c.cropInstalled = false) : spreadingProhibited c = true := by
  simp [spreadingProhibited, h, hc]

/-! ## Art. 14 — conditions -/

/-- Source: Portaria 79/2022 [decreto] art. 14 n.º 1 (vigor 1900-01-01). In vulnerable zones or soils under a
specific protection regime the action programme governs; only in its absence does art. 14 apply. -/
def art14Governs (protectedArea actionProgrammeInForce : Bool) : Bool :=
  !protectedArea || !actionProgrammeInForce

/-- Source: Portaria 79/2022 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Sanitary or contaminant restrictions at
the origin holding make spreading subject to prior DGAV authorisation. -/
def spreadingAllowedUnderRestriction (restriction dgavAuthorised : Bool) : Bool :=
  !restriction || dgavAuthorised

/-- Source: Portaria 79/2022 [decreto] art. 14 n.º 4 b) e n.º 5 (vigor 1900-01-01). Slurry must be incorporated
within 12 h of application, except top-dressing or direct sowing (followed by irrigation in dry weather when not
injected). `hours = none` means not incorporated. -/
def slurryIncorporationOk (topDressing directSowing injected dryWeather irrigatedAfter : Bool)
    (hours : Option Nat) : Bool :=
  if topDressing then true
  else if directSowing then injected || !dryWeather || irrigatedAfter
  else match hours with
    | some h => decide (h ≤ 12)
    | none => false

/-- Source: Portaria 79/2022 [decreto] art. 14 n.º 4 c) e d) (vigor 1900-01-01). Manure and other organic
fertilisers within 24 h; in conservation agriculture manure may stay on the surface if stored at least 4 months. -/
def manureIncorporationOk (isManure conservationAgriculture : Bool) (storageMonths : Nat)
    (hours : Option Nat) : Bool :=
  if isManure && conservationAgriculture && decide (4 ≤ storageMonths) then true
  else match hours with
    | some h => decide (h ≤ 24)
    | none => false

/-- Source: Portaria 79/2022 [decreto] art. 14 n.º 4 e) i) a)–d) (vigor 1900-01-01). Rows a)–d): 2,5 m for
parcels up to 1 ha inclusive, 5 m above 1 ha. -/
def smallBand (areaM2 : Nat) : Nat := if areaM2 ≤ 10000 then 25 else 50

/-- Source: Portaria 79/2022 [decreto] art. 14 n.º 4 e) i) e)–f) (vigor 1900-01-01). Rows e)–f): 10 m for IQFP 2
or 3, 15 m for IQFP above 3 (0 = no such row applies). -/
def slopeBand (iqfp : Nat) : Nat := if iqfp = 2 ∨ iqfp = 3 then 100 else if 3 < iqfp then 150 else 0

/-- Source: Portaria 79/2022 [decreto] art. 14 n.º 4 e) i) (vigor 1900-01-01). Buffer from watercourses, reading
"b)/d) are an exception for terraces/várzeas": IQFP 1, or IQFP > 1 terraced → rows a)–d); otherwise rows e)–f).
`none` for IQFP 0 (no row). -/
def bufferSpecial (areaM2 iqfp : Nat) (terraced : Bool) : Option Nat :=
  if iqfp = 0 then none
  else if iqfp = 1 ∨ terraced = true then some (smallBand areaM2)
  else some (slopeBand iqfp)

/-- Source: Portaria 79/2022 [decreto] art. 14 n.º 4 e) i) (vigor 1900-01-01). Same table, reading "every
applicable minimum applies": the largest of the matching rows a)–f). -/
def bufferCumulative (areaM2 iqfp : Nat) (terraced : Bool) : Option Nat :=
  if iqfp = 0 then none
  else some (max (if iqfp = 1 ∨ terraced = true then smallBand areaM2 else 0) (slopeBand iqfp))

/-- Source: Portaria 79/2022 [decreto] art. 14 n.º 4 e) ii) (vigor 1900-01-01). The buffer may be halved with APA
approval, keeping the riparian gallery. -/
def effectiveBuffer (base : Nat) (apaApprovedHalving riparianKept : Bool) : Nat :=
  if apaApprovedHalving && riparianKept then base / 2 else base

/-- Source: Portaria 79/2022 [decreto] art. 14 n.º 4 e) iii)–v) (vigor 1900-01-01). Radius 5 m around a
groundwater abstraction used only for irrigation, 20 m for other uses; 25 m from third-party buildings. -/
def wellRadius (irrigationOnly : Bool) : Nat := if irrigationOnly then 50 else 200

/-- Source: Portaria 79/2022 [decreto] art. 14 n.º 4 e) v) (vigor 1900-01-01). Buffer from third-party housing,
industry, commerce or service buildings. -/
def buildingBuffer : Nat := 250

/-- Source: Portaria 79/2022 [decreto] art. 14 n.º 4 e) (vigor 1900-01-01). Distance checks for one spreading
point (distances in dm; `none` = feature absent). -/
def distancesOk (watercourseBuffer : Nat) (distWater distWell : Option Nat) (irrigationOnlyWell : Bool)
    (distBuilding : Option Nat) : Bool :=
  (match distWater with | some d => decide (watercourseBuffer ≤ d) | none => true) &&
  (match distWell with | some d => decide (wellRadius irrigationOnlyWell ≤ d) | none => true) &&
  (match distBuilding with | some d => decide (buildingBuffer ≤ d) | none => true)

/-- Source: Portaria 79/2022 [decreto] art. 14 n.º 6 (vigor 1900-01-01). Food/feed crops and pastures: at least
three weeks between last application and harvest or grazing (days). -/
def safetyIntervalArt14 : Nat := 3 * 7

def harvestAllowedArt14 (daysSinceLastApplication : Nat) : Bool :=
  decide (safetyIntervalArt14 ≤ daysSinceLastApplication)

/-- Source: Portaria 79/2022 [decreto] art. 14 n.º 8 (vigor 1900-01-01). Temporary manure heap allowed if ≥ 15 m
from the watercourse bank crest, ≥ 25 m from groundwater abstractions and third-party buildings, for at most 48 h
(or 30 consecutive days on sealed soil with covered heap), with water protection ensured. -/
def tempHeapOk (distBank distWell distBuilding : Nat) (hours : Nat) (sealedAndCovered waterProtected : Bool) :
    Bool :=
  decide (150 ≤ distBank) && decide (250 ≤ distWell) && decide (250 ≤ distBuilding) &&
  (decide (hours ≤ 48) || (sealedAndCovered && decide (hours ≤ 30 * 24))) && waterProtected

/-- The two readings of n.º 4 e) i) give different buffers: terraced IQFP-2 parcel of 1 ha, 2,5 m vs 10 m. -/
theorem buffer_readings_differ :
    bufferSpecial 10000 2 true = some 25 ∧ bufferCumulative 10000 2 true = some 100 := by decide

theorem smallBand_le (a : Nat) : smallBand a ≤ 50 := by unfold smallBand; split <;> omega

theorem slopeBand_ge (i : Nat) (h : 1 < i) : 100 ≤ slopeBand i := by
  unfold slopeBand; split
  · omega
  · split <;> omega

/-- Under the cumulative reading the terrace rows b)/d) never matter for IQFP > 1. -/
theorem cumulative_ignores_terraces (a i : Nat) (h : 1 < i) :
    bufferCumulative a i true = bufferCumulative a i false := by
  have h0 : i ≠ 0 := by omega
  have h1 : i ≠ 1 := by omega
  have := smallBand_le a
  have := slopeBand_ge i h
  simp only [bufferCumulative, h0, h1, if_false, or_true, if_true, false_or, Bool.false_eq_true]
  congr 1
  omega

/-- Not a finding. With art. 13 e) (terraced IQFP ≥ 4 parcels are not prohibited), the special
reading gives such a parcel a 2,5 m buffer where an identical non-terraced parcel would need 15 m
(and be prohibited by art. 13 e)). -/
theorem terraced_iqfp4_buffer_gap_if_special :
    bufferSpecial 10000 4 true = some 25 ∧ bufferSpecial 10000 4 false = some 150 := by decide

/-- The special reading never exceeds the cumulative one. -/
theorem special_le_cumulative (a i : Nat) (t : Bool) (b c : Nat)
    (hb : bufferSpecial a i t = some b) (hc : bufferCumulative a i t = some c) : b ≤ c := by
  unfold bufferSpecial at hb; unfold bufferCumulative at hc
  by_cases h0 : i = 0
  · simp [h0] at hb
  · simp only [h0, if_false, Option.some.injEq] at hb hc
    subst hc
    by_cases h1 : i = 1 ∨ t = true
    · simp only [h1, if_true, Option.some.injEq] at hb ⊢; omega
    · simp only [h1, if_false, Option.some.injEq] at hb ⊢; omega

/-- APA halving brings the largest buffer (15 m) to 7,5 m. -/
example : effectiveBuffer 150 true true = 75 := by decide

/-! ## Art. 16 — e-GAS deadlines (days are consecutive day indices) -/

/-- Source: Portaria 79/2022 [decreto] art. 16 n.º 2 (vigor 1900-01-01). The guide must be requested before
transport (hour indices). -/
def guideRequestOk (requestHour transportHour : Nat) : Bool := decide (requestHour < transportHour)

/-- Source: Portaria 79/2022 [decreto] art. 16 n.º 3 b) (vigor 1900-01-01). Origin must have the guide closed
within 15 consecutive days after receipt. -/
def closureDeadline (receiptDay : Nat) : Nat := receiptDay + 15

/-- Source: Portaria 79/2022 [decreto] art. 16 n.º 4 c) (vigor 1900-01-01). Destinatário completes the guide within
10 consecutive days after receipt. -/
def destinationDeadline (receiptDay : Nat) : Nat := receiptDay + 10

/-- Source: Portaria 79/2022 [decreto] art. 16 n.º 5 (vigor 1900-01-01). When the origin cannot comply with n.º 3,
it signs at transport and confirms on the platform within 15 consecutive days (trigger read as the transport day). -/
def impededConfirmationDeadline (transportDay : Nat) : Nat := transportDay + 15

/-- Source: Portaria 79/2022 [decreto] art. 16 n.º 7 (vigor 1900-01-01). On a missed n.º 3/n.º 5 deadline, the
coordinating entity notifies the origin, who has 15 consecutive days to regularise, failing which the case is
reported to the other inspection bodies. -/
def reportedToInspection (deadline completedDay : Nat) (notificationDay : Option Nat) : Bool :=
  decide (deadline < completedDay) &&
  match notificationDay with
  | some n => decide (n + 15 < completedDay)
  | none => false

/-- Source: Portaria 79/2022 [decreto] art. 16 n.º 8 (vigor 1900-01-01). The destination farm notifies the
spreading operation at least 48 hours in advance (hours). -/
def advanceNoticeOk (noticeHour operationHour : Nat) : Bool := decide (noticeHour + 48 ≤ operationHour)

/-- The destinatário's 10 days end before the origin's 15-day closure, so the origin can review the corrections. -/
theorem destination_fits_closure (r : Nat) : destinationDeadline r + 5 = closureDeadline r := by
  simp [destinationDeadline, closureDeadline]

/-! ## Art. 18 — authorisation -/

/-- Source: Portaria 79/2022 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Activity (Declaração Prévia, class 2) may
start only after the Título de Exploração is issued. -/
def activityMayStart (titleIssued : Bool) : Bool := titleIssued

/-- Source: Portaria 79/2022 [decreto] art. 18 n.º 3 (vigor 1900-01-01). APA binding opinion needed when parcels are
in water bodies tied to protected zones, surface bodies below good status or groundwater bodies poor/at risk. -/
def apaOpinionRequired (protectedZone surfaceBelowGood groundwaterPoorOrAtRisk : Bool) : Bool :=
  protectedZone || surfaceBelowGood || groundwaterPoorOrAtRisk

inductive TitleOutcome | issue | reformulate | awaitOpinion
  deriving DecidableEq, Repr

/-- Source: Portaria 79/2022 [decreto] art. 18 n.º 3 b) (vigor 1900-01-01). Title issued unless the (required)
binding opinion is unfavourable, in which case reformulation is requested. -/
def titleDecision (opinionRequired : Bool) (opinionFavourable : Option Bool) : TitleOutcome :=
  if !opinionRequired then .issue
  else match opinionFavourable with
    | none => .awaitOpinion
    | some true => .issue
    | some false => .reformulate

/-- Source: Portaria 79/2022 [decreto] art. 18 n.º 7 (vigor 1900-01-01). Field-book and DVA records kept on the
holding at least three years. -/
def art18RetentionOk (yearsKept : Nat) : Bool := decide (3 ≤ yearsKept)

/-- Where the opinion is required, an unfavourable one blocks the title, and no title issues before it arrives. -/
theorem required_opinion_binding :
    titleDecision true (some false) = .reformulate ∧ titleDecision true none = .awaitOpinion := by decide

/-! ## Art. 19 — other SPA and PD -/

/-- Source: Portaria 79/2022 [decreto] art. 19 n.º 1 a) (vigor 1900-01-01). Food/feed crops: 21 consecutive days
between last application and harvest or grazing. -/
def safetyIntervalArt19 : Nat := 21

/-- Source: Portaria 79/2022 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Livestock access to the soil and feeding of
pasture/forage grown on it are banned until 21 consecutive days after the last application. -/
def livestockAccessAllowed (daysSinceLastApplication : Nat) : Bool := decide (21 ≤ daysSinceLastApplication)

theorem safety_intervals_agree (d : Nat) :
    harvestAllowedArt14 d = livestockAccessAllowed d ∧ safetyIntervalArt14 = safetyIntervalArt19 := by
  simp [harvestAllowedArt14, livestockAccessAllowed, safetyIntervalArt14, safetyIntervalArt19]

/-! ## Art. 20, 21 — trade and import -/

inductive Destination | autonomousUnit | farm | other
  deriving DecidableEq, Repr

/-- Source: Portaria 79/2022 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Intra-EU trade in livestock effluents:
licensed autonomous unit or farm as destination, Annex XI/XIV compliance, analysis reports, art. 16 transport rules,
and TRACES NT notification for each category-2 consignment dispatched. -/
def effluentTradeOk (dest : Destination) (licensed annexesOk analysisReports transportOk category2 tracesNotified :
    Bool) : Bool :=
  (dest != .other && licensed) && annexesOk && analysisReports && transportOk && (!category2 || tracesNotified)

/-- Source: Portaria 79/2022 [decreto] art. 21 n.º 1 e 2 (vigor 1900-01-01). Intra-EU trade and import of other SPA
and PD cat. 2/3: destination must be a licensed autonomous unit (farms are not listed). -/
def otherSpaTradeOk (dest : Destination) (licensed annexesOk analysisReports transportOk category2 tracesNotified :
    Bool) : Bool :=
  (dest == .autonomousUnit && licensed) && annexesOk && analysisReports && transportOk &&
  (!category2 || tracesNotified)

/-- Source: Portaria 79/2022 [decreto] art. 20 n.º 1 c) (vigor 1900-01-01). Analysis reports kept at destination at
least three years (same in art. 21 n.º 1 c)). -/
def analysisRetentionOk (yearsKept : Nat) : Bool := decide (3 ≤ yearsKept)

/-- Source: Portaria 79/2022 [decreto] art. 20 n.º 3 e 4 (vigor 1900-01-01). Import of livestock effluents from
third countries is banned, except slurry processed under Annex XI ch. I meeting Annex XIV ch. II (Reg. 142/2011). -/
def thirdCountryImportAllowed (isSlurry processedAnnexXI meetsAnnexXIV : Bool) : Bool :=
  isSlurry && processedAnnexXI && meetsAnnexXIV

/-- Source: Portaria 79/2022 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Spreading in Portugal of traded effluents
requires NREAP authorisation under Declaração Prévia (art. 18 n.º 2–7 applied). -/
def tradedEffluentSpreadingOk (nreapDeclarationAuthorised : Bool) : Bool := nreapDeclarationAuthorised

/-- A farm may receive traded livestock effluents (art. 20) but not traded other SPA (art. 21). -/
theorem farm_effluent_vs_spa :
    effluentTradeOk .farm true true true true false false = true ∧
    otherSpaTradeOk .farm true true true true false false = false := by decide

/-! ## Art. 28 — transition -/

/-- Source: Portaria 79/2022 [decreto] art. 28 (vigor 1900-01-01). Pending Portaria 631/2009 processes must be
adapted within 90 days (consecutive days, from the start date given). -/
def adaptationDeadline (start : Date) : Date := start.addDays 90

end Law.Acts.Portaria_79_2022.P014
