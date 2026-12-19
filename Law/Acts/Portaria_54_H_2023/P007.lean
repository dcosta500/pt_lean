import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 54-H/2023 (PEPAC, vinho: promoção e comunicação nos países terceiros), part 7

## Articles formalized ([decreto])
* art. 7 — duration of support: one year per market (n.º 1); third-country promotion at most three years,
  extendable twice, never more than nine consecutive years per beneficiary and market (n.º 2); years counted from
  the payment year on the last approval / amendment decision (n.º 3). `perApprovalOk`, `cumulativeCap`, `art7Ok`.
* art. 8 — project at most one year, dates fixed by the aviso (n.º 1); eligible expenses only within the material
  execution period, save aviso exceptions (n.º 2). `projectDurationOk`, `expenseEligible`.
* art. 10 — national top-up of the EU level, at most 30 % (SMEs of the wine sector) / 20 % (others) of eligible
  expenses (n.ºs 3–4), not applicable to DO "Porto" and Azores products (n.º 6). `nationalTopUpCap`.
* art. 13 — decision within 90 consecutive days from a complete application (n.º 4); the aviso's priority criteria
  must include at least one annex criterion (n.º 3); reasons required for refusal / restricted approval (n.º 5).
* art. 15 — IFAP sends the acceptance term within 15 working days of the art. 13 n.º 4 notification (n.º 2);
  no signature within 30 working days of sending = caducidade of the approval (n.º 3).
* art. 16 — amendment requests: before the last/only payment request (n.º 1); refused if they change the priority
  score where art. 14 n.º 1 occurred, exceed the approved amount, or cut it by more than 20 % (n.º 2); decision
  within 45 consecutive days (n.º 3). `amendmentAdmissible`.
* art. 17 — one advance and one payment request (n.º 1); advance ≤ 80 % of approved support against a guarantee ≥
  the advance (n.º 2), filed by the end of material execution and before the first payment request (n.º 3); two
  payment requests for beneficiaries of art. 3 a), c), e) when the first is ≥ € 200 000 (n.º 4); last/only payment
  request within 90 consecutive days after the end of material execution (n.º 5); accepted payment means (n.º 6).
* art. 18 — payment within six months of the payment request (from the control report if sampled) or 30 days of
  the advance request (n.ºs 2–3); advance deducted (n.º 4); guarantee released within 60 days of payment (n.º 5).
* art. 22 — consequences of breaches (n.º 2, as a table over the cited obligations); the 10 % / 50 % deviation
  bands (n.º 3, `paymentAfterDeviation`); refund within 30 days of notification on resolution, except force
  majeure, then default interest (n.º 4).
Triaged: none.

## Modelling choices and readings
* Money in cents, rates in milli-percent (100 % = 100 000). Percent-of-money caps are compared by cross-multiplication
  (no rounding is introduced).
* Days are `Date.toDays` numbers. "dias seguidos" = plain addition (start day excluded); "dias úteis" use
  `Law.Prazos.addC C.biz` for an arbitrary calendar `C`; "seis meses" / "um ano" use `Law.Prazos.addMonths`
  (CC art. 279 c)). The CC/CPA end-of-period transfer rules are not applied: the portaria counts its own periods.
* Art. 7: n.º 1 ("duração máxima do apoio por mercado é de um ano") and n.º 2 (three years, up to nine) both speak of
  the "duração máxima do apoio" per market, and the whole portaria concerns third countries (art. 1), so read
  literally they clash (`art7_literal_clash`). They are reconciled by reading n.º 1 as the length of each approved
  support (consistent with art. 8 n.º 1, one-year projects) and n.º 2 as the cumulative run of successive approvals,
  counted per n.º 3 by payment year. That reading is the one encoded; the clash is recorded as a note, not a finding.
  The length of each extension is not stated; only the 9-year total bounds it (`cumulativeCap`).
* Art. 7 n.º 2 caps "nove anos consecutivos": a non-consecutive run is not limited by the text (a gap year restarts
  the count). Recorded as a note (it is how the text is drafted, not shown to be an error).
* Art. 17 n.º 1 (only one payment request) vs n.º 4 (two): n.º 4 opens with "Sem prejuízo do disposto no n.º 1" but is
  plainly an exception; encoded as such (note, not a finding).
* Art. 22 n.º 3: the deviation is read as (requested − established) / established, counted only when the request
  exceeds the established amount (a request below the established amount is paid at the established amount under
  a)). "redução ... de valor igual à diferença detetada" = established − (requested − established).
* Art. 22 n.º 2 cites alíneas of art. 9 and of DL 12/2023 art. 13 n.º 1; their content is not restated here, the
  breach is an input tag (`Breach`).
* Left out as judgment inputs: hierarchy scoring (art. 13 n.º 2, annex criteria), "disponibilidade orçamental"
  (art. 18 n.º 2), the EU maximum level and the aviso's rates (art. 10 n.ºs 3, 5), forms of support (art. 10 n.º 1).

## Findings
None. Notable theorems: `art7_literal_clash`, `deviation_cliff_50`, `deviation_cliff_10`,
`deviation_not_monotone`, `payment_le_established`, `signature_deadline_bound`.
-/

namespace Law.Acts.Portaria_54_H_2023.P007

open Law Law.Prazos

/-! ## Art. 7 — duration of support -/

/-- Source: Portaria 54-H/2023 [decreto] art. 7 n.º 1 (vigor 2026-04-29). Each approved support lasts at most one year
per market (years). -/
def maxYearsPerApproval : Nat := 1

/-- Source: Portaria 54-H/2023 [decreto] art. 7 n.º 2 (vigor 2026-04-29). Base period 3 years, at most two extensions,
total never above 9 consecutive years per beneficiary and market; `extensions` = lengths (years) of the extensions
granted. -/
def cumulativeCap (extensions : List Nat) : Option Nat :=
  if extensions.length ≤ 2 then some (min 9 (3 + extensions.foldl (· + ·) 0)) else none

/-- Source: Portaria 54-H/2023 [decreto] art. 7 n.ºs 1–3 (vigor 2026-04-29). One approval of `yearsThisApproval`
years, and a consecutive run of `consecutiveYears` (counted from the payment year on the last approval / amendment
decision, n.º 3) for this beneficiary and market. -/
def art7Ok (yearsThisApproval consecutiveYears : Nat) (extensions : List Nat) : Bool :=
  decide (yearsThisApproval ≤ maxYearsPerApproval) &&
  match cumulativeCap extensions with
  | some c => decide (consecutiveYears ≤ c)
  | none => false

/-- The total never exceeds nine consecutive years, whatever the extensions. -/
theorem art7_total_le_9 (y r : Nat) (e : List Nat) (h : art7Ok y r e = true) : r ≤ 9 := by
  by_cases hl : e.length ≤ 2 <;> simp [art7Ok, cumulativeCap, hl] at h
  omega

/-- Without extensions the run is capped at three years. -/
theorem art7_no_ext (y r : Nat) (h : art7Ok y r [] = true) : r ≤ 3 := by
  simp [art7Ok, cumulativeCap] at h; omega

/-- Literal clash: a three-year run on one market, allowed by n.º 2, breaks n.º 1 if n.º 1 is read as a bound on the
total duration per market rather than per approval. -/
theorem art7_literal_clash :
    art7Ok 1 3 [] = true ∧ ¬ (3 ≤ maxYearsPerApproval) := by decide

/-! ## Art. 8 — project duration and eligible period -/

/-- Source: Portaria 54-H/2023 [decreto] art. 8 n.º 1 (vigor 1900-01-01). A project lasts at most one year from the
start date fixed in the aviso. -/
def projectDurationOk (start finish : Date) : Bool :=
  decide (start ≤ finish) && decide (finish ≤ addMonths start 12)

/-- Source: Portaria 54-H/2023 [decreto] art. 8 n.º 2 (vigor 1900-01-01). An expense of an approved action is
eligible if directly related to it and carried out in the material execution period, unless the aviso provides an
exception. -/
def expenseEligible (directlyRelated : Bool) (day execStart execEnd : Nat) (avisoException : Bool) : Bool :=
  directlyRelated && (decide (execStart ≤ day ∧ day ≤ execEnd) || avisoException)

/-! ## Art. 10 — national top-up -/

/-- Source: Portaria 54-H/2023 [decreto] art. 10 n.º 4 a)–b) (vigor 2026-04-29). Cap of the national top-up,
milli-percent of eligible expenses: 30 % for micro, small and medium wine-sector enterprises, 20 % otherwise. -/
def nationalTopUpRate (sme : Bool) : Rate := if sme then 30000 else 20000

/-- Source: Portaria 54-H/2023 [decreto] art. 10 n.ºs 3, 4, 6 (vigor 2026-04-29). The national top-up `topUp` is lawful
if the action is not DO "Porto" / Azores (no top-up for those) and `topUp ≤ rate × eligible`. -/
def nationalTopUpOk (sme portoOrAzores : Bool) (eligible topUp : Cents) : Bool :=
  if portoOrAzores then topUp == 0
  else decide (0 ≤ topUp ∧ topUp * 100000 ≤ eligible * nationalTopUpRate sme)

theorem topUp_le_30pct (sme p : Bool) (e t : Cents) (he : 0 ≤ e) (h : nationalTopUpOk sme p e t = true) :
    t * 100000 ≤ e * 30000 := by
  unfold nationalTopUpOk nationalTopUpRate at h
  cases p <;> cases sme <;> simp at h <;> unfold Cents at * <;> omega

theorem topUp_porto_azores_zero (sme : Bool) (e t : Cents) (h : nationalTopUpOk sme true e t = true) : t = 0 := by
  simpa [nationalTopUpOk] using h

/-! ## Art. 13 — decision -/

/-- Source: Portaria 54-H/2023 [decreto] art. 13 n.º 4 (vigor 1900-01-01). IVV decides within 90 consecutive days from
the day the application is complete and well instructed. -/
def decisionDeadline (completeDay : Nat) : Nat := completeDay + 90

/-- Source: Portaria 54-H/2023 [decreto] art. 13 n.º 3 (vigor 1900-01-01). The aviso's priority criteria include at
least one annex criterion (`annex` = membership in the annex). -/
def avisoCriteriaOk {α : Type} (annex : α → Bool) (avisoCriteria : List α) : Bool := avisoCriteria.any annex

/-- Source: Portaria 54-H/2023 [decreto] art. 13 n.º 5 (vigor 1900-01-01). A refusal or a restricted approval is
notified under CPA art. 121 ff. with reasons in fact and law; a full approval needs no such hearing. -/
inductive Decision | approved | approvedRestricted | refused
  deriving DecidableEq

def needsReasonsAndHearing : Decision → Bool
  | .approved => false
  | _ => true

/-! ## Art. 15 — acceptance term -/

/-- Source: Portaria 54-H/2023 [decreto] art. 15 n.º 2 (vigor 1900-01-01). IFAP sends the acceptance term within 15
working days of the art. 13 n.º 4 notification. -/
def sendDeadline (C : Cal) (notified : Nat) : Nat := addC C.biz notified 15

/-- Source: Portaria 54-H/2023 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Failure to sign within 30 working days of the
sending makes the approval lapse (caducidade). `signed = none` = never signed. -/
def approvalLapses (C : Cal) (sent : Nat) (signed : Option Nat) : Bool :=
  match signed with
  | none => true
  | some d => decide (addC C.biz sent 30 < d)

/-- If IFAP sends on time, the signature deadline never falls later than 45 working days after notification. -/
theorem signature_deadline_bound (C : Cal) (notified sent : Nat) (h : sent ≤ sendDeadline C notified) :
    addC C.biz sent 30 ≤ addC C.biz notified 45 := by
  have := addC_mono_s C.biz h 30
  rw [show (45 : Nat) = 15 + 30 from rfl, addC_add]; exact this

/-! ## Art. 16 — amendments -/

/-- Source: Portaria 54-H/2023 [decreto] art. 16 n.ºs 1–2 (vigor 2025-01-03). An amendment request is admissible if
filed within the aviso's period and before the last/only payment request, it does not change the priority/tie-break
score in a competition where art. 14 n.º 1 occurred, and the new amount is ≤ the approved amount and cuts it by at
most 20 %. -/
def amendmentAdmissible (withinAvisoPeriod beforeLastPaymentRequest : Bool)
    (art14n1Occurred changesScore : Bool) (approved newAmount : Cents) : Bool :=
  withinAvisoPeriod && beforeLastPaymentRequest && !(art14n1Occurred && changesScore) &&
  decide (newAmount ≤ approved) && decide (approved * 80 ≤ newAmount * 100)

/-- Source: Portaria 54-H/2023 [decreto] art. 16 n.º 3 (vigor 2025-01-03). Decision within 45 consecutive days of a
complete, reasoned and instructed amendment request. -/
def amendmentDecisionDeadline (submitted : Nat) : Nat := submitted + 45

/-- An admissible amendment keeps the amount within [80 %, 100 %] of the approved amount. -/
theorem amendment_band (a b c d : Bool) (ap n : Cents) (h : amendmentAdmissible a b c d ap n = true) :
    ap * 80 ≤ n * 100 ∧ n ≤ ap := by
  simp [amendmentAdmissible] at h; exact ⟨h.2, h.1.2⟩

/-! ## Art. 17 — advance and payment requests -/

/-- Source: Portaria 54-H/2023 [decreto] art. 17 n.ºs 2–3 (vigor 1900-01-01). An advance request is admissible if it is
≤ 80 % of the approved support, backed by a guarantee ≥ the advance in favour of IFAP, filed by the end of material
execution and before the first payment request. -/
def advanceOk (approved advance guarantee : Cents) (filed execEnd : Nat) (beforeFirstPaymentRequest : Bool) : Bool :=
  decide (advance * 100 ≤ approved * 80) && decide (advance ≤ guarantee) && decide (filed ≤ execEnd) &&
  beforeFirstPaymentRequest

/-- Beneficiary categories of art. 3 (alíneas a)–e)); the content of each alínea is not restated. -/
inductive Beneficiary | a | b | c | d | e
  deriving DecidableEq

/-- Source: Portaria 54-H/2023 [decreto] art. 17 n.ºs 1, 4 (vigor 1900-01-01). Number of payment requests allowed: two
for beneficiaries of art. 3 a), c), e) whose first request is ≥ € 200 000 of approved amount and is filed by the end
of material execution; otherwise one. -/
def maxPaymentRequests (ben : Beneficiary) (firstRequest : Cents) (firstFiled execEnd : Nat) : Nat :=
  if (ben = .a ∨ ben = .c ∨ ben = .e) ∧ 20000000 ≤ firstRequest ∧ firstFiled ≤ execEnd then 2 else 1

/-- Source: Portaria 54-H/2023 [decreto] art. 17 n.º 5 (vigor 1900-01-01). The last/only payment request is due
within 90 consecutive days after the end of material execution. -/
def finalRequestDeadline (execEnd : Nat) : Nat := execEnd + 90

/-- Source: Portaria 54-H/2023 [decreto] art. 17 n.º 6 (vigor 1900-01-01). Only expenses executed and paid by
bank transfer, account debit or cheque, proven by bank statement, are accepted. -/
inductive PayMeans | transfer | debit | cheque | cash | other
  deriving DecidableEq

def expenseAccepted (executed : Bool) (m : PayMeans) (bankStatement : Bool) : Bool :=
  executed && bankStatement && (m == .transfer || m == .debit || m == .cheque)

/-- Only beneficiaries of art. 3 a), c), e) can get two payment requests (never b) or d)). -/
theorem two_requests_only_ace (ben : Beneficiary) (f : Cents) (x y : Nat) (h : maxPaymentRequests ben f x y = 2) :
    ben = .a ∨ ben = .c ∨ ben = .e := by
  unfold maxPaymentRequests at h; split at h
  · next hh => exact hh.1
  · simp at h

/-! ## Art. 18 — payments -/

/-- Source: Portaria 54-H/2023 [decreto] art. 18 n.ºs 2–3 (vigor 1900-01-01). IFAP pays within six months of a complete
payment request (from the conclusion of the control report when the request is sampled for on-the-spot control). -/
def paymentDeadline (requested : Date) (controlReport : Option Date) : Date :=
  addMonths (controlReport.getD requested) 6

/-- Source: Portaria 54-H/2023 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Advance paid within 30 consecutive days of
a complete advance request. -/
def advancePaymentDeadline (requested : Nat) : Nat := requested + 30

/-- Source: Portaria 54-H/2023 [decreto] art. 18 n.º 4 (vigor 1900-01-01). The advance already paid is deducted from
the payment request. -/
def netPayment (amount advancePaid : Cents) : Cents := amount - advancePaid

/-- Source: Portaria 54-H/2023 [decreto] art. 18 n.º 5 (vigor 1900-01-01). The art. 17 n.º 2 guarantee is released
within 60 consecutive days of the payment. -/
def guaranteeReleaseDeadline (paid : Nat) : Nat := paid + 60

/-! ## Art. 22 — reductions and exclusions -/

/-- Source: Portaria 54-H/2023 [decreto] art. 22 n.º 3 a)–c) (vigor 2026-08-26). Payment after comparing the requested
amount `s` with the established amount `a` (deviation = (s − a)/a when s > a): < 10 % pays `a`; 10 %–50 % pays
`a − (s − a)`; > 50 % pays nothing. -/
def paymentAfterDeviation (s a : Cents) : Cents :=
  if (if s > a then s - a else 0) * 100 < a * 10 then a
  else if (if s > a then s - a else 0) * 100 ≤ a * 50 then a - (if s > a then s - a else 0)
  else 0

theorem payment_le_established (s a : Cents) (ha : 0 ≤ a) : paymentAfterDeviation s a ≤ a := by
  unfold paymentAfterDeviation; unfold Cents at *; split <;> split <;> (try split) <;> omega

theorem payment_nonneg (s a : Cents) (ha : 0 ≤ a) : 0 ≤ paymentAfterDeviation s a := by
  unfold paymentAfterDeviation; unfold Cents at *; split <;> split <;> (try split) <;> omega

/-- Cliff at 50 %: one more cent requested moves the payment from half the established amount to zero. -/
theorem deviation_cliff_50 : paymentAfterDeviation 15000 10000 = 5000 ∧ paymentAfterDeviation 15001 10000 = 0 := by
  decide

/-- Cliff at 10 %: one cent more requested costs 10 % of the established amount. -/
theorem deviation_cliff_10 : paymentAfterDeviation 10999 10000 = 10000 ∧ paymentAfterDeviation 11000 10000 = 9000 := by
  decide

/-- The payment is not monotone in the amount requested: crossing the 10 % threshold lowers it. -/
theorem deviation_not_monotone :
    paymentAfterDeviation 10999 10000 > paymentAfterDeviation 11000 10000 := by decide

/-- Source: Portaria 54-H/2023 [decreto] art. 22 n.º 2 a)–e) (vigor 2026-08-26). Breaches of the obligations cited in
n.º 2 (tagged by alínea of n.º 2). -/
inductive Breach
  | a_actions        -- DL 12/2023 art. 13 n.º 1 a), d), g); art. 9 b), h)
  | b_total          -- DL 12/2023 art. 13 n.º 1 f)
  | c_publicContract -- art. 9 i)
  | d_resolution     -- art. 9 j)
  | e_lateFinal      -- art. 17 n.º 5
  deriving DecidableEq

inductive Consequence
  | excludeActionPayments    -- payments for the actions in breach
  | excludeAllPayments
  | excludeContractExpenses  -- per Commission public-procurement correction guidelines
  | resolveAndReduce100
  | resolveLoseRecover       -- resolution, loss for the expenses concerned, recovery of amounts paid
  deriving DecidableEq

/-- Source: Portaria 54-H/2023 [decreto] art. 22 n.º 2 a)–e) (vigor 2026-08-26). Consequence of each breach. -/
def consequence : Breach → Consequence
  | .a_actions => .excludeActionPayments
  | .b_total => .excludeAllPayments
  | .c_publicContract => .excludeContractExpenses
  | .d_resolution => .resolveAndReduce100
  | .e_lateFinal => .resolveLoseRecover

/-- Source: Portaria 54-H/2023 [decreto] art. 22 n.º 2 d)–e) (vigor 2026-08-26). Breaches that resolve the acceptance
term. -/
def resolvesTerm (b : Breach) : Bool := b == .d_resolution || b == .e_lateFinal

/-- Source: Portaria 54-H/2023 [decreto] art. 22 n.º 4 (vigor 2026-08-26). On resolution, amounts received are returned
within 30 consecutive days of notification, unless force majeure (Reg. (UE) 2021/2116 art. 3 n.º 1); after that,
default interest runs. Returns `none` when no refund is due, else the last day without interest. -/
def refundDeadline (forceMajeure : Bool) (notified : Nat) : Option Nat :=
  if forceMajeure then none else some (notified + 30)

def defaultInterestRuns (forceMajeure : Bool) (notified refunded : Nat) : Bool :=
  match refundDeadline forceMajeure notified with
  | none => false
  | some d => decide (d < refunded)

end Law.Acts.Portaria_54_H_2023.P007
