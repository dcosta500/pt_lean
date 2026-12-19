import Law.Common

/-!
# DL 503/1975 — air-traffic services personnel (careers, licences, working time), batch 007

Decreto-Lei n.º 503/75 (Diário do Governo n.º 212/1975, Série I de 1975-09-13).

## Articles formalized ([decreto])
9 (admission as auxiliary controller: age ≤ 30, schooling, ICAO Annex I licence),
11 (access to aerodrome controller: ≥ 2 years as auxiliary + aerodrome rating),
14 (access to senior controller: ≥ 6 years as controller + specialisation course),
17 (lapse of a rating after 6 months unused; stays lapsed until aptitude is proved again),
23 (weekly hours 35 / 36 with ≤ 22 teaching hours / civil-service office hours; ideal operational pattern),
24 (12-hour minimum gap between shifts; rest-period entitlements),
26 (monthly roster published by the 20th of the preceding month),
27 (upper age limit 60 for operational functions),
28 (licences for current staff; 60-day deadline from publication),
31 (placement lists: 60-day publication deadline; ordering by category then seniority at 1974-12-31),
34 (retirement service-time increase: 25 %; past service 30 % Lisboa / Santa Maria, 25 % elsewhere).

## Triaged
33 (progressive application of art. 27 "até 1980": a spent transitional rule).

## Modelling choices and readings
* Ages and service time are whole completed years (Nat). Art. 9 a) "não terem idade superior a 30 anos" is read
  as completed age ≤ 30.
* Art. 27 "limite superior de idade ... é de 60 anos": read as operational functions allowed while completed age
  < 60 (the limit is reached on the 60th birthday). The inclusive reading (≤ 60) is also given and
  `age_limit_readings_differ` shows they part only at age 60.
* Art. 17: months without using the privileges are an input; "por um período de seis meses" read as ≥ 6 months.
  Re-proof of aptitude after lapse is a Bool input (n.º 2).
* Art. 23 n.º 1 c): the civil-service office-hours duration is a parameter. n.º 2 "horário ideal" is a
  non-binding pattern subject to a) ("Sem prejuízo do disposto na alínea a)").
* Art. 24 n.º 2: "duração aproximada" — we compute the nominal entitlement in minutes. "por cada três horas"
  read as one 20-minute break per complete 3 hours (floor); same for radar (2 hours). d) "duas horas por período
  de serviço prestado entre as 0 horas e as 8 horas" read as 120 minutes when any part of the shift falls in that
  window (Bool input). The meal hour c) applies to shifts strictly longer than 7 hours.
* Art. 34: increased time kept exact in hundredths of the time unit (t · 125, t · 130).
* "Adequado" (art. 14 b)), ICAO Annex I conditions (art. 9 c), art. 28) and general civil-service conditions are
  Bool inputs.

## Notes (not findings)
* Art. 23 n.º 2: the ideal 6–8 hours × 5 days gives 30–40 hours, above the 35 hours of n.º 1 a) whenever the
  average day exceeds 7 hours (`ideal_exceeds_35`). The text subordinates n.º 2 to a), so no conflict.
* Art. 28 n.º 2 "ao pessoal a que se refere a alínea do número anterior" has no letter (drafting slip or DB
  artefact); we apply the 60-day deadline to all staff of n.º 1. The rule is spent (1975).
* Art. 31 n.º 2 dispenses with age and schooling limits for the placement lists; art. 9 a)/b) therefore do not
  bind these transitional placements (`transitional_ignores_age`).
* Art. 9 a) and art. 27: someone admitted at the maximum age 30 has 30 years before the operational limit; the
  earliest possible aerodrome-controller access (art. 11) is 2 years after admission.
* Art. 31 n.º 1 refers to art. 29 n.º 1 and art. 30, not in this batch; only the deadline and ordering are
  encoded here.

## Findings
None.

## Left out
The content of ICAO Annex I, the category ranking used in art. 31 n.º 2 (a parameter), Tribunal de Contas
annotation (art. 31 n.º 3, no decidable condition).
-/

namespace Law.Acts.DL_503_1975.P007

open Law

/-- Publication date of the decree (Diário do Governo n.º 212/1975, Série I de 1975-09-13). -/
def publication : Date := ⟨1975, 9, 13⟩

/-! ## Art. 9 — admission as auxiliary air-traffic controller -/

structure Art9Candidate where
  /-- completed years of age -/
  age : Nat
  /-- holds at least the "curso complementar dos liceus" or equivalent -/
  secondarySchooling : Bool
  /-- holds a Portuguese ATC licence under ICAO Annex I -/
  icaoLicence : Bool
  /-- satisfies the general conditions for public office ("legislação geral") -/
  generalConditions : Bool

/-- Source: DL 503/1975 [decreto] art. 9 (vigor 1900-01-01). Cumulative admission conditions for auxiliary controller. -/
def admissibleAuxiliary (c : Art9Candidate) : Bool :=
  c.generalConditions && decide (c.age ≤ 30) && c.secondarySchooling && c.icaoLicence

theorem admissible_age_cliff (c : Art9Candidate) (h : c.age = 31) :
    admissibleAuxiliary c = false := by
  simp [admissibleAuxiliary, h]

/-! ## Art. 11 — access to aerodrome controller -/

/-- Source: DL 503/1975 [decreto] art. 11 (vigor 1900-01-01). ≥ 2 years effective service as auxiliary and the aerodrome rating. -/
def accessAerodrome (yearsAsAuxiliary : Nat) (aerodromeRating : Bool) : Bool :=
  decide (2 ≤ yearsAsAuxiliary) && aerodromeRating

/-! ## Art. 14 — access to senior controller -/

/-- Source: DL 503/1975 [decreto] art. 14 (vigor 1900-01-01). ≥ 6 years effective service as controller and an adequate specialisation course passed. -/
def accessSenior (yearsAsController : Nat) (adequateCoursePassed : Bool) : Bool :=
  decide (6 ≤ yearsAsController) && adequateCoursePassed

theorem senior_monotone (y y' : Nat) (b : Bool) (h : y ≤ y') :
    accessSenior y b = true → accessSenior y' b = true := by
  intro h1
  simp only [accessSenior, Bool.and_eq_true, decide_eq_true_eq] at h1 ⊢
  exact ⟨by omega, h1.2⟩

/-! ## Art. 17 — lapse of ratings -/

/-- Source: DL 503/1975 [decreto] art. 17 n.º 1 (vigor 1900-01-01). A rating lapses after 6 months without using its privileges. -/
def ratingLapses (monthsUnused : Nat) : Bool := decide (6 ≤ monthsUnused)

/-- Source: DL 503/1975 [decreto] art. 17 n.º 2 (vigor 1900-01-01). A rating is valid unless lapsed and aptitude not proved again. -/
def ratingValid (monthsUnused : Nat) (aptitudeReproved : Bool) : Bool :=
  !ratingLapses monthsUnused || aptitudeReproved

/-- Once lapsed, time alone never restores the rating: only re-proof does. -/
theorem lapsed_needs_reproof (m : Nat) (h : 6 ≤ m) : ratingValid m false = false := by
  simp [ratingValid, ratingLapses, h]

/-! ## Art. 23 — normal weekly service -/

inductive Function | operational | instruction | other
  deriving DecidableEq, Repr

/-- Source: DL 503/1975 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Weekly hours: 35 operational, 36 instruction, civil-service office hours otherwise (parameter). -/
def weeklyHours (officeHours : Nat) : Function → Nat
  | .operational => 35
  | .instruction => 36
  | .other => officeHours

/-- Source: DL 503/1975 [decreto] art. 23 n.º 1 b) (vigor 1900-01-01). Instruction staff: at most 22 teaching hours within the 36. -/
def instructionWeekOk (teachingHours : Nat) : Bool := decide (teachingHours ≤ 22)

/-- Source: DL 503/1975 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Ideal operational pattern: 5 consecutive days of 6–8 hours, then 2 days off. -/
def idealPattern (days : List Nat) : Bool :=
  days.length == 7 &&
  (days.take 5).all (fun h => 6 ≤ h && h ≤ 8) &&
  (days.drop 5).all (· == 0)

/-- Total hours of a week given day by day. -/
def weekTotal (days : List Nat) : Nat := days.foldl (· + ·) 0

/-- The ideal pattern allows weeks above the 35 hours of n.º 1 a) (resolved by "sem prejuízo"). -/
theorem ideal_exceeds_35 :
    idealPattern [8, 8, 8, 8, 8, 0, 0] = true ∧ weekTotal [8, 8, 8, 8, 8, 0, 0] > weeklyHours 0 .operational := by
  decide

/-! ## Art. 24 — shift work -/

/-- Source: DL 503/1975 [decreto] art. 24 n.º 1 (vigor 1900-01-01). At least 12 hours (720 min) between end of one shift and start of the next. -/
def shiftGapOk (gapMinutes : Nat) : Bool := decide (720 ≤ gapMinutes)

inductive Position | conventional | radar
  deriving DecidableEq, Repr

/-- Source: DL 503/1975 [decreto] art. 24 n.º 2 a) b) (vigor 1900-01-01). 20 min per complete 3 h (conventional) or 2 h (radar) at the position. -/
def positionRest (p : Position) (minutesAtPosition : Nat) : Nat :=
  match p with
  | .conventional => 20 * (minutesAtPosition / 180)
  | .radar => 20 * (minutesAtPosition / 120)

/-- Source: DL 503/1975 [decreto] art. 24 n.º 2 c) (vigor 1900-01-01). One hour for a meal in shifts longer than 7 hours. -/
def mealRest (shiftMinutes : Nat) : Nat := if 420 < shiftMinutes then 60 else 0

/-- Source: DL 503/1975 [decreto] art. 24 n.º 2 d) (vigor 1900-01-01). Two hours for service performed between 0 h and 8 h. -/
def nightRest (servesBetween0and8 : Bool) : Nat := if servesBetween0and8 then 120 else 0

/-- Source: DL 503/1975 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Nominal total rest entitlement in a shift (approximate durations). -/
def shiftRest (p : Position) (minutesAtPosition shiftMinutes : Nat) (night : Bool) : Nat :=
  positionRest p minutesAtPosition + mealRest shiftMinutes + nightRest night

theorem radar_rest_ge_conventional (m : Nat) :
    positionRest .conventional m ≤ positionRest .radar m := by
  simp only [positionRest]
  have : m / 180 ≤ m / 120 := Nat.div_le_div_left (by decide) (by decide)
  omega

/-- Cliff at 7 hours: one extra minute of shift adds a full meal hour. -/
theorem meal_cliff : mealRest 420 = 0 ∧ mealRest 421 = 60 := by decide

/-! ## Art. 26 — roster -/

/-- Source: DL 503/1975 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Deadline to fix the monthly roster for month `m` of year `y`: day 20 of the preceding month. -/
def rosterDeadline (y m : Nat) : Date :=
  if m ≤ 1 then ⟨y - 1, 12, 20⟩ else ⟨y, m - 1, 20⟩

/-- Source: DL 503/1975 [decreto] art. 26 (vigor 1900-01-01). A monthly roster for (y, m) fixed on `d` is timely. -/
def rosterTimely (y m : Nat) (fixedOn : Date) : Bool := decide (fixedOn ≤ rosterDeadline y m)

example : rosterDeadline 2026 1 = ⟨2025, 12, 20⟩ := by decide

/-! ## Art. 27 — age limit for operational functions -/

/-- Source: DL 503/1975 [decreto] art. 27 (vigor 2025-01-01). Operational functions allowed below the upper age limit of 60 (main reading). -/
def mayOperate (age : Nat) : Bool := decide (age < 60)

/-- Source: DL 503/1975 [decreto] art. 27 (vigor 2025-01-01). Alternative inclusive reading: allowed up to and including age 60. -/
def mayOperateInclusive (age : Nat) : Bool := decide (age ≤ 60)

theorem age_limit_readings_differ (a : Nat) :
    mayOperate a ≠ mayOperateInclusive a ↔ a = 60 := by
  simp [mayOperate, mayOperateInclusive]; omega

/-- Anyone admissible under art. 9 has at least 30 years before the art. 27 limit. -/
theorem admitted_career_span (c : Art9Candidate) (h : admissibleAuxiliary c = true) :
    30 ≤ 60 - c.age := by
  simp [admissibleAuxiliary] at h; omega

/-! ## Art. 28 — licences for current staff -/

/-- Source: DL 503/1975 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Current staff of the listed categories receive a licence if they meet ICAO Annex I. -/
def licenceGranted (inListedCategory meetsAnnexI : Bool) : Bool := inListedCategory && meetsAnnexI

/-- Source: DL 503/1975 [decreto] art. 28 n.º 2 (vigor 1900-01-01). Licences must be granted within 60 days of publication. -/
def licenceDeadline : Date := publication.addDays 60

theorem licence_deadline_value : licenceDeadline = ⟨1975, 11, 12⟩ := by decide +kernel

/-! ## Art. 31 — placement lists -/

/-- Source: DL 503/1975 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Lists published in the Diário do Governo within 60 days of publication. -/
def listsDeadline : Date := publication.addDays 60

/-- Reference date for seniority in art. 31 n.º 2. -/
def seniorityRef : Date := ⟨1974, 12, 31⟩

structure Placed where
  /-- rank of the current category (higher = higher category); the ranking itself is a parameter -/
  categoryRank : Nat
  /-- days of seniority in the category as at 1974-12-31 -/
  seniorityDays : Nat
  age : Nat
  secondarySchooling : Bool

/-- Source: DL 503/1975 [decreto] art. 31 n.º 2 (vigor 1900-01-01). `a` ranks before `b`: higher category first, then greater seniority at 1974-12-31; age and schooling ignored. -/
def ranksBefore (a b : Placed) : Bool :=
  decide (a.categoryRank > b.categoryRank) ||
  (decide (a.categoryRank = b.categoryRank) && decide (a.seniorityDays > b.seniorityDays))

/-- Category dominates seniority entirely. -/
theorem category_dominates (a b : Placed) (h : a.categoryRank > b.categoryRank) :
    ranksBefore a b = true ∧ ranksBefore b a = false := by
  simp [ranksBefore]; omega

/-- Age (and schooling) play no role in the transitional ordering. -/
theorem transitional_ignores_age (a b : Placed) (n : Nat) :
    ranksBefore { a with age := n } b = ranksBefore a b := rfl

/-! ## Art. 34 — retirement service time -/

/-- Source: DL 503/1975 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Operational service counts with a 25 % increase (result in hundredths of the unit). -/
def retirementTimeX100 (operationalTime : Nat) : Nat := operationalTime * 125

inductive ControlUnit | lisboa | santaMaria | other
  deriving DecidableEq, Repr

/-- Source: DL 503/1975 [decreto] art. 34 n.º 2 (vigor 1900-01-01). Service before publication: +30 % at Lisboa and Santa Maria, +25 % elsewhere (hundredths of the unit). -/
def pastRetirementTimeX100 (u : ControlUnit) (operationalTime : Nat) : Nat :=
  match u with
  | .lisboa | .santaMaria => operationalTime * 130
  | .other => operationalTime * 125

theorem past_ge_future (u : ControlUnit) (t : Nat) :
    retirementTimeX100 t ≤ pastRetirementTimeX100 u t := by
  cases u <;> simp [retirementTimeX100, pastRetirementTimeX100] <;> omega

end Law.Acts.DL_503_1975.P007
