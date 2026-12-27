import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 66-B/2012 (Orçamento do Estado para 2013), batch 003: arts. 75, 77, 78, 81, 83 to 88, 95, 96, 98, 114, 115,
# 117, 118, 122, 123

## Articles formalized
* art. 75 (contratos de aquisição de serviços): n.ºs 1 to 8, 10, 12 to 17 as Bool decision functions: scope of the
  reduction (n.º 1), its base (n.º 2), aggregation (n.º 3), the binding opinion (n.ºs 4, 5, 10, 15, 16), the
  exceptions (n.ºs 6, 7, 8, 12, 13, 14) and nullity (n.º 17).
* art. 77 (subsídio de férias / 14.º mês of pensioners): n.ºs 1 to 4, 7, 8 (the amount actually paid, the amount
  suspended and remitted to the CGA).
* art. 78 (CES): n.ºs 1 to 9 (brackets, extra rates over 12 and 18 IAS, nature aggregation, floor of 1350 €, who gets
  the money, the two monthly dates).
* art. 81 (aposentação): n.ºs 1, 3, 5, 7, 8 (65 years / 15 years, who is outside, which requests).
* art. 83 (cumulação de pensão e funções públicas): n.ºs 2 to 7.
* art. 84 (suspension of reserve / pré-aposentação in 2013): n.ºs 1 and 2.
* art. 85 (local-authority shares): n.ºs 1 (a, b, c), 4 and 5.
* art. 86 (freguesia presidents): n.º 1.  art. 87 (order of application of the Fundo de Regularização Municipal).
* art. 88 (debts to multimunicipal water/waste systems).  art. 95 (0,1 % retention).
* art. 96 (reduction of arrears): n.ºs 1 and 3 to 7.  art. 98 (municipal borrowing 2013): n.ºs 1 to 4, 6, 7, 8.
* art. 114 (IAS frozen at 419,22 €).  art. 115 (pension freeze).  art. 117 (5 % / 6 % contribution).
* art. 118 (10 % unemployment-benefit increase).  art. 122 (leasing ceiling).  art. 123 (EU-funds advances).

## Modelling choices and readings
* Money is `Cents`, rates `Rate` in milli-percent, products are `Law.scaled` (units of 10⁻⁵ cent)
  where a rate is applied. The text never says how to round, so nothing is rounded, except the share
  of art. 98 n.º 3, which is rounded down to the cent.
* Counting: the law gives no rule for its periods and dates. Those for an act or a report (arts. 78
  n.ºs 8 and 9, 83 n.ºs 2 and 6, 86 n.º 1, 88 n.º 1, 96 n.º 6, 98 n.ºs 4 and 7) run in consecutive
  days, and an end on a Sunday or holiday passes to the next working day (DL 47344/1966 [anexo]
  arts. 279 e) and 296; `Law.Prazos.passaFim`). For art. 83 n.º 2 the other reading is a period of
  an administrative procedure, in working days. Dates that measure a state are not moved (arts. 88
  n.º 2, 96 n.ºs 1, 3 and 4, 115), nor is the end of the 2014 budget year (art. 123, a Wednesday).
  Regional and municipal holidays and tolerância de ponto are not in the calendar.
* Facts the text leaves to someone's judgment or to another act (scope of "Lei 12-A/2008", "serviço essencial",
  "cabimento orçamental", "situações de saúde devidamente atestadas", ...) are `Bool` inputs.
* Art. 75 n.º 1 "idêntico objeto e, ou contraparte": read as "and/or", so one of the two is enough.
* Art. 75 n.º 4 does not mention 2013, but the whole article is about 2013; the opinion is required for contracts
  concluded or renewed in 2013 (input `concludedOrRenewedIn2013`).
* Art. 75 n.º 16: "O cumprimento do DL 107/2012, exceto nos casos previstos na alínea a) do n.º 4 em que se imponha a
  verificação do disposto na alínea a) do n.º 5, dispensa o parecer": read as: compliance dispenses the opinion, and
  the dispensation does not operate for tarefa/avença contracts (n.º 4 a)).
* Art. 75 n.º 6 d) is for renewals only (the text says "renovações"); n.º 7 for renewals, n.º 8 for first
  conclusions ("celebração").
* Art. 77 n.º 4: the amount paid is the lesser of the subsidy and `1188 - 0,98 x pensão`: the text
  imposes a "redução", which cannot raise the subsidy. The other reading takes the formula as the
  amount paid whatever the subsidy, and pays more than a small subsidy. Only for a subsidy equal to
  the monthly pension (the usual 14.º mês) is the scale continuous; the theorems quantify over that
  case. N.º 5 (subvenções vitalícias, "percentagem que resultar ... às pensões de idêntico valor
  anual") is not encoded: it needs an annual-value convention the text does not give.
* Art. 78 n.º 6: the floor is applied to the total contribution: the contribution never takes the net below 1350 €.
  Art. 78 n.º 7: every payment (including the 14.º mês and the Christmas subsidy) is a separate "mensalidade" for the
  bracket (`cesOverPayments`).
* Art. 83 n.º 4: "sem que tenha sido manifestada a opção a que se refere o n.º 2": the pension is
  suspended only once the 10 days of n.º 2 have passed with no option; an option declared late is
  still an option, and one dated after `hoje` does not exist yet. The other reading suspends the
  pension from the start of functions until an option is manifested. The 10 days are also exposed
  as `optionInTime`.
* Art. 88 n.º 2 "vencidas desde o dia 1 de janeiro de 2012": two readings (debts that fell due on or after that day,
  or debts already overdue on it). Both are defined, with the theorem that shows where they differ; the first is the
  one used in `creditPrivilege`.
* Art. 88 n.º 1: "no prazo de 60 dias" has no stated starting point; the start is an input.
* Art. 96 n.º 5: the text lets municipalities replace "as reduções ... referidas no número anterior" by a deposit in
  "o mesmo montante em falta para integral cumprimento das reduções previstas no presente artigo". Whether the
  replacement covers only the IMI-linked reduction of n.º 4 or any shortfall is not settled; the caller says whether
  it covers the obligation (`substitutionCovers`).
* Art. 96: n.º 1 (10 % by the end of 2013) and n.º 3 (5 % by mid-2013, "em acumulação com os já previstos no PAEL")
  are two obligations, each with its own shortfall. The 20 % of n.º 7 is applied to the sum of the
  shortfalls of all the obligations of the article (n.ºs 1, 3 and 4). Whether the 5 % counts towards
  the 10 % is not said.
* Art. 98 n.º 4 "corrigido ... pelo valor das amortizações efetuadas no ano de 2012": replaced or
  increased by the 2012 amortizations; both readings are defined (`CorrectionReading`). The
  correction counts from the day it is made, and before it the pool is that of 2011. It is due "até
  30 de junho", a Sunday in 2013, so by 1 July; a late correction still counts.
* Art. 115: the two regimes have different cut-off dates of grant (1 Jan 2012, general regime; 1 Jan 2013, CGA), as
  the text says.
* Art. 123 n.º 3: the compensation between the two ceilings is read as moving room from one to the other, so with
  the authorisation only the sum is limited.

## Notes (not findings)
* The DB notes record Acórdão do Tribunal Constitucional n.º 187/2013 (Diário da República n.º 78,
  Série I, of 2013-04-22). It declares unconstitutional, with general binding force, art. 77
  (principle of equality) and art. 117 n.º 1 (principle of proportionality). The DB text of art. 117
  is the one in force from 2013-07-25, later than the ruling. Both articles are encoded as the DB
  has them.

## Findings
None.

## Left out
Art. 75 n.ºs 9 and 11 (reference to other acts, organisational). Art. 77 n.ºs 5, 6 and 9. Art. 78 n.º 3 (which benefits count: the amounts handed to the functions are already benefits), n.º 10 and 11 (liability
of the head of the entity, imperative nature). Art. 81 n.ºs 2, 4, 6 (repeals, imperative nature, savings). Art. 83 n.º 8, art. 84
n.º 3 (imperative nature). Art. 85 n.ºs 2, 3, 6 (adjustments and suspension of other laws), and the per-municipality
and per-freguesia maps (mapa xix, xx), which are not in the text. Art. 86 n.º 2. Art. 88 n.º 2 beyond the
privilege condition. Art. 96 n.º 2 (revoked) and n.º 4 beyond its allowed use. Art. 98 n.º 5. Art. 117 n.ºs 2 to 4
(revoked). Art. 123 n.º 5 (regularisation when the Union reimburses).
-/

namespace Law.Acts.Lei_66_B_2012.P003

open Law
open Law.Prazos (addMonths emFalta passaFim)

/-- Euros to cents. -/
def eur (n : Nat) : Int := (n : Int) * 100

/-! ## Article 75 -/

/-- Facts about one contract of acquisition of services. -/
structure ServiceContract where
  entityCovered : Bool
  concludedOrRenewedIn2013 : Bool
  isRenewal : Bool
  sameObjectAs2012 : Bool
  sameCounterpartyAs2012 : Bool
  isAvenca : Bool
  totalValue : Cents
  monthlyValue : Cents

/-- The exceptions of art. 75 and the other facts they rest on. -/
structure Exemptions75 where
  essentialService : Bool
  mixedNotPredominantlyServices : Bool
  serviceAccessoryToGood : Bool
  underFrameworkAgreement : Bool
  betweenCoveredBodiesOrEPE : Bool
  renewalOfLowestPriceTender : Bool
  mneExternalService : Bool
  securityForcesOperational : Bool
  criminalInvestigationServices : Bool
  priorReductionAndFavourableOpinion : Bool
  reducedIn2011And2012WithOpinions : Bool
  quantity : Nat
  quantity2012 : Nat
  valuePaid : Cents
  valuePaid2012 : Cents

/-- Facts for the binding opinion. -/
structure Parecer75 where
  coveredByLei12A : Bool
  higherEducation : Bool
  tarefaOrAvenca : Bool
  compliesDL107 : Bool

/-- Source: Lei 66-B/2012 [corpo] art. 75 n.º 1 (vigor 1900-01-01). Art. 27 applies to contracts of services renewed
or concluded in 2013 with the same object and/or counterparty as a contract in force in 2012, by the listed entities. -/
def art27Applicable (c : ServiceContract) : Bool :=
  c.entityCovered && c.concludedOrRenewedIn2013 && (c.sameObjectAs2012 || c.sameCounterpartyAs2012)

/-- Source: Lei 66-B/2012 [corpo] art. 75 n.º 2 (vigor 1900-01-01). The reduction bears on the total value of the
contract, except for the avenças, where it bears on the monthly amount. -/
def reductionBase (c : ServiceContract) : Cents := if c.isAvenca then c.monthlyValue else c.totalValue

/-- Source: Lei 66-B/2012 [corpo] art. 75 n.º 3 (vigor 1900-01-01). The aggregation reduction of art. 27 n.º 2
applies whenever in 2013 the same counterparty renders more than one service to the same buyer. -/
def aggregationApplies (servicesFromSameCounterpartyToSameBuyer : Nat) : Bool := 1 < servicesFromSameCounterpartyToSameBuyer

/-- Source: Lei 66-B/2012 [corpo] art. 75 n.º 6 (vigor 1900-01-01). The contracts of n.º 6 a) to d), outside n.ºs 1 and 4. -/
def exemptByN6 (c : ServiceContract) (e : Exemptions75) : Bool :=
  e.essentialService || e.mixedNotPredominantlyServices || e.serviceAccessoryToGood || e.underFrameworkAgreement ||
    e.betweenCoveredBodiesOrEPE || (c.isRenewal && e.renewalOfLowestPriceTender)

/-- Source: Lei 66-B/2012 [corpo] art. 75 n.º 7, n.º 8, n.º 12 (vigor 1900-01-01). Further exceptions from n.º 1 (and
from n.º 5 c)): renewal already reduced with a favourable opinion (n.º 7); conclusion reduced in 2011 and 2012 with
opinions and no larger quantity or value than 2012 (n.º 8); the external services of the Ministry of Foreign Affairs
(n.º 12). -/
def exemptByN7N8N12 (c : ServiceContract) (e : Exemptions75) : Bool :=
  (c.isRenewal && e.priorReductionAndFavourableOpinion) ||
    (!c.isRenewal && e.reducedIn2011And2012WithOpinions && decide (e.quantity ≤ e.quantity2012) &&
      decide (e.valuePaid ≤ e.valuePaid2012)) ||
    e.mneExternalService

/-- Source: Lei 66-B/2012 [corpo] art. 75 n.º 1, n.º 6, n.º 7, n.º 8, n.º 12 (vigor 1900-01-01). The reduction applies
when art. 27 applies to the contract and no exception from n.º 1 does. -/
def reductionRequired (c : ServiceContract) (e : Exemptions75) : Bool :=
  art27Applicable c && !exemptByN6 c e && !exemptByN7N8N12 c e

/-- Source: Lei 66-B/2012 [corpo] art. 75 n.º 6, n.º 12, n.º 13, n.º 14 (vigor 1900-01-01). Contracts outside the
binding opinion of n.º 4: n.º 6, the external services of the MNE (n.º 12), the operational needs of the security
forces (n.º 13) and the translation, interpreting and expert services of criminal investigation (n.º 14). -/
def exemptFromParecer (c : ServiceContract) (e : Exemptions75) : Bool :=
  exemptByN6 c e || e.mneExternalService || e.securityForcesOperational || e.criminalInvestigationServices

/-- Source: Lei 66-B/2012 [corpo] art. 75 n.º 16 (vigor 1900-01-01). Compliance with DL 107/2012 dispenses the opinion,
except for the tarefa and avença contracts of n.º 4 a). -/
def dispensedByDL107 (p : Parecer75) : Bool := p.compliesDL107 && !p.tarefaOrAvenca

/-- Source: Lei 66-B/2012 [corpo] art. 75 n.º 4 (vigor 1900-01-01). The binding opinion of the finance member of
Government is needed to conclude or renew a contract of services by a body under Lei 12-A/2008, whoever the
counterparty, except higher-education institutions and the exceptions of n.ºs 6, 12, 13, 14 and 16. -/
def parecerRequired (c : ServiceContract) (e : Exemptions75) (p : Parecer75) : Bool :=
  p.coveredByLei12A && c.concludedOrRenewedIn2013 && !p.higherEducation && !exemptFromParecer c e &&
    !dispensedByDL107 p

/-- Source: Lei 66-B/2012 [corpo] art. 75 n.º 5 (vigor 1900-01-01). The opinion depends on a) no personnel in
mobilidade especial able to do the work, b) the budget-availability declaration, c) compliance with n.º 1 (which is
not asked of a contract that n.º 1 does not reach). -/
def parecerConditionsMet (c : ServiceContract) (e : Exemptions75) (noMobilityPersonnelAvailable budgetDeclaration
    complianceWithN1 : Bool) : Bool :=
  noMobilityPersonnelAvailable && budgetDeclaration && (!reductionRequired c e || complianceWithN1)

/-- Who gives the opinion. -/
inductive ParecerBody
  | financeMember
  | executiveBodyOfTheLocalAuthority
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2012 [corpo] art. 75 n.º 10 (vigor 1900-01-01). In local authorities the opinion is given by the
executive body. -/
def parecerBody (localAuthority : Bool) : ParecerBody :=
  if localAuthority then .executiveBodyOfTheLocalAuthority else .financeMember

/-- Source: Lei 66-B/2012 [corpo] art. 75 n.º 15 (vigor 1900-01-01). A request for the opinion on a contract that
needs authorisation for multi-year charges must carry that authorisation. -/
def requestComplete (needsMultiYearAuthorisation authorisationAttached : Bool) : Bool :=
  !needsMultiYearAuthorisation || authorisationAttached

/-- Source: Lei 66-B/2012 [corpo] art. 75 n.º 17 (vigor 1900-01-01). A contract concluded or renewed in breach of the
article (the reduction not applied when required, or no opinion when it was required) is null. -/
def contractNull (c : ServiceContract) (e : Exemptions75) (p : Parecer75) (reductionApplied parecerGranted : Bool) :
    Bool :=
  (reductionRequired c e && !reductionApplied) || (parecerRequired c e p && !parecerGranted)

/-- A contract exempt under n.º 6 is outside both the reduction and the opinion. -/
theorem n6_exempt_from_reduction_and_parecer (c : ServiceContract) (e : Exemptions75) (p : Parecer75)
    (h : exemptByN6 c e = true) : reductionRequired c e = false ∧ parecerRequired c e p = false := by
  simp [reductionRequired, parecerRequired, exemptFromParecer, h]

/-- The exception of n.º 7 and n.º 8 reaches n.º 1 and n.º 5 c) only: such a contract is not reduced but still needs
the opinion. -/
theorem n7_exempt_from_reduction_still_needs_parecer :
    let c : ServiceContract := ⟨true, true, true, true, true, false, 1000, 100⟩
    let e : Exemptions75 := ⟨false, false, false, false, false, false, false, false, false, true, false, 1, 1, 0, 0⟩
    let p : Parecer75 := ⟨true, false, false, false⟩
    reductionRequired c e = false ∧ parecerRequired c e p = true := by decide

/-- Conversely the exceptions of n.º 13 and n.º 14 reach the opinion only: the contract is still reduced. -/
theorem n13_exempt_from_parecer_still_reduced :
    let c : ServiceContract := ⟨true, true, false, true, true, false, 1000, 100⟩
    let e : Exemptions75 := ⟨false, false, false, false, false, false, false, true, false, false, false, 1, 1, 0, 0⟩
    let p : Parecer75 := ⟨true, false, false, false⟩
    reductionRequired c e = true ∧ parecerRequired c e p = false := by decide

/-! ## Article 77 -/

/-- A pension or similar benefit of one holder. `byDeath`: attributed on death (art. 77 n.º 3 / art. 78 n.º 5).
`capitalRefund`: the part that refunds the beneficiary's own contributions to capital (art. 78 n.º 4). -/
structure Benefit where
  amount : Cents
  byDeath : Bool
  capitalRefund : Cents := 0

/-- Source: Lei 66-B/2012 [corpo] art. 77 n.º 2, n.º 3 (vigor 1900-01-01). The pension of the holder is the sum of all
pensions of the same nature; death pensions are one nature and all the others the other. -/
def natureTotal (ps : List Benefit) (byDeath : Bool) : Cents :=
  (ps.filter (fun p => p.byDeath == byDeath)).foldl (fun s p => s + p.amount) 0

/-- Source: Lei 66-B/2012 [corpo] art. 77 n.º 1, n.º 4 (vigor 1900-01-01). The part of the subsídio de férias (14.º
mês) of a pension that is paid, in units of 10⁻⁵ cent, with no exception: more than 1100 € pays 10 % (90 % is
suspended), 600 € to 1100 € pays the lesser of the subsidy and `1188 - 0,98 x pension` euros, less
than 600 € pays all. -/
def payableCore (pension subsidy : Int) : Int :=
  if 110000 < pension then scaled subsidy 10000
  else if 60000 ≤ pension then
    min (scaled subsidy 100000) ((118800 : Int) * 100000 - scaled pension 98000)
  else scaled subsidy 100000

/-- Source: Lei 66-B/2012 [corpo] art. 77 n.º 1, n.º 8 (vigor 1900-01-01). The paid part, with the suspension only
during the PAEF and not for the pensioners excluded by n.º 8 (DL 127/2011 and military with disability). -/
def payableSubsidy (paefInForce excludedByN8 : Bool) (pension subsidy : Cents) : Int :=
  if paefInForce && !excludedByN8 then payableCore pension subsidy else scaled subsidy 100000

/-- Source: Lei 66-B/2012 [corpo] art. 77 n.º 7 (vigor 1900-01-01). The suspended amount, which the entities that pay
other than the CGA and CNP must hand over to the CGA, free of discount or tax. -/
def suspendedSubsidy (paefInForce excludedByN8 : Bool) (pension subsidy : Cents) : Int :=
  scaled subsidy 100000 - payableSubsidy paefInForce excludedByN8 pension subsidy

/-- Source: Lei 66-B/2012 [corpo] art. 77 n.º 1, n.º 4 (vigor 1900-01-01). Annual receipts of a pensioner with 14
payments of `p` when the subsídio de férias equals the pension: 13 payments in full and the part of n.º 1 / n.º 4. -/
def annualReceiptsWith14 (p : Cents) : Int := 13 * scaled p 100000 + payableCore p p

/-- A pension of 700 € with a subsidy of 300 €, below the 502 € of the formula: all of it is paid
and nothing is suspended. -/
example : payableCore 70000 30000 = scaled 30000 100000 ∧
    suspendedSubsidy true false 70000 30000 = 0 := by
  decide +kernel

/-- A function that never falls from one cent to the next never falls. -/
theorem mono_of_step (f : Int → Int) (h : ∀ p, 0 ≤ p → f p ≤ f (p + 1)) (p : Int) (hp : 0 ≤ p) (n : Nat) :
    f p ≤ f (p + n) := by
  induction n with
  | zero => simp
  | succ k ih =>
    have e : p + ((k + 1 : Nat) : Int) = (p + k) + 1 := by omega
    rw [e]
    exact Int.le_trans ih (h (p + k) (by omega))

/-- The two branches meet at 1100 €: no cliff there when the subsidy equals the pension. -/
theorem payable_continuous_at_1100 : payableCore 110000 110000 = payableCore 110001 110001 - 10000 := by
  decide

/-- And at 600 €: the formula starts from the full amount. -/
theorem payable_continuous_at_600 : payableCore 60000 60000 = scaled 60000 100000 := by
  simp [payableCore, scaled]

/-- Receipts never fall from one cent of pension to the next. -/
theorem annual_receipts_step (p : Int) (hp : 0 ≤ p) : annualReceiptsWith14 p ≤ annualReceiptsWith14 (p + 1) := by
  simp only [annualReceiptsWith14, payableCore, scaled]
  repeat' split
  all_goals omega

/-- Receipts never fall when the pension rises: the steep fall of the subsidy between 600 € and 1100 € (0,98 per euro)
is smaller than the 13 monthly payments that grow with it. -/
theorem annual_receipts_monotone (p q : Int) (hp : 0 ≤ p) (hpq : p ≤ q) :
    annualReceiptsWith14 p ≤ annualReceiptsWith14 q := by
  have := mono_of_step annualReceiptsWith14 annual_receipts_step p hp (q - p).toNat
  have e : p + ((q - p).toNat : Int) = q := by omega
  rwa [e] at this

/-! ## Article 78 -/

/-- Source: Lei 66-B/2012 [corpo] art. 78 n.º 1 (vigor 1900-01-01). The CES of the brackets of n.º 1, in 10⁻⁵ cent:
3,5 % on all from 1350 to 1800 €; 3,5 % on 1800 plus 16 % on the rest up to 3750 €; 10 % on all above 3750 €. -/
def cesBrackets (p : Int) : Int :=
  if p < 135000 then 0
  else if p ≤ 180000 then scaled p 3500
  else if p ≤ 375000 then scaled 180000 3500 + scaled (p - 180000) 16000
  else scaled p 10000

/-- Source: Lei 66-B/2012 [corpo] art. 78 n.º 2 (vigor 1900-01-01). Above 3750 €, in addition: 15 % on the part
between 12 and 18 times the IAS, 40 % on the part above 18 times the IAS. -/
def cesExtra (p ias : Int) : Int :=
  if 375000 < p then
    (if p ≤ 12 * ias then 0
     else if p ≤ 18 * ias then scaled (p - 12 * ias) 15000
     else scaled (6 * ias) 15000 + scaled (p - 18 * ias) 40000)
  else 0

/-- Source: Lei 66-B/2012 [corpo] art. 78 n.º 1, n.º 2, n.º 6 (vigor 1900-01-01). The CES due on a monthly benefit
total `p`: brackets plus extra rates, but never so much that the net falls below 1350 €. -/
def cesDue (p ias : Int) : Int :=
  if p < 135000 then 0 else min (cesBrackets p + cesExtra p ias) (scaled (p - 135000) 100000)

/-- Source: Lei 66-B/2012 [corpo] art. 78 n.º 4, n.º 5 (vigor 1900-01-01). The CES of a holder for one month: each
nature (death / other) is summed separately and taxed on its own; the capital refunded from the own contributions of
an insurance annuity is outside the base. -/
def cesHolder (bs : List Benefit) (ias : Cents) : Int :=
  let base (d : Bool) : Cents :=
    (bs.filter (fun b => b.byDeath == d)).foldl (fun s b => s + (b.amount - b.capitalRefund)) 0
  cesDue (base false) ias + cesDue (base true) ias

/-- Source: Lei 66-B/2012 [corpo] art. 78 n.º 7 (vigor 1900-01-01). Every payment of the year (monthly pensions, the
14.º mês and the Christmas subsidy) is an autonomous monthly amount for the rate. -/
def cesOverPayments (payments : List Cents) (ias : Cents) : Int :=
  payments.foldl (fun s p => s + cesDue p ias) 0

/-- Recipient of the CES. -/
inductive CesRecipient
  | igfss
  | cga
  deriving DecidableEq, Repr

/-- Who pays a pension. -/
inductive PensionPayer
  | socialSecurity
  | cpas
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2012 [corpo] art. 78 n.º 8 (vigor 1900-01-01). The CES goes to the IGFSS for pensions of the
social security system and of the CPAS, and to the CGA in the other cases. -/
def cesRecipient : PensionPayer → CesRecipient
  | .socialSecurity => .igfss
  | .cpas => .igfss
  | .other => .cga

/-- The last day to hand the CES over, passed from a Sunday or holiday.

Source: Lei 66-B/2012 [corpo] art. 78 n.º 8 (vigor 1900-01-01). -/
def cesRemittanceDeadline (due : Date) : Date := passaFim (addMonths ⟨due.y, due.m, 15⟩ 1)

/-- The last day to report to the CGA what was paid in month `m`, passed from a Sunday or holiday.

Source: Lei 66-B/2012 [corpo] art. 78 n.º 9 (vigor 1900-01-01). -/
def cesReportDeadline (y m : Nat) : Date := passaFim ⟨y, m, 20⟩

/-- 15 December and 20 January 2013 are Sundays. -/
example : cesRemittanceDeadline ⟨2013, 11, 30⟩ = ⟨2013, 12, 16⟩ ∧
    cesReportDeadline 2013 1 = ⟨2013, 1, 21⟩ := by
  decide +kernel

/-! ## Article 114 (IAS) -/

/-- Source: Lei 66-B/2012 [corpo] art. 114 a) (vigor 1900-01-01). The IAS of 2013 stays at 419,22 €: the annual
update is suspended during 2013. -/
def iasOf (year : Nat) (updated : Cents) : Cents := if year = 2013 then 41922 else updated

/-- Source: Lei 66-B/2012 [corpo] art. 114 b), c) (vigor 1900-01-01). The updating of the social-security pensions and
of the convergent-protection pensions is suspended during 2013. -/
def pensionUpdateSuspended (year : Nat) : Bool := year == 2013

/-- With the IAS of 2013 the extra rates of art. 78 n.º 2 start above 5030,64 €, well over 3750 €. -/
theorem ias2013_extra_starts_above_3750 : 375000 < 12 * iasOf 2013 0 := by decide

/-- Above the 1350 € line the brackets plus the extra rates grow with the benefit, by at most 50 % of each cent. -/
theorem ces_gross_step (p ias : Int) (hp : 135000 ≤ p) (hias : 31250 ≤ ias) :
    cesBrackets p + cesExtra p ias ≤ cesBrackets (p + 1) + cesExtra (p + 1) ias ∧
    cesBrackets (p + 1) + cesExtra (p + 1) ias ≤ cesBrackets p + cesExtra p ias + 50000 := by
  simp only [cesBrackets, cesExtra, scaled]
  simp only [show ¬ p < 135000 by omega, show ¬ p + 1 < 135000 by omega, if_false]
  repeat' split
  all_goals omega

/-- The CES is continuous: from any monthly amount to the next cent the contribution does not fall and rises by at
most the whole cent (at the 1350 € floor, where the net stays level), so the net benefit never falls as the benefit grows (no cliff where earning more costs more).
This depends on the extra rates beginning above 3750 € (that is, `12 x IAS ≥ 3750 €`, true for the IAS of 2013);
without it the n.º 2 rates would switch on at exactly 3750 €. -/
theorem ces_step (p ias : Int) (hp : 0 ≤ p) (hias : 31250 ≤ ias) :
    cesDue p ias ≤ cesDue (p + 1) ias ∧ cesDue (p + 1) ias ≤ cesDue p ias + 100000 := by
  by_cases h : p + 1 < 135000
  · have h0 : p < 135000 := by omega
    simp only [cesDue, if_pos h, if_pos h0]
    omega
  · by_cases h2 : p < 135000
    · have e : p = 134999 := by omega
      subst e
      simp [cesDue, cesBrackets, cesExtra, scaled]
      decide
    · have g := ces_gross_step p ias (by omega) hias
      simp only [cesDue, if_neg h, if_neg h2, scaled, Int.min_def] at *
      repeat' split
      all_goals omega

/-- The net benefit (benefit minus CES) never falls when the benefit rises. -/
theorem ces_net_monotone (ias : Int) (hias : 31250 ≤ ias) (p : Int) (hp : 0 ≤ p) (n : Nat) :
    scaled p 100000 - cesDue p ias ≤ scaled (p + n) 100000 - cesDue (p + n) ias := by
  induction n with
  | zero => simp
  | succ k ih =>
    have h := ces_step (p + k) ias (by omega) hias
    have e : p + ((k + 1 : Nat) : Int) = (p + k) + 1 := by omega
    rw [e]
    simp only [scaled] at *
    omega

/-- The CES never takes the net benefit below 1350 € when the benefit is at least that much, and never more than the
whole benefit. -/
theorem ces_never_below_floor (p ias : Int) (hp : 135000 ≤ p) :
    scaled 135000 100000 ≤ scaled p 100000 - cesDue p ias := by
  simp only [cesDue, scaled]
  repeat' split
  all_goals omega

/-- The brackets of n.º 1 alone have a cliff at 1350 €: 47,25 € is due on the first cent over the line. Only the floor
of n.º 6 removes it. -/
theorem brackets_cliff_removed_by_floor :
    cesBrackets 134999 = 0 ∧ cesBrackets 135000 = 472500000 ∧ cesDue 135000 41922 = 0 := by
  decide

/-! ## Article 81 -/

/-- Whether the 65 years and 15 years of art. 37 n.º 1 of the Estatuto da Aposentação apply.
`excepted`: the statute of the GNR military, the PSP police staff, the PJ, the prison guards or the
court clerks provides otherwise (n.º 1), or the person is in the armed forces, the Polícia Marítima
or militarised staff (n.º 7). The SEF investigation staff are not in either list: n.º 8 applies the
article to them "sem prejuízo do respetivo regime estatutário", so `excepted` holds for them only
where that statute provides otherwise.

Source: Lei 66-B/2012 [corpo] art. 81 n.º 1, n.º 7, n.º 8 (vigor 1900-01-01). -/
def retirementThresholdApplies (excepted : Bool) : Bool := !excepted

/-- Source: Lei 66-B/2012 [corpo] art. 81 n.º 1 (vigor 1900-01-01). The general retirement threshold: 65 years of age
and 15 years of service. -/
def meetsGeneralThreshold (age serviceYears : Nat) : Bool := decide (65 ≤ age) && decide (15 ≤ serviceYears)

/-- Source: Lei 66-B/2012 [corpo] art. 81 n.º 1, n.º 7, n.º 8 (vigor 1900-01-01). Retirement under this article for a
subscriber of the CGA: the threshold governs only a person who is not excepted from it. -/
def mayRetireUnderArt81 (excepted : Bool) (age serviceYears : Nat) : Bool :=
  retirementThresholdApplies excepted && meetsGeneralThreshold age serviceYears

/-- Source: Lei 66-B/2012 [corpo] art. 81 n.º 5 (vigor 1900-01-01). The article applies only to retirement requests
entered after the entry into force of the law. -/
def art81AppliesToRequest (requestDate entryIntoForce : Date) : Bool := decide (entryIntoForce < requestDate)

/-- Source: Lei 66-B/2012 [corpo] art. 81 n.º 3 (vigor 1900-01-01). The 1 January 2015 of art. 3 n.º 1 of DL 229/2005
is read as 1 January 2013. -/
def dl229ReferenceDate (original : Date) : Date := if original = ⟨2015, 1, 1⟩ then ⟨2013, 1, 1⟩ else original

/-! ## Article 83 -/

/-- The option of a pensioner who takes up paid public functions. -/
inductive Suspension
  | pension
  | remuneration
  deriving DecidableEq, Repr

/-- The last of the 10 days for the option, passed from a Sunday or holiday.

Source: Lei 66-B/2012 [corpo] art. 83 n.º 2 (vigor 1900-01-01). -/
def optionDeadline (start : Date) : Date := passaFim (start.addDays 10)

/-- Source: Lei 66-B/2012 [corpo] art. 83 n.º 2 (vigor 1900-01-01). The option was communicated in time. -/
def optionInTime (start communicated : Date) : Bool := decide (communicated ≤ optionDeadline start)

/-- Source: Lei 66-B/2012 [corpo] art. 83 n.º 5 (vigor 1900-01-01). Pensioners for invalidity or incapacity whose
total pension is under one and a half IAS are outside the article (`2 x pension < 3 x IAS`). -/
def exemptByInvalidity (invalidityPension : Bool) (totalPension ias : Cents) : Bool :=
  invalidityPension && decide (2 * totalPension < 3 * ias)

/-- What is suspended on the day `hoje` for a person who cumulates and started on `start`; `option`
is the choice and the day it was communicated. With no option the pension service suspends the
pension, but only after the 10 days of n.º 2.

Source: Lei 66-B/2012 [corpo] art. 83 n.º 2, n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). -/
def suspendedPayment (cumulating exempt : Bool) (start hoje : Date)
    (option : Option (Suspension × Date)) : Option Suspension :=
  if !cumulating || exempt then none
  else match option.filter (fun o => decide (o.2 ≤ hoje)) with
    | some o => some o.1
    | none => if emFalta (optionDeadline start) hoje none then some .pension else none

/-- Functions started on 7 March 2013: the 10th day is Sunday the 17th, so nothing is suspended up
to Monday the 18th, and the pension from the 19th. An option for the remuneration, communicated on
the 25th, then applies. -/
example : optionDeadline ⟨2013, 3, 7⟩ = ⟨2013, 3, 18⟩ ∧
    [7, 18, 19].map (fun d => suspendedPayment true false ⟨2013, 3, 7⟩ ⟨2013, 3, d⟩ none) =
      [none, none, some .pension] ∧
    suspendedPayment true false ⟨2013, 3, 7⟩ ⟨2013, 3, 25⟩
      (some (.remuneration, ⟨2013, 3, 25⟩)) = some .remuneration := by
  decide +kernel

/-- The last day for the entities that pay pensions to report to the CGA what they paid in month
`m`, passed from a Sunday or holiday.

Source: Lei 66-B/2012 [corpo] art. 83 n.º 6 (vigor 1900-01-01). -/
def pensionReportDeadline (y m : Nat) : Date := passaFim ⟨y, m, 20⟩

/-- 20 January 2013 is a Sunday. -/
example : pensionReportDeadline 2013 1 = ⟨2013, 1, 21⟩ := by decide +kernel

/-- Source: Lei 66-B/2012 [corpo] art. 83 n.º 7 (vigor 1900-01-01). A missed report makes the head of the entity jointly
liable with the beneficiary for the sums the CGA wrongly pays. -/
def headLiable (reportedInTime : Bool) : Bool := !reportedInTime

/-! ## Article 84 -/

/-- Reasons of art. 84 n.º 2. -/
structure Exceptions84 where
  attestedHealth : Bool
  ageOrTimeLimitReached : Bool
  legalConditionsAfter36YearsAnd55 : Bool
  serviceYears : Nat
  age : Nat
  adequacyInRestructuring : Bool
  fullTimeElectiveOffice : Bool
  exclusionFromPromotion : Bool
  conditionsAlreadyMetUnderTransitionalRegime : Bool

/-- Source: Lei 66-B/2012 [corpo] art. 84 n.º 2 (vigor 1900-01-01). The passage to reserve etc. is still allowed for:
a) attested health; b) age or time limit reached, or the legal conditions met after 36 years of service and 55 of age
for the adequacy of staff in a restructuring; c) full-time elective office; d) exclusion from promotions; e) the
conditions already met when the law enters into force under a transitional regime. -/
def exceptionN2 (x : Exceptions84) : Bool :=
  x.attestedHealth ||
    (x.ageOrTimeLimitReached ||
      (x.legalConditionsAfter36YearsAnd55 && decide (36 ≤ x.serviceYears) && decide (55 ≤ x.age) &&
        x.adequacyInRestructuring)) ||
    x.fullTimeElectiveOffice || x.exclusionFromPromotion || x.conditionsAlreadyMetUnderTransitionalRegime

/-- Source: Lei 66-B/2012 [corpo] art. 84 n.º 1, n.º 2 (vigor 1900-01-01). In 2013 the passage to reserve,
pré-aposentação or disponibilidade of the listed corps is suspended, unless one of the exceptions applies. -/
def passageSuspended (year : Nat) (listedCorps : Bool) (x : Exceptions84) : Bool :=
  year == 2013 && listedCorps && !exceptionN2 x

/-! ## Article 85 -/

/-- Source: Lei 66-B/2012 [corpo] art. 85 n.º 1 a) (vigor 1900-01-01). Subvenção geral to the FEF in 2013:
1 752 023 817 €. -/
def fef2013 : Cents := eur 1752023817

/-- Source: Lei 66-B/2012 [corpo] art. 85 n.º 1 b) (vigor 1900-01-01). Subvenção específica to the FSM in 2013:
140 561 886 €. -/
def fsm2013 : Cents := eur 140561886

/-- Source: Lei 66-B/2012 [corpo] art. 85 n.º 1 c) (vigor 1900-01-01). Participation in the IRS of the municipalities in
2013: 402 135 993 €. -/
def irsParticipation2013 : Cents := eur 402135993

/-- Source: Lei 66-B/2012 [corpo] art. 85 n.º 1 (vigor 1900-01-01). The three participations of the municipalities in
2013. -/
def municipalSharesTotal2013 : Cents := fef2013 + fsm2013 + irsParticipation2013

/-- Source: Lei 66-B/2012 [corpo] art. 85 n.º 5 (vigor 1900-01-01). Global amount of the Fundo de Financiamento das
Freguesias in 2013: 184 038 450 €. -/
def fff2013 : Cents := eur 184038450

/-- Uses of the Fundo Social Municipal. -/
inductive FsmUse
  | preSchool
  | firstCycleBasic
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2012 [corpo] art. 85 n.º 4 (vigor 1900-01-01). In 2013 the FSM serves exclusively the
competences of the municipalities in pre-school and first-cycle basic education. -/
def fsmUseAllowed2013 : FsmUse → Bool
  | .preSchool => true
  | .firstCycleBasic => true
  | .other => false

theorem municipal_shares_total : municipalSharesTotal2013 = eur 2294721696 := by decide

/-! ## Article 86 -/

/-- Source: Lei 66-B/2012 [corpo] art. 86 n.º 1 (vigor 1900-01-01). Amount in the State general charges for the
presidents of the juntas de freguesia: 7 394 370 €. -/
def freguesiaPresidentsAmount : Cents := eur 7394370

/-- Source: Lei 66-B/2012 [corpo] art. 86 n.º 1 (vigor 1900-01-01). A freguesia gets a share if it is one of those of
art. 27 n.ºs 1 and 2 of Lei 169/99, its president opted for the permanent (full or half time) regime, and the request
reached the DGAL through the electronic form by the end of the first quarter of 2013. -/
def freguesiaEligible (inScope optedPermanent : Bool) (requestDate : Date) : Bool :=
  inScope && optedPermanent && decide (requestDate ≤ passaFim ⟨2013, 3, 31⟩)

/-- 31 March 2013 is Easter Sunday: a request of 1 April is in time. -/
example : freguesiaEligible true true ⟨2013, 4, 1⟩ = true ∧
    freguesiaEligible true true ⟨2013, 4, 2⟩ = false := by
  decide +kernel

/-- Source: Lei 66-B/2012 [corpo] art. 86 n.º 1 (vigor 1900-01-01). The amount requested by a freguesia: the
remuneration and charges of its president, less the monthly compensation he would have in the non-permanent regime. -/
def freguesiaRequest (remunerationAndCharges nonPermanentCompensation : Cents) : Cents :=
  remunerationAndCharges - nonPermanentCompensation

/-- Source: Lei 66-B/2012 [corpo] art. 86 n.º 1 (vigor 1900-01-01). The amounts distributed fit in the amount
inscribed. -/
def withinFreguesiaAmount (shares : List Cents) : Bool := decide (shares.foldl (· + ·) 0 ≤ freguesiaPresidentsAmount)

/-! ## Article 87 -/

/-- Debts to which the Fundo de Regularização Municipal is applied. -/
inductive FrmDebt
  | supplierOverdueOver90Days
  | otherOverdue
  | mediumLongTermLoanAmortisation
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2012 [corpo] art. 87 a), b) (vigor 1900-01-01). Which of the first two classes an overdue debt falls
in: supplier debts overdue for more than 90 days come first, other overdue debts second. -/
def classifyOverdue (supplier : Bool) (daysOverdue : Nat) : FrmDebt :=
  if supplier && 90 < daysOverdue then .supplierOverdueOver90Days else .otherOverdue

/-- Source: Lei 66-B/2012 [corpo] art. 87 a), b), c) (vigor 1900-01-01). The order of application in 2013: a) suppliers
overdue over 90 days; b) other overdue debts; c) amortisation of medium and long-term loans. -/
def frmRank : FrmDebt → Nat
  | .supplierOverdueOver90Days => 1
  | .otherOverdue => 2
  | .mediumLongTermLoanAmortisation => 3

/-- Source: Lei 66-B/2012 [corpo] art. 87 (vigor 1900-01-01). `a` must be paid from the Fund before `b`. -/
def frmBefore (a b : FrmDebt) : Bool := decide (frmRank a < frmRank b)

/-- The order is total and strict on distinct classes. -/
theorem frm_order_total (a b : FrmDebt) (h : a ≠ b) : frmBefore a b = true ∨ frmBefore b a = true := by
  cases a <;> cases b <;> simp_all [frmBefore, frmRank]

/-! ## Article 88 -/

/-- Source: Lei 66-B/2012 [corpo] art. 88 n.º 1 (vigor 1900-01-01). A local authority with overdue debts to the
multimunicipal water, sanitation or waste systems (or the State-municipality partnerships) that it did not include in
the PAEL must present a regularisation plan. -/
def mustPresentPlan (overdueDebt includedInPAEL : Bool) : Bool := overdueDebt && !includedInPAEL

/-- The last of the 60 days for the plan, passed from a Sunday or holiday. The text does not say
from when they run, so `start` is an input.

Source: Lei 66-B/2012 [corpo] art. 88 n.º 1 (vigor 1900-01-01). -/
def planDeadline (start : Date) : Date := passaFim (start.addDays 60)

/-- From 30 January 2013 the 60th day is Easter Sunday, 31 March. -/
example : planDeadline ⟨2013, 1, 30⟩ = ⟨2013, 4, 1⟩ := by decide +kernel

/-- Reading of "vencidas desde o dia 1 de janeiro de 2012". -/
inductive SinceReading
  | fellDueOnOrAfter
  | alreadyOverdueOn
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2012 [corpo] art. 88 n.º 2 (vigor 1900-01-01). The debt is within the privilege on one of the two
readings of "vencidas desde o dia 1 de janeiro de 2012". -/
def sinceJan2012 : SinceReading → Date → Bool
  | .fellDueOnOrAfter, d => decide (⟨2012, 1, 1⟩ ≤ d)
  | .alreadyOverdueOn, d => decide (d ≤ ⟨2012, 1, 1⟩)

/-- Source: Lei 66-B/2012 [corpo] art. 88 n.º 2 (vigor 1900-01-01). During 2013 the entities managing the multimunicipal
systems have a credit privilege in the deduction to transfers (art. 34 of Lei 2/2007) for the debts overdue since 1 Jan
2012 (first reading). -/
def creditPrivilege (r : SinceReading) (year : Nat) (dueDate : Date) : Bool := year == 2013 && sinceJan2012 r dueDate

/-- The two readings only share the debts due exactly on 1 January 2012; a debt due in mid-2011 is in the second
and not the first, one due in mid-2012 the other way round. -/
theorem since_readings_differ :
    sinceJan2012 .fellDueOnOrAfter ⟨2011, 6, 1⟩ = false ∧ sinceJan2012 .alreadyOverdueOn ⟨2011, 6, 1⟩ = true ∧
    sinceJan2012 .fellDueOnOrAfter ⟨2012, 6, 1⟩ = true ∧ sinceJan2012 .alreadyOverdueOn ⟨2012, 6, 1⟩ = false := by
  decide

/-! ## Article 95 -/

/-- Source: Lei 66-B/2012 [corpo] art. 95 (vigor 1900-01-01). 0,1 % of the FEF of each mainland municipality is
retained as own revenue of the DGAL (units of 10⁻⁵ cent). -/
def fefRetention (mainland : Bool) (fef : Cents) : Int := if mainland then scaled fef 100 else 0

/-! ## Article 96 -/

/-- Source: Lei 66-B/2012 [corpo] art. 96 n.º 1 (vigor 2013-07-25). Local-administration entities must reduce, by the
end of 2013, at least 10 % of the arrears over 90 days registered in SIIAL in September 2012 (units of 10⁻⁵ cent). -/
def requiredReductionEntities (arrears : Cents) : Int := scaled arrears 10000

/-- Source: Lei 66-B/2012 [corpo] art. 96 n.º 3 (vigor 2013-07-25). Municipalities must in addition reduce, by the end of
the first half of 2013, at least 5 % of those arrears (units of 10⁻⁵ cent). -/
def requiredReductionMunicipalities (arrears : Cents) : Int := scaled arrears 5000

/-- Source: Lei 66-B/2012 [corpo] art. 96 n.º 1, n.º 3 (vigor 2013-07-25). The dates by which the two reductions are
due. -/
def reductionDeadlineEntities : Date := ⟨2013, 12, 31⟩

/-- The date of the municipalities' reduction (end of the first half of 2013). -/
def reductionDeadlineMunicipalities : Date := ⟨2013, 6, 30⟩

/-- Uses of the IMI increase of art. 96 n.º 4. -/
inductive ImiUse
  | reduceMediumLongTermDebt
  | payInvoicesRegisteredAt30June2012
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2012 [corpo] art. 96 n.º 4 (vigor 2013-07-25). The IMI revenue increase from the general
evaluation must go to reduce medium and long-term debt and/or pay suppliers registered in SIIAL at 30 June 2012. -/
def imiIncreaseUseAllowed : ImiUse → Bool
  | .reduceMediumLongTermDebt => true
  | .payInvoicesRegisteredAt30June2012 => true
  | .other => false

/-- Source: Lei 66-B/2012 [corpo] art. 96 n.º 5, n.º 6 (vigor 2013-07-25). A municipality within the net-debt limits
of Lei 2/2007 may replace the missing reduction by a deposit with the IGCP of the same amount, made by 15 December 2013.
The amount that counts is the lesser of the deposit and the shortfall (`substitutionCovers`: see header). -/
def depositCounts (withinNetDebtLimit substitutionCovers : Bool) (depositDate : Date)
    (deposit shortfall : Int) : Int :=
  if withinNetDebtLimit && substitutionCovers &&
      decide (depositDate ≤ passaFim ⟨2013, 12, 15⟩) then
    min deposit shortfall
  else 0

/-- 15 December 2013 is a Sunday: a deposit of the 16th counts. -/
example : depositCounts true true ⟨2013, 12, 16⟩ 5 7 = 5 ∧
    depositCounts true true ⟨2013, 12, 17⟩ 5 7 = 0 := by
  decide +kernel

/-- The shortfall of an obligation: what was required less what was achieved, with no negative shortfall. -/
def shortfall (required achieved : Int) : Int := max 0 (required - achieved)

/-- The cut of the State-budget transfers: 20 % of the reduction missing, which is in units of 10⁻⁵
cent; the result is exact, in units of 10⁻¹⁰ cent.

Source: Lei 66-B/2012 [corpo] art. 96 n.º 7 (vigor 2013-07-25). -/
def transferCut (missing : Int) : Int := scaled missing 20000

/-- The cut for all the obligations of the article that were not met: `missing` has the shortfall of
each one (n.ºs 1, 3 and 4).

Source: Lei 66-B/2012 [corpo] art. 96 n.º 1, n.º 3, n.º 4, n.º 7 (vigor 2013-07-25). -/
def transferCutTotal (missing : List Int) : Int := transferCut (missing.foldl (· + ·) 0)

/-- The cut is never more than the missing amount, and is zero when nothing is missing. -/
theorem transfer_cut_le (m : Int) (h : 0 ≤ m) :
    transferCut m ≤ scaled m 100000 ∧ (m = 0 → transferCut m = 0) := by
  simp only [transferCut, scaled]
  constructor <;> omega

/-- A deposit that covers the whole shortfall removes the cut. -/
theorem full_deposit_no_cut (arrears achieved : Cents) :
    transferCut (shortfall (requiredReductionEntities arrears) achieved
      - depositCounts true true ⟨2013, 12, 15⟩ (shortfall (requiredReductionEntities arrears) achieved)
        (shortfall (requiredReductionEntities arrears) achieved)) = 0 := by
  have h : decide ((⟨2013, 12, 15⟩ : Date) ≤ passaFim ⟨2013, 12, 15⟩) = true := by decide +kernel
  simp [depositCounts, h, transferCut, scaled]

/-! ## Article 98 -/

/-- Source: Lei 66-B/2012 [corpo] art. 98 n.º 1 (vigor 1900-01-01). The net-debt limit of a municipality for 2013 is
the lesser of the 2012 limit and the limit of art. 37 n.º 1 of Lei 2/2007. -/
def netDebtLimit2013 (limit2012 limitArt37 : Cents) : Cents := min limit2012 limitArt37

/-- Source: Lei 66-B/2012 [corpo] art. 98 n.º 2 (vigor 1900-01-01). The medium and long-term limit for 2013 is the one
of art. 39 of Lei 2/2007 (input). -/
def mediumLongTermLimit2013 (limitArt39 : Cents) : Cents := limitArt39

/-- Reading of the correction of art. 98 n.º 4. -/
inductive CorrectionReading
  | replaceBy2012
  | addTo2011
  deriving DecidableEq, Repr

/-- The last day for the correction of n.º 4: 30 June 2013 is a Sunday.

Source: Lei 66-B/2012 [corpo] art. 98 n.º 4 (vigor 1900-01-01). -/
def correctionDeadline : Date := passaFim ⟨2013, 6, 30⟩

/-- On the day `hoje`, the correction is overdue.

Source: Lei 66-B/2012 [corpo] art. 98 n.º 4 (vigor 1900-01-01). -/
def correctionMissing (hoje : Date) (correction : Option Date) : Bool :=
  emFalta correctionDeadline hoje correction

/-- The overall amount to share for new medium and long-term loans on the day `hoje`: the 2011
amortisations, corrected by those of 2012 once the correction is made (`correction` is its day),
less 150 million euros.

Source: Lei 66-B/2012 [corpo] art. 98 n.º 3, n.º 4, n.º 8 (vigor 1900-01-01). -/
def rateioPool (r : CorrectionReading) (amort2011 amort2012 : Int) (correction : Option Date)
    (hoje : Date) : Int :=
  (if correction.any (fun c => decide (c ≤ hoje)) then
    match r with
    | .replaceBy2012 => amort2012
    | .addTo2011 => amort2011 + amort2012
  else amort2011) - eur 150000000

/-- Before the correction both readings share the 2011 amortisations. A correction is not overdue on
1 July 2013 and is on the 2nd. -/
example : rateioPool .replaceBy2012 (eur 500000000) (eur 400000000) none ⟨2013, 7, 2⟩ =
      eur 350000000 ∧
    rateioPool .replaceBy2012 (eur 500000000) (eur 400000000) (some ⟨2013, 7, 2⟩) ⟨2013, 7, 2⟩ =
      eur 250000000 ∧
    correctionMissing ⟨2013, 7, 1⟩ none = false ∧ correctionMissing ⟨2013, 7, 2⟩ none = true := by
  decide +kernel

/-- Source: Lei 66-B/2012 [corpo] art. 98 n.º 3 (vigor 1900-01-01). New medium and long-term loans of a municipality
are limited to its share of the pool, proportional to its available borrowing capacity; the exception of n.º 6 (loans
authorised by dispatch of the finance member) is outside the limit. A municipality with no available
capacity gets no share; the share is rounded down to the cent. -/
def newLoanCeiling (pool capacity totalCapacity : Int) : Cents :=
  if pool ≤ 0 ∨ capacity ≤ 0 ∨ totalCapacity ≤ 0 then 0 else pool * capacity / totalCapacity

/-- Source: Lei 66-B/2012 [corpo] art. 98 n.º 3, n.º 6 (vigor 1900-01-01). A planned loan respects the rule if it is
within the ceiling or authorised under the exception of n.º 6. -/
def loanAllowed (ceiling alreadyContracted loan : Cents) (authorisedByDispatch : Bool) : Bool :=
  authorisedByDispatch || decide (alreadyContracted + loan ≤ ceiling)

/-- The last day of the municipalities' report to the DGAL for quarter `q` (1 to 4) of `year`,
passed from a Sunday or holiday.

Source: Lei 66-B/2012 [corpo] art. 98 n.º 7 (vigor 1900-01-01). -/
def quarterlyReportDeadline (year q : Nat) : Date := passaFim (addMonths ⟨year, 3 * q, 15⟩ 1)

/-- Once the correction is made, the two readings of n.º 4 differ by the 2011 amortisations. -/
theorem correction_readings_differ (a b : Int) (c hoje : Date) (h : c ≤ hoje) :
    rateioPool .addTo2011 a b (some c) hoje - rateioPool .replaceBy2012 a b (some c) hoje = a := by
  simp only [rateioPool, Option.any_some, h, decide_true, if_true]
  omega

/-- No municipality's ceiling exceeds the pool when its capacity is part of the total. -/
theorem single_municipality_ceiling_le_pool (pool cap tot : Int) (hp : 0 < pool) (hct : cap ≤ tot) (ht : 0 < tot) :
    newLoanCeiling pool cap tot ≤ pool := by
  simp only [newLoanCeiling]
  split
  · exact Int.le_of_lt hp
  · exact Int.ediv_le_of_le_mul ht (Int.mul_le_mul_of_nonneg_left hct (by omega))

/-! ## Article 115 -/

/-- Pension scheme of art. 115 n.º 1. -/
inductive PensionScheme
  | generalSocialSecurity
  | cga
  deriving DecidableEq, Repr

/-- The exceptions of n.º 3, whose updating is set by portaria. -/
structure Exceptions115 where
  minimumPensionUnder15YearsCareer : Bool
  minimumPensionUpTo18YearsService : Bool
  ressaa : Bool
  nonContributoryOrEquivalent : Bool
  transitionalAgriculturalWorkers : Bool
  permanentIncapacityOrProfessionalDiseaseDeath : Bool
  dependencyComplement : Bool

/-- Source: Lei 66-B/2012 [corpo] art. 115 n.º 3 (vigor 1900-01-01). Some one of the exceptions to the freeze applies. -/
def exemptFromFreeze (x : Exceptions115) : Bool :=
  x.minimumPensionUnder15YearsCareer || x.minimumPensionUpTo18YearsService || x.ressaa ||
    x.nonContributoryOrEquivalent || x.transitionalAgriculturalWorkers ||
    x.permanentIncapacityOrProfessionalDiseaseDeath || x.dependencyComplement

/-- Source: Lei 66-B/2012 [corpo] art. 115 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). In 2013 the nominal value is not updated
for: a) pensions, subsidies and complements of the general scheme of Portaria 320-B/2011 granted before 1 January 2012;
b) those paid by the CGA granted before 1 January 2013; not for pensions indexed to the pay of the active (n.º 2), nor
for the exceptions of n.º 3. -/
def frozenIn2013 (scheme : PensionScheme) (inPortaria320B : Bool) (granted : Date) (indexedToActivePay : Bool)
    (x : Exceptions115) : Bool :=
  inPortaria320B && !indexedToActivePay && !exemptFromFreeze x &&
    match scheme with
    | .generalSocialSecurity => decide (granted < ⟨2012, 1, 1⟩)
    | .cga => decide (granted < ⟨2013, 1, 1⟩)

/-- Source: Lei 66-B/2012 [corpo] art. 115 n.º 2 (vigor 1900-01-01). Pensions indexed to active pay bear the pay
reduction of the law instead, except those updated under art. 12 n.º 1 of DL 43/76. -/
def bearsPayReduction (indexedToActivePay updatedUnderDL43Art12 : Bool) : Bool := indexedToActivePay && !updatedUnderDL43Art12

/-- A pension granted during 2012 is frozen if the CGA pays it, but not if the general scheme does: the cut-off dates
of n.º 1 a) and b) differ. -/
theorem granted_in_2012_frozen_only_for_cga :
    let x : Exceptions115 := ⟨false, false, false, false, false, false, false⟩
    frozenIn2013 .cga true ⟨2012, 6, 1⟩ false x = true ∧
    frozenIn2013 .generalSocialSecurity true ⟨2012, 6, 1⟩ false x = false := by decide

/-! ## Article 117 -/

/-- Source: Lei 66-B/2012 [corpo] art. 117 n.º 1 a) (vigor 2013-07-25). 5 % contribution on the sickness benefits (units
of 10⁻⁵ cent). -/
def sicknessContribution (benefit : Cents) : Int := scaled benefit 5000

/-- Source: Lei 66-B/2012 [corpo] art. 117 n.º 1 b) (vigor 2013-07-25). 6 % contribution on the unemployment benefits of a
previdencial nature (units of 10⁻⁵ cent). -/
def unemploymentContribution (previdencial : Bool) (benefit : Cents) : Int :=
  if previdencial then scaled benefit 6000 else 0

/-! ## Article 118 -/

/-- The household of an unemployment-benefit holder. -/
structure Household where
  bothPartnersHoldBenefit : Bool
  hasDependentChildren : Bool
  singleParentHousehold : Bool
  holderIsSingleParent : Bool
  receivesCourtAlimony : Bool
  otherPartnerLostBenefitUnderN3 : Bool

/-- Source: Lei 66-B/2012 [corpo] art. 118 n.º 1, n.º 3 (vigor 1900-01-01). The majoration applies a) when in the same
household both spouses or partners hold the benefit and have dependent children, and it is kept for the other when one
stops holding it under n.º 3; b) to the single parent holding the benefit with no court-ordered maintenance. -/
def majorationApplies (h : Household) : Bool :=
  (((h.bothPartnersHoldBenefit || h.otherPartnerLostBenefitUnderN3) && h.hasDependentChildren)) ||
    (h.singleParentHousehold && h.holderIsSingleParent && !h.receivesCourtAlimony)

/-- Source: Lei 66-B/2012 [corpo] art. 118 n.º 5 (vigor 1900-01-01). The majoration needs a request and proof of the
conditions. -/
def majorationGranted (h : Household) (requested proved : Bool) : Bool := majorationApplies h && requested && proved

/-- Source: Lei 66-B/2012 [corpo] art. 118 n.º 6 (vigor 1900-01-01). Beneficiaries covered: those receiving the benefit
at the entry into force, those with a pending application, and those who apply during the life of the rule. -/
def inScopeOfMajoration (receivingAtEntry pendingApplication appliesWhileInForce : Bool) : Bool :=
  receivingAtEntry || pendingApplication || appliesWhileInForce

/-- Source: Lei 66-B/2012 [corpo] art. 118 n.º 1, n.º 2 (vigor 1900-01-01). The daily benefit with the 10 % majoration,
for each of the beneficiaries (units of 10⁻⁵ cent). -/
def majoredDailyBenefit (granted : Bool) (daily : Cents) : Int := if granted then scaled daily 110000 else scaled daily 100000

/-! ## Article 122 -/

/-- Source: Lei 66-B/2012 [corpo] art. 122 (vigor 1900-01-01). The Government may meet the charges of public-investment
leasing contracts up to 98 409 000 €. -/
def leasingWithinLimit (total : Cents) : Bool := decide (total ≤ eur 98409000)

/-! ## Article 123 -/

/-- Source: Lei 66-B/2012 [corpo] art. 123 n.º 2 a), n.º 2 b), n.º 3, n.º 4 (vigor 1900-01-01). Treasury advances of EU
funds, counting those made up to 2012, may not exceed at any time 1 500 000 000 € (FEDER, initiatives, Cohesion Fund)
and 430 000 000 € (FEOGA, FEADER, IFOP, FEP); with the authorisation of the member of Government in charge of the
compensating fund only the sum is limited. -/
def advancesWithinLimits (compensationAuthorised : Bool) (feder feoga : Int) : Bool :=
  if compensationAuthorised then decide (feder + feoga ≤ eur 1500000000 + eur 430000000)
  else decide (feder ≤ eur 1500000000) && decide (feoga ≤ eur 430000000)

/-- Source: Lei 66-B/2012 [corpo] art. 123 n.º 6 (vigor 1900-01-01). Advances on ESF programmes by the social-security
funds, counting those since 2007, may not exceed 100 000 000 € at any time. -/
def fseAdvancesWithinLimit (cumulativeSince2007 : Cents) : Bool := decide (cumulativeSince2007 ≤ eur 100000000)

/-- Source: Lei 66-B/2012 [corpo] art. 123 n.º 1, n.º 7 (vigor 1900-01-01). The treasury operations and the ESF
advances must be regularised by the end of the 2014 budget year. -/
def regularisedInTime (date : Date) : Bool := decide (date ≤ ⟨2014, 12, 31⟩)

/-- The authorisation to compensate only relaxes the limits: whatever fits without it fits with it. -/
theorem compensation_only_relaxes (feder feoga : Int) :
    advancesWithinLimits false feder feoga = true → advancesWithinLimits true feder feoga = true := by
  simp only [advancesWithinLimits, eur]
  simp
  intro h1 h2
  omega

end Law.Acts.Lei_66_B_2012.P003
