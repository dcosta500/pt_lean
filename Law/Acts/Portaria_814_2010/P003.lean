import Law.Common

/-!
# Portaria n.º 814/2010 (PRODER regulations), articles 26 to 30 and 32 to 36: batch 003

Each of these articles amends one PRODER application regulation: art. 26 (regulation of actions 3.1.1, 3.1.2, 3.1.3,
Portaria 520/2009), 27 (adds article 21.º-A to that regulation), 28 (actions 3.2.1 and 3.2.2, Portaria 521/2009),
29 (measure 4.1, "Cooperação para a Inovação"), 30 (action 4.2.2), 32 (action 4.3.2), 33 (action 1.6.4),
34 (action 1.5.2), 35 (action 1.6.5), 36 (subaction 2.2.3.1). "Article n of the regulation" below always means the
regulation amended, never this Portaria.

## Formalized (all of ctx `corpo`)
All ten articles. Recurring wording is encoded once; the `Source:` line lists every article that carries the rule:
pre-application expenses (`despesaAnteriorElegivel`), opening periods announced 10 days ahead (`aberturaValida`,
`aberturaValidaExata`), notices (`avisoGestor`, `avisoGAL`), publication of changed selection criteria
(`alteracaoCriteriosDivulgada`), accounting system (`contabilidadeConforme`), re-admission (`readmissaoValida`),
deadlines (`prazoParecerValido`, `prazoDecisaoValido`, `relatorioAnaliseValido`, `comprovativosNoPrazo`).
Article-specific: financial autonomy and its exemptions (arts. 26, 28), CAE eligibility of annex I (art. 26),
duty to keep the activity (art. 26), VTE/VE weights (arts. 26, 28), order of communications (arts. 26, 28), annex III
and II expense lists with the 10 % caps (arts. 26, 28), transitional eligibility of expenses (arts. 26, 28),
visits and report of payment analysis (art. 27), partnership (art. 29), ranking (arts. 28, 32), maximum support of
75 % (art. 34).

## Modelling choices and readings
* Money is `Cents`; `Rate` is milli-percent (15 % is `15000`). Ratios are cross-multiplied, never rounded.
* "dias úteis" are a count of working days supplied by the caller (the text has no business calendar); "dias seguidos"
  are calendar days. Months are calendar months; a day missing in the target month moves back to the last day.
* "após a data de encerramento" and "após 1 de Janeiro de 2007" are strict; "até 31 de Dezembro de 2009" and "até à
  data" are inclusive; "anterior à da apresentação" is strict.
* The unchanged alíneas written "..." are not in the DB text. They are `Bool` inputs (`outros...`) or not encoded.
  In particular the general financial-autonomy rule of art. 7 n.º 1 g) of the regulation of 3.1.x is not in the text
  (its threshold is hidden behind "..."): it is the input `criterioAF`. For 3.2.x the 15 % is in the text.
* The financial autonomy indicator itself (AF) is an input in milli-percent: the DB gives no formula for it.
* Art. 10 n.º 2 says the annex lists expenses "designadamente": the lists are illustrative, so an expense of kind `outra`
  is eligible when it is necessary and indispensable; listed kinds must also meet their listed conditions.
* The 10 % caps of annex III (fencing/land preparation; surroundings) are read as one cap for each item, not
  together (`limite10pc_separados_somam_20`). The cap is relative to the total eligible investment, which is an input.
* Art. 11 alínea m) of 3.1.x: "durante o período de cinco anos a contar da data da celebração do contrato ou até ao
  momento do termo da operação" has two readings (the later or the earlier of the two dates); both are defined and
  they differ (`leituras_manter_atividade_diferem`). The later one is the default `fimObrigacaoManter`.
* Art. 12 of the regulation of 4.2.2 says "com a antecedência de 10 dias seguidos" whereas the others say "uma
  antecedência não inferior a 10 dias seguidos": `aberturaValidaExata` is the literal reading (exactly 10);
  `aberturaValida` is the common one (at least 10). They differ (`abertura_leituras_diferem`).
* Art. 27 of the regulation of 3.2.x: n.º 1 (cumulative conditions) and n.º 2 (social responses of 3.2.2) are read as
  alternative routes to eligibility.
* Art. 7 n.º 1 f) and h) of the regulation of 3.2.x: a private non-profit association that is not an IPSS is subject to
  both (AF of at least 15 % and positive net worth); IPSS and local authorities are exempt from f) only.
* Art. 7 n.º 3 of the regulation of 3.1.x exempts also natural persons from the AF rule; the 3.2.x version exempts only
  candidates without prior activity (`afDispensada`, `singular_dispensa_so_na_26`).
* Art. 8 n.º 2 and n.º 4 of the regulation of 3.1.x have identical wording in the DB text; encoded once.
* Annex III of the regulation of 3.1.x lists "Viaturas" as eligible (when essential) and, for 3.1.1 and 3.1.2, "Meios de
  transporte externo" as not eligible except internal transport; the caller classifies an expense as one kind, and the
  specific exclusion prevails over the common list.
* Art. 14 n.º 5 of 4.3.2 gives 15 working days "a contar da data de recepção do parecer estabelecida no n.º 3"; n.º 3 is
  "..." in the text, so the opinion's receipt date is the input.

## Findings
None. The two-readings points above are observations, not findings.

## Left out
Annexes "(ver documento original)" (annex II and IV of 3.1.x, annex II of 4.1, annex I of 3.2.x) and the unchanged
alíneas ("..." or "[...]"): the tables and the full lists are missing from the DB. Definitions of art. 4 (LEADER
approach, "Refuncionalização") are descriptive. The selection factor N (number of potential recipients) of arts. 29, 30
and 32 is only encoded where the text adds a rule (substantiation, art. 32). Editorial lines ("Anterior n.º 2",
"(Revogada.)") encode nothing.
-/

namespace Law.Acts.Portaria_814_2010.P003

open Law

/-! ## Common building blocks -/

/-- Calendar-month addition; a day missing in the target month moves back to its last day. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- The later of two dates. -/
def dataMax (a b : Date) : Date := if a ≤ b then b else a

/-- The earlier of two dates. -/
def dataMin (a b : Date) : Date := if a ≤ b then a else b

/-! ### Pre-application expenses -/

/-- An expense incurred before the support application. -/
structure DespesaAnterior where
  /-- date the expense was incurred -/
  data : Date
  /-- closing date of the last tender or last application period the application belongs to -/
  encerramentoUltimo : Date
  /-- the operation was already concluded before the application was approved -/
  concluidaAntesAprovacao : Bool
  /-- date from which the notice (aviso) extends the eligibility period, if it does -/
  alargadaDesde : Option Date
  /-- the extension stays within the programme's temporal eligibility limits -/
  dentroLimitesPrograma : Bool

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 2, 4, 5; art. 28 n.º 4, 5; art. 29 n.º 4, 5; art. 30 n.º 2, 3; art. 32
n.º 3, 4; art. 33 n.º 3, 4; art. 35 n.º 5, 6; art. 36 n.º 4, 5 (vigor 1900-01-01). An expense before the application is
eligible if made after the closing date of the last tender or period and the operation is not concluded before
approval; exceptionally the notice may extend the period, within the programme's limits. -/
def despesaAnteriorElegivel (d : DespesaAnterior) : Bool :=
  !d.concluidaAntesAprovacao &&
    (decide (d.encerramentoUltimo < d.data) ||
      match d.alargadaDesde with
      | some e => d.dentroLimitesPrograma && decide (e ≤ d.data)
      | none => false)

/-! ### Opening periods and notices -/

/-- Source: Portaria 814/2010 [corpo] art. 29, 32, 33, 35, 36 (vigor 1900-01-01). Applications are submitted as tender,
defined period or continuous period, as the manager decides; the opening periods are announced by the managing
authority at least ("não inferior a") 10 consecutive days before the submission period starts. -/
def aberturaValida (divulgadaPelaAutoridadeGestao : Bool) (diasAntecedencia : Nat) : Bool :=
  divulgadaPelaAutoridadeGestao && decide (10 ≤ diasAntecedencia)

/-- Source: Portaria 814/2010 [corpo] art. 30 (vigor 1900-01-01). Literal reading of "com a antecedência de 10 dias
seguidos": the announcement is made exactly 10 consecutive days before the submission period starts. -/
def aberturaValidaExata (divulgadaPelaAutoridadeGestao : Bool) (diasAntecedencia : Nat) : Bool :=
  divulgadaPelaAutoridadeGestao && decide (diasAntecedencia = 10)

/-- A notice of opening of a tender or announcement of an application period. -/
structure Aviso where
  aprovadoPeloGestor : Bool
  ouvidaComissaoGestao : Bool
  /-- indicates the selection criteria, factors and formulas, by objectives and priority -/
  indicaCriteriosSelecao : Bool
  /-- indicates the other items required by the unchanged alíneas (not in the DB text) -/
  indicaOutrosElementos : Bool
  divulgadoEmProder : Bool
  orgaosComunicacaoSocial : Nat

/-- Source: Portaria 814/2010 [corpo] art. 29, 30, 32, 33, 35, 36 (vigor 1900-01-01). Article 13 of the regulation:
notices and announcements are approved by the manager after hearing the management committee, indicate the required
items (the selection criteria where the alínea in the text says so: `exigeCriterios`), are published on www.proder.pt
and in two media (read as at least two). -/
def avisoGestor (exigeCriterios : Bool) (a : Aviso) : Bool :=
  a.aprovadoPeloGestor && a.ouvidaComissaoGestao && (!exigeCriterios || a.indicaCriteriosSelecao) &&
    a.indicaOutrosElementos && a.divulgadoEmProder && decide (2 ≤ a.orgaosComunicacaoSocial)

/-- A notice of a tender under the local development strategies. -/
structure AvisoGAL where
  /-- approved by the PRODER manager -/
  aprovadoPeloGestorPRODER : Bool
  /-- on a proposal of the GAL -/
  propostaDoGAL : Bool
  indicaCriteriosSelecao : Bool
  indicaDataInicioElegibilidade : Bool
  indicaOutrosElementos : Bool

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 1 (art. 15 of the regulation), art. 28 n.º 1 (art. 15 of the
regulation) (vigor 1900-01-01). Tender notices are approved by the PRODER manager on a proposal of the GAL and indicate,
among other things, the selection criteria with their factors and formulas (g) and the date from which expenses are
eligible (j). -/
def avisoGAL (a : AvisoGAL) : Bool :=
  a.aprovadoPeloGestorPRODER && a.propostaDoGAL && a.indicaCriteriosSelecao && a.indicaDataInicioElegibilidade &&
    a.indicaOutrosElementos

/-- Source: Portaria 814/2010 [corpo] art. 29 n.º 3, art. 30 n.º 3, art. 32 n.º 3, art. 33 n.º 5, art. 35 n.º 3,
art. 36 n.º 3 (vigor 1900-01-01). A change of the selection criteria, approved under the legal procedure, is published
on the PRODER site. -/
def alteracaoCriteriosDivulgada (aprovadaProcedimentoLegal divulgadaEmProder : Bool) : Bool :=
  !aprovadaProcedimentoLegal || divulgadaEmProder

/-! ### Accounting -/

/-- The accounting regime the law requires of a beneficiary. -/
inductive Regime where
  | simplificada
  | organizada
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 1 g), art. 28 n.º 1 g), art. 29, 30, 32, 33, 34, 35, 36 (vigor
1900-01-01). The beneficiary has an organised or simplified accounting system, as legally required: it has one, and of
at least the required kind (organised satisfies a simplified requirement). -/
def contabilidadeConforme (exigido : Regime) (tem : Option Regime) : Bool :=
  match tem with
  | none => false
  | some r => match exigido, r with
    | .organizada, .simplificada => false
    | _, _ => true

/-! ### Re-admission -/

/-- A ranked support application. -/
structure Pedido where
  parecerFavoravel : Bool
  naoAprovadoPorInsuficienciaOrcamental : Bool
  /-- position in the ranking (1 is best) -/
  hierarquia : Nat
  /-- the manager decided to approve it later -/
  aprovadoPosteriormente : Bool

/-- Eligible for re-admission: favourable opinion, left out only for lack of budget. -/
def readmissivel (p : Pedido) : Bool := p.parecerFavoravel && p.naoAprovadoPorInsuficienciaOrcamental

/-- Source: Portaria 814/2010 [corpo] art. 26 (art. 17 of the regulation), art. 28 (art. 18), art. 29, 30, 32, 33, 35
(art. 15) (vigor 1900-01-01). Applications with a favourable opinion not approved for lack of budget may, by the
manager's decision and if budget is available, be approved later, following the ranking of the tender or period: an
approved one is re-admissible, there is budget, and no better-ranked re-admissible application is left out. -/
def readmissaoValida (orcamentoDisponivel : Bool) (ps : List Pedido) : Bool :=
  ps.all fun p =>
    !p.aprovadoPosteriormente ||
      ((orcamentoDisponivel && readmissivel p) &&
        ps.all fun q => !(readmissivel q) || q.aprovadoPosteriormente || decide (p.hierarquia ≤ q.hierarquia))

/-- Scores in ranking order are non-increasing (the ranking follows the score of the VGO). -/
def descendente : List Nat → Bool
  | [] => true
  | [_] => true
  | a :: b :: r => decide (b ≤ a) && descendente (b :: r)

/-! ### Deadlines -/

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 3 (art. 16 n.º 3 of the regulation), art. 28 (art. 16 n.º 3 and
art. 17 n.º 3) (vigor 1900-01-01). The opinion is issued within 90 working days of the end of the submission of
applications. -/
def prazoParecerValido (diasUteisDesdeTermo : Nat) : Bool := decide (diasUteisDesdeTermo ≤ 90)

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 4 and 16-A n.º 4 (arts. 16 n.º 4 and 16-A n.º 4 of the regulation),
art. 28 (arts. 16 n.º 4 and 17 n.º 4), art. 32 (art. 14 n.º 5) (vigor 1900-01-01). The decision is taken within 15
working days of receiving the opinion. -/
def prazoDecisaoValido (diasUteisDesdeParecer : Nat) : Bool := decide (diasUteisDesdeParecer ≤ 15)

/-- Source: Portaria 814/2010 [corpo] art. 27 n.º 2, art. 32 (art. 14 n.º 2 of the regulation) (vigor 1900-01-01).
Further elements or documents may be requested (art. 32: when justified); failure to deliver them, or no reply, is a
ground for not approving. -/
def faltaFundamentaNaoAprovacao (seJustifica solicitado entregue respondeu : Bool) : Bool :=
  seJustifica && solicitado && (!entregue || !respondeu)

/-- The report that analyses a payment request. -/
structure AnalisePagamento where
  /-- working days from the presentation of the request to the report -/
  diasUteis : Nat
  apurouDespesaElegivel : Bool
  apurouMontanteAPagar : Bool
  validouDespesaDoPedido : Bool

/-- Source: Portaria 814/2010 [corpo] art. 27 n.º 1 and 3 (art. 21-A), art. 32 (art. 19 n.º 1 of the regulation)
(vigor 1900-01-01). The technical secretariat analyses payment requests and issues the report within 30 working days
of presentation; for art. 27 the report fixes the eligible expense, the amount to pay and the validation of the
expense. -/
def relatorioAnaliseValido (a : AnalisePagamento) : Bool :=
  decide (a.diasUteis ≤ 30) && a.apurouDespesaElegivel && a.apurouMontanteAPagar && a.validouDespesaDoPedido

/-- Source: Portaria 814/2010 [corpo] art. 32 (art. 19 n.º 5 of the regulation) (vigor 1900-01-01). For payment, the
technical secretariat communicates the validation of the expense to IFAP, I. P. -/
def validacaoComunicadaIFAP (comunicou : Bool) : Bool := comunicou

/-- Source: Portaria 814/2010 [corpo] art. 32 (art. 18 n.º 2 of the regulation) (vigor 1900-01-01). The payment request
covers expenses actually incurred and paid; the proofs are delivered to the technical secretariat within 5 working
days of the presentation of the request. -/
def comprovativosNoPrazo (realizadas pagas : Bool) (diasUteisAteEntrega : Nat) : Bool :=
  realizadas && pagas && decide (diasUteisAteEntrega ≤ 5)

/-- A payment request. -/
structure PedidoPagamento where
  viaFormularioIFAP : Bool
  confirmadoEletronicamente : Bool
  dataEnvio : Date

/-- Source: Portaria 814/2010 [corpo] art. 33 (art. 18 n.º 1 of the regulation) (vigor 1900-01-01). A payment request is
made through the electronic form on the IFAP site and is subject to electronic confirmation; the date of sending is the
date of presentation. `none`: not validly presented. -/
def dataApresentacao (p : PedidoPagamento) : Option Date :=
  if p.viaFormularioIFAP && p.confirmadoEletronicamente then some p.dataEnvio else none

/-- Source: Portaria 814/2010 [corpo] art. 27 n.º 4 (art. 21-A) (vigor 1900-01-01). Visits to the operation site are made
at least once during the execution period, preferably when the last payment request is analysed. Valid when there is at
least one visit during execution. -/
def visitasValidas (visitasDuranteExecucao : Nat) : Bool := decide (1 ≤ visitasDuranteExecucao)

/-- Source: Portaria 814/2010 [corpo] art. 27 n.º 4 (art. 21-A) (vigor 1900-01-01). The preferred time for the visit:
it coincides with the analysis of the last payment request. -/
def visitaNoMomentoPreferido (visitaNaAnaliseDoUltimoPedido : Bool) : Bool := visitaNaAnaliseDoUltimoPedido

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 4 (art. 16 n.º 5 of the regulation), art. 28 (art. 16 n.º 5) (vigor
1900-01-01). The technical secretariat confirms the budget allocation of the approved applications, communicates to IFDR
for the control of de minimis aid, and afterwards communicates the decision to IFAP: the three dates are in that
order (the later steps not before the earlier). -/
def ordemComunicacoes (confirmacaoOrcamental comunicacaoIFDR comunicacaoIFAP : Date) : Bool :=
  decide (confirmacaoOrcamental ≤ comunicacaoIFDR) && decide (comunicacaoIFDR ≤ comunicacaoIFAP)

/-! ### Selection weights -/

/-- Source: Portaria 814/2010 [corpo] art. 26 (art. 13 n.º 1 a) and b) of the regulation), art. 28 (art. 13 n.º 1 a) and
b)) (vigor 1900-01-01). The technical-economic value (VTE) contributes at least 40 % to the overall value of the
operation (VGO); the strategic value (VE) contributes at most 45 %. Weights are in whole percent. -/
def ponderacaoValida (pesoVTE pesoVE : Nat) : Bool := decide (40 ≤ pesoVTE) && decide (pesoVE ≤ 45)

/-- Source: Portaria 814/2010 [corpo] art. 28 (art. 13 n.º 4 b) of the regulation) (vigor 1900-01-01). For applications
for social responses the weighting includes a component determined by the coverage rate of the social response. -/
def ponderacaoCobertura (pedidoRespostaSocial componenteTaxaCobertura : Bool) : Bool :=
  !pedidoRespostaSocial || componenteTaxaCobertura

/-- The VTE and VE weights, together with the remaining criterion c), must total 100 %: the remaining criterion
can weigh at most 60 %, and the VE cap leaves room for it (observation on art. 13 of the regulation). -/
theorem terceiro_criterio_no_maximo_60 (vte ve c : Nat) (h : ponderacaoValida vte ve = true) (hs : vte + ve + c = 100) :
    c ≤ 60 := by
  simp [ponderacaoValida] at h
  omega

/-! ## Art. 26: actions 3.1.1, 3.1.2 and 3.1.3 -/

/-! ### Financial autonomy (art. 7 of the regulation) -/

/-- The candidate's situation for the financial-autonomy rule. -/
structure PedidoAF where
  /-- no activity developed until the date of the application -/
  semAtividade : Bool
  /-- presents itself as a natural person -/
  pessoaSingular : Bool
  /-- own capital the candidate commits to bear -/
  compromissoCapitaisProprios : Cents
  /-- total cost (value) of the investment -/
  investimentoTotal : Cents
  /-- the increase of own capital the AF calculation rule requires -/
  aumentoCapitalNecessario : Cents
  /-- the beneficiary's share of the investment is financed only with own capital -/
  comparticipacaoSoCapitalProprio : Bool

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 3 (art. 7 n.º 3 of the regulation), art. 28 (art. 7 n.º 3) (vigor
1900-01-01). The AF rule does not apply to candidates that have developed no activity until the application (art. 26
also: that present themselves as natural persons), provided they commit to bear with own capital at least 15 % of the
total cost of the investment. `incluiSingulares` is `true` for art. 26 and `false` for art. 28. -/
def afDispensada (incluiSingulares : Bool) (p : PedidoAF) : Bool :=
  (p.semAtividade || (incluiSingulares && p.pessoaSingular)) &&
    decide (15 * p.investimentoTotal ≤ 100 * p.compromissoCapitaisProprios)

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 4 (art. 7 n.º 4 of the regulation), art. 28 (art. 7 n.º 4) (vigor
1900-01-01). If the AF calculation rule requires an increase of own capital above the total value of the investment,
the criterion is deemed met when the beneficiary's share is financed only with own capital. -/
def afCumpridaPorCapitalProprio (p : PedidoAF) : Bool :=
  decide (p.investimentoTotal < p.aumentoCapitalNecessario) && p.comparticipacaoSoCapitalProprio

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 1 g) and n.º 3, 4 (art. 7 of the regulation), art. 28 n.º 1 f) and
n.º 3, 4 (vigor 1900-01-01). The financial-autonomy eligibility criterion is met if the general rule is met
(`criterioAF`: for 3.2.x an AF of at least 15 % of the pre-project, for 3.1.x the rule hidden in the DB text), or the
candidate is exempt (`afDispensada`), or the n.º 4 rule applies. -/
def afCumprida (incluiSingulares : Bool) (criterioAF : Bool) (p : PedidoAF) : Bool :=
  criterioAF || afDispensada incluiSingulares p || afCumpridaPorCapitalProprio p

/-- Source: Portaria 814/2010 [corpo] art. 28 n.º 1 f) (art. 7 of the regulation) (vigor 1900-01-01). The pre-project
financial autonomy (milli-percent, based on the year before the application) is at least 15 %. -/
def criterioAF15 (afPreProjecto : Rate) : Bool := decide (15000 ≤ afPreProjecto)

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 1 h), art. 28 n.º 1 g) (art. 7 of the regulation) (vigor 1900-01-01).
Shareholder or partner loans (suprimentos) that contribute to the indicators must be integrated in own capital. -/
def suprimentosIntegrados (contribuemParaIndicadores integradosEmCapitaisProprios : Bool) : Bool :=
  !contribuemParaIndicadores || integradosEmCapitaisProprios

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 1 o) (art. 11 of the regulation), art. 28 n.º 1 m) (art. 11) (vigor
1900-01-01). At the date of the financing contract the beneficiary has integrated in own capital the suprimentos that
contribute to the pre-project financial autonomy. -/
def suprimentosIntegradosNoContrato (contribuem integradosAteContrato : Bool) : Bool :=
  !contribuem || integradosAteContrato

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 2 (art. 7 n.º 2 of the regulation), art. 28 (art. 7 n.º 2) (vigor
1900-01-01). The indicators may be proved with more recent information if it refers to a date before the application,
with balance sheets and income statements certified by a técnico oficial de contas. -/
def informacaoMaisRecenteAceite (dataReferencia dataPedido : Date) (balancosCertificadosPorTOC : Bool) : Bool :=
  decide (dataReferencia < dataPedido) && balancosCertificadosPorTOC

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 1 i) (art. 7 of the regulation) (vigor 1900-01-01). Microenterprises
must be certified by IAPMEI. -/
def certificacaoIAPMEI (microempresa certificada : Bool) : Bool := !microempresa || certificada

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 1 j) (art. 7 of the regulation), art. 28 n.º 1 i) (vigor 1900-01-01).
The candidate holds, under any legitimate title, the property that is the object of the application, when applicable. -/
def detemPatrimonio (aplicavel detentor : Bool) : Bool := !aplicavel || detentor

/-- Natural persons (art. 26 n.º 3 and art. 28 n.º 3) are exempt from
the AF rule only in art. 26: a natural person with prior activity committing 15 % of the investment is exempt under
art. 26 but not under art. 28. -/
theorem singular_dispensa_so_na_26 :
    ∃ p : PedidoAF, afDispensada true p = true ∧ afDispensada false p = false :=
  ⟨⟨false, true, 15, 100, 0, false⟩, by decide⟩

/-- The exemption is monotone in the commitment: committing more own capital never loses it. -/
theorem afDispensada_mono (inc : Bool) (p : PedidoAF) (c : Int) (h : p.compromissoCapitaisProprios ≤ c)
    (hd : afDispensada inc p = true) : afDispensada inc { p with compromissoCapitaisProprios := c } = true := by
  simp only [afDispensada, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hd ⊢
  obtain ⟨h1, h2⟩ := hd
  have h2' : (15 : Int) * (p.investimentoTotal : Int) ≤ 100 * (p.compromissoCapitaisProprios : Int) := h2
  have h' : (p.compromissoCapitaisProprios : Int) ≤ c := h
  have h100 : 100 * (p.compromissoCapitaisProprios : Int) ≤ 100 * c := Int.mul_le_mul_of_nonneg_left h' (by decide)
  have h3 : (15 : Int) * (p.investimentoTotal : Int) ≤ 100 * c := Int.le_trans h2' h100
  exact ⟨h1, h3⟩

/-! ### Eligibility of the beneficiary and operation (arts. 8 and 11 of the regulation) -/

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 1 b) (art. 8 n.º 1 b) of the regulation) (vigor 1900-01-01). The
operation falls under the CAE in annex I, or under the CAE defined by the recognised GAL in the approved local
strategies and published in each tender notice. -/
def enquadraCAE (naoAnexoI : Bool) (definidaPeloGAL publicadaNoAviso : Bool) : Bool :=
  naoAnexoI || (definidaPeloGAL && publicadaNoAviso)

/-- CAE division 01 (agriculture): only 01610 (support services to agriculture) is eligible. -/
def divisaoAgricolaOk (cae : String) : Bool := !cae.startsWith "01" || cae == "01610"

/-- Source: Portaria 814/2010 [corpo] art. 26 (annex I, action 3.1.1) (vigor 1900-01-01). CAE eligible under action 3.1.1:
accommodation (55202, 55204, class 553, class 559); leisure services 93293, 91042, 93294 when declared of tourist
interest; other CAE defined by the GAL in the tender notice, except CAE 031; within division 01 only 01610. -/
def caeElegivel311 (cae : String) (declaradaInteresseTurismo : Bool) (definidaPeloGAL : Bool) : Bool :=
  cae == "55202" || cae == "55204" || cae.startsWith "553" || cae.startsWith "559" ||
    ((cae == "93293" || cae == "91042" || cae == "93294") && declaradaInteresseTurismo) ||
    (definidaPeloGAL && !cae.startsWith "031" && divisaoAgricolaOk cae)

/-- Source: Portaria 814/2010 [corpo] art. 26 (annex I, action 3.1.2) (vigor 1900-01-01). Action 3.1.2: all economic
activities except fishing and its products (`atividadePescaOuProdutos`, and CAE 031) and tourism and leisure (CAE 55,
93293, 91042, 93294); within division 01 only 01610. -/
def caeElegivel312 (cae : String) (atividadePescaOuProdutos : Bool) : Bool :=
  !atividadePescaOuProdutos && !cae.startsWith "031" && !cae.startsWith "55" &&
    cae != "93293" && cae != "91042" && cae != "93294" && divisaoAgricolaOk cae

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 1 j) (art. 11 n.º 1 j) of the regulation), art. 28 n.º 1 j) (vigor
1900-01-01). When the contract so provides, the beneficiary gives the GAL, with the last payment request, an evaluation
report on the operation. -/
def relatorioAvaliacaoEntregue (previstoNoContrato entregueComUltimoPedido : Bool) : Bool :=
  !previstoNoContrato || entregueComUltimoPedido

/-- Which reading of "cinco anos a contar da data da celebração do contrato ou até ao momento do termo da operação". -/
inductive LeituraManter where
  | oMaisTardio
  | oMaisCedo
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 1 m) (art. 11 n.º 1 m) of the regulation) (vigor 1900-01-01). The
beneficiary keeps the activity and the legal conditions for it for five years from the contract date or until the end
of the operation: the last day of the obligation under the chosen reading. -/
def fimObrigacaoManter (l : LeituraManter) (contrato termoOperacao : Date) : Date :=
  match l with
  | .oMaisTardio => dataMax (addMonths contrato 60) termoOperacao
  | .oMaisCedo => dataMin (addMonths contrato 60) termoOperacao

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 1 m) (vigor 1900-01-01). The activity was kept up to the end of the
obligation. -/
def manteveAtividade (l : LeituraManter) (contrato termoOperacao ultimoDiaDeAtividade : Date) : Bool :=
  decide (fimObrigacaoManter l contrato termoOperacao ≤ ultimoDiaDeAtividade)

/-- The two readings of art. 11 n.º 1 m) differ: with the contract on 2011-01-15 and the operation ending on 2012-06-30,
the later reading obliges until 2016-01-15 and the earlier one only until 2012-06-30. -/
theorem leituras_manter_atividade_diferem :
    fimObrigacaoManter .oMaisTardio ⟨2011, 1, 15⟩ ⟨2012, 6, 30⟩ = ⟨2016, 1, 15⟩ ∧
    fimObrigacaoManter .oMaisCedo ⟨2011, 1, 15⟩ ⟨2012, 6, 30⟩ = ⟨2012, 6, 30⟩ := by decide

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 1 n) (art. 11 of the regulation) (vigor 1900-01-01). Beneficiaries that
applied as natural persons must, at the contract date, have started the activity as a sole-shareholder company or as an
individual establishment of limited liability. -/
def inicioAtividadeSingular (candidatouComoSingular iniciouComoUnipessoalOuEIRL : Bool) : Bool :=
  !candidatouComoSingular || iniciouComoUnipessoalOuEIRL

/-- Source: Portaria 814/2010 [corpo] art. 28 n.º 1 l) (art. 11 of the regulation) (vigor 1900-01-01). Same rule as
`inicioAtividadeSingular` for 3.2.x, "se aplicável". -/
def inicioAtividadeSingular32 (aplicavel candidatouComoSingular iniciouComoUnipessoalOuEIRL : Bool) : Bool :=
  !aplicavel || inicioAtividadeSingular candidatouComoSingular iniciouComoUnipessoalOuEIRL

/-! ### Eligible expenses (art. 10 and annex III of the regulation) -/

/-- Kinds of expense named in the annexes. -/
inductive TipoDespesa where
  | energiaRenovavel
  | edificios
  | viaturas
  | vedacaoPreparacaoTerrenos
  | envolvente
  | mobiliario
  | utensiliosFerramentas
  | transporteInternoCarga
  | transporteExterno
  | equipamentoUsado
  | direitosProducaoAnimaisPlantas
  | outra
  deriving DecidableEq, Repr

/-- An expense of the operation. -/
structure Despesa where
  tipo : TipoDespesa
  valor : Cents
  necessariaEIndispensavel : Bool
  /-- vehicles: essential to the operation -/
  essencialAOperacao : Bool
  /-- buildings: works related to the execution of the investment -/
  relacionadaComInvestimento : Bool
  /-- used equipment: expressly provided for in national and EU legislation -/
  excecaoLegalUsado : Bool

/-- The expense is at most 10 % of the total eligible investment. -/
def limite10pc (valor totalElegivel : Cents) : Bool := decide (valor * 100 ≤ totalElegivel * 10)

/-- Source: Portaria 814/2010 [corpo] art. 26 (art. 10 n.º 1 and 2 of the regulation, annex III n.º 1 and 3) (vigor
1900-01-01). Common expenses: eligible when necessary and indispensable to the correct execution; the listed kinds also
meet their listed conditions (renewable energy; buildings related to the investment; vehicles essential to the operation
including leasing; fencing and land preparation, and works on the surroundings, each at most 10 % of the total eligible
investment; furniture; tools); not eligible: used equipment outside the legal exceptions, and the purchase of
agricultural production rights, animals and annual plants and their planting. Unlisted kinds (`outra`) are eligible if
necessary (the list is "designadamente"). -/
def elegivelComum (totalElegivel : Cents) (d : Despesa) : Bool :=
  d.necessariaEIndispensavel &&
  match d.tipo with
  | .energiaRenovavel => true
  | .edificios => d.relacionadaComInvestimento
  | .viaturas => d.essencialAOperacao
  | .vedacaoPreparacaoTerrenos => limite10pc d.valor totalElegivel
  | .envolvente => limite10pc d.valor totalElegivel
  | .mobiliario => true
  | .utensiliosFerramentas => true
  | .transporteInternoCarga => true
  | .transporteExterno => true
  | .equipamentoUsado => d.excecaoLegalUsado
  | .direitosProducaoAnimaisPlantas => false
  | .outra => true

/-- Source: Portaria 814/2010 [corpo] art. 26 (annex III n.º 2 and 4, actions 3.1.1 and 3.1.2) (vigor 1900-01-01). For
actions 3.1.1 and 3.1.2: internal transport and cargo-handling equipment is eligible; external means of transport are
not (the specific exclusion prevails over the common list); everything else follows the common rules. -/
def elegivel311_312 (totalElegivel : Cents) (d : Despesa) : Bool :=
  match d.tipo with
  | .transporteExterno => false
  | .transporteInternoCarga => d.necessariaEIndispensavel
  | _ => elegivelComum totalElegivel d

/-- Annex III n.º 1, items 5 and 6 of the 3.1.x regulation: each of the two 10 %
caps is separate: an investment may spend 10 % on fencing and land preparation and a further 10 % on the surroundings,
20 % in all. -/
theorem limite10pc_separados_somam_20 :
    let total : Cents := 100000
    let v : Despesa := ⟨.vedacaoPreparacaoTerrenos, 10000, true, false, false, false⟩
    let e : Despesa := ⟨.envolvente, 10000, true, false, false, false⟩
    elegivelComum total v = true ∧ elegivelComum total e = true ∧ (v.valor + e.valor) * 100 = total * 20 := by
  decide

/-! ### Transitional eligibility -/

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 1 (art. 25 n.º 1 a) of the regulation), art. 28 (art. 27 n.º 1 and 2)
(vigor 1900-01-01). Expenses made after the programme start date `inicio` (art. 28: 1 January 2007, strictly after) are
eligible if the conditions hold cumulatively: the applications are submitted to either of the first two tenders they fit
(a), and the other conditions (b, not in the DB text). -/
def despesaTransitoriaElegivel (inicio dataDespesa : Date) (primeirosDoisConcursos outrasCondicoes : Bool) : Bool :=
  decide (inicio < dataDespesa) && primeirosDoisConcursos && outrasCondicoes

/-- Source: Portaria 814/2010 [corpo] art. 28 n.º 1, 2 (art. 27 n.º 2 of the regulation) (vigor 1900-01-01). For the
social responses of action 3.2.2, expenses made after 1 January 2007 are eligible when the applications are submitted by
31 December 2009 (inclusive) and the operations were not concluded before the approval date. -/
def despesaRespostaSocial322 (dataDespesa dataPedido : Date) (concluidaAntesAprovacao : Bool) : Bool :=
  decide (⟨2007, 1, 1⟩ < dataDespesa) && decide (dataPedido ≤ ⟨2009, 12, 31⟩) && !concluidaAntesAprovacao

/-- Source: Portaria 814/2010 [corpo] art. 28 n.º 1, 2 (art. 27 of the regulation) (vigor 1900-01-01). n.º 1 and n.º 2
are read as alternative routes. -/
def despesaTransitoria321_322 (viaN1 viaN2 : Bool) : Bool := viaN1 || viaN2

/-! ## Art. 27: article 21.º-A (analysis of payment requests) -/
/- Encoded by `relatorioAnaliseValido`, `faltaFundamentaNaoAprovacao`, `visitasValidas`, `visitaNoMomentoPreferido`. -/

/-- A one-visit-per-operation example: with no visit during execution the rule fails; with one it holds. -/
theorem visita_obrigatoria : visitasValidas 0 = false ∧ visitasValidas 1 = true := by decide

/-! ## Art. 28: actions 3.2.1 and 3.2.2 -/

/-- Kind of beneficiary of actions 3.2.x. -/
structure Beneficiario32 where
  autarquiaLocal : Bool
  /-- IPSS or an institution legally equivalent -/
  ipssOuEquiparada : Bool
  associacaoDireitoPrivadoSemFins : Bool

/-- Source: Portaria 814/2010 [corpo] art. 28 n.º 1 f) (art. 7 n.º 1 f) of the regulation) (vigor 1900-01-01). Where
applicable and except for local authorities and IPSS (or equivalent), the beneficiary has a balanced economic and
financial situation with a pre-project financial autonomy of 15 % (or is exempt, art. 7 n.º 3 and 4). -/
def autonomiaFinanceira32 (aplicavel : Bool) (b : Beneficiario32) (afPreProjecto : Rate) (p : PedidoAF) : Bool :=
  !aplicavel || b.autarquiaLocal || b.ipssOuEquiparada || afCumprida false (criterioAF15 afPreProjecto) p

/-- Source: Portaria 814/2010 [corpo] art. 28 n.º 1 h) (art. 7 n.º 1 h) of the regulation) (vigor 1900-01-01). Private
non-profit associations have a balanced situation measured by a positive net worth, proved by the balance sheet at the
end of the year before the application. -/
def situacaoLiquidaPositiva (b : Beneficiario32) (situacaoLiquida : Cents) (balancoDoExercicioAnterior : Bool) : Bool :=
  !b.associacaoDireitoPrivadoSemFins || (decide (0 < situacaoLiquida) && balancoDoExercicioAnterior)

/-- Source: Portaria 814/2010 [corpo] art. 28 n.º 1 j) and l) (art. 7 n.º 1 j) and l) of the regulation) (vigor
1900-01-01). Local authorities applying to action 3.2.1 have an intervention plan; applicants to action 3.2.2 have,
when applicable, adequate professional capacity. -/
def planoECapacidade (acao321 acao322 : Bool) (b : Beneficiario32) (temPlano aplicavelCapacidade temCapacidade : Bool) :
    Bool :=
  (!(acao321 && b.autarquiaLocal) || temPlano) && (!(acao322 && aplicavelCapacidade) || temCapacidade)

/-- Source: Portaria 814/2010 [corpo] art. 28 n.º 1 c), d) and n.º 3 c) (art. 8 of the regulation) (vigor 1900-01-01).
Economic and financial sustainability adequate to the operation for three years after its end, when applicable (a
judgment, input); roof and facade recovery of traditional buildings is part of an integrated intervention plan; social
responses (children and young people, older people, people with disabilities) correspond to those in n.º 1 of article 4
of Decreto-Lei 64/2007 and kindergartens to Lei 5/97 (inputs). -/
def operacao32Elegivel (sustentabilidadeAplicavel sustentavel : Bool) (recuperaTelhadosFachadasTradicionais
    emPlanoIntegrado : Bool) (respostaSocial conformeDL64_2007 : Bool) (jardimInfancia conformeLei5_1997 : Bool) : Bool :=
  (!sustentabilidadeAplicavel || sustentavel) &&
  (!recuperaTelhadosFachadasTradicionais || emPlanoIntegrado) &&
  (!respostaSocial || conformeDL64_2007) &&
  (!jardimInfancia || conformeLei5_1997)

/-- Source: Portaria 814/2010 [corpo] art. 28 n.º 3 b) (art. 8 of the regulation) (vigor 1900-01-01). The investment
typologies are those defined by the recognised GAL in the approved local strategies, published in each tender notice. -/
def tipologiaDefinidaPeloGAL (definidaNaEstrategia publicadaNoAviso : Bool) : Bool := definidaNaEstrategia && publicadaNoAviso

/-- Source: Portaria 814/2010 [corpo] art. 28 n.º 1 a) (art. 11 n.º 1 a) of the regulation) (vigor 1900-01-01). When
applicable, the beneficiary is registered with the tax authority for the economic activity at the date of the financing
contract. -/
def inscritoFinancas (aplicavel inscritoNaDataDoContrato : Bool) : Bool := !aplicavel || inscritoNaDataDoContrato

/-- Source: Portaria 814/2010 [corpo] art. 28 (annex II n.º 1 and 2, action 3.2.1) (vigor 1900-01-01). Eligible expenses:
furniture; recovery works on the surroundings of the operations at most 10 % of the total eligible investment;
constructions and recreation infrastructure related to preserving natural resources; signposting of places of interest;
equipment directly related to preserving natural resources. All must also be necessary and indispensable (art. 10). -/
def elegivel321 (totalElegivel : Cents) (d : Despesa) : Bool :=
  match d.tipo with
  | .envolvente => d.necessariaEIndispensavel && limite10pc d.valor totalElegivel
  | _ => d.necessariaEIndispensavel

/-- Source: Portaria 814/2010 [corpo] art. 28 n.º 3 (art. 17 n.º 1 and 3 of the regulation) (vigor 1900-01-01). The
DRAP opinion on applications of the GAL, EG or ETL members covers eligibility of the operation and of the beneficiary,
the application of the selection criteria and the eligible total cost, within 90 working days; it is sent to the GAL for
ranking by the VGO score (`descendente` of the scores in ranking order). -/
def parecerDRAP (apreciouElegibilidade aplicouCriterios apurouCustoTotalElegivel : Bool) (diasUteis : Nat)
    (pontuacoesEmOrdemDeHierarquia : List Nat) : Bool :=
  apreciouElegibilidade && aplicouCriterios && apurouCustoTotalElegivel && prazoParecerValido diasUteis &&
    descendente pontuacoesEmOrdemDeHierarquia

/-- Source: Portaria 814/2010 [corpo] art. 26 n.º 3, 4 and 16-A n.º 1 (arts. 16 and 16-A of the regulation) (vigor
1900-01-01). Opinion on applications of the GAL itself: same content as the DRAP opinion (art. 16-A n.º 1), within 90
working days (art. 16 n.º 3) and the decision of the GAL management body within 15 working days according to the VGO
score (art. 16 n.º 4); the ranking is by the VGO score. -/
def parecerEDecisaoGAL (apreciouElegibilidade aplicouCriterios apurouCustoTotalElegivel : Bool) (diasParecer diasDecisao :
    Nat) (pontuacoes : List Nat) : Bool :=
  apreciouElegibilidade && aplicouCriterios && apurouCustoTotalElegivel && prazoParecerValido diasParecer &&
    prazoDecisaoValido diasDecisao && descendente pontuacoes

/-! ## Art. 29: measure 4.1 -/

/-- An agent of a partnership. -/
structure Agente where
  produtorPrimario : Bool
  industriaTransformadora : Bool

/-- Source: Portaria 814/2010 [corpo] art. 29 (art. 6 h) of the regulation) (vigor 1900-01-01). The partnership involves
at least two agents, of which at least one is a primary producer or belongs to the processing industry. -/
def parceriaValida (ps : List Agente) : Bool :=
  decide (2 ≤ ps.length) && ps.any fun a => a.produtorPrimario || a.industriaTransformadora

/-- A partnership of two agents none of which is a primary producer or processor is not valid; one of two valid. -/
theorem parceria_exige_produtor_ou_transformador :
    parceriaValida [⟨false, false⟩, ⟨false, false⟩] = false ∧ parceriaValida [⟨true, false⟩, ⟨false, false⟩] = true ∧
    parceriaValida [⟨true, false⟩] = false := by decide

/-! ## Art. 30: action 4.2.2 -/

/-- Source: Portaria 814/2010 [corpo] art. 30 n.º 1 b) (art. 7 of the regulation) (vigor 1900-01-01). The application
identifies the potential target audience of the thematic network. -/
def identificaPublicoAlvo (identifica : Bool) : Bool := identifica

/-- The two readings of the notice period differ: an announcement 11 days ahead satisfies "não inferior a 10" but not the
literal "com a antecedência de 10 dias" of art. 30. -/
theorem abertura_leituras_diferem :
    aberturaValida true 11 = true ∧ aberturaValidaExata true 11 = false ∧
    aberturaValida true 10 = true ∧ aberturaValidaExata true 10 = true := by decide

/-! ## Art. 32: action 4.3.2 -/

/-- Source: Portaria 814/2010 [corpo] art. 32 (art. 11 n.º 1 c) and annex III c) of the regulation) (vigor 1900-01-01).
The number of potential recipients, "devidamente fundamentado", values the reach of the services. An unsubstantiated
number is not counted (`none`), the text gives no other consequence. -/
def numeroDestinatariosConsiderado (fundamentado : Bool) (n : Nat) : Option Nat := if fundamentado then some n else none

/-- Source: Portaria 814/2010 [corpo] art. 32 (art. 14 n.º 1 of the regulation) (vigor 1900-01-01). The technical
secretariat analyses applications and issues an opinion on eligibility of the operation and beneficiary, the factors of
article 11 and the eligible total cost, and ranks the applications by the VGO score. -/
def parecerSecretariado (apreciouElegibilidade aplicouFatores apurouCustoTotalElegivel : Bool)
    (pontuacoesEmOrdemDeHierarquia : List Nat) : Bool :=
  apreciouElegibilidade && aplicouFatores && apurouCustoTotalElegivel && descendente pontuacoesEmOrdemDeHierarquia

/-! ## Art. 34: action 1.5.2 -/

/-- Source: Portaria 814/2010 [corpo] art. 34 (art. 9 b) of the regulation) (vigor 1900-01-01). The beneficiary has its
situation regularised with the tax authority and social security. -/
def situacaoRegularizada (fiscal segurancaSocial : Bool) : Bool := fiscal && segurancaSocial

/-- Source: Portaria 814/2010 [corpo] art. 34 (art. 10 n.º 2 of the regulation) (vigor 1900-01-01). The maximum support is
75 % of the eligible investment. -/
def apoioMaximoValido (apoio investimentoElegivel : Cents) : Bool := decide (apoio * 100 ≤ investimentoElegivel * 75)

/-- The 75 % ceiling is monotone in the eligible investment. -/
theorem apoioMaximo_mono (a i j : Int) (h : i ≤ j) (ha : apoioMaximoValido a i = true) :
    apoioMaximoValido a j = true := by
  simp only [apoioMaximoValido, decide_eq_true_eq] at ha ⊢
  have h75 : i * 75 ≤ j * 75 := Int.mul_le_mul_of_nonneg_right h (by decide)
  exact Int.le_trans ha h75

end Law.Acts.Portaria_814_2010.P003
