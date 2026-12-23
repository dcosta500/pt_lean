import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 267/2025 (apoios ao regadio coletivo, PEPAC Eixo D), part 7

## Articles formalized
[decreto] 3 (only al. n), the 50 % execution threshold, carries a computable rule; the other definitions are
labels), 9 and 16 (temporal eligibility from 1 Jan 2023, not-yet-executed test, 60-day window for pre-application
expenses), 10 and 17 (non-repayable grant, rate up to 100 %, aviso ceiling), 14 (eligibility of operations: the
n.º 1 checklist, 7,5 % potential saving, 5 % effective reduction, n.º 5 exemptions, reservoirs, timing of n.ºs 7-8,
n.ºs 9-11), 20 (20 / 45 / 5 working-day periods, non-delivery as ground for refusal), 21 (30 working days for the
termo de aceitação, caducidade), 22 (3-year retention, 5-year no lease/sale, 90-day interruption, revocation
grounds of n.ºs 5-7, obligations l)-n) of n.º 2), 23 (6 / 36 months, extension up to 12 months), 25 (50 % advance
with 100 % guarantee, 2,5 % last instalment, 90-day intercalary and final requests, contra-fatura advances, closure
year), 26 (45 working days, conditional validation of the last request), 29 (10 % declared/validated gap, cap of
n.º 4). Triaged: none.

## Modelling choices and readings
* Money in integer cents (`Nat` here, since every amount is non-negative), rates in milli-percent (1 % = 1000).
* Working-day periods (20, 21, 25 n.ºs 11-12, 26) use `Law.Prazos.addC` over day numbers (`Date.toDays`) with an
  input calendar `biz`; the start day is excluded. Calendar-day periods (9 n.º 3, 22 n.º 1 f) / n.º 2 f), 25 n.ºs 7-8)
  are plain day arithmetic; month/year periods use `Law.Prazos.addMonths` (CC 279 c)).
* 3 n): an operation is "not concluded" when physical **or** financial execution is ≤ 50 %. 14 n.º 11 (and the
  identical 7 n.º 8, read from the DB) let the aviso set a *higher* percentage: a lower aviso value is ignored.
* 14: every field of `Op14` is the state at its assessment moment: n.º 7 conditions at submission
  (`cumpreNaSubmissao`), n.º 8 conditions by the last payment request (`cumpreAteUltimoPedido`). "Quando aplicável"
  in n.º 1 f) is an input. n.º 10 operations (studies/projects, flood defence, soil conservation) are tested on n.º 1
  only, so n.ºs 3, 4, 6 are switched off for them.
* 9 n.º 3 / 16 n.º 3: "primeiro pedido de pagamento" means the first non-advance request (the text says a prior
  advance request does not matter).
* 23 n.º 3: the 12-month cap is lifted by «salvo por motivo não imputável ao beneficiário»; such an extension still
  needs authorisation but has no ceiling.
* 25 n.º 12: the 30 working days for the refund are counted from the end of the n.º 11 period (the text gives no
  start). 25 n.º 13: "seis meses antes" is counted back from the closure (`mesesAntes`): the last
  day is the corresponding one, or the end of that month.
* 29 n.º 3 does not say of what the 10 % is a percentage; the validated amount is taken as base (`excedeLimiar`),
  the other reading is `excedeLimiarDeclarado`. The support is computed on the validated amount ("reduzido na mesma
  proporção") and the gap is deducted again; n.º 4 floors the result at zero.
* Judgement calls (licensing, maturity, "motivo justificado", "casos excecionais") are `Bool` inputs.

## Notes (not findings)
* 14 n.º 5 d) (studies, flood defence, soil conservation exempt from n.ºs 3-4) overlaps n.º 10, which already removes
  n.ºs 3-4 for exclusively such operations; harmless redundancy.
* 22 n.º 2 j) («diretamente») and k) («através de uma pessoa coletiva») read as alternatives by beneficiary type;
  a beneficiary that is itself an adequate legal person meets both.
* 20 n.º 3 opinions (20 working days) do not suspend the n.º 4 period (45 working days): one requested on or after
  the 25th working day cannot arrive within it (`parecer_especializado_tardio`).
* 25 n.º 13 read literally («No ano do encerramento») bites only on requests filed in the closure year: with a
  closure before July the 6-month limit falls in the previous year, and a request filed late in that year escapes it
  (`n13_literal_lacuna`). The purpose (a 6-month cut-off) is clear, so this is a note.
* 29 n.º 3: the choice of base matters: 111 declared vs 100 validated is penalised on the validated base but not on
  the declared base (`limiar_leituras_diferem`); one cent over the threshold costs the whole gap again
  (`reducao_cliff`).

## Findings
* 22 n.º 2 m) and n) (depends on the reading) restate the 14 n.º 4 / n.º 1 f) conditions as
  obligations, without the exemptions of 14 n.º 5 (e.g. reservoir creation), n.º 9 (regadios
  coletivos tradicionais need no drought plan) and n.º 1 f) «quando aplicável».
  - If they bind every beneficiary («os beneficiários dos apoios constantes na presente portaria»),
    an operation eligible under art. 14 thanks to an exemption is in breach of 22 n.º 2 if it stays
    as it was approved (`cumpre22_2lmnOp`, `tradicional_elegivel_mas_viola_22n`,
    `reservatorio_elegivel_mas_viola_22m`).
  - If they only keep up the conditions of art. 14 as they applied to the operation, the exemptions
    still hold and the defect disappears. No definition encodes that second reading.

## Left out
Anexo I (eligible expenses list) and anexo II (reduction grid), cited by 9/16 n.º 1 and 29 n.º 2; the purely
descriptive obligations of 22 n.º 1 (publicity, access, accounting); EU and DL 12/2023 rules cited by 20-22, 26, 29;
interest computation of 25 n.º 12 (rate is outside the text).
-/

namespace Law.Acts.Portaria_267_2025.P007

open Law Law.Prazos

/-! ## Art. 3 n), 14 n.º 11: the "not concluded" test -/

/-- Source: Portaria 267/2025 [decreto] art. 3 n) (vigor 1900-01-01). Operations "não concluídas materialmente nem
totalmente executadas": physical or financial execution ≤ 50 % (milli-percent). -/
def limiteExecucao : Nat := 50000

/-- Source: Portaria 267/2025 [decreto] art. 14 n.º 11 (vigor 2025-10-11); Portaria 267/2025 [decreto] art. 7 n.º 8
(vigor 1900-01-01). The aviso may set a percentage higher than the 50 % of al. n); a lower one has no effect. -/
def limiteAplicavel (aviso : Option Nat) : Nat :=
  match aviso with
  | some a => max a limiteExecucao
  | none => limiteExecucao

/-- Source: Portaria 267/2025 [decreto] art. 3 n) (vigor 1900-01-01). The operation still counts as not concluded
under threshold `lim` when its physical or its financial execution is at most `lim`. -/
def naoConcluida (lim fisica financeira : Nat) : Bool :=
  decide (fisica ≤ lim) || decide (financeira ≤ lim)

theorem naoConcluida_mono {l l' f g : Nat} (h : l ≤ l') (hn : naoConcluida l f g = true) :
    naoConcluida l' f g = true := by
  unfold naoConcluida at *
  simp only [Bool.or_eq_true, decide_eq_true_eq] at *
  omega

/-! ## Art. 9 and 16: temporal eligibility -/

/-- Source: Portaria 267/2025 [decreto] art. 9 n.º 2 (vigor 2026-02-04); Portaria 267/2025 [decreto] art. 16 n.º 2
(vigor 2025-10-11). The aviso fixes the start of temporal eligibility, never before 1 January 2023. -/
def inicioElegibilidade (avisoInicio : Date) : Date :=
  if avisoInicio < ⟨2023, 1, 1⟩ then ⟨2023, 1, 1⟩ else avisoInicio

/-- Source: Portaria 267/2025 [decreto] art. 9 n.º 2 (vigor 2026-02-04); Portaria 267/2025 [decreto] art. 16 n.º 2
(vigor 2025-10-11). An expense is temporally eligible if dated from the eligibility start and the operation is not
concluded under the applicable threshold. -/
def despesaTemporalElegivel (avisoInicio : Date) (limAviso : Option Nat) (despesa : Date)
    (fisica financeira : Nat) : Bool :=
  decide (inicioElegibilidade avisoInicio ≤ despesa) &&
    naoConcluida (limiteAplicavel limAviso) fisica financeira

/-- Source: Portaria 267/2025 [decreto] art. 9 n.º 3 (vigor 2026-02-04); Portaria 267/2025 [decreto] art. 16 n.º 3
(vigor 2025-10-11). Expenses before submission count only if presented in the first (non-advance) payment request,
filed within 60 days of signing the termo de aceitação. Dates are day numbers. -/
def despesaAnteriorAceite (despesa submissao assinatura pedido : Nat) (primeiroPedido : Bool) : Bool :=
  !(decide (despesa < submissao)) || (primeiroPedido && decide (pedido ≤ assinatura + 60))

theorem inicio_nunca_antes_2023 (a : Date) : (⟨2023, 1, 1⟩ : Date) ≤ inicioElegibilidade a := by
  unfold inicioElegibilidade
  split
  · exact Nat.le_refl _
  · rename_i h
    show (⟨2023, 1, 1⟩ : Date).key ≤ a.key
    exact Nat.le_of_not_lt h

/-! ## Art. 10 and 17: level of support -/

/-- Source: Portaria 267/2025 [decreto] art. 10 n.º 1–2 (vigor 1900-01-01); Portaria 267/2025 [decreto] art. 17
n.º 1–3 (vigor 1900-01-01). Non-repayable grant reimbursing eligible costs incurred, at the aviso rate capped at
100 %, and (art. 17 n.º 3) at the aviso ceiling if any. Floored to the cent. -/
def apoio (investimentoElegivel taxaAviso : Nat) (limiteAviso : Option Nat) : Nat :=
  let base := investimentoElegivel * min taxaAviso 100000 / 100000
  match limiteAviso with
  | some l => min base l
  | none => base

theorem apoio_le_investimento (i t : Nat) (l : Option Nat) : apoio i t l ≤ i := by
  have h1 : i * min t 100000 / 100000 ≤ i := by
    have : i * min t 100000 ≤ i * 100000 := Nat.mul_le_mul_left _ (Nat.min_le_right _ _)
    exact Nat.div_le_of_le_mul (by rw [Nat.mul_comm 100000 i]; exact this)
  unfold apoio
  cases l with
  | none => exact h1
  | some l => exact Nat.le_trans (Nat.min_le_left _ _) h1

/-! ## Art. 14: eligibility of operations -/

/-- Inputs of art. 14; each field is the state at the moment the article assesses it. Rates in milli-percent. -/
structure Op14 where
  licenciamento : Bool            -- n.º 1 a)
  execFisica : Nat                -- n.º 1 b)
  execFinanceira : Nat
  semDuploFinanciamento : Bool    -- n.º 1 c) (a desistência counts as satisfying it)
  pgrhNotificado : Bool           -- n.º 1 d)
  medicaoConsumo : Bool           -- n.º 1 e)
  planoSecaAplicavel : Bool       -- n.º 1 f) "quando aplicável"
  planoSecaValidado : Bool        -- n.º 1 f)
  fichaPNROuPlanoAcao : Bool      -- n.º 1 g), n.º 2
  maturidade : Bool               -- n.º 1 h)
  regadioTradicional : Bool       -- n.º 9
  soEstudosCheiasSolo : Bool      -- n.º 10
  melhoriaRegaExistente : Bool    -- n.º 3 trigger
  poupancaPotencial : Nat         -- n.º 3
  massaAguaInferiorBom : Bool     -- n.º 4 trigger
  reducaoEfetiva : Nat            -- n.º 4
  soEficienciaEnergetica : Bool   -- n.º 5 a)
  criaReservatorio : Bool         -- n.º 5 b)
  reutilizacaoARTratadas : Bool   -- n.º 5 c)
  semRelacaoConsumo : Bool        -- n.º 5 d)
  criaOuExpandeReservatorio : Bool -- n.º 6
  impactoSignificativo : Bool     -- n.º 6
  deriving Repr

/-- Source: Portaria 267/2025 [decreto] art. 14 n.º 5 (vigor 2025-10-11). Investments to which n.ºs 3 and 4 do not
apply. -/
def isento14_5 (o : Op14) : Bool :=
  o.soEficienciaEnergetica || o.criaReservatorio || o.reutilizacaoARTratadas || o.semRelacaoConsumo

/-- Source: Portaria 267/2025 [decreto] art. 14 n.º 3 (vigor 2025-10-11). Improvements of existing irrigation need a
potential saving of at least 7,5 % (ex ante). -/
def cumpre14_3 (o : Op14) : Bool :=
  !o.melhoriaRegaExistente || isento14_5 o || decide (7500 ≤ o.poupancaPotencial)

/-- Source: Portaria 267/2025 [decreto] art. 14 n.º 4 (vigor 2025-10-11). Water bodies below good status for
quantity reasons require an effective 5 % reduction by the end of the operation. -/
def cumpre14_4 (o : Op14) : Bool :=
  !o.massaAguaInferiorBom || isento14_5 o || decide (5000 ≤ o.reducaoEfetiva)

/-- Source: Portaria 267/2025 [decreto] art. 14 n.º 6 (vigor 2025-10-11). New or expanded reservoirs only without
significant environmental impact. -/
def cumpre14_6 (o : Op14) : Bool := !o.criaOuExpandeReservatorio || !o.impactoSignificativo

/-- Source: Portaria 267/2025 [decreto] art. 14 n.º 1 f) e n.º 9 (vigor 2025-10-11). Drought plan, when applicable,
except for regadios coletivos tradicionais. -/
def cumpre14_1f (o : Op14) : Bool := o.regadioTradicional || !o.planoSecaAplicavel || o.planoSecaValidado

/-- Source: Portaria 267/2025 [decreto] art. 14 n.º 1, n.º 7 e n.º 10 (vigor 2025-10-11). Conditions due at
submission: n.º 1 a)-d), g), h), n.º 3 and n.º 6 (the latter two not for n.º 10 operations). -/
def cumpreNaSubmissao (limAviso : Option Nat) (o : Op14) : Bool :=
  o.licenciamento && naoConcluida (limiteAplicavel limAviso) o.execFisica o.execFinanceira &&
  o.semDuploFinanciamento && o.pgrhNotificado && o.fichaPNROuPlanoAcao && o.maturidade &&
  (o.soEstudosCheiasSolo || (cumpre14_3 o && cumpre14_6 o))

/-- Source: Portaria 267/2025 [decreto] art. 14 n.º 8 e n.º 10 (vigor 2025-10-11). Conditions that may be checked
up to the last payment request: n.º 1 e), f) and n.º 4 (the latter not for n.º 10 operations). -/
def cumpreAteUltimoPedido (o : Op14) : Bool :=
  o.medicaoConsumo && cumpre14_1f o && (o.soEstudosCheiasSolo || cumpre14_4 o)

/-- Source: Portaria 267/2025 [decreto] art. 14 n.º 1 (vigor 2025-10-11). Eligibility of the operation. -/
def elegivel14 (limAviso : Option Nat) (o : Op14) : Bool :=
  cumpreNaSubmissao limAviso o && cumpreAteUltimoPedido o

/-- A higher aviso percentage (14 n.º 11) never makes an eligible operation ineligible. -/
theorem elegivel14_mono_aviso (a a' : Nat) (h : a ≤ a') (o : Op14)
    (he : elegivel14 (some a) o = true) : elegivel14 (some a') o = true := by
  unfold elegivel14 cumpreNaSubmissao at *
  simp only [Bool.and_eq_true] at *
  obtain ⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩, h8⟩ := he
  refine ⟨⟨⟨⟨⟨⟨⟨h1, ?_⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩, h8⟩
  exact naoConcluida_mono (by simp only [limiteAplicavel]; omega) h2

/-! ## Art. 20, 21, 26: decision periods -/

/-- Source: Portaria 267/2025 [decreto] art. 20 n.º 3 (vigor 2025-10-11). Specialised opinions within 20 working
days of the request. -/
def prazoParecerEspecializado (biz : Nat → Bool) (pedido : Nat) : Nat := addC biz pedido 20

/-- Source: Portaria 267/2025 [decreto] art. 20 n.º 4 (vigor 2025-10-11). The parecer on applications within 45
working days of the application deadline. -/
def prazoParecerCandidaturas (biz : Nat → Bool) (dataLimite : Nat) : Nat := addC biz dataLimite 45

/-- Source: Portaria 267/2025 [decreto] art. 20 n.º 8 (vigor 2025-10-11). Notification within 5 working days of
homologation. -/
def prazoNotificacaoDecisao (biz : Nat → Bool) (homologacao : Nat) : Nat := addC biz homologacao 5

/-- Source: Portaria 267/2025 [decreto] art. 20 n.º 2 (vigor 2025-10-11); Portaria 267/2025 [decreto] art. 26 n.º 2
(vigor 1900-01-01). Requested elements not delivered (or no answer) are a ground for not approving the application
or payment request. -/
def fundamentoNaoAprovacao (solicitado entregue : Bool) : Bool := solicitado && !entregue

/-- A specialised opinion requested on or after the 25th working day of the 20 n.º 4 period is due no earlier than
the end of that period. -/
theorem parecer_especializado_tardio (biz : Nat → Bool) (d r : Nat) (h : addC biz d 25 ≤ r) :
    prazoParecerCandidaturas biz d ≤ prazoParecerEspecializado biz r := by
  unfold prazoParecerCandidaturas prazoParecerEspecializado
  rw [show (45 : Nat) = 25 + 20 from rfl, addC_add]
  exact addC_mono_s biz h 20

/-- Source: Portaria 267/2025 [decreto] art. 21 n.º 2 (vigor 1900-01-01). The approval lapses if the termo de
aceitação is not submitted within 30 working days of the notification of its availability, unless a justified
reason not attributable to the beneficiary is accepted. `submissao = none`: never submitted. -/
def caducaAprovacao (biz : Nat → Bool) (notificacao : Nat) (submissao : Option Nat)
    (motivoJustificadoAceite : Bool) : Bool :=
  !motivoJustificadoAceite &&
    match submissao with
    | none => true
    | some s => decide (addC biz notificacao 30 < s)

/-- Source: Portaria 267/2025 [decreto] art. 26 n.º 1 (vigor 1900-01-01). IFAP's parecer on a payment request
within 45 working days of submission. -/
def prazoParecerPagamento (biz : Nat → Bool) (submissao : Nat) : Nat := addC biz submissao 45

/-- Source: Portaria 267/2025 [decreto] art. 26 n.º 5 (vigor 1900-01-01). The last payment request can only be
validated once the final report (22 n.º 2 i)) is approved. -/
def ultimoPedidoValidavel (relatorioFinalAprovado : Bool) : Bool := relatorioFinalAprovado

/-! ## Art. 23: execution periods -/

/-- Source: Portaria 267/2025 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Extension of the n.º 1 periods: up to 12
months in exceptional justified cases, without ceiling for a duly justified reason not attributable to the
beneficiary; authorisation needed in both cases. -/
def prorrogacaoAdmissivel (autorizada excecional naoImputavel : Bool) (meses : Nat) : Bool :=
  autorizada && (naoImputavel || (excecional && decide (meses ≤ 12)))

/-- Source: Portaria 267/2025 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Deadline to start: 6 months (plus any
extension) from the authenticated submission of the termo de aceitação. -/
def prazoInicio (aceitacao : Date) (prorrogacao : Nat) : Date := addMonths aceitacao (6 + prorrogacao)

/-- Source: Portaria 267/2025 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Deadline to conclude physical and
financial execution: 36 months (plus any extension). -/
def prazoConclusao (aceitacao : Date) (prorrogacao : Nat) : Date := addMonths aceitacao (36 + prorrogacao)

/-- Source: Portaria 267/2025 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Start date relevant for the deadline:
immaterial study/project expenses incurred before physical start count as start. -/
def inicioRelevante (inicioFisico : Date) (despesaEstudos : Option Date) : Date :=
  match despesaEstudos with
  | some e => if e < inicioFisico then e else inicioFisico
  | none => inicioFisico

/-- Source: Portaria 267/2025 [decreto] art. 23 n.º 1–2 (vigor 1900-01-01). Start and conclusion within the
(extended) periods. -/
def cumprePrazos23 (aceitacao inicioFisico conclusao : Date) (despesaEstudos : Option Date)
    (prorrogInicio prorrogConclusao : Nat) : Bool :=
  decide (inicioRelevante inicioFisico despesaEstudos ≤ prazoInicio aceitacao prorrogInicio) &&
    decide (conclusao ≤ prazoConclusao aceitacao prorrogConclusao)

example : prazoConclusao ⟨2025, 11, 30⟩ 0 = ⟨2028, 11, 30⟩ := by decide
example : prazoInicio ⟨2025, 8, 31⟩ 0 = ⟨2026, 2, 28⟩ := by decide

/-! ## Art. 22: obligations -/

/-- Source: Portaria 267/2025 [decreto] art. 22 n.º 1 d) (vigor 2026-09-09). Documents kept 3 years from closure
(of the operation or of PEPAC), or longer if national law so provides. -/
def fimConservacao (encerramento : Date) (prazoNacional : Option Date) : Date :=
  let tres := addMonths encerramento 36
  match prazoNacional with
  | some n => if tres < n then n else tres
  | none => tres

/-- Source: Portaria 267/2025 [decreto] art. 22 n.º 2 e) (vigor 2026-09-09). Leasing or selling co-financed
equipment or facilities within 5 years of the last payment, without prior authorisation, is a breach. -/
def violaInalienabilidade (ultimoPagamento ato : Date) (autorizacaoPrevia : Bool) : Bool :=
  decide (ato < addMonths ultimoPagamento 60) && !autorizacaoPrevia

/-- Every gap between consecutive day numbers is at most `lim`. -/
def gapsOk (lim : Nat) : List Nat → Bool
  | a :: b :: t => decide (b ≤ a + lim) && gapsOk lim (b :: t)
  | _ => true

/-- Source: Portaria 267/2025 [decreto] art. 22 n.º 1 f), n.º 2 f) e n.º 4 (vigor 2026-09-09). No interruption of
more than 90 consecutive days (plus any authorised extension), shown by non-advance payment requests: `marcos` is the
start followed by the submission days of those requests. -/
def semInterrupcao (prorrogacao : Nat) (marcos : List Nat) : Bool := gapsOk (90 + prorrogacao) marcos

/-- Source: Portaria 267/2025 [decreto] art. 22 n.º 2 a) e n.º 4 (vigor 2026-09-09). Start proven by a non-advance
payment request within the (possibly extended) start deadline. -/
def inicioComprovado (prazo : Date) (primeiroPedido : Option Date) : Bool :=
  match primeiroPedido with
  | some p => decide (p ≤ prazo)
  | none => false

/-- Source: Portaria 267/2025 [decreto] art. 22 n.º 5–7 (vigor 2026-09-09). Grounds that may lead to revocation:
breach of n.º 2 a) or f) (after any n.º 4 extension), of the 25 n.º 8 deadline (after any 25 n.º 9 extension), or of
the art. 23 periods. Revocation itself is discretionary («suscetível de determinar»). -/
def fundamentoRevogacao (incumpre2a incumpre2f incumpre25_8 incumpre23 : Bool) : Bool :=
  incumpre2a || incumpre2f || incumpre25_8 || incumpre23

/-- Source: Portaria 267/2025 [decreto] art. 22 n.º 2 l), m) e n) (vigor 2026-09-09). Water meter installed, 5 %
effective reduction where the water body is below good for quantity reasons, and a validated drought plan, all by
conclusion. No exemption is stated. -/
def cumpre22_2lmn (medicao massaInferiorBom : Bool) (reducao : Nat) (planoSeca : Bool) : Bool :=
  medicao && (!massaInferiorBom || decide (5000 ≤ reducao)) && planoSeca

/-- 22 n.º 2 applied to the state of an art. 14 operation at conclusion. -/
def cumpre22_2lmnOp (o : Op14) : Bool :=
  cumpre22_2lmn o.medicaoConsumo o.massaAguaInferiorBom o.reducaoEfetiva o.planoSecaValidado

/-- A rehabilitation of a traditional collective irrigation system with no drought plan. -/
def opTradicional : Op14 :=
  { licenciamento := true, execFisica := 0, execFinanceira := 0, semDuploFinanciamento := true,
    pgrhNotificado := true, medicaoConsumo := true, planoSecaAplicavel := true, planoSecaValidado := false,
    fichaPNROuPlanoAcao := true, maturidade := true, regadioTradicional := true, soEstudosCheiasSolo := false,
    melhoriaRegaExistente := true, poupancaPotencial := 10000, massaAguaInferiorBom := false,
    reducaoEfetiva := 0, soEficienciaEnergetica := false, criaReservatorio := false,
    reutilizacaoARTratadas := false, semRelacaoConsumo := false, criaOuExpandeReservatorio := false,
    impactoSignificativo := false }

/-- Finding (depends on the reading): eligible under 14 n.º 9, yet in breach of 22 n.º 2 n) if that
obligation binds every beneficiary. If it only keeps up the conditions that art. 14 applied, the
defect disappears. -/
theorem tradicional_elegivel_mas_viola_22n :
    elegivel14 none opTradicional = true ∧ cumpre22_2lmnOp opTradicional = false := by decide

/-- A reservoir creation on a water body below good status, with no consumption reduction. -/
def opReservatorio : Op14 :=
  { opTradicional with
    regadioTradicional := false, planoSecaAplicavel := false, planoSecaValidado := true,
    melhoriaRegaExistente := false, massaAguaInferiorBom := true, reducaoEfetiva := 0,
    criaReservatorio := true, criaOuExpandeReservatorio := true }

/-- Finding (depends on the reading): exempt from 14 n.º 4 by n.º 5 b), yet in breach of 22 n.º 2 m)
if that obligation binds every beneficiary. If it only keeps up the conditions that art. 14 applied,
the defect disappears. -/
theorem reservatorio_elegivel_mas_viola_22m :
    elegivel14 none opReservatorio = true ∧ cumpre22_2lmnOp opReservatorio = false := by decide

/-! ## Art. 25: payment requests -/

/-- Source: Portaria 267/2025 [decreto] art. 25 n.º 4 (vigor 1900-01-01). Advance up to 50 % of approved public
expenditure, against a guarantee of 100 % of the advance. -/
def adiantamentoAdmissivel (despesaPublicaAprovada adiantamento garantia : Nat) : Bool :=
  decide (adiantamento * 2 ≤ despesaPublicaAprovada) && decide (adiantamento ≤ garantia)

/-- Source: Portaria 267/2025 [decreto] art. 25 n.º 4 e n.º 10 (vigor 1900-01-01). Advance regimes: the
investment advance and contra-fatura advances are alternatives. -/
inductive RegimeAdiantamento where
  | nenhum | sobreInvestimento | contraFatura
  deriving DecidableEq, Repr

/-- Source: Portaria 267/2025 [decreto] art. 25 n.º 6 (vigor 1900-01-01). The last instalment is at least 2,5 % of
total eligible expenditure. -/
def ultimaPrestacaoAdmissivel (despesaTotalElegivel ultima : Nat) : Bool :=
  decide (despesaTotalElegivel * 25 ≤ ultima * 1000)

/-- Source: Portaria 267/2025 [decreto] art. 25 n.º 7 (vigor 1900-01-01). Intercalary requests within 90
consecutive days of the liquidation of the previous one. -/
def intercalarNoPrazo (liquidacaoAnterior pedido : Nat) : Bool := decide (pedido ≤ liquidacaoAnterior + 90)

/-- Source: Portaria 267/2025 [decreto] art. 25 n.º 8, n.º 9 e n.º 13 (vigor 1900-01-01); DL
47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. The last request within 90 days of
conclusion (plus any IFAP extension), on pain of refusal; if filed in the PEPAC closure year, also
at least six months before closure (literal reading). Day numbers for the 90 days. -/
def ultimoPedidoNoPrazo (conclusao pedido : Date) (prorrogacaoIFAP : Nat) (encerramento : Date) : Bool :=
  decide (pedido.toDays ≤ conclusao.toDays + 90 + prorrogacaoIFAP) &&
    (pedido.y != encerramento.y || decide (pedido ≤ mesesAntes encerramento 6))

/-- Last request on 31 March for a closure on 30 September: the last day was 30 March. -/
example : ultimoPedidoNoPrazo ⟨2030, 1, 15⟩ ⟨2030, 3, 31⟩ 0 ⟨2030, 9, 30⟩ = false := by decide

/-- 25 n.º 13 read purposively: a six-month cut-off before closure whatever the year of filing. -/
def ultimoPedidoNoPrazoProposito (conclusao pedido : Date) (prorrogacaoIFAP : Nat) (encerramento : Date) : Bool :=
  decide (pedido.toDays ≤ conclusao.toDays + 90 + prorrogacaoIFAP) &&
  decide (pedido ≤ mesesAntes encerramento 6)

/-- With closure on 31 March 2030, a final request on 20 December 2029 is in time literally but not purposively. -/
theorem n13_literal_lacuna :
    ultimoPedidoNoPrazo ⟨2029, 11, 30⟩ ⟨2029, 12, 20⟩ 0 ⟨2030, 3, 31⟩ = true ∧
    ultimoPedidoNoPrazoProposito ⟨2029, 11, 30⟩ ⟨2029, 12, 20⟩ 0 ⟨2030, 3, 31⟩ = false := by decide

/-- Source: Portaria 267/2025 [decreto] art. 25 n.º 11 (vigor 1900-01-01). A contra-fatura advance is regularised
by proof of full payment within 30 working days of its receipt. -/
def contraFaturaRegularizada (biz : Nat → Bool) (recebimento comprovativo : Nat) : Bool :=
  decide (comprovativo ≤ addC biz recebimento 30)

/-- Source: Portaria 267/2025 [decreto] art. 25 n.º 12 (vigor 1900-01-01). Otherwise the advance is repaid within
30 working days (counted from the end of the n.º 11 period), with default interest from the payment date. -/
def prazoReposicaoContraFatura (biz : Nat → Bool) (recebimento : Nat) : Nat :=
  addC biz (addC biz recebimento 30) 30

/-! ## Art. 29: reductions -/

/-- Source: Portaria 267/2025 [decreto] art. 29 n.º 3 (vigor 1900-01-01). Declared exceeds validated by more than
10 % (of the validated amount). -/
def excedeLimiar (declarado validado : Nat) : Bool := decide (validado * 110 < declarado * 100)

/-- Alternative reading: 10 % of the declared amount. -/
def excedeLimiarDeclarado (declarado validado : Nat) : Bool :=
  decide (validado < declarado) && decide (declarado * 10 < (declarado - validado) * 100)

/-- Source: Portaria 267/2025 [decreto] art. 29 n.º 3–4 (vigor 1900-01-01). Amount payable: the validated amount,
less the gap again when it exceeds 10 %; the reductions never exceed the whole support. -/
def montanteAPagar (declarado validado : Nat) : Nat :=
  if excedeLimiar declarado validado then validado - min validado (declarado - validado) else validado

theorem montanteAPagar_le (d v : Nat) : montanteAPagar d v ≤ v := by
  unfold montanteAPagar; split <;> omega

theorem reducao_cliff :
    montanteAPagar 11000 10000 = 10000 ∧ montanteAPagar 11001 10000 = 8999 := by decide

theorem limiar_leituras_diferem :
    excedeLimiar 111 100 = true ∧ excedeLimiarDeclarado 111 100 = false := by decide

/-- n.º 4 binds: a declaration more than double the validated amount wipes out the support. -/
theorem reducao_total (d v : Nat) (h : 2 * v ≤ d) (hv : 0 < v) : montanteAPagar d v = 0 := by
  unfold montanteAPagar excedeLimiar
  have : v * 110 < d * 100 := by omega
  simp only [this, decide_true, if_true]
  omega

end Law.Acts.Portaria_267_2025.P007
