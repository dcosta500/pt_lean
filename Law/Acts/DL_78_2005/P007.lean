import Law.Common

/-!
# DL n.º 78/2005 (bases of the Fertagus rail concession, Eixo Norte-Sul) — batch 007

## Formalized
* Base III n.º 1: the contract is in force until 2031-03-31.
* Base III-A: the annual consideration for 2017–2019 (prices of December 2010, CPI-updated, n.ºs 1–2), the pro-rata
  reduction when the denúncia takes effect during the year (n.º 3) and the payment deadline (n.ºs 1, 4).
* Base V: acts needing the grantor's authorisation (n.ºs 2, 3, 5) and their nullity without it (n.º 6); the two
  30-day deadlines on the list of qualified holdings (n.º 7).
* Base VII: when the concessionaire is entitled to a financial rebalancing (n.º 1 a), c), with the 50 000 € floor of
  n.º 6), the 30-day notification deadline (n.º 3) and the cap on the set-off modality (n.º 5 a)).
* Base VIII-B: the IRC rate-difference payments from 2025 (n.ºs 1–2), the gross-up of n.º 3 and the 30 April deadline
  of n.º 4.
* Base IX: 30-day minimum notice of a tariff update (n.º 3), the 15-day opposition window and its grounds (n.º 4),
  and the rebalancing right of n.º 5 (through Base VII).
* Base XIII n.º 4: State acquisition of the rolling stock if no leasing structure is in place by 2006-06-30.
* Base XV: penalty within the contractual bounds (n.º 1), 20-day defence (n.º 3), no suspensive effect of the
  challenge (n.º 5), 40 % / 60 % split of the fines between INTF and State (n.º 8).
* Base XVIII: redemption only from 2029-01-29 (n.º 1), the conditions for assuming liabilities (n.º 3) subject to
  the audit (n.º 5), and the six-month cap on the audit.

## Modelling choices
* Money in cents (`Nat`), rates in milli-percent (`Rate`, 100 % = 100000). Days counted with `Date.addDays`.
* Base III-A n.º 3: the reduced amount is `amount * months / 12` (truncated; the text gives no rounding rule). The
  CPI update of n.º 2 is `amount * indexAtPayment / indexDec2010`, indices being inputs.
* Base VIII-B: the tax is `taxableProfit * rate`; "imposto efetivamente devido" vs the tax at the model rate. The
  gross-up of n.º 3 ("quando aplicável", a `Bool`) is the smallest `P` with `P * (1 - t) ≥ D`, `t` the IRC rate of the
  recipient.
* Base VII n.º 6: "inferior a 50 000 €" excludes; exactly 50 000 € is eligible.
* Base XVIII n.º 5: "seis meses" from the start of the audit is modelled as the same day six months later.
* Judgments (public-interest reasons, non-observance of the update regime, "negociação zelosa e diligente", audit
  result) are `Bool` inputs.

## Notes (not findings)
* Base III-A n.º 1 refers to "a faculdade de denúncia prevista na base anterior"; Base III n.ºs 2–5 are now revoked,
  so the reference dangles. Base III-A only fixes amounts for 2017–2019, all of which fell due by 2019-12-31, so
  the dangling reference changes no live rule.
* Base IX n.º 3 counts the 30-day notice from informing, n.º 4 counts the 15 days from receipt; when the proposal is
  received on the day it is sent, the opposition window closes before the update takes effect
  (`opposition_closes_before_effect`). A receipt more than 15 days after sending could push it past the effect date.
* Base IX n.º 5 sends to Base VII, so the 50 000 € floor of Base VII n.º 6 also applies to the public-interest
  opposition (`tariff_opposition_below_floor_no_rebalancing`); Base VII n.º 1 c) points back to Base IX n.º 4 b),
  consistent.
* Base VII n.º 3 states no consequence for missing the 30-day notification; we only encode the deadline.
* Base XVIII: redemption is possible only in the last 791 days of the concession (2029-01-29 → 2031-03-31)
  (`redemption_window_days`).
* Base XV n.º 8: the split of a fine in cents is exact when INTF gets 40 % truncated and the State the rest
  (`fine_split_total`).
* Base XIII n.º 4 (2006 deadline) is spent but still a rule; encoded as stated.

## Findings
None.

## Left out
* Base V n.ºs 1 (exclusive object) and 8 (definition by reference to DL 298/92); Base VII n.ºs 2 and 4 (valuation
  principles); Base IX n.ºs 1–2 (who sets the update); Base XIII n.ºs 1–3 (procedure); Base XV n.ºs 2, 4, 6, 7;
  Base XVIII n.ºs 2, 4, 6 (assumption of assets and the financial-model value).
-/

namespace Law.Acts.DL_78_2005.P007

open Law

/-! ## Base III — term -/

/-- Source: DL 78/2005 [anexo] art. Base III n.º 1 (vigor 2024-09-25). Last day of the concession contract. -/
def concessionEnd : Date := ⟨2031, 3, 31⟩

/-- Source: DL 78/2005 [anexo] art. Base III n.º 1 (vigor 2024-09-25). The contract is in force on day `t`
(from its start, an input) until 2031-03-31 inclusive. -/
def inForce (start t : Date) : Bool := decide (start ≤ t) && decide (t ≤ concessionEnd)

/-! ## Base III-A — annual consideration if no denúncia -/

/-- Source: DL 78/2005 [anexo] art. Base III-A n.º 1 (vigor 1900-01-01). Annual consideration at December 2010
prices, in cents; `none` outside 2017–2019. -/
def baseConsideration : Nat → Option Nat
  | 2017 => some 96591188
  | 2018 => some 123346998
  | 2019 => some 142898353
  | _ => none

/-- Source: DL 78/2005 [anexo] art. Base III-A n.º 2 (vigor 1900-01-01). CPI (total, excluding housing) update
from December 2010 to the month before payment. -/
def cpiUpdate (amount indexDec2010 indexBeforePayment : Nat) : Nat :=
  amount * indexBeforePayment / indexDec2010

/-- Source: DL 78/2005 [anexo] art. Base III-A n.º 3 (vigor 1900-01-01). Pro-rata reduction to the months of
the year the contract was in force when the denúncia takes effect during the year (`months ≤ 12`). -/
def proRata (amount months : Nat) : Nat :=
  if months ≥ 12 then amount else amount * months / 12

/-- Source: DL 78/2005 [anexo] art. Base III-A n.º 1 (vigor 1900-01-01). Amount due for `year` (at Dec 2010
prices, before the CPI update), given the months in force that year. -/
def considerationDue (year months : Nat) : Option Nat :=
  (baseConsideration year).map (fun a => proRata a months)

/-- Source: DL 78/2005 [anexo] art. Base III-A n.º 4 (vigor 1900-01-01). Payment deadline: 31 December of the
year (n.º 1), or the end of the contract if the denúncia takes effect before the year ends (n.º 4). -/
def considerationDeadline (year : Nat) (earlyEnd : Option Date) : Date :=
  match earlyEnd with
  | some e => e
  | none => ⟨year, 12, 31⟩

theorem proRata_le (a m : Nat) : proRata a m ≤ a := by
  unfold proRata; split
  · omega
  · have : a * m ≤ a * 12 := Nat.mul_le_mul_left a (by omega)
    omega

theorem proRata_mono (a m m' : Nat) (h : m ≤ m') : proRata a m ≤ proRata a m' := by
  unfold proRata
  have := Nat.mul_le_mul_left a h
  split <;> split
  · omega
  · omega
  · have : a * m ≤ a * 12 := Nat.mul_le_mul_left a (by omega)
    omega
  · exact Nat.div_le_div_right this

/-- Amounts rise every year. -/
theorem consideration_increasing :
    96591188 < 123346998 ∧ 123346998 < 142898353 := by decide

/-! ## Base V — company of the concessionaire -/

/-- Corporate acts that need the grantor's authorisation. -/
inductive CorporateAct
  | articlesAmendment          -- n.º 2
  | shareTransferToShareholder -- n.º 3
  | shareTransferToThirdParty  -- n.º 3
  | shareEncumbrance           -- n.º 3
  | mergerOrDivision           -- n.º 5
  deriving DecidableEq, Repr

/-- Source: DL 78/2005 [anexo] art. Base V n.º 6 (vigor 1900-01-01). Each act of n.ºs 2, 3, 5 is null unless
authorised by the grantor (no exception for transfers between shareholders). -/
def corporateActValid (_a : CorporateAct) (authorised : Bool) : Bool := authorised

/-- Source: DL 78/2005 [anexo] art. Base V n.º 7 (vigor 1900-01-01). Deadline (30 days) for the list of
qualified holdings after the contract is signed, or for notifying a change after it is formalised. -/
def holdingsDeadline (trigger : Date) : Date := trigger.addDays 30

/-! ## Base VII — financial rebalancing -/

/-- Source: DL 78/2005 [anexo] art. Base VII n.º 6 (vigor 1900-01-01). Floor of 50 000 € (in cents). -/
def rebalancingFloor : Nat := 5000000

/-- Source: DL 78/2005 [anexo] art. Base VII n.º 1 (vigor 1900-01-01). Entitlement: a unilateral change by the
grantor (a) or the public-interest opposition of Base IX n.º 4 b) (c), and an impact not below 50 000 € (n.º 6). -/
def rebalancingEntitled (unilateralChange tariffOppositionPublicInterest : Bool) (impact : Nat) : Bool :=
  (unilateralChange || tariffOppositionPublicInterest) && decide (impact ≥ rebalancingFloor)

/-- Source: DL 78/2005 [anexo] art. Base VII n.º 3 (vigor 1900-01-01). Notification deadline: 30 days after the
event. -/
def rebalancingNoticeDeadline (event : Date) : Date := event.addDays 30

/-- Source: DL 78/2005 [anexo] art. Base VII n.º 5 (vigor 1900-01-01). A payment plan: set-off against sums owed
by the concessionaire (a), capped at those sums and at the value; direct payment (c); other means (d); together
equal to the value. -/
def rebalancingPlanValid (value owedByConcessionaire setOff direct other : Nat) : Bool :=
  decide (setOff ≤ owedByConcessionaire) && decide (setOff ≤ value) && decide (setOff + direct + other = value)

theorem rebalancing_needs_floor (u p : Bool) (i : Nat) (h : i < 5000000) :
    rebalancingEntitled u p i = false := by
  unfold rebalancingEntitled rebalancingFloor
  have : decide (i ≥ 5000000) = false := by simp; omega
  rw [this]; simp

/-! ## Base VIII-B — IRC rate variations -/

/-- Direction of the IRC adjustment. -/
inductive IrcFlow
  | grantorPays (amount : Nat)
  | concessionairePays (amount : Nat)
  | none
  deriving DecidableEq, Repr

/-- Source: DL 78/2005 [anexo] art. Base VIII-B n.º 1 (vigor 1900-01-01). From 2025, the party that gains from the
difference between the actual IRC rate and the financial-model rate pays the tax difference to the other (n.ºs 1–2);
amounts in units of 10⁻⁵ cent (`profit` cents × rate milli-percent). -/
def ircAdjustment (year profit actualRate modelRate : Nat) : IrcFlow :=
  if year < 2025 then .none
  else if actualRate > modelRate then .grantorPays (profit * actualRate - profit * modelRate)
  else if actualRate < modelRate then .concessionairePays (profit * modelRate - profit * actualRate)
  else .none

/-- Source: DL 78/2005 [anexo] art. Base VIII-B n.º 3 (vigor 1900-01-01). Gross-up: the payment `P` such that
after the recipient's own tax at rate `t` (milli-percent) it still yields `d`, i.e. the least `P` with
`P * (100000 - t) ≥ d * 100000`; only "quando aplicável". -/
def grossUp (applicable : Bool) (d t : Nat) : Nat :=
  if applicable && t < 100000 then (d * 100000 + (100000 - t) - 1) / (100000 - t) else d

/-- Source: DL 78/2005 [anexo] art. Base VIII-B n.º 4 (vigor 1900-01-01). Deadline for the detailed calculation:
30 April of each year. -/
def ircCalculationDeadline (year : Nat) : Date := ⟨year, 4, 30⟩

/-- Swapping the two rates swaps the payer and keeps the amount. -/
theorem irc_symmetric (y p a m : Nat) (hy : 2025 ≤ y) (h : a > m) :
    ircAdjustment y p a m = .grantorPays (p * a - p * m) ∧
    ircAdjustment y p m a = .concessionairePays (p * a - p * m) := by
  unfold ircAdjustment
  constructor
  · simp [show ¬ y < 2025 by omega, h]
  · simp [show ¬ y < 2025 by omega, show ¬ m > a by omega, h]

theorem irc_none_before_2025 (y p a m : Nat) (hy : y < 2025) : ircAdjustment y p a m = .none := by
  simp [ircAdjustment, hy]

theorem grossUp_sufficient (d t : Nat) (ht : t < 100000) :
    grossUp true d t * (100000 - t) ≥ d * 100000 := by
  unfold grossUp
  simp only [Bool.true_and, decide_eq_true ht, if_true]
  have hpos : 0 < 100000 - t := by omega
  have := Nat.div_add_mod (d * 100000 + (100000 - t) - 1) (100000 - t)
  have := Nat.mod_lt (d * 100000 + (100000 - t) - 1) hpos
  rw [Nat.mul_comm]
  omega

/-! ## Base IX — tariff update -/

/-- Source: DL 78/2005 [anexo] art. Base IX n.º 3 (vigor 2024-09-25). The proposal is informed to TML and the
grantor at least 30 days before it takes effect. -/
def tariffNoticeOk (informed effect : Date) : Bool := decide (informed.toDays + 30 ≤ effect.toDays)

/-- Source: DL 78/2005 [anexo] art. Base IX n.º 4 (vigor 2024-09-25). The grantor's opposition is valid if made
within 15 days of receipt, reasoned, on ground a) (regime not observed) or b) (public interest). -/
def tariffOppositionValid (received opposed : Date) (reasoned regimeBreached publicInterest : Bool) : Bool :=
  decide (received ≤ opposed) && decide (opposed.toDays ≤ received.toDays + 15) && reasoned &&
    (regimeBreached || publicInterest)

/-- Source: DL 78/2005 [anexo] art. Base IX n.º 5 (vigor 2024-09-25). Rebalancing after a valid public-interest
opposition, under Base VII (including its floor). -/
def tariffRebalancing (oppositionValid publicInterest : Bool) (impact : Nat) : Bool :=
  rebalancingEntitled false (oppositionValid && publicInterest) impact

theorem opposition_closes_before_effect (inf eff opp : Date) (hn : tariffNoticeOk inf eff = true)
    (ho : tariffOppositionValid inf opp true true false = true) : opp.toDays < eff.toDays := by
  simp [tariffNoticeOk, tariffOppositionValid] at hn ho
  omega

theorem tariff_opposition_below_floor_no_rebalancing (i : Nat) (h : i < 5000000) :
    tariffRebalancing true true i = false :=
  rebalancing_needs_floor _ _ _ h

/-! ## Base XIII — rolling stock -/

/-- Source: DL 78/2005 [anexo] art. Base XIII n.º 4 (vigor 1900-01-01). The State (or its designee) acquires the
rolling stock if the leasing or alternative structure is not implemented by 2006-06-30. -/
def stateAcquiresRollingStock (implementedOn : Option Date) : Bool :=
  match implementedOn with
  | none => true
  | some d => decide (d > ⟨2006, 6, 30⟩)

/-! ## Base XV — penalties -/

/-- Source: DL 78/2005 [anexo] art. Base XV n.º 1 (vigor 1900-01-01). The penalty lies within the contractual
bounds for the gravity of the breach (bounds are inputs from the contract). -/
def penaltyWithinBounds (lo hi penalty : Nat) : Bool := decide (lo ≤ penalty) && decide (penalty ≤ hi)

/-- Source: DL 78/2005 [anexo] art. Base XV n.º 3 (vigor 1900-01-01). Last day for the written defence: 20 days
after notification of the draft decision. -/
def defenceDeadline (notified : Date) : Date := notified.addDays 20

/-- Source: DL 78/2005 [anexo] art. Base XV n.º 5 (vigor 1900-01-01). Payment is due whether or not the decision
is challenged. -/
def paymentDue (_challenged : Bool) : Bool := true

/-- Source: DL 78/2005 [anexo] art. Base XV n.º 8 (vigor 1900-01-01). Split of a fine: 40 % to INTF, 60 % to the
State (INTF truncated, State takes the remainder). -/
def fineSplit (fine : Nat) : Nat × Nat := (fine * 40 / 100, fine - fine * 40 / 100)

theorem fine_split_total (f : Nat) : (fineSplit f).1 + (fineSplit f).2 = f := by
  simp only [fineSplit]; omega

theorem fine_split_intf_le_state (f : Nat) : (fineSplit f).1 ≤ (fineSplit f).2 := by
  simp only [fineSplit]; omega

/-! ## Base XVIII — redemption -/

/-- Source: DL 78/2005 [anexo] art. Base XVIII n.º 1 (vigor 2024-09-25). First day on which the concession may be
redeemed by written notice. -/
def redemptionFrom : Date := ⟨2029, 1, 29⟩

/-- Source: DL 78/2005 [anexo] art. Base XVIII n.º 1 (vigor 2024-09-25). Redemption allowed: written notice on
or after 2029-01-29 (and while the contract is in force, Base III). -/
def redemptionAllowed (written : Bool) (notice : Date) : Bool :=
  written && decide (redemptionFrom ≤ notice) && decide (notice ≤ concessionEnd)

/-- Source: DL 78/2005 [anexo] art. Base XVIII n.º 3 (vigor 1900-01-01). A liability is assumed if it arises from
the concession object and is needed for it (a), predates the notice or was authorised in writing (b), results from
diligent negotiation (c), and the audit of n.º 5 confirms it. -/
def liabilityAssumed (objectRelatedAndNeeded : Bool) (createdOn notice : Date)
    (writtenAuth diligent auditOk : Bool) : Bool :=
  objectRelatedAndNeeded && (decide (createdOn < notice) || writtenAuth) && diligent && auditOk

/-- Source: DL 78/2005 [anexo] art. Base XVIII n.º 5 (vigor 1900-01-01). Latest end of the audit: six months
after its start. -/
def auditDeadline (start : Date) : Date :=
  if start.m + 6 ≤ 12 then ⟨start.y, start.m + 6, start.d⟩ else ⟨start.y + 1, start.m + 6 - 12, start.d⟩

theorem redemption_window_days : concessionEnd.toDays - redemptionFrom.toDays = 791 := by decide

theorem no_redemption_before (n : Date) (h : n < redemptionFrom) : redemptionAllowed true n = false := by
  simp only [redemptionAllowed, Bool.true_and]
  have : ¬ (redemptionFrom ≤ n) := by
    change n.key < redemptionFrom.key at h
    change ¬ redemptionFrom.key ≤ n.key
    omega
  simp [this]

end Law.Acts.DL_78_2005.P007
