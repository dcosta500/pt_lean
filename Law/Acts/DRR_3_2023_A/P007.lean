import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Counting

/-!
# DRR 3/2023/A — Azores support for investment in agricultural holdings (beneficiaries, expenses, procedure), batch 007

## Articles formalized ([corpo])
7 (eligibility criteria a)–m) at application date; d) checked up to the termo de aceitação; f) deferrable to the
last payment request on start or change of activity; l) the > 50 % capital test),
8 (obligations; 5-year record keeping and 3-year no-disposal period from the final payment; n.º 3 proportional
recovery), 11 (expense conditions; only expenses after the application, except project-preparation costs of
art. 10 n.º 2 c) in the 6 preceding months; lease-purchase and factoring conditions),
13 (non-repayable grant: 80 % for art. 10 n.º 2 a)–d), up to 100 % for e) under de minimis; no cumulation),
18 (30 consecutive days to submit the termo de aceitação, else caducidade unless excused),
19 (start within 6 months of the termo, conclusion within 24 months unless excused; absolute end 2026-06-30),
22 (payment requests: accepted payment means, at most 3, first after 20 % of the eligible cost, last within
90 days of conclusion and by 2026-06-30), 25 (debt; 30 business days to repay; legal interest from the end of
the voluntary period), 26 (force majeure list; written communication within 15 business days).

Nothing triaged.

## Data taken from outside the batch (read from the DB in this session)
* Art. 10 n.º 2 a)–e): the five categories of eligible expenses (`ExpenseCategory`), used by arts. 11 and 13.

## Modelling choices and readings
* Money in integer cents, rates in milli-percent (`Law.Common`). Month/year periods use `addMonths`/`addYears`
  of `Law.Civil.GeralObrigacoes` (same day of the target month, clamped to its last day).
* "Dias úteis" periods (arts. 25, 26) are Nat inputs already counted in business days from the trigger.
* Art. 18 n.º 2 does not say from when the 30 days run; the start date (the notification of approval) is an input.
* Art. 19 n.º 1: "iniciar-se no prazo máximo de 6 meses após a submissão do termo de aceitação e estar concluída no
  prazo máximo de 24 meses" — the 24 months are read from the termo (parallel construction, `conclusionDeadline`);
  the alternative reading (from the start of execution) is `conclusionDeadlineFromStart`, and
  `art19_readings_differ` shows they differ. The excuse ("salvo motivos não imputáveis...") lifts only n.º 1; the
  2026-06-30 end of n.º 2 has no excuse.
* Art. 11 n.º 2 "efetuadas após a data de apresentação": strictly after the application date. "Nos seis meses
  anteriores" is counted back from that date: `Law.Prazos.mesesAntes application 6 ≤ expense`.
* Art. 7 n.º 1 l): whether the > 50 % is the family's combined holding or any one holder's is not said; the
  combined reading is encoded (`capitalTestFails`), the per-holder one is `capitalTestFailsPerHolder`, and
  `art7l_readings_differ` gives a case (30 % + 30 %) where they differ.
* Art. 13 n.º 2 "podem beneficiar de uma taxa de apoio de 80 %" and n.º 3 "taxa máxima de 100 %" are both read as
  ceilings on the grant; the e) rate actually granted is an input ≤ 100 %.
* Art. 25 n.º 3: interest is legal rate (CC art. 559 n.º 1, a parameter) × days of default / 365, exact
  (units of 10⁻⁵ cent / day-year); the day count convention is not in the text.
* Art. 8 n.º 3: recovery proportional to the share of the 3-year period (art. 8 n.º 1 k), n.º 2) left after the
  breach, floored to the cent.
* Art. 26 n.º 1 is an open list ("nomeadamente"): listed cases plus an `other` constructor; n.º 1 c), d), g) and i)
  carry their qualifying conditions as Bool inputs.

## Findings
none.

## Notes (not findings)
* Art. 19 n.º 2 says the 2026-06-30 end is "sem prejuízo da data prevista para apresentação do último pedido de
  pagamento", but art. 22 n.º 6 fixes that same date for the last payment request. For an operation concluded on
  or after 2026-04-02 the 90-day window is shortened, and for one concluded on 2026-06-30 it is zero days
  (`last_request_window_collapses`, `late_conclusion_cap_binds`). Both rules apply cumulatively, so nothing is
  contradictory, but the "sem prejuízo" phrase suggests a later date was intended.
* Art. 19: the 24-month period can never run past 2026-06-30 in practice once the termo is signed after
  2024-06-30 (`art19_absolute_cap_binds`).
* Art. 7 n.º 1 opens with "à data da apresentação da candidatura", yet d) is checked "até ao momento da submissão
  do termo de aceitação" and n.º 2 lets f) be shown up to the last payment request; the specific rules are encoded.
* Art. 7 n.º 2 (f) shown by the last payment request) and art. 11 n.º 1 c) (lease-purchase duration compatible
  with the last-payment deadline) both refer to the deadline of art. 22 n.º 6 (`lastRequestDeadline`).

## Left out
* Art. 8 n.º 1 a), b) and d) to j) (duties of conduct, with no condition to decide).
* Art. 18 n.º 1 (contents of the termo de aceitação).
* Art. 22 n.ºs 1, 2 and 7 to 9 (form, documents, analysis and payment of the requests).
* Art. 25 n.º 2 (notification of the debt under the CPA).
-/

namespace Law.Acts.DRR_3_2023_A.P007

open Law
open Law.Civil.GeralObrigacoes (addMonths addYears)
open Law.Prazos (mesesAntes)

/-- Source: DRR 3/2023/A [corpo] art. 19 n.º 2 (vigor 1900-01-01). Absolute end date for every operation (also art. 22 n.º 6). -/
def finalDate : Date := ⟨2026, 6, 30⟩

/-! ## Art. 10 n.º 2 (outside the batch) — expense categories -/

/-- Source: DRR 3/2023/A [corpo] art. 10 n.º 2 (vigor 2023-03-24). Eligible expense categories a)–e): buildings, machinery
(purchase or lease-purchase), general costs (incl. project preparation), software and IP, consultancy studies. -/
inductive ExpenseCategory where
  | a_buildings
  | b_machinery
  | c_generalCosts
  | d_softwareIP
  | e_consultancy
  deriving DecidableEq, Repr

/-! ## Art. 7 — eligibility of beneficiaries -/

/-- Inputs for art. 7. Bool fields are findings of fact by the DRDR; `capitalHeld` are the percentages (milli-percent)
held by the applicant, spouse, ascendants/descendants to the 1st degree and de facto partner in a company that failed to
comply with a notice to return European funds. -/
structure Applicant where
  isPME : Bool
  holdsAgriculturalHolding : Bool
  isLegalPerson : Bool
  legallyConstituted : Bool
  taxAndSSRegularAtAcceptance : Bool
  feeiFeaderFeagaRegular : Bool
  activityLicensingRegular : Bool
  startingOrChangingActivity : Bool
  licensingShownByLastPaymentRequest : Bool
  hasAccounting : Bool
  financingCapacity : Bool
  companyInDifficulty : Bool
  pendingRecoveryInjunction : Bool
  convictedChildLabourOrDiscrimination : Bool
  capitalHeld : List Rate
  sameInvestmentPendingOrApproved : Bool
  withdrewOtherApplication : Bool

/-- Source: DRR 3/2023/A [corpo] art. 7 n.º 1 l) (vigor 2023-03-24). Criterion l) fails if the family's combined holding in a
defaulting company exceeds 50 %. -/
def capitalTestFails (holdings : List Rate) : Bool :=
  decide (50000 < holdings.foldl (· + ·) 0)

/-- Source: DRR 3/2023/A [corpo] art. 7 n.º 1 l) (vigor 2023-03-24). Alternative reading: fails only if one holder alone exceeds 50 %. -/
def capitalTestFailsPerHolder (holdings : List Rate) : Bool :=
  holdings.any (fun p => decide (50000 < p))

/-- Source: DRR 3/2023/A [corpo] art. 7 n.º 1, n.º 2 (vigor 2023-03-24). All criteria a)–m); c) only for legal persons; f) may be
satisfied later (by the last payment request) on start or change of activity; m) is excused by withdrawal. -/
def eligibleBeneficiary (x : Applicant) : Bool :=
  x.isPME && x.holdsAgriculturalHolding
  && (!x.isLegalPerson || x.legallyConstituted)
  && x.taxAndSSRegularAtAcceptance
  && x.feeiFeaderFeagaRegular
  && (x.activityLicensingRegular || (x.startingOrChangingActivity && x.licensingShownByLastPaymentRequest))
  && x.hasAccounting && x.financingCapacity
  && !x.companyInDifficulty && !x.pendingRecoveryInjunction
  && !x.convictedChildLabourOrDiscrimination
  && !capitalTestFails x.capitalHeld
  && (!x.sameInvestmentPendingOrApproved || x.withdrewOtherApplication)

/-- Two holdings of 30 % each: excluded on the combined reading, not on the per-holder one. -/
theorem art7l_readings_differ :
    capitalTestFails [30000, 30000] = true ∧ capitalTestFailsPerHolder [30000, 30000] = false := by decide

/-- Exactly 50 % does not exclude ("superior a 50 %"). -/
theorem art7l_fifty_percent_ok : capitalTestFails [50000] = false := by decide

/-! ## Art. 8 — obligations -/

/-- Source: DRR 3/2023/A [corpo] art. 8 n.º 1 c) (vigor 1900-01-01). Records kept at least five years from the final payment. -/
def recordsRetentionYears : Nat := 5

/-- Source: DRR 3/2023/A [corpo] art. 8 n.º 1 k), n.º 2 (vigor 1900-01-01). No disposal / cessation / relocation / substantial change
without DRDR authorisation for at least three years from the final payment. -/
def lockInYears : Nat := 3

/-- Source: DRR 3/2023/A [corpo] art. 8 n.º 1 c) (vigor 1900-01-01). Records must still be kept on date `d`. -/
def mustKeepRecords (finalPayment d : Date) : Bool :=
  decide (d < addYears finalPayment recordsRetentionYears)

/-- Source: DRR 3/2023/A [corpo] art. 8 n.º 1 k), n.º 2 (vigor 1900-01-01). A disposal, cessation, relocation, undue change of
ownership or substantial change on date `d` is a breach iff it falls in the 3-year period and was not authorised by the DRDR. -/
def lockInBreach (finalPayment d : Date) (authorised : Bool) : Bool :=
  decide (finalPayment.toDays ≤ d.toDays) && decide (d.toDays < (addYears finalPayment lockInYears).toDays) && !authorised

/-- Source: DRR 3/2023/A [corpo] art. 8 n.º 3 (vigor 1900-01-01). Amount recovered after a breach on `breach`: paid amount × share of
the 3-year period during which the obligations were not met (floored to the cent); zero if no breach in the period. -/
def proportionalRecovery (paid : Cents) (finalPayment breach : Date) (authorised : Bool) : Cents :=
  if lockInBreach finalPayment breach authorised then
    let total := (addYears finalPayment lockInYears).toDays - finalPayment.toDays
    let missed := (addYears finalPayment lockInYears).toDays - breach.toDays
    paid * (missed : Int) / (total : Int)
  else 0

/-- Recovery never exceeds what was paid. -/
theorem recovery_le_paid (paid : Cents) (f b : Date) (a : Bool) (hp : 0 ≤ paid) :
    proportionalRecovery paid f b a ≤ paid := by
  unfold proportionalRecovery
  split
  · rename_i hb
    simp only [lockInBreach, Bool.and_eq_true, decide_eq_true_eq] at hb
    obtain ⟨⟨h1, h2⟩, _⟩ := hb
    simp only
    generalize (addYears f lockInYears).toDays = T at *
    have hm : ((T - b.toDays : Nat) : Int) ≤ ((T - f.toDays : Nat) : Int) := by omega
    have hpos : (0 : Int) < ((T - f.toDays : Nat) : Int) := by omega
    apply Int.ediv_le_of_le_mul hpos
    exact Int.mul_le_mul_of_nonneg_left hm hp
  · unfold Cents at *; omega

/-- Breach on the final-payment day itself: the whole amount is recovered. -/
theorem breach_at_start_recovers_all :
    proportionalRecovery 1000000 ⟨2024, 3, 1⟩ ⟨2024, 3, 1⟩ false = 1000000 := by decide

/-- Breach halfway (18 months in): about half is recovered. -/
theorem breach_halfway_example :
    proportionalRecovery 1000000 ⟨2024, 3, 1⟩ ⟨2025, 9, 1⟩ false = 498630 := by decide

/-- After three years there is nothing to recover. -/
theorem no_recovery_after_lockin :
    proportionalRecovery 1000000 ⟨2024, 3, 1⟩ ⟨2027, 3, 1⟩ false = 0 := by decide

/-! ## Art. 11 — conditions on expenses -/

/-- Source: DRR 3/2023/A [corpo] art. 11 n.º 2 (vigor 2023-03-24). Look-back window for project-preparation costs, in months. -/
def preApplicationMonths : Nat := 6

/-- Source: DRR 3/2023/A [corpo] art. 11 n.º 2 (vigor 2023-03-24); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Timing condition: the expense is made after the application
date, or it is a general cost of art. 10 n.º 2 c) related to the preparation of the investment
project made in the six months before the application. -/
def expenseTimingOk (cat : ExpenseCategory) (projectPreparation : Bool) (application expense : Date) : Bool :=
  decide (application < expense)
  || (cat == .c_generalCosts && projectPreparation
      && decide (mesesAntes application preApplicationMonths ≤ expense)
      && decide (expense ≤ application))

/-- Application on 31 August: a preparation cost of 28 February is in time, one of the 27th is
not. -/
example :
    expenseTimingOk .c_generalCosts true ⟨2023, 8, 31⟩ ⟨2023, 2, 28⟩ = true ∧
    expenseTimingOk .c_generalCosts true ⟨2023, 8, 31⟩ ⟨2023, 2, 27⟩ = false := by decide

/-- Source: DRR 3/2023/A [corpo] art. 11 n.º 1, n.º 2, n.º 3 (vigor 2023-03-24). Full eligibility of an expense: supplier able and at
market conditions (a); intangibles bought from unrelated third parties (b); lease-purchase with option exercised and contract
ending by the last-payment deadline (c); timing (n.º 2); factoring expenses only once paid to the factor (n.º 3). -/
def expenseEligibleFull (cat : ExpenseCategory) (projectPreparation : Bool) (application expense : Date)
    (capableSupplierMarketTerms intangible fromUnrelatedThirdParty leasePurchase optionExercised : Bool)
    (leaseEnd lastRequestDeadline : Date) (factoring paidToFactor : Bool) : Bool :=
  capableSupplierMarketTerms
  && (!intangible || fromUnrelatedThirdParty)
  && (!leasePurchase || (optionExercised && decide (leaseEnd ≤ lastRequestDeadline)))
  && expenseTimingOk cat projectPreparation application expense
  && (!factoring || paidToFactor)

/-- A project-preparation cost five months before the application is eligible; the same date for machinery is not. -/
theorem preparation_cost_lookback :
    expenseTimingOk .c_generalCosts true ⟨2023, 9, 1⟩ ⟨2023, 4, 1⟩ = true ∧
    expenseTimingOk .b_machinery true ⟨2023, 9, 1⟩ ⟨2023, 4, 1⟩ = false := by decide

/-- Seven months before is too early even for project preparation. -/
theorem preparation_cost_too_early :
    expenseTimingOk .c_generalCosts true ⟨2023, 9, 1⟩ ⟨2023, 2, 1⟩ = false := by decide

/-! ## Art. 13 — form and rate of support -/

/-- Source: DRR 3/2023/A [corpo] art. 13 n.º 2 (vigor 2023-03-24). Rate for expenses of art. 10 n.º 2 a)–d): 80 %. -/
def rateAD : Rate := 80000

/-- Source: DRR 3/2023/A [corpo] art. 13 n.º 3 (vigor 2023-03-24). Maximum rate for consultancy studies (art. 10 n.º 2 e)), de minimis: 100 %. -/
def maxRateE : Rate := 100000

/-- Source: DRR 3/2023/A [corpo] art. 13 n.º 1, n.º 2, n.º 3, n.º 4 (vigor 2023-03-24). Non-repayable grant (exact, units of 10⁻⁵ cent):
80 % of a)–d) expenses plus the granted rate (capped at 100 %) of e) expenses; nothing if other aid covers the same expenses. -/
def grant (eligibleAD eligibleE : Cents) (rateE : Rate) (otherAidSameExpenses : Bool) : Int :=
  if otherAidSameExpenses then 0
  else scaled eligibleAD rateAD + scaled eligibleE (max 0 (min rateE maxRateE))

/-- The grant never exceeds the eligible expenses. -/
theorem grant_le_eligible (ad e : Cents) (r : Rate) (o : Bool) (had : 0 ≤ ad) (he : 0 ≤ e) :
    grant ad e r o ≤ (ad + e) * 100000 := by
  unfold grant scaled rateAD maxRateE
  split
  · unfold Cents at *; omega
  · unfold Cents Rate at *
    have h1 : e * max 0 (min r 100000) ≤ e * 100000 :=
      Int.mul_le_mul_of_nonneg_left (by omega) he
    omega

/-! ## Art. 18 — termo de aceitação -/

/-- Source: DRR 3/2023/A [corpo] art. 18 n.º 2 (vigor 1900-01-01). Consecutive days to submit the termo de aceitação. -/
def acceptanceDays : Nat := 30

/-- Source: DRR 3/2023/A [corpo] art. 18 n.º 2 (vigor 1900-01-01). The approval lapses if the termo is not submitted (`none`) or
submitted after 30 consecutive days from `notified`, unless a justified reason not attributable to the applicant is accepted by the
DRDR. `today` is used when there is no submission. -/
def approvalLapses (notified today : Date) (submitted : Option Date)
    (justifiedNotAttributable acceptedByDRDR : Bool) : Bool :=
  let late := match submitted with
    | some s => decide (notified.addDays acceptanceDays < s)
    | none => decide (notified.addDays acceptanceDays < today)
  late && !(justifiedNotAttributable && acceptedByDRDR)

/-- A justified reason alone, not accepted by the DRDR, does not save the approval. -/
theorem justification_needs_acceptance :
    approvalLapses ⟨2023, 6, 1⟩ ⟨2023, 8, 1⟩ none true false = true := by decide

/-! ## Art. 19 — execution periods -/

/-- Source: DRR 3/2023/A [corpo] art. 19 n.º 1 (vigor 1900-01-01). Execution starts within 6 months of the termo. -/
def startMonths : Nat := 6

/-- Source: DRR 3/2023/A [corpo] art. 19 n.º 1 (vigor 1900-01-01). Execution concluded within 24 months. -/
def conclusionMonths : Nat := 24

/-- Source: DRR 3/2023/A [corpo] art. 19 n.º 1, n.º 2 (vigor 1900-01-01). Conclusion deadline (24 months counted from the termo),
capped by 2026-06-30. -/
def conclusionDeadline (termo : Date) : Date :=
  let d := addMonths termo conclusionMonths
  if d ≤ finalDate then d else finalDate

/-- Source: DRR 3/2023/A [corpo] art. 19 n.º 1, n.º 2 (vigor 1900-01-01). Alternative reading: 24 months from the start of execution. -/
def conclusionDeadlineFromStart (start : Date) : Date :=
  let d := addMonths start conclusionMonths
  if d ≤ finalDate then d else finalDate

/-- Source: DRR 3/2023/A [corpo] art. 19 n.º 1, n.º 2 (vigor 1900-01-01). The execution complies iff it started within 6 months and
ended within 24 months of the termo (both waived if a reason not attributable to the beneficiary is accepted by the DRDR), and in
any case ended by 2026-06-30 (no waiver). -/
def executionCompliant (termo start conclusion : Date) (excusedByDRDR : Bool) : Bool :=
  (excusedByDRDR
    || (decide (start ≤ addMonths termo startMonths) && decide (conclusion ≤ addMonths termo conclusionMonths)))
  && decide (conclusion ≤ finalDate)

/-- A termo signed in July 2024 already has its 24 months cut by 2026-06-30. -/
theorem art19_absolute_cap_binds :
    conclusionDeadline ⟨2024, 7, 15⟩ = finalDate ∧ addMonths ⟨2024, 7, 15⟩ 24 = ⟨2026, 7, 15⟩ := by decide

/-- The two readings of the 24 months differ when execution starts late. -/
theorem art19_readings_differ :
    conclusionDeadline ⟨2023, 6, 1⟩ = ⟨2025, 6, 1⟩ ∧
    conclusionDeadlineFromStart ⟨2023, 11, 1⟩ = ⟨2025, 11, 1⟩ := by decide

/-- Even a DRDR excuse cannot carry conclusion past 2026-06-30. -/
theorem excuse_does_not_lift_final_date (t s c : Date) (h : finalDate < c) :
    executionCompliant t s c true = false := by
  simp [executionCompliant]
  show ¬ (c.key ≤ finalDate.key)
  have : finalDate.key < c.key := h
  omega

/-! ## Art. 22 — payment requests -/

/-- Source: DRR 3/2023/A [corpo] art. 22 n.º 3 (vigor 1900-01-01). Accepted payment means for the expenses claimed. -/
inductive PaymentMeans where
  | debitCardATM
  | cheque
  | bankTransfer
  | directDebit
  | cash
  | other
  deriving DecidableEq, Repr

/-- Source: DRR 3/2023/A [corpo] art. 22 n.º 3 (vigor 1900-01-01). Only ATM debit card, cheque, transfer or direct debit are accepted
(each with its documentary proof and bank statement excerpt). -/
def paymentMeansAccepted (m : PaymentMeans) (proofAndStatement : Bool) : Bool :=
  proofAndStatement && match m with
    | .debitCardATM | .cheque | .bankTransfer | .directDebit => true
    | _ => false

/-- Source: DRR 3/2023/A [corpo] art. 22 n.º 4 (vigor 1900-01-01). At most three payment requests per operation. -/
def maxPaymentRequests : Nat := 3

/-- Source: DRR 3/2023/A [corpo] art. 22 n.º 5 (vigor 1900-01-01). Share of total eligible cost before the first request: 20 %. -/
def firstRequestMinShare : Rate := 20000

/-- Source: DRR 3/2023/A [corpo] art. 22 n.º 6 (vigor 1900-01-01). Days after conclusion for the last request. -/
def lastRequestDays : Nat := 90

/-- Source: DRR 3/2023/A [corpo] art. 22 n.º 4, n.º 5 (vigor 1900-01-01). The `index`-th request (1-based) is admissible: index ≤ 3,
and the first request only once at least 20 % of the total eligible cost has been realised. -/
def requestAdmissible (index : Nat) (realised totalEligible : Cents) : Bool :=
  decide (1 ≤ index) && decide (index ≤ maxPaymentRequests)
  && (index != 1 || decide (totalEligible * firstRequestMinShare ≤ realised * 100000))

/-- Source: DRR 3/2023/A [corpo] art. 22 n.º 6 (vigor 1900-01-01). Deadline for the last request: 90 days after conclusion and in any
case 2026-06-30. -/
def lastRequestDeadline (conclusion : Date) : Date :=
  let d := conclusion.addDays lastRequestDays
  if d ≤ finalDate then d else finalDate

/-- Source: DRR 3/2023/A [corpo] art. 22 n.º 6 (vigor 1900-01-01). The last request is rejected if submitted after the deadline. -/
def lastRequestRejected (conclusion submitted : Date) : Bool :=
  decide (lastRequestDeadline conclusion < submitted)

/-- 19.9 % realised: no first request yet; 20 % exactly: admissible. A fourth request is never admissible. -/
theorem first_request_threshold :
    requestAdmissible 1 199 1000 = false ∧ requestAdmissible 1 200 1000 = true ∧
    ∀ r t, requestAdmissible 4 r t = false := by
  refine ⟨by decide, by decide, ?_⟩
  intro r t; simp [requestAdmissible, maxPaymentRequests]

/-- An operation concluded on 2026-06-30 (allowed by art. 19 n.º 2) has zero days for its last request. -/
theorem last_request_window_collapses :
    lastRequestDeadline finalDate = finalDate ∧ lastRequestRejected finalDate ⟨2026, 7, 1⟩ = true := by
  decide

/-- From a conclusion on 2026-04-02 onwards the 90-day window is cut by the fixed date. -/
theorem late_conclusion_cap_binds :
    lastRequestDeadline ⟨2026, 4, 1⟩ = finalDate ∧ (Date.addDays ⟨2026, 4, 1⟩ 90) = finalDate ∧
    lastRequestDeadline ⟨2026, 4, 2⟩ = finalDate ∧ finalDate < Date.addDays ⟨2026, 4, 2⟩ 90 := by decide

/-! ## Art. 25 — recovery of amounts -/

/-- Source: DRR 3/2023/A [corpo] art. 25 n.º 3 (vigor 1900-01-01). Business days to repay, from receipt of the notification. -/
def repaymentBusinessDays : Nat := 30

/-- Source: DRR 3/2023/A [corpo] art. 25 n.º 1, n.º 3 (vigor 1900-01-01). The beneficiary is in default when not repaid within 30
business days of receiving the notification (`elapsedBD` business days since receipt, still unpaid). -/
def inDefault (elapsedBD : Nat) (repaid : Bool) : Bool :=
  !repaid && decide (repaymentBusinessDays < elapsedBD)

/-- Source: DRR 3/2023/A [corpo] art. 25 n.º 3 (vigor 1900-01-01). Default interest at the legal rate (CC art. 559 n.º 1, parameter,
milli-percent per year) from the end of the voluntary period to full repayment; exact, in units of 10⁻⁵ cent × day/365
(no special EU rate applies, else the EU rate is the parameter). -/
def defaultInterestTimes365 (debt : Cents) (legalRate : Rate) (voluntaryEnd repaidOn : Date) : Int :=
  if voluntaryEnd < repaidOn then
    scaled debt legalRate * ((repaidOn.toDays - voluntaryEnd.toDays : Nat) : Int)
  else 0

/-- Repaying within the voluntary period costs no interest. -/
theorem no_interest_on_time (d : Cents) (r : Rate) (e p : Date) (h : p ≤ e) :
    defaultInterestTimes365 d r e p = 0 := by
  unfold defaultInterestTimes365
  have : ¬ (e < p) := by
    show ¬ (e.key < p.key); have : p.key ≤ e.key := h; omega
  simp [this]

/-! ## Art. 26 — force majeure -/

/-- Source: DRR 3/2023/A [corpo] art. 26 n.º 1 (vigor 1900-01-01). Force-majeure cases a)–i), with their qualifying conditions,
plus other cases (open list, "nomeadamente") left to the DRDR. -/
inductive ForceMajeure where
  | death
  | professionalIncapacity
  | expropriation (wholeOrSignificantPart unforeseeableAtCommitment : Bool)
  | catastrophe (significantPartOfHolding : Bool)
  | phytosanitary
  | accidentalDestruction
  | epizooticOrSanitary (notBeneficiaryNegligence : Bool)
  | theftWithPoliceComplaint (complaintFiled : Bool)
  | deteriorationNotAttributable (notAttributable : Bool)
  | other (acceptedByDRDR : Bool)
  deriving DecidableEq, Repr

/-- Source: DRR 3/2023/A [corpo] art. 26 n.º 1 (vigor 1900-01-01). Whether the situation qualifies as force majeure. -/
def qualifies : ForceMajeure → Bool
  | .death | .professionalIncapacity | .phytosanitary | .accidentalDestruction => true
  | .expropriation w u => w && u
  | .catastrophe s => s
  | .epizooticOrSanitary n => n
  | .theftWithPoliceComplaint c => c
  | .deteriorationNotAttributable n => n
  | .other a => a

/-- Source: DRR 3/2023/A [corpo] art. 26 n.º 2 (vigor 1900-01-01). Business days for the written communication, from the day after
the occurrence. -/
def communicationBusinessDays : Nat := 15

/-- Source: DRR 3/2023/A [corpo] art. 26 n.º 1, n.º 2 (vigor 1900-01-01). The beneficiary is released from its obligations when the
case qualifies, the proof is found sufficient by the DRDR, and the written communication came within 15 business days (counted from
the day after the occurrence) or the delay is duly justified. -/
def releasedByForceMajeure (c : ForceMajeure) (proofSufficient : Bool) (communicatedAfterBD : Nat)
    (delayJustified : Bool) : Bool :=
  qualifies c && proofSufficient && (decide (communicatedAfterBD ≤ communicationBusinessDays) || delayJustified)

/-- A foreseeable expropriation is not force majeure, however promptly communicated. -/
theorem foreseeable_expropriation_no_release (p : Bool) (n : Nat) (j : Bool) :
    releasedByForceMajeure (.expropriation true false) p n j = false := by
  simp [releasedByForceMajeure, qualifies]

end Law.Acts.DRR_3_2023_A.P007
