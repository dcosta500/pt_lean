import Law.Common

/-!
# Regulamento da CMVM 2/2000 — Sistema de Indemnização aos Investidores (batch 007)

Articles formalized (all `[corpo]`): 2, 4, 5, 7, 8, 9, 11, 13, 14, 15.
Helper taken from outside the batch, read from the DB: art. 10 (base de cálculo: mean of the two
most recent values reported under art. 3, or the single value if only one was reported).

Units: money in cents, rates in milli-percent (`Law.Common`). Percentage amounts are kept exact in
units of 10⁻⁵ cent (`Law.scaled`); comparisons against a cents value multiply the latter by `100000`.
Rates used: 1 % = `1000`, 0,5 % = `500`, 2,5 % = `2500`, 2 ‰ = `200`, 1 ‰ = `100`,
107,5 % = `107500`, 92,5 % = `92500`.

Modelling choices and readings:
* Art. 10 mean of two values and the art. 11/13 "duodécimos" are floored to the cent; the
  statute gives no rounding rule.
* Art. 11 n.º 4 / 13 n.º 4 «calculada por duodécimos correspondentes ao mês em que aderiu»: read
  as 2 500 € × (13 − m)/12, i.e. the twelfths of the months from the month of adhesion to December
  (January → full 2 500 €). The text does not spell this out.
* Day periods (arts. 5, 11, 13, 15) are counted as calendar days from the trigger; whether CPA
  business-day counting applies is left out. Month periods (art. 14) use `addMonths`
  (same day, clamped to the month's length).
* Art. 2 n.º 4: currency conversion is assumed done (inputs in euros). A UCITS unit with no recent
  market price and no published NAV has no value under the text (`none`).
* Art. 9 n.º 1 pro-rata share is floored to 10⁻⁵ cent.
* Art. 15 is a spent transitional rule (adhesion at the entry into force in 2000, and the
  June-1999 base until the June-2000 report); it is formalized for completeness.

Notes (not findings):
* Art. 2: the DB text carries two versions of n.º 6 (a detailed per-account list and a shorter
  per-client list); a DB consolidation artefact. n.º 6 and n.º 7 (reporting format) are left out.
* Art. 4 n.º 3 points to art. 10 for the reduction brackets; art. 10 holds only the averaging base,
  so the brackets themselves are left to the Comissão Diretiva (`partialWaiver` input).
* Art. 13 n.º 4 ends with a stray `."` in the DB text.
* Art. 8 corridor: the 107,5 % test applies at constitution, modification and each update (n.º 4),
  while in between only a fall below 92,5 % forces a top-up (theorem `pledge_corridor`).

Findings: none.

Left out: art. 2 n.ºs 3, 5, 6, 7 (definition by reference, opinion on valuation, reporting format);
art. 5 n.º 2 (fitness of the representative, judgment); art. 8 n.ºs 2, 3, 8, 9, 10 (procedure);
art. 13 n.º 5 and art. 14 n.º 4 (procedure).
-/

namespace Law.Acts.Regulamento_da_CMVM_2_2000.P007

open Law

/-! ## Art. 10 (outside the batch) — base de cálculo -/

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Base for the potential liability, pledge and contributions: mean of the two most recent art. 3 values (most recent first); n.º 2: the single value if only one was reported. -/
def calcBase : List Cents → Option Cents
  | [] => none
  | [v] => some v
  | v1 :: v2 :: _ => some ((v1 + v2) / 2)

/-! ## Art. 2 — valuation of covered funds and instruments -/

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 2 n.º 2 e) (vigor 2013-05-01). Funds counted for repayment guarantees: only the part of the guaranteed amount exceeding the net value of the assets backing it. -/
def guaranteeFunds (guaranteed netAssets : Cents) : Cents :=
  if guaranteed > netAssets then guaranteed - netAssets else 0

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 2 n.º 2 c) (vigor 2013-05-01). Deposited funds earmarked for settling a purchase/subscription when the client ordered directly through another intermediary: counted only if the depositary received settlement instructions, and only to the extent needed. -/
def settlementFundsC (deposit needed : Cents) (instructionsReceived : Bool) : Cents :=
  if instructionsReceived then min deposit needed else 0

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 2 n.º 2 d) (vigor 2013-05-01). Same, when the intermediary received the order: counted only if it communicated the operation to the depositary, and only to the extent needed. -/
def settlementFundsD (deposit needed : Cents) (operationCommunicated : Bool) : Cents :=
  if operationCommunicated then min deposit needed else 0

inductive SecurityKind
  | ucitsUnit   -- unidades de participação em instituições de investimento colectivo
  | other
  deriving DecidableEq, Repr

/-- Inputs for valuing one transferable security (amounts already in euros, in cents). -/
structure SecurityData where
  kind : SecurityKind
  /-- Last price on the most liquid market and its age in days, if any. -/
  lastMarketPrice : Option (Nat × Cents)
  lastNav : Option Cents
  bestBid : Option Cents
  bestAsk : Option Cents
  acquisitionPrice : Option Cents
  nominal : Cents
  /-- Participant elects the valuation-model criterion of sub-paragraph iii). -/
  useModel : Bool
  modelValue : Cents

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 2 n.º 4 b) (vigor 2013-05-01). Valuation of a transferable security: last market price if there is one within the last 30 days; otherwise i) last NAV for UCITS units; ii) mean of best bid/ask, else acquisition price, else nominal; iii) a recognised model may replace ii). -/
def securityValue (s : SecurityData) : Option Cents :=
  match s.lastMarketPrice with
  | some (age, p) =>
    if age ≤ 30 then some p else fallback
  | none => fallback
where
  fallback : Option Cents :=
    match s.kind with
    | .ucitsUnit => s.lastNav
    | .other =>
      if s.useModel then some s.modelValue
      else match s.bestBid, s.bestAsk with
        | some b, some a => some ((b + a) / 2)
        | _, _ => some (s.acquisitionPrice.getD s.nominal)

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 2 n.º 4 d) (vigor 2013-05-01). Derivatives: client margins plus, where applicable, the balance of daily gains/losses; with no margins, the positive result the client would get on liquidation. -/
def derivativeValue (margins : Option Cents) (dailyBalance liquidationResult : Cents) : Cents :=
  match margins with
  | some m => m + dailyBalance
  | none => if liquidationResult > 0 then liquidationResult else 0

theorem guaranteeFunds_nonneg (g n : Cents) : 0 ≤ guaranteeFunds g n := by
  unfold guaranteeFunds; unfold Cents at *; split <;> omega

theorem guaranteeFunds_zero_of_covered (g n : Cents) (h : g ≤ n) : guaranteeFunds g n = 0 := by
  unfold guaranteeFunds; unfold Cents at *; split <;> omega

/-- A market price from the last 30 days always prevails: the model election of iii) cannot
displace it. -/
theorem recent_price_beats_model (s : SecurityData) (age : Nat) (p : Cents)
    (h : s.lastMarketPrice = some (age, p)) (hage : age ≤ 30) :
    securityValue s = some p := by
  simp [securityValue, h, hage]

/-- The model criterion of iii) only replaces ii): for UCITS units it never applies. -/
theorem model_irrelevant_for_ucits (s : SecurityData) (h : s.kind = .ucitsUnit) (b : Bool) :
    securityValue { s with useModel := b } = securityValue s := by
  cases hm : s.lastMarketPrice with
  | none => simp [securityValue, securityValue.fallback, hm, h]
  | some x =>
    obtain ⟨age, p⟩ := x
    by_cases ha : age ≤ 30 <;> simp [securityValue, securityValue.fallback, hm, h, ha]

/-! ## Art. 4 — annual running contribution -/

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 4 n.º 1 (vigor 2013-05-01). The annual contribution of an entity participating on 31 December of year `y` is due by 15 January of `y + 1`. -/
def annualDueDate (y : Nat) : Date := ⟨y + 1, 1, 15⟩

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 4 n.ºs 1, 2, 4 (vigor 2013-05-01). Annual contribution: 5 000 € for entities participating on 31 December of the previous year, less any total/partial waiver decided by the Comissão Diretiva (clamped to [0, 5 000 €]); entities legally barred from holding client money or instruments are exempt. -/
def annualContribution (participantOnDec31 legallyBarred : Bool) (waiver : Cents) : Cents :=
  if !participantOnDec31 || legallyBarred then 0
  else 500000 - max 0 (min waiver 500000)

theorem annualContribution_bounds (p b : Bool) (w : Cents) :
    0 ≤ annualContribution p b w ∧ annualContribution p b w ≤ 500000 := by
  unfold annualContribution; unfold Cents at *; split <;> omega

theorem barred_owes_nothing (p : Bool) (w : Cents) : annualContribution p true w = 0 := by
  simp [annualContribution]

/-! ## Art. 5 — representative for relations with the System -/

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 5 n.º 3 (vigor 2010-03-24). Any information to the System must be signed by at least one director or one of the designated persons. -/
def informationValidlySigned (signedByDirector signedByDesignated : Bool) : Bool :=
  signedByDirector || signedByDesignated

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 5 n.º 4 (vigor 2010-03-24). Any change to the designated persons or means of communication is communicated within 15 days after it occurs. -/
def changeDeadline (changeDate : Date) : Date := changeDate.addDays 15

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 5 n.º 4 (vigor 2010-03-24). Communication of a change is on time iff made by the deadline. -/
def changeCommunicatedOnTime (changeDate commDate : Date) : Bool :=
  decide (commDate ≤ changeDeadline changeDate)

/-! ## Art. 7 — potential liability -/

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 7 (vigor 1900-01-01). Potential liability to be booked with each art. 3 report: 1 % of the art. 10 base (exact, in 10⁻⁵ cent). -/
def potentialLiability (base : Cents) : Int := scaled base 1000

/-! ## Art. 8 — pledge -/

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 8 n.º 1 (vigor 2010-03-24). Pledge amount guaranteeing the art. 6 obligation: 0,5 % of the art. 10 base (exact, in 10⁻⁵ cent). -/
def pledgeAmount (base : Cents) : Int := scaled base 500

/-- Characteristics of a security offered in pledge. -/
structure PledgeSecurity where
  admittedRegulatedMarket : Bool
  /-- Issuer or guarantor for which credit institutions are exempt from specific credit-risk provisions. -/
  issuerProvisionExempt : Bool
  /-- Months to maturity at the constitution/modification/update date. -/
  monthsToMaturity : Nat
  extrajudicialExecutionAllowed : Bool

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 8 n.º 5 (vigor 2010-03-24). Only securities admitted to a regulated market, issued/guaranteed by provision-exempt entities, with maturity over 18 months at the relevant date, and whose governing law admits extrajudicial enforcement, may be pledged. -/
def pledgeEligible (s : PledgeSecurity) : Bool :=
  s.admittedRegulatedMarket && s.issuerProvisionExempt && decide (18 < s.monthsToMaturity)
    && s.extrajudicialExecutionAllowed

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 8 n.º 6 (vigor 2010-03-24). At constitution, modification and each update, the pledged securities (valued at the mean closing price of the last five sessions, in cents) must be worth at least 107,5 % of the pledge amount. -/
def pledgeSufficientAtUpdate (base value : Cents) : Bool :=
  decide (value * 100000 * 100000 ≥ pledgeAmount base * 107500)

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 8 n.º 7 (vigor 2010-03-24). Top-up duty: whenever the pledged securities are worth less than 92,5 % of the pledge amount, the participant must reinforce the pledge back to 107,5 %. -/
def pledgeTopUpRequired (base value : Cents) : Bool :=
  decide (value * 100000 * 100000 < pledgeAmount base * 92500)

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 8 n.º 6 (vigor 2010-03-24). Mean closing price of the last five sessions of the reference market. -/
def meanOfFive (c1 c2 c3 c4 c5 : Cents) : Cents := (c1 + c2 + c3 + c4 + c5) / 5

/-- A pledge that met the 107,5 % test never needs an immediate top-up, and for nonnegative
base there is a band [92,5 %, 107,5 %) where a pledge may persist between updates but could not
be constituted or updated. -/
theorem pledge_corridor (base value : Cents) (hb : 0 ≤ base) :
    (pledgeSufficientAtUpdate base value = true → pledgeTopUpRequired base value = false) := by
  unfold pledgeSufficientAtUpdate pledgeTopUpRequired pledgeAmount scaled
  intro h
  simp only [decide_eq_true_eq, decide_eq_false_iff_not] at *
  unfold Cents at *
  have : 0 ≤ base * 500 * 15000 := by
    have := Int.mul_nonneg (Int.mul_nonneg hb (by decide : (0:Int) ≤ 500)) (by decide : (0:Int) ≤ 15000)
    exact this
  omega

/-- The band is non-empty: on a base of 1 000 000 € (pledge 5 000 €), a pledge worth 5 000 €
(100 %) needs no top-up yet would fail the update test. -/
theorem pledge_band_example :
    pledgeTopUpRequired 100000000 500000 = false ∧
    pledgeSufficientAtUpdate 100000000 500000 = false := by decide

/-! ## Art. 9 — contributions when the System is triggered -/

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 9 n.º 1 (vigor 2010-03-24). Contribution: total indemnities × (participant's covered funds and instruments / all participants' covered funds and instruments, including the failing entity), capped at 2,5 % of the participant's base own funds (all in 10⁻⁵ cent). -/
def triggerContribution (totalIndemnities ownCovered allCovered ownFunds : Cents) : Int :=
  let share := if allCovered ≤ 0 then 0 else totalIndemnities * ownCovered * 100000 / allCovered
  min share (scaled ownFunds 2500)

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 9 n.º 2 (vigor 2010-03-24). Annual payment ceiling: 2 ‰ of the art. 10 base in the year of triggering (10⁻⁵ cent). -/
def annualPaymentCap (baseTriggerYear : Cents) : Int := scaled baseTriggerYear 200

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 9 n.º 2 (vigor 2010-03-24). Amount payable in a year: the outstanding contribution, up to the annual ceiling. -/
def payableThisYear (outstanding : Int) (baseTriggerYear : Cents) : Int :=
  max 0 (min outstanding (annualPaymentCap baseTriggerYear))

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 9 n.º 3 (vigor 2010-03-24). If the contribution due is below the annual ceiling, the participant keeps booked until year end a potential liability equal to the difference, up to 1 ‰ of the art. 10 base. -/
def residualLiability (contribution : Int) (baseTriggerYear : Cents) : Int :=
  if contribution < annualPaymentCap baseTriggerYear then
    min (annualPaymentCap baseTriggerYear - contribution) (scaled baseTriggerYear 100)
  else 0

theorem triggerContribution_le_cap (t o a f : Cents) :
    triggerContribution t o a f ≤ scaled f 2500 := by
  unfold triggerContribution; exact Int.min_le_right _ _

theorem residual_le_one_permille (c : Int) (b : Cents) (hb : 0 ≤ b) :
    residualLiability c b ≤ scaled b 100 := by
  unfold residualLiability
  split
  · exact Int.min_le_right _ _
  · unfold scaled; unfold Cents at *; omega

/-- For a nonnegative contribution, payment this year plus the residual liability never exceeds
the 2 ‰ ceiling. -/
theorem paid_plus_residual_le_cap (c : Int) (b : Cents) (hc : 0 ≤ c) (hb : 0 ≤ b) :
    payableThisYear c b + residualLiability c b ≤ annualPaymentCap b := by
  unfold payableThisYear residualLiability annualPaymentCap scaled
  unfold Cents at *
  split <;> omega

/-! ## Arts. 11 and 13 — adhesion of new entities -/

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 11 n.º 4 (vigor 2013-05-01). Entry contribution: 2 500 € computed by twelfths from the month of adhesion `m` (1–12) to December (reading: × (13 − m)/12, floored to the cent). -/
def entryContribution (m : Nat) : Cents := 250000 * ((13 - m : Nat) : Int) / 12

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 11 n.º 4 (vigor 2013-05-01). Payment of the entry contribution (and art. 5 compliance) within 20 days of the dispatch of the adhesion notice. -/
def entryPaymentDeadline (noticeSent : Date) : Date := noticeSent.addDays 20

inductive EntityClass
  | a_investmentFirmPT       -- art. 1 a), other than money/FX market brokers
  | moneyMarketBroker        -- sociedades mediadoras dos mercados monetário ou de câmbios
  | b_creditInstitutionPT
  | c_thirdCountryBranch
  | d_euBranch
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 11 n.ºs 1-2 (vigor 2013-05-01). Automatic adhesion date: CMVM registration date for art. 1 a)-c) entities (third-country branches only if not exempted under art. 12), Banco de Portugal registration date for money/FX market brokers; EU branches adhere only on request (art. 13). -/
def adhesionDate (c : EntityClass) (cmvmReg bdpReg : Date) (exemptedArt12 : Bool) : Option Date :=
  match c with
  | .a_investmentFirmPT | .b_creditInstitutionPT => some cmvmReg
  | .c_thirdCountryBranch => if exemptedArt12 then none else some cmvmReg
  | .moneyMarketBroker => some bdpReg
  | .d_euBranch => none

theorem entryContribution_january : entryContribution 1 = 250000 := by decide
theorem entryContribution_december : entryContribution 12 = 20833 := by decide

/-- The entry contribution decreases (weakly) with a later month of adhesion. -/
theorem entryContribution_antitone : ∀ m₁ m₂ : Fin 13, m₁ ≤ m₂ →
    entryContribution m₂.val ≤ entryContribution m₁.val := by decide

/-- Elements of an EU-branch adhesion request. -/
structure Art13Request where
  homeSchemeDescriptionCertified : Bool
  topUpCoverageIndicated : Bool
  juneDecemberValuesReported : Bool

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 13 n.º 2 (vigor 2013-05-01). An art. 1 d) adhesion request is complete iff it carries the certified description of the home scheme, the top-up coverage sought, and the covered values at end-June and end-December before the request. -/
def art13RequestComplete (r : Art13Request) : Bool :=
  r.homeSchemeDescriptionCertified && r.topUpCoverageIndicated && r.juneDecemberValuesReported

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 13 n.º 3 (vigor 2013-05-01). Decision deadline: 30 days from receipt of the request, or from receipt of complementary information requested (the later trigger restarts the count). -/
def art13DecisionDeadline (requestReceived : Date) (complementReceived : Option Date) : Date :=
  (complementReceived.getD requestReceived).addDays 30

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 13 n.º 4 (vigor 2013-05-01). EU branch: 2 500 € by twelfths from the adhesion month, within 20 days of dispatch of the decision notice, plus compliance with arts. 5 to 8. -/
def art13Payment (m : Nat) (noticeSent : Date) : Cents × Date :=
  (entryContribution m, noticeSent.addDays 20)

/-! ## Art. 14 — non-compliance by EU branches -/

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let tot := (t.m - 1) + k
  let y := t.y + tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Earliest date on which the System may send the exclusion pre-notice: one month after notifying the home supervisor, if non-compliance persists and the supervisor consents. -/
def earliestExclusionNotice (supervisorNotified : Date) (stillInBreach supervisorConsents : Bool) :
    Option Date :=
  if stillInBreach && supervisorConsents then some (addMonths supervisorNotified 1) else none

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Exclusion cannot take effect before 12 months' notice from the exclusion pre-notice. -/
def earliestExclusion (exclusionNotice : Date) : Date := addMonths exclusionNotice 12

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 14 n.º 3 (vigor 1900-01-01). After exclusion, claims from operations made before the exclusion date stay covered: funds until financial settlement; financial instruments for at most three months after exclusion. -/
def coveredAfterExclusion (isFunds : Bool) (operationDate exclusionDate settlementDate onDate : Date) :
    Bool :=
  decide (operationDate < exclusionDate) &&
    (if isFunds then decide (onDate ≤ settlementDate)
     else decide (onDate ≤ addMonths exclusionDate 3))

/-- Example: breach notified to the supervisor on 2024-01-31; pre-notice from 2024-02-29 at the
earliest, so exclusion cannot take effect before 2025-02-28. -/
example : (earliestExclusionNotice ⟨2024, 1, 31⟩ true true).map earliestExclusion =
    some ⟨2025, 2, 28⟩ := by decide

/-! ## Art. 15 — transitional provisions (spent) -/

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 15 n.º 5 (vigor 1900-01-01). Entities adhering at the entry into force pay 2 500 € (no twelfths) within 20 days of the dispatch of the notice. -/
def transitionalPayment (noticeSent : Date) : Cents × Date := (250000, noticeSent.addDays 20)

/-- Source: Regulamento da CMVM 2/2000 [corpo] art. 15 n.º 6 (vigor 1900-01-01). Until the June-2000 report is made, the base for the art. 7 and 8 amounts is the end-June-1999 value reported to the CMVM; afterwards, the art. 10 base. -/
def transitionalBase (june2000Reported : Bool) (june1999Value : Cents) (reports : List Cents) :
    Option Cents :=
  if june2000Reported then calcBase reports else some june1999Value

/-- The transitional payment is never below the twelfth-based entry contribution of art. 11
(months 1–12). -/
theorem transitional_ge_entry (m : Fin 12) (d : Date) :
    entryContribution (m.val + 1) ≤ (transitionalPayment d).1 := by
  simp only [transitionalPayment]; revert m; decide

end Law.Acts.Regulamento_da_CMVM_2_2000.P007
