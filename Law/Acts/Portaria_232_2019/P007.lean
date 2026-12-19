import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 232/2019 (PDR 2020, conservation and improvement of forest genetic resources), batch 007

## Articles formalized
* [decreto] art. 3: definitions; the only decidable one, g) «povoamento florestal» (cover ≥ 10 %, area ≥ 0,5 ha,
  width ≥ 20 m), is encoded.
* [decreto] art. 7: operation eligibility (n.º 1 a)–c), start strictly after the application date), maximum duration of
  48 months and the content of the application (n.º 2), new operation on the same theme conditional on the previous
  one's targets (n.º 3), exclusion of actions already supported elsewhere (n.º 4).
* [decreto] art. 11: beneficiary obligations: the 5-year (3-year for SME investments) periods of f) and g) from the final
  payment, the 3-year document retention of j) (or a longer legal period), proof of start by a non-advance payment
  request (m), annual reports by 31 January and validation by 30 April (n), with extension (n.º 3), and the split of
  duties in partnerships (n.º 2).
* [decreto] art. 12: non-refundable grant of 100 % of eligible expense; indirect costs = 3 % of personnel costs;
  cap per application and species 100 000 €, 150 000 € for pinheiro-bravo.
* [decreto] art. 15: opinion within 45 working days, decision within 60 working days of the closing date, communication
  within 5 working days; missing documents as ground for non-approval.
* [decreto] art. 16: 30 working days to submit the acceptance term, lapse unless excused.
* [decreto] art. 17: 6 months to start, the approved period to conclude, both from the acceptance term, extendable.
* [decreto] art. 18: accepted payment means, advance ≤ 20 % of approved public expense against a 100 % guarantee,
  ≤ 4 non-advance requests per calendar year, last request within 90 days of the validation of the art. 11 n) report
  (extendable by IFAP), and at least 3 months before the PDR closing date in the closing year; n.º 9 exemption for
  indirect costs.
* [decreto] art. 21: control window from the acceptance term until one year after the last report.
* [decreto] art. 22: total return for breach of eligibility (n.º 3) or false information (n.º 5), 25 % reduction for
  missed mandatory selection criteria (n.º 6), revocation ground for unproven start (n.º 7).
* [decreto] art. 23: entry into force 12 days after publication (DR of 2019-07-24).

## Modelling choices and readings
* Money in `Cents`; the 3 % indirect-cost rate (art. 12 n.º 3) is applied exactly in units of 10⁻⁵ cent
  (`Law.scaled`), so all art. 12 amounts are in 10⁻⁵ cent.
* Working-day periods (art. 15, 16) use `Law.Prazos.addC` over a holiday calendar `Cal` (days are `Date.toDays`
  numbers), so the theorems hold for every calendar. Month/year periods use `Law.Prazos.addMonths`.
* Art. 16 does not say from when the 30 working days run: the start day is a parameter.
* Art. 18 n.º 6 "90 dias" is read as 90 calendar days (the portaria says "dias úteis" expressly elsewhere, art. 15, 16).
* Art. 18 n.º 8 "três meses antes" is computed by a local `subMonths` (corresponding day, clipped to month end).
* Art. 21 "último relatório de execução" is read as the last annual progress report of art. 11 n.º 1 n), o) (the final
  evaluation report is included in it); "um ano" is bounded below by 365 days.
* Art. 7 n.º 2 (≤ 48 months) is read as the planned duration stated in the application; art. 17 counts the conclusion
  period from the acceptance term. Judgment conditions (fit with art. 2 and PROGEN, previous targets met, "devidamente
  justificados") are `Bool` inputs.
* Art. 22 n.ºs 3, 7 ("suscetível de determinar") give grounds, not automatic effects: they are encoded as grounds.

## Findings
none.

## Notes (not findings)
* `lastRequest_within_control`: on the timely schedule (report delivered in year y, validated by 30 April of y), the
  last payment request deadline (validation + 90 days) always falls within 365 days of the report delivery, hence
  inside the art. 21 control window.
* `duration_readings_differ`: since the operation may start after the application but before acceptance (art. 7
  n.º 1 c), art. 17 n.º 1), an operation planned for 48 months and executed to the art. 17 deadline can span more than 48
  months from its actual start (57 months in the example). Art. 17 n.º 2 also allows extensions, so this is a reading
  note, not a conflict.
* `opinion_before_decision`, `communication_latest`: the 45-day opinion precedes the 60-day decision; the candidate is
  told at the latest 65 working days after the closing date.
* Art. 22 n.º 6 mentions "perda de majoração": the portaria grants a flat 100 % (art. 12 n.º 1), so no majoração exists
  here; harmless.
* All articles have vigor 1900-01-01 in the DB except art. 18 (2025-06-18).

## Left out
* Art. 3 definitions other than g) (classifications with no decidable condition).
* Art. 11 n.º 1 a)–e), h)–l) are plain duties: folded into `Bool` inputs; art. 22 n.º 2 (Anexo III reductions) and n.º 4
  (recovery under other acts) only refer elsewhere; art. 15 n.ºs 1, 4, 5 and art. 16 n.º 1 are procedural.
-/

namespace Law.Acts.Portaria_232_2019.P007

open Law Law.Prazos

/-! ## Art. 3 — definitions -/

/-- Source: Portaria 232/2019 [decreto] art. 3 g) (vigor 1900-01-01). «Povoamento florestal»: tree cover ≥ 10 % (milli-percent), area ≥ 0,5 ha (= 5 000 m²), width ≥ 20 m. -/
def isForestStand (cover : Rate) (areaM2 widthM : Nat) : Bool :=
  decide (10000 ≤ cover) && decide (5000 ≤ areaM2) && decide (20 ≤ widthM)

/-! ## Art. 7 — operation eligibility -/

structure Operation where
  fitsObjectivesAndProgen : Bool
  actionTypeArt8 : Bool
  speciesInProgen : Bool
  applicationDay : Nat
  startDay : Nat
  plannedMonths : Nat
  applicationContentComplete : Bool
  /-- `none`: no previous operation on the same theme; `some b`: previous targets met (`b`). -/
  previousSameTheme : Option Bool
  supportedElsewhere : Bool

/-- Source: Portaria 232/2019 [decreto] art. 7 n.ºs 1-4 (vigor 1900-01-01). Cumulative conditions a)-c) (start strictly after the application), ≤ 48 months with the required content, previous same-theme targets met, not supported by other aid. -/
def operationEligible (o : Operation) : Bool :=
  o.fitsObjectivesAndProgen && o.actionTypeArt8 && o.speciesInProgen &&
  decide (o.applicationDay < o.startDay) &&
  decide (o.plannedMonths ≤ 48) && o.applicationContentComplete &&
  o.previousSameTheme.getD true &&
  !o.supportedElsewhere

/-! ## Art. 11 — obligations -/

/-- Source: Portaria 232/2019 [decreto] art. 11 n.º 1 f), g) (vigor 1900-01-01). Keep the activity / do not lease or sell the trial plantations for 5 years (3 for SME investments) from the final payment. -/
def holdUntil (finalPayment : Date) (sme : Bool) : Date :=
  addMonths finalPayment (if sme then 36 else 60)

/-- Source: Portaria 232/2019 [decreto] art. 11 n.º 1 g) (vigor 1900-01-01). Leasing or selling the financed trial plantations within the period without prior authorisation of the managing authority is a breach. -/
def disposalBreach (disposal finalPayment : Date) (sme authorised : Bool) : Bool :=
  decide (disposal < holdUntil finalPayment sme) && !authorised

/-- Source: Portaria 232/2019 [decreto] art. 11 n.º 1 j) (vigor 1900-01-01). Keep documents 3 years from closure (or EC acceptance of the PDR closure declaration), or a longer national / state-aid period in years. -/
def keepDocsUntil (closure : Date) (longerYears : Option Nat) : Date :=
  addMonths closure (12 * max 3 (longerYears.getD 3))

/-- Source: Portaria 232/2019 [decreto] art. 11 n.º 1 n), n.º 3 (vigor 1900-01-01). Annual progress report on year y-1 due by 31 January of y, unless the manager extends it. -/
def reportDue (y : Nat) (extension : Option Date) : Date :=
  extension.getD ⟨y, 1, 31⟩

/-- Source: Portaria 232/2019 [decreto] art. 11 n.º 1 n) (vigor 1900-01-01). The managing authority validates, sends to IFAP and informs the beneficiary by 30 April of the same year. -/
def validationDue (y : Nat) : Date := ⟨y, 4, 30⟩

/-- Source: Portaria 232/2019 [decreto] art. 11 n.º 1 m), art. 17 (vigor 1900-01-01). Start of physical execution proven by a non-advance payment request submitted by the start deadline. -/
def startProven (startDeadline : Date) (firstNonAdvanceRequest : Option Date) : Bool :=
  match firstNonAdvanceRequest with
  | none => false
  | some d => decide (d ≤ startDeadline)

/-- Duties of art. 11 n.º 1, by letter. -/
inductive Duty | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o
  deriving DecidableEq, Repr

/-- Source: Portaria 232/2019 [decreto] art. 11 n.º 2 (vigor 1900-01-01). In partnerships, a)-l) bind every partner individually; m)-o) are ensured by the managing entity. -/
def bindsEachPartner : Duty → Bool
  | .m | .n | .o => false
  | _ => true

/-! ## Art. 12 — support -/

/-- Source: Portaria 232/2019 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Indirect costs (general expenses) = flat 3 % of personnel costs, in 10⁻⁵ cent. -/
def indirectCosts (personnel : Cents) : Int := scaled personnel 3000

/-- Source: Portaria 232/2019 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Cap per application and species: 100 000 €, pinheiro-bravo 150 000 €. -/
def speciesCap (pinheiroBravo : Bool) : Cents :=
  if pinheiroBravo then 15000000 else 10000000

/-- Source: Portaria 232/2019 [decreto] art. 12 n.ºs 1, 3, 4 (vigor 1900-01-01). Non-refundable grant for one species = 100 % of eligible expense (direct + 3 % indirect), capped; in 10⁻⁵ cent. -/
def speciesGrant (pinheiroBravo : Bool) (direct personnel : Cents) : Int :=
  min (direct * 100000 + indirectCosts personnel) (speciesCap pinheiroBravo * 100000)

/-- Source: Portaria 232/2019 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Grant of an application = sum of the per-species capped grants. Each entry: (pinheiro-bravo?, direct eligible, personnel). -/
def applicationGrant : List (Bool × Cents × Cents) → Int
  | [] => 0
  | (pb, dir, per) :: rest => speciesGrant pb dir per + applicationGrant rest

theorem speciesGrant_le_cap (pb : Bool) (d p : Cents) :
    speciesGrant pb d p ≤ speciesCap pb * 100000 := Int.min_le_right _ _

/-- Caps are per species: an application's grant is bounded by the sum of its species' caps. -/
theorem applicationGrant_le (l : List (Bool × Cents × Cents)) :
    applicationGrant l ≤ (l.map (fun x => speciesCap x.1 * 100000)).foldr (· + ·) 0 := by
  induction l with
  | nil => simp [applicationGrant]
  | cons x rest ih =>
    obtain ⟨pb, d, p⟩ := x
    simp only [applicationGrant, List.map, List.foldr]
    have := speciesGrant_le_cap pb d p
    omega

/-! ## Art. 15 — analysis and decision -/

/-- Source: Portaria 232/2019 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Opinion within 45 working days of the closing date for applications. -/
def opinionDeadline (C : Cal) (closing : Nat) : Nat := addC C.biz closing 45

/-- Source: Portaria 232/2019 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Decision within 60 working days of the closing date. -/
def decisionDeadline (C : Cal) (closing : Nat) : Nat := addC C.biz closing 60

/-- Source: Portaria 232/2019 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Communication within 5 working days of the decision. -/
def communicationDeadline (C : Cal) (decision : Nat) : Nat := addC C.biz decision 5

/-- Source: Portaria 232/2019 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Requested documents not delivered, or no reply, ground non-approval. -/
def nonApprovalGround (requested deliveredOrAnswered : Bool) : Bool := requested && !deliveredOrAnswered

theorem opinion_before_decision (C : Cal) (s : Nat) : opinionDeadline C s < decisionDeadline C s :=
  addC_strict C.biz s (by decide)

theorem communication_latest (C : Cal) (s : Nat) :
    communicationDeadline C (decisionDeadline C s) = addC C.biz s 65 := by
  unfold communicationDeadline decisionDeadline
  rw [← addC_add]

/-! ## Art. 16 — acceptance term -/

/-- Source: Portaria 232/2019 [decreto] art. 16 n.º 2 (vigor 1900-01-01). The approval lapses if the acceptance term is not submitted within 30 working days, unless a justified reason not imputable to the beneficiary is accepted by the managing authority. -/
def approvalLapses (C : Cal) (start : Nat) (submitted : Option Nat)
    (justified notImputable accepted : Bool) : Bool :=
  let late := match submitted with
    | none => true
    | some d => decide (addC C.biz start 30 < d)
  late && !(justified && notImputable && accepted)

/-! ## Art. 17 — execution periods -/

/-- Source: Portaria 232/2019 [decreto] art. 17 n.ºs 1, 2 (vigor 1900-01-01). Start within 6 months of the authenticated acceptance term, unless the manager authorises a later date. -/
def startDeadline (acceptance : Date) (extension : Option Date) : Date :=
  extension.getD (addMonths acceptance 6)

/-- Source: Portaria 232/2019 [decreto] art. 17 n.ºs 1, 2 (vigor 1900-01-01). Conclude within the period of the approved application, from the acceptance term, unless extended. -/
def concludeDeadline (acceptance : Date) (approvedMonths : Nat) (extension : Option Date) : Date :=
  extension.getD (addMonths acceptance approvedMonths)

/-- Note: a 48-month operation started after the application but before acceptance can run 57 months from its start. -/
theorem duration_readings_differ :
    addMonths ⟨2020, 2, 1⟩ 48 = ⟨2024, 2, 1⟩ ∧
    concludeDeadline ⟨2020, 11, 1⟩ 48 none = ⟨2024, 11, 1⟩ ∧
    addMonths ⟨2020, 2, 1⟩ 57 = ⟨2024, 11, 1⟩ := by decide

/-! ## Art. 18 — payment requests -/

inductive PayMeans | transfer | debit | cheque | other
  deriving DecidableEq, Repr

/-- Source: Portaria 232/2019 [decreto] art. 18 n.ºs 2, 3, 9 (vigor 2025-06-18). Only expenses paid by transfer, debit or cheque backed by a bank statement, except indirect costs (derived from personnel costs). -/
def expenseAccepted (indirect : Bool) (m : PayMeans) (bankStatement : Bool) : Bool :=
  indirect || ((m == .transfer || m == .debit || m == .cheque) && bankStatement)

/-- Source: Portaria 232/2019 [decreto] art. 18 n.º 4 (vigor 2025-06-18). Advance ≤ 20 % of approved public expense, against a guarantee for IFAP of 100 % of the advance. -/
def advanceOk (advance publicApproved guarantee : Cents) : Bool :=
  decide (advance * 5 ≤ publicApproved) && decide (advance ≤ guarantee)

/-- Source: Portaria 232/2019 [decreto] art. 18 n.º 5 (vigor 2025-06-18). At most four non-advance payment requests per calendar year per application. -/
def requestCountOk (requests : List Date) : Bool :=
  requests.all fun r => decide ((requests.filter (fun q => q.y == r.y)).length ≤ 4)

/-- Months before a date: corresponding day, clipped to the month's last day (local helper for art. 18 n.º 8). -/
def subMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) - k
  let y := i / 12
  let m := i % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 232/2019 [decreto] art. 18 n.ºs 6, 7, 8 (vigor 2025-06-18). Last request within 90 days of the validation of the art. 11 n) report (or an IFAP-authorised later date); in the PDR closing year also ≤ 3 months before the closing date. Late requests are refused. -/
def lastRequestOk (submission validation : Date) (extension : Option Date) (pdrClosing : Option Date) : Bool :=
  let base := extension.getD (Date.addDays validation 90)
  decide (submission ≤ base) &&
  match pdrClosing with
  | none => true
  | some c => decide (submission ≤ subMonths c 3)

/-- The last-request deadline on the timely schedule lies within 365 days of the report delivery,
so inside the art. 21 control window (art. 11 n) delivery in year `y`, validation by 30 April). -/
theorem lastRequest_within_control (y : Nat) (hy : 1 ≤ y) (delivery validation : Nat)
    (hd : Date.toDays ⟨y, 1, 1⟩ ≤ delivery) (hv : validation ≤ Date.toDays (validationDue y)) :
    validation + 90 < delivery + 365 := by
  simp only [Date.toDays, validationDue] at hd hv
  simp at hd hv
  omega

/-! ## Art. 21 — control -/

/-- Source: Portaria 232/2019 [decreto] art. 21 (vigor 1900-01-01). Administrative and on-the-spot controls from the authenticated acceptance term until one year after delivery of the last report. -/
def underControl (acceptance lastReport t : Date) : Bool :=
  decide (acceptance ≤ t) && decide (t ≤ addMonths lastReport 12)

/-! ## Art. 22 — reductions and exclusions -/

/-- Source: Portaria 232/2019 [decreto] art. 22 n.ºs 3, 5 (vigor 1900-01-01). Ground for return of all support received: breach of eligibility criteria (n.º 3), or omission/false information on selection criteria (n.º 5, also excludes the application or annuls the approval). -/
def totalReturnGround (eligibilityBreach falseInfo : Bool) : Bool := eligibilityBreach || falseInfo

/-- Source: Portaria 232/2019 [decreto] art. 22 n.º 6 (vigor 1900-01-01). Missing a mandatory selection criterion at the last payment request reduces payments made or due by 25 %. -/
def afterSelectionReduction (payments : Cents) (criterionMissed : Bool) : Int :=
  if criterionMissed then payments * 75 else payments * 100

/-- Source: Portaria 232/2019 [decreto] art. 22 n.º 7, art. 11 n.º 1 m) (vigor 1900-01-01). Start not proven in time is a ground for revoking the support. -/
def revocationGround (startDl : Date) (firstNonAdvanceRequest : Option Date) : Bool :=
  !startProven startDl firstNonAdvanceRequest

/-! ## Art. 23 — entry into force -/

/-- Source: Portaria 232/2019 [decreto] art. 23 (vigor 1900-01-01). In force 12 days after publication (DR n.º 140/2019 of 2019-07-24). -/
def entryIntoForce : Date := Date.addDays ⟨2019, 7, 24⟩ 12

example : entryIntoForce = ⟨2019, 8, 5⟩ := by decide

end Law.Acts.Portaria_232_2019.P007
