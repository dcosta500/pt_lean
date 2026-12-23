import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1789: FATCA alternative procedures, commitments and arrears (Lei 8/2012), municipal
# regulations (DL 177/2001), tobacco transitional rules (Lei 109/2015), RJUE entry into force (DL 136/2014),
# industry licensing transition (DL 73/2015), qualifications system (DL 396/2007), land-registry transition
# (DL 116/2008) and basic/secondary curriculum (DL 55/2018)

## Articles formalized
* DL 64/2016 anexo art. 20 (alternative procedures for new accounts opened before entry into force).
* Lei 8/2012 arts. 3 (definitions: multi-year commitments, arrears, available funds), 4-B (debt-reduction reserve
  of 50 %), 8 (75 % cap on the revenue forecast, impediment for violators of art. 7), 15 (31 January declarations
  and their recipients), 16 (payment plan within 60 days).
* DL 177/2001 arts. 2 (6-month confirmation of old municipal regulations, 30-day public consultation) and 5
  (entry into force 120 days after publication).
* Lei 109/2015 arts. 6 (smoking permission until 2020-12-31, sale windows until 2017-05-20, 30-day list) and 9
  (art. 10-A from 2020-05-20 for flavours with an EU share of 3 % or more).
* DL 136/2014 decreto art. 12 and anexo2 art. 130 (120 days after publication).
* DL 73/2015 arts. 6, 7, 8, 11 (30/90-day deadlines, equal sharing of costs, fee prohibition, pending processes).
* DL 396/2007 arts. 3 (RVCC age 18, certified training), 6 (CNQ updates: 3-month implementation window),
  9 (double-certification modalities, adult courses from 18, regulating instrument).
* DL 116/2008 art. 33 (free registration until 2011-12-02).
* DL 55/2018 arts. 5 (school year, 180 days), 12 (curricular autonomy up to 25 %), 29 (retention).

## Modelling choices and readings
* Periods in days: by CC art. 296, the rules of CC art. 279 apply to the periods fixed by law «na
  falta de disposição especial em contrário»: the day of the triggering event is not counted (b) and
  the days are consecutive (`Date.addDays t n`). For DL 64/2016, CPPT art. 20 n.º 1 says the same
  («de modo contínuo»). Two periods run in an administrative procedure and are in working days:
  those of DL 73/2015 arts. 6 n.º 1 and 11 n.º 2 (CPA art. 87 c); the SIR has the same rule for its
  own periods, art. 16 n.º 1 a)). They receive the calendar `c` of the days counted. If the CPA also
  governed Lei 8/2012 art. 16 n.º 1 and Lei 109/2015 art. 6 n.º 7, periods between public bodies,
  those would end later than here. The move of an end on a Sunday or holiday (CC 279 e)) is not
  applied.
* Periods in months or years end on the corresponding day, or on the last day of the month when
  there is none (`Law.Prazos.addMonths`, CC 279 c)).
* Entry-into-force dates not stated in the article are parameters (DL 64/2016 regulation, Lei 8/2012 amending law
  of art. 16, Lei 109/2015, DL 73/2015, DL 116/2008). DL 136/2014 decreto art. 10 (read from the DB) says the
  annex republishes DL 555/99, so "presente diploma" in anexo2 art. 130 is DL 555/99: its publication date is a
  parameter (not the 2014 date).
* DL 64/2016 art. 20 n.º 5/6: «o mês de julho [setembro] seguinte à data» is read as the next July (September)
  strictly after the month of identification. The finding below holds equally if the month of identification counts.
* Lei 8/2012 art. 8 n.º 1: the 75 % cap is compared exactly (`200 * f ≤ 75 * (r1 + r2 - extra)`);
  the usable forecast is the floor of the cap. «Deduzida dos montantes de receita com caráter
  pontual» is read as referring to the revenue of the two years, so the one-off amounts leave the
  sum before the average. If it refers to the average, they are deducted in full from it
  (`forecastWithinCapAverage`), and the cap is lower. N.º 5 «O impedimento» is read as the n.º 3
  impediment (the word of n.º 4).
* Lei 8/2012 art. 8 n.º 2: the cap «cessa quando estas deixem de ter pagamentos em atraso», so it
  ends for good, until the next 31 December, on the first moment without arrears.
* Lei 8/2012 art. 8 is formalized for an entity to which it applies. DL 127/2012 [corpo] art. 22 n.º
  1 (vigor 2015-06-03) has an exception, which is not modelled: «A adesão a programa de assistência
  económica suspende, até à conclusão da utilização do financiamento destinado a reduzir os
  pagamentos em atraso, a aplicação à entidade beneficiária do disposto no artigo 8.º da LCPA.»
* Lei 8/2012 art. 16 n.º 1: the plan goes to DGO and, for local administration, also to DGAL (additive reading).
* Lei 8/2012 art. 3 e): the 30 or 60-day term of DL 62/2013 art. 5 is an input (`PaymentTerm`), not derived here.
* DL 55/2018 art. 29: which years end a cycle, and which cycle a year belongs to, are inputs (the article does not
  list them).
* DL 55/2018 art. 29 n.º 1 speaks of the learning of the cycle as a whole and gives no test. The
  test is an input (`judge`), which receives the subject of each result. Portaria 223-A/2018 art. 32
  n.º 6 has one for the general basic education, formalized in
  `Law/Acts/Portaria_223_A_2018/P007.lean`; an example uses its alínea b). In the basic education
  n.º 8 of that article also leaves out Oferta Complementar and, in the 1.º ciclo, Apoio ao Estudo.
  DL 55/2018 art. 29 n.º 6 does not name them, so `progressesEndOfCycle` does not remove them:
  whoever applies that test leaves them out of `results`.
* DL 73/2015 art. 11 n.º 2: in both cases it is the coordinating entity that «pode determinar» the
  new regime, and only once the DL is in force. On its own initiative it may do so only after the 30
  days the interested party has to object. A request or a communication made before the entry into
  force counts, since the article does not exclude it: only the decision has to be later. In the
  other reading both have to be made with the DL in force.
* DL 177/2001 art. 2: a regulation submitted in time stays effective while the municipal bodies have
  not decided, and loses effect if they refuse to confirm it. The submission has to fall in the six
  months, which start with the entry into force.
* DL 116/2008 art. 33 n.º 1, «ocorram após a entrada em vigor»: a fact of the very day of entry into
  force is included, since the law is already in force on that day. The reading that leaves it out
  is `registrationMandatoryNextDay`.
* DL 396/2007 art. 6 n.os 8-9: actions already running are unaffected; actions starting within 3 months of the
  publication may still use the old referential; later ones must use the update.

## Findings
* `at_deadline_before_fi_deadline_august` (depends on the reading): by DL 64/2016 anexo art. 20
  n.º 5 the FI reports «até ao último dia do mês de julho seguinte à data em que a conta seja
  identificada» or, if later, «até ao último dia do mês seguinte»; by n.º 6 the AT sends the same
  information «até ao dia 30 do mês de setembro seguinte» or, if later, «no prazo de 90 dias». If
  «seguinte» is the next July or September after the identification, for an account identified in
  August the AT's deadline (the 90 days, which end between 30 October and 29 November) falls eight
  to nine months before the FI's (31 July of the next year). If both are the months of the year
  after the identification, the AT's deadline is 30 September of that year, after the FI's, and the
  defect disappears (`year_after_reading_consistent_example`). No paragraph says of which year they
  are.

## Notes (not findings)
* DL 396/2007 art. 3 has no alínea c) in the DB text (b then d); nothing turns on it here.
* Lei 8/2012 art. 3 b): "more than one year or years other than the year of assumption" reduces to "some payment
  year differs from the year of assumption" (`multiyear_iff_some_other_year`).
* Lei 109/2015 art. 6 and DL 116/2008 art. 33 are spent transitional windows; formalized as stated.

## Left out
DL 116/2008 art. 27 (triaged: expired on 2008-12-31). Lei 8/2012 art. 3 a), c), d) beyond the predicates used;
the content of the due-diligence procedures of DL 64/2016 arts. 11-14 cited by art. 20.
-/

namespace Law.Acts.Varios.P1789

open Law
open Law.Prazos (addMonths addC)

/-! ## Date helpers -/

/-- Last day of month `m` of year `y`. -/
def lastDay (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- The later of two dates. -/
def dmax (a b : Date) : Date := if a ≤ b then b else a

/-- Inclusive window test. -/
def within (start stop d : Date) : Bool := decide (start ≤ d) && decide (d ≤ stop)

/-! ## DL 64/2016 anexo art. 20 -/

inductive Holder | individual | entity
  deriving DecidableEq, Repr

/-- Source: DL 64/2016 [anexo] art. 20 n.º 1 (vigor 1900-01-01). The alternative procedures may be chosen for new accounts opened before the regulation's entry into force. -/
def alternativeAvailable (entryIntoForce opened : Date) : Bool := decide (opened < entryIntoForce)

/-- Source: DL 64/2016 [anexo] art. 20 n.º 2 (vigor 1900-01-01). Deadline (n.os 2 to 4) of one year from entry into force. -/
def alternativeDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce 12

/-- What the FI must do with an account under the alternative procedures. -/
structure AltDuties where
  selfCertArt12 : Bool      -- n.º 2 a)
  dueDiligenceArt14 : Bool  -- n.º 2 b)
  close : Bool              -- n.º 3
  dueDiligenceArt11_7_12 : Bool  -- n.º 4 a)
  dueDiligenceArt13 : Bool  -- n.º 4 b)
  deriving DecidableEq, Repr

/-- Source: DL 64/2016 [anexo] art. 20 n.º 2 a) (vigor 1900-01-01). Source: DL 64/2016 [anexo] art. 20 n.º 3 (vigor 1900-01-01). Source: DL 64/2016 [anexo] art. 20 n.º 4 (vigor 1900-01-01). Duties by holder type: documentation (n.º 2), closure if documentation not obtained (n.º 3) and, for those closed accounts, pre-existing-account due diligence (n.º 4, even if not high-value). -/
def altDuties (h : Holder) (documentationObtained : Bool) : AltDuties :=
  { selfCertArt12 := h == .individual
    dueDiligenceArt14 := h == .entity
    close := !documentationObtained
    dueDiligenceArt11_7_12 := !documentationObtained && h == .individual
    dueDiligenceArt13 := !documentationObtained && h == .entity }

/-- Source: DL 64/2016 [anexo] art. 20 n.º 5 (vigor 1900-01-01). Last day of the next July after the identification month. -/
def nextJulyEnd (id : Date) : Date := if id.m < 7 then ⟨id.y, 7, 31⟩ else ⟨id.y + 1, 7, 31⟩

/-- Source: DL 64/2016 [anexo] art. 20 n.º 5 (vigor 1900-01-01). Last day of the month following identification. -/
def endOfFollowingMonth (id : Date) : Date :=
  if id.m = 12 then lastDay (id.y + 1) 1 else lastDay id.y (id.m + 1)

/-- Source: DL 64/2016 [anexo] art. 20 n.º 5 (vigor 1900-01-01). FI deadline to report an account identified (under n.º 2 or n.º 4) as US reportable or held by an NPFI: the later of the two dates. -/
def fiDeadline (id : Date) : Date := dmax (nextJulyEnd id) (endOfFollowingMonth id)

/-- Source: DL 64/2016 [anexo] art. 20 n.º 6 (vigor 1900-01-01). 30 September after the identification month. -/
def nextSept30 (id : Date) : Date := if id.m < 9 then ⟨id.y, 9, 30⟩ else ⟨id.y + 1, 9, 30⟩

/-- Source: DL 64/2016 [anexo] art. 20 n.º 6 (vigor 1900-01-01). AT deadline to send the information to the US authorities: the later of 30 September following or 90 days after identification. -/
def atDeadline (id : Date) : Date := dmax (nextSept30 id) (id.addDays 90)

/-- Source: DL 64/2016 [anexo] art. 20 n.º 7 (vigor 1900-01-01). New entity accounts opened before 2015-01-01 may be treated as pre-existing entity accounts, applying art. 13 whatever the balance. -/
def mayTreatAsPreexisting (h : Holder) (opened : Date) : Bool :=
  h == .entity && decide (opened < (⟨2015, 1, 1⟩ : Date))

/-- Finding (depends on the reading): if «seguinte» is the next July or September, for every account
identified in August 2017 (any day) the AT must send the information before the FI is obliged to
report it. There is no defect if both months are those of the year after the identification. -/
theorem at_deadline_before_fi_deadline_august :
    ∀ d : Nat, d < 31 → atDeadline ⟨2017, 8, d + 1⟩ < fiDeadline ⟨2017, 8, d + 1⟩ := by
  decide

/-- For any August identification the FI deadline is 31 July of the next year, whether or not the month
of identification counts as "following": the August conflict does not depend on that choice. -/
theorem fi_deadline_august_is_next_july (d : Nat) : fiDeadline ⟨2017, 8, d⟩ = ⟨2018, 7, 31⟩ := by
  simp [fiDeadline, nextJulyEnd, endOfFollowingMonth, dmax, lastDay, Date.daysInMonth]
  decide

/-- The other reading of art. 20 n.º 6, "30 September of the year after identification": the AT
deadline then follows the FI's and there is no defect. -/
def atDeadlineYearAfter (id : Date) : Date := dmax ⟨id.y + 1, 9, 30⟩ (id.addDays 90)

theorem year_after_reading_consistent_example :
    ∀ d : Nat, d < 31 → fiDeadline ⟨2017, 8, d + 1⟩ ≤ atDeadlineYearAfter ⟨2017, 8, d + 1⟩ := by
  decide

theorem closed_accounts_get_preexisting_dd (h : Holder) :
    (altDuties h false).close = true ∧
    ((altDuties h false).dueDiligenceArt11_7_12 || (altDuties h false).dueDiligenceArt13) = true := by
  cases h <;> decide

/-! ## Lei 8/2012 -/

/-- Source: Lei 8/2012 [corpo] art. 3 b) (vigor 2026-06-02). Multi-year commitment: payments in more than one economic year or in years other than the year of assumption. -/
def isMultiyear (assumedYear : Nat) (paymentYears : List Nat) : Bool :=
  paymentYears.any (fun y => paymentYears.any (· != y)) || paymentYears.any (· != assumedYear)

theorem multiyear_iff_some_other_year (a : Nat) (ys : List Nat) :
    isMultiyear a ys = ys.any (· != a) := by
  unfold isMultiyear
  cases h : ys.any (· != a)
  · have hall : ∀ x ∈ ys, x = a := by
      intro x hx
      simpa using List.any_eq_false.mp h x hx
    simp only [Bool.or_false]
    apply List.any_eq_false.mpr
    intro y hy
    simp only [Bool.not_eq_true]
    apply List.any_eq_false.mpr
    intro z hz
    simp [hall y hy, hall z hz]
  · simp

/-- Payment term of DL 62/2013 art. 5 n.os 1 to 3 (input). -/
inductive PaymentTerm | d30 | d60
  deriving DecidableEq, Repr

def PaymentTerm.days : PaymentTerm → Nat
  | .d30 => 30
  | .d60 => 60

/-- Source: Lei 8/2012 [corpo] art. 3 e) (vigor 2026-06-02). An account payable (certain, liquid and due) is in arrears once it remains unpaid beyond the 30 or 60-day term. -/
def inArrears (certainLiquidDue : Bool) (term : PaymentTerm) (daysOutstanding : Nat) : Bool :=
  certainLiquidDue && decide (daysOutstanding > term.days)

/-- Components of available funds (each already net of amounts committed or spent). -/
structure FundComponents where
  correctedAppropriation3m : Cents
  stateTransfers3m : Cents
  ownRevenueCollected : Cents
  ownRevenueForecast3m : Cents
  loans : Cents
  qrenPending : Cents
  authorisedArt4 : Cents

/-- Source: Lei 8/2012 [corpo] art. 3 f) (vigor 2026-06-02). Available funds: the sum of subparagraphs i) to vii), each when applicable and not committed or spent. -/
def availableFunds (c : FundComponents) : Cents :=
  c.correctedAppropriation3m + c.stateTransfers3m + c.ownRevenueCollected + c.ownRevenueForecast3m +
    c.loans + c.qrenPending + c.authorisedArt4

/-- Source: Lei 8/2012 [corpo] art. 4-B n.º 1 (vigor 2015-03-18). Source: Lei 8/2012 [corpo] art. 4-B n.º 3 (vigor 2015-03-18). Debt-reduction reserve: 50 % of the increase in arrears over the year ended 30 June preceding the budget; none if arrears did not increase. Exact, in units of 10⁻⁵ cent. -/
def reserve (arrearsIncrease : Cents) : Int :=
  if arrearsIncrease > 0 then scaled arrearsIncrease 50000 else 0

theorem reserve_nonneg (x : Cents) : 0 ≤ reserve x := by
  unfold reserve scaled; unfold Cents at *; split <;> omega

/-- Source: Lei 8/2012 [corpo] art. 8 n.º 1 (vigor 2015-03-18). The forecast of own revenue for the next three months is within 75 % of the average same-period revenue of the last two years, net of one-off revenue. -/
def forecastWithinCap (forecast r1 r2 oneOff : Cents) : Prop :=
  200 * forecast ≤ 75 * (r1 + r2 - oneOff)

instance (f r1 r2 o : Cents) : Decidable (forecastWithinCap f r1 r2 o) := by
  unfold forecastWithinCap; infer_instance

/-- Source: Lei 8/2012 [corpo] art. 8 n.º 1 (vigor 2015-03-18). The other reading: the one-off
revenue is deducted from the average, 75 % × ((r1 + r2) / 2 − oneOff). -/
def forecastWithinCapAverage (forecast r1 r2 oneOff : Cents) : Prop :=
  200 * forecast ≤ 75 * (r1 + r2 - 2 * oneOff)

/-- Deducting from the average is the stricter reading. -/
theorem average_reading_stricter (f r1 r2 o : Cents) (ho : 0 ≤ o)
    (h : forecastWithinCapAverage f r1 r2 o) : forecastWithinCap f r1 r2 o := by
  unfold forecastWithinCapAverage at h
  unfold forecastWithinCap
  unfold Cents at *
  omega

/-- The readings differ: revenue of 1000 in each year, 400 of it one-off, forecast of 600. -/
theorem cap_readings_differ :
    forecastWithinCap 600 1000 1000 400 ∧ ¬ forecastWithinCapAverage 600 1000 1000 400 := by
  unfold forecastWithinCap forecastWithinCapAverage Cents
  decide

/-- Source: Lei 8/2012 [corpo] art. 8 n.º 3 (vigor 2015-03-18). Source: Lei 8/2012 [corpo] art. 8 n.º 4 (vigor 2015-03-18). The art. 7 impediment lasts until arrears return to their value before the violation. -/
def impedimentActive (violatedArt7 : Bool) (arrearsNow arrearsBeforeViolation : Cents) : Bool :=
  violatedArt7 && decide (arrearsNow > arrearsBeforeViolation)

/-- Source: Lei 8/2012 [corpo] art. 8 n.º 1, 2, 3 a), 5 (vigor 2015-03-18). Forecast usable in
available funds: zero under the n.º 3 a) impediment (unless the commitment is backed by consigned
revenue); capped at 75 % if the entity had arrears on 31 December and has not been without them
since (`clearedSince`); otherwise in full. -/
def usableForecast (impediment consignedRevenue arrearsDec31 clearedSince : Bool)
    (forecast r1 r2 oneOff : Cents) : Cents :=
  if impediment && !consignedRevenue then 0
  else if arrearsDec31 && !clearedSince then min forecast ((75 * (r1 + r2 - oneOff)) / 200)
  else forecast

/-- Source: Lei 8/2012 [corpo] art. 8 n.º 3 b) (vigor 2015-03-18). Under the impediment, the art. 4 n.º 1 temporary increase also needs prior authorisation of the finance minister (unless consigned revenue). -/
def art4IncreaseNeedsFinanceAuth (impediment consignedRevenue : Bool) : Bool := impediment && !consignedRevenue

theorem usable_le_forecast (i c a p : Bool) (f r1 r2 o : Cents) (hf : 0 ≤ f) :
    usableForecast i c a p f r1 r2 o ≤ f := by
  unfold usableForecast; unfold Cents at *
  split
  · exact hf
  · split
    · exact Int.min_le_left _ _
    · exact Int.le_refl _

theorem usable_within_cap (f r1 r2 o : Cents) :
    forecastWithinCap (usableForecast false false true false f r1 r2 o) r1 r2 o := by
  show 200 * min f ((75 * (r1 + r2 - o)) / 200) ≤ 75 * (r1 + r2 - o)
  have h1 := Int.min_le_right f ((75 * (r1 + r2 - o)) / 200)
  have h2 : 200 * ((75 * (r1 + r2 - o)) / 200) ≤ 75 * (r1 + r2 - o) := Int.mul_ediv_self_le (by decide)
  exact Int.le_trans (Int.mul_le_mul_of_nonneg_left h1 (by decide)) h2

/-- An entity that has paid all its arrears is no longer capped, whatever it owed on 31 December. -/
theorem cap_ends_with_arrears (c a : Bool) (f r1 r2 o : Cents) :
    usableForecast false c a true f r1 r2 o = f := by
  simp [usableForecast]

/-- Administration subsector of the entity. -/
inductive Subsector | central | regional | local
  deriving DecidableEq, Repr

/-- Recipients of declarations and plans. -/
inductive Recipient
  | financeMinister | regionalFinanceMember | municipalAssembly | municipalChamber | dgo | dgal
  deriving DecidableEq, Repr

/-- Source: Lei 8/2012 [corpo] art. 15 n.º 1 (vigor 2015-03-18). The declarations on 31 December of year `y` are due by 31 January of `y + 1`. -/
def declarationDeadline (y : Nat) : Date := ⟨y + 1, 1, 31⟩

/-- Source: Lei 8/2012 [corpo] art. 15 n.º 2 (vigor 2015-03-18). Recipients by subsector (central, social security and SNS: finance minister; regional: regional finance member; local: assembly and chamber). -/
def declarationRecipients : Subsector → List Recipient
  | .central => [.financeMinister]
  | .regional => [.regionalFinanceMember]
  | .local => [.municipalAssembly, .municipalChamber]

/-- Source: Lei 8/2012 [corpo] art. 15 n.º 4 (vigor 2015-03-18). Failing to declare (or send, or publish) by the deadline is a disciplinary offence. -/
def disciplinaryOffence (y : Nat) (sentOn : Option Date) (published : Bool) : Bool :=
  match sentOn with
  | none => true
  | some d => decide (declarationDeadline y < d) || !published

/-- Source: Lei 8/2012 [corpo] art. 16 n.º 1 (vigor 2015-03-18). Entities with arrears on 2014-12-31 must present a payment plan within 60 days of entry into force. -/
def planDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 60

/-- Source: Lei 8/2012 [corpo] art. 16 n.º 1 (vigor 2015-03-18). Recipients of the plan (DGO; for local administration also DGAL). -/
def planRecipients : Subsector → List Recipient
  | .local => [.dgo, .dgal]
  | _ => [.dgo]

/-- Source: Lei 8/2012 [corpo] art. 16 n.º 1 (vigor 2015-03-18). Who must present a plan. -/
def mustPresentPlan (arrearsOn20141231 : Cents) : Bool := decide (arrearsOn20141231 > 0)

/-- Source: Lei 8/2012 [corpo] art. 16 n.º 2 (vigor 2015-03-18). Amounts of the plan add to the commitments of the period in which they are liquidated. -/
def commitmentsWithPlan (commitments planInstalment : Cents) : Cents := commitments + planInstalment

/-! ## DL 177/2001 -/

/-- DL 177/2001 publication date (DR header). -/
def dl177Publication : Date := ⟨2001, 6, 4⟩

/-- Source: DL 177/2001 [decreto] art. 5 (vigor 1900-01-01). Entry into force 120 days after publication. -/
def dl177EntryIntoForce : Date := dl177Publication.addDays 120

theorem dl177_entry : dl177EntryIntoForce = ⟨2001, 10, 2⟩ := by decide +kernel

/-- Source: DL 177/2001 [decreto] art. 2 (vigor 1900-01-01). Last day to submit old municipal regulations to confirmation: six months after entry into force. -/
def confirmationDeadline : Date := addMonths dl177EntryIntoForce 6

/-- The confirmation procedure of an old municipal regulation. -/
structure Confirmation where
  submittedOn : Date
  /-- Days of public consultation before the submission. -/
  consultationDays : Nat
  /-- Day on which the municipal bodies refused to confirm it, if they did. -/
  refusedOn : Option Date

/-- Source: DL 177/2001 [decreto] art. 2 (vigor 1900-01-01). Submitted «no prazo máximo de seis
meses a contar da entrada em vigor», after public consultation «por prazo não inferior a 30 dias».
-/
def Confirmation.inTime (p : Confirmation) : Bool :=
  decide (dl177EntryIntoForce ≤ p.submittedOn) && decide (p.submittedOn ≤ confirmationDeadline) &&
    decide (30 ≤ p.consultationDays)

/-- The regulation was not refused by day `d`. -/
def Confirmation.notRefusedBy (p : Confirmation) (d : Date) : Bool :=
  match p.refusedOn with
  | none => true
  | some r => decide (d < r)

/-- Source: DL 177/2001 [decreto] art. 2 (vigor 1900-01-01). An old municipal regulation (not
contrary to the diploma) is effective on `d` until the deadline, and after it only if it was
submitted in time, «sob pena de ineficácia»; a refusal of the municipal bodies ends its effect. -/
def oldRegulationEffective (notContrary : Bool) (p : Option Confirmation) (d : Date) : Bool :=
  notContrary &&
    match p with
    | none => decide (d ≤ confirmationDeadline)
    | some q => (decide (d ≤ confirmationDeadline) || q.inTime) && q.notRefusedBy d

theorem unconfirmed_ineffective_after_deadline (nc : Bool) :
    oldRegulationEffective nc none ⟨2002, 4, 3⟩ = false := by
  have : decide ((⟨2002, 4, 3⟩ : Date) ≤ confirmationDeadline) = false := by decide +kernel
  simp [oldRegulationEffective, this]

/-- A submission of 1990 does not count, one of the last day does, and a refusal ends the effect. -/
theorem confirmation_examples :
    oldRegulationEffective true (some ⟨⟨1990, 1, 1⟩, 30, none⟩) ⟨2002, 4, 3⟩ = false ∧
    oldRegulationEffective true (some ⟨⟨2002, 4, 2⟩, 30, none⟩) ⟨2002, 4, 3⟩ = true ∧
    oldRegulationEffective true (some ⟨⟨2002, 4, 2⟩, 30, some ⟨2002, 6, 1⟩⟩) ⟨2002, 6, 1⟩ =
      false := by
  decide +kernel

/-! ## Lei 109/2015 -/

/-- Source: Lei 109/2015 [decreto] art. 6 n.º 1 (vigor 2018-01-01). Source: Lei 109/2015 [decreto] art. 6 n.º 2 (vigor 2018-01-01). Places with smoking areas at entry into force keep the permission, if they meet art. 5 n.º 5 of Lei 37/2007 (original), until 2020-12-31. -/
def smokingPermissionKept (eligiblePlace hadSmokingArea meetsOriginalReqs : Bool) (d : Date) : Bool :=
  eligiblePlace && hadSmokingArea && meetsOriginalReqs && decide (d ≤ (⟨2020, 12, 31⟩ : Date))

inductive OldProduct | tobaccoOldLabel | eCigarette | herbalSmoking
  deriving DecidableEq, Repr

/-- Source: Lei 109/2015 [decreto] art. 6 n.º 3 (vigor 2018-01-01). Source: Lei 109/2015 [decreto] art. 6 n.º 4 (vigor 2018-01-01). Source: Lei 109/2015 [decreto] art. 6 n.º 5 (vigor 2018-01-01). Production (manufacture, import, entry) cut-off for the transitional sale window. -/
def productionCutoff : OldProduct → Date
  | .tobaccoOldLabel => ⟨2016, 5, 20⟩
  | .eCigarette => ⟨2016, 11, 20⟩
  | .herbalSmoking => ⟨2016, 5, 20⟩

/-- Source: Lei 109/2015 [decreto] art. 6 n.º 3 (vigor 2018-01-01). Old-rule products may be sold until 2017-05-20 if produced before the cut-off (special stamp validity aside). -/
def transitionalSaleAllowed (p : OldProduct) (produced sale : Date) : Bool :=
  decide (produced < productionCutoff p) && decide (sale ≤ (⟨2017, 5, 20⟩ : Date))

/-- Source: Lei 109/2015 [decreto] art. 6 n.º 7 (vigor 2018-01-01). IPAC communicates the art. 9 n.º 4 list to DGS within 30 days of entry into force. -/
def ipacListDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-- Source: Lei 109/2015 [decreto] art. 9 (vigor 1900-01-01). Art. 10-A applies from 2020-05-20 to characterising-flavour products whose EU sales are 3 % or more of their category (share in milli-percent); other products follow the general start (input). -/
def art10AApplies (share : Rate) (generalStart d : Date) : Bool :=
  if share ≥ 3000 then decide ((⟨2020, 5, 20⟩ : Date) ≤ d) else decide (generalStart ≤ d)

/-! ## DL 136/2014 -/

/-- Source: DL 136/2014 [decreto] art. 12 (vigor 1900-01-01). Entry into force 120 days after publication (2014-09-09). -/
def dl136EntryIntoForce : Date := (⟨2014, 9, 9⟩ : Date).addDays 120

theorem dl136_entry : dl136EntryIntoForce = ⟨2015, 1, 7⟩ := by decide +kernel

/-- Source: DL 136/2014 [anexo2] art. 130 (vigor 1900-01-01). The republished DL 555/99 entered into force 120 days after its own publication (a parameter). -/
def rjueEntryIntoForce (publication : Date) : Date := publication.addDays 120

/-! ## DL 73/2015 -/

/-- DL 73/2015 publication date (DR header). -/
def dl73Publication : Date := ⟨2015, 5, 11⟩

/-- Source: DL 73/2015 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The coordinating entity must
insert the requested digital title «no prazo de 30 dias contado da data do pedido» (titles issued
before DL 209/2008, or after it without digital support). `c` says which days count; the result is a
day number. -/
def digitalTitleDeadline (c : Nat → Bool) (requested : Date) : Nat := addC c requested.toDays 30

/-- Source: DL 73/2015 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Who may ask for a digital title. -/
def mayRequestDigitalTitle (hasTitle issuedBeforeDL209 hasDigitalSupport : Bool) : Bool :=
  hasTitle && (issuedBeforeDL209 || !hasDigitalSupport)

/-- Source: DL 73/2015 [decreto] art. 6 n.º 2 (vigor 1900-01-01). While the functionality is unavailable, the industrial must provide an organised file on request. -/
def mustProvideFile (functionalityAvailable requested : Bool) : Bool := !functionalityAvailable && requested

/-- Source: DL 73/2015 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Adaptation costs are borne in equal parts by IAPMEI and AMA (shares in half-cents: each pays `cost` half-cents). -/
def costShareHalfCents (cost : Cents) : Cents × Cents := (cost, cost)

theorem cost_shares_sum (c : Cents) : (costShareHalfCents c).1 + (costShareHalfCents c).2 = 2 * c := by
  simp [costShareHalfCents]; unfold Cents at *; omega

/-- Source: DL 73/2015 [decreto] art. 7 n.º 4 (vigor 1900-01-01). After the period, no fee may be charged for a permissive act unless all procedural acts went through the «Balcão do empreendedor», save temporary unavailability attested by AMA. -/
def feeChargeable (afterPeriod allActsViaBalcao attestedUnavailability : Bool) : Bool :=
  !afterPeriod || allActsViaBalcao || attestedUnavailability

/-- Source: DL 73/2015 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Protocols of art. 7-C n.º 5 SIR within 90 days of publication. -/
def protocolsDeadline : Date := dl73Publication.addDays 90

/-- Source: DL 73/2015 [decreto] art. 8 (vigor 1900-01-01). The SIR portarias are published within 90 days of publication. -/
def portariasDeadline : Date := dl73Publication.addDays 90

/-- The 90 days end on 2015-08-09, a Sunday. CC art. 279 e) would move the end to the next working
day, Monday the 10th; that move is not applied (see the header). -/
theorem dl73_90_days : portariasDeadline = ⟨2015, 8, 9⟩ ∧ protocolsDeadline = portariasDeadline := by decide +kernel

/-- What happened in a pending process about the passage to the new regime. -/
structure RegimeChange where
  /-- Day of the request of the interested party. -/
  requestedOn : Option Date
  /-- Day on which the entity communicated its own initiative. -/
  communicatedOn : Option Date
  /-- Day of the express objection of the interested party. -/
  objectedOn : Option Date
  /-- Day on which the coordinating entity determined the new regime. -/
  determinedOn : Option Date

/-- Source: DL 73/2015 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The objection is «manifestada no
prazo máximo de 30 dias contados da data da comunicação». `c` says which days count. -/
def objectedInTime (c : Nat → Bool) (communicated : Date) (objectedOn : Option Date) : Bool :=
  match objectedOn with
  | none => false
  | some o =>
      decide (communicated ≤ o) && decide (o.toDays ≤ addC c communicated.toDays 30)

/-- Source: DL 73/2015 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The entity may determine the new
regime on day `t`, with the DL in force, if the interested party had requested it, or, on its own
initiative, once the 30 days have passed without objection. -/
def mayDetermineNewRegime (c : Nat → Bool) (entryIntoForce : Date) (p : RegimeChange) (t : Date) :
    Bool :=
  decide (entryIntoForce ≤ t) &&
    ((match p.requestedOn with
      | none => false
      | some r => decide (r ≤ t)) ||
    (match p.communicatedOn with
      | none => false
      | some k =>
          decide (addC c k.toDays 30 < t.toDays) && !objectedInTime c k p.objectedOn))

/-- Source: DL 73/2015 [decreto] art. 11 n.ºs 1, 2 (vigor 1900-01-01). The new SIR applies to
processes started after the date of entry into force, and to pending ones when the coordinating
entity so determines, being allowed to. -/
def newRegimeApplies (c : Nat → Bool) (entryIntoForce started : Date) (p : RegimeChange) : Bool :=
  decide (entryIntoForce < started) ||
    match p.determinedOn with
    | none => false
    | some t => mayDetermineNewRegime c entryIntoForce p t

/-- Neither the request nor the initiative is enough without the decision of the entity. -/
theorem pending_needs_determination (c : Nat → Bool) (e s : Date) (r k o : Option Date)
    (h : ¬ e < s) : newRegimeApplies c e s ⟨r, k, o, none⟩ = false := by
  simp [newRegimeApplies, h]

/-- With the DL in force from 1 June 2015, a request and a decision of 2014 do not apply the new
regime; the same request with a decision of 1 June does. -/
example :
    let decidedOn := fun t : Date => newRegimeApplies (fun _ => true) ⟨2015, 6, 1⟩ ⟨2014, 1, 10⟩
      ⟨some ⟨2014, 2, 1⟩, none, none, some t⟩
    decidedOn ⟨2014, 3, 1⟩ = false ∧ decidedOn ⟨2015, 6, 1⟩ = true := by decide

/-- On its own initiative the entity has to wait: with every day counted, a communication of 1 July
allows the determination from 1 August, not on 31 July. -/
theorem initiative_waits_thirty_days :
    let p : RegimeChange := ⟨none, some ⟨2015, 7, 1⟩, none, none⟩
    mayDetermineNewRegime (fun _ => true) ⟨2015, 6, 1⟩ p ⟨2015, 7, 31⟩ = false ∧
    mayDetermineNewRegime (fun _ => true) ⟨2015, 6, 1⟩ p ⟨2015, 8, 1⟩ = true := by
  decide +kernel

/-- An objection in time stops the initiative of the entity. -/
theorem objection_stops_initiative (c : Nat → Bool) (e k o t : Date)
    (h : objectedInTime c k (some o) = true) :
    mayDetermineNewRegime c e ⟨none, some k, some o, some t⟩ t = false := by
  simp [mayDetermineNewRegime, h]

/-! ## DL 396/2007 -/

/-- Source: DL 396/2007 [corpo] art. 3 r) (vigor 2017-01-27). RVCC is open to individuals aged at least 18. -/
def rvccEligible (age : Nat) : Bool := decide (18 ≤ age)

/-- Source: DL 396/2007 [corpo] art. 3 g) (vigor 2017-01-27). Certified training: by a certified training entity or a recognised school. -/
def certifiedTraining (certifiedEntity recognisedSchool : Bool) : Bool := certifiedEntity || recognisedSchool

/-- Source: DL 396/2007 [corpo] art. 3 l) (vigor 2017-01-27). Initial double-certification training: initial training in the CNQ by a certified entity or recognised school. -/
def initialDoubleCert (inCNQ certifiedEntity recognisedSchool : Bool) : Bool :=
  inCNQ && certifiedTraining certifiedEntity recognisedSchool

inductive CNQUpdateStatus | unaffectedOngoing | optional | mandatory
  deriving DecidableEq, Repr

/-- Source: DL 396/2007 [corpo] art. 6 n.º 8 (vigor 2017-01-27). Source: DL 396/2007 [corpo] art. 6 n.º 9 (vigor 2017-01-27). An update is in force on publication without affecting ongoing actions; the training entity has three months to implement it in actions starting after publication. -/
def cnqUpdateStatus (published actionStart : Date) : CNQUpdateStatus :=
  if actionStart ≤ published then .unaffectedOngoing
  else if actionStart ≤ addMonths published 3 then .optional
  else .mandatory

inductive Modality
  | professional | apprenticeship | efJovens | efAdultos | cet | modular | artistic
  deriving DecidableEq, Repr

inductive Instrument | portariaEducationTraining | ownDiploma | unspecified
  deriving DecidableEq, Repr

/-- Source: DL 396/2007 [corpo] art. 9 n.º 3 (vigor 2017-01-27). Source: DL 396/2007 [corpo] art. 9 n.º 5 (vigor 2017-01-27). Regulating instrument: portaria for a) to d) and f); own diploma for e) (CET); g) not assigned. -/
def regulatedBy : Modality → Instrument
  | .cet => .ownDiploma
  | .artistic => .unspecified
  | _ => .portariaEducationTraining

/-- Source: DL 396/2007 [corpo] art. 9 n.º 1 d) (vigor 2017-01-27). Adult education and training courses: aged 18 or more, unqualified or inadequately qualified, without completed basic or secondary education. -/
def efaEligible (age : Nat) (unqualified completedSecondary : Bool) : Bool :=
  decide (18 ≤ age) && unqualified && !completedSecondary

theorem efa_and_rvcc_same_age (a : Nat) : efaEligible a true false = rvccEligible a := by
  simp [efaEligible, rvccEligible]

/-! ## DL 116/2008 -/

/-- Source: DL 116/2008 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Mandatory registration applies
only to facts that «ocorram após a entrada em vigor», the very day of entry into force included. -/
def registrationMandatory (entryIntoForce fact : Date) (subjectToMandatory : Bool) : Bool :=
  subjectToMandatory && decide (entryIntoForce ≤ fact)

/-- The other reading: only facts of the days after the entry into force. -/
def registrationMandatoryNextDay (entryIntoForce fact : Date) (subjectToMandatory : Bool) : Bool :=
  subjectToMandatory && decide (entryIntoForce < fact)

/-- The readings differ on the day of entry into force. -/
theorem registration_readings_differ (e : Date) :
    registrationMandatory e e true = true ∧ registrationMandatoryNextDay e e true = false := by
  constructor
  · simp [registrationMandatory, show e ≤ e from Nat.le_refl _]
  · simp [registrationMandatoryNextDay, show ¬ e < e from Nat.lt_irrefl _]

/-- Source: DL 116/2008 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Source: DL 116/2008 [decreto] art. 33 n.º 3 (vigor 1900-01-01). Registration is free when requested by 2011-12-02 for facts before publication (2008-07-04), or for first inscriptions and justification registrations whatever the date of the fact. -/
def registrationFree (fact requested : Date) (firstInscriptionOrJustification : Bool) : Bool :=
  decide (requested ≤ (⟨2011, 12, 2⟩ : Date)) &&
    (decide (fact < (⟨2008, 7, 4⟩ : Date)) || firstInscriptionOrJustification)

/-! ## DL 55/2018 -/

/-- Source: DL 55/2018 [decreto] art. 5 n.º 1 (vigor 1900-01-01). School year starting year of a date: 1 September to 31 August. -/
def schoolYearStart (d : Date) : Nat := if 9 ≤ d.m then d.y else d.y - 1

/-- Source: DL 55/2018 [decreto] art. 5 n.º 2 (vigor 1900-01-01). The lective year has at least 180 effective days. -/
def lectiveYearValid (effectiveDays : Nat) : Bool := decide (180 ≤ effectiveDays)

theorem school_year_boundaries :
    schoolYearStart ⟨2024, 8, 31⟩ = 2023 ∧ schoolYearStart ⟨2024, 9, 1⟩ = 2024 := by decide

/-- The hours on which the percentage of art. 12 n.º 1 is taken. -/
inductive HoursBase
  /-- a) Weekly organisation: all the hours of the school year of the pupil. -/
  | weekly (yearHours : Nat)
  /-- b) Organisation by training cycle: only the sociocultural and scientific components. -/
  | trainingCycle (socioculturalHours scientificHours : Nat)

/-- Source: DL 55/2018 [decreto] art. 12 n.º 1 (vigor 1900-01-01). The total of the hours the
percentage refers to. -/
def HoursBase.total : HoursBase → Nat
  | .weekly h => h
  | .trainingCycle s c => s + c

/-- Source: DL 55/2018 [decreto] art. 12 n.ºs 1, 3, 5 (vigor 1900-01-01). A school may manage up to
25 % of those hours (more only under an innovation plan regulated by portaria), and no increase in
teaching staff may result. -/
def autonomyAllowed (managedHours : Nat) (base : HoursBase) (innovationPlan staffIncrease : Bool) :
    Bool :=
  (innovationPlan || decide (100 * managedHours ≤ 25 * base.total)) && !staffIncrease

/-- Basic-education cycle (input). -/
inductive Cycle | first | second | third
  deriving DecidableEq, Repr

/-- Deciding body for retention. -/
inductive Body | titularTeacherHearingDocentes | classCouncil
  deriving DecidableEq, Repr

/-- Source: DL 55/2018 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Body competent to decide retention. -/
def retentionBody : Cycle → Body
  | .first => .titularTeacherHearingDocentes
  | _ => .classCouncil

/-- Source: DL 55/2018 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Source: DL 55/2018 [decreto] art. 29 n.º 3 (vigor 1900-01-01). Retention in a non-terminal year is possible only exceptionally, when the missing learning (justifiably) compromises the next year, decided by the competent body, never in the 1st year. -/
def retentionPossibleNonTerminal (schoolYear : Nat) (terminalYear learningMissing compromisesNext : Bool)
    (cycle : Cycle) (decidedBy : Body) : Bool :=
  !terminalYear && learningMissing && compromisesNext && decide (schoolYear ≠ 1) &&
    decide (decidedBy = retentionBody cycle)

/-- The subjects that a test may have to tell apart. -/
inductive Disciplina
  /-- Português, or PLNM or PL2 in its place -/
  | portugues
  | matematica
  | educacaoMoralReligiosa
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 55/2018 [decreto] art. 29 n.ºs 1, 6 (vigor 1900-01-01). At the end of a cycle the
pupil progresses if «tenha desenvolvido as aprendizagens definidas para cada ciclo», judged as a
whole (`judge`) from the results, each with its subject and whether its learning was developed;
those of Educação Moral e Religiosa are not considered. -/
def progressesEndOfCycle (judge : List (Disciplina × Bool) → Bool)
    (results : List (Disciplina × Bool)) : Bool :=
  judge (results.filter fun r => r.1 != .educacaoMoralReligiosa)

theorem never_retained_first_year (t l c : Bool) (cy : Cycle) (b : Body) :
    retentionPossibleNonTerminal 1 t l c cy b = false := by
  simp [retentionPossibleNonTerminal]

/-- Whatever the test, the result in Educação Moral e Religiosa does not change it. -/
theorem emr_irrelevant (judge : List (Disciplina × Bool) → Bool) (xs : List (Disciplina × Bool))
    (dev : Bool) :
    progressesEndOfCycle judge ((.educacaoMoralReligiosa, dev) :: xs) =
      progressesEndOfCycle judge xs := by
  simp [progressesEndOfCycle]

/-- Example with one test, that of Portaria 223-A/2018 [decreto] art. 32 n.º 6 b) (2.º and 3.º
ciclos): Português and Matemática both not developed, or three subjects or more. With it, one
subject not developed does not stop the pupil, and Português and Matemática together do. -/
example :
    let judge := fun rs : List (Disciplina × Bool) =>
      !(rs.contains (.portugues, false) && rs.contains (.matematica, false)) &&
        decide (rs.countP (fun r => !r.2) < 3)
    progressesEndOfCycle judge [(.portugues, false), (.matematica, true), (.outra, true)] = true ∧
    progressesEndOfCycle judge [(.portugues, false), (.matematica, false), (.outra, true)] =
      false := by
  decide

end Law.Acts.Varios.P1789
