import Law.Common

/-!
# Portaria 278/2013 (notarial inventory procedure: filing, fees, expenses, costs), arts. 5, 8, 18, 20–22, 24, 24-A–24-C, 28

## Articles formalized
* 5: filing channels (n.º 1), the date on which the application counts as filed (n.º 3: payment of the
  1st fee instalment or delivery of proof of legal aid), the urgent substitute (n.º 4: proof of a pending legal-aid
  request) and the 10-day payment deadline after a final refusal of legal aid (n.º 5). The receipt contents
  (n.º 2) as a completeness check.
* 8: officious gathering of missing elements (n.º 1), the 10-day correction period (n.º 2), discretionary
  archiving with no refund of fees paid (n.º 3).
* 18: the three instalments of the process fees (n.º 6), the amounts due on early termination with
  top-up / refund (n.º 8), the incident instalments (n.ºs 9, 10, 15), the complaint against variable incident
  fees and its payment stay (n.ºs 11, 12, 14), the judge's power to fine (n.º 13).
* 20: payment of the 1st instalment (n.º 1: Multibanco reference within 10 days of its generation, or at the
  notary at filing), invalidation of an unpaid reference (n.º 4).
* 21: the act is not performed until the expense is paid (n.º 2); 10 days to pay an expense fixed afterwards (n.º 3).
* 22: who pays an expense (n.º 1), substitute payment by the other interessados after 10 days (n.º 2).
* 24: complaint against the final fee note; 10 days to send it to court; tacit acceptance otherwise (n.º 3).
* 24-A: party costs, shared in proportion to responsibility (n.ºs 1, 4), note due within 10 days (n.º 3).
* 24-B: complaint against that note (10 days, deposit of the complainant's whole share), appeal above 5 000 €.
* 24-C: party costs in incidents: who bears them (n.ºs 2–4), what they comprise with the 50 % cap on lawyer fees
  (n.º 5), note within 5 days (n.º 6), complaint within 10 days with deposit (n.ºs 8, 9), appeal above 5 000 €.
* 28: supplementary fee of 1/2 UC for non-appearance at the preparatory conference.

## Modelling choices and readings
* Money in integer cents (`Cents`). The Anexo I / II fee tables are not in the batch: the fee for a given inventory
  value is the parameter `fee : Cents → Cents`; the special-complexity amount is a separate parameter.
* "metade" is integer halving in cents (rounding down; the text gives no rounding rule).
* Periods "no prazo de / nos 10 dias posteriores a" are plain calendar days via `Date.addDays`, counted from the
  trigger date (suspension rules of procedural deadlines are not modelled). An act is on time iff
  `trigger ≤ act ≤ trigger + k`.
* Discretion ("o notário pode", "o juiz … pode condenar", "sempre que possível", "querendo") is a `Bool` input.
* 5 n.º 4: the pending-request proof stands "em substituição" of the concession proof, so its delivery date is
  read as the filing date under n.º 3.
* Proportions under art. 67 of Lei 23/2013 are inputs (milli-percent `Rate`, 100 % = 100 000).

## Findings
None.

## Notes (not findings)
* 18 n.º 6 b) and c) define the 2nd and 3rd instalments as differences; if the inventory value is corrected
  downwards they are negative (`instalment2_can_be_negative`). n.º 8 provides refunds only on early termination;
  n.º 6 states no refund for a process that runs to the end. The three instalments always add up to the fee at the
  final value (`instalments_telescope`), so the total is right if a negative instalment is read as a refund.
* 18 n.º 8: the two termination windows ("antes da realização da primeira sessão" / "após o início da conferência")
  are complementary; ending after homologation falls under n.º 6 c). Early termination never costs more than the
  full fee at the same value (`early_termination_le_full`, for non-negative fees).
* 18 n.º 10 starts at alínea b), which refers to "a alínea anterior": alínea a) is absent in the DB text. The 1st
  instalment for variable-fee incidents is therefore an input (`variableFirstPaid`).
* 18 n.º 9: with integer halving, an odd-cent fee yields two halves one cent short (`incident_halves_total`).
* 24-B n.º 3 measures the appeal threshold on the complainant's share; 24-C n.º 10 on the whole note. Both strict
  ("exceder"): exactly 5 000 € gives no appeal.
* 24-C n.º 6 gives the winning party 5 days for the note; 24-A n.º 3 gives 10 days for the process-level note.

## Left out
* The Anexo I / II tables; art. 19 (who pays each instalment) and art. 67 of Lei 23/2013 (the proportions);
  art. 5 n.º 1 form details and the receipt's access code mechanics.
-/

namespace Law.Acts.Portaria_278_2013.P007

open Law

/-- `trigger ≤ act ≤ trigger + k` calendar days. -/
def withinDays (trigger act : Date) (k : Nat) : Bool :=
  decide (trigger ≤ act) && decide (act ≤ trigger.addDays k)

/-! ## Art. 5: filing the application -/

/-- Source: Portaria 278/2013 [decreto] art. 5 n.º 1 (vigor 2015-03-01). The two filing channels: a) electronic
form (interessado or mandatário); b) paper form at the notary's office (interessado). -/
inductive Channel | electronic | paperAtNotary
  deriving DecidableEq, Repr

/-- Source: Portaria 278/2013 [decreto] art. 5 n.º 1 (vigor 2015-03-01). Who may file through each channel:
the mandatário only electronically. -/
def mayFile (c : Channel) (isInteressado isMandatario : Bool) : Bool :=
  match c with
  | .electronic => isInteressado || isMandatario
  | .paperAtNotary => isInteressado

/-- Source: Portaria 278/2013 [decreto] art. 5 n.º 2 (vigor 2015-03-01). The receipt must contain a) date and
hour, b) access code and instructions, c) Multibanco reference and amount of the 1st instalment, d) process number. -/
structure Receipt where
  dateTime : Bool
  accessCode : Bool
  mbReferenceAndAmount : Bool
  processNumber : Bool

/-- Source: Portaria 278/2013 [decreto] art. 5 n.º 2 (vigor 2015-03-01). The receipt is complete iff it has
all four elements. -/
def Receipt.complete (r : Receipt) : Bool :=
  r.dateTime && r.accessCode && r.mbReferenceAndAmount && r.processNumber

/-- What the applicant has done to perfect the filing. -/
inductive Perfection
  /-- paid the 1st fee instalment on this date -/
  | paid (d : Date)
  /-- delivered proof of legal aid granted (dispensa / pagamento faseado) on this date -/
  | aidGranted (d : Date)
  /-- urgent case: delivered proof of a pending legal-aid request on this date -/
  | aidPending (d : Date) (urgent : Bool)
  | nothing

/-- Source: Portaria 278/2013 [decreto] art. 5 n.ºs 3 and 4 (vigor 2015-03-01). The date on which the application
counts as filed, whatever the channel: payment of the 1st instalment, or delivery of proof of legal aid granted;
in case of urgency proof of a pending request substitutes for the latter (otherwise it does not perfect the filing). -/
def filingDate : Perfection → Option Date
  | .paid d => some d
  | .aidGranted d => some d
  | .aidPending d urgent => if urgent then some d else none
  | .nothing => none

/-- Source: Portaria 278/2013 [decreto] art. 5 n.º 5 (vigor 2015-03-01). In the n.º 4 case, if legal aid is
finally refused, the 1st instalment is due within 10 days of notification of the final refusal. -/
def firstInstalmentAfterRefusalOnTime (refusalNotified paid : Date) : Bool :=
  withinDays refusalNotified paid 10

theorem pending_aid_needs_urgency (d : Date) : filingDate (.aidPending d false) = none := rfl

/-! ## Art. 8: missing elements -/

/-- Source: Portaria 278/2013 [decreto] art. 8 n.ºs 1 and 2 (vigor 2015-03-01). The interessados already cited are
notified to correct only if the notary cannot obtain the missing elements officiously, or documents were not
delivered correctly. -/
def mustNotifyToCorrect (elementsMissing obtainableOfficiously docsIncorrect : Bool) : Bool :=
  (elementsMissing && !obtainableOfficiously) || docsIncorrect

/-- Source: Portaria 278/2013 [decreto] art. 8 n.º 2 (vigor 2015-03-01). Correction / completion / proof of
having requested the documents within 10 days of notification. -/
def correctionOnTime (notified acted : Date) : Bool := withinDays notified acted 10

/-- Source: Portaria 278/2013 [decreto] art. 8 n.º 3 (vigor 2015-03-01). Archiving is open only after the period
lapses without action, and is then the notary's choice (`notaryArchives`); on archiving no fee already paid is
refunded (so the refund is always 0 and is not modelled further). -/
def art8Archived (notified : Date) (acted : Option Date) (notaryArchives : Bool) : Bool :=
  let failed := match acted with
    | some a => !correctionOnTime notified a
    | none => true
  failed && notaryArchives

theorem art8_no_archive_if_corrected_on_time (n a : Date) (b : Bool)
    (h : correctionOnTime n a = true) : art8Archived n (some a) b = false := by
  simp [art8Archived, h]

/-! ## Art. 18: process fees -/

/-- Source: Portaria 278/2013 [decreto] art. 18 n.ºs 2, 4 and 6 c) (vigor 2015-03-01). The full fee: the Anexo I
amount for the value (`fee v`), or the special-complexity amount when the judge so determines (n.º 4). -/
def fullFee (fee : Cents → Cents) (v : Cents) (complexDetermined : Bool) (complexFee : Cents) : Cents :=
  if complexDetermined then complexFee else fee v

/-- Source: Portaria 278/2013 [decreto] art. 18 n.º 6 a) (vigor 2015-03-01). 1st instalment, at filing: half the
fee for the value indicated by the applicant. -/
def instalment1 (fee : Cents → Cents) (vIndicated : Cents) : Cents := fee vIndicated / 2

/-- Source: Portaria 278/2013 [decreto] art. 18 n.º 6 b) (vigor 2015-03-01). 2nd instalment, within 10 days of
notification for the preparatory conference: fee at the (possibly corrected) value minus the 1st instalment. -/
def instalment2 (fee : Cents → Cents) (vIndicated vConference : Cents) : Cents :=
  fee vConference - instalment1 fee vIndicated

/-- Source: Portaria 278/2013 [decreto] art. 18 n.º 6 c) (vigor 2015-03-01). 3rd instalment, within 10 days of the
notary's notification after homologation: full fee (n.ºs 2 and 4) at the final value minus what was paid. -/
def instalment3 (fee : Cents → Cents) (vIndicated vConference vFinal : Cents) (complex : Bool) (complexFee : Cents) :
    Cents :=
  fullFee fee vFinal complex complexFee - (instalment1 fee vIndicated + instalment2 fee vIndicated vConference)

/-- Source: Portaria 278/2013 [decreto] art. 18 n.º 6 b) and c) (vigor 2015-03-01). Both later instalments are
due within 10 days of the respective notification. -/
def laterInstalmentOnTime (notified paid : Date) : Bool := withinDays notified paid 10

theorem instalments_telescope (fee : Cents → Cents) (v1 v2 v3 : Cents) (c : Bool) (cf : Cents) :
    instalment1 fee v1 + instalment2 fee v1 v2 + instalment3 fee v1 v2 v3 c cf = fullFee fee v3 c cf := by
  unfold instalment3 instalment2; simp only [Cents] at *; omega

/-- Note: a downward correction of the value makes the 2nd instalment negative (no rule in n.º 6 for the refund). -/
theorem instalment2_can_be_negative :
    ∃ (fee : Cents → Cents) (v1 v2 : Cents), instalment2 fee v1 v2 < 0 :=
  ⟨fun v => v, 1000, 100, by decide⟩

/-- Stage at which the process ends (art. 18 n.º 8). -/
inductive EndStage
  | beforeFirstConferenceSession
  | afterConferenceStartBeforeHomologation
  | afterHomologation
  deriving DecidableEq, Repr

/-- Source: Portaria 278/2013 [decreto] art. 18 n.º 8 (vigor 2015-03-01). Total fees owed to the notary when the
process ends: a) before the first conference session, the 1st instalment recomputed at the updated value;
b) after the conference starts, before homologation, the 2nd instalment "por inteiro" recomputed at the updated
value (so 1st + 2nd = the fee at the updated value); otherwise the full fee (n.º 6 c)). -/
def owedOnEnd (fee : Cents → Cents) (stage : EndStage) (vUpdated : Cents) (complex : Bool) (complexFee : Cents) :
    Cents :=
  match stage with
  | .beforeFirstConferenceSession => fee vUpdated / 2
  | .afterConferenceStartBeforeHomologation => fee vUpdated
  | .afterHomologation => fullFee fee vUpdated complex complexFee

/-- Source: Portaria 278/2013 [decreto] art. 18 n.º 8 a) i)–ii) and b) i)–ii) (vigor 2015-03-01). Settlement on early
termination: positive = top-up due within 10 days of the notary's notification; negative = refund by the notary. -/
def settlementOnEnd (fee : Cents → Cents) (stage : EndStage) (vUpdated paid : Cents) (complex : Bool)
    (complexFee : Cents) : Cents :=
  owedOnEnd fee stage vUpdated complex complexFee - paid

theorem early_termination_le_full (fee : Cents → Cents) (v : Cents) (h : 0 ≤ fee v) :
    owedOnEnd fee .beforeFirstConferenceSession v false 0 ≤ owedOnEnd fee .afterConferenceStartBeforeHomologation v false 0 ∧
    owedOnEnd fee .afterConferenceStartBeforeHomologation v false 0 = owedOnEnd fee .afterHomologation v false 0 := by
  simp only [owedOnEnd, fullFee]
  refine ⟨?_, by simp⟩
  simp only [Cents] at *; omega

/-- Source: Portaria 278/2013 [decreto] art. 18 n.º 9 (vigor 2015-03-01). Fixed-fee incidents, per intervening
interessado: 1st instalment at first intervention = half the Anexo II fee; 2nd, within 10 days of notification
after the decision, the same amount. Returns `(1st, 2nd)`. -/
def incidentFixedInstalments (incidentFee : Cents) : Cents × Cents := (incidentFee / 2, incidentFee / 2)

theorem incident_halves_total (f : Cents) :
    let p := incidentFixedInstalments f
    p.1 + p.2 = f ∨ p.1 + p.2 + 1 = f := by
  simp only [incidentFixedInstalments, Cents] at *; omega

/-- Source: Portaria 278/2013 [decreto] art. 18 n.ºs 5 and 10 b) (vigor 2015-03-01). Variable-fee incidents: 2nd
instalment = amount fixed by the notary in the decision minus the 1st instalment already paid (alínea a) is absent
in the DB text, so the 1st instalment is an input). -/
def incidentVariableSecond (fixedByNotary variableFirstPaid : Cents) : Cents := fixedByNotary - variableFirstPaid

/-- Source: Portaria 278/2013 [decreto] art. 18 n.ºs 11, 12 and 14 (vigor 2015-03-01). After a complaint the notary
does not grant, the interessado pays nothing until the judge decides; the judge's amount is paid with the 3rd
instalment of the process. Returns the amount payable now. -/
def incidentVariablePayableNow (complained notaryGranted : Bool) (secondInstalment : Cents) : Cents :=
  if complained && !notaryGranted then 0 else secondInstalment

/-- Source: Portaria 278/2013 [decreto] art. 18 n.º 15 (vigor 2015-03-01). Special-complexity incident determined by
the judge: 3rd instalment = judge's amount minus 1st and 2nd instalments, paid with the process's 3rd instalment. -/
def incidentThird (judgeAmount paid1 paid2 : Cents) : Cents := judgeAmount - (paid1 + paid2)

/-- Source: Portaria 278/2013 [decreto] art. 18 n.º 13 (vigor 2015-03-01). Who may be fined (at the judge's
discretion): the interessado if the complaint fails, the notary if it succeeds. -/
def art18FineTarget (complaintUpheld : Bool) : String := if complaintUpheld then "notário" else "interessado"

/-! ## Art. 20: payment of the 1st instalment -/

/-- How the 1st instalment was paid. -/
inductive PayMeans | multibanco | otherAtNotary
  deriving DecidableEq, Repr

/-- Source: Portaria 278/2013 [decreto] art. 20 n.º 1 (vigor 2015-03-01). Electronic filing: Multibanco reference
within 10 days of its generation. Paper filing: the same, or any means at the notary, then at the moment of
filing. -/
def firstPaymentOk (c : Channel) (m : PayMeans) (refGenerated filed paid : Date) : Bool :=
  match c, m with
  | _, .multibanco => withinDays refGenerated paid 10
  | .paperAtNotary, .otherAtNotary => decide (paid = filed)
  | .electronic, .otherAtNotary => false

/-- Source: Portaria 278/2013 [decreto] art. 20 n.º 4 (vigor 2015-03-01). After the 10 days, an unpaid reference may
be invalidated by the system (`systemInvalidates`); then neither payment nor filing is possible. -/
def referenceStillPayable (refGenerated today : Date) (systemInvalidates : Bool) : Bool :=
  !(decide (refGenerated.addDays 10 < today) && systemInvalidates)

theorem reference_payable_within_period (g t : Date) (b : Bool) (h : t ≤ g.addDays 10) :
    referenceStillPayable g t b = true := by
  have : ¬ (g.addDays 10 < t) := Nat.not_lt.mpr h
  simp [referenceStillPayable, this]

/-! ## Arts. 21 and 22: expenses -/

/-- Source: Portaria 278/2013 [decreto] art. 21 n.º 2 (vigor 2015-03-01). An act generating an expense whose amount
is known beforehand is not performed until it is paid. -/
def actMayProceed (amountKnownBeforehand paid : Bool) : Bool := !amountKnownBeforehand || paid

/-- Source: Portaria 278/2013 [decreto] art. 21 n.º 3 (vigor 2015-03-01). Expense not determinable beforehand:
paid within 10 days of the notification made after the act. -/
def expenseAfterActOnTime (notified paid : Date) : Bool := withinDays notified paid 10

/-- Source: Portaria 278/2013 [decreto] art. 22 n.º 1 (vigor 2015-03-01). Who pays an expense: the interessado who
requested the act, otherwise the applicant of the inventory (without prejudice to art. 67 of Lei 23/2013). -/
def expensePayer {P : Type} (requestedBy : Option P) (applicant : P) : P := requestedBy.getD applicant

/-- Source: Portaria 278/2013 [decreto] art. 22 n.º 2 (vigor 2015-03-01). If the responsible party has not paid
within 10 days of notification, the notary notifies all other interessados to pay if they wish. -/
def notifyOthersForExpense (notified : Date) (paidOn : Option Date) (today : Date) : Bool :=
  match paidOn with
  | some p => !(withinDays notified p 10) && decide (notified.addDays 10 < today)
  | none => decide (notified.addDays 10 < today)

/-! ## Art. 24: complaint against the final note -/

/-- Outcome of a complaint against the final fee note. -/
inductive NoteComplaint | revisedAsRequested | sentToCourt | deemedUpheld | pending
  deriving DecidableEq, Repr

/-- Source: Portaria 278/2013 [decreto] art. 24 n.ºs 2 and 3 (vigor 1900-01-01). A notary who does not revise the
note exactly as requested must send the complaint and answer to court within 10 days of receipt; if he does
neither, the complaint is deemed upheld. -/
def noteComplaintStatus (received today : Date) (revised : Bool) (sentOn : Option Date) : NoteComplaint :=
  if revised then .revisedAsRequested
  else match sentOn with
    | some s => if withinDays received s 10 then .sentToCourt
                else if received.addDays 10 < today then .deemedUpheld else .pending
    | none => if received.addDays 10 < today then .deemedUpheld else .pending

/-! ## Arts. 24-A, 24-B, 24-C: party costs -/

/-- Source: Portaria 278/2013 [decreto] art. 24-A n.ºs 1 and 4 (vigor 2015-03-01). Each other interessado pays the
claimant his proportion (`share`, milli-percent, art. 67 of Lei 23/2013) of the costs, directly. -/
def partyCostShare (costs : Cents) (share : Rate) : Cents := costs * share / 100000

/-- Source: Portaria 278/2013 [decreto] art. 24-A n.º 3 (vigor 2015-03-01). The note is sent within 10 days of
notification of the final fee and expense note. -/
def partyCostNoteOnTime (finalNoteNotified sent : Date) : Bool := withinDays finalNoteNotified sent 10

/-- Source: Portaria 278/2013 [decreto] art. 24-B n.ºs 1 and 2 (vigor 2015-03-01). A complaint against the note is
admissible within 10 days of notification and with deposit of the complainant's whole responsibility under it. -/
def partyNoteComplaintAdmissible (notified filed : Date) (deposit ownShare : Cents) : Bool :=
  withinDays notified filed 10 && decide (ownShare ≤ deposit)

/-- Source: Portaria 278/2013 [decreto] art. 24-B n.º 3 (vigor 2015-03-01). Appeal to the judge iff the
complainant's responsibility exceeds 5 000 €. -/
def partyNoteAppealable (ownShare : Cents) : Bool := decide (500000 < ownShare)

/-- Source: Portaria 278/2013 [decreto] art. 24-C n.ºs 2–4 (vigor 2015-03-01). Who bears the incident costs: the
losing party in proportion to its loss; with no winner, whoever benefited. `lossShare` in milli-percent. -/
def incidentCostsBorne (winnerCosts : Cents) (lossShare : Rate) : Cents := winnerCosts * lossShare / 100000

/-- Source: Portaria 278/2013 [decreto] art. 24-C n.º 5 c) and n.º 6 d) (vigor 2015-03-01). Lawyer-fee compensation:
capped at 50 % of the notary incident fees paid by loser and winner together; a higher amount is reduced to the cap. -/
def lawyerCompensation (lawyerFeesPaid notaryFeesLoser notaryFeesWinner : Cents) : Cents :=
  min lawyerFeesPaid ((notaryFeesLoser + notaryFeesWinner) / 2)

/-- Source: Portaria 278/2013 [decreto] art. 24-C n.º 5 (vigor 2015-03-01). What the losing party pays: a) the
winner's incident fees in the proportion of the win, b) the winner's expenses, c) the capped lawyer compensation. -/
def incidentPartyCosts (winnerNotaryFees : Cents) (winShare : Rate) (winnerExpenses : Cents)
    (lawyerFeesPaid notaryFeesLoser : Cents) : Cents :=
  winnerNotaryFees * winShare / 100000 + winnerExpenses +
    lawyerCompensation lawyerFeesPaid notaryFeesLoser winnerNotaryFees

theorem lawyerCompensation_capped (l a b : Cents) : lawyerCompensation l a b ≤ (a + b) / 2 := by
  unfold lawyerCompensation; simp only [Cents] at *; omega

/-- Source: Portaria 278/2013 [decreto] art. 24-C n.º 6 (vigor 2015-03-01). The winner's note is due within 5 days
of the notary's decision ending the incident. -/
def incidentNoteOnTime (decision sent : Date) : Bool := withinDays decision sent 5

/-- Source: Portaria 278/2013 [decreto] art. 24-C n.ºs 8 and 9 (vigor 2015-03-01). Complaint by the losing party
within 10 days of notification, with deposit of the note's whole value. -/
def incidentNoteComplaintAdmissible (notified filed : Date) (deposit noteValue : Cents) : Bool :=
  withinDays notified filed 10 && decide (noteValue ≤ deposit)

/-- Source: Portaria 278/2013 [decreto] art. 24-C n.º 10 (vigor 2015-03-01). Appeal to the judge iff the note's
value exceeds 5 000 €. -/
def incidentNoteAppealable (noteValue : Cents) : Bool := decide (500000 < noteValue)

/-- The two appeal thresholds use different bases: a complainant with a share of exactly 5 000 € in a larger note
can appeal under 24-C (whole note) but not under 24-B (own share). -/
theorem appeal_bases_differ :
    partyNoteAppealable 500000 = false ∧ incidentNoteAppealable 900000 = true := by decide

/-! ## Art. 28: supplementary fee -/

/-- Source: Portaria 278/2013 [decreto] art. 28 (vigor 1900-01-01). Supplementary fee of 1/2 UC (UC in cents, a
parameter) for interessados directly concerned, residing in the municipality, duly notified, who neither appear nor
are represented at the preparatory conference; otherwise 0. -/
def supplementaryFee (uc : Cents) (directInterest residesInMunicipality dulyNotified appearedOrRepresented : Bool) :
    Cents :=
  if directInterest && residesInMunicipality && dulyNotified && !appearedOrRepresented then uc / 2 else 0

end Law.Acts.Portaria_278_2013.P007
