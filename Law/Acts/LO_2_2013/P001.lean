import Law.Prazos.Counting

/-!
# Lei das Finanças das Regiões Autónomas (LO 2/2013), batch 001: budget balance, annuality and multi-year framework,
# monthly execution reports, State transfers, cohesion fund, common-interest projects, regionalised services,
# regional tax powers, transitional norm

## Articles formalized (source: `LO 2/2013 [corpo]`, consolidated text in `data/dre.sqlite3`)
Art. 16 (n.ºs 1-4), 17 (n.ºs 1, 4, 5), 20 (n.ºs 2, 3, 4, 5), 22 (n.ºs 1-4), 24 (n.ºs 3, 4, 5), 49 (n.ºs 1-3),
51 (n.ºs 3, 4, 5, 7, 8, 9, 10, 11), 53, 58, 59 (n.º 2), 71 (n.ºs 2, 5).
From outside the batch: arts. 48 (n.ºs 3, 4) and 74 of this law, and Código Civil art. 279 e).

## Modelling choices and readings
* Money is in cents and rates in milli-percent, both plain `Int` (the aliases `Cents`/`Rate` of `Law.Common` are not used because `omega` does not see through them). A percentage of an amount is kept exact, in units of 10⁻⁵ cent
  (`x * r`), as in `Law.Common`.
* Art. 16 n.º 2: "em média" over the mandate is read as: the sum over the mandate years of the net current revenue is at
  least the sum of (current expenditure + average loan amortisation); the averages share the same number of years, so
  comparing sums is equivalent to comparing averages. Art. 16 n.º 3 is a per-year bound on the negative "saldo corrente
  deduzido da amortização". Art. 16 n.º 4 "capital / número de anos do contrato" is integer division (the statute gives
  no rounding).
* Art. 17 n.º 4: "pelo menos cada um dos três anos seguintes" is read as: the plurianual commitment must show a figure
  for the budget year and for each of the next three years.
* Art. 20 n.º 3 / 5: "quatro anos seguintes"; year offsets 1..4 from the budget year; the binding level of the limits is
  program for the first, group of programs for the second, the whole set for the third and fourth.
* Art. 22 n.º 2-3: the retention is a percentage of the monthly twelfth ("duodécimo") of the State transfer. "A partir do
  terceiro mês de incumprimento" is read as: 10 % while the number of months of default is 1 or 2 and 20 % once it
  is at least 3.
* Art. 24 n.º 4: "multiplicada pela taxa de crescimento" is read as the growth factor (1 + g), since multiplying by the
  bare growth rate would give a nonsensical transfer; g may be negative.
* Art. 49 n.º 3: the ratio PIBPCR/PIBPCN is compared by cross-multiplication (no division); the national GDP per capita
  is assumed positive. Thresholds 0,90 / 0,95 / 1 as in the table.
* Art. 51 n.º 7: the financing "pode ser ajustado ... até ao limite de 10 %" is read as: it moves towards the effective
  cost, in either direction, by at most 10 % of the amount of the candidacy. Art. 51 n.º 10: "desvios superiores a
  10 %" is read relative to the programmed amount.
* Fixed dates (arts. 20 n.º 2, 22 n.º 1, 24 n.º 3, 51 n.os 5 and 8, 53 n.º 3) and the periods of
  art. 71: an end on a Sunday or holiday passes to the first working day (Código Civil art. 279 e),
  with art. 296). For that end, Saturday counts as a working day (`ccEnd`). For the start of
  art. 71 n.º 5, «1.º dia útil», it does not: only Monday to Friday do (`pt.biz`). The calendar is
  the national one, without regional or municipal holidays.
* Art. 51 n.º 8: «até ao 15.º dia de cada mês» is only a limit, so an earlier payment is allowed.
* Art. 53 n.º 1: the article says «diferença entre as receitas e as despesas», but the result is
  «Os meios financeiros para fazer face aos encargos». In the order of the letter, a service that
  costs more than it collects would give a negative amount. So the function is expenditure minus
  receipts. The mean of the last three years is the sum divided by 3, rounded towards zero.
* Art. 53 n.º 2: the yearly adjustment is the rate of art. 48 n.os 3 and 4: the change in the
  State's current expenditure, and at most the change in GDP, both of year t-2 and both inputs. The
  expenditure is «excluindo a transferência do Estado para a segurança social e a contribuição do
  Estado para a Caixa Geral de Aposentações», and the GDP is «a preços de mercado correntes».
* Art. 59 n.º 2: "diminuir as taxas ... até ao limite de 30 %" has two readings: a relative reduction (regional rate at
  least 70 % of the national rate) or a reduction by 30 percentage points. Both are defined and compared.
* Art. 71: the law was published on 2 September 2013 and is in force from 1 January 2014 (art. 74).
  The 180 days of n.º 2 end on 30 June 2014. The 90 days of n.º 5 run from the first working day
  after publication, start day excluded, and end on 2 December 2013.
* Art. 16 was suspended, together with art. 40, and this module does not encode it: in Madeira in
  2014 (Lei 83-C/2013 art. 142) and 2015 (Lei 82-B/2014 art. 143); in both regions in 2020 (Lei
  27-A/2020 art. 3), 2021 (Lei 75-B/2020 art. 82) and 2022 (Lei 12/2022 art. 68), and again by the
  2023 budget (Lei 24-D/2022 art. 48), which names no year. For Madeira in 2016, Lei 7-A/2016 art.
  42 only allows it: «pode ser suspensa». The DB note on art. 16 says 2014 for Lei 82-B/2014; the
  text of that art. 143 says 2015.
* Facts left to judgment (interest, strategy, adequacy) are `Bool` inputs.

## Findings
None. (Art. 59 n.º 2 is ambiguous between a relative and a points reading; `rel_implies_pp` and `pp_not_implies_rel`
show the two readings differ, which is recorded as a reading, not as a defect.)

## Left out
Art. 17 n.ºs 2, 3, art. 20 n.º 1 and 6, art. 24 n.ºs 1, 2, 6, art. 49 n.º 2 in part (what counts as a "percentagem das
transferências" is defined by art. 48, outside this batch), art. 51 n.ºs 1, 2, 6, art. 59
n.ºs 1, 3-6 and art. 71 n.ºs 1, 3, 4 are non-decidable, organisational or cross-references.
Art. 59 n.º 2 also lets the regions reduce the special consumption taxes, «de acordo com a
legislação em vigor»: the limit is in other laws, so these taxes are not in `RegionalTax`.
-/

namespace Law.Acts.LO_2_2013.P001

open Law
open Law.Prazos (pt roll ccOpen ccEnd next)

/-! ## Fixed dates -/

/-- A fixed date for an act: a Sunday or holiday passes to the next working day.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def dataParaAto (d : Date) : Date := Date.ofDays (roll (ccOpen pt) d.toDays)

/-! ## Art. 16 -/

/-- Figures of one financial year of a region. -/
structure YearFigures where
  netCurrentRevenue : Int
  currentExpenditure : Int
  avgAmortisation : Int

/-- Source: LO 2/2013 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Average amortisation of a loan: capital divided by the number of contract years, whether or not actually paid. -/
def avgAmortisation (capital : Int) (contractYears : Nat) : Int := capital / contractYears

/-- Current balance net of amortisation for one year. -/
def currentBalance (y : YearFigures) : Int :=
  y.netCurrentRevenue - y.currentExpenditure - y.avgAmortisation

/-- Source: LO 2/2013 [corpo] art. 16 n.º 1 (vigor 1900-01-01). The budget forecasts revenue covering all expenditure. -/
def art16_n1 (forecastRevenue totalExpenditure : Int) : Prop := totalExpenditure ≤ forecastRevenue

/-- Source: LO 2/2013 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Over the Regional Government's mandate, net current revenue collected is, on average, at least current expenditure plus average amortisation. -/
def art16_n2 (mandate : List YearFigures) : Prop :=
  (mandate.map (fun y => y.currentExpenditure + y.avgAmortisation)).sum ≤ (mandate.map (·.netCurrentRevenue)).sum

/-- Source: LO 2/2013 [corpo] art. 16 n.º 3 (vigor 1900-01-01). In any year the current balance net of amortisation is not negative by more than 5 % of the net current revenue collected. -/
def art16_n3 (y : YearFigures) : Prop :=
  -(currentBalance y) * 100000 ≤ y.netCurrentRevenue * 5000

/-- With a one-year mandate, n.º 2 already implies n.º 3. -/
theorem art16_single_year (y : YearFigures) (h : y.netCurrentRevenue ≥ 0) (h2 : art16_n2 [y]) : art16_n3 y := by
  unfold art16_n2 at h2
  unfold art16_n3 currentBalance
  simp at h2
  omega

/-- The per-year tolerance of n.º 3 does not give the mandate-average of n.º 2: a deficit of exactly 5 % in every
year satisfies n.º 3 each year but fails n.º 2. -/
theorem art16_n3_not_n2 :
    ∃ m : List YearFigures, (∀ y ∈ m, art16_n3 y) ∧ ¬ art16_n2 m := by
  refine ⟨[⟨10000, 10500, 0⟩], ?_, ?_⟩
  · intro y hy
    simp at hy
    subst hy
    simp [art16_n3, currentBalance]
  · simp [art16_n2]

/-! ## Art. 17 -/

/-- Source: LO 2/2013 [corpo] art. 17 n.º 5 (vigor 1900-01-01). The economic year is the civil year: first day of year `y`. -/
def economicYearStart (y : Nat) : Date := ⟨y, 1, 1⟩

/-- Source: LO 2/2013 [corpo] art. 17 n.º 5 (vigor 1900-01-01). The economic year is the civil year: last day of year `y`. -/
def economicYearEnd (y : Nat) : Date := ⟨y, 12, 31⟩

/-- Source: LO 2/2013 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Budgets are annual: a budget covers exactly one economic year. -/
def art17_n1 (start finish : Date) (y : Nat) : Prop := start = economicYearStart y ∧ finish = economicYearEnd y

/-- A multi-year commitment: total expenditure and the portion per year (`none` = not shown). -/
structure Commitment where
  total : Option Int
  portion : Nat → Option Int

/-- Source: LO 2/2013 [corpo] art. 17 n.º 4 (vigor 1900-01-01). A programme with multi-year charges shows its total expenditure, the portion for the budget year `t` and, indicatively, at least each of the next three years. -/
def art17_n4 (c : Commitment) (t : Nat) : Prop :=
  c.total.isSome ∧ (c.portion t).isSome ∧ (c.portion (t + 1)).isSome ∧ (c.portion (t + 2)).isSome ∧ (c.portion (t + 3)).isSome

/-! ## Art. 20 -/

/-- Source: LO 2/2013 [corpo] art. 20 n.º 2 (vigor 1900-01-01) «até 31 de maio de cada ano». The
proposal for the multi-year framework is submitted by then. -/
def frameworkProposalOnTime (submitted : Date) (y : Nat) : Prop :=
  submitted.y = y ∧ submitted ≤ dataParaAto ⟨y, 5, 31⟩

/-- Source: LO 2/2013 [corpo] art. 20 n.º 3 (vigor 1900-01-01). The framework is updated yearly, in the decree approving the budget of year `y`, for the four following years. -/
def frameworkYears (y : Nat) : List Nat := [y + 1, y + 2, y + 3, y + 4]

/-- Source: LO 2/2013 [corpo] art. 20 n.º 4 (vigor 1900-01-01). The framework sets regional expenditure limits in line with the objectives of the Stability and Growth Programme (input: whether they are). -/
def art20_n4 (limitsInLineWithPEC : Bool) : Prop := limitsInLineWithPEC = true

/-- The level at which an expenditure limit of the framework is binding. -/
inductive LimitLevel
  | program
  | programGroup
  | allPrograms
  deriving DecidableEq, Repr

/-- Source: LO 2/2013 [corpo] art. 20 n.º 5 (vigor 1900-01-01). Limits are binding per program in the first following year, per group of programs in the second, and for all programs together in the third and fourth. -/
def bindingLevel (offset : Nat) : Option LimitLevel :=
  match offset with
  | 1 => some .program
  | 2 => some .programGroup
  | 3 | 4 => some .allPrograms
  | _ => none

/-- Every year covered by the framework has exactly one binding level. -/
theorem every_framework_year_has_level (y : Nat) :
    ∀ k ∈ frameworkYears y, (bindingLevel (k - y)).isSome := by
  intro k hk
  simp [frameworkYears] at hk
  rcases hk with h | h | h | h <;> subst h <;> simp [bindingLevel]

/-! ## Art. 22 -/

/-- Source: LO 2/2013 [corpo] art. 22 n.º 1 (vigor 1900-01-01) «até ao dia 15 do mês seguinte àquele
a que diz respeito». Last day for the execution estimate of month `(y, m)`. -/
def reportDeadline (y m : Nat) : Date :=
  dataParaAto (if m ≥ 12 then ⟨y + 1, 1, 15⟩ else ⟨y, m + 1, 15⟩)

/-- Source: LO 2/2013 [corpo] art. 22 n.º 1 (vigor 1900-01-01). The monthly estimate for month `(y, m)` is on time iff sent no later than that deadline. -/
def reportOnTime (y m : Nat) (sent : Date) : Prop := sent ≤ reportDeadline y m

/-- 15 March 2015 is a Sunday, so the estimate of February can be sent on Monday, 16 March. -/
theorem report_domingo_passa :
    reportOnTime 2015 2 ⟨2015, 3, 16⟩ ∧ ¬ reportOnTime 2015 2 ⟨2015, 3, 17⟩ := by
  unfold reportOnTime
  decide +kernel

/-- Source: LO 2/2013 [corpo] art. 22 n.º 2-3 (vigor 1900-01-01). Retention rate (milli-percent) on the monthly twelfth of State transfers: 0 if no default, 10 % for the first two months of default, 20 % from the third. -/
def retentionRate (monthsInDefault : Nat) : Int :=
  if monthsInDefault = 0 then 0 else if monthsInDefault < 3 then 10000 else 20000

/-- Source: LO 2/2013 [corpo] art. 22 n.º 2-3 (vigor 1900-01-01). Amount retained (units of 10⁻⁵ cent) from the monthly twelfth of the State transfer. -/
def retained (twelfth : Int) (monthsInDefault : Nat) : Int := twelfth * retentionRate monthsInDefault

/-- Source: LO 2/2013 [corpo] art. 22 n.º 4 (vigor 1900-01-01). Retained sums are transferred as soon as the missing information has been received: the amount still retained is zero after receipt. -/
def stillRetained (twelfth : Int) (monthsInDefault : Nat) (received : Bool) : Int :=
  if received then 0 else retained twelfth monthsInDefault

/-- The retention never decreases while the default continues and never exceeds 20 %. -/
theorem retentionRate_mono {a b : Nat} (h : a ≤ b) : retentionRate a ≤ retentionRate b := by
  unfold retentionRate; split <;> (try split) <;> (try split) <;> (try split) <;> first | omega | decide

theorem retentionRate_le (n : Nat) : retentionRate n ≤ 20000 := by
  unfold retentionRate; split <;> (try split) <;> (try split) <;> (try split) <;> first | omega | decide

/-- There is a jump from 10 % to 20 % exactly at the third month. -/
theorem retention_cliff : retentionRate 2 = 10000 ∧ retentionRate 3 = 20000 := by decide

/-! ## Art. 24 -/

/-- Source: LO 2/2013 [corpo] art. 24 n.º 3 (vigor 1900-01-01). Tax revenue collected in month `(y, m)` is handed to the region by the 15th day of the following month. -/
def handoverDeadline (y m : Nat) : Date := reportDeadline y m

/-- Source: LO 2/2013 [corpo] art. 24 n.º 3 (vigor 1900-01-01). The handover is on time iff it is made by that deadline. -/
def handoverOnTime (y m : Nat) (handed : Date) : Prop := handed ≤ handoverDeadline y m

/-- Source: LO 2/2013 [corpo] art. 24 n.º 4 (vigor 1900-01-01). Provisional transfer when the region's share cannot be established precisely: net revenue of the same month of the previous year times the growth factor (1 + g) of that tax foreseen in the State Budget (`g` in milli-percent; result in units of 10⁻⁵ cent). -/
def provisionalTransfer (netRevenueSameMonthLastYear : Int) (growth : Int) : Int :=
  netRevenueSameMonthLastYear * (100000 + growth)

/-- Source: LO 2/2013 [corpo] art. 24 n.º 5 (vigor 1900-01-01). Revenue not collected because of tax benefits applicable in the region does not entitle the region to anything: the entitled base is the revenue actually collected, whatever the foregone amount. -/
def entitledRevenue (collected _foregoneByBenefits : Int) : Int := collected

/-- The provisional transfer is monotone in the forecast growth rate. -/
theorem provisionalTransfer_mono (r : Int) (hr : 0 ≤ r) {g g' : Int} (h : g ≤ g') :
    provisionalTransfer r g ≤ provisionalTransfer r g' := by
  unfold provisionalTransfer
  exact Int.mul_le_mul_of_nonneg_left (show 100000 + g ≤ 100000 + g' by omega) hr

/-! ## Art. 49 -/

/-- Source: LO 2/2013 [corpo] art. 49 n.º 3 (vigor 1900-01-01). Cohesion fund percentage (milli-percent of the transfers): 55 % if PIBPCR/PIBPCN (year t-4) < 0,90; 40 % if 0,90 ≤ ratio < 0,95; 25 % if 0,95 ≤ ratio < 1; 0 % if ratio ≥ 1. `gdpRegion`, `gdpNation` are the per-capita GDPs of year t-4 (`gdpNation > 0`). -/
def cohesionRate (gdpRegion gdpNation : Int) : Int :=
  if 100 * gdpRegion < 90 * gdpNation then 55000
  else if 100 * gdpRegion < 95 * gdpNation then 40000
  else if gdpRegion < gdpNation then 25000
  else 0

/-- Source: LO 2/2013 [corpo] art. 49 n.º 1-2 (vigor 1900-01-01). The fund of the year: only investment programmes and projects in the annual investment plan receive it (input), and it is the rate times the budget transfers (units of 10⁻⁵ cent). -/
def cohesionFund (inInvestmentPlan : Bool) (gdpRegion gdpNation : Int) (transfers : Int) : Int :=
  if inInvestmentPlan then transfers * cohesionRate gdpRegion gdpNation else 0

/-- A richer region never gets a higher percentage. -/
theorem cohesionRate_antitone {n r r' : Int} (h : r ≤ r') : cohesionRate r' n ≤ cohesionRate r n := by
  unfold cohesionRate
  repeat' split
  all_goals omega

/-- Cliff: the percentage drops by 15 points at ratio 0,90 and again at 0,95 and 1, so one unit more of GDP per head
can cost the region the corresponding share of its transfers. -/
theorem cohesion_cliffs :
    cohesionRate 8999 10000 = 55000 ∧ cohesionRate 9000 10000 = 40000 ∧
    cohesionRate 9499 10000 = 40000 ∧ cohesionRate 9500 10000 = 25000 ∧
    cohesionRate 9999 10000 = 25000 ∧ cohesionRate 10000 10000 = 0 := by decide

/-- The four cases are exhaustive and take only the table's values. -/
theorem cohesionRate_values (r n : Int) :
    cohesionRate r n = 55000 ∨ cohesionRate r n = 40000 ∨ cohesionRate r n = 25000 ∨ cohesionRate r n = 0 := by
  unfold cohesionRate
  repeat' split
  all_goals simp

/-! ## Art. 51 -/

/-- Source: LO 2/2013 [corpo] art. 51 n.º 3 (vigor 1900-01-01). A project can be classified of common interest only if it meets the criteria of n.º 1 (judgment input) and the Council has given a favourable opinion. -/
def canClassifyCommonInterest (meetsCriteria councilFavourable : Bool) : Bool := meetsCriteria && councilFavourable

/-- Source: LO 2/2013 [corpo] art. 51 n.º 4 (vigor 1900-01-01). A candidacy must contain the description, the justification of common interest and the financial programming. -/
def candidacyComplete (hasDescription hasJustification hasFinancialProgramme : Bool) : Bool :=
  hasDescription && hasJustification && hasFinancialProgramme

/-- Source: LO 2/2013 [corpo] art. 51 n.º 5 (vigor 1900-01-01). Candidacies are submitted to the
Ministry of Finance by the end of June of year `y`. -/
def candidacyOnTime (submitted : Date) (y : Nat) : Prop :=
  submitted.y = y ∧ submitted ≤ dataParaAto ⟨y, 6, 30⟩

/-- Source: LO 2/2013 [corpo] art. 51 n.º 5 (vigor 1900-01-01). The final decision (resolution of
the Council of Ministers) is approved by the end of September of the same year. -/
def decisionOnTime (decided : Date) (y : Nat) : Prop :=
  decided.y = y ∧ decided ≤ dataParaAto ⟨y, 9, 30⟩

/-- 30 June 2019 and 30 September 2018 are Sundays. -/
theorem art51_n5_domingo_passa :
    candidacyOnTime ⟨2019, 7, 1⟩ 2019 ∧ decisionOnTime ⟨2018, 10, 1⟩ 2018 := by
  unfold candidacyOnTime decisionOnTime
  decide +kernel

/-- Source: LO 2/2013 [corpo] art. 51 n.º 7 (vigor 1900-01-01). Approved financing adjusted to the effective cost, moving by at most 10 % of the amount of the candidacy (result in cents, exact: 10 % cap computed as `candidacy / 10`, rounded down). -/
def adjustedFinancing (candidacy approved effectiveCost : Int) : Int :=
  let cap := candidacy / 10
  approved + max (-cap) (min cap (effectiveCost - approved))

/-- Source: LO 2/2013 [corpo] art. 51 n.º 7 (vigor 1900-01-01). The adjustment never exceeds the limit of 10 % of the candidacy. -/
theorem adjustedFinancing_within_cap (c a e : Int) :
    (adjustedFinancing c a e - a).natAbs ≤ (c / 10).natAbs := by
  unfold adjustedFinancing
  simp only
  omega

/-- Source: LO 2/2013 [corpo] art. 51 n.º 8 (vigor 1900-01-01). The transfer of month `(y, m)` is
made at the latest on the 15th day of that month, «de acordo com o plano de trabalhos dos respetivos
projetos» (`perWorkPlan`), and only after the previous amount has been justified. -/
def monthlyTransferAllowed (y m : Nat) (paid : Date) (perWorkPlan previousJustified : Bool) :
    Prop :=
  paid ≤ dataParaAto ⟨y, m, 15⟩ ∧ perWorkPlan = true ∧ previousJustified = true

/-- Source: LO 2/2013 [corpo] art. 51 n.º 9 (vigor 1900-01-01). With a late State Budget, the monthly transfer for multi-year projects approved in earlier years takes as reference the amount transferred in the same period of the previous year. -/
def lateBudgetTransfer (samePeriodLastYear : Int) : Int := samePeriodLastYear

/-- Source: LO 2/2013 [corpo] art. 51 n.º 10 (vigor 1900-01-01). In the quarterly financial execution report, deviations above 10 % between programmed and executed amounts require a justification (relative to the programmed amount). -/
def deviationRequiresJustification (programmed executed : Int) : Prop :=
  (programmed - executed).natAbs * 100 > programmed.natAbs * 10

/-- Source: LO 2/2013 [corpo] art. 51 n.º 10 (vigor 1900-01-01). The quarterly report complies iff it is sent and, where a deviation above 10 % exists, justified. -/
def reportCompliant (sent justified : Bool) (programmed executed : Int) : Prop :=
  sent = true ∧ (deviationRequiresJustification programmed executed → justified = true)

/-- Source: LO 2/2013 [corpo] art. 51 n.º 11 (vigor 1900-01-01). Failure to comply with n.º 10 attracts the retention of art. 22 n.º 2 and 3: the retention rate for the months of default. -/
def projectReportRetention (monthsInDefault : Nat) : Int := retentionRate monthsInDefault

instance (p e : Int) : Decidable (deviationRequiresJustification p e) := by
  unfold deviationRequiresJustification; infer_instance

/-- A deviation of exactly 10 % needs no justification; one cent above does. -/
theorem deviation_threshold :
    ¬ deviationRequiresJustification 100000 90000 ∧ deviationRequiresJustification 100000 89999 := by decide

/-! ## Art. 53 -/

/-- Source: LO 2/2013 [corpo] art. 53 n.º 1 (vigor 1900-01-01) «Os meios financeiros para fazer face
aos encargos com os serviços regionalizados». Mean of expenditure minus receipts over the three
years before the regionalisation; each argument is the (receipts, expenditure) of one year. -/
def regionalisationFunding (y1 y2 y3 : Int × Int) : Int :=
  ((y1.2 - y1.1) + (y2.2 - y2.1) + (y3.2 - y3.1)).tdiv 3

/-- A service that collects 2 million and costs 10 million a year needs 8 million (in cents). -/
theorem funding_cobre_encargos :
    regionalisationFunding (200000000, 1000000000) (200000000, 1000000000)
      (200000000, 1000000000) = 800000000 := by decide

/-- Source: LO 2/2013 [corpo] art. 48 n.os 3 and 4 (vigor 1900-01-01). Yearly rate (milli-percent):
the change in the State's current expenditure in year t-2, without the transfers to social security
and to the Caixa Geral de Aposentações, and at most the change in GDP at current market prices. -/
def updateRate (expenditureGrowth gdpGrowth : Int) : Int := min expenditureGrowth gdpGrowth

/-- Source: LO 2/2013 [corpo] art. 53 n.º 2 (vigor 1900-01-01). The amount after one yearly
adjustment (units of 10⁻⁵ cent). -/
def adjustedFunding (amount expenditureGrowth gdpGrowth : Int) : Int :=
  amount * (100000 + updateRate expenditureGrowth gdpGrowth)

/-- Source: LO 2/2013 [corpo] art. 53 n.º 3 (vigor 1900-01-01) «nos 15 primeiros dias de cada
trimestre». The quarters start in months 1, 4, 7 and 10. -/
def instalmentDateOk (d : Date) : Prop :=
  (d.m = 1 ∨ d.m = 4 ∨ d.m = 7 ∨ d.m = 10) ∧ 1 ≤ d.d ∧ d ≤ dataParaAto ⟨d.y, d.m, 15⟩

/-- 15 March 2015 and 15 April 2018 are Sundays. -/
theorem transferencias_domingo_passa :
    monthlyTransferAllowed 2015 3 ⟨2015, 3, 16⟩ true true ∧ instalmentDateOk ⟨2018, 4, 16⟩ ∧
      ¬ instalmentDateOk ⟨2018, 4, 17⟩ := by
  unfold monthlyTransferAllowed instalmentDateOk
  decide +kernel

/-! ## Art. 58 -/

/-- Source: LO 2/2013 [corpo] art. 58 (vigor 1900-01-01). The Legislative Assemblies may impose
surcharges (adicionais) up to 10 % of the tax collected (`coleta`) in force in the region. -/
def surchargeAllowed (surcharge coleta : Int) : Prop :=
  0 ≤ surcharge ∧ surcharge * 100000 ≤ coleta * 10000

/-! ## Art. 59 -/

/-- Taxes whose national rates the regions may reduce by up to 30 %. -/
inductive RegionalTax
  | irs
  | irc
  | iva
  deriving DecidableEq, Repr

/-- Source: LO 2/2013 [corpo] art. 59 n.º 2 (vigor 2015-01-01) «diminuir as taxas nacionais do IRS,
do IRC e do IVA, até ao limite de 30 %». Relative reading: the regional rate (milli-percent) is at
least 70 % of the national rate, and not above it. -/
def reductionAllowedRelative (_ : RegionalTax) (national regional : Int) : Prop :=
  0 ≤ regional ∧ regional ≤ national ∧ 70 * national ≤ 100 * regional

/-- Source: LO 2/2013 [corpo] art. 59 n.º 2 (vigor 2015-01-01). Points reading: the regional rate is
at most 30 percentage points below the national rate, and not above it. -/
def reductionAllowedPoints (_ : RegionalTax) (national regional : Int) : Prop :=
  0 ≤ regional ∧ regional ≤ national ∧ national - regional ≤ 30000

/-- In neither reading can a region raise the rate. -/
theorem subida_nao_e_reducao (t : RegionalTax) {n r : Int} (h : n < r) :
    ¬ reductionAllowedRelative t n r ∧ ¬ reductionAllowedPoints t n r := by
  unfold reductionAllowedRelative reductionAllowedPoints
  omega

/-- For national rates up to 100 %, the relative reading is the stricter one. -/
theorem rel_implies_pp (t : RegionalTax) (n r : Int) (hn : n ≤ 100000)
    (h : reductionAllowedRelative t n r) : reductionAllowedPoints t n r := by
  unfold reductionAllowedRelative reductionAllowedPoints at *
  omega

/-- But not conversely: with the 23 % IVA, a regional 10 % rate is allowed by the points reading and not by the relative one. -/
theorem pp_not_implies_rel :
    reductionAllowedPoints .iva 23000 10000 ∧ ¬ reductionAllowedRelative .iva 23000 10000 := by
  unfold reductionAllowedPoints reductionAllowedRelative
  omega

/-! ## Art. 71 -/

/-- Source: LO 2/2013 [corpo] art. 74 (vigor 1900-01-01). The day on which the law enters into
force. -/
def entradaEmVigor : Date := ⟨2014, 1, 1⟩

/-- Source: LO 2/2013 [corpo] art. 71 n.º 2 (vigor 1900-01-01) «nos 180 dias após a entrada em vigor
da presente lei». Last day for the protocol between the national and the regional tax authorities.
-/
def protocolDeadline : Date := Date.ofDays (ccEnd pt entradaEmVigor.toDays 180)

/-- Source: LO 2/2013 [corpo] art. 71 n.º 2 (vigor 1900-01-01). The protocol is concluded in time.
-/
def protocolOnTime (signed : Date) : Prop := signed ≤ protocolDeadline

/-- Source: LO 2/2013 [corpo] art. 71 n.º 5 (vigor 1900-01-01) «no prazo de 90 dias a contar do 1.º
dia útil seguinte ao da publicação da presente lei». Last day for the diploma of art. 36 n.º 2. -/
def diplomaDeadline (publication : Date) : Date :=
  Date.ofDays (ccEnd pt (next pt.biz publication.toDays) 90)

/-- Source: LO 2/2013 [corpo] art. 71 n.º 5 (vigor 1900-01-01). The diploma is published in time. -/
def diplomaOnTime (publication published : Date) : Prop := published ≤ diplomaDeadline publication

/-- The law was published on 2 September 2013. -/
theorem prazos_da_norma_transitoria :
    protocolDeadline = ⟨2014, 6, 30⟩ ∧ diplomaDeadline ⟨2013, 9, 2⟩ = ⟨2013, 12, 2⟩ := by
  decide +kernel

end Law.Acts.LO_2_2013.P001
