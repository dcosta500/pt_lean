import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 198/2025 (support for investment in wine-sector equipment, IVV / IFAP), part 7

## Articles formalized
[decreto] 7 (b: three-year ban on leasing/alienating co-financed equipment without IVV authorisation; e: compliance
with investment-execution legal obligations, as an input), 8 (non-refundable grant; EU support ceilings 75 / 50 / 40 %
by region type), 10 (aviso content: submission period of at least 30 days; optional min/max investment bounds;
extensions only lengthen a period), 12 (non-delivery of requested documents as a ground for non-approval; prior
hearing before a (partial) refusal; communication within 5 working days of the decision), 14 (acceptance within 30
working days of the notification, lapse unless justified motive accepted by IVV), 16 (alternative execution
conditions a) and b), with default dates 31 July / 15 August and the 80 % advance with an equal guarantee), 17
(payment after verified execution or against the art. 16 b) guarantee; guarantee release within 45 days of the site
visit), 18 (opinion within 45 working days of submission; non-delivery ground), 21 n.º 2 (proportional recovery over
the three-year period after the final payment).
Triaged: none.

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`, 1 % = 1000); percentages of money floored to the cent.
* Day numbers are `Law.Date.toDays` values. Working-day periods (12 n.º 4, 14 n.º 2, 18 n.º 1) use
  `Law.Prazos.addC C.biz` over an arbitrary calendar `C` (start day excluded, last day included).
* "Três anos" (7 b), 21 n.º 2) is 36 months via `Law.Prazos.addMonths`; the window is [start, start + 3 years).
* 17 n.º 2 b) "45 dias" is read as calendar days (art. 18 n.º 1 says "dias úteis" where it means working days).
* 16: when the aviso fixes a date it replaces the default (31 July in a), 15 August in b)); the 31 July of the year
  after the advance request in b) has no aviso override. 16 b) "de montante igual a 80 %" is an exact amount;
  the guarantee must be "de igual montante" (modelled as at least that amount).
* Judgement calls ("quando se justifique", "circunstâncias o justifiquem", "motivo justificado não imputável",
  IVV authorisation, region type, legal obligations met) are `Bool`/enum inputs.

## Notes (not findings)
* 21 n.º 2 calls 7 b) an «obrigação de manutenção e afetação dos investimentos», but 7 b) is worded as a ban on
  leasing or alienating; the recovery rule is applied to breaches of 7 b) as worded. 7 b) counts from the
  «liquidação do último pagamento», 21 n.º 2 from the «pagamento final»: read as the same date.
* Extension of the payment-request period: 10 n.º 4 gives it to IVV after consulting IFAP, 17 n.º 3 to IFAP after
  consulting IVV. Two concurrent competences, no computable conflict (`extensions_only_lengthen` holds for both).
* 7 a), c), d) and 21 n.º 3 are revoked in the DB text.

## Findings
None.

## Left out
The unit-cost tables (published in the avisos, 8 n.º 2), priority criteria and scoring (aviso), Reg. (UE) 2021/2116
title IV regime (21 n.º 1), DL 12/2023 procedures cited in 12 n.º 2 and 14, site-visit criteria (18 n.º 5).
-/

namespace Law.Acts.Portaria_198_2025.P007

open Law Law.Prazos

/-! ## Art. 7 b) — three-year ban on leasing / alienation -/

/-- End (exclusive) of a three-year period starting on `start` (36 months, CC 279 c) style). -/
def threeYearsAfter (start : Date) : Date := addMonths start 36

/-- Source: Portaria 198/2025 [decreto] art. 7 b) (vigor 2026-08-26). Leasing or alienating co-financed equipment
or installations on day `act` breaches 7 b) iff it falls within three years of the liquidation of the last payment
and the IVV gave no prior authorisation. -/
def breachesNoAlienation (lastPayment act : Date) (priorIVVAuthorisation : Bool) : Bool :=
  decide (lastPayment.toDays ≤ act.toDays) && decide (act.toDays < (threeYearsAfter lastPayment).toDays)
    && !priorIVVAuthorisation

/-- Source: Portaria 198/2025 [decreto] art. 7 b), e) (vigor 2026-08-26). Compliance with the surviving obligations
of art. 7: no breach of b), and the legal obligations on executing the investments (e) met (input). -/
def compliesArt7 (lastPayment : Date) (alienations : List Date) (priorIVVAuthorisation legalObligationsMet : Bool) :
    Bool :=
  alienations.all (fun a => !breachesNoAlienation lastPayment a priorIVVAuthorisation) && legalObligationsMet

/-- With prior IVV authorisation no leasing or alienation ever breaches 7 b). -/
theorem authorised_never_breaches (p a : Date) : breachesNoAlienation p a true = false := by
  simp [breachesNoAlienation]

/-! ## Art. 8 — form and level of support -/

/-- Region types of art. 8 n.º 3. -/
inductive Region | ultraperipheral | lessDeveloped | other
  deriving DecidableEq, Repr

/-- Source: Portaria 198/2025 [decreto] art. 8 n.º 3 a)-c) (vigor 1900-01-01). Maximum EU support rate (milli-%):
75 % outermost regions, 50 % less developed, 40 % other regions. -/
def euCeilingRate : Region → Rate
  | .ultraperipheral => 75000
  | .lessDeveloped => 50000
  | .other => 40000

/-- Source: Portaria 198/2025 [decreto] art. 8 n.º 1, n.º 3 (vigor 1900-01-01). The support is a non-refundable
grant (unit-cost tables); an EU support amount is admissible iff it does not exceed the region ceiling of the
eligible investment cost. -/
def euSupportAdmissible (r : Region) (eligibleCost euSupport : Cents) : Bool :=
  decide (0 ≤ euSupport) && decide (euSupport * 100000 ≤ eligibleCost * euCeilingRate r)

/-- Maximum EU support (cents, floored) for an eligible cost. -/
def euMaxSupport (r : Region) (eligibleCost : Cents) : Cents := eligibleCost * euCeilingRate r / 100000

theorem euMaxSupport_admissible (r : Region) (c : Cents) (hc : 0 ≤ c) :
    euSupportAdmissible r c (euMaxSupport r c) = true := by
  have hr : (0 : Int) ≤ euCeilingRate r := by cases r <;> decide
  simp only [euSupportAdmissible, euMaxSupport, Bool.and_eq_true, decide_eq_true_eq]
  exact ⟨Int.ediv_nonneg (Int.mul_nonneg hc hr) (by decide), Int.ediv_mul_le _ (by decide)⟩

/-- Ceilings are ordered: outermost > less developed > other; none reaches 100 %. -/
theorem euCeiling_order :
    euCeilingRate .other < euCeilingRate .lessDeveloped ∧
    euCeilingRate .lessDeveloped < euCeilingRate .ultraperipheral ∧
    euCeilingRate .ultraperipheral < 100000 := by decide

/-! ## Art. 10 — avisos -/

/-- The parts of an aviso that art. 10 constrains. Periods as day numbers. -/
structure Aviso where
  submissionOpen : Nat
  submissionClose : Nat
  minInvestment : Option Cents
  maxInvestment : Option Cents

/-- Source: Portaria 198/2025 [decreto] art. 10 n.º 1 b) (vigor 1900-01-01). The submission period fixed in the aviso
may not be shorter than 30 days. -/
def avisoPeriodValid (a : Aviso) : Bool := decide (a.submissionOpen + 30 ≤ a.submissionClose)

/-- Source: Portaria 198/2025 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Optional minimum / maximum eligible
investment per application fixed in the aviso. -/
def withinAvisoBounds (a : Aviso) (investment : Cents) : Bool :=
  (match a.minInvestment with | some m => decide (m ≤ investment) | none => true) &&
  (match a.maxInvestment with | some m => decide (investment ≤ m) | none => true)

/-- Source: Portaria 198/2025 [decreto] art. 10 n.º 3, n.º 4 (vigor 1900-01-01); art. 17 n.º 3 (vigor 1900-01-01).
An extension ("prorrogar") of the submission period (IVV) or of the payment-request period (IVV after consulting
IFAP, 10 n.º 4; IFAP after consulting IVV, 17 n.º 3) is valid iff circumstances justify it, the required
consultation took place, and the new end is not earlier than the old one. -/
def extensionValid (circumstancesJustify consultationDone : Bool) (oldEnd newEnd : Nat) : Bool :=
  circumstancesJustify && consultationDone && decide (oldEnd ≤ newEnd)

theorem extensions_only_lengthen (j c : Bool) (o n : Nat) (h : extensionValid j c o n = true) : o ≤ n := by
  simp [extensionValid] at h; exact h.2

/-- An extended submission period of a valid aviso is still valid. -/
theorem extension_keeps_valid (a : Aviso) (n : Nat) (j c : Bool) (ha : avisoPeriodValid a = true)
    (he : extensionValid j c a.submissionClose n = true) :
    avisoPeriodValid { a with submissionClose := n } = true := by
  have := extensions_only_lengthen j c _ _ he
  simp [avisoPeriodValid] at *; omega

/-! ## Art. 12 — analysis and decision of applications -/

/-- Source: Portaria 198/2025 [decreto] art. 12 n.º 1, n.º 2 (vigor 1900-01-01). An application may be approved only if
the eligibility criteria are met and, where complementary documents were requested, they were delivered. -/
def applicationApprovable (eligible docsRequested docsDelivered : Bool) : Bool :=
  eligible && (!docsRequested || docsDelivered)

/-- Source: Portaria 198/2025 [decreto] art. 12 n.º 3 (vigor 1900-01-01). A final decision of total or partial refusal
requires the prior hearing of the applicant. -/
def finalDecisionRegular (refusalTotalOrPartial hearingHeld : Bool) : Bool :=
  !refusalTotalOrPartial || hearingHeld

/-- Source: Portaria 198/2025 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Last day to communicate the decision: five
working days counted from the decision date. -/
def decisionCommunicationDeadline (C : Cal) (decisionDay : Nat) : Nat := addC C.biz decisionDay 5

def decisionCommunicatedInTime (C : Cal) (decisionDay commDay : Nat) : Bool :=
  decide (commDay ≤ decisionCommunicationDeadline C decisionDay)

/-! ## Art. 14 — term of acceptance -/

/-- Source: Portaria 198/2025 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Last day to submit the term of acceptance:
30 working days from the notification of its availability. -/
def acceptanceDeadline (C : Cal) (notificationDay : Nat) : Nat := addC C.biz notificationDay 30

/-- Source: Portaria 198/2025 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The approval decision lapses if the term is
not submitted in time, unless a justified motive not attributable to the beneficiary is accepted by IVV. -/
def approvalLapses (C : Cal) (notificationDay : Nat) (submission : Option Nat) (justifiedMotiveAccepted : Bool) :
    Bool :=
  !justifiedMotiveAccepted &&
    (match submission with
     | some d => decide (acceptanceDeadline C notificationDay < d)
     | none => true)

/-- Under any calendar, the acceptance period is at least 30 calendar days. -/
theorem acceptance_at_least_30 (C : Cal) (n : Nat) : n + 30 ≤ acceptanceDeadline C n := addC_ge _ _ _

/-- Submission on or before the deadline never lapses. -/
theorem timely_never_lapses (C : Cal) (n d : Nat) (j : Bool) (h : d ≤ acceptanceDeadline C n) :
    approvalLapses C n (some d) j = false := by
  simp [approvalLapses]; intro; omega

/-! ## Art. 16 — execution of investments -/

/-- Source: Portaria 198/2025 [decreto] art. 16 a) (vigor 1900-01-01). Execution deadline: the aviso date when given,
else 31 July of the approval year. -/
def deadlineA (avisoDate : Option Date) (approvalYear : Nat) : Date := avisoDate.getD ⟨approvalYear, 7, 31⟩

/-- Source: Portaria 198/2025 [decreto] art. 16 b) (vigor 1900-01-01). Deadline for the advance request: the aviso date
when given, else 15 August of the approval year. -/
def advanceRequestDeadline (avisoDate : Option Date) (approvalYear : Nat) : Date :=
  avisoDate.getD ⟨approvalYear, 8, 15⟩

/-- Source: Portaria 198/2025 [decreto] art. 16 b) (vigor 1900-01-01). Execution and final payment request deadline in
the advance route: 31 July of the year after the advance request. -/
def deadlineB (advanceRequest : Date) : Date := ⟨advanceRequest.y + 1, 7, 31⟩

/-- Source: Portaria 198/2025 [decreto] art. 16 b) (vigor 1900-01-01). Advance amount: exactly 80 % of the approved aid
(floored to the cent). -/
def advanceAmount (approvedAid : Cents) : Cents := approvedAid * 80 / 100

/-- Facts of an investment relevant to art. 16. -/
structure Execution where
  approvalYear : Nat
  avisoExecutionDate : Option Date
  avisoAdvanceDate : Option Date
  approvedAid : Cents
  /-- day the investment was fully executed, if it was -/
  completed : Option Date
  executionStarted : Option Date
  /-- advance request: date and amount -/
  advance : Option (Date × Cents)
  guarantee : Cents
  finalPaymentRequest : Option Date

/-- Source: Portaria 198/2025 [decreto] art. 16 a) (vigor 1900-01-01). Condition a): fully executed by the deadline. -/
def conditionA (e : Execution) : Bool :=
  match e.completed with
  | some c => decide (c ≤ deadlineA e.avisoExecutionDate e.approvalYear)
  | none => false

/-- Source: Portaria 198/2025 [decreto] art. 16 b) (vigor 1900-01-01). Condition b): after execution started, an
advance of exactly 80 % of the aid requested by the deadline, against a guarantee to IFAP of the same amount, with full
execution and the final payment request by 31 July of the following year. -/
def conditionB (e : Execution) : Bool :=
  match e.executionStarted, e.advance, e.completed, e.finalPaymentRequest with
  | some s, some (r, amt), some c, some f =>
      decide (s ≤ r) && decide (r ≤ advanceRequestDeadline e.avisoAdvanceDate e.approvalYear)
      && decide (amt = advanceAmount e.approvedAid) && decide (amt ≤ e.guarantee)
      && decide (c ≤ deadlineB r) && decide (f ≤ deadlineB r)
  | _, _, _, _ => false

/-- Source: Portaria 198/2025 [decreto] art. 16 (vigor 1900-01-01). The investment must meet one of the conditions. -/
def executionCompliant (e : Execution) : Bool := conditionA e || conditionB e

/-- With default dates, the advance route b) gives exactly one more year of execution than route a). -/
theorem default_B_one_year_later (y : Nat) (r : Date) (hy : r.y = y) :
    deadlineB r = ⟨(deadlineA none y).y + 1, 7, 31⟩ := by
  simp [deadlineB, deadlineA, hy]

/-! ## Art. 17 — payment requests -/

/-- Source: Portaria 198/2025 [decreto] art. 17 n.º 2 a), b) (vigor 1900-01-01). After the payment request, the aid is
paid either once execution is verified, or after execution started against the art. 16 b) guarantee. -/
def paymentAllowed (requestSubmitted executionVerified executionStarted guaranteeProvided : Bool) : Bool :=
  requestSubmitted && (executionVerified || (executionStarted && guaranteeProvided))

/-- Source: Portaria 198/2025 [decreto] art. 17 n.º 2 b) (vigor 1900-01-01). The guarantee is released within 45 days
of the site visit, provided the investment is found fully executed; `none` means no release obligation. -/
def guaranteeReleaseDeadline (visitDay : Nat) (fullyExecuted : Bool) : Option Nat :=
  if fullyExecuted then some (visitDay + 45) else none

/-! ## Art. 18 — analysis of payment requests -/

/-- Source: Portaria 198/2025 [decreto] art. 18 n.º 1 (vigor 1900-01-01). IFAP (or delegate) issues its opinion within
45 working days of the submission of the payment request. -/
def opinionDeadline (C : Cal) (submissionDay : Nat) : Nat := addC C.biz submissionDay 45

/-- Source: Portaria 198/2025 [decreto] art. 18 n.º 2 (vigor 1900-01-01). A payment request may be approved only if
any requested complementary elements were delivered. -/
def paymentRequestApprovable (otherwiseOk elementsRequested elementsDelivered : Bool) : Bool :=
  otherwiseOk && (!elementsRequested || elementsDelivered)

/-! ## Art. 21 n.º 2 — proportional recovery -/

/-- Source: Portaria 198/2025 [decreto] art. 21 n.º 2 (vigor 2026-08-26). Breach of the art. 7 b) obligation on day
`breach` leads to recovery of the aid in proportion to the part of the three-year period after the final payment in
which the obligation was not met (by days, floored to the cent); a breach outside the period recovers nothing. -/
def recovery (aid : Cents) (finalPayment breach : Date) : Cents :=
  let s := finalPayment.toDays
  let e := (threeYearsAfter finalPayment).toDays
  let b := breach.toDays
  if s ≤ b ∧ b < e then aid * ((e - b : Nat) : Int) / ((e - s : Nat) : Int) else 0

/-- The recovery never exceeds the aid. -/
theorem recovery_le_aid (aid : Cents) (p b : Date) (ha : 0 ≤ aid) : recovery aid p b ≤ aid := by
  unfold recovery Cents at *
  simp only
  split
  · rename_i h
    apply Int.ediv_le_of_le_mul (by omega)
    have : ((threeYearsAfter p).toDays - b.toDays : Nat) ≤ ((threeYearsAfter p).toDays - p.toDays : Nat) := by
      omega
    have h2 : (((threeYearsAfter p).toDays - b.toDays : Nat) : Int)
        ≤ (((threeYearsAfter p).toDays - p.toDays : Nat) : Int) := by exact_mod_cast this
    exact Int.mul_le_mul_of_nonneg_left h2 ha
  · exact ha

/-- A breach on the day of the final payment recovers the whole aid. -/
theorem recovery_full_at_start (aid : Cents) (p : Date) (h : p.toDays < (threeYearsAfter p).toDays) :
    recovery aid p p = aid := by
  unfold recovery
  simp only [Nat.le_refl, h, and_self, if_true]
  have : (((threeYearsAfter p).toDays - p.toDays : Nat) : Int) ≠ 0 := by omega
  exact Int.mul_ediv_cancel aid this

/-- A breach once the three years have run recovers nothing. -/
theorem recovery_zero_after (aid : Cents) (p b : Date) (h : (threeYearsAfter p).toDays ≤ b.toDays) :
    recovery aid p b = 0 := by
  unfold recovery; simp only; rw [if_neg (by omega)]

/-- Example: € 10 000 aid, final payment 2026-01-01, breach 2027-07-03 (halfway through the 1096-day period):
€ 5 000 recovered. -/
example : recovery 1000000 ⟨2026, 1, 1⟩ ⟨2027, 7, 3⟩ = 500000 := by decide

end Law.Acts.Portaria_198_2025.P007
