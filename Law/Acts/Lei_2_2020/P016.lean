import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 2/2020 (Orçamento do Estado para 2020), arts. 77 to 137: autonomous regions, local authorities, social security

## Articles formalized (Lei 2/2020 [decreto])
* art. 77 (regions may not contract net-debt-increasing loans; exceptions n.º 2 to 5 with caps),
  80 n.º 4 (report to the Assembleia by 30 June 2020), 81 n.º 2 (60 % ceiling for rural purchases in 2020),
  85 (cargo tenders by end of June 2020), 91 (50 % State support for the Madeira hospital),
  94 (consultation launched by end of 2020), 101 (municipal and parish transfers, 2020 floor), 102 (variable IRS:
  amount and monthly duodécimos by the 15th), 106 (decentralisation loans: 20 years, conditions a) and b), n.º 2),
  107 (available funds and exclusion from Lei 8/2012: n.º 2, 4, 5, 6, 7, 8), 108 (10 % arrears reduction and retention),
  109 (exceeding the debt limit for concession payments), 117 (FAM loans for concession buy-back),
  120 n.º 8 (EUR 6 000 000 cap), 121 (property-sale revenue budgeting cap), 122 (30 % extension, n.º 4 exception),
  123 (60 % of the borrowing margin for leased goods), 124 (large fires), 127 (20 % deduction cap),
  128 (settlement agreements: 25 years, 180 days, 30 % interest reduction, minimum prepayment),
  131 (offices by 30 June 2020, quarterly reports), 132 (domestic-violence leave: 10 days, subsidy),
  134 (subsequent social unemployment subsidy: 125 % referential), 137 (write-off of social security credits).

## Modelling choices and readings
* Money is `Law.Cents` (an abbreviation of `Int`, written `Int` here so that `omega` sees through it). Values the articles take from elsewhere (GDP, the ordinary percentage of art. 52.º n.º 3 b) of
  Lei 73/2013, the ordinary term limit of art. 51.º n.º 3, the daily IAS, the referential of art. 24.º n.º 2 of
  DL 220/2006, the cap of art. 39.º of Lei 73/2013) are parameters. The map values (mapa XIX, XX) are not in the text.
* Judgment facts (parecer given, "exclusivamente", exceptional and duly reasoned situations, benefits "quantificáveis")
  are `Bool` inputs.
* Art. 77 n.º 2: the 50 % GDP test is applied to the total debt supplied (the caller decides what is counted); it conditions
  only the n.º 2 exceptions, not those of n.º 3, 4 and 5. n.º 3: the 75 M EUR limit is read as cumulative per region.
  n.º 5: the 10 % limit is read as cumulative amount raised in the year against GDP of 2018.
* Art. 101 n.º 6: the floor is the 2019 amount of the columns named; the shortfall is what n.º 7 deducts from the
  amount under art. 35.º n.º 3 b) of Lei 73/2013.
* Art. 102 n.º 2: a 15th that is a Sunday or a holiday passes to the next working day
  (Código Civil, art. 279 e), `passaFim`). So do
  the 180 days of arts. 128 n.º 14 and 132 n.º 1.
* Art. 107 n.º 2: "deduzida dos montantes de receita com caráter pontual" is read as deducted from
  each of the two years before the average (`forecastOk`). The other reading: the one-off revenue of
  both years is deducted whole from the average (`forecastOkDeductedFromAverage`).
  n.º 6: an excluded authority stops sending the map of available funds, but still reports its
  arrears.
  n.º 7 is read as lifting only the n.º 6 exclusion, not the n.º 5 maintenance. n.º 8: effects start after approval of the
  accounts and from the communication date, so on the later of the two (strictly after approval).
* Art. 108 n.º 1: the 10 % come on top of the reduction already due under the PAEL (an input). The
  objective is never below zero.
* Art. 108 n.º 3: the amount retained is the shortfall `registered - objective` (never negative) plus the increase over
  the September 2019 base (the text literally adds it), capped by the art. 39.º limit. Rounding is not stated, none added.
* Art. 109: n.º 5 extends n.os 1 to 4 («os números anteriores») to the agreements. The term of
  n.º 6 is for the «empréstimo previsto no n.º 1», and is applied to them too, as their loan is
  contracted under n.º 1. The other reading: n.º 6 comes after n.º 5, and does not reach them. The
  loan of n.º 8 has neither the conditions of n.º 2 nor the 35 years.
* Art. 109 n.º 2 b) and n.º 3: margins are compared as given; n.º 6 reads the ordinary term as a parameter.
* Art. 121 n.º 2: the text lets the budgeted revenue exceed the average if a contract exists, without a bound; encoded
  literally (the bound is not in the text).
* Art. 122 n.º 1 and 81 n.º 2: the extended percentage is available only to the extent that the part above the ordinary
  percentage is due to the qualifying loans (loans without them must stay within the ordinary percentage).
  n.º 4: the date "até 25 de abril de 2024" is read as qualifying the whole investment.
* Art. 124 n.º 2: as in `Lei_2_2020.P006` art. 318, 4 500 ha is the area of the fire and 10 % is read per concelho.
* Art. 128 n.º 7: the minimum prepayment of one instalment is applied literally, also to a full prepayment.
  n.º 14: the 30 % reduction is rounded down to the cent.
* Art. 132: the subsidy is paid for at most the 10 days of n.º 2 in both cases (the licence mirrors n.º 2).
* Art. 134: the "condição de recursos" is read as per-person income at most the raised referential.
* Art. 137: five alternative grounds (the "ou" lists them). The two that depend on age are only for
  "contribuições, prestações ou rendas".

## Findings
None.

## Left out
Art. 80 n.º 1 to 3, 81 n.º 1 (authorisations and commitments of the Government), 101 n.º 2, 3 and 5, 106 n.º 4 and 5,
107 n.º 1 and 3, 109 n.º 4 (financial-liability equivalence, only noted in a docstring),
120 n.º 1 to 7 (transfer of rights and obligations between entities), 122 n.º 2 and 3, 128 n.º 2 to
5, 8, 9, 11 and 13
(adaptations, payment mechanisms, exclusions and repeals) are not computable and have no
definition. The article-level entries for arts. 80 and 120 cover only the parts encoded.
-/

namespace Law.Acts.Lei_2_2020.P016

open Law
open Law.Prazos (passaFim)

/-- Whole euros as cents. -/
def eur (n : Nat) : Int := (n : Int) * 100

/-! ## Art. 77 -/
namespace Art77

/-- Facts about a loan of an autonomous region (all are judgment or fact inputs). -/
structure Loan where
  raisesNetDebt : Bool
  /-- n.º 2 a): exclusively for projects co-financed by FEEI or EU budget funds. -/
  feeiProjects : Bool
  /-- n.º 2 b): reimbursable subsidies or financial instruments of art. 7.º n.º 1 DL 159/2014. -/
  reimbursable : Bool
  /-- n.º 2 c): exclusively for housing solutions under DL 37/2018. -/
  housing : Bool
  housingCompletion : Date
  /-- n.º 2 d): reconstruction after hurricane Lorenzo (Azores only). -/
  lorenzoReconstruction : Bool
  isAzores : Bool
  /-- n.º 3: funded debt for debt consolidation and clearing arrears. -/
  consolidation : Bool
  authorisedByFinance : Bool
  /-- n.º 4: new loans from banks for the Hospital Central da Madeira. -/
  hospitalLoan : Bool
  isMadeira : Bool
  /-- n.º 5: loan for exceptional COVID-19 financing needs, contracted in the current year. -/
  covidNeed : Bool

/-- Source: Lei 2/2020 [decreto] art. 77 n.º 2 (vigor 2020-07-25). The 50 % of GDP(n-1) condition on the total debt. -/
def totalDebtWithinHalfGdp (totalDebt gdpPrev : Int) : Bool := decide (totalDebt * 100 ≤ 50 * gdpPrev)

/-- Source: Lei 2/2020 [decreto] art. 77 n.º 2 a) to d) (vigor 2020-07-25). Which n.º 2 exception limbs the loan satisfies. -/
def n2Limb (l : Loan) : Bool :=
  l.feeiProjects || l.reimbursable ||
  (l.housing && decide (l.housingCompletion ≤ ⟨2024, 4, 25⟩)) ||
  (l.lorenzoReconstruction && l.isAzores)

/-- Source: Lei 2/2020 [decreto] art. 77 n.º 3 (vigor 2020-07-25). Funded debt for consolidation: authorised, and the
cumulative amount per region (already contracted plus this one) at most EUR 75 000 000. -/
def consolidationOk (l : Loan) (alreadyContracted amount : Int) : Bool :=
  l.consolidation && l.authorisedByFinance && decide (alreadyContracted + amount ≤ eur 75000000)

/-- Source: Lei 2/2020 [decreto] art. 77 n.º 4 (vigor 2020-07-25). Madeira hospital: net debt increase at most EUR 158 700 000. -/
def hospitalOk (l : Loan) (netIncrease : Int) : Bool :=
  l.hospitalLoan && l.isMadeira && decide (netIncrease ≤ eur 158700000)

/-- Source: Lei 2/2020 [decreto] art. 77 n.º 5 (vigor 2020-07-25). COVID needs: cumulative amount raised in the year at most
10 % of the 2018 GDP of the region. -/
def covidOk (l : Loan) (alreadyRaised amount gdp2018 : Int) : Bool :=
  l.covidNeed && decide ((alreadyRaised + amount) * 100 ≤ 10 * gdp2018)

/-- Source: Lei 2/2020 [decreto] art. 77 n.º 1 to 5 (vigor 2020-07-25). A region may contract the loan: either it does not
raise net debt (n.º 1) or one of the exceptions applies (n.º 2 only while total debt is at most 50 % of GDP(n-1)). -/
def permitted (l : Loan) (totalDebt gdpPrev gdp2018 contracted raised amount netIncrease : Int) : Bool :=
  !l.raisesNetDebt ||
  (n2Limb l && totalDebtWithinHalfGdp totalDebt gdpPrev) ||
  consolidationOk l contracted amount ||
  hospitalOk l netIncrease ||
  covidOk l raised amount gdp2018

/-- The n.º 2 exceptions disappear when the total debt exceeds 50 % of GDP(n-1). -/
theorem n2_lost_above_half_gdp (l : Loan) (totalDebt gdpPrev gdp2018 c r a n : Int)
    (h : 50 * gdpPrev < totalDebt * 100) (hr : l.raisesNetDebt = true)
    (h3 : consolidationOk l c a = false) (h4 : hospitalOk l n = false) (h5 : covidOk l r a gdp2018 = false) :
    permitted l totalDebt gdpPrev gdp2018 c r a n = false := by
  have : totalDebtWithinHalfGdp totalDebt gdpPrev = false := by
    unfold totalDebtWithinHalfGdp; simp; omega
  simp [permitted, hr, this, h3, h4, h5]

/-- The consolidation limit is cumulative: a second loan that pushes the total above 75 M is refused. -/
theorem consolidation_cumulative (l : Loan) (c a : Int) (h : eur 75000000 < c + a) :
    consolidationOk l c a = false := by
  unfold consolidationOk; unfold eur at h; simp [eur]; intro _ _; omega

end Art77

/-! ## Art. 80, 85, 94, 131: dated duties -/
namespace Deadlines

/-- Source: Lei 2/2020 [decreto] art. 80 n.º 4 (vigor 1900-01-01). The report to the Assembleia is on time if delivered by 30 June 2020. -/
def reportOnTime (delivered : Date) : Bool := decide (delivered ≤ ⟨2020, 6, 30⟩)

/-- Source: Lei 2/2020 [decreto] art. 85 (vigor 1900-01-01). The cargo-service tenders are opened by the end of June 2020. -/
def cargoTendersOnTime (opened : Date) : Bool := decide (opened ≤ ⟨2020, 6, 30⟩)

/-- Source: Lei 2/2020 [decreto] art. 94 (vigor 1900-01-01). The public consultation is launched by the end of 2020. -/
def cableConsultationOnTime (launched : Date) : Bool := decide (launched ≤ ⟨2020, 12, 31⟩)

/-- Source: Lei 2/2020 [decreto] art. 131 n.º 1 (vigor 1900-01-01). Each district office is created by 30 June 2020. -/
def officeOnTime (created : Date) : Bool := decide (created ≤ ⟨2020, 6, 30⟩)

/-- Source: Lei 2/2020 [decreto] art. 131 n.º 2 (vigor 1900-01-01). One quantitative and qualitative report per quarter of the pilot. -/
def reportsRequired (pilotMonths : Nat) : Nat := pilotMonths / 3

/-- A 12-month pilot needs four reports. -/
theorem twelve_months_four_reports : reportsRequired 12 = 4 := by decide

end Deadlines

/-! ## Art. 81 n.º 2, 122 n.º 1 and 4, 123: borrowing-margin extensions -/
namespace Margin

/-- Whether an extended percentage (60 % for art. 81, 30 % for art. 122) is respected. The ratio of total loans to the
base stays within `extPct`, and the loans not attributable to the qualifying purpose stay within the `ordinaryPct`. -/
def extendedOk (base ordinaryPct extPct : Nat) (nonQualifying qualifying : Int) : Bool :=
  decide (nonQualifying * 100 ≤ (ordinaryPct : Int) * base) &&
  decide ((nonQualifying + qualifying) * 100 ≤ (extPct : Int) * base)

/-- Source: Lei 2/2020 [decreto] art. 81 n.º 2 (vigor 1900-01-01). In 2020 the art. 52.º n.º 3 b) percentage may reach 60 %
exclusively through purchase of rural property for the Santa Rita legalisation, with a joint opinion. -/
def art81Ok (year : Nat) (jointOpinion : Bool) (base ordinaryPct : Nat) (other ruralPurchase : Int) : Bool :=
  decide (year = 2020) && jointOpinion && extendedOk base ordinaryPct 60 other ruralPurchase

/-- Source: Lei 2/2020 [decreto] art. 122 n.º 1 (vigor 1900-01-01). In 2020 the art. 52.º n.º 3 b) percentage may reach
30 % exclusively through loans for urban rehabilitation operations. -/
def art122Ok (year : Nat) (base ordinaryPct : Nat) (other rehabLoans : Int) : Bool :=
  decide (year = 2020) && extendedOk base ordinaryPct 30 other rehabLoans

/-- Source: Lei 2/2020 [decreto] art. 122 n.º 4 (vigor 1900-01-01). The art. 52.º n.º 1 limit may be exceeded by loans used
exclusively for urban-rental programmes and DL 37/2018 housing, the investment to be made by 25 April 2024. -/
def art122n4Ok (exclusivePurpose : Bool) (investmentDone : Date) : Bool :=
  exclusivePurpose && decide (investmentDone ≤ ⟨2024, 4, 25⟩)

/-- Source: Lei 2/2020 [decreto] art. 123 (vigor 1900-01-01). In 2020 municipalities may use up to 60 % of the margin
available at the start of the year, with joint opinion, exclusively to buy leased goods, if the monthly charge of the loan is
strictly below the monthly charge of the current lease. -/
def art123Ok (year : Nat) (jointOpinion exclusiveUse : Bool) (marginStart used loanMonthly leaseMonthly : Int) : Bool :=
  decide (year = 2020) && jointOpinion && exclusiveUse && decide (used * 100 ≤ 60 * marginStart) &&
  decide (loanMonthly < leaseMonthly)

/-- Without any qualifying loan the extended percentage gives nothing over the ordinary one. -/
theorem no_qualifying_no_extension (base ordinaryPct extPct : Nat) (other : Int) :
    extendedOk base ordinaryPct extPct other 0 = true →
    other * 100 ≤ (ordinaryPct : Int) * base := by
  unfold extendedOk; simp; intro h _; exact h

end Margin

/-! ## Art. 91 -/
namespace Art91

/-- Source: Lei 2/2020 [decreto] art. 91 (vigor 1900-01-01). State financial support: 50 % of the cost of construction,
supervision of the works and medical and hospital equipment (rounded down to the cent). -/
def support (construction supervision equipment : Int) : Int :=
  (construction + supervision + equipment) / 2

/-- Support is at most half of the total cost. -/
theorem support_le_half (a b c : Int) : 2 * support a b c ≤ a + b + c := by
  unfold support; omega

end Art91

/-! ## Art. 101 and 102 -/
namespace Art101

/-- Source: Lei 2/2020 [decreto] art. 101 n.º 1 a) (vigor 2020-07-25). General subvention to the FEF: EUR 2 148 744 443. -/
def fef : Int := eur 2148744443
/-- Source: Lei 2/2020 [decreto] art. 101 n.º 1 b) (vigor 2020-07-25). Specific subvention to the FSM: EUR 163 325 967. -/
def fsm : Int := eur 163325967
/-- Source: Lei 2/2020 [decreto] art. 101 n.º 1 c) (vigor 2020-07-25). 5 % IRS participation fixed at EUR 530 985 781. -/
def irsParticipation : Int := eur 530985781
/-- Source: Lei 2/2020 [decreto] art. 101 n.º 1 d) (vigor 2020-07-25). 7.5 % VAT participation fixed at EUR 62 158 066. -/
def ivaParticipation : Int := eur 62158066
/-- Source: Lei 2/2020 [decreto] art. 101 n.º 4 (vigor 2020-07-25). Global general subvention for parishes: EUR 228 712 058. -/
def parishSubvention : Int := eur 228712058

/-- Source: Lei 2/2020 [decreto] art. 101 n.º 1 (vigor 2020-07-25). Total of the four municipal participations. -/
def municipalTotal : Int := fef + fsm + irsParticipation + ivaParticipation

/-- Source: Lei 2/2020 [decreto] art. 101 n.º 6 (vigor 2020-07-25). In 2020 each municipality's participation is at least that
of 2019 (columns 3, 4, 5 and 8 of mapa XIX 2019). -/
def floorRespected (computed2020 amount2019 : Int) : Bool := decide (amount2019 ≤ computed2020)

/-- Source: Lei 2/2020 [decreto] art. 101 n.º 6 and 7 (vigor 2020-07-25). Amount guaranteed to the municipality: the larger of
the computed 2020 participation and the 2019 amount. -/
def guaranteed (computed2020 amount2019 : Int) : Int := max computed2020 amount2019

/-- Source: Lei 2/2020 [decreto] art. 101 n.º 7 (vigor 2020-07-25). The top-up is deducted from the amount under
art. 35.º n.º 3 b) of Lei 73/2013 (never negative). -/
def deduction (computed2020 amount2019 : Int) : Int := guaranteed computed2020 amount2019 - computed2020

/-- Source: Lei 2/2020 [decreto] art. 101 n.º 8 (vigor 2020-07-25). The working group concludes by the end of the third quarter. -/
def workingGroupOnTime (concluded : Date) : Bool := decide (concluded ≤ ⟨2020, 9, 30⟩)

/-- The guarantee never gives less than 2019 and never less than the computed amount, and the deduction is exactly the gap. -/
theorem guarantee_props (c p : Int) :
    p ≤ guaranteed c p ∧ c ≤ guaranteed c p ∧ guaranteed c p = c + deduction c p ∧ 0 ≤ deduction c p := by
  unfold deduction guaranteed; omega

/-- A municipality that already reaches its 2019 amount suffers no deduction. -/
theorem no_deduction_when_floor_respected (c p : Int) (h : floorRespected c p = true) : deduction c p = 0 := by
  unfold floorRespected at h; simp at h; unfold deduction guaranteed; omega

end Art101

namespace Art102

/-- Source: Lei 2/2020 [decreto] art. 102 n.º 1 (vigor 1900-01-01). Variable IRS participation: EUR 454 224 243. -/
def variableIrs : Int := eur 454224243

/-- Source: Lei 2/2020 [decreto] art. 102 n.º 2 (vigor 1900-01-01). One duodécimo per month. -/
def duodecimo : Int := variableIrs / 12

/-- Source: Lei 2/2020 [decreto] art. 102 n.º 2 (vigor 1900-01-01). The duodécimo of month `m` (1 to 12) is due by the 15th of that month. -/
def dueDate (m : Nat) : Date := passaFim ⟨2020, m, 15⟩

/-- Source: Lei 2/2020 [decreto] art. 102 n.º 2 (vigor 1900-01-01). A transfer for month `m` is on time if made by the 15th. -/
def onTime (m : Nat) (paid : Date) : Bool := decide (paid ≤ dueDate m)

/-- 15 August 2020 is a Saturday and a holiday; 15 November is a Sunday. -/
example : dueDate 8 = ⟨2020, 8, 17⟩ ∧ dueDate 11 = ⟨2020, 11, 16⟩ := by decide +kernel

/-- Twelve duodécimos add up exactly to the amount (no remainder in cents). -/
theorem twelve_duodecimos_exact : 12 * duodecimo = variableIrs := by decide

end Art102

/-! ## Art. 106 -/
namespace Art106

/-- Source: Lei 2/2020 [decreto] art. 106 n.º 1 b) (vigor 1900-01-01). When the loan pays existing loans or leases, the
present value of the total charges of the new loan is strictly lower than that of the debt settled early (residual value
included for leases). -/
def condB (paysExisting : Bool) (pvNew pvOld : Int) : Bool := !paysExisting || decide (pvNew < pvOld)

/-- Source: Lei 2/2020 [decreto] art. 106 n.º 2 (vigor 1900-01-01). Exception to b): the reduction of the present value of the
charges is greater than the variation of the municipality's debt service. -/
def exceptionB (pvNew pvOld serviceVariation : Int) : Bool := decide (serviceVariation < pvOld - pvNew)

/-- Source: Lei 2/2020 [decreto] art. 106 n.º 1 (vigor 1900-01-01). New loan allowed: term at most 20 years (240 months) from
the start of effects, no increase of total debt, and b) (or its n.º 2 exception). -/
def allowed (termMonths : Nat) (raisesTotalDebt paysExisting : Bool) (pvNew pvOld serviceVariation : Int) : Bool :=
  decide (termMonths ≤ 240) && !raisesTotalDebt &&
  (condB paysExisting pvNew pvOld || exceptionB pvNew pvOld serviceVariation)

/-- Source: Lei 2/2020 [decreto] art. 106 n.º 3 (vigor 1900-01-01). The new loan may include the early-settlement penalty
only if the contract to extinguish provides for one that the law allows, and the new charges stay
strictly below the old ones (the end of b)). -/
def penaltyMayBeIncluded (contractHasLawfulPenalty : Bool) (pvNew pvOld : Int) : Bool :=
  contractHasLawfulPenalty && decide (pvNew < pvOld)

/-- The n.º 2 exception can only rescue a loan that fails b) when the debt service varies downward: if the new charges are not
below the old ones, there is no reduction, so the variation must be negative. -/
theorem exception_needs_negative_variation (pvNew pvOld v : Int) (hfail : condB true pvNew pvOld = false)
    (hex : exceptionB pvNew pvOld v = true) : v < 0 := by
  unfold condB at hfail; unfold exceptionB at hex; simp at hfail hex; omega

/-- The term bound is 240 months: 241 months is refused whatever the financial conditions. -/
theorem term_over_20_years_refused (r p : Bool) (a b v : Int) : allowed 241 r p a b v = false := by
  unfold allowed; simp

end Art106

/-! ## Art. 107 -/
namespace Art107

/-- Source: Lei 2/2020 [decreto] art. 107 n.º 2 (vigor 1900-01-01). For entities with arrears on 31 December 2019, the forecast own
effective revenue for the next six months is at most 85 % of the average of the effective revenue collected in the same period
of the two previous years, each less its one-off revenue. -/
def forecastOk (arrearsAtEnd2019 : Bool) (forecast rev1 oneOff1 rev2 oneOff2 : Int) : Bool :=
  !arrearsAtEnd2019 || decide (200 * forecast ≤ 85 * ((rev1 - oneOff1) + (rev2 - oneOff2)))

/-- Source: Lei 2/2020 [decreto] art. 107 n.º 2 (vigor 1900-01-01). The other reading: the one-off
revenue of the two years is deducted whole from the average. -/
def forecastOkDeductedFromAverage (arrearsAtEnd2019 : Bool)
    (forecast rev1 oneOff1 rev2 oneOff2 : Int) : Bool :=
  !arrearsAtEnd2019 || decide (200 * forecast ≤ 85 * (rev1 + rev2 - 2 * (oneOff1 + oneOff2)))

/-- EUR 100 and EUR 140, of which 40 one-off: the ceiling is EUR 85, and EUR 68 in the other
reading. -/
example : [8500, 8501].map (forecastOk true · 10000 0 14000 4000) = [true, false] ∧
    [6800, 6801].map (forecastOkDeductedFromAverage true · 10000 0 14000 4000) = [true, false] := by
  decide

/-- Source: Lei 2/2020 [decreto] art. 107 n.º 4 (vigor 1900-01-01). In 2020 commitments exceeding available funds do not bar
applications to co-financed projects. -/
def commitmentBarsApplication (year : Nat) (exceedsFunds : Bool) : Bool := !(decide (year = 2020)) && exceedsFunds

/-- Source: Lei 2/2020 [decreto] art. 107 n.º 5 (vigor 1900-01-01). A local authority excluded in 2019 stays excluded in 2020
unless on 31 December 2019 it breached the debt limits (art. 52.º, art. 55.º n.º 8 of Lei 73/2013). -/
def keepsExclusion (excluded2019 metLimitsEnd2019 : Bool) : Bool := excluded2019 && metLimitsEnd2019

/-- Source: Lei 2/2020 [decreto] art. 107 n.º 6 and 7 (vigor 1900-01-01). In 2020 an authority is excluded if on 31 December
2019 it met the reporting duties and debt limits, except a municipality or parish whose arrears over 90 days rose between
September 2018 and 31 December 2019. -/
def newExclusion (reportsMet limitsMet isMunicipalityOrParish arrearsOver90Rose : Bool) : Bool :=
  reportsMet && limitsMet && !(isMunicipalityOrParish && arrearsOver90Rose)

/-- Source: Lei 2/2020 [decreto] art. 107 n.º 5 to 7 (vigor 1900-01-01). Excluded from Lei 8/2012 and DL 127/2012 in 2020. -/
def excluded2020 (excluded2019 reportsMet limitsMet isMunicipalityOrParish arrearsOver90Rose : Bool) : Bool :=
  keepsExclusion excluded2019 limitsMet ||
  newExclusion reportsMet limitsMet isMunicipalityOrParish arrearsOver90Rose

/-- Source: Lei 2/2020 [decreto] art. 107 n.º 8 (vigor 1900-01-01). The exclusion produces effects strictly after approval of
the accounts and from the date the DGAL was told the limits were met. -/
def exclusionInEffect (t approval communication : Date) : Bool := decide (approval < t) && decide (communication ≤ t)

/-- An authority that breached the limits is never excluded in 2020. -/
theorem breach_never_excluded (e r m a : Bool) : excluded2020 e r false m a = false := by
  simp [excluded2020, keepsExclusion, newExclusion]

/-- On the n.º 7 reading, a municipality or parish whose arrears rose loses the n.º 6 route but keeps the n.º 5 route if it was
excluded in 2019: the n.º 7 carve-out does not touch n.º 5. -/
theorem n7_does_not_reach_n5 (r m : Bool) :
    excluded2020 true r true m true = true := by
  simp [excluded2020, keepsExclusion]

end Art107

/-! ## Art. 108 -/
namespace Art108

/-- Source: Lei 2/2020 [decreto] art. 108 n.º 1 (vigor 1900-01-01). The most arrears over 90 days at
the end of 2020: those registered in SIIAL in September 2019, less 10 % and less the reduction
already due under the PAEL. -/
def arrearsObjective (base paelReduction : Int) : Int := max 0 (base * 9 / 10 - paelReduction)

/-- Source: Lei 2/2020 [decreto] art. 108 n.º 1 and 2 (vigor 1900-01-01). The entity meets the
objective; municipalities under an adjustment programme (Lei 53/2014) are exempt. -/
def reductionMet (adjustmentProgramme : Bool) (base paelReduction endArrears : Int) : Bool :=
  adjustmentProgramme || decide (endArrears ≤ arrearsObjective base paelReduction)

/-- Source: Lei 2/2020 [decreto] art. 108 n.º 3 (vigor 1900-01-01). Amount retained from State transfers on non-compliance:
shortfall against the objective plus the increase over the base, capped by `cap` (art. 39.º of Lei 73/2013). -/
def retention (adjustmentProgramme : Bool) (base paelReduction endArrears cap : Int) : Int :=
  if reductionMet adjustmentProgramme base paelReduction endArrears then 0
  else min cap ((endArrears - arrearsObjective base paelReduction) + max 0 (endArrears - base))

/-- EUR 1 000 in September 2019 and EUR 200 due under the PAEL: with EUR 900 at the end, EUR 200 are
missing. -/
example : reductionMet false 100000 20000 90000 = false ∧
    retention false 100000 20000 90000 1000000 = 20000 := by decide

/-- Source: Lei 2/2020 [decreto] art. 108 n.º 4 (vigor 1900-01-01). The contribution to the FAM does not count in the total debt
limit of art. 52.º n.º 1 of Lei 73/2013. -/
def debtForLimit (totalDebt famContribution : Int) : Int := totalDebt - famContribution

/-- The integer test equals the 10 % cut on top of the PAEL, stated with cross-multiplication. -/
theorem reduction_iff_ten_percent_plus_pael (base pael e : Int) (h : 10 * pael ≤ 9 * base) :
    reductionMet false base pael e = true ↔ 10 * (e + pael) ≤ 9 * base := by
  simp only [reductionMet, arrearsObjective, Bool.false_or, decide_eq_true_eq]
  omega

/-- Compliance means no retention. -/
theorem no_retention_if_met (p : Bool) (b r e c : Int) (h : reductionMet p b r e = true) :
    retention p b r e c = 0 := by
  unfold retention; simp [h]

end Art108

/-! ## Art. 109 -/
namespace Art109

/-- Facts of a loan that exceeds the art. 52.º n.º 1 limit. -/
structure Case where
  /-- n.º 1 a) (final judicial or arbitral decision) or n.º 5 (homologated agreement on situations
  before 2019-12-31, reflected in the municipality's 2019 accounts). -/
  courtOrAgreement : Bool
  /-- n.º 1 b): buy-back ending all liabilities, with Finance opinion. -/
  buyBackWithOpinion : Bool
  /-- n.º 8: acquisition of a private shareholding in a municipal company, qualified by Finance as a financial operation. -/
  shareholdingQualified : Bool
  exclusivePurpose : Bool

/-- Source: Lei 2/2020 [decreto] art. 109 n.º 1, 5 and 8 (vigor 1900-01-01). The loan may exceed the limit if used exclusively
for one of the listed purposes. -/
def purposeOk (c : Case) : Bool :=
  c.exclusivePurpose && (c.courtOrAgreement || c.buyBackWithOpinion || c.shareholdingQualified)

/-- Source: Lei 2/2020 [decreto] art. 109 n.º 2 (vigor 1900-01-01). Conditions at signing: present value of the charges at most
the payments due, and available margin at that moment at least the margin at the start of 2020. -/
def signingOk (pvCharges payments marginNow marginStart2020 : Int) : Bool :=
  decide (pvCharges ≤ payments) && decide (marginStart2020 ≤ marginNow)

/-- Source: Lei 2/2020 [decreto] art. 109 n.º 3 and 4 (vigor 1900-01-01). At the end of 2020, excluding the loan, the margin is
at least that of the start of the year; failing it is treated as exceeding the limit for financial liability. -/
def endOfYearOk (marginEnd2020ExclLoan marginStart2020 : Int) : Bool := decide (marginStart2020 ≤ marginEnd2020ExclLoan)

/-- Source: Lei 2/2020 [decreto] art. 109 n.º 6 (vigor 1900-01-01). Term: that of art. 51.º n.º 3 of Lei 73/2013 (parameter, in
months), or in exceptional duly reasoned cases up to 35 years (420 months). -/
def termOk (ordinaryMaxMonths termMonths : Nat) (exceptionalReasoned : Bool) : Bool :=
  decide (termMonths ≤ ordinaryMaxMonths) || (exceptionalReasoned && decide (termMonths ≤ 420))

/-- Source: Lei 2/2020 [decreto] art. 109 n.º 7 (vigor 1900-01-01). The art. 52.º n.º 3 a) obligation is not waived, unless the
municipality accessed the FAM (Lei 53/2014). -/
def art52n3aStillApplies (accessedFam : Bool) : Bool := !accessedFam

/-- Source: Lei 2/2020 [decreto] art. 109 n.º 1 and 5 (vigor 1900-01-01). The loan is one of n.º 1
or of an agreement of n.º 5, to which the conditions of n.º 2 and 6 apply. -/
def underN1 (c : Case) : Bool := c.courtOrAgreement || c.buyBackWithOpinion

/-- Source: Lei 2/2020 [decreto] art. 109 n.º 1, 2, 5, 6 and 8 (vigor 1900-01-01). The exceptional
loan is validly signed. -/
def loanOk (c : Case) (pvCharges payments marginNow marginStart2020 : Int)
    (ordinaryMaxMonths termMonths : Nat) (exceptionalReasoned : Bool) : Bool :=
  purposeOk c && (!underN1 c ||
    (signingOk pvCharges payments marginNow marginStart2020 &&
      termOk ordinaryMaxMonths termMonths exceptionalReasoned))

/-- The margin fell from EUR 5 M to EUR 4 M: it bars the loan of n.º 1, and not that of n.º 8. -/
example : loanOk ⟨false, false, true, true⟩ 0 0 (eur 4000000) (eur 5000000) 240 240 false = true ∧
    loanOk ⟨true, false, false, true⟩ 0 0 (eur 4000000) (eur 5000000) 240 240 false = false := by
  decide

/-- A loan of n.º 1 whose present-value charges exceed the payments it finances is never valid. -/
theorem charges_above_payments_refused_n1 (c : Case) (pv pay m0 m1 : Int) (o t : Nat) (e : Bool)
    (hc : underN1 c = true) (h : pay < pv) : loanOk c pv pay m0 m1 o t e = false := by
  have hs : signingOk pv pay m0 m1 = false := by
    simp only [signingOk, Bool.and_eq_false_iff, decide_eq_false_iff_not]
    omega
  simp [loanOk, hc, hs]

/-- No reason takes the loan of n.º 1 beyond the 35 years of n.º 6. The loan of n.º 8 has no such
cap (`loanOk`). -/
theorem term_over_35_years_refused (o t : Nat) (h : 420 < t) (ho : o < t) : termOk o t true = false := by
  unfold termOk; simp; omega

end Art109

/-! ## Art. 117 -/
namespace Art117

/-- Facts about a FAM loan for a concession buy-back. -/
structure Case where
  year : Nat
  /-- a) all liabilities towards the concessionaire end. -/
  extinguishesAll : Bool
  /-- b) Finance opinion attesting compatibility with the debt limits. -/
  financeOpinion : Bool
  /-- n.º 5: the Finance member refuses because the FAM's purposes are harmed. -/
  financeRefuses : Bool
  /-- d) running the services covers the debt service of the loan. -/
  coversDebtService : Bool
  /-- e) need or advantage is clearly shown, with quantifiable benefits. -/
  advantageShown : Bool

/-- Source: Lei 2/2020 [decreto] art. 117 n.º 1 c) and n.º 2 (vigor 1900-01-01). The 2019 accounts reflect at least the amount
paid for the buy-back; amounts for rebalancing the contract and provisions for risks count. -/
def reflectedInAccounts (reflected paymentAmount : Int) : Bool := decide (paymentAmount ≤ reflected)

/-- Source: Lei 2/2020 [decreto] art. 117 n.º 1 and 5 (vigor 1900-01-01). The FAM may lend in 2020 if conditions a) to e) hold and
the Finance member has not refused. -/
def eligible (c : Case) (reflected paymentAmount : Int) : Bool :=
  decide (c.year = 2020) && c.extinguishesAll && c.financeOpinion && !c.financeRefuses &&
  reflectedInAccounts reflected paymentAmount && c.coversDebtService && c.advantageShown

/-- Source: Lei 2/2020 [decreto] art. 117 n.º 3 and 4 (vigor 1900-01-01). Term at most 35 years (420 months), longer only if the
executive board authorises it in exceptional and duly reasoned situations. -/
def termOk (termMonths : Nat) (boardAuthorisesLonger : Bool) : Bool :=
  decide (termMonths ≤ 420) || boardAuthorisesLonger

/-- A refusal under n.º 5 blocks the loan whatever else holds. -/
theorem refusal_blocks (c : Case) (r p : Int) (h : c.financeRefuses = true) : eligible c r p = false := by
  unfold eligible; simp [h]

/-- Beyond 35 years only the board can authorise. -/
theorem long_term_needs_board (t : Nat) (h : 420 < t) : termOk t false = false := by
  unfold termOk; simp; omega

end Art117

/-! ## Art. 120 n.º 8 -/
namespace Art120

/-- Source: Lei 2/2020 [decreto] art. 120 n.º 8 (vigor 1900-01-01). The environment member may allocate funds from the balance of the
State's paid-up capital of the Polis companies, with Finance authorisation, up to EUR 6 000 000. -/
def allocationOk (financeAuthorised : Bool) (allocatedSoFar amount : Int) : Bool :=
  financeAuthorised && decide (allocatedSoFar + amount ≤ eur 6000000)

end Art120

/-! ## Art. 121 -/
namespace Art121

/-- Source: Lei 2/2020 [decreto] art. 121 n.º 1 (vigor 1900-01-01). Average of the property-sale revenue of the 36 months before
the month of drafting (rounded down). -/
def average36 (sum36Months : Int) : Int := sum36Months / 36

/-- Source: Lei 2/2020 [decreto] art. 121 n.º 1 and 2 (vigor 1900-01-01). The 2021 budget may not carry property-sale revenue above
that average, unless a contract for the sale has been concluded. -/
def budgetOk (budgeted sum36Months : Int) (contractDemonstrated : Bool) : Bool :=
  decide (budgeted ≤ average36 sum36Months) || contractDemonstrated

/-- Source: Lei 2/2020 [decreto] art. 121 n.º 3 (vigor 1900-01-01). If the contract does not materialise in the year, the budgeted
revenue (and the expense that follows) is reduced by the unrealised amount. -/
def reducedBudget (budgeted contractValue realised : Int) : Int := budgeted - (contractValue - realised)

/-- Without a contract, the cap is exactly the 36-month average. -/
theorem no_contract_cap (b s : Int) : budgetOk b s false = true ↔ b ≤ average36 s := by
  unfold budgetOk; simp

end Art121

/-! ## Art. 124 -/
namespace Art124

/-- Source: Lei 2/2020 [decreto] art. 124 n.º 2 (vigor 1900-01-01). A large fire is a rural fire with burnt area of at least 4 500 ha
(whole fire) or at least 10 % of the area of the affected concelho (burnt area in the concelho). -/
def largeFire (isRural : Bool) (burntHa burntInConcelhoHa concelhoHa : Nat) : Bool :=
  isRural && (decide (4500 ≤ burntHa) || decide (concelhoHa ≤ 10 * burntInConcelhoHa))

/-- Source: Lei 2/2020 [decreto] art. 124 n.º 1 (vigor 1900-01-01). In 2020, debt used exclusively to recover areas and facilities
hit by the large fires of 2017 and 2018 may exceed the art. 52.º n.º 1 limits. -/
def mayExceedLimit (year fireYear : Nat) (exclusive isLarge : Bool) : Bool :=
  decide (year = 2020) && exclusive && isLarge && (decide (fireYear = 2017) || decide (fireYear = 2018))

/-- Source: Lei 2/2020 [decreto] art. 124 n.º 3 (vigor 1900-01-01). The municipality must report the detailed debt to the DGAL and
disclose it in the annex to the financial statements. -/
def disclosureDone (toDgal inAnnex : Bool) : Bool := toDgal && inAnnex

/-- A fire that is not rural never qualifies. -/
theorem urban_fire_not_large (a b c : Nat) : largeFire false a b c = false := by
  simp [largeFire]

end Art124

/-! ## Art. 127 -/
namespace Art127

/-- Source: Lei 2/2020 [decreto] art. 127 (vigor 1900-01-01). Cap on deductions under art. 39.º of Lei 73/2013: 20 % of the global
amount of the transfers, excluding the FSM and including variable IRS and VAT (rounded down). -/
def deductionCap (transfersExclFsm : Int) : Int := transfersExclFsm * 20 / 100

/-- Source: Lei 2/2020 [decreto] art. 127 (vigor 1900-01-01). The deduction respects the cap. -/
def deductionOk (deduction transfersExclFsm : Int) : Bool := decide (deduction ≤ deductionCap transfersExclFsm)

/-- The cap is exactly 20 % (cross-multiplied). -/
theorem ok_iff (d t : Int) : deductionOk d t = true ↔ 100 * d ≤ 20 * t := by
  unfold deductionOk deductionCap; simp; omega

end Art127

/-! ## Art. 128 -/
namespace Art128

/-- Source: Lei 2/2020 [decreto] art. 128 n.º 1 (vigor 1900-01-01). Settlement agreements may be concluded during 2020 with a payment
period of at most 25 years (300 months). -/
def agreementOk (concluded : Date) (paymentMonths : Nat) : Bool :=
  decide (concluded.y = 2020) && decide (paymentMonths ≤ 300)

/-- Source: Lei 2/2020 [decreto] art. 128 n.º 6 and 7 (vigor 1900-01-01). Prepayment on an instalment date, not above the debt
outstanding and at least the value of one instalment. -/
def prepaymentOk (onInstalmentDate : Bool) (amount instalment outstanding : Int) : Bool :=
  onInstalmentDate && decide (instalment ≤ amount) && decide (amount ≤ outstanding)

/-- Source: Lei 2/2020 [decreto] art. 128 n.º 14 (vigor 1900-01-01). Within 180 days of entry into force (a parameter), agreements
get a 30 % reduction of the interest due on 31 December 2019 (rounded down); later ones get none. -/
def interestReduction (entryIntoForce concluded : Date) (interestDueEnd2019 : Int) : Int :=
  if decide (concluded ≤ passaFim (entryIntoForce.addDays 180)) then
    interestDueEnd2019 * 30 / 100
  else 0

/-- Source: Lei 2/2020 [decreto] art. 128 n.º 10 (vigor 1900-01-01). Exceeding the art. 52.º limit
because of newly recognised
debt needs the joint order of the Finance, local authorities and environment members. -/
def excessAuthorised (newlyRecognisedDebt jointOrder : Bool) : Bool := newlyRecognisedDebt && jointOrder

/-- Source: Lei 2/2020 [decreto] art. 128 n.º 12 (vigor 1900-01-01). The financial recovery of Lei
73/2013, art. 61, is due in a `financialRupture`, but not where the agreements of n.º 1 are what
takes the authority over the limit. -/
def recoveryProcedureDue (financialRupture overLimitByAgreements : Bool) : Bool :=
  financialRupture && !overLimitByAgreements

example : recoveryProcedureDue true true = false ∧ recoveryProcedureDue true false = true := by
  decide

/-- The reduction never exceeds the interest due. -/
theorem reduction_le (e c : Date) (i : Int) (h : 0 ≤ i) : interestReduction e c i ≤ i := by
  unfold interestReduction; split <;> omega

end Art128

/-! ## Art. 132 -/
namespace Art132

/-- Source: Lei 2/2020 [decreto] art. 132 n.º 2 (vigor 1900-01-01). Justified unpaid absences of a domestic-violence victim forced
to leave home: at most 10 consecutive days. -/
def justifiedDays (daysAbsent : Nat) : Nat := min daysAbsent 10

/-- Source: Lei 2/2020 [decreto] art. 132 n.º 3 and 4 (vigor 1900-01-01). Subsidy: with an employment relationship, days times the
last daily salary; without, days times the daily IAS, at most 10 days. -/
def subsidy (employed : Bool) (daysAbsent : Nat) (lastDailySalary dailyIas : Int) : Int :=
  (justifiedDays daysAbsent : Int) * (if employed then lastDailySalary else dailyIas)

/-- Source: Lei 2/2020 [decreto] art. 132 n.º 1 (vigor 1900-01-01). The Government has 180 days to prepare the leave. -/
def diligencesDeadline (start : Date) : Date := passaFim (start.addDays 180)

/-- The subsidy never covers more than 10 days. -/
theorem subsidy_at_most_ten_days (e : Bool) (d : Nat) (s i : Int) (hs : 0 ≤ s) (hi : 0 ≤ i) :
    subsidy e d s i ≤ 10 * (if e then s else i) := by
  unfold subsidy justifiedDays
  have : (min d 10 : Nat) ≤ 10 := Nat.min_le_right _ _
  have h2 : ((min d 10 : Nat) : Int) ≤ 10 := by exact_mod_cast this
  have h3 : 0 ≤ (if e then s else i) := by split <;> assumption
  exact Int.mul_le_mul_of_nonneg_right h2 h3

end Art132

/-! ## Art. 134 -/
namespace Art134

/-- Source: Lei 2/2020 [decreto] art. 134 n.º 1 (vigor 1900-01-01). Raised referential: that of art. 24.º n.º 2 of DL 220/2006
plus 25 % (rounded down). -/
def raisedReferential (referential : Int) : Int := referential + referential * 25 / 100

/-- Source: Lei 2/2020 [decreto] art. 134 n.º 1 (vigor 1900-01-01). The special condition applies if the beneficiary was 52 or more at
the initial unemployment and meets the conditions of art. 57.º of DL 220/2006 (early old-age pension). -/
def specialCondition (ageAtUnemployment : Nat) (meetsArt57 : Bool) : Bool := decide (52 ≤ ageAtUnemployment) && meetsArt57

/-- Source: Lei 2/2020 [decreto] art. 134 n.º 1 and 2 (vigor 1900-01-01). Means test: with the special condition, per-person income
(household income over members) at most the raised referential, and the other legal requirements are met. -/
def meansTestOk (special : Bool) (referential householdIncome : Int) (members : Nat) (otherRequirements : Bool) : Bool :=
  special && otherRequirements && decide (members ≠ 0) &&
  decide (householdIncome ≤ (members : Int) * raisedReferential referential)

/-- The raised referential is at least the ordinary one. -/
theorem raised_ge (r : Int) (h : 0 ≤ r) : r ≤ raisedReferential r := by
  unfold raisedReferential; omega

/-- Without the age condition the means test is never passed through this route. -/
theorem under_52_no_route (a : Nat) (h : a < 52) (b : Bool) (r i : Int) (m : Nat) (o : Bool) :
    meansTestOk (specialCondition a b) r i m o = false := by
  unfold specialCondition meansTestOk; simp; omega

end Art134

/-! ## Art. 137 -/
namespace Art137

/-- Facts about a social security credit. -/
structure Credit where
  lacksJustification : Bool
  insufficientlyDocumented : Bool
  noSeizableAssets : Bool
  /-- owed for "contribuições, prestações ou rendas" -/
  contributionBenefitOrRent : Bool
  amount : Int
  ageYears : Nat

/-- Source: Lei 2/2020 [decreto] art. 137 (vigor 1900-01-01). The Government may cancel a credit that lacks justification, is
insufficiently documented, or is irrecoverable for lack of seizable assets; and one for
contributions, benefits or rents that is 20 or more years old, or is below EUR 50 and 10 or more
years old. -/
def mayCancel (c : Credit) : Bool :=
  c.lacksJustification || c.insufficientlyDocumented || c.noSeizableAssets ||
  (c.contributionBenefitOrRent &&
    (decide (20 ≤ c.ageYears) || (decide (c.amount < eur 50) && decide (10 ≤ c.ageYears))))

/-- A coima 25 years old, documented and with seizable assets, may not be cancelled; a contribution
may. -/
example : mayCancel ⟨false, false, false, false, 100000, 25⟩ = false ∧
    mayCancel ⟨false, false, false, true, 100000, 25⟩ = true := by decide

/-- EUR 49.99 at 10 years: cancellable; EUR 50.00 at 10 years: not (on age/amount alone). -/
theorem fifty_euro_cliff :
    mayCancel ⟨false, false, false, true, 4999, 10⟩ = true ∧
    mayCancel ⟨false, false, false, true, 5000, 10⟩ = false := by
  decide

/-- Nine years never suffice on age/amount alone, however small the debt. -/
theorem nine_years_not_enough (b : Bool) (a : Int) :
    mayCancel ⟨false, false, false, b, a, 9⟩ = false := by
  simp [mayCancel]

end Art137

end Law.Acts.Lei_2_2020.P016
