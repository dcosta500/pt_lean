import Law.Common
import Law.Prazos.Counting

/-!
# CPTA (Lei 15/2002, anexo): execution of annulment judgments, arbitration agreements, yearly report to the Commission

## Articles formalized
CPTA 175 (time limit to execute, legitimate causes of non-execution), 176 (petition for execution), 177 (course of the
proceedings), 178 (compensation for legitimate non-execution), 179 (judicial decision and what follows its breach),
184 (who grants an arbitration agreement, and when), 188 (yearly report to the European Commission).

## Modelling choices and readings
* Days are `Date.toDays` numbers and every count is made on a calendar `C : Cal` (`Law.Prazos.Counting`), so holidays
  and closures are parameters. A "prazo procedimental" (175) and the period of 184 for the Administration are counted
  with `cpaEnd … false` (CPA 87: working days). The periods of 177 and of 178 n.º 1 run in court and are counted with
  `cpcEnd … false` (CPC 138: continuous, suspended in judicial holidays; these cases are not in the list of urgent
  cases of CPTA 36 n.º 1). 178 n.º 3 and 179 n.º 4 do not say how their 30 days are counted, so the counting rule is
  the argument `conta`.
* CPTA 160 (outside this batch): the period to execute runs from the judgment becoming final, or from the notification
  of the decision giving a pending appeal merely devolutive effect. That day is the input `inicio`.
* CPTA 175 n.º 2 refers to 163, whose n.º 3 sends to the period of 162 n.º 1 (90 days). Here the corresponding period is
  that of 175 n.º 1, also 90 days, as 176 n.º 2 confirms ("notificação da invocação … a que se refere o mesmo preceito").
* CPTA 176 n.º 2, "um ano": ends on the corresponding day (CC 279 c)) and, the petition being an act done in court, an
  end on a Sunday, holiday or in judicial holidays moves to the next open day (CC 279 e)). "ou da notificação": if the
  cause was notified in time the year runs from the notification, otherwise from the end of the period. n.º 1 speaks of
  no execution "no prazo"; we read n.ºs 2, 6 and 7 as letting the petition be filed once the cause is notified,
  without waiting for the rest of the 90 days.
* CPTA 176 n.º 3: the acts and operations must be specified whenever execution is asked for; a petition that only asks
  for the compensation of n.º 7 has no execution to specify.
* CPTA 177 n.º 4 says what follows when the plaintiff does not agree with the defence; n.º 3 what follows when the
  agreement is with a legitimate cause. Agreement with any other defence, or agreement without asking for compensation,
  has no rule and is returned as `naoRegulado`.
* CPTA 184: the 30 days are stated in n.º 1 for the State; n.ºs 2 and 3 extend only "a competência". Whether the period
  binds the other bodies too is a reading parameter (`prazoSoEstado`).
* CPTA 188: "nesses processos" is read literally as the cases brought in the preceding year.
* What is left to judgment or to another act is a named input: validity of grounds, reasonableness of the period set by
  the court, foreseeability of an agreement, public values of CPTA 9 n.º 2.

## Findings
* CPTA 175 n.º 3 gives 30 days to pay, but 176 n.ºs 1 and 2 open the petition and count its year only from "o prazo
  estabelecido no n.º 1", the 90 days. On the letter, a creditor under an annulment judgment faces a debtor already in
  default with no petition available until the 90 days end (`pecuniaria_sem_peticao`, dates in `pecuniaria_exemplo`).
  CPTA 170 n.º 2 has the right link, but only for judgments that order payment of a certain sum ("condenem … ao
  pagamento de quantia certa"). Depends on the literal reading; reading "no prazo aplicável" closes the gap
  (`pecuniaria_com_peticao`).
* CPTA 188 n.º 1: each report covers the cases brought "durante o ano anterior" and the decisions given "nesses
  processos". A decision given after 1 March of the year after the case was brought falls in no timely report
  (`decisao_nunca_comunicada`). Depends on reading "nesses processos" as those same cases, as the grammar says, and not
  as every pending case.

## Left out
Joinder of the petition to the main file (176 n.º 2), the daily amount of the compulsory penalty (169 n.º 2), the
procedures of CPTA 166 and 172 beyond the point where they take over, partial causes of non-execution (163 n.º 2), the
service that collects the data for the report (188 n.º 2).
-/

namespace Law.Acts.Lei_15_2002.P004

open Law Law.Date
open Law.Prazos (Cal cpaEnd cpcEnd roll addC addMonths ccJuizoOpen roll_ge addC_strict addC_mono_k firstFrom_le_of pt)

/-! ## CPTA 175 — time limit and legitimate causes of non-execution -/

/-- What the execution of the annulment judgment consists of. -/
inductive Objeto
  | quantiaPecuniaria
  | outro
  deriving DecidableEq

/-- Source: Lei 15/2002 [anexo] art. 175 n.ºs 1 e 3 (vigor 2015-12-01). Maximum period to execute, in procedural days:
30 when execution is the payment of a sum of money, 90 otherwise. -/
def diasParaExecutar : Objeto → Nat
  | .quantiaPecuniaria => 30
  | .outro => 90

/-- Source: Lei 15/2002 [anexo] art. 175 n.ºs 1 e 3 (vigor 2015-12-01). Last day to execute, counted as a "prazo
procedimental" from `inicio`. -/
def fimParaExecutar (C : Cal) (o : Objeto) (inicio : Nat) : Nat := cpaEnd C false inicio (diasParaExecutar o)

/-- The two grounds that CPTA 163 n.º 1 admits. -/
inductive Fundamento
  | impossibilidadeAbsoluta
  | excecionalPrejuizoInteressePublico
  deriving DecidableEq

/-- Invocation of a legitimate cause of non-execution by the Administration. -/
structure Invocacao where
  /-- `none`: the facts amount to neither ground of 163 n.º 1. -/
  fundamento : Option Fundamento
  fundamentada : Bool
  /-- Day on which the interested party was notified of it, with its grounds. -/
  notificadaEm : Nat
  /-- The facts arose later, or could not be invoked at the proper time in the main proceedings (163 n.º 3). -/
  superveniente : Bool

/-- Conditions of CPTA 163 (grounds, reasons, notification by the last day `fim`), with the requirement of later facts
switched on or off by `exigeSuperveniencia`. -/
def invocacaoRegular (exigeSuperveniencia : Bool) (fim : Nat) (i : Invocacao) : Bool :=
  i.fundamento.isSome && i.fundamentada && decide (i.notificadaEm ≤ fim) && (!exigeSuperveniencia || i.superveniente)

/-- Source: Lei 15/2002 [anexo] art. 175 n.ºs 2 e 3 (vigor 2015-12-01). A legitimate cause is validly invoked as in
CPTA 163 but without requiring later facts, and never when the execution is the payment of a sum of money. -/
def causaLegitimaInvocavel (C : Cal) (o : Objeto) (inicio : Nat) (i : Invocacao) : Bool :=
  o != .quantiaPecuniaria && invocacaoRegular false (fimParaExecutar C .outro inicio) i

/-- Source: Lei 15/2002 [anexo] art. 175 n.ºs 1 a 3 (vigor 2015-12-01). Whether on day `t` the Administration is in
breach: the period is over, the judgment had not been fully executed by `t`, and no legitimate cause was validly
invoked. Lack of funds is no excuse, but opens the instalment agreement of 177 n.ºs 6 and 7 (see `semVerba`). -/
def emIncumprimento (C : Cal) (o : Objeto) (inicio : Nat) (inv : Option Invocacao) (executadaEm : Option Nat)
    (t : Nat) : Bool :=
  decide (fimParaExecutar C o inicio < t) && !(executadaEm.any (· ≤ t)) &&
    !(inv.any (causaLegitimaInvocavel C o inicio))

/-! ## CPTA 176 — petition for execution -/

/-- Which period must have passed before the petition: on the letter always that of 175 n.º 1; on the systematic reading
the one that applies to the case (175 n.º 1 or n.º 3). -/
inductive Leitura
  | literal
  | prazoAplicavel
  deriving DecidableEq

/-- Source: Lei 15/2002 [anexo] art. 176 n.ºs 1 e 2 (vigor 2015-12-01). End of the period for voluntary execution that
opens the petition ("no prazo estabelecido no n.º 1 do artigo anterior"), under each reading. -/
def fimEspontanea (l : Leitura) (C : Cal) (o : Objeto) (inicio : Nat) : Nat :=
  match l with
  | .literal => fimParaExecutar C .outro inicio
  | .prazoAplicavel => fimParaExecutar C o inicio

inductive Requerente
  | interessado
  /-- The public prosecutor: plaintiff in the case, or values of CPTA 9 n.º 2 at stake. -/
  | ministerioPublico (foiAutor valoresArt9n2 : Bool)
  | terceiro

/-- Source: Lei 15/2002 [anexo] art. 176 n.º 1 (vigor 2015-12-01). Who may demand execution. -/
def legitimidade : Requerente → Bool
  | .interessado => true
  | .ministerioPublico autor valores => autor || valores
  | .terceiro => false

/-- One year from day `s`, for an act done in court: corresponding day (CC 279 c)), moved to the next day that is not a
Sunday, a holiday or in judicial holidays (CC 279 e)). -/
def umAnoEmJuizo (C : Cal) (s : Nat) : Nat := roll (ccJuizoOpen C) (toDays (addMonths (ofDays s) 12))

/-- Source: Lei 15/2002 [anexo] art. 176 n.º 2 (vigor 2015-12-01). Day from which the year is counted: the notification
of the invocation of a legitimate cause, if made in time, otherwise the end of the period for voluntary execution. -/
def inicioDoAno (fim : Nat) (notificacaoCausa : Option Nat) : Nat :=
  match notificacaoCausa with
  | some n => if n ≤ fim then n else fim
  | none => fim

/-- Source: Lei 15/2002 [anexo] art. 176 n.ºs 1, 2 e 7 (vigor 2015-12-01). Whether a petition filed on day `t` is in time
and admissible: brought by someone entitled, in the court that decided at first instance, after the starting day and
within one year of it, the judgment not having been executed by then. n.º 7: the same period applies to the request for
compensation by a plaintiff who accepts the cause. A notification of a cause is disregarded when the execution is a
payment, since 175 n.º 3 does not allow one to be invoked. -/
def peticaoAdmissivel (l : Leitura) (C : Cal) (o : Objeto) (inicio : Nat) (notificacaoCausa executadaEm : Option Nat)
    (r : Requerente) (tribunalDaPrimeiraInstancia : Bool) (t : Nat) : Bool :=
  let s := inicioDoAno (fimEspontanea l C o inicio) (if o = .quantiaPecuniaria then none else notificacaoCausa)
  legitimidade r && tribunalDaPrimeiraInstancia && !(executadaEm.any (· ≤ t)) &&
    decide (s < t) && decide (t ≤ umAnoEmJuizo C s)

/-- What the plaintiff may ask for in the petition. -/
inductive Pedido
  /-- n.º 3: order to pay sums, deliver things, perform acts of fact or issue administrative acts. -/
  | pagamento | entregaDeCoisa | prestacaoDeFacto | praticaDeAto
  /-- n.º 4: period for compliance, and compulsory penalty on the office holders responsible for executing (169). -/
  | fixacaoDePrazo | sancaoPecuniariaCompulsoria
  /-- n.º 5: nullity of acts contrary to the judgment; annulment of acts that keep the situation created by the annulled
  act, when they do so without valid ground. -/
  | nulidadeDeAto (desconformeComASentenca : Bool)
  | anulacaoDeAto (mantemSituacaoDoAtoAnulado comFundamentoValido : Bool)
  /-- n.º 7: compensation for legitimate non-execution. -/
  | indemnizacaoPorInexecucao
  deriving DecidableEq

/-- Source: Lei 15/2002 [anexo] art. 176 n.ºs 3, 4, 5 e 7 (vigor 2015-12-01). Whether a request may be made.
Compensation for legitimate non-execution supposes that the Administration invoked a cause and the plaintiff accepts it;
it is then fixed under CPTA 166. -/
def pedidoPermitido (causaInvocada concorda : Bool) : Pedido → Bool
  | .pagamento | .entregaDeCoisa | .prestacaoDeFacto | .praticaDeAto => true
  | .fixacaoDePrazo | .sancaoPecuniariaCompulsoria => true
  | .nulidadeDeAto desconforme => desconforme
  | .anulacaoDeAto mantem fundamento => mantem && !fundamento
  | .indemnizacaoPorInexecucao => causaInvocada && concorda

structure Peticao where
  pedidos : List Pedido
  especificaAtosEOperacoes : Bool
  concordaComACausa : Bool
  deduzRazoesDeDiscordancia : Bool
  juntaCopiaDaNotificacao : Bool

/-- Source: Lei 15/2002 [anexo] art. 176 n.ºs 3 a 7 (vigor 2015-12-01). Content required: every request is of a permitted
kind; the acts and operations are specified whenever execution is asked for (n.º 3); if the Administration invoked a
legitimate cause, a copy of its notification is attached and, unless the plaintiff accepts the cause, the reasons for
disagreeing are given (n.º 6). -/
def conteudoRegular (causaInvocada : Bool) (p : Peticao) : Bool :=
  p.pedidos.all (pedidoPermitido causaInvocada p.concordaComACausa) &&
  (p.especificaAtosEOperacoes || p.pedidos.all (· == .indemnizacaoPorInexecucao)) &&
  (!causaInvocada || (p.juntaCopiaDaNotificacao && (p.concordaComACausa || p.deduzRazoesDeDiscordancia)))

/-- With the 31st working day a day on which the service is open, the 30-day period ends before the 90-day one. -/
theorem fim_pecuniaria_antes (C : Cal) (inicio : Nat) (h : C.opn (addC C.biz inicio 31) = true) :
    fimParaExecutar C .quantiaPecuniaria inicio < fimParaExecutar C .outro inicio := by
  have h1 : roll C.opn (addC C.biz inicio 30) ≤ addC C.biz inicio 31 :=
    firstFrom_le_of _ _ _ _ (addC_mono_k _ _ (by omega)) h
  have h2 : addC C.biz inicio 31 < addC C.biz inicio 90 := addC_strict _ _ (by omega)
  have h3 := roll_ge C.opn (addC C.biz inicio 90)
  simp only [fimParaExecutar, diasParaExecutar, cpaEnd, Bool.false_eq_true, ↓reduceIte]
  omega

/-- **Finding.** On the letter of 176 n.ºs 1 and 2, on every day after the 30 days to pay and up to the end of the 90
days of 175 n.º 1, the Administration that has not paid is in breach and nobody may file the petition, whatever
cause of non-execution it may have invoked. -/
theorem pecuniaria_sem_peticao (C : Cal) (inicio t : Nat) (inv : Option Invocacao) (r : Requerente) (trib : Bool)
    (h1 : fimParaExecutar C .quantiaPecuniaria inicio < t) (h2 : t ≤ fimParaExecutar C .outro inicio) :
    emIncumprimento C .quantiaPecuniaria inicio inv none t = true ∧
      peticaoAdmissivel .literal C .quantiaPecuniaria inicio (inv.map (·.notificadaEm)) none r trib t = false := by
  refine ⟨by cases inv <;> simp [emIncumprimento, causaLegitimaInvocavel, h1], ?_⟩
  have : ¬ fimParaExecutar C .outro inicio < t := by omega
  simp [peticaoAdmissivel, inicioDoAno, fimEspontanea, this]

/-- On the other reading the interested party may file as soon as the 30 days are over, for one year. -/
theorem pecuniaria_com_peticao (C : Cal) (inicio t : Nat)
    (h1 : fimParaExecutar C .quantiaPecuniaria inicio < t)
    (h2 : t ≤ umAnoEmJuizo C (fimParaExecutar C .quantiaPecuniaria inicio)) :
    peticaoAdmissivel .prazoAplicavel C .quantiaPecuniaria inicio none none .interessado true t = true := by
  simp [peticaoAdmissivel, inicioDoAno, fimEspontanea, legitimidade, h1, h2]

/-- With the national calendar, for a judgment final on 5 January 2026: payment is due by 16 February, the 90 days end on
13 May, and on the letter the petition is possible only from 14 May. -/
theorem pecuniaria_exemplo :
    fimParaExecutar pt .quantiaPecuniaria (toDays ⟨2026, 1, 5⟩) = toDays ⟨2026, 2, 16⟩ ∧
      fimEspontanea .literal pt .quantiaPecuniaria (toDays ⟨2026, 1, 5⟩) = toDays ⟨2026, 5, 13⟩ := by
  decide +kernel

/-! ## CPTA 177 — course of the proceedings -/

/-- Source: Lei 15/2002 [anexo] art. 177 n.º 1 (vigor 1900-01-01). Who is notified to answer: the entities sued, and the
opposing interested parties whom granting the claim may harm. -/
def notificadoParaContestar (entidadeRequerida contrainteressado podeSerPrejudicado : Bool) : Bool :=
  entidadeRequerida || (contrainteressado && podeSerPrejudicado)

/-- Source: Lei 15/2002 [anexo] art. 177 n.º 1 (vigor 1900-01-01). Last day to answer: 20 days from the notification. -/
def fimContestacao (C : Cal) (notificacao : Nat) : Nat := cpcEnd C false notificacao 20

/-- Source: Lei 15/2002 [anexo] art. 177 n.º 2 (vigor 1900-01-01). Last day to reply, 10 days from the notification to
the plaintiff; there is a reply only if there was an answer. -/
def fimReplica (C : Cal) (houveContestacao : Bool) (notificacao : Nat) : Option Nat :=
  if houveContestacao then some (cpcEnd C false notificacao 10) else none

/-- Source: Lei 15/2002 [anexo] art. 177 n.º 5 (vigor 1900-01-01). Last day for the court to decide: 20 days. The text
does not name the starting day; `conclusao` is the day the case is ready for decision. -/
def fimDecisao (C : Cal) (conclusao : Nat) : Nat := cpcEnd C false conclusao 20

/-- Position of the plaintiff once the period to reply is over. -/
inductive Posicao
  /-- Reply disagreeing, or no reply. -/
  | semConcordancia
  /-- Agrees that there is the legitimate cause invoked in the answer. -/
  | concordaComCausaLegitima (pedeIndemnizacao : Bool)
  /-- Agrees with some other defence. -/
  | concordaComOutraDefesa

inductive Seguimento
  /-- The compensation is fixed under CPTA 166. -/
  | indemnizacao166
  /-- Evidence the court finds necessary, then (if `vistaAosAdjuntos`) simultaneous view by the other judges, then the
  decision. -/
  | instrucaoEDecisao (vistaAosAdjuntos : Bool)
  | naoRegulado
  deriving DecidableEq

/-- Source: Lei 15/2002 [anexo] art. 177 n.ºs 3 e 4 (vigor 1900-01-01). What follows the period to reply. `causaSoNaContestacao`:
the legitimate cause was invoked only in the answer. The view by the other judges takes place only in a collegiate court. -/
def seguimento (causaSoNaContestacao tribunalColegial : Bool) : Posicao → Seguimento
  | .semConcordancia => .instrucaoEDecisao tribunalColegial
  | .concordaComCausaLegitima pede => if causaSoNaContestacao && pede then .indemnizacao166 else .naoRegulado
  | .concordaComOutraDefesa => .naoRegulado

inductive Pagamento
  | imediato
  | aguardaAcordo
  | escalonado
  /-- Payment through the budget allocation of CPTA 172 n.ºs 3 and following. -/
  | regime172
  deriving DecidableEq

/-- Source: Lei 15/2002 [anexo] art. 177 n.ºs 6 e 7 (vigor 1900-01-01). Payment of a sum due, on day `t`. Without funds or
budget cover the entity tells the court, which invites the parties (day `convite`) to agree within 20 days on payment in
instalments; `acordoEm` is the day of the agreement. Without one, CPTA 172 n.ºs 3 and following apply. -/
def semVerba (C : Cal) (haVerbaECabimento : Bool) (convite : Nat) (acordoEm : Option Nat) (t : Nat) : Pagamento :=
  if haVerbaECabimento then .imediato
  else if acordoEm.any (fun a => a ≤ t && a ≤ cpcEnd C false convite 20) then .escalonado
  else if t ≤ cpcEnd C false convite 20 then .aguardaAcordo
  else .regime172

/-! ## CPTA 178 — compensation for legitimate non-execution -/

/-- Source: Lei 15/2002 [anexo] art. 178 n.º 1 (vigor 1900-01-01). Last day for the Administration and the applicant to agree
on the compensation, once the court upholds the cause: 20 days from the notification, plus the extension granted by the
court (`prorrogacao` days), which is possible only if an agreement is foreseeable soon. -/
def fimAcordoIndemnizacao (C : Cal) (notificacao : Nat) (acordoPrevisivelEmBreve : Bool) (prorrogacao : Nat) : Nat :=
  cpcEnd C false notificacao (20 + if acordoPrevisivelEmBreve then prorrogacao else 0)

inductive FixacaoIndemnizacao
  /-- No compensation here: the cause was not upheld. -/
  | naoAplicavel
  | aguardaAcordo
  | porAcordo
  /-- The court fixes it under CPTA 166. -/
  | peloTribunal166
  deriving DecidableEq

/-- Source: Lei 15/2002 [anexo] art. 178 n.ºs 1 e 2 (vigor 1900-01-01). How the compensation is fixed, seen on day `t`, with
`fim` the last day to agree. -/
def fixacaoIndemnizacao (causaProcedente : Bool) (fim : Nat) (acordoEm : Option Nat) (t : Nat) : FixacaoIndemnizacao :=
  if !causaProcedente then .naoAplicavel
  else if acordoEm.any (fun a => a ≤ t && a ≤ fim) then .porAcordo
  else if t ≤ fim then .aguardaAcordo
  else .peloTribunal166

/-- Source: Lei 15/2002 [anexo] art. 178 n.º 3 (vigor 1900-01-01). Whether on day `t` the enforcement proceedings for payment
of a certain sum follow: the Administration did not order payment within 30 days of the agreement, or of the
notification of the decision fixing the compensation (`desde`). `conta` gives the last day of a period. -/
def execucaoParaPagamento (conta : Nat → Nat → Nat) (desde : Nat) (pagamentoOrdenadoEm : Option Nat) (t : Nat) : Bool :=
  decide (conta desde 30 < t) && !(pagamentoOrdenadoEm.any (· ≤ conta desde 30))

/-! ## CPTA 179 — judicial decision -/

inductive Determinacao
  /-- n.º 1: content of the acts and operations, competent organ(s), and a reasonable period set by the court. -/
  | especificaAtosOrgaosEPrazo
  | declaraNulidadeDosDesconformes
  | anulaOsQueMantemSituacaoIlegal
  | sancaoCompulsoriaAosTitulares
  /-- n.º 4: payment within 30 days. -/
  | pagamentoEm30Dias
  deriving DecidableEq

/-- Source: Lei 15/2002 [anexo] art. 179 n.ºs 1 a 4 (vigor 1900-01-01). What the court orders when it upholds the claim.
`mantidaSemFundamento`: there are acts that keep the illegal situation without valid ground. `sancaoJustificada`: the
court finds that a compulsory penalty (CPTA 169) is warranted. -/
def determinacoes (procedente haDesconformes mantidaSemFundamento sancaoJustificada quantiaDevida : Bool) :
    List Determinacao :=
  if procedente then
    [.especificaAtosOrgaosEPrazo] ++
    (if haDesconformes then [.declaraNulidadeDosDesconformes] else []) ++
    (if mantidaSemFundamento then [.anulaOsQueMantemSituacaoIlegal] else []) ++
    (if sancaoJustificada then [.sancaoCompulsoriaAosTitulares] else []) ++
    (if quantiaDevida then [.pagamentoEm30Dias] else [])
  else []

/-- What the court ordered the Administration to do. -/
inductive Prestacao
  | quantia
  | atoDevido (conteudoVinculado : Bool)
  | facto (infungivel : Bool)
  | entregaDeCoisa
  deriving DecidableEq

inductive Remedio
  /-- n.º 4: enforcement proceedings for payment of a certain sum. -/
  | execucaoQuantiaCerta
  /-- n.º 5: judgment producing the effects of the omitted act. -/
  | sentencaSubstitutiva
  /-- n.º 6: compensation for unlawful non-execution, under CPTA 166. -/
  | indemnizacaoInexecucaoIlicita
  deriving DecidableEq

/-- Source: Lei 15/2002 [anexo] art. 179 n.ºs 4 a 6 (vigor 1900-01-01). Remedy that this article attaches to each obligation
once its period has passed without compliance. `none`: the article provides nothing beyond the penalty of n.º 3. -/
def remedio : Prestacao → Option Remedio
  | .quantia => some .execucaoQuantiaCerta
  | .atoDevido true => some .sentencaSubstitutiva
  | .facto true => some .indemnizacaoInexecucaoIlicita
  | .atoDevido false | .facto false | .entregaDeCoisa => none

/-- Source: Lei 15/2002 [anexo] art. 179 n.ºs 1 e 4 (vigor 1900-01-01). Last day to comply: 30 days for a payment, the period
fixed by the court (`fimFixado`) for the rest. `desde` is the day from which the court makes the 30 days run; `conta`
gives the last day of a period. -/
def fimCumprimento (conta : Nat → Nat → Nat) (desde fimFixado : Nat) : Prestacao → Nat
  | .quantia => conta desde 30
  | _ => fimFixado

/-- Source: Lei 15/2002 [anexo] art. 179 n.ºs 4 a 6 (vigor 1900-01-01). Remedy open to the interested party on day `t`, only
after the last day `fim` and only if the Administration has not complied by `t`. -/
def remedioDisponivel (p : Prestacao) (fim : Nat) (cumpridoEm : Option Nat) (t : Nat) : Option Remedio :=
  if fim < t && !(cumpridoEm.any (· ≤ t)) then remedio p else none

/-- Once the period has passed unfulfilled, the article names no remedy exactly for an act with discretion, a fact that
someone else could perform and the delivery of a thing. For these the court's tool in this article is the compulsory
penalty of n.º 3, set in the decision itself. CPTA 167 n.º 5 has delivery and performance by another, but for judgments
that order such things, not for the execution of annulments. -/
theorem sem_remedio_iff (p : Prestacao) (fim t : Nat) (h : fim < t) :
    remedioDisponivel p fim none t = none ↔ p = .atoDevido false ∨ p = .facto false ∨ p = .entregaDeCoisa := by
  have hr : remedioDisponivel p fim none t = remedio p := by simp [remedioDisponivel, h]
  rw [hr]
  cases p with
  | quantia => simp [remedio]
  | atoDevido v => cases v <;> simp [remedio]
  | facto i => cases i <;> simp [remedio]
  | entregaDeCoisa => simp [remedio]

/-! ## CPTA 184 — grant of the arbitration agreement -/

inductive Entidade
  | estado
  | regiaoAutonoma
  | autarquiaLocal
  /-- Any other legal person governed by public law. -/
  | outraPessoaColetivaPublica
  deriving DecidableEq

inductive Orgao
  | membroDoGovernoResponsavelPelaMateria
  | governoRegional
  | orgaoAutarquicoExecutivo
  | presidenteDoOrgaoDirigente
  deriving DecidableEq

/-- Source: Lei 15/2002 [anexo] art. 184 n.ºs 1 a 3 (vigor 2015-12-01). Who grants the arbitration agreement. For the State
it is done by order ("despacho") of the minister. -/
def competenteOutorga : Entidade → Orgao
  | .estado => .membroDoGovernoResponsavelPelaMateria
  | .regiaoAutonoma => .governoRegional
  | .autarquiaLocal => .orgaoAutarquicoExecutivo
  | .outraPessoaColetivaPublica => .presidenteDoOrgaoDirigente

/-- Source: Lei 15/2002 [anexo] art. 184 n.ºs 1 a 3 (vigor 2015-12-01). Last day to decide on the request: 30 days from the
day the interested party files it (`requerimento`). With `prazoSoEstado` the period binds only the State (`none`: this
article sets no period); otherwise it passes to the other bodies together with the competence. -/
def fimOutorga (C : Cal) (prazoSoEstado : Bool) (e : Entidade) (requerimento : Nat) : Option Nat :=
  if prazoSoEstado && e != .estado then none else some (cpaEnd C false requerimento 30)

/-! ## CPTA 188 — yearly report to the European Commission -/

inductive TipoProcesso
  | principal | cautelar | outro
  deriving DecidableEq

structure Processo where
  tipo : TipoProcesso
  intentadoEm : Date
  contenciosoPreContratual : Bool
  /-- Breach of European provisions was raised in the case. -/
  suscitadaViolacaoUE : Bool

/-- Source: Lei 15/2002 [anexo] art. 188 n.º 1 (vigor 2019-11-16). The report of year `ano` is in time if made by 1 March. -/
def informacaoTempestiva (ano : Nat) (em : Date) : Prop := em.y = ano ∧ em ≤ ⟨ano, 3, 1⟩

/-- Source: Lei 15/2002 [anexo] art. 188 n.º 1 (vigor 2019-11-16). Cases covered by the report of year `ano`: main and interim
proceedings on pre-contractual disputes brought during the preceding year, in which breach of European provisions was
raised. -/
def processoAbrangido (ano : Nat) (p : Processo) : Prop :=
  (p.tipo = .principal ∨ p.tipo = .cautelar) ∧ p.intentadoEm.y + 1 = ano ∧
    p.contenciosoPreContratual = true ∧ p.suscitadaViolacaoUE = true

/-- Source: Lei 15/2002 [anexo] art. 188 n.º 1 (vigor 2019-11-16). Decisions covered by the report made on day `em` of year
`ano`: those already given in the cases it covers ("que tenham sido proferidas nesses processos"). -/
def decisaoAbrangida (ano : Nat) (em : Date) (p : Processo) (decisao : Date) : Prop :=
  processoAbrangido ano p ∧ decisao ≤ em

/-- **Finding.** A decision given after 1 March of the year following the one in which the case was brought is covered by
no report made in time, of any year. -/
theorem decisao_nunca_comunicada (p : Processo) (decisao : Date) (h : (⟨p.intentadoEm.y + 1, 3, 1⟩ : Date) < decisao)
    (ano : Nat) (em : Date) (ht : informacaoTempestiva ano em) : ¬ decisaoAbrangida ano em p decisao := by
  rintro ⟨⟨_, hy, _⟩, hd⟩
  obtain ⟨_, hm⟩ := ht
  subst hy
  have a : Date.key ⟨p.intentadoEm.y + 1, 3, 1⟩ < decisao.key := h
  have b : decisao.key ≤ em.key := hd
  have c : em.key ≤ Date.key ⟨p.intentadoEm.y + 1, 3, 1⟩ := hm
  omega

end Law.Acts.Lei_15_2002.P004
