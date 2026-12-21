import Law.Common

/-!
# Regulamento da CMVM 3/2015 — venture capital, social entrepreneurship and specialised AIFs, batch 007

## Articles formalized (all [decreto])
4 (valuation criteria for unlisted venture-capital assets), 7 (20 % cap on assets of related entities in an OIAE),
9 (5 % paid-up capital, full by 12 months; 1 250 000 € minimum NAV; < 2/3 triggers a liquidation assembly within
40 days; approval by 1/4 of those present), 9-B (credit OIAE: maturity ≤ duration, 20 % liquidity cap from month 6,
20 % debt-securities cap), 9-C (20 % per-group exposure cap from month 12), 10 (qualified investor on request:
2 of 3 requirements, 500 000 €, 2 years, 3 years, written procedure, 5-year file retention), 12 (social
entrepreneurship funds: non-qualified investors up to 5 000 € with written declaration, insider exemption),
16 (annual report by 31 May of the following year), 17 (management regulation within 15 days),
18 (merger: subsequent communication 15 days / prior communication 30 days; balance-sheet freshness;
redemption right until 5 working days before effect).

## Modelling choices and readings
* Money in cents, percentages in milli-percent (`Law.Common`); caps are checked exactly by cross-multiplying.
* "meses" are calendar months (`addMonths`, day clamped to month end); "anos" are 12 months.
* Art. 4: n.º 3 (relevant transactions exist → use them) is read as overriding the free choice in n.º 1;
  n.º 4 limits a) to the 12 months after acquisition; e) only for participations in collective investment
  undertakings; f) only with written exceptional justification. Debt instruments (n.º 5–6) use d), or the
  acquisition-cost criterion in written-justified exceptional cases. Forwards (n.º 7) use any n.º 1 criterion
  (n.º 3 and 4 are not extended to them by the text).
* Art. 7: main reading aggregates all restricted issuers against the single 20 % cap; the per-entity reading is
  also encoded (`aggregate_implies_perEntity`).
* Art. 10 n.º 4 a): "nos últimos 3 anos" = a relevant trade on or after assessment date − 36 months.
  n.º 5: for legal persons, requirement c) is assessed on the person responsible for investments (input).
  The judgment in n.º 3 (capacity, understanding of risks) is a Bool input.
* Art. 12 a): "montante máximo de 5 000 €" read as the amount invested by that investor in the fund (input).
* Art. 17 / 18: day counts are calendar days; the articles do not state a counting rule.
* Art. 18 n.º 4 b) "trimestre anterior": main reading = previous calendar quarter; the alternative
  (3 months before the project date) is encoded and `quarter_readings_differ` shows they part.
* Art. 18 n.º 6: working days = Monday–Friday minus a holiday predicate (input).

## Notes (not findings)
* Art. 9 n.º 4: liquidation passes with a quarter of the participants present, counted by heads, so it can pass
  with three quarters of those present against (`liquidation_passes_against_majority`). Deliberately low bar.
* Art. 18 n.º 3 c) and e) refer to "operações referidas na alínea a) do n.º 2" (qualified-only funds); n.º 3 a)
  already requires approval by the assemblies for all mergers, so c) changes nothing.
* Art. 16 b), d), e) are revoked.

## Findings
* `liquidation_trigger_before_minimum_applies` (depends on the reading): art. 9 n.º 2 makes the
  1 250 000 € minimum apply only "a partir dos primeiros 12 meses de atividade", but n.º 3 ("valor
  inferior a dois terços do limite previsto no número anterior") carries no such time condition of
  its own. If the "limite previsto no número anterior" is only the amount, an OIAE with NAV below
  833 333,33 € during its first 12 months (e.g. a company with only 5 % paid up under n.º 1) must
  already convene a liquidation assembly, though n.º 2 does not yet require the minimum. If that
  limit includes its start after 12 months, n.º 3 only operates from then on and the defect
  disappears. `liquidationTrigger` encodes the first reading; no definition encodes the second. The
  regulation develops the regime approved by Lei 18/2015 (art. 1), which DL 27/2023, art. 9 b),
  revoked («O RJCRESIE»); no act in the DB revokes the regulation itself.

## Left out
The content of Annexes V–VII (art. 16, 17), the documentary list of art. 18 n.º 3 beyond the assembly approval
and depositary consent, the CVM art. 30 list (art. 10 n.º 1 a), an input), IFRS 9 valuation (art. 9-B n.º 6).
-/

namespace Law.Acts.Regulamento_da_CMVM_3_2015.P007
open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar months, clamping the day to the end of the target month. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) - k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `x ≤ r` milli-percent of `base`, exactly. -/
def withinPct (x base : Cents) (r : Rate) : Prop := x * 100000 ≤ base * r

instance (x base : Cents) (r : Rate) : Decidable (withinPct x base r) :=
  inferInstanceAs (Decidable (_ ≤ _))

/-! ## Art. 4 — valuation of unlisted venture-capital assets -/

inductive Criterion
  | acquisitionValue      -- n.º 1 a)
  | recentTransactions    -- n.º 1 b)
  | comparableMultiples   -- n.º 1 c)
  | discountedCashFlows   -- n.º 1 d)
  | lastPublishedNav      -- n.º 1 e)
  | otherInternational    -- n.º 1 f)
  | acquisitionCost       -- n.º 6
  deriving DecidableEq, Repr

inductive AssetKind
  | equityLike   -- non-debt unlisted instrument (n.º 1–4)
  | debt         -- credits and debt instruments (n.º 5–6)
  | forward      -- forward contract (n.º 7)
  deriving DecidableEq, Repr

structure ValuationCase where
  kind : AssetKind
  valuationDate : Date
  acquisitionDate : Date
  /-- Date of the latest materially relevant transaction by entities independent of the fund / companies. -/
  lastIndependentMaterialTx : Option Date
  /-- The asset is a participation in a collective investment undertaking (n.º 1 e)). -/
  isCIUParticipation : Bool
  /-- Exceptional situation, duly justified in writing (n.º 1 f), n.º 6). -/
  exceptionalWritten : Bool

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 4 n.º 1 b) (vigor 1900-01-01). A relevant transaction exists: material, independent, within the 12 months before valuation. -/
def hasRelevantTx (c : ValuationCase) : Bool :=
  match c.lastIndependentMaterialTx with
  | none => false
  | some d => decide (subMonths c.valuationDate 12 ≤ d) && decide (d ≤ c.valuationDate)

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Acquisition value usable only in the 12 months following acquisition. -/
def acquisitionValueUsable (c : ValuationCase) : Bool :=
  decide (c.valuationDate < addMonths c.acquisitionDate 12)

/-- Criteria allowed by n.º 1 alone, with the conditions attached to e) and f). -/
def n1Allowed (c : ValuationCase) : Criterion → Bool
  | .acquisitionValue => true
  | .recentTransactions => hasRelevantTx c
  | .comparableMultiples => true
  | .discountedCashFlows => true
  | .lastPublishedNav => c.isCIUParticipation
  | .otherInternational => c.exceptionalWritten
  | .acquisitionCost => false

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 4 n.º 1, n.º 3, n.º 4, n.º 5, n.º 6, n.º 7 (vigor 1900-01-01). Whether a valuation criterion is permitted for the asset. -/
def permitted (c : ValuationCase) (k : Criterion) : Bool :=
  match c.kind with
  | .debt => k == .discountedCashFlows || (k == .acquisitionCost && c.exceptionalWritten)
  | .forward => n1Allowed c k
  | .equityLike =>
      if hasRelevantTx c then k == .recentTransactions
      else n1Allowed c k && (k != .acquisitionValue || acquisitionValueUsable c)

/-- n.º 3: once a relevant transaction exists, it is the only permitted criterion for equity-like assets. -/
theorem relevantTx_forces_criterion (c : ValuationCase) (k : Criterion)
    (hk : c.kind = .equityLike) (ht : hasRelevantTx c = true) :
    permitted c k = true ↔ k = .recentTransactions := by
  simp [permitted, hk, ht]

/-- Every asset always has at least one permitted criterion (the rules never leave a case without one). -/
theorem always_some_criterion (c : ValuationCase) : ∃ k, permitted c k = true := by
  cases h : c.kind with
  | debt => exact ⟨.discountedCashFlows, by simp [permitted, h]⟩
  | forward => exact ⟨.discountedCashFlows, by simp [permitted, h, n1Allowed]⟩
  | equityLike =>
    by_cases ht : hasRelevantTx c = true
    · exact ⟨.recentTransactions, by simp [permitted, h, ht]⟩
    · exact ⟨.discountedCashFlows, by simp [permitted, h, ht, n1Allowed]⟩

/-- Debt instruments can never be valued at acquisition value (a)) nor by recent transactions. -/
theorem debt_no_acquisitionValue (c : ValuationCase) (h : c.kind = .debt) :
    permitted c .acquisitionValue = false ∧ permitted c .recentTransactions = false := by
  simp [permitted, h]

/-! ## Art. 7 — related-entity cap in specialised AIFs -/

/-- Relations of an issuer/guarantor to the OIAE (art. 7 n.º 2 a)–g)). -/
structure Issuer where
  promoter : Bool                     -- a)
  manager : Bool                      -- b)
  /-- Participation held in the OIAE, as share of its NAV, milli-percent (c)). -/
  holdingInFund : Rate
  groupOfManager : Bool               -- d)
  /-- Stake of the manager (or its group) in this entity's capital or votes, milli-percent (e)). -/
  managerStake : Rate
  depositaryOrRelated : Bool          -- f)
  officerOfListed : Bool              -- g)

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 7 n.º 2 a) a g) (vigor 1900-01-01). The issuer is one of the restricted entities (> 10 % holder; > 20 % stake). -/
def restricted (i : Issuer) : Bool :=
  i.promoter || i.manager || decide (i.holdingInFund > 10000) || i.groupOfManager ||
  decide (i.managerStake > 20000) || i.depositaryOrRelated || i.officerOfListed

/-- A position held directly or indirectly (n.º 3 includes usufruct, power to dispose, beneficial ownership). -/
structure Position where
  issuer : Issuer
  value : Cents

def restrictedExposure : List Position → Cents
  | [] => 0
  | p :: ps => (if restricted p.issuer then p.value else 0) + restrictedExposure ps

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 7 n.º 2, n.º 3 (vigor 1900-01-01). Aggregate reading: all restricted positions together ≤ 20 % of NAV. -/
def art7Compliant (nav : Cents) (ps : List Position) : Prop :=
  withinPct (restrictedExposure ps) nav 20000

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Per-entity reading: each restricted position ≤ 20 % of NAV. -/
def art7CompliantPerEntity (nav : Cents) (ps : List Position) : Prop :=
  ∀ p ∈ ps, restricted p.issuer = true → withinPct p.value nav 20000

theorem restrictedExposure_nonneg (ps : List Position) (hnn : ∀ p ∈ ps, (0 : Int) ≤ p.value) :
    (0 : Int) ≤ restrictedExposure ps := by
  induction ps with
  | nil => simp [restrictedExposure]
  | cons r rs ih =>
    have h1 : (0 : Int) ≤ r.value := hnn r (by simp)
    have h2 := ih (fun x hx => hnn x (List.mem_cons_of_mem _ hx))
    simp only [restrictedExposure]
    split <;> simp only [Cents] at * <;> omega

theorem restrictedExposure_ge (ps : List Position) (hnn : ∀ p ∈ ps, (0 : Int) ≤ p.value) :
    ∀ p ∈ ps, restricted p.issuer = true → (p.value : Int) ≤ restrictedExposure ps := by
  induction ps with
  | nil => simp
  | cons q qs ih =>
    intro p hp hr
    have hrest := restrictedExposure_nonneg qs (fun x hx => hnn x (List.mem_cons_of_mem _ hx))
    rcases List.mem_cons.mp hp with h | h
    · subst h; simp only [restrictedExposure, hr, if_true]; simp only [Cents] at *; omega
    · have := ih (fun x hx => hnn x (List.mem_cons_of_mem _ hx)) p h hr
      have hq : (0 : Int) ≤ q.value := hnn q (by simp)
      simp only [restrictedExposure]; split <;> simp only [Cents] at * <;> omega

/-- The aggregate reading is stricter: it implies the per-entity reading (non-negative positions). -/
theorem aggregate_implies_perEntity (nav : Cents) (ps : List Position) (hnn : ∀ p ∈ ps, (0 : Int) ≤ p.value)
    (h : art7Compliant nav ps) : art7CompliantPerEntity nav ps := by
  intro p hp hr
  have h1 : (p.value : Int) ≤ restrictedExposure ps := restrictedExposure_ge ps hnn p hp hr
  have h2 : (restrictedExposure ps : Int) * 100000 ≤ nav * 20000 := h
  show (p.value : Int) * 100000 ≤ nav * 20000
  exact Int.le_trans (Int.mul_le_mul_of_nonneg_right h1 (by decide)) h2

/-! ## Art. 9 — capital and NAV of specialised AIFs -/

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Paid-up capital: ≥ 5 % at subscription, 100 % from the end of the first 12 months of activity. -/
def capitalPaidOk (start check : Date) (subscribed paid : Cents) : Prop :=
  (paid * 100000 ≥ subscribed * 5000) ∧ (addMonths start 12 ≤ check → paid ≥ subscribed)

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Minimum NAV 1 250 000 €. -/
def minNav : Cents := 125000000

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 9 n.º 2 (vigor 1900-01-01). NAV ≥ 1 250 000 € from the first 12 months of activity. -/
def navOk (start check : Date) (nav : Cents) : Prop :=
  addMonths start 12 ≤ check → nav ≥ minNav

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Liquidation trigger: NAV below two thirds of the n.º 2 limit (no time condition in the text). -/
def liquidationTrigger (nav : Cents) : Prop := nav * 3 < minNav * 2

instance (nav : Cents) : Decidable (liquidationTrigger nav) := inferInstanceAs (Decidable (_ < _))

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 9 n.º 3 (vigor 1900-01-01). The participants' assembly is held no later than 40 days after the shortfall is verified. -/
def assemblyTimely (verified assembly : Date) : Prop :=
  verified ≤ assembly ∧ assembly ≤ Date.addDays verified 40

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Liquidation approved by (at least) one quarter of the participants present. -/
def liquidationApproved (present inFavour : Nat) : Prop := inFavour * 4 ≥ present ∧ inFavour ≤ present

/-- Finding (depends on the reading): if the limit art. 9 n.º 3 refers to is only the amount, the
trigger can bite during the first 12 months, while the minimum NAV does not yet apply. If it
includes the start after 12 months, it cannot. -/
theorem liquidation_trigger_before_minimum_applies :
    navOk ⟨2024, 1, 1⟩ ⟨2024, 6, 1⟩ 10000000 ∧ liquidationTrigger 10000000 := by
  refine ⟨?_, by decide⟩
  intro h; exact absurd h (by decide)

/-- The trigger threshold is 833 333,33 € (2/3 of the minimum, not a whole number of cents). -/
theorem trigger_threshold (nav : Cents) : liquidationTrigger nav ↔ nav ≤ 83333333 := by
  unfold liquidationTrigger minNav; simp only [Cents] at *; omega

/-- Liquidation can pass with three quarters of those present not in favour. -/
theorem liquidation_passes_against_majority : liquidationApproved 100 25 ∧ 100 - 25 > 100 / 2 := by
  unfold liquidationApproved; decide

/-! ## Art. 9-B / 9-C — credit OIAE -/

structure CreditOIAE where
  start : Date
  /-- End of the OIAE's duration (`none` = no fixed term stated). -/
  endDate : Option Date
  totalAssets : Cents
  liquidity : Cents
  debtSecurities : Cents

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 9-B n.º 2 (vigor 1900-01-01). Credit maturity may not exceed the OIAE's duration. -/
def maturityOk (f : CreditOIAE) (maturity : Date) : Prop :=
  match f.endDate with
  | none => True
  | some e => maturity ≤ e

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 9-B n.º 3 a), n.º 3 b), n.º 5 (vigor 1900-01-01). Liquidity ≤ 20 % of assets from the first six months of activity; eligible debt securities ≤ 20 % of assets always. -/
def assetCapsOk (f : CreditOIAE) (today : Date) : Prop :=
  (addMonths f.start 6 ≤ today → withinPct f.liquidity f.totalAssets 20000) ∧
  withinPct f.debtSecurities f.totalAssets 20000

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 9-C (vigor 1900-01-01). From the first twelve months, credits per entity or controlled group ≤ 20 % of total assets. -/
def diversificationOk (f : CreditOIAE) (today : Date) (groupExposures : List Cents) : Prop :=
  addMonths f.start 12 ≤ today → ∀ x ∈ groupExposures, withinPct x f.totalAssets 20000

/-- The liquidity cap is in force from month 6, the concentration cap only from month 12. -/
theorem liquidity_cap_before_concentration_cap :
    let f : CreditOIAE := ⟨⟨2024, 1, 1⟩, none, 100, 50, 0⟩
    ¬ assetCapsOk f ⟨2024, 9, 1⟩ ∧ diversificationOk f ⟨2024, 9, 1⟩ [100] := by
  refine ⟨?_, ?_⟩
  · intro h; exact absurd (h.1 (by decide)) (by decide)
  · intro h; exact absurd h (by decide)

/-! ## Art. 10 — qualified investors on request -/

structure QualificationRequest where
  assessment : Date
  /-- Latest operation in the relevant market (n.º 4 a)). -/
  lastRelevantTrade : Option Date
  /-- Portfolio of financial instruments including cash deposits (n.º 4 b)). -/
  portfolio : Cents
  /-- Months in a financial-sector role requiring knowledge of the services (n.º 4 c); for a legal person,
  of the person responsible for its investments, n.º 5). -/
  financialRoleMonths : Nat
  /-- Documented assessment concludes capacity and understanding of risks (n.º 3). -/
  assessmentPositive : Bool
  writtenRequest : Bool          -- n.º 6 a)
  writtenNoticeOfGrant : Bool    -- n.º 6 b)
  autonomousDeclaration : Bool   -- n.º 6 c)

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 10 n.º 4 a) b) c), n.º 5 (vigor 1900-01-01). Number of requirements met: trade in last 3 years; portfolio > 500 000 €; ≥ 2 years in a financial role. -/
def requirementsMet (q : QualificationRequest) : Nat :=
  (match q.lastRelevantTrade with
   | some d => if subMonths q.assessment 36 ≤ d ∧ d ≤ q.assessment then 1 else 0
   | none => 0) +
  (if q.portfolio > 50000000 then 1 else 0) +
  (if q.financialRoleMonths ≥ 24 then 1 else 0)

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 10 n.º 2, n.º 3, n.º 4, n.º 6 (vigor 1900-01-01). Treatment as qualified investor on request is granted. -/
def qualifiedOnRequest (q : QualificationRequest) : Prop :=
  q.writtenRequest = true ∧ q.assessmentPositive = true ∧ requirementsMet q ≥ 2 ∧
  q.writtenNoticeOfGrant = true ∧ q.autonomousDeclaration = true

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 10 n.º 1 a), n.º 1 b) (vigor 1900-01-01). Qualified investor for marketing by non-intermediaries: CVM art. 30 n.º 1 list (input) or on request. -/
def qualified (cvm30 : Bool) (q : QualificationRequest) : Prop := cvm30 = true ∨ qualifiedOnRequest q

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 10 n.º 8 (vigor 1900-01-01). After notice that requirements lapsed, the investor is treated as non-qualified unless proof is given within the manager's deadline. -/
def remainsQualified (proofDate : Option Date) (deadline : Date) : Bool :=
  match proofDate with
  | some d => decide (d ≤ deadline)
  | none => false

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 10 n.º 9 (vigor 1900-01-01). Qualification documents are kept at least five years. -/
def mayDiscardDocs (filed today : Date) : Bool := decide (addMonths filed 60 ≤ today)

/-- Exactly 500 000 € does not satisfy b) ("que exceda"). -/
theorem portfolio_threshold_strict (q : QualificationRequest) (h : q.portfolio = 50000000)
    (hn : q.lastRelevantTrade = none) (hm : q.financialRoleMonths = 0) : requirementsMet q = 0 := by
  simp [requirementsMet, h, hn, hm]

/-- One requirement alone never suffices, however large the portfolio. -/
theorem one_requirement_insufficient (q : QualificationRequest) (hn : q.lastRelevantTrade = none)
    (hm : q.financialRoleMonths < 24) : ¬ qualifiedOnRequest q := by
  intro ⟨_, _, h, _⟩
  simp only [requirementsMet, hn] at h
  split at h <;> split at h <;> omega

/-! ## Art. 12 — social entrepreneurship funds and non-qualified investors -/

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 12 n.º 1 a) b), n.º 2 (vigor 1900-01-01). Marketing to a non-qualified investor allowed: ≤ 5 000 € and written risk declaration, unless an insider investing in the fund it manages. -/
def socialMarketingAllowed (amount : Cents) (writtenDeclaration insiderOwnFund : Bool) : Prop :=
  insiderOwnFund = true ∨ (amount ≤ 500000 ∧ writtenDeclaration = true)

/-- The insider exemption removes both the cap and the declaration. -/
theorem insider_no_cap (amount : Cents) : socialMarketingAllowed amount false true := Or.inl rfl

/-! ## Art. 16, 17 — reporting deadlines -/

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 16 (vigor 2021-07-01). Annual report, accounts and audit report for year `y` due by 31 May of `y + 1`. -/
def annualReportTimely (y : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨y + 1, 5, 31⟩)

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 17 (vigor 2021-07-01). Updated management regulation sent within 15 days of its approval or amendment. -/
def regulationTimely (approved sent : Date) : Bool := decide (sent ≤ Date.addDays approved 15)

/-! ## Art. 18 — mergers -/

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 18 n.º 2 a), n.º 2 b) (vigor 1900-01-01). Communication to the CMVM: qualified-only funds within 15 days after effect; others at least 30 days before effect. -/
def mergerCommunicationOk (qualifiedOnly : Bool) (effect comm : Date) : Prop :=
  if qualifiedOnly then effect ≤ comm ∧ comm ≤ Date.addDays effect 15
  else Date.addDays comm 30 ≤ effect

/-- First day of the calendar quarter preceding the one containing `t`. -/
def prevQuarterStart (t : Date) : Date :=
  let q := (t.m - 1) / 3
  if q = 0 then ⟨t.y - 1, 10, 1⟩ else ⟨t.y, 3 * (q - 1) + 1, 1⟩

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 18 n.º 4 a), n.º 4 b) (vigor 1900-01-01). Balance sheet usable: last year's, closed in the six months before the project; or one dated no earlier than the previous (calendar) quarter. -/
def balanceOk (project : Date) (isYearEnd : Bool) (balanceDate : Date) : Prop :=
  balanceDate ≤ project ∧
  ((isYearEnd = true ∧ subMonths project 6 ≤ balanceDate) ∨ prevQuarterStart project ≤ balanceDate)

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 18 n.º 4 b) (vigor 1900-01-01). Alternative reading of "trimestre anterior": no earlier than three months before the project date. -/
def balanceOkAlt (project : Date) (isYearEnd : Bool) (balanceDate : Date) : Prop :=
  balanceDate ≤ project ∧
  ((isYearEnd = true ∧ subMonths project 6 ≤ balanceDate) ∨ subMonths project 3 ≤ balanceDate)

instance (p : Date) (b : Bool) (d : Date) : Decidable (balanceOk p b d) := by
  unfold balanceOk; infer_instance
instance (p : Date) (b : Bool) (d : Date) : Decidable (balanceOkAlt p b d) := by
  unfold balanceOkAlt; infer_instance

/-- The two readings of "trimestre anterior" differ: a 31 January interim balance for a 15 May project. -/
theorem quarter_readings_differ :
    balanceOk ⟨2024, 5, 15⟩ false ⟨2024, 1, 31⟩ ∧ ¬ balanceOkAlt ⟨2024, 5, 15⟩ false ⟨2024, 1, 31⟩ := by
  decide

def isWorkingDay (holiday : Date → Bool) (d : Date) : Bool := Date.weekday d < 5 && !holiday d

/-- Previous working day (as a day number), searching back at most `fuel` days. -/
def prevWorking (holiday : Date → Bool) : Nat → Nat → Nat
  | 0, n => n - 1
  | f + 1, n => if isWorkingDay holiday (Date.ofDays (n - 1)) then n - 1 else prevWorking holiday f (n - 1)

def backWorking (holiday : Date → Bool) (n : Nat) : Nat → Nat
  | 0 => n
  | k + 1 => prevWorking holiday 366 (backWorking holiday n k)

/-- Source: Regulamento da CMVM 3/2015 [decreto] art. 18 n.º 6 (vigor 1900-01-01). Dissenting participants may request redemption until five working days before the merger takes effect. -/
def redemptionRequestTimely (holiday : Date → Bool) (effect request : Date) : Bool :=
  decide (request.toDays ≤ backWorking holiday effect.toDays 5)

/-- Effect on Monday 2024-06-17 with no holidays: last day to request is Monday 2024-06-10. -/
theorem redemption_example :
    redemptionRequestTimely (fun _ => false) ⟨2024, 6, 17⟩ ⟨2024, 6, 10⟩ = true ∧
    redemptionRequestTimely (fun _ => false) ⟨2024, 6, 17⟩ ⟨2024, 6, 11⟩ = false := by
  decide

/-- Prior communication (non-qualified) must precede the effect date; subsequent communication cannot. -/
theorem communication_sides (effect comm : Date) :
    mergerCommunicationOk true effect comm → effect ≤ comm := by
  intro h; simp [mergerCommunicationOk] at h; exact h.1

end Law.Acts.Regulamento_da_CMVM_3_2015.P007
