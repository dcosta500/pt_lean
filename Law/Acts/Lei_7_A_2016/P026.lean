import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 7-A/2016 (Orçamento do Estado para 2016), batch 026: arts. 48 to 97

## Articles formalized
art. 48 (borrowing above the municipal debt limit for water/sanitation concession judgments or buy-outs), 54 (0,1 %
FEF retention for DGAL), 55 (10 % / 5 % reduction of arrears, exemption, retention, FAM contribution), 57 (variable IRS
share, 415 061 304 € in duodécimos by the 15th), 63 (debt-substitution loans in 2016), 64 (budgeted property-sale
revenue for 2017), 72 n.os 2, 3 (data-exchange deadlines between social security, CGA and AT), 73 (IAS frozen at
419,22 € in 2016), 75 (10 % unemployment-benefit supplement), 77 (0,5 % update of family allowance, 2nd and 3rd
brackets), 78 (3 % update of the disability bonus), 80 (extraordinary benefit for long-term unemployed), 84 (leasing
instalments, 60 000 000 €), 85 (advances of European funds: caps, compensation, deadlines), 86 (treasury unity),
87 (guarantee ceilings), 88 (chapter 60 balances), 90 (financial-assistance programmes), 91 (refugee mechanisms),
93 (net borrowing ceiling), 94 (IHRU borrowing, 30-year term), 95 (gross borrowing ceiling, 50-year term), 96 (15 %
currency exposure), 97 (floating debt).
All 24 articles of the batch are formalized; none is triaged.

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Common`). Values taken from other laws (debt limit and maximum loan
  term of Lei 73/2013 arts. 51 and 52, the art. 39 retention ceiling, the art. 99 amount of this
  law, the IRS-declaration deadline) are inputs, never filled in. Present values of loan charges are
  computed outside.
* Judgment and administrative acts ("situações excecionais e devidamente fundamentadas", despachos, pareceres,
  autorizações, audição) are `Bool` inputs.
* Percentages are kept exact (`scaled`, units of 10⁻⁵ cent) where the text does not round; the arrears reductions of
  art. 55 compare `10 × reduction ≥ arrears` (resp. `20 ×`), i.e. no rounding.
* Art. 55 n.º 2 ("Sem prejuízo do disposto no número anterior ... no mínimo, 5 %"): read as an interim milestone inside
  the 10 % of n.º 1 (`cumpre55`) or as an extra 5 % on top (`cumpre55Cumulativo`); `leituras55_diferem` gives a
  municipality that complies under the first reading and not under the second.
* Art. 63: unlike the later Budget laws, the 2016 text has no exception to condition b) (debt service must fall);
  `substituicao63_exige_reducao_servico` shows that a loan which lowers the present value but raises debt service is
  refused.
* Art. 63 n.º 2: the part of the new loan that pays the early-repayment penalty is out of the
  total-debt test of n.º 1 a), when condition c) holds; otherwise the authorisation of n.º 2 would
  have no effect. The strict reading counts it (`penalizacao := 0`).
* Art. 64 n.º 1: "média aritmética simples das receitas arrecadadas ... nos últimos 36 meses" is compared, as an annual
  figure, with the sum of the 36 months divided by three (`mediaAnual64`); once a contract is shown (n.º 2) no ceiling
  remains (`sem_teto_com_contrato64`). The other reading of n.º 2: only the value of the contract
  may go above the mean (`orcamentacaoLicita64Contrato`).
* Art. 72 n.º 3: initial sending within 60 days of the IRS-filing deadline; on any alteration, by the end of the second
  month after the month of the alteration.
* Art. 80: Lei 7-A/2016 enters into force the day after publication (art. 218; published 2016-03-30), i.e. 2016-03-31.
  The 360 days of n.º 3 a) run from the day after cessation and have elapsed only on the day after
  the 360th; the 90 days of n.º 4 run from that day. So the request is timely from day 361 to day
  450 after cessation (inclusive).
  N.º 7 is read as the coverage rule for those already unsubsidised at entry into force;
  `n7_exclui_dentro_do_prazo` shows a person whose 90-day window is still open at entry into force
  but who is excluded because the 360 days had already elapsed. Reported as a reading, not a
  finding.
* Art. 80, later law: Lei 114/2017 art. 125 extends the measure during 2018 and cuts the 360 days
  to 180. The extension is not modelled here.
* Art. 85 n.º 3: compensation between the two caps of n.º 2 is modelled as a joint ceiling of their sum.
* Art. 87 n.º 5 (IGFSS, 52 000 000 €): IGFSS is a public legal person, so its guarantees may fall inside the 110 000 000 €
  of n.º 4 (`limites87`) or be separate (`limites87Separado`); `leituras87_diferem`.
* Art. 87 n.º 1 is «sem prejuízo do disposto no artigo 100.º»: the guarantees of art. 100, up to
  24 670 000 000 €, add to the n.º 1 limit. Art. 100 is outside this batch and `Garantias87` has no
  field for them.
* Art. 94 n.º 2: IHRU borrowing counts toward the art. 93 ceiling (`endividamento93_94Licito`).
* Art. 57 n.º 2 (the 15th) and art. 80 n.º 4 (the 90 days, consecutive by DL 220/2006 art. 72 n.º 1,
  through n.º 11): an end on a Sunday or a holiday passes to the next working day
  (Código Civil, art. 279 e), `passaFim`).
* Art. 72 n.os 2 and 3: the sendings are duties to report, so an end on a Sunday or a holiday passes
  to the next working day (`passaFim`).
* Art. 85 n.os 1 and 7: "até ao final do exercício orçamental de 2017" is the close of an accounting
  period and stays at 31 December 2017, a Sunday. The other reading: the regularisation may be made
  on 2 January 2018.
* The 30 days of art. 77 and the 15 February 2017 of art. 88 also pass (`passaFim`); they end on a
  Saturday and on a Wednesday, so neither moves. The other cut-off dates of the module say which
  facts count, and do not pass.

## Findings
None.

## Left out
Art. 72 n.os 1, 4 to 7 (list publication, information exchange and concerted positions: no decidable condition);
art. 85 n.os 5, 8, 9 (FEAGA regularisation on EU reimbursement, quarterly reporting); art. 86 n.º 6 (integration in the
collection network); art. 87 n.º 6 (quarterly reporting); art. 93 n.os 2, 3 (definition of the debt aggregate: an
input); art. 96 n.º 2 (definition of exposure: an input); art. 80 n.os 9 to 11 (registration and subsidiary regime).
-/

namespace Law.Acts.Lei_7_A_2016.P026

open Law
open Law.Prazos (passaFim)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- Entry into force of Lei 7-A/2016: day after publication on 2016-03-30 (art. 218). -/
def entradaEmVigor : Date := ⟨2016, 3, 31⟩

/-! ## Art. 48 -/

/-- Purpose of the loan under art. 48 n.os 1 and 2. -/
inductive Finalidade48 where
  /-- Final judicial or arbitral decision on a water/sanitation concession contract. -/
  | decisaoTransitada
  /-- Buy-out of such a concession extinguishing all the municipality's liabilities to the concessionaire. -/
  | resgateExtintivo
  /-- Agreement homologated by judicial or arbitral sentence, or extrajudicial agreement, with the same scope. -/
  | acordo (constituicaoDaSituacao : Date) (refletidoNaConta2015 : Bool)
  | outra

/-- Source: Lei 7-A/2016 [corpo] art. 48 n.º 1, n.º 2 (vigor 1900-01-01). Purposes that allow exceeding the debt limit:
a final decision, an extinguishing buy-out, or an agreement on a legal situation constituted before 31 December 2015 and
reflected in the municipality's 2015 account. -/
def finalidadeAdmitida48 : Finalidade48 → Bool
  | .decisaoTransitada => true
  | .resgateExtintivo => true
  | .acordo c r => decide (c < ⟨2015, 12, 31⟩) && r
  | .outra => false

/-- Source: Lei 7-A/2016 [corpo] art. 48 n.º 1, n.º 3 (vigor 1900-01-01). The limit of art. 52 n.º 1 of Lei 73/2013 may be
exceeded by a loan used exclusively for an admitted purpose whose present value of total charges (capital and interest)
does not exceed the payments determined by the decision or buy-out. -/
def ultrapassagemLicita48 (f : Finalidade48) (exclusiva : Bool) (valorAtualizadoEncargos pagamentos : Cents) : Bool :=
  finalidadeAdmitida48 f && exclusiva && decide (valorAtualizadoEncargos ≤ pagamentos)

/-- Source: Lei 7-A/2016 [corpo] art. 48 n.º 4 (vigor 1900-01-01). Maximum term in years: the general one of art. 51 n.º 3
of Lei 73/2013 (`prazoGeral`) or, in exceptional and duly justified situations, up to 35 years. -/
def prazoMaximo48 (prazoGeral : Nat) (excecionalFundamentada : Bool) : Nat :=
  if excecionalFundamentada then 35 else prazoGeral

/-- Source: Lei 7-A/2016 [corpo] art. 48 n.º 5 (vigor 1900-01-01). The municipality remains bound by art. 52 n.º 3 a) of
Lei 73/2013 unless it has joined the FAM under Lei 53/2014. -/
def mantemObrigacaoArt52N3a48 (acedeuFAM : Bool) : Bool := !acedeuFAM

/-- An agreement on a situation constituted on 31 December 2015 itself is not covered ("antes de"). -/
theorem acordo48_31dez_excluido (r : Bool) :
    finalidadeAdmitida48 (.acordo ⟨2015, 12, 31⟩ r) = false := by
  cases r <;> decide

/-! ## Art. 54 -/

/-- Source: Lei 7-A/2016 [corpo] art. 54 (vigor 1900-01-01). In 2016, 0,1 % of the FEF of each mainland municipality is
withheld as DGAL's own revenue; exact amount in units of 10⁻⁵ cent; nothing in other years or outside the mainland. -/
def retencaoFEF54 (ano : Nat) (continente : Bool) (fef : Cents) : Int :=
  if ano = 2016 && continente then scaled fef 100 else 0

/-! ## Art. 55 -/

/-- Source: Lei 7-A/2016 [corpo] art. 55 n.º 1, n.º 3 (vigor 1900-01-01). By the end of 2016, at least 10 % of the
payments in arrears over 90 days recorded in SIIAL in September 2015 must be reduced (beyond PAEL); municipalities bound
to a Municipal Adjustment Programme are exempt. -/
def cumpreN1_55 (arrearsSet2015 reducaoAte31Dez : Cents) (programaAjustamento : Bool) : Bool :=
  programaAjustamento || decide (arrearsSet2015 ≤ 10 * reducaoAte31Dez)

/-- Source: Lei 7-A/2016 [corpo] art. 55 n.º 2, n.º 3 (vigor 1900-01-01). Municipalities must reduce at least 5 % of the
same arrears by the end of the first semester of 2016; exemption as in n.º 3. -/
def cumpreN2_55 (arrearsSet2015 reducaoAte30Jun : Cents) (programaAjustamento : Bool) : Bool :=
  programaAjustamento || decide (arrearsSet2015 ≤ 20 * reducaoAte30Jun)

/-- Source: Lei 7-A/2016 [corpo] art. 55 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Milestone reading: 5 % by 30 June inside
10 % by 31 December (reductions are cumulative to date). -/
def cumpre55 (arrears reducaoAte30Jun reducaoAte31Dez : Cents) (programaAjustamento : Bool) : Bool :=
  cumpreN2_55 arrears reducaoAte30Jun programaAjustamento && cumpreN1_55 arrears reducaoAte31Dez programaAjustamento

/-- Source: Lei 7-A/2016 [corpo] art. 55 n.º 1, n.º 2 (vigor 1900-01-01). Alternative reading: the 5 % of n.º 2 is in
addition to the 10 % of n.º 1 (15 % by year end). -/
def cumpre55Cumulativo (arrears reducaoAte30Jun reducaoAte31Dez : Cents) (programaAjustamento : Bool) : Bool :=
  programaAjustamento ||
    (decide (arrears ≤ 20 * reducaoAte30Jun) && decide (3 * arrears ≤ 20 * reducaoAte31Dez))

/-- Source: Lei 7-A/2016 [corpo] art. 55 n.º 4 (vigor 1900-01-01). On failure, State transfers are withheld in the amount
missing, up to the limit of art. 39 of Lei 73/2013 (`limiteArt39`, an input). `emFalta` is the amount missing. -/
def retencao55 (emFalta limiteArt39 : Cents) : Cents := min limiteArt39 (max 0 emFalta)

/-- Source: Lei 7-A/2016 [corpo] art. 55 n.º 5 (vigor 1900-01-01). The municipality's FAM contribution does not count for
the total-debt limit of art. 52 n.º 1 of Lei 73/2013. -/
def dividaRelevante55 (dividaTotal contribuicaoFAM : Cents) : Cents := dividaTotal - contribuicaoFAM

theorem leituras55_diferem :
    cumpre55 1000 50 100 false = true ∧ cumpre55Cumulativo 1000 50 100 false = false := by decide

theorem retencao55_limitada (f l : Cents) (hl : 0 ≤ l) : 0 ≤ retencao55 f l ∧ retencao55 f l ≤ l := by
  unfold retencao55
  simp only [Cents] at *
  omega

/-! ## Art. 57 -/

/-- Source: Lei 7-A/2016 [corpo] art. 57 n.º 1 (vigor 1900-01-01). Amount transferred to local administration for the
variable IRS share: 415 061 304 €. -/
def transferenciaIRS57 : Cents := 415061304 * euro

/-- Source: Lei 7-A/2016 [corpo] art. 57 n.º 2 (vigor 1900-01-01). Paid in twelfths, each by the
15th of its month: the monthly amount. -/
def duodecimo57 : Cents := transferenciaIRS57 / 12

/-- Source: Lei 7-A/2016 [corpo] art. 57 n.º 2 (vigor 1900-01-01). The instalment of month `mes` of
2016 is paid in time. -/
def duodecimoTempestivo57 (mes : Nat) (pagamento : Date) : Bool :=
  decide (pagamento ≤ passaFim ⟨2016, mes, 15⟩)

/-- 15 May 2016 is a Sunday. A payment on 2 June is late for May. -/
example : [⟨2016, 5, 16⟩, ⟨2016, 5, 17⟩, ⟨2016, 6, 2⟩].map (duodecimoTempestivo57 5) =
    [true, false, false] := by
  decide +kernel

/-- The 2016 amount splits into twelve equal whole-cent instalments (34 588 442 € each), with no remainder. -/
theorem duodecimo57_exato : 12 * duodecimo57 = transferenciaIRS57 ∧ duodecimo57 = 34588442 * euro := by decide

/-! ## Art. 63 -/

/-- Source: Lei 7-A/2016 [corpo] art. 63 n.º 1 (vigor 1900-01-01). Eligibility: total debt below 2,25 times the mean net
current revenue of the three previous years, i.e. below 3/4 of their sum. -/
def qualifica63 (dividaTotal somaReceita3Anos : Cents) : Bool :=
  decide (4 * dividaTotal < 3 * somaReceita3Anos)

/-- A debt-substitution operation under art. 63. -/
structure Substituicao63 where
  ano : Nat
  dividaTotal : Cents
  somaReceita3Anos : Cents
  /-- Loan used exclusively to repay early other loans in force at 31 December 2015. -/
  aplicacaoExclusivaEmVigor2015 : Bool
  dividaAntes : Cents
  dividaDepois : Cents
  servicoAntes : Cents
  servicoDepois : Cents
  /-- Present values of total charges (capital, interest, commissions, penalties); the new one may include the early-
  repayment penalty (n.º 2). -/
  vaNovo : Cents
  vaVelho : Cents
  reforcoGarantias : Bool
  /-- The part of the new loan that pays the early-repayment penalty that the loan or agreement
  repaid provides for and the law permits (n.º 2). -/
  penalizacao : Cents

/-- The cumulative conditions of a substitution loan in 2016. The part that pays the penalty of
n.º 2 is out of the total-debt test; condition c) is always required.

Source: Lei 7-A/2016 [corpo] art. 63 n.º 1 a), b), c), d), n.º 2 (vigor 1900-01-01). -/
def substituicaoLicita63 (s : Substituicao63) : Bool :=
  decide (s.ano = 2016) && qualifica63 s.dividaTotal s.somaReceita3Anos && s.aplicacaoExclusivaEmVigor2015 &&
    decide (s.dividaDepois - s.penalizacao ≤ s.dividaAntes) &&
    decide (s.servicoDepois < s.servicoAntes) && decide (s.vaNovo < s.vaVelho) &&
    !s.reforcoGarantias

/-- A debt of 100 000 € repaid with a loan of 102 000 €, 2 000 € of them for the penalty, with a
lower debt service and present value. In the strict reading the loan is refused. -/
example : [2000, 0].map (fun p => substituicaoLicita63
    ⟨2016, 100000 * euro, 300000 * euro, true, 100000 * euro, 102000 * euro, 10, 9, 110, 120, false,
      p * euro⟩) = [true, false] := by
  decide

/-- Source: Lei 7-A/2016 [corpo] art. 63 n.º 3 (vigor 1900-01-01). A municipality over the total-debt limit that does not
meet art. 58 n.º 3 of Lei 73/2013 may resort to FAM assistance if the n.º 1 operation is insufficient. -/
def podeRecorrerFAM63 (excedeLimite cumpreArt58N3 operacaoInsuficiente : Bool) : Bool :=
  excedeLimite && !cumpreArt58N3 && operacaoInsuficiente

/-- There is no exception to condition b): a loan lowering the present value of charges but raising debt service is
refused. -/
theorem substituicao63_exige_reducao_servico (s : Substituicao63) (h : s.servicoAntes ≤ s.servicoDepois) :
    substituicaoLicita63 s = false := by
  unfold substituicaoLicita63
  have : ¬ s.servicoDepois < s.servicoAntes := Int.not_lt.mpr h
  simp [this]

/-! ## Art. 64 -/

/-- Source: Lei 7-A/2016 [corpo] art. 64 n.º 1 (vigor 1900-01-01). Annual-equivalent mean of property-sale revenue: sum
of the 36 months preceding the month of preparation, divided by three. -/
def mediaAnual64 (receitas36Meses : List Cents) : Cents := receitas36Meses.foldl (· + ·) 0 / 3

/-- Source: Lei 7-A/2016 [corpo] art. 64 n.º 1, n.º 2 (vigor 1900-01-01). Property-sale revenue budgeted for 2017 may not
exceed the mean, unless a contract already concluded for the sale is shown. -/
def orcamentacaoLicita64 (orcamentada media : Cents) (contratoDemonstrado : Bool) : Bool :=
  decide (orcamentada ≤ media) || contratoDemonstrado

/-- The other reading of n.º 2: only the value of the contract may go above the mean.

Source: Lei 7-A/2016 [corpo] art. 64 n.º 1, n.º 2 (vigor 1900-01-01). -/
def orcamentacaoLicita64Contrato (orcamentada media valorContrato : Cents) : Bool :=
  decide (orcamentada ≤ media + valorContrato)

/-- A mean of 100 €, a contract of 50 € and 200 € budgeted: lawful only in the first reading. -/
example : orcamentacaoLicita64 (200 * euro) (100 * euro) true = true ∧
    orcamentacaoLicita64Contrato (200 * euro) (100 * euro) (50 * euro) = false := by
  decide

/-- Source: Lei 7-A/2016 [corpo] art. 64 n.º 3 (vigor 1900-01-01). If the contract is not concluded in the year foreseen,
budgeted revenue (and the resulting expenditure) is reduced by the unrealised amount. -/
def receitaReduzida64 (orcamentada naoRealizado : Cents) : Cents := orcamentada - naoRealizado

theorem sem_teto_com_contrato64 (o m : Cents) : orcamentacaoLicita64 o m true = true := by
  simp [orcamentacaoLicita64]

/-! ## Art. 72 -/

/-- Source: Lei 7-A/2016 [corpo] art. 72 n.º 2 (vigor 1900-01-01). Social security and CGA send AT the social benefits paid
in year `y - 1` by the end of February of year `y`. -/
def prazoEnvioPrestacoes72 (y : Nat) : Date := passaFim ⟨y, 2, Date.daysInMonth y 2⟩

/-- 28 February 2021 is a Sunday. -/
example : prazoEnvioPrestacoes72 2021 = ⟨2021, 3, 1⟩ := by decide +kernel

/-- End of the second month after the month of `t`. -/
def fimSegundoMesSeguinte (t : Date) : Date :=
  let m := t.m + 2
  let y := if m > 12 then t.y + 1 else t.y
  let m' := if m > 12 then m - 12 else m
  ⟨y, m', Date.daysInMonth y m'⟩

/-- Source: Lei 7-A/2016 [corpo] art. 72 n.º 3 (vigor 1900-01-01). AT sends the IRS income data within 60 days after the
filing deadline (`prazoDeclaracao`, an input) and, on any alteration on date `alteracao`, by the end of the second
following month. -/
def prazoEnvioRendimentos72 (prazoDeclaracao : Date) (alteracao : Option Date) : Date :=
  match alteracao with
  | none => passaFim (prazoDeclaracao.addDays 60)
  | some a => passaFim (fimSegundoMesSeguinte a)

/-- 31 July 2016 is a Sunday, on both branches. -/
example : [none, some ⟨2016, 5, 10⟩].map (prazoEnvioRendimentos72 ⟨2016, 6, 1⟩) =
    [⟨2016, 8, 1⟩, ⟨2016, 8, 1⟩] := by
  decide +kernel

/-! ## Art. 73 -/

/-- Source: Lei 7-A/2016 [corpo] art. 73 (vigor 1900-01-01). The IAS update is suspended in 2016: 419,22 €; from 2017 the
legal update applies (`iasAtualizado`, an input). -/
def ias73 (ano : Nat) (iasAtualizado : Cents) : Cents :=
  if ano = 2016 then 41922 else iasAtualizado

/-! ## Art. 75 -/

/-- Household situation for art. 75. -/
inductive Agregado75 where
  /-- Both spouses or unmarried partners; `outroTitular`: the other is (or keeps the effect of n.º 3 for being) a holder. -/
  | casal (outroTitularOuN3 : Bool) (filhosACargo : Bool)
  | monoparental (pensaoAlimentosJudicial : Bool)
  | outro

/-- Source: Lei 7-A/2016 [corpo] art. 75 n.º 1 a), b), n.º 2, n.º 3 (vigor 1900-01-01). The supplement applies to each
spouse when both hold unemployment/cessation benefit and have dependent children (kept for one when the other moves to
subsequent social benefit or stays unemployed without benefit), and to a single parent without court-ordered alimony. -/
def majoracaoAplicavel75 : Agregado75 → Bool
  | .casal o f => o && f
  | .monoparental p => !p
  | .outro => false

/-- Source: Lei 7-A/2016 [corpo] art. 75 n.º 1, n.º 5, n.º 6 (vigor 1900-01-01). Daily amount after the 10 % supplement
(exact, units of 10⁻⁵ cent), granted on request with proof, for beneficiaries within the scope of n.º 6. -/
def montanteDiario75 (base : Cents) (a : Agregado75) (requereuComProva noAmbitoN6 : Bool) : Int :=
  if majoracaoAplicavel75 a && requereuComProva && noAmbitoN6 then scaled base 110000 else scaled base 100000

/-! ## Arts. 77 and 78 -/

/-- Source: Lei 7-A/2016 [corpo] art. 77 a), b) (vigor 1900-01-01). Update rate of the family allowance by income bracket:
0,5 % for the 2nd and 3rd brackets, none set for the others. -/
def taxaAtualizacao77 (escalao : Nat) : Rate :=
  if escalao = 2 ∨ escalao = 3 then 500 else 0

/-- Source: Lei 7-A/2016 [corpo] art. 77 (vigor 1900-01-01). The portaria is due within 30 days (from entry into force). -/
def prazoPortaria77 : Date := passaFim (entradaEmVigor.addDays 30)

/-- Source: Lei 7-A/2016 [corpo] art. 77 a), b) (vigor 1900-01-01). Updated monthly amount, exact (10⁻⁵ cent). -/
def abonoAtualizado77 (escalao : Nat) (montante : Cents) : Int :=
  scaled montante (100000 + taxaAtualizacao77 escalao)

/-- Source: Lei 7-A/2016 [corpo] art. 78 (vigor 1900-01-01). Disability bonus updated by 3 %, exact (10⁻⁵ cent). -/
def bonificacaoAtualizada78 (montante : Cents) : Int := scaled montante 103000

/-! ## Art. 80 -/

/-- Source: Lei 7-A/2016 [corpo] art. 80 n.º 3 a), b), c), d) (vigor 1900-01-01). Conditions at the date of the request:
360 days elapsed since the cessation of social unemployment benefit, involuntary unemployment, capacity and availability
with active registration, and the means test. The 360th day after the cessation is the last of the
period, so the days have elapsed from the 361st. -/
def condicoes80 (cessacao requerimento : Date) (involuntario disponivelInscrito condicaoRecursos : Bool) : Bool :=
  decide (cessacao.addDays 360 < requerimento) && involuntario && disponivelInscrito &&
    condicaoRecursos

/-- Cessation on 6 April 2015: the 360th day is 31 March 2016. -/
example : [⟨2016, 3, 31⟩, ⟨2016, 4, 1⟩].map (condicoes80 ⟨2015, 4, 6⟩ · true true true) =
    [false, true] := by
  decide +kernel

/-- Source: Lei 7-A/2016 [corpo] art. 80 n.º 4, n.º 6 (vigor 1900-01-01). The request must be filed within 90 days from
the day after the end of the 360-day period; otherwise the right is lost. -/
def tempestivo80 (cessacao requerimento : Date) : Bool :=
  decide (requerimento ≤ passaFim (cessacao.addDays 450))

/-- The 450th day after 5 June 2015 is 28 August 2016, a Sunday. -/
example : [⟨2016, 8, 29⟩, ⟨2016, 8, 30⟩].map (tempestivo80 ⟨2015, 6, 5⟩) = [true, false] := by
  decide +kernel

/-- Source: Lei 7-A/2016 [corpo] art. 80 n.º 7 (vigor 1900-01-01). For those unsubsidised at entry into force: covered only
if the 360-day period had not yet been exceeded on that date. -/
def abrangidoN7_80 (cessacao : Date) : Bool := decide (entradaEmVigor ≤ cessacao.addDays 360)

/-- Source: Lei 7-A/2016 [corpo] art. 80 n.º 1, n.º 3, n.º 4, n.º 6, n.º 7 (vigor 1900-01-01). Entitlement: registered in
the general regime, social unemployment benefit (initial or subsequent) ended, conditions met, request on time, and
within the transitional scope. -/
def direito80 (regimeGeral : Bool) (cessacao requerimento : Date)
    (involuntario disponivelInscrito condicaoRecursos : Bool) : Bool :=
  regimeGeral && condicoes80 cessacao requerimento involuntario disponivelInscrito condicaoRecursos &&
    tempestivo80 cessacao requerimento && abrangidoN7_80 cessacao

/-- Source: Lei 7-A/2016 [corpo] art. 80 n.º 2 (vigor 1900-01-01). Monthly amount: 80 % of the last social unemployment
benefit paid, exact (10⁻⁵ cent). -/
def montante80 (ultimoSSD : Cents) : Int := scaled ultimoSSD 80000

/-- Source: Lei 7-A/2016 [corpo] art. 80 n.º 2, n.º 5, n.º 8 (vigor 1900-01-01). Due from the request date for 180 days;
it ends earlier on unjustified breach of duties or when conditions b), c) or d) cease. Returns whether it is due on
date `t`. -/
def devida80 (requerimento t : Date) (incumprimentoInjustificado condicoesBCDMantidas : Bool) : Bool :=
  decide (requerimento ≤ t) && decide (t < requerimento.addDays 180) && !incumprimentoInjustificado &&
    condicoesBCDMantidas

/-- A person whose benefit ended on 2015-03-15 is, at entry into force, still inside the 90-day window of n.º 4 (it
closes 2016-06-07), yet excluded by n.º 7 because the 360th day was 2016-03-09, before entry into
force. -/
theorem n7_exclui_dentro_do_prazo :
    tempestivo80 ⟨2015, 3, 15⟩ entradaEmVigor = true ∧
    condicoes80 ⟨2015, 3, 15⟩ entradaEmVigor true true true = true ∧
    abrangidoN7_80 ⟨2015, 3, 15⟩ = false := by decide +kernel

/-! ## Art. 84 -/

/-- Source: Lei 7-A/2016 [corpo] art. 84 (vigor 1900-01-01). Instalments under public-investment leasing contracts (Lei de
Programação Militar) may be paid up to 60 000 000 €. -/
def locacaoLicita84 (encargos : Cents) : Bool := decide (encargos ≤ 60000000 * euro)

/-! ## Art. 85 -/

/-- Source: Lei 7-A/2016 [corpo] art. 85 n.º 2 a) (vigor 1900-01-01). Cap for FEDER, FSE, FC and EU initiatives. -/
def tetoFEDER85 : Cents := 2100000000 * euro

/-- Source: Lei 7-A/2016 [corpo] art. 85 n.º 2 b) (vigor 1900-01-01). Cap for FEOGA, FEADER, IFOP, FEAMP and FEP. -/
def tetoFEOGA85 : Cents := 430000000 * euro

/-- Source: Lei 7-A/2016 [corpo] art. 85 n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). Outstanding advances at each moment
(including those not regularised up to 2015) within each cap or, with compensation authorised by the fund manager, within
their sum. -/
def antecipacoesLicitas85 (feder feoga : Cents) (compensacaoAutorizada : Bool) : Bool :=
  if compensacaoAutorizada then decide (feder + feoga ≤ tetoFEDER85 + tetoFEOGA85)
  else decide (feder ≤ tetoFEDER85) && decide (feoga ≤ tetoFEOGA85)

/-- Source: Lei 7-A/2016 [corpo] art. 85 n.º 6 (vigor 1900-01-01). Advances on FSE transfers backed by social-security
funds, counting those since 2007, may not exceed 342 000 000 € at any moment. -/
def antecipacaoFSELicita85 (acumuladaDesde2007 : Cents) : Bool := decide (acumuladaDesde2007 ≤ 342000000 * euro)

/-- Source: Lei 7-A/2016 [corpo] art. 85 n.º 1, n.º 7 (vigor 1900-01-01). Treasury operations of n.º 1 and the
advances of n.º 6 must be regularised by the end of the 2017 budget year. -/
def regularizacaoTempestiva85 (data : Date) : Bool := decide (data ≤ ⟨2017, 12, 31⟩)

theorem compensacao85_alarga : antecipacoesLicitas85 (2200000000 * euro) 0 true = true ∧
    antecipacoesLicitas85 (2200000000 * euro) 0 false = false := by decide

/-! ## Art. 86 -/

/-- Entities under art. 86. -/
inductive Entidade86 where
  | escolaNaoSuperior
  | excecionadaPorLei
  | servicoPerifericoMNE
  | ensinoSuperior
  | servicoIntegradoOuSFA
  | empresaPublicaNaoFinanceira
  | outra
  deriving DecidableEq

/-- Source: Lei 7-A/2016 [corpo] art. 86 n.º 1, n.º 3, n.º 4, n.º 7 (vigor 1900-01-01). Whether treasury unity binds the
entity: integrated services and autonomous funds unless exempt under n.º 3; higher education on the terms of art. 115 of
Lei 62/2007 (`aplicavelEnsinoSuperior`); non-financial public companies unless a legal provision says otherwise. -/
def sujeitaUnidade86 (e : Entidade86) (aplicavelEnsinoSuperior disposicaoLegalContraria : Bool) : Bool :=
  match e with
  | .servicoIntegradoOuSFA => true
  | .ensinoSuperior => aplicavelEnsinoSuperior
  | .empresaPublicaNaoFinanceira => !disposicaoLegalContraria
  | _ => false

/-- Source: Lei 7-A/2016 [corpo] art. 86 n.º 1, n.º 2 (vigor 1900-01-01). Moving funds outside IGCP (or holding
availabilities outside the State treasury) is lawful only for a non-bound entity, under a contrary legal provision, or
under a reasoned exception recognised by despacho of the finance member, after prior IGCP opinion, for at most 2 years
(24 months). -/
def foraIGCPLicito86 (sujeita disposicaoLegalContraria despacho parecerPrevioIGCP : Bool) (mesesExcecao : Nat) : Bool :=
  !sujeita || disposicaoLegalContraria || (despacho && parecerPrevioIGCP && decide (mesesExcecao ≤ 24))

/-- Source: Lei 7-A/2016 [corpo] art. 86 n.º 5, n.º 9 (vigor 1900-01-01). Breach may ground retention of transfers and
refusal of advances, but not when the amounts covered by the despacho of n.º 1 cannot be individualised. -/
def sancaoPossivel86 (incumprimento montantesIndividualizaveis : Bool) : Bool :=
  incumprimento && montantesIndividualizaveis

/-- Source: Lei 7-A/2016 [corpo] art. 86 n.º 8 (vigor 1900-01-01). Revenue of financial applications made in breach of
treasury unity reverts to the State. -/
def receitaRevertida86 (emViolacao : Bool) (receita : Cents) : Cents := if emViolacao then receita else 0

/-! ## Art. 87 -/

/-- Net annual flows of guarantees granted in 2016. -/
structure Garantias87 where
  estadoGeral : Cents
  estadoSeguroCredito : Cents
  estadoFCGM : Cents
  estadoPessoasColetivasPublicas : Cents
  outrasPessoasColetivas : Cents
  igfss : Cents

/-- Source: Lei 7-A/2016 [corpo] art. 87 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5, n.º 7 (vigor 1900-01-01). State: 3 000 000 000 €
general, plus 1 000 000 000 € credit/investment insurance, 127 000 000 € for the Mutual Counter-guarantee Fund and
2 000 000 000 € for public legal persons; other public legal persons 110 000 000 €; IGFSS 52 000 000 €, read as inside the
110 000 000 € of n.º 4. -/
def limites87 (g : Garantias87) : Bool :=
  decide (g.estadoGeral ≤ 3000000000 * euro) && decide (g.estadoSeguroCredito ≤ 1000000000 * euro) &&
    decide (g.estadoFCGM ≤ 127000000 * euro) && decide (g.estadoPessoasColetivasPublicas ≤ 2000000000 * euro) &&
    decide (g.outrasPessoasColetivas + g.igfss ≤ 110000000 * euro) && decide (g.igfss ≤ 52000000 * euro)

/-- Source: Lei 7-A/2016 [corpo] art. 87 n.º 4, n.º 5 (vigor 1900-01-01). Alternative reading: the IGFSS ceiling is
separate from the 110 000 000 € of n.º 4. -/
def limites87Separado (g : Garantias87) : Bool :=
  decide (g.estadoGeral ≤ 3000000000 * euro) && decide (g.estadoSeguroCredito ≤ 1000000000 * euro) &&
    decide (g.estadoFCGM ≤ 127000000 * euro) && decide (g.estadoPessoasColetivasPublicas ≤ 2000000000 * euro) &&
    decide (g.outrasPessoasColetivas ≤ 110000000 * euro) && decide (g.igfss ≤ 52000000 * euro)

/-- Under the main reading, the art. 87 guarantees of the State are at most 6 127 000 000 € of net
flows. Those of art. 100, up to 24 670 000 000 €, add to the n.º 1 limit and are not counted
here. -/
theorem estado87_teto_total (g : Garantias87) (h : limites87 g = true) :
    g.estadoGeral + g.estadoSeguroCredito + g.estadoFCGM +
      g.estadoPessoasColetivasPublicas ≤
      6127000000 * euro := by
  simp [limites87, euro] at h
  simp only [euro, Cents] at *
  omega

theorem leituras87_diferem :
    limites87 ⟨0, 0, 0, 0, 100000000 * euro, 50000000 * euro⟩ = false ∧
    limites87Separado ⟨0, 0, 0, 0, 100000000 * euro, 50000000 * euro⟩ = true := by decide

/-! ## Art. 88 -/

/-- Economic classification headings of art. 88 n.º 1. -/
inductive Rubrica88 where
  | transferenciasCorrentes | transferenciasCapital | subsidios | ativosFinanceiros | outrasDespesasCorrentes | outra
  deriving DecidableEq

/-- Source: Lei 7-A/2016 [corpo] art. 88 n.º 1, n.º 2 (vigor 1900-01-01). Balances of chapter 60 under the listed headings
may pay expenditure payable by 15 February 2017 if the obligation was constituted by 31 December 2016 and its amount was
then known or estimable; the special account closes by 15 February 2017. -/
def saldoUtilizavel88 (r : Rubrica88) (capitulo60 : Bool) (constituicao pagamento : Date) (quantiaConhecida : Bool) :
    Bool :=
  decide (r ≠ .outra) && capitulo60 && decide (constituicao ≤ ⟨2016, 12, 31⟩) &&
    decide (pagamento ≤ passaFim ⟨2017, 2, 15⟩) && quantiaConhecida

/-! ## Arts. 90 and 91 -/

/-- Source: Lei 7-A/2016 [corpo] art. 90 n.º 1, n.º 2 (vigor 1900-01-01). Share of financial-assistance programmes up to
106 900 000 €, preceded by hearing of the finance member in Parliament. -/
def assistencia90Licita (montante : Cents) (audicaoPrevia : Bool) : Bool :=
  decide (montante ≤ 106900000 * euro) && audicaoPrevia

/-- Source: Lei 7-A/2016 [corpo] art. 91 n.º 1, n.º 2 (vigor 1900-01-01). Co-financing of European refugee mechanisms up to
24 353 415 €, preceded by hearing of the foreign-affairs member in Parliament. -/
def refugiados91Licito (montante : Cents) (audicaoPrevia : Bool) : Bool :=
  decide (montante ≤ 24353415 * euro) && audicaoPrevia

/-! ## Arts. 93 and 94 -/

/-- Source: Lei 7-A/2016 [corpo] art. 93 n.º 1, n.º 4 (vigor 1900-01-01). Ceiling on the increase of direct global net
debt: 8 910 000 000 € plus any financing anticipation admitted by law. -/
def limite93 (antecipacaoAdmitida : Cents) : Cents := 8910000000 * euro + antecipacaoAdmitida

/-- Source: Lei 7-A/2016 [corpo] art. 94 n.º 1 a) (vigor 1900-01-01). IHRU may borrow up to 50 000 000 € for active
operations. -/
def emprestimoIHRULicito94 (montante : Cents) : Bool := decide (montante ≤ 50000000 * euro)

/-- Source: Lei 7-A/2016 [corpo] art. 93 n.º 1, n.º 4, art. 94 n.º 2 (vigor 1900-01-01). The IHRU borrowing counts toward
the art. 93 ceiling together with the rest of the increase in direct net debt. -/
def endividamento93_94Licito (aumentoRestante emprestimoIHRU antecipacao : Cents) : Bool :=
  emprestimoIHRULicito94 emprestimoIHRU && decide (aumentoRestante + emprestimoIHRU ≤ limite93 antecipacao)

/-- Source: Lei 7-A/2016 [corpo] art. 94 n.º 3 (vigor 1900-01-01). Maximum term (years) of urban-rehabilitation loans
financed under n.º 1 b): 30 years instead of the general term of art. 51 n.º 3 of Lei 73/2013. -/
def prazoMaximo94 (prazoGeral : Nat) (reabilitacaoN1b : Bool) : Nat :=
  if reabilitacaoN1b then 30 else prazoGeral

theorem ihru_reduz_margem (r a : Cents) (h : endividamento93_94Licito r (50000000 * euro) a = true) :
    r ≤ 8860000000 * euro + a := by
  simp [endividamento93_94Licito, emprestimoIHRULicito94, limite93, euro] at h
  simp only [euro, Cents] at *
  omega

/-! ## Art. 95 -/

/-- Source: Lei 7-A/2016 [corpo] art. 95 n.º 1 a), b), c), n.º 2 (vigor 1900-01-01). Ceiling on the net proceeds of
borrowing: the art. 93 and art. 99 ceilings, plus amortisations in the year except those made by the FRDP from
privatisation receipts, plus other debt-reducing operations at market cost. -/
def limite95 (lim93 lim99 amortizacoes amortizacoesFRDP outrasReducoes : Cents) : Cents :=
  lim93 + lim99 + (amortizacoes - amortizacoesFRDP) + outrasReducoes

/-- Source: Lei 7-A/2016 [corpo] art. 95 n.º 1, n.º 3 (vigor 1900-01-01). An operation is lawful if total net proceeds stay
within the ceiling and its term does not exceed 50 years. -/
def operacao95Licita (produtoLiquido limite : Cents) (prazoAnos : Nat) : Bool :=
  decide (produtoLiquido ≤ limite) && decide (prazoAnos ≤ 50)

/-! ## Arts. 96 and 97 -/

/-- Source: Lei 7-A/2016 [corpo] art. 96 n.º 1 (vigor 1900-01-01). Uncovered currency exposure outside the euro may not
exceed 15 % of total direct public debt at any moment. -/
def exposicaoCambialLicita96 (exposicao dividaDireta : Cents) : Bool :=
  decide (100 * exposicao ≤ 15 * dividaDireta)

/-- Source: Lei 7-A/2016 [corpo] art. 97 (vigor 1900-01-01). Outstanding floating debt may not exceed 20 000 000 000 € at
any moment. -/
def dividaFlutuanteLicita97 (emissoesVivas : Cents) : Bool := decide (emissoesVivas ≤ 20000000000 * euro)

end Law.Acts.Lei_7_A_2016.P026
