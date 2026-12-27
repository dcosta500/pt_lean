import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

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
* Prescription (arts. 34, 35 and 40 n.º 1): the period runs from date to date (`addMonths`, Código
  Civil art. 279 c)), and the claim is prescribed from the day after the last one. An end on a
  Sunday or a holiday passes to the next working day (CC arts. 279 e) and 296, `passaFim`), after
  the days of suspension are added. The other reading: a prescription is a duration, and its end
  does not pass. "Causas gerais de interrupção ou suspensão" (arts. 34 n.º 4, 35 n.º 4, 40 n.º 2)
  are not enumerated: the caller supplies the effective starting date (after the last interruption)
  and the number of days of suspension.
* The «outro prazo mais curto» of arts. 34 n.º 3 and 35 n.º 3 is an `Option Nat` of months. Art. 34
  n.º 3 says «salvo se não resultar da lei outro prazo mais curto», with a negation too many: the
  only sense is that of art. 35 n.º 3, «salvo se for legalmente aplicável outro prazo mais curto».
* Art. 40 n.º 3: five years from date to date, Saturdays, Sundays and holidays included; the end
  moves to the next day on which the service is open (CPA art. 87 d) and f)). The other reading does
  not move the end, because the period limits a power of the administration and is not one for an
  act before a service.
* Art. 41 sets a period for the services, within the procedure: 30 working days (`cpaEnd`, CPA art.
  87 b), c) and f)). The other reading takes them as continuous days, because the slips are an
  internal act of the service, outside a procedure with an interested party.
* Art. 42 sets the debtor's period to pay: 30 continuous days, and an end on a Sunday or a holiday
  moves (`ccEnd`, CC arts. 279 b) and e) and 296). A Saturday counts as a day the end can move to:
  notified on 1 April 2026, the 30th day is the holiday of 1 May and the end is Saturday 2 May; if
  "dia útil" excludes Saturdays (`ccEndR2`), it is Monday 4 May. The other reading takes it as a
  period of the procedure, in working days, as in art. 41. Under n.º 2 the days left are those of
  the 30, and only the new end moves.
* Art. 35 n.º 5 and 6: the limit of the expenditure-authorisation regime is not in this act, so it is a parameter.
* Art. 38: the "ano económico" is read as the calendar year. N.º 2: what must not exceed 30 % of
  the base salary is the minimum of 5 % of the total; when it does, the instalment may be any
  positive amount, because the article sets no other minimum (`instalmentOk`). In another reading
  the minimum is the lower of the two amounts, 5 % of the total and 30 % of the base salary. Read
  of the instalment itself, the proviso would accept any instalment up to 30 % of the salary, such
  as 1 € for a debt of 2 000 €, and refuse only those between that limit and the 5 %.
* Art. 50: "até 31 de Maio do ano seguinte" is read as 31 May of the year after the year of the
  accounts (the reference date of n.º 1 is 31 December of the accounts year). It is the last day
  to deliver documents to a service: on a day when it is closed, a Saturday included, the end
  passes to the next working day (`roll C.opn`, CPA art. 87 f)), as in DL 280/2007 art. 113-A.
  Whether n.º 2 and 3 (clear view, accuracy) are met is a judgment, so they are `Bool` inputs.

## Findings
None.

## Left out
* Art. 31-A n.º 2 (consultation of the debtor's status, when authorised, replaces the certificates):
  it changes only how the status is proved, not who must check or retain. Art. 31-A n.º 4 (saving of
  Lei 110/2009 art. 198).
* Art. 34 n.ºs 5 and 6 (competence of the member of the Government; scope by art. 57) and art. 35
  n.º 7 (procedure by instructions of the DGO).
-/

namespace Law.Acts.DL_155_1992.P001

open Law
open Law.Prazos (Cal addMonths ccEnd ccOpen cpaEnd passaFim pt roll)

/-! ## Shared helpers -/

/-- A period of `meses` months, or the shorter one in months when the law gives it («outro prazo
mais curto»). -/
def prazoMaisCurto (meses : Nat) (outro : Option Nat) : Nat :=
  match outro with
  | some k => min meses k
  | none => meses

/-- Last day of a prescription period of `meses` months from `start`, extended by `suspendedDays`
days of suspension, and then passed from a Sunday or holiday.

Source: DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def lastDay (start : Date) (meses : Nat) (suspendedDays : Nat) : Date :=
  passaFim (Date.addDays (addMonths start meses) suspendedDays)

/-- The right or obligation is prescribed on `today` when the last day has passed. -/
def prescribedOn (start : Date) (meses : Nat) (suspendedDays : Nat) (today : Date) : Bool :=
  decide (lastDay start meses suspendedDays < today)

/-! ## Art. 18 -/

/-- Number of business days among days 1 .. `d` of month `m` of year `y`. -/
def businessDaysUpTo (isBD : Date → Bool) (y m d : Nat) : Nat :=
  ((List.range d).filter (fun i => isBD ⟨y, m, i + 1⟩)).length

/-- Source: DL 155/1992 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Elements are supplied "dentro dos
primeiros cinco dias úteis de cada mês": fewer than five business days of the month precede the day
of delivery.

The delivery is judged as that of its own month: elements due in March and handed over on 1 April
are late for March, and here they count as an April delivery in time. -/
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

/-- Source: DL 155/1992 [corpo] art. 31-A n.º 5 (vigor 2011-03-02). Share of the retention going to
the tax creditor when tax and contribution debts are both retained: proportional to the credits. It
is rounded down, so the cent left over goes to the contribution creditor; the article does not say
who gets it. -/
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

/-- Source: DL 155/1992 [corpo] art. 34 n.º 3 e 4 (vigor 2022-08-13). Obligation to pay prescribes
three years after the duty to pay arose (or in a shorter legal period, in months), extended by days
of suspension; `start` is the date after the last interruption. -/
def paymentPrescribed (start : Date) (shorter : Option Nat) (suspendedDays : Nat) (today : Date) :
    Bool :=
  prescribedOn start (prazoMaisCurto 36 shorter) suspendedDays today

/-- A shorter legal period only brings the prescription forward. -/
theorem prazoMaisCurto_le (meses : Nat) (outro : Option Nat) :
    prazoMaisCurto meses outro ≤ meses := by
  unfold prazoMaisCurto
  split <;> omega

/-- The price of electricity (not in high voltage, n.º 5) prescribes in six months (Lei 23/1996
[corpo] art. 10 n.º 1, vigor 2008-06-07): with the start on 10 January 2026, on 11 July and not in
2029. -/
example :
    paymentPrescribed ⟨2026, 1, 10⟩ (some 6) 0 ⟨2026, 7, 10⟩ = false ∧
    paymentPrescribed ⟨2026, 1, 10⟩ (some 6) 0 ⟨2026, 7, 11⟩ = true ∧
    paymentPrescribed ⟨2026, 1, 10⟩ none 0 ⟨2029, 1, 10⟩ = false ∧
    paymentPrescribed ⟨2026, 1, 10⟩ none 0 ⟨2029, 1, 11⟩ = true := by decide +kernel

/-- Sunday, 8 March 2026, is the end of three years from 8 March 2023, and also from 1 March 2023
with seven days of suspension: Monday the 9th is still in time. -/
example :
    [9, 10].map (fun d => paymentPrescribed ⟨2023, 3, 8⟩ none 0 ⟨2026, 3, d⟩) = [false, true] ∧
    [9, 10].map (fun d => paymentPrescribed ⟨2023, 3, 1⟩ none 7 ⟨2026, 3, d⟩) = [false, true] := by
  decide +kernel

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

/-- Source: DL 155/1992 [corpo] art. 35 n.º 3 e 4 (vigor 2016-12-22). The right to restitution
prescribes five years after the sums entered the State's coffers (or in a shorter legal period, in
months), extended by days of suspension. -/
def restitutionPrescribed (entry : Date) (shorter : Option Nat) (suspendedDays : Nat)
    (today : Date) : Bool :=
  prescribedOn entry (prazoMaisCurto 60 shorter) suspendedDays today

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

/-- A monthly instalment is a positive amount of at least 5 % of the total to repay, unless those
5 % exceed 30 % of the base salary, «caso em que pode ser inferior ao limite de 5 %».

Source: DL 155/1992 [corpo] art. 38 n.º 2 (vigor 2016-12-22). -/
def instalmentOk (instalment total baseSalary : Cents) : Bool :=
  decide (0 < instalment) &&
    (decide (total * 5 ≤ instalment * 100) || decide (baseSalary * 30 < total * 5))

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

/-- To repay 2 000 € with a base salary of 2 000 € the instalment is at least 100 €. With a salary
of 300 €, whose 30 % are 90 €, it may be lower, but not zero. -/
example :
    instalmentOk 100 200000 200000 = false ∧ instalmentOk 9999 200000 200000 = false ∧
    instalmentOk 10000 200000 200000 = true ∧ instalmentOk 9000 200000 30000 = true ∧
    instalmentOk 0 200000 30000 = false := by decide

/-- A higher instalment is never refused where a lower one is accepted. -/
theorem instalmentOk_mono (total baseSalary i j : Int) (hij : i ≤ j)
    (h : instalmentOk i total baseSalary = true) : instalmentOk j total baseSalary = true := by
  simp only [instalmentOk, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h ⊢
  have accepted : 0 < i ∧ (total * 5 ≤ i * 100 ∨ baseSalary * 30 < total * 5) := h
  have higher : 0 < j ∧ (total * 5 ≤ j * 100 ∨ baseSalary * 30 < total * 5) := by omega
  exact higher

/-! ## Art. 40 -/

/-- Source: DL 155/1992 [corpo] art. 40 n.º 1 e 2 (vigor 2016-12-22). The duty to repay prescribes when five years have elapsed since receipt, extended by days of suspension. -/
def repaymentPrescribed (receipt : Date) (suspendedDays : Nat) (today : Date) : Bool :=
  prescribedOn receipt 60 suspendedDays today

/-- Source: DL 155/1992 [corpo] art. 40 n.º 3 (vigor 2016-12-22); DL 4/2015 [anexo] art. 87 d) and
f) (vigor 1900-01-01). The administrative act behind a repayment procedure can be annulled
administratively within five years of its issue. -/
def annulmentOpen (C : Cal) (issued today : Date) : Bool :=
  decide (today.toDays ≤ roll C.opn (addMonths issued 60).toDays)

/-- For an act of 2026-03-02 the five years end on Sunday 2031-03-02, and Monday the 3rd is still in
time. -/
example :
    annulmentOpen pt ⟨2026, 3, 2⟩ ⟨2031, 3, 3⟩ = true ∧
    annulmentOpen pt ⟨2026, 3, 2⟩ ⟨2031, 3, 4⟩ = false := by decide +kernel

/-! ## Art. 41 and 42 -/

/-- Source: DL 155/1992 [corpo] art. 41 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b), c) and f)
(vigor 1900-01-01). Last day (a day number) to issue the reposição slip: 30 working days after
official knowledge of the obligation. -/
def slipIssueDeadline (C : Cal) (officialKnowledge : Date) : Nat :=
  cpaEnd C false officialKnowledge.toDays 30

/-- Source: DL 155/1992 [corpo] art. 41 (vigor 1900-01-01). The slip is issued in time when issued
no later than the deadline. -/
def slipIssuedInTime (C : Cal) (officialKnowledge issued : Date) : Bool :=
  decide (issued.toDays ≤ slipIssueDeadline C officialKnowledge)

/-- Known officially on 2026-03-02, the slip may be issued until 14 April. -/
example :
    slipIssuedInTime pt ⟨2026, 3, 2⟩ ⟨2026, 4, 2⟩ = true ∧
    slipIssuedInTime pt ⟨2026, 3, 2⟩ ⟨2026, 4, 14⟩ = true ∧
    slipIssuedInTime pt ⟨2026, 3, 2⟩ ⟨2026, 4, 15⟩ = false := by decide +kernel

/-- Source: DL 155/1992 [corpo] art. 42 n.º 1 (vigor 1993-08-14); DL 47344/1966 [anexo] arts. 279 b)
and e) and 296 (vigor 1900-01-01). Last day (a day number) of the 30 days to pay, from the personal
notification. -/
def paymentPeriodEnd (C : Cal) (notified : Date) : Nat := ccEnd C notified.toDays 30

/-- Source: DL 155/1992 [corpo] art. 42 n.º 1 (vigor 1993-08-14). The period runs from the day the
debtor was personally notified; without personal notification it does not start. -/
def paymentDeadline (C : Cal) (personallyNotified : Bool) (notified : Date) : Option Nat :=
  if personallyNotified then some (paymentPeriodEnd C notified) else none

/-- Source: DL 155/1992 [corpo] art. 42 n.º 2 (vigor 1993-08-14); DL 47344/1966 [anexo] art. 279 e)
(vigor 1900-01-01). A request under arts. 38 or 39 made within the payment period suspends it until
the decision is notified: the days left at the request resume on the day of notification of the
decision, and the new end moves if it falls on a Sunday or a holiday. -/
def paymentDeadlineAfterRequest (C : Cal) (notified request decision : Date) : Nat :=
  if request.toDays ≤ paymentPeriodEnd C notified then
    roll (ccOpen C) (decision.toDays + (notified.toDays + 30 - request.toDays))
  else paymentPeriodEnd C notified

/-- Source: DL 155/1992 [corpo] art. 42 n.º 2 (vigor 1993-08-14). Number of days by which the
prescription period of art. 40 is suspended: from the request (made within the payment period) to
the notification of the decision. -/
def suspensionDays (C : Cal) (notified request decision : Date) : Nat :=
  if request.toDays ≤ paymentPeriodEnd C notified then decision.toDays - request.toDays else 0

/-- Notified on 2026-01-02, the 30th day is Sunday 1 February: the debtor may pay on Monday the 2nd,
and a request of that day, decided on the 20th, still suspends the prescription for 18 days. -/
example :
    paymentDeadline pt true ⟨2026, 1, 2⟩ = some (Date.toDays ⟨2026, 2, 2⟩) ∧
    suspensionDays pt ⟨2026, 1, 2⟩ ⟨2026, 2, 2⟩ ⟨2026, 2, 20⟩ = 18 ∧
    suspensionDays pt ⟨2026, 1, 2⟩ ⟨2026, 2, 3⟩ ⟨2026, 2, 20⟩ = 0 := by decide +kernel

/-- A request on the 20th day leaves ten days: decided on 2026-02-20, the period ends on Monday 2
March. -/
example :
    paymentDeadlineAfterRequest pt ⟨2026, 1, 2⟩ ⟨2026, 1, 22⟩ ⟨2026, 2, 20⟩ =
      Date.toDays ⟨2026, 3, 2⟩ := by decide +kernel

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

/-- Last day to send the accounts to the Finance Ministry: 31 May of the year after the accounts
year or, when the service is closed on that day, the next working day.

Source: DL 155/1992 [corpo] art. 50 n.º 4 (vigor 1900-01-01);
DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def accountsDeadline (C : Cal) (accountsYear : Nat) : Date :=
  Date.ofDays (roll C.opn (Date.toDays ⟨accountsYear + 1, 5, 31⟩))

/-- 31 May 2026 is a Sunday: the accounts of 2025 are in time on 1 June. In 2027 it is a Monday. -/
theorem accountsDeadline_sunday :
    accountsDeadline pt 2025 = ⟨2026, 6, 1⟩ ∧ accountsDeadline pt 2026 = ⟨2027, 5, 31⟩ := by
  decide +kernel

/-- The autonomous body complies when the documents are complete and meet n.os 2 and 3 and are sent
by the deadline.

Source: DL 155/1992 [corpo] art. 50 n.os 1 a 4 (vigor 1900-01-01). -/
def accountsCompliant (C : Cal) (d : AccountsDocuments) (accountsYear : Nat) (sent : Date) : Bool :=
  d.complete && d.contentOk && decide (sent ≤ accountsDeadline C accountsYear)

end Law.Acts.DL_155_1992.P001
