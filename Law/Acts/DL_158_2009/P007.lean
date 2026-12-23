import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 158/2009 (Sistema de Normalização Contabilística), batch 007

## Articles formalized
* [decreto] 2: the 20 % presumption of significant influence (n.º 1 e)), the 75 % presumption that the net
  turnover is not by itself significant and the resulting addition of other operating income (n.º 2), and the
  choice of "rédito" for arts. 11.º-A to 11.º-C (n.º 3).
* [decreto] 6: the subsidiary tests of n.º 1 a) and b) i)-v), with the vote arithmetic of n.ºs 2-4 (aggregation,
  deductions, treasury-share deduction from the denominator) and the n.º 5 bar on b) iv).
* [decreto] 7: the exemptions from consolidated statements (small group, intermediate parent with the 100 % / 90 %
  tests and the six-month request window, conditions of n.º 4, n.º 5 bar, n.º 6 immaterial / excludable
  subsidiaries, n.º 7 non-profit sector, n.º 8 extension).
* [decreto] 9-B: small / medium / large groups, the "two of three limits" test, the 20 % uplift of n.º 4 and the
  two-period hysteresis of n.º 5 (which operates through art. 9.º-A, read in this session and encoded locally).
* [decreto] 10: the SNC exemption of individual traders (three-year average ≤ 200 000 €) and of non-profit entities
  (≤ 150 000 € in each of the two prior periods, with the two exceptions), annualized estimate in the first period,
  cash-basis accounts, and cessation from the following period.
* [decreto] 11-A, 11-B: the 750 000 000 € two-period entry test and exit test of the income-tax information report,
  the n.º 2 exemptions of 11-A and the fallback report + declaration of 11-B n.º 2.
* [decreto] 11-D: exemption of the subsidiary when the non-EU parent publishes a coherent report, and the
  anti-avoidance rule of n.º 2.
* [decreto] 11-F: temporary omissions (conditions, the never-omittable non-cooperative jurisdictions, five-year
  disclosure deadline).
* [decreto] 11-G: 12-month publication deadline, website, language and five-year accessibility.
* [decreto] 12: permanent inventory obligation, the micro-entity and activity exemptions, the 300 000 € / 10 % and
  300 000 € / 20 % tests, and the n.ºs 6-7 loss and regain rules.
* [decreto] 14: the 1 500 € - 30 000 € coima frames, halving for negligence, and the 60 / 40 split of the proceeds.

## Modelling choices and readings
* Money in `Nat` cents; percentages compared by cross-multiplication (exact). "Ultrapassar" / "superior a" are strict,
  "não exceda" / "igual ou superior" as written.
* Judgment facts (control "demonstrado", material relevance, "prejudicar gravemente", the n.º 2 anti-avoidance purpose
  of 11-D, the n.º 6 graduation factors of 14) are `Bool` inputs.
* Periods of months/years are added with `addMonths` (day clamped to the end of the target month); the statute does
  not say how a 29 February start is counted.
* 11-A / 11-B: n.º 1 is read as the entry test and n.º 3 as the exit test, giving a hysteresis band: an entity already
  subject stays subject while revenue is ≥ 750 M€ in one of the two periods (`cbcr_hysteresis_mixed_case`). This is a
  coherent design, not a finding.
* 7 n.º 7: "dois dos três limites referidos no artigo 9.º-B" does not say which of the two sets in 9-B (small-group or
  medium-group limits). By parallel with n.º 1 the model takes the small-group set; the medium reading is also
  encoded and `nonprofit_limit_readings_differ` gives a case where the result changes. Noted, not claimed as a finding.
* 9-B n.º 4: the uplift needs both a) and b) ("e"); it applies to balance-sheet total and turnover, not to employees.
* 12 n.º 2 refers to art. 9 n.º 1 (micro-entities); the micro status is an input here.
* 14 n.º 7 (competence), n.º 9 (subsidiary RGCO) carry no computation; n.º 6 factors are inputs to the graduation,
  which is left to the authority inside the frame.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
* 6 n.º 1 b) v) vs b) i): depends on the reading. Subalínea i) lets the parent rebut control
  («excepto se for demonstrado que esses direitos não conferem o controlo»); v) covers whoever has
  the majority «por si só ou por força de um acordo com outros titulares do capital desta entidade»,
  with no rebuttal, and n.ºs 2 and 4 apply the same vote arithmetic to both.
  - «por si só» in v) covers the parent's own majority: the rebuttal in i) never changes the outcome
    (`rebuttal_in_b_i_is_ineffective`);
  - i) is the special rule for the parent's own majority, and v) is left for the one obtained by
    agreement: the rebuttal has effect. No defect. No theorem encodes this reading.
* 7 n.º 3 vs n.º 5: n.º 3 extends the intermediate-parent exemption to a parent that is "uma entidade de interesse
  público", but n.º 5 removes every exemption of n.ºs 1-4 "caso uma das entidades a consolidar seja ... uma entidade de
  interesse público". Whether the two collide depends on the reading of "entidades a consolidar":
  - with the parent included (art. 2 n.º 1 b), art. 6 n.º 1: the group consists of the parent and
    its subsidiaries), an EIP parent can never use n.º 3, and its "incluindo" has no effect
    (`eip_intermediate_parent_never_exempt`);
  - with only the subsidiaries, an EIP parent can use n.º 3 and there is no defect
    (`eip_readings_differ`).
* 12 n.º 7 is written the wrong way round: the dispensation comes back for those «em relação às
  quais deixem de se verificar, durante dois períodos consecutivos, os requisitos estabelecidos para
  a concessão da dispensa», where it can only mean that the requirements are met again. Under n.º 6
  whoever exceeds the limits loses the dispensation, and n.º 7 is about those who «podem voltar a
  beneficiar» from it. Only the wording is claimed. The theorems compute the literal text, which
  nobody would defend: the two never both apply (`regain_readings_disjoint`), and the literal one
  would keep the dispensation of an entity that exceeds the limits in every period
  (`exemptInTPlus2_readings_differ_if_never_met`).

## Left out
* The definitions of art. 2 n.º 1 a)-d), f)-m) without a numeric criterion are used only as Boolean inputs.
* 6 n.ºs 6-7 (non-profit control assessed "casuisticamente") are a judgment input.
-/

namespace Law.Acts.DL_158_2009.P007

open Law
open Law.Prazos (mesesAntes)

/-- Euros to cents. -/
def eur (x : Nat) : Nat := x * 100

/-- Add `k` months to a date, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let mm := (t.m - 1) + k
  let y := t.y + mm / 12
  let m := mm % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 2 — definitions with a numeric criterion -/

/-- Source: DL 158/2009 [decreto] art. 2 n.º 1 e) (vigor 2023-08-24). Associated company: a participation plus
significant influence, presumed when the holder has ≥ 20 % of the voting rights (presumption rebuttable). -/
def isAssociate (hasParticipation influenceShown rebutted : Bool) (votesHeld totalVotes : Nat) : Bool :=
  hasParticipation && (influenceShown || (100 * votesHeld ≥ 20 * totalVotes && !rebutted))

/-- Source: DL 158/2009 [decreto] art. 2 n.º 2 (vigor 2023-08-24). Net turnover is presumed not by itself significant
when below 75 % of total income; it may also be judged not significant. -/
def turnoverNotSignificant (nvn totalIncome : Nat) (judgedNotSignificant : Bool) : Bool :=
  decide (100 * nvn < 75 * totalIncome) || judgedNotSignificant

/-- Source: DL 158/2009 [decreto] art. 2 n.º 2 (vigor 2023-08-24). Turnover for the decree: other operating income
from third-party transactions is added when the turnover is not by itself significant. -/
def adjustedTurnover (nvn totalIncome otherOperatingThirdParty : Nat) (judged : Bool) : Nat :=
  if turnoverNotSignificant nvn totalIncome judged then nvn + otherOperatingThirdParty else nvn

/-- Source: DL 158/2009 [decreto] art. 2 n.º 3 (vigor 2023-08-24). "Rédito" for arts. 11-A to 11-C: the adjusted
turnover for non-IAS entities, the framework's revenue for entities applying IAS (Reg. 1606/2002). -/
def redito (appliesIAS : Bool) (adjTurnover iasRevenue : Nat) : Nat :=
  if appliesIAS then iasRevenue else adjTurnover

theorem adjusted_turnover_ge (n t o : Nat) (j : Bool) : adjustedTurnover n t o j ≥ n := by
  unfold adjustedTurnover; split <;> omega

/-! ## Art. 6 — subsidiaries to consolidate -/

/-- Vote positions relative to one entity. -/
structure Votes where
  parent : Nat          -- votes held by the parent
  subsidiaries : Nat    -- held by other subsidiaries of the parent and their subsidiaries
  nominees : Nat        -- held by persons acting in their own name on the parent's / subsidiaries' account
  heldForOthers : Nat   -- n.º 3 a): held on account of a non-group entity
  pledgedExcluded : Nat -- n.º 3 b): held as collateral, exercised on the pledgor's instructions / interest
  agreed : Nat          -- votes controlled under an agreement with other holders (b) v))
  total : Nat           -- all votes of the entity's capital holders
  treasury : Nat        -- n.º 4: votes on shares held by the entity itself, its subsidiaries or their nominees

/-- Source: DL 158/2009 [decreto] art. 6 n.º 2, n.º 3 (vigor 1900-01-01). Votes counted for the parent: aggregated
group and nominee votes minus those held for others and those held as collateral. -/
def countedVotes (v : Votes) : Nat :=
  v.parent + v.subsidiaries + v.nominees - v.heldForOthers - v.pledgedExcluded

/-- Source: DL 158/2009 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Denominator for b) i), iv), v): total votes minus
the entity's own (treasury) votes. -/
def adjustedTotal (v : Votes) : Nat := v.total - v.treasury

/-- Facts of art. 6 n.º 1 that are not vote counts. -/
structure ControlFacts where
  dominantInfluenceOrControl : Bool  -- a) i)
  unifiedManagement : Bool           -- a) ii)
  holdsCapital : Bool                -- b) chapeau
  controlRebutted : Bool             -- b) i) exception
  rightToAppointBoardMajority : Bool -- b) ii)
  contractualDominance : Bool        -- b) iii)
  boardMajorityByOwnVotes : Bool     -- b) iv): majority of the board in office designated exclusively via its votes
  thirdPartyHasBiToBiii : Bool       -- n.º 5

/-- Source: DL 158/2009 [decreto] art. 6 n.º 1 b) i) (vigor 1900-01-01). Majority of votes unless control rebutted. -/
def testBi (v : Votes) (f : ControlFacts) : Bool :=
  decide (2 * countedVotes v > adjustedTotal v) && !f.controlRebutted

/-- Source: DL 158/2009 [decreto] art. 6 n.º 1 b) iv), n.º 5 (vigor 1900-01-01). ≥ 20 % of votes plus a board majority
designated exclusively via those votes, unless a third party has the rights of b) i)-iii). -/
def testBiv (v : Votes) (f : ControlFacts) : Bool :=
  decide (100 * countedVotes v ≥ 20 * adjustedTotal v) && f.boardMajorityByOwnVotes && !f.thirdPartyHasBiToBiii

/-- Source: DL 158/2009 [decreto] art. 6 n.º 1 b) v) (vigor 1900-01-01). Majority of votes alone or under an
agreement with other holders. -/
def testBv (v : Votes) : Bool :=
  decide (2 * countedVotes v > adjustedTotal v) || decide (2 * (countedVotes v + v.agreed) > adjustedTotal v)

/-- Source: DL 158/2009 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The entity is a subsidiary to be consolidated. -/
def mustConsolidate (v : Votes) (f : ControlFacts) : Bool :=
  f.dominantInfluenceOrControl || f.unifiedManagement ||
  (f.holdsCapital && (testBi v f || f.rightToAppointBoardMajority || f.contractualDominance ||
    testBiv v f || testBv v))

/-- Finding that depends on the reading: if b) v) also covers the majority held «por si só», as
`testBv` encodes it, the rebuttal in b) i) never changes the outcome. If b) i) is the special rule
for that majority, the rebuttal has effect; no theorem encodes that reading. -/
theorem rebuttal_in_b_i_is_ineffective (v : Votes) (f : ControlFacts) :
    mustConsolidate v { f with controlRebutted := true } = mustConsolidate v { f with controlRebutted := false } := by
  unfold mustConsolidate testBi testBiv testBv
  cases h : decide (2 * countedVotes v > adjustedTotal v) <;> simp

/-- Deducting treasury votes (n.º 4) never makes a majority harder to reach. -/
theorem treasury_deduction_helps (v : Votes) (h : 2 * countedVotes v > v.total) :
    2 * countedVotes v > adjustedTotal v := by
  unfold adjustedTotal; omega

/-! ## Art. 9-B — group size -/

/-- Source: DL 158/2009 [decreto] art. 9-B n.º 1, n.º 2 (vigor 2025-12-06). Limits (cents, cents, employees). -/
structure Limits where
  balance : Nat
  turnover : Nat
  employees : Nat
  deriving DecidableEq

/-- Source: DL 158/2009 [decreto] art. 9-B n.º 1 (vigor 2025-12-06). Small-group limits: 7 500 000 €, 15 000 000 €, 50. -/
def smallLimits : Limits := ⟨eur 7500000, eur 15000000, 50⟩

/-- Source: DL 158/2009 [decreto] art. 9-B n.º 2 (vigor 2025-12-06). Medium-group limits: 25 000 000 €, 50 000 000 €, 250. -/
def mediumLimits : Limits := ⟨eur 25000000, eur 50000000, 250⟩

/-- Source: DL 158/2009 [decreto] art. 9-B n.º 4 (vigor 2025-12-06). Balance and turnover limits +20 % when
participations are not offset against capital and reserves AND intra-group items are not eliminated. -/
def uplift (l : Limits) (notOffset notEliminated : Bool) : Limits :=
  if notOffset && notEliminated then ⟨l.balance * 120 / 100, l.turnover * 120 / 100, l.employees⟩ else l

/-- Consolidated figures at the parent's balance-sheet date. -/
structure Figures where
  balance : Nat
  turnover : Nat
  employees : Nat

/-- Source: DL 158/2009 [decreto] art. 9-B n.º 1, n.º 2, n.º 3 (vigor 2025-12-06). Exceeds at least two of three limits. -/
def exceedsTwo (x : Figures) (l : Limits) : Bool :=
  ((if x.balance > l.balance then 1 else 0) + (if x.turnover > l.turnover then 1 else 0) +
    (if x.employees > l.employees then 1 else 0) : Nat) ≥ 2

inductive GroupSize | small | medium | large
  deriving DecidableEq, Repr

/-- Source: DL 158/2009 [decreto] art. 9-B n.º 1, n.º 2, n.º 3, n.º 4 (vigor 2025-12-06). Group size in one period. -/
def groupSize (x : Figures) (notOffset notEliminated : Bool) : GroupSize :=
  if !exceedsTwo x (uplift smallLimits notOffset notEliminated) then .small
  else if !exceedsTwo x (uplift mediumLimits notOffset notEliminated) then .medium
  else .large

/-- Source: DL 158/2009 [decreto] art. 9-A a) b) (vigor 1900-01-01), applied through art. 9-B n.º 5. A category is
lost after two consecutive prior periods exceeding two of three limits, and regained after two consecutive prior
periods not exceeding them. -/
def keepsCategory (wasInCategory exceededPrev2 exceededPrev1 : Bool) : Bool :=
  if wasInCategory then !(exceededPrev2 && exceededPrev1) else (!exceededPrev2 && !exceededPrev1)

/-- Source: DL 158/2009 [decreto] art. 9-B n.º 1, n.º 5 (vigor 2025-12-06). Small-group status with hysteresis. -/
def isSmallGroup (wasSmall : Bool) (prev2 prev1 : Figures) (notOffset notEliminated : Bool) : Bool :=
  keepsCategory wasSmall (exceedsTwo prev2 (uplift smallLimits notOffset notEliminated))
    (exceedsTwo prev1 (uplift smallLimits notOffset notEliminated))

/-- The 20 % uplift yields exactly 9 M€ / 18 M€ (small) and 30 M€ / 60 M€ (medium); employees unchanged. -/
theorem uplift_values :
    uplift smallLimits true true = ⟨eur 9000000, eur 18000000, 50⟩ ∧
    uplift mediumLimits true true = ⟨eur 30000000, eur 60000000, 250⟩ := by decide

/-- One period above the small-group limits does not cost the category. -/
theorem one_bad_period_keeps_small : keepsCategory true true false = true ∧
    keepsCategory true false true = true := by decide

/-- Exactly at the limits is not "ultrapassar": a group at 7,5 M€ / 15 M€ / 50 is small. -/
theorem at_limits_small : groupSize ⟨eur 7500000, eur 15000000, 50⟩ false false = .small := by decide

/-! ## Art. 7 — exemptions from consolidated statements -/

/-- Facts for the intermediate-parent exemption (n.ºs 3-4). -/
structure IntermediateParent where
  isSubsidiary : Bool
  eipUnderDL225Art2a : Bool       -- the exception "salvo quando esteja abrangida pela alínea a) do artigo 2.º"
  ownParentUnderEULaw : Bool
  sharesHeldByParent : Nat
  sharesHeldByOfficersByLaw : Nat -- n.º 3 a): disregarded
  totalShares : Nat
  minorityRequest : Option Date   -- request by the other holders for consolidated statements
  periodEnd : Date
  consolidatedInLargerEUSet : Bool    -- n.º 4 a)
  largerSetAuditedByItsParent : Bool  -- n.º 4 b)
  publishedInPortuguese : Bool        -- n.º 4 c)

/-- Source: DL 158/2009 [decreto] art. 7 n.º 3 b) (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. A minority request blocks the 90 % exemption only if made at
least six months before the end of the period. -/
def requestBlocks (req : Option Date) (periodEnd : Date) : Bool :=
  match req with
  | none => false
  | some r => decide (r ≤ mesesAntes periodEnd 6)

/-- Source: DL 158/2009 [decreto] art. 7 n.º 3, n.º 4 (vigor 1900-01-01). Intermediate-parent exemption before the
n.º 5 bar: 100 % (ignoring officers' qualification shares) or ≥ 90 % without a timely minority request, plus the three
conditions of n.º 4. -/
def intermediateExempt (p : IntermediateParent) : Bool :=
  p.isSubsidiary && !p.eipUnderDL225Art2a && p.ownParentUnderEULaw &&
  (decide (p.sharesHeldByParent + p.sharesHeldByOfficersByLaw ≥ p.totalShares) ||
    (decide (10 * p.sharesHeldByParent ≥ 9 * p.totalShares) && !requestBlocks p.minorityRequest p.periodEnd)) &&
  p.consolidatedInLargerEUSet && p.largerSetAuditedByItsParent && p.publishedInPortuguese

/-- How to read "uma das entidades a consolidar" in n.º 5. -/
inductive N5Reading | parentIncluded | subsidiariesOnly
  deriving DecidableEq

/-- Source: DL 158/2009 [decreto] art. 7 n.º 5 (vigor 1900-01-01). The exemptions of n.ºs 1-4 are barred when an
entity to consolidate is listed (or being admitted) on an EU regulated market or is an EIP. -/
def n5Bars (rd : N5Reading) (parentListedOrEIP subsidiaryListedOrEIP : Bool) : Bool :=
  subsidiaryListedOrEIP || (rd == .parentIncluded && parentListedOrEIP)

/-- Source: DL 158/2009 [decreto] art. 7 n.º 1, n.º 3, n.º 4, n.º 5, n.º 6 (vigor 1900-01-01). Exemption of a
(for-profit) parent: small group or intermediate parent unless barred by n.º 5; or n.º 6 (not subject to n.º 5). -/
def exemptFromConsolidation (rd : N5Reading) (smallGroup : Bool) (p : IntermediateParent)
    (parentListedOrEIP subsidiaryListedOrEIP allSubsImmaterial allSubsExcludable : Bool) : Bool :=
  ((smallGroup || intermediateExempt p) && !n5Bars rd parentListedOrEIP subsidiaryListedOrEIP) ||
  allSubsImmaterial || allSubsExcludable

/-- Finding that depends on the reading: if the parent is itself an entity to consolidate, an EIP
parent never obtains the n.º 3 exemption (nor n.º 1), despite n.º 3 "incluindo uma entidade de
interesse público". If only the subsidiaries count, it can (`eip_readings_differ`). -/
theorem eip_intermediate_parent_never_exempt (s : Bool) (p : IntermediateParent) (sub : Bool) :
    exemptFromConsolidation .parentIncluded s p true sub false false = false := by
  cases s <;> cases sub <;> simp [exemptFromConsolidation, n5Bars]

/-- A sample wholly-owned EIP intermediate parent meeting all n.º 3-4 conditions. -/
def sampleEIP : IntermediateParent :=
  ⟨true, false, true, 100, 0, 100, none, ⟨2025, 12, 31⟩, true, true, true⟩

theorem eip_readings_differ :
    exemptFromConsolidation .subsidiariesOnly false sampleEIP true false false false = true ∧
    exemptFromConsolidation .parentIncluded false sampleEIP true false false false = false := by decide

/-- A minority request made exactly six months before period end blocks; one month later it does not. -/
theorem six_month_window :
    requestBlocks (some ⟨2025, 6, 30⟩) ⟨2025, 12, 31⟩ = true ∧
    requestBlocks (some ⟨2025, 7, 31⟩) ⟨2025, 12, 31⟩ = false := by decide

/-- Request on 31 August for a period that ends on 28 February: the last day was 28 August. -/
example : requestBlocks (some ⟨2025, 8, 31⟩) ⟨2026, 2, 28⟩ = false := by decide

/-- Which limit set n.º 7 refers to. -/
inductive N7Reading | smallSet | mediumSet
  deriving DecidableEq

/-- Source: DL 158/2009 [decreto] art. 7 n.º 7, n.º 8 (vigor 1900-01-01). Non-profit parent: exempt when the set to
consolidate does not exceed two of three 9-B limits (last approved individual statements), or under n.ºs 3-6. -/
def nonprofitExempt (rd : N7Reading) (aggregate : Figures) (viaN3toN6 : Bool) : Bool :=
  !exceedsTwo aggregate (if rd == .smallSet then smallLimits else mediumLimits) || viaN3toN6

theorem nonprofit_limit_readings_differ :
    nonprofitExempt .smallSet ⟨eur 10000000, eur 20000000, 100⟩ false = false ∧
    nonprofitExempt .mediumSet ⟨eur 10000000, eur 20000000, 100⟩ false = true := by decide

/-! ## Art. 10 — exemption from the SNC -/

/-- Source: DL 158/2009 [decreto] art. 10 n.º 1, n.º 3 (vigor 1900-01-01). Individual trader: exempt when the
average net turnover of the last three years is ≤ 200 000 € (first period: annualized estimate). -/
def individualExempt (firstPeriod : Bool) (estimate y1 y2 y3 : Nat) : Bool :=
  if firstPeriod then decide (estimate ≤ eur 200000) else decide (y1 + y2 + y3 ≤ 3 * eur 200000)

/-- Source: DL 158/2009 [decreto] art. 10 n.º 2, n.º 3 (vigor 1900-01-01). Non-profit entity: exempt when turnover
≤ 150 000 € in each of the two prior periods (first period: annualized estimate), unless in a consolidation
perimeter or obliged to present financial statements by law, statute or public funder. -/
def nonprofitSNCExempt (firstPeriod : Bool) (estimate prev1 prev2 : Nat)
    (inPerimeter obligedToPresent : Bool) : Bool :=
  (if firstPeriod then decide (estimate ≤ eur 150000)
   else decide (prev1 ≤ eur 150000) && decide (prev2 ≤ eur 150000)) &&
  !inPerimeter && !obligedToPresent

/-- Source: DL 158/2009 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Exempt non-profit entities that do not opt for the
SNC render cash-basis accounts. -/
def cashBasis (nonprofit exempt optsSNC : Bool) : Bool := nonprofit && exempt && !optsSNC

/-- Source: DL 158/2009 [decreto] art. 10 n.º 5 (vigor 1900-01-01). Once the limits are exceeded in period `t`, the SNC
applies from period `t + 1` inclusive. -/
def sncAppliesFrom (exceededIn : Nat) : Nat := exceededIn + 1

/-- The average test allows one year above 200 000 € if the others compensate. -/
theorem one_year_above_avg_ok : individualExempt false 0 (eur 250000) (eur 150000) (eur 200000) = true := by decide

/-! ## Arts. 11-A, 11-B — income-tax information report -/

/-- Source: DL 158/2009 [decreto] art. 11-A n.º 1, n.º 3 (vigor 2023-08-24). Threshold 750 000 000 €. -/
def cbcrThreshold : Nat := eur 750000000

/-- Source: DL 158/2009 [decreto] art. 11-A n.º 1, n.º 3 (vigor 2023-08-24). Entry when revenue ≥ threshold in the
period and the previous one; exit only when below in both. -/
def cbcrSubject (wasSubject : Bool) (revPrev revNow : Nat) : Bool :=
  if wasSubject then !(decide (revPrev < cbcrThreshold) && decide (revNow < cbcrThreshold))
  else decide (revPrev ≥ cbcrThreshold) && decide (revNow ≥ cbcrThreshold)

/-- Source: DL 158/2009 [decreto] art. 11-A n.º 1, n.º 2 (vigor 2023-08-24). Obligation of an ultimate parent or
standalone undertaking within arts. 3-5: revenue test, unless present only in Portugal or reporting under art. 2 of
DL 157/2014 on all activities. -/
def obligedUnder11A (upeOrStandalone inScope wasSubject : Bool) (revPrev revNow : Nat)
    (onlyPortugal reportsUnderDL157 : Bool) : Bool :=
  upeOrStandalone && inScope && cbcrSubject wasSubject revPrev revNow && !onlyPortugal && !reportsUnderDL157

/-- Source: DL 158/2009 [decreto] art. 11-B n.º 1, n.º 3 (vigor 2023-08-24). Medium or large subsidiary (art. 9) in
scope, controlled by a non-EU ultimate parent meeting the consolidated revenue test. -/
def obligedUnder11B (inScope mediumOrLarge parentNonEU wasSubject : Bool) (revPrev revNow : Nat) : Bool :=
  inScope && mediumOrLarge && parentNonEU && cbcrSubject wasSubject revPrev revNow

/-- What the subsidiary must publish under 11-B n.º 2. -/
structure SubsidiaryOutput where
  fullReport : Bool
  partialReport : Bool
  declaration : Bool
  deriving DecidableEq, Repr

/-- Source: DL 158/2009 [decreto] art. 11-B n.º 2 (vigor 2023-08-24). If the parent's information is not fully
provided after request, a report with the information available plus a declaration. -/
def subsidiaryOutput (obliged parentProvidedAll : Bool) : SubsidiaryOutput :=
  if !obliged then ⟨false, false, false⟩
  else if parentProvidedAll then ⟨true, false, false⟩ else ⟨false, true, true⟩

theorem cbcr_hysteresis_mixed_case :
    cbcrSubject true (cbcrThreshold - 1) cbcrThreshold = true ∧
    cbcrSubject false (cbcrThreshold - 1) cbcrThreshold = false := by decide

/-! ## Art. 11-D — exemption and anti-avoidance -/

/-- Publication facts of the non-EU parent's report. -/
structure ParentReport where
  coherentWith11E : Bool
  freeOfCharge : Bool
  machineReadable : Bool
  onParentWebsite : Bool
  inEUOfficialLanguage : Bool
  balanceDate : Date
  madeAccessibleOn : Date
  identifiesEUSubsidiary : Bool

/-- Source: DL 158/2009 [decreto] art. 11-D n.º 1 (vigor 2023-08-24). Arts. 11-B / 11-C do not apply when the
non-EU parent's report meets all requirements, accessible within 12 months of the balance-sheet date. -/
def exemptUnder11D (r : ParentReport) : Bool :=
  r.coherentWith11E && r.freeOfCharge && r.machineReadable && r.onParentWebsite && r.inEUOfficialLanguage &&
  decide (r.madeAccessibleOn ≤ addMonths r.balanceDate 12) && r.identifiesEUSubsidiary

/-- Source: DL 158/2009 [decreto] art. 11-D n.º 2 (vigor 2023-08-24). Subsidiaries / branches whose only purpose is
to avoid the reporting obligations must publish a report even outside 11-B / 11-C. -/
def mustPublishAntiAvoidance (otherwiseObliged soleAvoidancePurpose : Bool) : Bool :=
  otherwiseObliged || soleAvoidancePurpose

/-! ## Art. 11-F — temporary omissions -/

/-- Source: DL 158/2009 [decreto] art. 11-F n.º 1, n.º 2 (vigor 2023-08-24). An element may be omitted if its
disclosure could seriously prejudice the commercial position, the omission is indicated and reasoned, and it does not
concern a jurisdiction in annex I or II of the EU non-cooperative list. -/
def omissionAllowed (seriousPrejudice indicated reasoned nonCooperativeJurisdiction : Bool) : Bool :=
  seriousPrejudice && indicated && reasoned && !nonCooperativeJurisdiction

/-- Source: DL 158/2009 [decreto] art. 11-F n.º 3 (vigor 2023-08-24). Omitted information must be published within
five years of the initial omission. -/
def omissionDeadline (initialOmission : Date) : Date := addMonths initialOmission 60

def omissionTimely (initialOmission disclosed : Date) : Bool := decide (disclosed ≤ omissionDeadline initialOmission)

theorem non_cooperative_never_omitted (a b c : Bool) : omissionAllowed a b c true = false := by
  cases a <;> cases b <;> cases c <;> rfl

/-! ## Art. 11-G — publication and accessibility -/

/-- Source: DL 158/2009 [decreto] art. 11-G n.º 1, n.º 2 (vigor 2023-08-24). Publication and website availability
within 12 months of the balance-sheet date of the reporting period. -/
def publicationDeadline (balanceDate : Date) : Date := addMonths balanceDate 12

inductive Basis | art11A | art11B | art11C
  deriving DecidableEq

/-- Source: DL 158/2009 [decreto] art. 11-G n.º 2 a) b) c) (vigor 2023-08-24). Websites on which the report may be
made available, by applicable article. -/
def allowedSite : Basis → String → Bool
  | .art11A, s => s == "undertaking"
  | .art11B, s => s == "subsidiary" || s == "affiliated"
  | .art11C, s => s == "branch" || s == "opening undertaking" || s == "affiliated"

/-- Source: DL 158/2009 [decreto] art. 11-G n.º 1, n.º 2, n.º 3 (vigor 2023-08-24). Compliance: published in time, in
the language of the financial statements and at least one EU official language, free of charge, on an allowed site,
and kept accessible for at least five consecutive years. -/
def compliant11G (b : Basis) (site : String) (balanceDate published availableUntil : Date)
    (inFSLanguage inEULanguage free : Bool) : Bool :=
  decide (published ≤ publicationDeadline balanceDate) && inFSLanguage && inEULanguage && free &&
  allowedSite b site && decide (addMonths published 60 ≤ availableUntil)

theorem deadline_example : publicationDeadline ⟨2024, 12, 31⟩ = ⟨2025, 12, 31⟩ := by decide

/-! ## Art. 12 — permanent inventory -/

/-- Source: DL 158/2009 [decreto] art. 12 n.º 4 d) (vigor 1900-01-01). Retail points exempt when their total sales do
not exceed 300 000 € nor 10 % of the entity's global sales. -/
def retailExemptTest (retailSales globalSales : Nat) : Bool :=
  decide (retailSales ≤ eur 300000) && decide (100 * retailSales ≤ 10 * globalSales)

/-- Source: DL 158/2009 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Predominantly services: cost of goods sold and
materials consumed not above 300 000 € nor 20 % of operating costs. -/
def servicesExemptTest (cogs operatingCosts : Nat) : Bool :=
  decide (cogs ≤ eur 300000) && decide (100 * cogs ≤ 20 * operatingCosts)

/-- Activities of n.º 4 a)-c). -/
inductive Activity | agriculture | forestry | fishing | other
  deriving DecidableEq

/-- Source: DL 158/2009 [decreto] art. 12 n.º 1, n.º 2, n.º 4, n.º 5 (vigor 1900-01-01). Permanent inventory is
required for SNC / IAS entities, except micro-entities (art. 9 n.º 1), the listed activities, exempt retail points
and predominantly-service entities (`servicesExempt` being the status after n.ºs 6-7). -/
def permanentInventoryRequired (appliesSNCorIAS micro : Bool) (a : Activity)
    (retailPointExempt servicesExempt : Bool) : Bool :=
  appliesSNCorIAS && !micro && a == .other && !retailPointExempt && !servicesExempt

/-- How to read n.º 7 "deixem de se verificar ... os requisitos estabelecidos para a concessão da dispensa". -/
inductive N7Regain | literal | intended
  deriving DecidableEq

/-- Source: DL 158/2009 [decreto] art. 12 n.º 7 (vigor 1900-01-01). Regain condition on the two prior periods
(`met` = the exemption test was met in that period). -/
def regains (rd : N7Regain) (metPrev2 metPrev1 : Bool) : Bool :=
  match rd with
  | .literal => !metPrev2 && !metPrev1
  | .intended => metPrev2 && metPrev1

/-- Source: DL 158/2009 [decreto] art. 12 n.º 6, n.º 7 (vigor 1900-01-01). Status in period t+2 of an entity exempt
in period t: lost under n.º 6 if it exceeded in t (exemption kept to the end of t+1), unless regained under n.º 7 on
periods t and t+1. -/
def exemptInTPlus2 (rd : N7Regain) (metT metT1 : Bool) : Bool :=
  metT || regains rd metT metT1

/-- Finding: art. 12 n.º 7 as written and as intended never apply to the same two periods. -/
theorem regain_readings_disjoint (a b : Bool) :
    !(regains .literal a b && regains .intended a b) = true := by
  cases a <;> cases b <;> rfl

/-- What the inverted wording of art. 12 n.º 7 would give: an entity exceeding the limits in every
period keeps the dispensation and one that exceeds once and then complies loses it. The intended
reading gives the opposite. Only the wording is a finding; this effect is not claimed. -/
theorem exemptInTPlus2_readings_differ_if_never_met :
    exemptInTPlus2 .literal false false = true ∧ exemptInTPlus2 .literal false true = false ∧
    exemptInTPlus2 .intended false false = false := by decide

theorem retail_cap_binding : retailExemptTest (eur 300000) (eur 3000000) = true ∧
    retailExemptTest (eur 300000) (eur 2999999) = false := by decide

/-! ## Art. 14 — coimas -/

/-- Source: DL 158/2009 [decreto] art. 14 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5 (vigor 2023-08-24). Coima frame (cents):
1 500 € - 30 000 €, halved when committed with negligence. -/
def coimaFrame (negligent : Bool) : Nat × Nat :=
  if negligent then (eur 1500 / 2, eur 30000 / 2) else (eur 1500, eur 30000)

/-- Source: DL 158/2009 [decreto] art. 14 n.º 1, n.º 2, n.º 3, n.º 4 (vigor 2023-08-24). The punishable conduct
(n.ºs 1-2 require that the breach distorts statements the entity must present). -/
def punishable (subjectToSNC : Bool) (nonApplication gapFillingDivergent distorts missingStatement
    missingTaxReport : Bool) : Bool :=
  (subjectToSNC && (nonApplication || gapFillingDivergent) && distorts) ||
  (subjectToSNC && missingStatement) || missingTaxReport

/-- Source: DL 158/2009 [decreto] art. 14 n.º 5, n.º 6 (vigor 2023-08-24). A coima is valid when within the frame
(graduation by equity, income, values involved and economic condition is left to the authority). -/
def validCoima (negligent : Bool) (amount : Nat) : Bool :=
  decide ((coimaFrame negligent).1 ≤ amount) && decide (amount ≤ (coimaFrame negligent).2)

/-- Source: DL 158/2009 [decreto] art. 14 n.º 8 (vigor 2023-08-24). Proceeds: 60 % State, 40 % CNC (exact, in units of
1/100 cent). -/
def proceedsSplit (amount : Nat) : Nat × Nat := (amount * 60, amount * 40)

theorem split_complete (a : Nat) : (proceedsSplit a).1 + (proceedsSplit a).2 = a * 100 := by
  simp [proceedsSplit]; omega

theorem negligent_frame : coimaFrame true = (eur 750, eur 15000) := by decide

/-- The negligent and intentional frames overlap on 1 500 € - 15 000 €. -/
theorem frames_overlap (x : Nat) (h1 : eur 1500 ≤ x) (h2 : x ≤ eur 15000) :
    validCoima true x = true ∧ validCoima false x = true := by
  simp [validCoima, coimaFrame, eur] at *; omega

end Law.Acts.DL_158_2009.P007
