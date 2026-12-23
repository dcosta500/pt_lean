import Law.Common
import Law.Prazos.Counting

/-!
# DL 242/2012, anexo (RJSPME: payment institutions and e-money institutions) — batch 001

## Articles formalized (context `anexo`)
2 (only al. ai: average e-money in circulation), 9 (credit by the institutions), 11 (documents of the application),
14 (decision deadline), 16 (lapse and revocation grounds added by this regime), 23 (notification of cross-border
activity), 29 (minimum capital of payment institutions), 31 (own funds, ±20 % band), 33-B (minimum capital of e-money
institutions), 33-D (own funds of e-money institutions), 33-E (safeguarding: 5 working days, low-risk assets),
33-G (qualifying holdings: prior notice, thresholds, 15 days, 30 working days), 33-H (60 working days / four months,
silence = no opposition, 2 working days), 36 (five-year archive), 45 and 64 (low-value instruments), 55 (change of
conditions), 56 (termination of a framework contract), 68 (issuer's obligations, 18 months of proof), 69 (13 months to
ask for rectification), 72 (payer's liability, 150 €), 73 and 74 (refund of beneficiary-initiated operations,
eight weeks, 10 working days), 75 (time of receipt of a payment order).

## Modelling choices and readings
* Money is in cents (`Law.Cents`), rates in milli-percent (`Law.Rate`). Where a percentage is applied to money and the
  statute says nothing about rounding, requirements are compared in scaled integers (`ownFundsOk31`, `ownFundsOk33D`)
  so nothing is rounded.
* Months and years: `addMonths` keeps the day of the month and clamps to the last day of the month; a period "de N
  meses" ends on that date and an act is in time when its date is `≤` it. "Dias úteis" use a calendar
  `c : Nat → Bool` over `Date.toDays` numbers (`true` = business day) and `Law.Prazos.addC`; the business-day
  calendar of the payment service provider is a parameter, not data. Calendar days are `Date.addDays`.
* Art. 14: the 3 months run from the request or from the *last* complementary information; the 12-month cap always runs
  from the initial request. `decisionDeadline_le_cap` and `cap_binds_example`.
* Art. 29: "a todo o tempo possuir capital não inferior a" is a lower bound per applicable alínea, so the requirement is
  the maximum of the applicable alíneas (al. b) and c) overlap for a provider of g) and of some of a)–e)). "Apenas o
  serviço f)" is read as f) and none of a)–e) and g). There is no gap: `minCapital_pos`, and adding a service never
  lowers the requirement (`minCapital_add_service`).
* Art. 31 / 33-D: the Banco de Portugal may require or allow own funds "superior ou inferior em 20 %, no máximo"; the
  adjustment is an input in `[-20000, 20000]` milli-percent. In art. 33-D the ±20 % applies only to the 2 % of the
  e-money in circulation (n.º 4 refers to n.º 2), the payment-services part (n.º 3, a method of the annex, not in the
  DB text of this batch) is an input added to it. "Pelo menos 2 %" in n.º 2 and a permitted reduction of 20 % in n.º 4
  are read as: n.º 4 is the specific rule, so the effective floor can be 1,6 % (`emoney_floor_1_6`).
* Art. 33-E n.º 4: "o requisito de fundos próprios para risco específico não ultrapasse 1,6 %" is `≤ 1600` milli-percent;
  the table of Directive 2006/49/CE is not in the DB, so membership is a Bool input.
* Art. 33-G/33-H: holdings are pairs (capital, votes) in milli-percent; the thresholds 20/30/50 % are "attained or
  exceeded" going up and "fall below" going down. The 15 days of n.º 4 run from the act. In 33-H n.º 2 "aquela primeira
  data" is read as the date of receipt of the communication (the first of the two dates named before it).
* Art. 45 / 64: "que tenham um limite de despesas de (euro) 150" is read as a limit of at most 150 €; the three
  conditions are alternatives (word "ou"). For art. 64 each alínea has its own extra condition.
* Art. 56 n.º 3: "após o termo do período de 12 meses" is read as strictly after the 12-month end date.
* Art. 69: n.º 2 lifts only the 13-month limit, not the "sem atraso injustificado".
* Art. 72: n.ºs 4 and 5 (no liability after notification, or when the provider gave no means to notify; exception:
  fraud) are read as prevailing over n.º 2 for deliberate non-compliance that is not fraud. The other reading is
  `payerMaxLiabilityAlt`; `liability_readings_differ` gives exactly the cases where they differ. Art. 72 n.º 3 (gross
  negligence) gives only the maximum the payer can bear (the balance or credit line); the amount inside is left to
  the circumstances ("dependendo"), so the function returns the maximum liability.
* Art. 73: n.º 4 (agreed unconditional refund for direct debits) and n.º 6 (agreed exclusion of refund) are applied in
  that order; if both are agreed n.º 6 wins (it is the last word of the article) — a reading.
* Art. 75: an agreed date (n.º 4) replaces the moment of actual receipt; both are moved to the next business day of
  the payer's provider when not a business day (n.ºs 2 and 5) and the cut-off (n.º 3) moves a receipt to the next one.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
  The two months of «pré-aviso» of art. 56 n.º 4 are read as a period that runs from the notice.

## Findings
None. (The apparent clash between art. 33-D n.º 2 "pelo menos 2 %" and n.º 4 and the clash between art. 72 n.º 2 and
n.ºs 4–5 are resolved by specificity, see above; they are not reported as errors.)

## Left out
Art. 2 other definitions (no computable rule); arts. 9 n.º 2, 11 n.º 3, 14 n.ºs 2 (references to the RGICSF),
16 beyond n.º 1 ground and the two added revocation grounds, 29 n.ºs 2–3, 31 n.ºs 2 and 4 (Banco de Portugal's
choice of method and of measures), 33-B n.ºs 2–3, 33-E n.ºs 1, 2, 7, 8, 33-G n.ºs 3, 8, 9, 33-H n.ºs 1, 3, 4 b), 6,
45 a)'s content of information, 55 n.º 7 (neutral application), 68 a)–c), 73 n.º 2.
-/

namespace Law.Acts.DL_242_2012.P001

open Law
open Law.Prazos (mesesAntes)

/-! ## Helpers -/

/-- Same day `n` months later, clamped to the last day of that month (Código Civil art. 279 c) style). -/
def addMonths (t : Date) (n : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + n
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def minDate (a b : Date) : Date := if a ≤ b then a else b

/-- Euro to cents. -/
def euro (n : Int) : Cents := n * 100

/-- The payment services of art. 4, by alínea. -/
structure Services where
  a : Bool := false
  b : Bool := false
  c : Bool := false
  d : Bool := false
  e : Bool := false
  f : Bool := false
  g : Bool := false

/-! ## Art. 2 al. ai) -/

/-- Source: DL 242/2012 [anexo] art. 2 al. ai) (vigor 1900-01-01). Average e-money in circulation: mean of the
end-of-day liabilities of the last six months (empty list gives 0); it is computed on the 1st of each month and applies
to that month. -/
def averageEMoney (dailyClosing : List Cents) : Cents :=
  if dailyClosing.isEmpty then 0 else dailyClosing.foldl (· + ·) 0 / dailyClosing.length

/-! ## Art. 9 -/

/-- Facts about one credit granted by a payment or e-money institution (art. 9). -/
structure Credit where
  linkedServices : Services
  accessoryToPayment : Bool
  crossBorder : Bool
  repaymentMonths : Nat
  fromPaymentFunds : Bool
  ownFundsAdequate : Bool

/-- Source: DL 242/2012 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Credit is allowed only if related to services d), e)
or g) of art. 4 and: accessory and within the execution of the payment (a); if granted under establishment or free
provision of services, repaid within 12 months (b); not out of funds received for payment or in exchange for e-money
(c); adequate own funds at all times (d). -/
def creditAllowed (k : Credit) : Bool :=
  (k.linkedServices.d || k.linkedServices.e || k.linkedServices.g)
  && k.accessoryToPayment
  && (!k.crossBorder || decide (k.repaymentMonths ≤ 12))
  && !k.fromPaymentFunds
  && k.ownFundsAdequate

/-- Source: DL 242/2012 [anexo] art. 9 n.º 3 (vigor 1900-01-01). An institution that grants credit under art. 9 must
report it to the Central de Responsabilidades de Crédito. -/
def mustReportToCRC (grantsCredit : Bool) : Bool := grantsCredit

theorem creditAllowed_maturity (k : Credit) (h : creditAllowed k = true) (hb : k.crossBorder = true) :
    k.repaymentMonths ≤ 12 := by
  unfold creditAllowed at h
  simp [hb] at h
  omega

/-! ## Art. 11 -/

/-- The documents and elements of the application (art. 11 n.º 1 a) to k); al. l) is revoked). -/
structure Application where
  draftStatutes : Bool
  activityProgramAndForecasts : Bool
  capitalDepositCommitment : Bool
  qualifyingHoldersAndSuitability : Bool
  safeguardingDescription : Bool
  governanceEvidence : Bool
  amlControlEvidence : Bool
  organisationDescription : Bool
  managersIdentityAndSuitability : Bool
  auditorsIfAny : Bool
  headOfficeAddress : Bool

/-- Source: DL 242/2012 [anexo] art. 11 n.º 1 (vigor 1900-01-01). The application is properly instructed when every
element a) to k) is supplied (`auditorsIfAny` is true when there are no auditors, "se for caso disso"). -/
def instructed (p : Application) : Bool :=
  p.draftStatutes && p.activityProgramAndForecasts && p.capitalDepositCommitment && p.qualifyingHoldersAndSuitability
  && p.safeguardingDescription && p.governanceEvidence && p.amlControlEvidence && p.organisationDescription
  && p.managersIdentityAndSuitability && p.auditorsIfAny && p.headOfficeAddress

/-! ## Art. 14 -/

/-- Source: DL 242/2012 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Latest day to notify the decision: 3 months from the
request or from the last complementary information, but never after 12 months from the initial request. -/
def decisionDeadline (request : Date) (lastComplement : Option Date) : Date :=
  minDate (addMonths (lastComplement.getD request) 3) (addMonths request 12)

/-- Source: DL 242/2012 [anexo] art. 14 n.º 1 (vigor 1900-01-01). The decision is notified in time. -/
def decisionInTime (request : Date) (lastComplement : Option Date) (notified : Date) : Bool :=
  decide (notified ≤ decisionDeadline request lastComplement)

/-- Source: DL 242/2012 [anexo] art. 14 n.º 3 (vigor 1900-01-01). A refusal is valid only if reasoned. -/
def refusalValid (reasoned : Bool) : Bool := reasoned

theorem minDate_le_right (a b : Date) : minDate a b ≤ b := by
  unfold minDate
  split
  · assumption
  · show b.key ≤ b.key
    exact Nat.le_refl _

theorem decisionDeadline_le_cap (r : Date) (c : Option Date) : decisionDeadline r c ≤ addMonths r 12 :=
  minDate_le_right _ _

/-- The 12-month cap beats the 3 months after a late complementary information. -/
theorem cap_binds_example :
    decisionDeadline ⟨2024, 1, 31⟩ (some ⟨2024, 12, 15⟩) = ⟨2025, 1, 31⟩ := by decide

/-! ## Art. 16 -/

/-- Source: DL 242/2012 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Suspension of activity for more than six months is a
ground of lapse of the authorization, besides the grounds of RGICSF art. 21 (input). -/
def lapses (rgicsfGround : Bool) (suspendedFrom suspendedUntil : Date) : Bool :=
  rgicsfGround || decide (addMonths suspendedFrom 6 < suspendedUntil)

/-- Source: DL 242/2012 [anexo] art. 16 n.º 2 e 3 (vigor 1900-01-01). Revocation grounds: those of RGICSF arts. 22-23
(input), plus being a threat to the stability of the payment system, plus grave breach of Lei 25/2008. -/
def revocable (rgicsfGround threatToPaymentSystem graveBreachLei25_2008 : Bool) : Bool :=
  rgicsfGround || threatToPaymentSystem || graveBreachLei25_2008

/-! ## Art. 23 -/

/-- Elements of the prior notification (art. 23 n.º 1 a) to e)). -/
structure CrossBorderNotice where
  country : Bool
  nameAndAddress : Bool
  organisation : Bool
  managersAndSuitability : Bool
  serviceTypes : Bool

/-- Source: DL 242/2012 [anexo] art. 23 n.º 1 (vigor 1900-01-01). The prior notification to the Banco de Portugal is
complete when it specifies all of a) to e). -/
def noticeComplete (n : CrossBorderNotice) : Bool :=
  n.country && n.nameAndAddress && n.organisation && n.managersAndSuitability && n.serviceTypes

/-- Source: DL 242/2012 [anexo] art. 23 n.º 2 (vigor 1900-01-01). The Banco de Portugal forwards the information to
the host authority within one month of receipt. -/
def forwardedOnTime (received forwarded : Date) : Bool := decide (forwarded ≤ addMonths received 1)

/-- Source: DL 242/2012 [anexo] art. 23 n.º 3 (vigor 1900-01-01). A change of elements b) to e) must be communicated in
writing to both the Banco de Portugal and the host authority. -/
def changeCommunicationOk (changesBtoE toBdP toHost : Bool) : Bool := !changesBtoE || (toBdP && toHost)

/-! ## Art. 29 and 33-B -/

/-- Source: DL 242/2012 [anexo] art. 29 n.º 1 (vigor 1900-01-01). Minimum capital of a payment institution: 20 000 €
for f) only; 50 000 € if it provides g); 125 000 € if it provides any of a) to e). Applicable alíneas are all lower
bounds, so the requirement is the largest. -/
def minCapital (s : Services) : Cents :=
  let onlyF := s.f && !(s.a || s.b || s.c || s.d || s.e) && !s.g
  max (if onlyF then euro 20000 else 0)
    (max (if s.g then euro 50000 else 0) (if s.a || s.b || s.c || s.d || s.e then euro 125000 else 0))

/-- Every institution that provides some service has a positive capital requirement: no service falls between the
alíneas. -/
theorem minCapital_pos (s : Services) (h : (s.a || s.b || s.c || s.d || s.e || s.f || s.g) = true) :
    0 < minCapital s := by
  obtain ⟨a, b, c, d, e, f, g⟩ := s
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> cases g <;>
    simp_all [minCapital, euro] <;> decide

/-- Adding service f), g) or any of a) to e) never lowers the capital requirement (checked on all 128 combinations). -/
theorem minCapital_add_service :
    ∀ a b c d e f g : Bool,
      minCapital ⟨a, b, c, d, e, f, g⟩ ≤ minCapital ⟨a, b, c, d, e, true, g⟩ ∧
      minCapital ⟨a, b, c, d, e, f, g⟩ ≤ minCapital ⟨a, b, c, d, e, f, true⟩ ∧
      minCapital ⟨a, b, c, d, e, f, g⟩ ≤ minCapital ⟨true, b, c, d, e, f, g⟩ ∧
      minCapital ⟨a, b, c, d, e, f, g⟩ ≤ minCapital ⟨a, true, c, d, e, f, g⟩ ∧
      minCapital ⟨a, b, c, d, e, f, g⟩ ≤ minCapital ⟨a, b, true, d, e, f, g⟩ ∧
      minCapital ⟨a, b, c, d, e, f, g⟩ ≤ minCapital ⟨a, b, c, true, e, f, g⟩ ∧
      minCapital ⟨a, b, c, d, e, f, g⟩ ≤ minCapital ⟨a, b, c, d, true, f, g⟩ := by
  intro a b c d e f g
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> cases g <;>
    simp [minCapital, euro] <;> decide

/-- Source: DL 242/2012 [anexo] art. 33-B n.º 1 (vigor 1900-01-01). E-money institutions must at all times hold capital
of at least 350 000 €. -/
def minCapitalEMoney : Cents := euro 350000

/-- Source: DL 242/2012 [anexo] art. 33-B n.º 1 (vigor 1900-01-01). The capital condition of an e-money institution. -/
def capitalOkEMoney (capital : Cents) : Bool := decide (minCapitalEMoney ≤ capital)

/-- Source: DL 242/2012 [anexo] art. 29 n.º 1 (vigor 1900-01-01). The capital condition of a payment institution. -/
def capitalOkPayment (s : Services) (capital : Cents) : Bool := decide (minCapital s ≤ capital)

/-! ## Art. 31 and 33-D -/

/-- The Banco de Portugal's adjustment is within ±20 %, in milli-percent. -/
def adjustmentValid (adj : Rate) : Bool := decide (-20000 ≤ adj ∧ adj ≤ 20000)

/-- Source: DL 242/2012 [anexo] art. 31 n.º 1 e 3 (vigor 1900-01-01). Own funds are at least the amount of the method
(`method`) adjusted by at most ±20 % (`adj`, milli-percent): `own ≥ method * (1 + adj)`, compared in units of 10⁻⁵ cent. -/
def ownFundsOk31 (own method : Cents) (adj : Rate) : Bool :=
  adjustmentValid adj && decide (own * 100000 ≥ method * (100000 + adj))

theorem requirement31_bounds (method : Int) (adj : Rate) (hm : 0 ≤ method) (h : adjustmentValid adj = true) :
    80000 * method ≤ method * (100000 + adj) ∧ method * (100000 + adj) ≤ 120000 * method := by
  unfold adjustmentValid at h
  simp at h
  have h1 : method * (-20000) ≤ method * adj := Int.mul_le_mul_of_nonneg_left h.1 hm
  have h2 : method * adj ≤ method * 20000 := Int.mul_le_mul_of_nonneg_left h.2 hm
  rw [Int.mul_add]
  constructor <;> omega

/-- Source: DL 242/2012 [anexo] art. 33-D n.º 2 (vigor 1900-01-01). E-money requirement: 2 % of the average e-money in
circulation, adjusted by `adj` (n.º 4), in units of 10⁻⁷ cent. -/
def emoneyRequirementScaled (avg : Cents) (adj : Rate) : Int := avg * 2 * (100000 + adj)

/-- Source: DL 242/2012 [anexo] art. 33-D n.º 1 a 4 (vigor 1900-01-01). Own funds of an e-money institution are at
least the sum of 2 % (±20 %) of the average e-money in circulation and the payment-services requirement `payMethod`
(method of the annex, input), compared in units of 10⁻⁷ cent. -/
def ownFundsOk33D (own avg payMethod : Cents) (adj : Rate) : Bool :=
  adjustmentValid adj
  && decide (own * 10000000 ≥ emoneyRequirementScaled avg adj + payMethod * 10000000)

/-- With the full permitted reduction the e-money requirement is 1,6 % of the average, below the "pelo menos 2 %". -/
theorem emoney_floor_1_6 (avg : Int) : emoneyRequirementScaled avg (-20000) = avg * 160000 := by
  unfold emoneyRequirementScaled; omega

/-! ## Art. 33-E -/

/-- A candidate asset for the safeguarding of funds received for e-money (art. 33-E n.º 4 to 6). -/
structure SafeAsset where
  inTable1Point14 : Bool
  specificRiskCapital : Rate
  otherEligiblePoint15 : Bool
  isUcitsOnlyInSuchAssets : Bool
  excludedByBdP : Bool

/-- Source: DL 242/2012 [anexo] art. 33-E n.º 4 a 6 (vigor 1900-01-01). Safe, low-risk asset: in a category of table 1
with specific-risk capital requirement of at most 1,6 % and not an "outro elemento elegível" of point 15, or a UCITS
that invests only in such assets; unless the Banco de Portugal, in exceptional and justified circumstances, rules it out. -/
def safeLowRisk (x : SafeAsset) (ucitsUnderlyingSafe : Bool) : Bool :=
  (((x.inTable1Point14 && decide (x.specificRiskCapital ≤ 1600) && !x.otherEligiblePoint15)
    || (x.isUcitsOnlyInSuchAssets && ucitsUnderlyingSafe)))
  && !x.excludedByBdP

/-- Source: DL 242/2012 [anexo] art. 33-E n.º 3 (vigor 1900-01-01). Funds received by payment instrument must be
safeguarded at the latest five business days after the issue of the e-money (calendar `c` of business days). -/
def safeguardDeadline (c : Nat → Bool) (issue : Date) : Nat := Law.Prazos.addC c issue.toDays 5

/-- Source: DL 242/2012 [anexo] art. 33-E n.º 3 (vigor 1900-01-01). Safeguarding on a given day is in time. -/
def safeguardInTime (c : Nat → Bool) (issue safeguardDay : Date) : Bool :=
  decide (safeguardDay.toDays ≤ safeguardDeadline c issue)

/-! ## Art. 33-G -/

/-- A holding as percentages (milli-percent) of capital and of voting rights. -/
structure Holding where
  capital : Rate
  votes : Rate

/-- The thresholds of art. 33-G n.º 2 (milli-percent). -/
def thresholds : List Rate := [20000, 30000, 50000]

/-- Reaches or exceeds a threshold: below before, at or above after. -/
def crossesUp (before after : Rate) : Bool := thresholds.any fun t => decide (before < t ∧ t ≤ after)

/-- Falls below a threshold: at or above before, below after. -/
def crossesDown (before after : Rate) : Bool := thresholds.any fun t => decide (after < t ∧ t ≤ before)

/-- Source: DL 242/2012 [anexo] art. 33-G n.º 1 e 2 (vigor 1900-01-01). Prior communication to the Banco de Portugal:
for a project to hold a qualifying holding (n.º 1, the qualifying-holding test of RGICSF art. 13 is the input
`wantsQualified`), and for an increase that may reach or pass 20 %, 30 % or 50 % of capital or votes, or make the
institution a subsidiary (n.º 2). -/
def priorNoticeAcquisition (wantsQualified : Bool) (before after : Holding) (becomesSubsidiary : Bool) : Bool :=
  wantsQualified || crossesUp before.capital after.capital || crossesUp before.votes after.votes || becomesSubsidiary

/-- Source: DL 242/2012 [anexo] art. 33-G n.º 4 (vigor 1900-01-01). The completion of the act must be communicated within
15 days (counted from the act). -/
def completionNoticeInTime (act notice : Date) : Bool := decide (notice ≤ act.addDays 15)

/-- Source: DL 242/2012 [anexo] art. 33-G n.º 5 e 7 (vigor 1900-01-01). Prior information is due from who wants to cease
to hold a qualifying holding, or reduces it below 20 %, 30 % or 50 % of capital or votes, or ceases to control the
institution as subsidiary; the completion is reported within 15 days (n.º 7). -/
def priorNoticeReduction (ceasesQualified : Bool) (before after : Holding) (ceasesSubsidiary : Bool) : Bool :=
  ceasesQualified || crossesDown before.capital after.capital || crossesDown before.votes after.votes || ceasesSubsidiary

/-- Source: DL 242/2012 [anexo] art. 33-G n.º 6 (vigor 1900-01-01). A reduction to below 10 % of capital or votes obliges
the Banco de Portugal to tell the holder, within 30 business days, whether the remaining holding is still qualifying;
`some day` is that deadline. -/
def qualifyingRulingDeadline (c : Nat → Bool) (reduction : Date) (before after : Holding) : Option Nat :=
  if (decide (before.capital ≥ 10000 ∧ after.capital < 10000)) || (decide (before.votes ≥ 10000 ∧ after.votes < 10000))
  then some (Law.Prazos.addC c reduction.toDays 30) else none

/-! ## Art. 33-H -/

/-- Source: DL 242/2012 [anexo] art. 33-H n.º 2 (vigor 1900-01-01). The Banco de Portugal informs the proposed acquirer of
its decision within 60 business days of the communication or of the answer to the last request for information, never
after four months from the communication. Returns the last day (a `Date.toDays` number). -/
def bdpDecisionDeadline (c : Nat → Bool) (communication : Date) (lastAnswer : Option Date) : Nat :=
  min (Law.Prazos.addC c (lastAnswer.getD communication).toDays 60) (addMonths communication 4).toDays

/-- Source: DL 242/2012 [anexo] art. 33-H n.º 4 a) (vigor 1900-01-01). If it opposes, the Banco de Portugal tells the
acquirer in writing within two business days of the decision and before the end of the n.º 2 deadline. -/
def oppositionNoticeInTime (c : Nat → Bool) (decision notice : Date) (deadline : Nat) : Bool :=
  decide (notice.toDays ≤ Law.Prazos.addC c decision.toDays 2 ∧ notice.toDays ≤ deadline)

/-- Source: DL 242/2012 [anexo] art. 33-H n.º 5 (vigor 1900-01-01). The Banco de Portugal is deemed not to oppose if it does
not pronounce itself within the n.º 2 deadline (`oppositionDay` is the day it opposed, if it did). -/
def deemedNoOpposition (oppositionDay : Option Nat) (deadline : Nat) : Bool :=
  match oppositionDay with
  | none => true
  | some d => decide (deadline < d)

theorem bdpDecisionDeadline_le_cap (c : Nat → Bool) (comm : Date) (ans : Option Date) :
    bdpDecisionDeadline c comm ans ≤ (addMonths comm 4).toDays := Nat.min_le_right _ _

/-- With every day a business day, a late answer to a request for information makes the four-month cap bind. -/
theorem cap_binds_33H :
    bdpDecisionDeadline (fun _ => true) ⟨2025, 1, 10⟩ (some ⟨2025, 5, 1⟩) = (addMonths ⟨2025, 1, 10⟩ 4).toDays := by
  decide

/-! ## Art. 36 -/

/-- Kind of record kept by an institution. -/
inductive RecordKind | payment | emoney

/-- Source: DL 242/2012 [anexo] art. 36 n.º 1 e 2 (vigor 1900-01-01). Records of payment operations must be archived by
both kinds of institution; records of issue, distribution and redemption of e-money by e-money institutions. -/
def mustArchive (isEMoneyInstitution : Bool) : RecordKind → Bool
  | .payment => true
  | .emoney => isEMoneyInstitution

/-- Source: DL 242/2012 [anexo] art. 36 n.º 1 (vigor 1900-01-01). The archive is kept for at least five years, counted
from the date of the record (a reading: the text names no start). -/
def archiveKeptLongEnough (recordDate keptUntil : Date) : Bool := decide (addMonths recordDate 60 ≤ keptUntil)

/-! ## Arts. 45 and 64 -/

/-- Payment instrument under a framework contract: largest single operation, spending limit, largest stored amount
(each `none` if the contract has no such limit). -/
structure Instrument where
  singleOpMax : Option Cents
  spendingLimit : Option Cents
  storedMax : Option Cents

/-- Source: DL 242/2012 [anexo] art. 45 (vigor 1900-01-01). Low-value instrument: only single operations of at most 30 €,
or a spending limit of 150 €, or stored funds never above 150 € (alternatives; also art. 64 n.º 1). -/
def lowValue (i : Instrument) : Bool :=
  (match i.singleOpMax with | some m => decide (m ≤ euro 30) | none => false)
  || (match i.spendingLimit with | some m => decide (m ≤ euro 150) | none => false)
  || (match i.storedMax with | some m => decide (m ≤ euro 150) | none => false)

/-- Source: DL 242/2012 [anexo] art. 45 al. a) (vigor 1900-01-01). For a low-value instrument the provider owes the payer
only the reduced information (main features, liability, charges, where to find the rest) instead of arts. 52, 53, 57. -/
def reducedInformationOnly (i : Instrument) : Bool := lowValue i

/-- Source: DL 242/2012 [anexo] art. 45 al. b) (vigor 1900-01-01). It may be agreed that the provider need not propose
changes under art. 55 n.º 1 (needs the low-value condition and the agreement). -/
def changeProposalWaived (i : Instrument) (agreed : Bool) : Bool := lowValue i && agreed

/-- Source: DL 242/2012 [anexo] art. 45 al. c) (vigor 1900-01-01). It may be agreed that after execution only a reference
is provided (arts. 58, 59 waived); the provider may skip even that if the use is anonymous or technically impossible,
but must always let the payer check the accumulated amount. -/
def postExecutionInfoWaived (i : Instrument) (agreed : Bool) : Bool := lowValue i && agreed

/-- Source: DL 242/2012 [anexo] art. 45 al. c) subal. ii) (vigor 1900-01-01). Even then the provider may omit the
reference only if the use is anonymous or technically impossible. -/
def referenceMayBeOmitted (i : Instrument) (agreed anonymousOrImpossible : Bool) : Bool :=
  postExecutionInfoWaived i agreed && anonymousOrImpossible

/-- The derogations of art. 64 n.º 1, one per alínea. -/
inductive Derogation64 | a | b | c | d | e

/-- Facts that gate the art. 64 derogations. -/
structure Facts64 where
  instrument : Instrument
  agreed : Bool
  cannotBlockNorPreventUse : Bool
  anonymousOrNoProofPossible : Bool
  nonExecutionObviousFromContext : Bool

/-- Source: DL 242/2012 [anexo] art. 64 n.º 1 (vigor 1900-01-01). A low-value instrument may, by agreement, be subject to
the derogation a) (only if the instrument cannot block operations nor prevent later use), b) (only if anonymous or the
provider cannot prove authorisation), c) (only if non-execution is clear from the context), d) (irrevocability after
consent to the beneficiary) or e) (other execution times). -/
def derogationAllowed (f : Facts64) : Derogation64 → Bool
  | .a => lowValue f.instrument && f.agreed && f.cannotBlockNorPreventUse
  | .b => lowValue f.instrument && f.agreed && f.anonymousOrNoProofPossible
  | .c => lowValue f.instrument && f.agreed && f.nonExecutionObviousFromContext
  | .d => lowValue f.instrument && f.agreed
  | .e => lowValue f.instrument && f.agreed

/-- Source: DL 242/2012 [anexo] art. 64 n.º 2 (vigor 1900-01-01). Arts. 71 and 72 apply also to e-money, except when the
payer's provider cannot block an instrument that only stores amounts never above 150 €. -/
def arts71_72_applyToEMoney (providerCanBlock : Bool) (storedNeverAbove150 : Bool) : Bool :=
  providerCanBlock || !storedNeverAbove150

/-! ## Art. 55 -/

/-- Source: DL 242/2012 [anexo] art. 55 n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. A change of the framework contract must be proposed at the latest
two months before the proposed date of application. -/
def changeProposedInTime (proposal application : Date) : Bool :=
  decide (proposal ≤ mesesAntes application 2)

/-- Proposal on 31 December for 28 February: the last day was 28 December. -/
example : changeProposedInTime ⟨2025, 12, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: DL 242/2012 [anexo] art. 55 n.º 2 (vigor 1900-01-01). If agreed under art. 53 f) i), the user is deemed to
accept the change unless it notified refusal before the proposed date. -/
def deemedAccepted (tacitAgreed : Bool) (refusalDate : Option Date) (application : Date) : Bool :=
  tacitAgreed && (match refusalDate with | none => true | some r => !decide (r < application))

/-- Source: DL 242/2012 [anexo] art. 55 n.º 4 e 6 (vigor 1900-01-01). Interest or exchange rate changes apply at once and
without notice if agreed in the framework contract and based on the agreed reference rates, or if more favourable to
the user; other changes need the two months' notice. -/
def appliesWithoutNotice (isRateChange agreedInContract basedOnReference favourableToUser : Bool) : Bool :=
  isRateChange && ((agreedInContract && basedOnReference) || favourableToUser)

/-! ## Art. 56 -/

/-- Source: DL 242/2012 [anexo] art. 56 n.º 1 (vigor 1900-01-01). The user may terminate at any time; an agreed notice
period is valid only if it ends within one month of the notice. -/
def noticeAgreementValid (notice agreedEnd : Date) : Bool := decide (agreedEnd ≤ addMonths notice 1)

/-- Source: DL 242/2012 [anexo] art. 56 n.º 2 e 3 (vigor 1900-01-01). May the provider charge for termination by the user?
Never for a consumer or microenterprise; otherwise not for an indefinite contract or one of more than 12 months once the
12 months have ended; in all other cases only charges adequate and matching the costs (`chargesCostBased`). -/
def terminationChargeAllowed (consumerOrMicro longContract : Bool) (start termination : Date)
    (chargesCostBased : Bool) : Bool :=
  !consumerOrMicro && (if longContract && decide (addMonths start 12 < termination) then false else chargesCostBased)

/-- Source: DL 242/2012 [anexo] art. 56 n.º 4 (vigor 1900-01-01). If agreed, the provider may terminate an indefinite
contract with at least two months' notice. -/
def providerTerminationValid (agreed indefinite : Bool) (notice effective : Date) : Bool :=
  agreed && indefinite && decide (addMonths notice 2 ≤ effective)

/-- Source: DL 242/2012 [anexo] art. 56 n.º 5 (vigor 1900-01-01). On a change of the contract the user may terminate
immediately and free of charge before the date of application. -/
def freeTerminationOnChange (termination application : Date) : Bool := decide (termination < application)

/-- Source: DL 242/2012 [anexo] art. 56 n.º 6 (vigor 1900-01-01). Regular charges are due only pro rata to the period
elapsed until termination: the due part, in units of 1/`periodDays` of the charge. -/
def chargeDueScaled (charge : Cents) (elapsedDays : Nat) : Int := charge * elapsedDays

/-- Source: DL 242/2012 [anexo] art. 56 n.º 6 (vigor 1900-01-01). Prepaid charges are refunded pro rata for the period
not elapsed, in units of 1/`periodDays` of the charge. -/
def chargeRefundScaled (charge : Cents) (periodDays elapsedDays : Nat) : Int := charge * (periodDays - elapsedDays : Nat)

theorem due_plus_refund (charge : Int) (period elapsed : Nat) (h : elapsed ≤ period) :
    chargeDueScaled charge elapsed + chargeRefundScaled charge period elapsed = charge * period := by
  unfold chargeDueScaled chargeRefundScaled
  rw [← Int.mul_add]
  congr 1
  omega

/-! ## Art. 68 -/

/-- Source: DL 242/2012 [anexo] art. 68 n.º 1 d) (vigor 1900-01-01). The issuer must supply, on request, the means to prove
the notification of loss or theft for 18 months after it. -/
def proofOfNotificationDue (notification request : Date) : Bool := decide (request ≤ addMonths notification 18)

/-- Source: DL 242/2012 [anexo] art. 68 n.º 1 a) b) e) (vigor 1900-01-01). Issuer's obligations: security devices only
accessible to the entitled user, no unsolicited instruments (except replacement), and no use after the notification. -/
def issuerCompliant (devicesOnlyToUser : Bool) (sentUnsolicited isReplacement : Bool) (useAfterNotificationBlocked : Bool) : Bool :=
  devicesOnlyToUser && (!sentUnsolicited || isReplacement) && useAfterNotificationBlocked

/-- Source: DL 242/2012 [anexo] art. 68 n.º 2 (vigor 1900-01-01). The risk of sending the instrument or its security
devices to the payer lies with the provider. -/
def sendingRiskOnProvider : Bool := true

/-! ## Art. 69 -/

/-- Source: DL 242/2012 [anexo] art. 69 n.º 1 e 2 (vigor 1900-01-01). Right to rectification of an unauthorised or wrongly
executed operation: report without undue delay and within 13 months of the debit; the 13-month limit does not apply if
the provider did not give the information required by chapter I of title III. -/
def rectificationRight (withoutUndueDelay providerGaveInformation : Bool) (debit notice : Date) : Bool :=
  withoutUndueDelay && (!providerGaveInformation || decide (notice ≤ addMonths debit 13))

/-! ## Art. 72 -/

/-- Facts for the payer's liability for unauthorised operations (art. 72). -/
structure Facts72 where
  loss : Int
  limit : Int
  lostStolenMisappropriated : Bool
  confidentialityBreachByPayer : Bool
  fraud : Bool
  deliberateBreach : Bool
  grossNegligence : Bool
  operationAfterNotification : Bool
  providerGaveMeansToNotify : Bool

/-- Source: DL 242/2012 [anexo] art. 72 n.º 1 a 5 (vigor 1900-01-01). The most the payer can bear: nothing after
notification or if the provider gave no means to notify (unless fraud); everything on fraud or deliberate breach;
up to the balance or credit line on gross negligence; up to 150 € in the n.º 1 case; otherwise nothing. -/
def payerMaxLiability (f : Facts72) : Cents :=
  if f.fraud then f.loss
  else if f.operationAfterNotification || !f.providerGaveMeansToNotify then 0
  else if f.deliberateBreach then f.loss
  else if f.grossNegligence then min f.loss f.limit
  else if f.lostStolenMisappropriated && f.confidentialityBreachByPayer then min (min f.loss f.limit) (euro 150)
  else 0

/-- The reading in which n.º 2 ("todas as perdas") prevails over n.ºs 4 and 5 for deliberate non-compliance. -/
def payerMaxLiabilityAlt (f : Facts72) : Cents :=
  if f.fraud || f.deliberateBreach then f.loss
  else if f.operationAfterNotification || !f.providerGaveMeansToNotify then 0
  else if f.grossNegligence then min f.loss f.limit
  else if f.lostStolenMisappropriated && f.confidentialityBreachByPayer then min (min f.loss f.limit) (euro 150)
  else 0

/-- The two readings differ exactly for deliberate non-compliance that is not fraud, after notification or without
means to notify, with a non-zero loss. -/
theorem liability_readings_differ (f : Facts72) :
    payerMaxLiability f ≠ payerMaxLiabilityAlt f ↔
      (f.fraud = false ∧ f.deliberateBreach = true ∧
        (f.operationAfterNotification = true ∨ f.providerGaveMeansToNotify = false) ∧ f.loss ≠ 0) := by
  obtain ⟨loss, limit, l, c, fr, d, g, n, p⟩ := f
  unfold payerMaxLiability payerMaxLiabilityAlt
  cases fr <;> cases d <;> cases g <;> cases n <;> cases p <;> cases l <;> cases c <;> simp
  all_goals exact ⟨fun h h' => h h'.symm, fun h h' => h h'.symm⟩

/-- Without fraud, deliberate breach or gross negligence the payer never bears more than 150 €. -/
theorem payerMax_le_150 (f : Facts72) (h1 : f.fraud = false) (h2 : f.deliberateBreach = false)
    (h3 : f.grossNegligence = false) : payerMaxLiability f ≤ euro 150 := by
  obtain ⟨loss, limit, l, c, fr, d, g, n, p⟩ := f
  simp at h1 h2 h3
  subst h1 h2 h3
  unfold payerMaxLiability euro
  cases n <;> cases p <;> cases l <;> cases c <;> simp
  all_goals exact Int.le_trans (Int.min_le_right _ _) (Int.min_le_right _ _)

/-- After notification, without fraud, the payer bears nothing. -/
theorem payerMax_after_notification (f : Facts72) (h1 : f.fraud = false) (h2 : f.operationAfterNotification = true) :
    payerMaxLiability f = 0 := by
  obtain ⟨loss, limit, l, c, fr, d, g, n, p⟩ := f
  simp at h1 h2
  subst h1 h2
  simp [payerMaxLiability]

/-! ## Arts. 73 and 74 -/

/-- Facts about a beneficiary-initiated authorised operation already executed (art. 73). -/
structure Facts73 where
  authorised : Bool
  initiatedByBeneficiary : Bool
  executed : Bool
  exactAmountSpecified : Bool
  exceedsExpectation : Bool
  excessDueToExchangeRateOnly : Bool
  referenceRateApplied : Bool
  directDebit : Bool
  unconditionalRefundAgreed : Bool
  noRefundAgreed : Bool
  consentGivenDirectlyToProvider : Bool
  infoGivenFourWeeksBefore : Bool

/-- Source: DL 242/2012 [anexo] art. 73 n.º 1, 4, 5 e 6 (vigor 1900-01-01). Refund right of the payer: authorised,
beneficiary-initiated and executed, authorisation without the exact amount, and amount above what the payer could
reasonably expect (not on exchange-rate grounds when the agreed reference rate was applied); or, for direct debits, an
agreed unconditional refund; but not if a no-refund clause was agreed and consent was given directly to the provider
with the information at least four weeks before. -/
def refundRight (f : Facts73) : Bool :=
  let base := f.authorised && f.initiatedByBeneficiary && f.executed
  let general := !f.exactAmountSpecified && f.exceedsExpectation
                 && !(f.excessDueToExchangeRateOnly && f.referenceRateApplied)
  let unconditional := f.directDebit && f.unconditionalRefundAgreed
  let excluded := f.noRefundAgreed && f.consentGivenDirectlyToProvider && f.infoGivenFourWeeksBefore
  base && (general || unconditional) && !excluded

/-- Source: DL 242/2012 [anexo] art. 73 n.º 3 (vigor 1900-01-01). The refund is the whole amount of the executed operation. -/
def refundAmount (executedAmount : Cents) : Cents := executedAmount

/-- Source: DL 242/2012 [anexo] art. 74 n.º 1 (vigor 1900-01-01). The refund request must be made within eight weeks
(56 days) of the debit. -/
def refundRequestInTime (debit request : Date) : Bool := decide (request ≤ debit.addDays 56)

/-- Source: DL 242/2012 [anexo] art. 74 n.º 2 (vigor 1900-01-01). The provider has 10 business days from the request to
refund in full or to justify a refusal. -/
def refundResponseDeadline (c : Nat → Bool) (request : Date) : Nat := Law.Prazos.addC c request.toDays 10

/-- Source: DL 242/2012 [anexo] art. 74 n.º 2 e 3 (vigor 1900-01-01). The provider's response is valid if, by the deadline,
it refunds the whole amount, or justifies a refusal pointing to the bodies of arts. 92 and 93 — but a refusal is not
allowed in the unconditional direct-debit refund of art. 73 n.º 4. -/
def refundResponseValid (c : Nat → Bool) (request responseDay : Date) (refundedInFull : Bool)
    (refusalJustified unconditionalDirectDebitRefund : Bool) : Bool :=
  decide (responseDay.toDays ≤ refundResponseDeadline c request)
  && (refundedInFull || (refusalJustified && !unconditionalDirectDebitRefund))

/-! ## Art. 75 -/

/-- Source: DL 242/2012 [anexo] art. 75 n.º 1 a 5 (vigor 1900-01-01). Day on which a payment order is deemed received by
the payer's provider (a `Date.toDays` number), given the business calendar `c` of that provider: the day of receipt, or
the agreed day (n.º 4, which includes the day the payer puts funds at the provider's disposal); moved to the next
business day if not a business day, or if received after the provider's cut-off time (n.º 3, not for agreed days). -/
def receptionDay (c : Nat → Bool) (received : Nat) (afterCutoff : Bool) (agreed : Option Nat) : Nat :=
  match agreed with
  | some a => if c a then a else Law.Prazos.next c a
  | none => if c received && !afterCutoff then received else Law.Prazos.next c received

theorem receptionDay_ge (c : Nat → Bool) (r : Nat) (cut : Bool) :
    r ≤ receptionDay c r cut none := by
  show r ≤ (if c r && !cut then r else Law.Prazos.next c r)
  split
  · exact Nat.le_refl _
  · exact Nat.le_of_lt (Law.Prazos.next_gt c r)

theorem receptionDay_cutoff_later (c : Nat → Bool) (r : Nat) :
    r < receptionDay c r true none := by
  simp [receptionDay, Law.Prazos.next_gt]

end Law.Acts.DL_242_2012.P001
