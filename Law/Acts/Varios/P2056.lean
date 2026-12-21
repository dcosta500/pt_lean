import Law.Common

/-!
# Varios 2056: PRODER payments, ISP on fuel oil, social-security cheques and withholdings, Camões structure,
# GRA appointments, vehicle-inspection centres, foundations' initial endowment, LNG/CNG filling-station licences,
# food-safety tax sales area, IG «Lisboa» and IG «Algarve» wines, transitional edificability values, crop-insurance
# aid, State guarantees for the credit-recovery fund

## Articles formalized
* Portaria 94/2010 [anexo] art. 16 (annual advance ≤ 20 % of the approved amount, prior authorization, within
  PRODER availability; regularization by the last payment request; monthly accounts by day 20 of the next month;
  unjustified advances at 31 January of the next year returned unless IFAP authorizes the carry-over).
* Portaria 320-D/2011 art. 4 and 5 (ISP on fuel oil: 15,65 EUR / 1000 kg if sulphur ≤ 1 %, 29,92 EUR above).
* Portaria 66/2011 art. 17 (cheques dated more than one day before delivery are refused) and art. 18 (withheld
  amounts delivered within five days of the withholding, after the online communication).
* Portaria 194/2012 [anexo] art. 1 n.º 4 (at most 15 flexible units, the two cabinets of n.º 3 included).
* Portaria 269/2012 art. 3 (three-year commission, renewable for equal periods, terminable at any time; IRN members
  only from the conservador / ajudante careers).
* Portaria 221/2012 art. 6 (CITV equipment; heavy-vehicle brake testers may test light vehicles with tare
  > 1500 kg), art. 9 (≥ 2 inspectors and one per working line; 32 inspections per day and 4 per hour, halved when
  cumulating director functions; reinspections excluded), art. 10 (one year after publication to comply, except
  items a)-e); old combined brake testers count as heavy-vehicle testers).
* Portaria 75/2013 art. 3 (cash part of the initial endowment ≥ 100 000 EUR; 30 % as a non-binding target).
* Portaria 366/2013 art. 3 (licence 10 years from issue, extensions of 5 years each after an inspection) and
  art. 7 (technical requirements, with the self-service add-ons; tax and social-security status).
* Portaria 200/2013 art. 1 (weighting coefficients 90 % / 75 % / 60 % of the sales area by band; autonomous
  establishments count only if food or mixed).
* Portaria 130/2014 art. 9, 10, 11 (IG «Lisboa»: 200 hl/ha, annual adjustment, IG split of the excess; minimum
  natural and acquired alcohol by product; «Leve» window; licoroso total alcohol).
* Portaria 72/2014 art. 8, 9, 10 (IG «Algarve»: 90 hl/ha, same adjustment rule; natural 10 % vol; acquired
  minimums).
* Portaria 219/2016 art. 4 (pre-existing plans keep the Portaria 202/70 values until 13 July 2020 if not
  altered or revised; never the art. 3 values).
* Portaria 172/2016 art. 2 (new art. 9 n.º 1 of Portaria 18/2015: 60 % / 57 % of the insurance premium).
* Portaria 343-A/2017 art. 4 (guarantees 145 116 000 + 155 897 500 = 301 013 500 EUR) and art. 7 (decision
  within 10 business days; CMVM proof; the n.º 2 guarantee granted at most 365 days after the offer starts and up
  to the art. 4 n.º 1 b) amount).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); alcohol in tenths of % vol; areas in m², weighted areas in
  hundredths of m². Day periods are consecutive days (`Date.addDays`); "dias úteis" use a business-day count with
  holidays as a parameter.
* Portaria 320-D/2011: the NC codes are replaced by the sulphur criterion stated in the same sentence.
* Portaria 66/2011 art. 17 only bars back-dated cheques; post-dated cheques are not addressed (accepted here).
* Portaria 221/2012 art. 9 n.º 5 «o número de inspeções a que se refere o número anterior»: halving both the daily
  and the hourly cap, or only the daily one (`HalvingReading`; `halving_readings_differ`).
* Portaria 200/2013 art. 1: the coefficient applies to the whole area of the establishment according to its band
  (`weightedWhole`); a marginal-bracket reading (`weightedMarginal`) is encoded for comparison.
* Portaria 130/2014 art. 9 n.º 2 / Portaria 72/2014 art. 8 n.º 2 «o qual não pode exceder ... 25 % do rendimento»:
  read as the adjustment being at most 25 % of the base yield (`adjustmentOk`); the grammatical reading on the
  adjusted limit itself (≤ 25 % of the base) is encoded as `adjustmentOkLiteral`, and the two admit no common
  value (`adjustment_readings_disjoint`). Note only: «o qual» can grammatically refer to the adjustment.
* Portaria 130/2014 art. 11 n.º 2 «Leve» is read as a special rule displacing n.º 1 a), d), e)
  (`leve_below_general_minimum`).
* Portaria 343-A/2017 art. 7 n.º 6 «até 365 dias após» read as on or before start + 365 days.

## Findings
* `tax_cliff_5000`, `weighted_cliff_1750`, `marginal_monotone` (depends on the reading): Portaria
  200/2013 art. 1 n.º 1 sets a coefficient by band: «A área de venda do estabelecimento igual ou
  superior a 1750 m2 e inferior a 5000 m2 está sujeita a um coeficiente de ponderação de 75%», and
  60 % from 5000 m². No rule says whether it applies to the whole area or only to the part inside
  the band.
  - If it applies to the whole area, which the wording «A área de venda do estabelecimento»
    supports, the weighted area drops when the area crosses a band boundary: every area 5000..6248
    m² weighs less than 4999 m², and 1750..2098 m² less than 1749 m². At 7 EUR per m², an
    establishment of 5000 m² pays 21 000 EUR and one of 4999 m² pays 26 244,75 EUR. This step may
    also be a choice of the portaria. `weightedWhole` encodes this reading.
  - If it applies band by band, the weighted area never falls and the defect disappears.
    `weightedMarginal` encodes this reading.
  - The 7 EUR per m² come from Portaria 215/2012 art. 4, which is not in the DB: the value is
    defined locally and was not checked. The drop does not depend on it.

## Notes (not findings)
* Portaria 221/2012 art. 6 n.º 1 has its opening sentence duplicated in the DB text (artefact).
* Portaria 221/2012 art. 10 n.º 2 «mencionadas no artigo anterior» points to art. 9 (inspectors); the entities are
  those of art. 10 n.º 1. The deadline is the same either way.
* Portaria 219/2016 art. 4: after 13 July 2020 an unaltered plan of n.º 1 has neither the old values (n.º 2) nor the
  art. 3 values (n.º 1 is not time-limited) (`no_values_after_2020`); spent transitional rule, a note only.
* Portaria 75/2013 art. 3: the 100 000 EUR floor exceeds the 30 % target whenever the endowment is below
  333 333,34 EUR (`floor_binds_small`).

## Left out
Portaria 94/2010 art. 16 n.º 1 (payment by reimbursement, mode only); Portaria 194/2012 art. 1 n.os 1-3, 5-8 (list of
units, matrix model: organisational); Portaria 269/2012 art. 3 n.os 1-2 (who appoints / proposes); Portaria 221/2012
art. 6 n.º 2 (IMT decides when OBD and particle meters become mandatory: a parameter); the content of the
judgment-based requirements of Portaria 366/2013 art. 7 (inputs); Portaria 200/2013 art. 1 n.º 2 (definition of
autonomous establishment: input); wine practices and organoleptic requirements (inputs).
-/

namespace Law.Acts.Varios.P2056

open Law

/-! ## Calendar helpers -/

/-- A business day: Monday to Friday and not a holiday (holidays are a parameter). -/
def isBusinessDay (holiday : Date → Bool) (d : Date) : Bool := decide (d.weekday < 5) && !holiday d

/-- Number of business days in (a, b]. -/
def businessDaysAfter (holiday : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter
    (fun k => isBusinessDay holiday (Date.ofDays (a.toDays + k + 1)))).length

/-- The same calendar day `k` years later. -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-! ## Portaria 94/2010 art. 16 -/

/-- Source: Portaria 94/2010 [anexo] art. 16 n.º 2 e 6 (vigor 1900-01-01). An annual advance is lawful when previously
authorized by the managing authority, at most 20 % of the amount approved for the calendar year, and within the
PRODER financial availability. -/
def advanceOk (advance approvedYear availability : Cents) (authorized : Bool) : Bool :=
  authorized && decide (0 ≤ advance) && decide (advance * 100 ≤ approvedYear * 20) && decide (advance ≤ availability)

theorem advance_needs_authorization (a p v : Cents) : advanceOk a p v false = false := by
  simp [advanceOk]

/-- Source: Portaria 94/2010 [anexo] art. 16 n.º 3 (vigor 1900-01-01). The advance is regularized at the latest upon
the submission of the last payment request. -/
def regularizedInTime (regularization lastRequest : Date) : Bool := decide (regularization ≤ lastRequest)

/-- Source: Portaria 94/2010 [anexo] art. 16 n.º 4 (vigor 1900-01-01). Accounts for the expense of month `m` of year
`y` are rendered (electronic payment request) by day 20 of the following month. -/
def accountsDue (y m : Nat) : Date := if m = 12 then ⟨y + 1, 1, 20⟩ else ⟨y, m + 1, 20⟩

/-- Fate of an advance not justified by 31 January of the following year. -/
inductive AdvanceFate | keep | returnToIFAP | carryOver
  deriving DecidableEq, Repr

/-- Source: Portaria 94/2010 [anexo] art. 16 n.º 5 (vigor 1900-01-01). An advance of year `y` still unjustified on
31 January of `y + 1` is returned (or put at IFAP's disposal) unless IFAP authorizes its carry-over to the new
budget year. -/
def advanceFate (y : Nat) (justifiedOn : Option Date) (ifapAuthorizesCarry : Bool) : AdvanceFate :=
  match justifiedOn with
  | some j => if j ≤ (⟨y + 1, 1, 31⟩ : Date) then .keep
              else if ifapAuthorizesCarry then .carryOver else .returnToIFAP
  | none => if ifapAuthorizesCarry then .carryOver else .returnToIFAP

/-! ## Portaria 320-D/2011 art. 4 e 5 -/

/-- Source: Portaria 320-D/2011 [corpo] art. 4 (vigor 1900-01-01). ISP on fuel oil with sulphur ≤ 1 % (NC 2710 19 61):
15,65 EUR per 1000 kg, in cents. -/
def ispLowSulphur : Cents := 1565

/-- Source: Portaria 320-D/2011 [corpo] art. 5 (vigor 1900-01-01). ISP on heavy fuel oil with sulphur > 1 %
(NC 2710 19 63 to 2710 19 69): 29,92 EUR per 1000 kg, in cents. -/
def ispHighSulphur : Cents := 2992

/-- Source: Portaria 320-D/2011 [corpo] art. 4 (vigor 1900-01-01). Rate per 1000 kg by sulphur content (milli-percent);
art. 5 for content above 1 %. -/
def ispRate (sulphur : Rate) : Cents := if sulphur ≤ 1000 then ispLowSulphur else ispHighSulphur

/-- Source: Portaria 320-D/2011 [corpo] art. 5 (vigor 1900-01-01). Tax on `kg` kilograms, in thousandths of a cent
(exact; the Portaria does not round). -/
def ispDue (sulphur : Rate) (kg : Nat) : Int := ispRate sulphur * kg

theorem isp_monotone_in_sulphur (s t : Rate) (h : s ≤ t) : ispRate s ≤ ispRate t := by
  unfold Rate at *
  unfold ispRate
  by_cases h1 : s ≤ 1000 <;> by_cases h2 : t ≤ 1000 <;> simp [h1, h2, ispLowSulphur, ispHighSulphur] <;> omega

/-! ## Portaria 66/2011 -/

/-- Source: Portaria 66/2011 [corpo] art. 17 (vigor 1900-01-01). A cheque is refused when its issue date precedes the
delivery date by more than one day. -/
def chequeAccepted (issue delivery : Date) : Bool := decide (delivery.toDays ≤ issue.toDays + 1)

/-- Source: Portaria 66/2011 [corpo] art. 18 n.º 1 e 2 (vigor 1900-01-01). The withholding entity communicates the
withholding online and delivers the amounts within five days of the withholding. -/
def withholdingCompliant (withheld delivered : Date) (communicated : Bool) : Bool :=
  communicated && decide (withheld ≤ delivered) && decide (delivered.toDays ≤ withheld.toDays + 5)

/-! ## Portaria 194/2012 -/

/-- Source: Portaria 194/2012 [anexo] art. 1 n.º 3 e 4 (vigor 2018-07-20). Flexible units created by deliberation,
plus the two cabinets created by n.º 3, may not exceed 15 at any moment. -/
def flexibleUnitsOk (createdByDeliberation : Nat) : Bool := decide (createdByDeliberation + 2 ≤ 15)

theorem at_most_13_by_deliberation (n : Nat) : flexibleUnitsOk n = true ↔ n ≤ 13 := by
  simp [flexibleUnitsOk]

/-! ## Portaria 269/2012 -/

/-- Source: Portaria 269/2012 [corpo] art. 3 n.º 4 (vigor 1900-01-01). A GRA member is in office on `d` if `d` falls
within the initial three-year commission or its `renewals` three-year renewals, and the commission was not ended
earlier by despacho (`endedOn`). -/
def inCommission (start d : Date) (renewals : Nat) (endedOn : Option Date) : Bool :=
  decide (start ≤ d) && decide (d < plusYears start (3 * (renewals + 1))) &&
    (match endedOn with | some e => decide (d < e) | none => true)

/-- IRN careers. -/
inductive IrnCareer | conservador | ajudante | other
  deriving DecidableEq, Repr

/-- Source: Portaria 269/2012 [corpo] art. 3 n.º 2 e 3 (vigor 1900-01-01). Eligibility of a non-PJ member: public
employment, full real-time database access, and, for IRN, the conservador or ajudante career with recognized
competence and experience. -/
def eligibleNonPJ (publicEmployment fullAccess fromIRN : Bool) (career : IrnCareer) (competent : Bool) : Bool :=
  publicEmployment && fullAccess &&
    (!fromIRN || ((career == .conservador || career == .ajudante) && competent))

/-! ## Portaria 221/2012 -/

/-- Source: Portaria 221/2012 [decreto] art. 6 n.º 1 e 2 (vigor 2014-01-01). Required equipment: the load simulator
always; OBD diagnosis and the particle meter only once IMT's deliberation makes them mandatory. -/
def equipmentOk (obd particles loadSim obdMandatory particlesMandatory : Bool) : Bool :=
  loadSim && (!obdMandatory || obd) && (!particlesMandatory || particles)

/-- Brake-tester kinds. -/
inductive BrakeTester | heavy | light | oldCombined
  deriving DecidableEq, Repr

/-- Source: Portaria 221/2012 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Combined light/heavy testers approved under
earlier rules count as heavy-vehicle testers. -/
def effectiveTester : BrakeTester → BrakeTester
  | .oldCombined => .heavy
  | t => t

/-- Source: Portaria 221/2012 [decreto] art. 6 n.º 3 (vigor 2014-01-01). A tester may inspect a vehicle: light testers
light vehicles; heavy testers heavy vehicles, and light vehicles with tare above 1500 kg when technically and
metrologically capable. -/
def testerMayInspect (t : BrakeTester) (heavyVehicle : Bool) (tareKg : Nat) (capable : Bool) : Bool :=
  match effectiveTester t with
  | .light => !heavyVehicle
  | _ => heavyVehicle || (capable && decide (1500 < tareKg))

theorem light_1500_needs_light_tester (t : BrakeTester) (c : Bool) :
    testerMayInspect t false 1500 c = true ↔ effectiveTester t = .light := by
  cases t <;> cases c <;> simp [testerMayInspect, effectiveTester]

/-- Source: Portaria 221/2012 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Minimum inspectors in permanence: one per
working line, never fewer than two. -/
def minInspectors (lines : Nat) : Nat := max 2 lines

/-- Readings of art. 9 n.º 5. -/
inductive HalvingReading | both | dailyOnly
  deriving DecidableEq, Repr

/-- Source: Portaria 221/2012 [decreto] art. 9 n.º 4 e 5 (vigor 1900-01-01). (daily, hourly) caps on inspections
(reinspections excluded): 32 / 4, halved when the inspector is also technical or quality director. -/
def caps (r : HalvingReading) (cumulates : Bool) : Nat × Nat :=
  if cumulates then (16, if r = .both then 2 else 4) else (32, 4)

/-- Source: Portaria 221/2012 [decreto] art. 9 n.º 3, 4 e 5 (vigor 1900-01-01). An inspector's day is lawful when the
first inspections (reinspections excluded) stay within the daily cap and within the hourly cap in every hour.
`perHour` lists first inspections per hour of the working period. -/
def inspectorDayOk (r : HalvingReading) (cumulates : Bool) (perHour : List Nat) : Bool :=
  decide (perHour.sum ≤ (caps r cumulates).1) && perHour.all (fun n => decide (n ≤ (caps r cumulates).2))

theorem halving_readings_differ :
    inspectorDayOk .dailyOnly true [4, 4, 4, 4] = true ∧ inspectorDayOk .both true [4, 4, 4, 4] = false := by
  decide

/-- Requirements of annexes I and II, for the transitional regime. -/
inductive Requirement | doorHeight | pitAccessHeight | lineWidth | pitDrainage | escapeRoute | other (n : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 221/2012 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Requirements excepted from the
harmonization of pre-existing CITV (a)-e)). -/
def excepted : Requirement → Bool
  | .other _ => false
  | _ => true

/-- Source: Portaria 221/2012 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Pre-existing CITV must meet the new
requirements within one year of publication (2012-07-20). -/
def harmonizationDeadline : Date := plusYears ⟨2012, 7, 20⟩ 1

/-- Source: Portaria 221/2012 [decreto] art. 10 n.º 1 e 2 (vigor 1900-01-01). A pre-existing CITV is in breach on `d`
when, after the deadline, some unmet requirement is not one of the excepted items. -/
def preexistingInBreach (unmet : List Requirement) (d : Date) : Bool :=
  decide (harmonizationDeadline < d) && unmet.any (fun r => !excepted r)

/-! ## Portaria 75/2013 -/

/-- Source: Portaria 75/2013 [corpo] art. 3 (vigor 1900-01-01). Hard floor of the cash part of the initial endowment:
100 000 EUR. -/
def cashFloor : Cents := 10000000

/-- Source: Portaria 75/2013 [corpo] art. 3 (vigor 1900-01-01). The cash part complies when at least 100 000 EUR; the
30 % share is only a target ("tendencialmente"), reported separately. -/
def cashOk (cash : Cents) : Bool := decide (cashFloor ≤ cash)

/-- Source: Portaria 75/2013 [corpo] art. 3 (vigor 1900-01-01). The non-binding 30 % target. -/
def cashTargetMet (cash total : Cents) : Bool := decide (total * 30 ≤ cash * 100)

theorem floor_binds_small (cash total : Int) (ht : total * 30 < 1000000000) (h : cashOk cash = true) :
    cashTargetMet cash total = true := by
  simp only [cashOk, cashTargetMet, cashFloor, decide_eq_true_eq] at *
  have h' : (10000000 : Int) ≤ cash := h
  have g : total * 30 ≤ cash * 100 := by omega
  exact g

/-! ## Portaria 366/2013 -/

/-- Source: Portaria 366/2013 [corpo] art. 3 n.º 1, 2 e 3 (vigor 1900-01-01). Expiry of the operating licence: 10 years
from issue plus 5 years per extension; an extension counts only if preceded by the licensing entity's inspection
(`extensions` lists, for each, whether the inspection took place; counting stops at the first without). -/
def licenceExpiry (issued : Date) (extensions : List Bool) : Date :=
  plusYears issued (10 + 5 * (extensions.takeWhile id).length)

theorem no_inspection_no_extension (issued : Date) (rest : List Bool) :
    licenceExpiry issued (false :: rest) = plusYears issued 10 := by
  simp [licenceExpiry, List.takeWhile]

/-- Operating mode of the filling station. -/
inductive StationMode | attended | selfServiceAttended | selfServiceUnattended
  deriving DecidableEq, Repr

/-- Applicant facts for art. 7. -/
structure Applicant366 where
  staffAdequate : Bool
  fireSystemAroundUnits : Bool
  helpLine24h : Bool
  emergencyLineAndStandby : Bool
  videoSurveillance : Bool
  maintenancePlan : Bool
  socialSecurityRegular : Bool
  taxRegular : Bool

/-- Source: Portaria 366/2013 [corpo] art. 7 n.º 1 e 2 (vigor 1900-01-01). Technical and financial requirements: staff,
fire system for self-service with filling by the user, the three extra means for unattended self-service,
maintenance plan, regular social-security and tax status. -/
def requirementsMet (m : StationMode) (a : Applicant366) : Bool :=
  a.staffAdequate && a.maintenancePlan && a.socialSecurityRegular && a.taxRegular &&
  (m == .attended || a.fireSystemAroundUnits) &&
  (m != .selfServiceUnattended || (a.helpLine24h && a.emergencyLineAndStandby && a.videoSurveillance))

/-! ## Portaria 200/2013 art. 1 -/

/-- Source: Portaria 200/2013 [corpo] art. 1 n.º 1 (vigor 1900-01-01). Weighted sales area (hundredths of m²): the
coefficient of the band applies to the whole area (90 % below 1750 m², 75 % up to below 5000 m², 60 % above). -/
def weightedWhole (a : Nat) : Nat :=
  if a < 1750 then 90 * a else if a < 5000 then 75 * a else 60 * a

/-- The other reading: each coefficient applies only to the part of the area inside its band. -/
def weightedMarginal (a : Nat) : Nat :=
  90 * min a 1750 + 75 * (min a 5000 - 1750) + 60 * (a - 5000)

/-- Source: Portaria 200/2013 [corpo] art. 1 n.º 2 e 3 (vigor 1900-01-01). An autonomous establishment's area counts
only if it is a food or mixed retail establishment (and then not in the host's area). -/
def autonomousCounts (foodOrMixed : Bool) : Bool := foodOrMixed

/-- Source: Portaria 215/2012 [decreto] art. 4 (vigor 2012-07-17). 2013 food-safety tax: 7 EUR per
m² of sales area; here applied to the weighted area of Portaria 200/2013 art. 1, in cents. Portaria
215/2012 is not in the DB, so the 7 EUR are an unchecked value. -/
def tax2013 (a : Nat) : Nat := 7 * weightedWhole a

/-- Finding (depends on the reading): if the coefficient applies to the whole area, 5000 m² pay less
than 4999 m². If it applies band by band, there is no drop (`marginal_monotone`). -/
theorem tax_cliff_5000 : tax2013 4999 = 2624475 ∧ tax2013 5000 = 2100000 := by decide

/-- In the same reading, every area from 5000 to 6248 m² pays less than 4999 m². -/
theorem tax_drop_after_5000 (a : Nat) (h1 : 5000 ≤ a) (h2 : a ≤ 6248) : tax2013 a < tax2013 4999 := by
  unfold tax2013 weightedWhole
  rw [if_neg (by omega), if_neg (by omega)]; simp; omega

/-- In the same reading, every area from 1750 to 2098 m² weighs less than 1749 m². -/
theorem weighted_cliff_1750 (a : Nat) (h1 : 1750 ≤ a) (h2 : a ≤ 2098) : weightedWhole a < weightedWhole 1749 := by
  unfold weightedWhole
  rw [if_neg (by omega), if_pos (by omega)]; simp; omega

/-- Band by band, a larger area never weighs less: in this reading the defect disappears. -/
theorem marginal_monotone (a b : Nat) (h : a ≤ b) : weightedMarginal a ≤ weightedMarginal b := by
  unfold weightedMarginal
  omega

/-! ## Yield per hectare (Portaria 130/2014 art. 9, Portaria 72/2014 art. 8) -/

/-- Source: Portaria 130/2014 [decreto] art. 9 n.º 1 (vigor 1900-01-01). IG «Lisboa»: 200 hl/ha. -/
def baseYieldLisboa : Nat := 200

/-- Source: Portaria 72/2014 [decreto] art. 8 n.º 1 (vigor 1900-01-01). IG «Algarve»: 90 hl/ha. -/
def baseYieldAlgarve : Nat := 90

/-- Source: Portaria 130/2014 [decreto] art. 9 n.º 2 (vigor 1900-01-01). An annual adjustment to limit `l` is lawful if
it departs from the base by at most 25 % of the base (same rule in Portaria 72/2014 art. 8 n.º 2). -/
def adjustmentOk (base l : Nat) : Bool := decide (100 * l ≤ 125 * base) && decide (75 * base ≤ 100 * l)

/-- Grammatical alternative: the adjusted limit itself at most 25 % of the base (comparison only). -/
def adjustmentOkLiteral (base l : Nat) : Bool := decide (100 * l ≤ 25 * base)

theorem adjustment_readings_disjoint (base l : Nat) (hb : 0 < base) :
    ¬ (adjustmentOk base l = true ∧ adjustmentOkLiteral base l = true) := by
  simp [adjustmentOk, adjustmentOkLiteral]; omega

/-- Source: Portaria 72/2014 [decreto] art. 8 n.º 2 e 3 (vigor 1900-01-01). Quantity (hl) keeping the IG for a harvest
of `produced` hl on `ares` (1/100 ha) under limit `l` hl/ha; the excess may go to wine without IG. Same rule in
Portaria 130/2014 art. 9 n.º 3. -/
def igQuantity (produced l ares : Nat) : Nat := min produced (l * ares / 100)

/-- Source: Portaria 130/2014 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Excess over the limit, usable only without
the IG; exceeding the limit does not forfeit the IG for the quantity within it. -/
def excessQuantity (produced l ares : Nat) : Nat := produced - igQuantity produced l ares

theorem split_exact (p l a : Nat) : igQuantity p l a + excessQuantity p l a = p := by
  unfold excessQuantity igQuantity; have := Nat.min_le_left p (l * a / 100); omega

/-! ## IG «Lisboa» wines (Portaria 130/2014 art. 10, 11) -/

/-- Products for the natural-alcohol minimums. -/
inductive MustLisboa | vinho | baseEspumante | baseEspumanteQualidade | frisante | frisanteGaseificado
  | ligeiro | licoroso
  deriving DecidableEq, Repr

/-- Source: Portaria 130/2014 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Minimum natural alcohol of the musts,
tenths of % vol. -/
def naturalMinLisboa : MustLisboa → Nat
  | .vinho | .baseEspumante | .baseEspumanteQualidade => 90
  | .frisante | .frisanteGaseificado | .ligeiro => 75
  | .licoroso => 120

/-- Source: Portaria 130/2014 [decreto] art. 10 n.º 1 e 2 (vigor 1900-01-01). Natural minimum, «Leve» wines 7,5 %. -/
def naturalOkLisboa (p : MustLisboa) (leve : Bool) (natural : Nat) : Bool :=
  decide ((if leve then 75 else naturalMinLisboa p) ≤ natural)

/-- Finished products of IG «Lisboa». -/
inductive ProductLisboa | vinho | espumante | espumanteQualidade | frisante | frisanteGaseificado | ligeiro
  | licoroso | aguardenteVinica | aguardenteBagaceira
  deriving DecidableEq, Repr

/-- Source: Portaria 130/2014 [decreto] art. 11 n.º 1 (vigor 2018-09-06). Minimum acquired alcohol, tenths of % vol. -/
def acquiredMinLisboa : ProductLisboa → Nat
  | .vinho => 100
  | .espumante => 95
  | .espumanteQualidade => 100
  | .frisante | .frisanteGaseificado | .ligeiro => 75
  | .licoroso => 150
  | .aguardenteVinica | .aguardenteBagaceira => 375

/-- Analysis of a finished product (alcohol in tenths of % vol, acidity in tenths of g/l tartaric, overpressure in
tenths of bar). -/
structure Analysis where
  acquired : Nat
  total : Nat
  acidity : Nat
  overpressure : Nat
  otherParamsOk : Bool

/-- Source: Portaria 130/2014 [decreto] art. 11 n.º 1, 2, 3, 5 e 6 (vigor 2018-09-06). Approval: «Leve» (only vinho,
frisante, frisante gaseificado) needs acquired 7,5-10,5 % vol, acidity ≥ 4,5 g/l and, for wine, overpressure
≤ 1 bar; otherwise the product minimum; licorosos also total alcohol ≥ 17,5 %; other parameters as an input. -/
def approvedLisboa (p : ProductLisboa) (leve : Bool) (x : Analysis) : Bool :=
  x.otherParamsOk &&
  (if leve then
     (p == .vinho || p == .frisante || p == .frisanteGaseificado) &&
     decide (75 ≤ x.acquired) && decide (x.acquired ≤ 105) && decide (45 ≤ x.acidity) &&
     (p != .vinho || decide (x.overpressure ≤ 10))
   else decide (acquiredMinLisboa p ≤ x.acquired)) &&
  (p != .licoroso || decide (175 ≤ x.total))

theorem leve_below_general_minimum :
    approvedLisboa .vinho true ⟨80, 80, 50, 5, true⟩ = true ∧
    approvedLisboa .vinho false ⟨80, 80, 50, 5, true⟩ = false := by decide

/-- Correspondence of musts to finished products. -/
def productOfMust : MustLisboa → ProductLisboa
  | .vinho => .vinho
  | .baseEspumante => .espumante
  | .baseEspumanteQualidade => .espumanteQualidade
  | .frisante => .frisante
  | .frisanteGaseificado => .frisanteGaseificado
  | .ligeiro => .ligeiro
  | .licoroso => .licoroso

theorem acquired_ge_natural_lisboa (m : MustLisboa) :
    naturalMinLisboa m ≤ acquiredMinLisboa (productOfMust m) := by
  cases m <;> decide

/-! ## IG «Algarve» wines (Portaria 72/2014 art. 9, 10) -/

/-- Musts of IG «Algarve». -/
inductive MustAlgarve | tinto | brancoRosado | licorosoTinto | licorosoBrancoRosado | baseEspumante
  deriving DecidableEq, Repr

/-- Source: Portaria 72/2014 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Minimum natural alcohol: 10 % vol for every
must (tenths of % vol). -/
def naturalMinAlgarve (_ : MustAlgarve) : Nat := 100

/-- Wines of IG «Algarve». -/
inductive WineAlgarve | tinto | brancoRosado | licoroso | espumante
  deriving DecidableEq, Repr

/-- Source: Portaria 72/2014 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Minimum acquired alcohol, tenths of % vol. -/
def acquiredMinAlgarve : WineAlgarve → Nat
  | .tinto => 115
  | .brancoRosado => 110
  | .licoroso => 155
  | .espumante => 100

/-- Source: Portaria 72/2014 [decreto] art. 10 n.º 1-4 (vigor 1900-01-01). Approval: acquired minimum plus the other
analytical and organoleptic requirements (input). -/
def approvedAlgarve (w : WineAlgarve) (acquired : Nat) (othersOk : Bool) : Bool :=
  othersOk && decide (acquiredMinAlgarve w ≤ acquired)

/-- Source: Portaria 72/2014 [decreto] art. 9 n.º 1 e 2 (vigor 1900-01-01). A sparkling IG wine needs a base wine fit
for IG «Algarve» (natural ≥ 10 %). -/
def espumanteBaseOk (baseNatural : Nat) (baseIgFit : Bool) : Bool :=
  baseIgFit && decide (naturalMinAlgarve .baseEspumante ≤ baseNatural)

theorem acquired_ge_natural_algarve (m : MustAlgarve) (w : WineAlgarve) :
    naturalMinAlgarve m ≤ acquiredMinAlgarve w := by
  cases w <;> simp [naturalMinAlgarve, acquiredMinAlgarve]

/-! ## Portaria 219/2016 art. 4 -/

/-- Which edificability values apply. -/
inductive Values | art3_2016 | portaria202_70 | none
  deriving DecidableEq, Repr

/-- Source: Portaria 219/2016 [decreto] art. 4 n.º 1 e 2 (vigor 2019-01-16). A plan approved before entry into force and
referring to the Portaria 202/70 values never takes the art. 3 values; if not altered or revised it keeps the old
values until 13 July 2020. Other plans: art. 3 values. -/
def valuesFor (preexistingRef202 alteredOrRevised : Bool) (d : Date) : Values :=
  if preexistingRef202 then
    if !alteredOrRevised && d ≤ (⟨2020, 7, 13⟩ : Date) then .portaria202_70 else .none
  else .art3_2016

theorem no_values_after_2020 (d : Date) (h : (⟨2020, 7, 13⟩ : Date) < d) :
    valuesFor true false d = .none := by
  simp only [valuesFor]
  have : ¬ d ≤ (⟨2020, 7, 13⟩ : Date) := by
    have h1 : (⟨2020, 7, 13⟩ : Date).key < d.key := h
    intro h'
    have h2 : d.key ≤ (⟨2020, 7, 13⟩ : Date).key := h'
    omega
  simp [this]

/-! ## Portaria 172/2016 art. 2 -/

/-- Source: Portaria 172/2016 [corpo] art. 2 (vigor 1900-01-01). Support rate of the insurance premium (new art. 9
n.º 1 of Portaria 18/2015): 60 % for collective contracts, individual contracts of prior-year adherents and young
farmers in first installation; 57 % for other individual contracts. -/
def premiumRate (collective adheredLastYear youngFirstInstall : Bool) : Rate :=
  if collective || adheredLastYear || youngFirstInstall then 60000 else 57000

/-- Source: Portaria 172/2016 [corpo] art. 2 (vigor 1900-01-01). Support on premium `p` (10⁻⁵ cent). -/
def premiumSupport (collective adheredLastYear youngFirstInstall : Bool) (p : Cents) : Int :=
  scaled p (premiumRate collective adheredLastYear youngFirstInstall)

/-! ## Portaria 343-A/2017 -/

/-- Source: Portaria 343-A/2017 [corpo] art. 4 n.º 1 a) (vigor 2018-02-04). Ceiling of the art. 71 n.º 1 guarantee
(bank financing for the first Price instalment), cents. -/
def capN1 : Cents := 14511600000

/-- Source: Portaria 343-A/2017 [corpo] art. 4 n.º 1 b) (vigor 2018-02-04). Ceiling of the art. 71 n.º 2 guarantee
(second and third Price instalments), cents. -/
def capN2 : Cents := 15589750000

/-- Source: Portaria 343-A/2017 [corpo] art. 4 n.º 1 (vigor 2018-02-04). Global amount, cents. -/
def globalCap : Cents := 30101350000

theorem caps_add_up : capN1 + capN2 = globalCap := by decide

/-- Source: Portaria 343-A/2017 [corpo] art. 7 n.º 2 (vigor 2018-02-04). The authorization decision is due within 10
business days of receiving the complete process. -/
def decisionInTime (holiday : Date → Bool) (received decision : Date) : Bool :=
  decide (received ≤ decision) && decide (businessDaysAfter holiday received decision ≤ 10)

/-- Source: Portaria 343-A/2017 [corpo] art. 7 n.º 3, 4 e 6 (vigor 2018-02-04). The n.º 2 guarantee may be granted
when authorized (with the CMVM proof of the fund's constitution), by despacho, at most 365 days after the start
of the subscription offer and up to the art. 4 n.º 1 b) amount. -/
def n2GuaranteeOk (cmvmProof authorized : Bool) (offerStart grant : Date) (amount : Cents) : Bool :=
  cmvmProof && authorized && decide (offerStart ≤ grant) &&
  decide (grant.toDays ≤ offerStart.toDays + 365) && decide (amount ≤ capN2)

/-- Source: Portaria 343-A/2017 [corpo] art. 7 n.º 3, 4 e 5 (vigor 2018-02-04). The n.º 1 guarantee (contract) may be
granted when authorized with the CMVM proof, up to the art. 4 n.º 1 a) amount. -/
def n1GuaranteeOk (cmvmProof authorized requirementsMet : Bool) (amount : Cents) : Bool :=
  cmvmProof && authorized && requirementsMet && decide (amount ≤ capN1)

end Law.Acts.Varios.P2056
