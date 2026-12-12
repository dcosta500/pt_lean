import Law.Common
import Law.Prazos.Counting
import Law.Trabalho.Coletivo
import Law.Trabalho.Contraordenacoes

/-!
# Código do Trabalho (Lei 7/2009, annex): dismissal for misconduct, abandonment, unions, collective agreements

## Articles formalized
* Dismissal for misconduct: 352 (prior inquiry), 354 (preventive suspension), 355 (reply), 356 (evidence
  and opinions), 357 (decision, lapse, effects), 358 (micro-enterprises). 403 (abandonment).
* Collective bodies: 429 (restructuring), 444 (membership), 449 (change of statutes), 462 (union
  delegates), 473 (public consultation of labour legislation), 479 (equality control).
* Collective agreements: 482 (concurrence), 485 (recent agreements), 487 (reply to a proposal), 490, 491
  (signatories), 494 (deposit), 496 (affiliation), 497 (choice by a non-union worker), 498 (transfer of
  undertaking), 498-A (outsourcing), 516 (extension order).

## Modelling choices and readings
* Days are `Date.toDays` numbers and `C : Cal` is any holiday calendar (`Law.Prazos`). Periods in plain
  days follow CC art. 279.º (`ccEnd`); "dias úteis" are Monday to Friday, not holidays (`addC C.biz`).
* Periods of the labour administration (449, 479, 490, 494) may follow the CC or the CPA (working days);
  the Code does not say. They take the rule as an argument (`Regime`). Art. 516 n.º 4 calls the CPA.
  The public prosecutor's 15 days end in an act in court: `ccEndJuizo`.
* Facts left to judgment (inconvenient presence, diligent inquiry, urgency, ...) are `Bool` fields.
* Art. 352: whether the interrupted period runs again from the start of the inquiry (CC art. 326.º n.º 1) or
  only from its conclusion is left open (`Efeito`).
* Art. 355: once the worker has replied, the employer need not wait for the rest of the 10 working days.
* Arts. 357 n.º 2 and 358 n.º 3 b): "última diligência" is an act of evidence taken after the charge
  (`none` if there was none). Art. 358 n.º 4: lapse at the end of either period, as written.
* Art. 482 n.º 2 "por maioria": more than half of the workers concerned.
* Art. 487 n.º 4: whether a complete reply that refuses without a counterproposal opens conciliation ("falta
  de resposta ou de contraproposta") is left open (`LeituraConciliacao`).
* Art. 498 n.º 1: "se entretanto outro ... passar a aplicar-se" is an instrument that starts to apply from the
  transfer on; one that already bound the acquirer does not set the rule aside.
* Art. 496 n.º 4: "durante um ano" runs from the day of leaving.
* Art. 497 n.º 3: the 15 months run from the choice.

## Findings
* `responder_sem_diligencias_sem_prazo`: arts. 357 n.º 2 and 358 n.º 3 start the 30 days for the decision
  (and the lapse) at the last act of evidence or, in a micro-enterprise, at the end of the time to reply
  when there was no reply. If the worker replied and no evidence was taken, no period starts. Only the
  one-year limit of art. 329.º n.º 3 remains. Depends on not treating the reply itself as a "diligência".
* `renovacao_automatica_sempre_recente`: art. 485 n.º 3 counts as "recentemente celebrada ou revista" an
  agreement "renovada" within three years. An agreement without a term renews itself every year (art.
  499.º n.º 2), so it is always "recent", however old. Depends on "renovada" including that renewal.
* `piso_desce_depois_de_60_dias`: under art. 498-A n.º 3 the outsourced provider may claim the pay practised
  for equal work only "antes disso", that is in the first 60 days; afterwards only the collective
  instrument applies, so the guaranteed pay can fall. Depends on the literal reading of "antes disso".

## Observations (not claimed as errors)
* `efeito_duradouro_em_tempo`, `inquerito_curto_em_tempo`, `efeito_instantaneo_fora_de_tempo`: art. 352.
* `leituras444n2`: "não passe a exercer outra ... ou não perca a condição" read as written keeps a member
  who fails only one of the two conditions.
* `leituras487n4`: the readings of 487 n.º 4 differ only for a reply that refuses without a counterproposal.
* `supletivo_sem_resposta`: art. 482 n.º 3 b) gives no answer when both instruments of the same date, or
  neither, regulate the main activity.
* `deposito_tacito_sem_requisitos`: silence deposits an agreement that fails every requirement of 494 n.º 4.
* `aderente_durante_negociacao`: who joins while negotiations run is outside the words of 496 n.º 3, but is
  bound under n.º 1.
* `alinea_a_contida_em_b`: in art. 479 n.º 4, a) never gives a court other than the one b) would give.

## Left out
* 355 n.º 1 and 357 n.º 4 as to the weighing of evidence and proportionality; 485 n.ºs 1 and 2 (policy duties);
  494 n.º 3 (format, set by order); 449 n.º 1 only as the dates of art. 447.º n.ºs 4 to 6.
* Precedence of sector over occupational instruments (art. 481.º) comes before 482 and is not applied here.
-/

namespace Law.Acts.Lei_7_2009.P005
open Law Law.Date Law.Prazos
open Law.Trabalho.Contraordenacoes (Grav)

/-! ## Common pieces -/

/-- Rule for counting a period in days addressed to or by the labour administration. -/
inductive Regime
  /-- running days, CC art. 279.º -/
  | civil
  /-- working days, CPA art. 87.º -/
  | administrativo
  deriving DecidableEq, Repr

/-- Last day of a period of `n` days counted from the event on day `s`. -/
def fim (C : Cal) : Regime → Nat → Nat → Nat
  | .civil, s, n => ccEnd C s n
  | .administrativo, s, n => cpaEnd C false s n

/-- Last day of a period of `k` months counted from the date `t`. -/
def fimMeses (C : Cal) (t : Date) (k : Nat) : Nat := roll (ccOpen C) (addMonths t k).toDays

/-- The earlier of two dates. -/
def minData (a b : Date) : Date := if a ≤ b then a else b

/-- The later of two dates. -/
def maxData (a b : Date) : Date := if a ≤ b then b else a

/-- "grave, ou muito grave no caso de representante sindical". -/
def gravidade (representanteSindical : Bool) : Grav := if representanteSindical then .mg else .grave

/-- Counting by the CC never ends after counting by the CPA, whatever the calendar. -/
theorem civil_nao_depois_do_administrativo (C : Cal) (s n : Nat) :
    fim C .civil s n ≤ fim C .administrativo s n := by
  simp only [fim, ccEnd, cpaEnd, Bool.false_eq_true, ↓reduceIte]
  have h1 : s + ccEff n ≤ addC C.biz s n := by
    have := addC_ge C.biz s n
    unfold ccEff; split <;> (try split) <;> omega
  refine Nat.le_trans (roll_mono _ h1) (roll_sub _ _ ?_ _)
  intro z hz
  simp only [Cal.opn, Cal.biz, ccOpen, isSun, Bool.and_eq_true, decide_eq_true_eq] at hz ⊢
  have h6 : wd z ≠ 6 := by omega
  have h7 : C.hol z = false := by simpa using hz.1.2
  simp [h6, h7]

/-! ## Art. 352.º: prior inquiry -/

structure Inquerito where
  /-- needed to give grounds to the charge (nota de culpa) -/
  necessario : Bool
  /-- day on which irregular conduct was suspected -/
  suspeita : Nat
  inicio : Nat
  conclusao : Nat
  diligente : Bool
  /-- day on which the charge was notified to the worker, if it was -/
  notaDeCulpa : Option Nat

/-- Source: Lei 7/2009 [anexo] art. 352 (vigor 1900-01-01). The start of the inquiry interrupts the periods of art. 329.º n.ºs 1 and 2.

All conditions are cumulative; if one fails nothing is interrupted. -/
def interrompe352 (C : Cal) (i : Inquerito) : Bool :=
  i.necessario && decide (i.suspeita ≤ i.inicio) && decide (i.inicio ≤ ccEnd C i.suspeita 30) &&
    i.diligente &&
    match i.notaDeCulpa with
    | some n => decide (n ≤ ccEnd C i.conclusao 30)
    | none => false

/-- From when the interrupted period runs again. -/
inductive Efeito
  /-- at once, from the start of the inquiry (CC art. 326.º n.º 1) -/
  | instantaneo
  /-- only from the conclusion of the inquiry -/
  | duradouro
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 352 (vigor 1900-01-01). Last day of a period of art. 329.º n.ºs 1 or 2 that started on
day `origem`, taking the inquiry into account.

`termo d` is the last day of the period when it runs from day `d` (one year or the criminal period in n.º 1,
60 days in n.º 2). An inquiry started before the period, or after it ended, interrupts nothing. -/
def termoComInquerito (C : Cal) (e : Efeito) (termo : Nat → Nat) (origem : Nat) (i : Inquerito) : Nat :=
  if interrompe352 C i && decide (origem ≤ i.inicio) && decide (i.inicio ≤ termo origem) then
    termo (match e with | .instantaneo => i.inicio | .duradouro => i.conclusao)
  else termo origem

/-- If the period runs again only from the conclusion, a charge that meets art. 352.º is always within the
60 days of art. 329.º n.º 2. -/
theorem efeito_duradouro_em_tempo (C : Cal) (i : Inquerito) (o n : Nat) (hn : i.notaDeCulpa = some n)
    (h : interrompe352 C i = true) (h1 : o ≤ i.inicio) (h2 : i.inicio ≤ ccEnd C o 60) :
    n ≤ termoComInquerito C .duradouro (ccEnd C · 60) o i := by
  have h3 : n ≤ ccEnd C i.conclusao 30 := by
    simp [interrompe352, hn] at h; exact h.2
  simp only [termoComInquerito, h, h1, h2, decide_true, Bool.and_true, ↓reduceIte]
  exact Nat.le_trans h3 (ccEnd_mono C _ (by decide))

/-- If it runs again at once, the same holds when the inquiry lasts no more than 30 days. -/
theorem inquerito_curto_em_tempo (C : Cal) (i : Inquerito) (o n : Nat) (hn : i.notaDeCulpa = some n)
    (h : interrompe352 C i = true) (h1 : o ≤ i.inicio) (h2 : i.inicio ≤ ccEnd C o 60)
    (h30 : i.conclusao ≤ i.inicio + 30) :
    n ≤ termoComInquerito C .instantaneo (ccEnd C · 60) o i := by
  have h3 : n ≤ ccEnd C i.conclusao 30 := by
    simp [interrompe352, hn] at h; exact h.2
  simp only [termoComInquerito, h, h1, h2, decide_true, Bool.and_true, ↓reduceIte]
  refine Nat.le_trans h3 (roll_mono _ ?_)
  simp [ccEff]; omega

/-- With a longer inquiry it may fail: suspicion, knowledge and start on 2 March 2026, conclusion on 20 April,
charge on 15 May. Art. 352.º is respected, but 60 days from the start ended on 2 May. -/
theorem efeito_instantaneo_fora_de_tempo :
    let d := fun m x => toDays ⟨2026, m, x⟩
    let i : Inquerito := ⟨true, d 3 2, d 3 2, d 4 20, true, some (d 5 15)⟩
    interrompe352 pt i = true ∧
    termoComInquerito pt .instantaneo (ccEnd pt · 60) (d 3 2) i < d 5 15 ∧
    d 5 15 ≤ termoComInquerito pt .duradouro (ccEnd pt · 60) (d 3 2) i := by decide +kernel

/-! ## Art. 354.º: preventive suspension -/

structure Suspensao where
  inicio : Nat
  /-- day of notification of the charge; `none` when the 30 days went by without one -/
  notaDeCulpa : Option Nat
  presencaInconveniente : Bool
  mantemRetribuicao : Bool
  /-- written statement that there are signs of facts imputable to the worker and that the presence is inconvenient -/
  justificaIndiciosEInconveniencia : Bool
  /-- written statement that it was not yet possible to draw up the charge -/
  justificaNotaAindaImpossivel : Bool

/-- Source: Lei 7/2009 [anexo] art. 354 n.º 2 (vigor 2023-05-01). Conditions of a suspension decided before the charge:
in the 30 days before its notification, with the written justification. -/
def suspensaoAntecipadaRegular (s : Suspensao) : Bool :=
  s.justificaIndiciosEInconveniencia && s.justificaNotaAindaImpossivel &&
    match s.notaDeCulpa with
    | some n => decide (n ≤ s.inicio + 30)
    | none => false

/-- The suspension was decided before the charge was notified. -/
def antesDaNota (s : Suspensao) : Bool :=
  match s.notaDeCulpa with
  | some n => decide (s.inicio < n)
  | none => true

/-- Source: Lei 7/2009 [anexo] art. 354 n.ºs 1, 2 (vigor 2023-05-01). The employer may suspend the worker: the presence is inconvenient,
pay is kept, and, before the charge, the conditions of n.º 2 are met. -/
def suspensaoLicita (s : Suspensao) : Bool :=
  s.presencaInconveniente && s.mantemRetribuicao && (!antesDaNota s || suspensaoAntecipadaRegular s)

/-- Source: Lei 7/2009 [anexo] art. 354 n.º 3 (vigor 2023-05-01). Serious offence for breach of n.º 2 only. -/
def contraordenacao354 (s : Suspensao) : Option Grav :=
  if antesDaNota s && !suspensaoAntecipadaRegular s then some .grave else none

/-! ## Art. 355.º: reply to the charge -/

/-- Source: Lei 7/2009 [anexo] art. 355 n.º 1 (vigor 1900-01-01). Last day to consult the file and reply: 10 working days
after the charge is notified. -/
def fimResposta (C : Cal) (nota : Nat) : Nat := addC C.biz nota 10

/-- Source: Lei 7/2009 [anexo] art. 355 n.º 1 (vigor 1900-01-01). A reply is valid: in writing and in time. -/
def respostaValida (C : Cal) (nota dia : Nat) (porEscrito : Bool) : Bool :=
  porEscrito && decide (dia ≤ fimResposta C nota)

/-- Source: Lei 7/2009 [anexo] art. 355 n.º 2 (vigor 1900-01-01). Offence for dismissing without respecting the right to consult the file and reply.

`resposta` is the day of a valid reply; without one the employer must wait for the end of the period. -/
def contraordenacao355 (C : Cal) (nota decisao : Nat) (processoFacultado : Bool) (resposta : Option Nat)
    (representanteSindical : Bool) : Option Grav :=
  let respeitado := processoFacultado &&
    (decide (fimResposta C nota < decisao) ||
      match resposta with | some r => decide (r ≤ decisao) | none => false)
  if respeitado then none else some (gravidade representanteSindical)

/-! ## Art. 356.º: evidence and opinions -/

/-- A witness as far as the duty to hear is concerned. -/
structure Testemunha where
  /-- the worker secured the attendance (n.º 4) -/
  compareceu : Bool
  /-- witnesses already heard on the same fact of the charge -/
  ouvidasSobreOFacto : Nat
  /-- witnesses already heard in all -/
  ouvidasNoTotal : Nat

/-- An act of evidence requested in the reply. -/
structure Diligencia where
  realizada : Bool
  /-- the employer considers it patently dilatory or irrelevant -/
  dilatoriaOuImpertinente : Bool
  /-- and says so in writing, with reasons -/
  alegadoFundamentadamente : Bool
  /-- `some` when the act is the hearing of a witness -/
  testemunha : Option Testemunha

/-- Source: Lei 7/2009 [anexo] art. 356 n.º 3 (vigor 2012-08-01). A further witness need not be heard: three were heard on
the fact, or 10 in all. -/
def limiteTestemunhasAtingido (t : Testemunha) : Bool :=
  decide (3 ≤ t.ouvidasSobreOFacto) || decide (10 ≤ t.ouvidasNoTotal)

/-- Source: Lei 7/2009 [anexo] art. 356 n.ºs 1, 3, 4 (vigor 2012-08-01). The employer complied as to one requested act. -/
def diligenciaCumprida (d : Diligencia) : Bool :=
  d.realizada || (d.dilatoriaOuImpertinente && d.alegadoFundamentadamente) ||
    match d.testemunha with
    | some t => !t.compareceu || limiteTestemunhasAtingido t
    | none => false

/-- Source: Lei 7/2009 [anexo] art. 356 n.º 3 (vigor 2012-08-01). Most witnesses the employer must hear for a charge with `factos` facts. -/
def maxTestemunhas (factos : Nat) : Nat := min (3 * factos) 10

/-- From four facts on, the worker can no longer have three witnesses heard on each. -/
theorem tres_por_facto_so_ate_tres_factos (f : Nat) : maxTestemunhas f < 3 * f ↔ 4 ≤ f := by
  unfold maxTestemunhas; omega

/-- Bodies that receive the whole file. -/
inductive Destinatario
  | comissaoDeTrabalhadores
  /-- union of a worker who is a union representative -/
  | associacaoDoRepresentante
  /-- union named by the worker under n.º 6 -/
  | associacaoIndicada
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 356 n.º 6 (vigor 2012-08-01). The worker named a union in time: within three working days after receiving the charge. -/
def indicacaoEficaz (C : Cal) (nota : Nat) (indicacao : Option Nat) : Bool :=
  match indicacao with
  | some d => decide (d ≤ addC C.biz nota 3)
  | none => false

/-- Source: Lei 7/2009 [anexo] art. 356 n.ºs 5, 6 (vigor 2012-08-01). Who must receive a copy of the file after the evidence is taken. -/
def destinatarios (C : Cal) (nota : Nat) (haComissao representanteSindical : Bool) (indicacao : Option Nat) :
    List Destinatario :=
  (if indicacaoEficaz C nota indicacao then [.associacaoIndicada]
    else if haComissao then [.comissaoDeTrabalhadores] else []) ++
  (if representanteSindical then [.associacaoDoRepresentante] else [])

/-- Source: Lei 7/2009 [anexo] art. 356 n.º 5 (vigor 2012-08-01). Last day to add the opinion: five working days after the copy. -/
def fimParecer (C : Cal) (copia : Nat) : Nat := addC C.biz copia 5

/-- Source: Lei 7/2009 [anexo] art. 356 n.º 7 (vigor 2012-08-01). Offence for dismissing in breach of n.ºs 1, 5 and 6.

`copias` are the bodies that received the whole file; `aguardouPareceres`: each opinion came or its term ended. -/
def contraordenacao356 (pedidas : List Diligencia) (devidas copias : List Destinatario)
    (aguardouPareceres representanteSindical : Bool) : Option Grav :=
  if pedidas.all diligenciaCumprida && devidas.all copias.contains && aguardouPareceres then none
  else some (gravidade representanteSindical)

/-! ## Art. 357.º: decision -/

/-- Opinion asked from one body: day of the copy and day on which the opinion came, if it did. -/
structure Parecer where
  copia : Nat
  recebido : Option Nat

/-- Day on which the wait for one opinion ends: its receipt or the end of its term, whichever is first. -/
def fimEspera (C : Cal) (p : Parecer) : Nat :=
  match p.recebido with
  | some r => min r (fimParecer C p.copia)
  | none => fimParecer C p.copia

structure Instrucao where
  haComissao : Bool
  representanteSindical : Bool
  /-- day of the last act of evidence, `none` if none was taken -/
  ultimaDiligencia : Option Nat
  pareceres : List Parecer

/-- Source: Lei 7/2009 [anexo] art. 357 n.ºs 1, 2 (vigor 2012-08-01). Day from which the 30 days for the decision run; `none` if nothing started them.

With a workers' committee or a union representative: when all opinions came or their terms ended. Otherwise:
the last act of evidence, even if the worker named a union under art. 356.º n.º 6. -/
def inicioPrazoDecisao (C : Cal) (i : Instrucao) : Option Nat :=
  if !i.haComissao && !i.representanteSindical then i.ultimaDiligencia
  else match i.pareceres with
    | [] => none
    | ps => some (ps.foldr (fun p m => max (fimEspera C p) m) 0)

/-- Source: Lei 7/2009 [anexo] art. 357 n.º 1 (vigor 2012-08-01). The right to apply the sanction has lapsed: the decision came
after the 30 days. -/
def caducou357 (C : Cal) (i : Instrucao) (decisao : Nat) : Bool :=
  match inicioPrazoDecisao C i with
  | some s => decide (ccEnd C s 30 < decisao)
  | none => false

/-- A fact relied on in the decision. -/
structure Facto where
  naNotaDeCulpa : Bool
  naRespostaDoTrabalhador : Bool
  atenuaResponsabilidade : Bool

/-- Source: Lei 7/2009 [anexo] art. 357 n.º 4 (vigor 2012-08-01). Facts outside the charge and the reply may be used only if they mitigate. -/
def factoInvocavel (f : Facto) : Bool :=
  f.naNotaDeCulpa || f.naRespostaDoTrabalhador || f.atenuaResponsabilidade

/-- Those to whom the decision is sent. -/
inductive DestinatarioDecisao
  | trabalhador
  | comissaoDeTrabalhadores
  | associacaoSindical
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 357 n.º 6 (vigor 2012-08-01). Recipients of the copy or transcript of the decision: the union takes the place
of the committee for a union representative or when the worker named a union (356.º n.º 6). -/
def destinatariosDecisao (haComissao representanteSindical indicouAssociacao : Bool) :
    List DestinatarioDecisao :=
  .trabalhador ::
    (if representanteSindical || indicouAssociacao then [.associacaoSindical]
      else if haComissao then [.comissaoDeTrabalhadores] else [])

/-- Earlier of two possible days. -/
def minDia : Option Nat → Option Nat → Option Nat
  | some a, some b => some (min a b)
  | some a, none => some a
  | none, b => b

/-- Source: Lei 7/2009 [anexo] art. 357 n.º 7 (vigor 2012-08-01). Day on which the contract ends: the decision reached the worker, or became known,
or would have been received in good time but for the worker's fault alone. `none`: not yet. -/
def cessacao357 (chegou conhecida naoRecebidaPorCulpa : Option Nat) : Option Nat :=
  minDia chegou (minDia conhecida naoRecebidaPorCulpa)

/-- Source: Lei 7/2009 [anexo] art. 357 n.ºs 5, 8 (vigor 2012-08-01). Offence for dismissing in breach of n.ºs 1, 2 and 5 to 7 (not of n.º 4).

`cessouAntes`: the contract was treated as ended before the day of n.º 7. -/
def contraordenacao357 (C : Cal) (i : Instrucao) (decisao : Nat) (fundamentada porEscrito : Bool)
    (indicouAssociacao : Bool) (comunicadaA : List DestinatarioDecisao) (cessouAntes : Bool) : Option Grav :=
  if !caducou357 C i decisao && fundamentada && porEscrito && !cessouAntes &&
      (destinatariosDecisao i.haComissao i.representanteSindical indicouAssociacao).all comunicadaA.contains
  then none else some (gravidade i.representanteSindical)

/-! ## Art. 358.º: micro-enterprises -/

/-- Steps from which a micro-enterprise may be released. -/
inductive Formalidade
  /-- copies of the charge to the committee and the union -/
  | art353n2
  /-- copy of the file for opinion -/
  | art356n5
  /-- 30 days from the opinions -/
  | art357n1
  /-- 30 days from the last act of evidence -/
  | art357n2
  /-- decision sent to the committee or union -/
  | art357n6
  /-- any other step of arts. 353.º to 357.º -/
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 358 n.º 1 (vigor 2012-08-01). The simplified procedure applies: fewer than 10 workers (art. 100.º n.º 1 a))
and the worker is neither a member of a workers' committee nor a union representative. -/
def procedimentoSimplificado (trabalhadores : Nat) (membroDeComissao representanteSindical : Bool) : Bool :=
  Law.Trabalho.Coletivo.micro trabalhadores && !membroDeComissao && !representanteSindical

/-- Source: Lei 7/2009 [anexo] art. 358 n.º 1 (vigor 2012-08-01). Which steps are still required. -/
def exigivel (simplificado : Bool) : Formalidade → Bool
  | .outra => true
  | _ => !simplificado

structure ProcessoMicro where
  /-- last day to reply to the charge -/
  termoResposta : Nat
  respondeu : Bool
  ultimaDiligencia : Option Nat

/-- Source: Lei 7/2009 [anexo] art. 358 n.º 3 (vigor 2012-08-01). Last days for the decision: a) 30 days from the end of the time to reply, if there was no reply;
b) 30 days from the last act of evidence. -/
def prazos358 (C : Cal) (p : ProcessoMicro) : List Nat :=
  (if p.respondeu then [] else [ccEnd C p.termoResposta 30]) ++
  (p.ultimaDiligencia.toList.map fun d => ccEnd C d 30)

/-- Source: Lei 7/2009 [anexo] art. 358 n.º 4 (vigor 2012-08-01). Lapse: no decision by the end of the period "em qualquer das alíneas". -/
def caducou358 (C : Cal) (p : ProcessoMicro) (decisao : Nat) : Bool :=
  (prazos358 C p).any fun l => decide (l < decisao)

/-- Source: Lei 7/2009 [anexo] art. 358 n.ºs 5, 6 (vigor 2012-08-01). Serious offence: decision out of time or not sent to the worker. -/
def contraordenacao358 (C : Cal) (p : ProcessoMicro) (decisao : Nat) (comunicadaAoTrabalhador : Bool) :
    Option Grav :=
  if caducou358 C p decisao || !comunicadaAoTrabalhador then some .grave else none

/-- **Finding.** When the worker replied and no evidence was taken, no period for the decision starts, either in a micro-enterprise
(358 n.º 3) or where there is no committee and no union representative (357 n.º 2): the right never lapses under these articles. -/
theorem responder_sem_diligencias_sem_prazo (C : Cal) (decisao termoResposta : Nat) (ps : List Parecer) :
    caducou358 C ⟨termoResposta, true, none⟩ decisao = false ∧
    caducou357 C ⟨false, false, none, ps⟩ decisao = false := by
  constructor <;> rfl

/-- In a micro-enterprise this is the only case without a limit. -/
theorem sem_prazo_358_iff (C : Cal) (p : ProcessoMicro) :
    prazos358 C p = [] ↔ p.respondeu = true ∧ p.ultimaDiligencia = none := by
  rcases p with ⟨t, r, u⟩
  cases r <;> cases u <;> simp [prazos358]

/-! ## Art. 403.º: abandonment -/

structure Ausencia where
  /-- last day worked before the absence -/
  ultimoDia : Nat
  /-- the day considered; the worker has been absent since `ultimoDia` without a break -/
  hoje : Nat
  /-- facts that in all probability show the intention not to return -/
  factosRevelamIntencao : Bool
  /-- day on which the employer was told the reason, if it was -/
  motivoInformado : Option Nat
  /-- the worker proved that force majeure prevented telling the employer -/
  provaForcaMaior : Bool

/-- Source: Lei 7/2009 [anexo] art. 403 n.º 2 (vigor 1900-01-01). Abandonment is presumed: at least 10 working days in a row without the employer being told the reason. -/
def presuncaoAbandono (C : Cal) (a : Ausencia) : Bool :=
  let decimo := addC C.biz a.ultimoDia 10
  decide (decimo ≤ a.hoje) &&
    match a.motivoInformado with
    | some d => decide (decimo < d)
    | none => true

/-- Source: Lei 7/2009 [anexo] art. 403 n.ºs 1, 2, 4 (vigor 1900-01-01). There is abandonment: absence with revealing facts, or the presumption, unless rebutted. -/
def abandono (C : Cal) (a : Ausencia) : Bool :=
  decide (a.ultimoDia < a.hoje) &&
    (a.factosRevelamIntencao || (presuncaoAbandono C a && !a.provaForcaMaior))

/-- Source: Lei 7/2009 [anexo] art. 403 n.º 3 (vigor 1900-01-01). The employer may rely on the abandonment as termination by the worker only after stating the facts
by registered letter with acknowledgment of receipt to the last known address. -/
def denunciaPorAbandono (C : Cal) (a : Ausencia) (comunicouFactos registadaComAviso ultimaMorada : Bool) : Bool :=
  abandono C a && comunicouFactos && registadaComAviso && ultimaMorada

/-- Source: Lei 7/2009 [anexo] art. 403 n.º 5 (vigor 1900-01-01). Indemnity owed to the employer under art. 401.º, in thirtieths of a cent.

`avisoDias` is the notice due under art. 400.º, all of it missing; `retribuicaoMensal` is base pay and seniority
payments; `danos` are other proven losses. Nothing is owed by a victim of domestic violence (401.º n.º 2). -/
def indemnizacaoAbandono (vitimaViolenciaDomestica : Bool) (avisoDias : Nat) (retribuicaoMensal danos : Cents) : Int :=
  if vitimaViolenciaDomestica then 0 else avisoDias * retribuicaoMensal + 30 * danos

/-! ## Art. 429.º: restructuring -/

inductive Titular
  | comissaoDeTrabalhadores
  | comissaoCoordenadora
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 429 n.º 1 (vigor 1900-01-01). Who exercises the right: the coordinating committee when most of the companies whose committees it
coordinates are restructured. -/
def titular429 (reestruturadas coordenadas : Nat) : Titular :=
  if coordenadas < 2 * reestruturadas then .comissaoCoordenadora else .comissaoDeTrabalhadores

/-- Source: Lei 7/2009 [anexo] art. 429 n.º 2 (vigor 1900-01-01). Rights in a restructuring, one per item a) to d); b) has two parts. -/
inductive Direito429
  /-- a) prior information and consultation on the drafts of the plans -/
  | informacaoEConsultaPrevias
  /-- b) information on the final text -/
  | informacaoFinal
  /-- b) statement of views before approval -/
  | pronunciaAntesDaAprovacao
  /-- c) meetings with the bodies in charge of preparatory work -/
  | reunioes
  /-- d) suggestions, complaints and criticism to the company's bodies -/
  | sugestoes
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 429 n.º 3 (vigor 1900-01-01). Serious offence if the employer prevents the exercise of any of these rights. -/
def contraordenacao429 (impedidos : List Direito429) : Option Grav :=
  if impedidos.isEmpty then none else some .grave

/-! ## Art. 444.º: freedom of membership -/

/-- Source: Lei 7/2009 [anexo] art. 444 n.ºs 1, 5 (vigor 1900-01-01). A worker may join a union that represents the category in the area of activity, if not
already in another union for the same occupation or activity. -/
def podeInscreverSindicato (representaCategoria naArea filiadoNoutroMesmaProfissao : Bool) : Bool :=
  representaCategoria && naArea && !filiadoNoutroMesmaProfissao

/-- Source: Lei 7/2009 [anexo] art. 444 n.º 2 (vigor 1900-01-01). A worker who stopped the activity may stay a member: does not take up another that the union does not
represent, and is still a subordinate worker. Both conditions. -/
def podeManterFiliacao (exerceOutraNaoRepresentada perdeuCondicaoDeTrabalhador : Bool) : Bool :=
  !exerceOutraNaoRepresentada && !perdeuCondicaoDeTrabalhador

/-- The same n.º 2 with its "ou" read as written: one of the two conditions is enough. -/
def podeManterFiliacaoLiteral (exerceOutraNaoRepresentada perdeuCondicaoDeTrabalhador : Bool) : Bool :=
  !exerceOutraNaoRepresentada || !perdeuCondicaoDeTrabalhador

/-- The readings differ exactly when one condition fails and the other holds, as for a retired worker with no new activity. -/
theorem leituras444n2 (o p : Bool) :
    podeManterFiliacao o p ≠ podeManterFiliacaoLiteral o p ↔ o ≠ p := by
  cases o <;> cases p <;> decide

/-- Source: Lei 7/2009 [anexo] art. 444 n.ºs 3, 4 (vigor 1900-01-01). An employer, or a business owner without workers, may join an association that can represent it in its area. -/
def podeInscreverAssociacao (naArea podeRepresentar : Bool) : Bool := naArea && podeRepresentar

/-- Source: Lei 7/2009 [anexo] art. 444 n.º 4 (vigor 1900-01-01). A member without workers takes no part in decisions on labour relations. -/
def podeIntervir (empregaTrabalhadores decisaoSobreRelacoesDeTrabalho : Bool) : Bool :=
  empregaTrabalhadores || !decisaoSobreRelacoesDeTrabalho

/-- Source: Lei 7/2009 [anexo] art. 444 n.º 6 (vigor 1900-01-01). Leaving on day `efeito` is valid: written notice at least 30 days before. -/
def desfiliacaoValida (comunicacao efeito : Nat) (porEscrito : Bool) : Bool :=
  porEscrito && decide (comunicacao + 30 ≤ efeito)

/-! ## Art. 449.º: change of statutes -/

/-- What the service does with a change of statutes (447.º n.ºs 4 to 6, by reference). -/
structure Registo449 where
  rececao : Nat
  publicacao : Nat
  /-- the statutes contain provisions contrary to the law -/
  contrariaALei : Bool
  /-- day on which the association was told to correct them, if it was -/
  notificacao : Option Nat
  /-- day on which the association corrected them, if it did -/
  correcao : Option Nat
  /-- day on which the documents went to the public prosecutor -/
  remessa : Nat

/-- Source: Lei 7/2009 [anexo] art. 449 n.º 1 (vigor 2023-05-01). The service kept the periods of art. 447.º: publication within 30 days of reception; documents
to the prosecutor within eight days of publication; if contrary to the law, within those eight days it gives the association 180 days to
correct the statutes, and the documents are sent only once they were corrected or that time is over (no last day is set for this case). -/
def prazosDoRegistoCumpridos (C : Cal) (r : Regime) (x : Registo449) : Bool :=
  decide (x.publicacao ≤ fim C r x.rececao 30) &&
    (if x.contrariaALei then
      match x.notificacao with
      | some n => decide (n ≤ fim C r x.publicacao 8) &&
          (decide (fim C r n 180 < x.remessa) ||
            match x.correcao with | some c => decide (c ≤ x.remessa) | none => false)
      | none => false
    else decide (x.remessa ≤ fim C r x.publicacao 8))

/-- Source: Lei 7/2009 [anexo] art. 449 n.º 2 (vigor 2023-05-01). If the changes are contrary to the law, last day for the prosecutor to ask the court to declare them void:
15 days from receiving the documents of 447.º n.º 4 b). `none`: no action. -/
def fimAcaoNulidade (C : Cal) (desconforme : Bool) (rececaoPeloMP : Nat) : Option Nat :=
  if desconforme then some (ccEndJuizo C rececaoPeloMP 15) else none

inductive Norma
  | anterior
  | alterada
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 449 n.º 3 (vigor 2023-05-01). The earlier rule stays in force when the change is contrary to the law. -/
def normaEmVigor (desconforme : Bool) : Norma := if desconforme then .anterior else .alterada

/-- Source: Lei 7/2009 [anexo] art. 449 n.º 4 (vigor 2023-05-01). The service must have a notice published at once in the BTE. -/
def devePublicarAviso (normaDeclaradaNula : Bool) : Bool := normaDeclaradaNula

/-- Source: Lei 7/2009 [anexo] art. 449 n.º 5 (vigor 2023-05-01). Day from which the changes bind third parties: publication in the BTE or, failing that, 30 days after registration. -/
def efeitoPeranteTerceiros (registo : Nat) (publicacao : Option Nat) : Nat :=
  match publicacao with
  | some p => min p (registo + 30)
  | none => registo + 30

/-! ## Art. 462.º: union delegates -/

/-- Source: Lei 7/2009 [anexo] art. 462 n.º 1 (vigor 1900-01-01). Election or removal is valid: as the statutes say, by direct and secret vote. -/
def votacaoDelegadoValida (conformeEstatutos direto secreto : Bool) : Bool :=
  conformeEstatutos && direto && secreto

/-- Source: Lei 7/2009 [anexo] art. 462 n.º 2 (vigor 1900-01-01). The term of office may run from `inicio` to `termo`: no more than four years. -/
def mandatoDelegadoValido (inicio termo : Date) : Bool := decide (termo ≤ addMonths inicio 48)

inductive Ambito
  | empresa
  | estabelecimento
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 462 n.º 3 (vigor 1900-01-01). A union committee (442.º n.º 1 g)): delegates of one and the same union, in a company or an establishment. -/
def podeComissaoSindical (_ : Ambito) (mesmoSindicato : Bool) : Bool := mesmoSindicato

/-- Source: Lei 7/2009 [anexo] art. 462 n.º 3 (vigor 1900-01-01). An inter-union committee (442.º n.º 1 h)): company level only; delegates of committees of unions in one confederation,
at least five, or all the union committees of the company. -/
def podeComissaoIntersindical (a : Ambito) (mesmaConfederacao : Bool) (delegados : Nat) (todasAsComissoes : Bool) :
    Bool :=
  a == .empresa && ((mesmaConfederacao && decide (5 ≤ delegados)) || todasAsComissoes)

/-- Events that the union must communicate. -/
inductive EventoDelegado
  | eleicao
  | destituicao
  | cessacao
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 462 n.ºs 4, 5 (vigor 1900-01-01). The union board told the employer in writing who is concerned (and who sits in a union or inter-union committee)
and had the notice posted in the place for union information. The same for every event. -/
def comunicacaoDelegadoRegular (_ : EventoDelegado) (porEscrito identificaDelegados identificaComissoes afixada : Bool) :
    Bool :=
  porEscrito && identificaDelegados && identificaComissoes && afixada

/-! ## Art. 473.º: public consultation of labour legislation -/

/-- Source: Lei 7/2009 [anexo] art. 473 n.ºs 1, 2 (vigor 1900-01-01). A period of `dias` is allowed: at least 30 days, or 20 exceptionally, for urgency
duly justified in the act that orders the publication. -/
def prazoApreciacaoValido (dias : Nat) (excecional urgenciaJustificadaNoAto : Bool) : Bool :=
  decide (30 ≤ dias) || (excecional && urgenciaJustificadaNoAto && decide (20 ≤ dias))

/-! ## Art. 479.º: equality and non-discrimination -/

/-- Kinds of collective instrument (art. 2.º). -/
inductive IRCT
  | contratoColetivo
  | acordoColetivo
  | acordoDeEmpresa
  | acordoDeAdesao
  | arbitragemVoluntaria
  | arbitragemObrigatoria
  | arbitragemNecessaria
  | portariaDeExtensao
  | portariaDeCondicoes
  deriving DecidableEq, Repr

/-- Negotiated instruments (art. 2.º n.º 2). -/
def IRCT.negocial : IRCT → Bool
  | .contratoColetivo | .acordoColetivo | .acordoDeEmpresa | .acordoDeAdesao | .arbitragemVoluntaria => true
  | _ => false

/-- Source: Lei 7/2009 [anexo] art. 479 n.º 1 (vigor 2012-08-01). Instruments whose legality is examined: negotiated ones and awards in compulsory or necessary arbitration. -/
def sujeitoAApreciacao (t : IRCT) : Bool :=
  t.negocial || t == .arbitragemObrigatoria || t == .arbitragemNecessaria

/-- Source: Lei 7/2009 [anexo] art. 479 n.º 1 (vigor 2012-08-01). Last day for the reasoned examination: 30 days from publication. -/
def fimApreciacao479 (C : Cal) (r : Regime) (t : IRCT) (publicacao : Nat) : Option Nat :=
  if sujeitoAApreciacao t then some (fim C r publicacao 30) else none

/-- Source: Lei 7/2009 [anexo] art. 479 n.ºs 2, 3 (vigor 2012-08-01). On day `hoje` the service must send its examination to the prosecutor: discriminatory provisions were found, the 60 days
given to the parties are over and the changes were not made in them.

`alteracao` is the day on which the necessary changes were made, if they were. -/
def deveEnviarAoMP (C : Cal) (r : Regime) (discriminatorias : Bool) (notificacaoDasPartes : Nat)
    (alteracao : Option Nat) (hoje : Nat) : Bool :=
  let termo := fim C r notificacaoDasPartes 60
  discriminatorias && decide (termo < hoje) &&
    match alteracao with
    | some a => decide (termo < a)
    | none => true

/-- Every entity has its seat in the area of court `c`. `sedes` lists the court of each signatory. -/
def todasNaArea (sedes : List Nat) (c : Nat) : Bool := !sedes.isEmpty && sedes.all (· == c)

/-- Court `c` has more seats than any other. -/
def maiorNumero (sedes : List Nat) (c : Nat) : Bool :=
  sedes.contains c && sedes.all fun d => d == c || decide (sedes.count d < sedes.count c)

/-- Source: Lei 7/2009 [anexo] art. 479 n.º 4 (vigor 2012-08-01). Court `c` has jurisdiction, in this order: a) seat of all the signatories; b) of the greatest number of them;
c) of any of them (that is, when there is a tie). -/
def competente479 (sedes : List Nat) (c : Nat) : Bool :=
  if sedes.any (todasNaArea sedes) then todasNaArea sedes c
  else if sedes.any (maiorNumero sedes) then maiorNumero sedes c
  else sedes.contains c

/-- A court that satisfies a) also satisfies b): a) could be dropped without changing the result. -/
theorem alinea_a_contida_em_b (sedes : List Nat) (c : Nat) (h : todasNaArea sedes c = true) :
    maiorNumero sedes c = true := by
  simp only [todasNaArea, Bool.and_eq_true, List.all_eq_true, beq_iff_eq] at h
  obtain ⟨hne, hall⟩ := h
  cases sedes with
  | nil => simp at hne
  | cons x xs =>
    have hx : x = c := hall x (by simp)
    simp only [maiorNumero, Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true, beq_iff_eq]
    exact ⟨by simp [hx], fun d hd => Or.inl (hall d hd)⟩

/-- There is always a competent court. -/
theorem ha_tribunal_competente (sedes : List Nat) (h : sedes ≠ []) : ∃ c, competente479 sedes c = true := by
  unfold competente479
  split
  · rename_i h1
    obtain ⟨c, _, hc⟩ := List.any_eq_true.1 h1
    exact ⟨c, hc⟩
  · split
    · rename_i h2
      obtain ⟨c, _, hc⟩ := List.any_eq_true.1 h2
      exact ⟨c, hc⟩
    · cases sedes with
      | nil => exact absurd rfl h
      | cons x xs => exact ⟨x, by simp⟩

/-- Source: Lei 7/2009 [anexo] art. 479 n.º 5 (vigor 2012-08-01). If the prosecutor finds an unlawful provision, last day to ask the court to declare it void: 15 days. -/
def fimAcao479 (C : Cal) (disposicaoIlegal : Bool) (constatacao : Nat) : Option Nat :=
  if disposicaoIlegal then some (ccEndJuizo C constatacao 15) else none

/-- Source: Lei 7/2009 [anexo] art. 479 n.º 6 (vigor 2012-08-01). The court sends the judgment to the service, for publication in the BTE, when it declares a provision void. -/
def remeteParaPublicacao (declaraNulidade : Bool) : Bool := declaraNulidade

/-! ## Art. 482.º: concurrence of negotiated instruments -/

inductive Lado
  | a
  | b
  deriving DecidableEq, Repr

def Lado.outro : Lado → Lado
  | .a => .b
  | .b => .a

structure Instrumento where
  tipo : IRCT
  publicacao : Nat
  entradaEmVigor : Nat
  regulaAtividadePrincipal : Bool

/-- Source: Lei 7/2009 [anexo] art. 482 n.º 1 (vigor 2012-08-01). Preference by kind: company agreement over collective agreement and contract; collective agreement over contract. -/
def preferencia482 (x y : IRCT) : Option Lado :=
  match x, y with
  | .acordoDeEmpresa, .acordoColetivo | .acordoDeEmpresa, .contratoColetivo
  | .acordoColetivo, .contratoColetivo => some .a
  | .acordoColetivo, .acordoDeEmpresa | .contratoColetivo, .acordoDeEmpresa
  | .contratoColetivo, .acordoColetivo => some .b
  | _, _ => none

/-- Choice made by the workers concerned. -/
structure Escolha482 where
  lado : Lado
  dia : Nat
  votosAFavor : Nat
  trabalhadoresAbrangidos : Nat

/-- Source: Lei 7/2009 [anexo] art. 482 n.º 2 (vigor 2012-08-01). Last day to choose: 30 days from the entry into force of the instrument published last (of the later one, if
published on the same day). -/
def fimEscolha482 (C : Cal) (x y : Instrumento) : Nat :=
  let v := if x.publicacao < y.publicacao then y.entradaEmVigor
    else if y.publicacao < x.publicacao then x.entradaEmVigor
    else max x.entradaEmVigor y.entradaEmVigor
  ccEnd C v 30

/-- Source: Lei 7/2009 [anexo] art. 482 n.º 2 (vigor 2012-08-01). The choice counts: made by a majority and in time. -/
def escolhaEficaz482 (C : Cal) (x y : Instrumento) (e : Escolha482) : Bool :=
  decide (e.trabalhadoresAbrangidos < 2 * e.votosAFavor) && decide (e.dia ≤ fimEscolha482 C x y)

/-- Source: Lei 7/2009 [anexo] art. 482 n.º 2 (vigor 2012-08-01). The choice must be communicated to the employer and to the labour inspectorate. -/
def escolhaComunicada482 (aoEmpregador aoServicoInspetivo : Bool) : Bool := aoEmpregador && aoServicoInspetivo

/-- Source: Lei 7/2009 [anexo] art. 482 n.º 3 (vigor 2012-08-01). Without a choice: the instrument published last; on the same date, the one that regulates the main activity of the company.
`none`: the text gives no answer. -/
def supletivo482 (x y : Instrumento) : Option Lado :=
  if x.publicacao < y.publicacao then some .b
  else if y.publicacao < x.publicacao then some .a
  else match x.regulaAtividadePrincipal, y.regulaAtividadePrincipal with
    | true, false => some .a
    | false, true => some .b
    | _, _ => none

/-- Source: Lei 7/2009 [anexo] art. 482 n.ºs 1, 2, 3, 5 (vigor 2012-08-01). Which of two concurrent negotiated instruments applies to a matter.

`clausula` is the side named for that matter by a clause of a negotiated instrument that sets n.º 1 aside (n.º 5). -/
def aplicavel482 (C : Cal) (x y : Instrumento) (clausula : Option Lado) (escolha : Option Escolha482) :
    Option Lado :=
  match preferencia482 x.tipo y.tipo with
  | some l => some (clausula.getD l)
  | none =>
    match escolha with
    | some e => if escolhaEficaz482 C x y e then some e.lado else supletivo482 x y
    | none => supletivo482 x y

/-- Source: Lei 7/2009 [anexo] art. 482 n.º 4 (vigor 2012-08-01). The workers' decision may be changed only after the chosen instrument ceased to be in force. -/
def escolhaRevogavel482 (fimVigencia hoje : Nat) : Bool := decide (fimVigencia < hoje)

/-- The result does not depend on the order in which the two instruments are named. -/
theorem preferencia482_simetrica (x y : IRCT) :
    preferencia482 y x = (preferencia482 x y).map Lado.outro := by
  cases x <;> cases y <;> rfl

/-- N.º 3 fails exactly for instruments of the same date when both, or neither, regulate the main activity. -/
theorem supletivo_sem_resposta (x y : Instrumento) :
    supletivo482 x y = none ↔
      x.publicacao = y.publicacao ∧ x.regulaAtividadePrincipal = y.regulaAtividadePrincipal := by
  unfold supletivo482
  split
  · simp; omega
  · split
    · simp; omega
    · have : x.publicacao = y.publicacao := by omega
      cases x.regulaAtividadePrincipal <;> cases y.regulaAtividadePrincipal <;> simp [this]

/-! ## Art. 485.º: recent agreements -/

/-- Source: Lei 7/2009 [anexo] art. 485 n.º 3 (vigor 2023-05-01). The agreement was signed or renewed within the last three years.

`renovacao` is the date of the last renewal, if any; `hoje` is the date at which support is assessed. -/
def recente485 (outorga : Date) (renovacao : Option Date) (hoje : Date) : Bool :=
  let dentro := fun d : Date => decide (d ≤ hoje) && decide (hoje ≤ addMonths d 36)
  dentro outorga || renovacao.any dentro

/-- Source: Lei 7/2009 [anexo] art. 485 n.ºs 2, 3 (vigor 2023-05-01). Companies to be favoured in access to public support, EU funds, public contracts and tax incentives. -/
def privilegiada485 (outorgante : Bool) (outorga : Date) (renovacao : Option Date) (hoje : Date) : Bool :=
  outorgante && recente485 outorga renovacao hoje

/-- Start of the `k`-th yearly period of an agreement without a term (art. 499.º n.º 2). -/
def renovacaoAnual (v : Date) (k : Nat) : Date := addMonths v (12 * k)

theorem daysInMonth_le (y m : Nat) : daysInMonth y m ≤ 31 := by
  unfold daysInMonth; split <;> (try split) <;> omega

theorem renovacaoAnual_eq (v : Date) (k : Nat) (h1 : 1 ≤ v.m) (h2 : v.m ≤ 12) :
    renovacaoAnual v k = ⟨v.y + k, v.m, min v.d (daysInMonth (v.y + k) v.m)⟩ := by
  have e1 : v.y + (v.m - 1 + 12 * k) / 12 = v.y + k := by omega
  have e2 : (v.m - 1 + 12 * k) % 12 + 1 = v.m := by omega
  simp only [renovacaoAnual, addMonths, e1, e2]

/-- **Finding.** An agreement without a term, in force since `v` and renewed every year by law (art. 499.º n.º 2), counts as recent
on every later date, however old it is and even if never revised. -/
theorem renovacao_automatica_sempre_recente (v outorga hoje : Date) (hv : v.valid = true) (h : v ≤ hoje) :
    ∃ k, recente485 outorga (some (renovacaoAnual v k)) hoje = true := by
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨m1, m2⟩, d1⟩, d2⟩ := hv
  have d31 := daysInMonth_le v.y v.m
  -- a date in the period that starts at the `k`-th renewal and ends in a later year is recent
  have key : ∀ k, renovacaoAnual v k ≤ hoje → hoje.key < (v.y + k + 2) * 10000 →
      recente485 outorga (some (renovacaoAnual v k)) hoje = true := by
    intro k hk hlt
    simp only [recente485, Option.any_some, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq]
    refine Or.inr ⟨hk, ?_⟩
    have h3 := renovacaoAnual_eq (renovacaoAnual v k) 3
    rw [renovacaoAnual_eq v k m1 m2] at h3 ⊢
    have h4 := h3 m1 m2
    simp only [renovacaoAnual] at h4
    show hoje.key ≤ (addMonths _ 36).key
    rw [h4]
    simp only [Date.key] at hlt ⊢
    omega
  have hle : v.key ≤ hoje.key := h
  -- last year whose renewal date is not after `hoje`
  have ex : ∀ n, hoje.key < (v.y + n + 2) * 10000 →
      ∃ k, recente485 outorga (some (renovacaoAnual v k)) hoje = true := by
    intro n
    induction n with
    | zero =>
      intro hn
      refine ⟨0, key 0 ?_ hn⟩
      rw [renovacaoAnual_eq v 0 m1 m2]
      show Date.key _ ≤ hoje.key
      simp only [Date.key, Nat.add_zero] at hle ⊢
      omega
    | succ n ih =>
      intro hn
      by_cases hc : renovacaoAnual v (n + 1) ≤ hoje
      · exact ⟨n + 1, key (n + 1) hc hn⟩
      · apply ih
        have hc' : ¬ (renovacaoAnual v (n + 1)).key ≤ hoje.key := hc
        rw [renovacaoAnual_eq v (n + 1) m1 m2] at hc'
        simp only [Date.key] at hc' ⊢
        omega
  exact ex hoje.key (by omega)

/-! ## Art. 487.º: reply to the proposal -/

inductive Posicao
  | aceita
  | recusa
  | contrapropoe
  deriving DecidableEq, Repr

structure Resposta487 where
  dia : Nat
  porEscrito : Bool
  fundamentada : Bool
  /-- position taken on each clause of the proposal, `none` if the reply is silent on it -/
  posicoes : List (Option Posicao)

/-- Source: Lei 7/2009 [anexo] art. 487 n.º 1 (vigor 1900-01-01). Days to reply: the agreed period if there is one; otherwise 30, or a longer period given by the proposer. -/
def diasResposta487 (convencionado indicadoPeloProponente : Option Nat) : Nat :=
  match convencionado with
  | some n => n
  | none => max 30 (indicadoPeloProponente.getD 30)

/-- Source: Lei 7/2009 [anexo] art. 487 n.º 2 (vigor 1900-01-01). The refusal to negotiate is lawful: proposal to revise an agreement less than six months in force, and the proposer told
within 10 working days. -/
def recusaLicita487 (C : Cal) (revisao : Bool) (inicioVigencia : Date) (rececao diaInformacao : Nat) : Bool :=
  revisao && decide (diaInformacao < (addMonths inicioVigencia 6).toDays) &&
    decide (diaInformacao ≤ addC C.biz rececao 10)

/-- Source: Lei 7/2009 [anexo] art. 487 n.ºs 1, 3 (vigor 1900-01-01). The reply is regular: in time, in writing, with reasons, and with a position on every clause. -/
def respostaRegular487 (C : Cal) (rececao dias : Nat) (r : Resposta487) : Bool :=
  decide (r.dia ≤ ccEnd C rececao dias) && r.porEscrito && r.fundamentada && r.posicoes.all Option.isSome

/-- On day `hoje` the period is over without a regular reply. -/
def faltaResposta487 (C : Cal) (rececao dias hoje : Nat) (r : Option Resposta487) : Bool :=
  decide (ccEnd C rececao dias < hoje) &&
    match r with
    | some x => !respostaRegular487 C rececao dias x
    | none => true

/-- The reply refuses some clause and puts forward nothing in exchange for any. -/
def recusaSemContraproposta (r : Resposta487) : Bool :=
  r.posicoes.contains (some .recusa) && !r.posicoes.contains (some .contrapropoe)

/-- How "falta de resposta ou de contraproposta" (n.º 4) is read. -/
inductive LeituraConciliacao
  /-- a complete reply, even one that only refuses, is enough to exclude the request -/
  | bastaResposta
  /-- the lack of a counterproposal to a refused proposal is a separate ground -/
  | exigeContraproposta
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 487 n.º 4 (vigor 1900-01-01). On day `hoje` the proposer may ask for conciliation: the period is over and there is no reply under n.ºs 1 and 3 or,
on the second reading, no counterproposal. -/
def podeRequererConciliacao (C : Cal) (l : LeituraConciliacao) (rececao dias hoje : Nat)
    (r : Option Resposta487) : Bool :=
  faltaResposta487 C rececao dias hoje r ||
    (l == .exigeContraproposta && decide (ccEnd C rececao dias < hoje) && r.any recusaSemContraproposta)

/-- The readings of n.º 4 differ exactly for a regular reply that refuses without a counterproposal. -/
theorem leituras487n4 (C : Cal) (rec dias hoje : Nat) (r : Resposta487) (h : ccEnd C rec dias < hoje) :
    podeRequererConciliacao C .exigeContraproposta rec dias hoje (some r) ≠
      podeRequererConciliacao C .bastaResposta rec dias hoje (some r) ↔
    respostaRegular487 C rec dias r = true ∧ recusaSemContraproposta r = true := by
  simp only [podeRequererConciliacao, faltaResposta487, h, decide_true, Bool.true_and, Option.any_some]
  cases respostaRegular487 C rec dias r <;> cases recusaSemContraproposta r <;> decide

/-- Source: Lei 7/2009 [anexo] art. 487 n.º 5 (vigor 1900-01-01). Serious offence for breach of n.ºs 1 or 3, once the period is over, unless the refusal to negotiate was lawful (n.º 2). -/
def contraordenacao487 (C : Cal) (rececao dias hoje : Nat) (r : Option Resposta487) (recusaLicita : Bool) :
    Option Grav :=
  if !recusaLicita && faltaResposta487 C rececao dias hoje r then some .grave else none

/-! ## Art. 490.º: support by the administration -/

/-- Source: Lei 7/2009 [anexo] art. 490 n.º 1 (vigor 1900-01-01). The ministries must give the information: necessary, held by them and asked for by the parties. -/
def deveFornecerInformacao (necessaria dispoe solicitada : Bool) : Bool := necessaria && dispoe && solicitada

/-- Source: Lei 7/2009 [anexo] art. 490 n.º 2 (vigor 1900-01-01). The proposal or reply was sent to the labour ministry as required: with its reasons, within 15 days of being presented. -/
def envioAoMinisterioRegular (C : Cal) (r : Regime) (apresentacao envio : Nat) (comFundamentacao : Bool) : Bool :=
  comFundamentacao && decide (envio ≤ fim C r apresentacao 15)

/-! ## Art. 491.º: signatories -/

/-- Person who signs for one of the parties. -/
inductive Signatario
  /-- a) member of the board of a union or employers' association -/
  | direcaoDeAssociacao (poderesParaContratar : Bool)
  /-- b) manager or director of a company -/
  | gerenteOuAdministrador (poderesParaContratar : Bool)
  /-- c) member of the management board of a State company -/
  | conselhoDeGerencia (setorEmpresarialDoEstado poderesParaContratar : Bool)
  /-- d) holder of a mandate from an association (under its statutes) or an employer -/
  | mandatario (mandatoEscrito poderesParaContratar conformeEstatutosOuDeEmpregador : Bool)
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 491 n.ºs 1, 2 (vigor 2012-08-01). The person may sign the agreement as representative. -/
def representa491 : Signatario → Bool
  | .direcaoDeAssociacao p => p
  | .gerenteOuAdministrador p => p
  | .conselhoDeGerencia e p => e && p
  | .mandatario m p e => m && p && e
  | .outro => false

/-- Source: Lei 7/2009 [anexo] art. 491 n.º 3 (vigor 2012-08-01). A union may empower the workers' representative body to bargain with a company of at least 150 workers, for its own members only. -/
def estruturaPodeContratar (trabalhadores : Nat) (poderesConferidosPeloSindicato trabalhadorAssociado : Bool) : Bool :=
  poderesConferidosPeloSindicato && trabalhadorAssociado && decide (150 ≤ trabalhadores)

/-- Source: Lei 7/2009 [anexo] art. 491 n.º 4 (vigor 2012-08-01). The withdrawal of the mandate is effective: communicated to the other party in writing, no later than the signature. -/
def revogacaoMandatoEficaz (comunicacao : Option Nat) (porEscrito : Bool) (assinatura : Nat) : Bool :=
  porEscrito && match comunicacao with
    | some c => decide (c ≤ assinatura)
    | none => false

/-! ## Art. 494.º: deposit -/

/-- Agreement handed in for deposit. -/
structure PedidoDeposito where
  rececao : Nat
  capacidadeDosCelebrantes : Bool
  /-- someone signed under a written mandate (491.º n.º 2 d)) -/
  assinadaPorMandatario : Bool
  titulosDeRepresentacao : Bool
  /-- contains what art. 492.º n.º 1 requires -/
  indicacoes492 : Bool
  /-- partial revisions in a row since the last full text, this one included -/
  revisoesParciaisConsecutivas : Nat
  textoConsolidadoAssinado : Bool
  convencaoEmFormatoEletronico : Bool
  consolidadoEmFormatoEletronico : Bool

/-- Source: Lei 7/2009 [anexo] art. 494 n.º 2 (vigor 1900-01-01). A signed consolidated text is needed from the third partial revision in a row. -/
def exigeTextoConsolidado (p : PedidoDeposito) : Bool := decide (3 ≤ p.revisoesParciaisConsecutivas)

/-- Source: Lei 7/2009 [anexo] art. 494 n.ºs 2, 3, 4 (vigor 1900-01-01). Requirements a) to e) for the deposit. -/
def requisitosDeposito (p : PedidoDeposito) : Bool :=
  p.capacidadeDosCelebrantes && (!p.assinadaPorMandatario || p.titulosDeRepresentacao) && p.indicacoes492 &&
    (!exigeTextoConsolidado p || (p.textoConsolidadoAssinado && p.consolidadoEmFormatoEletronico)) &&
    p.convencaoEmFormatoEletronico

/-- Source: Lei 7/2009 [anexo] art. 494 n.º 5 (vigor 1900-01-01). Last day to decide: 15 days from reception. A change agreed by the parties before the decision
starts the period again (art. 495.º n.º 2); `alteracao` is the day of the last one. -/
def fimDecisaoDeposito (C : Cal) (r : Regime) (p : PedidoDeposito) (alteracao : Option Nat) : Nat :=
  fim C r (max p.rececao (alteracao.getD 0)) 15

inductive EstadoDeposito
  | depositada
  /-- refused with reasons: notified at once to the parties, and the agreement, the consolidated text and the titles returned (n.º 6) -/
  | recusada
  | pendente
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 494 n.ºs 4, 5, 6, 7 (vigor 1900-01-01). State of the request on day `hoje`.

`decisao` is the day of the service's decision, which must follow the requirements. Without a decision in time the agreement counts as deposited. -/
def estadoDeposito (C : Cal) (r : Regime) (p : PedidoDeposito) (alteracao decisao : Option Nat) (hoje : Nat) :
    EstadoDeposito :=
  let termo := fimDecisaoDeposito C r p alteracao
  let tacito : EstadoDeposito := if termo < hoje then .depositada else .pendente
  match decisao with
  | some d => if d ≤ termo ∧ d ≤ hoje then (if requisitosDeposito p then .depositada else .recusada) else tacito
  | none => tacito

/-- Silence deposits any agreement, even one that meets none of the requirements on which n.º 4 makes the deposit depend. -/
theorem deposito_tacito_sem_requisitos (C : Cal) (r : Regime) (p : PedidoDeposito) (alt : Option Nat) (hoje : Nat)
    (h : fimDecisaoDeposito C r p alt < hoje) : estadoDeposito C r p alt none hoje = .depositada := by
  simp [estadoDeposito, h]

/-- Source: Lei 7/2009 [anexo] art. 494 n.º 2 (vigor 1900-01-01). Text that prevails on a point: the consolidated one, if there is one and they differ. -/
def textoPrevalente {Texto : Type} (revisoes : Texto) (consolidado : Option Texto) : Texto :=
  consolidado.getD revisoes

/-! ## Art. 496.º: affiliation -/

/-- Membership of a signatory association, from day `entrada`; `saida` is the first day out, because the
person left or because the association to which the person belongs left the signatory one. -/
structure Filiacao where
  entrada : Nat
  saida : Option Nat

structure Convencao where
  inicioNegociacao : Nat
  entradaEmVigor : Nat
  /-- last day of the stated term (the one running when a member leaves), if the agreement states one -/
  fimDoPrazo : Option Nat
  /-- entry into force of an agreement that revises it -/
  revisao : Option Nat
  /-- day on which it ceased to be in force for any other reason (arts. 501.º and 502.º) -/
  cessacao : Option Nat

def Filiacao.membroEm (f : Filiacao) (t : Nat) : Bool :=
  decide (f.entrada ≤ t) && match f.saida with
    | some s => decide (t < s)
    | none => true

/-- The agreement is in force on day `t`. -/
def Convencao.vigenteEm (c : Convencao) (t : Nat) : Bool :=
  decide (c.entradaEmVigor ≤ t) &&
    (match c.revisao with | some r => decide (t < r) | none => true) &&
    (match c.cessacao with | some r => decide (t < r) | none => true)

/-- Source: Lei 7/2009 [anexo] art. 496 n.º 3 (vigor 1900-01-01). Members at the start of the negotiation, and those who join while the agreement is in force. -/
def abrangidoN3 (c : Convencao) (f : Filiacao) : Bool :=
  f.membroEm c.inicioNegociacao || c.vigenteEm f.entrada

/-- Source: Lei 7/2009 [anexo] art. 496 n.º 4 (vigor 1900-01-01). Last day of application to someone who left on day `s`: end of the stated term or, without one, one year.
A revision ends it sooner (see `Convencao.vigenteEm`). -/
def fimAposDesfiliacao (c : Convencao) (s : Nat) : Nat :=
  match c.fimDoPrazo with
  | some p => p
  | none => (addMonths (ofDays s) 12).toDays

/-- Source: Lei 7/2009 [anexo] art. 496 n.ºs 1, 3, 4 (vigor 1900-01-01). The agreement binds a person through membership on day `t`: a current member (n.º 1), or a former one who was
covered, until the limit of n.º 4. -/
def vinculado (c : Convencao) (f : Filiacao) (t : Nat) : Bool :=
  c.vigenteEm t && (f.membroEm t ||
    match f.saida with
    | some s => (abrangidoN3 c f || f.membroEm c.entradaEmVigor) && decide (s ≤ t) &&
        decide (t ≤ fimAposDesfiliacao c s)
    | none => false)

/-- Source: Lei 7/2009 [anexo] art. 496 n.º 2 (vigor 1900-01-01). An agreement signed by a union of unions, federation or confederation binds the members of the associations it represents:
it signed in its own name under its statutes, or under written mandates (491.º n.º 2). -/
def vinculaPorOrganizacao (associacaoRepresentada emNomeProprio conformeEstatutos comMandato : Bool) : Bool :=
  associacaoRepresentada && ((emNomeProprio && conformeEstatutos) || comMandato)

/-- Source: Lei 7/2009 [anexo] art. 496 n.º 1 (vigor 1900-01-01). The agreement applies to an employment relation on day `t`: the employer signed it or is bound through an association, and the worker,
in its service, is bound through a union. -/
def aplicaSe496 (c : Convencao) (empregadorSubscreveu : Bool) (empregador trabalhador : Option Filiacao)
    (aoServico : Bool) (t : Nat) : Bool :=
  aoServico &&
    ((empregadorSubscreveu && c.vigenteEm t) || (empregador.map (vinculado c · t)).getD false) &&
    (trabalhador.map (vinculado c · t)).getD false

/-- Someone who joins after negotiations start and before the agreement is in force is not within the words of n.º 3, but is bound by n.º 1 as a member. -/
theorem aderente_durante_negociacao (c : Convencao) (e t : Nat) (h1 : c.inicioNegociacao < e)
    (h2 : e < c.entradaEmVigor) (hv : c.vigenteEm t = true) :
    abrangidoN3 c ⟨e, none⟩ = false ∧ vinculado c ⟨e, none⟩ t = true := by
  have h3 : c.entradaEmVigor ≤ t := by
    simp only [Convencao.vigenteEm, Bool.and_eq_true, decide_eq_true_eq] at hv; exact hv.1.1
  constructor
  · simp only [abrangidoN3, Filiacao.membroEm, Convencao.vigenteEm, show ¬ e ≤ c.inicioNegociacao by omega,
      show ¬ c.entradaEmVigor ≤ e by omega, decide_false, Bool.false_and, Bool.or_false]
  · simp only [vinculado, hv, Filiacao.membroEm, show e ≤ t by omega, decide_true, Bool.and_true, Bool.true_or]

/-! ## Art. 497.º: choice by a worker without a union -/

structure Escolha497 where
  /-- member of any union -/
  filiado : Bool
  /-- the agreement or award is applicable in the company -/
  aplicavelNaEmpresa : Bool
  /-- the worker falls within its sector, occupation and area -/
  noAmbito : Bool
  /-- already covered by an extension order in the same scope -/
  abrangidoPorPortariaDeExtensao : Bool
  /-- already chose once with this employer, or with another to which the same instruments apply -/
  jaEscolheu : Bool
  entradaEmVigor : Date
  inicioContrato : Date
  dia : Nat

/-- Source: Lei 7/2009 [anexo] art. 497 n.º 2 (vigor 2023-05-01). Event from which the three months run: entry into force of the instrument or, if later, start of performance of the contract. -/
def inicioEscolha497 (e : Escolha497) : Date := maxData e.entradaEmVigor e.inicioContrato

/-- Source: Lei 7/2009 [anexo] art. 497 n.ºs 1, 2, 5, 6 (vigor 2023-05-01). The worker may choose the instrument on day `dia`. -/
def podeEscolher497 (C : Cal) (e : Escolha497) : Bool :=
  !e.filiado && e.aplicavelNaEmpresa && e.noAmbito && !e.abrangidoPorPortariaDeExtensao && !e.jaEscolheu &&
    decide ((inicioEscolha497 e).toDays ≤ e.dia) && decide (e.dia ≤ fimMeses C (inicioEscolha497 e) 3)

/-- Source: Lei 7/2009 [anexo] art. 497 n.º 3 (vigor 2023-05-01). End of application without a withdrawal: end of the agreement, at most 15 months. -/
def fimSemRevogacao (escolha fimVigencia : Date) : Date := minData fimVigencia (addMonths escolha 15)

/-- Source: Lei 7/2009 [anexo] art. 497 n.ºs 3, 4 (vigor 2023-05-01). End of application: six months after the withdrawal was communicated, or earlier if the period of n.º 3 ends first. -/
def fimAplicacao497 (escolha fimVigencia : Date) (revogacao : Option Date) : Date :=
  match revogacao with
  | some r => minData (addMonths r 6) (fimSemRevogacao escolha fimVigencia)
  | none => fimSemRevogacao escolha fimVigencia

/-- Number of the month, counted from year 0. -/
def numeroDoMes (t : Date) : Nat := 12 * t.y + (t.m - 1)

theorem key_addMonths_lt (a b : Date) (j k : Nat) (h : numeroDoMes a + j < numeroDoMes b + k) :
    (addMonths a j).key < (addMonths b k).key := by
  have h31 := daysInMonth_le (a.y + (a.m - 1 + j) / 12) ((a.m - 1 + j) % 12 + 1)
  simp only [numeroDoMes] at h
  simp only [addMonths, Date.key]
  omega

/-- A withdrawal from the tenth calendar month after the choice has no effect: the 15 months end first. -/
theorem revogacao_tardia_inutil (e v r : Date) (h : numeroDoMes e + 10 ≤ numeroDoMes r) :
    fimAplicacao497 e v (some r) = fimAplicacao497 e v none := by
  have h1 := key_addMonths_lt e r 15 6 (by omega)
  have h2 : (fimSemRevogacao e v).key ≤ (addMonths e 15).key := by
    unfold fimSemRevogacao minData
    split
    · assumption
    · exact Nat.le_refl _
  have h3 : ¬ addMonths r 6 ≤ fimSemRevogacao e v := by
    show ¬ (addMonths r 6).key ≤ (fimSemRevogacao e v).key
    omega
  simp [fimAplicacao497, minData, h3]

/-! ## Art. 498.º: transfer of undertaking -/

/-- Source: Lei 7/2009 [anexo] art. 498 n.ºs 1, 3 (vigor 2018-03-20). Operations covered: transfer, by any title, of a company, establishment or part that is an economic unit, and transfer, assignment or reversion of its operation. -/
inductive Operacao498
  | transmissaoDaTitularidade
  | transmissaoDaExploracao
  | cessaoDaExploracao
  | reversaoDaExploracao
  deriving DecidableEq, Repr

structure Transmissao where
  operacao : Operacao498
  /-- whole company or establishment, or a part that is an economic unit -/
  unidadeEconomica : Bool
  data : Date
  /-- end of the term of the instrument that binds the transferor -/
  fimVigencia : Date
  /-- date on which another negotiated instrument starts to apply to the acquirer; it counts from the transfer on -/
  outroNegocial : Option Date

/-- Source: Lei 7/2009 [anexo] art. 498 n.º 1 (vigor 2018-03-20). Last day of the period: end of the instrument's term, and at least 12 months from the transfer. -/
def fimPeriodo498 (x : Transmissao) : Date := maxData x.fimVigencia (addMonths x.data 12)

/-- Source: Lei 7/2009 [anexo] art. 498 n.ºs 1, 3 (vigor 2018-03-20). The transferor's instrument applies to the acquirer on date `t`: within that period and until another negotiated instrument applies. -/
def aplicaSeAoAdquirente (x : Transmissao) (t : Date) : Bool :=
  x.unidadeEconomica && decide (x.data ≤ t) && decide (t ≤ fimPeriodo498 x) &&
    match x.outroNegocial with
    | some o => decide (t < o) || decide (o < x.data)
    | none => true

/-- Source: Lei 7/2009 [anexo] art. 498 n.º 2 (vigor 2018-03-20). After the period, with no collective instrument of any kind applicable to the acquirer, the effects already produced in the contracts are
kept in the matters of art. 501.º n.º 8. -/
def efeitoMantido498 (x : Transmissao) (haInstrumentoAplicavel : Bool) (t : Date)
    (materia : Law.Trabalho.Coletivo.Right) : Bool :=
  x.unidadeEconomica && decide (fimPeriodo498 x < t) && !haInstrumentoAplicavel &&
    Law.Trabalho.Coletivo.survives501_8 materia

/-- Source: Lei 7/2009 [anexo] art. 498 n.º 4 (vigor 2018-03-20). Serious offence for not keeping an effect that n.º 2 preserves. -/
def contraordenacao498 (x : Transmissao) (haInstrumentoAplicavel : Bool) (t : Date)
    (retiradas : List Law.Trabalho.Coletivo.Right) : Option Grav :=
  if retiradas.any (efeitoMantido498 x haInstrumentoAplicavel t) then some .grave else none

/-! ## Art. 498.º-A: outsourcing -/

structure Terceirizacao where
  /-- the services correspond to the corporate object of the acquiring company -/
  noObjetoSocial : Bool
  /-- the provider is a natural person, whoever the company's contractor is (n.º 2) -/
  pessoaSingular : Bool
  /-- days of activity for the acquiring company -/
  dias : Nat
  /-- minimum pay for the functions in the instrument that binds the beneficiary, if there is one -/
  minimoIRCT : Option Cents
  /-- there is a collective instrument that binds the beneficiary and it is more favourable to the provider -/
  irctMaisFavoravel : Bool
  /-- pay practised by the beneficiary for equal work or work of equal value -/
  praticada : Cents
  /-- pay that the provider has by contract -/
  contratada : Cents

/-- Source: Lei 7/2009 [anexo] art. 498-A n.ºs 1, 2, 3 (vigor 1900-01-01). The beneficiary's collective instrument applies to the provider: after 60 days of activity and when more favourable. -/
def irctAplicavel498A (x : Terceirizacao) : Bool :=
  x.noObjetoSocial && x.pessoaSingular && decide (60 < x.dias) && x.irctMaisFavoravel

/-- Source: Lei 7/2009 [anexo] art. 498-A n.ºs 1, 2, 3 (vigor 1900-01-01). Pay guaranteed to the provider.

Up to 60 days: the minimum of the instrument or the pay practised for equal work, whichever is better. Afterwards: the instrument, if it applies.
The contract pay is a floor throughout. -/
def retribuicaoGarantida (x : Terceirizacao) : Cents :=
  if !(x.noObjetoSocial && x.pessoaSingular) then x.contratada
  else if x.dias ≤ 60 then max x.contratada (max (x.minimoIRCT.getD 0) x.praticada)
  else if irctAplicavel498A x then max x.contratada (x.minimoIRCT.getD 0)
  else x.contratada

/-- Source: Lei 7/2009 [anexo] art. 498-A n.ºs 4, 5 (vigor 1900-01-01). Serious offence: pay under the guarantee, instrument not applied when due, or a services contract that does not
say who ensures compliance with it. -/
def contraordenacao498A (x : Terceirizacao) (paga : Cents) (irctAplicado contratoIndicaResponsavel : Bool) : Option Grav :=
  if x.noObjetoSocial && x.pessoaSingular &&
      (decide (paga < retribuicaoGarantida x) || (irctAplicavel498A x && !irctAplicado) || !contratoIndicaResponsavel)
  then some .grave else none

/-- **Finding.** When the beneficiary pays its own staff more than the provider's contract and the instrument's minimum, the guaranteed pay
falls once the 60 days are over. -/
theorem piso_desce_depois_de_60_dias (x : Terceirizacao) (d : Nat) (hd : 60 < d) (h60 : x.dias ≤ 60)
    (ho : x.noObjetoSocial = true) (hp : x.pessoaSingular = true)
    (h1 : x.contratada < x.praticada) (h2 : x.minimoIRCT.getD 0 < x.praticada) :
    retribuicaoGarantida { x with dias := d } < retribuicaoGarantida x := by
  simp only [retribuicaoGarantida, ho, hp, h60, show ¬ d ≤ 60 by omega, Bool.and_self, Bool.not_true,
    Bool.false_eq_true, ↓reduceIte]
  have e : ∀ c p m : Int, c < p → m < p → max c m < max c (max m p) ∧ c < max c (max m p) := by omega
  have := e x.contratada x.praticada (x.minimoIRCT.getD 0) h1 h2
  split
  · exact this.1
  · exact this.2

/-- It never rises at that point, whatever the figures. -/
theorem piso_nunca_sobe_aos_60_dias (x : Terceirizacao) (d : Nat) (hd : 60 < d) (h60 : x.dias ≤ 60) :
    retribuicaoGarantida { x with dias := d } ≤ retribuicaoGarantida x := by
  simp only [retribuicaoGarantida, h60, show ¬ d ≤ 60 by omega, ↓reduceIte]
  split
  · exact Int.le_refl _
  · have e : ∀ c p m : Int, max c m ≤ max c (max m p) ∧ c ≤ max c (max m p) := by omega
    have := e x.contratada x.praticada (x.minimoIRCT.getD 0)
    split
    · exact this.1
    · exact this.2

/-! ## Art. 516.º: extension order -/

/-- Opposition to a draft extension order. -/
structure Oposicao where
  /-- may be affected by the extension, even indirectly -/
  podeSerAfetado : Bool
  fundamentada : Bool
  porEscrito : Bool
  dia : Nat
  motivosEconomicos : Bool

/-- Source: Lei 7/2009 [anexo] art. 516 n.ºs 2, 3, 4 (vigor 2023-05-01). The opposition is admissible: by someone affected, with reasons, in writing, in the 10 days after the draft is published in the BTE.

The days are working days, since the CPA applies (n.º 4). -/
def oposicaoAdmissivel (C : Cal) (publicacaoProjeto : Nat) (o : Oposicao) : Bool :=
  o.podeSerAfetado && o.fundamentada && o.porEscrito && decide (o.dia ≤ cpaEnd C false publicacaoProjeto 10)

inductive Competencia516
  | ministroDoTrabalho
  /-- jointly with the minister of the sector -/
  | conjunta
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 516 n.º 1 (vigor 2023-05-01). Who issues the order: the labour minister, or both ministers if there is an admissible opposition on economic grounds. -/
def competencia516 (C : Cal) (publicacaoProjeto : Nat) (oposicoes : List Oposicao) : Competencia516 :=
  if oposicoes.any fun o => oposicaoAdmissivel C publicacaoProjeto o && o.motivosEconomicos then .conjunta
  else .ministroDoTrabalho

end Law.Acts.Lei_7_2009.P005
