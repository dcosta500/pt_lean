import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# DL 24/2014 (contratos celebrados à distância e fora do estabelecimento comercial), batch 007

## Articles formalized
* 4.º-B (sistemas de avaliação em mercados em linha): diligence duties, equal availability of positive and
  negative reviews for at least six months, indication of the ordering criterion, reporting and reply.
* 6.º: confirmation of a distance contract within five days and at the latest at delivery / before the service
  starts; dispensed content when the information was already given on a durable medium.
* 10.º: livre resolução: 14 or 30 days, start day per contract type, 12-month extension when the art. 4.º n.º 1
  m) information is missing, restart of 14/30 days on late information, longer agreed period.
* 11.º: timeliness of the declaration (sent before the end of the period), 24-hour electronic acknowledgement,
  burden of proof, nullity of penalty / waiver clauses.
* 12.º: refund within 14 days, same means of payment, extra delivery cost, retention, collection of bulky goods,
  double refund within 15 working days.
* 13.º: return within 14 days, who bears the return cost.
* 15.º: proportional payment for services begun during the period (contract price, or market value if the price
  is excessive), cases where the consumer bears no cost, durable medium off premises.
* 17.º: exceptions to the right of withdrawal (a)-m)), agreement to the contrary, partial right under n.º 2.
* 18.º: fraudulent card use: restitution by the issuer within 60 days of the reasoned request; nullity.
* 19.º: performance within 30 days, refund within 30 days of knowing of unavailability, double refund within
  15 working days, substitution and its conditions, return costs.
* 26.º: prior communication to ASAE at least eight days before the start of sporadic special sales.
* 31.º: classification of the contraordenações (muito grave / grave / leve) and the 4 % / 2 000 000 EUR ceiling for
  widespread infringements.

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). A period of `k` days counted from day `s` (start day
  excluded) has `s + k` as its last day. The DL has no counting rule of its own. When the period is
  one to do an act (arts. 6 n.º 1, 10, 12 n.º 1, 13 n.º 1, 18 n.º 3, 19 n.ºs 1-2), a last day on a
  Sunday or holiday passes to the next working day (CC arts. 279 e) and 296, `passaFimDia`, with
  `Law.Prazos.calendario`). The preamble calls the withdrawal period «de 14 dias seguidos»: read as
  days counted one after the other, which does not stop the last one from passing. The other
  reading, that the end stays on `s + k`, is not modelled. Municipal holidays are not in the
  calendar.
* Not passed: the six months of art. 4-B (a duration), the eight days before the sales of art. 26
  (an advance notice) and the delivery or start that limits art. 6 n.º 1 (an event).
* An agreed period of art. 10 n.º 4 is a number of days, and its end passes too. A period of 15 days
  stays 15 (CC art. 279 d) would read two weeks). The agreed day of art. 19 n.º 1 is taken as given.
* The 12 months of art. 10 n.º 2 (`Law.Prazos.addMonths`) run from the end of the initial period as
  passed, and their end passes too. The other reading, from the day `s + k` before passing, is not
  modelled. The working days of arts. 12 n.º 6 and 19 n.º 3 are only given as a number.
* 10 n.º 1: the 30-day cases are those of art. 3.º i) ii) and v); whether a contract falls there is a `Bool`
  input (`thirtyDayCase`). The cross-referenced information duty (art. 4.º n.º 1 m)) is a `Bool` input.
* 10 n.º 3 covers late information received "no decurso do prazo previsto no número anterior", i.e. in the
  12 months running from the end of the initial period. Information received late but still inside the initial
  period is not covered by n.º 3: `extendedEnd` reads it literally (the 12-month extension still applies);
  `extendedEndAlt` reads n.º 2 as not triggered. `late_info_in_initial_window_readings` shows they differ.
  Noted, not claimed as a finding (reading B is the natural one; the text does not state it).
* 11 n.º 3: "enviada antes do termo" is read as sent on or before the last day of the period.
* 12 n.º 4 vs n.º 6: see `amountOwed_double_ignores_retention` in the notes.
* 15 n.º 2-3: proportional amount = total price x provided / contracted (floor); n.º 4: market value of what was
  provided when the price is "excessivo" (a `Bool`).
* 26 n.º 2 "até oito dias antes": literally 8 days; under CC 279 d) "8 dias" may be read as one week
  (`Law.Prazos.ccEff`), flag `weekReading`.
* 31: severity is a function of (article, número); a whole-article citation covers every número.
  4 % is `Rate` 4000 (milli-percent).
* "Medidas de diligência adequadas", "preço excessivo", "motivo atendível"-type facts are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* `amountOwed_double_ignores_retention`: `amountOwed` gives the double of n.º 6 for every refund
  after day 14, also when the supplier retains it under n.º 4. It was listed as a finding and is
  withdrawn, because the double is due only for «O incumprimento da obrigação de reembolso dentro do
  prazo previsto no n.º 1», and what the article allows is no breach: n.º 4 permits «a retenção do
  reembolso enquanto os bens não forem recebidos ou enquanto o consumidor não apresentar prova da
  devolução do bem».
* `extra_window_beyond_twelve_months`: information received on the last day of the 12-month extension restarts a
  full 14/30-day period, so the right may last beyond the 12 months.
* `double_refund_asymmetry`: failure to pay the double refund is grave under art. 12 n.º 6 but muito grave under
  art. 19 n.º 3; the plain refund duty is grave in 12 n.º 1 and muito grave in 19 n.º 2. A policy choice.
* 31 n.º 2 sanctions art. 12 n.ºs 1, 4, 5, 6 only; the digital-content duties of 12 n.ºs 8-11 carry no
  contraordenação in this article.
* 31 n.º 4-5: `fallback_crossover`: the 2 000 000 EUR fallback exceeds the 4 % ceiling exactly when the turnover is
  below 50 000 000 EUR.
* 30 (triaged): the DB text carries two n.º 2 (old and amended wording); DB artefact.

## Left out
Art. 30 (competence, triaged). The content of the information duties of art. 4.º and the RJCE frames themselves
(not read). Data-protection remissions of 12 n.º 7 and the remissions of 10 n.º 5.
-/

namespace Law.Acts.DL_24_2014.P007

open Law

/-- The last day `n` of a period to do an act, passed from a Sunday or holiday to the next working
day. Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def passaFimDia (n : Nat) : Nat := Law.Prazos.roll (Law.Prazos.ccOpen Law.Prazos.calendario) n

/-! ## Article 4.º-B -/

/-- Facts about an online marketplace's review system. -/
structure ReviewSystem where
  /-- consumer reviews are made available at all -/
  offersReviews : Bool
  /-- reviews announced as based on a prior purchase -/
  announcedAsPurchaseBased : Bool
  /-- prior transaction is verified -/
  verifiesTransaction : Bool
  /-- the provider knows or should know of incentivised reviews -/
  knowsIncentivised : Bool
  /-- incentivised reviews clearly identified -/
  labelsIncentivised : Bool
  publishedWithoutDelay : Bool
  authorCanEdit : Bool
  /-- months positive / negative reviews stay available -/
  monthsPositive : Nat
  monthsNegative : Nat
  /-- the ordering criterion is indicated -/
  indicatesCriterion : Bool
  reportingMechanism : Bool
  supplierCanReply : Bool

/-- Source: DL 24/2014 [decreto] art. 4-B n.º 1 d) (vigor 2023-04-03). Minimum availability of reviews, in months. -/
def minReviewMonths : Nat := 6

/-- Source: DL 24/2014 [decreto] art. 4-B (vigor 2023-04-03). Compliance of a review system with n.ºs 1 a)-d), 2
(indication of the criterion; chronological order only "preferencialmente") and 3. -/
def reviewCompliant (r : ReviewSystem) : Bool :=
  !r.offersReviews ||
  ((!r.announcedAsPurchaseBased || r.verifiesTransaction) &&
   (!r.knowsIncentivised || r.labelsIncentivised) &&
   r.publishedWithoutDelay && r.authorCanEdit &&
   r.monthsPositive == r.monthsNegative && minReviewMonths ≤ r.monthsPositive &&
   r.indicatesCriterion && r.reportingMechanism && r.supplierCanReply)

/-- Keeping negative reviews for less time than positive ones is never compliant, however long both are. -/
theorem unequal_retention_noncompliant (r : ReviewSystem) (h : r.offersReviews = true)
    (hne : r.monthsPositive ≠ r.monthsNegative) : reviewCompliant r = false := by
  simp [reviewCompliant, h, hne]

/-! ## Article 6.º -/

/-- Source: DL 24/2014 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Confirmation on a durable medium
within five days of conclusion, the fifth passing from a Sunday or holiday, and at the latest at
delivery (goods, `≤`) or before the service starts (services, `<`). -/
def confirmationTimely (concluded confirmed : Nat) (isService : Bool) (deliveryOrStart : Nat) : Bool :=
  confirmed ≤ passaFimDia (concluded + 5) &&
  (if isService then confirmed < deliveryOrStart else confirmed ≤ deliveryOrStart)

/-- Source: DL 24/2014 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The confirmation must carry the art. 4.º n.º 1
information unless it was already given on a durable medium before conclusion. -/
def confirmationMustCarryInfo (alreadyGivenDurable : Bool) : Bool := !alreadyGivenDurable

/-- Concluded on 26 May 2026, the five days end on Sunday the 31st: 1 June is still in time. -/
example : confirmationTimely (Date.toDays ⟨2026, 5, 26⟩) (Date.toDays ⟨2026, 6, 1⟩) false
    (Date.toDays ⟨2026, 6, 10⟩) = true := by
  decide +kernel

/-- Delivering goods on the day of conclusion forces confirmation that same day. -/
theorem same_day_delivery (c d : Nat) (h : confirmationTimely c d false c = true) : d ≤ c := by
  simp [confirmationTimely] at h; omega

/-! ## Article 10.º -/

/-- Contract types of art. 10 n.º 1 a)-c). -/
inductive Kind
  | services | sale | multiGoods | multiLots | periodic | utilities
  deriving DecidableEq, Repr

/-- Source: DL 24/2014 [decreto] art. 10 n.º 1 a)-c) (vigor 2023-04-03). Day from which the period runs:
conclusion (services, utilities and digital content), possession (sale), possession of the last good / lot
(several goods, several lots), possession of the first good (periodic delivery). -/
def startDay (k : Kind) (concluded firstPossession lastPossession : Nat) : Nat :=
  match k with
  | .services | .utilities => concluded
  | .sale | .periodic => firstPossession
  | .multiGoods | .multiLots => lastPossession

/-- Source: DL 24/2014 [decreto] art. 10 n.º 1 and n.º 3 (vigor 2023-04-03). Base period: 14 days, or 30 days for
the off-premises contracts of art. 3.º i) ii) and v). -/
def basePeriod (thirtyDayCase : Bool) : Nat := if thirtyDayCase then 30 else 14

/-- Source: DL 24/2014 [decreto] art. 10 n.º 1 and n.º 4 (vigor 2023-04-03). Last day of the initial
period, passed from a Sunday or holiday; the parties may agree a longer period (n.º 4), never a
shorter one. -/
def initialEnd (start : Nat) (thirtyDayCase : Bool) (agreedDays : Nat := 0) : Nat :=
  passaFimDia (start + max (basePeriod thirtyDayCase) agreedDays)

/-- Fourteen days from 17 May 2026 end on Sunday the 31st, so on Monday, 1 June. -/
example : Date.ofDays (initialEnd (Date.toDays ⟨2026, 5, 17⟩) false) = ⟨2026, 6, 1⟩ := by
  decide +kernel

/-- Twelve months after a day number (CC 279 c) via `Law.Prazos.addMonths`). -/
def plus12Months (n : Nat) : Nat := (Law.Prazos.addMonths (Date.ofDays n) 12).toDays

/-- Source: DL 24/2014 [decreto] art. 10 n.ºs 2-3 (vigor 2023-04-03). Last day to withdraw. Without
the art. 4.º n.º 1 m) information before the contract, 12 months from `iEnd`, the end of the initial
period as given by `initialEnd` (n.º 2); if it is received during those 12 months, 14/30 days from
receipt (n.º 3). Both ends pass from a Sunday or holiday. Receipt before `iEnd` is not n.º 3. -/
def extendedEnd (iEnd : Nat) (thirtyDayCase infoGivenPrecontract : Bool) (lateInfoDay : Option Nat) : Nat :=
  if infoGivenPrecontract then iEnd
  else
    let ext := passaFimDia (plus12Months iEnd)
    match lateInfoDay with
    | some r => if iEnd < r ∧ r ≤ ext then passaFimDia (r + basePeriod thirtyDayCase) else ext
    | none => ext

/-- Alternative reading: late information received inside the initial period means n.º 2 is not triggered. -/
def extendedEndAlt (iEnd : Nat) (thirtyDayCase infoGivenPrecontract : Bool) (lateInfoDay : Option Nat) : Nat :=
  match lateInfoDay with
  | some r => if r ≤ iEnd then iEnd else extendedEnd iEnd thirtyDayCase infoGivenPrecontract lateInfoDay
  | none => extendedEnd iEnd thirtyDayCase infoGivenPrecontract lateInfoDay

/-- n.º 3 never shortens the period below the initial one. -/
theorem late_info_not_shorter (iEnd : Nat) (t : Bool) (r : Option Nat) (h : iEnd ≤ plus12Months iEnd) :
    iEnd ≤ extendedEnd iEnd t false r := by
  have hext : iEnd ≤ passaFimDia (plus12Months iEnd) := Nat.le_trans h (Law.Prazos.roll_ge _ _)
  cases r with
  | none => simpa [extendedEnd] using hext
  | some r =>
    simp only [extendedEnd, Bool.false_eq_true, if_false]
    split
    · have : r + basePeriod t ≤ passaFimDia (r + basePeriod t) := Law.Prazos.roll_ge _ _
      omega
    · exact hext

/-- Information received on the last day of the 12 months restarts a full period beyond them. -/
theorem extra_window_beyond_twelve_months (iEnd : Nat) (t : Bool) (h : iEnd < plus12Months iEnd) :
    extendedEnd iEnd t false (some (passaFimDia (plus12Months iEnd))) =
      passaFimDia (passaFimDia (plus12Months iEnd) + basePeriod t) := by
  have hext : iEnd < passaFimDia (plus12Months iEnd) :=
    Nat.lt_of_lt_of_le h (Law.Prazos.roll_ge _ _)
  simp [extendedEnd, hext]

/-- With the initial period ended on 1 June 2026 (passed from 31 May), the 12 months end on 1 June
2027. Information received on 7 June 2026 gives 14 days, to Sunday the 21st, so to the 22nd. -/
example : let iEnd := initialEnd (Date.toDays ⟨2026, 5, 17⟩) false
    Date.ofDays (extendedEnd iEnd false false none) = ⟨2027, 6, 1⟩ ∧
    Date.ofDays (extendedEnd iEnd false false (some (Date.toDays ⟨2026, 6, 7⟩))) =
      ⟨2026, 6, 22⟩ := by
  decide +kernel

/-- The end of the 12 months passes too: from 13 June 2026 they end on Sunday, 13 June 2027. -/
example : Date.ofDays (extendedEnd (Date.toDays ⟨2026, 6, 13⟩) false false none) =
    ⟨2027, 6, 14⟩ := by
  decide +kernel

/-- The two readings differ for information received late but inside the initial period (example: a 14-day
period ending on 2025-01-15, information received on 2025-01-10): 12 months vs the initial end. -/
theorem late_info_in_initial_window_readings :
    let iEnd := (Date.toDays ⟨2025, 1, 15⟩)
    extendedEnd iEnd false false (some (iEnd - 5)) = (Date.toDays ⟨2026, 1, 15⟩) ∧
    extendedEndAlt iEnd false false (some (iEnd - 5)) = iEnd := by
  decide +kernel

/-! ## Article 11.º -/

/-- Source: DL 24/2014 [decreto] art. 11 n.º 3 (vigor 1900-01-01). The withdrawal is timely when the declaration is
sent before the end of the period (receipt date irrelevant). -/
def withdrawalTimely (sent periodEnd : Nat) : Bool := sent ≤ periodEnd

/-- Source: DL 24/2014 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Hours within which the supplier acknowledges an
electronic withdrawal on a durable medium, when its website allows it and the consumer used it. -/
def ackHours (siteAllowsElectronic consumerUsedIt : Bool) : Option Nat :=
  if siteAllowsElectronic && consumerUsedIt then some 24 else none

/-- Source: DL 24/2014 [decreto] art. 11 n.º 7 (vigor 1900-01-01). Clauses penalising the withdrawal or waiving
it are void. -/
def clauseValid (penalisesWithdrawal waivesRight : Bool) : Bool := !(penalisesWithdrawal || waivesRight)

/-- A declaration sent on the last day counts even if it arrives later. -/
theorem sent_last_day_timely (e arrival : Nat) (_ : e < arrival) : withdrawalTimely e e = true := by
  simp [withdrawalTimely]

/-! ## Article 12.º -/

/-- Source: DL 24/2014 [decreto] art. 12 n.º 1 (vigor 2023-04-03). Refund deadline: 14 days from
being informed, the last one passing from a Sunday or holiday. -/
def refundDeadline (informed : Nat) : Nat := passaFimDia (informed + 14)

/-- Source: DL 24/2014 [decreto] art. 12 n.ºs 1 and 3 (vigor 2023-04-03). Amount refunded (cents): all payments
including delivery, minus the extra cost of a costlier delivery mode expressly chosen by the consumer. -/
def refundAmount (paid chosenDelivery standardDelivery : Cents) (expresslyChoseCostlier : Bool) : Cents :=
  if expresslyChoseCostlier then paid - max 0 (chosenDelivery - standardDelivery) else paid

/-- Source: DL 24/2014 [decreto] art. 12 n.º 4 (vigor 2023-04-03). Retention of the refund is allowed only while
the goods are not received and no proof of return was presented, unless the supplier offered to collect. -/
def retentionAllowed (supplierCollects goodsReceived proofOfReturn : Bool) : Bool :=
  !supplierCollects && !goodsReceived && !proofOfReturn

/-- Source: DL 24/2014 [decreto] art. 12 n.º 5 (vigor 2023-04-03). Supplier collects at its cost a good delivered
at home on conclusion of an off-premises contract that cannot be returned by post. -/
def supplierMustCollect (offPremises deliveredHomeAtConclusion notPostable : Bool) : Bool :=
  offPremises && deliveredHomeAtConclusion && notPostable

/-- Source: DL 24/2014 [decreto] art. 12 n.º 6 (vigor 2023-04-03). If the refund is not made within
the n.º 1 period, the supplier returns double, within 15 working days. The retention of n.º 4 is not
deducted here: a lawful one is no breach. -/
def amountOwed (paid : Cents) (informed refundDay : Nat) : Cents :=
  if refundDay ≤ refundDeadline informed then paid else 2 * paid

/-- Informed on 17 May 2026, a refund on Monday, 1 June, is not late: no double. -/
example : amountOwed 100 (Date.toDays ⟨2026, 5, 17⟩) (Date.toDays ⟨2026, 6, 1⟩) = 100 := by
  decide +kernel

/-- Source: DL 24/2014 [decreto] art. 12 n.º 6 (vigor 2023-04-03). Working days allowed to pay the double. -/
def doubleRefundWorkdays : Nat := 15

/-- Source: DL 24/2014 [decreto] art. 13 n.º 1 (vigor 2022-05-28). Return deadline: 14 days from the
communication of the withdrawal, the last one passing from a Sunday or holiday, unless the supplier
offered to collect. -/
def returnDeadline (communicated : Nat) (supplierCollects : Bool) : Option Nat :=
  if supplierCollects then none else some (passaFimDia (communicated + 14))

/-- Communicated on 17 May 2026, the good may be returned on Monday, 1 June. -/
example : (returnDeadline (Date.toDays ⟨2026, 5, 17⟩) false).map Date.ofDays =
    some ⟨2026, 6, 1⟩ := by
  decide +kernel

/-- Not a finding, because n.º 6 needs a breach and n.º 4 allows the retention. The theorem only
shows that `amountOwed` does not deduct it: the consumer returns on the last day of art. 13 n.º 1,
the goods arrive three days later, the supplier refunds on receipt, and the function gives the
double. -/
theorem amountOwed_double_ignores_retention (paid : Cents) (hp : 0 < paid) (day : Nat) :
    returnDeadline day false = some (passaFimDia (day + 14)) ∧
    retentionAllowed false false false = true ∧
    amountOwed paid day (passaFimDia (day + 14) + 3) = 2 * paid ∧ 2 * paid ≠ paid := by
  have late : ¬ passaFimDia (day + 14) + 3 ≤ passaFimDia (day + 14) := by omega
  refine ⟨rfl, rfl, ?_, ?_⟩
  · simp [amountOwed, refundDeadline, late]
  · simp only [Cents] at *; omega

/-! ## Article 13.º -/

/-- Source: DL 24/2014 [decreto] art. 13 n.º 2 (vigor 2022-05-28). The consumer bears the return cost unless the
supplier agreed to bear it or did not inform the consumer beforehand of that duty. -/
def consumerBearsReturnCost (supplierAgreed consumerInformed : Bool) : Bool :=
  !supplierAgreed && consumerInformed

/-! ## Article 15.º -/

/-- Source: DL 24/2014 [decreto] art. 15 n.º 1 and n.º 7 (vigor 2023-04-03). When the consumer wants the service to
start within the period and the contract imposes payment, the provider must obtain an express request with the
acknowledgement of loss of the right; off premises the request is on a durable medium. -/
def startRequestValid (contractImposesPayment expressRequest acknowledgesLoss offPremises durableMedium : Bool) :
    Bool :=
  !contractImposesPayment || (expressRequest && acknowledgesLoss && (!offPremises || durableMedium))

/-- Source: DL 24/2014 [decreto] art. 15 n.ºs 2-5 (vigor 2023-04-03). Amount owed by a consumer who withdraws after
asking for an early start: proportion of the total price for what was provided up to the communication
(n.ºs 2-3), market value of what was provided if the total price is excessive (n.º 4), nothing in the n.º 5 a)
cases (information of art. 4.º n.º 1 l) or n) missing, or no express request). -/
def proportionalAmount (totalPrice : Cents) (provided contracted : Nat) (priceExcessive : Bool)
    (marketValueProvided : Cents) (infoLorNGiven expressRequest : Bool) : Cents :=
  if !infoLorNGiven || !expressRequest then 0
  else if priceExcessive then marketValueProvided
  else if contracted = 0 then 0 else totalPrice * provided / contracted

/-- Source: DL 24/2014 [decreto] art. 15 n.º 5 b) (vigor 2023-04-03). Digital content not on a material medium:
the consumer bears no cost if prior consent, acknowledgement of loss or the confirmation is missing. -/
def digitalContentCostFree (priorConsent acknowledgedLoss confirmationGiven : Bool) : Bool :=
  !priorConsent || !acknowledgedLoss || !confirmationGiven

/-- With the contract price not excessive, the proportional amount never exceeds the total price. -/
theorem proportional_le_total (p : Cents) (hp : 0 ≤ p) (a c : Nat) (hac : a ≤ c) (mv : Cents) :
    proportionalAmount p a c false mv true true ≤ p := by
  simp only [Cents] at *
  simp only [proportionalAmount, Bool.not_true, Bool.or_false, Bool.false_eq_true, if_false]
  by_cases hc0 : c = 0
  · simp [hc0]; omega
  · simp only [hc0, if_false]
    have hc : (0 : Int) < c := by omega
    apply Int.ediv_le_of_le_mul hc
    exact Int.mul_le_mul_of_nonneg_left (by omega) hp

/-! ## Article 17.º -/

/-- Exception grounds of art. 17 n.º 1 a)-m). -/
structure ExceptionFacts where
  /-- a) service fully provided after express consent and acknowledgement of loss -/
  a_fullyProvidedWithConsent : Bool
  b_financialFluctuation : Bool
  c_personalised : Bool
  d_perishable : Bool
  e_sealedHygieneOpened : Bool
  f_inseparablyMixed : Bool
  g_alcoholFluctuating : Bool
  h_sealedMediaUnsealed : Bool
  /-- i) newspaper / periodical, excluding subscriptions -/
  i_periodicalNotSubscription : Bool
  j_publicAuction : Bool
  k_leisureFixedDate : Bool
  /-- l) digital content begun with consent, acknowledgement and confirmation -/
  l_digitalWithConsentAndConfirmation : Bool
  m_homeRepairRequested : Bool

/-- Source: DL 24/2014 [decreto] art. 17 n.º 1 (vigor 2023-04-03). The right of withdrawal is excluded when a
ground a)-m) applies, unless the parties agreed otherwise. -/
def withdrawalExcluded (f : ExceptionFacts) (agreedOtherwise : Bool) : Bool :=
  !agreedOtherwise &&
  (f.a_fullyProvidedWithConsent || f.b_financialFluctuation || f.c_personalised || f.d_perishable ||
   f.e_sealedHygieneOpened || f.f_inseparablyMixed || f.g_alcoholFluctuating || f.h_sealedMediaUnsealed ||
   f.i_periodicalNotSubscription || f.j_publicAuction || f.k_leisureFixedDate ||
   f.l_digitalWithConsentAndConfirmation || f.m_homeRepairRequested)

/-- Source: DL 24/2014 [decreto] art. 17 n.º 2 (vigor 2023-04-03). In a home repair / maintenance contract (m)),
withdrawal still applies to services beyond those requested and to goods other than indispensable spare parts. -/
def homeRepairItemWithdrawable (beyondRequested : Bool) (isGood indispensablePart : Bool) : Bool :=
  beyondRequested || (isGood && !indispensablePart)

/-- An agreement of the parties always restores the right. -/
theorem agreement_restores (f : ExceptionFacts) : withdrawalExcluded f true = false := by
  simp [withdrawalExcluded]

/-! ## Article 18.º -/

/-- Source: DL 24/2014 [decreto] art. 18 n.ºs 2-3 and 5 (vigor 1900-01-01). On fraudulent card use
the issuer restores the amounts within 60 days of the reasoned request, the last one passing from a
Sunday or holiday; contrary clauses are void. -/
def cardRestitutionDeadline (reasonedRequest : Nat) : Nat := passaFimDia (reasonedRequest + 60)

/-- Asked on 1 April 2026, the sixtieth day is Sunday, 31 May: the issuer has until 1 June. -/
example : Date.ofDays (cardRestitutionDeadline (Date.toDays ⟨2026, 4, 1⟩)) = ⟨2026, 6, 1⟩ := by
  decide +kernel

/-- Source: DL 24/2014 [decreto] art. 18 n.º 4 (vigor 1900-01-01). The issuer has recourse against the supplier only
if the supplier knew or should have known of the fraud (recourse against the fraudsters always). -/
def recourseAgainstSupplier (knewOrShouldHaveKnown : Bool) : Bool := knewOrShouldHaveKnown

/-! ## Article 19.º -/

/-- Source: DL 24/2014 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Performance within 30 days
counted from the day after conclusion (last day: conclusion + 30, passing from a Sunday or holiday),
unless agreed otherwise. -/
def performanceDeadline (concluded : Nat) (agreed : Option Nat) : Nat :=
  match agreed with
  | some d => d
  | none => passaFimDia (concluded + 30)

/-- Concluded on 1 May 2026, the thirtieth day is Sunday, 31 May: performance on 1 June is due. -/
example : Date.ofDays (performanceDeadline (Date.toDays ⟨2026, 5, 1⟩) none) = ⟨2026, 6, 1⟩ := by
  decide +kernel

/-- Source: DL 24/2014 [decreto] art. 19 n.ºs 2-3 (vigor 1900-01-01). On unavailability: refund
within 30 days of knowing, the last one passing from a Sunday or holiday; afterwards double, within
15 working days. -/
def unavailabilityOwed (paid : Cents) (knew refundDay : Nat) : Cents :=
  if refundDay ≤ passaFimDia (knew + 30) then paid else 2 * paid

/-- Unavailability known on 1 May 2026: a refund on 1 June is still the plain one. -/
example : unavailabilityOwed 100 (Date.toDays ⟨2026, 5, 1⟩) (Date.toDays ⟨2026, 6, 1⟩) = 100 := by
  decide +kernel

/-- Source: DL 24/2014 [decreto] art. 19 n.ºs 4-5 (vigor 1900-01-01). Substitution by an equivalent good or service
is allowed only if foreseen before or in the contract, expressly consented, and the consumer is informed in writing
that return costs on withdrawal fall on the supplier. -/
def substitutionAllowed (foreseen expressConsent informedInWriting : Bool) : Bool :=
  foreseen && expressConsent && informedInWriting

/-! ## Article 26.º -/

/-- Source: DL 24/2014 [decreto] art. 26 n.ºs 1-2 (vigor 1900-01-01). The prior communication to ASAE of sporadic
special sales is timely if made at least eight days before the start (`weekReading`: 8 days = one week). -/
def communicationTimely (communicated salesStart : Nat) (weekReading : Bool) : Bool :=
  let k := if weekReading then Law.Prazos.ccEff 8 else 8
  communicated + k ≤ salesStart

theorem week_reading_one_day_later (s : Nat) (h : 8 ≤ s) :
    communicationTimely (s - 7) s true = true ∧ communicationTimely (s - 7) s false = false := by
  simp [communicationTimely, Law.Prazos.ccEff]; omega

/-! ## Article 31.º -/

inductive Severity | muitoGrave | grave | leve
  deriving DecidableEq, Repr

/-- Source: DL 24/2014 [decreto] art. 31 n.ºs 1-3 (vigor 2023-04-03). Severity of the violation of article `art`,
número `n` (`none` = the article as a whole). Whole-article citations cover every número. -/
def severity (art : String) (n : Option Nat) : Option Severity :=
  let inN (l : List Nat) := match n with | some k => l.contains k | none => false
  if (art == "19" && inN [2, 3]) || (art == "28" && inN [1]) then some .muitoGrave
  else if ["4", "4-A", "4-B", "6", "9", "10", "21", "26"].contains art ||
      (art == "5" && inN [1, 2, 3, 4, 5, 6, 7]) || (art == "11" && inN [4]) ||
      (art == "12" && inN [1, 4, 5, 6]) then some .grave
  else if ["7", "8", "20", "23"].contains art || (art == "12" && inN [2]) || (art == "19" && inN [1]) then
    some .leve
  else none

/-- The same "double refund" duty is grave in art. 12 and muito grave in art. 19; the plain refund likewise. -/
theorem double_refund_asymmetry :
    severity "12" (some 6) = some .grave ∧ severity "19" (some 3) = some .muitoGrave ∧
    severity "12" (some 1) = some .grave ∧ severity "19" (some 2) = some .muitoGrave ∧
    severity "12" (some 9) = none := by decide

/-- Source: DL 24/2014 [decreto] art. 31 n.º 4 (vigor 2023-04-03). Ceiling share of annual turnover for widespread
infringements in coordinated actions: 4 % (milli-percent). -/
def widespreadRate : Rate := 4000

/-- Source: DL 24/2014 [decreto] art. 31 n.º 5 (vigor 2023-04-03). Fallback ceiling when turnover is unavailable:
2 000 000 EUR, in cents. -/
def fallbackCap : Cents := 200000000

/-- Source: DL 24/2014 [decreto] art. 31 n.ºs 4-5 (vigor 2023-04-03). Maximum coima for a widespread infringement:
4 % of annual turnover in the Member States concerned, or 2 000 000 EUR when that information is unavailable. -/
def widespreadCap (turnover : Option Cents) : Cents :=
  match turnover with
  | some t => scaled t widespreadRate / 100000
  | none => fallbackCap

/-- The fallback exceeds the 4 % ceiling exactly below 50 000 000 EUR of turnover. -/
theorem fallback_crossover (t : Int) (ht : 0 ≤ t) :
    widespreadCap (some t) < fallbackCap ↔ t < 5000000000 := by
  have key : (t * 4000 / 100000 : Int) < 200000000 ↔ t < 5000000000 := by
    constructor <;> intro h <;> omega
  exact key

end Law.Acts.DL_24_2014.P007
