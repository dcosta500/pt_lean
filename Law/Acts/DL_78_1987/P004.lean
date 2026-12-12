import Law.Common
import Law.Prazos.Counting

/-!
# Código de Processo Penal (DL 78/1987): loss of assets, ordinary and extraordinary appeals, revision, execution

## Articles formalized
CPP 398-H, 398-L, 398-N, 398-O, 398-P (loss of assets, Lei 37/2026), 404, 405, 414, 417, 421, 424, 425 (ordinary
appeals), 439, 440, 442, 443, 446 (fixing of case law), 450, 454, 455, 456, 457 (revision), 477 (execution). 398-K is
encoded only as far as needed to compare it with 398-L. Triaged: 474.

## Text of 398-N
The DB row of 398-N carries, under the heading "Sentença", a truncated copy of 398-P n.ºs 2 a) to 4. The true text of
398-N (n.ºs 1 to 4) is in the same DB, in the DRE text of Lei 37/2026 (its fifth article adds the provision to the
Code), and that is what is encoded here.

## Modelling choices and readings
* Days are `Date.toDays` numbers. CPP 104 n.º 1 sends the counting to the civil procedure law: `Law.Prazos.cpcEnd C cont s n`
  is the last day of `n` days from `s` (start day excluded, suspended in judicial holidays, end on a closed day moved
  to the next open day). `cont = true` when the period also runs in holidays (CPP 104 n.º 2, or an urgent case). An
  act is in time up to that last day; the three further days against a fine (CPP 107-A), justo impedimento and the
  extensions of CPP 107 n.ºs 6 and 7 are outside the file.
* Periods in months (`fimMeses`) have the length in days given by the corresponding day (CC 279 c) and then follow
  `cpcEnd`; from six months on they are never suspended (CPC 138 n.º 1).
* Where the text does not say what starts a period, the start is a parameter and the docstring says so (398-H n.ºs 1,
  3 and 5, 398-L n.º 1, 398-N n.ºs 3 and 4, 439 n.º 1). Periods given to judges and to the Ministério Público have no
  sanction in these articles; only the last day is given.
* `noPrazo` tests only the end of a period: an act done before the period starts is not treated as late. Where the act
  makes no sense before the event (398-L n.º 1, 446 n.º 1) that is a separate condition.
* 398-O n.º 3: the two years end under the CPC rule (end on a closed day moved to the next open day). If CC 279 e) applied
  instead, as to a substantive caducidade, an end in judicial holidays would move too.
* 440 n.º 4 and 455 n.º 2: the 10 days of the vistos are taken once for all the judges (418 n.º 2, simultaneous vistos).
  If the judges see the file one after the other the total is longer.
* 398-H n.º 5: the 30 days are taken as continuous, because the action "assume natureza urgente".
* 421 n.º 1 and 425 n.º 3, "um dos vinte dias seguintes", "dentro dos 15 dias seguintes": also counted as procedural
  periods. `audiencia_dias_corridos_vazia` shows why plain calendar days do not work for 421.
* 424 n.º 3: "não conhecida do arguido" is read with both alterations, that of the facts and that of the qualification.
* 443 n.º 2: the question is yes/no, so "não puder formar-se maioria" is a tie, which the president breaks.
* 446 n.º 1: "a contar do trânsito em julgado": an appeal lodged before the decision is final is not in this period.
* 450 n.º 2: "quando o condenado tiver falecido" is read as a condition both for asking and for continuing the
  revision; `semMorte = true` gives the other reading (death needed only to continue).
* 454: if there are diligências, the eight days run from their completion, otherwise from the end of the period to reply.
* 456 names the assistente, the condemned person and the persons of 450 n.º 2, but neither the Ministério Público nor
  the defensor of 450 n.º 1 c). Taken literally here (`isentos456`); a request by the defensor may also be seen as one
  made by the condemned person, and then only the Ministério Público is outside.
* 457 n.º 1: the court that gave the decision is not itself a candidate.

## Findings
* 398-N n.º 1 against n.ºs 2 to 4 (`oposicao398N_divergencia`): n.º 1 lets the judge decide by simple despacho when
  "o arguido ou o Ministério Público não se oponham", but n.º 2 asks "a pessoa afetada e o Ministério Público". In the
  autonomous process there is no arguido (398-K and 398-L require that the case ended against all of them). Read
  literally, n.º 1 allows a despacho against the opposition of the affected person, which n.º 4 forbids.
* 398-H n.ºs 4 to 6 (`incidente398H_divergencia`): the judge may send "o interveniente ou o Ministério Público" to the
  civil courts, but if no action is brought in 30 days it is always the intervention that lapses. When the one sent is
  the Ministério Público, its own inaction ends the incident of the intervener. It depends on reading "a ação" as the one
  to be brought by the party sent; if the intervener may also bring it, he must do so to be safe.

## Left out
398-H n.º 2 (filing by appendix), 398-P n.º 1 (the reservation of 72 and 77 n.º 4), 398-L n.º 1 on the use of the evidence, 405 n.º 3 and 442 n.º 2 (contents of written
pieces), 414 n.ºs 3, 5 and 6 (the admission does not bind the court above; mention of imprisoned arguidos; check of the
separate file), 440 n.º 2 (the relator may ask for a certificate), 417 n.º 11 and 425 n.º 8 (certification by the secretaria), 424
n.º 2 (reference to the rules of deliberation), 425 n.º 4 first part (reference to 379 and 380), 439 n.ºs 1 and 3
(certificates), 455 n.º 6 (references).
-/

namespace Law.Acts.DL_78_1987.P004

open Law.Prazos (Cal cpcEnd addMonths roll addC)

/-! ## Periods -/

/-- The act of day `x` is in time for a period of `n` days counted from `inicio`. -/
def noPrazo (C : Cal) (cont : Bool) (inicio n x : Nat) : Bool := decide (x ≤ cpcEnd C cont inicio n)

/-- The act was done (`some x`) and in time. -/
def feitoNoPrazo (C : Cal) (cont : Bool) (inicio n : Nat) : Option Nat → Bool
  | some x => noPrazo C cont inicio n x
  | none => false

/-- Last day of a period of `k` months from `t`: from six months on it is never suspended. -/
def fimMeses (C : Cal) (cont : Bool) (t : Date) (k : Nat) : Nat :=
  cpcEnd C (cont || decide (6 ≤ k)) t.toDays ((addMonths t k).toDays - t.toDays)

/-- A day after `s` and within the `n` following days. -/
def nosDiasSeguintes (C : Cal) (cont : Bool) (s n x : Nat) : Bool := decide (s < x) && noPrazo C cont s n x

/-- Last day of consecutive stages, each starting on the last day of the one before. -/
def cadeia (C : Cal) (cont : Bool) (s : Nat) : List Nat → Nat
  | [] => s
  | n :: ns => cadeia C cont (cpcEnd C cont s n) ns

theorem cpcEnd_mono_inicio (C : Cal) (cont : Bool) {s s' : Nat} (h : s ≤ s') (n : Nat) :
    cpcEnd C cont s n ≤ cpcEnd C cont s' n := by
  unfold cpcEnd
  apply Law.Prazos.roll_mono
  split
  · omega
  · exact Law.Prazos.addC_mono_s _ h n

/-- Stages used in full take at least the sum of their days, for every calendar. -/
theorem cadeia_ge (C : Cal) (cont : Bool) (s : Nat) (ns : List Nat) : s + ns.sum ≤ cadeia C cont s ns := by
  induction ns generalizing s with
  | nil => simp [cadeia]
  | cons n ns ih =>
    have h1 := Law.Prazos.cpc_ge C cont s n
    have h2 := ih (cpcEnd C cont s n)
    simp only [cadeia, List.sum_cons]
    omega

/-! ## Loss of assets -/

/-- Source: DL 78/1987 [corpo] art. 398-H n.º 1 (vigor 2026-09-01). An affected person who was neither regularly
notified nor took part in the case may ask to intervene until the decision of the first instance (`decisao`, `none` if
not yet given) is pronounced. -/
def podeIntervir398H (regularmenteNotificada teveIntervencao : Bool) (decisao : Option Nat) (requerimento : Nat) : Bool :=
  !regularmenteNotificada && !teveIntervencao &&
    match decisao with
    | none => true
    | some d => decide (requerimento ≤ d)

/-- How the request deals with evidence: all indicated at once, or with a request for the 10-day period. -/
inductive Prova398H
  | indicadaLogo
  | pedePrazo
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 398-H n.º 1, final part (vigor 2026-09-01). Last day to indicate the evidence: in
the request itself, or in 10 days if the request asks for them; `inicio` is the start of those 10 days, which the text
does not fix. -/
def limiteProva398H (C : Cal) (cont : Bool) (requerimento inicio : Nat) : Prova398H → Nat
  | .indicadaLogo => requerimento
  | .pedePrazo => cpcEnd C cont inicio 10

/-- Source: DL 78/1987 [corpo] art. 398-H n.º 2 (vigor 2026-09-01). The Ministério Público and the interested subjects
may oppose in 10 days from their notification. -/
def oposicao398H (C : Cal) (cont : Bool) (notificacao oposicao : Nat) : Bool := noPrazo C cont notificacao 10 oposicao

/-- Source: DL 78/1987 [corpo] art. 398-H n.º 3 (vigor 2026-09-01). Last day for the judge to decide on the admission:
10 days, after the diligências he finds necessary (`fimDiligencias`; if there are none, the end of the opposition). -/
def limiteDecisao398H (C : Cal) (cont : Bool) (fimDiligencias : Nat) : Nat := cpcEnd C cont fimDiligencias 10

/-- Source: DL 78/1987 [corpo] art. 398-H n.º 4 (vigor 2026-09-01). The judge may (no duty) send a party to the civil
courts if the question of ownership is complex and this prevents a rigorous decision. Both are judgments. -/
def podeRemeter398H (complexa inviabilizaDecisaoRigorosa : Bool) : Bool := complexa && inviabilizaDecisaoRigorosa

/-- The party sent to the civil courts (398-H n.º 4). -/
inductive Remetido
  | interveniente
  | ministerioPublico
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 398-H n.ºs 5 and 6 (vigor 2026-09-01). On day `hoje` the incident of intervention
is without effect: 30 days from `remissao` (start not fixed in the text) have ended and no action was brought in them.
The text attaches this to the lack of the action, whoever was sent to the civil courts. -/
def incidenteSemEfeito398H (C : Cal) (_remetido : Remetido) (remissao : Nat) (acao : Option Nat) (hoje : Nat) : Bool :=
  decide (cpcEnd C true remissao 30 < hoje) && !feitoNoPrazo C true remissao 30 acao

/-- Comparison rule, not in the law: the incident lapses only when the intervener was the one who had to sue. -/
def incidenteSeFalhaSua (C : Cal) (remetido : Remetido) (remissao : Nat) (acao : Option Nat) (hoje : Nat) : Bool :=
  decide (remetido = .interveniente) && incidenteSemEfeito398H C remetido remissao acao hoje

/-- The text and a rule based on whose inaction it was differ exactly when the Ministério Público was sent to the civil
courts and the 30 days ended without an action: the intervention then lapses through the inaction of the other side. -/
theorem incidente398H_divergencia (C : Cal) (r : Remetido) (s : Nat) (a : Option Nat) (h : Nat) :
    incidenteSemEfeito398H C r s a h ≠ incidenteSeFalhaSua C r s a h ↔
      r = .ministerioPublico ∧ cpcEnd C true s 30 < h ∧ feitoNoPrazo C true s 30 a = false := by
  cases r <;> simp [incidenteSeFalhaSua, incidenteSemEfeito398H]

/-- Why the criminal case ended. `prescricao p`: limitation, with a limitation period of `p` years. -/
inductive Motivo
  | prescricao (anos : Nat)
  | doenca
  | amnistia
  | morte
  | outro
  deriving DecidableEq

/-- Grounds listed in artigo 112.º-B of the Código Penal, to which 398-L n.º 1 refers: limitation "quando seja inferior
a 15 anos", illness of the agent, amnesty, death of the agent. -/
def motivo112B : Motivo → Bool
  | .prescricao p => decide (p < 15)
  | .doenca | .amnistia | .morte => true
  | .outro => false

/-- Stage at which the criminal case ended. `aposAcusacao`: accusation made and no instruction requested;
`aposPronuncia`: instruction requested and pronúncia given. -/
inductive Fase
  | inquerito
  | instrucao
  | aposAcusacao
  | aposPronuncia
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 398-L n.º 1 (vigor 1900-01-01). The Ministério Público may obtain the conversion
into an autonomous case, for a given affected person, if the case ended against all the arguidos, after the accusation
or (instruction requested) the pronúncia, on a ground of CP 112-B, the person took part in it, and the request comes
in 20 days from `cessacao` (the text does not name the start; the end of the case is the natural one). -/
def conversao398L (C : Cal) (cont : Bool) (fase : Fase) (motivo : Motivo) (contraTodos pessoaInterveio : Bool)
    (cessacao pedido : Nat) : Bool :=
  decide (fase = .aposAcusacao ∨ fase = .aposPronuncia) && motivo112B motivo && contraTodos && pessoaInterveio &&
    decide (cessacao ≤ pedido) && noPrazo C cont cessacao 20 pedido

inductive Tribunal1a
  | singular
  | coletivo
  | juri
  deriving DecidableEq

inductive Julgador
  | oMesmoTribunal
  | juizPresidente
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 398-L n.ºs 2 and 3 (vigor 1900-01-01). After the conversion the court of the criminal
case stays competent, but for a collective or jury court its presiding judge alone tries the case. -/
def julgador398L : Tribunal1a → Julgador
  | .singular => .oMesmoTribunal
  | .coletivo | .juri => .juizPresidente

/-- Source: DL 78/1987 [corpo] art. 398-K n.ºs 1 and 2 (vigor 1900-01-01). A separate request for loss is possible if the
case ended against all the arguidos during the inquiry or the instruction and there are signs of an unlawful act, unless it
ended through immunity, or limitation or the death of the agent came before the inquiry was opened. -/
def autonomo398K (fase : Fase) (contraTodos indicios imunidade prescritoAntesInquerito morteAntesInquerito : Bool) : Bool :=
  decide (fase = .inquerito ∨ fase = .instrucao) && contraTodos && indicios &&
    !(imunidade || prescritoAntesInquerito || morteAntesInquerito)

/-- The two ways to an autonomous case never overlap. -/
theorem vias_disjuntas (C : Cal) (cont : Bool) (f : Fase) (m : Motivo) (t i ind im pr mo : Bool) (s x : Nat) :
    (conversao398L C cont f m t i s x && autonomo398K f t ind im pr mo) = false := by
  cases f <;> simp [conversao398L, autonomo398K]

/-- After the accusation or the pronúncia, neither way is open against a person who took no part in the case, or when it
ended on a ground outside CP 112-B; during the inquiry and the instruction neither point is a condition of 398-K. -/
theorem sem_via_apos_acusacao (C : Cal) (cont : Bool) (f : Fase) (m : Motivo) (t i ind im pr mo : Bool) (s x : Nat)
    (hf : f = .aposAcusacao ∨ f = .aposPronuncia) (h : i = false ∨ motivo112B m = false) :
    (conversao398L C cont f m t i s x || autonomo398K f t ind im pr mo) = false := by
  rcases hf with rfl | rfl <;> rcases h with h | h <;> simp [conversao398L, autonomo398K, h]

/-- Form of the decision in the autonomous case. -/
inductive Forma398N
  | despachoFundamentado
  | sentencaAposAudiencia
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 398-N n.ºs 1 to 4 (vigor 1900-01-01), text as added by Lei 37/2026. If the judge finds the
hearing unnecessary, he notifies the affected person and the Ministério Público, who have 10 days (each from his own
notification) to say whether they oppose a decision by despacho. With an opposition in time there is a hearing and a
sentença; without one, a reasoned despacho. `oposPessoa`, `oposMP`: day of the opposition, if any. -/
def forma398N (C : Cal) (cont audienciaDesnecessaria : Bool) (notifPessoa notifMP : Nat)
    (oposPessoa oposMP : Option Nat) : Forma398N :=
  if !audienciaDesnecessaria || feitoNoPrazo C cont notifPessoa 10 oposPessoa || feitoNoPrazo C cont notifMP 10 oposMP
  then .sentencaAposAudiencia else .despachoFundamentado

/-- Source: DL 78/1987 [corpo] art. 398-N n.º 3 (vigor 1900-01-01), text as added by Lei 37/2026. Last day for the despacho: 10
days from `inicio`, the moment when it is settled that nobody opposes (start not fixed in the text). -/
def limiteDespacho398N (C : Cal) (cont : Bool) (inicio : Nat) : Nat := cpcEnd C cont inicio 10

/-- Source: DL 78/1987 [corpo] art. 398-N n.º 4 (vigor 1900-01-01), text as added by Lei 37/2026. With opposition, last day for
the hearing: one month, counted here from the opposition (start not fixed in the text). "Designa audiência de julgamento no
prazo de um mês" is read as the period in which the hearing takes place, not just the one for the order that sets it. -/
def limiteAudiencia398N (C : Cal) (cont : Bool) (oposicao : Date) : Nat := fimMeses C cont oposicao 1

/-- Source: DL 78/1987 [corpo] art. 398-N n.º 1 (vigor 1900-01-01), text as added by Lei 37/2026, taken literally: a simple
despacho is allowed if the hearing is found unnecessary and neither "o arguido" nor the Ministério Público opposes. -/
def despacho398Nn1 (audienciaDesnecessaria opoeArguido opoeMP : Bool) : Bool :=
  audienciaDesnecessaria && !opoeArguido && !opoeMP

/-- In the autonomous case there is no arguido left to oppose. Then n.º 1 read literally allows a despacho while n.ºs 2
to 4 require a hearing exactly when the hearing is found unnecessary, the affected person opposes in time and the
Ministério Público does not. -/
theorem oposicao398N_divergencia (C : Cal) (cont desn : Bool) (np nm : Nat) (op om : Option Nat) :
    (despacho398Nn1 desn false (feitoNoPrazo C cont nm 10 om) = true ∧
        forma398N C cont desn np nm op om = .sentencaAposAudiencia) ↔
      desn = true ∧ feitoNoPrazo C cont np 10 op = true ∧ feitoNoPrazo C cont nm 10 om = false := by
  cases h1 : feitoNoPrazo C cont np 10 op <;> cases h2 : feitoNoPrazo C cont nm 10 om <;> cases desn <;>
    simp [despacho398Nn1, forma398N, h1, h2]

/-- Source: DL 78/1987 [corpo] art. 398-O n.º 1 (vigor 2026-09-01). The Ministério Público may decide not to seek the loss
(no duty) when the procedure is not justified. This is a single judgment, the input `naoSeJustifica`, made in view of two
factors: the value or kind of the assets (`V`) and the foreseeable difficulty of enforcing the decision (`D`). The text
does not say how they weigh against each other. -/
def podeNaoPromover398O {V D : Type} (naoSeJustifica : V → D → Bool) (valorOuEspecie : V) (dificuldadeExecucao : D) : Bool :=
  naoSeJustifica valorOuEspecie dificuldadeExecucao

/-- Source: DL 78/1987 [corpo] art. 398-O n.º 2 (vigor 2026-09-01). Even when the loss is not sought, seized assets follow
artigo 186.º n.º 3: the person entitled is notified to collect them in at most 60 days, after which they are lost to the
State. `levantamento`: day of collection, if any; result: lost to the State on day `hoje`. -/
def perdidosPorNaoLevantar398O (C : Cal) (cont : Bool) (notificacao : Nat) (levantamento : Option Nat) (hoje : Nat) : Bool :=
  decide (cpcEnd C cont notificacao 60 < hoje) && !feitoNoPrazo C cont notificacao 60 levantamento

/-- How the decision that ends the criminal procedure became final. -/
inductive Termo398O
  | transitoEmJulgado (dia : Date)
  | tornouSeDefinitiva (dia : Date)

def Termo398O.dia : Termo398O → Date
  | .transitoEmJulgado d | .tornouSeDefinitiva d => d

/-- Source: DL 78/1987 [corpo] art. 398-O n.º 3 (vigor 2026-09-01). Last day to open the autonomous case: two years from
the res judicata of the decision that ends the criminal procedure, or from when it becomes definitive. -/
def limite398O (C : Cal) (t : Termo398O) : Nat := fimMeses C false t.dia 24

/-- Source: DL 78/1987 [corpo] art. 398-O n.º 3 (vigor 2026-09-01). The right to open the case has lapsed on day `hoje`. -/
def caducou398O (C : Cal) (t : Termo398O) (instauracao : Option Nat) (hoje : Nat) : Bool :=
  decide (limite398O C t < hoje) &&
    match instauracao with
    | some x => decide (limite398O C t < x)
    | none => true

/-- Source: DL 78/1987 [corpo] art. 398-P n.º 2 a), b) (vigor 2026-09-01). In an autonomous case under 398-K, the last day
for the civil claim of the injured party: 20 days from his own notification if he had declared the intention to claim
and was notified; otherwise 20 days from the notification of the request for loss to the affected person. `none`: the
period has not started. -/
def limitePedido398P (C : Cal) (cont manifestouProposito : Bool) (notifLesado notifPessoaAfetada : Option Nat) : Option Nat :=
  match manifestouProposito, notifLesado with
  | true, some d => some (cpcEnd C cont d 20)
  | _, _ => notifPessoaAfetada.map fun a => cpcEnd C cont a 20

/-- An injured party who had declared the intention to claim, and is notified no later than the affected person, never
has more time than one who declared nothing. -/
theorem manifestar_nao_alarga (C : Cal) (cont : Bool) (d a : Nat) (h : d ≤ a) (n : Option Nat) :
    ∃ x y, limitePedido398P C cont true (some d) (some a) = some x ∧
      limitePedido398P C cont false n (some a) = some y ∧ x ≤ y :=
  ⟨cpcEnd C cont d 20, cpcEnd C cont a 20, rfl, rfl, cpcEnd_mono_inicio C cont h 20⟩

/-- How the autonomous case began. -/
inductive Origem
  | requerimento398K
  | conversao398L
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 398-P n.ºs 1 to 3 (vigor 2026-09-01). The claim is decided in the autonomous case if it
was made there in time (cases of 398-K; n.º 1 also allows a claim there in general, and for a conversion the text sets
no period), or if it was made in the criminal case and that case was converted. -/
def pedidoApreciado398P (origem : Origem) (feitoNoProcessoPenal feitoNoAutonomo emTempo : Bool) : Bool :=
  match origem with
  | .requerimento398K => feitoNoAutonomo && emTempo
  | .conversao398L => feitoNoProcessoPenal || feitoNoAutonomo

/-- Source: DL 78/1987 [corpo] art. 398-P n.º 4 (vigor 2026-09-01). Artigo 130.º n.º 2 of the Código Penal applies whatever
the case in which the claim was made or the compensation fixed, and also in the cases of 82.º-A: at the request of the
injured party, and outside the special legislation on State compensation, the court may give him the assets lost to the
State, up to the damage. Result: the most that can be given. -/
def maximoAtribuivel398P (requerido cobertoPorLegislacaoEspecial : Bool) (dano bensPerdidos : Cents) : Cents :=
  if requerido && !cobertoPorLegislacaoEspecial then min dano bensPerdidos else 0

/-! ## Ordinary appeals -/

/-- Source: DL 78/1987 [corpo] art. 404 n.ºs 1 and 2 (vigor 2013-03-23). A cross-appeal is admitted when the first appeal is
by a civil party, the cross-appellant is the opposing party, and it is lodged in 30 days from the notification of the
first appeal (411 n.ºs 6 and 7). -/
def recursoSubordinado404 (C : Cal) (cont primeiroEDeParteCivil eParteContraria : Bool) (notificacao interposicao : Nat) :
    Bool :=
  primeiroEDeParteCivil && eParteContraria && noPrazo C cont notificacao 30 interposicao

/-- Source: DL 78/1987 [corpo] art. 404 n.º 3 (vigor 2013-03-23). The cross-appeal falls with the first one: withdrawal,
first appeal without effect, or the court not hearing it. -/
def subordinadoSubsiste404 (desistencia semEfeito naoConhecido : Bool) : Bool :=
  !(desistencia || semEfeito || naoConhecido)

/-- What the claim is against: a refusal of the appeal (day of notification of the despacho) or its retention (day on
which the appellant learnt of it). -/
inductive Reclamado
  | naoAdmissao (notificacao : Nat)
  | retencao (conhecimento : Nat)

/-- Source: DL 78/1987 [corpo] art. 405 n.ºs 1 and 2 (vigor 1900-01-01). The appellant (only he) may complain to the president of
the court of appeal, in ten days from the notification of the refusal or from his knowledge of the retention. -/
def reclamacao405 (C : Cal) (cont eRecorrente : Bool) (r : Reclamado) (apresentacao : Nat) : Bool :=
  eRecorrente &&
    match r with
    | .naoAdmissao n => noPrazo C cont n 10 apresentacao
    | .retencao k => noPrazo C cont k 10 apresentacao

inductive Efeito405
  | definitiva
  | naoVinculaTribunalDeRecurso
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 405 n.º 4 (vigor 1900-01-01). The decision of the president is final when it confirms the
refusal; otherwise it does not bind the court of appeal. -/
def efeito405 (confirmaIndeferimento : Bool) : Efeito405 :=
  if confirmaIndeferimento then .definitiva else .naoVinculaTribunalDeRecurso

/-- Source: DL 78/1987 [corpo] art. 414 n.º 1 (vigor 2013-03-23). After the appeal is lodged, the judge gives the despacho
once the grounds (motivação) are filed or the period for them has ended. -/
def podeDespachar414 (interposto motivacaoJunta prazoMotivacaoExpirado : Bool) : Bool :=
  interposto && (motivacaoJunta || prazoMotivacaoExpirado)

/-- The conclusions of the appeal: in the motivação from the start, or else the invitation to present them and the day on
which they were presented. -/
structure Conclusoes where
  iniciais : Bool
  convite : Option Nat
  apresentadas : Option Nat

/-- Conclusions missing, the appellant was invited, and did not present them in 10 days. -/
def conclusoesEmFalta (C : Cal) (cont : Bool) (c : Conclusoes) : Bool :=
  !c.iniciais &&
    match c.convite with
    | some d => !feitoNoPrazo C cont d 10 c.apresentadas
    | none => false

/-- Source: DL 78/1987 [corpo] art. 414 n.º 2 (vigor 2013-03-23). The appeal is not admitted if the decision cannot be
appealed, it is out of time, the appellant lacks the conditions to appeal, the motivação is missing, or the conclusions
are missing and were not presented in 10 days after an invitation. Without an invitation their lack is no ground. -/
def naoAdmitido414 (C : Cal) (cont irrecorrivel foraDeTempo semCondicoes semMotivacao : Bool) (c : Conclusoes) : Bool :=
  irrecorrivel || foraDeTempo || semCondicoes || semMotivacao || conclusoesEmFalta C cont c

/-- Source: DL 78/1987 [corpo] art. 414 n.º 4 (vigor 2013-03-23). The court below may uphold or repair its decision only if it did
not decide the object of the case at the end, and before ordering the case to be sent up. -/
def podeSustentarOuReparar414 (conheceAFinalDoObjecto remessaOrdenada : Bool) : Bool :=
  !conheceAFinalDoObjecto && !remessaOrdenada

/-- How the appeal goes up. -/
inductive Subida
  | nosPropriosAutos
  | emSeparado
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 414 n.º 7 (vigor 2013-03-23). Before sending the case up, a certificate of the pieces needed
to re-examine the deprivation of liberty must be taken if the appeal goes up in the original file and an arguido is
deprived of liberty. -/
def certidaoParaReexame414 (s : Subida) (arguidoPrivadoDaLiberdade : Bool) : Bool :=
  decide (s = .nosPropriosAutos) && arguidoPrivadoDaLiberdade

inductive TribunalRecurso
  | relacao
  | supremo
  deriving DecidableEq

/-- An appeal: whether it raises matters of fact (otherwise only of law), and the court that would hear it alone. -/
structure Recurso where
  versaFacto : Bool
  tribunalProprio : TribunalRecurso
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 414 n.º 8 (vigor 2013-03-23). Of several appeals from the same decision, if some raise
matters of fact and others only of law, all are judged together by `tribunalDoFacto`, the court competent for the facts;
otherwise each stays with its own court. -/
def tribunalCompetente414 (todos : List Recurso) (tribunalDoFacto : TribunalRecurso) (r : Recurso) : TribunalRecurso :=
  if todos.any (·.versaFacto) && todos.any (!·.versaFacto) then tribunalDoFacto else r.tribunalProprio

/-- One appeal on the facts, heard by the Relação, takes there every appeal from the same decision, including those on
law only that would go directly to the Supremo. -/
theorem recurso_de_facto_arrasta (todos : List Recurso) (f r : Recurso) (hf : f ∈ todos) (hr : r ∈ todos)
    (h1 : f.versaFacto = true) (h2 : r.versaFacto = false) : tribunalCompetente414 todos .relacao r = .relacao := by
  have a : todos.any (·.versaFacto) = true := List.any_eq_true.mpr ⟨f, hf, h1⟩
  have b : todos.any (!·.versaFacto) = true := List.any_eq_true.mpr ⟨r, hr, by simp [h2]⟩
  simp [tribunalCompetente414, a, b]

/-- Source: DL 78/1987 [corpo] art. 417 n.ºs 2 and 5 (vigor 2026-09-01). The 10-day replies: of the arguido and the other
subjects affected by the appeal, when the Ministério Público raised new arguments or questions in its vista (n.º 2), and of
the affected subjects, when the appellant completed or clarified the conclusions (n.º 5). `novidade`: one of these
happened. -/
def resposta417 (C : Cal) (cont novidade sujeitoAfetado : Bool) (notificacao resposta : Nat) : Bool :=
  novidade && sujeitoAfetado && noPrazo C cont notificacao 10 resposta

/-- State of the conclusions on the preliminary examination: they allow the indications of 412 n.ºs 2 to 5 to be deduced, or
not for a part of the appeal, or not at all, or there are no conclusions. -/
inductive Defeito
  | nenhum
  | parcial
  | total
  | semConclusoes
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 417 n.º 3 (vigor 2026-09-01). The relator invites the appellant to complete or clarify
deficient conclusions, and to present missing ones if the invitation of 414 n.º 2 was not made. -/
def convida417 (d : Defeito) (convite414 : Bool) : Bool :=
  match d with
  | .nenhum => false
  | .parcial | .total => true
  | .semConclusoes => !convite414

inductive Destino417
  | conhecido
  | naoConhecidoNaParteAfetada
  | rejeitado
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 417 n.º 3 (vigor 2026-09-01). What becomes of the appeal, as far as the conclusions go:
saved if the appellant answers the invitation in 10 days; otherwise not heard in the affected part, or rejected when the
defect reaches the whole appeal or there are no conclusions. Conclusions still missing after the invitation of 414 n.º 2
get no second invitation, and the appeal is rejected. -/
def destino417 (C : Cal) (cont : Bool) (d : Defeito) (convite414 : Bool) (convite : Nat) (resposta : Option Nat) : Destino417 :=
  if d = .nenhum then .conhecido
  else if convida417 d convite414 && feitoNoPrazo C cont convite 10 resposta then .conhecido
  else if d = .parcial then .naoConhecidoNaParteAfetada
  else .rejeitado

/-- Source: DL 78/1987 [corpo] art. 417 n.º 4 (vigor 2026-09-01). The corrected conclusions may not go beyond the scope fixed in the
motivação (questions are numbered). -/
def ambitoRespeitado417 (motivacao conclusoesNovas : List Nat) : Bool := conclusoesNovas.all (motivacao.contains ·)

/-- Source: DL 78/1987 [corpo] art. 417 n.º 6 (vigor 2026-09-01). The relator gives a summary decision whenever a) something
prevents the appeal from being heard, b) it must be rejected, c) the procedure or criminal liability is extinguished and this
ends the case or is the only ground of the appeal, or d) the question was already decided uniformly and repeatedly. -/
def decisaoSumaria417 (obstaculo deveSerRejeitado causaExtintiva poeTermoAoProcesso unicoMotivo uniformeEReiterado : Bool) : Bool :=
  obstaculo || deveSerRejeitado || (causaExtintiva && (poeTermoAoProcesso || unicoMotivo)) || uniformeEReiterado

/-- What the relator decides in the preliminary examination. -/
inductive Despacho417
  | sumaria
  | efeitoDoRecurso
  | provasERenovacao
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 417 n.ºs 6 and 7 (vigor 2026-09-01). A summary decision, or else the effect of the appeal
and the evidence to renew and persons to summon. -/
def despachos417 (sumaria : Bool) : List Despacho417 := if sumaria then [.sumaria] else [.efeitoDoRecurso, .provasERenovacao]

/-- Source: DL 78/1987 [corpo] art. 417 n.ºs 8 and 10 (vigor 2026-09-01). All these decisions may be challenged before the
conference; the challenge is heard together with the appeal when the appeal is to be judged in conference. Result:
`(admissible, heard with the appeal)`. -/
def reclamacao417 (_d : Despacho417) (recursoJulgadoEmConferencia : Bool) : Bool × Bool := (true, recursoJulgadoEmConferencia)

/-- Source: DL 78/1987 [corpo] art. 417 n.º 9 (vigor 2026-09-01). Last day for the draft judgment when the appeal is to be judged in
conference: 15 days from the day the case reached the relator under n.ºs 1, 2 or 5. -/
def limiteProjeto417 (C : Cal) (cont julgadoEmConferencia : Bool) (conclusao : Nat) : Option Nat :=
  if julgadoEmConferencia then some (cpcEnd C cont conclusao 15) else none

/-- Conclusions that are missing but are presented in 10 days save the appeal, unless the invitation of 414 n.º 2 had
already been made: there is no second invitation. -/
theorem sem_conclusoes_exige_convite (C : Cal) (cont : Bool) (c414 : Bool) (d : Nat) (resp : Option Nat)
    (h : feitoNoPrazo C cont d 10 resp = true) :
    destino417 C cont .semConclusoes c414 d resp = .rejeitado ↔ c414 = true := by
  cases c414 <;> simp [destino417, convida417, h]

/-- Source: DL 78/1987 [corpo] art. 421 n.º 1 (vigor 1999-01-01). If the case goes on, the president of the section sets the
hearing for one of the twenty days after the case reaches him. -/
def diaAudiencia421 (C : Cal) (cont : Bool) (conclusao audiencia : Nat) : Bool := nosDiasSeguintes C cont conclusao 20 audiencia

/-- Read as plain calendar days, the twenty days after 15 July are all judicial holidays (checked for 2025 to 2074), so a
case that is not urgent would have no day for the hearing (CPP 103 n.º 1 keeps acts out of the holidays). -/
theorem audiencia_dias_corridos_vazia :
    (List.range 50).all (fun i => (List.range 20).all fun j =>
      Law.Prazos.ferias ((⟨2025 + i, 7, 15⟩ : Date).toDays + j + 1)) = true := by decide +kernel

inductive Interveniente
  | ministerioPublico
  | defensor
  | representanteAssistente
  | representantePartesCivis
  | arguido
  | outro
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 421 n.ºs 1 and 2 (vigor 1999-01-01). Summoned to the hearing: always the Ministério Público,
the defensor and the representatives of the assistente and the civil parties; anyone else only if the president so decides. -/
def convocado421 (determinadoPeloPresidente : Bool) : Interveniente → Bool
  | .ministerioPublico | .defensor | .representanteAssistente | .representantePartesCivis => true
  | .arguido | .outro => determinadoPeloPresidente

/-- Source: DL 78/1987 [corpo] art. 421 n.º 3 (vigor 1999-01-01). Notifications are by post, except to the Ministério Público. -/
def notificadoPorViaPostal421 (i : Interveniente) : Bool := decide (i ≠ .ministerioPublico)

/-- Source: DL 78/1987 [corpo] art. 424 n.º 3 (vigor 2007-09-15). The arguido must be notified when there is a non-substantial
alteration of the facts of the decision under appeal, or of their legal qualification, that he does not know of. -/
def deveNotificar424 (alteracaoNaoSubstancialFactos alteracaoQualificacao conhecidaDoArguido : Bool) : Bool :=
  (alteracaoNaoSubstancialFactos || alteracaoQualificacao) && !conhecidaDoArguido

/-- Source: DL 78/1987 [corpo] art. 424 n.º 3 (vigor 2007-09-15). He may then respond in 10 days. -/
def pronuncia424 (C : Cal) (cont : Bool) (notificacao resposta : Nat) : Bool := noPrazo C cont notificacao 10 resposta

/-- Who writes the judgment: the relator, or the adjunto in position `i` (0 is the first). -/
inductive Redator
  | relator
  | adjunto (i : Nat)
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 425 n.º 1 (vigor 2026-09-01). The relator writes the judgment; if he was outvoted, the
first adjunto who voted with the result. -/
def redator425 (resultado votoRelator : Bool) (votosAdjuntos : List Bool) : Option Redator :=
  if votoRelator = resultado then some .relator
  else (votosAdjuntos.findIdx? (· = resultado)).map .adjunto

/-- If the relator is outvoted by the two adjuntos, the writer is always the first of them. -/
theorem redator_relator_vencido (r v a b : Bool) (hv : v ≠ r) (hm : a = r ∧ b = r) :
    redator425 r v [a, b] = some (.adjunto 0) := by
  obtain ⟨ha, hb⟩ := hm
  subst ha hb
  simp [redator425, hv, List.findIdx?_cons]

/-- Source: DL 78/1987 [corpo] art. 425 n.º 3 (vigor 2026-09-01). If the judgment cannot be written at once, the president
publicly sets a date within the following 15 days for its publication. -/
def dataPublicacao425 (C : Cal) (cont podeLavrarImediatamente : Bool) (deliberacao data : Nat) : Bool :=
  !podeLavrarImediatamente && nosDiasSeguintes C cont deliberacao 15 data

/-- Source: DL 78/1987 [corpo] art. 425 n.º 4, final part (vigor 2026-09-01). Besides the general nullities of the sentença
(`nulidadeGeral`), the judgment is null if written against the outvoted judge or without the necessary majority. -/
def nulo425 (nulidadeGeral lavradoContraOVencido semVencimento : Bool) : Bool :=
  nulidadeGeral || lavradoContraOVencido || semVencimento

/-- Source: DL 78/1987 [corpo] art. 425 n.º 5 (vigor 2026-09-01). The judgment may just refer to the reasons of the decision
under appeal if it is an acquittal listed in 400.º n.º 1 d) (given on appeal by a Relação: `daRelacaoEmRecurso`), confirms the first instance, and has no declaration of vote.
400.º n.º 1 d) excludes acquittals after a conviction at first instance to more than 5 years of prison (`penaMeses1a`
in months, 0 without a conviction to prison). -/
def podeRemeter425 (daRelacaoEmRecurso absolutorio confirma1a declaracaoDeVoto : Bool) (penaMeses1a : Nat) : Bool :=
  daRelacaoEmRecurso && absolutorio && decide (penaMeses1a ≤ 60) && confirma1a && !declaracaoDeVoto

/-- Source: DL 78/1987 [corpo] art. 425 n.ºs 6 and 7 (vigor 2026-09-01). The judgment is notified to appellants, respondents and
the Ministério Público, and the period for a further appeal (`prazo` days, from the rule on that appeal) runs from that
notification. -/
def limiteRecurso425 (C : Cal) (cont : Bool) (notificacao prazo : Nat) : Nat := cpcEnd C cont notificacao prazo

/-! ## Extraordinary appeals: fixing of case law -/

/-- Source: DL 78/1987 [corpo] art. 439 n.º 1 (vigor 1999-01-01). The interested subjects may answer in 10 days, counted here from
the day the secretaria makes the file available (the text does not name the start). -/
def resposta439 (C : Cal) (cont sujeitoInteressado : Bool) (processoFacultado resposta : Nat) : Bool :=
  sujeitoInteressado && noPrazo C cont processoFacultado 10 resposta

inductive Destino439
  | distribuicao
  | enviadoAoSupremo
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 439 n.º 2 (vigor 1999-01-01). The new file goes to distribution or, if the appeal is from a
judgment of a Relação, is sent to the Supremo. -/
def destino439 (acordaoDaRelacao : Bool) : Destino439 := if acordaoDaRelacao then .enviadoAoSupremo else .distribuicao

/-- Source: DL 78/1987 [corpo] art. 440 n.ºs 1 and 4 (vigor 1999-01-01). Stages in the Supremo before the conference: Ministério
Público 10 days, relator 10 days (preliminary examination), president and adjuntos 10 days (vistos). -/
def etapas440 : List Nat := [10, 10, 10]

/-- Source: DL 78/1987 [corpo] art. 440 n.ºs 1 and 4 (vigor 1999-01-01). Last day of the vistos when each stage is used in full and
the file passes on the same day; the conference is then the first session held. -/
def fimVistos440 (C : Cal) (cont : Bool) (recebido : Nat) : Nat := cadeia C cont recebido etapas440

/-- Source: DL 78/1987 [corpo] art. 440 n.º 3 (vigor 1999-01-01). What the relator verifies: that the appeal is admissible and that
the two judgments are in opposition (the regime of the appeal is also fixed). True: both hold. -/
def exame440 (admissivel oposicaoEntreJulgados : Bool) : Bool := admissivel && oposicaoEntreJulgados

/-- Source: DL 78/1987 [corpo] art. 442 n.º 1 (vigor 1999-01-01). If the appeal goes on, the interested subjects may file written
allegations in 15 days from their notification. -/
def alegacoes442 (C : Cal) (cont recursoProssegue sujeitoInteressado : Bool) (notificacao alegacoes : Nat) : Bool :=
  recursoProssegue && sujeitoInteressado && noPrazo C cont notificacao 15 alegacoes

/-- Source: DL 78/1987 [corpo] art. 442 n.ºs 1, 3 and 4 (vigor 1999-01-01). Last day before the case is put on the list: allegations
15 days, relator thirty days, simultaneous vistos of the other judges ten days, each used in full. -/
def fimVistos442 (C : Cal) (cont : Bool) (notificacao : Nat) : Nat := cadeia C cont notificacao [15, 30, 10]

/-- The stages used in full take at least 30 days before the conference on the opposition and 55 days before the case is put
on the list, for every calendar; 85 days in all if the second part starts when the first ends. -/
theorem duracao_fixacao (C : Cal) (cont : Bool) (s : Nat) :
    s + 30 ≤ fimVistos440 C cont s ∧ s + 55 ≤ fimVistos442 C cont s ∧
      s + 85 ≤ fimVistos442 C cont (fimVistos440 C cont s) := by
  have a := cadeia_ge C cont s etapas440
  have b := cadeia_ge C cont s [15, 30, 10]
  have c := cadeia_ge C cont (fimVistos440 C cont s) [15, 30, 10]
  simp [etapas440] at a b c
  refine ⟨a, b, ?_⟩
  unfold fimVistos440 fimVistos442 etapas440 at *
  omega

/-- Source: DL 78/1987 [corpo] art. 443 n.ºs 1 and 2 (vigor 1999-01-01). Vote of the full bench of the criminal sections on a
yes/no question: the majority, and on a tie the president of the Supremo decides. -/
def votacao443 (aFavor contra : Nat) (presidente : Bool) : Bool :=
  if contra < aFavor then true else if aFavor < contra then false else presidente

/-- Source: DL 78/1987 [corpo] art. 443 n.º 3 (vigor 1999-01-01). The sanctions cannot be made worse (409.º) even when the
Ministério Público or the assistente lodged this appeal, unless either of them had appealed against the arguido in the case of
the judgment under appeal. 409.º n.º 2 still allows a higher daily amount of a fine if the means of the arguido improved
markedly. Result: this aggravation is allowed. -/
def podeAgravar443 (mpRecorreuContraArguido assistenteRecorreuContraArguido : Bool) (soQuantiaDiaria situacaoMelhorou : Bool) :
    Bool :=
  mpRecorreuContraArguido || assistenteRecorreuContraArguido || (soQuantiaDiaria && situacaoMelhorou)

inductive Recorrente446
  | arguido
  | assistente
  | parteCivil
  | ministerioPublico
  | outro
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 446 n.ºs 1 and 2 (vigor 2007-09-15). Direct appeal to the Supremo from any decision given against
case law it has fixed, in 30 days from the res judicata of that decision, by the arguido, the assistente, the civil
parties or the Ministério Público. -/
def recurso446 (C : Cal) (cont contraJurisprudenciaFixada : Bool) (quem : Recorrente446) (transito interposicao : Nat) : Bool :=
  contraJurisprudenciaFixada && decide (quem ≠ .outro) && decide (transito ≤ interposicao) &&
    noPrazo C cont transito 30 interposicao

/-- Source: DL 78/1987 [corpo] art. 446 n.º 2 (vigor 2007-09-15). The appeal is compulsory for the Ministério Público only. -/
def obrigatorio446 (contraJurisprudenciaFixada : Bool) (quem : Recorrente446) : Bool :=
  contraJurisprudenciaFixada && decide (quem = .ministerioPublico)

/-- Source: DL 78/1987 [corpo] art. 446 n.º 3 (vigor 2007-09-15). The Supremo must re-examine the fixed case law only if it finds it
outdated; otherwise it may just apply it. -/
def deveReexaminar446 (ultrapassada : Bool) : Bool := ultrapassada

/-! ## Revision -/

inductive Decisao
  | absolutoria
  | naoPronuncia
  | condenatoria
  deriving DecidableEq

/-- Who asks for the revision. `colateral g`: relative or in-law of degree `g` in the collateral line. -/
inductive Requerente
  | ministerioPublico
  | assistente
  | condenado
  | defensor
  | conjuge
  | descendenteOuAdoptado
  | ascendenteOuAdoptante
  | colateral (grau : Nat)
  | herdeiro (interesseLegitimo : Bool)
  | incumbido (incumbenciaExpressa : Bool)
  | outro
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 450 n.º 2 (vigor 1900-01-01). The persons named: spouse, descendants, adopted persons,
ascendants, adopters, relatives or in-laws up to the 4th degree of the collateral line, heirs who show a legitimate interest,
and anyone expressly charged by the condemned person. -/
def pessoa450n2 : Requerente → Bool
  | .conjuge | .descendenteOuAdoptado | .ascendenteOuAdoptante => true
  | .colateral g => decide (g ≤ 4)
  | .herdeiro i => i
  | .incumbido e => e
  | _ => false

/-- Source: DL 78/1987 [corpo] art. 450 n.ºs 1 and 2 (vigor 1900-01-01). Standing to ask for the revision: the Ministério Público
always; the assistente for acquittals and despachos de não pronúncia; the condemned person or his defensor for convictions;
the persons of n.º 2 for convictions, when the condemned person has died (or, with `semMorte`, also in life). -/
def legitimidade450 (semMorte : Bool) (decisao : Decisao) (condenadoFalecido : Bool) (r : Requerente) : Bool :=
  match r with
  | .ministerioPublico => true
  | .assistente => decide (decisao ≠ .condenatoria)
  | .condenado | .defensor => decide (decisao = .condenatoria)
  | r => pessoa450n2 r && decide (decisao = .condenatoria) && (condenadoFalecido || semMorte)

/-- Source: DL 78/1987 [corpo] art. 450 n.º 2 (vigor 1900-01-01). Standing to continue a pending revision after the death of the
condemned person. -/
def podeContinuar450 (condenadoFalecido : Bool) (r : Requerente) : Bool := condenadoFalecido && pessoa450n2 r

/-- The two readings of n.º 2 differ exactly for the persons it names, for convictions, while the condemned person is alive. -/
theorem legitimidade450_leituras (d : Decisao) (f : Bool) (r : Requerente) :
    legitimidade450 true d f r ≠ legitimidade450 false d f r ↔
      pessoa450n2 r = true ∧ d = .condenatoria ∧ f = false := by
  cases r <;> cases d <;> cases f <;> simp [legitimidade450, pessoa450n2]

/-- Source: DL 78/1987 [corpo] art. 454 (vigor 1999-01-01). Last day for the judge to send the case to the Supremo with his
information on the merits: eight days from the completion of the diligências if there are any, otherwise from the end of the
period to reply. -/
def limiteRemessa454 (C : Cal) (cont : Bool) (fimPrazoResposta : Nat) (diligenciasCompletas : Option Nat) : Nat :=
  cpcEnd C cont (diligenciasCompletas.getD fimPrazoResposta) 8

/-- Source: DL 78/1987 [corpo] art. 455 n.ºs 1 and 2 (vigor 1999-01-01). Last day of the vistos in the Supremo when each stage is
used in full: Ministério Público 10 days, relator 15 days, judges of the criminal sections 10 days. -/
def fimVistos455 (C : Cal) (cont : Bool) (recebido : Nat) : Nat := cadeia C cont recebido [10, 15, 10]

/-- Source: DL 78/1987 [corpo] art. 455 n.ºs 2, 4 and 5 (vigor 1999-01-01). Vistos are needed before the deliberation, except for the
one that follows a diligência ordered by the court. -/
def precisaVistos455 (aposDiligenciaOrdenada : Bool) : Bool := !aposDiligenciaOrdenada

/-- The vistos of a revision take at least 35 days when each stage is used in full. -/
theorem duracao_revisao (C : Cal) (cont : Bool) (s : Nat) : s + 35 ≤ fimVistos455 C cont s := by
  have h := cadeia_ge C cont s [10, 15, 10]
  simpa [fimVistos455] using h

/-- Source: DL 78/1987 [corpo] art. 456 (vigor 1999-01-01). Applicants who pay when the revision is denied: the assistente, the
condemned person, and the persons of 450.º n.º 2. -/
def sujeito456 (r : Requerente) : Bool := decide (r = .assistente ∨ r = .condenado) || pessoa450n2 r

/-- Source: DL 78/1987 [corpo] art. 456 (vigor 1999-01-01). Costs are due when the revision is denied. -/
def custas456 (negada : Bool) (r : Requerente) : Bool := negada && sujeito456 r

/-- Source: DL 78/1987 [corpo] art. 456 (vigor 1999-01-01). `quantia` is a lawful additional amount: between 6 UC and 30 UC if the
revision was denied and the request found manifestly unfounded, otherwise nothing. `uc` is the value of the UC. -/
def quantiaLegal456 (negada manifestamenteInfundado : Bool) (r : Requerente) (uc quantia : Cents) : Bool :=
  if custas456 negada r && manifestamenteInfundado then decide (6 * uc ≤ quantia ∧ quantia ≤ 30 * uc)
  else decide (quantia = 0)

/-- Among those with standing, only the Ministério Público and the defensor pay nothing when the revision is denied. -/
theorem isentos456 (s : Bool) (d : Decisao) (f : Bool) (r : Requerente) (h : legitimidade450 s d f r = true) :
    custas456 true r = false ↔ r = .ministerioPublico ∨ r = .defensor := by
  cases r <;> cases d <;> cases f <;> cases s <;> simp_all [legitimidade450, custas456, sujeito456, pessoa450n2]

/-- A court, for the choice of 457 n.º 1. -/
structure Tribunal where
  id : Nat
  categoria : Nat
  composicao : Nat
  /-- Distance to the court that gave the decision under revision. -/
  distancia : Nat
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 457 n.º 1 (vigor 1900-01-01). `t` is a court to which the case is sent: another court of the same
category and composition as `origem`, and none such is nearer. -/
def reenvio457 (origem : Tribunal) (tribunais : List Tribunal) (t : Tribunal) : Bool :=
  let serve := fun u : Tribunal => u.id != origem.id && u.categoria == origem.categoria && u.composicao == origem.composicao
  tribunais.contains t && serve t && tribunais.all fun u => !serve u || decide (t.distancia ≤ u.distancia)

/-- Enforcement of the sanction when the revision is authorised. `emCumprimento` covers prison and internment. -/
inductive Execucao
  | naoIniciada
  | emCumprimento
  | cumpridaOuOutra
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 457 n.º 2 (vigor 1900-01-01). The Supremo decides whether to suspend the enforcement only if the
condemned person is serving prison or internment; `duvidaGrave` is its judgment on the seriousness of the doubt. -/
def suspende457 (e : Execucao) (duvidaGrave : Bool) : Bool := decide (e = .emCumprimento) && duvidaGrave

/-- Source: DL 78/1987 [corpo] art. 457 n.º 3 (vigor 1900-01-01). The Supremo decides whether to apply a coercive measure if it
suspended the enforcement or the sanction has not started; the measure must be legally admissible. -/
def podeAplicarMedida457 (e : Execucao) (duvidaGrave medidaAdmissivel : Bool) : Bool :=
  (suspende457 e duvidaGrave || decide (e = .naoIniciada)) && medidaAdmissivel

/-! ## Execution -/

/-- Source: DL 78/1987 [corpo] art. 477 n.º 1 (vigor 2010-04-10). Last day for the Ministério Público to send a copy of a sentence that
applies a custodial penalty to the tribunal de execução das penas, the prison services and the reinsertion services: five days
after the res judicata. `none` for other penalties. -/
def limiteEnvio477 (C : Cal) (cont penaPrivativaDaLiberdade : Bool) (transito : Nat) : Option Nat :=
  if penaPrivativaDaLiberdade then some (cpcEnd C cont transito 5) else none

inductive DataIndicada
  | termoDaPena
  /-- Dates for CP 61, 62 and 90 n.º 1. -/
  | liberdadeCondicional
  /-- Date for CP 90 n.º 3. -/
  | regime90n3
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 477 n.ºs 2 and 3 (vigor 2010-04-10). Dates the Ministério Público must compute: the end of the penalty;
those for release on parole where it is admissible; for a relatively indeterminate penalty, also that of CP 90.º n.º 3. -/
def datas477 (admiteLiberdadeCondicional relativamenteIndeterminada : Bool) : List DataIndicada :=
  [.termoDaPena] ++ (if admiteLiberdadeCondicional then [.liberdadeCondicional] else []) ++
    (if relativamenteIndeterminada then [.regime90n3] else [])

/-- Source: DL 78/1987 [corpo] art. 477 n.º 4 (vigor 2010-04-10). The computation is complete once the judge has approved it and it was
communicated to the condemned person and to his lawyer. -/
def computoCompleto477 (homologado comunicadoAoCondenado comunicadoAoAdvogado : Bool) : Bool :=
  homologado && comunicadoAoCondenado && comunicadoAoAdvogado

/-- Source: DL 78/1987 [corpo] art. 477 n.º 5 (vigor 2010-04-10). While an appeal is pending, a copy of the decision, with a note of the
appeal, goes to the prison services if it applies a custodial penalty and the arguido is deprived of liberty. -/
def copiaComRecurso477 (penaPrivativaDaLiberdade recursoInterposto arguidoPrivadoDaLiberdade : Bool) : Bool :=
  penaPrivativaDaLiberdade && recursoInterposto && arguidoPrivadoDaLiberdade

end Law.Acts.DL_78_1987.P004
