import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1872: 2015 purse-seine temporary cessation (Portaria 260-A/2015), working-time records in road
# transport (Portaria 7/2022), ISP rates for 2–8 May 2022 (Portaria 140-A/2022), savings certificates on death
# (Decreto 43454/1960), inert-material extraction in Madeira (DLR 28/2008/M), tourist-information professionals
# in the Azores (DLR 19/2011/A)

## Articles formalized
* Portaria 260-A/2015 art. 3 (access conditions: purse-seine licence, ≥ 45 days of activity in 2015, sardine
  ≥ 5 % of landings; exceptions of n.º 2), art. 5 (stoppage window: start ≤ 2015-10-30, 30–90 consecutive days,
  end ≤ 2015-11-30; licence handed in by the first day), art. 7 (application within 10 working days of the start;
  10-day answer or archiving), art. 8 (7-day processing, 25-day decision with suspension, 5-working-day
  notification), art. 9 (payment conditions; payment requests until 2015-12-14; 5 working days to prove the
  salary payment, plus at most 5 more), art. 10 (5-working-day duties; restitution on imputable failure),
  art. 12 (full refund below 30 days; pro rata refund between 30 days and the planned end; pro rata salary refund).
* Portaria 7/2022 art. 7 (who must keep the register; dispensation of n.º 3; fortnightly sign-off; copy within 8
  working days), art. 8 (five-year retention), art. 10 (90-day transitional options), art. 12 (entry into force
  2022-01-01; deferred provisions 90 days later).
* Portaria 140-A/2022 art. 3 (ISP rates 363,78 € and 180,58 € per 1000 l and the reductions), art. 5 (applicable
  2022-05-02 to 2022-05-08).
* Decreto 43454/1960 art. 18 (heirs' 20-year period after death; transmission or redemption at current value).
* DLR 28/2008/M art. 2 (zones where dredging/extraction is restricted or forbidden), art. 5 (how licences are
  granted; despacho route until 2016-12-31), art. 7 (three-year licences, extension by an equal period; indemnity
  factors), art. 11 (≥ 15 days' notice unless force majeure/public interest), art. 18 (revocation grounds, 6-month
  and 1-year triggers, 10-day return of the title, indemnity only in n.º 2 cases), art. 20 (15-day return;
  renewal request windows).
* DLR 19/2011/A art. 12 (communication at least two days before the visit), art. 14 (coima frames; doubling on
  recidivism), art. 15-A (transitional certification; lapse six months after the regulation).

## Modelling choices and readings
* Working days ("dias úteis") = Monday–Friday not in a `holidays` list supplied by the user (the holiday calendar is
  not in the texts). Theorems using a concrete calendar use the empty holiday list (holidays can only push a
  deadline later). Calendar months/years are added on the label and clamped to the month end.
* "Até ao dia X" / "no prazo de N dias" = on or before the end date. Consecutive stoppage days are counted inclusive
  of the first day: a stoppage of `n` days starting on `s` ends on `s + (n-1)`.
* Portaria 260-A/2015 art. 3 n.º 2 c) "descontando-se os dias de paragem efetuados em 2015": main reading
  (`art3_n2c_discount`) adds the 2015 stoppage days to the days of activity before testing the 45-day minimum;
  the alternative reads c) as a full exemption. They differ exactly when activity + stoppage < 45
  (`art3_readings_differ`).
* Art. 12 refunds: exact integer floor of `support × missed / planned` (rounding not stated in the text).
* Portaria 7/2022 art. 7 n.º 3 "não constitua a maioria do tempo": driving ≤ half of the working time.
  n.º 4 "periodicidade quinzenal": gap between sign-offs ≤ 15 days.
* Portaria 140-A/2022 art. 3: rates in cents per 1000 l; baseline rates "constante na Portaria n.º 301-A/2018" are
  derived from art. 3 alone (rate + reduction), not read from that Portaria.
* DLR 28/2008/M art. 2 is modelled as a `forbidden` predicate on an operation; cases the article does not address
  are not forbidden by it. Art. 20 n.º 3 "no prazo de três meses antes do respectivo termo" has two readings: within
  the three months preceding the term (`renewalWithin`) or at least three months before it
  (`renewalAtLeast`), counted back from the term (`Law.Prazos.mesesAntes`); they
  share only the day exactly three months before (`renewal_readings_meet_once`). Art. 7 n.º 3: the text says the
  indemnity "terá em conta" net assets and the 3-year average profit, not how to combine them; the two factors are
  computed, the amount is left as an input.
* DLR 19/2011/A art. 15-A: "a data de entrada em vigor do presente diploma" is a parameter (the amending diploma's
  date is not in the article text).
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* DLR 19/2011/A art. 14 n.º 3 (depends on the reading) punishes the breach of art. 12 n.º 2 only
  «por pessoa colectiva», while art. 12 n.º 2 binds «as empresas». If "empresas" includes individual
  traders, a tourism enterprise run by an individual (empresário em nome individual) that skips the
  two-day communication falls under no frame (`art14_n3_sole_trader_unpunished`). If "empresas"
  means only legal persons, whoever has the duty has the coima and the defect disappears; so it does
  if the law chose to punish only legal persons. `frame` follows the letter of art. 14 n.º 3 and
  does not decide who is an "empresa".

## Notes (not findings)
* Portaria 260-A/2015 art. 12 n.º 1 refers to "apoios recebidos ao abrigo das alíneas a) e b) do n.º 1 do artigo
  9.º", but art. 9 n.º 1 (amended, vigor 2015-12-11) has no alíneas; the supports are in art. 6 n.º 1 a) and b).
  Modelled as art. 6 supports; the original art. 9 text is not in the DB, so this may be an amendment artefact.
* Portaria 260-A/2015: the latest start (2015-10-30) still allows the 30-day minimum before 2015-11-30
  (`art5_latest_start_feasible`); the 90-day maximum is reachable only for starts up to 2015-09-01
  (`art5_max_needs_early_start`). With that latest start and no holidays, application by 2015-11-13, decision by
  2015-12-08 and IFAP notification up to 2015-12-15, one day after the 2015-12-14 payment-request deadline
  (`art8_notification_can_follow_payment_deadline`); whether a payment request needs the notification is not said.
* The whole Portaria 260-A/2015 scheme and Portaria 140-A/2022 (2–8 May 2022) are spent; formalized as written.
* Portaria 7/2022: the transitional period of art. 10 ends exactly when the deferred provisions of art. 12 n.º 2
  take effect (`transition_meets_deferred`), and the transitional options exclude exactly art. 4 n.º 1 b), the one
  deferred form.
* DLR 19/2011/A art. 14 n.º 3 also lists art. 9 n.º 3 and art. 10 n.º 2, which only define when unavailability is
  proven (read in this session) and impose no duty; harmless.
* DLR 19/2011/A art. 15-A n.º 3 cites the diploma it sits in by number (insertion artefact).

## Left out / triaged
Portaria 140-A/2022 art. 2 (formula only in the annex: `reference-only`). DLR 28/2008/M art. 18 n.º 6 port ban is
a consequence flag; art. 8/9/14/15 obligations it lists are Bool inputs.
-/

namespace Law.Acts.Varios.P1872

open Law
open Law.Prazos (mesesAntes)

/-! ## Date helpers -/

/-- Add `k` calendar months on the label, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years (29 February clamps to 28 February). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- A working day: Monday–Friday and not a listed holiday. -/
def isWorkingDay (holidays : List Date) (t : Date) : Bool :=
  t.weekday < 5 && !(holidays.contains t)

/-- The first working day strictly after `t` (searching at most 30 days ahead). -/
def nextWorkingDay (holidays : List Date) (t : Date) : Date :=
  go 30 (t.addDays 1)
where
  go : Nat → Date → Date
    | 0, d => d
    | n + 1, d => if isWorkingDay holidays d then d else go n (d.addDays 1)

/-- The `k`-th working day after `t` (the day of the trigger itself is not counted). -/
def addWorkingDays (holidays : List Date) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextWorkingDay holidays (addWorkingDays holidays t k)

/-! ## Portaria 260-A/2015 — temporary cessation of purse-seine fishing (2015) -/

namespace Cessation

/-- Facts about a vessel relevant to art. 3. Landings in kg. -/
structure Vessel where
  purseSeineLicence : Bool
  daysActive2015 : Nat        -- days operated in 2015 up to the start of the stoppage
  sardineKg : Nat             -- sardine landed in 2015 up to the start of the stoppage
  totalKg : Nat               -- all fish landed in the same period
  provenRepairs : Bool        -- n.º 2 a)
  newReplacement : Bool       -- n.º 2 b): new vessel replacing one that meets the access conditions
  cessation2014to2015 : Bool  -- n.º 2 c): cessation started in 2014 and ended in 2015
  stoppageDays2015 : Nat      -- days of that cessation falling in 2015
  deriving Repr

/-- Source: Portaria 260-A/2015 [decreto] art. 3 n.º 1 b) n.º 2 (vigor 2015-10-09). The 45-day activity condition
    with the exceptions of n.º 2; c) read as adding the 2015 stoppage days to the activity days. -/
def art3_n2c_discount (v : Vessel) : Bool :=
  v.daysActive2015 ≥ 45 || v.provenRepairs || v.newReplacement ||
  (v.cessation2014to2015 && v.daysActive2015 + v.stoppageDays2015 ≥ 45)

/-- Alternative reading of art. 3 n.º 2 c): the 2014–2015 cessation exempts from b) altogether. -/
def art3_n2c_exempt (v : Vessel) : Bool :=
  v.daysActive2015 ≥ 45 || v.provenRepairs || v.newReplacement || v.cessation2014to2015

/-- Source: Portaria 260-A/2015 [decreto] art. 3 n.º 1 (vigor 2015-10-09). Specific access conditions: purse-seine
    licence, activity condition (with n.º 2), sardine ≥ 5 % of total landings. General conditions of art. 4 of
    DL 81/2008 are a separate input. -/
def eligible (generalConditions : Bool) (v : Vessel) : Bool :=
  generalConditions && v.purseSeineLicence && art3_n2c_discount v && 100 * v.sardineKg ≥ 5 * v.totalKg

/-- The two readings of n.º 2 c) differ exactly for a vessel with the 2014–2015 cessation, no other exception and
    activity + 2015 stoppage below 45 days. -/
theorem art3_readings_differ (v : Vessel) :
    art3_n2c_discount v ≠ art3_n2c_exempt v ↔
      (v.cessation2014to2015 = true ∧ v.provenRepairs = false ∧ v.newReplacement = false ∧
        v.daysActive2015 + v.stoppageDays2015 < 45) := by
  cases h1 : v.cessation2014to2015 <;> cases h2 : v.provenRepairs <;> cases h3 : v.newReplacement <;>
    simp [art3_n2c_discount, art3_n2c_exempt, h1, h2, h3] <;> omega

/-- A planned stoppage (art. 5). -/
structure Stoppage where
  start : Date
  days : Nat           -- planned consecutive days, as in the application
  licenceHandedIn : Date
  deriving Repr

/-- Last day of a stoppage of `n` consecutive days starting on `s`. -/
def lastDay (s : Date) (n : Nat) : Date := s.addDays (n - 1)

/-- Source: Portaria 260-A/2015 [decreto] art. 5 n.º 1 n.º 2 (vigor 1900-01-01). Stoppage after entry into force,
    starting by 2015-10-30, 30–90 consecutive days, ending by 2015-11-30; licence handed to the Capitania by the
    first day. -/
def art5_valid (entry : Date) (p : Stoppage) : Bool :=
  decide (entry ≤ p.start) && decide (p.start ≤ ⟨2015, 10, 30⟩) && 30 ≤ p.days && p.days ≤ 90 &&
  decide (lastDay p.start p.days ≤ ⟨2015, 11, 30⟩) && decide (p.licenceHandedIn ≤ p.start)

/-- Starting on the last allowed day still leaves room for the 30-day minimum. -/
theorem art5_latest_start_feasible :
    lastDay ⟨2015, 10, 30⟩ 30 = ⟨2015, 11, 28⟩ ∧ art5_valid ⟨2015, 8, 25⟩ ⟨⟨2015, 10, 30⟩, 30, ⟨2015, 10, 30⟩⟩ := by
  decide +kernel

/-- The 90-day maximum fits only for a start on or before 2015-09-01. -/
theorem art5_max_needs_early_start :
    lastDay ⟨2015, 9, 1⟩ 90 = ⟨2015, 11, 29⟩ ∧ lastDay ⟨2015, 9, 2⟩ 90 = ⟨2015, 11, 30⟩ ∧
      lastDay ⟨2015, 9, 3⟩ 90 = ⟨2015, 12, 1⟩ := by
  decide +kernel

/-- Source: Portaria 260-A/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Last day to apply at the DRAP: 10
    working days counted from the start of the stoppage. -/
def art7_applicationDue (holidays : List Date) (start : Date) : Date := addWorkingDays holidays start 10

/-- Source: Portaria 260-A/2015 [decreto] art. 7 n.º 2 (vigor 1900-01-01). After a DRAP request the promoter
    answers within 10 days (or the period fixed); without an answer by then the file is archived. -/
def art7_archived (request : Date) (fixedDays : Option Nat) (answer : Option Date) (today : Date) : Bool :=
  let due := request.addDays (fixedDays.getD 10)
  match answer with
  | some a => decide (due < a)
  | none => decide (due < today)

/-- Source: Portaria 260-A/2015 [decreto] art. 8 n.º 2 (vigor 1900-01-01). DRAP processing within 7 calendar days
    of the application; final decision within 25 calendar days, plus the days the period was suspended by
    requests for clarification or documents. Returns (processing due, decision due). -/
def art8_dues (applied : Date) (suspendedDays : Nat) : Date × Date :=
  (applied.addDays (7 + suspendedDays), applied.addDays (25 + suspendedDays))

/-- Source: Portaria 260-A/2015 [decreto] art. 8 n.º 1 n.º 3 (vigor 1900-01-01). Decision by the MAR 2020 manager;
    IFAP notifies the final decision within 5 working days of learning of it; no formal contract. -/
def art8_notificationDue (holidays : List Date) (ifapKnows : Date) : Date := addWorkingDays holidays ifapKnows 5

/-- Source: Portaria 260-A/2015 [decreto] art. 9 n.º 2 (vigor 2015-12-11). Payment requests on the IFAP portal
    until 2015-12-14. -/
def art9_requestTimely (request : Date) : Bool := decide (request ≤ ⟨2015, 12, 14⟩)

/-- With the latest start, no holidays, an application on the last day and a decision on the last day, the IFAP
    notification may fall one day after the payment-request deadline (note, not a finding). -/
theorem art8_notification_can_follow_payment_deadline :
    art7_applicationDue [] ⟨2015, 10, 30⟩ = ⟨2015, 11, 13⟩ ∧
    (art8_dues ⟨2015, 11, 13⟩ 0).2 = ⟨2015, 12, 8⟩ ∧
    art8_notificationDue [] ⟨2015, 12, 8⟩ = ⟨2015, 12, 15⟩ ∧
    art9_requestTimely ⟨2015, 12, 15⟩ = false := by
  decide +kernel

/-- Source: Portaria 260-A/2015 [decreto] art. 9 n.º 1 (vigor 2015-12-11). IFAP pays after the DRAP checks that the
    stoppage started by 2015-10-30, the licence was handed in by the first day, and the art. 3 and 4 requirements
    hold. -/
def art9_payable (p : Stoppage) (art3and4 : Bool) : Bool :=
  decide (p.start ≤ ⟨2015, 10, 30⟩) && decide (p.licenceHandedIn ≤ p.start) && art3and4

/-- Source: Portaria 260-A/2015 [decreto] art. 9 n.º 3 n.º 4 (vigor 2015-12-11). Proof of the salary compensation
    payment (transfer or non-endorsable cheque) within 5 working days of receiving the support; on request, when the
    delay is not imputable to the shipowner, an extra period of at most 5 working days. -/
def art9_proofDue (holidays : List Date) (received : Date) (extraDays : Nat) (notImputable : Bool) : Date :=
  addWorkingDays holidays received (5 + if notImputable then min extraDays 5 else 0)

/-- Source: Portaria 260-A/2015 [decreto] art. 10 n.º 1 a) c) (vigor 1900-01-01). Shipowner's 5-working-day duties:
    Capitania declaration and crew list after the end of the stoppage; report of changed circumstances after
    learning of them. -/
def art10_due (holidays : List Date) (trigger : Date) : Date := addWorkingDays holidays trigger 5

/-- Source: Portaria 260-A/2015 [decreto] art. 10 n.º 3 (vigor 1900-01-01). On an imputable failure to pay the
    salary compensation, the shipowner returns the whole financial compensation (art. 6 n.º 1 a)) plus the salary
    compensation of the crew members not paid. -/
def art10_restitution (imputable : Bool) (financial : Cents) (unpaidSalaries : List Cents) : Cents :=
  if imputable then financial + unpaidSalaries.foldl (· + ·) 0 else 0

/-- Source: Portaria 260-A/2015 [decreto] art. 12 n.º 1 n.º 2 (vigor 1900-01-01). Refund on early return to
    activity: everything below 30 days; if the planned stoppage exceeds 30 days and the vessel returns after at
    least 30 days but before the planned end, pro rata by the days missed. `daysStopped` = effective days. -/
def art12_refund (support : Cents) (planned daysStopped : Nat) : Cents :=
  if daysStopped < 30 then support
  else if 30 < planned ∧ daysStopped < planned then support * (planned - daysStopped) / planned
  else 0

/-- Source: Portaria 260-A/2015 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Pro rata refund of the salary
    compensation for the days after a change of circumstances (e.g. sickness benefit). -/
def art12_salaryRefund (salary : Cents) (planned daysAffected : Nat) : Cents :=
  if planned = 0 then 0 else salary * (min daysAffected planned) / planned

/-- Cliff at 30 days: one day less and the whole support is refunded; at 30 days of a 90-day plan two thirds. -/
theorem art12_cliff (s : Int) :
    art12_refund (3 * s) 90 29 = 3 * s ∧ art12_refund (3 * s) 90 30 = 2 * s := by
  simp [art12_refund]
  show (3 * s * 60 / 90 : Int) = 2 * s
  omega

/-- Completing the planned stoppage means no refund. -/
theorem art12_complete_no_refund (s : Cents) (p : Nat) (hp : 30 ≤ p) : art12_refund s p p = 0 := by
  simp [art12_refund]; omega

end Cessation

/-! ## Portaria 7/2022 — working-time records in road transport -/

namespace WorkTime

/-- Source: Portaria 7/2022 [decreto] art. 12 n.º 1 (vigor 2023-03-01). Entry into force. -/
def entry : Date := ⟨2022, 1, 1⟩

/-- Source: Portaria 7/2022 [decreto] art. 12 n.º 2 (vigor 2023-03-01). Art. 4 n.º 1 b), art. 5 n.º 3, art. 6 n.º 2
    and art. 7 n.º 6 take effect 90 days after entry into force. -/
def deferredEffect : Date := entry.addDays 90

/-- Publicity forms (art. 3 n.º 1 fixed-schedule map; art. 4 n.º 1 a)–d) mobile schedules; the old livrete). -/
inductive Form | map | tachograph | itSystem | ihtAgreement | aetr | livrete
  deriving DecidableEq, Repr

/-- Source: Portaria 7/2022 [decreto] art. 10 n.º 1 n.º 2 (vigor 2023-03-01). Until 90 days after entry into force
    the employer may use the art. 3 n.º 1 map, art. 4 a), c), d) or the individual control booklet of Portaria
    983/2007 (no authentication). -/
def transitionalAllowed (d : Date) (f : Form) : Bool :=
  decide (d ≤ entry.addDays 90) && (f != Form.itSystem)

/-- Source: Portaria 7/2022 [decreto] art. 7 n.º 1 n.º 6 (vigor 2023-03-01). The employer keeps the working-time
    register (also for workers exempt from schedule) unless it publicises schedules by tachograph or IT system
    (art. 4 n.º 1 a) or b)); the exemption runs from the deferred date of art. 12 n.º 2. -/
def mustKeepRegister (d : Date) (f : Form) : Bool :=
  !(decide (deferredEffect ≤ d) && (f == Form.tachograph || f == Form.itSystem))

/-- Source: Portaria 7/2022 [decreto] art. 7 n.º 3 (vigor 2023-03-01). Driving need not be recorded separately when
    accessory to the main activity or not the majority of working time (minutes). -/
def drivingSeparateNotNeeded (accessory : Bool) (drivingMin totalMin : Nat) : Bool :=
  accessory || 2 * drivingMin ≤ totalMin

/-- Source: Portaria 7/2022 [decreto] art. 7 n.º 4 (vigor 2023-03-01). Register signed by the worker fortnightly:
    consecutive sign-offs at most 15 days apart. -/
def signOffsOk : List Date → Bool
  | a :: b :: rest => decide (b ≤ a.addDays 15) && signOffsOk (b :: rest)
  | _ => true

/-- Source: Portaria 7/2022 [decreto] art. 7 n.º 5 (vigor 2023-03-01). Copy of the records within 8 working days
    of the worker's request. -/
def copyDue (holidays : List Date) (request : Date) : Date := addWorkingDays holidays request 8

/-- Source: Portaria 7/2022 [decreto] art. 8 (vigor 1900-01-01). Data and records kept for five years after the end
    of the period they concern. -/
def retainUntil (periodEnd : Date) : Date := addYears periodEnd 5

/-- The transitional window ends exactly on the deferred-effect date: no gap and no overlap of more than that day. -/
theorem transition_meets_deferred : entry.addDays 90 = deferredEffect ∧ deferredEffect = ⟨2022, 4, 1⟩ := by
  decide +kernel

/-- The IT system (art. 4 n.º 1 b)), the one deferred form, is the only mobile form excluded in the transition. -/
theorem transition_excludes_only_it (d : Date) (h : d ≤ entry.addDays 90) (f : Form) :
    transitionalAllowed d f = false ↔ f = Form.itSystem := by
  cases f <;> simp [transitionalAllowed, h]

end WorkTime

/-! ## Portaria 140-A/2022 — ISP on unleaded petrol and diesel, mainland -/

namespace ISP

inductive Fuel | petrol | diesel
  deriving DecidableEq, Repr

/-- Source: Portaria 140-A/2022 [decreto] art. 3 n.º 1 n.º 2 (vigor 1900-01-01). Rate in cents per 1000 litres. -/
def rate : Fuel → Cents
  | .petrol => 36378
  | .diesel => 18058

/-- Source: Portaria 140-A/2022 [decreto] art. 3 n.º 1 n.º 2 (vigor 1900-01-01). Reduction against the value in
    Portaria 301-A/2018, cents per 1000 litres. -/
def reduction : Fuel → Cents
  | .petrol => 16286
  | .diesel => 16257

/-- Baseline implied by art. 3 (rate + reduction); not read from Portaria 301-A/2018 itself. -/
def impliedBaseline (f : Fuel) : Cents := rate f + reduction f

/-- Source: Portaria 140-A/2022 [decreto] art. 5 (vigor 1900-01-01). In force from 2022-05-02 and effective until
    2022-05-08. -/
def applies (d : Date) : Bool := decide (⟨2022, 5, 2⟩ ≤ d) && decide (d ≤ ⟨2022, 5, 8⟩)

/-- Tax in units of 10⁻³ cent for `litres` (exact). -/
def tax (f : Fuel) (litres : Nat) : Int := rate f * litres

/-- Implied baselines 526,64 € and 343,15 €; diesel was cut by a larger share (≈ 47 %) than petrol (≈ 31 %). -/
theorem baselines : impliedBaseline .petrol = 52664 ∧ impliedBaseline .diesel = 34315 ∧
    reduction .petrol * impliedBaseline .diesel < reduction .diesel * impliedBaseline .petrol := by decide

/-- The window covers exactly seven days. -/
theorem window_seven_days : Date.addDays ⟨2022, 5, 2⟩ 6 = ⟨2022, 5, 8⟩ := by decide

end ISP

/-! ## Decreto 43454/1960 — savings certificates on the holder's death -/

namespace Aforro

inductive Request | transmission | redemption
  deriving DecidableEq, Repr

/-- Source: Decreto 43454/1960 [decreto] art. 18 (vigor 2024-11-29). Heirs may ask for transmission or for
    redemption (at the value on the redemption date) within 20 years of the death. Returns the amount paid on
    redemption, `none` when out of time; transmission pays nothing. -/
def heirsRequest (death request : Date) (r : Request) (valueAt : Date → Cents) : Option Cents :=
  if request ≤ addYears death 20 then
    some (match r with | .transmission => 0 | .redemption => valueAt request)
  else none

/-- A death on 29 February: the period ends on 29 February in a leap year, else on 28 February (clamping). -/
theorem leap_death : addYears ⟨2024, 2, 29⟩ 20 = ⟨2044, 2, 29⟩ ∧ addYears ⟨2028, 2, 29⟩ 21 = ⟨2049, 2, 28⟩ := by
  decide

end Aforro

/-! ## DLR 28/2008/M — dredging and extraction of inert materials, Madeira -/

namespace Inertes

inductive Island | madeira | portoSanto | desertasSelvagensIlheus
  deriving DecidableEq, Repr

inductive Activity | dredging | extraction
  deriving DecidableEq, Repr

/-- An operation. `landwardM`/`seawardM`: distance from the coastline (metres) on the side where it takes place;
    `onSeabed`: in the sea bed (else on land); `beach`: on the beach. -/
structure Op where
  island : Island
  activity : Activity
  onSeabed : Bool
  beach : Bool
  distM : Nat
  forNourishment : Bool     -- artificial feeding of the coast / beach
  commercial : Bool
  withStudies : Bool        -- studies of n.º 2
  portArea : Bool
  riverMouth : Bool
  manualCalhau : Bool       -- manual collection of rolled pebbles for houses / heritage
  deriving Repr

/-- Source: DLR 28/2008/M [corpo] art. 2 (vigor 2013-04-17). Operations the article forbids: n.º 1 (with the n.º 6
    exceptions), n.º 2 commercial extraction only outside the 200 m band and with studies, n.º 3 (with n.º 7), n.º 4,
    n.º 5. -/
def forbidden (o : Op) : Bool :=
  match o.island with
  | .madeira =>
    let inBand := o.distM ≤ 200
    let n1 := o.activity == .dredging && inBand && !o.forNourishment &&
      !(o.portArea || o.riverMouth || o.manualCalhau)
    let n2 := o.activity == .extraction && o.commercial && (inBand || !o.withStudies)
    n1 || n2
  | .portoSanto =>
    let n3 := o.activity == .dredging && (o.beach || o.onSeabed) && !o.forNourishment && !o.portArea
    let n4 := o.activity == .extraction && (o.onSeabed || o.distM ≤ 200)
    n3 || n4
  | .desertasSelvagensIlheus => true

/-- In Porto Santo the port-area exception (n.º 7) covers dredging only: extraction in a port's sea bed stays
    forbidden by n.º 4. -/
theorem portoSanto_port_extraction (o : Op) (h1 : o.island = .portoSanto) (h2 : o.activity = .extraction)
    (h3 : o.onSeabed = true) : forbidden o = true := by
  simp [forbidden, h1, h2, h3]

/-- Licensing routes of art. 5. -/
inductive Route | tender | despacho | request
  deriving DecidableEq, Repr

/-- Source: DLR 28/2008/M [corpo] art. 5 (vigor 1900-01-01). How a licence is granted: commercial extraction under
    art. 2 n.º 2 by tender, or exceptionally by despacho of the regional director until 2016-12-31; manual pebble
    collection case by case on request. -/
def routeAllowed (commercialExtraction manualCalhau : Bool) (d : Date) : Route → Bool
  | .tender => commercialExtraction
  | .despacho => commercialExtraction && decide (d ≤ ⟨2016, 12, 31⟩)
  | .request => manualCalhau

/-- Source: DLR 28/2008/M [corpo] art. 7 n.º 2 (vigor 1900-01-01). Licences last three years, extendable by an equal
    period. -/
def licenceEnd (issued : Date) (extended : Bool) : Date :=
  addYears issued (if extended then 6 else 3)

/-- Source: DLR 28/2008/M [corpo] art. 7 n.º 3 (vigor 1900-01-01). Factors the indemnity for a revision must take into
    account: assets financed by the licensee net of amortisations and charges, and the average profit of the last
    three years (how they combine is not stated). -/
def indemnityFactors (assets amortisations charges : Cents) (p1 p2 p3 : Cents) : Cents × Cents :=
  (assets - amortisations - charges, (p1 + p2 + p3) / 3)

/-- Source: DLR 28/2008/M [corpo] art. 11 (vigor 2013-04-17). Notice of the exact extraction sites at least 15 days
    ahead, unless force majeure or justified public interest. -/
def noticeOk (notice start : Date) (forceMajeureOrPublicInterest : Bool) : Bool :=
  forceMajeureOrPublicInterest || decide (notice.addDays 15 ≤ start)

/-- Grounds of art. 18 n.º 1 b)–g) as inputs. -/
structure Breaches where
  noMonitoring : Bool
  noCaution : Bool
  feeUnpaid : Bool
  invadedAreas : Bool
  salePricesBreached : Bool
  art15Breached : Bool
  deriving Repr

/-- Source: DLR 28/2008/M [corpo] art. 18 n.º 1 (vigor 2013-04-17). Revocation ground exists: use not started within
    six months of issue, or no use for a year, or a breach in b)–g). `lastUse = none` = never started. -/
def revocationGround (issued today : Date) (lastUse : Option Date) (b : Breaches) : Bool :=
  (match lastUse with
    | none => decide (addMonths issued 6 < today)
    | some u => decide (addYears u 1 ≤ today)) ||
  b.noMonitoring || b.noCaution || b.feeUnpaid || b.invadedAreas || b.salePricesBreached || b.art15Breached

/-- Source: DLR 28/2008/M [corpo] art. 18 n.º 2 n.º 3 n.º 4 n.º 5 (vigor 2013-04-17). Revocation is decided when, after
    a warning, the default is not cured in the period fixed; revocation under n.º 2 (resource protection or changed
    circumstances, revision impossible) is the only case with indemnity; the title is returned within 10 days.
    Returns (revoked, indemnity due, return deadline). -/
def revocation (ground warnedAndUncured : Bool) (n2 : Bool) (decided : Date) : Bool × Bool × Date :=
  let revoked := (ground && warnedAndUncured) || n2
  (revoked, revoked && n2, decided.addDays 10)

/-- Source: DLR 28/2008/M [corpo] art. 20 n.º 1 (vigor 1900-01-01). Title returned within 15 days of the licence's
    end. -/
def titleReturnDue (term : Date) : Date := term.addDays 15

/-- Source: DLR 28/2008/M [corpo] art. 20 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Renewal request, reading A: within the three months preceding
the term; conditions of grant must still hold. -/
def renewalWithin (term req : Date) (conditionsHold : Bool) : Bool :=
  conditionsHold && decide (mesesAntes term 3 ≤ req) && decide (req ≤ term)

/-- Term on 31 May: the window opens on 28 February. -/
example :
    renewalWithin ⟨2026, 5, 31⟩ ⟨2026, 2, 28⟩ true = true ∧
    renewalWithin ⟨2026, 5, 31⟩ ⟨2026, 2, 27⟩ true = false := by decide

/-- Source: DLR 28/2008/M [corpo] art. 20 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Reading B: at least three months before the term. -/
def renewalAtLeast (term req : Date) (conditionsHold : Bool) : Bool :=
  conditionsHold && decide (req ≤ mesesAntes term 3)

/-- Request of 30 November for a term on 28 February: the last day was 28 November. -/
example : renewalAtLeast ⟨2026, 2, 28⟩ ⟨2025, 11, 30⟩ true = false := by decide

/-- Source: DLR 28/2008/M [corpo] art. 20 n.º 4 (vigor 1900-01-01). Pebble-collection licence: renewal requested
    within the 15 days before the term (same two readings possible; reading A shown). -/
def calhauRenewal (term req : Date) (conditionsHold : Bool) : Bool :=
  conditionsHold && decide (term ≤ req.addDays 15) && decide (req ≤ term)

/-- The two readings of art. 20 n.º 3 meet only on the day exactly three months before the term (example). -/
theorem renewal_readings_meet_once :
    renewalWithin ⟨2026, 6, 30⟩ ⟨2026, 3, 30⟩ true = true ∧ renewalAtLeast ⟨2026, 6, 30⟩ ⟨2026, 3, 30⟩ true = true ∧
    renewalWithin ⟨2026, 6, 30⟩ ⟨2026, 3, 29⟩ true = false ∧ renewalAtLeast ⟨2026, 6, 30⟩ ⟨2026, 4, 1⟩ true = false := by
  decide

end Inertes

/-! ## DLR 19/2011/A — tourist-information professionals, Azores -/

namespace Guias

/-- Source: DLR 19/2011/A [corpo] art. 12 n.º 2 n.º 3 (vigor 2013-08-02). When a company uses a professional not on
    the list (none on the island or unavailable), it communicates at least two days before, identifying the
    professional, nationality, home-country document and dates of entry and exit, and keeps proof of its contacts. -/
def art12_communicationOk (communicated visit : Date) (fullContent keepsProof : Bool) : Bool :=
  decide (communicated.addDays 2 ≤ visit) && fullContent && keepsProof

inductive Offence
  | noCard            -- n.º 1
  | noBadge           -- n.º 2 a)
  | art8n1            -- n.º 2 b)
  | art12n2           -- n.º 3 (also art. 9 n.º 3 and art. 10 n.º 2)
  deriving DecidableEq, Repr

/-- Source: DLR 19/2011/A [corpo] art. 14 n.º 1 n.º 2 n.º 3 n.º 4 (vigor 1900-01-01). Coima frame in cents
    (min, max); the n.º 3 frame applies only to a legal person; recidivism doubles both limits. `none` = no frame. -/
def frame (o : Offence) (legalPerson recidivist : Bool) : Option (Cents × Cents) :=
  let base : Option (Cents × Cents) :=
    match o with
    | .noCard => some (100000, 1000000)
    | .noBadge => some (50000, 100000)
    | .art8n1 => some (50000, 100000)
    | .art12n2 => if legalPerson then some (50000, 250000) else none
  base.map fun (lo, hi) => if recidivist then (2 * lo, 2 * hi) else (lo, hi)

/-- Finding (depends on the reading): if the "empresas" of art. 12 n.º 2 include individual traders,
one who breaches the communication duty has no coima frame. If they are only legal persons, an
individual trader has no such duty. -/
theorem art14_n3_sole_trader_unpunished (r : Bool) : frame .art12n2 false r = none := by
  cases r <;> rfl

/-- Recidivism keeps every frame well formed and doubles it. -/
theorem recidivism_doubles (o : Offence) (lp : Bool) (lo hi : Cents) (h : frame o lp false = some (lo, hi)) :
    frame o lp true = some (2 * lo, 2 * hi) := by
  cases o <;> cases lp <;> simp [frame] at h ⊢ <;> (simp only [Cents] at *; omega)

/-- Source: DLR 19/2011/A [corpo] art. 15-A (vigor 2021-04-06). Transitional certification: 12th grade, at least 24
    months as guide-interpreter in the four years before entry into force, specific training and a passed aptitude
    test; the regime lapses six months after its regulation is published. -/
def art15A_certifiable (applied regulationPublished : Date) (grade12 : Bool) (monthsAsGuideLast4y : Nat)
    (trained passedTest : Bool) : Bool :=
  grade12 && 24 ≤ monthsAsGuideLast4y && trained && passedTest &&
  decide (applied ≤ addMonths regulationPublished 6)

end Guias

end Law.Acts.Varios.P1872
