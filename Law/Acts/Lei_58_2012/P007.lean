import Law.Common

/-!
# Lei 58/2012 (regime extraordinário de proteção de devedores de crédito à habitação), batch 007

## Articles formalized
3 (definitions used in the computations: effort rate, gross annual income, large family), 4 (requirements of
applicability, value ceilings by location coefficient), 5 (household in a very difficult economic situation:
unemployment or 35 % income drop, effort-rate thresholds 45/50/40 %, financial assets below half the income, real
estate, income cap 14 × SMN parcels), 8 (access request: until the end of the opposition period or the executive sale,
15-day answer, 20-day documents), 10 (restructuring plan: measures, 25 days, effort ceiling, no new charges),
11 (partial grace 12-48 months, residual value up to 30 %, retroactivity), 12 (extension up to 50 years from the
contract and before the oldest borrower turns 75), 13 (spread reduction, floor 0,25 %, 48 months), 16 (30 days to
negotiate, loss of the right to substitutive measures), 19 (complementary measures: triggers, total grace up to 12
months, 30 days, optional for the bank), 20 (substitutive measures: triggers, the only refusal grounds, state of the
property, 60 days to cure), 22 (procedure for the substitutive measure: 30 + 30 days, permitted refusals, 15-day
answers), 25 (six-month deferral of the dação), 36 (contraordenação, negligence halves the limits), 38 (regime in force
until 2015-12-31), 39 (evaluation commission: quorum, convening, reports, 2015-10-15), 40 (application in time,
survival after 2015-12-31, three-year benefit period).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`, 1 % = 1000). Day periods are calendar days via
  `Date.addDays` (the statute does not say otherwise); year periods move the year field (a 29 February start is not
  normalised). Facts left to judgment ("adequadas", "bom estado de conservação") are named `Bool` inputs.
* 3 m): effort = monthly instalment / (gross annual income / 12); "≥ t" is computed by cross-multiplication.
* 4 c): location coefficients are counted in hundredths. The brackets "até 1,4", "entre 1,5 e 2,4", "entre 2,5 e
  3,5" are read inclusively. CIMI art. 42 n.º 1 lets the coefficient take any value between 0,4 and 3,5 (0,35 for
  dispersed rural housing); nothing in the DB text limits it to one decimal.
* 5 n.º 1 b): a large family that also has dependents falls under i) and iii). For the access test both readings
  (special rule iii) prevails, or the lowest applicable threshold) give 40 % (`acesso_leituras_coincidem`). Arts. 10
  n.º 2, 15 n.º 2 and 18 use the same thresholds as *ceilings* ("superior aos limites"); there the two readings differ
  (40 % or 45 %) for such a family (`teto_leituras_diferem`). We use the special-rule reading.
* 5 n.º 1 b) "tenha aumentado para": kept as a `Bool` (the effort has increased) plus the threshold test.
* 5 n.º 1 e): the borrower counts 100 % (120 % if alone), every other adult 70 %, every minor 50 % of the SMN; the cap
  is 14 times the sum. SMN is a parameter. The cap strictly increases with each added member
  (`teto_rendimento_cresce_*`), but adding the first member raises it by less than that member's parcel, because the
  borrower's 120 % drops to 100 % (`primeiro_membro_menos_que_parcela`).
* 8 n.º 2: "até ao final do prazo para a oposição ... ou até à venda executiva ..., caso não tenha havido lugar a
  reclamações de créditos por outros credores": the second limit is read as available only without such claims.
* 12 n.º 2 "antes de o mutuário mais idoso perfazer 75 anos": maturity strictly before the 75th birthday.
* 13 n.º 1 "redução do spread até ao limite mínimo de 0,25 %": read as a floor on the reduced spread. The other
  reading (a reduction of at most 0,25 points) gives different answers (`spread_leituras_diferem`).
* 16 n.º 2 "cujo cumprimento se presuma viável nos termos do n.º 2 do artigo anterior": art. 15 n.º 2 (read from the
  DB) only presumes *inviability* when the effort exceeds the art. 5 n.º 1 b) limits; viability is read as the
  converse (effort within the limits).
* 25 n.º 5 "mais de três prestações seguidas" vs. 19 n.º 1 b) "três prestações seguidas": exactly three missed
  instalments start the complementary-measures negotiation without removing the deferral right
  (`tres_prestacoes_fronteira`). Two distinct thresholds, not an inconsistency.
* 36: art. 210 RGICSF is cited "na redação dada pela Lei n.º 28/2009", which is not in the DB. The coima frame is a
  parameter; `rgicsfCurrentFrame` holds the only version in the DB (vigor 2022-12-10, 3 000-1 500 000 € for a legal
  person). DL 51/2007 and DL 171/2008, also cited, are not used.
* 38 limits the regime to 2015-12-31; 40 n.º 3 keeps it for procedures started by that date. Encoded as stated.
* 40 n.º 1: the publication date is the one of the DRE header (2012-11-09).

## Findings
* 4 c) (`coeficiente_lacuna`, `coeficiente_lacuna_2`): the ceilings on the property value are fixed
  for a «coeficiente de localização até 1,4», «entre 1,5 e 2,4» and «entre 2,5 e 3,5». A property
  whose coefficient lies strictly between 1,4 and 1,5 (or 2,4 and 2,5), e.g. 1,45, has no ceiling.
  Coefficients with two decimals are possible: CIMI (DL 287/2003, annex) art. 42 n.º 1 has them vary
  between 0,4 and 3,5 and lets them «ser reduzido para 0,35». The regime was in force until
  2015-12-31 (art. 38 n.º 1). Only the gap is claimed, not its effect: the text does not say whether
  requirement c) then fails or limits nothing.

## Notes (not findings)
* `art4Applies_eq_false_sem_teto` is not a finding: that the household is excluded whatever the
  property value follows from `art4Applies`, which takes requirement c) as not met when there is no
  ceiling. The requirement is that the value «não exceda» the ceiling: without one, it can also be
  read as limiting nothing.
* 4 d) is revoked; nothing encoded.
* 10 n.º 2: a plan that brings the effort down exactly to the threshold is admissible and the household still meets
  5 n.º 1 b) (`plano_no_limiar`): ceiling and access threshold coincide.

## Left out
The definitional content of 3 a)-l) other than what the computations need (household composition is an input), the
list of options in 10 n.º 1 beyond requiring at least one, the consolidation details of 10 n.ºs 3-6 (only n.º 5's
"cannot refuse" is encoded), 39 n.ºs 1-2 and 5-8 (composition, information flows; only the count of six members is
used), 38 n.º 2 (evaluation duty, no condition).
-/

namespace Law.Acts.Lei_58_2012.P007

open Law

/-! ### Helpers -/

/-- Later of two dates. -/
def later (a b : Date) : Date := if a ≤ b then b else a

/-- Move a date `k` years forward (day and month kept). -/
def addYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-- Move a date `k` months forward (day kept). -/
def addMonths (d : Date) (k : Nat) : Date :=
  let t := d.m - 1 + k
  ⟨d.y + t / 12, t % 12 + 1, d.d⟩

/-! ### Art. 3 — definitions -/

/-- Source: Lei 58/2012 [corpo] art. 3 n) (vigor 2014-09-24). «Famílias numerosas»: five or more persons. -/
def largeFamily (persons : Nat) : Bool := 5 ≤ persons

/-- Source: Lei 58/2012 [corpo] art. 3 l) (vigor 2014-09-24). Gross annual income: all income of the year, social benefits included, no deductions. -/
def grossAnnualIncome (earned socialBenefits : Cents) : Cents := earned + socialBenefits

/-- Source: Lei 58/2012 [corpo] art. 3 m) (vigor 2014-09-24). Effort rate ≥ `t` (milli-percent): monthly capital+interest instalment over one twelfth of the gross annual income. -/
def effortAtLeast (monthlyInstalment annualIncome : Cents) (t : Rate) : Bool :=
  decide (t * annualIncome ≤ monthlyInstalment * 12 * 100000)

/-- Source: Lei 58/2012 [corpo] art. 3 m) (vigor 2014-09-24). Effort rate ≤ `t` (milli-percent). -/
def effortAtMost (monthlyInstalment annualIncome : Cents) (t : Rate) : Bool :=
  decide (monthlyInstalment * 12 * 100000 ≤ t * annualIncome)

/-! ### Art. 5 — household in a very difficult economic situation -/

/-- Household composition for art. 5. `otherAdults` and `minors` exclude the borrower. -/
structure Household where
  otherAdults : Nat
  minors : Nat
  hasDependents : Bool
  deriving Repr, DecidableEq

def Household.persons (h : Household) : Nat := 1 + h.otherAdults + h.minors

/-- Source: Lei 58/2012 [corpo] art. 5 n.º 1 b) (vigor 2014-09-24). Effort threshold: 40 % for large families (iii), else 45 % with dependents (i), else 50 % (ii). -/
def effortThreshold (h : Household) : Rate :=
  if largeFamily h.persons then 40000 else if h.hasDependents then 45000 else 50000

/-- Alternative reading of 5 n.º 1 b) as a ceiling (arts. 10 n.º 2, 15 n.º 2): the highest applicable limit. -/
def effortCeilingAlt (h : Household) : Rate :=
  if h.hasDependents then 45000 else if largeFamily h.persons then 40000 else 50000

/-- Alternative reading of 5 n.º 1 b) for access: the lowest applicable threshold. -/
def effortThresholdLowest (h : Household) : Rate :=
  let byDependents : Rate := if h.hasDependents then 45000 else 50000
  if largeFamily h.persons then min 40000 byDependents else byDependents

/-- Source: Lei 58/2012 [corpo] art. 5 n.º 1 e) (vigor 2014-09-24). Sum of the parcels in percent of the SMN: borrower 100 % (120 % if alone), other adults 70 %, minors 50 %. -/
def incomeParcelsPct (h : Household) : Nat :=
  (if h.otherAdults = 0 ∧ h.minors = 0 then 120 else 100) + 70 * h.otherAdults + 50 * h.minors

/-- Source: Lei 58/2012 [corpo] art. 5 n.º 1 e) (vigor 2014-09-24). Income does not exceed 14 times the parcels (SMN monthly value a parameter). -/
def incomeWithinCap (h : Household) (smn income : Cents) : Bool :=
  decide (income * 100 ≤ 14 * smn * (incomeParcelsPct h : Int))

/-- Source: Lei 58/2012 [corpo] art. 5 n.º 2 (vigor 2014-09-24). Unemployed: former employee or self-employed worker, registered as such at the job centre. -/
def unemployed (wasWorker registeredAtJobCentre : Bool) : Bool := wasWorker && registeredAtJobCentre

/-- Source: Lei 58/2012 [corpo] art. 5 n.º 1 a) (vigor 2014-09-24). Income reduction of 35 % or more. Counts only if it comes from work for an entity where no member has a qualifying holding and occurred in the 12 months before the request (n.º 3). -/
def relevantIncomeDrop (before after : Cents) (fromNonQualifyingEntity within12Months : Bool) : Bool :=
  decide (35 * before ≤ (before - after) * 100) && fromNonQualifyingEntity && within12Months

structure Art5Facts where
  household : Household
  /-- 5 n.º 1 a) and n.º 2: some borrower, spouse or partner is unemployed. -/
  someoneUnemployed : Bool
  incomeBefore : Cents
  income : Cents
  dropFromNonQualifyingEntity : Bool
  dropWithin12Months : Bool
  /-- 5 n.º 4: instalments of all credits secured by a mortgage on the permanent home. -/
  monthlyInstalments : Cents
  effortIncreased : Bool
  financialAssets : Cents
  /-- 5 n.º 1 d) i): no real estate other than the permanent home, garages and non-buildable land. -/
  onlyHomeGarageLand : Bool
  garageLandValue : Cents
  smn : Cents

/-- Source: Lei 58/2012 [corpo] art. 5 n.º 1 (vigor 2014-09-24). All five requirements a)-e), cumulatively. -/
def veryDifficult (f : Art5Facts) : Bool :=
  (f.someoneUnemployed ||
    relevantIncomeDrop f.incomeBefore f.income f.dropFromNonQualifyingEntity f.dropWithin12Months) &&
  (f.effortIncreased && effortAtLeast f.monthlyInstalments f.income (effortThreshold f.household)) &&
  decide (2 * f.financialAssets < f.income) &&
  (f.onlyHomeGarageLand && decide (f.garageLandValue ≤ 2000000)) &&
  incomeWithinCap f.household f.smn f.income

/-! ### Art. 4 — requirements of applicability -/

/-- Source: Lei 58/2012 [corpo] art. 4 c) (vigor 2014-09-24). Ceiling on the property's tax value by location coefficient (hundredths): ≤ 1,4 → 100 000 €; 1,5-2,4 → 115 000 €; 2,5-3,5 → 130 000 €. -/
def valueCeiling (cl : Nat) : Option Cents :=
  if cl ≤ 140 then some 10000000
  else if 150 ≤ cl ∧ cl ≤ 240 then some 11500000
  else if 250 ≤ cl ∧ cl ≤ 350 then some 13000000
  else none

/-- Source: Lei 58/2012 [corpo] art. 4 (vigor 2014-09-24). Cumulative requirements: a) mortgage on the permanent and only home, for which the credit was granted; b) art. 5; c) value within the ceiling at the date of the request. -/
def art4Applies (mortgageOnOnlyPermanentHome : Bool) (f : Art5Facts) (cl : Nat) (taxValue : Cents) : Bool :=
  mortgageOnOnlyPermanentHome && veryDifficult f &&
  match valueCeiling cl with
  | some c => decide (taxValue ≤ c)
  | none => false

/-! ### Art. 8 — access -/

/-- Source: Lei 58/2012 [corpo] art. 8 n.º 2 (vigor 2014-09-24). Request on time: up to the end of the opposition period, or up to the executive sale if no other creditor lodged claims. -/
def requestTimely (t oppositionEnd sale : Date) (otherCreditorClaims : Bool) : Bool :=
  decide (t ≤ oppositionEnd) || (!otherCreditorClaims && decide (t ≤ sale))

/-- Source: Lei 58/2012 [corpo] art. 8 n.º 3 (vigor 2014-09-24). The bank answers in writing within 15 days of the request or of the later delivery of documents. -/
def bankAnswerDeadline (received : Date) (docsDelivered : Option Date) : Date :=
  match docsDelivered with
  | some d => (later received d).addDays 15
  | none => received.addDays 15

/-- Source: Lei 58/2012 [corpo] art. 8 n.º 4 (vigor 2014-09-24). The borrower supplies information and documents within 20 days of the request or of the bank's solicitation. -/
def borrowerDocsDeadline (requestOrSolicitation : Date) : Date := requestOrSolicitation.addDays 20

/-! ### Art. 10 — restructuring plan -/

inductive Measure | grace | extension | spreadCut | extraLoan
  deriving Repr, DecidableEq

structure PlanProposal where
  measures : List Measure
  presentedOn : Date
  monthlyInstalments : Cents
  income : Cents
  spreadIncrease : Rate
  extraCommission : Cents
  thirdPartyCostsPassedOn : Cents
  /-- "adequadas à situação financeira ... suscetíveis de evitar ou interromper o incumprimento". -/
  adequate : Bool

/-- Source: Lei 58/2012 [corpo] art. 10 n.ºs 1, 2 e 7 (vigor 1900-01-01). Proposal valid: at least one measure, within 25 days of the deferral, adequate, effort not above the 5 n.º 1 b) limit, no spread increase, no commission beyond third-party costs. -/
def planValid (h : Household) (deferral : Date) (p : PlanProposal) : Bool :=
  !p.measures.isEmpty && decide (p.presentedOn ≤ deferral.addDays 25) && p.adequate &&
  effortAtMost p.monthlyInstalments p.income (effortThreshold h) &&
  decide (p.spreadIncrease ≤ 0) && decide (p.extraCommission ≤ p.thirdPartyCostsPassedOn)

/-- Source: Lei 58/2012 [corpo] art. 10 n.º 5 (vigor 1900-01-01). The borrower may not refuse consolidation of the housing credit with connected credits, nor their mortgage cover. -/
def borrowerMayRefuseConsolidation (connectedCredit : Bool) : Bool := !connectedCredit

/-! ### Art. 11 — partial grace and residual value -/

/-- Source: Lei 58/2012 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Partial grace lasts 12 to 48 months. -/
def partialGraceOk (months : Nat) : Bool := 12 ≤ months && months ≤ 48

/-- Source: Lei 58/2012 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Residual value up to 30 % of the outstanding capital, paid with the last instalment. -/
def residualOk (residual capital : Cents) : Bool := decide (0 ≤ residual ∧ residual * 100 ≤ 30 * capital)

/-- Source: Lei 58/2012 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Effects start with the plan; they may go back to the start of the default only if overdue interest is paid. -/
def effectsStart (planStart defaultStart : Date) (wantsRetroaction overdueInterestPaid : Bool) : Date :=
  if wantsRetroaction && overdueInterestPaid then defaultStart else planStart

/-! ### Art. 12 — extension -/

/-- Source: Lei 58/2012 [corpo] art. 12 n.ºs 1 e 2 (vigor 1900-01-01). New maturity at most 50 years after contracting and before the oldest borrower turns 75. -/
def extensionOk (contracted newMaturity oldestBorn : Date) : Bool :=
  decide (newMaturity ≤ addYears contracted 50) && decide (newMaturity < addYears oldestBorn 75)

/-! ### Art. 13 — spread reduction -/

/-- Source: Lei 58/2012 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Reduced spread not below 0,25 %, for the grace period or, with the residual-value regime, up to 48 months. -/
def spreadCutOk (original reduced : Rate) (months graceMonths : Nat) (residualRegime : Bool) : Bool :=
  decide (reduced ≤ original) && decide (250 ≤ reduced) &&
  (if residualRegime then decide (months ≤ 48) else decide (months ≤ graceMonths))

/-- Alternative reading of 13 n.º 1: a reduction of at most 0,25 points. -/
def spreadCutOkAlt (original reduced : Rate) : Bool :=
  decide (reduced ≤ original) && decide (original - reduced ≤ 250)

/-! ### Art. 16 — approval -/

/-- Source: Lei 58/2012 [corpo] art. 16 n.º 1 (vigor 2014-09-24). 30 days from the proposal to negotiate changes. -/
def negotiationEnd (proposal : Date) : Date := proposal.addDays 30

/-- Source: Lei 58/2012 [corpo] art. 16 n.º 2 (vigor 2014-09-24). The borrower loses the right to substitutive measures if he refuses, does not formalise or stays silent for 30 days on a viable proposal, unless the bank still wants to apply them. -/
def losesSubstitutiveRight (refused notFormalised silent30 viable bankStillWilling : Bool) : Bool :=
  (refused || notFormalised || silent30) && viable && !bankStillWilling

/-- Viability (art. 15 n.º 2, converse): effort within the 5 n.º 1 b) limit. -/
def planViable (h : Household) (monthlyInstalments income : Cents) : Bool :=
  effortAtMost monthlyInstalments income (effortThreshold h)

/-! ### Art. 19 — complementary measures -/

/-- Source: Lei 58/2012 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Negotiations start if the plan becomes inviable (art. 15 n.º 2) or after three consecutive missed plan instalments. -/
def mustNegotiateComplementary (planInviable : Bool) (consecutiveMissed : Nat) : Bool :=
  planInviable || decide (3 ≤ consecutiveMissed)

/-- Source: Lei 58/2012 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Total grace as a complementary measure: up to 12 months. -/
def totalGraceOk (months : Nat) : Bool := months ≤ 12

/-- Source: Lei 58/2012 [corpo] art. 19 n.º 3 (vigor 1900-01-01). Negotiations end within 30 days of receipt of the request. -/
def complementaryDeadline (requestReceived : Date) : Date := requestReceived.addDays 30

/-- Source: Lei 58/2012 [corpo] art. 19 n.º 4 (vigor 1900-01-01). Adoption is optional for the bank, even if requested and even if the plan is otherwise inviable. -/
def bankMustAdoptComplementary (_requested _planInviable : Bool) : Bool := false

/-! ### Art. 20 — substitutive measures -/

/-- Source: Lei 58/2012 [corpo] art. 20 n.º 1 (vigor 2014-09-24). Triggers: the bank opts out of a plan (art. 15), the art. 16 n.º 2 case, or no agreement on complementary measures in time (art. 19). -/
def substitutiveTriggered (bankOptedOut art16Case noComplementaryAgreement : Bool) : Bool :=
  bankOptedOut || art16Case || noComplementaryAgreement

/-- Source: Lei 58/2012 [corpo] art. 20 n.º 2 (vigor 2014-09-24). The only refusal grounds: the mortgage is not first-ranking (unless the prior one secures a housing credit of the same bank to the same borrower), or another mortgage secures credits with other institutions. -/
def bankMayRefuseSubstitutive (firstRank priorIsSameBankHousingSameBorrower otherMortgageOtherInstitution : Bool) : Bool :=
  (!firstRank && !priorIsSameBankHousingSameBorrower) || otherMortgageOtherInstitution

/-- Source: Lei 58/2012 [corpo] art. 20 n.ºs 3 e 4 (vigor 2014-09-24). Property ready: free of charges, leases and occupants (the lender's securities aside), valid use licence, fit and in good repair, registers consistent. -/
def propertyReady (freeOfCharges validLicence goodCondition registersConsistent : Bool) : Bool :=
  freeOfCharges && validLicence && goodCondition && registersConsistent

/-- Source: Lei 58/2012 [corpo] art. 20 n.º 5 (vigor 2014-09-24). The procedure is extinguished if the measure fails only because of n.ºs 3-4 and the borrower does not cure within 60 days. -/
def substitutiveExtinguished (failsOnlyForNs3_4 : Bool) (start : Date) (cured : Option Date) : Bool :=
  failsOnlyForNs3_4 &&
  match cured with
  | some c => !decide (c ≤ start.addDays 60)
  | none => true

/-! ### Art. 22 — choice of the substitutive measure -/

/-- Source: Lei 58/2012 [corpo] art. 22 n.º 1 (vigor 1900-01-01). The borrower requests within 30 days of the art. 20 n.º 1 situation. -/
def substitutiveRequestDeadline (trigger : Date) : Date := trigger.addDays 30

/-- Source: Lei 58/2012 [corpo] art. 22 n.º 2 (vigor 1900-01-01). The bank proposes within 30 days of receiving the request. -/
def substitutiveProposalDeadline (received : Date) : Date := received.addDays 30

/-- Source: Lei 58/2012 [corpo] art. 22 n.º 6 (vigor 1900-01-01). Each declaration of n.ºs 3-5 within 15 days of the one it answers. -/
def declarationDeadline (received : Date) : Date := received.addDays 15

inductive SubstMeasure | dacao | fiiah (withLease : Bool) | swapLower
  deriving Repr, DecidableEq

/-- Source: Lei 58/2012 [corpo] art. 22 n.º 3 (vigor 1900-01-01). Refusals that keep the right: a swap for a cheaper home, or a FIIAH sale with lease. -/
def refusalKeepsRight (m : SubstMeasure) : Bool :=
  match m with
  | .swapLower => true
  | .fiiah true => true
  | _ => false

inductive Answer | accept | refuse
  deriving Repr, DecidableEq

inductive Outcome | applied | secondProposalDue | rightLost
  deriving Repr, DecidableEq

/-- Source: Lei 58/2012 [corpo] art. 22 n.ºs 3-5 (vigor 1900-01-01). First proposal: accept, permitted refusal (bank must make another proposal), or loss. Second proposal: accept or lose definitively. -/
def answerOutcome (round : Nat) (m : SubstMeasure) (a : Answer) : Outcome :=
  match a with
  | .accept => .applied
  | .refuse => if round = 1 && refusalKeepsRight m then .secondProposalDue else .rightLost

/-! ### Art. 25 — deferral of the dação -/

/-- Source: Lei 58/2012 [corpo] art. 25 n.ºs 1, 2 e 5 (vigor 1900-01-01). Six-month deferral right: dação decided, promise of dação signed, irrevocable power of attorney given if the bank asks, not more than three consecutive missed instalments after complementary measures. -/
def deferralRight (dacaoDecided promiseSigned poaRequested poaGiven : Bool) (missedAfterComplementary : Nat) : Bool :=
  dacaoDecided && promiseSigned && (!poaRequested || poaGiven) && decide (missedAfterComplementary ≤ 3)

/-- Source: Lei 58/2012 [corpo] art. 25 n.ºs 1, 3 e 4 (vigor 1900-01-01). End of the deferral: six months, or earlier on default in the interest-only payments (immediate execution). -/
def deferralEnd (start : Date) (interestDefault : Option Date) : Date :=
  match interestDefault with
  | some d => if d < addMonths start 6 then d else addMonths start 6
  | none => addMonths start 6

/-! ### Art. 36 — contraordenações -/

/-- Source: Lei 58/2012 [corpo] art. 36 n.º 1 (vigor 1900-01-01). Offence: refusing access to an eligible borrower (arts. 4 and 5) who requests it, or violating art. 18. -/
def offence (requested eligible refused violatesArt18 : Bool) : Bool :=
  (requested && eligible && refused) || violatesArt18

/-- A coima frame (minimum, maximum) in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving Repr, DecidableEq

/-- Source: DL 298/1992 [corpo] art. 210 (vigor 2022-12-10). Current DB wording: 3 000 € to 1 500 000 € (legal person), 1 000 € to 500 000 € (natural person). -/
def rgicsfCurrentFrame (legalPerson : Bool) : Frame :=
  if legalPerson then ⟨300000, 150000000⟩ else ⟨100000, 50000000⟩

/-- Source: Lei 58/2012 [corpo] art. 36 n.º 2 (vigor 1900-01-01). Negligence always punishable; both limits halved. -/
def applicableFrame (base : Frame) (negligent : Bool) : Frame :=
  if negligent then ⟨base.lo / 2, base.hi / 2⟩ else base

/-! ### Arts. 38-40 — duration and application in time -/

/-- Source: Lei 58/2012 [corpo] art. 38 n.º 1 (vigor 1900-01-01). The regime is in force until 31 December 2015. -/
def regimeEnd : Date := ⟨2015, 12, 31⟩

/-- Source: Lei 58/2012 [corpo] art. 40 n.º 3 (vigor 1900-01-01). After the end of the regime it still applies to judicial or extrajudicial procedures started by that date. -/
def regimeApplies (procedureStart t : Date) : Bool :=
  decide (t ≤ regimeEnd) || decide (procedureStart ≤ regimeEnd)

/-- Publication date of Lei 58/2012 (DRE header). -/
def publication : Date := ⟨2012, 11, 9⟩

/-- Source: Lei 58/2012 [corpo] art. 40 n.º 1 (vigor 1900-01-01). Contracts concluded before publication: those in force, and those resolved for default whose opposition period has not ended or, absent other creditors' claims, whose sale has not happened. -/
def priorContractCovered (concluded t : Date) (inForce resolvedForDefault : Bool)
    (oppositionEnd sale : Date) (otherCreditorClaims : Bool) : Bool :=
  decide (concluded < publication) &&
  (inForce || (resolvedForDefault && requestTimely t oppositionEnd sale otherCreditorClaims))

/-- Source: Lei 58/2012 [corpo] art. 40 n.º 2 (vigor 1900-01-01). If enforcement has started, the borrower must file a copy of the request in the proceedings, or the right of access lapses. -/
def accessKept (enforcementStarted copyFiled : Bool) : Bool := !enforcementStarted || copyFiled

/-- Source: Lei 58/2012 [corpo] art. 40 n.º 4 (vigor 1900-01-01). Benefits last three years from the request (agreed contract changes survive). -/
def benefitEnd (request : Date) : Date := addYears request 3

/-- Source: Lei 58/2012 [corpo] art. 39 n.ºs 2 e 4 (vigor 1900-01-01). The six-member commission meets and decides only with at least three members present. -/
def commissionQuorum (present : Nat) : Bool := 3 ≤ present && present ≤ 6

/-- Source: Lei 58/2012 [corpo] art. 39 n.º 3 (vigor 1900-01-01). Convened by the president, on his own initiative or at the request of two members. -/
def commissionConvened (byPresident ownInitiative : Bool) (requestingMembers : Nat) : Bool :=
  byPresident && (ownInitiative || decide (2 ≤ requestingMembers))

/-- Source: Lei 58/2012 [corpo] art. 39 n.º 9 (vigor 1900-01-01). Global evaluation report published by 15 October 2015. -/
def globalReportTimely (published : Date) : Bool := decide (published ≤ (⟨2015, 10, 15⟩ : Date))

/-! ### Theorems -/

/-- Finding (art. 4 c)): coefficients strictly between 1,4 and 1,5 have no ceiling. The same holds
between 2,4 and 2,5 (`coeficiente_lacuna_2`). -/
theorem coeficiente_lacuna (cl : Nat) (h1 : 140 < cl) (h2 : cl < 150) : valueCeiling cl = none := by
  unfold valueCeiling
  split <;> (try omega)
  split <;> (try omega)
  split <;> (try omega)
  rfl

theorem coeficiente_lacuna_2 (cl : Nat) (h1 : 240 < cl) (h2 : cl < 250) : valueCeiling cl = none := by
  unfold valueCeiling
  split <;> (try omega)
  split <;> (try omega)
  split <;> (try omega)
  rfl

/-- Not a finding, because it depends on how `art4Applies` treats a coefficient without a ceiling:
there, with coefficient 1,45 the household is excluded whatever else holds, even with a zero tax
value. Without a ceiling, requirement c) can also be read as limiting nothing. -/
theorem art4Applies_eq_false_sem_teto (a : Bool) (f : Art5Facts) (v : Cents) :
    art4Applies a f 145 v = false := by
  simp [art4Applies, valueCeiling]

/-- The brackets are increasing where defined. -/
theorem ceilings_increase : valueCeiling 140 = some 10000000 ∧ valueCeiling 150 = some 11500000 ∧
    valueCeiling 250 = some 13000000 ∧ valueCeiling 351 = none := by decide

/-- For access, the special-rule and lowest-threshold readings of 5 n.º 1 b) coincide. -/
theorem acesso_leituras_coincidem (h : Household) : effortThreshold h = effortThresholdLowest h := by
  unfold effortThreshold effortThresholdLowest
  cases largeFamily h.persons <;> cases h.hasDependents <;> decide

/-- As a ceiling (arts. 10 n.º 2, 15 n.º 2), the readings differ for a large family with dependents. -/
theorem teto_leituras_diferem :
    ∃ h : Household, effortThreshold h = 40000 ∧ effortCeilingAlt h = 45000 :=
  ⟨⟨2, 2, true⟩, by decide, by decide⟩

theorem teto_leituras_coincidem_resto (h : Household) (hn : largeFamily h.persons = false ∨ h.hasDependents = false) :
    effortThreshold h = effortCeilingAlt h := by
  unfold effortThreshold effortCeilingAlt
  rcases hn with hn | hn <;> simp [hn]

/-- The single applicant counts 120 %; 14 × 120 % = 16,8 SMN. -/
theorem teto_sozinho : incomeParcelsPct ⟨0, 0, false⟩ = 120 := rfl

/-- Adding an adult strictly raises the income cap. -/
theorem teto_rendimento_cresce_adulto (h : Household) :
    incomeParcelsPct h < incomeParcelsPct { h with otherAdults := h.otherAdults + 1 } := by
  unfold incomeParcelsPct
  by_cases h0 : h.otherAdults = 0 ∧ h.minors = 0 <;> simp [h0] <;> omega

/-- Adding a minor strictly raises the income cap. -/
theorem teto_rendimento_cresce_menor (h : Household) :
    incomeParcelsPct h < incomeParcelsPct { h with minors := h.minors + 1 } := by
  unfold incomeParcelsPct
  by_cases h0 : h.otherAdults = 0 ∧ h.minors = 0 <;> simp [h0] <;> omega

/-- The first added member raises the parcels by 20 points less than its own parcel (50 instead of 70, 30 instead of 50). -/
theorem primeiro_membro_menos_que_parcela :
    incomeParcelsPct ⟨1, 0, false⟩ - incomeParcelsPct ⟨0, 0, false⟩ = 50 ∧
    incomeParcelsPct ⟨0, 1, true⟩ - incomeParcelsPct ⟨0, 0, false⟩ = 30 := by decide

/-- A plan that brings the effort exactly to the threshold is within the art. 10 n.º 2 ceiling and still meets 5 n.º 1 b). -/
theorem plano_no_limiar (p y : Cents) (t : Rate) (he : p * 12 * 100000 = t * y) :
    effortAtMost p y t = true ∧ effortAtLeast p y t = true := by
  simp [effortAtMost, effortAtLeast, he]

/-- Art. 13: the two readings of «até ao limite mínimo de 0,25 %» differ in both directions. -/
theorem spread_leituras_diferem :
    (spreadCutOk 3000 250 12 12 false = true ∧ spreadCutOkAlt 3000 250 = false) ∧
    (spreadCutOk 400 200 12 12 false = false ∧ spreadCutOkAlt 400 200 = true) := by decide

/-- Exactly three consecutive missed instalments: negotiations of art. 19 start, the art. 25 deferral is kept. -/
theorem tres_prestacoes_fronteira :
    mustNegotiateComplementary false 3 = true ∧ deferralRight true true false false 3 = true ∧
    deferralRight true true false false 4 = false := by decide

/-- Art. 22: at most one permitted refusal; at the second proposal any refusal loses the right. -/
theorem segunda_recusa_perde (m : SubstMeasure) : answerOutcome 2 m .refuse = .rightLost := by
  simp [answerOutcome]

/-- Refusing a dação (or a FIIAH sale without lease) at the first proposal loses the right. -/
theorem recusa_dacao_perde : answerOutcome 1 .dacao .refuse = .rightLost ∧
    answerOutcome 1 (.fiiah false) .refuse = .rightLost ∧
    answerOutcome 1 .swapLower .refuse = .secondProposalDue := by decide

/-- Art. 19 n.º 4: the bank is never bound to adopt complementary measures. -/
theorem complementares_facultativas (r i : Bool) : bankMustAdoptComplementary r i = false := rfl

/-- Art. 36 n.º 2 with the current RGICSF frame: 1 500 € to 750 000 € for a negligent legal person. -/
theorem negligencia_pessoa_coletiva :
    applicableFrame (rgicsfCurrentFrame true) true = ⟨150000, 75000000⟩ := by decide

/-- Halving keeps the frame ordered. -/
theorem metade_ordenada (b : Frame) (hb : b.lo ≤ b.hi) (n : Bool) :
    (applicableFrame b n).lo ≤ (applicableFrame b n).hi := by
  have h : (b.lo : Int) ≤ b.hi := hb
  cases n
  · simpa [applicableFrame] using h
  · exact Int.ediv_le_ediv (by decide) h

/-- Art. 40 n.º 3: a procedure started on the last day survives; one started the day after does not. -/
theorem sobrevivencia_fronteira :
    regimeApplies ⟨2015, 12, 31⟩ ⟨2020, 1, 1⟩ = true ∧
    regimeApplies ⟨2016, 1, 1⟩ ⟨2016, 1, 1⟩ = false := by decide

/-- Art. 12: for a borrower aged 40 at a 2000 contract, the 75-year limit binds before the 50-year one. -/
theorem idade_75_limita :
    extensionOk ⟨2000, 1, 1⟩ ⟨2034, 6, 1⟩ ⟨1960, 1, 1⟩ = true ∧
    extensionOk ⟨2000, 1, 1⟩ ⟨2035, 1, 1⟩ ⟨1960, 1, 1⟩ = false := by decide

/-- Art. 8 n.º 3: the 15 days run from the later of request and documents. -/
theorem resposta_conta_documentos :
    bankAnswerDeadline ⟨2013, 3, 1⟩ (some ⟨2013, 3, 20⟩) = ⟨2013, 4, 4⟩ := by decide +kernel

end Law.Acts.Lei_58_2012.P007
