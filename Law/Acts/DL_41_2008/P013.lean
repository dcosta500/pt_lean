import Law.Common

/-!
# DL 41/2008 (execution of the 2008 State Budget), batch 013: arts. 3 to 63

## Articles formalized
art. 3 (20 % cativo on four funding rubrics, exceptions, 15-day registration, release conditions), 4 (duodecimal
regime: exceptions a) to o), the 12 000 € floor; who may authorize an anticipation of twelfths), 6 (transition of
2007 balances, integration by 2008-04-30, cativo and State revenue on failure, EU exception, consigned balances),
9 (year-end deadlines, caducity of payment authorizations, credits effective until 2009-01-19), 14 (CGA charges by
day 15 of the payment month), 15 (petty cash: one twelfth, authorization above it, liquidation by 9 January),
19 (IGCP prior opinion above 500 000 € or 1 250 000 € accumulated), 22 (guarantees: prior information and quarterly
report by day 10), 23 (treasury unity: sanctions by reference to art. 47, school dispensation, 5 % dispensation
with alterable limit), 25 (prior authorization for vehicles and immovables, exceptions), 30 (tax/contributory
check, 25 % retention cap, proportional split), 31 (PTH loans 60/40, bank-loan conditions), 36 n.os 3, 5, 6
(processing of seconded staff pay, optional POCP in 2008, cleaning contracts), 39 (INE task contracts: 2008
dispensation, direct award up to EU thresholds, 30-day communication), 40 (2008 procurement regimes of n.os 1 to 3),
43, 45, 46, 52, 62 b) (information deadlines), 47 (10 % retentions and their restitution), 55 (IGFSS credit
lines up to 260 000 000 €, amortization by the end of the fiscal year), 56 (vehicles over 60 days, medical
services, 30-day communication, extra acts under 12 500 €), 63 (debt-limit calculation dates).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`; rates are milli-percent (1 % = 1000). Percentages are exact (`Law.scaled`, units of 10⁻⁵ cent);
  the decree never says how to round. Art. 30 n.º 5: the fiscal share is floored and the contributory share is the
  remainder, so the two add up to the retention exactly.
* Judgment facts (despachos, "situações excepcionais", "devidamente fundamentada", authorizations) are `Bool`
  inputs. EU procurement thresholds, the end of the fiscal year and holiday-free calendar facts are parameters.
* "até" a date or amount is inclusive (≤). Deadlines in days are calendar days (the decree never says "úteis").
* Art. 4 n.º 2: "até dois duodécimos por rubrica, com o limite de 30 000 € por duodécimo" is read as at most two
  twelfths per rubric and at most 30 000 € anticipated per twelfth. Art. 4 n.º 4: "excedido o montante de
  1 250 000 € por dotação" is read as the amount anticipated on that appropriation. A case within n.º 2 can never
  exceed the n.º 4 threshold (`n2_abaixo_limiar_n4`), so the "sem prejuízo do n.º 2 ... salvo" clause is coherent.
* Art. 25 n.º 1: the requirement of DL 40/93 art. 7 c) is read as qualifying the whole "funções de segurança e frota
  automóvel da Polícia Judiciária" exception (an input flag). Art. 25 n.º 3 is read conjunctively (pending judicial
  process and defence of State credits), as written ("e").
* Art. 55 n.º 2: "até ao montante máximo de 260 000 000 €" is read as a cap on the credit lines.
* Art. 6: an OE-transfer balance transits under n.º 1 a), b) or n.º 2; balances from other sources are integrated
  under n.º 3. Not integrated by 2008-04-30 → State revenue (n.º 5) except EU-origin balances
  (`n5_ue_nunca_receita`); n.º 4 cativo equals the non-integrated balances not delivered to the Treasury.

## Findings
none.

## Notes (not findings)
* Art. 47 n.º 4 a) applies n.os 1 and 2 to SFA for breach of the art. 46 deadlines; since art. 46 is in the same
  section III, n.º 1 already covers it: redundant. For integrated services n.º 4 b) adds a 10 % retention on credit
  release requests, except those for permanent pay (n.º 5).
* Art. 15 n.º 3 lets petty cash be liquidated until 9 January of the next year, two days after the 7 January 2009
  payment limit of art. 9 n.º 1/5 (`maneio_apos_limite_pagamento`); liquidation is not a payment, so no conflict.
* Art. 56 n.º 3 speaks of "contratos de avença referidos no número anterior" while n.º 2 speaks of acquisition of
  medical services; read as those contracts. Art. 62 n.º 1 c) cites "artigo 44.º" without naming the act; kept as an
  input. Art. 3 n.º 3 sets a 15-day deadline from publication also for the Lei 67-A/2007 cativos.
* Arts. 3, 4 n.º 1, 6, 9, 36 n.º 5, 39, 40, 43 n.º 1 e), 45, 46 n.º 4, 56 n.os 2-3, 63 are 2008 measures (the text
  names 2008 or "presente ano económico"); they are encoded with their dates and the year as an input where useful.

## Left out
Art. 31 n.os 3 and 4 (consent of adhering regions/municipalities to transfer reductions and monitoring), art. 36
n.os 1, 2, 4 (allocation and processing competences), art. 43 n.º 2 and art. 45 n.º 2 (content of the accounts,
further information on request), art. 55 n.os 1, 4, 5 (IGFSS may deal with banks / prefer DGTF), art. 62 n.º 2,
art. 63 n.º 3 (by reference to Lei 2/2007) (competence or procedure with no decidable condition).
-/

namespace Law.Acts.DL_41_2008.P013

open Law

/-- Publication date of DL 41/2008 (DB header: Diário da República n.º 49/2008, Série I de 2008-03-10). -/
def publicacao : Date := ⟨2008, 3, 10⟩

/-- Day `d` of the month after month `m` (1–12) of year `y`. -/
def diaMesSeguinte (y m d : Nat) : Date :=
  if m = 12 then ⟨y + 1, 1, d⟩ else ⟨y, m + 1, d⟩

/-- Last day of the month after month `m` (1–12) of year `y`. -/
def fimMesSeguinte (y m : Nat) : Date :=
  if m = 12 then ⟨y + 1, 1, 31⟩ else ⟨y, m + 1, Date.daysInMonth y (m + 1)⟩

/-- Day `d` of the month following the end of quarter `q` (1–4) of year `y`. -/
def diaAposTrimestre (y q d : Nat) : Date := diaMesSeguinte y (3 * q) d

/-- Last day of quarter `q` (1–4) of year `y`. -/
def fimTrimestre (y q : Nat) : Date := ⟨y, 3 * q, Date.daysInMonth y (3 * q)⟩

theorem daysInMonth_ge_28 (y m : Nat) : 28 ≤ Date.daysInMonth y m := by
  unfold Date.daysInMonth
  split
  · split <;> omega
  all_goals omega

/-! ## Art. 3 — Cativações -/

/-- The budget lines named in art. 3 n.º 1. -/
inductive Rubrica3
  | deslocacoesEstadas      -- 020213
  | estudosPareceres        -- 020214
  | outrosTrabalhosEspec    -- 020220
  | outrosServicos          -- 020225
  | outra
  deriving DecidableEq, Repr

/-- An appropriation as seen by art. 3. -/
structure Verba3 where
  rubrica : Rubrica3
  /-- In a funding (funcionamento) budget of an integrated service or SFA. -/
  orcamentoFuncionamento : Bool
  programacaoMilitar : Bool
  programacaoForcasSeguranca : Bool
  /-- In the budget of an SFA belonging to the SNS or to higher education. -/
  sfaSNSouEnsinoSuperior : Bool
  deriving DecidableEq, Repr

/-- Source: DL 41/2008 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 3 n.º 2
(vigor 1900-01-01). Whether the 20 % cativo applies: funding budget, one of the four rubrics, no exception. -/
def sujeitaCativo3 (v : Verba3) : Bool :=
  v.orcamentoFuncionamento && v.rubrica != .outra &&
    !(v.programacaoMilitar || v.programacaoForcasSeguranca || v.sfaSNSouEnsinoSuperior)

/-- Source: DL 41/2008 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Amount held (10⁻⁵ cent): 20 % of the initial
appropriation, in addition to the cativos of Lei 67-A/2007 art. 2. -/
def cativo3 (v : Verba3) (dotacaoInicial : Cents) : Int :=
  if sujeitaCativo3 v then scaled dotacaoInicial 20000 else 0

/-- Source: DL 41/2008 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Last day to register the cativos in the
information system: 15 days after publication. -/
def prazoRegisto3 : Date := publicacao.addDays 15

theorem prazoRegisto3_eq : prazoRegisto3 = ⟨2008, 3, 25⟩ := by decide +kernel

/-- Source: DL 41/2008 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Release only by despacho of the Finance Minister,
in view of budget execution, for exceptional reasons justified by despacho of the sectoral minister. -/
def descativacaoPermitida3 (despachoMEF emFuncaoExecucao razoesExcepcionaisFundamentadasTutela : Bool) : Bool :=
  despachoMEF && emFuncaoExecucao && razoesExcepcionaisFundamentadasTutela

/-! ## Art. 4 — Regime duodecimal -/

/-- Exceptions a) to o) of art. 4 n.º 1 other than f) (which is a value test). -/
inductive Excecao4
  | a_remuneracoesSegSocialInstalacoesDivida
  | b_financiamentoNaoReceitasGerais
  | c_receitasGeraisCofinanciados
  | d_cap50InvestimentosCapital
  | e_CGAouCap70MFAP
  | g_reforcosInscricoes
  | h_bolsasEnsinoSuperior
  | i_fundoFinanciamentoFreguesias
  | j_verbaArt23Lei67A
  | l_remuneracoesEleitosFreguesia
  | m_auxiliosFinanceirosCooperacao
  | n_P029PresidenciaUE
  | o_quotizacoesInternacionais
  deriving DecidableEq, Repr

/-- Source: DL 41/2008 [decreto] art. 4 n.º 1 (vigor 1900-01-01). In 2008 an appropriation is under the
duodecimal regime unless it falls in an exception a)–o); f) exempts annual values not above 12 000 €. -/
def sujeitaDuodecimos4 (ano : Nat) (excecoes : List Excecao4) (valorAnual : Cents) : Bool :=
  ano == 2008 && excecoes.isEmpty && decide (valorAnual > 1200000)

/-- Who may authorize an anticipation of twelfths. -/
inductive Autoridade4
  | dirigentePrimeiroGrau
  | entidadeAcordoOrcamento
  | ministroFinancas
  deriving DecidableEq, Repr

/-- A requested anticipation on one rubric/appropriation. -/
structure Antecipacao4 where
  sfa : Bool
  dentroOrcamentoAnual : Bool
  numDuodecimos : Nat
  montantePorDuodecimo : Cents
  deriving DecidableEq, Repr

/-- Total anticipated amount. -/
def Antecipacao4.total (a : Antecipacao4) : Cents := (a.numDuodecimos : Int) * a.montantePorDuodecimo

/-- Source: DL 41/2008 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Within the annual budget, up to two twelfths per
rubric and at most 30 000 € per twelfth: first-grade senior managers may authorize. -/
def casoN2_4 (a : Antecipacao4) : Bool :=
  a.dentroOrcamentoAnual && decide (a.numDuodecimos ≤ 2) && decide (a.montantePorDuodecimo ≤ 3000000)

/-- Source: DL 41/2008 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 4 n.º 3
(vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Competent authority: n.º 2
cases → manager; otherwise SFA → entity that agreed the budget unless above 1 250 000 € per appropriation;
otherwise the Finance Minister. -/
def competente4 (a : Antecipacao4) : Autoridade4 :=
  if casoN2_4 a then .dirigentePrimeiroGrau
  else if a.sfa && decide (a.total ≤ 125000000) then .entidadeAcordoOrcamento
  else .ministroFinancas

/-- Source: DL 41/2008 [decreto] art. 4 n.º 3 (vigor 1900-01-01). The Finance Minister may authorize only in
exceptional situations, on a justified proposal, once other solutions (flexible management, own revenue) are
exhausted. -/
def autorizavelMEF4 (excepcional propostaFundamentada outrasSolucoesEsgotadas : Bool) : Bool :=
  excepcional && propostaFundamentada && outrasSolucoesEsgotadas

/-- Any n.º 2 case stays far below the n.º 4 threshold (at most 60 000 €), so n.º 4's "salvo" never overrides n.º 2. -/
theorem n2_abaixo_limiar_n4 (a : Antecipacao4) (h : casoN2_4 a = true) (hpos : 0 ≤ a.montantePorDuodecimo) :
    a.total ≤ 6000000 := by
  simp [casoN2_4] at h
  obtain ⟨⟨_, h1⟩, h2⟩ := h
  unfold Antecipacao4.total
  obtain h0 | h0 | h0 : a.numDuodecimos = 0 ∨ a.numDuodecimos = 1 ∨ a.numDuodecimos = 2 := by omega
  all_goals (rw [h0]; unfold Cents at *; omega)

/-! ## Art. 6 — Saldos de gerência -/

/-- Origin of a 2007 SFA balance. -/
inductive Origem6 | transferenciaOE | receitasProprias | uniaoEuropeia | outra
  deriving DecidableEq, Repr

/-- A 2007 SFA balance. -/
structure Saldo6 where
  origem : Origem6
  /-- n.º 1 a): funding of social services and bodies financed by the SNS. -/
  funcionamentoSNS : Bool
  /-- n.º 1 b): "investimentos do plano" with EU funding, applied in co-financed projects of the same programme. -/
  planoCofinanciadoMesmoPrograma : Bool
  /-- n.º 2: concurrence of the Finance Minister. -/
  concordanciaMEF : Bool
  dataIntegracao : Option Date
  dataEntregaTesouro : Option Date
  deriving DecidableEq, Repr

/-- Source: DL 41/2008 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 6 n.º 2
(vigor 1900-01-01). An OE-transfer balance may transit to 2008 in case a), b) or with the minister's concurrence;
other balances are dealt with by n.º 3. -/
def transita6 (s : Saldo6) : Bool :=
  s.origem != .transferenciaOE || s.funcionamentoSNS || s.planoCofinanciadoMesmoPrograma || s.concordanciaMEF

/-- Source: DL 41/2008 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Integration deadline. -/
def prazoIntegracao6 : Date := ⟨2008, 4, 30⟩

/-- Integrated on time (a transiting balance, integrated by 2008-04-30). -/
def integradoNoPrazo6 (s : Saldo6) : Bool :=
  transita6 s && match s.dataIntegracao with
    | some d => decide (d ≤ prazoIntegracao6)
    | none => false

/-- Source: DL 41/2008 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Amount held back from the OE transfer: the
balance, when neither integrated nor delivered to the Treasury by 2008-04-30. -/
def cativo6 (s : Saldo6) (montante : Cents) : Cents :=
  let entregue := match s.dataEntregaTesouro with
    | some d => decide (d ≤ prazoIntegracao6)
    | none => false
  if integradoNoPrazo6 s || entregue then 0 else montante

/-- Source: DL 41/2008 [decreto] art. 6 n.º 5 (vigor 1900-01-01). A balance not integrated in time becomes State
revenue, despite organic laws, unless it comes from EU transfers. -/
def receitaEstado6 (s : Saldo6) : Bool :=
  !integradoNoPrazo6 s && s.origem != .uniaoEuropeia

theorem n5_ue_nunca_receita (s : Saldo6) (h : s.origem = .uniaoEuropeia) : receitaEstado6 s = false := by
  simp [receitaEstado6, h]

/-- Source: DL 41/2008 [decreto] art. 6 n.º 6 (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 6 n.º 7
(vigor 1900-01-01). Consigned-revenue balances of integrated services (and unspent EMEPC funds) transit; spending
consigned balances needs a Finance Minister despacho opening special credits. -/
def aplicacaoSaldoConsignado6 (despachoCreditosEspeciais : Bool) : Bool := despachoCreditosEspeciais

/-! ## Art. 9 — Year-end deadlines -/

/-- Source: DL 41/2008 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Charges must be payable by 2009-01-07. -/
def limitePagamento9 : Date := ⟨2009, 1, 7⟩

/-- Source: DL 41/2008 [decreto] art. 9 n.º 1 (vigor 1900-01-01). A charge may be contracted only if it can be
paid by the limit. -/
def encargoPermitido9 (dataPagamentoPossivel : Date) : Bool := decide (dataPagamentoPossivel ≤ limitePagamento9)

/-- Source: DL 41/2008 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Credit-release requests reach DGO delegations
by 2008-12-17, unless an exceptional case is justified by the sectoral minister and authorized by the MEF. -/
def pedidoLibertacaoAdmissivel9 (entrada : Date) (justificadoTutela autorizadoMEF : Bool) : Bool :=
  decide (entrada ≤ ⟨2008, 12, 17⟩) || (justificadoTutela && autorizadoMEF)

/-- Source: DL 41/2008 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Last day for operations of the delegations. -/
def limiteOperacoesDelegacoes9 : Date := ⟨2008, 12, 23⟩

/-- Source: DL 41/2008 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Last day to issue payment means (RAFE services). -/
def limiteMeiosPagamento9 : Date := ⟨2008, 12, 29⟩

/-- Source: DL 41/2008 [decreto] art. 9 n.º 5 (vigor 1900-01-01). A payment authorization lapses if not paid by
the n.º 1 limit. -/
def autorizacaoCaducada9 (pagaEm : Option Date) : Bool :=
  match pagaEm with
  | some d => decide (limitePagamento9 < d)
  | none => true

/-- Source: DL 41/2008 [decreto] art. 9 n.º 6 (vigor 1900-01-01). Credits originated or authorized by 2008-12-31
and effected by 2009-01-19 count for the 2008 budget execution. -/
def relevaExecucao2008_9 (origem efetivacao : Date) : Bool :=
  decide (origem ≤ ⟨2008, 12, 31⟩) && decide (efetivacao ≤ ⟨2009, 1, 19⟩)

theorem prazos9_ordenados :
    (⟨2008, 12, 17⟩ : Date) < limiteOperacoesDelegacoes9 ∧ limiteOperacoesDelegacoes9 < limiteMeiosPagamento9 ∧
    limiteMeiosPagamento9 < limitePagamento9 ∧ limitePagamento9 < (⟨2009, 1, 19⟩ : Date) := by decide

/-! ## Art. 14 — CGA pension charges -/

/-- Source: DL 41/2008 [decreto] art. 14 (vigor 1900-01-01). Third-party pension charges are delivered to the CGA by
day 15 of the month in which the pensions are paid. -/
def entregaTempestiva14 (anoPagamento mesPagamento : Nat) (entrega : Date) : Bool :=
  decide (entrega ≤ ⟨anoPagamento, mesPagamento, 15⟩)

/-! ## Art. 15 — Fundos de maneio -/

/-- Who authorizes a petty-cash fund. -/
inductive Autorizacao15 | orgaosDirigentes | tutelaEMinistroFinancas
  deriving DecidableEq, Repr

/-- Source: DL 41/2008 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 15 n.º 2
(vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Up to one twelfth of the
budget appropriation the managing bodies decide; above it, sectoral and Finance ministers (also for SFA). -/
def autorizacao15 (fundo dotacao : Cents) : Autorizacao15 :=
  if 12 * fundo ≤ dotacao then .orgaosDirigentes else .tutelaEMinistroFinancas

/-- Source: DL 41/2008 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Liquidation by 9 January of the following year. -/
def prazoLiquidacao15 (ano : Nat) : Date := ⟨ano + 1, 1, 9⟩

theorem maneio_apos_limite_pagamento : limitePagamento9 < prazoLiquidacao15 2008 := by decide

/-! ## Art. 19 — IGCP opinion -/

/-- Source: DL 41/2008 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 19 n.º 2
(vigor 1900-01-01). A financing operation of an autonomous service needs IGCP prior opinion if above 500 000 €, or
if the year's accumulated borrowing (including it) exceeds 1 250 000 €. -/
def sujeitaParecerIGCP19 (montanteOperacao acumuladoAno : Cents) : Bool :=
  decide (montanteOperacao > 50000000) || decide (acumuladoAno > 125000000)

/-- A small operation (100 000 €) still needs the opinion once the yearly total passes 1 250 000 €. -/
theorem n2_apanha_operacoes_pequenas : sujeitaParecerIGCP19 10000000 130000000 = true := by decide

/-! ## Art. 22 — Guarantees by public-law bodies -/

/-- Source: DL 41/2008 [decreto] art. 22 b) (vigor 1900-01-01). Quarterly report to DGTF by day 10 of the month
after the quarter. -/
def prazoInformacao22 (ano trimestre : Nat) : Date := diaAposTrimestre ano trimestre 10

/-- Source: DL 41/2008 [decreto] art. 22 a) (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 22 b)
(vigor 1900-01-01). Compliance: prior information on the guarantee requested, and the quarterly report on time. -/
def cumpre22 (pediuInformacaoPrevia : Bool) (ano trimestre : Nat) (entregaRelatorio : Date) : Bool :=
  pediuInformacaoPrevia && decide (entregaRelatorio ≤ prazoInformacao22 ano trimestre)

/-! ## Art. 23 — Unidade de tesouraria -/

/-- Source: DL 41/2008 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 23 n.º 4
(vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 23 n.º 5 (vigor 1900-01-01). Dispensed from the treasury-unity
duty: non-higher-education schools not yet in the RAFE, or an SFA (incl. EPE-regime) whose monthly average of daily
balances does not exceed `limite` (5 % unless altered by despacho) of its 2007 own revenue. -/
def dispensaUnidade23 (escolaNaoSuperiorNaoIntegrada sfa : Bool) (mediaSaldos receitasProprias2007 : Cents)
    (limite : Rate := 5000) : Bool :=
  escolaNaoSuperiorNaoIntegrada || (sfa && decide (mediaSaldos * 100000 ≤ receitasProprias2007 * limite))

theorem n5_aumentar_limite_preserva (esc sfa : Bool) (m r : Cents) (l1 l2 : Rate) (hr : 0 ≤ r) (hl : l1 ≤ l2)
    (h : dispensaUnidade23 esc sfa m r l1 = true) : dispensaUnidade23 esc sfa m r l2 = true := by
  simp only [dispensaUnidade23, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at *
  rcases h with h | ⟨hs, h⟩
  · exact Or.inl h
  · exact Or.inr ⟨hs, Int.le_trans h (Int.mul_le_mul_of_nonneg_left hl hr)⟩

/-! ## Art. 25 — Vehicles and immovables -/

/-- Kind of vehicle transaction. -/
inductive Operacao25
  | aquisicao
  | permuta
  | aluguer (dias : Nat)
  | locacaoOperacional
  deriving DecidableEq, Repr

/-- Purpose of the vehicle, for the exceptions of n.º 1. -/
inductive Destino25
  | segurancaOuFrotaPJ (requisitosDL40_93 : Bool)
  | defesaNacionalLPM
  | incendiosProteccaoCivilANPC
  | ambulanciaEmergenciaSaude
  | outro
  deriving DecidableEq, Repr

/-- The n.º 1 exceptions. -/
def excecao25 : Destino25 → Bool
  | .segurancaOuFrotaPJ r => r
  | .defesaNacionalLPM | .incendiosProteccaoCivilANPC | .ambulanciaEmergenciaSaude => true
  | .outro => false

/-- Source: DL 41/2008 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Purchase, exchange, rental over 60 days
(consecutive or not) or operating lease of motor vehicles by State services needs prior MEF authorization, save
the listed exceptions. -/
def veiculoCareceAutorizacao25 (op : Operacao25) (dest : Destino25) : Bool :=
  (match op with
    | .aluguer d => decide (d > 60)
    | _ => true) && !excecao25 dest

/-- Source: DL 41/2008 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 25 n.º 3
(vigor 1900-01-01). Onerous acquisition or exchange of immovables, or onerous constitution of real rights over them,
needs prior MEF authorization unless it results from a pending judicial process and defends State credits. -/
def imovelCareceAutorizacao25 (onerosaOuPermuta processoJudicialPendente defesaCreditosEstado : Bool) : Bool :=
  onerosaOuPermuta && !(processoJudicialPendente && defesaCreditosEstado)

/-! ## Art. 30 — Tax and contributory status before payments -/

/-- Source: DL 41/2008 [decreto] art. 30 n.º 1 (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 30 n.º 2
(vigor 1900-01-01). The payer must check the status when a certificate is legally required in the procedure and its
validity has expired; it demands a certificate unless the payee authorized consultation. -/
def exigeCertidao30 (certidaoExigidaNoProcedimento validadeDecorrida autorizouConsulta : Bool) : Bool :=
  certidaoExigidaNoProcedimento && validadeDecorrida && !autorizouConsulta

/-- Source: DL 41/2008 [decreto] art. 30 n.º 3 (vigor 1900-01-01). Retention (10⁻⁵ cent): the debt, capped at 25 % of
the payment. -/
def retencao30 (pagamento divida : Cents) : Int := min (divida * 100000) (scaled pagamento 25000)

/-- Source: DL 41/2008 [decreto] art. 30 n.º 5 (vigor 1900-01-01). Split of a cumulative retention between tax and
contributory creditors in proportion to their credits (fiscal share floored, contributory share the remainder). -/
def reparticao30 (pagamento dFiscal dContrib : Cents) : Int × Int :=
  let r := retencao30 pagamento (dFiscal + dContrib)
  let s := dFiscal + dContrib
  let f := if s = 0 then 0 else r * dFiscal / s
  (f, r - f)

theorem n5_total_ate_25 (p f c : Cents) :
    (reparticao30 p f c).1 + (reparticao30 p f c).2 ≤ scaled p 25000 := by
  simp only [reparticao30, retencao30]
  omega

theorem n3_nao_excede_divida (p d : Cents) : retencao30 p d ≤ d * 100000 := Int.min_le_left _ _

/-! ## Art. 31 — Programa Pagar a Tempo e Horas -/

/-- Source: DL 41/2008 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Split (10⁻⁵ cent): credit institution 60 %,
State through DGTF 40 %. -/
def parcelas31 (total : Cents) : Int × Int := (scaled total 60000, scaled total 40000)

theorem parcelas31_somam (t : Cents) : (parcelas31 t).1 + (parcelas31 t).2 = t * 100000 := by
  simp only [parcelas31, scaled]; omega

/-- Terms of the credit-institution loan. -/
structure Emprestimo31 where
  prazoMeses : Nat
  vistoTC : Date
  ultimaUtilizacao : Date
  periodicidadeMeses : Nat
  carenciaMeses : Nat
  deriving DecidableEq, Repr

/-- Source: DL 41/2008 [decreto] art. 31 n.º 2 (vigor 1900-01-01). At most five years; drawdown within 30 days of the
Court of Auditors' visa; instalments at most half-yearly; no grace period. -/
def conforme31 (e : Emprestimo31) : Bool :=
  decide (e.prazoMeses ≤ 60) && decide (e.ultimaUtilizacao ≤ e.vistoTC.addDays 30) &&
    decide (1 ≤ e.periodicidadeMeses ∧ e.periodicidadeMeses ≤ 6) && e.carenciaMeses == 0

/-! ## Art. 36 — Ministry of Education -/

/-- Source: DL 41/2008 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Pay of seconded or displaced staff in a public
basic/secondary school is processed by the school where they serve when the origin is also such a school. -/
def processadoNoServicoExercicio36 (exerceEmEscolaPublicaBasSec origemEscolaPublicaBasSec : Bool) : Bool :=
  exerceEmEscolaPublicaBasSec && origemEscolaPublicaBasSec

/-- Source: DL 41/2008 [decreto] art. 36 n.º 5 (vigor 1900-01-01). POCP-Educação optional (simplified regime allowed)
for non-higher-education schools during 2008. -/
def pocpFacultativo36 (ano : Nat) (escolaNaoSuperior : Bool) : Bool := escolaNaoSuperior && ano == 2008

/-- Source: DL 41/2008 [decreto] art. 36 n.º 6 (vigor 1900-01-01). Part-time fixed-term cleaning contracts:
authorized by the regional directorate, in a situation of Lei 23/2004 art. 9 n.º 1, within the chapter 03 amounts. -/
def contratoLimpezaPermitido36 (autorizadoDRE situacaoArt9Lei23_2004 : Bool) (encargoAcumulado dotacao : Cents) :
    Bool :=
  autorizadoDRE && situacaoArt9Lei23_2004 && decide (encargoAcumulado ≤ dotacao)

/-! ## Art. 39 — INE task contracts -/

/-- Source: DL 41/2008 [decreto] art. 39 n.º 1 (vigor 1900-01-01). In 2008 INE task contracts for statistical data
collection, within the appropriation, need no prior opinion under DL 41/84 art. 17. -/
def dispensaParecer39 (ano : Nat) (dentroDotacao : Bool) : Bool := ano == 2008 && dentroDotacao

/-- Source: DL 41/2008 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Direct award allowed up to the EU thresholds;
communication to the finance minister within 30 days of signature. -/
def ajusteDirecto39 (valor limiarComunitario : Cents) : Bool := decide (valor ≤ limiarComunitario)

/-- Source: DL 41/2008 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Last day to communicate the contract. -/
def prazoComunicacao39 (celebracao : Date) : Date := celebracao.addDays 30

/-! ## Art. 40 — Procurement regimes for 2008 -/

/-- Applicable regime. -/
inductive Regime40
  | isentoFormalidades
  | negociacaoAjusteSemConsulta
  | negociacaoAjusteTresConsultas
  | regimeGeral
  deriving DecidableEq, Repr

/-- Classification of a 2008 expense under art. 40. -/
structure Despesa40 where
  /-- Falls under one of n.º 1 a) to h). -/
  alineaN1 : Bool
  /-- Falls under one of n.º 2 a) to d). -/
  alineaN2 : Bool
  /-- n.º 3: MNE contract under a development-cooperation agreement, with an entity seated in a signatory State and
  for its benefit. -/
  cooperacaoMNE : Bool
  estadoSignatarioEEE : Bool
  deriving DecidableEq, Repr

/-- Source: DL 41/2008 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 40 n.º 2
(vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Most favourable regime available
in 2008: n.º 3 exemption (no value cap, State not an EEA signatory); up to the EU threshold, n.º 2 without and n.º 1
with consultation of at least three entities; otherwise the general regime. -/
def regime40 (ano : Nat) (d : Despesa40) (valor limiarComunitario : Cents) : Regime40 :=
  if ano ≠ 2008 then .regimeGeral
  else if d.cooperacaoMNE && !d.estadoSignatarioEEE then .isentoFormalidades
  else if valor ≤ limiarComunitario then
    (if d.alineaN2 then .negociacaoAjusteSemConsulta
     else if d.alineaN1 then .negociacaoAjusteTresConsultas else .regimeGeral)
  else .regimeGeral

/-- Source: DL 41/2008 [decreto] art. 40 n.º 1 (vigor 1900-01-01). A negotiated/direct award under n.º 1 must consult
at least three entities. -/
def consultasSuficientes40 (r : Regime40) (consultas : Nat) : Bool :=
  match r with
  | .negociacaoAjusteTresConsultas => decide (3 ≤ consultas)
  | _ => true

/-- n.º 3 has no value ceiling, unlike n.os 1 and 2. -/
theorem n3_sem_limiar (d : Despesa40) (h : d.cooperacaoMNE = true) (h2 : d.estadoSignatarioEEE = false)
    (v l : Cents) : regime40 2008 d v l = .isentoFormalidades := by
  simp [regime40, h, h2]

/-! ## Art. 43 — SFA reporting -/

/-- Source: DL 41/2008 [decreto] art. 43 n.º 1 a) (vigor 1900-01-01). Monthly accounts and budget changes: by day 15
of the following month. -/
def prazoMensal43 (ano mes : Nat) : Date := diaMesSeguinte ano mes 15

/-- Source: DL 41/2008 [decreto] art. 43 n.º 1 b) (vigor 1900-01-01). Quarterly execution report and debt/assets
situation: by day 30 of the month after the quarter. -/
def prazoTrimestralRelatorio43 (ano trimestre : Nat) : Date := diaAposTrimestre ano trimestre 30

/-- Source: DL 41/2008 [decreto] art. 43 n.º 1 c) (vigor 1900-01-01). Quarterly financing operations: by day 15 of
the month after the quarter. -/
def prazoTrimestralFinanciamento43 (ano trimestre : Nat) : Date := diaAposTrimestre ano trimestre 15

/-- Source: DL 41/2008 [decreto] art. 43 n.º 1 d) (vigor 1900-01-01). EU-funded revenue and expense: by 15 February
and by 15 August. -/
def prazosFundosComunitarios43 (ano : Nat) : List Date := [⟨ano, 2, 15⟩, ⟨ano, 8, 15⟩]

/-- Source: DL 41/2008 [decreto] art. 43 n.º 1 e) (vigor 1900-01-01). 2007 accounts with self-financing and balance
information: by 2008-04-30. -/
def prazoContas2007_43 : Date := ⟨2008, 4, 30⟩

/-! ## Art. 45 — Other public entities in the general-government perimeter -/

/-- Information DGO may request. -/
inductive Info45 | balancoDR | balanceteMensal | dividaActivosTrimestral
  deriving DecidableEq, Repr

/-- Source: DL 41/2008 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Deadlines, if DGO requests them from an entity
in the perimeter during 2008: a) balance sheet by 28 February of the following year (`periodo` = the reference
month for b), quarter for c)); b) by day 15 of the next month; c) by day 30 of the month after the quarter. -/
def prazo45 (ano : Nat) (periodo : Nat) : Info45 → Date
  | .balancoDR => ⟨ano + 1, 2, 28⟩
  | .balanceteMensal => diaMesSeguinte ano periodo 15
  | .dividaActivosTrimestral => diaAposTrimestre ano periodo 30

/-- Source: DL 41/2008 [decreto] art. 45 n.º 1 (vigor 1900-01-01). The duty exists only on request and for an entity
in the perimeter (national-accounts sense) during 2008. -/
def deveInformar45 (pedidoDGO noPerimetro2008 : Bool) : Bool := pedidoDGO && noPerimetro2008

/-! ## Art. 46 — Staff information -/

/-- Source: DL 41/2008 [decreto] art. 46 n.º 4 (vigor 1900-01-01). First upload (data at 2007-12-31) by 2008-03-31. -/
def prazoCarregamentoInicial46 : Date := ⟨2008, 3, 31⟩

/-- Source: DL 41/2008 [decreto] art. 46 n.º 4 (vigor 1900-01-01). Quarterly update by day 15 of the month after the
quarter. -/
def prazoActualizacao46 (ano trimestre : Nat) : Date := diaAposTrimestre ano trimestre 15

/-! ## Art. 47 — Non-compliance with information duties -/

/-- Type of entity. -/
inductive Entidade47 | servicoIntegrado | sfa
  deriving DecidableEq, Repr

/-- Source: DL 41/2008 [decreto] art. 47 n.º 1 (vigor 1900-01-01). Retention (10⁻⁵ cent): 10 % of the monthly
twelfth of OE transfers, made in the twelfth of the month after the breach. -/
def retencaoDuodecimo47 (duodecimo : Cents) : Int := scaled duodecimo 10000

/-- Source: DL 41/2008 [decreto] art. 47 n.º 4 b) (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 47 n.º 5
(vigor 1900-01-01). Integrated services late with art. 46 data: 10 % of each credit-release request of the next
month, except requests for permanent pay. -/
def retencaoPLC47 (pedido : Cents) (remuneracoesCertasPermanentes : Bool) : Int :=
  if remuneracoesCertasPermanentes then 0 else scaled pedido 10000

/-- Consequences of a breach. -/
structure Consequencias47 where
  retencaoDuodecimo : Bool
  suspensaoAnaliseDGO : Bool
  retencaoPLC : Bool
  deriving DecidableEq, Repr

/-- Source: DL 41/2008 [decreto] art. 47 n.º 1 (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 47 n.º 2
(vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 47 n.º 4 (vigor 1900-01-01). Breach of a section III duty →
retention and DGO suspension until cured; late art. 46 data → same for SFA, PLC retention for integrated services. -/
def consequencias47 (e : Entidade47) (incumpreSeccao atrasoArt46 : Bool) : Consequencias47 :=
  { retencaoDuodecimo := incumpreSeccao || (atrasoArt46 && e == .sfa),
    suspensaoAnaliseDGO := incumpreSeccao || (atrasoArt46 && e == .sfa),
    retencaoPLC := atrasoArt46 && e == .servicoIntegrado }

/-- Source: DL 41/2008 [decreto] art. 47 n.º 1 (vigor 1900-01-01). Month (year, month) in which the retention is made:
the month after the breach. -/
def mesRetencao47 (ano mes : Nat) : Nat × Nat := if mes = 12 then (ano + 1, 1) else (ano, mes + 1)

/-- Source: DL 41/2008 [decreto] art. 47 n.º 3 (vigor 1900-01-01). Retained amounts are restored with the twelfth of
the month after the information is provided. -/
def mesReposicao47 (anoPrestacao mesPrestacao : Nat) : Nat × Nat := mesRetencao47 anoPrestacao mesPrestacao

/-- Source: DL 41/2008 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Breach of treasury unity (n.º 1, Lei 67-A/2007 art.
102 n.os 1 and 2) triggers art. 47 n.os 1 and 2: retention of 10 % of the twelfth and DGO suspension. -/
def sancoesUnidade23 (incumpre : Bool) (duodecimo : Cents) : Int × Bool :=
  if incumpre then (retencaoDuodecimo47 duodecimo, true) else (0, false)

/-! ## Art. 52 — Social security information -/

/-- Source: DL 41/2008 [decreto] art. 52 n.º 1 (vigor 1900-01-01). Institutions report to IGFSS by day 10 of the next
month. -/
def prazoInstituicoes52 (ano mes : Nat) : Date := diaMesSeguinte ano mes 10

/-- Source: DL 41/2008 [decreto] art. 52 n.º 2 (vigor 1900-01-01). IGFSS reports to DGO by the end of the next month. -/
def prazoIGFSS52 (ano mes : Nat) : Date := fimMesSeguinte ano mes

/-- Source: DL 41/2008 [decreto] art. 52 n.º 3 (vigor 1900-01-01). Debt and assets: by 31 January and 31 July. -/
def prazosDivida52 (ano : Nat) : List Date := [⟨ano, 1, 31⟩, ⟨ano, 7, 31⟩]

/-- Source: DL 41/2008 [decreto] art. 52 n.º 4 (vigor 1900-01-01). Quarterly debt data: within 30 days after the end
of the quarter. -/
def prazoTrimestral52 (ano trimestre : Nat) : Date := (fimTrimestre ano trimestre).addDays 30

/-- The institutions' deadline always precedes the IGFSS forwarding deadline, every month. -/
theorem n1_antes_n2 (ano mes : Nat) : prazoInstituicoes52 ano mes < prazoIGFSS52 ano mes := by
  unfold prazoInstituicoes52 prazoIGFSS52 diaMesSeguinte fimMesSeguinte
  have := daysInMonth_ge_28 ano (mes + 1)
  split
  · show Date.key _ < Date.key _
    simp [Date.key]
  · show Date.key _ < Date.key _
    simp only [Date.key]; omega

/-! ## Art. 55 — IGFSS and the banking system -/

/-- Source: DL 41/2008 [decreto] art. 55 n.º 2 (vigor 1900-01-01). Short-term credit lines for ESF co-financed
training: at most 260 000 000 €, subject to Lei 91/2001 art. 47 n.º 2 (an input). -/
def linhaCreditoPermitida55 (montante : Cents) (cumpreArt47n2Lei91 : Bool) : Bool :=
  decide (montante ≤ 26000000000) && cumpreArt47n2Lei91

/-- Source: DL 41/2008 [decreto] art. 55 n.º 3 (vigor 1900-01-01). Lines are amortized by the end of the fiscal year
(a parameter). -/
def amortizacaoTempestiva55 (fimExercicio amortizacao : Date) : Bool := decide (amortizacao ≤ fimExercicio)

/-! ## Art. 56 — Social security purchases -/

/-- Source: DL 41/2008 [decreto] art. 56 n.º 1 (vigor 1900-01-01). Non-free use of vehicles (incl. rental with or
without driver) for over 60 days, consecutive or not, needs prior authorization of the Labour minister. -/
def veiculoCareceAutorizacao56 (gratuito : Bool) (dias : Nat) : Bool := !gratuito && decide (dias > 60)

/-- Source: DL 41/2008 [decreto] art. 56 n.º 2 (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 56 n.º 3
(vigor 1900-01-01). Medical services for incapacity verification/certification: direct award up to the EU threshold
in the current (2008) year; signing and renewal dispensed from the finance opinion, renewal also from the sectoral
authorization. -/
def ajusteDirectoMedico56 (ano : Nat) (valor limiarComunitario : Cents) : Bool :=
  ano == 2008 && decide (valor ≤ limiarComunitario)

/-- Source: DL 41/2008 [decreto] art. 56 n.º 4 (vigor 1900-01-01). Communication within 30 days of signature. -/
def prazoComunicacao56 (celebracao : Date) : Date := celebracao.addDays 30

/-- Source: DL 41/2008 [decreto] art. 56 n.º 5 (vigor 1900-01-01). Extra medical acts by currently contracted experts
count as lawfully awarded if the contract value is below 12 500 €. -/
def actosExtraAdjudicados56 (valorContrato : Cents) : Bool := decide (valorContrato < 1250000)

/-! ## Arts. 62–63 — Municipalities -/

/-- Source: DL 41/2008 [decreto] art. 62 n.º 1 (vigor 1900-01-01). b) assets, liabilities, excepted loans and net
debt: by day 30 of the month after the quarter (a) and c) follow other deadlines, inputs). -/
def prazoActivosPassivos62 (ano trimestre : Nat) : Date := diaAposTrimestre ano trimestre 30

/-- Source: DL 41/2008 [decreto] art. 63 n.º 1 (vigor 1900-01-01). DGAL computes net and short/medium-long term debt
from data supplied by municipalities by 2008-04-30. -/
def prazoInformacaoMunicipios63 : Date := ⟨2008, 4, 30⟩

/-- Source: DL 41/2008 [decreto] art. 63 n.º 2 (vigor 1900-01-01). Source: DL 41/2008 [decreto] art. 63 n.º 4
(vigor 1900-01-01). DGAL communicates the debt amounts and the 2008 limits, with calculations, to each municipality
and to DGO by 2008-05-15. -/
def comunicacaoTempestiva63 (comunicacao : Date) (incluiCalculos : Bool) : Bool :=
  decide (comunicacao ≤ ⟨2008, 5, 15⟩) && incluiCalculos

end Law.Acts.DL_41_2008.P013
