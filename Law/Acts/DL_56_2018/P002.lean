import Law.Common
import Law.Prazos.Counting

/-!
# Regime Geral dos Organismos de Investimento Coletivo (annex II to DL 56/2018) — mergers, dissolution and
# liquidation, closed OIA, managers (own funds, independence, replacement), records, third-country managers

## Articles formalized (`DL 56/2018 [anexo2]`)
36, 38, 40, 41, 42, 43, 44, 45, 48, 51, 60, 62, 64, 65, 71, 75, 77, 79-F, 87-A, 88, 96 (the whole batch).

## Modelling choices and readings
* Money is in cents; the supplementary own funds of art. 71 are in 10⁻⁵ cent (`Cents × Rate`, see `Law.Common`), with
  0,02 % = 20 milli-percent. Euro amounts of the text are converted to cents (1 € = 100).
* Dates are `Law.Date`, days are day numbers (`Date.toDays`). The statute says "dias" and "dias úteis" with no counting
  rule. "Dias úteis" are counted as business days (`Cal.biz`); plain "dias" are counted by a parameter `Counting`:
  `civil` (CC 279) or `admin` (CPA 87). Periods in months end on the corresponding day, moved to the next open day
  (`monthsEnd`). The calendar `C` is a parameter.
* A period in which the CMVM must decide and whose lapse is a deemed grant ("considera-se deferido/concedida"): the grant
  is dated on the day after the last day of the period, since the CMVM can still decide on the last day (`decided`).
  A decision notified late does not undo it.
* Matters left to judgment ("interesses dos participantes", "casos devidamente justificados", "adequado") are `Bool`
  inputs. Amounts left to other texts (initial capital, the CRR art. 97 floor) are parameters.
* 38 n.º 2: the right to redeem is exercisable on day `x` when informed and when at least five business days lie in
  `[x, calcDay)`; so the last day is the fifth business day before the date of the exchange terms.
* 42 n.º 1 c): read as: the resolution of the assembly is needed in both branches (documents allow it, or listing
  promised but not achieved in 12 months).
* 44 n.º 4: the 180 business days run from the day the dissolution takes effect (the text says "liquidação").
* 62 n.º 1: the 20 years bound the initial duration; an extension may be as long as the initial duration. The other
  reading (20 years in all) is `totalWithin20`, and `extension_void_at_twenty_years` shows its consequence.
* 75 n.º 4: "nos dois anos antecedentes" is read as: the relationship ended no more than two years (as `addMonths 24`)
  before the day of assessment.
* 96 n.º 6: the seven days run from the decision or, with no decision within the month, from the end of the month.

* 60 n.º 1 b) i): "respetivamente" is read as measuring an increase from the last increase and a reduction from the last
  reduction (reductions of the first part of n.º 3 are not counted), or from the constitution if there is none.
* 62 n.º 12 cites "alínea a) do n.º 10" and "alínea c) do n.º 10", and 62 n.º 5 puts the redemption "ao abrigo do n.º 2":
  the definitions follow the evident targets (n.º 9 a) and c); n.º 3), see the observations.
* 71 n.º 9: "as atividades referidas na alínea a) do n.º 2 do artigo 68.º e na alínea b) do artigo 69.º" is read as
  either activity sufficing.
* 77 n.º 1 and n.º 2: a request by the manager needs the documents to provide for it and the interests unaffected; a
  request by participants of a closed OIA needs reasons, and the CMVM's weighing is a `Bool` input.
* 96 n.º 6: the seven days run from the decision or, with no decision within the month, from the end of the month; the
  month runs from the filing of the request (n.º 4 says "receção", n.º 6 "apresentação": same day assumed).
* 96 n.º 1 and n.º 2 are combined: each case means the manager needs the CMVM's prior authorisation (or must file for it).
* Cross-references to art. 75 n.º 3 to 5 (in 51 n.º 3 and n.º 4), to the RGICSF (51 n.º 7, 65 n.º 2, 75 n.º 5) and to other
  articles of this Regime are not followed: 51 n.º 2 and n.º 5 are encoded on their own.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None. Anexo II republishes the RGOIC, which DL 27/2023 art. 9.º a) revoked («São revogados: a) O
RGOIC»), in force since 2023-05-29; the DB prints it here without that mark.

## Observations (not findings)
* `art62_n12_refs_missing`: in this annex, art. 62 n.º 12 a) cites the resolution «referida na
  alínea a) do n.º 10» and b) the request «referido na alínea c) do n.º 10»; n.º 10 has no alíneas,
  while n.º 9 has a) (the resolution) and c) (the request for admission). Withdrawn as a finding:
  the slip is only in the republication of 2018. The republished law, Lei 16/2015 [anexo] art. 62
  n.º 12, has «alínea a) do n.º 9» and «alínea c) do n.º 9», and the regime is revoked since
  2023-05-29.
* Art. 62 n.º 5 (`art62_n5_cites_n2`): this annex, which republishes the regime approved by Lei
  16/2015, has "cujo resgate seja pedido ao abrigo do disposto no n.º 2" (the communication to the
  CMVM), but the republished law itself, Lei 16/2015 [anexo] art. 62 n.º 5, has "ao abrigo do
  disposto no n.º 3", the redemption right of those who voted against. The slip is only in the
  republication. The DB shows Lei 16/2015 [anexo] art. 62 as revoked since 2023-05-29; art. 62 of
  this annex has no such mark.
* `window_may_close_before_effect`: the one month of 62 n.º 10 can end before the conversion takes effect (n.º 11).
* `required_ge_floor`, `required_cap_binds`: in art. 71 the cap of n.º 3 limits initial capital plus supplement; the CRR
  floor of n.º 4 applies above it.
* `extension_void_at_twenty_years`: under the reading where 20 years is the total, a 20-year fund cannot be extended.

## Left out
* 38 n.º 4 beyond the date rule (the rule is only that the date is the one of subscription in the merged UCITS), 36 n.º 3
  (the recommendation is optional, so nothing is required), 42 n.º 2 contents of the notices, 43 n.º 2 c) to e), n.º 12
  (CSC 162), 44 n.º 6 (revoked), 48 n.º 5, 62 n.º 2, n.º 6, n.º 12 and n.º 13, 65 n.º 3 and n.º 4 (liability and
  indemnity under a CMVM regulation), 75 n.º 6, 77 n.º 7, 87-A n.º 1 to n.º 3 and n.º 8, 88 n.º 5, 96 n.º 5.
-/

namespace Law.Acts.DL_56_2018.P002

open Law Law.Prazos

/-! ## Shared helpers -/

/-- How a period in plain "dias" is counted. -/
inductive Counting
  /-- Código Civil 279 -/
  | civil
  /-- Código do Procedimento Administrativo 87 -/
  | admin
  deriving DecidableEq, Repr

/-- Last day of a period of `n` "dias" that starts with an event on day `s`. -/
def Counting.lastDay (r : Counting) (C : Cal) (s n : Nat) : Nat :=
  match r with
  | .civil => ccEnd C s n
  | .admin => cpaEnd C false s n

/-- Last day of a period of `n` "dias úteis" that starts with an event on day `s`. -/
def bizEnd (C : Cal) (s n : Nat) : Nat := addC C.biz s n

/-- Last day of a period of `k` months after an event on `t`. -/
def monthsEnd (C : Cal) (t : Date) (k : Nat) : Nat := roll C.opn (addMonths t k).toDays

/-- The authorisation in force after an authority had until `deadline` to decide: a decision notified in time
(`(day, approved)`) rules; otherwise, with no decision in time, it is deemed granted from the next day. -/
def decided (deadline : Nat) (decision : Option (Nat × Bool)) : Option Nat :=
  match decision with
  | some (d, ok) => if d ≤ deadline then (if ok then some d else none) else some (deadline + 1)
  | none => some (deadline + 1)

/-- A refusal is only effective when it is notified within the period. -/
theorem refusal_only_in_time (deadline : Nat) (dec : Option (Nat × Bool)) (h : decided deadline dec = none) :
    ∃ d, dec = some (d, false) ∧ d ≤ deadline := by
  cases dec with
  | none => simp [decided] at h
  | some p =>
    obtain ⟨d, ok⟩ := p
    by_cases hd : d ≤ deadline <;> cases ok <;> simp [decided, hd] at h ⊢ <;> omega

/-- A deemed grant is never later than the day after the deadline. -/
theorem decided_le (deadline : Nat) (dec : Option (Nat × Bool)) (x : Nat) (h : decided deadline dec = some x) :
    x ≤ deadline + 1 := by
  cases dec with
  | none => simp [decided] at h; omega
  | some p =>
    obtain ⟨d, ok⟩ := p
    by_cases hd : d ≤ deadline <;> cases ok <;> simp [decided, hd] at h <;> omega

/-- Implication on `Bool`. -/
def imp (a b : Bool) : Bool := !a || b

/-! ## Art. 36 — content of the information on a merger -/

/-- Facts of the merger that decide which elements are required. -/
structure MergerFacts where
  /-- the merged (incorporado) UCITS charges a performance fee -/
  mergedPerfFee : Bool
  /-- the acquiring (incorporante) UCITS charges a performance fee -/
  acquiringPerfFee : Bool
  /-- the KIIDs of the UCITS involved have synthetic indicators in different categories or different significant risks -/
  riskDiffers : Bool
  /-- the tax regime of the participants may change -/
  taxMayChange : Bool
  /-- the terms of the merger include a cash payment -/
  cashPayment : Bool
  /-- a UCITS not authorised in Portugal is involved and its law makes a procedure of approval relevant -/
  foreignApprovalRelevant : Bool
  /-- the main elements are summarised at the start of the document -/
  summaryAtStart : Bool
  /-- cross-border merger -/
  crossBorder : Bool

/-- Which elements the information document contains. -/
structure MergerNotice where
  context : Bool
  repercussions : Bool
  rightsDifferences : Bool
  riskComparison : Bool
  chargesComparison : Bool
  mergedPerfFeeExplanation : Bool
  acquiringPerfFeeExplanation : Bool
  costAllocation : Bool
  mergedReallocation : Bool
  acquiringReallocation : Bool
  taxWarning : Bool
  specialRights : Bool
  adjustmentAccounts : Bool
  auditorReportCopy : Bool
  effectDate : Bool
  tradingSuspension : Bool
  foreignApprovalProcedure : Bool
  cashPaymentDateAndForm : Bool
  subscriptionRedemptionPeriod : Bool
  momentOfRights : Bool
  tacitMembership : Bool
  summaryCrossReferences : Bool
  plainLanguageExplanation : Bool

/-- Source: DL 56/2018 [anexo2] art. 36 n.º 1 a) (vigor 1900-01-01). The context and grounds of the merger. -/
def hasContext (n : MergerNotice) : Bool := n.context

/-- Source: DL 56/2018 [anexo2] art. 36 n.º 1 b) (vigor 1900-01-01). Repercussions for participants, with items i) to
viii); iv) only if the merged UCITS charges a performance fee, v) only if the acquiring one does, ii) only if the risk
categories or risks differ, and the tax warning when the tax regime may change. vi) is read as required in all cases. -/
def repercussionsComplete (f : MergerFacts) (n : MergerNotice) : Bool :=
  n.repercussions && n.rightsDifferences && imp f.riskDiffers n.riskComparison && n.chargesComparison &&
  imp f.mergedPerfFee n.mergedPerfFeeExplanation && imp f.acquiringPerfFee n.acquiringPerfFeeExplanation &&
  n.costAllocation && n.mergedReallocation && n.acquiringReallocation && imp f.taxMayChange n.taxWarning

/-- Source: DL 56/2018 [anexo2] art. 36 n.º 1 c) (vigor 1900-01-01). Special rights of participants, with the treatment
of adjustment accounts (i) and how to obtain the auditor's report (ii). -/
def specialRightsComplete (n : MergerNotice) : Bool :=
  n.specialRights && n.adjustmentAccounts && n.auditorReportCopy

/-- Source: DL 56/2018 [anexo2] art. 36 n.º 1 d) (vigor 1900-01-01). Procedural aspects and the expected effective date,
with the intention to suspend trading (i) and, if a foreign UCITS is involved and the procedure is relevant, how the
participants approve the merger and are informed of the result (ii). -/
def proceduralComplete (f : MergerFacts) (n : MergerNotice) : Bool :=
  n.effectDate && n.tradingSuspension && imp f.foreignApprovalRelevant n.foreignApprovalProcedure

/-- Source: DL 56/2018 [anexo2] art. 36 n.º 2 (vigor 1900-01-01). If the terms provide a cash payment, the information
states the proposed payment, with its date and form. -/
def cashPaymentInfoOk (f : MergerFacts) (n : MergerNotice) : Bool := imp f.cashPayment n.cashPaymentDateAndForm

/-- Source: DL 56/2018 [anexo2] art. 36 n.º 4 (vigor 1900-01-01). Also: the period of subscription and redemption, the
moment from which non-exercising participants hold rights in the acquiring UCITS, and that those who vote against or
abstain and do not exercise their rights become participants in it if approved by majority. -/
def membershipInfoOk (n : MergerNotice) : Bool := n.subscriptionRedemptionPeriod && n.momentOfRights && n.tacitMembership

/-- Source: DL 56/2018 [anexo2] art. 36 n.º 5 (vigor 1900-01-01). If the main elements are summarised at the start, the
summary refers to the parts with the developed information. -/
def summaryRefsOk (f : MergerFacts) (n : MergerNotice) : Bool := imp f.summaryAtStart n.summaryCrossReferences

/-- Source: DL 56/2018 [anexo2] art. 36 n.º 6 (vigor 1900-01-01). In a cross-border merger, the terms and procedures of
the other UCITS that differ from the Portuguese ones are explained in non-technical language. -/
def plainLanguageOk (f : MergerFacts) (n : MergerNotice) : Bool := imp f.crossBorder n.plainLanguageExplanation

/-- Source: DL 56/2018 [anexo2] art. 36 n.º 1 (vigor 1900-01-01). The information is complete when every part holds
(n.º 3, the optional recommendation of the UCITS, is not required). -/
def mergerNoticeComplete (f : MergerFacts) (n : MergerNotice) : Bool :=
  hasContext n && repercussionsComplete f n && specialRightsComplete n && proceduralComplete f n &&
  cashPaymentInfoOk f n && membershipInfoOk n && summaryRefsOk f n && plainLanguageOk f n

/-- A merger with no performance fees, no differences of risk, no tax change, no cash and no foreign element needs
fewer elements: the conditional ones are not required. -/
theorem conditional_elements_not_required (n : MergerNotice) :
    repercussionsComplete ⟨false, false, false, false, false, false, false, false⟩
      { n with riskComparison := false, mergedPerfFeeExplanation := false, acquiringPerfFeeExplanation := false,
               taxWarning := false } = (n.repercussions && n.rightsDifferences && n.chargesComparison &&
        n.costAllocation && n.mergedReallocation && n.acquiringReallocation) := by
  simp [repercussionsComplete, imp]

/-! ## Art. 38 — right to redeem -/

/-- Number of business days in `[a, b)`. -/
def bizCount (C : Cal) (a b : Nat) : Nat :=
  ((List.range (b - a)).filter (fun i => C.biz (a + i))).length

theorem bizCount_le (C : Cal) (a b : Nat) : bizCount C a b ≤ b - a := by
  unfold bizCount
  exact Nat.le_trans (List.length_filter_le _ _) (by simp)

/-- The right of the participants of the UCITS involved in a merger to redeem (or exchange) can be
exercised from the day they are informed (`informed`) and ends five business days before the day
fixed for calculating the exchange terms (`calcDay`): it is exercisable on `x` when there are at
least five business days from `x`, which counts, to the eve of `calcDay`.

Source: DL 56/2018 [anexo2] art. 38 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 b)
(vigor 1900-01-01), counted back. -/
def redemptionRightOpen (C : Cal) (informed calcDay x : Nat) : Bool :=
  decide (informed ≤ x) && decide (5 ≤ bizCount C x calcDay)

/-- With the exchange terms calculated on Friday 20 March 2026, the last day is Friday the 13th: on
Sunday the 15th the right has ended. -/
example :
    let informed := Date.toDays ⟨2026, 3, 2⟩
    let calcDay := Date.toDays ⟨2026, 3, 20⟩
    redemptionRightOpen pt informed calcDay (Date.toDays ⟨2026, 3, 13⟩) = true ∧
    redemptionRightOpen pt informed calcDay (Date.toDays ⟨2026, 3, 15⟩) = false := by
  decide +kernel

/-- The right ends at least five days before the calculation day, and never opens if the information comes later. -/
theorem redemption_right_ends_early (C : Cal) (informed calcDay x : Nat)
    (h : redemptionRightOpen C informed calcDay x = true) : informed ≤ x ∧ x + 5 ≤ calcDay := by
  simp only [redemptionRightOpen, Bool.and_eq_true, decide_eq_true_eq] at h
  have := bizCount_le C x calcDay
  omega

/-- If the participants are informed fewer than five days before the calculation day, there is no day to exercise it. -/
theorem no_window_if_informed_late (C : Cal) (informed calcDay : Nat) (h : calcDay < informed + 5) :
    ∀ x, redemptionRightOpen C informed calcDay x = false := by
  intro x
  cases hx : redemptionRightOpen C informed calcDay x with
  | false => rfl
  | true =>
    have := redemption_right_ends_early C informed calcDay x hx
    omega

/-- Source: DL 56/2018 [anexo2] art. 38 n.º 1 (vigor 1900-01-01). The redemption is free of charges other than those the
UCITS retains to cover disinvestment costs; the exchange is into units of a similar UCITS of the same or a connected
manager (`exchangeTargetOk`, if it is possible). -/
def redemptionChargeOk (charge divestmentCost : Cents) : Bool := decide (charge ≤ divestmentCost)

/-- Source: DL 56/2018 [anexo2] art. 38 n.º 1 (vigor 1900-01-01). The exchange alternative requires a UCITS with a
similar investment policy managed by the same manager or one with the same administration body, in a control relation or
with a qualifying holding. -/
def exchangeTargetOk (similarPolicy sameManager connectedManager : Bool) : Bool :=
  similarPolicy && (sameManager || connectedManager)

/-- Source: DL 56/2018 [anexo2] art. 38 n.º 3 (vigor 1900-01-01). Subscription and redemption in the UCITS involved may
be suspended, immediately before the merger, for a period no longer than the greatest of the maximum payment periods of
redemptions of those UCITS (all in the same unit). -/
def suspensionOk (period : Nat) (maxPaymentPeriods : List Nat) : Bool :=
  decide (period ≤ maxPaymentPeriods.foldl max 0)

/-- Source: DL 56/2018 [anexo2] art. 38 n.º 4 (vigor 1900-01-01). For redemptions after the merger, the subscription date
of the units received is the date they were subscribed in the merged UCITS. -/
def subscriptionDateAfterMerger (subscribedInMerged _mergerDate : Date) : Date := subscribedInMerged

/-! ## Art. 40 — effective date and nullity -/

/-- Source: DL 56/2018 [anexo2] art. 40 n.º 1 (vigor 1900-01-01). The merger takes effect within 90 days of the
notification of the CMVM's authorisation, or the authorisation lapses. `effect` is the day it took effect, if it did. -/
def authorisationLapsed (r : Counting) (C : Cal) (notified : Nat) (effect : Option Nat) : Bool :=
  match effect with
  | some e => decide (r.lastDay C notified 90 < e)
  | none => true

/-- Source: DL 56/2018 [anexo2] art. 40 n.º 2 and n.º 5 (vigor 1900-01-01). The merger takes effect on the day of
subscription of units of the acquiring UCITS, which is also the day for the exchange terms and, for cash payments, for
the net asset value. If the acquiring UCITS is not established in Portugal the date is the one its State's law fixes. -/
def mergerEffectDate (acquiringInPortugal : Bool) (subscription foreignDate : Nat) : Nat :=
  if acquiringInPortugal then subscription else foreignDate

/-- Source: DL 56/2018 [anexo2] art. 40 n.º 3 (vigor 1900-01-01). The entry into force is made public at once through
the means of art. 163 n.º 1 and notified to the CMVM and, if applicable, to the home authority of the other UCITS. -/
def effectPublicationOk (published notifiedCMVM homeAuthorityApplies notifiedHome : Bool) : Bool :=
  published && notifiedCMVM && imp homeAuthorityApplies notifiedHome

/-- Source: DL 56/2018 [anexo2] art. 40 n.º 4 (vigor 1900-01-01). A merger that has taken effect cannot be declared null. -/
def canBeDeclaredNull (hasTakenEffect : Bool) : Bool := !hasTakenEffect

/-- Within the 90 days the merger can still take effect on the last day, never after. -/
theorem lapse_iff (r : Counting) (C : Cal) (n e : Nat) :
    authorisationLapsed r C n (some e) = true ↔ r.lastDay C n 90 < e := by
  simp [authorisationLapsed]

/-! ## Art. 41 — effects of the merger -/

/-- Source: DL 56/2018 [anexo2] art. 41 n.º 1 c) (vigor 1900-01-01). If the merger plan provides for it, participants
may receive a cash payment of at most 10 % of the net asset value of their units in the merged UCITS. -/
def cashPaymentOk (provided : Bool) (cash nav : Cents) : Bool :=
  if provided then decide (0 ≤ cash) && decide (10 * cash ≤ nav) else decide (cash = 0)

/-- Source: DL 56/2018 [anexo2] art. 41 n.º 1 b) (vigor 1900-01-01). Participants of the merged UCITS receive units of
the acquiring one in proportion to the value, at the date of the merger, of the units they held: the units received
`n₁`, `n₂` of two holders with values `v₁`, `v₂` satisfy `v₁ n₂ = v₂ n₁`. -/
def proportionalUnits (v₁ n₁ v₂ n₂ : Nat) : Bool := decide (v₁ * n₂ = v₂ * n₁)

/-- Source: DL 56/2018 [anexo2] art. 41 n.º 1 a) and n.º 2 (vigor 1900-01-01). All assets pass to the acquiring UCITS;
in the mergers of art. 2 n.º 1 w) i) and ii) (`fullMerger`) also the liabilities pass and the merged UCITS is extinguished. -/
def effectsHold (fullMerger assetsTransferred liabilitiesTransferred extinguished : Bool) : Bool :=
  assetsTransferred && imp fullMerger (liabilitiesTransferred && extinguished)

/-- Source: DL 56/2018 [anexo2] art. 41 n.º 3 (vigor 1900-01-01). The acquiring UCITS's manager immediately confirms in
writing to its depositary that the transfer of assets and liabilities (when there is one) is complete. -/
def depositaryConfirmationOk (transferCompleted confirmedInWriting : Bool) : Bool := imp transferCompleted confirmedInWriting

/-- A cash payment never exceeds a tenth of the value of the units, whatever the plan. -/
theorem cash_never_above_tenth (p : Bool) (cash nav : Int) (hnav : 0 ≤ nav) (h : cashPaymentOk p cash nav = true) :
    10 * cash ≤ nav := by
  cases p
  · simp [cashPaymentOk] at h
    have h' : cash = 0 := h
    omega
  · simp [cashPaymentOk] at h
    exact h.2

/-! ## Art. 42 — dissolution -/

/-- Causes of dissolution (42 n.º 1 a) to g)). -/
inductive DissolutionCause
  | termElapsed | managerDecision | participantsResolution | companyContract | authorisationLapsed
  | authorisationRevoked | managerCeased
  deriving DecidableEq, Repr

/-- Facts for the causes. -/
structure DissolutionFacts where
  termElapsed : Bool
  /-- decision of the manager, based on the interest of participants (judgment) -/
  managerDecisionInInterest : Bool
  closedOIA : Bool
  assemblyResolved : Bool
  regulationAllowsResolution : Bool
  regulationProvidesListing : Bool
  /-- units were admitted to trading within 12 months of the constitution -/
  listedWithin12Months : Bool
  /-- the situation provided for in the company contract (company-form undertakings) -/
  companyContractSituation : Bool
  authorisationLapsed : Bool
  authorisationRevoked : Bool
  /-- the manager can no longer perform (cancelled registration, dissolution, other reason): day of the fact -/
  managerFactDay : Option Nat
  /-- day on which the CMVM declared that the manager cannot be replaced -/
  cmvmDeclarationDay : Option Nat

/-- Source: DL 56/2018 [anexo2] art. 42 n.º 1 (vigor 1900-01-01). Whether each cause is present. For g) the CMVM must
declare the impossibility of replacement within 30 days of the fact. For c) the resolution of the assembly is needed
in closed OIA, and the documents must allow it, or provide for trading that did not happen within 12 months. -/
def DissolutionCause.holds (r : Counting) (C : Cal) (f : DissolutionFacts) : DissolutionCause → Bool
  | .termElapsed => f.termElapsed
  | .managerDecision => f.managerDecisionInInterest
  | .participantsResolution =>
    f.closedOIA && f.assemblyResolved &&
      (f.regulationAllowsResolution || (f.regulationProvidesListing && !f.listedWithin12Months))
  | .companyContract => f.companyContractSituation
  | .authorisationLapsed => f.authorisationLapsed
  | .authorisationRevoked => f.authorisationRevoked
  | .managerCeased =>
    match f.managerFactDay, f.cmvmDeclarationDay with
    | some d, some t => decide (d ≤ t) && decide (t ≤ r.lastDay C d 30)
    | _, _ => false

/-- Source: DL 56/2018 [anexo2] art. 42 n.º 3 (vigor 1900-01-01). The dissolution takes effect from the publication
(causes a) to e)) or from the notification of the CMVM's decision (f) and g)). -/
def dissolutionEffectDay (c : DissolutionCause) (publication notification : Nat) : Nat :=
  match c with
  | .authorisationRevoked | .managerCeased => notification
  | _ => publication

/-- Notices required on dissolution. -/
inductive Notice
  | toCMVM | publishCMVMSystem | eachParticipant | publicNotice
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 42 n.º 2 (vigor 1900-01-01). The fact is immediately communicated to the CMVM in
cases a) to e); published in the CMVM's disclosure system (on notification of the decision in f) and g), at once after the
communication otherwise); communicated to each participant; and notified to the public in the places of marketing. -/
def noticesRequired (c : DissolutionCause) : List Notice :=
  (match c with
   | .authorisationRevoked | .managerCeased => []
   | _ => [Notice.toCMVM]) ++ [Notice.publishCMVMSystem, Notice.eachParticipant, Notice.publicNotice]

/-- The communication to the CMVM is required exactly in causes a) to e); all other notices in every cause. -/
theorem notices_shape (c : DissolutionCause) :
    (Notice.toCMVM ∈ noticesRequired c ↔ c ≠ .authorisationRevoked ∧ c ≠ .managerCeased) ∧
    Notice.publishCMVMSystem ∈ noticesRequired c ∧ Notice.eachParticipant ∈ noticesRequired c ∧
    Notice.publicNotice ∈ noticesRequired c := by
  cases c <;> simp [noticesRequired]

/-- Source: DL 56/2018 [anexo2] art. 42 n.º 4 (vigor 1900-01-01). From the dissolution, subscription and redemption are
suspended at once and the undertaking enters into liquidation. -/
def subscriptionOrRedemptionAllowed (dissolutionEffective : Bool) : Bool := !dissolutionEffective

/-! ## Art. 43 — liquidation, distribution and extinction -/

/-- Who is the liquidator. -/
inductive Liquidator | manager | other
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 43 n.º 1 (vigor 1900-01-01). The manager is the liquidator unless the constitutive
documents say otherwise or the CMVM designates another person. The CMVM may designate in causes f) and g) and, in duly
justified cases, in causes a) to d). The remuneration, fixed by the CMVM, is borne by the manager. -/
def mayDesignateOther (c : DissolutionCause) (justified : Bool) : Bool :=
  match c with
  | .authorisationRevoked | .managerCeased => true
  | .termElapsed | .managerDecision | .participantsResolution | .companyContract => justified
  | .authorisationLapsed => false

def liquidator (docsOtherwise cmvmDesignates : Bool) (c : DissolutionCause) (justified : Bool) : Liquidator :=
  if docsOtherwise || (cmvmDesignates && mayDesignateOther c justified) then .other else .manager

/-- Source: DL 56/2018 [anexo2] art. 43 n.º 1 (vigor 1900-01-01). When the CMVM designates the liquidator, its
remuneration is fixed by the CMVM and is borne by the managing entity. -/
def liquidatorRemunerationBorneByManager (cmvmDesignated : Bool) : Bool := cmvmDesignated

/-- Cause e) (lapse of authorisation) is the one cause in which the CMVM may never designate another liquidator. -/
theorem lapse_never_designated (j : Bool) : mayDesignateOther .authorisationLapsed j = false := rfl

/-- Source: DL 56/2018 [anexo2] art. 43 n.º 2 a) (vigor 1900-01-01). During liquidation the duties of information on the
value of the units of OICVM and OIAVM are suspended (`kindHasDuty`: the undertaking is an OICVM or an OIAVM). -/
def unitValueInfoDutyApplies (kindHasDuty inLiquidation : Bool) : Bool := kindHasDuty && !inLiquidation

/-- Source: DL 56/2018 [anexo2] art. 43 n.º 2 b) (vigor 1900-01-01). A monthly explanatory memorandum to the CMVM is
due only for OII (real estate undertakings). -/
def monthlyMemorandumRequired (isOII : Bool) : Bool := isOII

/-- Source: DL 56/2018 [anexo2] art. 43 n.º 3 (vigor 1900-01-01). The final liquidation value per unit is disclosed within
five business days after it is determined. -/
def finalValueDisclosureOk (C : Cal) (determined disclosed : Nat) : Bool :=
  decide (disclosed ≤ bizEnd C determined 5)

/-- Source: DL 56/2018 [anexo2] art. 43 n.º 4 (vigor 1900-01-01). Counted from the final value, payment may take no more
than five business days beyond the term for paying a redemption, unless the CMVM authorises longer (`authorised`). The
two terms are in business days. -/
def liquidationPaymentOk (redemptionTerm paymentTerm : Nat) (authorised : Bool) : Bool :=
  authorised || decide (paymentTerm ≤ redemptionTerm + 5)

/-- Source: DL 56/2018 [anexo2] art. 43 n.º 5 (vigor 1900-01-01). A closed undertaking may make partial repayments
during liquidation, by reducing capital, if all charges (liquidation included) are assured and the assembly approves,
unless the management regulation dispenses with it. -/
def partialRepaymentOk (closed chargesAssured assemblyApproved regulationDispenses : Bool) : Bool :=
  closed && chargesAssured && (assemblyApproved || regulationDispenses)

/-- Source: DL 56/2018 [anexo2] art. 43 n.º 6 (vigor 1900-01-01). The liquidation accounts go to the CMVM within five
business days of the closing of the liquidation (which occurs at payment) or, for company-form undertakings, on the
day of the commercial registration of the closing. -/
def accountsDeadline (C : Cal) (companyForm : Bool) (paymentDay registrationDay : Nat) : Nat :=
  if companyForm then registrationDay else bizEnd C paymentDay 5

/-- Source: DL 56/2018 [anexo2] art. 43 n.º 7 (vigor 1900-01-01). The undertaking is extinct on the day of the commercial
registration of the closing (company form) or on the day the CMVM receives the liquidation accounts (otherwise). -/
def extinctionDay (companyForm : Bool) (registrationDay accountsReceivedDay : Nat) : Nat :=
  if companyForm then registrationDay else accountsReceivedDay

/-- Source: DL 56/2018 [anexo2] art. 43 n.º 9 (vigor 1900-01-01). The balance of the amount held for the real estate
guarantee is shared among participants according to their units at the close of liquidation; each gets
`balance × units / totalUnits` (rounding down; the statute does not say). -/
def guaranteeShare (balance : Nat) (units totalUnits : Nat) : Nat := balance * units / totalUnits

theorem guaranteeShare_le (balance units total : Nat) (h : units ≤ total) :
    guaranteeShare balance units total ≤ balance := by
  unfold guaranteeShare
  rcases Nat.eq_zero_or_pos total with rfl | hp
  · simp
  · exact Nat.div_le_of_le_mul (by rw [Nat.mul_comm total balance]; exact Nat.mul_le_mul_left balance h)

/-- Source: DL 56/2018 [anexo2] art. 43 n.º 8 (vigor 1900-01-01). When the OII is the real estate developer and the
buyers' legal guarantee ends after the OII is extinct, the managing entity holds in trust the amount it considers
reasonable (judgment: `reasonableAmount`) to cover the costs of that liability; the amount held is `reasonableAmount`
in exactly that case, otherwise nothing. -/
def guaranteeAmountHeld (isDeveloper : Bool) (guaranteeEnd extinction : Nat) (reasonableAmount : Cents) : Cents :=
  if isDeveloper && decide (extinction < guaranteeEnd) then reasonableAmount else 0

/-- Source: DL 56/2018 [anexo2] art. 43 n.º 10 (vigor 1900-01-01). An asset that cannot be liquidated in time may be
held for the participants in an account with the depositary only if all of a) to f) hold: not real estate (or a real
estate company), valued at zero, no loss for the manager, impossibility due to lack of buyer or similar, not foreseeably
temporary, and the manager's three undertakings are in the liquidation report. -/
def mayHoldAssetForParticipants (realEstate valuedAtZero noLossToManager causeAdequate notTemporary undertakings : Bool) :
    Bool :=
  !realEstate && valuedAtZero && noLossToManager && causeAdequate && notTemporary && undertakings

/-- Source: DL 56/2018 [anexo2] art. 43 n.º 11 (vigor 1900-01-01). The option is subject to prior communication to the
CMVM, which may oppose within 15 days of it, unless the undertaking is aimed exclusively at professional investors or
is of private subscription. -/
def holdOptionBlocked (r : Counting) (C : Cal) (professionalOnly privateSubscription : Bool) (communicated : Nat)
    (opposition : Option Nat) : Bool :=
  match opposition with
  | some o => !(professionalOnly || privateSubscription) && decide (o ≤ r.lastDay C communicated 15)
  | none => false

/-! ## Art. 44 — requirements of liquidation -/

/-- Source: DL 56/2018 [anexo2] art. 44 n.º 1 (vigor 1900-01-01). Dissolution by decision of the manager (art. 42 n.º 1 b)
is possible only if the undertaking has been active for at least one year. -/
def managerDecisionAllowed (activeSince decision : Date) : Bool :=
  decide ((addMonths activeSince 12).toDays ≤ decision.toDays)

/-- Source: DL 56/2018 [anexo2] art. 44 n.º 2 (vigor 1900-01-01). Once the dissolution takes effect the liquidation is
irreversible, except for private-subscription OIA. -/
def liquidationReversible (dissolutionEffective privateSubscriptionOIA : Bool) : Bool :=
  !dissolutionEffective || privateSubscriptionOIA

/-- Source: DL 56/2018 [anexo2] art. 44 n.º 3 (vigor 1900-01-01). The dissolution of an undertaking traded on a market
excludes its units from trading at once. -/
def mustBeDelisted (tradedOnMarket dissolved : Bool) : Bool := tradedOnMarket && dissolved

/-- Source: DL 56/2018 [anexo2] art. 44 n.º 4 (vigor 1900-01-01). After a liquidation by decision of the manager, the same
manager or promoter may not, without CMVM authorisation, constitute within 180 business days a new undertaking with an
identical investment policy. `dissolutionDay` is the day the dissolution took effect. -/
def newUndertakingBarred (C : Cal) (byManagerDecision sameManagerOrPromoter identicalPolicy cmvmAuthorised : Bool)
    (dissolutionDay constitutionDay : Nat) : Bool :=
  byManagerDecision && sameManagerOrPromoter && identicalPolicy && !cmvmAuthorised &&
    decide (constitutionDay ≤ bizEnd C dissolutionDay 180)

/-- Source: DL 56/2018 [anexo2] art. 44 n.º 5 (vigor 1900-01-01). In liquidation, financial instruments not admitted to a
regulated market may not be sold on a valuation more than 15 business days old. -/
def saleValuationOk (C : Cal) (admittedToRegulatedMarket : Bool) (valuation sale : Nat) : Bool :=
  admittedToRegulatedMarket || decide (sale ≤ bizEnd C valuation 15)

/-- Source: DL 56/2018 [anexo2] art. 44 n.º 7 (vigor 1900-01-01). If a participant cannot be paid the proceeds within the
term set for completing the liquidation, the liquidator takes the steps needed to safeguard the right (such as depositing
the amounts due) and tells the CMVM at once: the duty arises exactly when payment within the term was not possible. -/
def unpaidParticipantProcedureDue (paymentPossibleInTerm : Bool) : Bool := !paymentPossibleInTerm

/-! ## Art. 45 — term for liquidation -/

/-- Kinds of undertaking with their own term. -/
inductive Kind | oicvm | oiavm | oianf | oii
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 45 n.º 1 (vigor 1900-01-01). The liquidation, from the day of dissolution, may not
exceed 15 business days (OICVM), 30 business days (OIAVM), two months (OIAnF) or one year (OII). -/
def maxLiquidationEnd (C : Cal) (k : Kind) (dissolution : Date) : Nat :=
  match k with
  | .oicvm => bizEnd C dissolution.toDays 15
  | .oiavm => bizEnd C dissolution.toDays 30
  | .oianf => monthsEnd C dissolution 2
  | .oii => monthsEnd C dissolution 12

/-- Source: DL 56/2018 [anexo2] art. 45 n.º 1 and n.º 2 (vigor 1900-01-01). The liquidation ends in time when it ends by
the term above, unless the constitutive documents fix another term or the CMVM has extended it (`otherEnd`: the last
day then allowed). -/
def liquidationInTime (C : Cal) (k : Kind) (dissolution : Date) (otherEnd : Option Nat) (ended : Nat) : Bool :=
  decide (ended ≤ (otherEnd.getD (maxLiquidationEnd C k dissolution)))

/-- Source: DL 56/2018 [anexo2] art. 45 n.º 3 and n.º 4 (vigor 1900-01-01). The CMVM decides on the extension within 20
days of the complete request; the decision takes effect when a grant is notified; with no decision by the end of the
period the extension is deemed granted (from the day after). The result is the day the extension takes effect. -/
def extensionEffective (r : Counting) (C : Cal) (requestComplete : Nat) (decision : Option (Nat × Bool)) :
    Option Nat :=
  decided (r.lastDay C requestComplete 20) decision

/-- The deemed grant of 45 n.º 4 means a refusal notified after the 20 days changes nothing. -/
theorem late_refusal_ignored (r : Counting) (C : Cal) (s d : Nat) (h : r.lastDay C s 20 < d) :
    extensionEffective r C s (some (d, false)) = some (r.lastDay C s 20 + 1) := by
  simp [extensionEffective, decided]; omega

/-- The business-day term of an OIAVM ends no earlier than that of an OICVM, for the same dissolution. -/
theorem oicvm_le_oiavm (C : Cal) (d : Date) : maxLiquidationEnd C .oicvm d ≤ maxLiquidationEnd C .oiavm d := by
  simpa [maxLiquidationEnd, bizEnd] using addC_mono_k C.biz d.toDays (show 15 ≤ 30 by omega)

/-! ## Art. 48 — reversal of liquidation -/

/-- Source: DL 56/2018 [anexo2] art. 48 n.º 1 (vigor 1900-01-01). The liquidation of a private-subscription OIA may be
reversed with the CMVM's authorisation, but not before the assembly has approved, before the liabilities are settled
(save those whose holders expressly waive reimbursement), nor while the causes of dissolution subsist. -/
def reversalAllowed (privateSubscriptionOIA cmvmAuthorised assemblyApproved liabilitiesSettledOrWaived
    causesOfDissolutionPersist : Bool) : Bool :=
  privateSubscriptionOIA && cmvmAuthorised && assemblyApproved && liabilitiesSettledOrWaived && !causesOfDissolutionPersist

/-- Source: DL 56/2018 [anexo2] art. 48 n.º 2 (vigor 1900-01-01). Participants who voted against the reversal may always
redeem, without the redemption fee. -/
def redemptionFee (votedAgainstReversal : Bool) (fee : Cents) : Cents := if votedAgainstReversal then 0 else fee

/-- Source: DL 56/2018 [anexo2] art. 48 n.º 3 and n.º 4 (vigor 1900-01-01). The reversal accounts given to the participants
comprise the balance sheet, the income statement and annexes, the cash flow statement, the auditor's report and the
reversal report; the report lists all operations since the dissolution and a declaration that the participants' rights
were protected. -/
def reversalAccountsComplete (balanceSheet incomeStatement cashFlow auditorReport reversalReport operationsListed
    declarationOfRights : Bool) : Bool :=
  balanceSheet && incomeStatement && cashFlow && auditorReport && reversalReport && operationsListed && declarationOfRights

/-- Source: DL 56/2018 [anexo2] art. 48 n.º 6 and n.º 7 (vigor 1900-01-01). The CMVM decides within 20 days of receiving
the complete request, or of the supplementary information if it asked for it; with no notification in the period the
request is deemed granted. `start` is the later of the two; the result is the day the authorisation takes effect. -/
def reversalAuthorisation (r : Counting) (C : Cal) (requestComplete : Nat) (supplementary : Option Nat)
    (decision : Option (Nat × Bool)) : Option Nat :=
  decided (r.lastDay C (max requestComplete (supplementary.getD 0)) 20) decision

/-! ## Art. 51 — self-managed company-form undertakings -/

/-- Source: DL 56/2018 [anexo2] art. 51 n.º 1 (vigor 1900-01-01). The board has at least two persons, all of proven good
repute, qualification, experience and availability, and an adequate minimum number (judgment) of independent members. -/
def boardOk (members : Nat) (allFitAndProper adequateIndependentNumber : Bool) : Bool :=
  decide (2 ≤ members) && allFitAndProper && adequateIndependentNumber

/-- Source: DL 56/2018 [anexo2] art. 51 n.º 2 (vigor 1900-01-01). The supervisory body has a majority of independent
members. -/
def supervisoryOk (members independent : Nat) : Bool := decide (members < 2 * independent)

/-- Source: DL 56/2018 [anexo2] art. 51 n.º 5 (vigor 1900-01-01). The designation of new members of the board or
supervisory body is communicated at once to the CMVM, which may oppose within 15 days. The opposition (on `day`) counts
if made within the period. -/
def appointmentOpposed (r : Counting) (C : Cal) (communicated day : Nat) : Bool :=
  decide (day ≤ r.lastDay C communicated 15)

/-- Source: DL 56/2018 [anexo2] art. 51 n.º 6 (vigor 1900-01-01). Holders of qualifying holdings must be of good repute,
considering sound and prudent management, and new holders are communicated at once to the CMVM. -/
def qualifyingHolderOk (goodRepute communicatedAtOnce : Bool) : Bool := goodRepute && communicatedAtOnce

/-- A one-person or two-person supervisory body: a majority of independent members requires at least one. -/
theorem supervisory_needs_independent (n i : Nat) (h : 0 < n) (hs : supervisoryOk n i = true) : 1 ≤ i := by
  simp [supervisoryOk] at hs; omega

/-! ## Art. 60 — subscription, redemption and capital changes of closed OIA -/

/-- Source: DL 56/2018 [anexo2] art. 60 n.º 1 a) (vigor 1900-01-01). The initial subscription lasts at most six months and
at most 25 % of the initial duration of the OIA (both in months). -/
def initialSubscriptionOk (subscriptionMonths initialDurationMonths : Nat) : Bool :=
  decide (subscriptionMonths ≤ 6) && decide (4 * subscriptionMonths ≤ initialDurationMonths)

/-- The six-month limit is the one that binds once the OIA lasts two years or more. -/
theorem six_months_binds_from_two_years (p d : Nat) (hd : 24 ≤ d) :
    initialSubscriptionOk p d = decide (p ≤ 6) := by
  unfold initialSubscriptionOk
  by_cases h : p ≤ 6 <;> simp [h] <;> omega

/-- A change of capital: its date, whether it was an increase (otherwise a reduction), and whether it was a reduction of
the kind in the first part of n.º 3 (those are left out of the count of six months). -/
structure CapitalChange where
  date : Date
  isIncrease : Bool
  reductionUnderN3 : Bool

/-- Source: DL 56/2018 [anexo2] art. 60 n.º 1 b) i) (vigor 1900-01-01). At least six months must have elapsed since the
constitution or since the last increase or reduction, "respetivamente": a new increase is measured from the last increase
and a new reduction from the last reduction (reductions of the first part of n.º 3 are not counted), and from the
constitution when there is none. `changes` are in chronological order. -/
def sixMonthsElapsed (constitution : Date) (changes : List CapitalChange) (newIsIncrease : Bool) (newChange : Date) :
    Bool :=
  let sameKind := changes.filter (fun c => c.isIncrease == newIsIncrease && !c.reductionUnderN3)
  let anchor := (sameKind.map (·.date)).getLast?.getD constitution
  decide ((addMonths anchor 6).toDays ≤ newChange.toDays)

/-- Source: DL 56/2018 [anexo2] art. 60 n.º 1 b) ii) and iii) and n.º 2 (vigor 1900-01-01). The change is approved in an
assembly called for the purpose, and the price is the unit value of the business day before the financial settlement,
confirmed by the auditor. For units traded on a market the manager fixes the price between that value and the last quote
in the reference period (both ends allowed), and the auditor also opines on it. -/
def capitalChangePriceOk (traded : Bool) (assemblyApproved auditorOpinion : Bool) (price unitValuePrevDay lastQuote : Cents) :
    Bool :=
  assemblyApproved && auditorOpinion &&
    (if traded then decide (min unitValuePrevDay lastQuote ≤ price ∧ price ≤ max unitValuePrevDay lastQuote)
     else decide (price = unitValuePrevDay))

/-- Source: DL 56/2018 [anexo2] art. 60 n.º 3 (vigor 1900-01-01). A reduction of capital is possible only in the cases of
the General Regime or a CMVM regulation, and in exceptional cases duly justified by the manager. -/
def reductionAllowed (inLawOrRegulation exceptionalJustified : Bool) : Bool := inLawOrRegulation || exceptionalJustified

/-- Source: DL 56/2018 [anexo2] art. 60 n.º 4 (vigor 1900-01-01). The CMVM may oppose an increase or reduction within 15
days, except for OIA aimed only at professional investors or of private subscription, which only communicate. -/
def mayOpposeCapitalChange (professionalOnly privateSubscription : Bool) : Bool := !(professionalOnly || privateSubscription)

/-- Opposition on a day: valid only where the CMVM may oppose and within the 15 days. -/
def capitalChangeOpposed (r : Counting) (C : Cal) (professionalOnly privateSubscription : Bool) (communicated day : Nat) :
    Bool :=
  mayOpposeCapitalChange professionalOnly privateSubscription && decide (day ≤ r.lastDay C communicated 15)

/-- With a listed OIA the price band contains the unlisted price: the manager has more room, not less. -/
theorem traded_band_contains_unlisted (a b : Bool) (v q : Int) :
    capitalChangePriceOk false a b v v q = true → capitalChangePriceOk true a b v v q = true := by
  intro h
  cases a <;> cases b <;> simp [capitalChangePriceOk] at h ⊢
  exact ⟨Int.min_le_left _ _, Int.le_max_left _ _⟩

/-! ## Art. 62 — duration of closed OIA -/

/-- Source: DL 56/2018 [anexo2] art. 62 n.º 1 (vigor 1900-01-01). A closed OIA of fixed duration may not exceed 20 years
(240 months); it may be extended, one or more times, each time by no more than the initial duration
(`extensionOk`). -/
def durationOk (initialMonths : Nat) : Bool := decide (initialMonths ≤ 240)

/-- Source: DL 56/2018 [anexo2] art. 62 n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. An extension: no longer than the initial duration, by resolution
of the assembly taken at least six months before the end. -/
def extensionOk (initialMonths extensionMonths : Nat) (resolution endOfTerm : Date) : Bool :=
  decide (extensionMonths ≤ initialMonths) &&
  decide (resolution.toDays ≤ (mesesAntes endOfTerm 6).toDays)

/-- Resolution on 31 August for a term on 28 February: the last day was 28 August. -/
example : extensionOk 120 120 ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- The other reading of n.º 1: 20 years is the total duration including extensions. -/
def totalWithin20 (initialMonths extensionsSoFar newExtension : Nat) : Bool :=
  decide (initialMonths + extensionsSoFar + newExtension ≤ 240)

/-- On that reading, a fund whose initial duration is already 20 years can be extended by no more than nothing. -/
theorem extension_void_at_twenty_years (ext : Nat) (h : totalWithin20 240 0 ext = true) : ext = 0 := by
  simp [totalWithin20] at h; omega

/-- Last day of the month a participant has to redeem after a resolution (`resolution` is the date of the resolution). -/
def redemptionWindowEnd (C : Cal) (resolution : Date) : Nat := monthsEnd C resolution 1

/-- Source: DL 56/2018 [anexo2] art. 62 n.º 3 and n.º 10 (vigor 1900-01-01). Participants who voted against an extension,
or against the passage to indefinite duration, may redeem their units without costs within one month counted from the
date of the resolution. Returns whether a participant may redeem free of cost on `day`. -/
def mayRedeemFreeOfCost (C : Cal) (votedAgainst : Bool) (resolution : Date) (day : Nat) : Bool :=
  votedAgainst && decide (resolution.toDays ≤ day) && decide (day ≤ redemptionWindowEnd C resolution)

/-- Source: DL 56/2018 [anexo2] art. 62 n.º 4 (vigor 1900-01-01). After a resolution not to extend, the OIA may be
extended among those who voted for the extension if: the resolution is taken only with them, there is agreement on the
unit valuation criterion and on the sale of assets for the redemptions (unless fixed in the regulation), and the minimum
requirements of a closed OIA are met. -/
def partialExtensionOk (resolutionOnlyAmongSupporters agreementOnCriteria minimumRequirementsMet : Bool) : Bool :=
  resolutionOnlyAmongSupporters && agreementOnCriteria && minimumRequirementsMet

/-- Source: DL 56/2018 [anexo2] art. 62 n.º 5 (vigor 1900-01-01). A unit redeemed because of an extension has the value of
the last day of the initially foreseen period, confirmed by the auditor (the text cites n.º 2, which is a drafting error
for n.º 3). -/
def extensionRedemptionValue (valueOnLastDayOfInitialTerm : Cents) (auditorConfirmed : Bool) : Option Cents :=
  if auditorConfirmed then some valueOnLastDayOfInitialTerm else none

/-- Source: DL 56/2018 [anexo2] art. 62 n.º 7 (vigor 1900-01-01). A closed OIA of indefinite duration is authorised only if
its documents provide for trading on a regulated market or multilateral trading facility. -/
def indefiniteDurationAuthorised (docsProvideTrading : Bool) : Bool := docsProvideTrading

/-- Source: DL 56/2018 [anexo2] art. 62 n.º 8 (vigor 1900-01-01). The request for admission of a closed OIA of indefinite
duration is made after the end of the initial subscription, within 90 days. -/
def admissionRequestInTime (r : Counting) (C : Cal) (subscriptionEnd request : Nat) : Bool :=
  decide (subscriptionEnd < request) && decide (request ≤ r.lastDay C subscriptionEnd 90)

/-- Source: DL 56/2018 [anexo2] art. 62 n.º 9 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. A fixed-duration closed OIA may become indefinite if the
participants resolve it at least six months before the end of the term, the documents are changed to
provide for trading, and the request for admission is made within 90 days of the resolution. -/
def conversionOk (r : Counting) (C : Cal) (resolution endOfTerm : Date) (docsChanged : Bool) (request : Nat) : Bool :=
  decide (resolution.toDays ≤ (mesesAntes endOfTerm 6).toDays) && docsChanged &&
    decide (request ≤ r.lastDay C resolution.toDays 90)

/-- Source: DL 56/2018 [anexo2] art. 62 n.º 11 (vigor 1900-01-01). The change to indefinite duration takes effect on the
day of admission (or selection) to trading. -/
def conversionEffectDay (admissionDay : Nat) : Nat := admissionDay

/-- The month for redeeming (n.º 10) may end before the passage takes effect (n.º 11): resolution on 2025-01-31, request
on the 90th day. -/
theorem window_may_close_before_effect :
    redemptionWindowEnd pt ⟨2025, 1, 31⟩ < conversionEffectDay (ccEnd pt (Date.toDays ⟨2025, 1, 31⟩) 90) := by decide

/-- Paragraphs of art. 62 with alíneas, and how many (from the text). -/
def art62Alineas : Nat → Nat
  | 4 => 3 | 9 => 3 | 12 => 2 | _ => 0

/-- 62 n.º 12 a) cites "alínea a) do n.º 10" and n.º 12 b) cites "alínea c) do n.º 10"; n.º 10 has
no alíneas, while n.º 9 has a) (the resolution) and c) (the request for admission). Not a finding:
Lei 16/2015 [anexo] art. 62 n.º 12 cites n.º 9, and DL 27/2023 revoked the regime. -/
theorem art62_n12_refs_missing : art62Alineas 10 = 0 ∧ 1 ≤ art62Alineas 9 ∧ 3 ≤ art62Alineas 9 := by decide

/-- The paragraph of art. 62 that holds the right of redemption: n.º 3. 62 n.º 5 puts the redemption
"ao abrigo do disposto no n.º 2" (the communication to the CMVM), a slip of this republication: see
the observations in the header. -/
def art62RedemptionRightParagraph : Nat := 3

theorem art62_n5_cites_n2 : art62RedemptionRightParagraph ≠ 2 := by decide

/-! ## Art. 64 — private-subscription regime -/

/-- Source: DL 56/2018 [anexo2] art. 64 n.º 1 and n.º 2 (vigor 1900-01-01). An OIA formed by public offer may, with the
CMVM's authorisation, become subject to the private subscription regime if it has fewer than 30 participants, its units
are not admitted to trading on a regulated market or multilateral trading facility, and all participants agree. -/
def privateRegimeConditions (participants : Nat) (admittedToTrading allAgree : Bool) : Bool :=
  decide (participants < 30) && !admittedToTrading && allAgree

/-- Source: DL 56/2018 [anexo2] art. 64 n.º 3 and n.º 4 (vigor 1900-01-01). The CMVM decides within 20 days of the complete
request or of the supplementary information it requested; with no notification in the period the request is deemed
granted. -/
def privateRegimeAuthorisation (r : Counting) (C : Cal) (requestComplete : Nat) (supplementary : Option Nat)
    (decision : Option (Nat × Bool)) : Option Nat :=
  decided (r.lastDay C (max requestComplete (supplementary.getD 0)) 20) decision

/-! ## Art. 65 — managers -/

/-- Kinds of manager of art. 65. -/
inductive ManagerKind | securitiesFundManager | realEstateFundManager | creditInstitution
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 65 n.º 1 and n.º 2 (vigor 1900-01-01). Who may manage: a securities fund manager
(OICVM, OIAVM, OIAnF or OII), a real estate fund manager (OII), and, for closed OIA only, a credit institution of
art. 3 a) to d) of the RGICSF (`creditInstitutionListed`) — subject to the own funds and asset limits (`creditInstitutionOk`). -/
def mayManage (m : ManagerKind) (k : Kind) (closedOIA creditInstitutionListed : Bool) : Bool :=
  match m, k with
  | .securitiesFundManager, _ => true
  | .realEstateFundManager, .oii => true
  | .realEstateFundManager, _ => false
  | .creditInstitution, .oicvm => false
  | .creditInstitution, _ => closedOIA && creditInstitutionListed

/-- Source: DL 56/2018 [anexo2] art. 65 n.º 2 (vigor 1900-01-01). A credit institution may manage closed OIA if its own
funds are at least 7 500 000 € (750 000 000 cents) and the assets of all the closed OIA it manages do not exceed, in
total, 100 000 000 € when their portfolios include assets bought with leverage, and 500 000 000 € when the OIA do not
use leverage (amounts in cents). -/
def creditInstitutionOk (ownFunds totalAssets : Cents) (usesLeverage : Bool) : Bool :=
  decide (750000000 ≤ ownFunds) &&
    decide (totalAssets ≤ (if usesLeverage then 10000000000 else 50000000000))

/-- A credit institution managing a UCITS is never allowed by 65, whatever its funds. -/
theorem credit_institution_never_oicvm (c l : Bool) : mayManage .creditInstitution .oicvm c l = false := rfl

/-! ## Art. 71 — own funds -/

/-- Source: DL 56/2018 [anexo2] art. 71 n.º 5 (vigor 1900-01-01). A portfolio under management is any undertaking
managed by the company (including those whose management it subcontracted, excluding those it manages by subcontract)
and any company-form undertaking that designated it. Entries are `(netValue, managedBySubcontract)`. -/
def portfolioUnderManagement (entries : List (Cents × Bool)) : Cents :=
  ((entries.filter (fun e => !e.2)).map (·.1)).foldl (· + ·) 0

/-- Source: DL 56/2018 [anexo2] art. 71 n.º 1 (vigor 1900-01-01). Above 250 000 000 € (25 000 000 000 cents) of global net
value of the portfolios, the manager must hold supplementary own funds of 0,02 % (20 milli-percent) of the excess, in
10⁻⁵ cent. -/
def supplement (nav : Cents) : Int := scaled (max 0 (nav - 25000000000)) 20

/-- Source: DL 56/2018 [anexo2] art. 71 n.º 2 (vigor 1900-01-01). With authorisation the manager need not constitute up to
50 % of the supplement if it has a guarantee of the same amount from a credit institution or insurer in the EU: the
supplement still to hold is `supp − min(guarantee, supp / 2)` when authorised (a negative guarantee counts as none). -/
def supplementHeld (authorised : Bool) (supp guarantee : Int) : Int :=
  if authorised then supp - min (max 0 guarantee) (supp / 2) else supp

/-- Source: DL 56/2018 [anexo2] art. 71 n.º 3 and n.º 4 (vigor 1900-01-01). The initial capital plus the supplement
cannot exceed 10 000 000 € (1 000 000 000 cents), but own funds may in no case be less than the amount of art. 97 n.º 1
of Regulation (EU) 575/2013 (`crrFloor`, a parameter, in 10⁻⁵ cent). `initialCapital` is in cents; the supplement is the
one of n.º 1 after the guarantee of n.º 2, if authorised. -/
def requiredOwnFunds (initialCapital : Cents) (nav : Cents) (authorised : Bool) (guarantee : Int) (crrFloor : Int) : Int :=
  max (min (initialCapital * 100000 + supplementHeld authorised (supplement nav) guarantee) (1000000000 * 100000)) crrFloor

theorem required_ge_floor (ci nav : Int) (a : Bool) (g fl : Int) : fl ≤ requiredOwnFunds ci nav a g fl := by
  unfold requiredOwnFunds; omega

theorem supplement_nonneg (nav : Int) : 0 ≤ supplement nav := by
  unfold supplement scaled; omega

/-- No supplement up to the threshold. -/
theorem no_supplement_below_threshold (nav : Int) (h : nav ≤ 25000000000) : supplement nav = 0 := by
  unfold supplement scaled
  have : max 0 (nav - 25000000000) = 0 := by omega
  rw [this]; rfl

theorem supplement_mono (a b : Int) (h : a ≤ b) : supplement a ≤ supplement b := by
  unfold supplement scaled
  have : max 0 (a - 25000000000) ≤ max 0 (b - 25000000000) := by omega
  exact Int.mul_le_mul_of_nonneg_right this (by decide)

/-- Once the initial capital reaches the cap and there is no guarantee, the supplement no longer matters (up to the CRR
floor): the cap of n.º 3 is on the sum, so a large initial capital absorbs it entirely. -/
theorem required_cap_binds (ci nav : Int) (fl : Int) (h : 1000000000 ≤ ci) :
    requiredOwnFunds ci nav false 0 fl = max (1000000000 * 100000) fl := by
  unfold requiredOwnFunds supplementHeld
  have := supplement_nonneg nav
  simp only [Bool.false_eq_true, if_false]
  have h2 : 1000000000 * 100000 ≤ ci * 100000 + supplement nav := by omega
  rw [Int.min_eq_right h2]

/-- The guarantee lowers what must be held by at most half of the supplement. -/
theorem guarantee_halves (supp g : Int) : supp - supp / 2 ≤ supplementHeld true supp g := by
  unfold supplementHeld
  simp only [if_true]
  omega

/-- Source: DL 56/2018 [anexo2] art. 71 n.º 6 (vigor 1900-01-01). When own funds are below 125 000 € (12 500 000 cents,
in 10⁻⁵ cent below) or below the requirement of n.º 1, the Banco de Portugal may, on a duly reasoned request, allow a
reasonable period to rectify or cease activity, if circumstances justify (judgment). -/
def mayGrantGracePeriod (ownFunds requirementN1 : Int) (reasonedRequest circumstancesJustify : Bool) : Bool :=
  (decide (ownFunds < 12500000 * 100000) || decide (ownFunds < requirementN1)) && reasonedRequest && circumstancesJustify

/-- Source: DL 56/2018 [anexo2] art. 71 n.º 7 (vigor 1900-01-01). A manager of OIA (exclusively or with other activities)
must cover professional liability risks either with sufficient supplementary own funds or with a sufficient professional
liability insurance adequate to the risks. -/
def liabilityCoverOk (managesOIA : Bool) (suppFundsSufficient insuranceSufficient : Bool) : Bool :=
  imp managesOIA (suppFundsSufficient || insuranceSufficient)

/-- Source: DL 56/2018 [anexo2] art. 71 n.º 8 (vigor 1900-01-01). The minimum and supplementary own funds are invested in
liquid assets and include no speculative positions. -/
def ownFundsInvestmentOk (liquid noSpeculativePositions : Bool) : Bool := liquid && noSpeculativePositions

/-- Source: DL 56/2018 [anexo2] art. 71 n.º 9 (vigor 1900-01-01). Managers that carry on the activities of art. 68 n.º 2 a)
or of art. 69 b) are also subject, for that activity, to the prudential supervision regime of investment firms (read:
either activity suffices). -/
def subjectToInvestmentFirmRegime (doesArt68n2a doesArt69b : Bool) : Bool := doesArt68n2a || doesArt69b

/-! ## Art. 75 — independence -/

/-- A member of the board or supervisory body. -/
structure Member where
  associatedWithInterestGroup : Bool
  circumstanceAffectingImpartiality : Bool
  /-- provides services or has a significant business relationship now, with the manager or a company in a control or
  group relationship with it -/
  significantRelationNow : Bool
  /-- end of such a relationship in the past -/
  lastRelationEnd : Option Date

/-- Source: DL 56/2018 [anexo2] art. 75 n.º 3 and n.º 4 (vigor 1900-01-01). A member is independent if not associated
with a specific interest group and not in any circumstance likely to affect impartiality; and not if, directly or
indirectly, providing services or in a significant business relationship with the manager (or a company in a control or
group relationship), or having done so within the two preceding years. -/
def Member.independent (m : Member) (today : Date) : Bool :=
  !m.associatedWithInterestGroup && !m.circumstanceAffectingImpartiality && !m.significantRelationNow &&
    (match m.lastRelationEnd with
     | some e => decide ((addMonths e 24).toDays < today.toDays)
     | none => true)

/-- Source: DL 56/2018 [anexo2] art. 75 n.º 1 and n.º 2 (vigor 1900-01-01). The board has an adequate minimum number of
independent members (judgment, `adequate`), and the supervisory body a majority of them. -/
def independenceBodiesOk (adequateBoard : Bool) (supervisoryMembers supervisoryIndependent : Nat) : Bool :=
  adequateBoard && decide (supervisoryMembers < 2 * supervisoryIndependent)

/-- Source: DL 56/2018 [anexo2] art. 75 n.º 5 (vigor 1900-01-01). Employees and board members of a manager may not hold
decision and investment execution functions in another manager of undertakings that carries on a competing activity. -/
def competingRoleForbidden (holdsInvestmentRole otherManager competingActivity : Bool) : Bool :=
  holdsInvestmentRole && otherManager && competingActivity

/-- A member whose relationship ended is independent again only after the two years; exactly on the anniversary he is not. -/
theorem not_independent_on_anniversary (e : Date) :
    ({ associatedWithInterestGroup := false, circumstanceAffectingImpartiality := false,
       significantRelationNow := false, lastRelationEnd := some e } : Member).independent (addMonths e 24) = false := by
  simp [Member.independent]

/-! ## Art. 77 — replacement of the manager -/

/-- The last day of the month following `d`. -/
def endOfNextMonth (d : Date) : Date :=
  let m0 := d.m
  let y := if m0 = 12 then d.y + 1 else d.y
  let m := if m0 = 12 then 1 else m0 + 1
  ⟨y, m, Date.daysInMonth y m⟩

/-- Who asks for the replacement of the manager. -/
inductive Requester | manager | participants
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 77 n.º 1 and n.º 2 (vigor 1900-01-01). The manager may be replaced, with the CMVM's
authorisation, on the request of the manager itself if the constitutive documents provide for it and the interests of
participants and the regular functioning of the market are not affected (judgment: `interestsAffected`). In closed OIA the
participants may request it with reasons, whatever the documents say, and the CMVM decides according to the interests
present and the functioning of the market (judgment: `weighingFavours`). -/
def replacementMayBeAuthorised (who : Requester) (closedOIA docsProvide reasoned interestsAffected weighingFavours : Bool) :
    Bool :=
  match who with
  | .manager => docsProvide && !interestsAffected
  | .participants => closedOIA && reasoned && weighingFavours

/-- Source: DL 56/2018 [anexo2] art. 77 n.º 3 and n.º 6 (vigor 1900-01-01). The decision is notified within 15 days of the
complete request; with no decision in that period the authorisation is deemed granted. The result is the day the
authorisation exists. -/
def replacementAuthorisation (r : Counting) (C : Cal) (requestComplete : Nat) (decision : Option (Nat × Bool)) :
    Option Nat :=
  decided (r.lastDay C requestComplete 15) decision

/-- Source: DL 56/2018 [anexo2] art. 77 n.º 3 (vigor 1900-01-01). The replacement takes place at the end of the month after
the month of the authorisation, or on another date indicated by the applicant with the express agreement of both
managers and the depositary. -/
def replacementDate (authorised : Date) (otherDate : Option Date) (expressAgreement : Bool) : Date :=
  match otherDate with
  | some o => if expressAgreement then o else endOfNextMonth authorised
  | none => endOfNextMonth authorised

/-- The default date is always after the day of authorisation. -/
theorem replacement_default_after (d : Date) (hv : d.valid = true) (hy : 1 ≤ d.y) :
    d.toDays < (endOfNextMonth d).toDays := by
  obtain ⟨y, m, dd⟩ := d
  simp only at hy
  unfold Date.valid at hv
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := hv
  have hm : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by omega
  unfold endOfNextMonth Date.toDays
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [Date.daysInMonth] at h4 ⊢ <;> (try split at h4) <;> (try split) <;> omega

/-! ## Art. 79-F — derivatives report -/

/-- Source: DL 56/2018 [anexo2] art. 79-F n.º 1 and n.º 2 (vigor 1900-01-01). The managers of OICVM and OIA send the CMVM
every year, for the OICVM and OIAVM they manage, a report on the derivatives used; it is delivered by 30 April of the
year after the one it concerns. -/
def derivativesReportDue (year : Nat) : Date := ⟨year + 1, 4, 30⟩

/-- Source: DL 56/2018 [anexo2] art. 79-F n.º 1 (vigor 1900-01-01). The report is about the OICVM and OIAVM the manager
manages: the other kinds are not covered. -/
def derivativesReportRequired (k : Kind) : Bool := k == .oicvm || k == .oiavm

def derivativesReportOnTime (year : Nat) (delivered : Date) : Bool := decide (delivered ≤ derivativesReportDue year)

/-! ## Art. 87-A — internal reporting of irregularities -/

/-- Source: DL 56/2018 [anexo2] art. 87-A n.º 4 (vigor 1900-01-01). The reasoned analysis of a report contains at least:
the facts reported; the internal enquiries made; the facts established and the evidence; their legal qualification and
consequences; and the internal measures taken or why none was. -/
def analysisComplete (facts enquiries established qualification measuresOrReasons : Bool) : Bool :=
  facts && enquiries && established && qualification && measuresOrReasons

/-- Source: DL 56/2018 [anexo2] art. 87-A n.º 5 (vigor 1900-01-01). If the author asked for it, the manager communicates
the result of the analysis within 15 days of its conclusion. -/
def resultCommunicationOk (r : Counting) (C : Cal) (requested : Bool) (concluded communicated : Nat) : Bool :=
  imp requested (decide (communicated ≤ r.lastDay C concluded 15))

/-- Source: DL 56/2018 [anexo2] art. 87-A n.º 6 (vigor 1900-01-01). Reports, the steps taken and the analyses are kept for
five years from receipt or from the last analysis they gave rise to: the keeping lasts to the end of the later start plus
60 months. -/
def reportKeptUntil (received lastAnalysis : Date) : Date :=
  addMonths (if received.toDays ≤ lastAnalysis.toDays then lastAnalysis else received) 60

/-- Source: DL 56/2018 [anexo2] art. 87-A n.º 7 (vigor 1900-01-01). A report cannot by itself found a disciplinary, civil or
criminal proceeding against its author by the manager or the persons reported, unless it was false and made in bad faith. -/
def proceedingAgainstAuthorAllowed (falseReport badFaith : Bool) : Bool := falseReport && badFaith

/-! ## Art. 88 — keeping of records -/

/-- Source: DL 56/2018 [anexo2] art. 88 n.º 1 (vigor 1900-01-01). The manager of an OICVM keeps documents and records for
five years from the operation (orders included), the end of a contract, the receipt or payment of remuneration,
commission or benefit, or otherwise the production of the document or fact (`start`). The record must be kept through
`start + 60 months`. By n.º 2 the duty continues after the revocation of the manager's authorisation for the rest of the
five years, so revocation is not an input. -/
def mustKeep (start today : Date) : Bool := decide (today.toDays ≤ (addMonths start 60).toDays)

/-- Source: DL 56/2018 [anexo2] art. 88 n.º 3 (vigor 1900-01-01). On replacement the replaced manager gives the new one the
records of the last five years: the records that must still be kept on the day of replacement. -/
def handedOver (recordStart replacementDay : Date) : Bool := decide (replacementDay.toDays ≤ (addMonths recordStart 60).toDays)

/-- Source: DL 56/2018 [anexo2] art. 88 n.º 4 (vigor 1900-01-01). Records are kept on a medium that stores them accessibly
for the CMVM and so that: the CMVM can reach them promptly and reconstitute each essential stage of every operation;
corrections and earlier content can be checked; and they cannot be manipulated or altered. -/
def recordMediumOk (promptAccess reconstructable correctionsVerifiable tamperProof : Bool) : Bool :=
  promptAccess && reconstructable && correctionsVerifiable && tamperProof

/-! ## Art. 96 — third-country managers -/

/-- What a third-country manager plans, as far as art. 96 distinguishes. -/
structure ThirdCountryPlan where
  /-- manages only OIA constituted in Portugal (n.º 1 a) -/
  managesOnlyPortugueseOIA : Bool
  /-- markets only to professional investors several EU and third-country OIA, Portugal being the Member State where most
  of them are marketed (n.º 1 b) -/
  marketsToProfessionalsMostlyInPortugal : Bool
  /-- manages EU OIA, most of them constituted in Portugal or with most assets managed in national territory (n.º 2 a) -/
  managesEUOIAMostlyPortuguese : Bool
  /-- markets a single OIA and Portugal is its home State or the only State of marketing (n.º 2 b) -/
  singleOIAPortugalHomeOrOnly : Bool
  /-- markets a single OIA in several States and Portugal is its home State or one of them (n.º 2 c) -/
  singleOIAManyStatesPortugalHomeOrOne : Bool
  /-- markets several EU OIA and Portugal is their home State or where most are marketed (n.º 2 d) -/
  severalEUOIAPortugalHomeOrMost : Bool

/-- Source: DL 56/2018 [anexo2] art. 96 n.º 1 and n.º 2 (vigor 1900-01-01). A third-country manager needs the CMVM's prior
authorisation in the cases of n.º 1 a) and b), and must file a request for it in those of n.º 2 a) to d). -/
def needsAuthorisation (p : ThirdCountryPlan) : Bool :=
  p.managesOnlyPortugueseOIA || p.marketsToProfessionalsMostlyInPortugal || p.managesEUOIAMostlyPortuguese ||
    p.singleOIAPortugalHomeOrOnly || p.singleOIAManyStatesPortugalHomeOrOne || p.severalEUOIAPortugalHomeOrMost

/-- Source: DL 56/2018 [anexo2] art. 96 n.º 3 (vigor 1900-01-01). If, under the criteria of n.º 2, another Member State
may be the reference State, the manager must file a request for determination of it (Implementing Regulation 448/2013). -/
def mustRequestDetermination (n2Activity otherStatePossible : Bool) : Bool := n2Activity && otherStatePossible

/-- Source: DL 56/2018 [anexo2] art. 96 n.º 4 (vigor 1900-01-01). The CMVM and the other authorities involved decide which
is the reference State within one month of the receipt of the request; this is the last day of that month. -/
def referenceStateDeadline (C : Cal) (received : Date) : Nat := monthsEnd C received 1

/-- Source: DL 56/2018 [anexo2] art. 96 n.º 6 (vigor 1900-01-01). If the manager is not duly informed within seven days of
the decision (or, with no decision within the month, of the end of the month), it may choose Portugal as reference State
(without prejudice to art. 1 n.º 15 of Regulation 448/2013). `informed` is the day it was informed, if it was, and `today` the
day of the question: with no information the choice opens after the seventh day. -/
def mayChoosePortugal (C : Cal) (filing : Date) (decision informed : Option Nat) (today : Nat) : Bool :=
  let monthEnd := referenceStateDeadline C filing
  let start := match decision with
    | some d => if d ≤ monthEnd then d else monthEnd
    | none => monthEnd
  match informed with
  | some i => decide (start + 7 < i)
  | none => decide (start + 7 < today)

/-- Informed on the seventh day is still in time: the choice opens only from the eighth day. -/
theorem seventh_day_in_time (C : Cal) (f : Date) (d : Nat) (h : d ≤ referenceStateDeadline C f) (today : Nat) :
    mayChoosePortugal C f (some d) (some (d + 7)) today = false := by
  simp [mayChoosePortugal, h]

/-- Source: DL 56/2018 [anexo2] art. 96 n.º 7 (vigor 1900-01-01). The manager must be able to prove its intention to market
in Portugal by disclosing its marketing strategy to the CMVM. -/
def marketingIntentionProven (strategyDisclosedToCMVM : Bool) : Bool := strategyDisclosedToCMVM

end Law.Acts.DL_56_2018.P002
