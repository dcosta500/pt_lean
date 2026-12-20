import Law.Common

/-!
# Decreto-Lei n.º 145/2006 (supervisão complementar de conglomerados financeiros), batch 007

## Articles formalized
* [decreto] 2: the subsector map of al. f) (with the combination of banking and investment services), the
  empresa-mãe tests of al. g), the 20 % participation presumption of al. i), the smaller / larger subsector of
  al. q)-r) (lowest / highest average ratio, banking and investment taken together).
* [decreto] 3: identification of a conglomerado financeiro: n.º 1 a)/b) (EU-regulated head, or EU-regulated
  subsidiary plus financial-sector balance share > 40 %), n.º 2 (one insurance and one banking/investment entity,
  and significance: average ratio > 10 % for each subsector, or smaller subsector balance > 6 000 M€), n.º 3
  (banking + investment together), n.º 5 (allocation of UCITS / AIF management companies).
* [decreto] 4: n.º 1 a) exclusion from the ratios (art. 12 n.º 1 cases, unless relocation to a third country to
  avoid regulation), n.º 1 b) three consecutive years, n.º 2 coordinator proposal, n.º 3-5 the transitional
  thresholds 35 % / 8 % / 5 000 M€ for three years and their lifting by the coordinator.
* [decreto] 5: n.º 1-2 the two waiver situations (size criterion without the average criterion and vice versa).
* [decreto] 13: n.º 1 b) coordinator thresholds, n.º 2 the 5 % significance of an intragroup operation, n.º 5
  sectoral rules of the larger subsector for groups headed by a companhia financeira mista.
* [decreto] 14: n.º 2-3 the 60-day deadlines after each semester, n.º 4 coordinator override, n.º 5 who submits.
* [decreto] 16: n.º 3 annual structure report with reference to 31 December of the previous year, n.º 4 annual
  publication.
* [decreto] 38: entry into force 15 days after publication (2006-07-31, DB header) = 2006-08-15.

## Modelling choices and readings
* Balance-sheet totals and solvency requirements are non-negative cents (`Nat`); percentages are whole percent and
  ratio tests are cross-multiplied (`100 * num > pct * den`), so nothing is rounded.
* Art. 3 n.º 3: the financial sector is the insurance subsector plus the combined banking/investment subsector, so
  the financial-sector totals are the sums of the two subsector totals.
* Art. 3 n.º 2 b) i): the average of two ratios with different denominators is compared over the common
  denominator `2 · balFin · solvFin` (`avgNum`, `avgDen`).
* Art. 2 q): "a média mais baixa" has no tie rule; a tie is an explicit input (`tieSmaller`).
* Art. 2 q) defines the smaller subsector by the average ratio, not by balance sheet; art. 3 n.º 2 b) ii) then
  tests the balance of that subsector. `smaller_by_average_not_by_balance` shows the subsector tested in ii) can be
  the one with the larger balance sheet (the Directive's design; a note, not a finding).
* Judgment facts (dominant influence "no parecer das autoridades", durable links, art. 12 n.º 1 cases, evidence of
  evasion, common agreement) are `Bool` inputs. Art. 4 n.º 1 c)-d) and art. 5 n.º 1-2 waivers are discretionary:
  the model computes only when the power exists.
* Art. 4 n.º 3-4 are read literally: the lower threshold applies to an already supervised conglomerate only if the
  ratio is "inferior" to the statutory one (40 % / 10 % / 6 000 M€), while the statutory test is "exceder"/"superior".
* Art. 5 n.º 1 "não atingir a média do rácio dos 10 %": reading A = the art. 3 n.º 2 b) i) test fails (≤ 10 % for
  some subsector); reading B = some subsector strictly below 10 %. They differ only at exactly 10 %
  (`art5_readings_differ`). Art. 5 uses the statutory 6 000 M€ / 10 %, not the art. 4 transitional values.
* Art. 13 n.º 2 "exceda, pelo menos, 5 %" is read strictly (>) or inclusively (≥); `art13_readings_differ`. The
  "sem prejuízo" of n.º 1 b) is read as: an operation is significant under either the statutory 5 % or a
  coordinator threshold.
* Art. 14: deadlines are 60 calendar days from 30 June / 31 December (`Date.addDays`); the second-semester deadline
  is 1 March or, in a leap year, 29 February.
* Art. 38: "15 dias após a data da sua publicação" = publication date + 15 calendar days.

## Findings
* `finShare_gap_at_40`, `avg_gap_at_10`, `size_gap_at_6bn`, `transitional_not_monotone`: depends on
  the reading. Art. 3 asks for a ratio that must «exceder 40%», an average «superior a 10%» or a
  total that must «exceder 6 mil milhões de euros». For the conglomerates already supervised, art. 4
  n.ºs 3 and 4 (wording in force since 2014-06-25) give lower limits for three years if the ratios
  are «inferiores, respectivamente, a 40% e a 10%» or the total «inferior a 6 mil milhões de euros».
  - «inferior» is strict: a supervised conglomerate at exactly 40 %, 10 % or 6 000 M€ fails both the
    statutory test and the condition for the lower limit, and loses its status, while one at 39 %
    keeps it;
  - the stated purpose, «por forma a evitar alterações súbitas de regime», extends the lower limit
    to the exact value: the status is kept there too. No defect.

## Left out
* Art. 2 a)-e), h), j), l)-p), s)-y): qualitative definitions (used only through `Bool` inputs); art. 2 n) iii)
  market share > 5 % is a factor to weigh, not a test. Art. 3 n.º 4 (subgroups) is structural. Art. 5 n.º 3,
  art. 13 n.º 1 a), 3-4, art. 14 n.º 1, art. 16 n.º 1-2: procedural or "adequado"-type content.
-/

namespace Law.Acts.DL_145_2006.P007

open Law

/-! ## Art. 2 — definitions -/

inductive Subsector
  | insurance
  | bankingInvestment
  deriving DecidableEq, Repr

/-- Kinds of entity named in art. 2 f). -/
inductive EntityKind
  | creditInstitution | financialCompany | financialInstitution | auxiliaryServices
  | investmentFirm
  | insurerAuthorised | insurerCaptive | insurerThirdCountry
  | reinsurerAuthorised | reinsurerCaptive | reinsurerThirdCountry | reinsuranceSPV
  | insuranceHolding
  deriving DecidableEq, Repr

open EntityKind

/-- Source: DL 145/2006 [decreto] art. 2 f) i) (vigor 2022-02-01). Subsector bancário. -/
def inBanking : EntityKind → Bool
  | creditInstitution | financialCompany | financialInstitution | auxiliaryServices => true
  | _ => false

/-- Source: DL 145/2006 [decreto] art. 2 f) ii) (vigor 2022-02-01). Subsetor dos seguros: insurers of b) i)-ii),
reinsurers of v) i)-ii), insurance holding companies of y). -/
def inInsurance : EntityKind → Bool
  | insurerAuthorised | insurerCaptive | reinsurerAuthorised | reinsurerCaptive | insuranceHolding => true
  | _ => false

/-- Source: DL 145/2006 [decreto] art. 2 f) iii) (vigor 2022-02-01). Subsector dos serviços de investimento. -/
def inInvestment : EntityKind → Bool
  | investmentFirm | financialCompany | financialInstitution => true
  | _ => false

/-- Source: DL 145/2006 [decreto] art. 3 n.º 3 (vigor 2014-06-25). Subsector for the art. 3 tests, with banking and
investment services taken together; `none` = outside the financial sector of art. 2 f). -/
def subsectorOf (k : EntityKind) : Option Subsector :=
  if inInsurance k then some .insurance
  else if inBanking k || inInvestment k then some .bankingInvestment
  else none

/-- Sociedades and instituições financeiras belong to two subsectors under art. 2 f); harmless because art. 3 n.º 3
joins them. Third-country insurers and reinsurers (b) iii), v) iii)-iv)) are in no subsector. -/
theorem double_membership_and_gaps :
    (inBanking financialCompany && inInvestment financialCompany) = true
    ∧ subsectorOf insurerThirdCountry = none ∧ subsectorOf reinsurerThirdCountry = none
    ∧ subsectorOf reinsuranceSPV = none := by decide

theorem subsectors_disjoint (k : EntityKind) : ¬ (inInsurance k ∧ (inBanking k ∨ inInvestment k)) := by
  cases k <;> decide

/-- Facts relevant to art. 2 g). -/
structure ParentFacts where
  majorityVotes : Bool               -- i) alone or by agreement with other holders
  holdsCapital : Bool
  rightAppointRemoveMajority : Bool  -- ii)
  dominantInfluenceByContract : Bool -- iii)
  appointedMajorityByVotes : Bool    -- iv)
  supervisorsSeeDominantInfluence : Bool -- v) judgment of the supervisory authorities

/-- Source: DL 145/2006 [decreto] art. 2 g) (vigor 2022-02-01). Empresa-mãe: i) or v) alone; ii)-iv) only
together with holding capital in the undertaking. -/
def isParent (f : ParentFacts) : Bool :=
  f.majorityVotes
  || (f.holdsCapital && (f.rightAppointRemoveMajority || f.dominantInfluenceByContract
                          || f.appointedMajorityByVotes))
  || f.supervisorsSeeDominantInfluence

/-- Source: DL 145/2006 [decreto] art. 2 i) (vigor 2022-02-01). Participação: durable link contributing to the
activity (judgment), and always when holding, directly or indirectly, at least 20 % of the votes or of the capital.
Holdings in milli-percent (`Rate`, 20 % = 20000). -/
def isParticipation (durableAndContributing : Bool) (votes capital : Nat) : Bool :=
  durableAndContributing || decide (votes ≥ 20000) || decide (capital ≥ 20000)

theorem participation_presumption (d : Bool) (v c : Nat) (h : v ≥ 20000 ∨ c ≥ 20000) :
    isParticipation d v c = true := by
  unfold isParticipation; rcases h with h | h <;> simp [h]

/-! ## Art. 3 — identification -/

/-- Data of a group for art. 3 (amounts in cents). Financial-sector entities include regulated and unregulated ones. -/
structure GroupData where
  ledByEURegulated : Bool
  /-- art. 3 n.º 1 a): the head is parent of / holds a participation in / is group-linked to a financial entity. -/
  headLinkedToFinEntity : Bool
  euRegulatedSubsidiary : Bool
  balGroup : Nat
  balIns : Nat
  balBI : Nat
  solvIns : Nat
  solvBI : Nat
  hasInsEntity : Bool
  hasBIEntity : Bool
  /-- art. 2 q) has no tie rule. -/
  tieSmaller : Subsector

namespace GroupData

def balFin (g : GroupData) : Nat := g.balIns + g.balBI
def solvFin (g : GroupData) : Nat := g.solvIns + g.solvBI
def bal (g : GroupData) : Subsector → Nat
  | .insurance => g.balIns
  | .bankingInvestment => g.balBI
def solv (g : GroupData) : Subsector → Nat
  | .insurance => g.solvIns
  | .bankingInvestment => g.solvBI

/-- Source: DL 145/2006 [decreto] art. 3 n.º 2 b) i) (vigor 2014-06-25). Numerator of the average of the balance
ratio and the solvency ratio of subsector `s`, over the common denominator `avgDen`. -/
def avgNum (g : GroupData) (s : Subsector) : Nat := g.bal s * g.solvFin + g.solv s * g.balFin

/-- Source: DL 145/2006 [decreto] art. 3 n.º 2 b) i) (vigor 2014-06-25). Common denominator of the average. -/
def avgDen (g : GroupData) : Nat := 2 * g.balFin * g.solvFin

/-- The average ratio of `s` exceeds `pct` %. -/
def avgExceeds (g : GroupData) (s : Subsector) (pct : Nat) : Bool := decide (100 * g.avgNum s > pct * g.avgDen)

/-- Source: DL 145/2006 [decreto] art. 2 q) (vigor 2022-02-01). Subsector financeiro de menor dimensão: lowest
average ratio (banking and investment together). -/
def smaller (g : GroupData) : Subsector :=
  if g.avgNum .insurance < g.avgNum .bankingInvestment then .insurance
  else if g.avgNum .bankingInvestment < g.avgNum .insurance then .bankingInvestment
  else g.tieSmaller

/-- Source: DL 145/2006 [decreto] art. 2 r) (vigor 2022-02-01). Subsector financeiro de maior dimensão. -/
def larger (g : GroupData) : Subsector :=
  match g.smaller with
  | .insurance => .bankingInvestment
  | .bankingInvestment => .insurance

end GroupData

open GroupData

/-- Thresholds of art. 3 (percent, percent, cents). -/
structure Thresholds where
  finShare : Nat
  avg : Nat
  smallBal : Nat

/-- Source: DL 145/2006 [decreto] art. 3 n.º 1 b), n.º 2 b) i)-ii) (vigor 2014-06-25). 40 %, 10 %, 6 mil milhões
de euros. -/
def statutory : Thresholds := ⟨40, 10, 600000000000⟩

/-- Source: DL 145/2006 [decreto] art. 4 n.º 3-4 (vigor 2014-06-25). 35 %, 8 %, 5 mil milhões de euros. -/
def transitional : Thresholds := ⟨35, 8, 500000000000⟩

/-- Source: DL 145/2006 [decreto] art. 3 n.º 1 (vigor 2014-06-25). a) EU-regulated head linked to a financial
entity; b) otherwise an EU-regulated subsidiary and financial-sector balance share above `finShare` %. -/
def cond1With (finShareOk : Bool) (g : GroupData) : Bool :=
  (g.ledByEURegulated && g.headLinkedToFinEntity)
  || (!g.ledByEURegulated && g.euRegulatedSubsidiary && finShareOk)

def finShareExceeds (g : GroupData) (pct : Nat) : Bool := decide (100 * g.balFin > pct * g.balGroup)

/-- Source: DL 145/2006 [decreto] art. 3 n.º 2 b) i) (vigor 2014-06-25). Average criterion, for each subsector. -/
def avgCriterion (g : GroupData) (pct : Nat) : Bool :=
  g.avgExceeds .insurance pct && g.avgExceeds .bankingInvestment pct

/-- Source: DL 145/2006 [decreto] art. 3 n.º 2 b) ii) (vigor 2014-06-25). Balance of the smaller subsector. -/
def sizeCriterion (g : GroupData) (amount : Nat) : Bool := decide (g.bal g.smaller > amount)

/-- Source: DL 145/2006 [decreto] art. 3 n.º 1-3 (vigor 2014-06-25). Conglomerado financeiro under the statutory
thresholds: n.º 1 and, cumulatively, n.º 2 a) and b). -/
def isConglomerate (g : GroupData) : Bool :=
  cond1With (finShareExceeds g statutory.finShare) g
  && g.hasInsEntity && g.hasBIEntity
  && (avgCriterion g statutory.avg || sizeCriterion g statutory.smallBal)

/-- Source: DL 145/2006 [decreto] art. 3 n.º 5 (vigor 2014-06-25). UCITS / AIF management companies: their own
subsector if exclusively in one, otherwise the smaller subsector. -/
def managementCompanySubsector (exclusive : Option Subsector) (g : GroupData) : Subsector :=
  exclusive.getD g.smaller

/-- The "each subsector" test of art. 3 n.º 2 b) i) is the test on the smaller subsector of art. 2 q). -/
theorem avgCriterion_iff_smaller (g : GroupData) (pct : Nat) :
    avgCriterion g pct = g.avgExceeds g.smaller pct := by
  unfold avgCriterion GroupData.smaller GroupData.avgExceeds
  by_cases h1 : g.avgNum .insurance < g.avgNum .bankingInvestment
  · simp only [h1, if_true]
    by_cases h : 100 * g.avgNum .insurance > pct * g.avgDen <;> simp [h] <;> omega
  · by_cases h2 : g.avgNum .bankingInvestment < g.avgNum .insurance
    · simp only [h1, h2, if_true, if_false]
      by_cases h : 100 * g.avgNum .bankingInvestment > pct * g.avgDen <;> simp [h] <;> omega
    · have he : g.avgNum .insurance = g.avgNum .bankingInvestment := by omega
      simp only [h1, h2, if_false]
      cases g.tieSmaller <;> simp [he]

/-- The subsector tested in art. 3 n.º 2 b) ii) (smallest average) can have the larger balance sheet: insurance
with 60 % of the balance but 10 % of solvency requirements is the "smaller" subsector. -/
theorem smaller_by_average_not_by_balance :
    let g : GroupData := ⟨false, false, true, 100, 60, 40, 10, 90, true, true, .insurance⟩
    g.smaller = .insurance ∧ g.balIns > g.balBI := by decide

/-! ## Art. 4 — special rules -/

/-- Source: DL 145/2006 [decreto] art. 4 n.º 1 a) (vigor 2014-06-25). Exclusion of an entity from the ratios by
common agreement, in the cases of art. 12 n.º 1 (third country with legal obstacles to information, negligible
interest, inclusion inappropriate or misleading: an input), unless the entity moved from a Member State to a third
country and there is evidence the move was to avoid regulation. -/
def canExcludeFromRatios (agreement art12Case movedToThirdCountry evidenceOfEvasion : Bool) : Bool :=
  agreement && art12Case && !(movedToThirdCountry && evidenceOfEvasion)

/-- Source: DL 145/2006 [decreto] art. 4 n.º 1 b) (vigor 2014-06-25). The art. 3 n.º 1 b) / n.º 2 b) i) thresholds
met in three consecutive years ending in `y` (may be taken into account; ignored on significant structural change). -/
def metThreeConsecutiveYears (met : Nat → Bool) (y : Nat) (structuralChange : Bool) : Bool :=
  !structuralChange && met y && met (y - 1) && met (y - 2)

inductive Art4Decision
  | excludeEntity      -- n.º 1 a)
  | threeYears         -- n.º 1 b)
  | replaceCriterion   -- n.º 1 c)
  | excludeParticipations -- n.º 1 d)
  deriving DecidableEq

/-- Source: DL 145/2006 [decreto] art. 4 n.º 2 (vigor 2014-06-25). For a conglomerate identified under art. 3 n.º 1
b) and n.º 2 b) i), decisions a) and b) are taken on a proposal of the coordinator. -/
def needsCoordinatorProposal (g : GroupData) (d : Art4Decision) : Bool :=
  (!g.ledByEURegulated && g.euRegulatedSubsidiary && finShareExceeds g statutory.finShare
    && avgCriterion g statutory.avg)
  && (d == .excludeEntity || d == .threeYears)

/-- Transitional status (art. 4 n.º 3-5). -/
structure TransitionalStatus where
  alreadySupervised : Bool
  withinThreeYears : Bool
  /-- n.º 5: coordinator, with agreement of the other relevant authorities, lifted the lower limits. -/
  lowerLimitsLifted : Bool

/-- Source: DL 145/2006 [decreto] art. 4 n.º 3-5 (vigor 2014-06-25). The lower limits are available. -/
def TransitionalStatus.on (st : TransitionalStatus) : Bool :=
  st.alreadySupervised && st.withinThreeYears && !st.lowerLimitsLifted

/-- Source: DL 145/2006 [decreto] art. 4 n.º 3 (vigor 2014-06-25). Ratio test `num/den` against `hi` %, replaced by
`lo` % when transitional and the ratio is "inferior" to `hi` %. -/
def ratioPasses (on : Bool) (hi lo num den : Nat) : Bool :=
  if on && 100 * num < hi * den then decide (100 * num > lo * den) else decide (100 * num > hi * den)

/-- Source: DL 145/2006 [decreto] art. 4 n.º 4 (vigor 2014-06-25). Amount test against `hi`, replaced by `lo` when
transitional and the amount is "inferior" to `hi`. -/
def amountPasses (on : Bool) (hi lo x : Nat) : Bool :=
  if on && x < hi then decide (x > lo) else decide (x > hi)

/-- Source: DL 145/2006 [decreto] art. 3 n.º 1-3, art. 4 n.º 3-5 (vigor 2014-06-25). Identification with the
transitional thresholds of art. 4 applied literally. -/
def isConglomerateArt4 (st : TransitionalStatus) (g : GroupData) : Bool :=
  cond1With (ratioPasses st.on 40 35 g.balFin g.balGroup) g
  && g.hasInsEntity && g.hasBIEntity
  && ((ratioPasses st.on 10 8 (g.avgNum .insurance) g.avgDen
        && ratioPasses st.on 10 8 (g.avgNum .bankingInvestment) g.avgDen)
      || amountPasses st.on 600000000000 500000000000 (g.bal g.smaller))

/-- Finding that depends on the reading: if «inferiores» in art. 4 n.º 3 is strict, at exactly 40 %
the share test fails under the transitional regime, while 39 % passes. No defect if the purpose of
n.º 3 extends the lower limit to the exact value. -/
theorem finShare_gap_at_40 (num den : Nat) :
    (100 * num = 40 * den → ratioPasses true 40 35 num den = false)
    ∧ (35 * den < 100 * num → 100 * num < 40 * den → ratioPasses true 40 35 num den = true) := by
  unfold ratioPasses
  constructor
  · intro h; simp [h]
  · intro h1 h2; simp [h1, h2]

/-- The same for the average, at exactly 10 % (art. 4 n.º 3), on the strict reading. -/
theorem avg_gap_at_10 (num den : Nat) :
    (100 * num = 10 * den → ratioPasses true 10 8 num den = false)
    ∧ (8 * den < 100 * num → 100 * num < 10 * den → ratioPasses true 10 8 num den = true) := by
  unfold ratioPasses
  constructor
  · intro h; simp [h]
  · intro h1 h2; simp [h1, h2]

/-- The same for the smaller subsector, at exactly 6 000 M€ (art. 4 n.º 4), on the strict
reading. -/
theorem size_gap_at_6bn :
    amountPasses true 600000000000 500000000000 600000000000 = false
    ∧ amountPasses true 600000000000 500000000000 599999999999 = true := by decide

/-- A whole group, on the strict reading: a supervised conglomerate with financial-sector share 39 %
keeps its status, one with 40 % loses it (all else equal; insurance and banking 50/50, smaller
subsector 500 M€). -/
theorem transitional_not_monotone :
    let st : TransitionalStatus := ⟨true, true, false⟩
    let g39 : GroupData := ⟨false, false, true, 256410256410, 50000000000, 50000000000, 1, 1, true, true, .insurance⟩
    let g40 : GroupData := ⟨false, false, true, 250000000000, 50000000000, 50000000000, 1, 1, true, true, .insurance⟩
    isConglomerateArt4 st g39 = true ∧ isConglomerateArt4 st g40 = false := by decide

/-- Without the transitional regime the art. 4 test is the art. 3 test. -/
theorem art4_off_is_art3 (st : TransitionalStatus) (g : GroupData) (h : st.on = false) :
    isConglomerateArt4 st g = isConglomerate g := by
  simp [isConglomerateArt4, isConglomerate, ratioPasses, amountPasses, h, finShareExceeds, avgCriterion,
    sizeCriterion, GroupData.avgExceeds, statutory]

/-! ## Art. 5 — waivers -/

/-- Source: DL 145/2006 [decreto] art. 5 n.º 1 (vigor 2014-06-25). Size criterion met, average criterion not
reached; `strictBelow` selects reading B (some subsector strictly below 10 %) instead of reading A (art. 3 n.º 2
b) i) fails). -/
def waiverN1 (strictBelow : Bool) (g : GroupData) : Bool :=
  sizeCriterion g statutory.smallBal
  && (if strictBelow then
        decide (100 * g.avgNum .insurance < 10 * g.avgDen)
        || decide (100 * g.avgNum .bankingInvestment < 10 * g.avgDen)
      else !avgCriterion g statutory.avg)

/-- Source: DL 145/2006 [decreto] art. 5 n.º 2 (vigor 2014-06-25). Average criterion met, smaller subsector not
above 6 000 M€. -/
def waiverN2 (g : GroupData) : Bool :=
  avgCriterion g statutory.avg && !sizeCriterion g statutory.smallBal

/-- Source: DL 145/2006 [decreto] art. 5 n.º 1-2 (vigor 2014-06-25). The relevant authorities may (common
agreement, judgment) not treat the group as a conglomerate or not apply the listed rules. -/
def waiverAvailable (strictBelow : Bool) (g : GroupData) : Bool := waiverN1 strictBelow g || waiverN2 g

/-- Under reading A a waiver is possible exactly when one, and only one, significance criterion is met. -/
theorem waiver_iff_exactly_one (g : GroupData) :
    waiverAvailable false g = (avgCriterion g statutory.avg != sizeCriterion g statutory.smallBal) := by
  unfold waiverAvailable waiverN1 waiverN2
  cases avgCriterion g statutory.avg <;> cases sizeCriterion g statutory.smallBal <;> rfl

/-- Insurance at exactly 10 % average (balance 7 000 M€ > 6 000 M€): reading A allows a waiver, reading B not. -/
theorem art5_readings_differ :
    let g : GroupData := ⟨true, true, false, 7000000000000, 700000000000, 6300000000000, 10, 90, true, true,
      .insurance⟩
    waiverAvailable false g = true ∧ waiverAvailable true g = false := by decide

/-! ## Art. 13 — risk concentration and intragroup operations -/

/-- Source: DL 145/2006 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Intragroup operation exceeding 5 % of the total
own-funds requirements of the conglomerate; `strict` = "exceda" (>), otherwise "pelo menos" (≥). -/
def significantStatutory (strict : Bool) (value ownFundsReq : Nat) : Bool :=
  if strict then decide (100 * value > 5 * ownFundsReq) else decide (100 * value ≥ 5 * ownFundsReq)

/-- Source: DL 145/2006 [decreto] art. 13 n.º 1 b), n.º 2 (vigor 1900-01-01). Significant under the statutory 5 %
or the coordinator's threshold (an amount based on own funds and/or technical provisions), if one was set. -/
def significantIntragroup (strict : Bool) (coordThreshold : Option Nat) (value ownFundsReq : Nat) : Bool :=
  significantStatutory strict value ownFundsReq
  || match coordThreshold with
     | some t => decide (value > t)
     | none => false

theorem art13_readings_differ :
    significantStatutory true 5 100 = false ∧ significantStatutory false 5 100 = true := by decide

/-- The readings differ only at exactly 5 %. -/
theorem art13_readings_agree_off_boundary (v r : Nat) (h : 100 * v ≠ 5 * r) :
    significantStatutory true v r = significantStatutory false v r := by
  unfold significantStatutory
  by_cases h1 : 100 * v > 5 * r
  · simp [h1, Nat.le_of_lt h1]
  · have : ¬ (100 * v ≥ 5 * r) := by omega
    simp [h1, this]

/-- Source: DL 145/2006 [decreto] art. 13 n.º 5 (vigor 1900-01-01). When headed by a companhia financeira mista,
the sectoral concentration / intragroup rules of the larger subsector, if any, apply to the whole financial sector. -/
def sectoralRulesForWholeSector (headedByMFHC largerHasRules : Bool) (g : GroupData) : Option Subsector :=
  if headedByMFHC && largerHasRules then some g.larger else none

/-! ## Art. 14 — reporting -/

/-- Source: DL 145/2006 [decreto] art. 14 n.º 2-3 (vigor 1900-01-01). End of semester `h` (1 or 2) of year `y`. -/
def semesterEnd (y : Nat) (second : Bool) : Date := if second then ⟨y, 12, 31⟩ else ⟨y, 6, 30⟩

/-- Source: DL 145/2006 [decreto] art. 14 n.º 2-4 (vigor 1900-01-01). Deadline: 60 days after the semester end
(capital adequacy, risk concentration, intragroup operations), unless the coordinator set another date. -/
def reportDeadline (coordinatorDate : Option Date) (y : Nat) (second : Bool) : Date :=
  coordinatorDate.getD ((semesterEnd y second).addDays 60)

theorem deadlines_2026_2027 :
    reportDeadline none 2026 false = ⟨2026, 8, 29⟩
    ∧ reportDeadline none 2026 true = ⟨2027, 3, 1⟩
    ∧ reportDeadline none 2027 true = ⟨2028, 2, 29⟩ := by decide +kernel

inductive Submitter
  | euRegulatedHead
  | mixedFinancialHoldingCompany
  | entityIdentifiedByCoordinator
  deriving DecidableEq, Repr

/-- Source: DL 145/2006 [decreto] art. 14 n.º 5 (vigor 1900-01-01). Who submits: the EU-regulated entity heading
the conglomerate; failing it, the companhia financeira mista or the regulated entity identified by the coordinator
(the text leaves the choice between these two open: `preferMFHC` input). -/
def submitter (hasEURegulatedHead hasMFHC preferMFHC : Bool) : Submitter :=
  if hasEURegulatedHead then .euRegulatedHead
  else if hasMFHC && preferMFHC then .mixedFinancialHoldingCompany
  else .entityIdentifiedByCoordinator

/-! ## Art. 16 — internal control -/

/-- Source: DL 145/2006 [decreto] art. 16 n.º 3 (vigor 2014-06-25). Reference date of the structure report sent in
year `y`: 31 December of the previous year. -/
def structureReportReference (y : Nat) : Date := ⟨y - 1, 12, 31⟩

/-- Source: DL 145/2006 [decreto] art. 16 n.º 3 (vigor 2014-06-25). At least one report per year with the right
reference date, by an entity subject to supplementary supervision. Reports are (sent, reference) pairs. -/
def structureReportCompliant (subject : Bool) (reports : List (Date × Date)) (y : Nat) : Bool :=
  !subject || reports.any (fun r => r.1.y == y && r.2 == structureReportReference y)

/-- Source: DL 145/2006 [decreto] art. 16 n.º 4 (vigor 2014-06-25). Regulated entities publish a description of
the legal, organisational and governance structure every year (directly or by reference). -/
def publicationCompliant (regulated : Bool) (published : Nat → Bool) (y : Nat) : Bool :=
  !regulated || published y

/-! ## Art. 38 — entry into force -/

/-- Source: DL 145/2006 [decreto] art. 38 (vigor 1900-01-01). 15 days after publication (2006-07-31). -/
def entryIntoForce : Date := Date.addDays ⟨2006, 7, 31⟩ 15

theorem entryIntoForce_eq : entryIntoForce = ⟨2006, 8, 15⟩ := by decide +kernel

end Law.Acts.DL_145_2006.P007
