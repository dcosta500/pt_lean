import Law.Common
import Law.Processo.Administrativo
import Law.Prazos.Auxiliares
import Law.Fiscal.CPPT

/-!
# CPTA (Lei 15/2002 [anexo]), articles 87-B to 121: hearing, judgment, urgent actions, injunctions

## Articles formalized
87-B, 89-A, 91, 91-A, 93, 94, 95 (ordinary action); 98, 99, 101, 102, 103-A (urgent actions:
elections, mass procedures, pre-contractual); 105, 107, 108 (intimação for information); 110, 110-A,
111 (intimação for rights, liberties and guarantees); 114, 115, 116, 117, 119, 121 (injunctions).
Nothing is triaged.

## Modelling choices and readings
* Days are `Date.toDays` day numbers; the event day is not counted. `fimUrgente s k` is a continuous
  period whose last day, if the courts are closed (weekend or holiday), moves to the next working
  day (CPC 138 n.º 1-2; urgent proceedings are not suspended in férias, CPTA 36 n.º 2, so an end in
  the férias does not move: 103-A n.º 3, 107, 110-A, 114, 115, 117, 119, 121).
  `fimOrdinario s k f` adds the `f` days of férias judiciais that fall inside the period. The
  calendar is the national one (`Law.Prazos.calendario`): municipal holidays and tolerância de ponto
  are left out. The dias úteis of 103-A n.º 1 are counted with `Law.Prazos.cpaEnd`.
* Periods in hours (48 h, 24 h) are kept in hours.
* The periods to *bring* the actions of 98 n.º 2 and 99 n.º 2 have a parameter saying whether an end
  that falls in férias judiciais is transferred (58 n.º 2) or not; the text of 98 and 99 does not
  say so itself (97 n.º 1 refers residually to the chapter that contains 58).
* 103-A n.º 1 and 105 n.º 2: these are also periods to go to court, so an end in the férias
  judiciais is transferred like that of 101 (`fimAtraso58`). The other reading: the proceedings are
  urgent and may be filed in the férias, so only a day on which the courts are closed moves the end.
* 101: the end of the month is transferred from the judicial holidays and from a day on which the
  courts are closed, public holidays included, in both readings of its reference to 58 n.º 3
  (`fimMes101`): by 58 n.º 2, directly or through 97 n.º 1, and also by Código Civil, art. 279 e).
  The other reading: the application may be filed during the judicial holidays, so only a day on
  which the courts are closed moves the end.
* Judgment-laden facts ("manifesta", "complexidade", "desculpável", "especial urgência", balancing of
  interests) are `Bool` inputs, or amounts already weighed by the court in 103-A n.º 4.
* 58 n.º 3 b) and c): these periods end as those of 58 n.º 1, so an end in the judicial holidays or
  on a day on which the courts are closed is transferred (58 n.º 2; `fimAtraso58`). The other
  reading: n.º 2 speaks only of the periods «estabelecidos no número anterior», and the application
  may be filed during the judicial holidays.
* 93 n.º 2 does not say how "dois terços" is rounded: `interv` takes the rounding as a parameter.
* 102 n.º 4: two readings of "requerida ou produzida prova com a contestação" (`Leitura102`).
* 117 n.º 7: whether the 30 days of 82 (through 81 n.º 7) or the 10 days of 117 n.º 1 apply to
  contrainteressados who come forward after a collective notice (`prazoOposicaoColetiva`).

## Findings (details in the docstrings)
* `despacho_g_fora_do_n3`: 87-B n.º 4 lets the parties complain about orders made for purpose g), but
  87-B n.º 3 itself never produces such an order (CPC 593 n.º 2 d), the parallel rule, expressly does;
  the CPC may fill it supletivamente, so the gap is textual rather than certain in effect).
* `remissao101_diverge_no_atraso`: 101 applies 58 n.º 3 "à contagem do prazo", but 58 n.º 3 is not a
  counting rule
  (58 n.º 2 is): it opens extra periods that run beyond the month. The reference was written in 2015
  together with the present numbering of 58, so it may be a deliberate import of the late-filing cases;
  the two readings give different results (depends on the reading).
* `lacuna116`: 116 n.º 3-4 say when a new request may follow a rejection for grounds a) to e), not f).

Drafting note (not a finding, no effect): 93 n.º 3 says "alínea b) do número anterior" but means n.º 1 b)
(Lei 118/2019 art. 6 inserted a new n.º 2; its republication in anexo III reads "alínea b) do n.º 1").

Other properties (not defects): `colegio_reduzido_*` (the bench shrinks when a court passes from 9 to 10
judges), `massa_perde_58_dias`, `massa_mais_lenta_que_metade`, `janela_sem_suspensao` (an action can be
in time and yet get no automatic stay), `janela60_excede_mes`, `caducidade_antes_do_prazo`,
`intimacao_19_dias_sem_feriados`, `alegacoes102_divergem_iff`.

## Left out
Content requirements of the judgment (94 n.º 2-3), registration (94 n.º 6), the pleading template
(99 n.º 3), the amount of the sanção pecuniária compulsória (artigo 169) and the liability regime
(artigo 159), and the substance of articles outside this batch to which these ones refer.
-/

namespace Law.Acts.Lei_15_2002.P002
open Law Law.Date Law.Processo.Administrativo

/-! ## 0. Periods -/

/-- Source: Lei 41/2013 [anexo] art. 138 n.ºs 1 e 2 (vigor 1900-01-01). Continuous period of `k`
days from event day `s`, for urgent proceedings, which are not suspended in férias: a last day on
which the courts are closed moves to the next working day. -/
def fimUrgente (s k : Nat) : Nat := Prazos.roll Prazos.calendario.opn (s + k)

/-- The same for non-urgent proceedings: `f` is the number of days of férias judiciais inside the
period, during which it is suspended. -/
def fimOrdinario (s k f : Nat) : Nat := Prazos.roll Prazos.calendario.opn (s + k + f)

theorem fimUrgente_bounds (s k : Nat) : s + k ≤ fimUrgente s k ∧ fimUrgente s k ≤ s + k + 9 := by
  obtain ⟨z, h1, h2, h3⟩ := Fiscal.CPPT.open_within_ten (s + k)
  have := Prazos.firstFrom_le_of _ Prazos.W _ z h1 h3
  exact ⟨Prazos.roll_ge _ _, Nat.le_trans this (by omega)⟩

theorem fimUrgente_mono (s : Nat) {k k' : Nat} (h : k ≤ k') : fimUrgente s k ≤ fimUrgente s k' :=
  Prazos.roll_mono _ (by omega)

/-- With no holiday on the nominal end or on the two days after it, the end moves at most two
days. -/
theorem fimUrgente_sem_feriados (s k : Nat)
    (h : ∀ z, s + k ≤ z → z ≤ s + k + 2 → Prazos.calendario.hol z = false) :
    fimUrgente s k ≤ s + k + 2 := by
  have hu : ∃ z, s + k ≤ z ∧ z ≤ s + k + 2 ∧ Prazos.wd z < 5 := by
    by_cases h0 : Prazos.wd (s + k) < 5
    · exact ⟨s + k, by omega, by omega, h0⟩
    by_cases h1 : Prazos.wd (s + k + 1) < 5
    · exact ⟨s + k + 1, by omega, by omega, h1⟩
    refine ⟨s + k + 2, by omega, by omega, ?_⟩
    unfold Prazos.wd at *
    omega
  obtain ⟨z, h1, h2, h3⟩ := hu
  have hz : Prazos.calendario.opn z = true :=
    (Bool.and_true _).trans (by simp [Prazos.Cal.biz, h3, h z h1 h2])
  exact Nat.le_trans (Prazos.firstFrom_le_of _ Prazos.W _ z h1 hz) h2

/-- Source: Lei 15/2002 [anexo] art. 58 n.º 2 (vigor 2019-11-16). The end `fim`, transferred from
the judicial holidays and from a day on which the courts are closed to the next working day. -/
def fimAtraso58 (fim : Nat) : Nat :=
  Prazos.roll (fun n => Prazos.calendario.opn n && !Prazos.calendario.fer n) fim

/-- Source: Lei 15/2002 [anexo] art. 58 n.º 2 (vigor 2019-11-16). End of a period to bring an action
whose raw end is `t`: with `transf`, an end in férias judiciais or on a day on which the courts are
closed is transferred; without it, only the latter moves (Lei 41/2013, art. 138 n.º 2). -/
def fimAcao (transf : Bool) (t : Date) : Nat :=
  if transf then fimAtraso58 (toDays t) else Prazos.roll Prazos.calendario.opn (toDays t)

/-- "Sessão … que tenha lugar após o despacho": the first session day strictly after `despacho`. -/
def primeiraSessao (sessoes : List Nat) (despacho : Nat) : Option Nat :=
  (sessoes.filter (despacho < ·)).min?

/-- One month (CC 279 c)) lasts 28 to 31 days, for every valid start date. -/
theorem addMonths1_bounds (t : Date) (h : VDate t) :
    toDays t + 28 ≤ toDays (addMonths t 1) ∧ toDays (addMonths t 1) ≤ toDays t + 31 := by
  rw [toDays_addMonths t 1 h.y h.m1 h.m12, toDays_eq_F t h]
  obtain ⟨y, m, d⟩ := t
  have hy := h.y; have hm1 := h.m1; have hm := h.m12; have hd := h.d1; have hdl := h.dle
  simp only at hy hm1 hm hd hdl ⊢
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨
    m = 11 ∨ m = 12 := by omega
  rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp only [daysInMonth, isLeap] at hdl ⊢ <;> unfold F leapCount at * <;> (repeat' split at *) <;>
    simp_all <;> omega

/-! ## 1. Audiência prévia: 87-B -/

/-- Purposes of the audiência prévia, alíneas a) to g) of CPTA 87-A n.º 1: a) conciliation, b) debate
when the judge intends to decide the merits, c) delimiting the dispute, d) despacho saneador, e) adequação
formal, f) objeto do litígio and temas da prova, g) programming the audiência final. -/
inductive Fim87A | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- "se destine apenas a": at least one purpose, all of them in `permitidos`. -/
def soFins (fins permitidos : List Fim87A) : Bool := !fins.isEmpty && fins.all (permitidos.contains ·)

inductive Regime87B
  /-- n.º 1: the hearing does not take place. -/
  | naoSeRealiza
  /-- n.º 2: the judge may dispense with it. -/
  | dispensavelMerito
  /-- n.º 3: the judge may dispense with it, making the orders in writing within 20 days. -/
  | dispensavelComDespacho
  /-- the hearing of 87-A is convened. -/
  | realizaSe
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 87-B n.º 1 a 3 (vigor 2019-11-16). Whether the hearing takes place:
not when it is clear that the case ends in the saneador on an exceção dilatória; dispensable when meant
only for b); dispensable, in actions that must go on, when meant only for d), e) and f). -/
def regime87B (findaPorExcecaoDilatoria deveProsseguir : Bool) (fins : List Fim87A) : Regime87B :=
  if findaPorExcecaoDilatoria then .naoSeRealiza
  else if soFins fins [.b] then .dispensavelMerito
  else if deveProsseguir && soFins fins [.d, .e, .f] then .dispensavelComDespacho
  else .realizaSe

/-- Source: Lei 15/2002 [anexo] art. 87-B n.º 3 (vigor 2019-11-16). Purposes for which the judge who
dispenses with the hearing makes written orders ("despacho para os fins indicados"); none unless the
case falls under n.º 3 and the judge uses the power. -/
def despachosN3 (dilatoria prossegue dispensa : Bool) (fins : List Fim87A) : List Fim87A :=
  if regime87B dilatoria prossegue fins = .dispensavelComDespacho ∧ dispensa then fins else []

/-- Source: Lei 15/2002 [anexo] art. 87-B n.º 3 (vigor 2019-11-16). Last day for those orders: 20 days
after the end of the articulados. -/
def fimDespachosN3 (termoArticulados ferias : Nat) : Nat := fimOrdinario termoArticulados 20 ferias

/-- Source: Lei 15/2002 [anexo] art. 87-B n.º 4 (vigor 2019-11-16). Orders about which a party may
complain by requesting a hearing: those for e), f) and g); not the saneador, d). -/
def reclamavel (fim : Fim87A) : Bool := [Fim87A.e, .f, .g].contains fim

/-- Source: Lei 15/2002 [anexo] art. 87-B n.º 4 (vigor 2019-11-16). A party notified on `notif` may
request the hearing on day `pedido`: within 10 days, against an order for e), f) or g). -/
def podeRequererAudiencia (fim : Fim87A) (notif pedido ferias : Nat) : Bool :=
  reclamavel fim && decide (notif ≤ pedido) && decide (pedido ≤ fimOrdinario notif 10 ferias)

/-- Source: Lei 15/2002 [anexo] art. 87-B n.º 4 (vigor 2019-11-16). The requested hearing "deve realizar-se
num dos 20 dias seguintes" (read: following the request). -/
def audienciaRequeridaEmTempo (pedido audiencia ferias : Nat) : Bool :=
  decide (pedido < audiencia) && decide (audiencia ≤ pedido + 20 + ferias)

/-- Source: Lei 15/2002 [anexo] art. 87-B n.º 4 (vigor 2019-11-16). What the requested hearing is for:
the questions raised and, accessorily, purpose c). Evidence requests may be changed there. -/
inductive ObjetoAudienciaRequerida | questoesSuscitadas | acessoriamenteFimC | alterarRequerimentosProbatorios
  deriving DecidableEq, Repr

/-- **Finding (87-B n.º 3 and 4 do not match).** n.º 4 lets a notified party complain "dos despachos
proferidos para os fins previstos nas alíneas e), f) e g)", but n.º 3 allows the judge to dispense with the
hearing only when it is meant "apenas" for d), e) and f), and to make orders only "para os fins
indicados". So no order for g) (programming the audiência final) ever arises from n.º 3, whatever the
purposes, and that part of n.º 4 is empty. The parallel CPC 593 expressly makes the judge issue the
programming order (n.º 2 d)), which is what its n.º 3 complaint refers to; the CPTA copied the complaint
but not that order. Reading: "apenas" and "fins indicados" taken literally, and n.º 4 read as
the follow-up to n.º 3. Not conclusive in effect: 88 n.º 5 and artigo 1 send to the CPC, so a programming order may
come from CPC 593 n.º 2 d) supletivamente, which would give n.º 4 g) content. -/
theorem despacho_g_fora_do_n3 (dil pros disp : Bool) (fins : List Fim87A) :
    reclamavel .g = true ∧ Fim87A.g ∉ despachosN3 dil pros disp fins := by
  refine ⟨rfl, ?_⟩
  unfold despachosN3
  split
  · rename_i h
    intro hg
    have h1 := h.1
    unfold regime87B at h1
    split at h1; · cases h1
    split at h1; · cases h1
    split at h1
    · rename_i h2
      simp only [soFins, Bool.and_eq_true, List.all_eq_true] at h2
      exact absurd (h2.2.2 _ hg) (by decide)
    · cases h1
  · simp

/-! ## 2. Evidence order and witness list: 89-A -/

/-- Source: Lei 15/2002 [anexo] art. 89-A n.º 1 (vigor 1900-01-01). The order identifying the objeto do
litígio and the temas da prova is made once the saneador is issued, if the action must go on. -/
def haDespachoDeProva (saneadorProferido deveProsseguir : Bool) : Bool := saneadorProferido && deveProsseguir

/-- Source: Lei 15/2002 [anexo] art. 89-A n.º 2 e 4 (vigor 1900-01-01). The parties may complain about the
order; orders and complaints may be oral only when made in an audiência prévia that is recorded, and
must then appear in the ata. n.º 2 sets no period (the residual 10 days of artigo 29 n.º 1 apply when the
complaint is written). -/
def formaOralAdmissivel (naAudienciaPrevia gravada : Bool) : Bool := naAudienciaPrevia && gravada

inductive ViaImpugnacao | recursoAutonomo | recursoDaDecisaoFinal
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 89-A n.º 3 (vigor 1900-01-01). The order deciding the complaints can
be challenged only in the appeal against the final decision. -/
def viaContraDespachoSobreReclamacoes (v : ViaImpugnacao) : Bool := v == .recursoDaDecisaoFinal

/-- Source: Lei 15/2002 [anexo] art. 89-A n.º 5 (vigor 1900-01-01). The witness list may be supplemented
or changed up to 20 days before the day on which the audiência final takes place. -/
def alteracaoRolEmTempo (dia audienciaFinal : Nat) : Bool := decide (dia + 20 ≤ audienciaFinal)

/-- Source: Lei 15/2002 [anexo] art. 89-A n.º 5 (vigor 1900-01-01). The opposing party, notified of the
change, may use the same faculty within 5 days. -/
def alteracaoContraparteEmTempo (notif dia ferias : Nat) : Bool :=
  decide (notif ≤ dia) && decide (dia ≤ fimOrdinario notif 5 ferias)

/-- Source: Lei 15/2002 [anexo] art. 89-A n.º 6 (vigor 1900-01-01). Witnesses named through a supplement or
change (by either party) must be brought by the party. -/
def parteDeveApresentar (indicadaPorAditamentoOuAlteracao : Bool) : Bool := indicadaPorAditamentoOuAlteracao

/-! ## 3. Audiência final and alegações: 91, 91-A -/

/-- Source: Lei 15/2002 [anexo] art. 91 n.º 1 (vigor 2015-12-01). There is an audiência final when there
are party statements, witness examination or oral clarifications by experts. -/
def haAudienciaFinal (depoimentosDeParte testemunhas esclarecimentosPeritos : Bool) : Bool :=
  depoimentosDeParte || testemunhas || esclarecimentosPeritos

/-- Source: Lei 15/2002 [anexo] art. 91 n.º 2 (vigor 2015-12-01). The hearing is held before a single
judge, except in a higher court. -/
def peranteJuizSingular (tribunalSuperior : Bool) : Bool := !tribunalSuperior

/-- Source: Lei 15/2002 [anexo] art. 91 n.º 3 (vigor 2015-12-01). Conciliation is attempted at the start,
if the cause is within the parties' power of disposal. -/
def tentaConciliacao (causaDisponivel : Bool) : Bool := causaDisponivel

/-- Evidence acts of 91 n.º 3 a) to d). -/
inductive ActoProva | depoimentosDeParte | exibicaoDeRegistos | esclarecimentosDosPeritos | inquiricaoDeTestemunhas
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 91 n.º 3 a) a d) (vigor 2015-12-01). Statutory order of the
evidence; the oral alegações, e), come after it. -/
def ordemLegal : List ActoProva :=
  [.depoimentosDeParte, .exibicaoDeRegistos, .esclarecimentosDosPeritos, .inquiricaoDeTestemunhas]

/-- Source: Lei 15/2002 [anexo] art. 91 n.º 3 e 4 (vigor 2015-12-01). A sequence of the evidence acts that
take place is proper if it follows the statutory order, or any order when the judge justifiably
changes it. -/
def ordemAdmissivel (alteracaoJustificada : Bool) (seq : List ActoProva) : Bool :=
  alteracaoJustificada || seq.isSublist ordemLegal

/-- Source: Lei 15/2002 [anexo] art. 91 n.º 4 (vigor 2015-12-01). Witnesses of both parties may be heard
simultaneously, on specific facts, when the judge finds it convenient for discovering the truth. -/
def audicaoSimultanea (convenienteParaAVerdade factosDeterminados : Bool) : Bool :=
  convenienteParaAVerdade && factosDeterminados

/-- Source: Lei 15/2002 [anexo] art. 91 n.º 3 e) (vigor 2015-12-01). Each lawyer may reply once in the
oral alegações. -/
def podeReplicar (replicasJaFeitas : Nat) : Bool := decide (replicasJaFeitas < 1)

inductive Alegacoes | orais | escritas
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 91 n.º 3 e) e n.º 5 (vigor 2015-12-01). Alegações when there is an
audiência final: oral, unless the matter is complex enough to justify written ones or any party does not
waive them. -/
def alegacoes91 (complexidadeJustifica algumaParteNaoPrescinde : Bool) : Alegacoes :=
  if complexidadeJustifica || algumaParteNaoPrescinde then .escritas else .orais

/-- Source: Lei 15/2002 [anexo] art. 91-A (vigor 1900-01-01). Evidence was taken without an audiência
final: the parties are notified, after the instrução, to submit written alegações. -/
def alegacoes91A (diligenciasDeProva audienciaFinal : Bool) : Option Alegacoes :=
  if diligenciasDeProva && !audienciaFinal then some .escritas else none

/-- Source: Lei 15/2002 [anexo] art. 91 n.º 5 (vigor 2015-12-01), art. 91-A (vigor 1900-01-01). Last day for
written alegações: a simultaneous period of 20 days, from the order at the end of the hearing (91 n.º 5) or
from the notification after the instrução (91-A). The same day for all parties. -/
def fimAlegacoesEscritas (inicio ferias : Nat) : Nat := fimOrdinario inicio 20 ferias

/-- The alegações of a case, joining 91 and 91-A. -/
def alegacoes (diligencias audiencia complexa naoPrescinde : Bool) : Option Alegacoes :=
  if audiencia then some (alegacoes91 complexa naoPrescinde) else alegacoes91A diligencias audiencia

/-- The two articles leave exactly one case without alegações: no hearing and no evidence measures. -/
theorem sem_alegacoes_iff (dil aud c n : Bool) :
    alegacoes dil aud c n = none ↔ aud = false ∧ dil = false := by
  cases dil <;> cases aud <;> simp [alegacoes, alegacoes91A]

/-! ## 4. Enlarged bench and reference to the STA: 93 -/

inductive Providencia93
  /-- n.º 1 a): all the judges of the court take part. -/
  | julgamentoAlargado
  /-- n.º 1 b): reference to the Supremo Tribunal Administrativo. -/
  | consultaSTA
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 93 n.º 1 e 3 (vigor 2019-11-16). The president of a tribunal
administrativo de círculo, of his own motion or on the proposal of the judge of the case, may adopt one of
the two measures when a new question of law raises serious difficulties and may come up in other cases;
the reference to the STA is excluded in urgent proceedings. n.º 3 is read as referring to n.º 1 b). -/
def podeAdotar (tribunalDeCirculo questaoNova dificuldadesSerias repetivelNoutrosLitigios urgente : Bool) :
    Providencia93 → Bool
  | .julgamentoAlargado => tribunalDeCirculo && questaoNova && dificuldadesSerias && repetivelNoutrosLitigios
  | .consultaSTA =>
    tribunalDeCirculo && questaoNova && dificuldadesSerias && repetivelNoutrosLitigios && !urgente

/-- `⌈2n/3⌉` or `⌊2n/3⌋`. -/
def doisTercos (porExcesso : Bool) (n : Nat) : Nat := if porExcesso then (2 * n + 2) / 3 else 2 * n / 3

/-- Source: Lei 15/2002 [anexo] art. 93 n.º 1 a) e n.º 2 (vigor 2019-11-16). Number of judges who take part
in a court with a quadro of `n` judges: all of them, but two thirds (including the judge of the case) when
`n` is above nine. The rounding is not stated. -/
def interv (porExcesso : Bool) (n : Nat) : Nat := if 9 < n then doisTercos porExcesso n else n

/-- Source: Lei 15/2002 [anexo] art. 93 n.º 1 a) (vigor 2019-11-16). Quorum: at least two thirds of the
judges called to take part must be present. -/
def temQuorum (chamados presentes : Nat) : Bool := decide (2 * chamados ≤ 3 * presentes)

/-- Source: Lei 15/2002 [anexo] art. 93 n.º 2 (vigor 2019-11-16). Result of the vote: in a tie the President
of the Court has the deciding vote. The sentence that gives it speaks of courts with more than nine
judges; in smaller ones 93 says nothing about a tie (`none`). -/
def resultado (quadro favor contra : Nat) (presidenteAFavor : Bool) : Option Bool :=
  if contra < favor then some true else if favor < contra then some false
  else if 9 < quadro then some presidenteAFavor else none

/-- Source: Lei 15/2002 [anexo] art. 93 n.º 1 b) (vigor 2019-11-16). The STA rules within three months
(counted here from the reference). -/
def fimPronunciaSTA (submissao : Date) : Date := addMonths submissao 3

/-- Source: Lei 15/2002 [anexo] art. 93 n.º 3 (vigor 2019-11-16). The reference may be refused in limine,
definitively, when three judges from among the oldest of the section find the requirements
unmet or the question of too little relevance. -/
def podeRecusarConsulta (pressupostosNaoPreenchidos escassaRelevancia : Bool) : Bool :=
  pressupostosNaoPreenchidos || escassaRelevancia

/-- Source: Lei 15/2002 [anexo] art. 93 n.º 1 b) e n.º 5 (vigor 2019-11-16). The ruling binds within the same
case; it does not bind the STA in later rulings on the matter outside that case. -/
def pronunciaVincula (mesmoProcesso : Bool) : Bool := mesmoProcesso

/-- With rounding up, the bench of a court with more than nine judges is smaller than the nine of a
nine-judge court exactly for 10, 11 and 12 judges. -/
theorem colegio_reduzido_excesso (n : Nat) (h : 9 < n) : interv true n < interv true 9 ↔ n ≤ 12 := by
  simp [interv, doisTercos, h]; omega

/-- With rounding down, exactly for 10 to 13 judges. -/
theorem colegio_reduzido_defeito (n : Nat) (h : 9 < n) : interv false n < interv false 9 ↔ n ≤ 13 := by
  simp [interv, doisTercos, h]; omega

/-! ## 5. The judgment: 94, 95 -/

/-- Source: Lei 15/2002 [anexo] art. 94 n.º 1 (vigor 2019-11-16). Day from which the case goes to the judge:
the end of the audiência final; or, where written alegações are due, the day they have been submitted or the
end of their period, whichever comes first. -/
def conclusao94 (fimAudiencia : Nat) (alegacoesEscritas : Option (Option Nat × Nat)) : Nat :=
  match alegacoesEscritas with
  | none => fimAudiencia
  | some (some apresentadas, fimPrazo) => min apresentadas fimPrazo
  | some (none, fimPrazo) => fimPrazo

/-- Source: Lei 15/2002 [anexo] art. 94 n.º 1 (vigor 2019-11-16). Judgment within 30 days of the conclusão. -/
def fimSentenca (conclusao ferias : Nat) : Nat := fimOrdinario conclusao 30 ferias

/-- Source: Lei 15/2002 [anexo] art. 94 n.º 4 (vigor 2019-11-16). The judge weighs the evidence freely, except
facts that need a special formality, that can be proved only by documents, or that are fully proved (by
documents, agreement or confession). -/
def livreApreciacao (exigeFormalidadeEspecial soPorDocumentos plenamenteProvado : Bool) : Bool :=
  !(exigeFormalidadeEspecial || soPorDocumentos || plenamenteProvado)

/-- Source: Lei 15/2002 [anexo] art. 94 n.º 5 (vigor 2019-11-16). Summary reasoning is allowed when the
question of law is simple (for instance already decided uniformly and repeatedly) or the claim is manifestly
unfounded; it may just refer to an earlier decision, of which a copy is attached. -/
def fundamentacaoSumaria (questaoSimples manifestamenteInfundada : Bool) : Bool :=
  questaoSimples || manifestamenteInfundada

/-- Source: Lei 15/2002 [anexo] art. 95 n.º 1 (vigor 2015-12-01). Questions the judgment may deal with: those
raised by the parties and those the law allows or requires to be known ex officio. -/
def podeConhecer (submetidaPelasPartes leiPermiteOficioso leiImpoeOficioso : Bool) : Bool :=
  submetidaPelasPartes || leiPermiteOficioso || leiImpoeOficioso

/-- Source: Lei 15/2002 [anexo] art. 95 n.º 1 (vigor 2015-12-01). Questions it must decide. -/
def deveDecidir (submetidaPelasPartes leiImpoeOficioso : Bool) : Bool :=
  submetidaPelasPartes || leiImpoeOficioso

/-- What a money judgment orders: an amount now, and possibly a remainder to be liquidated later. -/
structure Condenacao where
  imediata : Cents
  restoALiquidar : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 95 n.º 2 (vigor 2015-12-01). No more than the claim may be
awarded. If the amount owed is established (`some x`) it is awarded up to the claim; if not, the
court orders payment of what is later liquidated, with immediate condemnation in the part already
liquid. Nothing is left to liquidate once the liquid part reaches the claim. -/
def condenar (pedido : Cents) (apurado : Option Cents) (parteLiquida : Cents) : Condenacao :=
  match apurado with
  | some x => ⟨min pedido x, false⟩
  | none => ⟨min pedido parteLiquida, decide (parteLiquida < pedido)⟩

/-- A liquid part equal to the claim leaves no remainder; a smaller one does. -/
example : condenar 100 none 100 = ⟨100, false⟩ ∧ condenar 100 none 60 = ⟨60, true⟩ := by
  decide

/-- Source: Lei 15/2002 [anexo] art. 95 n.º 2 (vigor 2015-12-01). Nor may the object differ from the one
claimed. -/
def objetoAdmissivel (mesmoObjetoDoPedido : Bool) : Bool := mesmoObjetoDoPedido

/-- The immediate award never exceeds the claim. -/
theorem condenar_le_pedido (p : Cents) (a : Option Cents) (l : Cents) : (condenar p a l).imediata ≤ p := by
  cases a <;> exact Int.min_le_left _ _

inductive Dever95_3 | pronunciarSe | identificar | nenhum
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 95 n.º 3 (vigor 2015-12-01). In impugnation proceedings the court must rule
on every ground of invalidity invoked, unless it cannot obtain the indispensable elements, and must identify
existing grounds that were not alleged. -/
def deverSobreCausa (invocada existente dispoeDosElementos : Bool) : Dever95_3 :=
  if invocada then (if dispoeDosElementos then .pronunciarSe else .nenhum)
  else if existente then .identificar else .nenhum

/-- Source: Lei 15/2002 [anexo] art. 95 n.º 3 (vigor 2015-12-01). For a ground not alleged, when the
contraditório requires it, the parties are first heard in complementary alegações, for a common period of
10 days from `notif`; `none` = no hearing needed. -/
def fimAlegacoesComplementares (d : Dever95_3) (contraditorioExige : Bool) (notif ferias : Nat) : Option Nat :=
  if d = .identificar ∧ contraditorioExige then some (fimOrdinario notif 10 ferias) else none

/-- Source: Lei 15/2002 [anexo] art. 95 n.º 4 (vigor 2015-12-01). When the judgment orders acts, norms or other
duties, the court may of its own motion set a period to comply, which may be extended in justified cases. -/
def prazoDeCumprimento (fixado prorrogacao : Nat) (casoJustificado : Bool) : Nat :=
  if casoJustificado then fixado + prorrogacao else fixado

/-- Source: Lei 15/2002 [anexo] art. 95 n.º 4 (vigor 2015-12-01). And it may impose a sanção pecuniária
compulsória (terms of artigo 169) when justified. -/
def podeImporSancao95 (impoeDeverAAdministracao justificaSe : Bool) : Bool :=
  impoeDeverAAdministracao && justificaSe

inductive Pronuncia95
  /-- the court may determine the content of the act. -/
  | determinaConteudo
  /-- n.º 5: it may not, but must spell out the constraints to be observed. -/
  | explicitaVinculacoes
  /-- n.º 6: it asks the Administration for a reasoned proposal before judgment. -/
  | pedeProposta
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 95 n.º 5 e 6 (vigor 2015-12-01). Claims that involve valorações próprias
da função administrativa: if the case does not show a single legally possible action, the court only spells
out the constraints; if the legal framework would allow it to specify the content but the facts
gathered are not enough, it first asks the Administration for a proposal. -/
def pronuncia95 (valoracoesProprias soUmaAtuacaoPossivel quadroPermiteEspecificar factosSuficientes : Bool) :
    Pronuncia95 :=
  if valoracoesProprias && !soUmaAtuacaoPossivel then
    if quadroPermiteEspecificar && !factosSuficientes then .pedeProposta else .explicitaVinculacoes
  else .determinaConteudo

/-- Source: Lei 15/2002 [anexo] art. 95 n.º 6 (vigor 2015-12-01). The Administration has 20 days from the
notification to submit the proposal; the other intervenientes are then heard. -/
def fimProposta (notif ferias : Nat) : Nat := fimOrdinario notif 20 ferias

/-- Source: Lei 15/2002 [anexo] art. 95 n.º 7 (vigor 2015-12-01). A complementary liquidation phase takes place
when damages were claimed and the case lacks the elements to liquidate them. -/
def haFaseDeLiquidacao (pedidoDeIndemnizacao faltamElementos : Bool) : Bool :=
  pedidoDeIndemnizacao && faltamElementos

/-- Source: Lei 15/2002 [anexo] art. 95 n.º 7 (vigor 2015-12-01). In that phase the parties are heard for 10
days each: one period per party, each counted from that party's own notification. -/
def fimAudicaoLiquidacao (notificacoes : List Nat) (ferias : Nat) : List Nat :=
  notificacoes.map (fimOrdinario · 10 ferias)

/-! ## 6. Procedural periods of the urgent actions compared: 98 n.º 4, 99 n.º 5, 102 n.º 5 -/

/-- Procedural acts with their own period. -/
inductive Fase | contestacao | alegacoes | decisao | outro
  deriving DecidableEq, Repr

/-- Ordinary action: contestação 30 days (artigo 82 n.º 1), written alegações 20 (91 n.º 5, 91-A), judgment 30
(94 n.º 1), anything else 10 (artigo 29 n.º 1 and 4). -/
def prazoComum : Fase → Nat
  | .contestacao => 30 | .alegacoes => 20 | .decisao => 30 | .outro => 10

/-- Source: Lei 15/2002 [anexo] art. 98 n.º 4 (vigor 2015-12-01). Electoral litigation: 5 days for the
contestação, 5 for the decision (or for the relator to submit the case to judgment), 3 for the rest. -/
def prazo98 : Fase → Nat
  | .contestacao => 5 | .decisao => 5 | .alegacoes => 3 | .outro => 3

/-- Source: Lei 15/2002 [anexo] art. 99 n.º 5 (vigor 2019-11-16). Mass procedures: 20 days for the contestação,
30 for the decision (or the relator's order submitting the case to judgment), 10 for the rest. -/
def prazo99 : Fase → Nat
  | .contestacao => 20 | .decisao => 30 | .alegacoes => 10 | .outro => 10

/-- Source: Lei 15/2002 [anexo] art. 102 n.º 5 (vigor 2021-06-20). Pre-contractual litigation: 20 days for the
contestação and for the alegações, when there are any, 10 for the decision (or to submit the case to judgment),
5 for the rest. -/
def prazo102 : Fase → Nat
  | .contestacao => 20 | .alegacoes => 20 | .decisao => 10 | .outro => 5

/-- Mass procedures are urgent (artigo 36 n.º 1 b)), yet no period of 99 n.º 5 is shorter than half the ordinary
one, the default that artigo 36 n.º 4 gives to urgent proceedings of special laws; all but the alegações are strictly
longer than that half, and the decision keeps the ordinary 30 days. -/
theorem massa_mais_lenta_que_metade :
    (∀ f, prazoComum f ≤ 2 * prazo99 f) ∧
    (∀ f, prazoComum f < 2 * prazo99 f ↔ f ≠ .alegacoes) ∧ prazo99 .decisao = prazoComum .decisao := by
  refine ⟨fun f => ?_, fun f => ?_, rfl⟩ <;> cases f <;> decide

/-! ## 7. Electoral litigation: 98 -/

/-- Source: Lei 15/2002 [anexo] art. 98 n.º 1 (vigor 2015-12-01). Who may sue: whoever is a voter or eligible in
the election; for an omission in the rolls or lists, also the person whose registration was omitted. -/
def legitimidade98 (eleitor elegivel acaoPorOmissaoNosCadernos inscricaoOmitida : Bool) : Bool :=
  eleitor || elegivel || (acaoPorOmissaoNosCadernos && inscricaoOmitida)

/-- Source: Lei 15/2002 [anexo] art. 98 n.º 2 (vigor 2015-12-01). Last day to sue: seven days from the day on
which the act or omission could be known, unless a special provision (`especial`) sets another period. -/
def fimPropositura98 (transf : Bool) (especial : Option Nat) (conhecimentoPossivel : Date) : Nat :=
  fimAcao transf (conhecimentoPossivel.addDays (especial.getD 7))

/-- Seven days from 27 March 2026 end on Good Friday, in the Easter judicial holidays: the 6th of
April, or the 7th with the transfer. Seven days from 3 June end on the 10th, a holiday. -/
example : [true, false].map (fimPropositura98 · none ⟨2026, 3, 27⟩) =
      [toDays ⟨2026, 4, 7⟩, toDays ⟨2026, 4, 6⟩] ∧
    fimPropositura98 false none ⟨2026, 6, 3⟩ = toDays ⟨2026, 6, 11⟩ := by
  decide +kernel

/-- Earlier acts whose non-challenge precludes: 98 n.º 3. -/
inductive AtoAnterior98
  /-- exclusion, inclusion or omission of voters or eligible persons in the rolls. -/
  | cadernosEleitorais
  /-- another act prior to the election; `eficaciaExterna` says whether it has external effect. -/
  | anteriorAoAtoEleitoral (eficaciaExterna : Bool)
  /-- an electoral act adopted in a chain of linked procedures. -/
  | atoEleitoralEncadeado
  deriving DecidableEq, Repr

def AtoAnterior98.abrangido : AtoAnterior98 → Bool
  | .anteriorAoAtoEleitoral ext => ext
  | _ => true

/-- Source: Lei 15/2002 [anexo] art. 98 n.º 3 (vigor 2015-12-01). Whether a later decision may be attacked on a
given ground: the ground is lost if it is an illegality of an earlier covered act that the person did
not challenge; own defects of the later decision (`none`) stay open. -/
def fundamentoAdmissivel98 (ilegalidadeDe : Option AtoAnterior98) (reagiuContraEle : Bool) : Bool :=
  match ilegalidadeDe with
  | none => true
  | some a => !a.abrangido || reagiuContraEle

/-- Source: Lei 15/2002 [anexo] art. 98 n.º 5 (vigor 2015-12-01). In higher courts, a case not decided by the relator
is judged, without vistos, in the first session after the order of n.º 4 b). -/
def julgamento98 (tribunalSuperior decididoPeloRelator : Bool) (sessoes : List Nat) (despacho : Nat) : Option Nat :=
  if !tribunalSuperior || decididoPeloRelator then none else primeiraSessao sessoes despacho

/-! ## 8. Mass procedures: 99 -/

inductive Dominio99 | concursoDePessoal | realizacaoDeProvas | recrutamento | outro
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 99 n.º 1 (vigor 2019-11-16). Actions on the performance or omission of
administrative acts in procedures with more than 50 participants, in the three listed domains, or in other
cases set by special law. -/
def massa (participantes : Nat) (dom : Dominio99) (leiEspecial : Bool) : Bool :=
  leiEspecial || (decide (50 < participantes) && dom != .outro)

/-- Source: Lei 15/2002 [anexo] art. 99 n.º 2 (vigor 2019-11-16). Raw end of the period to sue: one month, unless the
law provides otherwise (`especial`, in months). Literally it covers every action of the section, with no
exception for null acts. -/
def fimPropositura99 (especial : Option Nat) (inicio : Date) : Date := addMonths inicio (especial.getD 1)

/-- Source: Lei 15/2002 [anexo] art. 99 n.º 2 (vigor 2019-11-16). Last day to sue: the raw end,
transferred as in `fimAcao`. -/
def fimTransferido99 (transf : Bool) (especial : Option Nat) (inicio : Date) : Nat :=
  fimAcao transf (fimPropositura99 especial inicio)

/-- The month ends on 10 June 2026, a holiday, and on 20 July, in the judicial holidays. -/
example : fimTransferido99 false none ⟨2026, 5, 10⟩ = toDays ⟨2026, 6, 11⟩ ∧
    [true, false].map (fimTransferido99 · none ⟨2026, 6, 20⟩) =
      [toDays ⟨2026, 9, 1⟩, toDays ⟨2026, 7, 20⟩] := by
  decide +kernel

/-- Raw end of the period for an interested party (not the Ministério Público) to challenge an annullable act:
99 n.º 2 in mass procedures, artigo 58 n.º 1 b) (three months) otherwise. -/
def fimImpugnacaoAnulavel (participantes : Nat) (dom : Dominio99) (inicio : Date) : Date :=
  if massa participantes dom false then fimPropositura99 none inicio else addMonths inicio 3

/-- From 50 to 51 participants the period to challenge an annullable act in a covered domain drops by at least 58 days, for
every valid start date (raw ends, before any transfer out of férias or weekends). -/
theorem massa_perde_58_dias (t : Date) (h : VDate t) (dom : Dominio99) (hd : dom ≠ .outro) :
    toDays (fimImpugnacaoAnulavel 51 dom t) + 58 ≤ toDays (fimImpugnacaoAnulavel 50 dom t) := by
  have h1 := addMonths1_bounds t h
  have h3 := addMonths3_ge89 t h
  have e1 : fimImpugnacaoAnulavel 51 dom t = addMonths t 1 := by
    cases dom <;> first | rfl | exact absurd rfl hd
  have e2 : fimImpugnacaoAnulavel 50 dom t = addMonths t 3 := by
    cases dom <;> rfl
  rw [e1, e2]; omega

/-- Source: Lei 15/2002 [anexo] art. 99 n.º 2 (vigor 2019-11-16). Unless the law provides otherwise, the court is that of the
seat of the defendant. -/
def tribunalCompetente99 {T : Type} (especial : Option T) (sedeDaDemandada : T) : T := especial.getD sedeDaDemandada

/-- Source: Lei 15/2002 [anexo] art. 99 n.º 4 (vigor 2019-11-16). Several actions (given by their case numbers) on the
same procedure that meet the requirements of coligação and cumulação must be joined to the one brought first
(the lowest number, artigo 28 n.º 2; its exception for dependent claims is not modelled). `none` = no joinder. -/
def apensarA (mesmoProcedimento pressupostosColigacaoCumulacao : Bool) (processos : List Nat) : Option Nat :=
  if mesmoProcedimento && pressupostosColigacaoCumulacao && decide (2 ≤ processos.length) then processos.min? else none

/-- Source: Lei 15/2002 [anexo] art. 99 n.º 6 (vigor 2019-11-16). In higher courts, a case not decided by the relator is
judged, without vistos, in the first session after the order of n.º 5 b). (The text says "alínea b) do número
anterior", which is n.º 5 b).) -/
def julgamento99 (tribunalSuperior decididoPeloRelator : Bool) (sessoes : List Nat) (despacho : Nat) : Option Nat :=
  if !tribunalSuperior || decididoPeloRelator then none else primeiraSessao sessoes despacho

/-- Source: Lei 15/2002 [anexo] art. 99 n.º 7 (vigor 2019-11-16). When other claims are cumulated with the challenge or
condemnation, the judge must attend to artigo 4 n.º 4 (deciding the main claim first when complexity justifies it);
`true` = instruction and decision of the cumulated claims must be autonomous, which n.º 7 requires when there was
joinder under n.º 4. -/
def cumuladosAutonomos (outrosPedidosCumulados houveApensacao : Bool) : Bool :=
  outrosPedidosCumulados && houveApensacao

/-! ## 9. Pre-contractual litigation: 101, 102, 103-A -/

/-- Source: Lei 15/2002 [anexo] art. 101 (vigor 2015-12-01). Raw end of the period to sue: one month from `inicio`,
for anyone with standing under the general rules. `inicio` is the start given by artigo 59 (for addressees, the
notification). -/
def fimBase101 (inicio : Date) : Date := addMonths inicio 1

/-- Late-filing cases of artigo 58 n.º 3: a) justo impedimento, b) error induced by the Administration (with the date it
ceased), c) excusable delay (with the date of the act or publication; the year is over after its last day, as in CC 279 c)). -/
inductive Atraso58 | justoImpedimento | erroInduzido (cessacao : Date) | desculpavel (ato : Date)

/-- Source: Lei 15/2002 [anexo] art. 58 n.º 3 (vigor 2019-11-16). Whether an action filed on day `d`
is admitted after the period. -/
def Atraso58.admite : Atraso58 → Nat → Bool
  | .justoImpedimento, _ => true
  | .erroInduzido c, d => decide (d ≤ fimAtraso58 (toDays (addMonths c 3)))
  | .desculpavel a, d => decide (d ≤ fimAtraso58 (toDays (addMonths a 12)))

/-- The three months end on 12 August 2025 and the year on the 5th, in the judicial holidays: the
last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (fun d =>
      ((Atraso58.erroInduzido ⟨2025, 5, 12⟩).admite (toDays d),
        (Atraso58.desculpavel ⟨2024, 8, 5⟩).admite (toDays d))) =
    [(true, true), (false, false)] := by
  decide +kernel

/-- Source: Lei 15/2002 [anexo] art. 101 e art. 59 n.º 4 (vigor 2015-12-01), art. 58 n.º 2 (vigor
2019-11-16). Last day of the month to sue, once the `suspensos` days of an administrative challenge
are added, transferred from the judicial holidays and from a day on which the courts are closed. -/
def fimMes101 (inicio : Date) (suspensos : Nat) : Nat :=
  fimAtraso58 (toDays (fimBase101 inicio) + suspensos)

/-- The month ends on Friday, 25 April 2025, a holiday, and on 28 July 2027, in the judicial
holidays: the last days are 28 April and 1 September. -/
example : fimMes101 ⟨2025, 3, 25⟩ 0 = toDays ⟨2025, 4, 28⟩ ∧
    fimMes101 ⟨2027, 6, 28⟩ 0 = toDays ⟨2027, 9, 1⟩ := by
  decide +kernel

/-- What "à contagem do prazo o disposto no n.º 3 do artigo 58.º" brings in. -/
inductive Leitura101
  /-- literal: the present n.º 3 (admission after the period). -/
  | n3Literal
  /-- the counting rule, now in n.º 2 (CC 279 and transfer out of férias). -/
  | n2Contagem
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 101 (vigor 2015-12-01). Whether an action filed on day `d` is
in time. Literal reading: one month, or one of the late-filing cases of artigo 58 n.º 3. Counting
reading: one month, and no late filing. -/
def tempestiva101 (l : Leitura101) (inicio : Date) (atraso : Option Atraso58) (d : Nat) : Bool :=
  match l with
  | .n3Literal => decide (d ≤ fimMes101 inicio 0) || (atraso.any (·.admite d))
  | .n2Contagem => decide (d ≤ fimMes101 inicio 0)

/-- Source: Lei 15/2002 [anexo] art. 101 (vigor 2015-12-01). Artigo 60 n.º 3 applied to the month: a
request for the missing items, within 30 continuous days and while the month still runs, interrupts
the period, which runs again from the day they are supplied. `suspensos` = days of suspension
(59 n.º 4) up to the request; `pedido60` = (day of the request, date of supply). -/
def inicio101 (notif : Date) (suspensos : Nat) (pedido60 : Option (Nat × Date)) : Date :=
  match pedido60 with
  | some (p, satisfeito) =>
    if toDays notif ≤ p ∧ p ≤ toDays notif + 30 ∧ p ≤ fimMes101 notif suspensos then satisfeito
    else notif
  | none => notif

/-- Notified on 31 January 2027, the month ends on Monday 1 March: a request on that day interrupts
it; one on 2 March, still within the 30 days, has nothing left to interrupt. -/
example :
    inicio101 ⟨2027, 1, 31⟩ 0 (some (toDays ⟨2027, 3, 1⟩, ⟨2027, 3, 10⟩)) = ⟨2027, 3, 10⟩ ∧
    inicio101 ⟨2027, 1, 31⟩ 0 (some (toDays ⟨2027, 3, 2⟩, ⟨2027, 3, 10⟩)) = ⟨2027, 1, 31⟩ := by
  decide +kernel

/-- With 10 days of suspension the month still runs on 2 March, so the same request interrupts it
and the period runs again from 10 March. -/
example :
    inicio101 ⟨2027, 1, 31⟩ 10 (some (toDays ⟨2027, 3, 2⟩, ⟨2027, 3, 10⟩)) = ⟨2027, 3, 10⟩ := by
  decide +kernel

/-- **Finding (ambiguous cross-reference).** 101 says «sendo aplicável à contagem do prazo o
disposto no n.º 3 do artigo 58.º», which counts nothing: it admits actions «para além do prazo». The
counting rule is 58 n.º 2. (It was n.º 3 in the text of Lei 4-A/2003, but 101 then had no reference
to 58; DL 214-G/2015 added it with the present numbering, so it may be meant literally.) The
readings part when there is a ground for late filing: notified on 1 March 2027 with an excusable
delay, an action of 1 October is in time only under the literal one. 97 n.º 1 applies the chapter
that contains the whole of 58 in what does not conflict, which softens the gap but does not fix the
reference. -/
theorem remissao101_diverge_no_atraso :
    tempestiva101 .n3Literal ⟨2027, 3, 1⟩ (some (.desculpavel ⟨2027, 3, 1⟩))
        (toDays ⟨2027, 10, 1⟩) = true ∧
      tempestiva101 .n2Contagem ⟨2027, 3, 1⟩ (some (.desculpavel ⟨2027, 3, 1⟩))
        (toDays ⟨2027, 10, 1⟩) = false := by
  decide +kernel

/-- With no ground for late filing the two readings agree. -/
theorem leituras101_iguais_sem_atraso (inicio : Date) (d : Nat) :
    tempestiva101 .n3Literal inicio none d = tempestiva101 .n2Contagem inicio none d := by
  simp [tempestiva101]

/-- The 30-day request of artigo 60 n.º 3 was designed for a three-month period. Applied to the one month of 101: counted
in dias úteis it always outlasts the month; counted continuously it does so when the month has fewer than 30 days.
Without a suspension (59 n.º 4), a request made in that excess comes when the month is already over
and there is nothing left to interrupt (`inicio101`), unless the end of the month passed to a later
day (`fimMes101`): notified on 22 February 2027, a request of 23 March still interrupts. -/
theorem janela60_excede_mes (t : Date) (h : VDate t) :
    toDays (fimBase101 t) < Prazos.cpaEnd Prazos.calendario false (toDays t) 30 ∧
    toDays (fimBase101 ⟨2027, 1, 31⟩) < toDays ⟨2027, 1, 31⟩ + 30 := by
  refine ⟨?_, by decide⟩
  have := addMonths1_bounds t h
  have := Prazos.cpa_weekend_floor Prazos.calendario (toDays t) 30 (by omega)
  unfold fimBase101; omega

/-- The month from 22 February 2027 ends in the Easter judicial holidays and passes to 30 March. -/
example : inicio101 ⟨2027, 2, 22⟩ 0 (some (toDays ⟨2027, 3, 23⟩, ⟨2027, 3, 31⟩)) =
    ⟨2027, 3, 31⟩ := by
  decide +kernel

inductive Liminar102
  | indeferimento
  /-- admission, with citation of the defendant and the contrainteressados; `advertencia` = warning about the automatic
  stay of 103-A n.º 1. -/
  | citacao (advertencia : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 102 n.º 2 e 3 (vigor 2021-06-20). The despacho liminar: rejection when the
pressupostos processuais are manifestly absent or the claims manifestly unfounded; otherwise citation, with the warning
when the requirements of 103-A n.º 1 are met. -/
def liminar102 (manifestaFaltaPressupostos manifestaFaltaFundamento efeito103A : Bool) : Liminar102 :=
  if manifestaFaltaPressupostos || manifestaFaltaFundamento then .indeferimento else .citacao efeito103A

/-- Source: Lei 15/2002 [anexo] art. 102 n.º 2 (vigor 2021-06-20). Latest hour for that order, 48 hours after the case goes to the
judge at hour `h`. -/
def horaLimiteLiminar102 (h : Nat) : Nat := h + 48

/-- Readings of "no caso de ser requerida ou produzida prova com a contestação". -/
inductive Leitura102
  /-- "com a contestação" goes with both participles. -/
  | soContestacao
  /-- it goes only with "produzida": evidence requested by any party is enough. -/
  | provaRequeridaPorQualquer
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 102 n.º 4 (vigor 2021-06-20). Whether alegações are admissible. -/
def alegacoesAdmissiveis102 (l : Leitura102) (requeridaNaContestacao produzidaNaContestacao requeridaNaPeticao : Bool) : Bool :=
  match l with
  | .soContestacao => requeridaNaContestacao || produzidaNaContestacao
  | .provaRequeridaPorQualquer => requeridaNaContestacao || produzidaNaContestacao || requeridaNaPeticao

/-- The readings differ exactly when only the claimant asked for evidence: the literal one then denies alegações even though
evidence may be taken. -/
theorem alegacoes102_divergem_iff (rc pc rp : Bool) :
    alegacoesAdmissiveis102 .soContestacao rc pc rp ≠ alegacoesAdmissiveis102 .provaRequeridaPorQualquer rc pc rp ↔
      rp = true ∧ rc = false ∧ pc = false := by
  revert rc pc rp; decide

/-- Source: Lei 15/2002 [anexo] art. 102 n.º 6 (vigor 2021-06-20). The object may be extended to the challenge of the contract, on
the terms of artigo 63: up to the close of the discussion at first instance, when the contract is concluded while the
case is pending. -/
def podeAmpliarAoContrato (contratoCelebradoNaPendencia discussaoEncerrada : Bool) : Bool :=
  contratoCelebradoNaPendencia && !discussaoEncerrada

/-- Source: Lei 15/2002 [anexo] art. 102 n.º 7 (vigor 2021-06-20). The court may opt for a public hearing on fact and law, of its own
motion or at the request of any party, when it finds it advisable for a quicker clarification. -/
def podeAudienciaPublica (aconselhavel : Bool) : Bool := aconselhavel

/-- Source: Lei 15/2002 [anexo] art. 102 n.º 8 e 9 (vigor 2021-06-20). When the court replaces the claim by the indemnity procedure
of artigos 45 and 45-A: when their requirements are met (n.º 8); and when, a claim on the invalidity of the contract for breach of
the rules on its formation having been cumulated, the court sets that invalidity aside after weighing the interests
(n.º 9). -/
def aplicaRegime45 (pressupostos45ou45A cumuladoPedidoInvalidadeContrato afastaInvalidade : Bool) : Bool :=
  pressupostos45ou45A || (cumuladoPedidoInvalidadeContrato && afastaInvalidade)

/-- What the automatic stay suspends. -/
inductive Suspenso103A | efeitosDoAto | execucaoDoContrato
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 103-A n.º 1 (vigor 2021-06-20) e art. 58 n.º 2 (vigor
2019-11-16). Last day to bring the action with an automatic stay: 10 dias úteis from the last
notification, transferred from the judicial holidays. -/
def fimSuspensivo103A (ultima : Nat) : Nat :=
  fimAtraso58 (Prazos.cpaEnd Prazos.calendario false ultima 10)

/-- Notified on 3 July 2026, the 10th dia útil is the 17th, in the judicial holidays. -/
example : fimSuspensivo103A (toDays ⟨2026, 7, 3⟩) = toDays ⟨2026, 9, 1⟩ := by decide +kernel

/-- Source: Lei 15/2002 [anexo] art. 103-A n.º 1 (vigor 2021-06-20). Automatic stay: the action challenges an adjudicação, the
procedure is one to which CCP artigo 95 n.º 3 or artigo 104 n.º 1 a) (10-day standstill) applies, and it is brought within 10
dias úteis of the notification of the adjudicação to all the concorrentes, so counted from the last one notified. It
suspends the effects of the act or, if the contract has been concluded, its execution. -/
def efeitoSuspensivo (impugnaAdjudicacao procedimentoComStandstill : Bool) (notificacoes : List Nat) (propositura : Nat)
    (contratoCelebrado : Bool) : Option Suspenso103A :=
  match notificacoes.max? with
  | none => none
  | some ultima =>
    if impugnaAdjudicacao && procedimentoComStandstill &&
        decide (propositura ≤ fimSuspensivo103A ultima) then
      some (if contratoCelebrado then .execucaoDoContrato else .efeitosDoAto)
    else none

/-- Source: Lei 15/2002 [anexo] art. 103-A n.º 2 e 3 (vigor 2021-06-20). Request to lift the stay, made by the defendant or a
contrainteressado while the action is pending: the claimant has 5 days from `notif` to answer. -/
def fimResposta103A (notif : Nat) : Nat := fimUrgente notif 5

/-- Source: Lei 15/2002 [anexo] art. 103-A n.º 3 (vigor 2021-06-20). The judge decides at most 7 days after the absolutely
indispensable evidence measures. -/
def fimDecisao103A (fimDiligencias : Nat) : Nat := fimUrgente fimDiligencias 7

/-- Source: Lei 15/2002 [anexo] art. 103-A n.º 4 (vigor 2021-06-20). The stay is lifted when, all interests weighed, the harm of
keeping it is greater than the harm of lifting it (amounts stand for the court's weighing). On a tie it stays. -/
def levantaSuspensao (prejuizoDaManutencao prejuizoDoLevantamento : Int) : Bool :=
  decide (prejuizoDoLevantamento < prejuizoDaManutencao)

/-- When all concorrentes were notified on the same day `t`, an action filed after the period of
103-A n.º 1 and within the month of 101 is admissible but suspends nothing. -/
theorem janela_sem_suspensao (t : Date) (d : Nat) (contrato : Bool)
    (h1 : fimSuspensivo103A (toDays t) < d)
    (h2 : d ≤ toDays (fimBase101 t)) (a : Option Atraso58) :
    efeitoSuspensivo true true [toDays t] d contrato = none ∧
    tempestiva101 .n3Literal t a d = true := by
  have b3 : toDays (fimBase101 t) ≤ fimMes101 t 0 := by
    unfold fimMes101 fimAtraso58
    exact Prazos.roll_ge _ _
  refine ⟨?_, ?_⟩
  · have : ¬ d ≤ fimSuspensivo103A (toDays t) := by omega
    simp [efeitoSuspensivo, this]
  · have : d ≤ fimMes101 t 0 := by omega
    simp [tempestiva101, this]

/-- Notified on 1 June 2026, with Corpo de Deus and 10 June among the days, the stay is had up to
the 17th; an action of the 18th is still in time and suspends nothing. -/
example : [17, 18].map (fun d => efeitoSuspensivo true true [toDays ⟨2026, 6, 1⟩]
        (toDays ⟨2026, 6, d⟩) false) = [some .efeitosDoAto, none] ∧
    tempestiva101 .n3Literal ⟨2026, 6, 1⟩ none (toDays ⟨2026, 6, 18⟩) = true := by
  decide +kernel

/-! ## 10. Intimação for information, consultation or certificates: 105, 107, 108 -/

/-- Source: Lei 15/2002 [anexo] art. 105 n.º 1 (vigor 2015-12-01). Proper defendant: the public legal person, ministry or regional
secretariat whose organs are competent to give the information or consultation or issue the certificate. -/
def demandadaCorreta105 (orgaosCompetentesParaOPedido : Bool) : Bool := orgaosCompetentesParaOPedido

inductive Facto105 | decursoDoPrazoLegal | indeferimento | satisfacaoParcial
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 105 n.º 2 (vigor 2015-12-01). For the right to procedural information or of access to
administrative archives and records, the request must be made within 20 days of any of: the legal period passing without
satisfaction, refusal, partial satisfaction. Each fact is read as opening its own 20 days ("qualquer dos seguintes factos").
For other rights (`false`) n.º 2 sets no period. -/
def tempestiva105 (informacaoProcedimentalOuArquivo : Bool) (factos : List (Facto105 × Nat)) (d : Nat) : Bool :=
  !informacaoProcedimentalOuArquivo ||
    factos.any fun f => decide (f.2 ≤ d) && decide (d ≤ fimAtraso58 (f.2 + 20))

/-- Refused on 21 May 2026, the 20th day is 10 June, a holiday; refused on 1 July, the 20th day is
in the judicial holidays. -/
example :
    let aTempo := fun (facto pedido : Date) =>
      tempestiva105 true [(.indeferimento, toDays facto)] (toDays pedido)
    aTempo ⟨2026, 5, 21⟩ ⟨2026, 6, 11⟩ = true ∧ aTempo ⟨2026, 5, 21⟩ ⟨2026, 6, 12⟩ = false ∧
      aTempo ⟨2026, 7, 1⟩ ⟨2026, 9, 1⟩ = true ∧ aTempo ⟨2026, 7, 1⟩ ⟨2026, 9, 2⟩ = false := by
  decide +kernel

/-- Source: Lei 15/2002 [anexo] art. 107 n.º 1 (vigor 2015-12-01). The secretaria cites the defendant and the contrainteressados of its
own motion; they have 10 days to answer. -/
def fimResposta107 (citacao : Nat) : Nat := fimUrgente citacao 10

/-- Source: Lei 15/2002 [anexo] art. 107 n.º 2 (vigor 2015-12-01). Decision within 5 days of the answer (or of the end of its period)
and of the end of any measures that prove necessary. -/
def fimDecisao107 (citacao : Nat) (resposta diligencias : Option Nat) : Nat :=
  let r := min (resposta.getD (fimResposta107 citacao)) (fimResposta107 citacao)
  fimUrgente (max r (diligencias.getD 0)) 5

/-- Without evidence measures, and with no holiday from the 10th to the 19th day after the citation,
the decision is due at most 19 days after it, whenever the answer comes. -/
theorem intimacao_19_dias_sem_feriados (c : Nat) (r : Option Nat)
    (h : ∀ z, c + 10 ≤ z → z ≤ c + 19 → Prazos.calendario.hol z = false) :
    fimDecisao107 c r none ≤ c + 19 := by
  have h1 := fimUrgente_sem_feriados c 10 (fun z a b => h z a (by omega))
  have h2 := fimUrgente_sem_feriados (c + 12) 5 (fun z a b => h z (by omega) (by omega))
  have h3 : max (min (r.getD (fimUrgente c 10)) (fimUrgente c 10)) 0 ≤ c + 12 := by omega
  have h4 : fimDecisao107 c r none ≤ fimUrgente (c + 12) 5 :=
    Prazos.roll_mono _ (Nat.add_le_add_right h3 5)
  omega

/-- With holidays it can be later: cited on 24 March 2026, the answer is due on 6 April, after Good
Friday, and the decision on the 13th, 20 days after the citation. -/
example : fimDecisao107 (toDays ⟨2026, 3, 24⟩) none none = toDays ⟨2026, 4, 13⟩ := by
  decide +kernel

/-- Source: Lei 15/2002 [anexo] art. 108 n.º 1 (vigor 1900-01-01). If the request succeeds, the judge sets a period to comply of at most
10 days. -/
def prazoCumprimentoValido (dias : Nat) : Bool := decide (dias ≤ 10)

/-- Source: Lei 15/2002 [anexo] art. 108 n.º 2 (vigor 1900-01-01). Non-compliance without acceptable justification: the judge must apply
sanções pecuniárias compulsórias (artigo 169), without prejudice to civil, disciplinary and criminal liability (artigo 159). -/
def deveSancionar108 (cumprida justificacaoAceitavel : Bool) : Bool := !cumprida && !justificacaoAceitavel

/-! ## 11. Intimação for rights, liberties and guarantees: 110, 110-A, 111 -/

/-- Source: Lei 15/2002 [anexo] art. 110 n.º 1 (vigor 2015-12-01). Latest hour for the despacho liminar: 48 hours after the case goes
to the judge at hour `h`. If the petition is admitted it orders the citation. -/
def horaLimiteLiminar110 (h : Nat) : Nat := h + 48

/-- Path fixed by the judge for an admitted intimação. -/
inductive Via110
  /-- n.º 1. -/
  | normal
  /-- n.º 2: ordinary procedure with halved periods, when complexity justifies it. -/
  | tramitacaoComum
  /-- n.º 3 a): the 7 days are reduced to `dias`. -/
  | respostaReduzida (dias : Nat)
  /-- n.º 3 b): the defendant is heard by any suitable means of communication. -/
  | audicaoPorQualquerMeio
  /-- n.º 3 c): oral hearing within 48 hours, with immediate decision. -/
  | audienciaOral
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 110 n.º 2 e 3 (vigor 2015-12-01). Which paths are open to the judge: the ordinary procedure when
complexity justifies it; the three accelerated ones only with special urgency in which the petition shows a possible
imminent and irreversible harm to the right. -/
def viaAdmissivel (complexidade especialUrgencia lesaoIminenteIrreversivel : Bool) : Via110 → Bool
  | .normal => true
  | .tramitacaoComum => complexidade
  | .respostaReduzida dias => especialUrgencia && lesaoIminenteIrreversivel && decide (dias < 7)
  | .audicaoPorQualquerMeio => especialUrgencia && lesaoIminenteIrreversivel
  | .audienciaOral => especialUrgencia && lesaoIminenteIrreversivel

/-- Source: Lei 15/2002 [anexo] art. 110 n.º 2 (vigor 2015-12-01). Periods when the judge sends the case through the ordinary procedure:
half the ordinary ones. The four in `prazoComum` are even, so no rounding question arises for them. -/
def prazoMetade110 (f : Fase) : Nat := prazoComum f / 2

/-- Source: Lei 15/2002 [anexo] art. 110 n.º 1, 2 e 3 a) (vigor 2015-12-01). Days to answer: 7 in general; half the ordinary 30 (artigo 82
n.º 1) under n.º 2; the reduced number under n.º 3 a); no written-answer period fixed by the article under n.º 3 b) and c). -/
def diasResposta110 : Via110 → Option Nat
  | .normal => some 7
  | .tramitacaoComum => some (prazoMetade110 .contestacao)
  | .respostaReduzida dias => some dias
  | .audicaoPorQualquerMeio | .audienciaOral => none

/-- Source: Lei 15/2002 [anexo] art. 110 n.º 3 c) (vigor 2015-12-01). The oral hearing takes place within 48 hours (counted here from the
despacho liminar at hour `h`), and the decision is taken at its end. -/
def horaLimiteAudienciaOral (h : Nat) : Nat := h + 48

inductive Desfecho110A
  /-- the case goes on as an intimação. -/
  | segueIntimacao
  /-- n.º 1: the judge sets a period to replace the petition; `provisoria` = with a provisional injunction decreed in the same order (n.º 2). -/
  | substituirPeticao (provisoria : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 110-A n.º 1 e 2 (vigor 1900-01-01). If an injunction would be enough, the judge sets, in the despacho
liminar, a period for the claimant to replace the petition and ask for one; if there is also a special urgency that justifies it, he
must decree the injunction he finds suitable provisionally in the same order (artigo 131 applies). -/
def desfecho110A (bastaProvidenciaCautelar especialUrgencia : Bool) : Desfecho110A :=
  if bastaProvidenciaCautelar then .substituirPeticao especialUrgencia else .segueIntimacao

/-- Source: Lei 15/2002 [anexo] art. 110-A n.º 3 (vigor 1900-01-01). The provisional decree lapses if, within 5 days, the claimant has not
asked for an injunction under n.º 1. The article does not state the start; `notif`, the notification of the order, is used. -/
def decretamentoCaduca (notif : Nat) (requereu : Option Nat) : Bool :=
  match requereu with
  | some d => decide (fimUrgente notif 5 < d)
  | none => true

/-- The judge's period of n.º 1 (`p` days) and the 5 days of n.º 3 are independent. With both
counted from the same notification: if the courts are open on a day from the 5th to the one before
the `p`-th, the petition can still be replaced after the provisional decree has lapsed (always so
from 15 days on); with 5 days or fewer it cannot. -/
theorem caducidade_antes_do_prazo (s p : Nat) :
    ((∃ z, s + 5 ≤ z ∧ z < s + p ∧ Prazos.calendario.opn z = true) →
      ∃ d, d ≤ fimUrgente s p ∧ decretamentoCaduca s (some d) = true) ∧
    (15 ≤ p → ∃ d, d ≤ fimUrgente s p ∧ decretamentoCaduca s (some d) = true) ∧
    (p ≤ 5 → ∀ d, d ≤ fimUrgente s p → decretamentoCaduca s (some d) = false) := by
  have bp := fimUrgente_bounds s p
  have aberto : (∃ z, s + 5 ≤ z ∧ z < s + p ∧ Prazos.calendario.opn z = true) →
      ∃ d, d ≤ fimUrgente s p ∧ decretamentoCaduca s (some d) = true := by
    rintro ⟨z, h1, h2, h3⟩
    have : fimUrgente s 5 ≤ z := Prazos.firstFrom_le_of _ Prazos.W _ z h1 h3
    exact ⟨fimUrgente s p, Nat.le_refl _, by simp [decretamentoCaduca]; omega⟩
  refine ⟨aberto, fun h => ?_, fun h d hd => ?_⟩
  · obtain ⟨z, h1, h2, h3⟩ := Fiscal.CPPT.open_within_ten (s + 5)
    exact aberto ⟨z, h1, by omega, h3⟩
  · have := fimUrgente_mono s h
    simp [decretamentoCaduca]; omega

/-- Eight days are not always enough: notified on Sunday, 29 March 2026, the 5th day is Good Friday
and both periods end on 6 April. -/
example : fimUrgente (toDays ⟨2026, 3, 29⟩) 5 = toDays ⟨2026, 4, 6⟩ ∧
    fimUrgente (toDays ⟨2026, 3, 29⟩) 8 = toDays ⟨2026, 4, 6⟩ := by
  decide +kernel

/-- Source: Lei 15/2002 [anexo] art. 111 n.º 1 (vigor 2015-12-01). Days for the decision after the necessary measures: what is needed to keep
it useful (`efeitoUtil`), never more than 5; at once when there was an oral hearing (110 n.º 3 c)). -/
def diasDecisao111 (via : Via110) (efeitoUtil : Nat) : Nat :=
  if via = .audienciaOral then 0 else min efeitoUtil 5

/-- Source: Lei 15/2002 [anexo] art. 111 n.º 2 e 3 (vigor 2015-12-01). Content of the decision: the concrete conduct and, where
appropriate, the period and the person responsible. It is notified at once to whoever must comply. -/
structure Decisao111 where
  comportamento : String
  prazoDias : Option Nat
  responsavel : Option String
  deriving DecidableEq, Repr

inductive Obrigado111 | particular | titularDoOrgaoResponsavel
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 111 n.º 4 (vigor 2015-12-01). Non-compliance makes the private person or the holder of the responsible organ
liable to a sanção pecuniária compulsória (artigo 169), set in the decision or in a later order. Unlike 108 n.º 2, the
text has no exception for an acceptable justification. -/
def sujeitoASancao111 (cumprida : Bool) (_ : Obrigado111) : Bool := !cumprida

/-! ## 12. The injunction request: 114, 115 -/

/-- Source: Lei 15/2002 [anexo] art. 114 n.º 1 (vigor 2015-12-01). When the request may be filed. -/
inductive Momento114 | antesDoProcessoPrincipal | comAPeticaoInicial | naPendencia
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 114 n.º 2 (vigor 2015-12-01). Competent court: the one competent for the main action. -/
def tribunalCompetente114 {T : Type} (competenteParaAPrincipal : T) : T := competenteParaAPrincipal

/-- Items a) to j) of 114 n.º 3. -/
inductive Elemento114
  /-- a) -/ | tribunal
  /-- b) -/ | nomeEResidenciaOuSede
  /-- c) -/ | entidadeDemandada
  /-- d) -/ | contrainteressados
  /-- e) -/ | acaoDeQueDepende
  /-- f) -/ | providencias
  /-- g) -/ | fundamentosEProvaSumaria
  /-- h) -/ | provaDoAtoOuNorma
  /-- i) -/ | processoPrincipal
  /-- j) -/ | valorDaCausa
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 114 n.º 3 (vigor 2015-12-01). Whether an item is required: d) only if there are contrainteressados who may be
directly harmed, h) only when suspension of an act or norm is sought, i) only when the request is filed while the
main case is pending; the rest always. -/
def exigido (haContrainteressados pedeSuspensao : Bool) (m : Momento114) : Elemento114 → Bool
  | .contrainteressados => haContrainteressados
  | .provaDoAtoOuNorma => pedeSuspensao
  | .processoPrincipal => m == .naPendencia
  | _ => true

/-- Source: Lei 15/2002 [anexo] art. 114 n.º 4 (vigor 2015-12-01). The request may also ask for urgent citation and for the provisional decree of
the injunction in the despacho liminar (artigo 131). -/
inductive PedidoAcessorio114 | citacaoUrgente | decretamentoProvisorio
  deriving DecidableEq, Repr

inductive Suprimento | notificacaoParaSuprir | oficioso
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 114 n.º 5 e 6 (vigor 2015-12-01). How a missing item is dealt with: the applicant is notified to supply it, except
the court, which is supplied ex officio with remittal to the competent one. n.º 6 is read as the special rule for a). -/
def suprimento : Elemento114 → Suprimento
  | .tribunal => .oficioso
  | _ => .notificacaoParaSuprir

/-- Source: Lei 15/2002 [anexo] art. 114 n.º 5 (vigor 2015-12-01). Last day to supply the item: 5 days from the notification. -/
def fimSuprimento (notif : Nat) : Nat := fimUrgente notif 5

/-- Source: Lei 15/2002 [anexo] art. 115 n.º 1 e 2 (vigor 2015-12-01). An applicant who does not know the identity and residence of the
contrainteressados may first ask for a certificate, which the authority must issue within 24 hours of the request at
hour `h`. -/
def horaLimiteCertidao (h : Nat) : Nat := h + 24

/-- Source: Lei 15/2002 [anexo] art. 115 n.º 3 (vigor 2015-12-01). What the applicant puts in the request when the certificate was not issued. -/
structure Requerimento115 where
  provaDeTerPedidoCertidao : Bool
  indicaOsQueConhece : Bool
  requerIntimacaoJudicial : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 115 n.º 3 e 4 (vigor 2015-12-01). The judge orders the authority to send the certificate, setting a sanção
pecuniária compulsória (artigo 169), when it was asked for and not issued, the request meets n.º 3, and there is no ground for
rejecting the request in limine. -/
def intimaParaCertidao (certidaoPassada : Bool) (r : Requerimento115) (haFundamentoDeRejeicao : Bool) : Bool :=
  !certidaoPassada && r.provaDeTerPedidoCertidao && r.indicaOsQueConhece && r.requerIntimacaoJudicial &&
    !haFundamentoDeRejeicao

/-- Source: Lei 15/2002 [anexo] art. 115 n.º 4 (vigor 2015-12-01). Last days: 2 days for the judge to make the order (from `conclusao`) and 2
days for the authority to send the certificate (from the day `notif` on which it is notified). -/
def prazos115 (conclusao notif : Nat) : Nat × Nat := (fimUrgente conclusao 2, fimUrgente notif 2)

/-- Source: Lei 15/2002 [anexo] art. 115 n.º 5 (vigor 2015-12-01). Non-compliance without adequate justification gives rise to liability (artigo 159). -/
def responsabilidade115 (cumpriu justificacaoAdequada : Bool) : Bool := !cumpriu && !justificacaoAdequada

/-! ## 13. Despacho liminar on the injunction: 116 -/

/-- Source: Lei 15/2002 [anexo] art. 116 n.º 1 (vigor 2015-12-01). Latest hour for the despacho liminar: 48 hours. If the request is admitted
it orders the citation of the entidade requerida and the contrainteressados. -/
def horaLimiteLiminar116 (h : Nat) : Nat := h + 48

/-- Source: Lei 15/2002 [anexo] art. 116 n.º 2 (vigor 2015-12-01). Grounds of rejection in limine, alíneas a) to f). -/
inductive Fundamento116
  /-- a) -/ | faltaDeRequisitoNaoSuprida
  /-- b) -/ | ilegitimidadeDoRequerente
  /-- c) -/ | ilegitimidadeDaRequerida
  /-- d) -/ | faltaDeFundamento
  /-- e) -/ | desnecessidadeDaTutela
  /-- f) -/ | faltaDePressupostosDaAcaoPrincipal
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 116 n.º 2 a) (vigor 2015-12-01). Ground a): an item of 114 n.º 3 is missing and was not supplied "na sequência de
notificação para o efeito". So it needs an item for which the applicant is notified. -/
def fundamentoA (emFalta : List Elemento114) (suprido : Elemento114 → Bool) : Bool :=
  emFalta.any fun e => suprimento e == .notificacaoParaSuprir && !suprido e

/-- Source: Lei 15/2002 [anexo] art. 116 n.º 1 e 2 (vigor 2015-12-01). The request is admitted iff no ground applies (b) to f) must be manifest). -/
def admitido116 (fundamentos : List Fundamento116) : Bool := fundamentos.isEmpty

inductive NovoRequerimento
  /-- n.º 3: a new request may be filed. -/
  | livre
  /-- n.º 4: only on different or supervening grounds. -/
  | soComFundamentosDiferentesOuSupervenientes
  /-- 116 says nothing. -/
  | semRegra
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 116 n.º 3 e 4 (vigor 2015-12-01). Whether a new request may follow a rejection on each ground. -/
def novoRequerimento : Fundamento116 → NovoRequerimento
  | .faltaDeRequisitoNaoSuprida | .ilegitimidadeDaRequerida => .livre
  | .ilegitimidadeDoRequerente | .faltaDeFundamento | .desnecessidadeDaTutela =>
    .soComFundamentosDiferentesOuSupervenientes
  | .faltaDePressupostosDaAcaoPrincipal => .semRegra

/-- **Finding (gap).** 116 n.º 3 covers rejections "com os fundamentos indicados nas alíneas a) e c)" and n.º 4 those "nas alíneas
b), d) e e)". Alínea f), "manifesta ausência dos pressupostos processuais da ação principal", is the only ground in neither, so the article
does not say whether a new request may follow, and on what grounds. Reading: silence is a gap, not a bar. The CPC, which applies
supletivamente (artigo 1), points to allowing it: a procedural dismissal does not bar a new action (CPC 279 n.º 1), and the ban on
repeating an injunction (CPC 362 n.º 4) covers one "julgada injustificada ou tenha caducado". -/
theorem lacuna116 (f : Fundamento116) : novoRequerimento f = .semRegra ↔ f = .faltaDePressupostosDaAcaoPrincipal := by
  cases f <;> decide

/-- Source: Lei 15/2002 [anexo] art. 116 n.º 5 (vigor 2015-12-01). In the despacho liminar the judge may, of his own motion or at the applicant's
request, provisionally decree the injunction sought or another he finds more suitable, on the terms of artigo 131 (special
urgency that may lead to a situação de facto consumado). -/
def podeDecretarProvisoriamente (especialUrgencia riscoDeFactoConsumado : Bool) : Bool :=
  especialUrgencia && riscoDeFactoConsumado

/-! ## 14. Citation, decision, anticipation: 117, 119, 121 -/

/-- Source: Lei 15/2002 [anexo] art. 117 n.º 1 (vigor 2019-11-16). Opposition within 10 days of the citation, by the entidade requerida and the
contrainteressados, if any. -/
def fimOposicao (citacao : Nat) : Nat := fimUrgente citacao 10

inductive Chamamento117
  /-- n.º 1. -/
  | citacao
  /-- n.º 2: cited only if the answer of the entidade requerida allows it. -/
  | citacaoSeARespostaOPermitir
  /-- n.º 3: notice issued by the secretaria, which the applicant publishes in two daily newspapers. -/
  | anuncioEmDoisJornais
  /-- n.º 3-4: the notice of n.º 3, which is given also through the kind of publicity the challenged act had. -/
  | anuncioComPublicidadeDoAto
  /-- n.º 5: mere notification. -/
  | notificacao
  deriving DecidableEq, Repr

/-- How much the applicant knows about a contrainteressado. -/
inductive Conhecimento117
  | identidadeEResidenciaIndicadas
  /-- the case of 115 n.º 3: certificate requested and not issued. -/
  | aguardaCertidao
  | incertoOuResidenciaDesconhecida
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 117 n.º 2 a 5 (vigor 2019-11-16). How a contrainteressado is called. If the injunction is an incident of a pending
case in which the entidade requerida and the contrainteressados were already cited, a notification is enough. -/
def chamamento (incidenteComTodosJaCitados impugnaAtoPublicitado : Bool) : Conhecimento117 → Chamamento117
  | k =>
    if incidenteComTodosJaCitados then .notificacao
    else match k with
      | .identidadeEResidenciaIndicadas => .citacao
      | .aguardaCertidao => .citacaoSeARespostaOPermitir
      | .incertoOuResidenciaDesconhecida =>
        if impugnaAtoPublicitado then .anuncioComPublicidadeDoAto else .anuncioEmDoisJornais

/-- Source: Lei 15/2002 [anexo] art. 117 n.º 3 e 6 (vigor 2019-11-16). An interested party who was not cited, including those called by notice, may
intervene only until the case goes to the judge or relator for decision. -/
def podeIntervirSemCitacao (conclusoParaDecisao : Bool) : Bool := !conclusoParaDecisao

/-- Source: Lei 15/2002 [anexo] art. 117 n.º 7 (vigor 2019-11-16). With more than 10 contrainteressados, collective citation by notice (artigo 81 n.º 5 to
7) also applies, and they have 7 days, instead of 15, to constitute themselves as such. `none` = not available. -/
def diasConstituicao117 (contrainteressados : Nat) : Option Nat :=
  if 10 < contrainteressados then some 7 else none

/-- Source: Lei 15/2002 [anexo] art. 117 n.º 1 e 7 (vigor 2019-11-16). Days to oppose for contrainteressados who then constituted themselves.
`viaArtigo82 = true`: artigo 81 n.º 7, which n.º 7 declares applicable, sends to the 30 days of artigo 82 n.º 1. `false`: the 10 days of n.º 1,
since the injunction has its own opposition period. n.º 7 adapts only the period to constitute. -/
def prazoOposicaoColetiva (viaArtigo82 : Bool) : Nat := if viaArtigo82 then prazoComum .contestacao else 10

/-- Source: Lei 15/2002 [anexo] art. 119 n.º 1 (vigor 2015-12-01). Start of the period to decide: the taking of evidence, when there was any; otherwise the day of
the last opposition or the end of the opposition period, whichever came first. -/
def inicioDecisao119 (ultimaOposicao : Option Nat) (fimPrazoOposicao : Nat) (producaoDeProva : Option Nat) : Nat :=
  match producaoDeProva, ultimaOposicao with
  | some p, _ => p
  | none, some o => min o fimPrazoOposicao
  | none, none => fimPrazoOposicao

/-- Source: Lei 15/2002 [anexo] art. 119 n.º 1 (vigor 2015-12-01). The judge decides within 5 days. -/
def fimDecisao119 (inicio : Nat) : Nat := fimUrgente inicio 5

inductive Decisor119 | juizDoProcesso | conferenciaDeTresJuizes | relator | conferencia
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 119 n.º 2 e 3 (vigor 2015-12-01). Who decides: the judge of the case, or a conference of three when the president of
the court so determines on that judge's proposal; before a relator, he may submit the injunction to the conference when the complexity
of the matter justifies it. -/
def decisor119 (haRelator propostaDoJuiz presidenteDetermina complexidade relatorSubmete : Bool) : Decisor119 :=
  if haRelator then (if complexidade && relatorSubmete then .conferencia else .relator)
  else if propostaDoJuiz && presidenteDetermina then .conferenciaDeTresJuizes else .juizDoProcesso

/-- Source: Lei 15/2002 [anexo] art. 121 n.º 1 (vigor 2015-12-01). When the court may decide the main case already in the injunction proceedings: the main case has been
brought, all the necessary elements are in the injunction file, the simplicity of the case or the urgency of a final
solution justifies it, and the parties were heard. The decision is then the final decision of the main case. -/
def podeAnteciparCausaPrincipal (principalIntentado todosOsElementos simplicidade urgencia partesOuvidas : Bool) : Bool :=
  principalIntentado && todosOsElementos && (simplicidade || urgencia) && partesOuvidas

/-- Source: Lei 15/2002 [anexo] art. 121 n.º 1 (vigor 2015-12-01). The parties are heard for 10 days from the notification. -/
def fimAudicao121 (notif : Nat) : Nat := fimUrgente notif 10

inductive EfeitoRecurso | suspensivo | devolutivo
  deriving DecidableEq, Repr

/-- Source: Lei 15/2002 [anexo] art. 121 n.º 2 (vigor 2015-12-01). The appeal against the anticipated final decision has only devolutive effect; for other
decisions (`regraGeral`) 121 says nothing. -/
def efeitoRecurso121 (decisaoAntecipada : Bool) (regraGeral : EfeitoRecurso) : EfeitoRecurso :=
  if decisaoAntecipada then .devolutivo else regraGeral

end Law.Acts.Lei_15_2002.P002
