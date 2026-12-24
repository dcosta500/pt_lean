import Law.Common
import Law.Prazos.Auxiliares
import Law.Prazos.Counting

/-!
# Regime da titularização de créditos (DL 453/1999): notification of assigned debtors, protection of assets,
# fund composition, management-company authorisation, fund registration, accounts, transfers by securitisation
# companies, coimas and accessory sanctions

## Articles formalized (source: `DL 453/1999` [corpo], consolidated text in `data/dre.sqlite3`)
art. 6-A, 8, 12, 17-C, 17-E, 17-G, 27, 28, 29, 36, 45, 66-D, 66-F, 66-G. Nothing is triaged.

## Modelling choices and readings
* Dates are `Law.Date`; "dias" are calendar days (`Date.addDays`), "meses" and "anos" use `Law.Prazos.addMonths`.
  The rules on how a period ends (`Law.Prazos.Counting`) are applied only to art. 8 n.º 3; a period
  "no prazo de n dias" is read as
  `act ≤ start + n days`.
* Art. 8 n.º 3: the end of the period to sue passes from a Sunday, a holiday or the judicial
  holidays (Código Civil, arts. 279 e) and 296). The other reading: the application may be filed
  during the judicial holidays, so they are not equated to Sundays.
* Facts left to judgment ("se tal se mostrar suficiente e adequado", "motivo fundado", "na medida adequada") are `Bool` inputs.
  Values fixed by CMVM regulation (extension of the two-year period of art. 12 n.º 7, the list of ineligible assets of
  art. 12 n.º 3) are inputs.
* Art. 6-A n.º 1: "no prazo de 10 dias após a cessão e, em qualquer caso, antes da primeira cobrança" is read as both
  conditions together: `notificacao ≤ cessao + 10 dias` and `notificacao < primeira cobrança` (strictly before).
* Art. 8 n.º 3: "ao fim de três anos, contados a partir da data do ato" is read as: the right lapses once
  `addMonths acto 36` is strictly in the past; an action brought on that very day is in time.
* Art. 12 n.º 5 e): "Alienação de créditos em cumprimento a outros fundos ..." is read as the sale of performing
  ("em cumprimento", the opposite of "em incumprimento" in d)) credits to the listed buyers. Art. 12 n.º 6 (State and social
  security credits) is applied to sales (`alienacao`) only, not to the other situations of n.º 5, because it speaks of
  "posterior cessão ... a terceiros".
* Art. 27 n.º 8: the 30 days run from the latest of the three events the text lists (request, supplementary information,
  altered documents); the caller supplies that date. The 90-day outer bound runs from the request.
* Art. 36 n.º 5: "até 31 de Março de cada ano, ou logo que sejam disponibilizados aos interessados" is read as: the deadline is
  the earlier of 31 March and the date the documents are made available.
* Art. 66-D n.º 3: "elevado ao maior dos seguintes valores" is read as: the cap becomes the largest of the statutory cap,
  three times the economic benefit and 10 % of turnover (so it never goes down). The alternative literal reading, in which
  the cap becomes the larger of the last two only, is also defined and compared (`leituraLiteral_pode_baixar`). 10 % of
  turnover is computed with floor division (the text does not say how to round). The alíneas of n.º 1 and n.º 2 are
  not enumerated: only the two frames, the one conditional case (ww versus 2 d), which depends on a prior
  warning) and the raising rule are encoded. The turnover to use (own, or consolidated of the parent) is an input,
  chosen by the caller as n.º 4 directs.
* Art. 66-F n.º 3: "o prazo referido no número anterior é elevado ao dobro" is read as 10 years.
* Art. 66-G: the five years run from publication; the text gives no end date convention, so it is `addMonths pub 60`.

## Findings
None. Points that look odd but have a resolution in the text: art. 12 n.º 5 d) and n.º 6 (State credits in default cannot be sold
to anyone, theorem `estado_incumprimento_nao_vende_a_qualquer`), the 3-month period of art. 17-C against the 90 days of art. 17-G
n.º 2 (different procedures, theorem `tresMeses_vs_90dias` only compares).

## Left out
Art. 8 n.º 1 a) and b) take the proof of requirements (arts. 610 and 612 of the Código Civil; bad faith) as Boolean inputs.
Art. 12 n.º 4's liabilities list is encoded as a classification of liability types. Art. 17-E n.º 4 b) (change of firm and object)
is encoded as a duty. Contents of the `regulamento de gestão` are inputs (Booleans); the substance of each item is not checked.
-/

namespace Law.Acts.DL_453_1999.P001

open Law
open Law.Prazos (addMonths ateFimEmJuizo)

/-! ## Art. 6-A: notification of assigned debtors -/

/-- Contents and form of the notification of art. 6-A n.º 1. Fields mirror alíneas a) to h). -/
structure NotificacaoCessao where
  /-- "em papel ou noutro suporte duradouro" -/
  suporteDuradouro : Bool
  /-- "redigida em linguagem clara e compreensível para o público em geral" -/
  linguagemClara : Bool
  /-- a) the assignment and its date -/
  a : Bool
  /-- b) identity and contact of the assignee -/
  b : Bool
  /-- c) identity and contact of the entity authorised to manage credits -/
  c : Bool
  /-- there are subcontracted credit-servicing providers -/
  temSubcontratados : Bool
  /-- c) also identifies the subcontracted providers -/
  cInclui_subcontratados : Bool
  /-- d) evidence of the credit-manager authorisation is applicable -/
  autorizacaoAplicavel : Bool
  /-- d) evidence of the authorisation is included -/
  d : Bool
  /-- e) contact data of the reference point -/
  e : Bool
  /-- e) is presented prominently ("de modo destacado") -/
  eDestacado : Bool
  /-- f) amounts due (capital, interest, commissions, other charges) -/
  f : Bool
  /-- g) statement that the credit legislation continues to apply -/
  g : Bool
  /-- h) contact of the competent authority of the debtor's Member State -/
  h : Bool

/-- Source: DL 453/1999 [corpo] art. 6-A n.º 1 alíneas a) a h) (vigor 2025-12-10). All required contents are present
(c includes subcontractors when there are any; d only if applicable; e prominent) and the form is a durable medium in clear language. -/
def conteudoCompleto (n : NotificacaoCessao) : Bool :=
  n.suporteDuradouro && n.linguagemClara && n.a && n.b
  && n.c && (!n.temSubcontratados || n.cInclui_subcontratados)
  && (!n.autorizacaoAplicavel || n.d)
  && n.e && n.eDestacado && n.f && n.g && n.h

/-- Source: DL 453/1999 [corpo] art. 6-A n.º 1 (vigor 2025-12-10). Timing: within 10 days after the assignment and, in any case,
before the first collection (if there is one). -/
def prazoNotificacaoCumprido (cessao notificacao : Date) (primeiraCobranca : Option Date) : Bool :=
  notificacao ≤ cessao.addDays 10 &&
  (match primeiraCobranca with
   | none => true
   | some c => notificacao < c)

/-- Source: DL 453/1999 [corpo] art. 6-A n.º 1 (vigor 2025-12-10). The notification complies with the article: timing and contents. -/
def notificacaoConforme (cessao notificacao : Date) (primeiraCobranca : Option Date) (n : NotificacaoCessao) : Bool :=
  prazoNotificacaoCumprido cessao notificacao primeiraCobranca && conteudoCompleto n

/-- Source: DL 453/1999 [corpo] art. 6-A n.º 2 (vigor 2025-12-10). Information requested by the debtor must be provided, updated to
the request date, within five days after the request. -/
def respostaPedidoDevedorNoPrazo (pedido resposta : Date) : Bool := resposta ≤ pedido.addDays 5

/-- Source: DL 453/1999 [corpo] art. 6-A n.º 3 (vigor 2025-12-10). Any later communication contains the element of n.º 1 e); the first
one after a replacement of the credit manager also contains those of n.º 1 c) and d) (d only if applicable) and is sent within
five days of the new manager starting. `substituicao = some inicioFuncoes` marks that case. -/
def comunicacaoSubsequenteConforme (n : NotificacaoCessao) (substituicao : Option Date) (envio : Date) : Bool :=
  n.e &&
  (match substituicao with
   | none => true
   | some inicio => n.c && (!n.autorizacaoAplicavel || n.d) && envio ≤ inicio.addDays 5)

/-- A notification that complies is at most 10 days after the assignment and strictly before any first collection. -/
theorem conforme_implica_prazos (cessao notificacao : Date) (pc : Option Date) (n : NotificacaoCessao)
    (h : notificacaoConforme cessao notificacao pc n = true) :
    notificacao ≤ cessao.addDays 10 ∧ ∀ c, pc = some c → notificacao < c := by
  unfold notificacaoConforme prazoNotificacaoCumprido at h
  simp only [Bool.and_eq_true] at h
  obtain ⟨⟨h1, h2⟩, _⟩ := h
  refine ⟨by simpa using h1, ?_⟩
  intro c hc
  subst hc
  simpa using h2

/-- A first collection earlier than the 10th day pulls the deadline forward: with the first collection on the day of the assignment
no notification can comply. -/
theorem cobranca_no_dia_da_cessao_impossivel (cessao notificacao : Date) :
    prazoNotificacaoCumprido cessao notificacao (some cessao) = true → notificacao < cessao := by
  intro h
  unfold prazoNotificacaoCumprido at h
  simp only [Bool.and_eq_true] at h
  simpa using h.2

/-! ## Art. 8: protection of assets -/

/-- Source: DL 453/1999 [corpo] art. 8 n.º 1 a) (vigor 1900-01-01). A creditor's impugnação pauliana against an assignment for
securitisation succeeds only if the interested parties *prove* the requirements of arts. 610 and 612 CC; the presumptions
(CIRE art. 120 n.º 4, art. 121) do not apply, so a presumed requirement does not count. -/
def paulianaProcede (provadoReq610 provadoReq612 : Bool) : Bool := provadoReq610 && provadoReq612

/-- Source: DL 453/1999 [corpo] art. 8 n.º 1 b) (vigor 1900-01-01). The assignment cannot be set aside for the benefit of the insolvent
estate unless the interested parties prove bad faith of the parties. -/
def resolucaoEmBeneficioDaMassa (provadaMaFeDasPartes : Bool) : Bool := provadaMaFeDasPartes

/-- Source: DL 453/1999 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Amounts paid on assigned credits before the declaration of insolvency
which only fall due after it are not part of the assignor's insolvent estate. -/
def foraDaMassaInsolvente (pagamento declaracaoInsolvencia vencimento : Date) : Bool :=
  pagamento < declaracaoInsolvencia && declaracaoInsolvencia < vencimento

/-- The right of impugnação pauliana (n.º 1 a)) lapses at the end of three years counted from the
date of the challengeable act.
Source: DL 453/1999 [corpo] art. 8 n.º 3 (vigor 1900-01-01). -/
def impugnacaoCaducada (dataAto hoje : Date) : Bool :=
  !ateFimEmJuizo (addMonths dataAto 36) hoje

/-- The three years end on 1 August 2025, in the judicial holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (impugnacaoCaducada ⟨2022, 8, 1⟩) = [false, true] := by
  decide +kernel

/-- Source: DL 453/1999 [corpo] art. 8 n.º 4 a) (vigor 1900-01-01). The reference assets of a synthetic securitisation are segregated and do not
answer for debts of the assignor until the holders and the issue expenses are fully paid; afterwards the segregation ends. -/
def patrimonioReferenciaSegregado (pagamentoIntegralTitularesEDespesas : Bool) : Bool := !pagamentoIntegralTitularesEDespesas

/-- Source: DL 453/1999 [corpo] art. 8 n.º 4 a) (vigor 1900-01-01). The accounting conditions of the segregation: registered in
segregated accounts of the assignor and identified in coded form in the risk-transfer contract. -/
def segregacaoContabilisticaConforme (contasSegregadas identificadoCodificado : Bool) : Bool :=
  contasSegregadas && identificadoCodificado

/-- Source: DL 453/1999 [corpo] art. 8 n.º 4 b) (vigor 1900-01-01). On dissolution and liquidation of the assignor, the reference assets are
separated from the insolvent estate for autonomous management. -/
def separadoDaMassaNaLiquidacao (dissolucaoELiquidacaoDoCedente : Bool) : Bool := dissolucaoELiquidacaoDoCedente

/-- Presumptions never help: without proof of both requirements the action fails. -/
theorem pauliana_exige_ambas (a b : Bool) (h : paulianaProcede a b = true) : a = true ∧ b = true := by
  simpa [paulianaProcede] using h

/-- When the court is open on the three-year anniversary: still in time on it, lapsed the day after.
-/
theorem caducidade_exemplo :
    impugnacaoCaducada ⟨2020, 5, 10⟩ ⟨2023, 5, 10⟩ = false ∧
    impugnacaoCaducada ⟨2020, 5, 10⟩ ⟨2023, 5, 11⟩ = true := by decide +kernel

/-- Once the holders and expenses are paid the segregation of n.º 4 a) no longer applies. -/
theorem segregacao_termina_com_pagamento : patrimonioReferenciaSegregado true = false := rfl

/-! ## Art. 12: composition of the assets of the funds -/

/-- Source: DL 453/1999 [corpo] art. 12 n.º 1 (vigor 2025-12-10). Credits must be at least 75 % of the fund's assets: `4 * credits ≥ 3 * assets`
(amounts in cents, exact). -/
def limiteCreditos75 (creditos ativoTotal : Cents) : Bool := 3 * ativoTotal ≤ 4 * creditos

/-- Source: DL 453/1999 [corpo] art. 12 n.º 8 (vigor 2025-12-10). Funds doing synthetic securitisation check the n.º 1 limit against the
exposure given by the risk-transfer instruments instead of acquired credits. -/
def limiteCreditosSintetica (exposicaoInstrumentosTransferencia ativoTotal : Cents) : Bool :=
  limiteCreditos75 exposicaoInstrumentosTransferencia ativoTotal

/-- Kinds of investment of liquidity reserves (art. 12 n.º 2). -/
inductive AplicacaoLiquidez where
  | depositoBancario (emEuros : Bool)
  | fundoMercadoMonetario (naAceçaoReg2017_1131 : Bool)
  | dividaCurtoPrazo (publicaOuPrivada transacionadaMercadoRegulamentado notacaoMinimaInvestimento
      notacaoPorSociedadeRegistadaESMA : Bool)

/-- Source: DL 453/1999 [corpo] art. 12 n.º 2 a) a c) (vigor 2025-12-10). An investment of the liquidity reserves is allowed only if it is
ancillary and of a size adequate to efficient management (`acessoriaEAdequada`) and of one of the three kinds with their qualifiers. -/
def aplicacaoLiquidezAdmissivel (acessoriaEAdequada : Bool) : AplicacaoLiquidez → Bool
  | .depositoBancario euros => acessoriaEAdequada && euros
  | .fundoMercadoMonetario reg => acessoriaEAdequada && reg
  | .dividaCurtoPrazo pp mr nm sr => acessoriaEAdequada && pp && mr && nm && sr

/-- Source: DL 453/1999 [corpo] art. 12 n.º 3 (vigor 2025-12-10). Assets acquired under n.º 2 must not harm the rating of the securities and must not be on
the CMVM list of ineligible assets (if any regulation says so). -/
def ativoLiquidezElegivel (naoPrejudicaNotacao excluidoPorRegulamentoCMVM : Bool) : Bool :=
  naoPrejudicaNotacao && !excluidoPorRegulamentoCMVM

/-- Kinds of liabilities of a fund (art. 12 n.º 4). -/
inductive Passivo where
  | unidadesTitularizacao | emprestimo | coberturaRiscos | remuneracaoServicos | outro

/-- Source: DL 453/1999 [corpo] art. 12 n.º 4 (vigor 2025-12-10). Liabilities that a fund may have: those from securitisation units
(art. 32 n.º 1), loans, risk-hedging contracts and remuneration of service providers (including the management company). -/
def passivoAdmitido : Passivo → Bool
  | .outro => false
  | _ => true

/-- Reasons why credits of a fund may be encumbered or sold (art. 12 n.º 5). -/
inductive MotivoOneracao where
  /-- a) re-transfer to the assignor and acquisition of new credits (art. 11 n.º 1 b), c) and Reg. 2017/2402) -/
  | retransmissaoSubstituicao (conformeArt11eReg : Bool)
  /-- b) credits given as guarantee under art. 13 -/
  | garantia (conformeArt13 : Bool)
  /-- c) credits in the fund at liquidation, under art. 38 n.º 5 -/
  | liquidacao (conformeArt38n5 : Bool)
  /-- d), e) sale to a buyer -/
  | alienacao

/-- Buyers (and transferees) named in the DL. -/
inductive Comprador where
  | fundoTitularizacao | sociedadeTitularizacao | instituicaoCredito | sociedadeFinanceira
  | organismoInvestimentoAlternativoCreditos | outro
  deriving DecidableEq

/-- The buyers listed in art. 12 n.º 5 e) and art. 45 n.º 1. -/
def compradorListado : Comprador → Bool
  | .outro => false
  | _ => true

/-- Source: DL 453/1999 [corpo] art. 12 n.º 5 (vigor 2025-12-10). Credits of the fund may be encumbered or sold only in the listed situations; sale is allowed
for credits in default to any entity (d), and for performing credits to the listed buyers (e). -/
def oneracaoOuAlienacaoPermitidaN5 (m : MotivoOneracao) (comprador : Comprador) (creditoEmIncumprimento : Bool) : Bool :=
  match m with
  | .retransmissaoSubstituicao ok => ok
  | .garantia ok => ok
  | .liquidacao ok => ok
  | .alienacao => creditoEmIncumprimento || compradorListado comprador

/-- Source: DL 453/1999 [corpo] art. 12 n.º 6 (vigor 2025-12-10). Credits assigned by the State or social security cannot be assigned further to third parties,
except to securitisation funds or companies with the consent of the State or social security. -/
def cessaoPosteriorEstadoPermitida (comprador : Comprador) (consentimento : Bool) : Bool :=
  (comprador == .fundoTitularizacao || comprador == .sociedadeTitularizacao) && consentimento

/-- Source: DL 453/1999 [corpo] art. 12 n.º 5 and n.º 6 (vigor 2025-12-10). Combined rule: n.º 5 for every credit, plus n.º 6 for sales of credits
that came from the State or social security. -/
def alienacaoFundoPermitida (m : MotivoOneracao) (comprador : Comprador) (incumprimento origemEstadoOuSS consentimento : Bool) : Bool :=
  oneracaoOuAlienacaoPermitidaN5 m comprador incumprimento &&
  (match m with
   | .alienacao => !origemEstadoOuSS || cessaoPosteriorEstadoPermitida comprador consentimento
   | _ => true)

/-- Source: DL 453/1999 [corpo] art. 12 n.º 7 (vigor 2025-12-10). Real estate obtained through dation in payment or enforcement of guarantees may be
held, and must be sold within two years of entering the fund; `prorrogacao` is the extension in months, fixed by CMVM
regulation and only when there is a well-founded reason (`motivoFundado`). -/
def prazoAlienacaoImovel (entrada : Date) (motivoFundado : Bool) (prorrogacaoMeses : Nat) : Date :=
  addMonths entrada (24 + if motivoFundado then prorrogacaoMeses else 0)

/-- Source: DL 453/1999 [corpo] art. 12 n.º 7 (vigor 2025-12-10). The real estate may be held only if acquired through dation in payment or enforcement of
guarantees tied to assets held, and is sold by the deadline. -/
def imovelConforme (viaDacaoOuExecucao : Bool) (entrada alienacao : Date) (motivoFundado : Bool) (prorrogacaoMeses : Nat) : Bool :=
  viaDacaoOuExecucao && alienacao ≤ prazoAlienacaoImovel entrada motivoFundado prorrogacaoMeses

/-- The 75 % limit is monotone in credits: more credits never breaks it. -/
theorem limite75_mono (c c' a : Int) (h : c ≤ c') (hl : limiteCreditos75 c a = true) : limiteCreditos75 c' a = true := by
  unfold limiteCreditos75 at hl ⊢
  simp only [decide_eq_true_eq] at hl ⊢
  have h1 : (3:Int) * a ≤ 4 * c := hl
  show (3:Int) * a ≤ 4 * c'
  omega

/-- The limit is exactly 75 %: 75 of 100 passes, 74 of 100 fails. -/
theorem limite75_fronteira : limiteCreditos75 75 100 = true ∧ limiteCreditos75 74 100 = false := by decide

/-- A fund holding only credits and a bank deposit of less than a quarter complies. -/
theorem limite75_exemplo : limiteCreditos75 7500000 10000000 = true := by decide

/-- Interaction of n.º 5 d) with n.º 6: a credit assigned by the State or social security that is in default cannot be sold
to an arbitrary entity, although n.º 5 d) alone would allow it. Art. 12 n.º 6 states the exception, so there is no conflict. -/
theorem estado_incumprimento_nao_vende_a_qualquer :
    oneracaoOuAlienacaoPermitidaN5 .alienacao .outro true = true ∧
    alienacaoFundoPermitida .alienacao .outro true true true = false := by decide

/-- A State credit may be sold to another securitisation fund only with consent. -/
theorem estado_vende_a_fundo_so_com_consentimento :
    alienacaoFundoPermitida .alienacao .fundoTitularizacao false true true = true ∧
    alienacaoFundoPermitida .alienacao .fundoTitularizacao false true false = false := by decide

/-- A State credit cannot be sold to a bank, even a listed buyer and with consent. -/
theorem estado_nao_vende_a_banco (inc cons : Bool) :
    alienacaoFundoPermitida .alienacao .instituicaoCredito inc true cons = false := by
  cases inc <;> cases cons <;> decide

/-- The deadline for selling real estate never comes before the end of the two years. -/
theorem prazo_imovel_extensao_so_com_motivo (e : Date) (n : Nat) :
    prazoAlienacaoImovel e false n = addMonths e 24 := rfl

/-! ## Art. 17-C: decision period -/

/-- Source: DL 453/1999 [corpo] art. 17-C n.º 2 (vigor 2020-01-01). The request is completely instructed when all the elements of the previous
article have been submitted to the CMVM. -/
def pedidoCompletamenteInstruido (todosOsElementosDoArtigoAnterior : Bool) : Bool := todosOsElementosDoArtigoAnterior

/-- Source: DL 453/1999 [corpo] art. 17-C n.º 1 (vigor 2020-01-01). The CMVM notifies its decision within three months from receipt of the completely
instructed request. -/
def prazoDecisaoAutorizacao (rececaoPedidoCompleto : Date) : Date := addMonths rececaoPedidoCompleto 3

/-- Source: DL 453/1999 [corpo] art. 17-C n.º 1 (vigor 2020-01-01). Decision notified in time. -/
def decisaoAutorizacaoNoPrazo (rececaoPedidoCompleto notificacao : Date) : Bool :=
  notificacao ≤ prazoDecisaoAutorizacao rececaoPedidoCompleto

/-! ## Art. 17-E: revocation and suspension of the authorisation -/

/-- Facts that trigger revocation (art. 17-E n.º 1 a) to f)). Periods are in months and counted from the dates given. -/
structure FactosRevogacao where
  autorizacaoPorFalsasDeclaracoes : Bool
  deixouDeCumprirCondicoes : Bool
  violacaoGraveOuSistematica : Bool
  /-- date of notification of the grant, and the date activity started, if it did -/
  notificacaoConcessao : Date
  inicioAtividade : Option Date
  /-- date on which activity ceased, if it did -/
  cessacaoAtividade : Option Date
  renunciouExpressamente : Bool
  /-- extension in months of the 12-month (d) and six-month (e) periods granted by the CMVM on a duly grounded request; 0 if none -/
  prorrogacaoMesesD : Nat
  prorrogacaoMesesE : Nat

/-- Source: DL 453/1999 [corpo] art. 17-E n.º 1 d) and n.º 3 (vigor 2020-01-01). Activity not started within 12 months from the notification of the
grant (plus any extension granted under n.º 3), as at `hoje`. -/
def naoIniciouAtividade (f : FactosRevogacao) (hoje : Date) : Bool :=
  addMonths f.notificacaoConcessao (12 + f.prorrogacaoMesesD) < hoje &&
  (match f.inicioAtividade with
   | none => true
   | some i => addMonths f.notificacaoConcessao (12 + f.prorrogacaoMesesD) < i)

/-- Source: DL 453/1999 [corpo] art. 17-E n.º 1 e) and n.º 3 (vigor 2020-01-01). Activity ceased at least six months ago (plus any extension). -/
def cessouHaPeloMenosSeisMeses (f : FactosRevogacao) (hoje : Date) : Bool :=
  match f.cessacaoAtividade with
  | none => false
  | some c => addMonths c (6 + f.prorrogacaoMesesE) ≤ hoje

/-- Source: DL 453/1999 [corpo] art. 17-E n.º 1 a) a f) (vigor 2020-01-01). The CMVM revokes the authorisation if any of the six grounds holds. -/
def deveRevogar (f : FactosRevogacao) (hoje : Date) : Bool :=
  f.autorizacaoPorFalsasDeclaracoes || f.deixouDeCumprirCondicoes || f.violacaoGraveOuSistematica
  || naoIniciouAtividade f hoje || cessouHaPeloMenosSeisMeses f hoje || f.renunciouExpressamente

/-- Source: DL 453/1999 [corpo] art. 17-E n.º 2 (vigor 2020-01-01). In the cases of a) to c) only, the CMVM may instead suspend the effects (wholly or in part) until
the ground ceases, if that is sufficient and adequate (`suspensaoSuficienteEAdequada`). -/
def podeSuspender (f : FactosRevogacao) (hoje : Date) (suspensaoSuficienteEAdequada : Bool) : Bool :=
  (f.autorizacaoPorFalsasDeclaracoes || f.deixouDeCumprirCondicoes || f.violacaoGraveOuSistematica)
  && suspensaoSuficienteEAdequada && deveRevogar f hoje

/-- Source: DL 453/1999 [corpo] art. 17-E n.º 4 (vigor 2020-01-01). Consequences of revocation: the habilitation ends immediately, and the entity must immediately
change its firm and object and urgently register the change (the latter duty is breached if not done, see art. 66-D n.º 2 e)). -/
structure ConsequenciasRevogacao where
  habilitacaoCessaImediatamente : Bool
  deveAlterarFirmaEObjetoEPromoverRegisto : Bool

/-- Source: DL 453/1999 [corpo] art. 17-E n.º 4 (vigor 2020-01-01). The consequences of a revocation. -/
def consequenciasDaRevogacao : ConsequenciasRevogacao := ⟨true, true⟩

/-- Suspension is only an alternative to a revocation that would otherwise be required. -/
theorem suspensao_so_se_houver_revogacao (f : FactosRevogacao) (h : Date) (s : Bool) :
    podeSuspender f h s = true → deveRevogar f h = true := by
  intro hh
  simp only [podeSuspender, Bool.and_eq_true] at hh
  exact hh.2

/-- Suspension is not available when the only grounds are d), e) or f). -/
theorem sem_suspensao_se_so_d_e_f (f : FactosRevogacao) (hS : Date) (s : Bool)
    (a : f.autorizacaoPorFalsasDeclaracoes = false) (b : f.deixouDeCumprirCondicoes = false)
    (c : f.violacaoGraveOuSistematica = false) :
    podeSuspender f hS s = false := by
  simp [podeSuspender, a, b, c]

/-- A request for an extension (n.º 3) can only delay the 12-month ground d): with no extension and a start of activity after the
12 months, the ground holds on the day after the anniversary; with a 6-month extension it does not. -/
theorem prorrogacao_adia_d :
    let f : FactosRevogacao := ⟨false, false, false, ⟨2020, 1, 1⟩, none, none, false, 0, 0⟩
    naoIniciouAtividade f ⟨2021, 1, 2⟩ = true ∧ naoIniciouAtividade { f with prorrogacaoMesesD := 6 } ⟨2021, 1, 2⟩ = false := by
  decide

/-! ## Art. 17-G: mergers, demergers, dissolution -/

/-- Source: DL 453/1999 [corpo] art. 17-G n.º 1 and n.º 2 (vigor 2020-01-01). A merger or demerger involving a management company needs prior CMVM
authorisation, decided within 90 days from the receipt of the completely instructed request. -/
def prazoDecisaoFusaoCisao (rececaoPedidoCompleto : Date) : Date := rececaoPedidoCompleto.addDays 90

/-- Source: DL 453/1999 [corpo] art. 17-G n.º 1 (vigor 2020-01-01). The operation may be carried out only with prior authorisation. -/
def fusaoCisaoPodeRealizarSe (autorizacaoPrevia : Bool) : Bool := autorizacaoPrevia

/-- Source: DL 453/1999 [corpo] art. 17-G n.º 4 (vigor 2020-01-01). If the operation creates a new management company, the authorisation procedure of arts. 17-A to
17-D applies as well (so the three-month period of art. 17-C governs that part). -/
def aplicaProcedimentoAutorizacaoNovaSociedade (criaNovaSociedadeGestora : Bool) : Bool := criaNovaSociedadeGestora

/-- Source: DL 453/1999 [corpo] art. 17-G n.º 5 (vigor 2020-01-01). The shareholders must tell the CMVM of a project to dissolve voluntarily at least 90 days
before the dissolution takes effect. -/
def comunicacaoDissolucaoAntecedencia (comunicacao efetivacao : Date) : Bool := comunicacao.addDays 90 ≤ efetivacao

/-- Comparison of the two decision periods: three months (art. 17-C) and 90 days (art. 17-G n.º 2) are not the same length:
received on 2020-01-01, three months ends on 2020-04-01 (91 days) while 90 days ends on 2020-03-31. -/
theorem tresMeses_vs_90dias :
    prazoDecisaoAutorizacao ⟨2020, 1, 1⟩ ≠ prazoDecisaoFusaoCisao ⟨2020, 1, 1⟩ ∧
    prazoDecisaoFusaoCisao ⟨2020, 1, 1⟩ < prazoDecisaoAutorizacao ⟨2020, 1, 1⟩ := by decide

/-! ## Art. 27: registration and prior communication -/

/-- Documents of the application (art. 27 n.º 2, n.º 3). -/
structure DocumentosRegisto where
  projetoRegulamentoGestao : Bool           -- n.º 2 a)
  contratoCessaoOuTransferenciaRiscos : Bool -- n.º 2 c)
  projetoContratosGestao : Bool             -- n.º 2 d)
  planoFinanceiroPrevisional : Bool         -- n.º 2 e)
  projetoProspeto : Bool                    -- n.º 3 a)
  contratoColocacao : Bool                  -- n.º 3 b)
  relatorioNotacaoRisco : Bool              -- n.º 3 c)

/-- Source: DL 453/1999 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Documents of n.º 2: a), c), e), and d) "se for caso disso" (when there are management contracts
under art. 5). Alínea b) is repealed. -/
def instrucaoN2Completa (d : DocumentosRegisto) (haContratosDeGestao : Bool) : Bool :=
  d.projetoRegulamentoGestao && d.contratoCessaoOuTransferenciaRiscos
  && (!haContratosDeGestao || d.projetoContratosGestao) && d.planoFinanceiroPrevisional

/-- Source: DL 453/1999 [corpo] art. 27 n.º 3 (vigor 1900-01-01). If the securitisation units are to be issued by public subscription, the application also needs the draft
prospectus, the placement contract and the rating report (by a rating agency registered with ESMA). -/
def instrucaoN3Completa (d : DocumentosRegisto) (subscricaoPublica : Bool) : Bool :=
  !subscricaoPublica || (d.projetoProspeto && d.contratoColocacao && d.relatorioNotacaoRisco)

/-- Source: DL 453/1999 [corpo] art. 27 n.º 1, n.º 2 and n.º 3 (vigor 1900-01-01). A request for prior registration is fully instructed. -/
def pedidoRegistoInstruido (d : DocumentosRegisto) (haContratosDeGestao subscricaoPublica : Bool) : Bool :=
  instrucaoN2Completa d haContratosDeGestao && instrucaoN3Completa d subscricaoPublica

/-- Source: DL 453/1999 [corpo] art. 27 n.º 4 (vigor 1900-01-01). The rating report must at least assess the quality of the risk of the securitisation units
(CMVM regulation may require more, an input). -/
def relatorioNotacaoConforme (aprecia_qualidadeRisco outrosElementosDoRegulamentoCMVM : Bool) : Bool :=
  aprecia_qualidadeRisco && outrosElementosDoRegulamentoCMVM

/-- Source: DL 453/1999 [corpo] art. 27 n.º 8 (vigor 1900-01-01). The decision is notified within 30 days from the receipt of the request or of the
supplementary information or altered documents (`ultimoEvento`, the latest of these), and in no case later than 90 days
after the request was submitted. -/
def prazoDecisaoRegisto (apresentacaoPedido ultimoEvento : Date) : Date :=
  if ultimoEvento.addDays 30 ≤ apresentacaoPedido.addDays 90 then ultimoEvento.addDays 30 else apresentacaoPedido.addDays 90

/-- Source: DL 453/1999 [corpo] art. 27 n.º 8 (vigor 1900-01-01). Decision notified in time. -/
def decisaoRegistoNoPrazo (apresentacaoPedido ultimoEvento notificacao : Date) : Bool :=
  notificacao ≤ prazoDecisaoRegisto apresentacaoPedido ultimoEvento

/-- Source: DL 453/1999 [corpo] art. 27 n.º 9 (vigor 1900-01-01). When the issue is made through a public offer, the grant of the registration implies the approval of the prospectus. -/
def registoAprovaProspeto (ofertaPublica registoConcedido : Bool) : Bool := ofertaPublica && registoConcedido

/-- Source: DL 453/1999 [corpo] art. 27 n.º 11 (vigor 1900-01-01). Mere prior communication to the CMVM (instead of registration) suffices when the units are not placed with the
public and all holders are professional investors. -/
def basta_comunicacaoPrevia (colocadasJuntoDoPublico soInvestidoresProfissionais : Bool) : Bool :=
  !colocadasJuntoDoPublico && soInvestidoresProfissionais

/-- Source: DL 453/1999 [corpo] art. 27 n.º 12 (vigor 1900-01-01). The communication contains the elements of n.º 2 (and only those: the extra documents of n.º 3 are not required). -/
def comunicacaoPreviaInstruida (d : DocumentosRegisto) (haContratosDeGestao : Bool) : Bool :=
  instrucaoN2Completa d haContratosDeGestao

/-- Source: DL 453/1999 [corpo] art. 27 n.º 11 and n.º 12 (vigor 1900-01-01). Constitution of the fund is regular when the regime that applies (communication or registration) is satisfied. -/
def constituicaoRegular (d : DocumentosRegisto) (haContratosDeGestao subscricaoPublica colocadasJuntoDoPublico soProfissionais : Bool) : Bool :=
  if basta_comunicacaoPrevia colocadasJuntoDoPublico soProfissionais
  then comunicacaoPreviaInstruida d haContratosDeGestao
  else pedidoRegistoInstruido d haContratosDeGestao subscricaoPublica

/-- The decision deadline never exceeds 90 days after the request. -/
theorem prazoRegisto_max90 (p u : Date) : prazoDecisaoRegisto p u ≤ p.addDays 90 := by
  unfold prazoDecisaoRegisto
  split
  · assumption
  · exact Nat.le_refl _

/-- The decision deadline never exceeds 30 days after the latest event. -/
theorem prazoRegisto_max30 (p u : Date) : prazoDecisaoRegisto p u ≤ u.addDays 30 ∨ prazoDecisaoRegisto p u = p.addDays 90 := by
  unfold prazoDecisaoRegisto
  split
  · left; exact Nat.le_refl _
  · right; rfl

/-- Without further information, the 30-day period is cut off by the 90-day bound only when the last event is more than 60 days after the request. -/
theorem corte_90_exemplo :
    prazoDecisaoRegisto ⟨2024, 1, 1⟩ ⟨2024, 3, 15⟩ = (Date.addDays ⟨2024, 1, 1⟩ 90) ∧
    prazoDecisaoRegisto ⟨2024, 1, 1⟩ ⟨2024, 1, 10⟩ = (Date.addDays ⟨2024, 1, 10⟩ 30) := by decide

/-- Under mere communication, the public-subscription documents (prospectus, placement contract, rating report) are never required:
a fund whose units go to professional investors only needs just the n.º 2 documents. -/
theorem comunicacao_nao_exige_n3 (d : DocumentosRegisto) (g sp : Bool)
    (h : instrucaoN2Completa d g = true) :
    constituicaoRegular d g sp false true = true := by
  simp [constituicaoRegular, basta_comunicacaoPrevia, comunicacaoPreviaInstruida, h]

/-- The comunicação regime is excluded as soon as the units are placed with the public: then registration with all documents is needed. -/
theorem colocacao_publica_exige_registo (d : DocumentosRegisto) (g sp pro : Bool) :
    constituicaoRegular d g sp true pro = pedidoRegistoInstruido d g sp := by
  simp [constituicaoRegular, basta_comunicacaoPrevia]

/-! ## Art. 28: constitution -/

/-- Source: DL 453/1999 [corpo] art. 28 n.º 1 and n.º 2 (vigor 2019-08-29). The fund is constituted at the financial settlement of the subscription; the contract acquiring the credits or
transferring the risks takes effect on that date. -/
def dataConstituicaoFundo (liquidacaoFinanceiraSubscricao : Date) : Date := liquidacaoFinanceiraSubscricao

/-- Source: DL 453/1999 [corpo] art. 28 n.º 2 (vigor 2019-08-29). The contract takes effect on the constitution date. -/
def dataEfeitosContratoAquisicao (liquidacaoFinanceiraSubscricao : Date) : Date := dataConstituicaoFundo liquidacaoFinanceiraSubscricao

/-- Source: DL 453/1999 [corpo] art. 28 n.º 3 (vigor 2019-08-29). The management company informs the public within three days from the constitution date, by notice in the bulletin
of a regulated market in Portugal or in the CMVM dissemination system (CVM art. 367). -/
def anuncioConstituicaoNoPrazo (liquidacao anuncio : Date) (noBoletimOuSistemaCVM367 : Bool) : Bool :=
  noBoletimOuSistemaCVM367 && anuncio ≤ (dataConstituicaoFundo liquidacao).addDays 3

/-- The contract takes effect on the very day the fund is constituted. -/
theorem contrato_efeito_coincide (l : Date) : dataEfeitosContratoAquisicao l = dataConstituicaoFundo l := rfl

/-! ## Art. 29: management regulation -/

/-- Mandatory content of the management regulation (art. 29 n.º 2, alíneas a) to l)); each field says that the
regulation contains information on that item. -/
structure ConteudoRegulamento where
  a : Bool  -- name, duration, decision granting prior registration (if applicable)
  b : Bool  -- identification of the management company
  c : Bool  -- characteristics of credits or risk-transfer instruments, and servicing regime
  d : Bool  -- rights of each category of units (art. 32)
  e : Bool  -- priority of payments
  f : Bool  -- liquidation and distribution
  g : Bool  -- risk-hedging contracts
  h : Bool  -- loans the company may take
  i : Bool  -- remuneration and other charges
  j : Bool  -- duties of the company
  l : Bool  -- sale of overdue credits

/-- Source: DL 453/1999 [corpo] art. 29 n.º 1 and n.º 2 (vigor 1900-01-01). Each fund has a management regulation containing at least all the items a) to l). -/
def regulamentoBase (r : ConteudoRegulamento) : Bool :=
  r.a && r.b && r.c && r.d && r.e && r.f && r.g && r.h && r.i && r.j && r.l

/-- Source: DL 453/1999 [corpo] art. 29 n.º 3 (vigor 1900-01-01). Variable-assets funds that provide for later acquisition of credits (art. 10 n.º 2 a)) must also state: characteristics of the
credits, maximum amount, calendar of acquisitions and amounts, and procedures if acquisitions cannot be made. -/
def regulamentoAquisicoesSubsequentes (carateristicas montanteMaximo calendarizacao procedimentosExcecionais : Bool) : Bool :=
  carateristicas && montanteMaximo && calendarizacao && procedimentosExcecionais

/-- Source: DL 453/1999 [corpo] art. 29 n.º 4 (vigor 1900-01-01). Variable-assets funds providing for new issues (art. 10 n.º 2 b)) must also state the rights of the units to be issued, amounts,
calendar and the possible consequences for existing units. -/
def regulamentoNovasEmissoes (direitos montantes calendarizacao consequencias : Bool) : Bool :=
  direitos && montantes && calendarizacao && consequencias

/-- Source: DL 453/1999 [corpo] art. 29 n.º 5 (vigor 1900-01-01). If the regulation allows modification of the fund's assets under art. 11, it must set the terms and conditions of the modification. -/
def regulamentoModificacaoAtivo (permiteModificacao estabeleceTermos : Bool) : Bool :=
  !permiteModificacao || estabeleceTermos

/-- Source: DL 453/1999 [corpo] art. 29 n.º 6 (vigor 1900-01-01). Information on the credits' characteristics must never allow the debtors to be identified. -/
def informacaoCreditosAdmissivel (permiteIdentificarDevedores : Bool) : Bool := !permiteIdentificarDevedores

/-- Source: DL 453/1999 [corpo] art. 29 n.º 7 (vigor 1900-01-01). A change to the information of n.º 2 or 3 is communicated beforehand to the CMVM and becomes effective 15 days after the communication,
provided the CMVM does not oppose within that period; `oposicao = some d` is an opposition on date `d`. -/
def alteracaoEficazN7 (comunicacao hoje : Date) (oposicao : Option Date) : Bool :=
  comunicacao.addDays 15 ≤ hoje &&
  (match oposicao with
   | none => true
   | some o => comunicacao.addDays 15 < o)

/-- Source: DL 453/1999 [corpo] art. 29 n.º 8 (vigor 1900-01-01). A change resulting from new issues is communicated to the CMVM and is effective on the date of the communication, if the new securities are
fungible with a category already issued by the fund. -/
def alteracaoEficazN8 (comunicacao hoje : Date) (fungivelComCategoriaAnterior : Bool) : Bool :=
  fungivelComCategoriaAnterior && comunicacao ≤ hoje

/-- A change cannot be effective under n.º 7 before the fifteenth day after communication. -/
theorem n7_nunca_antes_de_15_dias (c h : Date) (o : Option Date) (hh : alteracaoEficazN7 c h o = true) :
    c.addDays 15 ≤ h := by
  unfold alteracaoEficazN7 at hh
  simp only [Bool.and_eq_true] at hh
  simpa using hh.1

/-- An opposition made on the 15th day itself (within "o prazo referido") blocks the change. -/
theorem n7_oposicao_no_ultimo_dia (c h : Date) : alteracaoEficazN7 c h (some (c.addDays 15)) = false := by
  unfold alteracaoEficazN7
  simp
  exact fun _ => Nat.lt_irrefl _

/-- Fungible new issues change the regulation on the communication day, while any other change of the information in n.º 2 or 3
waits 15 days (example date). -/
theorem n8_mais_rapido_que_n7 :
    alteracaoEficazN8 ⟨2024, 3, 1⟩ ⟨2024, 3, 1⟩ true = true ∧ alteracaoEficazN7 ⟨2024, 3, 1⟩ ⟨2024, 3, 1⟩ none = false := by
  decide

/-! ## Art. 36: accounts of the funds -/

/-- Source: DL 453/1999 [corpo] art. 36 n.º 1 and n.º 2 (vigor 1900-01-01). Accounting follows the CMVM norms; accounts are closed yearly as of 31 December and certified by an auditor who is not
a member of the management company's supervisory board. -/
def contasConformes (normasCMVM encerradasEm31Dez certificadasPorAuditor auditorIntegraConselhoFiscal : Bool) : Bool :=
  normasCMVM && encerradasEm31Dez && certificadasPorAuditor && !auditorIntegraConselhoFiscal

/-- Source: DL 453/1999 [corpo] art. 36 n.º 3 (vigor 1900-01-01). By 31 March of each year the company makes available at its seat the balance sheet and income statement of each fund,
with its report and the statutory certification. -/
def prazoDisponibilizacaoContas (ano : Nat) : Date := ⟨ano, 3, 31⟩

/-- Source: DL 453/1999 [corpo] art. 36 n.º 3 and n.º 4 (vigor 1900-01-01). Documents made available in time and complete: balance sheet, income statement, report (describing the activity and with relevant
information for holders) and certification. -/
def documentosDisponibilizadosConformes (ano : Nat) (data : Date) (balanco demonstracaoResultados relatorio relatorioDescreveAtividadeEInformacao certificacao : Bool) : Bool :=
  data ≤ prazoDisponibilizacaoContas ano && balanco && demonstracaoResultados && relatorio
  && relatorioDescreveAtividadeEInformacao && certificacao

/-- Source: DL 453/1999 [corpo] art. 36 n.º 5 (vigor 1900-01-01). The documents are sent to the CMVM by 31 March, or as soon as they are made available to interested parties, i.e. by the earlier of the
two dates. -/
def prazoRemessaCMVM (ano : Nat) (disponibilizacao : Date) : Date :=
  if disponibilizacao ≤ prazoDisponibilizacaoContas ano then disponibilizacao else prazoDisponibilizacaoContas ano

/-- Source: DL 453/1999 [corpo] art. 36 n.º 5 (vigor 1900-01-01). Documents sent to the CMVM in time. -/
def remessaCMVMNoPrazo (ano : Nat) (disponibilizacao remessa : Date) : Bool :=
  remessa ≤ prazoRemessaCMVM ano disponibilizacao

/-- Sending to the CMVM is never due after 31 March. -/
theorem remessa_ate_31_marco (ano : Nat) (d : Date) : prazoRemessaCMVM ano d ≤ prazoDisponibilizacaoContas ano := by
  unfold prazoRemessaCMVM
  split
  · assumption
  · exact Nat.le_refl _

/-- Making the documents available before 31 March brings the CMVM deadline forward to that day. -/
theorem remessa_antecipada : prazoRemessaCMVM 2025 ⟨2025, 3, 10⟩ = ⟨2025, 3, 10⟩ ∧ prazoRemessaCMVM 2025 ⟨2025, 4, 10⟩ = ⟨2025, 3, 31⟩ := by
  decide

/-! ## Art. 45: transfer of credits by securitisation companies -/

/-- Grounds of a transfer under art. 45. -/
inductive CausaTransmissao where
  /-- n.º 1 and n.º 2: ordinary transfer to a third party -/
  | terceiro
  /-- n.º 3 a) i): re-transfer to the assignor and replacement, after renegotiation of the credits between debtor and assignor -/
  | retransmissaoAlteracaoCaracteristicas
  /-- n.º 3 a) ii): re-transfer and replacement under Reg. (EU) 2017/2402 -/
  | retransmissaoReg2017_2402
  /-- n.º 3 b): re-transfer to the assignor on discovery of hidden defects -/
  | retransmissaoVicios

/-- Source: DL 453/1999 [corpo] art. 45 n.º 1, n.º 2, n.º 3 and n.º 5 (vigor 2025-12-10). A securitisation company may transfer credits only: to funds, other
securitisation companies, credit institutions, financial companies or credit AIFs (n.º 1); to anyone if the credits are in default (n.º 2); back to the assignor in the
cases of n.º 3 (the buyer is then the assignor, so `compradorEOCedente` must hold); and, for credits assigned by the State or social security, to third
parties only to funds or securitisation companies with consent (n.º 5). -/
def transmissaoPermitida (causa : CausaTransmissao) (comprador : Comprador) (emIncumprimento compradorEOCedente origemEstadoOuSS consentimento : Bool) : Bool :=
  match causa with
  | .terceiro =>
      (compradorListado comprador || emIncumprimento) &&
      (!origemEstadoOuSS || cessaoPosteriorEstadoPermitida comprador consentimento)
  | _ => compradorEOCedente

/-- Source: DL 453/1999 [corpo] art. 45 n.º 4 (vigor 2025-12-10). The conditions and limits for modifying the assets of the securitisation companies are fixed by CMVM regulation (input: the conditions are met). -/
def modificacaoAtivoConforme (condicoesRegulamentoCMVMCumpridas : Bool) : Bool := condicoesRegulamentoCMVMCumpridas

/-- Source: DL 453/1999 [corpo] art. 45 n.º 6 (vigor 2025-12-10). Real estate may be acquired and held for the segregated assets only if obtained through dation in payment or enforcement of guarantees, and
must be sold within two years of entering the assets, extendable for well-founded reasons as CMVM regulation fixes. -/
def imovelSociedadeConforme (viaDacaoOuExecucao : Bool) (entrada alienacao : Date) (motivoFundado : Bool) (prorrogacaoMeses : Nat) : Bool :=
  viaDacaoOuExecucao && alienacao ≤ prazoAlienacaoImovel entrada motivoFundado prorrogacaoMeses

/-- Credits in default can be transferred to anyone (n.º 2) when not from the State or social security. -/
theorem incumprimento_vende_a_qualquer :
    transmissaoPermitida .terceiro .outro true false false false = true := by decide

/-- The same credit from the State or social security cannot, even in default (n.º 5 against n.º 2). -/
theorem estado_incumprimento_nao_transmite :
    transmissaoPermitida .terceiro .outro true false true true = false := by decide

/-- A transfer to a listed third party that is not in default and is private is allowed; to an unlisted one, not. -/
theorem terceiro_nao_listado_sem_incumprimento :
    transmissaoPermitida .terceiro .outro false false false false = false ∧
    transmissaoPermitida .terceiro .instituicaoCredito false false false false = true := by decide

/-- The two regimes (fund, art. 12 n.º 5-6; securitisation company, art. 45 n.º 1-2, 5) agree on sales to third parties. -/
theorem fundo_e_sociedade_coincidem (c : Comprador) (inc est cons : Bool) :
    transmissaoPermitida .terceiro c inc false est cons = alienacaoFundoPermitida .alienacao c inc est cons := by
  cases c <;> cases inc <;> cases est <;> cases cons <;> decide

/-! ## Art. 66-D: coimas -/

/-- The two coima frames of art. 66-D n.º 1 and n.º 2, in cents. -/
structure QuadroCoima where
  minimo : Cents
  maximo : Cents
  deriving DecidableEq

/-- Source: DL 453/1999 [corpo] art. 66-D n.º 1 (vigor 2025-01-11). Coima between 25 000 € and 5 000 000 €. -/
def quadroN1 : QuadroCoima := ⟨2500000, 500000000⟩

/-- Source: DL 453/1999 [corpo] art. 66-D n.º 2 (vigor 2025-01-11). Coima between 12 500 € and 2 500 000 €. -/
def quadroN2 : QuadroCoima := ⟨1250000, 250000000⟩

/-- Source: DL 453/1999 [corpo] art. 66-D n.º 1 ww) and n.º 2 d) (vigor 2025-01-11). Failure to comply with a lawful order or determination of the CMVM or Banco de Portugal given in writing: the n.º 1 frame applies only if,
after notification to comply that expressly warns that non-compliance is a contraordenação punishable with 25 000 € to 5 000 000 €, the addressee still does not comply; otherwise the n.º 2 frame. -/
def quadroIncumprimentoOrdem (notificadoComAdvertencia : Bool) : QuadroCoima :=
  if notificadoComAdvertencia then quadroN1 else quadroN2

/-- Source: DL 453/1999 [corpo] art. 66-D n.º 3 and n.º 4 (vigor 2025-01-11). Raised maximum of the coima: the largest of the statutory maximum, three times the economic benefit (if known; including losses avoided) and 10 %
of the total annual turnover (in cents, 10 % = 10000 milli-percent, floor division). The turnover is from the latest approved accounts, consolidated
if the legal person is a parent or a subsidiary of a parent obliged to consolidate (n.º 4), the caller supplies the right figure. -/
def maximoElevado (q : QuadroCoima) (beneficioEconomico : Option Cents) (volumeNegocios : Option Cents) : Cents :=
  let b := match beneficioEconomico with | none => 0 | some x => 3 * x
  let v := match volumeNegocios with | none => 0 | some t => scaled t 10000 / 100000
  max q.maximo (max b v)

/-- The alternative literal reading of n.º 3: the cap "is raised to the greater of" the two figures, even if that is below the statutory maximum. -/
def maximoLeituraLiteral (q : QuadroCoima) (beneficioEconomico : Option Cents) (volumeNegocios : Option Cents) : Cents :=
  let b := match beneficioEconomico with | none => 0 | some x => 3 * x
  let v := match volumeNegocios with | none => 0 | some t => scaled t 10000 / 100000
  max b v

/-- Source: DL 453/1999 [corpo] art. 66-D n.º 1, n.º 2 and n.º 3 (vigor 2025-01-11). The coima is within the frame (minimum unchanged, maximum raised under n.º 3). -/
def coimaAdmissivel (q : QuadroCoima) (beneficio volume : Option Cents) (valor : Cents) : Bool :=
  q.minimo ≤ valor && valor ≤ maximoElevado q beneficio volume

/-- The raised cap is never below the statutory cap. -/
theorem maximoElevado_ge (q : QuadroCoima) (b v : Option Cents) : q.maximo ≤ maximoElevado q b v := by
  unfold maximoElevado
  exact Int.le_max_left _ _

/-- Monotone in turnover (when benefit is not considered): a larger turnover never lowers the cap. -/
theorem maximoElevado_mono_volume (q : QuadroCoima) (b : Option Cents) (t t' : Int) (h : t ≤ t') :
    maximoElevado q b (some t) ≤ maximoElevado q b (some t') := by
  unfold maximoElevado
  simp only [scaled]
  have h2 : t * 10000 / 100000 ≤ t' * 10000 / 100000 := Int.ediv_le_ediv (by decide) (by omega)
  generalize q.maximo = k
  cases b with
  | none =>
    dsimp only
    simp only [Int.max_def]
    repeat' split
    all_goals first | omega | exact Int.le_refl _
  | some x =>
    dsimp only
    simp only [Int.max_def]
    repeat' split
    all_goals first | omega | exact Int.le_refl _

/-- A cliff-free upper end: with turnover below 50 million €, 10 % is below the n.º 1 maximum, so the statutory maximum prevails; above it, 10 % of turnover is the cap. -/
theorem volume_decide_maximo (t : Int) :
    maximoElevado quadroN1 none (some t) = max 500000000 (t * 10000 / 100000) := by
  simp only [maximoElevado, quadroN1, scaled]
  simp only [Int.max_def]
  repeat' split
  all_goals first | omega | rfl

/-- The literal reading can set a cap below the statutory maximum (small turnover, no benefit): the two readings differ. -/
theorem leituraLiteral_pode_baixar :
    maximoLeituraLiteral quadroN1 (some 100) (some 1000000) < quadroN1.maximo ∧
    maximoElevado quadroN1 (some 100) (some 1000000) = quadroN1.maximo := by decide

/-- The order-disobedience coima is lighter (n.º 2 d)) without the express warning, and heavier with it (n.º 1 ww)): both frames overlap
between 25 000 € and 2 500 000 €. -/
theorem quadros_sobrepoem : quadroN2.maximo < quadroN1.maximo ∧ quadroN1.minimo < quadroN2.maximo ∧ quadroN2.minimo < quadroN1.minimo := by
  decide

/-- With the warning the minimum doubles (25 000 € against 12 500 €). -/
theorem advertencia_dobra_minimo :
    (quadroIncumprimentoOrdem true).minimo = 2 * (quadroIncumprimentoOrdem false).minimo ∧
    (quadroIncumprimentoOrdem true).maximo = 2 * (quadroIncumprimentoOrdem false).maximo := by decide

/-! ## Art. 66-F: accessory sanctions -/

/-- Accessory sanctions of art. 66-F n.º 1 (besides those of the general regime of contraordenações). -/
inductive SancaoAcessoria where
  | apreensaoPerda            -- a)
  | interdicaoAtividade       -- b)
  | inibicaoFuncoes           -- c)
  | publicacaoSancao          -- d)
  | revogacaoAutorizacaoTerceiro -- e)
  | proibicaoNotificarSTS     -- f)
  deriving DecidableEq

/-- Source: DL 453/1999 [corpo] art. 66-F n.º 2 and n.º 3 (vigor 2025-01-11). Maximum duration in years, counted from the final conviction: five years for b), c) and f); ten
(double) if the offence was committed with intent and the defendant had a prior conviction for an offence of the same nature; none for the others. -/
def duracaoMaximaAnos (s : SancaoAcessoria) (dolosa reincidente : Bool) : Option Nat :=
  match s with
  | .interdicaoAtividade | .inibicaoFuncoes | .proibicaoNotificarSTS => some (if dolosa && reincidente then 10 else 5)
  | _ => none

/-- Source: DL 453/1999 [corpo] art. 66-F n.º 2 and n.º 3 (vigor 2025-01-11). A sanction of duration `anos` is within the limit. -/
def duracaoAdmissivel (s : SancaoAcessoria) (dolosa reincidente : Bool) (anos : Nat) : Bool :=
  match duracaoMaximaAnos s dolosa reincidente with
  | none => true
  | some m => anos ≤ m

/-- Source: DL 453/1999 [corpo] art. 66-F n.º 5 (vigor 2025-01-11). On applying the sanction of c) or e), the authority informs the entity that granted the authorisation or registered the
entry so it can execute the effects. -/
def deveComunicarAEntidadeConcedente : SancaoAcessoria → Bool
  | .inibicaoFuncoes | .revogacaoAutorizacaoTerceiro => true
  | _ => false

/-- Source: DL 453/1999 [corpo] art. 66-F n.º 4 (vigor 2025-01-11). The publication of d) may be in full or by extract, as the authority decides. -/
def publicacaoModoAdmissivel (_integra : Bool) : Bool := true

/-- Source: DL 453/1999 [corpo] art. 66-F n.º 1 (vigor 2025-01-11). The sanctions apply together with the coimas of art. 66-D to those responsible for any contraordenação (of this DL). -/
def sancaoAcessoriaAplicavel (condenadoPorContraordenacao : Bool) : Bool := condenadoPorContraordenacao

/-- Doubling: the limit with intent and a prior conviction is exactly twice the basic limit. -/
theorem duracao_dobra (s : SancaoAcessoria) (m : Nat) (h : duracaoMaximaAnos s false false = some m) :
    duracaoMaximaAnos s true true = some (2 * m) := by
  cases s <;> simp_all [duracaoMaximaAnos] <;> omega

/-- Either condition alone is not enough to double. -/
theorem duracao_sem_dobra_parcial (s : SancaoAcessoria) :
    duracaoMaximaAnos s true false = duracaoMaximaAnos s false false ∧ duracaoMaximaAnos s false true = duracaoMaximaAnos s false false := by
  cases s <;> simp [duracaoMaximaAnos]

/-- Sanctions a), d) and e) have no time limit of their own in the text. -/
theorem sem_limite_a_d_e :
    duracaoMaximaAnos .apreensaoPerda true true = none ∧ duracaoMaximaAnos .publicacaoSancao true true = none
    ∧ duracaoMaximaAnos .revogacaoAutorizacaoTerceiro true true = none := by decide

/-- A ten-year ban is accepted only for repeat, intentional offenders. -/
theorem dez_anos_so_reincidente_doloso :
    duracaoAdmissivel .inibicaoFuncoes true true 10 = true ∧ duracaoAdmissivel .inibicaoFuncoes true false 10 = false
    ∧ duracaoAdmissivel .inibicaoFuncoes false true 6 = false := by decide

/-! ## Art. 66-G: publication of decisions -/

/-- Source: DL 453/1999 [corpo] art. 66-G n.º 1 (vigor 1900-01-01). Once the period for judicial appeal has elapsed, decisions convicting for a breach of art. 66-D are published for five years after their publication,
even if appealed (with an express mention of the appeal). -/
def fimPublicacao (publicacao : Date) : Date := addMonths publicacao 60

/-- Source: DL 453/1999 [corpo] art. 66-G n.º 1 (vigor 1900-01-01). A conviction is published on `hoje` if the appeal period has elapsed, and `hoje` does not go beyond the five years. -/
def decisaoDeveEstarPublicada (prazoImpugnacaoDecorrido : Bool) (publicacao hoje : Date) : Bool :=
  prazoImpugnacaoDecorrido && hoje ≤ fimPublicacao publicacao

/-- Source: DL 453/1999 [corpo] art. 66-G n.º 2 (vigor 1900-01-01). Decisions for breach of this regime are published immediately after the offender is informed, for the periods of n.º 1, with at least the type and nature of the
infringement and the identity of the responsible person. -/
def conteudoPublicacaoMinimo (tipoNatureza identidadeResponsavel : Bool) : Bool := tipoNatureza && identidadeResponsavel

/-- Measures the authority may take under art. 66-G n.º 3. -/
inductive MedidaDivulgacao where
  | diferir | anonimato | naoPublicar
  deriving DecidableEq

/-- Source: DL 453/1999 [corpo] art. 66-G n.º 3 (vigor 1900-01-01). If publication would seriously affect financial markets, compromise an ongoing investigation or cause disproportionate harm, the authority may defer it,
publish it anonymously, or (c) not publish when it finds that the other two are insufficient to avoid compromising stability of markets, or that publication
is disproportionate for measures of lesser gravity. -/
def medidaAdmissivel (m : MedidaDivulgacao) (afetaGravementeMercados comprometeInvestigacao prejuizoDesproporcionado
    outrasInsuficientes desproporcionadaMenorGravidade : Bool) : Bool :=
  (afetaGravementeMercados || comprometeInvestigacao || prejuizoDesproporcionado) &&
  (match m with
   | .diferir => true
   | .anonimato => true
   | .naoPublicar => outrasInsuficientes || desproporcionadaMenorGravidade)

/-- Without one of the three risks, none of the measures is available: publication is mandatory. -/
theorem sem_risco_publica (m : MedidaDivulgacao) (x y : Bool) :
    medidaAdmissivel m false false false x y = false := by
  cases m <;> simp [medidaAdmissivel]

/-- Not publishing is the last resort: it needs more than the risk alone. -/
theorem naoPublicar_precisa_de_mais :
    medidaAdmissivel .naoPublicar true false false false false = false ∧ medidaAdmissivel .anonimato true false false false false = true := by
  decide

/-- Five years of publication from 2020-03-01 end on 2025-03-01. -/
theorem fimPublicacao_exemplo : fimPublicacao ⟨2020, 3, 1⟩ = ⟨2025, 3, 1⟩ := by decide

end Law.Acts.DL_453_1999.P001
