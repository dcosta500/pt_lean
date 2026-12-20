import Law.Common
import Law.Prazos.Counting
import Law.Processo.Administrativo

/-!
# CPA (DL 4/2015, anexo): notification, oral hearing, abandonment, fees, regulations, nullity,
# revocation, consequences of annulment, administrative appeals

Articles formalized: 114, 123, 132, 133, 137, 144, 154, 159, 161, 167, 172, 187, 189, 194, 198.
None triaged.

## Conventions
* A day is a day number (`Date.toDays`); a `Date` is used where a period in months or years starts.
* Periods in days are counted with `Law.Prazos.cpaEnd` (artigo 87.º): the day of the event is excluded,
  Saturdays, Sundays and holidays do not count, an end on a closed day moves on. All of these periods are
  shorter than six months, so the flag `long` is `false`.
* Periods in months or years (`fimMeses`) end on the corresponding day (artigo 279.º c) CC), weekends
  included, and an end on a closed day moves on (artigo 87.º f)). For one year or more the inclusion of
  weekends is artigo 87.º d). Six months is not "mais de seis meses", but a count of months cannot be
  suspended at weekends, so it is counted in the same way.
* "há mais de um ano" (172) and "parado por mais de seis meses" (132) measure an elapsed time, not a
  period for an act: they are compared with the corresponding day, without transfer.
* Where the article yields to a period fixed by another law, that period is an argument
  `lei : Option (Nat → Nat)`, from the day of the event to the last day.
* Matters of judgment (serious probability, good faith, public interest…) are inputs.

## Readings chosen
* 114 n.º 1: "designadamente" makes the three alíneas examples; every act is to be notified to its addressees.
* 114 n.º 5 and 159 do not say what starts the period: the day of the act. 137 n.º 1: the event is an
  argument (normally the entry into force of the legislative act). 189 n.º 3: the day of the request.
  187: the breach of the duty to decide (artigo 188.º n.º 3). 123 n.º 3: the day of the hearing postponed.
* 133: exemption for lack of means may be partial (artigo 15.º n.º 2); "quantia em falta" is what remains
  after the exemption and what was paid in time. Until the 10 days end the extinction can be prevented.
* 144 n.º 2: the limit attaches to each defect; a regulation that also has another defect stays open.
* 167 n.º 4: two readings of the start (`Inicio167`), compared in `leituras_prazo_revogacao`. The "mais
  dois anos" are added to the first, three years in all.
* 172 n.os 3 and 4: the year is measured back from a reference day given as an argument (normally the annulment).
* 189 n.º 4: two readings (`Leitura189`), compared in `leituras_suspensao`.
* 194 n.º 1 only states the exception for delegated competence. We read it as: the appeal goes to
  the organ that holds the delegated competence to decide it.

## Findings
* `boa_fe_sempre_satisfeita`: 167 n.º 5 compensates only good-faith beneficiaries of a revocation under n.º 2
  c), whose ground is supervening; n.º 6 tests good faith "à data da prática do ato revogado" by ignorance
  of the "existência" of the grounds. A ground that arose later did not exist on that date, so the test
  excludes nobody. It depends on reading "existência" literally (not as foreseeability).
* `sem_remessa_nao_ha_decurso`: the period of 198 n.º 1 runs from the "remessa do processo", which is in the
  hands of the author of the contested act (195 n.º 2). If the file is never sent, the period never starts, and
  in a necessary appeal silence never opens the courts under n.º 4. It depends on reading "data da remessa" as
  the actual sending, not as the day on which it was due; the Code has no rule for the missing remessa (CPTA artigo 67.º n.º 3, which imputes to the competent organ
  the inertia of an organ that did not forward a request, could be extended by analogy; that would close the gap).

## Other results (no defect claimed)
* `notificacao_em_prazo_e_tacito`: an act notified within the five days of 114 n.º 5 can still be too late to
  prevent tacit approval (130 n.º 2), where the law provides it.
* `fundamentacao_oral_a_tempo`: reasons of an oral act asked for after the 5th day of the reclamação period may
  lawfully arrive after it ends.
* `recurso_dirigido_ao_superior`: longest lawful duration of a hierarchical appeal, 93 working days.

## Left out
166 and 168-171 (other limits and effects of revocation and annulment); 124 n.º 1 b) (dispensing with the
hearing when no new date can be fixed); the amount under the general regime of "indemnização pelo sacrifício"
(167 n.º 5) and of the damages in 172 n.º 3; the courts' own powers preserved by 137 n.º 2 and 189 n.º 5.
-/

namespace Law.Acts.DL_4_2015.P002
open Law Law.Date Law.Prazos

/-- Last day of a period of `k` months from `t`: corresponding day, moved to the next day on which the
service is open (artigo 279.º c) CC and artigo 87.º d) and f) CPA). -/
def fimMeses (C : Cal) (t : Date) (k : Nat) : Nat := roll C.opn (toDays (addMonths t k))

/-- Last day of a period of `n` days from day `s`, unless another law fixes its own period. -/
def fimSupletivo (C : Cal) (lei : Option (Nat → Nat)) (s n : Nat) : Nat :=
  match lei with
  | some f => f s
  | none => cpaEnd C false s n

/-- More than `k` months have elapsed between `t` and day `hoje`. -/
def haMaisDe (k : Nat) (t : Date) (hoje : Nat) : Bool := decide (toDays (addMonths t k) < hoje)

/-! ## Artigo 114.º: notification of administrative acts -/

/-- The examples of n.º 1. -/
inductive Caso114
  /-- a) Decides a claim made by the addressee. -/
  | decidePretensao
  /-- b) Imposes duties, charges, onuses, subjections or sanctions, or causes loss. -/
  | impoeDeveresOuCausaPrejuizo
  /-- c) Creates, extinguishes, increases or reduces rights or protected interests, or affects the conditions of their exercise. -/
  | afetaDireitos
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 114 n.º 1 (vigor 2020-11-17). Acts must be notified to their addressees; the alíneas are examples ("designadamente"), so the case (`none` = none of them) does not change the duty. -/
def deveSerNotificado (temDestinatario : Bool) (_caso : Option Caso114) : Bool := temDestinatario

/-- What a notification contains, and the facts on which the required content depends. -/
structure Notificacao where
  textoIntegral : Bool
  fundamentacaoIncluida : Bool
  /-- Reasons must exist for this act (artigo 152.º). -/
  fundamentacaoDevida : Bool
  /-- Summary of both the content and the object of the act. -/
  resumoConteudoEObjeto : Bool
  /-- The act granted in full the claim made by the interested party. -/
  deferiuIntegralmente : Bool
  identificaProcedimento : Bool
  indicaAutor : Bool
  indicaData : Bool
  /-- The act is subject to a necessary administrative challenge. -/
  impugnacaoNecessaria : Bool
  indicaOrgaoDaImpugnacao : Bool
  indicaPrazoDaImpugnacao : Bool

/-- Source: DL 4/2015 [anexo] art. 114 n.º 2 a) and n.º 3 (vigor 2020-11-17). Full text with the reasons when due; a summary of content and object is enough if the claim was granted in full. -/
def Notificacao.textoConforme (n : Notificacao) : Bool :=
  (n.textoIntegral && (!n.fundamentacaoDevida || n.fundamentacaoIncluida)) ||
  (n.deferiuIntegralmente && n.resumoConteudoEObjeto)

/-- Source: DL 4/2015 [anexo] art. 114 n.º 2 a) to c) and n.º 3 (vigor 2020-11-17). Complete notification: text, procedure, author and date, and, only if the administrative challenge is necessary, the competent organ and the period. -/
def Notificacao.conforme (n : Notificacao) : Bool :=
  n.textoConforme && n.identificaProcedimento && n.indicaAutor && n.indicaData &&
  (!n.impugnacaoNecessaria || (n.indicaOrgaoDaImpugnacao && n.indicaPrazoDaImpugnacao))

/-- Source: DL 4/2015 [anexo] art. 114 n.º 4 (vigor 2020-11-17). After a court recognises an error or omission in the indication of the administrative challenge to use, that challenge may be used within 30 days of the decision becoming final (`transito`; `none` = no such final decision). -/
def impugnacaoAposErroReconhecido (C : Cal) (transito : Option Nat) (dia : Nat) : Bool :=
  match transito with
  | none => false
  | some t => decide (t ≤ dia) && decide (dia ≤ cpaEnd C false t 30)

/-- Source: DL 4/2015 [anexo] art. 114 n.º 5 (vigor 2020-11-17). Last day to notify an act of day `ato`: the period fixed by law or, failing one, five days. -/
def fimNotificacao (C : Cal) (lei : Option (Nat → Nat)) (ato : Nat) : Nat := fimSupletivo C lei ato 5

/-- An act taken on the last day `D` of the decision period and notified on any of the 2nd to 5th
working days after it respects artigo 114.º n.º 5, yet comes after "o primeiro dia útil seguinte ao
termo do prazo da decisão", up to which the notification must be sent to prevent tacit approval
(artigo 130.º n.º 2). Where the law provides for tacit approval the five days are in effect one. -/
theorem notificacao_em_prazo_e_tacito (C : Cal) (D k : Nat) (h2 : 2 ≤ k) (h5 : k ≤ 5) :
    addC C.biz D k ≤ fimNotificacao C none D ∧ next C.biz D < addC C.biz D k := by
  constructor
  · have h := addC_mono_k C.biz D h5
    have h' := roll_ge C.opn (addC C.biz D 5)
    simp only [fimNotificacao, fimSupletivo, cpaEnd, Bool.false_eq_true, ↓reduceIte]
    omega
  · exact addC_strict C.biz D (j := 1) (by omega)

/-! ## Artigo 123.º: oral hearing -/

inductive FormaAudiencia | presencial | teleconferencia
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 123 n.º 1 (vigor 1900-01-01). An oral hearing is held in person; teleconference is allowed when justified and the necessary means exist. -/
def formaAdmitida (justificaSe existemMeios : Bool) : FormaAudiencia → Bool
  | .presencial => true
  | .teleconferencia => justificaSe && existemMeios

/-- Source: DL 4/2015 [anexo] art. 123 n.º 2 (vigor 1900-01-01). Whether the absence of the interested party postpones the hearing: only if a justification was presented by the moment fixed for it (moments on any common time scale; `none` = not presented). -/
def adiaPorFalta (justificacaoApresentada : Option Nat) (momentoFixado : Nat) : Bool :=
  match justificacaoApresentada with
  | none => false
  | some m => decide (m ≤ momentoFixado)

/-- Source: DL 4/2015 [anexo] art. 123 n.º 3 (vigor 1900-01-01). Admissible new date after a postponement: within the 20 days following the hearing postponed, "em qualquer caso", that is with or without the agreement that the organ must try to reach. -/
def novaDataAdmissivel (C : Cal) (audienciaAdiada novaData : Nat) : Bool :=
  decide (audienciaAdiada < novaData) && decide (novaData ≤ cpaEnd C false audienciaAdiada 20)

/-- Source: DL 4/2015 [anexo] art. 123 n.º 4 (vigor 1900-01-01). Minutes must be drawn up with an extract of the arguments made by the interested party. -/
def ataConforme (lavrada contemExtratoDasAlegacoes : Bool) : Bool := lavrada && contemExtratoDasAlegacoes

/-! ## Artigo 132.º: abandonment -/

structure ProcedimentoParado where
  paradoDesde : Date
  imputavelAoInteressado : Bool
  /-- There is a public interest in the decision of the procedure. -/
  interessePublicoNaDecisao : Bool

/-- Source: DL 4/2015 [anexo] art. 132 n.º 1 (vigor 1900-01-01). The procedure is declared abandoned when it has been stopped for more than six months for a cause imputable to the interested party, unless there is a public interest in the decision. -/
def deserto (p : ProcedimentoParado) (hoje : Nat) : Bool :=
  p.imputavelAoInteressado && haMaisDe 6 p.paradoDesde hoje && !p.interessePublicoNaDecisao

structure Posicao where
  procedimentoPendente : Bool
  /-- The right that the private party wanted to exercise exists. -/
  direitoExiste : Bool
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 132 n.os 1 and 2 (vigor 1900-01-01). Effect of the declaration: the procedure ends, the right is untouched. -/
def declararDesercao (p : ProcedimentoParado) (hoje : Nat) (s : Posicao) : Posicao :=
  if deserto p hoje then { s with procedimentoPendente := false } else s

/-! ## Artigo 133.º: unpaid fees or expenses -/

structure TaxaProcedimental where
  /-- The law makes procedural acts depend on this fee or expense. -/
  condicionaAtos : Bool
  valor : Cents
  /-- Part from which the interested party is exempt for lack of means (artigo 15.º n.º 2): zero, part or all. -/
  isento : Cents
  /-- Paid up to `termo`. -/
  pagoNoPrazo : Cents
  /-- Last day of the period fixed for payment. -/
  termo : Nat
  /-- Later payment: day and amount. -/
  pagamentoPosterior : Option (Nat × Cents)

/-- Source: DL 4/2015 [anexo] art. 133 n.os 1 and 2 (vigor 1900-01-01). Amount missing at the end of the period, net of the exemption of artigo 15.º n.º 2. -/
def TaxaProcedimental.emFalta (t : TaxaProcedimental) : Cents := t.valor - t.isento - t.pagoNoPrazo

/-- Source: DL 4/2015 [anexo] art. 133 n.º 2 (vigor 1900-01-01). The extinction is prevented by paying double the missing amount within the 10 days after the end of the period. -/
def TaxaProcedimental.pagouEmDobro (C : Cal) (t : TaxaProcedimental) (hoje : Nat) : Bool :=
  match t.pagamentoPosterior with
  | none => false
  | some (dia, quantia) => decide (t.termo < dia) && decide (dia ≤ cpaEnd C false t.termo 10) &&
      decide (dia ≤ hoje) && decide (2 * t.emFalta ≤ quantia)

inductive EstadoTaxa
  /-- The procedure goes on. -/
  | prossegue
  /-- Not paid in time; the extinction can still be prevented by paying double. -/
  | faltaSanavel
  | extinto
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 133 n.os 1 and 2 (vigor 1900-01-01). State of the procedure on day `hoje`: extinct if a fee on which procedural acts depend was not paid in time, unless exempt or cured by double payment. -/
def estadoTaxa (C : Cal) (t : TaxaProcedimental) (hoje : Nat) : EstadoTaxa :=
  if t.condicionaAtos = false ∨ t.emFalta ≤ 0 ∨ hoje ≤ t.termo then .prossegue
  else if t.pagouEmDobro C hoje then .prossegue
  else if hoje ≤ cpaEnd C false t.termo 10 then .faltaSanavel
  else .extinto

/-! ## Artigo 137.º: regulation due and not issued -/

/-- Source: DL 4/2015 [anexo] art. 137 n.º 1 (vigor 1900-01-01). Last day to issue a regulation needed to make a legislative act enforceable: the period in the law or, if it is silent, 90 days from `inicio`. -/
def fimEmissaoRegulamento (C : Cal) (lei : Option (Nat → Nat)) (inicio : Nat) : Nat :=
  fimSupletivo C lei inicio 90

/-- Source: DL 4/2015 [anexo] art. 137 n.º 2 (vigor 1900-01-01). A person directly harmed by the omission may request the regulation from the competent organ once the period has passed without it (`emitidoEm` = day of issue). Going to court is not prejudiced. -/
def podeRequererEmissao (C : Cal) (necessarioAExequibilidade diretamentePrejudicado : Bool)
    (lei : Option (Nat → Nat)) (inicio : Nat) (emitidoEm : Option Nat) (hoje : Nat) : Bool :=
  necessarioAExequibilidade && diretamentePrejudicado &&
  decide (fimEmissaoRegulamento C lei inicio < hoje) &&
  (match emitidoEm with
   | none => true
   | some d => decide (hoje < d))

/-! ## Artigo 144.º: invalid regulations -/

structure VicioRegulamento where
  /-- The illegality is formal or procedural. -/
  formalOuProcedimental : Bool
  /-- The defect makes the regulation unconstitutional. -/
  geraInconstitucionalidade : Bool
  carenciaAbsolutaDeFormaLegal : Bool
  /-- A public consultation required by law was omitted. -/
  preteriuConsultaPublicaExigida : Bool
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 144 n.º 2 (vigor 1900-01-01). Defects subject to the six-month limit: formal or procedural, not causing unconstitutionality, and neither total lack of legal form nor omission of a compulsory public consultation. -/
def VicioRegulamento.sujeitoAPrazo (v : VicioRegulamento) : Bool :=
  v.formalOuProcedimental && !v.geraInconstitucionalidade && !v.carenciaAbsolutaDeFormaLegal &&
  !v.preteriuConsultaPublicaExigida

/-- Who acts against the regulation. -/
inductive Agente144 | interessado | orgaoAdministrativoCompetente | outro
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 144 n.os 1 and 2 (vigor 1900-01-01). An interested party may invoke, and the competent organ declare, the invalidity for defect `v` at any time, or for a defect under n.º 2 only within six months of the publication. -/
def podeAtacarRegulamento (C : Cal) (a : Agente144) (v : VicioRegulamento) (publicacao : Date) (hoje : Nat) : Bool :=
  (match a with
   | .interessado | .orgaoAdministrativoCompetente => true
   | .outro => false) &&
  (!v.sujeitoAPrazo || decide (hoje ≤ fimMeses C publicacao 6))

/-- A norm revoked by the invalid regulation. -/
structure NormaRevogada where
  ilegal : Bool
  /-- It ceased to be in force for another reason. -/
  deixouDeVigorarPorOutroMotivo : Bool

/-- Source: DL 4/2015 [anexo] art. 144 n.º 3 (vigor 1900-01-01). The declaration revives a norm that the regulation had revoked, unless the norm is illegal or ceased to be in force for another reason. -/
def NormaRevogada.repristinada (n : NormaRevogada) : Bool := !n.ilegal && !n.deixouDeVigorarPorOutroMotivo

/-- Effects of the administrative declaration of invalidity. -/
structure EfeitosDeclaracao where
  /-- First day of effects. -/
  desde : Nat
  repristina : Bool
  /-- The competent organ must state that the revival does not take place. -/
  deveReconhecerAfastamento : Bool

/-- Source: DL 4/2015 [anexo] art. 144 n.º 3 (vigor 1900-01-01). Effects from the date of issue of the regulation (not of its publication), and for a revoked norm either revival or the duty to recognise that it is excluded. -/
def efeitosDeclaracao (emissao : Nat) (n : NormaRevogada) : EfeitosDeclaracao :=
  { desde := emissao, repristina := n.repristinada, deveReconhecerAfastamento := !n.repristinada }

/-- What the retroactive declaration may meet. -/
inductive SituacaoAnterior
  | casoJulgado
  /-- Administrative act that can no longer be challenged. -/
  | atoInimpugnavel (desfavoravelAoDestinatario : Bool)
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 144 n.º 4 (vigor 1900-01-01). The retroactivity does not touch res judicata nor acts that became unchallengeable, except, among the latter, those unfavourable to their addressees. -/
def SituacaoAnterior.afetadaPelaRetroatividade : SituacaoAnterior → Bool
  | .casoJulgado => false
  | .atoInimpugnavel desfavoravel => desfavoravel
  | .outra => true

/-! ## Artigo 154.º: reasons of oral acts -/

structure AtoOral where
  /-- The act is one of those that need reasons under artigo 152.º n.º 1. -/
  sujeitoAFundamentacao : Bool
  constaDeAta : Bool

/-- Source: DL 4/2015 [anexo] art. 154 n.º 1 (vigor 1900-01-01). Last day to put the reasons in writing and communicate them in full: 10 days from the request of the interested party, made in order to challenge the act. `none`: no such duty. -/
def fimReducaoAEscrito (C : Cal) (a : AtoOral) (requerimentoParaImpugnar : Option Nat) : Option Nat :=
  if a.sujeitoAFundamentacao && !a.constaDeAta then
    requerimentoParaImpugnar.map (fun r => cpaEnd C false r 10)
  else none

/-- Source: DL 4/2015 [anexo] art. 154 n.º 2 (vigor 1900-01-01). Whether the lack of reasons can be relied on: not asking for them in writing changes nothing. -/
def faltaDeFundamentacaoInvocavel (faltaFundamentacao _requereuPorEscrito : Bool) : Bool := faltaFundamentacao

/-- Reclamação must be made within 15 days (artigo 191.º n.º 3). If the reasons are requested on the
`j`-th working day of that period (the day of the notification is `s`), an answer given on its last
lawful day arrives within the 15 days if and only if `j ≤ 5`. The Code does not say that the
request suspends the period. (Assumes no tolerância de ponto.) -/
theorem fundamentacao_oral_a_tempo (C : Cal) (hT : ∀ z, C.tol z = false) (hA : Adequate C.biz)
    (a : AtoOral) (hf : a.sujeitoAFundamentacao = true) (ha : a.constaDeAta = false) (s j : Nat) :
    ∃ e, fimReducaoAEscrito C a (some (addC C.biz s j)) = some e ∧
      (e ≤ cpaEnd C false s Law.Processo.Administrativo.prazoReclamacao ↔ j ≤ 5) := by
  refine ⟨_, by simp [fimReducaoAEscrito, hf, ha]; rfl, ?_⟩
  show cpaEnd C false _ (9 + 1) ≤ cpaEnd C false s (14 + 1) ↔ _
  rw [cpa_transfer_idle C hT hA, cpa_transfer_idle C hT hA, ← addC_add]
  constructor
  · intro h
    rcases Nat.lt_or_ge 5 j with h' | h'
    · have := addC_strict C.biz s (j := 14 + 1) (k := j + (9 + 1)) (by omega)
      omega
    · exact h'
  · intro h
    exact addC_mono_k C.biz s (by omega)

/-! ## Artigo 159.º: compulsory publication -/

/-- The elements of artigo 151.º n.º 1; each field says that the publication satisfies the alínea
(for a), c) and d), also when the element is not due in the case). -/
structure Mencoes151 where
  a_autoridadeEDelegacao : Bool
  b_destinatarios : Bool
  c_factosRelevantes : Bool
  d_fundamentacaoExigivel : Bool
  e_conteudoEObjeto : Bool
  f_data : Bool
  g_assinatura : Bool

def Mencoes151.todas (m : Mencoes151) : Bool :=
  m.a_autoridadeEDelegacao && m.b_destinatarios && m.c_factosRelevantes && m.d_fundamentacaoExigivel &&
  m.e_conteudoEObjeto && m.f_data && m.g_assinatura

/-- Day of publication in each place (`none` = not published there). -/
structure Publicacao where
  diarioDaRepublica : Option Nat
  publicacaoOficialDaEntidade : Option Nat
  /-- Institutional website of the entity. -/
  sitioInstitucional : Option Nat
  mencoes : Mencoes151

def feitaAte (dia : Option Nat) (fim : Nat) : Bool :=
  match dia with
  | none => false
  | some d => decide (d ≤ fim)

/-- Source: DL 4/2015 [anexo] art. 159 (vigor 1900-01-01). Applies when the law requires publication of the act without regulating its terms: in the Diário da República or the official publication of the entity, and also on its website, within 30 days of the act, with all the elements of artigo 151.º n.º 1. `none`: article not applicable. -/
def publicacaoConforme (C : Cal) (leiImpoePublicacao leiRegulaTermos : Bool) (ato : Nat) (p : Publicacao) : Option Bool :=
  if leiImpoePublicacao && !leiRegulaTermos then
    let fim := cpaEnd C false ato 30
    some ((feitaAte p.diarioDaRepublica fim || feitaAte p.publicacaoOficialDaEntidade fim) &&
      feitaAte p.sitioInstitucional fim && p.mencoes.todas)
  else none

/-! ## Artigo 161.º: null acts -/

/-- Source: DL 4/2015 [anexo] art. 161 n.º 2 h) (vigor 1900-01-01). Facts of the ground on
collegial organs. -/
structure VicioDeliberacao where
  /-- h) The act is a resolution of a collegial organ. -/
  deliberacaoColegial : Bool
  /-- h) -/
  tumultuosa : Bool
  /-- h) -/
  semQuorum : Bool
  /-- h) -/
  semMaioriaExigida : Bool

structure VicioAto extends VicioDeliberacao where
  /-- n.º 1: a law expressly makes the act null. -/
  nulidadeCominadaPorLei : Bool
  /-- a) -/
  usurpacaoDePoder : Bool
  /-- b) Outside the attributions of the ministry or public entity to which the author belongs. -/
  estranhoAsAtribuicoes : Bool
  /-- c) Object or content impossible. -/
  objetoImpossivel : Bool
  /-- c) Object or content unintelligible. -/
  objetoIninteligivel : Bool
  /-- c) Object or content that is, or is determined by, the commission of a crime. -/
  objetoCriminoso : Bool
  /-- d) -/
  ofendeConteudoEssencialDeDireitoFundamental : Bool
  /-- e) Misuse of power. -/
  desvioDePoder : Bool
  /-- e) The misuse was for purposes of private interest. -/
  fimDeInteressePrivado : Bool
  /-- f) -/
  coacaoFisica : Bool
  /-- f) -/
  coacaoMoral : Bool
  /-- g) -/
  carenciaAbsolutaDeFormaLegal : Bool
  /-- i) -/
  ofendeCasoJulgado : Bool
  /-- j) The act certifies facts. -/
  certificativo : Bool
  /-- j) The facts are untrue or do not exist. -/
  factosInveridicosOuInexistentes : Bool
  /-- k) -/
  obrigacaoPecuniariaNaoPrevistaNaLei : Bool
  /-- l) The legally required procedure was omitted altogether. -/
  pretericaoTotalDoProcedimento : Bool
  /-- l) -/
  estadoDeNecessidade : Bool

/-- Source: DL 4/2015 [anexo] art. 161 n.º 1 and n.º 2 a) to l) (vigor 1900-01-01). Grounds of nullity. The list of n.º 2 is introduced by "designadamente"; nullities in other laws enter through n.º 1. -/
def VicioAto.nulo (v : VicioAto) : Bool :=
  v.nulidadeCominadaPorLei ||
  v.usurpacaoDePoder ||
  v.estranhoAsAtribuicoes ||
  (v.objetoImpossivel || v.objetoIninteligivel || v.objetoCriminoso) ||
  v.ofendeConteudoEssencialDeDireitoFundamental ||
  (v.desvioDePoder && v.fimDeInteressePrivado) ||
  (v.coacaoFisica || v.coacaoMoral) ||
  v.carenciaAbsolutaDeFormaLegal ||
  (v.deliberacaoColegial && (v.tumultuosa || v.semQuorum || v.semMaioriaExigida)) ||
  v.ofendeCasoJulgado ||
  (v.certificativo && v.factosInveridicosOuInexistentes) ||
  v.obrigacaoPecuniariaNaoPrevistaNaLei ||
  (v.pretericaoTotalDoProcedimento && !v.estadoDeNecessidade)

/-! ## Artigo 167.º: conditions of revocation -/

structure EfeitosDoAto where
  /-- Attributes or recognises a legal position of advantage. -/
  atribuiOuReconheceVantagem : Bool
  /-- Eliminates or limits duties, onuses, charges or subjections. -/
  eliminaOuLimitaDeveres : Bool
  /-- It is precarious by law or by its nature. -/
  precario : Bool

/-- Source: DL 4/2015 [anexo] art. 167 n.º 3 (vigor 1900-01-01). Acts that constitute rights, for this section of the Code. -/
def EfeitosDoAto.constitutivoDeDireitos (e : EfeitosDoAto) : Bool :=
  (e.atribuiOuReconheceVantagem || e.eliminaOuLimitaDeveres) && !e.precario

inductive Superveniencia
  /-- New technical and scientific knowledge. -/
  | conhecimentosTecnicosECientificos
  /-- Objective change in the factual circumstances. -/
  | alteracaoDasCircunstancias
  deriving DecidableEq, Repr

/-- Ground of n.º 2 c). -/
structure FundamentoC where
  tipo : Superveniencia
  /-- Day on which the revoked act was practised. -/
  dataDoAto : Nat
  /-- Day on which the knowledge arose or the circumstances changed. -/
  surgiuEm : Date
  /-- Day on which the Administration learned of it. -/
  conhecidoEm : Date
  /-- In the light of it the act could not have been practised. -/
  impediriaOAto : Bool
  /-- The period was extended for reasons stated. -/
  prorrogado : Bool

/-- Start of the period of n.º 4, "a contar da data do conhecimento da superveniência ou da alteração das circunstâncias". -/
inductive Inicio167
  /-- "do conhecimento" governs both: knowledge of the new facts or knowledge of the change. -/
  | conhecimentoDeAmbas
  /-- For a change of circumstances the period runs from the change itself. -/
  | dataDaAlteracao
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 167 n.º 4 (vigor 1900-01-01). Event that starts the period, under each reading. -/
def FundamentoC.inicio (f : FundamentoC) : Inicio167 → Date
  | .conhecimentoDeAmbas => f.conhecidoEm
  | .dataDaAlteracao =>
    match f.tipo with
    | .conhecimentosTecnicosECientificos => f.conhecidoEm
    | .alteracaoDasCircunstancias => f.surgiuEm

/-- Source: DL 4/2015 [anexo] art. 167 n.º 4 (vigor 1900-01-01). Last day of the revocation under n.º 2 c): one year, extended by two more years for stated reasons. -/
def FundamentoC.fim (C : Cal) (r : Inicio167) (f : FundamentoC) : Nat :=
  fimMeses C (f.inicio r) (if f.prorrogado then 36 else 12)

/-- Source: DL 4/2015 [anexo] art. 167 n.º 2 c) and n.º 4 (vigor 1900-01-01). Ground c) on day `hoje`: it arose after the act, it is known, the act could not have been practised in the light of it, and the period has not ended. -/
def FundamentoC.procede (C : Cal) (r : Inicio167) (f : FundamentoC) (hoje : Nat) : Bool :=
  decide (f.dataDoAto < toDays f.surgiuEm) && decide (toDays f.conhecidoEm ≤ hoje) && f.impediriaOAto &&
  decide (hoje ≤ f.fim C r)

structure Revogacao where
  /-- n.º 1: irrevocable by a legal bond. -/
  irrevogavelPorVinculacaoLegal : Bool
  /-- n.º 1: the act creates legal obligations for the Administration. -/
  geraObrigacoesLegais : Bool
  /-- n.º 1: the act creates rights that the Administration cannot waive. -/
  geraDireitosIrrenunciaveis : Bool
  efeitos : EfeitosDoAto
  /-- n.º 2 a): the revocation is limited to the part unfavourable to the beneficiaries. -/
  soParteDesfavoravel : Bool
  /-- n.º 2 b) -/
  todosOsBeneficiariosConcordam : Bool
  /-- n.º 2 b) -/
  direitosIndisponiveis : Bool
  /-- n.º 2 c) -/
  fundamentoC : Option FundamentoC
  /-- n.º 2 d): the act contains a reservation of revocation, invoked as the ground. -/
  reservaDeRevogacao : Bool
  /-- n.º 2 d): the applicable rules allow this act to be made precarious. -/
  normasConsentemPrecarizacao : Bool
  /-- n.º 2 d): the specific circumstances foreseen in the clause have occurred. -/
  circunstanciasDaClausula : Bool

/-- Source: DL 4/2015 [anexo] art. 167 n.º 1 (vigor 1900-01-01). Acts that cannot be revoked at all. -/
def Revogacao.proibida (x : Revogacao) : Bool :=
  x.irrevogavelPorVinculacaoLegal || x.geraObrigacoesLegais || x.geraDireitosIrrenunciaveis

/-- Source: DL 4/2015 [anexo] art. 167 n.º 2 a) to d) (vigor 1900-01-01). Grounds on which an act that constitutes rights may be revoked. -/
def Revogacao.temFundamento (C : Cal) (r : Inicio167) (x : Revogacao) (hoje : Nat) : Bool :=
  x.soParteDesfavoravel ||
  (x.todosOsBeneficiariosConcordam && !x.direitosIndisponiveis) ||
  (match x.fundamentoC with
   | none => false
   | some f => f.procede C r hoje) ||
  (x.reservaDeRevogacao && x.normasConsentemPrecarizacao && x.circunstanciasDaClausula)

/-- Source: DL 4/2015 [anexo] art. 167 n.os 1 to 4 (vigor 1900-01-01). Whether the act may be revoked on day `hoje` as far as this article is concerned: never under n.º 1; otherwise freely if it does not constitute rights, and only on the grounds of n.º 2 if it does. -/
def Revogacao.admissivel (C : Cal) (r : Inicio167) (x : Revogacao) (hoje : Nat) : Bool :=
  !x.proibida && (!x.efeitos.constitutivoDeDireitos || x.temFundamento C r hoje)

/-- The two readings of n.º 4 differ when a change of circumstances is noticed late. If the Administration
learns of the change only after the period counted from the change has ended, then counting from the change
ground c) is never available, while counting from the knowledge it is available on the day
of the knowledge. -/
theorem leituras_prazo_revogacao (C : Cal) (f : FundamentoC)
    (h1 : f.dataDoAto < toDays f.surgiuEm) (h2 : f.impediriaOAto = true)
    (hv : Law.Processo.Administrativo.VDate f.conhecidoEm) (hp : f.prorrogado = false)
    (htarde : f.fim C .dataDaAlteracao < toDays f.conhecidoEm) :
    (∀ hoje, f.procede C .dataDaAlteracao hoje = false) ∧
    f.procede C .conhecimentoDeAmbas (toDays f.conhecidoEm) = true := by
  constructor
  · intro hoje
    by_cases h : toDays f.conhecidoEm ≤ hoje
    · have : ¬ hoje ≤ f.fim C .dataDaAlteracao := by omega
      simp [FundamentoC.procede, this]
    · simp [FundamentoC.procede, h]
  · have h12 : toDays f.conhecidoEm + 365 ≤ toDays (addMonths f.conhecidoEm 12) :=
      Law.Processo.Administrativo.addMonths12_ge365 f.conhecidoEm hv
    have hr := roll_ge C.opn (toDays (addMonths f.conhecidoEm 12))
    have : toDays f.conhecidoEm ≤ f.fim C .conhecimentoDeAmbas := by
      simp only [FundamentoC.fim, FundamentoC.inicio, fimMeses, hp, Bool.false_eq_true, ↓reduceIte]
      omega
    simp [FundamentoC.procede, h1, h2, this]

/-- What a beneficiary knew of the grounds for revocation. -/
structure ConhecimentoBeneficiario where
  /-- Day on which the beneficiary learned that the grounds existed (`none` = never). -/
  soubeEm : Option Nat
  /-- Day from which not knowing was the beneficiary's fault (`none` = never). -/
  deviaSaberDesde : Option Nat

/-- The event had not happened by the end of day `d`. -/
def naoAte (evento : Option Nat) (d : Nat) : Bool :=
  match evento with
  | none => true
  | some e => decide (d < e)

/-- Source: DL 4/2015 [anexo] art. 167 n.º 6 (vigor 1900-01-01). Good faith: on the date of the revoked act the beneficiary did not know, without fault, that grounds capable of determining the revocation existed. -/
def boaFe (dataDoAto : Nat) (b : ConhecimentoBeneficiario) : Bool :=
  naoAte b.soubeEm dataDoAto && naoAte b.deviaSaberDesde dataDoAto

inductive Indemnizacao
  | nenhuma
  /-- Under the general regime of compensation for sacrifice. -/
  | peloSacrificio
  /-- Economic value of the right eliminated or of the part restricted. -/
  | valorEconomico (v : Cents)
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 167 n.º 5 (vigor 1900-01-01). Compensation of a beneficiary: only for a revocation under n.º 2 c) and only in good faith; the economic value of the right (or part) lost when its essential content is eliminated or restricted, otherwise the general regime of compensation for sacrifice. -/
def indemnizacaoRevogacao (revogadoPelaAlineaC boaFe atingeConteudoEssencial : Bool) (valorPerdido : Cents) : Indemnizacao :=
  if revogadoPelaAlineaC && boaFe then
    if atingeConteudoEssencial then .valorEconomico valorPerdido else .peloSacrificio
  else .nenhuma

/-- **Finding.** The good-faith test of n.º 6 excludes nobody. N.º 5 applies only to ground c), which must arise
after the act; what does not yet exist cannot be known, nor can one be at fault for not knowing that it
exists (`hs`, `hd`). So on the date of the act every beneficiary passes the test, including one who learned of
the ground the next day, and the compensation never depends on it. -/
theorem boa_fe_sempre_satisfeita (C : Cal) (r : Inicio167) (f : FundamentoC) (hoje : Nat)
    (b : ConhecimentoBeneficiario) (hc : f.procede C r hoje = true)
    (hs : ∀ d, b.soubeEm = some d → toDays f.surgiuEm ≤ d)
    (hd : ∀ d, b.deviaSaberDesde = some d → toDays f.surgiuEm ≤ d) :
    boaFe f.dataDoAto b = true ∧
    ∀ essencial v, indemnizacaoRevogacao true (boaFe f.dataDoAto b) essencial v ≠ .nenhuma := by
  have hsup : f.dataDoAto < toDays f.surgiuEm := by
    simp [FundamentoC.procede] at hc; exact hc.1.1.1
  have hb : boaFe f.dataDoAto b = true := by
    obtain ⟨s, d⟩ := b
    simp only at hs hd
    cases s <;> cases d <;> simp_all [boaFe, naoAte] <;> omega
  refine ⟨hb, fun essencial v => ?_⟩
  rw [hb]; cases essencial <;> simp [indemnizacaoRevogacao]

/-! ## Artigo 172.º: consequences of administrative annulment -/

/-- What the Administration must do after annulling an act. -/
inductive Dever172
  /-- Restore the situation that would exist if the annulled act had not been practised. -/
  | reconstituirSituacao
  /-- Perform the duties left unperformed because of that act, by reference to the law and facts of the time when it should have acted. -/
  | cumprirDeveresOmitidos
  /-- Annul, reform or replace the consequent acts, with no time limit (but see n.º 3, `situacaoIntocavel`). -/
  | removerAtosConsequentes
  /-- Change factual situations incompatible with the restoration. -/
  | alterarSituacoesDeFacto
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 172 n.os 1 and 2 (vigor 1900-01-01). Duties after the annulment; the inputs say whether there are duties unperformed because of the annulled act, consequent acts, and factual situations, whose maintenance is incompatible with the restoration. The power to practise a new act is not affected. -/
def deveresAposAnulacao (haDeveresOmitidos haAtosConsequentes haSituacoesIncompativeis : Bool) : List Dever172 :=
  [.reconstituirSituacao] ++
  (if haDeveresOmitidos then [.cumprirDeveresOmitidos] else []) ++
  (if haAtosConsequentes then [.removerAtosConsequentes] else []) ++
  (if haSituacoesIncompativeis then [.alterarSituacoesDeFacto] else [])

/-- Source: DL 4/2015 [anexo] art. 172 n.º 2 (vigor 1900-01-01). A retroactive act may be due only if it does not impose duties, charges, onuses or subjections, apply sanctions, or restrict rights or protected interests. -/
def atoRetroativoAdmissivel (impoeDeveres aplicaSancoes restringeDireitos : Bool) : Bool :=
  !impoeDeveres && !aplicaSancoes && !restringeDireitos

structure BeneficiarioConsequente where
  boaFe : Bool
  /-- Day of the consequent act. -/
  atoConsequente : Date
  /-- The damage caused by the annulment is hard or impossible to repair. -/
  danosDeDificilOuImpossivelReparacao : Bool
  /-- Manifest disproportion between the beneficiary's interest in keeping the situation and the interest of those who want the annulment carried out. -/
  desproporcaoManifesta : Bool

/-- Source: DL 4/2015 [anexo] art. 172 n.º 3 (vigor 1900-01-01). Beneficiaries in good faith of consequent acts more than one year old on day `ref` are compensated for the damage of the annulment. -/
def BeneficiarioConsequente.indemnizavel (b : BeneficiarioConsequente) (ref : Nat) : Bool :=
  b.boaFe && haMaisDe 12 b.atoConsequente ref

/-- Source: DL 4/2015 [anexo] art. 172 n.º 3, final part (vigor 1900-01-01). Their position cannot be disturbed if, in addition, the damage is hard or impossible to repair and the disproportion is manifest. -/
def BeneficiarioConsequente.situacaoIntocavel (b : BeneficiarioConsequente) (ref : Nat) : Bool :=
  b.indemnizavel ref && b.danosDeDificilOuImpossivelReparacao && b.desproporcaoManifesta

/-- Where a worker who obtained the annulment is placed. -/
inductive Colocacao
  /-- Reintegration or placement in the post due; n.º 4 does not apply. -/
  | lugarDevido
  /-- Vacant post in the same or an equivalent category. -/
  | lugarVagoEmCategoriaIgualOuEquivalente
  /-- Post to be created in the staff of the entity where the worker will serve. -/
  | lugarACriar
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 172 n.º 4 (vigor 1900-01-01). When third parties have a legitimate interest in keeping an incompatible situation created in their favour by an administrative act more than one year old on day `ref`, the worker gets a vacant equivalent post or, if that is not immediately possible, a post to be created. `terceiro` = day of that act (`none` = no such third party). -/
def colocacaoTrabalhador (terceiro : Option Date) (ref : Nat) (vagaImediata : Bool) : Colocacao :=
  match terceiro with
  | none => .lugarDevido
  | some ato =>
    if haMaisDe 12 ato ref then
      if vagaImediata then .lugarVagoEmCategoriaIgualOuEquivalente else .lugarACriar
    else .lugarDevido

/-! ## Artigo 187.º: period in case of omission -/

/-- Source: DL 4/2015 [anexo] art. 187 (vigor 1900-01-01). A reclamação or appeal against the illegal omission of an act may be presented within one year, from the breach of the duty to decide (artigo 188.º n.º 3). -/
def impugnacaoDeOmissaoEmTempo (C : Cal) (incumprimento : Date) (dia : Nat) : Bool :=
  decide (toDays incumprimento ≤ dia) && decide (dia ≤ fimMeses C incumprimento 12)

/-! ## Artigo 189.º: effect of administrative challenges on the act -/

/-- What the organ finds on suspension. -/
structure JuizoSuspensao where
  /-- Immediate execution causes the addressee loss that is irreparable or hard to repair. -/
  prejuizoIrreparavelOuDificil : Bool
  /-- The suspension causes more serious harm to the public interest. -/
  prejuizoMaiorParaInteressePublico : Bool
  /-- The evidence shows a serious probability that the facts alleged are true. -/
  probabilidadeSeria : Bool

/-- Relation between n.º 4 and the conditions of n.º 2, for a suspension that was requested. -/
inductive Leitura189
  /-- N.º 4 is the standard of proof of the conditions of n.º 2, which remain necessary. -/
  | cumulativa
  /-- N.º 4 taken literally: "devendo ser decretada, em caso afirmativo". -/
  | probabilidadeBasta
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 189 n.º 2 (vigor 1900-01-01). Conditions on which the author of the act or the organ competent for the appeal suspends: loss irreparable or hard to repair, and no more serious harm to the public interest. -/
def JuizoSuspensao.condicoesN2 (j : JuizoSuspensao) : Bool :=
  j.prejuizoIrreparavelOuDificil && !j.prejuizoMaiorParaInteressePublico

/-- Source: DL 4/2015 [anexo] art. 189 n.os 2 and 4 (vigor 1900-01-01). Whether the suspension is ordered, of the organ's own motion or at the request of the interested party. -/
def decretaSuspensao (l : Leitura189) (aPedido : Bool) (j : JuizoSuspensao) : Bool :=
  if aPedido then
    match l with
    | .cumulativa => j.condicoesN2 && j.probabilidadeSeria
    | .probabilidadeBasta => j.probabilidadeSeria
  else j.condicoesN2

/-- Source: DL 4/2015 [anexo] art. 189 n.os 1 and 2 (vigor 1900-01-01). Whether the effects of the act are suspended: always by a necessary challenge; by an optional one only if a law so provides or the suspension is ordered (`decretada`). -/
def atoSuspenso (impugnacaoNecessaria leiDaEfeitoSuspensivo decretada : Bool) : Bool :=
  impugnacaoNecessaria || leiDaEfeitoSuspensivo || decretada

/-- Source: DL 4/2015 [anexo] art. 189 n.º 3 (vigor 1900-01-01). Last day to decide a request for suspension: five days. The request itself may be made at any moment, so it has no last day. -/
def fimDecisaoSuspensao (C : Cal) (pedido : Nat) : Nat := cpaEnd C false pedido 5

/-- The readings of n.º 4 give different results exactly when the facts alleged are probably true but a
condition of n.º 2 fails: the loss is not serious, or the public interest would suffer more. Then the literal
reading orders the suspension and the cumulative one refuses it. -/
theorem leituras_suspensao (j : JuizoSuspensao) :
    decretaSuspensao .probabilidadeBasta true j ≠ decretaSuspensao .cumulativa true j ↔
      j.probabilidadeSeria = true ∧
      (j.prejuizoIrreparavelOuDificil = false ∨ j.prejuizoMaiorParaInteressePublico = true) := by
  obtain ⟨a, b, c⟩ := j
  revert a b c; decide

/-! ## Artigo 194.º: lodging the hierarchical appeal -/

inductive DestinatarioRecurso
  | maisElevadoSuperiorHierarquico
  /-- The organ to which the competence to decide is delegated or subdelegated. -/
  | delegadoOuSubdelegado
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 194 n.º 1 (vigor 1900-01-01). The appeal is addressed to the highest hierarchical superior of the author of the act or omission, unless the competence to decide is delegated or subdelegated. -/
def destinatarioRecurso (competenciaDelegadaOuSubdelegada : Bool) : DestinatarioRecurso :=
  if competenciaDelegadaOuSubdelegada then .delegadoOuSubdelegado else .maisElevadoSuperiorHierarquico

/-- Where the appeal is lodged. -/
inductive LocalApresentacao | autorDoAtoOuOmissao | autoridadeAQuemEDirigido
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 194 n.º 2 (vigor 1900-01-01). The appeal may be lodged with either; if with the authority addressed, that authority must send it to the author of the act within three days (last day returned; `none` = nothing to send). -/
def fimRemessaAoAutor (C : Cal) (l : LocalApresentacao) (apresentacao : Nat) : Option Nat :=
  match l with
  | .autorDoAtoOuOmissao => none
  | .autoridadeAQuemEDirigido => some (cpaEnd C false apresentacao 3)

/-! ## Artigo 198.º: period for deciding the hierarchical appeal -/

/-- Source: DL 4/2015 [anexo] art. 198 n.os 1 and 2 (vigor 2020-11-17). Days to decide when no law fixes another period: 30; with a new instruction or additional steps, raised to `elevadoA`, at most 60. -/
def diasDecisaoRecurso (novaInstrucaoOuDiligencias : Bool) (elevadoA : Nat) : Nat :=
  if novaInstrucaoOuDiligencias then max 30 (min 60 elevadoA) else 30

/-- Source: DL 4/2015 [anexo] art. 198 n.os 1 and 2 (vigor 2020-11-17). Last day to decide, counted from the day on which the file was sent to the competent organ (`none` = not sent, so the period has not started). -/
def fimDecisaoRecurso (C : Cal) (lei : Option (Nat → Nat)) (remessa : Option Nat)
    (novaInstrucaoOuDiligencias : Bool) (elevadoA : Nat) : Option Nat :=
  remessa.map fun r => fimSupletivo C lei r (diasDecisaoRecurso novaInstrucaoOuDiligencias elevadoA)

/-- Source: DL 4/2015 [anexo] art. 198 n.º 3 (vigor 2020-11-17). In a necessary appeal the superior must examine every question raised, except those prejudiced by the answer given to others. -/
def deveApreciarQuestao (recursoNecessario suscitadaPeloRecorrente prejudicada : Bool) : Bool :=
  recursoNecessario && suscitadaPeloRecorrente && !prejudicada

structure DecisaoRecurso where
  dia : Nat
  indefere : Bool

inductive MeioContencioso
  /-- Challenge in court the act of the subordinate organ. -/
  | impugnarAtoDoSubalterno
  /-- Enforce the subordinate organ's duty to decide. -/
  | exigirCumprimentoDoDeverDeDecisao
  deriving DecidableEq, Repr

/-- Source: DL 4/2015 [anexo] art. 198 n.º 4 (vigor 2020-11-17). The period (`fim`, if it has started) has passed without a decision taken in it. -/
def decursoSemDecisao (fim : Option Nat) (d : Option DecisaoRecurso) (hoje : Nat) : Bool :=
  match fim with
  | none => false
  | some e => decide (e < hoje) && (match d with
      | none => true
      | some x => decide (e < x.dia))

/-- Source: DL 4/2015 [anexo] art. 198 n.º 4 (vigor 2020-11-17). What n.º 4 opens on day `hoje`: after the rejection of a necessary appeal, or the passing of the period without a decision, the challenge of the subordinate's act or, if the appeal was against an omission, the enforcement of the duty to decide. (For optional appeals the courts are open anyway, artigos 185.º n.º 1 and 190.º n.º 4.) -/
def meioAberto (recursoNecessario contraOmissao : Bool) (fim : Option Nat) (d : Option DecisaoRecurso)
    (hoje : Nat) : Option MeioContencioso :=
  let indeferido := match d with
    | none => false
    | some x => recursoNecessario && x.indefere && decide (x.dia ≤ hoje)
  if indeferido || decursoSemDecisao fim d hoje then
    some (if contraOmissao then .exigirCumprimentoDoDeverDeDecisao else .impugnarAtoDoSubalterno)
  else none

/-- **Finding.** While the author of the act does not send the file, the period of n.º 1 does not start, and a
necessary appeal that is not decided never opens the courts under n.º 4, however many days pass, even if another
law fixes the length of the period. With the file sent on any day `r`, they open the day after the period ends.
The sending is a duty of the author of the contested act (artigo 195.º n.º 2, 15 or 30 days), and the
Code attaches no consequence to its breach (the appellant is told of the remessa, 195 n.º 2, so can see it was
not made). Depends on "data da remessa" being the actual sending and on no analogy with CPTA artigo 67.º n.º 3. -/
theorem sem_remessa_nao_ha_decurso (C : Cal) (lei : Option (Nat → Nat)) (instr omissao : Bool) (n : Nat) :
    (∀ hoje, meioAberto true omissao (fimDecisaoRecurso C lei none instr n) none hoje = none) ∧
    (∀ r, ∃ e, fimDecisaoRecurso C lei (some r) instr n = some e ∧
      meioAberto true omissao (some e) none (e + 1) ≠ none) := by
  refine ⟨fun hoje => rfl, fun r => ⟨_, rfl, ?_⟩⟩
  simp [meioAberto, decursoSemDecisao]

/-- Longest lawful course of an appeal lodged on day `s` with the superior: 3 days to reach the author
(194 n.º 2), 30 to be answered and sent up when there are counter-interested parties (195 n.º 2), 60 to be
decided with a new instruction (198 n.º 2). Each step done on its last day, the decision comes on the 93rd working
day, at least 129 calendar days after the appeal. (Assumes no tolerância de ponto.) -/
theorem recurso_dirigido_ao_superior (C : Cal) (hT : ∀ z, C.tol z = false) (hA : Adequate C.biz) (s : Nat) :
    ∃ a e, fimRemessaAoAutor C .autoridadeAQuemEDirigido s = some a ∧
      fimDecisaoRecurso C none (some (cpaEnd C false a (Law.Processo.Administrativo.prazoRemessa true))) true 60 =
        some e ∧
      e = addC C.biz s 93 ∧ s + 129 ≤ e := by
  refine ⟨_, _, rfl, rfl, ?_⟩
  have h : fimSupletivo C none (cpaEnd C false (cpaEnd C false s 3)
      (Law.Processo.Administrativo.prazoRemessa true)) (diasDecisaoRecurso true 60) = addC C.biz s 93 := by
    show cpaEnd C false (cpaEnd C false (cpaEnd C false s (2 + 1)) (29 + 1)) (59 + 1) = _
    rw [cpa_transfer_idle C hT hA, cpa_transfer_idle C hT hA, cpa_transfer_idle C hT hA, ← addC_add, ← addC_add]
  refine ⟨h, ?_⟩
  have h2 := cpa_weekend_floor C s 93 (by omega)
  rw [show (93 : Nat) = 92 + 1 from rfl, cpa_transfer_idle C hT hA] at h2
  show _ ≤ fimSupletivo C none _ _
  rw [h]
  exact Nat.le_trans (by omega) h2

end Law.Acts.DL_4_2015.P002
