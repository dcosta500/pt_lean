import Law.Common

/-!
# Varios batch 1917: Lei 88/2019 arts. 5, 14, 15, Portaria 50/1995 arts. 14, 15, Portaria 212/2008
# (annex I arts. 8, 16; annex II arts. 3, 4), Portaria 731/2009 arts. 5, 8, 11, Portaria 225-A/2015
# arts. 9, 12, 13-B, Portaria 167/2018 arts. 4, 5, Portaria 281/2019 arts. 2, 3, 4, 5, 7

## Articles formalized
* Lei 88/2019 (tobacco waste): art. 5 (180-day deadline for the incentive system), art. 14 (one-year
  transition for art. 4 n.ºs 1, 3, 4, 5; art. 11 in force one year after publication), art. 15 (municipal
  regulations adapted within one year). Publication 2019-09-03 (DB header); art. 16 (read): in force the day after.
* Portaria 50/1995 (EUROCONTROL route charges): art. 14 (60-day claim window, filing = receipt, no deduction
  or set-off without EUROCONTROL's consent), art. 15 (13,79 % simple daily late interest).
* Portaria 212/2008 annex I (retirement certificates fund, FCR): art. 8 (diversification and composition
  limits, n.º 8 exemption up to € 5 000 000, counterparty eligibility of n.º 9), art. 16 (annual information
  items, monthly disclosure by day 22 or next business day). Annex II art. 3 (valuation frequency, price date,
  foreign-market cut-off, accrual, pending trades), art. 4 (fair value basis; 30-day no-trade rule).
* Portaria 731/2009 (ICT competences of teachers): art. 5 (the three training packages, 15-hour minimum),
  art. 8 (digital competences certificate), art. 11 (competent authority, 15-day decision, reasoned refusal).
* Portaria 225-A/2015 (NOVA health consortium): arts. 9, 12, 13-B (composition counts checked against the
  stated totals, terms and renewals, presidency, meeting frequency). Entities a) to k) from art. 1 (read).
* Portaria 167/2018 (Porta de Entrada): art. 4 (required elements by case, IHRU deferral of n.º 5),
  art. 5 (urgent procedure, 90-day protocol deadline).
* Portaria 281/2019 (dangerous goods by road): arts. 2, 3, 4, 5 (bans by vehicle class, day, hour, road) and
  art. 7 (exempt cargoes and emergency windows). Vehicle classes from art. 1 (read): n.º 1 tankers,
  n.º 2 other heavy vehicles with orange plates.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Days are `Date` or day counts.
* Lei 88/2019 art. 14: "um ano a contar da data de entrada em vigor" (2019-09-04) is read as ending on the
  corresponding day 2020-09-04; "um ano após a publicação" (2019-09-03) as 2020-09-03. Art. 15 gives no
  trigger; it is read as running from entry into force.
* Portaria 50/1995 art. 15: the day basis of the annual rate is not stated; it is a parameter (`yearDays`).
  Result floored to the cent (the article does not say how to round).
* Portaria 212/2008 art. 8 n.º 5 a): «dos quais metade no mínimo» read two ways: half of the public debt
  actually held (`ptHalfOfHoldings`) or half of the 50 % floor, i.e. 25 % of the portfolio (`ptQuarterOfAssets`).
  The first is strictly stronger (`holdings_reading_stronger`, `pt_readings_differ`). Main definition uses
  the first (the literal antecedent of «dos quais» is the public-debt holding). N.º 8 «superior a cinco milhões»:
  exempt while the fund value is at most € 5 000 000. N.º 6 («adequada proporção») is a `Bool` input.
* Annex II art. 4: «30 dias antecedentes» = days ref−1 … ref−30; a last trade 30 days before still counts.
  Art. 2 n.º 5 (read) prevails («sem prejuízo»): rarely-quoted assets go to specialised-system prices.
  Non-traded and non-admitted assets go to presumed realisation value (art. 2 n.º 6, read).
* Portaria 731/2009 art. 5: only accredited actions count (n.º 2); a) counts courses, b) workshops, c) both.
  Art. 11 n.º 4: how the 15 days are counted is not stated here; the counting function is a parameter.
* Portaria 225-A/2015: maximum consecutive tenure = term × (1 + renewals).
* Portaria 167/2018 art. 4 n.º 1 lists elements «nomeadamente»: the list is a floor, encoded per case.
* Portaria 281/2019: hours are slots `h` = [h, h+1); "entre as 18 e as 21 horas" = slots 18, 19, 20. Weekday
  0 = Monday … 6 = Sunday (as `Date.weekday`). Holiday / eve / road membership are inputs.

## Findings
* `tanker_freer_on_saturday_holiday`, `tanker_freer_on_monday_holiday`: on a national holiday that
  falls on a Saturday or a Monday, from 18 to 21 h, on the roads of Portaria 281/2019 art. 3, the
  lighter class (art. 1 n.º 2) is banned while tankers (art. 1 n.º 1, the class the regime
  restricts most) may circulate. Art. 3 n.º 1 bans the first «de sextas-feiras, de domingos, de
  feriados nacionais e de vésperas de feriados nacionais»; art. 3 n.º 2 bans tankers only «de
  sextas-feiras e de vésperas de feriados nacionais». Leaving out holidays fits the all-day ban of
  art. 2 n.º 1, but art. 2 n.º 2 lifts it: «As restrições referidas no número anterior não se
  aplicam a feriados nacionais que ocorram a um sábado ou a uma segunda-feira». No other article
  bans tankers in those hours on those roads. The text of art. 2 is that of Portaria 163/2021,
  which is not in the DB; art. 3 is the original one.

## Notes (not findings)
* Lei 88/2019: art. 11 (sanctions) enters into force on 2020-09-03, one day before the art. 14 n.º 1 transition
  ends on 2020-09-04 (`sanctions_before_transition_end`). Harmless: during the transition the art. 4 duties do
  not bind, so there is nothing to sanction; and the exact day depends on the counting rule.
* Portaria 281/2019 art. 7 exempts only from arts. 2, 3, 4: the Ponte 25 de Abril window (art. 5) binds every
  cargo even in a declared strike, alert or energy crisis (`bridge_no_exception`); art. 8 special
  authorisations (read) also list only arts. 3 and 4 for loading. Apparently deliberate.
* Portaria 731/2009 art. 5: four 15-hour courses (60 h) qualify while three 24-hour courses (72 h) do not
  (`four_short_courses_beat_three_long`): a design cliff between alíneas a) and c).
* Portaria 225-A/2015: the alíneas add up exactly to the stated totals (7, 9) (`direction_has_seven`,
  `scientific_council_has_nine`).

## Left out
Portaria 212/2008 art. 8 n.ºs 1, 3, 10, art. 16 n.ºs 1, 3, 4 content (only the item checklists), annex II
art. 3 n.º 1 justification (input); Portaria 731/2009 art. 5 n.º 3 a), c), d), art. 11 n.ºs 2, 3, 6 a)
(procedure); Portaria 167/2018 art. 4 n.º 6, art. 5 n.º 4 (preferences); Portaria 225-A/2015 art. 12 n.º 3.
Lei 56/2019 arts. 4, 7 triaged (lists of acts declared not in force).
-/

namespace Law.Acts.Varios.P1917

open Law

/-! ## Lei 88/2019 -/

/-- Source: Lei 88/2019 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Entry into force (art. 16, read: the day after
publication on 2019-09-03), from which the art. 5 and art. 14 n.º 1 periods run. -/
def lei88EntryIntoForce : Date := ⟨2019, 9, 4⟩

/-- Source: Lei 88/2019 [corpo] art. 5 (vigor 1900-01-01). Deadline for the Government to create the Fundo
Ambiental incentive system: 180 days from entry into force. -/
def incentiveSystemDeadline : Date := Date.addDays lei88EntryIntoForce 180

/-- Source: Lei 88/2019 [corpo] art. 5 (vigor 1900-01-01). The incentive system was created on time. -/
def incentiveSystemOnTime (created : Date) : Bool := decide (created ≤ incentiveSystemDeadline)

theorem incentiveSystemDeadline_date : incentiveSystemDeadline = ⟨2020, 3, 2⟩ := by decide +kernel

/-- Source: Lei 88/2019 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Last day of the one-year transition for the
entities of art. 4 n.ºs 1, 3, 4, 5 (corresponding day of the following year). -/
def transitionEnd : Date := ⟨2020, 9, 4⟩

/-- Source: Lei 88/2019 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Which art. 4 paragraphs benefit from the
transition. -/
def art4ParaInTransition (n : Nat) : Bool := n == 1 || n == 3 || n == 4 || n == 5

/-- Source: Lei 88/2019 [corpo] art. 14 n.ºs 1, 3 (vigor 1900-01-01). The art. 4 n.º `n` duty binds on day `d`:
transitional paragraphs only after the transition ends (the Government's awareness campaigns run meanwhile). -/
def art4DutyBinds (n : Nat) (d : Date) : Bool :=
  if art4ParaInTransition n then decide (transitionEnd < d) else decide (lei88EntryIntoForce ≤ d)

/-- Source: Lei 88/2019 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Art. 11 (sanctions) enters into force one year
after publication (2019-09-03). -/
def art11InForce : Date := ⟨2020, 9, 3⟩

/-- Source: Lei 88/2019 [corpo] art. 15 (vigor 1900-01-01). Municipal regulations must be adapted within one year
(read as from entry into force): last day. -/
def municipalAdaptationDeadline : Date := ⟨2020, 9, 4⟩

/-- Source: Lei 88/2019 [corpo] art. 15 (vigor 1900-01-01). A municipal regulation on the matter was adapted on time. -/
def municipalAdaptedOnTime (adapted : Date) : Bool := decide (adapted ≤ municipalAdaptationDeadline)

/-- Note: sanctions are in force one day before the transition ends. -/
theorem sanctions_before_transition_end : art11InForce < transitionEnd ∧ art4DutyBinds 1 art11InForce = false := by
  decide

/-! ## Portaria 50/1995 -/

/-- Source: Portaria 50/1995 [decreto] art. 14 n.ºs 1-3 (vigor 1900-01-01). A claim about an invoice is admissible:
written, reasoned with supporting documents, and received by EUROCONTROL within 60 days of the invoice date. -/
def claimAdmissible (invoice received : Date) (written reasoned documented : Bool) : Bool :=
  written && reasoned && documented && decide (received.toDays ≤ invoice.toDays + 60)

/-- Source: Portaria 50/1995 [decreto] art. 14 n.ºs 4-5 (vigor 1900-01-01). Amount the user may withhold from an
invoice: the contested amount only if EUROCONTROL authorised it (a pending claim is not enough), and no set-off
against EUROCONTROL debts without its prior agreement. -/
def withholdable (contested setOff : Cents) (deductionAuthorised setOffAgreed : Bool) : Cents :=
  (if deductionAuthorised then contested else 0) + (if setOffAgreed then setOff else 0)

theorem claim_does_not_suspend (c s : Cents) : withholdable c s false false = 0 := by
  simp [withholdable]

/-- Source: Portaria 50/1995 [decreto] art. 15 (vigor 2024-12-17). Late-payment interest: 13,79 % a year, simple,
day by day on the amount owed (`yearDays` = day basis, not stated), in euro cents (floored). -/
def lateInterest (debt : Cents) (daysLate yearDays : Nat) : Cents :=
  debt * 13790 * daysLate / (100000 * yearDays)

theorem lateInterest_simple_one_year : lateInterest 100000 365 365 = 13790 := by decide

/-! ## Portaria 212/2008, annex I -/

/-- An exposure to one entity (groups of n.º 3 already merged): amount invested and the entity's equity, cents. -/
structure Exposure where
  amount : Int
  entityEquity : Int
  deriving Repr

/-- FCR portfolio, all amounts in cents. -/
structure Portfolio where
  fundValue : Int
  assets : Int
  publicDebt : Int
  ptPublicDebt : Int
  privateDebt : Int
  privateDebtInvestmentGrade : Bool
  equities : Int
  realEstateFunds : Int
  mixedFunds : Int
  unhedgedFx : Int
  allEuOecd : Bool
  holdsSocialSecurityOrStateDebt : Bool
  adequateShortTermLiquidity : Bool
  exposures : List Exposure
  deriving Repr

/-- Source: Portaria 212/2008 [anexo] art. 8 n.ºs 2-3 (vigor 2018-02-08). Each entity/group: at most 20 % of its
equity and 5 % of the portfolio assets. -/
def diversificationOk (p : Portfolio) : Bool :=
  p.exposures.all fun e => decide (100 * e.amount ≤ 20 * e.entityEquity ∧ 100 * e.amount ≤ 5 * p.assets)

/-- Source: Portaria 212/2008 [anexo] art. 8 n.º 5 a) (vigor 2018-02-08). Portuguese public debt at least half of
the public debt held (literal reading). -/
def ptHalfOfHoldings (p : Portfolio) : Bool := decide (p.publicDebt ≤ 2 * p.ptPublicDebt)

/-- Source: Portaria 212/2008 [anexo] art. 8 n.º 5 a) (vigor 2018-02-08). Alternative reading: half of the 50 %
floor, i.e. Portuguese public debt at least 25 % of the assets. -/
def ptQuarterOfAssets (p : Portfolio) : Bool := decide (p.assets ≤ 4 * p.ptPublicDebt)

/-- Source: Portaria 212/2008 [anexo] art. 8 n.º 5 a) (vigor 2018-02-08). At least 50 % in public debt (with the
Portuguese share under the chosen reading). -/
def publicDebtOk (p : Portfolio) (pt : Portfolio → Bool) : Bool :=
  decide (p.assets ≤ 2 * p.publicDebt) && pt p

/-- Source: Portaria 212/2008 [anexo] art. 8 n.º 5 b)-f) (vigor 2018-02-08). Maxima: private debt 40 % (all
issuers investment grade), equities 25 %, real-estate/infrastructure funds 10 %, mixed funds 10 %, unhedged
foreign currency 15 %. -/
def maximaOk (p : Portfolio) : Bool :=
  decide (100 * p.privateDebt ≤ 40 * p.assets) && (p.privateDebt == 0 || p.privateDebtInvestmentGrade) &&
  decide (100 * p.equities ≤ 25 * p.assets) && decide (100 * p.realEstateFunds ≤ 10 * p.assets) &&
  decide (100 * p.mixedFunds ≤ 10 * p.assets) && decide (100 * p.unhedgedFx ≤ 15 * p.assets)

/-- Source: Portaria 212/2008 [anexo] art. 8 n.º 8 (vigor 2018-02-08). Until the fund exceeds € 5 000 000,
n.º 2 and n.º 5 a) do not apply. -/
def smallFundExempt (p : Portfolio) : Bool := decide (p.fundValue ≤ 500000000)

/-- Source: Portaria 212/2008 [anexo] art. 8 n.ºs 2, 4-8 (vigor 2018-02-08). The portfolio complies. -/
def portfolioCompliant (p : Portfolio) (pt : Portfolio → Bool := ptHalfOfHoldings) : Bool :=
  p.allEuOecd && !p.holdsSocialSecurityOrStateDebt && p.adequateShortTermLiquidity && maximaOk p &&
  (smallFundExempt p || (diversificationOk p && publicDebtOk p pt))

/-- Source: Portaria 212/2008 [anexo] art. 8 n.º 9 (vigor 2018-02-08). A depositary or credit-risk counterparty
is eligible: EU-equivalent prudential rules and EEA location, OECD G10 location or investment grade. -/
def counterpartyEligible (prudentialEuEquivalent eea oecdG10 investmentGrade : Bool) : Bool :=
  prudentialEuEquivalent && (eea || oecdG10 || investmentGrade)

theorem holdings_reading_stronger (p : Portfolio) :
    publicDebtOk p ptHalfOfHoldings = true → publicDebtOk p ptQuarterOfAssets = true := by
  simp only [publicDebtOk, ptHalfOfHoldings, ptQuarterOfAssets, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- 80 % public debt of which 30 % Portuguese: compliant on the 25 % reading, not on the literal one. -/
def samplePortfolio : Portfolio :=
  { fundValue := 1000000000, assets := 100, publicDebt := 80, ptPublicDebt := 30, privateDebt := 20,
    privateDebtInvestmentGrade := true, equities := 0, realEstateFunds := 0, mixedFunds := 0, unhedgedFx := 0,
    allEuOecd := true, holdsSocialSecurityOrStateDebt := false, adequateShortTermLiquidity := true,
    exposures := [] }

theorem pt_readings_differ :
    portfolioCompliant samplePortfolio ptHalfOfHoldings = false ∧
    portfolioCompliant samplePortfolio ptQuarterOfAssets = true := by decide

theorem small_fund_needs_no_public_debt :
    portfolioCompliant { samplePortfolio with fundValue := 500000000, publicDebt := 0, ptPublicDebt := 0 } = true := by
  decide

/-- Source: Portaria 212/2008 [anexo] art. 16 n.ºs 1, 4 (vigor 2023-02-24). Annual information: five items to each
member (account, annual return, where the accounts are, unit value, IRS statement), two to each beneficiary
(supplement update, IRS statement). -/
def annualInfoComplete (isBeneficiary : Bool) (itemsGiven : Nat) : Bool :=
  if isBeneficiary then itemsGiven ≥ 2 else itemsGiven ≥ 5

/-- First day from `t` on which `isBiz` holds (searching at most `fuel` days). -/
def nextBusiness (isBiz : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => if isBiz t then t else nextBusiness isBiz (Date.addDays t 1) n

/-- Source: Portaria 212/2008 [anexo] art. 16 n.º 2 (vigor 2023-02-24). The monthly unit value must be disclosed
by day 22 of each month, or the next business day. -/
def unitValueDisclosureDeadline (isBiz : Date → Bool) (y m : Nat) : Date := nextBusiness isBiz ⟨y, m, 22⟩ 31

/-- Source: Portaria 212/2008 [anexo] art. 16 n.ºs 2-3 (vigor 2023-02-24). Monthly publication on time:
unit value, composition, units outstanding and unit value. -/
def monthlyDisclosureOk (isBiz : Date → Bool) (y m : Nat) (published : Date) (compositionAndUnits : Bool) : Bool :=
  compositionAndUnits && decide (published ≤ unitValueDisclosureDeadline isBiz y m)

/-- With weekends as the only non-business days, November 2026's deadline (day 22 is a Sunday) is the 23rd. -/
example : unitValueDisclosureDeadline (fun t => decide (Date.weekday t < 5)) 2026 11 = ⟨2026, 11, 23⟩ := by decide

/-! ## Portaria 212/2008, annex II -/

/-- Last day up to `t` on which `isBiz` holds (searching at most `fuel` days back). -/
def prevBusiness (isBiz : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => if isBiz t then t else prevBusiness isBiz (Date.ofDays (t.toDays - 1)) n

/-- Source: Portaria 212/2008 [anexo2] art. 3 n.º 1 (vigor 1900-01-01). Valuation at least monthly, unless the
nature of the instrument (e.g. low liquidity) justifies another periodicity. -/
def valuationFrequencyOk (monthsBetweenValuations : Nat) (justifiedByNature : Bool) : Bool :=
  monthsBetweenValuations ≤ 1 || justifiedByNature

/-- Source: Portaria 212/2008 [anexo2] art. 3 n.º 2 (vigor 1900-01-01). Price date: the reference date, or the
immediately preceding business day when it is not one. -/
def priceDate (isBiz : Date → Bool) (ref : Date) : Date :=
  if isBiz ref then ref else prevBusiness isBiz (Date.ofDays (ref.toDays - 1)) 31

/-- Source: Portaria 212/2008 [anexo2] art. 3 n.ºs 3, 5 (vigor 1900-01-01). A transaction enters the valuation:
up to the reference date (even if unsettled); for foreign markets with different hours the manager may use
only those done by the end of the business day before the valuation. -/
def tradeCounted (isBiz : Date → Bool) (foreignCutoffUsed : Bool) (trade valuation : Date) : Bool :=
  if foreignCutoffUsed then decide (trade ≤ prevBusiness isBiz (Date.ofDays (valuation.toDays - 1)) 31)
  else decide (trade ≤ valuation)

/-- Source: Portaria 212/2008 [anexo2] art. 3 n.º 4 (vigor 1900-01-01). Days of accrued interest of a fixed-income
security: from the last coupon to the valuation reference date. -/
def accruedInterestDays (lastCoupon ref : Date) : Nat := ref.toDays - lastCoupon.toDays

inductive Basis
  | closingOrReferencePrice
  | primaryExchangePrice
  | specialisedSystemPrice
  | presumedRealisationValue
  deriving DecidableEq, Repr

/-- Source: Portaria 212/2008 [anexo2] art. 4 n.ºs 1-3 (vigor 1900-01-01). Fair-value basis of an instrument:
admitted and traded in the 30 preceding days → closing/reference price (primary exchange if multi-listed);
not traded in that period → treated as not admitted (realisation value, art. 2 n.º 6), save the art. 2 n.º 5
case of rarely-quoted assets (specialised-system prices). `daysSinceLastTrade = none`: never traded. -/
def valuationBasis (admitted multiListed rarelyQuoted : Bool) (daysSinceLastTrade : Option Nat) : Basis :=
  if !admitted then .presumedRealisationValue
  else if rarelyQuoted then .specialisedSystemPrice
  else match daysSinceLastTrade with
    | some d => if d ≤ 30 then (if multiListed then .primaryExchangePrice else .closingOrReferencePrice)
                else .presumedRealisationValue
    | none => .presumedRealisationValue

theorem day31_cliff :
    valuationBasis true false false (some 30) = .closingOrReferencePrice ∧
    valuationBasis true false false (some 31) = .presumedRealisationValue := by decide

/-! ## Portaria 731/2009 -/

structure TrainingAction where
  workshop : Bool
  hours : Nat
  accredited : Bool
  deriving Repr

def totalHours (l : List TrainingAction) : Nat := (l.map (·.hours)).foldr (· + ·) 0

/-- Source: Portaria 731/2009 [decreto] art. 5 n.ºs 1-2 (vigor 2013-11-02). Level-2 ICT training complete:
among accredited actions, a) 4 courses totalling 60 h, b) 3 workshops totalling 90 h, or c) 3 courses and/or
workshops totalling 75 h (each a minimum). -/
def ictTrainingComplete (l : List TrainingAction) : Bool :=
  let acc := l.filter (·.accredited)
  let courses := acc.filter (!·.workshop)
  let workshops := acc.filter (·.workshop)
  (courses.length ≥ 4 && totalHours courses ≥ 60) ||
  (workshops.length ≥ 3 && totalHours workshops ≥ 90) ||
  (acc.length ≥ 3 && totalHours acc ≥ 75)

/-- Source: Portaria 731/2009 [decreto] art. 5 n.º 3 b) (vigor 2013-11-02). An action can obtain the n.º 2 b)
opinion only with at least 15 presential hours. -/
def opinionEligible (presentialHours : Nat) : Bool := presentialHours ≥ 15

theorem four_short_courses_beat_three_long :
    ictTrainingComplete (List.replicate 4 ⟨false, 15, true⟩) = true ∧
    ictTrainingComplete (List.replicate 3 ⟨false, 24, true⟩) = false := by decide

/-- A continuing-training action in the ICT domain. -/
structure IctAction where
  date : Date
  hours : Nat
  passed : Bool
  deriving Repr

/-- Source: Portaria 731/2009 [decreto] art. 8 n.º 2 c) i) (vigor 2013-11-02). ICT training hours with
aproveitamento completed from 2000-01-01. -/
def ictHoursSince2000 (l : List IctAction) : Nat :=
  ((l.filter fun a => a.passed && decide ((⟨2000, 1, 1⟩ : Date) ≤ a.date)).map (·.hours)).foldr (· + ·) 0

/-- Source: Portaria 731/2009 [decreto] art. 8 n.º 2 (vigor 2013-11-02). Digital competences certificate:
a) professional validation (group 550 qualification, ICT coordinator, PTE responsible teacher), b) associated
qualifications (informatics degree, ICT trainer certificate, annex III diploma), or c) training path (≥ 50 ICT
hours since 2000, a level-1 course, or both mandatory level-2 courses). -/
def digitalCertificateEligible (group550 ictCoordinator pteResponsible : Bool)
    (informaticsDegree ictTrainer annexIII : Bool)
    (actions : List IctAction) (level1Course bothLevel2 : Bool) : Bool :=
  (group550 || ictCoordinator || pteResponsible) ||
  (informaticsDegree || ictTrainer || annexIII) ||
  (decide (ictHoursSince2000 actions ≥ 50) || level1Course || bothLevel2)

inductive Applicant | teacher | schoolDirector | trainingCentreDirector
  deriving DecidableEq, Repr

inductive CertAuthority | trainingCentreDirector | dgaeDirectorGeneral
  deriving DecidableEq, Repr

/-- Source: Portaria 731/2009 [decreto] art. 11 n.ºs 1, 6, 7 (vigor 2013-11-02). Who grants the certificate:
the director of the school-association training centre, except for that director (DGAE Director-General). -/
def certAuthority : Applicant → CertAuthority
  | .trainingCentreDirector => .dgaeDirectorGeneral
  | _ => .trainingCentreDirector

/-- Source: Portaria 731/2009 [decreto] art. 11 n.º 4 (vigor 2013-11-02). Decision within 15 days of receiving the
requested elements (`advance` = how the days are counted). -/
def decisionDeadline (advance : Date → Nat → Date) (elementsReceived : Date) : Date := advance elementsReceived 15

/-- Source: Portaria 731/2009 [decreto] art. 11 n.º 5 (vigor 2013-11-02). A refusal must be reasoned and notified
to the applicant. -/
def refusalDuly (granted reasoned notified : Bool) : Bool := granted || (reasoned && notified)

/-! ## Portaria 225-A/2015 -/

inductive Entity | a | b | c | d | e | f | g | h | i | j | k
  deriving DecidableEq, Repr

inductive Seat
  | head (x : Entity)
  | acesRepresentative
  | coopted
  | appointedBy (who : String)
  | founderAppointee (x : Entity)
  | cooperationCouncilAppointee (n : Nat)
  | affiliateRepresentative (x : Entity)
  deriving DecidableEq, Repr

/-- Source: Portaria 225-A/2015 [corpo] art. 9 n.º 1 (vigor 2021-08-03). Direction: heads of entities a)-d) and
f), one ACES representative, one co-opted member. -/
def directionSeats : List Seat :=
  [.head .a, .head .b, .head .c, .head .d, .head .f, .acesRepresentative, .coopted]

theorem direction_has_seven : directionSeats.length = 7 := by decide

/-- Source: Portaria 225-A/2015 [corpo] art. 9 n.º 2 (vigor 2021-08-03). The president is elected among the heads
of entities a) and b). -/
def directionPresidentEligible (s : Seat) : Bool := s == .head .a || s == .head .b

/-- Source: Portaria 225-A/2015 [corpo] arts. 9 n.ºs 3-4, 12 n.º 4, 13-B n.º 3 (vigor 2021-08-03). May a member
start another consecutive term, given terms already served and the number of renewals allowed? -/
def mayStartTerm (termsServed renewals : Nat) : Bool := termsServed < 1 + renewals

/-- Source: Portaria 225-A/2015 [corpo] arts. 9 n.ºs 3-4, 12 n.º 4, 13-B n.º 3 (vigor 2021-08-03). Maximum
consecutive years: ACES representative 1 + 3 renewals; co-opted 3, not renewable; scientific council and
cooperation council 3 + 2 renewals. -/
def maxConsecutiveYears (termYears renewals : Nat) : Nat := termYears * (1 + renewals)

theorem tenures :
    maxConsecutiveYears 1 3 = 4 ∧ maxConsecutiveYears 3 0 = 3 ∧ maxConsecutiveYears 3 2 = 9 := by decide

/-- Source: Portaria 225-A/2015 [corpo] art. 12 n.º 1 (vigor 2021-08-03). Scientific and strategic council: one
each by the science minister, health minister, NOVA rector, ARS LVT; one by each founder (a, b); three by the
cooperation council. -/
def scientificCouncilSeats : List Seat :=
  [.appointedBy "science minister", .appointedBy "health minister", .appointedBy "NOVA rector",
   .appointedBy "ARSLVT", .founderAppointee .a, .founderAppointee .b,
   .cooperationCouncilAppointee 1, .cooperationCouncilAppointee 2, .cooperationCouncilAppointee 3]

theorem scientific_council_has_nine : scientificCouncilSeats.length = 9 := by decide

/-- Source: Portaria 225-A/2015 [corpo] art. 13-B n.º 1 (vigor 2021-08-03). Cooperation council: one representative
of each affiliate g)-k). -/
def cooperationCouncilSeats : List Seat := [.g, .h, .i, .j, .k].map .affiliateRepresentative

theorem cooperation_council_has_five : cooperationCouncilSeats.length = 5 := by decide

/-- Source: Portaria 225-A/2015 [corpo] arts. 9 n.º 5, 12 n.º 5, 13-B n.º 4 (vigor 2021-08-03). Minimum ordinary
meetings a year: direction monthly (12), scientific council 4, cooperation council every two months (6). -/
def minOrdinaryMeetingsPerYear : Nat × Nat × Nat := (12, 4, 6)

/-! ## Portaria 167/2018 -/

inductive Doc
  | regionOrMunicipalityProposal | householdIdentification | incapacityCertificate | noAssetsDeclaration
  | incomeProof | taxConsent | coOwnersDeclaration | loanRepaymentPlan
  | ownerTenantAgreement | ownerConsent | ownerCoOwnersDeclaration
  | municipalVulnerabilityDeclaration | victimDeclaration
  deriving DecidableEq, Repr

structure Case where
  rentedHomeRehab : Bool          -- n.º 2 (art. 15.º-A DL 29/2018)
  incapacityPct : Nat             -- n.º 1 c)
  thirdPartyRights : Bool         -- n.º 1 g)
  art16n4or5 : Bool               -- n.º 1 h)
  vulnerableUnder1oDireito : Bool -- n.º 3
  domesticViolenceOrTrafficking : Bool -- n.º 4
  deriving Repr

/-- Source: Portaria 167/2018 [corpo] art. 4 n.ºs 1-4 (vigor 2021-02-24). Elements needed to instruct a Porta de
Entrada application (a floor: «nomeadamente»). -/
def requiredDocs (c : Case) : List Doc :=
  let incap := if c.incapacityPct ≥ 60 then [Doc.incapacityCertificate] else []
  let base :=
    if c.rentedHomeRehab then
      [Doc.ownerTenantAgreement, .householdIdentification] ++ incap ++
      [.noAssetsDeclaration, .incomeProof, .taxConsent, .ownerConsent, .ownerCoOwnersDeclaration]
    else
      [Doc.regionOrMunicipalityProposal, .householdIdentification] ++ incap ++
      [.noAssetsDeclaration, .incomeProof, .taxConsent] ++
      (if c.thirdPartyRights then [.coOwnersDeclaration] else []) ++
      (if c.art16n4or5 then [.loanRepaymentPlan] else [])
  base ++ (if c.vulnerableUnder1oDireito then [.municipalVulnerabilityDeclaration] else []) ++
    (if c.domesticViolenceOrTrafficking then [.victimDeclaration] else [])

/-- Source: Portaria 167/2018 [corpo] art. 4 n.º 5 (vigor 2021-02-24). Elements due at submission: IHRU may define
which elements are needed or may come later, given the specificity of the case (e.g. no income, urgency). -/
def docsDueAtSubmission (c : Case) (ihruDefinesElements : Bool) (deferredByIhru : Doc → Bool) : List Doc :=
  if ihruDefinesElements then (requiredDocs c).filter (fun d => !deferredByIhru d) else requiredDocs c

theorem incapacity_threshold_60 (c : Case) (h : c.incapacityPct = 59) :
    Doc.incapacityCertificate ∉ requiredDocs c := by
  unfold requiredDocs
  simp only [h]
  cases c.rentedHomeRehab <;> cases c.thirdPartyRights <;> cases c.art16n4or5 <;>
    cases c.vulnerableUnder1oDireito <;> cases c.domesticViolenceOrTrafficking <;> decide

/-- Source: Portaria 167/2018 [corpo] art. 5 n.ºs 2-3 (vigor 2023-12-08). Urgent regime: after an unforeseeable or
exceptional event leaves people without housing or any alternative, and the municipality informs IHRU, support
is given without instruction or contract formalities until the art. 20.º-A n.º 5 communication. -/
def instructionDispensed (unforeseeableEvent noHousingNoAlternative municipalityInformed communicationMade : Bool) : Bool :=
  unforeseeableEvent && noHousingNoAlternative && municipalityInformed && !communicationMade

/-- Source: Portaria 167/2018 [corpo] art. 5 n.º 5 (vigor 2023-12-08). The application must fall within a protocol in
force or one concluded within 90 days after payment of the support. -/
def protocolTimely (protocolInForce : Bool) (payment concluded : Date) : Bool :=
  protocolInForce || decide (concluded.toDays ≤ payment.toDays + 90)

/-! ## Portaria 281/2019 -/

/-- Art. 1 (read): n.º 1 tankers carrying dangerous goods; n.º 2 other heavy vehicles with orange plates. -/
inductive VClass | tanker | otherSignalled
  deriving DecidableEq, Repr

structure Slot where
  weekday : Nat      -- 0 = Monday … 6 = Sunday
  holiday : Bool     -- national holiday
  holidayEve : Bool  -- eve of a national holiday
  month : Nat
  hour : Nat         -- slot [hour, hour + 1)
  deriving Repr

structure Place where
  art3Road : Bool
  art4InboundRoad : Bool
  bridge25Abril : Bool
  deriving Repr

/-- Source: Portaria 281/2019 [corpo] art. 2 (vigor 2021-07-30). Tankers banned all day on Sundays and national
holidays on the whole mainland network, except holidays falling on a Saturday or Monday. -/
def art2Ban (v : VClass) (s : Slot) : Bool :=
  v == .tanker && (s.weekday == 6 || (s.holiday && s.weekday != 5 && s.weekday != 0))

/-- Source: Portaria 281/2019 [corpo] art. 3 (vigor 1900-01-01). On the listed roads, 18-21 h: art. 1 n.º 2 vehicles
on Fridays, Sundays, holidays and holiday eves; tankers on Fridays and holiday eves. -/
def art3Ban (v : VClass) (p : Place) (s : Slot) : Bool :=
  p.art3Road && 18 ≤ s.hour && s.hour < 21 &&
  (match v with
   | .otherSignalled => s.weekday == 4 || s.weekday == 6 || s.holiday || s.holidayEve
   | .tanker => s.weekday == 4 || s.holidayEve)

/-- Source: Portaria 281/2019 [corpo] art. 4 (vigor 1900-01-01). Both classes banned on Mondays 7-10 h on the
listed inbound roads to Lisbon and Porto, except in July and August. -/
def art4Ban (p : Place) (s : Slot) : Bool :=
  p.art4InboundRoad && s.weekday == 0 && 7 ≤ s.hour && s.hour < 10 && s.month != 7 && s.month != 8

/-- Source: Portaria 281/2019 [corpo] art. 5 (vigor 2021-07-30). Ponte 25 de Abril and north viaduct: allowed only
2-5 h. -/
def art5Ban (p : Place) (s : Slot) : Bool := p.bridge25Abril && !(2 ≤ s.hour && s.hour < 5)

inductive Cargo
  | dgForHealthUnits | dgForForces | fuelAirportsPorts | fuelCivilProtectionBases | dgRefineriesShips
  | lngForUag | strategicReserves | other
  deriving DecidableEq, Repr

/-- Source: Portaria 281/2019 [corpo] art. 7 n.º 1 (vigor 2021-07-30). Exempt cargoes. -/
def cargoExempt (c : Cargo) : Bool := c != .other

/-- Source: Portaria 281/2019 [corpo] art. 7 n.º 2 a) (vigor 2021-07-30). Strike window: from three days before a
strike affecting fuel distribution until the end set by despacho (strike plus recovery). -/
def strikeWindow (day strikeStart windowEnd : Nat) : Bool := strikeStart ≤ day + 3 && day ≤ windowEnd

/-- Source: Portaria 281/2019 [corpo] art. 7 n.º 2 (vigor 2021-07-30). All vehicles exempt: strike window, declared
alert/contingency/calamity, or declared energy crisis. -/
def emergencyExempt (inStrikeWindow civilProtectionSituation energyCrisis : Bool) : Bool :=
  inStrikeWindow || civilProtectionSituation || energyCrisis

/-- Source: Portaria 281/2019 [corpo] arts. 2, 3, 4, 5, 7 (vigor 2021-07-30). Circulation forbidden: arts. 2-4 unless
an art. 7 exemption applies; art. 5 always. -/
def forbidden (v : VClass) (c : Cargo) (emergency : Bool) (p : Place) (s : Slot) : Bool :=
  ((art2Ban v s || art3Ban v p s || art4Ban p s) && !(cargoExempt c || emergency)) || art5Ban p s

def onArt3Road : Place := ⟨true, false, false⟩

/-- Finding: on a Saturday holiday, at 19 h, on an art. 3 road, the lighter class is banned and
tankers are not. -/
theorem tanker_freer_on_saturday_holiday :
    let s : Slot := ⟨5, true, false, 6, 19⟩
    forbidden .otherSignalled .other false onArt3Road s = true ∧
    forbidden .tanker .other false onArt3Road s = false := by decide

/-- Finding: the same on a Monday holiday (which is not itself a holiday eve). -/
theorem tanker_freer_on_monday_holiday :
    let s : Slot := ⟨0, true, false, 6, 19⟩
    forbidden .otherSignalled .other false onArt3Road s = true ∧
    forbidden .tanker .other false onArt3Road s = false := by decide

/-- On any other holiday (not on a Saturday or a Monday), tankers are banned whenever the lighter
class is. -/
theorem tanker_at_least_as_restricted_other_holidays (wd h : Nat) (eve : Bool) (m : Nat)
    (hw : wd ≠ 0 ∧ wd ≠ 5) (p : Place) :
    art3Ban .otherSignalled p ⟨wd, true, eve, m, h⟩ = true →
    (art2Ban .tanker ⟨wd, true, eve, m, h⟩ || art3Ban .tanker p ⟨wd, true, eve, m, h⟩) = true := by
  intro _
  have h0 : (wd != 0) = true := by simp [hw.1]
  have h5 : (wd != 5) = true := by simp [hw.2]
  simp [art2Ban, h0, h5]

/-- Note: art. 7 does not reach the bridge window. -/
theorem bridge_no_exception (v : VClass) (c : Cargo) (e : Bool) :
    forbidden v c e ⟨false, false, true⟩ ⟨2, false, false, 6, 12⟩ = true := by
  cases v <;> cases c <;> cases e <;> decide

end Law.Acts.Varios.P1917
