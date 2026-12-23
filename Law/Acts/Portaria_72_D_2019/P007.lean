import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 72-D/2019 — PDR 2020 support for preventive investment against natural disasters, batch 007

## Articles formalized (all [decreto])
6 (eligibility of operations: ≥ 5 000 € eligible cost, start after application save art. 7 n.º 3),
7 (eligible expenses: consultancy capped at 3 % of approved eligible expense, up to 6 months before application),
9 (beneficiary obligations: 5-year / 3-year (PME) holding periods from final payment, 3-year document retention,
proof of physical start by a non-advance payment request, extension by the manager),
10 (non-repayable grant of 80 % of eligible expense, capped at 80 000 € per beneficiary),
13 (opinion within 45 working days and decision within 60 working days of the application deadline, notice within
5 working days of the decision; missing documents ground refusal),
14 (acceptance within 30 working days, else caducidade, save justified reason not imputable and accepted),
15 (start within 6 months, finish within 24 months of acceptance; extension),
16 (payment requests: payment means, advance ≤ 50 % of public expense with 100 % guarantee, advance against invoice
regularised in 45 working days else repaid in 30 working days, last instalment ≥ 20 % of eligible expense, at most 4
requests, last request within 90 days of conclusion, closure-year cut-off 3 months before PDR closure),
20 (reductions and exclusions: total repayment, exclusion for false information, 25 % reduction, revocation).

## Modelling choices
* Money in cents, rates in milli-percent (`Law.Common`). The 80 % grant is kept exact in units of 10⁻⁵ cent
  (`supportScaled`); the text does not round.
* Working-day periods ("dias úteis") use `Law.Prazos.addC C.biz` over an arbitrary calendar `C`; day numbers are
  `Date.toDays`. Month/year periods use `Law.Prazos.addMonths`. "90 dias" (art. 16 n.º 10) is counted as continuous
  calendar days from the conclusion date; no end-of-period transfer is modelled.
* Judgement calls ("coerência técnica", "devidamente justificados", "motivo justificado") are `Bool` inputs.
* Art. 14 n.º 2 does not say when the 30 working days start; the start day is an input (`start`).
  Art. 16 n.º 7 does not say when the 30 working days start; we take the end of the 45-day window of n.º 6.
* Art. 20 n.ºs 3 and 7 say "suscetível de determinar": the consequence is discretionary, modelled as a `Bool`
  decision of the authority; n.ºs 4 and 5 are mandatory ("determina").
* Art. 9 n.º 1 k): the longer national / State-aid period is an input (`otherYears`).
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* `last_instalment_infeasible_A`, `last_instalment_feasible_B`: depends on the reading. Art. 16 n.º
  8 orders «devendo o montante da última prestação representar, pelo menos, 20 % da despesa total
  elegível da operação», and by art. 10 n.º 3 «O limite máximo do apoio é de 80.000 euros por
  beneficiário.»
  - If that «montante» is the amount paid in the last instalment, no operation with eligible expense
    above 400 000 € can meet the rule: 20 % of the expense exceeds the whole grant
    (`last_instalment_infeasible_A`).
  - If it is the eligible expense claimed in the last request, the rule can always be met
    (`last_instalment_feasible_B`). No defect.

## Notes (not findings)
* Art. 7 n.º 1 c): the 3 % cap is measured on the total approved eligible expense, which includes the consultancy
  itself (a fixed-point constraint, `consultancyOk`); harmless.
* `cap_binds_iff`: the 80 000 € ceiling binds exactly above 100 000 € of eligible expense.
* `min_grant`: an eligible operation (art. 6 a)) gets at least 4 000 € if the per-beneficiary ceiling is not already
  used up.
* `opinion_before_decision`, `notice_latest`: the 45-day opinion deadline always precedes the 60-day decision
  deadline, and candidates hear of the decision at the latest 65 working days after the application deadline.

## Left out
Art. 9 n.º 1 a)–f), i)–o) (qualitative duties, as `Bool` flags only), art. 20 n.ºs 1, 2, 6 (references to EU
regulations, DL 159/2014, DL 195/2012 and to the annex, not read here), art. 16 n.ºs 1–2 (procedure).
-/

namespace Law.Acts.Portaria_72_D_2019.P007

open Law Law.Prazos

/-! ## Art. 6 — eligibility of operations -/

/-- Source: Portaria 72-D/2019 [decreto] art. 6 a) (vigor 1900-01-01). Minimum eligible cost, 5 000 € in cents. -/
def minEligibleCost : Cents := 500000

/-- Inputs to art. 6 (judgement-based conditions as flags). Days are `Date.toDays` numbers. -/
structure Operation where
  /-- eligible cost established in the analysis (cents) -/
  eligibleCost : Cents
  /-- fits the objectives of art. 2 -/
  fitsObjectives : Bool
  /-- covered by a contingency plan (art. 3 g)) -/
  inContingencyPlan : Bool
  /-- absent a plan, a prior study shows vulnerability and benefit -/
  priorStudy : Bool
  applicationDay : Nat
  startDay : Nat
  /-- the early start is covered by art. 7 n.º 3 (only consultancy expenses before the application) -/
  earlyStartCoveredBy7_3 : Bool
  /-- external financing secured, or not applicable -/
  externalFinancingOk : Bool
  technicallyCoherent : Bool
  /-- supported under another scheme (action 3.2, operations 3.1.2, 10.2.1.1 of PDR 2020, …) -/
  supportedElsewhere : Bool
  /-- licensing and other legal conditions met -/
  legalConditionsMet : Bool

/-- Source: Portaria 72-D/2019 [decreto] art. 6 a)–g) (vigor 1900-01-01). Eligibility of an operation:
cost ≥ 5 000 €, contingency plan or (failing one) prior study, start after the application save art. 7 n.º 3,
financing, technical coherence, no double support, legal conditions. -/
def operationEligible (o : Operation) : Bool :=
  o.fitsObjectives &&
  decide (minEligibleCost ≤ o.eligibleCost) &&
  (o.inContingencyPlan || o.priorStudy) &&
  (decide (o.applicationDay < o.startDay) || o.earlyStartCoveredBy7_3) &&
  o.externalFinancingOk && o.technicallyCoherent && !o.supportedElsewhere && o.legalConditionsMet

/-! ## Art. 7 — eligible expenses -/

/-- Source: Portaria 72-D/2019 [decreto] art. 7 n.º 1 c) (vigor 1900-01-01). Consultancy cap: 3 % of the
total approved eligible expense (milli-percent). -/
def consultancyCapRate : Rate := 3000

/-- Source: Portaria 72-D/2019 [decreto] art. 7 n.º 1 c) (vigor 1900-01-01). Consultancy and follow-up
expenses within 3 % of the total approved eligible expense (which includes them). -/
def consultancyOk (consultancy totalApproved : Cents) : Prop :=
  0 ≤ consultancy ∧ consultancy * 100000 ≤ scaled totalApproved consultancyCapRate

instance (c t : Cents) : Decidable (consultancyOk c t) := by unfold consultancyOk; infer_instance

/-- Kind of expense under art. 7 n.º 1. -/
inductive ExpenseKind | building | equipment | consultancy | other
  deriving DecidableEq, Repr

/-- Source: Portaria 72-D/2019 [decreto] art. 7 n.ºs 1–3 (vigor 1900-01-01); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. Timing eligibility of an expense: after the
application, or (consultancy only, n.º 3) up to 6 months before it; equipment may further require
DGAV recognition of technical coherence (n.º 2, flag `dgavOk`, true when not required). -/
def expenseTimingOk (k : ExpenseKind) (application expense : Date) (dgavOk : Bool) : Bool :=
  (decide (application ≤ expense) ||
    (k == .consultancy && decide (mesesAntes application 6 ≤ expense))) &&
  (k != .equipment || dgavOk)

/-- Application of 31 August: a consultancy expense of 28 February is in time, one of the 27th is
not. -/
example :
    expenseTimingOk .consultancy ⟨2026, 8, 31⟩ ⟨2026, 2, 28⟩ true = true ∧
    expenseTimingOk .consultancy ⟨2026, 8, 31⟩ ⟨2026, 2, 27⟩ true = false := by decide

/-! ## Art. 10 — form, level and ceiling of support -/

/-- Source: Portaria 72-D/2019 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Support level 80 % of total
eligible expense (milli-percent). -/
def supportRate : Rate := 80000

/-- Source: Portaria 72-D/2019 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Ceiling of 80 000 € per
beneficiary (cents). -/
def supportCap : Cents := 8000000

/-- Source: Portaria 72-D/2019 [decreto] art. 10 n.ºs 1–3 (vigor 1900-01-01). Non-repayable grant of 80 % of
the eligible expense, within what is left of the 80 000 € per-beneficiary ceiling (`usedCap` = support already
granted to the same beneficiary). Units of 10⁻⁵ cent, exact. -/
def supportScaled (eligible usedCap : Cents) : Int :=
  max 0 (min (scaled eligible supportRate) ((supportCap - usedCap) * 100000))

/-- The ceiling binds exactly above 100 000 € of eligible expense (first operation of the beneficiary). -/
theorem cap_binds_iff (E : Cents) (h : 0 ≤ E) :
    supportScaled E 0 = scaled E supportRate ↔ E ≤ 10000000 := by
  unfold supportScaled scaled supportRate supportCap
  unfold Cents at *
  constructor
  · intro hs; omega
  · intro hs; omega

/-- An operation meeting art. 6 a) gets at least 4 000 € as long as that much ceiling is left. -/
theorem min_grant (E used : Cents) (hE : minEligibleCost ≤ E) (hu : used ≤ supportCap - 400000) :
    400000 * 100000 ≤ supportScaled E used := by
  unfold supportScaled scaled supportRate supportCap minEligibleCost at *
  unfold Cents at *
  omega

/-! ## Art. 16 n.º 8 — last instalment (finding) -/

/-- Source: Portaria 72-D/2019 [decreto] art. 16 n.º 8 (vigor 2025-06-18). Reading A: the amount *paid* in
the last instalment (10⁻⁵ cent) is at least 20 % of the total eligible expense, and cannot exceed the grant. -/
def lastInstalmentOkA (E used lastPaidScaled : Int) : Prop :=
  scaled E 20000 ≤ lastPaidScaled ∧ lastPaidScaled ≤ supportScaled E used

/-- Source: Portaria 72-D/2019 [decreto] art. 16 n.º 8 (vigor 2025-06-18). Reading B: the eligible expense
claimed in the last request is at least 20 % of the total eligible expense. -/
def lastInstalmentOkB (E lastExpense : Cents) : Prop :=
  scaled E 20000 ≤ lastExpense * 100000 ∧ lastExpense ≤ E

/-- Finding that depends on the reading: if art. 16 n.º 8 measures the amount paid (reading A), no
operation above 400 000 € of eligible expense can meet it, whatever the beneficiary's previous
support. Under reading B there is no defect (`last_instalment_feasible_B`). -/
theorem last_instalment_infeasible_A (E used : Cents) (hE : 40000000 < E) (hu : 0 ≤ used) :
    ¬ ∃ p, lastInstalmentOkA E used p := by
  rintro ⟨p, h1, h2⟩
  unfold supportScaled scaled supportRate supportCap at *
  unfold Cents at *
  omega

/-- Under reading B the rule is always satisfiable (claim the whole expense last, or any ≥ 20 % share). -/
theorem last_instalment_feasible_B (E : Cents) (hE : 0 ≤ E) : lastInstalmentOkB E E := by
  unfold lastInstalmentOkB scaled; unfold Cents at *; omega

/-! ## Art. 16 — other payment rules -/

/-- Source: Portaria 72-D/2019 [decreto] art. 16 n.º 3 (vigor 2025-06-18). Accepted payment means, proven by
bank statement. -/
inductive PayMeans | transfer | debit | cheque | cash | other
  deriving DecidableEq, Repr

/-- Source: Portaria 72-D/2019 [decreto] art. 16 n.º 3 (vigor 2025-06-18). Only bank transfer, debit or
cheque, proven by bank statement, are accepted. -/
def paymentMeansOk (m : PayMeans) (bankStatement : Bool) : Bool :=
  (m == .transfer || m == .debit || m == .cheque) && bankStatement

/-- Source: Portaria 72-D/2019 [decreto] art. 16 n.º 4 (vigor 2025-06-18). Advance of at most 50 % of the
approved public expense, against a guarantee of 100 % of the advance in favour of IFAP. -/
def advanceOk (advance approvedPublic guarantee : Cents) : Prop :=
  0 ≤ advance ∧ 2 * advance ≤ approvedPublic ∧ advance ≤ guarantee

/-- Source: Portaria 72-D/2019 [decreto] art. 16 n.º 9 (vigor 2025-06-18). At most four payment requests per
approved application, advance request not counted. -/
def requestCountOk (nonAdvanceRequests : Nat) : Bool := nonAdvanceRequests ≤ 4

/-- Source: Portaria 72-D/2019 [decreto] art. 16 n.ºs 6–7 (vigor 2025-06-18). Advance against invoice: proof of
full payment due within 45 working days of receipt; failing that, repayment within 30 working days (counted here
from the end of the 45-day window), with default interest from the payment date. Returns the two deadlines. -/
def invoiceAdvanceDeadlines (C : Cal) (received : Nat) : Nat × Nat :=
  let reg := addC C.biz received 45
  (reg, addC C.biz reg 30)

/-- Source: Portaria 72-D/2019 [decreto] art. 16 n.ºs 6–7 (vigor 2025-06-18). Default interest runs from the
payment date only when the advance was not regularised in time. -/
def defaultInterestRuns (C : Cal) (received : Nat) (regularisedOn : Option Nat) : Bool :=
  match regularisedOn with
  | some d => decide ((invoiceAdvanceDeadlines C received).1 < d)
  | none => true

/-- Source: Portaria 72-D/2019 [decreto] art. 16 n.ºs 10–12 (vigor 2025-06-18). Deadline (day number) for the
last payment request: 90 days after conclusion (or an IFAP extension, n.º 11), and, in the PDR 2020 closure year,
no later than three months before the closure date (n.º 12). -/
def lastRequestDeadline (conclusion : Date) (extension : Option Nat) (closure : Option Date) : Nat :=
  let base := match extension with
    | some e => e
    | none => conclusion.toDays + 90
  match closure with
  | some c => min base (Date.toDays (addMonthsBack c 3))
  | none => base
where
  /-- three months before `c` (corresponding day, clipped to month end) -/
  addMonthsBack (c : Date) (k : Nat) : Date :=
    let m0 := c.y * 12 + (c.m - 1) - k
    let y := m0 / 12
    let m := m0 % 12 + 1
    ⟨y, m, min c.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 72-D/2019 [decreto] art. 16 n.º 10 (vigor 2025-06-18). A late last request is refused. -/
def lastRequestRefused (conclusion : Date) (extension : Option Nat) (closure : Option Date) (submitted : Nat) :
    Bool :=
  decide (lastRequestDeadline conclusion extension closure < submitted)

/-- In the closure year the n.º 12 cut-off can override even an IFAP extension under n.º 11. -/
theorem closure_overrides_extension :
    lastRequestDeadline ⟨2025, 10, 1⟩ (some (Date.toDays ⟨2026, 3, 1⟩)) (some ⟨2026, 3, 31⟩)
      = Date.toDays ⟨2025, 12, 31⟩ := by decide

/-! ## Art. 9 — obligations of beneficiaries -/

/-- Source: Portaria 72-D/2019 [decreto] art. 9 n.º 1 g), h) (vigor 1900-01-01). Holding period for activity,
equipment and premises: 5 years, or 3 years for SME investments, from the final payment. -/
def holdingYears (sme : Bool) : Nat := if sme then 3 else 5

/-- Source: Portaria 72-D/2019 [decreto] art. 9 n.º 1 g), h) (vigor 1900-01-01). End date of the holding
period (no letting or sale without prior authorisation of the managing authority until then). -/
def holdingEnd (finalPayment : Date) (sme : Bool) : Date := addMonths finalPayment (12 * holdingYears sme)

/-- Source: Portaria 72-D/2019 [decreto] art. 9 n.º 1 h) (vigor 1900-01-01). A letting or sale breaches h)
when made before the end of the holding period without prior authorisation. -/
def disposalBreach (finalPayment disposal : Date) (sme authorised : Bool) : Bool :=
  decide (disposal < holdingEnd finalPayment sme) && !authorised

/-- Source: Portaria 72-D/2019 [decreto] art. 9 n.º 1 k) (vigor 1900-01-01). Document retention: 3 years from
closure (or Commission acceptance of the closure declaration), or a longer national / State-aid period. -/
def retentionYears (otherYears : Nat) : Nat := max 3 otherYears

/-- Source: Portaria 72-D/2019 [decreto] art. 9 n.º 1 p) and n.º 2 (vigor 1900-01-01). Physical start must be
proven within the set deadline by a payment request that is not an advance; the manager may extend. -/
def startProven (deadline : Nat) (extended : Option Nat) (firstNonAdvanceRequest : Option Nat) : Bool :=
  match firstNonAdvanceRequest with
  | some d => decide (d ≤ extended.getD deadline)
  | none => false

/-- Source: Portaria 72-D/2019 [decreto] art. 9 n.º 1 e) (vigor 1900-01-01). Tax and social-security status
must be regular at each payment request. -/
def paymentRequestStatusOk (taxRegular ssRegular : Bool) : Bool := taxRegular && ssRegular

/-! ## Art. 13 — analysis and decision -/

/-- Source: Portaria 72-D/2019 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Opinion within 45 working days
of the application deadline. -/
def opinionDeadline (C : Cal) (appDeadline : Nat) : Nat := addC C.biz appDeadline 45

/-- Source: Portaria 72-D/2019 [decreto] art. 13 n.º 6 (vigor 1900-01-01). Decision within 60 working days of
the application deadline. -/
def decisionDeadline (C : Cal) (appDeadline : Nat) : Nat := addC C.biz appDeadline 60

/-- Source: Portaria 72-D/2019 [decreto] art. 13 n.º 6 (vigor 1900-01-01). Communication to candidates within
5 working days of the decision. -/
def noticeDeadline (C : Cal) (decisionDay : Nat) : Nat := addC C.biz decisionDay 5

/-- Source: Portaria 72-D/2019 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Failure to deliver requested
documents, or no reply, is a ground for not approving the application. -/
def refusalGround (requested delivered : Bool) : Bool := requested && !delivered

theorem opinion_before_decision (C : Cal) (s : Nat) : opinionDeadline C s < decisionDeadline C s :=
  addC_strict C.biz s (by decide)

/-- With a timely decision, the notice comes at the latest 65 working days after the application deadline. -/
theorem notice_latest (C : Cal) (s d : Nat) (hd : d ≤ decisionDeadline C s) :
    noticeDeadline C d ≤ addC C.biz s 65 := by
  unfold noticeDeadline decisionDeadline at *
  rw [show 65 = 60 + 5 from rfl, addC_add]
  exact addC_mono_s C.biz hd 5

/-! ## Art. 14 — acceptance -/

/-- Source: Portaria 72-D/2019 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The approval lapses if the
acceptance is not submitted within 30 working days, unless there is a justified reason not imputable to the
beneficiary and accepted by the managing authority. -/
def approvalLapses (C : Cal) (start : Nat) (submitted : Option Nat)
    (justified notImputable accepted : Bool) : Bool :=
  let late := match submitted with
    | some d => decide (addC C.biz start 30 < d)
    | none => true
  late && !(justified && notImputable && accepted)

/-! ## Art. 15 — execution -/

/-- Source: Portaria 72-D/2019 [decreto] art. 15 n.ºs 1–2 (vigor 1900-01-01). Deadlines to start (6 months)
and to conclude (24 months) physical execution from the acceptance, unless extended by the manager. -/
def executionDeadlines (acceptance : Date) (startExt endExt : Option Date) : Date × Date :=
  (startExt.getD (addMonths acceptance 6), endExt.getD (addMonths acceptance 24))

/-! ## Art. 20 — reductions and exclusions -/

/-- Consequence of a breach under art. 20. -/
inductive Sanction | none | reduce25 | revoke | exclusionAndFullRepayment | fullRepayment
  deriving DecidableEq, Repr

/-- Source: Portaria 72-D/2019 [decreto] art. 20 n.ºs 3, 4, 5, 7 (vigor 1900-01-01). Most severe consequence:
false information or omission on selection criteria → exclusion / annulment and full repayment (n.º 4, mandatory);
eligibility breach → full repayment if the authority so decides (n.º 3); start not proven → revocation if so
decided (n.º 7); a mandatory selection criterion unmet at the last request → 25 % reduction (n.º 5, mandatory). -/
def sanction (falseInfo eligibilityBreach repayDecided startNotProven revokeDecided selectionUnmet : Bool) :
    Sanction :=
  if falseInfo then .exclusionAndFullRepayment
  else if eligibilityBreach && repayDecided then .fullRepayment
  else if startNotProven && revokeDecided then .revoke
  else if selectionUnmet then .reduce25
  else .none

/-- Source: Portaria 72-D/2019 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Payments after the 25 % reduction
(cents, exact in 10⁻⁵ cent). -/
def reducedPaymentScaled (payment : Cents) : Int := scaled payment 75000

end Law.Acts.Portaria_72_D_2019.P007
