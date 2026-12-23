import Law.Common
import Law.Prazos.Counting

/-!
# Regime da Gestão de Ativos (DL 27/2023, annex): UCITS mergers, mergers and conversion of managers, cooperation

## Articles formalized
RGA 238 (application for a merger of UCITS), 239 (auditor's report), 240 (decision and authorisation), 246 (merger,
division and conversion of management companies), 261, 263, 264 and 265 (cooperation between supervisors).
`Law.Financeiro.GestaoAtivos` already holds the bare silence table (240 n.º 4: 20 days, tacit approval; 246 n.º 2:
60 days, none) and the chain of 241, 243 and 244; those are not repeated here.

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). The act says "dias" in some periods and "dias úteis" in others. Periods in
  "dias" take a parameter `c : Nat → Bool` saying which days count: `corridos` (all days) or `Cal.biz` (CPA 87 c),
  which suspends administrative periods on Saturdays, Sundays and holidays). Periods in "dias úteis" always use
  `Cal.biz`. The day of the triggering event is excluded. A minimum notice (263 n.º 8 a)) counts
  back from the day of the act, which is excluded, and the day of the notice counts. The transfer
  of an end falling on a day when the service is closed (CPA 87 f) is not applied; see
  `Law.Prazos.cpaEnd`.
* Periods in months or years end on the corresponding day (`Law.Prazos.addMonths`).
* 238 n.º 1: "OICVM envolvidos" are the merging funds and the receiving fund when it already exists; a fund created by
  the merger cannot be an applicant.
* 238 n.º 4 a): the text asks for Portuguese and, if the other authority does not approve it, also for English or another
  language. "aceite pela CMVM e pela referida autoridade" is read with "noutra língua", not with "inglês".
* 240 n.ºs 4 and 5: the 20 days run from the day the file is complete. The article does not say when the suspension ends;
  CVM 364.º-A n.º 2 c) (DL 486/1999), which covers CMVM procedures under other legislation, says it runs from the
  notification to the "completa resposta". A request made after the 20 days have ended suspends nothing.
* 240 n.º 2 a): two readings, see Findings.
* 246 n.º 3: the procedure of title II, chapter I replaces the 60 days of n.º 2, so the periods are those of 23 n.º 2 a)
  (three months, plus one by decision of the CMVM) or b) (30 days, small manager).
* 246 n.º 5 b) does not say when its 20 business days start; the receipt of the request is used (CPA 128 n.º 3).
* 265 n.º 1 a): "sem a notificação requerida" is read with the second case only (third-country AIF of an EU manager).
  `medidaA_leituras` gives the exact case in which reading it with both would differ.
* 265 n.º 5 does not say when the five years start, so the start is a parameter.

## Findings
* RGA 240 n.º 2 a), `notificacao_primeiro_ramo_inutil` and `notificacao_leituras_divergem`: the condition is that the
  receiving UCITS "ter sido objeto de notificação para efeitos de comercialização em todos os Estados-Membros em que o
  organismo incorporado está autorizado ou ter sido objeto de notificação para a respetiva comercialização". Read
  literally, both alternatives have the receiving UCITS as subject, and the second names no Member State, so one
  notification anywhere is enough and the first, stricter alternative decides nothing. The reading that gives both
  halves a function is "in all Member States where the merging UCITS is authorised or has been notified". The finding
  depends on taking the second "ter sido" as an alternative condition on the receiving UCITS, as the grammar suggests.

## Left out
The weighing of the merger's impact (238 n.ºs 3 and 5 a), of management resources (240 n.º 8, last part) and of systemic
risk (263 n.º 1), which are judgments and enter as `Bool` inputs where a rule depends on them; the contents of section 3
of annex IX (information to participants, RGA 241); the general duties to cooperate or inform with no condition
(261 n.º 7, 264 n.º 1, 265 n.ºs 3 and 4).
-/

namespace Law.Acts.DL_27_2023.P003

open Law.Prazos (addC addC_ge addC_all addMonths six_months_span Cal)

/-- Counting of every calendar day. -/
def corridos : Nat → Bool := fun _ => true

/-- A day `d` falls within `n` days, of the kind `c`, after the event on day `s`. -/
def noPrazo (c : Nat → Bool) (s n d : Nat) : Bool := decide (s ≤ d) && decide (d ≤ addC c s n)

/-! ## Art. 238 — application for authorisation of a merger of UCITS -/

inductive Estado
  | portugal
  | outro (n : Nat)
  deriving DecidableEq, Repr

structure Oicvm where
  id : Nat
  /-- Member State where the fund is authorised (for a fund to be created, where it will be constituted). -/
  estado : Estado
  deriving DecidableEq, Repr

/-- A merger. `transfronteirica` is the qualification of art. 235 c); `incorporanteNovo` says that the receiving fund is
created by the merger. -/
structure Fusao where
  transfronteirica : Bool
  incorporados : List Oicvm
  incorporante : Oicvm
  incorporanteNovo : Bool

/-- The funds involved that exist when the application is made. -/
def Fusao.envolvidos (f : Fusao) : List Oicvm :=
  f.incorporados ++ (if f.incorporanteNovo then [] else [f.incorporante])

def emPortugal (o : Oicvm) : Bool := o.estado == .portugal

/-- Source: DL 27/2023 [anexo] art. 238 n.º 1 (vigor 1900-01-01). Who submits the application: all the UCITS involved or,
in a cross-border merger, only the merging UCITS authorised in Portugal. -/
def requerentes (f : Fusao) : List Oicvm :=
  if f.transfronteirica then f.incorporados.filter emPortugal else f.envolvidos

/-- The CMVM is the authority for the merger (art. 236 n.º 2): national mergers, and cross-border mergers in which one of
the merging UCITS was authorised in Portugal. -/
def cmvmCompetente (f : Fusao) : Bool := !f.transfronteirica || f.incorporados.any emPortugal

/-- Items of annex IX, section 1. -/
inductive ElementoPedido
  | projetoAprovado | prospetoEInformacaoFundamental | declaracaoDeCadaDepositario | informacaoAosParticipantes
  | elementosDeConstituicao
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 238 n.º 1 (vigor 1900-01-01). Items the application must contain (annex IX, section 1,
a) to e)); the constitution documents only when the merger creates a new UCITS in Portugal. -/
def elementosExigidos (f : Fusao) : List ElementoPedido :=
  [.projetoAprovado, .prospetoEInformacaoFundamental, .declaracaoDeCadaDepositario, .informacaoAosParticipantes] ++
    (if f.incorporanteNovo && emPortugal f.incorporante then [.elementosDeConstituicao] else [])

def pedidoCompleto (f : Fusao) (junto : ElementoPedido → Bool) : Bool := (elementosExigidos f).all junto

/-- Items of annex IX, section 2. -/
inductive ElementoProjeto
  | tipoEOicvmEnvolvidos | contextoEFundamentacao | repercussoesParaParticipantes | criteriosDeAvaliacao
  | metodoDosTermosDeTroca | dataPrevistaDeEfeitos | normasDeTransferenciaETroca
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 238 n.º 2 (vigor 1900-01-01). The merger plan is drawn up jointly by the UCITS involved
and has at least the items of annex IX, section 2, a) to g). -/
def projetoConforme (elaboradoEmConjunto : Bool) (contem : ElementoProjeto → Bool) : Bool :=
  elaboradoEmConjunto &&
    [ElementoProjeto.tipoEOicvmEnvolvidos, .contextoEFundamentacao, .repercussoesParaParticipantes,
     .criteriosDeAvaliacao, .metodoDosTermosDeTroca, .dataPrevistaDeEfeitos, .normasDeTransferenciaETroca].all contem

inductive Lingua
  | portugues | ingles
  | outra (aceitePelaCMVM aceitePelaOutraAutoridade : Bool)
  deriving DecidableEq

def segundaLinguaValida : Lingua → Bool
  | .portugues => false
  | .ingles => true
  | .outra a b => a && b

/-- Source: DL 27/2023 [anexo] art. 238 n.º 4 a) (vigor 1900-01-01). Languages of the application in a cross-border merger:
Portuguese and, when the competent authority of another Member State involved does not approve it, also English or another
language accepted by both authorities. (Art. 241 n.º 7 separately requires Portuguese for information to new
participants and investors when a UCITS involved is marketed in Portugal.) -/
def linguasConformes (versoes : List Lingua) (outraAutoridadeAprovaPortugues : Bool) : Bool :=
  decide (Lingua.portugues ∈ versoes) && (outraAutoridadeAprovaPortugues || versoes.any segundaLinguaValida)

/-- Source: DL 27/2023 [anexo] art. 238 n.º 4 b) (vigor 1900-01-01). To whom the CMVM sends copies of the application as
soon as the file is complete: in a cross-border merger, the authority of the home Member State of the receiving UCITS. -/
def copiasDevidasA (f : Fusao) (processoCompleto : Bool) : Option Estado :=
  if f.transfronteirica && processoCompleto then some f.incorporante.estado else none

/-- Source: DL 27/2023 [anexo] art. 238 n.º 5 (vigor 1900-01-01). When the CMVM acts only as authority of the receiving
UCITS: cross-border merger, receiving UCITS constituted or to be constituted in Portugal, CMVM not competent to authorise.
It then assesses whether the information given to the participants of the receiving UCITS is sufficient (a). -/
def cmvmSoDoIncorporante (f : Fusao) : Bool :=
  f.transfronteirica && emPortugal f.incorporante && !cmvmCompetente f

/-- Source: DL 27/2023 [anexo] art. 238 n.º 5 b) (vigor 1900-01-01). The CMVM may ask the receiving UCITS to change the
information to its participants: in writing, within 15 days of receiving the copies of the complete information, and
informing the authorities of the home Member States of the merging UCITS. -/
def pedidoDeAlteracaoRegular (c : Nat → Bool) (f : Fusao) (rececaoDasCopias dia : Nat)
    (porEscrito informouAutoridadesDosIncorporados : Bool) : Bool :=
  cmvmSoDoIncorporante f && porEscrito && informouAutoridadesDosIncorporados && noPrazo c rececaoDasCopias 15 dia

/-- Source: DL 27/2023 [anexo] art. 238 n.º 5 c) (vigor 1900-01-01). Last day for the CMVM to tell the authorities of the
merging UCITS whether the new version is sufficient: 20 days from receipt of the copies of the changed information. -/
def limitePronunciaNovaVersao (c : Nat → Bool) (rececaoDasInformacoesModificadas : Nat) : Nat :=
  addC c rececaoDasInformacoesModificadas 20

/-- Source: DL 27/2023 [anexo] art. 238 n.º 6 (vigor 1900-01-01). Valuation: for each type of asset or liability, every UCITS
involved uses the criterion set in the constitutive documents of the UCITS resulting from the merger. -/
def avaliacaoConforme {Tipo Criterio : Type} (f : Fusao) (usado : Oicvm → Tipo → Criterio)
    (documentosDoResultante : Tipo → Criterio) : Prop :=
  ∀ o ∈ f.envolvidos, ∀ t, usado o t = documentosDoResultante t

/-- In a cross-border merger, art. 238 n.º 1 finds an applicant exactly when the CMVM is the competent authority under
art. 236 n.º 2. -/
theorem requerente_sse_cmvm_competente (f : Fusao) (h : f.transfronteirica = true) :
    requerentes f ≠ [] ↔ cmvmCompetente f = true := by
  simp [requerentes, cmvmCompetente, h]

/-- A cross-border merger with at least one fund in Portugal puts the CMVM in exactly one of the two roles: authority for
the merger, or authority of the receiving UCITS under n.º 5. -/
theorem cmvm_um_so_papel (f : Fusao) (h : f.transfronteirica = true)
    (hp : f.incorporados.any emPortugal = true ∨ emPortugal f.incorporante = true) :
    cmvmCompetente f ≠ cmvmSoDoIncorporante f := by
  cases h1 : f.incorporados.any emPortugal <;> cases h2 : emPortugal f.incorporante <;>
    simp_all [cmvmCompetente, cmvmSoDoIncorporante]

/-! ## Art. 239 — auditor's report -/

inductive ObjetoValidacao
  | criteriosDoAtivo | criteriosDoPassivo | pagamentoEmDinheiro | metodoDaRelacaoDeTroca | relacaoDeTrocaEfetiva
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 239 n.º 1 (vigor 1900-01-01). What the management company submits to validation by a
report of any one of the auditors of the UCITS involved. Liabilities and the cash payment per unit only where applicable. -/
def objetosAValidar (avaliaPassivo pagaEmDinheiro : Bool) : List ObjetoValidacao :=
  [.criteriosDoAtivo] ++ (if avaliaPassivo then [.criteriosDoPassivo] else []) ++
  (if pagaEmDinheiro then [.pagamentoEmDinheiro] else []) ++ [.metodoDaRelacaoDeTroca, .relacaoDeTrocaEfetiva]

def validacaoConforme (avaliaPassivo pagaEmDinheiro : Bool) (auditor : Nat) (auditoresDosEnvolvidos : List Nat)
    (validado : ObjetoValidacao → Bool) : Bool :=
  decide (auditor ∈ auditoresDosEnvolvidos) && (objetosAValidar avaliaPassivo pagaEmDinheiro).all validado

inductive DestinatarioRelatorio
  | participante | cmvm | outraAutoridadeCompetente
  deriving DecidableEq

inductive Disponibilizacao
  /-- On request, free of charge. -/
  | aPedidoGratuita
  /-- On request. -/
  | aPedido
  /-- Without request, up to the day given. -/
  | ate (dia : Nat)
  | naoDevida
  deriving DecidableEq

/-- Source: DL 27/2023 [anexo] art. 239 n.º 2 (vigor 1900-01-01). To whom the report is made available: participants, free
and on request; the CMVM, within five days after the date the merger takes effect; in cross-border mergers, the other
competent authorities involved, on request. -/
def disponibilizacaoRelatorio (c : Nat → Bool) (transfronteirica : Bool) (producaoDeEfeitos : Nat) :
    DestinatarioRelatorio → Disponibilizacao
  | .participante => .aPedidoGratuita
  | .cmvm => .ate (addC c producaoDeEfeitos 5)
  | .outraAutoridadeCompetente => if transfronteirica then .aPedido else .naoDevida

/-- The exchange ratio validated under n.º 1 c) is the one "determinada na data de cálculo dos termos de troca", so a
report covering it is not earlier than that date (`hr`). The right to redeem ends five business days before the same date
(art. 243 n.º 2, `hf`), counted back from it. Under every calendar, then, participants cannot have
the validation of the actual ratio until at least five days after their right to leave has ended. -/
theorem relatorio_posterior_ao_resgate (C : Cal) (fimDoDireito calculo relatorio : Nat)
    (hf : addC C.biz (fimDoDireito - 1) 5 < calculo) (hr : calculo ≤ relatorio) :
    fimDoDireito + 5 ≤ relatorio := by
  have := addC_ge C.biz (fimDoDireito - 1) 5
  omega

/-! ## Art. 240 — decision and authorisation -/

/-- Where the merging and receiving UCITS stand in each Member State. -/
structure Comercializacao where
  /-- Member States where the merging UCITS is authorised. -/
  incorporadoAutorizado : List Estado
  /-- Member States where the merging UCITS was notified for marketing. -/
  incorporadoNotificado : List Estado
  /-- Home Member State of the receiving UCITS, where it needs no notification to be marketed. -/
  origemIncorporante : Estado
  /-- Member States where the receiving UCITS was notified for marketing. -/
  incorporanteNotificado : List Estado

/-- The receiving UCITS may be marketed in `e`: home Member State or prior notification. -/
def Comercializacao.cobre (x : Comercializacao) (e : Estado) : Bool :=
  e == x.origemIncorporante || decide (e ∈ x.incorporanteNotificado)

/-- First alternative of n.º 2 a): notified in all Member States where the merging UCITS is authorised. -/
def Comercializacao.primeiroRamo (x : Comercializacao) : Bool := x.incorporadoAutorizado.all x.cobre

/-- Source: DL 27/2023 [anexo] art. 240 n.º 2 a) (vigor 1900-01-01). Literal reading: the receiving UCITS was notified in all
Member States where the merging UCITS is authorised, or was notified for its marketing (no Member State is named). -/
def notificacaoLiteral (x : Comercializacao) : Bool := x.primeiroRamo || !x.incorporanteNotificado.isEmpty

/-- Source: DL 27/2023 [anexo] art. 240 n.º 2 a) (vigor 1900-01-01). Reading in which both halves work: the receiving UCITS was
notified in every Member State where the merging UCITS is authorised or was itself notified for marketing. -/
def notificacaoCoerente (x : Comercializacao) : Bool :=
  (x.incorporadoAutorizado ++ x.incorporadoNotificado).all x.cobre

/-- FINDING (literal reading). When the merging UCITS is authorised in some Member State other than the home of the
receiving UCITS, the first alternative decides nothing: the condition is just "notified somewhere". -/
theorem notificacao_primeiro_ramo_inutil (x : Comercializacao) (e : Estado)
    (he : e ∈ x.incorporadoAutorizado) (hh : e ≠ x.origemIncorporante) :
    notificacaoLiteral x = !x.incorporanteNotificado.isEmpty := by
  unfold notificacaoLiteral
  cases hr : x.primeiroRamo
  · simp
  · have := List.all_eq_true.mp hr e he
    simp [Comercializacao.cobre, hh] at this
    cases hn : x.incorporanteNotificado <;> simp_all

/-- FINDING. A Portuguese fund absorbed by a fund of State 1 that was notified only in State 2: the literal condition is
met, although the receiving fund cannot be marketed in Portugal, where the participants of the merging fund are. -/
theorem notificacao_leituras_divergem :
    let x : Comercializacao := ⟨[.portugal], [], .outro 1, [.outro 2]⟩
    notificacaoLiteral x = true ∧ notificacaoCoerente x = false := by decide

/-- The coherent reading is the stricter one whenever the merging UCITS is authorised somewhere. -/
theorem notificacao_coerente_implica_literal (x : Comercializacao) (h : notificacaoCoerente x = true) :
    notificacaoLiteral x = true := by
  have h' := List.all_eq_true.mp h
  have h1 : x.primeiroRamo = true :=
    List.all_eq_true.mpr fun e he => h' e (List.mem_append_left _ he)
  simp [notificacaoLiteral, h1]

inductive ApreciacaoOutraAutoridade
  | identica | contraria | semComunicacao
  deriving DecidableEq

/-- Source: DL 27/2023 [anexo] art. 240 n.º 2 b) (vigor 1900-01-01). The information to participants is sufficient for the
CMVM, and the authority of the home Member State of the receiving UCITS agreed or sent no communication to the contrary. -/
def informacaoSuficiente (suficienteParaCMVM : Bool) (outra : ApreciacaoOutraAutoridade) : Bool :=
  suficienteParaCMVM && outra != .contraria

/-- Source: DL 27/2023 [anexo] art. 240 n.ºs 1 and 2 (vigor 1900-01-01). When the CMVM authorises: all the requirements of the
chapter are met and, in a cross-border merger, also a) (`notificacao`, under either reading) and b). -/
def autoriza (f : Fusao) (requisitosDoCapitulo notificacao suficienteParaCMVM : Bool)
    (outra : ApreciacaoOutraAutoridade) : Bool :=
  requisitosDoCapitulo && (!f.transfronteirica || (notificacao && informacaoSuficiente suficienteParaCMVM outra))

/-- Source: DL 27/2023 [anexo] art. 240 n.º 3 (vigor 1900-01-01). The CMVM, if it finds the application incomplete, asks for the
missing items or clarifications within 10 days of receiving the application. -/
def pedidoDeElementosTempestivo (c : Nat → Bool) (rececaoDoPedido dia : Nat) : Bool := noPrazo c rececaoDoPedido 10 dia

/-- Number of days of the kind `c` after `s` and up to `e`. -/
def contados (c : Nat → Bool) (s e : Nat) : Nat := ((List.range (e - s)).filter fun i => c (s + 1 + i)).length

/-- A request under n.º 3: day of its notification and day of the complete answer. -/
structure PedidoDeElementos where
  notificacao : Nat
  resposta : Nat

/-- Source: DL 27/2023 [anexo] art. 240 n.ºs 4 and 5 (vigor 1900-01-01). Last day for the CMVM to notify its decision: 20 days
from the day all the items of art. 238 were presented (`completo`), suspended between the notification of a request under
n.º 3 and the complete answer. The days already counted at the notification are kept. -/
def limiteDecisao (c : Nat → Bool) (completo : Nat) : Option PedidoDeElementos → Nat
  | none => addC c completo 20
  | some p =>
    if addC c completo 20 < p.notificacao then addC c completo 20
    else addC c (max completo p.resposta) (20 - contados c completo p.notificacao)

/-- Source: DL 27/2023 [anexo] art. 240 n.º 4 a) and b) (vigor 1900-01-01). Who is notified of the decision: the applicant
UCITS and, in a cross-border merger, the authority of the home Member State of the receiving UCITS. -/
def notificadosDaDecisao (f : Fusao) : List Oicvm × Option Estado :=
  (requerentes f, if f.transfronteirica then some f.incorporante.estado else none)

inductive EstadoDoPedido
  | pendente | autorizado | recusado | deferidoTacitamente
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 240 n.º 6 (vigor 1900-01-01). State of the application on day `hoje`: the decision notified
within the period of n.º 4 (`limite`) holds; with none, the application is deemed granted once the period has passed. -/
def estadoDoPedido (limite : Nat) (decisao : Option (Nat × Bool)) (hoje : Nat) : EstadoDoPedido :=
  match decisao with
  | some (dia, favoravel) =>
    if dia ≤ limite then
      if dia ≤ hoje then (if favoravel then .autorizado else .recusado) else .pendente
    else if limite < hoje then .deferidoTacitamente else .pendente
  | none => if limite < hoje then .deferidoTacitamente else .pendente

/-- Source: DL 27/2023 [anexo] art. 240 n.º 7 (vigor 1900-01-01). Exemption from the investment limits of annex VI: merger that
creates a new UCITS, receiving fund authorised in Portugal, six months from the date of authorisation of the merger. -/
def dispensadoDoAnexoVI (f : Fusao) (autorizacao hoje : Date) : Bool :=
  f.incorporanteNovo && emPortugal f.incorporante && decide (autorizacao ≤ hoje) &&
    decide (hoje ≤ addMonths autorizacao 6)

inductive EfeitoAdicional
  | constituicaoDoNovoOicvm | aprovacaoDasAlteracoesDosDocumentos
  deriving DecidableEq

/-- Source: DL 27/2023 [anexo] art. 240 n.º 8 (vigor 1900-01-01). What the authorisation also covers when the receiving UCITS is
constituted in Portugal: the constitution of the new UCITS, or the changes to the constitutive documents of the existing
one. Nothing more when it is constituted elsewhere. -/
def efeitoAdicional (f : Fusao) : Option EfeitoAdicional :=
  if emPortugal f.incorporante then
    some (if f.incorporanteNovo then .constituicaoDoNovoOicvm else .aprovacaoDasAlteracoesDosDocumentos)
  else none

/-- Source: DL 27/2023 [anexo] art. 240 n.º 9 (vigor 1900-01-01). The CMVM decides in close cooperation with the authorities of
other Member States when they are also competent to authorise the merger. -/
def decideEmColaboracao (outrasAutoridadesCompetentes : List Estado) : Bool := !outrasAutoridadesCompetentes.isEmpty

/-- n.º 5 has no effect when the application really was incomplete: the 20 days of n.º 4 only start once the file is
complete, so a request notified before that, and answered by then, finds no running period to suspend. The suspension
matters only for a file that was already complete when the CMVM asked. -/
theorem suspensao_inutil_se_incompleto (c : Nat → Bool) (completo : Nat) (p : PedidoDeElementos)
    (hn : p.notificacao ≤ completo) (hr : p.resposta ≤ completo) :
    limiteDecisao c completo (some p) = limiteDecisao c completo none := by
  have h1 := addC_ge c completo 20
  have h2 : ¬ addC c completo 20 < p.notificacao := by omega
  have h3 : p.notificacao - completo = 0 := by omega
  simp [limiteDecisao, h2, contados, h3, Nat.max_eq_left hr]

theorem contados_corridos (s e : Nat) : contados corridos s e = e - s := by
  simp only [contados, corridos]
  rw [List.filter_eq_self.mpr (fun _ _ => rfl)]
  simp

/-- Application complete from the start, counting all days: a request made within the 10 days of n.º 3 moves the end of the
period by exactly the time taken to answer, and at least 10 days remain after the answer. -/
theorem suspensao_dias_corridos (completo : Nat) (p : PedidoDeElementos)
    (hn : pedidoDeElementosTempestivo corridos completo p.notificacao = true) (hr : p.notificacao ≤ p.resposta) :
    limiteDecisao corridos completo (some p) = completo + 20 + (p.resposta - p.notificacao) ∧
      p.resposta + 10 ≤ limiteDecisao corridos completo (some p) := by
  have ha : ∀ s k, addC corridos s k = s + k := addC_all
  simp [pedidoDeElementosTempestivo, noPrazo, ha] at hn
  have h2 : ¬ completo + 20 < p.notificacao := by omega
  simp only [limiteDecisao, ha, contados_corridos, h2, if_false]
  omega

/-- The six months of n.º 7 run from the authorisation, but the merger may take effect up to 90 days after its
notification (art. 244 n.º 4 a). With both acts on the same day and counting all days, between 91 and 184 days of the
exemption are left when the merger takes effect. -/
theorem dispensa_restante (autorizacao : Date) (hv : autorizacao.valid = true) (hy : 1 ≤ autorizacao.y) (efeitos : Nat)
    (h0 : autorizacao.toDays ≤ efeitos) (h : efeitos ≤ addC corridos autorizacao.toDays 90) :
    91 ≤ (addMonths autorizacao 6).toDays - efeitos ∧ (addMonths autorizacao 6).toDays - efeitos ≤ 184 := by
  have ha : addC corridos autorizacao.toDays 90 = autorizacao.toDays + 90 := addC_all _ _
  have := six_months_span autorizacao hv hy
  omega

/-- Art. 182 n.º 3 lets any UCITS exceed the limits of sections 1 and 2 of annex VI in its first six months of activity. If
activity starts four or more days after the authorisation of the merger, that period ends later than the one of n.º 7,
which then adds something of its own only for section 3 of the annex. -/
theorem dispensa_acaba_antes_do_art182 (autorizacao inicio : Date) (hv : autorizacao.valid = true)
    (hy : 1 ≤ autorizacao.y) (hv' : inicio.valid = true) (hy' : 1 ≤ inicio.y)
    (h : autorizacao.toDays + 4 ≤ inicio.toDays) :
    (addMonths autorizacao 6).toDays < (addMonths inicio 6).toDays := by
  have := six_months_span autorizacao hv hy
  have := six_months_span inicio hv' hy'
  omega

/-! ## Art. 246 — merger, division and conversion of management companies -/

/-- A statutory period, with the unit the act uses. -/
inductive Prazo
  | dias (n : Nat)
  | diasUteis (n : Nat)
  /-- Months, with a possible extension by decision of the CMVM. -/
  | meses (n prorrogacao : Nat)
  deriving DecidableEq, Repr

/-- Effect of the operation on the number of management companies. -/
inductive ResultadoOperacao
  | semNovaSociedade
  | novaSociedade (pequenaDimensao : Bool)
  deriving DecidableEq

/-- Source: DL 27/2023 [anexo] art. 246 n.ºs 1, 2 and 3 (vigor 1900-01-01). A merger or division involving the management
company needs prior authorisation of the CMVM. The decision is notified within 60 days of receiving the complete
application; when a new management company is created, the authorisation procedure of title II, chapter I applies instead
(art. 23 n.º 2 a): three months, plus one; b): 30 days for a small manager). -/
def prazoFusaoCisaoSG : ResultadoOperacao → Prazo
  | .semNovaSociedade => .dias 60
  | .novaSociedade false => .meses 3 1
  | .novaSociedade true => .dias 30

/-- The two types of management company of art. 6 n.º 1. -/
inductive TipoSG
  | sociedadeGestoraDeOIC | sociedadeDeCapitalDeRisco
  deriving DecidableEq, Repr

inductive ViaConversao
  | comunicacaoPrevia | autorizacao
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 246 n.º 4 a) and b) (vigor 1900-01-01). Conversion into another type of management company
(`none` if the type does not change): prior communication when the activities carried on before and those to be carried on
after are all permitted to both types; authorisation in the other cases. `permitida` is given by the rest of the act. -/
def viaConversao {Atividade : Type} (permitida : TipoSG → Atividade → Bool) (de para : TipoSG)
    (desenvolvidas aDesenvolver : List Atividade) : Option ViaConversao :=
  if de = para then none
  else if (desenvolvidas ++ aDesenvolver).all fun a => permitida de a && permitida para a then some .comunicacaoPrevia
  else some .autorizacao

/-- Source: DL 27/2023 [anexo] art. 246 n.º 4 (vigor 1900-01-01). Opening words ("Sem prejuízo …"): the conversion does not
replace the application to widen the authorisation (26 n.º 1 a) nor the authorisation as a large manager (32 n.º 4). -/
def atosAdicionais (ampliaAmbitoDaAutorizacao passaDePequenaAGrande : Bool) : List String :=
  (if ampliaAmbitoDaAutorizacao then ["26.1 a) pedido de ampliação"] else []) ++
  (if passaDePequenaAGrande then ["32.4 autorização como sociedade de grande dimensão"] else [])

/-- Source: DL 27/2023 [anexo] art. 246 n.º 5 a) (vigor 1900-01-01). Opposition of the CMVM to a communicated conversion: within
20 business days of receiving the communication. -/
def oposicaoTempestiva (C : Cal) (rececaoDaComunicacao dia : Nat) : Bool := noPrazo C.biz rececaoDaComunicacao 20 dia

/-- The communicated conversion can no longer be opposed on day `hoje`: the period has passed without timely opposition. -/
def conversaoSemOposicao (C : Cal) (rececaoDaComunicacao : Nat) (oposicao : Option Nat) (hoje : Nat) : Bool :=
  decide (addC C.biz rececaoDaComunicacao 20 < hoje) &&
    !(oposicao.any (oposicaoTempestiva C rececaoDaComunicacao))

/-- Source: DL 27/2023 [anexo] art. 246 n.º 5 b) (vigor 1900-01-01). Last day to notify the decision on a conversion subject to
authorisation: 20 business days. The text gives no starting point; the receipt of the request is used. -/
def limiteDecisaoConversao (C : Cal) (rececaoDoPedido : Nat) : Nat := addC C.biz rececaoDoPedido 20

/-! ## Art. 261 — cooperation in the supervision of entities authorised in Portugal -/

inductive ContextoDoPedido
  | constituicaoDeOicvmNoutroEM | gestaoDeOicvmJaConstituido | outro
  deriving DecidableEq

/-- Source: DL 27/2023 [anexo] art. 261 n.º 1 (vigor 1900-01-01). Last day for the CMVM to send the clarifications asked by the
authority of the home Member State of the UCITS about the application or the scope of the manager's authorisation: 10 days
from receipt of the request, in the two contexts listed. -/
def limiteEsclarecimentos (c : Nat → Bool) (contexto : ContextoDoPedido) (rececao : Nat) : Option Nat :=
  if contexto = .outro then none else some (addC c rececao 10)

/-- Management companies whose cross-border activity is covered by n.ºs 2, 3 and 6. -/
inductive GestoraTransfronteirica
  | autorizadaEmPortugal | paisTerceiroAutorizadaEmPortugal | autorizadaNoutroEM
  deriving DecidableEq

/-- Source: DL 27/2023 [anexo] art. 261 n.ºs 2, 3 and 6 (vigor 1900-01-01). The CMVM must take measures as soon as possible, and
communicate them to the host authorities, when those authorities report a refusal to give information due or a continued
breach. This also holds for a third-country manager authorised in Portugal (n.º 6). -/
def medidasDevidas (g : GestoraTransfronteirica) (recusaDeInformacao incumprimentoContinuado : Bool) : Bool :=
  g != .autorizadaNoutroEM && (recusaDeInformacao || incumprimentoContinuado)

/-- Source: DL 27/2023 [anexo] art. 261 n.º 4 (vigor 1900-01-01). The authorisation of a manager that manages a UCITS authorised
in another Member State is revoked only after consulting the authorities of the UCITS's home Member State. -/
def revogacaoPrecedidaDeConsulta (gereOicvmDeOutroEM consultouAutoridadeDeOrigem : Bool) : Bool :=
  !gereOicvmDeOutroEM || consultouAutoridadeDeOrigem

/-- Source: DL 27/2023 [anexo] art. 261 n.º 5 (vigor 1900-01-01). Immediate notification of the UCITS's home authority: facts
able to affect materially the manager's capacity towards the UCITS, or a breach of any requirement of the act. -/
def notificacaoImediata (factoAfetaMaterialmenteCapacidade incumpreRequisito : Bool) : Bool :=
  factoAfetaMaterialmenteCapacidade || incumpreRequisito

/-! ## Art. 263 — cooperation in the assessment of risks (leverage) -/

inductive Entidade
  | bancoDePortugal | cers | esma
  | autoridadesInteressadas | autoridadesDiretamenteInteressadas | autoridadesDeOrigemDoOIA
  deriving DecidableEq

inductive Informacao
  /-- Information given by AIF managers and in the authorisation procedure (n.º 2). -/
  | prestadaPelasGestoras
  /-- Whether a manager or AIF may be an important source of counterparty risk (n.º 3). -/
  | fonteDeRiscoDeContraparte
  /-- Information needed for the assessment, with an opinion on the need for restrictions (n.º 6). -/
  | paraAvaliacaoComParecer
  /-- Restrictions imposed under n.º 5 (n.º 7). -/
  | restricoesImpostas
  deriving DecidableEq

/-- Source: DL 27/2023 [anexo] art. 263 n.ºs 2, 3, 6 and 7 (vigor 1900-01-01). To whom the CMVM sends each kind of information. -/
def destinatarios : Informacao → List Entidade
  | .prestadaPelasGestoras => [.cers, .esma, .autoridadesInteressadas]
  | .fonteDeRiscoDeContraparte => [.autoridadesDiretamenteInteressadas]
  | .paraAvaliacaoComParecer => [.bancoDePortugal]
  | .restricoesImpostas => [.esma, .cers, .autoridadesDeOrigemDoOIA]

/-- An AIF with the leverage limit set by its manager (milli-percent), its leverage over time, and whether the manager showed
that the limit is reasonable. -/
structure OiaAlavancado where
  limite : Nat
  alavancagem : Nat → Nat
  limiteRazoavel : Bool

/-- Source: DL 27/2023 [anexo] art. 263 n.º 4 (vigor 1900-01-01). The manager shows, for each AIF it manages, that the leverage
limit is reasonable and that it is complied with at every moment. -/
def alavancagemDemonstrada (oias : List OiaAlavancado) : Prop :=
  ∀ o ∈ oias, o.limiteRazoavel = true ∧ ∀ t, o.alavancagem t ≤ o.limite

/-- Source: DL 27/2023 [anexo] art. 263 n.º 5 (vigor 1900-01-01). Leverage allowed once the CMVM acts: when it finds a limit
necessary for the integrity and stability of the financial system, its limit applies on top of the manager's own. -/
def alavancagemMaxima (limiteDaGestora limiteDaCMVM : Nat) (necessarioParaEstabilidade : Bool) : Nat :=
  if necessarioParaEstabilidade then min limiteDaGestora limiteDaCMVM else limiteDaGestora

/-- Notification of restrictions to ESMA, the ESRB and the home authorities of the AIF. -/
structure NotificacaoRestricao where
  dia : Nat
  /-- Day on which the measure is meant to take effect or to be renewed. -/
  efeitosOuRenovacao : Nat
  elementosDaMedida : Bool
  fundamentos : Bool
  indicaDataDeInicio : Bool

/-- The notification is made at least 10 days before the measure takes effect or is renewed, counted
back from that day («com, pelo menos, 10 dias de antecedência em relação à data»), save in
exceptional circumstances, and contains the measure, its grounds and its start date. The exception
covers only the advance notice, not the content.

Source: DL 27/2023 [anexo] art. 263 n.º 8 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def notificacaoRegular (c : Nat → Bool) (circunstanciasExcecionais : Bool) (n : NotificacaoRestricao) : Bool :=
  (circunstanciasExcecionais || decide (addC c (n.dia - 1) 10 < n.efeitosOuRenovacao)) &&
    n.elementosDaMedida && n.fundamentos && n.indicaDataDeInicio

/-- In business days, a notification on Sunday 15 March 2026 is too late for a measure of Friday the
27th; one on Friday the 13th is not. -/
example :
    let notificada : Date → NotificacaoRestricao := fun dia =>
      ⟨dia.toDays, Date.toDays ⟨2026, 3, 27⟩, true, true, true⟩
    notificacaoRegular Law.Prazos.pt.biz false (notificada ⟨2026, 3, 15⟩) = false ∧
    notificacaoRegular Law.Prazos.pt.biz false (notificada ⟨2026, 3, 13⟩) = true := by
  decide +kernel

/-- Source: DL 27/2023 [anexo] art. 263 n.º 9 (vigor 1900-01-01). The CMVM must inform ESMA, giving reasons and asking for prior
notice of any publication of them, when it proposes or adopts measures contrary to ESMA's opinion. -/
def deveJustificarPeranteESMA (propoeOuAdotaMedida contrariaAoParecer : Bool) : Bool :=
  propoeOuAdotaMedida && contrariaAoParecer

/-! ## Art. 264 — third-country managers of AIFs -/

inductive PosicaoSobreOrientacao
  | cumpre | tencionaCumprir | naoTencionaCumprir
  deriving DecidableEq

/-- Source: DL 27/2023 [anexo] art. 264 n.º 2 (vigor 1900-01-01). Answer to an ESMA guideline or recommendation: within two months
of its issue, the CMVM confirms whether it complies or, if not, whether it intends to; non-compliance must be justified. -/
def confirmacaoRegular (emissao dia : Date) (posicao : PosicaoSobreOrientacao) (justificada : Bool) : Bool :=
  decide (emissao ≤ dia) && decide (dia ≤ addMonths emissao 2) && (posicao == .cumpre || justificada)

inductive DocumentoPaisTerceiro
  /-- Relevant cooperation agreement with a third-country supervisor (n.º 3). -/
  | acordoDeCooperacao
  /-- Information on AIFs received from third-country supervisors under such agreements (n.º 4). -/
  | informacaoRecebidaAoAbrigoDeAcordo
  /-- Information under art. 258 n.º 2 or art. 259 n.º 3, where applicable (n.º 4). -/
  | informacaoDosArts258e259
  | outro
  deriving DecidableEq

/-- Source: DL 27/2023 [anexo] art. 264 n.ºs 3 and 4 (vigor 1900-01-01). Member States whose authorities receive the document: the
host Member States of the management company concerned. -/
def transmissaoDevidaA (d : DocumentoPaisTerceiro) (acolhimento : List Estado) : List Estado :=
  if d = .outro then [] else acolhimento

/-- Source: DL 27/2023 [anexo] art. 264 n.º 5 (vigor 1900-01-01). The CMVM may refer to ESMA a cooperation agreement between
third-country supervisors and the authorities of the manager's Member State of reference that it finds contrary to EU rules. -/
def podeSubmeterAcordoAESMA (celebradoPeloEMDeReferencia cumpreRegulamentacaoUE : Bool) : Bool :=
  celebradoPeloEMDeReferencia && !cumpreRegulamentacaoUE

/-! ## Art. 265 — cooperation and exchange of information -/

inductive SedeGestora
  | portugal | outroEM | paisTerceiro
  deriving DecidableEq

/-- Facts for a request of ESMA under n.º 1. `notificado` refers to the notification required by arts. 154, 155 and 158. -/
structure SituacaoOIA where
  gestora : SedeGestora
  gestoraAutorizada : Bool
  oiaDePaisTerceiro : Bool
  notificado : Bool
  concentracaoExcessivaDeRisco : Bool
  fonteImportanteDeRiscoDeContraparte : Bool

/-- Source: DL 27/2023 [anexo] art. 265 n.º 1 a) (vigor 1900-01-01). Ban on marketing in Portugal: units of an AIF of an
unauthorised third-country manager, or units of a third-country AIF of an EU manager without the required notification. -/
def proibeComercializacao (s : SituacaoOIA) : Bool :=
  (s.gestora == .paisTerceiro && !s.gestoraAutorizada) ||
  (s.gestora == .outroEM && s.oiaDePaisTerceiro && !s.notificado)

/-- Other reading of n.º 1 a): the missing notification is required in both cases. -/
def proibeComercializacaoR2 (s : SituacaoOIA) : Bool :=
  ((s.gestora == .paisTerceiro && !s.gestoraAutorizada) || (s.gestora == .outroEM && s.oiaDePaisTerceiro)) && !s.notificado

inductive Medida
  | proibicaoDeComercializacao | restricoesPorConcentracao | restricoesPorContraparte
  deriving DecidableEq

/-- Source: DL 27/2023 [anexo] art. 265 n.º 1 (vigor 1900-01-01). Measures open to the CMVM at the request of ESMA, as the case may
be (it takes one of them): the ban of a), and, against third-country managers only, restrictions on the management of AIFs
for excessive cross-border risk concentration in a market (b) or for being a potentially important source of counterparty
risk for systemically relevant institutions (c). Without a request of ESMA this provision gives none. -/
def medidasAPedidoDaESMA (pedidoDaESMA : Bool) (s : SituacaoOIA) : List Medida :=
  if pedidoDaESMA then
    (if proibeComercializacao s then [.proibicaoDeComercializacao] else []) ++
    (if s.gestora == .paisTerceiro && s.concentracaoExcessivaDeRisco then [.restricoesPorConcentracao] else []) ++
    (if s.gestora == .paisTerceiro && s.fonteImportanteDeRiscoDeContraparte then [.restricoesPorContraparte] else [])
  else []

/-- Source: DL 27/2023 [anexo] art. 265 n.ºs 2 and 6 (vigor 1900-01-01). Matters the CMVM may take to ESMA: reconsideration of
ESMA's own request (n.º 2); disagreement with an assessment, action or omission of another Member State's authority, in a
field where the act requires cooperation or coordination (n.º 6). -/
def podeRecorrerAESMA (pedidoDaESMAARever : Bool) (discordaDeOutraAutoridade dominioDeCooperacao : Bool) : Bool :=
  pedidoDaESMAARever || (discordaDeOutraAutoridade && dominioDeCooperacao)

/-- Source: DL 27/2023 [anexo] art. 265 n.º 5 (vigor 1900-01-01). Personal data in information exchanged between national and other
Member States' authorities may be kept for at most five years from `inicio` (the text does not name the starting event). -/
def conservacaoPermitida (inicio dia : Date) : Bool := decide (inicio ≤ dia) && decide (dia ≤ addMonths inicio 60)

/-- The two readings of n.º 1 a) differ exactly for an unauthorised third-country manager whose marketing was nevertheless
notified: banned on the reading adopted, not banned on the other. -/
theorem medidaA_leituras (s : SituacaoOIA) :
    proibeComercializacao s ≠ proibeComercializacaoR2 s ↔
      s.gestora = .paisTerceiro ∧ s.gestoraAutorizada = false ∧ s.notificado = true := by
  obtain ⟨g, a, o, n, x, y⟩ := s
  cases g <;> cases a <;> cases o <;> cases n <;> simp [proibeComercializacao, proibeComercializacaoR2]

end Law.Acts.DL_27_2023.P003
