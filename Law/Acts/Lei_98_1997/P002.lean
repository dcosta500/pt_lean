import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei 98/1997 (Tribunal de Contas): visto, citação, julgamento, sentença e recursos

## Articles formalized
82 (preliminary verification of visa files), 85 (tacit visa), 89 (who may request the judgment), 91 (citation),
92 (contestation), 93, 93-B, 93-C (hearing), 94 (sentence), 97, 98, 99 (appeal), 102, 103 (appeal for uniform
jurisprudence), 114 (transitional rules).

## Modelling choices and readings
* Days are day numbers (`Nat`), and the periods run on `calendario`. The periods of the process
  follow the Código de Processo Civil, art. 138 (`fimProcessual`): they are suspended in the
  judicial holidays, and the end passes to the next working day. Art. 80 says that «O processo no
  Tribunal de Contas rege-se pelo disposto na presente lei, pelo Regulamento do Tribunal e,
  supletivamente, pelo Código de Processo Civil». Art. 85 n.º 3 has its own counting (`counts`,
  `termo`).
* Art. 97 n.º 3: the 48 hours to admit the appeal are the exception. They are counted hour by hour,
  without suspension and with no passing of the end (`admissaoEmTempo`). The other reading: they are
  two days (Código Civil, art. 279 d)) of the process, suspended in the judicial holidays, and the
  end passes to the next working day.
* Art. 82 n.º 1: the 15 days of the preliminary verification are not suspended in the judicial
  holidays; the end still passes to the next working day. The step before the visa cannot wait for
  them: «O prazo do visto tácito corre durante as férias judiciais» (art. 85 n.º 3) and the visa
  sessions go on «mesmo durante as férias» (art. 72 n.º 3). The other reading, with the suspension
  of art. 80 (`verificacaoPrazoSuspenso`), can end after the tacit visa
  (`verificacao_suspensa_depois_do_visto`).
* Art. 82 n.º 2: the 20 days to send the file again are read as a period of the process too. The
  other reading (`reenvioPrazoSeguidos`): consecutive days, by the Código Civil, because the file is
  with the service.
* Art. 89 n.º 2: the 30 days are not suspended in the judicial holidays, because they are the period
  to bring the action and not one of a process already open. The end passes to the next working day.
  Two other readings: by art. 80 and the Código de Processo Civil, art. 138 n.º 4, on the periods to
  bring an action, the 30 days are suspended in the judicial holidays; or, by the Código Civil, art.
  279 e), only an end in the judicial holidays passes to the first working day after them.
* Art. 85: the "prazo do visto tácito" counts the days after the registration of entry. Days that are not counted:
  Saturdays, Sundays and holidays (the predicate `biz` says which days are working days; judicial holidays do count),
  and the days of each suspension. A suspension runs from the date of the request (`ofício`) to the date of registration of
  the answer, both days included. The term is the 30th counted day. A refusal is in time if decided on or before the term.
  Execution may begin on the day after the 5th working day following the term ("decorridos 5 dias úteis"), provided that no
  refusal communication has been received by then.
* Art. 89: the `Bool` inputs say whether the report comes from an action of the Tribunal and whether the organ is the
  internal control organ responsible for the report. The subsidiary action starts only after the Ministério Público's
  dispatch is published (the 30 days run from it, so nothing is said about earlier requests; we read them as not allowed).
* Art. 91 n.º 4: "prorrogação ... até ao limite máximo de 30 dias" is read as an extension of at most 30 days (total 60).
  The other reading, a total of at most 30, would leave no room for any extension (`prorrogacao_leitura_total_vazia`).
* Art. 92 n.os 2 and 3: the eight days before the trial are consecutive and counted back from it.
  The other reading: they are suspended in the judicial holidays too, and the last day is earlier.
* Art. 92 n.º 3: "prazo previsto no número anterior" can be the time up to eight days before the trial (the only
  period in n.º 2: `ultimoDiaProvas`) or the contestation period. The first is the main reading; the second
  is `provasSemContestacaoAteContestacao`, and they differ (`leituras92_diferem`).
* Art. 93 n.º 1: «é marcada no prazo de 30 dias» is read as the period in which the judge fixes the
  day. The other reading: the hearing itself takes place within the 30 days.
* Art. 93: the statute does not say from when the 30 days to schedule the hearing run; the start is a parameter.
* Art. 93-B n.º 3 and 4: the days between the suspension and the continuation are counted without the days that a
  predicate `excluded` marks (judicial holidays, waiting for evidence diligences for reasons alien to the court).
* Art. 102 n.os 2 to 4 and art. 103 n.º 1: every appeal that is admitted goes to the Ministério
  Público. If the rapporteur finds opposition, it goes on to the general plenary; the section only
  decides when the rapporteur finds none.
* Art. 97 n.º 4 and 5: for decisions of other kinds the article says nothing (`none`).
* Art. 114: amounts are in escudos (1 conto = 1000 escudos). "arredondado para a centena de contos imediatamente
  superior" is read as the next multiple of 100 000 escudos not below the amount (`arredonda`); the strict reading,
  always above, is `arredondaEstrito` and differs exactly on exact multiples (`arredondamentos_diferem`). The value of
  index 100 is a parameter. N.º 6 (auxiliary judges at 31 December 2000) is a status change with no condition and is
  left out. The threshold of art. 48 and the acts of art. 46 are other articles.
* Facts left to judgment (justification for an extension, force majeure, "manifesta simplicidade") are `Bool` inputs.

## Findings
None.

## Remarks that are not findings
* `exec_blocked_by_timely_refusal`: a refusal decided in time and communicated the same day (art. 85 n.º 2) always
  reaches the organ before execution may start (art. 85 n.º 1).
* `late_refusal_blocks_execution_not_visa`: read literally, a refusal communicated after the term but before the end of
  the 5 working days still stops execution, though the act is already tacitly visaed.

## Left out
Art. 114 n.º 6; the other rules of the Código de Processo Civil that arts. 80 and 91 n.º 3 refer to
(the «dilação» of the citation and the three days with a fine of art. 139 n.º 5); the content of the
art. 81 deadlines (a `Bool` input in art. 82 n.º 4).
-/

namespace Law.Acts.Lei_98_1997.P002

open Law (Date)
open Law.Prazos (calendario ccEnd cpcEnd)

/-- The last of `dias` days after `inicio`, in the process before the Court: suspended in the
judicial holidays, and an end on a day on which the courts are closed passes to the next working
day.
Source: Lei 41/2013 [anexo] art. 138 n.os 1, 2 (vigor 1900-01-01). -/
def fimProcessual (inicio dias : Nat) : Nat := cpcEnd calendario false inicio dias

/-! ## Artigo 82.º: verificação dos processos -/

/-- Source: Lei 98/1997 [corpo] art. 82 n.º 1 (vigor 2006-09-03). Last day of the preliminary verification by the
Direcção-Geral: 15 days from the registration of entry. -/
def verificacaoPrazo (registo : Nat) : Nat := cpcEnd calendario true registo 15

/-- Source: Lei 98/1997 [corpo] art. 82 n.º 1 (vigor 2006-09-03). Other reading: the 15 days are
suspended in the judicial holidays. -/
def verificacaoPrazoSuspenso (registo : Nat) : Nat := fimProcessual registo 15

/-- File registered on 10 July 2025: the verification ends on the 25th. -/
example : verificacaoPrazo (Date.toDays ⟨2025, 7, 10⟩) = Date.toDays ⟨2025, 7, 25⟩ := by
  decide +kernel

/-- Source: Lei 98/1997 [corpo] art. 82 n.º 1 (vigor 2006-09-03). Files are verified in chronological order of
registration: a file may be verified before another only if it was registered no later. -/
def ordemCronologica (registoA registoB : Nat) : Bool := registoA ≤ registoB

/-- Source: Lei 98/1997 [corpo] art. 82 n.º 2 (vigor 2006-09-03). Where the act or contract produces effects before the
visa, a returned file must be sent again to the Tribunal within 20 days from its reception. -/
def reenvioPrazo (recepcao : Nat) : Nat := fimProcessual recepcao 20

/-- Source: Lei 98/1997 [corpo] art. 82 n.º 2 (vigor 2006-09-03). Other reading: the 20 days are
consecutive. -/
def reenvioPrazoSeguidos (recepcao : Nat) : Nat := ccEnd calendario recepcao 20

/-- File received on 10 July 2025: until 15 September with the suspension, and 30 July with
consecutive days. -/
theorem contagens82_diferem :
    reenvioPrazo (Date.toDays ⟨2025, 7, 10⟩) = Date.toDays ⟨2025, 9, 15⟩ ∧
      reenvioPrazoSeguidos (Date.toDays ⟨2025, 7, 10⟩) = Date.toDays ⟨2025, 7, 30⟩ := by
  decide +kernel

/-- Source: Lei 98/1997 [corpo] art. 82 n.º 2 (vigor 2006-09-03). The 20 days apply only when the act produces effects
before the visa; `none` means no deadline under this number. -/
def reenvioPrazoSeEfeitos (produzEfeitosAntesVisto : Bool) (recepcao : Nat) : Option Nat :=
  if produzEfeitosAntesVisto then some (reenvioPrazo recepcao) else none

/-- Source: Lei 98/1997 [corpo] art. 82 n.º 2 (vigor 2006-09-03). On `hoje`, after the deadline, the
file is late if it was not resent by the deadline. -/
def reenvioAtrasado (recepcao : Nat) (reenviado : Option Nat) (hoje : Nat) : Bool :=
  decide (reenvioPrazo recepcao < hoje) &&
    match reenviado with
    | some r => decide (reenvioPrazo recepcao < r)
    | none => true

/-- Source: Lei 98/1997 [corpo] art. 82 n.º 3 (vigor 2006-09-03). After the preliminary verification the file is
declared in conformity or, if there are doubts on legality, presented at the first daily visa session. -/
inductive Verificacao | declaracaoConformidade | primeiraSessaoDiariaVisto
  deriving DecidableEq, Repr

/-- Source: Lei 98/1997 [corpo] art. 82 n.º 3 (vigor 2006-09-03). Outcome once the verification
period has ended. Art. 83 n.º 2 excludes the declaration of conformity in some files, which this
function does not see. -/
def resultadoVerificacao (duvidasLegalidade : Bool) : Verificacao :=
  if duvidasLegalidade then .primeiraSessaoDiariaVisto else .declaracaoConformidade

/-- Source: Lei 98/1997 [corpo] art. 82 n.º 4 (vigor 2006-09-03). Consequence of missing the deadline of n.º 2 or those
of art. 81: not a ground to refuse the visa. -/
def fundamentoRecusaVisto (_prazoN2OuArt81Inobservado : Bool) : Bool := false

/-- Source: Lei 98/1997 [corpo] art. 82 n.º 4 (vigor 2006-09-03). Consequence of missing the deadline of n.º 2 or those
of art. 81: all expenses arising from the act or contract cease immediately. -/
def despesasCessam (prazoN2OuArt81Inobservado : Bool) : Bool := prazoN2OuArt81Inobservado

/-! ## Artigo 85.º: visto tácito -/

/-- The term of the tacit-visa period, searching `fuel` days: the day on which the `k`-th counted day from `d` is reached. -/
def termoAux (counts : Nat → Bool) : Nat → Nat → Nat → Option Nat
  | 0, _, _ => none
  | f + 1, d, k =>
    if counts d then (if k ≤ 1 then some d else termoAux counts f (d + 1) (k - 1))
    else termoAux counts f (d + 1) k

/-- Source: Lei 98/1997 [corpo] art. 85 n.º 3 (vigor 1900-01-01). A day counts for the tacit-visa period if it is a
working day (not Saturday, Sunday or holiday; judicial holidays do count) and not inside a suspension. A suspension
runs from the date of the request for elements to the date of registration of the answer, both included. -/
def counts (biz : Nat → Bool) (suspensoes : List (Nat × Nat)) (d : Nat) : Bool :=
  biz d && !(suspensoes.any fun s => decide (s.1 ≤ d ∧ d ≤ s.2))

/-- Source: Lei 98/1997 [corpo] art. 85 n.º 1 (vigor 1900-01-01). The last day of the 30-day period after the date of
registration of entry (the 30th counted day after it). `none` if not reached within 4000 days. -/
def termo (counts : Nat → Bool) (registo : Nat) : Option Nat := termoAux counts 4000 (registo + 1) 30

/-- Source: Lei 98/1997 [corpo] art. 85 n.º 1 (vigor 1900-01-01). A refusal decided on `r` is in time if it is not after
the term. -/
def recusaEmTempo (counts : Nat → Bool) (registo r : Nat) : Bool :=
  match termo counts registo with
  | some t => decide (r ≤ t)
  | none => true

/-- Source: Lei 98/1997 [corpo] art. 85 n.º 1 (vigor 1900-01-01). On `hoje` the act is deemed visaed
if the term has passed and no refusal was decided within it. `recusa` is the date of the decision of
refusal, if any. -/
def vistoTacito (counts : Nat → Bool) (registo : Nat) (recusa : Option Nat) (hoje : Nat) : Bool :=
  match termo counts registo with
  | some t => decide (t < hoje) && (match recusa with
    | some r => decide (t < r)
    | none => true)
  | none => false

/-- File registered on Friday, 12 September 2025: the 30th working day is 24 October. There is no
tacit visa on 15 September nor on 24 October, and there is one on the 25th. -/
example :
    let dias := counts calendario.biz []
    let registo := Date.toDays ⟨2025, 9, 12⟩
    vistoTacito dias registo none (Date.toDays ⟨2025, 9, 15⟩) = false ∧
      vistoTacito dias registo none (Date.toDays ⟨2025, 10, 24⟩) = false ∧
      vistoTacito dias registo none (Date.toDays ⟨2025, 10, 25⟩) = true := by decide +kernel

/-- With the suspension, a file registered on 10 July 2025 has a tacit visa on 23 August, and its
verification would only end on 10 September. -/
theorem verificacao_suspensa_depois_do_visto :
    let registo := Date.toDays ⟨2025, 7, 10⟩
    vistoTacito (counts calendario.biz []) registo none (Date.toDays ⟨2025, 8, 23⟩) = true ∧
      verificacaoPrazoSuspenso registo = Date.toDays ⟨2025, 9, 10⟩ := by decide +kernel

/-- Source: Lei 98/1997 [corpo] art. 85 n.º 1 (vigor 1900-01-01). The 5th working day after the term. -/
def quintoDiaUtil (counts biz : Nat → Bool) (registo : Nat) : Option Nat :=
  match termo counts registo with
  | some t => termoAux biz 4000 (t + 1) 5
  | none => none

/-- Source: Lei 98/1997 [corpo] art. 85 n.º 1 (vigor 1900-01-01). The service may begin execution on day `e` if 5 working
days have elapsed since the term (`e` is after the 5th) and the refusal communication has not been received by `e`.
`comunicacao` is the day on which the communication was received, if any. -/
def podeExecutar (counts biz : Nat → Bool) (registo e : Nat) (comunicacao : Option Nat) : Bool :=
  match quintoDiaUtil counts biz registo with
  | some q => decide (q < e) && (match comunicacao with | some c => decide (e < c) | none => true)
  | none => false

/-- Source: Lei 98/1997 [corpo] art. 85 n.º 2 (vigor 1900-01-01). The refusal, or at least its sense, is communicated on
the day it was decided. -/
def comunicacaoRecusaNoDia (decisao : Nat) : Nat := decisao

theorem termoAux_ge (c : Nat → Bool) : ∀ (f d k t : Nat), termoAux c f d k = some t → d + k ≤ t + 1 ∧ d ≤ t := by
  intro f
  induction f with
  | zero => intro d k t h; simp [termoAux] at h
  | succ f ih =>
    intro d k t h
    unfold termoAux at h
    by_cases hc : c d = true
    · simp only [hc, if_true] at h
      by_cases hk : k ≤ 1
      · simp only [hk, if_true] at h
        cases h; omega
      · simp only [hk, if_false] at h
        have := ih _ _ _ h; omega
    · simp only [hc, Bool.false_eq_true, if_false] at h
      have := ih _ _ _ h; omega

/-- With no days excluded the term is exactly registration + 30. -/
theorem termoAux_all (f d k : Nat) (hk : 1 ≤ k) (hf : k ≤ f) :
    termoAux (fun _ => true) f d k = some (d + k - 1) := by
  induction f generalizing d k with
  | zero => omega
  | succ f ih =>
    unfold termoAux
    simp only [if_true]
    by_cases h : k ≤ 1
    · have hk1 : k = 1 := by omega
      subst hk1
      simp
    · simp only [h, if_false]
      rw [ih (d + 1) (k - 1) (by omega) (by omega)]
      have : d + 1 + (k - 1) - 1 = d + k - 1 := by omega
      rw [this]

theorem termo_sem_exclusoes (registo : Nat) : termo (fun _ => true) registo = some (registo + 30) := by
  unfold termo
  rw [termoAux_all _ _ _ (by omega) (by omega)]; congr 1

/-- The term is never earlier than registration + 30: excluding days only postpones it. -/
theorem termo_ge (c : Nat → Bool) (registo t : Nat) (h : termo c registo = some t) : registo + 30 ≤ t := by
  obtain ⟨h1, _⟩ := termoAux_ge c 4000 (registo + 1) 30 t h; omega

/-- A refusal decided in time and communicated the same day (n.º 2) always arrives before execution may start. -/
theorem exec_blocked_by_timely_refusal (counts biz : Nat → Bool) (registo r e : Nat)
    (hr : recusaEmTempo counts registo r = true)
    (h : podeExecutar counts biz registo e (some (comunicacaoRecusaNoDia r)) = true) : False := by
  unfold podeExecutar quintoDiaUtil at h
  unfold recusaEmTempo at hr
  unfold comunicacaoRecusaNoDia at h
  cases ht : termo counts registo with
  | none => simp [ht] at h
  | some t =>
    simp only [ht] at h hr
    cases hq5 : termoAux biz 4000 (t + 1) 5 with
    | none => simp [hq5] at h
    | some q =>
      simp only [hq5] at h
      obtain ⟨h1, _⟩ := termoAux_ge biz 4000 (t + 1) 5 q hq5
      simp only [Bool.and_eq_true, decide_eq_true_eq] at h hr
      obtain ⟨a1, a2⟩ := h
      have h1' : (t : Nat) + 6 ≤ (q : Nat) + 1 := h1
      have a1' : (q : Nat) < e := a1
      have a2' : e < r := a2
      have hr' : r ≤ (t : Nat) := hr
      omega

/-- Reading remark: a refusal decided after the term (so the act is tacitly visaed) but communicated before execution may
start still blocks execution under the literal text of n.º 1. -/
theorem late_refusal_blocks_execution_not_visa :
    ∃ (counts biz : Nat → Bool) (registo r e : Nat),
      vistoTacito counts registo (some r) e = true ∧
      podeExecutar counts biz registo e (some r) = false ∧
      podeExecutar counts biz registo e none = true := by
  refine ⟨fun _ => true, fun _ => true, 0, 32, 36, ?_, ?_, ?_⟩ <;> decide

/-! ## Artigo 89.º: competência para requerer julgamento -/

/-- Source: Lei 98/1997 [corpo] art. 89 n.º 1 (vigor 2006-09-03). Who may request the judgment of the processes of
art. 58. -/
inductive Requerente
  | ministerioPublico
  | orgaoDireccaoSuperintendenciaTutela
  | orgaoControloInterno
  deriving DecidableEq, Repr

/-- Source: Lei 98/1997 [corpo] art. 89 n.º 2 (vigor 2006-09-03). The subsidiary right may be used
on `hoje`: from the publication of the dispatch until the 30th day after it, or the next working
day, without suspension. -/
def dentroDoPrazoSubsidiario (despachoMP : Option Nat) (hoje : Nat) : Bool :=
  match despachoMP with
  | some p => decide (p ≤ hoje ∧ hoje ≤ cpcEnd calendario true p 30)
  | none => false

/-- Dispatch published on 12 September 2025: the 30 days end on Sunday, 12 October, and pass to the
13th. -/
example :
    let despacho := some (Date.toDays ⟨2025, 9, 12⟩)
    dentroDoPrazoSubsidiario despacho (Date.toDays ⟨2025, 10, 13⟩) = true ∧
      dentroDoPrazoSubsidiario despacho (Date.toDays ⟨2025, 10, 14⟩) = false := by
  decide +kernel

/-- Source: Lei 98/1997 [corpo] art. 89 n.º 1 and n.º 2 (vigor 2006-09-03). The Ministério Público may always request.
Direction/supervision organs (b) only for reports of control actions of the Tribunal; internal control organs (c) only if
they are those responsible for the reports of art. 12 n.º 2 b). Both b) and c) act subsidiarily: only within 30 days from
the publication of the Ministério Público's dispatch declaring it does not request. `despachoMP` is that publication day and
`hoje` the day of the request. -/
def podeRequerer (r : Requerente) (relatorioDeAccaoDoTribunal orgaoResponsavelRelatorio : Bool)
    (despachoMP : Option Nat) (hoje : Nat) : Bool :=
  match r with
  | .ministerioPublico => true
  | .orgaoDireccaoSuperintendenciaTutela =>
    relatorioDeAccaoDoTribunal && dentroDoPrazoSubsidiario despachoMP hoje
  | .orgaoControloInterno =>
    orgaoResponsavelRelatorio && dentroDoPrazoSubsidiario despachoMP hoje

/-- Source: Lei 98/1997 [corpo] art. 89 n.º 3 (vigor 2006-09-03). The entities of alíneas b) and c) may be represented by
law graduates with legal support functions; the Ministério Público is not in this rule. -/
def podeSerRepresentadoPorLicenciado (r : Requerente) : Bool :=
  match r with
  | .ministerioPublico => false
  | _ => true

/-! ## Artigo 91.º: citação -/

/-- Source: Lei 98/1997 [corpo] art. 91 n.º 1 (vigor 2006-09-03). Days the defendant has to contest or pay voluntarily. -/
def prazoContestar : Nat := 30

/-- Source: Lei 98/1997 [corpo] art. 91 n.º 1 and n.º 4 (vigor 2006-09-03). Length of the period to contest or pay: 30
days, plus an extension of at most 30 days that the judge may grant, at the request of the cited person, when the
circumstances (complexity, volume of the questions) justify it. -/
def prazoContestacao (pedidaProrrogacao justificada : Bool) (dias : Nat) : Nat :=
  if pedidaProrrogacao && justificada && 0 < dias then prazoContestar + min dias 30 else prazoContestar

/-- Source: Lei 98/1997 [corpo] art. 91 n.º 4 (vigor 2006-09-03). The other reading of "até ao limite máximo de 30 dias":
the whole period may not exceed 30 days. -/
def prazoContestacaoLeituraTotal (pedidaProrrogacao justificada : Bool) (dias : Nat) : Nat :=
  min 30 (prazoContestacao pedidaProrrogacao justificada dias)

/-- Source: Lei 98/1997 [corpo] art. 91 n.º 1 (vigor 2006-09-03). The citation is made unless there is reason for liminar
dismissal. -/
def citar (razaoIndeferimentoLiminar : Bool) : Bool := !razaoIndeferimentoLiminar

/-- Source: Lei 98/1997 [corpo] art. 91 n.º 2 (vigor 2006-09-03). Ways of citation. -/
inductive FormaCitacao | cartaRegistadaAvisoRecepcao | actoPessoalFuncionario | outra
  deriving DecidableEq, Repr

/-- Source: Lei 98/1997 [corpo] art. 91 n.º 2 (vigor 2006-09-03). The citation is personal, by registered letter with
acknowledgement of receipt or by personal act of a court official, always delivering a copy of the request. -/
def citacaoValida (f : FormaCitacao) (entregueAoCitando entregueCopia : Bool) : Bool :=
  f != .outra && entregueAoCitando && entregueCopia

/-- Source: Lei 98/1997 [corpo] art. 91 n.º 5 (vigor 2006-09-03). Voluntary payment of the amount requested by the
Ministério Público within the contestation period is exempt from emolumentos. -/
def isentoEmolumentos (citacao pagamento : Nat) (pedidaProrrogacao justificada : Bool) (dias : Nat) : Bool :=
  decide (pagamento ≤ fimProcessual citacao (prazoContestacao pedidaProrrogacao justificada dias))

/-- Cited on 10 July 2025: the 30 days end on 25 September. -/
example :
    let citacao := Date.toDays ⟨2025, 7, 10⟩
    isentoEmolumentos citacao (Date.toDays ⟨2025, 9, 25⟩) false false 0 = true ∧
      isentoEmolumentos citacao (Date.toDays ⟨2025, 9, 26⟩) false false 0 = false := by
  decide +kernel

theorem prazoContestacao_le (p j : Bool) (d : Nat) : prazoContestacao p j d ≤ 60 := by
  unfold prazoContestacao prazoContestar
  split <;> omega

/-- The reading that caps the whole period at 30 days makes the extension of n.º 4 empty. -/
theorem prorrogacao_leitura_total_vazia (p j : Bool) (d : Nat) :
    prazoContestacaoLeituraTotal p j d = prazoContestar := by
  unfold prazoContestacaoLeituraTotal prazoContestacao prazoContestar
  split <;> omega

/-! ## Artigo 92.º: requisitos da contestação -/

/-- Source: Lei 98/1997 [corpo] art. 92 n.º 2 (vigor 2015-04-01). Last day to alter or add means of proof: eight days
before the trial. -/
def ultimoDiaProvas (julgamento : Nat) : Nat := julgamento - 8

/-- Source: Lei 98/1997 [corpo] art. 92 n.º 2 (vigor 2015-04-01). The proof is presented with the contestation, within the
limit of art. 90 n.º 3 (`dentroLimiteArt90`), or altered or added up to eight days before the trial. -/
def provaAdmitida (comContestacao dentroLimiteArt90 : Bool) (apresentacao julgamento : Nat) : Bool :=
  (comContestacao && dentroLimiteArt90) || (dentroLimiteArt90 && decide (apresentacao ≤ ultimoDiaProvas julgamento))

/-- Source: Lei 98/1997 [corpo] art. 92 n.º 3 (vigor 2015-04-01). Without a contestation the defendant may still present
proof, indicating the facts it is for, within the period of the previous number (read as the period up to eight days
before the trial). -/
def provasSemContestacao (apresentacao julgamento : Nat) (indicaFactos : Bool) : Bool :=
  indicaFactos && decide (apresentacao ≤ ultimoDiaProvas julgamento)

/-- Source: Lei 98/1997 [corpo] art. 92 n.º 3 (vigor 2015-04-01). The other reading: the period is the one to contest
(starting on the citation, with the extension of art. 91 n.º 4). -/
def provasSemContestacaoAteContestacao (apresentacao citacao : Nat) (indicaFactos : Bool)
    (pedidaProrrogacao justificada : Bool) (dias : Nat) : Bool :=
  indicaFactos &&
    decide (apresentacao ≤
      fimProcessual citacao (prazoContestacao pedidaProrrogacao justificada dias))

/-- Source: Lei 98/1997 [corpo] art. 92 n.º 4 (vigor 2015-04-01). The lack of contestation has no cominatory effect: the
facts are not taken as admitted. -/
def factosAdmitidosPorFaltaContestacao (_contestou : Bool) : Bool := false

/-- Source: Lei 98/1997 [corpo] art. 92 n.º 5 (vigor 2015-04-01). The defendant must be represented by a lawyer, whom the
court appoints (under the applicable law) if the defendant has not constituted one. -/
def advogadoNomeadoPeloTribunal (constituiuAdvogado : Bool) : Bool := !constituiuAdvogado

/-- The two readings of art. 92 n.º 3 differ: a defendant cited on 12 September 2025, with the trial
on 15 December, who presents proof on 3 November is in time under the eight-days reading and late
under the contestation reading. -/
theorem leituras92_diferem :
    provasSemContestacao (Date.toDays ⟨2025, 11, 3⟩) (Date.toDays ⟨2025, 12, 15⟩) true = true ∧
      provasSemContestacaoAteContestacao (Date.toDays ⟨2025, 11, 3⟩) (Date.toDays ⟨2025, 9, 12⟩)
        true false false 0 = false := by decide +kernel

/-! ## Artigos 93.º, 93.º-B e 93.º-C: audiência -/

/-- Source: Lei 98/1997 [corpo] art. 93 n.º 1 (vigor 2015-04-01). The hearing is scheduled within 30 days (the start
is not stated, so it is a parameter); the statute is silent on the consequence. -/
def audienciaMarcadaEmTempo (inicio marcacao : Nat) : Bool :=
  decide (marcacao ≤ fimProcessual inicio 30)

/-- Source: Lei 98/1997 [corpo] art. 93 n.º 1 (vigor 2015-04-01). The hearing is held before a single judge. -/
def juizesNaAudiencia : Nat := 1

/-- Source: Lei 98/1997 [corpo] art. 93 n.º 2 (vigor 2015-04-01). The presence of the defendant at the trial is not
mandatory. -/
def presencaDemandadoObrigatoria : Bool := false

/-- Source: Lei 98/1997 [corpo] art. 93-B n.º 1 (vigor 2015-04-01). The hearing is continuous and may be interrupted
only for force majeure or absolute necessity. -/
def interrupcaoPermitida (forcaMaior necessidadeAbsoluta : Bool) : Bool := forcaMaior || necessidadeAbsoluta

/-- Source: Lei 98/1997 [corpo] art. 93-B n.º 2 (vigor 2015-04-01). If the hearing cannot end in one day it is suspended and
the judge, with the agreement of the parties, schedules the continuation for the nearest date: the date chosen is
valid if it is not later than the nearest available date. -/
def continuacaoValida (acordoPartes : Bool) (dataMarcada maisProxima : Nat) : Bool :=
  acordoPartes && decide (dataMarcada ≤ maisProxima)

/-- Number of days in `(suspensao, continuacao]` that are not excluded. -/
def diasContados (excluido : Nat → Bool) (suspensao continuacao : Nat) : Nat :=
  ((List.range (continuacao - suspensao)).filter fun i => !excluido (suspensao + 1 + i)).length

/-- Source: Lei 98/1997 [corpo] art. 93-B n.º 3 and n.º 4 (vigor 2015-04-01). If the continuation does not occur within the 30
immediate days, because of an impediment of the Tribunal or of the lawyers by other judicial service already scheduled,
the reason must be recorded in the minutes, identifying the diligence and the process. The days of judicial holidays and
of waiting for diligences for reasons alien to the court (`excluido`) are not counted. -/
def registoEmAtaObrigatorio (excluido : Nat → Bool) (suspensao continuacao : Nat) (impedimentoOutroServico : Bool) : Bool :=
  impedimentoOutroServico && decide (30 < diasContados excluido suspensao continuacao)

/-- Source: Lei 98/1997 [corpo] art. 93-B n.º 5 (vigor 2015-04-01). Persons heard may not leave without the judge's
authorisation, which is not granted when any party opposes. -/
def pode_ausentar_se (autorizaJuiz oposicaoDeParte : Bool) : Bool := autorizaJuiz && !oposicaoDeParte

/-- Source: Lei 98/1997 [corpo] art. 93-C n.º 1 (vigor 2015-04-01). Acts of the hearing. -/
inductive AtoAudiencia
  | depoimentoDemandado
  | provaDoRequerimento
  | provaDaContestacao
  | alegacoesOrais
  deriving DecidableEq, Repr

/-- Source: Lei 98/1997 [corpo] art. 93-C n.º 1 (vigor 2015-04-01). Order of the acts: statement of the defendant (only if
he asks for it), proof of the request (art. 90), proof of art. 92 n.º 2, oral arguments. -/
def ordemAtos (demandadoSolicita : Bool) : List AtoAudiencia :=
  (if demandadoSolicita then [.depoimentoDemandado] else []) ++
    [.provaDoRequerimento, .provaDaContestacao, .alegacoesOrais]

/-- Source: Lei 98/1997 [corpo] art. 93-C n.º 1 d) (vigor 2015-04-01). Each lawyer may reply once. -/
def replicasPorAdvogado : Nat := 1

/-- Source: Lei 98/1997 [corpo] art. 93-C n.º 2 (vigor 2015-04-01). Oral arguments may not exceed one hour per lawyer and
replies twenty minutes (minutes used). -/
def duracaoAlegacoesValida (alegacaoMin replicaMin : Nat) : Bool := decide (alegacaoMin ≤ 60 ∧ replicaMin ≤ 20)

theorem ordemAtos_fim (b : Bool) : (ordemAtos b).getLast? = some .alegacoesOrais := by
  cases b <;> simp [ordemAtos]

/-! ## Artigo 94.º: sentença -/

/-- Source: Lei 98/1997 [corpo] art. 94 n.º 1 (vigor 2015-04-01). Last day to give the sentence: 30 days from the
conclusion of the process to the judge after the closing of the hearing. -/
def sentencaPrazo (conclusao : Nat) : Nat := fimProcessual conclusao 30

/-- Parts of a sentence. -/
structure Sentenca where
  identificaPartes : Bool
  resumeConclusoesRequerimento : Bool
  resumeConclusoesContestacao : Bool
  factosProvadosENaoProvados : Bool
  analiseCriticaProvas : Bool
  fundamentosDireito : Bool
  disposicoesLegais : Bool
  decisao : Bool
  dataEAssinatura : Bool

/-- Source: Lei 98/1997 [corpo] art. 94 n.º 2 a 4 (vigor 2015-04-01). The sentence identifies the applicant and the
defendant and summarises the conclusions of the request and, if filed, of the contestation (n.º 2); gives the grounds,
listing the facts found proved and not proved with a critical and concise analysis of the evidence, and the legal grounds
(n.º 3); and ends with the dispositive: applicable provisions, decision of conviction or acquittal, date and signature of
the judge (n.º 4). -/
def sentencaCompleta (s : Sentenca) (houveContestacao : Bool) : Bool :=
  s.identificaPartes && s.resumeConclusoesRequerimento && (!houveContestacao || s.resumeConclusoesContestacao) &&
  s.factosProvadosENaoProvados && s.analiseCriticaProvas && s.fundamentosDireito &&
  s.disposicoesLegais && s.decisao && s.dataEAssinatura

/-- Source: Lei 98/1997 [corpo] art. 94 n.º 5 (vigor 2015-04-01). In cases of manifest simplicity the sentence may be dictated
to the minutes at once, succinctly grounded. -/
def podeDitarParaAta (manifestaSimplicidade : Bool) : Bool := manifestaSimplicidade

/-- Source: Lei 98/1997 [corpo] art. 94 n.º 6 (vigor 2015-04-01). A sentence that condemns to reposição for financial
responsibility must fix the date from which default interest is due. -/
def sentencaReposicaoValida (condenaReposicao fixaDataJuros : Bool) : Bool := !condenaReposicao || fixaDataJuros

/-- Source: Lei 98/1997 [corpo] art. 94 n.º 7 (vigor 2015-04-01). Where the account of gerência was externally verified,
the sentence homologates the closing balance in the report. -/
def sentencaHomologaSaldo (houveVerificacaoExterna : Bool) : Bool := houveVerificacaoExterna

/-- Source: Lei 98/1997 [corpo] art. 94 n.º 8 (vigor 2015-04-01). In those cases, if there is condemnation to reposição,
the homologation of the closing balance and the extinction of the responsibility occur only after full payment. -/
def saldoHomologadoEResponsabilidadeExtinta (condenadoReposicao : Bool) (pago montante : Int) : Bool :=
  !condenadoReposicao || decide (montante ≤ pago)

/-- Source: Lei 98/1997 [corpo] art. 94 n.º 9 (vigor 2015-04-01). The sentence that condemns to reposição or multa
fixes the emolumentos owed by the defendant. -/
def sentencaFixaEmolumentos (condenaReposicaoOuMulta : Bool) : Bool := condenaReposicaoOuMulta

/-! ## Artigos 97.º a 99.º: recursos -/

/-- Source: Lei 98/1997 [corpo] art. 97 n.º 1 (vigor 2015-04-01). Last day to file the appeal: 15 days from the notification
of the decision. -/
def recursoPrazo (notificacao : Nat) : Nat := fimProcessual notificacao 15

/-- Notified on 10 July 2025: until 10 September. -/
example : recursoPrazo (Date.toDays ⟨2025, 7, 10⟩) = Date.toDays ⟨2025, 9, 10⟩ := by decide +kernel

/-- Source: Lei 98/1997 [corpo] art. 97 n.º 2 (vigor 2015-04-01). The judge who reported the appealed decision cannot report
the appeal nor take part in its judgment. -/
def juizPodeRelatarERecurso (relatorDaDecisao juiz : Nat) : Bool := juiz != relatorDaDecisao

/-- Source: Lei 98/1997 [corpo] art. 97 n.º 3 (vigor 2015-04-01). The rapporteur has 48 hours from the conclusion to admit
or reject the appeal liminarily. -/
def admissaoPrazoHoras : Nat := 48

/-- Source: Lei 98/1997 [corpo] art. 97 n.º 3 (vigor 2015-04-01). The decision on admission is in time if taken within 48
hours of the conclusion (hours counted from any origin). -/
def admissaoEmTempo (conclusaoHora decisaoHora : Nat) : Bool := decide (decisaoHora ≤ conclusaoHora + admissaoPrazoHoras)

/-- Kinds of final decision. -/
inductive DecisaoFinal
  | recusaVisto
  | condenacaoSancionatoria
  | condenacaoReintegratoria
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 98/1997 [corpo] art. 97 n.º 4 and n.º 5 (vigor 2015-04-01). The appeal has suspensive effect against a final
refusal of visa or a conviction for sanctioning responsibility; against a conviction for reintegratory responsibility
only if a bond (caução) is given. For other decisions the article says nothing (`none`). -/
def efeitoSuspensivo (d : DecisaoFinal) (caucaoPrestada : Bool) : Option Bool :=
  match d with
  | .recusaVisto => some true
  | .condenacaoSancionatoria => some true
  | .condenacaoReintegratoria => some caucaoPrestada
  | .outra => none

/-- Source: Lei 98/1997 [corpo] art. 97 n.º 6 (vigor 2015-04-01). A lawyer is always mandatory in appeals. -/
def advogadoObrigatorioRecurso : Bool := true

/-- Source: Lei 98/1997 [corpo] art. 97 n.º 7 (vigor 2015-04-01). No preparos; emolumentos are due if the appeal fails. -/
def emolumentosRecurso (improcedente : Bool) : Bool := improcedente

/-- Source: Lei 98/1997 [corpo] art. 97 n.º 7 (vigor 2015-04-01). No preparos are payable in appeals. -/
def preparosDevidos : Bool := false

/-- Source: Lei 98/1997 [corpo] art. 98 n.º 1 (vigor 1900-01-01). Last day to complain against the order not admitting the
appeal: 10 days (the statute does not say from when; from the notification of the order). -/
def reclamacaoPrazo (notificacao : Nat) : Nat := fimProcessual notificacao 10

/-- Notified on 10 July 2025: until 5 September. -/
example : reclamacaoPrazo (Date.toDays ⟨2025, 7, 10⟩) = Date.toDays ⟨2025, 9, 5⟩ := by
  decide +kernel

/-- Outcome of a complaint at the rapporteur's level. -/
inductive DestinoReclamacao | recursoProsseguePeloRelator | sobeAoPlenarioDaSeccao
  deriving DecidableEq, Repr

/-- Source: Lei 98/1997 [corpo] art. 98 n.º 2 and n.º 3 (vigor 1900-01-01). The rapporteur may repair the order and let the
appeal proceed; if he upholds the liminar rejection, the complaint goes to the plenary of the section. -/
def destinoReclamacao (relatorRepara : Bool) : DestinoReclamacao :=
  if relatorRepara then .recursoProsseguePeloRelator else .sobeAoPlenarioDaSeccao

/-- Source: Lei 98/1997 [corpo] art. 99 n.º 1 (vigor 1900-01-01). Days given to the Ministério
Público for its opinion, when it is not the appellant. -/
def vistaMPDias : Nat := 15

/-- Source: Lei 98/1997 [corpo] art. 99 n.º 1 (vigor 1900-01-01). Once admitted, the files go to the Ministério Público for 15
days for an opinion, if it is not the appellant. -/
def vistaAoMP (recorrenteEMP : Bool) (admissao : Nat) : Option Nat :=
  if recorrenteEMP then none else some (fimProcessual admissao vistaMPDias)

/-- Source: Lei 98/1997 [corpo] art. 99 n.º 2 (vigor 1900-01-01). If the appellant is the Ministério
Público, the entity directly affected by the appealed decision is notified of the appeal and has 15
days to answer. -/
def respostaEntidadeAfetadaPrazo (recorrenteEMP : Bool) (notificacao : Nat) : Option Nat :=
  if recorrenteEMP then some (fimProcessual notificacao 15) else none

/-- Source: Lei 98/1997 [corpo] art. 99 n.º 3 (vigor 1900-01-01). If the opinion raises new questions the appellant is
notified to state a position within 15 days. -/
def pronunciaRecorrentePrazo (novasQuestoes : Bool) (notificacao : Nat) : Option Nat :=
  if novasQuestoes then some (fimProcessual notificacao 15) else none

/-- Source: Lei 98/1997 [corpo] art. 99 n.º 4 (vigor 1900-01-01). After the opinion or the end of the previous period, the files
go to the other judges for three days, only if the view was not dispensed. -/
def vistaJuizesPrazo (dispensada : Bool) (inicio : Nat) : Option Nat :=
  if dispensada then none else some (fimProcessual inicio 3)

/-- Source: Lei 98/1997 [corpo] art. 99 n.º 5 (vigor 1900-01-01). At any time the rapporteur may order the diligences
indispensable to the decision. -/
def relatorPodeOrdenarDiligencias (indispensaveisAdecisao : Bool) : Bool := indispensaveisAdecisao

/-! ## Artigos 102.º e 103.º: recurso para uniformização de jurisprudência -/

/-- Source: Lei 98/1997 [corpo] art. 102 n.º 1 (vigor 1900-01-01). Last day for the rapporteur to admit or liminarily dismiss
the appeal: five days from the conclusion. -/
def despachoAdmissaoPrazo (conclusao : Nat) : Nat := fimProcessual conclusao 5

/-- Stages of the appeal for uniform jurisprudence. -/
inductive FaseRecursoUniformizacao
  | indeferidoLiminarmente
  | vistaMPParecer
  | vistasJuizesSecaoEProjecto
  | findo
  | vistasPlenarioGeral
  deriving DecidableEq, Repr

/-- Source: Lei 98/1997 [corpo] arts. 102 n.os 1 a 4, 103 n.º 1 (vigor 1900-01-01). The stages of
the appeal, in order. What is admitted goes to the Ministério Público. If the rapporteur finds no
opposition of judgments, the section sees the files and its plenary ends the appeal or finds the
opposition. With opposition, the files go to the general plenary. -/
def fases102 (admitidoLiminarmente relatorEntendeSemOposicao : Bool)
    (plenarioSeccaoDeliberaSemOposicao : Bool) : List FaseRecursoUniformizacao :=
  if !admitidoLiminarmente then [.indeferidoLiminarmente]
  else if relatorEntendeSemOposicao then
    [.vistaMPParecer, .vistasJuizesSecaoEProjecto,
      if plenarioSeccaoDeliberaSemOposicao then .findo else .vistasPlenarioGeral]
  else [.vistaMPParecer, .vistasPlenarioGeral]

/-- An appeal that is admitted ends at the general plenary, unless the rapporteur and the section
both find no opposition. -/
theorem fases102_plenario_geral (r p : Bool) :
    (fases102 true r p).getLast? = some .vistasPlenarioGeral ↔ (r && p) = false := by
  cases r <;> cases p <;> decide

/-- Source: Lei 98/1997 [corpo] art. 103 n.º 1 (vigor 1900-01-01). Days of vista to the other judges of the general plenary
and the President, once the opposition is verified. -/
def vistaPlenarioDias : Nat := 5

/-- Source: Lei 98/1997 [corpo] art. 103 n.º 1 (vigor 1900-01-01). Last day of that vista. -/
def vistaPlenarioPrazo (inicio : Nat) : Nat := fimProcessual inicio vistaPlenarioDias

/-- Source: Lei 98/1997 [corpo] art. 103 n.º 2 (vigor 1900-01-01). The section's finding of opposition does not bind the
general plenary. -/
def plenarioGeralVinculadoPelaSeccao : Bool := false

/-- Source: Lei 98/1997 [corpo] art. 103 n.º 3 (vigor 1900-01-01). The doctrine of a judgment fixing jurisprudence binds the
Tribunal de Contas as long as the law is not modified. -/
def doutrinaObrigatoria (leiModificada : Bool) : Bool := !leiModificada

/-! ## Artigo 114.º: disposições transitórias -/

/-- Amounts in escudos (1 conto = 1000 escudos). -/
abbrev Escudos := Int

/-- Acts of art. 114 n.º 1. -/
inductive ActoTransitorio
  | minutaContrato (valor : Escudos)
  | promocaoPorReestruturacao (implicaAumentoEscalao : Bool)
  | contratoAdministrativoProvimento
  | primeiraNomeacaoQuadros
  | outro
  deriving Repr

/-- Source: Lei 98/1997 [corpo] art. 114 n.º 1 (vigor 1999-01-09). Additionally subject to prior review: up to 31 December
1997, draft contracts of value at least the amount fixed under art. 48 (`limiar`) and promotions, progressions,
reclassifications and transitions resulting exclusively from restructuring when they imply an increase of salary
scale; up to 31 December 1998, administrative provision contracts and all first appointments to the staff. -/
def sujeitoFiscalizacaoTransitoria (a : ActoTransitorio) (data : Law.Date) (limiar : Escudos) : Bool :=
  match a with
  | .minutaContrato v => decide (data ≤ ⟨1997, 12, 31⟩) && decide (limiar ≤ v)
  | .promocaoPorReestruturacao aumento => decide (data ≤ ⟨1997, 12, 31⟩) && aumento
  | .contratoAdministrativoProvimento => decide (data ≤ ⟨1998, 12, 31⟩)
  | .primeiraNomeacaoQuadros => decide (data ≤ ⟨1998, 12, 31⟩)
  | .outro => false

/-- Source: Lei 98/1997 [corpo] art. 114 n.º 2 (vigor 1999-01-09). From 1 January 1998 the acts of art. 46 n.º 1 a) and b) and
those of n.º 1 b) of art. 114 may produce all their effects before the visa, except payment of the price, where applicable. -/
def efeitosAntesDoVisto (data : Law.Date) (actoArt46aOuB actoArt114n1b : Bool) : Bool :=
  decide (⟨1998, 1, 1⟩ ≤ data) && (actoArt46aOuB || actoArt114n1b)

/-- Source: Lei 98/1997 [corpo] art. 114 n.º 2 (vigor 1999-01-09). The payment of the price is not allowed before the visa. -/
def pagamentoPrecoAntesDoVisto : Bool := false

/-- Exclusions of art. 114 n.º 3. -/
inductive Exclusao
  | nomeacaoPresidenteRepublica
  | nomeacaoGovernoEGabinetes
  | promocoesEtcPessoal
  | provimentoJuizesEMagistradosMP
  | provimentoMilitar
  | mobilidade
  | contratoTermoCerto
  deriving DecidableEq, Repr

/-- Source: Lei 98/1997 [corpo] art. 114 n.º 3 (vigor 1999-01-09). The listed acts are excluded from prior review; the
exclusion of promotions, progressions, reclassifications and transitions (c) does not cover those resulting exclusively from
restructuring. -/
def excluidoDaFiscalizacao (e : Option Exclusao) (a : ActoTransitorio) : Bool :=
  match e, a with
  | none, _ => false
  | some .promocoesEtcPessoal, .promocaoPorReestruturacao _ => false
  | some _, _ => true

/-- Source: Lei 98/1997 [corpo] art. 114 n.º 1 and n.º 3 (vigor 1999-01-09). An act is sent for transitional prior review if
it is in n.º 1 and not excluded by n.º 3. -/
def remeterAoTribunal (a : ActoTransitorio) (data : Law.Date) (limiar : Escudos) (e : Option Exclusao) : Bool :=
  sujeitoFiscalizacaoTransitoria a data limiar && !excluidoDaFiscalizacao e a

/-- Source: Lei 98/1997 [corpo] art. 114 n.º 4 (vigor 1999-01-09). For the contracts of art. 46 n.º 1 b), only those made by
direct or indirect administration of the State or of the Autonomous Regions, local authorities, federations and
associations of municipalities, that exceed the amount defined annually, are sent. -/
def contratoArt46bRemetido (entidadeEnumerada : Bool) (valor montanteAnual : Escudos) : Bool :=
  entidadeEnumerada && decide (montanteAnual < valor)

/-- Source: Lei 98/1997 [corpo] art. 114 n.º 5 (vigor 1999-01-09). Rounding up to the next hundred contos (100 000 escudos),
not below the amount. -/
def arredonda (x : Int) : Int := ((x + 99999) / 100000) * 100000

/-- Source: Lei 98/1997 [corpo] art. 114 n.º 5 (vigor 1999-01-09). Rounding to the hundred contos strictly above the amount. -/
def arredondaEstrito (x : Int) : Int := (x / 100000 + 1) * 100000

/-- Source: Lei 98/1997 [corpo] art. 114 n.º 5 (vigor 1999-01-09). The amount for 1997 is 600 times the value of index 100
of the general scale of the public service (`indice100`, in escudos), rounded up to the next hundred contos. -/
def montante1997 (indice100 : Escudos) : Escudos := arredonda (600 * indice100)

/-- Strict version of `montante1997`. -/
def montante1997Estrito (indice100 : Escudos) : Escudos := arredondaEstrito (600 * indice100)

theorem arredondamentos_diferem (x : Int) (_hx : 0 ≤ x) :
    arredonda x ≠ arredondaEstrito x ↔ x % 100000 = 0 := by
  unfold arredonda arredondaEstrito
  omega

theorem arredonda_ge (x : Int) : x ≤ arredonda x := by
  unfold arredonda; omega

theorem arredonda_lt (x : Int) : arredonda x < x + 100000 := by
  unfold arredonda; omega

end Law.Acts.Lei_98_1997.P002
