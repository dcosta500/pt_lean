import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 829/2010 — PRODER measure 3.6 (next-generation broadband in rural areas): obligations,
# applications, financing contract, execution, payment and control

All text from `data/dre.sqlite3`, Portaria 829/2010 [anexo].

## Articles formalized
* art. 9 (beneficiaries' obligations a)–m)): compliance as the conjunction of the twelve
  obligations (judgment inputs), with i) made computable (keep original documents until three years
  after the closing date of PRODER) and j) (every payment / receipt through the specific account).
* art. 13 (applications): opening announced at least 10 consecutive days before the submission
  period starts (n.º 1); submission date = date of electronic sending (n.º 2); application admissible
  only with the MOPTC opinion (n.º 3).
* art. 16 (financing contract): IFAP sends the contract within 10 working days of the notification of
  approval; the beneficiary returns it signed within 20 working days, under penalty of caducidade of
  the right to the contract (n.º 2).
* art. 17 (execution): physical execution starts within six months of signing; execution ends on the
  date fixed in the investment plan, never after the end of PRODER (n.º 1); both may be extended by the
  managing authority in exceptional justified cases (n.º 2).
* art. 19 (payment requests): submission date = sending date (n.º 1); supporting documents within 5
  working days, plus the public-procurement file (art. 9 b) and the MOPTC opinion when applicable
  (n.º 2); accepted means of payment (n.º 3); advance only if the contract provides it, against a
  guarantee of 110 % of the advance (n.º 4); last instalment ≥ 20 % of total eligible expenditure
  (n.º 5).
* art. 20 (analysis): requests sent at most three months after the contractual end of the operation
  (n.º 1); failure to deliver requested elements is ground for non-approval (n.º 2).
* art. 21 (payment): IFAP pays within 10 working days of the expenditure authorisation, to the
  account of art. 9 j) (n.º 1); proportional reduction when the final eligible investment is lower
  than approved (n.º 2).
* art. 22 (control): controls possible from the contract date, without notice; 10 working days to
  comment on the visit report (n.º 2).

## Modelling choices
* Days are `Date.toDays` numbers. Periods in *dias úteis* are mapped to calendar days by
  `Law.Prazos.cpaEnd` (DL 4/2015 art. 87 regime, business days of a calendar `C`); this choice of
  counting regime is ours (the Portaria does not say which applies), and every theorem holds for
  every calendar. "10 dias seguidos" (art. 13) are calendar days. Months use `Law.Prazos.addMonths`.
* Art. 16 n.º 2 does not say from when the 20 working days run; we count them from the beneficiary's
  receipt of the contract (input `received`).
* Art. 17 n.º 1 is garbled ("O prazo máximo … iniciarem a execução física … é de seis meses …
  e termina na data fixada no plano de investimento"); we read it as two deadlines: start within
  six months of signing, and end on the plan date capped by the end of PRODER (consistent with
  art. 7 a), not formalized here).
* Art. 21 n.º 2: floor division (rounding not stated); a final investment above the approved one does
  not raise the support (the article only adjusts downwards).
* Art. 19 n.º 5, "o montante da última prestação representar, pelo menos, 20 % da despesa total
  elegível": reading A compares the last *payment* (support) with eligible expenditure; reading B
  compares the eligible expenditure covered by the last request. The support rate comes from a
  Commission decision (art. 10 n.º 2, not in the DB), so it is a parameter.

## Theorems
* `readingA_unsatisfiable`: under reading A the 20 % rule cannot be met by any payment schedule whenever
  the support rate is below 20 %, while reading B is always satisfiable.
* `adjusted_le_approved`, `adjusted_mono`, `adjusted_full`: art. 21 n.º 2 never increases support,
  is monotone in the realised investment and is the identity at the approved level.
* `advance_needs_guarantee`: an advance of `a` > 0 needs a guarantee strictly above `a`.
* `contract_return_bound`: if the beneficiary receives the contract when IFAP sends it, the signed
  contract is due at most 30 working days after the notification of approval (any calendar).
* `execution_end_le_proder`: without an extension the execution end never exceeds the end of PRODER.

## Notes (not findings)
* Art. 9 l)/m) follow k)-less lettering (Portuguese drafting skips "k"); nothing is missing.
* Art. 19 n.º 5 reading A is unsatisfiable only if the Commission's support rate is below 20 %; the
  rate is not in the DB, so this is recorded as a note (`readingA_unsatisfiable`), not a finding.
* Art. 20 n.º 4 and art. 22 n.º 1 only refer to Regulation (EU) 65/2011 and Regulation (CE)
  1698/2005; they are kept only as the control start date.

## Left out
Art. 9 obligations a)–h), k)–m) are not decidable in themselves (judgment inputs); art. 13 n.º 2 and
art. 19 n.º 1 (electronic forms, websites) beyond the submission-date rule; art. 16 n.º 1 (written
form, parties); art. 20 n.º 3 (content of the analysis) and n.º 4.
-/

namespace Law.Acts.Portaria_829_2010.P007

open Law Law.Prazos

/-- Working-day period of `n` days from calendar day `s` (business days of calendar `C`). -/
def wEnd (C : Cal) (s n : Nat) : Nat := cpaEnd C false s n

/-! ## Art. 9 — obligations of beneficiaries -/

/-- The beneficiary's state with respect to the obligations of art. 9 (judgment inputs except i), j)). -/
structure Obligations where
  executesPerContract : Bool       -- a)
  publicProcurement : Bool         -- b)
  publicity : Bool                 -- c)
  taxAndSocialSecurity : Bool      -- d)
  workSafety : Bool                -- e)
  keepsActivity : Bool             -- f) until the termo da operação
  communicatesChanges : Bool       -- g)
  separateAccounting : Bool        -- h)
  docsKeptUntil : Nat              -- i) day (toDays) until which original documents are kept
  paymentsViaAccount : Nat         -- j) number of operation payments/receipts through the account
  paymentsTotal : Nat              -- j) number of operation payments/receipts in total
  maintainsInfrastructure : Bool   -- l)
  sncAccounting : Bool             -- m)

/-- Source: Portaria 829/2010 [anexo] art. 9 i) (vigor 1900-01-01). Original documents kept "até três
anos após a data de encerramento do PRODER": last day of the retention period. -/
def retentionEnd (proderClosing : Date) : Date := addMonths proderClosing 36

/-- Source: Portaria 829/2010 [anexo] art. 9 a)–m) (vigor 1900-01-01). The beneficiary complies with
art. 9 iff every obligation holds; i) documents kept until three years after PRODER closes; j) all
payments and receipts of the operation go through the specific account. -/
def compliesArt9 (o : Obligations) (proderClosing : Date) : Bool :=
  o.executesPerContract && o.publicProcurement && o.publicity && o.taxAndSocialSecurity &&
  o.workSafety && o.keepsActivity && o.communicatesChanges && o.separateAccounting &&
  decide ((retentionEnd proderClosing).toDays ≤ o.docsKeptUntil) &&
  decide (o.paymentsViaAccount = o.paymentsTotal) &&
  o.maintainsInfrastructure && o.sncAccounting

/-! ## Art. 13 — applications -/

/-- Source: Portaria 829/2010 [anexo] art. 13 n.º 1 (vigor 1900-01-01). The opening period is
announced "com a antecedência de 10 dias seguidos" before the start of the submission period. -/
def announcementOk (announced submissionStart : Nat) : Bool := announced + 10 ≤ submissionStart

/-- Source: Portaria 829/2010 [anexo] art. 13 n.ºs 1–3 (vigor 1900-01-01). An application is admissible
iff it is sent (sending date = submission date, n.º 2) within the announced period `[start, stop]`
and carries the MOPTC opinion on the investment plan (n.º 3). -/
def applicationAdmissible (sent start stop : Nat) (moptcOpinion : Bool) : Bool :=
  decide (start ≤ sent) && decide (sent ≤ stop) && moptcOpinion

/-! ## Art. 16 — financing contract -/

/-- Source: Portaria 829/2010 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Last day for IFAP to send the
contract: 10 working days from the notification of the approval decision. -/
def ifapSendDeadline (C : Cal) (notified : Nat) : Nat := wEnd C notified 10

/-- Source: Portaria 829/2010 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Last day for the beneficiary
to return the signed contract: 20 working days (counted from receipt, our reading). -/
def returnDeadline (C : Cal) (received : Nat) : Nat := wEnd C received 20

/-- Source: Portaria 829/2010 [anexo] art. 16 n.º 2 (vigor 1900-01-01). The right to the contract
lapses ("caducidade") iff the signed contract is not returned by the deadline. -/
def rightLapses (C : Cal) (received : Nat) (returned : Option Nat) : Bool :=
  match returned with
  | some r => decide (returnDeadline C received < r)
  | none => true

/-! ## Art. 17 — execution -/

/-- Source: Portaria 829/2010 [anexo] art. 17 n.ºs 1–2 (vigor 1900-01-01). Physical execution must
start within six months of the signature of the financing contract, unless the managing authority
extended it (exceptional, justified: input `extendedStart`). -/
def startDeadline (signed : Date) (extendedStart : Option Date) : Date :=
  match extendedStart with
  | some d => d
  | none => addMonths signed 6

/-- Source: Portaria 829/2010 [anexo] art. 17 n.ºs 1–2 (vigor 1900-01-01). Execution ends on the date
of the investment plan, never after the end of PRODER; n.º 2 extension overrides the plan date. -/
def executionEnd (planEnd proderEnd : Nat) (extendedEnd : Option Nat) : Nat :=
  match extendedEnd with
  | some d => d
  | none => min planEnd proderEnd

theorem execution_end_le_proder (planEnd proderEnd : Nat) :
    executionEnd planEnd proderEnd none ≤ proderEnd := Nat.min_le_right _ _

/-! ## Art. 19 — payment requests -/

/-- Source: Portaria 829/2010 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Proofs of expenditure (and,
when applicable, the procurement file of art. 9 b) and the MOPTC opinion) are delivered to the
technical secretariat within 5 working days of the payment request. -/
def proofsDeadline (C : Cal) (requestSent : Nat) : Nat := wEnd C requestSent 5

inductive PayMeans | transfer | debit | cheque | cash | other
  deriving DecidableEq, Repr

/-- Source: Portaria 829/2010 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Only expenditure paid by bank
transfer, account debit or cheque, proven by the bank statement, is accepted. -/
def expenseAccepted (m : PayMeans) (bankStatement : Bool) : Bool :=
  (m == .transfer || m == .debit || m == .cheque) && bankStatement

/-- Source: Portaria 829/2010 [anexo] art. 19 n.º 4 (vigor 1900-01-01). An advance may be requested
only when the contract provides for it, against a guarantee of 110 % of the advance. -/
def advanceAllowed (contractProvides : Bool) (advance guarantee : Cents) : Bool :=
  contractProvides && decide (guarantee * 100000 ≥ advance * 110000)

theorem advance_needs_guarantee (a g : Cents) (ha : 0 < a) (h : advanceAllowed true a g = true) :
    a < g := by
  simp [advanceAllowed] at h
  unfold Cents at *
  omega

/-- Source: Portaria 829/2010 [anexo] art. 19 n.º 5 (vigor 1900-01-01), reading A: the last payment
(support amount) is at least 20 % of total eligible expenditure. -/
def lastInstalmentOkA (lastPayment totalEligible : Cents) : Bool :=
  decide (lastPayment * 100000 ≥ totalEligible * 20000)

/-- Source: Portaria 829/2010 [anexo] art. 19 n.º 5 (vigor 1900-01-01), reading B: the eligible
expenditure covered by the last request is at least 20 % of total eligible expenditure. -/
def lastInstalmentOkB (lastExpenditure totalEligible : Cents) : Bool :=
  decide (lastExpenditure * 100000 ≥ totalEligible * 20000)

/-- Under reading A, with support rate `r` (milli-percent) below 20 %, no last payment that does not
exceed the total support `E·r` can satisfy the rule (for positive eligible expenditure). -/
theorem readingA_unsatisfiable (E last : Cents) (r : Rate) (hE : 0 < E) (hr : r < 20000)
    (hlast : last * 100000 ≤ E * r) : lastInstalmentOkA last E = false := by
  simp only [lastInstalmentOkA, decide_eq_false_iff_not]
  intro h
  unfold Cents Rate at *
  have : E * r < E * 20000 := Int.mul_lt_mul_of_pos_left hr hE
  omega

/-! ## Art. 20 — analysis of payment requests -/

/-- Source: Portaria 829/2010 [anexo] art. 20 n.º 1 (vigor 2011-06-10). Payment requests are sent at
most three months after the end of the contractual period for carrying out the operation. -/
def requestDeadline (contractualEnd : Date) : Date := addMonths contractualEnd 3

/-- Source: Portaria 829/2010 [anexo] art. 20 n.ºs 1–2 (vigor 2011-06-10). The request may be refused
if sent late or if requested complementary elements were not delivered or answered. -/
def mayRefuseRequest (contractualEnd sent : Date) (elementsRequested elementsDelivered : Bool) : Bool :=
  decide ((requestDeadline contractualEnd).toDays < sent.toDays) ||
  (elementsRequested && !elementsDelivered)

/-! ## Art. 21 — payment -/

/-- Source: Portaria 829/2010 [anexo] art. 21 n.º 1 (vigor 1900-01-01). IFAP pays within 10 working
days of the expenditure authorisation, by transfer to the account of art. 9 j). -/
def paymentDeadline (C : Cal) (authorised : Nat) : Nat := wEnd C authorised 10

/-- Source: Portaria 829/2010 [anexo] art. 21 n.º 2 (vigor 1900-01-01). When the final eligible
investment is lower than approved, the support is reduced proportionally (floor). -/
def adjustedSupport (support approvedInv finalInv : Nat) : Nat :=
  if finalInv < approvedInv then support * finalInv / approvedInv else support

theorem adjusted_le_approved (s a f : Nat) : adjustedSupport s a f ≤ s := by
  unfold adjustedSupport
  split
  · rename_i h
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm a s]
    exact Nat.mul_le_mul_left s (Nat.le_of_lt h)
  · exact Nat.le_refl _

theorem adjusted_full (s a : Nat) : adjustedSupport s a a = s := by
  simp [adjustedSupport]

theorem adjusted_mono (s a : Nat) {f f' : Nat} (h : f ≤ f') :
    adjustedSupport s a f ≤ adjustedSupport s a f' := by
  unfold adjustedSupport
  by_cases h1 : f' < a
  · have h2 : f < a := by omega
    simp only [h1, h2, if_true]
    exact Nat.div_le_div_right (Nat.mul_le_mul_left s h)
  · simp only [h1, if_false]
    by_cases h2 : f < a
    · have := adjusted_le_approved s a f
      simpa [adjustedSupport, h2] using this
    · simp [h2]

/-! ## Art. 22 — control -/

/-- Source: Portaria 829/2010 [anexo] art. 22 n.ºs 1–2 (vigor 2011-06-10). Control actions are possible
from the contract date (no prior notice needed); the beneficiary comments on the visit report within
10 working days of notification. -/
def controlPossible (contractSigned day : Nat) : Bool := contractSigned ≤ day
def commentDeadline (C : Cal) (notified : Nat) : Nat := wEnd C notified 10

/-! ## Cross-article bound (art. 16) -/

/-- If IFAP sends on its last day and the beneficiary receives it the same day, the signed contract is
due exactly 30 working days after notification; any earlier sending only brings it forward. -/
theorem contract_return_bound (C : Cal) (notified received : Nat)
    (h : received ≤ addC C.biz notified 10) :
    returnDeadline C received ≤ wEnd C notified 30 := by
  simp only [returnDeadline, wEnd, cpaEnd, Bool.false_eq_true, if_false]
  apply roll_mono
  have h1 := addC_mono_s C.biz h 20
  rw [← addC_add] at h1
  exact h1

end Law.Acts.Portaria_829_2010.P007
