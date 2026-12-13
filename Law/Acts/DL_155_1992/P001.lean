import Law.Common

/-!
# DL 155/1992 (Regime da Administração Financeira do Estado): monthly elements, multi-year charges, payments, restitutions, reposições

## Articles formalized
Corpo: 18 (elements supplied monthly), 25 (multi-year charges), 31-A (tax and contribution status check before payments,
retention), 34 (charges of previous years), 34-A (rounding differences), 35 (restitutions), 38 (repayment in
instalments), 40 (prescription of reposição), 41 (issue of reposição slips), 42 (payment of slips), 50 (accounts documents).

## Modelling choices and readings
* Money is in cents (`Cents`); percentages are exact (compared by cross-multiplication) except the 25 % retention cap of
  art. 31-A, which is a whole number of cents rounded down (a "limite máximo" is never exceeded).
* A business-day calendar is a parameter (`isBD : Date → Bool`). Art. 18 n.º 1: the elements are on time if fewer than five
  business days of the month precede the day of delivery (so delivery on the fifth business day itself is on time, and
  delivery on a non-business day after it is late).
* Periods of years: the last day is the same calendar day n years later (29 February becomes 28 February in a
  non-leap year), inclusive; the claim is prescribed from the following day. "Causas gerais de interrupção ou suspensão"
  (arts. 34 n.º 4, 35 n.º 4, 40 n.º 2) are not enumerated: the caller supplies the effective starting date (after the last
  interruption) and the number of days of suspension. "Salvo se ... outro prazo mais curto" is an `Option Nat` of years.
* Day-count periods (arts. 41, 42) are nominal: the last day is the trigger plus n days, inclusive.
* Art. 35 n.º 5 and 6: the limit of the expenditure-authorisation regime is not in this act, so it is a parameter.
* Art. 38: the "ano económico" is read as the calendar year. N.º 2 is read literally: a monthly instalment below 5 % of
  the total is allowed when it does not exceed 30 % of the base salary (`instalmentOk`).
* Art. 50: "até 31 de Maio do ano seguinte" is read as 31 May of the year after the year of the accounts (the reference
  date of n.º 1 is 31 December of the accounts year). Whether n.º 2 and 3 (clear view, accuracy) are met is a judgment, so
  they are `Bool` inputs.
* Art. 31-A n.º 2 (consultation of the debtor's status, when authorised, replaces the certificates) changes only how the status is proved, not who must check or retain, so it is not encoded. Art. 34 n.º 5 and 6 (competence of the member of the Government; scope by art. 57), art. 35 n.º 7 (procedure by
  instructions of the DGO), art. 31-A n.º 4 (saving of Lei 110/2009 art. 198) are not encoded.

## Findings
None.

## Remarks that are not findings
* `instalment_gap`: read literally, art. 38 n.º 2 forbids instalments strictly between 30 % of the base salary and 5 % of
  the total when the first is smaller, while allowing both smaller and larger ones.
* `retention_cap`: art. 31-A n.º 3 and 5 never retain more than 25 % of the payment, however large the debts.
-/

namespace Law.Acts.DL_155_1992.P001

open Law

/-! ## Shared helpers -/

/-- Same calendar day `n` years later (29 February becomes 28 February in a non-leap year). -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, if t.m == 2 && t.d == 29 && !Date.isLeap (t.y + n) then 28 else t.d⟩

/-- A period of `n` years, shortened to `shorter` years when the law gives a shorter period ("salvo se ... outro prazo
mais curto"). -/
def years (n : Nat) (shorter : Option Nat) : Nat :=
  match shorter with
  | some k => min n k
  | none => n

/-- Last day of a prescription period of `n` years from `start`, extended by `suspendedDays` days of suspension. -/
def lastDay (start : Date) (n : Nat) (suspendedDays : Nat) : Date :=
  Date.addDays (addYears start n) suspendedDays

/-- The right or obligation is prescribed on `today` when the last day has passed. -/
def prescribedOn (start : Date) (n : Nat) (suspendedDays : Nat) (today : Date) : Bool :=
  decide (lastDay start n suspendedDays < today)

/-! ## Art. 18 -/

/-- Number of business days among days 1 .. `d` of month `m` of year `y`. -/
def businessDaysUpTo (isBD : Date → Bool) (y m d : Nat) : Nat :=
  ((List.range d).filter (fun i => isBD ⟨y, m, i + 1⟩)).length

/-- Source: DL 155/1992 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Elements are supplied "dentro dos primeiros cinco dias úteis de cada mês": fewer than five business days of the month precede the day of delivery. -/
def onTimeMonthly (isBD : Date → Bool) (delivery : Date) : Bool :=
  decide (businessDaysUpTo isBD delivery.y delivery.m (delivery.d - 1) < 5)

/-- The elements a) to f) of art. 18 n.º 1. -/
structure MonthlyElements where
  commitmentsBalance : Bool
  cashBalance : Bool
  budgetChanges : Bool
  plannedPayments : Bool
  releasedBalance : Bool
  /-- A regulatory act requires other supporting documents (alínea f). -/
  otherRequired : Bool
  otherSupplied : Bool

/-- Source: DL 155/1992 [corpo] art. 18 n.º 1 (vigor 1900-01-01). All of a) to e) are supplied, and f) when a regulatory diploma requires further documents. -/
def MonthlyElements.complete (e : MonthlyElements) : Bool :=
  e.commitmentsBalance && e.cashBalance && e.budgetChanges && e.plannedPayments && e.releasedBalance &&
    (!e.otherRequired || e.otherSupplied)

/-- Source: DL 155/1992 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Release of credits is possible only when the elements of n.º 1 were supplied (necessary condition; `otherConditions` stands for everything else needed). -/
def creditsReleasable (e : MonthlyElements) (otherConditions : Bool) : Bool :=
  e.complete && otherConditions

/-- Source: DL 155/1992 [corpo] art. 18 n.º 3 e 4 (vigor 1900-01-01). The next release request is returned when the payment documents of n.º 3 were not made available and the failure was not cured by the time of that request. -/
def releaseRequestReturned (paymentDocsAvailable curedBeforeNextRequest : Bool) : Bool :=
  !paymentDocsAvailable && !curedBeforeNextRequest

theorem release_needs_elements (e : MonthlyElements) (o : Bool)
    (h : creditsReleasable e o = true) : e.complete = true := by
  unfold creditsReleasable at h
  simp at h
  exact h.1

/-- Late delivery of the monthly elements never depends on the rest of the month: delivering on day 1 is always on time. -/
theorem first_day_on_time (isBD : Date → Bool) (y m : Nat) :
    onTimeMonthly isBD ⟨y, m, 1⟩ = true := by
  simp [onTimeMonthly, businessDaysUpTo]

/-! ## Art. 25 -/

/-- A charge distribution over economic years: the years in which the commitment has effect. -/
def spansSeveralYears (chargeYears : List Nat) : Bool :=
  match chargeYears with
  | [] => false
  | y :: ys => ys.any (fun z => z != y)

/-- Source: DL 155/1992 [corpo] art. 25 (vigor 1900-01-01). A charge with effect in more than one economic year must be preceded by a joint portaria of the Finance Minister and the competent minister, unless it results from execution of legally approved multi-year plans. -/
def multiYearChargeAllowed (chargeYears : List Nat) (portariaFinance portariaSectoral : Bool)
    (resultsFromApprovedPlan : Bool) : Bool :=
  !spansSeveralYears chargeYears || (portariaFinance && portariaSectoral) || resultsFromApprovedPlan

/-- A joint portaria needs both ministers: the Finance Minister alone is not enough. -/
theorem finance_alone_not_enough (ys : List Nat) (h : spansSeveralYears ys = true) :
    multiYearChargeAllowed ys true false false = false := by
  simp [multiYearChargeAllowed, h]

/-! ## Art. 31-A -/

/-- Source: DL 155/1992 [corpo] art. 31-A n.º 1 (vigor 2011-03-02). Before paying, the listed entities must check the tax and contribution status when the payment is part of a procedure requiring a certificate (a) and the certificate's validity has elapsed or the consultation authorisation has ended (b). -/
def mustCheckTaxStatus (entityInScope paymentInProcedureRequiringCertificate certificateExpiredOrAuthorisationEnded : Bool) : Bool :=
  entityInScope && paymentInProcedureRequiringCertificate && certificateExpiredOrAuthorisationEnded

/-- Source: DL 155/1992 [corpo] art. 31-A n.º 3 (vigor 2011-03-02). Cap of the retention: 25 % of the total payment, in whole cents rounded down. -/
def retentionCap (payment : Cents) : Cents := payment * 25 / 100

/-- Source: DL 155/1992 [corpo] art. 31-A n.º 3 (vigor 2011-03-02). When the creditor's status is not regular, the amount owed is retained up to 25 % of the total payment (deposited with the tax-enforcement body). -/
def retention (regular : Bool) (owed payment : Cents) : Cents :=
  if regular then 0 else min owed (retentionCap payment)

/-- Source: DL 155/1992 [corpo] art. 31-A n.º 5 (vigor 2011-03-02). Share of the retention going to the tax creditor when tax and contribution debts are both retained: proportional to the credits (rounded down). -/
def taxShare (taxDebt contribDebt payment : Cents) : Cents :=
  if taxDebt + contribDebt ≤ 0 then 0
  else retention false (taxDebt + contribDebt) payment * taxDebt / (taxDebt + contribDebt)

/-- Source: DL 155/1992 [corpo] art. 31-A n.º 5 (vigor 2011-03-02). Share of the retention going to the contribution creditor: the rest of the total retention. -/
def contribShare (taxDebt contribDebt payment : Cents) : Cents :=
  retention false (taxDebt + contribDebt) payment - taxShare taxDebt contribDebt payment

/-- Whatever the debts, the retention never exceeds 25 % of the payment (for a non-negative payment). -/
theorem retention_cap (regular : Bool) (owed payment : Int) (hp : 0 ≤ payment) :
    retention regular owed payment ≤ payment * 25 / 100 := by
  unfold retention retentionCap
  split
  · exact Int.ediv_nonneg (by omega) (by omega)
  · exact Int.min_le_right _ _

theorem retention_le_owed (owed payment : Int) :
    retention false owed payment ≤ owed := by
  unfold retention retentionCap
  exact Int.min_le_left _ _

/-- The two shares add up to the total retention, which stays within 25 % of the payment. -/
theorem shares_add_up (t c payment : Int) :
    taxShare t c payment + contribShare t c payment = retention false (t + c) payment := by
  unfold contribShare; exact (by intro a b; omega : ∀ a b : Int, a + (b - a) = b) _ _

/-! ## Art. 34 -/

/-- Source: DL 155/1992 [corpo] art. 34 n.º 1 (vigor 2022-08-13). Charges of previous years are paid from the budget in force when the payment is made: the budget year charged is the year of payment, not the year of the charge. -/
def budgetYearCharged (_chargeYear paymentYear : Nat) : Nat := paymentYear

/-- Source: DL 155/1992 [corpo] art. 34 n.º 2 (vigor 2022-08-13). Carried-over charges must be registered in the commitments assumed; once registered, payment needs no other formalities. -/
def carriedOverPayable (registeredInCommitments : Bool) : Bool := registeredInCommitments

/-- Source: DL 155/1992 [corpo] art. 34 n.º 3 e 4 (vigor 2022-08-13). Obligation to pay prescribes three years after the duty to pay arose (or a shorter legal period), extended by days of suspension; `start` is the date after the last interruption. -/
def paymentPrescribed (start : Date) (shorter : Option Nat) (suspendedDays : Nat) (today : Date) : Bool :=
  prescribedOn start (years 3 shorter) suspendedDays today

/-- A shorter legal period only brings the prescription forward: the number of years is never above three. -/
theorem years_le (n : Nat) (o : Option Nat) : years n o ≤ n := by
  unfold years; split <;> omega

/-! ## Art. 34-A -/

/-- Source: DL 155/1992 [corpo] art. 34-A (vigor 2019-06-29). A rounding difference may be corrected administratively when the variation is at most 0,02 % of the value of the whole expenditure process and at most 10 euro. -/
def roundingCorrectionAllowed (isRoundingDifference : Bool) (variation processValue : Cents) : Bool :=
  isRoundingDifference && decide (variation.natAbs * 100000 ≤ 20 * processValue.natAbs) && decide (variation.natAbs ≤ 1000)

/-- No rounding correction ever exceeds 10 euro, whatever the size of the process. -/
theorem correction_at_most_ten_euro (r : Bool) (v p : Cents) (h : roundingCorrectionAllowed r v p = true) :
    v.natAbs ≤ 1000 := by
  unfold roundingCorrectionAllowed at h
  simp at h
  exact h.2

/-- Up to a process of 50 000 euro the percentage is the binding limit; the 10 euro cap only bites above it. -/
theorem percentage_binds_below_50000 (v p : Cents) (hp : p.natAbs ≤ 5000000)
    (h : v.natAbs * 100000 ≤ 20 * p.natAbs) : v.natAbs ≤ 1000 := by
  omega

/-! ## Art. 35 -/

/-- Source: DL 155/1992 [corpo] art. 35 n.º 1 e 2 (vigor 2016-12-22). Amount to restitute: the sum wrongly received, plus the costs of the enforcement proceedings when it was collected coercively. -/
def restitution (wronglyReceived : Cents) (collectedCoercively : Bool) (enforcementCosts : Cents) : Cents :=
  if collectedCoercively then wronglyReceived + enforcementCosts else wronglyReceived

/-- Source: DL 155/1992 [corpo] art. 35 n.º 3 e 4 (vigor 2016-12-22). The right to restitution prescribes five years after the sums entered the State's coffers (or a shorter legal period), extended by days of suspension. -/
def restitutionPrescribed (entry : Date) (shorter : Option Nat) (suspendedDays : Nat) (today : Date) : Bool :=
  prescribedOn entry (years 5 shorter) suspendedDays today

/-- Who authorises processing and payment of a restitution. -/
inductive RestitutionAuthority
  /-- The entity competent under the public-expenditure regime. -/
  | competentUnderExpenditureRegime
  /-- The member of the Government responsible for finance. -/
  | financeMember
  deriving DecidableEq, Repr

/-- Source: DL 155/1992 [corpo] art. 35 n.º 5 e 6 (vigor 2016-12-22). Up to the limit (a parameter from the expenditure regime) the competent entity of that regime authorises; above it, the finance member of the Government. -/
def restitutionAuthority (amount limit : Cents) : RestitutionAuthority :=
  if amount ≤ limit then .competentUnderExpenditureRegime else .financeMember

/-! ## Art. 38 -/

/-- Who authorises the instalment plan. -/
inductive InstalmentAuthority
  /-- Head of the processing service or body (n.º 1). -/
  | serviceHead
  /-- Government member of tutelage, or head of the autonomous bodies (n.º 2). -/
  | ministerOrAutonomousHead
  deriving DecidableEq, Repr

/-- Source: DL 155/1992 [corpo] art. 38 n.º 1 (vigor 2016-12-22). The plan fits n.º 1 when the last instalment falls no later than the economic year after the one of the despacho (economic year read as calendar year). -/
def withinNextYear (despachoYear lastPaymentYear : Nat) : Bool :=
  decide (lastPaymentYear ≤ despachoYear + 1)

/-- Source: DL 155/1992 [corpo] art. 38 n.º 2 (vigor 2016-12-22). A monthly instalment is acceptable when it is at least 5 % of the total to repay, or (special case) does not exceed 30 % of the base salary. -/
def instalmentOk (instalment total baseSalary : Cents) : Bool :=
  decide (instalment * 100 ≥ total * 5) || decide (instalment * 100 ≤ baseSalary * 30)

/-- Source: DL 155/1992 [corpo] art. 38 n.º 1 a 3 (vigor 2016-12-22). Authority for the plan, or `none` when it cannot be authorised: needs a reasoned request and a despacho; not allowed when the debtor knew on receipt that the sum was undue; beyond the following year it needs the special authorisation of n.º 2 and the instalment rule. -/
def instalmentAuthority (reasonedRequest knewUndue : Bool) (despachoYear lastPaymentYear : Nat)
    (instalment total baseSalary : Cents) : Option InstalmentAuthority :=
  if !reasonedRequest || knewUndue then none
  else if withinNextYear despachoYear lastPaymentYear then some .serviceHead
  else if instalmentOk instalment total baseSalary then some .ministerOrAutonomousHead
  else none

/-- Source: DL 155/1992 [corpo] art. 38 n.º 4 (vigor 2016-12-22). No default interest on a repayment under an authorised plan while each instalment is paid within its deadline. -/
def defaultInterestExempt (planAuthorised paidWithinDeadline : Bool) : Bool :=
  planAuthorised && paidWithinDeadline

theorem knew_undue_blocks (r : Bool) (dy ly : Nat) (i t b : Cents) :
    instalmentAuthority r true dy ly i t b = none := by
  unfold instalmentAuthority; simp

/-- Literal reading of n.º 2: when 30 % of the base salary is below 5 % of the total, instalments strictly between the
two limits are refused while smaller and larger ones are accepted. -/
theorem instalment_gap (total baseSalary i : Int) (h : baseSalary * 30 < i * 100) (h2 : i * 100 < total * 5) :
    instalmentOk i total baseSalary = false := by
  unfold instalmentOk
  have h1 : ¬ (i * 100 ≥ total * 5) := by omega
  have h2 : ¬ (i * 100 ≤ baseSalary * 30) := by omega
  simp [h1, h2]

/-! ## Art. 40 -/

/-- Source: DL 155/1992 [corpo] art. 40 n.º 1 e 2 (vigor 2016-12-22). The duty to repay prescribes when five years have elapsed since receipt, extended by days of suspension. -/
def repaymentPrescribed (receipt : Date) (suspendedDays : Nat) (today : Date) : Bool :=
  prescribedOn receipt 5 suspendedDays today

/-- Source: DL 155/1992 [corpo] art. 40 n.º 3 (vigor 2016-12-22). The administrative act behind a repayment procedure can be annulled administratively within five years of its issue. -/
def annulmentOpen (issued today : Date) : Bool :=
  !decide (addYears issued 5 < today)

/-! ## Art. 41 and 42 -/

/-- Source: DL 155/1992 [corpo] art. 41 (vigor 1900-01-01). Last day to issue the reposição slip: 30 days after official knowledge of the obligation. -/
def slipIssueDeadline (officialKnowledge : Date) : Date := Date.addDays officialKnowledge 30

/-- Source: DL 155/1992 [corpo] art. 41 (vigor 1900-01-01). The slip is issued in time when issued no later than the deadline. -/
def slipIssuedInTime (officialKnowledge issued : Date) : Bool :=
  decide (issued ≤ slipIssueDeadline officialKnowledge)

/-- Source: DL 155/1992 [corpo] art. 42 n.º 1 (vigor 1993-08-14). Payment period of 30 days from the day the debtor was personally notified; without personal notification it does not start. -/
def paymentDeadline (personallyNotified : Bool) (notified : Date) : Option Date :=
  if personallyNotified then some (Date.addDays notified 30) else none

/-- Source: DL 155/1992 [corpo] art. 42 n.º 2 (vigor 1993-08-14). A request under arts. 38 or 39 made within the payment period suspends it until the decision is notified: the days left at the request resume on the day of notification of the decision. -/
def paymentDeadlineAfterRequest (notified request decision : Date) : Date :=
  if request ≤ Date.addDays notified 30 then
    Date.addDays decision ((Date.addDays notified 30).toDays - request.toDays)
  else Date.addDays notified 30

/-- Source: DL 155/1992 [corpo] art. 42 n.º 2 (vigor 1993-08-14). Number of days by which the prescription period of art. 40 is suspended: from the request (made within the payment period) to the notification of the decision. -/
def suspensionDays (notified request decision : Date) : Nat :=
  if request ≤ Date.addDays notified 30 then decision.toDays - request.toDays else 0

/-! ## Art. 50 -/

/-- The documents of art. 50 n.º 1 and the judgments of n.º 2 and 3. -/
structure AccountsDocuments where
  activityReport : Bool
  cashFlowAccount : Bool
  analyticBalanceSheet : Bool
  netResultsStatement : Bool
  annexes : Bool
  supervisoryOpinion : Bool
  /-- n.º 2: the report gives a clear view of the economic and financial situation. -/
  reportClear : Bool
  /-- n.º 3: the opinion covers the management and the report of n.º 1 a). -/
  opinionCoversManagementAndReport : Bool
  /-- n.º 3: the opinion assesses the accuracy of the accounts and observance of the rules. -/
  opinionAssessesAccountsAndRules : Bool

/-- Source: DL 155/1992 [corpo] art. 50 n.º 1 (vigor 1900-01-01). All six documents, with reference to 31 December of the accounts year, are prepared. -/
def AccountsDocuments.complete (d : AccountsDocuments) : Bool :=
  d.activityReport && d.cashFlowAccount && d.analyticBalanceSheet && d.netResultsStatement && d.annexes &&
    d.supervisoryOpinion

/-- Source: DL 155/1992 [corpo] art. 50 n.º 2 e 3 (vigor 1900-01-01). The content requirements on the activity report and the supervisory opinion are met. -/
def AccountsDocuments.contentOk (d : AccountsDocuments) : Bool :=
  d.reportClear && d.opinionCoversManagementAndReport && d.opinionAssessesAccountsAndRules

/-- Source: DL 155/1992 [corpo] art. 50 n.º 4 (vigor 1900-01-01). Last day to send the accounts to the Finance Ministry: 31 May of the year after the accounts year. -/
def accountsDeadline (accountsYear : Nat) : Date := ⟨accountsYear + 1, 5, 31⟩

/-- Source: DL 155/1992 [corpo] art. 50 n.º 1 e 4 (vigor 1900-01-01). The autonomous body complies when the documents are complete and meet n.º 2 and 3 and are sent by the deadline. -/
def accountsCompliant (d : AccountsDocuments) (accountsYear : Nat) (sent : Date) : Bool :=
  d.complete && d.contentOk && decide (sent ≤ accountsDeadline accountsYear)

end Law.Acts.DL_155_1992.P001
