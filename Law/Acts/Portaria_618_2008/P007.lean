import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 618/2008 (PRODER aid to animal genetic conservation / improvement programmes), batch 007

## Articles formalized
* art. 8: first programmes last at most three years (n.º 1); content requirements (anexo I actions, quantified
  targets, yearly actions, budget on the anexo II flat-rate table, anexo III/IV structure; n.ºs 2–3); improvement
  programmes must foresee genetic-evaluation results by the end of the 3rd year (n.º 4).
* art. 10: the beneficiaries' obligations a)–h), with the yearly review deadline of 28 February in g), triggered
  only by a change in the eligibility conditions.
* art. 13: submission modality chosen by the gestor; opening periods announced at least 10 consecutive days before
  the submission period starts (n.º 1); the sending date is the presentation date, subject to electronic
  confirmation (n.º 2).
* art. 14: DRAP opinion within 30 working days of the end of the submission period (n.º 2); missing documents as a
  ground for non-approval (n.º 3); decision communicated within 15 working days of receipt of the opinion (n.º 4).
* art. 15: execution reports to the DGV by 28 February for the previous year, DGV validation and transmission to the
  AG by 31 March (n.º 1); evaluation of the first programmes by 31 March 2011 (n.º 2).
* art. 16: written contract with IFAP (n.º 1); IFAP sends it within 10 working days of receiving the decision; the
  beneficiary has 20 working days to return it signed, on pain of lapse of the right to the contract (n.º 2).
* art. 17: electronic payment requests, sending date = presentation date (n.º 1); four yearly requests, by 31 March,
  30 June, 30 September and 31 December (n.º 2).
* art. 18: DRAP analysis within 20 working days of the presentation of the payment request, after DGV validation.
* art. 19: payment by IFAP by bank transfer to the art. 10 c) account within 10 working days of the expense
  authorisation.
* art. 20: control during execution and until one year after delivery of the last execution report.

Triaged: none.

## Modelling choices and readings
* Day-level periods use day numbers (`Date.toDays`); "dias úteis" are counted with `Law.Prazos.addC` over any
  calendar `Cal` (start day excluded); "dias seguidos" are plain day differences.
* Art. 13 n.º 1 "antecedência de 10 dias seguidos" is read as `announcement + 10 ≤ start`.
* Art. 16 n.º 2: the beneficiary's 20 working days are read as running from its receipt of the contract (the text
  does not say from when).
* Art. 17 n.º 2 is read as four quarterly windows (one request per window, each window closing on the listed date
  and opening the day after the previous one closes). The text could also be read as only four deadlines with no
  opening date; under both readings at most four requests per year are admissible.
* Art. 18 is read literally: the 20 working days run from the presentation of the request, and the analysis must
  follow the DGV validation.
* Art. 20 "até um ano após" uses `Law.Prazos.addMonths _ 12`.
* Judgment-based items (anexo I relevance, anexo V criteria, "quando se justifique", legal/tax compliance) are
  `Bool` inputs. Obligations stemming from DL 37-A/2008 (art. 10 chapeau, art. 13 n.º 1, art. 16 n.º 2) were not
  read and are not modelled.

## Findings
None.

## Notes (not findings)
* Art. 8 n.º 1 caps only the *first* programmes; later programmes have no maximum duration in this article
  (`art8_later_programmes_uncapped`). For a first improvement programme shorter than three years, the n.º 4 deadline
  "até ao final do 3.º ano" falls after the programme ends.
* Art. 14: the overall time from the end of submissions to the communication of the decision is at most 45 working
  days only if the opinion is received the day it is issued (`art14_total_bound`); no period governs the
  transmission of the opinion to the gestor.
* Art. 18: the DGV validation has no deadline; if it comes after the 20th working day the DRAP period cannot be met
  (`art18_unmeetable_if_late_validation`). Internal administrative periods; noted, not a finding.
* Art. 15 n.º 1: the DGV has 31 days (32 in leap years) between the report deadline and its own
  (`art15_dgv_window`).
-/

namespace Law.Acts.Portaria_618_2008.P007

open Law
open Law.Prazos (Cal addC addMonths)

/-- A day number (`Date.toDays`). -/
abbrev Dia := Nat

/-! ## Art. 8 — programmes -/

inductive ProgKind | conservacao | melhoramento
  deriving DecidableEq, Repr

structure Programa where
  kind : ProgKind
  /-- one of the first programmes -/
  primeiro : Bool
  durationMonths : Nat
  /-- includes the relevant actions identified in anexo I (n.º 2) -/
  acoesAnexoI : Bool
  /-- quantified objectives and targets (n.º 3) -/
  metasQuantificadas : Bool
  /-- describes the actions to carry out each year (n.º 3) -/
  acoesAnuais : Bool
  /-- forecast budget based on the anexo II flat-rate table (n.º 3) -/
  orcamentoAnexoII : Bool
  /-- information organised per the anexo III (conservation) / anexo IV (improvement) structure (n.º 3) -/
  estruturaAnexo : Bool
  /-- programme year by whose end genetic-evaluation results are foreseen, if any (n.º 4) -/
  avaliacaoGeneticaAno : Option Nat

/-- Source: Portaria 618/2008 [anexo] art. 8 n.º 1 (vigor 1900-01-01). First programmes last at most three years. -/
def art8_duracaoOk (p : Programa) : Bool := !p.primeiro || decide (p.durationMonths ≤ 36)

/-- Source: Portaria 618/2008 [anexo] art. 8 n.º 4 (vigor 1900-01-01). Improvement programmes foresee genetic
evaluation results by the end of the 3rd year; not required of conservation programmes. -/
def art8_avaliacaoOk (p : Programa) : Bool :=
  match p.kind with
  | .conservacao => true
  | .melhoramento =>
    match p.avaliacaoGeneticaAno with
    | some y => decide (1 ≤ y ∧ y ≤ 3)
    | none => false

/-- Source: Portaria 618/2008 [anexo] art. 8 n.ºs 1-4 (vigor 1900-01-01). All requirements on a programme. -/
def art8_programaConforme (p : Programa) : Bool :=
  art8_duracaoOk p && p.acoesAnexoI && p.metasQuantificadas && p.acoesAnuais && p.orcamentoAnexoII &&
  p.estruturaAnexo && art8_avaliacaoOk p

/-- Art. 8 n.º 1 caps only the first programmes: a later programme meets n.º 1 whatever its duration. -/
theorem art8_later_programmes_uncapped (p : Programa) (h : p.primeiro = false) : art8_duracaoOk p = true := by
  simp [art8_duracaoOk, h]

/-- An improvement programme with no foreseen evaluation result is never conforming. -/
theorem art8_melhoramento_needs_evaluation (p : Programa) (hk : p.kind = .melhoramento)
    (h : p.avaliacaoGeneticaAno = none) : art8_programaConforme p = false := by
  simp [art8_programaConforme, art8_avaliacaoOk, hk, h]

/-! ## Art. 10 — obligations of the beneficiaries -/

structure Beneficiario where
  /-- a) publicises the aid -/
  publicitacao : Bool
  /-- b) legal, tax and social-security obligations met -/
  obrigacoesLegais : Bool
  /-- c) all receipts of the operation go through a specific bank account -/
  contaEspecifica : Bool
  /-- d) executes the programme's actions (art. 6 a)) -/
  executaAcoes : Bool
  /-- e) supplies information to the national database in the art. 9 structure -/
  informaBaseDados : Bool
  /-- f) produces the annual execution report (art. 15) -/
  relatorioAnual : Bool
  /-- g) the eligibility conditions changed (anexo V criteria) -/
  alteracaoElegibilidade : Bool
  /-- g) date on which the programme was revised, if it was -/
  revisao : Option Date
  /-- h) organised or simplified accounting as legally required -/
  contabilidade : Bool

/-- Source: Portaria 618/2008 [anexo] art. 10 g) (vigor 2010-10-12). If the eligibility conditions changed, the
programme is revised and adapted by 28 February of year `y`. -/
def art10_revisaoOk (b : Beneficiario) (y : Nat) : Bool :=
  !b.alteracaoElegibilidade ||
    match b.revisao with
    | some r => decide (r ≤ (⟨y, 2, 28⟩ : Date))
    | none => false

/-- Source: Portaria 618/2008 [anexo] art. 10 a)-h) (vigor 2010-10-12). All obligations of the beneficiary for year
`y` (those of DL 37-A/2008 not modelled). -/
def art10_cumpre (b : Beneficiario) (y : Nat) : Bool :=
  b.publicitacao && b.obrigacoesLegais && b.contaEspecifica && b.executaAcoes && b.informaBaseDados &&
  b.relatorioAnual && art10_revisaoOk b y && b.contabilidade

/-! ## Art. 13 — submission of aid applications -/

inductive Modalidade | concurso | periodoDefinido | periodoContinuo
  deriving DecidableEq, Repr

/-- Source: Portaria 618/2008 [anexo] art. 13 n.º 1 (vigor 2010-10-12). The opening period is announced at least 10
consecutive days before the submission period starts (whatever the modality chosen by the gestor). -/
def art13_divulgacaoOk (_m : Modalidade) (divulgacao inicio : Dia) : Bool := decide (divulgacao + 10 ≤ inicio)

/-- Source: Portaria 618/2008 [anexo] art. 13 n.º 2 (vigor 2010-10-12). The presentation date is the sending date of
the electronic form, provided it is confirmed electronically. -/
def art13_dataApresentacao (envio : Dia) (confirmado : Bool) : Option Dia :=
  if confirmado then some envio else none

/-! ## Art. 14 — analysis and decision -/

/-- Source: Portaria 618/2008 [anexo] art. 14 n.º 2 (vigor 2010-10-12). Last day for the DRAP opinion: 30 working
days from the end of the submission period. -/
def art14_prazoParecer (C : Cal) (termoApresentacao : Dia) : Dia := addC C.biz termoApresentacao 30

/-- Source: Portaria 618/2008 [anexo] art. 14 n.º 3 (vigor 2010-10-12). Failure to deliver documents requested by
the DRAP, or no reply, is a ground for non-approval. -/
def art14_fundamentoNaoAprovacao (documentosSolicitados entregues : Bool) : Bool :=
  documentosSolicitados && !entregues

/-- Source: Portaria 618/2008 [anexo] art. 14 n.º 4 (vigor 2010-10-12). Last day for communicating the gestor's
decision: 15 working days from receipt of the opinion. -/
def art14_prazoComunicacao (C : Cal) (recepcaoParecer : Dia) : Dia := addC C.biz recepcaoParecer 15

/-- If the opinion is received no later than its own deadline, the decision is communicated at the latest 45
working days after the end of the submission period. -/
theorem art14_total_bound (C : Cal) (termo recepcao : Dia) (h : recepcao ≤ art14_prazoParecer C termo) :
    art14_prazoComunicacao C recepcao ≤ addC C.biz termo 45 := by
  unfold art14_prazoComunicacao
  rw [show 45 = 30 + 15 from rfl, Law.Prazos.addC_add]
  exact Law.Prazos.addC_mono_s _ h 15

/-! ## Art. 15 — execution reports and evaluation -/

/-- Source: Portaria 618/2008 [anexo] art. 15 n.º 1 (vigor 1900-01-01). The report on year `y - 1` is due at the DGV
by 28 February of year `y`. -/
def art15_prazoRelatorio (y : Nat) : Date := ⟨y, 2, 28⟩

/-- Source: Portaria 618/2008 [anexo] art. 15 n.º 1 (vigor 1900-01-01). The DGV validates and sends it to the AG by
31 March of the same year. -/
def art15_prazoDGV (y : Nat) : Date := ⟨y, 3, 31⟩

/-- Source: Portaria 618/2008 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Both steps on time for the report on the
actions of year `y - 1`. -/
def art15_cumprido (y : Nat) (entrega validacao : Date) : Bool :=
  decide (entrega ≤ art15_prazoRelatorio y) && decide (entrega ≤ validacao) && decide (validacao ≤ art15_prazoDGV y)

/-- Source: Portaria 618/2008 [anexo] art. 15 n.º 2 (vigor 1900-01-01). The first programmes are evaluated by
31 March 2011. -/
def art15_avaliacaoPrimeirosOk (avaliacao : Date) : Bool := decide (avaliacao ≤ (⟨2011, 3, 31⟩ : Date))

/-- The DGV has 31 days (32 in a leap year) between the report deadline and its own. -/
theorem art15_dgv_window (y : Nat) (hy : 1 ≤ y) :
    31 ≤ (art15_prazoDGV y).toDays - (art15_prazoRelatorio y).toDays ∧
    (art15_prazoDGV y).toDays - (art15_prazoRelatorio y).toDays ≤ 32 := by
  simp only [art15_prazoDGV, art15_prazoRelatorio, Date.toDays]
  simp
  omega

/-! ## Art. 16 — financing contract -/

/-- Source: Portaria 618/2008 [anexo] art. 16 n.º 2 (vigor 1900-01-01). IFAP sends the contract within 10 working
days of receiving the gestor's decision. -/
def art16_prazoEnvio (C : Cal) (recepcaoDecisao : Dia) : Dia := addC C.biz recepcaoDecisao 10

/-- Source: Portaria 618/2008 [anexo] art. 16 n.ºs 1-2 (vigor 1900-01-01). The right to sign the written contract
with IFAP lapses unless it is returned signed within 20 working days (read: from receipt of the contract). -/
def art16_caducidade (C : Cal) (recepcaoContrato : Dia) (devolucao : Option Dia) : Bool :=
  match devolucao with
  | some d => decide (addC C.biz recepcaoContrato 20 < d)
  | none => true

/-! ## Art. 17 — payment requests -/

/-- Source: Portaria 618/2008 [anexo] art. 17 n.º 2 (vigor 2010-10-12). Closing (month, day) of the four yearly
payment-request windows: 31 March, 30 June, 30 September, 31 December. -/
def art17_fecho : Fin 4 → Nat × Nat
  | 0 => (3, 31) | 1 => (6, 30) | 2 => (9, 30) | 3 => (12, 31)

/-- (month, day) ordering within one year. -/
def mdLe (a b : Nat × Nat) : Bool := decide (a.1 * 100 + a.2 ≤ b.1 * 100 + b.2)

/-- Source: Portaria 618/2008 [anexo] art. 17 n.º 2 (vigor 2010-10-12). The window a request on (month, day) belongs
to (quarterly reading): it closes on the listed date and opens after the previous one closes. -/
def art17_janela (m d : Nat) : Option (Fin 4) :=
  if mdLe (m, d) (art17_fecho 0) then some 0
  else if mdLe (m, d) (art17_fecho 1) then some 1
  else if mdLe (m, d) (art17_fecho 2) then some 2
  else if mdLe (m, d) (art17_fecho 3) then some 3
  else none

/-- Source: Portaria 618/2008 [anexo] art. 17 n.ºs 1-2 (vigor 2010-10-12). A year's requests (confirmed electronic
sends, given as (month, day)) are admissible iff each falls in a window and no window is used twice. -/
def art17_pedidosOk (pedidos : List (Nat × Nat)) : Bool :=
  let js := pedidos.map (fun p => art17_janela p.1 p.2)
  js.all Option.isSome && (js.filterMap id).Nodup

/-- Every valid calendar day (in any year) belongs to exactly the quarter of its month. -/
theorem art17_windows_partition :
    ∀ m : Fin 13, ∀ d : Fin 32, 1 ≤ m.val → 1 ≤ d.val → d.val ≤ Date.daysInMonth 2024 m.val →
      art17_janela m.val d.val = some ⟨(m.val - 1) / 3, by omega⟩ := by
  decide

theorem nodup_length_le {α} [DecidableEq α] :
    ∀ (l₁ l₂ : List α), l₁.Nodup → (∀ x ∈ l₁, x ∈ l₂) → l₁.length ≤ l₂.length
  | [], _, _, _ => by simp
  | a :: t, l₂, h₁, hs => by
    rw [List.nodup_cons] at h₁
    have ha : a ∈ l₂ := hs a (by simp)
    have ht := nodup_length_le t (l₂.erase a) h₁.2 (fun x hx => by
      have hne : x ≠ a := fun e => h₁.1 (e ▸ hx)
      exact (List.mem_erase_of_ne hne).mpr (hs x (by simp [hx])))
    rw [List.length_erase_of_mem ha] at ht
    have : 0 < l₂.length := List.length_pos_of_mem ha
    simp; omega

theorem filterMap_id_length {α} (l : List (Option α)) (h : ∀ x ∈ l, x.isSome = true) :
    (l.filterMap id).length = l.length := by
  induction l with
  | nil => rfl
  | cons x xs ih =>
    cases x with
    | none => simp at h
    | some a => simp_all

/-- Art. 17 n.º 2: at most four payment requests are admissible in a year. -/
theorem art17_at_most_four (p : List (Nat × Nat)) (hv : art17_pedidosOk p = true) : p.length ≤ 4 := by
  simp only [art17_pedidosOk, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at hv
  obtain ⟨hall, hnd⟩ := hv
  have h1 := filterMap_id_length _ hall
  have hfin : ∀ y : Fin 4, y ∈ ([0, 1, 2, 3] : List (Fin 4)) := by decide
  have h2 := nodup_length_le _ _ hnd (fun x _ => hfin x)
  rw [h1, List.length_map] at h2
  simpa using h2

/-! ## Art. 18 — analysis of payment requests -/

/-- Source: Portaria 618/2008 [anexo] art. 18 n.º 1 (vigor 2010-10-12). The DRAP analysis is on time iff it follows
the DGV validation and is within 20 working days of the presentation of the request. -/
def art18_analiseOk (C : Cal) (apresentacao validacaoDGV analise : Dia) : Bool :=
  decide (validacaoDGV ≤ analise) && decide (analise ≤ addC C.biz apresentacao 20)

/-- If the DGV validates after the 20th working day, no analysis date meets art. 18 n.º 1. -/
theorem art18_unmeetable_if_late_validation (C : Cal) (a v : Nat) (h : addC C.biz a 20 < v) :
    ∀ x : Nat, art18_analiseOk C a v x = false := by
  intro x
  unfold art18_analiseOk
  by_cases hx : v ≤ x
  · have : ¬ x ≤ addC C.biz a 20 := by omega
    simp [this]
  · simp [hx]

/-! ## Art. 19 — payments -/

/-- Source: Portaria 618/2008 [anexo] art. 19 (vigor 1900-01-01). IFAP pays by bank transfer into the art. 10 c)
account within 10 working days of the expense authorisation. -/
def art19_pagamentoOk (C : Cal) (autorizacao pagamento : Dia) (transferenciaContaEspecifica : Bool) : Bool :=
  transferenciaContaEspecifica && decide (autorizacao ≤ pagamento) && decide (pagamento ≤ addC C.biz autorizacao 10)

/-! ## Art. 20 — control -/

/-- Source: Portaria 618/2008 [anexo] art. 20 (vigor 1900-01-01). A programme may be controlled from the start of its
execution until one year after delivery of the last execution report. -/
def art20_controloPermitido (inicioExecucao ultimoRelatorio controlo : Date) : Bool :=
  decide (inicioExecucao ≤ controlo) && decide (controlo ≤ addMonths ultimoRelatorio 12)

end Law.Acts.Portaria_618_2008.P007
