import Law.Common
import Law.Prazos.Counting

/-!
# Aviso 27500/2024 — Murtosa municipal fees regulation (draft revision), batch 007

The DB text is the *Projeto de Revisão do Regulamento de Liquidação e Cobrança de Taxas e Respetiva Tabela do
Município da Murtosa* (Aviso n.º 27500/2024/2, DR II série 2024-12-06), i.e. a draft put to public consultation.

## Articles formalized (all, [decreto])
4 (taxpayers, joint liability, public-sector entities liable), 5 (annual CPI update, rounding to 0,05 €),
7 (tacit approval, 15-day window before self-assessment), 8 (self-assessment in urban-planning procedures),
13 (review of assessment, 2,50 € floor), 15 (4-year caducidade), 19 (instalments: ≥ 500 €, ≤ 24, day 10, acceleration),
20 (30 / 60-day payment periods, no moratorium), 24 (8-year prescription with interruption and one-year stall),
25 (extinction, rescue by paying double within 10 days), 26 (exemptions), 27 (reductions),
30 (extension requests, notification = registration + 3 working days), 31 (measurement rounding, pro-rata common
areas, 30-day minimum), 33 (partial licence ≤ 3 years), 34 (advance collection, twelfths and day fractions),
40 (beach revenue split 5/5/90), 48 (renewal windows, non-renewal notice 30/15 days), 50 (late averbamento +50 %),
52 (extinction grounds, > 3 missed monthly payments), 55 (urgent documents +50 %, no regulatory relief),
59 (coima frames, doubling for legal persons, negligence halves the maximum), 65 (entry into force + 15 days).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Percent changes are kept exact with `Law.scaled`
  (units of 10⁻⁵ cent) unless the article itself rounds (art. 5 n.º 3).
* Art. 5 n.º 3: nearest multiple of 0,05 €; the text does not settle ties, we round half up.
* Art. 7 n.º 2: the 15-day period has no stated trigger; the days elapsed are an input.
* Art. 15 / 24: "anos" counted as calendar anniversaries (`addYears`; a 29 February start that lands on a
  non-leap year is not normalised — immaterial for the comparison with real dates). The year of the
  stall (art. 24 n.º 3) enters a count of days, so it uses `Law.Prazos.addMonths`, which ends it on
  28 February (Código Civil, art. 279 c)).
* Art. 19 n.º 1 "desde que o seu valor não seja inferior a € 500,00": main reading = value of the debt;
  the alternative (value of each instalment) is also encoded and `inst_readings_differ` gives the cases where
  they part. Rounding of non-divisible instalments is not stated; we give principal `debt / n` (floor) and
  leave the remainder unmodelled.
* Art. 24: the text does not say when a fresh period starts after an interruption; while interrupted and
  not stalled for over a year we report "not prescribed".
* Art. 27 n.º 3 "a redução é acrescida em 10 %": read as +10 percentage points (15 %); the multiplicative
  reading (5,5 %) is encoded and `tourism_readings_differ` shows the gap. Stacking of different reductions is
  not regulated and is not modelled.
* Art. 30 / 34: working days = Monday–Friday minus a holiday predicate (input).
* Art. 34 a): "período em curso" read as the calendar year of the day after issuance; a licence issued on
  31 December is thus charged 12 twelfths (`duodecimos_dec31`).
* Judgment calls (interest, "motivo", "casos devidamente justificados", Câmara deliberations) are Bool inputs.

## Notes (not findings)
* Art. 59 n.º 3 d) sanctions non-payment within 10 days of the Guia, while art. 20 n.º 1 gives 30 days from
  notification "salvo nos casos em que a lei ou regulamento fixe prazo específico"; read as such a specific
  period, there is no conflict (`coima_d_window_shorter` shows only that the windows differ). The phrase
  "nesse mesmo dia" in d) has no single-day antecedent (drafting slip).
* Art. 13 n.º 6 (no additional assessment ≤ 2,50 €) applies to review of an assessment act; art. 8 n.º 4
  (self-assessment shortfall) has no such floor. Different procedures; noted only.
* Art. 55 n.º 3 removes regulatory exemptions for urgent documents: an IPSS that is exempt under art. 26
  pays 150 % when it asks for urgency (`urgent_ipss_cliff`) — an intended cliff, not a finding.
* Art. 30 n.º 1 "formulados 30 dias antes do seu termo" read as "at least 30 days before".

## Findings
None.

## Left out
Art. 5 n.º 4-5 (extraordinary updates, legal coefficients: outside data), art. 8 n.º 1 / 8 and art. 7 n.º 3-4
(publicity duties), the content of the Tabela (Anexo A), references to RJUE / CPPT / LGT / DL 97/2018 beyond
what the articles themselves state.
-/

namespace Law.Acts.Aviso_27500_2024.P007

open Law

/-! ### Shared helpers -/

/-- Same day and month, `k` years later (no normalisation of 29 February). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Monday–Friday and not a holiday. -/
def isBusinessDay (hol : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !hol t

/-- First working day strictly after `t` (bounded search). -/
def nextBusinessDay (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let u := t.addDays 1
    if isBusinessDay hol u then u else nextBusinessDay hol u fuel

/-- `n` working days after `t`. -/
def addBusinessDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextBusinessDay hol (addBusinessDays hol t n) 366

/-- Latest working day on or before `t` (bounded search). -/
def lastBusinessOnOrBefore (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | fuel + 1 =>
    if isBusinessDay hol t then t else lastBusinessOnOrBefore hol (Date.ofDays (t.toDays - 1)) fuel

def noHolidays : Date → Bool := fun _ => false

/-- Amount after a percentage reduction, exact (units of 10⁻⁵ cent). -/
def reduced (base : Cents) (r : Rate) : Int := scaled base (100000 - r)

/-! ### Art. 4 — taxpayers -/

/-- How a person relates to the fee-generating fact. -/
structure Relation where
  requestedOrUsed : Bool      -- requested the licence / service / use of municipal property
  benefited : Bool            -- benefited or will benefit from municipal investment / activity
  publicSector : Bool         -- SPA or SEE / regional / local business sector
  deriving Repr

/-- Source: Aviso 27500/2024 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Taxpayer: whoever requested / used or benefited; n.º 5: public-sector status does not remove liability. -/
def isTaxpayer (r : Relation) : Bool := r.requestedOrUsed || r.benefited

/-- Source: Aviso 27500/2024 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Joint (solidária) liability: each of several subjects of the same fact may be required to pay the whole fee, unless a contrary legal rule applies. -/
def exigibleFromEach (fee : Cents) (subjects : Nat) (contraryRule : Bool) : Cents :=
  if contraryRule || subjects = 0 then 0 else fee

/-- Source: Aviso 27500/2024 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Costs of the administrative phase of a contraordenação fall on offenders sentenced to a coima or accessory sanction. -/
def liableForCosts (sentencedToCoima sentencedToAccessory : Bool) : Bool :=
  sentencedToCoima || sentencedToAccessory

theorem public_sector_not_excluded (r : Relation) :
    isTaxpayer { r with publicSector := true } = isTaxpayer r := rfl

/-! ### Art. 5 — annual update -/

/-- Source: Aviso 27500/2024 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Updated fee before rounding: value × (1 + CPI Sept–Aug), exact in 10⁻⁵ cent (`cpi` in milli-percent). -/
def updatedRaw (value : Cents) (cpi : Rate) : Int := scaled value (100000 + cpi)

/-- Source: Aviso 27500/2024 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Rounded to the nearest multiple of 0,05 € (5 cents); ties rounded up. -/
def updated (value : Cents) (cpi : Rate) : Cents :=
  (updatedRaw value cpi + 250000) / 500000 * 5

theorem updated_multiple_of_5 (v : Cents) (c : Rate) : updated v c % 5 = 0 := by
  simp only [updated, updatedRaw, scaled, Cents, Rate] at *; omega

/-- The rounding error is at most 2,5 cents either way. -/
theorem updated_error (v : Cents) (c : Rate) :
    -250000 < updated v c * 100000 - updatedRaw v c ∧ updated v c * 100000 - updatedRaw v c ≤ 250000 := by
  simp only [updated, Cents] at *; omega

/-! ### Art. 7 — tacit approval and self-assessment -/

/-- Source: Aviso 27500/2024 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Tacit approval owes the fee of the express act. -/
def feeOnTacitApproval (feeExpressAct : Cents) : Cents := feeExpressAct

/-- Source: Aviso 27500/2024 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Self-assessment admissible only if the services did not assess within 15 days (art. 8 cases apart). -/
def selfAssessmentAdmissible (assessedByServices : Bool) (daysElapsed : Nat) : Bool :=
  !assessedByServices && daysElapsed > 15

/-! ### Art. 8 — self-assessment in urban-planning procedures -/

inductive SelfAssessOutcome
  | settled
  | payIncrement (amount : Cents) (deadlineDays : Nat)
  | refund (amount : Cents)
  deriving Repr, DecidableEq

/-- Source: Aviso 27500/2024 [decreto] art. 8 n.º 4 e 6 (vigor 1900-01-01). Shortfall: notified to pay the difference in 10 days; excess: refunded. -/
def selfAssessOutcome (paid due : Cents) : SelfAssessOutcome :=
  if paid < due then .payIncrement (due - paid) 10
  else if paid > due then .refund (paid - due)
  else .settled

/-- Source: Aviso 27500/2024 [decreto] art. 8 n.º 5 (vigor 1900-01-01). Not paying the increment within the notified period extinguishes the procedure. -/
def procedureExtinguished (paid due : Cents) (incrementPaidInTime : Bool) : Bool :=
  paid < due && !incrementPaidInTime

/-- Source: Aviso 27500/2024 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Without proof of payment kept on site with the works book, payment is presumed not made. -/
def presumedUnpaid (proofKeptOnSite : Bool) : Bool := !proofKeptOnSite

/-- Source: Aviso 27500/2024 [decreto] art. 8 n.º 7 (vigor 1900-01-01). On liminary rejection, the variable component of the fee paid is refunded. -/
def refundOnRejection (liminaryRejection : Bool) (variableComponent : Cents) : Cents :=
  if liminaryRejection then variableComponent else 0

/-! ### Art. 13 — review of an assessment -/

/-- Source: Aviso 27500/2024 [decreto] art. 13 n.º 2 e 6 (vigor 1900-01-01). Additional assessment after review only if the shortfall exceeds 2,50 €. -/
def additionalAssessment (shortfall : Cents) : Bool := shortfall > 250

/-- Source: Aviso 27500/2024 [decreto] art. 13 n.º 5 e 6 (vigor 1900-01-01). Ex officio refund of an overcharge due to the services' error, within the LGT period, only above 2,50 €. -/
def exOfficioRefund (excess : Cents) (servicesError withinLgtPeriod : Bool) : Bool :=
  servicesError && withinLgtPeriod && excess > 250

theorem review_floor : additionalAssessment 250 = false ∧ additionalAssessment 251 = true := by decide

/-! ### Art. 15 / 24 — caducidade and prescription -/

/-- Source: Aviso 27500/2024 [decreto] art. 15 (vigor 1900-01-01). The right to assess lapses unless valid notification occurs within four years of the taxable fact. -/
def assessmentRightLapsed (fact notified : Date) : Bool := decide (addYears fact 4 < notified)

/-- Source: Aviso 27500/2024 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Last day of the
prescription period: eight years from the taxable fact. -/
def prescriptionEnd (fact : Date) : Date := addYears fact 8

/-- Interruption state of art. 24 n.º 2-3. -/
inductive Interruption
  | none
  | interrupted (autuacao : Date)
  /-- interrupted, then the process stalled for over a year (not the taxpayer's fault) from `stallStart` -/
  | stalled (autuacao stallStart : Date)

/-- Source: Aviso 27500/2024 [decreto] art. 24 n.º 1-3 (vigor 1900-01-01). Prescribed?
Citation/claim/challenge interrupt; a > 1-year stall not imputable to the taxpayer ends the
interruption, adding time after that year to time run until autuação.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def prescribed (fact now : Date) : Interruption → Bool
  | .none => decide (prescriptionEnd fact < now)
  | .interrupted _ => false
  | .stalled a s =>
    let resume := Law.Prazos.addMonths s 12
    resume < now &&
      decide ((a.toDays - fact.toDays) + (now.toDays - resume.toDays) >
        (prescriptionEnd fact).toDays - fact.toDays)

/-- Fact on 10 March 2016. Without interruption, the last day is 10 March 2024. With an autuação
on 10 March 2020 (1461 days run) and a stall from 1 June 2021, the other 1461 days end on 1 June
2026. -/
example :
    prescribed ⟨2016, 3, 10⟩ ⟨2024, 3, 10⟩ .none = false ∧
    prescribed ⟨2016, 3, 10⟩ ⟨2024, 3, 11⟩ .none = true ∧
    prescribed ⟨2016, 3, 10⟩ ⟨2026, 6, 1⟩ (.stalled ⟨2020, 3, 10⟩ ⟨2021, 6, 1⟩) = false ∧
    prescribed ⟨2016, 3, 10⟩ ⟨2026, 6, 2⟩ (.stalled ⟨2020, 3, 10⟩ ⟨2021, 6, 1⟩) = true := by
  decide

/-- A stall from 29 February 2020: its year ends on 28 February 2021. With 1461 days run until the
autuação on 10 January 2020, the other 1461 end on 28 February 2025. -/
example :
    let parado : Interruption := .stalled ⟨2020, 1, 10⟩ ⟨2020, 2, 29⟩
    prescribed ⟨2016, 1, 10⟩ ⟨2025, 2, 28⟩ parado = false ∧
    prescribed ⟨2016, 1, 10⟩ ⟨2025, 3, 1⟩ parado = true := by
  decide

/-- The caducidade period always ends before the prescription period (both from the same fact). -/
theorem caducidade_before_prescription (f : Date) : addYears f 4 < prescriptionEnd f := by
  show (addYears f 4).key < (addYears f 8).key
  simp only [addYears, Date.key]; omega

/-! ### Art. 19 — instalments -/

/-- Source: Aviso 27500/2024 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Main reading: the President may authorise if conditions hold, the debt is ≥ 500 € and there are at most 24 instalments. -/
def instalmentsAllowed (conditionsMet : Bool) (debt : Cents) (n : Nat) : Bool :=
  conditionsMet && debt ≥ 50000 && 1 ≤ n && n ≤ 24

/-- Source: Aviso 27500/2024 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Alternative reading: each instalment ≥ 500 €. -/
def instalmentsAllowedPerInstalment (conditionsMet : Bool) (debt : Cents) (n : Nat) : Bool :=
  conditionsMet && 1 ≤ n && n ≤ 24 && debt ≥ 50000 * (n : Int)

/-- The readings coincide for one instalment and part as soon as there are two (e.g. 600 € in 2). -/
theorem inst_readings_differ :
    instalmentsAllowed true 60000 2 = true ∧ instalmentsAllowedPerInstalment true 60000 2 = false := by decide

theorem per_instalment_stricter (c : Bool) (d : Cents) (n : Nat) :
    instalmentsAllowedPerInstalment c d n = true → instalmentsAllowed c d n = true := by
  intro h
  simp only [instalmentsAllowedPerInstalment, instalmentsAllowed, Cents, Bool.and_eq_true,
    decide_eq_true_eq] at h ⊢
  obtain ⟨⟨⟨hc, h1⟩, h2⟩, h3⟩ := h
  exact ⟨⟨⟨hc, by omega⟩, h1⟩, h2⟩

/-- Source: Aviso 27500/2024 [decreto] art. 19 n.º 3 (vigor 1900-01-01). Monthly instalment: debt / n plus default interest on that amount from the end of the voluntary period to payment (interest is an input). -/
def instalmentAmount (debt : Cents) (n : Nat) (interest : Cents) : Cents := debt / (n : Int) + interest

/-- Source: Aviso 27500/2024 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Instalment for month (y, m) must be paid in that month by day 10. -/
def instalmentOnTime (y m : Nat) (paid : Date) : Bool := paid.y == y && paid.m == m && paid.d ≤ 10

/-- Source: Aviso 27500/2024 [decreto] art. 19 n.º 5 (vigor 1900-01-01). Missing instalment `k` makes every later instalment `j > k` due at once. -/
def acceleratedDue (missed j : Nat) : Bool := j > missed

/-- Source: Aviso 27500/2024 [decreto] art. 19 n.º 7 (vigor 1900-01-01). Urban operations: the plan may not exceed the initial execution period and always needs a guarantee. -/
def urbanInstalmentPlanOk (planMonthsEnd execMonthsEnd : Nat) (guarantee : Bool) : Bool :=
  planMonthsEnd ≤ execMonthsEnd && guarantee

/-! ### Art. 20 / 25 — payment period and extinction -/

/-- Source: Aviso 27500/2024 [decreto] art. 20 n.º 1, 2 e 4 (vigor 1900-01-01). Voluntary payment period in days from notification: 60 for the RJUE art. 34 n.º 2-3 case, a specific legal/regulatory period if any, else 30. -/
def paymentPeriodDays (rjueArt34 : Bool) (specific : Option Nat) : Nat :=
  if rjueArt34 then 60 else specific.getD 30

/-- Source: Aviso 27500/2024 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Moratorium may never be granted. -/
def moratoriumAllowed : Bool := false

/-- Source: Aviso 27500/2024 [decreto] art. 25 n.º 1-2 (vigor 1900-01-01). Non-payment in the period extinguishes the procedure unless double the amount is paid in the 10 following days. -/
def extinguished (paidInPeriod : Bool) (daysLate : Nat) (paidLate : Cents) (assessed : Cents) : Bool :=
  !paidInPeriod && !(1 ≤ daysLate && daysLate ≤ 10 && paidLate ≥ 2 * assessed)

theorem rescue_needs_double (a : Cents) (h : 0 < a) : extinguished false 5 a a = true := by
  simp only [Cents] at *
  unfold extinguished; simp; omega

/-! ### Art. 26 — exemptions -/

inductive EntityKind
  | association        -- humanitarian, cultural, local development, sports (a)
  | ipss               -- (b)
  | publicUtility      -- with the listed aims (c)
  | other

/-- Source: Aviso 27500/2024 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Legal persons exempt for activities directly and immediately serving their statutory aims (legally constituted). -/
def entityExempt (k : EntityKind) (legallyConstituted directForStatutoryAims : Bool) : Bool :=
  match k with
  | .other => false
  | _ => legallyConstituted && directForStatutoryAims

/-- Source: Aviso 27500/2024 [decreto] art. 26 n.º 2 b) (vigor 1900-01-01). Free museum entry: age ≤ 18, teachers, students, age > 60. -/
def museumEntryExempt (age : Nat) (teacher student : Bool) : Bool :=
  age ≤ 18 || teacher || student || age > 60

/-- Source: Aviso 27500/2024 [decreto] art. 26 n.º 2 a) e c) (vigor 1900-01-01). Exempt acts: controlled-cost housing licences; use of municipal property / public space for non-profit artistic or cultural purposes. -/
def actExempt (controlledCostHousing culturalNonProfitUse : Bool) : Bool :=
  controlledCostHousing || culturalNonProfitUse

/-- Source: Aviso 27500/2024 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Volunteer firefighters within arts. 3 and 5 of the Murtosa firefighter regulation: free access to municipal sports/cultural initiatives and museums. -/
def firefighterFreeAccess (withinFirefighterRegulation : Bool) : Bool := withinFirefighterRegulation

/-- Source: Aviso 27500/2024 [decreto] art. 26 n.º 4 (vigor 1900-01-01). Discretionary total/partial exemption by reasoned Câmara deliberation (social cases or relevant municipal interest); fraction granted is an input, capped at 100 %. -/
def discretionaryExemption (deliberation : Bool) (granted : Rate) : Rate :=
  if deliberation then max 0 (min granted 100000) else 0

/-! ### Art. 27 — reductions -/

/-- Source: Aviso 27500/2024 [decreto] art. 27 n.º 1-2 (vigor 1900-01-01). 20 % off licences for conservation / reconstruction / alteration / enlargement works in classified buildings or in urban-rehabilitation programmes. -/
def heritageReduction (worksOfListedType classifiedOrRehab : Bool) : Rate :=
  if worksOfListedType && classifiedOrRehab then 20000 else 0

/-- Source: Aviso 27500/2024 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Priority tourism/industry operations: 5 %, plus 10 points if the company is seated in the municipality and creates jobs (additive reading). -/
def tourismIndustryReduction (priority seatInMunicipality createsJobs : Bool) : Rate :=
  if !priority then 0 else if seatInMunicipality && createsJobs then 15000 else 5000

/-- Source: Aviso 27500/2024 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Multiplicative reading of "acrescida em 10 %": 5 % × 1,10. -/
def tourismIndustryReductionMult (priority seatInMunicipality createsJobs : Bool) : Rate :=
  if !priority then 0 else if seatInMunicipality && createsJobs then 5500 else 5000

theorem tourism_readings_differ :
    tourismIndustryReduction true true true - tourismIndustryReductionMult true true true = 9500 := by decide

/-- Source: Aviso 27500/2024 [decreto] art. 27 n.º 4-6 (vigor 1900-01-01). Energy/water-saving works and strategic collective facilities: a requested, reasoned reduction of the Tabela art. 7 n.º 1-4 fees, up to 10 %. -/
def cappedWorksReduction (requestedReasoned qualifies : Bool) (granted : Rate) : Rate :=
  if requestedReasoned && qualifies then max 0 (min granted 10000) else 0

inductive FeeKind
  | allotment              -- operações de loteamento
  | worksLicence (singleFamilyConstruction : Bool)
  | otherMunicipal

/-- Source: Aviso 27500/2024 [decreto] art. 27 n.º 7 (vigor 1900-01-01). Youth card: 30 % off municipal fees, except allotment fees for single-family housing; works licences only for single-family construction. -/
def youthCardReduction (k : FeeKind) (allotmentForSingleFamily : Bool) : Rate :=
  match k with
  | .allotment => if allotmentForSingleFamily then 0 else 30000
  | .worksLicence sf => if sf then 30000 else 0
  | .otherMunicipal => 30000

/-- Source: Aviso 27500/2024 [decreto] art. 27 n.º 8 (vigor 1900-01-01). Senior card: 30 % off municipal fees, except all allotment fees; works licences only for single-family construction. -/
def seniorCardReduction (k : FeeKind) : Rate :=
  match k with
  | .allotment => 0
  | .worksLicence sf => if sf then 30000 else 0
  | .otherMunicipal => 30000

/-- Source: Aviso 27500/2024 [decreto] art. 27 n.º 9 a) (vigor 1900-01-01). Volunteer firefighters, own first home licence / prior communication, by complete years of service: 5-10 → 25 %, 11-15 → 40 %, 16-20 → 60 %, > 20 → 80 %. -/
def firefighterHousingReduction (eligible : Bool) (years : Nat) : Rate :=
  if !eligible || years < 5 then 0
  else if years ≤ 10 then 25000
  else if years ≤ 15 then 40000
  else if years ≤ 20 then 60000
  else 80000

/-- Source: Aviso 27500/2024 [decreto] art. 27 n.º 9 b) (vigor 1900-01-01). Volunteer firefighters: 50 % off municipal pool access for themselves and/or minors of the household. -/
def firefighterPoolReduction (eligible : Bool) : Rate := if eligible then 50000 else 0

/-- Complete years make the bands exhaustive from 5 years on, and the reduction never decreases with service. -/
theorem firefighter_monotone (a b : Nat) (h : a ≤ b) :
    firefighterHousingReduction true a ≤ firefighterHousingReduction true b := by
  unfold firefighterHousingReduction
  simp only [Bool.not_true, Bool.false_or]
  split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;>
    (try split) <;> (try split) <;> simp_all <;> omega

/-- Source: Aviso 27500/2024 [decreto] art. 27 n.º 10 (vigor 1900-01-01). Local sports clubs / recreational groups: 20 % off advertising fees for supports in their premises advertising sponsors. -/
def clubAdvertisingReduction (seatInMunicipality sponsorAdvertisingProven : Bool) : Rate :=
  if seatInMunicipality && sponsorAdvertisingProven then 20000 else 0

inductive Occupation | openTerrace | flowerBoxes | platforms

/-- Source: Aviso 27500/2024 [decreto] art. 27 n.º 11-12 (vigor 1900-01-01). Maximum reduction for shops occupying public space: in 2025 (or later years if the Câmara extends it), up to 80 % / 80 % / 75 %. -/
def publicSpaceMaxReduction (year : Nat) (extendedByDeliberation : Bool) : Occupation → Rate
  | o => if year = 2025 || extendedByDeliberation then
           match o with
           | .openTerrace => 80000
           | .flowerBoxes => 80000
           | .platforms => 75000
         else 0

/-! ### Art. 30 — extension of licence / prior communication -/

/-- Source: Aviso 27500/2024 [decreto] art. 30 n.º 1 (vigor 1900-01-01). Extension request on time if filed at least 30 days before the term. -/
def extensionRequestOnTime (request term : Date) : Bool := request.toDays + 30 ≤ term.toDays

/-- Source: Aviso 27500/2024 [decreto] art. 30 n.º 1 (vigor 1900-01-01). Deemed notification of approval = registration of the letter + 3 working days. -/
def deemedNotification (hol : Date → Bool) (registration : Date) : Date :=
  addBusinessDays hol registration 3

/-- Source: Aviso 27500/2024 [decreto] art. 30 n.º 1-2 (vigor 1900-01-01). Fee paid in 30 days of deemed notification; otherwise collected coercively with the use-licence assessment. -/
def extensionFeeCoercive (hol : Date → Bool) (registration paid : Date) : Bool :=
  decide ((deemedNotification hol registration).addDays 30 < paid)

/-- A letter registered on Friday 3 Jan 2025 is deemed notified on Wednesday 8 Jan (no holidays). -/
example : deemedNotification noHolidays ⟨2025, 1, 3⟩ = ⟨2025, 1, 8⟩ := by
  decide +kernel

/-! ### Art. 31 — measurements -/

/-- Source: Aviso 27500/2024 [decreto] art. 31 n.º 2 (vigor 1900-01-01). Each measured total is rounded up to the charging unit (`unit` in the measurement's fine units). -/
def roundUpMeasure (x unit : Nat) : Nat := (x + unit - 1) / unit * unit

theorem roundUp_ge (x u : Nat) (hu : 0 < u) : x ≤ roundUpMeasure x u := by
  unfold roundUpMeasure
  have := Nat.div_add_mod' (x + u - 1) u
  have := Nat.mod_lt (x + u - 1) hu
  omega

/-- Source: Aviso 27500/2024 [decreto] art. 31 n.º 3 (vigor 1900-01-01). Common areas apportioned in proportion to each use's area (share × total, exact numerator over `totalOwn`). -/
def commonShareTimesTotal (common ownArea : Nat) : Nat := common * ownArea

/-- Source: Aviso 27500/2024 [decreto] art. 31 n.º 4 (vigor 1900-01-01). Area increase at final approval: the fee difference is charged at issue of the licence. -/
def areaIncreaseCharge (feeFinal feeInitial : Cents) : Cents := max 0 (feeFinal - feeInitial)

/-- Source: Aviso 27500/2024 [decreto] art. 31 n.º 5 (vigor 1900-01-01). Licensing time for alteration projects: the attached schedule, or else the execution period with a 30-day minimum. -/
def alterationLicensingDays (schedule : Option Nat) (execDays : Nat) : Nat :=
  match schedule with
  | some d => d
  | none => max execDays 30

/-! ### Art. 33 — partial licence -/

/-- Source: Aviso 27500/2024 [decreto] art. 33 n.º 1-2 (vigor 1900-01-01). Partial licence only exceptionally, with justification, and valid for at most three years. -/
def partialLicenceOk (exceptionalJustified : Bool) (validityYears : Nat) : Bool :=
  exceptionalJustified && validityYears ≤ 3

/-! ### Art. 34 — advance collection of public-space fees -/

/-- Source: Aviso 27500/2024 [decreto] art. 34 a) (vigor 1900-01-01). Annual fee due by 31 December of the previous year. -/
def annualDue (year : Nat) : Date := ⟨year - 1, 12, 31⟩

/-- Source: Aviso 27500/2024 [decreto] art. 34 a) (vigor 1900-01-01). New annual licence: twelfths from the month of the day after issue to the end of that year. -/
def duodecimos (issue : Date) : Nat := 13 - (issue.addDays 1).m

/-- Source: Aviso 27500/2024 [decreto] art. 34 b) (vigor 1900-01-01). Monthly fee due by the last working day of the previous month. -/
def monthlyDue (hol : Date → Bool) (y m : Nat) : Date :=
  let py := if m = 1 then y - 1 else y
  let pm := if m = 1 then 12 else m - 1
  lastBusinessOnOrBefore hol ⟨py, pm, Date.daysInMonth py pm⟩ 31

/-- Source: Aviso 27500/2024 [decreto] art. 34 b) (vigor 1900-01-01). New monthly licence: days to the end of the month, excluding the issue day. -/
def monthlyFractionDays (issue : Date) : Nat := Date.daysInMonth issue.y issue.m - issue.d

/-- Source: Aviso 27500/2024 [decreto] art. 34 c) (vigor 1900-01-01). Weekly fee due by the last working day before the period. -/
def weeklyDue (hol : Date → Bool) (periodStart : Date) : Date :=
  lastBusinessOnOrBefore hol (Date.ofDays (periodStart.toDays - 1)) 31

theorem duodecimos_examples :
    duodecimos ⟨2025, 1, 15⟩ = 12 ∧ duodecimos ⟨2025, 1, 31⟩ = 11 ∧ duodecimos ⟨2025, 6, 10⟩ = 7 := by decide

/-- Literal reading: issuing on 31 December charges the following year in full. -/
theorem duodecimos_dec31 : duodecimos ⟨2025, 12, 31⟩ = 12 := by decide

/-- Fees for February 2025 occupation are due Friday 31 Jan 2025; for June 2025, Friday 30 May 2025 (31 May is a Saturday). -/
example : monthlyDue noHolidays 2025 2 = ⟨2025, 1, 31⟩ ∧ monthlyDue noHolidays 2025 6 = ⟨2025, 5, 30⟩ := by
  decide +kernel

/-! ### Art. 40 — beach fees -/

/-- Source: Aviso 27500/2024 [decreto] art. 40 n.º 2 (vigor 1900-01-01). Revenue split: 5 % Fundo Ambiental, 5 % Fundo Azul, 90 % municipality (exact, 10⁻⁵ cent). -/
def beachSplit (collected : Cents) : Int × Int × Int :=
  (scaled collected 5000, scaled collected 5000, scaled collected 90000)

theorem beachSplit_total (c : Cents) :
    (beachSplit c).1 + (beachSplit c).2.1 + (beachSplit c).2.2 = scaled c 100000 := by
  simp only [beachSplit, scaled]; omega

/-- Source: Aviso 27500/2024 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Amounts collected in month (y, m) are transferred to the two funds by the end of the following month. -/
def beachTransferDeadline (y m : Nat) : Date :=
  let ny := if m = 12 then y + 1 else y
  let nm := if m = 12 then 1 else m + 1
  ⟨ny, nm, Date.daysInMonth ny nm⟩

/-! ### Art. 48 — renewals -/

/-- Source: Aviso 27500/2024 [decreto] art. 48 n.º 4 (vigor 1900-01-01). Renewal on request: in the 30 days before expiry. -/
def renewalRequestOnTime (request expiry : Date) : Bool :=
  request.toDays < expiry.toDays && expiry.toDays ≤ request.toDays + 30

/-- Source: Aviso 27500/2024 [decreto] art. 48 n.º 8 a) (vigor 1900-01-01). Minimum notice of non-renewal: 30 days for periods over six months, 15 days otherwise. -/
def nonRenewalNoticeDays (periodMonths : Nat) : Nat := if periodMonths > 6 then 30 else 15

/-- Source: Aviso 27500/2024 [decreto] art. 48 n.º 6-8 (vigor 1900-01-01). Renewed iff the fee is paid and no party gave timely written non-renewal notice. -/
def renewed (periodMonths : Nat) (notice : Option Date) (term : Date) (feePaid : Bool) : Bool :=
  let timelyNotice := match notice with
    | some n => decide (n.toDays + nonRenewalNoticeDays periodMonths ≤ term.toDays)
    | none => false
  feePaid && !timelyNotice

/-- Source: Aviso 27500/2024 [decreto] art. 48 n.º 6 (vigor 1900-01-01). Annually renewable licences last one year from issue. -/
def annualLicenceEnd (issue : Date) : Date := addYears issue 1

/-! ### Art. 50 — averbamento -/

/-- Source: Aviso 27500/2024 [decreto] art. 50 n.º 2 e 6 (vigor 1900-01-01). Averbamento fee: base, plus 50 % if filed after 20 days (or another legal period) from the facts (exact, 10⁻⁵ cent). -/
def averbamentoFee (base : Cents) (daysSinceFacts : Nat) (otherPeriod : Option Nat) : Int :=
  if daysSinceFacts > otherPeriod.getD 20 then scaled base 150000 else scaled base 100000

/-! ### Art. 52 — extinction grounds -/

/-- Source: Aviso 27500/2024 [decreto] art. 52 (vigor 1900-01-01). Extinction: renunciation, death/dissolution, expiry without renewal, public interest, sanctioned breach, missed annual payment, or > 3 missed monthly payments (consecutive or not). -/
def licenceExtinguished (renounced deathOrDissolution expiredNotRenewed publicInterest sanctionedBreach : Bool)
    (annualPayer annualPaid : Bool) (monthlyPayer : Bool) (missedMonths : Nat) : Bool :=
  renounced || deathOrDissolution || expiredNotRenewed || publicInterest || sanctionedBreach ||
    (annualPayer && !annualPaid) || (monthlyPayer && missedMonths > 3)

/-! ### Art. 55 — urgent documents -/

/-- Source: Aviso 27500/2024 [decreto] art. 55 n.º 2 (vigor 1900-01-01). Urgent if it must be met within 72 hours of entry (or of the despacho, when one is needed). -/
def isUrgent (requestedInWriting : Bool) (deadlineHours : Nat) : Bool :=
  requestedInWriting && deadlineHours ≤ 72

/-- Source: Aviso 27500/2024 [decreto] art. 55 n.º 1 e 3 (vigor 1900-01-01). Urgent: fee + 50 %, only legal exemptions/reductions apply; otherwise the regulatory reduction applies (exact, 10⁻⁵ cent). -/
def documentFee (base : Cents) (urgent : Bool) (regulatoryRelief legalRelief : Rate) : Int :=
  if urgent then reduced (base * 3) legalRelief / 2
  else reduced base (max regulatoryRelief legalRelief)

/-- An IPSS exempt under art. 26 (100 % regulatory relief) pays nothing normally, 150 % if urgent. -/
theorem urgent_ipss_cliff (b : Cents) :
    documentFee b false 100000 0 = 0 ∧ documentFee b true 100000 0 = scaled b 150000 := by
  have hm : (max (100000 : Int) 0) = 100000 := by decide
  constructor
  · show b * (100000 - max 100000 0) = 0
    rw [hm]; simp
  · show b * 3 * (100000 - 0) / 2 = b * 150000
    rw [Int.sub_zero, Int.mul_assoc, show (3 : Int) * 100000 = 2 * 150000 by decide,
      ← Int.mul_assoc, Int.mul_comm b 2, Int.mul_assoc, Int.mul_ediv_cancel_left _ (by decide)]

/-! ### Art. 59 — contraordenações -/

inductive Offence | inaccurateData | lateCounterPayment   -- n.º 3 c) and d)

structure Frame where
  min : Cents
  max : Cents
  deriving Repr, DecidableEq

/-- Source: Aviso 27500/2024 [decreto] art. 59 n.º 5-8 (vigor 1900-01-01). Coima frame: c) 50-150 €, d) 25-75 € for natural persons; doubled for legal persons; negligence halves the maximum. -/
def coimaFrame (o : Offence) (legalPerson negligent : Bool) : Frame :=
  let base : Frame := match o with
    | .inaccurateData => ⟨5000, 15000⟩
    | .lateCounterPayment => ⟨2500, 7500⟩
  let f := if legalPerson then (⟨base.min * 2, base.max * 2⟩ : Frame) else base
  if negligent then ⟨f.min, f.max / 2⟩ else f

/-- Every frame, including negligent ones, is non-empty. -/
theorem coima_frames_nonempty (o : Offence) (lp n : Bool) : (coimaFrame o lp n).min ≤ (coimaFrame o lp n).max := by
  cases o <;> cases lp <;> cases n <;> decide

/-- Source: Aviso 27500/2024 [decreto] art. 59 n.º 3 d) (vigor 1900-01-01). Offence d): eventual-assessment fee not paid within 10 days of issue of the Guia. -/
def lateCounterPaymentOffence (daysSinceGuia : Nat) (paid : Bool) : Bool := !paid && daysSinceGuia > 10

/-- Source: Aviso 27500/2024 [decreto] art. 59 n.º 3 a)-b) e 4 (vigor 1900-01-01). Offences a) and b) take the coima frame for lack of licensing (input). -/
def frameForUnlicensed (unlicensedFrame : Frame) : Frame := unlicensedFrame

/-- Art. 59 d) bites on day 11, inside art. 20's default 30-day window (resolved by art. 20's "prazo específico" proviso). -/
theorem coima_d_window_shorter :
    lateCounterPaymentOffence 11 false = true ∧ 11 ≤ paymentPeriodDays false none := by decide

/-! ### Art. 65 — entry into force -/

/-- Source: Aviso 27500/2024 [decreto] art. 65 (vigor 1900-01-01). Enters into force 15 days after publication in the DR. -/
def entryIntoForce (publication : Date) : Date := publication.addDays 15

end Law.Acts.Aviso_27500_2024.P007
