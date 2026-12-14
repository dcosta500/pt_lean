import Law.Common

/-!
# DL 240/2004 (CAE termination and CMEC compensation), arts. 2, 3, 5, 6, 9, 11, 12, 13 and Anexo I art. 3

Formalized: art. 2 n.º 1, 3, 4 (conditions, default interest, clawback triggers); art. 3 n.º 1, 3, 4, 6 d), 7
(gross compensation, sign classes, netting, adjustment period and final adjustment); art. 5 n.º 4 b), 6, 7, 8,
11 (rate applicable to the fixed instalment, no netting of reverted amounts, deadlines, charging period);
art. 6 n.º 2-6, 12 (billing and collection deadlines, guarantee period); art. 9 n.º 1, 3 (deadline and
effectiveness); art. 11 n.º 2, 5-10 (annual adjustment deadlines, deduction, tacit approval, negative-adjustment
payment); art. 12 n.º 1, 2, 4, 5 (reconciliation deadlines); art. 13 n.º 3-7 (compensation cap); Anexo I art. 3
(monthly fixed instalment).

Modelling choices and readings:
* Money is `Int` cents (`Law.Cents`); rates are milli-percent. Days are plain `Nat` counts; "dias úteis" are
  counted on a business-day timeline passed in by the caller (the statute defines no calendar). Calendar-day and
  business-day deadlines are separate functions and are never mixed.
* Facts the statute leaves open (insolvency, loss of licence, wilful breach, "devidamente justificada") are
  `Bool` inputs. Present values (discounted to the termination date) and the Anexo VI maxima are inputs: the
  DB text gives no numbers for them.
* Art. 5 n.º 4 b) says the "menor" of the rates i, ii, iv applies, yet subalínea iii) says the securitisation
  rate "é sempre aplicável" from completion of the operation. Reading used: from completion, ii) displaces the
  minimum (`fixedPortionRate`). `securitisation_rate_can_exceed_minimum` shows the two readings differ.
* Art. 13 n.º 7 ("desde que o valor daqueles encargos seja inferior ao montante máximo"): when the fixed charges
  reach the cap, the room left for the parcela de acerto is taken as zero.
* Art. 3 n.º 1: gross compensation = CAE value − (expected market revenue − variable charges).
* Art. 2 n.º 4 a)-c): the three triggers are alternative ("qualquer uma"); the 60-day cure of b) is modelled by
  the days elapsed since notification and a Bool for having started the necessary steps.

Triaged: Anexo I arts. 1, 2, 4 (formulas "(ver fórmula no documento original)").

Left out: art. 2 n.º 2, 5, 6; art. 3 n.º 2, 5, 6 a)-c), e); art. 5 n.º 1-3, 9, 10, 12; art. 6 n.º 1, 7-11; art. 9 n.º 2;
art. 11 n.º 1, 3, 4, 11, 12; art. 12 n.º 3; art. 13 n.º 1 (covered by `withinCap`) are principles, powers or
cross-references without further decidable content.

Findings: none.
-/

namespace Law.Acts.DL_240_2004.P001

open Law

/-! ### Deadline helpers -/

/-- `end` is within `limit` days (calendar or business, as the caller's timeline) after `start`. -/
def withinDays (start fin limit : Nat) : Bool := fin ≤ start + limit

/-! ### Art. 2 -/

/-- Source: DL 240/2004 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Early termination of a CAE produces effects only
once the conditions of art. 9 n.º 2-3, art. 10 n.º 4 and art. 14 hold and the termination agreement is concluded. -/
def terminationEffective (art9Conditions art10n4 art14 agreementConcluded : Bool) : Bool :=
  art9Conditions && art10n4 && art14 && agreementConcluded

/-- Source: DL 240/2004 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Default interest rate on late CMEC payments:
the higher of the supplementary legal commercial rate and the rate of art. 5 n.º 4 b) (milli-percent). -/
def defaultInterestRate (legalCommercial art5n4b : Int) : Int := max legalCommercial art5n4b

/-- Source: DL 240/2004 [decreto] art. 2 n.º 4 (vigor 1900-01-01). A producer may be obliged to hand back all or part
of the remaining compensation when (a) its production licence is lost, (b) it wilfully breaches the termination
agreement and neither cures within 60 days of notification nor shows it started the necessary steps in that
period, or (c) it is declared insolvent. -/
def clawbackTrigger (licenceLost wilfulBreach insolvent : Bool) (daysSinceNotification : Nat)
    (breachCured startedSteps : Bool) : Bool :=
  licenceLost
    || (wilfulBreach && !breachCured && (60 < daysSinceNotification) && !startedSteps)
    || insolvent

/-! ### Art. 3 -/

/-- Source: DL 240/2004 [decreto] art. 3 n.º 1 (vigor 2004-12-28). Gross compensation for one power station:
CAE value at termination minus (expected market revenue minus variable operating charges). -/
def grossCompensation (caeValue marketRevenue variableCharges : Int) : Int :=
  caeValue - (marketRevenue - variableCharges)

/-- Classification of a CMEC amount by sign. -/
inductive CmecSign | positive | negative | zero
  deriving DecidableEq, Repr

/-- Source: DL 240/2004 [decreto] art. 3 n.º 3 (vigor 2004-12-28). Amounts due to the producer are positive CMEC;
amounts due by the producer to the RNT concessionaire are negative CMEC. -/
def cmecSign (amount : Int) : CmecSign :=
  if 0 < amount then .positive else if amount < 0 then .negative else .zero

/-- Source: DL 240/2004 [decreto] art. 3 n.º 4 (vigor 2004-12-28). Global gross CMEC of a producer: the positive and
negative amounts of its CAE are always netted at termination. -/
def globalGrossCmec (perCae : List Int) : Int := perCae.foldl (· + ·) 0

/-- Source: DL 240/2004 [decreto] art. 3 n.º 6 d) (vigor 2004-12-28). Years of annual adjustments: the shorter of the
activity period under the CAE and the period until early declassification, capped at 10 years after termination. -/
def adjustmentYears (activityPeriodYears yearsUntilDeclassification : Nat) : Nat :=
  min (min activityPeriodYears yearsUntilDeclassification) 10

/-- Source: DL 240/2004 [decreto] art. 3 n.º 7 (vigor 2004-12-28). A final adjustment (period II) exists exactly when the
CAE's activity period ends more than 10 years after early termination. -/
def hasFinalAdjustment (activityPeriodYears : Nat) : Bool := 10 < activityPeriodYears

/-- Source: DL 240/2004 [decreto] art. 3 n.º 7 a) (vigor 2004-12-28). Final adjustment: period-II compensation at
termination minus period-II compensation recomputed at the end of year 10 (no retroactive effect). -/
def finalAdjustment (activityPeriodYears : Nat) (periodIIAtTermination periodIIAtYear10 : Int) : Int :=
  if hasFinalAdjustment activityPeriodYears then periodIIAtTermination - periodIIAtYear10 else 0

/-- Without a final adjustment the 10-year cap on annual adjustments never bites unless declassification came
first; with one, annual adjustments run exactly 10 years unless declassification is earlier. -/
theorem final_adjustment_iff_cap_binds (act decl : Nat) (h : decl ≥ 10) :
    hasFinalAdjustment act = true ↔ adjustmentYears act decl = 10 ∧ 10 < act := by
  unfold hasFinalAdjustment adjustmentYears
  simp only [decide_eq_true_eq]
  omega

theorem adjustmentYears_le_ten (a d : Nat) : adjustmentYears a d ≤ 10 := by
  unfold adjustmentYears; omega

theorem finalAdjustment_zero_when_short (act : Nat) (h : act ≤ 10) (x y : Int) :
    finalAdjustment act x y = 0 := by
  unfold finalAdjustment hasFinalAdjustment
  simp; omega

/-! ### Art. 5 -/

/-- Source: DL 240/2004 [decreto] art. 5 n.º 4 b) (vigor 1900-01-01). Int on outstanding positive CMEC in the fixed
instalment: the lowest of (i) the cost-of-capital rate, (ii) the securitisation rate and (iv) the rate approved by
portaria; but once a securitisation is concluded its rate applies for the whole securitisation (iii). -/
def fixedPortionRate (costOfCapital : Int) (securitisationRate approvedRate : Option Int)
    (securitised : Bool) : Int :=
  match securitised, securitisationRate with
  | true, some s => s
  | _, _ =>
    let a := match approvedRate with | some r => min costOfCapital r | none => costOfCapital
    a

/-- Source: DL 240/2004 [decreto] art. 5 n.º 4 b) (vigor 1900-01-01). Reading "menor": pure minimum of the available
rates, ignoring the displacement rule of subalínea iii). -/
def fixedPortionRateMinReading (costOfCapital : Int) (securitisationRate approvedRate : Option Int) : Int :=
  let a := match securitisationRate with | some s => min costOfCapital s | none => costOfCapital
  match approvedRate with | some r => min a r | none => a

/-- The two readings of art. 5 n.º 4 b) differ: a securitisation rate above the cost of capital is applied under
iii) but would lose under the plain minimum. -/
theorem securitisation_rate_can_exceed_minimum :
    ∃ c s, fixedPortionRate c (some s) none true ≠ fixedPortionRateMinReading c (some s) none := by
  refine ⟨5000, 6000, ?_⟩
  decide

/-- Without securitisation the two readings coincide. -/
theorem readings_agree_unsecuritised (c : Int) (r : Option Int) :
    fixedPortionRate c none r false = fixedPortionRateMinReading c none r := by
  cases r <;> simp [fixedPortionRate, fixedPortionRateMinReading]

/-- Source: DL 240/2004 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Reverted amounts (negative CMEC, negative
adjustments, interest, clawbacks) may never be netted against the fixed or adjustment instalments: the amount
passed to consumers' tariff reduction is the sum of reversions alone. -/
def reversionToTariff (reversions : List Int) : Int := reversions.foldl (· + ·) 0

/-- Source: DL 240/2004 [decreto] art. 5 n.º 7 (vigor 1900-01-01). ERSE must revise the fixed instalment by the 5th
business day after completion of a securitisation (`completion` on the business-day timeline) and collection of the
new value starts from the 20th business day after it. Returns `true` when both dates respect the statute. -/
def securitisationRevisionOk (completion revisionDay collectionStart : Nat) : Bool :=
  withinDays completion revisionDay 5 && (completion + 20 ≤ collectionStart)

/-- Source: DL 240/2004 [decreto] art. 5 n.º 8 (vigor 1900-01-01). The instalments are charged from the early
termination until the originally foreseen end of the CAE with the longest term of the producer (days since an
epoch; `d` is the date being tested). -/
def inChargingPeriod (termination longestCaeEnd d : Nat) : Bool := termination ≤ d && d ≤ longestCaeEnd

/-- Source: DL 240/2004 [decreto] art. 5 n.º 11 (vigor 1900-01-01). RNT concessionaire and distributors must give
ERSE the contracted-power estimate at least 90 days before year end. -/
def powerEstimateOnTime (yearEnd submission : Nat) : Bool := submission + 90 ≤ yearEnd

/-! ### Art. 6 -/

/-- Source: DL 240/2004 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Monthly report to ERSE due on the 3rd business day of
the month (`monthStart` = business-day index of the month's first business day, itself day 1). -/
def monthlyReportOnTime (monthStart reportDay : Nat) : Bool := reportDay ≤ monthStart + 2

/-- Source: DL 240/2004 [decreto] art. 6 n.º 3 (vigor 1900-01-01). ERSE must notify the RNT concessionaire and
producers on the 3rd business day after receiving the information. -/
def ersenotificationOnTime (received notified : Nat) : Bool := withinDays received notified 3

/-- Source: DL 240/2004 [decreto] art. 6 n.º 4 a) (vigor 1900-01-01). RNT concessionaire invoices the next entity in
the chain on the business day after receiving the producer's invoice. -/
def rntInvoiceOnTime (producerInvoiceReceived rntInvoice : Nat) : Bool := rntInvoice ≤ producerInvoiceReceived + 1

/-- Source: DL 240/2004 [decreto] art. 6 n.º 4 b) (vigor 1900-01-01). Collection within 8 business days of the
invoice and delivery to the producer on the business day after collection. -/
def rntCollectionAndDeliveryOk (invoice collection delivery : Nat) : Bool :=
  withinDays invoice collection 8 && delivery ≤ collection + 1

/-- Source: DL 240/2004 [decreto] art. 6 n.º 5 (vigor 1900-01-01). Distributors and suppliers pay the RNT
concessionaire within 8 business days of receiving the invoice. -/
def distributorPaymentOnTime (invoiceReceived payment : Nat) : Bool := withinDays invoiceReceived payment 8

/-- Source: DL 240/2004 [decreto] art. 6 n.º 6 (vigor 1900-01-01). Suppliers' guarantee must cover the payment
obligations for a period of at least 60 days. -/
def guaranteeSufficient (coveredDays : Nat) : Bool := 60 ≤ coveredDays

/-- Source: DL 240/2004 [decreto] art. 6 n.º 12 (vigor 1900-01-01). On insolvency of a billing-chain entity, DGGE
hears ERSE within 10 days and adopts measures within 30 days. -/
def insolvencyMeasuresOnTime (insolvencyDay hearingDay measuresDay : Nat) : Bool :=
  withinDays insolvencyDay hearingDay 10 && withinDays insolvencyDay measuresDay 30

/-- The ERSE report (3rd business day) is the first link: a producer's invoice cannot be due earlier than the
report plus the ERSE notification, so a chain meeting all limits ends at most 3+3+1+8+1 business days after month
start. -/
theorem chain_bound (monthStart report notified rntInv coll deliv : Nat)
    (h1 : monthlyReportOnTime monthStart report = true) (h2 : ersenotificationOnTime report notified = true)
    (h3 : rntInvoiceOnTime notified rntInv = true) (h4 : rntCollectionAndDeliveryOk rntInv coll deliv = true) :
    deliv ≤ monthStart + 2 + 3 + 1 + 8 + 1 := by
  simp [monthlyReportOnTime, ersenotificationOnTime, rntInvoiceOnTime, rntCollectionAndDeliveryOk, withinDays] at *
  omega

/-! ### Art. 9 -/

/-- Source: DL 240/2004 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Termination agreements must be concluded within 30
days of entry into force of the decree-law. -/
def agreementOnTime (entryIntoForce concluded : Nat) : Bool := withinDays entryIntoForce concluded 30

/-- Source: DL 240/2004 [decreto] art. 9 n.º 3 (vigor 1900-01-01). With a gap between the agreement and the
termination, the termination also depends on ministerial approval of the addendum (art. 10 n.º 2). -/
def terminationConditionMet (gapBetweenAgreementAndTermination addendumApproved : Bool) : Bool :=
  !gapBetweenAgreementAndTermination || addendumApproved

/-! ### Art. 11 -/

/-- Source: DL 240/2004 [decreto] art. 11 n.º 2 (vigor 2004-12-28). DGGE determines annual adjustments within 45 days
after year end. -/
def dggeAdjustmentOnTime (yearEnd determined : Nat) : Bool := withinDays yearEnd determined 45

/-- Source: DL 240/2004 [decreto] art. 11 n.º 5 (vigor 2004-12-28). If comparison with the reference station shows a
positive difference the producer does not justify, the adjustment is reduced by the whole difference (which may
turn it negative). -/
def adjustmentAfterComparison (adjustment difference : Int) (justified : Bool) : Int :=
  if 0 < difference && !justified then adjustment - difference else adjustment

/-- Source: DL 240/2004 [decreto] art. 11 n.º 6 (vigor 2004-12-28). Producer answers DGGE's written request within
10 days. -/
def producerReplyOnTime (request reply : Nat) : Bool := withinDays request reply 10

/-- Source: DL 240/2004 [decreto] art. 11 n.º 7 and 9 (vigor 2004-12-28). Homologation must be given within 15 days
of submission; silence for 15 days is tacit approval. `homologationDay = none` means no decision. -/
def homologated (submission today : Nat) (homologationDay : Option Nat) : Bool :=
  match homologationDay with
  | some h => h ≤ submission + 15
  | none => submission + 15 < today

/-- Source: DL 240/2004 [decreto] art. 11 n.º 8 (vigor 2004-12-28). A positive adjustment is passed to ERSE within 90
days after year end, to be charged in the parcela de acerto over the following 12 months. -/
def positiveAdjustmentReportOnTime (yearEnd reported : Nat) : Bool := withinDays yearEnd reported 90

/-- Source: DL 240/2004 [decreto] art. 11 n.º 10 (vigor 2004-12-28). Producer pays a negative adjustment within 90
business days of homologation; the reversion in the tariff starts in the 7th month of the following year. -/
def negativeAdjustmentPaymentOnTime (homologation payment : Nat) : Bool := withinDays homologation payment 90

/-- Source: DL 240/2004 [decreto] art. 11 n.º 10 (vigor 2004-12-28). Month (1-12) of the year following the
adjustment year in which the tariff reversion of a negative adjustment begins. -/
def reversionStartMonth : Nat := 7

/-- A justified difference leaves the adjustment unchanged; an unjustified positive one lowers it. -/
theorem comparison_never_increases (a d : Int) (j : Bool) : adjustmentAfterComparison a d j ≤ a := by
  unfold adjustmentAfterComparison
  by_cases h : (0 < d && !j) = true
  · simp at h; simp [h.1, h.2]; omega
  · simp [h]

/-- Tacit approval: a decision at day 15 is on time, and silence only counts after day 15. -/
theorem tacit_approval_boundary (s : Nat) :
    homologated s (s + 15) none = false ∧ homologated s (s + 16) none = true := by
  simp [homologated]

/-! ### Art. 12 -/

/-- Source: DL 240/2004 [decreto] art. 12 n.º 1 (vigor 2004-12-28). RNT concessionaire confirms within 30 days after
year end that the instalments fixed by ERSE match those received. -/
def rntConfirmationOnTime (yearEnd confirmation : Nat) : Bool := withinDays yearEnd confirmation 30

/-- Source: DL 240/2004 [decreto] art. 12 n.º 2 (vigor 2004-12-28). ERSE determines the reconciliation charges within 30
days after the deadline of the previous number (so by day 60 after year end). -/
def ersePlacementOnTime (yearEnd determined : Nat) : Bool := withinDays (yearEnd + 30) determined 30

/-- Source: DL 240/2004 [decreto] art. 12 n.º 4 (vigor 2004-12-28). On a mismatch the instalment is revised so that,
over the next 12 months, the collection variation is compensated in full plus interest. Returns the amount to
recover per month (variation plus interest, exact, in cents; interest in milli-percent of the variation). -/
def monthlyReconciliation (variation : Int) (interestRate : Int) : Int :=
  (variation * (100000 + interestRate)) / 12

/-- Source: DL 240/2004 [decreto] art. 12 n.º 5 (vigor 2004-12-28). ERSE revises the UGS tariff within 30 days after
the determination of n.º 2, with no refund or set-off of amounts already paid to the producer. -/
def ersePlacementRevisionOnTime (determined revised : Nat) : Bool := withinDays determined revised 30

/-- With the three 30-day limits the revision comes at most 90 days after year end. -/
theorem reconciliation_chain (yearEnd conf det rev : Nat) (h1 : rntConfirmationOnTime yearEnd conf = true)
    (h2 : conf ≤ yearEnd + 30) (h3 : ersePlacementOnTime yearEnd det = true)
    (h4 : ersePlacementRevisionOnTime det rev = true) : rev ≤ yearEnd + 90 := by
  simp [rntConfirmationOnTime, ersePlacementOnTime, ersePlacementRevisionOnTime, withinDays] at *
  omega

/-! ### Art. 13 -/

/-- Source: DL 240/2004 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Fixed future inflation rate used to adjust the
Anexo VI maxima, in milli-percent per year (2 %). The updated cap itself is an input below. -/
def capInflationRate : Int := 2000

/-- Source: DL 240/2004 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Global CMEC value for the cap test: present value
of fixed charges (art. 5 n.º 4) plus aggregate positive annual and final adjustments minus aggregate negative ones
(all already updated to the termination date; default interest excluded). -/
def globalCmecValue (fixedChargesPV positiveAdj negativeAdj : Int) : Int :=
  fixedChargesPV + positiveAdj - negativeAdj

/-- Source: DL 240/2004 [decreto] art. 13 n.º 3 (vigor 1900-01-01). DGGE's yearly check that the global CMEC value does not
exceed the maximum compensation. -/
def withinCap (global cap : Int) : Bool := global ≤ cap

/-- Source: DL 240/2004 [decreto] art. 13 n.º 5 (vigor 1900-01-01). Compensation is due only up to the cap; the excess
is carried to be offset against later negative adjustments. -/
def compensationDue (global cap : Int) : Int := min global cap

/-- Source: DL 240/2004 [decreto] art. 13 n.º 5 (vigor 1900-01-01). Excess over the cap. -/
def excessOverCap (global cap : Int) : Int := max 0 (global - cap)

/-- Source: DL 240/2004 [decreto] art. 13 n.º 6 (vigor 1900-01-01). For a producer with several CAE the cap is the sum of
the individual caps and the test uses the net total of positive and negative adjustments across them. -/
def aggregateCap (caps : List Int) : Int := caps.foldl (· + ·) 0

/-- Source: DL 240/2004 [decreto] art. 13 n.º 7 (vigor 1900-01-01). The cap does not reduce payment of the art. 5 n.º 4
fixed charges; it only bounds the parcela de acerto, and only while the fixed charges are below the cap. -/
def acertoRoom (fixedCharges cap : Int) : Int := if fixedCharges < cap then cap - fixedCharges else 0

theorem due_le_cap (g c : Int) : compensationDue g c ≤ c := by
  unfold compensationDue; omega

theorem due_plus_excess (g c : Int) : compensationDue g c + excessOverCap g c = g := by
  unfold compensationDue excessOverCap; omega

theorem withinCap_iff_no_excess (g c : Int) : withinCap g c = true ↔ excessOverCap g c = 0 := by
  unfold withinCap excessOverCap; simp; omega

/-- Fixed charges plus the room for the parcela de acerto never exceed the cap unless the fixed charges alone do. -/
theorem acertoRoom_bound (f c : Int) : f + acertoRoom f c ≤ max f c := by
  unfold acertoRoom; split <;> omega

/-! ### Anexo I art. 3 -/

/-- Source: DL 240/2004 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Monthly fixed instalment = (annual fixed instalment +
annual adjustment A_i)/12. Exact in twelfths of a cent: the statute states no rounding, so the numerator is
returned (12 times the monthly value). -/
def monthlyFixedInstalmentTwelfths (annualFixed annualAdjustment : Int) : Int :=
  annualFixed + annualAdjustment

/-- Source: DL 240/2004 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Same, as floor division by 12 (no rounding rule in
the text). -/
def monthlyFixedInstalmentFloor (annualFixed annualAdjustment : Int) : Int :=
  (annualFixed + annualAdjustment) / 12

/-- A negative annual adjustment (art. 5 n.º 4 c) lowers the monthly instalment one-for-one in twelfths. -/
theorem monthly_mono_in_adjustment (f a b : Int) (h : a ≤ b) :
    monthlyFixedInstalmentFloor f a ≤ monthlyFixedInstalmentFloor f b := by
  unfold monthlyFixedInstalmentFloor; omega

end Law.Acts.DL_240_2004.P001
