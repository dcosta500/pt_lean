import Law.Common

/-!
# DL 297/97 — bases of the Mitrena shipyard concession (batch 007)

Articles formalized (all from the annex, "bases da concessão"):
* Base V — 30-year term, expiry at 24h of the 30th anniversary of signature; extension only by written
  agreement or dispute-resolution decision; deadlines of 3 years (declare interest) and 18 months
  (conclude negotiation) before the end of the term.
* Base VI — concessionaire requirements (seat in Portugal, sociedade anónima, minimum capital
  5000000000$00), capital reduction needs consent, encumbrance of control shares needs authorization
  on pain of nullity, definition of "controlo" (≥ 51 % of voting capital + effective power to appoint the
  majority of the board).
* Base X — public funding = 2/3 of the planned investment, capped at 10000000000$00 (Dec. 1996 prices).
* Base XVI — joint inspection lasting at most 10 working days after the reconstruction works.
* Base XVII — operation deadline 2000-12-31 (24h), best-efforts target 2000-09-30; start of operation
  and reception require the homologated favourable inspection report.
* Base XXVII — contractual fines between 1000000$00 and 50000000$00 for culpable breach; per day of delay.
* Base XXIX — rescue (resgate): public interest, notice ≥ 1 year, after 2/3 of the term.
* Base XXXIX n.º 2 — insurance policies updated within 10 days of signature of the addendum naming a
  new concedente.

Modelling choices:
* Money is kept in escudos (`Escudos := Int`, whole escudos), as the text states it; no euro conversion.
* Dates use `Law.Date`. "30.º aniversário" is computed by adding 360 months; a signature on 29 February
  has no anniversary day in a non-leap 30th year — we clamp to the last day of the month (note, not a
  finding: the contract date is fixed and the statute does not say).
* Base V n.º 4 deadlines are "até três anos / 18 meses antes do termo": computed by subtracting months
  from the expiry date (same clamping).
* Base XXIX n.º 1: "mediante notificação ... com a antecedência mínima de um ano, a partir do momento em
  que tenham decorrido pelo menos dois terços do prazo". Two readings: (A) the notice itself may only be
  sent once 2/3 of the term (240 months) has elapsed, so the earliest rescue is at month 252;
  (B) the rescue may only take effect after 2/3 of the term, notice ≥ 12 months before, earliest at
  month 240. `resgate_readings_differ` gives the exact case. Ambiguity noted, not claimed as a finding.
* Base XXVII: per-day fines for delay are not capped in total by the 50000000$00 maximum
  (`delay_total_exceeds_max`); the text says so expressly ("por cada dia de atraso"), so this is a note.
* Judgment inputs (public interest, culpa, gravity) are `Bool` parameters.

Notes:
* Base X n.º 2 says the funding limit is "sem prejuízo do disposto no n.º 2 da base XXIX" — consistent:
  on rescue the concedente assumes the subconcession and financing obligations (Base XXIX n.º 2), encoded
  as `rescueTransfersObligations`.
* Base XXXIX n.º 1 and n.º 3 are declarations of the original parties (no decidable rule); n.º 2 is
  formalized. Base XXIX n.º 3 (compensation computed under the contract) and Base XXVII n.º 3–4
  (exigibility, cumulation with other sanctions) only point to the contract / are encoded as flags.

Findings: none.
-/

namespace Law.Acts.DL_297_1997.P007
open Law

abbrev Escudos := Int

/-! ## Date helpers -/

/-- Add `k` months to a date, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` months from a date, clamping the day to the target month's length. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) - k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Base V — term -/

/-- Source: DL 297/1997 [anexo] art. Base V n.º 1 (vigor 1900-01-01). Term of the concession: 30 years (in months). -/
def termMonths : Nat := 30 * 12

/-- Source: DL 297/1997 [anexo] art. Base V n.º 1 (vigor 1900-01-01). Expiry day (until 24h): 30th anniversary of signature. -/
def expiryDate (signature : Date) : Date := addMonths signature termMonths

/-- Source: DL 297/1997 [anexo] art. Base V n.º 1 (vigor 1900-01-01). The concession is in force on day `t` iff
signature ≤ t ≤ expiry (expiry at 24h of the anniversary, so the anniversary day itself is included), unless extended. -/
def inForce (signature t : Date) : Bool := decide (signature ≤ t) && decide (t ≤ expiryDate signature)

/-- Source: DL 297/1997 [anexo] art. Base V n.º 2 (vigor 1900-01-01). Extension only by written agreement of both
parties or by a decision in the dispute-resolution process. -/
def extensionAllowed (writtenAgreementBoth disputeDecision : Bool) : Bool :=
  writtenAgreementBoth || disputeDecision

/-- Source: DL 297/1997 [anexo] art. Base V n.º 4 (vigor 1900-01-01). Last day for the parties to state interest in
extension: three years before the end of the term. -/
def interestDeadline (signature : Date) : Date := subMonths (expiryDate signature) 36

/-- Source: DL 297/1997 [anexo] art. Base V n.º 4 (vigor 1900-01-01). If interest is declared, negotiation must be
concluded by 18 months before the end of the term. -/
def negotiationDeadline (signature : Date) : Date := subMonths (expiryDate signature) 18

/-- Source: DL 297/1997 [anexo] art. Base V n.º 4 (vigor 1900-01-01). Communication timely iff on or before the
interest deadline; negotiation timely iff concluded on or before the negotiation deadline. -/
def baseVTimely (signature communication conclusion : Date) : Bool :=
  decide (communication ≤ interestDeadline signature) && decide (conclusion ≤ negotiationDeadline signature)

example : expiryDate ⟨1997, 11, 15⟩ = ⟨2027, 11, 15⟩ := by decide
example : interestDeadline ⟨1997, 11, 15⟩ = ⟨2024, 11, 15⟩ := by decide
example : negotiationDeadline ⟨1997, 11, 15⟩ = ⟨2026, 5, 15⟩ := by decide

/-- A 29 February signature has no exact 30th anniversary (e.g. 1996 → 2026 is not leap): clamped to 28 Feb. -/
theorem leap_day_anniversary_clamped : expiryDate ⟨1996, 2, 29⟩ = ⟨2026, 2, 28⟩ := by decide

/-- Without written agreement or dispute decision the term cannot be extended. -/
theorem no_extension_otherwise : extensionAllowed false false = false := rfl

/-! ## Base VI — concessionaire -/

/-- Source: DL 297/1997 [anexo] art. Base VI n.º 1 (vigor 1900-01-01). Minimum share capital: 5000000000$00. -/
def minCapital : Escudos := 5000000000

/-- Source: DL 297/1997 [anexo] art. Base VI n.º 1 (vigor 1900-01-01). Standing requirements during the whole concession. -/
def concessionaireCompliant (seatInPortugal isSociedadeAnonima : Bool) (capital : Escudos) : Bool :=
  seatInPortugal && isSociedadeAnonima && decide (minCapital ≤ capital)

/-- Source: DL 297/1997 [anexo] art. Base VI n.º 2 (vigor 1900-01-01). A capital reduction is lawful only with the
concedente's prior consent (and, by n.º 1, it may never go below the minimum). -/
def capitalReductionLawful (newCapital : Escudos) (priorConsent : Bool) : Bool :=
  priorConsent && decide (minCapital ≤ newCapital)

/-- Source: DL 297/1997 [anexo] art. Base VI n.º 5 (vigor 1900-01-01). "Controlo": holders that acquired the SETENAVE
shares by direct award hold ≥ 51 % of voting capital (milli-percent) and can effectively appoint the board majority. -/
def hasControl (votingShare : Rate) (canAppointBoardMajority : Bool) : Bool :=
  decide (51000 ≤ votingShare) && canAppointBoardMajority

/-- Source: DL 297/1997 [anexo] art. Base VI n.º 3 (vigor 1900-01-01). An encumbrance of shares acquired in the
privatisation, or needed to keep control, is valid only with the concedente's authorization (else null). -/
def encumbranceValid (acquiredInPrivatisation neededForControl authorized : Bool) : Bool :=
  if acquiredInPrivatisation || neededForControl then authorized else true

/-- Even with consent, the capital cannot be reduced below the n.º 1 minimum. -/
theorem consent_not_enough (c : Escudos) (h : c < minCapital) : capitalReductionLawful c true = false := by
  unfold capitalReductionLawful; simp [Int.not_le.mpr h]

/-! ## Base X — public funding -/

/-- Source: DL 297/1997 [anexo] art. Base X n.º 1 (vigor 1900-01-01). Funding cap: 10000000000$00 (Dec. 1996 prices). -/
def fundingCap : Escudos := 10000000000

/-- Source: DL 297/1997 [anexo] art. Base X n.º 1 (vigor 1900-01-01). Public funds = 2/3 of the planned investment,
at most the cap (exact: compared as 3·funding). Returned in escudos, floored. -/
def publicFunding (investment : Escudos) : Escudos := min (2 * investment / 3) fundingCap

/-- The cap binds exactly from an investment of 15000000000$00. -/
theorem cap_binds_iff (i : Escudos) : publicFunding i = fundingCap ↔ 15000000000 ≤ i := by
  unfold publicFunding fundingCap; unfold Escudos at *; constructor <;> intro h <;> omega

/-- Funding is monotone in the investment. -/
theorem funding_monotone (a b : Escudos) (h : a ≤ b) : publicFunding a ≤ publicFunding b := by
  unfold publicFunding fundingCap; unfold Escudos at *; omega

/-- Source: DL 297/1997 [anexo] art. Base X n.º 2 (vigor 1900-01-01). No other financing liability of the concedente,
except the obligations it assumes on rescue (Base XXIX n.º 2) and those preserved by Base XXXII n.º 1 (input flag). -/
def concedenteFinancingLiable (isBaseXFunding isRescueTransfer isBaseXXXII1 : Bool) : Bool :=
  isBaseXFunding || isRescueTransfer || isBaseXXXII1

/-! ## Base XVI / XVII — inspection and start of operation -/

/-- Source: DL 297/1997 [anexo] art. Base XVI (vigor 1900-01-01). After completion of the works the concessionaire
must request a joint inspection, lasting at most 10 working days, with a report signed by both. -/
def inspectionCompliant (requested : Bool) (workingDaysTaken : Nat) (reportSignedByBoth : Bool) : Bool :=
  requested && decide (workingDaysTaken ≤ 10) && reportSignedByBoth

/-- Source: DL 297/1997 [anexo] art. Base XVII n.º 1 (vigor 1900-01-01). Hard deadline for start of operation (until 24h). -/
def operationDeadline : Date := ⟨2000, 12, 31⟩

/-- Source: DL 297/1997 [anexo] art. Base XVII n.º 1 (vigor 1900-01-01). Best-efforts target date. -/
def operationTarget : Date := ⟨2000, 9, 30⟩

/-- Source: DL 297/1997 [anexo] art. Base XVII n.º 1 (vigor 1900-01-01). Start of operation on time. -/
def operationOnTime (start : Date) : Bool := decide (start ≤ operationDeadline)

/-- Source: DL 297/1997 [anexo] art. Base XVII n.º 2 (vigor 1900-01-01). Start of operation needs MEPAT
authorization by homologation of the inspection report; n.º 3: reception = favourable homologated report. -/
def operationAuthorized (reportFavourable homologatedByMEPAT : Bool) : Bool :=
  reportFavourable && homologatedByMEPAT

/-- Missing the best-efforts target is not by itself a breach of the n.º 1 deadline. -/
theorem target_miss_not_late : operationOnTime ⟨2000, 11, 15⟩ = true ∧ ¬ (⟨2000, 11, 15⟩ : Date) ≤ operationTarget := by
  decide

/-! ## Base XXVII — contractual fines -/

/-- Source: DL 297/1997 [anexo] art. Base XXVII n.º 1 (vigor 1900-01-01). Minimum fine 1000000$00. -/
def fineMin : Escudos := 1000000
/-- Source: DL 297/1997 [anexo] art. Base XXVII n.º 1 (vigor 1900-01-01). Maximum fine 50000000$00. -/
def fineMax : Escudos := 50000000

/-- Source: DL 297/1997 [anexo] art. Base XXVII n.º 1 (vigor 1900-01-01). A fine amount fixed by gravity is valid iff
the breach is culpable and the amount lies in [1000000, 50000000]. -/
def fineValid (culpable : Bool) (amount : Escudos) : Bool :=
  culpable && decide (fineMin ≤ amount) && decide (amount ≤ fineMax)

/-- Source: DL 297/1997 [anexo] art. Base XXVII n.º 2 (vigor 1900-01-01). For delay the fine applies per day of delay;
otherwise once. `none` = no fine (not culpable or amount out of range). -/
def fineTotal (culpable : Bool) (amount : Escudos) (delayDays : Option Nat) : Option Escudos :=
  if fineValid culpable amount then
    match delayDays with
    | some d => some (amount * d)
    | none => some amount
  else none

/-- No fine without culpa. -/
theorem no_fine_without_culpa (a : Escudos) (d : Option Nat) : fineTotal false a d = none := by
  simp [fineTotal, fineValid]

/-- Per-day delay fines are not capped in total by the n.º 1 maximum: 51 days at the minimum exceed it. -/
theorem delay_total_exceeds_max : ∃ t, fineTotal true fineMin (some 51) = some t ∧ fineMax < t :=
  ⟨51000000, by decide, by decide⟩

/-! ## Base XXIX — rescue -/

/-- Source: DL 297/1997 [anexo] art. Base XXIX n.º 1 (vigor 1900-01-01). Two thirds of the term, in months. -/
def twoThirdsTermMonths : Nat := 2 * termMonths / 3

/-- Source: DL 297/1997 [anexo] art. Base XXIX n.º 1 (vigor 1900-01-01). Reading A: the notice (month since signature)
may only be sent after 2/3 of the term; rescue takes effect ≥ 12 months after notice, within the term. -/
def rescueLawfulA (publicInterest : Bool) (noticeMonth effectMonth : Nat) : Bool :=
  publicInterest && decide (twoThirdsTermMonths ≤ noticeMonth) && decide (noticeMonth + 12 ≤ effectMonth)
    && decide (effectMonth ≤ termMonths)

/-- Source: DL 297/1997 [anexo] art. Base XXIX n.º 1 (vigor 1900-01-01). Reading B: the rescue may take effect only
after 2/3 of the term, with notice ≥ 12 months before. -/
def rescueLawfulB (publicInterest : Bool) (noticeMonth effectMonth : Nat) : Bool :=
  publicInterest && decide (twoThirdsTermMonths ≤ effectMonth) && decide (noticeMonth + 12 ≤ effectMonth)
    && decide (effectMonth ≤ termMonths)

/-- Source: DL 297/1997 [anexo] art. Base XXIX n.º 2 (vigor 1900-01-01). On rescue the concedente takes over all the
concessionaire's rights and obligations under the subconcession contract and financing documents. -/
def rescueTransfersObligations (rescued : Bool) : Bool := rescued

/-- Reading A is stricter than reading B. -/
theorem readingA_implies_B (p : Bool) (n e : Nat) (h : rescueLawfulA p n e = true) : rescueLawfulB p n e = true := by
  cases p <;> simp [rescueLawfulA, rescueLawfulB, twoThirdsTermMonths, termMonths] at * <;> omega

/-- The readings differ: notice at month 230, effect at month 242 (≈ year 20) is lawful only under reading B. -/
theorem resgate_readings_differ : rescueLawfulB true 230 242 = true ∧ rescueLawfulA true 230 242 = false := by decide

/-- Earliest effective rescue: month 252 under reading A, month 240 under reading B. -/
theorem earliest_rescue :
    (∀ n e, rescueLawfulA true n e = true → 252 ≤ e) ∧ rescueLawfulA true 240 252 = true ∧
    (∀ n e, rescueLawfulB true n e = true → 240 ≤ e) ∧ rescueLawfulB true 228 240 = true := by
  refine ⟨?_, by decide, ?_, by decide⟩ <;> intro n e h <;>
    simp [rescueLawfulA, rescueLawfulB, twoThirdsTermMonths, termMonths] at h <;> omega

/-- No public interest, no rescue (either reading). -/
theorem no_rescue_without_interest (n e : Nat) : rescueLawfulA false n e = false ∧ rescueLawfulB false n e = false := by
  simp [rescueLawfulA, rescueLawfulB]

/-! ## Base XXXIX — insurance update -/

/-- Source: DL 297/1997 [anexo] art. Base XXXIX n.º 2 (vigor 2026-03-28). Insurance policies must be updated (new
co-insured) within 10 days of signature of the addendum naming a new concedente. -/
def insuranceUpdateDeadline (addendumSignature : Date) : Date := addendumSignature.addDays 10

/-- Source: DL 297/1997 [anexo] art. Base XXXIX n.º 2 (vigor 2026-03-28). Update on time. -/
def insuranceUpdateOnTime (addendumSignature update : Date) : Bool :=
  decide (update ≤ insuranceUpdateDeadline addendumSignature)

example : insuranceUpdateDeadline ⟨2026, 3, 28⟩ = ⟨2026, 4, 7⟩ := by decide

end Law.Acts.DL_297_1997.P007
