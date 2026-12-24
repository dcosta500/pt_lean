import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1967: Regulamento 944/2023 (Portugal 2030 incentive payments), Regimento do Conselho de Ministros
# (RCM 95-A/2015), Decreto 12704/1926 (Escola Militar), DLR 15/2014/A (Azores agricultural and fishing diesel),
# DLR 13/2021/M (Madeira childcare support technician career)

## Articles formalized
* Regulamento 944/2023 arts. 5 (conditions of each payment: PTA-Garantia 50 % cap, automatic 10 % parcel and the
  guarantee formula; PTAP 40 % / 25 % cap with the 2027 cliff; PTA-Fatura 10 % floor and 80 % guarantee above
  EUR 500 000 and 25 %; PTRI floor and deductions; 95 % cap; 30 / 10 / 60 business-day deadlines; PTRF balance),
  6 (proof deadlines for each advance, interest on late proof, PTRF deadline, ROC / CC declaration),
  7 (6 business-day payment, conditions and suspension grounds), 8 (leasing: guarantee, two yearly proofs, release).
* RCM 95-A/2015 arts. 6 (quorum, consensus or two-thirds vote, written deliberation, withdrawal), 9 (3-day
  signature period), 22 (8-day notice, 6-month advance submission of transposition drafts), 31 (opinion
  request and 8 / 3-day opinions), 32 (20 / 15 / 10-day hearing of the autonomous regions), 35 (15-day circulation).
* Decreto 12704/1926 arts. 4 (course durations and one-year tolerance), 20 (admission conditions: age at
  20 October, height, required disciplines, 1933 transitional rule), 21 (30 June publication), 35, 36 (end of
  functions of masters and assistant instructors).
* DLR 15/2014/A arts. 3, 4, 4-A, 5 (vehicle and beneficiary eligibility), 9 (5 business-day card return,
  revocation grounds).
* DLR 13/2021/M art. 12 (entry requirements, 180-day probation, eight pay positions).

## Modelling choices and readings
* Percentages in milli-percent (`Rate`); amounts in `Cents`, exact (no rounding is stated).
* Business days: Monday–Friday not in a caller-supplied holiday list; the trigger day is not counted. Calendar
  "dias" (RCM, 1926 decree) are plain calendar days from the trigger day.
* Reg. 944/2023 art. 5 n.º 1 a) v): G (% of I) = (PTA % − 10 p.p.) × 0.8, floored at 0 (subalínea iv exempts the
  first 10 % from any guarantee). Amounts of `guaranteeAmount` are in 10⁻⁶ cent.
* Reg. 944/2023 art. 5 n.º 1 b) i): the 40 % / 25 % cap is chosen by the date of the PTAP request; by iii) an
  existing 10 % parcel (a) iv)) or initial advance counts inside it.
* Reg. 944/2023 art. 5 n.º 3: when the managing authority asks for clarification the clock stops; the business
  days already run are carried over and the remainder runs from the reply.
* Reg. 944/2023 art. 6 n.º 2 a) iii) / b) ii): «três anos após o ano de pagamento» is read as 31 December of the
  payment year + 3; the deadline is the earliest of that, the PTRF submission and the end of eligibility.
* Decreto 12704/1926 art. 20: «não ter completado N anos até o dia 20 de Outubro» means the N-th birthday falls
  after 20 October of the year of enrolment; height in millimetres.
* RCM 95-A/2015 art. 22 n.º 3: «seis meses» counted back from the end of the period
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
* `literal_interest_zero_within_extension`, `interest_readings_differ` (depend on the reading): by
  Regulamento 944/2023 art. 6 n.º 2 a) ii) «pode ser concedido um prazo adicional de 30 dias úteis
  para regularização da situação, havendo neste caso lugar ao pagamento de juros», «contados a
  partir do termo do prazo para regularização». If the «prazo para regularização» is the additional
  period, a beneficiary who regularises within it pays no interest, although the text says that
  interest is due «neste caso». If it is the first period, the 120 days of i), interest is due for
  the whole extension, as «havendo neste caso lugar ao pagamento de juros» suggests, and the defect
  disappears. No paragraph says which. The text is that of Regulamento 1125/2026.

## Notes (not findings)
* Reg. 944/2023 art. 5 n.º 2 says «em caso algum» may advances and reimbursements exceed 95 %, while n.º 6 makes
  the PTRF the full difference to the final incentive (`total_after_ptrf`). Art. 4 n.º 5 a) (read from the DB)
  limits the 95 % to advances plus interim reimbursements, the remainder depending on the final balance; read so.
* RCM 95-A/2015 art. 6 n.º 3 gives the Prime Minister a casting vote, but a vote requires two thirds of all voting
  members (n.º 2), which a tie can never reach (`tie_never_passes`): the casting vote is dead under n.º 2.
  A two-thirds vote also always implies the quorum of n.º 1 (`vote_implies_quorum`).
* RCM 95-A/2015 art. 6 n.º 4: written deliberations are expressed by the PM and the ministers only, while the
  required majority of n.º 2 counts all voting members, including the secretaries of state of n.º 3.
* Decreto 12704/1926 art. 20 D) 1.º says «no dia 20 de Outubro» where A)–C) say «até o dia»: same result.
  The «curso complementar de artilharia» named in the § único has no admission conditions in art. 20.
* DLR 15/2014/A art. 4-A admits mixed vehicles and does not require an open box, unlike art. 3
  (`agri_vehicle_fits_fishing_dims`).

## Left out
Reg. 944/2023 art. 6 n.º 1, n.º 5 (format, monitoring), art. 7 n.º 1, 4 (who pays, recovery referral); RCM art. 6
n.º 5–6 (outcome list), art. 9 n.º 1–2, 5–6, art. 22 n.º 2, art. 32 n.º 1–2 (procedure); DLR 15/2014/A art. 4 n.º 3,
art. 5 n.º 2 (lists to be shown); DLR 13/2021/M art. 12 n.º 1–2 (creation of the career). Triaged: RCM art. 44,
Decreto 12704/1926 arts. 3 and 38.
-/

namespace Law.Acts.Varios.P1967

open Law
open Law.Prazos (mesesAntes)

/-! ## Calendar helpers -/

/-- A business day: Monday to Friday and not a listed holiday. -/
def isBusinessDay (holidays : List Date) (t : Date) : Bool :=
  decide (t.weekday < 5) && !holidays.contains t

/-- Next business day after `t` (bounded search). -/
def nextBusinessDay (holidays : List Date) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let u := t.addDays 1
    if isBusinessDay holidays u then u else nextBusinessDay holidays u fuel

/-- `k` business days after `t` (the day of `t` is not counted). -/
def addBusinessDays (holidays : List Date) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextBusinessDay holidays (addBusinessDays holidays t k) 30

/-- Earliest of two dates. -/
def minDate (a b : Date) : Date := if a ≤ b then a else b

/-! ## Regulamento 944/2023 art. 5 -/

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 1 a) ii) (vigor 2026-01-01). Requested PTA-Garantia percentage: at most 50 % of the approved incentive, or the other percentage of the specific regulation / call. -/
def ptaGuaranteePctOk (requested : Rate) (otherCap : Option Rate) : Bool :=
  decide (0 < requested) && decide (requested ≤ otherCap.getD 50000)

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 1 a) v) (vigor 2026-01-01). Guarantee G (% of I) = (PTA % − 10 p.p.) × 0.8, in 10⁻⁶ cent; iv): the first 10 % needs no guarantee. -/
def guaranteeAmount (incentive : Cents) (ptaPct : Rate) : Int :=
  incentive * (max (ptaPct - 10000) 0) * 8

/-- The PTA-Garantia advance itself, in the same unit (10⁻⁶ cent). -/
def advanceAmount (incentive : Cents) (ptaPct : Rate) : Int := incentive * ptaPct * 10

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 1 a) iii)-iv), vi) (vigor 2026-01-01). PTA-Garantia processed on request with proof of start: a guarantee is required unless the advance is only the 10 % parcel; after a 10 % PTA a new PTA needs validation of the previous one. -/
def ptaGuaranteeProcessable (requested : Rate) (otherCap : Option Rate) (startProved guaranteeGiven : Bool)
    (previousWasTenPct previousValidated : Bool) : Bool :=
  startProved && ptaGuaranteePctOk requested otherCap &&
  (decide (requested ≤ 10000) || guaranteeGiven) &&
  (!previousWasTenPct || previousValidated)

theorem guarantee_le_advance (i : Cents) (p : Rate) (hi : 0 ≤ i) (hp : 0 ≤ p) :
    guaranteeAmount i p ≤ advanceAmount i p := by
  unfold guaranteeAmount advanceAmount
  unfold Cents Rate at *
  have h : max (p - 10000) 0 * 8 ≤ p * 10 := by rw [Int.max_def]; split <;> omega
  have := Int.mul_le_mul_of_nonneg_left h hi
  simpa [Int.mul_assoc] using this

/-- At the 50 % maximum the guarantee is 32 % of the incentive (18 % uncovered). -/
theorem guarantee_at_max (i : Cents) : guaranteeAmount i 50000 = i * 320000 := by
  unfold guaranteeAmount; rw [Int.mul_assoc]; rfl

theorem no_guarantee_for_ten_pct (i : Cents) (p : Rate) (h : p ≤ 10000) : guaranteeAmount i p = 0 := by
  unfold guaranteeAmount
  unfold Rate at *
  have : max (p - 10000) 0 = 0 := by rw [Int.max_def]; split <;> omega
  simp [this]

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 1 b) i) (vigor 2026-01-01). PTAP cap: 40 % of the approved incentive until 2026-12-31, 25 % from 2027-01-01. -/
def ptapCap (request : Date) : Rate := if request ≤ ⟨2026, 12, 31⟩ then 40000 else 25000

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 1 b) (vigor 2026-01-01). PTAP processable after acceptance of a PTRI of at least 5 % of the eligible investment, with BPF first-demand guarantee (ii); iii): an existing 10 % parcel or initial advance counts within the cap. -/
def ptapProcessable (request : Date) (newPct existingInitialPct : Rate) (acceptedPTRI eligibleInvestment : Cents)
    (bpfGuarantee : Bool) : Bool :=
  decide (eligibleInvestment * 5 ≤ acceptedPTRI * 100) && bpfGuarantee &&
  decide (0 < newPct) && decide (newPct + existingInitialPct ≤ ptapCap request)

theorem ptap_cliff_2027 :
    ptapProcessable ⟨2026, 12, 31⟩ 30000 10000 5 100 true = true ∧
    ptapProcessable ⟨2027, 1, 1⟩ 30000 10000 5 100 true = false := by decide

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 1 c) i)-ii) (vigor 2026-01-01). PTA-Fatura guarantee (in cents ×100): 80 % of the PTA when it exceeds EUR 500 000 and 25 % of the total eligible investment, else none. -/
def ptaInvoiceGuarantee (pta eligibleInvestment : Cents) : Int :=
  if pta > 50000000 ∧ pta * 100 > eligibleInvestment * 25 then pta * 80 else 0

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 1 c) (vigor 2026-01-01). PTA-Fatura processable: at least 10 % of the eligible investment unless justified and authorised (i), guarantee when due (ii), previous PTA-Fatura validated (iii). -/
def ptaInvoiceProcessable (pta eligibleInvestment : Cents) (justifiedAuthorised guaranteeGiven
    previousValidated : Bool) : Bool :=
  (decide (eligibleInvestment * 10 ≤ pta * 100) || justifiedAuthorised) &&
  (decide (ptaInvoiceGuarantee pta eligibleInvestment = 0) || guaranteeGiven) && previousValidated

/-- One cent above EUR 500 000 switches on a EUR 400 000 guarantee. -/
theorem invoice_guarantee_cliff :
    ptaInvoiceGuarantee 50000000 50000000 = 0 ∧ ptaInvoiceGuarantee 50000001 50000001 = 50000001 * 80 := by
  decide

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 1 c) (vigor 2026-01-01). Proof of full payment of the invoiced expenditure due within 30 business days of payment of the PTA-Fatura (also art. 6 n.º 2 c) i)). -/
def ptaInvoiceProofDeadline (hol : List Date) (paid : Date) : Date := addBusinessDays hol paid 30

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 1 d) i) (vigor 2026-01-01). PTRI at least 10 % of the eligible investment, except in the case of art. 4 n.º 7 d) or when justified and authorised. -/
def ptriMinimumOk (ptri eligibleInvestment : Cents) (art4n7d justifiedAuthorised : Bool) : Bool :=
  decide (eligibleInvestment * 10 ≤ ptri * 100) || art4n7d || justifiedAuthorised

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 1 d) ii)-iii) (vigor 2026-01-01). The PTRI incentive is deducted from the unproven uncovered PTA-Garantia (or PTAP) part: (cash paid, remaining unproven advance). -/
def ptriSettlement (incentive outstanding : Cents) : Cents × Cents :=
  (max (incentive - outstanding) 0, max (outstanding - incentive) 0)

theorem ptriSettlement_conserves (inc out : Cents) :
    (ptriSettlement inc out).1 + (out - (ptriSettlement inc out).2) = inc := by
  unfold Cents at *
  simp only [ptriSettlement, Int.max_def]; split <;> split <;> omega

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 2 (vigor 2026-01-01). Advances plus reimbursements at most 95 % of the approved incentive, or of the lower incentive from reported execution. -/
def paymentsCapOk (advancesAndReimbursements approved executionIncentive : Cents) : Bool :=
  decide (advancesAndReimbursements * 100 ≤ (min approved executionIncentive) * 95)

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 3 (vigor 2026-01-01). Payment order or reasons within 30 business days of receipt; a single clarification request stops the clock, the rest runs from the reply. -/
def paymentDecisionDeadline (hol : List Date) (receipt : Date) (clarification : Option (Nat × Date)) : Date :=
  match clarification with
  | none => addBusinessDays hol receipt 30
  | some (elapsed, reply) => addBusinessDays hol reply (30 - elapsed)

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 4 (vigor 2026-01-01). Beneficiary answers within 10 business days (or a longer period granted on justification); otherwise the decision is taken on the elements available. -/
def clarificationDeadline (hol : List Date) (requested : Date) (grantedLonger : Option Nat) : Date :=
  addBusinessDays hol requested (max 10 (grantedLonger.getD 10))

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 5 (vigor 2026-01-01). If the 30-day deadline is missed for reasons not attributable to the beneficiary, a PTA of at most 80 % of the EU contribution for the expenditure is issued (true = within cap). -/
def lateDecisionPTAOk (deadlineMissed attributableToBeneficiary : Bool) (pta euContribution : Cents) : Bool :=
  deadlineMissed && !attributableToBeneficiary && decide (pta * 100 ≤ euContribution * 80)

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 5 (vigor 2026-01-01). That PTA is converted into reimbursement within 60 business days of its payment. -/
def lateDecisionConversionDeadline (hol : List Date) (ptaPaid : Date) : Date := addBusinessDays hol ptaPaid 60

/-- Source: Regulamento 944/2023 [decreto] art. 5 n.º 6 (vigor 2026-01-01). PTRF = final incentive − sum of payments made (negative: amount to recover); due only after final verification. -/
def ptrf (finalIncentive paymentsMade : Cents) (finalVerification : Bool) : Option Cents :=
  if finalVerification then some (finalIncentive - paymentsMade) else none

theorem total_after_ptrf (f p : Cents) : (p + ((ptrf f p true).getD 0)) = f := by
  simp [ptrf]; unfold Cents at *; omega

/-! ## Regulamento 944/2023 art. 6 -/

/-- Source: Regulamento 944/2023 [decreto] art. 6 n.º 2 a) i) (vigor 2026-01-01). The uncovered part of the PTA-Garantia must be proved within 120 calendar days of payment. -/
def uncoveredProofDeadline (paid : Date) : Date := paid.addDays 120

/-- Source: Regulamento 944/2023 [decreto] art. 6 n.º 2 a) ii) (vigor 2026-01-01). Additional 30 business days may be granted after the 120 days. -/
def extensionEnd (hol : List Date) (paid : Date) : Date :=
  addBusinessDays hol (uncoveredProofDeadline paid) 30

/-- Source: Regulamento 944/2023 [decreto] art. 6 n.º 2 a) ii) (vigor 2026-01-01). Interest days, literal reading: from the end of the regularisation (additional) period until full proof. -/
def interestDaysLiteral (hol : List Date) (paid proof : Date) : Nat :=
  proof.toDays - (extensionEnd hol paid).toDays

/-- Source: Regulamento 944/2023 [decreto] art. 6 n.º 2 a) ii) (vigor 2026-01-01). Interest days, alternative reading: from the end of the 120-day period until full proof (interest at the tax-debt rate on the unproven part). -/
def interestDaysAlt (paid proof : Date) : Nat :=
  proof.toDays - (uncoveredProofDeadline paid).toDays

/-- Finding (depends on the reading): if interest runs from the end of the additional period, none
is due within it. -/
theorem literal_interest_zero_within_extension (hol : List Date) (paid proof : Date)
    (h : proof.toDays ≤ (extensionEnd hol paid).toDays) : interestDaysLiteral hol paid proof = 0 := by
  unfold interestDaysLiteral; omega

/-- Finding (depends on the reading): payment on 2025-03-03, proof on 2025-07-31, inside the
extension that ends on 2025-08-12. No interest if it runs from the end of the additional period; 30
days of interest, and no defect, if it runs from the end of the 120 days. -/
theorem interest_readings_differ :
    extensionEnd [] ⟨2025, 3, 3⟩ = ⟨2025, 8, 12⟩ ∧
    interestDaysLiteral [] ⟨2025, 3, 3⟩ ⟨2025, 7, 31⟩ = 0 ∧
    interestDaysAlt ⟨2025, 3, 3⟩ ⟨2025, 7, 31⟩ = 30 := by decide +kernel

/-- Source: Regulamento 944/2023 [decreto] art. 6 n.º 2 a) iii) (vigor 2026-01-01). The covered remainder must be proved by the earliest of: PTRF submission, 31 December three years after the payment year, end of the eligibility period (same rule for PTAP, b) ii)). -/
def coveredProofDeadline (paid : Date) (ptrfSubmission : Option Date) (eligibilityEnd : Date) : Date :=
  let threeYears : Date := ⟨paid.y + 3, 12, 31⟩
  let d := minDate threeYears eligibilityEnd
  match ptrfSubmission with
  | some s => minDate s d
  | none => d

/-- Source: Regulamento 944/2023 [decreto] art. 6 n.º 2 a) iv) (vigor 2026-01-01). PTA-Garantia guarantee reduced as the advance is proved, on the beneficiary's request, with the managing authority's agreement and no sign of default. -/
def guaranteeReductionAllowed (requested agreed riskOfDefault : Bool) : Bool :=
  requested && agreed && !riskOfDefault

/-- Source: Regulamento 944/2023 [decreto] art. 6 n.º 2 b) i) (vigor 2026-01-01). The PTAP must be at least partly proved within 180 calendar days of payment. -/
def ptapPartialProofOk (paid : Date) (provedBy : Date → Cents) : Bool :=
  decide (0 < provedBy (paid.addDays 180))

/-- Source: Regulamento 944/2023 [decreto] art. 6 n.º 2 c) ii) (vigor 2026-01-01). PTA-Fatura not proved within 30 business days: the whole advance is recovered; n.º 3: further payments to the operation and to the beneficiary's other operations are withheld. -/
def invoiceDefault (hol : List Date) (paid : Date) (proof : Option Date) (advance : Cents) : Cents × Bool :=
  let late := match proof with
    | some p => decide (ptaInvoiceProofDeadline hol paid < p)
    | none => true
  if late then (advance, true) else (0, false)

/-- Source: Regulamento 944/2023 [decreto] art. 6 n.º 4 (vigor 2026-01-01). PTRF due within 45 business days of financial completion or, when the call so provides, up to 90; extendable on justified request accepted by the authority. -/
def ptrfDeadline (hol : List Date) (completion : Date) (callDays : Option Nat) (extension : Nat) : Date :=
  addBusinessDays hol completion ((match callDays with | some k => min k 90 | none => 45) + extension)

/-- Source: Regulamento 944/2023 [decreto] art. 6 n.º 6 (vigor 2026-01-01). Real-cost PTRI/PTRF: expenditure declaration by a ROC; a certified accountant suffices when approved eligible investment < EUR 200 000 or no legal audit duty. -/
def accountantMaySign (eligibleInvestment : Cents) (subjectToLegalAudit : Bool) : Bool :=
  decide (eligibleInvestment < 20000000) || !subjectToLegalAudit

/-! ## Regulamento 944/2023 arts. 7 and 8 -/

/-- Source: Regulamento 944/2023 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Payment may be suspended when not due or documents missing (a), an irregularity investigation is open (b), or a case of art. 29 DL 20-A/2023 applies (c). -/
def mayBeSuspended (notDueOrDocsMissing investigation art29Case : Bool) : Bool :=
  notDueOrDocsMissing || investigation || art29Case

/-- Source: Regulamento 944/2023 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Payment within 6 business days of receipt of the payment order, provided cash is available, tax/social-security and EU-funds status are regular and no suspension decision exists. -/
def paymentDue (hol : List Date) (orderReceived : Date) (cash taxSsRegular euFundsRegular suspended : Bool) :
    Option Date :=
  if cash && taxSsRegular && euFundsRegular && !suspended then some (addBusinessDays hol orderReceived 6) else none

/-- Source: Regulamento 944/2023 [decreto] art. 8 a) (vigor 1900-01-01). Leasing: capital in eligible future rents paid in the PTRF against a bank or mutual guarantee; public entities without administrative and financial autonomy are exempt. -/
def leaseCapitalPayable (guaranteeGiven publicWithoutAutonomy : Bool) : Bool :=
  guaranteeGiven || publicWithoutAutonomy

/-- Source: Regulamento 944/2023 [decreto] art. 8 b) (vigor 1900-01-01). Proof of the rents of each year at the end of each of the two years after the last paid invoice. -/
def leaseProofDates (lastInvoice : Date) : List Date :=
  [⟨lastInvoice.y + 1, lastInvoice.m, lastInvoice.d⟩, ⟨lastInvoice.y + 2, lastInvoice.m, lastInvoice.d⟩]

/-- Source: Regulamento 944/2023 [decreto] art. 8 b)-c) (vigor 1900-01-01). Guarantee still held: reduced by validated rents, released once all eligible rents are verified. -/
def leaseGuaranteeHeld (guarantee eligibleRents validatedRents : Cents) : Cents :=
  if eligibleRents ≤ validatedRents then 0 else max (guarantee - validatedRents) 0

/-! ## RCM 95-A/2015 (Regimento do Conselho de Ministros) -/

/-- Source: RCM 95-A/2015 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Valid meeting: a majority of the voting members present. -/
def quorum (present voting : Nat) : Bool := decide (voting < 2 * present)

inductive DecisionMode
  | consensus
  | vote
  deriving DecidableEq, Repr

/-- Source: RCM 95-A/2015 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Decisions by consensus unless the PM puts them to a vote, then two thirds of the members with a vote (n.º 3: PM, ministers and qualifying secretaries of state). -/
def approved (mode : DecisionMode) (consensus : Bool) (present votesFor voting : Nat) : Bool :=
  quorum present voting &&
  match mode with
  | .consensus => consensus
  | .vote => decide (2 * voting ≤ 3 * votesFor)

theorem tie_never_passes (present f voting : Nat) (hv : 0 < voting) (htie : 2 * f ≤ voting) :
    approved .vote false present f voting = false := by
  simp [approved]; intro _; omega

theorem vote_implies_quorum (f voting present : Nat) (hv : 0 < voting) (hf : f ≤ present)
    (h : 2 * voting ≤ 3 * f) : quorum present voting = true := by
  simp [quorum]; omega

/-- Source: RCM 95-A/2015 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Written deliberation (PM and each minister via the Government network) allowed in urgency or exceptional public interest, with the majority of n.º 2. -/
def writtenDeliberationValid (urgencyOrExceptional : Bool) (writtenFor voting : Nat) : Bool :=
  urgencyOrExceptional && decide (2 * voting ≤ 3 * writtenFor)

/-- Source: RCM 95-A/2015 [corpo] art. 6 n.º 7 (vigor 1900-01-01). Proponents may withdraw a draft until it is deliberated or put to vote. -/
def mayWithdraw (deliberatedOrVoted : Bool) : Bool := !deliberatedOrVoted

/-- Source: RCM 95-A/2015 [corpo] art. 6 n.º 6 (vigor 1900-01-01). A draft approved with reservation of final wording admits formal or legistic changes only, not substantial ones. -/
def reservedDraftChangeOk (substantial : Bool) : Bool := !substantial

/-- Source: RCM 95-A/2015 [corpo] art. 9 n.º 3 (vigor 2019-03-09). Ministerial signatures within
three days of approval, and not before it: n.º 2 collects them «nos diplomas aprovados»; n.º 4: in
urgency at the approving meeting itself. -/
def signatureTimely (approvedOn signed : Date) (urgentAtMeeting : Bool) : Bool :=
  if urgentAtMeeting then decide (signed = approvedOn)
  else decide (approvedOn ≤ signed) && decide (signed ≤ approvedOn.addDays 3)

/-- Approved on 10 September 2026: signed on that day it is in time, on the 9th it is not. -/
example : signatureTimely ⟨2026, 9, 10⟩ ⟨2026, 9, 10⟩ false = true ∧
    signatureTimely ⟨2026, 9, 10⟩ ⟨2026, 9, 9⟩ false = false := by decide +kernel

/-- Source: RCM 95-A/2015 [corpo] art. 22 n.º 1 (vigor 1900-01-01). The Foreign Minister informs the competent ministers of the transposition deadline within eight days of publication in the OJEU. -/
def transpositionNoticeDeadline (ojPublication : Date) : Date := ojPublication.addDays 8

/-- Source: RCM 95-A/2015 [corpo] art. 22 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Transposition drafts sent for scheduling at least six months
before the end of the transposition period, save exceptional situations. -/
def transpositionDraftTimely (submitted transpositionEnd : Date) (exceptional : Bool) : Bool :=
  exceptional || decide (submitted ≤ mesesAntes transpositionEnd 6)

/-- Sent on 31 August for a period that ends on 28 February: the last day was 28 August. -/
example :
    transpositionDraftTimely ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ false = false := by decide

/-- Source: RCM 95-A/2015 [corpo] art. 31 n.º 1-2 (vigor 2017-03-29). The opinion request must be made by the date the draft is presented; without it the draft is rejected and returned. -/
def draftAccepted (requestDate : Option Date) (presented : Date) : Bool :=
  match requestDate with
  | some r => decide (r ≤ presented)
  | none => false

/-- Source: RCM 95-A/2015 [corpo] art. 31 n.º 3 (vigor 2017-03-29). Opinions due within 8 days, or 3 in urgency, from the request; exceptionally extendable. -/
def opinionDeadline (requested : Date) (urgent : Bool) (extension : Nat) : Date :=
  requested.addDays ((if urgent then 3 else 8) + extension)

/-- Source: RCM 95-A/2015 [corpo] art. 31 n.º 4-5 (vigor 2017-03-29). After the deadline the proponent may send the draft to circulation, but the Foreign Affairs, Presidency and Finance opinions remain required up to the start of the meeting. -/
def mayCirculateWithoutOpinion (requested today : Date) (urgent : Bool) (extension : Nat) : Bool :=
  decide (opinionDeadline requested urgent extension < today)

/-- Source: RCM 95-A/2015 [corpo] art. 31 n.º 6 (vigor 2017-03-29). The art. 29 n.º 1 opinion is issued after the impact report is sent and up to eight days before the meeting of secretaries of state. -/
def impactOpinionTimely (reportSent issued rseMeeting : Date) : Bool :=
  decide (reportSent ≤ issued) && decide (issued.addDays 8 ≤ rseMeeting)

inductive RegionalBody
  | assembly
  | government
  deriving DecidableEq, Repr

/-- Source: RCM 95-A/2015 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Hearing period of the autonomous regions: 20 days for the Legislative Assembly, 15 for the Regional Government, 10 in urgency. -/
def hearingDays (body : RegionalBody) (urgent : Bool) : Nat :=
  if urgent then 10 else match body with | .assembly => 20 | .government => 15

/-- Source: RCM 95-A/2015 [corpo] art. 32 n.º 4 (vigor 1900-01-01). Approval in general may precede the end of the hearing period when justified; final approval only after it has run. -/
def finalApprovalAllowed (hearingRequested approval : Date) (body : RegionalBody) (urgent : Bool) : Bool :=
  decide (hearingRequested.addDays (hearingDays body urgent) ≤ approval)

/-- Source: RCM 95-A/2015 [corpo] art. 35 (vigor 2019-03-09). Circulation for at least 15 days (n.º 1, extendable), shortened or dispensed by the Minister of the Presidency in exceptional urgency (n.º 3). -/
def circulationComplete (start scheduling : Date) (extension : Nat) (urgencyDispensedOrShortened : Bool) : Bool :=
  urgencyDispensedOrShortened || decide (start.addDays (15 + extension) ≤ scheduling)

/-! ## Decreto 12704/1926 (Escola Militar) -/

inductive Course
  | infantry
  | artillery
  | cavalry
  | militaryEngineering
  | militaryAdministration
  | artilleryComplementary
  deriving DecidableEq, Repr

/-- Source: Decreto 12704/1926 [decreto] art. 4 (vigor 1930-09-27). Course length in years. -/
def courseYears : Course → Nat
  | .infantry => 3
  | .artillery => 4
  | .cavalry => 3
  | .militaryEngineering => 4
  | .militaryAdministration => 3
  | .artilleryComplementary => 1

/-- Source: Decreto 12704/1926 [decreto] art. 4 § único (vigor 1930-09-27). Maximum years to finish: length plus one year of tolerance, except the complementary artillery course. -/
def maxYearsToFinish (c : Course) : Nat :=
  courseYears c + (if c = .artilleryComplementary then 0 else 1)

/-- Source: Decreto 12704/1926 [decreto] art. 20 (vigor 1930-09-27). Age limit: not having turned 22 (cavalry, infantry, administration) or 24 (artillery, engineering) by 20 October of the enrolment year. -/
def ageLimit : Course → Option Nat
  | .infantry | .cavalry | .militaryAdministration => some 22
  | .artillery | .militaryEngineering => some 24
  | .artilleryComplementary => none

/-- Has turned `n` by date `d` (birthday on the same calendar day). -/
def turnedBy (birth : Date) (n : Nat) (d : Date) : Bool := decide ((⟨birth.y + n, birth.m, birth.d⟩ : Date) ≤ d)

/-- Candidate facts for art. 20. -/
structure Candidate where
  birth : Date
  goodConduct : Bool
  /-- A)–C) 3.º: complete liceu science course or Colégio Militar; D) 3.º: the commerce course. -/
  schoolCourse : Bool
  /-- A)–C) 4.º: the listed university or IST disciplines. -/
  disciplines : Bool
  /-- Engineering, until the 1933 competition: the university certificates required by the earlier text. -/
  oldCertificates : Bool
  boardApproved : Bool
  heightMm : Nat
  deriving Repr

/-- Source: Decreto 12704/1926 [decreto] art. 20 (vigor 1930-09-27). Admission to the competition for the course: age, conduct, schooling, disciplines (not D), board approval, height at least 1.58 m; § único: engineering may use the old certificates until the 1933 competition inclusive. -/
def admissible (c : Course) (x : Candidate) (enrolYear : Nat) : Bool :=
  match ageLimit c with
  | none => false
  | some n =>
    !turnedBy x.birth n ⟨enrolYear, 10, 20⟩ && x.goodConduct && x.schoolCourse &&
    (c = .militaryAdministration ||
      x.disciplines || (c = .militaryEngineering && enrolYear ≤ 1933 && x.oldCertificates)) &&
    x.boardApproved && decide (1580 ≤ x.heightMm)

theorem turnedBy_mono (b d : Date) (h : turnedBy b 24 d = true) : turnedBy b 22 d = true := by
  simp [turnedBy] at *
  show Date.key _ ≤ Date.key _
  have : Date.key ⟨b.y + 24, b.m, b.d⟩ ≤ Date.key d := h
  simp [Date.key] at *; omega

/-- A candidate born on 20 October turns the age on the cut-off day and is excluded. -/
theorem birthday_on_cutoff_excluded :
    turnedBy ⟨1909, 10, 20⟩ 22 ⟨1931, 10, 20⟩ = true ∧ turnedBy ⟨1909, 10, 21⟩ 22 ⟨1931, 10, 20⟩ = false := by
  decide

/-- Source: Decreto 12704/1926 [decreto] art. 21 (vigor 1900-01-01). The number of students to admit next year is published by 30 June each year. -/
def admissionsPublishedOnTime (year : Nat) (published : Date) : Bool := decide (published ≤ ⟨year, 6, 30⟩)

/-- Source: Decreto 12704/1926 [decreto] art. 35 (vigor 1927-05-23). Masters of gymnastics/fencing and of riding leave their functions on reaching lieutenant-colonel or ten years after appointment. -/
def masterContinues (reachedLtColonel : Bool) (appointed today : Date) : Bool :=
  !reachedLtColonel && decide (today < ⟨appointed.y + 10, appointed.m, appointed.d⟩)

/-- Source: Decreto 12704/1926 [decreto] art. 36 (vigor 1927-05-23). Assistant instructors leave on reaching major or completing ten years of service at the School. -/
def assistantContinues (reachedMajor : Bool) (yearsAtSchool : Nat) : Bool :=
  !reachedMajor && decide (yearsAtSchool < 10)

/-! ## DLR 15/2014/A (Azores agricultural and fishing diesel) -/

/-- A light vehicle. -/
structure Vehicle where
  goods : Bool
  mixed : Bool
  openBox : Bool
  cc : Nat
  grossKg : Nat
  deriving Repr

/-- Source: DLR 15/2014/A [corpo] art. 3 (vigor 1900-01-01). Light goods vehicle with open box, ≤ 3000 cc, ≤ 3500 kg gross, used exclusively in agriculture, may use agricultural diesel. -/
def agriVehicleAuthorised (v : Vehicle) (exclusivelyAgricultural : Bool) : Bool :=
  v.goods && v.openBox && decide (v.cc ≤ 3000) && decide (v.grossKg ≤ 3500) && exclusivelyAgricultural

inductive AgriApplicant
  | farmerVehicleOwner
  | farmerOrForesterMachineOwner
  | machineHirer
  deriving DecidableEq, Repr

/-- Source: DLR 15/2014/A [corpo] art. 4 (vigor 1900-01-01). Beneficiaries: owners of art. 3 vehicles (a), owners of working, fully used machines employed only in farming/forestry (b), proven machine hirers (c); n.º 2: farmers and foresters need registration of the machines. -/
def agriBeneficiary (k : AgriApplicant) (vehicleOk machineGoodFullyUsedExclusive hirerProof registered : Bool) : Bool :=
  match k with
  | .farmerVehicleOwner => vehicleOk && registered
  | .farmerOrForesterMachineOwner => machineGoodFullyUsedExclusive && registered
  | .machineHirer => hirerProof

/-- Source: DLR 15/2014/A [corpo] art. 4-A (vigor 2017-08-08). Light goods or mixed vehicles, ≤ 3000 cc, ≤ 3500 kg gross, needed for fishing, may use fishing diesel. -/
def fishVehicleAuthorised (v : Vehicle) (neededForFishing : Bool) : Bool :=
  (v.goods || v.mixed) && decide (v.cc ≤ 3000) && decide (v.grossKg ≤ 3500) && neededForFishing

theorem agri_vehicle_fits_fishing_dims (v : Vehicle) (h : agriVehicleAuthorised v true = true) :
    fishVehicleAuthorised v true = true := by
  simp [agriVehicleAuthorised, fishVehicleAuthorised] at *
  simp [h]

/-- Source: DLR 15/2014/A [corpo] art. 5 (vigor 2017-08-08). Fishing beneficiaries: owners/operators of vessels licensed for sea fishing other than recreational, on application (a), and their support vehicles (b); n.º 3: access depends on auction landing records. -/
def fishBeneficiary (licensedVessel recreational applied landingRecords : Bool) : Bool :=
  licensedVessel && !recreational && applied && landingRecords

/-- Source: DLR 15/2014/A [corpo] art. 9 n.º 2 d) (vigor 1900-01-01). The card must be returned within five business days of the conditions ceasing. -/
def cardReturnDeadline (hol : List Date) (ceased : Date) : Date := addBusinessDays hol ceased 5

/-- Source: DLR 15/2014/A [corpo] art. 9 n.º 3-4 (vigor 1900-01-01). Grounds to revoke the benefit: breach of its conditions (including other use or unauthorised equipment), of the n.º 2 obligations, or of the award conditions. -/
def revocationGround (otherUse unauthorisedEquipment obligationBreached awardConditionsBreached : Bool) : Bool :=
  otherUse || unauthorisedEquipment || obligationBreached || awardConditionsBreached

/-! ## DLR 13/2021/M art. 12 -/

/-- Source: DLR 13/2021/M [decreto] art. 12 n.º 3 (vigor 1900-01-01). Entry to the Técnico de Apoio à Infância career (complexity grade 2): 12th year plus a specific childcare course. -/
def childcareTechEntry (year12 specificCourse : Bool) : Bool := year12 && specificCourse

/-- Source: DLR 13/2021/M [decreto] art. 12 n.º 4 (vigor 1900-01-01). The probation period lasts 180 days: last day of probation. -/
def probationEnd (start : Date) : Date := start.addDays 179

/-- Source: DLR 13/2021/M [decreto] art. 12 n.º 5 (vigor 1900-01-01). The single category has eight pay positions (anexo II). -/
def validPayPosition (p : Nat) : Bool := decide (1 ≤ p) && decide (p ≤ 8)

end Law.Acts.Varios.P1967
