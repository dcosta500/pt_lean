import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 311/2018 (wine-sector promotion support), part 7

## Articles formalized
[decreto] 6 (one-year maximum duration, eligible-expense window), 12 (exclusion for failing art. 11, ranking by
score until the Community budget is exhausted, pro rata among tied projects at the margin, exclusion below the
minimum eligible investment after pro rata, 90-day decision, 10 working-day complaint), 13 (15 working days for the
OP to send the termo de aceitação, 30 working days to sign it or the approval lapses), 14 (beneficiary obligations,
5-year document retention, final report within 90 days and before the last payment request), 15 (modification
requests: deadline, inadmissibility grounds a) and d), 45-day decision from a complete request), 16 (at most one
advance and one payment request, two payment requests for art. 5 c)–e) beneficiaries, advance ≤ 80 % against an
equal guarantee, deadlines, accepted means of payment), 17 (payment by the last working day of the month in which
120 / 30 days elapse, deduction of the advance, guarantee release within 60 days), 18 (denúncia by the beneficiary,
refund within 30 days, default interest afterwards), 20 (degree of financial execution, 50 % minimum),
21 (20 % reduction below 50 %, resolution for late report / payment request).
Triaged: none.

## Modelling choices and readings
* Money is in cents as `Nat` (all amounts here are non-negative). Days are day numbers (`Date.toDays`), as in
  `Law.Prazos`. "Dias seguidos" are plain additions; "dias úteis" are counted with `Law.Prazos.addC` over an input
  working-day calendar `biz` (start day excluded). The statute gives no roll-over rule for continuous periods, so none
  is applied.
* 6 n.º 1: "duração máxima de um ano" is read as end ≤ start + 12 months (CC 279 c), `Law.Prazos.addMonths`).
* 12 n.ºs 4–5: the ranking is given in closed form (`alloc`): a project receives its full Community support if all
  projects with a strictly higher score, plus all projects with its own score, fit in the budget; otherwise the
  remainder left by the higher scores is shared pro rata (floored) among the projects with that score. A lone project
  at the margin (no tie) is read as receiving the remainder ("até ao esgotamento do orçamento disponível"); n.º 5
  speaks only of ties, so the alternative reading (lone marginal project gets nothing) is not modelled.
  The pro rata factor is applied equally to the eligible investment for the n.º 6 minimum.
* 13 n.º 3 gives no start for the 30 working days; read as running from receipt of the termo sent under n.º 2.
* 14 i) / 15 n.º 2 / 16 n.º 3 / 18 n.º 3: "previamente ao (primeiro / último) pedido de pagamento" is read as
  "no later than the day of" that request (or no such request yet).
* 16 n.º 4: «o primeiro pedido de pagamento corresponda a um montante mínimo de 200 mil euros de investimento total
  aprovado» is read as the first request covering ≥ € 200 000 of investment (`segundoPedidoAdmissivel`); the reading
  "total approved investment ≥ € 200 000" differs (`leituras_16_4_diferem`).
* 21 n.º 3: the 20 % reduction applies to the support otherwise due (`apoioApurado`, an input); the grade of
  art. 20 is computed before any penalty. Força maior (Reg. (UE) 1306/2013 art. 2 n.º 2) is a `Bool` input.
* Judgement inputs: art. 11 eligibility, the aviso exceptions (6 n.º 2), "lei especial" (14 f)), compliance with the
  qualitative obligations of 14 n.º 2, provision of complementary elements (16 n.º 7).

## Notes (not findings)
* 14 j) repeats the 90-day limit of 14 i) for the case of no second payment request; it only drops the precedence
  requirement (harmless redundancy).
* 15 n.º 6 counts 45 days "após a data de submissão", n.º 7 moves the start to the complete request; n.º 7 governs.
* 17 n.º 2: the payment deadline is the last working day of the month in which the 120 (30) days are completed, which
  can fall before the 120th day when that day is the last calendar day of the month on a weekend
  (`prazo_pagamento_pode_anteceder`). This shortens the OP's time; not an inconsistency.
* 21 n.º 3 is a cliff: one cent less of executed support below the 50 % line costs 20 % of the support
  (`penalizacao_degrau`). It is the stated design.
* 17 n.º 3: deduction of the advance is truncated at zero (`Nat` subtraction); the statute does not address an
  advance larger than the payment request.

## Findings
None.

## Left out
The aviso contents (dates, budget, minimum investment: inputs), the CPA procedure for the complaint and the grounds
of exclusion (12 n.º 8), information flows between EG and OP (12 n.º 9, 13 n.º 4), art. 16 n.º 8 certificates, the
interest rate of 18 n.º 4 (an input).
-/

namespace Law.Acts.Portaria_311_2018.P007

open Law

/-! ## Art. 6 — duration and eligible-expense window -/

/-- Source: Portaria 311/2018 [decreto] art. 6 n.º 1 (vigor 2020-12-18). The execution period fixed in the aviso
lasts at most one year. -/
def duracaoValida (inicio fim : Date) : Bool :=
  inicio.toDays ≤ fim.toDays && fim.toDays ≤ (Law.Prazos.addMonths inicio 12).toDays

/-- Source: Portaria 311/2018 [decreto] art. 6 n.º 2 (vigor 2020-12-18). An expense is supported if it relates to
an approved and executed action and falls within the material execution period, save aviso exceptions. -/
def despesaElegivel (inicio fim dia : Nat) (acaoAprovadaExecutada excecaoAviso : Bool) : Bool :=
  acaoAprovadaExecutada && ((inicio ≤ dia && dia ≤ fim) || excecaoAviso)

/-! ## Art. 12 — analysis, ranking, pro rata -/

/-- A candidate project: priority score (anexo I), requested Community support and eligible investment (cents). -/
structure Cand where
  score : Nat
  support : Nat
  invest : Nat
  deriving Repr

/-- Sum of the Community support of the candidates whose score satisfies `p`. -/
def sumSup (p : Nat → Bool) : List Cand → Nat
  | [] => 0
  | c :: l => (if p c.score then c.support else 0) + sumSup p l

/-- Source: Portaria 311/2018 [decreto] art. 12 n.ºs 1–2 (vigor 2020-12-18). Projects failing the eligibility
and formal criteria of art. 11 are excluded outright. -/
def admitido (cumpreArt11 : Bool) : Bool := cumpreArt11

/-- Budget left for the score group `s` after all strictly higher scores. -/
def remanescente (budget : Nat) (l : List Cand) (s : Nat) : Nat := budget - sumSup (fun x => decide (s < x)) l

/-- Whether the whole score group `s` fits in what is left. -/
def grupoCabe (budget : Nat) (l : List Cand) (s : Nat) : Bool :=
  sumSup (· == s) l ≤ remanescente budget l s

/-- Source: Portaria 311/2018 [decreto] art. 12 n.ºs 3–5 (vigor 2020-12-18). Support allocated to `c` among the
eligible projects `l` with Community budget `budget`: decreasing score until exhaustion, pro rata among ties. -/
def alloc (budget : Nat) (l : List Cand) (c : Cand) : Nat :=
  if grupoCabe budget l c.score then c.support
  else c.support * remanescente budget l c.score / sumSup (· == c.score) l

/-- Source: Portaria 311/2018 [decreto] art. 12 n.º 6 (vigor 2020-12-18). After pro rata, a project is excluded if
its (equally reduced) eligible investment falls below the aviso minimum, when one is set. -/
def excluidoPosRateio (budget : Nat) (l : List Cand) (c : Cand) (minimo : Option Nat) : Bool :=
  let inv := if grupoCabe budget l c.score then c.invest
    else c.invest * remanescente budget l c.score / sumSup (· == c.score) l
  match minimo with
  | some m => decide (inv < m)
  | none => false

/-- Source: Portaria 311/2018 [decreto] art. 12 n.º 7 (vigor 2020-12-18). Decision within 90 continuous days of the
complete application. -/
def prazoDecisao (completa : Nat) : Nat := completa + 90

/-- Source: Portaria 311/2018 [decreto] art. 12 n.º 7 (vigor 2020-12-18). Complaint within 10 working days of the
notification of the decision. -/
def prazoReclamacao (biz : Nat → Bool) (notificacao : Nat) : Nat := Law.Prazos.addC biz notificacao 10

theorem sumSup_split (s : Nat) (l : List Cand) :
    sumSup (fun x => decide (s < x)) l + sumSup (· == s) l ≤ sumSup (fun _ => true) l := by
  induction l with
  | nil => simp [sumSup]
  | cons c l ih =>
    simp only [sumSup] at ih ⊢
    by_cases h1 : c.score > s
    · have : (c.score == s) = false := by simp; omega
      simp [h1, this]; omega
    · by_cases h2 : c.score = s
      · subst h2; simp; omega
      · have : (c.score == s) = false := by simp; omega
        simp [h1, this]; omega

theorem sumSup_higher (s1 s2 : Nat) (h : s2 < s1) (l : List Cand) :
    sumSup (fun x => decide (s1 < x)) l + sumSup (· == s1) l ≤ sumSup (fun x => decide (s2 < x)) l := by
  induction l with
  | nil => simp [sumSup]
  | cons c l ih =>
    simp only [sumSup] at ih ⊢
    by_cases h1 : c.score > s1
    · have a : (c.score == s1) = false := by simp; omega
      have b : decide (c.score > s2) = true := by simp; omega
      simp [h1, a, b]; omega
    · by_cases h2 : c.score = s1
      · subst h2; simp [h]; omega
      · have a : (c.score == s1) = false := by simp; omega
        simp [h1, a]; omega

/-- A project never receives more than it requested. -/
theorem alloc_le (budget : Nat) (l : List Cand) (c : Cand) : alloc budget l c ≤ c.support := by
  unfold alloc grupoCabe
  split
  · exact Nat.le_refl _
  · rename_i h
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm (sumSup _ l)]
    apply Nat.mul_le_mul_left
    simp at h; omega

/-- 12 n.º 4: when total demand fits in the budget, every eligible project gets its full support. -/
theorem sem_excesso_tudo_aprovado (budget : Nat) (l : List Cand) (c : Cand)
    (h : sumSup (fun _ => true) l ≤ budget) : alloc budget l c = c.support := by
  have := sumSup_split c.score l
  unfold alloc grupoCabe remanescente
  simp; omega

/-- Ranking: if the budget reaches score `s2` (it is not exhausted by higher scores), every project scoring above
`s2` is funded in full, so pro rata only ever touches one score group. -/
theorem prioridade_estrita (budget : Nat) (l : List Cand) (s2 : Nat) (c1 : Cand)
    (hb : sumSup (fun x => decide (s2 < x)) l < budget) (h : s2 < c1.score) : alloc budget l c1 = c1.support := by
  have := sumSup_higher c1.score s2 h l
  unfold alloc grupoCabe remanescente
  simp; omega

/-- 12 n.º 6: pro rata can push a tied project below the aviso minimum investment. -/
theorem rateio_pode_excluir :
    excluidoPosRateio 100 [⟨10, 100, 200⟩, ⟨10, 100, 200⟩] ⟨10, 100, 200⟩ (some 150) = true := by decide

/-! ## Art. 13 — termo de aceitação -/

/-- Source: Portaria 311/2018 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The OP sends the termo within 15 working
days of learning of the approval. -/
def prazoEnvioTermo (biz : Nat → Bool) (conhecimento : Nat) : Nat := Law.Prazos.addC biz conhecimento 15

/-- Source: Portaria 311/2018 [decreto] art. 13 n.ºs 1, 3 (vigor 1900-01-01). The approval lapses unless the
beneficiary signs the termo within 30 working days (read: of its receipt). -/
def aprovacaoCaduca (biz : Nat → Bool) (rececao : Nat) (assinatura : Option Nat) : Bool :=
  match assinatura with
  | some d => decide (Law.Prazos.addC biz rececao 30 < d)
  | none => true

/-- 13 n.ºs 2–3 together: if the OP is on time, the beneficiary's last day to sign is at most 45 working days after
the OP learned of the approval. -/
theorem assinatura_limite_total (biz : Nat → Bool) (conhecimento rececao : Nat)
    (h : rececao ≤ prazoEnvioTermo biz conhecimento) :
    Law.Prazos.addC biz rececao 30 ≤ Law.Prazos.addC biz conhecimento 45 := by
  have := Law.Prazos.addC_mono_s biz h 30
  unfold prazoEnvioTermo at this
  rw [show 45 = 15 + 30 from rfl, Law.Prazos.addC_add]; exact this

/-! ## Art. 14 — obligations -/

/-- Qualitative obligations of art. 14 n.º 2 a)–h) (judged facts). -/
structure Obrigacoes where
  executaNosTermos : Bool    -- a)
  disponibilizaElementos : Bool  -- b)
  submeteControlo : Bool     -- c)
  autorizaInformacoes : Bool -- d)
  contabilidadeOrganizada : Bool -- e)
  conservaDocumentos : Bool  -- f)
  registoAtualizado : Bool   -- g)
  contaBancariaUnica : Bool  -- h) (or an exception of the complementary norms)

/-- Source: Portaria 311/2018 [decreto] art. 14 n.º 2 f) (vigor 2020-12-18). Documents are kept for five years after
the end of the project, unless a special law sets another period (`prazoEspecial`). -/
def fimConservacao (fimProjeto : Date) (prazoEspecial : Option Date) : Date :=
  match prazoEspecial with
  | some d => d
  | none => Law.Prazos.addMonths fimProjeto 60

/-- Source: Portaria 311/2018 [decreto] art. 14 n.º 2 i), j) (vigor 2020-12-18). Final report within 90 continuous
days of the end of material execution and, if a last payment request is submitted, no later than it. -/
def relatorioTempestivo (fimExecucao relatorio : Nat) (ultimoPedido : Option Nat) : Bool :=
  decide (relatorio ≤ fimExecucao + 90) &&
    match ultimoPedido with
    | some p => decide (relatorio ≤ p)
    | none => true

/-- Source: Portaria 311/2018 [decreto] art. 14 n.ºs 1–2 (vigor 2020-12-18). Compliance with all obligations. -/
def cumpreObrigacoes (o : Obrigacoes) (fimExecucao relatorio : Nat) (ultimoPedido : Option Nat) : Bool :=
  o.executaNosTermos && o.disponibilizaElementos && o.submeteControlo && o.autorizaInformacoes &&
  o.contabilidadeOrganizada && o.conservaDocumentos && o.registoAtualizado && o.contaBancariaUnica &&
  relatorioTempestivo fimExecucao relatorio ultimoPedido

/-! ## Art. 15 — modifications -/

/-- A modification request. -/
structure PedidoModificacao where
  submissao : Nat
  alteraPontuacao : Bool
  investimentoTotal : Nat

/-- Source: Portaria 311/2018 [decreto] art. 15 n.ºs 2, 3 a), d) (vigor 2020-12-18). A modification request is
admissible if submitted by the end of material execution and before the first payment request, it does not change
the priority score where art. 12 n.º 4 ranking applied, and it does not exceed the approved total investment. -/
def modificacaoAdmissivel (p : PedidoModificacao) (fimExecucao : Nat) (primeiroPedido : Option Nat)
    (houveHierarquizacao : Bool) (investimentoAprovado : Nat) : Bool :=
  decide (p.submissao ≤ fimExecucao) &&
  (match primeiroPedido with | some d => decide (p.submissao ≤ d) | none => true) &&
  !(houveHierarquizacao && p.alteraPontuacao) &&
  decide (p.investimentoTotal ≤ investimentoAprovado)

/-- Source: Portaria 311/2018 [decreto] art. 15 n.ºs 6–7 (vigor 2020-12-18). EG decision within 45 continuous days
of a complete, reasoned and correctly submitted request. -/
def prazoDecisaoModificacao (pedidoCompleto : Nat) : Nat := pedidoCompleto + 45

/-! ## Art. 16 — advance and payment requests -/

/-- Beneficiaries of art. 5 a)–e). -/
inductive Beneficiario where
  | empresa | organizacaoProdutores | associacaoProfissional | interprofissional | organismoPublico
  deriving DecidableEq, Repr

/-- Source: Portaria 311/2018 [decreto] art. 5 c), d), e) (vigor 1900-01-01). Professional associations,
interprofessional organisations and public bodies of the wine sector. -/
def beneficiarioCDE : Beneficiario → Bool
  | .associacaoProfissional | .interprofissional | .organismoPublico => true
  | _ => false

/-- Source: Portaria 311/2018 [decreto] art. 16 n.º 4 (vigor 2020-12-18). A second payment request is admissible for
art. 5 c)–e) beneficiaries whose first request covers at least € 200 000 of approved investment, submitted by the end
of material execution. -/
def segundoPedidoAdmissivel (b : Beneficiario) (investimentoPrimeiroPedido : Nat) (diaPrimeiro fimExecucao : Nat) :
    Bool :=
  beneficiarioCDE b && decide (20000000 ≤ investimentoPrimeiroPedido) && decide (diaPrimeiro ≤ fimExecucao)

/-- Source: Portaria 311/2018 [decreto] art. 16 n.ºs 1, 4 (vigor 2020-12-18). Maximum number of payment requests. -/
def maxPedidosPagamento (b : Beneficiario) (investimentoPrimeiroPedido diaPrimeiro fimExecucao : Nat) : Nat :=
  if segundoPedidoAdmissivel b investimentoPrimeiroPedido diaPrimeiro fimExecucao then 2 else 1

/-- Alternative reading of 16 n.º 4: the threshold is on the project's total approved investment. -/
def segundoPedidoLeituraTotal (b : Beneficiario) (investimentoAprovado diaPrimeiro fimExecucao : Nat) : Bool :=
  beneficiarioCDE b && decide (20000000 ≤ investimentoAprovado) && decide (diaPrimeiro ≤ fimExecucao)

/-- The two readings of 16 n.º 4 differ: a € 300 000 project whose first request covers € 100 000. -/
theorem leituras_16_4_diferem :
    segundoPedidoAdmissivel .organismoPublico 10000000 5 10 = false ∧
    segundoPedidoLeituraTotal .organismoPublico 30000000 5 10 = true := by decide

/-- Source: Portaria 311/2018 [decreto] art. 16 n.ºs 1–3 (vigor 2020-12-18). At most one advance, up to 80 % of the
approved support, accompanied by a guarantee equal to it, submitted by the end of material execution and before the
first payment request, from a beneficiary meeting the applicable art. 14 obligations. -/
def adiantamentoAceite (apoioAprovado montante garantia dia fimExecucao : Nat) (primeiroPedido : Option Nat)
    (adiantamentosAnteriores : Nat) (cumpre14 : Bool) : Bool :=
  decide (adiantamentosAnteriores = 0) && cumpre14 &&
  decide (montante * 100 ≤ apoioAprovado * 80) && decide (garantia = montante) &&
  decide (dia ≤ fimExecucao) &&
  (match primeiroPedido with | some p => decide (dia ≤ p) | none => true)

/-- Means of payment of the expenses (16 n.º 6). -/
inductive MeioPagamento where
  | transferencia | debitoConta | cheque | numerario | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 311/2018 [decreto] art. 16 n.º 6 (vigor 2020-12-18). Only expenses paid by transfer, debit or
cheque, proven by bank statement, are accepted. -/
def despesaPagaAceite (m : MeioPagamento) (extratoBancario : Bool) : Bool :=
  extratoBancario && (m == .transferencia || m == .debitoConta || m == .cheque)

/-- Source: Portaria 311/2018 [decreto] art. 16 n.ºs 1, 5, 7 (vigor 2020-12-18). A payment request is accepted if it
is within the allowed number, the last one is submitted within 90 continuous days of the end of material execution,
the applicable art. 14 obligations are met, and any complementary elements requested were provided. -/
def pedidoPagamentoAceite (ordem maxPedidos dia fimExecucao : Nat) (ultimo cumpre14 elementosEntregues : Bool) :
    Bool :=
  decide (1 ≤ ordem ∧ ordem ≤ maxPedidos) && (!ultimo || decide (dia ≤ fimExecucao + 90)) &&
  cumpre14 && elementosEntregues

/-! ## Art. 17 — payments -/

/-- Last day `≤ d` (searching back at most `fuel` days) on which `biz` holds. -/
def ultimoUtilAte (biz : Nat → Bool) : Nat → Nat → Nat
  | d, 0 => d
  | d, k + 1 => if biz d then d else ultimoUtilAte biz (d - 1) k

/-- Last calendar day of the month containing day number `n`. -/
def fimDoMes (n : Nat) : Nat :=
  let t := Date.ofDays n
  Date.toDays ⟨t.y, t.m, Date.daysInMonth t.y t.m⟩

/-- Source: Portaria 311/2018 [decreto] art. 17 n.º 2 (vigor 1900-01-01). The OP pays by the last working day of the
month in which 120 continuous days from the payment request (30 from the advance request) are completed. -/
def prazoPagamento (biz : Nat → Bool) (pedido : Nat) (adiantamento : Bool) : Nat :=
  ultimoUtilAte biz (fimDoMes (pedido + if adiantamento then 30 else 120)) 31

/-- Source: Portaria 311/2018 [decreto] art. 17 n.º 3 (vigor 1900-01-01). The advance already paid is deducted from
the payment request. -/
def valorAPagar (pedido adiantamentoPago : Nat) : Nat := pedido - adiantamentoPago

/-- Source: Portaria 311/2018 [decreto] art. 17 n.º 4 (vigor 1900-01-01). The advance guarantee is released within 60
continuous days of the determination of the support. -/
def prazoLiberacaoGarantia (apuramento : Nat) : Nat := apuramento + 60

/-- 17 n.º 2: a request on 2026-07-03 completes 120 days on 2026-10-31 (a Saturday); with weekdays as working days the
deadline is Friday 2026-10-30, the day before the 120 days are complete. -/
theorem prazo_pagamento_pode_anteceder :
    prazoPagamento Law.Prazos.bizW (Date.toDays ⟨2026, 7, 3⟩) false = Date.toDays ⟨2026, 10, 30⟩ ∧
    Date.toDays ⟨2026, 10, 30⟩ < Date.toDays ⟨2026, 7, 3⟩ + 120 := by decide

/-! ## Art. 18 — denúncia and refund -/

/-- Source: Portaria 311/2018 [decreto] art. 18 n.º 3 (vigor 2026-08-26). The beneficiary may terminate the termo
only by the end of material execution and before submitting the first payment request. -/
def denunciaValida (dia fimExecucao : Nat) (primeiroPedido : Option Nat) : Bool :=
  decide (dia ≤ fimExecucao) && (match primeiroPedido with | some p => decide (dia ≤ p) | none => true)

/-- Source: Portaria 311/2018 [decreto] art. 18 n.º 4 (vigor 2026-08-26). Resolution or denúncia entails refunding
the amounts received, save força maior. -/
def devolucaoDevida (forcaMaior : Bool) (recebido : Nat) : Nat := if forcaMaior then 0 else recebido

/-- Source: Portaria 311/2018 [decreto] art. 18 n.º 4 (vigor 2026-08-26). Default interest is due if the refund is
made after the 30 continuous days following notification of the decision. -/
def jurosMoraDevidos (forcaMaior : Bool) (notificacao diaDevolucao : Nat) : Bool :=
  !forcaMaior && decide (notificacao + 30 < diaDevolucao)

/-! ## Arts. 20–21 — execution degree and penalties -/

/-- Source: Portaria 311/2018 [decreto] art. 20 n.º 1 (vigor 2020-12-18). Degree of financial execution in
milli-percent (floored): support paid over support approved (in application or modification), before penalties. -/
def grauExecucao (pago aprovado : Nat) : Nat := pago * 100000 / aprovado

/-- Source: Portaria 311/2018 [decreto] art. 20 n.º 2 (vigor 2020-12-18). The 50 % minimum (exact comparison). -/
def abaixoMinimo (pago aprovado : Nat) : Bool := decide (pago * 2 < aprovado)

/-- Source: Portaria 311/2018 [decreto] art. 21 n.º 3 (vigor 2020-12-18). Below 50 % execution the total support is
reduced by 20 % (floored to the cent), save força maior. -/
def apoioFinal (forcaMaior : Bool) (pago aprovado apoioApurado : Nat) : Nat :=
  if !forcaMaior && abaixoMinimo pago aprovado then apoioApurado * 80 / 100 else apoioApurado

/-- Source: Portaria 311/2018 [decreto] art. 21 n.º 4 (vigor 2020-12-18). Missing the deadline for the final report
or the payment request entails resolution of the termo (with the art. 18 n.º 4 refund), save força maior and
denúncia under art. 18 n.º 3. -/
def resolucao (forcaMaior denunciado relatorioTempestivo pedidoTempestivo : Bool) : Bool :=
  !forcaMaior && !denunciado && (!relatorioTempestivo || !pedidoTempestivo)

/-- `abaixoMinimo` agrees with the milli-percent grade of art. 20 being under 50 000 (50 %). -/
theorem abaixoMinimo_iff (pago aprovado : Nat) (h : 0 < aprovado) :
    abaixoMinimo pago aprovado = true ↔ grauExecucao pago aprovado < 50000 := by
  unfold abaixoMinimo grauExecucao
  simp only [decide_eq_true_eq]
  rw [Nat.div_lt_iff_lt_mul h]
  omega

/-- 21 n.º 3 cliff: on € 10 000 approved, paying one cent more (exactly 50 %) raises the final support by € 1 000. -/
theorem penalizacao_degrau :
    apoioFinal false 499999 1000000 499999 = 399999 ∧ apoioFinal false 500000 1000000 500000 = 500000 := by
  decide

/-- The penalty never increases the support. -/
theorem apoioFinal_le (fm : Bool) (p a s : Nat) : apoioFinal fm p a s ≤ s := by
  unfold apoioFinal; split <;> omega

end Law.Acts.Portaria_311_2018.P007
