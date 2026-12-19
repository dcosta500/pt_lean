import Law.Common

/-!
# DL 492/1988 (payment and refund of income taxes) — batch 007: arts. 8, 10, 11, 12, 16, 17, 20, 22, 24, 27

Formalized (all ten articles; nothing is triaged):
* art. 8: requirements for cheques paid at the tesourarias da Fazenda Pública (crossed, to the order of the treasurer,
  «pagamento de impostos», NIF/NIPC and document number on the back), the issue-date window (delivery day or one of
  the two previous days) and the default issue date when it is omitted.
* art. 10: cheques returned for lack of funds: next-day remittance, the 5-working-day regularization period, the 10 %
  regularization charge with floor 5000$00 and cap 1000000$00, the credit institution's liability when it erred (15
  days after notification, else coercive collection), the duty to report to court, the definition of a no-funds cheque.
* art. 11: cheques returned for missing requirements: the same procedure, 10 % charge with floor 5000$00 and cap
  500000$00, bank liability on error.
* art. 12: payments at the CTT: cheque payee (CTT, possibly «não à ordem»), the same date window but rejection is
  only permitted, default date, extension of arts. 10/11 and assignment-of-credit treatment of «não à ordem» cheques.
* art. 16: crediting/deposit deadlines (next day; 4th day of the 2nd week after the payment week, net of returned
  cheques; next working day).
* art. 17: presentation for clearing within three working days (save force majeure), bank liability for certified
  cheques, next-day communication of returns, five-year archiving, report to Banco de Portugal.
* art. 20: set-off of a refund against IRS/IRC debts under coercive collection or instalments, the 30-day count, the
  remainder, immediate refund when the debts were meanwhile paid, no interest in those cases.
* art. 22: 60-day validity of refund cheques and postal orders.
* art. 24: five-year window (from the liquidation) to ask for a lapsed refund, 90-day processing, no interest.
* art. 27: transfer of funds on days 2 and 16 (or next working day), next-working-day transfer from tesourarias,
  15 days for derramas, two working days for the contribuição autárquica charges.

Modelling choices and readings:
* Amounts are in centavos of escudo (5000$00 = `500000`), as the DB text still states them in escudos; rates in
  milli-percent (10 % = `10000`). The regularization charge is kept exact in units of 10⁻⁵ centavo (`Law.scaled`);
  the statute does not round.
* "dia(s) útil(eis)" uses an input calendar `isWD : Date → Bool` (the DB has no holiday calendar); where a count of
  working days elapsed is enough it is an input `Nat`. Plain "dias" are calendar days. Weeks start on Monday
  (art. 16 n.º 2: "4.º dia da 2.ª semana posterior" is read as the Thursday of the second week after the payment week).
* art. 8 n.º 2: the date is acceptable iff `delivery - 2 ≤ issue ≤ delivery`; post-dated cheques are refused.
  art. 12 n.º 2 says "podendo ser rejeitados": at the CTT rejection is a permission, at the tesourarias ("não será
  aceite") a duty (`art8_vs_art12_modality`).
* art. 10 n.º 4 / art. 11 n.º 3: on a bank error the bank, not the drawer, owes the regularization charge.
* art. 11 n.º 1 applies "o disposto no artigo anterior" (whose n.º 3 caps at 1000000$00), but n.º 2 sets its own cap
  500000$00; read as lex specialis. Literally, "outras [condições] que impeçam a cobrança" also covers lack of funds;
  art. 10 n.º 6 defines that case specially, so art. 10 is read as governing it. The two charges differ exactly for
  cheques above 5000000$00 (`art10_art11_differ_iff`). Note, not a finding.
* art. 20: "acrescidos legais" are folded into the counted debt (an input). The set-off is `min refund debt`.
* art. 24: "decorrido o prazo de validade" is read as: the request is possible from the day after the 60-day validity
  ends, and up to five years after the liquidation (inclusive). If the cheque is issued late (within 60 days of the
  five-year limit) the window is empty (`art24_window_can_be_empty`); this is an edge case of a late issue, noted.

Findings: none.

Left out: art. 12 n.º 7 (exclusion of DL 454/91 art. 11 n.º 1 c)) is a pure cross-reference and is not expanded;
art. 27 n.º 2, 5, 6 (transfers "tendo em conta" art. 25 / "nos termos da legislação em vigor") have no decidable
content; art. 17 n.º 6 second part (list of taxpayers after the director-general's order) is discretionary.
-/

namespace Law.Acts.DL_492_1988.P007

open Law

/-! ## Working-day helpers -/

/-- First working day on or after `t`, searching at most `fuel` days ahead. -/
def firstWorkingFrom (isWD : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => if isWD t then t else firstWorkingFrom isWD (t.addDays 1) n

/-- The working day following `t` ("dia útil seguinte"). -/
def nextWorkingDay (isWD : Date → Bool) (t : Date) : Date := firstWorkingFrom isWD (t.addDays 1) 31

/-! ## Art. 8 — cheques at the tesourarias -/

inductive PayerKind | individual | company deriving DecidableEq, Repr
inductive TaxId | nif | nipc deriving DecidableEq, Repr
inductive DocKind | guiaOrNota | coerciveDebt deriving DecidableEq, Repr
inductive RefNumber | paymentDoc | liquidationInCertificate deriving DecidableEq, Repr

/-- Tax identifier required on the back: NIF for individuals, NIPC for companies. -/
def requiredTaxId : PayerKind → TaxId
  | .individual => .nif
  | .company => .nipc

/-- Reference number required on the back: payment-document number for guias/notas de cobrança, liquidation number
in the certificate for debts under coercive collection. -/
def requiredRef : DocKind → RefNumber
  | .guiaOrNota => .paymentDoc
  | .coerciveDebt => .liquidationInCertificate

structure TesourariaCheque where
  crossed : Bool
  toOrderOfTreasurer : Bool
  saysPagamentoImpostos : Bool
  backTaxId : Option TaxId
  backRef : Option RefNumber
  issue : Option Date
  deriving Repr

/-- Effective issue date: when omitted, the day of presentation (the treasurer writes it in).
Source: DL 492/1988 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Omitted issue date = day of presentation. -/
def effectiveIssue (c : TesourariaCheque) (presented : Date) : Date := c.issue.getD presented

/-- Issue date must be the delivery day or one of the two previous days.
Source: DL 492/1988 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Issue-date window [delivery - 2, delivery]. -/
def dateWindowOk (issue delivery : Date) : Bool :=
  decide (issue.toDays ≤ delivery.toDays) && decide (delivery.toDays ≤ issue.toDays + 2)

/-- Whether a tesouraria may accept the cheque (otherwise it must refuse it).
Source: DL 492/1988 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Crossed, to the treasurer, «pagamento de impostos», NIF/NIPC and document number on the back. -/
def art8Acceptable (c : TesourariaCheque) (payer : PayerKind) (doc : DocKind) (delivery : Date) : Bool :=
  c.crossed && c.toOrderOfTreasurer && c.saysPagamentoImpostos
    && c.backTaxId == some (requiredTaxId payer) && c.backRef == some (requiredRef doc)
    && dateWindowOk (effectiveIssue c delivery) delivery

/-- An omitted issue date never makes the cheque fail the date requirement. -/
theorem art8_omitted_date_ok (c : TesourariaCheque) (d : Date) (h : c.issue = none) :
    dateWindowOk (effectiveIssue c d) d = true := by
  simp [dateWindowOk, effectiveIssue, h]

/-- A post-dated cheque is always refused. -/
theorem art8_postdated_refused (c : TesourariaCheque) (p : PayerKind) (k : DocKind) (d i : Date)
    (hi : c.issue = some i) (hpost : d.toDays < i.toDays) : art8Acceptable c p k d = false := by
  simp [art8Acceptable, dateWindowOk, effectiveIssue, hi]
  intros; omega

/-- A cheque dated three or more days before delivery is refused. -/
theorem art8_stale_refused (c : TesourariaCheque) (p : PayerKind) (k : DocKind) (d i : Date)
    (hi : c.issue = some i) (hold : i.toDays + 3 ≤ d.toDays) : art8Acceptable c p k d = false := by
  simp [art8Acceptable, dateWindowOk, effectiveIssue, hi]
  intros; omega

/-- A company paying with its NIF (not NIPC) on the back is refused. -/
theorem art8_wrong_taxid (c : TesourariaCheque) (k : DocKind) (d : Date) (h : c.backTaxId = some .nif) :
    art8Acceptable c .company k d = false := by
  simp [art8Acceptable, h, requiredTaxId]

/-! ## Arts. 10 and 11 — regularization of returned cheques -/

/-- 10 % regularization rate (milli-percent).
Source: DL 492/1988 [corpo] art. 10 n.º 3 (vigor 1990-06-05). Regularization rate 10 % on the cheque value. -/
def regRate : Rate := 10000

/-- Floor 5000$00 and cap 1000000$00 of the no-funds charge, in centavos.
Source: DL 492/1988 [corpo] art. 10 n.º 3 (vigor 1990-06-05). Floor 5000$00, cap 1000000$00. -/
def art10Floor : Cents := 500000
def art10Cap : Cents := 100000000

/-- Floor 5000$00 and cap 500000$00 of the missing-requirements charge, in centavos.
Source: DL 492/1988 [corpo] art. 11 n.º 2 (vigor 1990-06-05). Floor 5000$00, cap 500000$00, rate 10 %. -/
def art11Floor : Cents := 500000
def art11Cap : Cents := 50000000

/-- Clamp of a 10 % charge between floor and cap, exact, in units of 10⁻⁵ centavo. -/
def clampedCharge (floor cap v : Cents) : Int :=
  max (floor * 100000) (min (scaled v regRate) (cap * 100000))

/-- Charge added to the payment of a cheque returned for lack of funds (no further surcharge).
Source: DL 492/1988 [corpo] art. 10 n.º 3 (vigor 1990-06-05). 10 % of the cheque, between 5000$00 and 1000000$00. -/
def art10Charge (v : Cents) : Int := clampedCharge art10Floor art10Cap v

/-- Charge added for a cheque returned for missing requirements or legal conditions.
Source: DL 492/1988 [corpo] art. 11 n.º 2 (vigor 1990-06-05). 10 % of the cheque, between 5000$00 and 500000$00. -/
def art11Charge (v : Cents) : Int := clampedCharge art11Floor art11Cap v

inductive ReturnCause | noFunds | missingRequirements deriving DecidableEq, Repr

/-- Definition of a no-funds cheque: a declaration by the drawee or clearing service from which it follows that the
balance was insufficient at presentation.
Source: DL 492/1988 [corpo] art. 10 n.º 6 (vigor 1990-06-05). Classification of the return cause. -/
def returnCause (declarationShowsInsufficientBalance : Bool) : ReturnCause :=
  if declarationShowsInsufficientBalance then .noFunds else .missingRequirements

inductive Party | drawer | creditInstitution deriving DecidableEq, Repr

/-- Who owes the regularization charge: the drawee bank when the return is due to its error.
Source: DL 492/1988 [corpo] art. 10 n.º 4 (vigor 1990-06-05). Bank liable for the regularization on its error.
Source: DL 492/1988 [corpo] art. 11 n.º 3 (vigor 1990-06-05). Same for returns for missing requirements. -/
def chargeDebtor (bankError : Bool) : Party := if bankError then .creditInstitution else .drawer

/-- Charge by cause.
Source: DL 492/1988 [corpo] art. 11 n.º 1 (vigor 1990-06-05). Art. 10 procedure applies to missing-requirement returns. -/
def regularizationCharge : ReturnCause → Cents → Int
  | .noFunds, v => art10Charge v
  | .missingRequirements, v => art11Charge v

/-- Remittance to the director distrital de finanças, endorsed and registered, on the day after the return.
Source: DL 492/1988 [corpo] art. 10 n.º 1 (vigor 1990-06-05). Next-day remittance of the returned cheque. -/
def art10RemitBy (returned : Date) : Date := returned.addDays 1

inductive RegMeans | cash | certifiedCheque | postalOrder | other deriving DecidableEq, Repr

/-- Drawer/debtor regularizes in time iff paying within 5 working days of the notice, in cash, certified cheque
or postal order, at a tesouraria.
Source: DL 492/1988 [corpo] art. 10 n.º 2 (vigor 1990-06-05). 5 working days; accepted means; place. -/

def art10RegularizedInTime (workingDaysSinceNotice : Nat) (means : RegMeans) (atTesouraria : Bool) : Bool :=
  decide (workingDaysSinceNotice ≤ 5) && means != .other && atTesouraria

/-- Bank owing the charge must pay within 15 days of notification, else coercive collection.
Source: DL 492/1988 [corpo] art. 10 n.º 4 (vigor 1990-06-05). 15-day payment term for the bank. -/
def art10BankCoercive (notified paid : Date) : Bool := decide ((notified.addDays 15).toDays < paid.toDays)

/-- Duty to report to the competent court when the payment is not regularized.
Source: DL 492/1988 [corpo] art. 10 n.º 5 (vigor 1990-06-05). Report to court iff not regularized. -/
def art10MustReport (regularized : Bool) : Bool := !regularized

theorem art10_charge_bounds (v : Cents) :
    art10Floor * 100000 ≤ art10Charge v ∧ art10Charge v ≤ art10Cap * 100000 := by
  simp only [art10Charge, clampedCharge, art10Floor, art10Cap, scaled, regRate]; unfold Cents at *; omega

theorem art10_charge_mono (v w : Cents) (h : v ≤ w) : art10Charge v ≤ art10Charge w := by
  simp only [art10Charge, clampedCharge, art10Floor, art10Cap, scaled, regRate]; unfold Cents at *; omega

/-- For cheques below 5000$00 the charge exceeds the cheque itself (the floor binds). -/
theorem art10_charge_exceeds_cheque (v : Cents) (h0 : 0 ≤ v) (h : v < 500000) :
    v * 100000 < art10Charge v := by
  simp only [art10Charge, clampedCharge, art10Floor, art10Cap, scaled, regRate]; unfold Cents at *; omega

/-- The cap of art. 10 is reached from a cheque of 10000000$00; the 10 % applies exactly between 50000$00 and
10000000$00. -/
theorem art10_proportional_range (v : Cents) (h1 : 5000000 ≤ v) (h2 : v ≤ 1000000000) :
    art10Charge v = scaled v regRate := by
  simp only [art10Charge, clampedCharge, art10Floor, art10Cap, scaled, regRate]; unfold Cents at *; omega

/-- The no-funds and missing-requirements charges coincide exactly up to a cheque of 5000000$00. -/
theorem art10_art11_differ_iff (v : Cents) : art10Charge v ≠ art11Charge v ↔ 500000000 < v := by
  simp only [art10Charge, art11Charge, clampedCharge, art10Floor, art10Cap, art11Floor, art11Cap, scaled,
    regRate]; unfold Cents at *; omega

theorem art11_le_art10 (v : Cents) : art11Charge v ≤ art10Charge v := by
  simp only [art10Charge, art11Charge, clampedCharge, art10Floor, art10Cap, art11Floor, art11Cap, scaled,
    regRate]; unfold Cents at *; omega

/-! ## Art. 12 — payments at the CTT -/

structure CttCheque where
  toOrderOfCTT : Bool
  naoAOrdem : Bool
  crossed : Bool
  saysPagamentoImpostos : Bool
  issue : Option Date
  deriving Repr

/-- Formal requirements of a CTT cheque: to the order of the CTT (possibly «não à ordem»), crossed, «pagamento
de impostos».
Source: DL 492/1988 [corpo] art. 12 n.º 2 (vigor 2014-01-01). Payee, crossing and wording of CTT cheques. -/
def art12FormOk (c : CttCheque) : Bool := c.toOrderOfCTT && c.crossed && c.saysPagamentoImpostos

/-- The CTT may (not must) reject the cheque when the date window fails; an omitted date is the payment day.
Source: DL 492/1988 [corpo] art. 12 n.º 2 (vigor 2014-01-01). Permission to reject outside the window.
Source: DL 492/1988 [corpo] art. 12 n.º 3 (vigor 2014-01-01). Omitted date: art. 8 n.º 3 applies. -/
def art12MayReject (c : CttCheque) (payment : Date) : Bool := !dateWindowOk (c.issue.getD payment) payment

inductive CttMeans | cheque | postalOrder | cash | other deriving DecidableEq, Repr

/-- Means of payment at the CTT.
Source: DL 492/1988 [corpo] art. 12 n.º 1 (vigor 2014-01-01). Cheque, postal order or cash. -/
def art12MeansOk (m : CttMeans) : Bool := m != .other

/-- Arts. 10/11 apply to CTT cheques returned unpaid; for «não à ordem» cheques the transmission to the tax authority
takes effect as an ordinary assignment of credit.
Source: DL 492/1988 [corpo] art. 12 n.º 4 (vigor 2014-01-01). Arts. 10 and 11 apply to unpaid CTT cheques.
Source: DL 492/1988 [corpo] art. 12 n.º 6 (vigor 2014-01-01). «Não à ordem»: cessão ordinária de créditos. -/
def art12Charge (cause : ReturnCause) (v : Cents) : Int := regularizationCharge cause v

def art12TransferAsAssignment (c : CttCheque) : Bool := c.naoAOrdem

/-- Endorsed returned CTT cheques go by registered letter to the director distrital of the area of the station.
Source: DL 492/1988 [corpo] art. 12 n.º 5 (vigor 2014-01-01). Remittance for regularization and court report. -/
def art12RemitToDistrictOfStation : Bool := true

/-- Same window, different modality: whenever a tesouraria must refuse on the date, the CTT may reject. -/
theorem art8_vs_art12_modality (i d : Date) (c : CttCheque) (hc : c.issue = some i) :
    art12MayReject c d = !dateWindowOk i d := by simp [art12MayReject, hc]

/-! ## Art. 16 — crediting and deposit -/

/-- Payments at credit institutions are credited on the following day.
Source: DL 492/1988 [corpo] art. 16 n.º 1 (vigor 1990-06-05). Credit on the day after collection. -/
def art16CreditDate (collected : Date) : Date := collected.addDays 1

/-- Day number of the CTT deposit deadline: Thursday of the second week after the payment's week (weeks from
Monday). -/
def art16CttDeadlineDay (n : Nat) : Nat := n - (n + 2) % 7 + 17

/-- CTT weekly deposit deadline and amount net of returned cheques.
Source: DL 492/1988 [corpo] art. 16 n.º 2 (vigor 1990-06-05). Deposit by the 4th day of the 2nd week after. -/
def art16CttDeadline (payment : Date) : Date := Date.ofDays (art16CttDeadlineDay payment.toDays)

def art16CttAmount (collected returnedCheques : Cents) : Cents := collected - returnedCheques

/-- Tesouraria income-tax collections and contribuição autárquica means of payment are deposited on the next
working day (the income-tax ones separately).
Source: DL 492/1988 [corpo] art. 16 n.º 3 (vigor 1990-06-05). Next working day, separate deposit.
Source: DL 492/1988 [corpo] art. 16 n.º 4 (vigor 1990-06-05). Next working day for contribuição autárquica. -/
def art16TesourariaDeposit (isWD : Date → Bool) (collected : Date) : Date := nextWorkingDay isWD collected

/-- No prior registration of collection documents.
Source: DL 492/1988 [corpo] art. 16 n.º 5 (vigor 1990-06-05). No prior registration required. -/
def art16PriorRegistrationRequired : Bool := false

/-- The CTT have between 11 and 17 days after the payment to deposit. -/
theorem art16_ctt_window (n : Nat) (h : 6 ≤ n) :
    n + 11 ≤ art16CttDeadlineDay n ∧ art16CttDeadlineDay n ≤ n + 17 := by
  unfold art16CttDeadlineDay; omega

/-! ## Art. 17 — credit institutions -/

/-- Presentation for clearing within the three working days after deposit, save force majeure.
Source: DL 492/1988 [corpo] art. 17 n.º 1 (vigor 1990-06-05). Three-working-day presentation rule. -/
def art17PresentedInTime (workingDaysAfterDeposit : Nat) (forceMajeure : Bool) : Bool :=
  forceMajeure || (decide (1 ≤ workingDaysAfterDeposit) && decide (workingDaysAfterDeposit ≤ 3))

/-- The bank answers for cheques it certified (and must block the amounts).
Source: DL 492/1988 [corpo] art. 17 n.º 2 (vigor 1990-06-05). Liability for certified cheques. -/
def art17BankLiableCertified (certified : Bool) : Bool := certified

/-- Name and domicile of the drawer to be communicated the day after learning of the return.
Source: DL 492/1988 [corpo] art. 17 n.º 3 (vigor 1990-06-05). Next-day communication. -/
def art17CommunicateBy (knowledge : Date) : Date := knowledge.addDays 1

/-- Bank liable for charges paid to taxpayers when it breaches n.º 1–3, collected under art. 10.
Source: DL 492/1988 [corpo] art. 17 n.º 4 (vigor 1990-06-05). Liability on breach of n.os 1 to 3. -/
def art17BankLiable (presentedInTime certifiedBlocked communicatedInTime : Bool) : Bool :=
  !(presentedInTime && certifiedBlocked && communicatedInTime)

/-- Cheques not sent to court are archived for five years, then destroyed.
Source: DL 492/1988 [corpo] art. 17 n.º 5 (vigor 1990-06-05). Five-year archive. -/
def art17MayDestroy (sentToCourt : Bool) (yearsArchived : Nat) : Bool := !sentToCourt && decide (5 ≤ yearsArchived)

/-- Unregularized no-funds cheques are reported to Banco de Portugal.
Source: DL 492/1988 [corpo] art. 17 n.º 6 (vigor 1990-06-05). Report for cheque-use ban purposes. -/
def art17ReportToBdP (noFunds regularized : Bool) : Bool := noFunds && !regularized

/-! ## Art. 20 — set-off of refunds against debts -/

/-- The set-off applies when the debts (IRS/IRC of earlier years or withheld sums not paid over) are in coercive
collection or being paid in instalments.
Source: DL 492/1988 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Trigger of the set-off procedure. -/
def art20Applies (debtExists : Bool) (coerciveOrInstalments : Bool) : Bool := debtExists && coerciveOrInstalments

/-- Part of the refund applied to the counted debt (incl. legal additions and interest to the month after the count).
Source: DL 492/1988 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Refund applied first to the debts.
Source: DL 492/1988 [corpo] art. 20 n.º 4 (vigor 1900-01-01). Cheque to the judge/chefe for or on account of the refund. -/
def art20Applied (refund countedDebt : Cents) : Cents := min refund countedDebt

/-- Remainder returned to the taxpayer.
Source: DL 492/1988 [corpo] art. 20 n.º 5 (vigor 1900-01-01). Remainder over the counted debt. -/
def art20Remainder (refund countedDebt : Cents) : Cents := refund - art20Applied refund countedDebt

/-- Deadline for the court or finance office to count the debt: 30 days from notification.
Source: DL 492/1988 [corpo] art. 20 n.º 3 (vigor 1900-01-01). 30-day count. -/
def art20CountBy (notified : Date) : Date := notified.addDays 30

/-- Full immediate refund when the debts turn out to have been paid meanwhile.
Source: DL 492/1988 [corpo] art. 20 n.º 6 (vigor 1900-01-01). Immediate refund if debts already paid. -/
def art20RefundToTaxpayer (refund countedDebt : Cents) (debtsAlreadyPaid : Bool) : Cents :=
  if debtsAlreadyPaid then refund else art20Remainder refund countedDebt

/-- No interest in favour of the taxpayer in the n.º 6 case or on a remainder, even if late.
Source: DL 492/1988 [corpo] art. 20 n.º 7 (vigor 1900-01-01). No late-refund interest. -/
def art20InterestDue (setOffApplied : Bool) (lateUnderGeneralRules : Bool) : Bool :=
  !setOffApplied && lateUnderGeneralRules

theorem art20_split (r d : Cents) :
    art20Applied r d + art20Remainder r d = r ∧ 0 ≤ art20Remainder r d ∧ art20Applied r d ≤ d := by
  simp only [art20Remainder, art20Applied]; unfold Cents at *; omega

theorem art20_remainder_pos_iff (r d : Cents) : 0 < art20Remainder r d ↔ d < r := by
  simp only [art20Remainder, art20Applied]; unfold Cents at *; omega

/-! ## Art. 22 — validity of refund cheques and postal orders -/

/-- Refund cheques and postal orders can be paid only within 60 days.
Source: DL 492/1988 [corpo] art. 22 n.º 1 (vigor 1900-01-01). 60-day validity of refund cheques.
Source: DL 492/1988 [corpo] art. 22 n.º 2 (vigor 1900-01-01). 60-day validity of postal orders. -/
def art22Payable (issued presented : Date) : Bool :=
  decide (issued.toDays ≤ presented.toDays) && decide (presented.toDays ≤ issued.toDays + 60)

/-! ## Art. 24 — late refunds -/

/-- Add `k` calendar years, clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- A request for a lapsed refund (cheque/postal order not cashed or returned) is in time iff made after the validity
ended and within five years of the liquidation.
Source: DL 492/1988 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Five-year window from the liquidation. -/
def art24RequestInTime (liquidation issued request : Date) (notCashedOrReturned : Bool) : Bool :=
  notCashedOrReturned && decide (issued.toDays + 60 < request.toDays)
    && decide (request.toDays ≤ (addYears liquidation 5).toDays)

/-- Processing within 90 days of the request; no interest for delay.
Source: DL 492/1988 [corpo] art. 24 n.º 2 (vigor 1900-01-01). 90-day processing, no interest. -/
def art24ProcessBy (requestEntered : Date) : Date := requestEntered.addDays 90
def art24InterestForDelay : Bool := false

/-- If the refund cheque is issued within 60 days of the five-year limit, no request is ever in time. -/
theorem art24_window_can_be_empty (l i r : Date) (b : Bool)
    (h : (addYears l 5).toDays ≤ i.toDays + 60) : art24RequestInTime l i r b = false := by
  simp [art24RequestInTime]; intros; omega

/-! ## Art. 27 — transfer of funds -/

/-- Transfer to the Caixa Geral do Tesouro on day 2 or 16 of each month, or the next working day.
Source: DL 492/1988 [corpo] art. 27 n.º 1 (vigor 1990-06-05). Transfer days 2 and 16 or next working day. -/
def art27TransferDate (isWD : Date → Bool) (y m : Nat) (first : Bool) : Date :=
  firstWorkingFrom isWD ⟨y, m, if first then 2 else 16⟩ 31

/-- Tesouraria income-tax amounts: next working day after payment.
Source: DL 492/1988 [corpo] art. 27 n.º 3 (vigor 1990-06-05). Next working day. -/
def art27TesourariaTransfer (isWD : Date → Bool) (paid : Date) : Date := nextWorkingDay isWD paid

/-- Derramas to each municipality 15 days after their determination.
Source: DL 492/1988 [corpo] art. 27 n.º 4 (vigor 1990-06-05). 15 days after apuramento. -/
def art27DerramaTransfer (apuramento : Date) : Date := apuramento.addDays 15

/-- Contribuição autárquica collection charges within the two working days after the n.º 6 transfer.
Source: DL 492/1988 [corpo] art. 27 n.º 7 (vigor 1990-06-05). Two working days. -/
def art27ChargesInTime (workingDaysAfterTransfer : Nat) : Bool :=
  decide (1 ≤ workingDaysAfterTransfer) && decide (workingDaysAfterTransfer ≤ 2)

theorem art27_on_fixed_day_if_working (isWD : Date → Bool) (y m : Nat) (b : Bool)
    (h : isWD ⟨y, m, if b then 2 else 16⟩ = true) :
    art27TransferDate isWD y m b = ⟨y, m, if b then 2 else 16⟩ := by
  simp [art27TransferDate, firstWorkingFrom, h]

end Law.Acts.DL_492_1988.P007
