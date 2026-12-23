import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 151/2015 (Lei de Enquadramento Orçamental) — batch 007

## Articles formalized
* context `decreto` (approving law): art. 4 (n.º 6, 7), 5 (n.º 1, 3, 6, 7, 8), 6.
* context `anexo` (the LEO itself): art. 2, 8, 17 (n.º 3, 4), 20, 22, 23, 25, 29, 32, 33, 34, 35, 36, 38, 39, 48 (n.º 4),
  65, 66, 71, 75, 75-A.
Triaged: none.

## Modelling choices and readings
* Shares of GDP (and of expenditure) are integer milli-percent points (`Law.Rate`, 1 % = 1000). Balances are signed
  (a deficit is negative); deviations and corrections are positive magnitudes.
* The act does not say how periods are counted, so the Código Civil applies (art. 296, "aos prazos
  e termos fixados por lei"). The day of the event does not count, a period in months or years
  ends on the corresponding day (art. 279 b) and c)), and an end on a Sunday or a holiday passes
  to the first working day (art. 279 e)). This holds for the periods in days and for the fixed
  dates (15 April, 10 October): all of them are for an act. `C` is the calendar.
* The two and three years of decreto 5 n.º 6 and 6 are time to implement procedures, not periods for
  one act: `programProceduresDeadline` and `accrualDeadline` give the corresponding day, unmoved. So
  does decreto 4 n.º 7: the Unidade still functions on the corresponding day (`unidadeActive`).
* Decreto 8 n.º 2: arts. 3 and 20 to 76 of the LEO only have effects from 1 April 2020, save for
  decreto 5 n.ºs 3, 7 and 8. The functions that take a year do not check it.
* The entry into force of Lei 151/2015 is not in the batch text and is an input (`entry`).
* Art. 4 n.º 7 «renovável por igual período» is read as at most one renewal of three years.
* Art. 2 n.º 4: the list that counts for year `Y` is the last one published on or before 30 June of
  `Y`. That date selects a list and is not read as a period for an act, so it does not move when it
  is a Sunday. Other reading: it is the last day to publish the list, and moves (art. 279 e)).
* Art. 20 n.º 5 «significativamente inferior a 60 %» and «riscos ... reduzidos» are `Bool` inputs; we additionally require
  the ratio to be strictly below 60 %. N.º 10 (cyclical position) is left to judgment and not modelled.
* Art. 22 n.º 3 a): «pelo menos 0,25 % do PIB em média anual em dois anos consecutivos» is encoded exactly as
  `prev + cur ≥ 500` (the average of two integers ≥ 250 iff their sum ≥ 500). N.º 5 («pode não ser considerado») is a
  discretionary waiver: a `Bool` for the conditions and a `Bool` for the Government's choice.
* Art. 22 n.º 3 opens with «Estando em trajetória de convergência», but n.º 1 also speaks of a
  deviation from the medium-term objective itself and gives no other test. `deviationSignificant`
  applies the tests of n.º 3 to both. Read literally, they hold only on the convergence path.
* Art. 23 n.º 2: the first-year correction must satisfy `3·c ≥ 2·dev`, `c ≥ 500` and (n.º 3) `c ≥` the art. 25 adjustment,
  which is an input (the benchmark is in Regulamento (CE) 1467/97, not in this text).
* Art. 23 n.º 2, «salvo se se verificarem circunstâncias excecionais, nos termos previstos no
  artigo seguinte»: read as an exception to the two thirds and to the 0,5 %. The art. 25 adjustment
  stays, because n.º 3 imposes it «em qualquer caso». Other reading: the exception covers only the
  remainder, and the whole first-year minimum stays (`correctionOK` with `exceptional := false`).
  In both, the whole deviation has to be corrected.
* Art. 24 n.º 4, «nos quatro exercícios orçamentais subsequentes»: counted after the year in which
  the deviation is recognised (art. 22 n.º 7), as in art. 23 n.º 2. Other reading: after the year in
  which the exceptional situation occurs («Ocorrendo a situação prevista no n.º 1»), which may be
  another one; the deadline is then `remainderDeadline` applied to a date of that year.
* Art. 25: the size of the required debt reduction is defined by EU regulation and is an input.
* Art. 29 n.º 4 «podendo este ser aumentado até 50 % das amortizações ... no ano orçamental subsequente» is read as a
  new anticipation (n.º 3 applied again) measured on the amortizations of the year after the subsequent year.
* Art. 39: under an exception the 90-day period runs from the new Government's «tomada de posse»; if no Government has
  taken office yet, no deadline is running (`none`).
* Art. 75 n.º 2: item j) has the fixed date 31 August; the 60-day sending rule is applied to the other items.
* Art. 75-A n.º 3: the total number of deputies is a parameter (it is not in this text). Two readings of the boundary
  between b) «Até um quinto» and c) «Um quinto ou mais» are encoded (`analysesA`, `analysesB`).

## Findings
* `analyses_readings_differ_iff`: depends on the reading. Art. 75-A n.º 3 gives two analyses in b),
  «Até um quinto do número de deputados», and three in c), «Um quinto ou mais dos deputados».
  - b) includes exactly one fifth: a group of that size falls under both b) and c), and the text
    does not say which number applies;
  - b) is read as less than one fifth, because c) says «Um quinto ou mais»: such a group has three
    analyses (`analysesB`). No defect.

## Observations (not findings)
* Art. 23 n.º 2: the 0,5 % floor exceeds the deviation itself whenever the deviation is below 0,5 % of GDP, which art. 22
  n.º 3 a) allows through the two-year arm: `correction_exceeds_small_deviation`, `twoYearArm_small_deviation`.
* Art. 39: with «tomada de posse» on 30 September the latest admissible vote falls after 1 January of the budget year:
  `art39_vote_after_new_year`; any «posse» in the art. 39 n.º 1 a) window gives a deadline later than 10 October:
  `art39_window_later_than_10_october`.
* Art. 8 n.º 4: six discrepant years out of seven need not trigger the duty to act: `art8_no_duty_without_four_in_a_row`.

## Left out
Descriptive and organisational parts: art. 4 n.º 1 to 5; art. 5 n.º 9, 10; art. 8 n.º 3; art. 17 n.º 1, 2; art. 20 n.º 1,
2, 4, 10; art. 22 n.º 1, 2, 6; art. 23 n.º 4 to 6 (content of the plan, encoded only as completeness flags in n.º 6);
art. 25 n.º 2, 3; art. 29 n.º 1, 2; art. 32 n.º 3, 4; art. 33 n.º 1, 4, 5; art. 34 n.º 2, 4, 5; art. 35 n.º 1, 5, 8;
art. 36 n.º 2 to 5; art. 38 n.º 1, 3 to 7; art. 48 n.º 1 to 3; art. 66 n.º 2, 3; art. 71 n.º 1, 2; art. 75 n.º 3, 5;
art. 75-A n.º 1, 2, 4, 5.
-/

namespace Law.Acts.Lei_151_2015.P007

open Law
open Law.Prazos (Cal ccOpen ccEnd roll)

/-! ## Calendar helpers -/

/-- Same day `n` months later; if that day does not exist, the last day of that month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := (t.m - 1) + n
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same day `n` years later (clamped to the end of the month). -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- An act is on time for a fixed date: up to that day, or to the first working day after it.

Source: DL 47344/1966 [anexo] arts. 279 e) and 296 (vigor 1900-01-01). -/
def onTime (C : Cal) (deadline act : Date) : Bool :=
  decide (act.toDays ≤ roll (ccOpen C) deadline.toDays)

/-- An act is within `n` days of `trigger`, with the end moved to the first working day.

Source: DL 47344/1966 [anexo] arts. 279 b) and e) and 296 (vigor 1900-01-01). -/
def withinDays (C : Cal) (trigger : Date) (n : Nat) (act : Date) : Bool :=
  decide (act.toDays ≤ ccEnd C trigger.toDays n)

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

/-! ## Decreto, art. 4 — Unidade de Implementação da LEO -/

/-- Source: Lei 151/2015 [decreto] art. 4 n.º 6 (vigor 1900-01-01). The decree-law constituting the Unidade is due within 180 days of the law's entry into force. -/
def unidadeDecreeOnTime (C : Cal) (entry approval : Date) : Bool := withinDays C entry 180 approval

/-- Source: Lei 151/2015 [decreto] art. 4 n.º 7 (vigor 1900-01-01). The Unidade functions for three years, renewable once for an equal period. -/
def unidadeActive (start : Date) (renewed : Bool) (t : Date) : Bool :=
  decide (start ≤ t) && decide (t ≤ addYears start (if renewed then 6 else 3))

/-- However it is renewed, the Unidade never functions after the day that ends six years. -/
theorem unidade_at_most_six_years (start t : Date) (r : Bool)
    (h : unidadeActive start r t = true) : t ≤ addYears start 6 := by
  have h3 := daysInMonth_le (start.y + (start.m - 1 + 12 * 3) / 12) ((start.m - 1 + 12 * 3) % 12 + 1)
  have h6 := daysInMonth_le (start.y + (start.m - 1 + 12 * 6) / 12) ((start.m - 1 + 12 * 6) % 12 + 1)
  unfold unidadeActive at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨_, h⟩ := h
  show t.key ≤ (addYears start 6).key
  have h' : t.key ≤ (addYears start (if r then 6 else 3)).key := h
  cases r <;> simp only [addYears, addMonths, Date.key, Bool.false_eq_true, ite_true, ite_false] at h' ⊢ <;> omega

/-! ## Decreto, art. 5 and 6 — transition to programme budgeting -/

/-- Source: Lei 151/2015 [decreto] art. 5 n.º 1 (vigor 2020-08-23). The programme decree-law must be approved by the end of the first half of 2021. -/
def programDecreeOnTime (C : Cal) (approval : Date) : Bool := onTime C ⟨2021, 6, 30⟩ approval

/-- Source: Lei 151/2015 [decreto] art. 5 n.º 6 (vigor 2020-08-23). Art. 48 entities have two years from the decree-law's entry into force to implement the procedures. -/
def programProceduresDeadline (decreeInForce : Date) : Date := addYears decreeInForce 2

/-- Source: Lei 151/2015 [decreto] art. 5 n.º 3 (vigor 2020-08-23). The programme model is adopted in the State Budget for the year after the n.º 6 procedure is concluded (until then Lei 91/2001 governs). -/
def programModelBudgetYear (conclusion : Date) : Nat := conclusion.y + 1

/-- Source: Lei 151/2015 [decreto] art. 5 n.º 7 e n.º 8 (vigor 2020-08-23). The Entidade Contabilística Estado, art. 64 and art. 66 n.º 6 are completed in the State Budget for 2023. -/
def eceBudgetYear : Nat := 2023

/-- If the entities use the whole n.º 6 period after a decree-law in force in 2021, the programme model is adopted
only in the Budget for 2024, one year after the ECE (2023). -/
theorem programModel_after_ece (d : Date) (hy : d.y = 2021) (hm : 1 ≤ d.m ∧ d.m ≤ 12) :
    programModelBudgetYear (programProceduresDeadline d) = 2024 ∧ eceBudgetYear < 2024 := by
  simp only [programModelBudgetYear, programProceduresDeadline, addYears, addMonths, eceBudgetYear]
  omega

/-- Source: Lei 151/2015 [decreto] art. 6 (vigor 1900-01-01). Programme managers have three years from the LEO's entry into force to implement accrual-based statements. -/
def accrualDeadline (entry : Date) : Date := addYears entry 3

/-! ## Anexo, art. 2 — institutional scope -/

inductive Subsector | central | regional | local | socialSecurity
  deriving DecidableEq, Repr

inductive LegalForm | empresa | fundacao | associacaoPublica | other
  deriving DecidableEq, Repr

structure Entity where
  /-- Subsector the service belongs to, if any. -/
  subsector : Option Subsector
  form : LegalForm
  /-- Lists of the statistical authority, in any order: publication date and whether the entity is
  included in a subsector. -/
  secLists : List (Date × Bool)

/-- The list with the latest date. -/
def latestList (lists : List (Date × Bool)) : Option (Date × Bool) :=
  lists.foldl (fun best l => match best with
    | some b => if b.1 ≤ l.1 then some l else some b
    | none => some l) none

/-- Source: Lei 151/2015 [anexo] art. 2 n.º 4 (vigor 1900-01-01). Reclassified public entity for
year `y`: included in the last SEC list published by 30 June. -/
def reclassified (y : Nat) (e : Entity) : Bool :=
  match latestList (e.secLists.filter (fun l => decide (l.1 ≤ ⟨y, 6, 30⟩))) with
  | some l => l.2
  | none => false

/-- The order in which the lists are given does not matter: the one of March 2024 counts, not that
of 2023. -/
example :
    reclassified 2024 ⟨none, .other, [(⟨2024, 3, 28⟩, true), (⟨2023, 3, 28⟩, false)]⟩ = true := by
  decide

/-- Source: Lei 151/2015 [anexo] art. 2 n.º 1 e n.º 4 (vigor 1900-01-01). Membership of the general government sector. -/
def inGovSector (y : Nat) (e : Entity) : Bool :=
  (e.subsector.isSome && e.form == .other) || reclassified y e

/-- Source: Lei 151/2015 [anexo] art. 2 n.º 5 (vigor 1900-01-01). Reclassified entities follow the central-administration regime. -/
def centralRegime (y : Nat) (e : Entity) : Bool :=
  (e.subsector == some .central && e.form == .other) || reclassified y e

/-- A public foundation outside the n.º 1 scope, listed on 1 July, is not in the sector that year but is the next. -/
theorem list_on_1_july_counts_next_year :
    let e : Entity := ⟨some .central, .fundacao, [(⟨2024, 7, 1⟩, true)]⟩
    inGovSector 2024 e = false ∧ inGovSector 2025 e = true := by decide

/-! ## Anexo, art. 8 — macroeconomic forecasts -/

inductive Scenario | mostProbable | morePrudent | other
  deriving DecidableEq

structure ProgrammingDoc where
  scenario : Scenario
  scenarioAndAssumptions : Bool
  comparisonWithLastGovForecast : Bool
  /-- n.º 2 b): the revisions since that forecast are explained, or there are none. -/
  revisionsExplained : Bool
  comparisonWithOtherForecasts : Bool
  /-- n.º 2 c): the significant differences from the other forecasts are justified, or there are
  none. -/
  significantDifferencesJustified : Bool
  sensitivityAnalysis : Bool
  statesCfpAppraisal : Bool

/-- Source: Lei 151/2015 [anexo] art. 8 n.º 1, n.º 2 e n.º 5 (vigor 2022-04-29). A programming document meets the scenario and content requirements. -/
def docCompliant (d : ProgrammingDoc) : Bool :=
  d.scenario != .other && d.scenarioAndAssumptions && d.comparisonWithLastGovForecast &&
    d.revisionsExplained && d.comparisonWithOtherForecasts && d.significantDifferencesJustified &&
    d.sensitivityAnalysis && d.statesCfpAppraisal

/-- Longest run of consecutive `true` values. -/
def longestRun (l : List Bool) : Nat :=
  (l.foldl (fun (p : Nat × Nat) b => if b then (p.1 + 1, max p.2 (p.1 + 1)) else (0, p.2)) (0, 0)).2

/-- Source: Lei 151/2015 [anexo] art. 8 n.º 4 (vigor 2022-04-29). The Government must act when the CFP finds a significant discrepancy for at least four consecutive years. -/
def mustTakeMeasures (significantDiscrepancyByYear : List Bool) : Bool :=
  decide (4 ≤ longestRun significantDiscrepancyByYear)

theorem art8_no_duty_without_four_in_a_row :
    mustTakeMeasures [true, true, true, false, true, true, true] = false ∧
    mustTakeMeasures [false, true, true, true, true] = true := by decide

/-! ## Anexo, art. 17 — specification -/

structure Appropriation where
  confidentialOrSecret : Bool
  specialLegalRegime : Bool
  nationalSecurity : Bool
  authorizedByArOnGovProposal : Bool

/-- Source: Lei 151/2015 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Confidential or secret appropriations are null unless a special regime justified by national security is authorized by the AR on the Government's proposal. -/
def appropriationNull (a : Appropriation) : Bool :=
  a.confidentialOrSecret && !(a.specialLegalRegime && a.nationalSecurity && a.authorizedByArOnGovProposal)

/-- Source: Lei 151/2015 [anexo] art. 17 n.º 4 (vigor 1900-01-01). The classifier-code diploma is due within one year of the approving law's entry into force. -/
def classifierDiplomaOnTime (C : Cal) (entry act : Date) : Bool := onTime C (addYears entry 1) act

/-! ## Anexo, art. 20 — structural balance rule (milli-percent of GDP) -/

/-- Source: Lei 151/2015 [anexo] art. 20 n.º 3 e n.º 5 (vigor 1900-01-01). Lowest admissible medium-term objective: a structural deficit of 0,5 % of GDP, or 1 % when debt is significantly below 60 % and risks are low. -/
def mtoFloor (debtRatio : Rate) (significantlyBelow60 lowRisks : Bool) : Int :=
  if debtRatio < 60000 && significantlyBelow60 && lowRisks then -1000 else -500

/-- Source: Lei 151/2015 [anexo] art. 20 n.º 8 (vigor 1900-01-01). The expenditure aggregate excludes interest, EU programmes and non-discretionary unemployment-benefit changes. -/
def expenditureAggregate (total interest euProgrammes nonDiscUnemployment : Cents) : Cents :=
  total - interest - euProgrammes - nonDiscUnemployment

structure Art20Year where
  sb : Int
  sbPrev : Int
  mto : Int
  expGrowth : Rate
  refGrowth : Rate
  /-- Part of the excess growth offset by revenue increases imposed by law (n.º 9), same unit. -/
  legislatedRevenueOffset : Rate
  discRevenueCut : Cents
  expenditureCut : Cents
  discRevenueRaise : Cents

/-- Source: Lei 151/2015 [anexo] art. 20 n.º 6 e n.º 9 (vigor 1900-01-01). Expenditure benchmark: growth not above the reference rate, unless the excess is fully offset by legislated revenue. -/
def expenditureRuleOK (x : Art20Year) : Bool :=
  decide (x.expGrowth ≤ x.refGrowth) || decide (x.expGrowth - x.refGrowth ≤ x.legislatedRevenueOffset)

/-- Source: Lei 151/2015 [anexo] art. 20 n.º 3, n.º 6 e n.º 7 (vigor 1900-01-01). Compliance: the structural balance reaches the MTO, or the year meets the 0,5 % adjustment, the expenditure benchmark and revenue-cut compensation. -/
def art20Complies (x : Art20Year) : Bool :=
  decide (x.sb ≥ x.mto) ||
    (decide (x.sb - x.sbPrev ≥ 500) && expenditureRuleOK x &&
      decide (x.discRevenueCut ≤ x.expenditureCut + x.discRevenueRaise))

/-- The 1 % relaxation is never available at or above 60 % of GDP, and the floor is always 0,5 % or 1 %. -/
theorem mtoFloor_cases (d : Rate) (s r : Bool) :
    (60000 ≤ d → mtoFloor d s r = -500) ∧ (mtoFloor d s r = -500 ∨ mtoFloor d s r = -1000) := by
  unfold mtoFloor
  constructor
  · intro h
    have : decide (d < 60000) = false := by simp; omega
    simp [this]
  · split <;> simp

/-! ## Anexo, art. 22 — significant deviation -/

/-- Source: Lei 151/2015 [anexo] art. 22 n.º 3 a) (vigor 2020-08-23). Structural-balance deviation of at least 0,5 % in one year or 0,25 % on average over two consecutive years. -/
def critA (devPrev devCur : Int) : Bool := decide (devCur ≥ 500) || decide (devPrev + devCur ≥ 500)

/-- Source: Lei 151/2015 [anexo] art. 22 n.º 3 b) (vigor 2020-08-23). Negative expenditure contribution of at least 0,5 % in one year or cumulatively over two consecutive years. -/
def critB (contribPrev contribCur : Int) : Bool :=
  decide (contribCur ≥ 500) || decide (contribPrev + contribCur ≥ 500)

structure Art22Facts where
  devPrev : Int
  devCur : Int
  contribPrev : Int
  contribCur : Int
  mtoExceeded : Bool
  plansDoNotRiskMto : Bool
  /-- n.º 5 conditions: exceptional event (art. 24) or structural reform, without risk to sustainability. -/
  waiverConditions : Bool
  governmentWaives : Bool

/-- Source: Lei 151/2015 [anexo] art. 22 n.º 3, n.º 4 e n.º 5 (vigor 2020-08-23). Whether a deviation is significant. -/
def deviationSignificant (f : Art22Facts) : Bool :=
  (critA f.devPrev f.devCur || (critB f.contribPrev f.contribCur && !(f.mtoExceeded && f.plansDoNotRiskMto))) &&
    !(f.waiverConditions && f.governmentWaives)

/-- Source: Lei 151/2015 [anexo] art. 22 n.º 7 e n.º 8 (vigor 2020-08-23). Recognition (Government after consulting the CFP, or EU Council recommendation) activates art. 23. -/
def correctionActivated (govInitiative cfpConsulted councilRecommendation : Bool) : Bool :=
  (govInitiative && cfpConsulted) || councilRecommendation

/-- The two-year arm makes a deviation significant although neither year reaches 0,5 % (e.g. 0,3 % twice). -/
theorem twoYearArm_small_deviation : critA 300 300 = true ∧ critA 0 300 = false := by decide

/-! ## Anexo, art. 23 — correction mechanism -/

/-- Source: Lei 151/2015 [anexo] art. 23 n.º 1 (vigor 2020-08-23). The correction plan is presented to the AR within 30 days of recognition. -/
def correctionPlanOnTime (C : Cal) (recognition presentation : Date) : Bool :=
  withinDays C recognition 30 presentation

/-- Source: Lei 151/2015 [anexo] art. 23 n.ºs 2 and 3 (vigor 2020-08-23). First-year correction: at
least two thirds of the deviation, at least 0,5 % of GDP, and not below the art. 25 adjustment.

With `exceptional` (art. 24, recognised), only the art. 25 adjustment is still required in the first
year: n.º 3 says «em qualquer caso». -/
def correctionOK (dev art25Adjustment c : Int) (exceptional : Bool) : Bool :=
  decide (c ≥ art25Adjustment) &&
    (exceptional || (decide (3 * c ≥ 2 * dev) && decide (c ≥ 500)))

/-- Source: Lei 151/2015 [anexo] art. 23 n.º 2 (vigor 2020-08-23). Deadline for the first-year correction: end of the year after recognition. -/
def correctionDeadline (recognition : Date) : Date := ⟨recognition.y + 1, 12, 31⟩

/-- Source: Lei 151/2015 [anexo] art. 23 n.º 2 (vigor 2020-08-23). What is left to correct after
the first year. Exceptional circumstances give more time for it (`remainderDeadline`), and do not
waive it. -/
def remainder (dev c : Int) : Int := max 0 (dev - c)

/-- Source: Lei 151/2015 [anexo] art. 23 n.º 2 (vigor 2020-08-23). The remainder is corrected in the
year after that of the first correction.

Source: Lei 151/2015 [anexo] art. 24 n.º 4 (vigor 1900-01-01). With exceptional circumstances, the
whole correction takes at most four budget years, counted here after the year of the recognition. -/
def remainderDeadline (recognition : Date) (exceptional : Bool) : Date :=
  ⟨recognition.y + (if exceptional then 4 else 2), 12, 31⟩

/-- A deviation of 1,5 % of GDP recognised in 2024. As a rule, 1 % is due by the end of 2025 and
the rest by the end of 2026. In a recession recognised under art. 24, 0,2 % is enough in 2025,
unless art. 25 requires more (0,9 % in the example), and all of it is due by the end of 2028. -/
example :
    correctionOK 1500 0 200 false = false ∧ correctionOK 1500 0 1000 false = true ∧
    remainder 1500 1000 = 500 ∧ remainderDeadline ⟨2024, 5, 10⟩ false = ⟨2026, 12, 31⟩ ∧
    correctionOK 1500 0 200 true = true ∧ correctionOK 1500 900 200 true = false ∧
    remainder 1500 200 = 1300 ∧
    remainderDeadline ⟨2024, 5, 10⟩ true = ⟨2028, 12, 31⟩ := by
  decide

/-- Source: Lei 151/2015 [anexo] art. 23 n.º 5 e n.º 6 (vigor 2020-08-23). The plan is preceded by the CFP opinion and contains its assessment and any justification for departing from it. -/
def planComplete (cfpOpinion cfpAssessmentIncluded departs justified : Bool) : Bool :=
  cfpOpinion && cfpAssessmentIncluded && (!departs || justified)

/-- For any deviation up to 0,75 % the 0,5 % floor, not the two-thirds rule, binds. -/
theorem floor_binds_up_to_075 (dev : Int) (h : dev ≤ 750) :
    correctionOK dev 0 500 false = true := by
  simp [correctionOK]; omega

/-- Below 0,5 % of GDP the required correction exceeds the deviation itself (nothing is left for the next year). -/
theorem correction_exceeds_small_deviation (dev a c : Int) (h : dev < 500)
    (hc : correctionOK dev a c false = true) : c > dev ∧ remainder dev c = 0 := by
  simp [correctionOK] at hc
  simp [remainder]
  omega

/-! ## Anexo, art. 25 — debt limit -/

/-- Source: Lei 151/2015 [anexo] art. 25 n.º 1 (vigor 1900-01-01). Duty to reduce debt arises only when the debt ratio exceeds 60 % of GDP. -/
def debtReductionDue (debtRatio : Rate) : Bool := decide (debtRatio > 60000)

/-- Source: Lei 151/2015 [anexo] art. 25 n.º 1 e n.º 4 (vigor 1900-01-01). Compliance: below the threshold, or the perimeter-corrected annual change reduces the debt by at least the EU benchmark. -/
def art25Complies (debtRatio change perimeterEffect requiredReduction : Int) : Bool :=
  !debtReductionDue debtRatio || decide (perimeterEffect - change ≥ requiredReduction)

/-! ## Anexo, art. 29 — borrowing limits and anticipated financing -/

/-- Source: Lei 151/2015 [anexo] art. 29 n.º 3 (vigor 1900-01-01). Anticipated financing allowed up to 50 % of next year's planned amortizations of funded debt. -/
def anticipationOK (amortNext f : Cents) : Bool := decide (0 ≤ f) && decide (2 * f ≤ amortNext)

/-- Source: Lei 151/2015 [anexo] art. 29 n.º 4 (vigor 1900-01-01). Next year's limit is reduced by the anticipated amount and may be increased by a new anticipation `g`. -/
def nextYearLimit (baseNext f g : Cents) : Cents := baseNext - f + g

/-- Anticipation is neutral over the two years: total authorized borrowing equals both base limits plus the new
anticipation `g`, itself capped at 50 % of the following year's amortizations. -/
theorem anticipation_neutral (base1 base2 f g amort3 : Int) (hg : anticipationOK amort3 g = true) :
    (base1 + f) + nextYearLimit base2 f g = base1 + base2 + g ∧ 2 * g ≤ amort3 := by
  unfold anticipationOK at hg
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hg
  exact ⟨by unfold nextYearLimit; omega, hg.2⟩

/-! ## Anexo, art. 32 to 39 — budget calendar -/

/-- Source: Lei 151/2015 [anexo] art. 32 n.º 1 e n.º 2 (vigor 2022-04-29). The medium-term budgetary framework (Stability Programme + Lei das Grandes Opções) covers the current year and the four following. -/
def mtfYears (current : Nat) : List Nat := List.range' current 5

/-- Source: Lei 151/2015 [anexo] art. 33 n.º 2 (vigor 1900-01-01). Stability Programme update: presented to the AR by 15 April, for the four following years. -/
def spOnTime (C : Cal) (y : Nat) (presentation : Date) : Bool := onTime C ⟨y, 4, 15⟩ presentation

/-- Source: Lei 151/2015 [anexo] art. 33 n.º 2 (vigor 1900-01-01). Years covered by the Stability Programme presented in year `y`. -/
def spYears (y : Nat) : List Nat := List.range' (y + 1) 4

/-- Source: Lei 151/2015 [anexo] art. 33 n.º 3 (vigor 1900-01-01). The AR appraises the Stability Programme within 10 days of its presentation. -/
def spAppraisalOnTime (C : Cal) (presentation appraisal : Date) : Bool :=
  withinDays C presentation 10 appraisal

/-- Presented on 15 April 2026: the ten days end on Saturday, 25 April, a holiday, and pass to
Monday, the 27th. -/
example :
    spAppraisalOnTime Law.Prazos.pt ⟨2026, 4, 15⟩ ⟨2026, 4, 27⟩ = true ∧
    spAppraisalOnTime Law.Prazos.pt ⟨2026, 4, 15⟩ ⟨2026, 4, 28⟩ = false := by
  decide +kernel

/-- Source: Lei 151/2015 [anexo] art. 33 n.º 6 (vigor 1900-01-01). The update is sent to the
European Commission by the end of April. -/
def spToCommissionOnTime (C : Cal) (y : Nat) (sent : Date) : Bool := onTime C ⟨y, 4, 30⟩ sent

/-- With the programme presented by 16 April (the 15th may pass to the 16th), the AR's 10 days end
before the end-of-April deadline, even if moved. The hypothesis fails only if 26 and 27 April are
both a Sunday or a holiday. -/
theorem sp_appraisal_before_commission (C : Cal) (y : Nat) (p : Date)
    (hp : p.toDays ≤ (⟨y, 4, 16⟩ : Date).toDays)
    (h : ccOpen C (⟨y, 4, 26⟩ : Date).toDays = true ∨ ccOpen C (⟨y, 4, 27⟩ : Date).toDays = true) :
    ccEnd C p.toDays 10 < (⟨y, 4, 30⟩ : Date).toDays := by
  have dias : (⟨y, 4, 26⟩ : Date).toDays = (⟨y, 4, 16⟩ : Date).toDays + 10 ∧
      (⟨y, 4, 27⟩ : Date).toDays = (⟨y, 4, 16⟩ : Date).toDays + 11 ∧
      (⟨y, 4, 30⟩ : Date).toDays = (⟨y, 4, 16⟩ : Date).toDays + 14 := by
    clear hp h
    refine ⟨?_, ?_, ?_⟩ <;> simp [Date.toDays] <;> omega
  obtain ⟨h26, h27, h30⟩ := dias
  have fim : ccEnd C p.toDays 10 =
      Law.Prazos.firstFrom (ccOpen C) Law.Prazos.W (p.toDays + 10) := rfl
  rw [h30, fim]
  rcases h with h | h
  · have := Law.Prazos.firstFrom_le_of (ccOpen C) Law.Prazos.W (p.toDays + 10) _ (by omega) h
    omega
  · have := Law.Prazos.firstFrom_le_of (ccOpen C) Law.Prazos.W (p.toDays + 10) _ (by omega) h
    omega

/-- The Stability Programme years are inside the medium-term framework of the same year. -/
theorem spYears_in_mtf (y k : Nat) (h : k ∈ spYears y) : k ∈ mtfYears y := by
  simp only [spYears, mtfYears, List.mem_range'_1] at *
  omega

/-- Source: Lei 151/2015 [anexo] art. 34 n.º 1 (vigor 1900-01-01). The Grandes Opções bill is presented by 15 April. -/
def goOnTime (C : Cal) (y : Nat) (presentation : Date) : Bool := onTime C ⟨y, 4, 15⟩ presentation

/-- Source: Lei 151/2015 [anexo] art. 34 n.º 3 (vigor 1900-01-01). The AR approves the Lei das Grandes Opções within 30 days of presentation. -/
def goApprovalOnTime (C : Cal) (presentation approval : Date) : Bool :=
  withinDays C presentation 30 approval

/-- Source: Lei 151/2015 [anexo] art. 35 n.º 2 e n.º 3 (vigor 2020-08-23). Expenditure limits are binding for the next economic year and indicative for the rest of the programming period. -/
def limitBinding (presentationYear limitYear : Nat) : Bool := limitYear == presentationYear + 1

/-- Source: Lei 151/2015 [anexo] art. 35 n.º 4 (vigor 2020-08-23). The social-security limit may be exceeded only by entitlement payments driven by the cyclical position. -/
def ssExcessAllowed (excess cyclicalEntitlementExcess : Cents) : Bool :=
  decide (excess ≤ 0) || decide (excess ≤ cyclicalEntitlementExcess)

inductive RaiseGround | mtoRedefinedByCommission | significantDeviation | art60Situation | art24Exceptional
  deriving DecidableEq

/-- Source: Lei 151/2015 [anexo] art. 35 n.º 6 e n.º 7 (vigor 2020-08-23). A binding limit may be raised only on a listed ground, or for revisions from EU financing or realised European funds. -/
def limitRaiseAllowed (binding : Bool) (grounds : List RaiseGround) (euFundingRevision : Bool) : Bool :=
  !binding || euFundingRevision || !grounds.isEmpty

structure Art39Facts where
  /-- Year in which the Budget for `year + 1` is prepared. -/
  year : Nat
  /-- Tomada de posse of the new Government, if any. -/
  posse : Option Date
  demittedOn1Oct : Bool
  legislatureEnd : Option Date

/-- Source: Lei 151/2015 [anexo] art. 39 n.º 1 (vigor 2022-04-29). The 10 October deadline does not apply: posse between 15 July and 30 September, Government demitted on 1 October, or legislature ending between 1 October and 31 December. -/
def art39Exception (f : Art39Facts) : Bool :=
  (match f.posse with
    | some p => decide (⟨f.year, 7, 15⟩ ≤ p) && decide (p ≤ ⟨f.year, 9, 30⟩)
    | none => false) ||
  f.demittedOn1Oct ||
  (match f.legislatureEnd with
    | some e => decide (⟨f.year, 10, 1⟩ ≤ e) && decide (e ≤ ⟨f.year, 12, 31⟩)
    | none => false)

/-- Source: Lei 151/2015 [anexo] art. 36 n.º 1 e art. 39 n.º 2 (vigor 2022-04-29). Whether the Budget bill presented on `submission` is on time: 10 October, or 90 days from posse under art. 39 (none running before posse). -/
def oeProposalOnTime (C : Cal) (f : Art39Facts) (submission : Date) : Bool :=
  if art39Exception f then
    match f.posse with
    | some p => withinDays C p 90 submission
    | none => true
  else onTime C ⟨f.year, 10, 10⟩ submission

/-- 10 October 2027 is a Sunday: the bill presented on Monday, the 11th, is on time. -/
example :
    oeProposalOnTime Law.Prazos.pt ⟨2027, none, false, none⟩ ⟨2027, 10, 11⟩ = true ∧
    oeProposalOnTime Law.Prazos.pt ⟨2027, none, false, none⟩ ⟨2027, 10, 12⟩ = false := by
  decide +kernel

/-- Source: Lei 151/2015 [anexo] art. 38 n.º 2 (vigor 2020-08-23). The Budget bill is voted within 50 days of its admission. -/
def oeVoteOnTime (C : Cal) (admission vote : Date) : Bool := withinDays C admission 50 vote

/-- Source: Lei 151/2015 [anexo] art. 39 n.º 3 (vigor 2022-04-29). Under art. 39 the bill must be preceded by the art. 32 documents. -/
def art39BillAdmissible (spPresented goPresented : Bool) : Bool := spPresented && goPresented

/-- Source: Lei 151/2015 [anexo] art. 39 n.º 4 (vigor 2022-04-29). After a late Budget, the
Grandes Opções for the subsequent year is due on 15 April or at the end of the 90-day period,
whichever is later. `year`, as in `Art39Facts.year`, is the one in which the late Budget, for
`year + 1`, should have been prepared; the Grandes Opções are those for `year + 2`.

The late Budget is taken as presented within the period of n.º 2, which n.º 4
requires. -/
def goAfterLateBudgetOnTime (C : Cal) (year : Nat) (posse act : Date) : Bool :=
  onTime C ⟨year + 1, 4, 15⟩ act || withinDays C posse 90 act

/-- Posse on 30 March 2022, with the Budget for 2022 still to present: the Grandes Opções for 2023
are due by 28 June 2022, 90 days after the posse. -/
example :
    goAfterLateBudgetOnTime Law.Prazos.pt 2021 ⟨2022, 3, 30⟩ ⟨2022, 6, 28⟩ = true ∧
    goAfterLateBudgetOnTime Law.Prazos.pt 2021 ⟨2022, 3, 30⟩ ⟨2022, 6, 29⟩ = false := by
  decide +kernel

/-- A posse anywhere in the art. 39 n.º 1 a) window gives a deadline strictly later than 10 October,
before any end is moved. -/
theorem art39_window_later_than_10_october (y : Nat) (p : Date) (hm : p.m ≤ 12) (hd : p.d ≤ 31)
    (h1 : (⟨y, 7, 15⟩ : Date) ≤ p) (h2 : p ≤ ⟨y, 9, 30⟩) :
    (⟨y, 10, 10⟩ : Date).toDays < p.toDays + 90 := by
  have h1' : y * 10000 + 7 * 100 + 15 ≤ p.y * 10000 + p.m * 100 + p.d := h1
  have h2' : p.y * 10000 + p.m * 100 + p.d ≤ y * 10000 + 9 * 100 + 30 := h2
  have hy : p.y = y := by omega
  have hm' : 7 ≤ p.m ∧ p.m ≤ 9 := by omega
  simp only [Date.toDays]
  rw [hy]
  rcases (by omega : p.m = 7 ∨ p.m = 8 ∨ p.m = 9) with h | h | h <;> simp [h] <;> omega

/-- With posse on 30 September, the latest admissible vote (90 days to submit, admission the same day, 50 days to
vote) falls after 1 January of the budget year, even if no end is moved. -/
theorem art39_vote_after_new_year (y : Nat) :
    (⟨y + 1, 1, 1⟩ : Date).toDays < (⟨y, 9, 30⟩ : Date).toDays + 90 + 50 := by
  simp [Date.toDays]

/-! ## Anexo, art. 48 — programme managers -/

/-- Source: Lei 151/2015 [anexo] art. 48 n.º 4 (vigor 1900-01-01). The managing entity's legal regime is due within 180 days of the approving law's entry into force. -/
def managerRegimeOnTime (C : Cal) (entry act : Date) : Bool := withinDays C entry 180 act

/-! ## Anexo, art. 65, 66, 71, 75, 75-A — accounts and political control -/

structure AccountsDelivery where
  date : Date
  toFinanceMinister : Bool
  toSupervisingMinister : Bool
  toCourtOfAuditors : Bool
  managementReport : Bool
  statements : Bool
  otherLegalDocs : Bool

/-- Source: Lei 151/2015 [anexo] art. 65 n.º 1 e n.º 2 (vigor 1900-01-01). ECE and public entities deliver their accounts by 31 March of the following year, to three recipients, with the listed documents. -/
def accountsCompliant (C : Cal) (accountsYear : Nat) (a : AccountsDelivery) : Bool :=
  onTime C ⟨accountsYear + 1, 3, 31⟩ a.date && a.toFinanceMinister && a.toSupervisingMinister &&
    a.toCourtOfAuditors && a.managementReport && a.statements && a.otherLegalDocs

/-- Source: Lei 151/2015 [anexo] art. 66 n.º 1 e n.º 4 (vigor 1900-01-01). The Conta Geral do Estado is submitted to the AR (and to the Court of Auditors) by 15 May of the following year. -/
def cgeOnTime (C : Cal) (accountsYear : Nat) (submission : Date) : Bool :=
  onTime C ⟨accountsYear + 1, 5, 15⟩ submission

/-- Source: Lei 151/2015 [anexo] art. 66 n.º 5 e n.º 6 (vigor 1900-01-01). The Court of Auditors' opinion and certification are due by 30 September of the following year. -/
def courtOpinionOnTime (C : Cal) (accountsYear : Nat) (act : Date) : Bool :=
  onTime C ⟨accountsYear + 1, 9, 30⟩ act

/-- Source: Lei 151/2015 [anexo] art. 71 n.º 3 (vigor 1900-01-01). Each year the AR orders at least two audits from the Government and asks the Court for audits of two SCI bodies. -/
def auditsMinimumMet (govAudits sciAudits : Nat) : Bool := decide (2 ≤ govAudits) && decide (2 ≤ sciAudits)

/-- Source: Lei 151/2015 [anexo] art. 71 n.º 4 (vigor 1900-01-01). Audit results are sent within
one year. `extendedTo`: months of the whole period after an extension, which needs duly justified
reasons and goes up to 18. -/
def auditResultsOnTime (C : Cal) (request : Date) (extendedTo : Option Nat) (justified : Bool)
    (sent : Date) : Bool :=
  let months := match extendedTo with
    | some n => if justified then max 12 (min n 18) else 12
    | none => 12
  onTime C (addMonths request months) sent

/-- Request of 10 March 2025: an extension to 15 months ends on 10 June 2026, a holiday, and
passes to the 11th. -/
example :
    auditResultsOnTime Law.Prazos.pt ⟨2025, 3, 10⟩ none true ⟨2026, 3, 11⟩ = false ∧
    auditResultsOnTime Law.Prazos.pt ⟨2025, 3, 10⟩ (some 15) true ⟨2026, 6, 11⟩ = true ∧
    auditResultsOnTime Law.Prazos.pt ⟨2025, 3, 10⟩ (some 15) true ⟨2026, 6, 12⟩ = false := by
  decide +kernel

/-- Source: Lei 151/2015 [anexo] art. 71 n.º 5 (vigor 1900-01-01). The Government answers AR recommendations on those audits within 60 days. -/
def recommendationAnswerOnTime (C : Cal) (recommendation answer : Date) : Bool :=
  withinDays C recommendation 60 answer

inductive Item75 | a | b | c | d | e | f | g | h | i | j | k
  deriving DecidableEq, Repr

inductive Freq | monthly | quarterly | annualBy31Aug
  deriving DecidableEq, Repr

/-- Source: Lei 151/2015 [anexo] art. 75 n.º 2 (vigor 2020-08-23). Reporting frequency: a), b), d) monthly; j) by 31 August; the others quarterly. -/
def freq75 : Item75 → Freq
  | .a | .b | .d => .monthly
  | .j => .annualBy31Aug
  | _ => .quarterly

/-- Source: Lei 151/2015 [anexo] art. 75 n.º 2 (vigor 2020-08-23). Sending deadline: 60 days after the period reported on (j: 31 August of the year). -/
def report75OnTime (C : Cal) (item : Item75) (periodEnd sent : Date) : Bool :=
  match freq75 item with
  | .annualBy31Aug => onTime C ⟨periodEnd.y, 8, 31⟩ sent
  | _ => withinDays C periodEnd 60 sent

/-- Source: Lei 151/2015 [anexo] art. 75 n.º 1 k) (vigor 2020-08-23). Structuring multi-year investments reported when worth more than 0,01 % of general government expenditure. -/
def investmentReported (value ggExpenditure : Cents) : Bool := decide (value * 10000 > ggExpenditure)

/-- Source: Lei 151/2015 [anexo] art. 75 n.º 4 (vigor 2020-08-23). Supplementary information requested by the AR within at most 60 days. -/
def supplementaryInfoOnTime (C : Cal) (request answer : Date) : Bool :=
  withinDays C request 60 answer

/-- Source: Lei 151/2015 [anexo] art. 75-A n.º 3 (vigor 2020-08-23). UTAO analyses per parliamentary group of `g` among `n` deputies; reading A: «até um quinto» inclusive, b) before c). -/
def analysesA (g n : Nat) : Nat :=
  if g ≤ 10 then 1 else if 5 * g ≤ n then 2 else 2 + 5 * g / n

/-- Source: Lei 151/2015 [anexo] art. 75-A n.º 3 (vigor 2020-08-23). Reading B: exactly one fifth falls under c) «Um quinto ou mais». -/
def analysesB (g n : Nat) : Nat :=
  if g ≤ 10 then 1 else if 5 * g < n then 2 else 2 + 5 * g / n

/-- Finding that depends on the reading: if «Até um quinto» includes exactly one fifth, b) and c)
overlap there, and only there do the two readings differ. No defect if b) is less than one fifth. -/
theorem analyses_readings_differ_iff (g n : Nat) :
    analysesA g n ≠ analysesB g n ↔ (10 < g ∧ 5 * g = n) := by
  unfold analysesA analysesB
  constructor
  · intro h
    by_cases hg : g ≤ 10
    · simp [hg] at h
    · by_cases he : 5 * g = n
      · exact ⟨by omega, he⟩
      · have h1 : (5 * g ≤ n) = (5 * g < n) := propext ⟨fun x => by omega, fun x => by omega⟩
        simp [hg, h1] at h
  · rintro ⟨hg, he⟩
    have hg' : ¬ g ≤ 10 := by omega
    have hn : 0 < n := by omega
    simp [hg', he]
    omega

/-- Under reading A a larger group never gets fewer analyses. -/
theorem analysesA_mono (g g' n : Nat) (h : g ≤ g') : analysesA g n ≤ analysesA g' n := by
  have hd : 5 * g / n ≤ 5 * g' / n := Nat.div_le_div_right (by omega)
  unfold analysesA
  generalize 5 * g / n = a at *
  generalize 5 * g' / n = b at *
  split <;> split <;> (try split) <;> (try split) <;> omega

end Law.Acts.Lei_151_2015.P007
