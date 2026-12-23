import Law.Common

/-!
# Varios batch 2076: Portarias 374/2023, 127/2024, 129/2024, 71/2024, 358/2024, 216/2024, 33/2024, 108/2025,
# 23/2025, 188/2025, 291/2025, 423/2025, 481/2025

## Articles formalized
* Portaria 374/2023 [anexo] art. 5: annual metrological verification, lot size (end-of-line = maximum hourly
  production, otherwise at most 10 000 units), destructive control only when non-destructive is impossible, 100 %
  non-destructive control for lots under 100 units.
* Portaria 127/2024 art. 1: extended deadline 2024-10-31 (the extended deadline itself; Portaria 335/2023 is not in
  the DB, so what the deadline governs is not modelled).
* Portaria 129/2024 art. 2: retroactive provisional admission, ISP refund for refuelling from 2024-01-01, special
  communication window until 2024-07-31 for refuelling in the first half of 2024.
* Portaria 71/2024 art. 3 and Portaria 23/2025 art. 5: access to the urgency service (SU) without prior referral:
  SNS24 contact, triage, redirection of «azul»/«verde» patients, and the mandatory-evaluation exceptions.
* Portaria 358/2024 art. 1: normal pension age in 2026 = 66 years 9 months.
* Portaria 216/2024 art. 2 (5 working-day notice, 30 working-day advance notice, calendar-year reference period),
  art. 3 (quarterly and annual reporting deadlines), art. 5 (deduction requests: qualifying events, 60 and 45
  working days), art. 7 (succession of the 2021 ANACOM regime and the new PQS/IQS regime).
* Portaria 33/2024 art. 2: electronic filing, submission date kept under condition of correcting errors within 30
  days, modelo 10 option and its withholding exclusion.
* Portaria 108/2025 art. 4: 180 consecutive days from the appointment of the organs.
* Portaria 23/2025 art. 2 (pilot scope, evaluation after three months), art. 7 (CAC-P areas and routing), art. 8
  (CAC-P minimum requirements), art. 9 (priority order outside CAC-P areas, time windows).
* Portaria 188/2025 art. 2: PGRH revision milestones (3, 2, 1 years before the cycle; 6-month participation).
* Portaria 291/2025 art. 3: annual report by the end of Q1, clinical coordinator eligibility, 2-year commission
  renewable twice.
* Portaria 423/2025 art. 3 (minimum insured capital 300 000 € per annuity and per claim), art. 7 (30 days after
  recognition), art. 8 (6 months from publication 2025-11-26, then 30 days).
* Portaria 481/2025 art. 5 (5-year lock on leasing/selling without IFAP authorisation), art. 6 (15 000 000 €
  allocation), art. 7 (non-repayable grant up to 100 % of eligible investment, within the de minimis caps).

## Modelling choices and readings
* "N dias" are calendar days (`Date.addDays`); "N dias úteis" use a working-day calendar parameter `wd`; months
  and years use `addMonths` (same day number, clamped to the end of the month). The notice of
  Portaria 216/2024 art. 2 n.º 6 is counted back: at least 30 working days from its day, which
  counts, to the eve of the launch.
* Ages and the urgency-service time thresholds are in months and hours ("menos de 30 dias" = under 720 hours).
* Judgment-laden conditions ("tratamento urgente e inadiável", "força maior", "capacidade de resposta") are `Bool`
  inputs. External values (the date Portaria 453-A/2023 produced effects, the general communication deadline, the
  de minimis headroom of each beneficiary, sampling-plan sizes from the annex tables) are parameters.
* Portaria 216/2024 art. 7: n.º 1 ("vigoram até ao final do atual contrato de concessão") is read together with
  n.º 2 (in force until replaced): the combined rule runs from 2025-01-01 until a replacing portaria.
* Portaria 23/2025 art. 8 "Funcionamento das 8 às 23 horas" is read as a minimum opening window.
* Portaria 481/2025 art. 5: leasing/selling is free from the day five years after the last payment.

## Findings
None.

## Notes
* Portaria 71/2024 art. 3 vs Portaria 23/2025 art. 5 (paediatric pilot): different exceptions — a 7-month-old is
  always evaluated under the first and can be redirected under the second (`infant_seven_months_differs`); trauma
  older than 48 h is an exception only under the second (`old_trauma_differs`). The pilot is the special regime.
  Portaria 23/2025 art. 5 n.º 5 r) lists a patient category (chronic patients) among triage flowcharts.
* Portaria 23/2025 art. 9 n.º 1 puts SU-triaged «verde»/«azul» patients in the order a) b) c), while n.º 2 sends
  them from the CSP open consultation straight to the Consulta de Agudos (`su_route_orders_differ`); n.º 1 c)
  anchors the 72 h on the SNS24 contact, which SU-triaged patients may not have had. If no option is available the
  article gives no destination (`routeN1` returns `none`). n.º 1 b) "até 72 horas" also admits slots under 48 h that
  n.º 5 ("nas 48 a 72 horas seguintes") does not (`deferred_windows_differ`). n.º 7 ("2 períodos simultâneos de 6
  horas, das 8 às 14 horas") is not modelled.
* Portaria 188/2025 art. 2 n.º 2: the process "deve iniciar-se três anos antes" and its first phase, including a
  six-month participation, must be done "até três anos antes": the participation must start before that date
  (`calendar_participation_starts_before_process_date`), so "iniciar-se" reads as a latest start. n.º 7 cites the
  revoked n.º 1 (n.º 2 and n.º 6 still apply).
* Portaria 291/2025 art. 3 n.º 6 f) calls the annual report the one "referido no n.º 4" (it is in n.º 3) and g)
  calls the semestral evaluation the one in "número anterior" (it is n.º 4): wrong cross-references that do not
  change the duties.
* Portaria 216/2024 art. 3: the Q4 report (31 March) gets about a month more than the general rule would give
  (`q4_deadline_later_than_general_rule`).
* Portaria 374/2023 art. 5 n.º 7: the maximum admissible errors are in the annex (not in the article): not modelled.

## Left out
Portaria 216/2024 art. 3 n.º 6-11 (content of reports, confidentiality), art. 2 n.º 2, 5, 7, 9 (ANACOM powers);
Portaria 291/2025 art. 3 n.º 1, 6, 7, 10 (duties and contract content); Portaria 23/2025 art. 7 n.º 5-6 and art. 9
n.º 3, 6-7 (access to schedules, staffing); Portaria 188/2025 art. 2 n.º 3-6, 8 (content, accompaniment, approval).
-/

namespace Law.Acts.Varios.P2076

open Law

/-! ## Date helpers -/

/-- Add `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` years, clamping 29 February. -/
def subYears (t : Date) (k : Nat) : Date :=
  ⟨t.y - k, t.m, min t.d (Date.daysInMonth (t.y - k) t.m)⟩

/-- First working day on or after `t`, searching at most `fuel` days. -/
def firstWorkingFrom (wd : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | fuel + 1 => if wd t then t else firstWorkingFrom wd (t.addDays 1) fuel

/-- The `n`-th working day after `t` (`t` itself not counted). -/
def addWorkingDays (wd : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => addWorkingDays wd (firstWorkingFrom wd (t.addDays 1) 31) n

def prevDay (t : Date) : Date := Date.ofDays (t.toDays - 1)

/-- Last working day on or before `t`, searching at most `fuel` days back. -/
def lastWorkingOnOrBefore (wd : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | fuel + 1 => if wd t then t else lastWorkingOnOrBefore wd (prevDay t) fuel

def lastDayOfMonth (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem date_lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-- Sample calendar for examples: Monday to Friday (holidays ignored). -/
def weekdaysOnly (t : Date) : Bool := decide (Date.weekday t < 5)

/-! ## Portaria 374/2023 [anexo] art. 5 — metrological verification of pre-packages -/

/-- Source: Portaria 374/2023 [anexo] art. 5 n.º 5 (vigor 2025-02-28). Lot size: at the end of the filling line it
equals the maximum hourly production of the line; in the other cases it is limited to 10 000 units. -/
def lotSizeAdmissible (endOfFillingLine : Bool) (maxHourlyProduction lot : Nat) : Bool :=
  if endOfFillingLine then lot == maxHourlyProduction else decide (lot ≤ 10000)

/-- Source: Portaria 374/2023 [anexo] art. 5 n.º 3 e 4 (vigor 2025-02-28). Destructive statistical control only when
non-destructive control cannot be used. -/
def destructiveControlAllowed (nonDestructivePossible : Bool) : Bool := !nonDestructivePossible

/-- Source: Portaria 374/2023 [anexo] art. 5 n.º 1 e 6 (vigor 2025-02-28). Number of units checked by non-destructive
control: the whole lot when it has fewer than 100 units, otherwise the sample size of the annex plan (parameter). -/
def nonDestructiveSampleSize (lot annexPlanSample : Nat) : Nat :=
  if lot < 100 then lot else annexPlanSample

/-- Source: Portaria 374/2023 [anexo] art. 5 n.º 1 (vigor 2025-02-28). Verification at least once a year. -/
def annualVerificationMet (verificationsInYear : Nat) : Bool := decide (1 ≤ verificationsInYear)

/-- The 10 000-unit cap does not bind end-of-line lots: a 20 000-unit hourly line is a valid lot only there. -/
theorem end_of_line_lot_not_capped :
    lotSizeAdmissible true 20000 20000 = true ∧ lotSizeAdmissible false 20000 20000 = false := by decide

/-! ## Portaria 127/2024 [corpo] art. 1 — extended deadline -/

/-- Source: Portaria 127/2024 [corpo] art. 1 (vigor 1900-01-01). The deadline of Portaria 335/2023 art. 1 is
extended to 31 October 2024. -/
def extendedDeadline : Date := ⟨2024, 10, 31⟩

/-- Source: Portaria 127/2024 [corpo] art. 1 (vigor 1900-01-01). An act on date `d` is within the extended deadline. -/
def withinExtendedDeadline (d : Date) : Bool := decide (d ≤ extendedDeadline)

/-! ## Portaria 129/2024 [corpo] art. 2 — transitional regime for ISP refund (collective passenger transport) -/

/-- Source: Portaria 129/2024 [corpo] art. 2 n.º 1 (vigor 1900-01-01). A provisional admission by AT has effect on `d`
from the date Portaria 453-A/2023 produced effects (`effects453A`, parameter). -/
def provisionalAdmissionEffective (admitted : Bool) (effects453A d : Date) : Bool :=
  admitted && decide (effects453A ≤ d)

/-- Source: Portaria 129/2024 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Partial ISP refund for refuelling at admitted
stations from 1 January 2024. -/
def refundEligible (admitted : Bool) (refuel : Date) : Bool :=
  admitted && decide ((⟨2024, 1, 1⟩ : Date) ≤ refuel)

/-- Source: Portaria 129/2024 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Communications on refuelling in the first
half of 2024 may be made until 31 July 2024 (in addition to the general deadline, a parameter). -/
def communicationTimely (generalDeadline refuel comm : Date) : Bool :=
  decide (comm ≤ generalDeadline) ||
    (refuel.y == 2024 && decide (refuel.m ≤ 6) && decide (comm ≤ (⟨2024, 7, 31⟩ : Date)))

/-- A refuelling of 2023 is never refunded under this article, even if the station was admitted. -/
theorem refuel_2023_not_refunded (d : Date) (h : d.y = 2023) (hm : d.m ≤ 12) (hd : d.d ≤ 31) :
    refundEligible true d = false := by
  unfold refundEligible
  simp only [Bool.true_and, decide_eq_false_iff_not, date_le_iff, Date.key]
  omega

/-! ## Portaria 71/2024 [corpo] art. 3 and Portaria 23/2025 [decreto] art. 5 — access to the urgency service -/

inductive TriageColour | red | orange | yellow | green | blue
  deriving DecidableEq, Repr

/-- Manchester triage flowcharts listed in both articles (`other` = any unlisted flowchart). -/
inductive Flowchart
  | aggression | std | apparentDrunkenness | chemicals | wounds | pregnancy | giBleeding | jaundice
  | vaginalBleeding | localInfection | eyeProblems | fall | burns | overdose | headInjury | seizures
  | foreignBody | other
  deriving DecidableEq, Repr

structure SUPatient where
  ageMonths : Nat
  bedriddenNoSelfMobility : Bool
  traumaHoursAgo : Option Nat
  acuteCardiovascular : Bool
  /-- Duration of the progressive installation of a neurological deficit, in hours. -/
  neuroDeficitInstallHours : Option Nat
  /-- Acute psychiatric, obstetric or other situation needing urgent, non-deferrable treatment (judgment). -/
  acuteUrgentNonDeferrable : Bool
  escortedBySecurityForces : Bool
  forensicIndication : Bool
  flowchart : Flowchart
  activeOncology : Bool
  immunosuppression : Bool
  chronicKidney : Bool
  peripheralArterial : Bool
  chronicFollowedInHospital : Bool
  deriving DecidableEq, Repr

inductive SUOutcome | referredBySNS24 | observedInSU | redirectedOutsideSU
  deriving DecidableEq, Repr

def listedFlowchart : Flowchart → Bool
  | .other => false
  | _ => true

/-- Source: Portaria 71/2024 [corpo] art. 3 n.º 4 (vigor 2024-12-20). Situations where evaluation in the SU is
mandatory despite «azul»/«verde» triage: a)-i), including trauma under 48 h, subacute neurological deficits installed
in more than 24 h and less than 30 days, age under 1 year or at least 70, listed flowcharts and histories. -/
def mandatoryEvaluation71 (p : SUPatient) : Bool :=
  p.bedriddenNoSelfMobility
  || (match p.traumaHoursAgo with | some h => decide (h < 48) | none => false)
  || p.acuteCardiovascular
  || (match p.neuroDeficitInstallHours with | some h => decide (24 < h) && decide (h < 720) | none => false)
  || p.acuteUrgentNonDeferrable
  || decide (p.ageMonths < 12) || decide (70 * 12 ≤ p.ageMonths)
  || p.escortedBySecurityForces || p.forensicIndication
  || listedFlowchart p.flowchart
  || p.activeOncology || p.immunosuppression || p.chronicKidney || p.peripheralArterial

/-- Source: Portaria 71/2024 [corpo] art. 3 n.º 1, 2 e 3 (vigor 2024-12-20). Outcome for a patient arriving without
prior referral: exceptions of n.º 4 are evaluated in the SU; otherwise SNS24 routing; failing that, registration and
triage, and «azul»/«verde» patients are not observed if an appointment for the same or next day is booked. -/
def outcome71 (p : SUPatient) (sns24Routed : Bool) (c : TriageColour) (appointmentDayOffset : Option Nat) :
    SUOutcome :=
  if mandatoryEvaluation71 p then .observedInSU
  else if sns24Routed then .referredBySNS24
  else if (c == .green || c == .blue) &&
      (match appointmentDayOffset with | some k => decide (k ≤ 1) | none => false) then .redirectedOutsideSU
  else .observedInSU

/-- Source: Portaria 23/2025 [decreto] art. 5 n.º 4 e 5 (vigor 1900-01-01). Paediatric pilot exceptions: any trauma,
any neurological deficit, age under 6 months, listed flowcharts, chronic patients followed in hospital. -/
def mandatoryEvaluation23 (p : SUPatient) : Bool :=
  p.bedriddenNoSelfMobility || p.traumaHoursAgo.isSome || p.acuteCardiovascular
  || p.neuroDeficitInstallHours.isSome || p.acuteUrgentNonDeferrable
  || decide (p.ageMonths < 6)
  || p.escortedBySecurityForces || p.forensicIndication
  || listedFlowchart p.flowchart || p.chronicFollowedInHospital

/-- Source: Portaria 23/2025 [decreto] art. 5 n.º 1, 2 e 3 (vigor 1900-01-01). Outcome in the paediatric pilot:
exceptions observed in the SU; otherwise SNS 24 routing; failing that, triage and redirection of «azul»/«verde»
patients when their routing is guaranteed. -/
def outcome23 (p : SUPatient) (sns24Routed : Bool) (c : TriageColour) (routingGuaranteed : Bool) : SUOutcome :=
  if mandatoryEvaluation23 p then .observedInSU
  else if sns24Routed then .referredBySNS24
  else if (c == .green || c == .blue) && routingGuaranteed then .redirectedOutsideSU
  else .observedInSU

/-- A plain patient with no exception flag. -/
def plainPatient (ageMonths : Nat) : SUPatient :=
  { ageMonths, bedriddenNoSelfMobility := false, traumaHoursAgo := none, acuteCardiovascular := false,
    neuroDeficitInstallHours := none, acuteUrgentNonDeferrable := false, escortedBySecurityForces := false,
    forensicIndication := false, flowchart := .other, activeOncology := false, immunosuppression := false,
    chronicKidney := false, peripheralArterial := false, chronicFollowedInHospital := false }

/-- Exceptions are never redirected (Portaria 71/2024), whatever the colour or appointment. -/
theorem exception_never_redirected71 (p : SUPatient) (s : Bool) (c : TriageColour) (a : Option Nat)
    (h : mandatoryEvaluation71 p = true) : outcome71 p s c a = .observedInSU := by
  simp [outcome71, h]

/-- A 7-month-old «azul» child is always evaluated under Portaria 71/2024 but redirected under the pilot. -/
theorem infant_seven_months_differs :
    outcome71 (plainPatient 7) false .blue (some 0) = .observedInSU ∧
    outcome23 (plainPatient 7) false .blue true = .redirectedOutsideSU := by decide

/-- Trauma 72 h old: an exception only in the pilot. -/
theorem old_trauma_differs :
    outcome71 { plainPatient 120 with traumaHoursAgo := some 72 } false .green (some 1) = .redirectedOutsideSU ∧
    outcome23 { plainPatient 120 with traumaHoursAgo := some 72 } false .green true = .observedInSU := by decide

/-- Portaria 71/2024: an appointment two days later does not allow redirection. -/
theorem appointment_day_after_next_not_enough :
    outcome71 (plainPatient 480) false .green (some 2) = .observedInSU := by decide

/-! ## Portaria 358/2024 [corpo] art. 1 — normal pension age in 2026 -/

/-- Source: Portaria 358/2024 [corpo] art. 1 (vigor 1900-01-01). Normal age of access to the old-age pension of the
general regime in 2026: 66 years and 9 months, in months. -/
def normalPensionAge2026Months : Nat := 66 * 12 + 9

/-- Source: Portaria 358/2024 [corpo] art. 1 (vigor 1900-01-01). A person born on `birth` has the normal pension age
on date `d` of 2026. -/
def hasNormalAge2026 (birth d : Date) : Bool :=
  d.y == 2026 && decide (addMonths birth normalPensionAge2026Months ≤ d)

/-- The last birth date reaching the 2026 normal age within 2026 is 31 March 1960. -/
theorem cohort_boundary_2026 :
    hasNormalAge2026 ⟨1960, 3, 31⟩ ⟨2026, 12, 31⟩ = true ∧
    hasNormalAge2026 ⟨1960, 4, 1⟩ ⟨2026, 12, 31⟩ = false := by decide +kernel

/-! ## Portaria 216/2024 [decreto] — postal universal service quality -/

/-- Source: Portaria 216/2024 [decreto] art. 2 n.º 3 (vigor 2025-02-08). CTT must send ANACOM the information on each
contracting fact a)-d) within 5 working days of its occurrence. -/
def factNoticeTimely (wd : Date → Bool) (occurrence sent : Date) : Bool :=
  decide (sent ≤ addWorkingDays wd occurrence 5)

/-- A new procedure must be notified to ANACOM 30 working days before its launch, counted back from
it.

Source: Portaria 216/2024 [decreto] art. 2 n.º 6 (vigor 2025-02-08); DL 4/2015 [anexo] art. 87 b),
c) (vigor 1900-01-01), counted back. -/
def newProcedureNoticeTimely (wd : Date → Bool) (notice launch : Date) : Bool :=
  decide (addWorkingDays wd (prevDay notice) 30 < launch)

/-- For a launch on Friday 2 October 2026, Sunday 23 August is too late and Friday the 21st is in
time. -/
example :
    let noticed := fun notice : Date => newProcedureNoticeTimely weekdaysOnly notice ⟨2026, 10, 2⟩
    noticed ⟨2026, 8, 23⟩ = false ∧ noticed ⟨2026, 8, 21⟩ = true := by decide +kernel

/-- Source: Portaria 216/2024 [decreto] art. 2 n.º 8 (vigor 2025-02-08). The reference period for IQS compliance is
the calendar year containing `d`. -/
def referenceYear (d : Date) : Date × Date := (⟨d.y, 1, 1⟩, ⟨d.y, 12, 31⟩)

/-- Source: Portaria 216/2024 [decreto] art. 3 n.º 1 e 2 (vigor 2025-02-08). Deadline of the report on quarter `q`
(1-4) of year `y`: last working day of the second month after the quarter, except Q4 (and the annual report),
due 31 March of the following year. -/
def quarterlyReportDeadline (wd : Date → Bool) (y q : Nat) : Date :=
  if q = 4 then ⟨y + 1, 3, 31⟩ else lastWorkingOnOrBefore wd (lastDayOfMonth y (3 * q + 2)) 31

/-- Source: Portaria 216/2024 [decreto] art. 3 n.º 2 e 4 (vigor 2025-02-08). Annual reports (including the
disaggregated annual data of n.º 4) are due 31 March of the following year. -/
def annualReportDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- With a Monday-Friday calendar: the 2025 Q1 report is due Friday 30 May 2025, and the Q4 report on 31 March 2026,
later than the general rule would give (last working day of February 2026, the 27th). -/
theorem q4_deadline_later_than_general_rule :
    quarterlyReportDeadline weekdaysOnly 2025 1 = ⟨2025, 5, 30⟩ ∧
    lastWorkingOnOrBefore weekdaysOnly (lastDayOfMonth 2026 2) 31 = ⟨2026, 2, 27⟩ ∧
    lastWorkingOnOrBefore weekdaysOnly (lastDayOfMonth 2026 2) 31 < quarterlyReportDeadline weekdaysOnly 2025 4 := by
  decide +kernel

/-- Source: Portaria 216/2024 [decreto] art. 5 n.º 1, 2 e 3 (vigor 1900-01-01). An event can ground a deduction
request only if it is force majeure or external to CTT's control, affects quality, and is not an internal labour
disturbance. -/
def deductionEventQualifies (externalOrForceMajeure impactsQuality internalLabourDisturbance : Bool) : Bool :=
  externalOrForceMajeure && impactsQuality && !internalLabourDisturbance

/-- Source: Portaria 216/2024 [decreto] art. 5 n.º 4 (vigor 1900-01-01). The written request is due within 60 working
days of the end of the event. -/
def deductionRequestTimely (wd : Date → Bool) (eventEnd request : Date) : Bool :=
  decide (request ≤ addWorkingDays wd eventEnd 60)

/-- Source: Portaria 216/2024 [decreto] art. 5 n.º 6 (vigor 1900-01-01). ANACOM notifies its decision within 45
working days of receiving the request. -/
def anacomDecisionTimely (wd : Date → Bool) (receipt notification : Date) : Bool :=
  decide (notification ≤ addWorkingDays wd receipt 45)

theorem internal_strike_never_qualifies (e i : Bool) : deductionEventQualifies e i true = false := by
  simp [deductionEventQualifies]

/-- Source: Portaria 216/2024 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The 2021 ANACOM PQS/IQS regime applies
until 31 December 2024. -/
def oldRegimeInForce (d : Date) : Bool := decide (d ≤ (⟨2024, 12, 31⟩ : Date))

/-- Source: Portaria 216/2024 [decreto] art. 7 n.º 1 e 2 (vigor 1900-01-01). The new PQS/IQS apply from
1 January 2025 and remain in force (beyond the end of the concession) until a replacing portaria (`replacedOn`). -/
def newRegimeInForce (replacedOn : Option Date) (d : Date) : Bool :=
  decide ((⟨2025, 1, 1⟩ : Date) ≤ d) && (match replacedOn with | some r => decide (d < r) | none => true)

/-- n.º 1 read alone ("vigoram até ao final do atual contrato de concessão"). -/
def newRegimeInForceN1Only (concessionEnd d : Date) : Bool :=
  decide ((⟨2025, 1, 1⟩ : Date) ≤ d) && decide (d ≤ concessionEnd)

/-- No gap and no overlap between the two regimes on valid dates (before any replacement). -/
theorem regimes_partition (d : Date) (hm1 : 1 ≤ d.m) (hm : d.m ≤ 12) (hd1 : 1 ≤ d.d) (hd : d.d ≤ 31) :
    oldRegimeInForce d = !newRegimeInForce none d := by
  simp only [oldRegimeInForce, newRegimeInForce, Bool.and_true]
  by_cases h : d ≤ (⟨2024, 12, 31⟩ : Date)
  · have : ¬ ((⟨2025, 1, 1⟩ : Date) ≤ d) := by
      rw [date_le_iff] at h ⊢; simp only [Date.key] at h ⊢; omega
    simp [h, this]
  · have : (⟨2025, 1, 1⟩ : Date) ≤ d := by
      rw [date_le_iff] at h ⊢; simp only [Date.key] at h ⊢; omega
    simp [h, this]

/-- n.º 2 keeps the regime alive after the end of the concession, which n.º 1 alone would not. -/
theorem n2_extends_beyond_concession :
    newRegimeInForce none ⟨2031, 1, 1⟩ = true ∧ newRegimeInForceN1Only ⟨2030, 12, 31⟩ ⟨2031, 1, 1⟩ = false := by
  decide

/-! ## Portaria 33/2024 [corpo] art. 2 — monthly remuneration declaration -/

/-- Source: Portaria 33/2024 [corpo] art. 2 n.º 3 e 4 (vigor 1900-01-01). Effective filing date: the submission date,
provided detected errors are corrected within 30 days (counted from `clockStart`, which the text leaves open);
otherwise the declaration has no effect (`none`). -/
def effectiveSubmission (submission : Date) (hadErrors : Bool) (clockStart : Date) (correctedOn : Option Date) :
    Option Date :=
  if !hadErrors then some submission
  else match correctedOn with
    | some c => if c ≤ clockStart.addDays 30 then some submission else none
    | none => none

/-- Source: Portaria 33/2024 [corpo] art. 2 n.º 5 e 6 (vigor 1900-01-01). An individual paying dependent-work income
may declare it in the annual modelo 10 if not registered for business activity, or if that income is not exclusively
related to it, and only if no withholding was made. -/
def modelo10OptionAvailable (individual registeredForBusiness incomeExclusivelyBusiness withheld : Bool) : Bool :=
  individual && (!registeredForBusiness || !incomeExclusivelyBusiness) && !withheld

/-- Source: Portaria 33/2024 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Electronic transmission is mandatory unless the
n.º 5 option is exercised. -/
def electronicFilingRequired (modelo10OptionExercised : Bool) : Bool := !modelo10OptionExercised

/-- Correcting on day 30 keeps the original submission date; on day 31 the declaration is void. -/
theorem correction_cliff :
    effectiveSubmission ⟨2024, 3, 10⟩ true ⟨2024, 3, 10⟩ (some ⟨2024, 4, 9⟩) = some ⟨2024, 3, 10⟩ ∧
    effectiveSubmission ⟨2024, 3, 10⟩ true ⟨2024, 3, 10⟩ (some ⟨2024, 4, 10⟩) = none := by decide

theorem withholding_excludes_modelo10 (i r e : Bool) : modelo10OptionAvailable i r e true = false := by
  simp [modelo10OptionAvailable]

/-! ## Portaria 108/2025 [decreto] art. 4 -/

/-- Source: Portaria 108/2025 [decreto] art. 4 n.º 1 (vigor 2025-09-20). Arts. 5-11 of Portaria 328/2024/1 must be
operationalised within at most 180 consecutive days from the appointment of the organs. -/
def operationalisationTimely (appointment done : Date) : Bool :=
  decide (done ≤ appointment.addDays 180)

/-! ## Portaria 23/2025 [decreto] — paediatric urgency pilot -/

inductive PilotArea | lisboaValeTejo | leiria | santarem | caldasDaRainha | amPorto | otherRegion
  deriving DecidableEq, Repr

/-- Source: Portaria 23/2025 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Hospitals in the listed areas take part;
hospitals elsewhere take part if they express interest. -/
def participatesInPilot (area : PilotArea) (expressedInterest : Bool) : Bool :=
  area != .otherRegion || expressedInterest

/-- Source: Portaria 23/2025 [decreto] art. 2 n.º 5 (vigor 1900-01-01). Impact evaluation at the end of three months
from implementation; national roll-out may follow only after a positive appraisal. -/
def nationalRolloutPermitted (implementation d : Date) (positiveAppraisal : Bool) : Bool :=
  decide (addMonths implementation 3 ≤ d) && positiveAppraisal

inductive ULS | santaMaria | saoJose | lisboaOcidental | saoJoao | santoAntonio | matosinhos | gaiaEspinho | other
  deriving DecidableEq, Repr

inductive CACP | lisboa | porto
  deriving DecidableEq, Repr

/-- Source: Portaria 23/2025 [decreto] art. 7 n.º 2 (vigor 1900-01-01). CAC-P covering each ULS. -/
def cacpFor : ULS → Option CACP
  | .santaMaria | .saoJose | .lisboaOcidental => some .lisboa
  | .saoJoao | .santoAntonio | .matosinhos | .gaiaEspinho => some .porto
  | .other => none

inductive PaedDest | cspOpen | cspDeferred | cacp | hospitalAcuteClinic
  deriving DecidableEq, Repr

/-- Source: Portaria 23/2025 [decreto] art. 7 n.º 2, 3 e 4 (vigor 1900-01-01). In CAC-P areas: SU-triaged
«verde»/«azul» patients go to the CAC-P; SNS24 mild acute cases go first to the CSP (open consultation within 24 h,
or deferred consultation booked within 72 h), and to the CAC-P when the CSP has no answer. -/
def routeWithCACP (fromSU : Bool) (cspOpenSlotHours cspDeferredSlotHours : Option Nat) : PaedDest :=
  if fromSU then .cacp
  else match cspOpenSlotHours, cspDeferredSlotHours with
    | some h, _ => if h ≤ 24 then .cspOpen else
        (match cspDeferredSlotHours with | some k => if k ≤ 72 then .cspDeferred else .cacp | none => .cacp)
    | none, some k => if k ≤ 72 then .cspDeferred else .cacp
    | none, none => .cacp

structure CACPSetup where
  dedicatedTeam : Bool
  paediatricians : Nat
  nurses : Nat
  opensAt : Nat
  closesAt : Nat
  daysPerWeek : Nat
  diagnosticsAvailable : Bool

/-- Source: Portaria 23/2025 [decreto] art. 8 (vigor 1900-01-01). Minimum CAC-P requirements: dedicated team, at least
one paediatrician and one nurse, open 8:00-23:00 seven days a week, diagnostic tests available. -/
def cacpCompliant (s : CACPSetup) : Bool :=
  s.dedicatedTeam && decide (1 ≤ s.paediatricians) && decide (1 ≤ s.nurses) && decide (s.opensAt ≤ 8)
    && decide (23 ≤ s.closesAt) && s.daysPerWeek == 7 && s.diagnosticsAvailable

/-- Source: Portaria 23/2025 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Outside CAC-P areas, priority order:
a) CSP open consultation, b) CSP deferred consultation within 72 h, c) hospital acute paediatric clinic within 72 h.
`none` when no option is available (the article gives no further destination). -/
def routeN1 (cspOpenAvailable : Bool) (cspDeferredHours acuteClinicHours : Option Nat) : Option PaedDest :=
  if cspOpenAvailable then some .cspOpen
  else match cspDeferredHours with
    | some h => if h ≤ 72 then some .cspDeferred else
        (match acuteClinicHours with | some k => if k ≤ 72 then some .hospitalAcuteClinic else none | none => none)
    | none => match acuteClinicHours with
      | some k => if k ≤ 72 then some .hospitalAcuteClinic else none
      | none => none

/-- Source: Portaria 23/2025 [decreto] art. 9 n.º 2 (vigor 1900-01-01). SU-triaged «verde»/«azul» patients: CSP open
consultation, otherwise the hospital Consulta de Agudos within the following 72 h. -/
def routeSUN2 (cspOpenAvailable : Bool) (acuteClinicHours : Option Nat) : Option PaedDest :=
  if cspOpenAvailable then some .cspOpen
  else match acuteClinicHours with
    | some k => if k ≤ 72 then some .hospitalAcuteClinic else none
    | none => none

/-- Source: Portaria 23/2025 [decreto] art. 9 n.º 1 a) e n.º 4 (vigor 1900-01-01). The CSP open consultation works
from 8:00 to 20:00 (`hour` is the starting hour of a slot). -/
def cspOpenConsultationHour (hour : Nat) : Bool := decide (8 ≤ hour) && decide (hour < 20)

/-- Source: Portaria 23/2025 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Deferred observation set by SNS24 falls 48 to
72 hours after the contact. -/
def deferredWindowN5 (hours : Nat) : Bool := decide (48 ≤ hours) && decide (hours ≤ 72)

/-- For an SU-triaged patient with no open CSP slot but a deferred one, n.º 1 and n.º 2 route differently. -/
theorem su_route_orders_differ :
    routeN1 false (some 48) (some 48) = some .cspDeferred ∧ routeSUN2 false (some 48) = some .hospitalAcuteClinic := by
  decide

/-- n.º 1 b) accepts a 24 h deferred slot that n.º 5 excludes. -/
theorem deferred_windows_differ : routeN1 false (some 24) none = some .cspDeferred ∧ deferredWindowN5 24 = false := by
  decide

/-! ## Portaria 188/2025 [decreto] art. 2 — river basin management plans -/

/-- Source: Portaria 188/2025 [decreto] art. 2 n.º 2 (vigor 2026-10-24). Start of the revision process of a cycle
beginning on `cycleStart`: three years before. -/
def revisionStart (cycleStart : Date) : Date := subYears cycleStart 3

structure PGRHMilestones where
  calendarDone : Date
  calendarParticipationMonths : Nat
  qsigaDone : Date
  qsigaParticipationMonths : Nat
  draftDone : Date
  draftParticipationMonths : Nat

/-- Source: Portaria 188/2025 [decreto] art. 2 n.º 2 a), b) e c) (vigor 2026-10-24). Calendar and work programme by
three years before the cycle, QSiGA by two years before, draft plan by one year before, each with a six-month
public participation phase. -/
def milestonesCompliant (cycleStart : Date) (m : PGRHMilestones) : Bool :=
  decide (m.calendarDone ≤ subYears cycleStart 3) && m.calendarParticipationMonths == 6 &&
  decide (m.qsigaDone ≤ subYears cycleStart 2) && m.qsigaParticipationMonths == 6 &&
  decide (m.draftDone ≤ subYears cycleStart 1) && m.draftParticipationMonths == 6

/-- Six months after a valid date is strictly later. -/
theorem addMonths_six_later (p : Date) (hm1 : 1 ≤ p.m) (hm : p.m ≤ 12) (hd1 : 1 ≤ p.d) (hd : p.d ≤ 31)
    (hdim : 1 ≤ Date.daysInMonth (p.y + (p.m - 1 + 6) / 12) ((p.m - 1 + 6) % 12 + 1)) :
    p < addMonths p 6 := by
  have h1 : 1 ≤ min p.d (Date.daysInMonth (p.y + (p.m - 1 + 6) / 12) ((p.m - 1 + 6) % 12 + 1)) :=
    Nat.le_min.mpr ⟨hd1, hdim⟩
  rw [date_lt_iff]
  simp only [Date.key, addMonths]
  generalize min p.d (Date.daysInMonth (p.y + (p.m - 1 + 6) / 12) ((p.m - 1 + 6) % 12 + 1)) = c at *
  omega

/-- If the six-month participation of phase a) ends by the calendar deadline, it starts strictly before the date
on which n.º 2 says the process "deve iniciar-se". -/
theorem calendar_participation_starts_before_process_date (cycleStart p : Date)
    (hm1 : 1 ≤ p.m) (hm : p.m ≤ 12) (hd1 : 1 ≤ p.d) (hd : p.d ≤ 31)
    (hdim : 1 ≤ Date.daysInMonth (p.y + (p.m - 1 + 6) / 12) ((p.m - 1 + 6) % 12 + 1))
    (hend : addMonths p 6 ≤ subYears cycleStart 3) : p < revisionStart cycleStart := by
  have := addMonths_six_later p hm1 hm hd1 hd hdim
  rw [date_lt_iff] at this ⊢
  rw [date_le_iff] at hend
  unfold revisionStart
  omega

/-! ## Portaria 291/2025 [corpo] art. 3 — national suicide-prevention line -/

/-- Source: Portaria 291/2025 [corpo] art. 3 n.º 3 (vigor 2025-09-19). The annual report on year `y` is due by the
end of the first quarter of `y + 1`. -/
def annualLineReportDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Portaria 291/2025 [corpo] art. 3 n.º 8 (vigor 2025-09-19). Clinical coordinator: health professional with
training or specialisation in mental health and at least 5 years of proven experience in suicide prevention. -/
def coordinatorEligible (healthProfessional mentalHealthTraining : Bool) (yearsExperience : Nat) : Bool :=
  healthProfessional && mentalHealthTraining && decide (5 ≤ yearsExperience)

/-- Source: Portaria 291/2025 [corpo] art. 3 n.º 9 (vigor 2025-09-19). Commission of two years, renewable twice for
equal periods: total months after `renewals` renewals (`none` beyond two). -/
def commissionMonths (renewals : Nat) : Option Nat :=
  if renewals ≤ 2 then some (24 * (renewals + 1)) else none

/-- Source: Portaria 291/2025 [corpo] art. 3 n.º 9 (vigor 2025-09-19). End of the commission. -/
def commissionEnd (start : Date) (renewals : Nat) : Option Date :=
  (commissionMonths renewals).map (addMonths start)

/-- The coordinator can serve at most six years. -/
theorem commission_at_most_six_years (r m : Nat) (h : commissionMonths r = some m) : m ≤ 72 := by
  unfold commissionMonths at h
  split at h
  · cases h; omega
  · cases h

/-! ## Portaria 423/2025 [corpo] — liability insurance of medical physics specialists -/

/-- Source: Portaria 423/2025 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Minimum insured capital: 300 000 €. -/
def minInsuredCapital : Cents := 30000000

/-- Source: Portaria 423/2025 [corpo] art. 3 n.º 1 e 2 (vigor 1900-01-01). The capital, fixed per annuity and per
claim, must reach the minimum on both counts. -/
def insuredCapitalCompliant (perAnnuity perClaim : Cents) : Bool :=
  decide (minInsuredCapital ≤ perAnnuity) && decide (minInsuredCapital ≤ perClaim)

/-- Source: Portaria 423/2025 [corpo] art. 7 (vigor 1900-01-01). Policy number communicated to ERS and ACSS within
30 days after recognition. -/
def policyCommunicationTimely (recognition comm : Date) : Bool :=
  decide (comm ≤ recognition.addDays 30)

/-- Publication date of Portaria 423/2025 (DB header: Diário da República n.º 229/2025, 2025-11-26). -/
def publication423 : Date := ⟨2025, 11, 26⟩

/-- Source: Portaria 423/2025 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Holders of a valid certificate subscribe the
insurance within six months of publication. -/
def transitionalSubscriptionTimely (subscription : Date) : Bool :=
  decide (subscription ≤ addMonths publication423 6)

/-- Source: Portaria 423/2025 [corpo] art. 8 n.º 2 (vigor 1900-01-01). They communicate the policy number within 30
days after subscribing. -/
def transitionalCommunicationTimely (subscription comm : Date) : Bool :=
  decide (comm ≤ subscription.addDays 30)

/-- Latest compliant transitional path: subscription on 2026-05-26, communication on 2026-06-25. -/
theorem latest_transitional_dates :
    addMonths publication423 6 = ⟨2026, 5, 26⟩ ∧ (addMonths publication423 6).addDays 30 = ⟨2026, 6, 25⟩ := by
  decide +kernel

/-! ## Portaria 481/2025 [corpo] — support scheme -/

/-- Source: Portaria 481/2025 [corpo] art. 5 a) (vigor 1900-01-01). Co-financed equipment and installations may be
leased or sold before five years from the last payment only with prior IFAP authorisation. -/
def leaseOrSaleAllowed (lastPayment d : Date) (ifapAuthorised : Bool) : Bool :=
  ifapAuthorised || decide (addMonths lastPayment 60 ≤ d)

/-- Source: Portaria 481/2025 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Budget allocation: 15 000 000 €. -/
def budget481 : Cents := 1500000000

/-- Source: Portaria 481/2025 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Total grants within the allocation. -/
def withinBudget481 (grants : List Cents) : Bool := decide (grants.foldl (· + ·) 0 ≤ budget481)

inductive Beneficiary481 | agriculturalProducer | other
  deriving DecidableEq, Repr

/-- Source: Portaria 481/2025 [corpo] art. 7 n.º 1 e 2 (vigor 2026-04-30). Non-repayable grant up to 100 % of the
eligible investment, within the de minimis headroom of the beneficiary (Reg. 1408/2013 for agricultural producers,
Reg. 2023/2831 for the others; headroom is a parameter). -/
def grantAdmissible (b : Beneficiary481) (headroom : Beneficiary481 → Cents) (eligible grant : Cents) : Bool :=
  decide (0 ≤ grant) && decide (grant ≤ eligible) && decide (grant ≤ headroom b)

/-- Source: Portaria 481/2025 [corpo] art. 7 n.º 1 (vigor 2026-04-30). The support is not repayable. -/
def grantRepayable : Bool := false

theorem grant_le_min (b : Beneficiary481) (hr : Beneficiary481 → Cents) (e g : Cents)
    (h : grantAdmissible b hr e g = true) : g ≤ min e (hr b) := by
  simp only [grantAdmissible, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨_, h1⟩, h2⟩ := h
  unfold Cents at *
  omega

end Law.Acts.Varios.P2076
