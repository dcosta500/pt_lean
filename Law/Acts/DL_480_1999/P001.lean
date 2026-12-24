import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Código de Processo do Trabalho (DL 480/1999, anexo), batch 001

## Articles formalized
Standing and representation: 2 (capacity of minors), 3 (group of workers), 5 (unions, employers' associations, workers'
structures), 8 (refusal of patronage by the Ministério Público). Procedure: 45 (examination), 87 (appeals, MP opinion),
90 (execution of non-waivable rights), 98 (no claims of creditors), 142 (death of the injured worker), 148 (optional
redemption), 163 (convening a general meeting), 164 and 164-B (annulment of resolutions, electoral acts), 165 (service
and defence), 170 and 171 (disciplinary appeal), 184 (written arguments), 186-A, 186-E (confidential information,
personality rights), 186-K to 186-O (recognition of the existence of an employment contract).

## Modelling choices and readings
* Periods in days are nominal: the last day is the trigger day plus n. Days are `Nat` day numbers (`Date.toDays` where
  the text speaks of years). The general rules of counting (suspension in holidays, transfer of the end to a business
  day) are in `Law.Prazos.Counting` and are not applied here, except to bring an action. Each
  "within n days" is the test `day ≤ start + n`.
* Arts. 164 n.º 2, 164-B, 170 n.º 1 and 186-K n.º 1: to bring the action is an act in court, before
  any procedural period runs, so the end passes from a Sunday, a holiday or the judicial holidays
  (Código Civil, arts. 279 e) and 296; `dentroEmJuizo`). The other reading: the application may be
  filed during the judicial holidays, so they are not equated to Sundays. The action of
  art. 186-K is urgent too (art. 26 n.º 1 i)).
* Arts. 164 n.º 2 and 170 n.º 1: the "15 dias" are kept as 15 days, because the text gives a number.
  The other reading: they are the two weeks of Código Civil, art. 279 d).
* Art. 164 n.º 2: "antes de passados 5 anos" includes the corresponding day, because the years pass
  at the end of it (Código Civil, art. 279 c)).
* Facts left to judgment ("fundamento", "manifestamente", "se tal se mostrar compatível") are `Bool` inputs.
  Lengths of extensions the statute leaves to the judge (art. 90 n.º 1) are parameters.
* Art. 2 n.º 1 "Os menores com 16 anos": read as 16 years or more (`capacidade_leitura_literal`: read literally, a
  17-year-old falls in no rule of art. 2).
* Art. 3 n.º 3: "não forem conhecidos a residência ou o local de trabalho": read as neither known; the reading "either
  unknown" is `edital_leituras`.
* Art. 8 n.º 3: "entre a notificação ... e a notificação da decisão": the days strictly between the two notifications.
  If no decision has been notified, the suspension is still running.
* Art. 148 n.º 2 "passado um ano": the year is complete at the end of the anniversary day, so a new request is
  admissible from the day after (`remicao_leituras`).
* Art. 164 n.º 2: the five-year cap and the 20 days apply to the ordinary case, the 15 days from the session to the
  election of the corpos gerentes. Art. 164-B (10 days from the election, or from knowledge of the irregularity if
  later) covers the "actos eleitorais" of the same bodies. The two provisions overlap whenever one election is both a
  resolution and an electoral act; `eleicao_164_164B` gives the dates on which they disagree. Not reported as a finding:
  the text can be read as giving 164 to deliberations about the election (e.g. the rules) and 164-B to the voting.
* Art. 163 n.º 2: the 10 days run for the justification only; the text sets no time for convening itself.
* Art. 186-M: the 10 days are counted from the end of the period for the defence (the text gives no start).
* Art. 186-N n.º 2 and 186-O n.º 5: the 30 days run from a start date given as input (the text gives none).

## Findings
None.

## Left out
Art. 87 n.ºs 1 and 2 (references to the Código de Processo Civil, so only n.º 3 is encoded), art. 163 n.º 4 (the judge's
discretion on date, place and chair), art. 186-E n.º 4 (content of the decision, left to the judge), art. 186-L n.º 3
(form of the pleadings), 186-N n.º 1 (judge's power to decide), 186-O n.ºs 1, 2 (revoked), 6 and 7 (oral pleading, form of
the judgment), art. 142 n.º 5 beyond the rule on keeping acts, art. 148 n.ºs 3 and 4 (clerical steps).
-/

namespace Law.Acts.DL_480_1999.P001

open Law

/-- `d` is within `n` days after `start` (nominal counting). -/
def within (start n d : Nat) : Bool := start ≤ d && d ≤ start + n

/-- As `within`, for an act in court: the end passes from a Sunday, a holiday or the judicial
holidays. -/
def dentroEmJuizo (start n d : Nat) : Bool :=
  start ≤ d && d ≤ Prazos.ccEndJuizo Prazos.calendario (start + n) 0

/-! ## Art. 2 — capacity of minors -/

/-- How a minor sues. -/
inductive Representacao where
  | pessoalmente | ministerioPublico | representanteLegal
  deriving DecidableEq, Repr

/-- Source: DL 480/1999 [anexo] art. 2 n.ºs 1, 2 (vigor 1900-01-01) "Os menores com 16 anos podem estar por si em juízo como
autores." / "Os menores que ainda não tenham completado 16 anos são representados pelo Ministério Público quando se
verificar que o seu representante legal não acautela judicialmente os seus interesses." Who acts for a minor author. -/
def representacaoMenorAutor (idade : Nat) (representanteAcautela : Bool) : Representacao :=
  if 16 ≤ idade then .pessoalmente
  else if representanteAcautela then .representanteLegal else .ministerioPublico

/-- Source: DL 480/1999 [anexo] art. 2 n.º 3 (vigor 1900-01-01) "Se o menor perfizer os 16 anos na pendência da causa e requerer a sua
intervenção directa na acção, cessa a representação." -/
def cessaRepresentacao (idadeNaPropositura idadeAgora : Nat) (requereuIntervencaoDirecta : Bool) : Bool :=
  idadeNaPropositura < 16 && 16 ≤ idadeAgora && requereuIntervencaoDirecta

/-- Under n.º 1 and n.º 2 the MP represents only children under 16. -/
theorem mp_so_abaixo_de_16 (i : Nat) (b : Bool) :
    representacaoMenorAutor i b = .ministerioPublico → i < 16 := by
  unfold representacaoMenorAutor; split <;> simp_all <;> split <;> simp_all

/-- Literal reading of n.º 1 ("com 16 anos" = exactly 16): a 17-year-old is covered by no paragraph. -/
theorem capacidade_leitura_literal :
    ∃ idade : Nat, ¬ (idade = 16) ∧ ¬ (idade < 16) := ⟨17, by decide, by decide⟩

/-- The representation never ends before the child turns 16, whatever he asks. -/
theorem cessa_exige_16 (a b : Nat) (r : Bool) (h : cessaRepresentacao a b r = true) : 16 ≤ b := by
  unfold cessaRepresentacao at h; simp at h; omega

/-! ## Art. 3 — group of workers -/

/-- Manner of notifying an interested worker. -/
inductive Notificacao where
  | normal | edital
  deriving DecidableEq, Repr

/-- Source: DL 480/1999 [anexo] art. 3 n.º 2 (vigor 1900-01-01) "o autor deve identificar os demais interessados, que são notificados,
antes de ordenada a citação do réu, para, no prazo de 10 dias, intervirem na acção." The citation may be ordered only
after the notifications; the 10 days need not have elapsed (reading). -/
def podeOrdenarCitacao3 (identificouInteressados todosNotificados : Bool) : Bool :=
  identificouInteressados && todosNotificados

/-- Source: DL 480/1999 [anexo] art. 3 n.º 2 (vigor 1900-01-01) "no prazo de 10 dias, intervirem na acção": intervention of an
interested worker on day `d`, notified on day `n`. -/
def intervencaoTempestiva3 (notif d : Nat) : Bool := within notif 10 d

/-- Source: DL 480/1999 [anexo] art. 3 n.º 1 (vigor 1900-01-01) "Se o trabalho for prestado por um grupo de pessoas, pode qualquer delas
fazer valer a sua quota-parte do interesse, embora este tenha sido colectivamente fixado." -/
def podeFazerValerQuota3 (trabalhoPorGrupo membroDoGrupo : Bool) : Bool := trabalhoPorGrupo && membroDoGrupo

/-- Source: DL 480/1999 [anexo] art. 3 n.º 3 (vigor 1900-01-01) "Os interessados de que não forem conhecidos a residência ou o local de
trabalho são notificados editalmente, com dispensa de publicação de anúncios." Neither known: edital. -/
def formaNotificacao3 (residenciaConhecida localTrabalhoConhecido : Bool) : Notificacao :=
  if !residenciaConhecida && !localTrabalhoConhecido then .edital else .normal

/-- The alternative reading: edital as soon as one of the two is unknown. -/
def formaNotificacao3Alt (residenciaConhecida localTrabalhoConhecido : Bool) : Notificacao :=
  if !residenciaConhecida || !localTrabalhoConhecido then .edital else .normal

/-- The two readings differ exactly when one of the two is known and the other is not. -/
theorem edital_leituras (r l : Bool) :
    formaNotificacao3 r l ≠ formaNotificacao3Alt r l ↔ r ≠ l := by
  cases r <;> cases l <;> decide

/-- Source: DL 480/1999 [anexo] art. 3 n.º 4 (vigor 1900-01-01) "Sendo a acção intentada por um ou alguns dos trabalhadores, cabe ao
Ministério Público a defesa dos interesses dos trabalhadores que não intervierem por si." -/
def mpDefendeInteresses3 (accaoPorUmOuAlgunsTrabalhadores trabalhadorInterveioPorSi : Bool) : Bool :=
  accaoPorUmOuAlgunsTrabalhadores && !trabalhadorInterveioPorSi

/-! ## Art. 5 — standing of collective structures -/

/-- Cases in which a union may sue in the place of workers (n.º 2). -/
inductive CasoSubstituicao where
  | medidaContraCorposGerentesOuCargo   -- a)
  | medidaContraAssociadoRepresentanteEleito -- b)
  | violacaoGeneralidadeDireitosIndividuais -- c)
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 480/1999 [anexo] art. 5 n.º 1 (vigor 2010-01-01) "As associações sindicais e de empregadores são partes legítimas como
autoras nas acções relativas a direitos respeitantes aos interesses colectivos que representam." -/
def legitimaInteressesColectivos5 (associacaoSindicalOuEmpregadores accaoRespeitaInteressesColectivosQueRepresenta : Bool) : Bool :=
  associacaoSindicalOuEmpregadores && accaoRespeitaInteressesColectivosQueRepresenta

/-- Source: DL 480/1999 [anexo] art. 5 n.º 3 (vigor 2010-01-01) "presume-se a autorização do trabalhador a quem a associação sindical
tenha comunicado por escrito a intenção de exercer o direito de acção em sua representação e substituição, com indicação
do respectivo objecto, se o trabalhador nada declarar em contrário, por escrito, no prazo de 15 dias."
`declContrario` is the day (counted from the communication) of a written contrary declaration, if any. -/
def autorizacaoPresumida5 (comunicouPorEscrito indicouObjecto : Bool) (declContrario : Option Nat) : Bool :=
  comunicouPorEscrito && indicouObjecto &&
    (match declContrario with | none => true | some d => decide (15 < d))

/-- Source: DL 480/1999 [anexo] art. 5 n.º 2 (vigor 2010-01-01) "As associações sindicais podem exercer, ainda, o direito de acção, em
representação e substituição de trabalhadores que o autorizem: a) ... corpos gerentes ... b) ... associados que sejam
representantes eleitos ... c) ... violação, com carácter de generalidade, de direitos individuais de idêntica natureza".
Authorization is express or presumed (n.º 3). -/
def sindicatoPodeSubstituir5 (caso : CasoSubstituicao) (autorizacaoExpressa : Bool)
    (comunicouPorEscrito indicouObjecto : Bool) (declContrario : Option Nat) : Bool :=
  caso != .outro &&
    (autorizacaoExpressa || autorizacaoPresumida5 comunicouPorEscrito indicouObjecto declContrario)

/-- Role of the worker in the case. -/
inductive PapelTrabalhador where
  | parteNormal | soAssistente
  deriving DecidableEq, Repr

/-- Source: DL 480/1999 [anexo] art. 5 n.º 4 (vigor 2010-01-01) "Verificando-se o exercício do direito de acção nos termos do n.º 2, o
trabalhador só pode intervir no processo como assistente." -/
def papelTrabalhador5 (accaoSindicalSubstituicao : Bool) : PapelTrabalhador :=
  if accaoSindicalSubstituicao then .soAssistente else .parteNormal

/-- Source: DL 480/1999 [anexo] art. 5 n.º 5 (vigor 2010-01-01) "as respectivas associações podem intervir como assistentes dos seus
associados, desde que exista da parte dos interessados declaração escrita de aceitação da intervenção." -/
def associacaoPodeAssistir5 (interessesIndividuais associado declaracaoEscritaDeAceitacao : Bool) : Bool :=
  interessesIndividuais && associado && declaracaoEscritaDeAceitacao

/-- Source: DL 480/1999 [anexo] art. 5 n.º 6 (vigor 2010-01-01) "As estruturas de representação colectiva dos trabalhadores são parte
legítima como autor nas acções em que estejam em causa a qualificação de informações como confidenciais ou a recusa de
prestação de informação ou de realização de consultas por parte do empregador." -/
def estruturaTemLegitimidade5 (estruturaRepresentacaoColectiva qualificacaoConfidencialOuRecusaInformacaoOuConsulta : Bool) : Bool :=
  estruturaRepresentacaoColectiva && qualificacaoConfidencialOuRecusaInformacaoOuConsulta

/-- A written contrary declaration on day 15 defeats the presumption; on day 16 it does not. -/
theorem presuncao_dia_15_16 :
    autorizacaoPresumida5 true true (some 15) = false ∧ autorizacaoPresumida5 true true (some 16) = true := by decide

/-- Without a written communication indicating the object there is no presumption, whatever happens. -/
theorem sem_comunicacao_sem_presuncao (o : Bool) (d : Option Nat) :
    autorizacaoPresumida5 false o d = false ∧ autorizacaoPresumida5 true false d = false := by
  simp [autorizacaoPresumida5]

/-- Outside the three cases of n.º 2, authorization (even express) does not give the union a right to sue in the worker's place. -/
theorem substituicao_so_nos_casos (a c o : Bool) (d : Option Nat) :
    sindicatoPodeSubstituir5 .outro a c o d = false := by
  simp [sindicatoPodeSubstituir5]

/-! ## Art. 8 — refusal of patronage -/

/-- The MP's position on a request for patronage. -/
inductive Recusa where
  | obrigatoria | facultativa | semRecusa
  deriving DecidableEq, Repr

/-- Source: DL 480/1999 [anexo] art. 8 n.º 1 (vigor 1900-01-01) "O Ministério Público deve recusar o patrocínio a pretensões que repute
infundadas ou manifestamente injustas e pode recusá-lo quando verifique a possibilidade de o autor recorrer aos serviços
do contencioso da associação sindical que o represente." -/
def recusaPatrocinio8 (reputaInfundadaOuManifestamenteInjusta possibilidadeContenciosoSindical : Bool) : Recusa :=
  if reputaInfundadaOuManifestamenteInjusta then .obrigatoria
  else if possibilidadeContenciosoSindical then .facultativa else .semRecusa

/-- Source: DL 480/1999 [anexo] art. 8 n.º 2 (vigor 1900-01-01) "deve notificar imediatamente o interessado de que pode reclamar, dentro de 15
dias, para o imediato superior hierárquico." Complaint on day `d`, refusal notified on day `n`. -/
def reclamacaoTempestiva8 (notifRecusa d : Nat) : Bool := within notifRecusa 15 d

/-- Source: DL 480/1999 [anexo] art. 8 n.º 3 (vigor 1900-01-01) "Os prazos de propositura da acção e de prescrição não correm entre a
notificação a que se refere o número anterior e a notificação da decisão que vier a ser proferida sobre a reclamação."
Is day `t` suspended, given the notification of the refusal and (if any) of the decision on the complaint. -/
def suspenso8 (notifRecusa : Nat) (notifDecisao : Option Nat) (t : Nat) : Bool :=
  notifRecusa < t && (match notifDecisao with | none => true | some e => decide (t < e))

/-- Days that count against the period of bringing the action (or prescription) in `(t0, t1]`. -/
def diasContados8 (notifRecusa : Nat) (notifDecisao : Option Nat) (t0 t1 : Nat) : Nat :=
  ((List.range (t1 - t0)).filter (fun i => !suspenso8 notifRecusa notifDecisao (t0 + 1 + i))).length

theorem diasContados8_le (r : Nat) (e : Option Nat) (t0 t1 : Nat) : diasContados8 r e t0 t1 ≤ t1 - t0 := by
  unfold diasContados8
  exact Nat.le_trans (List.length_filter_le _ _) (by simp)

/-- A refusal notified after the interval of interest (t1 ≤ r) suspends nothing. -/
theorem sem_suspensao_antes (r : Nat) (e : Option Nat) (t0 t1 : Nat) (h : t1 ≤ r) :
    diasContados8 r e t0 t1 = t1 - t0 := by
  unfold diasContados8
  rw [List.filter_eq_self.mpr]
  · simp
  · intro i hi
    simp at hi
    simp [suspenso8]; omega

/-- Refusal notified on day 10, decision on day 30: of the 35 days 6..40 only the 16 outside days 11..29 count. -/
theorem exemplo_suspensao : diasContados8 10 (some 30) 5 40 = 16 := by decide

/-- The mandatory refusal does not depend on the union alternative. -/
theorem recusa_obrigatoria_independente (p : Bool) :
    recusaPatrocinio8 true p = .obrigatoria := by simp [recusaPatrocinio8]

/-! ## Art. 45 — examination -/

/-- Source: DL 480/1999 [anexo] art. 45 n.º 1 (vigor 2010-01-01) "Apresentado o requerimento, o juiz pode determinar a realização, pela
entidade com competência inspectiva em matéria laboral, de exame sumário às instalações, locais e processos de trabalho,
com vista à detecção dos perigos alegados pelo requerente." The judge's power (after the request is filed). -/
def podeDeterminarExame45 (requerimentoApresentado : Bool) : Bool := requerimentoApresentado

/-- Source: DL 480/1999 [anexo] art. 45 n.º 2 (vigor 2010-01-01) "O relatório do exame ... deve ser apresentado em prazo a fixar pelo juiz,
não superior a 10 dias." A period fixed by the judge is lawful only if it does not exceed 10 days. -/
def prazoRelatorioValido45 (prazoFixado : Nat) : Bool := prazoFixado ≤ 10

/-- The report is on time if filed within the period fixed. -/
def relatorioTempestivo45 (inicio prazoFixado d : Nat) : Bool :=
  prazoRelatorioValido45 prazoFixado && within inicio prazoFixado d

theorem relatorio_max_10 (i p d : Nat) (h : relatorioTempestivo45 i p d = true) : d ≤ i + 10 := by
  simp [relatorioTempestivo45, prazoRelatorioValido45, within] at h; omega

/-! ## Art. 87 — appeals: opinion of the MP -/

/-- Source: DL 480/1999 [anexo] art. 87 n.º 3 (vigor 1900-01-01) "Antes do julgamento dos recursos, o Ministério Público, não sendo patrono ou
representante de qualquer das partes, tem vista no processo para, em 10 dias, emitir parecer sobre a decisão final a
proferir, devendo observar-se, em igual prazo, o contraditório." (n.ºs 1 and 2 refer to the Código de Processo Civil.) -/
def temVistaMP87 (mpPatronoOuRepresentante : Bool) : Bool := !mpPatronoOuRepresentante

/-- Opinion and reply to it ("em igual prazo") are each due within 10 days; `visto` is the day the file goes to the MP, `parecer`
the day the opinion is filed. -/
def parecerTempestivo87 (visto parecer : Nat) : Bool := within visto 10 parecer

/-- The adversarial reply is due within 10 days of the opinion being filed. -/
def contraditorioTempestivo87 (parecer d : Nat) : Bool := within parecer 10 d

/-! ## Art. 90 — execution of non-waivable rights -/

/-- Source: DL 480/1999 [anexo] art. 90 n.º 1 (vigor 2019-10-09) "o autor tem o prazo de 30 dias após o trânsito em julgado da sentença de
condenação em quantia certa, prorrogável pelo juiz, para iniciar a execução do título executivo." The last day, with an
extension `prorrogacao` (in days) granted by the judge. -/
def fimPrazoExecucao90 (transito prorrogacao : Nat) : Nat := transito + 30 + prorrogacao

/-- Source: DL 480/1999 [anexo] art. 90 n.º 2 (vigor 2019-10-09) "Se o autor não iniciar a execução no prazo fixado, e não tiver sido junto
ao processo documento comprovativo da extinção da dívida no prazo referido no número anterior, o tribunal,
oficiosamente, ordena o início da execução". `inicio`: day execution was started; `docExtincao`: day the proof of
extinction of the debt was joined; `hoje`: day of the decision. -/
def tribunalOrdenaExecucao90 (transito prorrogacao : Nat) (inicio docExtincao : Option Nat) (hoje : Nat) : Bool :=
  let fim := fimPrazoExecucao90 transito prorrogacao
  let iniciou := match inicio with | none => false | some d => decide (d ≤ fim)
  let provouExtincao := match docExtincao with | none => false | some d => decide (d ≤ fim)
  fim < hoje && !iniciou && !provouExtincao

/-- Source: DL 480/1999 [anexo] art. 90 n.º 7 (vigor 2019-10-09) "Para o efeito previsto no n.º 2, o requerimento executivo é preenchido pelo
Ministério Público, ao qual cabe ainda, na falta de resposta do exequente e sem prejuízo do disposto no artigo 9.º, a
representação deste na execução." `art9Afasta`: article 9 provides otherwise. -/
def mpRepresentaExequente90 (execucaoOrdenadaOficiosamente exequenteResponde art9Afasta : Bool) : Bool :=
  execucaoOrdenadaOficiosamente && !exequenteResponde && !art9Afasta

/-- A longer extension never brings the court's power forward: if the court may order the execution with extension `q`,
it may with any shorter extension `p`. -/
theorem ordena_mono_prorrogacao (t p q : Nat) (i d : Option Nat) (h : Nat) (hpq : p ≤ q)
    (hq : tribunalOrdenaExecucao90 t q i d h = true) : tribunalOrdenaExecucao90 t p i d h = true := by
  simp only [tribunalOrdenaExecucao90, fimPrazoExecucao90] at hq ⊢
  cases i <;> cases d <;> simp_all <;> omega

/-- The court can act only after the (extended) period has ended, and never if the debt's extinction was proved in time. -/
theorem ordena_apos_fim (t p : Nat) (i d : Option Nat) (h : Nat) (hh : tribunalOrdenaExecucao90 t p i d h = true) :
    t + 30 + p < h := by
  simp [tribunalOrdenaExecucao90, fimPrazoExecucao90] at hh
  exact hh.1.1

/-- Proof of extinction joined in time blocks the order. -/
theorem prova_extincao_bloqueia (t p : Nat) (i : Option Nat) (d h : Nat) (hd : d ≤ t + 30 + p) :
    tribunalOrdenaExecucao90 t p i (some d) h = false := by
  simp [tribunalOrdenaExecucao90, fimPrazoExecucao90, hd]

/-! ## Art. 98 — no claims of creditors -/

/-- When a security right over the attached assets is registered, relative to the attachment. -/
inductive Registo where
  | anterior | posterior | nenhum
  deriving DecidableEq, Repr

/-- An enforcement for payment of a sum. -/
structure Execucao98 where
  quantiaCerta : Bool
  /-- value of the enforcement, in cents -/
  valor : Int
  /-- the attachment is on movables or rights not given in pledge -/
  penhoraMoveisOuDireitosNaoPenhorados : Bool
  /-- the attachment is on the commercial establishment -/
  penhoraEstabelecimentoComercial : Bool

/-- A creditor's claim. -/
structure Credito98 where
  direitoRetencao : Bool
  retencaoInvocadaNoActoDaPenhora : Bool
  garantiaReal : Bool
  registo : Registo

/-- Source: DL 480/1999 [anexo] art. 98 n.º 1 (vigor 1900-01-01) "nas execuções para pagamento de quantia certa, baseadas em qualquer título,
em que o seu valor não exceda a alçada do tribunal de 1.ª instância e a penhora recaia sobre bens móveis ou direitos que
não tenham sido dados de penhor, com excepção do estabelecimento comercial, não é admitida a reclamação de créditos."
`alcada` (cents) is a parameter. -/
def exclusaoReclamacao98 (alcada : Int) (e : Execucao98) : Bool :=
  e.quantiaCerta && decide (e.valor ≤ alcada) && e.penhoraMoveisOuDireitosNaoPenhorados && !e.penhoraEstabelecimentoComercial

/-- Source: DL 480/1999 [anexo] art. 98 n.º 2 (vigor 1900-01-01) "a) Os créditos que gozem de direito de retenção sobre os bens penhorados,
desde que o titular o invoque no acto da penhora; b) Os créditos que sobre os mesmos bens gozem de garantia real, com
registo anterior ou posterior ao registo da penhora." -/
def excepcaoReclamacao98 (c : Credito98) : Bool :=
  (c.direitoRetencao && c.retencaoInvocadaNoActoDaPenhora) ||
  (c.garantiaReal && c.registo != .nenhum)

/-- Source: DL 480/1999 [anexo] art. 98 n.ºs 1, 2 (vigor 1900-01-01) Whether a creditor may claim in the enforcement. -/
def reclamacaoAdmitida98 (alcada : Int) (e : Execucao98) (c : Credito98) : Bool :=
  !exclusaoReclamacao98 alcada e || excepcaoReclamacao98 c

/-- Source: DL 480/1999 [anexo] art. 98 n.º 3 (vigor 1900-01-01) "Os credores com garantia real com registo anterior ao da penhora são
citados para reclamar os seus créditos." -/
def citadoParaReclamar98 (c : Credito98) : Bool := c.garantiaReal && c.registo == .anterior

/-- Source: DL 480/1999 [anexo] art. 98 n.º 4 (vigor 1900-01-01) "Os titulares dos créditos referidos na alínea b) do n.º 2 que registem a
garantia real depois do registo da penhora podem reclamá-los, independentemente de citação, no prazo de 15 dias, contado
da junção aos autos da certidão dos direitos, ónus ou encargos inscritos." -/
def reclamacaoPosterior98Tempestiva (c : Credito98) (juncaoCertidao d : Nat) : Bool :=
  c.garantiaReal && c.registo == .posterior && within juncaoCertidao 15 d

/-- Those cited under n.º 3 can always claim, even when claims are excluded. -/
theorem citados_podem_reclamar (a : Int) (e : Execucao98) (c : Credito98) (h : citadoParaReclamar98 c = true) :
    reclamacaoAdmitida98 a e c = true := by
  simp [citadoParaReclamar98] at h
  simp [reclamacaoAdmitida98, excepcaoReclamacao98, h.1, h.2]

/-- Outside the exclusion, every creditor may claim. -/
theorem fora_da_exclusao (a : Int) (e : Execucao98) (c : Credito98) (h : exclusaoReclamacao98 a e = false) :
    reclamacaoAdmitida98 a e c = true := by simp [reclamacaoAdmitida98, h]

/-- Inside the exclusion, a creditor with neither retention nor registered real security is rejected. -/
theorem simples_rejeitado (a : Int) (e : Execucao98) (h : exclusaoReclamacao98 a e = true) :
    reclamacaoAdmitida98 a e ⟨false, false, false, .nenhum⟩ = false := by
  simp [reclamacaoAdmitida98, excepcaoReclamacao98, h]

/-- A retention right not invoked at the attachment gives no exception, even if the creditor has no other claim. -/
theorem retencao_nao_invocada (a : Int) (e : Execucao98) (h : exclusaoReclamacao98 a e = true) :
    reclamacaoAdmitida98 a e ⟨true, false, false, .nenhum⟩ = false := by
  simp [reclamacaoAdmitida98, excepcaoReclamacao98, h]

/-- The exclusion is monotone in the value: if it applies at a value it applies at every smaller one; at the alçada itself it applies. -/
theorem exclusao_mono (a : Int) (e : Execucao98) (v : Int) (hv : v ≤ e.valor)
    (h : exclusaoReclamacao98 a e = true) : exclusaoReclamacao98 a { e with valor := v } = true := by
  simp only [exclusaoReclamacao98, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at h ⊢
  refine ⟨⟨⟨h.1.1.1, ?_⟩, h.1.2⟩, h.2⟩
  omega

/-- The retention exception applies only to a retention invoked in the act of attachment; a posterior registrant not cited
may still claim only in the 15 days after the certificate: on day 16 it is out of time. -/
theorem prazo_posterior_16 (c : Credito98) (h : c.garantiaReal = true) (hr : c.registo = .posterior) :
    reclamacaoPosterior98Tempestiva c 10 25 = true ∧ reclamacaoPosterior98Tempestiva c 10 26 = false := by
  simp [reclamacaoPosterior98Tempestiva, h, hr, within]

/-! ## Art. 142 — death of the injured worker -/

/-- Source: DL 480/1999 [anexo] art. 142 n.ºs 1, 2 (vigor 1900-01-01) "Logo que haja conhecimento da morte do sinistrado, o Ministério Público
deve averiguar se ela resultou directa ou indirectamente do acidente." / "Se houver elementos para presumir a relação de
causalidade ..., o Ministério Público organiza o processo ... por apenso ao processo principal." -/
def mpOrganizaProcessoApenso142 (conhecimentoDaMorte elementosParaPresumirCausalidade : Bool) : Bool :=
  conhecimentoDaMorte && elementosParaPresumirCausalidade

/-- Source: DL 480/1999 [anexo] art. 142 n.º 3 (vigor 1900-01-01) "Frustrando-se a tentativa de conciliação ou não sendo homologado o acordo,
o Ministério Público deduz, ... sem necessidade de habilitação, o pedido que corresponder aos direitos dos beneficiários
legais do sinistrado." -/
def mpDeduzPedido142 (tentativaFrustrada acordoNaoHomologado : Bool) : Bool :=
  tentativaFrustrada || acordoNaoHomologado

/-- Source: DL 480/1999 [anexo] art. 142 n.º 4 (vigor 1900-01-01) "o réu é notificado para responder no prazo de 10 dias". Response on day `d`. -/
def respostaTempestiva142 (notif d : Nat) : Bool := within notif 10 d

/-- Source: DL 480/1999 [anexo] art. 142 n.º 5 (vigor 1900-01-01) "As novas partes têm de aceitar os articulados das partes que substituem,
mantendo-se os actos e termos já processados, salvo se em manifesta oposição com as novas circunstâncias." Whether an act
already done is kept. -/
def mantemActo142 (emManifestaOposicaoComNovasCircunstancias : Bool) : Bool := !emManifestaOposicaoComNovasCircunstancias

/-! ## Art. 148 — optional redemption -/

/-- Source: DL 480/1999 [anexo] art. 148 n.º 1 (vigor 2019-10-09) "o juiz, ouvidos o Ministério Público e a parte não requerente e efectuadas,
se necessário, diligências sumárias, decide por despacho fundamentado, admitindo ou recusando a remição." The decision
is regular only after both hearings and in a reasoned order. -/
def decisaoRegular148 (ouviuMP ouviuParteNaoRequerente despachoFundamentado : Bool) : Bool :=
  ouviuMP && ouviuParteNaoRequerente && despachoFundamentado

/-- Source: DL 480/1999 [anexo] art. 148 n.º 2 (vigor 2019-10-09) "A remição, depois de recusada, só pode ser pedida de novo passado um ano e só
é concedida quando se provar não subsistir o motivo que fundamentou a recusa." New request on `pedido` after refusal on `recusa`. -/
def novoPedidoAdmissivel148 (recusa pedido : Date) : Bool :=
  Prazos.addMonths recusa 12 < pedido

/-- A new request is granted only when the ground of the refusal is proved to have ceased. -/
def remicaoConcedida148 (provadoNaoSubsisteMotivo : Bool) : Bool := provadoNaoSubsisteMotivo

/-- The alternative reading: the request may be made on the anniversary. -/
def novoPedidoAdmissivel148Alt (recusa pedido : Date) : Bool :=
  Prazos.addMonths recusa 12 ≤ pedido

/-- The readings differ only on the anniversary day. -/
theorem remicao_leituras (r p : Date) :
    novoPedidoAdmissivel148 r p ≠ novoPedidoAdmissivel148Alt r p ↔ p.key = (Prazos.addMonths r 12).key := by
  simp only [novoPedidoAdmissivel148, novoPedidoAdmissivel148Alt]
  have h1 : (Prazos.addMonths r 12 < p) ↔ (Prazos.addMonths r 12).key < p.key := Iff.rfl
  have h2 : (Prazos.addMonths r 12 ≤ p) ↔ (Prazos.addMonths r 12).key ≤ p.key := Iff.rfl
  rw [ne_eq, decide_eq_decide, h1, h2]
  omega

/-- Source: DL 480/1999 [anexo] art. 148 n.º 5 (vigor 2019-10-09) "Nos juízos do trabalho das áreas metropolitanas de Lisboa e do Porto não há lugar
à deprecada para a entrega do capital da remição." -/
def deprecadaExcluida148 (juizoDasAreasMetropolitanasLisboaOuPorto : Bool) : Bool :=
  juizoDasAreasMetropolitanasLisboaOuPorto

/-- Source: DL 480/1999 [anexo] art. 148 n.ºs 3, 4 (vigor 2019-10-09) "Quando a remição for admitida, a secretaria procede ao cálculo do capital"
/ "o processo vai ao Ministério Público, que, após verificar o cálculo, ordena as diligências necessárias à entrega do
capital." The MP orders delivery only after redemption is admitted and the calculation verified. -/
def mpOrdenaEntrega148 (remicaoAdmitida calculoVerificado : Bool) : Bool := remicaoAdmitida && calculoVerificado

/-! ## Art. 163 — convening a general meeting -/

/-- Source: DL 480/1999 [anexo] art. 163 n.º 1 (vigor 1900-01-01) "O requerimento de convocação de assembleia geral ... deve ser acompanhado dos
documentos necessários para prova da legitimidade dos requerentes e da verificação das condições legais ou estatutárias
do requerimento." -/
def requerimentoInstruido163 (provaLegitimidade provaCondicoes : Bool) : Bool := provaLegitimidade && provaCondicoes

/-- Source: DL 480/1999 [anexo] art. 163 n.º 2 (vigor 1900-01-01) "Se pela documentação apresentada reconhecer fundamento ao pedido, o juiz ordena
que a entidade competente ... convoque a assembleia ou justifique, no prazo de 10 dias, a recusa da convocação."
Justification on day `d`, order on day `ordem`. -/
def justificacaoTempestiva163 (ordem d : Nat) : Bool := within ordem 10 d

/-- Source: DL 480/1999 [anexo] art. 163 n.º 3 (vigor 1900-01-01) "Não sendo convocada a assembleia nem apresentada justificação que seja admitida
pelo juiz, este determina que a assembleia se realize, procedendo-se através do tribunal, mas à custa da instituição ou
associação, às formalidades da convocação." The court itself convenes (at the entity's cost) when the meeting was not
convened and no admitted justification (given in time) exists. -/
def tribunalConvoca163 (convocada justificacaoNoPrazo justificacaoAdmitida : Bool) : Bool :=
  !convocada && !(justificacaoNoPrazo && justificacaoAdmitida)

/-- A justification filed late cannot avoid the court's convening. -/
theorem justificacao_tardia (adm : Bool) : tribunalConvoca163 false false adm = true := by
  simp [tribunalConvoca163]

/-! ## Art. 164 and 164-B — annulment of resolutions and electoral acts -/

/-- Source: DL 480/1999 [anexo] art. 164 n.º 1 (vigor 2010-01-01) "As deliberações e outros actos de órgãos de instituições de previdência, associações sindicais,
associações de empregadores ou comissões de trabalhadores viciados por violação da lei, quer de fundo quer de forma, ou
violação dos estatutos podem ser declarados inválidos em acção intentada por quem tenha interesse legítimo, salvo se dos
mesmos couber recurso." -/
def podeImpugnar164 (violaLeiOuEstatutos interesseLegitimo cabeRecurso : Bool) : Bool :=
  violaLeiOuEstatutos && interesseLegitimo && !cabeRecurso

/-- Source: DL 480/1999 [anexo] art. 164 n.º 2 (vigor 2010-01-01) "A acção deve ser intentada no prazo de 20 dias, a contar da data em que o
interessado teve conhecimento da deliberação, mas antes de passados 5 anos sobre esta; se, porém, a acção tiver por fim a
impugnação de deliberações relativas à eleição dos corpos gerentes, o prazo é de 15 dias e conta-se sempre a partir da data
da sessão em que tenham sido tomadas essas deliberações." `eleicao`: the resolution concerns the election of the governing
bodies. -/
def accaoTempestiva164 (eleicao : Bool) (sessao conhecimento propositura : Date) : Bool :=
  if eleicao then
    dentroEmJuizo sessao.toDays 15 propositura.toDays
  else
    dentroEmJuizo conhecimento.toDays 20 propositura.toDays &&
      Prazos.ateFimEmJuizo (Prazos.addMonths sessao 60) propositura

/-- The 20 days end on 27 July 2025, in the judicial holidays: the last day is 1 September. The five
years of the second case end on 1 August 2025, and pass in the same way. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (accaoTempestiva164 false ⟨2025, 7, 1⟩ ⟨2025, 7, 7⟩) =
      [true, false] ∧
    [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (accaoTempestiva164 false ⟨2020, 8, 1⟩ ⟨2025, 8, 20⟩) =
      [true, false] := by
  decide +kernel

/-- Source: DL 480/1999 [anexo] art. 164 n.º 3 (vigor 2010-01-01) "A petição inicial da acção deve ser acompanhada de documento comprovativo do teor da
deliberação ou, não sendo possível, do oferecimento da prova que o requerente possuir a esse respeito." -/
def peticaoInstruida164 (documento impossivelDocumento ofereceuProva : Bool) : Bool :=
  documento || (impossivelDocumento && ofereceuProva)

/-- Source: DL 480/1999 [anexo] art. 164-B (vigor 2010-01-01) "Os actos eleitorais para os órgãos das entidades referidas nesta secção podem ser impugnados com fundamento
na sua ilegalidade por quem tenha ficado vencido na respectiva eleição, no prazo de 10 dias a contar dessa eleição ou do
conhecimento da irregularidade, se posterior." -/
def impugnacaoEleitoral164B (vencido ilegalidade : Bool) (eleicao conhecimentoIrregularidade propositura : Date) : Bool :=
  let inicio := max eleicao.toDays conhecimentoIrregularidade.toDays
  vencido && ilegalidade && dentroEmJuizo inicio 10 propositura.toDays

/-- The 10 days end on 24 July 2025, in the judicial holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map
    (impugnacaoEleitoral164B true true ⟨2025, 7, 14⟩ ⟨2025, 7, 14⟩) = [true, false] := by
  decide +kernel

/-- Example: the 5-year cap bites: known and sued within 20 days, but more than five years after the resolution. -/
theorem cap_cinco_anos :
    accaoTempestiva164 false ⟨2015, 3, 1⟩ ⟨2020, 3, 10⟩ ⟨2020, 3, 20⟩ = false ∧
    accaoTempestiva164 false ⟨2015, 3, 1⟩ ⟨2020, 2, 10⟩ ⟨2020, 2, 20⟩ = true := by decide +kernel

/-- For an election the period starts at the session, whatever the date of knowledge: a member who only learns of it on day 16 is out of time. -/
theorem eleicao_conta_da_sessao :
    accaoTempestiva164 true ⟨2024, 5, 1⟩ ⟨2024, 5, 16⟩ ⟨2024, 5, 17⟩ = false ∧
    accaoTempestiva164 false ⟨2024, 5, 1⟩ ⟨2024, 5, 16⟩ ⟨2024, 5, 17⟩ = true := by decide +kernel

/-- Same election, session and knowledge on 1 May: art. 164 allows an action on 14 May, art. 164-B does not (10 days). On the
reading that one election falls under both articles they disagree for days 11 to 15. -/
theorem eleicao_164_164B :
    accaoTempestiva164 true ⟨2024, 5, 1⟩ ⟨2024, 5, 1⟩ ⟨2024, 5, 14⟩ = true ∧
    impugnacaoEleitoral164B true true ⟨2024, 5, 1⟩ ⟨2024, 5, 1⟩ ⟨2024, 5, 14⟩ = false ∧
    impugnacaoEleitoral164B true true ⟨2024, 5, 1⟩ ⟨2024, 5, 1⟩ ⟨2024, 5, 10⟩ = true := by
  decide +kernel

/-- Art. 164-B: knowledge of the irregularity after the election moves the start. -/
theorem irregularidade_posterior :
    impugnacaoEleitoral164B true true ⟨2024, 5, 1⟩ ⟨2024, 5, 20⟩ ⟨2024, 5, 28⟩ = true := by
  decide +kernel

/-! ## Art. 165, 170, 171 — service, defence, disciplinary appeal -/

/-- Source: DL 480/1999 [anexo] art. 165 n.º 2 (vigor 2010-01-01) "O réu pode contestar no prazo de 10 dias". Defence on day `d`, service on `citacao`. -/
def contestacaoTempestiva165 (citacao d : Nat) : Bool := within citacao 10 d

/-- Source: DL 480/1999 [anexo] art. 165 n.ºs 1, 2 (vigor 2010-01-01) "ordena que este apresente os documentos relativos à situação objecto de
impugnação que ainda não tenham sido juntos aos autos" / "ainda que não conteste, deve enviar ao tribunal os documentos
referidos no número anterior." The duty does not depend on defending. -/
def deveEnviarDocumentos165 (_contestou : Bool) (documentosAindaNaoJuntos : Bool) : Bool := documentosAindaNaoJuntos

/-- Source: DL 480/1999 [anexo] art. 170 n.º 1 (vigor 2019-10-09) "O arguido em processo disciplinar que pretenda impugnar a respetiva decisão deve apresentar no juízo do
trabalho competente o seu requerimento no prazo de 15 dias, contados da notificação da decisão." -/
def impugnacaoDisciplinarTempestiva170 (notifDecisao d : Nat) : Bool :=
  dentroEmJuizo notifDecisao 15 d

/-- The 15 days end on 22 July 2025, in the judicial holidays: the last day is 1 September. -/
example : [Date.toDays ⟨2025, 9, 1⟩, Date.toDays ⟨2025, 9, 2⟩].map
    (impugnacaoDisciplinarTempestiva170 (Date.toDays ⟨2025, 7, 7⟩)) = [true, false] := by
  decide +kernel

/-- Source: DL 480/1999 [anexo] art. 170 n.º 2 (vigor 2019-10-09) "O requerimento é instruído com a notificação da decisão e os documentos que o requerente entenda dever
juntar; no requerimento são requeridas todas as diligências de prova." -/
def requerimentoCompleto170 (juntouNotificacao requereuTodasDiligencias : Bool) : Bool :=
  juntouNotificacao && requereuTodasDiligencias

/-- Source: DL 480/1999 [anexo] art. 171 n.º 1 (vigor 1900-01-01) "A entidade é citada para responder no prazo de 10 dias, devendo juntar o processo disciplinar e podendo requerer diligências
de prova." -/
def respostaTempestiva171 (citacao d : Nat) : Bool := within citacao 10 d

/-- Source: DL 480/1999 [anexo] art. 171 n.º 2 (vigor 1900-01-01) "O envio do processo disciplinar ao tribunal é obrigatório, ainda que não seja apresentada resposta." -/
def deveEnviarProcessoDisciplinar171 (_respondeu : Bool) : Bool := true

/-! ## Art. 184 — written arguments -/

/-- Source: DL 480/1999 [anexo] art. 184 n.º 1 (vigor 1900-01-01) "Os outorgantes são citados para, no prazo de 20 dias, apresentarem as suas alegações por escrito." -/
def alegacoesTempestivas184 (citacao d : Nat) : Bool := within citacao 20 d

/-- Source: DL 480/1999 [anexo] art. 184 n.ºs 2, 3 (vigor 1900-01-01) "Com as alegações é oferecida toda a prova." / "A falta de alegações não tem efeitos
cominatórios." Evidence not offered with the arguments is late; absence of arguments has no deemed admission. -/
def provaAdmitida184 (ofereceuComAlegacoes : Bool) : Bool := ofereceuComAlegacoes

/-- No cominatory effect: a party that did not argue is not deemed to admit anything. -/
def presumeAdmitidoFactos184 (_apresentouAlegacoes : Bool) : Bool := false

/-! ## Art. 186-A, 186-E — confidential information; personality rights -/

/-- Source: DL 480/1999 [anexo] art. 186-A n.º 1 (vigor 2010-01-01) "o autor alega os fundamentos do pedido, indica os pontos de facto que interessa averiguar e requer as
providências que repute convenientes." -/
def requerimentoCompleto186A (alegaFundamentos indicaPontosDeFacto requerProvidencias : Bool) : Bool :=
  alegaFundamentos && indicaPontosDeFacto && requerProvidencias

/-- Source: DL 480/1999 [anexo] art. 186-A n.º 2 (vigor 2010-01-01) "O réu é citado para contestar no prazo de 15 dias." -/
def contestacaoTempestiva186A (citacao d : Nat) : Bool := within citacao 15 d

/-- Source: DL 480/1999 [anexo] art. 186-E n.º 1 (vigor 2019-10-09) "o tribunal designa imediatamente dia e hora para a audiência, a realizar num dos 20 dias subsequentes."
Hearing on day `d`, request filed on day `apresentacao`; the day of filing is not itself a day "subsequent". -/
def audienciaNoPrazo186E (apresentacao d : Nat) : Bool := apresentacao < d && d ≤ apresentacao + 20

/-- Source: DL 480/1999 [anexo] art. 186-E n.º 3 (vigor 2019-10-09) "Na falta de alguma das partes ou se a tentativa de conciliação se frustrar, e independentemente de haver ou não
contestação, o tribunal ordena a produção de prova e, de seguida, decide por sentença sucintamente fundamentada."
Evidence is taken (and the court decides) whenever a party is absent or conciliation fails. -/
def produzProva186E (faltaParte conciliacaoFrustrada : Bool) : Bool := faltaParte || conciliacaoFrustrada

/-- Source: DL 480/1999 [anexo] art. 186-E n.º 5 (vigor 2019-10-09) "Pode ser proferida uma decisão provisória, irrecorrível e sujeita a posterior alteração ou confirmação no próprio
processo, quando o exame das provas oferecidas pelo requerente permitir reconhecer a possibilidade de lesão iminente e irreversível da personalidade física ou moral e se, em alternativa:
a) O tribunal não puder formar uma convicção segura ...; b) Razões justificativas de especial urgência impuserem o
decretamento da providência sem prévia audição da parte contrária." -/
def decisaoProvisoriaAdmissivel186E (possibilidadeLesaoIminenteIrreversivel naoFormaConviccaoSegura urgenciaSemAudicao : Bool) : Bool :=
  possibilidadeLesaoIminenteIrreversivel && (naoFormaConviccaoSegura || urgenciaSemAudicao)

/-- Source: DL 480/1999 [anexo] art. 186-E n.º 6 (vigor 2019-10-09) "Quando não tiver sido ouvido antes da decisão provisória, o réu pode contestar, no prazo de 20 dias, a contar da
notificação da decisão". Defence on day `d`; `ouvidoAntes`: the defendant was heard before the provisional decision. -/
def contestacaoPosProvisoria186E (ouvidoAntes : Bool) (notifDecisao d : Nat) : Bool :=
  !ouvidoAntes && within notifDecisao 20 d

/-- Without a possibility of imminent irreversible harm no provisional decision is possible, whatever the alternatives. -/
theorem provisoria_exige_lesao (a b : Bool) : decisaoProvisoriaAdmissivel186E false a b = false := by
  simp [decisaoProvisoriaAdmissivel186E]

/-- A defendant already heard has no right to the n.º 6 defence. -/
theorem ouvido_sem_contestacao_posterior (n d : Nat) : contestacaoPosProvisoria186E true n d = false := by
  simp [contestacaoPosProvisoria186E]

/-! ## Art. 186-K to 186-O — recognition of the existence of an employment contract -/

/-- Source: DL 480/1999 [anexo] art. 186-K n.º 1 (vigor 2019-10-09) "o Ministério Público dispõe de 20 dias para propor ação de reconhecimento da existência de contrato de trabalho." -/
def accaoRecon186KTempestiva (recepcaoParticipacao d : Nat) : Bool :=
  dentroEmJuizo recepcaoParticipacao 20 d

/-- The 20 days end on 27 July 2025, in the judicial holidays: the last day is 1 September. -/
example : [Date.toDays ⟨2025, 9, 1⟩, Date.toDays ⟨2025, 9, 2⟩].map
    (accaoRecon186KTempestiva (Date.toDays ⟨2025, 7, 7⟩)) = [true, false] := by
  decide +kernel

/-- Source: DL 480/1999 [anexo] art. 186-K n.º 2 (vigor 2019-10-09) "Caso o Ministério Público tenha conhecimento, por qualquer meio, da existência de uma situação análoga ..., comunica-a à
Autoridade para as Condições do Trabalho (ACT), no prazo de 20 dias". Communication on day `d`, knowledge on day `conhecimento`. -/
def comunicacaoACT186KTempestiva (conhecimento d : Nat) : Bool := within conhecimento 20 d

/-- Source: DL 480/1999 [anexo] art. 186-L n.º 2 (vigor 2019-10-09) "O empregador é citado para contestar no prazo de 10 dias." -/
def contestacaoTempestiva186L (citacao d : Nat) : Bool := within citacao 10 d

/-- Source: DL 480/1999 [anexo] art. 186-L n.ºs 1, 4 (vigor 2019-10-09) "Na petição inicial, o Ministério Público expõe sucintamente a pretensão e os respetivos fundamentos, devendo juntar todos
os elementos de prova recolhidos até ao momento." / "...com a expressa advertência de que pode, no prazo de 10 dias, aderir aos
factos apresentados pelo Ministério Público, apresentar articulado próprio e constituir mandatário." The worker's act on day
`d`, notification of the hearing date on day `notifAudiencia`. -/
def actoTrabalhadorTempestivo186L (notifAudiencia d : Nat) : Bool := within notifAudiencia 10 d

/-- The worker's duplicates go out together with the notice of the final hearing; the petition must carry all evidence so far. -/
def peticaoCompleta186L (expoeSucintamente juntouTodaAProvaRecolhida : Bool) : Bool :=
  expoeSucintamente && juntouTodaAProvaRecolhida

/-- Outcome of the failure to defend. -/
inductive Resultado186M where
  | decisaoCondenatoria | apreciacaoNormal
  deriving DecidableEq, Repr

/-- Source: DL 480/1999 [anexo] art. 186-M (vigor 2013-09-01) "Se o empregador não contestar, o juiz profere, no prazo de 10 dias, decisão condenatória, a não ser que ocorram, de forma evidente,
exceções dilatórias ou que o pedido seja manifestamente improcedente." -/
def resultadoFaltaContestacao186M (contestou excepcaoDilatoriaEvidente pedidoManifestamenteImprocedente : Bool) : Resultado186M :=
  if !contestou && !excepcaoDilatoriaEvidente && !pedidoManifestamenteImprocedente then .decisaoCondenatoria else .apreciacaoNormal

/-- The decision is due within 10 days of the end of the period for the defence (reading). -/
def decisao186MTempestiva (fimPrazoContestacao d : Nat) : Bool := within fimPrazoContestacao 10 d

/-- Source: DL 480/1999 [anexo] art. 186-N n.ºs 2, 3 (vigor 2023-05-01) "A audiência final realiza-se dentro de 30 dias" / "As provas são oferecidas na audiência, podendo cada parte indicar até três
testemunhas". The hearing day `d` counted from `inicio` (reading). -/
def audienciaFinal186NTempestiva (inicio d : Nat) : Bool := within inicio 30 d

/-- Number of witnesses a party may indicate (n.º 3: up to three). -/
def testemunhasAdmitidas186N (indicadas : Nat) : Nat := min indicadas 3

/-- Source: DL 480/1999 [anexo] art. 186-O n.º 3 (vigor 2019-10-09) "Não é motivo de adiamento a falta, ainda que justificada, de qualquer das partes ou dos seus mandatários." -/
def faltaJustificaAdiamento186O (_faltaDeParteOuMandatario _justificada : Bool) : Bool := false

/-- Who examines the witnesses. -/
inductive Inquiridor where
  | mandatarios | juiz
  deriving DecidableEq, Repr

/-- Source: DL 480/1999 [anexo] art. 186-O n.º 4 (vigor 2019-10-09) "Quando as partes não tenham constituído mandatário judicial ou este não comparecer, a inquirição das testemunhas é efetuada pelo juiz." -/
def inquiridor186O (constituiuMandatario mandatarioCompareceu : Bool) : Inquiridor :=
  if constituiuMandatario && mandatarioCompareceu then .mandatarios else .juiz

/-- Source: DL 480/1999 [anexo] art. 186-O n.º 5 (vigor 2019-10-09) "Se ao juiz parecer indispensável, para boa decisão da causa, que se proceda a alguma diligência, suspende a audiência ... e marca logo dia
para a sua continuação, devendo o julgamento concluir-se dentro de 30 dias." Conclusion on day `d`, trial started on day `inicio` (reading). -/
def julgamentoConcluidoNoPrazo186O (inicio d : Nat) : Bool := within inicio 30 d

/-- Source: DL 480/1999 [anexo] art. 186-O n.ºs 8, 9 (vigor 2019-10-09) "A sentença que reconheça a existência de um contrato de trabalho fixa a data do início da relação laboral." / "A decisão
proferida é comunicada oficiosamente pelo tribunal ao trabalhador, à ACT e ao Instituto da Segurança Social, I. P." -/
inductive Destinatario where
  | trabalhador | act | iss
  deriving DecidableEq, Repr

def comunicacaoSentenca186O (reconheceContrato : Bool) : List Destinatario :=
  if reconheceContrato then [.trabalhador, .act, .iss] else []

end Law.Acts.DL_480_1999.P001
