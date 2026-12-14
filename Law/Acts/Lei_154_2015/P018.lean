import Law.Common

/-!
# Lei n.º 154/2015 (Estatuto da Ordem dos Solicitadores e dos Agentes de Execução), ctx `anexo` — batch 018

Arts. 176, 177, 178, 187, 192, 194, 198, 203 and 211.

## Formalized
* art. 176: the guarantee fund of the agentes de execução (cap of 100 000 € per agent, trigger, priority of the
  beneficiaries, liquidation before activation, the agent's liability to the fund).
* art. 177: delegation between agentes de execução (no delegation among partners, liability when delegating with
  reservations, the 10-day window of the exequente, release of the delegating agent).
* art. 178: the agente de execução liquidatário (designation events, suspension longer than 10 days, compulsory
  deliveries, notification to the CAAJ when the client accounts are insufficient, who designates the substitute).
* art. 187: who may open disciplinary proceedings against the bastonário / members of the conselho superior or
  conselho de supervisão (two-thirds majority of the members present).
* art. 192: the accessory sanctions (who may receive which one, two-year ceiling of n.º 3 a), opinion for n.º 1 e)).
* art. 194: suspension of sanctions (1 to 5 years, not for definitive interdiction, ends on a new conviction).
* art. 198: the 30-day deadline to pay a fine and the suspension of the inscription.
* art. 203: the forms of the disciplinary action, the provisional suspension of proceedings (requirements, the UC
  frames, deadline in dias úteis, consequences).
* art. 211: extrajudicial conciliation (mandatory first step, content of the request, 30 days, interruption of
  prescription and caducidade).

## Modelling choices and readings
* Money in cents (`Law.Common`); the euro cap of art. 176 is 10 000 000 cents. The UC (unidade de conta) is a parameter.
* "Maioria de dois terços dos membros presentes" (art. 187 n.º 3) is read as at least two thirds: `3 * favor ≥ 2 * presentes`.
* Art. 176 n.º 3: the priority order is a rank (smaller is served first); the statute fixes only a minimum guarantee, so
  only these two comparisons are encoded (private non-exequente/non-credor over the others; natural over legal person
  between otherwise equal beneficiaries).
* Art. 203 n.º 7 a): the "dias úteis" are counted by the caller (who knows the holidays); the start of the count is not
  stated in the text. The frames "entre 1 e 5 UC" / "entre 2 e 8 UC" are read as closed.
* Art. 211 n.º 3: the 30 days are counted from the request (the text does not state the start); "dias" are calendar days.
* Facts left to judgment (grau de culpa elevado, manifestly unfounded complaint, urgência) are `Bool` inputs.

## Findings
None.

## Left out
Art. 177 n.º 1 (duty to communicate promptly), n.º 5 and 6 (expenses by agreement, regulation); art. 178 n.º 2, 5, 6, 7, 8
(regulation, notifications, reports, urgency authorisation); art. 176 n.º 2 and 5 (CAAJ competence); art. 187 n.º 1
(duty to report); art. 192 n.º 6 (criteria of the previous article); art. 203 n.º 5 beyond the archiving condition; art. 211
n.º 4 (confidentiality undertaking). These are organisational or procedural duties without a decidable condition.
-/

namespace Law.Acts.Lei_154_2015.P018

open Law

/-! ## Art. 176 -/

/-- Source: Lei 154/2015 [anexo] art. 176 n.º 1 (vigor 1900-01-01). Cap of the guarantee fund: 100 000 € per agente de execução. -/
def tetoFundoGarantia : Cents := 10000000

/-- Source: Lei 154/2015 [anexo] art. 176 n.º 1 (vigor 1900-01-01). The fund answers only if a client account lacks provision or
was irregularly moved, and then up to the cap of 100 000 € per agent. -/
def responsabilidadeFundo (faltaProvisao irregularidadeMovimentacao : Bool) (valorEmDivida : Cents) : Cents :=
  if faltaProvisao || irregularidadeMovimentacao then min valorEmDivida tetoFundoGarantia else 0

/-- A beneficiary of the fund. -/
structure Beneficiario where
  privadoNaoExequenteNemCredor : Bool
  pessoaSingular : Bool

/-- Source: Lei 154/2015 [anexo] art. 176 n.º 3 (vigor 1900-01-01). Priority rank (smaller is paid first): executados and other
private entities that are neither exequentes nor credores reclamantes first; among equals, natural persons before legal persons. -/
def prioridade (b : Beneficiario) : Nat :=
  (if b.privadoNaoExequenteNemCredor then 0 else 2) + (if b.pessoaSingular then 0 else 1)

/-- Source: Lei 154/2015 [anexo] art. 176 n.º 4 (vigor 1900-01-01). The fund can be activated only after the liquidation of the
office of the agent or society, promoted by the CAAJ. -/
def fundoPodeSerAcionado (liquidacaoPromovidaPelaCAAJ : Bool) : Bool := liquidacaoPromovidaPelaCAAJ

/-- Source: Lei 154/2015 [anexo] art. 176 n.º 6 (vigor 1900-01-01). The agent owes the fund the amount of the activation, and the
CAAJ the cost of the liquidation. Returns (owed to the fund, owed to the CAAJ). -/
def dividaDoAgente (valorAcionamento custoLiquidacao : Cents) : Cents × Cents := (valorAcionamento, custoLiquidacao)

/-- The fund never pays more than 100 000 € for one agent in one claim. -/
theorem responsabilidadeFundo_le_teto (a b : Bool) (v : Cents) (_h : 0 ≤ v) :
    responsabilidadeFundo a b v ≤ tetoFundoGarantia := by
  unfold responsabilidadeFundo
  split
  · exact Int.min_le_right _ _
  · simp [tetoFundoGarantia]

/-- A natural person never ranks behind a legal person of the same class. -/
theorem prioridade_singular (p : Bool) :
    prioridade ⟨p, true⟩ < prioridade ⟨p, false⟩ := by
  cases p <;> simp [prioridade]

/-- A private non-exequente always ranks ahead of an exequente, whatever the kind of person. -/
theorem prioridade_privado (s t : Bool) :
    prioridade ⟨true, s⟩ ≤ prioridade ⟨false, t⟩ := by
  cases s <;> cases t <;> simp [prioridade]

/-! ## Art. 177 -/

/-- Source: Lei 154/2015 [anexo] art. 177 n.º 2 (vigor 1900-01-01). Delegation is not necessary between agents who are partners of the
same professional society. -/
def delegacaoNecessaria (mesmaSociedade : Bool) : Bool := !mesmaSociedade

/-- Source: Lei 154/2015 [anexo] art. 177 n.º 3 (vigor 1900-01-01). With reservations, the delegating agent stays liable for the
procedural deadlines, the regularity of the acts and the fees and expenses of the delegate. -/
def delegante_responsavel_com_reservas (comReservas : Bool) : Bool := comReservas

/-- Source: Lei 154/2015 [anexo] art. 177 n.º 4 a) (vigor 1900-01-01). The exequente may indicate another agent within 10 days of the
communication of the intention to delegate (last day). -/
def prazoExequenteIndicarSubstituto (comunicacao : Date) : Date := comunicacao.addDays 10

/-- Source: Lei 154/2015 [anexo] art. 177 n.º 4 (vigor 1900-01-01). Total delegation without reservations: the delegating agent's
liability ends once process, values and goods are delivered to the substitute (and the objections, if any, are decided). -/
def responsabilidadeDelegantePersiste (delegacaoTotalSemReservas entregaFeita : Bool) : Bool :=
  !(delegacaoTotalSemReservas && entregaFeita)

/-- Source: Lei 154/2015 [anexo] art. 177 n.º 4 b) (vigor 1900-01-01). The delegating agent hands over the process only if there
were no complaints or they are decided. -/
def podeEntregarProcesso (haReclamacoes reclamacoesDecididas : Bool) : Bool := !haReclamacoes || reclamacoesDecididas

/-- The delegating agent stays liable after a delivery only if the delegation had reservations. -/
theorem delegante_libertado_apos_entrega (sr : Bool) (h : sr = true) :
    responsabilidadeDelegantePersiste sr true = false := by
  subst h; rfl

/-! ## Art. 178 -/

/-- Events that lead to the designation of a liquidatário (art. 178 n.º 1). -/
structure EventoLiquidacao where
  mortePraticaIsolada : Bool
  incapacidadeDefinitivaPraticaIsolada : Bool
  dissolucaoSociedade : Bool
  impedimentoSociedade : Bool
  cessacaoPorIniciativaPropria : Bool
  diasSuspensao : Nat
  interdicaoDefinitiva : Bool

/-- Source: Lei 154/2015 [anexo] art. 178 n.º 1 (vigor 2024-04-01). The CAAJ designates a liquidatário on death or definitive
incapacity (isolated practice), dissolution or impediment of the society, voluntary cessation, suspension for MORE than 10 days
or definitive interdiction. -/
def designaLiquidatario (e : EventoLiquidacao) : Bool :=
  e.mortePraticaIsolada || e.incapacidadeDefinitivaPraticaIsolada || e.dissolucaoSociedade || e.impedimentoSociedade ||
  e.cessacaoPorIniciativaPropria || decide (10 < e.diasSuspensao) || e.interdicaoDefinitiva

/-- Source: Lei 154/2015 [anexo] art. 178 n.º 4 (vigor 2024-04-01). Items compulsorily delivered to the liquidatário: the archive
of pending executions, the accounting and client-account records, and the movable goods held as fiel depositário. -/
inductive EntregaLiquidatario
  | arquivoExecucoes | registosContabilidade | bensMoveis

/-- Source: Lei 154/2015 [anexo] art. 178 n.º 4 a) b) c) (vigor 2024-04-01). All three kinds of item are compulsory. -/
def entregaObrigatoria : EntregaLiquidatario → Bool := fun _ => true

/-- Source: Lei 154/2015 [anexo] art. 178 n.º 11 (vigor 2024-04-01). The CAAJ must be told when the balance of the client accounts is
insufficient to cover the obligations assumed. -/
def deveComunicarCAAJ (saldoContasCliente obrigacoesAssumidas : Cents) : Bool := decide (saldoContasCliente < obrigacoesAssumidas)

/-- Source: Lei 154/2015 [anexo] art. 178 n.º 9 (vigor 2024-04-01). Who designates the substitute once a process is liquidated:
the exequente, or the CAAJ if the exequente does not designate. -/
inductive QuemDesigna | exequente | caaj
  deriving DecidableEq

/-- Source: Lei 154/2015 [anexo] art. 178 n.º 9 (vigor 2024-04-01). The exequente designates the substitute (possibly the
liquidatário himself); failing designation, the CAAJ does. -/
def designaSubstituto (exequenteDesignou : Bool) : QuemDesigna := if exequenteDesignou then .exequente else .caaj

/-- Source: Lei 154/2015 [anexo] art. 178 n.º 10 a) b) (vigor 2024-04-01). Amount officially transferred to the substitute, on
presentation of the certificate: the available value, for processes before the blocking after the global liquidation, for
processes entered after the blocking after the liquidation of that process. Returns `none` while the condition is unmet. -/
def valorTransferido (antesDoBloqueio liquidacaoGlobalFeita liquidacaoDoProcessoFeita : Bool) (valorDisponivel : Cents) : Option Cents :=
  if antesDoBloqueio then (if liquidacaoGlobalFeita then some valorDisponivel else none)
  else (if liquidacaoDoProcessoFeita then some valorDisponivel else none)

/-- A suspension of exactly 10 days does not trigger the designation of a liquidatário; 11 days does. -/
theorem suspensao_dez_dias_nao_basta (e : EventoLiquidacao)
    (h0 : e.mortePraticaIsolada = false) (h1 : e.incapacidadeDefinitivaPraticaIsolada = false)
    (h2 : e.dissolucaoSociedade = false) (h3 : e.impedimentoSociedade = false)
    (h4 : e.cessacaoPorIniciativaPropria = false) (h5 : e.interdicaoDefinitiva = false) :
    (designaLiquidatario { e with diasSuspensao := 10 } = false) ∧ (designaLiquidatario { e with diasSuspensao := 11 } = true) := by
  simp [designaLiquidatario, h0, h1, h2, h3, h4, h5]

/-! ## Art. 187 -/

/-- Source: Lei 154/2015 [anexo] art. 187 n.º 3 (vigor 2024-04-01). Disciplinary proceedings against the bastonário or a member of the
conselho superior / conselho de supervisão in office require a resolution of the conselho superior by two thirds of the members
present (read as at least two thirds). -/
def podeInstaurarContraTitular (votosFavor presentes : Nat) : Bool := decide (2 * presentes ≤ 3 * votosFavor)

/-- Source: Lei 154/2015 [anexo] art. 187 n.º 2 (vigor 2024-04-01). When the complaint is unfounded, the accused is told, and on
request receives the certificates he considers necessary. -/
def deveInformarVisado (participacaoInfundada : Bool) : Bool := participacaoInfundada

/-- Two votes out of three present suffice; one out of three does not. -/
theorem dois_de_tres : podeInstaurarContraTitular 2 3 = true ∧ podeInstaurarContraTitular 1 3 = false := by decide

/-! ## Art. 192 -/

/-- Accessory sanctions of art. 192. -/
inductive SancaoAcessoria
  | formacaoSuplementar | restituicao | perdaHonorarios | perdaBeneficio | destituicaoCargo   -- n.º 1 a)-e)
  | exclusaoListaNomeacao                                                                      -- n.º 2
  | limitacaoProcessos | exclusaoListaAE | condicionamentoContasCliente                       -- n.º 3 a)-c)
  deriving DecidableEq

/-- Source: Lei 154/2015 [anexo] art. 192 n.º 1, 2, 3 (vigor 2024-04-01). Whether the sanction may be applied to a member: the
n.º 1 sanctions to all, the n.º 2 one to solicitadores, the n.º 3 ones to agentes de execução. -/
def sancaoAplicavel (solicitador agenteExecucao : Bool) : SancaoAcessoria → Bool
  | .formacaoSuplementar | .restituicao | .perdaHonorarios | .perdaBeneficio | .destituicaoCargo => true
  | .exclusaoListaNomeacao => solicitador
  | .limitacaoProcessos | .exclusaoListaAE | .condicionamentoContasCliente => agenteExecucao

/-- Source: Lei 154/2015 [anexo] art. 192 n.º 3 a) (vigor 2024-04-01). The limit on the monthly number of processes lasts at most two years
(24 months). -/
def limitacaoProcessosDuracaoValida (meses : Nat) : Bool := decide (meses ≤ 24)

/-- Source: Lei 154/2015 [anexo] art. 192 n.º 4 (vigor 2024-04-01). Removal from a post in the Ordem's bodies needs the favourable
opinion of the conselho de supervisão; the other sanctions do not. -/
def sancaoPodeSerAplicada (s : SancaoAcessoria) (solicitador agenteExecucao parecerFavoravel : Bool) : Bool :=
  sancaoAplicavel solicitador agenteExecucao s && (s != .destituicaoCargo || parecerFavoravel)

/-- Source: Lei 154/2015 [anexo] art. 192 n.º 5 (vigor 2024-04-01). Accessory sanctions may be combined: any list of individually
applicable sanctions is applicable together. -/
def cumulacaoPermitida (l : List SancaoAcessoria) (solicitador agenteExecucao parecer : Bool) : Bool :=
  l.all fun s => sancaoPodeSerAplicada s solicitador agenteExecucao parecer

/-- Removal from office is never applicable without the opinion. -/
theorem destituicao_exige_parecer (sol ae : Bool) : sancaoPodeSerAplicada .destituicaoCargo sol ae false = false := by
  simp [sancaoPodeSerAplicada]

/-- A pure solicitador (not agente de execução) never gets an agente-de-execução sanction. -/
theorem solicitador_sem_sancoes_AE (p : Bool) (s : SancaoAcessoria)
    (h : s = .limitacaoProcessos ∨ s = .exclusaoListaAE ∨ s = .condicionamentoContasCliente) :
    sancaoPodeSerAplicada s true false p = false := by
  rcases h with h | h | h <;> subst h <;> simp [sancaoPodeSerAplicada, sancaoAplicavel]

/-! ## Art. 194 -/

/-- Source: Lei 154/2015 [anexo] art. 194 n.º 1 (vigor 1900-01-01). A sanction below definitive interdiction may be suspended for a
period between one and five years (closed bounds, in years). -/
def suspensaoSancaoValida (inferiorInterdicaoDefinitiva : Bool) (anos : Nat) : Bool :=
  inferiorInterdicaoDefinitiva && decide (1 ≤ anos ∧ anos ≤ 5)

/-- Source: Lei 154/2015 [anexo] art. 194 n.º 2 (vigor 1900-01-01). The suspension ends whenever a final conviction is issued in a
new disciplinary proceeding against the same member. -/
def suspensaoCessa (condenacaoFinalNovoProcesso : Bool) : Bool := condenacaoFinalNovoProcesso

/-- Definitive interdiction can never be suspended. -/
theorem interdicao_definitiva_nao_suspensa (a : Nat) : suspensaoSancaoValida false a = false := by
  simp [suspensaoSancaoValida]

/-! ## Art. 198 -/

/-- Source: Lei 154/2015 [anexo] art. 198 n.º 1 (vigor 1900-01-01). A fine under art. 190 n.º 1 c) must be paid within 30 days of the
start of effect of the sanction (last day). -/
def prazoPagamentoMulta (inicioEfeitos : Date) : Date := inicioEfeitos.addDays 30

/-- Source: Lei 154/2015 [anexo] art. 198 n.º 2 e 3 (vigor 1900-01-01). The inscription is suspended (by decision of the competent
body) if the fine is unpaid after the deadline, and the suspension is lifted only after the debt is proved paid. -/
def inscricaoSuspensa (pagamentoComprovado : Bool) (decisaoDoOrgao : Bool) (prazoExpirado : Bool) : Bool :=
  decisaoDoOrgao && prazoExpirado && !pagamentoComprovado

/-- Source: Lei 154/2015 [anexo] art. 198 n.º 3 (vigor 1900-01-01). The suspension can be lifted only once payment is proved. -/
def podeLevantarSuspensao (pagamentoComprovado : Bool) : Bool := pagamentoComprovado

/-- A fine whose sanction takes effect on 2024-01-15 must be paid by 2024-02-14 (30 days later, leap year irrelevant here). -/
theorem prazoMulta_exemplo : prazoPagamentoMulta ⟨2024, 1, 15⟩ = ⟨2024, 2, 14⟩ := by decide

/-! ## Art. 203 -/

/-- Forms of disciplinary action (n.º 1). -/
inductive FormaProcesso | inquerito | disciplinar
  deriving DecidableEq

/-- Source: Lei 154/2015 [anexo] art. 203 n.º 2 e 3 (vigor 1900-01-01). The inquiry applies when an infraction or the offender cannot
be clearly identified; the disciplinary proceeding when there are indications that a member committed duly concretised facts
that may be an infraction. -/
def formaAplicavel (infracaoEInfratorIdentificaveis indiciosFactosConcretizados : Bool) : Option FormaProcesso :=
  if indiciosFactosConcretizados then some .disciplinar
  else if !infracaoEInfratorIdentificaveis then some .inquerito
  else none

/-- Source: Lei 154/2015 [anexo] art. 203 n.º 4 e 5 (vigor 1900-01-01). An inquiry is converted into disciplinary proceedings once the
offender is identified or the facts are minimally concretised and may be an infraction; a manifestly unviable or unfounded
complaint is summarily archived (with the notice of art. 187 n.º 2). -/
def deveConverterInquerito (infratorIdentificadoOuFactosConcretizados suscetivelInfracao : Bool) : Bool :=
  infratorIdentificadoOuFactosConcretizados && suscetivelInfracao

/-- Source: Lei 154/2015 [anexo] art. 203 n.º 5 (vigor 1900-01-01). A manifestly unviable or unfounded complaint is archived at once. -/
def arquivamentoLiminar (manifestamenteInviavelOuInfundada : Bool) : Bool := manifestamenteInviavelOuInfundada

/-- Source: Lei 154/2015 [anexo] art. 203 n.º 6 (vigor 1900-01-01). The provisional suspension of the proceeding is possible in an
inquiry with sufficient proof of an infraction abstractly punishable with advertência or repreensão registada, if there was no
previous provisional suspension for the same type of infraction and the degree of guilt is not high. -/
def suspensaoProvisoriaPossivel (provaBastante punivelAdvertenciaOuRepreensaoRegistada suspensaoAnteriorMesmoTipo culpaElevada : Bool) : Bool :=
  provaBastante && punivelAdvertenciaOuRepreensaoRegistada && !suspensaoAnteriorMesmoTipo && !culpaElevada

/-- Source: Lei 154/2015 [anexo] art. 203 n.º 7 a) (vigor 1900-01-01). The payment is between 1 and 5 UC for natural persons, between 2 and 8 UC
for legal persons or equivalent (closed bounds); `uc` is the unit of account in cents. -/
def quantiaValida (pessoaSingular : Bool) (uc quantia : Cents) : Bool :=
  if pessoaSingular then decide (1 * uc ≤ quantia ∧ quantia ≤ 5 * uc) else decide (2 * uc ≤ quantia ∧ quantia ≤ 8 * uc)

/-- Source: Lei 154/2015 [anexo] art. 203 n.º 7 a) (vigor 1900-01-01). The payment must be made within 10 dias úteis; the caller counts
the business days elapsed. -/
def pagamentoNoPrazo (diasUteisDecorridos : Nat) : Bool := decide (diasUteisDecorridos ≤ 10)

/-- Source: Lei 154/2015 [anexo] art. 203 n.º 8 e 9 (vigor 1900-01-01). Non-compliance with the measures continues the suspended
disciplinary proceeding; compliance archives it and the sums paid are returned. -/
inductive ResultadoSuspensao | continuaProcesso | arquivadoComDevolucao
  deriving DecidableEq

/-- Source: Lei 154/2015 [anexo] art. 203 n.º 8 e 9 (vigor 1900-01-01). Outcome of the provisional suspension. -/
def resultadoSuspensao (medidasCumpridas : Bool) : ResultadoSuspensao :=
  if medidasCumpridas then .arquivadoComDevolucao else .continuaProcesso

/-- With any positive UC, the legal-person frame lies strictly above the natural-person frame at both ends. -/
theorem quantia_pj_mais_alta (uc : Int) (h : 0 < uc) :
    quantiaValida true uc (5 * uc) = true ∧ quantiaValida false uc (5 * uc) = true ∧
    quantiaValida true uc (8 * uc) = false ∧ quantiaValida false uc (uc) = false := by
  have p1 : 1 * uc ≤ 5 * uc ∧ 5 * uc ≤ 5 * uc := ⟨by omega, by omega⟩
  have p2 : 2 * uc ≤ 5 * uc ∧ 5 * uc ≤ 8 * uc := ⟨by omega, by omega⟩
  have p3 : ¬ (1 * uc ≤ 8 * uc ∧ 8 * uc ≤ 5 * uc) := fun hh => by have := hh.2; omega
  have p4 : ¬ (2 * uc ≤ uc ∧ uc ≤ 8 * uc) := fun hh => by have := hh.1; omega
  have h1 := decide_eq_true p1
  have h2 := decide_eq_true p2
  have h3 := decide_eq_false p3
  have h4 := decide_eq_false p4
  simp only [quantiaValida, if_true, Bool.false_eq_true, ite_false, h1, h2, h3, h4, and_self]

/-! ## Art. 211 -/

/-- Source: Lei 154/2015 [anexo] art. 211 n.º 1 (vigor 1900-01-01). Before arbitration or the courts, the parties must attempt an
extrajudicial conciliation: recourse is admissible only after it. -/
def podeRecorrerArbitragemOuTribunal (tentativaConciliacaoRealizada : Bool) : Bool := tentativaConciliacaoRealizada

/-- Source: Lei 154/2015 [anexo] art. 211 n.º 2 (vigor 1900-01-01). The request must identify the parties and state the object and the
grounds of the claim. -/
def requerimentoValido (identificaPartes indicaObjeto indicaFundamentos : Bool) : Bool :=
  identificaPartes && indicaObjeto && indicaFundamentos

/-- Source: Lei 154/2015 [anexo] art. 211 n.º 3 (vigor 1900-01-01). The conciliation must be held within 30 days (counted here from the
request); this is the last day. -/
def prazoConciliacao (requerimento : Date) : Date := requerimento.addDays 30

/-- Source: Lei 154/2015 [anexo] art. 211 n.º 5 (vigor 1900-01-01). The request interrupts the prescription and caducidade periods,
which resume the day after the end of the attempt. -/
def retomaPrazos (fimTentativa : Date) : Date := fimTentativa.addDays 1

/-- An attempt ending on 2024-02-29 (leap day) resumes the periods on 2024-03-01. -/
theorem retoma_exemplo : retomaPrazos ⟨2024, 2, 29⟩ = ⟨2024, 3, 1⟩ := by decide

end Law.Acts.Lei_154_2015.P018
