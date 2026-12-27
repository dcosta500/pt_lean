import Law.Common
import Law.Prazos.Suspensos

/-!
# DL 10/2023 (execução do Orçamento do Estado para 2023), batch 027

## Articles formalized
* [decreto] 98: MS institutions' monthly accounts by day 10 of the following month (n.º 2), ACSS → DGO by day 15
  (n.º 4), retention of 10 % of the monthly transfer or contrato-programa advance on breach (n.º 5), by ACSS for SEE
  entities and by DGO for SPA institutions, restitution in the month after compliance, 90 % if reiterated (n.º 6).
* [decreto] 99: regional reporting deadlines (monthly execution by day 15 of the following month, reclassified
  entities by the end of the month following the quarter, equilibrium/debt data by 15 February of the following year).
* [decreto] 101: FSM semester expenditure by end of July / end of January of the following year (n.º 1 d)), monthly
  arrears data by day 10 (n.º 3), intermunicipal loans quarterly within 10 days (n.º 4).
* [decreto] 102: social-security deadlines (day 7 to IGFSS; days 18, end of month after the quarter, 31 January /
  31 July).
* [decreto] 105: 60 days after entry into force (budget lines) and 28 February of the following year (execution).
  Entry into force: art. 160 (day after publication; publication 2023-02-08 per the DB header).
* [decreto] 106: onerosity (n.º 1) and its n.º 5 exceptions, bonification up to 90 % under cumulative conditions
  (n.º 2), extra bonification by the works value (n.º 3), contrapartida for occupied space and the n.º 6 exempt
  categories, n.º 9 dispensation of homologation.
* [decreto] 107: short-term use: prior payment (n.º 1), the 1 000 € per semester threshold (n.º 2), only for uses of
  more than 50 % of the useful area (n.º 3).
* [decreto] 108: 15 February 2024 and 15 March 2024 deadlines.
* [decreto] 110: onerosity for Armed Forces operational properties, 2023 charge capped at 180 000 000 €.
* [decreto] 114: market consultation and its dispensation cases, proposal period of at least 10 days, contents of the
  request.
* [decreto] 115: extra dispensations for leases (provisional / emergency housing, at most 6 months, no renewal), and
  the cumulative conditions for dispensing the DGTF valuation (b) 15 m² per worker for offices, c) area caps by use).
* [decreto] 117: AMA prior favourable opinion within 20 days, prior communication to DGTF, nullity otherwise.
* [decreto] 126: promotions need sectoral dispatch then AP + finance authorisation (central administration), mobility
  supplement under four cumulative requirements (n.º 4-5), gestionária changes capped at 5 % of workers and one
  position, performance bonus up to one monthly base pay (n.º 6), no replacement after upward mobility (n.º 8).
* [decreto] 128: exceptional recruitment authorisation under five cumulative requirements, one-year re-authorisation
  (n.º 4), researchers' exemption (n.º 5), nullity (n.º 6), Camões and IEFP (n.º 7-8), local subsector excluded (n.º 9).
* [decreto] 131: autonomous hiring only if expressly authorised in the approved plan (n.º 1), requirements a)-f)
  (n.º 3), exceptional finance authorisation (n.º 4), SNS EPE global authorisation (n.º 7), short contracts up to six
  months plus one six-month extension under a), b), c), e), f) (n.º 8), nullity (n.º 10).
* [decreto] 132: SEE replacement hiring: pay at career base or annualised cost not above the replaced worker's,
  no increase in headcount or staff costs, art. 131 n.º 3 requirements, communication within 10 working days.

## Modelling choices and readings
* Money in cents; percentages kept exact by scaling (10 % retention in tenths of a cent, 90 % restitution in
  hundredths, 90 % bonification in units of 10⁻⁵ cent). The text never says how to round.
* Judgment facts ("relevante interesse público", "particular relevância social", authorisations, opinions) are
  `Bool` inputs. Values outside the text (the art. 115 n.º 3 a) unit-value table, which the DB omits, the legal
  bonus amount, working-day counts) are parameters.
* The fixed dates and periods for an act in arts. 98, 99, 101, 102, 105 and 108 pass from a Sunday
  or holiday to the next working day (`passaFim`; DL 47344/1966 [anexo] arts. 279 e) and 296), the
  end of a month included; a Saturday does not move them. The other reading, that the named day is
  the last one even then, is not followed. Municipal holidays are not in the calendar. The other
  periods are not moved.
* 98 n.º 4: "até ao dia 15 do mês a que se refere o mesmo número" is read as the month in which the n.º 2 deadline
  falls (the month after the reported month). The other reading (the reported month itself) would
  name for ACSS a day before the institutions' one (`art98_reported_month_named_day_too_early`), so
  it is rejected.
* 107 n.º 1: "previamente ao início" is modelled at day granularity (payment date ≤ start date).
* 126 n.º 6 a): "limite de 5 % do total de trabalhadores" read as `changes * 100 ≤ workers * 5` (no rounding up).
* 128 n.º 4: "prazo de um ano" counted on calendar dates (same day and month of the following year).

## Notes (not findings)
* 98 n.º 4 reading above: a drafting looseness, resolved by the only workable reading.
* 106 n.º 2 + n.º 3: a 90 % bonification plus a works bonification of at least 10 % of the value takes the money
  consideration to zero (`art106_consideration_can_reach_zero`); the works are themselves the beneficiary's
  obligation, so the use is still not gratuitous. Not a finding.
* 107 n.º 3: at exactly 50 % of the area neither clause literally speaks ("mais de 50 %" / "área inferior"); the word
  "exclusivamente" settles it: the conditions do not apply (`art107_exactly_half_not_subject`).
* 117: no consequence is set for AMA silence after the 20 days; read literally the act stays blocked
  (`art117_silence_blocks`). Whether general administrative law fills the gap is not decided here.
* 126 n.º 6 a): a service with fewer than 20 workers can never make a gestionária change under this reading
  (`art126_small_service_no_changes`).
* 131 n.º 8: the extension drops requirement d) of n.º 3 and allows at most 12 months in total
  (`art131_short_hire_max_12_months`).
* 108's dates (2024) sit in the 2023 execution decree; they are formalized as written.

## Findings
None.

## Left out
* Pure information duties without a deadline or condition (98 n.º 1, 3, 7; 99 n.º 1 a), c), n.º 2; 101 n.º 1 a)-c),
  n.º 2, 5, 6; 102 n.º 2 a); 106 n.º 7, 8, 10; 108 n.º 3-4; 114 n.º 4, 7; 115 n.º 4; 117 n.º 3; 126 n.º 2, 3, 9;
  128 n.º 3; 131 n.º 2, 5, 6, 9, 11; 132 n.º 5).
-/

namespace Law.Acts.DL_10_2023.P027
open Law

/-! ## Calendar helpers -/

/-- Month following `(y, m)`. -/
def nextMonth (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- Day `d` of the month following `(y, m)`. -/
def dayOfNextMonth (y m d : Nat) : Date := ⟨(nextMonth y m).1, (nextMonth y m).2, d⟩

/-- Last day of month `(y, m)`. -/
def endOfMonth (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Last month of quarter `q` (1-4). -/
def quarterLastMonth (q : Nat) : Nat := 3 * q

/-- End of the month following quarter `q` of year `y`. -/
def endOfMonthAfterQuarter (y q : Nat) : Date :=
  endOfMonth (nextMonth y (quarterLastMonth q)).1 (nextMonth y (quarterLastMonth q)).2

/-! ## Art. 98 -/

/-- The day art. 98 n.º 2 names for the accounts of month `(y, m)`: day 10 of the
following month. -/
def art98MonthlyAccountsNamedDay (y m : Nat) : Date := dayOfNextMonth y m 10

/-- The day art. 98 n.º 4 names for ACSS: day 15 of the month of the n.º 2 deadline. -/
def art98AcssToDgoNamedDay (y m : Nat) : Date := dayOfNextMonth y m 15

/-- Source: DL 10/2023 [decreto] art. 98 n.º 2 (vigor 1900-01-01). Monthly accounts of MS institutions for month
`(y, m)`: due at ACSS by day 10 of the following month. -/
def art98MonthlyAccountsDeadline (y m : Nat) : Date :=
  Law.Prazos.passaFim (art98MonthlyAccountsNamedDay y m)

/-- Source: DL 10/2023 [decreto] art. 98 n.º 4 (vigor 1900-01-01). ACSS → DGO on SNS financial execution for month
`(y, m)`: by day 15 of the month of the n.º 2 deadline (reading: the month after the reported month). -/
def art98AcssToDgoDeadline (y m : Nat) : Date :=
  Law.Prazos.passaFim (art98AcssToDgoNamedDay y m)

/-- The rejected reading: day 15 of the reported month itself. -/
def art98AcssToDgoNamedDayAlt (y m : Nat) : Date := ⟨y, m, 15⟩

/-- Under the rejected reading the day named for ACSS comes before the one named for the
institutions. -/
theorem art98_reported_month_named_day_too_early (y m : Nat) :
    art98AcssToDgoNamedDayAlt y m < art98MonthlyAccountsNamedDay y m := by
  show Date.key _ < Date.key _
  unfold art98AcssToDgoNamedDayAlt art98MonthlyAccountsNamedDay dayOfNextMonth nextMonth Date.key
  by_cases h : m = 12 <;> simp [h] <;> omega

/-- Under the adopted reading the day named for ACSS comes after the one named for the
institutions. -/
theorem art98_acss_named_after_institutions (y m : Nat) :
    art98MonthlyAccountsNamedDay y m < art98AcssToDgoNamedDay y m := by
  show Date.key _ < Date.key _
  unfold art98MonthlyAccountsNamedDay art98AcssToDgoNamedDay Date.key
  simp [dayOfNextMonth]

/-- 10 May and 15 November 2026 are Sundays. -/
example : art98MonthlyAccountsDeadline 2026 4 = ⟨2026, 5, 11⟩ ∧
    art98AcssToDgoDeadline 2026 10 = ⟨2026, 11, 16⟩ := by
  decide +kernel

/-- Sector of an MS institution. -/
inductive MsSector | publicAdministrative | stateEnterprise
  deriving DecidableEq, Repr

/-- Who performs the retention. -/
inductive Retainer | acss | dgo
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 98 n.º 5 a), b) (vigor 1900-01-01). ACSS retains for SEE entities, DGO for
SPA institutions. -/
def art98Retainer : MsSector → Retainer
  | .stateEnterprise => .acss
  | .publicAdministrative => .dgo

/-- Source: DL 10/2023 [decreto] art. 98 n.º 5 (vigor 1900-01-01). Retention, in tenths of a cent: 10 % of the monthly
transfer or contrato-programa advance, when information under n.º 1 or the n.º 3 circulars is wholly or partly
missing, or insufficient or unreliable; otherwise nothing. -/
def art98RetentionDeci (monthlyTransfer : Cents) (missing insufficientOrUnreliable : Bool) : Int :=
  if missing || insufficientOrUnreliable then monthlyTransfer else 0

/-- Source: DL 10/2023 [decreto] art. 98 n.º 5 (vigor 1900-01-01). The retention happens in the month after the month
in which the information should have been provided. -/
def art98RetentionMonth (dueY dueM : Nat) : Nat × Nat := nextMonth dueY dueM

/-- Source: DL 10/2023 [decreto] art. 98 n.º 6 (vigor 1900-01-01). Restitution, in hundredths of a cent, given the
retention in tenths: everything once the information is provided, 90 % if the breach is reiterated, nothing before. -/
def art98RestitutionCenti (retainedDeci : Int) (provided reiterated : Bool) : Int :=
  if !provided then 0 else if reiterated then 9 * retainedDeci else 10 * retainedDeci

/-- Source: DL 10/2023 [decreto] art. 98 n.º 6 (vigor 1900-01-01). Restitution month: the month after the information
is provided. -/
def art98RestitutionMonth (providedY providedM : Nat) : Nat × Nat := nextMonth providedY providedM

/-- A reiterated breach costs for good exactly 1 % of the monthly transfer (in hundredths of a cent the loss equals
the transfer in cents). -/
theorem art98_reiterated_permanent_loss (t : Cents) (b : Bool) :
    10 * art98RetentionDeci t true b - art98RestitutionCenti (art98RetentionDeci t true b) true true = t := by
  simp [art98RetentionDeci, art98RestitutionCenti]; omega

/-! ## Art. 99 -/

/-- Kinds of regional information with a deadline in art. 99 n.º 1. -/
inductive RegionalInfo | monthlyExecution | reclassifiedEntities | equilibriumAndDebt
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 99 n.º 1 b), d), e) (vigor 1900-01-01). Deadline for period `(y, p)`: `p` is the
month for b), the quarter for d), ignored for e) (year `y`): day 15 of the following month; end of the month after
the quarter; 15 February of the following year. -/
def art99Deadline : RegionalInfo → Nat → Nat → Date
  | .monthlyExecution, y, m => Law.Prazos.passaFim (dayOfNextMonth y m 15)
  | .reclassifiedEntities, y, q => Law.Prazos.passaFim (endOfMonthAfterQuarter y q)
  | .equilibriumAndDebt, y, _ => Law.Prazos.passaFim ⟨y + 1, 2, 15⟩

/-! ## Art. 101 -/

/-- Source: DL 10/2023 [decreto] art. 101 n.º 1 d) (vigor 1900-01-01). FSM eligible semester expenditure for semester
`s` (1 or 2) of year `y`: end of July for the first, end of January of the following year for the second. -/
def art101FsmDeadline (y s : Nat) : Date :=
  Law.Prazos.passaFim (if s = 1 then endOfMonth y 7 else endOfMonth (y + 1) 1)

/-- Source: DL 10/2023 [decreto] art. 101 n.º 3 (vigor 1900-01-01). Monthly arrears/commitments data for month
`(y, m)`: by day 10 of the following month. -/
def art101ArrearsDeadline (y m : Nat) : Date := Law.Prazos.passaFim (dayOfNextMonth y m 10)

/-- Source: DL 10/2023 [decreto] art. 101 n.º 4 (vigor 1900-01-01). Intermunicipal loans and debt: within the 10 days
following the end of the quarter. -/
def art101IntermunicipalDeadline (quarterEnd : Date) : Date :=
  Law.Prazos.passaFim (quarterEnd.addDays 10)

/-- Each FSM report comes one month after its semester ends. -/
example : art101FsmDeadline 2023 1 = ⟨2023, 7, 31⟩ ∧ art101FsmDeadline 2023 2 = ⟨2024, 1, 31⟩ := by
  decide +kernel

/-! ## Art. 102 -/

/-- The day art. 102 n.º 1 names for the institutions: the seventh of the following month. -/
def art102InstitutionsNamedDay (y m : Nat) : Date := dayOfNextMonth y m 7

/-- The day art. 102 n.º 2 b) names for IGFSS: the eighteenth of the following month. -/
def art102MonthlyNamedDay (y m : Nat) : Date := dayOfNextMonth y m 18

/-- Source: DL 10/2023 [decreto] art. 102 n.º 1 (vigor 1900-01-01). Institutions → IGFSS: by the seventh day of the
month after the reported month. -/
def art102InstitutionsDeadline (y m : Nat) : Date :=
  Law.Prazos.passaFim (art102InstitutionsNamedDay y m)

/-- Source: DL 10/2023 [decreto] art. 102 n.º 2 b) (vigor 1900-01-01). IGFSS monthly registration: day 18 of the
following month. -/
def art102MonthlyRegistration (y m : Nat) : Date :=
  Law.Prazos.passaFim (art102MonthlyNamedDay y m)

/-- Source: DL 10/2023 [decreto] art. 102 n.º 2 c), d) (vigor 1900-01-01). Quarterly execution: end of day 18 of the
month after the quarter. -/
def art102QuarterlyRegistration (y q : Nat) : Date :=
  Law.Prazos.passaFim (dayOfNextMonth y (quarterLastMonth q) 18)

/-- Source: DL 10/2023 [decreto] art. 102 n.º 2 e), g) (vigor 1900-01-01). Annual forecast and EU 1222/2004 debt data:
end of the month after the quarter. -/
def art102EndOfMonthAfterQuarter (y q : Nat) : Date :=
  Law.Prazos.passaFim (endOfMonthAfterQuarter y q)

/-- Source: DL 10/2023 [decreto] art. 102 n.º 2 f) (vigor 1900-01-01). EU 479/2009 debt data: 31 January and 31 July
of year `y`. -/
def art102DebtDataDeadlines (y : Nat) : List Date :=
  [Law.Prazos.passaFim ⟨y, 1, 31⟩, Law.Prazos.passaFim ⟨y, 7, 31⟩]

/-- The quarterly registration coincides with the monthly one for the quarter's last month, and the
day named for the institutions is 11 days before the one named for IGFSS. -/
theorem art102_quarterly_equals_monthly_named_gap (y q : Nat) :
    art102QuarterlyRegistration y q = art102MonthlyRegistration y (quarterLastMonth q) ∧
    (art102InstitutionsNamedDay y (quarterLastMonth q)).d + 11 =
      (art102MonthlyNamedDay y (quarterLastMonth q)).d :=
  ⟨rfl, rfl⟩

/-- 7 June 2026 is a Sunday. -/
example : art102InstitutionsDeadline 2026 5 = ⟨2026, 6, 8⟩ := by decide +kernel

/-! ## Art. 105 -/

/-- Source: DL 10/2023 [decreto] art. 160 (vigor 1900-01-01). Entry into force: the day after publication
(2023-02-08, DR n.º 28/2023, Série I, per the DB header). -/
def entryIntoForce : Date := Date.addDays ⟨2023, 2, 8⟩ 1

/-- Source: DL 10/2023 [decreto] art. 105 a) (vigor 1900-01-01). Lei 112/2009 art. 80.º-A information on budget lines:
within 60 days after the entry into force. -/
def art105BudgetLinesDeadline : Date := Law.Prazos.passaFim (entryIntoForce.addDays 60)

/-- Source: DL 10/2023 [decreto] art. 105 b) (vigor 1900-01-01). Execution and the estimate of victims' exemptions for
budget year `y`: by 28 February of the following year. -/
def art105ExecutionDeadline (y : Nat) : Date := Law.Prazos.passaFim ⟨y + 1, 2, 28⟩

example : art105BudgetLinesDeadline = ⟨2023, 4, 10⟩ := by decide +kernel

/-! ## Art. 106 -/

/-- Kinds of disposal in art. 106 n.º 1. -/
inductive Disposal | alienation | encumbrance | lease | useCession
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 106 n.º 1, 5 (vigor 1900-01-01). The operation must be onerous, referenced to the
DGTF valuation, unless one of the n.º 5 a)-k) exceptions applies (one `Bool`). -/
def art106MustBeOnerous (exceptionN5 : Bool) : Bool := !exceptionN5

/-- Source: DL 10/2023 [decreto] art. 106 n.º 2 (vigor 1900-01-01). Bonification allowed only for lease or use cession,
by finance dispatch on sectoral proposal, if the beneficiary has public-utility status, is not mercantile and the use
has particular social relevance; at most 90 % (milli-percent). Extended by n.º 4 to IGFSS-valued properties. -/
def art106BonusAllowed (d : Disposal) (dispatch publicUtility mercantile socialRelevance : Bool) (rate : Rate) : Bool :=
  (d == .lease || d == .useCession) && dispatch && publicUtility && !mercantile && socialRelevance &&
    decide (0 ≤ rate) && decide (rate ≤ 90000)

/-- Source: DL 10/2023 [decreto] art. 106 n.º 2, 3 (vigor 1900-01-01). Money consideration in units of 10⁻⁵ cent:
valuation less the n.º 2 bonification less the works the beneficiary must carry out (n.º 3), never negative. -/
def art106Consideration (valuation : Cents) (rate : Rate) (works : Cents) : Int :=
  max 0 (valuation * 100000 - valuation * rate - works * 100000)

/-- With the maximum bonification, works worth 10 % of the valuation take the money consideration to zero. -/
theorem art106_consideration_can_reach_zero (v w : Cents) (hw : v ≤ 10 * w) :
    art106Consideration v 90000 w = 0 := by
  unfold art106Consideration Cents Rate at *; omega

/-- Without bonification the consideration is the full valuation. -/
theorem art106_no_bonus_full_value (v : Cents) (hv : 0 ≤ v) :
    art106Consideration v 0 0 = v * 100000 := by
  unfold art106Consideration Cents Rate at *; omega

/-- Uses of State buildings in art. 106 n.º 6. -/
inductive OccupiedUse
  | headOfStateParliamentPm | presidency | parliament | courts | securityForcesOperational | hospitalsHealthCentres
  | schoolsTraining | prisons | culturalHeritage | diplomaticAbroad | formerPresidentsOffice | other
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 106 n.º 6 (vigor 1900-01-01). Space occupied by public services in State
buildings is subject to a contrapartida, except the a)-k) special-function buildings. -/
def art106SpaceContrapartidaDue : OccupiedUse → Bool
  | .other => true
  | _ => false

/-- Source: DL 10/2023 [decreto] art. 106 n.º 9 (vigor 1900-01-01). Valuations exempt from DGTF homologation: three
expert valuations of OE art. 5 n.º 9, and State → IAPMEI transfers for Sines projects. -/
def art106HomologationDispensed (threeExperts sinesIapmei : Bool) : Bool := threeExperts || sinesIapmei

/-! ## Art. 107 -/

/-- Source: DL 10/2023 [decreto] art. 107 n.º 3 (vigor 1900-01-01). The n.º 1-2 conditions apply only to short-term use
by a third party involving more than 50 % of the useful area. -/
def art107Subject (usedArea totalArea : Nat) : Bool := decide (totalArea < 2 * usedArea)

/-- Source: DL 10/2023 [decreto] art. 107 n.º 1 (vigor 1900-01-01). Payment before the start of use (day granularity),
backed by an accounting document; only required when subject to n.º 3. -/
def art107PaymentOk (usedArea totalArea : Nat) (payment start : Date) (document : Bool) : Bool :=
  !art107Subject usedArea totalArea || (decide (payment ≤ start) && document)

/-- Source: DL 10/2023 [decreto] art. 107 n.º 2, 3 (vigor 1900-01-01). OE art. 5 n.º 7 and 11 apply only if the use is
subject (n.º 3) and the semester total of the contrapartidas exceeds 1 000 €. -/
def art107AllocationRulesApply (usedArea totalArea : Nat) (semesterTotal : Cents) : Bool :=
  art107Subject usedArea totalArea && decide (100000 < semesterTotal)

/-- At exactly half of the area neither condition applies. -/
theorem art107_exactly_half_not_subject (a : Nat) (p s : Date) (t : Cents) :
    art107PaymentOk a (2 * a) p s false = true ∧ art107AllocationRulesApply a (2 * a) t = false := by
  simp [art107PaymentOk, art107AllocationRulesApply, art107Subject]

/-! ## Art. 108 -/

/-- Source: DL 10/2023 [decreto] art. 108 n.º 1 (vigor 1900-01-01). Services → DGTF information on real-estate
operations: by 15 February 2024. -/
def art108ServicesDeadline : Date := Law.Prazos.passaFim ⟨2024, 2, 15⟩

/-- Source: DL 10/2023 [decreto] art. 108 n.º 2 (vigor 1900-01-01). DGTF gives DGO access: by 15 March 2024. -/
def art108DgtfDeadline : Date := Law.Prazos.passaFim ⟨2024, 3, 15⟩

/-! ## Art. 110 -/

/-- Source: DL 10/2023 [decreto] art. 110 n.º 1, 2 (vigor 1900-01-01). The onerosity charge on Armed Forces
operational properties is admissible; for 2023 it may not exceed 180 000 000 €. -/
def art110ChargeAdmissible (year : Nat) (charge : Cents) : Bool :=
  year != 2023 || decide (charge ≤ 18000000000)

/-! ## Art. 114 -/

/-- Owner of the property to acquire. -/
inductive Owner | state | publicInstitute | autonomousRegion | localAuthority | stateEnterprise | stateEnterpriseFund
  | other
  deriving DecidableEq, Repr

/-- Acquiring entity. -/
inductive Acquirer | stateService | publicInstitute
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 114 n.º 3 (vigor 1900-01-01). Market consultation may be dispensed if a procedure
in the last 12 months drew no proposals, or a) State-owned and acquirer an institute, b) institute-owned (any
acquirer), c) owned by a region, local authority, SEE company or its fund, d) occupied by or contiguous to the
acquirer, e) unique technical features. -/
def art114ConsultationDispensable (noProposalsLast12m : Bool) (o : Owner) (a : Acquirer)
    (occupiedOrContiguous uniqueFeatures : Bool) : Bool :=
  noProposalsLast12m ||
  (o == .state && a == .publicInstitute) ||
  o == .publicInstitute ||
  (o == .autonomousRegion || o == .localAuthority || o == .stateEnterprise || o == .stateEnterpriseFund) ||
  occupiedOrContiguous || uniqueFeatures

/-- Source: DL 10/2023 [decreto] art. 114 n.º 2 (vigor 1900-01-01). The announcement's proposal period must be at least
10 days. -/
def art114ProposalPeriodOk (days : Nat) : Bool := decide (10 ≤ days)

/-- Source: DL 10/2023 [decreto] art. 114 n.º 5 (vigor 1900-01-01). The request is complete with the cost-benefit
analysis, the budget-cover declaration and, when applicable, the multiannual commitment record. -/
def art114RequestComplete (costBenefit budgetCover multiannualApplicable multiannualRecord : Bool) : Bool :=
  costBenefit && budgetCover && (!multiannualApplicable || multiannualRecord)

/-! ## Art. 115 -/

/-- Source: DL 10/2023 [decreto] art. 115 n.º 2 (vigor 1900-01-01). Lease consultation dispensable in the art. 114
n.º 3 cases, or for provisional installation / emergency or transition housing with a term of at most six months and
no renewal. -/
def art115ConsultationDispensable (art114Case provisionalOrEmergency : Bool) (termMonths : Nat) (renewable : Bool) :
    Bool :=
  art114Case || (provisionalOrEmergency && decide (termMonths ≤ 6) && !renewable)

/-- Use of the leased property (n.º 3 c)). -/
inductive LeaseUse | housing | offices | storage
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 115 n.º 3 c) (vigor 1900-01-01). Area caps (m² of private gross area). -/
def art115AreaCap : LeaseUse → Nat
  | .housing => 200
  | .offices => 500
  | .storage => 1000

/-- Source: DL 10/2023 [decreto] art. 115 n.º 3 (vigor 1900-01-01). DGTF valuation dispensed iff, cumulatively, a) the
unit value is within the location table (missing in the DB: a `Bool` input), b) offices have at most 15 m² per worker,
c) the area is within the cap. -/
def art115ValuationDispensed (withinUnitTable : Bool) (u : LeaseUse) (area workers : Nat) : Bool :=
  withinUnitTable && (u != .offices || decide (area ≤ 15 * workers)) && decide (area ≤ art115AreaCap u)

/-- An office lease of the full 500 m² needs at least 34 workers to dispense the valuation. -/
theorem art115_office_needs_workers (w : Nat) :
    art115ValuationDispensed true .offices 500 w = true ↔ 34 ≤ w := by
  simp [art115ValuationDispensed, art115AreaCap]; omega

/-! ## Art. 117 -/

/-- Source: DL 10/2023 [decreto] art. 117 n.º 1 (vigor 1900-01-01). AMA must issue its opinion within 20 days of the
request. -/
def art117OpinionDue (request : Date) : Date := request.addDays 20

/-- Source: DL 10/2023 [decreto] art. 117 n.º 1, 2, 4 (vigor 1900-01-01). Concluding, renewing or terminating a lease
for a public service counter is valid only with prior communication to DGTF and a prior favourable AMA opinion;
otherwise null. -/
def art117ActValid (communicatedToDgtf favourableOpinion : Bool) : Bool := communicatedToDgtf && favourableOpinion

/-- AMA's silence, however long, never validates the act. -/
theorem art117_silence_blocks (c : Bool) : art117ActValid c false = false := by
  simp [art117ActValid]

/-! ## Art. 126 -/

/-- Administration level of the service. -/
inductive AdminLevel | central | regional | local
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 126 n.º 1, 2 (vigor 1900-01-01). A promotion (incl. n.º 2 category changes) is
authorised in the central administration by prior favourable sectoral dispatch then AP + finance authorisation; in
regional/local administration by the dispatch of the regional member / executive body president. Mandatory
repositioning, progressions and level changes are outside. -/
def art126PromotionAuthorised (lvl : AdminLevel) (mandatoryChange sectoralDispatch apFinanceAuth ownDispatch : Bool) :
    Bool :=
  mandatoryChange ||
  match lvl with
  | .central => sectoralDispatch && apFinanceAuth
  | _ => ownDispatch

/-- Source: DL 10/2023 [decreto] art. 126 n.º 4, 5 (vigor 1900-01-01). Mobility (or its consolidation) supplement:
public interest, dispatch, and cumulatively a) budget cover in the initial staff appropriation, b) urgent need,
c) external recruitment impossible, d) clear decline in staff. -/
def art126MobilitySupplement (publicInterest dispatch budget urgent noExternal staffDecline : Bool) : Bool :=
  publicInterest && dispatch && budget && urgent && noExternal && staffDecline

/-- Source: DL 10/2023 [decreto] art. 126 n.º 6 a), 7 (vigor 1900-01-01). Gestionária repositioning: legal
requirements and budget, at most 5 % of the workers and at most one position each. -/
def art126GestionariaOk (requirements budget : Bool) (changes workers maxJump : Nat) : Bool :=
  requirements && budget && decide (changes * 100 ≤ workers * 5) && decide (maxJump ≤ 1)

/-- Source: DL 10/2023 [decreto] art. 126 n.º 6 b) (vigor 1900-01-01). Performance bonus: within the legal amount and
at most one monthly base pay (DL 56/2019 and IRCT reserved). -/
def art126BonusOk (requirements budget : Bool) (bonus legalAmount monthlyBase : Cents) : Bool :=
  requirements && budget && decide (bonus ≤ legalAmount) && decide (bonus ≤ monthlyBase)

/-- Source: DL 10/2023 [decreto] art. 126 n.º 8 (vigor 1900-01-01). After inter-career/category mobility to a higher
complexity grade the worker may not be replaced at origin, unless the mobility happened without the origin service's
agreement. -/
def art126ReplacementAllowed (upwardMobility originAgreed : Bool) : Bool := !upwardMobility || !originAgreed

theorem art126_small_service_no_changes (w c : Nat) (hw : w < 20) (hc : 0 < c) (r b : Bool) (j : Nat) :
    art126GestionariaOk r b c w j = false := by
  have : ¬ (c * 100 ≤ w * 5) := by omega
  simp [art126GestionariaOk, this]

/-! ## Art. 128 -/

/-- Source: DL 10/2023 [decreto] art. 128 n.º 1, 2, 9 (vigor 1900-01-01). AP + finance may authorise external
recruitment only in exceptional, reasoned situations and if a) relevant public interest, b) posts cannot be filled
by existing public employees, c) budget cover, d) Lei 104/2019 information duties met, e) favourable sectoral
opinion. Not applicable to the local subsector. -/
def art128Authorisable (localSubsector exceptional a b c d e : Bool) : Bool :=
  !localSubsector && exceptional && a && b && c && d && e

/-- Source: DL 10/2023 [decreto] art. 128 n.º 4 (vigor 1900-01-01). One year after the authorisation without a
homologated final list, a new authorisation is needed to continue. -/
def art128NeedsReauthorisation (authorisation today : Date) (listHomologated : Bool) : Bool :=
  !listHomologated && decide ((⟨authorisation.y + 1, authorisation.m, authorisation.d⟩ : Date) ≤ today)

/-- Source: DL 10/2023 [decreto] art. 128 n.º 5 (vigor 1900-01-01). Research institutions may hire researchers on fixed
terms without AP/finance opinion if needed for programmes and paid exclusively from FCT transfers, own project
revenue or European/international funds. -/
def art128ResearcherExempt (fixedTerm needed : Bool) (fct ownProject euIntl other : Cents) : Bool :=
  fixedTerm && needed && decide (other = 0) && decide (0 < fct + ownProject + euIntl)

/-- Source: DL 10/2023 [decreto] art. 128 n.º 7, 8 (vigor 1900-01-01). Camões (cooperation projects) and IEFP
(trainers) may open fixed-term competitions for candidates without an indefinite public bond, without AP/finance
opinion, if necessary, within the project/offer term, and n.º 1 a)-e) are met. -/
def art128CamoesIefpOk (fixedTerm noIndefiniteBond needed withinTerm a b c d e : Bool) : Bool :=
  fixedTerm && noIndefiniteBond && needed && withinTerm && a && b && c && d && e

/-- Source: DL 10/2023 [decreto] art. 128 n.º 6 (vigor 1900-01-01). Hirings after a competition in breach of the
article are null. -/
def art128HiringValid (competitionCompliant : Bool) : Bool := competitionCompliant

/-- Mixed funding with any other source loses the researchers' exemption. -/
theorem art128_mixed_funding_not_exempt (f p e o : Cents) (ho : o ≠ 0) :
    art128ResearcherExempt true true f p e o = false := by
  simp [art128ResearcherExempt, ho]

/-! ## Art. 131 -/

/-- Source: DL 10/2023 [decreto] art. 131 n.º 3 (vigor 1900-01-01). Requirements at the moment of recruitment:
a) costs in the annual and multiannual budget, b) staff appropriation, c) indispensable, d) no worker in
valorização/mobility available (not required for SEE companies), e) Lei 104/2019 duties, f) other legal requirements. -/
def art131Requirements (stateEnterprise a b c d e f : Bool) : Bool :=
  a && b && c && (stateEnterprise || d) && e && f

/-- Source: DL 10/2023 [decreto] art. 131 n.º 1, 3, 4, 7, 10 (vigor 1900-01-01). Valid hiring: within autonomy if
expressly authorised in the approved plan and n.º 3 met; or by exceptional finance authorisation after sectoral
dispatch, n.º 3 met, plan approved or duly submitted with favourable audit-body opinion; or, for SNS EPE, a global
finance + health authorisation with the costs in the approved budget. Otherwise null. -/
def art131HiringValid (reqs planAuthorises exceptional sectoralDispatch planOk sns snsGlobal snsBudgeted : Bool) :
    Bool :=
  (planAuthorises && reqs) || (exceptional && sectoralDispatch && reqs && planOk) ||
    (sns && snsGlobal && snsBudgeted)

/-- Source: DL 10/2023 [decreto] art. 131 n.º 8 (vigor 1900-01-01). Hirings of up to six months (renewals included)
under DL 105/2021 are authorised by the board, without n.º 4; an exceptional extension by six more months requires
n.º 3 a), b), c), e), f). -/
def art131ShortHireOk (totalMonths : Nat) (exceptionalExtension a b c e f : Bool) : Bool :=
  decide (totalMonths ≤ 6) || (exceptionalExtension && a && b && c && e && f && decide (totalMonths ≤ 12))

theorem art131_short_hire_max_12_months (n : Nat) (x a b c e f : Bool) (h : art131ShortHireOk n x a b c e f = true) :
    n ≤ 12 := by
  simp [art131ShortHireOk] at h; omega

/-- The extension does not require n.º 3 d). -/
theorem art131_extension_drops_d :
    art131ShortHireOk 12 true true true true true true = true ∧
    art131Requirements false true true true false true true = false := by decide

/-! ## Art. 132 -/

/-- Source: DL 10/2023 [decreto] art. 132 n.º 1-3 (vigor 1900-01-01). SEE replacement hiring without term: same
function, departure not imputable to the employer, permanent needs; pay at the career base (or the lowest base paid
for the category) or annualised cost not above the replaced worker's; no increase in headcount or in staff costs on
the previous year; art. 131 n.º 3 requirements met. -/
def art132ReplacementOk (sameFunction notImputable permanent : Bool) (pay careerBase newCost oldCost : Cents)
    (headcount prevHeadcount : Nat) (staffCosts prevStaffCosts : Cents) (art131Reqs : Bool) : Bool :=
  sameFunction && notImputable && permanent && (decide (pay = careerBase) || decide (newCost ≤ oldCost)) &&
    decide (headcount ≤ prevHeadcount) && decide (staffCosts ≤ prevStaffCosts) && art131Reqs

/-- Source: DL 10/2023 [decreto] art. 132 n.º 4 (vigor 1900-01-01). Communication to DGTF via SIRIEF within 10 working
days of the contract taking effect (working days elapsed is an input); breach falls under art. 131 n.º 10. -/
def art132CommunicationTimely (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 10)

/-- Route a) lets the new worker cost more than the one replaced, as long as aggregate staff costs do not rise. -/
theorem art132_base_route_can_cost_more :
    art132ReplacementOk true true true 150000 150000 2000000 1800000 10 10 5000000 5000000 true = true := by decide

end Law.Acts.DL_10_2023.P027
