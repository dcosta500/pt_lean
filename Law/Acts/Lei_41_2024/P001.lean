import Law.Common

/-!
# Lei n.º 41/2024 (Pillar Two, RIMG) — transitional articles and scope — batch 001

Contexts: `decreto` (arts. 2, 3, 4 of the act) and `anexo` (the RIMG; art. 2 "Âmbito de aplicação").

## Formalized
* decreto art. 2: transitional percentages replacing the 5 % of art. 24 n.º 3 and n.º 4 RIMG (payroll and tangible
  assets), by calendar year in which the fiscal year starts.
* decreto art. 3: UTPR safe harbour (top-up reduced to zero in 2026 if the ultimate parent jurisdiction taxes at a
  nominal rate of at least 20 %).
* decreto art. 4: transitional CbCR safe harbour (n.º 1 a), b), c); n.º 2 c) transition rate; n.º 4 and 5 transparent
  parent; n.º 9 unrealised fair-value losses; n.º 10 exclusions; n.º 11 purchase price accounting; n.º 16 improper
  application; n.º 17 and 19 hybrid arrangements).
* anexo art. 2: scope (EUR 750 million in two of the four previous fiscal years, excluded entities, option, foreign
  entities subject to ICNQ-PT).

## Modelling choices
* Money in cents, rates in milli-percent (`Law.Common`). EUR 10 000 000 = `1_000_000_000` cents.
* The effective tax rate is a quotient; to avoid division, "taxes / profit >= rate" is `taxes * 100000 >= rate * profit`.
* Quantities that depend on other provisions of the RIMG (the substance-based income exclusion of art. 24, the
  adjustments of arts. 16, 33, 34, 35) are inputs.
* Art. 4 n.º 17 and 19: the hybrid arrangements are summarised by the amount of expense and of duplicated tax they
  generate, and by the dates of the events listed in n.º 19. Only events strictly after 2022-12-15 count.
* Art. 4 n.º 2 d), 3, 7, 8, 12, 13, 14, 15, 18, 20, 21 define terms or fix how the figures are obtained from the
  accounts (which statements, allocation to permanent establishments, joint ventures, investment entities). They add no
  decidable condition beyond the inputs above; they are left out of the Lean model, except that n.º 13 is the reason the
  adjustments are limited to the ones the article lists.

## Readings
* Art. 4 n.º 1 b): the simplified effective rate is a quotient, so b) needs a positive profit; with a loss or zero profit
  only a) or c) can apply (`condB_false_of_nonpos`).
* Art. 4 n.º 9: "excluída" the loss above EUR 50 000 000 means that the excess is added back to the profit; it is applied
  to every use of the profit.
* Art. 4 n.º 5: the reduction for qualified persons applies when the parent is a transparent entity or has deductible
  dividends and the safe harbour is being applied to the parent's jurisdiction.
* Art. 4 n.º 11 b): the goodwill impairment is added to the profit for c) always, and for b) only when the deferred tax
  was not reversed or recognised; it matters only when there are purchase price accounting adjustments.
* Art. 4 n.º 16: "esse exercício fiscal e qualquer um dos subsequentes" is read as every fiscal year starting on or
  after the start of the first year of improper application.
* Anexo art. 2 n.º 1: the revenue figure already includes the entities of n.º 3.

## Findings
None.
-/

namespace Law.Acts.Lei_41_2024.P001

open Law

/-! ## Decreto art. 2 -/

/-- Source: Lei 41/2024 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Percentage replacing the 5 % of art. 24 n.º 3 RIMG
(payroll) for fiscal years starting in calendar year `y`; other years keep 5 %. -/
def payrollRate (y : Nat) : Rate :=
  match y with
  | 2024 => 9800
  | 2025 => 9600
  | 2026 => 9400
  | 2027 => 9200
  | 2028 => 9000
  | 2029 => 8200
  | 2030 => 7400
  | 2031 => 6600
  | 2032 => 5800
  | _ => 5000

/-- Source: Lei 41/2024 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Percentage replacing the 5 % of art. 24 n.º 4 RIMG
(tangible assets) for fiscal years starting in calendar year `y`; other years keep 5 %. -/
def tangibleRate (y : Nat) : Rate :=
  match y with
  | 2024 => 7800
  | 2025 => 7600
  | 2026 => 7400
  | 2027 => 7200
  | 2028 => 7000
  | 2029 => 6600
  | 2030 => 6200
  | 2031 => 5800
  | 2032 => 5400
  | _ => 5000

/-- The transitional percentages never fall below the permanent 5 %. -/
theorem payrollRate_ge_base (y : Nat) : 5000 ≤ payrollRate y := by
  unfold payrollRate; split <;> first | decide | omega

theorem tangibleRate_ge_base (y : Nat) : 5000 ≤ tangibleRate y := by
  unfold tangibleRate; split <;> first | decide | omega

/-- In every year the payroll percentage is at least the tangible-asset percentage. -/
theorem tangibleRate_le_payrollRate (y : Nat) : tangibleRate y ≤ payrollRate y := by
  unfold tangibleRate payrollRate
  split <;> first | decide | omega | (split <;> first | decide | omega)

/-- The phase-down is monotone from 2024 to 2032 for both percentages. -/
theorem rates_nonincreasing (y : Nat) (h1 : 2024 ≤ y) (h2 : y < 2032) :
    payrollRate (y + 1) ≤ payrollRate y ∧ tangibleRate (y + 1) ≤ tangibleRate y := by
  have : y = 2024 ∨ y = 2025 ∨ y = 2026 ∨ y = 2027 ∨ y = 2028 ∨ y = 2029 ∨ y = 2030 ∨ y = 2031 := by omega
  rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide

/-! ## Decreto art. 3 -/

/-- Source: Lei 41/2024 [decreto] art. 3 (vigor 1900-01-01). UTPR top-up for the ultimate parent's jurisdiction: zero
when the fiscal year (at most 12 months, starting on or before 2026-01-01 and ending on or before 2026-12-31) is one in
which that jurisdiction taxes at a nominal rate of at least 20 %; otherwise the amount unchanged. `months` is the length
of the fiscal year; `nominalRate` is in milli-percent. -/
def utprTopUp (forParentJurisdiction : Bool) (start fin : Date) (months : Nat) (nominalRate : Rate)
    (amount : Cents) : Cents :=
  if forParentJurisdiction && decide (months ≤ 12) && decide (start ≤ ⟨2026, 1, 1⟩) &&
      decide (fin ≤ ⟨2026, 12, 31⟩) && decide (20000 ≤ nominalRate) then 0 else amount

/-- The safe harbour only ever zeroes the amount or leaves it alone. -/
theorem utprTopUp_zero_or_same (f : Bool) (s e : Date) (m : Nat) (r : Rate) (a : Cents) :
    utprTopUp f s e m r a = 0 ∨ utprTopUp f s e m r a = a := by
  unfold utprTopUp; split <;> simp

/-- Cliff at the 20 % threshold: 19,999 % does not qualify, 20 % does. -/
theorem utprTopUp_cliff (a : Cents) :
    utprTopUp true ⟨2026, 1, 1⟩ ⟨2026, 12, 31⟩ 12 19999 a = a ∧
    utprTopUp true ⟨2026, 1, 1⟩ ⟨2026, 12, 31⟩ 12 20000 a = 0 := by
  have h1 : (⟨2026, 1, 1⟩ : Date) ≤ ⟨2026, 1, 1⟩ := by decide
  have h2 : (⟨2026, 12, 31⟩ : Date) ≤ ⟨2026, 12, 31⟩ := by decide
  constructor <;> simp [utprTopUp, h1, h2]

/-- A fiscal year starting after 1 January 2026 gets no relief, whatever the rate. -/
theorem utprTopUp_late_start (e : Date) (m : Nat) (r : Rate) (a : Cents) (s : Date)
    (h : (⟨2026, 1, 1⟩ : Date) < s) : utprTopUp true s e m r a = a := by
  unfold utprTopUp
  have : ¬ s ≤ (⟨2026, 1, 1⟩ : Date) := by
    intro hs
    have h1 : (⟨2026, 1, 1⟩ : Date).key < s.key := h
    have h2 : s.key ≤ (⟨2026, 1, 1⟩ : Date).key := hs
    omega
  simp [this]

/-! ## Decreto art. 4 -/

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 2 c) (vigor 1900-01-01). Transition rate (milli-percent) by calendar year
in which the fiscal year starts: 15 % in 2023 and 2024, 16 % in 2025, 17 % in 2026; no rate otherwise. -/
def transitionRate (y : Nat) : Option Rate :=
  match y with
  | 2023 => some 15000
  | 2024 => some 15000
  | 2025 => some 16000
  | 2026 => some 17000
  | _ => none

/-- Source: Lei 41/2024 [decreto] art. 4 n.ºs 17 and 19 (vigor 1900-01-01). Facts on hybrid
arrangements. -/
structure HybridFacts where
  /-- expense or loss from a hybrid arrangement (n.º 17 a)) and duplicated tax from one (n.º 17 b)) -/
  hybridExpense : Cents
  hybridDuplicatedTax : Cents
  /-- dates of the events of n.º 19 a) to d) -/
  hybridEventDates : List Date
  /-- all entities booking the hybrid expense are in this jurisdiction and use the safe harbour (n.º 17 a) exception) -/
  hybridSameJurisdictionAndSafeHarbour : Bool

/-- Everything the safe harbour looks at for one jurisdiction and one fiscal year. -/
structure Jurisdiction extends HybridFacts where
  fyStart : Date
  fyEnd : Date
  /-- total revenue in the jurisdiction as declared in the CbCR (cents) -/
  revenue : Cents
  /-- profit before income tax in the jurisdiction as declared in the CbCR (cents) -/
  pbt : Cents
  /-- income tax expense of the jurisdiction in the qualified financial statements -/
  taxExpense : Cents
  /-- part of it that is not a covered tax (art. 16 n.º 2 RIMG) -/
  nonCoveredTax : Cents
  /-- part of it that relates to an uncertain tax position -/
  uncertainTax : Cents
  /-- net unrealised fair-value loss on ownership interests other than portfolio holdings (positive = loss) -/
  netUnrealisedFvLoss : Cents
  /-- purchase price accounting adjustments present (n.º 11) -/
  ppaCase : Bool
  /-- n.º 11 a) is met: no CbCR was filed for a year after 2022 based on accounts without those adjustments -/
  noCbcrWithoutPpa : Bool
  /-- goodwill impairment (after 2021-11-30 transactions) that reduced the entity's result -/
  goodwillImpairment : Cents
  /-- deferred tax liability not reversed / asset not recognised or increased because of that impairment -/
  deferredTaxNotAdjusted : Bool
  /-- substance-based income exclusion computed under art. 24 RIMG for the resident constituent entities -/
  sbie : Cents
  isParentJurisdiction : Bool
  parentTransparent : Bool
  parentDeductibleDividends : Bool
  allOwnershipByQualifiedPersons : Bool
  /-- profit and tax attributable or distributed to interests held by qualified persons (n.º 5) -/
  qualifiedPersonPbt : Cents
  qualifiedPersonTax : Cents
  /-- n.º 10 b), c), d) -/
  multiParentNoSingleCbcr : Bool
  distributionTaxOption : Bool
  previouslyNotApplied : Bool
  noEntityInJurisdictionThen : Bool
  /-- starts of the fiscal years in which the safe harbour was applied improperly (n.º 16) -/
  improperStarts : List Date

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The fiscal year starts on or before 2026-12-31 and
does not end after 2028-06-30. -/
def inWindow (j : Jurisdiction) : Bool :=
  decide (j.fyStart ≤ ⟨2026, 12, 31⟩) && !decide ((⟨2028, 6, 30⟩ : Date) < j.fyEnd)

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 19 (vigor 1900-01-01). An entity takes part in a hybrid arrangement "entered
into after 15 December 2022" when any of the events a) to d) happens after that date. -/
def hybridAfterCutoff (events : List Date) : Bool :=
  events.any fun d => decide ((⟨2022, 12, 15⟩ : Date) < d)

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 9 (vigor 1900-01-01). The net unrealised fair-value loss above EUR 50 000 000
is excluded from the profit (added back); 50 000 000 EUR = 5 000 000 000 cents. -/
def fvLossExcess (loss : Cents) : Cents := if loss > 5000000000 then loss - 5000000000 else 0

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 5 (vigor 1900-01-01). The reduction for qualified persons applies to the
parent's own jurisdiction when the parent is transparent or has deductible dividends. -/
def qualifiedReduction (j : Jurisdiction) : Bool :=
  j.isParentJurisdiction && (j.parentTransparent || j.parentDeductibleDividends)

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 5, 9, 17 a) (vigor 1900-01-01). Profit before tax after the adjustments the
article provides for, common to a), b) and c). -/
def pbtAdjusted (j : Jurisdiction) : Cents :=
  j.pbt + fvLossExcess j.netUnrealisedFvLoss
    + (if hybridAfterCutoff j.hybridEventDates && !j.hybridSameJurisdictionAndSafeHarbour then j.hybridExpense else 0)
    - (if qualifiedReduction j then j.qualifiedPersonPbt else 0)

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 11 b) (vigor 1900-01-01). Profit for c), with the goodwill impairment added
back when there are purchase price accounting adjustments. -/
def pbtForC (j : Jurisdiction) : Cents :=
  pbtAdjusted j + (if j.ppaCase then j.goodwillImpairment else 0)

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 11 b) (vigor 1900-01-01). Profit for b): the impairment is added back only
when the deferred tax was not adjusted. -/
def pbtForB (j : Jurisdiction) : Cents :=
  pbtAdjusted j + (if j.ppaCase && j.deferredTaxNotAdjusted then j.goodwillImpairment else 0)

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 2 a), 5, 17 b) (vigor 1900-01-01). Simplified covered taxes: tax expense
less non-covered taxes and uncertain-position taxes, less duplicated hybrid taxes and the part of tax attributed to
qualified persons. -/
def simplifiedCoveredTaxes (j : Jurisdiction) : Cents :=
  j.taxExpense - j.nonCoveredTax - j.uncertainTax
    - (if hybridAfterCutoff j.hybridEventDates then j.hybridDuplicatedTax else 0)
    - (if qualifiedReduction j then j.qualifiedPersonTax else 0)

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 1 a) (vigor 1900-01-01). Revenue below EUR 10 000 000 and profit below
EUR 1 000 000 (strictly). -/
def condAAmounts (revenue pbt : Cents) : Bool :=
  decide (revenue < 1000000000) && decide (pbt < 100000000)

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 1 a) (vigor 1900-01-01). Condition a) for a jurisdiction. -/
def condA (j : Jurisdiction) : Bool := condAAmounts j.revenue (pbtAdjusted j)

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 1 b), 2 b) (vigor 1900-01-01). Simplified effective rate at least the
transition rate; needs a positive profit and a transition rate for the year. -/
def condB (j : Jurisdiction) : Bool :=
  match transitionRate j.fyStart.y with
  | none => false
  | some r => decide (0 < pbtForB j) && decide (r * pbtForB j ≤ simplifiedCoveredTaxes j * 100000)

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 1 c) (vigor 1900-01-01). Profit at most the substance-based income
exclusion. -/
def condC (j : Jurisdiction) : Bool := decide (pbtForC j ≤ j.sbie)

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 4 (vigor 1900-01-01). The safe harbour does not apply to the parent's
jurisdiction when the parent is transparent, unless all ownership is held by qualified persons. -/
def transparentParentExcluded (j : Jurisdiction) : Bool :=
  j.isParentJurisdiction && j.parentTransparent && !j.allOwnershipByQualifiedPersons

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 10 b), c), d) (vigor 1900-01-01). Jurisdiction-level exclusions. -/
def jurisdictionExcluded (j : Jurisdiction) : Bool :=
  j.multiParentNoSingleCbcr || j.distributionTaxOption || (j.previouslyNotApplied && !j.noEntityInJurisdictionThen)

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 10 a) (vigor 1900-01-01). Stateless constituent entities are outside the
safe harbour. -/
def entityEligible (stateless : Bool) : Bool := !stateless

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 16 (vigor 1900-01-01). The safe harbour is lost for the year of improper
application and every later year. -/
def blockedByImproperUse (j : Jurisdiction) : Bool :=
  j.improperStarts.any fun s => decide (s ≤ j.fyStart)

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 11 a) (vigor 1900-01-01). With purchase price accounting adjustments the
qualified financial statements are accepted only if n.º 11 a) is met. -/
def qfsAccepted (j : Jurisdiction) : Bool := !j.ppaCase || j.noCbcrWithoutPpa

/-- Source: Lei 41/2024 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The supplementary tax of the jurisdiction for the year
is zero: the year is inside the window, none of the exclusions or the n.º 16 block applies, and one of a), b), c)
holds. -/
def topUpIsZero (j : Jurisdiction) : Bool :=
  inWindow j && !blockedByImproperUse j && !jurisdictionExcluded j && !transparentParentExcluded j && qfsAccepted j &&
    (condA j || condB j || condC j)

/-- Once the safe harbour has been applied improperly, no later year (same record) can use it. -/
theorem blocked_mono (j j' : Jurisdiction) (h : blockedByImproperUse j = true)
    (hs : j.improperStarts = j'.improperStarts) (hd : j.fyStart ≤ j'.fyStart) :
    blockedByImproperUse j' = true := by
  unfold blockedByImproperUse at *
  rw [← hs]
  simp only [List.any_eq_true, decide_eq_true_eq] at *
  obtain ⟨s, hs', hle⟩ := h
  exact ⟨s, hs', Nat.le_trans hle hd⟩

theorem blocked_no_safe_harbour (j : Jurisdiction) (h : blockedByImproperUse j = true) :
    topUpIsZero j = false := by
  simp [topUpIsZero, h]

/-- A transparent ultimate parent's own jurisdiction gets no relief unless all owners are qualified persons. -/
theorem transparent_parent_no_relief (j : Jurisdiction) (h1 : j.isParentJurisdiction = true)
    (h2 : j.parentTransparent = true) (h3 : j.allOwnershipByQualifiedPersons = false) :
    topUpIsZero j = false := by
  simp [topUpIsZero, transparentParentExcluded, h1, h2, h3]

/-- Condition b) is never met with a zero or negative profit: the effective rate is a quotient. -/
theorem condB_false_of_nonpos (j : Jurisdiction) (h : pbtForB j ≤ 0) : condB j = false := by
  unfold condB
  split
  · rfl
  · have : ¬ (0 < pbtForB j) := Int.not_lt.mpr h
    simp [this]

/-- A loss-making jurisdiction (after the adjustments) with a non-negative exclusion always meets c). -/
theorem condC_of_loss (j : Jurisdiction) (h : pbtForC j ≤ 0) (hs : 0 ≤ j.sbie) : condC j = true := by
  unfold condC; simp; exact Int.le_trans h hs

/-- Years that start before 2023 or after 2026 have no transition rate, so b) is unavailable for them although the
window of n.º 1 does not set a lower bound on the start. -/
theorem condB_needs_rate (j : Jurisdiction) (h : j.fyStart.y < 2023 ∨ 2026 < j.fyStart.y) : condB j = false := by
  have hr : transitionRate j.fyStart.y = none := by
    unfold transitionRate
    split <;> first | rfl | omega
  unfold condB
  rw [hr]

/-- Condition a) is strict on both amounts: revenue of exactly EUR 10 000 000 fails it. -/
theorem condAAmounts_strict : condAAmounts 1000000000 0 = false ∧ condAAmounts 999999999 99999999 = true := by
  decide

/-! ## Anexo art. 2 -/

/-- Source: Lei 41/2024 [anexo] art. 2 n.º 1, 2 (vigor 1900-01-01). The annual revenue of a past fiscal year reaches the
EUR 750 000 000 threshold, adjusted in proportion to the length of the year in months
(`revenue / months >= 750 M / 12`, without division). -/
def reachesThreshold (revenue : Cents) (months : Nat) : Bool :=
  decide (75000000000 * (months : Int) ≤ revenue * 12)

/-- Source: Lei 41/2024 [anexo] art. 2 n.º 1 (vigor 1900-01-01). The group qualifies when the threshold is reached in
at least two of the four immediately preceding fiscal years; each year is (consolidated revenue including the excluded
entities, length in months). -/
def groupReachesThreshold (previousYears : List (Cents × Nat)) : Bool :=
  decide (2 ≤ (previousYears.filter fun p => reachesThreshold p.1 p.2).length)

/-- The kinds of entity of n.º 3 a), and the ownership tests of b) and c). -/
structure EntityFacts where
  /-- n.º 3 a): public entity, international organisation, non-profit, pension fund, investment fund or real estate
  investment vehicle that is an ultimate parent -/
  typeA : Bool
  /-- share of value held by type a) and excluded entities, in milli-percent -/
  ownedByExcludedShare : Rate
  pensionServicesEntity : Bool
  /-- b) i): operates (almost) only to hold assets or invest funds for them -/
  holdsAssetsForOwners : Bool
  /-- b) ii): carries out only activities ancillary to theirs -/
  onlyAncillaryActivities : Bool
  /-- c): almost all income is dividends or equity gains excluded under art. 12 n.º 1 b), c) -/
  almostAllIncomeExcludedEquity : Bool

/-- Source: Lei 41/2024 [anexo] art. 2 n.º 3, 4 (vigor 1900-01-01). Excluded entity. `electNotExcluded` is the option of
n.º 4 (art. 40 n.º 1), which removes only the entities of b) and c), never those of a). -/
def isExcludedEntity (e : EntityFacts) (electNotExcluded : Bool) : Bool :=
  e.typeA ||
  (!electNotExcluded && !e.pensionServicesEntity &&
    ((decide (95000 ≤ e.ownedByExcludedShare) && (e.holdsAssetsForOwners || e.onlyAncillaryActivities)) ||
     (decide (85000 ≤ e.ownedByExcludedShare) && e.almostAllIncomeExcludedEquity)))

/-- Source: Lei 41/2024 [anexo] art. 2 n.º 1, 3, 5 (vigor 1900-01-01). The regime applies to a constituent entity located
in Portugal, or abroad but subject to ICNQ-PT under art. 7 n.º 2, of a group reaching the threshold, unless excluded. -/
def regimeApplies (previousYears : List (Cents × Nat)) (e : EntityFacts) (electNotExcluded : Bool)
    (locatedInPortugal subjectToIcnqPt : Bool) : Bool :=
  (locatedInPortugal || subjectToIcnqPt) && groupReachesThreshold previousYears && !isExcludedEntity e electNotExcluded

/-- The option of n.º 4 can only make fewer entities excluded; type a) entities stay excluded. -/
theorem election_only_shrinks_exclusion (e : EntityFacts) :
    isExcludedEntity e true = true → e.typeA = true := by
  unfold isExcludedEntity; simp

theorem typeA_always_excluded (e : EntityFacts) (h : e.typeA = true) (b : Bool) :
    isExcludedEntity e b = true := by
  simp [isExcludedEntity, h]

/-- Twelve-month years use the plain threshold; the adjustment is exact at the boundary. -/
theorem threshold_twelve_months :
    reachesThreshold 75000000000 12 = true ∧ reachesThreshold 74999999999 12 = false := by decide

/-- A short year (6 months) reaches the threshold with half the revenue. -/
theorem threshold_six_months :
    reachesThreshold 37500000000 6 = true ∧ reachesThreshold 37499999999 6 = false := by decide

end Law.Acts.Lei_41_2024.P001
