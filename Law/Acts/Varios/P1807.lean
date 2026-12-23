import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1807: DL 42/2005, Lei 71/2013, DL 193/2005 (anexo), Lei 37/2003, Lei 27/2006

## Articles formalized
* DL 42/2005 art. 15 (0-20 integer scale, pass from 10), art. 22-B (distribution tables: three-year window
  "sempre que possível", aggregation options below 100 grades), art. 43 (one- and three-month deadlines counted from
  entry into force, mandatory application and anticipation).
* Lei 71/2013 art. 13 (coima frames in UC, halved for attempt and negligence), art. 14 (accessory sanctions,
  suspension 3 months to 2 years, communication to ACSS), art. 16 (60/30/10 split of fines), art. 18 (composition and
  three-year term of the Conselho Consultivo), art. 19 (transitional regime: decisions, provisional cédula validity,
  31-12-2025 request window, 60-day period, 31-12-2023 adaptation, art. 11 n.º 4 two years after publication),
  art. 21 (regulation within 180 days of publication), art. 22 (entry into force 30 days after publication).
* DL 193/2005 anexo art. 9 (six-month refund via the registadora, then two years from year end via AT, payment by
  the end of the third month, interest), art. 10 (monthly balance, day 20, refund request after 3 debtor months or
  above 50 000 €), art. 13 (two-year correction window, third-month payment, interest), art. 18 (residence
  certificate: 3-year validity, 3-month issue condition), art. 20 (90-day communication by issuers).
* Lei 37/2003 art. 7 (contratos-programa: horizon under five years, 20 % co-participation), art. 8 (contratos de
  desenvolvimento institucional: at least five years), art. 14 (publication within 60 days), art. 16 (propina range,
  at least seven monthly instalments, scholarship holders), art. 30 (one-to-two-year sanctions).
* Lei 27/2006 art. 6 n.º 4 (penalty limits aggravated by one third), art. 26 n.º 5 (plan amendment within two years),
  art. 27 (municipal preference right for two years), art. 28 (direct award for two years below EU thresholds).

## Modelling choices and readings
* Dates use `Law.Date`. "N meses/anos" is counted by `addMonths`: same day number, clamped to the month end. Day
  periods are plain calendar days (`Date.addDays`); neither act says how to count, so no rollover to working days.
* Lei 71/2013: publication date 2013-09-02 is the one shown in the DB header of the act.
* DL 42/2005 art. 43: the entry-into-force date of DL 42/2005 is not in this batch, so it is a parameter.
* Lei 71/2013 art. 13: amounts in half-UC (the UC value is a parameter outside the text), so halving stays exact.
  n.º 2 says "previstas nos números anteriores" although only n.º 1 sets coimas: a drafting slip, read as n.º 1.
* DL 193/2005 art. 9 n.º 7 and art. 13 n.º 5 say the period "interrompe-se" while the procedure is stalled by the
  applicant. Two readings: suspension (the stalled days are added) and interruption in the strict sense (the period
  restarts from the date the procedure resumes). Both are given; `interruption_never_earlier` shows the strict reading
  never ends earlier.
* DL 193/2005 art. 18 n.º 2: "a qual não pode ser posterior a três meses em relação à data em que a retenção deva ser
  efectuada" is ambiguous. Reading A (staleness): issued at most three months before the retention date. Reading B
  (literal): issued no later than three months after it. `issueReadings_differ` gives the cases.
* Lei 37/2003 art. 16 n.º 2: the cap (DL 31658 table updated by CPI) and the minimum wage are parameters. If the
  updated cap is below 1,3 × minimum wage the range is empty (`propinaRange_empty_iff`); whether that happens depends
  on values outside the DB text, so it is a note, not a finding.
* Lei 27/2006 art. 27-28: the start of the two-year periods is not stated; it is a parameter (`start`).
* Lei 27/2006 art. 6 n.º 4: penalty limits in any unit; results are in thirds of that unit to stay exact.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
None.

## Notes
* Lei 71/2013 art. 19 n.º 3 (window until 2025-12-31) and n.º 10 (until 2023-12-31) have expired by the DB snapshot:
  `request_window_closed_at_snapshot`.
* Lei 37/2003 art. 7 (under five years) and art. 8 (at least five years) partition contract durations:
  `programa_vs_institucional_partition`.
* DL 193/2005 art. 9: the two windows are contiguous, never leave a gap (`refund_windows_no_gap`).

## Left out
The illustrative lists of actions and priorities (Lei 37/2003 art. 7 n.º 2-4, 6, art. 8 n.º 2), the mandatory content of
tables (DL 42/2005 art. 22-B n.º 2), composition of documents (Lei 71/2013 art. 19 n.º 1 a-c), general collaboration
duties (Lei 27/2006 art. 6 n.º 1-3, 5), plan suspension and preventive measures (art. 26 n.º 1-4, 6-7).
-/

namespace Law.Acts.Varios.P1807

open Law
open Law.Prazos (mesesAntes)

/-! ## Date helpers -/

/-- Add `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Last day of the month falling `k` months after the month of `t`. -/
def endOfMonthAfter (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, Date.daysInMonth y m⟩

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split
  · split <;> omega
  all_goals omega

/-! ## DL 42/2005 -/

/-- Source: DL 42/2005 [corpo] art. 15 n.º 1 (vigor 1900-01-01). A final grade is an integer from 0 to 20. -/
def gradeValid (g : Nat) : Bool := g ≤ 20

/-- Source: DL 42/2005 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Approved iff the grade is not below 10;
otherwise failed (alínea b). -/
def approved (g : Nat) : Bool := 10 ≤ g

/-- Over the valid scale exactly 11 grades pass and 10 fail. -/
theorem pass_fail_counts :
    ((List.range 21).filter approved).length = 11 ∧
    ((List.range 21).filter (fun g => !approved g)).length = 10 := by decide

inductive TableKind | course | curricularUnit
  deriving DecidableEq, Repr

inductive SmallSampleOption
  | aggregateCNAEF (digits : Nat)   -- course: CNAEF area at 4 or, if needed, 3 digits
  | descriptivePosition             -- unit: descriptive relative position among those approved that year
  deriving DecidableEq, Repr

/-- Source: DL 42/2005 [corpo] art. 22-B n.º 3 (vigor 2027-01-05). Number of past years whose positive grades the
percentages must include: the last three whenever possible (`possible`); the text sets no fallback, so otherwise the
institution's actual number of available years `available` (at most three) is used. -/
def windowYears (possible : Bool) (available : Nat) : Nat :=
  if possible then 3 else min available 3

/-- Source: DL 42/2005 [corpo] art. 22-B n.º 4 (vigor 2027-01-05). Options the institution may use when fewer than
100 grades result from n.º 3: CNAEF aggregation at four digits, or three if needed (courses), or descriptive information
(curricular units). With 100 or more grades no option is open. `fourDigitsSuffice` is the institution's judgment. -/
def smallSampleOption (count : Nat) (kind : TableKind) (fourDigitsSuffice : Bool) : Option SmallSampleOption :=
  if count < 100 then
    match kind with
    | .course => some (.aggregateCNAEF (if fourDigitsSuffice then 4 else 3))
    | .curricularUnit => some .descriptivePosition
  else none

theorem smallSample_threshold (k : TableKind) (b : Bool) :
    smallSampleOption 99 k b ≠ none ∧ smallSampleOption 100 k b = none := by
  cases k <;> cases b <;> decide

/-- Source: DL 42/2005 [corpo] art. 43 n.º 1 (vigor 1900-01-01). Deadline for the technical norms of art. 12: one
month after entry into force `E`. -/
def technicalNormsDeadline (E : Date) : Date := addMonths E 1

/-- Source: DL 42/2005 [corpo] art. 43 n.º 2 (vigor 1900-01-01). Deadline for the regulation of art. 11: three
months after entry into force. -/
def regulationDeadline (E : Date) : Date := addMonths E 3

/-- Source: DL 42/2005 [corpo] art. 43 n.º 3-5 (vigor 1900-01-01). Whether the diploma is mandatory for a course
in academic year starting `year`: a) the course's creation/registration/authorisation was requested after three months
from entry into force; b) otherwise from the academic year its Bologna reorganisation starts (`reorgYear`, if any).
n.º 4-5: an institution meeting the conditions may anticipate (`anticipated`), in whole or in part. -/
def appliesToCourse (E request : Date) (reorgYear : Option Nat) (year : Nat) (anticipated : Bool) : Bool :=
  decide (addMonths E 3 < request) ||
  (match reorgYear with
   | some ry => decide (ry ≤ year)
   | none => false) ||
  anticipated

/-! ## Lei 71/2013 -/

/-- Source: Lei 71/2013 [corpo] art. 22 (vigor 1900-01-01). Publication date from the act header (DR 168/2013,
2013-09-02). -/
def lei71Publication : Date := ⟨2013, 9, 2⟩

/-- Source: Lei 71/2013 [corpo] art. 22 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def lei71EntryIntoForce : Date := lei71Publication.addDays 30

theorem lei71_entry : lei71EntryIntoForce = ⟨2013, 10, 2⟩ := by decide +kernel

/-- Source: Lei 71/2013 [corpo] art. 21 (vigor 1900-01-01). Deadline for the regulations of arts. 4, 5, 6, 10,
11, 17 and 19: 180 days after publication. -/
def lei71RegulationDeadline : Date := lei71Publication.addDays 180

theorem lei71_regulation_deadline : lei71RegulationDeadline = ⟨2014, 3, 1⟩ := by decide +kernel

inductive Person | singular | colectiva
  deriving DecidableEq, Repr

/-- Source: Lei 71/2013 [corpo] art. 13 n.º 1 e 2 (vigor 1900-01-01). Coima frame (min, max) in half-UC for
violations of arts. 6, 7, 9, 10 and 11 n.º 3-4: 10-37 UC (natural persons), 49-440 UC (legal persons); attempt or
negligence halves both limits. -/
def coimaFrameHalfUC (p : Person) (attemptOrNegligence : Bool) : Nat × Nat :=
  let (lo, hi) := match p with
    | .singular => (10, 37)
    | .colectiva => (49, 440)
  if attemptOrNegligence then (lo, hi) else (2 * lo, 2 * hi)

/-- Full (intentional) frames do not overlap: the natural-person maximum is below the legal-person minimum. -/
theorem full_frames_gap : (coimaFrameHalfUC .singular false).2 < (coimaFrameHalfUC .colectiva false).1 := by decide

/-- But a negligent legal person (from 24,5 UC) can be fined less than an intentional natural person (up to 37 UC). -/
theorem negligent_colectiva_below_intentional_singular :
    (coimaFrameHalfUC .colectiva true).1 < (coimaFrameHalfUC .singular false).2 := by decide

inductive Accessory | suspension (months : Nat) | cancellation | forfeiture
  deriving DecidableEq, Repr

/-- Source: Lei 71/2013 [corpo] art. 14 n.º 1 (vigor 1900-01-01). An accessory sanction is admissible: suspension
of the cédula for three months to two years, cancellation, or forfeiture of objects used in the offence. -/
def accessoryAdmissible : Accessory → Bool
  | .suspension k => 3 ≤ k && k ≤ 24
  | .cancellation => true
  | .forfeiture => true

/-- Source: Lei 71/2013 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Suspension and cancellation must be communicated
to ACSS and published in the register of art. 8 n.º 2; forfeiture need not. -/
def mustCommunicateToACSS : Accessory → Bool
  | .suspension _ => true
  | .cancellation => true
  | .forfeiture => false

/-- Source: Lei 71/2013 [corpo] art. 16 (vigor 1900-01-01). Shares of the fine proceeds (State, IGAS, entity that
issued the auto), in cents, rounded down: 60 %, 30 %, 10 %. -/
def proceedsSplit (x : Cents) : Cents × Cents × Cents :=
  (x * 60 / 100, x * 30 / 100, x * 10 / 100)

/-- The percentages exhaust the proceeds; rounding each share down leaves at most 2 cents undistributed. -/
theorem proceeds_remainder (x : Cents) :
    let s := proceedsSplit x
    0 ≤ x - (s.1 + s.2.1 + s.2.2) ∧ x - (s.1 + s.2.1 + s.2.2) ≤ 2 := by
  simp only [proceedsSplit]
  unfold Cents at *
  omega

/-- Source: Lei 71/2013 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Number of members of the Conselho Consultivo for
`nProfessions` regulated professions: 1 ACSS + 2 DGS + 1 + 1 ministries + 2 per profession + 1 + 1 Ordens + 2 teachers
+ 2 consumer bodies. -/
def councilSize (nProfessions : Nat) : Nat := 1 + 2 + 1 + 1 + 2 * nProfessions + 1 + 1 + 2 + 2

/-- Source: Lei 71/2013 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Term of every designated member, in years. -/
def councilTermYears : Nat := 3

/-- The council always has an odd number of members. -/
theorem councilSize_odd (n : Nat) : councilSize n % 2 = 1 := by unfold councilSize; omega

inductive CedulaDecision | full | provisional (validityMonths : Nat) | refused
  deriving DecidableEq, Repr

/-- Source: Lei 71/2013 [corpo] art. 19 n.º 2 (vigor 2019-09-10). A decision is lawful as to its term: a
provisional cédula is valid for a determined period not above twice the complementary training period
`trainingMonths` whose completion is required. -/
def decisionLawful (trainingMonths : Nat) : CedulaDecision → Bool
  | .provisional v => 0 < v && v ≤ 2 * trainingMonths
  | _ => true

/-- Source: Lei 71/2013 [corpo] art. 19 n.º 3 (vigor 2019-09-10). Eligibility under the extraordinary window:
training concluded at a non-higher-education institution or a non-degree-conferring one, after entry into force of
Lei 71/2013, and before the first licenciatura in that therapy is conferred (`firstDegree`, if any); request to ACSS
by 2025-12-31. -/
def lateRequestEligible (nonDegreeInstitution : Bool) (concluded request : Date) (firstDegree : Option Date) : Bool :=
  nonDegreeInstitution &&
  decide (lei71EntryIntoForce ≤ concluded) &&
  (match firstDegree with
   | some f => decide (concluded ≤ f)
   | none => true) &&
  decide (request ≤ (⟨2025, 12, 31⟩ : Date))

theorem request_window_closed_at_snapshot (n : Bool) (c : Date) (f : Option Date) :
    lateRequestEligible n c snapshot f = false := by
  unfold lateRequestEligible
  have : decide (snapshot ≤ (⟨2025, 12, 31⟩ : Date)) = false := by decide
  rw [this]; simp

/-- Source: Lei 71/2013 [corpo] art. 19 n.º 7 e 8 (vigor 2019-09-10). When ACSS asks for further proof, the
interested party must supply it within 60 days of the request. -/
def furtherProofDeadline (asked : Date) : Date := asked.addDays 60

/-- Source: Lei 71/2013 [corpo] art. 19 n.º 10 (vigor 2019-09-10). Deadline for non-higher-education institutions
to adapt to the higher-education regime. -/
def adaptationDeadline : Date := ⟨2023, 12, 31⟩

/-- Source: Lei 71/2013 [corpo] art. 19 n.º 13 (vigor 2019-09-10). Art. 11 n.º 4 (ban on selling products)
enters into force two years after publication. -/
def art11n4EntryIntoForce : Date := addMonths lei71Publication 24

theorem art11n4_date : art11n4EntryIntoForce = ⟨2015, 9, 2⟩ := by decide

theorem adaptation_expired : adaptationDeadline < snapshot := by decide

/-! ## DL 193/2005 (anexo) -/

inductive RefundChannel | registadoraDireta | viaIndireta | diretorGeralAT
  deriving DecidableEq, Repr

/-- Source: DL 193/2005 [anexo] art. 9 n.º 1-3 (vigor 2013-12-10). Channel for refunding tax withheld unduly at
coupon/redemption from an exempt beneficiary not obliged to file a return: within six months of the withholding, form
to the direct registadora (n.º 1) or through the indirect one (n.º 2); afterwards, form to the AT director-general
within two years from the end of the year of the withholding (n.º 3); otherwise none. -/
def refundChannel (notObligedToFile indirectAccount : Bool) (withheld request : Date) : Option RefundChannel :=
  if !notObligedToFile then none
  else if request ≤ addMonths withheld 6 then
    some (if indirectAccount then .viaIndireta else .registadoraDireta)
  else if request ≤ (⟨withheld.y + 2, 12, 31⟩ : Date) then some .diretorGeralAT
  else none

/-- The six-month window always ends before the two-year AT window, so the two channels are contiguous. -/
theorem refund_windows_no_gap (r : Date) (hm : 1 ≤ r.m ∧ r.m ≤ 12) :
    addMonths r 6 ≤ (⟨r.y + 2, 12, 31⟩ : Date) := by
  have hd := daysInMonth_le (r.y + (r.m - 1 + 6) / 12) ((r.m - 1 + 6) % 12 + 1)
  show (addMonths r 6).key ≤ (⟨r.y + 2, 12, 31⟩ : Date).key
  simp only [addMonths, Date.key]
  have h1 : (r.m - 1 + 6) / 12 ≤ 1 := by omega
  have h2 : (r.m - 1 + 6) % 12 + 1 ≤ 12 := by omega
  have h3 : min r.d (Date.daysInMonth (r.y + (r.m - 1 + 6) / 12) ((r.m - 1 + 6) % 12 + 1)) ≤ 31 := by
    exact Nat.le_trans (Nat.min_le_right _ _) hd
  omega

/-- Source: DL 193/2005 [anexo] art. 9 n.º 6 (vigor 2013-12-10). In the n.º 3 case the refund is due by the end
of the third month after submission of the form and evidence. -/
def atRefundDeadline (submitted : Date) : Date := endOfMonthAfter submitted 3

/-- Source: DL 193/2005 [anexo] art. 9 n.º 6 e 7 (vigor 2013-12-10). Suspension reading of n.º 7: the deadline
is extended by the days the procedure stood still for reasons attributable to the applicant. -/
def atRefundDeadlineSuspension (submitted : Date) (stalledDays : Nat) : Date :=
  (atRefundDeadline submitted).addDays stalledDays

/-- Source: DL 193/2005 [anexo] art. 9 n.º 6 e 7 (vigor 2013-12-10). Strict interruption reading of n.º 7: the
period starts again from the date the stalled procedure resumed (`resumed`, if any). -/
def atRefundDeadlineInterruption (submitted : Date) (resumed : Option Date) : Date :=
  match resumed with
  | some r => endOfMonthAfter r 3
  | none => atRefundDeadline submitted

/-- Source: DL 193/2005 [anexo] art. 9 n.º 6 (vigor 2013-12-10). Indemnity interest is added iff the refund is
paid after the (possibly extended) deadline; its rate is the compensatory-interest rate (outside this text). -/
def indemnityInterestDue (deadline paid : Date) : Bool := decide (deadline < paid)

theorem endOfMonthAfter_mono (a b : Date) (k : Nat) (h : a ≤ b) (ha : 1 ≤ a.m ∧ a.m ≤ 12 ∧ a.d ≤ 31)
    (hb : 1 ≤ b.m ∧ b.m ≤ 12 ∧ b.d ≤ 31) : endOfMonthAfter a k ≤ endOfMonthAfter b k := by
  show (endOfMonthAfter a k).key ≤ (endOfMonthAfter b k).key
  have hk : a.key ≤ b.key := h
  simp only [Date.key] at hk
  simp only [endOfMonthAfter, Date.key]
  have hda := daysInMonth_le (a.y + (a.m - 1 + k) / 12) ((a.m - 1 + k) % 12 + 1)
  have hdb := daysInMonth_le (b.y + (b.m - 1 + k) / 12) ((b.m - 1 + k) % 12 + 1)
  by_cases hab : a.y = b.y ∧ a.m = b.m
  · obtain ⟨h1, h2⟩ := hab
    rw [h1, h2]; omega
  · omega

/-- Under the strict interruption reading the deadline is never earlier than the original one (the procedure can
only resume after submission). -/
theorem interruption_never_earlier (s r : Date) (h : s ≤ r) (hs : 1 ≤ s.m ∧ s.m ≤ 12 ∧ s.d ≤ 31)
    (hr : 1 ≤ r.m ∧ r.m ≤ 12 ∧ r.d ≤ 31) :
    atRefundDeadline s ≤ atRefundDeadlineInterruption s (some r) :=
  endOfMonthAfter_mono s r 3 h hs hr

/-- Source: DL 193/2005 [anexo] art. 10 n.º 2 a) (vigor 2013-12-10). A credit balance of the autonomous account
at the end of a month must be paid to the State by day 20 of the following month (`monthEnd` is any day of the
month of assessment). -/
def creditBalanceDueDate (monthEnd : Date) : Date :=
  let m0 := monthEnd.m - 1 + 1
  ⟨monthEnd.y + m0 / 12, m0 % 12 + 1, 20⟩

inductive BalanceAction | payStateByDay20 | mayCompensate | nothing
  deriving DecidableEq, Repr

/-- Source: DL 193/2005 [anexo] art. 10 n.º 2 (vigor 2013-12-10). Monthly balance: credit (positive) is paid to
the State; debit (negative) may be offset against withholdings on capital income. -/
def balanceAction (balance : Cents) : BalanceAction :=
  if 0 < balance then .payStateByDay20 else if balance < 0 then .mayCompensate else .nothing

/-- Source: DL 193/2005 [anexo] art. 10 n.º 3 (vigor 2013-12-10). After compensation, a refund may be requested
from AT if a debit balance persists for three consecutive months or its value exceeds 50 000 € (`debit` ≥ 0 is the
size of the debit balance). -/
def refundRequestAllowed (consecutiveDebitMonths : Nat) (debit : Cents) : Bool :=
  0 < debit && (3 ≤ consecutiveDebitMonths || 5000000 < debit)

theorem christmas_balance : creditBalanceDueDate ⟨2024, 12, 31⟩ = ⟨2025, 1, 20⟩ := by decide

/-- Source: DL 193/2005 [anexo] art. 13 n.º 1 e 2 (vigor 2013-12-10). A correction of withholdings or refunds made
on a transfer (n.º 1), or on a transfer of securities from an exempt/non-withholding account to a withholding one by a
non-filing beneficiary (n.º 2), must be requested from AT within two years from the end of the year of the transfer. -/
def correctionRequestInTime (transfer request : Date) : Bool :=
  decide (request ≤ (⟨transfer.y + 2, 12, 31⟩ : Date))

/-- Source: DL 193/2005 [anexo] art. 13 n.º 4 e 5 (vigor 2013-12-10). Correction due by the end of the third month
after submission, extended (suspension reading of "interrompe") by the days stalled through the applicant; interest
if late (see `indemnityInterestDue`). -/
def correctionDeadline (submitted : Date) (stalledDays : Nat) : Date :=
  (endOfMonthAfter submitted 3).addDays stalledDays

/-- Source: DL 193/2005 [anexo] art. 18 n.º 2 (vigor 2013-12-10). The residence document is valid for three years
from issue. -/
def certificateCovers (issued retention : Date) : Bool :=
  decide (issued ≤ retention) && decide (retention ≤ addMonths issued 36)

/-- Source: DL 193/2005 [anexo] art. 18 n.º 2 (vigor 2013-12-10); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Reading A of the issue-date condition: issued no more than
three months before the date the withholding is due. -/
def issueOkA (issued retention : Date) : Bool := decide (mesesAntes retention 3 ≤ issued)

/-- Withholding due on 31 May: a document of 28 February serves, and one of the 27th does not. -/
example :
    issueOkA ⟨2026, 2, 28⟩ ⟨2026, 5, 31⟩ = true ∧
    issueOkA ⟨2026, 2, 27⟩ ⟨2026, 5, 31⟩ = false := by decide

/-- Source: DL 193/2005 [anexo] art. 18 n.º 2 (vigor 2013-12-10). Reading B (literal "não pode ser posterior a
três meses"): issued no later than three months after the date the withholding is due. -/
def issueOkB (issued retention : Date) : Bool := decide (issued ≤ addMonths retention 3)

/-- Under reading B a certificate issued a year before the withholding passes; under reading A it fails. -/
theorem issueReadings_differ :
    issueOkA ⟨2024, 1, 1⟩ ⟨2025, 1, 1⟩ = false ∧ issueOkB ⟨2024, 1, 1⟩ ⟨2025, 1, 1⟩ = true := by decide

/-- Source: DL 193/2005 [anexo] art. 20 (vigor 2013-12-10). When the direct registadoras are neither resident nor
have a permanent establishment in Portugal, the issuer must communicate the elements to AT within 90 days of issue;
otherwise no duty (`none`). -/
def issuerCommunicationDeadline (registadoraResidentOrPE : Bool) (issue : Date) : Option Date :=
  if registadoraResidentOrPE then none else some (issue.addDays 90)

/-! ## Lei 37/2003 -/

inductive ContractType | programa | desenvolvimentoInstitucional
  deriving DecidableEq, Repr

/-- Source: Lei 37/2003 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Contratos-programa are for concrete objectives
over a horizon under five years. -/
def programaDurationOk (months : Nat) : Bool := months < 60

/-- Source: Lei 37/2003 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Contratos de desenvolvimento institucional have a
minimum duration of five years. -/
def institucionalDurationOk (months : Nat) : Bool := 60 ≤ months

theorem programa_vs_institucional_partition (m : Nat) :
    programaDurationOk m = !institucionalDurationOk m := by
  unfold programaDurationOk institucionalDurationOk
  by_cases h : m < 60 <;> simp [h] <;> omega

/-- Source: Lei 37/2003 [corpo] art. 7 n.º 5 (vigor 1900-01-01). Public institutions must co-finance at least 20 %
of the total eligible expenditure of a contrato-programa with the State. -/
def coParticipationOk (own eligible : Cents) : Bool := decide (20 * eligible ≤ 100 * own)

/-- Source: Lei 37/2003 [corpo] art. 14 (vigor 1900-01-01). The annual accounts must be published in the Diário
da República within 60 days of approval. -/
def accountsPublishedInTime (approved published : Date) : Bool :=
  decide (published ≤ approved.addDays 60)

/-- Source: Lei 37/2003 [corpo] art. 16 n.º 2 e 3 (vigor 2017-09-01). A propina (licenciatura and integrated
mestrado) lies between 1,3 times the minimum wage `smn` and the cap `cap` (DL 31658 table updated by CPI). -/
def propinaInRange (smn cap p : Cents) : Bool := decide (13 * smn ≤ 10 * p) && decide (p ≤ cap)

theorem propinaRange_empty_iff (smn cap : Cents) :
    (∀ p, propinaInRange smn cap p = false) ↔ 10 * cap < 13 * smn := by
  unfold propinaInRange
  constructor
  · intro h
    have := h cap
    simp at this
    omega
  · intro h p
    by_cases h1 : 13 * smn ≤ 10 * p
    · have h2 : ¬ p ≤ cap := by unfold Cents at *; omega
      simp [h2]
    · simp [h1]

/-- Source: Lei 37/2003 [corpo] art. 16 n.º 8 (vigor 2017-09-01). If the institution does not fix the propina in
a year, the amount is updated as in n.º 2 (`updated` is the CPI-updated amount, outside the text). -/
def propinaForYear (fixed : Option Cents) (updated : Cents) : Cents := fixed.getD updated

/-- Source: Lei 37/2003 [corpo] art. 16 n.º 9 (vigor 2017-09-01). The propina of a licenciatura or integrated
mestrado may be paid in at least seven monthly instalments from enrolment; a plan offered by the institution is
lawful if it keeps such an option. -/
def instalmentPlanOk (licOrIntegrated : Bool) (maxInstalmentsOffered : Nat) : Bool :=
  !licOrIntegrated || 7 ≤ maxInstalmentsOffered

/-- Source: Lei 37/2003 [corpo] art. 16 n.º 10 (vigor 2017-09-01). A social-action scholarship holder can be
charged only after the actual payment of the scholarship has begun. -/
def mayChargeScholar (scholar : Bool) (scholarshipPaymentStarted : Option Date) (charge : Date) : Bool :=
  !scholar ||
  match scholarshipPaymentStarted with
  | some s => decide (s ≤ charge)
  | none => false

/-- Source: Lei 37/2003 [corpo] art. 30 b) e c) (vigor 1900-01-01). Fraud in the declaration or to obtain social
support: bar from re-enrolment, and from social support and the loan, for one to two years. -/
def fraudBarYearsOk (years : Nat) : Bool := 1 ≤ years && years ≤ 2

/-! ## Lei 27/2006 -/

/-- Source: Lei 27/2006 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Disobedience or resistance in a situation of
alert, contingency or calamity: the penalty limits are aggravated by one third. Returns (min, max) in thirds of the
unit of the penal frame. -/
def aggravatedFrameThirds (lo hi : Nat) (alertOrWorse : Bool) : Nat × Nat :=
  if alertOrWorse then (4 * lo, 4 * hi) else (3 * lo, 3 * hi)

/-- Source: Lei 27/2006 [corpo] art. 26 n.º 5 (vigor 2015-08-08). The amendment of the suspended plans must be
concluded within two years after the start of the suspension. -/
def planAmendmentDeadline (suspensionStart : Date) : Date := addMonths suspensionStart 24

/-- Source: Lei 27/2006 [corpo] art. 27 n.º 1 e 2 (vigor 2015-08-08). The municipality has a preference right on an
onerous transfer between private parties of land or buildings in the area of the calamity declaration, for two years
from `start`. -/
def municipalPreference (onerous betweenPrivates inArea : Bool) (start transfer : Date) : Bool :=
  onerous && betweenPrivates && inArea && decide (start ≤ transfer) &&
  decide (transfer < addMonths start 24)

/-- Source: Lei 27/2006 [corpo] art. 28 n.º 1 e 2 (vigor 1900-01-01). Direct award is allowed to a listed entity,
for two years from `start`, for urgent works, goods or services related to the calamity, when the estimated cost per
contract excluding VAT is below the EU procurement threshold `threshold`. -/
def directAwardAllowed (listed urgentForCalamity : Bool) (start award : Date) (costExVAT threshold : Cents) : Bool :=
  listed && urgentForCalamity && decide (start ≤ award) && decide (award < addMonths start 24) &&
  decide (costExVAT < threshold)

/-- Source: Lei 27/2006 [corpo] art. 28 n.º 3 (vigor 1900-01-01). Contracts concluded under this regime are
exempt from prior visa of the Tribunal de Contas. -/
def exemptFromPriorVisa (underRegime : Bool) : Bool := underRegime

theorem directAward_threshold_strict (l u : Bool) (s a : Date) (t : Cents) :
    directAwardAllowed l u s a t t = false := by
  simp [directAwardAllowed]

end Law.Acts.Varios.P1807
