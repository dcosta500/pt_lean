import Law.Common

/-!
# DL 17/2024 (execução do Orçamento do Estado para 2024), batch 019

## Articles formalized
* [decreto] 3: cumulative sanctions for breach of budget-execution rules; retention of 1 % of the tax-revenue
  appropriation net of cativos, after three breaches (seguidos ou interpolados), excluding staff expenses (n.º 2);
  restitution in the following month once cured, only 90 % if the breach is reiterated (n.º 3); blocking of DGO
  processes for breach of the chapter VI information duties (n.º 4).
* [decreto] 5: cativação of what exceeds by 4 % the 2023 execution (n.º 1 a)) and of any increase in variable
  allowances (n.º 1 b)), the n.º 2 exceptions, the 40 % paper/printing cativação with its exceptions (n.º 3), the 20 %
  descativação for dematerialisation (n.º 4), the non-delegable dispatch (n.º 5), redistribution preserving cativos per
  source and rubric (n.º 6) and the n.º 7 delegation up to the previous year's execution.
* [decreto] 7: correction of the own-revenue forecast by the negative deviation only (n.º 3), DGO monthly communication
  by day 20 (n.º 4), the limit as a cap on tax-revenue withdrawals for autonomous entities (n.º 5), 50 % of
  reimbursement requests (n.º 8) replaced by the certified value net of what was already counted (n.º 9).
* [decreto] 12: conditions of the n.º 1 allocation, the 15-day reassessment (n.º 2), the corrected ≥ initial access
  condition (n.º 3) and prior authorisation of reductions of reinforced appropriations (n.º 4).
* [decreto] 13: budget changes with dispensation of the additional cativo (n.º 1), continued support until the end of the
  competition (n.º 2, 4), and the monthly grant: RSI monthly amount or daily unemployment benefit × 30 (n.º 3).
* [decreto] 15: dispatch contents (n.º 2), transition of balances within the repartition period plus one year (n.º 3),
  January authorisation of the use of balances (n.º 4).
* [decreto] 19: balances that transit (n.º 1), deductions of provisional-reserve reinforcements and descativações from
  non-consigned balances (n.º 2-3), non-transition of social-security-origin balances except SCML (n.º 4-5), deadlines of
  30 June 2024 (n.º 8) and 31 January 2025 (n.º 9).
* [decreto] 20: who authorises the use of transited balances (finance by default, sectoral for the n.º 2 sources and
  their conditions), the 30-day DGO validation (n.º 2 b)), the destination of health balances (n.º 3-4).
* [decreto] 24: year-end deadlines (13 / 27 December, 15 January 2025, 17 January of the following year, last working
  day for EU-funded projects), lapse of unpaid authorisations, year of revenue recognition.
* [decreto] 26: PMP > 60 days triggers publication of debts overdue > 30 days, quarterly, by the end of the following
  month; oversight lists (n.º 3-5).
* [decreto] 27: fundos de maneio and travel funds up to three twelfths of the rubric net of cativos, the travel fund's
  annual cap (EU threshold, a parameter), sectoral authorisation above it, liquidation by 9 / 30 January.
* [decreto] 35: ADSE contributions during absences, paid in monthly instalments capped at 3,5 % of base pay.
* [decreto] 38: minimum reposição 20 €, minimum State refund 10 €, retention of benefit differentials until 10 €,
  non-notification below 25 € with three-year accumulation.
* [decreto] 40: who refunds what after annulment in tax enforcement, the 30 + 5 (+ 5) day sequence and AT's substitute
  refund from own revenue.
* [decreto] 44: four economic years for contracts up to 36 months (n.º 1), the 500 000 € limit with the 7/5/4 % price
  ceilings and procedure requirements (n.º 2), sectoral competence (n.º 3), 30-day authorisation (n.º 6),
  reprogramming (n.º 9), 15 November deadline (n.º 13).
* [decreto] 45: five economic years; 1 000 000 € per year with national counterpart ≤ 200 000 € per year, or no value
  limit with national counterpart ≤ 20 %; publication above 1 000 000 € in a following year.
* [decreto] 46: five years and no value limit for FEDER/FSE/FC/FTJ with approved application, non-eligible ≤ 15 %, and
  the national-counterpart cap (a parameter) limited this year by the initial budget; fallback to art. 45; publication.

## Modelling choices and readings
* Money in cents. Percentages are kept exact by cross-multiplying (e.g. 3,5 % as `inst * 100000 ≤ base * 3500`); the
  text never says how to round.
* Judgment facts and authorisations ("devidamente fundamentados", "excecionais") are `Bool` inputs.
* External values (DL 197/99 art. 22 base limits, the EU threshold of Directive 2014/24/UE, the art. 46 n.º 1 c)
  counterpart cap, the last working day of the year) are parameters; nothing about those other texts is asserted.
* Day counts (art. 12 n.º 2, art. 20 n.º 2 b), art. 40, art. 44 n.º 6) are modelled as calendar days via
  `Date.addDays`; whether they should be counted in working days under another act is not decided here.
* 5 n.º 4: "descativação de 20 % das despesas" read as 20 points of the expenditure (net cativo 20 %) or as 20 % of the
  40 % cativo (net 32 %); `art5_descativation_readings_differ`.
* 19 n.º 2-3: deductions are capped at the balance (a balance cannot become negative); the text is silent.
* 38 n.º 6: "valor inferior a 25 €" read per undue payment or on the accumulated balance;
  `art38_notification_readings_differ`.
* 40 n.º 3 assigns costs to the AT only for total annulment or extinction; for partial annulment no one is designated
  (`art40_partial_annulment_costs_unassigned`): a gap in the text, left as a note.

## Notes (not findings)
* 7 n.º 9: if the certified value is below 50 % of the request, "deduzido do valor já considerado" makes the increment
  negative (`art7_n9_increment_can_be_negative`); the total is still the certified value, so nothing breaks.
* 24 n.º 8: "cuja data limite corresponde ao último dia útil do ano de 2025" is unclear (it may describe the projects'
  deadline); it is not modelled as a payment deadline. The n.º 3 extension to the last working day is modelled.
* 27 n.º 3: "montante superior ao referido no número anterior" points to n.º 2 even for the n.º 1 fund; read as "above
  the respective cap of n.º 1 or n.º 2".
* 44 n.º 2 a) gives price ceilings only for contracts up to 36 months; for longer contracts the 500 000 € regime is
  unavailable (`art44_no_ceiling_above_36_months`), consistent with n.º 1.
* 45 n.º 1 a) speaks of the years following the opening of the procedure; the opening year is not addressed.
* 45 n.º 2: under route a) no year exceeds 1 000 000 €, so publication can only be triggered under route b)
  (`art45_publication_only_via_route_b`).
* 38: the State collects only from 20 € but refunds from 10 € (`art38_refund_collect_gap`), a deliberate asymmetry.

## Findings
None.

## Left out
* Mere references (art. 7 n.º 7, art. 13 n.º 5, art. 15 n.º 5, art. 38 n.º 7-8, art. 44 n.º 10-12, 14) and pure
  organisational duties (art. 7 n.º 1-2, 6, art. 26 n.º 1, 6-7, art. 46 n.º 4-5) beyond what is listed above.
-/

namespace Law.Acts.DL_17_2024.P019
open Law

/-! ## Art. 3 -/

/-- The cumulative consequences of art. 3. -/
structure Art3Consequences where
  financialLiability : Bool
  noTemporaryFundsIncrease : Bool
  retention : Bool
  dgoProcessesBlocked : Bool
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Cumulative sanctions; the 1 % retention only after
three breaches, seguidos ou interpolados; n.º 4 blocking for breach of chapter VI information duties. -/
def art3Consequences (breach : Bool) (breachCount : Nat) (infoDutyBreach : Bool) : Art3Consequences :=
  { financialLiability := breach
    noTemporaryFundsIncrease := breach
    retention := breach && decide (3 ≤ breachCount)
    dgoProcessesBlocked := infoDutyBreach }

/-- Source: DL 17/2024 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Base of the retention: tax-revenue appropriation, net
of cativos, excluding the amounts for staff expenses (floored at 0). -/
def art3RetentionBase (taxAppropriation cativos staffExpenses : Cents) : Cents :=
  max 0 (taxAppropriation - cativos - staffExpenses)

/-- Source: DL 17/2024 [decreto] art. 3 n.º 1 c) (vigor 1900-01-01). Retained amount: 1 % of the base, in 10⁻⁵ cent;
zero unless the retention is triggered. -/
def art3Retention (c : Art3Consequences) (base : Cents) : Int :=
  if c.retention then scaled base 1000 else 0

/-- Source: DL 17/2024 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Restitution in tenths of the retained unit: all of it
once the breach is shown cured, only 90 % if reiterated, nothing while not cured. -/
def art3RestitutionTenths (retained : Int) (cured reiterated : Bool) : Int :=
  if !cured then 0 else if reiterated then 9 * retained else 10 * retained

theorem art3_no_retention_before_third_breach (b i : Bool) (n : Nat) (base : Cents) (h : n < 3) :
    art3Retention (art3Consequences b n i) base = 0 := by
  have : decide (3 ≤ n) = false := by simp; omega
  simp [art3Retention, art3Consequences, this]

/-- Staff expenses never feed the retention: raising them can only lower the base. -/
theorem art3_staff_expenses_lower_base (t c s s' : Cents) (h : s ≤ s') :
    art3RetentionBase t c s' ≤ art3RetentionBase t c s := by
  unfold art3RetentionBase; unfold Cents at *; omega

/-- Under reiteration one tenth of the retention is lost for good. -/
theorem art3_reiterated_loss (r : Int) :
    10 * r - art3RestitutionTenths r true true = r := by
  simp [art3RestitutionTenths]; omega

/-! ## Art. 5 -/

/-- Source: DL 17/2024 [decreto] art. 5 n.º 1 a), n.º 2 (vigor 1900-01-01). Cativo on a grouping (staff without variable
allowances, other current expenses, transfers outside the PA): what exceeds by 4 % the execution accumulated to December
2023, in hundredths of a cent; zero for the n.º 2 exceptions. -/
def art5CativoGrouping (budget exec2023 : Cents) (excepted : Bool) : Int :=
  if excepted then 0 else max 0 (budget * 100 - exec2023 * 104)

/-- Source: DL 17/2024 [decreto] art. 5 n.º 1 b), n.º 2 (vigor 1900-01-01). Cativo on variable or occasional allowances
(excluding termination indemnities): any increase over the 2023 execution, in cents. -/
def art5CativoVariableAllowances (budget exec2023 : Cents) (excepted : Bool) : Int :=
  if excepted then 0 else max 0 (budget - exec2023)

/-- a) has a 4 % tolerance; b) has none: a 1-cent increase is already captured (from 0,25 € of 2023 execution, where
4 % reaches one cent). -/
theorem art5_tolerance_contrast (e : Cents) (he : 25 ≤ e) :
    art5CativoGrouping (e + 1) e false = 0 ∧ art5CativoVariableAllowances (e + 1) e false = 1 := by
  unfold Cents at *
  constructor
  · simp only [art5CativoGrouping, Bool.false_eq_true, if_false]
    rw [Int.max_def]; split <;> omega
  · simp only [art5CativoVariableAllowances, Bool.false_eq_true, if_false]
    rw [Int.max_def]; split <;> omega

/-- Source: DL 17/2024 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Paper and printing cativo rate (milli-percent):
40 %, except contracts in force, braille school books, or use producing own-revenue goods and services. -/
def art5PaperCativoRate (contractInForce braille ownRevenueProduction : Bool) : Rate :=
  if contractInForce || braille || ownRevenueProduction then 0 else 40000

/-- Source: DL 17/2024 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Net cativo rate after the 20 % descativação for
dematerialisation, reading A: 20 points of the expenditure. -/
def art5NetPaperRateA (base : Rate) (demat : Bool) : Rate :=
  if demat then max 0 (base - 20000) else base

/-- Source: DL 17/2024 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Reading B: 20 % of the cativo is released. -/
def art5NetPaperRateB (base : Rate) (demat : Bool) : Rate :=
  if demat then base * 80 / 100 else base

theorem art5_descativation_readings_differ :
    art5NetPaperRateA (art5PaperCativoRate false false false) true = 20000 ∧
    art5NetPaperRateB (art5PaperCativoRate false false false) true = 32000 := by decide

/-- Who signs a descativação dispatch. -/
inductive Signatory | sectoralMinister | otherGovernmentMember | official
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Descativação/use of n.º 1 and 3 cativos: sectoral
minister, no delegation except in another member of Government for already granted hiring authorisations. -/
def art5DispatchValid (s : Signatory) (forGrantedHiring : Bool) : Bool :=
  match s with
  | .sectoralMinister => true
  | .otherGovernmentMember => forGrantedHiring
  | .official => false

/-- Source: DL 17/2024 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Redistribution among rubrics subject to cativos is
allowed iff the cativo per (source, rubric) is kept; lists are indexed by that pair. -/
def art5RedistributionAllowed (cativosBefore cativosAfter : List Int) : Bool :=
  cativosBefore == cativosAfter

/-- Keeping only the total of cativos is not enough. -/
theorem art5_total_not_enough :
    ([10, 0] : List Int).sum = ([0, 10] : List Int).sum ∧ art5RedistributionAllowed [10, 0] [0, 10] = false := by
  decide

/-- Source: DL 17/2024 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Use of the OE art. 3 n.º 5 c) appropriations: may be
delegated in the heads of service up to the previous year's execution; above it, sectoral minister. -/
def art5n7DelegableToHeads (amount prevYearExecution : Cents) : Bool :=
  decide (amount ≤ prevYearExecution)

/-! ## Art. 7 -/

/-- Source: DL 17/2024 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Own-revenue forecast corrected by the negative
deviation between earlier forecasts and collections (a positive deviation is not added). -/
def art7CorrectedForecast (forecast prevForecasts prevCollected : Cents) : Cents :=
  forecast - max 0 (prevForecasts - prevCollected)

theorem art7_correction_only_downward (f p c : Cents) : art7CorrectedForecast f p c ≤ f := by
  unfold art7CorrectedForecast; unfold Cents at *; omega

/-- Source: DL 17/2024 [decreto] art. 7 n.º 4 (vigor 1900-01-01). The DGO monthly limit is communicated by day 20. -/
def art7CommunicationTimely (y m : Nat) (d : Date) : Bool :=
  d.y == y && d.m == m && decide (d.d ≤ 20)

/-- Source: DL 17/2024 [decreto] art. 7 n.º 5 (vigor 1900-01-01). For financially autonomous entities the limit also
caps the withdrawal of tax-revenue funds. -/
def art7WithdrawalAllowed (financialAutonomy : Bool) (withdrawal limit : Cents) : Bool :=
  !financialAutonomy || decide (withdrawal ≤ limit)

/-- Source: DL 17/2024 [decreto] art. 7 n.º 8 (vigor 1900-01-01). Available funds from co-financed projects: 50 % of the
reimbursement requested, paid or not (in 10⁻⁵ cent). -/
def art7RequestComponent (requested : Cents) : Int := scaled requested 50000

/-- Source: DL 17/2024 [decreto] art. 7 n.º 9 (vigor 1900-01-01). Once invoices are certified, the certified value is
counted, deducted of what n.º 8 already counted (in 10⁻⁵ cent). -/
def art7CertifiedIncrement (requested certified : Cents) : Int :=
  scaled certified 100000 - art7RequestComponent requested

theorem art7_total_is_certified (r c : Cents) :
    art7RequestComponent r + art7CertifiedIncrement r c = scaled c 100000 := by
  unfold art7CertifiedIncrement; generalize art7RequestComponent r = x; omega

theorem art7_n9_increment_can_be_negative : art7CertifiedIncrement 1000 400 < 0 := by decide

/-! ## Art. 12 -/

/-- Source: DL 17/2024 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Allocation of the OE art. 8 n.º 4 appropriation:
joint dispatch, DGO opinion confirming no national counterpart, and the managing body's proof of co-financing. -/
def art12AllocationValid (jointDispatch dgoNoCounterpart cofinancingProved : Bool) : Bool :=
  jointDispatch && dgoNoCounterpart && cofinancingProved

/-- Source: DL 17/2024 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Reassessment within 15 days of the request. -/
def art12ReassessmentDeadline (submitted : Date) : Date := submitted.addDays 15

/-- Source: DL 17/2024 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Access to the OE art. 8 n.º 9 reserve: in every rubric
proposed for reinforcement, corrected appropriation (snd) not below the initial one (fst). -/
def art12ReserveAccess (rubrics : List (Int × Int)) : Bool :=
  rubrics.all fun p => decide (p.1 ≤ p.2)

/-- Source: DL 17/2024 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Prior finance authorisation for changes that reduce
appropriations reinforced from the centralised appropriations. -/
def art12NeedsFinanceAuthorisation (reduces reinforcedFromCentral : Bool) : Bool :=
  reduces && reinforcedFromCentral

/-! ## Art. 13 -/

/-- Source: DL 17/2024 [decreto] art. 13 n.º 1 (vigor 1900-01-01). PREVPAP (or equivalent) and DL 57/2016 hirings:
changes under flexible management, without the additional staff cativo. -/
def art13AdditionalCativoDispensed (regularisationRecruitment : Bool) : Bool := regularisationRecruitment

/-- The benefit suspended or ceased. -/
inductive PriorBenefit | rsi | unemployment
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Monthly grant: RSI monthly amount, or daily
unemployment benefit × 30. -/
def art13MonthlyGrant : PriorBenefit → (rsiMonthly unemploymentDaily : Cents) → Cents
  | .rsi, m, _ => m
  | .unemployment, _, d => 30 * d

/-- Source: DL 17/2024 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Support (n.º 2) and grant (n.º 4), paid by the
promoting entity, only up to the end of the competition. -/
def art13PayableOn (d endOfCompetition : Date) : Bool := decide (d ≤ endOfCompetition)

/-! ## Art. 15 -/

/-- Source: DL 17/2024 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The dispatch must identify programme, governmental
area, project, managing entity and global value. -/
def art15DispatchComplete (programme area project manager value : Bool) : Bool :=
  programme && area && project && manager && value

/-- Source: DL 17/2024 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Transition of balances deemed authorised within the
repartition period and up to one more economic year. -/
def art15TransitionAuthorised (firstYear lastYear y : Nat) : Bool :=
  decide (firstYear ≤ y) && decide (y ≤ lastYear + 1)

/-- Source: DL 17/2024 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Use of transited balances authorised by finance
during January. -/
def art15AuthorisationTimely (d : Date) : Bool := d.m == 1

/-! ## Art. 19 -/

/-- Kinds of 2023 balances of the central administration. -/
inductive BalanceKind
  | ownRevenue | consignedTax | fundoAzul | externalCredit | euIntlFunds | schoolSocialAction | other
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Balances that transit to 2024, unless they come from
the social-security budget without tax origin (n.º 4), save the SCML (n.º 5). -/
def art19Transits (k : BalanceKind) (socialSecurityNonTaxOrigin isSCML : Bool) : Bool :=
  k != .other && (!socialSecurityNonTaxOrigin || isSCML)

/-- Source: DL 17/2024 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Amount of a non-consigned balance delivered to the
Treasury: provisional-reserve reinforcements (unless exceptional authorisation) plus descativações founded on
non-collection of own revenue (n.º 3), capped at the balance. -/
def art19Delivered (balance provisional descativ : Cents)
    (consigned exceptionalAuth descativOnRevenueShortfall : Bool) : Cents :=
  if consigned then 0
  else min (max 0 balance)
    ((if exceptionalAuth then 0 else provisional) + (if descativOnRevenueShortfall then descativ else 0))

theorem art19_consigned_untouched (b p d : Cents) (e s : Bool) : art19Delivered b p d true e s = 0 := by
  simp [art19Delivered]

/-- Source: DL 17/2024 [decreto] art. 19 n.º 8 (vigor 1900-01-01). Balances integrated in the OE by 30 June 2024. -/
def art19IntegrationDeadline : Date := ⟨2024, 6, 30⟩

/-- Source: DL 17/2024 [decreto] art. 19 n.º 9 (vigor 1900-01-01). Unused released credits returned by entities without
financial autonomy by 31 January 2025. -/
def art19ReturnDeadline : Date := ⟨2025, 1, 31⟩

/-! ## Art. 20 -/

/-- Sources of transited balances in art. 20 n.º 2. -/
inductive SaldoSource
  | euFunds (sameActivities : Bool)
  | militaryProgramming (dgoValidated : Bool)
  | healthSubsystems
  | dl118Art46n2
  | dl54_2022Measures
  | militaryInfrastructure (saleRevenueCounterpart initialBalanceObserved : Bool)
  | consular (repatriationImpossible equalAdditionalCativo : Bool)
  | eibCebLoans (nonEffectiveExpenditure : Bool)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 20 n.º 1 (vigor 1900-01-01). `true` when the sectoral minister authorises (n.º 2),
`false` when the default finance authorisation applies. -/
def art20SectoralCompetent : SaldoSource → Bool
  | .euFunds s => s
  | .militaryProgramming v => v
  | .healthSubsystems | .dl118Art46n2 | .dl54_2022Measures => true
  | .militaryInfrastructure a b => a && b
  | .consular a b => a && b
  | .eibCebLoans n => n
  | .other => false

/-- Source: DL 17/2024 [decreto] art. 20 n.º 2 d) (vigor 1900-01-01). EIB/CEB loan balances also need prior finance
authorisation (OE art. 99 limit). -/
def art20NeedsPriorFinance (s : SaldoSource) : Bool :=
  match s with
  | .eibCebLoans _ => true
  | _ => !art20SectoralCompetent s

/-- Source: DL 17/2024 [decreto] art. 20 n.º 2 b) (vigor 1900-01-01). DGO validation of LPM balances up to 30 days
after the accounts are rendered. -/
def art20ValidationTimely (accounts validation : Date) : Bool := decide (validation ≤ accounts.addDays 30)

/-- Destination of 2023 balances of Ministry of Health entities. -/
inductive HealthDest | acss | ownBudgetConsignedToDebts | notCovered
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Hospitals/ULS keep their balances consigned to overdue
debts except FAP-SNS amounts (to ACSS, n.º 4); other MS entities to ACSS; SPMS is outside both numbers. -/
def art20HealthDestination (hospitalOrULS isSPMS fapFunds : Bool) : HealthDest :=
  if hospitalOrULS then (if fapFunds then .acss else .ownBudgetConsignedToDebts)
  else if isSPMS then .notCovered else .acss

/-! ## Art. 24 -/

/-- Source: DL 17/2024 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Deadline for credit-release and transfer requests at
the DGO: 13 December, or 27 December for CESE revenue (n.º 2). -/
def art24RequestDeadline (y : Nat) (cese : Bool) : Date := if cese then ⟨y, 12, 27⟩ else ⟨y, 12, 13⟩

/-- Source: DL 17/2024 [decreto] art. 24 n.º 2 (vigor 1900-01-01). A request is timely if by the deadline, or in an
exceptional case justified by the sectoral and authorised by the finance minister. -/
def art24RequestTimely (y : Nat) (cese exceptionalAuthorised : Bool) (d : Date) : Bool :=
  exceptionalAuthorised || decide (d ≤ art24RequestDeadline y cese)

/-- Source: DL 17/2024 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Last issue date of means of payment: 27 December,
extendable to the last working day (an input) only for EU-funded projects (n.º 8). -/
def art24IssueDeadline (y : Nat) (euProjectExtended : Bool) (lastWorkingDay : Date) : Date :=
  if euProjectExtended then lastWorkingDay else ⟨y, 12, 27⟩

/-- Source: DL 17/2024 [decreto] art. 24 n.º 4 (vigor 1900-01-01). Effective value date of reissued payment files no
later than 15 January 2025; unpaid authorisations by then lapse (n.º 5). -/
def art24ReissueCutoff : Date := ⟨2025, 1, 15⟩

/-- Source: DL 17/2024 [decreto] art. 24 n.º 5 (vigor 1900-01-01). A payment authorisation lapses unless paid by the
n.º 4 date. -/
def art24AuthorisationLapsed (paidOn : Option Date) : Bool :=
  match paidOn with
  | none => true
  | some d => !decide (d ≤ art24ReissueCutoff)

/-- Source: DL 17/2024 [decreto] art. 24 n.º 6 (vigor 1900-01-01). Year in whose execution a revenue counts: year of
receipt (n.º 7), except revenue of entities without financial autonomy originated by 31 December and collected by
17 January of the following year with finance authorisation. -/
def art24RevenueYear (noFinancialAutonomy financeAuth : Bool) (originated received : Date) : Nat :=
  if noFinancialAutonomy && financeAuth && received.y == originated.y + 1 &&
      decide (received ≤ ⟨originated.y + 1, 1, 17⟩) then originated.y
  else received.y

/-- In 2024 the n.º 4 reissue window is 19 days after 27 December, while late collection of revenue (n.º 6) runs two
days longer, to 17 January. -/
theorem art24_windows_2024 :
    (Date.addDays ⟨2024, 12, 27⟩ 19) = art24ReissueCutoff ∧ art24ReissueCutoff < ⟨2025, 1, 17⟩ := by decide

theorem art24_late_collection_example :
    art24RevenueYear true true ⟨2024, 12, 20⟩ ⟨2025, 1, 17⟩ = 2024 ∧
    art24RevenueYear true true ⟨2024, 12, 20⟩ ⟨2025, 1, 18⟩ = 2025 ∧
    art24RevenueYear false true ⟨2024, 12, 20⟩ ⟨2025, 1, 10⟩ = 2025 := by decide

/-! ## Art. 26 -/

/-- Source: DL 17/2024 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Entities (and, n.º 3-5, oversight lists) concern a
PMP strictly above 60 days. -/
def art26PublicationDuty (pmpDays : Nat) : Bool := decide (60 < pmpDays)

/-- Source: DL 17/2024 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Debts in the list: certain, liquid and due for more
than 30 days. -/
def art26DebtListed (daysOverdue : Nat) : Bool := decide (30 < daysOverdue)

/-- Source: DL 17/2024 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Quarterly update by the end of the month following
the quarter (q = 1..4). -/
def art26UpdateDeadline (y q : Nat) : Date :=
  if q ≥ 4 then ⟨y + 1, 1, 31⟩ else ⟨y, 3 * q + 1, Date.daysInMonth y (3 * q + 1)⟩

theorem art26_deadlines_2024 :
    art26UpdateDeadline 2024 1 = ⟨2024, 4, 30⟩ ∧ art26UpdateDeadline 2024 2 = ⟨2024, 7, 31⟩ ∧
    art26UpdateDeadline 2024 3 = ⟨2024, 10, 31⟩ ∧ art26UpdateDeadline 2024 4 = ⟨2025, 1, 31⟩ := by decide

/-! ## Art. 27 -/

/-- Source: DL 17/2024 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Fundo de maneio within three twelfths of the rubric
net of cativos. -/
def art27WithinThreeTwelfths (fund rubric cativos : Cents) : Bool :=
  decide (12 * fund ≤ 3 * (rubric - cativos))

/-- Source: DL 17/2024 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Travel and lodging fund: three twelfths of the travel
rubric net of cativos, and annual maximum equal to the EU threshold (parameter). -/
def art27TravelFundWithinCap (fund annualTotal rubric cativos euThreshold : Cents) : Bool :=
  art27WithinThreeTwelfths fund rubric cativos && decide (annualTotal ≤ euThreshold)

/-- Source: DL 17/2024 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Constitution above the cap needs the sectoral
minister's authorisation. -/
def art27ConstitutionAllowed (withinCap sectoralAuth : Bool) : Bool := withinCap || sectoralAuth

/-- Source: DL 17/2024 [decreto] art. 27 n.º 4 (vigor 1900-01-01). Liquidation by 9 January of the following year;
30 January for Armed Forces abroad funds and the PALOP/Timor-Leste technical-military cooperation fund. -/
def art27LiquidationDeadline (y : Nat) (armedForcesOrCTM : Bool) : Date :=
  if armedForcesOrCTM then ⟨y + 1, 1, 30⟩ else ⟨y + 1, 1, 9⟩

/-! ## Art. 35 -/

/-- Source: DL 17/2024 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Monthly instalment of ADSE contributions owed for
absences under a): at most 3,5 % of base pay (also other subsystems, n.º 3). -/
def art35InstalmentOk (instalment basePay : Cents) : Bool :=
  decide (instalment * 100000 ≤ basePay * 3500)

/-- Source: DL 17/2024 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Contributions are due even without work for the
listed contingencies: a) on the employer's initiative after return or the worker's during absence; b) during absence. -/
def art35ContributionDue (contingencyA contingencyB : Bool) : Bool := contingencyA || contingencyB

/-- n instalments that each respect the cap total at most n × 3,5 % of base pay. -/
theorem art35_total_bound (base : Cents) (l : List Cents) (h : ∀ x ∈ l, art35InstalmentOk x base = true) :
    l.sum * 100000 ≤ l.length * (base * 3500) := by
  induction l with
  | nil => simp
  | cons x t ih =>
    have hx := h x (by simp)
    have ht := ih (fun y hy => h y (by simp [hy]))
    simp [art35InstalmentOk] at hx
    unfold Cents at *
    simp only [List.sum_cons, List.length_cons]
    push_cast
    rw [Int.add_mul, Int.add_mul, Int.one_mul]
    omega

/-! ## Art. 38 -/

/-- Source: DL 17/2024 [decreto] art. 38 n.º 2 (vigor 1900-01-01). Reposição into the State coffers only from 20 €,
accumulated in current account over the year. -/
def art38ReposicaoDue (accumulated : Cents) : Bool := decide (2000 ≤ accumulated)

/-- Source: DL 17/2024 [decreto] art. 38 n.º 3 (vigor 1900-01-01). Refund by the State only from 10 €. -/
def art38StateRefundDue (amount : Cents) : Bool := decide (1000 ≤ amount)

theorem art38_refund_collect_gap :
    ∀ a : Cents, 1000 ≤ a → a < 2000 → art38StateRefundDue a = true ∧ art38ReposicaoDue a = false := by
  intro a h1 h2
  unfold Cents at *
  have h3 : ¬ ((2000 : Int) ≤ a) := Int.not_le.mpr h2
  exact ⟨decide_eq_true h1, decide_eq_false h3⟩

/-- Source: DL 17/2024 [decreto] art. 38 n.º 4 (vigor 1900-01-01). Social-security entities may retain benefit
differentials and must pay once they total ≥ 10 € per beneficiary and benefit (not arrears, n.º 5). -/
def art38DifferentialPayableNow (optedRetain : Bool) (accumulated : Cents) : Bool :=
  !optedRetain || decide (1000 ≤ accumulated)

/-- Source: DL 17/2024 [decreto] art. 38 n.º 6 (vigor 1900-01-01). Reading A: the 25 € threshold applies to each undue
payment; notification once three years of accumulation have passed. -/
def art38NotifyNowA (optedNotNotify : Bool) (payment : Cents) (yearsAccumulated : Nat) : Bool :=
  !optedNotNotify || decide (2500 ≤ payment) || decide (3 ≤ yearsAccumulated)

/-- Source: DL 17/2024 [decreto] art. 38 n.º 6 (vigor 1900-01-01). Reading B: the threshold applies to the accumulated
balance. -/
def art38NotifyNowB (optedNotNotify : Bool) (accumulated : Cents) (yearsAccumulated : Nat) : Bool :=
  !optedNotNotify || decide (2500 ≤ accumulated) || decide (3 ≤ yearsAccumulated)

/-- Two 15 € undue payments in the first year: no notification under A, notification under B. -/
theorem art38_notification_readings_differ :
    art38NotifyNowA true 1500 1 = false ∧ art38NotifyNowB true 3000 1 = true := by decide

/-! ## Art. 40 -/

/-- Who bears each item after annulment in a tax enforcement procedure. -/
inductive Payer | titularEntity | at | unassigned
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Principal (n.º 1) and interest/guarantee indemnity
(n.º 2) are owed by the titular entity when the revenue was already transferred to it; otherwise not regulated here. -/
def art40PrincipalPayer (alreadyTransferred notAdministeredByAT : Bool) : Payer :=
  if alreadyTransferred && notAdministeredByAT then .titularEntity else .unassigned

/-- Source: DL 17/2024 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Costs returned by the AT on total annulment or
extinction of the enforcement. -/
def art40CostsPayer (totalAnnulment extinction : Bool) : Payer :=
  if totalAnnulment || extinction then .at else .unassigned

theorem art40_partial_annulment_costs_unassigned : art40CostsPayer false false = .unassigned := rfl

/-- Source: DL 17/2024 [decreto] art. 40 n.º 4 (vigor 1900-01-01). The titular entity must reimburse the AT for costs
when the cause of annulment is imputable to it. -/
def art40EntityReimbursesCosts (costsByAT causeImputableToEntity : Bool) : Bool :=
  costsByAT && causeImputableToEntity

/-- Source: DL 17/2024 [decreto] art. 40 n.º 5 (vigor 1900-01-01). 30 days from the AT notification (after res judicata)
to annul the act and refund; then 5 days to answer (n.º 7). -/
def art40EntityDeadline (notified : Date) : Date := notified.addDays 30

/-- Source: DL 17/2024 [decreto] art. 40 n.º 10 (vigor 1900-01-01). The AT refunds from own revenue when payment was not
shown within 30 days (n.º 5), the 5-day answer (n.º 7) was negative or missing, and either the head did not renotify or
the second 5-day answer (n.º 9) was negative or missing. -/
def art40ATSubstitutes (shownWithin30 firstAnswerPaid renotified secondAnswerPaid : Bool) : Bool :=
  !shownWithin30 && !firstAnswerPaid && (!renotified || !secondAnswerPaid)

theorem art40_payment_stops_substitution (a b c d : Bool) (h : a || b || (c && d)) :
    art40ATSubstitutes a b c d = false := by
  cases a <;> cases b <;> cases c <;> cases d <;> simp_all [art40ATSubstitutes]

/-- Source: DL 17/2024 [decreto] art. 40 n.º 11 (vigor 1900-01-01). After the AT's refund, the entity is notified to
repay; failing that, coercive collection by tax enforcement (n.º 12-13); recovered amounts are AT own revenue (n.º 14). -/
def art40CoerciveCollection (atRefunded entityRepaid : Bool) : Bool := atRefunded && !entityRepaid

/-! ## Art. 44 -/

/-- Source: DL 17/2024 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Time limit of DL 197/99 art. 22 n.º 1 b) widened to
four economic years for contracts executed in up to 36 months; otherwise the base limit (`none`). -/
def art44TimeLimit (execMonths : Nat) : Option Nat := if execMonths ≤ 36 then some 4 else none

/-- Source: DL 17/2024 [decreto] art. 44 n.º 2 a) (vigor 1900-01-01). Ceiling on the annualised base price over the 2023
annualised price: 7 % (36 months), 5 % (24 to < 36), 4 % (< 24); none above 36 months. -/
def art44PriceCeiling (execMonths : Nat) : Option Rate :=
  if execMonths = 36 then some 7000
  else if 24 ≤ execMonths ∧ execMonths < 36 then some 5000
  else if execMonths < 24 then some 4000
  else none

/-- Source: DL 17/2024 [decreto] art. 44 n.º 2 (vigor 1900-01-01). Value limit raised to 500 000 € for contracts with the
same object as one in force in 2023, if the price ceiling, the award criterion (b)) and the procedure (c)) are met. -/
def art44RaisedLimitApplies (execMonths : Nat) (basePrice price2023 : Cents)
    (sameObjectAs2023 awardCriterionOk procedureOk : Bool) : Bool :=
  sameObjectAs2023 && awardCriterionOk && procedureOk &&
    match art44PriceCeiling execMonths with
    | some r => decide (basePrice * 100000 ≤ price2023 * (100000 + r))
    | none => false

/-- Source: DL 17/2024 [decreto] art. 44 n.º 2 (vigor 1900-01-01). The raised value limit, in cents. -/
def art44RaisedLimit : Cents := 50000000

theorem art44_no_ceiling_above_36_months (m : Nat) (h : 36 < m) (p q : Cents) (a b c : Bool) :
    art44RaisedLimitApplies m p q a b c = false := by
  have : art44PriceCeiling m = none := by
    unfold art44PriceCeiling
    rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]
  simp [art44RaisedLimitApplies, this]

/-- Longer contracts (up to 36 months) never get a lower price ceiling. -/
theorem art44_ceiling_monotone (m m' : Nat) (h : m ≤ m') (h' : m' ≤ 36) :
    ∃ r r', art44PriceCeiling m = some r ∧ art44PriceCeiling m' = some r' ∧ r ≤ r' := by
  unfold art44PriceCeiling
  by_cases a : m' = 36
  · by_cases b : m = 36
    · exact ⟨7000, 7000, by simp [b], by simp [a], by decide⟩
    · by_cases c : 24 ≤ m
      · exact ⟨5000, 7000, by simp [b, c] <;> omega, by simp [a], by decide⟩
      · exact ⟨4000, 7000, by simp [b, c] <;> omega, by simp [a], by decide⟩
  · by_cases c' : 24 ≤ m'
    · by_cases c : 24 ≤ m
      · exact ⟨5000, 5000, by simp [show m ≠ 36 by omega, c] <;> omega, by simp [a, c'] <;> omega, by decide⟩
      · exact ⟨4000, 5000, by simp [show m ≠ 36 by omega, c] <;> omega, by simp [a, c'] <;> omega, by decide⟩
    · exact ⟨4000, 4000, by simp [show m ≠ 36 by omega, show ¬ 24 ≤ m by omega] <;> omega,
        by simp [a, c'] <;> omega, by decide⟩

/-- Source: DL 17/2024 [decreto] art. 44 n.º 3 (vigor 1900-01-01). Sectoral competence for entities without arrears when
at least 50 % is financed by non-reimbursable European or international funds. -/
def art44n3Sectoral (noArrears : Bool) (euShare : Rate) : Bool := noArrears && decide (50000 ≤ euShare)

/-- Source: DL 17/2024 [decreto] art. 44 n.º 6 (vigor 1900-01-01). Finance authorisations up to 10 000 000 € (mostly EU
funded or recurring services), complete file: 30 days from entry at the DGO; `none` if outside the rule. -/
def art44n6Deadline (amount : Cents) (euMajorityOrRecurring complete : Bool) (entry : Date) : Option Date :=
  if decide (amount ≤ 1000000000) && euMajorityOrRecurring && complete then some (entry.addDays 30) else none

/-- Source: DL 17/2024 [decreto] art. 44 n.º 9 (vigor 1900-01-01). Reprogramming needs only the sectoral minister if the
authorised total and execution term are kept and the extension is at most one economic year. -/
def art44n9SectoralOnly (newTotal authTotal : Cents) (newTermMonths authTermMonths extensionYears : Nat) : Bool :=
  decide (newTotal ≤ authTotal) && decide (newTermMonths ≤ authTermMonths) && decide (extensionYears ≤ 1)

/-- Source: DL 17/2024 [decreto] art. 44 n.º 13 (vigor 1900-01-01). Files needing finance authorisation with spending in
the current year must reach the MF by 15 November. -/
def art44n13Timely (y : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨y, 11, 15⟩)

/-! ## Art. 45 -/

/-- Source: DL 17/2024 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Value limit check for contracts mostly financed by
European/international grants with approved application (five economic years): a) each following year ≤ 1 000 000 €
with national counterpart ≤ 200 000 € each year, or b) national counterpart ≤ 20 % of the global amount. -/
def art45ValueOk (annualAmounts annualNational : List Cents) (nationalTotal total : Cents) : Bool :=
  (annualAmounts.all (fun a => decide (a ≤ 100000000)) && annualNational.all (fun n => decide (n ≤ 20000000))) ||
    decide (nationalTotal * 100 ≤ total * 20)

/-- Source: DL 17/2024 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Time limit widened to five economic years. -/
def art45TimeLimitYears : Nat := 5

/-- Source: DL 17/2024 [decreto] art. 45 n.º 2 (vigor 1900-01-01). Publication in the DR when some following year
exceeds 1 000 000 € (same rule in art. 46 n.º 6). -/
def art45PublicationRequired (annualAmounts : List Cents) : Bool :=
  annualAmounts.any fun a => decide (100000000 < a)

theorem art45_publication_only_via_route_b (as ns : List Cents) (nt t : Cents)
    (hok : art45ValueOk as ns nt t = true) (hp : art45PublicationRequired as = true) :
    nt * 100 ≤ t * 20 := by
  unfold art45ValueOk at hok
  unfold art45PublicationRequired at hp
  simp only [List.any_eq_true, decide_eq_true_eq] at hp
  obtain ⟨a, ha, hgt⟩ := hp
  simp only [Bool.or_eq_true, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at hok
  rcases hok with ⟨h1, _⟩ | h2
  · have := h1 a ha; unfold Cents at *; omega
  · exact h2

/-! ## Art. 46 -/

/-- The cohesion funds of art. 46 n.º 1 a). -/
inductive Fund | feder | fse | fc | ftj | otherFund
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 46 n.º 1 (vigor 1900-01-01). Five years and no value limit when: FEDER/FSE/FC/FTJ
grant, approved application with non-eligible part ≤ 15 %, national counterpart within the annual cap (parameter),
which for the current year is the initial budget (n.º 2); not for EPR (n.º 7). Otherwise art. 45 applies (n.º 3). -/
def art46Applies (f : Fund) (approved : Bool) (nonEligible projectTotal : Cents)
    (nationalWithinCap : Bool) (nationalThisYear initialBudget : Cents) (isEPR : Bool) : Bool :=
  f != .otherFund && approved && decide (nonEligible * 100 ≤ projectTotal * 15) && nationalWithinCap &&
    decide (nationalThisYear ≤ initialBudget) && !isEPR

/-- Source: DL 17/2024 [decreto] art. 46 n.º 3 (vigor 1900-01-01). Exceeding the initial-budget limit sends the charge to
the art. 45 regime. -/
theorem art46_over_initial_budget_falls_back (f : Fund) (a : Bool) (ne pt : Cents) (w : Bool) (n ib : Cents) (e : Bool)
    (h : ib < n) : art46Applies f a ne pt w n ib e = false := by
  have : decide (n ≤ ib) = false := by simp; omega
  simp [art46Applies, this]

end Law.Acts.DL_17_2024.P019
