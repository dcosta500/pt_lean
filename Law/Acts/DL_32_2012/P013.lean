import Law.Common

/-!
# Decreto-Lei n.º 32/2012 (execution of the 2012 State Budget), batch 013

Published in DR n.º 31/2012, Série I, of 2012-02-13; art. 95 (read): "entra em vigor no dia seguinte ao da sua
publicação"; art. 94 (read): effects from 1 January 2012.

## Articles formalized
* 4: commitments within available funds; prerequisites a)-c); determination by the 5th working day; n.º 6 report.
* 9: delivery of general-revenue balances (15 working days), exceptions, transition of 2011 own-revenue / EU
  balances, n.º 4 abatement, IGFSS destination (SCML excepted), CPL, special credits, 30 May 2012 integration.
* 11: year-end dates (7 Jan 2013 payment limit and lapse, 17 Dec requests, 28 Dec payment means and re-emissions,
  18 Jan 2013 revenue collection).
* 14: PMP > 90 days obliges quarterly publication of debts overdue > 60 days; DGO list; contract clause.
* 15: fundos de maneio (≤ 1/12 of the budget net of cativos, otherwise authorization; liquidation 9 / 31 Jan).
* 17: «Tesouro Português» card (mandatory for electronic / credit-card payments; holders; one-month issue).
* 23: ADSE discounts during absences; monthly instalments ≤ 1 % of base pay; other health systems.
* 26: IGCP prior review above 500 000 € per operation or 1 250 000 € accumulated per year.
* 27: IFAP (100 € / 10 €), minimum reposição 25 €, IPTM (25 € / 10 €).
* 29, 30: reporting deadlines on guarantees and loans (day 10), IFDR quarterly reports and transfers.
* 32: vehicles (prior authorization, 60-day rental threshold, exceptions a)-e), three-for-one scrapping, used
  vehicles 3-4 years < 60 000 km), immovables (judicial exception), n.º 8 dispensation.
* 37: special procedures up to EU thresholds with ≥ 3 consulted, authorization, urgent public tender conditions,
  15-day minimum, n.º 6 exemption, Camões exception.
* 44: who processes pay of teachers in mobility (n.º 3); cleaning contracts within the chapter 06 amounts.
* 51, 64, 65, 68, 69: reporting deadlines (tables of items and their deadline).
* 54: IGFSS short-term credit lines ≤ 260 M€, repaid by year end; guarantees to IPSS ≤ 100 M€; IGCP preference.
* 55: direct award of medical services up to EU thresholds; extra acts deemed awarded below 12 500 €.
* 58: DGAL debt calculation dates (10 May / 15 June 2012).
* 60: default IRS participation 5 % (with Lei 2/2007 art. 20, read: maximum "até 5%").
* 66: 15 % retention on ACSS transfers for missing monthly accounts; restitution.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); percentages kept exact (10⁻⁵ cent). Judgment facts,
  authorizations and list memberships are `Bool` inputs; EU thresholds and the CCP art. 19 b) value are parameters.
* Working days: Monday-Friday minus a caller-supplied holiday predicate. With no holiday, 15 working days after
  2012-02-13 is 2012-03-05 (`prazo15_sem_feriados`).
* Monthly deadlines are attached to the reference month; quarterly ones to the last month of the quarter.
  "Até ao dia 30 do mês seguinte ao (final do) trimestre" always names a real date (`dia30_trimestre_valido`).
* 9 n.º 4: the non-consigned balance is reduced by, and the Treasury receives, the smaller of the balance and the
  releases/reinforcements of the previous year (same reading as DL 25/2017 art. 16 n.º 2).
* 9 n.º 5 says "Para efeitos do disposto no n.º 3 ... devem ser entregues", but n.º 3 makes balances transit; the
  delivery it means is the n.º 4 one. Drafting slip, note only: `destino9` sends deliveries to IGFSS.
* 4 n.º 1 cites "n.º 6 do artigo 82.º"; art. 82 is a numbered list of definitions, item 6) «Fundos disponíveis».
  Harmless; art. 4 n.º 2 repeats art. 84 n.º 1 (read). Notes.
* 14: the published list covers debts overdue > 60 days, wider than art. 82 5) «pagamentos em atraso» (> 90 days):
  `lista14_inclui_nao_atrasados`. Deliberate, not a finding.
* 26 n.º 2: "ultrapassem em cada ano o montante acumulado de endividamento" = the year's accumulated borrowing
  including this operation exceeds 1 250 000 €.
* 51 n.º 2 and art. 70 (read) give IGFSS the same deadlines (art. 70 adds the art. 64 information and economic
  classification): duplication, note (`igfss_51_70_mesmo_prazo`).
* 66 n.º 3 vs art. 71 (read, same chapter VI): both retain 15 % for missing information; art. 71 n.º 2 spares
  certain permanent pay, art. 66 has no such exception; restitution timing differs. Read cumulatively, an SNS
  entity loses 30 % (`retencao_66_71_cumulativa`); lex specialis (art. 66 displaces art. 71) resolves it. Note.
* 66 n.º 4 "no limite no mês seguinte ao das retenções": restitution in the month the information is sent, at the
  latest in the month after the retention when sent by then (`limiteReposicao66`).

## Findings
None.

## Left out
4 n.os 4-5 (record keeping, verifying institutions); 9 n.º 7 purpose detail; 17 n.º 5; 30 n.º 2 (despacho content);
32 n.º 6 content of DL 170/2008 art. 9 n.º 2 (input); 44 n.os 1, 2, 4-6 (organisational); 51 n.º 2 d), 65 n.os 6, 9,
68 n.º 1 c) and n.º 2, 69 n.º 1 d) and n.os 3, 5 (no deadline in the text); 58 n.os 3-4 (limits are set by
Lei 64-B/2011 art. 66, not read).
-/

namespace Law.Acts.DL_32_2012.P013

open Law

/-! ## Dates, months, working days -/

/-- Source: DL 32/2012 [decreto] art. 95 (vigor 1900-01-01). Publication date (DR n.º 31/2012 of 2012-02-13);
the decree enters into force the following day. -/
def publicacao : Date := ⟨2012, 2, 13⟩

/-- Source: DL 32/2012 [decreto] art. 95 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entradaEmVigor : Date := publicacao.addDays 1

/-- The month after `(y, m)`. -/
def mesSeguinte (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- Day `d` of the month following `(y, m)`. -/
def diaMesSeguinte (y m d : Nat) : Date := ⟨(mesSeguinte y m).1, (mesSeguinte y m).2, d⟩

/-- Last day of the month following `(y, m)`. -/
def fimMesSeguinte (y m : Nat) : Date :=
  ⟨(mesSeguinte y m).1, (mesSeguinte y m).2, Date.daysInMonth (mesSeguinte y m).1 (mesSeguinte y m).2⟩

/-- Last month of quarter `q` (1-4). -/
def mesFimTrimestre (q : Nat) : Nat := 3 * q

/-- Day 30 of the month after any quarter is a real date (April, July, October, January). -/
theorem dia30_trimestre_valido (y : Nat) :
    ∀ q ∈ [1, 2, 3, 4], (diaMesSeguinte y (mesFimTrimestre q) 30).valid = true := by
  intro q hq
  simp only [List.mem_cons, List.mem_nil_iff, or_false] at hq
  rcases hq with h | h | h | h <;> subst h <;>
    simp [diaMesSeguinte, mesSeguinte, mesFimTrimestre, Date.valid, Date.daysInMonth]

/-- A working day: Monday to Friday and not a holiday (holidays are an input). -/
def diaUtil (feriado : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !feriado t

/-- The first working day strictly after `t` (searching at most 31 days ahead). -/
def proxUtil (feriado : Date → Bool) (t : Date) : Date :=
  go 31 (t.addDays 1)
where
  go : Nat → Date → Date
    | 0, d => d
    | k + 1, d => if diaUtil feriado d then d else go k (d.addDays 1)

/-- The `n`-th working day after `t`. -/
def addDiasUteis (feriado : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => proxUtil feriado (addDiasUteis feriado t n)

/-- The `n`-th working day (n ≥ 1) of month `(y, m)`. -/
def nesimoDiaUtil (feriado : Date → Bool) (y m n : Nat) : Date :=
  let d1 : Date := ⟨y, m, 1⟩
  if diaUtil feriado d1 then addDiasUteis feriado d1 (n - 1) else addDiasUteis feriado d1 n

/-- Source: DL 32/2012 [decreto] art. 9 n.os 1, 4 e 10 (vigor 1900-01-01). Deadline: 15 working days after
publication. -/
def prazo15 (feriado : Date → Bool) : Date := addDiasUteis feriado publicacao 15

theorem prazo15_sem_feriados : prazo15 (fun _ => false) = ⟨2012, 3, 5⟩ := by decide +kernel

/-! ## Article 4: commitments -/

/-- Source: DL 32/2012 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Available funds must be determined by the 5th
working day of each month. -/
def limiteFundosDisponiveis (feriado : Date → Bool) (y m : Nat) : Date := nesimoDiaUtil feriado y m 5

/-- March 2012 starts on a Thursday: with no holiday, the 5th working day is 7 March. -/
theorem limiteFundos_marco2012 : limiteFundosDisponiveis (fun _ => false) 2012 3 = ⟨2012, 3, 7⟩ := by
  decide +kernel

/-- Source: DL 32/2012 [decreto] art. 4 n.os 2-3 (vigor 1900-01-01). A new commitment may be assumed only if the
commitments (existing plus new) stay within available funds and a) legal conformity was checked, b) it was
registered in the budget-execution system, c) a valid sequential commitment number was issued and shown on the
order. -/
def compromissoAdmissivel (fundosDisponiveis compromissosAssumidos novo : Cents)
    (conformidadeLegal registado numeroCompromisso : Bool) : Bool :=
  decide (compromissosAssumidos + novo ≤ fundosDisponiveis) && conformidadeLegal && registado && numeroCompromisso

/-- Source: DL 32/2012 [decreto] art. 4 n.º 6 (vigor 1900-01-01). Breach of n.os 1-3 (late determination, excess
over available funds, missing prerequisite) is reported for audit and for DGO's monthly list. -/
def incumprimento4 (feriado : Date → Bool) (y m : Nat) (determinadoEm : Date) (fundos assumidos novo : Cents)
    (conf reg num : Bool) : Bool :=
  decide (limiteFundosDisponiveis feriado y m < determinadoEm) ||
    !compromissoAdmissivel fundos assumidos novo conf reg num

/-- No prerequisite of n.º 3 can be dispensed by having enough funds. -/
theorem compromisso_sem_numero (f a n : Cents) (c r : Bool) : compromissoAdmissivel f a n c r false = false := by
  simp [compromissoAdmissivel]

/-! ## Article 9: transition of balances -/

inductive Excecao9 | contrapartidaNacional | ensinoSuperior
  deriving DecidableEq, Repr

/-- Source: DL 32/2012 [decreto] art. 9 n.os 1-2 (vigor 1900-01-01). General-revenue balances of integrated
services and autonomous funds go to the Treasury, except co-financing counterpart and higher-education balances. -/
def entrega9 (origemReceitasGerais : Bool) (e : Option Excecao9) : Bool :=
  origemReceitasGerais && e.isNone

/-- Source: DL 32/2012 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Own-revenue and EU-fund balances of the 2011
execution transit to 2012. -/
def transita9 (receitasProprias fundosEuropeus : Bool) (anoApuramento : Nat) : Bool :=
  (receitasProprias || fundosEuropeus) && anoApuramento == 2011

/-- Source: DL 32/2012 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Amount of a non-consigned transiting balance
delivered to the Treasury: the smaller of the balance and the previous year's general-revenue releases and
provisional-allocation reinforcements in favour of the service. -/
def abate9 (saldo descativacoesReforcos : Cents) (consignado : Bool) : Cents :=
  if consignado then 0 else max 0 (min saldo descativacoesReforcos)

/-- What stays with the service after the n.º 4 abatement. -/
def transitaLiquido9 (saldo dr : Cents) (consignado : Bool) : Cents := saldo - abate9 saldo dr consignado

theorem transitaLiquido9_nonneg (s dr : Cents) (c : Bool) (h : 0 ≤ s) : 0 ≤ transitaLiquido9 s dr c := by
  unfold transitaLiquido9 abate9; unfold Cents at *; split <;> omega

inductive Destino9 | tesourariaEstado | igfss
  deriving DecidableEq, Repr

/-- Source: DL 32/2012 [decreto] art. 9 n.os 5-6 (vigor 1900-01-01). Deliveries of balances that come from the
social-security budget (not from general State revenue), or from transfers funded by it, go to IGFSS; SCML
excepted. -/
def destino9 (origemSegSocial scml : Bool) : Destino9 :=
  if origemSegSocial && !scml then .igfss else .tesourariaEstado

/-- Source: DL 32/2012 [decreto] art. 9 n.º 7 (vigor 1900-01-01). The CPL 2011 balance from sale of assets or from
succession in credits of extinct bodies is integrated in its 2012 budget, earmarked for building or buying
residential care property. -/
def integraCPL9 (alienacaoPatrimonio sucessaoCreditos : Bool) : Bool := alienacaoPatrimonio || sucessaoCreditos

/-- Source: DL 32/2012 [decreto] art. 9 n.º 8 (vigor 1900-01-01). Spending transferred balances requires special
credits and authorization of the finance minister. -/
def aplicacaoSaldos9 (creditoEspecial autorizacaoFinancas : Bool) : Bool := creditoEspecial && autorizacaoFinancas

/-- Source: DL 32/2012 [decreto] art. 9 n.º 9 (vigor 1900-01-01). Balances of n.os 2 and 3 are integrated in the
State Budget by 30 May 2012. -/
def integracao9 : Date := ⟨2012, 5, 30⟩

/-- Source: DL 32/2012 [decreto] art. 9 n.os 1, 4 e 10 (vigor 1900-01-01). A delivery (general revenue, n.º 4
abatement, or balances of earlier years that do not transit) is timely iff made by the 15th working day after
publication. -/
def entrega9Tempestiva (feriado : Date → Bool) (d : Date) : Bool := decide (d ≤ prazo15 feriado)

/-! ## Article 11: year-end deadlines -/

/-- Source: DL 32/2012 [decreto] art. 11 n.os 1 e 4 (vigor 1900-01-01). Last payment date for 2012 charges. -/
def limitePagamento11 : Date := ⟨2013, 1, 7⟩

/-- Source: DL 32/2012 [decreto] art. 11 n.º 1 (vigor 1900-01-01). A charge may be contracted only if it can be paid
by 7 Jan 2013. -/
def encargoPermitido11 (dataPagamentoPossivel : Date) : Bool := decide (dataPagamentoPossivel ≤ limitePagamento11)

/-- Source: DL 32/2012 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Credit-release and fund-transfer requests reach
DGO by 17 Dec 2012, unless exceptional, justified by the sector minister and authorized by finance. -/
def pedidoAdmissivel11 (entrada : Date) (justificado autorizado : Bool) : Bool :=
  decide (entrada ≤ ⟨2012, 12, 17⟩) || (justificado && autorizado)

/-- Source: DL 32/2012 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Integrated services: payment means issued by
28 Dec 2012; payment-file re-emissions reported to 31 Dec are allowed if the value date is within n.º 1. -/
def meioPagamentoValido11 (emissao : Date) (reemissao : Bool) (dataValor : Date) : Bool :=
  if reemissao then decide (dataValor ≤ limitePagamento11) else decide (emissao ≤ ⟨2012, 12, 28⟩)

/-- Source: DL 32/2012 [decreto] art. 11 n.º 4 (vigor 1900-01-01). A payment authorization not paid within the
n.º 1 limit lapses. -/
def autorizacaoCaducada11 (pagoEm : Option Date) : Bool :=
  match pagoEm with
  | some d => decide (limitePagamento11 < d)
  | none => true

/-- Source: DL 32/2012 [decreto] art. 11 n.º 5 (vigor 1900-01-01). Revenue originated or authorized by 31 Dec 2012
and collected by 18 Jan 2013 counts for the 2012 execution. -/
def receitaRelevante2012 (origem cobranca : Date) : Bool :=
  decide (origem ≤ ⟨2012, 12, 31⟩) && decide (cobranca ≤ ⟨2013, 1, 18⟩)

/-- An authorization that survives n.º 4 was paid within the n.º 1 limit: n.º 4 is the sanction of n.º 1. -/
theorem caducidade11_coincide (d : Date) :
    autorizacaoCaducada11 (some d) = false ↔ encargoPermitido11 d = true := by
  simp [autorizacaoCaducada11, encargoPermitido11, Date.instLT, Date.instLE]

/-! ## Article 14: payment periods -/

/-- Source: DL 32/2012 [decreto] art. 14 n.os 2-3 (vigor 1900-01-01). Services, bodies and public companies with an
average payment period above 90 days must publish their overdue debts (and DGO lists such services). -/
def obrigadoDivulgar14 (pmp : Nat) : Bool := decide (90 < pmp)

/-- Source: DL 32/2012 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Debts on the published list: certain, liquid and
due for more than 60 days. -/
def dividaListada14 (certaLiquidaExigivel : Bool) (diasDesdeVencimento : Nat) : Bool :=
  certaLiquidaExigivel && decide (60 < diasDesdeVencimento)

/-- Source: DL 32/2012 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The list for quarter `q` is updated by the end of
the month after the quarter. -/
def prazoLista14 (y q : Nat) : Date := fimMesSeguinte y (mesFimTrimestre q)

/-- Source: DL 32/2012 [decreto] art. 82 5) (vigor 1900-01-01). «Pagamentos em atraso»: accounts payable more than
90 days after the due date. -/
def pagamentoEmAtraso82 (contaAPagar : Bool) (dias : Nat) : Bool := contaAPagar && decide (90 < dias)

/-- The art. 14 list reaches debts that are not yet «pagamentos em atraso» (61-90 days). -/
theorem lista14_inclui_nao_atrasados :
    dividaListada14 true 75 = true ∧ pagamentoEmAtraso82 true 75 = false := by decide

theorem pmp90_sem_obrigacao : obrigadoDivulgar14 90 = false ∧ obrigadoDivulgar14 91 = true := by decide

/-- Source: DL 32/2012 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Purchase contracts must state payment dates or
periods and the legal consequences of late payment. -/
def contratoConforme14 (prazosPagamento consequenciasAtraso : Bool) : Bool := prazosPagamento && consequenciasAtraso

/-! ## Article 15: petty-cash funds -/

/-- Source: DL 32/2012 [decreto] art. 15 n.os 1-2 (vigor 1900-01-01). A fundo de maneio above 1/12 of the budget net
of cativos needs authorization of the finance and sector ministers. -/
def fundoManeioAdmissivel (valor dotacaoLiquidaCativos : Cents) (autorizacaoMinistros : Bool) : Bool :=
  decide (valor * 12 ≤ dotacaoLiquidaCativos) || autorizacaoMinistros

/-- Source: DL 32/2012 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Liquidation deadline: 9 January of the next year,
31 January for funds supporting the Armed Forces abroad. -/
def liquidacaoFundo15 (ano : Nat) (forcasArmadasExterior : Bool) : Date :=
  if forcasArmadasExterior then ⟨ano + 1, 1, 31⟩ else ⟨ano + 1, 1, 9⟩

/-! ## Article 17: «Tesouro Português» card -/

/-- Source: DL 32/2012 [decreto] art. 17 n.os 1-2 (vigor 1900-01-01). Entities under treasury unity must use the
card for every electronic or credit-card payment, and whenever it yields more favourable conditions. -/
def usoCartaoObrigatorio (unidadeTesouraria eletronicoOuCartao condicoesMaisFavoraveis : Bool) : Bool :=
  unidadeTesouraria && (eletronicoOuCartao || condicoesMaisFavoraveis)

/-- Source: DL 32/2012 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Possible holders: senior managers (or
equivalent), and managers or staff with own or delegated purchasing competence. -/
def titularElegivel17 (direcaoSuperior competenciaAquisicoes : Bool) : Bool :=
  direcaoSuperior || competenciaAquisicoes

/-- Source: DL 32/2012 [decreto] art. 17 n.º 4 (vigor 1900-01-01). IGCP provides the card within one month of the
request (same day of the next month; end of that month when the day does not exist). -/
def prazoCartao17 (pedido : Date) : Date :=
  let p := mesSeguinte pedido.y pedido.m
  ⟨p.1, p.2, min pedido.d (Date.daysInMonth p.1 p.2)⟩

/-! ## Article 23: health-scheme discounts -/

/-- Absence causes of art. 23 n.º 1. -/
inductive Ausencia23
  | protecaoSocialLei4_2007_art52   -- a): paid on the employer's initiative on return, or by the worker during it
  | protecaoSocialLei4_2009_art13   -- b): deducted from pay or from the allowance during the absence
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 32/2012 [decreto] art. 23 n.os 1 e 3 (vigor 1900-01-01). ADSE (and other public health-scheme)
discounts are due even without work, for the absences of a) and b). -/
def descontoDevido23 : Ausencia23 → Bool
  | .outra => false
  | _ => true

/-- Source: DL 32/2012 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Under a), arrears are paid in monthly instalments
of at most 1 % of base pay. -/
def prestacaoAdmissivel23 (prestacao remuneracaoBase : Cents) : Bool :=
  decide (prestacao * 100000 ≤ scaled remuneracaoBase 1000)

/-- Minimum number of monthly instalments for an arrear `divida` (ceiling of debt over 1 % of base pay). -/
def minPrestacoes23 (divida remuneracaoBase : Cents) : Int :=
  if remuneracaoBase ≤ 0 then 0 else (divida * 100 + remuneracaoBase - 1) / remuneracaoBase

theorem minPrestacoes23_exemplo : minPrestacoes23 30000 100000 = 30 := by decide

/-! ## Article 26: IGCP review of financing -/

/-- Source: DL 32/2012 [decreto] art. 26 n.os 1-2 (vigor 1900-01-01). Financing operations of autonomous services
and funds need prior IGCP review when above 500 000 €, or when the year's accumulated borrowing (this operation
included) exceeds 1 250 000 €. -/
def apreciacaoIGCP (montante acumuladoAnteriorAno : Cents) : Bool :=
  decide (50000000 < montante) || decide (125000000 < acumuladoAnteriorAno + montante)

/-- A small operation still needs review once the yearly accumulation is exceeded. -/
theorem igcp_operacao_pequena : apreciacaoIGCP 1000000 124500000 = true ∧ apreciacaoIGCP 1000000 0 = false := by
  decide

/-! ## Article 27: repayments -/

/-- Source: DL 32/2012 [decreto] art. 27 n.º 2 (vigor 1900-01-01). In 2012 IFAP may waive recovery of amounts
≤ 100 € per farmer, aid request or operation. -/
def ifapPodeNaoRecuperar (montante : Cents) : Bool := decide (montante ≤ 10000)

/-- Source: DL 32/2012 [decreto] art. 27 n.º 2 (vigor 1900-01-01). In 2012 IFAP may grant no aid when the amount
is ≤ 10 €. -/
def ifapPodeNaoConceder (montante : Cents) : Bool := decide (montante ≤ 1000)

/-- Source: DL 32/2012 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Minimum reposição for 2012 (DL 155/92 art. 37):
25 €, computed in current account and by accumulation. -/
def reposicaoExigivel27 (acumulado : Cents) : Bool := decide (2500 ≤ acumulado)

/-- Source: DL 32/2012 [decreto] art. 27 n.º 4 (vigor 1900-01-01). In 2012 IPTM (or successors) may waive recovery
of ≤ 25 € per client and refunds of differences ≤ 10 €. -/
def iptmPodeNaoRecuperar (montante : Cents) : Bool := decide (montante ≤ 2500)

/-- Source: DL 32/2012 [decreto] art. 27 n.º 4 (vigor 1900-01-01). IPTM refund waiver threshold. -/
def iptmPodeNaoDevolver (diferencial : Cents) : Bool := decide (diferencial ≤ 1000)

/-- At exactly 25 € the general minimum requires repayment while IPTM may waive it (different regimes). -/
theorem reposicao25_fronteira : reposicaoExigivel27 2500 = true ∧ iptmPodeNaoRecuperar 2500 = true := by decide

/-! ## Articles 29-30: guarantees and loans -/

/-- Source: DL 32/2012 [decreto] art. 29 b) (vigor 1900-01-01). Quarterly report to DGTF on guaranteed operations by
day 10 of the month after the quarter (a): prior information on cabimento). -/
def prazoGarantias29 (y q : Nat) : Date := diaMesSeguinte y (mesFimTrimestre q) 10

/-- Source: DL 32/2012 [decreto] art. 30 n.º 1 b) (vigor 1900-01-01). Monthly registration with DGO of loans and
active operations by day 10 of the next month (a): prior information on cabimento). -/
def prazoEmprestimos30 (y m : Nat) : Date := diaMesSeguinte y m 10

/-- Source: DL 32/2012 [decreto] art. 30 n.os 4-5 (vigor 1900-01-01). IFDR reports disbursements and repayments and
transfers repaid amounts to DGTF by the end of the month after each quarter. -/
def prazoIFDR30 (y q : Nat) : Date := fimMesSeguinte y (mesFimTrimestre q)

/-! ## Article 32: vehicles and immovables -/

inductive OperacaoVeiculo32
  | aquisicao | permuta | aluguer (dias : Nat) | locacaoOperacional
  deriving DecidableEq, Repr

/-- Exceptions of art. 32 n.º 1. -/
inductive Excecao32
  | seguranca (exclusivamenteAutoridade : Bool)   -- a) (PJ, DGSP, DGRS fleets only if exclusively for authority)
  | defesaLPM                                    -- b)
  | protecaoCivilANPC                            -- c)
  | florestasConservacao                         -- d)
  | emergenciaMedica                             -- e)
  deriving DecidableEq, Repr

/-- Source: DL 32/2012 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Vehicle operations of State services needing prior
finance authorization: acquisition, exchange, rental for more than 60 days and operational lease, outside a)-e). -/
def autorizacaoVeiculo32 (op : OperacaoVeiculo32) (e : Option Excecao32) : Bool :=
  let abrangida := match op with
    | .aluguer dias => decide (60 < dias)
    | _ => true
  let excecionado := match e with
    | some (.seguranca excl) => excl
    | some _ => true
    | none => false
  abrangida && !excecionado

theorem aluguer60_sem_autorizacao :
    autorizacaoVeiculo32 (.aluguer 60) none = false ∧ autorizacaoVeiculo32 (.aluguer 61) none = true := by decide

/-- Source: DL 32/2012 [decreto] art. 32 n.os 2-3 (vigor 1900-01-01). Onerous acquisition or exchange of immovables,
or onerous creation of other real rights for State services, needs finance authorization, except when resulting
from pending court proceedings and to defend State credits. -/
def autorizacaoImovel32 (onerosaOuPermuta processoJudicialDefesaCreditos : Bool) : Bool :=
  onerosaOuPermuta && !processoJudicialDefesaCreditos

/-- Source: DL 32/2012 [decreto] art. 32 n.os 4, 7 e 8 (vigor 1900-01-01). In 2012, vehicles at end of life to be
scrapped for new PVE vehicles bought for fleet renewal: three per vehicle (vehicles of the whole ministry may count),
unless dispensed by finance despacho. -/
def abatesExigidos32 (novosAdquiridos : Nat) (renovacaoFrota despachoExcecional : Bool) : Nat :=
  if renovacaoFrota && !despachoExcecional then 3 * novosAdquiridos else 0

/-- Source: DL 32/2012 [decreto] art. 32 n.º 5 (vigor 1900-01-01). A vehicle may be replaced by a used one if it is
over 10 years old with high maintenance costs or inoperative and repair is not worthwhile; the used vehicle must be
3 to 4 years old, under 60 000 km, in good condition. -/
def substituicaoPorUsado32 (idadeAntigo : Nat) (custosElevadosOuInoperacional reparacaoNaoVantajosa : Bool)
    (idadeUsado km : Nat) (bomEstado : Bool) : Bool :=
  decide (10 < idadeAntigo) && custosElevadosOuInoperacional && reparacaoNaoVantajosa &&
    decide (3 ≤ idadeUsado ∧ idadeUsado ≤ 4) && decide (km < 60000) && bomEstado

/-- Source: DL 32/2012 [decreto] art. 32 n.os 6 e 8 (vigor 1900-01-01). Onerous acquisition of electric vehicles is
subject to DL 170/2008 art. 9 n.º 2 (its compliance is an input), unless dispensed by finance despacho. -/
def eletricoConforme32 (cumpreArt9n2 despachoExcecional : Bool) : Bool := cumpreArt9n2 || despachoExcecional

/-! ## Article 37: special procurement procedures -/

/-- Source: DL 32/2012 [decreto] art. 37 n.os 1-2 (vigor 1900-01-01). In 2012, negotiation or direct award with at
least three consulted is allowed up to EU thresholds for goods, services and works continuing or implementing
consolidation measures, with prior authorization (finance, or social security for its perimeter). -/
def procedimento37Admissivel (ano : Nat) (valor limiarEuropeu : Cents) (consultadas : Nat)
    (medidaConsolidacao autorizacaoPrevia : Bool) : Bool :=
  ano == 2012 && decide (valor ≤ limiarEuropeu) && decide (3 ≤ consultadas) && medidaConsolidacao &&
    autorizacaoPrevia

/-- Source: DL 32/2012 [decreto] art. 37 n.º 3 (vigor 1900-01-01). Urgent public tender for works: co-financed by EU
funds, value below CCP art. 19 b), lowest-price award. -/
def concursoUrgente37 (cofinanciado : Bool) (valor limiteCCP19b : Cents) (maisBaixoPreco : Bool) : Bool :=
  cofinanciado && decide (valor < limiteCCP19b) && maisBaixoPreco

/-- Source: DL 32/2012 [decreto] art. 37 n.os 4-5 (vigor 1900-01-01). In such a tender a caution is required
(CCP arts. 88-91) and proposals have at least 15 days. -/
def concursoUrgente37Conforme (caucao : Bool) (prazoPropostas : Nat) : Bool := caucao && decide (15 ≤ prazoPropostas)

/-- Source: DL 32/2012 [decreto] art. 37 n.º 6 (vigor 1900-01-01). n.º 1 expenses under CCP art. 128 n.º 1 are
exempt from the DL 37/2007 art. 5 n.º 4 authorization once the n.º 3 authorization was obtained (text as published). -/
def isencao37n6 (despesaN1 art128n1 autorizacaoN3 : Bool) : Bool := despesaN1 && art128n1 && autorizacaoN3

/-- Source: DL 32/2012 [decreto] art. 37 n.º 7 (vigor 1900-01-01). Camões needs no prior finance parecer (OE art. 26
n.º 4) for language and culture course contracts financed by own revenue. -/
def parecerDispensado37 (camoes cursosLingua receitasProprias : Bool) : Bool :=
  camoes && cursosLingua && receitasProprias

/-! ## Article 44: school pay -/

/-- Source: DL 32/2012 [decreto] art. 44 n.º 3 (vigor 1900-01-01). Pay of staff in internal mobility paid by the
origin service, or displaced to a public basic/secondary school, is processed by the host service when the origin
is also such a school. -/
def processadoPeloServicoDestino (mobilidadeSuportadaOrigem deslocadoEscola origemEscolaPublica : Bool) : Bool :=
  (mobilidadeSuportadaOrigem || deslocadoEscola) && origemEscolaPublica

/-- Source: DL 32/2012 [decreto] art. 44 n.os 7-8 (vigor 1900-01-01). Part-time fixed-term cleaning contracts
(schools authorized by DGAE, or municipalities under execution agreements) within the chapter 06 amounts. -/
def contratoLimpeza44 (autorizado : Bool) (encargoTotal montanteInscrito : Cents) : Bool :=
  autorizado && decide (encargoTotal ≤ montanteInscrito)

/-! ## Article 51: social-security information -/

inductive Info51
  | execucaoInstituicoes       -- n.º 1: institutions to IGFSS, day 7
  | execucaoMensal             -- n.º 2 a): day 18
  | execucaoTrimestral         -- n.º 2 b): end of month after quarter
  | previsaoAnual              -- n.º 2 c): end of month after quarter
  | dividaAtivosSemestral      -- n.º 2 e): 31 Jan and 31 Jul
  | dividaAtivosTrimestral     -- n.º 2 f): end of month after quarter
  deriving DecidableEq, Repr

/-- Source: DL 32/2012 [decreto] art. 51 (vigor 1900-01-01). Deadline of each item for reference month `(y, m)`
(quarterly items: `m` is the last month of the quarter; e): the next of 31 Jan / 31 Jul, read as half-yearly). -/
def prazo51 (i : Info51) (y m : Nat) : Date :=
  match i with
  | .execucaoInstituicoes => diaMesSeguinte y m 7
  | .execucaoMensal => diaMesSeguinte y m 18
  | .execucaoTrimestral | .previsaoAnual | .dividaAtivosTrimestral => fimMesSeguinte y m
  | .dividaAtivosSemestral => if m ≤ 6 then ⟨y, 7, 31⟩ else ⟨y + 1, 1, 31⟩

/-- Source: DL 32/2012 [decreto] art. 70 b) (vigor 1900-01-01). IGFSS monthly execution by economic classification,
day 18 of the next month. -/
def prazo70b (y m : Nat) : Date := diaMesSeguinte y m 18

theorem igfss_51_70_mesmo_prazo (y m : Nat) : prazo51 .execucaoMensal y m = prazo70b y m := rfl

/-- IGFSS has 11 days after the institutions' deadline to record the monthly execution. -/
theorem igfss_folga51 (y m : Nat) :
    (prazo51 .execucaoMensal y m).d = (prazo51 .execucaoInstituicoes y m).d + 11 := rfl

/-! ## Article 54: IGFSS and the banking system -/

/-- Source: DL 32/2012 [decreto] art. 54 n.os 2-3 (vigor 1900-01-01). Short-term credit lines for ESF-cofinanced
training up to 260 000 000 €, repaid by the end of the budget year. -/
def linhaCredito54 (montante : Cents) (amortizacao : Date) (ano : Nat) : Bool :=
  decide (montante ≤ 26000000000) && decide (amortizacao ≤ ⟨ano, 12, 31⟩)

/-- Source: DL 32/2012 [decreto] art. 54 n.º 5 (vigor 1900-01-01). In 2012 IGFSS may, by despacho of the social
security minister, guarantee IPSS cooperation liabilities when it reinforces their solidarity role, up to
100 000 000 €. -/
def garantiaIPSS54 (ano : Nat) (despacho reforcaSolidariedade : Bool) (totalGarantido : Cents) : Bool :=
  ano == 2012 && despacho && reforcaSolidariedade && decide (totalGarantido ≤ 10000000000)

/-- Source: DL 32/2012 [decreto] art. 54 n.º 4 (vigor 1900-01-01). For active operations IGFSS must prefer IGCP
under identical conditions. -/
def deveRecorrerIGCP54 (identidadeCondicoes : Bool) : Bool := identidadeCondicoes

/-! ## Article 55: medical services -/

/-- Source: DL 32/2012 [decreto] art. 55 n.os 1-2 e 5 (vigor 1900-01-01). In 2012 social-security institutions (and
ADSE for medical boards and home checks) may directly award medical services up to EU thresholds; other technicians
of special-education teams only with prior authorization. -/
def ajusteDireto55 (ano : Nat) (valor limiarEuropeu : Cents) (servicoMedico outroTecnicoAutorizado : Bool) : Bool :=
  ano == 2012 && decide (valor ≤ limiarEuropeu) && (servicoMedico || outroTecnicoAutorizado)

/-- Source: DL 32/2012 [decreto] art. 55 n.º 3 (vigor 1900-01-01). Extra medical acts by experts already contracted
are deemed legally awarded when the contract value is below 12 500 €. -/
def atosAdicionaisAdjudicados55 (valorContrato : Cents) : Bool := decide (valorContrato < 1250000)

/-! ## Article 58: municipal debt -/

/-- Source: DL 32/2012 [decreto] art. 58 n.º 1 (vigor 1900-01-01). Municipal information (SIIAL) counts for the DGAL
calculation if supplied by 10 May 2012. -/
def informacaoMunicipio58 (d : Date) : Bool := decide (d ≤ ⟨2012, 5, 10⟩)

/-- Source: DL 32/2012 [decreto] art. 58 n.º 2 (vigor 1900-01-01). DGAL communicates the amounts by 15 June 2012. -/
def comunicacaoDGAL58 : Date := ⟨2012, 6, 15⟩

/-! ## Article 60: municipal IRS participation -/

/-- Source: Lei 2/2007 [decreto] art. 20 n.º 1 (vigor 2014-01-01). Municipalities' variable IRS participation is
"até 5%" (milli-percent). -/
def taxaMaximaIRS : Rate := 5000

/-- Source: Lei 2/2007 [decreto] art. 20 n.os 2-3 (vigor 2014-01-01). A deliberation counts only if communicated
electronically by 31 December of the year before the income year; otherwise it is absent. -/
def deliberacaoValida (anoRendimentos : Nat) (comunicadaEm : Option Date) : Bool :=
  match comunicadaEm with
  | some d => decide (d ≤ ⟨anoRendimentos - 1, 12, 31⟩)
  | none => false

/-- Source: DL 32/2012 [decreto] art. 60 (vigor 1900-01-01). Without (valid) deliberation or communication the
municipality gets 5 % of IRS; otherwise the deliberated rate (capped by Lei 2/2007 art. 20 n.º 1). -/
def participacaoIRS (anoRendimentos : Nat) (taxaDeliberada : Rate) (comunicadaEm : Option Date) : Rate :=
  if deliberacaoValida anoRendimentos comunicadaEm then min taxaDeliberada taxaMaximaIRS else 5000

/-- Silence yields the maximum: no municipality gets more by deliberating. -/
theorem silencio_maximo (a : Nat) (t : Rate) (c : Option Date) :
    participacaoIRS a t c ≤ participacaoIRS a t none := by
  unfold participacaoIRS taxaMaximaIRS
  have hn : deliberacaoValida a none = false := rfl
  rw [hn]; simp only [Bool.false_eq_true, if_false]
  split
  · exact Int.min_le_right _ _
  · exact Int.le_refl _

/-! ## Article 64: available funds and arrears -/

/-- Source: DL 32/2012 [decreto] art. 64 n.º 1 (vigor 1900-01-01). Monthly record of available funds, commitments,
accounts payable and arrears by day 15 of the next month. -/
def prazo64 (y m : Nat) : Date := diaMesSeguinte y m 15

/-- Source: DL 32/2012 [decreto] art. 64 n.º 2 (vigor 1900-01-01). Integrated services must record invoice issue and
due dates. -/
def registoFaturaCompleto64 (dataEmissao dataVencimento : Option Date) : Bool :=
  dataEmissao.isSome && dataVencimento.isSome

/-! ## Article 65: autonomous services and funds -/

inductive Info65
  | contasExecucao              -- n.º 2 a): day 10, monthly
  | alteracoesOrcamentais       -- n.º 2 b): day 10, monthly
  | operacoesFinanciamento      -- n.º 3: day 10 after quarter
  | relatorioPrevisaoDivida     -- n.º 4 a)-c): day 30 after quarter
  | balanceteMensal             -- n.º 7: end of next month
  | estimativaBalanco           -- n.º 8: 28 February of the next year
  | contas2011                  -- n.º 5: 15 May 2012 (not for reclassified entities)
  deriving DecidableEq, Repr

/-- Source: DL 32/2012 [decreto] art. 65 n.os 2-5, 7-8 (vigor 1900-01-01). Deadline for reference month `(y, m)`
(quarter end for quarterly items; reference year `y` for n.º 8). -/
def prazo65 (i : Info65) (y m : Nat) : Date :=
  match i with
  | .contasExecucao | .alteracoesOrcamentais | .operacoesFinanciamento => diaMesSeguinte y m 10
  | .relatorioPrevisaoDivida => diaMesSeguinte y m 30
  | .balanceteMensal => fimMesSeguinte y m
  | .estimativaBalanco => ⟨y + 1, 2, 28⟩
  | .contas2011 => ⟨2012, 5, 15⟩

/-- Source: DL 32/2012 [decreto] art. 65 n.º 5 (vigor 1900-01-01). Reclassified public entities are excluded from
the 2011 accounts duty. -/
def deveContas2011 (reclassificada : Bool) : Bool := !reclassificada

/-! ## Article 66: Ministry of Health -/

/-- Source: DL 32/2012 [decreto] art. 66 n.º 1 (vigor 1900-01-01). SNS monthly accounts reach ACSS by day 20 of the
next month. -/
def prazo66 (y m : Nat) : Date := diaMesSeguinte y m 20

/-- Source: DL 32/2012 [decreto] art. 66 n.º 3 (vigor 1900-01-01). Total or partial failure retains 15 % of the
ACSS monthly transfer of the month after the one in which the information was due (10⁻⁵ cent). -/
def retencao66 (transferencia : Cents) (incumprimento : Bool) : Int :=
  if incumprimento then scaled transferencia 15000 else 0

/-- Source: DL 32/2012 [decreto] art. 66 n.º 4 (vigor 1900-01-01). Latest month (absolute index) for restitution:
the month the information is sent, and no later than the month after the retention when sent by then. -/
def limiteReposicao66 (mesRetencao mesEnvio : Nat) : Nat := max mesEnvio (mesRetencao + 1)

/-- Source: DL 32/2012 [decreto] art. 71 n.os 1-2 (vigor 1900-01-01). General chapter VI sanction: 15 % retention
of the allocation or OE transfer, sparing amounts for certain permanent pay (10⁻⁵ cent). -/
def retencao71 (transferencia remuneracoesCertas : Cents) (incumprimento : Bool) : Int :=
  if incumprimento then scaled (transferencia - remuneracoesCertas) 15000 else 0

/-- Read cumulatively, an SNS entity missing the art. 66 information loses 30 % of a transfer with no pay component;
lex specialis (art. 66 alone) gives 15 %. -/
theorem retencao_66_71_cumulativa (t : Cents) :
    retencao66 t true + retencao71 t 0 true = scaled t 30000 := by
  simp [retencao66, retencao71, scaled]; unfold Cents; omega

/-- Art. 66 does not spare permanent pay: when the whole transfer is pay, art. 71 retains nothing but art. 66 15 %. -/
theorem retencao66_sem_excecao_remuneracoes (t : Cents) (h : 0 < t) :
    retencao71 t t true = 0 ∧ 0 < retencao66 t true := by
  simp [retencao66, retencao71, scaled]; unfold Cents at *; omega

/-! ## Article 68: Autonomous Regions -/

inductive Info68
  | art64              -- a): via art. 64, day 15
  | execucaoMensal     -- b): day 15
  | reclassificadas    -- d): end of month after quarter
  | endividamento      -- e): end of next month
  | oeArt45n5          -- f): end of month after quarter
  deriving DecidableEq, Repr

/-- Source: DL 32/2012 [decreto] art. 68 n.º 1 (vigor 1900-01-01). Deadline of each item for reference month (quarter
end for d) and f)). -/
def prazo68 (i : Info68) (y m : Nat) : Date :=
  match i with
  | .art64 => prazo64 y m
  | .execucaoMensal => diaMesSeguinte y m 15
  | .reclassificadas | .endividamento | .oeArt45n5 => fimMesSeguinte y m

/-! ## Article 69: local authorities -/

inductive Info69
  | art64                 -- n.º 1 a): day 15
  | execucaoBalancete     -- n.º 1 b): day 15
  | ativosPassivos        -- n.º 1 c): day 30 after quarter
  | setorEmpresarial      -- n.º 2: day 30 after quarter
  | contasParticipadas    -- n.º 2: 2011 accounts by 31 May 2012
  | compromissosAtrasos   -- n.º 4: day 20, monthly
  deriving DecidableEq, Repr

/-- Source: DL 32/2012 [decreto] art. 69 n.os 1, 2 e 4 (vigor 1900-01-01). Deadline of each item for reference month
(quarter end for quarterly items). -/
def prazo69 (i : Info69) (y m : Nat) : Date :=
  match i with
  | .art64 => prazo64 y m
  | .execucaoBalancete => diaMesSeguinte y m 15
  | .ativosPassivos | .setorEmpresarial => diaMesSeguinte y m 30
  | .contasParticipadas => ⟨2012, 5, 31⟩
  | .compromissosAtrasos => diaMesSeguinte y m 20

/-- Local entities report commitments and arrears twice: by day 15 under art. 64 and by day 20 under n.º 4
(different purposes: art. 4 control vs OE art. 65). -/
theorem local_dois_prazos_compromissos (y m : Nat) :
    (prazo69 .art64 y m).d + 5 = (prazo69 .compromissosAtrasos y m).d := rfl

end Law.Acts.DL_32_2012.P013
