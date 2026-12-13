import Law.Common

/-!
# DL 20-A/2023: payments, suspension, reduction/revocation and recovery of European funds support

## Articles formalized
Corpo: 28 (payments), 29 (suspension of payments), 33 (reduction or revocation of the financing), 34 (recovery).

## Modelling choices and readings
* Days are day numbers (`Nat`); a period of n days from a trigger ends on day trigger + n (trigger not counted, no
  transfer of an end falling on a closed day). Money is in cents (`Law.Cents`), rates in milli-percent (`Law.Rate`,
  10 % = 10000).
* Facts left to the administration or to judgment (a justification accepted, "garantia idónea", "motivos não imputáveis
  ao beneficiário", gravity of an irregularity) are `Bool` inputs. Values the text does not give (the legal interest
  rate, the RMMG, the amount fixed yearly by the budget execution decree-law) are parameters.
* Art. 28 n.º 8: the 30 days are suspended once by a request for clarifications; the suspension lasts from the request
  to the answer, so the deadline is receipt + 30 + suspended days. A second request does not suspend again
  (`payOrderDeadline` takes only one suspension length).
* Art. 28 n.º 12 and 13: a deadline fixed by the specific regulation or notice is valid if at most 90 days after
  completion, or longer when requested, justified and accepted; with no fixed deadline, 45 days apply.
* Art. 34 n.º 6: the "prestações iguais" are read as debt = number of instalments × instalment (in whole cents); the
  interest on the debt is not part of the plan here.
* Art. 29 n.º 4 refers to alíneas a) and f) of n.º 1 (outstanding tax/social security/fund debts, and change of bank
  account), as printed.
* Art. 33 n.º 2 and 4 say "designadamente": the lists are not exhaustive. We encode that a listed ground is present, and
  that a decision may be taken only with a reasoned decision and a hearing (n.º 1), not that nothing else may be a ground.

## Findings
None. The cross-references checked (28 n.º 11 to 28 n.º 18, 28 n.º 14 to the end of n.º 8, 29 n.º 3 to art. 16,
33 n.º 4 i) to 29 n.º 2, 29 n.º 5 to 34 n.º 19) are coherent.

## Left out
Art. 28 n.º 1 (list of payment kinds, captured by `PaymentKind`), n.º 6 (requests go through the Balcão dos Fundos),
n.º 15 (verifications by regulation), n.º 20 (who is paid in cooperation operations); art. 34 n.º 1 to 3 (notification and
order of compensation), n.º 10, 11 (tax execution and subsidiary liability), n.º 14 to 18 (guarantees, priority,
prescription, joint responsibility) and n.º 20 (use of recovered sums): procedure or references to other codes.
-/

namespace Law.Acts.DL_20_A_2023.P002

open Law

/-- Percentage in milli-percent: `amount * 100000 ≤ base * pct`. -/
def withinPct (amount base : Int) (pct : Int) : Prop := amount * 100000 ≤ base * pct

instance (a b : Int) (p : Int) : Decidable (withinPct a b p) := by unfold withinPct; infer_instance

/-! ## Article 28 -/

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 1 (vigor 2026-08-14). The three kinds of payment to beneficiaries. -/
inductive PaymentKind where
  | adiantamento | reembolso | saldoFinal
  deriving DecidableEq, Repr

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 2 (vigor 2026-08-14). The modalities of advance payment. -/
inductive AdvanceModality where
  | inicial | contraFatura | contraGarantia | outra
  deriving DecidableEq, Repr

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 2 a) and n.º 4 (vigor 2026-08-14). Initial advance: up to 10 % of the total
approved value, or up to the higher percentage fixed by the political coordination body (`higher = some pct`). -/
def initialAdvanceOk (approved advance : Int) (higher : Option Int) : Prop :=
  withinPct advance approved (match higher with | none => 10000 | some p => p)

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 3 and n.º 4 (vigor 2026-08-14). A modality may be used only if foreseen in the
specific regulation, the call notice or the paying body's administrative regulation (alíneas a) to c)), or, for other
modalities (alínea d)), if set by the political coordination body. -/
def modalityAllowed (m : AdvanceModality) (foreseen setByCoordination : Bool) : Bool :=
  match m with
  | .outra => setByCoordination
  | _ => foreseen

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 5 a) (vigor 2026-08-14). Cap on advances plus intermediate reimbursements:
not above the global maximum set by the managing authority, which is itself at most 95 % of the approved total. -/
def reimbursementCapOk (approved advances intermediate globalMax : Int) : Prop :=
  withinPct globalMax approved 95000 ∧ advances + intermediate ≤ globalMax

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 5 a) (vigor 2026-08-14). What is held back until the final balance request:
approved total minus what may already have been paid. -/
def retainedForBalance (approved globalMax : Int) : Int := approved - globalMax

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 7 (vigor 2026-08-14). Reimbursement and final balance depend on the managing
authority's acceptance of the expense (or, for simplified costs, of the level of execution of the payment indicator). -/
def reimbursementPayable (kind : PaymentKind) (expenseOrIndicatorAccepted : Bool) : Bool :=
  match kind with
  | .adiantamento => true
  | _ => expenseOrIndicatorAccepted

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 8 and n.º 14 (vigor 2026-08-14). Last day for the managing authority to issue
the payment order or give reasons for refusal (n.º 8: 30 days), or to decide the final balance (n.º 14: 45 days from
submission); a single request for clarifications suspends the period for `suspended` days. -/
def decisionDeadline (received : Nat) (days : Nat) (suspended : Nat) : Nat := received + days + suspended

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 8 (vigor 2026-08-14). Last day to issue the payment order or give reasons
for refusing a reimbursement: 30 days from receipt, plus the suspension. -/
def payOrderDeadline (received suspended : Nat) : Nat := decisionDeadline received 30 suspended

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 14 (vigor 2026-08-14). Last day to decide the final-balance request: 45 days
from submission, with the same one-time suspension of n.º 8. -/
def balanceDecisionDeadline (submitted suspended : Nat) : Nat := decisionDeadline submitted 45 suspended

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 8 (vigor 2026-08-14). The managing authority complies if, by the deadline,
it issued the order or communicated the reasons for non-approval (`responseDay` is the day it did either). -/
def payOrderTimely (received suspended responseDay : Nat) : Prop :=
  responseDay ≤ payOrderDeadline received suspended

instance (a b c : Nat) : Decidable (payOrderTimely a b c) := by unfold payOrderTimely; infer_instance

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 9 and n.º 10 (vigor 2026-08-14). If the reimbursement order could not be
issued in time for reasons not attributable to the beneficiary, the managing authority must issue an advance payment
request (n.º 9); that advance becomes a reimbursement by validating the expense within at most 60 days (n.º 10).
`mustIssueAdvance` is the n.º 9 duty. -/
def mustIssueAdvance (received suspended today : Nat) (notAttributableToBeneficiary : Bool) : Bool :=
  decide (payOrderDeadline received suspended < today) && notAttributableToBeneficiary

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 10 (vigor 2026-08-14). Conversion of the advance of n.º 9 into reimbursement:
validation of the expense in no more than 60 days (counted from the advance payment). -/
def conversionTimely (advancePaid validated : Nat) : Prop := validated ≤ advancePaid + 60

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 11 and n.º 18 (vigor 2026-08-14). For an advance against invoice, proof of full
payment of the expense must be given within 30 days of the advance payment. -/
def invoiceProofDeadline (advancePaid : Nat) : Nat := advancePaid + 30

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 11 and n.º 18 (vigor 2026-08-14). The advance is subject to recovery (and may
lead to reduction or revocation) when it was not fully used, shown by reimbursement requests, or, for an advance against
invoice, when the proofs were not given within the 30 days. `proofDay = none` means no proof was given. -/
def advanceRecoverable (modality : AdvanceModality) (advancePaid : Nat) (proofDay : Option Nat)
    (fullyJustifiedByReimbursements : Bool) : Bool :=
  !fullyJustifiedByReimbursements ||
    (match modality, proofDay with
     | .contraFatura, none => true
     | .contraFatura, some d => decide (invoiceProofDeadline advancePaid < d)
     | _, _ => false)

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 12 and n.º 13 (vigor 2026-08-14). Admissible deadline for the final-balance
request, in days from completion: with a deadline fixed by regulation or notice (`fixed = some n`) it must be at most 90, or
more only when requested by the beneficiary in a duly justified case accepted by the managing authority; with none fixed
the supplementary 45 days apply (then always admissible). -/
def balanceRequestPeriodAdmissible (fixed : Option Nat) (requestedJustifiedAccepted : Bool) : Bool :=
  match fixed with
  | none => true
  | some n => decide (n ≤ 90) || requestedJustifiedAccepted

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 12 and n.º 13 (vigor 2026-08-14). Effective period, in days from completion,
for the final-balance request. -/
def balanceRequestPeriod (fixed : Option Nat) : Nat := fixed.getD 45

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 16 (vigor 2026-08-14). Payments are made in full within six days of the payment
order; last day of payment. -/
def paymentDeadline (orderIssued : Nat) : Nat := orderIssued + 6

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 17 (vigor 2026-08-14). Payment depends on all four conditions: treasury
availability, regular contributory and tax situation, regular situation before the funds (and repayment plans met), and
no decision to suspend payments. -/
def paymentConditionsMet (treasury taxAndSocialRegular fundsRegular noSuspensionDecision : Bool) : Bool :=
  treasury && taxAndSocialRegular && fundsRegular && noSuspensionDecision

/-- Source: DL 20-A/2023 [corpo] art. 28 n.º 19 (vigor 2026-08-14). The beneficiary's credits revert to the paying body on
dissolution or extinction, or on insolvency once the process is closed after the final apportionment at the date the
conditions for payment are met. -/
def creditsRevert (dissolvedOrExtinct insolvent insolvencyClosedAfterFinalApportionment : Bool) : Bool :=
  dissolvedOrExtinct || (insolvent && insolvencyClosedAfterFinalApportionment)

/-- With no extra percentage, an initial advance is at most a tenth of the approved total. -/
theorem initialAdvance_tenth (approved adv : Int) (h : initialAdvanceOk approved adv none) :
    adv * 10 ≤ approved := by
  unfold initialAdvanceOk withinPct at h
  simp at h
  omega

/-- The reimbursement cap always leaves at least 5 % of the approved total for the final balance. -/
theorem retained_at_least_five_percent (approved globalMax : Int)
    (h : withinPct globalMax approved 95000) : (retainedForBalance approved globalMax) * 20 ≥ approved := by
  unfold withinPct at h
  unfold retainedForBalance
  omega

/-- An authority that does nothing is late exactly after the 30 days plus the suspension; a suspension moves the deadline
one day for one day. -/
theorem payOrder_suspension_shifts (r s : Nat) : payOrderDeadline r s = payOrderDeadline r 0 + s := by
  unfold payOrderDeadline decisionDeadline; omega

/-- Reimbursement paid on day 6 after the order is never before the order, and the whole chain from receipt to money is
bounded: 30 days + suspension + 6. -/
theorem money_by_deadline (r s resp : Nat) (h : payOrderTimely r s resp) :
    paymentDeadline resp ≤ r + 36 + s := by
  unfold payOrderTimely payOrderDeadline decisionDeadline at h
  unfold paymentDeadline; omega

/-- The balance request period is at most 90 days unless a longer one was requested, justified and accepted. -/
theorem balancePeriod_bounded (fixed : Option Nat) (h : balanceRequestPeriodAdmissible fixed false = true) :
    balanceRequestPeriod fixed ≤ 90 := by
  cases fixed with
  | none => simp [balanceRequestPeriod]
  | some n => simpa [balanceRequestPeriodAdmissible, balanceRequestPeriod] using h

/-- Missing the 30-day proof for an invoice advance makes it recoverable, even if reimbursements justify it
(the `fullyJustifiedByReimbursements` input is then true): the n.º 11 period is independent of n.º 18's first limb. -/
theorem late_invoice_proof_recoverable (paid d : Nat) (h : paid + 30 < d) :
    advanceRecoverable .contraFatura paid (some d) true = true := by
  simp [advanceRecoverable, invoiceProofDeadline, h]

/-! ## Article 29 -/

/-- Source: DL 20-A/2023 [corpo] art. 29 n.º 1 (vigor 2026-02-18). The grounds a) to j) on which payments may be suspended;
each field says the ground is present. Alínea j) is a judgment of the managing authority. -/
structure SuspensionGrounds where
  a_unregularizedDebt : Bool
  b_seriousDeficiencies : Bool
  c_missingElements : Bool
  d_locationChangeImpactful : Bool
  e_domicileChange : Bool
  f_bankAccountChange : Bool
  g_debtsToTrainees : Bool
  h_art16Situations : Bool
  i_investigations : Bool
  j_risk : Bool
  deriving DecidableEq, Repr

/-- Source: DL 20-A/2023 [corpo] art. 29 n.º 1 (vigor 2026-02-18). Payments may be suspended if at least one ground is
present (until the decision on the situation or its regularization by the beneficiary). -/
def mayRegisterSuspension (g : SuspensionGrounds) : Bool :=
  g.a_unregularizedDebt || g.b_seriousDeficiencies || g.c_missingElements || g.d_locationChangeImpactful ||
  g.e_domicileChange || g.f_bankAccountChange || g.g_debtsToTrainees || g.h_art16Situations ||
  g.i_investigations || g.j_risk

/-- Source: DL 20-A/2023 [corpo] art. 29 n.º 2 (vigor 2026-02-18). The grounds b) to e) and g) give the beneficiary a period
of at most 60 days from notification to regularize. -/
def regularizationGround (g : SuspensionGrounds) : Bool :=
  g.b_seriousDeficiencies || g.c_missingElements || g.d_locationChangeImpactful || g.e_domicileChange ||
  g.g_debtsToTrainees

/-- Source: DL 20-A/2023 [corpo] art. 29 n.º 2 (vigor 2026-02-18). Reduction or revocation may follow if, after the period
(at most 60 days from notification) granted for a ground of `regularizationGround`, the situation persists. -/
def mayReduceOrRevokeAfterRegularization (g : SuspensionGrounds) (notified today : Nat) (grantedDays : Nat)
    (persists : Bool) : Bool :=
  regularizationGround g && decide (grantedDays ≤ 60) && decide (notified + grantedDays < today) && persists

/-- Source: DL 20-A/2023 [corpo] art. 29 n.º 3 (vigor 2026-02-18). For grounds h) to j), suspension continues until an
adequate guarantee is given within at most 90 days (art. 16); with no guarantee after that, the financing is revoked.
Result: `true` when the financing is revoked on `today`. -/
def revokedForMissingGuarantee (g : SuspensionGrounds) (start today : Nat) (guaranteeGivenDay : Option Nat) : Bool :=
  (g.h_art16Situations || g.i_investigations || g.j_risk) &&
    (match guaranteeGivenDay with
     | none => decide (start + 90 < today)
     | some d => decide (start + 90 < d))

/-- Source: DL 20-A/2023 [corpo] art. 29 n.º 4 (vigor 2026-02-18). Credits of operations with payments suspended on grounds a)
or f) revert to the Agência, I. P. (or IFAP, I. P. for FEAMPA) if, one year after notification, the facts persist. A year is
taken as `yearEnd`, the date one year after the notification, supplied by the caller. -/
def suspendedCreditsRevert (g : SuspensionGrounds) (yearEnd today : Nat) (factsPersist : Bool) : Bool :=
  (g.a_unregularizedDebt || g.f_bankAccountChange) && decide (yearEnd < today) && factsPersist

/-- Source: DL 20-A/2023 [corpo] art. 29 n.º 5 (vigor 2026-02-18). When the suspension stems from an unregularized situation
with the European funds, it covers only the amount still unregularized at each moment. -/
def suspendedAmount (unregularizedNow : Int) : Int := unregularizedNow

/-- If no ground of n.º 1 is present, none of the grounds with a cure period of n.º 2 is present either. -/
theorem no_ground_no_suspension (g : SuspensionGrounds) (h : mayRegisterSuspension g = false) :
    regularizationGround g = false := by
  cases g <;> simp_all [mayRegisterSuspension, regularizationGround]

/-! ## Article 33 -/

/-- Source: DL 20-A/2023 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Reduction or revocation may be decided only on breach of
the beneficiary's duties or loss of a requirement (`groundExists`), by reasoned decision of the managing authority after
hearing the interested parties. -/
def mayReduceOrRevoke (groundExists reasonedDecision hearingHeld : Bool) : Bool :=
  groundExists && reasonedDecision && hearingHeld

/-- Source: DL 20-A/2023 [corpo] art. 33 n.º 2 d) (vigor 1900-01-01). Reduction for breach of information and publicity rules
is set by gravity, at most 3 % of the European funds' support to the operation. -/
def publicityReductionOk (reduction fundsSupport : Int) : Prop := withinPct reduction fundsSupport 3000

instance (a b : Int) : Decidable (publicityReductionOk a b) := by unfold publicityReductionOk; infer_instance

/-- Source: DL 20-A/2023 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Grounds for reduction listed in alíneas a) to e). -/
structure ReductionGrounds where
  a_unjustifiedExpense : Bool
  b_ineligibleOrExcessValues : Bool
  c_partialExecution : Bool
  d_publicityBreach : Bool
  e_regulationBreach : Bool
  deriving DecidableEq, Repr

/-- Source: DL 20-A/2023 [corpo] art. 33 n.º 2 and n.º 3 (vigor 1900-01-01). A listed reduction ground exists; in cooperation
operations it suffices that it occurs for any one of the beneficiaries (n.º 3). -/
def reductionGroundExists (gs : List ReductionGrounds) : Bool :=
  gs.any fun g => g.a_unjustifiedExpense || g.b_ineligibleOrExcessValues || g.c_partialExecution ||
    g.d_publicityBreach || g.e_regulationBreach

/-- Source: DL 20-A/2023 [corpo] art. 33 n.º 4 (vigor 1900-01-01). Grounds for revocation, alíneas a) to n). -/
structure RevocationGrounds where
  a_noReimbursementRequestsForAdvances : Bool
  b_nonExecutionOrObjectivesMissed : Bool
  c_changesWithoutAcceptance : Bool
  d_lateBalanceOrReimbursementForms : Bool
  d_lateJustificationAccepted : Bool
  e_interruptionDays : Nat
  e_interruptionAuthorized : Bool
  f_costsToSeveralBodies : Bool
  g_reductionCompromisesExecution : Bool
  h_deficienciesNotFixed : Bool
  i_traineeDebtsNotSettled : Bool
  j_refusalOfControl : Bool
  k_guaranteeMissing : Bool
  l_participantsInProductiveWork : Bool
  m_falseDeclarations : Bool
  n_noTechnicalAccountingFile : Bool
  deriving DecidableEq, Repr

/-- Source: DL 20-A/2023 [corpo] art. 33 n.º 4 (vigor 1900-01-01). A listed revocation ground is present. Alínea d) does
not count if the beneficiary's justification was accepted; alínea e) needs an unauthorized interruption of more than 90
days. -/
def revocationGroundExists (g : RevocationGrounds) : Bool :=
  g.a_noReimbursementRequestsForAdvances || g.b_nonExecutionOrObjectivesMissed || g.c_changesWithoutAcceptance ||
  (g.d_lateBalanceOrReimbursementForms && !g.d_lateJustificationAccepted) ||
  (decide (90 < g.e_interruptionDays) && !g.e_interruptionAuthorized) ||
  g.f_costsToSeveralBodies || g.g_reductionCompromisesExecution || g.h_deficienciesNotFixed ||
  g.i_traineeDebtsNotSettled || g.j_refusalOfControl || g.k_guaranteeMissing || g.l_participantsInProductiveWork ||
  g.m_falseDeclarations || g.n_noTechnicalAccountingFile

/-- Source: DL 20-A/2023 [corpo] art. 33 n.º 4 d) (vigor 1900-01-01). When the late filing is justified and accepted, the
eligible period for expenses remains the one defined as the deadline for the reimbursement or balance request. -/
def eligibleExpensePeriodEnd (requestDeadline actualFilingDay : Nat) (lateJustificationAccepted : Bool) : Nat :=
  if lateJustificationAccepted then requestDeadline else actualFilingDay

/-- An interruption of exactly 90 days is not a ground; 91 days is (when not authorized). -/
theorem interruption_threshold (g : RevocationGrounds)
    (h0 : g.a_noReimbursementRequestsForAdvances = false) (h1 : g.b_nonExecutionOrObjectivesMissed = false)
    (h2 : g.c_changesWithoutAcceptance = false) (h3 : g.d_lateBalanceOrReimbursementForms = false)
    (h5 : g.f_costsToSeveralBodies = false) (h6 : g.g_reductionCompromisesExecution = false)
    (h7 : g.h_deficienciesNotFixed = false) (h8 : g.i_traineeDebtsNotSettled = false)
    (h9 : g.j_refusalOfControl = false) (h10 : g.k_guaranteeMissing = false)
    (h11 : g.l_participantsInProductiveWork = false) (h12 : g.m_falseDeclarations = false)
    (h13 : g.n_noTechnicalAccountingFile = false) (hau : g.e_interruptionAuthorized = false) :
    (revocationGroundExists { g with e_interruptionDays := 90 } = false) ∧
    (revocationGroundExists { g with e_interruptionDays := 91 } = true) := by
  simp [revocationGroundExists, h0, h1, h2, h3, h5, h6, h7, h8, h9, h10, h11, h12, h13, hau]

/-- A reduction for publicity breach never exceeds 3 % of the support, hence never the whole support when the support is
positive. -/
theorem publicity_reduction_lt_support (red sup : Int) (hs : 0 < sup) (h : publicityReductionOk red sup) :
    red < sup := by
  unfold publicityReductionOk withinPct at h
  omega

/-- In a cooperation operation, a ground for one beneficiary is a ground for the whole operation (n.º 3). -/
theorem cooperation_any_beneficiary (g : ReductionGrounds) (rest : List ReductionGrounds)
    (h : g.a_unjustifiedExpense = true) : reductionGroundExists (g :: rest) = true := by
  simp [reductionGroundExists, h]

/-! ## Article 34 -/

/-- Source: DL 20-A/2023 [corpo] art. 34 n.º 4 (vigor 2026-02-18). Last day to repay without default interest: 30 days from
the notification by the Agência, I. P. (or IFAP, I. P.). -/
def repaymentDeadline (notified : Nat) : Nat := notified + 30

/-- Source: DL 20-A/2023 [corpo] art. 34 n.º 4 and n.º 5 (vigor 2026-02-18). Last day to repay, including an extension of at
most 45 days that the Agência or IFAP may authorize in duly justified situations (`extension = none` if not granted;
an extension above 45 days is not valid and is ignored). -/
def repaymentDeadlineExt (notified : Nat) (extension : Option Nat) : Nat :=
  match extension with
  | some e => if e ≤ 45 then notified + 30 + e else notified + 30
  | none => notified + 30

/-- Source: DL 20-A/2023 [corpo] art. 34 n.º 4 and n.º 5 (vigor 2026-02-18). Default interest at the rate in force for tax
debts to the State is due only for days after the (possibly extended) deadline. -/
def defaultInterestDays (notified : Nat) (extension : Option Nat) (paidOn : Nat) : Nat :=
  paidOn - repaymentDeadlineExt notified extension

/-- Source: DL 20-A/2023 [corpo] art. 34 n.º 6 (vigor 2026-02-18). Instalment plan: at most 36 equal monthly instalments, each
at least 200,00 EUR (20000 cents); the debt equals instalments times their value. -/
def instalmentPlanValid (debt : Int) (n : Nat) (instalment : Int) : Prop :=
  1 ≤ n ∧ n ≤ 36 ∧ 20000 ≤ instalment ∧ instalment * n = debt

instance (d : Int) (n : Nat) (i : Int) : Decidable (instalmentPlanValid d n i) := by
  unfold instalmentPlanValid; infer_instance

/-- Source: DL 20-A/2023 [corpo] art. 34 n.º 6 (vigor 2026-02-18). The plan must be requested and authorized while the n.º 4
period runs: last day to request. -/
def planRequestTimely (notified requestedOn : Nat) : Prop := requestedOn ≤ repaymentDeadline notified

/-- Source: DL 20-A/2023 [corpo] art. 34 n.º 6 and n.º 7 (vigor 2026-02-18). A guarantee (bank guarantee, deposit or
surety insurance) is required for the plan unless each monthly instalment is at most the RMMG in force when the plan is
approved (`rmmg`, a parameter). -/
def planNeedsGuarantee (instalment rmmg : Int) : Bool := decide (rmmg < instalment)

/-- Source: DL 20-A/2023 [corpo] art. 34 n.º 8 (vigor 2026-02-18). Missing one instalment makes all the remaining ones fall
due immediately: the amount due when the n-th instalment (counted from 1, `missed`) is missed. -/
def dueOnDefault (instalment : Int) (total missedIndex : Nat) : Int :=
  instalment * ((total - missedIndex + 1 : Nat) : Int)

/-- Source: DL 20-A/2023 [corpo] art. 34 n.º 9 (vigor 2026-02-18). A partial recovery is imputed first to the interest due and
only then to the capital (without prejudice to art. 785 n.º 2 of the Código Civil). Returns (interest paid, capital paid). -/
def imputePartialRecovery (recovered interestDue : Int) : Int × Cents :=
  if recovered ≤ interestDue then (recovered, 0) else (interestDue, recovered - interestDue)

/-- Source: DL 20-A/2023 [corpo] art. 34 n.º 12 (vigor 2026-02-18). No recovery by repayment is started when the debt is at or
below the amount fixed yearly by the budget-execution decree-law (`threshold`, a parameter). -/
def recoveryStarted (debt threshold : Int) : Bool := decide (threshold < debt)

/-- Source: DL 20-A/2023 [corpo] art. 34 n.º 13 (vigor 2026-02-18). The Agência or IFAP may waive recovery of sums at or below
100 EUR, measured per beneficiary and per operation. -/
def mayWaive (debtPerBeneficiaryOperation : Int) : Bool := decide (debtPerBeneficiaryOperation ≤ 10000)

/-- Source: DL 20-A/2023 [corpo] art. 34 n.º 19 (vigor 2026-02-18). Where the guarantee was waived (n.º 7), or debts of
earlier programming periods have no adequate guarantee, the approved plan must be reformulated when payments to the
beneficiary during it allow set-off of the debt, wholly or partly. -/
def planMustBeReformulated (guaranteeWaivedOrAbsent : Bool) (paymentsAllowSetOff : Bool) : Bool :=
  guaranteeWaivedOrAbsent && paymentsAllowSetOff

/-- An extension never gives more than 75 days in all (30 + 45) and never ends before the basic deadline. -/
theorem repaymentDeadlineExt_bounds (n : Nat) (e : Option Nat) :
    repaymentDeadline n ≤ repaymentDeadlineExt n e ∧ repaymentDeadlineExt n e ≤ n + 75 := by
  cases e with
  | none => simp [repaymentDeadline, repaymentDeadlineExt]
  | some k =>
    unfold repaymentDeadline repaymentDeadlineExt
    by_cases h : k ≤ 45 <;> simp [h] <;> omega

/-- Interest starts only after the extended deadline: paying on the last day owes nothing. -/
theorem no_interest_on_last_day (n : Nat) (e : Option Nat) :
    defaultInterestDays n e (repaymentDeadlineExt n e) = 0 := by
  simp [defaultInterestDays]

/-- A plan exists only for debts of at least 200 EUR, and never has more instalments than the debt allows at the minimum
instalment: n ≤ debt / 200 EUR. So a 36-instalment plan needs a debt of at least 7200 EUR. -/
theorem plan_instalments_bounded (debt : Int) (n : Nat) (i : Int) (h : instalmentPlanValid debt n i) :
    20000 ≤ debt ∧ (n : Int) * 20000 ≤ debt := by
  obtain ⟨h1, h2, h3, h4⟩ := h
  have : (n : Int) * 20000 ≤ (n : Int) * i := Int.mul_le_mul_of_nonneg_left h3 (by omega)
  have h5 : (n : Int) * i = debt := by rw [Int.mul_comm]; exact h4
  constructor <;> omega

/-- A 36-instalment plan needs a debt of at least 7 200 EUR. -/
theorem plan36_needs_7200 (debt : Int) (i : Int) (h : instalmentPlanValid debt 36 i) : 720000 ≤ debt := by
  have := (plan_instalments_bounded debt 36 i h).2
  simpa using this

/-- Because 200 EUR is below any plausible RMMG, the smallest permitted instalment never needs a guarantee when the RMMG
in force is at least 200 EUR; the guarantee matters only for larger instalments. -/
theorem minimal_instalment_no_guarantee (rmmg : Int) (h : 20000 ≤ rmmg) :
    planNeedsGuarantee 20000 rmmg = false := by
  simp [planNeedsGuarantee]; omega

/-- Imputation conserves the amount recovered and never pays capital while interest is outstanding. -/
theorem impute_conserves (r d : Int) :
    (imputePartialRecovery r d).1 + (imputePartialRecovery r d).2 = r ∧
    ((imputePartialRecovery r d).2 ≠ 0 → (imputePartialRecovery r d).1 = d) := by
  unfold imputePartialRecovery
  split <;> simp <;> omega

/-- Art. 34 n.º 12 and n.º 13 overlap: if the budget-execution threshold is at least 100 EUR, every debt the Agência may waive
under n.º 13 is already not recovered by repayment under n.º 12, so n.º 13 adds nothing for such debts. -/
theorem waiver_redundant_if_threshold_high (debt threshold : Int) (h : 10000 ≤ threshold)
    (hw : mayWaive debt = true) : recoveryStarted debt threshold = false := by
  simp [mayWaive, recoveryStarted] at *; omega

end Law.Acts.DL_20_A_2023.P002
