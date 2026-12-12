import Law.Common
import Law.Prazos.Counting
import Law.Processo.Administrativo

/-!
# Lei n.º 15/2002 and the Código de Processo nos Tribunais Administrativos (CPTA) in its annex — batch 001

Unqualified articles below are those of the CPTA (ctx `anexo`).

## Formalized
* decreto art. 2 (answer to the European Commission);
* anexo arts. 4 (joinder of claims), 12 (joinder of parties), 14 (petition to the wrong court), 15 (preliminary
  questions), 16 (territorial jurisdiction), 29 (procedural periods), 45 (change of object: compensation), 48
  (priority cases), 60 (defective notification), 63 (widening of the case), 69 (periods of the action for a due act),
  70 (change of the case), 74 (illegality of norms), 77-B (contracts), 78-A and 81 (interested third parties,
  service), 82 (defence), 85 (Ministério Público), 85-A (réplica, tréplica), 86 (supervening facts), 87
  (pre-saneador order), 87-A (preliminary hearing).

## Modelling choices
* Days are day numbers (`Date.toDays`). `C` is any court calendar (`Law.Prazos.Cal`).
* Procedural periods in days are counted by CPC 138 (`Law.Prazos.cpcEnd`), which applies through CPTA 35 n.º 1:
  starting day excluded, judicial holidays suspend, an end on a closed day moves to the next open day. `urg` says that
  the process is urgent, so the period also runs in judicial holidays (CPTA 36 n.º 2). Periods for a new petition
  follow the same rule (CPC 138 n.º 4).
* Procedural periods in months (arts. 15 and 45): the days between the starting date and the corresponding date
  (CC 279 c)) are counted in the same way (`termoMeses`); the text does not say how a month is suspended.
* Periods to bring an action (arts. 69 n.º 1, 74, 77-B n.ºs 2 and 3) are counted by CC 279, with the transfer of 279 e)
  for acts done in court. Those that are the periods of art. 58 use `Law.Processo.Administrativo.impugEnd` and the
  transfer of art. 58 n.º 2.
* Late practice against a multa (CPC 139 n.º 5) and justo impedimento are not applied. The dilação of a citação is a
  parameter `dil`.
* Where the text gives a period but not its starting event, the starting day is a parameter and the docstring says so.

## Readings
* decreto art. 2: the 20 days are counted by the general rule of CC 279 and 296 (continuous days).
* Art. 4 n.º 2: the listed combinations are examples ("designadamente"), each permitted in itself.
* Art. 29 n.º 8: "ainda que o ato tenha sido entretanto praticado" is read of acts done after the three months; an act
  done earlier is not a case of three months of delay.
* Art. 45 n.º 1 d): "prorrogado até 60 dias" is 60 days in total.
* Art. 48 n.º 8: with a joint selection, the panel is either three judges, or the judge of the case and three others
  (four); both are given. The text also draws them from "diferentes tribunais", although n.º 4 allows a joint
  selection inside one court.
* Art. 60 n.º 3: the 30 days are counted from the defective notification or publication. Either CC 279 or the working
  days of CPA 87 can be argued; `art60_cc_antes_de_cpa` shows that the first never ends later.
* Art. 82 n.º 3: the 15 days are an additional possibility ("podendo"), they do not cut the ordinary period.
* Art. 85-A n.º 3 gives no period for the réplica of n.º 2 (negative declaration); the general 10 days of art. 29 n.º 1
  are used. A réplica that answers both exceptions and a counterclaim is judged part by part.

## Findings
* Art. 85-A n.º 1 admits a réplica to the peremptory exceptions raised by the Ministério Público, but n.º 3 starts every
  réplica to exceptions at the notification of the contestação. The Ministério Público may act until 30 days after the
  event of art. 85 n.º 4 (notice of the administrative file or, failing that, the last contestação). If the contestação was
  notified by then, its window never closes before the réplica's (`art85A_mp_depois_da_replica`), and it can raise the exception when the réplica period is already over (`art85A_replica_ao_mp_expirada`). Depends on
  reading n.º 3 literally; art. 85 n.º 4 (the parties are notified "para se pronunciarem") and CPC 149 n.º 2 (a reply
  is always counted from the act replied to) offer a way out.
* Art. 85 n.º 4 counts the 30 days from the notification of the joining of the administrative file or, failing that,
  from the last contestação. If no file is joined and nobody contests, no event starts the period
  (`art85_4_sem_inicio_iff`). Depends on the literal text; the end of the period to contest is the natural substitute.

## Left out
The form and content of pleadings (art. 85-A n.ºs 4 and 5), the aims of the preliminary hearing beyond a list, and the
management duties of art. 87 n.ºs 4 and 9 and art. 87-A n.ºs 2, 3 and 5. The suspension of art. 59 n.º 4 is in
`Law.Processo.Administrativo`. Triaged: decreto art. 4 (spent).
-/

namespace Law.Acts.Lei_15_2002.P001

open Law Law.Date Law.Prazos
open Law.Processo.Administrativo (impugEnd Vicio VDate)

/-! ## Counting helpers -/

/-- Day reached after `n` counted days, before any transfer to an open day. -/
def conta (C : Cal) (urg : Bool) (s n : Nat) : Nat :=
  if urg then s + n else addC (fun d => !C.fer d) s n

/-- Last day of a procedural period of `n` days that starts with an event on day `s` (CPC 138). -/
def termo (C : Cal) (urg : Bool) (s n : Nat) : Nat := cpcEnd C urg s n

/-- Last day of a procedural period of `k` months that starts on `t`; suspended if shorter than six months. -/
def termoMeses (C : Cal) (urg : Bool) (t : Date) (k : Nat) : Nat :=
  cpcEnd C (urg || decide (6 ≤ k)) t.toDays ((Law.Prazos.addMonths t k).toDays - t.toDays)

/-- Last day to bring an action within `k` months of `t` (CC 279 c) and e)). -/
def fimAccao (C : Cal) (t : Date) (k : Nat) : Nat := roll (ccJuizoOpen C) (Law.Prazos.addMonths t k).toDays

/-- Last day to challenge an act under art. 58 n.ºs 1 and 2, from the starting date given by arts. 59 and 60; the end
moves to the first working day outside judicial holidays. `none`: no time limit. -/
def fimActo58 (C : Cal) (v : Vicio) (mp : Bool) (inicio : Date) : Option Nat :=
  (impugEnd v mp inicio).map fun d => roll (fun n => C.opn n && !C.fer n) d.toDays

/-- `t` respects the limit `fim`; `none` is no limit. -/
def ate (t : Nat) (fim : Option Nat) : Bool :=
  match fim with
  | some f => decide (t ≤ f)
  | none => true

/-- An act, if done at all, was done by the last day `fim`. -/
def praticadoAte (acto : Option Nat) (fim : Nat) : Bool :=
  match acto with
  | some t => decide (t ≤ fim)
  | none => false

theorem termo_eq (C : Cal) (urg : Bool) (s n : Nat) : termo C urg s n = roll C.opn (conta C urg s n) := rfl

theorem conta_mono (C : Cal) (urg : Bool) {s s' n n' : Nat} (hs : s ≤ s') (hn : n ≤ n') :
    conta C urg s n ≤ conta C urg s' n' := by
  unfold conta
  cases urg
  · simpa using Nat.le_trans (addC_mono_s _ hs n) (addC_mono_k _ s' hn)
  · simp; omega

theorem termo_mono (C : Cal) (urg : Bool) {s s' n n' : Nat} (hs : s ≤ s') (hn : n ≤ n') :
    termo C urg s n ≤ termo C urg s' n' := roll_mono _ (conta_mono C urg hs hn)

/-! ## Decreto art. 2 — answer to the Commission -/

/-- What the State tells the Commission about the alleged violation. -/
inductive Resposta2
  /-- the violation was corrected. -/
  | corrigida
  /-- a statement of the grounds for not correcting it. -/
  | exposicao (fundamentos : Bool)

/-- Source: Lei 15/2002 [decreto] art. 2 n.ºs 1 e 3 (vigor 1900-01-01). Last day of the 20 days that start when the Commission notifies
the State and the contracting entity that it sees a clear and manifest violation of Community law in a contract award procedure. -/
def fimComunicacao2 (C : Cal) (notificacao : Nat) : Nat := ccEnd C notificacao 20

/-- Source: Lei 15/2002 [decreto] art. 2 n.º 1 (vigor 1900-01-01). The duty is met by telling the Commission in time either that the
violation was corrected or, with grounds, why it is not. Without such a notification there is no duty. -/
def cumpre2_1 (C : Cal) (notificacao : Option Nat) (resposta : Option (Nat × Resposta2)) : Bool :=
  match notificacao, resposta with
  | none, _ => true
  | some _, none => false
  | some n, some (t, .corrigida) => decide (t ≤ fimComunicacao2 C n)
  | some n, some (t, .exposicao f) => f && decide (t ≤ fimComunicacao2 C n)

/-- Grounds for not correcting the violation. -/
inductive Fundamento2
  | pendenteEmTribunal
  | outro (valido : Bool)

/-- Source: Lei 15/2002 [decreto] art. 2 n.º 2 (vigor 1900-01-01). That the alleged violation is before the courts is a ground that can be
invoked; whether another ground is good is an input. -/
def invocavel2 : Fundamento2 → Bool
  | .pendenteEmTribunal => true
  | .outro v => v

/-- Source: Lei 15/2002 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Once the court case invoked as a ground is concluded, its result must be
communicated to the Commission at once. -/
def deveComunicarResultado2 (f : Fundamento2) (processoConcluido : Bool) : Bool :=
  match f with
  | .pendenteEmTribunal => processoConcluido
  | .outro _ => false

/-- Source: Lei 15/2002 [decreto] art. 2 n.º 3 (vigor 1900-01-01). If the procedure was suspended, by administrative or judicial decision,
the Commission is told within the period of n.º 1. -/
def cumpreSuspensao2 (C : Cal) (notificacao : Nat) (suspenso : Bool) (comunicacao : Option Nat) : Bool :=
  !suspenso || praticadoAte comunicacao (fimComunicacao2 C notificacao)

/-- Source: Lei 15/2002 [decreto] art. 2 n.º 3 (vigor 1900-01-01). After a suspension, the State must also report its lifting or the start of
another award procedure wholly or partly related to the first, saying whether the violation was corrected or why not. -/
def deveInformarDepois2 (suspenso levantada novoProcedimentoRelacionado : Bool) : Bool :=
  suspenso && (levantada || novoProcedimentoRelacionado)

/-! ## Arts. 4 and 12 — joinder of claims and of parties -/

/-- The facts that decide the connection between claims (art. 4 n.º 1 and art. 12 n.º 1, in the same terms). -/
structure Conexao where
  /-- the cause of action is one and the same. -/
  mesmaCausaDePedir : Bool
  /-- the claims are in a relation of prejudiciality or dependence, for instance within the same legal relation. -/
  prejudicialidadeOuDependencia : Bool
  /-- the main claims depend essentially on the assessment of the same facts. -/
  mesmosFactos : Bool
  /-- or on the interpretation and application of the same principles or rules of law. -/
  mesmasRegrasDeDireito : Bool

/-- Source: Lei 15/2002 [anexo] art. 4 n.º 1 (vigor 2019-11-16). The connection that allows claims to be joined: a) same cause of action
or prejudiciality or dependence; b) with different causes of action, dependence on the same facts or the same rules of law. -/
def conexao4 (x : Conexao) : Bool :=
  (x.mesmaCausaDePedir || x.prejudicialidadeOuDependencia) ||
    (!x.mesmaCausaDePedir && (x.mesmosFactos || x.mesmasRegrasDeDireito))

/-- Claims named in art. 4 n.º 2. -/
inductive Pedido
  /-- annulment, or declaration of nullity or non-existence, of an administrative act. -/
  | anulacaoDeActo
  /-- restoration of the situation that would exist without the act. -/
  | restabelecimento
  /-- declaration that a norm is illegal. -/
  | ilegalidadeDeNorma
  /-- order to perform an administrative act that is legally due. -/
  | actoDevido
  /-- annulment or nullity of a contract whose validity depends on the challenged act. -/
  | invalidadeDeContratoDependente
  /-- recognition of a subjective legal situation. -/
  | reconhecimento
  /-- compensation for damage caused by the Administration. -/
  | reparacaoDeDanos
  /-- interpretation, validity or performance of contracts. -/
  | questaoDeContrato
  /-- challenge to administrative acts done within the contractual relation. -/
  | impugnacaoDeActoContratual
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 4 n.º 2 (vigor 2019-11-16). The listed combinations, `p` being the claim named first in each alínea. -/
def listado4_2 (p q : Pedido) : Bool :=
  match p with
  | .anulacaoDeActo => q == .restabelecimento || q == .invalidadeDeContratoDependente || q == .reconhecimento
  | .ilegalidadeDeNorma => q == .anulacaoDeActo || q == .restabelecimento
  | .actoDevido => q == .anulacaoDeActo || q == .restabelecimento
  | .reparacaoDeDanos => q == .anulacaoDeActo || q == .restabelecimento || q == .ilegalidadeDeNorma ||
      q == .actoDevido || q == .invalidadeDeContratoDependente || q == .reconhecimento
  | .questaoDeContrato => q == .impugnacaoDeActoContratual
  | _ => false

/-- Source: Lei 15/2002 [anexo] art. 4 n.ºs 1 e 2 (vigor 2019-11-16). Two claims may be joined when they have the connection of n.º 1 or are
one of the combinations of n.º 2, which is not exhaustive. -/
def cumulavel4 (p q : Pedido) (x : Conexao) : Bool := conexao4 x || listado4_2 p q || listado4_2 q p

/-- Source: Lei 15/2002 [anexo] art. 4 n.º 3 (vigor 2019-11-16). Joinder is possible even if one claim has an urgent form; that form
is then the one followed (`true`: urgent), with adaptations kept to what is strictly needed. -/
def formaUrgente4 (pedidosUrgentes : List Bool) : Bool := pedidosUrgentes.any id

/-- Source: Lei 15/2002 [anexo] art. 4 n.º 4 (vigor 2019-11-16). The court may decide the main claim before taking evidence on the joined
claims when their complexity justifies it. -/
def podeAntecipar4 (complexidadeJustifica : Bool) : Bool := complexidadeJustifica

/-- Source: Lei 15/2002 [anexo] art. 4 n.º 4 (vigor 2019-11-16). After an anticipated decision, evidence on the joined claims is taken only if
their success is not prejudiced by the decision on the main claim. -/
def instrucaoPosterior4 (antecipada procedenciaPrejudicada : Bool) : Bool := antecipada && !procedenciaPrejudicada

/-- Outcome when claims lack the required connection. -/
inductive Desfecho
  /-- the case goes on (with the chosen claim, if one had to be chosen). -/
  | prossegue
  /-- the defendant is absolved from the instance as to all claims. -/
  | absolvicaoDeTodos
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 4 n.º 6 (vigor 2019-11-16). Without the connection, the judge notifies the author or authors to choose, within
10 days, the claim to be heard; failing that, all claims are dismissed from the instance. -/
def desfecho4_6 (C : Cal) (urg conexos : Bool) (notificacao : Nat) (indicacao : Option Nat) : Desfecho :=
  if conexos || praticadoAte indicacao (termo C urg notificacao 10) then .prossegue else .absolvicaoDeTodos

/-- Date on which a petition counts as filed: the date of the first one if the new one benefits from a saving rule. -/
def dataEficaz (beneficia : Bool) (primeira nova : Nat) : Nat := if beneficia then primeira else nova

/-- Source: Lei 15/2002 [anexo] art. 4 n.º 7 (vigor 2019-11-16). After a dismissal for unlawful joinder of claims, new petitions filed within
30 days of the decision becoming final count, for timeliness, as filed on the date of entry of the first. -/
def dataPeticao4_7 (C : Cal) (urg absolvicaoPorCumulacaoIlegal : Bool) (transito primeira nova : Nat) : Nat :=
  dataEficaz (absolvicaoPorCumulacaoIlegal && decide (nova ≤ termo C urg transito 30)) primeira nova

/-- Source: Lei 15/2002 [anexo] art. 4 n.º 8 (vigor 2019-11-16). Claims outside the jurisdiction of the administrative courts (`false`) are
dismissed from the instance, and only those; the list returned is what remains. -/
def pedidosQueFicam4_8 (pedidos : List (Pedido × Bool)) : List Pedido := (pedidos.filter (·.2)).map (·.1)

/-- Source: Lei 15/2002 [anexo] art. 12 n.º 1 (vigor 2015-12-01). Several authors may join against one or more defendants, and one author may
sue several defendants together, for different claims, under the connection of a) or b). -/
def coligacao12 (x : Conexao) : Bool :=
  (x.mesmaCausaDePedir || x.prejudicialidadeOuDependencia) ||
    (!x.mesmaCausaDePedir && (x.mesmosFactos || x.mesmasRegrasDeDireito))

/-- Source: Lei 15/2002 [anexo] art. 12 n.º 2 (vigor 2015-12-01). In challenges to acts, different authors may join to attack one act or several, if
any of the requirements of n.º 1 is met: the number of acts does not matter. -/
def coligacaoImpugnatoria12 (_numeroDeActos : Nat) (x : Conexao) : Bool := coligacao12 x

/-- Source: Lei 15/2002 [anexo] art. 12 n.º 3 (vigor 2015-12-01). Without the connection of n.º 1, the author or authors are notified to choose the
claim to be heard within 10 days; failing that, all claims are dismissed from the instance. -/
def desfecho12_3 (C : Cal) (urg : Bool) (x : Conexao) (notificacao : Nat) (indicacao : Option Nat) : Desfecho :=
  if coligacao12 x || praticadoAte indicacao (termo C urg notificacao 10) then .prossegue else .absolvicaoDeTodos

/-- Source: Lei 15/2002 [anexo] art. 12 n.º 4 (vigor 2015-12-01). In the case of n.º 3 and whenever authors were unlawfully joined, new petitions filed
within 30 days of the decision becoming final count, for timeliness, as filed on the date of entry of the first. -/
def dataPeticao12_4 (C : Cal) (urg casoDoN3 coligacaoIlegalDeAutores : Bool) (transito primeira nova : Nat) : Nat :=
  dataEficaz ((casoDoN3 || coligacaoIlegalDeAutores) && decide (nova ≤ termo C urg transito 30)) primeira nova

/-! ## Arts. 14 to 16 — jurisdiction -/

/-- Where a petition sent to the wrong court goes. -/
inductive Remessa14
  /-- sent by the court of its own motion to the competent administrative or tax court. -/
  | oficiosa
  /-- sent, at the request of the interested party, to the court it indicated. -/
  | aRequerimento
  /-- no transfer under art. 14. -/
  | nenhuma
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 14 n.ºs 1 e 2 (vigor 2019-11-16). Petition sent to a court without jurisdiction: if the competent court is
administrative or tax, transfer is automatic; otherwise the interested party may ask for it, naming the court, within 30 days of the decision
on lack of jurisdiction becoming final. -/
def remessa14 (C : Cal) (urg competenteAdministrativoOuFiscal : Bool) (transito : Nat)
    (requerimentoComIndicacao : Option Nat) : Remessa14 :=
  if competenteAdministrativoOuFiscal then .oficiosa
  else if praticadoAte requerimentoComIndicacao (termo C urg transito 30) then .aRequerimento
  else .nenhuma

/-- Source: Lei 15/2002 [anexo] art. 14 n.º 3 (vigor 2019-11-16). In both cases the petition counts, for timeliness, as filed on the day it was first
registered. `none`: not transferred, so this article fixes no date. -/
def dataPeticao14 (r : Remessa14) (primeiroRegisto : Nat) : Option Nat :=
  match r with
  | .oficiosa | .aRequerimento => some primeiroRegisto
  | .nenhuma => none

/-- Source: Lei 15/2002 [anexo] art. 15 n.º 1 (vigor 1900-01-01). The judge may stay the decision when the object of the action depends, wholly or
partly, on a question for a court of another jurisdiction. -/
def podeSobrestar15 (dependeDeQuestaoDeOutraJurisdicao : Bool) : Bool := dependeDeQuestaoDeOutraJurisdicao

/-- Source: Lei 15/2002 [anexo] art. 15 n.º 2 (vigor 1900-01-01). On day `hoje` the stay has lapsed if the action in the other court was not brought
within two months, or if that case was left without progress for two months through the parties' negligence. The text does not say
when the first period starts (`inicio`); `paradoDesde` is the last step in that case, if it is idle. -/
def suspensaoSemEfeito15 (C : Cal) (urg : Bool) (inicio : Date) (proposta : Option Nat)
    (paradoDesde : Option Date) (negligenciaDasPartes : Bool) (hoje : Nat) : Bool :=
  (decide (termoMeses C urg inicio 2 < hoje) && !praticadoAte proposta (termoMeses C urg inicio 2)) ||
  (match paradoDesde with
    | some p => negligenciaDasPartes && decide (termoMeses C urg p 2 < hoje)
    | none => false)

/-- How the preliminary question is decided. -/
inductive QuestaoPrejudicial15
  /-- by the court of the other jurisdiction, while the stay lasts. -/
  | peloTribunalCompetente
  /-- by the administrative court, with effects limited to this case. -/
  | peloTribunalAdministrativoSoNoProcesso
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Once the stay lapses the case goes on and the administrative court decides the
question, with effects limited to that case. -/
def decisao15 (suspensaoSemEfeito : Bool) : QuestaoPrejudicial15 :=
  if suspensaoSemEfeito then .peloTribunalAdministrativoSoNoProcesso else .peloTribunalCompetente

/-- `t` is the court of residence or seat of more than half of the authors. -/
def temMaioria {α : Type} [DecidableEq α] (autores : List α) (t : α) : Bool :=
  decide (autores.length < 2 * autores.count t)

/-- Source: Lei 15/2002 [anexo] art. 16 n.ºs 1 e 2 (vigor 2015-12-01). Courts where the action may be brought; `autores` lists, for each author, the court
of habitual residence or seat. A special rule (following articles, or jurisdiction by hierarchy) prevails. With several authors: the court of
the majority or, if there is none, that of any of them. -/
def foro16 {α : Type} [DecidableEq α] (regraEspecial : Option α) (autores : List α) : List α :=
  match regraEspecial with
  | some t => [t]
  | none => if autores.any (temMaioria autores) then autores.filter (temMaioria autores) else autores

theorem count_add_le {α : Type} [DecidableEq α] {a b : α} (h : a ≠ b) (l : List α) :
    l.count a + l.count b ≤ l.length := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.count_cons, List.length_cons, beq_iff_eq]
    by_cases h1 : x = a <;> by_cases h2 : x = b <;> simp_all <;> omega

/-- Art. 16 n.º 2: when the authors have a majority court it is the only one open to them; a choice exists only without
a majority, as for two authors from different areas. -/
theorem art16_maioria_unica {α : Type} [DecidableEq α] (autores : List α) (a b : α)
    (ha : temMaioria autores a = true) (hb : b ∈ foro16 none autores) : b = a := by
  have hp : 0 < autores.count a := by simp [temMaioria] at ha; omega
  have hany : autores.any (temMaioria autores) = true :=
    List.any_eq_true.mpr ⟨a, List.count_pos_iff.mp hp, ha⟩
  simp only [foro16, hany, if_true, List.mem_filter] at hb
  by_cases e : b = a
  · exact e
  · have := count_add_le e autores
    have hb2 := hb.2
    simp [temMaioria] at ha hb2
    omega

/-! ## Art. 29 — procedural periods -/

/-- Acts that art. 29 gives a period to. -/
inductive Acto29
  /-- act of a party. -/
  | daParte
  /-- judicial order; `simples`: mere routine or considered urgent. -/
  | despacho (simples : Bool)
  /-- submission of the Ministério Público; `simples` as above. -/
  | promocaoMP (simples : Bool)

/-- Source: Lei 15/2002 [anexo] art. 29 n.ºs 1, 4, 5 e 6 (vigor 2015-12-01). Period in days: a special provision if there is one, otherwise 10; routine and
urgent orders and submissions never take more than 2. -/
def prazo29 (especial : Option Nat) : Acto29 → Nat
  | .daParte => especial.getD 10
  | .despacho simples | .promocaoMP simples =>
      if simples then min (especial.getD 2) 2 else especial.getD 10

/-- Source: Lei 15/2002 [anexo] art. 29 n.º 3 (vigor 2015-12-01). For judges, Ministério Público and staff, at first instance or on appeal, the period of the
civil procedure law applies, subject to the following paragraphs (`regraDoArtigo`). -/
def prazoMagistrados29 (regraDoArtigo : Option Nat) (leiProcessualCivil : Nat) : Nat := regraDoArtigo.getD leiProcessualCivil

/-- On day `hoje`, three months have passed since the end `fim` of the period for an act of the judge. -/
def tresMesesDepois (fim : Date) (hoje : Nat) : Bool := decide ((Law.Prazos.addMonths fim 3).toDays < hoje)

/-- Source: Lei 15/2002 [anexo] art. 29 n.º 7 (vigor 2015-12-01). Three months after the end of the period for an act of the judge, if it is still not done
on day `hoje`, the judge must record the actual reason for the delay. -/
def deveConsignar29 (fim : Date) (praticado : Option Nat) (hoje : Nat) : Bool :=
  tresMesesDepois fim hoje && !praticadoAte praticado hoje

/-- Source: Lei 15/2002 [anexo] art. 29 n.º 8 (vigor 2015-12-01). The case goes in the monthly report of the secretariat to the president of the court when the
three months passed without the act, even if it was done since. -/
def vaiNaInformacaoMensal29 (fim : Date) (praticado : Option Nat) (hoje : Nat) : Bool :=
  tresMesesDepois fim hoje && !praticadoAte praticado (Law.Prazos.addMonths fim 3).toDays

/-- Source: Lei 15/2002 [anexo] art. 29 n.º 8 (vigor 2015-12-01). The president sends the report to the disciplinary authority within 10 days of receiving it. -/
def fimRemessaDisciplinar29 (C : Cal) (urg : Bool) (recepcao : Nat) : Nat := termo C urg recepcao 10

/-- Art. 29 n.ºs 7 and 8: every delay the judge must explain is also reported, and doing the act late ends the first
duty but not the second. -/
theorem art29_consignar_implica_informar (fim : Date) (p : Option Nat) (hoje : Nat)
    (h : deveConsignar29 fim p hoje = true) : vaiNaInformacaoMensal29 fim p hoje = true := by
  cases p <;> simp [deveConsignar29, vaiNaInformacaoMensal29, tresMesesDepois, praticadoAte] at * <;> omega

/-! ## Art. 45 — change of the object of the case -/

/-- Source: Lei 15/2002 [anexo] art. 45 n.º 1 (vigor 1900-01-01). When the article applies: the claim is well founded, but its satisfaction is barred,
wholly or partly, by absolute impossibility, or the defendant shows that performing its duties would cause exceptional harm to the public interest. -/
def aplicavel45 (pretensaoFundada impossibilidadeAbsoluta prejuizoExcepcionalDemonstrado : Bool) : Bool :=
  pretensaoFundada && (impossibilidadeAbsoluta || prejuizoExcepcionalDemonstrado)

/-- Parts of the decision of art. 45 n.ºs 1 and 4. -/
inductive Pronuncia45
  | reconheceFundamento
  | reconheceCircunstanciaObstativa
  | reconheceDireitoAIndemnizacao
  | convidaAAcordo
  | permiteAmpliarPedidoIndemnizatorio
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 45 n.ºs 1 e 4 (vigor 1900-01-01). Content of the decision: a) to c) always; d) the invitation to agree on the amount,
unless the author had already claimed compensation for all damage, in which case the author may extend that claim instead. -/
def decisao45 (aplicavel jaPediuReparacaoDeTodosOsDanos : Bool) : List Pronuncia45 :=
  if aplicavel then
    [.reconheceFundamento, .reconheceCircunstanciaObstativa, .reconheceDireitoAIndemnizacao,
      if jaPediuReparacaoDeTodosOsDanos then .permiteAmpliarPedidoIndemnizatorio else .convidaAAcordo]
  else []

/-- Source: Lei 15/2002 [anexo] art. 45 n.º 1 d) (vigor 1900-01-01). Days to agree on the compensation: 30, which may be extended up to 60 if it is foreseeable
that agreement will be reached within that time. `total` is the length the court sets. -/
def prazoAcordo45 (prorroga acordoPrevisivel : Bool) (total : Nat) : Nat :=
  if prorroga && acordoPrevisivel then max 30 (min total 60) else 30

/-- What the author asks for when there is no agreement. -/
inductive Opcao45
  /-- n.º 2: judicial fixing of the compensation due; the other party is heard within 10 days. -/
  | fixacaoJudicial
  /-- n.º 3: compensation for all damage from the unlawful conduct; the defendant has 30 days to contest. -/
  | reparacaoDeTodosOsDanos
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 45 n.ºs 2, 3 e 4 (vigor 1900-01-01). The author may apply, by a reasoned pleading, within one month of the failure of the
agreement (`semAcordo`); not available if the author had already claimed for all damage. -/
def requerimento45 (C : Cal) (urg jaPediuReparacaoDeTodosOsDanos fundamentado : Bool) (semAcordo : Date) (t : Nat) : Bool :=
  !jaPediuReparacaoDeTodosOsDanos && fundamentado && decide (t ≤ termoMeses C urg semAcordo 1)

/-- Source: Lei 15/2002 [anexo] art. 45 n.ºs 2 e 3 (vigor 1900-01-01). Last day for the other party's answer, from its notification: 10 days, or 30 if the author
chose full compensation, after which the case follows the steps of the administrative action. -/
def fimResposta45 (C : Cal) (urg : Bool) (o : Opcao45) (notificacao : Nat) : Nat :=
  termo C urg notificacao (match o with | .fixacaoJudicial => 10 | .reparacaoDeTodosOsDanos => 30)

/-! ## Art. 48 — priority cases -/

/-- A group of pending cases. -/
structure Grupo48 where
  processos : Nat
  /-- they concern decisions, even if different, of the same administrative body. -/
  mesmaEntidade : Bool
  /-- they concern the same substantive legal relation. -/
  mesmaRelacaoMaterial : Bool
  /-- or parallel relations that can be decided by applying the same rules to facts of the same type. -/
  relacoesParalelasMesmasNormasEFactos : Bool

/-- Source: Lei 15/2002 [anexo] art. 48 n.º 1 (vigor 2019-11-16). The requirements of similarity, apart from the number of cases. -/
def semelhantes48 (g : Grupo48) : Bool :=
  g.mesmaEntidade && (g.mesmaRelacaoMaterial || g.relacoesParalelasMesmasNormasEFactos)

/-- Source: Lei 15/2002 [anexo] art. 48 n.ºs 1 e 6 (vigor 2019-11-16). With more than ten such cases, in one court or over several, and the parties heard, only one
goes on and the others are suspended: the president of the court must so order (n.º 1). -/
def seleccao48 (g : Grupo48) (partesOuvidas : Bool) : Bool :=
  decide (10 < g.processos) && semelhantes48 g && partesOuvidas

/-- Who decides the selection. -/
inductive Decisor48 | presidenteDoTribunal | presidenteDoSTA
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 48 n.ºs 1 e 7 (vigor 2019-11-16). One court: its president. Cases in different courts: the President of the Supreme
Administrative Court, of his own motion or on a proposal of the presidents of those courts. -/
def decisor48 (tribunaisDiferentes : Bool) : Decisor48 := if tribunaisDiferentes then .presidenteDoSTA else .presidenteDoTribunal

/-- Who may set the procedure in motion when the cases are in different courts. -/
inductive Impulso48 | presidenteDeTribunalEnvolvido | parteNumDosProcessos | presidenteDoSTAOficiosamente | outro
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 48 n.ºs 6 e 7 (vigor 2019-11-16). With cases in different courts, the impulse may come from the president of any of them, from any
party, or from the President of the Supreme Administrative Court. -/
def impulsoValido48 : Impulso48 → Bool
  | .outro => false
  | _ => true

/-- Source: Lei 15/2002 [anexo] art. 48 n.º 2 (vigor 2019-11-16). Cases brought while the selected one is pending may (not must) be suspended, the parties heard,
if they meet the requirements of n.º 1. -/
def podeSuspenderPosterior48 (propostoNaPendencia preenchePressupostosN1 partesOuvidas : Bool) : Bool :=
  propostoNaPendencia && preenchePressupostosN1 && partesOuvidas

/-- Source: Lei 15/2002 [anexo] art. 48 n.º 3 (vigor 2019-11-16). What the court must make sure of: the question is debated in all its aspects of fact and law in the
selected case, and the suspension of the others does not limit the evidence needed to establish the truth. -/
def certificacao48 (debatidaEmTodosOsAspectos limitaInstrucaoNecessaria : Bool) : Bool :=
  debatidaEmTodosOsAspectos && !limitaInstrucaoNecessaria

/-- Source: Lei 15/2002 [anexo] art. 48 n.º 4 (vigor 2019-11-16). If the assurance of n.º 3 needs more than one case, the cases selected together are joined in one. -/
def apensacao48 (bastaUm : Bool) (seleccionados : Nat) : Bool := !bastaUm && decide (1 < seleccionados)

/-- Source: Lei 15/2002 [anexo] art. 48 n.º 5 (vigor 2019-11-16). Appeal by a party, without suspensive effect, against the suspension or joining: within 15 days, and only on the
ground that a requirement of n.º 1 is missing. The starting day, not stated, is taken to be the notification of the decision. -/
def recursoSuspensao48 (C : Cal) (urg faltaPressupostoN1 : Bool) (notificacao t : Nat) : Bool :=
  faltaPressupostoN1 && decide (t ≤ termo C urg notificacao 15)

/-- Source: Lei 15/2002 [anexo] art. 48 n.º 8 (vigor 2019-11-16). Number of judges who try the selected case: its judge and two of the most senior of the court; with a
joint selection, three of the most senior of the different courts, read alone or (`juizAcresce`) with the judge of the case. The
urgent rule of art. 36 n.º 4 applies to the selected case. -/
def formacao48 (seleccaoConjugada juizAcresce : Bool) : Nat :=
  if seleccaoConjugada then (if juizAcresce then 1 + 3 else 3) else 1 + 2

/-- What was done in a suspended case after notification of the decision in the selected one. -/
inductive Reaccao48
  | desistencia (doAutor : Bool) (t : Nat)
  | recurso (t : Nat)
  | nada
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 48 n.º 9 (vigor 2019-11-16). Within 30 days of the notification, the author of the suspended case may withdraw the claim, or any of
its parties may appeal against the judgment given in the selected case. -/
def reaccaoValida48 (C : Cal) (urg : Bool) (notificacao : Nat) : Reaccao48 → Bool
  | .desistencia doAutor t => doAutor && decide (t ≤ termo C urg notificacao 30)
  | .recurso t => decide (t ≤ termo C urg notificacao 30)
  | .nada => false

/-- Source: Lei 15/2002 [anexo] art. 48 n.º 10 (vigor 2019-11-16). The court of its own motion extends the effects of the judgment to a suspended case in which none of those
acts was done in time. -/
def extensaoDeEfeitos48 (C : Cal) (urg : Bool) (notificacao : Nat) (r : Reaccao48) : Bool :=
  !reaccaoValida48 C urg notificacao r

/-- Source: Lei 15/2002 [anexo] art. 48 n.º 11 (vigor 2019-11-16). An appeal under n.º 9 that succeeds benefits only the party who appealed. -/
def aproveitaRecurso48 (provido eRecorrente : Bool) : Bool := provido && eRecorrente

/-- Source: Lei 15/2002 [anexo] art. 48 n.º 12 (vigor 2019-11-16). Joined claims do not prevent the regime, provided that the main claim can be tried and decided first (art. 90 n.º 4). -/
def compativelComCumulacao48 (haCumulacao principalAntecipavel : Bool) : Bool := !haCumulacao || principalAntecipavel

/-! ## Art. 60 — defective notification or publication -/

/-- What a notification (or a required publication) says. -/
structure Notificacao60 where
  sentido : Bool
  autor : Bool
  data : Bool
  fundamentos : Bool

/-- Source: Lei 15/2002 [anexo] art. 60 n.º 1 (vigor 1900-01-01). An act whose notification or required publication does not make known the sense of the decision cannot be
relied on against the interested party. -/
def oponivel60 (n : Notificacao60) : Bool := n.sentido

/-- Source: Lei 15/2002 [anexo] art. 60 n.º 2 (vigor 1900-01-01). If the author, the date or the grounds are missing, the interested party may ask the body that made the act for
them or for a certificate and, if needed, ask the court for an order (arts. 104 ff.). -/
def podeRequerer60 (n : Notificacao60) : Bool := !(n.autor && n.data && n.fundamentos)

/-- Source: Lei 15/2002 [anexo] art. 60 n.º 3 (vigor 1900-01-01). Last day of the 30 days to make the request, counted from the notification or publication; `cpa`: in working
days (CPA 87), otherwise by CC 279. -/
def fimRequerimento60 (C : Cal) (cpa : Bool) (notificacao : Nat) : Nat :=
  if cpa then cpaEnd C false notificacao 30 else ccEnd C notificacao 30

/-- Source: Lei 15/2002 [anexo] art. 60 n.ºs 1 e 3 (vigor 1900-01-01). Date from which the period to challenge the act runs: none if the act cannot be relied on; if a request under n.º 2 is
made in time, the period is interrupted and starts afresh when the interruption ends (`cessacao`: the missing data are given or, if
an order was sought from the court, the events of art. 106 n.º 1); otherwise the notification. `dilatorio`: the court finds
the request manifestly dilatory or unjustified (art. 106 n.º 2), so there is no interruption. -/
def inicioImpugnacao60 (C : Cal) (cpa : Bool) (n : Notificacao60) (notificacao : Date)
    (requerimento : Option Nat) (dilatorio : Bool) (cessacao : Date) : Option Date :=
  if !oponivel60 n then none
  else if podeRequerer60 n && praticadoAte requerimento (fimRequerimento60 C cpa notificacao.toDays) && !dilatorio then
    some cessacao
  else some notificacao

/-- Items of a notification or publication that may be wrong. -/
inductive Erro60 | autor | data | sentido | fundamentos | delegacaoErroOuOmissao | outro
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 60 n.º 4 (vigor 1900-01-01). Errors as to author, date, sense or grounds, and an error or omission about a delegation or subdelegation of powers, cannot be held
against the interested party. `outro`: not covered by this paragraph. -/
def erroInoponivel60 : Erro60 → Bool
  | .outro => false
  | _ => true

/-- Art. 60 n.º 3: for every calendar and every day, the 30 days counted by the Código Civil end no later than the 30
working days of the CPA, so a request in time on the first count is in time on both. -/
theorem art60_cc_antes_de_cpa (C : Cal) (s : Nat) :
    fimRequerimento60 C false s ≤ fimRequerimento60 C true s := by
  have h1 : ∀ z, C.opn z = true → ccOpen C z = true := by
    intro z hz
    have hb := opn_sub_biz C z hz
    simp [Cal.biz] at hb
    simp [ccOpen, isSun, hb.2]
    omega
  have h2 := addC_ge C.biz s 30
  simp only [fimRequerimento60, ccEnd, cpaEnd, if_true, Bool.false_eq_true, if_false]
  exact Nat.le_trans (roll_sub _ _ h1 _) (roll_mono _ (by simpa [ccEff] using h2))

/-! ## Arts. 63 and 70 — widening and change of the case -/

/-- New matter that the author wants to bring into the case. -/
inductive Ampliacao63
  /-- n.º 1: act arising within or following the procedure of the challenged act. -/
  | actoDoMesmoProcedimento
  /-- n.º 1: new claims; `cumulavel`: they can be joined with the challenge. -/
  | novaPretensao (cumulavel : Bool)
  /-- n.º 2: contract concluded while the case is pending, the challenged act belonging to its formation. -/
  | contratoCelebradoNaPendencia (actoDaFormacaoDoContrato : Bool)
  /-- n.º 2: later act whose validity depends on the existence or validity of the challenged act. -/
  | actoDependente
  /-- n.º 2: later act whose effects oppose the benefit sought in the case. -/
  | actoOpostoAUtilidade
  | outro

/-- Source: Lei 15/2002 [anexo] art. 63 n.ºs 1 e 2 (vigor 2015-12-01). Matters to which the object of the case may be extended. -/
def materia63 : Ampliacao63 → Bool
  | .actoDoMesmoProcedimento | .actoDependente | .actoOpostoAUtilidade => true
  | .novaPretensao c => c
  | .contratoCelebradoNaPendencia f => f
  | .outro => false

/-- Source: Lei 15/2002 [anexo] art. 63 n.ºs 1, 2 e 4 (vigor 2015-12-01). The extension is admitted when the author asks for it in a pleading of its own, up to the close of the discussion at
first instance. -/
def ampliacaoAdmitida63 (a : Ampliacao63) (requeridaPeloAutorEmArticulado : Bool) (encerramentoDaDiscussao t : Nat) : Bool :=
  materia63 a && requeridaPeloAutorEmArticulado && decide (t ≤ encerramentoDaDiscussao)

/-- Source: Lei 15/2002 [anexo] art. 63 n.º 3 (vigor 2015-12-01). The Administration must inform the court of acts connected with the challenged one that are done while the case is pending. -/
def deveInformar63 (actoConexo praticadoNaPendencia : Bool) : Bool := actoConexo && praticadoNaPendencia

/-- Source: Lei 15/2002 [anexo] art. 63 n.º 4 (vigor 2015-12-01). The defendant and the interested third parties have 10 days from the notification of the pleading to answer. -/
def fimPronuncia63 (C : Cal) (urg : Bool) (notificacao : Nat) : Nat := termo C urg notificacao 10

/-- Why the action for a due act was brought. -/
inductive Origem70 | inercia | recusaDeApreciacao | outra
  deriving DecidableEq, Repr

/-- The later act. -/
inductive Acto70
  /-- n.º 1: the claim is refused while the case is pending. -/
  | indeferimentoNaPendencia
  /-- n.º 2: refused before, but notified to the author only after the action was brought. -/
  | indeferimentoAnteriorNotificadoDepois
  /-- n.º 3: an act done while the case is pending; `satisfazTudo`: it fully satisfies the claim. -/
  | outroActoNaPendencia (satisfazTudo : Bool)

/-- What the author may do. -/
inductive Faculdade70
  | novosFundamentosEProvas
  | anulacaoParcialDoNovoActo
  | condenacaoAoActoNecessario
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 70 n.ºs 1, 2 e 3 (vigor 2015-12-01). Powers of the author: new grounds and evidence after a refusal, in an action brought for inertia or refusal to
examine; after an act that does not fully satisfy the claim, its partial annulment or an order to perform the act needed. A refusal while the
case is pending is also an act that does not satisfy the claim, so n.º 3 applies to it as well. -/
def faculdades70 (o : Origem70) : Acto70 → List Faculdade70
  | .indeferimentoNaPendencia =>
      (if o = .outra then [] else [.novosFundamentosEProvas]) ++ [.anulacaoParcialDoNovoActo, .condenacaoAoActoNecessario]
  | .indeferimentoAnteriorNotificadoDepois => if o = .outra then [] else [.novosFundamentosEProvas]
  | .outroActoNaPendencia true => []
  | .outroActoNaPendencia false => [.anulacaoParcialDoNovoActo, .condenacaoAoActoNecessario]

/-- Source: Lei 15/2002 [anexo] art. 70 n.º 4 (vigor 2015-12-01). Last day for the author's pleading: 30 days from the notification of the act or, if there was none, from the day the act became known
in the case. -/
def fimArticulado70 (C : Cal) (urg : Bool) (notificacao : Option Nat) (conhecimentoNoProcesso : Nat) : Nat :=
  termo C urg (notificacao.getD conhecimentoNoProcesso) 30

/-! ## Arts. 69, 74 and 77-B — periods to bring an action -/

/-- Conduct of the Administration that leads to the action for a due act. -/
inductive Conduta69
  /-- inertia; `fimPrazoLegal` is the end of the legal period to issue the act. -/
  | inercia (fimPrazoLegal : Date)
  /-- refusal; `inicio` is the starting date given by arts. 59 and 60. -/
  | indeferimento (v : Vicio) (inicio : Date)
  /-- refusal to examine the request. -/
  | recusaDeApreciacao (v : Vicio) (inicio : Date)
  /-- the claim seeks to replace an act of positive content. -/
  | substituicaoDeActoPositivo (v : Vicio) (inicio : Date)

/-- Source: Lei 15/2002 [anexo] art. 69 n.ºs 1 e 2 (vigor 2019-11-16). Last day of the action: one year from the end of the legal period in case of inertia; otherwise the period for challenging acts
(art. 58: three months, one year for the Ministério Público, none for void acts). -/
def fimAccao69 (C : Cal) (mp : Bool) : Conduta69 → Option Nat
  | .inercia f => some (fimAccao C f 12)
  | .indeferimento v i | .recusaDeApreciacao v i | .substituicaoDeActoPositivo v i => fimActo58 C v mp i

/-- Source: Lei 15/2002 [anexo] art. 69 n.ºs 1 e 2 (vigor 2019-11-16). The action is in time; the late admission of art. 58 n.º 3 (`admissao58_3`) is open only where art. 58 applies. -/
def tempestiva69 (C : Cal) (mp admissao58_3 : Bool) (c : Conduta69) (t : Nat) : Bool :=
  match c with
  | .inercia _ => ate t (fimAccao69 C mp c)
  | _ => ate t (fimAccao69 C mp c) || admissao58_3

/-- Art. 69: silence leaves more time than an answer. If a voidable refusal starts the three months of a private party
no later than 208 days after the legal period ended, the action closes before the year that silence would have given. -/
theorem art69_resposta_encurta_prazo (C : Cal) (f i : Date) (hf : VDate f) (hi : VDate i)
    (h : i.toDays ≤ f.toDays + 208) :
    ∃ a b, fimAccao69 C false (.indeferimento .anulavel i) = some a ∧
      fimAccao69 C false (.inercia f) = some b ∧ a < b := by
  refine ⟨_, _, rfl, rfl, ?_⟩
  have h3 := Law.Processo.Administrativo.addMonths3_bounds i hi
  have h12 := Law.Processo.Administrativo.addMonths12_ge365 f hf
  have r1 := roll_le (fun n => C.opn n && !C.fer n) (Law.Processo.Administrativo.addMonths i 3).toDays
  have r2 := roll_ge (ccJuizoOpen C) (Law.Prazos.addMonths f 12).toDays
  have e : Law.Prazos.addMonths f 12 = Law.Processo.Administrativo.addMonths f 12 := rfl
  rw [e] at r2
  simp only [fimAccao, W] at *
  show roll (fun n => C.opn n && !C.fer n) (Law.Processo.Administrativo.addMonths i 3).toDays < _
  rw [e]
  omega

/-- A ground of illegality of a norm. -/
structure Ilegalidade74 where
  /-- formal or procedural. -/
  formalOuProcedimental : Bool
  resultaInconstitucionalidade : Bool
  carenciaAbsolutaDeFormaLegal : Bool
  pretericaoDeConsultaPublicaObrigatoria : Bool

/-- Source: Lei 15/2002 [anexo] art. 74 n.ºs 1 e 2 (vigor 2015-12-01). Last day to ask for a declaration of illegality on a given ground: none as a rule; six months from publication for a formal or procedural ground that does not
entail unconstitutionality, unless the legal form is wholly missing or a public consultation required by law was omitted. -/
def fimPedido74 (C : Cal) (g : Ilegalidade74) (publicacao : Date) : Option Nat :=
  if g.formalOuProcedimental && !g.resultaInconstitucionalidade &&
      !(g.carenciaAbsolutaDeFormaLegal || g.pretericaoDeConsultaPublicaObrigatoria) then
    some (fimAccao C publicacao 6)
  else none

/-- Who attacks the contract. -/
inductive Autor77B | parte | terceiro | ministerioPublico
  deriving DecidableEq, Repr

/-- The defect alleged. -/
inductive Invalidade77B
  /-- contract whose object could be that of an administrative act: invalidity judged as for the act with the same object
  and identical regulation; `inicio` is the starting date that arts. 59 and 60 would give. -/
  | comObjectoDeActo (v : Vicio) (inicio : Date)
  /-- voidability, total or partial, of any other contract. -/
  | anulabilidade (celebracao conhecimento : Date)
  /-- lack or defects of will, in any contract. -/
  | faltaOuVicioDaVontade (cessacaoDoVicio : Date)

/-- Source: Lei 15/2002 [anexo] art. 77-B n.ºs 1, 2 e 3 (vigor 1900-01-01). Last day to attack a contract: 1) the periods of the act with the same object; 2) six months from the conclusion of the contract for the parties, or from
knowledge of it for third parties and the Ministério Público; 3) for defects of will, always six months from the end of the defect. -/
def fimArguicao77B (C : Cal) (quem : Autor77B) : Invalidade77B → Option Nat
  | .comObjectoDeActo v i => fimActo58 C v (decide (quem = .ministerioPublico)) i
  | .anulabilidade cel con => some (fimAccao C (if quem = .parte then cel else con) 6)
  | .faltaOuVicioDaVontade c => some (fimAccao C c 6)

/-! ## Arts. 78-A and 81 — interested third parties and service -/

/-- Source: Lei 15/2002 [anexo] art. 78-A n.º 1 (vigor 2015-12-01). Before suing, an author who does not know, wholly or partly, the identity and residence of the interested third parties may
ask the Administration for a certificate with those data. -/
def podeRequererCertidao78A (conheceTodos antesDaPropositura : Bool) : Bool := !conheceTodos && antesDaPropositura

/-- What the petition must then contain. -/
inductive Conteudo78A
  | provaDoRequerimento
  | identificacaoDosConhecidos
  | pedidoDeIntimacaoJudicial
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 78-A n.º 2 (vigor 2015-12-01). If the certificate asked for is not issued within the legal period, the petition must prove the request, identify the third parties
known, and ask the court to order the defendant to supply the rest. -/
def peticao78A (requerida passadaNoPrazoLegal : Bool) : List Conteudo78A :=
  if requerida && !passadaNoPrazoLegal then [.provaDoRequerimento, .identificacaoDosConhecidos, .pedidoDeIntimacaoJudicial]
  else []

/-- Source: Lei 15/2002 [anexo] art. 78-A n.º 2 (vigor 2015-12-01). The defendant has five days to supply the missing identities and residences, here counted from the notification of the order. -/
def fimFornecimento78A (C : Cal) (urg : Bool) (intimacao : Nat) : Nat := termo C urg intimacao 5

/-- Source: Lei 15/2002 [anexo] art. 78-A n.º 3 (vigor 2015-12-01). Not complying with the order in time, without adequate justification, leads to a compulsory pecuniary penalty (art. 169), without prejudice to liability
under art. 159. -/
def sancaoCompulsoria78A (C : Cal) (urg : Bool) (intimacao : Nat) (fornecimento : Option Nat) (justificacaoAdequada : Bool) : Bool :=
  !praticadoAte fornecimento (fimFornecimento78A C urg intimacao) && !justificacaoAdequada

/-- Source: Lei 15/2002 [anexo] art. 81 n.ºs 1 e 2 (vigor 2015-12-01). The secretariat serves the defendants of its own motion; the judge may order urgent service (`true`) if the author asks and the judge
finds it justified. -/
def citacaoUrgente81 (requeridaPeloAutor juizConsideraJustificado : Bool) : Bool := requeridaPeloAutor && juizConsideraJustificado

/-- Source: Lei 15/2002 [anexo] art. 81 n.º 3 (vigor 2015-12-01). In a challenge to a norm, a notice of the action is published by the means used to publicise the norm, and interested third parties may intervene until the end of
the pleadings. -/
def intervencaoAdmitida81 (impugnacaoDeNorma : Bool) (fimDosArticulados t : Nat) : Bool := impugnacaoDeNorma && decide (t ≤ fimDosArticulados)

/-- Source: Lei 15/2002 [anexo] art. 81 n.º 5 (vigor 2015-12-01). Service by public notice is allowed, at the judge's discretion, only with more than 10 interested third parties. -/
def podeCitarPorAnuncio81 (contrainteressados : Nat) : Bool := decide (10 < contrainteressados)

/-- Where the notice of art. 81 n.º 5 is published. -/
inductive Anuncio81
  | meioUsadoParaOActo
  | doisJornaisDiariosNacionais
  | doisJornaisDiariosLocais
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 81 n.º 6 (vigor 2015-12-01). When an administrative act is challenged: the means and place used to publicise the act or, if it was not published, two daily newspapers, national or local
according to the scope of the matter. Other means may be added. -/
def anuncio81 (actoPublicado ambitoNacional : Bool) : Anuncio81 :=
  if actoPublicado then .meioUsadoParaOActo
  else if ambitoNacional then .doisJornaisDiariosNacionais else .doisJornaisDiariosLocais

/-- Source: Lei 15/2002 [anexo] art. 81 n.ºs 5 e 7 (vigor 2015-12-01). With service by notice, only those who come forward within 15 days of it are served to contest, within the period of art. 82. -/
def citadoParaContestar81 (C : Cal) (urg : Bool) (anuncio : Nat) (constituicao : Option Nat) : Bool :=
  praticadoAte constituicao (termo C urg anuncio 15)

/-! ## Art. 82 — period to contest -/

/-- Source: Lei 15/2002 [anexo] art. 82 n.ºs 1 e 2 (vigor 2026-12-01). Last day to contest: 30 days from service, after the dilação `dil` if there is one. If, by a mistake in the petition in the case of art. 78 n.º 4, another
body was served (`orgaoErrado`), the defendant entity has 15 days more to contest and to send the administrative file. -/
def fimContestacao82 (C : Cal) (urg : Bool) (citacao dil : Nat) (orgaoErrado : Bool) : Nat :=
  termo C urg citacao (dil + (30 + if orgaoErrado then 15 else 0))

/-- Source: Lei 15/2002 [anexo] art. 82 n.º 2 (vigor 2026-12-01). The body served by mistake must at once inform the one that should have been served. -/
def deveDarConhecimento82 (citadoEmVezDoAutorDoActo erroNaPeticao : Bool) : Bool := citadoEmVezDoAutorDoActo && erroNaPeticao

/-- Source: Lei 15/2002 [anexo] art. 82 n.º 3 (vigor 2026-12-01). An interested third party who could not consult the administrative file in time and told the judge may also contest within 15 days of being notified that the file was joined
(`juncao`). -/
def contestaContrainteressado82 (C : Cal) (urg : Bool) (citacao dil : Nat) (semConsultaComunicada : Bool)
    (juncao : Option Nat) (t : Nat) : Bool :=
  decide (t ≤ fimContestacao82 C urg citacao dil false) ||
    (semConsultaComunicada && match juncao with
      | some j => decide (t ≤ termo C urg j 15)
      | none => false)

/-- Source: Lei 15/2002 [anexo] art. 82 n.º 4 (vigor 2026-12-01). Extra days for the Ministério Público: on a reasoned request, up to 30, if it lacks information it cannot get in time or awaits the answer of a higher instance. -/
def prorrogacaoMP82 (pedidoFundamentado faltaInformacao aguardaResposta : Bool) (dias : Nat) : Nat :=
  if pedidoFundamentado && (faltaInformacao || aguardaResposta) then min dias 30 else 0

/-- Source: Lei 15/2002 [anexo] art. 82 n.ºs 1 e 4 (vigor 2026-12-01). Last day for the Ministério Público to contest, with `extra` more days under n.º 4. -/
def fimContestacaoMP82 (C : Cal) (urg : Bool) (citacao dil : Nat)
    (pedidoFundamentado faltaInformacao aguardaResposta : Bool) (extra : Nat) : Nat :=
  termo C urg citacao (dil + (30 + prorrogacaoMP82 pedidoFundamentado faltaInformacao aguardaResposta extra))

/-- Art. 82 n.º 3 helps only when the file is joined in the second half of the 30 days or later: if the notification
comes by the 15th day, the special 15 days end no later than the ordinary period, whatever the calendar. Read as
a replacement of that period, the paragraph would then cut the time of the person it protects. -/
theorem art82_3_inutil_na_primeira_metade (C : Cal) (urg : Bool) (citacao dil j : Nat)
    (h : j ≤ conta C urg citacao (dil + 15)) :
    termo C urg j 15 ≤ fimContestacao82 C urg citacao dil false := by
  unfold fimContestacao82
  rw [termo_eq, termo_eq]
  apply roll_mono
  refine Nat.le_trans (conta_mono C urg h (Nat.le_refl 15)) ?_
  have e : dil + (30 + if (false : Bool) = true then 15 else 0) = (dil + 15) + 15 := by simp [Nat.add_assoc]
  rw [e]
  unfold conta
  cases urg
  · simp [addC_add]
  · simp; omega

/-! ## Arts. 85 and 85-A — Ministério Público, réplica and tréplica -/

/-- Source: Lei 15/2002 [anexo] art. 85 n.º 1 (vigor 2019-11-16). On service of the defendants, the petition and its documents go to the Ministério Público, unless it is the author or represents a party. -/
def remessaAoMP85 (mpAutor mpRepresentaParte : Bool) : Bool := !(mpAutor || mpRepresentaParte)

/-- What the Ministério Público may do under art. 85 n.ºs 2 and 3. -/
inductive Intervencao85
  /-- n.º 2: opinion on the merits; `interesse`: in defence of fundamental rights, specially relevant public interests or the values of art. 9 n.º 2. -/
  | merito (interesse : Bool)
  /-- n.º 3: grounds of invalidity not raised in the petition. -/
  | novasCausasDeInvalidade
  /-- n.º 3, final part: request of evidence for those grounds. -/
  | diligenciasInstrutorias
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 85 n.ºs 2 e 3 (vigor 2019-11-16). Opinions on the merits need one of the listed interests; new grounds and evidence need a case that challenges an act or norm. -/
def intervencaoAdmitida85 (processoImpugnatorio : Bool) : Intervencao85 → Bool
  | .merito i => i
  | .novasCausasDeInvalidade | .diligenciasInstrutorias => processoImpugnatorio

/-- Source: Lei 15/2002 [anexo] art. 85 n.º 4 (vigor 2019-11-16). Last day for those powers: 30 days from the notification that the administrative file was joined or, if it was not, from the filing of the last contestação. `none`: the text
gives no starting event. -/
def fimIntervencao85 (C : Cal) (urg : Bool) (notificacaoDaJuncao ultimaContestacao : Option Nat) : Option Nat :=
  (notificacaoDaJuncao <|> ultimaContestacao).map fun s => termo C urg s 30

/-- Finding. Art. 85 n.º 4: the window of the Ministério Público has no starting event exactly when no file is joined and
no contestação is filed. -/
theorem art85_4_sem_inicio_iff (C : Cal) (urg : Bool) (pa uc : Option Nat) :
    fimIntervencao85 C urg pa uc = none ↔ pa = none ∧ uc = none := by
  cases pa <;> cases uc <;> simp [fimIntervencao85]

/-- How the Ministério Público is called after asking for evidence. -/
inductive Notificacao85
  /-- a) to take part in the evidence at the final hearing. -/
  | intervirNaAudiencia
  /-- b) to submit its views within the period of art. 91-A, ending on this day. -/
  | pronunciarSeAte (fim : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 85 n.º 5 (vigor 2019-11-16). When evidence was requested under the final part of n.º 3: called to the final hearing if it is to be taken there (art. 91 n.º 1), otherwise notified to submit its
views within the 20 days of art. 91-A. -/
def notificacao85 (C : Cal) (urg emAudienciaFinal : Bool) (notificacao : Nat) : Notificacao85 :=
  if emAudienciaFinal then .intervirNaAudiencia else .pronunciarSeAte (termo C urg notificacao 20)

/-- What a réplica answers. -/
inductive Materia85A
  /-- exceptions raised in the contestação. -/
  | excepcoesDaContestacao
  /-- peremptory exceptions raised by the Ministério Público under art. 85. -/
  | excepcoesPeremptoriasDoMP
  /-- the whole defence against a counterclaim. -/
  | defesaNaReconvencao
  /-- in an action for a negative declaration: the constitutive facts alleged by the defendant, and impeding or extinguishing facts. -/
  | apreciacaoNegativa
  /-- a counterclaim against the counterclaim. -/
  | novaReconvencao
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 85-A n.ºs 1 e 2 (vigor 1900-01-01). When the author may file a réplica; a new counterclaim is never allowed. -/
def replicaAdmitida85A (accaoDeSimplesApreciacaoNegativa : Bool) : Materia85A → Bool
  | .excepcoesDaContestacao | .excepcoesPeremptoriasDoMP | .defesaNaReconvencao => true
  | .apreciacaoNegativa => accaoDeSimplesApreciacaoNegativa
  | .novaReconvencao | .outra => false

/-- Source: Lei 15/2002 [anexo] art. 85-A n.º 3 (vigor 1900-01-01). Last day of the réplica, from the day the filing of the contestação is or counts as notified: 20 days to answer exceptions, 30 to answer a counterclaim. For the réplica of n.º 2 no
period is given and the general 10 days of art. 29 n.º 1 are used. -/
def fimReplica85A (C : Cal) (urg : Bool) (notificacaoDaContestacao : Nat) : Materia85A → Option Nat
  | .excepcoesDaContestacao | .excepcoesPeremptoriasDoMP => some (termo C urg notificacaoDaContestacao 20)
  | .defesaNaReconvencao => some (termo C urg notificacaoDaContestacao 30)
  | .apreciacaoNegativa => some (termo C urg notificacaoDaContestacao 10)
  | .novaReconvencao | .outra => none

/-- Source: Lei 15/2002 [anexo] art. 85-A n.º 6 (vigor 1900-01-01). A tréplica is allowed only for the defendant to answer exceptions raised in the réplica about the counterclaim, within 20 days of the notification of the réplica. -/
def treplicaAdmitida85A (C : Cal) (urg excepcoesNaReplicaQuantoAReconvencao : Bool) (notificacaoDaReplica t : Nat) : Bool :=
  excepcoesNaReplicaQuantoAReconvencao && decide (t ≤ termo C urg notificacaoDaReplica 20)

/-- Finding. Arts. 85 n.º 4 and 85-A n.º 3: if the contestação was notified by the day that starts the window of the
Ministério Público, that window never closes before the period of the réplica to its exceptions. -/
theorem art85A_mp_depois_da_replica (C : Cal) (urg : Bool) (notif inicioMP : Nat) (h : notif ≤ inicioMP) :
    ∃ r m, fimReplica85A C urg notif .excepcoesPeremptoriasDoMP = some r ∧
      fimIntervencao85 C urg (some inicioMP) none = some m ∧ r ≤ m :=
  ⟨_, _, rfl, rfl, termo_mono C urg h (by decide)⟩

/-- Finding. Last contestação filed and notified on 2 February 2026, no administrative file joined, national calendar: the
réplica period ends on 23 February, and the Ministério Público may still raise a peremptory exception until 4 March. -/
theorem art85A_replica_ao_mp_expirada :
    let s := toDays ⟨2026, 2, 2⟩
    fimReplica85A pt false s .excepcoesPeremptoriasDoMP = some (toDays ⟨2026, 2, 23⟩) ∧
      fimIntervencao85 pt false none (some s) = some (toDays ⟨2026, 3, 4⟩) := by decide +kernel

/-! ## Art. 86 — supervening facts -/

/-- A fact that a party wants to add. -/
structure Facto86 where
  /-- constitutive, modifying or extinguishing. -/
  constitutivoModificativoOuExtintivo : Bool
  ocorrencia : Nat
  conhecimento : Nat
  /-- proof that the fact became known only later. -/
  provaDaSuperveniencia : Bool

/-- Source: Lei 15/2002 [anexo] art. 86 n.º 2 (vigor 1900-01-01). A fact is supervening if it happened after the end of the periods of the preceding articles, or if it happened before but the party learned of it only after them,
which must then be proved. -/
def superveniente86 (f : Facto86) (termoDosPrazos : Nat) : Bool :=
  decide (termoDosPrazos < f.ocorrencia) || (decide (termoDosPrazos < f.conhecimento) && f.provaDaSuperveniencia)

/-- Source: Lei 15/2002 [anexo] art. 86 n.ºs 1 e 3 (vigor 1900-01-01). The party that benefits may plead the fact until the close of the discussion; if the pleading rests on items joined to the case that were unknown or out of reach, it must come within 10
days of the notification that they were joined. -/
def articuladoAdmitido86 (C : Cal) (urg : Bool) (f : Facto86) (termoDosPrazos encerramento : Nat)
    (aproveitaAParte : Bool) (juncaoDeElementosDesconhecidos : Option Nat) (t : Nat) : Bool :=
  f.constitutivoModificativoOuExtintivo && superveniente86 f termoDosPrazos && aproveitaAParte &&
    decide (t ≤ encerramento) &&
    (match juncaoDeElementosDesconhecidos with
      | some n => decide (t ≤ termo C urg n 10)
      | none => true)

/-- Source: Lei 15/2002 [anexo] art. 86 n.º 4 (vigor 1900-01-01). The other parties have 10 days from the notification by the secretariat to answer. -/
def fimResposta86 (C : Cal) (urg : Bool) (notificacao : Nat) : Nat := termo C urg notificacao 10

/-- Source: Lei 15/2002 [anexo] art. 86 n.º 5 (vigor 1900-01-01). Evidence must come with the pleading or the answer; facts pleaded enter the themes of proof if relevant to the decision. -/
def provaAdmitida86 (oferecidaComArticuladoOuResposta : Bool) : Bool := oferecidaComArticuladoOuResposta

/-- Source: Lei 15/2002 [anexo] art. 86 n.º 5 (vigor 1900-01-01). The facts pleaded that matter to the decision are included in the themes of proof. -/
def temasDaProva86 {α : Type} (interessaADecisao : α → Bool) (factosArticulados : List α) : List α := factosArticulados.filter interessaADecisao

/-! ## Arts. 87 and 87-A — pre-saneador order and preliminary hearing -/

/-- Aims of the pre-saneador order. -/
inductive Fim87
  | suprirExcepcoesDilatorias
  | aperfeicoarArticulados
  | juntarDocumentos
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 87 n.ºs 1, 2 e 3 (vigor 2015-12-01). Contents of the order once the pleadings are over: a) curable dilatory exceptions; b) irregular or insufficient pleadings, the parties being invited to correct them within a period set by the
judge; c) documents needed to rule on exceptions or on the merits in the saneador. Empty: no order is needed. -/
def despacho87 (excepcaoSuprivel articuladoIrregularOuInsuficiente faltamDocumentos : Bool) : List Fim87 :=
  (if excepcaoSuprivel then [.suprirExcepcoesDilatorias] else []) ++
  (if articuladoIrregularOuInsuficiente then [.aperfeicoarArticulados] else []) ++
  (if faltamDocumentos then [.juntarDocumentos] else [])

/-- Source: Lei 15/2002 [anexo] art. 87 n.º 5 (vigor 2015-12-01). Limits of a change in the facts: never a different legal relation; for the author, within the claim and the cause of action; for the defendant, within the limits of art. 83. -/
def alteracaoAdmitida87 (peloAutor relacaoJuridicaDiversa dentroDoPedidoECausaDePedir dentroDosLimitesDoArt83 : Bool) : Bool :=
  !relacaoJuridicaDiversa && (if peloAutor then dentroDoPedidoECausaDePedir else dentroDosLimitesDoArt83)

/-- Source: Lei 15/2002 [anexo] art. 87 n.º 6 (vigor 2015-12-01). The invitation to correct pleadings cannot be appealed; for other orders the general rules decide. -/
def recorrivel87 (despachoDeConvite recorrivelGeral : Bool) : Bool := !despachoDeConvite && recorrivelGeral

/-- What remained uncorrected after the order. -/
inductive Falta87
  | excepcaoDilatoria
  | peticaoInicial
  | outroArticulado
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 87 n.º 7 (vigor 2015-12-01). The defendant is absolved from the instance if a dilatory exception is not cured, or a defect of the petition is not corrected, within the period set (`fimFixado`). Defects of other pleadings do not have this effect. -/
def absolvicao87 (f : Falta87) (fimFixado : Nat) (correccao : Option Nat) : Bool :=
  f != .outroArticulado && !praticadoAte correccao fimFixado

/-- Source: Lei 15/2002 [anexo] art. 87 n.º 8 (vigor 2015-12-01). If the dismissal came without a prior pre-saneador order although the exceptions or irregularities could be cured, a new petition that follows the missing requirements, filed within 15 days of the notification of the
decision, counts for timeliness as filed on the date of the first. -/
def dataPeticao87_8 (C : Cal) (urg houveDespachoPrevio suprivel cumprePrescricoes : Bool) (notificacao primeira nova : Nat) : Nat :=
  dataEficaz (!houveDespachoPrevio && suprivel && cumprePrescricoes && decide (nova ≤ termo C urg notificacao 15)) primeira nova

/-- Arts. 4 n.º 7 and 12 n.º 4 against art. 87 n.º 8: a decision becomes final no earlier than it is notified, so the window after
an unlawful joinder (30 days from the final decision) never ends before the one for other curable defects. -/
theorem art87_8_prazo_mais_curto (C : Cal) (urg : Bool) (notificacao transito : Nat) (h : notificacao ≤ transito) :
    termo C urg notificacao 15 ≤ termo C urg transito 30 := termo_mono C urg h (by decide)

/-- Aims of the preliminary hearing, alíneas a) to g) of art. 87-A n.º 1. -/
inductive Fim87A
  /-- a) attempt at conciliation (art. 87-C). -/
  | conciliacao
  /-- b) discussion of fact and law, when the judge intends to decide the merits at once, wholly or partly. -/
  | discussaoParaDecisaoDeMerito
  /-- c) define the terms of the dispute and cure insufficient statements of fact. -/
  | delimitacaoDoLitigio
  /-- d) saneador order (art. 88 n.º 1). -/
  | despachoSaneador
  /-- e) formal adaptation, simplification or speeding up of the case. -/
  | adequacaoFormal
  /-- f) object of the dispute, themes of proof and complaints about them. -/
  | objectoETemasDaProva
  /-- g) programme, sessions and dates of the final hearing. -/
  | programacaoDaAudienciaFinal
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 87-A n.º 1 (vigor 1900-01-01). The hearing is called for one or more of the aims a) to g), unless art. 87-B excludes it or the judge dispenses with it under that article. -/
def convocada87A (fins : List Fim87A) (afastadaPeloArt87B : Bool) : Bool := !fins.isEmpty && !afastadaPeloArt87B

/-- Source: Lei 15/2002 [anexo] art. 87-A n.º 1 (vigor 1900-01-01). The hearing takes place on one of the 30 days that follow the end of the steps of art. 87, if there were any (`conclusao`). -/
def diaValido87A (C : Cal) (urg : Bool) (conclusao dia : Nat) : Bool :=
  decide (conclusao < dia) && decide (dia ≤ termo C urg conclusao 30)

/-- Source: Lei 15/2002 [anexo] art. 87-A n.º 4 (vigor 1900-01-01). The absence of the parties or of their lawyers is never a reason to postpone; whether another reason is good is an input. -/
def adiamento87A (_faltaDePartesOuMandatarios outroMotivoValido : Bool) : Bool := outroMotivoValido

/-- Source: Lei 15/2002 [anexo] art. 87-A n.º 6 (vigor 1900-01-01). Requests for evidence may be changed at the preliminary hearing. -/
def alteracaoDeProvaAdmitida87A (naAudienciaPrevia admitidaPorOutraRegra : Bool) : Bool := naAudienciaPrevia || admitidaPorOutraRegra

end Law.Acts.Lei_15_2002.P001
