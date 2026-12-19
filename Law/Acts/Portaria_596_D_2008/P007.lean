import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 596-D/2008 (PRODER, training and information actions): definitions, procedure, payments, control

## Articles formalized
4 (definitions: young farmer age window, public financing), 12 (announcement of submission periods,
date of presentation), 14 (non-approval ground, 45 working-day decision deadline), 15 (financing contract:
10 + 10 working days, caducidade), 16 (six months to start execution, extension), 17 (payment requests:
5 working days for proofs, accepted means of payment), 18 (30 working-day analysis), 19 (payment within
10 working days, by bank transfer), 20 (10 working days to comment on a control report).
Nothing is triaged.

## Modelling choices and readings
* Days are `Nat` day numbers (`Date.toDays`). "Dias úteis" are counted with `Law.Prazos.addC C.biz`
  (start day excluded, Mon–Fri non-holiday) for any calendar `C`; the act gives no counting rule of its own.
* Art. 4 b) "tem mais de 18 e menos de 40 anos de idade" at the date of the application: two readings,
  `jovemExact` (strictly after the 18th birthday, strictly before the 40th) and `jovemCompleted`
  (18 < completed years < 40, i.e. 19–39). `jovem_readings_differ`: on the day after the 18th birthday
  they disagree. Both exclude the 40th birthday. Not a finding (ordinary age-reading ambiguity), a note.
* Art. 4 f): public financing = total approved eligible cost − private contribution − own revenue
  (`financiamentoPublico`). Other alíneas (a, c, d, e, g, h, i) are pure definitions referring to other
  acts (Rec. 2003/361/CE, Desp. Normativo 4-A/2008); not encoded.
* Art. 12 n.º 1 "antecedência não inferior a 10 dias seguidos" is `divulgacao + 10 ≤ inicio` (calendar days).
* Art. 14 n.º 3 / 18 n.º 2: the missing documents are a *ground* for non-approval ("constituindo …
  fundamentos"), not an automatic rejection: `fundamentoNaoAprovacao` only says whether the ground exists.
* Art. 14 n.º 4: under the "período contínuo" modality (art. 12 n.º 1) the 45 working days still run from
  the "termo do período de candidatura", so an early application can wait the whole open period plus 45
  working days. Note only (the gestor fixes the period).
* Art. 15 n.º 2: the promoter's 10 working days are read as running from its receipt of the contract (the
  text does not say); `contratoCaduca` takes that day as input.
* Art. 16 n.º 2: the extension has no maximum; the new deadline set by the authority is an input.
* Art. 20 n.ºs 2 and 3 say the same thing twice (unannounced control, 10 working days to comment on the
  visit report); one definition encodes both. Redundancy, not a finding.

## Theorems
`jovem_readings_differ`, `jovem_40_excluded`, `financiamentoPublico_le`, `comprovativos_before_relatorio`,
`contrato_chain`, `numerario_never`, `inicio_extension_only_extends`.

## Findings
None.

## Left out
Art. 18 n.º 4 and 20 n.º 1 (control criteria by reference to Reg. (UE) 65/2011 and Reg. (CE) 1698/2005);
competences of the technical secretariat, DGADR, IFAP and gestor (art. 14 n.ºs 1–2, 15 n.º 1, 18 n.ºs 3, 5).
-/

namespace Law.Acts.Portaria_596_D_2008.P007

open Law Law.Prazos

/-! ## Art. 4 — definitions -/

/-- Source: Portaria 596-D/2008 [anexo] art. 4 b) (vigor 1900-01-01). Young farmer, exact-time reading:
at the application date strictly after the 18th birthday and strictly before the 40th. -/
def jovemExact (nascimento pedido : Date) : Bool :=
  decide (Prazos.addMonths nascimento (18 * 12) < pedido) && decide (pedido < Prazos.addMonths nascimento (40 * 12))

/-- Source: Portaria 596-D/2008 [anexo] art. 4 b) (vigor 1900-01-01). Young farmer, completed-years
reading: "mais de 18 e menos de 40 anos" on the age in completed years. -/
def jovemCompleted (idade : Nat) : Bool := decide (18 < idade) && decide (idade < 40)

/-- Completed years of age at date `t` for a person born on `b`. -/
def idade (b t : Date) : Nat :=
  if t.m * 100 + t.d < b.m * 100 + b.d then t.y - b.y - 1 else t.y - b.y

/-- Born 2000-03-10, applying 2018-03-11: 18 years and one day. The exact reading admits, the
completed-years reading excludes (until the 19th birthday). -/
theorem jovem_readings_differ :
    jovemExact ⟨2000, 3, 10⟩ ⟨2018, 3, 11⟩ = true ∧
    jovemCompleted (idade ⟨2000, 3, 10⟩ ⟨2018, 3, 11⟩) = false := by decide

/-- Under the completed-years reading, nobody aged 40 or more (completed) qualifies, and the window is
exactly 19..39. -/
theorem jovem_40_excluded (a : Nat) : jovemCompleted a = true ↔ 19 ≤ a ∧ a ≤ 39 := by
  unfold jovemCompleted; simp; omega

/-- Source: Portaria 596-D/2008 [anexo] art. 4 f), g), h) (vigor 1900-01-01). Public financing =
total approved eligible cost minus private contribution and own revenue (cents). -/
def financiamentoPublico (custoTotalAprovado contribuicaoPrivada receitas : Cents) : Cents :=
  custoTotalAprovado - contribuicaoPrivada - receitas

theorem financiamentoPublico_le (c p r : Cents) (hp : 0 ≤ p) (hr : 0 ≤ r) :
    financiamentoPublico c p r ≤ c := by
  unfold financiamentoPublico; unfold Cents at *; omega

/-! ## Art. 12 — submission -/

/-- Source: Portaria 596-D/2008 [anexo] art. 12 n.º 1 (vigor 2010-08-28). Opening periods are announced
at least 10 consecutive days before the submission period starts. -/
def divulgacaoTempestiva (divulgacao inicio : Nat) : Bool := decide (divulgacao + 10 ≤ inicio)

/-- Source: Portaria 596-D/2008 [anexo] art. 12 n.º 2 (vigor 2010-08-28). An electronically submitted
application, once confirmed, is presented on the day it was sent. -/
def dataApresentacao (envio : Nat) (confirmado : Bool) : Option Nat :=
  if confirmado then some envio else none

/-! ## Art. 14 — analysis and decision -/

/-- Source: Portaria 596-D/2008 [anexo] art. 14 n.º 3 (vigor 2010-08-28); also art. 18 n.º 2 (vigor
2011-06-10). Requested documents not delivered, or no reply: ground for non-approval. -/
def fundamentoNaoAprovacao (solicitado entregue respondeu : Bool) : Bool :=
  solicitado && (!entregue || !respondeu)

/-- Source: Portaria 596-D/2008 [anexo] art. 14 n.º 4 (vigor 2010-08-28). The decision is communicated
within 45 working days of the end of the application period. -/
def decisaoLimite (C : Cal) (termoCandidatura : Nat) : Nat := addC C.biz termoCandidatura 45

/-! ## Art. 15 — financing contract -/

/-- Source: Portaria 596-D/2008 [anexo] art. 15 n.º 2 (vigor 1900-01-01). IFAP sends the contract within
10 working days of receiving the gestor's decision. -/
def envioContratoLimite (C : Cal) (rececaoDecisao : Nat) : Nat := addC C.biz rececaoDecisao 10

/-- Source: Portaria 596-D/2008 [anexo] art. 15 n.º 2 (vigor 1900-01-01). The promoter has 10 working
days to return the signed contract, on pain of caducidade of the right to sign it. `devolucao = none`:
never returned. -/
def contratoCaduca (C : Cal) (rececaoContrato : Nat) (devolucao : Option Nat) : Bool :=
  match devolucao with
  | none => true
  | some d => decide (addC C.biz rececaoContrato 10 < d)

/-- If IFAP uses its full period and the promoter receives the contract the day it is sent, the
signed contract is due exactly 20 working days after the decision reached IFAP. -/
theorem contrato_chain (C : Cal) (r : Nat) :
    addC C.biz (envioContratoLimite C r) 10 = addC C.biz r 20 := by
  unfold envioContratoLimite; rw [← addC_add]

/-! ## Art. 16 — start of execution -/

/-- Source: Portaria 596-D/2008 [anexo] art. 16 n.ºs 1–2 (vigor 1900-01-01). Physical execution must
start within six months of signing the contract, unless the authority, in exceptional and justified
cases, extends it to `prorrogacao` (no maximum in the text). -/
def inicioTempestivo (assinatura inicio : Date) (prorrogacao : Option Date) : Bool :=
  let base := Prazos.addMonths assinatura 6
  match prorrogacao with
  | none => decide (inicio ≤ base)
  | some p => decide (inicio ≤ base) || decide (inicio ≤ p)

theorem inicio_extension_only_extends (a i : Date) (p : Option Date) :
    inicioTempestivo a i none = true → inicioTempestivo a i p = true := by
  cases p <;> simp [inicioTempestivo] <;> intro h <;> simp [h]

/-! ## Art. 17 — payment requests -/

/-- Source: Portaria 596-D/2008 [anexo] art. 17 n.ºs 1–2 (vigor 2010-08-28). Proof of expenses is due
within 5 working days of sending the payment request (the sending day is the presentation day). -/
def comprovativosLimite (C : Cal) (envio : Nat) : Nat := addC C.biz envio 5

inductive MeioPagamento | transferencia | cheque | numerario | outro
  deriving DecidableEq

/-- Source: Portaria 596-D/2008 [anexo] art. 17 n.º 3 (vigor 2010-08-28). Only expenses paid by bank
transfer or cheque, proved by bank statement, are accepted. -/
def despesaAceite (m : MeioPagamento) (extractoBancario : Bool) : Bool :=
  (m == .transferencia || m == .cheque) && extractoBancario

theorem numerario_never (e : Bool) : despesaAceite .numerario e = false ∧ despesaAceite .outro e = false := by
  cases e <;> decide

/-! ## Art. 18 — analysis of payment requests -/

/-- Source: Portaria 596-D/2008 [anexo] art. 18 n.º 1 (vigor 2011-06-10). Analysis report within 30
working days of presentation of the payment request. -/
def relatorioLimite (C : Cal) (apresentacao : Nat) : Nat := addC C.biz apresentacao 30

/-- For every calendar the proofs (art. 17 n.º 2) are due strictly before the analysis deadline. -/
theorem comprovativos_before_relatorio (C : Cal) (envio : Nat) :
    comprovativosLimite C envio < relatorioLimite C envio :=
  addC_strict C.biz envio (by decide)

/-! ## Art. 19 — payment -/

/-- Source: Portaria 596-D/2008 [anexo] art. 19 (vigor 1900-01-01). IFAP pays by bank transfer to the
account of art. 9 n.º 1 g) within 10 working days of the expense authorisation. -/
def pagamentoLimite (C : Cal) (autorizacao : Nat) : Nat := addC C.biz autorizacao 10

/-- Source: Portaria 596-D/2008 [anexo] art. 19 (vigor 1900-01-01). Payment compliant: by transfer and in time. -/
def pagamentoConforme (C : Cal) (autorizacao pago : Nat) (porTransferencia : Bool) : Bool :=
  porTransferencia && decide (pago ≤ pagamentoLimite C autorizacao)

/-! ## Art. 20 — control -/

/-- Source: Portaria 596-D/2008 [anexo] art. 20 n.ºs 1–3 (vigor 2011-06-10). Controls from the contract
signature onwards, possibly unannounced; the beneficiary has 10 working days from notification of the
visit report to comment. -/
def pronunciaLimite (C : Cal) (notificacaoRelatorio : Nat) : Nat := addC C.biz notificacaoRelatorio 10

def controloPossivel (celebracaoContrato dia : Nat) : Bool := decide (celebracaoContrato ≤ dia)

end Law.Acts.Portaria_596_D_2008.P007
