import Law.Common

/-!
# DL 10/2023 (execução do Orçamento do Estado para 2023), batch 026

## Articles formalized
* [decreto] 45: four economic years for contracts executed in up to 36 months (n.º 1); value limit raised to
  500 000 € for contracts with the same object as one in force in 2022, with the 7 / 5 / 4 % price ceilings, award
  criterion and procedure requirements (n.º 2); sectoral competence (n.º 3, 4, 7); 30-day finance authorisation up to
  10 000 000 € (n.º 6); single authorisation unless an uncovered reprogramming (n.º 8); sectoral-only reprogramming
  (n.º 9); scope (n.º 11); 15 November deadline (n.º 13); halt when the DGO database is not updated (n.º 14).
* [decreto] 46: five economic years; 1 000 000 € per following year with national counterpart ≤ 200 000 € per year,
  or no value limit with national counterpart ≤ 20 % of the global amount; publication above 1 000 000 €.
* [decreto] 47: five years and no value limit for FEDER/FSE/FC/FTJ grants with approved application and non-eligible
  part ≤ 15 %, within the national-counterpart cap (a parameter), limited for the current year by the initial budget
  (n.º 2), fallback to art. 46 (n.º 3), only a) and b) until the dispatch is published (n.º 4); publication (n.º 8);
  scope (n.º 9).
* [decreto] 48: no value limit for recurring expenditure meeting a) to e); health rubric (n.º 2); publication above
  500 000 € (n.º 3).
* [decreto] 49: the n.º 1 categories fully dispensed from art. 64 of Lei 2/2020; n.º 2 and n.º 3 dispensations from its
  n.º 2 (4 % price ceiling over 2022); tacit approval after 45 working days (n.º 5); delegation (n.º 6); 20 000 €
  increase exception (n.º 7); entities without a reference (n.º 8); n.º 9 exemption.
* [decreto] 50: 10 consecutive days (or 30 for a plan request) after which impossibility is deemed demonstrated
  (n.º 3, 5); 10-day communication to JurisAPP (n.º 4); exclusions from art. 40 of the Budget Law (n.º 6, 8, 9, 10).
* [decreto] 54: consigned revenues (n.º 1, 3), local use of consular revenue (n.º 4, 5) and local exchange rate
  (n.º 6) above a 50 % loss.
* [decreto] 77: 15-year horizon and 12 000 € annual cap per entity excluding space (n.º 4); DGTF opinion dispensed
  under the unit-price limit (n.º 5, 6; the limit of art. 115 n.º 3 a) is a parameter).
* [decreto] 78: quarterly transfer of 2 513 111,25 € at the end of each quarter (n.º 1); six-month settlement
  (n.º 2).
* [decreto] 80: charges payable by 5 January of the following year (n.º 1); payment issue by 31 December, reissues
  with value date up to 5 January (n.º 2); revenue collection up to 5 January counted in the year (n.º 3).
* [decreto] 85: IGCP prior review above 500 000 € or when the year's cumulative borrowing exceeds 1 250 000 €, except
  DGTF financing quoted by the IGCP.
* [decreto] 86, 88: quarterly / monthly reports by day 10 of the following month; n.º 3 prior authorisation (art. 88).
* [decreto] 90: 15 September and 2 December communications; IGCP authorisation for amounts outside the IGCP (n.º 3);
  head-of-entity competence (n.º 8).
* [decreto] 91: exempted entities (n.º 4, 13), IGCP dispensation up to two years (n.º 5), reporting kept (n.º 7),
  delivery of income by the end of the following month (n.º 8), the 2023 account-opening window and central salary
  payment (n.º 13, 14), breach by missing or incorrect reporting (n.º 3).
* [decreto] 92: credit-card payments only with the «Tesouro Português» card (n.º 1), IGCP one-month deadline (n.º 5).
* [decreto] 96: monthly registration by day 10 (n.º 1), dispensation of the available-funds map but not of arrears
  (n.º 2), compiled information by day 15 (n.º 4).
* [decreto] 97: SIGO by the 3rd working day (5th in the first-semester transitional regime), quarterly report by day
  30, quarterly trial balance by the end of the following month.

## Modelling choices and readings
* Money in cents; percentages exact by cross-multiplication (no rounding rule in the text).
* Judgment facts, authorisations and membership in named lists are `Bool` inputs or enumerations.
* External values (DL 197/99 art. 22 base limits, the art. 47 n.º 1 c) cap, the art. 115 n.º 3 a) unit-price limit,
  working-day calendars) are parameters; nothing about those texts is asserted.
* Calendar-day periods use `Date.addDays`; a period of k days from D ends on D + k (start day excluded). Working-day
  periods (art. 49 n.º 5, art. 97) take the elapsed count or the n-th working day as an input.
* Month periods (art. 78 n.º 2, art. 92 n.º 5) use `addMonths`, clamping the day to the end of the target month.
* 45 n.º 2 a): "não exceda, em 7 %" read as base price ≤ 107 % of the 2022 annualised price.
* 47 n.º 4: before the dispatch, c) and therefore its n.º 2 budget limit are not applied
  (`art47_before_dispatch_budget_irrelevant`).
* 48 n.º 1 b): "não exceda 7 % da execução" literally caps the average at 7 % of the 2022 execution; the purposive
  reading is "não exceda em 7 %" (≤ 107 %). Both are encoded; `art48b_readings_differ`.
* 85 n.º 2: an operation is caught when it takes the year's cumulative borrowing above 1 250 000 €.
* 97 n.º 3: the transitional regime is applied to months reported up to June (reading of "até ao final do primeiro
  semestre").
* 50 n.º 4: the 10 days are counted from the contracting (the text gives no trigger).

## Findings
* 48 n.º 1 c): «um perfil interanual homogéneo em que a despesa anualizada em cada um dos anos não
  ultrapasse 20 % da despesa média anualizada». Only the drafting error is claimed: as written, no
  year may exceed a fifth of the average, which only a null expenditure meets
  (`art48c_literal_forces_zero`). That art. 48 could never apply to a real charge is not claimed:
  the «perfil interanual homogéneo» shows that the limit is a deviation of 20 % from the average,
  which a real charge can meet (`art48c_purposive_satisfiable`). DL 53/2022 art. 47 n.º 1 c) and
  DL 17/2024 art. 47 n.º 1 c) have the same words.

## Notes (not findings)
* 48 n.º 2 adds the health rubric "à alínea a)"; the rubric list is in alínea e). Read as e) (`art48Rubric`).
* 45 n.º 2 a) gives ceilings only up to 36 months: no 500 000 € regime above it (`art45_no_ceiling_above_36_months`).
* 46 n.º 2: under route a) no following year exceeds 1 000 000 €, so publication arises only under route b)
  (`art46_publication_only_via_route_b`).
* 85: once the year's cumulative exceeds 1 250 000 €, every further operation needs review
  (`art85_every_op_after_cumulative_threshold`).
* 97: the quarterly report (day 30) is never due after the quarterly trial balance (end of month)
  (`art97_report_not_after_balancete`).

## Left out
* Pure competence/procedure: art. 45 n.º 5, 10, 12; art. 47 n.º 5-7; art. 50 n.º 1-2, 7; art. 54
  n.º 2, 7-9; art. 77 n.º 1-3; art. 86 a); art. 88 n.º 1 a), 2; art. 90 n.º 1, 4-7, 9; art. 91 n.º 6, 9-12; art. 92
  n.º 2-4, 6-7; art. 96 n.º 3; art. 97 n.º 1, 5, 7. Art. 49 n.º 4, 10 are permissions without a decidable condition.
-/

namespace Law.Acts.DL_10_2023.P026

open Law

/-! ## Date helpers -/

/-- Day `d` of the month after `(y, m)`. -/
def dayOfFollowingMonth (y m d : Nat) : Date :=
  if m = 12 then ⟨y + 1, 1, d⟩ else ⟨y, m + 1, d⟩

/-- Last day of the month after `(y, m)`. -/
def endOfFollowingMonth (y m : Nat) : Date :=
  if m = 12 then ⟨y + 1, 1, Date.daysInMonth (y + 1) 1⟩ else ⟨y, m + 1, Date.daysInMonth y (m + 1)⟩

/-- `k` months after `t`, day clamped to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 45 -/

/-- Source: DL 10/2023 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Time limit of DL 197/99 art. 22 n.º 1 b) widened to
four economic years for contracts executed in up to 36 months; otherwise the base limit applies (`none`). -/
def art45TimeLimit (execMonths : Nat) : Option Nat := if execMonths ≤ 36 then some 4 else none

/-- Source: DL 10/2023 [decreto] art. 45 n.º 2 a) (vigor 1900-01-01). Ceiling on the annualised base price over the 2022
annualised contract price: 7 % (36 months), 5 % (24 to < 36), 4 % (< 24); none above 36 months. -/
def art45PriceCeiling (execMonths : Nat) : Option Rate :=
  if execMonths = 36 then some 7000
  else if 24 ≤ execMonths ∧ execMonths < 36 then some 5000
  else if execMonths < 24 then some 4000
  else none

/-- Source: DL 10/2023 [decreto] art. 45 n.º 2 (vigor 1900-01-01). Value limit raised to 500 000 € for contracts with the
same object as one in force in 2022, if the price ceiling (a)), award criterion (b)) and procedure (c)) are met. -/
def art45RaisedLimitApplies (execMonths : Nat) (basePrice price2022 : Cents)
    (sameObjectAs2022 awardCriterionOk procedureOk : Bool) : Bool :=
  sameObjectAs2022 && awardCriterionOk && procedureOk &&
    match art45PriceCeiling execMonths with
    | some r => decide (basePrice * 100000 ≤ price2022 * (100000 + r))
    | none => false

/-- Source: DL 10/2023 [decreto] art. 45 n.º 2 (vigor 1900-01-01). The raised value limit, in cents (500 000 €). -/
def art45RaisedLimit : Cents := 50000000

theorem art45_no_ceiling_above_36_months (m : Nat) (h : 36 < m) (p q : Cents) (a b c : Bool) :
    art45RaisedLimitApplies m p q a b c = false := by
  have : art45PriceCeiling m = none := by
    unfold art45PriceCeiling
    rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]
  simp [art45RaisedLimitApplies, this]

/-- Who authorises multi-year charges under art. 45 n.º 3, 4, 7. -/
inductive Art45Authority | sectoral | financeAndSectoral
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 45 n.º 3 (vigor 1900-01-01). Sectoral competence (with delegation) for services
without arrears when at least 50 % is financed by non-reimbursable European or international funds; also n.º 4
(SEE companies under Lei 8/2012) and n.º 7 (DL 54/2022 measures, no arrears). Otherwise the general rule. -/
def art45Authority (noArrears : Bool) (euShare : Rate) (seeCompanyUnderLei8 dl54Measure : Bool) : Art45Authority :=
  if (noArrears && decide (50000 ≤ euShare)) || seeCompanyUnderLei8 || (dl54Measure && noArrears) then .sectoral
  else .financeAndSectoral

/-- Source: DL 10/2023 [decreto] art. 45 n.º 6 (vigor 1900-01-01). Finance authorisations up to 10 000 000 €, mostly EU
funded or recurring services with the same object as the previous year's, complete file: due 30 days after entry at
the DGO; `none` outside the rule. -/
def art45n6Deadline (amount : Cents) (euMajorityOrRecurring complete : Bool) (entry : Date) : Option Date :=
  if decide (amount ≤ 1000000000) && euMajorityOrRecurring && complete then some (entry.addDays 30) else none

/-- Source: DL 10/2023 [decreto] art. 45 n.º 8 (vigor 1900-01-01). A single authorisation; a new one only for a
reprogramming not covered by the previous authorisation. -/
def art45n8NewAuthorisationNeeded (reprogrammed coveredByPrevious : Bool) : Bool := reprogrammed && !coveredByPrevious

/-- Source: DL 10/2023 [decreto] art. 45 n.º 9 (vigor 1900-01-01). Reprogramming of charges authorised under DL 197/99
art. 22 n.º 1 needs only the sectoral minister if it widens the period, keeps the authorised total and execution term,
and the extension is at most one economic year. -/
def art45n9SectoralOnly (newTotal authTotal : Cents) (newTermMonths authTermMonths extensionYears : Nat) : Bool :=
  decide (newTotal ≤ authTotal) && decide (newTermMonths ≤ authTermMonths) && decide (extensionYears ≤ 1)

/-- Source: DL 10/2023 [decreto] art. 45 n.º 11 (vigor 1900-01-01). The article applies to central administration and
Social Security entities. -/
def art45InScope (centralAdmin socialSecurity : Bool) : Bool := centralAdmin || socialSecurity

/-- Source: DL 10/2023 [decreto] art. 45 n.º 13 (vigor 1900-01-01). Files needing finance authorisation with spending in
the current year `y` must reach the MF by 15 November. -/
def art45n13Timely (y : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨y, 11, 15⟩)

/-- Source: DL 10/2023 [decreto] art. 45 n.º 14 (vigor 1900-01-01). The file may be halted if the DGO central database
is not duly updated. -/
def art45n14MayHalt (dbUpdated : Bool) : Bool := !dbUpdated

/-! ## Art. 46 -/

/-- Source: DL 10/2023 [decreto] art. 46 n.º 1 (vigor 1900-01-01). For contracts mostly financed by European/
international grants with approved application (five economic years): a) every following year ≤ 1 000 000 € with
national counterpart ≤ 200 000 € each year, or b) national counterpart ≤ 20 % of the global amount. -/
def art46ValueOk (annualAmounts annualNational : List Cents) (nationalTotal total : Cents) : Bool :=
  (annualAmounts.all (fun a => decide (a ≤ 100000000)) && annualNational.all (fun n => decide (n ≤ 20000000))) ||
    decide (nationalTotal * 100 ≤ total * 20)

/-- Source: DL 10/2023 [decreto] art. 46 n.º 1 (vigor 1900-01-01). Eligibility: majority grant financing (share in
milli-percent, > 50 %) and approved application; time limit then five economic years. -/
def art46Eligible (grantShare : Rate) (approved : Bool) : Bool := decide (50000 < grantShare) && approved

/-- Source: DL 10/2023 [decreto] art. 46 n.º 1 (vigor 1900-01-01). Time limit widened to five economic years. -/
def art46TimeLimitYears : Nat := 5

/-- Source: DL 10/2023 [decreto] art. 46 n.º 2 (vigor 1900-01-01). Publication in the DR when some following year
exceeds 1 000 000 € (same threshold in art. 47 n.º 8). -/
def art46PublicationRequired (annualAmounts : List Cents) : Bool :=
  annualAmounts.any fun a => decide (100000000 < a)

theorem art46_publication_only_via_route_b (as ns : List Cents) (nt t : Cents)
    (hok : art46ValueOk as ns nt t = true) (hp : art46PublicationRequired as = true) :
    nt * 100 ≤ t * 20 := by
  unfold art46ValueOk at hok
  unfold art46PublicationRequired at hp
  simp only [List.any_eq_true, decide_eq_true_eq] at hp
  obtain ⟨a, ha, hgt⟩ := hp
  simp only [Bool.or_eq_true, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at hok
  rcases hok with ⟨h1, _⟩ | h2
  · exact absurd (Int.lt_of_lt_of_le hgt (h1 a ha)) (Int.lt_irrefl _)
  · exact h2

/-! ## Art. 47 -/

/-- The funds of art. 47 n.º 1 a). -/
inductive Fund | feder | fse | fc | ftj | otherFund
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 47 n.º 1 (vigor 1900-01-01). Five years and no value limit when: a) FEDER/FSE/FC/
FTJ grant; b) approved application with non-eligible part ≤ 15 % of the project; c) national counterpart within the
annual cap (parameter), which for the current year is limited by the initial budget (n.º 2). Until the dispatch is
published only a) and b) apply (n.º 4). Not for EPR (n.º 9). Otherwise art. 46 applies (n.º 3). -/
def art47Applies (f : Fund) (approved : Bool) (nonEligible projectTotal : Cents) (dispatchPublished : Bool)
    (nationalWithinCap : Bool) (nationalThisYear initialBudget : Cents) (centralAdmin isEPR : Bool) : Bool :=
  f != .otherFund && approved && decide (nonEligible * 100 ≤ projectTotal * 15) &&
    (!dispatchPublished || (nationalWithinCap && decide (nationalThisYear ≤ initialBudget))) &&
    centralAdmin && !isEPR

/-- Source: DL 10/2023 [decreto] art. 47 n.º 8 (vigor 1900-01-01). Publication above 1 000 000 € in some following
year. -/
def art47PublicationRequired (annualAmounts : List Cents) : Bool := art46PublicationRequired annualAmounts

/-- n.º 3: with the dispatch published, exceeding the initial budget sends the charge to art. 46. -/
theorem art47_over_initial_budget_falls_back (f : Fund) (a : Bool) (ne pt : Cents) (w : Bool) (n ib : Cents)
    (c e : Bool) (h : ib < n) : art47Applies f a ne pt true w n ib c e = false := by
  have : decide (n ≤ ib) = false := decide_eq_false (Int.not_le.mpr h)
  simp [art47Applies, this]

/-- n.º 4: before the dispatch, neither the cap nor the initial budget matters. -/
theorem art47_before_dispatch_budget_irrelevant (f : Fund) (a : Bool) (ne pt : Cents) (w w' : Bool)
    (n n' ib ib' : Cents) (c e : Bool) :
    art47Applies f a ne pt false w n ib c e = art47Applies f a ne pt false w' n' ib' c e := by
  simp [art47Applies]

/-! ## Art. 48 -/

/-- Economic classification rubrics of art. 48 n.º 1 e) and n.º 2. -/
inductive Rubric
  | r020104 | r020105 | r020106 | r020109   -- bens: limpeza, refeições confecionadas / para confecionar, químicos
  | r020201 | r020202 | r020218             -- serviços: instalações, limpeza, vigilância
  | r020111                                  -- material de consumo clínico (saúde, n.º 2)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 48 n.º 1 e) (vigor 1900-01-01). Eligible rubrics; 02.01.11 only for entities of
the Health budget programme (n.º 2, read as adding to alínea e)). -/
def art48Rubric (r : Rubric) (healthProgramme : Bool) : Bool :=
  match r with
  | .r020111 => healthProgramme
  | .other => false
  | _ => true

/-- Source: DL 10/2023 [decreto] art. 48 n.º 1 b) (vigor 1900-01-01). Literal: average annualised charge ≤ 7 % of the
2022 execution. -/
def art48bLiteral (avgAnnual exec2022 : Cents) : Bool := decide (avgAnnual * 100 ≤ exec2022 * 7)

/-- Source: DL 10/2023 [decreto] art. 48 n.º 1 b) (vigor 1900-01-01). Purposive: does not exceed it by more than 7 %. -/
def art48bPurposive (avgAnnual exec2022 : Cents) : Bool := decide (avgAnnual * 100 ≤ exec2022 * 107)

/-- Source: DL 10/2023 [decreto] art. 48 n.º 1 c) (vigor 1900-01-01). Literal: every year's annualised expenditure
≤ 20 % of the average (`x ≤ 0,2 · sum / n`, cross-multiplied). -/
def art48cLiteral (years : List Nat) : Bool :=
  years.all fun x => decide (x * (100 * years.length) ≤ 20 * years.sum)

/-- Source: DL 10/2023 [decreto] art. 48 n.º 1 c) (vigor 1900-01-01). Purposive: every year within ± 20 % of the
average. -/
def art48cPurposive (years : List Nat) : Bool :=
  years.all fun x => decide (x * (100 * years.length) ≤ 120 * years.sum) &&
    decide (80 * years.sum ≤ x * (100 * years.length))

/-- Source: DL 10/2023 [decreto] art. 48 n.º 1 (vigor 1900-01-01). DL 197/99 art. 22 n.º 1 b) value limit not applied
when a) same object as a contract in force, b) average check, c) homogeneity check, d) no arrears at the time of the
commitment, e) eligible rubric. The b)/c) readings are passed as the evaluated checks. -/
def art48NoValueLimit (sameObject bOk cOk noArrears : Bool) (r : Rubric) (health : Bool) : Bool :=
  sameObject && bOk && cOk && noArrears && art48Rubric r health

/-- Source: DL 10/2023 [decreto] art. 48 n.º 3 (vigor 1900-01-01). Publication above 500 000 € in some following
year. -/
def art48PublicationRequired (annualAmounts : List Cents) : Bool :=
  annualAmounts.any fun a => decide (50000000 < a)

theorem art48b_readings_differ : art48bLiteral 10000000 10000000 = false ∧ art48bPurposive 10000000 10000000 = true := by
  decide

private theorem sum_mul_le (xs : List Nat) (k c : Nat) (h : ∀ x ∈ xs, x * k ≤ c) :
    xs.sum * k ≤ xs.length * c := by
  induction xs with
  | nil => simp
  | cons a t ih =>
    have ha := h a (by simp)
    have ht := ih (fun x hx => h x (by simp [hx]))
    simp only [List.sum_cons, List.length_cons, Nat.add_mul, Nat.succ_mul]
    omega

/-- Finding: as written, only an all-zero charge passes the limit of 20 % of the average. Only the
drafting error is claimed, not that art. 48 never applies. -/
theorem art48c_literal_forces_zero (years : List Nat) (h : art48cLiteral years = true) : years.sum = 0 := by
  unfold art48cLiteral at h
  simp only [List.all_eq_true, decide_eq_true_eq] at h
  have hb := sum_mul_le years (100 * years.length) (20 * years.sum) h
  have e1 : years.sum * (100 * years.length) = 100 * (years.sum * years.length) := by
    rw [Nat.mul_left_comm]
  have e2 : years.length * (20 * years.sum) = 20 * (years.sum * years.length) := by
    rw [Nat.mul_left_comm, Nat.mul_comm years.length years.sum]
  rw [e1, e2] at hb
  have hp : years.sum * years.length = 0 := by omega
  rcases Nat.mul_eq_zero.mp hp with h0 | h0
  · exact h0
  · simp [List.length_eq_zero_iff.mp h0]

/-- Read as a deviation of 20 % from the average, the limit can be met by a real charge. -/
theorem art48c_purposive_satisfiable :
    art48cPurposive [100000, 110000, 95000] = true ∧ art48cLiteral [100000, 110000, 95000] = false := by
  decide

/-! ## Art. 49 -/

/-- The categories of art. 49 n.º 1 a) to m). -/
inductive Art49Category
  | euFundedServices | seeNonEPR | socialSecurityFinancial | justicePrison | mneExternal | opp | lajes
  | gpiaaf | fireManagement | segSocialConsigo | cultureShows | roadSafety | anepc | none
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 49 n.º 1 (vigor 2023-07-15). The listed acquisitions are dispensed from art. 64
of Lei 2/2020 as applied by art. 39 of the Budget Law. -/
def art49n1Dispensed (c : Art49Category) : Bool := c != .none

/-- Source: DL 10/2023 [decreto] art. 49 n.º 2 (vigor 2023-07-15). Dispensed from art. 64 n.º 2: service acquisitions
after approval of the sectoral minister, and payments to INCM. -/
def art49n2Dispensed (sectoralApproved incmPayment : Bool) : Bool := sectoralApproved || incmPayment

/-- Source: DL 10/2023 [decreto] art. 49 n.º 3 (vigor 2023-07-15). Dispensed from art. 64 n.º 2: same object as a 2022
contract, base price ≤ 104 % of the 2022 annualised price, CCP art. 74 n.º 1 b) criterion, public tender (or limited
by prior qualification). -/
def art49n3Dispensed (sameObject2022 : Bool) (basePrice price2022 : Cents) (criterionOk procedureOk : Bool) : Bool :=
  sameObject2022 && decide (basePrice * 100 ≤ price2022 * 104) && criterionOk && procedureOk

/-- Source: DL 10/2023 [decreto] art. 49 n.º 5 (vigor 2023-07-15). Authorisations and binding opinions of art. 64 n.º 4
are deemed granted absent a pronouncement within 45 working days of entry at the DGO (or DGAEP). -/
def art49n5DeemedGranted (pronounced : Bool) (workingDaysSinceEntry : Nat) : Bool :=
  !pronounced && decide (45 ≤ workingDaysSinceEntry)

/-- Source: DL 10/2023 [decreto] art. 49 n.º 6 (vigor 2023-07-15). The art. 64 n.º 3 competence may be delegated in the
head of the contracting service only if the compensation for art. 64 n.º 1 is shown. -/
def art49n6MayDelegate (compensationShown : Bool) : Bool := compensationShown

/-- Source: DL 10/2023 [decreto] art. 49 n.º 7 (vigor 2023-07-15). Contracts raising the entity's annual total by at
most 20 000 € over the previous year are excepted from the prior authorisation of art. 64 n.º 1-3, except the service
contracts of art. 41 of the Budget Law. -/
def art49n7Excepted (annualIncrease : Cents) (art41Contract : Bool) : Bool :=
  decide (annualIncrease ≤ 2000000) && !art41Contract

/-- Source: DL 10/2023 [decreto] art. 49 n.º 8 (vigor 2023-07-15). Art. 64 does not apply to new entities, entities
restructured in 2021 and 2022, or without an annual reference. -/
def art49n8NotApplicable (newEntity restructured2021or2022 noReference : Bool) : Bool :=
  newEntity || restructured2021or2022 || noReference

/-- Source: DL 10/2023 [decreto] art. 49 n.º 9 (vigor 2023-07-15). No declaration under art. 34 n.º 5 of the Lei
25/2017 regime for art. 41 n.º 6-7 acquisitions and for tarefa/avença contracts of higher-education institutions. -/
def art49n9NoDeclaration (art41n6or7 higherEdTarefaAvenca : Bool) : Bool := art41n6or7 || higherEdTarefaAvenca

/-! ## Art. 50 -/

/-- Source: DL 10/2023 [decreto] art. 50 n.º 3 (vigor 1900-01-01). Pronouncement period: 10 consecutive days, or 30 for
a request covering the activity plan (n.º 5). -/
def art50Period (planRequest : Bool) : Nat := if planRequest then 30 else 10

/-- Source: DL 10/2023 [decreto] art. 50 n.º 3 (vigor 1900-01-01). Impossibility deemed demonstrated once the period
from the request has run without a pronouncement (n.º 5 for plan requests). -/
def art50DeemedImpossible (request today : Date) (planRequest pronounced : Bool) : Bool :=
  !pronounced && decide ((request.addDays (art50Period planRequest)) < today)

/-- Source: DL 10/2023 [decreto] art. 50 n.º 4 (vigor 1900-01-01). External legal services for judicial representation
are communicated to JurisAPP within 10 days. -/
def art50n4JurisAPPDeadline (contracted : Date) : Date := contracted.addDays 10

/-- Source: DL 10/2023 [decreto] art. 50 n.º 6 (vigor 1900-01-01). Art. 40 of the Budget Law (except n.º 3-4 in the
n.º 10 case) does not apply to IT work tied to the entity's mission (n.º 6), MNE external services (n.º 8), or work
under DL 54/2022 (n.º 10); the article does not apply to SEE public companies (n.º 9). -/
def art50Art40MainApplies (itMissionWork mneExternal dl54Work : Bool) : Bool :=
  !itMissionWork && !mneExternal && !dl54Work

/-! ## Art. 54 -/

/-- Source: DL 10/2023 [decreto] art. 54 n.º 4 (vigor 1900-01-01). Consular revenue may fund the posts locally when its
repatriation is regularly impossible for reasons outside the MNE; previous-year balances need sectoral approval. -/
def art54n4LocalUse (repatriationImpossible externalReasons previousBalances sectoralApproval : Bool) : Bool :=
  repatriationImpossible && externalReasons && (!previousBalances || sectoralApproval)

/-- Source: DL 10/2023 [decreto] art. 54 n.º 5 (vigor 1900-01-01). Local use also when external exchange rates cause, for
reasons outside the MNE, a loss above 50 % of the revenue collected. -/
def art54n5LocalUse (loss collected : Cents) (externalReasons : Bool) : Bool :=
  externalReasons && decide (collected * 50 < loss * 100)

/-- Source: DL 10/2023 [decreto] art. 54 n.º 6 (vigor 1900-01-01). Exceptionally, a local exchange rate may be applied
when Banco de Portugal rates cause a loss above 50 % of the revenue that would be collected. -/
def art54n6LocalRate (loss expected : Cents) (externalReasons : Bool) : Bool :=
  externalReasons && decide (expected * 50 < loss * 100)

/-- Source: DL 10/2023 [decreto] art. 54 n.º 1 (vigor 1900-01-01). Revenues from subletting, assignment or burdens on
spaces and sponsorship at events of the MNE external services are consigned to their running and building costs;
n.º 3: co-financing revenues are consigned to the respective expenditure. -/
def art54Consigned (mneExternalSpaceOrSponsorship coFinancing : Bool) : Bool :=
  mneExternalSpaceOrSponsorship || coFinancing

/-! ## Art. 77 -/

/-- Source: DL 10/2023 [decreto] art. 77 n.º 4 (vigor 1900-01-01). Lojas/Espaços Cidadão protocols: horizon up to 15
years and annual expense per entity ≤ 12 000 €, excluding the space occupation. -/
def art77n4Ok (years : Nat) (annualExpenseExclSpace : Cents) : Bool :=
  decide (years ≤ 15) && decide (annualExpenseExclSpace ≤ 1200000)

/-- Source: DL 10/2023 [decreto] art. 77 n.º 6 (vigor 1900-01-01). DGTF opinion dispensed (mere communication) when the
unit price per m² does not exceed the limit of art. 115 n.º 3 a) for the location (a parameter); n.º 5 extends this
to DL 74/2014 protocols whose space price is so determined. -/
def art77DGTFDispensed (unitPricePerM2 limitForLocation : Cents) : Bool := decide (unitPricePerM2 ≤ limitForLocation)

/-! ## Art. 78 -/

/-- Source: DL 10/2023 [decreto] art. 78 n.º 1 (vigor 1900-01-01). Quarterly transfer by the DGTF, in cents
(2 513 111,25 €). -/
def art78Quarterly : Cents := 251311125

/-- Source: DL 10/2023 [decreto] art. 78 n.º 1 (vigor 1900-01-01). Transfer date: end of quarter `q` (1-4) of year `y`. -/
def art78TransferDate (y q : Nat) : Date := ⟨y, 3 * q, Date.daysInMonth y (3 * q)⟩

/-- Source: DL 10/2023 [decreto] art. 78 n.º 2 (vigor 1900-01-01). Adjustments within six months of the homologation of
the IGF report. -/
def art78SettlementDeadline (homologation : Date) : Date := addMonths homologation 6

/-- Annual total of the four transfers: 10 052 445 €. -/
theorem art78_annual_total : 4 * art78Quarterly = 1005244500 := by decide

/-! ## Art. 80 -/

/-- Source: DL 10/2023 [decreto] art. 80 n.º 1 (vigor 1900-01-01). A charge may be contracted in year `y` only if it can
be paid by 5 January of `y + 1`. -/
def art80ChargeAllowed (y : Nat) (payableBy : Date) : Bool := decide (payableBy ≤ ⟨y + 1, 1, 5⟩)

/-- Source: DL 10/2023 [decreto] art. 80 n.º 2 (vigor 1900-01-01). Payment means issued by 31 December; reissues
reported to 31 December allowed if the effective value date is no later than the n.º 1 date. -/
def art80PaymentOk (y : Nat) (issued : Date) (reissue : Bool) (valueDate : Date) : Bool :=
  if reissue then decide (valueDate ≤ ⟨y + 1, 1, 5⟩) else decide (issued ≤ ⟨y, 12, 31⟩)

/-- Source: DL 10/2023 [decreto] art. 80 n.º 3 (vigor 1900-01-01). Revenue originated or authorised by 31 December
collected by 5 January of the next year counts in year `y`. -/
def art80CollectionCounts (y : Nat) (originated collected : Date) : Bool :=
  decide (originated.y = y) && decide (originated ≤ ⟨y, 12, 31⟩) && decide (collected ≤ ⟨y + 1, 1, 5⟩)

/-! ## Art. 85 -/

/-- Source: DL 10/2023 [decreto] art. 85 n.º 1 (vigor 1900-01-01). IGCP prior review of financing operations above
500 000 € (n.º 1) or that take the year's cumulative borrowing above 1 250 000 € (n.º 2), by autonomous services and
funds including EPR; DGTF financing subject to IGCP quotation excepted (n.º 3). -/
def art85ReviewRequired (amount cumulativeBefore : Cents) (dgtfQuoted : Bool) : Bool :=
  !dgtfQuoted && (decide (50000000 < amount) || decide (125000000 < cumulativeBefore + amount))

theorem art85_every_op_after_cumulative_threshold (a c : Cents) (ha : 0 < a) (hc : 125000000 ≤ c) :
    art85ReviewRequired a c false = true := by
  have : decide (125000000 < c + a) = true := decide_eq_true (by unfold Cents at *; omega)
  simp [art85ReviewRequired, this]

/-! ## Art. 86, 88 -/

/-- Source: DL 10/2023 [decreto] art. 86 b) (vigor 1900-01-01). Quarterly report to the DGTF on guaranteed operations by
day 10 of the month after quarter `q` (1-4). -/
def art86ReportDeadline (y q : Nat) : Date := dayOfFollowingMonth y (3 * q) 10

/-- Source: DL 10/2023 [decreto] art. 88 n.º 1 b) (vigor 1900-01-01). Monthly registration of loans and active
operations by day 10 of the following month. -/
def art88ReportDeadline (y m : Nat) : Date := dayOfFollowingMonth y m 10

/-- Source: DL 10/2023 [decreto] art. 88 n.º 3 (vigor 1900-01-01). Reimbursable nationally financed support that may
carry a performance prize needs prior finance and sectoral authorisation. -/
def art88n3AuthorisationNeeded (reimbursable nationalFunding performancePrize : Bool) : Bool :=
  reimbursable && nationalFunding && performancePrize

/-! ## Art. 90 -/

/-- Source: DL 10/2023 [decreto] art. 90 n.º 2 (vigor 1900-01-01). Projected CEDIC investments communicated to the IGCP
by 15 September. -/
def art90n2Deadline (y : Nat) : Date := ⟨y, 9, 15⟩

/-- Source: DL 10/2023 [decreto] art. 90 n.º 3 (vigor 1900-01-01). Treasury holdings communicated by 2 December; amounts
held outside the IGCP need its prior authorisation. -/
def art90n3Deadline (y : Nat) : Date := ⟨y, 12, 2⟩

/-- Source: DL 10/2023 [decreto] art. 90 n.º 3 (vigor 1900-01-01). IGCP prior authorisation required for amounts
deposited or invested outside the IGCP. -/
def art90n3AuthorisationNeeded (outsideIGCP : Cents) : Bool := decide (0 < outsideIGCP)

/-- Source: DL 10/2023 [decreto] art. 90 n.º 8 (vigor 1900-01-01). Budget changes for CEDIC investments are for the head
of the entity when the extra expenditure is compensated by own or consigned revenue. -/
def art90n8HeadCompetent (compensatedByOwnRevenue : Bool) : Bool := compensatedByOwnRevenue

/-! ## Art. 91 -/

/-- Exempted entities of art. 91 n.º 4 a)-i) and n.º 13. -/
inductive Art91Exempt
  | schoolsAbroad | mneExternalForeign | mdnExternal | dl133art29n3 | scml | cgaProtocol | flad
  | cplHigherEdBequests | significantCreditInstitutions | nonHigherSchools | none
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 91 n.º 4 (vigor 1900-01-01). Dispensed from treasury unity: the n.º 4 list, the
n.º 13 schools, or an IGCP dispensation (n.º 5) lasting at most two years. -/
def art91Dispensed (e : Art91Exempt) (igcpDispensationMonths : Option Nat) (exceptionalReasoned : Bool) : Bool :=
  e != .none ||
    match igcpDispensationMonths with
    | some k => exceptionalReasoned && decide (k ≤ 24)
    | none => false

/-- Source: DL 10/2023 [decreto] art. 91 n.º 1 (vigor 1900-01-01). Quarterly reporting is due for entities of art. 105
of the Budget Law except non-reclassified public entities; a dispensation does not remove it (n.º 7). -/
def art91ReportingRequired (art105Entity nonReclassified : Bool) : Bool := art105Entity && !nonReclassified

/-- Source: DL 10/2023 [decreto] art. 91 n.º 3 (vigor 1900-01-01). Missing or incorrect reporting counts as breach of
treasury unity. -/
def art91Breach (required reported correct heldOutside dispensed : Bool) : Bool :=
  (required && (!reported || !correct)) || (heldOutside && !dispensed)

/-- Source: DL 10/2023 [decreto] art. 91 n.º 8 (vigor 1900-01-01). Income earned in breach of, or dispensed from,
treasury unity is delivered to the central treasury by the end of the month after it is obtained. -/
def art91n8Deadline (obtained : Date) : Date := endOfFollowingMonth obtained.y obtained.m

/-- Source: DL 10/2023 [decreto] art. 91 n.º 13 (vigor 1900-01-01). Schools open their IGCP accounts between 31 March
and 30 November 2023. -/
def art91n13InWindow (d : Date) : Bool := decide (⟨2023, 3, 31⟩ ≤ d) && decide (d ≤ ⟨2023, 11, 30⟩)

/-- Source: DL 10/2023 [decreto] art. 91 n.º 14 (vigor 1900-01-01). Salaries of non-higher schools paid centrally by
IGEFE from 30 June 2023. -/
def art91n14Central (d : Date) : Bool := decide (⟨2023, 6, 30⟩ ≤ d)

/-! ## Art. 92 -/

/-- Source: DL 10/2023 [decreto] art. 92 n.º 1 (vigor 1900-01-01). Credit-card payments by entities subject to treasury
unity only with the «Tesouro Português» card (n.º 7 extends it to municipalities holding the card at the IGCP). -/
def art92CardPaymentAllowed (subjectToUnity tesouroCard : Bool) : Bool := !subjectToUnity || tesouroCard

/-- Source: DL 10/2023 [decreto] art. 92 n.º 5 (vigor 1900-01-01). The IGCP provides the card within one month of the
request. -/
def art92n5Deadline (request : Date) : Date := addMonths request 1

/-! ## Art. 96 -/

/-- Source: DL 10/2023 [decreto] art. 96 n.º 1 (vigor 1900-01-01). Monthly registration of available funds, commitments,
payables and arrears by day 10 of the following month. -/
def art96Deadline (y m : Nat) : Date := dayOfFollowingMonth y m 10

/-- Source: DL 10/2023 [decreto] art. 96 n.º 4 (vigor 1900-01-01). ACSS, DGAL, IGFSS and the regional subsector send the
compiled information to the DGO by day 15 of that month. -/
def art96CompiledDeadline (y m : Nat) : Date := dayOfFollowingMonth y m 15

/-- Source: DL 10/2023 [decreto] art. 96 n.º 2 (vigor 1900-01-01). Municipalities and parishes complying with art. 62
n.º 5-6 of the Budget Law and outside Lei 8/2012 and DL 127/2012 skip the available-funds map; arrears reporting
remains. Returns (available-funds map due, arrears report due). -/
def art96Duties (localAuthority compliedArt62 outsideLei8 : Bool) : Bool × Bool :=
  (!(localAuthority && compliedArt62 && outsideLei8), true)

/-! ## Art. 97 -/

/-- Source: DL 10/2023 [decreto] art. 97 n.º 2 (vigor 1900-01-01). Monthly SIGO registration by the 3rd working day of
the following month; in the transitional regime (n.º 3, months up to June) by the 5th. `nthWorkingDay y m n` is the
calendar's n-th working day of month m. -/
def art97SIGODeadline (nthWorkingDay : Nat → Nat → Nat → Date) (y m : Nat) : Date :=
  let n := if m ≤ 6 then 5 else 3
  if m = 12 then nthWorkingDay (y + 1) 1 n else nthWorkingDay y (m + 1) n

/-- Source: DL 10/2023 [decreto] art. 97 n.º 4 (vigor 1900-01-01). Quarterly budget-execution report by day 30 of the
month after quarter `q`, except the entities of art. 34. -/
def art97ReportDeadline (y q : Nat) (art34Entity : Bool) : Option Date :=
  if art34Entity then none else some (dayOfFollowingMonth y (3 * q) 30)

/-- Source: DL 10/2023 [decreto] art. 97 n.º 6 (vigor 1900-01-01). Quarterly trial balance by the end of the month after
quarter `q`. -/
def art97BalanceteDeadline (y q : Nat) : Date := endOfFollowingMonth y (3 * q)

theorem art97_report_not_after_balancete (y q : Nat) (hq : 1 ≤ q ∧ q ≤ 4) (d : Date)
    (h : art97ReportDeadline y q false = some d) : d ≤ art97BalanceteDeadline y q := by
  simp only [art97ReportDeadline, Bool.false_eq_true, if_false, Option.some.injEq] at h
  subst h
  obtain ⟨h1, h4⟩ := hq
  have : q = 1 ∨ q = 2 ∨ q = 3 ∨ q = 4 := by omega
  show Date.key _ ≤ Date.key _
  rcases this with rfl | rfl | rfl | rfl <;>
    simp only [dayOfFollowingMonth, art97BalanceteDeadline, endOfFollowingMonth, Date.daysInMonth, Date.key] <;>
    simp <;> omega

end Law.Acts.DL_10_2023.P026
