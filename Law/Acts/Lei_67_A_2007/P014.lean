import Law.Common

/-!
# Lei 67-A/2007 (Orçamento do Estado para 2008), batch 014: arts. 100 to 138

## Articles formalized
art. 100 (lease payments of public investment contracts capped at 49 533 000 €), 101 (Treasury advances of EU funds:
800 000 000 € FEDER/IC/Cohesion and 600 000 000 € FEOGA-O/FEADER/IFOP/FEP at every moment, compensable between them by
authorization, 2007 advances included; 300 000 000 € FSE advances from social-security funds; regularization by the end
of 2009; FEAGA operations regularized on EU reimbursement), 103 (legislative authorization on the Treasury regime, valid
12 months), 106 (use of 2008 chapter 60 balances for payments up to 2009-02-15; special account closed by 2009-02-15),
109 (net-debt increase up to 6 437 200 000 €), 110 (IHRU loans: 400 000 000 €, 200 000 000 € per purpose, counted in
art. 109), 111 (IFAP loan up to 9 800 000 €, counted in art. 109), 112 (ceiling on net borrowing proceeds; 50-year
maximum term), 113 (currency exposure at most 10 % of direct debt), 114 (floating debt at most 15 000 000 000 €),
119 (2008 career progression and performance bonuses: priority order of n.º 3, bonus head-count rounded up with a
minimum of one intermediate manager, 15-day decisions, reinforcement request, 2007 base for supplement updates),
126 (SNS growth caps), 129 (cosmetics tax 1 % in 2008), 137 (budget reinforcement up to 7 500 000 €), 138 (legislative
authorization on municipal spending competences: thresholds up to double, urgency up to three times, 180 days).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`; rates are milli-percent (`Law.Rate`, 1 % = 1000). Percentages of money are compared exactly via
  `Law.scaled` (units of 10⁻⁵ cent).
* Judgments and authorizations ("mediante autorização do membro do Governo", "urgência, objectivamente verificável",
  whether the amount is "conhecida ou estimável") are `Bool` inputs.
* The act enters into force on 2008-01-01 (art. 142, read from the DB). Arts. 103 n.º 2 (12 months) and 138 n.º 2
  (180 days) do not say from when they run; read from entry into force. Whether 2008-01-01 itself is day 1 is a
  `Bool` reading (`incluiPrimeiroDia`): last days 2008-12-31 / 2009-01-01 (art. 103) and 2008-06-28 / 2008-06-29
  (art. 138).
* Art. 101 n.º 3: with the authorization, the two n.º 2 ceilings are read as a single pool of 1 400 000 000 €
  (compensation "entre si"); without it, each ceiling applies alone. The FSE ceiling of n.º 6 is separate and not
  compensable. "Exercício orçamental de 2009" ends 2009-12-31.
* Art. 119 n.º 4: "calculado, por excesso" = rounded up: ⌈5 % × N⌉ = (N + 19) / 20. N.º 3 is modelled as a waterfall:
  the budget pays (a) first, then (b), then (c). N.º 7 "no prazo neste fixado" is read literally: the same 15 days
  after entry into force of the n.º 1 law (that date is a parameter).
* Art. 126 n.º 2: "até ao limite de 1 % acima do crescimento" is read as one percentage point above the SNS growth
  (`limiteHospitalar126`); the alternative, 1 % of that growth rate (`limiteHospitalar126Rel`), coincides with it only at
  100 % growth (`n126_leituras_diferem`).
* Art. 129: the base of the tax is that of DL 312/2002 art. 1 n.º 1 a), a parameter here (not read).
* Art. 138 n.º 1 c): "os montantes referidos nas alíneas anteriores podem ser aumentados até três vezes" is read as up
  to three times the new a)/b) amounts, i.e. up to six times the current values (`tetoUrgencia138`); the alternative,
  three times the current values (`tetoUrgencia138Alt`); `n138_leituras_diferem`.

## Notes (not findings)
* Arts. 110 and 111 together take 409 800 000 € of the art. 109 limit (`n110_111_dentro_109`).
* Art. 119 n.º 4 b): "há sempre atribuição de prémio ... a pelo menos um dirigente" adds nothing whenever the service
  has an intermediate manager, since ⌈5 % × D⌉ ≥ 1 for D ≥ 1 (`n119_minimo_redundante`); for D = 0 it cannot be met.
* Art. 119 n.º 3: no bonus is paid unless the mandatory payments of a) are fully funded (`n119_prioridade`).
* Arts. 113 and 114 repeat Lei 3-B/2010 arts. 74 and 75 (read from the DB); the floating-debt ceiling rose from
  15 000 000 000 € (2008) to 25 000 000 000 € (2010) (`n114_vs_2010`).
* Art. 106: the payment deadline and the account-closure deadline coincide (2009-02-15).

## Findings
None.

## Left out
Art. 101 n.º 3 (who is the competent member of Government); art. 103 n.º 1 (sense and extent: no decidable condition);
art. 112 n.º 1 (operations listed as examples); art. 119 n.os 1, 2 (rules by reference to another law), n.º 5 a), b)
content of the decisions, n.º 8; art. 126 n.º 1 "toma as medidas necessárias" (a target, modelled only as the cap);
art. 137 "no âmbito da gestão flexível"; art. 138 n.º 1 b) beyond the equality of amounts.
-/

namespace Law.Acts.Lei_67_A_2007.P014

open Law

/-- Units of 10⁻⁵ cent from cents (for comparing with `Law.scaled`). -/
def x5 (c : Cents) : Int := c * 100000

/-- Source: Lei 67-A/2007 [decreto] art. 142 (vigor 1900-01-01). Entry into force: 2008-01-01. -/
def entradaEmVigor : Date := ⟨2008, 1, 1⟩

/-! ## Art. 100 -/

/-- Source: Lei 67-A/2007 [decreto] art. 100 (vigor 1900-01-01). Lease payments of public investment contracts may be
met up to 49 533 000 €. -/
def locacaoPermitida (prestacoes : Cents) : Bool := decide (prestacoes ≤ 49533000 * 100)

/-! ## Art. 101: advances of EU funds -/

/-- Source: Lei 67-A/2007 [decreto] art. 101 n.º 2 a) (vigor 1900-01-01). Ceiling for FEDER, community initiatives and
the Cohesion Fund: 800 000 000 €. -/
def tetoFEDER : Cents := 800000000 * 100

/-- Source: Lei 67-A/2007 [decreto] art. 101 n.º 2 b) (vigor 1900-01-01). Ceiling for FEOGA-Orientação, FEADER, IFOP
and the European Fisheries Fund: 600 000 000 €. -/
def tetoFEOGA : Cents := 600000000 * 100

/-- Source: Lei 67-A/2007 [decreto] art. 101 n.º 2 (vigor 1900-01-01). Outstanding advances `a` (FEDER group) and `b`
(FEOGA group) at a given moment, including those made up to 2007 (n.º 4), are within the limits; with the authorization
of n.º 3 the two ceilings compensate each other (single pool). -/
def antecipacoesPermitidas (compensacaoAutorizada : Bool) (a b : Cents) : Bool :=
  if compensacaoAutorizada then decide (0 ≤ a ∧ 0 ≤ b ∧ a + b ≤ tetoFEDER + tetoFEOGA)
  else decide (a ≤ tetoFEDER ∧ b ≤ tetoFEOGA)

/-- Source: Lei 67-A/2007 [decreto] art. 101 n.º 6 (vigor 1900-01-01). FSE advances backed by social-security funds,
counting those made in 2007: at most 300 000 000 € at every moment. -/
def antecipacoesFSEPermitidas (antecipacoesVivas : Cents) : Bool := decide (antecipacoesVivas ≤ 300000000 * 100)

/-- Source: Lei 67-A/2007 [decreto] art. 101 n.º 1 (vigor 1900-01-01). Deadline for regularizing the Treasury
operations for QCA III / QREN (and, n.º 7, the FSE advances): end of the 2009 budget year. -/
def prazoRegularizacao101 : Date := ⟨2009, 12, 31⟩

/-- Source: Lei 67-A/2007 [decreto] art. 101 n.º 7 (vigor 1900-01-01). An FSE / QCA-QREN regularization made on `d` is
timely. -/
def regularizacaoTempestiva101 (d : Date) : Bool := decide (d ≤ prazoRegularizacao101)

/-- Source: Lei 67-A/2007 [decreto] art. 101 n.º 5 (vigor 1900-01-01). FEAGA Treasury operations are regularized when
the EU reimburses: the regularization date is the reimbursement date. -/
def dataRegularizacaoFEAGA (dataReembolsoUE : Date) : Date := dataReembolsoUE

/-- Compensation never raises the combined ceiling: whatever is allowed with it has a + b ≤ 1 400 000 000 €, and
everything allowed without it is allowed with it (for non-negative amounts). -/
theorem n101_compensacao (a b : Cents) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    (antecipacoesPermitidas false a b = true → antecipacoesPermitidas true a b = true) ∧
    (antecipacoesPermitidas true a b = true → a + b ≤ 1400000000 * 100) := by
  simp only [antecipacoesPermitidas, tetoFEDER, tetoFEOGA, Bool.false_eq_true, if_true, if_false,
    decide_eq_true_eq]
  unfold Cents at *; constructor <;> intro h <;> omega

/-- With compensation, the FEDER group can exceed its own ceiling. -/
example : antecipacoesPermitidas true (1000000000 * 100) 0 = true ∧
    antecipacoesPermitidas false (1000000000 * 100) 0 = false := by decide

/-! ## Arts. 103 and 138: legislative authorizations -/

/-- Last day of a period of `n` days from entry into force: counting 2008-01-01 as day 1 or not. -/
def ultimoDia (incluiPrimeiroDia : Bool) (n : Nat) : Date :=
  if incluiPrimeiroDia then entradaEmVigor.addDays (n - 1) else entradaEmVigor.addDays n

/-- Source: Lei 67-A/2007 [decreto] art. 103 n.º 2 (vigor 1900-01-01). The Treasury-regime authorization is valid for
12 months from entry into force; last day 2008-12-31 (day 1 = 2008-01-01) or 2009-01-01. -/
def ultimoDia103 (incluiPrimeiroDia : Bool) : Date :=
  if incluiPrimeiroDia then ⟨2008, 12, 31⟩ else ⟨2009, 1, 1⟩

/-- Source: Lei 67-A/2007 [decreto] art. 103 n.º 2 (vigor 1900-01-01). A decree-law under the authorization approved
on `d` is within it. -/
def autorizacao103Valida (incluiPrimeiroDia : Bool) (d : Date) : Bool :=
  decide (entradaEmVigor ≤ d ∧ d ≤ ultimoDia103 incluiPrimeiroDia)

/-- Source: Lei 67-A/2007 [decreto] art. 138 n.º 2 (vigor 1900-01-01). The municipal-spending authorization is valid
for 180 days from entry into force. -/
def autorizacao138Valida (incluiPrimeiroDia : Bool) (d : Date) : Bool :=
  decide (entradaEmVigor ≤ d ∧ d ≤ ultimoDia incluiPrimeiroDia 180)

theorem n138_ultimo_dia : ultimoDia true 180 = ⟨2008, 6, 28⟩ ∧ ultimoDia false 180 = ⟨2008, 6, 29⟩ := by
  decide +kernel

/-- Source: Lei 67-A/2007 [decreto] art. 138 n.º 1 a) (vigor 1900-01-01). A new threshold for a municipal organ is
within the authorization when it raises the current value and does not exceed double it. -/
def limiarNovoPermitido (atual novo : Cents) : Bool := decide (atual ≤ novo ∧ novo ≤ 2 * atual)

/-- Source: Lei 67-A/2007 [decreto] art. 138 n.º 1 b) (vigor 1900-01-01). Thresholds for authorizing contract-execution
expenses: identical to those fixed under a). -/
def limiarExecucao (limiarA : Cents) : Cents := limiarA

/-- Source: Lei 67-A/2007 [decreto] art. 138 n.º 1 c) (vigor 1900-01-01). Highest urgency threshold the decree-law may
set: up to three times the a)/b) amount, the latter itself at most double the current value. -/
def tetoUrgencia138 (atual : Cents) : Cents := 3 * (2 * atual)

/-- Source: Lei 67-A/2007 [decreto] art. 138 n.º 1 c) (vigor 1900-01-01). Alternative reading: three times the current
value. -/
def tetoUrgencia138Alt (atual : Cents) : Cents := 3 * atual

/-- Source: Lei 67-A/2007 [decreto] art. 138 n.º 1 c) (vigor 1900-01-01). Threshold applicable to a given work: the
increased one only for objectively verifiable urgency of works or repairs. -/
def limiarAplicavel138 (urgenciaObjetiva : Bool) (limiarA limiarUrgencia : Cents) : Cents :=
  if urgenciaObjetiva then limiarUrgencia else limiarA

/-- Source: Lei 67-A/2007 [decreto] art. 138 n.º 1 d) (vigor 1900-01-01). The deliberative organ may be made competent
for multi-year expenses not foreseen in the multi-year activity plans. -/
def competenciaDeliberativa138 (encargosMaisDeUmAno previstaPlanoPlurianual : Bool) : Bool :=
  encargosMaisDeUmAno && !previstaPlanoPlurianual

theorem n138_leituras_diferem (atual : Cents) (h : 0 < atual) :
    tetoUrgencia138Alt atual < tetoUrgencia138 atual := by
  simp only [tetoUrgencia138, tetoUrgencia138Alt]; unfold Cents at *; omega

/-! ## Art. 106 -/

/-- The economic classification items of art. 106 n.º 1. -/
inductive Rubrica106 | transferenciasCorrentes | subsidios | ativosFinanceiros | outrasDespesasCorrentes | outra
  deriving DecidableEq

/-- Source: Lei 67-A/2007 [decreto] art. 106 n.º 1 (vigor 1900-01-01). A 2008 chapter 60 balance of one of the four
items may pay an expense when payment is due by 2009-02-15, the obligation arose by 2008-12-31 and the amount was then
known or estimable. -/
def saldoUtilizavel106 (capitulo60OE2008 : Bool) (r : Rubrica106) (dataPagamento dataObrigacao : Date)
    (quantiaConhecidaOuEstimavel : Bool) : Bool :=
  capitulo60OE2008 && r != .outra && decide (dataPagamento ≤ ⟨2009, 2, 15⟩) &&
    decide (dataObrigacao ≤ ⟨2008, 12, 31⟩) && quantiaConhecidaOuEstimavel

/-- Source: Lei 67-A/2007 [decreto] art. 106 n.º 2 (vigor 1900-01-01). The special account is closed in time when
closed by 2009-02-15. -/
def contaEncerradaATempo (d : Date) : Bool := decide (d ≤ ⟨2009, 2, 15⟩)

/-! ## Arts. 109 to 114: borrowing -/

/-- Source: Lei 67-A/2007 [decreto] art. 109 (vigor 1900-01-01). Maximum increase of the direct global net debt:
6 437 200 000 €. -/
def limite109 : Cents := 6437200000 * 100

/-- Source: Lei 67-A/2007 [decreto] art. 110 n.º 1 (vigor 1900-01-01). IHRU loans: at most 200 000 000 € for urban
rehabilitation (a), 200 000 000 € for rehousing (b), 400 000 000 € in all. -/
def emprestimosIHRUPermitidos (a b : Cents) : Bool :=
  decide (a ≤ 200000000 * 100 ∧ b ≤ 200000000 * 100 ∧ a + b ≤ 400000000 * 100)

/-- Source: Lei 67-A/2007 [decreto] art. 111 (vigor 1900-01-01). IFAP loan from IAPMEI for the MARE aquaculture
project: at most 9 800 000 €. -/
def emprestimoIFAPPermitido (x : Cents) : Bool := decide (x ≤ 9800000 * 100)

/-- Source: Lei 67-A/2007 [decreto] art. 110 n.º 2 (vigor 1900-01-01). Net-debt increase counted against art. 109:
general increase plus IHRU (art. 110) and IFAP (art. 111) loans; within art. 109 when at most 6 437 200 000 €. -/
def dentroLimite109 (geral ihru ifap : Cents) : Bool := decide (geral + ihru + ifap ≤ limite109)

theorem n110_111_dentro_109 (a b x : Cents) (h1 : emprestimosIHRUPermitidos a b = true)
    (h2 : emprestimoIFAPPermitido x = true) :
    a + b + x ≤ 409800000 * 100 := by
  simp only [emprestimosIHRUPermitidos, emprestimoIFAPPermitido, decide_eq_true_eq] at h1 h2
  unfold Cents at *; omega

/-- An amortization of public debt made during the year. -/
structure Amortizacao where
  /-- `true`: at maturity; `false`: early, for debt-management convenience. -/
  noVencimento : Bool
  valorContratual : Cents
  custoAquisicaoMercado : Cents
  /-- Made by the FRDP as application of privatization revenue (n.º 2). -/
  frdpPrivatizacoes : Bool

/-- Source: Lei 67-A/2007 [decreto] art. 112 n.º 1 b) (vigor 1900-01-01). Value counted: contractual at maturity,
market acquisition cost when early. -/
def valorAmortizacao (a : Amortizacao) : Cents :=
  if a.noVencimento then a.valorContratual else a.custoAquisicaoMercado

/-- Source: Lei 67-A/2007 [decreto] art. 112 n.º 2 (vigor 1900-01-01). FRDP amortizations financed by privatization
revenue are excluded from n.º 1 b). -/
def amortizacoesRelevantes : List Amortizacao → Cents
  | [] => 0
  | a :: as => (if a.frdpPrivatizacoes then 0 else valorAmortizacao a) + amortizacoesRelevantes as

/-- Source: Lei 67-A/2007 [decreto] art. 112 n.º 1 (vigor 1900-01-01). Ceiling on net issue proceeds: the art. 109
limit (a), relevant amortizations (b), other debt-reducing operations at market cost (c). -/
def tetoEmissao112 (amort : List Amortizacao) (outrasReducoes : Cents) : Cents :=
  limite109 + amortizacoesRelevantes amort + outrasReducoes

/-- Source: Lei 67-A/2007 [decreto] art. 112 n.º 3 (vigor 1900-01-01). Authorized: net proceeds within the n.º 1
ceiling and every term at most 50 years. -/
def emissaoAutorizada112 (amort : List Amortizacao) (outras produtoLiquido : Cents) (prazosAnos : List Nat) : Bool :=
  decide (produtoLiquido ≤ tetoEmissao112 amort outras) && prazosAnos.all (· ≤ 50)

theorem n112_frdp_nao_conta (a : Amortizacao) (as : List Amortizacao) (h : a.frdpPrivatizacoes = true) :
    amortizacoesRelevantes (a :: as) = amortizacoesRelevantes as := by
  simp [amortizacoesRelevantes, h]

/-- Source: Lei 67-A/2007 [decreto] art. 113 (vigor 1900-01-01). Unhedged currency exposure (n.º 2) at most 10 % of the
direct public debt, at every moment. -/
def exposicaoCambialPermitida (exposicaoNaoCoberta dividaDireta : Cents) : Bool :=
  decide (x5 exposicaoNaoCoberta ≤ scaled dividaDireta 10000)

/-- Source: Lei 67-A/2007 [decreto] art. 114 (vigor 1900-01-01). Outstanding floating debt at most 15 000 000 000 €. -/
def tetoDividaFlutuante : Cents := 15000000000 * 100

/-- Source: Lei 67-A/2007 [decreto] art. 114 (vigor 1900-01-01). Floating-debt issue allowed at a moment. -/
def dividaFlutuantePermitida (emissoesVivas : Cents) : Bool := decide (emissoesVivas ≤ tetoDividaFlutuante)

/-- Source: Lei 3-B/2010 [decreto] art. 75 (vigor 1900-01-01). Floating-debt ceiling for 2010: 25 000 000 000 €
(comparison only). -/
def tetoDividaFlutuante2010 : Cents := 25000000000 * 100

theorem n114_vs_2010 : tetoDividaFlutuante2010 - tetoDividaFlutuante = 10000000000 * 100 := by decide

/-! ## Art. 119: 2008 progression and performance bonuses -/

/-- Source: Lei 67-A/2007 [decreto] art. 119 n.º 4 a) (vigor 1900-01-01). Workers receiving a bonus: 5 % of the
service's workers at 2007-12-31 (managers excluded), rounded up. -/
def premiadosTrabalhadores (n : Nat) : Nat := (n + 19) / 20

/-- Source: Lei 67-A/2007 [decreto] art. 119 n.º 4 b) (vigor 1900-01-01). Intermediate managers receiving a bonus: 5 %
of those at 2007-12-31, rounded up, at least one. -/
def premiadosDirigentes (d : Nat) : Nat := max 1 ((d + 19) / 20)

theorem n119_por_excesso (n : Nat) :
    20 * premiadosTrabalhadores n ≥ n ∧ 20 * premiadosTrabalhadores n < n + 20 := by
  unfold premiadosTrabalhadores; omega

theorem n119_minimo_redundante (d : Nat) (h : 1 ≤ d) : premiadosDirigentes d = (d + 19) / 20 := by
  unfold premiadosDirigentes; omega

/-- Allocation of the personnel budget under art. 119 n.º 3. -/
structure Alocacao119 where
  obrigatorio : Cents
  premios : Cents
  outras : Cents

/-- Source: Lei 67-A/2007 [decreto] art. 119 n.º 3 (vigor 1900-01-01). Priority order: (a) base pay, supplements and
mandatory repositioning; (b) bonuses to 5 % of workers and managers; (c) new recruitment and other repositioning, each
only from what the previous ones leave. -/
def alocar119 (orcamento custoA custoB custoC : Cents) : Alocacao119 :=
  let a := max 0 (min orcamento custoA)
  let b := max 0 (min (orcamento - a) custoB)
  let c := max 0 (min (orcamento - a - b) custoC)
  ⟨a, b, c⟩

theorem n119_prioridade (o ca cb cc : Cents) (hb : 0 < (alocar119 o ca cb cc).premios) :
    (alocar119 o ca cb cc).obrigatorio = ca ∨ ca < 0 := by
  simp only [alocar119] at *; unfold Cents at *; omega

/-- Source: Lei 67-A/2007 [decreto] art. 119 n.º 5 (vigor 1900-01-01). Deadline of the top manager's decisions: 15 days
after entry into force of the n.º 1 law; under n.º 7 (after the reinforcement decision) the same deadline. -/
def prazoDecisao119 (vigorLeiCarreiras : Date) : Date := vigorLeiCarreiras.addDays 15

/-- Source: Lei 67-A/2007 [decreto] art. 119 n.º 6 (vigor 1900-01-01). When the personnel budget cannot pay the bonuses
of n.os 2, 3 b) and 4, the top manager must request a reinforcement of the shortfall. -/
def reforcoSolicitado119 (disponivelAposA custoPremios : Cents) : Cents :=
  max 0 (custoPremios - disponivelAposA)

/-- Source: Lei 67-A/2007 [decreto] art. 119 n.º 9 (vigor 1900-01-01). The 2008 update of a supplement applies to the
amount paid at 2007-12-31 (units 10⁻⁵ cent; the rate is an input). -/
def suplementoAtualizado2008 (valorAbonado20071231 : Cents) (taxa : Rate) : Int :=
  x5 valorAbonado20071231 + scaled valorAbonado20071231 taxa

/-! ## Art. 126: SNS growth caps -/

/-- Source: Lei 67-A/2007 [decreto] art. 126 n.º 1 (vigor 1900-01-01). Ambulatory medicines and MCDT conventions: growth
not above the growth of the 2008 SNS appropriation (milli-percent). -/
def limiteAmbulatorio126 (crescimentoDotacao : Rate) : Rate := crescimentoDotacao

/-- Source: Lei 67-A/2007 [decreto] art. 126 n.º 2 (vigor 1900-01-01). Hospital pharmaceutical and clinical consumables:
one percentage point above the n.º 1 growth. -/
def limiteHospitalar126 (crescimentoDotacao : Rate) : Rate := crescimentoDotacao + 1000

/-- Source: Lei 67-A/2007 [decreto] art. 126 n.º 2 (vigor 1900-01-01). Alternative reading: 1 % above the growth rate
itself (in units of 10⁻⁵ milli-percent). -/
def limiteHospitalar126Rel (crescimentoDotacao : Rate) : Int := crescimentoDotacao * 101000

theorem n126_leituras_diferem (g : Rate) :
    limiteHospitalar126 g * 100000 = limiteHospitalar126Rel g ↔ g = 100000 := by
  simp only [limiteHospitalar126, limiteHospitalar126Rel]; unfold Rate at *; omega

/-! ## Arts. 129, 137 -/

/-- Source: Lei 67-A/2007 [decreto] art. 129 (vigor 1900-01-01). Rate of the cosmetics and personal-hygiene tax of
DL 312/2002 art. 1 n.º 1 a): 1 % in 2008 (`none`: not fixed by this article). -/
def taxaCosmeticos (ano : Nat) : Option Rate := if ano = 2008 then some 1000 else none

/-- Source: Lei 67-A/2007 [decreto] art. 129 (vigor 1900-01-01). Tax due in 2008 on the base of DL 312/2002 (units
10⁻⁵ cent). -/
def taxaCosmeticosDevida2008 (base : Cents) : Int := scaled base 1000

/-- Source: Lei 67-A/2007 [decreto] art. 137 (vigor 1900-01-01). Reinforcement of the budgets of the entities for
judicial dematerialization, electronic communications in criminal procedure and electronic monitoring: up to
7 500 000 €. -/
def reforcoPermitido137 (x : Cents) : Bool := decide (x ≤ 7500000 * 100)

end Law.Acts.Lei_67_A_2007.P014
