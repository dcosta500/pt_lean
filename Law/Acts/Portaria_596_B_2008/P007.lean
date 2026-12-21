import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 596-B/2008 (PRODER, ITI support to local support structures, ELA): arts. 9–17 of the annex

## Articles formalized
* art. 9 — subsidy of 100 % of eligible expenditure; annual ceiling of 2,5 % of the support contracted in the
  ITI (+ unused 2008 amount in 2009), floor of 50 000 € (`tetoAnual`, `apoio`).
* art. 10 — announcement of application periods at least 10 consecutive days before they open
  (`anuncioTempestivo`); the application date is the sending date (`dataApresentacao`).
* art. 11 — opinion within 30 working days, complementary elements within 10, decision communicated within
  10 working days of the opinion (`prazoParecer`, `prazoElementos`, `prazoComunicacao`).
* art. 12 — IFAP sends the contract within 10 working days; ELA returns it within 20, else the right lapses
  (`contratoCaduca`).
* art. 13 — execution until 31 December of the year, extensible by the gestor in exceptional cases (`execucaoOk`).
* art. 14 — electronic payment requests (date = sending date), supporting documents within 5 working days,
  accepted payment means, advance ≤ 20 % with DRAP guarantee, ≤ 4 requests, last ≥ 20 % and regularising
  the advance, last request by 10 January of the following year (`meioAceite`, `adiantamentoOk`,
  `planoPedidosOk`, `ultimoPedidoTempestivo`).
* art. 15 — analysis report within 30 working days; missing elements are a ground for non-approval
  (`prazoRelatorio`, `naoAprovacaoFundada`).
* art. 16 — payment by bank transfer to the art. 8 n.º 2 c) account within 10 working days (`pagamentoOk`).
* art. 17 — control from the contract date, possibly unannounced; ELA has 10 working days to reply
  (`controloPermitido`, `prazoPronuncia`).
Art. 4 (definitions) is triaged.

## Modelling choices and readings
* Days are `Date.toDays` numbers. "Dias úteis" are counted with `Law.Prazos.addC C.biz` for a calendar
  `C : Law.Prazos.Cal` (start day excluded); "dias seguidos" (art. 10) are plain day differences.
* Money in cents; rates in milli-percent; ceilings compared exactly in units of 10⁻⁵ cent (no rounding).
* Art. 9 n.º 2 "pode acrescer" is a `Bool` input. n.º 3 refers to "o montante calculado no número anterior",
  read as including the 2009 carry-over (reading A, `tetoAnual`); the alternative (floor applied to the base,
  carry-over added on top, `tetoAnualB`) differs: `teto_leituras_diferem`.
* Art. 12 n.º 2: the 20 working days are read as counted from the ELA's receipt of the contract.
* Art. 14 n.º 5: whether the advance request (n.º 4) counts among the "quatro pedidos" is a reading flag
  (`adiantamentoConta`); `leituras_contagem_diferem`.
* Judgment inputs (`excepcional`, `cumpre8_2a`, `contaArt8`, ...) are `Bool`s.

## Notes (not findings)
* Art. 10 n.º 3 says "Os pedidos de apoio referidos no número anterior", but n.º 2 is revoked: a dangling
  cross-reference; the rule (applications take the form of a PEA) is unaffected.
* Art. 9 n.º 3 floor binds exactly when the contracted total is at most 2 000 000 € (outside 2009) (`piso_vincula_sse`).
* Art. 11: the decision is communicated at most 40 working days after the end of the presentation if all
  deadlines are met (`decisao_em_40_uteis`); art. 12: the signed contract is back at most 30 working days
  after receipt of the decision (`contrato_em_30_uteis`).

## Findings
* `prorrogacao_inutil_apos_10_janeiro` (depends on the reading): art. 13 n.º 2 lets the gestor
  «autorizar a prorrogação dos prazos estabelecidos no número anterior» (the execution period of
  n.º 1) without limit, but art. 14 n.º 6 says «O último pedido de pagamento terá de ser apresentado
  até ao dia 10 de Janeiro do ano seguinte», with no extension, and art. 14 n.º 2 only admits
  expenses already «efectivamente realizadas e pagas».
  - If the extension moves only the period of art. 13 n.º 1, an expense made after 10 January under
    it can never be claimed.
  - If it carries the deadline of the last payment request with it, or if the gestor may only extend
    to a date when the expense can still be claimed, the defect disappears. No definition encodes
    these readings.

## Left out
Art. 15 n.ºs 4 (visits per Reg. (UE) 65/2011) and 5 (communication to IFAP); art. 17 n.º 1 content of the
controls (EU regulations); contents of the forms (anexo II); the effects of DL 37-A/2008 art. 10 n.º 6, to
which art. 12 refers (only the lapse itself is modelled).
-/

namespace Law.Acts.Portaria_596_B_2008.P007
open Law Law.Prazos

/-! ## Art. 9 — form, level and ceiling of support -/

/-- Source: Portaria 596-B/2008 [anexo] art. 9 n.º 1 (vigor 2008-11-01). Non-repayable subsidy of 100 % of the
eligible expenditure. -/
def apoio (elegivel : Cents) : Cents := elegivel

/-- 2,5 % in milli-percent. -/
def taxaTeto : Rate := 2500
/-- 50 000 € in cents. -/
def pisoTeto : Cents := 5000000

/-- Source: Portaria 596-B/2008 [anexo] art. 9 n.ºs 2–3 (vigor 2008-11-01). Annual ceiling of eligible
expenditure (units of 10⁻⁵ cent): 2,5 % of the total support contracted in the ITI, plus, in 2009 only and if
the gestor so allows, the amount contracted and unused in 2008; never below 50 000 € (reading A: the floor is
applied to the amount including the carry-over). -/
def tetoAnual (ano : Nat) (contratado naoUtilizado2008 : Cents) (acrescer : Bool) : Int :=
  let base := scaled contratado taxaTeto
  let extra := if ano = 2009 ∧ acrescer then naoUtilizado2008 * 100000 else 0
  max (base + extra) (pisoTeto * 100000)

/-- Reading B of art. 9 n.º 3: the floor applies to the 2,5 % base, the 2009 carry-over is added on top. -/
def tetoAnualB (ano : Nat) (contratado naoUtilizado2008 : Cents) (acrescer : Bool) : Int :=
  let extra := if ano = 2009 ∧ acrescer then naoUtilizado2008 * 100000 else 0
  max (scaled contratado taxaTeto) (pisoTeto * 100000) + extra

/-- Eligible expenditure accepted in a year: the submitted eligible expenditure capped at the ceiling
(units of 10⁻⁵ cent). Source: Portaria 596-B/2008 [anexo] art. 9 n.ºs 2–3 (vigor 2008-11-01). -/
def despesaAceite (ano : Nat) (contratado naoUtilizado2008 : Cents) (acrescer : Bool) (despesa : Cents) : Int :=
  min (despesa * 100000) (tetoAnual ano contratado naoUtilizado2008 acrescer)

theorem teto_ge_piso (ano : Nat) (c n : Cents) (a : Bool) :
    pisoTeto * 100000 ≤ tetoAnual ano c n a := by
  unfold tetoAnual; exact Int.le_max_right _ _

/-- Outside 2009 the floor binds exactly up to 2 000 000 € contracted. -/
theorem piso_vincula_sse (ano : Nat) (c n : Cents) (a : Bool) (h : ano ≠ 2009) :
    tetoAnual ano c n a = pisoTeto * 100000 ↔ c ≤ 200000000 := by
  simp only [tetoAnual, scaled, taxaTeto, pisoTeto]
  rw [if_neg (fun hh => h hh.1), Int.max_def]
  simp only [Cents] at *
  split <;> constructor <;> intro <;> omega

theorem teto_mono (ano : Nat) (n : Cents) (a : Bool) {c c' : Cents} (h : c ≤ c') :
    tetoAnual ano c n a ≤ tetoAnual ano c' n a := by
  simp only [tetoAnual, scaled, taxaTeto, pisoTeto]
  simp only [Cents] at *
  split <;> (rw [Int.max_def, Int.max_def]; split <;> split <;> omega)

/-- The two readings of n.º 3 differ: nothing contracted, 10 000 € unused in 2008: 50 000 € vs 60 000 €. -/
theorem teto_leituras_diferem :
    tetoAnual 2009 0 1000000 true = 5000000 * 100000 ∧
    tetoAnualB 2009 0 1000000 true = 6000000 * 100000 := by decide

theorem teto_leituras_ordem (ano : Nat) (c n : Cents) (a : Bool) (hn : 0 ≤ n) :
    tetoAnual ano c n a ≤ tetoAnualB ano c n a := by
  simp only [tetoAnual, tetoAnualB, scaled, taxaTeto, pisoTeto]
  simp only [Cents] at *
  split <;> (rw [Int.max_def, Int.max_def]; split <;> split <;> omega)

/-! ## Art. 10 — applications -/

/-- Source: Portaria 596-B/2008 [anexo] art. 10 n.º 1 (vigor 2010-12-31). The opening of an application
period must be announced by the managing authority at least 10 consecutive days before the period starts. -/
def anuncioTempestivo (anuncio inicio : Nat) : Bool := decide (anuncio + 10 ≤ inicio)

/-- Source: Portaria 596-B/2008 [anexo] art. 10 n.ºs 3–4 (vigor 2010-12-31). An application (a PEA, submitted
by electronic form and confirmed electronically) is dated by its sending date; unconfirmed, it is not
presented. -/
def dataApresentacao (envio : Nat) (confirmado : Bool) : Option Nat := if confirmado then some envio else none

/-! ## Art. 11 — analysis and decision of the PEA -/

/-- Source: Portaria 596-B/2008 [anexo] art. 11 n.º 1 (vigor 1900-01-01). The technical secretariat issues its
opinion within 30 working days from the end of the presentation of the PEA. -/
def prazoParecer (C : Cal) (fimApresentacao : Nat) : Nat := addC C.biz fimApresentacao 30

/-- Source: Portaria 596-B/2008 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Complementary elements requested from
the ELA are due within 10 working days of the request. -/
def prazoElementos (C : Cal) (pedido : Nat) : Nat := addC C.biz pedido 10

/-- Source: Portaria 596-B/2008 [anexo] art. 11 n.º 3 (vigor 1900-01-01). The gestor's decision is
communicated to the ELA within 10 working days from the issue of the opinion. -/
def prazoComunicacao (C : Cal) (parecer : Nat) : Nat := addC C.biz parecer 10

/-- If the opinion is issued within its period, the decision reaches the ELA at most 40 working days after the
end of the presentation. -/
theorem decisao_em_40_uteis (C : Cal) (s parecer comunicacao : Nat)
    (h1 : parecer ≤ prazoParecer C s) (h2 : comunicacao ≤ prazoComunicacao C parecer) :
    comunicacao ≤ addC C.biz s 40 := by
  have := addC_mono_s C.biz h1 10
  rw [show (40 : Nat) = 30 + 10 from rfl, addC_add]
  unfold prazoComunicacao at h2; unfold prazoParecer at this; omega

/-! ## Art. 12 — financing contract -/

/-- Source: Portaria 596-B/2008 [anexo] art. 12 n.º 2 (vigor 1900-01-01). IFAP sends the contract within 10
working days of receiving the gestor's decision. -/
def prazoEnvioContrato (C : Cal) (rececaoDecisao : Nat) : Nat := addC C.biz rececaoDecisao 10

/-- Source: Portaria 596-B/2008 [anexo] art. 12 n.º 2 (vigor 1900-01-01). The ELA has 20 working days to return
the signed contract (read: from its receipt), on pain of lapse of the right to sign it. `devolucao = none`:
never returned. -/
def contratoCaduca (C : Cal) (rececaoContrato hoje : Nat) (devolucao : Option Nat) : Bool :=
  let limite := addC C.biz rececaoContrato 20
  match devolucao with
  | some d => decide (limite < d) && decide (limite < hoje)
  | none => decide (limite < hoje)

theorem devolucao_tempestiva_nao_caduca (C : Cal) (r hoje d : Nat) (h : d ≤ addC C.biz r 20) :
    contratoCaduca C r hoje (some d) = false := by
  simp [contratoCaduca]; omega

/-- If IFAP's sending is on time and the ELA receives it no later, a timely return is at most 30 working days
after the receipt of the decision. -/
theorem contrato_em_30_uteis (C : Cal) (rd rc d : Nat)
    (h1 : rc ≤ prazoEnvioContrato C rd) (h2 : d ≤ addC C.biz rc 20) : d ≤ addC C.biz rd 30 := by
  have := addC_mono_s C.biz h1 20
  rw [show (30 : Nat) = 10 + 20 from rfl, addC_add]
  unfold prazoEnvioContrato at this; omega

/-! ## Art. 13 — execution of the PEA -/

/-- 31 December of year `y`. -/
def fimExecucao (y : Nat) : Date := ⟨y, 12, 31⟩

/-- Source: Portaria 596-B/2008 [anexo] art. 13 n.ºs 1–2 (vigor 1900-01-01). An action of the PEA of year `y`
done on date `e` is within the execution period: by 31 December of `y`, or, in exceptional and duly justified
cases, by the date of an extension authorised by the gestor (`prorrogacao`; no upper limit in the text). -/
def execucaoOk (y : Nat) (excepcional : Bool) (prorrogacao : Option Date) (e : Date) : Bool :=
  decide (e.key ≤ (fimExecucao y).key) ||
  (excepcional && match prorrogacao with
    | some p => decide (e.key ≤ p.key)
    | none => false)

/-! ## Art. 14 — payment requests -/

/-- Source: Portaria 596-B/2008 [anexo] art. 14 n.º 1 (vigor 2010-12-31). A payment request (electronic form,
confirmed electronically) is dated by its sending date. -/
def dataPedidoPagamento (envio : Nat) (confirmado : Bool) : Option Nat := if confirmado then some envio else none

/-- Source: Portaria 596-B/2008 [anexo] art. 14 n.º 2 (vigor 2010-12-31). Supporting documents are due at the
technical secretariat within 5 working days after the sending date; only expenses actually made and paid by
the date of the request may be included (`despesaIncluivel`). -/
def prazoComprovativos (C : Cal) (envio : Nat) : Nat := addC C.biz envio 5
def despesaIncluivel (pagamento pedido : Date) : Bool := decide (pagamento.key ≤ pedido.key)

inductive Meio | transferencia | debitoEmConta | cheque | numerario | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 596-B/2008 [anexo] art. 14 n.º 3 (vigor 2010-12-31). Only expenses paid by bank
transfer, direct debit or cheque, proven by bank statement, and (when applicable) complying with art. 8
n.º 2 a), are accepted. -/
def meioAceite (m : Meio) (extracto : Bool) (aplica8_2a cumpre8_2a : Bool) : Bool :=
  (m == .transferencia || m == .debitoEmConta || m == .cheque) && extracto && (!aplica8_2a || cumpre8_2a)

/-- Source: Portaria 596-B/2008 [anexo] art. 14 n.º 4 (vigor 2010-12-31). An advance is allowed only if the
contract provides for it, up to 20 % of the approved PEA, against a written DRAP guarantee equal to the
advance. -/
def adiantamentoOk (previstoContrato : Bool) (pea adiantamento garantia : Cents) : Bool :=
  previstoContrato && decide (0 < adiantamento) && decide (adiantamento * 100 ≤ pea * 20) &&
  decide (garantia = adiantamento)

/-- Source: Portaria 596-B/2008 [anexo] art. 14 n.º 5 (vigor 2010-12-31). Payment requests of one PEA
(`pedidos`, in order, excluding the advance): at most four requests in all (counting the advance if
`adiantamentoConta`); the last represents at least 20 % of the approved PEA and, if an advance was granted,
is the one that regularises it. -/
def planoPedidosOk (adiantamentoConta : Bool) (pea : Cents) (adiantamento : Option Cents)
    (pedidos : List Cents) (ultimoRegulariza : Bool) : Bool :=
  let n := pedidos.length + (if adiantamentoConta && adiantamento.isSome then 1 else 0)
  match pedidos.getLast? with
  | none => false
  | some u => decide (n ≤ 4) && decide (pea * 20 ≤ u * 100) && (adiantamento.isNone || ultimoRegulariza)

/-- 10 January of year `y + 1`. -/
def limiteUltimoPedido (y : Nat) : Date := ⟨y + 1, 1, 10⟩

/-- Source: Portaria 596-B/2008 [anexo] art. 14 n.º 6 (vigor 2010-12-31). The last payment request of the PEA
of year `y` must be submitted by 10 January of the following year (no extension provided). -/
def ultimoPedidoTempestivo (y : Nat) (data : Date) : Bool := decide (data.key ≤ (limiteUltimoPedido y).key)

/-- Under the reading that the advance counts, an advance plus four regular requests is excluded; under the
other reading it is allowed. -/
theorem leituras_contagem_diferem :
    planoPedidosOk true 1000000 (some 200000) [200000, 200000, 200000, 200000] true = false ∧
    planoPedidosOk false 1000000 (some 200000) [200000, 200000, 200000, 200000] true = true := by decide

theorem adiantamento_max (p a g : Cents) (h : adiantamentoOk true p a g = true) : a * 5 ≤ p := by
  simp only [adiantamentoOk, Bool.and_eq_true, decide_eq_true_eq] at h
  have := h.1.2; simp only [Cents] at *; omega

/-- Without the extension, art. 13 n.º 1 ends before the art. 14 n.º 6 limit: a regular PEA leaves 10 days. -/
theorem execucao_antes_limite (y : Nat) (e : Date) (h : execucaoOk y false none e = true) :
    e.key < (limiteUltimoPedido y).key := by
  simp [execucaoOk, fimExecucao, Date.key, limiteUltimoPedido] at *; omega

/-- FINDING (depends on the reading). If an art. 13 n.º 2 extension does not move the deadline of
art. 14 n.º 6, an expense made under it after 10 January of the following year can never be included
in a timely last payment request (art. 14 n.ºs 2 and 6), although the execution is lawful. Such an
extension exists for every year (e.g. to 31 March). If the extension carries that deadline with it,
the defect disappears. -/
theorem prorrogacao_inutil_apos_10_janeiro (y : Nat) (e pedido : Date)
    (_hexec : execucaoOk y true (some ⟨y + 1, 3, 31⟩) e = true)
    (hdepois : (limiteUltimoPedido y).key < e.key) (hinc : despesaIncluivel e pedido = true) :
    ultimoPedidoTempestivo y pedido = false := by
  simp [despesaIncluivel, ultimoPedidoTempestivo] at *; omega

theorem prorrogacao_admite_fevereiro (y : Nat) :
    execucaoOk y true (some ⟨y + 1, 3, 31⟩) ⟨y + 1, 2, 15⟩ = true ∧
    (limiteUltimoPedido y).key < (⟨y + 1, 2, 15⟩ : Date).key := by
  simp [execucaoOk, fimExecucao, limiteUltimoPedido, Date.key] <;> omega

/-! ## Art. 15 — analysis of payment requests -/

/-- Source: Portaria 596-B/2008 [anexo] art. 15 n.º 1 (vigor 2011-06-10). The analysis report is issued
within 30 working days from the presentation of the payment request. -/
def prazoRelatorio (C : Cal) (apresentacao : Nat) : Nat := addC C.biz apresentacao 30

/-- Source: Portaria 596-B/2008 [anexo] art. 15 n.ºs 2–3 (vigor 2011-06-10). Failure to deliver requested
complementary elements, or no answer, is a ground for non-approval; otherwise the report fixes the eligible
expenditure, and the amount payable is 100 % of it (art. 9 n.º 1). -/
def naoAprovacaoFundada (pedidos entregues : Bool) : Bool := pedidos && !entregues
def montanteAPagar (elegivelApurada : Cents) : Cents := apoio elegivelApurada

/-! ## Art. 16 — payments -/

/-- Source: Portaria 596-B/2008 [anexo] art. 16 (vigor 1900-01-01). IFAP pays by bank transfer to the account
of art. 8 n.º 2 c), within 10 working days after the expenditure authorisation. -/
def pagamentoOk (C : Cal) (autorizacao dataPagamento : Nat) (transferencia contaArt8 : Bool) : Bool :=
  transferencia && contaArt8 && decide (dataPagamento ≤ addC C.biz autorizacao 10)

/-! ## Art. 17 — control -/

/-- Source: Portaria 596-B/2008 [anexo] art. 17 n.ºs 1–2 (vigor 2011-06-10). Control actions are possible from
the contract date, with or without prior notice (`avisoPrevio` irrelevant); the ELA may reply to the visit
report within 10 working days of its notification. -/
def controloPermitido (contrato dia : Nat) (_avisoPrevio : Bool) : Bool := decide (contrato ≤ dia)
def prazoPronuncia (C : Cal) (notificacao : Nat) : Nat := addC C.biz notificacao 10

/-- The 30-working-day periods (arts. 11 n.º 1, 15 n.º 1) last at least 40 calendar days for every calendar,
the 10-working-day ones (arts. 11–12, 16, 17) at least 12. -/
theorem uteis_em_dias_corridos (C : Cal) (s : Nat) :
    s + 40 ≤ prazoRelatorio C s ∧ s + 12 ≤ prazoPronuncia C s := by
  have a := (bizW_bounds s 30 (by decide)).1
  have b := (bizW_bounds s 10 (by decide)).1
  have a' := addC_sub C.biz bizW (biz_sub_bizW C) s 30
  have b' := addC_sub C.biz bizW (biz_sub_bizW C) s 10
  unfold prazoRelatorio prazoPronuncia; omega

end Law.Acts.Portaria_596_B_2008.P007
