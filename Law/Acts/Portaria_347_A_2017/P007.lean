import Law.Common

/-!
# Portaria 347-A/2017 (apoios imediatos — incêndios de 15 de outubro de 2017), batch 007

## Articles formalized
* [decreto] 1: the scope list and the headline periods/rates of the contribution regimes (6 + ≤ 6 months total
  exemption, 50 % for 3 years, 6 months of deferral), checked against art. 33.
* [decreto] 4 n.º 3: the 5-day deadline for the IEFP programme regulation (n.º 1-2 are competence only).
* [decreto] 7: the 30-day application window at an IEFP centre in an Anexo I concelho; decision in 15 working days.
* [decreto] 8: the no-dismissal undertaking (incentive duration + equal period, except dismissal for cause), the n.º 2
  obligations, the 10-working-day return of the termo de aceitação under pain of lapse (unless motivo atendível).
* [decreto] 9: the features of the plano de qualificação extraordinário and the exceptional 10-trainee minimum.
* [decreto] 10: the monthly incentive per worker (gross normal pay minus the employer contribution, capped at
  2 × RMMG), the separately capped Christmas component, food and transport (15 % IAS) support, duration 3 months +
  at most 3 months of extension.
* [decreto] 11: the payment schedule (first instalment ≤ 10 working days after receipt, then by day 15 of the 2nd and
  3rd calendar months), the 2017 Christmas top-up, three equal instalments on extension, settlement month.
* [decreto] 13: insured employers must report the claim; refund of the support to the extent of the insurer's payment;
  5-working-day notice.
* [decreto] 15, 19: eligibility for training / active employment measures; three-year duration.
* [decreto] 17: the training grant `Vbp = Nhf × IAS × 12 / (52 × 30)`, capped at the IAS.
* [decreto] 20, 21: the adaptations of Contrato-Emprego and Estágios Profissionais (20 % increases, 90 % floor of the
  IEFP share of the bolsa) and their access requirements.
* [decreto] 25, 27: the eventual subsidy caps (IAS per household member, 2 IAS on authorized exception, 12 months of
  maintenance) and the farmers' single subsidy capped at 2,5 IAS.
* [decreto] 30: accounts within 60 days of payment, with original documents.
* [decreto] 33, 42, 43, 47, 48, 51: the contribution regimes: months covered, eligible hires (3 years), the
  cumulative conditions (headcount above the 12-month average), repayment of deferred contributions (from July 2018,
  ≤ 12 equal monthly instalments), filing deadlines and the late-filing rule, the 30-day decision, and the interest
  waiver after refusal.

## Modelling choices and readings
* Entry into force: the day after publication (art. 55 n.º 1, read in this session; publication 2017-11-13 per the
  DB header) = 2017-11-14 (`entryIntoForce`).
* Calendar-day periods ("no prazo de N dias após X") end on X + N; CPA counting rules are not applied.
  Working-day periods are taken as an elapsed working-day count (an input), since holidays are not modelled.
* Months are indexed as `year × 12 + (month − 1)`.
* Money in cents (`Int`); the employer contribution rate (not stated in the portaria) is a `Rate` parameter in
  milli-percent and applied with truncating division. RMMG, IAS, the public-service food allowance and the base
  amounts of Portarias 34/2017 and 131/2017 are parameters.
* 10 n.º 1: the cap "por trabalhador" applies to each worker's net amount; the total is the sum of capped amounts.
* 13 n.º 2 "na proporção da prestação que seja satisfeita pela seguradora": read as a refund equal to the insurer's
  payment, up to the support received. (A pro-rata reading would need the insured value, which the text does not
  name.)
* 20 n.º 1 b): the 20 % increase is added on top of the other increases of art. 10 of Portaria 34/2017, which are an
  input in cents ("cumuláveis").
* 25: the amount is fixed case by case (n.º 1); the model checks it against the caps.
* 27 n.º 5 refers to the final part of art. 23 n.º 4 ("desde que não sejam financiados por outros apoios"), read in
  this session and encoded locally (`farmerNotOtherwiseFunded`).
* 48 n.º 2: late filing → effects from the month after filing, for the remaining months of the legal period.

## Notes (not findings)
* Art. 1 n.º 1 c)-e) and art. 33 agree: November 2017–April 2018 is exactly six months (`exemption_window_six_months`,
  `deferral_window_six_months`); the extension "até ao máximo de igual período" gives at most 12 months.
* Art. 19 n.º 2 gives three years of vigência; art. 55 n.º 3 (outside this batch, read in this session) limits
  applications "para efeitos do disposto no n.º 2 do artigo 19.º" to those filed until the end of July 2020, i.e.
  before the third anniversary of entry into force (`applications_close_before_three_years`). Art. 55 n.º 3 is the
  explicit specific rule, so this is not a conflict.
* Under 48 n.º 2, a late request for the total exemption or the deferral filed in April 2018 or later produces no
  months of effect (`late_filing_april_gives_nothing`): the "remanescente" is empty. This follows from the text.
* Art. 17: the formula reaches the IAS cap at exactly 130 hours a month (`grant_at_130h_is_ias`); below that the cap
  never binds (`grant_cap_idle_up_to_130h`).
* Art. 17 n.º 1 says "ações de formação previstas no n.º 1 do artigo anterior"; art. 16 n.º 1 (read) describes the
  offer for the art. 15 unemployed, so the reference works.

## Findings
None.

## Left out
* The Anexo I list of concelhos (membership is a `Bool` input); the contents of Portarias 34/2017, 60-A/2015,
  131/2017 and 199/2015, DL 213/2012 art. 8 and the LOE Christmas-pay regimes (all parameters or inputs).
-/

namespace Law.Acts.Portaria_347_A_2017.P007

open Law

/-! ## Calendar helpers -/

/-- Month index `year × 12 + (month − 1)`. -/
def mIdx (y m : Nat) : Nat := y * 12 + (m - 1)

/-- Month index of a date. -/
def Date.mi (t : Date) : Nat := mIdx t.y t.m

/-- Day `d` of the month with index `i`. -/
def ofMIdx (i d : Nat) : Date := ⟨i / 12, i % 12 + 1, d⟩

/-- Source: Portaria 347-A/2017 [decreto] art. 55 n.º 1 (vigor 2019-10-25). Entry into force the day after publication
(2017-11-13). -/
def entryIntoForce : Date := ⟨2017, 11, 14⟩

/-- Source: Portaria 347-A/2017 [decreto] art. 55 n.º 3 (vigor 2019-10-25). Last day for applications under section IV
of chapter II ("final de julho de 2020"). -/
def sectionIVApplicationsEnd : Date := ⟨2020, 7, 31⟩

/-! ## Art. 1 — scope and headline periods -/

/-- The five immediate supports listed in art. 1 n.º 1. -/
inductive Support
  | employmentTraining      -- a)
  | eventualSubsidy         -- b)
  | totalExemption          -- c)
  | partialExemption        -- d)
  | tourismDeferral         -- e)
  deriving DecidableEq, Repr

/-- Source: Portaria 347-A/2017 [decreto] art. 1 n.º 1 c) (vigor 1900-01-01). Total exemption: six months, extendable
after evaluation by at most an equal period. -/
def totalExemptionMaxMonths (extended : Bool) (extraMonths : Nat) : Nat :=
  6 + (if extended then min extraMonths 6 else 0)

/-- Source: Portaria 347-A/2017 [decreto] art. 1 n.º 1 d) (vigor 1900-01-01). Partial exemption: 50 % of the employer's
contribution rate (rate in milli-percent) for three years (36 months). -/
def partialExemptionRate (employerRate : Rate) : Rate := employerRate / 2

/-- Source: Portaria 347-A/2017 [decreto] art. 1 n.º 1 d) (vigor 1900-01-01). Duration of the partial exemption in
months. -/
def partialExemptionMonths : Nat := 3 * 12

/-- Source: Portaria 347-A/2017 [decreto] art. 1 n.º 1 e) (vigor 1900-01-01). Deferral period for tourism firms
indirectly affected, in months. -/
def tourismDeferralMonths : Nat := 6

/-- Source: Portaria 347-A/2017 [decreto] art. 1 n.º 2 (vigor 1900-01-01). Covered persons: directly or indirectly
affected by the fires of 15 October 2017, as each support specifies. -/
def coveredByScope (affectedByOct15Fires meetsSupportSpecificTerms : Bool) : Bool :=
  affectedByOct15Fires && meetsSupportSpecificTerms

/-! ## Art. 4 — programme regulation -/

/-- Source: Portaria 347-A/2017 [decreto] art. 4 n.º 3 (vigor 2019-06-08). The IEFP regulation is due within 5 days of
entry into force. -/
def regulationDeadline : Date := entryIntoForce.addDays 5

/-- Source: Portaria 347-A/2017 [decreto] art. 4 n.º 3 (vigor 2019-06-08). Regulation issued in time. -/
def regulationOnTime (issued : Date) : Bool := decide (issued ≤ regulationDeadline)

/-! ## Art. 7 — application for the financial incentive -/

/-- Source: Portaria 347-A/2017 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Last day to apply: 30 days after entry into
force. -/
def incentiveApplicationDeadline : Date := entryIntoForce.addDays 30

/-- Source: Portaria 347-A/2017 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Admissible application: within the window,
filed at an IEFP centre located in an Anexo I concelho. -/
def incentiveApplicationAdmissible (filed : Date) (centreInAnexoI : Bool) : Bool :=
  centreInAnexoI && decide (entryIntoForce ≤ filed) && decide (filed ≤ incentiveApplicationDeadline)

/-- Source: Portaria 347-A/2017 [decreto] art. 7 n.º 2 (vigor 1900-01-01). IEFP decides within 15 working days. -/
def incentiveDecisionInTime (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 15

/-! ## Art. 8 — termo de aceitação -/

/-- Source: Portaria 347-A/2017 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Months during which no dismissal may occur:
the incentive's duration plus an equal period. -/
def noDismissalMonths (incentiveMonths : Nat) : Nat := incentiveMonths + incentiveMonths

/-- Source: Portaria 347-A/2017 [decreto] art. 8 n.º 1 (vigor 1900-01-01). A dismissal in month `k` (counted from the
start of the incentive) breaches the undertaking unless it is for a cause attributable to the worker. -/
def dismissalBreaches (incentiveMonths k : Nat) (causeAttributableToWorker : Bool) : Bool :=
  !causeAttributableToWorker && decide (k < noDismissalMonths incentiveMonths)

/-- Obligations listed in art. 8 n.º 2. -/
structure AcceptanceObligations where
  paysWagesAndArt10n5OnTime : Bool
  paysSocialSecurityOnTime : Bool   -- "quando aplicável"
  socialSecurityApplicable : Bool
  distributedProfits : Bool
  raisedBoardPay : Bool

/-- Source: Portaria 347-A/2017 [decreto] art. 8 n.º 2 (vigor 1900-01-01). All the listed obligations are met. -/
def acceptanceObligationsMet (o : AcceptanceObligations) : Bool :=
  o.paysWagesAndArt10n5OnTime && (!o.socialSecurityApplicable || o.paysSocialSecurityOnTime)
    && !o.distributedProfits && !o.raisedBoardPay

/-- Source: Portaria 347-A/2017 [decreto] art. 8 n.º 3 (vigor 1900-01-01). The approval lapses if the termo is not
returned within 10 working days of receipt, unless there is a motivo atendível. -/
def approvalLapses (returned : Bool) (workingDaysToReturn : Nat) (motivoAtendivel : Bool) : Bool :=
  !motivoAtendivel && (!returned || decide (workingDaysToReturn > 10))

/-! ## Art. 9 — plano de qualificação extraordinário -/

/-- Features of a qualification plan (art. 9 n.º 1-3). -/
structure QualificationPlan where
  inWorkingHoursPreferably : Bool       -- a) ("preferencialmente": a judgment)
  promotesQualification : Bool          -- b)
  snqModality : Bool                    -- c)
  diagnosedByCentroQualifica : Bool     -- n.º 2
  trainerIsIEFPCentre : Bool            -- n.º 3

/-- Source: Portaria 347-A/2017 [decreto] art. 9 n.º 1-3 (vigor 2019-06-08). The plan meets the required features. -/
def planConforms (p : QualificationPlan) : Bool :=
  p.promotesQualification && p.snqModality && p.diagnosedByCentroQualifica && p.trainerIsIEFPCentre

/-- Source: Portaria 347-A/2017 [decreto] art. 9 n.º 5 (vigor 2019-06-08). Exceptionally, a training action under the
plan may run with as few as 10 trainees. -/
def planActionSizeAdmissible (trainees : Nat) : Bool := 10 ≤ trainees

/-! ## Art. 10 — amount and duration of the incentive -/

/-- Employer contribution on an amount (rate in milli-percent, truncating). -/
def employerContribution (rate : Rate) (x : Cents) : Cents := x * rate / 100000

/-- Source: Portaria 347-A/2017 [decreto] art. 10 n.º 1, 4 (vigor 1900-01-01). Monthly incentive per worker: normal
gross pay (the SS contribution base, Christmas pay excluded) minus the employer contribution, capped at 2 × RMMG. -/
def monthlyPerWorker (rate : Rate) (rmmg gross : Cents) : Cents :=
  min (gross - employerContribution rate gross) (2 * rmmg)

/-- Source: Portaria 347-A/2017 [decreto] art. 10 n.º 2-3 (vigor 1900-01-01). Christmas component per worker (amount
due under the worker's LOE regime, an input), net of the employer contribution, capped at 2 × RMMG. -/
def christmasPerWorker (rate : Rate) (rmmg christmasDue : Cents) : Cents :=
  min (christmasDue - employerContribution rate christmasDue) (2 * rmmg)

/-- Per-worker data for the incentive. -/
structure Worker where
  gross : Cents
  christmasDue : Cents
  inQualificationPlan : Bool

/-- Source: Portaria 347-A/2017 [decreto] art. 10 n.º 5 (vigor 1900-01-01). Food support (public-service amount) for
every worker, plus transport of 15 % of the IAS for workers in the qualification plan (15 % = 15000 milli-percent). -/
def foodAndTransport (foodPublic ias : Cents) (w : Worker) : Cents :=
  foodPublic + (if w.inQualificationPlan then ias * 15000 / 100000 else 0)

/-- Source: Portaria 347-A/2017 [decreto] art. 10 n.º 1, 5, 6 (vigor 1900-01-01). Monthly incentive for the employer:
sum over the workers (including board members in the general employee scheme) of the capped amount plus food and
transport. -/
def monthlyIncentive (rate : Rate) (rmmg foodPublic ias : Cents) (ws : List Worker) : Cents :=
  (ws.map fun w => monthlyPerWorker rate rmmg w.gross + foodAndTransport foodPublic ias w).foldr (· + ·) 0

/-- Source: Portaria 347-A/2017 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Christmas top-up for the employer. -/
def christmasIncentive (rate : Rate) (rmmg : Cents) (ws : List Worker) : Cents :=
  (ws.map fun w => christmasPerWorker rate rmmg w.christmasDue).foldr (· + ·) 0

/-- Source: Portaria 347-A/2017 [decreto] art. 10 n.º 7-8 (vigor 1900-01-01). Duration: three months, plus an extension
of at most three months on a reasoned request once the need (art. 5 n.º 2) is verified to persist. -/
def incentiveMonths (reasonedRequest needPersists : Bool) (extensionAsked : Nat) : Nat :=
  3 + (if reasonedRequest && needPersists then min extensionAsked 3 else 0)

/-- Source: Portaria 347-A/2017 [decreto] art. 10 n.º 9 (vigor 1900-01-01). Grant conditional on legal, contractual and
portaria obligations being met. -/
def incentiveGrantable (obligationsMet : Bool) : Bool := obligationsMet

/-! ## Art. 11 — payment -/

/-- Source: Portaria 347-A/2017 [decreto] art. 11 n.º 1 (vigor 1900-01-01). First instalment within 10 working days of
receipt of the termo. -/
def firstInstalmentOnTime (workingDaysAfterReceipt : Nat) : Bool := workingDaysAfterReceipt ≤ 10

/-- Source: Portaria 347-A/2017 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Deadline of the `k`-th instalment
(`k` = 2 or 3): day 15 of the `k`-th calendar month after receipt of the termo. -/
def laterInstalmentDeadline (receipt : Date) (k : Nat) : Date := ofMIdx (Date.mi receipt + k) 15

/-- Source: Portaria 347-A/2017 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Instalments 2 and 3 are due only on proof of
payment of the previous month(s)' wages. -/
def laterInstalmentPayable (proofOfWagesPaid : Bool) : Bool := proofOfWagesPaid

/-- Source: Portaria 347-A/2017 [decreto] art. 11 n.º 1-2 (vigor 1900-01-01). First instalment: one month's incentive
plus the 2017 Christmas component. -/
def firstInstalment (monthly christmas2017 : Cents) : Cents := monthly + christmas2017

/-- Source: Portaria 347-A/2017 [decreto] art. 11 n.º 4 (vigor 1900-01-01). On extension, the total is paid in three
equal instalments, the first within 10 working days of the IEFP decision. -/
def extensionInstalment (extensionTotal : Cents) : Cents := extensionTotal / 3

/-- Source: Portaria 347-A/2017 [decreto] art. 11 n.º 5-6 (vigor 1900-01-01). Settlement month: the calendar month
after the last payment. -/
def settlementMonth (lastPayment : Date) : Nat := Date.mi lastPayment + 1

/-! ## Art. 13 — insurance -/

/-- Source: Portaria 347-A/2017 [decreto] art. 13 n.º 1 (vigor 1900-01-01). An employer with fire cover for the same
purpose qualifies only if it reported the claim to its insurer. -/
def insuranceConditionMet (hasSamePurposeFireCover reportedClaim : Bool) : Bool :=
  !hasSamePurposeFireCover || reportedClaim

/-- Source: Portaria 347-A/2017 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Refund to the IEFP: the insurer's payment,
up to the support received. -/
def insuranceRefund (supportReceived insurerPaid : Cents) : Cents :=
  max 0 (min supportReceived insurerPaid)

/-- Source: Portaria 347-A/2017 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Receipt of the insurer's payment notified
within 5 working days. -/
def insurerReceiptNotifiedInTime (workingDays : Nat) : Bool := workingDays ≤ 5

/-! ## Art. 15, 19 — training and active employment measures -/

/-- Source: Portaria 347-A/2017 [decreto] art. 15 n.º 1-2 (vigor 2019-06-08). Access to training: unemployed because of
the fires, or resident in an Anexo I concelho; includes persons already in a course at entry into force. -/
def trainingEligible (unemployedByFires residentAnexoI : Bool) : Bool :=
  unemployedByFires || residentAnexoI

/-- Source: Portaria 347-A/2017 [decreto] art. 15 n.º 3 (vigor 2019-06-08). Duration of the training supports, in
months. -/
def trainingSupportMonths : Nat := 3 * 12

/-- Source: Portaria 347-A/2017 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Exceptional eligibility under active
employment measures: employers with seat or establishment in an Anexo I concelho, and unemployed affected by the
fires. -/
def activeMeasuresEmployerEligible (seatOrEstablishmentAnexoI : Bool) : Bool := seatOrEstablishmentAnexoI

/-- Source: Portaria 347-A/2017 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Vigência of the section IV supports: three
years from entry into force (end, exclusive). -/
def activeMeasuresEnd : Date := ⟨2020, 11, 14⟩

/-! ## Art. 17 — training grant -/

/-- Source: Portaria 347-A/2017 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Formula `Nhf × Vb × 12 / (52 × 30)` with
`Vb` = 100 % of the IAS (cents, truncating). -/
def grantFormula (ias hours : Nat) : Nat := hours * ias * 12 / (52 * 30)

/-- Source: Portaria 347-A/2017 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Monthly training grant for the unemployed
in the art. 16 n.º 1 courses: the formula, capped at the IAS. -/
def trainingGrant (ias hours : Nat) : Nat := min (grantFormula ias hours) ias

/-! ## Art. 20, 21 — Contrato-Emprego and Estágios Profissionais -/

/-- Source: Portaria 347-A/2017 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Requirements: job located in an Anexo I
concelho, contract with a person unemployed because of the fires (or resident in an affected concelho) registered with
the IEFP. -/
def contratoEmpregoAdapted (jobInAnexoI unemployedByFiresOrResident registeredIEFP : Bool) : Bool :=
  jobInAnexoI && unemployedByFiresOrResident && registeredIEFP

/-- Source: Portaria 347-A/2017 [decreto] art. 20 n.º 1 b) (vigor 1900-01-01). Support: the art. 10 n.º 1 base of
Portaria 34/2017 increased by 20 %, cumulative with the other increases (an input). -/
def contratoEmpregoSupport (base otherIncreases : Cents) : Cents :=
  base + base * 20 / 100 + otherIncreases

/-- Source: Portaria 347-A/2017 [decreto] art. 21 n.º 2 (vigor 2019-06-08). Requirements: internship project in an
Anexo I concelho, intern unemployed because of the fires or resident in an affected concelho, registered with the
IEFP (n.º 3: also applies to inserção internships for persons with disabilities). -/
def estagioAdapted (projectInAnexoI unemployedByFiresOrResident registeredIEFP : Bool) : Bool :=
  projectInAnexoI && unemployedByFiresOrResident && registeredIEFP

/-- Source: Portaria 347-A/2017 [decreto] art. 21 n.º 1 b) (vigor 2019-06-08). IEFP share of the bolsa: 90 % (milli-
percent), unless the Portaria 131/2017 increase gives more. -/
def estagioBolsaShare (increasedShare : Rate) : Rate := max 90000 increasedShare

/-- Source: Portaria 347-A/2017 [decreto] art. 21 n.º 1 d) (vigor 2019-06-08). Employment prize increased by 20 %. -/
def estagioPrize (basePrize : Cents) : Cents := basePrize + basePrize * 20 / 100

/-! ## Art. 25, 27 — eventual subsidies -/

/-- Source: Portaria 347-A/2017 [decreto] art. 25 n.º 2-3 (vigor 1900-01-01). Cap: one IAS per household member, or
two IAS per member in a documented case authorized by the head of the service. -/
def subsidyCap (ias : Cents) (members : Nat) (documentedAndAuthorized : Bool) : Cents :=
  (if documentedAndAuthorized then 2 else 1) * ias * members

/-- Source: Portaria 347-A/2017 [decreto] art. 25 n.º 1-4 (vigor 1900-01-01). A case-by-case amount is admissible if
within the cap; a maintenance subsidy lasts at most twelve months after the first grant. -/
def subsidyAdmissible (ias amount : Cents) (members : Nat) (documentedAndAuthorized : Bool)
    (maintenanceMonths : Nat) : Bool :=
  decide (0 ≤ amount) && decide (amount ≤ subsidyCap ias members documentedAndAuthorized)
    && decide (maintenanceMonths ≤ 12)

/-- Source: Portaria 347-A/2017 [decreto] art. 23 n.º 4 (vigor 1900-01-01). Farmers' subsidies only if not financed by
other supports (the condition art. 27 n.º 5 has the DRAP verify). -/
def farmerNotOtherwiseFunded (fundedByOtherSupport : Bool) : Bool := !fundedByOtherSupport

/-- Categories of eligible farm losses (art. 27 n.º 1). -/
inductive FarmLoss
  | animals | perennialCrops | machinery | equipment | supportSpaces
  deriving DecidableEq, Repr

/-- Source: Portaria 347-A/2017 [decreto] art. 27 n.º 1-2, 4-6 (vigor 1900-01-01). Farmers' subsidy: single grant, at
most 2,5 IAS, for DRAP-certified losses in a concelho named in the catastrophe despacho, not financed by other
supports. Returns the payable amount. -/
def farmerSubsidy (ias certifiedNeed : Cents) (inDespachoConcelho certifiedByDRAP fundedByOtherSupport
    alreadyGranted : Bool) : Cents :=
  if inDespachoConcelho && certifiedByDRAP && farmerNotOtherwiseFunded fundedByOtherSupport && !alreadyGranted
  then max 0 (min certifiedNeed (ias * 5 / 2)) else 0

/-! ## Art. 30 — accounts -/

/-- Source: Portaria 347-A/2017 [decreto] art. 30 n.º 1-2 (vigor 1900-01-01). Accounts for the art. 23 n.º 3 subsidies
rendered within 60 days of payment, with original expense and payment documents. -/
def accountsInTime (payment rendered : Date) (withOriginals : Bool) : Bool :=
  withOriginals && decide (rendered ≤ payment.addDays 60)

/-! ## Art. 33 — forms of the contribution regimes -/

/-- Source: Portaria 347-A/2017 [decreto] art. 33 a), c) (vigor 1900-01-01). Remuneration months covered by the total
exemption and by the deferral: November 2017 to April 2018. -/
def coveredMonth (i : Nat) : Bool := decide (mIdx 2017 11 ≤ i) && decide (i ≤ mIdx 2018 4)

/-- Source: Portaria 347-A/2017 [decreto] art. 33 b) (vigor 1900-01-01). Partial dispensation: 50 % of the contributions
(milli-percent rate) for 36 months, for employers hiring workers unemployed directly because of the fires. -/
def partialDispensationRate (rate : Rate) : Rate := rate / 2

/-! ## Art. 42, 43 — partial dispensation -/

/-- Source: Portaria 347-A/2017 [decreto] art. 42 n.º 1-2 (vigor 1900-01-01). Eligible hire: worker unemployed directly
because of the fires in an Anexo I concelho, hired within three years of entry into force (earlier hires already
covered by the support also count). -/
def eligibleHire (unemployedByFiresAnexoI : Bool) (hired : Date) (earlierCovered : Bool) : Bool :=
  unemployedByFiresAnexoI &&
    ((decide (entryIntoForce ≤ hired) && decide (hired < activeMeasuresEnd))
      || (decide (hired < entryIntoForce) && earlierCovered))

/-- Source: Portaria 347-A/2017 [decreto] art. 43 a)-d) (vigor 1900-01-01). Cumulative conditions; d) headcount in the
month of the request strictly above the average of the 12 preceding months (compared as `12 × n > Σ`). -/
def dispensationConditions (registered contribAndTaxRegular wagesInArrears : Bool)
    (headcountNow : Nat) (last12 : List Nat) : Bool :=
  registered && contribAndTaxRegular && !wagesInArrears
    && last12.length == 12 && decide (12 * headcountNow > last12.foldr (· + ·) 0)

/-! ## Art. 47 — deferred payment -/

/-- Source: Portaria 347-A/2017 [decreto] art. 47 n.º 1 (vigor 1900-01-01). Repayment plan: from July 2018, at most 12
equal monthly instalments; returns the month index of the last instalment. -/
def deferralLastMonth (n : Nat) : Nat := mIdx 2018 7 + n - 1

/-- Source: Portaria 347-A/2017 [decreto] art. 47 n.º 1 (vigor 1900-01-01). Plan admissible: 1 to 12 equal instalments
summing to the total due. -/
def deferralPlanOk (total : Cents) (instalments : List Cents) : Bool :=
  0 < instalments.length && instalments.length ≤ 12
    && instalments.all (· == instalments.headD 0) && instalments.foldr (· + ·) 0 == total

/-- Source: Portaria 347-A/2017 [decreto] art. 47 n.º 2-3 (vigor 1900-01-01). ISS notifies in June 2018; the employer
must ask for the instalment agreement within 10 working days of the notification. -/
def agreementRequestInTime (notification : Date) (workingDaysToRequest : Nat) : Bool :=
  decide (Date.mi notification = mIdx 2018 6) && decide (workingDaysToRequest ≤ 10)

/-! ## Art. 48 — request and evidence -/

/-- Regime requested (art. 33 a), b), c)). -/
inductive Regime | totalExemption | partialDispensation | deferral
  deriving DecidableEq, Repr

/-- Source: Portaria 347-A/2017 [decreto] art. 48 n.º 1 (vigor 1900-01-01). Filing deadline: 30 days after entry into
force for a) and c); for b), 15 days after the contract takes effect, or 15 days after entry into force if the hire
was earlier. -/
def filingDeadline : Regime → Date → Date
  | .partialDispensation, contractStart =>
      if contractStart < entryIntoForce then entryIntoForce.addDays 15 else contractStart.addDays 15
  | _, _ => entryIntoForce.addDays 30

/-- Source: Portaria 347-A/2017 [decreto] art. 48 n.º 2 (vigor 1900-01-01). Late filing for a) or c): number of covered
months (Nov 2017–Apr 2018) from the month after filing. -/
def lateEffectMonths (filing : Date) : Nat :=
  6 - min 6 (Date.mi filing + 1 - mIdx 2017 11)

/-- Source: Portaria 347-A/2017 [decreto] art. 48 n.º 1-2 (vigor 1900-01-01). Months of effect of a total exemption or
deferral request: all six if filed in time, else the remainder after the filing month. -/
def effectMonthsAC (filing : Date) : Nat :=
  if filing ≤ filingDeadline .totalExemption filing then 6 else lateEffectMonths filing

/-- Source: Portaria 347-A/2017 [decreto] art. 48 n.º 1 b), 2 (vigor 1900-01-01). Months of partial dispensation: 36 if
filed in time, else what is left of the 36 months (counted from the contract's start month) after the filing
month. -/
def effectMonthsB (contractStart filing : Date) : Nat :=
  if filing ≤ filingDeadline .partialDispensation contractStart then 36
  else 36 - (Date.mi filing + 1 - Date.mi contractStart)

/-- Source: Portaria 347-A/2017 [decreto] art. 48 n.º 4 (vigor 1900-01-01). ISS decides within 30 days of the complete
request. -/
def issDecisionDeadline (completeRequest : Date) : Date := completeRequest.addDays 30

/-! ## Art. 51 — refusal -/

/-- Source: Portaria 347-A/2017 [decreto] art. 51 (vigor 1900-01-01). After refusal of a total exemption or deferral,
no default interest is due if the contributions are regularized within 30 days of notification of the refusal. -/
def defaultInterestDue (r : Regime) (refusalNotified regularized : Date) : Bool :=
  match r with
  | .partialDispensation => true
  | _ => decide (refusalNotified.addDays 30 < regularized)

/-! ## Theorems -/

theorem entry_dates :
    regulationDeadline = ⟨2017, 11, 19⟩ ∧ incentiveApplicationDeadline = ⟨2017, 12, 14⟩ ∧
    filingDeadline .totalExemption ⟨2017, 1, 1⟩ = ⟨2017, 12, 14⟩ := by decide +kernel

/-- Art. 1 c) and art. 33 a): the window November 2017–April 2018 is exactly six months. -/
theorem exemption_window_six_months :
    (((List.range 30).map (fun k => mIdx 2017 1 + k)).filter coveredMonth).length = 6 := by decide

/-- Art. 1 e) and art. 33 c): the deferral window equals the six months announced in art. 1. -/
theorem deferral_window_six_months :
    (((List.range 30).map (fun k => mIdx 2017 1 + k)).filter coveredMonth).length = tourismDeferralMonths := by
  decide

/-- Art. 1 c): the total exemption never exceeds twelve months. -/
theorem total_exemption_at_most_12 (e : Bool) (x : Nat) : totalExemptionMaxMonths e x ≤ 12 := by
  unfold totalExemptionMaxMonths; cases e <;> simp <;> omega

/-- Art. 10 n.º 7-8 and art. 8 n.º 1: the incentive lasts 3 to 6 months, so the no-dismissal period is 6 to 12 months. -/
theorem no_dismissal_bounds (r n : Bool) (x : Nat) :
    6 ≤ noDismissalMonths (incentiveMonths r n x) ∧ noDismissalMonths (incentiveMonths r n x) ≤ 12 := by
  unfold noDismissalMonths incentiveMonths; cases r <;> cases n <;> simp <;> omega

/-- Art. 10 n.º 1: each worker's monthly amount is at most 2 × RMMG. -/
theorem per_worker_capped (rate : Rate) (rmmg g : Cents) : monthlyPerWorker rate rmmg g ≤ 2 * rmmg := by
  unfold monthlyPerWorker; exact Int.min_le_right _ _

/-- Art. 10 n.º 1-2: Christmas component also capped at 2 × RMMG per worker, independently of the monthly cap. -/
theorem christmas_capped (rate : Rate) (rmmg c : Cents) : christmasPerWorker rate rmmg c ≤ 2 * rmmg := by
  unfold christmasPerWorker; exact Int.min_le_right _ _

/-- Art. 8 n.º 3: with a motivo atendível the approval never lapses. -/
theorem motivo_atendivel_saves (r : Bool) (d : Nat) : approvalLapses r d true = false := by
  simp [approvalLapses]

/-- Art. 17: up to 130 hours a month the IAS cap never binds. -/
theorem grant_cap_idle_up_to_130h (ias h : Nat) (hh : h ≤ 130) : grantFormula ias h ≤ ias := by
  unfold grantFormula
  apply Nat.div_le_of_le_mul
  have : h * ias ≤ 130 * ias := Nat.mul_le_mul_right ias hh
  have h2 : h * ias * 12 ≤ 130 * ias * 12 := Nat.mul_le_mul_right 12 this
  calc h * ias * 12 ≤ 130 * ias * 12 := h2
    _ = 52 * 30 * ias := by rw [Nat.mul_comm 130 ias, Nat.mul_assoc, Nat.mul_comm]
    _ = _ := rfl

/-- Art. 17: at 130 hours the formula gives exactly the IAS. -/
theorem grant_at_130h_is_ias (ias : Nat) : trainingGrant ias 130 = ias := by
  unfold trainingGrant grantFormula
  have : 130 * ias * 12 = ias * (52 * 30) := by
    rw [Nat.mul_comm 130 ias, Nat.mul_assoc]
  rw [this, Nat.mul_div_cancel _ (by decide)]
  exact Nat.min_self ias

/-- Art. 21 n.º 1 b): the IEFP share of the bolsa is at least 90 %. -/
theorem bolsa_share_floor (r : Rate) : 90000 ≤ estagioBolsaShare r := Int.le_max_left _ _

/-- Art. 25 n.º 3 vs art. 27 n.º 2: for a one-person household the farmers' 2,5 IAS cap exceeds even the
exceptional 2-IAS cap; for three or more members the general cap is higher. -/
theorem farmer_vs_general_cap :
    subsidyCap 100000 1 true < 100000 * 5 / 2 ∧ 100000 * 5 / 2 < subsidyCap 100000 3 false := by decide

/-- Art. 47 n.º 1: the deferred contributions are repaid by June 2019 at the latest. -/
theorem deferral_repaid_by_june_2019 (n : Nat) (h1 : 1 ≤ n) (h : n ≤ 12) :
    deferralLastMonth n ≤ mIdx 2019 6 := by
  unfold deferralLastMonth mIdx; omega

/-- Art. 48 n.º 2: a late request for the total exemption or deferral filed in April 2018 or later has no effect. -/
theorem late_filing_april_gives_nothing (d : Nat) :
    effectMonthsAC ⟨2018, 4, d⟩ = 0 ∧ effectMonthsAC ⟨2018, 5, d⟩ = 0 := by
  have hk : (entryIntoForce.addDays 30).key = 20171214 := by decide +kernel
  have h4 : ¬ (⟨2018, 4, d⟩ : Date) ≤ entryIntoForce.addDays 30 := by
    show ¬ (2018 * 10000 + 4 * 100 + d ≤ (entryIntoForce.addDays 30).key); omega
  have h5 : ¬ (⟨2018, 5, d⟩ : Date) ≤ entryIntoForce.addDays 30 := by
    show ¬ (2018 * 10000 + 5 * 100 + d ≤ (entryIntoForce.addDays 30).key); omega
  constructor
  · simp only [effectMonthsAC, filingDeadline, h4, if_false, lateEffectMonths, Date.mi, mIdx]; omega
  · simp only [effectMonthsAC, filingDeadline, h5, if_false, lateEffectMonths, Date.mi, mIdx]; omega

/-- Art. 48 n.º 2: a late filing in January 2018 keeps February–April (three months). -/
theorem late_filing_january (d : Nat) (hd : 1 ≤ d) :
    effectMonthsAC ⟨2018, 1, d⟩ = 3 := by
  have : ¬ (⟨2018, 1, d⟩ : Date) ≤ entryIntoForce.addDays 30 := by
    show ¬ (2018 * 10000 + 1 * 100 + d ≤ (entryIntoForce.addDays 30).key)
    have : (entryIntoForce.addDays 30).key = 20171214 := by decide +kernel
    omega
  simp only [effectMonthsAC, filingDeadline, this, if_false, lateEffectMonths, Date.mi, mIdx]; omega

/-- Art. 55 n.º 3 vs art. 19 n.º 2: applications close (end of July 2020) before the third anniversary. -/
theorem applications_close_before_three_years : sectionIVApplicationsEnd < activeMeasuresEnd := by decide

/-- Art. 51: regularizing on the 30th day after notification avoids interest; the 31st does not. -/
theorem interest_cliff :
    defaultInterestDue .deferral ⟨2018, 3, 1⟩ ⟨2018, 3, 31⟩ = false ∧
    defaultInterestDue .deferral ⟨2018, 3, 1⟩ ⟨2018, 4, 1⟩ = true := by decide

end Law.Acts.Portaria_347_A_2017.P007
