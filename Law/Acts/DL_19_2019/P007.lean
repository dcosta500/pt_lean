import Law.Common

/-!
# DL 19/2019 (SIGI regime), batch 007: requirements, constitution, conversion, assets, listing, dividends, loss

## Articles formalized
* art. 3 (cumulative requirements to be a SIGI, minimum capital 5 000 000 €).
* art. 4 n.ºs 1, 2, 4 to 8, 10 (constitution; no deferred contributions; incomplete public subscription).
* art. 5 n.ºs 1 to 4 (conversion of an SA; effect on the first day of the next tax period).
* art. 6 n.ºs 2, 5 to 9 (conversion of a corporate OII; 90 % of capital; exit right, 15 and 60 day periods).
* art. 8 n.ºs 1 to 4, 5, 8, 9, 12 (asset composition 80 % / 75 %, holding period, 60 % debt cap, co-ownership).
* art. 9 n.ºs 1, 2 (listing within one year; dispersion 20 % / 25 % with the < 2 % voting-rights test).
* art. 10 (minimum distribution 90 % / 75 %, nine months; 75 % reinvestment in three years; legal reserve cap 20 %).
* art. 11 n.ºs 1, 3, 4 (causes of loss of SIGI status; three-year bar on re-acquiring it).
* art. 11-A n.ºs 2 to 4 (three-year lease holding for the EBF art. 22 n.º 3 exclusion; short tax period on loss).

## Modelling choices and readings
* Money in cents, percentages in milli-percent (`Rate`). Percentage tests are cross-multiplied, so no rounding.
* Requirements that point to other provisions (CSC art. 413 n.º 1 b), art. 7, art. 9, the CSC majority for
  amending the articles, EBF arts. 22 and 22-A) are `Bool` inputs; their content is not restated here.
* Art. 4 n.º 8: the 3/4 test is on the number of shares destined to the public; "pelo menos" is `≥`.
* Art. 5 n.º 4: the tax period is assumed to start every year on day 1 of month `startMonth` (calendar year:
  `startMonth = 1`). "após a data do registo" is read strictly: a registration made on the first day of a tax period
  takes effect on the first day of the following one.
* Art. 6 n.ºs 7, 9: periods in days counted from the disclosure / the effect date (`Date.toDays` differences);
  "no prazo de" means elapsed ≤ N.
* Art. 8 n.º 2: "a partir do segundo ano após a constituição" admits two readings (from the start of the second year,
  i.e. one full year elapsed; or once two full years have elapsed). Reading A (one year) is used;
  `art8_n2_readings_differ` gives the cases where they differ.
* Art. 9 n.º 2: the first "ano civil completo após admissão" is the admission year when admission is on 1 January,
  otherwise the next year. "A partir do final" of year Y means from 1 January of Y + 1.
* Art. 10 n.º 1: negative profits count as zero; the minimum dividend is exact (`100·div ≥ 90·a + 75·b`).
* Art. 11 n.º 1 b): "simultaneamente ... n.os 1 e 2 do artigo 8.º" is read as: the n.º 1 limits are breached at a
  time when n.º 2 makes them applicable; the breach must last more than six months (months as a `Nat` input).
* Art. 11-A n.º 3: the deemed tax period runs from the cessation date to 31 December of the same year.

## Notes (not findings)
* Art. 11 n.º 1 c): "durante dois exercícios sociais consecutivos ou quaisquer dois por cada cinco" — the first limb
  is subsumed by the second (`art11_c_consecutive_redundant`): two consecutive breached years always lie in a
  window of five.
* Art. 8 n.º 1: "maioritariamente" is implied by either cumulative limit (`art8_limits_imply_majority`).
* Art. 6: if the conversion takes effect no earlier than the disclosure, the 60-day settlement deadline always ends
  after the 15-day notice deadline (`art6_settlement_after_notice`); a retroactive effect date more than 45 days
  before the disclosure would invert them, but the text gives no reason to expect one.
* Art. 5 n.º 4 excludes pre-conversion reserves from art. 10 n.º 1, which concerns only the year's profits anyway.

## Findings
None.

## Left out
Art. 4 n.ºs 3, 9 (references to CSC arts. 279 to 283 and CVM title III); art. 5 n.º 5 (qualification for CSC
art. 124); art. 6 n.ºs 1, 3, 4 (references and communication duties without a period); art. 8 n.ºs 6, 7, 10, 11
(what counts as one property / valuation methodology, encoded only as inputs); art. 9 n.º 3; art. 11 n.ºs 2, 5;
art. 11-A n.º 1 (pure reference to EBF arts. 22 and 22-A).
-/

namespace Law.Acts.DL_19_2019.P007

open Law

/-! ## Art. 3: requirements -/

/-- Source: DL 19/2019 [corpo] art. 3 c) (vigor 1900-01-01). Minimum subscribed and paid-up share capital, 5 000 000 €. -/
def minCapital : Cents := 500000000

structure Candidate where
  commercialCompany : Bool
  seatAndManagementInPT : Bool
  isSA : Bool
  fiscalModel413_1b : Bool
  objectArt7 : Bool
  subscribedCapital : Cents
  paidCapital : Cents
  onlyOrdinaryShares : Bool
  meetsArt8 : Bool
  firmaHasSigiMention : Bool
  sharesTradedArt9 : Bool

/-- Source: DL 19/2019 [corpo] art. 3 a), b), c) (vigor 1900-01-01). Requirements whose failure causes loss of status (art. 11 n.º 1 a)). -/
def coreRequirements (c : Candidate) : Bool :=
  c.isSA && c.fiscalModel413_1b && c.objectArt7 &&
  decide (c.subscribedCapital ≥ minCapital) && decide (c.paidCapital ≥ minCapital) && c.onlyOrdinaryShares

/-- Source: DL 19/2019 [corpo] art. 3 (vigor 1900-01-01). A commercial company with seat and effective management in Portugal is a SIGI iff it meets a) to f) cumulatively. -/
def isSIGI (c : Candidate) : Bool :=
  c.commercialCompany && c.seatAndManagementInPT && coreRequirements c &&
  c.meetsArt8 && c.firmaHasSigiMention && c.sharesTradedArt9

/-! ## Art. 4: constitution -/

/-- Source: DL 19/2019 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Deferral of contributions is never allowed: paid capital must equal subscribed capital. -/
def contributionsLawful (subscribed paid : Cents) : Bool := decide (paid = subscribed)

/-- Source: DL 19/2019 [corpo] art. 4 n.º 5 (vigor 1900-01-01). No advantage of any kind may be granted to promoters. -/
def promoterAdvantageLawful (_advantage : Bool) : Bool := false

/-- Source: DL 19/2019 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Promoters' shares are freely transferable at once and of the same class. -/
def promoterSharesImmediatelyTransferable : Bool := true

/-- Source: DL 19/2019 [corpo] art. 4 n.º 6 (vigor 1900-01-01). No constitutive assembly is needed; officers are named in the articles. -/
def constitutiveAssemblyRequired : Bool := false

/-- Source: DL 19/2019 [corpo] art. 4 n.º 10 (vigor 1900-01-01). The constitution resolution cannot be annulled at the request of a non-approving subscriber. -/
def annulmentByDissentingSubscriberAdmissible (_subscriberApproved : Bool) : Bool := false

structure PublicOffer where
  publicShares : Nat          -- shares destined to the public
  publicSubscribed : Nat
  promoterShares : Nat
  promoterSubscribed : Nat
  subscribedValue : Cents     -- sum of nominal or issue values subscribed
  incompleteMentioned : Bool  -- express mention in the offer documents

/-- Source: DL 19/2019 [corpo] art. 4 n.ºs 7, 8 (vigor 1900-01-01). Registration may be made definitive after full subscription, or after incomplete subscription of ≥ 3/4 of public shares with a), b), c). -/
def canConvertRegistration (o : PublicOffer) : Bool :=
  (decide (o.publicSubscribed ≥ o.publicShares) && decide (o.promoterSubscribed ≥ o.promoterShares)) ||
  (decide (4 * o.publicSubscribed ≥ 3 * o.publicShares) &&
   decide (o.promoterSubscribed ≥ o.promoterShares) &&
   decide (o.subscribedValue ≥ minCapital) &&
   o.incompleteMentioned)

/-- An incomplete subscription never lets a SIGI be registered below the art. 3 c) minimum capital. -/
theorem art4_incomplete_respects_min_capital (o : PublicOffer)
    (h : canConvertRegistration o = true) (hinc : o.publicSubscribed < o.publicShares) :
    o.subscribedValue ≥ minCapital := by
  unfold canConvertRegistration at h
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [minCapital, Cents] at *
  omega

/-- Promoters' full subscription is required in every case (complete or incomplete). -/
theorem art4_promoters_always_full (o : PublicOffer) (h : canConvertRegistration o = true) :
    o.promoterSubscribed ≥ o.promoterShares := by
  unfold canConvertRegistration at h
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-! ## Art. 5: conversion of an SA -/

/-- Source: DL 19/2019 [corpo] art. 5 n.ºs 1 to 3 (vigor 1900-01-01). Conversion needs a resolution (with the amendments) passed by the majority for amending the articles, and compliance afterwards. -/
def saConversionValid (passedByAmendmentMajority amendmentsApproved compliesAfter : Bool) : Bool :=
  passedByAmendmentMajority && amendmentsApproved && compliesAfter

/-- Source: DL 19/2019 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Effect: first day of the tax period after the registration date (tax periods start on day 1 of `startMonth`). -/
def saConversionEffect (registration : Date) (startMonth : Nat) : Date :=
  if registration < ⟨registration.y, startMonth, 1⟩ then ⟨registration.y, startMonth, 1⟩
  else ⟨registration.y + 1, startMonth, 1⟩

/-- The conversion never takes effect on or before the registration date. -/
theorem art5_effect_after_registration (r : Date) (sm : Nat) (hm : 1 ≤ sm ∧ sm ≤ 12)
    (hr : r.m ≤ 12 ∧ r.d ≤ 31) :
    r < saConversionEffect r sm := by
  unfold saConversionEffect
  split
  · assumption
  · show r.key < _
    simp only [Date.key]
    omega

/-! ## Art. 6: conversion of a corporate OII -/

/-- Source: DL 19/2019 [corpo] art. 6 n.ºs 2, 3 (vigor 1900-01-01). The resolution needs votes for corresponding to 90 % of share capital. -/
def oiiConversionPassed (capitalVotingFor totalCapital : Nat) : Bool :=
  decide (100 * capitalVotingFor ≥ 90 * totalCapital)

/-- Source: DL 19/2019 [corpo] art. 6 n.ºs 6, 7 (vigor 1900-01-01). Exit right: only shareholders who voted against, notice in writing within 15 days of disclosure. -/
def exitRightValid (votedAgainst writtenNotice : Bool) (disclosure notice : Date) : Bool :=
  votedAgainst && writtenNotice &&
  decide (disclosure.toDays ≤ notice.toDays) && decide (notice.toDays ≤ disclosure.toDays + 15)

/-- Source: DL 19/2019 [corpo] art. 6 n.ºs 5, 8, 9 (vigor 1900-01-01). Settlement of the exit (valued at the effect date) is due within 60 days of the effect date set in the resolution. -/
def exitSettlementOnTime (effect settlement : Date) : Bool :=
  decide (settlement.toDays ≤ effect.toDays + 60)

/-- Source: DL 19/2019 [corpo] art. 6 n.º 5 (vigor 1900-01-01). The OII authorization lapses on the effect date of the conversion. -/
def oiiAuthorizationInForce (effect today : Date) : Bool := decide (today.toDays < effect.toDays)

/-- If the conversion takes effect no earlier than the disclosure, the settlement deadline falls after the notice deadline. -/
theorem art6_settlement_after_notice (disclosure effect : Date)
    (h : disclosure.toDays ≤ effect.toDays) :
    disclosure.toDays + 15 < effect.toDays + 60 := by omega

/-! ## Art. 8: assets and debt -/

structure Balance where
  totalAssets : Cents
  art7Assets : Cents          -- rights and holdings of art. 7 n.º 1 (n.ºs 5 to 8 applied by the caller)
  leasedRealEstate : Cents    -- rights over leased real estate (incl. atypical contracts)
  debt : Cents

/-- Source: DL 19/2019 [corpo] art. 8 n.º 1 a), b) (vigor 2019-09-09). Cumulative limits: art. 7 n.º 1 assets ≥ 80 %, leased real estate ≥ 75 % of total assets. -/
def compositionOk (b : Balance) : Bool :=
  decide (100 * b.art7Assets ≥ 80 * b.totalAssets) && decide (100 * b.leasedRealEstate ≥ 75 * b.totalAssets)

/-- Source: DL 19/2019 [corpo] art. 8 n.º 2 (vigor 2019-09-09). Reading A: the composition limits apply at all times from the start of the second year (≥ 1 full year since constitution). -/
def compositionApplies (fullYearsSinceConstitution : Nat) : Bool := decide (fullYearsSinceConstitution ≥ 1)

/-- Reading B of art. 8 n.º 2: after two full years. -/
def compositionAppliesB (fullYearsSinceConstitution : Nat) : Bool := decide (fullYearsSinceConstitution ≥ 2)

theorem art8_n2_readings_differ (n : Nat) :
    compositionApplies n ≠ compositionAppliesB n ↔ n = 1 := by
  unfold compositionApplies compositionAppliesB
  by_cases h1 : n ≥ 1 <;> by_cases h2 : n ≥ 2 <;> simp [h1, h2] <;> omega

/-- Source: DL 19/2019 [corpo] art. 8 n.º 3 (vigor 2019-09-09). Each art. 7 n.º 1 right or holding must be held for at least three years after acquisition. -/
def holdingOk (yearsHeld : Nat) : Bool := decide (yearsHeld ≥ 3)

/-- Source: DL 19/2019 [corpo] art. 8 n.º 4 (vigor 2019-09-09). Debt may never exceed 60 % of total assets. -/
def debtOk (b : Balance) : Bool := decide (100 * b.debt ≤ 60 * b.totalAssets)

/-- Source: DL 19/2019 [corpo] art. 8 n.º 5 (vigor 2019-09-09). Land counts as real estate if qualified as urban property within three years of acquisition. -/
def landCountsAsRealEstate (yearsToUrbanQualification : Option Nat) : Bool :=
  match yearsToUrbanQualification with
  | some y => decide (y ≤ 3)
  | none => false

/-- Source: DL 19/2019 [corpo] art. 8 n.º 8 (vigor 2019-09-09). Co-owned property counts only if a) linked to SIGI units with a written income/charges agreement, or b) co-owned with other SIGI with such an agreement or one on future horizontal property. -/
def coOwnedCounts (linkedToSigiUnits incomeAgreement coOwnersAllSigi horizontalPropertyAgreement : Bool) : Bool :=
  (linkedToSigiUnits && incomeAgreement) ||
  (coOwnersAllSigi && (incomeAgreement || horizontalPropertyAgreement))

/-- Source: DL 19/2019 [corpo] art. 8 n.º 9 (vigor 2019-09-09). Limits of n.ºs 1 and 4 are measured on consolidated accounts for a parent company, else on individual accounts. -/
def measuredBalance (isGroupParent : Bool) (individual consolidated : Balance) : Balance :=
  if isGroupParent then consolidated else individual

/-- Source: DL 19/2019 [corpo] art. 8 n.º 12 (vigor 2019-09-09). An independent valuation of the assets is required at least every seven years. -/
def valuationOnTime (yearsSinceLastValuation : Nat) : Bool := decide (yearsSinceLastValuation ≤ 7)

/-- Either limit of n.º 1 already implies the "maioritariamente" of the opening words (for positive assets). -/
theorem art8_limits_imply_majority (b : Balance) (hpos : b.totalAssets > 0)
    (h : compositionOk b = true) : 2 * b.leasedRealEstate > b.totalAssets ∧ 2 * b.art7Assets > b.totalAssets := by
  unfold compositionOk at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [Cents] at *
  omega

/-! ## Art. 9: listing and free float -/

/-- Source: DL 19/2019 [corpo] art. 9 n.º 1 (vigor 2019-09-09). All shares must be listed/selected within one year of registration of constitution or of the effect of the conversion. -/
def listingOnTime (start listing : Date) : Bool :=
  decide (listing.key ≤ (⟨start.y + 1, start.m, start.d⟩ : Date).key)

/-- First complete calendar year after admission. -/
def firstFullYear (admission : Date) : Nat :=
  if admission.m = 1 ∧ admission.d = 1 then admission.y else admission.y + 1

/-- Source: DL 19/2019 [corpo] art. 9 n.º 2 a), b) (vigor 2019-09-09). Minimum free float held by investors below 2 % of voting rights: 20 % from the end of the 3rd complete calendar year, 25 % from the end of the 5th. -/
def minFreeFloat (admission today : Date) : Rate :=
  let f := firstFullYear admission
  if today.y ≥ f + 5 then 25000 else if today.y ≥ f + 3 then 20000 else 0

/-- Source: DL 19/2019 [corpo] art. 9 n.º 2 (vigor 2019-09-09). Free float test: capital held by holders below 2 % of voting rights, against the applicable minimum. -/
def freeFloatOk (admission today : Date) (smallHoldersCapital totalCapital : Int) : Bool :=
  decide (100000 * smallHoldersCapital ≥ minFreeFloat admission today * totalCapital)

theorem art9_free_float_monotone (adm t1 t2 : Date) (h : t1.y ≤ t2.y) :
    minFreeFloat adm t1 ≤ minFreeFloat adm t2 := by
  unfold minFreeFloat
  dsimp only
  generalize firstFullYear adm = f
  by_cases a1 : t1.y ≥ f + 5 <;> by_cases a2 : t1.y ≥ f + 3 <;>
    by_cases b1 : t2.y ≥ f + 5 <;> by_cases b2 : t2.y ≥ f + 3 <;> simp [a1, a2, b1, b2] <;> omega

/-! ## Art. 10: distribution -/

/-- Source: DL 19/2019 [corpo] art. 10 n.º 1 a), b) (vigor 1900-01-01). Minimum dividend: 90 % of profits from art. 7 n.º 1 b), c) entities' distributions plus 75 % of other distributable profits, paid within nine months of year-end. -/
def distributionOk (dividend profitsFromHoldings otherDistributable : Cents) (monthsAfterClose : Nat) : Bool :=
  decide (100 * dividend ≥ 90 * max profitsFromHoldings 0 + 75 * max otherDistributable 0) &&
  decide (monthsAfterClose ≤ 9)

/-- Source: DL 19/2019 [corpo] art. 10 n.º 2 (vigor 1900-01-01). At least 75 % of the net proceeds of disposals of core assets reinvested within three years. -/
def reinvestmentOk (netProceeds reinvested : Cents) (yearsSinceDisposal : Nat) : Bool :=
  decide (100 * reinvested ≥ 75 * netProceeds) && decide (yearsSinceDisposal ≤ 3)

/-- Source: DL 19/2019 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Legal reserve capped at 20 % of share capital; no other unavailable reserves. -/
def reservesOk (legalReserve shareCapital otherUnavailable : Cents) : Bool :=
  decide (5 * legalReserve ≤ shareCapital) && decide (otherUnavailable = 0)

/-- Distributing all profits always satisfies the amount test. -/
theorem art10_full_distribution_ok (a b : Cents) (m : Nat) (hm : m ≤ 9) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    distributionOk (a + b) a b m = true := by
  unfold distributionOk
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  refine ⟨?_, hm⟩
  rw [Int.max_eq_left ha, Int.max_eq_left hb]
  simp only [Cents] at *
  omega

/-! ## Art. 11: loss of status -/

structure LossFacts where
  coreRequirementsMet : Bool        -- art. 3 a) to c)
  compositionBreachMonths : Nat     -- continuous months breaching art. 8 n.º 1 while n.º 2 applies
  breachYears : List Nat            -- financial years breaching art. 8 n.º 1 (a letter) or n.º 2
  holdingBreached : Bool            -- art. 8 n.º 3
  debtBreached : Bool               -- art. 8 n.º 4
  listingRequestedInTime : Bool     -- art. 9 n.º 1
  freeFloatBreachMonths : Nat       -- art. 9 n.º 2

/-- Some two breached years within a window of five financial years. -/
def twoInFive (ys : List Nat) : Bool :=
  ys.any fun a => ys.any fun b => decide (a < b ∧ b < a + 5)

/-- Two consecutive breached years. -/
def twoConsecutive (ys : List Nat) : Bool :=
  ys.any fun a => ys.any fun b => decide (b = a + 1)

/-- Source: DL 19/2019 [corpo] art. 11 n.º 1 (vigor 2019-09-09). The company loses SIGI status on any of a) to g). -/
def losesStatus (f : LossFacts) : Bool :=
  !f.coreRequirementsMet ||
  decide (f.compositionBreachMonths > 6) ||
  twoConsecutive f.breachYears || twoInFive f.breachYears ||
  f.holdingBreached || f.debtBreached ||
  !f.listingRequestedInTime ||
  decide (f.freeFloatBreachMonths > 6)

theorem art11_c_consecutive_redundant (ys : List Nat) :
    twoConsecutive ys = true → twoInFive ys = true := by
  unfold twoConsecutive twoInFive
  simp only [List.any_eq_true, decide_eq_true_eq]
  rintro ⟨a, ha, b, hb, h⟩
  exact ⟨a, ha, b, hb, by omega⟩

/-- Source: DL 19/2019 [corpo] art. 11 n.º 4 (vigor 2019-09-09). After losing status the company cannot become a SIGI again for three years. -/
def mayRegainStatus (fullYearsSinceLoss : Nat) : Bool := decide (fullYearsSinceLoss ≥ 3)

/-- Source: DL 19/2019 [corpo] art. 11 n.º 3 (vigor 2019-09-09). Status is lost at the moment the fact occurs, not when it is communicated. -/
def statusLostAt (occurrence _communication : Date) : Date := occurrence

/-! ## Art. 11-A: tax regime -/

/-- Source: DL 19/2019 [corpo] art. 11-A n.º 2 (vigor 2019-09-09). The EBF art. 22 n.º 3 exclusion for gains on real-estate rights applies only if held for lease at least three years. -/
def gainExclusionApplies (regimeApplies : Bool) (yearsHeldForLease : Nat) : Bool :=
  regimeApplies && decide (yearsHeldForLease ≥ 3)

/-- Source: DL 19/2019 [corpo] art. 11-A n.º 3 (vigor 2019-09-09). On loss of status, the period from cessation to 31 December of that year is a tax period under the IRC Code. -/
def cessationTaxPeriod (cessation : Date) : Date × Date := (cessation, ⟨cessation.y, 12, 31⟩)

/-- Source: DL 19/2019 [corpo] art. 11-A n.º 4 (vigor 2019-09-09). Income paid or gains realized after cessation are taxed under the IRS/IRC Codes, not the EBF regime. -/
def taxedUnderGeneralRegime (cessation payment : Date) : Bool := decide (cessation.key < payment.key)

/-- The art. 11-A n.º 2 three-year lease holding coincides with the art. 8 n.º 3 holding minimum: a disposal that keeps the SIGI status (n.º 3 met) and was leased throughout also gets the exclusion. -/
theorem art11A_exclusion_matches_holding (y : Nat) (h : holdingOk y = true) :
    gainExclusionApplies true y = true := by
  unfold holdingOk at h; unfold gainExclusionApplies; simpa using h

/-- The deemed tax period never crosses into the next calendar year. -/
theorem art11A_period_within_year (c : Date) (hc : c.valid = true) :
    (cessationTaxPeriod c).1.key ≤ (cessationTaxPeriod c).2.key ∧
    (cessationTaxPeriod c).1.y = (cessationTaxPeriod c).2.y := by
  unfold Date.valid at hc
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
  have h31 : Date.daysInMonth c.y c.m ≤ 31 := by
    unfold Date.daysInMonth
    split <;> (try split) <;> omega
  show c.key ≤ (⟨c.y, 12, 31⟩ : Date).key ∧ c.y = c.y
  simp only [Date.key]
  exact ⟨by omega, trivial⟩

end Law.Acts.DL_19_2019.P007
