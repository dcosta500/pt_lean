import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 34/2004 (acesso ao direito e aos tribunais), batch 001

## Articles formalized
* art. 8-A (apreciação da insuficiência económica): n.ºs 1, 2, 6, 7, 8.
* art. 8-B (prova da insuficiência económica): n.ºs 2, 3, 4.
* art. 11 (caducidade), art. 13 (aquisição de meios económicos suficientes): n.ºs 1, 2.
* art. 16 (modalidades): n.ºs 1, 2, 3, 4, 6, 7.
* art. 24 (autonomia do procedimento): n.ºs 2 to 5.
* art. 25 (prazo e ato tácito): n.ºs 1 to 4.
* art. 27 (impugnação judicial), art. 29 (alcance da decisão final): n.ºs 1, 2, 4, 5.
* art. 33 (prazo de propositura), art. 34 (escusa), art. 36 (encargos): n.ºs 2, 3.
* art. 42 (dispensa de patrocínio), art. 45 (profissionais forenses): n.º 1 b), g), h), i), j), l).

## Modelling choices and readings
* The thresholds of art. 8-A n.º 2 are "limiares a definir por decreto regulamentar": they are inputs, in
  milli-multiples of the IAS (`Limiares`). The text does not say whether a limit value belongs to the lower or the upper
  band; we take "income <= limit" as the lower band (an assumption, not in the text).
* Art. 8-A n.º 6: "o requerente ou qualquer membro do seu agregado familiar sejam titulares" is read as one aggregate
  over all holders (`patrimonioExcede`); the per-holder reading is `patrimonioExcedePorTitular` and the two differ
  (`patrimonio_leituras_diferem`).
* Art. 8-A n.º 7: the restriction to the applicant's own income needs the applicant's request in both of its limbs
  ("desde que ele o solicite").
* Art. 8-B n.º 3: the suspension of the period for the tacit act runs from the notification until the elements are
  delivered, or until the end of the 10 days if they are not (`suspensaoActoTacito`).
* Art. 25 n.º 1: the 30 days are continuous; the 8-B suspension is added; a closing day moves the end to the next open
  day (`fechado` is an input calendar). A decision made on the last day is in time; the tacit act exists from the next
  day if no decision was made by then.
* "Dias" with no further qualification (art. 8-B n.º 3, art. 24 n.º 3, art. 34 n.º 4,
  art. 42 n.º 2,
  art. 45 n.º 1 h)) are plain day counts; the day of the triggering event is day 0 and the period ends that many days
  later. Days are plain naturals, not calendar dates, except where years or months are counted.
* Art. 27 n.º 1: the challenge is delivered at the social security service and art. 37 applies the
  Código do Procedimento Administrativo, so the 15 days are working days (its art. 87; `cpaEnd`).
  The other reading: they are a procedural period, which art. 38 sends to the lei processual civil,
  so they are continuous and suspended during the judicial holidays (`cpcEnd`).
* Art. 27 n.º 3: the 10 days are the service's, still in its procedure, so they are working days too
  (`cpaEnd`), with the same other reading.
* Art. 33 n.º 1: the patrono brings the action in court, so the end passes from a Sunday, a holiday
  or the judicial holidays (Código Civil, arts. 279 e) and 296; `ccEndJuizo`). Two other readings:
  the application may be filed during the judicial holidays, so they are not equated to Sundays; or
  it is a procedural period (art. 38), suspended during them.
* Art. 11 n.º 1 b): the year is how long the benefit lasts, and not a period to sue, so its end does
  not pass.
* Art. 11 n.º 1 b) and art. 13 n.º 1: years are counted with `addYears` (the same day; 29 February becomes 28 February
  in a non-leap year); a year "decorre" when the date is strictly after the anniversary. Art. 11 n.º 2 speaks of
  "honorários de patrono", read as the modalities b) and e) of art. 16 ("compensação de patrono").
* Art. 16 n.º 2: the annual relevant income is compared directly with 1,5 times the IAS value supplied by the caller;
  the text does not say in what period unit the IAS is expressed there, so the caller supplies it in the same unit as
  the annual income. The monthly instalment is exact only as a fraction (`denomPrestacao`); `prestacaoMensal` truncates,
  the statute prescribes no rounding.
* Art. 16 n.º 3/4: an instalment falling due on or before the fourth anniversary of the (last) final decision is
  still demandable; with no final decision yet the four years have not started.
* Art. 24 n.º 3: payment is due 10 days from the notification of the definitive decision; what is due is the whole fee
  after a refusal and the first instalment after a grant of phased payment (a reading of an awkward sentence).
  The cominação of art. 467.º n.º 5 CPC is not modelled. Art. 24 n.º 5: the period starts again in full.
* Art. 29 n.º 4: the sum owed to the IGFEJ is the "quantia prevista no n.º 2 do artigo 36.º"; art. 36 n.º 2 in the
  current text contains no amount (it only provides for annual updating), so the amount is not modelled.
* Art. 29 n.º 5: a grant without phasing is not mentioned in alíneas b) and c); no payment is then due (`nada`).
* Art. 45 n.º 1 j): "até ao termo do mês seguinte àquele em que é devido": the last day of the following month.

## Findings
None.

## Left out
Art. 8-A n.ºs 3, 4, 5 (references to other acts and a fee fixed by portaria). Art. 8-B n.º 1. Art. 13 n.ºs 3 to 6.
Art. 16 n.º 5. Art. 24 n.º 1. Art. 25 n.º 5. Art. 29 n.º 3 (revoked). Art. 36 n.º 1. Art. 42 n.º 5 (revoked).
Art. 45 n.º 1 a), c), d), e), f), n.º 2, and n.ºs 3 to 5 (revoked). Art. 33 n.º 2 (discretionary prolongation) is only an
input of the length of the extension; art. 34 n.º 6 (same rules for supervening circumstances) is not separate.
-/

namespace Law.Acts.Lei_34_2004.P001

open Law
open Law.Prazos (calendario cpaEnd ccEndJuizo addC_mono_s roll_mono)


/-- `t` plus `n` years: same day and month; 29 February in a non-leap target year becomes 28 February. -/
def addYears (t : Date) (n : Nat) : Date :=
  let y := t.y + n
  ⟨y, t.m, if t.m == 2 && t.d == 29 && !Date.isLeap y then 28 else t.d⟩

/-! ## Art. 16: modalities of apoio judiciário -/

/-- The seven modalities of art. 16 n.º 1, in the order of alíneas a) to g). -/
inductive Modalidade
  | dispensaTaxa | patrono | defensor | faseadoTaxa | faseadoPatrono | faseadoDefensor | agenteExecucao
  deriving DecidableEq, Repr

/-- Source: Lei 34/2004 [decreto] art. 16 n.º 1 (vigor 2008-01-01). The modalities d), e), f) are the phased-payment ones. -/
def Modalidade.faseada : Modalidade → Bool
  | .faseadoTaxa | .faseadoPatrono | .faseadoDefensor => true
  | _ => false

/-- Source: Lei 34/2004 [decreto] art. 16 n.º 6 (vigor 2008-01-01). A legal person cannot be granted any of the modalities d) to f). -/
def modalidadeAdmissivel (pessoaColectiva : Bool) (m : Modalidade) : Bool :=
  !(pessoaColectiva && m.faseada)

/-- Source: Lei 34/2004 [decreto] art. 16 n.º 2 (vigor 2008-01-01). Denominator of the monthly instalment: 72 if the annual relevant income is at most 1,5 IAS, else 36. -/
def denomPrestacao (ias rendAnual : Cents) : Nat :=
  if 2 * rendAnual ≤ 3 * ias then 72 else 36

/-- Source: Lei 34/2004 [decreto] art. 16 n.º 2 (vigor 2008-01-01). Monthly instalment of the phased modalities: annual relevant income divided by the denominator (truncated; the text prescribes no rounding). -/
def prestacaoMensal (ias rendAnual : Cents) : Int :=
  rendAnual / (denomPrestacao ias rendAnual : Int)

/-- The latest of a list of dates, if any. -/
def ultimaData (ds : List Date) : Option Date :=
  ds.foldl (fun acc d => match acc with
    | none => some d
    | some m => if m < d then some d else some m) none

/-- Source: Lei 34/2004 [decreto] art. 16 n.º 3 e 4 (vigor 2008-01-01). An instalment falling due after four years from the (last) final decision of the causes concerned is not demandable. -/
def prestacaoExigivel (vencimento : Date) (transitosEmJulgado : List Date) : Bool :=
  match ultimaData transitosEmJulgado with
  | none => true
  | some t => decide (vencimento ≤ addYears t 4)

/-- Source: Lei 34/2004 [decreto] art. 16 n.º 7 (vigor 2008-01-01). Legal aid covers the cross-border specific costs when the applicant resides in another EU member state and Portuguese courts have jurisdiction. -/
def cobreEncargosTransfronteiricos (residenteOutroEstadoUE tribunaisPortuguesesCompetentes : Bool) : Bool :=
  residenteOutroEstadoUE && tribunaisPortuguesesCompetentes

/-- Doubling at the cliff: whoever has annual income above 1,5 IAS pays a monthly instalment of 1/36 of it, which is
more than twice the instalment of 1/72 paid by anyone at or below the limit (the denominator halves, income is larger). -/
theorem prestacao_degrau (ias a a' : Int) (ha : 0 ≤ a) (h1 : 2 * a ≤ 3 * ias) (h2 : 3 * ias < 2 * a') :
    a * (denomPrestacao ias a' : Int) < a' * (denomPrestacao ias a : Int) ∧
    denomPrestacao ias a' = 36 ∧ denomPrestacao ias a = 72 := by
  have e1 : denomPrestacao ias a = 72 := by unfold denomPrestacao; simp [h1]
  have e2 : denomPrestacao ias a' = 36 := by unfold denomPrestacao; simp; omega
  rw [e1, e2]
  refine ⟨?_, rfl, rfl⟩
  show a * ((36 : Nat) : Int) < a' * ((72 : Nat) : Int)
  push_cast
  omega

/-- A second cause decided later postpones the end of the four years: an instalment due after four years from the first
decision is still demandable if a later final decision exists. -/
example : prestacaoExigivel ⟨2030, 1, 1⟩ [⟨2025, 1, 1⟩] = false ∧
    prestacaoExigivel ⟨2030, 1, 1⟩ [⟨2025, 1, 1⟩, ⟨2027, 6, 1⟩] = true := by decide

/-! ## Art. 8-A: assessment of economic insufficiency -/

/-- The three outcomes of art. 8-A n.º 1 a), b), c). -/
inductive Escalao
  | semCondicoes        -- a) cannot bear any amount of the costs of a case
  | taxaConsulta        -- b) can bear a consultation fee, but not the costs of a case at once
  | semInsuficiencia    -- c) not economically insufficient
  deriving DecidableEq, Repr

/-- Order of the outcomes: 0 is the most protected. -/
def Escalao.rank : Escalao → Nat
  | .semCondicoes => 0
  | .taxaConsulta => 1
  | .semInsuficiencia => 2

/-- The thresholds to be set by decreto regulamentar (art. 8-A n.º 2), in thousandths of the IAS. -/
structure Limiares where
  semCondicoes : Int
  taxaConsulta : Int
  deriving Repr

/-- Source: Lei 34/2004 [decreto] art. 8-A n.º 1 e 2 (vigor 1900-01-01). Band of the mean monthly income of the household against thresholds that are multiples of the IAS. -/
def escalaoRendimento (ias : Cents) (l : Limiares) (rendMensal : Cents) : Escalao :=
  if rendMensal * 1000 ≤ ias * l.semCondicoes then .semCondicoes
  else if rendMensal * 1000 ≤ ias * l.taxaConsulta then .taxaConsulta
  else .semInsuficiencia

/-- Source: Lei 34/2004 [decreto] art. 8-A n.º 1 a) e b) (vigor 1900-01-01). Whether an execution agent is attributed: in bands a) and b). -/
def temAgenteExecucao : Escalao → Bool
  | .semCondicoes | .taxaConsulta => true
  | .semInsuficiencia => false

/-- Legal consultation regime. -/
inductive Consulta | gratuita | comTaxaPrevia | semApoio
  deriving DecidableEq, Repr

/-- Source: Lei 34/2004 [decreto] art. 8-A n.º 1 a) e b) (vigor 1900-01-01). Free consultation in band a), consultation against a prior fee in band b). -/
def consultaJuridica : Escalao → Consulta
  | .semCondicoes => .gratuita
  | .taxaConsulta => .comTaxaPrevia
  | .semInsuficiencia => .semApoio

/-- Source: Lei 34/2004 [decreto] art. 8-A n.º 1 b) (vigor 1900-01-01). Only band b) gets phased-payment apoio judiciário. -/
def temPagamentoFaseado : Escalao → Bool
  | .taxaConsulta => true
  | _ => false

/-- Source: Lei 34/2004 [decreto] art. 8-A n.º 6 (vigor 1900-01-01). Bank credits plus listed securities of the applicant and the household members (one entry per holder), added together, above 24 times the IAS. -/
def patrimonioExcede (ias : Cents) (porTitular : List Cents) : Bool :=
  decide (24 * ias < porTitular.sum)

/-- Alternative reading of art. 8-A n.º 6: some single holder alone has more than 24 times the IAS. -/
def patrimonioExcedePorTitular (ias : Cents) (porTitular : List Cents) : Bool :=
  porTitular.any (fun x => decide (24 * ias < x))

/-- Source: Lei 34/2004 [decreto] art. 8-A n.º 7 (vigor 1900-01-01). Income taken into account: only the applicant's (or with some members) when there is a justified exception or a dispute with a member and the applicant asks; otherwise the whole household's. -/
def rendimentoConsiderado (agregado restrito : Cents) (excecionalJustificado litigioComMembro solicitou : Bool) : Cents :=
  if (excecionalJustificado || litigioComMembro) && solicitou then restrito else agregado

/-- Source: Lei 34/2004 [decreto] art. 8-A n.º 6 e 7 (vigor 1900-01-01). Band after the asset ceiling (which overrides the income) and the choice of relevant income. -/
def escalaoCalculado (ias : Cents) (l : Limiares) (agregado restrito : Cents)
    (excecionalJustificado litigioComMembro solicitou : Bool) (porTitular : List Cents) : Escalao :=
  if patrimonioExcede ias porTitular then .semInsuficiencia
  else escalaoRendimento ias l (rendimentoConsiderado agregado restrito excecionalJustificado litigioComMembro solicitou)

/-- A despacho of the head of the social security service (art. 8-A n.º 8). -/
structure Despacho where
  /-- the head considers the criteria lead to a manifest denial of access to law and courts -/
  entendeNegacaoManifesta : Bool
  fundamentado : Bool
  delegado : Bool
  deriving Repr

/-- Source: Lei 34/2004 [decreto] art. 8-A n.º 8 (vigor 1900-01-01). The departure from the criteria is valid only if the head found a manifest denial, with a specially reasoned despacho, not delegated. -/
def despachoValido (d : Despacho) : Bool :=
  d.entendeNegacaoManifesta && d.fundamentado && !d.delegado

/-- Source: Lei 34/2004 [decreto] art. 8-A n.º 8 (vigor 1900-01-01). Final band: the decision of a valid despacho replaces the one the criteria give. -/
def escalaoFinal (calculado : Escalao) (despacho : Option (Despacho × Escalao)) : Escalao :=
  match despacho with
  | some (d, e) => if despachoValido d then e else calculado
  | none => calculado

/-- With ordered thresholds, a higher income never lands in a more protected band. -/
theorem escalao_monotono (ias : Int) (l : Limiares) (h0 : 0 ≤ ias) (hl : l.semCondicoes ≤ l.taxaConsulta)
    (r r' : Int) (h : r ≤ r') :
    (escalaoRendimento ias l r).rank ≤ (escalaoRendimento ias l r').rank := by
  have key : ias * l.semCondicoes ≤ ias * l.taxaConsulta := Int.mul_le_mul_of_nonneg_left hl h0
  unfold escalaoRendimento
  generalize ias * l.semCondicoes = A at key ⊢
  generalize ias * l.taxaConsulta = B at key ⊢
  by_cases c1 : r * 1000 ≤ A <;> by_cases c2 : r * 1000 ≤ B <;>
  by_cases c3 : r' * 1000 ≤ A <;> by_cases c4 : r' * 1000 ≤ B <;>
  simp [c1, c2, c3, c4, Escalao.rank] <;> omega

/-- If the decreto regulamentar sets the second threshold no higher than the first, band b) is empty. -/
theorem taxaConsulta_inalcancavel (ias : Int) (l : Limiares) (h0 : 0 ≤ ias)
    (hl : l.taxaConsulta ≤ l.semCondicoes) (r : Int) :
    escalaoRendimento ias l r ≠ .taxaConsulta := by
  have key : ias * l.taxaConsulta ≤ ias * l.semCondicoes := Int.mul_le_mul_of_nonneg_left hl h0
  unfold escalaoRendimento
  generalize ias * l.semCondicoes = A at key ⊢
  generalize ias * l.taxaConsulta = B at key ⊢
  by_cases c1 : r * 1000 ≤ A <;> by_cases c2 : r * 1000 ≤ B <;>
  simp [c1, c2] <;> omega

/-- The asset ceiling overrides income entirely: above it, no income however low gives any protection. -/
theorem patrimonio_prevalece (ias : Int) (l : Limiares) (ag re : Int) (e l' s : Bool) (ts : List Int)
    (h : patrimonioExcede ias ts = true) :
    escalaoCalculado ias l ag re e l' s ts = .semInsuficiencia := by
  simp [escalaoCalculado, h]

theorem soma_nao_negativa (xs : List Int) (hn : ∀ x ∈ xs, 0 ≤ x) : 0 ≤ xs.sum := by
  induction xs with
  | nil => simp
  | cons y ys ih =>
    have h1 : 0 ≤ y := hn y (by simp)
    have h2 := ih (fun z hz => hn z (List.mem_cons_of_mem _ hz))
    rw [List.sum_cons]; omega

/-- With non-negative holdings, one holder above the ceiling implies the aggregate is above it. -/
theorem patrimonio_porTitular_implica_agregado (ias : Int) (ts : List Int) (hn : ∀ x ∈ ts, 0 ≤ x)
    (h : patrimonioExcedePorTitular ias ts = true) : patrimonioExcede ias ts = true := by
  unfold patrimonioExcedePorTitular at h
  unfold patrimonioExcede
  induction ts with
  | nil => simp at h
  | cons x xs ih =>
    have hx : 0 ≤ x := hn x (by simp)
    have hxs : ∀ y ∈ xs, 0 ≤ y := fun y hy => hn y (List.mem_cons_of_mem _ hy)
    have s0 := soma_nao_negativa xs hxs
    simp only [List.any_cons, Bool.or_eq_true, decide_eq_true_eq] at h
    simp only [List.sum_cons, decide_eq_true_eq]
    show 24 * ias < x + xs.sum
    rcases h with h | h
    · have h' : 24 * ias < x := h
      omega
    · have := ih hxs (by simpa using h)
      simp only [decide_eq_true_eq] at this
      have h' : 24 * ias < xs.sum := this
      omega

/-- The two readings of art. 8-A n.º 6 differ: two holders with 15 000 € each, IAS 1 000 €, ceiling 24 000 €: the aggregate reading
denies insufficiency, the per-holder reading does not. -/
theorem patrimonio_leituras_diferem :
    patrimonioExcede 100000 [1500000, 1500000] = true ∧ patrimonioExcedePorTitular 100000 [1500000, 1500000] = false := by
  decide

/-! ## Art. 8-B: proof of economic insufficiency -/

/-- Source: Lei 34/2004 [decreto] art. 8-B n.º 2 (vigor 1900-01-01). Authorisation to access bank records may be requested by the head of the service only where there is doubt. -/
def autorizacaoBancariaSolicitavel (duvida solicitadaPeloDirigenteMaximo : Bool) : Bool :=
  duvida && solicitadaPeloDirigenteMaximo

/-- Source: Lei 34/2004 [decreto] art. 8-B n.º 3 (vigor 1900-01-01). Last day for the applicant to deliver the missing proof: 10 days after the notification. -/
def prazoProva (notificacao : Nat) : Nat := notificacao + 10

/-- Source: Lei 34/2004 [decreto] art. 8-B n.º 3 e 4 (vigor 1900-01-01). All missing elements delivered within the 10 days. -/
def provaEntregueEmTempo (notificacao : Nat) (entrega : Option Nat) (completa : Bool) : Bool :=
  completa && (match entrega with
    | some e => decide (e ≤ prazoProva notificacao)
    | none => false)

/-- Result of the missing-proof procedure. -/
inductive Seguimento | prosseguir | notificar | indeferir
  deriving DecidableEq, Repr

/-- Source: Lei 34/2004 [decreto] art. 8-B n.º 3 e 4 (vigor 1900-01-01). Missing elements: first a notification expressly warning of the cominação; if not complied with in 10 days, refusal with no further notification. -/
def seguimentoProva (faltamElementos notificadoComCominacao entregueEmTempo : Bool) : Seguimento :=
  if !faltamElementos then .prosseguir
  else if !notificadoComCominacao then .notificar
  else if entregueEmTempo then .prosseguir else .indeferir

/-- Source: Lei 34/2004 [decreto] art. 8-B n.º 3 (vigor 1900-01-01). Days during which the period for the tacit act is suspended: from the notification until delivery, or the whole 10 days if nothing is delivered in time. -/
def suspensaoActoTacito (notificacao : Nat) (entrega : Option Nat) (completa : Bool) : Nat :=
  if provaEntregueEmTempo notificacao entrega completa then
    (match entrega with | some e => e - notificacao | none => 10)
  else 10

/-- The suspension never exceeds 10 days. -/
theorem suspensao_maxima (n : Nat) (e : Option Nat) (c : Bool) : suspensaoActoTacito n e c ≤ 10 := by
  unfold suspensaoActoTacito provaEntregueEmTempo prazoProva
  cases e with
  | none => simp
  | some v =>
    by_cases hc : (c && decide (v ≤ n + 10)) = true
    · have h2 : v ≤ n + 10 := (by simpa using hc : c = true ∧ v ≤ n + 10).2
      simp only [hc, if_true]
      omega
    · simp [hc]

/-- A refusal under n.º 4 needs a prior notification with the warning: without it the service must notify. -/
theorem sem_cominacao_nao_indefere (f e : Bool) : seguimentoProva f false e ≠ .indeferir := by
  unfold seguimentoProva; cases f <;> simp

/-! ## Art. 25: deadline and tacit act -/

/-- Source: Lei 34/2004 [decreto] art. 25 n.º 1 (vigor 2008-01-01). If the day is closed, move to the next day (up to `n` steps; the caller gives a fuel larger than any closing run). -/
def proximoDiaAberto (fechado : Nat → Bool) : Nat → Nat → Nat
  | d, 0 => d
  | d, n + 1 => if fechado d then proximoDiaAberto fechado (d + 1) n else d

/-- Source: Lei 34/2004 [decreto] art. 25 n.º 1 (vigor 2008-01-01). End of the 30 continuous days (plus the 8-B suspension), moved to the first open day; judicial holidays do not suspend it. -/
def termoDecisao (fechado : Nat → Bool) (entrada suspensao : Nat) : Nat :=
  proximoDiaAberto fechado (entrada + 30 + suspensao) 366

/-- Source: Lei 34/2004 [decreto] art. 25 n.º 2 (vigor 2008-01-01). Tacitly granted when the period has ended without a decision made within it. -/
def deferidoTacitamente (fechado : Nat → Bool) (entrada suspensao : Nat) (decisao : Option Nat) (hoje : Nat) : Bool :=
  decide (termoDecisao fechado entrada suspensao < hoje) &&
    !(match decisao with | some d => decide (d ≤ termoDecisao fechado entrada suspensao) | none => false)

/-- Who must ask for the appointment of a patrono after the tacit act. -/
inductive Solicitante | tribunalPedeOrdem | interessado
  deriving DecidableEq, Repr

/-- Source: Lei 34/2004 [decreto] art. 25 n.º 3 (vigor 2008-01-01). Pending action: the court asks the Ordem dos Advogados; otherwise the interested party does. -/
def quemSolicitaNomeacao (pedidoNaPendenciaDeAccao : Bool) : Solicitante :=
  if pedidoNaPendenciaDeAccao then .tribunalPedeOrdem else .interessado

/-- Source: Lei 34/2004 [decreto] art. 25 n.º 4 (vigor 2008-01-01). Social security answers the confirmation within two working days. -/
def confirmacaoEmTempo (diasUteisParaResponder : Nat) : Bool := decide (diasUteisParaResponder ≤ 2)

theorem proximoDiaAberto_ge (f : Nat → Bool) (n d : Nat) : d ≤ proximoDiaAberto f d n := by
  induction n generalizing d with
  | zero => simp [proximoDiaAberto]
  | succ n ih =>
    simp only [proximoDiaAberto]
    split
    · have := ih (d + 1); omega
    · exact Nat.le_refl _

/-- If there is an open day within `n` days, the roll-forward ends on an open day. -/
theorem proximoDiaAberto_aberto (f : Nat → Bool) (n : Nat) :
    ∀ d, (∃ k, k ≤ n ∧ f (d + k) = false) → f (proximoDiaAberto f d n) = false := by
  induction n with
  | zero =>
    intro d ⟨k, hk, h⟩
    have : k = 0 := by omega
    subst this; simpa [proximoDiaAberto] using h
  | succ n ih =>
    intro d ⟨k, hk, h⟩
    simp only [proximoDiaAberto]
    split
    · next hc =>
      apply ih
      cases k with
      | zero => simp_all
      | succ k =>
        refine ⟨k, ?_, ?_⟩
        · exact Nat.le_of_succ_le_succ hk
        · rw [show d + 1 + k = d + (k + 1) by omega]; exact h
    · next hc => simpa using hc

/-- Without closing days the term is exactly entrada + 30 + suspension (at most 40 days after entry). -/
theorem termo_sem_encerramento (entrada s : Nat) (hs : s ≤ 10) :
    termoDecisao (fun _ => false) entrada s = entrada + 30 + s ∧ termoDecisao (fun _ => false) entrada s ≤ entrada + 40 := by
  have : ∀ n d, proximoDiaAberto (fun _ => false) d n = d := by
    intro n d; cases n <;> simp [proximoDiaAberto]
  simp only [termoDecisao, this]
  exact ⟨trivial, by omega⟩

/-- A decision made on or before the end of the period prevents the tacit act. -/
theorem decisao_em_tempo_impede_tacito (f : Nat → Bool) (entrada s d hoje : Nat)
    (h : d ≤ termoDecisao f entrada s) : deferidoTacitamente f entrada s (some d) hoje = false := by
  simp [deferidoTacitamente, h]

/-! ## Art. 11: caducidade; art. 13: later means -/

/-- Source: Lei 34/2004 [decreto] art. 11 n.º 1 a) (vigor 1900-01-01). Lapses on death or extinction, unless the successors in the habilitação join the application copy and it is granted. -/
def caducaPorExtincao (faleceuOuExtinta sucessoresJuntaramEDeferido : Bool) : Bool :=
  faleceuOuExtinta && !sucessoresJuntaramEDeferido

/-- Source: Lei 34/2004 [decreto] art. 11 n.º 1 b) (vigor 1900-01-01). Lapses when more than one year after the grant passes with no consultation given or action filed, for a reason attributable to the applicant. -/
def caducaPorInaccao (concessao hoje : Date) (consultaOuAccao imputavelAoRequerente : Bool) : Bool :=
  !consultaOuAccao && imputavelAoRequerente && decide (addYears concessao 1 < hoje)

/-- Source: Lei 34/2004 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The modalities of nomination and (phased) payment of the patrono are incompatible with patrocínio by the Ministério Público under the Código de Processo do Trabalho. -/
def incompativelComPatrocinioMP (m : Modalidade) (patrocinioMP : Bool) : Bool :=
  patrocinioMP && (m == .patrono || m == .faseadoPatrono)

/-- Source: Lei 34/2004 [decreto] art. 13 n.º 1 (vigor 1900-01-01). An action to collect is to be brought if the person had sufficient means at the request, or acquired them during the case or within four years after its end. -/
def acaoCobrancaDevida (suficientesAoPedido : Bool) (pedido : Date) (aquisicaoDeMeios : Option Date)
    (fimDaCausa : Option Date) : Bool :=
  suficientesAoPedido ||
    (match aquisicaoDeMeios with
     | none => false
     | some a => decide (pedido ≤ a) &&
         (match fimDaCausa with
          | none => true
          | some f => decide (a ≤ addYears f 4)))

/-- Source: Lei 34/2004 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Sufficient means are presumed from winning the case, even in part, unless what is obtained cannot by nature or value count under art. 8. -/
def presumeMeiosSuficientes (venceuAindaQueEmParte naoRelevanteParaInsuficiencia : Bool) : Bool :=
  venceuAindaQueEmParte && !naoRelevanteParaInsuficiencia

/-- The four-year window includes the fourth anniversary of the end of the case and excludes the next day. -/
example : acaoCobrancaDevida false ⟨2020, 1, 1⟩ (some ⟨2028, 3, 1⟩) (some ⟨2024, 3, 1⟩) = true ∧
    acaoCobrancaDevida false ⟨2020, 1, 1⟩ (some ⟨2028, 3, 2⟩) (some ⟨2024, 3, 1⟩) = false := by decide

/-- During the case there is no time limit on the acquisition of means (n.º 1). -/
theorem cobranca_durante_causa (p a : Date) (h : p ≤ a) :
    acaoCobrancaDevida false p (some a) none = true := by
  simp [acaoCobrancaDevida, h]

/-! ## Art. 24: autonomy of the procedure -/

/-- Source: Lei 34/2004 [decreto] art. 24 n.º 2 (vigor 2008-01-01). In the cases of art. 467.º n.º 4 CPC, or with an impugnação pending, the plaintiff who wants dispensa or phased payment of the fee must attach proof of the request to the initial petition. -/
def deveJuntarComprovativoDoPedido (caso467n4 impugnacaoPendente : Bool) (m : Modalidade) : Bool :=
  (caso467n4 || impugnacaoPendente) && (m == .dispensaTaxa || m == .faseadoTaxa)

/-- Outcome of the application as it concerns payment. -/
inductive DecisaoApoio | indeferido | deferidoFaseado | deferidoSemFaseamento
  deriving DecidableEq, Repr

/-- What must be paid. -/
inductive Pagar | taxaCompleta | primeiraPrestacao | nada
  deriving DecidableEq, Repr

/-- Source: Lei 34/2004 [decreto] art. 24 n.º 3 (vigor 2008-01-01). Fee in full after a definitive refusal, first instalment when phased payment is granted; none otherwise. -/
def devidoAposDecisao : DecisaoApoio → Pagar
  | .indeferido => .taxaCompleta
  | .deferidoFaseado => .primeiraPrestacao
  | .deferidoSemFaseamento => .nada

/-- Source: Lei 34/2004 [decreto] art. 24 n.º 3 (vigor 2008-01-01). Last day of payment: 10 days from the notification of the definitive decision. -/
def prazoPagamentoAposDecisao (notificacao : Nat) : Nat := notificacao + 10

/-- Source: Lei 34/2004 [decreto] art. 24 n.º 4 (vigor 2008-01-01). A running period is interrupted by filing proof of the request, when the request is made during a pending action and a patrono is sought. -/
def prazoInterrompido (pedidoNaPendencia pedePatrono juntouComprovativo : Bool) : Bool :=
  pedidoNaPendencia && pedePatrono && juntouComprovativo

/-- How the administrative procedure on the patrono ended. -/
inductive Desfecho
  | patronoNomeado (notificacaoAoPatrono : Nat)
  | nomeacaoIndeferida (notificacaoAoRequerente : Nat)
  deriving Repr

/-- Source: Lei 34/2004 [decreto] art. 24 n.º 5 (vigor 2008-01-01). The interrupted period starts again from the notification to the patrono of the appointment, or to the applicant of the refusal. -/
def inicioNovoPrazo : Desfecho → Nat
  | .patronoNomeado d => d
  | .nomeacaoIndeferida d => d

/-- Source: Lei 34/2004 [decreto] art. 24 n.º 5 (vigor 2008-01-01). A new full period of `duracao` days after an interruption ends `duracao` days after the restart, whatever part was used before. -/
def novoTermo (d : Desfecho) (duracao : Nat) : Nat := inicioNovoPrazo d + duracao

/-! ## Art. 27: judicial challenge -/

/-- Source: Lei 34/2004 [decreto] art. 27 n.º 1 (vigor 2008-01-01). Last day to challenge: 15 days
after knowing the decision. Source: DL 4/2015 [anexo] art. 87 c), f) (vigor 1900-01-01), through
art. 37. Working days. -/
def prazoImpugnacao (conhecimento : Nat) : Nat := cpaEnd calendario false conhecimento 15

/-- From 10 April 2025, the 15 working days leave out Good Friday, 25 April and 1 May: the last day
is Tuesday, 6 May. -/
example : prazoImpugnacao (Date.toDays ⟨2025, 4, 10⟩) = Date.toDays ⟨2025, 5, 6⟩ := by
  decide +kernel

/-- Source: Lei 34/2004 [decreto] art. 27 n.º 1 (vigor 2008-01-01). The challenge is in time if filed within the 15 days. -/
def impugnacaoTempestiva (conhecimento entrega : Nat) : Bool := decide (entrega ≤ prazoImpugnacao conhecimento)

/-- Kinds of evidence. -/
inductive Prova | documental | outra
  deriving DecidableEq, Repr

/-- Source: Lei 34/2004 [decreto] art. 27 n.º 2 (vigor 2008-01-01). Only documentary evidence is admissible. -/
def provaAdmissivelImpugnacao : Prova → Bool
  | .documental => true
  | .outra => false

/-- What the social security service does on receiving the challenge. -/
inductive Resposta
  | revoga (dia : Nat)
  | enviaAoTribunal (dia : Nat)
  deriving Repr

/-- Source: Lei 34/2004 [decreto] art. 27 n.º 3 (vigor 2008-01-01). The service has 10 days from
receipt to revoke, or to send the challenge and an authenticated copy of the file to the court.
Source: DL 4/2015 [anexo] art. 87 c), f) (vigor 1900-01-01), through art. 37. Working days. -/
def servicoCumpre (recebida : Nat) : Resposta → Bool
  | .revoga d | .enviaAoTribunal d => decide (d ≤ cpaEnd calendario false recebida 10)

/-- Received on 10 April 2025, the 10 working days leave out Good Friday and 25 April: the last day
is Monday, 28 April. -/
example : [28, 29].map (fun d => servicoCumpre (Date.toDays ⟨2025, 4, 10⟩)
      (.enviaAoTribunal (Date.toDays ⟨2025, 4, d⟩))) = [true, false] := by
  decide +kernel

/-- Even filing on the last day, the service must have acted within 10 working days of the end of
the period to challenge. -/
theorem resposta_ate_dez_dias_do_fim (c e : Nat) (r : Resposta)
    (h1 : impugnacaoTempestiva c e = true)
    (h2 : servicoCumpre e r = true) :
    (match r with | .revoga d | .enviaAoTribunal d => d) ≤
      cpaEnd calendario false (prazoImpugnacao c) 10 := by
  have hEnd : cpaEnd calendario false e 10 ≤ cpaEnd calendario false (prazoImpugnacao c) 10 := by
    have hFiled : e ≤ prazoImpugnacao c := by
      simpa [impugnacaoTempestiva] using h1
    simp only [cpaEnd, Bool.false_eq_true, if_false]
    exact roll_mono _ (addC_mono_s _ hFiled 10)
  cases r with
  | revoga d =>
    simp only [servicoCumpre, decide_eq_true_eq] at h2
    exact Nat.le_trans h2 hEnd
  | enviaAoTribunal d =>
    simp only [servicoCumpre, decide_eq_true_eq] at h2
    exact Nat.le_trans h2 hEnd

/-! ## Art. 29: scope of the final decision -/

/-- Source: Lei 34/2004 [decreto] art. 29 n.º 1 (vigor 2008-01-01). A decision granting protection specifies the modalities and the concrete measure of the support. -/
def decisaoDeferimentoCompleta (modalidades : List Modalidade) (medidaConcretaEspecificada : Bool) : Bool :=
  !modalidades.isEmpty && medidaConcretaEspecificada

/-- Source: Lei 34/2004 [decreto] art. 29 n.º 2 (vigor 2008-01-01). For modalities a) and d), proof of the grant or of the application is enough, when proof of payment of the fee would be due. -/
def comprovativoSuficiente (m : Modalidade) (temConcessao temPedido : Bool) : Bool :=
  (m == .dispensaTaxa || m == .faseadoTaxa) && (temConcessao || temPedido)

/-- Consequences of a refusal. -/
structure ConsequenciasIndeferimento where
  pagaCustas : Bool
  pagaQuantiaAoIGFEJ : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 34/2004 [decreto] art. 29 n.º 4 (vigor 2008-01-01). Refusal obliges to pay the costs, and also the sum to the IGFEJ if a patrono was requested. -/
def consequenciasIndeferimento (pediuPatrono : Bool) : ConsequenciasIndeferimento :=
  ⟨true, pediuPatrono⟩

/-- State of the application when the fee falls due. -/
inductive Situacao
  | semDecisaoDoServico
  | deferidaFaseado (comunicacao : Nat)
  | deferidaSemFaseamento (comunicacao : Nat)
  | indeferida (comunicacao : Nat)
  deriving Repr

/-- When payment is due. -/
inductive Devido | suspenso | ate (dia : Nat) | nada
  deriving DecidableEq, Repr

/-- Source: Lei 34/2004 [decreto] art. 29 n.º 5 (vigor 2008-01-01). No decision yet: payment suspended until communicated; phased grant or refusal: due 10 days from communication; a grant without phasing owes nothing. -/
def pagamentoDevido : Situacao → Devido
  | .semDecisaoDoServico => .suspenso
  | .deferidaFaseado c => .ate (c + 10)
  | .indeferida c => .ate (c + 10)
  | .deferidaSemFaseamento _ => .nada

/-- Source: Lei 34/2004 [decreto] art. 29 n.º 5 b) e c) (vigor 2008-01-01). What was paid is reimbursed if the challenge of the decision succeeds. -/
def reembolsoDevido (s : Situacao) (impugnacaoProcedente : Bool) : Bool :=
  impugnacaoProcedente && (match s with
    | .deferidaFaseado _ | .indeferida _ => true
    | _ => false)

/-! ## Art. 33 and 34: patrono -/

/-- Source: Lei 34/2004 [decreto] art. 33 n.º 1 e 2 (vigor 2008-01-01). Last day to file the action: 30 days from notification of the appointment, plus any extension granted. -/
def prazoPropositura (notificacaoNomeacao : Nat) (prorrogacaoConcedida : Nat) : Nat :=
  ccEndJuizo calendario notificacaoNomeacao (30 + prorrogacaoConcedida)

/-- The 30 days end on 6 August 2025, in the judicial holidays: the last day is 1 September. -/
example : prazoPropositura (Date.toDays ⟨2025, 7, 7⟩) 0 = Date.toDays ⟨2025, 9, 1⟩ := by
  decide +kernel

/-- Justification given for not filing. -/
inductive Justificacao | nenhuma | apresentada (satisfatoria : Bool)
  deriving Repr

/-- Consequences for the patrono. -/
structure ConsequenciasPatrono where
  apreciaResponsabilidadeDisciplinar : Bool
  novoPatrono : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 34/2004 [decreto] art. 33 n.º 1 e 3 (vigor 2008-01-01). Late filing with no justification, or one not found satisfactory, leads to disciplinary assessment and a new patrono. -/
def consequenciasAtraso (propostaEmTempo : Bool) : Justificacao → ConsequenciasPatrono
  | .nenhuma => if propostaEmTempo then ⟨false, false⟩ else ⟨true, true⟩
  | .apresentada s => if propostaEmTempo || s then ⟨false, false⟩ else ⟨true, true⟩

/-- Source: Lei 34/2004 [decreto] art. 33 n.º 4 (vigor 2008-01-01). The action counts as filed on the day the appointment of the patrono is requested. -/
def dataPropositura (pedidoNomeacao : Nat) : Nat := pedidoNomeacao

/-- Source: Lei 34/2004 [decreto] art. 34 n.º 4 (vigor 2008-01-01). The Ordem decides the request to be excused within 15 days. -/
def prazoDecisaoEscusa (pedido : Nat) : Nat := pedido + 15

/-- Source: Lei 34/2004 [decreto] art. 34 n.º 2 e 3 (vigor 2008-01-01). A request made during the case interrupts the running period when proof is filed, and the patrono must report it in the case. -/
def escusaInterrompePrazo (apresentadoNaPendencia juntouComprovativo : Bool) : Bool :=
  apresentadoNaPendencia && juntouComprovativo

/-- Whether a new appointment follows. -/
inductive NovaNomeacao | imediata | podeSerRecusada | nenhuma
  deriving DecidableEq, Repr

/-- Source: Lei 34/2004 [decreto] art. 34 n.º 5 (vigor 2008-01-01). If excused, a new patrono is appointed at once, except where the ground is the absence of legal basis of the claim, when a new appointment for the same purpose may be refused. -/
def novaNomeacaoAposEscusa (concedida fundamentoInexistenciaDeFundamentoLegal : Bool) : NovaNomeacao :=
  if !concedida then .nenhuma
  else if fundamentoInexistenciaDeFundamentoLegal then .podeSerRecusada else .imediata

/-- Source: Lei 34/2004 [decreto] art. 34 n.º 2 (vigor 2008-01-01). After an interruption by a request to be excused, the period restarts as in art. 24 n.º 5. -/
def novoTermoAposEscusa (d : Desfecho) (duracao : Nat) : Nat := novoTermo d duracao

/-! ## Art. 36: charges; art. 42: dismissal of defender; art. 45: forensic professionals -/

/-- Source: Lei 34/2004 [decreto] art. 36 n.º 2 (vigor 2018-08-13). Only the modalities b), c), e), f) have charges updated yearly by portaria. -/
def encargoAtualizavelAnualmente (m : Modalidade) : Bool :=
  m == .patrono || m == .defensor || m == .faseadoPatrono || m == .faseadoDefensor

/-- Source: Lei 34/2004 [decreto] art. 36 n.º 3 (vigor 2018-08-13). The portaria for year `ano` must be published by 31 December of the previous year. -/
def portariaPublicadaEmTempo (publicacao : Date) (anoDeVigencia : Nat) : Bool :=
  decide (publicacao ≤ ⟨anoDeVigencia - 1, 12, 31⟩)

example : portariaPublicadaEmTempo ⟨2026, 12, 31⟩ 2027 = true ∧ portariaPublicadaEmTempo ⟨2027, 1, 1⟩ 2027 = false := by decide

/-- Source: Lei 34/2004 [decreto] art. 42 n.º 2 (vigor 2008-01-01). The Ordem dos Advogados decides on the dismissal within five days. -/
def prazoDecisaoDispensa (pedido : Nat) : Nat := pedido + 5

/-- Source: Lei 34/2004 [decreto] art. 42 n.º 3 e 4 (vigor 2008-01-01). The named defender stays for the later acts until replaced; another may be named in urgent cases. -/
def defensorMantemSe (substituido : Bool) : Bool := !substituido

/-- Source: Lei 34/2004 [decreto] art. 42 n.º 4 (vigor 2008-01-01). Another defender may be named only in urgent cases. -/
def podeNomearOutroDefensor (urgencia : Bool) : Bool := urgencia

/-- Professionals who may be in the system. -/
inductive Profissional | advogado | advogadoEstagiario | solicitador | outro
  deriving DecidableEq, Repr

/-- Source: Lei 34/2004 [decreto] art. 45 n.º 1 b) (vigor 2008-01-01). Participants may be advogados, advogados estagiários and solicitadores. -/
def podeParticipar : Profissional → Bool
  | .outro => false
  | _ => true

/-- Source: Lei 34/2004 [decreto] art. 45 n.º 1 g) (vigor 2008-01-01). Those who do not observe the rules of patrocínio and defesa oficiosos may be excluded. -/
def podeSerExcluido (naoObservouRegras : Bool) : Bool := naoObservouRegras

/-- Ways a professional stops acting in a case. -/
inductive Cessacao | saidaDoSistema | escusa | dispensa
  deriving DecidableEq, Repr

/-- Source: Lei 34/2004 [decreto] art. 45 n.º 1 h) e i) (vigor 2008-01-01). Money received on account must be returned when leaving the system, or on excusal or dismissal, as to cases still running. -/
def restituicaoDevida (cessacao : Option Cessacao) (processoEmCurso : Bool) : Bool :=
  cessacao.isSome && processoEmCurso

/-- Source: Lei 34/2004 [decreto] art. 45 n.º 1 h) (vigor 2008-01-01). Last day to return the sums: 30 days after leaving. -/
def prazoRestituicao (saida : Nat) : Nat := saida + 30

/-- Source: Lei 34/2004 [decreto] art. 45 n.º 1 j) (vigor 2008-01-01). Payment is processed by the end of the month after the one in which it falls due. -/
def prazoPagamentoCompensacao (anoDevida mesDevida : Nat) : Date :=
  let (y, m) := if mesDevida = 12 then (anoDevida + 1, 1) else (anoDevida, mesDevida + 1)
  ⟨y, m, Date.daysInMonth y m⟩

/-- Source: Lei 34/2004 [decreto] art. 45 n.º 1 l) (vigor 2008-01-01). An increased compensation is to be provided for an out-of-court settlement before the trial hearing. -/
def compensacaoAcrescida (resolvidoExtrajudicialmente antesDaAudienciaDeJulgamento : Bool) : Bool :=
  resolvidoExtrajudicialmente && antesDaAudienciaDeJulgamento

example : prazoPagamentoCompensacao 2024 12 = ⟨2025, 1, 31⟩ ∧ prazoPagamentoCompensacao 2024 1 = ⟨2024, 2, 29⟩ := by decide

end Law.Acts.Lei_34_2004.P001
