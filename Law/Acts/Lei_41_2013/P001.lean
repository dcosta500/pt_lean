import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Código de Processo Civil (Lei 41/2013): transition, parties, jurisdiction, acts and service of process

## Articles formalized
Approving act, 5 (transition of pending declaratory actions). Code (anexo): 18, 27 (minors, lack of capacity), 37
(joinder), 50, 51 (lawyers), 63 (exclusive jurisdiction), 92, 99, 103, 108, 112 (preliminary questions, lack of
jurisdiction, conflicts), 120 (suspicion of the judge), 145, 148, 151 (acts, copies, hearings), 217 (new allotment),
225, 226, 228, 229, 230-A, 233, 238 (service of process).

## Modelling choices and readings
* Days are `Date.toDays` numbers. A period in which an act must be done ends on `Law.Prazos.cpcEnd C u s n` (CPC 138: start
  day excluded, suspended in judicial holidays unless the process is urgent, flag `u`, moved to the next open day). The three
  extra days with a fine (139 n.º 5) and *justo impedimento* are not added.
* A waiting period ("passados 30 dias") is over from the day after its last counted day (`decorridos`); its end is not moved.
* A period in months ends on the corresponding day (`addMonths`, CC 279 c)). The month of 92 n.º 2 is turned into its
  number of days and then counted as a procedural period (138 n.º 4). The two months of 27 n.º 4
  protect a right that is exercised in court: their end passes from a Sunday, a holiday or the
  judicial holidays (Código Civil arts. 279 e) and 296, `passaFimEmJuizo`). The other readings: only
  a Sunday or holiday moves it; or a prescription is a duration, and its end does not pass.
* Where the text does not say when a period starts (18 n.º 5, 92 n.º 2, 112 n.º 1, 151 n.º 2, 226 n.º 2) or sets no length (27 n.º 3, 37 n.º 4,
  145 n.º 5), the start or the length is an input.
* Decreto 5: "após a entrada em vigor" is read as from 1 September 2013 (decreto 8), so every action is either new or pending.
* 18 n.º 4 "reinicia-se": the rest of the period or the whole of it, see `contagem_leituras`.
* 37 n.º 5 and 99 n.º 2: the starting event is the day the decision becomes final.
* 108 n.º 1: "da primeira notificação … ou da primeira intervenção" is read as whichever comes first.
* 112: a conflict is urgent (111 n.º 3), so the five days are not suspended. The judge's five-day "vista" starts when the
  file is sent.
* 120 n.º 1: a listed situation is taken as a ground by itself ("nomeadamente"); anything else needs the judgment
  `outroMotivoSerioEGrave`. In a), affinity of the spouse is an input apart from the ties of the judge;
  ties covered by 115 only through a person living with the judge (115 n.º 1 i)) are not told apart.
* 151 n.º 7: the release is tied to a delay with "justificados obstáculos", see `dispensa_leituras`.
* 225 n.º 7: the power of attorney must be less than four years old on the day of service.
* 228 n.º 5 and 230-A n.ºs 6 and 9 count plain calendar days (the letter waits eight days; "oitavo / trigésimo dia
  posterior").
* 229 n.º 2: "apesar da notificação feita" is read as a notice given before the service, see `notificacao_posterior`.
* 233: the two working days are counted from the service, which the text does not say.
* 230-A n.º 10: if another service was completed first, it stands. N.º 11 speaks of "o decurso dos 30 dias, nos termos do n.º 10"; the 30 days are in n.º 9, and it is read so.

## Findings
* `art226_remissao`: 226 n.º 6 lets the registry appoint the enforcement agent unless the author made "a declaração prevista
  no n.º 8 do artigo 231.º". N.º 8 is the declaration that service by an enforcement agent is wanted at once; the
  declaration that a court officer should serve is n.º 9 (so cited by 256 n.º 1 and 552 n.º 11). Read to the letter, the
  author who asks for an agent and names none gets none, and the one who asks for an officer gets an agent. This depends on reading n.º 6 literally; a court could correct the reference by interpretation.

## Left out
Content of rules found elsewhere: general requirements of joinder (36), allotment procedure (204, 213), content of the notice
of service (227), service by agent (231, 232), edital service (240 to 243), court fees due, 228 n.ºs 3 and 10 (identity
data, signature by code), 151 n.ºs 4 and 5 (prompt communications without a measure of time).
-/

namespace Law.Acts.Lei_41_2013.P001

open Law.Prazos (Cal cpcEnd addC addC_add addC_all addC_ge addMonths roll_mono multa multa_ratio
  passaFimEmJuizo)

/-! ## Counting helpers -/

/-- The act of day `acto` is done in a period of `n` days started by an event of day `inicio` (CPC 138). -/
def emPrazo (C : Cal) (urgente : Bool) (inicio n acto : Nat) : Bool := decide (acto ≤ cpcEnd C urgente inicio n)

/-- Days that count for a procedural period: all in an urgent process, otherwise those outside judicial holidays. -/
def conta (C : Cal) (urgente : Bool) (d : Nat) : Bool := urgente || !C.fer d

/-- A waiting period of `n` days from `inicio` is over on the day `hoje`. -/
def decorridos (C : Cal) (urgente : Bool) (inicio n hoje : Nat) : Bool :=
  decide (addC (conta C urgente) inicio n < hoje)

/-- Number of days of the `k` calendar months that follow `t`. -/
def diasDeMeses (t : Date) (k : Nat) : Nat := (addMonths t k).toDays - t.toDays

/-! ## Decreto, art. 5 — pending declaratory actions -/

/-- Entry into force of the Code (decreto, artigo 8.º). -/
def entradaEmVigor : Nat := Date.toDays ⟨2013, 9, 1⟩

/-- Kinds of rules of the new Code told apart by artigo 5.º. -/
inductive Norma
  | formaDoProcesso   -- n.º 2
  | atosDosArticulados -- n.º 3
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [decreto] art. 5 n.ºs 1, 2 e 3 (vigor 1900-01-01). Whether a rule of the new Code applies to a declaratory action filed on day `instaurada`: always to new ones; to pending ones, at once, except the rules on the form of process and on the acts of the pleadings phase. -/
def aplicaNovoCPC (instaurada : Nat) (n : Norma) : Bool :=
  decide (entradaEmVigor ≤ instaurada) ||
    match n with
    | .formaDoProcesso | .atosDosArticulados => false
    | .outra => true

/-- Source: Lei 41/2013 [decreto] art. 5 n.º 4 (vigor 1900-01-01). In an action that was in the pleadings phase on the entry into force, the parties are notified once that phase ends and have 15 days from the notification to file or change their evidence requests. -/
def requerimentoProbatorioTransitorio (C : Cal) (urgente pendente naFaseDosArticulados : Bool)
    (fimDosArticulados notificacao acto : Nat) : Bool :=
  pendente && naFaseDosArticulados && decide (fimDosArticulados ≤ notificacao) && emPrazo C urgente notificacao 15 acto

/-- Who tries an action under the transitional rules; `regraGeral` means that artigo 5.º does not decide. -/
inductive Julgador
  | tribunalColetivo
  | juizDeCirculo
  | regraGeral
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [decreto] art. 5 n.ºs 5 e 6 (vigor 1900-01-01). Pending actions with the collective court already admitted are tried by it. New actions above the limit of the Relação go to the "juiz de círculo" while the Lei de Organização do Sistema Judiciário is not in force (from day `entradaLOSJ`), unless the 1961 Code excluded the collective court. -/
def julgador (instaurada : Nat) (coletivoJaAdmitido : Bool) (valor alcadaRelacao : Cents) (hoje entradaLOSJ : Nat)
    (cpc1961ExcluiaColetivo : Bool) : Julgador :=
  if instaurada < entradaEmVigor then
    if coletivoJaAdmitido then .tribunalColetivo else .regraGeral
  else if hoje < entradaLOSJ ∧ alcadaRelacao < valor ∧ cpc1961ExcluiaColetivo = false then .juizDeCirculo
  else .regraGeral

/-! ## Art. 18 — disagreement between the parents who represent a minor -/

/-- Moment at which the disagreement arises. -/
inductive MomentoDesacordo
  | antesDaAcao                     -- n.º 1: whether to sue
  | noDecurso (fimDoPrazoDoAto : Nat) -- n.º 2: last day for the first act affected by the disagreement
  | intervencaoEmCausaPendente      -- n.º 5: bringing the minor into a pending case
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 18 n.ºs 1, 2 e 5 (vigor 1900-01-01). Either parent may ask the court to settle the disagreement; if it arises during the case about its conduct, only within the period for the first procedural act affected. -/
def pedidoAdmissivel (representadoPorAmbos desacordo : Bool) (m : MomentoDesacordo) (pedido : Nat) : Bool :=
  representadoPorAmbos && desacordo &&
    match m with
    | .noDecurso fim => decide (pedido ≤ fim)
    | .antesDaAcao | .intervencaoEmCausaPendente => true

/-- Source: Lei 41/2013 [anexo] art. 18 n.ºs 2 e 5 (vigor 1900-01-01). Whether the request stays the case: yes in the situations of n.ºs 2 and 5; before the action there is no case to stay. -/
def suspendeInstancia : MomentoDesacordo → Bool
  | .antesDaAcao => false
  | .noDecurso _ => true
  | .intervencaoEmCausaPendente => true

/-- What the judge may decide. -/
inductive DecisaoRepresentacao
  | soUmDosPais | curadorEspecial | ministerioPublico | outra
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 18 n.º 3 (vigor 1900-01-01). The decision is in order if the Ministério Público was heard, the other parent too when only one asked, and it follows the minor's interest; the listed solutions are examples ("podendo"). An appeal lies. -/
def decisaoRegular (requereramAmbos ouvidoOutro ouvidoMP conformeInteresseDoMenor : Bool) (_ : DecisaoRepresentacao) : Bool :=
  (requereramAmbos || ouvidoOutro) && ouvidoMP && conformeInteresseDoMenor

/-- Source: Lei 41/2013 [anexo] art. 18 n.º 4 (vigor 1900-01-01). Last day of the suspended period of `n` days, of which `gastos` had run, counted from the notification of the decision to the representative appointed. `doInicio` is the reading of "reinicia-se" by which the whole period starts again; otherwise only the rest runs. -/
def fimPrazoSuspenso (C : Cal) (urgente doInicio : Bool) (n gastos notificacao : Nat) : Nat :=
  cpcEnd C urgente notificacao (if doInicio then n else n - gastos)

/-- Source: Lei 41/2013 [anexo] art. 18 n.º 5 (vigor 1900-01-01). Where a minor must be brought into a pending case, the court of the case decides the disagreement in 30 days (counted here from the request, which the text does not say). -/
def decisaoEmPrazo (C : Cal) (urgente : Bool) (pedido decisao : Nat) : Bool := emPrazo C urgente pedido 30 decisao

theorem cpcEnd_mono_n (C : Cal) (u : Bool) (s : Nat) {a b : Nat} (h : a ≤ b) : cpcEnd C u s a ≤ cpcEnd C u s b := by
  unfold cpcEnd
  apply roll_mono
  cases u
  · simpa using Law.Prazos.addC_mono_k _ s h
  · simp; omega

/-- The two readings of "reinicia-se" in 18 n.º 4: starting afresh never ends earlier, and they agree when nothing had run. -/
theorem contagem_leituras (C : Cal) (u : Bool) (n g s : Nat) :
    fimPrazoSuspenso C u false n g s ≤ fimPrazoSuspenso C u true n g s ∧
    fimPrazoSuspenso C u false n 0 s = fimPrazoSuspenso C u true n 0 s := by
  constructor
  · simpa [fimPrazoSuspenso] using cpcEnd_mono_n C u s (Nat.sub_le n g)
  · simp [fimPrazoSuspenso]

/-! ## Art. 27 — curing the lack of capacity or of representation -/

/-- Fate of what was done before the representative came in. -/
inductive EfeitoSuprimento
  /-- The defect was not cured: the representative neither intervened nor was served. -/
  | vicioSubsiste
  | segueComoSemVicio
  /-- Everything after the defect is void; the periods for the acts not ratified run again and the acts may be renewed. -/
  | anuladoPosteriorAoVicio
  /-- The parents disagree on renewing: artigo 18.º applies. -/
  | aplicaArtigo18
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 27 n.ºs 1 e 2 (vigor 2019-02-10). The defect is cured by the intervention or service of the lawful representative; if the earlier acts are ratified the case goes on as if there had been no defect, otherwise what followed the defect is void. -/
def suprimento (intervencaoOuCitacao ratifica : Bool) : EfeitoSuprimento :=
  if !intervencaoOuCitacao then .vicioSubsiste
  else if ratifica then .segueComoSemVicio
  else .anuladoPosteriorAoVicio

/-- Answer of the parent who had been left out. -/
inductive RespostaPreterido
  | silencio | ratifica | naoRatifica
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 27 n.º 3 (vigor 2019-02-10). One parent was left out: if duly notified and silent in the period set (or ratifying), the earlier acts are ratified; if they are not ratified and the parents disagree on repeating the action or renewing the acts, artigo 18.º applies. -/
def preteridoUmDosPais (devidamenteNotificado : Bool) (r : RespostaPreterido) (desacordoSobreRenovacao : Bool) :
    EfeitoSuprimento :=
  if !devidamenteNotificado then .vicioSubsiste
  else match r with
    | .silencio | .ratifica => .segueComoSemVicio
    | .naoRatifica => if desacordoSobreRenovacao then .aplicaArtigo18 else .anuladoPosteriorAoVicio

/-- Source: Lei 41/2013 [anexo] art. 27 n.º 4 (vigor 2019-02-10). Day on which prescription or
caducity is complete: if the incapable person is the author, the case was annulled from the start
and the period ended after the filing or ends in the two months after the annulment, it is complete
only at the end of those two months, passed as for an act in court.

`termo` is the last day of the original period, already passed. -/
def fimPrescricao (incapazAutor anuladoDesdeOInicio : Bool) (propositura termo : Nat)
    (anulacao : Date) : Nat :=
  let doisMeses := (passaFimEmJuizo (addMonths anulacao 2)).toDays
  if incapazAutor && anuladoDesdeOInicio && decide (propositura ≤ termo) &&
      decide (termo ≤ doisMeses) then
    doisMeses
  else termo

/-- The two months end on Sunday, 8 March 2026, and pass to Monday; ending on 20 July, in the
judicial holidays, they pass to 1 September. -/
example : fimPrescricao true true (Date.toDays ⟨2025, 1, 1⟩) (Date.toDays ⟨2026, 2, 1⟩)
      ⟨2026, 1, 8⟩ = Date.toDays ⟨2026, 3, 9⟩ ∧
    fimPrescricao true true (Date.toDays ⟨2025, 1, 1⟩) (Date.toDays ⟨2026, 2, 1⟩)
      ⟨2026, 5, 20⟩ = Date.toDays ⟨2026, 9, 1⟩ := by
  decide +kernel

/-- The rule never shortens a period, and an action of the incapable person that was in time when filed can always be repeated
in the two months after the annulment. -/
theorem fimPrescricao_protege (prop termo : Nat) (a : Date) (h : prop ≤ termo) :
    fimPrescricao true true prop termo a =
      max termo (passaFimEmJuizo (addMonths a 2)).toDays := by
  unfold fimPrescricao
  by_cases h2 : termo ≤ (passaFimEmJuizo (addMonths a 2)).toDays <;> simp [h, h2] <;> omega

/-! ## Art. 37 — obstacles to joinder -/

/-- Source: Lei 41/2013 [anexo] art. 37 n.ºs 1, 2 e 3 (vigor 1900-01-01). Joinder is barred if it may offend rules of international, subject-matter or hierarchical jurisdiction, or if the forms of process differ, unless they are not manifestly incompatible, there is a relevant interest or the joint decision is indispensable, and the judge authorises it (and then adapts the procedure). -/
def coligacaoAdmissivel (ofendeCompetencia formasDiferentes manifestamenteIncompativel interesseRelevante indispensavel
    juizAutoriza : Bool) : Bool :=
  !ofendeCompetencia &&
    (!formasDiferentes || (!manifestamenteIncompativel && (interesseRelevante || indispensavel) && juizAutoriza))

/-- Outcome for one claim after the order of 37 n.º 4. -/
inductive DestinoPedido
  | prossegue | absolvicaoDaInstancia
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 37 n.º 4 (vigor 1900-01-01). Fate of a claim: if joint trial has a serious drawback, stated in a reasoned order, the author is told to choose in the period set (last day `fim`). With no choice in time (`none` or late) the defendant is absolved from the instance for all claims; with one, for the claims not chosen (38 n.º 3). -/
def destinoPedido (inconvenienteGrave : Bool) (fim : Nat) (indicacao : Option Nat) (pedidoIndicado : Bool) : DestinoPedido :=
  if !inconvenienteGrave then .prossegue
  else match indicacao with
    | none => .absolvicaoDaInstancia
    | some d => if d ≤ fim && pedidoIndicado then .prossegue else .absolvicaoDaInstancia

/-- Source: Lei 41/2013 [anexo] art. 37 n.º 5 (vigor 1900-01-01). Day to which the civil effects of the filing (or of the service) go back: that of the first case if the new action is filed within 30 days from the day the order of separation became final, otherwise the day of the new fact. -/
def dataEfeitosCivis (C : Cal) (urgente : Bool) (transito novaAcao factoNoPrimeiro factoNoNovo : Nat) : Nat :=
  if emPrazo C urgente transito 30 novaAcao then factoNoPrimeiro else factoNoNovo

/-! ## Arts. 50 and 51 — technical help and appointment of a lawyer -/

/-- Source: Lei 41/2013 [anexo] art. 50 n.ºs 1, 2 e 3 (vigor 1900-01-01). The technician is admitted if the case raises technical questions for which the lawyer is not prepared, the person and the questions were stated in the case up to 10 days before the final hearing, and the help was not refused as unnecessary. The lawyer of the other party has the same right. -/
def assistenciaAdmitida (questaoTecnica semPreparacao indicaPessoaEQuestoes recusadaPorDesnecessaria : Bool)
    (indicacao audienciaFinal : Nat) : Bool :=
  questaoTecnica && semPreparacao && indicaPessoaEQuestoes && decide (indicacao + 10 ≤ audienciaFinal) &&
    !recusadaPorDesnecessaria

/-- Source: Lei 41/2013 [anexo] art. 50 n.º 4 (vigor 1900-01-01). The technician has the lawyer's rights only for the questions for which he was appointed, under the lawyer's direction, and never to make oral pleadings. -/
def tecnicoPodeIntervir (questaoDesignada sobDirecaoDoAdvogado alegacaoOral : Bool) : Bool :=
  questaoDesignada && sobDirecaoDoAdvogado && !alegacaoOral

/-- Source: Lei 41/2013 [anexo] art. 51 n.º 1 (vigor 1900-01-01). The party may ask the bar for a lawyer if nobody in the judicial district accepts the case willingly. -/
def podePedirNomeacao (alguemAceitaNaCircunscricao : Bool) : Bool := !alguemAceitaNaCircunscricao

/-- Source: Lei 41/2013 [anexo] art. 51 n.º 2 (vigor 1900-01-01). The appointed lawyer must act, under pain of disciplinary proceedings, unless he asked to be excused within five days from the notification and whoever appointed him held the excuse lawful. -/
def deveExercerPatrocinio (C : Cal) (urgente : Bool) (notificacao : Nat) (escusa : Option Nat) (julgadaLegitima : Bool) : Bool :=
  match escusa with
  | none => true
  | some d => !(emPrazo C urgente notificacao 5 d && julgadaLegitima)

/-! ## Art. 63 — exclusive jurisdiction of the Portuguese courts -/

/-- A State of domicile. -/
inductive Estado
  | portugal
  | outroMembroUE (codigo : Nat)
  | terceiro (codigo : Nat)
  deriving DecidableEq, Repr

/-- A lease of property in Portugal, with the facts of 63 a). -/
structure Arrendamento where
  usoPessoalTemporario : Bool
  /-- The lease is for at most six consecutive months. -/
  ateSeisMesesConsecutivos : Bool
  arrendatarioPessoaSingular : Bool
  domicilioProprietario : Estado
  domicilioArrendatario : Estado
  domicilioRequerido : Estado
  deriving DecidableEq, Repr

/-- Subject of the dispute; the flag says whether the link with Portugal required by the rule exists. -/
inductive Materia
  | direitosReais (imovelEmPortugal : Bool)
  | arrendamento (imovelEmPortugal : Bool) (a : Arrendamento)
  /-- Validity of the constitution, dissolution, or validity of the decisions of the bodies; seat by Portuguese private
  international law. -/
  | sociedades (sedeEmPortugal : Bool)
  | registosPublicos (conservadosEmPortugal : Bool)
  | execucaoSobreImoveis (situadosEmPortugal : Bool)
  /-- Insolvency or revitalisation; domicile of the person or seat of the legal person. -/
  | insolvencia (domicilioOuSedeEmPortugal : Bool)
  | outra
  deriving DecidableEq, Repr

inductive Competencia
  | exclusivaPortugal
  /-- The courts of the defendant's Member State are equally competent. -/
  | portugalE (e : Estado)
  | semExclusividade
  deriving DecidableEq, Repr

def Estado.membroUE : Estado → Bool
  | .terceiro _ => false
  | _ => true

/-- Source: Lei 41/2013 [anexo] art. 63 a) (vigor 1900-01-01). When the courts of the defendant's Member State are also competent for a lease: temporary personal use for at most six consecutive months, tenant a natural person, owner and tenant domiciled in the same Member State. -/
def foroDoRequeridoAdmitido (a : Arrendamento) : Bool :=
  a.usoPessoalTemporario && a.ateSeisMesesConsecutivos && a.arrendatarioPessoaSingular &&
    decide (a.domicilioProprietario = a.domicilioArrendatario) && a.domicilioProprietario.membroUE &&
    a.domicilioRequerido.membroUE

/-- Source: Lei 41/2013 [anexo] art. 63 a) a e) (vigor 1900-01-01). Matters in which the Portuguese courts have exclusive jurisdiction, with the exception for short leases (which adds nothing if the defendant is domiciled in Portugal). -/
def competencia : Materia → Competencia
  | .direitosReais b | .sociedades b | .registosPublicos b | .execucaoSobreImoveis b | .insolvencia b =>
      if b then .exclusivaPortugal else .semExclusividade
  | .arrendamento b a =>
      if !b then .semExclusividade
      else if foroDoRequeridoAdmitido a && decide (a.domicilioRequerido ≠ .portugal) then .portugalE a.domicilioRequerido
      else .exclusivaPortugal
  | .outra => .semExclusividade

/-- If the defendant is the owner or the tenant, the exception helps only those who both live in the same *other* Member State:
with both domiciled in Portugal, or outside the Union, the jurisdiction stays exclusive. -/
theorem excecao_arrendamento (a : Arrendamento) (e : Estado)
    (hr : a.domicilioRequerido = a.domicilioProprietario ∨ a.domicilioRequerido = a.domicilioArrendatario)
    (h : competencia (.arrendamento true a) = .portugalE e) :
    ∃ k, e = .outroMembroUE k ∧ a.domicilioProprietario = e ∧ a.domicilioArrendatario = e := by
  obtain ⟨u, s, p, dp, da, dr⟩ := a
  simp only [competencia] at h
  split at h
  · simp at *
  · split at h
    · rename_i _ hc
      simp [foroDoRequeridoAdmitido] at hc hr h
      obtain ⟨⟨⟨⟨_, heq⟩, _⟩, hm⟩, hne⟩ := hc
      subst heq; subst h
      have hdr : dr = dp := by rcases hr with h | h <;> exact h
      subst hdr
      cases dr with
      | portugal => exact absurd rfl hne
      | outroMembroUE k => exact ⟨k, rfl, rfl, rfl⟩
      | terceiro k => simp [Estado.membroUE] at hm
    · exact absurd h (by simp)

/-! ## Art. 92 — preliminary questions for another court -/

/-- State of the civil action whose outcome depends on a question for the criminal or the administrative court. -/
inductive QuestaoPrejudicial
  /-- The judge did not stay the case: he goes on. -/
  | prossegue
  | aguardaTribunalCompetente
  /-- The stay lapsed: the judge of the action decides the question, with effect only in this case. -/
  | decideComEfeitoSoNoProcesso
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 92 n.ºs 1 e 2 (vigor 1900-01-01). The judge may stay the case; the stay lapses on day `hoje` if the criminal or administrative action was not brought within one month (counted from `inicio`, which the text does not state), or if that case has stood still for a month through the negligence of the parties (`paradoDesde`, only if the stop is due to the parties' negligence). -/
def questaoPrejudicial (C : Cal) (urgente dependeDeOutroTribunal juizSuspende : Bool) (inicio : Date)
    (acaoExercida : Option Nat) (paradoDesde : Option Date) (paragemPorNegligenciaDasPartes : Bool) (hoje : Nat) :
    QuestaoPrejudicial :=
  let fim := cpcEnd C urgente inicio.toDays (diasDeMeses inicio 1)
  let naoExercida := decide (fim < hoje) && !acaoExercida.any (fun d => decide (d ≤ fim))
  let parado := match paradoDesde with
    | none => false
    | some p => paragemPorNegligenciaDasPartes && decide ((addMonths p 1).toDays ≤ hoje)
  if !(dependeDeOutroTribunal && juizSuspende) then .prossegue
  else if naoExercida || parado then .decideComEfeitoSoNoProcesso
  else .aguardaTribunalCompetente

/-! ## Arts. 99, 103, 108, 112 — lack of jurisdiction and conflicts -/

/-- Reason for the absolute lack of jurisdiction, as far as 99 n.º 3 tells them apart. -/
inductive FundamentoIncompetencia
  | pactoPrivativoDeJurisdicao | pretericaoDeTribunalArbitral | outro
  deriving DecidableEq, Repr

inductive EfeitoIncompetenciaAbsoluta
  | indeferimentoLiminar | absolvicaoDaInstancia
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 99 n.º 1 (vigor 1900-01-01). Effect of absolute lack of jurisdiction: rejection in the preliminary order where the process allows it ("quando o processo o comportar"), otherwise absolution of the defendant from the instance. -/
def efeitoIncompetenciaAbsoluta (processoComportaIndeferimentoLiminar : Bool) : EfeitoIncompetenciaAbsoluta :=
  if processoComportaIndeferimentoLiminar then .indeferimentoLiminar else .absolvicaoDaInstancia

/-- Source: Lei 41/2013 [anexo] art. 99 n.ºs 2 e 3 (vigor 1900-01-01). The pleadings are kept and the file sent to the right court if the decision came after the end of the pleadings, the author asks within 10 days from the day it became final and the defendant gives no justified opposition; never for breach of a jurisdiction agreement or of an arbitral court's competence. -/
def aproveitaArticulados (C : Cal) (urgente : Bool) (f : FundamentoIncompetencia) (articuladosFindos : Bool)
    (transito : Nat) (requerimento : Option Nat) (oposicaoJustificadaDoReu : Bool) : Bool :=
  decide (f = .outro) && articuladosFindos && !oposicaoJustificadaDoReu &&
    match requerimento with
    | none => false
    | some d => emPrazo C urgente transito 10 d

/-- Source: Lei 41/2013 [anexo] art. 103 n.ºs 1 e 3 (vigor 1900-01-01). Last day for the defendant to plead relative lack of jurisdiction, with his evidence: that of the contestação, opposition or answer, or, where there is none of these, that of the other means of defence he may use. -/
def fimArguicaoRelativa (fimContestacaoOposicaoResposta : Option Nat) (fimOutroMeioDeDefesa : Nat) : Nat :=
  fimContestacaoOposicaoResposta.getD fimOutroMeioDeDefesa

/-- Source: Lei 41/2013 [anexo] art. 103 n.ºs 2 e 3 (vigor 1900-01-01). Last day for the author to answer, with his evidence: that of the next pleading of the action or, if there is none, 10 days after being notified of the defendant's pleading. -/
def fimRespostaAutor (C : Cal) (urgente : Bool) (fimArticuladoSubsequente : Option Nat) (notificacaoAoAutor : Nat) : Nat :=
  fimArticuladoSubsequente.getD (cpcEnd C urgente notificacaoAoAutor 10)

/-- Source: Lei 41/2013 [anexo] art. 108 n.º 1 (vigor 1900-01-01). The respondent may plead that the court of appeal lacks jurisdiction within 10 days from the first notification made to him or his first intervention in the process, whichever came first; before either, the period does not run. -/
def arguicaoTribunalRecurso (C : Cal) (urgente : Bool) (primeiraNotificacao primeiraIntervencao : Option Nat) (arguicao : Nat) : Bool :=
  match primeiraNotificacao, primeiraIntervencao with
  | none, none => true
  | some a, none | none, some a => emPrazo C urgente a 10 arguicao
  | some a, some b => emPrazo C urgente (min a b) 10 arguicao

/-- Who raised the conflict (artigo 111.º). -/
inductive Suscitante
  | tribunal | ministerioPublico | autor | reu
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 112 n.º 1 (vigor 1900-01-01). Who may answer, (author, defendant): only the party opposite to the one who raised the conflict, or both if it was not raised by a party. -/
def podemPronunciarSe : Suscitante → Bool × Bool
  | .autor => (false, true)
  | .reu => (true, false)
  | .tribunal | .ministerioPublico => (true, true)

/-- Source: Lei 41/2013 [anexo] art. 112 n.ºs 1 e 2 (vigor 1900-01-01). Last days of the two successive periods of five days: the answer of the parties, from `notificacao` (start not stated in the text), then the opinion of the Ministério Público, from the day `vista` the file goes to it. The process is urgent. -/
def prazosConflito (C : Cal) (notificacao vista : Nat) : Nat × Nat :=
  (cpcEnd C true notificacao 5, cpcEnd C true vista 5)

/-! ## Art. 120 — grounds for suspicion of the judge -/

/-- Family tie, by blood or affinity. -/
inductive Vinculo
  | linhaReta
  | colateral (grau : Nat)
  deriving DecidableEq, Repr

/-- Tie between the judge and a party that already bars him by 115 n.º 1 b): direct line or 2nd collateral degree. -/
def impedidoPor115 : Vinculo → Bool
  | .linhaReta => true
  | .colateral g => decide (g ≤ 2)

/-- Ties reached by 120 n.º 1 a): direct line or up to the 4th collateral degree. -/
def noAmbitoDe120 : Vinculo → Bool
  | .linhaReta => true
  | .colateral g => decide (g ≤ 4)

/-- Facts on which 120 rests. "Próximo" in c) and d): the judge, the spouse, or a relative or in-law of either in the
direct line; b) adds the "unido de facto". -/
structure FactosSuspeicao where
  /-- Tie of the judge with a party, or with someone whose interest would let him be a main party. -/
  vinculoJuiz : Option Vinculo
  /-- The same for a tie of the judge's spouse. -/
  vinculoConjuge : Option Vinculo
  /-- b) The judge, spouse, partner or direct-line relative is party to a case in which one of the parties is the judge. -/
  parteEhJuizEmCausaDoJuiz : Bool
  /-- c) Case, civil or (n.º 2) criminal with those persons as victims, complainants or accused, between a party or the party's
  spouse and a "próximo": `some none` = still pending, `some (some d)` = ended on `d`. -/
  causaEntreEles : Option (Option Date)
  /-- c) That case is one of 115 n.º 1 g). -/
  causaCompreendidaEm115g : Bool
  /-- d) A "próximo" is creditor or debtor of a party, or has a legal interest in a decision in a party's favour. -/
  creditoDividaOuInteresse : Bool
  /-- n.º 3: the action was brought, or the credit acquired, to obtain a ground to refuse the judge. -/
  acaoPropostaParaRecusar : Bool
  creditoAdquiridoParaRecusar : Bool
  /-- e) The judge is protutor, presumed heir, donee or employer of a party, or sits on the board of a legal person that is. -/
  ligacaoPessoalOuOrganica : Bool
  /-- f) Gifts because of the case, or means given for its expenses. -/
  dadivasOuMeiosParaDespesas : Bool
  /-- g) Serious enmity or great intimacy with a party or its lawyers. -/
  inimizadeOuIntimidade : Bool
  outroMotivoSerioEGrave : Bool

/-- Source: Lei 41/2013 [anexo] art. 120 n.º 1 a) (vigor 1900-01-01). Kinship or affinity of the judge or the spouse with a party, in the direct line or up to the 4th collateral degree, if not already covered by artigo 115.º (which reaches the judge's own kin up to the 2nd collateral degree, not the spouse's). -/
def suspeicaoA (f : FactosSuspeicao) : Bool :=
  (f.vinculoJuiz.any noAmbitoDe120 && !f.vinculoJuiz.any impedidoPor115) || f.vinculoConjuge.any noAmbitoDe120

/-- Source: Lei 41/2013 [anexo] art. 120 n.ºs 1 c), 2 e 3 (vigor 1900-01-01). A case, civil or criminal, pending or ended in the three years before `ref`, outside 115 n.º 1 g), and not brought in order to refuse the judge. -/
def suspeicaoC (f : FactosSuspeicao) (ref : Nat) : Bool :=
  !f.causaCompreendidaEm115g && !f.acaoPropostaParaRecusar &&
    match f.causaEntreEles with
    | none => false
    | some none => true
    | some (some fim) => decide (ref ≤ (addMonths fim 36).toDays)

/-- Source: Lei 41/2013 [anexo] art. 120 n.ºs 1 d) e 3 (vigor 1900-01-01). Credit, debt or legal interest in the outcome, unless the credit was acquired in order to refuse the judge. -/
def suspeicaoD (f : FactosSuspeicao) : Bool := f.creditoDividaOuInteresse && !f.creditoAdquiridoParaRecusar

/-- Source: Lei 41/2013 [anexo] art. 120 n.º 1 (vigor 1900-01-01). The parties may oppose suspicion to the judge on any of the grounds a) to g), or another serious and grave reason apt to raise distrust of his impartiality. -/
def podeOporSuspeicao (f : FactosSuspeicao) (ref : Nat) : Bool :=
  suspeicaoA f || f.parteEhJuizEmCausaDoJuiz || suspeicaoC f ref || suspeicaoD f || f.ligacaoPessoalOuOrganica ||
    f.dadivasOuMeiosParaDespesas || f.inimizadeOuIntimidade || f.outroMotivoSerioEGrave

/-- For the judge's own ties, ground a) is only the 3rd and 4th collateral degrees: the words "em linha reta" never apply to
them, because 115 n.º 1 b) already bars the judge there. -/
theorem suspeicaoA_so_terceiro_e_quarto_grau (f : FactosSuspeicao) (v : Vinculo) (hj : f.vinculoJuiz = some v)
    (hc : f.vinculoConjuge = none) : suspeicaoA f = true ↔ v = .colateral 3 ∨ v = .colateral 4 := by
  cases v with
  | linhaReta => simp [suspeicaoA, hj, hc, impedidoPor115, noAmbitoDe120]
  | colateral g => simp [suspeicaoA, hj, hc, impedidoPor115, noAmbitoDe120]; omega

/-! ## Art. 145 — proof of payment of the court fee -/

/-- How the act was filed, for 145 n.º 4. -/
inductive ViaApresentacao
  | eletronica            -- a): proof as set by the portaria
  | suporteFisico         -- b): 144 n.º 7 a) to c), proof by attaching the document
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 145 n.º 4 (vigor 2019-09-16). Whether the proof was given in the proper way for the way the act was filed. -/
def meioDeProvaAdequado (v : ViaApresentacao) (nosTermosDaPortaria documentoJunto : Bool) : Bool :=
  match v with
  | .eletronica => nosTermosDaPortaria
  | .suporteFisico => documentoJunto

/-- Source: Lei 41/2013 [anexo] art. 145 n.ºs 1 e 2 (vigor 2019-09-16). Proof is made if no fee is due, if the full fee was paid before and proved (a lower payment counts as none), or if legal aid was granted and is proved or already shown in the file. -/
def comprovado (taxaDevida : Cents) (pagoEComprovado : Option Cents) (apoioConcedido apoioComprovado apoioJaNosAutos : Bool) : Bool :=
  decide (taxaDevida ≤ 0) || pagoEComprovado.any (fun p => decide (taxaDevida ≤ p)) ||
    (apoioConcedido && (apoioComprovado || apoioJaNosAutos))

inductive ConsequenciaTaxa
  | regular
  /-- The document is not refused; the party may still prove until `ate`. -/
  | podeComprovarAte (ate : Nat)
  /-- The party is notified to attach the proof, under the legal sanctions (n.º 5). -/
  | parteNotificadaParaJuntar
  /-- The sanctions of artigos 570.º and 642.º. -/
  | cominacoes570e642
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 145 n.ºs 3 e 5 (vigor 2019-09-16). State on day `hoje` of an act (not the initial petition) of day `ato`. `prova` is the day of the proof. Without proof in the 10 days after the act the sanctions of 570 and 642 apply; a party acting alone, where no lawyer is required, is first notified and is liable only if it does not comply. -/
def faltaDeComprovacao (C : Cal) (urgente praticadoPelaParteSemMandatarioObrigatorio notificadaENaoCumpriu : Bool) (ato : Nat)
    (prova : Option Nat) (hoje : Nat) : ConsequenciaTaxa :=
  let fim := cpcEnd C urgente ato 10
  if prova.any (fun d => decide (d ≤ fim ∧ d ≤ hoje)) then .regular
  else if hoje ≤ fim then .podeComprovarAte fim
  else if praticadoPelaParteSemMandatarioObrigatorio && !notificadaENaoCumpriu then .parteNotificadaParaJuntar
  else .cominacoes570e642

/-! ## Art. 148 — duplicates and copies -/

inductive PecaEmPapel
  | articulado                          -- n.º 1
  | requerimentoAlegacaoOuDocumento     -- n.º 2
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 148 n.ºs 1, 2 e 4 (vigor 2019-09-16). Copies due with a document handed in or posted (144 n.º 7 a) and b)): as many as the registry needs for non-electronic service and notification. The judge may waive, for special reasons, only the copies of n.º 2. -/
def copiasDevidas (entregueNaSecretariaOuCorreio : Bool) (p : PecaEmPapel) (citacoesENotificacoesNaoEletronicas : Nat)
    (razoesEspeciais juizDispensa : Bool) : Nat :=
  if !entregueNaSecretariaOuCorreio then 0
  else if decide (p = .requerimentoAlegacaoOuDocumento) && razoesEspeciais && juizDispensa then 0
  else citacoesENotificacoesNaoEletronicas

/-- Source: Lei 41/2013 [anexo] art. 148 n.º 3 (vigor 2019-09-16). What the party pays for missing copies, in 10⁻⁵ cent (`Law.Prazos.multa`): notified by the registry, it may hand them in within two days with the fine of 139 n.º 5 a); failing that it pays the cost of the certificate and the highest fine of 139 n.º 5, that of c). -/
def custoDasCopiasEmFalta (C : Cal) (urgente : Bool) (notificacao : Nat) (entrega : Option Nat) (taxa uc custoCertidao : Nat) : Nat :=
  if entrega.any (emPrazo C urgente notificacao 2) then multa 1 taxa uc
  else custoCertidao * 100000 + multa 3 taxa uc

/-- Letting the two days pass costs at least four times as much as complying, whatever the fee and the unit of account, and at
most fourteen times plus the certificate. -/
theorem copias_degrau (C : Cal) (u : Bool) (s d taxa uc custo : Nat) (h : d ≤ cpcEnd C u s 2) :
    4 * custoDasCopiasEmFalta C u s (some d) taxa uc custo ≤ custoDasCopiasEmFalta C u s none taxa uc custo ∧
    custoDasCopiasEmFalta C u s none taxa uc custo ≤
      custo * 100000 + 14 * custoDasCopiasEmFalta C u s (some d) taxa uc custo := by
  have := multa_ratio taxa uc
  simp [custoDasCopiasEmFalta, emPrazo, h]
  omega

/-! ## Art. 151 — setting and starting hearings -/

/-- Source: Lei 41/2013 [anexo] art. 151 n.ºs 1 e 2 (vigor 1900-01-01). The notice of a lawyer who cannot attend is in order if the date was not set by prior agreement, the obstacle is other court work already set, the hearing and the case are identified, alternatives are proposed after contact with the other lawyers, all within five days (from `conhecimento`, which the text does not state). -/
def comunicacaoImpedimentoRegular (C : Cal) (urgente dataAcordada outroServicoJudicialJaMarcado identificaDiligenciaEProcesso
    propoeAlternativasAposContacto : Bool) (conhecimento comunicacao : Nat) : Bool :=
  !dataAcordada && outroServicoJudicialJaMarcado && identificaDiligenciaEProcesso && propoeAlternativasAposContacto &&
    emPrazo C urgente conhecimento 5 comunicacao

/-- Source: Lei 41/2013 [anexo] art. 151 n.º 3 (vigor 1900-01-01). The judge may change the date after weighing the reasons; the other participants are notified only after the five days of n.º 2 are over, so not on a day up to its end. -/
def podeNotificarDemaisIntervenientes (C : Cal) (urgente dataAcordada : Bool) (conhecimento hoje : Nat) : Bool :=
  dataAcordada || decide (cpcEnd C urgente conhecimento 5 < hoje)

/-- Source: Lei 41/2013 [anexo] art. 151 n.ºs 6 e 7 (vigor 1900-01-01). At minute `agora` a participant is released: the hearing set for minute `hora` has not started, there are justified obstacles, and they were not told to him (lawyers by the judge, others by the registry) within 30 minutes. -/
def dispensaAutomatica (hora agora : Nat) (iniciada obstaculosJustificados : Bool) (comunicacao : Option Nat) : Bool :=
  !iniciada && obstaculosJustificados && decide (hora + 30 < agora) &&
    !comunicacao.any (fun c => decide (c ≤ hora + 30))

/-- The other reading of 151 n.º 7: silence releases the participants whatever the cause of the delay. -/
def dispensaAutomaticaLata (hora agora : Nat) (iniciada : Bool) (comunicacao : Option Nat) : Bool :=
  dispensaAutomatica hora agora iniciada true comunicacao

/-- To the letter, n.º 7 punishes the lack of "a comunicação referida no número anterior", due only for justified obstacles. So the
two readings part exactly where the delay is unjustified: a court late without a reason would release nobody. -/
theorem dispensa_leituras (hora agora : Nat) (i : Bool) (j : Bool) (c : Option Nat) :
    dispensaAutomatica hora agora i j c ≠ dispensaAutomaticaLata hora agora i c ↔
      j = false ∧ dispensaAutomaticaLata hora agora i c = true := by
  cases j <;> simp [dispensaAutomaticaLata, dispensaAutomatica, and_assoc]

/-! ## Art. 217 — new allotment in the higher courts -/

/-- What happened to the rapporteur or to one of the two adjunct judges. -/
inductive SituacaoJuiz
  | impedido115a129                          -- a)
  | impedido661 (dias : Nat)                 -- b) and c): absence or impediment under 661, with its length
  | deixouOTribunal                          -- d)
  | nenhuma
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 217 n.º 1 (vigor 2025-10-22). A new allotment is made if the judge is barred by 115 to 129, is barred under 661 for more than 60 days or, in an urgent process, for any time, or no longer belongs to the court. -/
def haNovaDistribuicao (urgente : Bool) : SituacaoJuiz → Bool
  | .impedido115a129 | .deixouOTribunal => true
  | .impedido661 dias => urgente || decide (60 < dias)
  | .nenhuma => false

inductive Lugar
  | relator | adjunto1 | adjunto2
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 217 n.º 3 (vigor 2025-10-22). Places drawn again (the rapporteur by 213 n.º 3 a), adjuncts by 213 n.º 3 b)): when the rapporteur is replaced, also each adjunct who has not had the file for judgment (`visto1`, `visto2`); when an adjunct is replaced, only that place. -/
def lugaresADistribuir (visto1 visto2 : Bool) : Lugar → List Lugar
  | .relator => .relator :: ((if visto1 then [] else [.adjunto1]) ++ (if visto2 then [] else [.adjunto2]))
  | .adjunto1 => [.adjunto1]
  | .adjunto2 => [.adjunto2]

/-! ## Art. 225 — forms of service -/

inductive FormaCitacao
  | viaEletronica                 -- n.º 2 a)
  | viaPostal                     -- n.º 2 b)
  | contactoPessoal               -- n.º 2 c): enforcement agent or court officer
  | promovidaPorMandatario        -- n.º 3 (237, 238)
  | pessoaDiversaEncarregada      -- n.º 6
  | mandatarioDoCitando           -- n.º 7
  | edital                        -- n.º 8
  deriving DecidableEq, Repr

/-- Facts on which the less usual forms depend. -/
structure FactosCitacao where
  /-- n.º 6: the law provides for service on another person in this case. -/
  leiPreveTerceiro : Bool
  /-- n.º 7: day of the power of attorney with special powers to be served, if any. -/
  procuracaoComPoderesEspeciais : Option Date
  ausenteEmParteIncerta : Bool
  pessoasIncertas : Bool

/-- Source: Lei 41/2013 [anexo] art. 225 n.ºs 1, 2, 3, 6, 7 e 8 (vigor 2024-11-10). Whether a natural person may be served in a given form on day `dia`: on the lawyer only with special powers given less than four years before; by edital only if absent in an unknown place or if the persons are unknown. -/
def formaAdmissivel (f : FactosCitacao) (dia : Nat) : FormaCitacao → Bool
  | .viaEletronica | .viaPostal | .contactoPessoal | .promovidaPorMandatario => true
  | .pessoaDiversaEncarregada => f.leiPreveTerceiro
  | .mandatarioDoCitando => f.procuracaoComPoderesEspeciais.any (fun p => decide (dia < (addMonths p 48).toDays))
  | .edital => f.ausenteEmParteIncerta || f.pessoasIncertas

/-- Source: Lei 41/2013 [anexo] art. 225 n.º 6 (vigor 2024-11-10). Service on another person is equated to personal service, and the person to be served is presumed to have known of it in time unless the contrary is proved. -/
def conhecimentoOportuno (provaEmContrario : Bool) : Bool := !provaEmContrario

/-- What happened to a service by electronic or postal means. -/
inductive EventoCitacao
  | consultaEletronicaCertificada (dia : Nat)      -- n.º 4
  | cartaEntregueComAviso (dia : Nat)              -- n.º 5
  | depositoDaCarta229n5 (dia : Nat)               -- n.º 5
  | recusaCertificada229n3 (dia : Nat)             -- n.º 5
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 225 n.ºs 4 e 5 (vigor 2024-11-10). Day on which the service counts as made: electronic by the certified consultation; postal by the delivery of the registered letter, its deposit under 229 n.º 5 or the certified refusal under 229 n.º 3. -/
def citacaoEfetuada : EventoCitacao → Option Nat
  | .consultaEletronicaCertificada d | .cartaEntregueComAviso d | .depositoDaCarta229n5 d | .recusaCertificada229n3 d => some d
  | .outro => none

/-! ## Art. 226 — the registry acts of its own motion -/

/-- Source: Lei 41/2013 [anexo] art. 226 n.ºs 2 e 3 (vigor 1900-01-01). Duties of the registry on day `hoje` while no service was made, (tell the author, bring the file to the judge): the first once 30 days have passed, the second 30 days after the end of that period. -/
def deveresDaSecretaria (C : Cal) (urgente efetuada : Bool) (inicio hoje : Nat) : Bool × Bool :=
  (!efetuada && decorridos C urgente inicio 30 hoje,
   !efetuada && decorridos C urgente (addC (conta C urgente) inicio 30) 30 hoje)

/-- The file reaches the judge only after 60 counted days without service, for every calendar. -/
theorem conclusao_apos_60_dias (C : Cal) (u : Bool) (s t : Nat) :
    (deveresDaSecretaria C u false s t).2 = decorridos C u s 60 t ∧
    ((deveresDaSecretaria C u false s t).2 = true → s + 60 < t) := by
  have h : (deveresDaSecretaria C u false s t).2 = decorridos C u s 60 t := by
    simp [deveresDaSecretaria, decorridos, ← addC_add]
  refine ⟨h, fun h' => ?_⟩
  rw [h] at h'
  have := addC_ge (conta C u) s 60
  simp [decorridos] at h'
  omega

/-- Situations of 226 n.º 4. -/
inductive CasoCitacao
  | casoEspecialPrevistoNaLei                 -- a)
  | procedimentoCautelarOuPreviaAudiencia     -- b)
  | proposituraDeveSerAnunciada               -- c)
  | terceiroChamadoAIntervir                  -- d)
  | execucaoArt726n6e7                        -- e)
  | citacaoUrgente                            -- f)
  | restantes
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 226 n.ºs 1 e 4 (vigor 1900-01-01). Service needs a prior order of the judge only in the cases a) to f); otherwise the registry proceeds by itself. -/
def dependeDeDespachoPrevio : CasoCitacao → Bool
  | .restantes => false
  | _ => true

/-- Source: Lei 41/2013 [anexo] art. 226 n.º 5 (vigor 1900-01-01). Effects of the order to serve: (an appeal lies, the questions that could have led to a preliminary rejection are precluded). Neither. -/
def efeitosDespachoDeCitacao : Bool × Bool := (false, false)

/-- What the author stated in the petition about who serves. -/
structure DeclaracaoAutor where
  designouAgente : Bool
  designacaoSemEfeito : Bool
  /-- 231 n.º 8: service by an enforcement agent at once, without trying the post first. -/
  querAgenteSemViaPostal : Bool
  /-- 231 n.º 9: service by a court officer. -/
  querFuncionarioJudicial : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 226 n.º 6 (vigor 1900-01-01). To the letter: the registry appoints an enforcement agent (720 n.º 2) if the author neither named one nor made "a declaração prevista no n.º 8 do artigo 231.º", or if the appointment has no effect. -/
def secretariaDesignaAgente (d : DeclaracaoAutor) : Bool :=
  (!d.designouAgente && !d.querAgenteSemViaPostal) || d.designacaoSemEfeito

/-- The same rule with the reference corrected to 231 n.º 9, the declaration that a court officer should serve. -/
def secretariaDesignaAgenteCorrigida (d : DeclaracaoAutor) : Bool :=
  (!d.designouAgente && !d.querFuncionarioJudicial) || d.designacaoSemEfeito

/-- FINDING. With the reference of 226 n.º 6 to 231 n.º 8 taken to the letter, the author who wants an enforcement agent and names
none gets no appointment, and the author who wants a court officer instead has an agent appointed; with n.º 9 both come right. -/
theorem art226_remissao :
    secretariaDesignaAgente ⟨false, false, true, false⟩ = false ∧
    secretariaDesignaAgente ⟨false, false, false, true⟩ = true ∧
    secretariaDesignaAgenteCorrigida ⟨false, false, true, false⟩ = true ∧
    secretariaDesignaAgenteCorrigida ⟨false, false, false, true⟩ = false := by decide

/-- The two versions differ exactly when the author named nobody and made one of the two declarations but not the other. -/
theorem art226_remissao_casos (d : DeclaracaoAutor) :
    secretariaDesignaAgente d ≠ secretariaDesignaAgenteCorrigida d ↔
      d.designouAgente = false ∧ d.designacaoSemEfeito = false ∧ d.querAgenteSemViaPostal ≠ d.querFuncionarioJudicial := by
  obtain ⟨a, b, c, e⟩ := d
  cases a <;> cases b <;> cases c <;> cases e <;> decide

/-! ## Art. 228 — service by post -/

/-- Why not even a notice could be left. -/
inductive MotivoSemAviso
  | mudouDeResidenciaOuTrabalho (novoEnderecoIndicadoAoDistribuidor : Bool)  -- n.º 8
  | ausenteEmParteIncerta (novoEnderecoApurado : Bool)                       -- n.º 9
  | outro
  deriving DecidableEq, Repr

/-- What the postman found. -/
inductive ResultadoPostal
  | assinadoPeloCitando (dia : Nat)
  | assinadoPorTerceiro (dia : Nat) (encontraSeNaResidenciaOuTrabalho declaraPoderEntregarProntamente : Bool)
  /-- The person to be served, or someone of n.º 2, refuses to sign or to take the letter. -/
  | recusa
  /-- Notice left on `dia`; `levantada` is the day the letter was collected, if it was. -/
  | avisoDeixado (dia : Nat) (levantada : Option Nat)
  | semAviso (m : MotivoSemAviso)
  deriving DecidableEq, Repr

inductive SeguimentoPostal
  | citadoEm (dia : Nat)
  /-- The letter was given to someone who could not receive it: service not made under n.º 2. -/
  | entregaIrregular
  /-- Returned to the court with a note of the incident or after the eight days: the postal service failed. -/
  | devolvida
  /-- The registry sends a new registered letter to the new address. -/
  | novaCartaParaNovoEndereco
  /-- Enquiries of 236 n.º 1 made, no new address found. -/
  | semEnderecoAposDiligencias236
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 228 n.º 5 (vigor 2024-11-10). Last day on which the letter is at the addressee's disposal at the post office: eight days from the notice. -/
def ultimoDiaLevantamento (aviso : Nat) : Nat := aviso + 8

/-- Source: Lei 41/2013 [anexo] art. 228 n.ºs 2, 5, 6, 7, 8 e 9 (vigor 2024-11-10). What follows from each result of the letter: it may be signed for by a third person only if found at the home or workplace and declaring to be able to hand it over promptly; refusal and non-collection in eight days return it; a new address means a new letter. The day of service is that of the signature (230 n.º 1). -/
def seguimentoPostal : ResultadoPostal → SeguimentoPostal
  | .assinadoPeloCitando d => .citadoEm d
  | .assinadoPorTerceiro d noLocal declara => if noLocal && declara then .citadoEm d else .entregaIrregular
  | .recusa => .devolvida
  | .avisoDeixado a (some l) => if l ≤ ultimoDiaLevantamento a then .citadoEm l else .devolvida
  | .avisoDeixado _ none => .devolvida
  | .semAviso (.mudouDeResidenciaOuTrabalho novo) => if novo then .novaCartaParaNovoEndereco else .devolvida
  | .semAviso (.ausenteEmParteIncerta novo) => if novo then .novaCartaParaNovoEndereco else .semEnderecoAposDiligencias236
  | .semAviso .outro => .devolvida

/-! ## Art. 229 — agreed domicile -/

/-- Source: Lei 41/2013 [anexo] art. 229 n.º 1 (vigor 1900-01-01). The agreed domicile is used in actions for the performance of money obligations from a written contract with such a clause, if the value is not above the limit of the Relação or the obligation concerns the continuous supply of goods or services. -/
def citacaoNoDomicilioConvencionado (obrigacaoPecuniaria contratoEscrito convencaoDeDomicilio : Bool) (valor alcadaRelacao : Cents)
    (fornecimentoContinuado : Bool) : Bool :=
  obrigacaoPecuniaria && contratoEscrito && convencaoDeDomicilio &&
    (decide (valor ≤ alcadaRelacao) || fornecimentoContinuado)

/-- Source: Lei 41/2013 [anexo] art. 229 n.º 2 (vigor 1900-01-01). A change of the agreed domicile can be set up against the author if the relations under the contract are over, or if he was notified by registered letter with notice of receipt before the filing or in the 30 days after the change. -/
def alteracaoOponivel (relacoesExtintas : Bool) (notificacaoRegistadaComAviso : Option Nat) (alteracao propositura : Nat) : Bool :=
  relacoesExtintas ||
    notificacaoRegistadaComAviso.any (fun n => decide (n < propositura) || decide (n ≤ alteracao + 30))

/-- Source: Lei 41/2013 [anexo] art. 229 n.º 2 (vigor 1900-01-01). A service at the former domicile has no effect if the change had been notified in time and the service was made on another person or by deposit (n.º 5). Made on the person himself it stands. -/
def citacaoNoAnteriorSemEfeito (notificacao alteracao propositura citacao : Nat) (pessoaDiversa porDeposito : Bool) : Bool :=
  alteracaoOponivel false (some notificacao) alteracao propositura && decide (notificacao ≤ citacao) &&
    (pessoaDiversa || porDeposito)

/-- A notice given in the 30 days after the change but after the service is in time, and still the service stands under the
reading "apesar da notificação feita" = notice already given: the defendant who moved can lose the benefit of the 30 days. -/
theorem notificacao_posterior (n alt prop cit : Nat) (pd dep : Bool) (h : n ≤ alt + 30) (hc : cit < n) :
    alteracaoOponivel false (some n) alt prop = true ∧ citacaoNoAnteriorSemEfeito n alt prop cit pd dep = false := by
  simp [alteracaoOponivel, citacaoNoAnteriorSemEfeito, h, Nat.not_le.mpr hc]

/-- Results of the first letter sent to the agreed domicile. -/
inductive PrimeiraCarta
  | recebida (dia : Nat)
  | recusadaPeloCitando (certificacao : Nat)     -- n.º 3
  | recusadaPorPessoaDiversa                     -- n.º 4
  | naoLevantada                                 -- n.º 4
  deriving DecidableEq, Repr

inductive SeguimentoConvencionado
  | citadoEm (dia : Nat)
  /-- A second registered letter, warning of the consequence of 230 n.º 2. -/
  | repeteCitacao
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 229 n.ºs 3 e 4 (vigor 1900-01-01). First letter: refused by the person to be served, the service is made on the certified refusal; not collected, or refused by someone else, it is repeated. -/
def primeiraCarta229 : PrimeiraCarta → SeguimentoConvencionado
  | .recebida d | .recusadaPeloCitando d => .citadoEm d
  | .recusadaPorPessoaDiversa | .naoLevantada => .repeteCitacao

/-- Source: Lei 41/2013 [anexo] art. 229 n.º 5 (vigor 1900-01-01). Second letter: the letter itself is left and the postman certifies the day; if it cannot be put in the mailbox a notice is left. The day of service is the certified one or, with a notice, the 8th day after (230 n.º 2). -/
def segundaCarta229 (dia : Nat) (depositoPossivel : Bool) : Nat := if depositoPossivel then dia else dia + 8

/-! ## Art. 230-A — electronic service of natural persons -/

/-- Source: Lei 41/2013 [anexo] art. 230-A n.ºs 1 e 12 (vigor 2024-11-10). Electronic service applies to natural persons who chose it by registering their e-mail address, and not where a domicile was agreed under artigo 229.º. -/
def citacaoEletronicaAplicavel (pessoaSingular registouEndereco domicilioConvencionado229 : Bool) : Bool :=
  pessoaSingular && registouEndereco && !domicilioConvencionado229

/-- Source: Lei 41/2013 [anexo] art. 230-A n.º 6 (vigor 2024-11-10). On day `hoje` a notice must go by post to the home or workplace: the service was not opened up to the 8th day after it was made available on day `disponibilizacao`. -/
def avisoPostalDevido (disponibilizacao : Nat) (consulta : Option Nat) (hoje : Nat) : Bool :=
  decide (disponibilizacao + 8 < hoje) && !consulta.any (fun c => decide (c ≤ disponibilizacao + 8))

/-- What follows a postal notice that could not be left. -/
inductive AvisoFalhado
  | repeteAvisoParaNovoEndereco   -- n.º 8
  | aguardaOs30Dias               -- n.º 7, n.º 9
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 230-A n.ºs 7 e 8 (vigor 2024-11-10). If the notice cannot be left because the addressee moved and a new address was given to the postman, it is sent again there; otherwise n.º 9 applies. -/
def avisoNaoDeixado (mudouDeEndereco novoEnderecoIndicado : Bool) : AvisoFalhado :=
  if mudouDeEndereco && novoEnderecoIndicado then .repeteAvisoParaNovoEndereco else .aguardaOs30Dias

/-- Source: Lei 41/2013 [anexo] art. 230-A n.ºs 9 e 11 (vigor 2024-11-10). On day `hoje` the registry may turn to service by enforcement agent (231): the service was not opened up to and including the 30th day and counts as returned (a later opening only fixes the day of service, n.º 10), or the case cannot wait for the 30 days and has not been opened yet. -/
def passaAoArtigo231 (disponibilizacao : Nat) (consulta : Option Nat) (naoPodeAguardar : Bool) (hoje : Nat) : Bool :=
  (decide (disponibilizacao + 30 < hoje) && !consulta.any (fun c => decide (c ≤ disponibilizacao + 30))) ||
    (naoPodeAguardar && !consulta.any (fun c => decide (c ≤ hoje)))

/-- Source: Lei 41/2013 [anexo] art. 230-A n.º 9 (vigor 2024-11-10). On day `hoje`, after the 30 days, not having opened the service in them is presumed to be a refusal to receive it, unless the contrary is shown. -/
def presumeSeRecusa (disponibilizacao : Nat) (consulta : Option Nat) (demonstracaoEmContrario : Bool) (hoje : Nat) : Bool :=
  decide (disponibilizacao + 30 < hoje) && !consulta.any (fun c => decide (c ≤ disponibilizacao + 30)) && !demonstracaoEmContrario

/-- Source: Lei 41/2013 [anexo] art. 230-A n.º 10 (vigor 2024-11-10). Day of service, given the day it was opened and the day another means (231 or other) was completed: the consultation, even after the 30 days, if it came before the other service was completed; otherwise that service. -/
def dataCitacaoEletronica (consulta outroMeio : Option Nat) : Option Nat :=
  match consulta, outroMeio with
  | none, o => o
  | some c, none => some c
  | some c, some a => if c < a then some c else some a

/-! ## Art. 233 — warning letter after service on someone else -/

/-- How the service was made, for artigo 233.º. -/
inductive ModoCitacao
  | naPropriaPessoa
  | postalEmTerceiro        -- 228 n.º 2
  | horaCertaEmTerceiro     -- 232 n.º 2 b)
  | afixacaoDaNota          -- 232 n.º 4
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 233 (vigor 1900-01-01). Whether a registered letter must still be sent to the person served: always when the service was made on someone else or by posting up the notice. -/
def exigeCartaRegistada : ModoCitacao → Bool
  | .naPropriaPessoa => false
  | _ => true

/-- Source: Lei 41/2013 [anexo] art. 233 a) a d) (vigor 1900-01-01). The letter is in order if sent within two working days of the service and stating the day and manner of the service, the period for the defence and the sanctions, where the duplicate is and, if it was made on a person, who that was. -/
def cartaRegular (C : Cal) (m : ModoCitacao) (citacao envio : Nat) (dataEModo prazoECominacoes destinoDuplicado
    identidadeDoRecetor : Bool) : Bool :=
  decide (envio ≤ addC C.biz citacao 2) && dataEModo && prazoECominacoes && destinoDuplicado &&
    (identidadeDoRecetor || decide (m = .afixacaoDaNota))

/-! ## Art. 238 — service arranged by the lawyer -/

/-- Source: Lei 41/2013 [anexo] art. 238 n.º 1 (vigor 1900-01-01). The papers are in order if the lawyer himself states the elements of 227 and the person in charge dates and signs the record. -/
def documentacaoRegular (elementosEspecificadosPeloMandatario datada assinadaPeloEncarregado : Bool) : Bool :=
  elementosEspecificadosPeloMandatario && datada && assinadaPeloEncarregado

/-- Source: Lei 41/2013 [anexo] art. 238 n.º 2 (vigor 1900-01-01). On day `hoje` the lawyer must report and the service goes back to the general terms: it was not made, for whatever reason, in 30 days from the request of 237 n.º 2. -/
def voltaAosTermosGerais (C : Cal) (urgente : Bool) (solicitacao : Nat) (citacao : Option Nat) (hoje : Nat) : Bool :=
  decide (cpcEnd C urgente solicitacao 30 < hoje) && !citacao.any (emPrazo C urgente solicitacao 30)

/-- Source: Lei 41/2013 [anexo] art. 238 n.º 3 (vigor 1900-01-01). The lawyer is liable in civil law for acts or omissions of the person in charge done with fault; disciplinary and criminal liability is apart. -/
def mandatarioResponde (atoOuOmissaoDoEncarregado culpa : Bool) : Bool := atoOuOmissaoDoEncarregado && culpa

end Law.Acts.Lei_41_2013.P001
