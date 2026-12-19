import Law.Common

/-!
# DL 201/2015 (pagamentos, restituições e cobrança nos serviços de registo) — batch 007: arts. 4, 7, 8, 9, 10, 11,
12, 13, 14, 15, 20

Formalized:
* art. 4: admissible means of payment (electronic means, cash, IRN credit notes, certified/bank cheque, uncertified
  cheque for public entities, credit card, transfer), the 2 000 € ceiling for non-electronic/non-cheque means, the
  Portuguese-account condition for cheques, the IRN deliberation required for credit notes and credit cards, and the
  moment a payment by reference counts as made.
* art. 7: which receipt is issued (electronic/paper from the applications; approved model as fallback), the
  five-year minimum retention of duplicates, and the receipt in the name of the represented person.
* art. 8: complaint against the account (5 working days from knowledge; 3 working days to decide; notification only
  when rejected).
* art. 9: hierarchical appeal / judicial challenge (15 working days from knowledge, or from notification of the
  rejection of a prior complaint), and the preclusion of the appeal by the judicial challenge.
* art. 10: conservador's 5-working-day decision to uphold or repair; 2 working days to forward if upheld.
* art. 11: 30-working-day decision, the 20-working-day consultative opinion included in it, 1 working day to comply
  if granted, judicial challenge still open if dismissed.
* art. 12: refund by bank transfer (30 working days) or crossed cheque (60 working days), when transfer is
  mandatory, the 5-working-day IBAN fallback, cheque validity (last day of the second following month), and the
  3-year window to claim after an expired cheque.
* art. 13: no refund at or below 5 € (25 € abroad), the amount becoming emolument revenue; direct refunds by the
  registry service only in the cases of n.º 4 a) or b).
* art. 14: 5 working days to pay a shortfall; access codes withheld until full payment.
* art. 15: 5-working-day payment notice before enforcement, set-off bar on refunds to debtors (unless a complaint or
  challenge is pending), no collection at or below 5 €.
* art. 20: 70 % / 30 % revenue split IRN / IGFEJ and the items to which it extends (6-month and 3-year windows).

Modelling choices and readings:
* Periods in "dias úteis" are counted on an abstract working-day index (a `Nat`): day `t + n` is the n-th
  working day after `t`. The calendar of holidays is outside the text. Deadlines are inclusive.
* "Meses"/"anos" (art. 12 n.º 6 and n.º 7, art. 20 n.º 2 b), c)) use `Date`; months and years are compared by the
  calendar (a deadline of `k` months from `d` ends on the same day number `k` months later, clamped to the month end).
* Money in `Cents`; "superiores a 2000" is strict, "iguais ou superiores a 100" and "igual ou inferior a 5/25" are
  inclusive as written.
* art. 4 n.º 3: "meios eletrónicos disponíveis" is read to include credit card and bank transfer when these are
  admitted under n.º 7-9 (they are electronic). Cash and credit notes are excluded above 2 000 €.
* art. 4 n.º 4 vs n.º 3: whether the public-entity permission to pay by uncertified cheque also applies above
  2 000 € is not said. Two readings are modelled (`Art4Reading.strict`: n.º 3 prevails; `.publicExempt`: n.º 4
  is a special rule that prevails); `art4_readings_differ` gives the exact cases (public payer, uncertified cheque,
  amount > 2 000 €). Noted, not a finding: both readings are coherent.
* art. 4 n.º 2 says payment by credit notes "é ainda admitido", while n.º 7 makes it depend on an IRN deliberation.
  n.º 7 is read as the special condition (`creditNoteNeedsDeliberation`); the tension is a drafting point, noted.
* art. 11 n.º 5 gives the right to challenge judicially after a dismissed appeal but no period of its own. The only
  periods in this act (art. 9 n.º 1/2) run from knowledge of the account or from rejection of a prior complaint.
  `art11_window_may_close_before_decision`: with every body acting within its own deadline, the decision can be
  notified after the art. 9 window has closed. Not claimed as a finding: art. 9 n.º 1 sends the challenge to the
  tax court, and the general tax procedure (not read here) may supply a period counted from the decision.
* art. 12 n.º 2 calls transfer "obrigatório", yet n.º 5 falls back to cheque if the IBAN is not supplied within 5
  working days; the obligation is read as defeasible by n.º 5 (`refundMode`).
* art. 12 n.º 7 and art. 20 n.º 2 c) both use three years from the refund order: unclaimed refunds become shared
  revenue exactly when the claim window closes (`art12_art20_windows_agree`).
* art. 13 n.º 3 and art. 15 n.º 8 use the same 5 € floor in both directions (`refund_and_collection_floor_symmetric`).
* art. 15 n.º 8 "apurada a título de crédito importância inferior ou igual a 5 €" is read as: the amount the service
  is owed on the account is at most 5 €.

Left out: the "designadamente" lists of electronic means (all treated alike), the form of notifications (art. 8 n.º 4,
art. 15 n.º 2-3: portaria), data collection (art. 12 n.º 8-9), the internal responsibility rule of art. 13 n.º 2, the
certificate contents of art. 15 n.º 4-5, the IRN deliberation on enforcement thresholds (art. 15 n.º 7, a parameter
not fixed in the text), and the revision of the art. 20 percentages by agreement (n.º 4: modelled as parameters).

Findings: none.
-/

namespace Law.Acts.DL_201_2015.P007

open Law


/-! ## art. 4 — means of payment -/

inductive PayMethod where
  | electronic          -- TPA / reference (n.º 1)
  | cash                -- numerário (n.º 2)
  | creditNote          -- notas de crédito sobre o IRN (n.º 2, n.º 7)
  | certifiedCheque     -- cheque visado ou bancário (n.º 2)
  | uncertifiedCheque   -- cheque não visado (n.º 4)
  | creditCard          -- cartão de crédito (n.º 7)
  | transfer            -- transferência bancária (n.º 8, n.º 9)
  deriving DecidableEq, Repr

/-- Context of a payment to a registry service. -/
structure Payment where
  amount : Cents
  method : PayMethod
  /-- n.º 4: State, Regions, local authorities, autonomous funds/services, public business sector, other public
  legal persons. -/
  publicPayer : Bool
  /-- n.º 2: the cheque is from an entity with representation in Portugal. -/
  chequeIssuerInPT : Bool
  /-- n.º 5: the cheque is drawn on an account domiciled in Portugal. -/
  chequeAccountInPT : Bool
  /-- n.º 7: IRN deliberation admitting credit notes and credit cards, published in the 2.ª série. -/
  irnDeliberation : Bool
  /-- n.º 8: a protocol with the IRN establishes transfer (or other means). -/
  transferProtocol : Bool
  /-- n.º 9: IRN deliberation allocating bank accounts to transfer payments of complementos de preparo. -/
  transferAccountsAllocated : Bool
  /-- n.º 9: the payment is of a complemento de preparo for an online service lacking a reference. -/
  isComplementoPreparo : Bool

/-- Source: DL 201/2015 [corpo] art. 4 n.º 7 (vigor 2025-03-11). Credit notes require the IRN deliberation (read as
qualifying n.º 2). -/
def creditNoteNeedsDeliberation : Bool := true

/-- Electronic means for the purpose of n.º 3 (credit card and transfer included). -/
def PayMethod.isElectronic : PayMethod → Bool
  | .electronic | .creditCard | .transfer => true
  | _ => false

def PayMethod.isCheque : PayMethod → Bool
  | .certifiedCheque | .uncertifiedCheque => true
  | _ => false

/-- How n.º 3 and n.º 4 interact above 2 000 €. -/
inductive Art4Reading where
  | strict        -- n.º 3 prevails: above 2 000 € only electronic or certified/bank cheque
  | publicExempt  -- n.º 4 prevails for public payers
  deriving DecidableEq, Repr

/-- Source: DL 201/2015 [corpo] art. 4 n.º 3 (vigor 2025-03-11). Ceiling above which only electronic means or a
certified/bank cheque may be used: 2 000 €. -/
def nonElectronicCeiling : Cents := 200000

/-- Source: DL 201/2015 [corpo] art. 4 n.º 1, 2, 4, 5, 7, 8, 9 (vigor 2025-03-11). The method is admitted at all,
regardless of amount. -/
def methodAdmitted (p : Payment) : Bool :=
  match p.method with
  | .electronic => true
  | .cash => true
  | .creditNote => !creditNoteNeedsDeliberation || p.irnDeliberation
  | .certifiedCheque => p.chequeIssuerInPT && p.chequeAccountInPT
  | .uncertifiedCheque => p.publicPayer && p.chequeAccountInPT
  | .creditCard => p.irnDeliberation
  | .transfer => p.transferProtocol || (p.transferAccountsAllocated && p.isComplementoPreparo)

/-- Source: DL 201/2015 [corpo] art. 4 n.º 3 (vigor 2025-03-11). Above 2 000 € payment must be by electronic means
or certified/bank cheque (with the n.º 4 interaction given by the reading). -/
def amountRuleOk (r : Art4Reading) (p : Payment) : Bool :=
  if p.amount > nonElectronicCeiling then
    match p.method with
    | .electronic | .creditCard | .transfer | .certifiedCheque => true
    | .uncertifiedCheque =>
      (match r with
       | .publicExempt => p.publicPayer
       | .strict => false)
    | .cash | .creditNote => false
  else true

/-- Source: DL 201/2015 [corpo] art. 4 n.º 1-9 (vigor 2025-03-11). A payment is admissible. -/
def paymentAdmissible (r : Art4Reading) (p : Payment) : Bool :=
  methodAdmitted p && amountRuleOk r p

/-- Source: DL 201/2015 [corpo] art. 4 n.º 6 (vigor 2025-03-11). A payment by electronic reference counts as made
when the registry systems receive the interbank communication (not when the payer orders it). -/
def referencePaymentMoment (_orderedAt receivedAt : Nat) : Nat := receivedAt

/-- Cash and credit notes are never admissible above 2 000 €, under either reading. -/
theorem cash_or_creditNote_over_ceiling_inadmissible (r : Art4Reading) (p : Payment)
    (h : p.amount > nonElectronicCeiling) (hm : p.method = .cash ∨ p.method = .creditNote) :
    paymentAdmissible r p = false := by
  rcases hm with hm | hm <;>
    simp [paymentAdmissible, amountRuleOk, h, hm]

/-- The two readings of n.º 3/n.º 4 differ exactly for a public payer using an uncertified cheque above 2 000 €. -/
theorem art4_readings_differ (p : Payment) :
    paymentAdmissible .strict p ≠ paymentAdmissible .publicExempt p ↔
      (methodAdmitted p = true ∧ p.amount > nonElectronicCeiling ∧
        p.method = .uncertifiedCheque ∧ p.publicPayer = true) := by
  unfold paymentAdmissible amountRuleOk
  cases hm : methodAdmitted p <;> cases hp : p.publicPayer <;> cases hmeth : p.method <;>
    by_cases ha : p.amount > nonElectronicCeiling <;>
    simp_all

/-- A cheque on a foreign account is never admissible (n.º 5), whoever pays. -/
theorem foreign_account_cheque_inadmissible (r : Art4Reading) (p : Payment)
    (hc : p.method.isCheque = true) (ha : p.chequeAccountInPT = false) :
    paymentAdmissible r p = false := by
  cases hm : p.method <;> simp_all [PayMethod.isCheque, paymentAdmissible, methodAdmitted]

/-! ## art. 7 — receipts -/

inductive ReceiptKind where
  | application   -- generated by the applications, electronic or paper (n.º 1)
  | approvedModel -- IRN-approved model with itemisation (n.º 2)
  deriving DecidableEq, Repr

/-- Source: DL 201/2015 [corpo] art. 7 n.º 1, n.º 2 (vigor 1900-01-01). Application receipt; approved-model receipt
when that is not possible. -/
def receiptKind (applicationPossible : Bool) : ReceiptKind :=
  if applicationPossible then .application else .approvedModel

/-- Source: DL 201/2015 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Duplicates of approved-model receipts must be kept
at least five years: they may be discarded only once five full years have passed since issue. -/
def duplicateMayBeDiscarded (k : ReceiptKind) (issued now : Date) : Bool :=
  match k with
  | .approvedModel => decide (Date.mk (issued.y + 5) issued.m issued.d ≤ now)
  | .application => true  -- n.º 3 covers only the receipts of n.º 2

/-- Source: DL 201/2015 [corpo] art. 7 n.º 4 (vigor 1900-01-01). The receipt is in the represented person's name
when the presenter acts as representative and asks for it. -/
def receiptInRepresentedName (actsAsRepresentative requested : Bool) : Bool :=
  actsAsRepresentative && requested

/-! ## arts. 8-11 — complaint, appeal, challenge -/

/-- Source: DL 201/2015 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Complaint against the account: 5 working days. -/
def complaintPeriod : Nat := 5

/-- Source: DL 201/2015 [corpo] art. 8 n.º 1 (vigor 1900-01-01). A complaint (oral or written) against an error in
the account is timely if filed within 5 working days of knowledge of the account. -/
def complaintTimely (knowledge filed : Nat) : Bool :=
  knowledge ≤ filed && filed ≤ knowledge + complaintPeriod

/-- Source: DL 201/2015 [corpo] art. 8 n.º 3 (vigor 1900-01-01). The service decides within 3 working days and
notifies the complainant only if it rejects. -/
def complaintDecisionDeadline (filed : Nat) : Nat := filed + 3

/-- Source: DL 201/2015 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Notification of the decision is due only on
rejection. -/
def complaintNotificationDue (rejected : Bool) : Bool := rejected

/-- Source: DL 201/2015 [corpo] art. 9 n.º 1, n.º 2 (vigor 1900-01-01). Last working day to appeal hierarchically or
challenge judicially: 15 working days from knowledge of the account, or from notification of the rejection of a prior
complaint. -/
def challengeDeadline (knowledge : Nat) (complaintRejectionNotified : Option Nat) : Nat :=
  match complaintRejectionNotified with
  | some n => n + 15
  | none => knowledge + 15

/-- Source: DL 201/2015 [corpo] art. 9 n.º 1, n.º 2 (vigor 1900-01-01). The appeal or challenge is timely. -/
def challengeTimely (knowledge : Nat) (rej : Option Nat) (filed : Nat) : Bool :=
  filed ≤ challengeDeadline knowledge rej

/-- State of the remedies against an account. -/
structure Remedies where
  appealPending : Bool
  appealAvailable : Bool
  judicialPending : Bool
  deriving DecidableEq, Repr

/-- Source: DL 201/2015 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Filing the judicial challenge extinguishes the right
of hierarchical appeal and counts as withdrawal of a pending appeal. -/
def fileJudicial (_s : Remedies) : Remedies :=
  { appealPending := false, appealAvailable := false, judicialPending := true }

theorem fileJudicial_no_appeal (s : Remedies) :
    (fileJudicial s).appealPending = false ∧ (fileJudicial s).appealAvailable = false := ⟨rfl, rfl⟩

/-- Source: DL 201/2015 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The conservador decides within 5 working days to
uphold or repair the account. -/
def conservadorDeadline (filed : Nat) : Nat := filed + 5

/-- Source: DL 201/2015 [corpo] art. 10 n.º 2 (vigor 1900-01-01). If upheld, the file is forwarded within 2 working
days; if repaired, nothing is forwarded. -/
def forwardDeadline (upheld : Bool) (conservadorDecision : Nat) : Option Nat :=
  if upheld then some (conservadorDecision + 2) else none

/-- Source: DL 201/2015 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The IRN board decides the hierarchical appeal
within 30 working days (counted from receipt of the file). -/
def appealDecisionDeadline (received : Nat) : Nat := received + 30

/-- Source: DL 201/2015 [corpo] art. 11 n.º 2 (vigor 1900-01-01). The consultative council's opinion, if asked,
is due within at most 20 working days and is included in the 30. -/
def consultiveOpinionDeadline (received : Nat) : Nat := received + 20

theorem consultive_within_decision (r : Nat) :
    consultiveOpinionDeadline r ≤ appealDecisionDeadline r := by
  show r + 20 ≤ r + 30
  omega

/-- Source: DL 201/2015 [corpo] art. 11 n.º 4 (vigor 1900-01-01). A granted appeal is complied with within one
working day (subject to art. 12 n.º 1 and 4 for refunds). -/
def complianceDeadline (notified : Nat) : Nat := notified + 1

/-- Source: DL 201/2015 [corpo] art. 11 n.º 5 (vigor 1900-01-01). After a dismissed appeal a judicial challenge
is still available (no period stated in this act). -/
def judicialAfterDismissal (dismissed : Bool) : Bool := dismissed

/-- With the account known on day `k`, the appeal filed the same day, and the conservador, the forwarding and the
board each using their full periods, the board's decision falls after the art. 9 window. -/
theorem art11_window_may_close_before_decision (k : Nat) :
    let filed := k
    let cons := conservadorDeadline filed
    match forwardDeadline true cons with
    | some fwd => appealDecisionDeadline fwd > challengeDeadline k none
    | none => False := by
  show k + 5 + 2 + 30 > k + 15
  omega

/-! ## arts. 12-13 — refunds -/

/-- Source: DL 201/2015 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Threshold at or above which transfer is mandatory:
100 €. -/
def transferThreshold : Cents := 10000

/-- Source: DL 201/2015 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Transfer is mandatory for a legal person, an
electronic request, or an amount of at least 100 €. -/
def transferMandatory (legalPerson electronicRequest : Bool) (amount : Cents) : Bool :=
  legalPerson || electronicRequest || decide (amount ≥ transferThreshold)

inductive RefundMode where
  | none          -- art. 13 n.º 3: no refund; becomes emolument revenue
  | transfer      -- art. 12 n.º 1: 30 working days
  | crossedCheque -- art. 12 n.º 4: 60 working days, by post
  deriving DecidableEq, Repr

/-- Source: DL 201/2015 [corpo] art. 13 n.º 3 (vigor 1900-01-01). No refund at or below 5 €, or 25 € when the refund
goes abroad. -/
def refundBelowFloor (amount : Cents) (abroad : Bool) : Bool :=
  if abroad then decide (amount ≤ 2500) else decide (amount ≤ 500)

/-- Inputs of a refund. -/
structure Refund where
  amount : Cents
  abroad : Bool
  legalPerson : Bool
  electronicRequest : Bool
  /-- IBAN and SWIFT/BIC supplied (with the request, or within 5 working days of the notification). -/
  ibanSupplied : Bool

/-- Source: DL 201/2015 [corpo] art. 12 n.º 1, n.º 2, n.º 4, n.º 5 (vigor 1900-01-01). Mode of the refund: transfer
when the IBAN/BIC is (timely) supplied; otherwise crossed cheque (n.º 4, and n.º 5 fallback even where transfer was
mandatory). Combined with art. 13 n.º 3. -/
def refundMode (r : Refund) : RefundMode :=
  if refundBelowFloor r.amount r.abroad then .none
  else if r.ibanSupplied then .transfer
  else .crossedCheque

/-- Source: DL 201/2015 [corpo] art. 12 n.º 5 (vigor 1900-01-01). The IBAN may be supplied up to 5 working days after
the service's notification. -/
def ibanTimely (notified supplied : Nat) : Bool := supplied ≤ notified + 5

/-- Source: DL 201/2015 [corpo] art. 12 n.º 1, n.º 4 (vigor 1900-01-01). Last working day for the refund, counted from
the refund order. -/
def refundDeadline (m : RefundMode) (order : Nat) : Option Nat :=
  match m with
  | .none => none
  | .transfer => some (order + 30)
  | .crossedCheque => some (order + 60)

/-- Last day of the month `k` months after `(y, m)`. -/
def lastDayOfMonthAfter (y m k : Nat) : Date :=
  let idx := (m - 1) + k
  let y' := y + idx / 12
  let m' := idx % 12 + 1
  ⟨y', m', Date.daysInMonth y' m'⟩

/-- Source: DL 201/2015 [corpo] art. 12 n.º 6 (vigor 1900-01-01). A refund cheque must be presented by the last day of
the second month after the month of issue; otherwise it lapses in favour of the IRN. -/
def chequeValidUntil (issued : Date) : Date := lastDayOfMonthAfter issued.y issued.m 2

def chequeValid (issued presented : Date) : Bool := decide (presented ≤ chequeValidUntil issued)

/-- Source: DL 201/2015 [corpo] art. 12 n.º 7 (vigor 1900-01-01). After the cheque lapses, the interested party may
claim the refund (giving IBAN/BIC) within three years of the refund order. -/
def lapsedChequeClaimTimely (order claim : Date) : Bool :=
  decide (claim ≤ Date.mk (order.y + 3) order.m order.d)

/-- Source: DL 201/2015 [corpo] art. 13 n.º 4 (vigor 1900-01-01). Refunds may be processed directly by the registry
service only for the Citizen Card / electronic passport, or for errors attributable to the service. -/
def directRefundAllowed (cartaoOuPassaporte serviceError : Bool) : Bool :=
  cartaoOuPassaporte || serviceError

example : chequeValidUntil ⟨2025, 11, 14⟩ = ⟨2026, 1, 31⟩ := by decide
example : chequeValidUntil ⟨2023, 12, 1⟩ = ⟨2024, 2, 29⟩ := by decide

/-- Between 5 € and 25 € the outcome depends only on destination: a domestic refund is made, a refund abroad is not. -/
theorem abroad_gap (a : Cents) (h1 : 500 < a) (h2 : a ≤ 2500) :
    refundBelowFloor a false = false ∧ refundBelowFloor a true = true := by
  simp only [Cents] at *
  refine ⟨?_, ?_⟩
  · simp only [refundBelowFloor]; exact decide_eq_false (Int.not_le.mpr h1)
  · simp only [refundBelowFloor]; exact decide_eq_true h2

/-- A refund of at least 100 € (domestic or abroad) is never below the floor; transfer is then mandatory, yet a
missing IBAN still yields a cheque (n.º 5). -/
theorem mandatory_transfer_defeasible (r : Refund) (ha : r.amount ≥ transferThreshold)
    (hi : r.ibanSupplied = false) :
    transferMandatory r.legalPerson r.electronicRequest r.amount = true ∧ refundMode r = .crossedCheque := by
  unfold transferThreshold at ha
  refine ⟨by simp [transferMandatory, transferThreshold]; exact Or.inr ha, ?_⟩
  have h25 : (2500 : Int) < r.amount := Int.lt_of_lt_of_le (by decide) ha
  have h5 : (500 : Int) < r.amount := Int.lt_of_lt_of_le (by decide) ha
  have : refundBelowFloor r.amount r.abroad = false := by
    cases r.abroad
    · exact decide_eq_false (Int.not_le.mpr h5)
    · exact decide_eq_false (Int.not_le.mpr h25)
  simp [refundMode, this, hi]

/-! ## arts. 14-15 — shortfall and enforcement -/

/-- Source: DL 201/2015 [corpo] art. 14 n.º 1 (vigor 1900-01-01). The missing amounts must be paid within 5 working
days of the written communication. -/
def shortfallDeadline (communicated : Nat) : Nat := communicated + 5

/-- Source: DL 201/2015 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Access codes to free certificates/documents are
released only when the request is fully paid. -/
def accessCodesReleased (due paid : Cents) : Bool := decide (paid ≥ due)

/-- Source: DL 201/2015 [corpo] art. 15 n.º 8 (vigor 1900-01-01). No collection when the amount owed on the account
is at most 5 €. -/
def collectionFloor : Cents := 500

/-- Source: DL 201/2015 [corpo] art. 15 n.º 1, n.º 4, n.º 8 (vigor 1900-01-01). Enforcement may be started
(certificate issued) when the debt exceeds 5 €, the debtor was notified, and 5 working days passed unpaid. -/
def enforcementMayStart (owed : Cents) (notified today : Nat) (paid : Bool) : Bool :=
  decide (owed > collectionFloor) && decide (today > notified + 5) && !paid

/-- Source: DL 201/2015 [corpo] art. 15 n.º 6 (vigor 1900-01-01). Once the technical conditions exist, no refund is
made to a debtor of the registry services, unless a complaint or challenge is pending. -/
def refundBlockedByDebt (techReady hasDebt complaintPending : Bool) : Bool :=
  techReady && hasDebt && !complaintPending

/-- The 5 € floor is the same for refunds (domestic) and collection: neither side moves at or below 5 €. -/
theorem refund_and_collection_floor_symmetric (a : Cents) :
    refundBelowFloor a false = decide (a ≤ collectionFloor) := by
  simp [refundBelowFloor, collectionFloor]

/-! ## art. 20 — revenue split -/

/-- Source: DL 201/2015 [corpo] art. 20 n.º 1 (vigor 1900-01-01). IRN share of emolument revenue: 70 %. -/
def irnShare : Rate := 70000

/-- Source: DL 201/2015 [corpo] art. 20 n.º 1 (vigor 1900-01-01). IGFEJ share of emolument revenue: 30 %. -/
def igfejShare : Rate := 30000

/-- Source: DL 201/2015 [corpo] art. 20 n.º 1, n.º 4 (vigor 1900-01-01). Split of revenue (exact, 10⁻⁵ cent) with
shares that may be revised by agreement for the following year. -/
def split (revenue : Cents) (irn igfej : Rate) : Int × Int := (scaled revenue irn, scaled revenue igfej)

theorem split_exhaustive (x : Cents) :
    (split x irnShare igfejShare).1 + (split x irnShare igfejShare).2 = x * 100000 := by
  simp [split, scaled, irnShare, igfejShare]; omega

/-- Source: DL 201/2015 [corpo] art. 20 n.º 2 b) (vigor 1900-01-01). Deposits for requests not made/completed within
six months become shared revenue if no refund is requested within the same six months. -/
def depositBecomesRevenue (deposited asOf : Date) (completed refundRequested : Bool) : Bool :=
  let m := deposited.m + 6
  let lim : Date := if m > 12 then ⟨deposited.y + 1, m - 12, deposited.d⟩ else ⟨deposited.y, m, deposited.d⟩
  !completed && !refundRequested && decide (lim < asOf)

/-- Source: DL 201/2015 [corpo] art. 20 n.º 2 c) (vigor 1900-01-01). Unclaimed refunds become shared revenue if no
reimbursement is requested within three years of the refund order. -/
def unclaimedRefundBecomesRevenue (order asOf : Date) (requested : Bool) : Bool :=
  !requested && decide (Date.mk (order.y + 3) order.m order.d < asOf)

/-- art. 12 n.º 7 and art. 20 n.º 2 c): the unclaimed refund becomes shared revenue exactly when the claim window
after a lapsed cheque has closed. -/
theorem art12_art20_windows_agree (order asOf : Date) :
    unclaimedRefundBecomesRevenue order asOf false = !lapsedChequeClaimTimely order asOf := by
  simp only [unclaimedRefundBecomesRevenue, lapsedChequeClaimTimely, LT.lt, LE.le, Bool.not_false,
    Bool.true_and]
  cases h : decide ((Date.mk (order.y + 3) order.m order.d).key < asOf.key) <;>
    cases h' : decide (asOf.key ≤ (Date.mk (order.y + 3) order.m order.d).key) <;> simp_all <;> omega

end Law.Acts.DL_201_2015.P007
