import Law.Common

/-!
# DL 403/1986 (Código do Registo Comercial, anexo) — batch 002

## Formalized
Arts. 102 (decision of the hierarchical appeal), 104 (judicial challenge after a dismissed hierarchical appeal), 107
(communications by the court registry), 110 (challenge of refusal to issue certificates), 111 (effects of the challenge
on the registry), 112-A (legalization of merchants' books), 112-B (appointment of auditors and statutory auditors).

## Modelling choices
* Periods in days are calendar days added to a start `Date` (`Law.Date.addDays`); the articles do not say "dias úteis".
  The result is the date on which the period runs out. Hours are plain `Nat` counts of elapsed hours.
* Art. 102 n.º 1 does not say from when the 90 days run; the start is a parameter (`inicio`).
* Art. 110 n.º 2 and 3: the reduced periods (5, 2 and 30 days) replace those of arts. 101-B n.º 1 (10 days), 101-B n.º 3
  (5 days) and 102 n.º 1 (90 days). The ordinary periods of 101-B are quoted in the article of 110 only as the values
  being replaced (`ordinario101B1`, `ordinario101B3`), taken from the text of art. 101-B in the DB.
* Art. 111 n.º 3: the suspension of the caducity of the provisional registration runs from the filing of the action or
  appeal until the annotation of the facts of n.º 2. The day of the annotation is read as the first day on which the
  period runs again.
* Art. 112-B n.º 4: "nos mesmos termos e dentro de igual prazo" does not say whether the "igual prazo" is the 2 days of
  n.º 2 (request for names) or the 3 days of n.º 3 (check). `leituraTresDias` chooses; the default reading is n.º 2.
* Art. 112-B n.º 2: the entity asked is the Ordem dos Revisores Oficiais de Contas, or, if it is not the legally
  competent body, the body representing the experts if there is one, and otherwise the chamber of commerce named by the
  applicant.

## Findings
None.

## Left out
Art. 102 n.º 2 (revoked), art. 112-B n.º 6 (revoked). Art. 110 n.º 5 and 6 (subsidiary application of the CPA and
the court with jurisdiction) are reference-like and the court is only recorded as a type. Art. 102 n.º 1 "pode
determinar que seja previamente ouvido o conselho técnico" is a power, recorded as a flag.
-/

namespace Law.Acts.DL_403_1986.P002

open Law Law.Date

/-! ## Art. 102 -/

/-- Who decides the hierarchical appeal. -/
inductive Decisor | presidenteIRN
  deriving DecidableEq

/-- Source: DL 403/1986 [anexo] art. 102 n.º 1 (vigor 2008-07-21). The hierarchical appeal is decided by the president
of the IRN within 90 days; returns the last day, from the start of the count `inicio`. -/
def fimPrazoDecisao102 (inicio : Date) : Date := addDays inicio 90

/-- Source: DL 403/1986 [anexo] art. 102 n.º 1 (vigor 2008-07-21). The decision is by the president of the IRN, who may
have the conselho técnico heard first; the decider does not depend on that choice. -/
def decisor102 (_ouveConselhoTecnico : Bool) : Decisor := Decisor.presidenteIRN

/-- Source: DL 403/1986 [anexo] art. 102 n.º 1 (vigor 2008-07-21). The decision is in time when taken on or before the
last day of the 90 days. -/
def decisaoEmPrazo102 (inicio decisao : Date) : Bool := decQ (decisao ≤ fimPrazoDecisao102 inicio)
where decQ (p : Prop) [Decidable p] : Bool := decide p

/-- Who must be told of the decision of the hierarchical appeal. -/
inductive Destinatario102 | recorrente | conservadorQueSustentou
  deriving DecidableEq

/-- Source: DL 403/1986 [anexo] art. 102 n.º 3 (vigor 2008-07-21). The decision is notified to the appellant and
communicated to the registrar who upheld the refused decision. -/
def destinatarios102 : List Destinatario102 := [.recorrente, .conservadorQueSustentou]

/-- Source: DL 403/1986 [anexo] art. 102 n.º 4 (vigor 2008-07-21). If the appeal is granted, the decision must be complied
with on the very day: the deadline for compliance is the day of the decision. -/
def fimCumprimento102 (decisao : Date) : Date := decisao

/-- Source: DL 403/1986 [anexo] art. 102 n.º 4 (vigor 2008-07-21). Compliance is in time only if the appeal was granted
and it happens on the day of the decision; if not granted, there is nothing to comply with, so no breach. -/
def cumprimentoEmPrazo102 (deferido : Bool) (decisao cumprimento : Date) : Bool :=
  !deferido || decide (cumprimento = fimCumprimento102 decisao)

/-! ## Art. 104 -/

/-- Source: DL 403/1986 [anexo] art. 104 n.º 1 (vigor 2007-01-01). Judicial challenge of the qualification decision is
open to the interested party only after the hierarchical appeal was dismissed. -/
def podeImpugnarJudicialmente104 (recursoImprocedente : Bool) : Bool := recursoImprocedente

/-- Source: DL 403/1986 [anexo] art. 104 n.º 2 (vigor 2007-01-01). The challenge is filed at the competent registry
within 20 days from the notification of the decision dismissing the hierarchical appeal. -/
def fimPrazoImpugnacao104 (notificacao : Date) : Date := addDays notificacao 20

/-- Source: DL 403/1986 [anexo] art. 104 n.º 2 (vigor 2007-01-01). The application is in time when filed, at the
competent registry, on or before the last day, and the hierarchical appeal was dismissed. -/
def impugnacaoTempestiva104 (recursoImprocedente : Bool) (notificacao entrega : Date)
    (naConservatoriaCompetente : Bool) : Bool :=
  podeImpugnarJudicialmente104 recursoImprocedente && naConservatoriaCompetente
    && decide (entrega ≤ fimPrazoImpugnacao104 notificacao)

/-- Source: DL 403/1986 [anexo] art. 104 n.º 3 (vigor 2007-01-01). The file, with that of the hierarchical appeal, goes to
the court within 5 days (counted from the filing of the application, the only act the text mentions). -/
def fimRemessaTribunal104 (entrega : Date) : Date := addDays entrega 5

/-! ## Art. 107 -/

/-- Events that the court registry communicates to the registry service. -/
inductive Evento107
  | decisaoTransitada
  | desistenciaOuDesercao
  | paradoMaisDe30DiasPorInercia
  deriving DecidableEq

/-- Source: DL 403/1986 [anexo] art. 107 n.º 1 and 2 (vigor 2008-07-21). Which communications the registry of the court
must make to the registry service (n.º 1: the decision, once final; n.º 2 a): withdrawal or lapse of the instance; n.º 2
b): the process stopped more than 30 days by the plaintiff's inertia, i.e. `diasParado > 30`). -/
def comunicacoes107 (transitou desistiuOuDeserta : Bool) (diasParadoPorInercia : Nat) : List Evento107 :=
  (if transitou then [Evento107.decisaoTransitada] else [])
  ++ (if desistiuOuDeserta then [Evento107.desistenciaOuDesercao] else [])
  ++ (if 30 < diasParadoPorInercia then [Evento107.paradoMaisDe30DiasPorInercia] else [])

/-! ## Art. 110 -/

/-- Source: DL 403/1986 [anexo] art. 110 n.º 3 (vigor 2015-11-01). Ordinary period of art. 101-B n.º 1 (days to uphold
or repair the decision), the value that art. 110 n.º 3 reduces. -/
def ordinario101B1 : Nat := 10

/-- Source: DL 403/1986 [anexo] art. 110 n.º 3 (vigor 2015-11-01). Ordinary period of art. 101-B n.º 3 (days to send the
file to the competent entity), the value that art. 110 n.º 3 reduces. -/
def ordinario101B3 : Nat := 5

/-- Source: DL 403/1986 [anexo] art. 110 n.º 3 (vigor 2015-11-01). Periods of the hierarchical appeal against refusal of
a certificate: art. 101-B n.º 1 is 5 days, art. 101-B n.º 3 is 2 days, art. 102 n.º 1 is 30 days. -/
structure Prazos110 where
  sustentarOuReparar : Nat
  remeterProcesso : Nat
  decidir : Nat
  deriving DecidableEq

/-- Source: DL 403/1986 [anexo] art. 110 n.º 3 (vigor 2015-11-01). Periods in force: ordinary for a hierarchical appeal
of a registration refusal, reduced to 5, 2 and 30 days for refusal to issue a certificate. -/
def prazos110 (recusaCertidao : Bool) : Prazos110 :=
  if recusaCertidao then ⟨5, 2, 30⟩ else ⟨ordinario101B1, ordinario101B3, 90⟩

/-- Source: DL 403/1986 [anexo] art. 110 n.º 3 (vigor 2015-11-01). Last day to decide the hierarchical appeal against a
refusal of a certificate (30 days instead of the 90 of art. 102 n.º 1). -/
def fimPrazoDecisao110 (inicio : Date) : Date := addDays inicio (prazos110 true).decidir

/-- Ways to challenge the refusal to issue a certificate (n.º 1 and 6). -/
inductive Via110 | recursoHierarquico | impugnacaoJudicial
  deriving DecidableEq

/-- Source: DL 403/1986 [anexo] art. 110 n.º 1 (vigor 2015-11-01). The interested party may use either way against a
refusal to issue a certificate; both are open. -/
def viasDisponiveis110 : List Via110 := [.recursoHierarquico, .impugnacaoJudicial]

/-- Source: DL 403/1986 [anexo] art. 110 n.º 4 (vigor 2015-11-01). The period to lodge the hierarchical appeal counts
from the communication of the order of refusal; the period itself is that of art. 101 n.º 2 (not repeated in this
article), so only the start is encoded: a date is in the counting window if it is not before the communication. -/
def inicioContagemRecurso110 (comunicacaoDespacho : Date) : Date := comunicacaoDespacho

/-- Source: DL 403/1986 [anexo] art. 110 n.º 6 (vigor 2015-11-01). The judicial challenge goes to the administrative
court with jurisdiction over the area of the registry; the registry area is a parameter and the forum is
administrative, not civil. -/
inductive Foro110 | tribunalAdministrativoDaAreaDaConservatoria
  deriving DecidableEq

/-- Source: DL 403/1986 [anexo] art. 110 n.º 6 (vigor 2015-11-01). Forum of the judicial challenge. -/
def foroImpugnacao110 : Foro110 := .tribunalAdministrativoDaAreaDaConservatoria

/-! ## Art. 111 -/

/-- Source: DL 403/1986 [anexo] art. 111 n.º 1 (vigor 2008-07-21). The filing of a hierarchical appeal or a judicial
challenge must be annotated at once, following the annotation of the refusal or the provisional registration. -/
inductive Anotacao111
  | interposicao
  | improcedencia
  | desistencia
  | desercaoDaInstancia
  | paragemMaisDe30Dias
  deriving DecidableEq

/-- Source: DL 403/1986 [anexo] art. 111 n.º 2 (vigor 2008-07-21). The facts whose annotation ends the suspension of
n.º 3: dismissal or withdrawal of the appeal/challenge, lapse of the instance, and the process stopped for more than 30
days through the plaintiff's inertia. The filing itself (n.º 1) is annotated but does not end it. -/
def poeFimASuspensao111 : Anotacao111 → Bool
  | .interposicao => false
  | _ => true

/-- Source: DL 403/1986 [anexo] art. 111 n.º 3 (vigor 2008-07-21). The caducity period of the provisional registration is
suspended from the filing of the action or appeal (`interposicao`) until the annotation (`anotacao`, if any) of one of
the facts of n.º 2; on the day of the annotation the period runs again. -/
def caducidadeSuspensa111 (interposicao : Date) (anotacao : Option Date) (hoje : Date) : Bool :=
  decide (interposicao ≤ hoje) && (match anotacao with
    | none => true
    | some a => decide (hoje < a))

/-- Source: DL 403/1986 [anexo] art. 111 n.º 3 (vigor 2008-07-21). Days of the caducity period of the provisional
registration that elapse on day `hoje`, i.e. the day counts toward the caducity only when it is not suspended. -/
def diaConta111 (interposicao : Date) (anotacao : Option Date) (hoje : Date) : Bool :=
  !caducidadeSuspensa111 interposicao anotacao hoje

/-- What must be done after the final decision (n.º 4). -/
inductive Efeito111
  | efetuarRegistoRecusado
  | converterRegistoProvisorio
  | nada
  deriving DecidableEq

/-- Source: DL 403/1986 [anexo] art. 111 n.º 4 (vigor 2008-07-21). After a final decision that finds the refusal
unfounded, the refused registration is made on the basis of the corresponding presentation, or the provisional
registration is converted by the registry itself (`houveRegistoProvisorio`). -/
def efeitoDecisaoFinal111 (recusaInsubsistente houveRegistoProvisorio : Bool) : Efeito111 :=
  if !recusaInsubsistente then .nada
  else if houveRegistoProvisorio then .converterRegistoProvisorio else .efetuarRegistoRecusado

/-! ## Art. 112-A -/

/-- Source: DL 403/1986 [anexo] art. 112-A n.º 1 and 2 (vigor 1997-01-05). The commercial registry competent to legalize
the books is the one that holds the file (pasta) of the entity to which the books relate. `pastaDe` says which registry
holds the file of the entity. -/
def competente112A (pastaDe : Nat → Bool) (conservatoria : Nat) : Bool := pastaDe conservatoria

/-- Source: DL 403/1986 [anexo] art. 112-A n.º 3 (vigor 1997-01-05). The legalization is done within 48 hours. -/
def legalizacaoEmPrazo112A (horasDecorridas : Nat) : Bool := decide (horasDecorridas ≤ 48)

/-- Acts that make up a legalization. -/
structure Legalizacao112A where
  indicouNumeroMatricula : Bool
  assinouTermoAbertura : Bool
  assinouTermoEncerramento : Bool
  rubricouFolhas : Bool
  deriving DecidableEq

/-- Source: DL 403/1986 [anexo] art. 112-A n.º 3 (vigor 1997-01-05). The legalization consists of the indication of the
registration number, the signing of the opening and closing terms, and the initialling of the sheets; all four are
needed. -/
def completa112A (l : Legalizacao112A) : Bool :=
  l.indicouNumeroMatricula && l.assinouTermoAbertura && l.assinouTermoEncerramento && l.rubricouFolhas

/-- Source: DL 403/1986 [anexo] art. 112-A n.º 4 (vigor 1997-01-05). The initialling of the sheets may be done by stamp
(chancela), so the sheets count as initialled if initialled by hand or by stamp. -/
def folhasRubricadas112A (àMao porChancela : Bool) : Bool := àMao || porChancela

/-- Source: DL 403/1986 [anexo] art. 112-A n.º 5 (vigor 1997-01-05). The signatures and initials may be made by the
officials competent to sign certificates (`competenteParaCertidoes`), not only the registrar. -/
def podeAssinarELegalizar112A (competenteParaCertidoes : Bool) : Bool := competenteParaCertidoes

/-! ## Art. 112-B -/

/-- Source: DL 403/1986 [anexo] art. 112-B n.º 7 (vigor 2007-01-18). The procedure of n.º 1 to 5 does not apply to the
designation of independent experts in the formation or transformation of European public limited companies (SE),
which follows national legislation; `peritosIndependentesSE` flags that case. -/
def aplicavel112B (peritosIndependentesSE : Bool) : Bool := !peritosIndependentesSE

/-- Source: DL 403/1986 [anexo] art. 112-B n.º 1 (vigor 2007-01-18). The interested entity must request that the registry
appoint the experts when the law requires an expert/auditor/statutory auditor, the company cannot appoint, and an
extrajudicial process is allowed. -/
def requerimentoCabe112B (leiExigeNomeacao sociedadeNaoPodeNomear admiteExtrajudicial : Bool) : Bool :=
  leiExigeNomeacao && sociedadeNaoPodeNomear && admiteExtrajudicial

/-- Entities that can be asked for names of experts (n.º 2). -/
inductive Entidade112B | ordemROC | organismoRepresentativo | camaraComercioIndicada
  deriving DecidableEq

/-- Source: DL 403/1986 [anexo] art. 112-B n.º 2 (vigor 2007-01-18). The entity asked is the Ordem dos ROC or, if it is
not the legally competent body, the body representing the experts if there is one, and otherwise the chamber of commerce
named by the applicant. -/
def entidadeConsultada112B (ordemELegalmenteCompetente haOrganismoRepresentativo : Bool) : Entidade112B :=
  if ordemELegalmenteCompetente then .ordemROC
  else if haOrganismoRepresentativo then .organismoRepresentativo
  else .camaraComercioIndicada

/-- Source: DL 403/1986 [anexo] art. 112-B n.º 2 (vigor 2007-01-18). Once the request is filed, the registry writes to
the entity within two days: last day. -/
def fimPrazoOficiar112B (requerimento : Date) : Date := addDays requerimento 2

/-- Source: DL 403/1986 [anexo] art. 112-B n.º 3 (vigor 2007-01-18). After receiving the reply, the registrar checks the
legal incompatibility of the expert named within three days: last day. -/
def fimPrazoVerificar112B (rececao : Date) : Date := addDays rececao 3

/-- Source: DL 403/1986 [anexo] art. 112-B n.º 4 (vigor 2007-01-18). Days within which another expert is requested after
an incompatibility, "dentro de igual prazo": the 2 days of n.º 2 by default, or the 3 days of n.º 3 if
`leituraTresDias`. -/
def prazoNovaSolicitacao112B (leituraTresDias : Bool) : Nat := if leituraTresDias then 3 else 2

/-- Next step after the check (n.º 3 to 5). -/
inductive Passo112B | pedirOutroPerito | nomearImediatamente
  deriving DecidableEq

/-- Source: DL 403/1986 [anexo] art. 112-B n.º 4 and 5 (vigor 2007-01-18). With a direct or indirect incompatibility the
registry asks for another expert; without one, the registrar appoints at once, by order on the application itself. -/
def passo112B (incompatibilidadeDiretaOuIndireta : Bool) : Passo112B :=
  if incompatibilidadeDiretaOuIndireta then .pedirOutroPerito else .nomearImediatamente

/-- Source: DL 403/1986 [anexo] art. 112-B n.º 5 (vigor 2007-01-18). The appointment is communicated to the interested
entity within 24 hours. -/
def comunicacaoEmPrazo112B (horasAposNomeacao : Nat) : Bool := decide (horasAposNomeacao ≤ 24)

/-! ## Results -/

/-- Art. 110 n.º 3 shortens every one of the three periods. -/
theorem prazos110_mais_curtos :
    (prazos110 true).sustentarOuReparar < (prazos110 false).sustentarOuReparar
    ∧ (prazos110 true).remeterProcesso < (prazos110 false).remeterProcesso
    ∧ (prazos110 true).decidir < (prazos110 false).decidir := by decide

set_option maxRecDepth 10000 in
/-- The reduced decision period of art. 110 n.º 3 ends sooner than the 90 days of art. 102 n.º 1 (example from
2024-01-01). -/
theorem decisao110_antes_de_102_exemplo :
    fimPrazoDecisao110 ⟨2024, 1, 1⟩ = ⟨2024, 1, 31⟩ ∧ fimPrazoDecisao102 ⟨2024, 1, 1⟩ = ⟨2024, 3, 31⟩ := by decide +kernel

/-- A decision is in time iff it is not after the end date of the 90 days. -/
theorem decisao_em_prazo_iff (i d : Date) :
    decisaoEmPrazo102 i d = true ↔ d ≤ fimPrazoDecisao102 i := by
  simp [decisaoEmPrazo102, decisaoEmPrazo102.decQ]

/-- If the appeal is not granted, art. 102 n.º 4 can never be breached. -/
theorem sem_deferimento_sem_incumprimento (d c : Date) : cumprimentoEmPrazo102 false d c = true := by
  simp [cumprimentoEmPrazo102]

/-- Compliance a day late after a granted appeal is a breach of art. 102 n.º 4. -/
theorem cumprimento_dia_seguinte_falha : cumprimentoEmPrazo102 true ⟨2024, 3, 1⟩ ⟨2024, 3, 2⟩ = false := by decide

/-- A challenge cannot be timely if the hierarchical appeal was not dismissed. -/
theorem sem_improcedencia_nao_ha_impugnacao (n e : Date) (c : Bool) :
    impugnacaoTempestiva104 false n e c = false := by
  simp [impugnacaoTempestiva104, podeImpugnarJudicialmente104]

/-- The 20 days of art. 104 n.º 2 cross a leap day: notified 2024-02-15, last day is 2024-03-06. -/
theorem impugnacao104_bissexto : fimPrazoImpugnacao104 ⟨2024, 2, 15⟩ = ⟨2024, 3, 6⟩ := by decide

/-- Art. 107 n.º 2 b): 30 days of standstill are not enough, 31 are. -/
theorem parado_30_nao_comunica :
    comunicacoes107 false false 30 = [] ∧ comunicacoes107 false false 31 = [.paradoMaisDe30DiasPorInercia] := by decide

/-- Art. 111 n.º 3: the filing of the appeal does not end the suspension, whereas every other annotation does. -/
theorem interposicao_nao_termina : poeFimASuspensao111 .interposicao = false
    ∧ (∀ a, a ≠ Anotacao111.interposicao → poeFimASuspensao111 a = true) := by
  refine ⟨rfl, ?_⟩
  intro a h
  cases a <;> simp_all [poeFimASuspensao111]

/-- Without an annotation, the caducity is suspended on every day from the filing onwards, never before. -/
theorem suspensa_sem_anotacao (i h : Date) :
    caducidadeSuspensa111 i none h = true ↔ i ≤ h := by
  simp [caducidadeSuspensa111]

/-- Art. 111 n.º 3: on the day of the annotation the period runs again. -/
theorem corre_no_dia_da_anotacao (i a : Date) : diaConta111 i (some a) a = true := by
  simp only [diaConta111, caducidadeSuspensa111]
  have : ¬ a < a := fun h => absurd h (Nat.lt_irrefl _)
  simp [this]

/-- Art. 112-B n.º 4: the two readings of "igual prazo" differ by one day. -/
theorem leituras_112B_divergem : prazoNovaSolicitacao112B true ≠ prazoNovaSolicitacao112B false := by decide

/-- Art. 112-B: the procedure never leaves the registry without a next step; exactly one of the two applies. -/
theorem passo112B_exclusivo (b : Bool) :
    (passo112B b = .pedirOutroPerito) ≠ (passo112B b = .nomearImediatamente) := by
  cases b <;> decide

end Law.Acts.DL_403_1986.P002
