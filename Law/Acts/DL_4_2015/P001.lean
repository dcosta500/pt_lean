import Law.Common
import Law.Prazos.Counting
import Law.Processo.Administrativo

/-!
# DL 4/2015: transitional rules of the decree and Código do Procedimento Administrativo (CPA), first batch

## Articles formalized
Decree ([decreto]): 3 (necessary administrative appeals in older laws), 5 (guide of good practice), 8 (application in
time; with art. 6, which depends on it), 9 (entry into force).
Code ([anexo]): 13 (duty to decide), 21, 24 to 27, 32 and 33 (collegial bodies: president, meetings, agenda, majority,
tie), 38 (preliminary questions), 52 (conflicts), 62 (electronic one-stop shop), 69 and 75 (impediments, escusa and
suspeição), 79 and 81 (procedural conferences), 82 and 84 (information and certificates), 101 (public consultation),
103 (where to file), 112 (forms of notification).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). Procedural periods are counted by CPA 87 with `Law.Prazos.cpaEnd` (event day
  excluded, Saturdays, Sundays and holidays not counted, transfer to the next open day), for any calendar `C`.
* Minimum notice before a meeting, and windows for its date, are not clearly "prazos" of CPA 87. The counting is the
  parameter `Contagem` (`uteis`, CPA 87 c), or `corridos`). For "48 horas" the parameter is `Leitura48`: 48 hours by the
  clock, or the two days of CPA 87 e). `leituras48` shows that neither reading is stricter than the other.
  The two days are counted back from the meeting: there must be two working days from the day of the
  notice, which counts, to the eve of the meeting. The five days of arts. 25 n.º 1 and 79 n.º 3 are
  counted back in the same way.
* Periods in months or years end on the corresponding day (`Law.Prazos.addMonths`).
* The periods of arts. 5 n.º 1 and 8 n.º 2 of the decree are for an act of the Government, outside
  any procedure: an end on a Sunday or a holiday passes to the first working day (CC arts. 279 e)
  and 296). There a Saturday counts as a working day (`ccEnd`), unlike in the rest of the module. In
  the other reading (`ccEndR2`) the end passes to a day from Monday to Friday.
* CPA 80 n.º 3: a compulsory public hearing held while the conference runs suspends the period of
  81 n.º 1. `prazoConferencia` and `fimConferencia` give the last day without that suspension.
* Facts left to judgment ("circunstâncias excecionais", "graves prejuízos", "justo impedimento") are `Bool` inputs.
* Where an article does not say when a period starts (52 n.º 2, 75 n.º 2, 79 n.ºs 6 and 7, 81 n.º 1, 82 n.º 3, 84 n.º 3)
  the docstring gives the reading, and the starting day is an argument.
* Art. 9 of the decree, "90 dias após a sua publicação": read as the 90th day, 2015-04-07, the date on which the DRE data
  dates the revocation of the former code (DL 442/1991). `entradaDecorridos` is the reading "after 90 full days".
* CPA 32 and 33 are modelled for a proposal voted for or against; whoever is present and votes neither way
  (abstention, blank vote) is the difference. A tie is an equal number of votes for and against. A qualified majority is
  given as the number of votes that the special rule requires, and neither article gives a sequence when it fails.
* CPA 32 n.º 2 and 33 n.º 2 both say "se [a mesma situação] se mantiver". Read literally, each counts only its own
  failure, so a meeting that alternates between a tie in a secret ballot and a vote without absolute majority is never
  sent to the next meeting (`alternancia_sem_fim`). If any second failure is enough, the problem disappears.
* CPA 13 n.º 2: "há menos de dois anos, contados da data da apresentação do requerimento" is request date < act + 24
  months. It lifts the duty to decide, not the general duty to answer of n.º 1.
* CPA 103 n.º 5 gives diplomatic missions no period to forward a request; the residual 10 days of CPA 86 n.º 1 are applied.

## Findings
* `sem_diploma_176_nunca` (depends on a fact that the DB does not show: whether the diploma exists):
  art. 8 n.º 2 of the decree makes CPA 176 n.º 1 (coercive enforcement only "nos casos e segundo as
  formas e termos expressamente previstos na lei") depend on a diploma "a aprovar no prazo de 60
  dias", and art. 6 keeps art. 149 n.º 2 of the 1991 code in force until then. Nothing follows from
  missing the 60 days: while there is no diploma, the temporary rule goes on. The theorem only
  restates the definitions; the point is in the text. Once the diploma is in force, each day of a
  procedure to which the Code applies (hypothesis `h`) has only one of the two rules, art. 149
  n.º 2 before and CPA 176 n.º 1 from then on (`transicao_176_sem_lacuna`).
  No such diploma was found in the DRE data (snapshot 2026-12-09; text search, so not a proof of
  absence).
* `empate_vale_mais_que_vantagem` (depends on the reading): CPA 32 n.º 2 ("e esta não se forme, nem
  se verifique empate") and 33 n.º 1. In an open vote, with the president in favour and enough
  abstentions, c + 1 votes for against c is not a decision (new vote, then adjournment), but c
  against c is: the president's casting vote carries the proposal. One supporter fewer helps the
  proposal. Depends on counting the absolute majority of 32 n.º 1 over all the members present;
  counted over the votes cast, the effect disappears (`vantagem_aprova_nos_votos_expressos`).
  Depends also on reading "empate" as equal votes for and against, whatever the abstentions, and on
  the body being one that may abstain (CPA 30 only forbids it for consultative functions).

## Readings noted (no defect claimed)
* CPA 75 n.º 3 applies arts. 71 and 72 only "sendo reconhecida procedência ao pedido", while the suspension of art. 71 n.º 1
  lasts "até à decisão do incidente" and is triggered by the communication or request of art. 70 (impediments), not by a
  request for escusa or suspeição. Whether the official is suspended while such a request is pending is therefore not
  settled by arts. 73 to 75. This is only a reading of the cross-reference (an analogy from art. 71 n.º 1 closes it), and
  it is not modelled: a theorem about it would only restate the definition.

## Left out
CPA 21 n.ºs 2 and 4 (general functions and standing of the president), 62 n.ºs 2 and 4 (duties of electronic service),
79 n.ºs 4, 5 and 8 and 81 n.ºs 3 and 4 (form of meetings, delegation, minutes), 112 n.º 4 as to which newspaper, and
the content of the special rules referred to. Decree art. 3 n.º 4 (revocation of incompatible rules) is reflected in
n.ºs 2 and 3 prevailing over the older law.
-/

namespace Law.Acts.DL_4_2015.P001

open Law.Prazos (Cal addC addMonths cpaEnd next addC_ge addC_mono_s addC_mono_k addC_add roll_mono roll_ge)
open Law.Prazos (Adequate addC_lt addC_hit firstFrom_le_of W)

/-- How days are counted when the article does not make clear that CPA 87 applies. -/
inductive Contagem
  /-- Saturdays, Sundays and holidays do not count. -/
  | uteis
  /-- Every day counts. -/
  | corridos
  deriving DecidableEq

/-- The `n`-th counted day after `s`. -/
def apos (C : Cal) : Contagem → Nat → Nat → Nat
  | .uteis, s, n => addC C.biz s n
  | .corridos, s, n => s + n

theorem apos_ge (C : Cal) (ct : Contagem) (s n : Nat) : s + n ≤ apos C ct s n := by
  cases ct
  · exact addC_ge _ _ _
  · exact Nat.le_refl _

/-- Last day of a procedural period of `n` days counted from the event day `s` (CPA 87, not more than six months). -/
def prazo (C : Cal) (s n : Nat) : Nat := cpaEnd C false s n

/-- Two readings of "48 horas". Instants are in hours; the day of instant `h` is `h / 24`. -/
inductive Leitura48
  /-- 48 hours by the clock. -/
  | relogio
  /-- The two days of CPA 87 e): working days (87 c)), counted back from the day of the meeting,
  which does not count (87 b)). -/
  | doisDias
  deriving DecidableEq

/-- At least "48 horas" between the notice and the meeting (instants in hours). As two days, there
are at least two working days from the day of the notice to the eve of the meeting: «com uma
antecedência mínima de 48 horas sobre a data da reunião».

Source: DL 4/2015 [anexo] art. 87 b), c), e) (vigor 1900-01-01), counted back. -/
def antecedencia48 (C : Cal) : Leitura48 → Nat → Nat → Bool
  | .relogio, aviso, reuniao => decide (aviso + 48 ≤ reuniao)
  | .doisDias, aviso, reuniao => decide (addC C.biz (aviso / 24 - 1) 2 < reuniao / 24)

/-- Neither reading of "48 horas" implies the other. Notice on Monday 14 Dec 2026 at 18h for Wednesday at 9h: good
under CPA 87 e), 39 hours by the clock. Notice on Friday 11 Dec 2026 at 18h for Sunday at 18h: 48
hours, one working day. -/
theorem leituras48 :
    let seg := (Date.toDays ⟨2026, 12, 14⟩) * 24 + 18
    let sex := (Date.toDays ⟨2026, 12, 11⟩) * 24 + 18
    antecedencia48 Law.Prazos.pt .doisDias seg (seg + 39) = true ∧
    antecedencia48 Law.Prazos.pt .relogio seg (seg + 39) = false ∧
    antecedencia48 Law.Prazos.pt .doisDias sex (sex + 48) = false ∧
    antecedencia48 Law.Prazos.pt .relogio sex (sex + 48) = true := by decide +kernel

/-- Notice on Sunday 15 March 2026 for Tuesday the 17th: only Monday is a working day before the
meeting, so the two days are missing. For Wednesday the 18th they are there. -/
example :
    let domingo := Date.toDays ⟨2026, 3, 15⟩ * 24 + 12
    antecedencia48 Law.Prazos.pt .doisDias domingo (domingo + 48) = false ∧
    antecedencia48 Law.Prazos.pt .doisDias domingo (domingo + 72) = true := by decide +kernel

/-! ## Decree, art. 9 — entry into force -/

/-- Date of the Diário da República in which DL 4/2015 was published. -/
def publicacao : Date := ⟨2015, 1, 7⟩

/-- Source: DL 4/2015 [decreto] art. 9 (vigor 1900-01-01). The decree enters into force 90 days after its publication:
the 90th day, the day of publication not being counted. -/
def entradaEmVigor (pub : Date) : Date := pub.addDays 90

/-- The other reading of "90 dias após": the day after 90 full days have gone by. -/
def entradaDecorridos (pub : Date) : Date := pub.addDays 91

/-- 7 April 2015 (the day on which the DRE data ends the 1991 code), or 8 April under the other reading. -/
theorem entrada_data :
    entradaEmVigor publicacao = ⟨2015, 4, 7⟩ ∧ entradaDecorridos publicacao = ⟨2015, 4, 8⟩ := by decide +kernel

/-! ## Decree, art. 3 — necessary administrative appeals in laws older than the decree -/

/-- The expressions used by the law that provides for the appeal. -/
structure Expressoes where
  /-- a) the appeal is "necessária". -/
  necessaria : Bool
  /-- b) there "existe sempre" reclamação or recurso. -/
  existeSempre : Bool
  /-- c) its use "suspende" or "tem efeito suspensivo" on the effects of the act. -/
  suspende : Bool

/-- Source: DL 4/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01). An administrative appeal existing when the decree enters
into force is necessary (a condition for going to court) only if its law uses one of the three expressions. -/
def necessariaAntiga (e : Expressoes) : Bool := e.necessaria || e.existeSempre || e.suspende

/-- Source: DL 4/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Period for using a necessary appeal: 10 days is the
minimum, and it replaces any shorter period of the legislation existing at the entry into force. `prazoLei` is the
number of days fixed by that legislation. -/
def prazoNecessariaAntiga (prazoLei : Nat) : Nat := if prazoLei < 10 then 10 else prazoLei

/-- Source: DL 4/2015 [decreto] art. 3 n.ºs 3 and 4 (vigor 1900-01-01). A necessary appeal of the existing legislation
always suspends the act, whatever that legislation says (`leiDizSuspensiva` has no effect: incompatible rules are
revoked). For an appeal that is not necessary art. 3 decides nothing (`none`). -/
def suspendeAntiga (e : Expressoes) (_leiDizSuspensiva : Option Bool) : Option Bool :=
  if necessariaAntiga e then some true else none

/-- CPA 185 n.º 2, the rule for new laws: facultative unless the law calls the appeal necessary. -/
def necessariaCodigo (e : Expressoes) : Bool := e.necessaria

/-- The transitional test is wider than the one of the Code exactly for older laws that say only "existe sempre" or
"suspende": there the appeal is necessary, while the same words in a new law would leave it facultative. -/
theorem antiga_mais_ampla (e : Expressoes) :
    (necessariaAntiga e = true ∧ necessariaCodigo e = false) ↔
      e.necessaria = false ∧ (e.existeSempre = true ∨ e.suspende = true) := by
  obtain ⟨a, b, c⟩ := e
  cases a <;> cases b <;> cases c <;> simp [necessariaAntiga, necessariaCodigo]

/-! ## Decree, art. 5 — guide of good administrative practice -/

/-- Source: DL 4/2015 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Last day for the Government to
approve the guide: one year from the entry into force.

Source: DL 47344/1966 [anexo] arts. 279 c) and e) and 296 (vigor 1900-01-01). -/
def prazoGuia (C : Cal) (entrada : Date) : Nat :=
  Law.Prazos.roll (Law.Prazos.ccOpen C) (addMonths entrada 12).toDays

/-- Source: DL 4/2015 [decreto] art. 5 n.ºs 1 and 2 (vigor 1900-01-01). By day `hoje`, has the
Government missed the deadline? Yes if the year has ended without a guide approved within it, by
resolution of the Council of Ministers, as guidance (not binding) that states standards of conduct.
A later approval does not undo the delay. The article attaches no consequence to it. -/
def prazoGuiaIncumprido (C : Cal) (entrada hoje : Date) (aprovacao : Option Date)
    (porResolucaoCM orientador enunciaPadroes : Bool) : Bool :=
  match aprovacao with
  | some a =>
      !(decide (a.toDays ≤ prazoGuia C entrada) && porResolucaoCM && orientador &&
        enunciaPadroes) && decide (prazoGuia C entrada < hoje.toDays)
  | none => decide (prazoGuia C entrada < hoje.toDays)

/-! ## Decree, arts. 6 and 8 — application in time -/

/-- Source: DL 4/2015 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Articles of the Code that also apply to pending procedures:
parts I and II (arts. 1 to 52), part III, title I, chapter III (arts. 77 to 81) and part IV (arts. 135 to 202). -/
def aplicacaoImediata (artigo : Nat) : Bool :=
  (decide (1 ≤ artigo) && decide (artigo ≤ 52)) || (decide (77 ≤ artigo) && decide (artigo ≤ 81)) ||
  (decide (135 ≤ artigo) && decide (artigo ≤ 202))

/-- Source: DL 4/2015 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Does the article of the Code apply to a procedure started
on `inicio` and closed on `fim` (`none`: not closed)? All of them if it started once the decree was in force (the day
of entry into force included); only those of `aplicacaoImediata` if it was pending on that day; none if already closed.
For CPA 176 n.º 1 see `aplica176n1`. -/
def aplicaCodigo (entrada : Date) (artigo : Nat) (inicio : Date) (fim : Option Date) : Bool :=
  decide (1 ≤ artigo) && decide (artigo ≤ 202) &&
  if entrada ≤ inicio then true
  else aplicacaoImediata artigo && match fim with
    | none => true
    | some f => decide (entrada ≤ f)

/-- Source: DL 4/2015 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Last day to approve the diploma on
the cases, forms and terms of coercive enforcement: 60 days from the entry into force (calendar
days: it is not a procedural period).

Source: DL 47344/1966 [anexo] arts. 279 b) and e) and 296 (vigor 1900-01-01). -/
def prazoDiplomaExecucao (C : Cal) (entrada : Date) : Nat := Law.Prazos.ccEnd C entrada.toDays 60

/-- With the real entry into force, 7 April 2015, no end has to pass: they are Thursday, 7 April
2016, and Saturday, 6 June 2015. -/
example :
    prazoGuia Law.Prazos.pt ⟨2015, 4, 7⟩ = Date.toDays ⟨2016, 4, 7⟩ ∧
    prazoDiplomaExecucao Law.Prazos.pt ⟨2015, 4, 7⟩ = Date.toDays ⟨2015, 6, 6⟩ := by
  decide +kernel

/-- An entry into force on 1 April 2015 would give 60 days that end on Sunday, 31 May, and pass to
Monday, 1 June. -/
example :
    prazoDiplomaExecucao Law.Prazos.pt ⟨2015, 4, 1⟩ = Date.toDays ⟨2015, 6, 1⟩ := by
  decide +kernel

/-- Source: DL 4/2015 [decreto] art. 8 n.ºs 1 and 2 (vigor 1900-01-01). CPA 176 n.º 1 applies on day `dia` to a procedure only
once that diploma is in force (`diploma`: its date of entry into force, `none` if there is none). -/
def aplica176n1 (entrada inicio : Date) (fim diploma : Option Date) (dia : Date) : Bool :=
  aplicaCodigo entrada 176 inicio fim && match diploma with
    | none => false
    | some d => decide (d ≤ dia)

/-- Source: DL 4/2015 [decreto] art. 6 (vigor 1900-01-01). Art. 149 n.º 2 of the code of 1991 (the Administration may enforce
its acts coercively in the forms of that code or allowed by law) stays in force until the diploma enters into force. -/
def mantem149n2 (diploma : Option Date) (dia : Date) : Bool :=
  match diploma with
  | none => true
  | some d => decide (dia < d)

/-- While there is no diploma, CPA 176 n.º 1 does not apply and art. 149 n.º 2 of the 1991 code goes
on: on any day, for any procedure, and however long ago the 60 days ended. This only restates the
definitions; what the point depends on is in the header. -/
theorem sem_diploma_176_nunca (entrada inicio dia : Date) (fim : Option Date) :
    aplica176n1 entrada inicio fim none dia = false ∧ mantem149n2 none dia = true := by
  simp [aplica176n1, mantem149n2]

/-- With the diploma, one and only one of the two rules governs each day of a procedure to which the Code applies. -/
theorem transicao_176_sem_lacuna (entrada inicio dia : Date) (fim diploma : Option Date)
    (h : aplicaCodigo entrada 176 inicio fim = true) :
    aplica176n1 entrada inicio fim diploma dia = !mantem149n2 diploma dia := by
  cases diploma with
  | none => simp [aplica176n1, mantem149n2]
  | some d =>
    have e : decide (d ≤ dia) = !decide (dia < d) := by
      show decide (d.key ≤ dia.key) = !decide (dia.key < d.key)
      by_cases hk : d.key ≤ dia.key
      · simp [hk, Nat.not_lt.2 hk]
      · simp [hk, Nat.lt_of_not_le hk]
    simp [aplica176n1, mantem149n2, h, e]

/-! ## CPA 13 — duty to decide -/

/-- An earlier administrative act put forward to refuse a new decision. -/
structure AtoAnterior where
  data : Date
  orgaoCompetente : Bool
  mesmoPedido : Bool
  mesmoParticular : Bool
  mesmosFundamentos : Bool

/-- Source: DL 4/2015 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Duty to answer ("dever de se pronunciar") on every matter
within the competence of the body that is put to it, including petitions and complaints in defence of the Constitution,
the laws or the public interest. -/
def deverPronuncia (competencia apresentado : Bool) : Bool := competencia && apresentado

/-- Source: DL 4/2015 [anexo] art. 13 n.º 2 (vigor 1900-01-01). There is no duty to decide when, less than two years before
the request was filed, the competent body performed an act on the same request by the same person on the same grounds. -/
def semDeverDecisao (requerimento : Date) (anterior : Option AtoAnterior) : Bool :=
  match anterior with
  | none => false
  | some a => a.orgaoCompetente && a.mesmoPedido && a.mesmoParticular && a.mesmosFundamentos &&
      decide (a.data ≤ requerimento) && decide (requerimento < addMonths a.data 24)

/-- Source: DL 4/2015 [anexo] art. 13 n.ºs 1 and 2 (vigor 1900-01-01). Duty to decide a request. -/
def deverDecisao (competencia : Bool) (requerimento : Date) (anterior : Option AtoAnterior) : Bool :=
  deverPronuncia competencia true && !semDeverDecisao requerimento anterior

/-- Source: DL 4/2015 [anexo] art. 13 n.º 3 (vigor 1900-01-01). The body may decide on something different from, or wider
than, what was asked only when the public interest so requires. -/
def podeDecidir (dentroDoPedido interessePublicoExige : Bool) : Bool := dentroDoPedido || interessePublicoExige

/-! ## CPA 21 — president and secretary -/

inductive Designacao21
  /-- Elected by the members of the body. -/
  | eleicaoPelosMembros
  /-- As the law says. -/
  | regraLegal
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 21 n.º 1 (vigor 1900-01-01). President and secretary are elected by the members, unless
the law provides otherwise. -/
def designacao21 (leiDispoeDiferente : Bool) : Designacao21 :=
  if leiDispoeDiferente then .regraLegal else .eleicaoPelosMembros

/-- Source: DL 4/2015 [anexo] art. 21 n.º 3 (vigor 1900-01-01). The president may suspend or close a meeting early in
exceptional circumstances, by a reasoned decision included in the minutes. -/
def podeEncerrar (circunstanciasExcecionais fundamentada incluidaNaAta : Bool) : Bool :=
  circunstanciasExcecionais && fundamentada && incluidaNaAta

/-- Source: DL 4/2015 [anexo] art. 21 n.º 3 (vigor 1900-01-01). That decision is revoked by an appeal lodged at once and
voted, in a non-tumultuous way, by two thirds of the members with the right to vote (of the body, not of those
present). -/
def revogaEncerramento (recursoImediato naoTumultuosa : Bool) (favor membrosComVoto : Nat) : Bool :=
  recursoImediato && naoTumultuosa && decide (2 * membrosComVoto ≤ 3 * favor)

/-- The appeal can succeed only if two thirds of all the voting members are present. -/
theorem revogacao_possivel_iff (presentes membros : Nat) :
    (∃ f, f ≤ presentes ∧ revogaEncerramento true true f membros = true) ↔ 2 * membros ≤ 3 * presentes := by
  simp only [revogaEncerramento, Bool.and_self, Bool.true_and, decide_eq_true_eq]
  constructor
  · rintro ⟨f, h1, h2⟩; omega
  · intro h; exact ⟨presentes, Nat.le_refl _, h⟩

/-- With the bare quorum of CPA 29 n.º 1 even a unanimous meeting cannot reverse the president, in every body with
5 voting members or with 7 or more. -/
theorem quorum_minimo_nao_revoga (m : Nat) :
    revogaEncerramento true true (Law.Processo.Administrativo.quorum1 m) m = false ↔ m = 5 ∨ 7 ≤ m := by
  simp only [revogaEncerramento, Law.Processo.Administrativo.quorum1, Bool.and_self, Bool.true_and, decide_eq_false_iff_not]
  omega

/-! ## CPA 24 — extraordinary meetings -/

/-- Source: DL 4/2015 [anexo] art. 24 n.º 2 (vigor 2020-11-17). The president must call the meeting when at least one third
of the "vogais" ask for it in writing and state the matter to be dealt with. -/
def obrigadoConvocar (solicitantes vogais : Nat) (porEscrito indicaAssunto : Bool) : Bool :=
  decide (0 < solicitantes) && decide (vogais ≤ 3 * solicitantes) && porEscrito && indicaAssunto

/-- Source: DL 4/2015 [anexo] art. 24 n.ºs 1 and 3 (vigor 2020-11-17). Is the date valid when the president calls the
meeting? On a request (`some p`, day of filing) it must fall on one of the 15 days after it; always with 48 hours'
notice. `aviso` and `reuniao` are instants in hours. -/
def dataValida (C : Cal) (ct : Contagem) (l : Leitura48) (pedido : Option Nat) (aviso reuniao : Nat) : Bool :=
  antecedencia48 C l aviso reuniao && match pedido with
    | none => true
    | some p => decide (p ≤ aviso / 24) && decide (p < reuniao / 24) && decide (reuniao / 24 ≤ apos C ct p 15)

/-- What the notice of the meeting contains. -/
structure Convocatoria where
  assuntosEspecificados : Bool
  local_ : Bool
  diaEHora : Bool
  meiosTelematicos : Bool

/-- Source: DL 4/2015 [anexo] art. 24 n.º 4 (vigor 2020-11-17). Required content: the matters (expressly and specifically),
place, day and time and, where applicable, the telematic means available to take part. -/
def convocatoriaCompleta (c : Convocatoria) (participacaoTelematica : Bool) : Bool :=
  c.assuntosEspecificados && c.local_ && c.diaEHora && (!participacaoTelematica || c.meiosTelematicos)

/-- Source: DL 4/2015 [anexo] art. 24 n.ºs 2, 5 and 6 (vigor 2020-11-17). If the president does not make the call that was
requested, those who asked may make it themselves, invoking that fact, with 48 hours' notice. The text neither says when the
president is in default nor repeats the 15-day window for this call. -/
def requerentesConvocam (C : Cal) (l : Leitura48) (obrigado presidenteNaoConvocou invocamCircunstancia : Bool)
    (aviso reuniao : Nat) : Bool :=
  obrigado && presidenteNaoConvocou && invocamCircunstancia && antecedencia48 C l aviso reuniao

inductive Divulgacao24
  /-- Sent to the e-mail addresses of all members. -/
  | enderecosEletronicos
  /-- Published in a national or local newspaper and in the places used for notification by edital. -/
  | jornalELocaisDeEstilo
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 24 n.º 5 (vigor 2020-11-17). How the requesters may send the call: by e-mail to all members,
but only when the addresses are registered under the statutes or rules of the body, "ou" by publication, which is always
open to them. -/
def divulgacaoAdmissivel (enderecosDeTodosRegistados : Bool) : Divulgacao24 → Bool
  | .enderecosEletronicos => enderecosDeTodosRegistados
  | .jornalELocaisDeEstilo => true

/-- After a request, a valid date is still available exactly while the second working day, counted
from the day of the notice, comes before the end of the 15-day window ("48 horas" read as two days,
either counting of the 15 days). -/
theorem ainda_ha_data_iff (C : Cal) (ct : Contagem) (p aviso : Nat) (h : p ≤ aviso / 24) :
    (∃ r, dataValida C ct .doisDias (some p) aviso r = true) ↔
      addC C.biz (aviso / 24 - 1) 2 < apos C ct p 15 := by
  simp only [dataValida, antecedencia48, Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · rintro ⟨r, h1, _, h3⟩; omega
  · intro hk
    have := apos_ge C ct p 15
    refine ⟨apos C ct p 15 * 24, ?_⟩
    rw [Nat.mul_div_cancel _ (by decide : 0 < 24)]
    exact ⟨hk, ⟨h, by omega⟩, Nat.le_refl _⟩

/-- Counting in working days, a notice sent up to the 13th working day after the request still has a
valid date, in a calendar with a working day in every window of `W` days. -/
theorem convocar_ate_13 (C : Cal) (hA : Adequate C.biz) (p aviso : Nat) (h : p ≤ aviso / 24)
    (h13 : aviso / 24 ≤ addC C.biz p 13) :
    ∃ r, dataValida C .uteis .doisDias (some p) aviso r = true := by
  rw [ainda_ha_data_iff C .uteis p aviso h]
  have hge := addC_ge C.biz p 13
  -- the first working day counted from the notice is at most the 13th after the request
  have h1 : addC C.biz (aviso / 24 - 1) 1 ≤ addC C.biz p 13 := by
    by_cases hw : aviso / 24 - 1 ≤ addC C.biz p 12
    · rw [show (13 : Nat) = 12 + 1 from rfl, addC_add]
      exact addC_mono_s C.biz hw 1
    · have hle := Law.Prazos.next_le C.biz (addC C.biz p 12)
      have hhit := addC_hit C.biz hA p 12
      rw [← Law.Prazos.addC_succ] at hle
      show Law.Prazos.firstFrom C.biz W (aviso / 24 - 1 + 1) ≤ addC C.biz p 13
      exact firstFrom_le_of C.biz W _ _ (by omega) hhit
  have h2 := addC_mono_s C.biz h1 1
  rw [← addC_add, ← addC_add] at h2
  exact Nat.lt_of_le_of_lt h2 (addC_lt C.biz p 14)

/-! ## CPA 25 — agenda -/

/-- A matter indicated by a "vogal" must be put on the agenda if it is within the competence of the
body and was asked for in writing at least five days before the meeting, unless a special rule says
otherwise. The five days are counted back from the meeting: from the day of the request, which
counts, to the eve.

Source: DL 4/2015 [anexo] art. 25 n.º 1 (vigor 2020-11-17), art. 87 b), c) (vigor 1900-01-01),
counted back. -/
def inclusaoObrigatoria (C : Cal) (ct : Contagem)
    (regraEspecialContraria competenciaDoOrgao porEscrito : Bool) (pedido reuniao : Nat) : Bool :=
  !regraEspecialContraria && competenciaDoOrgao && porEscrito &&
    decide (apos C ct (pedido - 1) 5 < reuniao)

/-- For a meeting on Friday 20 March 2026 and in working days, a request on Sunday the 15th is too
late and one on Friday the 13th is in time. In consecutive days the Sunday is in time. -/
example :
    let pedida := fun (ct : Contagem) (dia : Date) =>
      inclusaoObrigatoria Law.Prazos.pt ct false true true dia.toDays (Date.toDays ⟨2026, 3, 20⟩)
    pedida .uteis ⟨2026, 3, 15⟩ = false ∧ pedida .uteis ⟨2026, 3, 13⟩ = true ∧
    pedida .corridos ⟨2026, 3, 15⟩ = true := by decide +kernel

/-- Source: DL 4/2015 [anexo] art. 25 n.º 2 (vigor 2020-11-17). The agenda must reach all members at least 48 hours before the
meeting (instants in hours, one per member). -/
def ordemDoDiaEntregue (C : Cal) (l : Leitura48) (entregas : List Nat) (reuniao : Nat) : Bool :=
  entregas.all fun e => antecedencia48 C l e reuniao

inductive Quem25 | presidente | vogaisQueConvocam
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 25 n.ºs 1 and 3 (vigor 2020-11-17). Who sets the agenda: the president, or the members who
called the meeting under CPA 24 n.º 5. -/
def fixaOrdemDoDia (convocadaNosTermosDo24n5 : Bool) : Quem25 :=
  if convocadaNosTermosDo24n5 then .vogaisQueConvocam else .presidente

/-- CPA 24 allows 48 hours' notice, CPA 25 n.º 1 asks for five days: if a meeting is called less than five days ahead,
no member who learns of it through the notice can still have a matter put on the agenda as of right. -/
theorem convocatoria_curta_sem_inclusao (C : Cal) (ct : Contagem) (e c w : Bool) (convocatoria pedido reuniao : Nat)
    (h1 : convocatoria ≤ pedido) (h2 : reuniao < convocatoria + 5) :
    inclusaoObrigatoria C ct e c w pedido reuniao = false := by
  have := apos_ge C ct (pedido - 1) 5
  have h : ¬ apos C ct (pedido - 1) 5 < reuniao := by omega
  simp [inclusaoObrigatoria, h]

/-! ## CPA 26 — matters that can be decided -/

/-- Source: DL 4/2015 [anexo] art. 26 n.ºs 1 and 2 (vigor 1900-01-01). Only matters on the agenda can be decided; except, in an
ordinary meeting, when at least two thirds of the members of the body recognise the urgency of an immediate decision. -/
def podeDeliberar (naOrdemDoDia reuniaoOrdinaria : Bool) (reconhecemUrgencia membros : Nat) : Bool :=
  naOrdemDoDia || (reuniaoOrdinaria && decide (2 * membros ≤ 3 * reconhecemUrgencia))

/-- A matter outside the agenda can be added only if two thirds of all the members are present; in an extraordinary
meeting never, not even by unanimity. -/
theorem fora_da_ordem_iff (ordinaria : Bool) (presentes membros : Nat) :
    (∃ r, r ≤ presentes ∧ podeDeliberar false ordinaria r membros = true) ↔
      ordinaria = true ∧ 2 * membros ≤ 3 * presentes := by
  simp only [podeDeliberar, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · rintro ⟨r, h1, h2, h3⟩; exact ⟨h2, by omega⟩
  · rintro ⟨h1, h2⟩; exact ⟨presentes, Nat.le_refl _, h1, h2⟩

/-! ## CPA 27 — public meetings -/

/-- Source: DL 4/2015 [anexo] art. 27 n.º 1 (vigor 1900-01-01). Meetings are not public unless a legal rule says so. -/
def reuniaoPublica (leiDeterminaPublicidade : Bool) : Bool := leiDeterminaPublicidade

/-- Source: DL 4/2015 [anexo] art. 27 n.º 2 (vigor 1900-01-01). When the meeting has to be public, its day, time and place are
made known so that the interested parties know of them at least 48 hours before (instants in hours). -/
def publicidadeRegular (C : Cal) (l : Leitura48) (leiDeterminaPublicidade indicaDiaHoraLocal : Bool)
    (conhecimento reuniao : Nat) : Bool :=
  !reuniaoPublica leiDeterminaPublicidade || (indicaDiaHoraLocal && antecedencia48 C l conhecimento reuniao)

/-- Source: DL 4/2015 [anexo] art. 27 n.º 3 (vigor 1900-01-01). Those attending a public meeting may speak (to give or ask for
information or opinions) when the law or a decision of the body allows it, on relevant matters of its competence. -/
def assistentePodeIntervir (publica leiDetermina orgaoDeliberou assuntoRelevanteDaCompetencia : Bool) : Bool :=
  publica && (leiDetermina || orgaoDeliberou) && assuntoRelevanteDaCompetencia

/-! ## CPA 32 and 33 — majority and tie -/

/-- Majority required. -/
inductive Exigencia
  /-- The default: more than half of the votes of the members present. -/
  | absoluta
  /-- A law or the statutes accept the larger number of votes. -/
  | relativa
  /-- A law or the statutes require this number of votes in favour. -/
  | qualificada (votos : Nat)
  deriving DecidableEq

/-- One vote on a proposal. `presentes - favor - contra` members voted neither way. `presidenteFavoravel` is the sense
of the casting vote, if it is needed. -/
structure Votacao where
  presentes : Nat
  favor : Nat
  contra : Nat
  secreta : Bool
  presidenteFavoravel : Bool

inductive Situacao | aprovada | rejeitada | empate | semMaioria
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 32 n.º 1 (vigor 1900-01-01). What the count gives: absolute majority of the votes of the
members present, unless law or statutes require a qualified majority or accept a relative one. `rejeitada` is a majority
against or, where a qualified majority is required, not reaching it. -/
def situacao (ex : Exigencia) (v : Votacao) : Situacao :=
  match ex with
  | .absoluta =>
    if v.favor = v.contra then .empate
    else if v.presentes < 2 * v.favor then .aprovada
    else if v.presentes < 2 * v.contra then .rejeitada
    else .semMaioria
  | .relativa => if v.favor = v.contra then .empate else if v.contra < v.favor then .aprovada else .rejeitada
  | .qualificada n => if n ≤ v.favor then .aprovada else .rejeitada

/-- Where the vote stands in the procedure. -/
inductive Fase
  /-- First vote on the proposal. -/
  | primeira
  /-- Immediate new vote in the same meeting; `anterior` is the situation of the vote before it. -/
  | repeticao (anterior : Situacao)
  /-- First vote in the following meeting; `motivo` is the situation that caused the adjournment. -/
  | reuniaoSeguinte (motivo : Situacao)
  /-- Roll-call vote of CPA 33 n.º 3. -/
  | nominal
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 32 n.º 2 and art. 33 n.º 3 (vigor 1900-01-01). A relative majority is enough in the following
meeting after two votes without an absolute majority, and in the roll-call vote after a persistent tie. -/
def exigenciaNaFase : Fase → Exigencia → Exigencia
  | .reuniaoSeguinte .semMaioria, .absoluta => .relativa
  | .nominal, .absoluta => .relativa
  | _, ex => ex

inductive Desfecho32 | aprovada | rejeitada | novaVotacaoImediata | adiadaParaReuniaoSeguinte | votacaoNominal
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 32 n.º 2 and art. 33 n.ºs 1, 2 and 3 (vigor 1900-01-01). What follows a vote.
Tie in an open vote: the president's casting vote decides. Tie in a secret ballot: new vote at once; if the tie
persists, adjournment; if it persists in the first vote of the next meeting, roll-call vote. No absolute majority and no
tie: new vote at once; if that situation persists, adjournment. "Persists" is read literally (the same situation twice).
When a new vote is held in the following meeting after an adjournment for lack of majority, `ex` is `relativa`. -/
def desfecho (ex : Exigencia) (f : Fase) (v : Votacao) : Desfecho32 :=
  match situacao (exigenciaNaFase f ex) v with
  | .aprovada => .aprovada
  | .rejeitada => .rejeitada
  | .empate =>
    if v.secreta && f != .nominal then
      match f with
      | .repeticao .empate => .adiadaParaReuniaoSeguinte
      | .reuniaoSeguinte .empate => .votacaoNominal
      | _ => .novaVotacaoImediata
    else if v.presidenteFavoravel then .aprovada else .rejeitada
  | .semMaioria =>
    match f with
    | .repeticao .semMaioria => .adiadaParaReuniaoSeguinte
    | _ => .novaVotacaoImediata

/-- If everyone present votes for or against, the absolute majority can only fail through a tie: the new vote and the
adjournment of CPA 32 n.º 2 exist only because of abstentions or blank votes. -/
theorem sem_abstencao_nunca_semMaioria (v : Votacao) (h : v.favor + v.contra = v.presentes) :
    situacao .absoluta v ≠ .semMaioria := by
  simp only [situacao]
  (repeat' split) <;> first | (intro hk; cases hk; done) | omega

/-- **Finding (depends on counting the majority over the members present).** In an open vote, with
the president in favour, one supporter fewer can carry the proposal. If `c + 1` votes for and `c`
against are not an absolute majority of those present, a new vote is needed; with `c` and `c` the
casting vote approves at once, whatever the number of abstentions.

With `c = 0` it applies only to a president who has a "voto de desempate" and has not voted yet. One
who has a "voto de qualidade" votes with the others, so there is at least one vote in favour. -/
theorem empate_vale_mais_que_vantagem (presentes c : Nat) (h : 2 * (c + 1) ≤ presentes) :
    desfecho .absoluta .primeira ⟨presentes, c + 1, c, false, true⟩ = .novaVotacaoImediata ∧
    desfecho .absoluta .primeira ⟨presentes, c, c, false, true⟩ = .aprovada := by
  have h1 : ¬ presentes < 2 * (c + 1) := by omega
  have h2 : ¬ presentes < 2 * c := by omega
  simp [desfecho, situacao, exigenciaNaFase, h1, h2]

/-- Source: DL 4/2015 [anexo] art. 32 n.º 1 (vigor 1900-01-01). The other reading of "maioria
absoluta de votos dos membros presentes": only the votes cast count, not the abstentions. -/
def soVotosExpressos (v : Votacao) : Votacao := { v with presentes := v.favor + v.contra }

/-- In that reading `c + 1` votes against `c` carry the proposal at once, and the effect disappears.
-/
theorem vantagem_aprova_nos_votos_expressos (presentes c : Nat) :
    desfecho .absoluta .primeira (soVotosExpressos ⟨presentes, c + 1, c, false, true⟩) =
      .aprovada := by
  have h : c + 1 + c < 2 * (c + 1) := by omega
  simp [desfecho, situacao, exigenciaNaFase, soVotosExpressos, h]

/-- Open votes always end: after an adjournment for lack of absolute majority, the first open vote decides. -/
theorem aberta_decide_na_seguinte (v : Votacao) (h : v.secreta = false) :
    desfecho .absoluta (.reuniaoSeguinte .semMaioria) v = .aprovada ∨
    desfecho .absoluta (.reuniaoSeguinte .semMaioria) v = .rejeitada := by
  obtain ⟨p, f, c, s, b⟩ := v
  simp only at h; subst h
  by_cases h1 : f = c
  · cases b <;> simp [desfecho, situacao, exigenciaNaFase, h1]
  · by_cases h2 : c < f <;> simp [desfecho, situacao, exigenciaNaFase, h1, h2]

/-- Four members in a secret ballot: 1–1 (tie) in even votes, 2–1 (no absolute majority, no tie) in odd ones. -/
def votoAlternado (i : Nat) : Votacao := if i % 2 = 0 then ⟨4, 1, 1, true, true⟩ else ⟨4, 2, 1, true, true⟩

/-- Phase of the `i`-th vote of one meeting. -/
def faseAlternada : Nat → Fase
  | 0 => .primeira
  | i + 1 => .repeticao (situacao .absoluta (votoAlternado i))

/-- Under the literal reading of "se aquela situação se mantiver" (32 n.º 2) and "se o empate se mantiver" (33 n.º 2), a
secret ballot that alternates between the two situations asks for a new immediate vote every time, without end. -/
theorem alternancia_sem_fim (i : Nat) :
    desfecho .absoluta (faseAlternada i) (votoAlternado i) = .novaVotacaoImediata := by
  cases i with
  | zero => decide
  | succ i =>
    rcases Nat.mod_two_eq_zero_or_one i with h | h
    · have h' : (i + 1) % 2 = 1 := by omega
      simp only [faseAlternada, votoAlternado, h, h']; decide
    · have h' : (i + 1) % 2 = 0 := by omega
      simp only [faseAlternada, votoAlternado, h, h']; decide

/-! ## CPA 38 — preliminary questions -/

/-- Source: DL 4/2015 [anexo] art. 38 n.º 1 (vigor 1900-01-01). The body must suspend the procedure (giving its reasons) when the
final decision depends on a question that needs its own or a specific procedure, or belongs to another administrative body
or to the courts, unless not resolving the matter at once causes serious harm to public or private interests. -/
def deveSuspender (decisaoDepende procedimentoProprio competenciaAlheia gravesPrejuizos : Bool) : Bool :=
  decisaoDepende && (procedimentoProprio || competenciaAlheia) && !gravesPrejuizos

/-- Facts after the suspension, as known on the day considered. Days are day numbers. -/
structure Suspensao where
  /-- Notification of the suspension. -/
  notificacao : Nat
  /-- The preliminary question can be decided only if the interested party applies for it. -/
  dependeDePedido : Bool
  /-- Day on which the application was filed. -/
  pedido : Option Nat
  /-- Day of the last act in the procedure or case on the question, if it is standing still. -/
  ultimoAto : Option Nat
  culpaDoInteressado : Bool
  gravesPrejuizosSupervenientes : Bool

/-- Source: DL 4/2015 [anexo] art. 38 n.º 2 (vigor 1900-01-01). The suspension ends on day `hoje` if a) the interested party did not
apply within 30 days of the notification, b) the procedure or case on the question has been standing still through the
fault of the interested party for more than 30 days, or c) circumstances that arose later make the delay seriously
harmful. `ct` is the counting of the 30 days of b), which are a duration and not a period to act. -/
def suspensaoCessa (C : Cal) (ct : Contagem) (s : Suspensao) (hoje : Nat) : Bool :=
  (s.dependeDePedido && decide (prazo C s.notificacao 30 < hoje) && match s.pedido with
    | none => true
    | some p => decide (prazo C s.notificacao 30 < p)) ||
  (s.culpaDoInteressado && match s.ultimoAto with
    | none => false
    | some d => decide (apos C ct d 30 < hoje)) ||
  s.gravesPrejuizosSupervenientes

/-- Last act on 1 March 2026: it has been standing still for 30 days on the 31st, and for more than
30, in consecutive days, on 1 April. -/
example :
    let s : Suspensao :=
      ⟨Date.toDays ⟨2026, 1, 5⟩, false, none, some (Date.toDays ⟨2026, 3, 1⟩), true, false⟩
    suspensaoCessa Law.Prazos.pt .corridos s (Date.toDays ⟨2026, 3, 31⟩) = false ∧
    suspensaoCessa Law.Prazos.pt .corridos s (Date.toDays ⟨2026, 4, 1⟩) = true := by
  decide +kernel

/-- Who deals with the preliminary question. -/
inductive Prejudicial
  /-- The procedure waits for the decision of the competent body or court. -/
  | aguardaDecisao
  /-- n.º 3: the body deals with it itself, with effects only within this procedure. -/
  | conheceSemEfeitosExternos
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 38 n.º 3 (vigor 1900-01-01). If the suspension is not declared or has ended, the body decides the
preliminary question, but that decision has no effect outside the procedure. -/
def tratamentoPrejudicial (suspensaoDeclarada cessou : Bool) : Prejudicial :=
  if suspensaoDeclarada && !cessou then .aguardaDecisao else .conheceSemEfeitosExternos

/-! ## CPA 52 — administrative resolution of conflicts -/

inductive Conflito
  /-- Conflict of "atribuições" between different ministries. -/
  | atribuicoesEntreMinisterios
  /-- Conflict of "atribuições" between different regional secretariats. -/
  | atribuicoesEntreSecretariasRegionais
  /-- Conflict of competence. -/
  | competencia
  /-- Any other conflict of "atribuições". -/
  | outrasAtribuicoes
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 52 n.º 1 (vigor 1900-01-01). Conflicts whose resolution is requested or raised under this article. -/
def abrangido52 (c : Conflito) : Bool := c != .outrasAtribuicoes

/-- Source: DL 4/2015 [anexo] art. 52 n.º 1 (vigor 1900-01-01). An interested party may ask for the resolution by a reasoned request
addressed to the entity competent to decide the procedure. -/
def podeRequerer52 (c : Conflito) (interessado fundamentado dirigidoAQuemDecideOProcedimento : Bool) : Bool :=
  abrangido52 c && interessado && fundamentado && dirigidoAQuemDecideOProcedimento

/-- Source: DL 4/2015 [anexo] art. 52 n.º 1 (vigor 1900-01-01). A body in conflict must raise it of its own motion as soon as it knows
of it. -/
def deveSuscitar52 (c : Conflito) (orgaoEmConflito temConhecimento : Bool) : Bool :=
  abrangido52 c && orgaoEmConflito && temConhecimento

/-- Source: DL 4/2015 [anexo] art. 52 n.º 2 (vigor 1900-01-01). The decision is regular if each body in conflict had already given its
view or was heard (one pair per body), and it was given within 30 days. The text does not say from when; `inicio` is
read as the day on which the matter reached the body that resolves it. -/
def decisaoConflitoRegular (C : Cal) (orgaos : List (Bool × Bool)) (inicio decisao : Nat) : Bool :=
  orgaos.all (fun o => o.1 || o.2) && decide (decisao ≤ prazo C inicio 30)

/-! ## CPA 62 — electronic one-stop shop -/

/-- What the electronic desk offers (n.º 1). -/
structure Balcao where
  informacaoDocumentosECondicoes : Bool
  consultaDoEstado : Bool
  pagamentoEletronico : Bool
  disciplinaJuridica : Bool
  contactoDaEntidade : Bool
  meiosDeReacao : Bool

/-- Source: DL 4/2015 [anexo] art. 62 n.º 1 (vigor 2023-02-11). Minimum content of an electronic desk: a) to f), electronic payment only
where fees are due. -/
def balcaoConforme (b : Balcao) (haTaxas : Bool) : Bool :=
  b.informacaoDocumentosECondicoes && b.consultaDoEstado && (!haTaxas || b.pagamentoEletronico) &&
  b.disciplinaJuridica && b.contactoDaEntidade && b.meiosDeReacao

/-- Source: DL 4/2015 [anexo] art. 62 n.º 3 (vigor 2023-02-11). Procedural periods start with the submission of the request at the
desk: last day of a period of `n` days. -/
def prazoBalcao (C : Cal) (submissao n : Nat) : Nat := prazo C submissao n

/-- Source: DL 4/2015 [anexo] art. 62 n.ºs 5 and 6 (vigor 2023-02-11). Is the fee due? Not when the law requires its amount or formula to be
on the platform and it is not there; except if a) the omission is not attributable to the entity that receives the fee
and b) within five days of the start of the procedure the amount is entered and the interested party is notified to pay.
`introducao`: day on which the amount was entered; `notificacao`: day of that notification. -/
def taxaDevida (C : Cal) (introducaoLegalmentePrevista : Bool) (inicio : Nat) (introducao notificacao : Option Nat)
    (imputavelAEntidadeCredora : Bool) : Bool :=
  if !introducaoLegalmentePrevista then true
  else match introducao with
    | none => false
    | some i =>
      decide (i ≤ inicio) ||
      (!imputavelAEntidadeCredora && decide (i ≤ prazo C inicio 5) && match notificacao with
        | none => false
        | some n => decide (n ≤ prazo C inicio 5))

/-! ## CPA 69 — impediments -/

/-- Relation of another person to the official. -/
inductive Vinculo
  | conjuge
  /-- Living together in conditions similar to those of spouses. -/
  | uniaoDeFacto
  /-- Relative by blood or marriage: direct line or collateral, and degree. -/
  | parenteOuAfim (linhaReta : Bool) (grau : Nat)
  | economiaComum
  | adocao | tutela | apadrinhamentoCivil
  | nenhum
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 69 n.º 1 b) and e) (vigor 1900-01-01). Persons close to the official: spouse or equivalent, relatives in the
direct line or up to the second degree of the collateral line, anyone living in the same household or linked by
adoption, guardianship or "apadrinhamento civil". -/
def proximo : Vinculo → Bool
  | .parenteOuAfim reta grau => reta || decide (grau ≤ 2)
  | .nenhum => false
  | _ => true

/-- Facts about the official or agent (or other entity exercising public powers). Acting as representative or
"gestor de negócios" of another person counts as acting for oneself. Lists give the relation of each person
in that position. -/
structure Situacao69 where
  interesseProprio : Bool
  interesseDe : List Vinculo
  questaoSemelhantePropria : Bool
  questaoSemelhanteDe : List Vinculo
  peritoOuMandatario : Bool
  deuParecer : Bool
  peritoOuMandatarioDe : List Vinculo
  /-- The matter is an appeal. -/
  recurso : Bool
  /-- The decision appealed was given by the official or with the official's participation. -/
  decisaoPropria : Bool
  /-- The same, by each of these persons. -/
  decisaoDe : List Vinculo

/-- Source: DL 4/2015 [anexo] art. 69 n.º 1 (vigor 1900-01-01). Grounds a) to f). A legal opinion ("parecer") given earlier is a ground
only if given by the official (d), not by a relative (e). -/
def impedido (s : Situacao69) : Bool :=
  s.interesseProprio || s.interesseDe.any proximo ||
  s.questaoSemelhantePropria || s.questaoSemelhanteDe.any proximo ||
  s.peritoOuMandatario || s.deuParecer || s.peritoOuMandatarioDe.any proximo ||
  (s.recurso && (s.decisaoPropria || s.decisaoDe.any proximo))

inductive Ato69
  /-- a) Routine act, such as a certificate. -/
  | meroExpediente
  /-- b) Opinion given as a member of the collegial body competent for the final decision; is it required by law? -/
  | parecerDeMembro (exigidoPelasNormas : Bool)
  /-- c) Statement of the author of the act under appeal (CPA 195 n.º 2). -/
  | pronunciaDoAutorRecorrido
  | outro
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 69 n.º 2 (vigor 1900-01-01). Acts excluded from the prohibition. -/
def excluido69 : Ato69 → Bool
  | .meroExpediente => true
  | .parecerDeMembro exigido => exigido
  | .pronunciaDoAutorRecorrido => true
  | .outro => false

/-- Source: DL 4/2015 [anexo] art. 69 n.ºs 1 and 2 (vigor 1900-01-01). The official may not take part in the procedure, act or contract. -/
def naoPodeIntervir (s : Situacao69) (a : Ato69) : Bool := impedido s && !excluido69 a

/-- Source: DL 4/2015 [anexo] art. 69 n.º 3 (vigor 1900-01-01). Consultancy or other services for the person in charge of the procedure, or for
a public party to it, are forbidden to an entity in any of the situations of n.º 1 or that served a private party to the
procedure less than three years before (`ultimoServico`: last day of such services). Breach: CPA 76 n.ºs 1 and 3 (act
or contract voidable; the provider compensates the Administration and third parties in good faith). -/
def servicosProibidos (aFavorDeResponsavelOuSujeitoPublico situacaoDoN1 : Bool) (ultimoServico : Option Date)
    (prestacao : Date) : Bool :=
  aFavorDeResponsavelOuSujeitoPublico && (situacaoDoN1 || match ultimoServico with
    | none => false
    | some u => decide (prestacao < addMonths u 36))

/-- Source: DL 4/2015 [anexo] art. 69 n.ºs 4 and 5 (vigor 1900-01-01). Conduct required of the service provider: file a declaration that n.º 3
does not cover it and, if the incompatibility arises after the procedure started, report it at once to the person in
charge and stop all activity in the procedure. -/
def prestadorCumpre (juntouDeclaracao incompatibilidadeSuperveniente comunicouDesdeLogo cessouAtividade : Bool) : Bool :=
  juntouDeclaracao && (!incompatibilidadeSuperveniente || (comunicouDesdeLogo && cessouAtividade))

/-! ## CPA 75 — decision on escusa or suspeição -/

inductive Visado75
  /-- Official or agent with a hierarchical superior. -/
  | comSuperiorHierarquico
  /-- Member of a collegial body, other than its president. -/
  | membroDeOrgaoColegial
  | presidenteDeOrgaoColegial
  /-- Other entity exercising public powers (CPA 70 n.ºs 2 and 6). -/
  | outraEntidade
  deriving DecidableEq

inductive Decisor75
  | superiorHierarquico | presidenteDoOrgao | orgaoSemOPresidente | quemPodeSubstituir
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 75 n.º 1 (vigor 1900-01-01). Who decides, by reference to CPA 70 n.ºs 4 to 6. -/
def decisor75 : Visado75 → Decisor75
  | .comSuperiorHierarquico => .superiorHierarquico
  | .membroDeOrgaoColegial => .presidenteDoOrgao
  | .presidenteDeOrgaoColegial => .orgaoSemOPresidente
  | .outraEntidade => .quemPodeSubstituir

/-- Source: DL 4/2015 [anexo] art. 75 n.º 2 (vigor 1900-01-01). Last day for the decision: eight days, read as counted from the request. -/
def prazoDecisao75 (C : Cal) (pedido : Nat) : Nat := prazo C pedido 8

inductive Efeito75
  /-- The request is refused: the official goes on. -/
  | mantem
  /-- The competent body takes over the matter. -/
  | avocacao
  | suplente
  /-- The collegial body works without the member. -/
  | orgaoSemOMembro
  /-- No alternate and not a collegial body: CPA 72 gives no solution. -/
  | semSolucaoExpressa
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 75 n.º 3 (vigor 1900-01-01). If the request is granted, CPA 72 applies: immediate replacement by the
alternate, unless the competent body takes over; without an alternate, a collegial body works without the member. -/
def efeito75 (procedente avocacao orgaoColegial haSuplente : Bool) : Efeito75 :=
  if !procedente then .mantem
  else if avocacao then .avocacao
  else if haSuplente then .suplente
  else if orgaoColegial then .orgaoSemOMembro
  else .semSolucaoExpressa

/-! ## CPA 79 — holding a procedural conference -/

/-- Source: DL 4/2015 [anexo] art. 79 n.º 1 (vigor 1900-01-01). A conference is called for a concrete situation, by the competent body of its own
motion or at the request of one or more interested parties. -/
def conferenciaConvocavel (situacaoConcreta iniciativaPropria : Bool) (interessadosRequerentes : Nat) : Bool :=
  situacaoConcreta && (iniciativaPropria || decide (1 ≤ interessadosRequerentes))

/-- Source: DL 4/2015 [anexo] art. 79 n.º 2 (vigor 1900-01-01). Last day to call the conference after a request by the interested parties:
15 days. -/
def prazoConvocar79 (C : Cal) (requerimento : Nat) : Nat := prazo C requerimento 15

/-- The first meeting is called at least five days ahead, counted back from it: from the day of the
notice, which counts, to the eve.

Source: DL 4/2015 [anexo] arts. 79 n.º 3, 87 b), c) (vigor 1900-01-01), counted back. -/
def primeiraReuniaoValida (C : Cal) (ct : Contagem) (convocatoria reuniao : Nat) : Bool :=
  decide (apos C ct (convocatoria - 1) 5 < reuniao)

/-- For a meeting on Friday 20 March 2026 and in working days, a notice on Sunday the 15th is too
late and one on Friday the 13th is in time. -/
example :
    let convocada := fun dia : Date =>
      primeiraReuniaoValida Law.Prazos.pt .uteis dia.toDays (Date.toDays ⟨2026, 3, 20⟩)
    convocada ⟨2026, 3, 15⟩ = false ∧ convocada ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- Source: DL 4/2015 [anexo] art. 79 n.º 3 (vigor 1900-01-01). A participating body may propose a postponement of at most 10 days, if it
justifies that it cannot attend. -/
def adiamentoAdmissivel (C : Cal) (ct : Contagem) (impossibilidadeFundamentada : Bool) (reuniao novaData : Nat) : Bool :=
  impossibilidadeFundamentada && decide (reuniao < novaData) && decide (novaData ≤ apos C ct reuniao 10)

/-- Type of conference (CPA 77 n.º 3). -/
inductive Modalidade | deliberativa | coordenacao
  deriving DecidableEq

inductive Posicao | favoravel | desfavoravel | nadaAOpor | semPosicao
  deriving DecidableEq

/-- A body called to the conference. -/
structure Participante where
  regularmenteConvocado : Bool
  presente : Bool
  /-- Position taken if present. -/
  pronuncia : Posicao
  /-- Day on which an absent body invoked "justo impedimento". -/
  justoImpedimento : Option Nat

/-- Source: DL 4/2015 [anexo] art. 79 n.º 6 (vigor 1900-01-01). The absence of a body that was regularly called does not prevent the
conference from working. -/
def podeFuncionar79 (ps : List Participante) : Bool := ps.all fun p => p.presente || p.regularmenteConvocado

/-- Source: DL 4/2015 [anexo] art. 79 n.º 6 (vigor 1900-01-01). Position attributed to a body: in a deliberative conference, one that was called
and did not come has nothing against granting the request, unless it invokes "justo impedimento" within eight days
(read as counted from the meeting it missed). The rule does not cover coordination conferences. -/
def posicao79 (C : Cal) (m : Modalidade) (reuniao : Nat) (p : Participante) : Posicao :=
  if p.presente then p.pronuncia
  else if p.regularmenteConvocado && m == .deliberativa then
    match p.justoImpedimento with
    | some d => if d ≤ prazo C reuniao 8 then .semPosicao else .nadaAOpor
    | none => .nadaAOpor
  else .semPosicao

/-- Source: DL 4/2015 [anexo] art. 79 n.º 7 (vigor 1900-01-01). A consultative body gives its view orally and adds the written opinion within eight
days (read as counted from the meeting): last day. -/
def prazoParecerEscrito (C : Cal) (reuniao : Nat) : Nat := prazo C reuniao 8

/-! ## CPA 81 — end of the conference -/

/-- Source: DL 4/2015 [anexo] art. 81 n.º 1 (vigor 1900-01-01). Last day of the conference: 60 days,
or 60 and 30 more if extended. The text does not say from when; `inicio` is an input.

Source: DL 4/2015 [anexo] art. 80 n.º 3 (vigor 1900-01-01). A compulsory public hearing «suspende o
prazo para a conclusão da mesma»; that suspension is not counted here. -/
def prazoConferencia (C : Cal) (inicio : Nat) (prorrogada : Bool) : Nat :=
  prazo C inicio (if prorrogada then 60 + 30 else 60)

/-- Source: DL 4/2015 [anexo] art. 81 n.º 1 (vigor 1900-01-01). While the conference runs, the periods to conclude the procedures concerned are
suspended. Last day of a period of `n` days of which `decorridos` (fewer than `n`) had run when the conference began
and which resumes after day `fim`. -/
def prazoAposConferencia (C : Cal) (n decorridos fim : Nat) : Nat := prazo C fim (n - decorridos)

/-- Source: DL 4/2015 [anexo] art. 81 n.º 2 (vigor 1900-01-01). Last day of the conference: when the
act or acts prepared are performed, or at the end of the period without them. Like
`prazoConferencia`, it assumes that no public hearing suspended the period (80 n.º 3). -/
def fimConferencia (C : Cal) (inicio : Nat) (prorrogada : Bool) (atosPraticados : Option Nat) : Nat :=
  match atosPraticados with
  | some d => min d (prazoConferencia C inicio prorrogada)
  | none => prazoConferencia C inicio prorrogada

inductive Desfecho81
  /-- No unfavourable position, or not a deliberative conference: n.º 5 does not block the request. -/
  | semVeto
  | indeferimento
  /-- The conference is repeated if the interested party makes the agreed changes. -/
  | repeticaoSeAlterado
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 81 n.º 5 (vigor 1900-01-01). In a deliberative conference one unfavourable position is enough to reject the
request, unless the bodies agree both on the changes needed and on the possibility of repeating the conference. -/
def desfecho81 (m : Modalidade) (posicoes : List Posicao) (acordoNasAlteracoes acordoNaRepeticao : Bool) : Desfecho81 :=
  if m == .deliberativa && posicoes.any (· == .desfavoravel) then
    if acordoNasAlteracoes && acordoNaRepeticao then .repeticaoSeAlterado else .indeferimento
  else .semVeto

/-- Source: DL 4/2015 [anexo] art. 81 n.º 6 (vigor 1900-01-01). Despite n.º 5, a body that raised no objection within its competence may
perform its own act, within eight days of the end of the conference. -/
def atoIndividual (C : Cal) (apresentouObjecoes atoDaSuaCompetencia : Bool) (fim dia : Nat) : Bool :=
  !apresentouObjecoes && atoDaSuaCompetencia && decide (dia ≤ prazo C fim 8)

/-- Source: DL 4/2015 [anexo] art. 81 n.º 7 (vigor 1900-01-01). A conference that ended by the running of time may be repeated in exceptional,
duly justified cases, if all the bodies involved agree beforehand. -/
def repetivel81 (findaPeloTermo casoExcecional justificado : Bool) (acordos : List Bool) : Bool :=
  findaPeloTermo && casoExcecional && justificado && acordos.all id

/-- Source: DL 4/2015 [anexo] art. 81 n.º 8 (vigor 1900-01-01). Acts of the first conference kept in the repetition: those still up to date
(second component). -/
def atosAproveitados {α : Type} (atos : List (α × Bool)) : List α := (atos.filter (·.2)).map (·.1)

/-- CPA 79 n.º 6 with 81 n.º 5: an absent body never causes the rejection, whether or not it invokes "justo
impedimento"; only a body that takes part can veto. -/
theorem ausente_nao_veta (C : Cal) (m : Modalidade) (r : Nat) (p : Participante) (ps : List Posicao) (a b : Bool)
    (h : p.presente = false) : desfecho81 m (posicao79 C m r p :: ps) a b = desfecho81 m ps a b := by
  have : (posicao79 C m r p == .desfavoravel) = false := by
    simp only [posicao79, h]
    (repeat' split) <;> first | rfl | contradiction
  simp [desfecho81, List.any_cons, this]

/-- A conference that starts after `k` of the 60 days of CPA 128 n.º 1, is extended and runs to its end puts the decision
at least 150 counted days after the request, for every calendar. -/
theorem decisao_com_conferencia (C : Cal) (entrada k : Nat) (hk : k ≤ 60) :
    prazo C entrada 150 ≤ prazoAposConferencia C 60 k (prazoConferencia C (addC C.biz entrada k) true) := by
  simp only [prazoAposConferencia, prazoConferencia, prazo, cpaEnd, if_true, Bool.false_eq_true, if_false]
  apply roll_mono
  have h1 := addC_mono_s C.biz (roll_ge C.opn (addC C.biz (addC C.biz entrada k) (60 + 30))) (60 - k)
  rw [← addC_add, ← addC_add] at h1
  have e : k + (60 + 30 + (60 - k)) = 150 := by omega
  rwa [e] at h1

/-! ## CPA 82 and 84 — information and certificates -/

/-- What the information covers (n.º 2). -/
structure Informacao82 where
  servicoOndeSeEncontra : Bool
  atosEDiligencias : Bool
  deficienciasASuprir : Bool
  decisoesAdotadas : Bool
  outrosElementosSolicitados : Bool

/-- Source: DL 4/2015 [anexo] art. 82 n.º 2 (vigor 1900-01-01). Complete information on the progress of a procedure. -/
def informacaoCompleta (i : Informacao82) : Bool :=
  i.servicoOndeSeEncontra && i.atosEDiligencias && i.deficienciasASuprir && i.decisoesAdotadas &&
  i.outrosElementosSolicitados

/-- Source: DL 4/2015 [anexo] art. 82 n.ºs 1 and 3 (vigor 1900-01-01). Last day to give the information: 10 days (read as counted from the
request) if it is asked for by a person directly concerned; `none` if there is no such right. -/
def prazoInformacao (C : Cal) (diretamenteInteressado : Bool) (pedido : Option Nat) : Option Nat :=
  if diretamenteInteressado then pedido.map (prazo C · 10) else none

/-- Source: DL 4/2015 [anexo] art. 82 n.ºs 4 and 5 (vigor 1900-01-01). In an electronic procedure there must be an Internet service with restricted
access, after identification, giving the elements of n.º 2, unless a legal rule says otherwise on the content. -/
def servicoEletronicoConforme (procedimentoEletronico acessoNaInternet identificacaoPrevia regraLegalDiversa : Bool)
    (i : Informacao82) : Bool :=
  !procedimentoEletronico || (acessoNaInternet && identificacaoPrevia && (regraLegalDiversa || informacaoCompleta i))

/-- Elements that can be certified without an order (n.º 1). -/
inductive Elemento84
  | dataDeApresentacao | conteudoOuPretensao | andamentoOuSituacao | resolucaoOuFalta
  /-- Anything else (then CPA 83 n.º 3 applies). -/
  | outro
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 84 n.ºs 1 and 2 (vigor 1900-01-01). The service must issue the certificate, reproduction or authenticated
declaration without an order of a superior if all the elements asked for are those of a) to d) and the document is not
classified and reveals no commercial, industrial, literary, artistic or scientific secret. -/
def certidaoSemDespacho (interessado : Bool) (elementos : List Elemento84) (classificado revelaSegredo : Bool) : Bool :=
  interessado && !elementos.isEmpty && elementos.all (· != .outro) && !classificado && !revelaSegredo

/-- Source: DL 4/2015 [anexo] art. 84 n.ºs 1 and 3 (vigor 1900-01-01). Last day to issue it: 10 days from the request, or three days when the
elements are in a computerised procedure (read as also counted from the request). -/
def prazoCertidao (C : Cal) (procedimentoInformatizado : Bool) (requerimento : Nat) : Nat :=
  prazo C requerimento (if procedimentoInformatizado then 3 else 10)

/-! ## CPA 101 — public consultation on draft regulations -/

/-- Source: DL 4/2015 [anexo] art. 101 n.º 1 (vigor 1900-01-01). Public consultation is required in the case of CPA 100 n.º 3 c) (so many interested
parties that a hearing is not feasible) or when the nature of the matter justifies it. -/
def consultaPublicaObrigatoria (audienciaIncompativelPeloNumero naturezaJustifica : Bool) : Bool :=
  audienciaIncompativelPeloNumero || naturezaJustifica

/-- Source: DL 4/2015 [anexo] art. 101 n.º 1 (vigor 1900-01-01). Publication of the draft: 2nd series of the Diário da República or the official
publication of the public entity, and also the institutional website, visibly enough to be understood. -/
def publicacaoProjeto (diarioDaRepublica2aSerie publicacaoOficialDaEntidade sitioInstitucional visibilidadeAdequada : Bool) :
    Bool :=
  (diarioDaRepublica2aSerie || publicacaoOficialDaEntidade) && sitioInstitucional && visibilidadeAdequada

/-- Source: DL 4/2015 [anexo] art. 101 n.º 2 (vigor 1900-01-01). A suggestion is in time if made in writing, to the body with regulatory
competence, within 30 days of the publication of the draft. -/
def sugestaoAtendivel (C : Cal) (porEscrito aoOrgaoCompetente : Bool) (publicacao dia : Nat) : Bool :=
  porEscrito && aoOrgaoCompetente && decide (dia ≤ prazo C publicacao 30)

/-- Source: DL 4/2015 [anexo] art. 101 n.º 3 (vigor 1900-01-01). The preamble must mention the consultation when there was one. -/
def preambuloConforme (houveConsulta mencionada : Bool) : Bool := !houveConsulta || mencionada

/-! ## CPA 103 — where requests are filed -/

inductive Local103
  /-- The services of the body to which the request is addressed. -/
  | servicosDoOrgao
  /-- Local decentralised service; of the same ministry or body? Does the person live in its area? -/
  | servicoLocal (mesmoMinisterioOuOrganismo resideNaArea : Bool)
  /-- Office supporting the Representative of the Republic in an autonomous region. -/
  | gabineteRepresentanteDaRepublica
  /-- Diplomatic or consular mission; in the country where the person lives or is? -/
  | representacaoDiplomatica (paisOndeResideOuSeEncontra : Bool)
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 103 n.ºs 1, 2 and 4 (vigor 1900-01-01). Is this a proper place to file? The places of n.º 2 are only for requests to
central bodies; the residence condition is read as attached only to the local services. -/
def localValido (orgaoCentral : Bool) : Local103 → Bool
  | .servicosDoOrgao => true
  | .servicoLocal mesmo reside => orgaoCentral && mesmo && reside
  | .gabineteRepresentanteDaRepublica => orgaoCentral
  | .representacaoDiplomatica pais => pais

/-- Source: DL 4/2015 [anexo] art. 103 n.ºs 3 and 5 (vigor 1900-01-01). Days to send the request on to the competent body, with the date of receipt: three
for the places of n.º 2. N.º 5 gives none for diplomatic missions; the residual 10 days of CPA 86 n.º 1 are used. `none`:
nothing to send on. -/
def diasRemessa : Local103 → Option Nat
  | .servicosDoOrgao => none
  | .servicoLocal _ _ => some 3
  | .gabineteRepresentanteDaRepublica => some 3
  | .representacaoDiplomatica _ => some 10

/-- Source: DL 4/2015 [anexo] art. 103 n.ºs 3 and 5 (vigor 1900-01-01). Last day to send the request on. -/
def prazoRemessa (C : Cal) (l : Local103) (recebimento : Nat) : Option Nat := (diasRemessa l).map (prazo C recebimento)

/-- CPA 128 n.º 3 counts the 60 days from entry at any entity competent to receive the request, so the time taken to send
it on is lost to the body that decides: after `d` counted days in transit it has `60 - d` left (57 after the three
days of n.º 3, 50 after the ten used for diplomatic missions). -/
theorem remessa_consome_prazo (C : Cal) (recebimento d : Nat) (h : d ≤ 60) :
    prazo C recebimento 60 = prazo C (addC C.biz recebimento d) (60 - d) := by
  simp only [prazo, cpaEnd, Bool.false_eq_true, if_false]
  rw [← addC_add, show d + (60 - d) = 60 by omega]

/-! ## CPA 112 — forms of notification -/

inductive Forma112
  | cartaRegistada | contactoPessoal
  /-- Telefax, telephone, e-mail or automatic electronic notification. -/
  | telefaxTelefoneOuEletronica
  | edital | anuncio
  deriving DecidableEq

/-- Facts about the persons to be notified. -/
structure Notificandos where
  numero : Nat
  pessoaColetiva : Bool
  /-- Restricted-access platform, or e-mail, telefax or telephone number given in a document of the procedure. -/
  plataformaOuContactoIndicado : Bool
  consentimentoPrevioNoProcedimento : Bool
  contactoPessoalPrejudicaCeleridade : Bool
  outraViaInviavel : Bool
  editalPrescrito : Bool
  incertos : Bool
  paradeiroDesconhecido : Bool

/-- Source: DL 4/2015 [anexo] art. 112 n.ºs 1 and 2 (vigor 2020-11-17). Which forms can be used. a) Registered letter to the home or the address chosen.
b) In person, if that does not slow the procedure or no other way is feasible. c) Electronic means or telephone: to legal
persons without consent, through a platform or a contact given in the procedure; in the other cases with prior
consent. d) Edital, if a law or regulation prescribes it or the persons are uncertain or their whereabouts unknown. e)
Announcement, if they are more than 25. -/
def formaAdmissivel (n : Notificandos) : Forma112 → Bool
  | .cartaRegistada => true
  | .contactoPessoal => !n.contactoPessoalPrejudicaCeleridade || n.outraViaInviavel
  | .telefaxTelefoneOuEletronica =>
    (n.pessoaColetiva && n.plataformaOuContactoIndicado) || n.consentimentoPrevioNoProcedimento
  | .edital => n.editalPrescrito || n.incertos || n.paradeiroDesconhecido
  | .anuncio => decide (25 < n.numero)

inductive Lugar112
  /-- Institutional website of the public entity. -/
  | internet
  | entradaDoServico
  /-- Door of the last known home in the country. -/
  | portaDoUltimoDomicilio
  | juntaDeFreguesia
  | diarioDaRepublicaOuPublicacaoOficial
  | jornalNacionalOuLocal
  deriving DecidableEq

/-- Source: DL 4/2015 [anexo] art. 112 n.º 3 (vigor 2020-11-17). Where the edital is published or posted: always the Internet; one copy at the entrance of the
service if the persons are uncertain; three copies (service, last known home, parish council) if their whereabouts are. -/
def lugaresEdital (incertos paradeiroDesconhecido : Bool) : List Lugar112 :=
  .internet :: if paradeiroDesconhecido then [.entradaDoServico, .portaDoUltimoDomicilio, .juntaDeFreguesia]
    else if incertos then [.entradaDoServico] else []

/-- Source: DL 4/2015 [anexo] art. 112 n.º 4 (vigor 2020-11-17). Where the announcement is published: Diário da República or official publication of the entity
and a newspaper, unless a special law says otherwise (`leiEspecial`), and always on the Internet. -/
def lugaresAnuncio (leiEspecial : Option (List Lugar112)) : List Lugar112 :=
  .internet :: leiEspecial.getD [.diarioDaRepublicaOuPublicacaoOficial, .jornalNacionalOuLocal]

/-- Effects of a notification by telephone. -/
structure NotificacaoTelefonica where
  /-- Day on which the notification is deemed made. -/
  feitaEm : Nat
  /-- Day on which it must be confirmed by registered letter. -/
  confirmarEm : Nat

/-- Source: DL 4/2015 [anexo] art. 112 n.º 5 (vigor 2020-11-17). A notification by telephone is confirmed by registered letter on the next working day, but is
deemed made on the day of the call. -/
def notificacaoPorTelefone (C : Cal) (chamada : Nat) : NotificacaoTelefonica := ⟨chamada, next C.biz chamada⟩

end Law.Acts.DL_4_2015.P001
