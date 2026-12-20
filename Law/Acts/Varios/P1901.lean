import Law.Common

/-!
# Varios batch 1901: Portaria 394/2019 (purse-seine stop), Portaria 138-C/2021 (PRR housing funding),
# Regulamento da CMVM 1/2020 (prudential reporting), DLR 33/2009/M (homes for persons with disability),
# DLR 11/2015/M (cooperation agreements), DLR 23/2023/M (SESARAM performance points), DL 394-A/1984 (IVA)

## Articles formalized
* Portaria 394/2019 art. 3 (30 consecutive days of stop inside 2019-11-11..2020-05-31, mandatory without
  application, notice to DGRM within 3 working days of the start).
* Portaria 138-C/2021 art. 2 (eligible expenses, NZEB −20 % condition, cost-limit test without the efficiency
  increment, release on proof), art. 3-A (approval conditions, 5 working days, 25 % advance up to 95 %,
  provisional and final amount, annulment), art. 6 (5 % per NUTS II, end on 2024-07-01 except committed funds).
* Regulamento da CMVM 1/2020 art. 2 (quarterly deadline, monthly while below requirements, one-month plan),
  art. 4 (30 June of the following year), art. 4-A (annex by class and basis, AT1 condition for Class 3, one-month
  plan from the breach, contents of the plan), art. 4-B (annual/quarterly/monthly periodicity).
* DLR 33/2009/M art. 65 (who homes and residences take in, use of users' money), art. 66 (sports field, parking,
  reserved public-road space), art. 67 (capacity 5, matrimonial residences 2 + descendants, team, night presence).
* DLR 11/2015/M art. 7 (durations, 20-year minimum, 5-year periods renewed unless denounced 180 days ahead,
  renewal subject to authorisation of multi-year charges).
* DLR 23/2023/M art. 2 (4 points per biennium), art. 3 (1 point per non-evaluated year 2004-2022, −1 per
  negative year, 6-month minimum), art. 4 (medical careers 2012-2018), art. 6 (managers: last evaluation or
  1 point/year, 10 working days), art. 7 (informatics careers 2010-2018), art. 15 (entry into force, effects).
* DL 394-A/1984 art. 1 (who is obliged; dispensas for exempt-only persons and small 1983/1984 turnover;
  DGCI notice, 15 days; suspensive reclamation, 8 days; exclusion of exempt operations from turnover).

## Modelling choices and readings
* Money in escudos (`Nat`) for DL 394-A/1984; rates in milli-percent (`Rate`).
* Working days: Monday-Friday minus a caller-supplied holiday predicate; "no prazo de N dias úteis a contar de X"
  ends on the N-th working day after X.
* "No prazo de um mês" (CMVM art. 2 n.º 2 b), art. 4-A n.º 5): same day of the next month, clamped to its last day.
* "Até ao último dia do mês seguinte ao termo do trimestre": last day of the month after the quarter's last month.
* Portaria 394/2019 art. 3 n.º 3 «no prazo máximo de três dias úteis relativamente ao seu início» is read as a notice
  given at the latest on the third working day after the start.
* DLR 33/2009/M art. 66 n.º 2 «um lugar para cada quatro utentes»: two readings (rounded up / rounded down).
* DLR 23/2023/M art. 2 n.º 4 «Desempenho inadequado ... 1 a 1,999»: the score is in thousandths (1000..1999).
* Judgment-laden or out-of-batch conditions (art. 5 conditions of the Portaria 394/2019 regulation, art. 26 DL
  37/2018 entity type, art. 33 IVA Code conditions, "indícios seguros") are `Bool` inputs.

## Findings
* DLR 23/2023/M art. 2 n.º 3 (depends on the reading): the pharmacy careers were added to n.º 2 by
  DLR 2/2025/M art. 103 (in force 2025-07-03; its n.º 2 gives it effects from the entry into force
  of DLR 23/2023/M and opens no new period), but the option to refuse the 4 points (keep the last
  evaluation or ask for curricular weighting) must be exercised «no prazo de 15 dias úteis após a
  entrada em vigor do presente diploma». If that is DLR 23/2023/M, the period ended by 2023-07-20,
  two years before the pharmacy careers were covered
  (`pharmacy_option_window_closed_before_inclusion`). If for the added careers it runs from the
  entry into force of the amendment, since before it there was no option to exercise, or if n.º 1
  already covered them, nothing is lost.

## Notes (not findings)
* DLR 23/2023/M art. 1 n.º 2 and art. 15 n.º 2 still list the careers without «farmácia»; art. 15 n.º 7 already
  dates all pay effects to 1 January of the year of acquisition, so the omission changes nothing.
* Portaria 394/2019 art. 3: vessels that did not apply must stop (n.º 2) but the notice duty of n.º 3 covers only the
  «embarcação objeto da candidatura» (`non_applicant_stops_without_notice`). Spent rule (period ended 2020-05-31).
* Portaria 138-C/2021 art. 6 n.º 2: a contract signed on 2024-07-01 itself keeps the reservation («até àquela
  data») although the reservation «cessa a partir de» that day (`contract_on_cutoff_day_kept`); harmless edge.
* DLR 33/2009/M art. 67 n.º 3: a matrimonial residence with 4 or more descendants exceeds the general 5-user cap of
  n.º 2 (`matrimonial_can_exceed_general_cap`): special rule.
* CMVM art. 2 n.º 2 b) counts the plan month from the communication (other entities); art. 4-A n.º 5 from the breach
  (investment firms): different scopes, no conflict.
* DL 394-A/1984 art. 1 is a spent 1984-1985 transitional rule; formalized as stated.

## Left out
CMVM art. 4-A n.º 6 and art. 2 n.º 2 a) (e-mail address); art. 4-B a), b) (periodicity set by EU Regulation
2021/2284, not read); DLR 33/2009/M art. 66 n.º 4-5 ("sempre que possível", "privilegiar"); Portaria 138-C/2021
art. 3-A n.º 2, 5, 6, 8-9 (signature, homologation, later analysis: procedure).
-/

namespace Law.Acts.Varios.P1901

open Law

/-! ## Shared helpers -/

/-- Working day: Monday to Friday and not a holiday. -/
def isWorkingDay (hol : Date → Bool) (d : Date) : Bool := decide (d.weekday < 5) && !hol d

/-- First working day strictly after `d` (fuel bounds the search). -/
def nextWorkingDay (hol : Date → Bool) (d : Date) : Nat → Date
  | 0 => d.addDays 1
  | f + 1 => let n := d.addDays 1; if isWorkingDay hol n then n else nextWorkingDay hol n f

/-- The `k`-th working day after `d`. -/
def addWorkingDays (hol : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | k + 1 => nextWorkingDay hol (addWorkingDays hol d k) 30

def noHolidays : Date → Bool := fun _ => false

/-- Month following (y, m). -/
def monthAfter (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- Last day of the month following (y, m). -/
def endOfFollowingMonth (y m : Nat) : Date :=
  let p := monthAfter y m
  ⟨p.1, p.2, Date.daysInMonth p.1 p.2⟩

/-- One-month period: same day of next month, clamped to that month's last day. -/
def addOneMonth (d : Date) : Date :=
  let p := monthAfter d.y d.m
  ⟨p.1, p.2, min d.d (Date.daysInMonth p.1 p.2)⟩

/-! ## Portaria 394/2019 art. 3 -/

/-- Source: Portaria 394/2019 [decreto] art. 3 n.º 1 (vigor 1900-01-01). The stop must fall in 2019-11-11..2020-05-31. -/
def stopPeriodFirst : Date := ⟨2019, 11, 11⟩
/-- Source: Portaria 394/2019 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Last day of the window. -/
def stopPeriodLast : Date := ⟨2020, 5, 31⟩
/-- Source: Portaria 394/2019 [decreto] art. 3 n.º 1 (vigor 1900-01-01). 30 consecutive days of stop. -/
def stopDays : Nat := 30

/-- Source: Portaria 394/2019 [decreto] art. 3 n.º 1-2 (vigor 1900-01-01). Vessels licensed for purse seine in ICES zone 9 meeting the art. 5 conditions must stop, whether or not they applied for support. -/
def mustStop (purseSeineZone9 meetsArt5 _applied : Bool) : Bool := purseSeineZone9 && meetsArt5

/-- Source: Portaria 394/2019 [decreto] art. 3 n.º 1 (vigor 1900-01-01). A stop starting on `s` complies iff its 30 consecutive days lie inside the window. -/
def stopCompliant (s : Date) : Bool :=
  decide (stopPeriodFirst ≤ s) && decide (s.addDays (stopDays - 1) ≤ stopPeriodLast)

/-- Source: Portaria 394/2019 [decreto] art. 3 n.º 3 (vigor 1900-01-01). The owner of a vessel covered by an application notifies DGRM of the stop period at the latest 3 working days after its start (`none`: no notice duty). -/
def stopNoticeDeadline (hol : Date → Bool) (applied : Bool) (start : Date) : Option Date :=
  if applied then some (addWorkingDays hol start 3) else none

theorem latest_compliant_start :
    stopCompliant ⟨2020, 5, 2⟩ = true ∧ stopCompliant ⟨2020, 5, 3⟩ = false := by decide

theorem non_applicant_stops_without_notice (hol : Date → Bool) (s : Date) :
    mustStop true true false = true ∧ stopNoticeDeadline hol false s = none := by
  simp [mustStop, stopNoticeDeadline]

/-! ## Portaria 138-C/2021 -/

inductive Programme | paah | bolsaAlojamento
  deriving DecidableEq, Repr

/-- Source: Portaria 138-C/2021 [decreto] art. 2 n.º 1 (vigor 1900-01-01). PRR-eligible expense: a) PAAH — expense of art. 14, technical support of art. 16 or solutions of arts. 27-29 DL 37/2018, promoted by the persons of arts. 25-26; b) Bolsa de Alojamento — solutions of art. 4 n.º 4 DL 26/2021 other than rental, promoted by the entities of art. 12 n.º 1. -/
def expenseEligible : Programme → (listedExpense eligiblePromoter isRental : Bool) → Bool
  | .paah, e, p, _ => e && p
  | .bolsaAlojamento, e, p, r => e && p && !r

/-- Source: Portaria 138-C/2021 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Required reduction of primary energy demand below NZEB: at least 20 %. -/
def nzebReduction : Rate := 20000

/-- Source: Portaria 138-C/2021 [decreto] art. 2 n.º 2 (vigor 1900-01-01). For new buildings, energy-efficiency expenses are also eligible when primary energy demand is at least 20 % below the NZEB requirement. -/
def efficiencyExpensesEligible (newBuilding : Bool) (demand nzebRequirement : Nat) : Bool :=
  newBuilding && decide ((demand : Int) * 100000 ≤ (nzebRequirement : Int) * (100000 - nzebReduction))

/-- Source: Portaria 138-C/2021 [decreto] art. 2 n.º 3 (vigor 1900-01-01). The cost-controlled-housing ceilings and 1.º Direito reference values are tested on the cost without the estimated efficiency increment not required by national law. -/
def withinCostLimits (totalCost efficiencyIncrement ceiling : Cents) : Bool :=
  decide (totalCost - efficiencyIncrement ≤ ceiling)

/-- Source: Portaria 138-C/2021 [decreto] art. 2 n.º 4 (vigor 1900-01-01). Acquisition priced as a determinable obligation de facere: contracted at the applied value, released in full only on proof of the actual value. -/
def acquisitionFullyReleased (proofOfActualValue : Bool) : Bool := proofOfActualValue

theorem increment_never_hurts_cost_test (c i l : Cents) (h : 0 ≤ i) (hc : withinCostLimits c 0 l = true) :
    withinCostLimits c i l = true := by
  unfold withinCostLimits at *
  simp only [decide_eq_true_eq] at *
  unfold Cents at *
  omega

/-- Source: Portaria 138-C/2021 [decreto] art. 3-A n.º 1 (vigor 2026-04-15). Days to deliver the acceptance of the term of responsibility: 5 working days from IHRU's notification. -/
def acceptanceWorkingDays : Nat := 5

/-- Source: Portaria 138-C/2021 [decreto] art. 3-A n.º 1, 7 (vigor 2026-04-15). Approval of an art. 26 entity's application, as filled in, iff the acceptance is delivered within 5 working days of notification and the fund still has appropriation; failure of the notice requirements annuls it. -/
def applicationApproved (hol : Date → Bool) (notified delivered : Date) (fundAvailable meetsNoticeConditions : Bool) : Bool :=
  decide (delivered ≤ addWorkingDays hol notified acceptanceWorkingDays) && fundAvailable && meetsNoticeConditions

/-- Source: Portaria 138-C/2021 [decreto] art. 3-A n.º 3 (vigor 2026-04-15). First instalment (advance): 25 % of the financing. -/
def advanceBase : Rate := 25000
/-- Source: Portaria 138-C/2021 [decreto] art. 3-A n.º 3 (vigor 2026-04-15). Higher advance cap, for works promoted by entities of art. 26 a) or b) DL 37/2018 under art. 22 n.º 12: 95 %. -/
def advanceCap : Rate := 95000

/-- Source: Portaria 138-C/2021 [decreto] art. 3-A n.º 3 (vigor 2026-04-15). An advance rate `r` is lawful iff it is 25 %, or the works are promoted by an art. 26 a)/b) entity (and art. 22 n.º 12 conditions hold) and 25 % < r ≤ 95 %. -/
def advanceLawful (entityAorB art22n12 : Bool) (r : Rate) : Bool :=
  r == advanceBase || (entityAorB && art22n12 && decide (advanceBase < r) && decide (r ≤ advanceCap))

/-- Source: Portaria 138-C/2021 [decreto] art. 3-A n.º 4, 6 (vigor 2026-04-15). Non-reimbursable amount: the investment indicated by the entity until the analysis concludes, then the amount found by IHRU. -/
def comparticipation (indicated : Cents) (analysed : Option Cents) : Cents := analysed.getD indicated

theorem advance_bounds (a b : Bool) (r : Rate) (h : advanceLawful a b r = true) :
    advanceBase ≤ r ∧ r ≤ advanceCap := by
  unfold advanceLawful at h
  simp only [Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h
  unfold advanceBase advanceCap Rate at *
  omega

theorem other_entities_exactly_25 (b : Bool) (r : Rate) (h : advanceLawful false b r = true) : r = advanceBase := by
  simpa [advanceLawful] using h

/-- Source: Portaria 138-C/2021 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Share of the PRR amount for art. 1 a) reserved to each of the seven NUTS II: 5 %. -/
def nutsShare : Rate := 5000
/-- Source: Portaria 138-C/2021 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Number of NUTS II regions. -/
def nutsCount : Nat := 7
/-- Source: Portaria 138-C/2021 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The reservation ceases from 2024-07-01. -/
def reservationEnd : Date := ⟨2024, 7, 1⟩

/-- Source: Portaria 138-C/2021 [decreto] art. 6 n.º 1-2 (vigor 1900-01-01). Funds reserved to a NUTS II on `today`: kept before 2024-07-01; afterwards only funds committed by a financing contract signed up to that date. -/
def reservationApplies (today : Date) (contractSigned : Option Date) : Bool :=
  decide (today < reservationEnd) ||
    (match contractSigned with
     | some c => decide (c ≤ reservationEnd)
     | none => false)

theorem total_reserved_35_percent : (nutsCount : Int) * nutsShare = 35000 := by decide

theorem contract_on_cutoff_day_kept : reservationApplies ⟨2025, 1, 1⟩ (some reservationEnd) = true := by decide

/-! ## Regulamento da CMVM 1/2020 -/

/-- Source: Regulamento da CMVM 1/2020 [decreto] art. 2 n.º 1 (vigor 2022-08-27). Quarterly prudential report for quarter `q` (1-4) of year `y`: by the last day of the month after the quarter. -/
def quarterlyDeadline (y q : Nat) : Date := endOfFollowingMonth y (3 * q)

/-- Source: Regulamento da CMVM 1/2020 [decreto] art. 2 n.º 2 c), n.º 3 (vigor 2022-08-27). Month index `y*12 + (m-1)`; monthly reporting is due for every month from the month of the shortfall to the month of regularisation, inclusive. -/
def monthlyReportingDue (breachMonth regularisedMonth month : Nat) : Bool :=
  decide (breachMonth ≤ month) && decide (month ≤ regularisedMonth)

/-- Source: Regulamento da CMVM 1/2020 [decreto] art. 2 n.º 2 c) (vigor 2022-08-27). Monthly report for month (y, m): by the last day of the following month. -/
def monthlyDeadline (y m : Nat) : Date := endOfFollowingMonth y m

/-- Source: Regulamento da CMVM 1/2020 [decreto] art. 2 n.º 2 b) (vigor 2022-08-27). Viability plan within one month of the immediate communication of the shortfall. -/
def art2PlanDeadline (communicatedOn : Date) : Date := addOneMonth communicatedOn

theorem q4_deadline_next_january : quarterlyDeadline 2025 4 = ⟨2026, 1, 31⟩ := by decide

/-- Source: Regulamento da CMVM 1/2020 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Annual accounts for year `y`: by 30 June of `y + 1`. -/
def annualAccountsDeadline (y : Nat) : Date := ⟨y + 1, 6, 30⟩

/-- Source: Regulamento da CMVM 1/2020 [decreto] art. 4 n.º 1-3 (vigor 1900-01-01). Annual filing complete: management report (stating compliance with prudential requirements), financial statements, audit opinion and legal certification, other documents required by law, and the reservations/emphases information. -/
def annualFilingComplete (report statements opinionAndCLC others reservationsInfo reportCoversPrudential : Bool) : Bool :=
  report && statements && opinionAndCLC && others && reservationsInfo && reportCoversPrudential

inductive FirmClass | class2 | class3
  deriving DecidableEq, Repr

inductive Basis | individual | consolidated
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 1/2020 [decreto] art. 4-A n.º 1-2 (vigor 1900-01-01). Annex for the prudential information: Class 2 X (individual) / XI (consolidated); Class 3 XII / XIII. -/
def prudentialAnnex : FirmClass → Basis → Nat
  | .class2, .individual => 10
  | .class2, .consolidated => 11
  | .class3, .individual => 12
  | .class3, .consolidated => 13

/-- Source: Regulamento da CMVM 1/2020 [decreto] art. 4-A n.º 3 b) (vigor 1900-01-01). Part VI Regulation 2019/2033 information (Annex XV): Class 2 always; Class 3 only when issuing AT1 instruments. -/
def mustSendAnnexXV (c : FirmClass) (issuesAT1 : Bool) : Bool :=
  match c with
  | .class2 => true
  | .class3 => issuesAT1

/-- Source: Regulamento da CMVM 1/2020 [decreto] art. 4-A n.º 3 f) (vigor 1900-01-01). Balance sheet etc.: Annex XVI (individual) or XVII (consolidated). -/
def balanceAnnex : Basis → Nat
  | .individual => 16
  | .consolidated => 17

/-- Source: Regulamento da CMVM 1/2020 [decreto] art. 4-A n.º 5 (vigor 1900-01-01). Investment firms send the Annex III plan within one month of the breach, with business model, 3-year projections and scheduled measures. -/
def art4APlanDeadline (breachOn : Date) : Date := addOneMonth breachOn

/-- Source: Regulamento da CMVM 1/2020 [decreto] art. 4-A n.º 5 (vigor 1900-01-01). Plan content minimum: business model, projections for 3 years after the breach, scheduled measures. -/
def art4APlanComplete (businessModel scheduledMeasures : Bool) (projectionYears : Nat) : Bool :=
  businessModel && scheduledMeasures && decide (3 ≤ projectionYears)

inductive Frequency | annual | quarterly | monthly | perEURegulation
  deriving DecidableEq, Repr

/-- Items of art. 4-A whose periodicity art. 4-B fixes. -/
inductive Item4A | n1 | n2 | n3a | n3b | n3c | n3d | n3f
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 1/2020 [decreto] art. 4-B (vigor 1900-01-01). Periodicity: n.º 1, 2 and 3 a) per Implementing Regulation 2021/2284; 3 b)-d) annually by 30 June; 3 f) quarterly, monthly while in breach. (3 e) is event-driven, art. 4-A n.º 5.) -/
def frequency (i : Item4A) (inBreach : Bool) : Frequency :=
  match i with
  | .n1 | .n2 | .n3a => .perEURegulation
  | .n3b | .n3c | .n3d => .annual
  | .n3f => if inBreach then .monthly else .quarterly

/-- Source: Regulamento da CMVM 1/2020 [decreto] art. 4-B c) (vigor 1900-01-01). Annual items for year `y`: by 30 June of `y + 1`. -/
def art4BAnnualDeadline (y : Nat) : Date := ⟨y + 1, 6, 30⟩

theorem leap_month_plan : addOneMonth ⟨2024, 1, 31⟩ = ⟨2024, 2, 29⟩ := by decide

/-! ## DLR 33/2009/M -/

inductive AttendedSetting | school | specialEdPublic | specialEdPrivate | occupationalCentre | trainingCentre | none
  deriving DecidableEq, Repr

/-- Source: DLR 33/2009/M [corpo] art. 65 n.º 1 (vigor 1900-01-01). Homes (lares) take in children, young people and adults with disability attending school, special-education institutions, occupational-activity centres or vocational-training centres. -/
def larEligible (disability : Bool) (s : AttendedSetting) : Bool := disability && s != .none

inductive ResidenceActivity | occupationalCentre | selfEmployment | telework | protectedEmployment | other
  deriving DecidableEq, Repr

/-- Source: DLR 33/2009/M [corpo] art. 65 n.º 3 (vigor 1900-01-01). Residences take in persons with disability aged 18 or more attending an occupational centre, self-employed, teleworking or in protected employment. -/
def residenceEligible (disability : Bool) (age : Nat) (a : ResidenceActivity) : Bool :=
  disability && decide (18 ≤ age) && a != .other

/-- Source: DLR 33/2009/M [corpo] art. 65 n.º 2 (vigor 1900-01-01). Users' money (e.g. training grants), where family support is lacking: registered, and released only at the user's request for current personal expenses or leisure/cultural activities. -/
def userMoneyRelease (registered requestedByUser personalOrLeisure : Bool) : Bool :=
  registered && requestedByUser && personalOrLeisure

/-- Source: DLR 33/2009/M [corpo] art. 66 n.º 2 (vigor 1900-01-01). Sports field in purpose-built homes: at least 25 m long and 16 m wide. -/
def sportsFieldOk (lengthM widthM : Nat) : Bool := decide (25 ≤ lengthM) && decide (16 ≤ widthM)

/-- Source: DLR 33/2009/M [corpo] art. 66 n.º 2 (vigor 1900-01-01). Parking in purpose-built homes, one place per four users; reading rounded up. -/
def parkingCeil (users : Nat) : Nat := (users + 3) / 4
/-- Source: DLR 33/2009/M [corpo] art. 66 n.º 2 (vigor 1900-01-01). Same rule, reading rounded down. -/
def parkingFloor (users : Nat) : Nat := users / 4

/-- Source: DLR 33/2009/M [corpo] art. 66 n.º 3 (vigor 1900-01-01). Adapted buildings without parking: at least one reserved public-road space near an entrance (`none`: no requirement). -/
def reservedRoadSpaces (adapted hasParking : Bool) : Option Nat :=
  if adapted && !hasParking then some 1 else none

theorem parking_readings_differ : parkingCeil 5 = 2 ∧ parkingFloor 5 = 1 := by decide

/-- Source: DLR 33/2009/M [corpo] art. 67 n.º 2-3 (vigor 1900-01-01). Capacity of a residence: 5 users; matrimonial residences 2 users plus their descendants. -/
def residenceCapacity (matrimonial : Bool) (descendants : Nat) : Nat :=
  if matrimonial then 2 + descendants else 5

/-- Source: DLR 33/2009/M [corpo] art. 67 n.º 4 (vigor 1900-01-01). Support team: one psychologist and one occupational therapist part-time, three operational assistants with special-education training. -/
def teamOk (psychologists therapists trainedAssistants : Nat) : Bool :=
  decide (1 ≤ psychologists) && decide (1 ≤ therapists) && decide (3 ≤ trainedAssistants)

/-- Source: DLR 33/2009/M [corpo] art. 67 n.º 5 (vigor 1900-01-01). A team member must be present from 20:00 to 09:00 the next day, weekends included (hour 0-23). -/
def nightPresenceRequired (hour : Nat) : Bool := decide (20 ≤ hour) || decide (hour < 9)

/-- Source: DLR 33/2009/M [corpo] art. 67 n.º 6-7 (vigor 1900-01-01). Premises: a single room for the night staff, two bathrooms one fully accessible, and in a residential building not above the 1st floor. -/
def premisesOk (staffRoom bathrooms : Nat) (oneAccessible inResidentialBuilding : Bool) (floor : Nat) : Bool :=
  decide (1 ≤ staffRoom) && decide (2 ≤ bathrooms) && oneAccessible && (!inResidentialBuilding || decide (floor ≤ 1))

theorem night_presence_13_hours :
    ((List.range 24).filter (fun h => nightPresenceRequired h)).length = 13 := by decide

theorem matrimonial_can_exceed_general_cap : residenceCapacity true 4 > residenceCapacity false 0 := by decide

/-! ## DLR 11/2015/M art. 7 -/

inductive AgreementKind
  | investmentOrEventual   -- n.º 1: cooperation (investment / eventual support), management agreements, protocols
  | managementComodato     -- n.º 2: management agreement ceding the building in comodato
  | other                  -- n.º 3
  deriving DecidableEq, Repr

/-- Source: DLR 11/2015/M [corpo] art. 7 n.º 1-3 (vigor 2022-11-23). Lawful duration in years: n.º 1 as agreed; comodato management agreements at least 20 years; other agreements at most 5 years per period. -/
def durationLawful : AgreementKind → Nat → Bool
  | .investmentOrEventual, _ => true
  | .managementComodato, y => decide (20 ≤ y)
  | .other, y => decide (y ≤ 5)

/-- Source: DLR 11/2015/M [corpo] art. 7 n.º 3 (vigor 2022-11-23). A denunciation is timely iff made at least 180 days before the end of the period. -/
def denunciationTimely (denouncedOn term : Date) : Bool := decide (denouncedOn.addDays 180 ≤ term)

/-- Source: DLR 11/2015/M [corpo] art. 7 n.º 3-4 (vigor 2022-11-23). An n.º 3 agreement renews automatically for an equal period unless a party denounced it in time; renewal presupposes prior authorisation of the multi-year charges. -/
def renews (denunciation : Option Date) (term : Date) (chargesAuthorised : Bool) : Bool :=
  chargesAuthorised &&
    (match denunciation with
     | some d => !denunciationTimely d term
     | none => true)

theorem late_denunciation_does_not_stop_renewal :
    renews (some ⟨2025, 7, 5⟩) ⟨2025, 12, 31⟩ true = true ∧
    renews (some ⟨2025, 7, 4⟩) ⟨2025, 12, 31⟩ true = false := by decide

/-! ## DLR 23/2023/M -/

/-- Source: DLR 23/2023/M [corpo] art. 15 n.º 1 (vigor 1900-01-01). Entry into force: the day after publication (DR of 2023-06-28). -/
def entryIntoForce : Date := (⟨2023, 6, 28⟩ : Date).addDays 1

/-- Source: DLR 23/2023/M [corpo] art. 2 n.º 1-2 (vigor 2025-07-03). Points per biennium 2019-2020 / 2021-2022. -/
def pointsPerBiennium : Nat := 4

/-- Source: DLR 23/2023/M [corpo] art. 2 n.º 1-2 (vigor 2025-07-03). Minimum effective service for the 4 points: 6 months. -/
def minServiceMonths : Nat := 6

inductive Career | siadapRam | medical | nursing | pharmacy | informatics | healthSenior | otherCareer
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/M [corpo] art. 2 n.º 1-2 (vigor 2025-07-03). Careers covered: SIADAP-RAM with a biennial cycle (n.º 1); medical, nursing, pharmacy, informatics, senior health technicians (n.º 2). -/
def careerCovered (c : Career) (biennialCycle : Bool) : Bool :=
  match c with
  | .siadapRam => biennialCycle
  | .medical | .nursing | .pharmacy | .informatics | .healthSenior => true
  | .otherCareer => false

/-- Outcome of art. 2 for one biennium. -/
inductive BienniumOutcome | fourPoints | keepInadequate | keepLastEvaluation | curricularWeighting | notCovered
  deriving DecidableEq, Repr

/-- Worker's choice under art. 2 n.º 3. -/
inductive Art2Choice | accept | lastEvaluation | curricular
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/M [corpo] art. 2 n.º 4 (vigor 2025-07-03). "Desempenho inadequado": quantitative score 1 to 1,999 (thousandths: 1000..1999). -/
def inadequate (scoreMilli : Nat) : Bool := decide (1000 ≤ scoreMilli) && decide (scoreMilli ≤ 1999)

/-- Source: DLR 23/2023/M [corpo] art. 2 n.º 3 (vigor 2025-07-03). The choice to refuse the 4 points must be made within 15 working days after entry into force. -/
def optionDeadline (hol : Date → Bool) : Date := addWorkingDays hol entryIntoForce 15

/-- Source: DLR 23/2023/M [corpo] art. 2 n.º 1-4 (vigor 2025-07-03). Outcome per biennium: covered workers with ≥ 6 months' service get 4 points, unless the biennium was rated "Desempenho inadequado"; a timely choice under n.º 3 replaces the 4 points. -/
def bienniumOutcome (hol : Date → Bool) (c : Career) (biennialCycle : Bool) (serviceMonths : Nat)
    (score : Option Nat) (choice : Art2Choice) (choiceOn : Date) : BienniumOutcome :=
  if !(careerCovered c biennialCycle && decide (minServiceMonths ≤ serviceMonths)) then .notCovered
  else if (match score with | some s => inadequate s | none => false) then .keepInadequate
  else
    let timely := decide (choiceOn ≤ optionDeadline hol)
    match choice with
    | .accept => .fourPoints
    | .lastEvaluation => if timely then .keepLastEvaluation else .fourPoints
    | .curricular => if timely then .curricularWeighting else .fourPoints

/-- Source: DLR 23/2023/M [corpo] art. 2 n.º 5 (vigor 2025-07-03). Points above those required for a change of pay position carry over. -/
def carriedPoints (accumulated required : Nat) : Nat := accumulated - required

/-- In force date of the DLR 2/2025/M amendment adding the pharmacy careers to art. 2 n.º 2 (DB `vigor` of the amended text). -/
def pharmacyInclusionInForce : Date := ⟨2025, 7, 3⟩

theorem entry_into_force_date : entryIntoForce = ⟨2023, 6, 29⟩ := by decide

/-- Finding (depends on the reading): with the n.º 3 window counted from the entry into force of DLR
23/2023/M and no holidays, it closes on 2023-07-20, about two years before the pharmacy careers were
added (in force 2025-07-03): a pharmacist choosing on that date is held to the 4 points. -/
theorem pharmacy_option_window_closed_before_inclusion :
    optionDeadline noHolidays = ⟨2023, 7, 20⟩ ∧
    optionDeadline noHolidays < pharmacyInclusionInForce ∧
    bienniumOutcome noHolidays .pharmacy false 24 none .curricular pharmacyInclusionInForce = .fourPoints := by
  decide +kernel

/-- Source: DLR 23/2023/M [corpo] art. 3 n.º 1, 5, 7, 8 (vigor 1900-01-01). Points for year `y` (2004-2022) outside art. 4: needs ≥ 6 months' effective service (absences over 6 months for suspension do not count); negative evaluation −1; not evaluated +1 unless an exception applies (art. 18 Lei 114/2017, more than 1 point already recognised, or recognised curricular weighting); evaluated otherwise → `none` (the evaluation applies). -/
def art3Points (y : Nat) (effectiveMonths : Nat) (evaluated negative exceptionAppliesBD : Bool) : Option Int :=
  if !(decide (2004 ≤ y) && decide (y ≤ 2022)) || decide (effectiveMonths < 6) then none
  else if negative then some (-1)
  else if !evaluated && !exceptionAppliesBD then some 1
  else none

/-- Source: DLR 23/2023/M [corpo] art. 3 n.º 4, 9 (vigor 1900-01-01). Request to recognise the cession evaluation: 30 working days after publication; complaint against the points: 10 working days after notification. -/
def art3RecognitionDeadline (hol : Date → Bool) : Date := addWorkingDays hol ⟨2023, 6, 28⟩ 30

/-- Source: DLR 23/2023/M [corpo] art. 3 n.º 9 (vigor 1900-01-01). Complaint against the points notified on `n`: 10 working days. -/
def art3ComplaintDeadline (hol : Date → Bool) (n : Date) : Date := addWorkingDays hol n 10

/-- Source: DLR 23/2023/M [corpo] art. 4 n.º 1 (vigor 1900-01-01). Medical careers: 1 point per non-evaluated year 2012-2018. -/
def art4Points (y : Nat) (evaluated : Bool) : Option Int :=
  if decide (2012 ≤ y) && decide (y ≤ 2018) && !evaluated then some 1 else none

/-- Source: DLR 23/2023/M [corpo] art. 3 n.º 1, art. 4 n.º 1 (vigor 1900-01-01). Combined: art. 3 applies "com exceção do previsto no artigo seguinte", so medical careers in 2012-2018 are governed by art. 4 only. -/
def yearPoints (medical : Bool) (y effectiveMonths : Nat) (evaluated negative exc : Bool) : Option Int :=
  if medical && decide (2012 ≤ y) && decide (y ≤ 2018) then art4Points y evaluated
  else art3Points y effectiveMonths evaluated negative exc

def totalPoints (medical : Bool) (years : List Nat) : Int :=
  (years.map (fun y => (yearPoints medical y 12 false false false).getD 0)).foldl (· + ·) 0

theorem never_evaluated_2004_2022 : totalPoints false ((List.range 19).map (· + 2004)) = 19 := by decide

theorem medical_no_double_count : totalPoints true ((List.range 7).map (· + 2012)) = 7 := by decide

/-- Source: DLR 23/2023/M [corpo] art. 6 n.º 1-3 (vigor 1900-01-01). Managers not evaluated: the last SIADAP evaluation counts (no art. 71 differentiation); without one, 1 point per non-evaluated year; curricular weighting may be requested within 10 working days of notification. -/
def managerYear (lastEvaluation : Option Nat) : Sum Nat Nat :=
  match lastEvaluation with
  | some e => .inl e      -- evaluation score that counts
  | none => .inr 1        -- points

/-- Source: DLR 23/2023/M [corpo] art. 6 n.º 3 (vigor 1900-01-01). Deadline for requesting curricular weighting: 10 working days after notification. -/
def managerWeightingDeadline (hol : Date → Bool) (notified : Date) : Date := addWorkingDays hol notified 10

/-- Source: DLR 23/2023/M [corpo] art. 7 n.º 5-6 (vigor 1900-01-01). Informatics careers, years 2010-2018 without evaluation: the last evaluation counts; with no evaluation at all, 1 point per year (or "Adequado" for promotion). -/
def informaticsYear (y : Nat) (evaluatedThisYear : Bool) (lastEvaluation : Option Nat) : Option (Sum Nat Nat) :=
  if !(decide (2010 ≤ y) && decide (y ≤ 2018)) || evaluatedThisYear then none
  else match lastEvaluation with
    | some e => some (.inl e)
    | none => some (.inr 1)

/-- Source: DLR 23/2023/M [corpo] art. 7 n.º 1, 3 (vigor 1900-01-01). Recognition of evaluations given 2010-01-01..biennium 2019-2020 for promotion has effect from 2018-01-01; from biennium 2021-2022 the public-employment system applies. -/
def informaticsRecognitionEffect : Date := ⟨2018, 1, 1⟩

/-- Source: DLR 23/2023/M [corpo] art. 15 n.º 3-4, 7 (vigor 1900-01-01). Effects: art. 5 from 2018-01-01; art. 6 from the 2015-2016 cycle; pay increases from 1 January of the year the right is acquired. -/
def payEffectFrom (yearAcquired : Nat) : Date := ⟨yearAcquired, 1, 1⟩

/-- Source: DLR 23/2023/M [corpo] art. 15 n.º 3 (vigor 1900-01-01). Art. 5 effects start. -/
def art5EffectFrom : Date := ⟨2018, 1, 1⟩

/-- Source: DLR 23/2023/M [corpo] art. 15 n.º 4 (vigor 1900-01-01). Art. 6 applies from the 2015-2016 evaluation cycle (first year). -/
def art6FirstCycleYear : Nat := 2015

/-! ## DL 394-A/1984 art. 1 -/

inductive OldTax | onlyProfissional | onlyIndustrial | both
  deriving DecidableEq, Repr

/-- Source: DL 394-A/1984 [corpo] art. 1 n.º 3 a) (vigor 1900-01-01). Turnover ceiling for imposto profissional (and for its part when both taxes apply): 500 000$00. -/
def ceilingIP : Nat := 500000
/-- Source: DL 394-A/1984 [corpo] art. 1 n.º 3 a) (vigor 1900-01-01). Ceiling for contribuição industrial or both taxes: 800 000$00. -/
def ceilingCI : Nat := 800000

/-- Source: DL 394-A/1984 [corpo] art. 1 n.º 3 a), n.º 7 (vigor 1900-01-01). Turnover of one year (escudos) within the ceiling; `ipPart` is the imposto profissional part; exempt/non-taxable operations evidenced by the books may be excluded. -/
def withinCeiling (t : OldTax) (turnover ipPart excluded : Nat) : Bool :=
  let v := turnover - excluded
  match t with
  | .onlyProfissional => decide (v ≤ ceilingIP)
  | .onlyIndustrial => decide (v ≤ ceilingCI)
  | .both => decide (v ≤ ceilingCI) && decide (ipPart ≤ ceilingIP)

structure SmallTaxpayer where
  activeBy1984End : Bool
  tax : OldTax
  turnover1983 : Nat
  ip1983 : Nat
  excl1983 : Nat
  turnover1984 : Nat
  ip1984 : Nat
  excl1984 : Nat
  organisedAccounts : Bool
  importExport : Bool
  dgciSecureIndications : Bool
  deriving Repr

/-- Source: DL 394-A/1984 [corpo] art. 1 n.º 3-4 (vigor 1900-01-01). Small-taxpayer dispensa: active by 1984-12-31, within the ceilings in both 1983 and 1984, no organised accounts, no import/export; lost when DGCI has secure indications of excess. -/
def smallDispensa (s : SmallTaxpayer) : Bool :=
  s.activeBy1984End &&
  withinCeiling s.tax s.turnover1983 s.ip1983 s.excl1983 &&
  withinCeiling s.tax s.turnover1984 s.ip1984 s.excl1984 &&
  !s.organisedAccounts && !s.importExport && !s.dgciSecureIndications

/-- Source: DL 394-A/1984 [corpo] art. 1 n.º 1-3, 6 (vigor 1900-01-01). Obliged: art. 2 n.º 1 a) IVA Code persons, unless only exempt operations without deduction right, small-taxpayer dispensa, or art. 33 n.º 1 a)-b) conditions met by the art. 2 deadlines. -/
def obliged (ivaSubject exemptOnly art33 : Bool) (s : SmallTaxpayer) : Bool :=
  ivaSubject && !exemptOnly && !smallDispensa s && !art33

/-- State after a DGCI notice under n.º 4. -/
inductive NoticeState
  | noReclamation (notified : Date)
  | reclamationPending
  | reclamationRejected (knownOn : Date)
  deriving DecidableEq, Repr

/-- Source: DL 394-A/1984 [corpo] art. 1 n.º 4-5 (vigor 1900-01-01). Declaration deadline after a DGCI notice: 15 days from notice; a reclamation suspends it; if rejected, 8 days from knowledge of the decision. -/
def noticeDeadline : NoticeState → Option Date
  | .noReclamation n => some (n.addDays 15)
  | .reclamationPending => none
  | .reclamationRejected k => some (k.addDays 8)

theorem both_taxes_ip_cap_binds :
    withinCeiling .both 700000 600000 0 = false ∧ withinCeiling .onlyIndustrial 700000 600000 0 = true := by decide

theorem both_implies_industrial (v ip e : Nat) (h : withinCeiling .both v ip e = true) :
    withinCeiling .onlyIndustrial v ip e = true := by
  simp only [withinCeiling, Bool.and_eq_true] at h ⊢
  exact h.1

end Law.Acts.Varios.P1901
