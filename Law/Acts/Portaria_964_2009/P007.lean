import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 964/2009 — PRODER support regulation (anexo), batch 007

## Articles formalized ([anexo])
9 (beneficiaries' obligations a)–h), incl. the five-year / end-of-operation lock-up of e) and f)),
10 (non-repayable subsidy, maximum 75 % of eligible investment), 13 (DRAP opinion within 40 dias úteis from the
end of the submission period; decision communicated within 15 dias úteis of receipt of the opinion; missing
documents as ground for non-approval), 14 (IFAP sends the contract within 10 dias úteis; 20 dias úteis to return
it signed, on pain of caducidade), 15 (execution only after the art. 7 n.º 1 b) confirmation; 6 / 24 months to
start / conclude from signature; exceptional extension by the gestor), 16 (payment requests: proofs within 5 dias
úteis, accepted payment means, advance against a 110 % caução, last instalment ≥ 20 % of total eligible
expense, at most two requests), 17 (analysis report within 30 dias úteis; complementary elements; at least one
site visit during execution), 18 (payment within 10 dias úteis after the expense authorisation, to the
art. 9 g) account), 19 (control from the contract until 24 months after final payment; 10 dias úteis to reply to
a visit report).

## Modelling choices and readings
* Dias úteis are counted with `Law.Prazos.addC C.biz` over `Date.toDays` day numbers, for an arbitrary
  calendar `C` (the Portaria does not say how they are counted; trigger day excluded). Month and year periods use
  `Law.Prazos.addMonths` (5 years = 60 months). Compliance = acting on or before the end day.
* Facts left to judgment ("quando se justifique", "casos excepcionais e devidamente justificados", regular tax
  situation, licensing) are `Bool` inputs.
* Art. 9 e)/f): "durante um período de cinco anos a contar da data de celebração do contrato ou até ao termo da
  operação, se tal termo ultrapassar os cinco anos" is encoded as the later of contract + 5 years and the end of
  the operation (`lockEnd`). The obligations of DL 37-A/2008 to which art. 9 adds are not encoded.
* Art. 10 n.º 2: the cap is kept exact (cents × milli-percent, no rounding stated).
* Art. 14 n.º 2: the 20 dias úteis for return are read as running from the beneficiary's receipt of the contract
  (the text does not state the trigger; input `received`).
* Art. 16 n.º 4 calls the advance "um pedido de pagamento", so it counts against the two-request cap of n.º 6;
  with the last-instalment floor of n.º 5, any earlier payment is at most 80 % of the total eligible expense
  (`art16_first_le_80`). Art. 16 n.º 5 is read on the amounts claimed (the text says "montante da última
  prestação").
* Art. 15 n.º 3: the extension length is not fixed by the text; it is an input in months.

## Findings
None.

## Left out
Art. 13 n.º 1 and art. 17 n.ºs 3, 5 (content of the DRAP opinion/report, communication to IFAP) and art. 16 n.º 1
(electronic form; date of submission = date of sending, encoded only as the trigger) are procedural. Art. 19 n.º 1
reference to Reg. (CE) 1698/2005 art. 72 n.º 1 is not encoded (not read in this session).
-/

namespace Law.Acts.Portaria_964_2009.P007

open Law Law.Prazos

/-- Day number of a date (for counting dias úteis). -/
def dn (t : Date) : Nat := t.toDays

/-- `k` dias úteis after `t` (trigger excluded), as a day number, in calendar `C`. -/
def bizAfter (C : Cal) (t : Nat) (k : Nat) : Nat := addC C.biz t k

/-! ## Art. 9 — obligations of the beneficiaries -/

/-- Source: Portaria 964/2009 [anexo] art. 9 e) (vigor 2010-08-28). End of the lock-up period: five years from
the contract, or the end of the operation if that is later. -/
def lockEnd (contract opEnd : Date) : Date :=
  if (addMonths contract 60).key < opEnd.key then opEnd else addMonths contract 60

/-- Source: Portaria 964/2009 [anexo] art. 9 e) (vigor 2010-08-28). Leasing, selling or encumbering the
co-financed equipment / installations on day `act` is allowed only with prior authorisation of the PRODER managing
authority, while the lock-up period lasts. -/
def encumbranceAllowed (contract opEnd act : Date) (priorAuthorisation : Bool) : Bool :=
  priorAuthorisation || decide ((lockEnd contract opEnd).key < act.key)

/-- Facts on which art. 9 a)–h) turn, as of a given day. -/
structure Facts where
  executesPerContract : Bool       -- a) operation executed in the terms and periods of the contract
  taxAndSSRegular : Bool           -- b) regular situation with tax administration and social security
  legalConditionsKept : Bool       -- c) licensing etc. regularised
  supportPublicised : Bool         -- d) publicity of the support
  unauthorisedEncumbrance : Bool   -- e) leased / sold / encumbered without prior authorisation
  activityMaintained : Bool        -- f) activity existing at application, and its legal conditions, maintained
  specificBankAccount : Bool       -- g) all payments and receipts through a specific bank account
  accountingKept : Bool            -- h) organised or simplified accounting as legally required

/-- Source: Portaria 964/2009 [anexo] art. 9 (vigor 2010-08-28). Compliance on day `day` with the obligations
a)–h); e) and f) bind only until `lockEnd`. -/
def compliant (contract opEnd day : Date) (f : Facts) : Bool :=
  let inLock := decide (day.key ≤ (lockEnd contract opEnd).key)
  f.executesPerContract && f.taxAndSSRegular && f.legalConditionsKept && f.supportPublicised &&
  !(inLock && f.unauthorisedEncumbrance) && (!inLock || f.activityMaintained) &&
  f.specificBankAccount && f.accountingKept

theorem lockEnd_ge_five (c e : Date) : (addMonths c 60).key ≤ (lockEnd c e).key := by
  unfold lockEnd; split <;> omega

theorem lockEnd_ge_opEnd (c e : Date) : e.key ≤ (lockEnd c e).key := by
  unfold lockEnd; split <;> omega

/-- Without authorisation, no encumbrance is allowed on or before either limit. -/
theorem encumbrance_blocked (c e act : Date) (h : act.key ≤ (addMonths c 60).key ∨ act.key ≤ e.key) :
    encumbranceAllowed c e act false = false := by
  have h1 := lockEnd_ge_five c e; have h2 := lockEnd_ge_opEnd c e
  simp [encumbranceAllowed]; omega

/-! ## Art. 10 — form and level of support -/

/-- Source: Portaria 964/2009 [anexo] art. 10 n.º 2 (vigor 2010-08-28). Maximum support level, 75 %. -/
def maxRate : Rate := 75000

/-- Source: Portaria 964/2009 [anexo] art. 10 n.ºs 1–2 (vigor 2010-08-28). A non-repayable subsidy `s` (cents)
on eligible investment `inv` is lawful iff `s ≤ 75 % · inv` (compared exactly in 10⁻⁵ cent). -/
def supportOk (inv s : Cents) (nonRepayable : Bool) : Bool :=
  nonRepayable && decide (0 ≤ s) && decide (s * 100000 ≤ scaled inv maxRate)

theorem supportOk_mono (inv inv' s : Cents) (b : Bool) (h : inv ≤ inv') (hs : supportOk inv s b = true) :
    supportOk inv' s b = true := by
  unfold Cents at *; simp [supportOk, scaled, maxRate] at *
  obtain ⟨⟨hb, h0⟩, h1⟩ := hs; simp only [Cents, Rate] at *; exact ⟨⟨hb, h0⟩, by omega⟩

theorem support_lt_inv (inv s : Cents) (b : Bool) (hs : supportOk inv s b = true) (hp : 0 < inv) : s < inv := by
  unfold Cents at *; simp [supportOk, scaled, maxRate] at hs
  obtain ⟨⟨_, h0⟩, h1⟩ := hs; simp only [Cents, Rate] at *; omega

/-! ## Art. 13 — analysis and decision -/

/-- Source: Portaria 964/2009 [anexo] art. 13 n.º 3 (vigor 1900-01-01). DRAP opinion deadline: 40 dias úteis
from the end of the submission period. -/
def opinionDeadline (C : Cal) (submissionEnd : Nat) : Nat := bizAfter C submissionEnd 40

/-- Source: Portaria 964/2009 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Decision by the gestor (after hearing
the comissão de gestão) communicated within 15 dias úteis after receipt of the opinion. -/
def decisionDeadline (C : Cal) (opinionReceived : Nat) : Nat := bizAfter C opinionReceived 15

/-- Source: Portaria 964/2009 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Non-delivery of requested documents,
or no answer, is a ground for non-approval (only if documents were requested, "quando se justifique"). -/
def groundForNonApproval13 (requested delivered : Bool) : Bool := requested && !delivered

/-- If the opinion is received on its deadline, the decision is due at most 55 dias úteis after the end of the
submission period; any earlier receipt only shortens this. -/
theorem art13_total (C : Cal) (s r : Nat) (h : r ≤ opinionDeadline C s) :
    decisionDeadline C r ≤ bizAfter C s 55 := by
  unfold decisionDeadline opinionDeadline bizAfter at *
  rw [show 55 = 40 + 15 from rfl, addC_add]
  exact addC_mono_s _ h 15

/-! ## Art. 14 — financing contract -/

/-- Source: Portaria 964/2009 [anexo] art. 14 n.º 2 (vigor 1900-01-01). IFAP sends the contract within 10 dias
úteis of receipt of the gestor's decision. -/
def sendDeadline (C : Cal) (decisionReceived : Nat) : Nat := bizAfter C decisionReceived 10

/-- Source: Portaria 964/2009 [anexo] art. 14 n.º 2 (vigor 1900-01-01). The right to sign the contract lapses
(caducidade) unless the signed contract is returned within 20 dias úteis (read: from its receipt). -/
def rightLapses (C : Cal) (received returned : Nat) : Bool :=
  decide (bizAfter C received 20 < returned)

theorem return_in_time_no_lapse (C : Cal) (r t : Nat) (h : t ≤ bizAfter C r 20) :
    rightLapses C r t = false := by simp [rightLapses]; omega

/-! ## Art. 15 — execution -/

/-- Source: Portaria 964/2009 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Execution may start only after the
confirmation of art. 7 n.º 1 b) (input). -/
def mayStart (confirmed : Bool) : Bool := confirmed

/-- Source: Portaria 964/2009 [anexo] art. 15 n.ºs 2–3 (vigor 1900-01-01). Deadlines to start (6 months) and to
conclude (24 months) physical execution, from signature, plus any extension (months) authorised by the gestor in
exceptional, duly justified cases. -/
def startDeadline (signed : Date) (justified : Bool) (ext : Nat) : Date :=
  addMonths signed (6 + if justified then ext else 0)
def endDeadline (signed : Date) (justified : Bool) (ext : Nat) : Date :=
  addMonths signed (24 + if justified then ext else 0)

/-- Without a justified extension, any extension figure is ignored. -/
theorem no_ext_without_justification (s : Date) (e : Nat) :
    endDeadline s false e = addMonths s 24 ∧ startDeadline s false e = addMonths s 6 := by
  simp [endDeadline, startDeadline]

/-! ## Art. 16 — payment requests -/

/-- Source: Portaria 964/2009 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Proofs of expense delivered to the
DRAP within 5 dias úteis from submission of the request (date of sending). -/
def proofDeadline (C : Cal) (sent : Nat) : Nat := bizAfter C sent 5

inductive PayMeans | debit | transfer | cheque | cash | other
  deriving DecidableEq, Repr

/-- Source: Portaria 964/2009 [anexo] art. 16 n.º 3 (vigor 1900-01-01). Only expenses paid by debit, bank
transfer or cheque, proved by bank statement, are accepted. -/
def expenseAccepted (m : PayMeans) (bankStatement : Bool) : Bool :=
  (m == .debit || m == .transfer || m == .cheque) && bankStatement

/-- Source: Portaria 964/2009 [anexo] art. 16 n.º 4 (vigor 1900-01-01). An advance needs provision in the
contract and a caução of 110 % of the advance (exact, 10⁻⁵ cent). -/
def advanceOk (inContract : Bool) (advance caucao : Cents) : Bool :=
  inContract && decide (caucao * 100000 ≥ scaled advance 110000)

/-- Source: Portaria 964/2009 [anexo] art. 16 n.ºs 5–6 (vigor 1900-01-01). A schedule of payment requests
(amounts in cents, the advance included) is lawful iff it has one or two requests and the last is at least 20 %
of the total eligible expense. -/
def scheduleOk (totalEligible : Cents) (reqs : List Cents) : Bool :=
  match reqs.getLast? with
  | none => false
  | some last => decide (reqs.length ≤ 2) && decide (last * 100000 ≥ scaled totalEligible 20000)

/-- With two requests summing to the total eligible expense, the first (e.g. an advance) is at most 80 %. -/
theorem art16_first_le_80 (T a b : Cents) (h : scheduleOk T [a, b] = true) (hs : a + b = T) :
    a * 100000 ≤ scaled T 80000 := by
  unfold Cents at *; simp [scheduleOk, scaled] at h; simp [scaled]; simp only [Cents, Rate] at *; omega

theorem art16_three_rejected (T a b c : Cents) : scheduleOk T [a, b, c] = false := by
  simp [scheduleOk]

/-! ## Art. 17 — analysis of payment requests -/

/-- Source: Portaria 964/2009 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Analysis report within 30 dias úteis
of submission of the request. -/
def reportDeadline (C : Cal) (submitted : Nat) : Nat := bizAfter C submitted 30

/-- Source: Portaria 964/2009 [anexo] art. 17 n.ºs 2, 4 (vigor 1900-01-01). Missing complementary elements are
a ground for non-approval; at least one site visit during the execution period is required. -/
def groundForNonApproval17 (requested delivered : Bool) : Bool := requested && !delivered
def visitsOk (visitsDuringExecution : Nat) : Bool := decide (1 ≤ visitsDuringExecution)

/-! ## Art. 18 — payments -/

/-- Source: Portaria 964/2009 [anexo] art. 18 (vigor 1900-01-01). IFAP pays by bank transfer to the art. 9 g)
account within 10 dias úteis after the expense authorisation. -/
def paymentDeadline (C : Cal) (authorised : Nat) : Nat := bizAfter C authorised 10
def paymentOk (C : Cal) (authorised paid : Nat) (toSpecificAccount byTransfer : Bool) : Bool :=
  toSpecificAccount && byTransfer && decide (paid ≤ paymentDeadline C authorised)

/-- From submission of a payment request to payment: at most 40 dias úteis of statutory time if the report is
issued on its deadline and authorisation is immediate. -/
theorem art17_18_total (C : Cal) (s a : Nat) (h : a ≤ reportDeadline C s) :
    paymentDeadline C a ≤ bizAfter C s 40 := by
  unfold paymentDeadline reportDeadline bizAfter at *
  rw [show 40 = 30 + 10 from rfl, addC_add]
  exact addC_mono_s _ h 10

/-! ## Art. 19 — control -/

/-- Source: Portaria 964/2009 [anexo] art. 19 n.ºs 1–2 (vigor 1900-01-01). The operation is subject to control
from the contract date until 24 months after the final payment. -/
def underControl (contract finalPayment day : Date) : Bool :=
  decide (contract.key ≤ day.key) && decide (day.key ≤ (addMonths finalPayment 24).key)

/-- Source: Portaria 964/2009 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Control may be unannounced; the
beneficiary has 10 dias úteis from notification to comment on the visit report. -/
def replyDeadline (C : Cal) (notified : Nat) : Nat := bizAfter C notified 10

end Law.Acts.Portaria_964_2009.P007
