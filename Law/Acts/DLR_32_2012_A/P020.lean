import Law.Common

/-!
# DLR 32/2012/A (Azores air quality), articles 20 to 82 (batch 020)

## Articles formalized
* 20: assessment bands for arsenic, cadmium, nickel and benzo(a)pyrene (above / between / below the assessment
  thresholds), the methods each band allows, and the five-year review of the classification.
* 27 n.º 2-3: minimum number of sampling points for critical levels, reducible by at most 50 %.
* 32: information of the public when the information or alert threshold is exceeded (within 12 hours).
* 34: air quality plans (trigger, one-year elaboration deadline, two-year Commission deadline).
* 45 n.º 3 and 5: malfunction of treatment equipment (24 h / 48 h notification, 170 h per civil year).
* 52 n.º 1 and 3: mandatory self-monitoring; the 50-100 MWth bracket.
* 53: periodic monitoring (twice a year, two months apart; seasonal once; reduced to once in three years;
  90-day decision on a rotating monitoring plan).
* 54: continuous monitoring (trigger, valid daily mean, 36 annulled days, 90-day decision).
* 55: dispensation (under 25 days or under 500 hours a year), effective only after communication.
* 57: communication of results (60 days; quarterly by day 30 of the following month, rolled to the next working
  day; accredited external laboratory at least every three years).
* 58: VLE compliance conditions (continuous: monthly / daily +30 % / hourly +100 % for new installations;
  periodic: every result; +50 % for the combustion installations of art. 55 n.º 1).
* 59: tolerances (16 consecutive hours, 170 hours a year per source, 48-hour communication).
* 60: non-compliance over 16 consecutive hours (48-hour communication), suspension and its public-interest exception.
* 63 n.º 3: minimum exit velocity (6 m/s above 5000 m3/h, else 4 m/s) and its exceptions.
* 64 and 65: chimney height (annex height, 10 m floor, special cases of art. 65 n.º 2-5, 90-day opinion).
* 68 n.º 2, 3 and 5: petrol losses target (0,005 m/m %), bottom-loading gantry, exemption under 10 000 t/year.
* 71: stage II vapour recovery (500 m3, or 100 m3 in buildings used as dwellings or workplaces).
* 72: capture efficiency at least 85 %, vapour/petrol ratio 0,95 to 1,05.
* 73 n.º 1-2: annual verification, triennial with automatic monitoring, automatic cut-off after seven days.
* 74: scope of the large combustion plant chapter (50 MWth, energy production, exclusions).
* 78: emission limit values for multi-fuel firing (weighted average; refinery residues with the 50 % rule and the
  modified limit `2 x ELV_det - ELV_min`; the 600 mg/Nm3 SO2 bubble; alternate firing).
* 81 n.º 2-3: annual information by 31 March of the following year.
* 82: ELV compliance conditions of large combustion plants (97 % / 95 % of 48-hour means at 110 %; new plants:
  daily means and 95 % of hourly means at 200 %).

## Modelling choices and readings
* Concentrations, ELVs and powers are natural numbers in a unit the caller picks (mg/Nm3, kWth). Percentages are
  turned into integer cross-multiplications, so no rounding is introduced. Heights are in centimetres, velocities in
  cm/s, times in hours or in `Date`s.
* Judgment facts ("alteração significativa", "tecnicamente viável", "situações devidamente justificadas", authority
  authorisations, the public-interest despacho) are `Bool` inputs.
* 20: "entre os limiares superior e inferior" is read inclusive or exclusive (`inclusive` flag). Under the exclusive
  reading a level exactly at a threshold falls in no band of n.º 1, 3 or 4 (`exclusive_reading_gap_at_lower`); under
  the inclusive one every level is classified (`inclusive_reading_total`). Drafting point only, not a finding.
  "apenas são utilizáveis técnicas de modelação" (n.º 4) is read literally: no measurement in the lowest band.
* 27 n.º 3: "reduzido de 50 %, no máximo": the reduced number `r` must satisfy `2r ≥ minimum` (so an odd minimum
  rounds up: `reduced_minimum_is_half_rounded_up`). The annex VI minimum is a parameter.
* 34 n.º 1: a plan is due when the level exceeds the limit or target value plus its margin of tolerance. The one-year
  deadline is for elaboration; approval by decreto regulamentar regional has no deadline in the article.
* 53 n.º 1: "intervalo mínimo de dois meses" is measured calendar month to calendar month (`addMonths`), so the first
  of the two yearly measurements must be taken by 31 October (`first_measurement_after_october_too_late`).
* 57 n.º 3: "ou no dia útil imediatamente posterior" is read as: when day 30 is not a working day. Working days are a
  parameter (regional holidays are outside this act).
* 59 n.º 2 cites "portarias referidas no n.º 1 do artigo 53.º"; art. 53 n.º 1 itself points to the portarias of
  art. 51. The chain is indirect but leads to the same portarias; noted, not a finding. Their specific conditions are
  a `Bool` override.
* 63 n.º 3 exempts the cases of art. 65 n.º 2, 4 and 5 but not n.º 3 (mobile bitumen plants), while art. 64 n.º 3
  covers "n.os 2 a 5". Velocity and height are separate requirements, so this changes nothing; noted.
* 64-65: the general rule is height ≥ max(annex XXV height, 10 m). The special cases of art. 65 n.º 2-5 and the
  approval / exemption of art. 64 n.º 4-5 are alternatives (art. 64 n.º 4 lists "n.º 1 e ... n.os 2 a 5 do artigo
  seguinte" side by side). "superior, em 3 m" (65 n.º 2) is read as at least 3 m; "8 m" (65 n.º 3) as a minimum.
* 73 n.º 2: the pump is cut off once more than seven days have passed since the failure without repair.
* 78 n.º 3 b): "o combustível com o valor limite de emissão menos elevado" is taken over all fuels, the determining
  fuel included; when the determining fuel has the lowest limit the modified limit equals its own limit. With two
  fuels, the n.º 3 formula meets the n.º 2 limit exactly at the 50 % share (`refinery_continuous_at_half`) when the
  other fuel has the lower limit; when the determining fuel has the lower limit there is a jump at 50 %
  (`refinery_jump_when_det_lowest`). This follows the text and is noted, not a finding.
* 82 n.º 1 c): "No caso do azoto" is read as nitrogen oxides. The inputs are the validated values after removing the
  periods of n.º 6 (start-up, shut-down and the periods of the following articles), which the caller does.
* 52 n.º 3 covers only 50 < P < 100 MWth; a plant of exactly 50 MWth is inside the chapter VI scope of art. 74 but
  outside the bracket (`fifty_mw_lcp_outside_52_bracket`). Art. 52 n.º 1 already obliges self-monitoring of every
  emission subject to a VLE, so nothing is lost; noted.

## Findings
None.

## Left out
Annex contents (thresholds of annex XIII, critical levels of annex XIX, annex VI minima, annex XXV height method,
annex XXIX limits, annex XXVII-XXVIII technical specifications), the content of the public information (art. 32
n.º 2 annex XX), the communications to national entities and the Commission (art. 32 n.º 3), purely descriptive or
organisational paragraphs (20 n.º 2 and 5, 45 n.º 1-2 and 4, 52 n.º 2 and 4, 54 n.º 6, 55 n.º 4, 58 n.º 4-6,
60 n.º 5, 63 n.º 1, 64 n.º 2 and 7, 65 n.º 1, 68 n.º 1 and 4, 73 n.º 3-5, 81 n.º 1).
-/

namespace Law.Acts.DLR_32_2012_A.P020

open Law

/-! ## Article 20 -/

/-- Assessment band of an agglomeration relative to the upper and lower assessment thresholds. -/
inductive Band where
  | above
  | between
  | below
  deriving DecidableEq, Repr

/-- Source: DLR 32/2012/A [decreto] art. 20 n.º 1, 3 e 4 (vigor 1900-01-01). Band of a level; `inclusive` chooses
whether "entre os limiares" includes the thresholds; `none` when a level falls in no band. -/
def band (inclusive : Bool) (lower upper level : Nat) : Option Band :=
  if level > upper then some .above
  else if (if inclusive then decide (lower ≤ level ∧ level ≤ upper) else decide (lower < level ∧ level < upper))
    then some .between
  else if level < lower then some .below
  else none

/-- Assessment methods used for an agglomeration. -/
structure Methods where
  fixedMeasurement : Bool
  indicativeMeasurement : Bool
  modelling : Bool

/-- Source: DLR 32/2012/A [decreto] art. 20 n.º 1, 2, 3, 4 e 5 (vigor 1900-01-01). Methods admissible per band:
above, fixed measurements are obligatory (modelling may complete them); between, a combination of measurements,
indicative ones included, and modelling; below, only modelling or objective estimation. -/
def methodsAllowed : Band → Methods → Bool
  | .above, m => m.fixedMeasurement
  | .between, m => m.fixedMeasurement || m.indicativeMeasurement
  | .below, m => !m.fixedMeasurement && !m.indicativeMeasurement && m.modelling

/-- Source: DLR 32/2012/A [decreto] art. 20 n.º 1 (vigor 1900-01-01). Assessment is obligatory in the above and
between bands. -/
def assessmentObligatory : Band → Bool
  | .above | .between => true
  | .below => false

/-- Source: DLR 32/2012/A [decreto] art. 20 n.º 7 (vigor 1900-01-01). The classification must be reviewed at least
every five years, earlier on a significant change in relevant activities. -/
def reviewDue (lastReviewYear year : Nat) (significantChange : Bool) : Bool :=
  decide (year ≥ lastReviewYear + 5) || significantChange

theorem inclusive_reading_total (lower upper level : Nat) :
    (band true lower upper level).isSome := by
  unfold band
  by_cases h1 : level > upper
  · simp [h1]
  · by_cases h2 : lower ≤ level
    · have h3 : level ≤ upper := by omega
      simp [h1, h2, h3]
    · have h3 : level < lower := by omega
      simp [h1, h2, h3]

theorem exclusive_reading_gap_at_lower (lower upper : Nat) (h : lower ≤ upper) :
    band false lower upper lower = none := by
  unfold band
  simp
  omega

theorem review_at_most_five_years (last year : Nat) (h : year ≥ last + 5) :
    reviewDue last year false = true := by
  simp [reviewDue, h]

/-! ## Article 27 -/

/-- Source: DLR 32/2012/A [decreto] art. 27 n.º 2 e 3 (vigor 1900-01-01). Sampling points for critical levels: at
least the annex VI part C minimum with fixed measurements only; with modelling or indicative measurements meeting the
data quality objectives, the minimum may be cut by at most 50 %. -/
def samplingPointsOk (annexMin points : Nat) (supplemented qualityObjectivesMet : Bool) : Bool :=
  if supplemented && qualityObjectivesMet then decide (2 * points ≥ annexMin) else decide (points ≥ annexMin)

theorem reduced_minimum_is_half_rounded_up (annexMin points : Nat) :
    samplingPointsOk annexMin points true true = decide (points ≥ (annexMin + 1) / 2) := by
  simp only [samplingPointsOk, Bool.and_self, ite_true]
  apply decide_eq_decide.mpr
  omega

/-! ## Article 32 -/

/-- Source: DLR 32/2012/A [decreto] art. 32 n.º 1 e 2 (vigor 1900-01-01). Exceeding the information threshold or an
alert threshold obliges immediate information of the regional health authority and the public, in all cases within
12 hours of detection (times in hours). -/
def publicInformationOk (infoExceeded alertExceeded : Bool) (detectedAt informedAt : Option Nat) : Bool :=
  if infoExceeded || alertExceeded then
    match detectedAt, informedAt with
    | some d, some i => decide (d ≤ i ∧ i ≤ d + 12)
    | _, _ => false
  else true

/-! ## Article 34 -/

/-- Source: DLR 32/2012/A [decreto] art. 34 n.º 1 (vigor 1900-01-01). A plan is due when the level exceeds a limit
or target value plus its margin of tolerance. -/
def airQualityPlanRequired (level limitOrTarget margin : Nat) : Bool :=
  decide (level > limitOrTarget + margin)

/-- Source: DLR 32/2012/A [decreto] art. 34 n.º 2 (vigor 1900-01-01). Elaboration within one year from the end of
the year of the first exceedance. -/
def planDeadline (firstExceedanceYear : Nat) : Date := ⟨firstExceedanceYear + 1, 12, 31⟩

/-- Source: DLR 32/2012/A [decreto] art. 34 n.º 3 (vigor 1900-01-01). Communication to the European Commission within
two years from the end of the year of the first exceedance. -/
def commissionDeadline (firstExceedanceYear : Nat) : Date := ⟨firstExceedanceYear + 2, 12, 31⟩

theorem plan_before_commission (y : Nat) : planDeadline y < commissionDeadline y := by
  show Date.key _ < Date.key _
  simp [Date.key, planDeadline, commissionDeadline]

/-! ## Article 45 -/

/-- Source: DLR 32/2012/A [decreto] art. 45 n.º 3 (vigor 1900-01-01). When normal operation cannot be restored within
24 hours, the operator notifies the authority within 48 hours of the verification (times in hours). -/
def malfunctionNotificationOk (verifiedAt restoredAt : Nat) (notifiedAt : Option Nat) : Bool :=
  if restoredAt ≤ verifiedAt + 24 then true
  else match notifiedAt with
    | some n => decide (n ≤ verifiedAt + 48)
    | none => false

/-- Source: DLR 32/2012/A [decreto] art. 45 n.º 5 (vigor 1900-01-01). Malfunction situations may not exceed 170 hours
in total per civil year. -/
def malfunctionHoursOk (episodeHours : List Nat) : Bool := decide (episodeHours.sum ≤ 170)

/-! ## Article 52 -/

/-- Source: DLR 32/2012/A [decreto] art. 52 n.º 3 (vigor 1900-01-01). Combustion plants above 50 and below 100 MWth
(power in kWth) must self-monitor, even if covered by the large combustion plant regime. -/
def bracket52 (thermalKW : Nat) : Bool := decide (50000 < thermalKW ∧ thermalKW < 100000)

/-- Source: DLR 32/2012/A [decreto] art. 52 n.º 1 e 3 (vigor 1900-01-01). Self-monitoring is obligatory for every
emission subject to a VLE, and for the combustion plants of n.º 3. -/
def selfMonitoringRequired (subjectToVLE : Bool) (combustionKW : Option Nat) : Bool :=
  subjectToVLE || match combustionKW with
    | some p => bracket52 p
    | none => false

/-! ## Articles 53 to 57 -/

/-- Monitoring regime given the mass flow of a pollutant and the portaria thresholds. -/
inductive Regime where
  | continuous
  | periodic
  | belowMinimum
  deriving DecidableEq, Repr

/-- Source: DLR 32/2012/A [decreto] art. 53 n.º 1 e art. 54 n.º 1 (vigor 1900-01-01). Continuous monitoring above the
maximum mass threshold; periodic monitoring between the minimum and the maximum. -/
def regime (minT maxT flow : Nat) : Regime :=
  if flow > maxT then .continuous else if flow ≥ minT then .periodic else .belowMinimum

/-- Calendar months after a date (the day is kept; used only for comparisons). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Source: DLR 32/2012/A [decreto] art. 53 n.º 1 (vigor 1900-01-01). Two measurements at least two months apart. -/
def twoMonthsApart (a b : Date) : Bool := decide (addMonths a 2 ≤ b)

/-- Source: DLR 32/2012/A [decreto] art. 53 n.º 1 e 3 (vigor 1900-01-01). Periodic monitoring in a civil year: twice,
at least two months apart; once for seasonal activities, during the working period. -/
def periodicYearOk (seasonal : Bool) (year : Nat) (dates : List Date) : Bool :=
  let ds := dates.filter (fun d => d.y == year)
  if seasonal then decide (ds.length ≥ 1)
  else ds.any fun a => ds.any fun b => twoMonthsApart a b

/-- Source: DLR 32/2012/A [decreto] art. 53 n.º 4 e 5 (vigor 1900-01-01). Reduction to one measurement every three
years: not a multiple-source case of n.º 6, at least 12 months of monitoring showing the flow consistently below the
minimum threshold, authorisation, unchanged operating conditions, and not inhibited by the authority. -/
def reducedRegimeAllowed (multipleSourceCase : Bool) (monitoredMonths : Nat)
    (consistentlyBelowMin authorised unchangedConditions inhibited : Bool) : Bool :=
  !multipleSourceCase && decide (monitoredMonths ≥ 12) && consistentlyBelowMin && authorised
    && unchangedConditions && !inhibited

/-- Source: DLR 32/2012/A [decreto] art. 53 n.º 8 (vigor 1900-01-01). Decision on the rotating monitoring plan within
90 consecutive days of receipt. -/
def monitoringPlanDecisionDeadline (receipt : Date) : Date := receipt.addDays 90

/-- Source: DLR 32/2012/A [decreto] art. 54 n.º 2 (vigor 1900-01-01). A daily mean is valid if no more than six hourly
means were excluded for malfunction, repair or maintenance. -/
def dailyMeanValid (excludedHourly : Nat) : Bool := decide (excludedHourly ≤ 6)

/-- Source: DLR 32/2012/A [decreto] art. 54 n.º 3 (vigor 1900-01-01). With more than 36 annulled daily means in a
year, the authority may require reliability measures. -/
def reliabilityMeasuresMayBeRequired (annulledDaily : Nat) : Bool := decide (annulledDaily > 36)

/-- Source: DLR 32/2012/A [decreto] art. 54 n.º 4 e 5 (vigor 1900-01-01). Where continuous monitoring is proven
technically impossible, an alternative plan is decided within 90 consecutive days of receipt. -/
def alternativePlanDecisionDeadline (receipt : Date) : Date := receipt.addDays 90

/-- Source: DLR 32/2012/A [decreto] art. 55 n.º 1 e 2 (vigor 1900-01-01). Monitoring is dispensed for sources of
installations working under 25 days or under 500 hours per civil year, once the operator has communicated it. -/
def monitoringDispensed (daysWorked hoursWorked : Nat) (communicated : Bool) : Bool :=
  (decide (daysWorked < 25) || decide (hoursWorked < 500)) && communicated

/-- Source: DLR 32/2012/A [decreto] art. 55 n.º 3 (vigor 1900-01-01). A dispensed source still needs at least one
periodic measurement showing compliance. -/
def dispensedSourceOk (measurements : Nat) (compliant : Bool) : Bool :=
  decide (measurements ≥ 1) && compliant

theorem dispensation_by_days_alone : monitoringDispensed 24 576 true = true := by decide

theorem dispensation_by_hours_alone : monitoringDispensed 365 499 true = true := by decide

/-- Source: DLR 32/2012/A [decreto] art. 57 n.º 2 (vigor 1900-01-01). Periodic monitoring results within 60
consecutive days of the monitoring. -/
def periodicResultsDeadline (monitoring : Date) : Date := monitoring.addDays 60

/-- First date from `d` that is a working day (searches up to `fuel` days). -/
def rollToWorking (working : Date → Bool) : Nat → Date → Date
  | 0, d => d
  | n + 1, d => if working d then d else rollToWorking working n (d.addDays 1)

/-- Source: DLR 32/2012/A [decreto] art. 57 n.º 3 (vigor 1900-01-01). Nominal due date of quarter `q` (0-3) of `year`:
day 30 of the month after the end of the quarter. -/
def quarterNominalDue (year q : Nat) : Date :=
  if q < 3 then ⟨year, 3 * q + 4, 30⟩ else ⟨year + 1, 1, 30⟩

/-- Source: DLR 32/2012/A [decreto] art. 57 n.º 3 (vigor 1900-01-01). Due date of quarterly continuous results, moved
to the next working day when day 30 is not one. -/
def quarterDue (working : Date → Bool) (year q : Nat) : Date :=
  rollToWorking working 10 (quarterNominalDue year q)

theorem quarter_nominal_due_valid (year q : Nat) (h : q < 4) : (quarterNominalDue year q).valid = true := by
  have : q = 0 ∨ q = 1 ∨ q = 2 ∨ q = 3 := by omega
  rcases this with rfl | rfl | rfl | rfl <;> simp [quarterNominalDue, Date.valid, Date.daysInMonth]

/-- Source: DLR 32/2012/A [decreto] art. 57 n.º 4 (vigor 1900-01-01). An accredited external laboratory measurement
at least once every three years (years of the successive external measurements). -/
def externalLabOk (years : List Nat) : Bool :=
  match years with
  | [] => true
  | y :: ys => (ys.foldl (fun (acc : Bool × Nat) z => (acc.1 && decide (z ≤ acc.2 + 3), z)) (true, y)).1

theorem first_measurement_after_october_too_late (a b : Date) (ha : a.m ≥ 11) (ha' : a.m ≤ 12)
    (hb : b.y = a.y) (hbm : b.m ≤ 12) (hbd : b.d ≤ 31) : twoMonthsApart a b = false := by
  simp only [twoMonthsApart, decide_eq_false_iff_not]
  show ¬ (Date.key _ ≤ Date.key _)
  simp only [Date.key, addMonths]
  omega

/-! ## Article 58 -/

/-- One civil year of continuous monitoring (operating hours only). -/
structure ContinuousYear where
  monthly : List Nat
  daily : List Nat
  hourly : List Nat

/-- Source: DLR 32/2012/A [decreto] art. 58 n.º 1 (vigor 1900-01-01). Continuous monitoring: no monthly mean above the
VLE, no daily mean above it by more than 30 %, and for new installations no hourly mean above it by more than 100 %. -/
def continuousCompliant (vle : Nat) (newInstallation : Bool) (y : ContinuousYear) : Bool :=
  y.monthly.all (fun v => decide (v ≤ vle)) && y.daily.all (fun v => decide (10 * v ≤ 13 * vle))
    && (!newInstallation || y.hourly.all (fun v => decide (v ≤ 2 * vle)))

/-- Source: DLR 32/2012/A [decreto] art. 58 n.º 2 e 3 (vigor 1900-01-01). Periodic monitoring: no result above the
VLE; for combustion installations of art. 55 n.º 1, no result above it by more than 50 %. -/
def periodicCompliant (vle : Nat) (lowUseCombustion : Bool) (results : List Nat) : Bool :=
  if lowUseCombustion then results.all (fun v => decide (2 * v ≤ 3 * vle))
  else results.all (fun v => decide (v ≤ vle))

theorem low_use_tolerance_strictly_laxer (vle r : Nat) (h1 : vle < r) (h2 : 2 * r ≤ 3 * vle) :
    periodicCompliant vle true [r] = true ∧ periodicCompliant vle false [r] = false := by
  simp [periodicCompliant]
  omega

/-! ## Articles 59 and 60 -/

/-- Source: DLR 32/2012/A [decreto] art. 59 n.º 1, 2 e 3 (vigor 1900-01-01). Exceedance episodes during breakdown or
malfunction (start-up and shut-down excluded): each at most 16 consecutive hours, at most 170 hours per civil year per
source, unless the portarias set specific conditions; and hourly means never above twice the VLE. -/
def toleranceOk (portariaConditions : Bool) (episodeHours : List Nat) (vle : Nat) (hourlyMeans : List Nat) : Bool :=
  (portariaConditions || (episodeHours.all (fun h => decide (h ≤ 16)) && decide (episodeHours.sum ≤ 170)))
    && hourlyMeans.all (fun v => decide (v ≤ 2 * vle))

/-- Source: DLR 32/2012/A [decreto] art. 59 n.º 4 (vigor 1900-01-01). Tolerated situations are communicated within 48
hours, except programmed start-up and shut-down. -/
def toleranceCommunicationOk (programmedStartStop : Bool) (startedAt : Nat) (communicatedAt : Option Nat) : Bool :=
  programmedStartStop || match communicatedAt with
    | some c => decide (c ≤ startedAt + 48)
    | none => false

/-- Source: DLR 32/2012/A [decreto] art. 60 n.º 1 (vigor 1900-01-01). Non-compliance lasting more than 16 consecutive
hours obliges communication within 48 hours and immediate corrective measures. -/
def nonComplianceDutyArises (consecutiveHours : Nat) : Bool := decide (consecutiveHours > 16)

/-- Source: DLR 32/2012/A [decreto] art. 60 n.º 1 (vigor 1900-01-01). Communication within 48 hours of verification. -/
def nonComplianceCommunicationOk (verifiedAt : Nat) (communicatedAt : Option Nat) : Bool :=
  match communicatedAt with
  | some c => decide (c ≤ verifiedAt + 48)
  | none => false

/-- Source: DLR 32/2012/A [decreto] art. 60 n.º 2, 3 e 4 (vigor 1900-01-01). Authority response: measures (reduced
capacity, cleaner fuel, other) when air quality limits or alert thresholds are at risk; suspension when danger to
public health or the atmosphere is proven, unless the installation is declared indispensable to the public interest. -/
inductive Response where
  | none
  | measures
  | suspension
  deriving DecidableEq, Repr

/-- Source: DLR 32/2012/A [decreto] art. 60 n.º 2, 3 e 4 (vigor 1900-01-01). Strongest response available. -/
def response (riskToAirQuality provenDanger publicInterestDespacho : Bool) : Response :=
  if provenDanger && !publicInterestDespacho then .suspension
  else if riskToAirQuality then .measures
  else .none

theorem art60_episode_outside_art59 (h : Nat) (hd : nonComplianceDutyArises h = true) :
    toleranceOk false [h] 0 [] = false := by
  simp [nonComplianceDutyArises] at hd
  simp [toleranceOk]
  omega

theorem sum_le_16_mul_length (l : List Nat) (h : l.all (fun x => decide (x ≤ 16)) = true) :
    l.sum ≤ 16 * l.length := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [List.sum_cons, List.length_cons]
    have := ih h.2
    omega

theorem cap_needs_eleven_episodes (l : List Nat) (h : toleranceOk false l 0 [] = true)
    (hsum : l.sum = 170) : l.length ≥ 11 := by
  simp only [toleranceOk, Bool.false_or, List.all_nil, Bool.and_true, Bool.and_eq_true] at h
  have := sum_le_16_mul_length l h.1
  omega

/-! ## Article 63 -/

/-- Source: DLR 32/2012/A [decreto] art. 63 n.º 3 (vigor 1900-01-01). Minimum exit velocity in cm/s: 6 m/s if the flow
exceeds 5000 m3/h, else 4 m/s. -/
def minExitVelocity (flowM3h : Nat) : Nat := if flowM3h > 5000 then 600 else 400

/-- Source: DLR 32/2012/A [decreto] art. 63 n.º 3 (vigor 1900-01-01). Velocity requirement in normal operation, except
the cases of art. 65 n.º 2, 4 and 5 and where not technically viable. -/
def exitVelocityOk (exceptedCase technicallyViable : Bool) (flowM3h velocityCms : Nat) : Bool :=
  exceptedCase || !technicallyViable || decide (velocityCms ≥ minExitVelocity flowM3h)

theorem velocity_cliff_at_5000 : minExitVelocity 5000 = 400 ∧ minExitVelocity 5001 = 600 := by decide

/-! ## Articles 64 and 65 -/

/-- Kind of source for the chimney height rules of art. 65. -/
inductive StackKind where
  | ordinary
  | mobileBitumen (distanceToHousingM : Nat) (sectoralPMOk : Bool)
  | labHood
  | woodDryer
  deriving Repr

/-- Chimney data: heights and elevations (cotas) in centimetres. -/
structure Stack where
  kind : StackKind
  heightCm : Nat
  annexHeightCm : Nat
  topCota : Nat
  obstacleTopCota : Nat
  buildingTopCota : Nat
  allFlowsBelowMinThreshold : Bool

/-- Source: DLR 32/2012/A [decreto] art. 64 n.º 1 e 3 (vigor 1900-01-01). General rule: the annex XXV height and never
below 10 m. -/
def generalHeightOk (s : Stack) : Bool := decide (s.heightCm ≥ s.annexHeightCm ∧ s.heightCm ≥ 1000)

/-- Source: DLR 32/2012/A [decreto] art. 65 n.º 2, 3, 4 e 5 (vigor 1900-01-01). Special cases: all mass flows below
the minimum thresholds and top at least 3 m above the most unfavourable obstacle; mobile bitumen plants more than
500 m from dwellings, respecting the sectoral particulate VLE, 8 m; laboratory hoods 1 m above their own building;
wood drying kilns 1 m above the most unfavourable obstacle. -/
def specialHeightOk (s : Stack) : Bool :=
  (s.allFlowsBelowMinThreshold && decide (s.topCota ≥ s.obstacleTopCota + 300)) ||
  match s.kind with
  | .ordinary => false
  | .mobileBitumen dist pm => decide (dist > 500) && pm && decide (s.heightCm ≥ 800)
  | .labHood => decide (s.topCota ≥ s.buildingTopCota + 100)
  | .woodDryer => decide (s.topCota ≥ s.obstacleTopCota + 100)

/-- Source: DLR 32/2012/A [decreto] art. 64 n.º 1, 3, 4 e 5 (vigor 1900-01-01). Height admissible: general rule, a
special case of art. 65, a different height approved under n.º 4, or exemption from a chimney under n.º 5. -/
def heightOk (s : Stack) (approvedDifferentHeight exemptFromChimney : Bool) : Bool :=
  generalHeightOk s || specialHeightOk s || approvedDifferentHeight || exemptFromChimney

/-- Source: DLR 32/2012/A [decreto] art. 64 n.º 6 (vigor 1900-01-01). Opinion on the exemption within 90 consecutive
days of receipt. -/
def exemptionOpinionDeadline (receipt : Date) : Date := receipt.addDays 90

/-- A mobile bitumen plant of 8 m. -/
def bitumenStack (dist : Nat) : Stack :=
  ⟨.mobileBitumen dist true, 800, 1200, 0, 0, 0, false⟩

theorem bitumen_needs_more_than_500m :
    heightOk (bitumenStack 501) false false = true ∧ heightOk (bitumenStack 500) false false = false := by
  decide

/-! ## Article 68 -/

/-- Source: DLR 32/2012/A [decreto] art. 68 n.º 2 (vigor 1900-01-01). Reference objective: annual petrol losses at
most 0,005 m/m % of throughput (same mass unit). -/
def lossTargetMet (lossMass throughputMass : Nat) : Bool := decide (20000 * lossMass ≤ throughputMass)

/-- Source: DLR 32/2012/A [decreto] art. 68 n.º 5 (vigor 1900-01-01). The loading requirements apply to every truck
loading installation except existing terminals with throughput below 10 000 t/year. -/
def loadingRulesApply (existingTerminal : Bool) (throughputTonnes : Nat) : Bool :=
  !(existingTerminal && decide (throughputTonnes < 10000))

/-- Source: DLR 32/2012/A [decreto] art. 68 n.º 3 (vigor 1900-01-01). Terminals with truck loading need at least one
bottom-loading gantry. -/
def gantryOk (hasTruckLoading : Bool) (bottomLoadingGantries : Nat) : Bool :=
  !hasTruckLoading || decide (bottomLoadingGantries ≥ 1)

/-! ## Articles 71 to 73 -/

/-- Source: DLR 32/2012/A [decreto] art. 71 (vigor 1900-01-01). A stage II system is required for new or
substantially renovated service stations (except those used only for manufacturing and supplying new vehicles) whose
annual petrol throughput exceeds 500 m3, or 100 m3 when integrated in buildings used as dwellings or workplaces. -/
def stageIIRequired (newOrRenovated newVehiclesOnly inBuilding : Bool) (annualM3 : Nat) : Bool :=
  newOrRenovated && !newVehiclesOnly && (decide (annualM3 > 500) || (decide (annualM3 > 100) && inBuilding))

/-- Source: DLR 32/2012/A [decreto] art. 72 n.º 1 e 2 (vigor 1900-01-01). Capture efficiency at least 85 % (Rate,
milli-percent) and vapour/petrol ratio between 0,95 and 1,05 (in thousandths). -/
def stageIIPerformanceOk (efficiency : Nat) (ratioMilli : Nat) : Bool :=
  decide (efficiency ≥ 85000) && decide (950 ≤ ratioMilli ∧ ratioMilli ≤ 1050)

/-- Source: DLR 32/2012/A [decreto] art. 73 n.º 1 e 2 (vigor 1900-01-01). Maximum interval between efficiency checks in
years: one, or three with an automatic monitoring system. -/
def maxCheckIntervalYears (automaticMonitoring : Bool) : Nat := if automaticMonitoring then 3 else 1

/-- Source: DLR 32/2012/A [decreto] art. 73 n.º 2 (vigor 1900-01-01). The automatic system interrupts the faulty pump
once a failure has gone unrepaired for more than seven days (days counted as integers). -/
def pumpInterrupted (failureDay today : Nat) (repaired : Bool) : Bool :=
  !repaired && decide (today > failureDay + 7)

theorem stageII_band_only_in_buildings :
    stageIIRequired true false false 400 = false ∧ stageIIRequired true false true 400 = true := by decide

/-! ## Article 74 -/

/-- A combustion plant for the purpose of chapter VI. -/
structure CombustionPlant where
  thermalKW : Nat
  energyProduction : Bool
  usesCombustionProductsDirectly : Bool
  propulsion : Bool
  offshoreGasTurbine : Bool
  engineDriven : Bool

/-- Source: DLR 32/2012/A [decreto] art. 74 n.º 1, 2 e 3 (vigor 1900-01-01). Chapter VI applies to plants of at least
50 MWth for energy production, except those using combustion products directly in manufacturing, propulsion
equipment, offshore gas turbines and diesel, petrol or gas engine plants. -/
def lcpInScope (p : CombustionPlant) : Bool :=
  decide (p.thermalKW ≥ 50000) && p.energyProduction && !p.usesCombustionProductsDirectly && !p.propulsion
    && !p.offshoreGasTurbine && !p.engineDriven

theorem fifty_mw_lcp_outside_52_bracket :
    lcpInScope ⟨50000, true, false, false, false, false⟩ = true ∧ bracket52 50000 = false := by decide

/-! ## Article 78 -/

/-- A fuel with its annex XXIX ELV and the thermal power it supplies. -/
structure Fuel where
  elv : Nat
  power : Nat

/-- Total thermal power supplied. -/
def totalPower (fs : List Fuel) : Nat := (fs.map (·.power)).sum

/-- Source: DLR 32/2012/A [decreto] art. 78 n.º 1 (vigor 1900-01-01). Simultaneous firing: numerator of the weighted
ELV `Σ ELV_i × P_i`; the ELV is this divided by `Σ P_i`. -/
def weightedNumerator (fs : List Fuel) : Nat := (fs.map fun f => f.elv * f.power).sum

/-- Lowest ELV among the fuels (the determining fuel's limit as start value). -/
def minElv (det : Fuel) (others : List Fuel) : Nat := others.foldl (fun a f => min a f.elv) det.elv

/-- Source: DLR 32/2012/A [decreto] art. 78 n.º 2 e 3 (vigor 1900-01-01). Refinery residues: if the determining fuel
gives at least 50 % of the heat, its ELV applies; otherwise its modified ELV `2 × ELV_det − ELV_min` is weighted with
the others. Returns the numerator over `totalPower (det :: others)`. -/
def refineryNumerator (det : Fuel) (others : List Fuel) : Nat :=
  if 2 * det.power ≥ totalPower (det :: others) then det.elv * totalPower (det :: others)
  else (2 * det.elv - minElv det others) * det.power + weightedNumerator others

/-- Source: DLR 32/2012/A [decreto] art. 78 n.º 1, 2 e 3 (vigor 1900-01-01). A measured concentration complies with a
weighted ELV given as numerator over total power. -/
def compliesWeighted (concentration num den : Nat) : Bool := decide (concentration * den ≤ num)

/-- Source: DLR 32/2012/A [decreto] art. 78 n.º 4 (vigor 1900-01-01). Alternative SO2 bubble: average 600 mg/Nm3 over
the refinery's installations, gas turbines excluded. -/
def refineryBubbleOk (averageSO2 : Nat) : Bool := decide (averageSO2 ≤ 600)

/-- Source: DLR 32/2012/A [decreto] art. 78 n.º 5 (vigor 1900-01-01). Alternate firing: the annex XXIX ELV of the fuel
in use. -/
def alternateFiringElv (fuelInUse : Fuel) : Nat := fuelInUse.elv

theorem refinery_continuous_at_half (d o p : Nat) (hlo : o ≤ d) :
    (2 * d - min d o) * p + o * p = d * (p + p) := by
  have hm : min d o = o := Nat.min_eq_right hlo
  rw [hm, ← Nat.add_mul, Nat.sub_add_cancel (by omega), Nat.mul_assoc, Nat.two_mul, Nat.mul_add]

theorem refinery_jump_when_det_lowest :
    refineryNumerator ⟨100, 50⟩ [⟨400, 50⟩] = 100 * 100 ∧
    refineryNumerator ⟨100, 49⟩ [⟨400, 51⟩] = 253 * 100 := by decide

/-! ## Article 81 -/

/-- Source: DLR 32/2012/A [decreto] art. 81 n.º 2 e 3 (vigor 1900-01-01). Annual information due by 31 March of the
year after the one it concerns. -/
def annualInformationDeadline (year : Nat) : Date := ⟨year + 1, 3, 31⟩

/-! ## Article 82 -/

/-- Pollutant categories of art. 82 n.º 1. -/
inductive LcpPollutant where
  | so2
  | particles
  | nox
  | other
  deriving DecidableEq, Repr

/-- Count of values not exceeding `pct` % of the ELV. -/
def countWithin (pct elv : Nat) (vs : List Nat) : Nat := (vs.filter fun v => decide (100 * v ≤ pct * elv)).length

/-- Source: DLR 32/2012/A [decreto] art. 82 n.º 1 (vigor 1900-01-01). Continuous monitoring of a large combustion
plant: no monthly mean above the ELV; 97 % (SO2, particles) or 95 % (nitrogen oxides) of 48-hour means not above
110 % of the ELV. -/
def lcpContinuousOk (pol : LcpPollutant) (elv : Nat) (monthly means48h : List Nat) : Bool :=
  monthly.all (fun v => decide (v ≤ elv)) &&
  match pol with
  | .so2 | .particles => decide (100 * countWithin 110 elv means48h ≥ 97 * means48h.length)
  | .nox => decide (100 * countWithin 110 elv means48h ≥ 95 * means48h.length)
  | .other => true

/-- Source: DLR 32/2012/A [decreto] art. 82 n.º 2 (vigor 1900-01-01). Periodic measurements only: no result above
the ELV. -/
def lcpPeriodicOk (elv : Nat) (results : List Nat) : Bool := results.all (fun v => decide (v ≤ elv))

/-- Source: DLR 32/2012/A [decreto] art. 82 n.º 3 (vigor 1900-01-01). Desulphurisation rates are met if every monthly
mean (or monthly sample) meets the rate (rates in milli-percent). -/
def desulphurisationOk (required : Nat) (monthlyRates : List Nat) : Bool :=
  monthlyRates.all (fun r => decide (r ≥ required))

/-- Source: DLR 32/2012/A [decreto] art. 82 n.º 4 (vigor 1900-01-01). New plants (art. 77): no validated daily mean
above the annex XXIX value, and 95 % of validated hourly means not above 200 % of it. -/
def lcpNewPlantOk (elv : Nat) (daily hourly : List Nat) : Bool :=
  daily.all (fun v => decide (v ≤ elv)) && decide (100 * countWithin 200 elv hourly ≥ 95 * hourly.length)

theorem lcp_excess_share_has_no_ceiling (peak : Nat) :
    lcpContinuousOk .so2 100 [100] (List.replicate 97 100 ++ [peak, peak, peak]) = true := by
  simp [lcpContinuousOk, countWithin]
  have : (List.filter (fun v => decide (100 * v ≤ 110 * 100)) (List.replicate 97 100)).length = 97 := by decide
  omega

end Law.Acts.DLR_32_2012_A.P020
