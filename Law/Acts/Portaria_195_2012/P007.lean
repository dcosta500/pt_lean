import Law.Common

/-!
# Portaria 195/2012 (regulation of the 2012 national contest for access to public higher education),
batch Portaria_195_2012_007

All articles are in `[anexo]` (the Regulamento). The whole regulation is written for the 2012 contest
(art. 62 closes «o processo de colocação no ensino superior público em 2012»; art. 13 n.º 1 b) fixes the age
date «31 de dezembro de 2012»; art. 55 «no ano de 2012»), so every rule below is spent; it is formalized as the
rule it states for that contest.

## Articles formalized
* art. 4: general conditions to enter the contest (secondary course completed by school year 2011-2012; proof of
  capacity).
* art. 7 n.º 1: conditions for applying to an institution/course pair (entrance exams taken, per-exam minimum,
  prerequisites if fixed, minimum application grade).
* art. 9 n.º 2: additional places for holders of a secondary course with a final grade.
* art. 10: the five special quotas, their rounding (n.º 3) and the general quota as the difference (n.º 4).
* art. 11: Azores/Madeira quota eligibility (n.º 1 and n.º 2 routes), priority of n.º 1 over n.º 2 (n.º 3),
  option-order condition for congener courses of the regional universities (n.ºs 4–7).
* art. 13: emigrant / family definitions (incl. age ≤ 25 on 2012-12-31 and de facto union) and quota conditions
  (n.º 2), with the neighbouring-country substitution of n.º 3 decided by the DG (n.º 4).
* art. 14: military-contract quota (≥ 2 years of service; after cessation, no more time elapsed than served).
* arts. 16, 17: regional priority in 50 % of the places of each course of the Universities of the Azores /
  Madeira listed before any other option.
* art. 18: polytechnic regional preference (≤ 50 %), conditions of n.º 5, alternatives of n.ºs 6–7 subject to
  the DG decision (n.º 8).
* art. 19: polytechnic qualification preference (≤ 30 %), course list of n.º 1, the ENES-form rule of n.º 3.
* art. 32: changing / annulling the application (until the end of the period; the 3-working-day window of n.º 2;
  n.º 6 closing rule).
* art. 34: application grade formula, rounding to tenths half-up (n.º 1), prerequisite variant (n.º 2),
  intermediate values unrounded (n.º 3).
* art. 35: secondary grade S (n.ºs 1, 4, 6; the other cases take a converted value as input).
* art. 41: liminary rejection of complaints (n.º 5), 7 days to enrol after notification (n.º 7), 3-working-day
  window after late decisions (n.º 8).
* art. 43: places for the 2.ª fase (n.ºs 1–2).
* art. 48: places for the 3.ª fase (n.ºs 1–2).
* art. 55: exchange of places (permuta): 15 days from the later enrolment, mutual conditions a)–e), n.º 5.

## Left out
Triaged (see results/triage/Portaria_195_2012_007.jsonl): arts. 5, 8, 25, 54, 62.

## Modelling choices and readings
* Grades: art. 34 works in hundredths of the 0–200 scale (exact, n.º 3) and rounds the result to tenths
  half-up («considerando como uma décima o valor não inferior a 0,05»). Weights are milli-percent (`Rate`).
* Art. 10 n.º 3 a) «parte decimal maior ou igual a 5» is read as "first decimal digit ≥ 5", i.e. fractional part
  ≥ 0,5 (a decimal part cannot be ≥ 5 as a number). The article does not say what happens to a value ≥ 0,5 whose
  fractional part is < 0,5; it is read as truncated (the only reading producing an integer).
  For the disability quota the maximum (2 % or two places) is taken first and then rounded.
* Durations of art. 13 and art. 14 («dois anos») are in whole months (24); date periods of arts. 11, 13 n.º 2 b)
  and 18 compare calendar dates shifted by whole years (`key + 10000·n`).
* Working days (arts. 32, 41): Monday–Friday minus a holiday predicate (input). «até três dias úteis após a
  respetiva divulgação» is read as an inclusive deadline on the 3rd working day after disclosure.
* Art. 11 n.ºs 5/7 «quando não reúnam ... as condições a que se referem as alíneas b) e d)» is read as failing at
  least one of them (`!(b && d)`); the stricter reading (failing both) is not used.
* Arts. 16/17 «em 50 % do número de vagas»: the article does not say how to round an odd number of places;
  `regionalPriorityShareOk` admits k prioritised places iff 2k ≤ places (no rounding up).
* Art. 18 n.º 6 («embora não satisfazendo o disposto na alínea c) do número anterior») is read as replacing
  only n.º 5 c); n.º 5 a) and b) remain required. Same for the n.º 7 route.
* Art. 19 n.º 3 read literally: with two qualifying courses, only the course on the ENES 2012 form counts
  (`enes_course_decides`).
* Art. 34: that the weights add up to 100 % is not stated in this article; `nota_le_200` assumes it.
* Art. 55 n.º 5: the threshold is the last placed in the general quota (or the single quota, 2.ª/3.ª fases), in
  the phase of the student freeing the place; it is an input.

## Notes (not findings)
* Art. 35 n.º 4 writes the formula «(0,6 x Sa) + (0,4 x Sb) x 10». With the usual precedence this is
  0,6·Sa + 4·Sb, whose maximum is 92, not 200 (`art35_literal_max_92`, `art35_readings_differ`). The intended
  ((0,6·Sa) + (0,4·Sb))·10 is formalized (`sTwoCycle`); this is a notation slip.
* Art. 43 n.º 2 tests (VS1 + VSCE + VSM − VE − VR), leaving out VL, whereas art. 48 n.º 2 tests
  (VS2 + VSM2 + VL2 − VE2 − VR2) including VL2. Read literally, art. 43 n.º 2 sets the number to one even when
  VL would make the n.º 1 sum larger (`art43_vl_ignored_by_n2`). VL arises during the 2.ª fase itself, so this
  is plausibly deliberate (the test is run before recolocation); noted only.
* Art. 43/48: when VS1 = 0 (resp. VS2 = 0) the n.º 1 difference can be negative (VE, VR deducted); the
  regulation gives no floor. `phase2Vagas` keeps the literal value; `phase2VagasEff` floors at 0.
* Art. 48 n.º 2 uses VS2 (all leftover places) even when the institution chose under n.º 1 a) to offer none of
  them; `phase3Vagas` takes the n.º 2 test on the literal VS2 (`art48_one_place_despite_opt_out`).
* Art. 32 n.º 6 «salvo nos termos do n.º 2»: n.º 2 covers only submitting and changing, so annulment after the
  period is never possible.
* Art. 10 n.º 4: with exactly 6 places the general quota is zero (`general_quota_zero_at_six`). This
  is not a finding: the special quotas fit in the places fixed, and the special places left over are
  added to the general quota (art. 37 n.º 1 i)).

## Findings
* art. 10 n.ºs 2–4: every special quota is at least one place (n.º 3 b) «Assume o valor 1 se for
  inferior a 0,5» and n.º 3 a)), and the disability quota is at least «duas vagas», so the special
  quotas always take at least 6 places (`special_quotas_ge_six`). For a pair with fewer than 6
  places in the 1.ª fase, n.º 4 («a diferença entre o número de vagas fixadas para a 1.ª fase e as
  vagas afetadas aos contingentes especiais») gives a negative general quota
  (`general_quota_negative_below_six`). Nothing in arts. 15, 37 or 38 caps the special quotas at the
  places fixed.
-/

namespace Law.Acts.Portaria_195_2012.P007

open Law

/-! ## Calendar helpers -/

/-- Whole-year shift comparison: `now` is at least `n` years after `past` (calendar-day comparison). -/
def atLeastYearsAfter (past now : Date) (n : Nat) : Bool := decide (past.key + 10000 * n ≤ now.key)

/-- `now` is less than `n` years after `past`. -/
def lessThanYearsAfter (past now : Date) (n : Nat) : Bool := decide (now.key < past.key + 10000 * n)

/-- Monday–Friday and not a holiday. -/
def isWorkingDay (holiday : Date → Bool) (d : Date) : Bool := decide (d.weekday < 5) && !holiday d

/-- First working day strictly after `d` (searches at most 31 days; holidays never fill a month). -/
def nextWorkingDay (holiday : Date → Bool) (d : Date) : Date :=
  go 31 (d.addDays 1)
where
  go : Nat → Date → Date
    | 0, x => x
    | f + 1, x => if isWorkingDay holiday x then x else go f (x.addDays 1)

/-- The `n`-th working day after `d`. -/
def addWorkingDays (holiday : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => nextWorkingDay holiday (addWorkingDays holiday d n)

/-! ## Art. 4 — general conditions -/

/-- Source: Portaria 195/2012 [anexo] art. 4 (vigor 1900-01-01). May enter the contest iff a secondary course (or
legal equivalent) was completed by school year 2011-2012 inclusive (school year identified by its starting year)
and capacity for higher education is proved. -/
def mayEnterContest (secondaryCompleted : Bool) (completionSchoolYearStart : Nat) (capacityProved : Bool) : Bool :=
  secondaryCompleted && decide (completionSchoolYearStart ≤ 2011) && capacityProved

/-! ## Art. 7 — conditions for each institution/course pair -/

/-- One entrance exam fixed for the pair: the candidate's grade (if taken, integer 0–200) and the minimum. -/
structure EntranceExam where
  grade : Option Nat
  minimum : Nat

/-- Source: Portaria 195/2012 [anexo] art. 7 n.º 1 a)-b) (vigor 1900-01-01). Exam taken and minimum reached. -/
def EntranceExam.ok (e : EntranceExam) : Bool :=
  match e.grade with
  | some g => decide (e.minimum ≤ g)
  | none => false

/-- Source: Portaria 195/2012 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Cumulative conditions a)–d): every fixed exam
taken with its minimum, prerequisites met when fixed, application grade (tenths) at least the pair's minimum. -/
def mayApplyToPair (exams : List EntranceExam) (prereqFixed prereqMet : Bool) (nota notaMin : Nat) : Bool :=
  exams.all EntranceExam.ok && (!prereqFixed || prereqMet) && decide (notaMin ≤ nota)

/-! ## Art. 9 n.º 2 — additional places -/

/-- Source: Portaria 195/2012 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Once all places are filled, as many additional
places (reserved to holders of a secondary course with a final grade) as candidates without a final grade placed. -/
def additionalPlaces (allPlacesFilled : Bool) (placedWithoutFinalGrade : Nat) : Nat :=
  if allPlacesFilled then placedWithoutFinalGrade else 0

/-! ## Art. 10 — quotas -/

/-- Source: Portaria 195/2012 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Rounding of the value `num / den`: 1 if below
0,5 (b); up if the fractional part is ≥ 0,5 (a); otherwise truncated. -/
def roundQuota (num den : Nat) : Nat :=
  if 2 * num < den then 1
  else if den ≤ 2 * (num % den) then num / den + 1 else num / den

/-- Quota rates (milli-percent). -/
inductive SpecialQuota | azores | madeira | emigrants | military | disability
  deriving DecidableEq, Repr

/-- Source: Portaria 195/2012 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Rates: Azores 3,5 %, Madeira 3,5 %, emigrants
7 %, military 2,5 %, disability 2 % (with a two-place floor, see `specialQuotaPlaces`). -/
def quotaRate : SpecialQuota → Nat
  | .azores => 3500
  | .madeira => 3500
  | .emigrants => 7000
  | .military => 2500
  | .disability => 2000

/-- Source: Portaria 195/2012 [anexo] art. 10 n.ºs 2-3 (vigor 1900-01-01). Places of a special quota for `v` places
fixed for the 1.ª fase; disability takes the larger of 2 % and two places, then rounds. -/
def specialQuotaPlaces (q : SpecialQuota) (v : Nat) : Nat :=
  let num := quotaRate q * v
  match q with
  | .disability => roundQuota (max num (2 * 100000)) 100000
  | _ => roundQuota num 100000

/-- Sum of the five special quotas. -/
def specialTotal (v : Nat) : Nat :=
  specialQuotaPlaces .azores v + specialQuotaPlaces .madeira v + specialQuotaPlaces .emigrants v +
  specialQuotaPlaces .military v + specialQuotaPlaces .disability v

/-- Source: Portaria 195/2012 [anexo] art. 10 n.º 4 (vigor 1900-01-01). General quota = places fixed − special quotas
(integer, as written: it can be negative). -/
def generalQuota (v : Nat) : Int := (v : Int) - (specialTotal v : Int)

theorem roundQuota_pos (num den : Nat) : 1 ≤ roundQuota num den := by
  unfold roundQuota
  split
  · omega
  · split
    · exact Nat.le_add_left 1 _
    · have hm := Nat.mod_add_div num den
      rcases Nat.eq_zero_or_pos (num / den) with h0 | h0
      · rw [h0] at hm; simp at hm; omega
      · omega

theorem roundQuota_ge_two (num : Nat) (h : 2 * 100000 ≤ num) : 2 ≤ roundQuota num 100000 := by
  unfold roundQuota
  have : 2 ≤ num / 100000 := (Nat.le_div_iff_mul_le (by decide)).2 (by omega)
  split
  · omega
  · split <;> omega

/-- Every special quota has at least one place and the disability quota at least two. -/
theorem special_quotas_ge_six (v : Nat) : 6 ≤ specialTotal v := by
  have h1 := roundQuota_pos (3500 * v) 100000
  have h3 := roundQuota_pos (7000 * v) 100000
  have h4 := roundQuota_pos (2500 * v) 100000
  have h5 := roundQuota_ge_two (max (2000 * v) (2 * 100000)) (Nat.le_max_right _ _)
  simp only [specialTotal, specialQuotaPlaces, quotaRate]
  omega

/-- Finding: fewer than 6 places ⇒ negative general quota. -/
theorem general_quota_negative_below_six (v : Nat) (h : v < 6) : generalQuota v < 0 := by
  have := special_quotas_ge_six v
  unfold generalQuota; omega

/-- With exactly 6 places the general quota is empty: 1 + 1 + 1 + 1 + 2. Not a finding, because the
special quotas fit in the places fixed. -/
theorem general_quota_zero_at_six : generalQuota 6 = 0 := by decide

/-- Example: 3 places give a general quota of −3. -/
example : generalQuota 3 = -3 := by decide

/-- The 100-place pair: 4 + 4 + 7 + 3 + 2 = 20 special, 80 general (3,5 → 4 and 2,5 → 3 by n.º 3 a)). -/
example : specialTotal 100 = 20 ∧ generalQuota 100 = 80 := by decide

/-! ## Art. 11 — Azores / Madeira quotas -/

/-- Facts relevant to the regional quota of one Autonomous Region. -/
structure RegionalApplicant where
  applicationDate : Date
  /-- start of the current permanent residence in the Region (n.º 1 a)) -/
  residenceStart : Date
  /-- enrolled, attended and completed the secondary course in the Region during that period (n.º 1 b)) -/
  secondaryInRegionDuringPeriod : Bool
  everEnrolledPublicHE : Bool
  /-- n.º 2 a): child or ward of one of the listed public servants -/
  childOfListedServant : Bool
  /-- n.º 2 b): date residence moved out, if it did, and whether because of the parent's posting -/
  moveDate : Option Date
  movedBecauseOfPosting : Bool
  /-- n.º 2 c): start of residence in the Region before the move, and enrolment in secondary there -/
  residenceStartBeforeMove : Date
  enrolledSecondaryInRegion : Bool

inductive RegionalRoute | n1 | n2
  deriving DecidableEq, Repr

/-- Source: Portaria 195/2012 [anexo] art. 11 n.º 1 (vigor 1900-01-01). ≥ 3 years' permanent residence at the
application date, secondary course in the Region in that period, never enrolled in public higher education. -/
def regionalN1 (a : RegionalApplicant) : Bool :=
  atLeastYearsAfter a.residenceStart a.applicationDate 3 && a.secondaryInRegionDuringPeriod &&
  !a.everEnrolledPublicHE

/-- Source: Portaria 195/2012 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Child of listed servant, moved out less than
2 years ago because of the posting, ≥ 3 years' residence in the Region at the move with secondary enrolment there,
never enrolled in public higher education. -/
def regionalN2 (a : RegionalApplicant) : Bool :=
  match a.moveDate with
  | none => false
  | some m =>
    a.childOfListedServant && lessThanYearsAfter m a.applicationDate 2 && a.movedBecauseOfPosting &&
    atLeastYearsAfter a.residenceStartBeforeMove m 3 && a.enrolledSecondaryInRegion && !a.everEnrolledPublicHE

/-- Source: Portaria 195/2012 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Route used; n.º 1 candidates rank before n.º 2
candidates in placement. -/
def regionalRoute (a : RegionalApplicant) : Option RegionalRoute :=
  if regionalN1 a then some .n1 else if regionalN2 a then some .n2 else none

/-- Placement priority class within the regional quota (lower = earlier). -/
def regionalPriority : RegionalRoute → Nat
  | .n1 => 0
  | .n2 => 1

/-- Source: Portaria 195/2012 [anexo] art. 11 n.ºs 4-7 (vigor 1900-01-01). A regional-quota option at a congener of a
course of the regional university is allowed if the university's course was listed before it, or the candidate does
not meet art. 7 n.º 1 b) and d) for the university's course (read: fails at least one). -/
def congenerOptionAllowed (universityCourseListedBefore meetsExamMinima meetsNotaMinimum : Bool) : Bool :=
  universityCourseListedBefore || !(meetsExamMinima && meetsNotaMinimum)

/-- Both routes require never having enrolled in public higher education. -/
theorem regional_requires_never_enrolled (a : RegionalApplicant) (h : (regionalRoute a).isSome) :
    a.everEnrolledPublicHE = false := by
  cases he : a.everEnrolledPublicHE
  · rfl
  · exfalso
    unfold regionalRoute regionalN1 regionalN2 at h
    cases hm : a.moveDate <;> simp_all

/-! ## Art. 13 — emigrants and family members -/

/-- Family relation to the emigrant (art. 13 n.º 1 b)-c)). -/
inductive Relation
  | spouse
  | lineal (degree : Nat)
  | collateral (degree : Nat)
  | deFactoOrCommonEconomy
  | other
  deriving DecidableEq, Repr

/-- Full years of age on `d`. -/
def ageOn (birth d : Date) : Nat :=
  d.y - birth.y - (if d.m * 100 + d.d < birth.m * 100 + birth.d then 1 else 0)

/-- Source: Portaria 195/2012 [anexo] art. 13 n.º 1 a) (vigor 1900-01-01). Portuguese national with ≥ 2 years
(24 months) of permanent residence abroad with paid activity. -/
def isEmigrant (national : Bool) (monthsAbroadWorking : Nat) : Bool :=
  national && decide (24 ≤ monthsAbroadWorking)

/-- Source: Portaria 195/2012 [anexo] art. 13 n.º 1 b)-c) (vigor 1900-01-01). Spouse, lineal relative any degree,
collateral up to 3rd degree, or de facto / common-economy partner, who lived abroad with the emigrant ≥ 24 months
and is not older than 25 on 2012-12-31. -/
def isFamilyMember (r : Relation) (monthsLivedWith : Nat) (birth : Date) : Bool :=
  let relOk := match r with
    | .spouse | .lineal _ | .deFactoOrCommonEconomy => true
    | .collateral k => decide (k ≤ 3)
    | .other => false
  relOk && decide (24 ≤ monthsLivedWith) && decide (ageOn birth ⟨2012, 12, 31⟩ ≤ 25)

/-- Inputs for the emigrant quota. -/
structure EmigrantApplicant where
  emigrantOrFamily : Bool
  /-- date of return to Portugal (`none`: not yet returned) -/
  returnDate : Option Date
  applicationDate : Date
  /-- n.º 2 c) ca)/cb): diploma obtained in the country of residence -/
  diplomaInResidenceCountry : Bool
  /-- n.º 3: diploma in a neighbouring country, consular proof of both a) and b), and DG grant (n.º 4) -/
  diplomaInNeighbour : Bool
  consularProofProximity : Bool
  consularProofTransport : Bool
  dgGranted : Bool
  monthsAbroadAtCompletion : Nat
  holdsHigherDegree : Bool

/-- Source: Portaria 195/2012 [anexo] art. 13 n.ºs 2-4 (vigor 1900-01-01). Conditions a)–e); c) may be replaced (on
request, DG decision) by a diploma from a neighbouring country with consular proof of both reasons. Application at
most 3 years after return (no limit while still abroad). -/
def emigrantQuotaEligible (e : EmigrantApplicant) : Bool :=
  let cOk := e.diplomaInResidenceCountry ||
    (e.diplomaInNeighbour && e.consularProofProximity && e.consularProofTransport && e.dgGranted)
  let timely := match e.returnDate with
    | none => true
    | some r => decide (e.applicationDate.key ≤ r.key + 30000)
  e.emigrantOrFamily && timely && cOk &&
  decide (24 ≤ e.monthsAbroadAtCompletion) && !e.holdsHigherDegree

/-- The age limit bites on birth dates: born 1987-01-01 is 25 on 2012-12-31 (eligible); born 1986-12-31 is 26. -/
example : isFamilyMember .spouse 24 ⟨1987, 1, 1⟩ = true ∧ isFamilyMember .spouse 24 ⟨1986, 12, 31⟩ = false := by
  decide

/-! ## Art. 14 — military contract quota -/

/-- Source: Portaria 195/2012 [anexo] art. 14 (vigor 1900-01-01). At application: ≥ 2 years (24 months) of effective
service under contract, either still serving or with no more time since cessation than time served; never enrolled
in public higher education. -/
def militaryQuotaEligible (monthsServed : Nat) (monthsSinceCessation : Option Nat) (everEnrolledPublicHE : Bool) :
    Bool :=
  let serviceOk := match monthsSinceCessation with
    | none => true
    | some s => decide (s ≤ monthsServed)
  decide (24 ≤ monthsServed) && serviceOk && !everEnrolledPublicHE

/-- More service never hurts: eligibility is monotone in months served. -/
theorem military_monotone (m m' : Nat) (s : Option Nat) (e : Bool) (h : m ≤ m')
    (hm : militaryQuotaEligible m s e = true) : militaryQuotaEligible m' s e = true := by
  unfold militaryQuotaEligible at *
  cases s <;> simp_all <;> omega

/-! ## Arts. 16, 17 — regional priority at the Universities of the Azores and Madeira -/

/-- Source: Portaria 195/2012 [anexo] art. 16 (vigor 1900-01-01); Portaria 195/2012 [anexo] art. 17 (vigor 1900-01-01).
A candidate eligible for the regional quota has priority for a course of the regional university only if it lies in
the initial run of options that are all courses of that university («antes de quaisquer outros»). -/
def regionalUniversityPriority (quotaEligible : Bool) (options : List Nat) (isUniversityCourse : Nat → Bool)
    (course : Nat) : Bool :=
  quotaEligible && isUniversityCourse course && (options.takeWhile isUniversityCourse).contains course

/-- Source: Portaria 195/2012 [anexo] art. 16 (vigor 1900-01-01); Portaria 195/2012 [anexo] art. 17 (vigor 1900-01-01).
At most 50 % of the places fixed for the course go to the priority (no rounding up). -/
def regionalPriorityShareOk (prioritised places : Nat) : Bool := decide (2 * prioritised ≤ places)

/-- One non-university option first removes the priority from every later university course. -/
example : regionalUniversityPriority true [9, 1] (fun c => c < 5) 1 = false ∧
    regionalUniversityPriority true [1, 9] (fun c => c < 5) 1 = true := by decide

/-! ## Art. 18 — polytechnic regional preferences -/

/-- Inputs for the regional preference on one pair. -/
structure RegionalPrefApplicant where
  /-- n.º 5 a): expressly indicated on the online form -/
  indicated : Bool
  /-- n.º 5 b): preference pairs listed first and consecutively -/
  listedFirstWithoutGap : Bool
  /-- n.º 5 c): enrolled in and completed 11.º and 12.º in the area of influence -/
  grades11and12InArea : Bool
  /-- n.º 6 -/
  childOfListedServant : Bool
  movedLessThan2YearsAgoByPosting : Bool
  resided2YearsInAreaBeforeMoveWithSecondary : Bool
  /-- n.º 7 -/
  residesInNeighbouringLocality : Bool
  provenProximityAndTransport : Bool
  /-- n.º 8: DG decision on the n.º 6/7 request -/
  dgGranted : Bool

/-- Source: Portaria 195/2012 [anexo] art. 18 n.ºs 5-8 (vigor 1900-01-01). Benefits from the regional preference:
n.º 5 a) and b), plus either n.º 5 c), or n.º 6 a)–c) / n.º 7 recognised by the DG (n.º 8). -/
def regionalPreference (a : RegionalPrefApplicant) : Bool :=
  let n6 := a.childOfListedServant && a.movedLessThan2YearsAgoByPosting && a.resided2YearsInAreaBeforeMoveWithSecondary
  let n7 := a.residesInNeighbouringLocality && a.provenProximityAndTransport
  a.indicated && a.listedFirstWithoutGap && (a.grades11and12InArea || ((n6 || n7) && a.dgGranted))

/-- Source: Portaria 195/2012 [anexo] art. 18 n.ºs 1, 4 (vigor 1900-01-01). The share fixed by the institution is at
most 50 % of the pair's places; `k` places may be prioritised iff k ≤ share × places. -/
def regionalPrefShareOk (share : Rate) (k places : Nat) : Bool :=
  decide (share ≤ 50000) && decide ((k : Int) * 100000 ≤ share * places)

/-! ## Art. 19 — polytechnic qualification preferences -/

/-- Secondary course families of art. 19 n.º 1 a)–f), plus any other. -/
inductive CourseFamily
  | technologicalArtisticProfessional74_2004 | professionalSchools | apprenticeship
  | technologicalArtistic286_89 | technicalProfessional | professional12th | other
  deriving DecidableEq, Repr

/-- Source: Portaria 195/2012 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Course families that can give the
preference. -/
def canGivePreference : CourseFamily → Bool
  | .other => false
  | _ => true

/-- Source: Portaria 195/2012 [anexo] art. 19 n.ºs 1-3 (vigor 1900-01-01). Qualification preference for a pair: the
course on the ENES 2012 form (n.º 3, when several qualify) must be of a family in n.º 1 and accepted by the pair
(n.º 2). -/
def qualificationPreference (enesCourse : CourseFamily) (acceptedByPair : CourseFamily → Bool) : Bool :=
  canGivePreference enesCourse && acceptedByPair enesCourse

/-- Source: Portaria 195/2012 [anexo] art. 19 n.ºs 1-2 (vigor 1900-01-01). Share ≤ 30 %; k ≤ share × places. -/
def qualificationShareOk (share : Rate) (k places : Nat) : Bool :=
  decide (share ≤ 30000) && decide ((k : Int) * 100000 ≤ share * places)

/-- Read literally, n.º 3 makes the ENES course decisive: holding another accepted course does not help. -/
theorem enes_course_decides (accepted : CourseFamily → Bool) (enes : CourseFamily) (h : accepted enes = false) :
    qualificationPreference enes accepted = false := by
  simp [qualificationPreference, h]

/-! ## Art. 32 — changing and annulling the application -/

/-- Source: Portaria 195/2012 [anexo] art. 32 n.ºs 1, 2, 6 (vigor 1900-01-01). Submitting / changing is allowed until
the end of the application period, or — when a review/complaint result changing a grade is disclosed after that end —
until the 3rd working day after disclosure. -/
def maySubmitOrChange (holiday : Date → Bool) (now periodEnd : Date) (lateGradeChangeDisclosed : Option Date) : Bool :=
  decide (now ≤ periodEnd) ||
  match lateGradeChangeDisclosed with
  | some d => decide (periodEnd < d) && decide (now ≤ addWorkingDays holiday d 3)
  | none => false

/-- Source: Portaria 195/2012 [anexo] art. 32 n.ºs 4, 6 (vigor 1900-01-01). Annulment only until the end of the
period. -/
def mayAnnul (now periodEnd : Date) : Bool := decide (now ≤ periodEnd)

/-- Source: Portaria 195/2012 [anexo] art. 32 n.º 1 (vigor 1900-01-01). Only the last application submitted counts. -/
def applicationConsidered {α} (submissions : List α) : Option α := submissions.getLast?

/-- Disclosure on Friday 2012-07-27: the window runs to Wednesday 2012-08-01 (no holidays). -/
example : addWorkingDays (fun _ => false) ⟨2012, 7, 27⟩ 3 = ⟨2012, 8, 1⟩ := by decide +kernel

/-! ## Art. 34 — application grade -/

/-- Inputs, all in hundredths of the 0–200 scale; weights in milli-percent. -/
structure GradeInputs where
  s : Nat
  ps : Nat
  /-- (exam grade × 100, weight) for each entrance exam -/
  exams : List (Nat × Nat)
  /-- (prerequisite grade × 100, weight), if a selection/seriation prerequisite is required (n.º 2) -/
  prereq : Option (Nat × Nat)

/-- Source: Portaria 195/2012 [anexo] art. 34 n.ºs 1-2 (vigor 1900-01-01). Admissible shapes: 1–3 exams; with a
prerequisite, 1–2 exams. -/
def GradeInputs.shapeOk (g : GradeInputs) : Bool :=
  match g.prereq with
  | none => decide (1 ≤ g.exams.length) && decide (g.exams.length ≤ 3)
  | some _ => decide (1 ≤ g.exams.length) && decide (g.exams.length ≤ 2)

/-- All weighted terms. -/
def GradeInputs.terms (g : GradeInputs) : List (Nat × Nat) :=
  (g.s, g.ps) :: g.exams ++ g.prereq.toList

def weighted : List (Nat × Nat) → Nat
  | [] => 0
  | p :: l => p.1 * p.2 + weighted l

def weightSum : List (Nat × Nat) → Nat
  | [] => 0
  | p :: l => p.2 + weightSum l

/-- Source: Portaria 195/2012 [anexo] art. 34 n.ºs 1-3 (vigor 1900-01-01). Application grade in tenths of the 0–200
scale: exact weighted sum (n.º 3), rounded to tenths with 0,05 counting as a tenth (half-up). -/
def notaCandidatura (g : GradeInputs) : Nat := (weighted g.terms + 500000) / 1000000

theorem weighted_le (M : Nat) : ∀ l : List (Nat × Nat), (∀ p ∈ l, p.1 ≤ M) → weighted l ≤ M * weightSum l
  | [], _ => by simp [weighted, weightSum]
  | p :: l, h => by
    have ih := weighted_le M l (fun q hq => h q (List.mem_cons_of_mem _ hq))
    have hp : p.1 * p.2 ≤ M * p.2 := Nat.mul_le_mul_right _ (h p List.mem_cons_self)
    simp only [weighted, weightSum, Nat.mul_add]
    omega

/-- With weights adding to 100 % and every grade within 0–200, the grade stays within 0–200. -/
theorem nota_le_200 (g : GradeInputs) (hw : weightSum g.terms = 100000)
    (hb : ∀ p ∈ g.terms, p.1 ≤ 20000) : notaCandidatura g ≤ 2000 := by
  have := weighted_le 20000 g.terms hb
  rw [hw] at this
  unfold notaCandidatura
  have : weighted g.terms + 500000 < 2001 * 1000000 := by omega
  have := (Nat.div_lt_iff_lt_mul (by decide : 0 < 1000000)).2 this
  omega

/-- 0,05 rounds up: S = 150,0 (50 %), P = 141 (50 %) gives 145,5 exactly; S = 150,1 gives 145,55 → 145,6. -/
example : notaCandidatura ⟨15000, 50000, [(14100, 50000)], none⟩ = 1455 ∧
    notaCandidatura ⟨15010, 50000, [(14100, 50000)], none⟩ = 1456 := by decide

/-! ## Art. 35 — secondary grade S -/

/-- Source: Portaria 195/2012 [anexo] art. 35 n.º 1 (vigor 1900-01-01). Three-year single-cycle courses: final grade
(given in hundredths of the 0–20 scale) truncated to tenths, converted to 0–200; result in hundredths of 0–200. -/
def sSingleCycle (finalHundredths : Nat) : Nat := (finalHundredths / 10) * 100

/-- Source: Portaria 195/2012 [anexo] art. 35 n.ºs 4, 6 (vigor 1900-01-01). Two-cycle courses (Sa, Sb in tenths of
the 0–20 scale): ((0,6 × Sa) + (0,4 × Sb)) × 10, in hundredths of 0–200, exact; for emigrant-quota candidates with
the Portuguese 12.º only and without 10.º/11.º, Sa = Sb (n.º 6). -/
def sTwoCycle (sa sb : Nat) (emigrantWithOnly12th : Bool) : Nat :=
  let sa' := if emigrantWithOnly12th then sb else sa
  60 * sa' + 40 * sb

/-- Literal precedence reading of n.º 4, 0,6·Sa + 0,4·Sb·10, in the same units. -/
def sTwoCycleLiteral (sa sb : Nat) : Nat := 6 * sa + 40 * sb

theorem sTwoCycle_le_200 (sa sb : Nat) (b : Bool) (ha : sa ≤ 200) (hb : sb ≤ 200) : sTwoCycle sa sb b ≤ 20000 := by
  unfold sTwoCycle; cases b <;> simp <;> omega

/-- Under the literal reading the top grade (20/20 in both cycles) gives 92, not 200. -/
theorem art35_literal_max_92 : sTwoCycleLiteral 200 200 = 9200 := by decide

/-- The two readings differ exactly when Sa > 0. -/
theorem art35_readings_differ (sa sb : Nat) : sTwoCycle sa sb false = sTwoCycleLiteral sa sb ↔ sa = 0 := by
  unfold sTwoCycle sTwoCycleLiteral; simp; omega

/-! ## Art. 41 — complaints -/

/-- Source: Portaria 195/2012 [anexo] art. 41 n.º 5 (vigor 1900-01-01). Liminary rejection: complaint not reasoned, or
received after the deadline (date of delivery at a Gabinete, or postmark). -/
def complaintRejectedLiminarly (reasoned : Bool) (deliveryOrPostmark deadline : Date) : Bool :=
  !reasoned || decide (deadline < deliveryOrPostmark)

/-- Source: Portaria 195/2012 [anexo] art. 41 n.º 7 (vigor 1900-01-01). Enrolment within 7 days of receiving the
notification of the decision. -/
def enrolmentDeadlineAfterComplaint (notificationReceived : Date) : Date := notificationReceived.addDays 7

/-- Source: Portaria 195/2012 [anexo] art. 41 n.º 8 (vigor 1900-01-01). When a decision changing an exam or secondary
grade comes too late to be considered, changing / submitting is allowed until the 3rd working day after disclosure. -/
def lateDecisionWindowOpen (holiday : Date → Bool) (disclosed now : Date) : Bool :=
  decide (disclosed ≤ now) && decide (now ≤ addWorkingDays holiday disclosed 3)

/-! ## Arts. 43, 48 — places for the 2.ª and 3.ª fases -/

/-- Source: Portaria 195/2012 [anexo] art. 43 n.ºs 1-2 (vigor 1900-01-01). 2.ª fase places: VS1 + VSCE + VSM + VL −
VE − VR; if VS1 > 0 and VS1 + VSCE + VSM − VE − VR ≤ 0, one place. Literal integer value. -/
def phase2Vagas (vs1 vsce vsm vl ve vr : Int) : Int :=
  if 0 < vs1 ∧ vs1 + vsce + vsm - ve - vr ≤ 0 then 1 else vs1 + vsce + vsm + vl - ve - vr

/-- Source: Portaria 195/2012 [anexo] art. 43 n.ºs 1-2 (vigor 1900-01-01). Same, floored at zero. -/
def phase2VagasEff (vs1 vsce vsm vl ve vr : Int) : Int := max 0 (phase2Vagas vs1 vsce vsm vl ve vr)

/-- Source: Portaria 195/2012 [anexo] art. 48 n.ºs 1-2 (vigor 1900-01-01). 3.ª fase places: the part of VS2 the
institution offers (all, unless it opted out under n.º 1 a)) + VSM2 + VL2 − VE2 − VR2; if VS2 > 0 and
VS2 + VSM2 + VL2 − VE2 − VR2 ≤ 0, one place. -/
def phase3Vagas (vs2 vs2Offered vsm2 vl2 ve2 vr2 : Int) : Int :=
  if 0 < vs2 ∧ vs2 + vsm2 + vl2 - ve2 - vr2 ≤ 0 then 1 else vs2Offered + vsm2 + vl2 - ve2 - vr2

/-- The art. 43 n.º 2 test ignores VL: with VL = 5 the n.º 1 sum is 5, yet n.º 2 fixes one place. -/
theorem art43_vl_ignored_by_n2 : phase2Vagas 1 0 0 5 1 0 = 1 := by decide

/-- Art. 48 counts VL2 in its test: the analogous 3.ª-fase case gives the full sum. -/
example : phase3Vagas 1 1 0 5 1 0 = 5 := by decide

/-- Art. 48 n.º 2 on the literal VS2 gives one place even if the institution offered none of VS2. -/
theorem art48_one_place_despite_opt_out : phase3Vagas 2 0 0 0 3 0 = 1 := by decide

/-- With VS1 = 0 the literal n.º 1 value can be negative. -/
example : phase2Vagas 0 0 0 0 1 0 = -1 ∧ phase2VagasEff 0 0 0 0 1 0 = 0 := by decide

/-- Whenever the n.º 2 guard applies, the result is exactly one place. -/
theorem phase2_guard (vs1 vsce vsm vl ve vr : Int) (h1 : 0 < vs1) (h2 : vs1 + vsce + vsm - ve - vr ≤ 0) :
    phase2Vagas vs1 vsce vsm vl ve vr = 1 := by
  simp [phase2Vagas, h1, h2]

/-! ## Art. 55 — exchange of places -/

/-- One side's position for the exchange (conditions about the pair it wants to move to). -/
structure PermutaSide where
  enrolment : Date
  examsTaken : Bool
  examMinimaMet : Bool
  notaMinimumMet : Bool
  prereqsMetIfRequired : Bool
  nota : Nat
  /-- n.º 5: grade of the last placed in the general (or single) quota, in the phase of the other student -/
  lastPlacedTarget : Nat

/-- Source: Portaria 195/2012 [anexo] art. 55 n.º 1 a)-e), n.º 5 (vigor 1900-01-01). Conditions on one side. -/
def PermutaSide.ok (s : PermutaSide) : Bool :=
  s.examsTaken && s.examMinimaMet && s.notaMinimumMet && s.prereqsMetIfRequired && decide (s.lastPlacedTarget ≤ s.nota)

/-- Source: Portaria 195/2012 [anexo] art. 55 n.ºs 1-2 (vigor 1900-01-01). Request deadline: 15 days counted from the
later of the two enrolments. -/
def permutaDeadline (a b : PermutaSide) : Date :=
  if a.enrolment ≤ b.enrolment then b.enrolment.addDays 15 else a.enrolment.addDays 15

/-- Source: Portaria 195/2012 [anexo] art. 55 n.ºs 1-2, 6 (vigor 1900-01-01). Exchange may be authorised: both placed
through the 2012 national contest, the two pairs require the same entrance exams, request within the deadline, both
sides meet a)–e); authorisation is a joint decision of the two institutions (input). -/
def permutaAuthorisable (bothPlaced2012 sameExams : Bool) (request : Date) (a b : PermutaSide) : Bool :=
  bothPlaced2012 && sameExams && decide (request ≤ permutaDeadline a b) && a.ok && b.ok

end Law.Acts.Portaria_195_2012.P007
