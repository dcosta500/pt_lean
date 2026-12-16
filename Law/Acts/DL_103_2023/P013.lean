import Law.Common
import Law.Majorias.Votes

/-!
# DL 103/2023 (regime de dedicação plena; regime jurídico das USF, anexo I), batch 013

## Articles formalized
* [decreto] 4: hourly value `[(Rb + S) × 12] / (52 × 40)` for the hospital and public-health areas, also the base of
  overtime pay (n.º 4).
* [decreto] 6: no maximum duration; the two cessation grounds of individual adhesion, the appeal (only for a)) and the
  90-day written notice of renunciation.
* [decreto] 7: the n.º 2 incompatibilities (direction in private/social health entities, > 10 % of the capital of a
  convencionada entity), the n.º 3 exclusion of individual practices and the n.º 4 conditions for accumulation.
* [decreto] 9 and [anexo] 23: 35-hour weekly base plus the UP-linked increment (an input; the increments are fixed in
  articles outside this batch).
* [decreto] 12: 35 + 5 = 40 weekly hours, 9-hour daily limit except urgency work.
* [decreto] 13: urgency obligations (18 h in ≤ 2 shifts of ≤ 12 h, one weekly overtime period of ≤ 6 h, 48 h/week
  average over six months, 250 h of overtime per year, other establishment ≤ 30 km in cases i)/ii)), conversion into
  36 h / 12 h of prevenção, response < 45 min, cessation of prevenção 30 days after the declaration.
* [decreto] 14: placement of the 5 complementary hours (after 17h on working days, at least one Saturday a month,
  Saturday requirement waivable by DE-SNS).
* [decreto] 15, 17 n.º 2-5, 18 n.º 8-9: the 25 % supplement and its inclusion in holiday/Christmas pay.
* [decreto] 17 n.º 1, 4-5: the directors' 40-hour week and their option for the base pay of origin.
* [decreto] 18: public-health doctors: default adhesion unless opposition, 35 + 5 hours placed on working days 8h-20h,
  call-out work paid as overtime.
* [decreto] 20: the 60-day opposition window, who has it, the consequence of opposing, and the n.º 7 reversal.
* [anexo] 3 n.º 10: the three-year look-back on permanent public-health ties for USF model C staff and partners.
* [anexo] 6 n.º 4: three-year term of the compromisso assistencial, renewable for equal periods.
* [anexo] 8: list size 4 000-18 000, widened by at most a quarter with a favourable DE-SNS opinion.
* [anexo] 9: weighted units (factors 1,5 / 2 / 2,5), minimum 1 917 UP, not applicable to model C.
* [anexo] 10 n.º 4-5: opening hours 8h-20h on working days and the admissible extensions.
* [anexo] 12 n.º 2, 6, 7: coordinator incompatibilities, non-delegable powers, the 120-day absence trigger.
* [anexo] 13: two-thirds majority, meetings at least every four months, convening by half of the team, opinion on
  substitutions for absences over two weeks.
* [anexo] 19: the extinction grounds, the IDE thresholds (65 % two years / 70 % three years), automatic extinction
  (70 % five years), 60-day notice.
* [anexo] 20: exit with 60 days' notice, the 120 + 30-day substitution proposal and the ACES fallback.
* [anexo] 22: part-time staff capped at one third of each professional group; pro-rata pay.
* [anexo] 24: cover for absences ≤ 2 weeks, overtime beyond, pay kept for justified absences ≤ 2 weeks.
* [anexo] 28: the 3 484,00 € cap on UP supplement + IDE compensation, equal split of the opening-extension
  supplement, which components carry holiday/Christmas pay and count for pension.

## Modelling choices and readings
* Money in cents; the 25 % supplement uses `Law.scaled` (units of 10⁻⁵ cent), never rounded (the text does not say how).
* Judgment facts (justification, authorizations, "necessária", "conveniência de serviço") are `Bool` inputs.
* 4 n.º 3: the hourly value is kept as the exact numerator `(Rb + S) × 12` over the fixed denominator 2 080.
  `hourly_dp_exceeds_base_over_35h` compares it with a counterfactual "Rb only over 35-hour weeks" (an arithmetic
  comparison only, not a claim about any other article).
* 6 n.º 4: "aviso prévio ... de, pelo menos, 90 dias": the cessation date must be ≥ notice date + 90 calendar days.
* 7 n.º 2: "participação superior a 10 % ... por si ou por cônjuge e pelos ascendentes ou descendentes de 1.º grau"
  is read either per holder or summed over the family; `participation_readings_differ`.
* 13 n.º 1 c): "não se encontra sujeita a limites máximos" is followed in the same sentence by the 48 h and 250 h caps;
  the model applies those two caps (so the exemption only lifts the general overtime limits). The 48 h average is
  checked as total hours over the reference period ≤ 48 × number of weeks.
* 14 n.º 1: read as: every complementary session starts at or after 17h on a working day or is on a Saturday, and
  (unless waived under n.º 2) at least one Saturday session per month.
* 17 n.º 4-5: if the director opts for the base pay of origin, the 25 % supplement is computed (A) on the DP base of
  anexo III (n.º 5 shields the supplement from the option) or (B) on the base actually received;
  `director_supplement_readings_differ`.
* 20 n.º 1: entry into force is the day after publication (art. 24 n.º 1, read in this session; publication
  2023-11-07 per the DB header), so the 60 calendar days end on 2024-01-07 (`opposition_deadline`), one week after
  the effects date 2024-01-01 (art. 24 n.º 2). CPA counting rules are not applied.
* anexo 3 n.º 10: "nos últimos três anos" = a tie still running, or ended on or after the same calendar day three
  years before the application deadline.
* anexo 8 n.º 3: "um quarto do valor referido" is applied to each bound: [3 000, 22 500] (`exception_range`).
* anexo 9 n.º 2: ages not listed weigh 1 (implicit in "unidades ponderadas"); units are kept in tenths.
* anexo 13 n.º 3 "maioria de dois terços" (no base stated) vs anexo 19 n.º 1 a) "maioria de dois terços da equipa
  multiprofissional": read with `twoThirdsPresent` vs `twoThirdsEff` (`Law.Majorias.Votes`);
  `extinction_majority_readings_differ`. 19 n.º 1 a) as the specific rule governs extinction.
* anexo 13 n.º 5 "a pedido de metade dos profissionais": at least half.
* anexo 19: the IDE history is a function year ↦ IDE in milli-percent; thresholds are strict ("inferior a").
* anexo 28 n.º 4: the cap is read as monthly (art. 27 n.º 1 of the anexo, read in this session: "A remuneração
  mensal ..."; n.º 5 pays the components monthly).

## Theorems of note
* `urgency_18h_needs_two_shifts`, `urgency_shift_exceeds_daily_limit` (13 a) vs 12 n.º 3, resolved by its
  "sem prejuízo"), `weekly_overtime_every_week_breaks_annual_cap` (52 × 6 > 250; at most 41 full periods a year),
  `normal_plus_overtime_within_48`.
* `automatic_implies_reiterated` (anexo 19 n.º 7 ⇒ n.º 2), `ide_gap_at_thresholds`.
* `exception_range`, `min_list_all_over_75`, `parttime_none_below_three`, `cap_bounded`, `cap_monotone`.

## Notes (not findings)
* 13 n.º 1 c): the wording "não se encontra sujeita a limites máximos" sits awkwardly next to the two maxima it then
  states; harmless under the reading above.
* 20 n.º 7: the reversal right covers only the n.º 4 groups, not USF team members who opposed under n.º 1
  (`usf_opponent_no_reversal`); a policy choice, not an inconsistency.
* anexo 9: the closing sentence excluding model C is unnumbered in the DB text.

## Left out
* The remuneration tables (anexos III and IV) and the UP increments of anexo arts. 28 ff. (inputs here).
* Pure competence lists (anexo 6 n.º 1-3, 5-12; anexo 10 n.º 1-3; anexo 12 n.º 3-5; anexo 13 n.º 2) beyond the
  decidable conditions above.

## Findings
None.
-/

namespace Law.Acts.DL_103_2023.P013

open Law
open Law.Majorias.Votes

/-! ## [decreto] art. 4: hourly value -/

/-- Source: DL 103/2023 [decreto] art. 4 n.º 3 (vigor 2023-12-21). Numerator `(Rb + S) × 12` of the hourly value;
the value itself is this over `52 × 40`. -/
def hourlyNumer (rb s : Int) : Int := (rb + s) * 12

/-- Source: DL 103/2023 [decreto] art. 4 n.º 3 (vigor 2023-12-21). Denominator `52 × 40` of the hourly value. -/
def hourlyDenom : Int := 52 * 40

/-- Area in which the dedicação plena regime applies (art. 4 n.º 1). -/
inductive Area | primary | hospital | publicHealth
  deriving DecidableEq, Repr

/-- Source: DL 103/2023 [decreto] art. 4 n.º 3-4 (vigor 2023-12-21). The formula (and hence the overtime base)
applies in the hospital and public-health areas, without prejudice to the primary-care regime (`none` there). -/
def hourlyValueNumer (a : Area) (rb s : Int) : Option Int :=
  match a with
  | .primary => none
  | _ => some (hourlyNumer rb s)

/-! ## [decreto] art. 15, 17 n.º 2, 18 n.º 8: the 25 % supplement -/

/-- Source: DL 103/2023 [decreto] art. 15 n.º 1 (vigor 1900-01-01); art. 17 n.º 2 (vigor 2023-12-21); art. 18
n.º 8 (vigor 1900-01-01). Supplement for the 5 complementary hours: 25 % of the monthly base pay (10⁻⁵ cent). -/
def supplement (rb : Cents) : Int := scaled rb 25000

/-- Source: DL 103/2023 [decreto] art. 15 n.º 2 (vigor 1900-01-01); art. 17 n.º 3 (vigor 2023-12-21); art. 18
n.º 9 (vigor 1900-01-01). Monthly amount on which holiday and Christmas pay are computed (base + supplement),
in 10⁻⁵ cent. -/
def subsidyBase (rb : Cents) (complementaryHoursDone : Bool) : Int :=
  rb * 100000 + (if complementaryHoursDone then supplement rb else 0)

/-- With the 25 % supplement, the art. 4 numerator (in 10⁻⁵ cent) is `15 × Rb`. -/
theorem hourly_with_supplement (rb : Int) :
    hourlyNumer (rb * 100000) (supplement rb) = rb * 1500000 := by
  unfold hourlyNumer supplement scaled; omega

/-- The DP hourly value `15 Rb / 2080` exceeds the counterfactual `12 Rb / (52 × 35)` (base only over 35 hours). -/
theorem hourly_dp_exceeds_base_over_35h (rb : Int) (h : 0 < rb) :
    (rb * 15) * (52 * 35) > (rb * 12) * hourlyDenom := by
  unfold hourlyDenom; omega

/-! ## [decreto] art. 6: duration and cessation -/

inductive CessationGround | repeatedBreach | renunciation
  deriving DecidableEq, Repr

/-- Source: DL 103/2023 [decreto] art. 6 n.º 1-2 (vigor 1900-01-01). No maximum duration: the regime ends only on
one of the two grounds, and only for individual adhesion (art. 2 n.º 2). -/
def canCease (individualAdhesion : Bool) (g : Option CessationGround) : Bool :=
  individualAdhesion && g.isSome

/-- Source: DL 103/2023 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Appeal to the Health Minister lies only against
a cessation decision based on a) (repeated breach). -/
def appealToMinister (g : CessationGround) : Bool := g == .repeatedBreach

/-- Source: DL 103/2023 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Renunciation, at any time, by written notice of
at least 90 days to the management body: valid iff written and the cessation date is ≥ notice + 90 days. -/
def renunciationValid (written : Bool) (notice cessation : Date) : Bool :=
  written && decide (notice.addDays 90 ≤ cessation)

/-! ## [decreto] art. 7: incompatibilities -/

/-- Holdings in a convencionada entity, in milli-percent of the share capital. -/
structure Holdings where
  self : Rate
  spouse : Rate
  firstDegree : Rate   -- ascendants and descendants of 1.º grau, combined
  deriving Repr

/-- Source: DL 103/2023 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Reading "per holder": some single holder has
more than 10 %. -/
def participationPerHolder (h : Holdings) : Bool :=
  h.self > 10000 || h.spouse > 10000 || h.firstDegree > 10000

/-- Source: DL 103/2023 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Reading "family total": the family's holdings
summed exceed 10 %. -/
def participationFamily (h : Holdings) : Bool := h.self + h.spouse + h.firstDegree > 10000

/-- Source: DL 103/2023 [decreto] art. 7 n.º 2-3 (vigor 1900-01-01). Incompatible private activity of a DP doctor:
direction/coordination/management of a private or social health entity, or a > 10 % holding in a convencionada
entity; individual medical practices (consultórios) are not covered. -/
def incompatible (directsPrivateHealthEntity : Bool) (holdingOver10 : Bool) (isIndividualPractice : Bool) : Bool :=
  !isIndividualPractice && (directsPrivateHealthEntity || holdingOver10)

/-- Source: DL 103/2023 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Accumulation of private/social care work:
requires a request (with the LTFP art. 23 n.º 2 elements), prior authorization, no charge for the SNS and no harm
to the service's needs. -/
def accumulationAllowed (requested authorized noSnsCharge serviceUnaffected : Bool) : Bool :=
  requested && authorized && noSnsCharge && serviceUnaffected

theorem participation_readings_differ :
    participationFamily ⟨6000, 6000, 0⟩ = true ∧ participationPerHolder ⟨6000, 6000, 0⟩ = false := by decide

theorem per_holder_implies_family (h : Holdings) (h0 : 0 ≤ h.self ∧ 0 ≤ h.spouse ∧ 0 ≤ h.firstDegree) :
    participationPerHolder h = true → participationFamily h = true := by
  obtain ⟨a, b, c⟩ := h
  simp only [participationPerHolder, participationFamily, Bool.or_eq_true, decide_eq_true_eq] at h0 ⊢
  intro hh
  have h1 : (0:Int) ≤ a := h0.1
  have h2 : (0:Int) ≤ b := h0.2.1
  have h3 : (0:Int) ≤ c := h0.2.2
  show (10000:Int) < a + b + c
  rcases hh with (hh | hh) | hh <;> (have : (10000:Int) < _ := hh; omega)

/-- Exactly 10 % is not incompatible ("superior a"). -/
theorem exactly_ten_ok : participationFamily ⟨10000, 0, 0⟩ = false := by decide

/-! ## [decreto] art. 9, 12, [anexo] 23: hours -/

/-- Source: DL 103/2023 [decreto] art. 9 n.º 1 (vigor 1900-01-01); [anexo] art. 23 n.º 2 (vigor 1900-01-01).
Primary-care weekly hours: 35 plus the increment tied to the UP increase of the list (input). -/
def primaryWeeklyHours (upIncrement : Nat) : Nat := 35 + upIncrement

/-- Source: DL 103/2023 [decreto] art. 12 n.º 1 (vigor 1900-01-01); art. 17 n.º 1 (vigor 2023-12-21); art. 18 n.º 2
(vigor 1900-01-01). Hospital, director and public-health doctors: 35 normal + 5 complementary hours. -/
def dpWeeklyHours : Nat := 35 + 5

/-- Source: DL 103/2023 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Daily normal work ≤ 9 hours, without prejudice
to urgency work. -/
def dailyOk (hours : Nat) (urgency : Bool) : Bool := urgency || hours ≤ 9

/-- Source: DL 103/2023 [decreto] art. 12 n.º 2 (vigor 1900-01-01). In the CRI of urgency services the 5
complementary hours are done in those services. -/
def complementaryInUrgency (criOfUrgencyService : Bool) : Bool := criOfUrgencyService

theorem dp_week_is_denominator_hours : (52 * dpWeeklyHours : Int) = hourlyDenom := by decide

/-! ## [decreto] art. 13: urgency -/

/-- A week of an urgency doctor. -/
structure UrgencyWeek where
  shifts : List Nat          -- normal urgency shifts (hours each)
  overtimePeriods : List Nat -- overtime periods in urgency (hours each)
  deriving Repr

/-- Source: DL 103/2023 [decreto] art. 13 n.º 1 a) (vigor 1900-01-01). Up to 18 normal hours in urgency/ICU,
in at most two shifts of at most 12 hours. -/
def normalUrgencyOk (w : UrgencyWeek) : Bool :=
  w.shifts.length ≤ 2 && w.shifts.all (· ≤ 12) && w.shifts.foldl (· + ·) 0 ≤ 18

/-- Source: DL 103/2023 [decreto] art. 13 n.º 1 b) (vigor 1900-01-01). At most one weekly overtime period of up to
6 hours, and only when necessary. -/
def overtimeUrgencyOk (w : UrgencyWeek) (necessary : Bool) : Bool :=
  match w.overtimePeriods with
  | [] => true
  | [h] => necessary && h ≤ 6
  | _ => false

/-- Source: DL 103/2023 [decreto] art. 13 n.º 1 c) (vigor 1900-01-01). Over the six-month reference period the
average is at most 48 h/week including overtime, and overtime is at most 250 h a year. -/
def capsOk (totalHoursInRefPeriod weeksInRefPeriod overtimeHoursInYear : Nat) : Bool :=
  totalHoursInRefPeriod ≤ 48 * weeksInRefPeriod && overtimeHoursInYear ≤ 250

/-- Source: DL 103/2023 [decreto] art. 13 n.º 1 e) (vigor 1900-01-01). Work in another establishment: at most 30 km
(inclusive) and for the metropolitan urgency network or integrated management of urgency services. -/
def otherEstablishmentOk (km : Nat) (metroNetwork integratedManagement : Bool) : Bool :=
  km ≤ 30 && (metroNetwork || integratedManagement)

/-- Source: DL 103/2023 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The n.º 1 conditions are cumulative and need
the doctor's agreement. -/
def urgencyRegimeApplies (agreement : Bool) (conditionsMet : List Bool) : Bool :=
  agreement && conditionsMet.all id

/-- Source: DL 103/2023 [decreto] art. 13 n.º 3 (vigor 1900-01-01). With service convenience and the doctor's
agreement, the 18 normal and 6 overtime hours convert into 36 and 12 hours of prevenção (normal, overtime). -/
def preventionHours (convenience agreement : Bool) : Option (Nat × Nat) :=
  if convenience && agreement then some (36, 12) else none

/-- Source: DL 103/2023 [decreto] art. 13 n.º 4-5 (vigor 1900-01-01). Prevenção: contactable and on site in less
than 45 minutes; requires a written agreement. -/
def preventionCompliant (writtenAgreement : Bool) (responseMinutes : Nat) : Bool :=
  writtenAgreement && responseMinutes < 45

/-- Source: DL 103/2023 [decreto] art. 13 n.º 6 (vigor 1900-01-01). The doctor's declaration ending prevenção takes
effect 30 days after it is presented. -/
def preventionEnds (presented : Date) : Date := presented.addDays 30

theorem urgency_18h_needs_two_shifts (w : UrgencyWeek) (h : normalUrgencyOk w = true)
    (h1 : w.shifts.length = 1) : w.shifts.foldl (· + ·) 0 ≤ 12 := by
  match w, h1 with
  | ⟨[a], o⟩, _ =>
    simp [normalUrgencyOk] at h
    simp; omega

theorem urgency_shift_exceeds_daily_limit :
    normalUrgencyOk ⟨[12, 6], []⟩ = true ∧ dailyOk 12 false = false ∧ dailyOk 12 true = true := by decide

/-- Using the full 6-hour period every one of 52 weeks breaks the 250-hour cap; 41 weeks is the maximum. -/
theorem weekly_overtime_every_week_breaks_annual_cap :
    capsOk 0 1 (52 * 6) = false ∧ capsOk 0 1 (41 * 6) = true ∧ capsOk 0 1 (42 * 6) = false := by decide

theorem normal_plus_overtime_within_48 (w : Nat) : capsOk ((dpWeeklyHours + 6) * w) w 0 = true := by
  simp [capsOk, dpWeeklyHours]; omega

theorem prevention_doubles :
    preventionHours true true = some (2 * 18, 2 * 6) := by decide

/-! ## [decreto] art. 14: doctors not in urgency -/

/-- A complementary-hours session. -/
structure Session where
  workingDay : Bool
  saturday : Bool
  startHour : Nat
  deriving Repr

/-- Source: DL 103/2023 [decreto] art. 14 n.º 1-2 (vigor 1900-01-01). In a month, every session is after 17h on a
working day or on a Saturday, and at least one is on a Saturday unless DE-SNS waived b) by reasoned decision. -/
def nonUrgencyMonthOk (sessions : List Session) (waiverB : Bool) : Bool :=
  sessions.all (fun s => (s.workingDay && s.startHour ≥ 17) || s.saturday) &&
    (waiverB || sessions.any (·.saturday))

/-! ## [decreto] art. 17: directors -/

/-- Source: DL 103/2023 [decreto] art. 17 n.º 4-5 (vigor 2023-12-21), reading A: the director may opt for the base
pay of origin; the 25 % supplement stays computed on the DP base. Monthly total in 10⁻⁵ cent. -/
def directorPayA (dpBase originBase : Cents) (optsOrigin : Bool) : Int :=
  (if optsOrigin then originBase else dpBase) * 100000 + supplement dpBase

/-- Source: DL 103/2023 [decreto] art. 17 n.º 4-5 (vigor 2023-12-21), reading B: n.º 5 only keeps the supplement
due; it is 25 % of the base actually received. -/
def directorPayB (dpBase originBase : Cents) (optsOrigin : Bool) : Int :=
  let b := if optsOrigin then originBase else dpBase
  b * 100000 + supplement b

theorem director_supplement_readings_differ :
    directorPayA 500000 600000 true = 72500000000 ∧ directorPayB 500000 600000 true = 75000000000 := by decide

theorem director_readings_agree_without_option (d o : Cents) :
    directorPayA d o false = directorPayB d o false := rfl

/-! ## [decreto] art. 18: public health -/

/-- Source: DL 103/2023 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Public-health doctors are in DP unless they
expressly oppose. -/
def publicHealthInDP (expressOpposition : Bool) : Bool := !expressOpposition

/-- Source: DL 103/2023 [decreto] art. 18 n.º 3 (vigor 1900-01-01). The 5 complementary hours fall on working days
between 8h and 20h. -/
def publicHealthComplementaryOk (workingDay : Bool) (startHour endHour : Nat) : Bool :=
  workingDay && 8 ≤ startHour && startHour ≤ endHour && endHour ≤ 20

/-- Source: DL 103/2023 [decreto] art. 18 n.º 5, 7 (vigor 1900-01-01). Call-out work outside 8h-20h, when rostered
for a public-health emergency or urgent act, is paid at the overtime value: hours × overtime hourly value. -/
def publicHealthCallOutPay (rostered : Bool) (hours : Nat) (overtimeHourly : Int) : Int :=
  if rostered then hours * overtimeHourly else 0

/-! ## [decreto] art. 20: opposition -/

/-- Source: DL 103/2023 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Entry into force: day after publication
(2023-11-07). -/
def entryIntoForce : Date := ⟨2023, 11, 8⟩

theorem entryIntoForce_day_after_publication : entryIntoForce = Date.addDays ⟨2023, 11, 7⟩ 1 := by
  unfold entryIntoForce; decide

/-- Who may oppose. -/
inductive Opponent | usfTeam | directorDesignatedBeforeEIF | publicHealthDoctor
  deriving DecidableEq, Repr

/-- Source: DL 103/2023 [decreto] art. 20 n.º 1, 4 (vigor 2025-03-11). Opposition is timely if made within 60 days
after entry into force; it is open to USF team members and (n.º 4) to directors designated up to entry into force
and to public-health doctors. -/
def oppositionTimely (d : Date) : Bool := decide (d ≤ entryIntoForce.addDays 60)

/-- Source: DL 103/2023 [decreto] art. 20 n.º 2, 5 (vigor 2025-03-11). Effect of opposing: USF team members return
to their career of origin; public-health doctors keep their previous regime including its supplements. -/
inductive OppositionEffect | returnToOrigin | keepPreviousRegime | outsideDP
  deriving DecidableEq, Repr

/-- Source: DL 103/2023 [decreto] art. 20 n.º 2, 5 (vigor 2025-03-11). -/
def oppositionEffect : Opponent → OppositionEffect
  | .usfTeam => .returnToOrigin
  | .publicHealthDoctor => .keepPreviousRegime
  | .directorDesignatedBeforeEIF => .outsideDP

/-- Source: DL 103/2023 [decreto] art. 20 n.º 7 (vigor 2025-03-11). Opponents under n.º 4 may at any time revert and
join DP. -/
def mayRevert : Opponent → Bool
  | .usfTeam => false
  | _ => true

theorem opposition_deadline : entryIntoForce.addDays 60 = ⟨2024, 1, 7⟩ := by
  unfold entryIntoForce; decide

theorem usf_opponent_no_reversal : mayRevert .usfTeam = false := rfl

/-! ## [anexo] art. 3 n.º 10: USF model C -/

/-- Same calendar day three years earlier. -/
def threeYearsBefore (d : Date) : Date := ⟨d.y - 3, d.m, d.d⟩

/-- Source: DL 103/2023 [anexo] art. 3 n.º 10-11 (vigor 2024-11-05). Model C staff and partners: excluded if they
had a permanent tie with the public health sector in the three years before the application deadline (`tieEnd`:
`none` = still running), unless it was a specialist-training contract or they are now retired. -/
def modelCEligible (permanentTie : Bool) (tieEnd : Option Date) (deadline : Date)
    (trainingContract retired : Bool) : Bool :=
  let recent := permanentTie && (match tieEnd with
    | none => true
    | some e => decide (threeYearsBefore deadline ≤ e))
  !recent || trainingContract || retired

theorem modelC_window :
    modelCEligible true (some ⟨2021, 6, 30⟩) ⟨2024, 7, 1⟩ false false = true ∧
    modelCEligible true (some ⟨2021, 7, 1⟩) ⟨2024, 7, 1⟩ false false = false := by decide

/-! ## [anexo] art. 6 n.º 4: compromisso assistencial -/

/-- Source: DL 103/2023 [anexo] art. 6 n.º 4 (vigor 1900-01-01). Years covered by the compromisso after `k`
renewals (three years, renewable for equal periods). -/
def compromisoYears (renewals : Nat) : Nat := 3 * (renewals + 1)

/-! ## [anexo] art. 8: list size -/

/-- Source: DL 103/2023 [anexo] art. 8 n.º 2-3 (vigor 1900-01-01). Registered users between 4 000 and 18 000; with
justified geodemographic reasons and a favourable DE-SNS opinion, down/up by at most a quarter of each bound. -/
def usfSizeOk (users : Nat) (justified favourableOpinion : Bool) : Bool :=
  (4000 ≤ users && users ≤ 18000) ||
    (justified && favourableOpinion && 4 * users ≥ 3 * 4000 && 4 * users ≤ 5 * 18000)

theorem exception_range (u : Nat) : usfSizeOk u true true = true ↔ 3000 ≤ u ∧ u ≤ 22500 := by
  simp [usfSizeOk]; omega

/-! ## [anexo] art. 9: weighted list -/

/-- Source: DL 103/2023 [anexo] art. 9 n.º 2 (vigor 2024-11-05). Weight of one user, in tenths of UP: 0-6 years
×1,5; 65-74 ×2; ≥ 75 ×2,5; others ×1. -/
def weightTenths (age : Nat) : Nat :=
  if age ≤ 6 then 15 else if 65 ≤ age && age ≤ 74 then 20 else if 75 ≤ age then 25 else 10

/-- Source: DL 103/2023 [anexo] art. 9 n.º 2 (vigor 2024-11-05). Weighted units of a list, in tenths. -/
def listTenths (ages : List Nat) : Nat := ages.foldl (fun acc a => acc + weightTenths a) 0

/-- Source: DL 103/2023 [anexo] art. 9 n.º 2, final paragraph (vigor 2024-11-05). Minimum list of 1 917 weighted
units, not applicable to USF model C. -/
def listSizeOk (modelC : Bool) (ages : List Nat) : Bool := modelC || listTenths ages ≥ 19170

set_option maxRecDepth 20000 in
/-- With all users aged 75+, 767 users meet the minimum and 766 do not. -/
theorem min_list_all_over_75 :
    listSizeOk false (List.replicate 767 80) = true ∧ listSizeOk false (List.replicate 766 80) = false := by
  decide

/-! ## [anexo] art. 10: opening hours -/

/-- Source: DL 103/2023 [anexo] art. 10 n.º 4-5 (vigor 1900-01-01). Opening `[open, close)` is admissible:
8h-20h on working days by default; extension to 24h on working days and 8h-20h on weekends/holidays (b));
any other extension only with a reasoned need and proven absence of alternatives (c)). -/
def openingOk (workingDay : Bool) (openH closeH : Nat) (reasonedNeed noAlternative : Bool) : Bool :=
  (reasonedNeed && noAlternative) ||
    (if workingDay then 8 ≤ openH && closeH ≤ 24 && openH ≤ closeH
     else 8 ≤ openH && openH ≤ closeH && closeH ≤ 20)

/-! ## [anexo] art. 12: coordinator -/

/-- Source: DL 103/2023 [anexo] art. 12 n.º 2 (vigor 1900-01-01). The coordinator may not also be president or
member of the clinical and health council, executive director or director of the medical internship. -/
def coordinatorAccumulationOk (otherRoles : List Bool) : Bool := !(otherRoles.any id)

/-- Source: DL 103/2023 [anexo] art. 12 n.º 6 (vigor 1900-01-01). All powers of n.º 3 except a) and c) may be
delegated (letters as indices 0 = a ... 6 = g). -/
def delegable (letter : Nat) : Bool := letter ≤ 6 && letter != 0 && letter != 2

/-- Source: DL 103/2023 [anexo] art. 12 n.º 7 (vigor 1900-01-01). Permanent impossibility, or absence of at least
120 consecutive days or 120 interpolated days in the same calendar year, triggers the council meeting to propose
a new coordinator. -/
def newCoordinatorTrigger (permanent : Bool) (consecutiveDays interpolatedDaysSameYear : Nat) : Bool :=
  permanent || consecutiveDays ≥ 120 || interpolatedDaysSameYear ≥ 120

/-! ## [anexo] art. 13: conselho geral -/

/-- Source: DL 103/2023 [anexo] art. 13 n.º 3, 6 (vigor 1900-01-01). Two-thirds majority, equal votes; reading
"of the votes cast". -/
def councilPasses (votesCast inFavour : Nat) : Prop := twoThirdsPresent votesCast inFavour

/-- Source: DL 103/2023 [anexo] art. 19 n.º 1 a) (vigor 1900-01-01). Extinction by the council: two thirds of the
whole team. -/
def extinctionVotePasses (teamSize inFavour : Nat) : Prop := twoThirdsEff teamSize inFavour

theorem extinction_majority_readings_differ :
    councilPasses 6 4 ∧ ¬ extinctionVotePasses 9 4 := by
  unfold councilPasses extinctionVotePasses twoThirdsPresent twoThirdsEff; omega

/-- Source: DL 103/2023 [anexo] art. 13 n.º 5 (vigor 1900-01-01). Meetings at least every four months, or when
convened by the coordinator or requested by half of the team. -/
def meetingDue (monthsSinceLast : Nat) (coordinatorConvenes : Bool) (requesters teamSize : Nat) : Bool :=
  monthsSinceLast ≥ 4 || coordinatorConvenes || 2 * requesters ≥ teamSize

/-- Source: DL 103/2023 [anexo] art. 13 n.º 4 a) (vigor 1900-01-01). The council gives an opinion on temporary
substitution when the absence exceeds two weeks. -/
def councilOpinionOnSubstitution (absenceDays : Nat) : Bool := absenceDays > 14

/-! ## [anexo] art. 19: extinction -/

/-- Source: DL 103/2023 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Repeated breach of the compromisso: IDE below
65 % in two consecutive years, or below 70 % in three consecutive years (milli-percent). -/
def reiteratedBreach (ide : Nat → Int) : Prop :=
  (∃ y, ide y < 65000 ∧ ide (y + 1) < 65000) ∨
  (∃ y, ide y < 70000 ∧ ide (y + 1) < 70000 ∧ ide (y + 2) < 70000)

/-- Source: DL 103/2023 [anexo] art. 19 n.º 7 (vigor 1900-01-01). Automatic extinction: IDE below 70 % in five
consecutive years. -/
def automaticExtinction (ide : Nat → Int) : Prop :=
  ∃ y, ∀ i, i < 5 → ide (y + i) < 70000

/-- Source: DL 103/2023 [anexo] art. 19 n.º 1 c), 3 (vigor 1900-01-01). Departures: more than 50 % of some
professional subgroup or more than a third of the whole team, not replaced within 12 months (and the n.º 3 escape:
replacement possible in a non-harmful time). -/
def departuresGround (subgroups : List (Nat × Nat)) (leftTotal teamTotal monthsUnreplaced : Nat)
    (timelyReplacementPossible : Bool) : Bool :=
  (subgroups.any (fun (left, size) => 2 * left > size) || 3 * leftTotal > teamTotal) &&
    monthsUnreplaced ≥ 12 && !timelyReplacementPossible

/-- Source: DL 103/2023 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Extinction grounds: council vote (2/3 of the team),
coordinator's resignation without a doctor willing to replace, departures, falsified records, repeated breach. -/
def extinctionGround (councilVote noReplacementCoordinator departures falsified breach : Bool) : Bool :=
  councilVote || noReplacementCoordinator || departures || falsified || breach

/-- Source: DL 103/2023 [anexo] art. 19 n.º 8 (vigor 1900-01-01). The decision is communicated at least 60 days
before it takes effect. -/
def extinctionNoticeOk (communicated effect : Date) : Bool := decide (communicated.addDays 60 ≤ effect)

theorem automatic_implies_reiterated (ide : Nat → Int) :
    automaticExtinction ide → reiteratedBreach ide := by
  intro ⟨y, h⟩
  exact Or.inr ⟨y, h 0 (by omega), h 1 (by omega), h 2 (by omega)⟩

/-- Exactly 65 % in two years and exactly 70 % for ever is no breach ("inferior a"). -/
theorem ide_gap_at_thresholds : ¬ reiteratedBreach (fun _ => 70000) := by
  intro h
  rcases h with ⟨_, h, _⟩ | ⟨_, h, _⟩ <;> simp at h

theorem departures_one_third :
    departuresGround [] 4 12 12 false = false ∧ departuresGround [] 5 12 12 false = true := by decide

/-! ## [anexo] art. 20: substitution -/

/-- Source: DL 103/2023 [anexo] art. 20 n.º 1 (vigor 1900-01-01). A professional leaves on request to the council
(with communication to the ACES) or on the coordinator's proposal approved by 2/3, at least 60 days before exit. -/
def exitOk (requestOrApproval : Bool) (dated exit : Date) : Bool :=
  requestOrApproval && decide (dated.addDays 60 ≤ exit)

/-- Source: DL 103/2023 [anexo] art. 20 n.º 2 (vigor 1900-01-01). Absence over 120 days (save justified cases such
as parental protection): the USF must propose a substitute within 30 days of the end of the 120 days. Returns the
proposal deadline. -/
def substitutionProposalDeadline (absenceStart : Date) (justifiedException : Bool) : Option Date :=
  if justifiedException then none else some (absenceStart.addDays (120 + 30))

/-- Source: DL 103/2023 [anexo] art. 20 n.º 3 (vigor 1900-01-01). Without a timely proposal, the ACES/ULS may
substitute. -/
def acesMaySubstitute (absenceStart : Date) (justifiedException : Bool) (proposal : Option Date) (today : Date) :
    Bool :=
  match substitutionProposalDeadline absenceStart justifiedException with
  | none => false
  | some dl =>
    decide (dl < today) && (match proposal with
      | none => true
      | some p => decide (dl < p))

/-! ## [anexo] art. 22: part-time -/

/-- Source: DL 103/2023 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Part-time members are exceptional and at most a
third of each professional group. -/
def partTimeOk (fullTimeNotJustified : Bool) (partTimers groupSize : Nat) : Bool :=
  partTimers == 0 || (fullTimeNotJustified && 3 * partTimers ≤ groupSize)

/-- Source: DL 103/2023 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Part-time pay: the comparable full-time pay in
proportion to weekly hours, as a numerator over `fullHours`. -/
def partTimePayNumer (fullPay : Cents) (hours : Nat) : Int := fullPay * hours

theorem parttime_none_below_three (g : Nat) (hg : g < 3) : partTimeOk true 1 g = false := by
  simp [partTimeOk]; omega

/-! ## [anexo] art. 24: absences -/

/-- How an absence is covered. -/
inductive Cover | solidarity | overtime
  deriving DecidableEq, Repr

/-- Source: DL 103/2023 [anexo] art. 24 n.º 1-2 (vigor 1900-01-01). Holidays and absences of up to two weeks are
covered jointly within the professional group; longer absences through overtime. -/
def absenceCover (holiday : Bool) (days : Nat) : Cover :=
  if holiday || days ≤ 14 then .solidarity else .overtime

/-- Source: DL 103/2023 [anexo] art. 24 n.º 5 (vigor 1900-01-01). The absent member keeps the USF pay if the
absence is justified and does not exceed two weeks. -/
def keepsUsfPay (justified : Bool) (days : Nat) : Bool := justified && days ≤ 14

theorem absence_cliff : absenceCover false 14 = .solidarity ∧ absenceCover false 15 = .overtime ∧
    keepsUsfPay true 14 = true ∧ keepsUsfPay true 15 = false := by decide

/-! ## [anexo] art. 28: doctors' supplements -/

/-- Source: DL 103/2023 [anexo] art. 28 n.º 4 (vigor 1900-01-01). UP supplement (n.º 1 a)) plus IDE compensation
(n.º 3 a)) is capped at 3 484,00 € (cents). -/
def cappedUpIde (upSupplement ideComp : Cents) : Cents := min (upSupplement + ideComp) 348400

/-- Source: DL 103/2023 [anexo] art. 28 n.º 6 (vigor 1900-01-01). The opening-extension supplement is split
equally among the USF doctors: each doctor's share (floored to the cent; rounding unstated). -/
def extensionShare (total : Cents) (doctors : Nat) : Cents := total / doctors

/-- Supplements and compensations of art. 28. -/
inductive Component | upIncrease | homeCare | trainer | coordinator | extension | ide | extraPortfolio
  deriving DecidableEq, Repr

/-- Source: DL 103/2023 [anexo] art. 28 n.º 8 (vigor 1900-01-01). Components carrying holiday and Christmas pay:
all except home care, trainer and coordinator supplements. -/
def carriesSubsidies : Component → Bool
  | .homeCare | .trainer | .coordinator => false
  | _ => true

/-- Source: DL 103/2023 [anexo] art. 28 n.º 7 (vigor 1900-01-01). Components counting for retirement: the UP
supplement and the IDE compensation. -/
def countsForPension : Component → Bool
  | .upIncrease | .ide => true
  | _ => false

theorem cap_bounded (a b : Int) : cappedUpIde a b ≤ 348400 := by
  show min (a + b) (348400 : Int) ≤ 348400; exact Int.min_le_right _ _

theorem cap_monotone (a a' b : Int) (h : a ≤ a') : cappedUpIde a b ≤ cappedUpIde a' b := by
  show min (a + b) (348400 : Int) ≤ min (a' + b) 348400
  simp only [Int.min_def]; split <;> split <;> omega

theorem shares_within_total (t : Cents) (n : Nat) (hn : 0 < n) : extensionShare t n * n ≤ t := by
  unfold extensionShare
  have := Int.ediv_mul_le t (b := (n : Int)) (by omega)
  exact this

theorem pension_components_carry_subsidies (c : Component) :
    countsForPension c = true → carriesSubsidies c = true := by
  cases c <;> decide

end Law.Acts.DL_103_2023.P013
