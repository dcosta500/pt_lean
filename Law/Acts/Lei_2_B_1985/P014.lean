import Law.Common

/-!
# Lei 2-B/1985 (Orçamento do Estado para 1985), arts. 43-46, 57, 59, 61-65

## Articles formalized
* 43: authorization to extend the Lei 36/77 art. 4 deadline (to 31-12-1985 at most), to extend its benefits to public
  enterprises that sign a saneamento agreement (DL 353-C/77) by 31-12-1985, and the PAREMPRESA benefits (judgment).
* 44: capital-market incentives: exemptions for fund income, 50 % cut in the capital-tax rate on listed dividends,
  50 % of listed dividends in the imposto complementar base, the 250 000$00 net-investment deduction with a 3-year
  holding, and the stamp-duty exemptions, including the cumulative conditions for reporte operations (g).
* 45: investment banks: 50 % stamp-duty cut on incorporation, total or partial bond-interest exemption tied to the use
  of the proceeds.
* 46: concentration incentives for reorganisations up to 31-12-1986: sisa and mais-valias exemptions, carry-over of
  undeducted losses of the last 3 exercises into 1 or more of the first 5 exercises, transfer of investment benefits.
* 57: FEF at 13,6 % of the expenditure base; 60/40 current/capital split after a deduction; growth rule for the
  municipalities of the Azores and Madeira; conditions for the monthly deduction for debts.
* 59: floor of each municipality's 1985 allocation: 1984 allocation plus 10 %.
* 61: 300 000 contos for the district assemblies; 15 % share of governos civis receipts, due on day 10 of the month
  after the month it relates to.
* 62: ceiling of 500 000 contos for junta-de-freguesia seats; 23 000 contos for new parishes' installing committees.
* 63: fire-service tax: transfer of the § 5.º percentages to municipalities by 30 June (1985).
* 64 n.º 2: payment of old taxes in at most 12 monthly instalments without interest, if requested within the 15 days
  after entry into force (entry date from art. 67, defined locally).
* 65: 3 % cut of appropriations covered by general State revenue, with the exceptions of n.º 2.

## Modelling choices and readings
* Money is in escudos (`Escudos := Int`); 1 conto = 1 000$00. Rates use `Law.Rate` (milli-percent). Products
  `Escudos × Rate` are kept exact in units of 10⁻⁵ escudo (`scaled`); the statute states no rounding.
* Authorizations (43-46) are modelled as the regime the Government is authorized to set: the decree-law the
  Government actually issued is not in this batch.
* Judgment facts ("indispensáveis", "relevante interesse económico e social", sectors "a definir pelo Conselho de
  Ministros", "necessários à concentração") are `Bool` inputs.
* 44 d): the deduction is read as purchases minus sales of the same securities in the year, floored at 0 and capped at
  250 000$00, conditional on the 3-year holding (a `Bool`; the text does not say how a later sale is clawed back).
* 46 c): "3 últimos exercícios" are the three exercises before the concentration (offset 1-3); the deductions over
  the first 5 exercises of the new company may not exceed the undeducted losses (`art46cPlanValid`).
* 64 n.º 2: "no decurso dos 15 dias seguintes" is counted in calendar days from the entry into force inclusive to
  entry + 15. Art. 67 needs the holiday calendar, which is a parameter; with no holiday on 1-3-1985 the law enters into
  force on Friday 1985-03-01 and the last request day is 1985-03-16 (`art64_window_without_holidays`).
* 65 n.º 2 f): "com exclusão das despesas administrativas e «Pensões e reformas» da dotação do Ministério das Finanças
  e do Plano" can mean that both items are carved out of the exception (so they are cut), or that MFP "Pensões e
  reformas" is a further excepted item. `art65Excepted` takes the reading as a flag (note, not a finding).

## Findings
* 57 n.º 2 deducts "a verba referida no artigo 54.º" before the 60/40 split, but art. 54 of this law (tax offences
  authorization) names no amount; the amount carved out of the FEF is in art. 58 (3 milhões de contos for school
  transport and social action, also referred to by n.º 3 as "o artigo seguinte"). Read literally, nothing is deducted
  and the split covers the whole FEF; on the corrected reading 1 800 000 contos less go to current transfers and
  1 200 000 contos less to capital transfers (`art57_readings_differ`). Art. 60 (300 000 contos of financial aid to
  local authorities) is a less likely target, since it is not said to come out of the FEF; under any reading other
  than the literal one, some amount is deducted that the literal text does not identify.

## Notes (not findings)
* 61 n.º 2: a 1985 rule whose December obligation falls due on 1986-01-10 (`art61_december_due_1986`).
* 59 relies on the same school-transport amount as 57/58 ("deduzido da verba destinada aos transportes escolares").

## Left out
Arts. 48 and 50 are triaged as superseded (deadlines extended to 31-12-1985 only). 45 b) only points to the CCI and
CIMV regimes; 57 n.º 4 leaves the percentage open (parameter); 62 n.º 2 and 64 n.º 1 carry no decidable condition.
-/

namespace Law.Acts.Lei_2_B_1985.P014

open Law

/-- Escudos (1 conto = 1000 escudos). -/
abbrev Escudos := Int

def contos (n : Int) : Escudos := n * 1000

/-- 31 December 1985, the cut-off used throughout the 1985 Budget. -/
def endOf1985 : Date := ⟨1985, 12, 31⟩

/-! ## Article 43 -/

/-- Source: Lei 2-B/1985 [decreto] art. 43 a) (vigor 1985-04-19). The Lei 36/77 art. 4 deadline may be extended,
but not beyond 31-12-1985. -/
def art43aExtensionAuthorized (newDeadline : Date) : Bool :=
  decide (newDeadline ≤ endOf1985)

/-- Source: Lei 2-B/1985 [decreto] art. 43 b) (vigor 1985-04-19). The benefits may be extended to a public
enterprise that signs a saneamento agreement under DL 353-C/77 by 31-12-1985. -/
def art43bEligible (publicEnterprise underDL353C77 : Bool) (agreement : Date) : Bool :=
  publicEnterprise && underDL353C77 && decide (agreement ≤ endOf1985)

/-- Source: Lei 2-B/1985 [decreto] art. 43 c) (vigor 1985-04-19). Until the law of DL 125/79 art. 12 is published,
PAREMPRESA-assisted firms may get the Lei 36/77 / 39/77 benefits that prove indispensable to their recovery. -/
def art43cGrantable (assistedByParempresa lawPublished indispensable : Bool) : Bool :=
  assistedByParempresa && !lawPublished && indispensable

/-! ## Article 44 -/

/-- Source: Lei 2-B/1985 [decreto] art. 44 b) (vigor 1900-01-01). Capital-tax rate on dividends of listed companies,
reduced by 50 % (exact when the milli-percent rate is even). -/
def art44bDividendRate (normalRate : Rate) (listed : Bool) : Rate :=
  if listed then normalRate / 2 else normalRate

/-- Source: Lei 2-B/1985 [decreto] art. 44 c) (vigor 1900-01-01). Share of dividends counted in the imposto
complementar, secção A, base: 50 % for listed companies, in units of half-escudos (exact). -/
def art44cTaxableDividendHalves (dividend : Escudos) (listed : Bool) : Int :=
  if listed then dividend else 2 * dividend

/-- Source: Lei 2-B/1985 [decreto] art. 44 d) (vigor 1900-01-01). Annual cap of the deduction: 250 000$00. -/
def art44dCap : Escudos := 250000

/-- Source: Lei 2-B/1985 [decreto] art. 44 d) (vigor 1900-01-01). Deduction from the global net income for
investment in listed shares: purchases net of sales of the same shares, capped at 250 000$00, only if the shares are
held for at least 3 years. -/
def art44dDeduction (purchases sales : Escudos) (heldThreeYears : Bool) : Escudos :=
  if heldThreeYears then min art44dCap (max 0 (purchases - sales)) else 0

/-- Source: Lei 2-B/1985 [decreto] art. 44 a), e) and f) (vigor 1900-01-01). Exemptions: capital tax and imposto
complementar A on investment-fund income; stamp duty on capital increases of listed companies (incorporation or
cash); stamp duty of TGIS arts. 120-A and 141 on securities operations made on the exchange. -/
inductive Art44Exemption where
  | fundIncome
  | listedCapitalIncrease
  | exchangeOperation
  | reporte
  deriving DecidableEq, Repr

/-- Source: Lei 2-B/1985 [decreto] art. 44 g) (vigor 1900-01-01). Stamp-duty exemption for reporte: purchase and
simultaneous forward resale with the same entity, buyer taxed in contribuição industrial for that activity, and
seller a credit or parabanking institution (cumulative). -/
def art44gReporteExempt (purchaseAndResale sameEntity buyerInContribuicaoIndustrial sellerCreditOrParabank : Bool) :
    Bool :=
  purchaseAndResale && sameEntity && buyerInContribuicaoIndustrial && sellerCreditOrParabank

theorem art44d_le_cap (p s : Escudos) (h : Bool) : art44dDeduction p s h ≤ art44dCap := by
  unfold art44dDeduction art44dCap Escudos at *; split <;> omega

theorem art44d_nonneg (p s : Escudos) (h : Bool) : 0 ≤ art44dDeduction p s h := by
  unfold art44dDeduction art44dCap Escudos at *; split <;> omega

/-- Sales of the same shares reduce the deduction one-for-one below the cap: the deduction is monotone in purchases
and antitone in sales. -/
theorem art44d_mono (p p' s : Escudos) (h : Bool) (hp : p ≤ p') :
    art44dDeduction p s h ≤ art44dDeduction p' s h := by
  unfold art44dDeduction art44dCap Escudos at *; split <;> omega

/-! ## Article 45 -/

/-- Source: Lei 2-B/1985 [decreto] art. 45 a) (vigor 1900-01-01). Stamp duty on the incorporation of an investment
bank: 50 % of the normal duty, in half-escudos (exact). -/
def art45aIncorporationDutyHalves (normalDuty : Escudos) : Int := normalDuty

/-- Source: Lei 2-B/1985 [decreto] art. 45 c) (vigor 1900-01-01). Exemption (total or partial, as a rate in
milli-percent up to 100 %) from capital tax B and imposto complementar on investment-bank bond interest, only when
the proceeds finance investment projects of relevant economic and social interest. -/
def art45cExemptionAllowed (proceedsToRelevantProjects : Bool) (exemptShare : Rate) : Bool :=
  decide (0 ≤ exemptShare ∧ exemptShare ≤ 100000) && (proceedsToRelevantProjects || exemptShare == 0)

/-! ## Article 46 -/

/-- Source: Lei 2-B/1985 [decreto] art. 46 (vigor 1900-01-01). Last date for the reorganisation by concentration. -/
def art46Deadline : Date := ⟨1986, 12, 31⟩

/-- Source: Lei 2-B/1985 [decreto] art. 46 (vigor 1900-01-01). Scope: firms of sectors defined by the Council of
Ministers that reorganise by concentration by 31-12-1986. -/
def art46InScope (sectorDefinedByCM : Bool) (concentration : Date) : Bool :=
  sectorDefinedByCM && decide (concentration ≤ art46Deadline)

/-- Source: Lei 2-B/1985 [decreto] art. 46 a) and b) (vigor 1900-01-01). Sisa exemption for property transfers
necessary to the concentration; mais-valias exemption on gains from the concentration and from capital increases
for the reorganisation. -/
def art46abExempt (inScope necessaryOrForReorganisation : Bool) : Bool :=
  inScope && necessaryOrForReorganisation

/-- Source: Lei 2-B/1985 [decreto] art. 46 c) (vigor 1900-01-01). A loss of a concentrated firm may be deducted if
it arose in one of the 3 exercises before the concentration (offset 1-3), is not yet deducted, and the deduction is
made in one of the first 5 exercises (1-5) of the resulting firm. -/
def art46cDeductible (inScope : Bool) (lossOffset : Nat) (alreadyDeducted : Bool) (newExercise : Nat) : Bool :=
  inScope && decide (1 ≤ lossOffset ∧ lossOffset ≤ 3) && !alreadyDeducted &&
    decide (1 ≤ newExercise ∧ newExercise ≤ 5)

/-- Source: Lei 2-B/1985 [decreto] art. 46 c) (vigor 1900-01-01). A plan of deductions over the first exercises of
the resulting firm: at most 5 entries, none negative, total not above the undeducted losses. -/
def art46cPlanValid (undeductedLosses : Escudos) (plan : List Escudos) : Bool :=
  decide (plan.length ≤ 5) && plan.all (fun x => decide (0 ≤ x)) && decide (plan.foldr (· + ·) 0 ≤ undeductedLosses)

/-- Source: Lei 2-B/1985 [decreto] art. 46 d) (vigor 1900-01-01). Investment-benefit deductions of the concentrated
firms pass to the resulting firm only if the assets stay in its service and are transferred at book value. -/
def art46dTransferable (inScope assetsStayInService transferredAtBookValue : Bool) : Bool :=
  inScope && assetsStayInService && transferredAtBookValue

/-- A loss from the fourth exercise before the concentration, or a deduction in the sixth exercise, is never
deductible. -/
theorem art46c_window (s : Bool) (k e : Nat) (a : Bool) (h : 3 < k ∨ 5 < e) :
    art46cDeductible s k a e = false := by
  unfold art46cDeductible
  rcases h with h | h
  · have : ¬(1 ≤ k ∧ k ≤ 3) := by omega
    simp [this]
  · have : ¬(1 ≤ e ∧ e ≤ 5) := by omega
    simp [this]

/-! ## Article 57 -/

/-- Source: Lei 2-B/1985 [decreto] art. 57 n.º 1 (vigor 1900-01-01). FEF percentage of State Budget expenditure for
1985: 13,6 %. -/
def art57FefRate : Rate := 13600

/-- Source: Lei 2-B/1985 [decreto] art. 57 n.º 1 (vigor 1900-01-01). FEF from the expenditure base, exact in units
of 10⁻⁵ escudo. -/
def art57FefScaled (expenditureBase : Escudos) : Int := scaled expenditureBase art57FefRate

/-- Source: Lei 2-B/1985 [decreto] art. 58 (vigor 1900-01-01). Amount integrated in the FEF for school transport
and school social action in 1985: 3 milhões de contos. -/
def art58NewCompetences : Escudos := contos 3000000

/-- Source: Lei 2-B/1985 [decreto] art. 57 n.º 2 (vigor 1900-01-01). Split of the FEF, after the deduction, into
current (60 %) and capital (40 %) transfers, in units of 1/100 escudo (exact). -/
def art57Split (fef deduction : Escudos) : Int × Int :=
  ((fef - deduction) * 60, (fef - deduction) * 40)

/-- Source: Lei 2-B/1985 [decreto] art. 57 n.º 2 (vigor 1900-01-01). The deduction "referida no artigo 54.º".
Literal reading: art. 54 (tax offences) names no amount, so 0. Corrected reading: the art. 58 amount. -/
def art57Deduction (literal : Bool) : Escudos := if literal then 0 else art58NewCompetences

theorem art57_split_sums (fef d : Escudos) :
    (art57Split fef d).1 + (art57Split fef d).2 = (fef - d) * 100 := by
  unfold art57Split Escudos at *; simp only; omega

/-- Finding: the two readings of the art. 54 reference differ, for every FEF, by 1 800 000 contos of current and
1 200 000 contos of capital transfers. -/
theorem art57_readings_differ (fef : Escudos) :
    (art57Split fef (art57Deduction true)).1 - (art57Split fef (art57Deduction false)).1 = contos 1800000 * 100 ∧
    (art57Split fef (art57Deduction true)).2 - (art57Split fef (art57Deduction false)).2 = contos 1200000 * 100 := by
  unfold art57Split art57Deduction art58NewCompetences contos Escudos at *; simp only [if_true, Bool.false_eq_true, if_false]
  constructor <;> omega

/-- Source: Lei 2-B/1985 [decreto] art. 57 n.º 3 (vigor 1900-01-01). The 1985 allocation of the Azores and Madeira
municipalities grows over 1984 in the same proportion as the continental FEF net of the new-competences amount:
`islands85 / islands84 = (continent85 - newCompetences) / continent84` (cross-multiplied). -/
def art57IslandsGrowthOk (islands84 islands85 continent84 continent85 newCompetences : Escudos) : Bool :=
  islands85 * continent84 == islands84 * (continent85 - newCompetences)

/-- Source: Lei 2-B/1985 [decreto] art. 57 n.º 4 (vigor 1900-01-01). A monthly deduction from the transfer (in 1985)
is allowed for overdue debts to non-financial public-sector entities or loan defaults, only if defined by a final
judgment and the deduction was requested. -/
def art57n4DeductionAllowed (in1985 qualifyingDebt finalJudgment requested : Bool) : Bool :=
  in1985 && qualifyingDebt && finalJudgment && requested

/-! ## Article 59 -/

/-- Source: Lei 2-B/1985 [decreto] art. 59 (vigor 1900-01-01). Each municipality's 1985 allocation under DL 98/84
art. 7 n.º 1, net of school transport and social action, is at least its 1984 allocation plus 10 % (compared in
tenths of escudo, exact). -/
def art59FloorOk (alloc1984 alloc1985Net : Escudos) : Bool :=
  decide (alloc1985Net * 10 ≥ alloc1984 * 11)

theorem art59_floor_above_1984 (a84 a85 : Escudos) (h0 : 0 ≤ a84) (h : art59FloorOk a84 a85 = true) :
    a84 ≤ a85 := by
  unfold art59FloorOk Escudos at *; simp at h; omega

/-! ## Article 61 -/

/-- Source: Lei 2-B/1985 [decreto] art. 61 n.º 1 (vigor 1900-01-01). Amount for the district assemblies:
300 000 contos. -/
def art61DistrictAssemblies : Escudos := contos 300000

/-- Source: Lei 2-B/1985 [decreto] art. 61 n.º 2 (vigor 1900-01-01). State share of the governos civis receipts in
1985: 15 %. -/
def art61StateShare : Rate := 15000

/-- Source: Lei 2-B/1985 [decreto] art. 61 n.º 2 (vigor 1900-01-01). Delivery deadline for the share of month
`m` of year `y`: day 10 of the following month. -/
def art61DueDate (y m : Nat) : Date :=
  if m = 12 then ⟨y + 1, 1, 10⟩ else ⟨y, m + 1, 10⟩

theorem art61_due_valid (y m : Nat) (h1 : 1 ≤ m) (h2 : m ≤ 12) : (art61DueDate y m).valid = true := by
  unfold art61DueDate Date.valid Date.daysInMonth
  split
  · simp
  · have : m + 1 ≤ 12 := by omega
    have : 1 ≤ m + 1 := by omega
    split <;> (try split) <;> simp_all

/-- Note: the December 1985 share falls due in 1986. -/
theorem art61_december_due_1986 : art61DueDate 1985 12 = ⟨1986, 1, 10⟩ := rfl

/-! ## Article 62 -/

/-- Source: Lei 2-B/1985 [decreto] art. 62 n.º 1 and 3 (vigor 1900-01-01). 1985 financing of junta-de-freguesia
seats up to 500 000 contos, and 23 000 contos assigned to the installing committees of new parishes. -/
def art62WithinLimits (seatsFinancing newParishSupport : Escudos) : Bool :=
  decide (0 ≤ seatsFinancing ∧ seatsFinancing ≤ contos 500000) && newParishSupport == contos 23000

/-! ## Article 63 -/

/-- Source: Lei 2-B/1985 [decreto] art. 63 n.º 3 (vigor 1900-01-01). The Código Administrativo art. 708 § 5.º
percentages are transferred to the entitled municipalities by 30 June (1985). -/
def art63TransferOnTime (transfer : Date) : Bool := decide (transfer ≤ (⟨1985, 6, 30⟩ : Date))

/-- Source: Lei 2-B/1985 [decreto] art. 63 n.º 3 (vigor 1900-01-01). Each municipality's transfer follows the amount
collected in its concelho: shares proportional to collections (cross-multiplied). -/
def art63Proportional (collectedA collectedB transferA transferB : Escudos) : Bool :=
  transferA * collectedB == transferB * collectedA

/-! ## Articles 64 and 67 -/

/-- Source: Lei 2-B/1985 [decreto] art. 67 (vigor 1900-01-01). Entry into force: the first working day of the month
after publication (published 1985-02-28, so from 1985-03-01); `isHoliday` is the holiday calendar (parameter). -/
def art67EntryIntoForce (isHoliday : Date → Bool) : Date :=
  let first : Date := ⟨1985, 3, 1⟩
  let ok (k : Nat) : Bool :=
    let d := first.addDays k
    decide (d.weekday < 5) && !isHoliday d
  match (List.range 15).find? ok with
  | some k => first.addDays k
  | none => first.addDays 15

/-- Source: Lei 2-B/1985 [decreto] art. 64 n.º 2 (vigor 1900-01-01). Debts for taxes created under Lei 21-A/79
art. 31 (renewed by Lei 43/79 art. 6) may be paid in at most 12 monthly instalments without default interest, if
requested within the 15 days after entry into force. -/
def art64InstalmentsAllowed (entry request : Date) (qualifyingTax : Bool) (instalments : Nat) : Bool :=
  qualifyingTax && decide (1 ≤ instalments ∧ instalments ≤ 12) &&
    decide (entry.toDays ≤ request.toDays ∧ request.toDays ≤ entry.toDays + 15)

/-- Source: Lei 2-B/1985 [decreto] art. 64 n.º 2 (vigor 1900-01-01). Default interest on instalments granted under
n.º 2: none. -/
def art64DefaultInterest (allowed : Bool) (normalInterest : Escudos) : Escudos :=
  if allowed then 0 else normalInterest

/-- With no holiday, the law enters into force on Friday 1985-03-01 and a request on 1985-03-16 is in time, one on
1985-03-17 is not. -/
theorem art64_window_without_holidays :
    art67EntryIntoForce (fun _ => false) = ⟨1985, 3, 1⟩ ∧
    art64InstalmentsAllowed ⟨1985, 3, 1⟩ ⟨1985, 3, 16⟩ true 12 = true ∧
    art64InstalmentsAllowed ⟨1985, 3, 1⟩ ⟨1985, 3, 17⟩ true 12 = false := by
  refine ⟨?_, ?_, ?_⟩ <;> decide

/-! ## Article 65 -/

/-- Source: Lei 2-B/1985 [decreto] art. 65 n.º 2 (vigor 1900-01-01). Kinds of appropriation relevant to the cut. -/
inductive Appropriation where
  | debtAmortisation          -- a)
  | debtInterest              -- b)
  | planInvestmentCh50        -- c) capital expenditure of chapter 50
  | mfpExceptionalCh60        -- d) chapter 60 of the MFP budget
  | transfersLocalSnsRail     -- e) local authorities, SNS, railway special regime
  | socialSecurityOther       -- f) Social Security budget expenditure
  | socialSecurityAdmin       -- f) administrative expenditure (carved out of the exception)
  | mfpPensions               -- f) «Pensões e reformas» of the MFP allocation
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 2-B/1985 [decreto] art. 65 n.º 2 (vigor 1900-01-01). Excepted appropriations. `pensionsExcepted`
selects the reading of f) for MFP «Pensões e reformas». -/
def art65Excepted (pensionsExcepted : Bool) : Appropriation → Bool
  | .debtAmortisation | .debtInterest | .planInvestmentCh50 | .mfpExceptionalCh60
  | .transfersLocalSnsRail | .socialSecurityOther => true
  | .socialSecurityAdmin => false
  | .mfpPensions => pensionsExcepted
  | .other => false

/-- Source: Lei 2-B/1985 [decreto] art. 65 n.º 1 (vigor 1900-01-01). The productivity cut: 3 %. -/
def art65Cut : Rate := 3000

/-- Source: Lei 2-B/1985 [decreto] art. 65 n.º 1 and 2 (vigor 1900-01-01). 1985 appropriation after the cut, in
units of 10⁻⁵ escudo: reduced by 3 % if covered by general State revenue and not excepted. -/
def art65AfterCutScaled (pensionsExcepted generalRevenue : Bool) (k : Appropriation) (amount : Escudos) : Int :=
  if generalRevenue && !art65Excepted pensionsExcepted k then
    scaled amount 100000 - scaled amount art65Cut
  else scaled amount 100000

theorem art65_never_increases (p g : Bool) (k : Appropriation) (a : Escudos) (h : 0 ≤ a) :
    art65AfterCutScaled p g k a ≤ scaled a 100000 := by
  unfold art65AfterCutScaled scaled art65Cut Escudos at *; split <;> omega

/-- The two readings of f) differ only for MFP pensions covered by general revenue. -/
theorem art65_readings_differ_only_pensions (g : Bool) (k : Appropriation) (a : Escudos)
    (h : art65AfterCutScaled true g k a ≠ art65AfterCutScaled false g k a) :
    k = .mfpPensions ∧ g = true := by
  cases k <;> cases g <;> simp_all [art65AfterCutScaled, art65Excepted]

end Law.Acts.Lei_2_B_1985.P014
