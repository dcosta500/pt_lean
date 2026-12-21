import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 232-A/2025 (PEPAC: technical support to young farmers, agro-environmental and irrigation
# beneficiaries, precision agriculture), part 7

## Articles formalized
[decreto] 3 f) (young farmer: 18-40 inclusive at application, first installation), 7 (section I operations: action
plan elements, optional element d), three-year follow-up with 3 visits and 3 reports a year, start after the aviso date,
temporal eligibility not before 2025-01-01), 9 (section I: non-repayable unit costs, € 1 000 000 per plan, 100 % up to
€ 25 000 per farmer), 12 / 17 / 19-C (sections II, III, IV operations: duration up to three years, required elements,
start after the aviso date, 2025-01-01 floor in II and III only), 14 / 19 / 19-E (sections II-IV: real staff costs +
40 % flat rate, € 150 000 per plan, € 25 000 per farmer), 22 (45 / 60 / 5 working-day deadlines, non-reply ground),
23 (30 working days to accept, lapse unless justified), 24 (beneficiary obligations: 3-year retention, 90-day final
report, annual reports due 31 March or 30 April by section, single bank account, revocation grounds), 27 (payment
requests: advance ≤ 50 % with 100 % guarantee, ≤ 4 a year of ≥ 10 % each, last within 90 days, closing-year limit,
proof-of-payment scope n.º 9), 28 (45 working-day opinion, last validation tied to the final report), 31 (reduction
when declared exceeds validated by more than 10 %, floor of n.º 4).
Triaged: none (art. 3 is cited for its only computable definition, f); a)-e), g) are labels, b) is an input).

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent. Dates are `Law.Date`; working-day periods use
  `Law.Prazos.addC` over a calendar `Cal` (start day excluded, `k`-th business day). Calendar days are `Date.addDays`.
* "duração até três anos" is read as end ≤ start + 36 months (`Law.Prazos.addMonths`).
* 9 n.º 4 / 14 n.º 6: support = min(plan cap, Σ per-farmer amounts each capped at € 25 000). In sections II-IV the
  per-farmer cap is read as a global ceiling of € 25 000 × number of final beneficiaries on staff + flat rate.
* 14 n.º 4: flat rate = 40 % of the direct staff costs reimbursed under n.º 3.
* 31 n.º 3: the 10 % is read relative to the validated amount (the EU practice); the support is computed on the
  validated amount ("reduzido na mesma proporção") and the difference is deducted again. `reducao_leituras_diferem`
  shows the declared-amount denominator gives a different answer. n.º 4 is the floor at zero.
* Judgement calls (justified reasons, "casos excecionais", approval of reports, EU "empresa em dificuldade") are `Bool`
  inputs.

## Notes (not findings)
* 19-C n.º 2 drops the "não podendo ser anterior a 1 de janeiro de 2025" floor of 7 n.º 4, 12 n.º 2, 17 n.º 2
  (section IV was added later; `floor_only_in_I_to_III`).
* 27 n.º 3 requires the "conta bancária específica afeta à operação", while 24 n.º 4 a) and n.º 5 b) accept a
  "conta bancária única, ainda que não exclusiva"; read as the same account.
* 27 n.º 7 (last payment request) and 24 n.º 2 b) (final report) share the same 90-day deadline
  (`ultimo_pedido_e_relatorio_mesmo_prazo`).
* 27 n.º 6 + n.º 4: the 10 % floor caps the number of interim requests at 10 for the whole operation, below the
  12 slots of a three-year plan (`pedidos_max_10`).
* 27 n.º 10 applies only "No ano do encerramento": with a closing date in the first half of a year, a last request
  submitted in the previous year but less than six months before closing escapes it (`n10_ano_anterior`).
* Reaching the plan cap needs at least 40 farmers in section I and 6 in sections II-IV (`teto_plano_I_40`,
  `teto_plano_II_6`).

## Findings
* 27 n.º 9 (depends on the reading): «O disposto nos n.os 2 e 3 não é aplicável à forma de apoio
  prevista no artigo 9.º, no n.º 4 do artigo 14.º e no n.º 4 do artigo 19.º». The identical flat
  rate of 19-E n.º 4 («é de 40 % dos custos diretos com pessoal»; section IV, added later) is not
  listed.
  - If the list is closed, section IV flat-rate amounts must be «despesas efetivamente realizadas e
    pagas» proved by bank statement, whereas the same flat rate in sections II and III is exempt
    (`exigeProvaPagamento`, `taxaFixa_IV_exige_prova`).
  - If the list is not closed, because a flat rate is by nature not proved by invoices and the
    reason is the same in section IV, that section is exempt too and the defect disappears. No
    definition encodes that second reading.

## Left out
Unit-cost values (annexed to each aviso), selection criteria and their weights (aviso), the annex of reductions of
31 n.º 2 (not in this batch), EU Regulations 651/2014, 2021/2115, 2021/2116 and DL 12/2023 content (only cited).
-/

namespace Law.Acts.Portaria_232_A_2025.P007

open Law Law.Prazos

/-! ## Helpers -/

/-- Completed years of age on date `t` for a birth date `b`. -/
def ageAt (b t : Date) : Nat :=
  if b.m < t.m ∨ (b.m = t.m ∧ b.d ≤ t.d) then t.y - b.y else t.y - b.y - 1

/-- The date `n` working days after `t` (start excluded) in calendar `C`. -/
def bizAfter (C : Cal) (t : Date) (n : Nat) : Date := Date.ofDays (addC C.biz t.toDays n)

/-- The four sections of Chapter II. -/
inductive Section where
  | I    -- young farmers (art. 6-10)
  | II   -- agro-silvo-environmental commitments (art. 11-15)
  | III  -- collective irrigation (art. 16-19)
  | IV   -- precision agriculture (art. 19-A-19-E)
  deriving DecidableEq, Repr

/-! ## Art. 3 f) -/

/-- Source: Portaria 232-A/2025 [decreto] art. 3 f) (vigor 1900-01-01). Young farmer: aged 18 to 40 inclusive on the
application date and installing for the first time. -/
def jovemAgricultor (birth application : Date) (primeiraInstalacao : Bool) : Bool :=
  decide (18 ≤ ageAt birth application) && decide (ageAt birth application ≤ 40) && primeiraInstalacao

/-- The day before the 41st birthday still qualifies; the birthday itself does not. -/
theorem jovem_41_cliff :
    jovemAgricultor ⟨1985, 6, 1⟩ ⟨2026, 5, 31⟩ true = true ∧
    jovemAgricultor ⟨1985, 6, 1⟩ ⟨2026, 6, 1⟩ true = false := by decide

/-! ## Common: temporal eligibility of the action plan -/

def floor2025 : Date := ⟨2025, 1, 1⟩

/-- Source: Portaria 232-A/2025 [decreto] art. 7 n.º 4 (vigor 1900-01-01); art. 12 n.º 2 (vigor 1900-01-01); art. 17
n.º 2 (vigor 1900-01-01); art. 19-C n.º 2 (vigor 2026-10-22). The aviso's temporal-eligibility date may not precede
2025-01-01, except in section IV where no floor is stated. -/
def avisoElegTemporalOk (s : Section) (avisoStart : Date) : Bool :=
  match s with
  | .IV => true
  | _ => decide (floor2025 ≤ avisoStart)

theorem floor_only_in_I_to_III :
    avisoElegTemporalOk .IV ⟨2024, 6, 1⟩ = true ∧ avisoElegTemporalOk .II ⟨2024, 6, 1⟩ = false := by decide

/-- Duration up to three years. -/
def ateTresAnos (start finish : Date) : Bool := decide (finish ≤ addMonths start 36)

/-! ## Art. 7 (section I) -/

/-- Elements of a section I action plan (art. 7 n.º 2). -/
structure PlanoI where
  necessidades : Bool          -- a)
  estimativaJovens : Bool      -- b)
  areaGeografica : Bool        -- c)
  candidaturasC22 : Bool       -- d) (optional, n.º 3)
  anosAcompanhamento : Nat     -- e) follow-up period, years
  visitasPorAno : Nat          -- e) i)
  relatoriosPorAno : Nat       -- e) ii)
  pedidosPagamento : Bool      -- e) iii)
  pedidosAlteracao : Bool      -- e) iv)
  relatorioFinal : Bool        -- e) v)
  promoveCapacitacao : Bool    -- n.º 2 first sentence
  start : Date

/-- Source: Portaria 232-A/2025 [decreto] art. 7 n.ºs 1-4 (vigor 1900-01-01). Section I operation eligibility: fits
art. 2 objectives, action plan with elements a)-c) and e) (three years, three visits and three reports a year, payment
and amendment requests, final report), d) optional (n.º 3), start after the aviso date. -/
def elegivelI (objetivosArt2 : Bool) (p : PlanoI) (avisoDate : Date) : Bool :=
  objetivosArt2 && p.promoveCapacitacao && p.necessidades && p.estimativaJovens && p.areaGeografica &&
  decide (p.anosAcompanhamento = 3) && decide (3 ≤ p.visitasPorAno) && decide (3 ≤ p.relatoriosPorAno) &&
  p.pedidosPagamento && p.pedidosAlteracao && p.relatorioFinal && decide (avisoDate < p.start)

/-- Element d) never affects eligibility (n.º 3). -/
theorem elegivelI_sem_d (o : Bool) (p : PlanoI) (a : Date) (b : Bool) :
    elegivelI o { p with candidaturasC22 := b } a = elegivelI o p a := rfl

/-- Visits/reports per young farmer over the follow-up (n.º 2 e) i)-ii)): 3 a year for 3 years, plus a final report. -/
def visitasTotais : Nat := 3 * 3
def relatoriosTotais : Nat := 3 * 3 + 1

/-! ## Art. 12, 17, 19-C (sections II-IV) -/

structure PlanoII_IV where
  sensibilizacao : Bool        -- a)
  normasOuConhecimento : Bool  -- b)
  elementos : Bool             -- d) all listed elements present
  start : Date
  finish : Date

/-- Source: Portaria 232-A/2025 [decreto] art. 12 n.º 1 (vigor 1900-01-01); art. 17 n.º 1 (vigor 1900-01-01); art.
19-C n.º 1 (vigor 2026-10-22). Sections II-IV operation eligibility: art. 2 objectives, plan with a), b), duration up
to three years (c), the listed elements (d), start after the aviso date (e). -/
def elegivelII_IV (objetivosArt2 : Bool) (p : PlanoII_IV) (avisoDate : Date) : Bool :=
  objetivosArt2 && p.sensibilizacao && p.normasOuConhecimento && ateTresAnos p.start p.finish && p.elementos &&
  decide (avisoDate < p.start)

/-! ## Art. 9 (section I support) -/

def euro (n : Nat) : Nat := n * 100

/-- Source: Portaria 232-A/2025 [decreto] art. 9 n.º 3 (vigor 1900-01-01). € 1 000 000 per action plan. -/
def tetoPlanoI : Nat := euro 1000000
/-- Source: Portaria 232-A/2025 [decreto] art. 9 n.º 4 (vigor 1900-01-01); art. 14 n.º 6 (vigor 1900-01-01); art. 19
n.º 6 (vigor 1900-01-01); art. 19-E n.º 6 (vigor 2026-10-22). 100 % up to € 25 000 per farmer as final beneficiary. -/
def tetoAgricultor : Nat := euro 25000

/-- Source: Portaria 232-A/2025 [decreto] art. 9 n.ºs 1-4 (vigor 1900-01-01). Non-repayable unit-cost support:
per farmer, unit costs of the actions done (values from the aviso annex) at 100 % capped at € 25 000; plan capped at
€ 1 000 000. Input: list of per-farmer unit-cost totals in cents. -/
def apoioI (custosPorAgricultor : List Nat) : Nat :=
  min tetoPlanoI (custosPorAgricultor.map (fun c => min c tetoAgricultor)).sum

theorem apoioI_le_farmers (l : List Nat) : apoioI l ≤ tetoAgricultor * l.length := by
  unfold apoioI
  have : ∀ l : List Nat, (l.map (fun c => min c tetoAgricultor)).sum ≤ tetoAgricultor * l.length := by
    intro l; induction l with
    | nil => simp
    | cons x t ih => simp only [List.map_cons, List.sum_cons, List.length_cons, Nat.mul_succ]; omega
  have := this l; omega

/-- Reaching the € 1 000 000 plan cap requires at least 40 farmers. -/
theorem teto_plano_I_40 (l : List Nat) (h : apoioI l = tetoPlanoI) : 40 ≤ l.length := by
  have := apoioI_le_farmers l
  simp only [tetoPlanoI, tetoAgricultor, euro] at *; omega

/-! ## Art. 14, 19, 19-E (sections II-IV support) -/

/-- Source: Portaria 232-A/2025 [decreto] art. 14 n.º 5 (vigor 1900-01-01); art. 19 n.º 5 (vigor 1900-01-01); art.
19-E n.º 5 (vigor 2026-10-22). € 150 000 per action plan. -/
def tetoPlanoII_IV : Nat := euro 150000

/-- Source: Portaria 232-A/2025 [decreto] art. 14 n.º 4 (vigor 1900-01-01); art. 19 n.º 4 (vigor 1900-01-01); art.
19-E n.º 4 (vigor 2026-10-22). Flat rate: 40 % of the direct staff costs (floored to the cent). -/
def taxaFixa (custosPessoal : Nat) : Nat := custosPessoal * 40 / 100

/-- Source: Portaria 232-A/2025 [decreto] art. 14 n.ºs 1-6 (vigor 1900-01-01); art. 19 n.ºs 1-6 (vigor 1900-01-01);
art. 19-E n.ºs 1-6 (vigor 2026-10-22). Non-repayable support = reimbursed direct staff costs + 40 % flat rate, at
100 %, capped at € 25 000 per final beneficiary and € 150 000 per plan. -/
def apoioII_IV (custosPessoal nBeneficiarios : Nat) : Nat :=
  min tetoPlanoII_IV (min (custosPessoal + taxaFixa custosPessoal) (tetoAgricultor * nBeneficiarios))

/-- Reaching the € 150 000 plan cap requires at least 6 final beneficiaries. -/
theorem teto_plano_II_6 (c n : Nat) (h : apoioII_IV c n = tetoPlanoII_IV) : 6 ≤ n := by
  simp only [apoioII_IV, tetoPlanoII_IV, tetoAgricultor, euro] at *; omega

/-- The plan cap is reached from € 107 142,86 of staff costs (with enough beneficiaries). -/
theorem teto_custos_pessoal (n : Nat) (hn : 6 ≤ n) :
    apoioII_IV 10714286 n = tetoPlanoII_IV ∧ apoioII_IV 10714285 n < tetoPlanoII_IV := by
  simp only [apoioII_IV, tetoPlanoII_IV, tetoAgricultor, euro, taxaFixa]; omega

/-! ## Art. 22 (analysis and decision of applications) -/

/-- Source: Portaria 232-A/2025 [decreto] art. 22 n.ºs 3, 6 (vigor 1900-01-01). From the application deadline:
opinion within 45 working days, decision within 60 working days, notification within 5 working days of the decision. -/
def prazoParecer (C : Cal) (dataLimite : Date) : Date := bizAfter C dataLimite 45
def prazoDecisao (C : Cal) (dataLimite : Date) : Date := bizAfter C dataLimite 60
def prazoComunicacao (C : Cal) (decisao : Date) : Date := bizAfter C decisao 5

/-- Source: Portaria 232-A/2025 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Failure to deliver requested documents or
to reply is a ground for non-approval. -/
def fundamentoNaoAprovacao (solicitado entregue : Bool) : Bool := solicitado && !entregue

/-- The decision deadline is always later than the opinion deadline, in every calendar. -/
theorem parecer_antes_decisao (C : Cal) (d : Date) :
    addC C.biz d.toDays 45 < addC C.biz d.toDays 60 := addC_strict _ _ (by decide)

/-- A decision on its last day is notified at the latest 65 working days after the deadline. -/
theorem comunicacao_65 (C : Cal) (d : Date) :
    addC C.biz (addC C.biz d.toDays 60) 5 = addC C.biz d.toDays 65 := (addC_add _ _ 60 5).symm

/-! ## Art. 23 (acceptance) -/

/-- Source: Portaria 232-A/2025 [decreto] art. 23 n.º 2 (vigor 1900-01-01). The approval lapses if the acceptance is
not submitted within 30 working days of notification, unless a justified reason not attributable to the beneficiary is
accepted by the managing authority. -/
def aprovacaoCaduca (C : Cal) (notificacao : Date) (submissao : Option Date) (motivoJustificadoAceite : Bool) : Bool :=
  !motivoJustificadoAceite &&
  match submissao with
  | none => true
  | some s => decide (addC C.biz notificacao.toDays 30 < s.toDays)

/-! ## Art. 24 (obligations) -/

/-- Source: Portaria 232-A/2025 [decreto] art. 24 n.º 1 d) (vigor 2026-10-22). Documents kept for three years from
closure (or EC acceptance of the closure declaration), or longer if national or State-aid law says so. -/
def fimConservacao (encerramento : Date) (outroPrazo : Option Date) : Date :=
  let base := addMonths encerramento 36
  match outroPrazo with
  | some o => if base < o then o else base
  | none => base

/-- Source: Portaria 232-A/2025 [decreto] art. 24 n.º 2 b) (vigor 2026-10-22). Final report within 90 calendar days
after the plan's conclusion (extendable under n.º 8). -/
def prazoRelatorioFinal (conclusao : Date) : Date := conclusao.addDays 90

/-- Source: Portaria 232-A/2025 [decreto] art. 24 n.º 3 b), n.º 4 b), n.º 5 d) (vigor 2026-10-22). Annual progress
report on year `y`: due 31 March of `y+1` (sections I, III) or 30 April of `y+1` (sections II, IV). -/
def prazoRelatorioAnual : Section → Nat → Date
  | .I, y | .III, y => ⟨y + 1, 3, 31⟩
  | .II, y | .IV, y => ⟨y + 1, 4, 30⟩

/-- Source: Portaria 232-A/2025 [decreto] art. 24 n.º 4 a), n.º 5 b) (vigor 2026-10-22). Single (not necessarily
exclusive) bank account required in sections II, III, IV, save justified cases; not required by art. 24 in section I. -/
def contaUnicaExigida : Section → Bool
  | .I => false
  | _ => true

/-- Source: Portaria 232-A/2025 [decreto] art. 24 n.ºs 8-10 (vigor 2026-10-22). Grounds that may lead to revocation:
final report not submitted on time (n.º 9, unless extended under n.º 8), last payment request late (n.º 10, art. 27
n.º 7, unless extended under art. 27 n.º 8). -/
def fundamentoRevogacao (conclusao : Date) (relatorio : Option Date) (prorrogRelatorio : Bool)
    (ultimoPedido : Option Date) (prorrogPedido : Bool) : Bool :=
  let late (x : Option Date) := match x with
    | none => true
    | some t => decide (prazoRelatorioFinal conclusao < t)
  (!prorrogRelatorio && late relatorio) || (!prorrogPedido && late ultimoPedido)

/-! ## Art. 27 (payment requests) -/

/-- Source: Portaria 232-A/2025 [decreto] art. 27 n.º 4 (vigor 2026-09-09). Advance at most 50 % of the approved public
expense, against a guarantee of 100 % of the advance. -/
def adiantamentoOk (despesaPublica adiantamento garantia : Nat) : Bool :=
  decide (2 * adiantamento ≤ despesaPublica) && decide (adiantamento ≤ garantia)

/-- Source: Portaria 232-A/2025 [decreto] art. 27 n.º 6 (vigor 2026-09-09). At most four (non-advance) requests per
year, each at least 10 % of the approved public expense. Input: requests of one year. -/
def pedidosAnoOk (despesaPublica : Nat) (pedidos : List Nat) : Bool :=
  decide (pedidos.length ≤ 4) && pedidos.all (fun p => decide (despesaPublica ≤ 10 * p))

theorem len_mul_le (A : Nat) (l : List Nat) (h : ∀ x ∈ l, A ≤ 10 * x) : l.length * A ≤ 10 * l.sum := by
  induction l with
  | nil => simp
  | cons x t ih =>
    have hx := h x (by simp)
    have ht := ih (fun y hy => h y (by simp [hy]))
    simp only [List.length_cons, List.sum_cons, Nat.succ_mul]; omega

/-- Over the whole operation, the 10 % floor allows at most 10 interim requests (whatever the number of years). -/
theorem pedidos_max_10 (A : Nat) (hA : 0 < A) (l : List Nat) (h : ∀ x ∈ l, A ≤ 10 * x) (hs : l.sum ≤ A) :
    l.length ≤ 10 := by
  have := len_mul_le A l h
  have h2 : l.length * A ≤ 10 * A := by omega
  exact Nat.le_of_mul_le_mul_right h2 hA

/-- Six months before `t` (day clamped to the month's length). -/
def seisMesesAntes (t : Date) : Date :=
  let m0 := t.y * 12 + (t.m - 1) - 6
  let y := m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 232-A/2025 [decreto] art. 27 n.ºs 7, 8, 10 (vigor 2026-09-09). Last payment request within 90
calendar days of the plan's conclusion (unless IFAP extends it), and, in the PEPAC closing year, at least six months
before the closing date. -/
def ultimoPedidoTempestivo (conclusao submissao encerramento : Date) (prorrogado : Bool) : Bool :=
  (prorrogado || decide (submissao ≤ conclusao.addDays 90)) &&
  (decide (submissao.y ≠ encerramento.y) || decide (submissao ≤ seisMesesAntes encerramento))

theorem ultimo_pedido_e_relatorio_mesmo_prazo (c : Date) : c.addDays 90 = prazoRelatorioFinal c := rfl

/-- n.º 10 bites only in the closing year: closing on 31 Mar 2030, a request on 15 Dec 2029 (3½ months before) is on
time, one on 15 Jan 2030 is not. -/
theorem n10_ano_anterior :
    ultimoPedidoTempestivo ⟨2029, 11, 1⟩ ⟨2029, 12, 15⟩ ⟨2030, 3, 31⟩ false = true ∧
    ultimoPedidoTempestivo ⟨2029, 11, 1⟩ ⟨2030, 1, 15⟩ ⟨2030, 3, 31⟩ true = false := by decide

/-- Support components. -/
inductive Componente where
  | custoUnitario   -- art. 9
  | custoReal       -- art. 14/19/19-E n.º 3
  | taxaFixa        -- art. 14/19/19-E n.º 4
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2025 [decreto] art. 27 n.ºs 2, 3, 9 (vigor 2026-09-09). Whether the request must relate to
expenses actually paid, proved by bank statement: yes, except the art. 9 form (section I) and the flat rate of art. 14
n.º 4 and art. 19 n.º 4 (literal list; art. 19-E n.º 4 not cited). -/
def exigeProvaPagamento (s : Section) (c : Componente) : Bool :=
  match s, c with
  | .I, _ => false
  | .II, .taxaFixa | .III, .taxaFixa => false
  | _, _ => true

/-- Finding (depends on the reading): if the list of art. 27 n.º 9 is closed, the identical 40 %
flat rate needs proof of payment in section IV only. If n.º 9 also covers art. 19-E n.º 4, for the
same reason, the defect disappears. -/
theorem taxaFixa_IV_exige_prova :
    exigeProvaPagamento .IV .taxaFixa = true ∧
    exigeProvaPagamento .II .taxaFixa = false ∧ exigeProvaPagamento .III .taxaFixa = false := by decide

/-! ## Art. 28 (analysis of payment requests) -/

/-- Source: Portaria 232-A/2025 [decreto] art. 28 n.ºs 1, 2, 5 (vigor 1900-01-01). Opinion within 45 working days of
submission; non-delivery of requested elements is a ground for non-approval; the last request is validated only after
the final report (art. 24 n.º 2 b)) is approved. -/
def prazoParecerPagamento (C : Cal) (submissao : Date) : Date := bizAfter C submissao 45
def validacaoPossivel (ultimo relatorioAprovado solicitado entregue : Bool) : Bool :=
  !fundamentoNaoAprovacao solicitado entregue && (!ultimo || relatorioAprovado)

/-! ## Art. 31 (reductions) -/

/-- Source: Portaria 232-A/2025 [decreto] art. 31 n.ºs 3-4 (vigor 1900-01-01). If declared exceeds validated by more
than 10 % (of the validated amount), the base is the validated amount minus the difference again; never below zero. -/
def montanteAposReducao (declarado validado : Nat) : Nat :=
  let dif := declarado - validado
  if 10 * dif > validado then validado - dif else validado

/-- Alternative reading: 10 % of the declared amount. -/
def montanteAposReducaoD (declarado validado : Nat) : Nat :=
  let dif := declarado - validado
  if 10 * dif > declarado then validado - dif else validado

/-- Cliff at the 10 % threshold: one more cent declared costs about 10 % of the support. -/
theorem reducao_cliff : montanteAposReducao 110000 100000 = 100000 ∧ montanteAposReducao 110001 100000 = 89999 := by
  decide

/-- n.º 4 binds exactly when the declared amount exceeds twice the validated one. -/
theorem reducao_zero (d v : Nat) (h : 2 * v ≤ d) (hv : 0 < v) : montanteAposReducao d v = 0 := by
  simp only [montanteAposReducao]; split <;> omega

theorem reducao_leituras_diferem :
    montanteAposReducao 110500 100000 = 89500 ∧ montanteAposReducaoD 110500 100000 = 100000 := by decide

theorem reducao_le (d v : Nat) : montanteAposReducao d v ≤ v := by
  simp only [montanteAposReducao]; split <;> omega

end Law.Acts.Portaria_232_A_2025.P007
