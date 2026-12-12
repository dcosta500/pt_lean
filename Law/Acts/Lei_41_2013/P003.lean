import Law.Common
import Law.Prazos.Counting

/-!
# CPC (Lei 41/2013, annex): costs of co-litigants, final hearing, correction of the judgment, enforcement

## Articles formalized
528 (costs, litisconsórcio and coligação); 589, 600, 603, 606 (final hearing); 617 (nullity and reform of the
judgment); 714 (alternative obligation); 757, 758, 768, 769, 771 (penhora of land, fruits, vehicles, ships, duties
of the depositary); 775, 776 (penhora of a contested or conditional credit); 825, 839, 840 (sale); 855, 857 (summary
enforcement, injunção); 859, 868, 874, 875, 876 (delivery of a thing, performance and abstention).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). Procedural periods in days use `Law.Prazos.cpcEnd` (CPC 138.º:
  first day excluded, suspended in the judicial holidays unless urgent, end moved to the next working day), for any
  calendar `C`; `urg` says that the case is urgent. The three extra working days against a multa (139.º n.º 5) and
  justo impedimento (139.º n.º 4) are not included. Where a defence period follows a citação, `dil` is the dilação
  of 245.º, counted as one period with it (142.º).
* Periods in months run by calendar date (`Law.Prazos.addMonths`, Código Civil 279.º c)).
* A period with no stated start runs from the notification of the act answered (149.º n.º 2); this is said at each
  definition. Judgments ("receio justificado", "negligência", "consideravelmente superior") are Boolean inputs.
* 528.º n.º 2: the reduction halves the share of each party that settles; the article does not put the other
  half on anyone (`custas_sem_responsavel`).
* 714.º n.º 3: "maioria" = more than half of all the debtors, silent ones included.
* 758.º n.º 1: the proviso ("expressamente excluídos", "nenhum privilégio") is read as concerning the fruits.
* 840.º n.º 2 does not say when the 30 days start. The start is an input; `protesto_inicio_leituras` shows what
  depends on it.
* 868.º n.º 1: performance by another (with compensation for delay) and compensation for the damage of
  non-performance are alternatives ("ou"); the compulsory penalty can be added to either.

## Findings
* `n3b_sem_efeito`: 857.º n.º 3 b) admits dilatory exceptions of official knowledge only when they occurred
  "de forma evidente", but 857.º n.º 1 already admits every defence not precluded under art. 14.º-A of the
  regime annexed to DL 269/98, whose n.º 2 a) saves all of them, evident or not. So 857.º n.º 3 b) admits nothing that
  n.º 1 does not, and its condition of evidence excludes nothing. Both texts are in force since 2020-01-01.

## Observations (not claimed as errors)
* `sobreposicao825`: during the five days of 825.º n.º 3 the preferente may still deposit the price, yet the agent may
  already exercise the options of n.º 1, which open when the defaulter's period ends.
* `empate_ignorado`: 825.º n.º 1 a) read literally ("valor imediatamente inferior") skips a bid equal to the
  defaulter's that had lost the draw of 820.º n.º 3.
* 775.º n.º 1 and 776.º n.ºs 1 and 3 attach no consequence to silence of the exequente (on keeping the penhora)
  or of the executado (on the debtor's statement): the results are `semRegra`.

## Left out
* 528.º n.º 3: the Regulamento das Custas Processuais governs; here the share is an input.
* 617.º n.º 5, first part: the relator's power to send the case down rests wholly on "se o entender indispensável".
* 757.º n.º 6: amounts and procedures left to a portaria (the amount is an input).
* 825.º n.º 1 c), 771.º n.º 2: the reservation of criminal proceedings.
-/

namespace Law.Acts.Lei_41_2013.P003
open Law Law.Date
open Law.Prazos (Cal cpcEnd addMonths cpc_ge)

/-- An act done on day `dia` respects a procedural period of `n` days that starts to run from day `ini`. -/
def noPrazo (C : Cal) (urg : Bool) (ini n dia : Nat) : Bool :=
  decide (ini ≤ dia) && decide (dia ≤ cpcEnd C urg ini n)

/-! ## Art. 528: costs of co-litigants -/

/-- Source: Lei 41/2013 [anexo] art. 528 n.ºs 1, 2 (vigor 1900-01-01). Share of one of `n` litisconsortes wholly defeated, in units of 1/(2n) of the unit of `custas`: equal parts (n.º 1, `2·custas`), reduced by 50 % for one who settles (n.º 2, `custas`). -/
def quotaLitisconsorte (custas : Int) (transige : Bool) : Int :=
  if transige then custas else 2 * custas

/-- Source: Lei 41/2013 [anexo] art. 528 n.ºs 1, 3, 4 (vigor 1900-01-01). Which rule fixes the share of a party. -/
inductive Regra528
  | partesIguais       -- n.º 1
  | regulamentoCustas  -- n.º 3
  | individual         -- n.º 4, with 527.º n.º 2
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 528 n.ºs 1, 3, 4 (vigor 1900-01-01). Coligação: each party individually; litisconsórcio: equal parts if all were wholly defeated, the Regulamento das Custas Processuais if one only in part. -/
def regra528 (coligacao todosVencidosNaTotalidade : Bool) : Regra528 :=
  if coligacao then .individual
  else if todosVencidosNaTotalidade then .partesIguais else .regulamentoCustas

/-- Source: Lei 41/2013 [anexo] art. 528 n.º 4 (vigor 1900-01-01). Coligação: each party answers for the costs of its own claim in the proportion in which it was defeated (527.º n.º 2); result in 10⁻⁵ of the unit of `custas`. -/
def quotaColigado (custasDoPedido : Cents) (decaimento : Rate) : Int := scaled custasDoPedido decaimento

theorem soma_quotas (custas : Int) (ts : List Bool) :
    (ts.map (quotaLitisconsorte custas)).sum + (ts.count true : Int) * custas
      = 2 * (ts.length : Int) * custas := by
  induction ts with
  | nil => simp
  | cons t ts ih =>
    cases t <;> simp [quotaLitisconsorte, Int.add_mul, Int.mul_add] at * <;> omega

/-- The reduction of n.º 2 leaves part of the costs with no one to pay it: as soon as one of the litisconsortes
settles, the shares (in 1/(2n)) add up to less than the whole (`2n·custas`). -/
theorem custas_sem_responsavel (custas : Int) (hc : 0 < custas) (ts : List Bool) (h : true ∈ ts) :
    (ts.map (quotaLitisconsorte custas)).sum < 2 * (ts.length : Int) * custas := by
  have h1 := soma_quotas custas ts
  have h2 : 0 < ts.count true := List.count_pos_iff.mpr h
  have h3 : 0 < (ts.count true : Int) * custas := Int.mul_pos (by omega) hc
  omega

/-! ## Arts. 589, 600, 603, 606: the final hearing -/

/-- Effect of a new pleading (articulado superveniente) on the hearing. -/
inductive EfeitoAudiencia | prossegue | interrompe
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 589 n.ºs 1, 2 (vigor 1900-01-01). A new pleading filed after the hearing was fixed neither suspends the preparations nor adjourns it; once the hearing is open, it is interrupted only if the other party does not waive the 10 days to answer and there is inconvenience in taking at once the evidence on the other matters. -/
def efeitoNovoArticulado (audienciaAberta prescindeDoPrazo inconvenienteOutrasProvas : Bool) : EfeitoAudiencia :=
  if audienciaAberta && !prescindeDoPrazo && inconvenienteOutrasProvas then .interrompe else .prossegue

/-- Source: Lei 41/2013 [anexo] art. 589 n.º 2 (vigor 1900-01-01). Last day for the answer and evidence of a party that does not waive the period: 10 days from the notification. -/
def fimResposta589 (C : Cal) (urg : Bool) (notificacao : Nat) : Nat := cpcEnd C urg notificacao 10

/-- Source: Lei 41/2013 [anexo] art. 589 n.º 1 (vigor 1900-01-01). The parties must bring the witnesses offered when there is no time to notify them. -/
def partesApresentamTestemunhas (haTempoParaNotificar : Bool) : Bool := !haTempoParaNotificar

/-- Source: Lei 41/2013 [anexo] art. 589 n.º 2 (vigor 1900-01-01). The new facts, the order admitting or rejecting them, the answer and the order stating the theme of proof are oral and recorded in the minutes when done after the hearing was opened. -/
def oralEmAta (atoDepoisDeAberta : Bool) : Bool := atoDepoisDeAberta

/-- Source: Lei 41/2013 [anexo] art. 600 n.º 1 (vigor 1900-01-01). In an action for damages in civil liability the judge may hold the hearing before the examination that determines the damage ends, if the plaintiff asks and the examination has lasted more than three months (609.º n.º 2 stays open: what is not yet quantified is left to the liquidação). -/
def podeRealizarAntesDoExame (indemnizacaoRespCivil requerimentoDoAutor : Bool)
    (inicioExame hoje : Date) : Bool :=
  indemnizacaoRespCivil && requerimentoDoAutor && decide (addMonths inicioExame 3 < hoje)

/-- Whether the examination of the damage goes on, and whether its report is taken into account in the liquidação. -/
structure Exame600 where
  prossegue : Bool
  relatorioNaLiquidacao : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 600 n.º 2 (vigor 1900-01-01). Fixing the hearing early under n.º 1 does not prejudice the examination: it goes on if not yet finished, and its report is taken into account in the liquidação. -/
def exameAposDesignacao (exameConcluido : Bool) : Exame600 := ⟨!exameConcluido, true⟩

/-- Source: Lei 41/2013 [anexo] art. 603 n.º 1 (vigor 1900-01-01). The hearing takes place unless the court is impeded, a lawyer is missing and the judge had not fixed the date by prior agreement, or there is justo impedimento. -/
def realizaSe (impedimentoTribunal faltaAdvogado marcadaPorAcordo justoImpedimento : Bool) : Bool :=
  !(impedimentoTribunal || (faltaAdvogado && !marcadaPorAcordo) || justoImpedimento)

/-- Source: Lei 41/2013 [anexo] art. 603 n.º 2 (vigor 1900-01-01). What must be recorded on an adjournment for impediment of the court: (the ground, the identification of the other case); the second only when the cause is another act of procedure. -/
def registoAdiamento (impedimentoTribunal porOutraDiligencia : Bool) : Bool × Bool :=
  (impedimentoTribunal, impedimentoTribunal && porOutraDiligencia)

/-- Source: Lei 41/2013 [anexo] art. 603 n.º 3 (vigor 1900-01-01). Is the absence of a person bound to appear in order? It must be justified at the hearing or in the next five days (`justificacao` = day of it), unless the party that named the person waives the hearing of that person. -/
def faltaEmOrdem (C : Cal) (urg prescindida : Bool) (audiencia : Nat) (justificacao : Option Nat) : Bool :=
  prescindida || match justificacao with
    | none => false
    | some d => noPrazo C urg audiencia 5 d

/-- Source: Lei 41/2013 [anexo] art. 606 n.º 1 (vigor 1900-01-01). The hearing is public unless the judge decides otherwise, with reasons, to protect the dignity of persons and public morals or to secure its normal course. -/
def publica606 (despachoFundamentado dignidadeEMoral normalFuncionamento : Bool) : Bool :=
  !(despachoFundamentado && (dignidadeEMoral || normalFuncionamento))

/-- Source: Lei 41/2013 [anexo] art. 606 n.º 2 (vigor 1900-01-01). Lawful grounds to interrupt the hearing: force majeure, absolute necessity, or the case of interruption of 605.º n.º 1 (temporary impossibility of the judge, unless the circumstances advise repeating the acts done; death or permanent impossibility leads to repetition, not interruption). -/
def podeInterromper (forcaMaior absolutaNecessidade impossibilidadeTemporariaJuiz aconselhaRepeticao : Bool) : Bool :=
  forcaMaior || absolutaNecessidade || (impossibilidadeTemporariaJuiz && !aconselhaRepeticao)

/-- Source: Lei 41/2013 [anexo] art. 606 n.º 3 (vigor 1900-01-01). A hearing that cannot be concluded on day `s` is suspended and goes on at the nearest date: is day `d` rightly fixed? It needs the agreement of the parties and no earlier day after `s` may be possible (`possivel`: court and parties can hold it). -/
def continuacaoBemMarcada (acordoDasPartes : Bool) (possivel : Nat → Bool) (s d : Nat) : Bool :=
  acordoDasPartes && decide (s < d) && possivel d && (List.range (d - s - 1)).all (fun i => !possivel (s + 1 + i))

/-- Number of days `d` with `c d` among the `k` days after day `s`. -/
def contaDias (c : Nat → Bool) (s : Nat) : Nat → Nat
  | 0 => 0
  | k + 1 => contaDias c s k + (if c (s + k + 1) then 1 else 0)

/-- Source: Lei 41/2013 [anexo] art. 606 n.º 4 (vigor 1900-01-01). Days that count for the 30 days of n.º 3: not in the judicial holidays, nor while the case waits, for a reason foreign to the court, for acts of evidence. -/
def diaConta606 (C : Cal) (aguardaProva : Nat → Bool) (d : Nat) : Bool := !C.fer d && !aguardaProva d

/-- Source: Lei 41/2013 [anexo] art. 606 n.º 3 (vigor 1900-01-01). The reason must be recorded in the minutes, identifying the other act and case, when a hearing suspended on day `s` goes on `k` days later, beyond the next 30 counted days, because the court was impeded or the lawyers had other court work already fixed. -/
def deveConsignarMotivo (C : Cal) (aguardaProva : Nat → Bool) (s k : Nat)
    (impedimentoTribunal outroServicoMandatarios : Bool) : Bool :=
  decide (30 < contaDias (diaConta606 C aguardaProva) s k) && (impedimentoTribunal || outroServicoMandatarios)

/-- Source: Lei 41/2013 [anexo] art. 606 n.º 5 (vigor 1900-01-01). A person already heard may leave only with leave of the judge, who does not grant it if any party objects. -/
def podeAusentarSe (autorizacaoJuiz oposicaoDeParte : Bool) : Bool := autorizacaoJuiz && !oposicaoDeParte

theorem contaDias_le (c : Nat → Bool) (s f j : Nat) (h : ∀ i, i < f → c (s + i + 1) = false) :
    contaDias c s (f + j) ≤ j := by
  induction j with
  | zero =>
    have : ∀ k, k ≤ f → contaDias c s k = 0 := by
      intro k
      induction k with
      | zero => intro _; rfl
      | succ k ih => intro hk; simp [contaDias, ih (by omega), h k (by omega)]
    simp [this f (Nat.le_refl f)]
  | succ j ih =>
    rw [← Nat.add_assoc]; simp only [contaDias]; split <;> omega

/-- If the hearing is suspended just before `f` days that do not count, no reason has to be recorded for a gap of up to
`f + 30` days, whatever the cause of the delay. -/
theorem sem_motivo_ate (C : Cal) (ag : Nat → Bool) (s f : Nat) (a b : Bool)
    (h : ∀ i, i < f → diaConta606 C ag (s + i + 1) = false) :
    deveConsignarMotivo C ag s (f + 30) a b = false := by
  have := contaDias_le (diaConta606 C ag) s f 30 h
  simp [deveConsignarMotivo]; omega

/-- With the national calendar: suspended on 15 July 2026, the hearing may go on only on 30 September, 77 days
later, with nothing recorded; from 1 October the duty exists. -/
theorem verao_2026 :
    deveConsignarMotivo Law.Prazos.pt (fun _ => false) (toDays ⟨2026, 7, 15⟩) 77 true true = false ∧
    deveConsignarMotivo Law.Prazos.pt (fun _ => false) (toDays ⟨2026, 7, 15⟩) 78 true true = true ∧
    toDays ⟨2026, 9, 30⟩ = toDays ⟨2026, 7, 15⟩ + 77 := by decide

/-! ## Art. 617: nullity and reform of the judgment -/

/-- How the judge of the judgment decides a question of nullity or reform. -/
inductive Via617
  | noDespachoDeAdmissao  -- n.º 1
  | decisaoDefinitiva     -- n.º 6
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 617 n.ºs 1, 5, 6 (vigor 1900-01-01). With an appeal pending, in the order on its admissibility (n.º 1); without ordinary appeal, or when the subject of the appeal cannot be heard, by a final decision (n.ºs 6 and 5). `none`: an appeal lies but was not brought, so that nullities b) to e) cannot be raised before the judge (615.º n.º 4). -/
def via617 (cabeRecurso interposto objetoNaoPodeSerApreciado : Bool) : Option Via617 :=
  if interposto then
    if objetoNaoPodeSerApreciado then some .decisaoDefinitiva else some .noDespachoDeAdmissao
  else if cabeRecurso then none else some .decisaoDefinitiva

/-- What the judge decides on the question raised in the appeal, and what happened to the judgment. -/
inductive Decisao617 | indefere | supreOuReforma
  deriving DecidableEq, Repr

/-- The decision that the pending appeal attacks. -/
inductive Objeto617 | sentencaOriginal | sentencaComOComplemento
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 617 n.ºs 1, 2 (vigor 1900-01-01). Subject of the appeal after the judge's order: refusal leaves the original judgment (and admits no appeal itself); a correction becomes part of the judgment and the appeal is then against the new decision. -/
def objetoDoRecurso : Decisao617 → Objeto617
  | .indefere => .sentencaOriginal
  | .supreOuReforma => .sentencaComOComplemento

/-- What the appellant may do after the correction. -/
inductive Faculdade617 | desistir | alargar | restringir
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 617 n.º 3 (vigor 1900-01-01). After a correction the appellant may, within 10 days of its notification, withdraw the appeal, or widen or narrow it as far as that follows from the change made to the judgment. -/
def podeRecorrente (C : Cal) (urg : Bool) (d : Decisao617) (notificacao dia : Nat)
    (conformeAlteracao : Bool) (f : Faculdade617) : Bool :=
  decide (d = .supreOuReforma) && noPrazo C urg notificacao 10 dia &&
    (decide (f = .desistir) || conformeAlteracao)

/-- Source: Lei 41/2013 [anexo] art. 617 n.º 3 (vigor 1900-01-01). Last day for the respondent to answer the change of the appeal: the same period (10 days), counted from its notification (149.º n.º 2). -/
def fimRespostaRecorrido (C : Cal) (urg : Bool) (notificacaoDaAlteracao : Nat) : Nat :=
  cpcEnd C urg notificacaoDaAlteracao 10

/-- Source: Lei 41/2013 [anexo] art. 617 n.º 4 (vigor 1900-01-01). When the appellant withdraws because the correction sought was obtained, the respondent may in the same period (10 days, counted here from the notification of the withdrawal) have the case go up to decide whether the change was admissible, and becomes the appellant. -/
def recorridoPodePedirSubida (C : Cal) (urg desistenciaPorSuprimento : Bool) (notificacao dia : Nat) : Bool :=
  desistenciaPorSuprimento && noPrazo C urg notificacao 10 dia

/-- Source: Lei 41/2013 [anexo] art. 617 n.ºs 1, 6 (vigor 1900-01-01). Can the judge's decision on the question be appealed? Not when refused under n.º 1 nor, in principle, when taken under n.º 6 ("decisão definitiva"); but after a reform under 616.º n.º 2 the party harmed by the change may appeal even if the case is within the alçada. -/
def decisaoRecorrivel (via : Via617) (reforma616n2 alterou prejudicada : Bool) : Bool :=
  decide (via = .decisaoDefinitiva) && reforma616n2 && alterou && prejudicada

/-- Source: Lei 41/2013 [anexo] art. 617 n.º 6 (vigor 1900-01-01). Is the judgment enforceable while that special appeal is pending? The appeal does not suspend enforceability, so it stays as it was. -/
def exequivelNaPendencia (exequivelAntes : Bool) : Bool := exequivelAntes

/-! ## Art. 714: alternative obligation -/

/-- Who has the choice of the performance, with the choice notified in time, if any: each debtor's declaration
(`none` = silent or late), or the third party's. -/
inductive Escolha (α : Type)
  | devedores (declaracoes : List (Option α))
  | terceiro (declaracao : Option α)

/-- `p` was declared by more than half of all the debtors. -/
def temMaioria {α : Type} [DecidableEq α] (ds : List (Option α)) (p : α) : Bool :=
  decide (ds.length < 2 * ds.count (some p))

/-- Source: Lei 41/2013 [anexo] art. 714 n.ºs 1, 2 (vigor 1900-01-01). Last day to declare the choice, for the debtor and for the third party notified: the one fixed by the parties, else that of the opposition (20 days: 726.º n.º 6, 859.º, 868.º n.º 2). `citacao` is the citação of the debtor or the notification of the third party, for whom `dil` = 0. -/
def fimEscolha (C : Cal) (urg : Bool) (fixadoPelasPartes : Option Nat) (citacao dil : Nat) : Nat :=
  fixadoPelasPartes.getD (cpcEnd C urg citacao (dil + 20))

/-- Source: Lei 41/2013 [anexo] art. 714 n.ºs 1 a 3 (vigor 1900-01-01). The performance chosen: the one with a majority of the debtors, or the third party's; with no choice, or no majority, the creditor's (`credor`). -/
def prestacaoEscolhida {α : Type} [DecidableEq α] (e : Escolha α) (credor : α) : α :=
  match e with
  | .devedores ds => ((ds.filterMap id).find? (temMaioria ds)).getD credor
  | .terceiro d => d.getD credor

theorem contagem_dois {α : Type} [DecidableEq α] (ds : List (Option α)) (p q : α) (h : p ≠ q) :
    ds.count (some p) + ds.count (some q) ≤ ds.length := by
  induction ds with
  | nil => simp
  | cons d ds ih =>
    simp only [List.count_cons, List.length_cons, beq_iff_eq]
    by_cases h1 : d = some p
    · have h2 : d ≠ some q := by rw [h1]; simpa using h
      rw [if_pos h1, if_neg h2]; omega
    · rw [if_neg h1]; split <;> omega

/-- Two performances cannot both have a majority, so the rule of n.º 3 never yields two winners. -/
theorem maioria_unica {α : Type} [DecidableEq α] (ds : List (Option α)) (p q : α)
    (hp : temMaioria ds p = true) (hq : temMaioria ds q = true) : p = q := by
  by_cases h : p = q
  · exact h
  · have := contagem_dois ds p q h
    simp [temMaioria] at hp hq; omega

/-- With two debtors either of them, by dissent or by silence, can hand the choice over to the creditor. -/
theorem dois_devedores {α : Type} [DecidableEq α] (a : α) (b : Option α) (credor : α) (h : b ≠ some a) :
    prestacaoEscolhida (.devedores [some a, b]) credor = credor ∧
    prestacaoEscolhida (.devedores [b, some a]) credor = credor := by
  cases b with
  | none => simp [prestacaoEscolhida, temMaioria]
  | some c =>
    have hc : c ≠ a := by simpa using h
    have hc' : a ≠ c := fun x => hc x.symm
    simp [prestacaoEscolhida, temMaioria, hc, hc']

/-! ## Arts. 757, 758: land and its fruits -/

/-- Depositary of the land under 756.º n.ºs 1 and 2. -/
inductive Depositario
  | agenteDeExecucao
  | pessoaDesignada
  | executadoPorConsentimento
  | executadoNaSuaHabitacao
  | arrendatario
  | retentor
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 757 n.º 1 (vigor 1900-01-01). The depositary must take effective possession, without prejudice to 756.º n.ºs 1 and 2: read as concerning a depositary who does not already hold the land. -/
def deveTomarPosse : Depositario → Bool
  | .agenteDeExecucao | .pessoaDesignada => true
  | .executadoPorConsentimento | .executadoNaSuaHabitacao | .arrendatario | .retentor => false

/-- Source: Lei 41/2013 [anexo] art. 757 n.ºs 2, 3, 4 (vigor 1900-01-01). May the enforcement agent ask the police for help? On resistance, justified fear of it, or need to break the door and change the lock; directly, but in a home only after an order of the judge. -/
def podePedirPolicia (resistencia receioJustificado arrombamentoNecessario domicilio despachoPrevio : Bool) : Bool :=
  (resistencia || receioJustificado || arrombamentoNecessario) && (!domicilio || despachoPrevio)

/-- Source: Lei 41/2013 [anexo] art. 757 n.º 3 (vigor 1900-01-01). A record of the occurrence is drawn up when the door is broken and the lock changed with the help of the police. -/
def lavraAutoDeOcorrencia (arrombamento : Bool) : Bool := arrombamento

/-- Source: Lei 41/2013 [anexo] art. 757 n.º 5 (vigor 1900-01-01). In a home the act can only take place between 7h and 21h (minutes of the day, from start to end), and the agent must hand a copy of the auto de penhora to whoever has the place at their disposal. -/
def diligenciaRegular (domicilio : Bool) (inicio fim : Nat) (copiaEntregue : Bool) : Bool :=
  !domicilio || (decide (7 * 60 ≤ inicio) && decide (fim ≤ 21 * 60) && copiaEntregue)

/-- Source: Lei 41/2013 [anexo] art. 757 n.º 5 (vigor 1900-01-01). That person may attend and be accompanied or replaced by someone trusted who comes without delay. -/
def admiteAcompanhante (pessoaDeConfianca apresentaSeSemDelonga : Bool) : Bool :=
  pessoaDeConfianca && apresentaSeSemDelonga

/-- Source: Lei 41/2013 [anexo] art. 757 n.ºs 6, 7 (vigor 1900-01-01). Pay due to the police for the help given, as fixed by portaria (`valorPortaria`); it counts as an encargo of the costs of the case. -/
def encargoPolicia (auxilioPrestado : Bool) (valorPortaria : Cents) : Cents :=
  if auxilioPrestado then valorPortaria else 0

/-- Source: Lei 41/2013 [anexo] art. 758 n.º 2 (vigor 1900-01-01). Pending fruits may be seized separately, as movables, if no more than one month is missing to the normal harvest time. -/
def podePenharFrutosEmSeparado (penhora epocaColheita : Date) : Bool :=
  decide (epocaColheita ≤ addMonths penhora 1)

/-- Source: Lei 41/2013 [anexo] art. 758 n.ºs 1, 2 (vigor 1900-01-01). Does the penhora of the land cover its fruits, natural or civil? Yes unless they were expressly excluded, a privilege exists over them, or they were already seized separately. (The integral parts are always covered.) -/
def predioAbrangeFrutos (excluidos privilegio jaPenhoradosEmSeparado : Bool) : Bool :=
  !excluidos && !privilegio && !jaPenhoradosEmSeparado

/-- Source: Lei 41/2013 [anexo] art. 758 n.º 2 (vigor 1900-01-01). Fruits already seized separately can be seized again, separately and without prejudice to the earlier penhora; the same one-month limit applies. -/
def podePenharFrutosDeNovo (jaPenhoradosEmSeparado : Bool) (novaPenhora epocaColheita : Date) : Bool :=
  jaPenhoradosEmSeparado && podePenharFrutosEmSeparado novaPenhora epocaColheita

/-! ## Arts. 768, 769, 771: registered movables, ships, the depositary -/

/-- Registered movables with special rules. -/
inductive MovelRegistado | veiculo | navioDespachado | aeronave | outro
  deriving DecidableEq, Repr

/-- Who is notified after the penhora, seizes the documents and, for a ship, prevents departure. -/
inductive Autoridade | capitania | controloDeOperacoes
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 768 n.ºs 4, 5 (vigor 1900-01-01). Authority notified: the capitania for a ship cleared for a voyage, the operations control authority of the place where it is parked for an aircraft. For the rest only 755.º applies (n.º 1). -/
def autoridadeNotificada : MovelRegistado → Option Autoridade
  | .navioDespachado => some .capitania
  | .aeronave => some .controloDeOperacoes
  | .veiculo | .outro => none

/-- Source: Lei 41/2013 [anexo] art. 768 n.º 2 (vigor 1900-01-01). Last day for the electronic communication of the penhora of a vehicle that was first immobilised (seals, immobilisers): the first working day after the immobilisation. -/
def fimComunicacaoVeiculo (C : Cal) (imobilizacao : Nat) : Nat := Law.Prazos.next C.biz imobilizacao

/-- Source: Lei 41/2013 [anexo] art. 768 n.º 3 (vigor 1900-01-01). After the penhora and immobilisation of a vehicle: (seizure of its document, removal); the removal is dispensed with if the agent finds it unnecessary to safeguard the vehicle or manifestly onerous in relation to the claim. -/
def aposPenhoraVeiculo (remocaoDesnecessaria manifestamenteOnerosa : Bool) : Bool × Bool :=
  (true, !(remocaoDesnecessaria || manifestamenteOnerosa))

/-- Source: Lei 41/2013 [anexo] art. 769 n.º 1 (vigor 1900-01-01). The depositary of a seized ship may have it sail only if the executado and the exequente agree and the judge has first authorised it. -/
def podeNavegar (acordoExecutado acordoExequente autorizacaoJudicial : Bool) : Bool :=
  acordoExecutado && acordoExequente && autorizacaoJudicial

/-- Source: Lei 41/2013 [anexo] art. 769 n.ºs 2, 3 (vigor 1900-01-01). Steps on the request: a party that has not yet agreed is notified and answers within five days (`some` last day); if leave is granted, the capitania of the port is told by letter (second component). -/
def tramites769 (C : Cal) (urg jaDeuAssentimento : Bool) (notificacao : Nat) (concedida : Bool) :
    Option Nat × Bool :=
  (if jaDeuAssentimento then none else some (cpcEnd C urg notificacao 5), concedida)

/-- Source: Lei 41/2013 [anexo] art. 771 n.ºs 1, 2 (vigor 1900-01-01). Is attachment (arresto) of the depositary's assets ordered? Yes when, asked by the agent to present goods received, the depositary neither does so within five days of the request nor justifies the failure. `excecao`: the previous articles dispense with it (a ship lawfully sailing). -/
def arrestoDoDepositario (C : Cal) (urg excecao : Bool) (solicitacao : Nat) (apresentacao : Option Nat)
    (justificada : Bool) (hoje : Nat) : Bool :=
  !excecao && !justificada && decide (cpcEnd C urg solicitacao 5 < hoje) &&
    match apresentacao with
    | none => true
    | some d => decide (cpcEnd C urg solicitacao 5 < d)

/-- Source: Lei 41/2013 [anexo] art. 771 n.ºs 2, 3 (vigor 1900-01-01). Sum secured by the arresto and for which the depositary is at once enforced against in the same case: value of the deposit plus the added costs and expenses. -/
def dividaDepositario (valorDeposito custasEDespesas : Cents) : Cents := valorDeposito + custasEDespesas

/-- Source: Lei 41/2013 [anexo] art. 771 n.º 4 (vigor 1900-01-01). The arresto is lifted once the whole is paid, or once the goods are presented and the costs and expenses deposited. -/
def levantaArresto771 (valorDeposito custasEDespesas pago custasDepositadas : Cents) (bensApresentados : Bool) : Bool :=
  decide (dividaDepositario valorDeposito custasEDespesas ≤ pago) ||
    (bensApresentados && decide (custasEDespesas ≤ custasDepositadas))

/-! ## Arts. 775, 776: penhora of a contested or conditional credit -/

/-- Position of the exequente after the debtor denies the credit. -/
inductive Posicao775 | mantem | desiste | silencio
  deriving DecidableEq, Repr

/-- State of the seized credit. `semRegra`: the article gives no consequence. -/
inductive Credito | litigioso | livreDePenhora | reconhecido | semRegra
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 775 n.º 1 (vigor 1900-01-01). Last day for the exequente and the executado to speak on the debtor's denial: 10 days from the notification. -/
def fimPronuncia775 (C : Cal) (urg : Bool) (notificacao : Nat) : Nat := cpcEnd C urg notificacao 10

/-- Source: Lei 41/2013 [anexo] art. 775 n.ºs 1, 2 (vigor 1900-01-01). If the exequente keeps the penhora the credit counts as litigious and is adjudicated or transferred as such; if not, the penhora falls. The article is silent when the exequente does not declare. -/
def credito775 : Posicao775 → Credito
  | .mantem => .litigioso
  | .desiste => .livreDePenhora
  | .silencio => .semRegra

/-- Position of the executado on the debtor's statement that the credit depends on a performance by the executado. -/
inductive Posicao776 | confirma | impugna | silencio
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 776 n.ºs 1, 3 (vigor 1900-01-01). Confirmed: the credit stands, dependent on the performance; contested with no way to end the disagreement: as in 775.º, according to the exequente's position. A disagreement that is ended, or silence, has no rule here. -/
def credito776 (p : Posicao776) (divergenciaCessou : Bool) (q : Posicao775) : Credito :=
  match p with
  | .confirma => .reconhecido
  | .impugna => if divergenciaCessou then .semRegra else credito775 q
  | .silencio => .semRegra

/-- Source: Lei 41/2013 [anexo] art. 776 n.º 1 (vigor 1900-01-01). Last day for the executado who confirmed to perform: 15 days from the notification. -/
def fimPrestacao776 (C : Cal) (urg : Bool) (notificacao : Nat) : Nat := cpcEnd C urg notificacao 15

/-- Who may react to the executado's failure, and how. -/
inductive Credor776 | exequente | devedor
  deriving DecidableEq, Repr
inductive Meio776
  | exigirCumprimento   -- enforcement against the executado
  | substituirSe        -- performs in his place, subrogated to the debtor's rights
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 776 n.ºs 2, 4 (vigor 1900-01-01). When the executado who confirmed has not performed by the end of the 15 days, the exequente or the debtor may enforce performance, in the same enforcement and without a new citação, the statement of recognition being the title; only the exequente may instead perform in the executado's place. -/
def podeReagir776 (C : Cal) (urg : Bool) (p : Posicao776) (notificacao : Nat) (cumpriuEm : Option Nat)
    (hoje : Nat) (quem : Credor776) (meio : Meio776) : Bool :=
  decide (p = .confirma) && decide (fimPrestacao776 C urg notificacao < hoje) &&
    (match cumpriuEm with | none => true | some d => decide (hoje < d)) &&
    (decide (meio = .exigirCumprimento) || decide (quem = .exequente))

/-! ## Arts. 825, 839, 840: the sale -/

/-- Last day for the successful bidder or preferente to deposit the price, 15 days from the notification
(824.º n.º 2). -/
def fimDeposito824 (C : Cal) (urg : Bool) (notificacao : Nat) : Nat := cpcEnd C urg notificacao 15

/-- Options of the agent when the price is not deposited. -/
inductive Opcao825 | propostaInferior | outraVenda | liquidarResponsabilidade
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 825 n.º 1 (vigor 1900-01-01). The agent may choose one of the three options once the period of 824.º n.º 2 has ended without the deposit (`deposito` = day of it) and the parties interested in the sale have been heard. -/
def podeAgir825 (C : Cal) (urg : Bool) (notificacao : Nat) (deposito : Option Nat) (ouvidos : Bool)
    (hoje : Nat) : Bool :=
  ouvidos && decide (fimDeposito824 C urg notificacao < hoje) &&
    match deposito with | none => true | some d => decide (fimDeposito824 C urg notificacao < d)

/-- What an option does to the sale and to the defaulter. -/
structure Efeito825 where
  vendaSemEfeito : Bool
  perdeCaucao : Bool
  naoPodeReadquirir : Bool
  /-- Sum secured by arresto and enforced against the defaulter in the same case. -/
  executadoPor : Cents
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 825 n.º 1 a) a c) (vigor 1900-01-01). a) and b) undo the sale and forfeit the caução of 824.º n.º 1; only b) bars the defaulter from acquiring the same goods; c) keeps the sale and enforces the missing price plus costs and expenses, with arresto. -/
def efeito825 (emFalta custasEDespesas : Cents) : Opcao825 → Efeito825
  | .propostaInferior => ⟨true, true, false, 0⟩
  | .outraVenda => ⟨true, true, true, 0⟩
  | .liquidarResponsabilidade => ⟨false, false, false, emFalta + custasEDespesas⟩

/-- Source: Lei 41/2013 [anexo] art. 825 n.º 1 a) (vigor 1900-01-01). The bid accepted instead: "a proposta de valor imediatamente inferior", the highest of the acceptable bids strictly below the defaulted price; `none` if there is none. -/
def propostaSeguinte (preco : Nat) (propostas : List Nat) : Option Nat :=
  (propostas.filter (fun p => decide (p < preco))).max?

/-- Source: Lei 41/2013 [anexo] art. 825 n.º 2 (vigor 1900-01-01). The arresto is lifted as soon as the payment is made with the accrued amounts calculated. -/
def levantaArresto825 (emFalta acrescimos pago : Cents) : Bool := decide (emFalta + acrescimos ≤ pago)

/-- Source: Lei 41/2013 [anexo] art. 825 n.º 3 (vigor 1900-01-01). A preferente who did not exercise the right when the bids were opened may deposit the price offered by the defaulter, without new notification, in the five days counted from the end of the defaulter's period, and the goods are then adjudicated to him. -/
def preferentePodeDepositar (C : Cal) (urg exerceuNoAto : Bool) (notificacao dia : Nat) : Bool :=
  !exerceuNoAto && decide (fimDeposito824 C urg notificacao < dia) &&
    decide (dia ≤ cpcEnd C urg (fimDeposito824 C urg notificacao) 5)

/-- Literal reading of 825.º n.º 1 a): the replacement bid is always strictly lower, so an equal bid (that lost
the draw of 820.º n.º 3) is never the one accepted. -/
theorem empate_ignorado (preco : Nat) (propostas : List Nat) (p : Nat)
    (h : propostaSeguinte preco propostas = some p) : p < preco ∧ p ∈ propostas := by
  have := List.max?_mem (h : (propostas.filter _).max? = some p)
  simp at this; exact ⟨this.2, this.1⟩

/-- On each of the first five days after the defaulter's period the preferente may still take the goods at the
defaulted price, and the agent may already accept a lower bid or sell otherwise. -/
theorem sobreposicao825 (C : Cal) (urg : Bool) (notif k : Nat) (h1 : 1 ≤ k) (h5 : k ≤ 5) :
    preferentePodeDepositar C urg false notif (fimDeposito824 C urg notif + k) = true ∧
    podeAgir825 C urg notif none true (fimDeposito824 C urg notif + k) = true := by
  have := cpc_ge C urg (fimDeposito824 C urg notif) 5
  simp [preferentePodeDepositar, podeAgir825]; omega

/-- Events that may undo a sale already made (839.º n.º 1). -/
inductive Causa839
  /-- a) the enforced judgment is annulled or revoked, or the opposition to the execution or penhora succeeds. -/
  | a (parcial vendaCompativel : Bool)
  /-- b) the whole execution, which ran by default, is annulled (851.º n.º 1); `usucapiao`: since the sale the time
  for usucapião has run (851.º n.º 4). -/
  | b (usucapiao : Bool)
  /-- c) the act of sale is annulled (195.º). -/
  | c
  /-- d) the thing did not belong to the executado and the owner claimed it. -/
  | d
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 839 n.º 1 (vigor 2020-01-01). Is the sale without effect? a) yes, unless the success is partial and the sale compatible with the decision; b) yes, unless 851.º n.º 4 applies; c), d) yes. (The case of 838.º, annulment at the buyer's request, is added to these.) -/
def vendaSemEfeito : Causa839 → Bool
  | .a parcial compativel => !(parcial && compativel)
  | .b usucapiao => !usucapiao
  | .c | .d => true

/-- Source: Lei 41/2013 [anexo] art. 839 n.º 2 (vigor 2020-01-01). When, after the sale, a preference action succeeds or a remição is granted, the preferente or remidor takes the buyer's place by paying this sum: price and expenses of the purchase. -/
def custoSubstituicao (preco despesasCompra : Cents) : Cents := preco + despesasCompra

/-- What the successful party gets. -/
inductive Direito839
  | bens (reembolsoPrevioAoComprador : Cents)
  | soPreco
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 839 n.º 3 (vigor 2020-01-01). Cases a) to c): return of the goods if asked within 30 days of the final decision, the buyer being first repaid the price and the expenses of the purchase; otherwise (`pedido = none`, never asked, or asked late) only the right to the price. Result `none` = sale not undone, or case d), which n.º 3 does not govern. -/
def direito839 (C : Cal) (urg : Bool) (causa : Causa839) (decisaoDefinitiva : Nat) (pedido : Option Nat)
    (preco despesasCompra : Cents) : Option Direito839 :=
  if !vendaSemEfeito causa || decide (causa = .d) then none
  else match pedido with
    | none => some .soPreco
    | some p => if noPrazo C urg decisaoDefinitiva 30 p then some (.bens (preco + despesasCompra)) else some .soPreco

/-- What a protest before the sale may hold up. -/
inductive Ato840 | entregaDeMovel | entregaDeImovel | levantamentoDoProduto
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 840 n.º 1 (vigor 1900-01-01). Before the sale a third party protested, claiming a right of his own incompatible with the transfer: movables are not delivered to the buyer, nor the proceeds withdrawn, without caução (read as required for both); the text does not hold back the delivery of immovables. The guarantees end when extinguished under n.º 2. -/
def podePraticar840 (protestoAntesDaVenda caucaoPrestada garantiasExtintas : Bool) (a : Ato840) : Bool :=
  decide (a = .entregaDeImovel) || !protestoAntesDaVenda || caucaoPrestada || garantiasExtintas

/-- Source: Lei 41/2013 [anexo] art. 840 n.º 2 (vigor 1900-01-01). May the extinction of those guarantees be asked? Yes if the protester did not bring the action within 30 days (from `inicio`, which the text does not fix; the period follows 138.º n.º 4), or the action has stood still for three months through his negligence (`paradaDesde`). -/
def podeExtinguirGarantias (C : Cal) (urg : Bool) (inicio : Nat) (proposta : Option Nat)
    (paradaDesde : Option Date) (porNegligencia : Bool) (hoje : Date) : Bool :=
  (match proposta with
    | none => decide (cpcEnd C urg inicio 30 < toDays hoje)
    | some p => decide (cpcEnd C urg inicio 30 < p)) ||
  (porNegligencia && match paradaDesde with
    | none => false
    | some d => decide (addMonths d 3 ≤ hoje))

/-- Source: Lei 41/2013 [anexo] art. 840 n.º 2 (vigor 1900-01-01). If the claim nevertheless succeeds, the buyer may retain the thing until the price is returned; an owner who pays it to obtain delivery may recover it from those liable. -/
def compradorPodeReter (casoDoN2 acaoProcedente precoRestituido : Bool) : Bool :=
  casoDoN2 && acaoProcedente && !precoRestituido

/-- The start of the 30 days matters: if the sale takes place after 30 days counted from the protest, then, with that
start, the protester who waited for the sale can lose the guarantees on the very day of the sale; counted from the
sale, he cannot lose them in the first 30 days after it. -/
theorem protesto_inicio_leituras (C : Cal) (urg : Bool) (protesto : Nat) (venda : Date)
    (h : cpcEnd C urg protesto 30 < toDays venda) :
    podeExtinguirGarantias C urg protesto none none false venda = true ∧
    ∀ hoje : Date, toDays hoje ≤ toDays venda + 30 →
      podeExtinguirGarantias C urg (toDays venda) none none false hoje = false := by
  refine ⟨by simp [podeExtinguirGarantias, h], fun hoje hh => ?_⟩
  have := cpc_ge C urg (toDays venda) 30
  simp [podeExtinguirGarantias]; omega

/-! ## Art. 855: summary form -/

/-- What the enforcement agent does with the request received electronically, without an order of the judge. -/
inductive Destino855 | recusa | intervencaoDoJuiz | consultasEPenhora
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 855 n.ºs 1 a 3 (vigor 1900-01-01). The agent refuses the request (grounds of 725.º), calls in the judge when one of the situations of 726.º n.ºs 2 and 4 seems probable or the summary form is in doubt, and otherwise starts the searches and steps prior to the penhora. -/
def destino855 (fundamentoRecusa725 provavel726 duvidaFormaSumaria : Bool) : Destino855 :=
  if fundamentoRecusa725 then .recusa
  else if provavel726 || duvidaFormaSumaria then .intervencaoDoJuiz else .consultasEPenhora

/-- Title on which the summary enforcement rests (550.º n.º 2). -/
inductive Alinea550 | a | b | c | d
  deriving DecidableEq, Repr

/-- Goods that 855.º n.º 5 distinguishes. -/
inductive Bem855
  | imovel
  | estabelecimentoComercial
  | direitoRealMenorSobreEles
  | quinhaoQueOsInclua
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 855 n.ºs 3, 5 (vigor 1900-01-01). May the penhora precede the citação of the executado? In the summary form yes, except, in enforcements under 550.º n.º 2 d), for immovables, commercial establishments, lesser real rights over them and shares in estates that include them. -/
def penhoraAntesDaCitacao (t : Alinea550) (b : Bem855) : Bool :=
  !(decide (t = .d) && !decide (b = .outro))

/-- Outcome of the stage opened after three months without goods to seize. -/
inductive Seguimento855 | aguarda | prossegue | extingue
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 855 n.º 4 (vigor 1900-01-01). From this date, three months over the steps of n.º 3 without goods found, the exequente is notified and the executado cited to name goods (750.º n.º 1). -/
def inicioFase750 (diligencias : Date) : Date := addMonths diligencias 3

/-- Source: Lei 41/2013 [anexo] art. 855 n.º 4 (vigor 1900-01-01). Outcome after that: if the exequente names no goods and the personal citação failed, there is no citação by edital and the execution ends; if the executado was cited, it ends when neither names goods within the 10 days of 750.º n.º 2. -/
def seguimento855 (hoje diligencias : Date) (prazo10Findo exequenteIndica citadoPessoalmente executadoIndica : Bool) :
    Seguimento855 :=
  if hoje < inicioFase750 diligencias then .aguarda
  else if exequenteIndica then .prossegue
  else if citadoPessoalmente && executadoIndica then .prossegue
  else if prazo10Findo then .extingue else .aguarda

/-! ## Art. 857: opposition to an enforcement based on an injunção -/

/-- A defence of the executado, described by the categories that 857.º and art. 14.º-A of the regime annexed to
DL 269/98 use. -/
structure Defesa where
  /-- one of the grounds of 729.º, duly adapted. -/
  fundamento729 : Bool
  /-- misuse of the injunção or another dilatory exception of official knowledge (14.º-A n.º 2 a)). -/
  dilatoriaOficiosa : Bool
  /-- it occurred "de forma evidente" in the injunção (857.º n.º 3 b)). -/
  evidente : Bool
  /-- illegal or abusive general contract terms (14.º-A n.º 2 c)). -/
  clausulasAbusivas : Bool
  /-- peremptory exception that the court can raise itself (14.º-A n.º 2 d)). -/
  perentoriaOficiosa : Bool
  /-- question of official knowledge that makes the request fail in whole or in part (857.º n.º 3 a)). -/
  improcedenciaOficiosa : Bool
  /-- it can be invoked as a defence in declaratory proceedings (731.º). -/
  defesaDeclarativa : Bool
  deriving DecidableEq, Repr

/-- Is the defence precluded for want of opposition to the injunção? Only if the defendant was notified in person
and warned of this effect, and the defence is not one of those saved. Source: DL 269/1998 [anexo] art. 14-A
n.ºs 1, 2 (vigor 2020-01-01). -/
def precludida (notificadoPessoalmente advertido : Bool) (d : Defesa) : Bool :=
  notificadoPessoalmente && advertido &&
    !(d.dilatoriaOficiosa || d.fundamento729 || d.clausulasAbusivas || d.perentoriaOficiosa)

/-- Source: Lei 41/2013 [anexo] art. 857 n.º 1 (vigor 2020-01-01). Grounds always open: those of 729.º and the means of defence not precluded under art. 14.º-A of the regime annexed to DL 269/98. -/
def admiteN1 (notificadoPessoalmente advertido : Bool) (d : Defesa) : Bool :=
  d.fundamento729 || !precludida notificadoPessoalmente advertido d

/-- Source: Lei 41/2013 [anexo] art. 857 n.º 2 (vigor 2020-01-01). Where justo impedimento to oppose the injunção is found by the judge and was declared in time to the secretaria de injunção (140.º), the grounds of 731.º are open too. -/
def admiteN2 (impedimentoVerificado declaradoATempo : Bool) (d : Defesa) : Bool :=
  impedimentoVerificado && declaradoATempo && (d.fundamento729 || d.defesaDeclarativa)

/-- Source: Lei 41/2013 [anexo] art. 857 n.º 3 (vigor 2020-01-01). Independently of justo impedimento: a) a question of official knowledge that makes the injunção fail, in whole or in part; b) dilatory exceptions of official knowledge that occurred "de forma evidente" in the injunção. -/
def admiteN3 (d : Defesa) : Bool := d.improcedenciaOficiosa || (d.dilatoriaOficiosa && d.evidente)

/-- Source: Lei 41/2013 [anexo] art. 857 n.ºs 1 a 3 (vigor 2020-01-01). Can the defence be raised in the embargos to an enforcement based on an injunção with the fórmula executória? -/
def defesaAdmissivel (notificadoPessoalmente advertido impedimentoVerificado declaradoATempo : Bool) (d : Defesa) : Bool :=
  admiteN1 notificadoPessoalmente advertido d || admiteN2 impedimentoVerificado declaradoATempo d || admiteN3 d

/-- Finding. N.º 3 b) is redundant: every dilatory exception of official knowledge, evident or not, is already
admitted by n.º 1, so removing b) changes nothing, and its condition of evidence is without effect. -/
theorem n3b_sem_efeito (np ad iv dt : Bool) (d : Defesa) :
    (d.dilatoriaOficiosa = true → admiteN1 np ad d = true) ∧
    defesaAdmissivel np ad iv dt d =
      (admiteN1 np ad d || admiteN2 iv dt d || d.improcedenciaOficiosa) := by
  obtain ⟨a, b, c, e, f, g, h⟩ := d
  cases np <;> cases ad <;> cases b <;> simp [defesaAdmissivel, admiteN1, admiteN2, admiteN3, precludida]

/-- A defendant who was not notified in person, or not warned of the preclusion, keeps every defence. With both, and no
justo impedimento, exactly the listed categories remain. -/
theorem defesa_por_notificacao (np ad dt : Bool) (d : Defesa) :
    ((np && ad) = false → defesaAdmissivel np ad false dt d = true) ∧
    (defesaAdmissivel true true false dt d = (d.fundamento729 || d.dilatoriaOficiosa || d.clausulasAbusivas ||
      d.perentoriaOficiosa || d.improcedenciaOficiosa)) := by
  obtain ⟨a, b, c, e, f, g, h⟩ := d
  constructor
  · intro hh; simp [defesaAdmissivel, admiteN1, precludida, hh]
  · cases a <;> cases b <;> cases e <;> cases f <;> cases g <;> cases c <;>
      simp [defesaAdmissivel, admiteN1, admiteN2, admiteN3, precludida]

/-! ## Arts. 859, 868, 874, 875, 876: delivery of a thing, performance, abstention -/

/-- Source: Lei 41/2013 [anexo] art. 859 (vigor 1900-01-01). Enforcement to deliver a certain thing: last day for the executado to deliver it or oppose by embargos, 20 days from the citação. -/
def fimEntregaOuOposicao (C : Cal) (urg : Bool) (citacao dil : Nat) : Nat := cpcEnd C urg citacao (dil + 20)

/-- What the creditor of an unperformed act asks for. -/
structure PedidoFacto where
  prestacaoPorOutrem : Bool
  indemnizacaoMoratoria : Bool
  indemnizacaoDoDano : Bool
  sancaoCompulsoria : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 868 n.º 1 (vigor 1900-01-01). Is the request open to the creditor? The act was due on a certain date and not performed; either performance by another, if the act is fungible, with the compensation for delay due, or compensation for the damage of non-performance; and also the compulsory penalty, already ordered (`sancaoJaFixada`) or to be fixed in the enforcement (`sancaoPedidaNaExecucao`). -/
def pedidoAdmissivel868 (prazoCertoIncumprido fungivel sancaoJaFixada sancaoPedidaNaExecucao : Bool)
    (p : PedidoFacto) : Bool :=
  prazoCertoIncumprido &&
  (p.prestacaoPorOutrem || p.indemnizacaoDoDano || p.sancaoCompulsoria) &&
  (!p.prestacaoPorOutrem || (fungivel && !p.indemnizacaoDoDano)) &&
  (!p.indemnizacaoMoratoria || p.prestacaoPorOutrem) &&
  (!p.sancaoCompulsoria || sancaoJaFixada || sancaoPedidaNaExecucao)

/-- Source: Lei 41/2013 [anexo] art. 868 n.º 2 (vigor 1900-01-01). Last day for the debtor to oppose by embargos: 20 days from the citação. -/
def fimOposicao868 (C : Cal) (urg : Bool) (citacao dil : Nat) : Nat := cpcEnd C urg citacao (dil + 20)

/-- Source: Lei 41/2013 [anexo] art. 868 n.º 2 (vigor 1900-01-01). Ground of opposition: one admitted in general for the title (729.º to 731.º), or later performance of the obligation, proved by any means even if the enforcement rests on a judgment. -/
def fundamento868 (fundamentoGeral cumprimentoPosterior provadoPorQualquerMeio : Bool) : Bool :=
  fundamentoGeral || (cumprimentoPosterior && provadoPorQualquerMeio)

/-- Grounds on which the reception of embargos suspends the enforcement (733.º n.º 1 a) to d)). -/
structure Suspensao733 where
  caucao : Bool
  assinaturaImpugnada : Bool        -- b), judge finds suspension without caução justified
  exigibilidadeOuLiquidacao : Bool  -- c), idem
  revelia696e : Bool                -- d)
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 868 n.º 3 (vigor 1900-01-01). Received embargos have the effects of 733.º: the enforcement is suspended in the cases of its n.º 1. -/
def suspende868 (s : Suspensao733) : Bool :=
  s.caucao || s.assinaturaImpugnada || s.exigibilidadeOuLiquidacao || s.revelia696e

/-- For an act that only the debtor can perform, the creditor can ask only for the damage and the penalty. -/
theorem infungivel_so_dano (i s e : Bool) (p : PedidoFacto) (h : pedidoAdmissivel868 i false s e p = true) :
    p.prestacaoPorOutrem = false ∧ p.indemnizacaoMoratoria = false := by
  obtain ⟨a, b, c, d⟩ := p
  cases a <;> cases b <;> simp [pedidoAdmissivel868] at h ⊢

/-- Source: Lei 41/2013 [anexo] art. 874 n.ºs 1, 2 (vigor 1900-01-01). Title with no time for performance: the exequente proposes a time and asks the judge to fix it (and for the compulsory penalty); last day for the debtor both to speak on the time and to oppose the enforcement, 20 days from the citação. -/
def fimRespostaPrazo874 (C : Cal) (urg : Bool) (citacao dil : Nat) : Nat := cpcEnd C urg citacao (dil + 20)

/-- Source: Lei 41/2013 [anexo] art. 874 n.ºs 1, 2 (vigor 1900-01-01). Is the request under this article in order? The title fixes no time and the exequente states the one he finds sufficient. -/
def requerimento874 (prazoNoTitulo indicaPrazoSuficiente : Bool) : Bool := !prazoNoTitulo && indicaPrazoSuficiente

/-- Source: Lei 41/2013 [anexo] art. 875 n.ºs 1, 2 (vigor 1900-01-01). The debtor does not perform within the time fixed by the judge (`prazoFixado` = its last day): 868.º to 873.º apply from then on. -/
def seguem868a873 (prazoFixado : Nat) (cumpriuEm : Option Nat) (hoje : Nat) : Bool :=
  match cumpriuEm with
  | none => decide (prazoFixado < hoje)
  | some d => decide (prazoFixado < d) && decide (prazoFixado < hoje)

/-- Source: Lei 41/2013 [anexo] art. 875 n.º 2 (vigor 1900-01-01). The citação of 868.º is replaced by a notification, so no dilação is added; the executado may oppose only in the following 20 days. -/
def fimOposicao875 (C : Cal) (urg : Bool) (notificacao : Nat) : Nat := cpcEnd C urg notificacao 20

/-- Source: Lei 41/2013 [anexo] art. 875 n.º 2 (vigor 1900-01-01). Grounds then open: that the request for performance by another is unlawful, or a fact later than the citação of 874.º that is a lawful ground under 729.º and following. -/
def fundamento875 (pedidoPorOutremIlegal : Bool) (dataFacto citacao874 : Nat) (motivoLegitimo729 : Bool) : Bool :=
  pedidoPorOutremIlegal || (decide (citacao874 < dataFacto) && motivoLegitimo729)

/-- What the creditor may ask for on breach of a duty not to act. -/
inductive Pedido876 | pericia | demolicao | indemnizacao | sancaoCompulsoria
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 876 n.º 1 (vigor 1900-01-01). On breach: expert verification; a) demolition of the work, if one was made; b) compensation for the loss suffered; c) the compulsory penalty, already ordered or to be fixed in the enforcement. -/
def pedidoAdmissivel876 (violacao obraFeita prejuizo sancaoFixadaOuPedida : Bool) : Pedido876 → Bool
  | .pericia => violacao
  | .demolicao => violacao && obraFeita
  | .indemnizacao => violacao && prejuizo
  | .sancaoCompulsoria => violacao && sancaoFixadaOuPedida

/-- Source: Lei 41/2013 [anexo] art. 876 n.º 2 (vigor 1900-01-01). Last day for the executado to oppose by embargos: 20 days from the citação. -/
def fimOposicao876 (C : Cal) (urg : Bool) (citacao dil : Nat) : Nat := cpcEnd C urg citacao (dil + 20)

/-- Source: Lei 41/2013 [anexo] art. 876 n.º 2 (vigor 1900-01-01). Ground of opposition: one of 729.º and following or, against a request for demolition, that it causes the executado a loss considerably greater than that suffered by the exequente. -/
def fundamento876 (fundamento729ss demolicaoPedida prejuizoConsideravelmenteSuperior : Bool) : Bool :=
  fundamento729ss || (demolicaoPedida && prejuizoConsideravelmenteSuperior)

/-- Source: Lei 41/2013 [anexo] art. 876 n.º 3 (vigor 1900-01-01). The expert who finds a breach must at once state the probable cost of the demolition, if it was asked for. -/
def peritoIndicaCusto (violacaoVerificada demolicaoPedida : Bool) : Bool := violacaoVerificada && demolicaoPedida

/-- Source: Lei 41/2013 [anexo] art. 876 n.º 4 (vigor 1900-01-01). Is the enforcement suspended? Opposition based on the disproportionate loss from demolition suspends it once the expert report is done, even without caução; any other opposition only in the cases of 733.º n.º 1. -/
def suspende876 (oposicaoPorDesproporcao periciaFeita : Bool) (s : Suspensao733) : Bool :=
  (oposicaoPorDesproporcao && periciaFeita) || suspende868 s

end Law.Acts.Lei_41_2013.P003
