import Law.Common
import Law.Prazos.Counting

/-!
# Código de Processo Civil (Lei 41/2013, anexo), Livro V: special proceedings, arts. 879 to 993

## Articles formalized
CPC 879 (protection of personality), 881, 882, 884, 888 (justification of absence), 907, 908, 909, 913 (caução),
917, 921, 922 (consignação em depósito), 931 (contested divorce: conciliation), 946 (voluntary rendering of accounts),
953, 958 (avarias grossas), 961 (reconstruction of case files), 969, 970, 973 (compensation claims against
magistrates), 981, 982 (review of foreign judgments), 986 (voluntary jurisdiction), 993 (conversion of separation
into divorce).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). Periods in days are counted by CPC 138 (`Law.Prazos.cpcEnd`): the day of the
  event is excluded, judicial holidays suspend, and an end on a closed day moves to the next open day. `urg` says
  whether the process is one the law treats as urgent (no suspension). `C` is any court calendar.
* For defence periods that start with a *citação*, the *dilação* of CPC 245 is a parameter `dil` (days) and is counted
  together with the period (CPC 142). Late practice against a multa (139 n.º 5) and justo impedimento are not applied.
* Periods in months or a year end on the corresponding day (`Law.Prazos.addMonths`).
* Where an article gives a period but not its starting event (888 n.º 3, 961, 970 n.º 2, 982, 986 n.º 3), the starting
  day is a parameter and the docstring says so.
* CPC 881 n.º 2 / 882: the six months of the éditos are the dilação of the absent person; the 30 days to contest
  follow it. Because the two count as one period (CPC 142) of more than six months, no suspension is applied. CPC 881
  n.º 2 and 883 n.º 2 tie the sentence only to the end of the éditos, so under this reading it may be given while the
  absent person can still contest (`art881_sentenca_antes_do_fim_da_defesa`). This is not reported as a finding: the
  articles can also be read as giving the absent person no time beyond the éditos, or as making the sentence wait.
* CPC 879 n.º 4: "sendo caso disso" is read as qualifying the period for compliance only, so the compulsory penalty is
  always set; it could also be read as qualifying both.
* CPC 931 n.º 2: the text gives the author the right to *request* the waiver of the conciliation attempt and does not
  say what the next step is when it is granted; only the right to request is encoded. (CC 1779 n.º 2, from the same Lei
  3/2023, says "prescindir", to do without the attempt.)
* CPC 970 n.º 2 and 973 n.º 1 send to CPC 657 n.ºs 2 and 3: five days running at the same time for all judges, or five
  days for each judge when copying the file would take too long.
* CPC 993 n.º 4: an opposition on any ground other than reconciliation is treated as no opposition.

## Findings
* CPC 931 n.º 7 refers to "a hipótese a que aludem os n.os 3 e 4", but those numbers were not updated when Lei 3/2023
  art. 3 inserted new n.ºs 2 and 3 and turned the old n.ºs 3 and 4 (agreement to divorce by mutual consent) into n.ºs 5
  and 6 ("5 - (Anterior n.º 3.)", "6 - (Anterior n.º 4.)", "7 - (Anterior n.º 5.)"). The same article did update the
  references to art. 931 made by arts. 990 and 998. Read
  literally, whenever both parties attend and are not reconciled, n.º 7 gives the opposite of the result it needs
  (`art931_remissao_inverte`): in the ordinary contested divorce the defendant would not be notified to contest
  (`art931_literal_sem_notificacao`). Depends on taking "n.os 3 e 4" as the present numbers, the hypothesis being the
  opening words of the present n.º 4 (the present n.º 3 is only a warning given by the judge).

## Left out
The content of the provisions referred to (CPC 292 to 295, 602 to 606, 657, 994 ff., appeal rules), the amount of the
fines (931 n.º 1, 970 n.º 3), the form of notices and file transfers beyond what is stated in each docstring.
-/

namespace Law.Acts.Lei_41_2013.P004

open Law Law.Prazos

/-- Last day of a period of `dias` days that starts with an event (notification, order) on day `evento`. -/
def termo (C : Cal) (urg : Bool) (evento dias : Nat) : Nat := cpcEnd C urg evento dias

/-- Last day of a defence period of `dias` days that starts with a citação on day `citacao`, after a dilação of `dil`
days (both counted as one period). -/
def termoCitacao (C : Cal) (urg : Bool) (citacao dil dias : Nat) : Nat := cpcEnd C urg citacao (dil + dias)

/-- An act, if done at all (`some day`), was done by the last day `fim`. -/
def praticadoAte (ato : Option Nat) (fim : Nat) : Bool :=
  match ato with
  | some t => decide (t ≤ fim)
  | none => false

theorem termo_mono_evento (C : Cal) (urg : Bool) {s s' : Nat} (h : s ≤ s') (n : Nat) :
    termo C urg s n ≤ termo C urg s' n := by
  unfold termo cpcEnd
  apply roll_mono
  cases urg
  · simpa using addC_mono_s _ h n
  · simp; omega

/-! ## CPC 879 — protection of personality -/

/-- Source: Lei 41/2013 [anexo] art. 879 n.º 1 (vigor 1900-01-01). If there is no reason to reject the application at
the outset, the hearing is set at once for one of the 20 days that follow the order; otherwise no hearing is set. -/
def audiencia879 (C : Cal) (urg motivoIndeferimentoLiminar : Bool) (despacho dia : Nat) : Bool :=
  !motivoIndeferimentoLiminar && decide (despacho < dia) && decide (dia ≤ termo C urg despacho 20)

/-- Steps of the hearing in CPC 879 n.ºs 2 and 3. -/
inductive Passo879
  /-- the parties are conciliated. -/
  | conciliacao
  /-- evidence is taken and then a briefly reasoned sentence is given. -/
  | provaESentenca
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 879 n.ºs 2 e 3 (vigor 1900-01-01). Conciliation is tried when compatible with the
object of the dispute; if a party is missing or the attempt fails, evidence is taken and the sentence follows. -/
def passo879 (compativelComObjeto todasPresentes conciliadas : Bool) : Passo879 :=
  if todasPresentes && compativelComObjeto && conciliadas then .conciliacao else .provaESentenca

/-- The compulsory penalty of CPC 879 n.º 4: so much per day of delay, or so much per infringement. -/
inductive Sancao879
  | porDiaDeAtraso (valor : Cents)
  | porInfracao (valor : Cents)

/-- What the court orders when the claim succeeds. -/
structure Condenacao879 where
  /-- the concrete conduct (an identifier; its content is for the judge). -/
  comportamento : Nat
  /-- period for compliance in days, only where the case calls for one. -/
  prazo : Option Nat
  sancao : Sancao879

/-- Source: Lei 41/2013 [anexo] art. 879 n.º 4 (vigor 1900-01-01). Content of a judgment for the applicant: the conduct
always, the period only if the case calls for one, and a compulsory penalty per day or per infringement, whichever the
judge finds more convenient. Nothing is ordered if the claim fails. -/
def decisao879 (procedente : Bool) (comportamento : Nat) (haLugarAPrazo : Bool) (prazo : Nat)
    (maisConvenientePorDia : Bool) (valor : Cents) : Option Condenacao879 :=
  if procedente then
    some ⟨comportamento, if haLugarAPrazo then some prazo else none,
      if maisConvenientePorDia then .porDiaDeAtraso valor else .porInfracao valor⟩
  else none

/-- Source: Lei 41/2013 [anexo] art. 879 n.º 4 (vigor 1900-01-01). Penalty accrued after `diasAtraso` days of delay and
`infracoes` infringements. -/
def sancaoDevida879 (s : Sancao879) (diasAtraso infracoes : Nat) : Cents :=
  match s with
  | .porDiaDeAtraso v => v * diasAtraso
  | .porInfracao v => v * infracoes

/-- Source: Lei 41/2013 [anexo] art. 879 n.º 5 (vigor 1900-01-01). A provisional decision may be given when the evidence
offered allows the court to recognise the possibility of imminent and irreversible harm to the physical or moral
personality and, alternatively, a) the court cannot form a firm conviction about the existence, extent or intensity of
the threat or offence, or b) special urgency requires the measure without first hearing the other party. -/
def decisaoProvisoria879 (possibilidadeLesaoIminenteIrreversivel semConviccaoSegura urgenciaSemAudicao : Bool) : Bool :=
  possibilidadeLesaoIminenteIrreversivel && (semConviccaoSegura || urgenciaSemAudicao)

/-- Source: Lei 41/2013 [anexo] art. 879 n.º 5 (vigor 1900-01-01). The provisional decision cannot be appealed; for any
other decision the general rules decide (`recorrivelGeral`). It may later be changed or confirmed in the same case. -/
def recorrivel879 (provisoria recorrivelGeral : Bool) : Bool := !provisoria && recorrivelGeral

/-- When the defendant may contest under CPC 879. -/
inductive Defesa879
  /-- general case: at the hearing, held on day `audiencia`. -/
  | naAudiencia (audiencia : Nat)
  /-- a provisional decision was given without hearing the defendant, who was notified of it on day `notificacao`. -/
  | aposProvisoria (notificacao : Nat)

/-- Source: Lei 41/2013 [anexo] art. 879 n.ºs 2 e 6 (vigor 1900-01-01). The defence is presented at the hearing itself;
a defendant not heard before the provisional decision may contest within 20 days of being notified of it. -/
def contestacao879 (C : Cal) (urg : Bool) (d : Defesa879) (t : Nat) : Bool :=
  match d with
  | .naAudiencia a => decide (t = a)
  | .aposProvisoria n => decide (t ≤ termo C urg n 20)

/-- A defendant summoned on or after the day of the order, for a hearing set within CPC 879 n.º 1, never has more time
to prepare than the 20 days given to a defendant notified, on that same day, of a provisional decision. -/
theorem art879_defesa_previa_nunca_mais_longa (C : Cal) (urg m : Bool) (despacho citacao dia : Nat)
    (hc : despacho ≤ citacao) (h : audiencia879 C urg m despacho dia = true) :
    contestacao879 C urg (.aposProvisoria citacao) dia = true := by
  have := termo_mono_evento C urg hc 20
  simp [audiencia879] at h
  simp [contestacao879]; omega

/-! ## CPC 881, 882, 884, 888 — justification of absence -/

/-- Persons to be cited in the request for definitive curatorship. -/
inductive Citando881
  | detentorDosBens | curadorProvisorio | administradorOuProcurador | ministerioPublico
  | interessadoCerto | ausente | interessadoIncerto
  deriving DecidableEq

inductive ModoCitacao | comum | editos
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 881 n.º 1 (vigor 1900-01-01). Who must be cited and how: the absent person and
uncertain interested parties by éditos, the others in the ordinary way; the Ministério Público only when it is not the
applicant. -/
def citacao881 (mpRequerente : Bool) : Citando881 → Option ModoCitacao
  | .ministerioPublico => if mpRequerente then none else some .comum
  | .ausente | .interessadoIncerto => some .editos
  | _ => some .comum

/-- Source: Lei 41/2013 [anexo] art. 881 n.º 1 (vigor 1900-01-01). The applicant must state the facts that characterise
the absence and those that make the applicant an interested person. -/
def peticao881 (factosDaAusencia factosDaQualidadeDeInteressado : Bool) : Bool :=
  factosDaAusencia && factosDaQualidadeDeInteressado

/-- Source: Lei 41/2013 [anexo] art. 881 n.º 2 (vigor 1900-01-01). Last day of the six months of the éditos by which the
absent person is cited (`citacao` = day the edital citation counts as made). -/
def fimEditos881 (citacao : Date) : Nat := (addMonths citacao 6).toDays

/-- Source: Lei 41/2013 [anexo] art. 881 n.º 2 (vigor 1900-01-01). The case goes on meanwhile, but the sentence may only
be given after the period of the éditos has ended. -/
def sentencaPermitida881 (citacao : Date) (dia : Nat) : Bool := decide (fimEditos881 citacao < dia)

/-- The day after the éditos end the sentence is already allowed, although the absent person, if given the 30 days of
CPC 882 after the éditos, can still contest on that day and for at least 29 more. -/
theorem art881_sentenca_antes_do_fim_da_defesa (C : Cal) (citacao : Date) :
    sentencaPermitida881 citacao (fimEditos881 citacao + 1) = true ∧
      fimEditos881 citacao + 1 + 29 ≤ termo C true (fimEditos881 citacao) 30 := by
  have := cpc_ge C true (fimEditos881 citacao) 30
  refine ⟨by simp [sentencaPermitida881], ?_⟩
  unfold termo; omega

/-- Source: Lei 41/2013 [anexo] art. 881 n.º 3 (vigor 1900-01-01). The case is run as a dependency of the provisional
curatorship case exactly when that curatorship was granted. -/
def dependenciaDaCuradoriaProvisoria881 (curadoriaProvisoriaDeferida : Bool) : Bool := curadoriaProvisoriaDeferida

/-- Source: Lei 41/2013 [anexo] art. 882 n.º 1 (vigor 1900-01-01). Last day for a cited person other than the absent one
to contest: 30 days from the citação, plus any dilação. -/
def fimContestacao882 (C : Cal) (urg : Bool) (citacao dil : Nat) : Nat := termoCitacao C urg citacao dil 30

/-- Source: Lei 41/2013 [anexo] art. 882 n.º 1 (vigor 1900-01-01), with art. 881 n.º 2. Last day for the absent person to
contest: 30 days after the six months of the éditos, the two counted as one period of more than six months. -/
def fimContestacaoAusente882 (C : Cal) (citacao : Date) : Nat := termo C true (fimEditos881 citacao) 30

/-- Source: Lei 41/2013 [anexo] art. 882 n.º 1 (vigor 1900-01-01). The author may reply only if an exception was raised,
within 15 days from the day the presentation of the defence is, or is deemed to be, notified. -/
def replica882 (C : Cal) (urg excecaoDeduzida : Bool) (notificacaoContestacao t : Nat) : Bool :=
  excecaoDeduzida && decide (t ≤ termo C urg notificacaoContestacao 15)

/-- Source: Lei 41/2013 [anexo] art. 882 n.º 2 (vigor 1900-01-01). Evidence is offered or requested with the pleadings. -/
def provasAdmitidas882 (apresentadasComOArticulado : Bool) : Bool := apresentadasComOArticulado

/-- Later of two dates, each possibly missing: missing if either is. -/
def ultima (a b : Option Date) : Option Date :=
  match a, b with
  | some x, some y => some (if x ≤ y then y else x)
  | _, _ => none

/-- Source: Lei 41/2013 [anexo] art. 884 n.ºs 1 e 2 (vigor 1900-01-01). Day on which the publication of the sentence is
complete: the edital on the door of the junta de freguesia of the last domicile, a notice in one of the most read
newspapers of the comarca, and a notice in a Lisbon or Porto newspaper. The comarca notice is not needed when the comarca
has no newspaper. `none` while something is missing. -/
def publicacao884 (haJornalNaComarca : Bool) (edital jornalComarca jornalLisboaOuPorto : Option Date) : Option Date :=
  if haJornalNaComarca then ultima edital (ultima jornalComarca jornalLisboaOuPorto)
  else ultima edital jornalLisboaOuPorto

/-- Source: Lei 41/2013 [anexo] art. 884 n.º 1 (vigor 1900-01-01). The sentence that declares the absence justified has no
effect until four months have passed since its (complete) publication. -/
def produzEfeito884 (publicacao : Option Date) (dia : Nat) : Bool :=
  match publicacao with
  | some p => decide ((addMonths p 4).toDays < dia)
  | none => false

/-- What follows the request of a person who appears claiming to be the absent one. -/
inductive Seguimento888
  /-- the ten days are still running. -/
  | aguardaResposta
  /-- goods returned or delivered at once and the curatorship, if any, ends. -/
  | entregaEFimDaCuradoria
  /-- identity denied: the applicant must prove it. -/
  | justificacaoDaIdentidade
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 888 n.ºs 1 a 3 (vigor 1900-01-01). The curators or holders are notified to return the
goods or deny the identity within 10 days. If identity is not denied (including by silence) the goods are handed over at
once; if it is denied, the applicant must prove it. `negacao` and `restituicao` are the days of the denial and of the
voluntary return, if any; `dia` is today. -/
def seguimento888 (C : Cal) (urg : Bool) (notificacao : Nat) (negacao restituicao : Option Nat) (dia : Nat) :
    Seguimento888 :=
  let fim := termo C urg notificacao 10
  if praticadoAte negacao fim && praticadoAte negacao dia then .justificacaoDaIdentidade
  else if praticadoAte restituicao dia then .entregaEFimDaCuradoria
  else if dia ≤ fim then .aguardaResposta
  else .entregaEFimDaCuradoria

/-- Source: Lei 41/2013 [anexo] art. 888 n.º 3 (vigor 1900-01-01). Identity denied: the applicant proves it within 30
days, and those notified may contest within 15 days. The article does not name the starting events; they are taken to be
the notice of the denial and the notice of the applicant's proof. Returns both last days. -/
def prazosIdentidade888 (C : Cal) (urg : Bool) (conhecimentoDaNegacao conhecimentoDaJustificacao : Nat) : Nat × Nat :=
  (termo C urg conhecimentoDaNegacao 30, termo C urg conhecimentoDaJustificacao 15)

/-! ## CPC 907, 908, 909, 913 — caução -/

/-- Source: Lei 41/2013 [anexo] art. 907 n.º 1 (vigor 1900-01-01). Last day for the defendant to oppose or to offer
suitable security, with the evidence indicated at once: 15 days from the citação, plus any dilação. -/
def fimOposicao907 (C : Cal) (urg : Bool) (citacao dil : Nat) : Nat := termoCitacao C urg citacao dil 15

/-- What the defendant did within the period of CPC 907. -/
inductive Reacao907
  | nada
  | contestaObrigacao
  /-- challenges only the amount, stating or not how the security will be provided. -/
  | impugnaSoValor (indicaModo : Bool)
  | ofereceCaucao
  deriving DecidableEq

/-- Next step in the case. -/
inductive Passo907
  /-- CPC 908 n.º 1: evidence, decision on the claim and fixing of the amount. -/
  | decisaoEFixacaoDoValor
  /-- CPC 908 n.º 3: the author may challenge the suitability of the security in the reply, and the judge fixes the
  amount. -/
  | respostaSobreIdoneidadeEValor
  /-- CPC 907 n.º 2: the challenge to the amount is not admitted. -/
  | impugnacaoNaoAdmitida
  /-- CPC 909: the author may challenge the suitability of the security. -/
  | apreciacaoDaIdoneidade
  /-- silence that counts as admission: not a case of CPC 908 (the author chooses the form, CPC 910). -/
  | reveliaComEfeito
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 907 n.º 2 (vigor 1900-01-01). A defendant who challenges only the amount must state at
once how the security will be provided, otherwise the challenge is not admitted. -/
def impugnacaoDoValorAdmitida907 (indicaModo : Bool) : Bool := indicaModo

/-- Source: Lei 41/2013 [anexo] art. 908 n.ºs 1 e 3 (vigor 1900-01-01), with arts. 907 n.º 2 and 909 n.º 1. Next step
according to what the defendant did: the judge decides the claim and fixes the amount if the obligation is contested or
if there was no opposition and the default has no effect (`reveliaOperante = false`). -/
def passo908 (reveliaOperante : Bool) : Reacao907 → Passo907
  | .contestaObrigacao => .decisaoEFixacaoDoValor
  | .nada => if reveliaOperante then .reveliaComEfeito else .decisaoEFixacaoDoValor
  | .impugnaSoValor m =>
      if impugnacaoDoValorAdmitida907 m then .respostaSobreIdoneidadeEValor else .impugnacaoNaoAdmitida
  | .ofereceCaucao => .apreciacaoDaIdoneidade

/-- Forms of security for which CPC 907 n.º 3 asks for certificates. -/
inductive FormaCaucao | hipoteca | consignacaoDeRendimentos | outra
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 907 n.º 3 (vigor 1900-01-01). Security by mortgage or assignment of income must come
with certificates of the provisional registration, of the encumbrances on the property and, if there is one, of its
taxable income. -/
def documentos907 (f : FormaCaucao) (registoProvisorio encargos temRendimentoColetavel rendimentoColetavel : Bool) : Bool :=
  match f with
  | .outra => true
  | _ => registoProvisorio && encargos && (!temRendimentoColetavel || rendimentoColetavel)

/-- Source: Lei 41/2013 [anexo] art. 908 n.ºs 2 e 3 (vigor 1900-01-01). Once the claim is upheld and the amount fixed (also
when only the amount had been challenged), the defendant is notified to offer suitable security within 10 days; without a
timely offer, the right to choose the form passes to the author. `true` = the choice passes to the author. -/
def devolucaoAoAutor908 (C : Cal) (urg : Bool) (notificacao : Nat) (oferta : Option Nat) : Bool :=
  !praticadoAte oferta (termo C urg notificacao 10)

/-- Outcome of the assessment of the security offered. -/
inductive Idoneidade909
  /-- not challenged in time: no decision on suitability is called for by this article. -/
  | naoImpugnada
  | julgadaIdonea
  /-- judged unsuitable: CPC 910 applies, the author chooses the form. -/
  | julgadaInidonea
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 909 n.ºs 1 e 3 (vigor 1900-01-01). The author has 15 days after the security is offered
or its form indicated (`conhecimento` = the day that counts as notice of it) to challenge its suitability, with the
evidence available; if challenged, the judge decides. -/
def idoneidade909 (C : Cal) (urg : Bool) (conhecimento : Nat) (impugnacao : Option Nat) (idonea : Bool) : Idoneidade909 :=
  if praticadoAte impugnacao (termo C urg conhecimento 15) then
    if idonea then .julgadaIdonea else .julgadaInidonea
  else .naoImpugnada

/-- Source: Lei 41/2013 [anexo] art. 909 n.º 2 (vigor 1900-01-01). What counts when assessing suitability: the value of the
goods less the loss a forced sale may cause and less the costs of that sale. The article gives the factors, not a test;
the result is the net value, to be compared by the judge with the amount secured. -/
def valorLiquido909 (valor depreciacaoVendaForcada despesasDaVenda : Cents) : Cents :=
  valor - depreciacaoVendaForcada - despesasDaVenda

/-- Source: Lei 41/2013 [anexo] art. 913 n.ºs 1 e 4 (vigor 1900-01-01). Content of the initial petition of the person who
offers security: reason, amount and form; when it replaces a legal mortgage, also the justified request for
replacement. -/
def peticao913 (motivo valor modo substituiHipotecaLegal pedidoDeSubstituicaoJustificado : Bool) : Bool :=
  motivo && valor && modo && (!substituiHipotecaLegal || pedidoDeSubstituicaoJustificado)

/-- Grounds on which the beneficiary of the security may oppose. -/
inductive Fundamento913 | valor | idoneidade | pedidoDeSubstituicao
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 913 n.ºs 2 e 4 (vigor 1900-01-01). The beneficiary may challenge the amount or the
suitability and, only when the security replaces a legal mortgage, the request for replacement. -/
def fundamentoAdmitido913 (substituiHipotecaLegal : Bool) : Fundamento913 → Bool
  | .valor | .idoneidade => true
  | .pedidoDeSubstituicao => substituiHipotecaLegal

/-- Outcome of voluntary security. -/
inductive Resultado913
  | julgadaIdoneaLogo
  /-- the terms of CPC 908 and 909 are followed, adapted. -/
  | termosDos908e909
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 913 n.ºs 2 a 4 (vigor 1900-01-01). The beneficiary has 15 days from the citação (plus
any dilação) to oppose; without opposition, and if the default has effect, the security is held suitable at once;
otherwise CPC 908 and 909 apply. -/
def resultado913 (C : Cal) (urg : Bool) (citacao dil : Nat) (oposicao : Option Nat) (reveliaOperante : Bool) : Resultado913 :=
  if !praticadoAte oposicao (termoCitacao C urg citacao dil 15) && reveliaOperante then .julgadaIdoneaLogo
  else .termosDos908e909

/-! ## CPC 917, 921, 922 — consignação em depósito -/

/-- Source: Lei 41/2013 [anexo] art. 917 n.º 1 (vigor 1900-01-01). After the deposit the creditor is cited to contest within
30 days (plus any dilação). -/
def fimContestacao917 (C : Cal) (urg : Bool) (citacao dil : Nat) : Nat := termoCitacao C urg citacao dil 30

/-- Which case absorbs the other. -/
inductive Apensacao917
  /-- no earlier action or enforcement by the creditor. -/
  | nenhuma
  /-- the action or enforcement is joined to the deposit case, which alone goes on, to decide the effects of the deposit
  and the liability for costs, including those of the joined case. -/
  | acaoApensaAConsignacao
  /-- after the pleadings, the deposit case is joined to the action or enforcement, where the questions about the deposit
  are decided. -/
  | consignacaoApensaAAcao
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 917 n.º 2 a), b) (vigor 1900-01-01). When the creditor, at the time of the citação,
already has an action or enforcement about the obligation: same thing deposited as claimed → the action is joined to the
deposit case; different in quantity or quality → the deposit case is joined to the action. -/
def apensacao917 (acaoOuExecucaoAnterior mesmaQuantidade mesmaQualidade : Bool) : Apensacao917 :=
  if !acaoOuExecucaoAnterior then .nenhuma
  else if mesmaQuantidade && mesmaQualidade then .acaoApensaAConsignacao
  else .consignacaoApensaAAcao

/-- How the object owed compares with the deposit, according to the creditor. -/
inductive Objeto921 | maior | diverso
  deriving DecidableEq

inductive Via921
  /-- claim made as a counterclaim, followed by the steps of the ordinary declaratory case after the defence. -/
  | reconvencao
  /-- the depositor is not the debtor: CPC 920 applies, adapted. -/
  | termosDoArt920
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 921 n.º 1 (vigor 1900-01-01). A creditor who says that more, or something else, is
owed makes the claim by counterclaim if the depositor is the debtor; otherwise CPC 920 applies. -/
def via921 (depositanteEDevedor : Bool) : Via921 := if depositanteEDevedor then .reconvencao else .termosDoArt920

inductive Efeito921 | completaSeODeposito | depositoSemEfeitoECondenacaoNoCumprimento
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 921 n.º 2 (vigor 1900-01-01). If the creditor's claim succeeds: more is owed → the
deposit is completed; something else is owed → the deposit has no effect and the debtor is ordered to perform. `none` if
the claim fails. -/
def efeito921 (pedidoProcede : Bool) (o : Objeto921) : Option Efeito921 :=
  if pedidoProcede then
    some (match o with
      | .maior => .completaSeODeposito
      | .diverso => .depositoSemEfeitoECondenacaoNoCumprimento)
  else none

/-- Source: Lei 41/2013 [anexo] art. 921 n.º 3 (vigor 1900-01-01). Instead of contesting, a creditor with an enforceable
title may ask, within the period given for contesting, that the debtor be cited (whether or not the debtor is the
depositor). `pedido` is the day of that request. -/
def podeRequererCitacaoDoDevedor921 (C : Cal) (urg tituloExecutivo contestou : Bool) (citacao dil pedido : Nat) : Bool :=
  tituloExecutivo && !contestou && decide (pedido ≤ fimContestacao917 C urg citacao dil)

/-- Source: Lei 41/2013 [anexo] art. 921 n.º 3 (vigor 1900-01-01). The debtor so cited has 10 days (plus any dilação) to
complete or replace the performance; failing that, enforcement follows in the same case. `true` = enforcement follows. -/
def segueExecucao921 (C : Cal) (urg : Bool) (citacaoDevedor dil : Nat) (completouOuSubstituiu : Option Nat) : Bool :=
  !praticadoAte completouOuSubstituiu (termoCitacao C urg citacaoDevedor dil 10)

/-- What happens when several known creditors with doubtful rights are cited. -/
inductive Marcha922
  /-- nobody opposed or claimed: CPC 918, with the deposit split. -/
  | art918
  /-- no defence but a claim: the debtor is released at once and the case goes on only between the creditors. -/
  | soEntreCredores
  /-- a defence: the steps of the preceding articles, according to its ground. -/
  | artigosAnteriores
  /-- a defence under CPC 919 b) joined with a claim against the other creditors: two parallel connected causes. -/
  | duasCausasParalelas
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 922 n.ºs 2 a 5 (vigor 2019-09-16). Course of the case after the 30 days.
`contestou` = some creditor contested; `pretensao` = some creditor claimed the right against the others in time;
`cumulaPelaAlineaB` = the claim was joined by a creditor to a challenge based on CPC 919 b) (more or something else is
owed). -/
def marcha922 (contestou pretensao cumulaPelaAlineaB : Bool) : Marcha922 :=
  if contestou then (if pretensao && cumulaPelaAlineaB then .duasCausasParalelas else .artigosAnteriores)
  else if pretensao then .soEntreCredores
  else .art918

/-- Source: Lei 41/2013 [anexo] art. 922 n.º 3 (vigor 2019-09-16). The debtor is released at once only when there is a claim
and no defence. -/
def devedorLogoExonerado922 (contestou pretensao cumula : Bool) : Bool :=
  marcha922 contestou pretensao cumula == .soEntreCredores

/-- Source: Lei 41/2013 [anexo] art. 922 n.ºs 2 e 3 (vigor 2019-09-16). Last day to oppose or claim: 30 days from the
citação, plus any dilação. -/
def fimPretensao922 (C : Cal) (urg : Bool) (citacao dil : Nat) : Nat := termoCitacao C urg citacao dil 30

/-- Source: Lei 41/2013 [anexo] art. 922 n.º 3 (vigor 2019-09-16). Last day for the other creditors to contest the claim:
the period of the ordinary declaratory case (`prazoComum`, 30 days in CPC 569 n.º 1) runs from the end of the period in
which the claim could be made, not from a notification. -/
def fimContestacaoDosCredores922 (C : Cal) (urg : Bool) (citacao dil prazoComum : Nat) : Nat :=
  termo C urg (fimPretensao922 C urg citacao dil) prazoComum

/-- Source: Lei 41/2013 [anexo] art. 922 n.º 2 (vigor 2019-09-16), with art. 918 n.º 2. Share `q` of each of the `n` cited
creditors when nobody reacts: equal parts of the deposit, unless the judge decides otherwise, which CPC 918 n.º 2 allows
when the default has no effect (`decisaoDiversa`: the share the judge gives this creditor). -/
def quota922 (reveliaOperante : Bool) (decisaoDiversa : Option Cents) (deposito : Cents) (n : Nat) (q : Cents) : Prop :=
  match reveliaOperante, decisaoDiversa with
  | false, some x => q = x
  | _, _ => q * n = deposito

/-- Ways of filing an act when the party has no lawyer (CPC 144 n.º 7). -/
inductive Forma144 | entregaNaSecretaria | correioRegistado | viaEletronica
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 922 n.º 6 (vigor 2019-09-16). A claim handed in at the registry or sent by post
(CPC 144 n.º 7 a), b)) must come with as many duplicates as there are other cited creditors. -/
def duplicados922 (f : Forma144) (credoresCitados : Nat) : Nat :=
  match f with
  | .entregaNaSecretaria | .correioRegistado => credoresCitados - 1
  | .viaEletronica => 0

/-- The claimant creditor's rivals have at least 60 days from the citação to contest (with the 30 days of CPC 569). -/
theorem art922_sessenta_dias (C : Cal) (urg : Bool) (citacao dil : Nat) :
    citacao + dil + 60 ≤ fimContestacaoDosCredores922 C urg citacao dil 30 := by
  have h1 := cpc_ge C urg citacao (dil + 30)
  have h2 := cpc_ge C urg (cpcEnd C urg citacao (dil + 30)) 30
  unfold fimContestacaoDosCredores922 fimPretensao922 termoCitacao termo
  omega

/-! ## CPC 931 — contested divorce: conciliation attempt -/

/-- Source: Lei 41/2013 [anexo] art. 931 n.º 1 (vigor 2023-01-17). Whether a party has duly attended: in person or, if away
from the mainland or from the island where the case runs, through a representative with special powers. -/
def compareceu931 (pessoalmente ausenteDoContinenteOuIlha mandatarioComPoderesEspeciais : Bool) : Bool :=
  pessoalmente || (ausenteDoContinenteOuIlha && mandatarioComPoderesEspeciais)

/-- Source: Lei 41/2013 [anexo] art. 931 n.º 1 (vigor 2023-01-17). A party summoned to the attempt who does not duly attend
is liable to a fine (amount not stated here). -/
def multa931 (convocado pessoalmente ausente mandatario : Bool) : Bool :=
  convocado && !compareceu931 pessoalmente ausente mandatario

/-- Source: Lei 41/2013 [anexo] art. 931 n.ºs 2 e 3 (vigor 2023-01-17). The author may ask to be excused from the attempt
when the defendant is accused (arguido) of, or was convicted of, domestic violence against the author. The judge must warn
the author of this right, always, when notifying the date. -/
def podeRequererDispensa931 (reuArguidoVDContraAutor reuCondenadoVDContraAutor : Bool) : Bool :=
  reuArguidoVDContraAutor || reuCondenadoVDContraAutor

/-- What happened at the attempt. -/
structure Tentativa931 where
  autorPresente : Bool
  reuPresente : Bool
  conciliados : Bool
  /-- the spouses agreed to divorce or separate by mutual consent. -/
  acordoMutuoConsentimento : Bool

/-- Source: Lei 41/2013 [anexo] art. 931 n.º 4 (vigor 2023-01-17). Hypothesis of the present n.º 4: both present, no
reconciliation and no agreement on mutual consent. The judge then seeks agreement on maintenance, parental
responsibilities and, where relevant, use of the family home while the case is pending. -/
def hipotese931n4 (t : Tentativa931) : Bool :=
  t.autorPresente && t.reuPresente && !t.conciliados && !t.acordoMutuoConsentimento

/-- Source: Lei 41/2013 [anexo] art. 931 n.ºs 5 e 6 (vigor 2023-01-17). Hypothesis of the present n.ºs 5 and 6: the parties
agree, at the attempt or at any other moment, to divorce or separate by mutual consent and the requirements are met; the
case then follows CPC 994 ff. -/
def hipotese931n5e6 (t : Tentativa931) (pressupostos : Bool) : Bool := t.acordoMutuoConsentimento && pressupostos

/-- The rule of CPC 931 n.º 7 for a given reading `hipotese` of the case it excludes. -/
def notificaParaContestar (t : Tentativa931) (hipotese : Bool) : Bool :=
  !t.autorPresente || !t.reuPresente || (!t.conciliados && !hipotese)

/-- Source: Lei 41/2013 [anexo] art. 931 n.º 7 (vigor 2023-01-17). The judge orders the defendant to be notified to contest
if a party is missing, or if there was neither reconciliation nor an agreement on mutual consent. Here "n.os 3 e 4" is
read as the present n.ºs 5 and 6. -/
def notifica931 (t : Tentativa931) (pressupostos : Bool) : Bool :=
  notificaParaContestar t (hipotese931n5e6 t pressupostos)

/-- Source: Lei 41/2013 [anexo] art. 931 n.º 7 (vigor 2023-01-17). The same rule with "a hipótese a que aludem os n.os 3 e 4"
read by the present numbering, that is, as the hypothesis of n.º 4 (n.º 3 is only the judge's warning). -/
def notifica931Literal (t : Tentativa931) : Bool := notificaParaContestar t (hipotese931n4 t)

/-- Source: Lei 41/2013 [anexo] art. 931 n.º 7 (vigor 2023-01-17). Last day for the defendant to contest: 30 days from the
notification, which is made at once and with a duplicate of the petition. -/
def fimContestacao931 (C : Cal) (urg : Bool) (notificacao : Nat) : Nat := termo C urg notificacao 30

/-- How the defendant is called after the petition. -/
inductive Chamada931
  | tentativaDeConciliacao
  /-- the date of the attempt is dropped and the defendant is cited by éditos to contest. -/
  | citacaoEditalParaContestar
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 931 n.ºs 1 e 8 (vigor 2023-01-17). If the action can go on, a date is set for the
attempt; if the defendant is absent in an unknown place, once the inquiries of CPC 236 are done the date is dropped and
the defendant is cited by éditos to contest. `none` if the action cannot go on. -/
def chamada931 (condicoesDeProsseguir ausenteEmParteIncerta cumpridoArt236 : Bool) : Option Chamada931 :=
  if !condicoesDeProsseguir then none
  else if ausenteEmParteIncerta && cumpridoArt236 then some .citacaoEditalParaContestar
  else some .tentativaDeConciliacao

/-- Source: Lei 41/2013 [anexo] art. 931 n.º 6 (vigor 2023-01-17). Share of the outstanding costs paid by the first spouse
(the other pays the rest) when the divorce or separation by mutual consent is granted: half, unless they agreed
otherwise. -/
def parteNasCustas931 (convencao : Option Rate) : Rate := convencao.getD 50000

/-- Source: Lei 41/2013 [anexo] art. 931 n.º 9 (vigor 2023-01-17). At any point of the case the judge, on their own
initiative or at a party's request, may set a provisional regime for maintenance, parental responsibilities and use of the
family home, if they find it convenient. -/
def regimeProvisorio931 (iniciativaDoJuiz requerimentoDeParte julgadoConveniente : Bool) : Bool :=
  (iniciativaDoJuiz || requerimentoDeParte) && julgadoConveniente

/-- **Finding.** CPC 931 n.º 7, "nem a hipótese a que aludem os n.os 3 e 4": the literal and the working reading differ
exactly when both parties attend and are not reconciled, and there they always give opposite results. -/
theorem art931_remissao_inverte (t : Tentativa931) :
    notifica931Literal t ≠ notifica931 t true ↔
      t.autorPresente = true ∧ t.reuPresente = true ∧ t.conciliados = false := by
  rcases t with ⟨a, r, c, m⟩
  cases a <;> cases r <;> cases c <;> cases m <;> decide

/-- **Finding.** The ordinary contested divorce: both attend, no reconciliation, no agreement. Read literally, n.º 7 does
not order the defendant to be notified to contest; with the present n.ºs 5 and 6 it does. -/
theorem art931_literal_sem_notificacao (t : Tentativa931) (pressupostos : Bool) (h : hipotese931n4 t = true) :
    notifica931Literal t = false ∧ notifica931 t pressupostos = true := by
  rcases t with ⟨a, r, c, m⟩
  cases a <;> cases r <;> cases c <;> cases m <;> cases pressupostos <;> revert h <;> decide

/-! ## CPC 946 — voluntary rendering of accounts -/

inductive Parte | autor | reu
  deriving DecidableEq

def Parte.contraria : Parte → Parte
  | .autor => .reu
  | .reu => .autor

/-- Source: Lei 41/2013 [anexo] art. 946 n.º 2 (vigor 1900-01-01). Arts. 944 and 945 apply to accounts offered voluntarily
with author and defendant exchanged: `p` is the party named there, the result the party it applies to. -/
def parte946 (contasVoluntarias : Bool) (p : Parte) : Parte := if contasVoluntarias then p.contraria else p

/-- Source: Lei 41/2013 [anexo] art. 946 n.º 1 (vigor 1900-01-01). When the person bound to render accounts offers them, the
other party is cited to contest them within 30 days (plus any dilação). -/
def fimContestacao946 (C : Cal) (urg : Bool) (citacao dil : Nat) : Nat := termoCitacao C urg citacao dil 30

/-- Positions fixed by arts. 944 and 945 that are exchanged by art. 946. -/
structure Posicoes where
  /-- renders the accounts, in current-account form, in duplicate and with supporting documents (944 n.ºs 1 and 3). -/
  apresenta : Parte
  /-- against whom the receipts entered are evidence (944 n.º 4). -/
  receitaProvaContra : Parte
  /-- may ask that the other pay a balance in its favour within 10 days, under threat of enforcement (944 n.º 5). -/
  exigeSaldo : Parte
  /-- may contest the accounts (945 n.ºs 1 and 2). -/
  contesta : Parte
  /-- is notified to offer evidence if the accounts are not contested (945 n.º 3). -/
  ofereceProvaSemContestacao : Parte

/-- Source: Lei 41/2013 [anexo] art. 946 n.º 2 (vigor 1900-01-01), with arts. 944 and 945. Who does what: with compelled
accounts the defendant renders and the author contests; with voluntary accounts the roles are exchanged. -/
def posicoes946 (contasVoluntarias : Bool) : Posicoes where
  apresenta := parte946 contasVoluntarias .reu
  receitaProvaContra := parte946 contasVoluntarias .reu
  exigeSaldo := parte946 contasVoluntarias .autor
  contesta := parte946 contasVoluntarias .autor
  ofereceProvaSemContestacao := parte946 contasVoluntarias .reu

/-! ## CPC 953, 958 — general average -/

/-- Source: Lei 41/2013 [anexo] art. 953 n.º 1 (vigor 1900-01-01). The agreement must be signed by all interested parties and
appoint an odd number of adjusters, not more than five. -/
def compromisso953 (assinadoPorTodos : Bool) (repartidores : Nat) : Bool :=
  assinadoPorTodos && repartidores % 2 == 1 && decide (repartidores ≤ 5)

/-- Who may start the procedure. -/
inductive Requerente953 | capitao | proprietarioDoNavio | donoDeCarga | outro
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 953 n.ºs 1 e 5 (vigor 1900-01-01). The captain may start it; the shipowner or any cargo
owner may do so when the captain does not. -/
def legitimidade953 (capitaoTomouIniciativa : Bool) : Requerente953 → Bool
  | .capitao => true
  | .proprietarioDoNavio | .donoDeCarga => !capitaoTomouIniciativa
  | .outro => false

/-- Source: Lei 41/2013 [anexo] art. 953 n.º 2 (vigor 1900-01-01). The documents go to the oldest adjuster: `i` is an index
in the list of birth dates and nobody was born earlier. -/
def recebeDocumentos953 (nascimentos : List Date) (i : Nat) : Prop :=
  ∃ d, nascimentos[i]? = some d ∧ ∀ e ∈ nascimentos, d ≤ e

/-- Source: Lei 41/2013 [anexo] art. 953 n.º 3 (vigor 1900-01-01). Last day for the adjusters' opinion: the one set in the
agreement or, failing that, by the judge; it may be extended (`prorrogado`) if its insufficiency is justified. -/
def fimParecer953 (fixadoNoCompromisso : Option Nat) (designadoPeloJuiz : Nat) (insuficienciaJustificada : Bool)
    (prorrogado : Option Nat) : Nat :=
  let fim := fixadoNoCompromisso.getD designadoPeloJuiz
  if insuficienciaJustificada then max fim (prorrogado.getD fim) else fim

/-- What happens after the opinion. -/
inductive Passo953
  /-- the parties had expressly waived any opposition. -/
  | homologacaoImediata
  /-- the parties may still ask for clarification or object. -/
  | prazoDeReclamacao
  /-- the judge decides at their prudent discretion, after a second expert report or other steps if needed. -/
  | decisaoDoJuiz
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 953 n.º 4 (vigor 1900-01-01). If the parties expressly waived opposition the opinion is
approved at once; otherwise they are notified and have 10 days to ask for clarification or object, and then the judge
decides. -/
def passo953 (C : Cal) (urg renunciaExpressa : Bool) (notificacao dia : Nat) : Passo953 :=
  if renunciaExpressa then .homologacaoImediata
  else if dia ≤ termo C urg notificacao 10 then .prazoDeReclamacao
  else .decisaoDoJuiz

/-- Effect of missing documents when the applicant is not the captain. -/
inductive Documentos953 | entregues | capitaoNotificado | apreensao
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 953 n.º 5 (vigor 1900-01-01). If the applicant (other than the captain) does not present
the documents, the captain is notified to do so within the period set (`prazoMarcado` = its last day), or they are seized.
The case goes on in any event, with the elements that can be obtained. -/
def documentos953 (requerenteApresentou : Bool) (prazoMarcado : Nat) (capitaoApresentou : Option Nat) (dia : Nat) : Documentos953 :=
  if requerenteApresentou || praticadoAte capitaoApresentou (min prazoMarcado dia) then .entregues
  else if dia ≤ prazoMarcado then .capitaoNotificado
  else .apreensao

/-- The odd number required by CPC 953 n.º 1 means the adjusters can never be tied; the admissible numbers are 1, 3
and 5. -/
theorem art953_sem_empate (a b : Nat) (h : compromisso953 true (a + b) = true) :
    a ≠ b ∧ (a + b = 1 ∨ a + b = 3 ∨ a + b = 5) := by
  simp [compromisso953] at h
  omega

/-- Source: Lei 41/2013 [anexo] art. 958 (vigor 1900-01-01). Last day to bring a general-average action: one year from the
unloading or, if the whole cargo was jettisoned, from the arrival of the ship at the port of destination. A period of a
year is not suspended in judicial holidays and an end on a closed day moves to the next open one (CPC 138 n.ºs 1, 2, 4). -/
def fimAcao958 (C : Cal) (alijamentoTotal : Bool) (descarga chegadaAoDestino : Date) : Nat :=
  roll C.opn (addMonths (if alijamentoTotal then chegadaAoDestino else descarga) 12).toDays

/-! ## CPC 961 — reconstruction of case files -/

/-- Source: Lei 41/2013 [anexo] art. 961 (vigor 1900-01-01). Only if agreement did not fully rebuild the file, any cited
party may, within 10 days, contest the request or comment on the points still in dispute, offering all evidence at once.
The article does not name the start of the period; it is taken to be the conference of CPC 960 (`conferencia`). -/
def contestacao961 (C : Cal) (urg reconstituidoPorAcordo provasOferecidasLogo : Bool) (conferencia t : Nat) : Bool :=
  !reconstituidoPorAcordo && provasOferecidasLogo && decide (t ≤ termo C urg conferencia 10)

/-! ## CPC 969, 970, 973 — compensation claims against magistrates -/

/-- State of the hearing of the magistrate. -/
inductive Estado969
  /-- rejected at the outset. -/
  | indeferida
  | aguardaDevolucao
  /-- the file came back in time, with or without an answer. -/
  | devolvido
  /-- the file did not come back in time: the author may file a new petition and the magistrate is condemned at once. -/
  | condenacaoImediataComNovaPeticao
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 969 n.ºs 1 a 3 (vigor 1900-01-01). Unless the petition is rejected at once, the file is
sent to the magistrate, who has 20 days from receiving it to answer and must return it by the end of that period, by post
or at the registry. What triggers the immediate condemnation (on a new petition in the same terms) is not returning the
file; returning it without an answer is enough to avoid it. `devolucao` = day of posting or delivery of the file. -/
def estado969 (C : Cal) (urg motivoIndeferimento : Bool) (rececao : Nat) (devolucao : Option Nat) (dia : Nat) : Estado969 :=
  let fim := termo C urg rececao 20
  if motivoIndeferimento then .indeferida
  else if praticadoAte devolucao fim && praticadoAte devolucao dia then .devolvido
  else if dia ≤ fim then .aguardaDevolucao
  else .condenacaoImediataComNovaPeticao

/-- Last day of the `k`-th of successive five-day views that start on day `s`. -/
def vistaSucessiva (C : Cal) (urg : Bool) (s : Nat) : Nat → Nat
  | 0 => s
  | k + 1 => termo C urg (vistaSucessiva C urg s k) 5

/-- Five-day view by `juizes` judges under CPC 657 n.ºs 2 and 3: at the same time or, if copying the relevant papers would
take too long, one after the other. -/
def fimVista (C : Cal) (urg copiasExcessivamenteMorosas : Bool) (s juizes : Nat) : Nat :=
  if copiasExcessivamenteMorosas then vistaSucessiva C urg s juizes else termo C urg s 5

inductive Tribunal970 | comarca | relacao | supremo
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 970 n.º 2 (vigor 1900-01-01). Admission of the action: in the court of comarca the
decision is given within 15 days; in the Relação or the Supremo the judges of the section have a five-day view and the
section then decides. Returns the last day of that step. The start is taken to be the day the case is received back
(`recebido`, n.º 1). -/
def fimPasso970 (C : Cal) (urg : Bool) (trib : Tribunal970) (recebido juizesDaSecao : Nat) (copiasMorosas : Bool) : Nat :=
  match trib with
  | .comarca => termo C urg recebido 15
  | _ => fimVista C urg copiasMorosas recebido juizesDaSecao

/-- Source: Lei 41/2013 [anexo] art. 970 n.º 3 (vigor 1900-01-01). The applicant is ordered to pay a fine and compensation
only if the action is not admitted and the court finds bad faith. -/
def multaEIndemnizacao970 (admitida maFe : Bool) : Bool := !admitida && maFe

/-- A successive view by `k` judges takes at least `5 k` days. -/
theorem art970_vista_sucessiva (C : Cal) (urg : Bool) (s k : Nat) : s + 5 * k ≤ vistaSucessiva C urg s k := by
  induction k with
  | zero => simp [vistaSucessiva]
  | succ k ih =>
    have := cpc_ge C urg (vistaSucessiva C urg s k) 5
    simp only [vistaSucessiva, termo]; omega

/-- Source: Lei 41/2013 [anexo] art. 973 n.º 1 (vigor 1900-01-01). In the Relação or the Supremo, once ready for final
judgment, the case goes on a five-day view to the judges who make up the court; discussion and judgment follow in plenary.
Returns the last day of the view. -/
def fimVista973 (C : Cal) (urg : Bool) (remessa juizesDoTribunal : Nat) (copiasMorosas : Bool) : Nat :=
  fimVista C urg copiasMorosas remessa juizesDoTribunal

/-- Source: Lei 41/2013 [anexo] art. 973 n.º 3 (vigor 1900-01-01). Result of the plenary vote: the majority, and on a tie the
vote of the president. -/
def julgamento973 (aFavor contra : Nat) (votoDoPresidente : Bool) : Bool :=
  if aFavor = contra then votoDoPresidente else decide (contra < aFavor)

/-! ## CPC 981, 982 — review of foreign judgments -/

/-- Source: Lei 41/2013 [anexo] art. 981 (vigor 1900-01-01). The other party is cited only once the document with the
decision has been presented with the petition, and then has 15 days (plus any dilação) to oppose. -/
def oposicao981 (C : Cal) (urg documentoApresentado : Bool) (citacao dil t : Nat) : Bool :=
  documentoApresentado && decide (t ≤ termoCitacao C urg citacao dil 15)

/-- Source: Lei 41/2013 [anexo] art. 981 (vigor 1900-01-01). The applicant may answer in the 10 days after being notified
that an opposition was presented; there is no answer without an opposition (`none`). -/
def resposta981 (C : Cal) (urg : Bool) (notificacaoDaOposicao : Option Nat) (t : Nat) : Bool :=
  match notificacaoDaOposicao with
  | some n => decide (t ≤ termo C urg n 10)
  | none => false

/-- Source: Lei 41/2013 [anexo] art. 982 n.ºs 1 e 2 (vigor 2019-09-16). After the pleadings and the steps the relator finds
indispensable, parties and Ministério Público have 15 days for argument, read as one common period that starts when it is
granted (`concessao`). `none` while that stage is not reached. Judgment then follows the rules of the apelação. -/
def fimAlegacoes982 (C : Cal) (urg articuladosFindos diligenciasRealizadas : Bool) (concessao : Nat) : Option Nat :=
  if articuladosFindos && diligenciasRealizadas then some (termo C urg concessao 15) else none

/-! ## CPC 986, 993 — voluntary jurisdiction -/

/-- Source: Lei 41/2013 [anexo] art. 986 n.º 2 (vigor 1900-01-01). The court may gather evidence freely, so evidence need not
come from a party (`_oferecidaPelaParte` does not matter); only evidence the judge finds necessary is admitted. -/
def provaAdmitida986 (_oferecidaPelaParte julgadaNecessaria : Bool) : Bool := julgadaNecessaria

/-- Source: Lei 41/2013 [anexo] art. 986 n.º 3 (vigor 1900-01-01). Sentences are given within 15 days. The article does not
name the start; `conclusao` is the day the case is ready for the judge to decide. -/
def fimSentenca986 (C : Cal) (urg : Bool) (conclusao : Nat) : Nat := termo C urg conclusao 15

/-- Source: Lei 41/2013 [anexo] art. 986 n.º 4 (vigor 1900-01-01). A lawyer is compulsory only at the appeal stage. -/
def advogadoObrigatorio986 (faseDeRecurso : Bool) : Bool := faseDeRecurso

inductive Requerentes993 | ambos | umConjuge
  deriving DecidableEq

/-- Grounds of opposition to the conversion. -/
inductive Fundamento993 | reconciliacao | outro
  deriving DecidableEq

inductive Passo993
  /-- the sentence is given at once. -/
  | sentencaImediata
  /-- the 15 days to oppose are running. -/
  | aguardaOposicao
  /-- an admissible opposition must be decided. -/
  | apreciaOposicao
  deriving DecidableEq

/-- Source: Lei 41/2013 [anexo] art. 993 n.º 4 (vigor 1900-01-01). The only ground of opposition is reconciliation. -/
def fundamentoAdmissivel993 (f : Fundamento993) : Bool := f == .reconciliacao

/-- Source: Lei 41/2013 [anexo] art. 993 n.ºs 2 a 5 (vigor 1900-01-01). Requested by both spouses: sentence at once. Requested
by one: the other is notified (in person or through a lawyer, if there is one) to oppose within 15 days, and without an
admissible opposition the sentence is given at once. `oposicao` = day and ground. (n.º 1: the request is joined to the
separation case.) -/
def passo993 (C : Cal) (urg : Bool) (r : Requerentes993) (notificacao : Nat) (oposicao : Option (Nat × Fundamento993))
    (dia : Nat) : Passo993 :=
  match r with
  | .ambos => .sentencaImediata
  | .umConjuge =>
    let fim := termo C urg notificacao 15
    let admissivel := match oposicao with
      | some (t, f) => decide (t ≤ fim) && decide (t ≤ dia) && fundamentoAdmissivel993 f
      | none => false
    if admissivel then .apreciaOposicao
    else if dia ≤ fim then .aguardaOposicao
    else .sentencaImediata

end Law.Acts.Lei_41_2013.P004
