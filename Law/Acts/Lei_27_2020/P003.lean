import Law.Common

/-!
# RJFP (Lei 27/2020, anexo): cross-border information, transfers of pension plans, registration and penalties

## Articles formalized
184.º (information to the home authority within six weeks, later changes, the provisions listed in n.º 3),
186.º (authorization by the ASF of an incoming transfer: competence, content of the request, the matters the ASF may
assess, means of payment, costs, the periods of n.ºs 7, 8, 10 and 11, the appeal of n.º 9), 188.º (prior approval of an
outgoing transfer by majorities and by the associado), 189.º (assessment by the ASF of an outgoing transfer: matters,
costs, the periods of n.ºs 4 and 5, the mediation of n.º 6), 201.º n.º 5 (update of the communication to EIOPA every
two years), 209.º (registration of shareholder agreements), 210.º (publications and their copy to the ASF), 211.º
(unauthorized management of pension funds), 213.º (accessory penalties).
Nothing is triaged.

## Modelling choices and readings
* Periods in days and weeks are counted from the day after the event (the day of the event is not in the period), and
  the last day still belongs to it (`within`). Periods in months follow Código Civil 279.º c): the corresponding day of
  the last month, or the last day of that month (`addMonths`). The transfer of an end that falls on a Sunday or holiday
  is not modelled. All dates are inputs; `Option Date` is `none` while the event has not happened.
* What the statute leaves to the authorities or to the parties is a Boolean input: for instance whether the
  cessionária's structure and the fitness of its managers are compatible with the transfer (186.º n.º 4 b)), or whether
  the assets are "suficientes e adequados" (186.º n.º 4 e), 189.º n.º 2 c)).
* 184.º n.º 2 b): the text says "bem como relativamente aos requisitos referidos na alínea b)". Whether "significativa"
  and "possa afetar as características do plano" also qualify this half is open; both readings are defined
  (`comunicarAlteracaoBLarga`, `comunicarAlteracaoBEstreita`).
* 184.º n.º 3 says that the provisions of the alínea a) "incluem, nomeadamente" a list of articles, "nos termos em que
  sejam aplicáveis em concreto". The list is therefore a floor, not an exhaustive list: `abrangidaN3` is a sufficient
  condition for being included, and which articles apply to the plan is an input.
* 186.º n.º 4 says the ASF "deve apenas avaliar" the matters a) to e); n.ºs 5 and 6 are prohibitions on the transfer
  itself. `condicoesAvaliacao186` holds the former, `transferenciaRegular186` the latter, and `autorizavel186` both.
  d) matters only if the transfer implies cross-border activity.
* 186.º n.º 8 and n.º 9: a decision (grant or refusal) is a decision whenever it is taken. Silence after the period
  is not an approval; it only opens the appeal (`silencio_nao_autoriza`).
* 188.º n.º 2 a): "maioria" is read as strictly more than half of those involved, of each of the two groups
  separately; where the representatives vote instead (or "se aplicável" the commission), the votes are those of the
  representatives. The associado is an input that is `none` when the approval does not apply.
  188.º n.º 3: "antes" is read as a strictly earlier date.
* 189.º n.º 2 a) only matters for a partial transfer.
* 189.º n.º 4 refers to "a avaliação referida no n.º 3", but the assessment is in n.º 2 (n.º 3 is about costs and has no
  result to report). It is read as n.º 2. The same period of eight weeks is used there and in 186.º n.º 7.
* 209.º: n.º 1 requires registration "sob pena de ineficácia" and sets no deadline; n.º 2 says the registration "pode ser
  requerido" by a party or the entidade gestora "até 15 dias após a sua celebração". Two readings are defined:
  the 15 days are a condition of the request (`eficaz209Rigido`) or only the period in which the request may
  be made without further formality, so that a later registration still cures (`eficaz209Flexivel`).
* 211.º: the statute gives the maximum prison term (5 years) and "multa" without bounds; the bounds of the fine and the
  minimum prison term are those of the Código Penal and are inputs or left out. The conditions of the responsibility of
  legal persons ("nos termos gerais") are one Boolean input.
* 213.º: "artigos anteriores" are read as the crimes of this chapter; whether the act is one of them is an input.

## Findings
None. See `silencio_nao_autoriza`, `avaliacao_pontual_pode_chegar_depois_do_prazo_de_decisao`,
`sem_beneficiarios_bloqueia` and `eficaz209_leituras_divergem` for properties that depend on a reading but are not
errors of the law.

## Left out
The cross-references of 186.º n.º 12 (financing through 23.º n.ºs 2–3 or 31.º) and n.º 13 (to 189.º n.º 6), the
adaptation of 40.º in 189.º n.º 1, the duties of cooperation of 201.º n.ºs 1 to 4, and the content of the information of
184.º n.º 1 b) (the requirements of title VI) are not encoded beyond a Boolean.
-/

namespace Law.Acts.Lei_27_2020.P003

open Law

/-! ## Time -/

/-- `n` weeks after `t` (Código Civil 279.º: seven days each). -/
def addWeeks (t : Date) (n : Nat) : Date := t.addDays (7 * n)

/-- Months since year 0, so that months carry over the end of the year. -/
def monthIndex (t : Date) : Nat := t.y * 12 + (t.m - 1)

/-- `k` months after `t` (Código Civil 279.º c): the corresponding day, or the last day of the month). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := monthIndex t + k
  ⟨n / 12, n % 12 + 1, min t.d (Date.daysInMonth (n / 12) (n % 12 + 1))⟩

/-- `d` is in the period that starts after `s` and whose last day is `e`. -/
def within (s e d : Date) : Prop := s ≤ d ∧ d ≤ e

instance (s e d : Date) : Decidable (within s e d) := by unfold within; infer_instance

/-! ## Article 184: information to the authority of the home Member State -/

/-- Source: Lei 27/2020 [anexo] art. 184 n.º 1 (vigor 1900-01-01). Last day of the six weeks, counted from the receipt of
the notification by the home authority, in which the ASF must give the information. -/
def prazoInformacao184 (notificacao : Date) : Date := addWeeks notificacao 6

/-- What the ASF informs under 184.º n.º 1: a) the provisions of social and labour law, b) the information requirements. -/
structure Informacao184 where
  disposicoesSocialLaboral : Bool
  requisitosInformacao : Bool

/-- Source: Lei 27/2020 [anexo] art. 184 n.º 1 (vigor 1900-01-01). The duty of the ASF arises when the plan is governed by
the national social and labour law (`regidoPorDireitoNacional`); it is met by giving both items a) and b) within six weeks
of the receipt of the notification. -/
def cumpre184n1 (regidoPorDireitoNacional : Bool) (notificacao : Date) (resposta : Option Date)
    (info : Informacao184) : Prop :=
  regidoPorDireitoNacional = true →
    ∃ d, resposta = some d ∧ within notificacao (prazoInformacao184 notificacao) d ∧
      info.disposicoesSocialLaboral = true ∧ info.requisitosInformacao = true

/-- Source: Lei 27/2020 [anexo] art. 184 n.º 2 a) (vigor 1900-01-01). A change of the provisions of a) must be communicated
if it is significant, may affect the characteristics of the plan and concerns the cross-border activity. -/
def comunicarAlteracaoA (significativa afetaCaracteristicas atividadeTransfronteiras : Bool) : Bool :=
  significativa && afetaCaracteristicas && atividadeTransfronteiras

/-- Source: Lei 27/2020 [anexo] art. 184 n.º 2 b) (vigor 1900-01-01). Broad reading of the second half of n.º 2: any change of
the information requirements of n.º 1 b) must be communicated. -/
def comunicarAlteracaoBLarga (houveAlteracao : Bool) : Bool := houveAlteracao

/-- Source: Lei 27/2020 [anexo] art. 184 n.º 2 b) (vigor 1900-01-01). Narrow reading: the same qualifiers as for a)
(significant, affecting the characteristics of the plan, cross-border) apply to the requirements of b). -/
def comunicarAlteracaoBEstreita (houveAlteracao significativa afetaCaracteristicas atividadeTransfronteiras : Bool) :
    Bool :=
  houveAlteracao && comunicarAlteracaoA significativa afetaCaracteristicas atividadeTransfronteiras

/-- Source: Lei 27/2020 [anexo] art. 184 n.º 3 (vigor 1900-01-01). Articles that the text names as included in the
provisions of n.º 1 a): 11.º, 17.º, 18.º, 20.º, 30.º, 32.º, 41.º, 42.º and 138.º to 140.º. -/
def listadaN3 (artigo : Nat) : Bool :=
  [11, 17, 18, 20, 30, 32, 41, 42].contains artigo || (138 ≤ artigo && artigo ≤ 140)

/-- Source: Lei 27/2020 [anexo] art. 184 n.º 3 (vigor 1900-01-01). A listed article is included in
the provisions of n.º 1 a) «nos termos em que sejam aplicáveis em concreto ao plano de pensões»;
unlisted ones may be as well ("nomeadamente"), so this is only a sufficient condition. -/
def abrangidaN3 (aplicavelAoPlano : Nat → Bool) (artigo : Nat) : Bool :=
  listadaN3 artigo && aplicavelAoPlano artigo

/-- The narrow reading of 184.º n.º 2 b) never asks for more than the broad one. -/
theorem estreita_implica_larga (h s a t : Bool) :
    comunicarAlteracaoBEstreita h s a t = true → comunicarAlteracaoBLarga h = true := by
  unfold comunicarAlteracaoBEstreita comunicarAlteracaoBLarga; cases h <;> simp

/-- The two readings of 184.º n.º 2 b) differ exactly when there is a change of the requirements that is not
significant, does not affect the plan or is not cross-border. -/
theorem leituras_184_divergem (h s a t : Bool) :
    comunicarAlteracaoBLarga h ≠ comunicarAlteracaoBEstreita h s a t ↔
      (h = true ∧ comunicarAlteracaoA s a t = false) := by
  unfold comunicarAlteracaoBLarga comunicarAlteracaoBEstreita
  cases h <;> cases hh : comunicarAlteracaoA s a t <;> simp

/-- Information given exactly on the sixth week is in time; one day later is not. -/
theorem seis_semanas_184 :
    cumpre184n1 true ⟨2024, 1, 10⟩ (some ⟨2024, 2, 21⟩) ⟨true, true⟩ ∧
    ¬ cumpre184n1 true ⟨2024, 1, 10⟩ (some ⟨2024, 2, 22⟩) ⟨true, true⟩ := by
  constructor
  · intro _; exact ⟨_, rfl, by decide, rfl, rfl⟩
  · intro h
    obtain ⟨d, hd, hw, _⟩ := h rfl
    cases hd
    revert hw; decide

/-! ## Article 186: authorization by the ASF of a transfer into a pension fund managed in Portugal -/

/-- Source: Lei 27/2020 [anexo] art. 186 n.º 1 (vigor 1900-01-01). The ASF is competent to authorize the transfer if the
transferee is a pension-fund management entity authorized in Portugal, the receiving fund or collective adhesion
(or share of one) is Portuguese, and the home authority of the transferor IRPPP has approved it beforehand. -/
def competeASF186 (cessionariaAutorizadaEmPortugal destinoFundoFechadoOuAdesaoColetiva
    aprovacaoPreviaAutoridadeOrigem : Bool) : Bool :=
  cessionariaAutorizadaEmPortugal && destinoFundoFechadoOuAdesaoColetiva && aprovacaoPreviaAutoridadeOrigem

/-- The items of the request of 186.º n.º 2; `g` only when the law of some Member State applies. -/
structure Pedido186 where
  acordoEscrito : Bool
  caracteristicasPlano : Bool
  responsabilidadesEAtivos : Bool
  denominacaoELocalizacaoIRPPPEGestora : Bool
  localizacaoEDenominacaoAssociado : Bool
  provaAprovacaoMaioria : Bool
  /-- g) is applicable: the social and labour law of other Member States applies to the plan. -/
  direitoOutrosEstadosAplicavel : Bool
  nomesEstadosIndicados : Bool

/-- Source: Lei 27/2020 [anexo] art. 186 n.º 2 a) a g) (vigor 1900-01-01). The request contains all the information
of a) to f), and g) if applicable. -/
def pedidoCompleto (p : Pedido186) : Bool :=
  p.acordoEscrito && p.caracteristicasPlano && p.responsabilidadesEAtivos &&
  p.denominacaoELocalizacaoIRPPPEGestora && p.localizacaoEDenominacaoAssociado && p.provaAprovacaoMaioria &&
  (!p.direitoOutrosEstadosAplicavel || p.nomesEstadosIndicados)

/-- The matters that the ASF assesses under 186.º n.º 4 (b), c) and e) are judgments of the authority). -/
structure Avaliacao186 where
  estruturaEIdoneidadeCompativeis : Bool
  interessesProtegidos : Bool
  responsabilidadesTotalmenteFinanciadas : Bool
  ativosSuficientesEAdequados : Bool
  implicaAtividadeTransfronteiras : Bool

/-- Source: Lei 27/2020 [anexo] art. 186 n.º 4 a) a e) (vigor 1900-01-01). The matters the ASF may assess: a) complete request,
b) structure and fitness of the cessionária, c) protection of the long-term interests, d) full funding at the date
of the transfer, only if the transfer implies cross-border activity, e) sufficient and adequate assets. -/
def condicoesAvaliacao186 (p : Pedido186) (a : Avaliacao186) : Bool :=
  pedidoCompleto p && a.estruturaEIdoneidadeCompativeis && a.interessesProtegidos &&
  (!a.implicaAtividadeTransfronteiras || a.responsabilidadesTotalmenteFinanciadas) && a.ativosSuficientesEAdequados

/-- Means of payment of a transfer of assets. -/
inductive MeioTransferencia where
  | chequeBancario
  | transferenciaBancaria
  | outroMeioEletronico
  | ativosEmEspecie
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [anexo] art. 186 n.º 5 (vigor 1900-01-01). A transfer of the assets to a collective adhesion
may only be made in money, by bank cheque, bank transfer or other electronic means of payment. -/
def meioAdmissivel186 (paraAdesaoColetiva : Bool) (meio : MeioTransferencia) : Bool :=
  !paraAdesaoColetiva ||
    (match meio with
     | .chequeBancario | .transferenciaBancaria | .outroMeioEletronico => true
     | .ativosEmEspecie | .outro => false)

/-- Source: Lei 27/2020 [anexo] art. 186 n.º 6 (vigor 1900-01-01). The costs may not be borne by the remaining participants
and beneficiaries of the transferor IRPPP, nor by the pre-existing ones of the receiving fund or adhesion. -/
def custosAdmissiveis186 (suportadosPorRestantesDaCedente suportadosPorPreexistentesDoDestino : Bool) : Bool :=
  !suportadosPorRestantesDaCedente && !suportadosPorPreexistentesDoDestino

/-- Source: Lei 27/2020 [anexo] art. 186 n.ºs 4 a 6 (vigor 1900-01-01). The transfer may be authorized: the matters of n.º 4
are met, the means of payment (n.º 5) and the costs (n.º 6) are lawful. -/
def autorizavel186 (p : Pedido186) (a : Avaliacao186) (paraAdesaoColetiva : Bool) (meio : MeioTransferencia)
    (custosRestantes custosPreexistentes : Bool) : Bool :=
  condicoesAvaliacao186 p a && meioAdmissivel186 paraAdesaoColetiva meio &&
    custosAdmissiveis186 custosRestantes custosPreexistentes

/-- Source: Lei 27/2020 [anexo] art. 186 n.º 7 (vigor 1900-01-01). The home authority's assessment reaches the ASF in time
if it is communicated within eight weeks of the receipt of the notification of the request (n.º 3). -/
def avaliacaoOrigemTempestiva (notificacao comunicacao : Date) : Prop :=
  within notificacao (addWeeks notificacao 8) comunicacao

instance (n c : Date) : Decidable (avaliacaoOrigemTempestiva n c) := by unfold avaliacaoOrigemTempestiva; infer_instance

/-- Source: Lei 27/2020 [anexo] art. 186 n.º 8 (vigor 1900-01-01). Last day of the three months in which the ASF grants or
refuses, counted from the receipt of the request. -/
def prazoDecisao186 (receçaoPedido : Date) : Date := addMonths receçaoPedido 3

/-- A decision of the ASF. -/
inductive Decisao where
  | concede
  | recusa
  deriving DecidableEq, Repr

/-- Situation of a request. -/
inductive Estado where
  | pendente
  | autorizada
  | recusada
  /-- The period of n.º 8 has ended without a decision. -/
  | semDecisaoNoPrazo
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [anexo] art. 186 n.ºs 8 e 9 (vigor 1900-01-01). Situation on `hoje` of a request received on
`receçao`, given the decision of the ASF, if any. -/
def estadoPedido186 (receçao hoje : Date) : Option Decisao → Estado
  | some .concede => .autorizada
  | some .recusa => .recusada
  | none => if prazoDecisao186 receçao < hoje then .semDecisaoNoPrazo else .pendente

/-- Source: Lei 27/2020 [anexo] art. 186 n.º 9 (vigor 1900-01-01). The refusal and the absence of a decision can be
appealed to the national courts. -/
def recorrivel186 (e : Estado) : Bool :=
  match e with
  | .recusada | .semDecisaoNoPrazo => true
  | .pendente | .autorizada => false

/-- Source: Lei 27/2020 [anexo] art. 186 n.º 10 (vigor 1900-01-01). Last day of the two weeks, from the decision, in which the
ASF informs the home authority of the transferor. -/
def prazoInformarOrigem186 (decisao : Date) : Date := addWeeks decisao 2

/-- Source: Lei 27/2020 [anexo] art. 186 n.º 11 (vigor 1900-01-01). If the authorized transfer implies cross-border
activity and the home authority sends the information within four weeks of receiving the decision, the ASF
passes it on to the cessionária within one week of receiving it; the result is that last day, or `none` if there is no
such duty. -/
def prazoComunicarCessionaria186 (transfronteiras : Bool) (decisaoRecebidaPelaOrigem : Date)
    (informacaoRecebidaPelaASF : Option Date) : Option Date :=
  match informacaoRecebidaPelaASF with
  | none => none
  | some r =>
    if transfronteiras && decide (within decisaoRecebidaPelaOrigem (addWeeks decisaoRecebidaPelaOrigem 4) r)
    then some (addWeeks r 1) else none

/-- Silence of the ASF is never an authorization (no deferimento tácito): only a decision that grants gives the state
`autorizada`; after the period the request is only open to appeal. -/
theorem silencio_nao_autoriza (receçao hoje : Date) :
    estadoPedido186 receçao hoje none ≠ .autorizada := by
  unfold estadoPedido186; simp only
  split <;> simp

/-- A request without a decision is appealable exactly after the three months. -/
theorem sem_decisao_recorrivel_iff (receçao hoje : Date) :
    recorrivel186 (estadoPedido186 receçao hoje none) = true ↔ prazoDecisao186 receçao < hoje := by
  unfold estadoPedido186
  by_cases h : prazoDecisao186 receçao < hoje <;> simp [h, recorrivel186]

/-- Full funding (186.º n.º 4 d)) is irrelevant when the transfer does not imply cross-border activity. -/
theorem financiamento_dispensado_sem_transfronteiras (p : Pedido186) (a : Avaliacao186)
    (h : a.implicaAtividadeTransfronteiras = false) (f : Bool) :
    condicoesAvaliacao186 p { a with responsabilidadesTotalmenteFinanciadas := f } =
      condicoesAvaliacao186 p a := by
  unfold condicoesAvaliacao186; simp [h]

/-- With cross-border activity, an unfunded plan cannot be authorized. -/
theorem sem_financiamento_nao_autorizavel (p : Pedido186) (a : Avaliacao186)
    (h : a.implicaAtividadeTransfronteiras = true) (hf : a.responsabilidadesTotalmenteFinanciadas = false)
    (ad : Bool) (m : MeioTransferencia) (c1 c2 : Bool) :
    autorizavel186 p a ad m c1 c2 = false := by
  unfold autorizavel186 condicoesAvaliacao186; simp [h, hf]

/-- Assets in kind cannot go to a collective adhesion, whatever else is in order. -/
theorem especie_nao_vai_para_adesao (p : Pedido186) (a : Avaliacao186) (c1 c2 : Bool) :
    autorizavel186 p a true .ativosEmEspecie c1 c2 = false := by
  unfold autorizavel186 meioAdmissivel186; simp

/-- The home authority's assessment can be in time under n.º 7 and still arrive after the last day on which the ASF
must decide (n.º 8): request received on 2024-01-01, notified 40 days later, assessment on the last day of the eight
weeks. n.º 3 only says "sem demora" for the notification, which excludes such a delay but states no number. -/
theorem avaliacao_pontual_pode_chegar_depois_do_prazo_de_decisao :
    avaliacaoOrigemTempestiva (Date.addDays ⟨2024, 1, 1⟩ 40) ⟨2024, 4, 5⟩ ∧
      prazoDecisao186 ⟨2024, 1, 1⟩ < ⟨2024, 4, 5⟩ := by
  decide

/-- Three months from 31 January end on the last day of April (29 February in a leap year for two months). -/
theorem tres_meses_fim_do_mes : prazoDecisao186 ⟨2024, 1, 31⟩ = ⟨2024, 4, 30⟩ ∧
    addMonths ⟨2024, 1, 31⟩ 1 = ⟨2024, 2, 29⟩ := by decide

/-! ## Article 188: prior approval of an outgoing transfer -/

/-- A vote of one group: `favor` of `total` involved (or of their representatives). -/
structure Votacao where
  favor : Nat
  total : Nat

/-- Majority read as strictly more than half. -/
def maioria (v : Votacao) : Bool := decide (2 * v.favor > v.total)

/-- Source: Lei 27/2020 [anexo] art. 188 n.º 2 (vigor 1900-01-01). The transfer needs the approval of a majority of the
participants and a majority of the beneficiaries involved, and of the associado where applicable (`none` = not
applicable). -/
def aprovacaoPrevia188 (participantes beneficiarios : Votacao) (associado : Option Bool) : Bool :=
  maioria participantes && maioria beneficiarios && (associado.getD true)

/-- Source: Lei 27/2020 [anexo] art. 188 n.º 3 (vigor 1900-01-01). The information on the conditions of the transfer must be
given to participants and beneficiaries (or their representatives) before the request of the following article is made. -/
def informacaoAtempada188 (dataInformacao dataPedido : Date) : Prop := dataInformacao < dataPedido

/-- A tie is not a majority. -/
theorem empate_nao_aprova : maioria ⟨5, 10⟩ = false := by decide

/-- A majority of the participants alone is not enough. -/
theorem participantes_sozinhos_nao_bastam (p b : Votacao) (o : Option Bool) (hb : maioria b = false) :
    aprovacaoPrevia188 p b o = false := by
  unfold aprovacaoPrevia188; simp [hb]

/-- Read literally, a plan with no beneficiaries involved can never be approved, because zero is not more than half of
zero. (Reading: "maioria dos beneficiários envolvidos" presupposes that there are some.) -/
theorem sem_beneficiarios_bloqueia (p b : Votacao) (o : Option Bool) (h : b.total = 0) (hf : b.favor ≤ b.total) :
    aprovacaoPrevia188 p b o = false := by
  unfold aprovacaoPrevia188 maioria; simp; omega

/-- The associado's refusal blocks the transfer when its approval applies. -/
theorem associado_recusa_bloqueia (p b : Votacao) :
    aprovacaoPrevia188 p b (some false) = false := by
  unfold aprovacaoPrevia188; simp

/-! ## Article 189: assessment by the ASF of a transfer out to an IRPPP of another Member State -/

/-- The matters that the ASF assesses under 189.º n.º 2. -/
structure Avaliacao189 where
  transferenciaParcial : Bool
  interessesDosQuePermanecemProtegidos : Bool
  direitosIndividuaisNoMinimoOsMesmos : Bool
  ativosSuficientesEAdequados : Bool

/-- Source: Lei 27/2020 [anexo] art. 189 n.º 2 a) a c) (vigor 1900-01-01). The ASF only assesses: a) for a partial
transfer, the protection of those who stay; b) that individual rights are at least the same afterwards; c) that the
assets are sufficient and adequate. The assessment is favourable when all apply and are met. -/
def avaliacaoFavoravel189 (a : Avaliacao189) : Bool :=
  (!a.transferenciaParcial || a.interessesDosQuePermanecemProtegidos) && a.direitosIndividuaisNoMinimoOsMesmos &&
    a.ativosSuficientesEAdequados

/-- Source: Lei 27/2020 [anexo] art. 189 n.º 3 (vigor 1900-01-01). The costs may not be borne by the remaining participants
and beneficiaries of the plan, nor by the pre-existing ones of the cessionária IRPPP. -/
def custosAdmissiveis189 (suportadosPorRestantesDoPlano suportadosPorPreexistentesDaCessionaria : Bool) : Bool :=
  !suportadosPorRestantesDoPlano && !suportadosPorPreexistentesDaCessionaria

/-- Source: Lei 27/2020 [anexo] art. 189 n.º 4 (vigor 1900-01-01). Last day of the eight weeks, from the notification of the
request, in which the ASF communicates the result of the assessment (read as that of n.º 2). -/
def prazoResultado189 (notificacaoPedido : Date) : Date := addWeeks notificacaoPedido 8

/-- Source: Lei 27/2020 [anexo] art. 189 n.º 5 (vigor 1900-01-01). If the transfer implies cross-border activity, the ASF
informs the authority of the cessionária's home State of the applicable social and labour provisions within four weeks of
receiving its decision; the result is that last day, or `none` if there is no such duty. -/
def prazoInformarDisposicoes189 (transfronteiras : Bool) (decisaoRecebida : Date) : Option Date :=
  if transfronteiras then some (addWeeks decisaoRecebida 4) else none

/-- Source: Lei 27/2020 [anexo] art. 189 n.º 6 (vigor 1900-01-01). In case of disagreement on the procedure or content of
an action or omission, the ASF may ask EIOPA for non-binding mediation. -/
def podeSolicitarMediacaoEIOPA (desacordo : Bool) : Bool := desacordo

/-- A transfer of the whole plan does not need the protection of those who remain (there are none). -/
theorem total_dispensa_interesses_remanescentes (a : Avaliacao189) (h : a.transferenciaParcial = false)
    (f : Bool) :
    avaliacaoFavoravel189 { a with interessesDosQuePermanecemProtegidos := f } = avaliacaoFavoravel189 a := by
  unfold avaliacaoFavoravel189; simp [h]

/-- The periods of 186.º n.º 7 and 189.º n.º 4 are the same length: the two authorities have the same time. -/
theorem prazos_simetricos (d : Date) : prazoResultado189 d = addWeeks d 8 := rfl

/-! ## Article 201: periodic update of the communication to EIOPA -/

/-- Source: Lei 27/2020 [anexo] art. 201 n.º 5 (vigor 1900-01-01). The communication to EIOPA of the national prudential
provisions (n.º 4) is updated at least every two years: the next update is made at the latest two years after the
previous one. -/
def atualizacaoTempestiva201 (anterior seguinte : Date) : Prop :=
  anterior ≤ seguinte ∧ seguinte ≤ addMonths anterior 24

instance (a s : Date) : Decidable (atualizacaoTempestiva201 a s) := by unfold atualizacaoTempestiva201; infer_instance

/-! ## Article 209: registration of shareholder agreements -/

/-- Source: Lei 27/2020 [anexo] art. 209 n.º 1 (vigor 1900-01-01). A voting agreement between shareholders of a
pension-fund management entity supervised by the ASF is subject to registration. -/
def sujeitoARegisto209 (entidadeSupervisionadaPelaASF acordoSobreVoto : Bool) : Bool :=
  entidadeSupervisionadaPelaASF && acordoSobreVoto

/-- Who may request the registration. -/
inductive Requerente where
  | parteNoAcordo
  | entidadeGestora
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [anexo] art. 209 n.º 2 (vigor 1900-01-01). The request may be made by a party to the agreement or by
the management entity, until 15 days after the agreement was made. -/
def pedidoRegistoAdmissivel209 (celebracao pedido : Date) (quem : Requerente) : Prop :=
  quem ≠ .outro ∧ within celebracao (celebracao.addDays 15) pedido

instance (c p : Date) (q : Requerente) : Decidable (pedidoRegistoAdmissivel209 c p q) := by
  unfold pedidoRegistoAdmissivel209; infer_instance

/-- Source: Lei 27/2020 [anexo] art. 209 n.ºs 1 e 2 (vigor 1900-01-01). Strict reading: an agreement subject to registration
is effective only if it was registered on a request that met n.º 2 (`pedido = none` if none was made). -/
def eficaz209Rigido (sujeito : Bool) (celebracao : Date) (pedido : Option (Date × Requerente)) : Prop :=
  sujeito = true → ∃ p, pedido = some p ∧ pedidoRegistoAdmissivel209 celebracao p.1 p.2

/-- Source: Lei 27/2020 [anexo] art. 209 n.º 1 (vigor 1900-01-01). Flexible reading: n.º 1 sets no deadline, so any
registration, even on a later request, makes the agreement effective. -/
def eficaz209Flexivel (sujeito : Bool) (registado : Bool) : Prop :=
  sujeito = true → registado = true

/-- The two readings differ exactly when the request is made late (or by someone else) but the agreement is registered:
the strict one then keeps it ineffective, the flexible one does not. -/
theorem eficaz209_leituras_divergem (c : Date) (p : Date) (q : Requerente)
    (h : ¬ pedidoRegistoAdmissivel209 c p q) :
    eficaz209Flexivel true true ∧ ¬ eficaz209Rigido true c (some (p, q)) := by
  refine ⟨fun _ => rfl, fun hr => ?_⟩
  obtain ⟨x, hx, hv⟩ := hr rfl
  cases hx
  exact h hv

/-- An agreement not subject to registration is effective on either reading. -/
theorem nao_sujeito_eficaz (c : Date) (pedido : Option (Date × Requerente)) (r : Bool) :
    eficaz209Rigido false c pedido ∧ eficaz209Flexivel false r :=
  by constructor <;> intro h <;> cases h

/-- The request on day 15 is in time; on day 16 it is not. -/
theorem quinze_dias_209 :
    pedidoRegistoAdmissivel209 ⟨2024, 3, 1⟩ ⟨2024, 3, 16⟩ .parteNoAcordo ∧
    ¬ pedidoRegistoAdmissivel209 ⟨2024, 3, 1⟩ ⟨2024, 3, 17⟩ .parteNoAcordo := by decide

/-! ## Article 210: mandatory publications -/

/-- Where a mandatory act is published. -/
inductive LocalPublicacao where
  | sitioDaASF
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [anexo] art. 210 n.º 1 (vigor 1900-01-01). Unless the law says otherwise (`excecao`), mandatory
acts are published on the ASF website. -/
def localPublicacao210 (excecao : Option LocalPublicacao) : LocalPublicacao :=
  excecao.getD .sitioDaASF

/-- Source: Lei 27/2020 [anexo] art. 210 n.º 2 (vigor 1900-01-01). Last day on which the management entity sends the ASF a
copy of the act: 30 days after it was made or formalized. -/
def prazoCopiaASF210 (celebracaoOuFormalizacao : Date) : Date := celebracaoOuFormalizacao.addDays 30

/-- Source: Lei 27/2020 [anexo] art. 210 n.º 2 (vigor 1900-01-01). The copy is sent in time if on the last day or earlier. -/
def copiaTempestiva210 (celebracaoOuFormalizacao envio : Date) : Prop :=
  celebracaoOuFormalizacao ≤ envio ∧ envio ≤ prazoCopiaASF210 celebracaoOuFormalizacao

instance (c e : Date) : Decidable (copiaTempestiva210 c e) := by unfold copiaTempestiva210; infer_instance

/-- Source: Lei 27/2020 [anexo] art. 210 n.º 3 (vigor 1900-01-01). Publication has declarative effects only: an act is
effective whether or not it has been published. -/
def eficaz210 (atoValido _publicado : Bool) : Bool := atoValido

/-- Publication does not change whether the act is effective. -/
theorem publicacao_meramente_declarativa (v p q : Bool) : eficaz210 v p = eficaz210 v q := by
  unfold eficaz210; simp

/-- Without an exception the place is the ASF website. -/
theorem local_por_omissao : localPublicacao210 none = .sitioDaASF := rfl

/-! ## Article 211: unauthorized management of pension funds -/

/-- A principal penalty, with prison in months and fine in days of fine. -/
inductive Pena where
  | prisao (meses : Nat)
  | multa (dias : Nat)
  deriving DecidableEq, Repr

/-- Maximum prison term of 211.º n.º 1, in months. -/
def maxPrisao211 : Nat := 60

/-- Source: Lei 27/2020 [anexo] art. 211 n.º 1 (vigor 1900-01-01). It is a crime to manage pension funds, on one's own or
another's account, without the required authorization. -/
def crime211 (praticouAtosOuOperacoesDeGestao autorizado : Bool) : Bool :=
  praticouAtosOuOperacoesDeGestao && !autorizado

/-- Source: Lei 27/2020 [anexo] art. 211 n.º 1 (vigor 1900-01-01). The penalty is prison up to five years or a fine; the
bound of the fine is that of the Código Penal and is the input `maxDiasMulta`. -/
def penaAdmissivel211 (maxDiasMulta : Nat) : Pena → Bool
  | .prisao m => decide (m ≤ maxPrisao211)
  | .multa d => decide (d ≤ maxDiasMulta)

/-- Source: Lei 27/2020 [anexo] art. 211 n.º 2 (vigor 1900-01-01). Legal persons and equivalent entities are liable for the
crime "nos termos gerais"; the general conditions of liability are one input. -/
def responsavelPessoaColetiva211 (crimeConfigurado condicoesGeraisDeResponsabilidade : Bool) : Bool :=
  crimeConfigurado && condicoesGeraisDeResponsabilidade

/-- Management by an authorized entity is not the crime. -/
theorem autorizado_nao_e_crime (p : Bool) : crime211 p true = false := by simp [crime211]

/-- A prison term over five years is never admissible, whatever the fine bound. -/
theorem prisao_acima_de_cinco_anos (m : Nat) (h : 60 < m) (x : Nat) :
    penaAdmissivel211 x (.prisao m) = false := by
  simp [penaAdmissivel211, maxPrisao211]; omega

/-! ## Article 213: accessory penalties -/

/-- An accessory penalty. -/
inductive PenaAcessoria where
  | interdicao (meses : Nat)
  | dissolucaoELiquidacaoJudicial
  | publicacaoDaSentenca
  deriving DecidableEq, Repr

/-- Maximum duration of the prohibition of 213.º a), in months. -/
def maxInterdicao213 : Nat := 60

/-- Source: Lei 27/2020 [anexo] art. 213 (vigor 1900-01-01). The accessory penalties of a) to c) may be applied to the crimes
of the preceding articles; the prohibition under a) lasts at most five years; dissolution and publication have no
limit in the text. -/
def penaAcessoriaAdmissivel213 (crimePrevistoNosArtigosAnteriores : Bool) : PenaAcessoria → Bool
  | .interdicao m => crimePrevistoNosArtigosAnteriores && decide (m ≤ maxInterdicao213)
  | .dissolucaoELiquidacaoJudicial => crimePrevistoNosArtigosAnteriores
  | .publicacaoDaSentenca => crimePrevistoNosArtigosAnteriores

/-- The prohibition from practising never lasts longer than the prison term the crime allows. -/
theorem interdicao_nao_excede_prisao : maxInterdicao213 ≤ maxPrisao211 := by decide

/-- Without a crime of the preceding articles no accessory penalty is admissible. -/
theorem sem_crime_sem_acessoria (p : PenaAcessoria) : penaAcessoriaAdmissivel213 false p = false := by
  cases p <;> simp [penaAcessoriaAdmissivel213]

end Law.Acts.Lei_27_2020.P003
