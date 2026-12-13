import Law.Common

/-!
# Decreto-Lei n.º 12/2020 (regime do comércio europeu de licenças de emissão, CELE), batch 001

## Articles formalized
Art. 2 (scope and exclusions), art. 3 (definitions e, g, i: existing / new installation, allocation period),
art. 4 (the dated list deadline and the public list of defaulters; the rest is competence), art. 7 (TEGEE application:
instruction, 10-day/30-day deadlines, suspension, tacit approval), art. 10-A (monitoring plan of municipal waste
incinerators), art. 12 (free allocation: phase-out schedule, exceptions, CBAM, 20 % reduction), art. 12-A and 12-B
(energy-efficiency and climate-neutrality conditionality), art. 12-C (climate neutrality plan: content, checkpoints),
art. 13 (baseline-data report: who, what, deadlines), art. 15 (national list: deadline, what it identifies),
art. 17 (PMM update: deadlines, semester reporting), art. 18 (annual activity-level report), art. 19 (15 % adjustment),
art. 20 (annual allocation), art. 22 (return of excess allowances, penalty, split, payment), art. 23 (auction and use
of revenue), art. 24 (holding, transfer, surrender), art. 25 (validity), art. 27 (exclusion from the CELE).

## Modelling choices and readings
* Money in cents, shares in milli-percent (100 % = 100000). Quantities of allowances are integers; the
  statute gives no rounding rule, so allocations are floored (`Int` division) once, at the end.
* Day counts (10, 30, 90 days) are added with `Date.addDays`: the day of the triggering event is not counted.
  The statute does not say whether the days are working days (procedural deadlines in administrative procedure
  usually are; the DB text of these articles says "dias" only), so we count calendar days and say so.
* Art. 12 n.º 4: "a partir de 2021 e até 2026 corresponde a 30 %, e deve diminuir anualmente em quantidades iguais até
  atingir 0 % em 2030". Read as: 30 % up to and including 2026, then equal annual steps of 7,5 points
  (2027: 22,5 %, 2028: 15 %, 2029: 7,5 %, 2030: 0 %); from 2030 on, 0 %. Years before 2021 are out of scope.
* Art. 12 n.º 5 a) "até 100 %" is a ceiling: the model gives the maximum share. Art. 12 n.º 5 b) district heating: 30 %
  for all of 2021-2030.
* Art. 12 n.os 3 b), 6, 7: CBAM goods get no allocation outside the transition years; inside them the allocation is
  the otherwise applicable one multiplied by the CBAM factor of anexo II-A (not in the text: a parameter, read as a
  multiplier in milli-percent, not as the size of the cut).
* Art. 12 n.º 8 with 12-A and 12-B: reductions only apply from the 2026-2030 period on (`year ≥ 2026`). If both
  conditionalities bite, the text does not say whether the cuts add up (40 %) or the quantity is "reduced by 20 %"
  once. Both readings are defined (`reductionAdditive`, `reductionCapped`); the allocation uses the additive one
  (each article says the quantity "é reduzida em 20 %"), and `reductions_readings_differ` shows the exact case.
* Art. 12-A n.º 2 a): "excede três anos" is strict (more than 36 months), as a fact the operator demonstrates.
* Art. 12-B n.º 1: "acima do percentil 80" is strict.
* Art. 7: the 30 days of n.º 9 start at payment of the fee (n.º 10) and are suspended from the request for elements until
  the answer arrives or the 10 days lapse, so the suspension is `min lag 10` days. Tacit approval (n.º 11) needs no
  express decision, a regularly instructed application and proof of payment.
* Art. 10-A: the text has no sanction for silence of the operator or of the APA; none is modelled.
* Art. 19: the "média móvel dos dois anos anteriores" is the arithmetic mean of the two previous years; "mais de 15 %" is strict,
  in both directions. The size of the adjustment is in an EU regulation outside the text and is not modelled.
* Art. 22 n.º 3 b): the penalty is € 100 per allowance on the shortfall only ("o montante em falta"), not on the whole
  excess. The 60/40 split gives the rounding remainder to the APA. The 90 days run from issue of the nota de liquidação.
* Art. 23 n.º 3: "receitas não utilizadas para os fins da alínea a)" is read as all revenue not applied to a)
  (so at least the 40 % outside the 60 % envelope); 6 % of that goes to the ANC, the rest to b). The narrower reading
  (only the unused part of the 60 %) is `apaRevenueNarrow`, and `revenue_readings_differ` shows the divergence.
* Art. 24 n.º 5: emissions captured/stored or permanently bound are subtracted from the surrender obligation
  (floored at zero).
* Art. 25 n.º 2: ten-year periods start on 1 January 2021 (2021-2030, 2031-2040, ...).
* Art. 27 n.º 2 (below 2500 t) has no thermal-power condition, so it also lets in a combustion installation of 35 MW or
  more that n.º 1 would not (`n2_wider_than_n1_power`); read as written, it is the 2500 t route in the directive.
* Art. 3: an installation included in the CELE only through art. 41 is counted as "existing" if it holds a title by the cut-off, but
  the definition of "nova instalação" only mentions annex II activities; so such an installation with a late title is neither
  (`art41_only_late_title_is_neither`). Recorded as a drafting gap, not as a finding: art. 41 is not in this batch.
* Facts that depend on judgment or on annexes not in the text (annex II activities, annex I gases, annex II-A factor,
  "custos desproporcionados", "devidamente instruído") are `Bool`/parameter inputs.

## Findings
None.

## Left out
Art. 4 n.os 1 a)-k), m)-r), t), u), 2 to 4 (competences of the APA); art. 3 a) to d), f), h), j), l) to p), r) (definitions
with no condition) and q) (conversion by global warming potential, an input from outside); art. 7 n.os 2, 3, 12 to 14
(channels, other regimes); art. 10-A n.os 2, 3; art. 12 n.os 1, 2, 9; art. 12-A n.os 3, 4; art. 12-B n.º 3; art. 12-C n.os 4, 5;
art. 13 n.os 3, 6, 7; art. 15 n.os 1, 4, 5 (lists and publicity); art. 17 n.os 9, 10; art. 18 n.os 3 to 5; art. 19 n.os 3, 4;
art. 22 n.º 7 (coercive collection, only recorded as a status); art. 23 n.os 2, 4 to 8 (transfers by portaria and despacho, carry-over);
art. 24 n.os 1, 3, 6, 7.
-/

namespace Law.Acts.DL_12_2020.P001

open Law

/-! ## Common deadline helpers (arts. 7, 10-A, 17) -/

/-- Days the 30-day decision period is suspended: from the request for elements until the answer arrives or the
10 days to answer lapse. `lag` is the number of days the operator took to answer, `none` if it never answered. -/
def suspensionDays (lag : Option Nat) : Nat :=
  match lag with
  | some l => min l 10
  | none => 10

/-- The 30-day decision deadline: starts at payment of the fee, extended by the suspension. -/
def decisionDeadline (feePaid : Date) (suspended : Nat) : Date := feePaid.addDays (30 + suspended)

/-- Whether the operator answered a request for elements within the 10 days it has. -/
def answeredInTime (lag : Option Nat) : Bool :=
  match lag with
  | some l => decide (l ≤ 10)
  | none => false

/-! ## Art. 2 -/

/-- Inputs for the scope rule of art. 2. -/
structure ScopeInput where
  /-- the activity is one listed in anexo II and the gas is listed in anexo I -/
  inAnnexIIandI : Bool
  /-- the installation, or the part of it, is used for research, development and testing of new products or processes -/
  researchOnly : Bool
  /-- verified emissions from sustainable biomass in each of the previous five years -/
  biomassEmissions : List Nat
  /-- total GHG emissions in each of the previous five years -/
  totalEmissions : List Nat
  deriving Repr

/-- Source: DL 12/2020 [decreto] art. 2 n.º 2 b) (vigor 2024-12-09). Biomass exclusion: over the previous five years the
sustainable biomass emissions are on average more than 95 % of average total emissions. -/
def biomassExcluded (sb tot : List Nat) : Bool :=
  sb.length == 5 && tot.length == 5 && decide (95 * tot.sum < 100 * sb.sum)

/-- Source: DL 12/2020 [decreto] art. 2 n.º 1 e n.º 2 (vigor 2024-12-09). The decree-law applies to an annex II activity and
annex I gas unless the research exclusion (a) or the biomass exclusion (b) applies. -/
def applies (s : ScopeInput) : Bool :=
  s.inAnnexIIandI && !s.researchOnly && !biomassExcluded s.biomassEmissions s.totalEmissions

/-- Source: DL 12/2020 [decreto] art. 2 n.º 3 (vigor 2024-12-09). Art. 33-B applies to an annex V activity of a regulated
entity and an annex I gas. -/
def art33BApplies (regulatedEntity inAnnexV inAnnexI : Bool) : Bool := regulatedEntity && inAnnexV && inAnnexI

/-- Exactly 95 % is not enough (strict "mais de 95 %"); one tonne more is. -/
theorem biomass_cliff :
    biomassExcluded [95, 95, 95, 95, 95] [100, 100, 100, 100, 100] = false ∧
    biomassExcluded [95, 95, 95, 95, 96] [100, 100, 100, 100, 100] = true := by decide

/-- The research exclusion wins over everything else. -/
theorem research_not_applicable (s : ScopeInput) (h : s.researchOnly = true) : applies s = false := by
  simp [applies, h]

/-! ## Art. 3 -/

/-- Allocation periods with a start date of a title-cut-off (art. 3 e) and g)). -/
inductive AllocPeriod
  | p2021_2025
  | p2026_2030
  deriving DecidableEq, Repr

/-- Last day on which a title must have been obtained to count as existing in the period. -/
def AllocPeriod.cutoff : AllocPeriod → Date
  | .p2021_2025 => ⟨2019, 6, 30⟩
  | .p2026_2030 => ⟨2024, 6, 30⟩

/-- Source: DL 12/2020 [decreto] art. 3 e) (vigor 2024-12-09). Existing installation: carries on an annex II activity (or was
brought into the CELE by art. 41) and obtained its TEGEE by 30 June 2019 (period 2021-2025) / 30 June 2024 (2026-2030). -/
def isExisting (p : AllocPeriod) (annexIIActivity includedByArt41 : Bool) (firstTitle : Option Date) : Bool :=
  (annexIIActivity || includedByArt41) &&
    match firstTitle with
    | some d => decide (d ≤ p.cutoff)
    | none => false

/-- Source: DL 12/2020 [decreto] art. 3 g) (vigor 2024-12-09). New installation: carries on an annex II activity and obtained
its TEGEE for the first time after the cut-off of the period. -/
def isNew (p : AllocPeriod) (annexIIActivity : Bool) (firstTitle : Option Date) : Bool :=
  annexIIActivity &&
    match firstTitle with
    | some d => decide (p.cutoff < d)
    | none => false

/-- Source: DL 12/2020 [decreto] art. 3 i) (vigor 2024-12-09). First year of the five-year allocation period containing
`year` (periods start on 1 January 2021); only meaningful for `year ≥ 2021`. -/
def allocationPeriodStart (year : Nat) : Nat := 2021 + 5 * ((year - 2021) / 5)

/-- Every year from 2021 lies in exactly one five-year period. -/
theorem allocationPeriod_partition (y : Nat) (h : 2021 ≤ y) :
    allocationPeriodStart y ≤ y ∧ y < allocationPeriodStart y + 5 ∧ (allocationPeriodStart y - 2021) % 5 = 0 := by
  unfold allocationPeriodStart; omega

/-- With an annex II activity and a first title, an installation is existing or new, never both, never neither. -/
theorem existing_new_partition (p : AllocPeriod) (inc : Bool) (d : Date) :
    (isExisting p true inc (some d) = true ∨ isNew p true (some d) = true) ∧
    ¬(isExisting p true inc (some d) = true ∧ isNew p true (some d) = true) := by
  simp only [isExisting, isNew, Bool.true_or, Bool.true_and, decide_eq_true_eq]
  have : d ≤ p.cutoff ∨ p.cutoff < d := by
    show d.key ≤ p.cutoff.key ∨ p.cutoff.key < d.key
    omega
  constructor
  · simpa using this
  · intro ⟨h1, h2⟩
    have h1' : d.key ≤ p.cutoff.key := h1
    have h2' : p.cutoff.key < d.key := h2
    omega

/-- An installation that is in the CELE only through art. 41 (no annex II activity) and whose first title came after the
cut-off is neither existing nor new. -/
theorem art41_only_late_title_is_neither :
    isExisting .p2026_2030 false true (some ⟨2025, 1, 1⟩) = false ∧
    isNew .p2026_2030 false (some ⟨2025, 1, 1⟩) = false := by decide

/-! ## Art. 4 -/

/-- Source: DL 12/2020 [decreto] art. 4 n.º 1 s) (vigor 2024-12-09). The APA submits to the Commission, by 30 September 2024,
the list of installations covered for the period starting 1 January 2026. -/
def listDeadline2026 : Date := ⟨2024, 9, 30⟩

/-- Source: DL 12/2020 [decreto] art. 4 n.º 1 l) (vigor 2024-12-09). The APA publishes the name of operators that do not
surrender enough allowances under art. 24 n.º 4. -/
def onDefaulterList (surrendered required : Nat) : Bool := decide (surrendered < required)

/-! ## Art. 7 -/

/-- One element of the application, with the dispensation of n.º 4. -/
structure Element where
  provided : Bool
  /-- already presented in an earlier procedure under this decree-law -/
  presentedBefore : Bool
  /-- the operator identifies it for that purpose -/
  identified : Bool
  /-- it is still valid -/
  stillValid : Bool
  deriving Repr

/-- Source: DL 12/2020 [decreto] art. 7 n.º 4 (vigor 2024-12-09). An element is satisfied if provided, or if previously presented,
identified by the operator and still valid. -/
def Element.satisfied (e : Element) : Bool := e.provided || (e.presentedBefore && e.identified && e.stillValid)

/-- The six elements of n.º 1 a) to f). -/
structure TegeeApplication where
  operator : Element
  installation : Element
  materials : Element
  sources : Element
  methodology : Element
  nonTechnicalSummary : Element
  deriving Repr

/-- Source: DL 12/2020 [decreto] art. 7 n.º 1 e n.º 4 (vigor 2024-12-09). The application is duly instructed when all six
elements a) to f) are satisfied. -/
def TegeeApplication.dulyInstructed (a : TegeeApplication) : Bool :=
  a.operator.satisfied && a.installation.satisfied && a.materials.satisfied && a.sources.satisfied &&
    a.methodology.satisfied && a.nonTechnicalSummary.satisfied

/-- Outcome of the APA's first check within 10 days (n.º 6). -/
inductive FirstCheck
  | proceeds
  | requestElements
  | rejectOutright
  deriving DecidableEq, Repr

/-- Source: DL 12/2020 [decreto] art. 7 n.º 6 (vigor 2024-12-09). Within 10 days the APA checks the instruction: if duly instructed
the procedure goes on; otherwise it asks for elements, or, if the defect cannot be cured, rejects outright (extinguishing
the procedure). -/
def firstCheck (dulyInstructed curable : Bool) : FirstCheck :=
  if dulyInstructed then .proceeds else if curable then .requestElements else .rejectOutright

/-- Outcome after a request for elements. -/
inductive AfterRequest
  | rejectedLiminarily
  | rejectedOnMerits
  | continues
  deriving DecidableEq, Repr

/-- Source: DL 12/2020 [decreto] art. 7 n.os 7 e 8 (vigor 2024-12-09). No answer in 10 days: liminary rejection; an answer that leaves
non-conformities with legal or regulatory conditions: rejection; otherwise the procedure goes on. -/
def afterRequest (lag : Option Nat) (nonConformitiesRemain : Bool) : AfterRequest :=
  if !answeredInTime lag then .rejectedLiminarily
  else if nonConformitiesRemain then .rejectedOnMerits
  else .continues

/-- Source: DL 12/2020 [decreto] art. 7 n.os 9 e 10 (vigor 2024-12-09). Deadline of the final decision: 30 days from payment of the
fee, plus the days suspended while waiting for the operator's answer. -/
def tegeeDecisionDeadline (feePaid : Date) (lag : Option Nat) : Date :=
  decisionDeadline feePaid (suspensionDays lag)

/-- Source: DL 12/2020 [decreto] art. 7 n.º 11 (vigor 2024-12-09). Tacit approval: the deadline has passed with no express decision
on a duly instructed application accompanied by proof of payment. -/
def tegeeTacitlyApproved (today deadline : Date) (expressDecision dulyInstructed feePaid : Bool) : Bool :=
  decide (deadline < today) && !expressDecision && dulyInstructed && feePaid

/-- The suspension never exceeds 10 days, so the decision period is between 30 and 40 days. -/
theorem decision_period_bounds (lag : Option Nat) : 30 ≤ 30 + suspensionDays lag ∧ 30 + suspensionDays lag ≤ 40 := by
  unfold suspensionDays; split <;> omega

/-- Answering late costs nothing extra against the APA's clock: the suspension is capped at the 10 days the operator has,
and a late answer is a liminary rejection anyway. -/
theorem late_answer_rejected (l : Nat) (h : 10 < l) (r : Bool) : afterRequest (some l) r = .rejectedLiminarily := by
  simp [afterRequest, answeredInTime]; omega

/-! ## Art. 10-A -/

/-- Source: DL 12/2020 [decreto] art. 10-A n.º 1 (vigor 2024-12-09). A municipal waste incinerator with total nominal thermal power
above 20 MW (20 000 kW) carrying on activity 1 of annex II must hold a monitoring plan approved by the APA. -/
def needsMonitoringPlan (municipalWaste activity1 : Bool) (powerKW : Nat) : Bool :=
  municipalWaste && activity1 && decide (20000 < powerKW)

/-- Source: DL 12/2020 [decreto] art. 10-A n.os 4 a 6 (vigor 2024-12-09). The operator has 10 days to answer; the APA decides within 30
days from payment of the fee, suspended while waiting for the answer. -/
def monitoringPlanDeadline (feePaid : Date) (lag : Option Nat) : Date :=
  decisionDeadline feePaid (suspensionDays lag)

/-- Exactly 20 MW is outside; 20,001 MW is inside. -/
theorem incinerator_cliff :
    needsMonitoringPlan true true 20000 = false ∧ needsMonitoringPlan true true 20001 = true := by decide

/-! ## Art. 12 -/

/-- Source: DL 12/2020 [decreto] art. 12 n.º 4 (vigor 2024-12-09). Share (milli-percent) of the preliminary quantity given free
in a year: 30 % up to 2026, then equal annual cuts to 0 % in 2030. Only for `year ≥ 2021`. -/
def generalShare (year : Nat) : Int :=
  if year ≤ 2026 then 30000
  else if 2030 ≤ year then 0
  else (30000 * (2030 - (year : Int))) / 4

/-- Characteristics of a sub-installation for art. 12. -/
structure SubInstallation where
  producesElectricity : Bool
  electricityFromWasteGases : Bool
  producesCbamGoods : Bool
  carbonLeakage : Bool
  districtHeating : Bool
  deriving Repr

/-- Source: DL 12/2020 [decreto] art. 12 n.os 3 a), 4 e 5 (vigor 2024-12-09). Maximum share (milli-percent) of free allocation for the
sub-installation in `year`: none for electricity (except from waste gases); up to 100 % for carbon-leakage; 30 % for district
heating over 2021-2030; otherwise the phase-out schedule. -/
def baseShare (year : Nat) (s : SubInstallation) : Int :=
  if s.producesElectricity && !s.electricityFromWasteGases then 0
  else if s.carbonLeakage then 100000
  else if s.districtHeating then 30000
  else generalShare year

/-- Source: DL 12/2020 [decreto] art. 12 n.os 3 b), 6 e 7 (vigor 2024-12-09). Multiplier (milli-percent) for CBAM goods: none outside the
transition years; inside them the CBAM factor of anexo II-A (a parameter, read as a multiplier); 100 % for other goods. -/
def cbamMultiplier (s : SubInstallation) (cbamTransition : Bool) (cbamFactor : Int) : Int :=
  if s.producesCbamGoods then (if cbamTransition then cbamFactor else 0) else 100000

/-- Source: DL 12/2020 [decreto] art. 12-A n.os 1 e 2 (vigor 2024-12-09). 20 % reduction for an installation obliged to carry out an
energy audit or certified energy management system whose recommendations were not implemented, unless the operator
shows payback above three years (36 months), disproportionate costs, or equivalent measures. -/
def efficiencyReduction (obliged recommendationsImplemented : Bool) (paybackMonths : Nat) (paybackDemonstrated : Bool)
    (disproportionateCosts equivalentMeasures : Bool) : Int :=
  let exempt := (paybackDemonstrated && decide (36 < paybackMonths)) || disproportionateCosts || equivalentMeasures
  if obliged && !recommendationsImplemented && !exempt then 20000 else 0

/-- Source: DL 12/2020 [decreto] art. 12-B n.os 1 e 2 (vigor 2024-12-09). 20 % reduction for an installation whose emission level is above
the 80th percentile of the benchmark products, unless it has a PNC (art. 12-C) and its targets are verified. -/
def neutralityReduction (emissions percentile80 : Nat) (pncEstablished pncVerified : Bool) : Int :=
  if decide (percentile80 < emissions) && !(pncEstablished && pncVerified) then 20000 else 0

/-- Reading 1 (used): the two 20 % reductions add up. -/
def reductionAdditive (a b : Int) : Int := a + b

/-- Reading 2: the quantity is reduced by 20 % once, however many conditions bite. -/
def reductionCapped (a b : Int) : Int := max a b

/-- Source: DL 12/2020 [decreto] art. 12 n.º 8 (vigor 2024-12-09). The reductions only apply from the 2026-2030 period on. -/
def appliedReduction (year : Nat) (a b : Int) : Int :=
  if 2026 ≤ year then reductionAdditive a b else 0

/-- Source: DL 12/2020 [decreto] art. 12 n.os 3 a 8 (vigor 2024-12-09). Free allowances for a year: preliminary quantity (art. 16 and 18-22 of
the Delegated Regulation, an input) times the base share, the CBAM multiplier and the surviving fraction after the reductions. -/
def freeAllocation (year : Nat) (preliminary : Nat) (s : SubInstallation) (cbamTransition : Bool) (cbamFactor : Int)
    (reduction : Int) : Int :=
  ((preliminary : Int) * baseShare year s * cbamMultiplier s cbamTransition cbamFactor * (100000 - reduction)) /
    (100000 * 100000 * 100000)

/-- The general schedule never rises. -/
theorem generalShare_antitone (a b : Nat) (h : a ≤ b) : generalShare b ≤ generalShare a := by
  unfold generalShare
  by_cases h1 : b ≤ 2026 <;> by_cases h2 : a ≤ 2026 <;> by_cases h3 : 2030 ≤ b <;> by_cases h4 : 2030 ≤ a <;> simp [h1, h2, h3, h4] <;> omega

/-- From 2026 the cut is the same 7,5 points every year until 0 % in 2030. -/
theorem generalShare_equal_steps (y : Nat) (h1 : 2026 ≤ y) (h2 : y < 2030) :
    generalShare y - generalShare (y + 1) = 7500 := by
  unfold generalShare
  by_cases h1 : y ≤ 2026 <;> by_cases h2 : 2030 ≤ y <;> by_cases h3 : y + 1 ≤ 2026 <;> by_cases h4 : 2030 ≤ y + 1 <;> simp [h1, h2, h3, h4] <;> omega

/-- Phase-out reaches 0 % in 2030 and stays there. -/
theorem generalShare_zero_2030 (y : Nat) (h : 2030 ≤ y) : generalShare y = 0 := by
  unfold generalShare
  by_cases h1 : y ≤ 2026 <;> simp [h1] <;> omega

/-- District heating keeps 30 % through 2030 while the general share is 0 %: from 2027 on it is strictly better off. -/
theorem districtHeating_beats_general (y : Nat) (h : 2027 ≤ y) :
    generalShare y < 30000 := by
  unfold generalShare
  by_cases h1 : y ≤ 2026 <;> by_cases h2 : 2030 ≤ y <;> simp [h1, h2] <;> omega

/-- Electricity gets nothing (unless from waste gases), whatever else is true of the sub-installation. -/
theorem electricity_gets_nothing (y : Nat) (s : SubInstallation) (h1 : s.producesElectricity = true)
    (h2 : s.electricityFromWasteGases = false) : baseShare y s = 0 := by
  simp [baseShare, h1, h2]

/-- The two readings of the combined 20 % cuts agree exactly when at most one conditionality bites; when both do, 40 % versus 20 %. -/
theorem reductions_readings_differ :
    reductionAdditive 20000 20000 = 40000 ∧ reductionCapped 20000 20000 = 20000 ∧
    (∀ a b : Int, 0 ≤ a → 0 ≤ b → (reductionAdditive a b = reductionCapped a b ↔ a = 0 ∨ b = 0)) := by
  refine ⟨rfl, rfl, ?_⟩
  intro a b ha hb
  unfold reductionAdditive reductionCapped
  omega

/-- No reduction before 2026 whatever the conditionality outcome. -/
theorem no_reduction_before_2026 (y : Nat) (h : y < 2026) (a b : Int) : appliedReduction y a b = 0 := by
  unfold appliedReduction; rw [if_neg (by omega)]

/-- Example: carbon-leakage sub-installation in 2028, preliminary 1000, both reductions: 1000 × 100 % × 60 % = 600. -/
theorem allocation_example :
    freeAllocation 2028 1000 ⟨false, false, false, true, false⟩ false 0 (appliedReduction 2028 20000 20000) = 600 := by
  decide

/-! ## Art. 12-C -/

/-- Content of a climate neutrality plan (art. 12-C n.º 2). -/
structure PncContent where
  consistentWithNeutralityGoal : Bool
  measuresTo2050 : Bool
  relyOnOffsetCredits : Bool
  milestones : Bool
  impactEstimate : Bool
  deriving Repr

/-- Source: DL 12/2020 [decreto] art. 12-C n.º 2 (vigor 2024-12-09). The PNC is consistent with the neutrality goal and defines
measures and investments to reach neutrality by 2050 without offset credits, interim targets, and the emission impact of each
measure. -/
def PncContent.complete (c : PncContent) : Bool :=
  c.consistentWithNeutralityGoal && c.measuresTo2050 && !c.relyOnOffsetCredits && c.milestones && c.impactEstimate

/-- Source: DL 12/2020 [decreto] art. 12-C n.os 2 b) e 3 (vigor 2024-12-09). Date of the `k`-th assessment of progress, verified by an
accredited verifier: 31 December 2025, then every five years. -/
def pncCheckpoint (k : Nat) : Date := ⟨2025 + 5 * k, 12, 31⟩

/-- Source: DL 12/2020 [decreto] art. 12-C n.º 1 (vigor 2024-12-09). The PNC is submitted with the application for free allocation. -/
def pncSubmittedProperly (submittedWithApplication : Bool) (c : PncContent) : Bool :=
  submittedWithApplication && c.complete

/-- Checkpoints are exactly five years apart. -/
theorem pncCheckpoint_spacing (k : Nat) : (pncCheckpoint (k + 1)).y = (pncCheckpoint k).y + 5 := by
  simp only [pncCheckpoint]; omega

/-- A plan that leans on offset credits is never complete. -/
theorem offsets_make_pnc_incomplete (c : PncContent) (h : c.relyOnOffsetCredits = true) : c.complete = false := by
  simp [PncContent.complete, h]

/-! ## Art. 13 -/

/-- Source: DL 12/2020 [decreto] art. 13 n.º 1 (vigor 2024-12-09). Operators of existing installations (or installations excluded
under chapter IV) that want free allocation must submit the verified baseline-data report, the PMM and, if applicable, the PNC. -/
def baselineApplicationComplete (verifiedReport pmm pncRequired pncSubmitted : Bool) : Bool :=
  verifiedReport && pmm && (!pncRequired || pncSubmitted)

/-- Source: DL 12/2020 [decreto] art. 13 n.º 2 (vigor 2024-12-09). Operators who must submit the baseline-data report with general data
only: existing installations not applying (a), installations ineligible for free allocation under art. 12 n.º 3 a) (b), and
municipal waste incinerators above 20 MW in activity 1 (c). -/
def generalDataReportRequired (existingNotApplying electricityNotEligible : Bool)
    (municipalWaste activity1 : Bool) (powerKW : Nat) : Bool :=
  existingNotApplying || electricityNotEligible || needsMonitoringPlan municipalWaste activity1 powerKW

/-- Source: DL 12/2020 [decreto] art. 13 n.os 4 e 5 (vigor 2024-12-09). Deadline for the 2026-2030 period: 30 May 2024; for
operators who first held a TEGEE between 1 and 30 June 2024, 30 July 2024. -/
def baselineDeadline2026 (firstTitle : Date) : Date :=
  if decide ((⟨2024, 6, 1⟩ : Date) ≤ firstTitle) && decide (firstTitle ≤ ⟨2024, 6, 30⟩) then ⟨2024, 7, 30⟩
  else ⟨2024, 5, 30⟩

/-- Source: DL 12/2020 [decreto] art. 13 n.º 8 (vigor 2024-12-09). Only operators who submitted the n.º 1 elements may receive free
allowances. -/
def mayReceiveFreeAllowances (submittedN1Elements : Bool) : Bool := submittedN1Elements

/-- A first title on 31 May 2024 gets the 30 May deadline, which had already passed, while one a day later gets two months. -/
theorem baseline_deadline_cliff :
    baselineDeadline2026 ⟨2024, 5, 31⟩ = ⟨2024, 5, 30⟩ ∧ baselineDeadline2026 ⟨2024, 6, 1⟩ = ⟨2024, 7, 30⟩ := by decide

/-- Every installation that is "existing" for 2026-2030 and first held a TEGEE in June 2024 can still file after the
30 May 2024 deadline. -/
theorem june_titles_get_longer (d : Date) (h1 : (⟨2024, 6, 1⟩ : Date) ≤ d) (h2 : d ≤ ⟨2024, 6, 30⟩) :
    baselineDeadline2026 d = ⟨2024, 7, 30⟩ := by
  unfold baselineDeadline2026
  have a : decide ((⟨2024, 6, 1⟩ : Date) ≤ d) = true := by simpa using h1
  have b : decide (d ≤ (⟨2024, 6, 30⟩ : Date)) = true := by simpa using h2
  simp [a, b]

/-! ## Art. 15 -/

/-- Source: DL 12/2020 [decreto] art. 15 n.º 3 (vigor 2024-12-09). The list for 2026-2030 goes to the Commission by 30 September 2024. -/
def listDeadline : Date := ⟨2024, 9, 30⟩

/-- Source: DL 12/2020 [decreto] art. 15 n.º 2 a) (vigor 2024-12-09). The list must identify installations that asked to be excluded
under art. 27 and were considered eligible. -/
def mustIdentifyAsExcluded (requestedExclusion eligible : Bool) : Bool := requestedExclusion && eligible

/-- Source: DL 12/2020 [decreto] art. 15 n.º 2 b) e n.º 1 (vigor 2024-12-09). The list must identify municipal waste incinerators above
20 MW in activity 1; it contains the existing installations of art. 3 e). -/
def mustIdentifyIncinerator (municipalWaste activity1 : Bool) (powerKW : Nat) : Bool :=
  needsMonitoringPlan municipalWaste activity1 powerKW

/-- Art. 4 n.º 1 s) and art. 15 n.º 3 give the same date. -/
theorem list_deadlines_agree : listDeadline2026 = listDeadline := rfl

/-- The 2026 baseline-data deadline falls before the list is due, so the APA has the data when it files. -/
theorem baseline_before_list (d : Date) : baselineDeadline2026 d < listDeadline := by
  unfold baselineDeadline2026 listDeadline
  split <;> decide

/-! ## Art. 17 -/

/-- Source: DL 12/2020 [decreto] art. 17 n.os 1 e 2 (vigor 1900-01-01). A PMM update is required when the change is one of the significant
changes of art. 9 n.º 5 of the Delegated Regulation 2019/331 (the input). -/
def pmmUpdateRequired (significantChange : Bool) : Bool := significantChange

/-- Source: DL 12/2020 [decreto] art. 17 n.os 3 a 5 (vigor 1900-01-01). Outcome after the APA asks for elements: no answer in 10 days is
liminary rejection; non-conformities remaining after the answer lead to rejection. -/
def pmmAfterRequest (lag : Option Nat) (nonConformitiesRemain : Bool) : AfterRequest :=
  afterRequest lag nonConformitiesRemain

/-- Source: DL 12/2020 [decreto] art. 17 n.os 6 e 7 (vigor 1900-01-01). Decision on the PMM update within 30 days from payment of the fee, suspended
from the request for elements until the answer or the lapse of the 10 days. -/
def pmmDecisionDeadline (feePaid : Date) (lag : Option Nat) : Date :=
  decisionDeadline feePaid (suspensionDays lag)

/-- Source: DL 12/2020 [decreto] art. 17 n.º 8 (vigor 1900-01-01). Non-significant changes are communicated to the APA during June (if they
happened in the first semester) or December (second semester) of the same year; returns (year, month). -/
def nonSignificantChangeWindow (change : Date) : Nat × Nat :=
  if change.m ≤ 6 then (change.y, 6) else (change.y, 12)

/-- The window never falls before the change; a change on 30 June leaves a single day to communicate it. -/
theorem window_not_before_change (c : Date) (hc : c.m ≤ 12) : c.m ≤ (nonSignificantChangeWindow c).2 := by
  by_cases h : c.m ≤ 6 <;> simp [nonSignificantChangeWindow, h] <;> omega

/-- A change in January and one in June are both communicated in June: up to five months of lag, as little as zero. -/
theorem window_lag_example :
    nonSignificantChangeWindow ⟨2024, 1, 5⟩ = (2024, 6) ∧ nonSignificantChangeWindow ⟨2024, 6, 30⟩ = (2024, 6) ∧
    nonSignificantChangeWindow ⟨2024, 7, 1⟩ = (2024, 12) := by decide

/-! ## Art. 18 -/

/-- Source: DL 12/2020 [decreto] art. 18 n.º 1 (vigor 1900-01-01). The operator who applied for free allowances must monitor activity levels
according to the PMM. -/
def mustMonitorActivity (appliedForFreeAllowances : Bool) : Bool := appliedForFreeAllowances

/-- Source: DL 12/2020 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The verified activity-level report for year `reportedYear` is due by 31 March of
the following year. -/
def activityReportDeadline (reportedYear : Nat) : Date := ⟨reportedYear + 1, 3, 31⟩

/-- Source: DL 12/2020 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The report is on time if submitted on or before the deadline (and verified). -/
def activityReportOnTime (reportedYear : Nat) (submitted : Date) (verified : Bool) : Bool :=
  decide (submitted ≤ activityReportDeadline reportedYear) && verified

/-! ## Art. 19 -/

/-- Source: DL 12/2020 [decreto] art. 19 n.os 1 e 2 (vigor 1900-01-01). The annual allocation is adjusted if the mean activity level of the two
previous years (`y1`, `y2`) differs from the reference level by more than 15 %, up or down. Stated without division:
`|y1 + y2 - 2·ref| · 100 > 15 · 2 · ref`. -/
def activityAdjusts (reference y1 y2 : Nat) : Bool :=
  decide (30 * (reference : Int) < 100 * (((y1 : Int) + y2 - 2 * reference).natAbs : Int))

/-- Exactly 15 % up or down is not an adjustment; one unit beyond is (reference 100, means 115 and 85). -/
theorem adjustment_cliff :
    activityAdjusts 100 115 115 = false ∧ activityAdjusts 100 116 115 = true ∧
    activityAdjusts 100 85 85 = false ∧ activityAdjusts 100 85 84 = true := by decide

/-- Report for year `y-1` is due before the allocation of year `y` is made (art. 20 n.º 1 deadline, 30 June of `y`). -/
theorem report_due_before_allocation (y : Nat) : activityReportDeadline y < (⟨y + 1, 6, 30⟩ : Date) := by
  show (activityReportDeadline y).key < Date.key _
  simp [activityReportDeadline, Date.key]

/-! ## Art. 20 -/

/-- Source: DL 12/2020 [decreto] art. 20 n.º 1 (vigor 2024-12-09). The APA allocates the year's share by 30 June of each year. -/
def allocationDeadline (year : Nat) : Date := ⟨year, 6, 30⟩

/-- Source: DL 12/2020 [decreto] art. 20 n.º 3 (vigor 2024-12-09). Free allowances only to an operator who submitted the activity-level
report, found satisfactory by the verifier, and supplied any missing elements the APA asked for. -/
def mayAllocateThisYear (reportSubmitted satisfactoryToVerifier elementsRequested elementsSupplied : Bool) : Bool :=
  reportSubmitted && satisfactoryToVerifier && (!elementsRequested || elementsSupplied)

/-- The free allocation is made before the surrender deadline of the same year (art. 24 n.º 4: 30 September). -/
theorem allocation_before_surrender (y : Nat) : allocationDeadline y < (⟨y, 9, 30⟩ : Date) := by
  show (allocationDeadline y).key < Date.key _
  simp [allocationDeadline, Date.key]

/-! ## Art. 22 -/

/-- Result of the return of excess free allowances. -/
structure ExcessResult where
  transferred : Nat
  shortfall : Nat
  /-- penalty in cents -/
  penalty : Int
  deriving DecidableEq, Repr

/-- Source: DL 12/2020 [decreto] art. 22 n.os 2 e 3 (vigor 2024-12-09). If the operator does not return the excess itself, the APA moves
what the account holds, up to the excess, and fines the shortfall at € 100 (10000 cents) per allowance. -/
def excessReturn (excess balance : Nat) (operatorReturned : Bool) : ExcessResult :=
  if operatorReturned then ⟨excess, 0, 0⟩
  else if excess ≤ balance then ⟨excess, 0, 0⟩
  else ⟨balance, excess - balance, ((excess - balance : Nat) : Int) * 10000⟩

/-- Source: DL 12/2020 [decreto] art. 22 n.º 4 (vigor 2024-12-09). Penalty revenue: 60 % to the Fundo Ambiental (floored), the rest to the APA. -/
def penaltySplit (penalty : Int) : Int × Int :=
  let fundo := penalty * 60 / 100
  (fundo, penalty - fundo)

/-- Payment status of the nota de liquidação. -/
inductive PaymentStatus
  | pending
  | paid
  | overdue
  deriving DecidableEq, Repr

/-- Source: DL 12/2020 [decreto] art. 22 n.os 6 e 7 (vigor 2024-12-09). The operator has 90 days from issue of the nota de liquidação; later payment, or none,
carries default interest, and unpaid debts go to the AT for coercive collection. -/
def paymentStatus (issued : Date) (paidOn : Option Date) (today : Date) : PaymentStatus :=
  let due := issued.addDays 90
  match paidOn with
  | some d => if d ≤ due then .paid else .overdue
  | none => if due < today then .overdue else .pending

/-- Allowances moved plus allowances short always add up to the excess; the penalty is 100 € on the shortfall only. -/
theorem excessReturn_conserves (e b : Nat) (r : Bool) :
    (excessReturn e b r).transferred + (excessReturn e b r).shortfall = e ∧
    (excessReturn e b r).penalty = ((excessReturn e b r).shortfall : Int) * 10000 := by
  unfold excessReturn; (repeat' split) <;> simp <;> omega

/-- The split distributes the whole penalty. -/
theorem penaltySplit_total (p : Int) : (penaltySplit p).1 + (penaltySplit p).2 = p := by
  simp only [penaltySplit]; omega

/-- Payment exactly 90 days after issue is in time; a day later is not. -/
theorem payment_cliff :
    paymentStatus ⟨2024, 1, 1⟩ (some ⟨2024, 3, 31⟩) ⟨2025, 1, 1⟩ = .paid ∧
    paymentStatus ⟨2024, 1, 1⟩ (some ⟨2024, 4, 1⟩) ⟨2025, 1, 1⟩ = .overdue := by decide

/-! ## Art. 23 -/

/-- Source: DL 12/2020 [decreto] art. 23 n.º 1 (vigor 2024-12-09). Allowances neither given free nor put in the market stability reserve are auctioned. -/
def toAuction (givenFree inStabilityReserve : Bool) : Bool := !givenFree && !inStabilityReserve

/-- Source: DL 12/2020 [decreto] art. 23 n.º 3 a) (vigor 2024-12-09). Used for the renewables overcost: 60 % of the revenue, up to 100 % of the overcost. -/
def renewablesUse (revenue overcost : Int) : Int := min (revenue * 60 / 100) (max overcost 0)

/-- Source: DL 12/2020 [decreto] art. 23 n.º 3 c) (vigor 2024-12-09). Revenue of the national competent authority: 6 % of the revenue not
used for a) (all revenue minus the amount applied to a)). -/
def apaRevenue (revenue overcost : Int) : Int := (revenue - renewablesUse revenue overcost) * 6 / 100

/-- Source: DL 12/2020 [decreto] art. 23 n.º 3 b) (vigor 2024-12-09). The revenue not used for a), after the 6 % of c), goes to the objectives of art. 3 of DL 42-A/2016. -/
def environmentUse (revenue overcost : Int) : Int :=
  (revenue - renewablesUse revenue overcost) - apaRevenue revenue overcost

/-- Narrower reading of c): 6 % of the unused part of the 60 % envelope only. -/
def apaRevenueNarrow (revenue overcost : Int) : Int := (revenue * 60 / 100 - renewablesUse revenue overcost) * 6 / 100

/-- Everything is allocated exactly once . -/
theorem revenue_allocated (r o : Int) :
    renewablesUse r o + environmentUse r o + apaRevenue r o = r := by
  unfold environmentUse renewablesUse apaRevenue; omega

/-- The renewables use never exceeds the overcost nor 60 % of the revenue. -/
theorem renewablesUse_bounds (r o : Int) :
    renewablesUse r o ≤ r * 60 / 100 ∧ renewablesUse r o ≤ max o 0 := by
  unfold renewablesUse; omega

/-- With a large overcost the broad and narrow readings differ: 2400 cents versus nothing for the APA on € 1000. -/
theorem revenue_readings_differ :
    apaRevenue 100000 10000000 = 2400 ∧ apaRevenueNarrow 100000 10000000 = 0 := by decide

/-! ## Art. 24 -/

/-- Source: DL 12/2020 [decreto] art. 24 n.º 2 (vigor 2024-12-09). Allowances can be transferred between persons within the Union, and between persons in
the Union and in third countries with which the Union has a mutual-recognition agreement. -/
def transferAllowed (bothInUnion : Bool) (oneInUnionOtherThird agreementInForce : Bool) : Bool :=
  bothInUnion || (oneInUnionOtherThird && agreementInForce)

/-- Source: DL 12/2020 [decreto] art. 24 n.os 4 e 5 (vigor 2024-12-09). Allowances to surrender for the previous year: verified emissions less those
captured and stored, and those permanently bound in a product (floored at zero). -/
def toSurrender (verified captured bound : Nat) : Nat := verified - captured - bound

/-- Source: DL 12/2020 [decreto] art. 24 n.º 4 (vigor 2024-12-09). Surrender by 30 September of each year (for emissions of the year before). -/
def surrenderDeadline (year : Nat) : Date := ⟨year, 9, 30⟩

/-- Source: DL 12/2020 [decreto] art. 24 n.º 4 (vigor 2024-12-09). Surrender is complete and on time. -/
def surrenderOk (year : Nat) (verified captured bound surrendered : Nat) (on : Date) : Bool :=
  decide (toSurrender verified captured bound ≤ surrendered) && decide (on ≤ surrenderDeadline year)

/-- Captured emissions never increase the duty. -/
theorem capture_reduces_duty (v c b : Nat) : toSurrender v c b ≤ v := by unfold toSurrender; omega

/-- An operator who surrenders less than due is on the public defaulters list (art. 4 n.º 1 l)). -/
theorem short_surrender_listed (due s : Nat) (h : s < due) : onDefaulterList s due = true := by
  simp [onDefaulterList, h]

/-! ## Art. 25 -/

/-- Source: DL 12/2020 [decreto] art. 25 n.º 2 (vigor 1900-01-01). First year of the ten-year period (from 1 January 2021) in which an
allowance issued in `issueYear ≥ 2021` was issued. -/
def validityStart (issueYear : Nat) : Nat := 2021 + 10 * ((issueYear - 2021) / 10)

/-- Source: DL 12/2020 [decreto] art. 25 n.os 1 e 2 (vigor 1900-01-01). Allowances issued from 2021 never expire, but are valid only for
emissions from the first year of their ten-year period; allowances issued from 2013 to 2020 are valid for any emissions. -/
def validForEmissions (issueYear emissionYear : Nat) : Bool :=
  if issueYear < 2021 then true else decide (validityStart issueYear ≤ emissionYear)

/-- An allowance issued late in a period is valid for emissions before its issue year (back to the period start) but not before. -/
theorem validity_example :
    validForEmissions 2029 2021 = true ∧ validForEmissions 2029 2020 = false ∧ validForEmissions 2031 2030 = false := by decide

/-- A period always begins no later than the issue year and within ten years of it. -/
theorem validityStart_bounds (y : Nat) (h : 2021 ≤ y) : validityStart y ≤ y ∧ y < validityStart y + 10 := by
  unfold validityStart; omega

/-! ## Art. 27 -/

/-- Source: DL 12/2020 [decreto] art. 27 n.º 1 (vigor 1900-01-01). An installation may be excluded if, in each of the three years before
the notification, verified emissions (excluding biomass) were below 25 000 t CO2e and, for activity 1 combustion, thermal power
was below 35 MW (35 000 kW). -/
def mayExcludeN1 (emissions3 powerKW3 : List Nat) (activity1Combustion : Bool) : Bool :=
  emissions3.length == 3 && emissions3.all (· < 25000) &&
    (!activity1Combustion || (powerKW3.length == 3 && powerKW3.all (· < 35000)))

/-- Source: DL 12/2020 [decreto] art. 27 n.º 2 (vigor 1900-01-01). An installation may be excluded if verified emissions (excluding biomass) were below
2500 t CO2e in each of the three years; no power condition. -/
def mayExcludeN2 (emissions3 : List Nat) : Bool := emissions3.length == 3 && emissions3.all (· < 2500)

/-- Source: DL 12/2020 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Hospitals may also be excluded. -/
def mayExcludeN3 (hospital : Bool) : Bool := hospital

/-- Source: DL 12/2020 [decreto] art. 27 n.os 1 a 3 (vigor 1900-01-01). Eligible for exclusion by any of the three routes. -/
def mayExclude (emissions3 powerKW3 : List Nat) (activity1Combustion hospital : Bool) : Bool :=
  mayExcludeN1 emissions3 powerKW3 activity1Combustion || mayExcludeN2 emissions3 || mayExcludeN3 hospital

/-- Exactly 25 000 t in any year is out; 24 999 is in. -/
theorem n1_emission_cliff :
    mayExcludeN1 [24999, 24999, 24999] [] false = true ∧ mayExcludeN1 [24999, 25000, 24999] [] false = false := by decide

/-- The 2500 t route has no power condition: a 40 MW combustion plant with 2000 t is excludable under n.º 2 but not n.º 1. -/
theorem n2_wider_than_n1_power :
    mayExcludeN1 [2000, 2000, 2000] [40000, 40000, 40000] true = false ∧ mayExcludeN2 [2000, 2000, 2000] = true := by decide

/-- Under 2500 t in each year always satisfies the emissions limb of n.º 1. -/
theorem n2_implies_n1_emissions (e : List Nat) (h : mayExcludeN2 e = true) :
    (e.length == 3 && e.all (· < 25000)) = true := by
  simp only [mayExcludeN2, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq, beq_iff_eq] at h ⊢
  exact ⟨h.1, fun x hx => by have := h.2 x hx; omega⟩

end Law.Acts.DL_12_2020.P001
