import Law.Common

/-!
# RAR 22/1985 (Act of Accession of Spain, annex): transitional rules for fruit and vegetables, wine, fisheries, trade

## Articles formalized
118, 119 (processed fruit and vegetables, citrus: minimum prices, aid, quotas); 122, 124, 126, 127, 129 (wine);
137, 140, 142, 144, 145, 148, 152, 153 (fruit and vegetables: quotas, countervailing duties, committee vote, price
alignment, compensation mechanism, preference calendar); 155, 161 n.º 2, 163, 165, 167 n.º 3 (fisheries).

## Units and conventions
Campaigns after accession are counted from 1 (`k`). Money is `Cents`, rates are milli-percent (`Rate`), quantities are
tonnes (`Nat`), alcohol is tenths of % vol. Divisions are floor divisions on integers; the statute gives no rounding.
Quantities that the statute leaves to Community regulations (prices, aid, shares of TACs, list of products, the date
of the 2nd phase) are parameters.

## Modelling choices and readings
* 118 n.º 3 a) and n.º 4 are partly garbled in the DB ("durante as 4 primeiras campanhas posteriores as 6 campanhas
  posteriores à adesão para os outros à adesão"; "e durante produtos"). Read: tomato products campaigns 1 to 4 under
  n.º 3 a) and 5 to 6 under n.º 4; other products campaigns 1 to 6 under n.º 3 a); full Community aid from the 7th
  (n.º 5). The processing-cost deduction of n.º 4 (second paragraph) is applied to non-tomato products in campaigns 1 to 6.
* 118 n.º 3 a): "diferença dos preços mínimos" is the non-negative gap `commonMin - spainMin`; the unreduced aid is the
  aid before the guarantee-threshold reduction, the fixed aid is after it.
* 122 n.º 2: "em fracções iguais" over the campaigns 1986-87 to 1990-91 is read as five equal fractions of the gap, the
  i-th reached in the i-th campaign (the Community ratio is reached in 1990-91).
* 137 n.º 3 c): the 10 % increase of 1987 is computed on the initial (full-year) quota (reading A, `quotaMin`);
  computing it on the 1986 quota, which is cut by a sixth for the ten months (reading B), is `quotaMinB`.
  Increases are rounded up.
* 140 n.º 1: "reduzidos de 2 %" is read as a reduction of the duty by that percentage of its amount.
* 142 n.º 3: "maioria de 54 votos" is read as at least 54 votes in favour; the total of votes is not in the text.
* 152 n.º 2 b) and d): the quotations are "previamente diminuídas ... do montante corrector eventualmente instaurado" and
  d) fixes that amount as the gap between the price of b) and the Community price. `correctiveNext` follows the
  letter: the amount in force is deducted in b).
* 153: the table gives the remaining share of the initial gap per year; 1996 is full alignment (share 0).

## Findings
None.

## Notes (not findings)
* Withdrawn as a finding: `corrective_continues_above_community` and `correctiveNext_zero_iff` show
  the mechanism of 152 n.º 2 b), d), e) at work. The prices on the Community market already include
  the corrective amount in force, so b) deducts it to find the price of the product («previamente
  diminuídas […] do montante corrector eventualmente instaurado»), and the charge goes on until that
  price, and not the one on the market, «é igual ou superior ao preço comunitário». Without the
  deduction the amount would disappear only because it was charged. The mechanism was for the «2.ª
  fase» of the transition, which is over.

## Left out
Tables marked "(ver documento original)" (137 n.os 2 and 4, 160, 161 n.os 1, 3, 4, 165 n.º 2, 168 n.º 1); art. 118 n.º 7
(Community amounts exclude Greece) is a choice of data, not a computation; 152 n.º 3 (discretionary safeguard measures);
procedural deadlines are only encoded where a date or period is stated (163, 165).
-/

namespace Law.Acts.RAR_22_1985.P003

open Law

/-! ### Article 118: processed fruit and vegetables (Reg. 516/77) -/

/-- On what the Spanish minimum price is based. -/
inductive MinPriceBasis where
  | previousNationalPrice
  | producerPricesPaid
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 118 n.º 1 (vigor 1900-01-01). Until the 1st price approximation the minimum price is based on the previous national price, or, if there is none, on prices paid to producers in a representative period. -/
def minPriceBasis (beforeFirstApproximation hasNationalPrice : Bool) : Option MinPriceBasis :=
  if beforeFirstApproximation then
    some (if hasNationalPrice then .previousNationalPrice else .producerPricesPaid)
  else none

/-- How the price in Spain evolves. -/
inductive PriceRegime where
  | convergeAtCampaignStart
  | commonFromAccession
  | equalToCommon
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 118 n.º 2 (vigor 1900-01-01). Minimum price below the common price: modified at the start of each campaign (art. 70); above: the common price applies from accession (equality needs no rule). -/
def priceRegime (minPrice commonPrice : Int) : PriceRegime :=
  if minPrice < commonPrice then .convergeAtCampaignStart
  else if commonPrice < minPrice then .commonFromAccession
  else .equalToCommon

/-- Gap between the common and the Spanish minimum price; zero where the common price applies from accession. -/
def minPriceGap (spainMin commonMin : Int) : Int := max 0 (commonMin - spainMin)

/-- Source: RAR 22/1985 [anexo] art. 118 n.º 3 a) (vigor 1900-01-01). Aid in Spain before the cap: Community aid before the threshold reduction, less the minimum-price gap (and, for non-tomato products, the processing-cost gap of n.º 4). -/
def aidSpainUncapped (aidBeforeReduction gap costGap : Int) (tomato : Bool) : Int :=
  aidBeforeReduction - gap - (if tomato then 0 else costGap)

/-- Source: RAR 22/1985 [anexo] art. 118 n.º 4 (vigor 1900-01-01). Processing-cost gap, taken into account only when the Spanish cost is at least 10 % lower than the Community cost. -/
def costGap (spainCost communityCost : Int) : Int :=
  if spainCost * 100 ≤ communityCost * 90 then communityCost - spainCost else 0

/-- Source: RAR 22/1985 [anexo] art. 118 n.º 3 a) (vigor 1900-01-01). Aid granted in Spain in the `k`-th campaign (n.º 3 a) for tomato 1 to 4 and others 1 to 6, n.º 4 for tomato 5 and 6 on the fixed aid, n.º 5 from the 7th: the Community aid), never above the Community aid `aidFixed`. -/
def aidSpain (k : Nat) (tomato : Bool) (aidBeforeReduction aidFixed gap cost : Int) : Int :=
  if 7 ≤ k then aidFixed
  else if tomato && 5 ≤ k then min (aidFixed - gap) aidFixed
  else min (aidSpainUncapped aidBeforeReduction gap cost tomato) aidFixed

/-- Source: RAR 22/1985 [anexo] art. 118 n.º 5 (vigor 1900-01-01). The Community aid applies in full in Spain from the start of the 7th campaign. -/
def fullAidApplies (k : Nat) : Bool := 7 ≤ k

/-- Source: RAR 22/1985 [anexo] art. 118 n.º 3 a) second paragraph (vigor 1900-01-01). Largest compensatory amount charged on exports to third countries: the gap between the aid fixed for Spain and the aid the Community aid would have given. -/
def compensatoryMax (spainAidUncapped communityFixedAid : Int) : Int := max 0 (spainAidUncapped - communityFixedAid)

/-- Source: RAR 22/1985 [anexo] art. 118 n.º 3 a) second paragraph (vigor 1900-01-01). Compensatory amount actually charged: tomato products campaigns 1 to 4, Community threshold exceeded and the decision (art. 20 of Reg. 516/77) taken; after the expiry of the regime of Reg. 1320/85 nothing is charged if the product did not receive the aid granted in Spain. -/
def compensatoryCharged (k : Nat) (tomato thresholdExceeded decided regimeExpired proofNoAid : Bool)
    (spainAidUncapped communityFixedAid : Int) : Int :=
  if tomato && k ≤ 4 && thresholdExceeded && decided && !(regimeExpired && proofNoAid)
  then compensatoryMax spainAidUncapped communityFixedAid else 0

/-- Tomato products with a quota. -/
inductive TomatoProduct where
  | concentrate
  | wholePeeled
  | other
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 118 n.º 3 b) (vigor 1900-01-01). Fresh-tomato volume (tonnes) that may receive aid per campaign. -/
def tomatoCap : TomatoProduct → Nat
  | .concentrate => 370000
  | .wholePeeled => 290000
  | .other => 88000

/-- Source: RAR 22/1985 [anexo] art. 118 n.º 3 b) (vigor 1900-01-01). Volume that receives aid: limited to the cap in the first 4 campaigns. -/
def tomatoAidVolume (k : Nat) (p : TomatoProduct) (volume : Nat) : Nat :=
  if k ≤ 4 then min volume (tomatoCap p) else volume

/-- Source: RAR 22/1985 [anexo] art. 118 n.º 6 (vigor 1900-01-01). Peaches in syrup: aid limited to 80 000 t net weight in the first 4 campaigns. -/
def peachAidWeight (k : Nat) (netWeight : Nat) : Nat :=
  if k ≤ 4 then min netWeight 80000 else netWeight

theorem aidSpain_le_community (k : Nat) (tomato : Bool) (b f g c : Int) :
    aidSpain k tomato b f g c ≤ f := by
  unfold aidSpain
  split
  · exact Int.le_refl _
  · split
    · exact Int.min_le_right _ _
    · exact Int.min_le_right _ _

/-- The threshold reduction does not bite in the first four tomato campaigns: with a non-negative gap, Spain gets at
least what it gets in campaign 5 (on the reduced aid). -/
theorem tomato_early_ge_late (b f g : Int) (hb : f ≤ b) (hg : 0 ≤ g) :
    aidSpain 5 true b f g 0 ≤ aidSpain 4 true b f g 0 := by
  unfold aidSpain aidSpainUncapped
  simp
  omega

theorem tomatoAidVolume_le_cap (k : Nat) (p : TomatoProduct) (v : Nat) (hk : k ≤ 4) :
    tomatoAidVolume k p v ≤ tomatoCap p := by
  unfold tomatoAidVolume; simp [hk]; exact Nat.min_le_right _ _

/-! ### Article 119: citrus (Reg. 2601/69 and 1035/77) -/

/-- Source: RAR 22/1985 [anexo] art. 119 n.º 1 (vigor 1900-01-01). Financial compensation in Spain (and, for the later fixings, n.º 2): the Community one, less the gap between the common and the Spanish minimum price, if any. -/
def citrusCompensation (communityCompensation spainMin commonMin : Int) : Int :=
  communityCompensation - minPriceGap spainMin commonMin

/-- Source: RAR 22/1985 [anexo] art. 119 n.º 2 (vigor 1900-01-01). At each approximation step the Spanish minimum price moves towards the common one (art. 70); the compensation is again the Community one less the remaining gap. -/
def citrusCompensationAtStep (communityCompensation spainMinAtStep commonMin : Int) : Int :=
  citrusCompensation communityCompensation spainMinAtStep commonMin

/-- Source: RAR 22/1985 [anexo] art. 119 n.º 3 (vigor 1900-01-01). If the minimum price exceeds the common one, the common price may be applied definitively. -/
def commonMinPriceApplicable (spainMin commonMin : Int) : Bool := commonMin < spainMin

/-- Citrus products with a quota. -/
inductive CitrusProduct where
  | biancaComune
  | pigmented
  | lemons
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 119 n.º 4 (vigor 1900-01-01). Raw-material quantity (tonnes) per campaign in the first 4. -/
def citrusCap : CitrusProduct → Nat
  | .biancaComune => 30000
  | .pigmented => 7600
  | .lemons => 26000

/-- Source: RAR 22/1985 [anexo] art. 119 n.º 4 (vigor 1900-01-01). Raw material that may receive processing aid. -/
def citrusAidQuantity (k : Nat) (p : CitrusProduct) (q : Nat) : Nat :=
  if k ≤ 4 then min q (citrusCap p) else q

theorem citrusCompensation_le (c s m : Int) : citrusCompensation c s m ≤ c := by
  unfold citrusCompensation minPriceGap; omega

/-! ### Articles 122, 124, 126, 127, 129: wine -/

/-- `price * rate` with `rate` in milli-percent (floor). -/
def pctOf (price : Cents) (rate : Rate) : Int := price * rate / 100000

/-- Source: RAR 22/1985 [anexo] art. 122 n.º 1 (vigor 1900-01-01). Guide price of white table wine in Spain: such that the compulsory-distillation purchase price is 50 % of it; the purchase price is the regularisation distillation price of the previous national regime. -/
def whiteGuidePrice (purchasePrice : Cents) : Cents := purchasePrice * 100000 / 50000

/-- Source: RAR 22/1985 [anexo] art. 122 n.º 1 (vigor 1900-01-01). Guide price of red table wine: the white one times the Community ratio of the guide prices of type R1 to type A1. -/
def redGuidePrice (white communityA1 communityR1 : Cents) : Cents := white * communityR1 / communityA1

/-- Source: RAR 22/1985 [anexo] art. 122 n.º 1 (vigor 1900-01-01). Guaranteed minimum price (art. 3-A of Reg. 337/79): 72 % of the guide price. -/
def guaranteedMinPrice (guide : Cents) : Cents := pctOf guide 72000

/-- Source: RAR 22/1985 [anexo] art. 122 n.º 1 (vigor 1900-01-01). Price of wine distilled under art. 12-A of Reg. 337/79: 80 % of the white guide price, 81,5 % of the red one. -/
def distillationPrice (red : Bool) (guide : Cents) : Cents := pctOf guide (if red then 81500 else 80000)

/-- Source: RAR 22/1985 [anexo] art. 122 n.º 2 (vigor 1900-01-01). Ratio (milli-percent) in the `i`-th campaign from 1986-87 (`i` = 1 to 5): the gap to the Community ratio closed in five equal fractions. -/
def alignedRatio (start community : Int) (i : Nat) : Int :=
  start + (community - start) * ((min i 5 : Nat) : Int) / 5

/-- Source: RAR 22/1985 [anexo] art. 122 n.º 2 (vigor 1900-01-01). The level of the 40 % of art. 41 n.º 6 of Reg. 337/79 is reached on the same calendar (`start` is the ratio in force before). -/
def levelFortyRatio (start : Int) (i : Nat) : Int := alignedRatio start 40000 i

theorem alignedRatio_final (s c : Int) : alignedRatio s c 5 = c := by
  unfold alignedRatio; simp; omega

theorem alignedRatio_zero (s c : Int) : alignedRatio s c 0 = s := by
  unfold alignedRatio; simp

theorem alignedRatio_after_end (s c : Int) (i : Nat) (h : 5 ≤ i) : alignedRatio s c i = c := by
  unfold alignedRatio
  have : min i 5 = 5 := Nat.min_eq_right h
  rw [this]; simp; omega

/-- The alignment never overshoots: for an increase it stays between the start and the Community ratio. -/
theorem alignedRatio_between (s c : Int) (i : Nat) (h : s ≤ c) :
    s ≤ alignedRatio s c i ∧ alignedRatio s c i ≤ c := by
  unfold alignedRatio
  have h1 : (min i 5 : Nat) ≤ 5 := Nat.min_le_right _ _
  generalize (min i 5 : Nat) = j at h1
  have hj : j = 0 ∨ j = 1 ∨ j = 2 ∨ j = 3 ∨ j = 4 ∨ j = 5 := by omega
  rcases hj with rfl | rfl | rfl | rfl | rfl | rfl <;> simp <;> omega

/-- Source: RAR 22/1985 [anexo] art. 124 (vigor 1900-01-01). Reference sum of average table-wine production for the distillation of art. 41 of Reg. 337/79 (hectolitres): fixed at 27,5 million up to the end of the 1989-90 campaign (`campaignStartYear` is the year in which the campaign starts); afterwards the computed value. -/
def referenceProduction (campaignStartYear : Nat) (computed : Nat) : Nat :=
  if campaignStartYear ≤ 1989 then 27500000 else computed

/-- Source: RAR 22/1985 [anexo] art. 126 n.º 1 (vigor 1900-01-01). Smallest actual alcoholic strength (tenths of % vol) of a table wine from the listed northern regions, from vines planted by 1 January 1985 and on the list of art. 91, until the end of 1995: 7 % vol; otherwise the general minimum. -/
def minAlcoholTenths (year : Nat) (northRegionWine plantedBy1985 onList : Bool) (generalMin : Nat) : Nat :=
  if northRegionWine && plantedBy1985 && onList && year ≤ 1995 then min generalMin 70 else generalMin

/-- Source: RAR 22/1985 [anexo] art. 126 n.º 1 second paragraph (vigor 1900-01-01). The strength must be shown on the label when it is below 9 % vol. -/
def alcoholLabelRequired (strengthTenths : Nat) : Bool := strengthTenths < 90

/-- Source: RAR 22/1985 [anexo] art. 126 n.º 2 (vigor 1900-01-01). Wines of n.º 1 may circulate only in Spanish territory. -/
def mayCirculate (wineOfParagraph1 inSpain : Bool) : Bool := !wineOfParagraph1 || inSpain

/-- Source: RAR 22/1985 [anexo] art. 127 (vigor 1900-01-01). Minimum total acidity (g, tartaric acid) of Spanish table wine sold on the Spanish market: 3,5 up to 31 December 1990, in tenths of a gram; otherwise the general minimum. -/
def minTotalAcidityTenths (d : Date) (spanishWineOnSpanishMarket : Bool) (generalMin : Nat) : Nat :=
  if spanishWineOnSpanishMarket && d ≤ ⟨1990, 12, 31⟩ then min generalMin 35 else generalMin

/-- Source: RAR 22/1985 [anexo] art. 129 (vigor 1900-01-01). Until 31 December 1995 British, Irish and Cyprus Sherry may be used in the United Kingdom and Ireland. -/
def sherryNameAllowed (name : String) (inUKOrIreland : Bool) (d : Date) : Bool :=
  (name == "British Sherry" || name == "Irish Sherry" || name == "Cyprus Sherry") && inUKOrIreland && d ≤ ⟨1995, 12, 31⟩

/-! ### Articles 137, 140, 142, 144, 145, 148, 152, 153: fruit and vegetables -/

/-- Source: RAR 22/1985 [anexo] art. 137 n.os 1 and 2 (vigor 1900-01-01). From 1 March 1986 Spain may keep a quantitative restriction on a product of the n.º 2 list only until 31 December 1989, and not after abolition under n.º 3 d). -/
def quantRestrictionAllowed (onList abolished : Bool) (d : Date) : Bool :=
  onList && d ≤ ⟨1989, 12, 31⟩ && !abolished

/-- Source: RAR 22/1985 [anexo] art. 137 n.º 3 b) (vigor 1900-01-01). Initial 1986 quota: 3 % of average Spanish production over the 3 last years, or average imports of those years if higher. -/
def initialQuota (avgProduction avgImports : Nat) : Nat := max (avgProduction * 3 / 100) avgImports

/-- Source: RAR 22/1985 [anexo] art. 137 n.º 3 c) (vigor 1900-01-01). One yearly increase of at least 10 % of the quota, rounded up. -/
def nextQuota (q : Nat) : Nat := q + (q + 9) / 10

/-- Source: RAR 22/1985 [anexo] art. 137 n.º 3 e) (vigor 1900-01-01). Quota for 1 March to 31 December 1986: the initial one less a sixth. -/
def quota1986 (initial : Nat) : Nat := initial - initial / 6

/-- Source: RAR 22/1985 [anexo] art. 137 n.º 3 c) (vigor 1900-01-01). Minimum full-year quota `n` years after 1986 (n ≥ 1; reading A: the increases start from the initial quota). -/
def quotaMin (initial : Nat) : Nat → Nat
  | 0 => initial
  | n + 1 => nextQuota (quotaMin initial n)

/-- Reading B of n.º 3 c) and e): the increase of 1987 is computed on the reduced 1986 quota. -/
def quotaMinB (initial : Nat) : Nat → Nat
  | 0 => quota1986 initial
  | n + 1 => nextQuota (quotaMinB initial n)

/-- Source: RAR 22/1985 [anexo] art. 137 n.º 3 d) (vigor 1900-01-01). Restrictions must be abolished when imports of two consecutive years are each below 90 % of the quota open that year. -/
def mustAbolish (quotaYear1 quotaYear2 importsYear1 importsYear2 : Nat) : Bool :=
  importsYear1 * 10 < quotaYear1 * 9 && importsYear2 * 10 < quotaYear2 * 9

/-- The two readings of the 1987 quota differ: for an initial quota of 600 t reading A gives 660 t, B gives 550 t, below the initial quota although the statute speaks of a progressive increase. -/
theorem quota1987_readings : quotaMin 600 1 = 660 ∧ quotaMinB 600 1 = 550 := by decide

theorem readingB_below_initial (i : Nat) (h : 60 ≤ i) : quotaMinB i 1 < i := by
  unfold quotaMinB quotaMinB nextQuota quota1986; omega

/-- Source: RAR 22/1985 [anexo] art. 140 n.º 1 (vigor 1900-01-01). Reduction (percent of the duty) of countervailing duties on imports from Spain in the `year`-th year after accession (1 to 4); none stated afterwards. -/
def countervailingReductionPercent (year : Nat) : Option Nat :=
  if 1 ≤ year && year ≤ 4 then some (2 * year) else none

/-- Source: RAR 22/1985 [anexo] art. 140 n.º 2 (vigor 1900-01-01). During the 1st phase Spanish quotations are not taken into account for the reference prices in trade between the Community and third countries. -/
def quotationCountsForReferencePrice (spanish firstPhase : Bool) : Bool := !(spanish && firstPhase)

/-- Source: RAR 22/1985 [anexo] art. 142 n.º 3 (vigor 1900-01-01). The management committee opinion is adopted with at least 54 votes in favour. -/
def committeeOpinionAdopted (votesInFavour : Nat) : Bool := 54 ≤ votesInFavour

/-- Source: RAR 22/1985 [anexo] art. 144 (vigor 1900-01-01). Until 31 December 1989 Spain may keep quantitative restrictions on imports from third countries of the products of art. 137 n.º 2. -/
def thirdCountryRestrictionAllowed (onList : Bool) (d : Date) : Bool := onList && d ≤ ⟨1989, 12, 31⟩

/-- Source: RAR 22/1985 [anexo] art. 145 (vigor 1900-01-01). Spain may postpone the progressive application of the Community preferences until the start of the 2nd phase. -/
def mayPostponePreferences (d phase2Start : Date) : Bool := d < phase2Start

/-- Source: RAR 22/1985 [anexo] art. 148 n.º 1 (vigor 1900-01-01). From 1 January 1990, until the 1st approximation, the price applied in Spain is fixed at the level of the Spanish price at the end of the 1st phase. -/
def priceFrom1990 (d : Date) (beforeFirstApproximation : Bool) (endPhase1Price : Cents) : Option Cents :=
  if ⟨1990, 1, 1⟩ ≤ d && beforeFirstApproximation then some endPhase1Price else none

/-- Source: RAR 22/1985 [anexo] art. 148 n.º 2 (vigor 1900-01-01). The common price may be applied when the gap to it is at most 3 % of the common price. -/
def commonPriceMayApply (spainPrice commonPrice : Cents) : Bool :=
  (if spainPrice ≤ commonPrice then commonPrice - spainPrice else spainPrice - commonPrice) * 100 ≤ commonPrice * 3

/-- Source: RAR 22/1985 [anexo] art. 152 n.º 2 a) (vigor 1900-01-01). Community offer price: arithmetic mean of the 3-year mean production prices of the member states plus transport and packaging, adjusted for production costs, not above the reference price applied against third countries. -/
def communityOfferPrice (productionPrices : List Cents) (transportPackaging costAdjustment referencePrice : Cents) : Cents :=
  let avg := if productionPrices.isEmpty then 0 else productionPrices.foldl (· + ·) 0 / (productionPrices.length : Int)
  min (avg + transportPackaging + costAdjustment) referencePrice

/-- Source: RAR 22/1985 [anexo] art. 152 n.º 2 b) (vigor 1900-01-01). Spanish quotation: the lowest representative quotation, or the mean of the lowest ones covering at least 30 % of the quantities marketed on the representative markets. -/
def spanishQuotation (lowest : List Cents) (covered total : Nat) : Option Cents :=
  if lowest.isEmpty || covered * 100 < 30 * total then none
  else some (lowest.foldl (· + ·) 0 / (lowest.length : Int))

/-- Source: RAR 22/1985 [anexo] art. 152 n.º 2 c) (vigor 1900-01-01). Common Customs Tariff duty (milli-percent) deductible in a year of the 2nd phase: reduced by a sixth of its amount each year (the first on 1 January 1990). -/
def deductibleDutyRate (cctRate : Rate) (year : Nat) : Rate :=
  cctRate * ((6 - (min (year - 1989) 6 : Nat) : Nat) : Int) / 6

/-- Source: RAR 22/1985 [anexo] art. 152 n.º 2 b) (vigor 1900-01-01). Spanish offer price: quotation less duty (a rate of the quotation) less the corrective amount in force. -/
def spanishOfferPrice (quotation : Cents) (dutyRate : Rate) (correctiveInForce : Cents) : Int :=
  quotation - pctOf quotation dutyRate - correctiveInForce

/-- Source: RAR 22/1985 [anexo] art. 152 n.º 2 d) and e) (vigor 1900-01-01). New corrective amount: the gap to the Community price when the Spanish offer price is lower, zero otherwise (collection ends). -/
def correctiveNext (quotation : Cents) (dutyRate : Rate) (correctiveInForce communityPrice : Cents) : Int :=
  max 0 (communityPrice - spanishOfferPrice quotation dutyRate correctiveInForce)

/-- The amount ends exactly when the price without the duty and the amount in force, `q - duty -
previous`, reaches `C`. -/
theorem correctiveNext_zero_iff (q r prev C : Int) :
    correctiveNext q r prev C = 0 ↔ C ≤ q - pctOf q r - prev := by
  unfold correctiveNext spanishOfferPrice
  simp only [Int.max_def]
  split <;> constructor <;> intro h <;> omega

/-- Not a finding: 152 n.º 2 b), d), e) at work. A Spanish price (net of duty) of 105 with a
corrective amount of 10 in force is a price of 95 without it, still 5 below a Community price of
100, so an amount of 5 is charged. -/
theorem corrective_continues_above_community :
    ∃ q prev C : Cents, C ≤ q ∧ 0 < prev ∧ 0 < correctiveNext q 0 prev C := by
  refine ⟨105, 10, 100, by decide, by decide, by decide⟩

/-- Source: RAR 22/1985 [anexo] art. 153 n.º 2 (vigor 1900-01-01). Share (per mille) of the initial duty gap that remains in a given year: 1990 to 1995 as in the table, 1996 full alignment (n.º 2, last paragraph). -/
def remainingGapPermille (year : Nat) : Nat :=
  if year < 1990 then 1000
  else if year = 1990 then 857
  else if year = 1991 then 714
  else if year = 1992 then 571
  else if year = 1993 then 428
  else if year = 1994 then 285
  else if year = 1995 then 142
  else 0

/-- Source: RAR 22/1985 [anexo] art. 153 n.º 1 (vigor 1900-01-01). Duty applied from 1 January 1990: the preferential rate plus the remaining share of the gap between the rate applied at 31 December 1989 and the preferential rate. -/
def preferenceDuty (initialRate preferentialRate : Rate) (year : Nat) : Rate :=
  preferentialRate + (initialRate - preferentialRate) * ((remainingGapPermille year : Nat) : Int) / 1000

theorem remainingGap_zero_from_1996 (y : Nat) (hy : 1996 ≤ y) : remainingGapPermille y = 0 := by
  unfold remainingGapPermille
  rw [if_neg (by omega), if_neg (by omega), if_neg (by omega), if_neg (by omega), if_neg (by omega),
    if_neg (by omega), if_neg (by omega)]

-- `decide` goes through 1996 years; without the option: maximum recursion depth reached.
set_option maxRecDepth 100000 in
theorem remainingGap_antitone_lt : ∀ y : Nat, y < 1996 → remainingGapPermille (y + 1) ≤ remainingGapPermille y := by
  decide

theorem remainingGap_antitone (y : Nat) : remainingGapPermille (y + 1) ≤ remainingGapPermille y := by
  by_cases h : y < 1996
  · exact remainingGap_antitone_lt y h
  · rw [remainingGap_zero_from_1996 (y + 1) (by omega), remainingGap_zero_from_1996 y (by omega)]
    exact Nat.le_refl _

theorem preferenceDuty_final (i p : Int) (y : Nat) (h : 1996 ≤ y) : preferenceDuty i p y = p := by
  unfold preferenceDuty
  rw [remainingGap_zero_from_1996 y h]
  simp

/-! ### Fisheries -/

/-- Source: RAR 22/1985 [anexo] art. 155 n.º 1 (vigor 1900-01-01). The common fisheries policy does not apply to the Canary Islands, Ceuta and Melilla (subject to n.º 2 and Protocol 2, which are not decidable here). -/
def cfpApplies (canaryCeutaMelilla : Bool) : Bool := !canaryCeutaMelilla

/-- Source: RAR 22/1985 [anexo] art. 161 n.º 2 (vigor 1900-01-01). Fixed supplement to Spain's hake quota: 4 500 t a year for 3 years from 1 January 1986; if the TACs exceed 45 000 t it is cut so that Spain's total quota reaches at most 18 000 t. -/
def hakeSupplement (year : Nat) (tacLevel hakeShare : Nat) : Nat :=
  if 1986 ≤ year && year ≤ 1988 then
    (if 45000 < tacLevel then min 4500 (18000 - hakeShare) else 4500)
  else 0

theorem hake_total_bounded (y tac share : Nat) (h : 45000 < tac) (hs : share ≤ 18000)
    (hy : 1986 ≤ y ∧ y ≤ 1988) : hakeSupplement y tac share + share ≤ 18000 := by
  unfold hakeSupplement
  have h1 : (1986 ≤ y && y ≤ 1988) = true := by simp [hy.1, hy.2]
  simp [h1, h]
  omega

/-- Source: RAR 22/1985 [anexo] art. 163 n.º 2 (vigor 1900-01-01). Periodic lists for the vessels of art. 158 and art. 160 n.º 1 g) cover at least one month. -/
def periodicListValid (monthsCovered : Nat) : Bool := 1 ≤ monthsCovered

/-- Source: RAR 22/1985 [anexo] art. 163 n.º 3 (vigor 1900-01-01). Enforcement and technical rules must be adopted before 1 January 1986. -/
def fisheryRulesInTime (adopted : Date) : Bool := adopted < ⟨1986, 1, 1⟩

/-- Source: RAR 22/1985 [anexo] art. 165 n.º 1 (vigor 1900-01-01). The access regime for Portuguese vessels lasts until 31 December 1995. -/
def portugueseAccessRegimeInForce (d : Date) : Bool := d ≤ ⟨1995, 12, 31⟩

/-- A fishing trip of a Portuguese vessel in Spanish waters. -/
structure FishingTrip where
  gillNets : Bool
  longlinesPerDay : Nat
  longlineMiles : Nat
  hookSpacingCm : Nat
  crustaceanCatch : Nat
  demersalOnBoard : Nat
  targetedCrustaceans : Bool

/-- Source: RAR 22/1985 [anexo] art. 165 n.os 3, 4 and 5 (vigor 1900-01-01). No gill nets; at most 2 longlines a day, each at most 20 nautical miles, hooks at least 2,70 m apart (270 cm); no crustacean fishing, except by-catch up to 10 % of the volume of hake and other demersal catches on board. -/
def FishingTrip.compliant (t : FishingTrip) : Bool :=
  !t.gillNets && t.longlinesPerDay ≤ 2 && t.longlineMiles ≤ 20 && 270 ≤ t.hookSpacingCm &&
  !t.targetedCrustaceans && t.crustaceanCatch * 10 ≤ t.demersalOnBoard

/-- Source: RAR 22/1985 [anexo] art. 165 n.os 6, 7 and 8 (vigor 1900-01-01). The number of albacore vessels must be approved before 1 March 1986 (n.º 6); the implementing and enforcement rules before 1 January 1986 (n.os 7 and 8). -/
def albacoreNumberInTime (approved : Date) : Bool := approved < ⟨1986, 3, 1⟩

/-- Source: RAR 22/1985 [anexo] art. 167 n.º 3 (vigor 1900-01-01). An extension of a fishing agreement lasts at most one year. -/
def extensionValid (months : Nat) : Bool := months ≤ 12

end Law.Acts.RAR_22_1985.P003
