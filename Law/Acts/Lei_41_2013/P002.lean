import Law.Common
import Law.Prazos.Counting

/-!
# Código de Processo Civil (Lei 41/2013, anexo): instance, incidents, documents, experts, witnesses

## Articles formalized
CPC 261, 265, 272, 276, 279 (changes, suspension and end of the instance), 298 (special criteria for the value of the
action), 324, 344, 357, 361 (incidents), 394 (arrest of ships), 423, 444, 445, 446, 450, 451 (documents and
falsity), 471, 483, 487 (experts), 505, 508, 510, 526 (witnesses).

## Modelling choices and readings
* Days are `Date.toDays` numbers. A period in days in which an act must be done ends on `Law.Prazos.cpcEnd C u s n`
  (CPC 138: start day excluded, suspended in judicial holidays unless the process is urgent, flag `u`, moved to the next
  open day). An act is in time up to that day; the three extra days with a fine of CPC 139 n.º 5 and *justo impedimento*
  are not added. The 30 days of 279 n.º 2 and 344 n.º 2 follow the same regime (138 n.º 4).
* A waiting period ("passados", "decorridos" n days: 324, 510, 526) is over from the day after its n-th counted day
  (`decorridos`); it is suspended in judicial holidays, but its end is not moved, because 138 n.º 2 speaks of periods "para a
  prática do ato".
* "Mais de 30 dias" of a state of things (276 n.º 4, 450 n.º 4) is a plain number of days. Months follow `addMonths`.
* 265 covers only the case without agreement (with agreement: 264). N.º 6 is read as a further limit on changes that are
  each allowed; `modificacao_leituras` compares the reading as an autonomous permission.
* 272 n.º 2 limits only the suspension founded on the pending case, not the one for "outro motivo justificado". N.º 4:
  the agreed periods, placed end to end from the first day, must not pass the corresponding day three months later.
* 279 n.º 2: "se a nova ação for intentada ou o réu for citado" is read literally as alternatives; see `efeitos_leituras`.
* 298 n.º 1: the rent is monthly, so two and a half years are 30 rents.
* 324: the author may ask once the 60 days are over; the main action goes on after the cited defendants' period.
* 344 n.º 2: the two starting days are alternatives, so the later one decides. "Depois de … vendidos" is a later day.
* 394 n.º 2: the two days are read by the words as part of the condition ("que o juiz, dentro de dois dias, julgue
  idónea"), so a later decision does not prevent the seizure; they may also be read as a mere limit for the judge.
* 423 n.º 2: whether the 20 days counted back from the hearing skip judicial holidays is not said (`vinte_dias_leituras`).
* 446 n.º 3: after recognition, "nos termos do número anterior" is read as 10 days from knowledge of the later defect.
* 451 n.º 3 applies 446 to 450 to judicial acts; the periods of 451 n.ºs 1 and 2 are taken as special to them.
* 471 n.º 3 excludes an appeal on "impedimentos, suspeições ou escusas" and does not name the "dispensa legal" of n.º 1;
  the definition keeps to the words, without saying that an appeal exists in that case.
* 483 n.º 3 gives no maximum for the extension (`prorrogacao_leituras`).
* 505 n.º 3: "o tribunal e qualquer das partes podem, uma única vez" may mean once each or once in all
  (`esclarecimentos_leituras`). The start of the 10 days for the clarifications is not stated and is an input.
* 508 n.º 5: "a sanção" is read as the fine, not the order to appear under custody.
* 526 n.º 2 does not say from when the five days run; the starting day is an input.

## Findings
None claimed. Properties worth knowing: `arguicao_degrau` (446 n.º 2: learning of the falsity on the last day of the
period leaves no extra time, learning of it a day later gives ten more days; 471 n.º 1 has no such step),
`voto_terceiro_decide` (361 n.º 4), `citacao_absorvida` (279 n.º 2).

## Left out
Content of the incidents regulated elsewhere (316 ff., 358 to 360, 448, 449, 503), the general requirements of the arrest,
the amount of the fines, 361 n.º 2 (appointment of the arbitrators, by reference to that of the experts), 487 n.º 3
(object of the second examination), more than three arbitrators in 361.
-/

namespace Law.Acts.Lei_41_2013.P002

open Law.Prazos (Cal cpcEnd addC addMonths cpc_ge addC_mono_s addC_sub addC_all addC_ge roll_mono pt)

/-! ## Counting helpers -/

/-- The act of day `acto` is done in a period of `n` days started by an event of day `inicio` (CPC 138). -/
def emPrazo (C : Cal) (urgente : Bool) (inicio n acto : Nat) : Bool := decide (acto ≤ cpcEnd C urgente inicio n)

/-- Days that count for a procedural period: all in an urgent process, otherwise those outside judicial holidays. -/
def conta (C : Cal) (urgente : Bool) (d : Nat) : Bool := urgente || !C.fer d

/-- A waiting period of `n` days from `inicio` is over on the day `hoje`. -/
def decorridos (C : Cal) (urgente : Bool) (inicio n hoje : Nat) : Bool :=
  decide (addC (conta C urgente) inicio n < hoje)

/-- Not after a closing event, which may not have happened yet (`none`). -/
def ateEvento (fim : Option Nat) (acto : Nat) : Bool :=
  match fim with
  | none => true
  | some f => decide (acto ≤ f)

theorem cpcEnd_mono_inicio (C : Cal) (u : Bool) {s s' : Nat} (h : s ≤ s') (n : Nat) :
    cpcEnd C u s n ≤ cpcEnd C u s' n := by
  unfold cpcEnd
  apply roll_mono
  cases u
  · simpa using addC_mono_s _ h n
  · simp; omega

/-! ## Art. 261 — new parties after a decision of illegitimacy -/

/-- Source: Lei 41/2013 [anexo] art. 261 n.ºs 1 e 2 (vigor 2013-09-01). The author or counter-claimant may call the
missing person until the decision of illegitimacy becomes final (`transito`, `none` if not yet) or, if that decision
ended the process, in the 30 days after that. -/
def chamamentoTempestivo (C : Cal) (u : Bool) (autorOuReconvinte ilegitimidadePorFaltaDaPessoa : Bool)
    (transito : Option Nat) (decisaoPosTermo : Bool) (acto : Nat) : Bool :=
  autorOuReconvinte && ilegitimidadePorFaltaDaPessoa &&
    match transito with
    | none => true
    | some t => decide (acto ≤ t) || (decisaoPosTermo && emPrazo C u t 30 acto)

/-- What follows from the admission of the call. -/
structure EfeitosChamamento where
  instanciaRenovada : Bool
  /-- The author or counter-claimant bears the costs in which he was condemned. -/
  custasDaCondenacaoACargoDoChamante : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 261 n.º 2 (vigor 2013-09-01). If the call made after the end of the process is
admitted, the extinct instance is renewed and the caller pays the costs in which he was condemned. -/
def efeitosChamamento (instanciaExtinta admitido : Bool) : EfeitosChamamento :=
  ⟨instanciaExtinta && admitido, instanciaExtinta && admitido⟩

/-! ## Art. 265 — change of the claim and of the cause of action without agreement -/

/-- Source: Lei 41/2013 [anexo] art. 265 n.º 1 (vigor 1900-01-01). Without agreement the cause of action changes only
as a result of a confession of the defendant accepted by the author, in 10 days from the acceptance (`none` if there is
no accepted confession). -/
def alteraCausaDePedir (C : Cal) (u : Bool) (aceitacaoDaConfissao : Option Nat)
    (emConsequenciaDaConfissao : Bool) (acto : Nat) : Bool :=
  match aceitacaoDaConfissao with
  | none => false
  | some a => emConsequenciaDaConfissao && emPrazo C u a 10 acto

/-- Changes of the claim named in art. 265 n.ºs 2, 4 and 5. -/
inductive MudancaPedido
  | reducao
  /-- Enlargement; the flag says if it is the development or consequence of the original claim. -/
  | ampliacao (desenvolvimentoOuConsequencia : Bool)
  /-- Compulsory penalty of CC 829-A n.º 1. "nos termos do n.º 2", with the same flag. -/
  | sancaoCompulsoria (desenvolvimentoOuConsequencia : Bool)
  /-- Compensation as an income (CC 567) in an action of civil liability. -/
  | indemnizacaoEmRenda (acaoDeResponsabilidadeCivil : Bool)

/-- Source: Lei 41/2013 [anexo] art. 265 n.ºs 2, 4 e 5 (vigor 1900-01-01). Reduction at any time; enlargement and
compulsory penalty until the discussion closes in 1st instance, if they develop or follow from the original claim;
compensation as an income until the final hearing closes in 1st instance. -/
def alteraPedido (fimDiscussao fimAudienciaFinal : Option Nat) (acto : Nat) : MudancaPedido → Bool
  | .reducao => true
  | .ampliacao d => d && ateEvento fimDiscussao acto
  | .sancaoCompulsoria d => d && ateEvento fimDiscussao acto
  | .indemnizacaoEmRenda r => r && ateEvento fimAudienciaFinal acto

/-- Source: Lei 41/2013 [anexo] art. 265 n.º 3 (vigor 1900-01-01). A change of the claim made in the final hearing is
written in its record. -/
def constaDaAta (modificacaoDoPedido feitaNaAudienciaFinal : Bool) : Bool := modificacaoDoPedido && feitaNaAudienciaFinal

/-- Source: Lei 41/2013 [anexo] art. 265 n.º 6 (vigor 1900-01-01). Simultaneous change of claim and cause of action:
each must be allowed by itself and together they must not turn into a different legal relation. -/
def alteraAmbos (pedidoPermitido causaPermitida convolacao : Bool) : Bool :=
  pedidoPermitido && causaPermitida && !convolacao

/-- Other reading of art. 265 n.º 6: an autonomous permission, limited only by the change of legal relation. -/
def alteraAmbosAutonoma (convolacao : Bool) : Bool := !convolacao

/-- The autonomous reading allows more exactly when one of the two changes is not allowed by itself and the legal
relation stays the same. -/
theorem modificacao_leituras (p c v : Bool) :
    alteraAmbos p c v ≠ alteraAmbosAutonoma v ↔ (p && c) = false ∧ v = false := by
  cases p <;> cases c <;> cases v <;> decide

/-! ## Art. 272 — suspension by the judge or by agreement -/

/-- Source: Lei 41/2013 [anexo] art. 272 n.ºs 1 e 2 (vigor 1900-01-01). The court may suspend because the decision
depends on another case already filed, except if there are well-founded reasons to believe that it was brought only to
obtain the suspension or if this case is so
advanced that the harm exceeds the advantages; or for another justified reason. -/
def podeSuspender (dependeDeCausaJaProposta intentadaSoParaSuspender prejuizosSuperamVantagens
    outroMotivoJustificado : Bool) : Bool :=
  (dependeDeCausaJaProposta && !(intentadaSoParaSuspender || prejuizosSuperamVantagens)) || outroMotivoJustificado

/-- Source: Lei 41/2013 [anexo] art. 272 n.º 3 (vigor 1900-01-01). The order must fix the length of the suspension when
it is not founded on a pending prejudicial case. -/
def despachoFixaPrazo (fundadaEmCausaPrejudicial : Bool) : Bool := !fundadaEmCausaPrejudicial

/-- Source: Lei 41/2013 [anexo] art. 272 n.º 4 (vigor 1900-01-01). The parties may agree on suspensions, in one or more
periods (lengths in days, the first starting on `inicio`), that in total do not exceed three months and do not cause the
postponement of the final hearing. -/
def acordoSuspensaoValido (inicio : Date) (periodos : List Nat) (adiaAudienciaFinal : Bool) : Bool :=
  decide (inicio.toDays + periodos.sum ≤ (addMonths inicio 3).toDays) && !adiaAudienciaFinal

/-- Splitting the suspension gains nothing: only the total counts. -/
theorem acordo_so_total (t : Date) (ps qs : List Nat) (a : Bool) (h : ps.sum = qs.sum) :
    acordoSuspensaoValido t ps a = acordoSuspensaoValido t qs a := by
  simp [acordoSuspensaoValido, h]

/-- Ninety days are not always within three months: they are too long from 1 February 2027 and allowed from 1 March. -/
theorem noventa_dias_nem_sempre :
    acordoSuspensaoValido ⟨2027, 2, 1⟩ [90] false = false ∧ acordoSuspensaoValido ⟨2027, 3, 1⟩ [90] false = true := by
  decide

/-! ## Art. 276 — how and when the suspension ends -/

/-- Grounds of suspension of art. 269 n.º 1, each with the facts that end it. -/
inductive Suspensao
  /-- a) death or extinction of a party. -/
  | falecimentoDaParte (notificadaDecisaoDeHabilitacao : Bool)
  /-- b) death or impossibility of the lawyer or of the legal representative: judicial knowledge by the other party of a
  new lawyer, of another representative, or of the end of the impossibility. -/
  | mandatarioOuRepresentante (novoAdvogado outroRepresentante cessouImpossibilidade : Bool)
  /-- c) order of the court or agreement: the prejudicial case is finally decided, or the last day of the period fixed. -/
  | ordemOuAcordo (causaPrejudicialDefinitivamenteJulgada : Bool) (fimDoPrazoFixado : Option Nat)
  /-- d) other cases of the law. -/
  | outrosCasos (findouIncidente cessouCircunstancia : Bool)

/-- Source: Lei 41/2013 [anexo] art. 276 n.º 1 (vigor 1900-01-01). When the suspension has ended, for each ground. -/
def suspensaoCessou (hoje : Nat) : Suspensao → Bool
  | .falecimentoDaParte h => h
  | .mandatarioOuRepresentante a r i => a || r || i
  | .ordemOuAcordo j p => j || (match p with | none => false | some f => decide (f < hoje))
  | .outrosCasos i c => i || c

/-- Source: Lei 41/2013 [anexo] art. 276 n.º 2 (vigor 1900-01-01). The suspended case is judged unfounded if the
decision of the prejudicial case removes its ground or reason of being. -/
def improcedePorCausaPrejudicial (prejudicialDecidida desapareceFundamentoOuRazaoDeSer : Bool) : Bool :=
  prejudicialDecidida && desapareceFundamentoOuRazaoDeSer

/-- Source: Lei 41/2013 [anexo] art. 276 n.º 3 (vigor 1900-01-01). If the party is slow to appoint a new lawyer and, at
the request of another party, is notified to do it until `fim`, not doing so in that period has the effects of the
initial lack of a lawyer. -/
def efeitosDaFaltaDeAdvogado (parteDemora requeridoPorOutraParte notificada : Bool) (fim : Nat)
    (constituicao : Option Nat) (hoje : Nat) : Bool :=
  parteDemora && requeridoPorOutraParte && notificada && decide (fim < hoje) &&
    (match constituicao with | none => true | some c => decide (fim < c))

/-- Source: Lei 41/2013 [anexo] art. 276 n.º 4 (vigor 1900-01-01). Any party may ask that the Ministério Público be
notified to promote the appointment of a new representative of the incapable person if the first one died or is
prevented for more than 30 days. -/
def podeRequererNotificacaoMP (faleceuRepresentante : Bool) (diasDeImpossibilidade : Nat) : Bool :=
  faleceuRepresentante || decide (30 < diasDeImpossibilidade)

/-- Source: Lei 41/2013 [anexo] art. 276 n.º 4 (vigor 1900-01-01). If no representative is appointed when the period
given to the Ministério Público ends (`fim`), the suspension ends and the Ministério Público represents the incapable
person. -/
def cessaComRepresentacaoPeloMP (mpNotificado : Bool) (fim : Nat) (nomeacao : Option Nat) (hoje : Nat) : Bool :=
  mpNotificado && decide (fim < hoje) && (match nomeacao with | none => true | some n => decide (fim < n))

/-! ## Art. 279 — scope and effects of the absolution from the instance -/

/-- Source: Lei 41/2013 [anexo] art. 279 n.º 1 (vigor 1900-01-01). An absolution from the instance, whatever its ground,
does not prevent another action on the same object. The result is true when that absolution prevents it. -/
def absolvicaoObstaANovaAcao (_fundamento : Nat) : Bool := false

/-- The event (`none` if it did not happen) took place in 30 days from the final absolution. -/
def em30Dias (C : Cal) (u : Bool) (transito : Nat) : Option Nat → Bool
  | none => false
  | some d => emPrazo C u transito 30 d

/-- Source: Lei 41/2013 [anexo] art. 279 n.º 2 (vigor 1900-01-01). The civil effects of the first filing and summons are
kept, where possible, if the new action is filed or the defendant is summoned for it in 30 days from the final
absolution; the rules of civil law on prescription and caducity (CC 327, 332) are reserved. -/
def mantemEfeitosCivis (C : Cal) (u : Bool) (transito : Nat) (possivel : Bool)
    (proposta citado : Option Nat) : Bool :=
  possivel && (em30Dias C u transito proposta || em30Dias C u transito citado)

/-- Distributive reading of art. 279 n.º 2: the filing in time keeps the effects of the first filing (first component) and
the summons in time those of the first summons (second component). -/
def mantemEfeitosRespetivos (C : Cal) (u : Bool) (transito : Nat) (possivel : Bool)
    (proposta citado : Option Nat) : Bool × Bool :=
  (possivel && em30Dias C u transito proposta, possivel && em30Dias C u transito citado)

/-- In the literal reading the summons adds nothing: a defendant can only be summoned for an action already filed, so if
the summons is in time the filing was too. -/
theorem citacao_absorvida (C : Cal) (u : Bool) (t p c : Nat) (pos : Bool) (h : p ≤ c) :
    mantemEfeitosCivis C u t pos (some p) (some c) = (pos && emPrazo C u t 30 p) := by
  cases pos
  · rfl
  · simp only [mantemEfeitosCivis, em30Dias, emPrazo, Bool.true_and]
    by_cases h1 : p ≤ cpcEnd C u t 30
    · simp [h1]
    · have : ¬ c ≤ cpcEnd C u t 30 := by omega
      simp [h1, this]

/-- The two readings differ on the effects of the summons exactly when the action is filed in time and the defendant is
summoned too late. -/
theorem efeitos_leituras (C : Cal) (u : Bool) (t p c : Nat) (h : p ≤ c) :
    mantemEfeitosCivis C u t true (some p) (some c) ≠ (mantemEfeitosRespetivos C u t true (some p) (some c)).2 ↔
      p ≤ cpcEnd C u t 30 ∧ cpcEnd C u t 30 < c := by
  rw [citacao_absorvida C u t p c true h]
  simp only [mantemEfeitosRespetivos, em30Dias, emPrazo, Bool.true_and]
  by_cases h1 : p ≤ cpcEnd C u t 30 <;> by_cases h2 : c ≤ cpcEnd C u t 30 <;> simp [h1, h2] <;> omega

/-- Source: Lei 41/2013 [anexo] art. 279 n.º 3 (vigor 1900-01-01). The evidence of the first case may be used, and its
decisions have value, in a new action between the same parties if the absolution was founded on alínea e) of art. 278
n.º 1. -/
def aproveitaProvasEDecisoes (fundamentoAlineaE mesmasPartes : Bool) : Bool := fundamentoAlineaE && mesmasPartes

/-! ## Art. 298 — value of the action, special criteria (cents) -/

/-- Source: Lei 41/2013 [anexo] art. 298 n.º 1 (vigor 1900-01-01). Eviction: two and a half years of rent plus the rent
owed or the compensation asked, whichever is higher. -/
def valorDespejo (rendaMensal rendasEmDivida indemnizacaoRequerida : Cents) : Cents :=
  30 * rendaMensal + max rendasEmDivida indemnizacaoRequerida

/-- Source: Lei 41/2013 [anexo] art. 298 n.º 2 (vigor 1900-01-01). Financial leasing: the instalments owed until the end
of the contract plus the default interest already due. -/
def valorLocacaoFinanceira (prestacoesAteAoFim : List Cents) (jurosMoratoriosVencidos : Cents) : Cents :=
  prestacoesAteAoFim.sum + jurosMoratoriosVencidos

/-- Source: Lei 41/2013 [anexo] art. 298 n.º 3 (vigor 1900-01-01). Definitive maintenance and contribution to household
expenses: five times the yearly amount that corresponds to the claim. -/
def valorAlimentos (anuidadePedida : Cents) : Cents := 5 * anuidadePedida

/-- Source: Lei 41/2013 [anexo] art. 298 n.º 4 (vigor 1900-01-01). Rendering of accounts: the gross revenue, or the
expense presented if it is higher. -/
def valorContas (receitaBruta despesaApresentada : Cents) : Cents :=
  if despesaApresentada > receitaBruta then despesaApresentada else receitaBruta

/-- Adding a claim for compensation to the rent owed changes the value only by what exceeds that rent. -/
theorem despejo_indemnizacao (r d i : Cents) (hi : 0 ≤ i) (hd : 0 ≤ d) :
    valorDespejo r d i - valorDespejo r d 0 = max (i - d) 0 := by
  have key : ∀ r d i : Int, 0 ≤ i → 0 ≤ d → 30 * r + max d i - (30 * r + max d 0) = max (i - d) 0 := by
    intros; omega
  exact key r d i hi hd

/-! ## Art. 324 — protection of the author in a third-party incident -/

/-- Source: Lei 41/2013 [anexo] art. 324 (vigor 1900-01-01). Once 60 days passed since the incident was first brought
without all its summonses shown to be done, the author may ask that the main action go on. -/
def podeRequererProsseguimento (C : Cal) (u : Bool) (deducaoInicial : Nat) (todasCitacoesRealizadas : Bool)
    (hoje : Nat) : Bool :=
  decorridos C u deducaoInicial 60 hoje && !todasCitacoesRealizadas

/-- Source: Lei 41/2013 [anexo] art. 324 (vigor 1900-01-01). The main action goes on, if asked for, after the end of the
periods of defence of the defendants already summoned (`prazosContestacao`, their last days). -/
def causaProssegue (C : Cal) (u : Bool) (deducaoInicial : Nat) (todasCitacoesRealizadas : Bool)
    (requerimento : Option Nat) (prazosContestacao : List Nat) (hoje : Nat) : Bool :=
  match requerimento with
  | none => false
  | some r => podeRequererProsseguimento C u deducaoInicial todasCitacoesRealizadas r && decide (r ≤ hoje) &&
      prazosContestacao.all (fun f => decide (f < hoje))

/-! ## Art. 344 — third-party objections (embargos de terceiro) -/

/-- Source: Lei 41/2013 [anexo] art. 344 n.º 2 (vigor 1900-01-01). Third-party objections are brought by a petition, with
the evidence, in the 30 days after the day of the measure or of the knowledge of the offence, but never after the goods
were judicially sold or awarded (`venda`). -/
def embargosAdmissiveis (C : Cal) (u : Bool) (diligencia conhecimento : Nat) (venda : Option Nat)
    (provasOferecidas : Bool) (acto : Nat) : Bool :=
  (emPrazo C u diligencia 30 acto || emPrazo C u conhecimento 30 acto) && ateEvento venda acto && provasOferecidas

/-- Source: Lei 41/2013 [anexo] art. 344 n.º 1 (vigor 1900-01-01). The objections are processed as an annex (por apenso) to
the case in which the offending act was ordered, and to no other (cases are numbered). -/
def embargosPorApenso (causa causaEmQueOAtoFoiOrdenado : Nat) : Bool := causa == causaEmQueOAtoFoiOrdenado

/-- The later of the two starting days decides. -/
theorem embargos_inicio_mais_tardio (C : Cal) (u : Bool) (d k a : Nat) (v : Option Nat) (p : Bool) :
    embargosAdmissiveis C u d k v p a = (emPrazo C u (max d k) 30 a && ateEvento v a && p) := by
  unfold embargosAdmissiveis
  have : (emPrazo C u d 30 a || emPrazo C u k 30 a) = emPrazo C u (max d k) 30 a := by
    unfold emPrazo
    rcases Nat.le_total d k with h | h
    · have h' := cpcEnd_mono_inicio C u h 30
      rw [Nat.max_eq_right h]
      by_cases h2 : a ≤ cpcEnd C u k 30
      · simp [h2]
      · have : ¬ a ≤ cpcEnd C u d 30 := by omega
        simp [h2, this]
    · have h' := cpcEnd_mono_inicio C u h 30
      rw [Nat.max_eq_left h]
      by_cases h2 : a ≤ cpcEnd C u d 30
      · simp [h2]
      · have : ¬ a ≤ cpcEnd C u k 30 := by omega
        simp [h2, this]
  rw [this]

/-- A third party who learns of the offence only after the day of the sale never has this remedy: no day on or after his
knowledge is admissible. -/
theorem embargos_conhecimento_apos_venda (C : Cal) (u : Bool) (d k v a : Nat) (p : Bool) (h : v < k) (ha : k ≤ a) :
    embargosAdmissiveis C u d k (some v) p a = false := by
  have : ¬ a ≤ v := by omega
  simp [embargosAdmissiveis, ateEvento, this]

/-! ## Art. 357 — habilitação in the higher courts -/

inductive Instancia | primeira | superior
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 357 n.ºs 1 e 2 (vigor 1900-01-01). The reporting judge (relator) decides the
incident brought in a higher court, but if there is witness evidence he may send it down to be judged in 1st instance. -/
def julgaHabilitacao (provaTestemunhal relatorDeterminaBaixa : Bool) : Instancia :=
  if provaTestemunhal && relatorDeterminaBaixa then .primeira else .superior

/-- Source: Lei 41/2013 [anexo] art. 357 n.º 3 (vigor 1900-01-01). A new habilitação, for a death or extinction while the
first is pending in 1st instance, is brought there. -/
def foroNovaHabilitacao (pendenteNa1aInstancia : Bool) : Instancia := if pendenteNa1aInstancia then .primeira else .superior

/-- Source: Lei 41/2013 [anexo] art. 357 n.º 4 (vigor 1900-01-01). The incident goes back to the higher court, for the
effects of art. 281 (abandonment), if it is stopped in 1st instance for more than six months by inertia of the
applicant. -/
def devolvidoAoTribunalSuperior (paradoDesde hoje : Date) (inerciaDoHabilitante : Bool) : Bool :=
  decide (addMonths paradoDesde 6 < hoje) && inerciaDoHabilitante

/-- Who judges an appeal in the incident. -/
inductive JulgaRecurso | juizesDaCausaPrincipal | regrasGerais
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 357 n.º 5 (vigor 1900-01-01). Appeals to the court where the incident was raised are
judged by the judges of the main case. -/
def julgaRecursoHabilitacao (paraOTribunalOndeFoiSuscitado : Bool) : JulgaRecurso :=
  if paraOTribunalOndeFoiSuscitado then .juizesDaCausaPrincipal else .regrasGerais

/-! ## Art. 361 — liquidation by arbitrators -/

/-- Source: Lei 41/2013 [anexo] art. 361 n.º 1 (vigor 1900-01-01). The liquidation of art. 358 n.º 2 (after a generic
condemnation) is made by arbitrators when the law specially orders it or the parties agree on it. -/
def liquidacaoPorArbitros (aposCondenacaoGenerica leiDetermina partesConvencionam : Bool) : Bool :=
  aposCondenacaoGenerica && (leiDetermina || partesConvencionam)

/-- The amount, if any, with more than half of the votes. -/
def maioria (votos : List Cents) : Option Cents := votos.find? (fun v => decide (votos.length < 2 * votos.count v))

/-- Source: Lei 41/2013 [anexo] art. 361 n.ºs 3 e 4 (vigor 1900-01-01). The third arbitrator votes only if the other two
disagree, and is free to choose any amount; without a majority his award prevails. -/
def laudoFinal (a b terceiro : Cents) : Cents :=
  if a = b then a else (maioria [a, b, terceiro]).getD terceiro

/-- When the first two disagree the result is always the award of the third, with or without a majority: a majority can
only form on his side. -/
theorem voto_terceiro_decide (a b t : Cents) (h : a ≠ b) : laudoFinal a b t = t := by
  have h' : b ≠ a := fun e => h e.symm
  by_cases h1 : a = t
  · subst h1
    simp [laudoFinal, maioria, h, h', List.find?]
  · by_cases h2 : b = t
    · subst h2
      simp [laudoFinal, maioria, h, h', List.find?]
    · have h3 : t ≠ a := fun e => h1 e.symm
      have h4 : t ≠ b := fun e => h2 e.symm
      simp [laudoFinal, maioria, h, h', h1, h2, h3, h4, List.find?]

/-! ## Art. 394 — arrest of ships and their cargo -/

/-- Result of a request for the arrest of a ship or its cargo. -/
inductive ResultadoArresto
  | recusado
  | apreensao
  /-- No seizure; the flag says if the departure of the ship is still held back. -/
  | semApreensao (saidaSustada : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 394 n.ºs 1 e 2 (vigor 1900-01-01). The applicant must show the general requirements
and that the nature of the credit allows the seizure in execution (penhora). There is no seizure if the debtor at once
offers a guarantee (`oferta`, its day) that the creditor accepts or that the judge, in two days, finds suitable
(`julgadaIdonea`, the day of that decision); the ship may not leave until the guarantee is given. The process is urgent
(art. 363 n.º 1), so the two days run in judicial holidays. -/
def arrestoDeNavio (C : Cal) (requisitosGerais penhoraAdmissivel : Bool) (oferta : Option Nat) (credorAceita : Bool)
    (julgadaIdonea : Option Nat) (caucaoPrestada : Bool) : ResultadoArresto :=
  if !(requisitosGerais && penhoraAdmissivel) then .recusado
  else match oferta with
    | none => .apreensao
    | some o =>
      if credorAceita || (match julgadaIdonea with | none => false | some j => emPrazo C true o 2 j)
      then .semApreensao (!caucaoPrestada)
      else .apreensao

/-! ## Art. 423 — when documents are presented -/

/-- The day `acto` is at least 20 days before the final hearing. `saltaFerias` chooses the reading in which judicial
holidays do not count (138 n.º 1) instead of plain calendar days. -/
def vinteDiasAntes (C : Cal) (saltaFerias : Bool) (acto audiencia : Nat) : Bool :=
  decide (addC (conta C (!saltaFerias)) acto 20 ≤ audiencia)

inductive Admissao
  | admitido
  | admitidoComMulta
  | rejeitado
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 423 n.ºs 1 a 3 (vigor 1900-01-01). Documents go with the pleading that alleges the
facts; later, until 20 days before the hearing actually held, with a fine unless the party proves that it could not offer
them with the pleading; after that only if they could not be presented before that limit or became necessary because of a
later event. -/
def apresentacaoDocumento (C : Cal) (saltaFerias : Bool) (comOArticulado provaQueNaoPodiaOferecer : Bool)
    (naoPossivelAteAoLimite necessarioPorOcorrenciaPosterior : Bool) (acto audiencia : Nat) : Admissao :=
  if comOArticulado then .admitido
  else if vinteDiasAntes C saltaFerias acto audiencia then
    if provaQueNaoPodiaOferecer then .admitido else .admitidoComMulta
  else if naoPossivelAteAoLimite || necessarioPorOcorrenciaPosterior then .admitido
  else .rejeitado

/-- On plain calendar days the limit is `acto + 20 ≤ audiencia`; skipping judicial holidays is never more generous. -/
theorem vinte_dias_leituras (C : Cal) (a h : Nat) :
    (vinteDiasAntes C false a h = true ↔ a + 20 ≤ h) ∧
    (vinteDiasAntes C true a h = true → vinteDiasAntes C false a h = true) := by
  have e : conta C true = fun _ => true := by funext d; rfl
  constructor
  · simp [vinteDiasAntes, e, addC_all]
  · simp only [vinteDiasAntes, Bool.not_true, Bool.not_false, e, addC_all, decide_eq_true_eq]
    intro h1
    have := addC_ge (conta C false) a 20
    omega

set_option maxRecDepth 20000 in
/-- For a hearing on 1 September 2026 the last day is 12 August on calendar days, 26 June if judicial holidays are
skipped. -/
theorem vinte_dias_setembro :
    let h := Date.toDays ⟨2026, 9, 1⟩
    vinteDiasAntes pt false (Date.toDays ⟨2026, 8, 12⟩) h = true ∧
    vinteDiasAntes pt false (Date.toDays ⟨2026, 8, 13⟩) h = false ∧
    vinteDiasAntes pt true (Date.toDays ⟨2026, 6, 26⟩) h = true ∧
    vinteDiasAntes pt true (Date.toDays ⟨2026, 6, 27⟩) h = false := by
  decide

/-! ## Arts. 444 to 446 — challenge of documents -/

/-- How the document came into the case, with the days that matter for the period. -/
inductive Juncao
  /-- With a pleading that is not the last: the last day for the next pleading. -/
  | articuladoNaoUltimo (fimArticuladoSeguinte : Nat)
  /-- With the appellant's allegation: the last day for the respondent's allegation. -/
  | alegacaoDoRecorrente (fimAlegacaoDoRecorrido : Nat)
  /-- Other cases: was the party present at the presentation, its day, the day of the notification. -/
  | outra (parteEstevePresente : Bool) (apresentacao notificacao : Nat)

/-- Source: Lei 41/2013 [anexo] art. 444 n.ºs 1 e 2 (vigor 1900-01-01). Last day to challenge the handwriting, signature
or mechanical reproduction, to deny the instructions (CC 381 n.º 1), or to declare not to know if the writing or
signature is true: 10 days from the presentation if the party is present, otherwise from the notification; in the next
pleading, or in the period of the respondent's allegation, if the document came with a pleading that is not the last or
with the appellant's allegation. -/
def fimImpugnacao (C : Cal) (u : Bool) : Juncao → Nat
  | .articuladoNaoUltimo f => f
  | .alegacaoDoRecorrente f => f
  | .outra presente a n => cpcEnd C u (if presente then a else n) 10

/-- Source: Lei 41/2013 [anexo] art. 444 n.º 3 (vigor 1900-01-01). The request to compare the certificate or copy with
the original, or with the certificate it was taken from, is made in the same period. -/
def pedidoDeConfrontoEmPrazo (C : Cal) (u : Bool) (j : Juncao) (acto : Nat) : Bool := decide (acto ≤ fimImpugnacao C u j)

/-- Source: Lei 41/2013 [anexo] art. 445 n.º 1 (vigor 1900-01-01). The challenger may ask for evidence with the act of
challenge, so if that act is in time. -/
def impugnanteRequerProva (C : Cal) (u : Bool) (j : Juncao) (impugnacao requerimento : Nat) : Bool :=
  decide (impugnacao ≤ fimImpugnacao C u j) && decide (requerimento = impugnacao)

/-- Source: Lei 41/2013 [anexo] art. 445 n.º 2 (vigor 1900-01-01). The party that produced the document may ask for
evidence of its genuineness in 10 days from the notification of the challenge but, in 1st instance, not after the end of
the oral allegations (`none` if they did not end yet). -/
def apresentanteRequerProva (C : Cal) (u : Bool) (notificacao : Nat) (i : Instancia)
    (fimAlegacoesOrais : Option Nat) (acto : Nat) : Bool :=
  emPrazo C u notificacao 10 acto && (i == .superior || ateEvento fimAlegacoesOrais acto)

/-- Effects on the hearing of evidence offered after its day was fixed. -/
structure EfeitoProvaTardia where
  suspendeDiligenciasOuAdia : Bool
  partesApresentamTestemunhas : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 445 n.º 3 (vigor 1900-01-01). Evidence offered after the day of the final hearing is
fixed neither suspends its preparation nor postpones it; if there is no time to notify the witnesses, the parties must
present them. -/
def provaAposDesignacao (haTempoParaNotificar : Bool) : EfeitoProvaTardia := ⟨false, !haTempoParaNotificar⟩

/-- Source: Lei 41/2013 [anexo] art. 446 n.ºs 1 a 3 (vigor 1900-01-01). Last day to allege lack of authenticity, falsity,
signature by one who could not read without a notary, or abuse of a paper signed in blank: the period of art. 444; if the
party learns of the fact only after it, 10 days from the knowledge. A party that recognized the document as free of
defects may allege only later defects, in those 10 days (`none`: no allegation possible; the court may still act of its
own motion under civil law). -/
def fimArguicao (C : Cal) (u : Bool) (j : Juncao) (conhecimento : Nat) (reconheceuIsento vicioSuperveniente : Bool) :
    Option Nat :=
  if reconheceuIsento then
    if vicioSuperveniente then some (cpcEnd C u conhecimento 10) else none
  else if fimImpugnacao C u j < conhecimento then some (cpcEnd C u conhecimento 10)
  else some (fimImpugnacao C u j)

/-- Art. 446 n.º 2 has a step: whoever learns of the falsity on the last day of the period must allege it that same day;
whoever learns of it one day later has at least ten more days. -/
theorem arguicao_degrau (C : Cal) (u : Bool) (j : Juncao) (s : Bool) :
    fimArguicao C u j (fimImpugnacao C u j) false s = some (fimImpugnacao C u j) ∧
    ∃ f, fimArguicao C u j (fimImpugnacao C u j + 1) false s = some f ∧ fimImpugnacao C u j + 11 ≤ f := by
  refine ⟨by simp [fimArguicao], cpcEnd C u (fimImpugnacao C u j + 1) 10, by simp [fimArguicao], ?_⟩
  have := cpc_ge C u (fimImpugnacao C u j + 1) 10
  omega

/-! ## Arts. 450 and 451 — falsity as an incident, falsity of judicial acts -/

/-- Kind of process in which the falsity of the document is alleged. -/
inductive ProcessoArguicao
  | executivo
  | especial (inviabilizaJulgamentoConjunto : Bool)
  | pendenteDeRecurso
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 450 n.º 1 (vigor 1900-01-01). The allegation follows the general rules of the
incidents in an execution, in a special process that does not allow a joint judgment, and in a process pending on
appeal (otherwise it is judged with the case, art. 449). -/
def processaComoIncidente : ProcessoArguicao → Bool
  | .executivo => true
  | .especial i => i
  | .pendenteDeRecurso => true
  | .outro => false

/-- Source: Lei 41/2013 [anexo] art. 450 n.º 2 (vigor 1900-01-01). In an execution no creditor, the executing one
included, is paid while the incident is pending unless he gives a guarantee. -/
def credorPodeSerPago (p : ProcessoArguicao) (incidentePendente prestouCaucao : Bool) : Bool :=
  !(p == .executivo && incidentePendente) || prestouCaucao

/-- Course of the allegation in a process pending on appeal. -/
structure ArguicaoEmRecurso where
  recursoSuspenso : Bool
  baixaA1aInstancia : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 450 n.º 3 (vigor 1900-01-01). The appeal is suspended; once the allegation is
admitted the process goes down to the 1st instance, unless the question is simple enough to be decided where the process
is (under art. 357 n.ºs 1 and 2). -/
def arguicaoEmRecurso (admitida resoluvelNoTribunalPelaSimplicidade : Bool) : ArguicaoEmRecurso :=
  ⟨true, admitida && !resoluvelNoTribunalPelaSimplicidade⟩

/-- Source: Lei 41/2013 [anexo] art. 450 n.º 3 (vigor 1900-01-01). Appeals in the incident to the court that ordered it to
proceed are judged together with the appeal in which the allegation was made. -/
def recursoDoIncidenteJulgadoComOPrincipal (arguidaEmRecurso paraOTribunalQueOMandouSeguir : Bool) : Bool :=
  arguidaEmRecurso && paraOTribunalQueOMandouSeguir

/-- Source: Lei 41/2013 [anexo] art. 450 n.º 4 (vigor 1900-01-01). The incident loses effect if its process is stopped
for more than 30 days by negligence of the one who alleged the falsity. -/
def incidenteSemEfeito (diasParado : Nat) (negligenciaDoArguente : Bool) : Bool :=
  decide (30 < diasParado) && negligenciaDoArguente

/-- Judicial act whose falsity is alleged, with the day that starts the period. -/
inductive AtoJudicial
  | citacao (intervencaoDoReu : Nat)
  | outro (conhecimentoQueDevaEntenderSe : Nat)

/-- Source: Lei 41/2013 [anexo] art. 451 n.ºs 1 e 2 (vigor 1900-01-01). Last day to allege the falsity: 10 days from the
intervention of the defendant in the process (summons) or from the day on which the party must be taken to have known of
the act (other acts). -/
def fimArguicaoAto (C : Cal) (u : Bool) : AtoJudicial → Nat
  | .citacao i => cpcEnd C u i 10
  | .outro c => cpcEnd C u c 10

/-- Source: Lei 41/2013 [anexo] art. 451 n.ºs 3 e 4 (vigor 1900-01-01). The falsity of the summons, if it may harm the
defence, suspends the case from the admission of the allegation until its final decision (for other acts see arts. 446 to
450). -/
def causaSuspensaPorFalsidade (a : AtoJudicial) (podePrejudicarDefesa arguicaoAdmitida decisaoDefinitiva : Bool) : Bool :=
  match a with
  | .citacao _ => podePrejudicarDefesa && arguicaoAdmitida && !decisaoDefinitiva
  | .outro _ => false

/-- Source: Lei 41/2013 [anexo] art. 451 n.º 4 (vigor 1900-01-01). The incident on a summons that may harm the defence
does not go on if the author, notified of the allegation, asks that the summons be repeated. -/
def incidenteTemSeguimento (a : AtoJudicial) (podePrejudicarDefesa autorRequerRepeticao : Bool) : Bool :=
  match a with
  | .citacao _ => !(podePrejudicarDefesa && autorRequerRepeticao)
  | .outro _ => true

/-! ## Arts. 471, 483, 487 — experts -/

inductive Obstaculo | impedimento | suspeicao | dispensaLegal | escusa
  deriving DecidableEq, Repr

inductive Invocante | parte | peritoDesignado | tribunal
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 471 n.ºs 1 e 2 (vigor 1900-01-01). Impediment, suspicion and legal exemption of an
expert: by the parties or the expert in 10 days from the knowledge of the appointment or, if the cause became known
later, from that knowledge; by the court until the examination is done (`diligencia`, `none` if not yet). An excuse: only
by the expert, in five days from the knowledge of the appointment. -/
def obstaculoInvocavel (C : Cal) (u : Bool) (o : Obstaculo) (i : Invocante) (conhecimentoNomeacao conhecimentoCausa : Nat)
    (diligencia : Option Nat) (acto : Nat) : Bool :=
  match o, i with
  | .escusa, .peritoDesignado => emPrazo C u conhecimentoNomeacao 5 acto
  | .escusa, _ => false
  | _, .tribunal => ateEvento diligencia acto
  | _, _ => emPrazo C u (if conhecimentoNomeacao < conhecimentoCausa then conhecimentoCausa else conhecimentoNomeacao) 10 acto

/-- Source: Lei 41/2013 [anexo] art. 471 n.º 3 (vigor 1900-01-01). Decisions on impediments, suspicions or excuses have
no appeal (the text does not name the legal exemption). -/
def recursoExcluido : Obstaculo → Bool
  | .impedimento | .suspeicao | .escusa => true
  | .dispensaLegal => false

/-- Unlike art. 446 n.º 2, art. 471 n.º 1 has no step: a party always has the ten days from the knowledge of the cause,
whenever it learns of it after the appointment. -/
theorem obstaculo_dez_dias_do_conhecimento (C : Cal) (u : Bool) (n c a : Nat) (d : Option Nat) (h : n ≤ c)
    (ha : a ≤ c + 10) : obstaculoInvocavel C u .suspeicao .parte n c d a = true := by
  have := cpc_ge C u c 10
  simp only [obstaculoInvocavel, emPrazo, decide_eq_true_eq]
  split
  · omega
  · have : n = c := by omega
    subst this; omega

/-- Source: Lei 41/2013 [anexo] art. 483 n.ºs 1 e 3 (vigor 1900-01-01). If the report is not presented at once, the judge
fixes a period of at most 30 days, which may be extended once for a justified reason. Each extension is its length in days
and whether the reason is justified. -/
def prazoPericiaValido (dias : Nat) (prorrogacoes : List (Nat × Bool)) : Bool :=
  decide (dias ≤ 30) && decide (prorrogacoes.length ≤ 1) && prorrogacoes.all (·.2)

/-- Reading of art. 483 in which the limit of 30 days also binds the extension. -/
def prazoPericiaValidoComLimite (dias : Nat) (prorrogacoes : List (Nat × Bool)) : Bool :=
  prazoPericiaValido dias prorrogacoes && prorrogacoes.all (fun p => decide (p.1 ≤ 30))

/-- Source: Lei 41/2013 [anexo] art. 483 n.º 2 (vigor 1900-01-01). The experts tell the parties the day and hour at which
they go on with the inspection whenever the parties may attend. -/
def peritosIndicamDiaEHora (prosseguemAtosDeInspecao licitoAsPartesAssistir : Bool) : Bool :=
  prosseguemAtosDeInspecao && licitoAsPartesAssistir

/-- Read by its words, art. 483 gives the examination no maximum length (the single extension is not limited); if the 30
days also bind the extension, the maximum is 60 days. -/
theorem prorrogacao_leituras :
    (∀ N, ∃ d ps, prazoPericiaValido d ps = true ∧ N ≤ d + (ps.map (·.1)).sum) ∧
    (∀ d ps, prazoPericiaValidoComLimite d ps = true → d + (ps.map (·.1)).sum ≤ 60) := by
  constructor
  · intro N
    exact ⟨30, [(N, true)], by simp [prazoPericiaValido], by simp⟩
  · intro d ps h
    match ps with
    | [] => simp [prazoPericiaValidoComLimite, prazoPericiaValido] at h ⊢; omega
    | [p] => simp [prazoPericiaValidoComLimite, prazoPericiaValido] at h ⊢; omega
    | _ :: _ :: _ => simp [prazoPericiaValidoComLimite, prazoPericiaValido] at h

/-- Source: Lei 41/2013 [anexo] art. 487 n.ºs 1 e 2 (vigor 1900-01-01). A second examination takes place at the request of
a party in 10 days from the knowledge of the result of the first, with reasoned grounds of disagreement, or at any time by
order of the court if it finds it necessary to establish the truth. -/
def segundaPericia (C : Cal) (u : Bool) (conhecimentoResultado : Nat) (requerimento : Option Nat)
    (razoesFundadas tribunalJulgaNecessaria : Bool) : Bool :=
  (match requerimento with
    | none => false
    | some r => emPrazo C u conhecimentoResultado 10 r && razoesFundadas) || tribunalJulgaNecessaria

/-! ## Arts. 505, 508, 510, 526 — witnesses -/

/-- How a foreign diplomatic agent of art. 503 n.º 1 b) is heard. -/
inductive ModoInquiricao
  | direitoInternacional
  | porEscrito
  /-- Day, hour and place agreed with the person, without notification. -/
  | dataAcordada
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 505 n.º 1 (vigor 1900-01-01). International law applies; without it, the written
regime of the following numbers if the person prefers it, otherwise a day, hour and place agreed with the person. -/
def inquiricaoDiplomata (haNormasInternacionais prefereEscrito : Bool) : ModoInquiricao :=
  if haNormasInternacionais then .direitoInternacional else if prefereEscrito then .porEscrito else .dataAcordada

/-- State of the written testimony. -/
structure DepoimentoEscrito where
  /-- Day on which the court made the offer and the facts known to the witness (n.º 2). -/
  conhecimento : Nat
  /-- Day on which the declaration under word of honour was sent, if any. -/
  declaracao : Option Nat
  /-- Start of the period for the clarifications, if they were asked for. -/
  esclarecimentosPedidos : Option Nat
  /-- Day on which the clarifications were given, if any. -/
  esclarecimentosPrestados : Option Nat
  /-- The judge decided, without appeal, on the reasoned request of the party that offered the witness (n.º 4), that the
  presence is needed. -/
  juizDecidePresenca : Bool

/-- Source: Lei 41/2013 [anexo] art. 505 n.ºs 2 a 5 (vigor 1900-01-01). A person of art. 503 n.º 2 is notified to testify
if the declaration is not sent in 10 days from the knowledge, if the clarifications asked are not given in 10 days, or if
the judge decides that the presence is needed. `hoje` is the day of the check, so a period still running is no failure. -/
def notificadaParaDepor (C : Cal) (u : Bool) (e : DepoimentoEscrito) (hoje : Nat) : Bool :=
  let falhou (inicio : Nat) (feito : Option Nat) : Bool :=
    match feito with
    | some d => !emPrazo C u inicio 10 d
    | none => !emPrazo C u inicio 10 hoje
  falhou e.conhecimento e.declaracao ||
    (match e.esclarecimentosPedidos with
      | none => false
      | some p => falhou p e.esclarecimentosPrestados) ||
    e.juizDecidePresenca

/-- Who may ask for written clarifications: the court or a party (numbered). -/
inductive Pedinte | tribunal | parte (n : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 505 n.º 3 (vigor 1900-01-01). The court and any of the parties may ask for written
clarifications "uma única vez", read as once each; `anteriores` are those who already asked. -/
def podePedirEsclarecimentos (anteriores : List Pedinte) (p : Pedinte) : Bool := !anteriores.contains p

/-- Reading of art. 505 n.º 3 in which there is a single round of clarifications in all. -/
def podePedirEsclarecimentosRondaUnica (anteriores : List Pedinte) (_ : Pedinte) : Bool := anteriores.isEmpty

/-- The readings differ exactly when someone else, but not the one who asks now, has already asked. -/
theorem esclarecimentos_leituras (l : List Pedinte) (p : Pedinte) :
    podePedirEsclarecimentos l p ≠ podePedirEsclarecimentosRondaUnica l p ↔ l ≠ [] ∧ p ∉ l := by
  cases l with
  | nil => simp [podePedirEsclarecimentos, podePedirEsclarecimentosRondaUnica]
  | cons a t =>
    simp only [podePedirEsclarecimentos, podePedirEsclarecimentosRondaUnica, List.isEmpty_cons, ne_eq,
      Bool.not_eq_false, Bool.not_eq_true', List.contains_eq_mem, decide_eq_false_iff_not]
    simp

/-- Why a witness did not appear (art. 508 n.º 3). -/
inductive CausaFalta
  /-- Definitive impossibility; the flag says if it arose after the witness was offered. -/
  | impossibilidadeDefinitiva (posteriorAIndicacao : Bool)
  | impossibilidadeTemporaria
  | mudouDeResidenciaDepoisDeOferecida
  /-- Not notified although it should have been. -/
  | naoNotificadaDevendo
  | outroImpedimentoLegitimo
  /-- Without justified reason; the flag says if the witness was found to be brought to testify under n.º 4. -/
  | semMotivoJustificado (encontrada : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 508 n.º 3 a), b) e c) (vigor 2013-09-01). When the party, not giving up the missing
witness, may replace it. -/
def podeSubstituir : CausaFalta → Bool
  | .impossibilidadeDefinitiva p => p
  | .impossibilidadeTemporaria | .mudouDeResidenciaDepoisDeOferecida => true
  | .naoNotificadaDevendo | .outroImpedimentoLegitimo => true
  | .semMotivoJustificado encontrada => !encontrada

/-- Source: Lei 41/2013 [anexo] art. 508 n.º 3 b) (vigor 2013-09-01). As an alternative to the replacement, in the cases of
alínea b) the party may ask to postpone the hearing of the witness for the indispensable time, never over 30 days. -/
def adiamentoAdmissivel (c : CausaFalta) (diasIndispensaveis dias : Nat) : Bool :=
  match c with
  | .impossibilidadeTemporaria | .mudouDeResidenciaDepoisDeOferecida | .naoNotificadaDevendo
  | .outroImpedimentoLegitimo => decide (dias ≤ diasIndispensaveis) && decide (dias ≤ 30)
  | _ => false

/-- Source: Lei 41/2013 [anexo] art. 508 n.º 1 (vigor 2013-09-01). After the period of art. 598 n.º 2 (change of the list
until 20 days before the hearing) a witness is replaced only in the cases of n.º 3 and if the party asks for it as soon as
it knows of the fact. Before that the list may be changed freely. -/
def substituicaoAdmissivel (findoPrazo598 : Bool) (c : CausaFalta) (requeridaLogoQueConhecida : Bool) : Bool :=
  !findoPrazo598 || (podeSubstituir c && requeridaLogoQueConhecida)

/-- Source: Lei 41/2013 [anexo] art. 508 n.º 2 (vigor 2013-09-01). The absence of a witness does not postpone the other acts
of evidence: the witnesses present are heard, even if the order of art. 512 n.º 1 changes. The result is the list of
witnesses heard (`presente` says who is there). -/
def testemunhasOuvidas {α : Type} (rol : List α) (presente : α → Bool) : List α := rol.filter presente

/-- Measures against the missing witness. -/
structure MedidasFaltosa where
  compareceSobCustodia : Bool
  multa : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 508 n.ºs 4 e 5 (vigor 2013-09-01). A witness missing without justification is brought
under custody and fined; no fine if the trial is postponed for another reason and the party undertakes to present the
witness on the day fixed for the hearing. -/
def medidasFaltosa (c : CausaFalta) (adiadoPorRazaoDiversa parteComprometeSeAApresentar : Bool) : MedidasFaltosa :=
  match c with
  | .semMotivoJustificado _ => ⟨true, !(adiadoPorRazaoDiversa && parteComprometeSeAApresentar)⟩
  | _ => ⟨false, false⟩

/-- Outside art. 508 n.º 3: the only absences with neither replacement nor postponement are a definitive impossibility that
already existed when the witness was offered and an unjustified absence of a witness who is found (n.º 4). -/
theorem falta_sem_remedio (c : CausaFalta) :
    (podeSubstituir c = false ∧ ∀ k n, adiamentoAdmissivel c k n = false) ↔
      c = .impossibilidadeDefinitiva false ∨ c = .semMotivoJustificado true := by
  constructor
  · rintro ⟨h1, _⟩
    cases c with
    | impossibilidadeDefinitiva p => cases p <;> simp_all [podeSubstituir]
    | semMotivoJustificado p => cases p <;> simp_all [podeSubstituir]
    | _ => simp [podeSubstituir] at h1
  · rintro (rfl | rfl) <;> exact ⟨rfl, fun _ _ => rfl⟩

/-- Source: Lei 41/2013 [anexo] art. 526 n.º 1 (vigor 1900-01-01). In the course of the action the judge must order the
notification of a person not offered as a witness if there is reason to presume that he knows facts important for the
decision. -/
def juizDeveOrdenarInquiricao (noDecursoDaAcao oferecidaComoTestemunha
    razoesParaPresumirConhecimentoDeFactosImportantes : Bool) : Bool :=
  noDecursoDaAcao && !oferecidaComoTestemunha && razoesParaPresumirConhecimentoDeFactosImportantes

/-- Source: Lei 41/2013 [anexo] art. 526 n.º 2 (vigor 1900-01-01). That testimony is heard only after five days passed if a
party asks for a period to be fixed; otherwise there is no waiting time. -/
def depoimentoOficiosoPodeRealizarSe (C : Cal) (u : Bool) (inicio : Nat) (parteRequereuPrazo : Bool) (hoje : Nat) : Bool :=
  !parteRequereuPrazo || decorridos C u inicio 5 hoje

/-- Source: Lei 41/2013 [anexo] art. 510 n.ºs 1 e 3 (vigor 1900-01-01). A substitute witness is heard only after five days
passed since the other party was notified of the replacement, unless that party waives them. That does not prevent
the judge from ordering the hearing under art. 526: `inquiricaoOficiosa` is then the start of the five days of art. 526
n.º 2 and whether a party asked for them. -/
def substitutaPodeDepor (C : Cal) (u : Bool) (notificacaoDaSubstituicao : Nat) (parteContrariaPrescinde : Bool)
    (inquiricaoOficiosa : Option (Nat × Bool)) (hoje : Nat) : Bool :=
  decorridos C u notificacaoDaSubstituicao 5 hoje || parteContrariaPrescinde ||
    (match inquiricaoOficiosa with
      | none => false
      | some (inicio, parteRequereuPrazo) => depoimentoOficiosoPodeRealizarSe C u inicio parteRequereuPrazo hoje)

/-- Source: Lei 41/2013 [anexo] art. 510 n.º 1 (vigor 1900-01-01). The replacement loses effect, at the request of the other
party, if the hearing of the witness cannot legally be postponed so as to respect the five days. `ultimoDia` is the last day
on which the witness can legally be heard. -/
def substituicaoSemEfeito (C : Cal) (u : Bool) (notificacaoDaSubstituicao ultimoDia : Nat)
    (parteContrariaPrescinde requeridoPelaParteContraria : Bool) : Bool :=
  !decorridos C u notificacaoDaSubstituicao 5 ultimoDia && !parteContrariaPrescinde && requeridoPelaParteContraria

/-- Source: Lei 41/2013 [anexo] art. 510 n.º 2 (vigor 1900-01-01). A witness offered in place of one first indicated may not
be heard by letter (carta). -/
def inquiricaoPorCarta (oferecidaEmSubstituicao cartaAdmissivelNosTermosGerais : Bool) : Bool :=
  !oferecidaEmSubstituicao && cartaAdmissivelNosTermosGerais

/-- The five days are a minimum: the substitute of a witness replaced on day `n` is never heard, without waiver or order of
the judge, before day `n + 6`. -/
theorem substituta_minimo (C : Cal) (u : Bool) (n d : Nat) (h : substitutaPodeDepor C u n false none d = true) :
    n + 6 ≤ d := by
  simp only [substitutaPodeDepor, decorridos, Bool.or_false, decide_eq_true_eq] at h
  have := addC_ge (conta C u) n 5
  omega

end Law.Acts.Lei_41_2013.P002
