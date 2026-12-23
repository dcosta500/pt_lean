import Law.Common
import Law.Prazos.Counting

/-!
# RGCO (DL 433/82): age, suspension and interruption of prescription, witnesses, challenge and appeal, revision, costs

## Validity
Art. 93 n.ºs 2 to 4 still stand in the consolidated text, with no note, but a later act rules the
same case: the Regulamento das Custas Processuais (DL 34/2008, annex III), for cases begun from
2009-04-20 (DL 34/2008 arts. 26 and 27, as amended by Lei 64-A/2008 art. 156).
* RGCO 93 n.º 2: "Está também isenta de taxa de justiça a impugnação judicial de qualquer decisão
  das autoridades administrativas." RCP 8 n.º 7: "É devida taxa de justiça pela impugnação das
  decisões de autoridades administrativas, no âmbito de processos contra-ordenacionais, quando a
  coima não tenha sido previamente liquidada, no montante de 1 UC".
* RGCO 93 n.º 4: between 0,75 € and 374,10 €. RCP 8 n.º 9: "Nos restantes casos, a taxa de justiça é
  paga a final, sendo fixada pelo juiz […] dentro dos limites fixados pela tabela iii."

`devidaTaxa` and `taxaConforme` give the letter of the RGCO only; the fee of the later act is in
`Law/Acts/DL_34_2008/P013.lean` (`impugnacaoFee`).

## Articles formalized
* 10: criminal-style non-imputability of minors under 16 (`inimputavel`).
* 27-A: suspension of the prescription of the procedure (`Pendencia`, `diasSusp`, `suspensaoEfectiva`);
  30-A: interruption of the prescription of the coima by execution and the absolute limit of one and a half
  times the normal period (`coimaPrescrita`).
* 52: duty of witnesses and experts, pecuniary sanction up to 49,88 € (`sancaoRecusaAdmissivel`).
* 55: which measures of the administrative authority may be challenged (`impugnavelMedida`).
* 58: content of the decision applying a coima (`Decisao`, `decisaoCompleta`).
* 59, 62: challenge of the decision (who, form, 20 days) and sending the file to the Ministério Público
  (5 days, revocation until sent).
* 65-A, 71: withdrawal of the accusation and of the challenge.
* 73, 74: appeals to the Relação (cases, partial lifting, deadline, the "requerimento" of n.º 2).
* 80: revision (admissibility to the arguido's favour, and against him).
* 82, 90: caducity of the coima by a criminal decision, imputation of sums paid, extinction and suspension
  of execution.
* 93, 95: taxa de justiça and challenge of the costs.

## Modelling choices and readings
* Days are `Date.toDays` numbers; the counting regimes are those of `Law.Prazos.Counting`. Deadlines whose
  counting the article does not fix are parametric in a calendar `C` (and in `cont`, whether the period runs
  in judicial holidays); art. 59 n.º 3 is counted as RGCO art. 60 says (suspended on Saturdays, Sundays and
  holidays, end moved to the next open day), arts. 62 and 74 as CPC art. 138 (`cpcEnd`).
* Art. 95 n.º 1 (costs) is also counted as art. 60 says, because that article speaks of "a
  impugnação da decisão da autoridade administrativa" without distinguishing. In the other reading
  art. 60 covers only the decision that applies the coima, and the 10 days would run as in CPC art.
  138.
* A period in years or months is *elapsed* only after the day corresponding to its start (CC art. 279 c):
  `prescrita` and the five years of art. 80 n.º 2 b) use a strict `<`. Non-imputability by age ends *on* the
  16th birthday ("menores de 16 anos").
* Art. 27-A n.º 1 suspends "durante o tempo em que o procedimento" is pending: a day on which two
  pendencies overlap counts once.
* Art. 27-A n.º 2: "a suspensão não pode ultrapassar seis meses" in the cases b) and c) is read in
  two ways: each pendency separately (`suspensaoEfectiva`, reading E) or all b) and c) pendencies
  together, up to the days of six months from the first of them (`suspensaoConjunta`, reading J).
  `leituras_27A_diferem` gives the case. In both, a day already suspended under a) also uses up the
  six months of b) and c).
* Art. 30-A n.º 1: only a period still running can be interrupted, so an execution counts if it was
  made up to the day of the question and before the period ended.
* Art. 30-A n.º 2: the suspension periods are given in days (art. 30 is outside this batch), with
  the start or the execution they follow (`Marco`).
* Art. 30-A n.ºs 1 and 2 are coherent: `limite_30A` and `execucao_adia_so_ate_ao_limite` show how
  they work together.
* Art. 73 n.º 2: n.º 1 speaks "da sentença ou do despacho judicial" and n.º 2 only of "o recurso da
  sentença". `admiteRecurso` follows the letter: n.º 2 opens no appeal from a despacho. In the other
  reading "sentença" stands for both decisions.
* Judgments the text leaves open ("manifestamente necessário", "não colidindo com os direitos ou
  interesses das pessoas", fixing the taxa "em razão da situação económica") are `Bool` inputs.
* Art. 58 n.º 3 a): "no prazo máximo de 10 dias" is the length of the period ordered in the decision.

## Findings
* **Art. 73 n.º 1 a), 49,40 €.** The text in force opens the appeal for a coima "superior a (euro)
  49,40" (DL 323/2001, art. 9), and c) says "(euro) 249,40". The previous text (republication by DL
  244/95) had the same amount in both: "superior a 50000$00", which is 249,40 €. By the letter, a
  coima from 49,41 € to 249,40 € now admits an appeal, and before the conversion it did not
  (`conversao_baixou_limiar`). DL 323/2001 only converts amounts from escudos to euros, so the
  origin seems to be a slip in the conversion. Both texts were checked on the official page of the
  Diário da República.

## Left out
Arts. 54 (who starts and who investigates: organisational) — in the triage file.
The CPP rules on revision (art. 449 ff.), the procedure of the criminal appeal (art. 74 n.º 4).
-/

namespace Law.Acts.DL_433_1982.P001

open Law Law.Prazos

/-! ## Art. 10 -/

/-- Source: DL 433/1982 [corpo] art. 10 (vigor 1900-01-01) "consideram-se inimputáveis os menores de 16
anos": the agent is non-imputable iff the fact is before his 16th birthday. -/
def inimputavel (nascimento facto : Date) : Bool := decide (facto < addMonths nascimento 192)

theorem inimputavel_mono (n f f' : Date) (h : f ≤ f') (h' : inimputavel n f' = true) :
    inimputavel n f = true := by
  simp only [inimputavel, decide_eq_true_eq] at *
  exact Nat.lt_of_le_of_lt h h'

/-- The day before the 16th birthday is covered, the birthday itself is not. -/
theorem inimputavel_aniversario :
    inimputavel ⟨2010, 5, 3⟩ ⟨2026, 5, 2⟩ = true ∧ inimputavel ⟨2010, 5, 3⟩ ⟨2026, 5, 3⟩ = false := by
  decide

/-! ## Art. 27-A -/

/-- The three legal grounds of suspension of the prescription of the procedure. -/
inductive Pendencia where
  /-- a) cannot legally start or continue for lack of legal authorisation; from, until. -/
  | autorizacao (inicio fim : Date)
  /-- b) pending from the sending to the Ministério Público until its return (art. 40). -/
  | remessaMP (envio devolucao : Date)
  /-- c) pending from notification of the despacho of exame preliminar of the recurso until the final decision. -/
  | recurso (notificacao decisaoFinal : Date)

def Pendencia.inicio : Pendencia → Date
  | .autorizacao i _ => i | .remessaMP i _ => i | .recurso i _ => i

def Pendencia.fim : Pendencia → Date
  | .autorizacao _ f => f | .remessaMP _ f => f | .recurso _ f => f

/-- Cases b) and c), the ones capped by n.º 2. -/
def Pendencia.limitada : Pendencia → Bool
  | .autorizacao _ _ => false | _ => true

/-- Days of the pendency (not counting the end day). -/
def Pendencia.dias (p : Pendencia) : Nat := p.fim.toDays - p.inicio.toDays

/-- Days between the start of the pendency and six months later. -/
def Pendencia.seisMeses (p : Pendencia) : Nat := (addMonths p.inicio 6).toDays - p.inicio.toDays

/-- Source: DL 433/1982 [corpo] art. 27-A n.º 1 a)-c), n.º 2 (vigor 2001-12-29). Days of suspension caused
by one pendency; in the cases b) and c) at most six months. -/
def diasSusp (p : Pendencia) : Nat :=
  if p.limitada then min p.dias p.seisMeses else p.dias

/-- The day is in one of the periods (start, end), the end day not included. -/
def coberto (periodos : List (Nat × Nat)) (dia : Nat) : Bool :=
  periodos.any (fun p => decide (p.1 ≤ dia ∧ dia < p.2))

/-- The days in at least one of the periods, in order and each only once. -/
def diasCobertos : List (Nat × Nat) → List Nat
  | [] => []
  | p :: ps =>
    let primeiro := ps.foldl (fun m q => min m q.1) p.1
    let ultimo := ps.foldl (fun m q => max m q.2) p.2
    (List.range' primeiro (ultimo - primeiro)).filter (coberto (p :: ps))

/-- Source: DL 433/1982 [corpo] art. 27-A n.º 1, n.º 2 (vigor 2001-12-29). Reading E: the six-month limit
applies to each pendency b) or c) separately. Counts the days suspended by at least one pendency. -/
def suspensaoEfectiva (ps : List Pendencia) : Nat :=
  (diasCobertos (ps.map fun p => (p.inicio.toDays, p.inicio.toDays + diasSusp p))).length

/-- Source: DL 433/1982 [corpo] art. 27-A n.º 1, n.º 2 (vigor 2001-12-29). Reading J: the pendencies
b) and c) together suspend at most as many days as the six months after the start of the first of
them; the days of a) are added when they are not already counted. `ps` is in order of start. -/
def suspensaoConjunta (ps : List Pendencia) : Nat :=
  let periodo := fun p : Pendencia => (p.inicio.toDays, p.inicio.toDays + p.dias)
  let semLimite := (ps.filter (fun p => !p.limitada)).map periodo
  let limitadas := ps.filter Pendencia.limitada
  let teto := match limitadas with | [] => 0 | p :: _ => p.seisMeses
  let contados := (diasCobertos (limitadas.map periodo)).take teto
  (diasCobertos semLimite).length + (contados.filter (fun d => !coberto semLimite d)).length

/-- Source: DL 433/1982 [corpo] art. 27-A n.º 1 (vigor 2001-12-29). The prescription date moves by the days
suspended. -/
def fimComSuspensao (fimNormal : Date) (suspensao : Nat) : Date := fimNormal.addDays suspensao

theorem diasSusp_le_dias (p : Pendencia) : diasSusp p ≤ p.dias := by
  unfold diasSusp; split <;> omega

theorem diasSusp_limitada (p : Pendencia) (h : p.limitada = true) : diasSusp p ≤ p.seisMeses := by
  unfold diasSusp; rw [if_pos h]; omega

/-- Two pendencies of case b) and c), each of a year: reading E suspends twice as long as reading J. -/
theorem leituras_27A_diferem :
    let ps := [Pendencia.remessaMP ⟨2020, 1, 1⟩ ⟨2021, 1, 1⟩, Pendencia.recurso ⟨2021, 1, 1⟩ ⟨2022, 1, 1⟩]
    suspensaoEfectiva ps = 363 ∧ suspensaoConjunta ps = 182 := by
  decide +kernel

/-- Lack of authorisation from January to June 2020 and, within it, a sending to the Ministério
Público from March to April: 182 days suspended, in both readings, and not 243. -/
theorem sobreposicao_conta_uma_vez :
    let ps := [Pendencia.autorizacao ⟨2020, 1, 1⟩ ⟨2020, 7, 1⟩,
      Pendencia.remessaMP ⟨2020, 3, 1⟩ ⟨2020, 5, 1⟩]
    suspensaoEfectiva ps = 182 ∧ suspensaoConjunta ps = 182 := by
  decide +kernel

theorem diasCobertos_um (a n : Nat) : diasCobertos [(a, a + n)] = List.range' a n := by
  simp only [diasCobertos, List.foldl_nil, Nat.add_sub_cancel_left]
  refine List.filter_eq_self.mpr fun d hd => ?_
  have := List.mem_range'_1.mp hd
  simp [coberto, this.1, this.2]

/-- A single pendency gives the same days in the two readings. -/
theorem leituras_27A_coincidem_uma (p : Pendencia) :
    suspensaoEfectiva [p] = suspensaoConjunta [p] := by
  have vazio : diasCobertos [] = [] := rfl
  have livre : ∀ d, coberto [] d = false := fun _ => rfl
  have todos : ∀ ds : List Nat, ds.filter (fun _ => true) = ds :=
    fun _ => List.filter_eq_self.mpr fun _ _ => rfl
  cases p <;>
    simp [suspensaoEfectiva, suspensaoConjunta, diasSusp, Pendencia.limitada, diasCobertos_um,
      vazio, livre, todos, Nat.min_comm]

/-! ## Art. 30-A -/

/-- Source: DL 433/1982 [corpo] art. 30-A n.º 2 (vigor 1990-01-15). Absolute limit of the prescription of the
coima: the normal period (`anos`, 1 or 3 under art. 29) plus one half, from the start, plus all the days of
suspension. -/
def limiteAbsolutoCoima (anos : Nat) (inicio : Date) (suspTotal : Nat) : Date :=
  (addMonths inicio (18 * anos)).addDays suspTotal

/-- The start of the period or an execution. -/
structure Marco where
  dia : Date
  /-- Days of suspension (art. 30) after this day, until the next one of the list, while the period
  ran. -/
  suspensos : Nat

/-- End of a normal period that starts at `m`. -/
def fimDesde (anos : Nat) (m : Marco) : Date := (addMonths m.dia (12 * anos)).addDays m.suspensos

/-- Source: DL 433/1982 [corpo] art. 30-A n.º 1 (vigor 1990-01-15). End of the normal period on
`hoje`: it starts again at each execution made up to `hoje` and before the period ended. `execucoes`
is in order of date. -/
def fimPrazoNormalCoima (anos : Nat) (inicio : Marco) (execucoes : List Marco)
    (hoje : Date) : Date :=
  execucoes.foldl
    (fun termo e => if e.dia ≤ hoje ∧ e.dia ≤ termo then fimDesde anos e else termo)
    (fimDesde anos inicio)

/-- Days of suspension after the start and after the executions made up to `hoje`. -/
def suspensaoTotal (inicio : Marco) (execucoes : List Marco) (hoje : Date) : Nat :=
  execucoes.foldl (fun s e => if e.dia ≤ hoje then s + e.suspensos else s) inicio.suspensos

/-- Source: DL 433/1982 [corpo] art. 30-A n.º 1, n.º 2 (vigor 1990-01-15). The coima has prescribed on `hoje`
when the normal period (restarted by execution) or the absolute limit has elapsed. -/
def coimaPrescrita (anos : Nat) (inicio : Marco) (execucoes : List Marco) (hoje : Date) : Bool :=
  decide (fimPrazoNormalCoima anos inicio execucoes hoje < hoje) ||
  decide (limiteAbsolutoCoima anos inicio.dia (suspensaoTotal inicio execucoes hoje) < hoje)

/-- Whatever the executions, a coima prescribes once the limit has elapsed. -/
theorem limite_30A (anos : Nat) (inicio : Marco) (es : List Marco) (hoje : Date)
    (h : limiteAbsolutoCoima anos inicio.dia (suspensaoTotal inicio es hoje) < hoje) :
    coimaPrescrita anos inicio es hoje = true := by
  simp [coimaPrescrita, h]

/-- An execution after the end of the period does not bring back a prescribed coima. -/
theorem execucao_tardia_nao_interrompe (anos : Nat) (inicio e : Marco) (hoje : Date)
    (h : fimDesde anos inicio < e.dia) (h' : e.dia ≤ hoje) :
    coimaPrescrita anos inicio [e] hoje = true := by
  have h1 : ¬ e.dia ≤ fimDesde anos inicio := Nat.not_le.mpr h
  have h2 : fimDesde anos inicio < hoje := Nat.lt_of_lt_of_le h h'
  simp [coimaPrescrita, fimPrazoNormalCoima, h1, h2]

/-- An execution still to come changes nothing today. -/
theorem execucao_futura_nao_conta (anos : Nat) (inicio e : Marco) (hoje : Date) (h : hoje < e.dia) :
    coimaPrescrita anos inicio [e] hoje = coimaPrescrita anos inicio [] hoje := by
  have h1 : ¬ e.dia ≤ hoje := Nat.not_le.mpr h
  simp [coimaPrescrita, fimPrazoNormalCoima, suspensaoTotal, h1]

/-- Execution postpones the normal end, but not the limit: one year from 2020-01-01, executed on
2020-12-01: not prescribed on 2021-06-01 (without the execution it would be), prescribed on 2021-07-02. -/
theorem execucao_adia_so_ate_ao_limite :
    coimaPrescrita 1 ⟨⟨2020, 1, 1⟩, 0⟩ [] ⟨2021, 6, 1⟩ = true ∧
    coimaPrescrita 1 ⟨⟨2020, 1, 1⟩, 0⟩ [⟨⟨2020, 12, 1⟩, 0⟩] ⟨2021, 6, 1⟩ = false ∧
    coimaPrescrita 1 ⟨⟨2020, 1, 1⟩, 0⟩ [⟨⟨2020, 12, 1⟩, 0⟩] ⟨2021, 7, 2⟩ = true := by
  decide

/-- An execution in time (2020-02-01) moves the end of the period to 2021-02-01, and a later one
(2021-03-01) comes too late: on 2021-04-01 the coima has prescribed, before the limit of
2021-07-01. -/
theorem execucoes_varias :
    let es : List Marco := [⟨⟨2020, 2, 1⟩, 0⟩, ⟨⟨2021, 3, 1⟩, 0⟩]
    coimaPrescrita 1 ⟨⟨2020, 1, 1⟩, 0⟩ es ⟨2021, 1, 15⟩ = false ∧
    coimaPrescrita 1 ⟨⟨2020, 1, 1⟩, 0⟩ es ⟨2021, 4, 1⟩ = true ∧
    limiteAbsolutoCoima 1 ⟨2020, 1, 1⟩ 0 = ⟨2021, 7, 1⟩ := by
  decide +kernel

/-! ## Art. 52 -/

/-- Source: DL 433/1982 [corpo] art. 52 n.º 1, n.º 2 (vigor 2002-01-01). A witness or expert refusing without
justification may be given a pecuniary sanction of up to 49,88 € (4988 cents) and be required to repair the
damage caused by the refusal. `sancao` is the amount applied. -/
def sancaoRecusaAdmissivel (recusaInjustificada : Bool) (sancao : Cents) : Bool :=
  recusaInjustificada && decide (0 ≤ sancao ∧ sancao ≤ 4988)

/-- Source: DL 433/1982 [corpo] art. 52 n.º 2 (vigor 2002-01-01). Repair of the damages can be demanded only
after an unjustified refusal. -/
def podeExigirReparacao (recusaInjustificada : Bool) : Bool := recusaInjustificada


/-! ## Art. 55 -/

/-- Source: DL 433/1982 [corpo] art. 55 n.º 1, n.º 2 (vigor 1900-01-01). A measure of the administrative
authority taken during the process can be challenged by the arguido or the person it is directed at
(`visadoOuArguido`), except measures that
only prepare the final decision (archiving or coima) and do not collide with rights or interests. -/
def impugnavelMedida (visadoOuArguido apenasPreparaDecisaoFinal colideComDireitos : Bool) : Bool :=
  visadoOuArguido && !(apenasPreparaDecisaoFinal && !colideComDireitos)

/-- Source: DL 433/1982 [corpo] art. 55 n.º 3 (vigor 1900-01-01). The court of art. 61 decides on the
challenge in last instance: no further appeal. -/
def recursoDaDecisaoSobreMedida : Bool := false


/-! ## Art. 58 -/

/-- The content of a decision applying a coima or accessory sanctions. -/
structure Decisao where
  identificaArguidos : Bool
  descreveFactosComProvas : Bool
  indicaNormasEFundamenta : Bool
  indicaCoimaESancoes : Bool
  informaDefinitividade : Bool
  informaAudienciaOuDespacho : Bool
  /-- n.º 3 a): days given to pay after the decision is definitive or res judicata; `none` if no order. -/
  prazoPagamentoOrdenado : Option Nat
  informaComunicacaoImpossibilidade : Bool

/-- Source: DL 433/1982 [corpo] art. 58 n.º 1 a)-d), n.º 2 a)-b), n.º 3 a)-b) (vigor 1995-10-01). The
decision has all the contents required: the four items of n.º 1, both pieces of information of n.º 2, the
order to pay within at most 10 days and the indication that an impossibility to pay in time must be
communicated in writing. -/
def decisaoCompleta (d : Decisao) : Bool :=
  d.identificaArguidos && d.descreveFactosComProvas && d.indicaNormasEFundamenta && d.indicaCoimaESancoes &&
  d.informaDefinitividade && d.informaAudienciaOuDespacho &&
  (match d.prazoPagamentoOrdenado with | none => false | some n => decide (n ≤ 10)) &&
  d.informaComunicacaoImpossibilidade


/-! ## Art. 59 and 62 -/

/-- Who files the challenge. -/
inductive Quem where | arguido | defensor | outro

/-- Source: DL 433/1982 [corpo] art. 59 n.º 2 (vigor 1995-10-01). Only the arguido or his defender. -/
def podeImpugnar : Quem → Bool
  | .arguido => true | .defensor => true | .outro => false

/-- Source: DL 433/1982 [corpo] art. 59 n.º 3 (vigor 1995-10-01). Last day of the 20 days after the arguido
knows of the decision. Days are counted as in RGCO art. 60: suspended on Saturdays, Sundays and holidays,
and an end on a day when filing is not possible moves to the next open day. -/
def prazoImpugnacao (C : Cal) (conhecimento : Nat) : Nat := roll C.opn (addC C.biz conhecimento 20)

/-- Source: DL 433/1982 [corpo] art. 59 n.º 1, n.º 2, n.º 3 (vigor 1995-10-01). The challenge is valid: by an
entitled person, in writing, filed with the authority that applied the coima, with allegations and
conclusions, within the period (`entrega` is the day of filing). -/
def impugnacaoValida (C : Cal) (quem : Quem) (porEscrito apresentadaAAutoridade comAlegacoesEConclusoes : Bool)
    (conhecimento entrega : Nat) : Bool :=
  podeImpugnar quem && porEscrito && apresentadaAAutoridade && comAlegacoesEConclusoes &&
  decide (entrega ≤ prazoImpugnacao C conhecimento)

theorem addC_ge (c : Nat → Bool) (s k : Nat) : s + k ≤ addC c s k := by
  induction k with
  | zero => simp [addC]
  | succ k ih => have := next_gt c (addC c s k); simp only [addC]; omega

/-- The period of art. 59 n.º 3 lasts at least 20 calendar days, whatever the calendar. -/
theorem prazoImpugnacao_ge (C : Cal) (n : Nat) : n + 20 ≤ prazoImpugnacao C n := by
  have := addC_ge C.biz n 20
  have := roll_ge C.opn (addC C.biz n 20)
  unfold prazoImpugnacao; omega

/-- With no holiday, 20 working days from a Monday (2025-03-03) end 28 days later. -/
theorem prazoImpugnacao_segunda :
    prazoImpugnacao ⟨fun _ => false, fun _ => false, fun _ => false⟩ (Date.toDays ⟨2025, 3, 3⟩) =
      Date.toDays ⟨2025, 3, 3⟩ + 28 := by
  decide +kernel

/-- Source: DL 433/1982 [corpo] art. 62 n.º 1 (vigor 2025-01-14). Last day for the authority to send the
file to the Ministério Público: 5 days from receiving the challenge, counted as CPC art. 138 (`cont`: the
period runs in judicial holidays). -/
def prazoEnvioAutos (C : Cal) (cont : Bool) (recebimento : Nat) : Nat := cpcEnd C cont recebimento 5

/-- Source: DL 433/1982 [corpo] art. 62 n.º 2 (vigor 2025-01-14). The authority may revoke the decision
applying the coima until it has sent the file. -/
def podeRevogarDecisao (autosJaEnviados : Bool) : Bool := !autosJaEnviados

/-- Source: DL 433/1982 [corpo] art. 62 n.º 1 (vigor 2025-01-14). The sent file, once before the judge, is the
accusation: it is one when the Ministério Público has received the file and put it before the judge. -/
def valeComoAcusacao (enviadoAoMP presenteAoJuiz : Bool) : Bool := enviadoAoMP && presenteAoJuiz

theorem prazoEnvio_ge (C : Cal) (r : Nat) : r + 5 ≤ prazoEnvioAutos C false r := by
  have := addC_ge (fun d => !C.fer d) r 5
  have := roll_ge C.opn (addC (fun d => !C.fer d) r 5)
  unfold prazoEnvioAutos cpcEnd; simp only [Bool.false_eq_true, if_false]; omega

theorem prazoEnvio_ge_continuo (C : Cal) (r : Nat) : r + 5 ≤ prazoEnvioAutos C true r := by
  have := roll_ge C.opn (r + 5)
  unfold prazoEnvioAutos cpcEnd; simp only [if_true]; omega

/-! ## Art. 65-A and 71 -/

/-- Source: DL 433/1982 [corpo] art. 65-A n.º 1 (vigor 1990-01-15). The Ministério Público may withdraw the
accusation, with the arguido's agreement, until the sentence of first instance or until the despacho of
art. 64 n.º 2 is given. -/
def podeRetirarAcusacao (acordoArguido sentencaProferida despachoProferido : Bool) : Bool :=
  acordoArguido && !sentencaProferida && !despachoProferido

/-- Source: DL 433/1982 [corpo] art. 65-A n.º 2 (vigor 1990-01-15). The Ministério Público must hear the
competent administrative authorities before withdrawing, unless it finds that this is not indispensable. -/
def deveOuvirAutoridades (entendeNaoIndispensavel : Bool) : Bool := !entendeNaoIndispensavel

/-- Source: DL 433/1982 [corpo] art. 71 n.º 1, n.º 2 (vigor 1995-10-01). The recurso may be withdrawn until the
sentence of first instance or the despacho of art. 64 n.º 2; once the trial hearing has begun, only with the
Ministério Público's agreement. -/
def podeRetirarRecurso (sentencaProferida despachoProferido audienciaIniciada acordoMP : Bool) : Bool :=
  !sentencaProferida && !despachoProferido && (!audienciaIniciada || acordoMP)

/-- Once the hearing has begun and before the decision, each withdrawal needs the agreement of the other
party: the accusation needs the arguido's and the recurso the Ministério Público's. Before the hearing the
recurso is withdrawn without anyone's consent. -/
theorem retiradas_audiencia (a m : Bool) :
    podeRetirarAcusacao a false false = a ∧ podeRetirarRecurso false false true m = m ∧
    podeRetirarRecurso false false false m = true := by
  cases a <;> cases m <;> simp [podeRetirarAcusacao, podeRetirarRecurso]


/-! ## Art. 73 and 74 -/

/-- One infraction or one arguido of a judicial decision under art. 64. -/
structure Item73 where
  /-- coima applied by the judge to the arguido (0 if none). -/
  coimaAplicada : Cents := 0
  temSancaoAcessoria : Bool := false
  absolvidoOuArquivado : Bool := false
  /-- coima applied by the administrative authority. -/
  coimaAdministrativa : Cents := 0
  /-- coima claimed by the Ministério Público (0 if none). -/
  coimaReclamadaPeloMP : Cents := 0
  impugnacaoRejeitada : Bool := false
  /-- the judge decided by despacho, and not by sentence. -/
  porDespacho : Bool := false
  recorrenteOposSeAoDespacho : Bool := false
  /-- n.º 2: the arguido or the Ministério Público asked for the recurso to be accepted. -/
  requerimentoN2 : Bool := false
  /-- n.º 2: the Relação finds acceptance "manifestamente necessário" to improve the application of the law
  or the uniformity of case law. -/
  relacaoAceita : Bool := false

/-- Source: DL 433/1982 [corpo] art. 73 n.º 1 a) (vigor 2002-01-01): coima applied above 49,40 €
(4940 cents), as printed; see the finding in the header. -/
def alineaA (i : Item73) : Bool := decide (4940 < i.coimaAplicada)

/-- Source: DL 433/1982 [corpo] art. 73 n.º 1 c) (vigor 2002-01-01): acquittal or archiving where
the authority's coima was above 249,40 € (24940 cents) or "tal coima", one above the same amount,
was claimed by the Ministério Público. -/
def alineaC (i : Item73) : Bool :=
  i.absolvidoOuArquivado &&
    (decide (24940 < i.coimaAdministrativa) || decide (24940 < i.coimaReclamadaPeloMP))

/-- Source: DL 433/1982 [corpo] art. 73 n.º 1 a)-e), n.º 2 (vigor 2002-01-01). A recurso to the
Relação lies for this item: a) coima above 49,40 €; b) accessory sanctions; c) acquittal/archiving
as above; d) challenge rejected; e) decided by despacho against the recorrente's opposition; or,
from a sentence, by n.º 2 when requested and accepted. -/
def admiteRecurso (i : Item73) : Bool :=
  alineaA i || i.temSancaoAcessoria || alineaC i || i.impugnacaoRejeitada ||
  (i.porDespacho && i.recorrenteOposSeAoDespacho) ||
  (!i.porDespacho && i.requerimentoN2 && i.relacaoAceita)

/-- Source: DL 433/1982 [corpo] art. 73 n.º 3 (vigor 2002-01-01). With several infractions or arguidos, the
recurso goes up only for those items that meet the conditions. -/
def itensAdmitidos (xs : List Item73) : List Item73 := xs.filter admiteRecurso


/-- Cents for an amount in escudos, at 200,482 escudos per euro, rounded to the nearest cent. -/
def centimosDeEscudos (escudos : Nat) : Nat := (escudos * 100000 + 100241) / 200482

/-- Art. 73 n.º 1 a) before DL 323/2001, as republished by DL 244/95: "superior a 50000$00". -/
def alineaAAntesDoEuro (i : Item73) : Bool :=
  decide ((centimosDeEscudos 50000 : Int) < i.coimaAplicada)

/-- 50 000$ are the 249,40 € of c), and 10 000$ the 49,88 € of art. 52 n.º 2; neither is 49,40 €. -/
theorem conversao_dos_limiares :
    centimosDeEscudos 50000 = 24940 ∧ centimosDeEscudos 10000 = 4988 := by
  decide

/-- **Finding.** A coima above 49,40 € and up to 249,40 € admits an appeal under a) as printed since
the conversion to euros, and did not under the text it converts. -/
theorem conversao_baixou_limiar (i : Item73) (h : 4940 < i.coimaAplicada)
    (h' : i.coimaAplicada ≤ 24940) : alineaA i = true ∧ alineaAAntesDoEuro i = false := by
  have h1 : (centimosDeEscudos 50000 : Int) = 24940 := by decide
  simp only [alineaA, alineaAAntesDoEuro, h1, decide_eq_true_eq, decide_eq_false_iff_not]
  exact ⟨h, Int.not_lt.mpr h'⟩

/-- By the letter in force, a coima of 100 € applied by the judge opens the recurso, but one applied
by the authority or claimed by the Ministério Público and then dropped (acquittal) opens it only
above 249,40 €. The difference comes from the conversion to euros: before it, a) and c) had the same
amount. -/
theorem assimetria_condenacao_absolvicao :
    admiteRecurso { coimaAplicada := 10000 } = true ∧
    admiteRecurso { absolvidoOuArquivado := true, coimaAdministrativa := 10000 } = false ∧
    admiteRecurso { absolvidoOuArquivado := true, coimaReclamadaPeloMP := 10000 } = false ∧
    admiteRecurso { absolvidoOuArquivado := true, coimaReclamadaPeloMP := 24941 } = true := by
  decide

/-- The request of n.º 2 opens the appeal from a sentence, not from a despacho. -/
theorem requerimento_so_da_sentenca :
    admiteRecurso { requerimentoN2 := true, relacaoAceita := true } = true ∧
    admiteRecurso { requerimentoN2 := true, relacaoAceita := true, porDespacho := true } =
      false := by
  decide

/-- The coima applied can only open the recurso by a) if it is above the limit: monotone in the coima. -/
theorem alineaA_mono (i : Item73) (c : Int) (h : i.coimaAplicada ≤ c) (h' : alineaA i = true) :
    alineaA { i with coimaAplicada := c } = true := by
  have h2 : 4940 < i.coimaAplicada := by simpa [alineaA] using h'
  simp only [alineaA, decide_eq_true_eq]
  exact Int.lt_of_lt_of_le h2 h

/-- Source: DL 433/1982 [corpo] art. 74 n.º 1 (vigor 1995-10-01). Last day to appeal: 10 days from the
sentence or despacho, or from its notification to the arguido if given without his presence; counted as CPC
art. 138 (`cont`: runs in judicial holidays). -/
def prazoRecursoRelacao (C : Cal) (cont : Bool) (decisao notificacao : Nat) (arguidoPresente : Bool) : Nat :=
  cpcEnd C cont (if arguidoPresente then decisao else notificacao) 10

/-- State of an appeal to the Relação. -/
inductive EstadoRecurso where
  | segueTramitePenal
  | retirado
  deriving DecidableEq

/-- Source: DL 433/1982 [corpo] art. 74 n.º 2, n.º 3, n.º 4 (vigor 1995-10-01). In the cases of art. 73 n.º 2 the
requerimento goes with the appeal; its decision is a preliminary question, by an unreasoned despacho, and
rejection equals withdrawal; otherwise the appeal follows the criminal procedure. -/
def estadoRecurso (casoN2 requerimentoAceite : Bool) : EstadoRecurso :=
  if casoN2 && !requerimentoAceite then .retirado else .segueTramitePenal



/-! ## Art. 80 -/

/-- Why revision is sought. -/
inductive FundamentoRevisao where
  /-- new facts or new means of proof, to the arguido's favour (n.º 2). -/
  | novosFactosOuProva
  /-- any other ground of CPP art. 449 ff.; `fundamentoDoCPP` says whether it is met. -/
  | outroDoCPP (fundamentoDoCPP : Bool)

/-- Source: DL 433/1982 [corpo] art. 80 n.º 1, n.º 2 a), b) (vigor 2002-01-01). Revision in favour of the
arguido: for new facts or evidence, not admissible if he was only fined less than 37,41 € (3741 cents), or
if five years have elapsed since the decision became definitive or res judicata; on other grounds the
conditions of the CPP apply. `fundamentoNovoDoCPP` is whether the CPP ground for new facts or evidence is
met. -/
def revisaoAFavor (f : FundamentoRevisao) (fundamentoNovoDoCPP : Bool) (apenasCoima : Bool) (coima : Cents)
    (definitiva hoje : Date) : Bool :=
  match f with
  | .novosFactosOuProva =>
      fundamentoNovoDoCPP && !(apenasCoima && decide (coima < 3741)) &&
      !decide (addMonths definitiva 60 < hoje)
  | .outroDoCPP ok => ok

/-- Source: DL 433/1982 [corpo] art. 80 n.º 3 (vigor 2002-01-01). Revision against the arguido is admissible
only if it aims at his conviction for a crime. -/
def revisaoContraArguido (visaCondenacaoPorCrime : Bool) : Bool := visaCondenacaoPorCrime

theorem revisao_cinco_anos :
    revisaoAFavor .novosFactosOuProva true false 0 ⟨2020, 1, 1⟩ ⟨2025, 1, 1⟩ = true ∧
    revisaoAFavor .novosFactosOuProva true false 0 ⟨2020, 1, 1⟩ ⟨2025, 1, 2⟩ = false := by
  decide

theorem revisao_coima_pequena :
    revisaoAFavor .novosFactosOuProva true true 3740 ⟨2020, 1, 1⟩ ⟨2021, 1, 1⟩ = false ∧
    revisaoAFavor .novosFactosOuProva true true 3741 ⟨2020, 1, 1⟩ ⟨2021, 1, 1⟩ = true ∧
    revisaoAFavor .novosFactosOuProva true false 0 ⟨2020, 1, 1⟩ ⟨2021, 1, 1⟩ = true := by
  decide

/-! ## Art. 82 and 90 -/

/-- Source: DL 433/1982 [corpo] art. 82 n.º 1, n.º 2 (vigor 1995-10-01). The authority's decision applying a
coima or accessory sanction lapses when the arguido is convicted in criminal proceedings for the same
fact, or when the final decision of those proceedings is incompatible with it. -/
def caducaDecisao (condenadoPeloMesmoFacto decisaoCriminalIncompativel : Bool) : Bool :=
  condenadoPeloMesmoFacto || decisaoCriminalIncompativel

/-- Result of n.º 3: how an amount paid as coima is applied. -/
structure Imputacao where
  naMulta : Int
  nasCustas : Int
  restituido : Int
  deriving DecidableEq, Repr

/-- Source: DL 433/1982 [corpo] art. 82 n.º 3 (vigor 1995-10-01). Sums paid as coima go, in order of priority,
to the multa and to the procedural costs and, where applicable, are refunded. The order of the sentence is
read as the order of priority: multa, then custas, then refund of the rest. -/
def imputaPagamento (pago multa custas : Int) : Imputacao :=
  let m := min pago multa
  let c := min (pago - m) custas
  ⟨m, c, pago - m - c⟩

theorem imputa_soma (pago multa custas : Int) (h0 : 0 ≤ pago) (h1 : 0 ≤ multa) (h2 : 0 ≤ custas) :
    (imputaPagamento pago multa custas).naMulta + (imputaPagamento pago multa custas).nasCustas +
      (imputaPagamento pago multa custas).restituido = pago ∧
    0 ≤ (imputaPagamento pago multa custas).restituido ∧
    (imputaPagamento pago multa custas).naMulta ≤ multa ∧
    (imputaPagamento pago multa custas).nasCustas ≤ custas := by
  unfold imputaPagamento; dsimp only; simp only [Int.min_def]; (repeat' split) <;> omega

/-- The refund happens only once multa and custas are covered. -/
theorem restituicao_so_depois (pago multa custas : Int) (h0 : 0 ≤ pago) (h1 : 0 ≤ multa) (h2 : 0 ≤ custas)
    (h : 0 < (imputaPagamento pago multa custas).restituido) :
    (imputaPagamento pago multa custas).naMulta = multa ∧
    (imputaPagamento pago multa custas).nasCustas = custas := by
  unfold imputaPagamento at *; dsimp only at *; simp only [Int.min_def] at *; (repeat' split at *) <;> omega

/-- Source: DL 433/1982 [corpo] art. 82 n.º 4 (vigor 1995-10-01). The criminal sentence or decision must refer to
the effects of n.ºs 1, 2 and 3. -/
def sentencaRefereEfeitos (refereEfeitos : Bool) : Bool := refereEfeitos

/-- State of the execution of a coima or accessory sanction. -/
inductive EstadoExecucao where
  | extinta | caducada | suspensa | exequivel
  deriving DecidableEq, Repr

/-- Source: DL 433/1982 [corpo] art. 90 n.º 1, n.º 2, n.º 3 (vigor 1995-10-01). Execution is extinguished by the
death of the arguido; the court declares the caducity when a criminal decision is incompatible (n.º 3, with
art. 82 n.º 1-2); it is suspended while there is an accusation in criminal proceedings for the same fact.
Death comes first, then caducity, then suspension. -/
def estadoExecucao (morreu declaradaCaducidade acusacaoCriminalMesmoFacto : Bool) : EstadoExecucao :=
  if morreu then .extinta
  else if declaradaCaducidade then .caducada
  else if acusacaoCriminalMesmoFacto then .suspensa
  else .exequivel

/-- Who sets the declaration of caducity in motion. -/
inductive Requerente where | oficioso | ministerioPublico | arguido | outro

/-- Source: DL 433/1982 [corpo] art. 90 n.º 3 (vigor 1995-10-01). The court of execution declares the caducity
ex officio or at the request of the Ministério Público or of the arguido. -/
def podeDeclararCaducidade : Requerente → Bool
  | .outro => false | _ => true


/-! ## Art. 93 and 95 -/

/-- Stages in which a taxa de justiça may arise. -/
inductive Ato where
  | processoAdministrativo
  | impugnacaoJudicial
  | decisaoJudicial (desfavoravelAoArguido : Bool)

/-- Source: DL 433/1982 [corpo] art. 93 n.º 1, n.º 2, n.º 3 (vigor 2002-01-01). No taxa de justiça for the
administrative process nor for the judicial challenge; every judicial decision unfavourable to the arguido
gives rise to it (the text says nothing of favourable decisions: none).

Only the letter of the RGCO: since 2009 the challenge may cost 1 UC (RCP art. 8 n.º 7; see the
header). -/
def devidaTaxa : Ato → Bool
  | .decisaoJudicial true => true
  | _ => false

/-- Source: DL 433/1982 [corpo] art. 93 n.º 4 (vigor 2002-01-01). The taxa is between 0,75 € (75 cents) and
374,10 € (37410 cents), set according to the offender's economic situation and the complexity of the process
(`criteriosRespeitados`).

Only the letter of the RGCO: since 2009 the limits are those of table III of the RCP (see the
header). -/
def taxaConforme (t : Cents) (criteriosRespeitados : Bool) : Bool :=
  decide (75 ≤ t ∧ t ≤ 37410) && criteriosRespeitados



/-- Source: DL 433/1982 [corpo] art. 95 n.º 1 and art. 60 (vigor 1995-10-01). Last day to challenge
the authority's decision on costs: 10 days from knowing it, suspended on Saturdays, Sundays and
holidays, with the end moved to the next open day. -/
def prazoImpugnacaoCustas (C : Cal) (conhecimento : Nat) : Nat :=
  roll C.opn (addC C.biz conhecimento 10)

/-- Known on Monday 2026-03-02 and with no holiday, the 10 days end on 2026-03-16, not on the 12th.
-/
theorem prazoImpugnacaoCustas_segunda :
    prazoImpugnacaoCustas ⟨fun _ => false, fun _ => false, fun _ => false⟩
        (Date.toDays ⟨2026, 3, 2⟩) =
      Date.toDays ⟨2026, 3, 16⟩ := by
  decide +kernel

/-- Source: DL 433/1982 [corpo] art. 95 n.º 2 (vigor 1995-10-01). From the decision of the tribunal da comarca
there is appeal to the Relação only if the amount exceeds that court's alçada (a parameter). -/
def recursoCustasParaRelacao (montante alcada : Cents) : Bool := decide (alcada < montante)


end Law.Acts.DL_433_1982.P001
