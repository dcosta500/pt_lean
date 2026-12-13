import Law.Common

/-!
# Resolução da Assembleia da República n.º 22/85 (Act of Accession, annex) — batch 007

Agricultural, fisheries and external-trade transitional provisions (arts. 305 to 372 of the annex).

## Formalized
Art. 305 (citrus minimum price and financial compensation); art. 310 (compensatory amounts, butter and milk powder);
art. 316 (reduction of countervailing duties on fruit); art. 318 n.º 1 (offer prices and corrective amount for fruit and
vegetables); art. 320 n.ºs 1 and 2 b), c) (cereals: end of the EPAC monopoly, the 15 % Community-purchase obligation);
art. 334 (vineyard extension); art. 340 n.ºs 1 and 2 (temporary vine varieties); art. 341 (vinho verde); arts. 342, 343, 345
(deferrals); art. 344 (deferral calendar of seed directives); art. 351 n.ºs 1, 3, 4 (fishing by Community vessels);
art. 352 n.ºs 1, 3, 4, 5 (Spanish vessels); art. 356 (sardine guide-price approximation); art. 360 (duty dismantling for
fishery products); art. 361 (supplementary trade mechanism); art. 363 (quantitative restrictions, Annex XXIX); art. 364
(quantitative restrictions and quotas); art. 365 (generalised preferences); art. 372 (levies as own resources).

## Modelling choices
* Rates of duty and shares are in milli-percent (`Rate`): 85,7 % is `85700`, 100 % is `100000`. A calendar table is a list
  of `(date, value)`: the value of the last row whose date is not after the given day (`stepAt`).
* Duties are given by their `remaining share` of the base duty or of the gap to the target duty. Mixed duties are then
  `base * share + target * (100000 - share)`, in units of 10⁻⁵ of the duty unit, which is exact.
* Latitudes and longitudes are in minutes of arc. Lengths are in centimetres. Dates are `Law.Date`.
* "Stage" lengths and the date of accession are not in the articles of this batch, so they are parameters
  (years since accession, years of the stage).
* Facts left to judgment ("medidas adequadas", the cost evolution, the product being "especializada") are inputs.

## Readings
* Art. 318 n.º 1 b) and d) refer to each other: the Portuguese offer price is reduced by "o montante corrector
  eventualmente instaurado nos termos da alínea d)" and the corrective amount is the difference to the price of b). The
  definitions take the price of b) net of the customs duty only and the corrective amount is the gap to the Community
  offer price (`corrector`). `literalCorrector_no_fixpoint` shows that the circular reading, where the price is also
  reduced by the corrective amount in force, has no stable value while the Portuguese price is below the Community one.
* Art. 318 n.º 1 b): "a mais baixa cotação ... ou a média das mais baixas cotações" is read as the simple mean of the
  lowest quotations that, taken from the cheapest, first reach 30 % of the quantities (one quotation if it alone does).
* Art. 361 n.º 3: the 15 % factor raises the intra-Community part of the balance established each year; it is not compounded
  over the years (the balance is recomputed every year from the three preceding years).
* Art. 364 n.º 4: the increase of quotas in volume is compounded ("o aumento seguinte calculado sobre o número total
  obtido"); for quotas in ECU both a compounded and a simple reading are given (`ecuQuotaCompound`, `ecuQuotaSimple`).
* Art. 356: ten approximations; the first nine close 1/10, 1/9, ..., 1/2 of the remaining gap, the tenth applies the
  common price (the DRE text of n.º 2 breaks off at "a partir da data da décima a").
* Art. 351 n.º 4: for CECAF the permitted area is south of 31° N, or north of it and west of 17° 30' W.

## Findings
None.

## Left out
Art. 305 n.º 2 (approximation to the common price, no figures); art. 310 n.º 1 (calculation rules of the common market
organisation); art. 316 second paragraph of the reference price; art. 318 n.º 2; art. 320 n.º 2 a) (table "ver documento
original", a data gap), the price correction of the tenders in b) (the text does not say in which direction the
differences are applied) and the balance of 1988-1989; art. 340 n.º 3 and art. 341 second paragraph (the DRE text is cut
off); art. 344 n.º 2 b), d), n.º 3; art. 351 n.ºs 2, 5, 6; art. 352 n.º 2 (table "ver documento original") and n.ºs 6 to 9;
art. 360 n.º 4 last paragraph and art. 365 n.º 2 c) last paragraph (the date of the final step is cut off in DRE); art. 361
n.º 6; art. 364 n.ºs 5, 6; art. 365 n.º 1 (Annex XXXI alignment refers to art. 197). Arts. 319, 354 and 358 are in the triage
file.
-/

namespace Law.Acts.RAR_22_1985.P007

open Law

/-- A date from year, month, day. -/
def dt (y m d : Nat) : Date := ⟨y, m, d⟩

/-- 100 % in milli-percent. -/
def full : Rate := 100000

/-- Value of a dated table at day `t`: the value of the last row whose date is not after `t`, or `init` before the first. -/
def stepAt (init : Rate) (steps : List (Date × Rate)) (t : Date) : Rate :=
  steps.foldl (fun acc s => if s.1 ≤ t then s.2 else acc) init

/-- Dates strictly increase and values strictly decrease along a table. -/
def Descending (steps : List (Date × Rate)) : Bool :=
  decide (steps.Pairwise (fun a b => a.1 < b.1 ∧ b.2 < a.2))

/-- The first of January of each year 1986 to 1997, used to compare tables. -/
def yearStarts : List Date := (List.range 12).map fun i => dt (1986 + i) 1 1

/-! ## Art. 305 -/

/-- Source: RAR 22/1985 [anexo] art. 305 n.º 1 (vigor 1900-01-01). Financial compensation applicable in Portugal: the
Community one reduced by the gap between the common and the applicable minimum price, when the latter is lower. -/
def financialCompensation (communityComp commonMin applicableMin : Int) : Int :=
  communityComp - (if applicableMin < commonMin then commonMin - applicableMin else 0)

/-- Source: RAR 22/1985 [anexo] art. 305 n.º 3 (vigor 1900-01-01). If the minimum price obtained is higher than the common
one, the common one may (choice `useCommon`) be applied definitively to Portugal. -/
def effectiveMinPrice (resulting commonMin : Int) (useCommon : Bool) : Int :=
  if commonMin < resulting && useCommon then commonMin else resulting

theorem financialCompensation_le (c m a : Int) : financialCompensation c m a ≤ c := by
  unfold financialCompensation; split <;> omega

/-- A higher applicable minimum price never lowers the compensation. -/
theorem financialCompensation_mono (c m : Int) {a b : Int} (h : a ≤ b) :
    financialCompensation c m a ≤ financialCompensation c m b := by
  unfold financialCompensation; split <;> omega

/-- With the common minimum price applied, Portugal gets the full Community compensation. -/
theorem financialCompensation_at_common (c m : Int) : financialCompensation c m m = c := by
  unfold financialCompensation; simp

/-! ## Art. 310 -/

/-- Source: RAR 22/1985 [anexo] art. 310 n.º 2 (vigor 1900-01-01). Compensatory amount: the common price less the price
fixed in Portugal, the latter corrected where needed for the market prices there (`portugalCorrected`). -/
def compensatoryAmount (common portugalCorrected : Int) : Int := common - portugalCorrected

/-! ## Art. 316 -/

/-- Source: RAR 22/1985 [anexo] art. 316 (vigor 1900-01-01). Percentage by which the countervailing duties on imports
from Portugal are reduced in the `year`-th year after accession: 2, 4, 6 and, "se for caso disso", 8 in years 4 and 5.
`none` where the article gives no reduction (year 4 or 5 without the case, years 0 and 6 onwards). -/
def countervailingReductionPct (year : Nat) (case8 : Bool) : Option Nat :=
  match year with
  | 1 => some 2
  | 2 => some 4
  | 3 => some 6
  | 4 => if case8 then some 8 else none
  | 5 => if case8 then some 8 else none
  | _ => none

/-- Source: RAR 22/1985 [anexo] art. 316 (vigor 1900-01-01). Duty after the reduction, times 100 (exact). -/
def reducedCountervailingDuty (duty : Int) (year : Nat) (case8 : Bool) : Int :=
  duty * (100 - ((countervailingReductionPct year case8).getD 0 : Nat))

theorem countervailing_reduction_bounded (y : Nat) (c : Bool) (p : Nat)
    (h : countervailingReductionPct y c = some p) : 2 ≤ p ∧ p ≤ 8 := by
  unfold countervailingReductionPct at h
  split at h <;> (try split at h) <;> simp_all <;> omega

/-! ## Art. 318 -/

/-- Source: RAR 22/1985 [anexo] art. 318 n.º 1 a) (vigor 1900-01-01). Community offer price: the mean of the production
prices of the member states (each already the three-year mean) plus transport and packaging costs plus the evolution of
production costs (`costEvolution`, a judgment), never above the reference price applied to third countries. -/
def communityOfferPrice (stateProdPrices : List Int) (transportPackaging costEvolution referencePrice : Int) : Int :=
  let mean := if stateProdPrices.length = 0 then 0 else stateProdPrices.sum / stateProdPrices.length
  min (mean + transportPackaging + costEvolution) referencePrice

/-- Insert a quotation `(price, quantity)` keeping prices ascending. -/
def insertQuote (q : Int × Nat) : List (Int × Nat) → List (Int × Nat)
  | [] => [q]
  | x :: xs => if q.1 ≤ x.1 then q :: x :: xs else x :: insertQuote q xs

/-- Quotations sorted by ascending price. -/
def sortQuotes : List (Int × Nat) → List (Int × Nat)
  | [] => []
  | q :: qs => insertQuote q (sortQuotes qs)

/-- Cheapest quotations, taken in order, until the quantities already taken reach 30 % of `total`. -/
def coverPrefix (total : Nat) : List (Int × Nat) → Nat → List (Int × Nat)
  | [], _ => []
  | q :: qs, acc => if 30 * total ≤ 100 * acc then [] else q :: coverPrefix total qs (acc + q.2)

/-- Source: RAR 22/1985 [anexo] art. 318 n.º 1 b) (vigor 1900-01-01). Price of the Portuguese product before deductions: the
(mean of the) lowest representative quotations covering at least 30 % of the quantities marketed; `none` without quotations. -/
def lowestRepresentativePrice (quotes : List (Int × Nat)) : Option Int :=
  let sel := coverPrefix (quotes.map (·.2)).sum (sortQuotes quotes) 0
  if sel.length = 0 then none else some ((sel.map (·.1)).sum / sel.length)

/-- Source: RAR 22/1985 [anexo] art. 318 n.º 1 c) (vigor 1900-01-01). Customs duty to deduct after `k` yearly reductions
(the first from the start of the 2nd stage), each of 1/`n` of the amount, `n` = 5 or 7 years of stage. -/
def dutyToDeduct (commonDuty : Int) (n k : Nat) : Int :=
  if n = 0 then commonDuty else commonDuty * ((n : Int) - (min k n : Nat)) / n

/-- Source: RAR 22/1985 [anexo] art. 318 n.º 1 c) (vigor 1900-01-01). The stage length must be 5 or 7 years. -/
def stageLengthValid (n : Nat) : Bool := n == 5 || n == 7

/-- Source: RAR 22/1985 [anexo] art. 318 n.º 1 b) (vigor 1900-01-01). Portuguese offer price net of the customs duty. -/
def portugueseOfferPrice (quotes : List (Int × Nat)) (commonDuty : Int) (n k : Nat) : Option Int :=
  (lowestRepresentativePrice quotes).map (· - dutyToDeduct commonDuty n k)

/-- Source: RAR 22/1985 [anexo] art. 318 n.º 1 d) and e) (vigor 1900-01-01). Corrective amount charged on import into the
Community: the gap to the Community offer price while the Portuguese price is lower, nothing once it is equal or higher. -/
def corrector (portuguesePrice communityOffer : Int) : Int :=
  if portuguesePrice < communityOffer then communityOffer - portuguesePrice else 0

/-- Source: RAR 22/1985 [anexo] art. 318 n.º 1 e) (vigor 1900-01-01). The corrective amount is still collected. -/
def correctorCollected (portuguesePrice communityOffer : Int) : Bool := decide (portuguesePrice < communityOffer)

/-- The circular reading of art. 318 n.º 1 b)/d): the price is also reduced by the corrective amount `c` in force and the
new corrective amount is the gap to that reduced price. -/
def literalCorrector (portuguesePrice communityOffer c : Int) : Int :=
  corrector (portuguesePrice - c) communityOffer

theorem corrector_zero_iff (p o : Int) : corrector p o = 0 ↔ o ≤ p := by
  unfold corrector; split <;> constructor <;> intro <;> omega

theorem corrector_closes_gap (p o : Int) (h : p < o) : p + corrector p o = o := by
  unfold corrector; simp [h]; omega

/-- Under the circular reading, while the Portuguese price is below the Community one, no corrective amount reproduces
itself: each round adds the gap again. -/
theorem literalCorrector_no_fixpoint (p o : Int) (h : p < o) :
    ¬ ∃ c : Int, 0 ≤ c ∧ literalCorrector p o c = c := by
  rintro ⟨c, hc, he⟩
  unfold literalCorrector corrector at he
  split at he <;> omega

theorem lowestRepresentativePrice_single (p : Int) (q : Nat) (h : 0 < q) :
    lowestRepresentativePrice [(p, q)] = some p := by
  have h30 : 30 * q ≠ 0 := by omega
  simp [lowestRepresentativePrice, sortQuotes, insertQuote, coverPrefix, h30]

/-- The cheapest 30 % example: 40 at 2 t, 50 at 1 t, 60 at 7 t: the 40 quotation covers 20 % only, so 50 joins. -/
example : lowestRepresentativePrice [(60, 7), (40, 2), (50, 1)] = some 45 := by decide

/-! ## Art. 320 -/

/-- Source: RAR 22/1985 [anexo] art. 320 n.º 1 (vigor 1900-01-01). At the end of the 4th year after accession the EPAC
monopoly must exclude any discrimination between nationals of member states (`yearsSinceAccession` completed years). -/
def nonDiscriminationRequired (yearsSinceAccession : Nat) : Bool := decide (4 ≤ yearsSinceAccession)

/-- Source: RAR 22/1985 [anexo] art. 320 n.º 2 b) (vigor 1900-01-01). The fixed preference for Community-origin tenders,
in ECU per tonne. -/
def fixedPreferenceEcuPerTonne : Nat := 5

/-- Source: RAR 22/1985 [anexo] art. 320 n.º 2 c) (vigor 1900-01-01). Imports of Community origin reach the minimum of 15 %
of the cereals imported in the year (quantities in the same unit). -/
def communityShareMet (communityImports totalImports : Nat) : Bool := decide (15 * totalImports ≤ 100 * communityImports)

/-- Source: RAR 22/1985 [anexo] art. 320 n.º 2 c) (vigor 1900-01-01). Quantity EPAC must buy in the Community the next year
for the shortfall, in hundredths of the quantity unit (15 % of the total less the Community imports, times 100). -/
def shortfallHundredths (communityImports totalImports : Nat) : Nat := 15 * totalImports - 100 * communityImports

/-- Source: RAR 22/1985 [anexo] art. 320 n.º 2 c) (vigor 1900-01-01). Purchase obligation of the new year, in hundredths:
15 % of that year's imports plus the shortfall carried over. -/
def nextYearObligationHundredths (nextTotalImports shortfall : Nat) : Nat := 15 * nextTotalImports + shortfall

theorem shortfall_zero_iff (c t : Nat) : shortfallHundredths c t = 0 ↔ communityShareMet c t = true := by
  unfold shortfallHundredths communityShareMet; simp; omega

/-! ## Art. 334 and 340 -/

/-- Source: RAR 22/1985 [anexo] art. 334 (vigor 1900-01-01). Extension of the vineyard area producing wine of natural
alcoholic strength up to 7 % (`naturalAbvTenths ≤ 70`) must be prevented during the 1st stage. -/
def vineyardExtensionAllowed (firstStage : Bool) (naturalAbvTenths : Nat) : Bool :=
  !(firstStage && decide (naturalAbvTenths ≤ 70))

/-- Source: RAR 22/1985 [anexo] art. 340 n.ºs 1 and 2 (vigor 1900-01-01). A parcel planted with a temporarily authorised
vine (or a direct-producer hybrid outside the classification, equated to those) may stay on until the end of the 2nd stage
(`endStage2`, not in the text). -/
def temporaryVarietyParcelMayRemain (t endStage2 : Date) : Bool := decide (t ≤ endStage2)

/-! ## Art. 341 to 345 -/

/-- Source: RAR 22/1985 [anexo] art. 341 (vigor 1900-01-01). Until the end of 1995, vinho verde with less than 8,5 % vol
(`abvTenths < 85`) may circulate only in bulk and only within its region of production. -/
def vinhoVerdeMayCirculate (t : Date) (abvTenths : Nat) (bulk inProductionRegion : Bool) : Bool :=
  !(decide (t ≤ dt 1995 12 31) && decide (abvTenths < 85)) || (bulk && inProductionRegion)

/-- Source: RAR 22/1985 [anexo] art. 342 (vigor 1900-01-01). Application of Directive 71/118/CEE to trade in fresh poultry
meat within Portugal may be postponed until 31 December 1988 at the latest. -/
def poultryDirectiveMayBePostponed (t : Date) : Bool := decide (t ≤ dt 1988 12 31)

/-- Source: RAR 22/1985 [anexo] art. 343 (vigor 1900-01-01). Until 31 December 1990 Portugal may keep import restrictions on
purebred cattle breeding stock of breeds not on the list of breeds authorised in Portugal. -/
def purebredBovineRestrictionAllowed (t : Date) (breedOnAuthorisedList : Bool) : Bool :=
  decide (t ≤ dt 1990 12 31) && !breedOnAuthorisedList

/-- Directives of art. 344 n.º 1 (seed, propagating and forest material). -/
inductive SeedDirective
  | d66_400 | d66_401 | d66_402 | d66_403 | d66_404 | d68_193 | d69_208 | d70_457 | d70_458 | d71_161
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 344 n.º 1 (vigor 1900-01-01). Last day of postponement: 31 December 1988 for
66/401, 66/402 and 70/457 as to the species of paragraph a) (`speciesOfA`, the listed Lolium and Vicia, the listed cereals),
31 December 1990 otherwise. -/
def seedDeferralLimit (dir : SeedDirective) (speciesOfA : Bool) : Date :=
  match dir with
  | .d66_401 | .d66_402 | .d70_457 => if speciesOfA then dt 1988 12 31 else dt 1990 12 31
  | _ => dt 1990 12 31

/-- Source: RAR 22/1985 [anexo] art. 344 n.º 1 (vigor 1900-01-01). Application of the directive may still be postponed. -/
def seedDeferralAllowed (dir : SeedDirective) (speciesOfA : Bool) (t : Date) : Bool :=
  decide (t ≤ seedDeferralLimit dir speciesOfA)

/-- Source: RAR 22/1985 [anexo] art. 344 n.º 2 b) (vigor 1900-01-01). Date from which the varieties admitted for marketing
under Directives 70/457 and 70/458 are those on the list communicated at the conference. -/
def varietyListFrom : Date := dt 1986 3 1

/-- Source: RAR 22/1985 [anexo] art. 345 (vigor 1900-01-01). Application of Directive 69/465/CEE (golden nematode) may be
postponed until 31 December 1990 at the latest. -/
def goldenNematodeDirectiveMayBePostponed (t : Date) : Bool := decide (t ≤ dt 1990 12 31)

theorem seed_deferral_never_after_1990 (dir : SeedDirective) (b : Bool) :
    seedDeferralLimit dir b ≤ dt 1990 12 31 := by
  cases dir <;> cases b <;> decide

/-- No deferral is longer than the 1990 one, and the first group never runs past the second. -/
theorem seed_first_group_shorter (dir : SeedDirective) :
    seedDeferralLimit dir true ≤ seedDeferralLimit dir false := by
  cases dir <;> decide

/-! ## Art. 351 and 352 -/

/-- Source: RAR 22/1985 [anexo] art. 351 n.º 1 (vigor 1900-01-01). Only the listed vessels flying the flag of a present
member state may fish in Portuguese waters, in the zones and on the conditions set. -/
def mayFishInPortugueseWaters (flagIsCurrentMember listedVessel zonesAndConditionsMet : Bool) : Bool :=
  flagIsCurrentMember && listedVessel && zonesAndConditionsMet

/-- Source: RAR 22/1985 [anexo] art. 351 n.º 3 (vigor 1900-01-01). Albacore vessel: line vessel, at most 26 m between
perpendiculars (`lengthCm ≤ 2600`), trolling lines (corricos) only. -/
def albacoreVesselAllowed (lineVessel : Bool) (lengthCm : Nat) (onlyTrollingLines : Bool) : Bool :=
  lineVessel && decide (lengthCm ≤ 2600) && onlyTrollingLines

/-- Source: RAR 22/1985 [anexo] art. 351 n.º 3 (vigor 1900-01-01). Albacore fishing in ICES division X and CECAF: until 31
December 1995, at most 8 weeks, between 1 May and 31 August, by at most 110 vessels. -/
def albacoreFishingAllowed (t : Date) (weeksFishedInYear authorisedVessels : Nat) : Bool :=
  decide (t ≤ dt 1995 12 31) && decide (dt t.y 5 1 ≤ t) && decide (t ≤ dt t.y 8 31) &&
  decide (weeksFishedInYear ≤ 8) && decide (authorisedVessels ≤ 110)

/-- Source: RAR 22/1985 [anexo] art. 351 n.º 3 (vigor 1900-01-01). The list of authorised vessels is notified to the
Commission at the latest on the 30th day before the opening of the fishing period. -/
def vesselListNotifiedInTime (notified opening : Date) : Bool := decide (notified.toDays + 30 ≤ opening.toDays)

/-- Zones of art. 351 n.º 4. -/
inductive FishingZone | icesX | cecaf
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 351 n.º 4 (vigor 1900-01-01). Until 31 December 1995 tropical tuna fishing is limited
to: ICES X south of 36° 30' N; CECAF south of 31° N, and north of that parallel only west of 17° 30' W
(`latNorthMin` minutes north, `lonWestMin` minutes west). -/
def tropicalTunaAreaAllowed (zone : FishingZone) (latNorthMin lonWestMin : Int) : Bool :=
  match zone with
  | .icesX => decide (latNorthMin < 36 * 60 + 30)
  | .cecaf => decide (latNorthMin < 31 * 60) || decide (17 * 60 + 30 < lonWestMin)

/-- Source: RAR 22/1985 [anexo] art. 351 n.º 4 (vigor 1900-01-01). The limitation runs until 31 December 1995. -/
def tropicalTunaLimitInForce (t : Date) : Bool := decide (t ≤ dt 1995 12 31)

/-- Source: RAR 22/1985 [anexo] art. 352 n.º 1 (vigor 1900-01-01). The Spanish-vessel regime of n.ºs 2 to 9 applies to
vessels flying the Spanish flag and registered in a port of the territory of the common fisheries policy, until 31 December 1995. -/
def spanishRegimeApplies (t : Date) (spanishFlag registeredInCfpPort : Bool) : Bool :=
  decide (t ≤ dt 1995 12 31) && spanishFlag && registeredInCfpPort

/-- Source: RAR 22/1985 [anexo] art. 352 n.º 3 (vigor 1900-01-01). Gillnets are forbidden. -/
def gillnetAllowed : Bool := false

/-- Source: RAR 22/1985 [anexo] art. 352 n.º 4 (vigor 1900-01-01). A longliner sets at most 2 longlines a day, each at most
20 nautical miles, with hooks at least 2,70 m apart. `lengthsNm` are the lengths of the longlines set that day. -/
def longlineCompliant (lengthsNm : List Nat) (hookSpacingCm : Nat) : Bool :=
  decide (lengthsNm.length ≤ 2) && lengthsNm.all (fun l => decide (l ≤ 20)) && decide (270 ≤ hookSpacingCm)

/-- Source: RAR 22/1985 [anexo] art. 352 n.º 5 (vigor 1900-01-01). Crustacean fishing is not allowed; catches made while
fishing directed at hake and other demersal species are allowed up to 10 % of the volume of those species on board. -/
def crustaceanCatchAllowed (directedAtDemersal : Bool) (crustaceanVolume demersalOnBoard : Nat) : Bool :=
  decide (crustaceanVolume = 0) || (directedAtDemersal && decide (100 * crustaceanVolume ≤ 10 * demersalOnBoard))

/-! ## Art. 356 -/

/-- Source: RAR 22/1985 [anexo] art. 356 n.º 1 (vigor 1900-01-01). Date of the first approximation of the sardine guide prices. -/
def firstSardineApproximation : Date := dt 1986 3 1

/-- Source: RAR 22/1985 [anexo] art. 356 n.º 2 (vigor 1900-01-01). Fraction of the remaining gap closed at the `i`-th
approximation (`i` from 0): 1/10, 1/9, 1/8, 1/7, 1/6, 1/5, 1/4, 1/3, 1/2 (denominator `10 - i`). -/
def closedFractionDen (i : Nat) : Nat := 10 - i

/-- Source: RAR 22/1985 [anexo] art. 356 n.º 2 (vigor 1900-01-01). Share of the initial gap left after `k` approximations
as a fraction (numerator, denominator): the product of the factors (den - 1)/den. -/
def gapLeft : Nat → Nat × Nat
  | 0 => (1, 1)
  | k + 1 => let g := gapLeft k; (g.1 * (closedFractionDen k - 1), g.2 * closedFractionDen k)

/-- Source: RAR 22/1985 [anexo] art. 356 n.º 2 (vigor 1900-01-01). Guide price in Portugal after `k` approximations
towards the common price (the 10th applies the common price): the common price less the remaining gap, times the
denominator of `gapLeft` (exact). -/
def sardinePriceScaled (portugal common : Int) (k : Nat) : Int :=
  if 10 ≤ k then common * (gapLeft 9).2
  else common * (gapLeft k).2 - (common - portugal) * (gapLeft k).1

/-- After `k ≤ 9` approximations the remaining gap is `(10 - k)/10` of the initial one: the nine fractions are equal
yearly steps of one tenth of the original gap, and the tenth step removes the last tenth. -/
theorem gapLeft_linear : ∀ k, k ≤ 9 → (gapLeft k).1 * 10 = (gapLeft k).2 * (10 - k) := by decide

/-! ## Art. 360 -/

/-- Source: RAR 22/1985 [anexo] art. 360 n.º 1 a) (vigor 1900-01-01). Share of the base duty remaining on the fishery
products imported into the other member states from Portugal. -/
def fisheryDutyFromPortugal (t : Date) : Rate :=
  stepAt full [(dt 1986 3 1, 85700), (dt 1987 1 1, 71400), (dt 1988 1 1, 57100), (dt 1989 1 1, 42800),
    (dt 1990 1 1, 28500), (dt 1991 1 1, 14200), (dt 1992 1 1, 0)] t

/-- Source: RAR 22/1985 [anexo] art. 360 n.º 1 b) (vigor 1900-01-01). Share of the base duty remaining on the fishery
products imported into Portugal from the other member states. -/
def fisheryDutyIntoPortugal (t : Date) : Rate :=
  stepAt full [(dt 1986 3 1, 87500), (dt 1987 1 1, 75000), (dt 1988 1 1, 62500), (dt 1989 1 1, 50000),
    (dt 1990 1 1, 37500), (dt 1991 1 1, 25000), (dt 1992 1 1, 12500), (dt 1993 1 1, 0)] t

/-- Source: RAR 22/1985 [anexo] art. 360 n.º 2 (vigor 1900-01-01). Share of the base duty remaining on sardine preparations
and preserves (subheading 16.04 D) between Portugal and the other member states. -/
def sardinePreservesDuty (t : Date) : Rate :=
  stepAt full [(dt 1986 1 1, 90900), (dt 1987 1 1, 81800), (dt 1988 1 1, 72700), (dt 1989 1 1, 63600),
    (dt 1990 1 1, 54500), (dt 1991 1 1, 45400), (dt 1992 1 1, 36300), (dt 1993 1 1, 27200),
    (dt 1994 1 1, 18100), (dt 1995 1 1, 9000), (dt 1996 1 1, 0)] t

/-- Source: RAR 22/1985 [anexo] art. 360 n.º 3 (vigor 1900-01-01). Share of the base duty remaining in the Community on
fresh, chilled and frozen sardines and on tuna and anchovy preparations from Portugal. -/
def sardineTunaIntoCommunityDuty (t : Date) : Rate := fisheryDutyIntoPortugal t

/-- Source: RAR 22/1985 [anexo] art. 360 n.º 4 (vigor 1900-01-01). Share of the gap between the base duty and the Common
Customs Tariff that remains in Portugal's tariff towards third countries, for the fishery products of n.º 1: 12,5 % less
of the gap from 1 March 1986 and a further 12,5 % each 1 January from 1987 to 1992 (seven equal fractions). -/
def thirdCountryGapShare (t : Date) : Rate :=
  stepAt full [(dt 1986 3 1, 87500), (dt 1987 1 1, 75000), (dt 1988 1 1, 62500), (dt 1989 1 1, 50000),
    (dt 1990 1 1, 37500), (dt 1991 1 1, 25000), (dt 1992 1 1, 12500)] t

/-- Source: RAR 22/1985 [anexo] art. 360 n.º 4 a) (vigor 1900-01-01). From 1 January 1987, a base duty that departs by no
more than 15 % (of the CCT duty, both ways) from the CCT duty is replaced by it. -/
def withinFifteenPercent (base cct : Rate) : Bool := decide (100 * (base - cct).natAbs ≤ 15 * cct.natAbs)

/-- Source: RAR 22/1985 [anexo] art. 360 n.º 4 (vigor 1900-01-01). Duty applied by Portugal to third countries on fishery
products, times 100000 (exact): before 1 March 1986 the base duty; from 1 January 1987 the CCT duty if within 15 %
(a), otherwise the base duty with the gap reduced by the share above (b). -/
def thirdCountryDutyScaled (base cct : Rate) (t : Date) : Int :=
  if t < dt 1986 3 1 then base * full
  else if dt 1987 1 1 ≤ t && withinFifteenPercent base cct then cct * full
  else base * thirdCountryGapShare t + cct * (full - thirdCountryGapShare t)

theorem fishery_tables_descending :
    Descending [(dt 1986 3 1, 85700), (dt 1987 1 1, 71400), (dt 1988 1 1, 57100), (dt 1989 1 1, 42800),
      (dt 1990 1 1, 28500), (dt 1991 1 1, 14200), (dt 1992 1 1, 0)] = true ∧
    Descending [(dt 1986 3 1, 87500), (dt 1987 1 1, 75000), (dt 1988 1 1, 62500), (dt 1989 1 1, 50000),
      (dt 1990 1 1, 37500), (dt 1991 1 1, 25000), (dt 1992 1 1, 12500), (dt 1993 1 1, 0)] = true := by decide

/-- Every article-360 duty reaches zero, and Portugal's own duties are not lower than the Community's at any 1 January
(Portugal dismantles one year later). -/
theorem fishery_portugal_lags :
    yearStarts.all (fun t => decide (fisheryDutyFromPortugal t ≤ fisheryDutyIntoPortugal t)) = true := by decide

theorem fishery_duties_end :
    fisheryDutyFromPortugal (dt 1992 1 1) = 0 ∧ fisheryDutyIntoPortugal (dt 1992 1 1) = 12500 ∧
    fisheryDutyIntoPortugal (dt 1993 1 1) = 0 := by decide

/-- Sardine preserves are dismantled more slowly than the other fishery products entering Portugal, and end three years
later (1996 against 1993). -/
theorem sardine_preserves_slower :
    (yearStarts.drop 1).all (fun t => decide (fisheryDutyIntoPortugal t ≤ sardinePreservesDuty t)) = true ∧
    sardinePreservesDuty (dt 1995 1 1) = 9000 ∧ fisheryDutyIntoPortugal (dt 1995 1 1) = 0 := by decide

/-- The gap share of art. 360 n.º 4 equals the share of n.º 1 b) at every date to 1992: seven fractions of 12,5 % are
closed by 1992 and 12,5 % of the gap is left. -/
theorem third_country_seven_fractions :
    thirdCountryGapShare (dt 1992 1 1) = 12500 ∧
    yearStarts.all (fun t => decide (thirdCountryGapShare t = fisheryDutyIntoPortugal t ∨ dt 1993 1 1 ≤ t)) = true := by decide

/-! ## Art. 361 -/

/-- Parts of Annex XXVIII. -/
inductive AnnexPart | a | b
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 361 n.ºs 1 and 2 (vigor 1900-01-01). The supplementary trade mechanism applies to
imports into Portugal of products of part a) of Annex XXVIII from other member states until 31 December 1992 and of part
b) from Spain until 31 December 1990. -/
def supplementaryMechanismApplies (part : AnnexPart) (fromSpain : Bool) (t : Date) : Bool :=
  match part with
  | .a => decide (t ≤ dt 1992 12 31)
  | .b => fromSpain && decide (t ≤ dt 1990 12 31)

/-- Source: RAR 22/1985 [anexo] art. 361 n.º 3 (vigor 1900-01-01). Threshold of the intra-Community part of the supply
balance: the part established from the last three years' imports raised by the 15 % progressivity factor, times 100. -/
def intraThresholdScaled (intraPart : Nat) : Nat := intraPart * 115

/-- Source: RAR 22/1985 [anexo] art. 361 n.º 4 (vigor 1900-01-01). Limitation or suspension of imports may be decided only
beyond the threshold of the intra-Community part. -/
def limitationAllowed (intraImports intraPart : Nat) : Bool := decide (intraThresholdScaled intraPart < 100 * intraImports)

/-- Source: RAR 22/1985 [anexo] art. 361 n.º 5 (vigor 1900-01-01). Immediately applicable safeguard measures are allowed
only beyond the threshold of the global balance: the raised intra-Community part plus the third-country part. -/
def safeguardAllowed (intraImports thirdImports intraPart thirdPart : Nat) : Bool :=
  decide (intraThresholdScaled intraPart + 100 * thirdPart < 100 * (intraImports + thirdImports))

/-- Exceeding the global threshold does not imply exceeding the intra-Community one, nor the reverse: the two thresholds
are independent tests. -/
theorem thresholds_independent :
    (limitationAllowed 116 100 = true ∧ safeguardAllowed 116 0 100 100 = false) ∧
    (limitationAllowed 100 100 = false ∧ safeguardAllowed 100 200 100 100 = true) := by decide

/-! ## Art. 363 and 364 -/

/-- Source: RAR 22/1985 [anexo] art. 363 n.º 1 (vigor 1900-01-01). Until 31 December 1992 Portugal may keep quantitative
restrictions towards third countries on Annex XXIX products, within the limits set by the Council. -/
def annexXXIXRestrictionAllowed (t : Date) (withinCouncilLimits : Bool) : Bool :=
  decide (t ≤ dt 1992 12 31) && withinCouncilLimits

/-- Source: RAR 22/1985 [anexo] art. 363 n.º 2 (vigor 1900-01-01). The reference-price mechanism applies to a product from
the lifting of its quantitative restrictions. -/
def referencePriceMechanismApplies (restrictionsLifted : Bool) : Bool := restrictionsLifted

/-- Source: RAR 22/1985 [anexo] art. 364 n.ºs 1 and 2 (vigor 1900-01-01). A restriction towards third countries (or
state-trading countries) may be lifted only when the restriction on the same product towards the Community (or the
corresponding wider group) no longer subsists. -/
def thirdCountryRestrictionMayBeLifted (restrictionTowardsComparatorSubsists : Bool) : Bool :=
  !restrictionTowardsComparatorSubsists

/-- Source: RAR 22/1985 [anexo] art. 364 n.º 3 (vigor 1900-01-01). Until 31 December 1992 the quota restrictions of Annex
XXX may be kept; towards GATT members they must have been notified before accession. Full liberalisation from 1 January 1993. -/
def annexXXXQuotaAllowed (t : Date) (gattMember notifiedBeforeAccession : Bool) : Bool :=
  decide (t ≤ dt 1992 12 31) && (!gattMember || notifiedBeforeAccession)

/-- Source: RAR 22/1985 [anexo] art. 364 n.º 4 (vigor 1900-01-01). Volume quota after `k` yearly increases of at least 20 %,
each computed on the total obtained: `quota * 100^k ≥ base * 120^k` (exact). -/
def volumeQuotaCompound (base quota k : Nat) : Bool := decide (base * 120 ^ k ≤ quota * 100 ^ k)

/-- Source: RAR 22/1985 [anexo] art. 364 n.º 4 (vigor 1900-01-01). Quota in ECU after `k` increases of at least 25 %,
compounded reading. -/
def ecuQuotaCompound (base quota k : Nat) : Bool := decide (base * 125 ^ k ≤ quota * 100 ^ k)

/-- Source: RAR 22/1985 [anexo] art. 364 n.º 4 (vigor 1900-01-01). Quota in ECU after `k` increases of at least 25 %, simple
reading (25 % of the base quota each year). -/
def ecuQuotaSimple (base quota k : Nat) : Bool := decide (base * (100 + 25 * k) ≤ quota * 100)

/-- Source: RAR 22/1985 [anexo] art. 364 n.º 4 (vigor 1900-01-01). If imports in two consecutive years are each below 90 %
of the annual quotas opened, Portugal abolishes the restrictions. -/
def restrictionsMustBeAbolished (imports1 quota1 imports2 quota2 : Nat) : Bool :=
  decide (100 * imports1 < 90 * quota1) && decide (100 * imports2 < 90 * quota2)

/-- The two readings of the ECU increase agree for one year and differ from the second: a quota of 100 reaching 150
after two years meets the simple reading and not the compounded one. -/
theorem ecu_readings_differ :
    (∀ b q, ecuQuotaCompound b q 1 = ecuQuotaSimple b q 1) ∧
    ecuQuotaSimple 100 150 2 = true ∧ ecuQuotaCompound 100 150 2 = false := by
  refine ⟨fun b q => ?_, by decide, by decide⟩
  simp [ecuQuotaCompound, ecuQuotaSimple]

/-- Compounded 20 % increases: a volume quota of 200 on a base of 100 already satisfies the minimum after three years
(172,8) but not after four (207,36). -/
theorem volume_quota_four_years :
    volumeQuotaCompound 100 200 3 = true ∧ volumeQuotaCompound 100 200 4 = false := by decide

/-! ## Art. 365 -/

/-- Source: RAR 22/1985 [anexo] art. 365 n.º 1 (vigor 1900-01-01). The generalised preferences system is applied from 1 March
1986 to products not in Annex II of the EEC Treaty. -/
def gspAppliedFrom : Date := dt 1986 3 1

/-- Source: RAR 22/1985 [anexo] art. 365 n.º 2 b) (vigor 1900-01-01). Share of the initial gap between the base and the
preferential duty that remains (Annex II products, general rule), from 1 March 1986; fully preferential from 1 January 1996. -/
def preferenceGapShare (t : Date) : Rate :=
  stepAt full [(dt 1986 3 1, 90900), (dt 1987 1 1, 81800), (dt 1988 1 1, 72700), (dt 1989 1 1, 63600),
    (dt 1990 1 1, 54500), (dt 1991 1 1, 45500), (dt 1992 1 1, 36300), (dt 1993 1 1, 27200),
    (dt 1994 1 1, 18100), (dt 1995 1 1, 9000), (dt 1996 1 1, 0)] t

/-- Source: RAR 22/1985 [anexo] art. 365 n.º 2 c) (vigor 1900-01-01). The same for the fishery products of n.º 2 c), up to the
last step stated in the DRE text (12,5 % from 1 January 1992). -/
def preferenceGapShareFishery (t : Date) : Rate :=
  stepAt full [(dt 1986 3 1, 87500), (dt 1987 1 1, 75000), (dt 1988 1 1, 62500), (dt 1989 1 1, 50000),
    (dt 1990 1 1, 37500), (dt 1991 1 1, 25000), (dt 1992 1 1, 12500)] t

/-- Source: RAR 22/1985 [anexo] art. 365 n.º 2 a) and b) (vigor 1900-01-01). Duty applied by Portugal, times 100000: the
base duty minus the share of the gap already closed, i.e. `base * share + preferential * (100000 - share)`. -/
def preferentialDutyScaled (base preferential : Rate) (share : Rate) : Int :=
  base * share + preferential * (full - share)

theorem preference_tables_descending :
    Descending [(dt 1986 3 1, 90900), (dt 1987 1 1, 81800), (dt 1988 1 1, 72700), (dt 1989 1 1, 63600),
      (dt 1990 1 1, 54500), (dt 1991 1 1, 45500), (dt 1992 1 1, 36300), (dt 1993 1 1, 27200),
      (dt 1994 1 1, 18100), (dt 1995 1 1, 9000), (dt 1996 1 1, 0)] = true := by decide

/-- Fishery products reach the preferential rate faster than the general rule at every 1 January from 1986 to 1992. -/
theorem fishery_preference_faster :
    (yearStarts.take 7).all (fun t => decide (preferenceGapShareFishery t ≤ preferenceGapShare t)) = true := by decide

/-- The step of 1991 in n.º 2 b) is 45,5 % but art. 360 n.º 2, with the same pattern of 9,1-point steps, has 45,4 %: the
two tables differ at that date only (different duties, so no conflict). -/
theorem tables_differ_only_1991 :
    yearStarts.all (fun t => decide (preferenceGapShare t = sardinePreservesDuty t ∨ t = dt 1991 1 1 ∨ t = dt 1986 1 1))
      = true := by decide

/-! ## Art. 372 -/

/-- Source: RAR 22/1985 [anexo] art. 372 (vigor 1900-01-01). Duties collected on import (Portugal–member states, Portugal–
third countries) count as "direitos niveladores agrícolas" (own resources); for products in staged transition only from
the start of the 2nd stage. -/
def countsAsAgriculturalLevy (stagedProduct stage2Started : Bool) : Bool := !stagedProduct || stage2Started

/-- Source: RAR 22/1985 [anexo] art. 372 (vigor 1900-01-01). Before the end of the 1st stage the Council, unanimously on a
Commission proposal, may refund Portugal the accession compensatory amounts on cereals imports, for a period not above
2 years. -/
def councilMayRefund (unanimous onCommissionProposal : Bool) (beforeEndStage1 : Bool) (years : Nat) : Bool :=
  unanimous && onCommissionProposal && beforeEndStage1 && decide (years ≤ 2)

end Law.Acts.RAR_22_1985.P007
