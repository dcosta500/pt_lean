import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 165/2015 (PDR 2020, information actions for the agricultural and forestry sectors), part 7

## Articles formalized
7 (eligibility of operations: 12-36 month action plan, content, beneficiaries in agriculture/forestry, no
activities in favour of persons working permanently for the applicant), 10 (beneficiary obligations: progress report
at month 18 for plans longer than 24 months, three-year retention of documents or a longer legal period, proof of
start by a non-advance payment request, extension by the manager), 11 (75 % of eligible expenditure capped at
€ 2 000 000 / € 300 000 per beneficiary; 3 % flat rate of staff costs for indirect costs), 14 (45 working-day opinion,
60 working-day decision, 5 working-day communication, non-approval for missing documents), 16 (30 working-day
acceptance deadline with lapse), 17 (start within 6 months of the authenticated acceptance, completion within the
plan period, extension), 18 (at most four payment requests besides the advance, accepted means of payment and their
exceptions, last request three months before the PDR 2020 closure), 22 (full return, exclusion, 25 % reduction,
revocation), 23 (entry into force 10 days after publication on 2015-06-03).
Triaged: none.

## Modelling choices and readings
* Money is cents (`Cents`); percentages of money are floored to the cent (the statute does not say how to round).
* Working-day periods (14, 16) are counted on day numbers (`Date.toDays`) with `Law.Prazos.addC` over the
  business days of an input calendar `C : Cal`; the start day is excluded. The trigger of the 16 n.º 2 period is
  not stated in the text; it is an input (`inicio`).
* Month periods (10 h), 17 n.º 1, 18 n.º 7) use `Law.Prazos.addMonths` (corresponding day, or last day of month).
  "até três meses antes da respetiva data de encerramento" (18 n.º 7) is counted back from the
  closing date (`mesesAntes`): the last day is the corresponding one, or the end of that month.
* 10 n.º 1 k) speaks of "o prazo definido para o efeito" without naming it; the deadline is an input
  (`prazoInicio`). Art. 17 n.º 1 (6 months from the authenticated acceptance) is the evident period and is
  formalized separately (`prazoInicioExecucao`).
* 11 n.º 3 a): the € 2 000 000 ceiling needs a beneficiary of art. 5 n.º 1 a) or c) (an input flag, art. 5 is not
  read here), national scope, official representation before the European Commission, and a 36-month plan.
* 22: the "suscetível de determinar" consequences (n.ºs 3 and 7) are discretionary and appear as `Bool` decisions
  of the authority; n.º 4 and n.º 5 are mandatory. A revoked support is modelled as nothing kept.
* Judgement facts ("quando se justifique", "devidamente justificados", "motivo justificado") are `Bool` inputs.

## Notes (not findings)
* 11 n.º 3 a) applies only to plans "de 36 meses"; art. 7 a) caps plans at 36 months, so the higher ceiling is
  reachable only by plans of exactly the maximum length: a 35-month national plan falls to € 300 000
  (`teto_degrau_36_meses`). This is a deliberate choice of the text, not an inconsistency.
* Under art. 7 a) a plan lasts at most 36 months, so the 10 h) progress report (plans over 24 months) concerns
  plans of 25 to 36 months only (`relatorio_progresso_so_planos_longos`).
* The 14 n.º 3 opinion (45 working days) always falls strictly before the n.º 6 decision deadline (60 working days)
  counted from the same date, and a decision issued on time is communicated within 65 working days
  (`parecer_antes_decisao`, `comunicacao_ate_65`).
* 22 n.º 2 refers to anexo II for reductions; that annex is not part of this batch and is not modelled.
* 23: the 10 days are counted from publication with the publication day excluded: 2015-06-13.

## Findings
None.

## Left out
Content requirements of the action plan beyond the listed items (descriptive), the EU regulations cited in 22 n.ºs 1
and 6, the anexo I/II tables, the OTE unit-cost tables (11 n.º 2), the article 24 obligations of DL 159/2014.
-/

namespace Law.Acts.Portaria_165_2015.P007

open Law Law.Prazos

/-! ## Art. 7 — eligibility of operations -/

/-- Inputs for art. 7. -/
structure Operacao where
  enquadraObjetivosArt2 : Bool
  duracaoMeses : Nat
  areaGeograficaJustificada : Bool     -- "quando se justifique"
  indicaAreaGeografica : Bool
  descricao : Bool
  calendarizacao : Bool
  atividades : Bool
  destinatarios : Bool
  objetivos : Bool
  beneficioAtivosAgricolaFlorestal : Bool
  aFavorDeColaboradorPermanente : Bool -- b): persons working permanently for the applicant, employed or not

/-- Source: Portaria 165/2015 [decreto] art. 7 a) (vigor 2023-05-27). The action plan lasts between 12 and 36 months. -/
def duracaoOK (m : Nat) : Bool := decide (12 ≤ m) && decide (m ≤ 36)

/-- Source: Portaria 165/2015 [decreto] art. 7 (vigor 2023-05-27). Objectives of art. 2 and conditions a) (plan of
12-36 months with area when justified, description, schedule, activities, recipients, objectives, in favour of
agricultural and forestry workers) and b) (not in favour of persons working permanently for the applicant). -/
def operacaoElegivel (o : Operacao) : Bool :=
  o.enquadraObjetivosArt2 && duracaoOK o.duracaoMeses &&
  (!o.areaGeograficaJustificada || o.indicaAreaGeografica) &&
  o.descricao && o.calendarizacao && o.atividades && o.destinatarios && o.objetivos &&
  o.beneficioAtivosAgricolaFlorestal && !o.aFavorDeColaboradorPermanente

theorem elegivel_duracao (o : Operacao) (h : operacaoElegivel o = true) :
    12 ≤ o.duracaoMeses ∧ o.duracaoMeses ≤ 36 := by
  simp [operacaoElegivel, duracaoOK, Bool.and_eq_true] at h
  omega

/-! ## Art. 10 — obligations of beneficiaries -/

/-- Source: Portaria 165/2015 [decreto] art. 10 n.º 1 h) (vigor 2018-11-27). A progress report is due 18 months
after the start when the plan lasts more than 24 months; otherwise only the final report. -/
def relatorioProgresso (inicio : Date) (duracaoMeses : Nat) : Option Date :=
  if duracaoMeses > 24 then some (addMonths inicio 18) else none

theorem relatorio_progresso_so_planos_longos (o : Operacao) (inicio : Date)
    (h : operacaoElegivel o = true) (hr : (relatorioProgresso inicio o.duracaoMeses).isSome) :
    25 ≤ o.duracaoMeses ∧ o.duracaoMeses ≤ 36 := by
  have := elegivel_duracao o h
  unfold relatorioProgresso at hr
  split at hr <;> simp_all <;> omega

/-- `k` years later, same day and month. -/
def addYears (t : Date) (k : Nat) : Date := { t with y := t.y + k }

/-- Source: Portaria 165/2015 [decreto] art. 10 n.º 1 i) (vigor 2018-11-27). Documents are kept three years from the
closure (or the Commission's acceptance of the closure declaration, whichever phase applies: input `encerramento`),
or for the period of national or State-aid law if longer (`outroPrazoFim`). -/
def conservacaoAte (encerramento : Date) (outroPrazoFim : Option Date) : Date :=
  let base := addYears encerramento 3
  match outroPrazoFim with
  | some t => if base < t then t else base
  | none => base

theorem conservacao_minimo_tres_anos (e : Date) (o : Option Date) :
    addYears e 3 ≤ conservacaoAte e o := by
  unfold conservacaoAte
  cases o with
  | none => exact Nat.le_refl _
  | some t =>
    simp only
    split
    · next h => exact Nat.le_of_lt h
    · exact Nat.le_refl _

/-- Inputs for art. 10 n.º 1 k) and n.º 2. -/
structure ProvaInicio where
  prazoInicio : Date                 -- "o prazo definido para o efeito"
  prorrogacaoAutorizada : Option Date -- n.º 2: new deadline authorised by the manager
  pedidoPagamento : Option Date      -- first payment request other than the advance

/-- Source: Portaria 165/2015 [decreto] art. 10 n.º 1 k) (vigor 2018-11-27). The start of physical execution is proved
by a payment request (advance excluded) filed within the deadline.
Source: Portaria 165/2015 [decreto] art. 10 n.º 2 (vigor 2018-11-27). In exceptional, justified cases the manager may
extend that deadline. -/
def inicioComprovado (p : ProvaInicio) : Bool :=
  let prazo := p.prorrogacaoAutorizada.getD p.prazoInicio
  match p.pedidoPagamento with
  | some d => decide (d ≤ prazo)
  | none => false

/-! ## Art. 11 — form, level and limits of the support -/

/-- Source: Portaria 165/2015 [decreto] art. 11 n.º 1 (vigor 2023-05-27). Non-repayable grant: reimbursement of costs
incurred and paid, or standard scales of unit costs. -/
inductive Modalidade where
  | reembolso | custosSimplificados
  deriving DecidableEq, Repr

/-- Source: Portaria 165/2015 [decreto] art. 11 n.º 3 (vigor 2023-05-27). Aid intensity 75 % of the total eligible
expenditure. -/
def taxaApoioPct : Int := 75

/-- Beneficiary profile for the ceilings of art. 11 n.º 3. -/
structure Beneficiario where
  alineaAouCArt5n1 : Bool
  ambitoNacional : Bool
  representacaoCE : Bool

/-- Source: Portaria 165/2015 [decreto] art. 11 n.º 3 a), b) (vigor 2023-05-27). € 2 000 000 for art. 5 n.º 1 a) or c)
beneficiaries of national scope with official representation before the European Commission, for 36-month plans;
€ 300 000 otherwise. -/
def tetoBeneficiario (b : Beneficiario) (duracaoMeses : Nat) : Cents :=
  if b.alineaAouCArt5n1 && b.ambitoNacional && b.representacaoCE && duracaoMeses == 36 then 200000000
  else 30000000

/-- Source: Portaria 165/2015 [decreto] art. 11 n.º 3 (vigor 2023-05-27). Support = 75 % of eligible expenditure, up
to the beneficiary's ceiling. -/
def apoio (b : Beneficiario) (duracaoMeses : Nat) (despesaElegivel : Cents) : Cents :=
  min (despesaElegivel * taxaApoioPct / 100) (tetoBeneficiario b duracaoMeses)

/-- Source: Portaria 165/2015 [decreto] art. 11 n.º 4 (vigor 2023-05-27). Indirect costs of the information action
are a flat 3 % of staff costs. -/
def custosIndiretos (despesasPessoal : Cents) : Cents := despesasPessoal * 3 / 100

theorem apoio_le_75 (b : Beneficiario) (m : Nat) (e : Cents) :
    apoio b m e ≤ e * 75 / 100 := by
  unfold apoio taxaApoioPct; exact Int.min_le_left _ _

theorem apoio_le_2M (b : Beneficiario) (m : Nat) (e : Cents) : apoio b m e ≤ 200000000 := by
  unfold apoio tetoBeneficiario
  refine Int.le_trans (Int.min_le_right _ _) ?_
  split <;> decide

theorem apoio_mono (b : Beneficiario) (m : Nat) {e e' : Cents} (h : e ≤ e') :
    apoio b m e ≤ apoio b m e' := by
  unfold apoio taxaApoioPct
  have : e * 75 / 100 ≤ e' * 75 / 100 := Int.ediv_le_ediv (by decide) (Int.mul_le_mul_of_nonneg_right h (by decide))
  exact Int.le_min.mpr ⟨Int.le_trans (Int.min_le_left _ _) this, Int.min_le_right _ _⟩

/-- A national beneficiary with € 3 000 000 of eligible expenditure gets € 2 000 000 with a 36-month plan but only
€ 300 000 with a 35-month plan. -/
theorem teto_degrau_36_meses :
    let b : Beneficiario := ⟨true, true, true⟩
    apoio b 36 300000000 = 200000000 ∧ apoio b 35 300000000 = 30000000 := by
  decide

/-! ## Art. 14 — analysis and decision -/

/-- Source: Portaria 165/2015 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Opinion within 45 working days of the
application closing date (day number `s`). -/
def prazoParecer (C : Cal) (s : Nat) : Nat := addC C.biz s 45

/-- Source: Portaria 165/2015 [decreto] art. 14 n.º 6 (vigor 1900-01-01). Decision within 60 working days of the
application closing date; communication within 5 working days of its issue. -/
def prazoDecisao (C : Cal) (s : Nat) : Nat := addC C.biz s 60

/-- Source: Portaria 165/2015 [decreto] art. 14 n.º 6 (vigor 1900-01-01). Communication within 5 working days of the
issue of the decision. -/
def prazoComunicacao (C : Cal) (emissao : Nat) : Nat := addC C.biz emissao 5

/-- Source: Portaria 165/2015 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Failure to deliver requested documents or to
answer is a ground for non-approval. -/
def fundamentoNaoAprovacao (solicitados entregues : Bool) : Bool := solicitados && !entregues

theorem parecer_antes_decisao (C : Cal) (s : Nat) : prazoParecer C s < prazoDecisao C s :=
  addC_strict _ _ (by decide)

theorem comunicacao_ate_65 (C : Cal) (s e : Nat) (h : e ≤ prazoDecisao C s) :
    prazoComunicacao C e ≤ addC C.biz s 65 := by
  unfold prazoComunicacao
  rw [show 65 = 60 + 5 from rfl, addC_add]
  exact addC_mono_s _ h 5

/-! ## Art. 16 — acceptance -/

/-- Source: Portaria 165/2015 [decreto] art. 16 n.º 2 (vigor 1900-01-01). 30 working days to submit the acceptance. -/
def prazoAceitacao (C : Cal) (inicio : Nat) : Nat := addC C.biz inicio 30

/-- Source: Portaria 165/2015 [decreto] art. 16 n.º 2 (vigor 1900-01-01). The approval lapses if the acceptance is not
submitted within 30 working days, unless a justified reason not attributable to the beneficiary is accepted by the
managing authority. -/
def aprovacaoCaduca (C : Cal) (inicio : Nat) (submissao : Option Nat) (motivoAceite : Bool) : Bool :=
  !motivoAceite &&
  match submissao with
  | some d => decide (prazoAceitacao C inicio < d)
  | none => true

/-! ## Art. 17 — execution -/

/-- Source: Portaria 165/2015 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Physical execution starts within 6 months of
the authenticated submission of the acceptance. -/
def prazoInicioExecucao (aceitacao : Date) : Date := addMonths aceitacao 6

/-- Source: Portaria 165/2015 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Start within 6 months and completion within
the period of the approved plan.
Source: Portaria 165/2015 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Either deadline may be extended by the manager
in exceptional, justified cases. -/
def execucaoNoPrazo (aceitacao inicio conclusao fimPlano : Date)
    (prorrogInicio prorrogFim : Option Date) : Bool :=
  decide (inicio ≤ prorrogInicio.getD (prazoInicioExecucao aceitacao)) &&
  decide (conclusao ≤ prorrogFim.getD fimPlano)

/-! ## Art. 18 — payment requests -/

/-- Means of payment of an expense. -/
inductive MeioPagamento where
  | transferencia | debitoConta | cheque | numerario | outro
  deriving DecidableEq, Repr

/-- One expense in a payment request. -/
structure Despesa where
  meio : MeioPagamento
  extratoBancario : Bool
  custoIndireto : Bool

/-- Source: Portaria 165/2015 [decreto] art. 18 n.º 3 (vigor 2025-06-18). Only expenses paid by transfer, direct debit
or cheque, proved by bank statement, are accepted.
Source: Portaria 165/2015 [decreto] art. 18 n.º 8 (vigor 2025-06-18). Not applicable to indirect costs.
Source: Portaria 165/2015 [decreto] art. 18 n.º 9 (vigor 2025-06-18). Not applicable to plans supported only by
simplified costs. -/
def despesaAceite (soCustosSimplificados : Bool) (d : Despesa) : Bool :=
  soCustosSimplificados || d.custoIndireto ||
  ((d.meio == .transferencia || d.meio == .debitoConta || d.meio == .cheque) && d.extratoBancario)

/-- Source: Portaria 165/2015 [decreto] art. 18 n.º 4 (vigor 2025-06-18). At most four payment requests per approved
application, the advance not counted (`true` marks an advance). -/
def numeroPedidosOK (pedidos : List Bool) : Bool :=
  decide ((pedidos.filter (fun adiant => !adiant)).length ≤ 4)

/-- Source: Portaria 165/2015 [decreto] art. 18 n.º 7 (vigor 2025-06-18); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. In the PDR 2020 closing year the last payment request is
submitted at least three months before the closing date, under penalty of rejection. -/
def ultimoPedidoNoPrazo (submissao encerramento : Date) : Bool :=
  decide (submissao ≤ mesesAntes encerramento 3)

/-- Last request on 31 March for a closing date of 30 June: the last day was 30 March. -/
example : ultimoPedidoNoPrazo ⟨2026, 3, 31⟩ ⟨2026, 6, 30⟩ = false := by decide

theorem adiantamentos_nao_contam (ps : List Bool) :
    numeroPedidosOK (ps ++ [true]) = numeroPedidosOK ps := by
  simp [numeroPedidosOK, List.filter_append]

/-! ## Art. 22 — reductions and exclusions -/

/-- Facts relevant to art. 22. -/
structure Incumprimento where
  criteriosElegibilidade : Bool      -- n.º 3
  devolucaoDecidida : Bool           -- n.º 3: "suscetível de determinar"
  falsasInformacoes : Bool           -- n.º 4
  criteriosSelecaoObrigatorios : Bool -- n.º 5: unmet at the last payment request
  inicioNaoComprovado : Bool         -- n.º 7
  revogacaoDecidida : Bool           -- n.º 7: "suscetível de determinar"

/-- Source: Portaria 165/2015 [decreto] art. 22 n.º 3 (vigor 2018-11-27). Breach of eligibility may lead to return of all
support. Source: Portaria 165/2015 [decreto] art. 22 n.º 4 (vigor 2018-11-27). False information on selection criteria
means exclusion/annulment and return of all support. Source: Portaria 165/2015 [decreto] art. 22 n.º 5
(vigor 2018-11-27). Unmet mandatory selection criteria at the last payment request reduce payments by 25 %.
Source: Portaria 165/2015 [decreto] art. 22 n.º 7 (vigor 2018-11-27). Start not proved within the 10 n.º 1 k) / n.º 2
deadline may lead to revocation. Result: the amount the beneficiary keeps out of `pago`. -/
def montanteMantido (i : Incumprimento) (pago : Cents) : Cents :=
  if i.falsasInformacoes || (i.criteriosElegibilidade && i.devolucaoDecidida) ||
     (i.inicioNaoComprovado && i.revogacaoDecidida) then 0
  else if i.criteriosSelecaoObrigatorios then pago * 75 / 100
  else pago

theorem mantido_le_pago (i : Incumprimento) (pago : Cents) (hp : 0 ≤ pago) :
    montanteMantido i pago ≤ pago := by
  unfold montanteMantido
  split
  · exact hp
  · unfold Cents at *; split <;> omega

/-! ## Art. 23 — entry into force -/

/-- Source: Portaria 165/2015 [decreto] art. 23 (vigor 1900-01-01). In force 10 days after publication (DR 2015-06-03). -/
def entradaEmVigor : Date := Date.addDays ⟨2015, 6, 3⟩ 10

example : entradaEmVigor = ⟨2015, 6, 13⟩ := by decide

end Law.Acts.Portaria_165_2015.P007
