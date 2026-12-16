import Law.Common

/-!
# DL 542/1979 — Statute of public pre-school education (jardins-de-infância), batch 007

## Articles formalized (all, [anexo])
6 (planning calendar: plans by 31 July, portaria by 15 December of the year before), 8 (MAS network
preference: coverage < 30 % and ≥ 200 children aged 3–6; complementary factors), 9 (ME network: lexicographic
preference between freguesias), 17 (attendance regimes: externato, semi-internato, periodal; 10,5 months),
19 (closure periods: ME 45 summer days of which 15 for training + one week at Christmas and at Easter;
MAS 30 days), 21 (admission age), 25 (children per educator: 25, or 15 in a homogeneous group of
3-year-olds), 32 (director: by number of educators; two-year mandate, renewal), 39 (pedagogical council:
meetings, majority with casting vote), 45 (educator qualifications), 46 (single regional staff list; decree-law
due within 30 days of entry into force), 47 (36-hour week = 30 direct + 6 other; ministerial override).

## Modelling choices and readings
* Dates use `Law.Date`; the year of operation (art. 6) is an input, deadlines are on/before the given date.
* Art. 8 n.º 1: coverage in milli-percent (`Rate`); "nula ou inferior a 30 %" is just `< 30000` (null is
  included). The preference applies only when both coverage and population conditions hold. N.º 2 factors
  are `Bool` inputs except the 6 km distance and transport condition of b), which are encoded.
* Art. 9: "sucessivamente" read as a lexicographic order: n.º 1 a), b), c) first (a freguesia satisfying a
  criterion beats one that does not, at the first criterion where they differ), then n.º 2 a), b) by
  larger counts. `prefers` is strict; ties remain unranked.
* Art. 17 n.º 1 "não inferior a duas horas e trinta minutos a três horas" is garbled. Main reading: each period
  lasts between 150 and 180 minutes; the alternative (minimum 150 only) is also encoded and
  `externato_readings_differ` gives the cases where they part.
* Art. 21: age in completed years; the legal primary-school entry age is a parameter. Read as
  `3 ≤ age < entryAge` (a child who reaches the entry age goes to primary school).
* Art. 32 n.º 3 "renováveis por igual período no caso da alínea a)": read as "renewal only in case a)".
* Art. 39 n.º 2 "por maioria": majority of the votes cast; on a tie the president's vote decides.
  N.º 1 "a maioria dos seus membros" = more than half of the members.
* Art. 46 n.º 2: the statute's entry-into-force date is an input (not read here).
* Judgment calls (ministerial justification in art. 47 n.º 2, conformity with Decreto 78/78 in art. 45 n.º 2,
  health conditions in art. 8 n.º 2 a)) are `Bool` inputs.

## Notes (not findings)
* Art. 17 n.º 3 (ten and a half months of regular attendance) vs art. 19 n.º 1 (45 summer days + one week at
  Christmas + one week at Easter): read as the *span* of the school year, 10,5 months + 45 days fill a year of
  30-day months exactly (`span_reading_fills_year`); read as *net* attendance days, the total overruns a year
  (`net_reading_overruns_year`). The span reading is natural, so this is noted only.
* Art. 32 n.º 3: renewal is allowed only in case a), where the sole educator is director by operation of law
  anyway; for b) and c) a new appointment/election is needed. Odd but harmless.
* Art. 32 n.º 2 says nothing for a kindergarten with no educator (`directorMode 0 = none`).
* Art. 21 speaks of the entry age; art. 8 n.º 1 and art. 9 n.º 2 b) count children "entre os 3 e os 6 anos".
* Art. 25 n.º 2 only lowers the cap from 25 to 15 (`cap_le_25`); mixed groups get 25.
* Art. 46 n.º 2 and art. 6 n.º 2 (1979 bodies) are spent in practice; the rules are encoded as written.

## Findings
None.

## Left out
Art. 6 n.º 2 (list of competent bodies: organisational), art. 46 n.º 1 (single regional staff list:
organisational), art. 39 n.º 3 (meetings without prejudice to activities), art. 32 n.º 1 (MAS keeps its own
rules: an input).
-/

namespace Law.Acts.DL_542_1979.P007

open Law

/-! ## Art. 6 — planning calendar -/

/-- Source: DL 542/1979 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Activity plans for year `opYear` are due by 31 July of the previous year. -/
def planDeadline (opYear : Nat) : Date := ⟨opYear - 1, 7, 31⟩

/-- Source: DL 542/1979 [anexo] art. 6 n.º 1 (vigor 1900-01-01). A plan submitted on `d` is timely iff on or before the deadline. -/
def planOnTime (opYear : Nat) (d : Date) : Bool := decide (d ≤ planDeadline opYear)

/-- Source: DL 542/1979 [anexo] art. 6 n.º 3 (vigor 1900-01-01). The approved annual plan must be published by joint portaria by 15 December of the year before operation. -/
def portariaDeadline (opYear : Nat) : Date := ⟨opYear - 1, 12, 15⟩

/-- Source: DL 542/1979 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Publication on `d` is timely iff on or before 15 December of the year before. -/
def portariaOnTime (opYear : Nat) (d : Date) : Bool := decide (d ≤ portariaDeadline opYear)

/-- The plans are always due before the portaria must be published: the calendar is coherent. -/
theorem plan_before_portaria (y : Nat) : planDeadline y < portariaDeadline y := by
  show (planDeadline y).key < (portariaDeadline y).key
  simp [planDeadline, portariaDeadline, Date.key]

/-- Window between the two deadlines: 137 days (1 August – 15 December) for approval, regardless of year. -/
theorem approval_window (y : Nat) :
    (portariaDeadline y).toDays = (planDeadline y).toDays + 137 := by
  simp [portariaDeadline, planDeadline, Date.toDays]

/-! ## Art. 8 — MAS network preference -/

/-- Source: DL 542/1979 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Preferred freguesia: coverage null or below 30 % (milli-percent) and at least 200 children aged 3–6. -/
def masPreferred (coverage : Rate) (children3to6 : Nat) : Bool :=
  decide (coverage < 30000) && decide (200 ≤ children3to6)

/-- Source: DL 542/1979 [anexo] art. 8 n.º 2 b) (vigor 1900-01-01). Firms absorbing female labour from neighbouring areas count if at most 6 km away and transport is ensured. -/
def firmFactorCounts (distanceMeters : Nat) (transportEnsured : Bool) : Bool :=
  decide (distanceMeters ≤ 6000) && transportEnsured

/-- Source: DL 542/1979 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Number of complementary factors present (a: health/sanitation input; b: qualifying firm). -/
def masComplementaryScore (healthSanitationNeed : Bool) (distanceMeters : Nat) (transportEnsured : Bool) : Nat :=
  (if healthSanitationNeed then 1 else 0) + (if firmFactorCounts distanceMeters transportEnsured then 1 else 0)

/-- A large freguesia with 30 % coverage exactly is not preferred: the 30 % bound is strict. -/
theorem mas_30_excluded (n : Nat) : masPreferred 30000 n = false := by
  simp [masPreferred]

/-- Population cliff: 199 children never qualify, whatever the coverage. -/
theorem mas_199_excluded (c : Rate) : masPreferred c 199 = false := by
  simp [masPreferred]

/-! ## Art. 9 — ME network preference -/

/-- Data for art. 9: the three n.º 1 conditions and the two n.º 2 counts. -/
structure Freguesia where
  /-- n.º 1 a): no socio-cultural / medical equipment for early childhood -/
  noEquipment : Bool
  /-- n.º 1 b): weak school-adaptation and performance index in the 1st phase of primary school -/
  weakSchoolIndex : Bool
  /-- n.º 1 c): no equipment for compulsory schooling -/
  noCompulsoryEquipment : Bool
  /-- n.º 2 a): children aged 6+ not entering primary school that year -/
  notEntering : Nat
  /-- n.º 2 b): children aged 3 to 6 -/
  children3to6 : Nat
  deriving Repr

/-- Source: DL 542/1979 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Strict lexicographic preference of `f` over `g` on criteria a), b), c), applied successively. -/
def prefersN1 (f g : Freguesia) : Option Bool :=
  if f.noEquipment != g.noEquipment then some f.noEquipment
  else if f.weakSchoolIndex != g.weakSchoolIndex then some f.weakSchoolIndex
  else if f.noCompulsoryEquipment != g.noCompulsoryEquipment then some f.noCompulsoryEquipment
  else none

/-- Source: DL 542/1979 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Within n.º 1, successively more children of 6+ not entering primary, then more children aged 3–6; `prefers f g` is the full strict order. -/
def prefers (f g : Freguesia) : Bool :=
  match prefersN1 f g with
  | some b => b
  | none =>
    if f.notEntering != g.notEntering then decide (f.notEntering > g.notEntering)
    else decide (f.children3to6 > g.children3to6)

/-- The order is strict: no freguesia is preferred to itself. -/
theorem prefers_irrefl (f : Freguesia) : prefers f f = false := by
  cases f with
  | mk a b c x y => cases a <;> cases b <;> cases c <;> simp [prefers, prefersN1]

/-- Criterion n.º 1 a) dominates: lacking equipment beats any count advantage of a freguesia that has it. -/
theorem no_equipment_dominates (f g : Freguesia) (hf : f.noEquipment = true) (hg : g.noEquipment = false) :
    prefers f g = true ∧ prefers g f = false := by
  simp [prefers, prefersN1, hf, hg]

/-! ## Art. 17 — attendance regimes -/

inductive Regime | externato | semiInternato | externatoPeriodal
  deriving DecidableEq, Repr

/-- Source: DL 542/1979 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Main reading: each daily period attended lasts 2h30 to 3h (minutes). -/
def periodOk (minutes : Nat) : Bool := decide (150 ≤ minutes) && decide (minutes ≤ 180)

/-- Source: DL 542/1979 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Alternative reading: each period lasts at least 2h30. -/
def periodOkMinOnly (minutes : Nat) : Bool := decide (150 ≤ minutes)

/-- Source: DL 542/1979 [anexo] art. 17 n.º 1-3 (vigor 1900-01-01). Classification: holiday/seasonal attendance is periodal; otherwise lunch at the establishment means semi-internato, else externato if the periods (one or two) have valid length. -/
def regime (periods : List Nat) (lunchAtSchool holidayOrSeasonal : Bool) : Option Regime :=
  if holidayOrSeasonal then some .externatoPeriodal
  else if periods.length = 0 ∨ periods.length > 2 then none
  else if lunchAtSchool then some .semiInternato
  else if periods.all periodOk then some .externato
  else none

/-- Source: DL 542/1979 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Regular attendance in ME kindergartens: ten and a half months (in half-months). -/
def regularAttendanceHalfMonths : Nat := 21

/-- The two readings of n.º 1 part exactly on periods longer than three hours. -/
theorem externato_readings_differ (m : Nat) : periodOk m ≠ periodOkMinOnly m ↔ 180 < m := by
  simp [periodOk, periodOkMinOnly]; omega

/-! ## Art. 19 — closure periods -/

/-- Source: DL 542/1979 [anexo] art. 19 n.º 1 a) (vigor 1900-01-01). ME summer closure, days. -/
def meSummerClosure : Nat := 45
/-- Source: DL 542/1979 [anexo] art. 19 n.º 1 b) (vigor 1900-01-01). ME Christmas and Easter closures, one week (7 days) each. -/
def meChristmasEasterClosure : Nat := 2 * 7
/-- Source: DL 542/1979 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Days of the summer closure reserved for educators' training. -/
def meTrainingDays : Nat := 15
/-- Source: DL 542/1979 [anexo] art. 19 n.º 3 (vigor 1900-01-01). MAS kindergartens close 30 days in one summer month. -/
def masSummerClosure : Nat := 30

/-- Source: DL 542/1979 [anexo] art. 19 n.º 1-2 (vigor 1900-01-01). Summer days actually free for educators (closure minus training). -/
def meSummerFreeDays : Nat := meSummerClosure - meTrainingDays

/-- ME kindergartens close 59 days a year, roughly twice the MAS 30. -/
theorem me_closes_longer : meSummerClosure + meChristmasEasterClosure = masSummerClosure + 29 := by decide

/-- After training, ME educators have 30 summer days — the same as the MAS closure. -/
theorem me_free_eq_mas : meSummerFreeDays = masSummerClosure := by decide

/-- Span reading (30-day months): 10,5 months of attendance + 45 summer days = 12 months. -/
theorem span_reading_fills_year : regularAttendanceHalfMonths * 15 + meSummerClosure = 12 * 30 := by decide

/-- Net reading: 10,5 months of attendance + all closures exceed even a 365-day year. -/
theorem net_reading_overruns_year :
    regularAttendanceHalfMonths * 15 + meSummerClosure + meChristmasEasterClosure > 365 := by decide

/-! ## Art. 21 — admission age -/

/-- Source: DL 542/1979 [anexo] art. 21 (vigor 1900-01-01). A child may attend from 3 years until the legal primary-school entry age (parameter). -/
def mayAttend (entryAge age : Nat) : Bool := decide (3 ≤ age) && decide (age < entryAge)

/-- If the entry age is 3 or less, nobody can attend. -/
theorem no_one_if_entry_le3 (e a : Nat) (h : e ≤ 3) : mayAttend e a = false := by
  simp [mayAttend]; omega

/-! ## Art. 25 — children per educator -/

/-- Source: DL 542/1979 [anexo] art. 25 n.º 1-2 (vigor 1900-01-01). Maximum children per educator: 15 for a homogeneous group of 3-year-olds, otherwise 25. -/
def maxChildren (homogeneous3 : Bool) : Nat := if homogeneous3 then 15 else 25

/-- Source: DL 542/1979 [anexo] art. 25 (vigor 1900-01-01). A group allocation is lawful iff within the cap. -/
def groupOk (homogeneous3 : Bool) (children : Nat) : Bool := decide (children ≤ maxChildren homogeneous3)

theorem cap_le_25 (h : Bool) : maxChildren h ≤ 25 := by cases h <;> decide

/-- Cliff: a group of 20 is lawful if it includes one older child but unlawful if all are 3. -/
theorem homogeneity_cliff : groupOk false 20 = true ∧ groupOk true 20 = false := by decide

/-! ## Art. 32 — director -/

inductive DirectorMode | none | soleEducator | appointedByDistrict | electedSecretBallot
  deriving DecidableEq, Repr

/-- Source: DL 542/1979 [anexo] art. 32 n.º 2 (vigor 1900-01-01). How the director of an ME kindergarten is chosen, by number of educators. -/
def directorMode (educators : Nat) : DirectorMode :=
  match educators with
  | 0 => .none
  | 1 => .soleEducator
  | 2 => .appointedByDistrict
  | _ => .electedSecretBallot

/-- Source: DL 542/1979 [anexo] art. 32 n.º 3 (vigor 1900-01-01). Mandate of two years. -/
def mandateYears : Nat := 2

/-- Source: DL 542/1979 [anexo] art. 32 n.º 3 (vigor 1900-01-01). Renewal for an equal period is allowed only in case a) (sole educator). -/
def mayRenew (m : DirectorMode) : Bool := m == .soleEducator

theorem renew_iff_one (n : Nat) : mayRenew (directorMode n) = true ↔ n = 1 := by
  match n with
  | 0 => decide
  | 1 => decide
  | 2 => decide
  | k + 3 => simp [mayRenew, directorMode]

/-! ## Art. 39 — pedagogical council -/

/-- Source: DL 542/1979 [anexo] art. 39 n.º 1 (vigor 1900-01-01). An extraordinary meeting is held when the president convenes it or a majority of members requests it. -/
def extraordinaryMeeting (presidentConvenes : Bool) (requesters members : Nat) : Bool :=
  presidentConvenes || decide (2 * requesters > members)

/-- Source: DL 542/1979 [anexo] art. 39 n.º 1 (vigor 1900-01-01). Ordinary meetings: one per month of the activity period. -/
def ordinaryMeetings (activityMonths : Nat) : Nat := activityMonths

/-- Source: DL 542/1979 [anexo] art. 39 n.º 2 (vigor 1900-01-01). A proposal passes by majority of votes cast; on a tie the president's casting vote decides. -/
def passes (yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (yes > no) || (decide (yes = no) && presidentYes)

/-- The casting vote makes every vote decisive: a proposal and its negation never both pass nor both fail. -/
theorem passes_decisive (y n : Nat) (p : Bool) : passes y n p = !passes n y (!p) := by
  unfold passes
  rcases Nat.lt_trichotomy y n with h | h | h
  · have : ¬ n < y := by omega
    have : y ≠ n := by omega
    cases p <;> simp_all
  · subst h; cases p <;> simp
  · have : ¬ y < n := by omega
    have : y ≠ n := by omega
    cases p <;> simp_all <;> omega

/-- Half the members requesting is not enough when the president does not convene. -/
theorem half_not_enough (k : Nat) : extraordinaryMeeting false k (2 * k) = false := by
  simp [extraordinaryMeeting]

/-! ## Art. 45 — educator qualifications -/

/-- Source: DL 542/1979 [anexo] art. 45 n.º 1-2 (vigor 1900-01-01). Qualified: official course of ≥ 3 years including teaching practice, or diploma from a private school teaching under art. 1 of Decreto 78/78 (input). -/
def qualified (officialCourse : Bool) (courseYears : Nat) (includesPractice : Bool)
    (privateSchoolDecreto78 : Bool) : Bool :=
  (officialCourse && decide (3 ≤ courseYears) && includesPractice) || privateSchoolDecreto78

/-! ## Art. 46 — single staff list -/

/-- Source: DL 542/1979 [anexo] art. 46 n.º 2 (vigor 1900-01-01). The decree-law on the single staff list is due within 30 days after the statute's entry into force (input). -/
def staffDecreeDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-- Source: DL 542/1979 [anexo] art. 46 n.º 2 (vigor 1900-01-01). Publication on `d` is timely iff on or before the deadline. -/
def staffDecreeOnTime (entryIntoForce d : Date) : Bool :=
  decide (d.toDays ≤ (staffDecreeDeadline entryIntoForce).toDays)

/-! ## Art. 47 — weekly schedule -/

/-- Source: DL 542/1979 [anexo] art. 47 n.º 1-2 (vigor 1900-01-01). A weekly schedule is lawful if it is 30 direct + 6 other hours, or any other organisation set by the Minister when justified by the attendance regimes or network tasks (input). -/
def scheduleOk (directHours otherHours : Nat) (ministerialOrder justified : Bool) : Bool :=
  (decide (directHours = 30) && decide (otherHours = 6)) || (ministerialOrder && justified)

/-- Without a justified ministerial order, the only lawful week is 30 + 6 = 36 hours. -/
theorem default_week_36 (d o : Nat) (h : scheduleOk d o false false = true) : d + o = 36 := by
  simp [scheduleOk] at h; omega

end Law.Acts.DL_542_1979.P007
