import Law.Common

/-!
# Portaria 49/2001 (Regulamento de aplicação da acção "serviços agro-rurais especializados", medida AGRIS), part 7

## Articles formalized
Anexo: 2 (definition of "pequenas empresas de âmbito local": 3 < average workers < 20, turnover ≤ 500 000 contos),
6 (access conditions of Chapter II: constituted less than one year ago, activity in the DRA of the seat,
accounting, 3-year viability study and action plan with the elements of n.º 2), 8 (50 % non-repayable incentive),
9 (eligible expenses: constitution and equipment, guarantees up to 2 %, € 37 500 ceiling, only after the
application except constitution expenses), 14 (contract within 30 days of the communication of approval),
16 (start within six months of the contract, end within the contract term, exceptional extension),
17 (first instalment only after 25 % of the eligible investment), 22 (access conditions of Chapter III,
action programme of at most two years), 23 (indirect costs up to 10 % of total eligible cost, subcontracting up to
50 %), 24 (rate 30 %-60 % by domain, +10 pp for cooperatives/associations, € 50 000 / € 100 000 per year and per
application, € 250 000 per beneficiary), 30 (contract within 30 days), 32 (up to six annual instalments, last one
within 60 days of approval of the final report, advances ≤ 25 %), 33 (start within three months or per a new
schedule, 1st-year financial execution ≥ 30 % with reduction, ratification of the progress report).
Triaged: none.

## Modelling choices and readings
* Money is cents (`Cents`), rates milli-percent (`Rate`, 1 % = 1000). Percentages of money are floored to the cent
  when compared with a ceiling (the statute does not say how to round).
* Art. 2 b): the turnover ceiling is kept in contos, as written (no euro conversion is made here). The average
  number of workers is an input in hundredths, since an average need not be an integer.
* Art. 6 n.º 1 a): "há menos de um ano" is evaluated at a reference date that is an input (the text does not say at
  which moment; the application date is the natural one). One year later = same day and month of the next year.
* Deadlines in days (14, 30, 32 n.º 2) are counted as consecutive calendar days from the trigger date; the articles
  do not say how to count, and another counting rule would only change `addDays` there. Deadlines in months (16, 33)
  use `addMonths`, which clamps the day to the end of the target month (a modelling choice).
* Art. 9: n.º 4 excludes expenses made before the application, except constitution expenses; the n.º 2 guarantee
  allowance is 2 % of the n.º 1 expenses that are themselves eligible; the € 37 500 ceiling of n.º 3 is applied to
  the sum. Whether an "other" equipment is "necessário" is a `Bool` input.
* Art. 23 n.º 1: "até ao limite de 10% do custo total elegível" admits two readings: the total includes the
  indirect costs themselves (cap = direct/9) or it means the direct eligible cost (cap = direct/10).
  `indirect_readings_differ` gives the exact gap.
* Art. 24: the domain rate comes from the annex table, which the DB does not carry ("ver tabela no documento
  original"); it is an input constrained to [30 %, 60 %] by n.º 1. "Por ano" is read as a year of the action
  programme.
* Art. 33 n.º 4: "reduzido no montante equivalente ao não executado" admits two readings: the shortfall against the
  whole 1st-year approved cost (A) or against the 30 % floor (B). `reduction_cliff_readingA` shows the cliff under A.
* Judgement calls ("adequadas", "devidamente fundamentado", "casos excepcionais e devidamente justificados",
  ministerial ratification) are `Bool` inputs.

## Notes (not findings)
* Art. 24 n.º 2: with the +10 pp uplift the rate reaches 70 %, above the "entre 30% e 60%" of n.º 1
  (`rate24_max_70`); n.º 2 is an explicit uplift on top of the table, so this is a note.
* Art. 24 n.º 4: under the programme-year reading, one application (≤ 2 years, art. 22 n.º 2) can get at most
  € 200 000 (`single_application_below_beneficiary_cap`), so the € 250 000 ceiling only binds across several
  applications. If "por ano" meant calendar years, a 24-month programme straddling three calendar years could reach
  € 300 000 and the n.º 4 ceiling would then bind on one application.
* Art. 32 n.º 1 allows up to six annual instalments although the programme lasts at most two years (art. 22 n.º 2);
  payments may lag execution, so this is not a contradiction.
* Art. 2 b): firms with exactly 3 (or fewer) workers on average are not "pequenas empresas de âmbito local"
  (`three_workers_not_small_local`).
* Arts. 14 and 30 set no consequence for a contract signed late; none is modelled beyond the predicate.

## Findings
None.

## Left out
Art. 2 a) (definition of services linked to the production process, pure judgement), art. 17 n.º 1, 3, 4 and
art. 32 n.º 4 (who pays and through whom), art. 33 n.º 2 (communication of the start date), the annex rate table
(missing in the DB).
-/

namespace Law.Acts.Portaria_49_2001.P007

open Law

/-! ## Date helpers -/

/-- `k` months after `t`, with the day clamped to the last day of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same day and month one year later (the anniversary). -/
def oneYearAfter (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-! ## Art. 2 — small local firms -/

/-- Source: Portaria 49/2001 [anexo] art. 2 b) (vigor 1900-01-01). "Pequenas empresas de âmbito local": in the year
before the application, average workers > 3 and < 20 (input in hundredths) and turnover ≤ 500 000 contos. -/
def isSmallLocalFirm (avgWorkersHundredths : Nat) (turnoverContos : Nat) : Bool :=
  decide (300 < avgWorkersHundredths) && decide (avgWorkersHundredths < 2000) &&
    decide (turnoverContos ≤ 500000)

theorem three_workers_not_small_local (t : Nat) : isSmallLocalFirm 300 t = false := by
  simp [isSmallLocalFirm]

theorem twenty_workers_not_small_local (t : Nat) : isSmallLocalFirm 2000 t = false := by
  simp [isSmallLocalFirm]

/-! ## Art. 6 — access conditions (Chapter II) -/

/-- Elements the action plan must contain (art. 6 n.º 2 a)-f)) and its link to the art. 20 domains. -/
structure ActionPlan6 where
  coversEssentialServicesOfArt20 : Bool
  operationalObjectives : Bool
  targets : Bool
  actionsAndSchedule : Bool
  resourcesAllocated : Bool
  financialResourcesToObtain : Bool
  territorialScope : Bool
  /-- Period covered, in months. -/
  periodMonths : Nat
  /-- "devidamente fundamentado, quantificado e calendarizado" (judgement). -/
  wellFounded : Bool

structure Applicant6 where
  constitutionDate : Date
  /-- Date at which the condition is evaluated (normally the application date). -/
  referenceDate : Date
  activityInDRAOfSeat : Bool
  hasAccounting : Bool
  commitsToKeepRecords : Bool
  hasViabilityStudy : Bool
  plan : ActionPlan6

/-- Source: Portaria 49/2001 [anexo] art. 6 n.º 2 (vigor 1900-01-01). The action plan has the required elements. -/
def planOk6 (p : ActionPlan6) : Bool :=
  p.coversEssentialServicesOfArt20 && p.operationalObjectives && p.targets && p.actionsAndSchedule &&
    p.resourcesAllocated && p.financialResourcesToObtain && p.territorialScope

/-- Source: Portaria 49/2001 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Access conditions: constituted less than one
year ago, activity in the DRA of the seat, accounting and records, viability study and plan for at least 3 years. -/
def eligible6 (a : Applicant6) : Bool :=
  decide (a.referenceDate < oneYearAfter a.constitutionDate) &&
    a.activityInDRAOfSeat && a.hasAccounting && a.commitsToKeepRecords &&
    a.hasViabilityStudy && decide (36 ≤ a.plan.periodMonths) && a.plan.wellFounded && planOk6 a.plan

theorem eligible6_needs_three_years (a : Applicant6) (h : a.plan.periodMonths < 36) : eligible6 a = false := by
  have : ¬ (36 ≤ a.plan.periodMonths) := by omega
  simp [eligible6, this]

/-! ## Arts. 8 and 9 — eligible expenses and aid (Chapter II) -/

inductive Kind9 where
  | constitution
  | equipment
  | guarantee
  | other
  deriving DecidableEq, Repr

structure Expense9 where
  kind : Kind9
  amount : Cents
  /-- Made after the application was submitted. -/
  afterApplication : Bool
  /-- For equipment: necessary to the services to be provided (judgement; office, communications and IT equipment
  are listed expressly and count as `true`). -/
  necessary : Bool := true

/-- Source: Portaria 49/2001 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Base eligible expenses: constitution expenses
(at any time, n.º 4) and necessary equipment made after the application (n.º 4). -/
def base9 (es : List Expense9) : Cents :=
  (es.map fun e =>
    match e.kind with
    | .constitution => e.amount
    | .equipment => if e.necessary && e.afterApplication then e.amount else 0
    | _ => 0).foldr (· + ·) 0

/-- Guarantee expenses made after the application (n.º 4). -/
def guarantees9 (es : List Expense9) : Cents :=
  (es.map fun e => if e.kind = .guarantee && e.afterApplication then e.amount else 0).foldr (· + ·) 0

/-- Source: Portaria 49/2001 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Ceiling of eligible expenses per beneficiary:
€ 37 500. -/
def ceiling9 : Cents := 3750000

/-- Source: Portaria 49/2001 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Guarantee expenses eligible up to 2 % of the
n.º 1 expenses (floored to the cent). -/
def guaranteeEligible9 (base guar : Cents) : Cents := min guar (base * 2 / 100)

/-- Source: Portaria 49/2001 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Total eligible expenses: base + allowed
guarantees, only post-application except constitution expenses, capped at € 37 500 (n.º 3). -/
def eligible9 (es : List Expense9) : Cents :=
  min (base9 es + guaranteeEligible9 (base9 es) (guarantees9 es)) ceiling9

/-- Source: Portaria 49/2001 [anexo] art. 8 (vigor 1900-01-01). Non-repayable incentive of 50 % of eligible
expenses (exact, in 10⁻⁵ cent). -/
def aid8 (es : List Expense9) : Int := scaled (eligible9 es) 50000

theorem eligible9_le_ceiling (es : List Expense9) : eligible9 es ≤ 3750000 := by
  unfold eligible9 ceiling9; exact Int.min_le_right _ _

/-- Chapter II aid never exceeds € 18 750 (half the ceiling). -/
theorem aid8_le (es : List Expense9) : aid8 es ≤ 1875000 * 100000 := by
  have := eligible9_le_ceiling es
  unfold aid8 scaled; unfold Cents at *; omega

/-- Pre-application equipment never counts, whatever its amount. -/
theorem preapplication_equipment_ignored (a : Cents) (n : Bool) (es : List Expense9) :
    base9 (⟨.equipment, a, false, n⟩ :: es) = base9 es := by
  simp [base9]

/-- Pre-application constitution expenses do count. -/
theorem preapplication_constitution_counts (a : Cents) (n : Bool) (es : List Expense9) :
    base9 (⟨.constitution, a, false, n⟩ :: es) = a + base9 es := by
  simp [base9]

/-! ## Arts. 14 and 30 — contract deadline -/

/-- Source: Portaria 49/2001 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Contract IFADAP-beneficiary within 30 days of
the communication of the approval (consecutive days, see header). -/
def contractInTime14 (communication contract : Date) : Bool :=
  decide (communication ≤ contract) && decide (contract ≤ communication.addDays 30)

/-- Source: Portaria 49/2001 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Same 30-day contract deadline for Chapter III. -/
def contractInTime30 (communication contract : Date) : Bool := contractInTime14 communication contract

/-! ## Art. 16 — execution (Chapter II) -/

structure Execution16 where
  contractDate : Date
  /-- Completion deadline stated in the contract. -/
  contractEnd : Date
  startDate : Date
  endDate : Date
  /-- Extension granted by the AGRIS coordinator ("casos excepcionais e devidamente justificados"), as new
  start/end deadlines. -/
  extendedStart : Option Date := none
  extendedEnd : Option Date := none

/-- Source: Portaria 49/2001 [anexo] art. 16 n.º 1 (vigor 2001-09-20). Start within six months of the contract,
completion within the contract term; n.º 2 lets the coordinator extend either deadline. -/
def executionOk16 (e : Execution16) : Bool :=
  let startDl := e.extendedStart.getD (addMonths e.contractDate 6)
  let endDl := e.extendedEnd.getD e.contractEnd
  decide (e.startDate ≤ startDl) && decide (e.endDate ≤ endDl)

/-! ## Art. 17 — first instalment (Chapter II) -/

/-- Source: Portaria 49/2001 [anexo] art. 17 n.º 2 (vigor 1900-01-01). The first instalment is paid only after at least
25 % of the eligible investment has been carried out. -/
def firstInstalmentAllowed17 (realised eligible : Cents) : Bool :=
  decide (scaled eligible 25000 ≤ realised * 100000)

/-! ## Art. 22 — access conditions (Chapter III) -/

structure Applicant22 where
  legallyConstituted : Bool
  adequateCapacities : Bool
  adequateAccountingWithCostCentres : Bool
  servesAllInterested : Bool
  /-- Programme contents a)-f) present. -/
  programmeContentsComplete : Bool
  programmeStart : Date
  programmeEnd : Date

/-- Source: Portaria 49/2001 [anexo] art. 22 n.º 2 (vigor 2004-08-08). Access conditions of n.º 1 and an action
programme lasting at most two years with the contents a)-f). -/
def eligible22 (a : Applicant22) : Bool :=
  a.legallyConstituted && a.adequateCapacities && a.adequateAccountingWithCostCentres && a.servesAllInterested &&
    a.programmeContentsComplete && decide (a.programmeEnd ≤ addMonths a.programmeStart 24)

/-! ## Art. 23 — eligible expenses (Chapter III) -/

/-- Source: Portaria 49/2001 [anexo] art. 23 n.º 1 (vigor 2004-08-08). Eligible indirect costs, reading I: at most
10 % of the total eligible cost including them, i.e. 10·x ≤ direct + x, so x ≤ direct/9. -/
def indirectCapInclusive (direct : Cents) : Cents := direct / 9

/-- Source: Portaria 49/2001 [anexo] art. 23 n.º 1 (vigor 2004-08-08). Eligible indirect costs, reading II: at most
10 % of the direct eligible cost. -/
def indirectCapDirect (direct : Cents) : Cents := direct / 10

theorem indirectCapInclusive_spec (direct x : Cents) :
    (10 * x ≤ direct + x) ↔ x ≤ indirectCapInclusive direct := by
  unfold indirectCapInclusive; unfold Cents at *; omega

/-- The two readings of "10% do custo total elegível" differ: for € 900 of direct costs, € 100 vs € 90. -/
theorem indirect_readings_differ :
    indirectCapInclusive 90000 = 10000 ∧ indirectCapDirect 90000 = 9000 := by decide

/-- Source: Portaria 49/2001 [anexo] art. 23 n.º 3 (vigor 2004-08-08). Subcontracted services eligible only up to 50 %
of the total amount of the application, and no further subcontracting by the other entity. -/
def subcontractingOk23 (subcontracted total : Cents) (subSubcontracted : Bool) : Bool :=
  decide (2 * subcontracted ≤ total) && !subSubcontracted

/-! ## Art. 24 — rate and ceilings (Chapter III) -/

structure Application24 where
  /-- Domain rate from the annex table (not in the DB); n.º 1 bounds it to [30 %, 60 %]. -/
  tableRate : Rate
  coopOrFarmersAssociation : Bool
  partnership : Bool

/-- Source: Portaria 49/2001 [anexo] art. 24 n.º 1 (vigor 2004-08-08). The table rate lies between 30 % and 60 %. -/
def tableRateValid (a : Application24) : Bool := decide (30000 ≤ a.tableRate) && decide (a.tableRate ≤ 60000)

/-- Source: Portaria 49/2001 [anexo] art. 24 n.º 2 (vigor 2004-08-08). Rate uplifted by 10 percentage points for
cooperatives and farmers' associations. -/
def rate24 (a : Application24) : Rate := a.tableRate + if a.coopOrFarmersAssociation then 10000 else 0

/-- Source: Portaria 49/2001 [anexo] art. 24 n.º 3 (vigor 2004-08-08). Ceiling per year and per application:
€ 50 000 individual, € 100 000 partnership. -/
def annualCap24 (a : Application24) : Cents := if a.partnership then 10000000 else 5000000

/-- Source: Portaria 49/2001 [anexo] art. 24 n.º 4 (vigor 2004-08-08). Ceiling per beneficiary: € 250 000. -/
def beneficiaryCap24 : Cents := 25000000

/-- Aid for one programme year: rate on eligible cost (floored to the cent), capped by n.º 3. -/
def yearAid24 (a : Application24) (eligibleYear : Cents) : Cents :=
  min (eligibleYear * rate24 a / 100000) (annualCap24 a)

/-- Aid granted to a beneficiary that already received `previous` under this regime (n.º 4). -/
def aidWithBeneficiaryCap24 (previous aid : Cents) : Cents := max 0 (min aid (beneficiaryCap24 - previous))

theorem rate24_bounds (a : Application24) (h : tableRateValid a = true) :
    30000 ≤ rate24 a ∧ rate24 a ≤ 70000 := by
  simp [tableRateValid] at h
  unfold rate24; split <;> (unfold Rate at *; omega)

/-- With the uplift the rate can reach 70 %, beyond the n.º 1 range. -/
theorem rate24_max_70 : rate24 ⟨60000, true, false⟩ = 70000 := by decide

/-- One application of at most two programme years never exceeds € 200 000 < € 250 000. -/
theorem single_application_below_beneficiary_cap (a : Application24) (e1 e2 : Cents) :
    yearAid24 a e1 + yearAid24 a e2 ≤ 20000000 ∧ (20000000 : Cents) < beneficiaryCap24 := by
  unfold yearAid24 annualCap24 beneficiaryCap24
  constructor
  · split <;> (unfold Cents at *; omega)
  · decide

/-! ## Art. 32 — payments (Chapter III) -/

structure Payments32 where
  /-- Number of annual instalments. -/
  instalments : Nat
  approvedAid : Cents
  /-- Advances paid. -/
  advances : List Cents
  reportReceived : Date
  reportApproved : Date
  lastPayment : Date

/-- Source: Portaria 49/2001 [anexo] art. 32 n.º 1 (vigor 2004-08-08). Up to six annual instalments; n.º 2: last one
within 60 days of receipt and approval of the final report (counted from the later of the two); n.º 3: no advance
above 25 % of the approved aid. -/
def paymentsOk32 (p : Payments32) : Bool :=
  let trigger := if p.reportReceived ≤ p.reportApproved then p.reportApproved else p.reportReceived
  decide (p.instalments ≤ 6) &&
    decide (p.lastPayment ≤ trigger.addDays 60) &&
    p.advances.all (fun x => decide (x * 100000 ≤ scaled p.approvedAid 25000))

/-! ## Art. 33 — execution (Chapter III) -/

/-- Source: Portaria 49/2001 [anexo] art. 33 n.º 1 (vigor 2004-08-08). Start within three months of signing the
contract, or per a new schedule presented when the initial one was changed. -/
def startOk33 (signing start : Date) (newScheduleStart : Option Date) : Bool :=
  match newScheduleStart with
  | some d => decide (start ≤ d)
  | none => decide (start ≤ addMonths signing 3)

/-- Source: Portaria 49/2001 [anexo] art. 33 n.º 3 (vigor 2004-08-08). First-year financial execution must be at
least 30 % of the cost approved for that year. -/
def firstYearOk33 (approvedYear1 executedYear1 : Cents) : Bool :=
  decide (scaled approvedYear1 30000 ≤ executedYear1 * 100000)

/-- Source: Portaria 49/2001 [anexo] art. 33 n.º 4 (vigor 2004-08-08). Reading A: below 30 %, the total approved cost
is reduced by the whole unexecuted part of the 1st-year approved cost. -/
def reducedTotalA (total approvedYear1 executedYear1 : Cents) : Cents :=
  if firstYearOk33 approvedYear1 executedYear1 then total else total - (approvedYear1 - executedYear1)

/-- Source: Portaria 49/2001 [anexo] art. 33 n.º 4 (vigor 2004-08-08). Reading B: below 30 %, the reduction is the
shortfall against the 30 % floor (floored to the cent). -/
def reducedTotalB (total approvedYear1 executedYear1 : Cents) : Cents :=
  if firstYearOk33 approvedYear1 executedYear1 then total
  else total - (approvedYear1 * 30 / 100 - executedYear1)

/-- Source: Portaria 49/2001 [anexo] art. 33 n.º 5 (vigor 2004-08-08). Support for completing the project depends on
the ministerial ratification of the progress report presented at the end of year 1. -/
def completionSupportAllowed33 (reportPresented ratified : Bool) : Bool := reportPresented && ratified

/-- Reading A has a cliff: on € 100 000 approved for year 1, executing € 29 999 cuts € 70 001 from the total,
executing € 30 000 cuts nothing; reading B cuts only € 1. -/
theorem reduction_cliff_readingA :
    reducedTotalA 20000000 10000000 2999900 = 20000000 - 7000100 ∧
    reducedTotalA 20000000 10000000 3000000 = 20000000 ∧
    reducedTotalB 20000000 10000000 2999900 = 20000000 - 100 := by decide

/-- Reading A always cuts at least as much as reading B (non-negative approved cost). -/
theorem readingA_le_readingB (t ap ex : Cents) (hap : 0 ≤ ap) :
    reducedTotalA t ap ex ≤ reducedTotalB t ap ex := by
  unfold reducedTotalA reducedTotalB
  split
  · exact Int.le_refl _
  · unfold Cents at *; omega

end Law.Acts.Portaria_49_2001.P007
