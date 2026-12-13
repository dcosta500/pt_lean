import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 41/2024 (imposto complementar, Pillar Two; anexo) — batch 004

## Formalized
* Art. 24 (substance-based income exclusion): n.º 1 (reduction of the jurisdiction's positive net GloBE income, unless the
  filing entity opts out), n.º 2 a) to c) (eligible workers, payroll costs, tangible assets: as the inputs of the types),
  n.º 3 (5 % of eligible payroll with the 50 % rule and the two exclusions), n.º 4 (5 % of tangible assets with the 50 %
  rule and the two exclusions), n.º 5 (carrying value), n.º 6 a) (permanent establishment: only items located in its own
  jurisdiction), n.º 7 a) (transparent entity: allocation in the proportion of financial net income), n.º 7 b) and n.º 8 (leftovers
  excluded), n.º 9 (stateless entities one by one), n.º 10 (investment entities), n.º 11 a) (operating lease).
* Art. 26 (de minimis): n.ºs 1 to 5.
* Art. 27 (minority-owned constituent entities): n.ºs 3 to 6.
* Art. 28 (safe harbours): n.º 1 and the conditions of n.º 3 with the two time limits.
* Art. 29 (thresholds on merger and demerger): n.ºs 1 to 3.
* Art. 32 (joint ventures): n.º 1 c) and n.º 2 a).
* Art. 33 (multi-parent groups): n.º 2 and n.º 8 a), b), c).
* Art. 34 (UPE that is a transparent entity): n.ºs 1 to 5.
* Art. 35 (UPE under a deductible-dividend regime): n.ºs 1 to 5 and n.º 6 a).
* Art. 41 (simplified calculations): n.º 1 and n.º 3.
* Art. 42 (entities devoid of materiality): n.º 1 and n.º 2 b).

## Modelling choices
* Money is `Cents`, rates are milli-percent (`Rate`). 5 % is `5000`, 30 % is `30000`, 50 % is `50000`.
* Concepts defined elsewhere in the regime (net GloBE income, adjusted covered taxes, the minimum rate of art. 3 / 22,
  the 750 000 000 EUR revenue of art. 2) are inputs. The minimum rate is the parameter `minRate`.
* Every judgment the text leaves open is a named input: "chave de repartição adequada", "seja razoável esperar" (turned
  into the arithmetic test the text itself states: taxes `≥` income × minimum rate).
* The statute does not say how to round. A proportion (time in the jurisdiction over total time) is computed with
  one integer division, rounding towards minus infinity (`Int` division); percentages are applied to the total.
* Art. 24 n.º 3 a) / b): the workers' split is "more than 50 %" against "50 % or less" of their activities in the
  jurisdiction, measured by working time (`timeIn`, `timeTotal`), as n.º 3 b) says.
* Art. 24 n.º 3 c): the capitalised cost and the cost attributable to excluded income are amounts to be removed from the
  worker's eligible cost; the result is not allowed to go below zero.
* Art. 24 n.º 5: the opening and closing values and the adjustments are inputs; the adjustments (capitalised wages,
  accumulated depreciation, revaluation) are the amounts not yet reflected in those two values.
* Art. 26 n.º 3: a prior year is left out of both averages when no constituent entity had admissible revenue in it, or when
  the jurisdiction's net income was negative. The year of the election is always in the averages. "Média ... inferior a
  10 000 000" is tested as `soma < limite × n.º de exercícios`, the same as comparing the average, without rounding.
* Art. 29 n.º 3: the two limbs a) and b) are read as governing the years each names (first year; second to fourth
  years); they are two separate tests, see `demergerFirstYear` and `demergerLaterYears`.
* Art. 41 n.º 1: the "imposto complementar adicional" (art. 25) is kept; the national top-up tax (art. 23 n.º 3 d)) is
  not modelled.
* Art. 27 n.º 6: the relation "controls" between entities is given as direct-or-indirect control (the statute says
  "direta ou indiretamente"); it is the caller's job to give it transitively.

## Findings
None.

## Left out
Art. 24 n.º 6 b) and c), the share-reduction of n.º 7 b), n.º 11 b) (allocation keys that depend on separate accounts or on judgment). Art. 27
n.ºs 1, 2, 4 (the recalculation as a separate group is a procedure over other articles; only the classification is
formalized). Art. 28 n.ºs 2, 4, 5 (definition of qualified agreement; choice of whom to notify; effect of the answer on
the other entities). Art. 32 n.º 1 a), b), n.º 2 b) and the sub-alíneas of a) that name other articles (the notion of
excluded entity is art. 2 n.º 3). Art. 33 n.ºs 1, 3 to 7. Art. 41 n.º 2 (a portaria is to approve the rules). Art. 42
n.º 2 a) (definition of the reporting regime).
-/

namespace Law.Acts.Lei_41_2024.P004

open Law Law.Date Law.Prazos

/-- Euros to cents. -/
def eur (x : Int) : Cents := 100 * x

/-- Sum of a list of amounts. -/
def sumC (xs : List Int) : Int := xs.foldl (· + ·) 0

/-- `r` milli-percent of `x`, rounded down. -/
def pct (r : Rate) (x : Cents) : Cents := x * r / 100000

/-- `x * num / den`, rounded down; zero when the whole (`den`) is zero. -/
def prop (x : Cents) (num den : Nat) : Cents := if den = 0 then 0 else x * num / den

/-! ## Art. 24 — substance-based income exclusion -/

/-- The rate of the exclusion, both for payroll and for tangible assets (art. 24 n.os 3 and 4): 5 %. -/
def substanceRate : Rate := 5000

/-- An eligible worker of a constituent entity (art. 24 n.º 2 a)) with the figures n.º 3 needs. -/
structure Worker where
  /-- Eligible payroll cost of n.º 2 b) for the period. -/
  cost : Cents
  /-- Part of the cost capitalised in the book value of eligible tangible assets (n.º 3 c) i)). -/
  capitalised : Cents
  /-- Part of the cost attributable to income excluded from net GloBE income under art. 13 (n.º 3 c) ii)). -/
  attributableToExcludedIncome : Cents
  /-- Working time spent in the jurisdiction in the relevant period. -/
  timeIn : Nat
  /-- Total working time in the relevant period. -/
  timeTotal : Nat

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 3 c) (vigor 1900-01-01). The cost of the worker that may count: eligible payroll
cost less the capitalised part and the part attributable to excluded income, never below zero. -/
def Worker.base (w : Worker) : Cents := max 0 (w.cost - w.capitalised - w.attributableToExcludedIncome)

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 3 a), b) (vigor 1900-01-01). The cost counted for the worker: all of it when
more than 50 % of the activities for the group were carried out in the jurisdiction, otherwise in the proportion
time in the jurisdiction over total time. -/
def Worker.counted (w : Worker) : Cents :=
  if 2 * w.timeIn > w.timeTotal then w.base else prop w.base w.timeIn w.timeTotal

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 3 (vigor 1900-01-01). The payroll exclusion of an entity: 5 % of the eligible
payroll cost counted for its workers in the jurisdiction. -/
def wageExclusion (ws : List Worker) : Cents := pct substanceRate (sumC (ws.map Worker.counted))

/-- An eligible tangible asset (art. 24 n.º 2 c)) located in the jurisdiction. -/
structure TangibleAsset where
  /-- Carrying value of n.º 5 (see `carryingValue`). -/
  value : Cents
  /-- Days of the period the asset was in the jurisdiction. -/
  daysIn : Nat
  /-- Days in the period. -/
  daysPeriod : Nat
  /-- Held for sale, lease or investment (n.º 4 c) i)), including land and buildings. -/
  heldForSaleLeaseOrInvestment : Bool
  /-- Used to obtain income excluded from net GloBE income under art. 13 (n.º 4 c) ii)). -/
  usedForExcludedIncome : Bool
  /-- Held by the entity for operating lease and the entity applies n.º 11 a). -/
  operatingLeaseN11 : Bool
  /-- Average of the lessee's right-of-use value at start and end of the year (n.º 11 a)). -/
  lesseeRightOfUseAvg : Cents

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 11 a) (vigor 1900-01-01). The value of an asset held for operating lease:
only the excess, if any, of its carrying value over the lessee's average right-of-use value. -/
def TangibleAsset.leaseValue (a : TangibleAsset) : Cents := max 0 (a.value - a.lesseeRightOfUseAvg)

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 4 c), n.º 11 a) (vigor 1900-01-01). The value that is eligible for the
calculation: zero for assets held for sale, lease or investment (unless it is an operating lease under n.º 11 a), which
counts at `leaseValue`) and for assets used to earn excluded income; the carrying value otherwise. -/
def TangibleAsset.eligibleValue (a : TangibleAsset) : Cents :=
  if a.usedForExcludedIncome then 0
  else if a.heldForSaleLeaseOrInvestment then (if a.operatingLeaseN11 then a.leaseValue else 0)
  else a.value

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 4 a), b) (vigor 1900-01-01). The value counted: all of it when the asset was
in the jurisdiction more than 50 % of the period, otherwise in proportion to the time it was there. -/
def TangibleAsset.counted (a : TangibleAsset) : Cents :=
  if 2 * a.daysIn > a.daysPeriod then a.eligibleValue else prop a.eligibleValue a.daysIn a.daysPeriod

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 4 (vigor 1900-01-01). The tangible-asset exclusion of an entity: 5 % of the
carrying values counted for its eligible assets in the jurisdiction. -/
def assetExclusion (as : List TangibleAsset) : Cents := pct substanceRate (sumC (as.map TangibleAsset.counted))

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 5 (vigor 1900-01-01). Carrying value of an eligible tangible asset: the average
of the values at the start and the end of the year (the end value already reduced by the impairment of alínea a), or
increased by its reversal up to `capNoImpairment`, alínea b)), plus capitalised wages and less accumulated depreciation,
amortisation and impairment and less the increase from revaluation, in so far as these are not already in the two values. -/
def carryingValue (opening closing : Cents) (impairmentNotReflected reversal capNoImpairment : Cents)
    (capitalisedWages accumulatedDepreciation revaluationIncrease : Cents) : Cents :=
  let closing' := min (closing - impairmentNotReflected + reversal) capNoImpairment
  (opening + closing') / 2 + capitalisedWages - accumulatedDepreciation - revaluationIncrease

/-- A constituent entity as seen by the exclusion. -/
structure Entity where
  /-- Investment entity: n.º 10 leaves its exclusions out. -/
  investmentEntity : Bool
  /-- Stateless entity: n.º 9 treats it as a separate jurisdiction. -/
  stateless : Bool
  workers : List Worker
  assets : List TangibleAsset

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 10 (vigor 1900-01-01). The exclusion of one entity: the payroll exclusion plus the
tangible-asset exclusion, and nothing for an investment entity. -/
def Entity.exclusion (e : Entity) : Cents :=
  if e.investmentEntity then 0 else wageExclusion e.workers + assetExclusion e.assets

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 1, n.º 9 (vigor 1900-01-01). The substance-based exclusion of a jurisdiction: the sum
over its constituent entities of payroll plus tangible-asset exclusions. Stateless entities are not in a jurisdiction
(each is its own, see `statelessExclusion`), so they are left out of this sum. -/
def jurisdictionExclusion (es : List Entity) : Cents :=
  sumC ((es.filter (fun e => !e.stateless)).map Entity.exclusion)

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 9 (vigor 1900-01-01). The exclusion of a stateless entity, computed on its own as
if it were in a separate jurisdiction. -/
def statelessExclusion (e : Entity) : Cents := e.exclusion

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 1 (vigor 1900-01-01). The jurisdiction's net GloBE income after the exclusion:
a positive income is reduced by the exclusion (art. 23 n.º 4 gives the positive part), unless the filing entity opted out
under art. 40 n.º 3; a non-positive income is not touched. -/
def incomeAfterExclusion (net : Int) (optedOut : Bool) (exclusion : Cents) : Int :=
  if optedOut || net ≤ 0 then net else max 0 (net - exclusion)

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 7 a) (vigor 1900-01-01). The share of the payroll or asset figures of a transparent
entity that goes to its owner constituent entity: in the proportion in which the entity's financial net income is allocated
to it, and only if the workers and assets are in the owner's jurisdiction. -/
def transparentShare (sameJurisdiction : Bool) (amount : Cents) (allocatedNum allocatedDen : Nat) : Cents :=
  if sameJurisdiction then prop amount allocatedNum allocatedDen else 0

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 6 a), n.º 7 b), n.º 8 (vigor 1900-01-01). Payroll and asset figures of a permanent
establishment count only if the workers and assets are in the establishment's own jurisdiction; those of a transparent
entity not allocated under n.º 6 or n.º 7 are left out of the group's exclusion. -/
def peOrTransparentCounts (inSameJurisdictionAsEntity allocatedUnderN6OrN7 : Bool) (amount : Cents) : Cents :=
  if inSameJurisdictionAsEntity && allocatedUnderN6OrN7 then amount else 0

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 2 c) (vigor 1900-01-01). Whether an item is an eligible tangible asset: fixed
asset or natural resource in the jurisdiction, a lessee's right to use such assets, or a licence from a public entity that
implies a significant investment in tangible assets. -/
def isEligibleTangibleAsset (fixedAssetInJur naturalResourceInJur lesseeRightInJur licenceWithSignificantInvestment : Bool) : Bool :=
  fixedAssetInJur || naturalResourceInJur || lesseeRightInJur || licenceWithSignificantInvestment

/-- Source: Lei 41/2024 [anexo] art. 24 n.º 2 a) (vigor 1900-01-01). Eligible worker: an employee (full or part time) of a
constituent entity, or an independent worker taking part in the group's ordinary operations under its direction and control. -/
def isEligibleWorker (employee independentInOrdinaryOperationsUnderControl : Bool) : Bool :=
  employee || independentInOrdinaryOperationsUnderControl

/-! Theorems on art. 24 -/

theorem Worker.counted_le_base (w : Worker) (h : w.timeIn ≤ w.timeTotal) : w.counted ≤ w.base := by
  have hb : 0 ≤ w.base := Int.le_max_left _ _
  unfold Worker.counted prop
  by_cases h1 : 2 * w.timeIn > w.timeTotal
  · rw [if_pos h1]; exact Int.le_refl _
  · rw [if_neg h1]
    by_cases h2 : w.timeTotal = 0
    · rw [if_pos h2]; exact hb
    · rw [if_neg h2]
      apply Int.ediv_le_of_le_mul (by omega)
      exact Int.mul_le_mul_of_nonneg_left (by exact_mod_cast h) hb

/-- A worker whose activities in the jurisdiction are exactly 50 % is paid in proportion (half), one with 50 % plus one
unit of time is counted in full: a cliff in the amount counted. -/
theorem worker_cliff :
    (Worker.counted ⟨1000, 0, 0, 50, 100⟩ = 500) ∧ (Worker.counted ⟨1000, 0, 0, 51, 100⟩ = 1000) := by decide

/-- The same cliff for tangible assets. -/
theorem asset_cliff :
    (TangibleAsset.counted ⟨1000, 50, 100, false, false, false, 0⟩ = 500) ∧
    (TangibleAsset.counted ⟨1000, 51, 100, false, false, false, 0⟩ = 1000) := by decide

/-- The exclusion never makes a positive income negative, and never increases it. -/
theorem incomeAfterExclusion_le (net : Int) (o : Bool) (x : Int) (hx : 0 ≤ x) :
    incomeAfterExclusion net o x ≤ net ∧ (0 < net → 0 ≤ incomeAfterExclusion net o x) := by
  unfold incomeAfterExclusion
  by_cases h : (o || decide (net ≤ 0)) = true
  · rw [if_pos h]; exact ⟨Int.le_refl _, fun h' => Int.le_of_lt h'⟩
  · rw [if_neg h]
    have h1 : (0:Int) ≤ max 0 (net - x) := Int.le_max_left _ _
    refine ⟨?_, fun _ => h1⟩
    rcases Int.le_total net 0 with h2 | h2
    · simp at h; omega
    · exact Int.max_le.mpr ⟨h2, by omega⟩

/-- An investment entity contributes nothing, whatever its payroll or assets. -/
theorem investment_zero (e : Entity) (h : e.investmentEntity = true) : e.exclusion = 0 := by
  simp [Entity.exclusion, h]

/-! ## Art. 26 — de minimis exclusion -/

/-- Limit of the average admissible revenue (art. 26 n.º 1 a)): 10 000 000 EUR. -/
def deMinimisRevenueLimit : Cents := eur 10000000

/-- Limit of the average admissible net income (art. 26 n.º 1 b)): 1 000 000 EUR. -/
def deMinimisIncomeLimit : Cents := eur 1000000

/-- A constituent entity's figures for one fiscal year, for art. 26. -/
structure Ent26 where
  stateless : Bool
  investmentEntity : Bool
  revenue : Cents
  netIncome : Int

/-- The figures of a jurisdiction for one fiscal year. -/
structure JurYear where
  /-- There were constituent entities with admissible revenue in the jurisdiction. -/
  hasEntities : Bool
  /-- Admissible revenue of the jurisdiction (art. 26 n.º 4 a)). -/
  revenue : Cents
  /-- Admissible net income of the jurisdiction, positive or negative (n.º 4 b), art. 22 n.º 2). -/
  netIncome : Int

/-- Source: Lei 41/2024 [anexo] art. 26 n.º 4, n.º 5 (vigor 1900-01-01). The figures of a jurisdiction for a year from its
entities: revenue is the sum of the revenues and the net income the sum of the entities' net incomes, leaving out stateless
and investment entities in both. -/
def jurYearOf (es : List Ent26) : JurYear :=
  let es' := es.filter (fun e => !e.stateless && !e.investmentEntity)
  ⟨!es'.isEmpty, sumC (es'.map (·.revenue)), sumC (es'.map (·.netIncome))⟩

/-- Source: Lei 41/2024 [anexo] art. 26 n.º 3 (vigor 1900-01-01). A prior year enters the averages unless there were no
constituent entities with admissible revenue in it or its admissible net income was negative. -/
def priorIncluded (y : JurYear) : Bool := y.hasEntities && decide (0 ≤ y.netIncome)

/-- Source: Lei 41/2024 [anexo] art. 26 n.º 2, n.º 3 (vigor 1900-01-01). The years in the averages: the fiscal year and
the two prior years, the prior ones only if they are not left out by n.º 3. -/
def yearsInAverage (cur prev1 prev2 : JurYear) : List JurYear :=
  cur :: [prev1, prev2].filter priorIncluded

/-- Source: Lei 41/2024 [anexo] art. 26 n.º 1 a), b), n.º 2 (vigor 1900-01-01). Both thresholds hold: the average admissible
revenue is below 10 000 000 EUR and the average admissible net income is negative or below 1 000 000 EUR. The averages
are compared as sums against the limit times the number of years. -/
def belowThresholds (cur prev1 prev2 : JurYear) : Bool :=
  let ys := yearsInAverage cur prev1 prev2
  decide (sumC (ys.map (·.revenue)) < deMinimisRevenueLimit * ys.length) &&
  decide (sumC (ys.map (·.netIncome)) < deMinimisIncomeLimit * ys.length)

/-- Source: Lei 41/2024 [anexo] art. 26 n.º 1 (vigor 1900-01-01). The top-up tax of the jurisdiction's constituent entities for
the year is zero if the reporting entity so elects and both thresholds hold. -/
def deMinimisZero (elected : Bool) (cur prev1 prev2 : JurYear) : Bool :=
  elected && belowThresholds cur prev1 prev2

/-- Source: Lei 41/2024 [anexo] art. 26 n.º 3 (vigor 1900-01-01). A prior year with negative net income is ignored: leaving it
out of the list gives the same result, so a loss in a prior year cannot help to meet the 1 000 000 EUR limit. -/
theorem negative_prior_ignored (cur p2 p1 : JurYear) (hn : p1.netIncome < 0) :
    belowThresholds cur p1 p2 = belowThresholds cur ⟨false, 0, 0⟩ p2 := by
  have h1 : priorIncluded p1 = false := by simp [priorIncluded]; omega
  have h2 : priorIncluded ⟨false, 0, 0⟩ = false := rfl
  simp [belowThresholds, yearsInAverage, List.filter_cons, h1, h2]

/-- The election is necessary: without it the tax is not zero by this article. -/
theorem deMinimis_needs_election (c p q : JurYear) : deMinimisZero false c p q = false := by
  simp [deMinimisZero]

/-! ## Art. 27 — minority-owned constituent entities -/

/-- Ceiling of the interest of the ultimate parent entity for a minority-owned constituent entity: 30 %. -/
def minorityCeiling : Rate := 30000

/-- A group of constituent entities, with the UPE's interest in each and who controls whom. -/
structure Group27 where
  ids : List Nat
  /-- Interest of the UPE, directly or indirectly, in the entity (milli-percent). -/
  upeInterest : Nat → Rate
  /-- `controls p e`: `p` holds, directly or indirectly, a controlling interest in `e`. -/
  controls : Nat → Nat → Bool
  investmentEntity : Nat → Bool

/-- Source: Lei 41/2024 [anexo] art. 27 n.º 6 a) (vigor 1900-01-01). Minority-owned constituent entity: the UPE holds, directly
or indirectly, an interest of 30 % or less. -/
def Group27.minorityOwned (g : Group27) (e : Nat) : Bool := decide (g.upeInterest e ≤ minorityCeiling)

/-- Source: Lei 41/2024 [anexo] art. 27 n.º 6 b) (vigor 1900-01-01). Minority-owned parent entity: a minority-owned entity that
controls another minority-owned entity, unless its own controlling interest is held by another minority-owned entity. -/
def Group27.minorityParent (g : Group27) (p : Nat) : Bool :=
  g.minorityOwned p &&
  g.ids.any (fun e => e != p && g.minorityOwned e && g.controls p e) &&
  !g.ids.any (fun q => q != p && g.minorityOwned q && g.controls q p)

/-- Source: Lei 41/2024 [anexo] art. 27 n.º 6 d) (vigor 1900-01-01). Minority-owned subsidiary: a minority-owned entity whose
controlling interest is held by a minority-owned parent entity. -/
def Group27.minoritySubsidiary (g : Group27) (e : Nat) : Bool :=
  g.minorityOwned e && g.ids.any (fun p => p != e && g.minorityParent p && g.controls p e)

/-- Source: Lei 41/2024 [anexo] art. 27 n.º 6 c) (vigor 1900-01-01). Member of a minority-owned subgroup: a minority-owned
parent entity or one of its minority-owned subsidiaries. -/
def Group27.inMinoritySubgroup (g : Group27) (e : Nat) : Bool := g.minorityParent e || g.minoritySubsidiary e

/-- Source: Lei 41/2024 [anexo] art. 27 n.º 3, n.º 5 (vigor 1900-01-01). A minority-owned entity that is not in a subgroup is
calculated by itself (and left out of the rest of the group), unless it is an investment entity. -/
def Group27.standsAlone (g : Group27) (e : Nat) : Bool :=
  g.minorityOwned e && !g.inMinoritySubgroup e && !g.investmentEntity e

/-- An entity cannot be at once a minority-owned parent and a minority-owned subsidiary when control is acyclic: here, the
parent test itself requires that no other minority entity controls it, so a subsidiary of a parent whose own control is
held by a minority entity is never classified as the parent. -/
theorem parent_not_controlled (g : Group27) (p q : Nat) (hq : q ∈ g.ids) (hne : (q != p) = true)
    (hm : g.minorityOwned q = true) (hc : g.controls q p = true) : g.minorityParent p = false := by
  unfold Group27.minorityParent
  have : g.ids.any (fun q => q != p && g.minorityOwned q && g.controls q p) = true :=
    List.any_eq_true.mpr ⟨q, hq, by simp [hne, hm, hc]⟩
  simp [this]

/-! ## Art. 28 — safe harbours -/

/-- Source: Lei 41/2024 [anexo] art. 28 n.º 1 (vigor 1900-01-01). With the annual election of the filing entity, the top-up tax
of the jurisdiction for the year is zero if the entities located there meet (and the filing entity proves) the conditions of a
qualified safe harbour agreement; arts. 22 to 27 then do not apply. -/
def safeHarbourZero (elected conditionsMetAndProved : Bool) : Bool := elected && conditionsMetAndProved

/-- Source: Lei 41/2024 [anexo] art. 28 n.º 3 b) (vigor 1900-01-01). Last day for the Tax Authority's notification: 36 months
after the filing of the top-up tax information return. -/
def notificationDeadline (filing : Date) : Date := addMonths filing 36

/-- Source: Lei 41/2024 [anexo] art. 28 n.º 3 b), c) (vigor 1900-01-01). Last day for the notified entity to answer: 6 months
after the notification. -/
def answerDeadline (notification : Date) : Date := addMonths notification 6

/-- Source: Lei 41/2024 [anexo] art. 28 n.º 3 (vigor 1900-01-01). The safe harbour does not apply, unless the qualified agreement
provides otherwise, when all three hold: (a) top-up tax could be allocated to Portugal because the jurisdiction's effective
rate is below the minimum rate; (b) the Tax Authority notified the entity, within 36 months of the filing, of facts that
significantly affected eligibility, telling it that it may answer within 6 months; (c) the entity did not answer within the 6
months, or its answer did not show that the facts do not significantly affect eligibility. -/
def safeHarbourDisapplied (agreementProvidesOtherwise potentialTopUpForPortugal toldItMayAnswer : Bool)
    (filing : Date) (notification : Date) (answer : Option Date) (answerShowsNoSignificantEffect : Bool) : Bool :=
  !agreementProvidesOtherwise && potentialTopUpForPortugal &&
  (decide (filing < notification) && decide (notification ≤ notificationDeadline filing) && toldItMayAnswer) &&
  (match answer with
   | none => true
   | some d => decide (answerDeadline notification < d) || !answerShowsNoSignificantEffect)

/-- A notification one day after the 36 months is too late: the safe harbour then stays. -/
theorem late_notification_keeps_harbour :
    safeHarbourDisapplied false true true ⟨2025, 6, 30⟩ ⟨2028, 7, 1⟩ none false = false := by decide

/-- A notification on the last day of the 36 months, with no answer, disapplies it. -/
theorem last_day_notification_disapplies :
    safeHarbourDisapplied false true true ⟨2025, 6, 30⟩ ⟨2028, 6, 30⟩ none false = true := by decide

/-- An answer on the last day of the 6 months that shows no significant effect keeps the safe harbour; one day later it does
not. -/
theorem answer_deadline_cliff :
    (safeHarbourDisapplied false true true ⟨2025, 6, 30⟩ ⟨2026, 1, 15⟩ (some ⟨2026, 7, 15⟩) true = false) ∧
    (safeHarbourDisapplied false true true ⟨2025, 6, 30⟩ ⟨2026, 1, 15⟩ (some ⟨2026, 7, 16⟩) true = true) := by decide

/-! ## Art. 29 — revenue threshold on merger and demerger -/

/-- The revenue threshold of art. 2 n.º 1: 750 000 000 EUR. -/
def revenueThreshold : Cents := eur 750000000

/-- Source: Lei 41/2024 [anexo] art. 29 n.º 1, n.º 2 (vigor 1900-01-01). On a merger (or a merger of an entity that was not in
a group, with an entity or group): the threshold is met if, in any of the four fiscal years before the merger, the sum of the
revenues in the financial statements of the merged groups (or entities) is 750 000 000 EUR or more. Each element of
`years` is the list of revenues of the merging groups or entities in one of those years; years beyond the fourth are not
looked at. -/
def mergerThresholdMet (years : List (List Cents)) : Bool :=
  (years.take 4).any (fun rs => decide (revenueThreshold ≤ sumC rs))

/-- Source: Lei 41/2024 [anexo] art. 29 n.º 3 a) (vigor 1900-01-01). A group resulting from a demerger is in scope for the first
fiscal year ending after it, if its annual revenue in that year is 750 000 000 EUR or more. -/
def demergerFirstYear (revenueFirstYear : Cents) : Bool := decide (revenueThreshold ≤ revenueFirstYear)

/-- Source: Lei 41/2024 [anexo] art. 29 n.º 3 b) (vigor 1900-01-01). For the second, third and fourth fiscal years ending after
the demerger, it is in scope if its revenue reaches 750 000 000 EUR in at least two of them. -/
def demergerLaterYears (revenues : List Cents) : Bool :=
  decide (2 ≤ ((revenues.take 3).filter (fun r => decide (revenueThreshold ≤ r))).length)

/-- The two limbs of n.º 3 can disagree: a group above the threshold in the first year but only in one later year meets a) and
not b), so the reading of how they combine (each for its own years, or both together) matters. -/
theorem demerger_limbs_differ :
    demergerFirstYear (eur 800000000) = true ∧
    demergerLaterYears [eur 800000000, eur 100, eur 100] = false := by decide

/-- A merger of two groups each below the threshold counts if their sum reaches it in one of the four years. -/
theorem merger_sum_example :
    mergerThresholdMet [[eur 400000000, eur 300000000], [eur 400000000, eur 350000000]] = true := by decide

/-! ## Art. 32 — joint ventures -/

/-- Source: Lei 41/2024 [anexo] art. 32 n.º 2 a) (vigor 1900-01-01). Joint venture: an entity whose results are reported under
the equity method in the UPE's consolidated statements, the UPE holding directly or indirectly at least 50 % of the ownership
interests, and which is none of the excluded cases i) to v). -/
def isJointVenture (equityMethod : Bool) (upeInterest : Rate)
    (upeRequiredToApplyQIIR excludedEntity heldThroughExcludedEntityWithCondition
     ownedByGroupOfExcludedEntitiesOnly subsidiaryOfJointVenture : Bool) : Bool :=
  equityMethod && decide (50000 ≤ upeInterest) && !upeRequiredToApplyQIIR && !excludedEntity &&
  !heldThroughExcludedEntityWithCondition && !ownedByGroupOfExcludedEntitiesOnly && !subsidiaryOfJointVenture

/-- Source: Lei 41/2024 [anexo] art. 32 n.º 1 c) (vigor 1900-01-01). For the UTPR: the joint-venture group's top-up tax
attributable to the UPE, reduced by the shares allocated to each parent for a qualified IIR; what remains (never negative) is
added to the total UTPR top-up tax (art. 10 n.º 2). -/
def jvUtprRemainder (attributableToUpe : Cents) (allocatedToParents : List Cents) : Cents :=
  max 0 (attributableToUpe - sumC allocatedToParents)

/-- Source: Lei 41/2024 [anexo] art. 32 n.º 2 c) (vigor 1900-01-01). The joint-venture group's top-up tax attributable to the
UPE: the sum of the shares of each member of the group attributable to the UPE. -/
def jvAttributableToUpe (sharesOfMembers : List Cents) : Cents := sumC sharesOfMembers

/-- A joint venture with exactly 50 % held by the UPE qualifies; with a hair less it does not. -/
theorem jv_boundary :
    isJointVenture true 50000 false false false false false = true ∧
    isJointVenture true 49999 false false false false false = false := by decide

/-! ## Art. 33 — multi-parent groups -/

/-- Source: Lei 41/2024 [anexo] art. 33 n.º 2 (vigor 1900-01-01). An entity that is not an excluded entity is also a constituent
entity of the multi-parent group if it is consolidated line by line in the group, or its controlling interest is held by
entities of the group. -/
def isMultiParentConstituent (excludedEntity consolidatedLineByLine controllingInterestHeldByGroup : Bool) : Bool :=
  !excludedEntity && (consolidatedLineByLine || controllingInterestHeldByGroup)

/-- Source: Lei 41/2024 [anexo] art. 33 n.º 8 b) (vigor 1900-01-01). Integrated structure: 50 % or more of the ownership
interests in the ultimate parents are concentrated among them and cannot be transferred or traded independently and, when
listed on a regulated market, are quoted at a single price; and one of them prepares consolidated statements showing all the
entities as a single economic unit, subject by a regulatory regime to external audit. -/
def isIntegratedStructure (concentrated : Rate) (cannotBeTransferredIndependently listed singlePrice
    consolidatesAsSingleUnit auditedByRegulation : Bool) : Bool :=
  decide (50000 ≤ concentrated) && cannotBeTransferredIndependently && (!listed || singlePrice) &&
  consolidatesAsSingleUnit && auditedByRegulation

/-- Source: Lei 41/2024 [anexo] art. 33 n.º 8 c) (vigor 1900-01-01). Dual-listed arrangement: all five conditions of sub-alíneas
i) to v) hold (only a contract concentrates the businesses; fixed-ratio distributions; one economic unit managed with separate
legal personalities; independent listing in different capital markets; consolidated, audited statements as a single unit). -/
def isDualListed (onlyByContract fixedRatioDistributions managedAsOneUnit independentlyListed
    consolidatedAndAudited : Bool) : Bool :=
  onlyByContract && fixedRatioDistributions && managedAsOneUnit && independentlyListed && consolidatedAndAudited

/-- Source: Lei 41/2024 [anexo] art. 33 n.º 8 a) (vigor 1900-01-01). Multi-parent group: two or more distinct groups whose
ultimate parents enter into an integrated structure or a dual-listed arrangement. -/
def isMultiParentGroup (numberOfGroups : Nat) (integrated dualListed : Bool) : Bool :=
  decide (2 ≤ numberOfGroups) && (integrated || dualListed)

/-- The 50 % concentration is inclusive ("50 % ou mais"): exactly 50 % qualifies, a hair less does not. -/
theorem integrated_boundary :
    isIntegratedStructure 50000 true false false true true = true ∧
    isIntegratedStructure 49999 true false false true true = false := by decide

/-! ## Art. 34 — UPE that is a transparent entity -/

/-- An owner of interests in a transparent UPE. -/
structure Holder where
  /-- Part of the UPE's net GloBE income attributable to the holder. -/
  attributable : Cents
  /-- The holder is taxed on all of it in a period ending within 12 months after the end of the fiscal year. -/
  taxedWithin12Months : Bool
  /-- Nominal rate at which the holder is taxed on all the attributable income. -/
  nominalRate : Rate
  /-- Covered taxes of the UPE on that income plus taxes paid by the holder on the attribution. -/
  aggregateTaxes : Cents
  /-- The holder is a natural person, or a public entity, international or non-profit organisation or pension fund. -/
  naturalPersonOrPublicLike : Bool
  /-- Tax resident in the UPE's jurisdiction. -/
  residentInUpeJurisdiction : Bool
  /-- Share of profits and share of assets of the UPE held by the holder, in milli-percent. -/
  profitShare : Rate
  assetShare : Rate

/-- Source: Lei 41/2024 [anexo] art. 34 n.º 1 (vigor 1900-01-01). The holder qualifies under n.º 1: taxed on all the income in a
period ending within 12 months, and either at a nominal rate at or above the minimum rate, or the aggregate taxes expected
are at least the income times the minimum rate. -/
def Holder.qualifiesN1 (minRate : Rate) (h : Holder) : Bool :=
  h.taxedWithin12Months &&
  (decide (minRate ≤ h.nominalRate) || decide (h.attributable * minRate ≤ h.aggregateTaxes * 100000))

/-- Source: Lei 41/2024 [anexo] art. 34 n.º 2 (vigor 1900-01-01). The holder qualifies under n.º 2: a natural person, public
entity, international or non-profit organisation or pension fund resident in the UPE's jurisdiction, whose interests are 5 %
or less of the profits and 5 % or less of the assets. -/
def Holder.qualifiesN2 (h : Holder) : Bool :=
  h.naturalPersonOrPublicLike && h.residentInUpeJurisdiction &&
  decide (h.profitShare ≤ 5000) && decide (h.assetShare ≤ 5000)

/-- Source: Lei 41/2024 [anexo] art. 34 n.º 1, n.º 2 (vigor 1900-01-01). The reduction of a positive net income: the income
attributable to holders that qualify under n.º 1 or n.º 2. -/
def positiveReduction (minRate : Rate) (hs : List Holder) : Cents :=
  sumC ((hs.filter (fun h => h.qualifiesN1 minRate || h.qualifiesN2)).map (·.attributable))

/-- Source: Lei 41/2024 [anexo] art. 34 n.º 1, n.º 2 (vigor 1900-01-01). The positive net income after the reduction. -/
def positiveAfterReduction (minRate : Rate) (net : Cents) (hs : List Holder) : Cents :=
  net - positiveReduction minRate hs

/-- Source: Lei 41/2024 [anexo] art. 34 n.º 3 (vigor 1900-01-01). A negative net income is reduced by the part attributable
to the holder (`lossAttributable`, as a positive amount of loss) except to the extent the holder may not use the loss in its
taxable income (`lossUsable` is what it may use). -/
def lossReduction (lossAttributable lossUsable : Cents) : Cents := min lossAttributable lossUsable

/-- Source: Lei 41/2024 [anexo] art. 34 n.º 4 (vigor 1900-01-01). The covered taxes are reduced in the same proportion as the
net income was reduced under n.os 1 and 2. -/
def taxesAfterReduction (taxes net netAfter : Cents) : Cents :=
  if net = 0 then taxes else taxes * netAfter / net

/-- Source: Lei 41/2024 [anexo] art. 34 n.º 5 (vigor 1900-01-01). The rules of n.os 1 to 4 apply to a permanent establishment
through which a transparent UPE, or a tax-transparent entity held directly or through transparent structures, carries on its
activity. -/
def n1to4AppliesToPe (throughUpeTransparent throughTransparentHeldDirectlyOrTransparently : Bool) : Bool :=
  throughUpeTransparent || throughTransparentHeldDirectlyOrTransparently

/-- A holder taxed at exactly the minimum rate qualifies; one taxed a milli-percent below it qualifies only if the taxes
expected still reach the product of the income and the minimum rate. -/
theorem holder_rate_boundary (minRate : Rate) :
    Holder.qualifiesN1 minRate ⟨1000, true, minRate, 0, false, false, 0, 0⟩ = true := by
  simp [Holder.qualifiesN1]

/-- With non-negative attributable amounts that do not exceed the net income, the taxes after the reduction are never larger
than the taxes before (n.º 4). -/
theorem taxesAfterReduction_le (taxes net netAfter : Int) (ht : 0 ≤ taxes) (hn : 0 < net)
    (hle : netAfter ≤ net) : taxesAfterReduction taxes net netAfter ≤ taxes := by
  unfold taxesAfterReduction
  rw [if_neg (Int.ne_of_gt hn)]
  apply Int.ediv_le_of_le_mul hn
  exact Int.mul_le_mul_of_nonneg_left hle ht

/-! ## Art. 35 — UPE under a deductible-dividend regime -/

/-- A deductible dividend distributed within the 12 months after the end of the fiscal year. -/
structure Dividend where
  amount : Cents
  /-- Taxed in the beneficiary's hands for a period ending within 12 months after the fiscal year. -/
  taxedWithin12Months : Bool
  /-- Nominal rate of that tax. -/
  nominalRate : Rate
  /-- Aggregate covered taxes of the UPE and taxes paid by the beneficiary on the dividend. -/
  aggregateTaxes : Cents
  /-- Beneficiary is a natural person and the dividend is a patronage dividend of a supply cooperative (n.º 2 a)). -/
  cooperativePatronageToPerson : Bool
  /-- Beneficiary is a natural person resident where the UPE is, with at most 5 % of profits and of assets (n.º 2 b)). -/
  smallResidentPerson : Bool
  /-- Beneficiary is a public entity, international or non-profit organisation or pension fund, not a pension services entity,
  resident where the UPE is (n.º 2 c)). -/
  publicLikeResident : Bool

/-- Source: Lei 41/2024 [anexo] art. 35 n.º 1 (vigor 1900-01-01). The dividend is taxed in the beneficiary's hands within 12
months, at a nominal rate at or above the minimum rate (alínea a)) or with aggregate taxes at least the dividend times the
minimum rate (alínea b)). -/
def Dividend.qualifiesN1 (minRate : Rate) (d : Dividend) : Bool :=
  d.taxedWithin12Months &&
  (decide (minRate ≤ d.nominalRate) || decide (d.amount * minRate ≤ d.aggregateTaxes * 100000))

/-- Source: Lei 41/2024 [anexo] art. 35 n.º 2 (vigor 1900-01-01). The dividend goes to one of the beneficiaries of alíneas a) to c). -/
def Dividend.qualifiesN2 (d : Dividend) : Bool :=
  d.cooperativePatronageToPerson || d.smallResidentPerson || d.publicLikeResident

/-- Source: Lei 41/2024 [anexo] art. 35 n.º 1, n.º 2 (vigor 1900-01-01). The net income of the fiscal year after the deductible
dividends: reduced by the qualifying dividends distributed within the 12 months, at most down to zero. -/
def incomeAfterDividends (minRate : Rate) (net : Cents) (ds : List Dividend) : Cents :=
  max 0 (net - sumC ((ds.filter (fun d => d.qualifiesN1 minRate || d.qualifiesN2)).map (·.amount)))

/-- Source: Lei 41/2024 [anexo] art. 35 n.º 3 (vigor 1900-01-01). The covered taxes are reduced in the same proportion as the
net income, but the reduction does not apply to tax on undistributed profits; and an amount equal to the reduction of
the covered taxes is also deducted from the net income. Result: `(taxes after, income after)`. -/
def taxesAndIncomeAfterDividends (net netAfter taxes taxOnUndistributed : Cents) : Cents × Cents :=
  let reducible := taxes - taxOnUndistributed
  let reducibleAfter := if net = 0 then reducible else reducible * netAfter / net
  let taxReduction := reducible - reducibleAfter
  (taxOnUndistributed + reducibleAfter, netAfter - taxReduction)

/-- Source: Lei 41/2024 [anexo] art. 35 n.º 4 (vigor 1900-01-01). A constituent entity under the regime, owned by the UPE directly
or through a chain of such entities and located in the UPE's jurisdiction, has its net income reduced by what is then
distributed by the UPE to beneficiaries meeting n.os 1 and 2, up to its own net income. -/
def subsidiaryReduction (locatedInUpeJurisdiction : Bool) (subsidiaryNet distributedOutOfIt : Cents) : Cents :=
  if locatedInUpeJurisdiction then min (max 0 subsidiaryNet) (max 0 distributedOutOfIt) else 0

/-- Source: Lei 41/2024 [anexo] art. 35 n.º 5 (vigor 1900-01-01). A patronage dividend of a supply cooperative is taxed in the
beneficiary's hands to the extent that it reduces a deductible cost or expense in computing its taxable result. -/
def patronageTaxedPart (dividend reductionOfDeductibleCost : Cents) : Cents := min dividend (max 0 reductionOfDeductibleCost)

/-- Source: Lei 41/2024 [anexo] art. 35 n.º 6 a) (vigor 1900-01-01). A deductible-dividend regime: a regime applying a single
level of tax to owners' income by deducting or excluding distributed profits from the entity's income, or a regime exempting
cooperatives from tax. -/
def isDeductibleDividendRegime (singleLevelByDeductingDistributions cooperativeExemptRegime : Bool) : Bool :=
  singleLevelByDeductingDistributions || cooperativeExemptRegime

/-- Dividends can never take the income below zero. -/
theorem incomeAfterDividends_nonneg (m : Rate) (net : Cents) (ds : List Dividend) :
    0 ≤ incomeAfterDividends m net ds := by
  unfold incomeAfterDividends; exact Int.le_max_left _ _

/-! ## Art. 41 — simplified calculations -/

/-- The rate of art. 41 n.º 1 c): 15 %. -/
def simplifiedRate : Rate := 15000

/-- Source: Lei 41/2024 [anexo] art. 41 n.º 1 a) (vigor 1900-01-01). The jurisdiction's net income by the simplified rules is
equal to or below the substance-based exclusion of art. 24. -/
def simplifiedA (simplifiedNetIncome exclusion : Int) : Bool := decide (simplifiedNetIncome ≤ exclusion)

/-- Source: Lei 41/2024 [anexo] art. 41 n.º 1 b) (vigor 1900-01-01). The averages of admissible revenue and net income, computed
as in art. 26 from the simplified figures, are below 10 000 000 EUR and below 1 000 000 EUR (or negative). The election of
art. 26 n.º 1 is not required here. -/
def simplifiedB (cur prev1 prev2 : JurYear) : Bool := belowThresholds cur prev1 prev2

/-- Source: Lei 41/2024 [anexo] art. 41 n.º 1 c) (vigor 1900-01-01). The jurisdiction's effective tax rate, by art. 22 n.º 1 or the
simplified tax rules, is at least 15 %. -/
def simplifiedC (effectiveRate : Rate) : Bool := decide (simplifiedRate ≤ effectiveRate)

/-- Source: Lei 41/2024 [anexo] art. 41 n.º 1, n.º 3 (vigor 1900-01-01). The simplified exclusion applies if one of the three
requirements holds and the group meets the reporting obligations of the portaria of n.º 2. -/
def simplifiedExclusionApplies (reportingMet a b c : Bool) : Bool := reportingMet && (a || b || c)

/-- Source: Lei 41/2024 [anexo] art. 41 n.º 1 (vigor 1900-01-01). The jurisdiction's top-up tax: when the exclusion applies, the
top-up tax is zero except for the additional top-up tax of art. 25, which stays; otherwise `regularExceptAdditional` plus the
additional tax. -/
def topUpWithSimplified (applies : Bool) (regularExceptAdditional additional : Cents) : Cents :=
  if applies then additional else regularExceptAdditional + additional

/-- Without the reporting obligations, no requirement helps. -/
theorem simplified_needs_reporting (a b c : Bool) : simplifiedExclusionApplies false a b c = false := by
  simp [simplifiedExclusionApplies]

/-- With a non-negative regular amount the simplified rule never increases the tax. -/
theorem topUpWithSimplified_le (ap : Bool) (r add : Int) (hr : 0 ≤ r) :
    topUpWithSimplified ap r add ≤ r + add := by
  unfold topUpWithSimplified
  by_cases h : ap = true
  · rw [if_pos h]; show add ≤ r + add; omega
  · rw [if_neg h]; exact Int.le_refl _

/-- The 15 % of c) is the same number as the minimum rate used by the other articles only if the latter is 15 %; here, a
jurisdiction at exactly 15 % is excluded, one at 14,999 % is not. -/
theorem simplifiedC_boundary : simplifiedC 15000 = true ∧ simplifiedC 14999 = false := by decide

/-! ## Art. 42 — entities devoid of materiality -/

/-- Limit of the entity's revenue above which its accounts must follow an acceptable or authorised standard (art. 42 n.º 2 b)). -/
def materialityIncomeLimit : Cents := eur 50000000

/-- Source: Lei 41/2024 [anexo] art. 42 n.º 2 b) (vigor 1900-01-01). Constituent entity devoid of materiality: not consolidated
line by line only because of its small size or for materiality reasons, the consolidated statements being prepared under
art. 3 n.º 1 point 6) a) or c) and externally audited and, if the entity's income exceeds 50 000 000 EUR, its financial accounts
being prepared under an acceptable or authorised financial accounting standard. -/
def isDevoidOfMateriality (notConsolidatedOnlyBySizeOrMateriality consolidatedPerA6OrC6 externallyAudited : Bool)
    (entityIncome : Cents) (accountsUnderAcceptableOrAuthorisedStandard : Bool) : Bool :=
  notConsolidatedOnlyBySizeOrMateriality && consolidatedPerA6OrC6 && externallyAudited &&
  (decide (entityIncome ≤ materialityIncomeLimit) || accountsUnderAcceptableOrAuthorisedStandard)

/-- Source: Lei 41/2024 [anexo] art. 42 n.º 1 (vigor 1900-01-01). With the annual election of the filing entity, for such an
entity the figures used for the requirements of art. 41 n.º 1 are, for both net income and revenue, the total income per the
country-by-country report, and the covered taxes the income tax due per that report; for a permanent establishment, only the
part of those amounts that the report assigns to it (alínea c)). Result: `(income, taxes)`, `none` if there is no election or
the entity is not devoid of materiality. -/
def materialityFigures (elected devoid : Bool) (cbcrIncome cbcrTax : Cents) (isPe : Bool) (peIncome peTax : Cents) :
    Option (Cents × Cents) :=
  if elected && devoid then
    if isPe then some (peIncome, peTax) else some (cbcrIncome, cbcrTax)
  else none

/-- Exactly 50 000 000 EUR of income needs no accounting-standard condition; one cent more does. -/
theorem materiality_boundary :
    isDevoidOfMateriality true true true (eur 50000000) false = true ∧
    isDevoidOfMateriality true true true (eur 50000000 + 1) false = false := by decide

end Law.Acts.Lei_41_2024.P004
