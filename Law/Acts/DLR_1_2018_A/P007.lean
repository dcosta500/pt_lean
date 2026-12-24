import Law.Common

/-!
# Azores Regional Budget 2018 (DLR 1/2018/A), batch 007: OPRAA, freezes, loans, shareholdings, spending powers,
caução, tax benefits, anti-corruption deadlines, teachers, teaching practice, school-meal compensation

## Articles formalized
DLR 1/2018/A arts. 2 (OPRAA), 3 (cativação), 11 (loan ceiling), 15 (sale of shareholdings), 23 (spending powers),
26 (caução), 33 (contractual tax benefits), 38 (anti-corruption deadlines), 47 (teachers' caducity compensation),
48 (teaching-practice support), 54 (school-meal compensation, EBS Mouzinho da Silveira).
Triaged: art. 42 (superseded).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Values fixed by other acts (the maximum meal cost of
  DLR 18/2007/A art. 109 n.º 1) are parameters. Judgment calls ("razões excecionais", "setores considerados
  estratégicos", "reconhecida e notória relevância estratégica") are named `Bool` inputs.
* Effects from 1 January 2018 (art. 59, read from the DB); publication 3 January 2018 (DB header).
* Art. 2 n.º 4: the island share is 25 % equal parts (1/n) + 25 % population share + 25 % area share + 25 % × the
  island's share of n-1 public investment, kept exact as a numerator over the common denominator `4·n·P·A·100000`.
  `art2_shares_sum` proves the four parts exhaust the pool for two islands. The DB text reads "+ +" between the
  first two terms: a typographical artefact, not a finding.
* Art. 2 n.º 3: "20 % deverão ser atribuídos" to youth projects, read as a floor (at least € 120 000).
* Art. 11: loans up to € 141 258 000, of which € 81 258 000 refinancing, the rest (€ 60 M) FEEI co-financed
  projects. Each part is a ceiling.
* Art. 15 n.º 2: "alienação parcial até 49 %" of the indirect holding in SATA Internacional, read as cumulative.
* Art. 23: limits read inclusive ("até"); the Council of the Government has no limit.
* Art. 26 with DLR 27/2015/A art. 43 n.º 2 (read from the DB): no caução below € 200 000, otherwise 2 % of the
  contract price; the caução jumps from 0 to € 4 000 at € 200 000 (`art26_cliff`). A design choice, not a finding.
* Art. 33: "valor superior a" is strict. Where several thresholds apply, the lowest (most favourable) is taken;
  n.º 3 is excluded for a delocalisation from another island (n.º 4). Terceira is not among the islands of n.º 2 a),
  so a) and n.º 3 never overlap; for a qualifying biotech project n.º 3 never matters
  (`art33_terceira_never_decisive_for_biotech`).
* Art. 38: the article does not say from when the 60/60/90/180 days run; read from a start date
  given as input (natural candidate: 1 January 2018, art. 59), counted as calendar days. Each
  obligation is met if done on or before its deadline. `art38_deadlines_from_effects`: from 1
  January 2018, the list of n.º 4 is due on 1 April, after the deadlines of n.os 1 and 3 (2
  March), so the order is coherent.
* Art. 47: "31 de dezembro do ano letivo seguinte" read as 31 December of the calendar year in which the next school
  year starts (input); payment from the next 1 January (n.º 2).
* Art. 48 n.º 3: repayment of the full amount within one year after completing the master's.
* Art. 54: daily individual compensation = bracket percentage × maximum meal cost (exact, 10⁻⁵ cent); due only
  when both conditions of n.º 3 hold and the pupil attended that day (n.º 4).

## Findings
None.

## Left out
Art. 2 n.os 1, 2, 5; art. 15 n.º 3 (organisational duties on sale); art. 23 n.º 2 (delegation); art. 33 n.º 5
(publication duty); art. 38 n.º 2 (content of the plans) and the substance of the recommendations; art. 48 n.os 1
and 4 (discretionary grant; conditions by despacho).
-/

namespace Law.Acts.DLR_1_2018_A.P007

open Law

/-! ## Art. 2 — OPRAA -/

/-- Source: DLR 1/2018/A [corpo] art. 2 n.º 3 (vigor 1900-01-01). OPRAA total for 2018: € 600 000. -/
def opraaTotal : Cents := 60000000

/-- Source: DLR 1/2018/A [corpo] art. 2 n.º 3 (vigor 1900-01-01). 20 % of the OPRAA goes to youth projects. -/
def opraaYouthRate : Rate := 20000

/-- Source: DLR 1/2018/A [corpo] art. 2 n.º 3 (vigor 1900-01-01). An allocation respects the budget and the youth
earmark: total within € 600 000 and youth projects get at least 20 % of the € 600 000. -/
def opraaAllocationValid (youth others : Cents) : Bool :=
  decide (0 ≤ youth) && decide (0 ≤ others) && decide (youth + others ≤ opraaTotal) &&
  decide (opraaTotal * opraaYouthRate ≤ youth * 100000)

/-- The youth earmark is € 120 000: exactly that much passes, one cent less fails. -/
theorem opraa_youth_floor :
    opraaAllocationValid 12000000 48000000 = true ∧ opraaAllocationValid 11999999 48000001 = false := by
  decide

/-- Source: DLR 1/2018/A [corpo] art. 2 n.º 4 (vigor 1900-01-01). Numerator of an island's share over the common
denominator `4·n·P·A·100000`: 25 % equal parts + 25 % population + 25 % area + 25 % × share of n-1 public
investment (`invShare` in milli-percent, 100000 = 100 %). -/
def islandWeight (n P A pop area invShare : Nat) : Nat :=
  P * A * 100000 + n * pop * A * 100000 + n * P * area * 100000 + n * P * A * invShare

/-- Source: DLR 1/2018/A [corpo] art. 2 n.º 4 (vigor 1900-01-01). Common denominator of the formula. -/
def islandDenom (n P A : Nat) : Nat := 4 * n * P * A * 100000

/-- With two islands whose populations, areas and investment shares add up to the totals, the four 25 % parts
exhaust the pool exactly. -/
theorem art2_shares_sum (p1 p2 a1 a2 s1 s2 : Nat) (hs : s1 + s2 = 100000) :
    islandWeight 2 (p1 + p2) (a1 + a2) p1 a1 s1 + islandWeight 2 (p1 + p2) (a1 + a2) p2 a2 s2
      = islandDenom 2 (p1 + p2) (a1 + a2) := by
  unfold islandWeight islandDenom
  rw [← hs]
  grind

/-! ## Art. 3 — cativação -/

/-- Source: DLR 1/2018/A [corpo] art. 3 n.º 1 (vigor 1900-01-01). 6 % of the acquisitions of goods and services
budget is frozen (exact, 10⁻⁵ cent). -/
def captive (goodsServicesBudget : Cents) : Int := scaled goodsServicesBudget 6000

/-- Source: DLR 1/2018/A [corpo] art. 3 n.º 2 (vigor 1900-01-01). A release is valid only for exceptional reasons,
with the authorisation of the finance member, and within the frozen amount. -/
def releaseValid (exceptional authorisedByFinance : Bool) (released frozen : Int) : Bool :=
  exceptional && authorisedByFinance && decide (0 ≤ released) && decide (released ≤ frozen)

/-! ## Art. 11 — loans -/

/-- Source: DLR 1/2018/A [corpo] art. 11 (vigor 1900-01-01). Loan ceiling: € 141 258 000. -/
def loanCeiling : Cents := 14125800000

/-- Source: DLR 1/2018/A [corpo] art. 11 (vigor 1900-01-01). Refinancing part: € 81 258 000. -/
def refinancing : Cents := 8125800000

/-- Source: DLR 1/2018/A [corpo] art. 11 (vigor 1900-01-01). Borrowing within the authorisation: refinancing loans
≤ € 81.258 M, FEEI co-financed project loans ≤ the remainder of the € 141.258 M. -/
def borrowingAuthorised (refin feei : Cents) : Bool :=
  decide (0 ≤ refin) && decide (0 ≤ feei) && decide (refin ≤ refinancing) &&
  decide (feei ≤ loanCeiling - refinancing)

/-- The new money (FEEI part) is € 60 M, and any authorised borrowing stays within the total ceiling. -/
theorem art11_newMoney_and_total (r f : Cents) (h : borrowingAuthorised r f = true) :
    loanCeiling - refinancing = 6000000000 ∧ r + f ≤ loanCeiling := by
  simp only [borrowingAuthorised, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold loanCeiling refinancing at *
  unfold Cents at *
  omega

/-! ## Art. 15 — shareholdings -/

/-- Source: DLR 1/2018/A [corpo] art. 15 n.os 1 e 2 (vigor 1900-01-01). Sale allowed, except strategic /
first-necessity sectors; SATA Internacional - Azores Airlines may be sold in part, up to 49 % of the indirect
holding (cumulative share sold, milli-percent). -/
def saleAllowed (isSataInternacional strategic : Bool) (cumulativeShareSold : Rate) : Bool :=
  if isSataInternacional then decide (cumulativeShareSold ≤ 49000)
  else !strategic

/-- The SATA exception never lets a majority of the indirect holding be sold. -/
theorem sata_never_majority (s : Bool) (x : Rate) (h : saleAllowed true s x = true) : x < 50000 := by
  unfold saleAllowed at h
  simp only [if_true, decide_eq_true_eq] at h
  unfold Rate at *; omega

/-! ## Art. 23 — spending powers -/

/-- Authorities of art. 23 n.º 1. -/
inductive Authority
  | directorRegional    -- a) also top organs of services with administrative autonomy
  | autonomousBody      -- b) top organs of bodies with administrative and financial autonomy
  | secretary           -- c) vice-president, regional secretaries and under-secretaries
  | president           -- d)
  | council             -- e)
  deriving DecidableEq, Repr

/-- Source: DLR 1/2018/A [corpo] art. 23 n.º 1 (vigor 1900-01-01). Spending limit of each authority (`none` = no
limit). -/
def spendingLimit : Authority → Option Cents
  | .directorRegional => some 10000000
  | .autonomousBody => some 20000000
  | .secretary => some 100000000
  | .president => some 400000000
  | .council => none

/-- Source: DLR 1/2018/A [corpo] art. 23 n.º 1 (vigor 1900-01-01). Whether an authority may authorise a public
works or acquisition expense of `amount` (limits inclusive). -/
def mayAuthorise (a : Authority) (amount : Cents) : Bool :=
  match spendingLimit a with
  | some l => decide (amount ≤ l)
  | none => true

/-- The lowest authority competent for an amount. -/
def lowestCompetent (amount : Cents) : Authority :=
  if amount ≤ 10000000 then .directorRegional
  else if amount ≤ 20000000 then .autonomousBody
  else if amount ≤ 100000000 then .secretary
  else if amount ≤ 400000000 then .president
  else .council

/-- Every amount has a competent authority, and the lowest one computed is indeed competent. -/
theorem lowestCompetent_competent (x : Cents) : mayAuthorise (lowestCompetent x) x = true := by
  unfold lowestCompetent
  split <;> (try split) <;> (try split) <;> (try split) <;>
    simp_all [mayAuthorise, spendingLimit]

/-! ## Art. 26 — caução -/

/-- Source: DLR 27/2015/A [corpo] art. 43 n.º 2 (vigor 1900-01-01). No caução for contract prices below
€ 200 000. -/
def cauçãoExemptBelow : Cents := 20000000

/-- Source: DLR 1/2018/A [corpo] art. 26 (vigor 1900-01-01). Caução in the contracts of DLR 27/2015/A art. 43
n.º 1: 2 % of the contract price (exact, 10⁻⁵ cent); none when the price is below € 200 000 (DLR 27/2015/A
art. 43 n.º 2). -/
def caução (price : Cents) : Int :=
  if price < cauçãoExemptBelow then 0 else scaled price 2000

/-- At the € 200 000 threshold the caução jumps from 0 to € 4 000. -/
theorem art26_cliff : caução 19999999 = 0 ∧ caução 20000000 = 400000 * 100000 := by decide

/-! ## Art. 33 — contractual tax benefits -/

/-- Islands of the Azores. -/
inductive Island
  | corvo | flores | faial | pico | saoJorge | graciosa | santaMaria | terceira | saoMiguel
  deriving DecidableEq, Repr

/-- Source: DLR 1/2018/A [corpo] art. 33 n.º 2 a) (vigor 1900-01-01). Islands with the € 400 000 threshold. -/
def smallIsland : Island → Bool
  | .terceira | .saoMiguel => false
  | _ => true

/-- Source: DLR 1/2018/A [corpo] art. 33 n.os 1 a 4 (vigor 1900-01-01). Investment threshold (strictly exceeded):
€ 2 M; € 400 000 on the islands of n.º 2 a); € 200 000 for marine biotechnology / aquaculture with R&D ≥ 10 % of
the investment (anywhere); € 1 M on Terceira for job-creating projects, except a delocalisation from another
island. The lowest applicable threshold is taken. -/
def threshold (isl : Island) (biotech : Bool) (rdSpend investment : Cents) (createsJobs delocalised : Bool) :
    Cents :=
  let t1 : Cents := 200000000
  let t2 : Cents := if smallIsland isl then min t1 40000000 else t1
  let t3 : Cents := if biotech && decide (rdSpend * 10 ≥ investment) then min t2 20000000 else t2
  if isl = .terceira && createsJobs && !delocalised then min t3 100000000 else t3

/-- Source: DLR 1/2018/A [corpo] art. 33 n.º 1 (vigor 1900-01-01). Relevance for contractual tax benefits: value
above the threshold and recognised strategic relevance. -/
def relevantProject (isl : Island) (biotech : Bool) (rd inv : Cents) (jobs deloc strategic : Bool) : Bool :=
  strategic && decide (threshold isl biotech rd inv jobs deloc < inv)

/-- Exactly € 2 M is not enough on São Miguel ("superior a"); on Terceira with new jobs, € 1 M + 1 cent is. -/
theorem art33_examples :
    relevantProject .saoMiguel false 0 200000000 true false true = false ∧
    relevantProject .terceira false 0 100000001 true false true = true ∧
    relevantProject .terceira false 0 100000001 true true true = false := by decide

/-- For a qualifying biotech project the Terceira rule of n.º 3 never changes the threshold. -/
theorem art33_terceira_never_decisive_for_biotech (rd inv : Cents) (h : rd * 10 ≥ inv) (d : Bool) :
    threshold .terceira true rd inv true d = threshold .terceira true rd inv false d := by
  cases d <;> simp [threshold, smallIsland, h, Int.min_def]

/-! ## Art. 38 — anti-corruption deadlines -/

/-- Obligations of art. 38 with a deadline. -/
inductive Art38Duty
  | riskPlans          -- n.º 1: comply with Recommendation 1/2009 (60 days)
  | conflictsOfInterest -- n.º 3: comply fully with Recommendation 5/2012 (60 days)
  | listToAssembly     -- n.º 4: send the list of complying entities to the Assembly (90 days)
  | training           -- n.º 5: training and awareness actions (180 days)
  deriving DecidableEq, Repr

/-- Source: DLR 1/2018/A [corpo] art. 38 n.os 1, 3, 4 e 5 (vigor 1900-01-01). Days allowed for each duty. -/
def art38Days : Art38Duty → Nat
  | .riskPlans => 60
  | .conflictsOfInterest => 60
  | .listToAssembly => 90
  | .training => 180

/-- Source: DLR 1/2018/A [corpo] art. 38 n.os 1, 3, 4 e 5 (vigor 1900-01-01). Deadline for a duty, counted in
calendar days from `start` (not stated in the article; input). -/
def art38Deadline (start : Date) (d : Art38Duty) : Date := Date.addDays start (art38Days d)

/-- Source: DLR 1/2018/A [corpo] art. 38 n.os 1, 3, 4 e 5 (vigor 1900-01-01). A duty is met on time if done on or
before its deadline. -/
def art38OnTime (start done : Date) (d : Art38Duty) : Bool := decide (done ≤ art38Deadline start d)

/-- Counting from the effects date (1 January 2018, art. 59): compliance by 2 March 2018, list to the Assembly by
1 April 2018, training by 30 June 2018; the list is due after the compliance it reports on. -/
theorem art38_deadlines_from_effects :
    art38Deadline ⟨2018, 1, 1⟩ .riskPlans = ⟨2018, 3, 2⟩ ∧
    art38Deadline ⟨2018, 1, 1⟩ .conflictsOfInterest = ⟨2018, 3, 2⟩ ∧
    art38Deadline ⟨2018, 1, 1⟩ .listToAssembly = ⟨2018, 4, 1⟩ ∧
    art38Deadline ⟨2018, 1, 1⟩ .training = ⟨2018, 6, 30⟩ := by decide

/-! ## Art. 47 — teachers' caducity compensation -/

/-- Source: DLR 1/2018/A [corpo] art. 47 n.os 1 e 2 (vigor 1900-01-01). Compensation for caducity of a fixed-term
teacher contract (LTFP art. 293 n.º 3 / art. 294 n.º 4): `none` if a new successive contract is signed by
31 December of the next school year (the calendar year `nextSchoolYearStart` in which it begins); otherwise
payable from 1 January of the following year. -/
def compensationPayableFrom (nextSchoolYearStart : Nat) (newContract : Option Date) : Option Date :=
  match newContract with
  | some d => if d ≤ ⟨nextSchoolYearStart, 12, 31⟩ then none else some ⟨nextSchoolYearStart + 1, 1, 1⟩
  | none => some ⟨nextSchoolYearStart + 1, 1, 1⟩

/-- Payment can never start before the window for a successive contract has closed. -/
theorem art47_payment_after_window (y : Nat) (c : Option Date) (p : Date)
    (h : compensationPayableFrom y c = some p) : p = ⟨y + 1, 1, 1⟩ := by
  unfold compensationPayableFrom at h
  cases c with
  | none => simp at h; exact h.symm
  | some d =>
    simp only at h
    split at h
    · simp at h
    · simp at h; exact h.symm

/-! ## Art. 48 — teaching-practice support -/

/-- Source: DLR 1/2018/A [corpo] art. 48 n.º 2 (vigor 1900-01-01). Cumulative requirements a) to e) for support
with the supervisor's travel costs (on application to the Regional Director of Education). -/
def internshipEligible (residentStudyingOutside sameParishDomicile azoresTaxDomicile
    holdsTeachingQualification costsCoveredByInstitution : Bool) : Bool :=
  residentStudyingOutside && sameParishDomicile && azoresTaxDomicile &&
  !holdsTeachingQualification && !costsCoveredByInstitution

/-- Source: DLR 1/2018/A [corpo] art. 48 n.º 3 (vigor 1900-01-01). Repayment of the full amount spent by the Region,
within one year after completing the master's. -/
def repaymentDeadline (completion : Date) : Date := ⟨completion.y + 1, completion.m, completion.d⟩

/-- Source: DLR 1/2018/A [corpo] art. 48 n.º 3 (vigor 1900-01-01). Amount to repay: equal to the amount spent. -/
def repaymentAmount (spentByRegion : Cents) : Cents := spentByRegion

/-! ## Art. 54 — school-meal compensation -/

/-- Source: DLR 1/2018/A [corpo] art. 54 n.º 2 (vigor 1900-01-01). Percentage of the maximum meal cost by income
bracket I–V (milli-percent); other brackets get nothing. -/
def mealRate : Nat → Rate
  | 1 => 100000
  | 2 => 80000
  | 3 => 60000
  | 4 => 40000
  | 5 => 20000
  | _ => 0

/-- Source: DLR 1/2018/A [corpo] art. 54 n.os 1, 3 e 4 (vigor 1900-01-01). Daily individual compensation (exact,
10⁻⁵ cent): due only if the school has no canteen of its own nor access to another school's and has no meal supply
contract (both, n.º 3), and the pupil attended that day (n.º 4); amount = bracket percentage × the maximum meal
cost of DLR 18/2007/A art. 109 n.º 1 (parameter). -/
def dailyMealCompensation (noCanteenNorAccess noSupplyContract attended : Bool) (bracket : Nat)
    (maxMealCost : Cents) : Int :=
  if noCanteenNorAccess && noSupplyContract && attended then scaled maxMealCost (mealRate bracket) else 0

/-- The compensation never exceeds the maximum meal cost (the limit of n.º 2). -/
theorem art54_within_limit (a b c : Bool) (k : Nat) (m : Cents) (hm : 0 ≤ m) :
    dailyMealCompensation a b c k m ≤ m * 100000 := by
  unfold dailyMealCompensation scaled
  split
  · have h1 : mealRate k ≤ 100000 := by
      unfold mealRate; split <;> decide
    have h0 : 0 ≤ mealRate k := by
      unfold mealRate; split <;> decide
    exact Int.mul_le_mul_of_nonneg_left h1 hm
  · unfold Cents at *; omega

/-- Each bracket step lowers the compensation by 20 points. -/
theorem art54_steps : ∀ k ∈ [1, 2, 3, 4], mealRate k = mealRate (k + 1) + 20000 := by decide

end Law.Acts.DLR_1_2018_A.P007
