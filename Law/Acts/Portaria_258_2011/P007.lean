import Law.Common

/-!
# Portaria n.º 258/2011 (Regulamento do Concurso Nacional de Acesso, 2011), batch 007

## Articles formalized
Art. 5 (general conditions to apply), art. 9 (1st-phase special contingents, n.º 3 rounding, general contingent),
art. 10 (Açores/Madeira contingents: eligibility, priority, congénere-course ordering), art. 12 (emigrant contingent:
definitions, eligibility, neighbouring-country substitute), art. 13 (contract-military contingent), arts. 15 and 16
(50 % regional priority at the Universities of the Açores / Madeira), art. 17 (regional preferences, cap 50 %),
art. 18 (qualification preferences, cap 30 %), art. 32 (alteration / annulment of the application), art. 34 (nota de
candidatura formula and rounding), art. 35 (secondary-school grade S), art. 41 (complaints, 7-day enrolment,
supervening grade changes), art. 56 n.º 2 (5 EUR fee), art. 57 (permuta).

## Modelling choices and readings
* Grades: S is carried in tenths of a point on the 0-200 scale (`S10`, 0..2000); exam grades P and the pre-requisite
  grade R are integers 0..200; weights are `Rate` (milli-percent, 100 % = 100000). The nota is returned in tenths
  (0..2000). Art. 34 n.º 3 (no intermediate rounding) is honoured by computing on an exact common numerator.
* Art. 35: secondary final grades Sa, Sb and the three-year final grade are in tenths of a point on the 0-20 scale
  (15,7 → 157). Conversions left to other norms (n.os 2, 4, 6) are inputs already in `S10`.
* Art. 9 n.º 3: the contingent value v = vagas × percentage. a) is read as round-half-up («parte decimal maior ou igual
  a 5» = at least 0,5); otherwise the value is rounded down; b) values below 0,5 become 1. For e), the rounding is
  applied to the larger of 2 % and two seats, which equals max(rounded 2 %, 2).
* Periods in years (arts. 10, 12, 13) compare the anniversary date (same day and month, `anniv`) with the reference
  date; day periods (arts. 41 n.º 7, 57) use calendar days (`Date.addDays`); the «dias úteis» of arts. 32 n.º 2 and
  41 n.º 8 are a count of working days supplied by the caller.
* The percentage of seats under arts. 15-18 is a cap («até um máximo de»); arts. 15/16 fix 50 % without saying how to
  round, so the check is `2 × priority seats ≤ vagas` (never more than half).
* Art. 10 n.os 5/7 «quando não reúnam ... as condições a que se referem as alíneas b) e d) do artigo 6.º» is read as
  failing at least one of them (`art10_n5_readings_differ` shows the «fails both» reading is narrower).
* Judgment calls (DG decisions on requerimentos, «fundamentada», proximity/transport motives) are `Bool` inputs.

## Notes (not findings)
* Art. 9 n.º 3 a) literally asks for a «parte decimal maior ou igual a 5», impossible for a fractional part below 1;
  read literally nothing is ever rounded up and values in [0,5; 1) would give 0 while smaller values give 1
  (`literal_rounding_not_monotone`). Taken as a slip for 0,5.
* Art. 35 n.º 3 prints «(0,6 x Sa) + (0,4 x Sb) x 10»; by operator precedence only the second term is scaled, which
  would put S at most at 92 on a 0-200 scale (`art35_literal_formula_off_scale`). The 0-200 scale of n.º 1 and
  art. 34 settles the intended (0,6 Sa + 0,4 Sb) × 10.
* Arts. 9 n.º 5, 15 n.º 2, 16 n.º 2, 17 n.º 10, 18 n.º 5 announce revision for 2012; the whole regulation governs the
  2011 contest only (art. 65 closes it).

## Findings
* `general_contingent_negative_below_six` / `special_contingents_ge_six`: art. 9 n.º 3 b) «Assume o
  valor 1 se for inferior a 0,5» together with n.º 2 e) «ou duas vagas» gives every course at least
  1+1+1+1+2 = 6 special seats, whatever its number of vacancies. For a course with fewer than 6
  first-phase vacancies the n.º 4 general contingent («diferença entre o número de vagas fixadas
  para a 1.ª fase e as vagas afectadas aos contingentes especiais») is negative: the special
  contingents exceed the vacancies. No other article read (arts. 8, 37, 38, 43) caps them or sets a
  minimum of vacancies per course; whether another act sets that minimum was not checked. The
  regulation governs only the contest for «o ano lectivo de 2011-2012» (art. 1).

## Left out
* Art. 61 (deadlines fixed by despacho) and art. 65 (closure of the 2011 process): triaged.
* Art. 56 n.º 1 (contents of the ficha individual) is a duty without a computable condition.
-/

namespace Law.Acts.Portaria_258_2011.P007

open Law

/-- Anniversary date: same day and month `n` years later (helper for «há, pelo menos, n anos»). -/
def anniv (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-- Age in completed years on `ref` of someone born on `birth`. -/
def ageOn (birth ref : Date) : Nat :=
  if ref.m < birth.m ∨ (ref.m = birth.m ∧ ref.d < birth.d) then
    ref.y - birth.y - 1 else ref.y - birth.y

/-! ## Art. 5 -/

/-- Source: Portaria 258/2011 [anexo] art. 5 (vigor 1900-01-01). May apply: secondary course (or legal equivalent)
completed by school year 2010-2011 inclusive (given by its starting year) and proof of capacity for higher
education. -/
def art5_mayApply (secondaryCompletedYearStart : Option Nat) (proofOfCapacity : Bool) : Bool :=
  match secondaryCompletedYearStart with
  | some y => decide (y ≤ 2010) && proofOfCapacity
  | none => false

/-! ## Art. 9: contingents -/

/-- Contingent percentages in milli-percent (art. 9 n.º 2). -/
inductive Contingent | acores | madeira | emigrantes | militares | deficiencia
  deriving DecidableEq, Repr

/-- Source: Portaria 258/2011 [anexo] art. 9 n.º 2 a)-e) (vigor 1900-01-01). Percentage of the 1st-phase vacancies of
each special contingent (milli-percent): 3,5 %, 3,5 %, 7 %, 2,5 %, 2 %. -/
def Contingent.rate : Contingent → Nat
  | .acores => 3500
  | .madeira => 3500
  | .emigrantes => 7000
  | .militares => 2500
  | .deficiencia => 2000

/-- Source: Portaria 258/2011 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Rounding of v = vagas × rate / 100000:
below 0,5 → 1 (b); otherwise round half up (a, read as «≥ 0,5»). -/
def roundContingent (vagas rate : Nat) : Nat :=
  if 2 * (vagas * rate) < 100000 then 1 else (2 * (vagas * rate) + 100000) / 200000

/-- Source: Portaria 258/2011 [anexo] art. 9 n.os 2-3 (vigor 1900-01-01). Seats of each special contingent; e) takes
the larger of 2 % and two seats. -/
def specialSeats (vagas : Nat) : Contingent → Nat
  | .deficiencia => max (roundContingent vagas Contingent.deficiencia.rate) 2
  | c => roundContingent vagas c.rate

/-- Total seats of the special contingents. -/
def specialTotal (vagas : Nat) : Nat :=
  specialSeats vagas .acores + specialSeats vagas .madeira + specialSeats vagas .emigrantes +
    specialSeats vagas .militares + specialSeats vagas .deficiencia

/-- Source: Portaria 258/2011 [anexo] art. 9 n.os 1, 4 (vigor 1900-01-01). General contingent = 1st-phase vacancies
minus the special contingents (an integer: it can be negative). -/
def generalContingent (vagas : Nat) : Int := (vagas : Int) - specialTotal vagas

theorem roundContingent_pos (vagas rate : Nat) : 1 ≤ roundContingent vagas rate := by
  unfold roundContingent
  generalize vagas * rate = n
  split <;> omega

/-- Every course gets at least 6 special-contingent seats, whatever its vacancies. -/
theorem special_contingents_ge_six (vagas : Nat) : 6 ≤ specialTotal vagas := by
  simp only [specialTotal, specialSeats]
  have h1 := roundContingent_pos vagas Contingent.acores.rate
  have h2 := roundContingent_pos vagas Contingent.madeira.rate
  have h3 := roundContingent_pos vagas Contingent.emigrantes.rate
  have h4 := roundContingent_pos vagas Contingent.militares.rate
  have h5 : 2 ≤ max (roundContingent vagas Contingent.deficiencia.rate) 2 := Nat.le_max_right _ _
  omega

/-- Finding: below 6 vacancies the general contingent of n.º 4 is negative. -/
theorem general_contingent_negative_below_six : ∀ v, v < 6 → generalContingent v < 0 := by
  decide

/-- At 6 vacancies every seat is special and the general contingent is empty. -/
theorem general_contingent_zero_at_six : generalContingent 6 = 0 := by decide

/-- From 6 vacancies on, the general contingent is non-negative: the defect is confined to courses below 6. -/
theorem general_contingent_nonneg_from_six (v : Nat) (h : 6 ≤ v) : 0 ≤ generalContingent v := by
  simp only [generalContingent, specialTotal, specialSeats, roundContingent, Contingent.rate, Nat.max_def]
  repeat' split
  all_goals omega

/-- Literal reading of n.º 3 a): «parte decimal ≥ 5» never holds, so nothing is rounded up (floor), with b) still
turning values below 0,5 into 1. -/
def roundLiteral (vagas rate : Nat) : Nat :=
  if 2 * (vagas * rate) < 100000 then 1 else (vagas * rate) / 100000

/-- Under the literal reading 14 vacancies give one Açores seat (0,49) but 15 give none (0,525). -/
theorem literal_rounding_not_monotone :
    roundLiteral 14 3500 = 1 ∧ roundLiteral 15 3500 = 0 ∧ roundContingent 15 3500 = 1 := by decide

/-! ## Art. 10: Açores / Madeira contingents -/

/-- Inputs for art. 10 n.º 1 (resident route). -/
structure RegionResident where
  applicationDate : Date
  residenceStart : Date            -- start of permanent residence in the region
  secondaryInRegionDuringPeriod : Bool  -- enrolled, attended and completed secondary in the region in that period
  everEnrolledPublicHE : Bool

/-- Source: Portaria 258/2011 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Eligible: ≥ 3 years' permanent residence in the
region at the application date, secondary course there in that period, never enrolled in public higher education. -/
def art10_n1 (r : RegionResident) : Bool :=
  decide (anniv r.residenceStart 3 ≤ r.applicationDate) && r.secondaryInRegionDuringPeriod && !r.everEnrolledPublicHE

/-- Inputs for art. 10 n.º 2 (displaced child of a public servant). -/
structure RegionDisplaced where
  applicationDate : Date
  childOfPublicServant : Bool   -- a): child/ward of official, magistrate, military, security forces...
  moveDate : Date               -- b): move outside the region because the parent was posted there
  moveCausedByPosting : Bool
  residenceStart : Date         -- c): permanent residence in the region before the move
  secondaryEnrolledInRegion : Bool
  everEnrolledPublicHE : Bool

/-- Source: Portaria 258/2011 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Eligible: child/ward of a public servant, moved
less than 2 years ago because of the parent's posting, had ≥ 3 years' residence and secondary enrolment in the region
at the move, never enrolled in public higher education. -/
def art10_n2 (r : RegionDisplaced) : Bool :=
  r.childOfPublicServant && r.moveCausedByPosting && decide (r.applicationDate < anniv r.moveDate 2) &&
    decide (anniv r.residenceStart 3 ≤ r.moveDate) && r.secondaryEnrolledInRegion && !r.everEnrolledPublicHE

/-- Source: Portaria 258/2011 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Placement priority within the Açores/Madeira
contingent: n.º 1 candidates (rank 0) before n.º 2 candidates (rank 1); not eligible → none. -/
def art10_priorityRank (n1 n2 : Bool) : Option Nat :=
  if n1 then some 0 else if n2 then some 1 else none

/-- Source: Portaria 258/2011 [anexo] art. 10 n.os 4-7 (vigor 1900-01-01). A regional-contingent option on a course
congénere of one taught at the regional University is admissible only if the University's congénere course was listed
before it, unless the candidate does not meet art. 6 b) and d) for the University's course (read: fails either). -/
def art10_congenereOptionAdmissible (isCongenere listedUniversityBefore meets6b meets6d : Bool) : Bool :=
  !isCongenere || listedUniversityBefore || !(meets6b && meets6d)

/-- The alternative «fails both b) and d)» reading of n.º 5/7. -/
def art10_congenereOptionAdmissibleBoth (isCongenere listedUniversityBefore meets6b meets6d : Bool) : Bool :=
  !isCongenere || listedUniversityBefore || (!meets6b && !meets6d)

/-- The two readings of n.º 5 differ exactly when the candidate fails one of b), d) but not both. -/
theorem art10_n5_readings_differ :
    art10_congenereOptionAdmissible true false true false = true ∧
    art10_congenereOptionAdmissibleBoth true false true false = false := by decide

/-! ## Art. 12: emigrants -/

/-- Kinship to the emigrant (art. 12 n.º 1 b) and n.º 5). -/
inductive Kinship
  | spouse
  | directLine (degree : Nat)       -- parent/child, grandparent... (blood or affinity), any degree
  | collateral (degree : Nat)       -- siblings (2), uncles/nephews (3), ...
  | uniaoFactoOrEconomiaComum
  deriving DecidableEq, Repr

/-- Source: Portaria 258/2011 [anexo] art. 12 n.º 1 b), n.º 5 (vigor 1900-01-01). Kinship that qualifies as family:
spouse, direct line in any degree, collateral up to the 3rd degree, união de facto or economia comum. -/
def Kinship.qualifies : Kinship → Bool
  | .spouse => true
  | .directLine _ => true
  | .collateral d => decide (d ≤ 3)
  | .uniaoFactoOrEconomiaComum => true

/-- Source: Portaria 258/2011 [anexo] art. 12 n.º 1 a) (vigor 1900-01-01). Portuguese emigrant: national with ≥ 2
years' permanent residence abroad while exercising paid activity there. -/
def isEmigrant (national paidActivityAbroad : Bool) (abroadFrom abroadUntil : Date) : Bool :=
  national && paidActivityAbroad && decide (anniv abroadFrom 2 ≤ abroadUntil)

/-- Source: Portaria 258/2011 [anexo] art. 12 n.º 1 b) (vigor 1900-01-01). Family member: qualifying kinship, ≥ 2 years'
permanent residence abroad with the emigrant, and not older than 25 on 31 December 2011. -/
def isEmigrantFamily (k : Kinship) (livedWithFrom livedWithUntil birth : Date) : Bool :=
  k.qualifies && decide (anniv livedWithFrom 2 ≤ livedWithUntil) && decide (ageOn birth ⟨2011, 12, 31⟩ ≤ 25)

/-- Inputs for art. 12 n.os 2-4. -/
structure EmigrantApplicant where
  emigrantOrFamily : Bool          -- a) (via `isEmigrant` / `isEmigrantFamily`)
  returnDate : Date
  applicationDate : Date
  foreignAccessDiploma : Bool      -- ca)
  portugueseSecondaryAbroad : Bool -- cb)
  neighbourCountryDiploma : Bool   -- n.º 3
  proximityAttested : Bool         -- n.º 3 a)
  transportAttested : Bool         -- n.º 3 b)
  dgApprovesSubstitution : Bool    -- n.º 4 (case-by-case decision of the director-general)
  abroadFrom : Date                -- d) start of permanent residence abroad
  secondaryCompletion : Date
  holdsHigherDegree : Bool         -- e)

/-- Source: Portaria 258/2011 [anexo] art. 12 n.os 2-4 (vigor 1900-01-01). Eligibility for the emigrant contingent:
a) emigrant/family; b) applies within 3 years after return; c) foreign access diploma or Portuguese secondary obtained
abroad, or (n.º 3) a neighbouring-country diploma with proximity and transport motives attested by the consular
authority and approved by the DG; d) ≥ 2 years abroad at completion of secondary; e) no higher degree. -/
def art12_eligible (a : EmigrantApplicant) : Bool :=
  let c := a.foreignAccessDiploma || a.portugueseSecondaryAbroad ||
    (a.neighbourCountryDiploma && a.proximityAttested && a.transportAttested && a.dgApprovesSubstitution)
  a.emigrantOrFamily && decide (a.applicationDate ≤ anniv a.returnDate 3) && c &&
    decide (anniv a.abroadFrom 2 ≤ a.secondaryCompletion) && !a.holdsHigherDegree

/-- The age limit of n.º 1 b): born on 1 January 1986 qualifies, born on 31 December 1985 does not. -/
theorem art12_age_cliff :
    isEmigrantFamily .spouse ⟨2000, 1, 1⟩ ⟨2005, 1, 1⟩ ⟨1986, 1, 1⟩ = true ∧
    isEmigrantFamily .spouse ⟨2000, 1, 1⟩ ⟨2005, 1, 1⟩ ⟨1985, 12, 31⟩ = false := by decide

/-! ## Art. 13: contract military -/

/-- Source: Portaria 258/2011 [anexo] art. 13 (vigor 1900-01-01). At the application date: ≥ 2 years of effective
service in RC, either still serving (aa) or ceased with time since cessation not exceeding time served (ab); never
enrolled in public higher education. -/
def art13_eligible (rcStart application : Date) (rcEnd : Option Date) (everEnrolledPublicHE : Bool) : Bool :=
  !everEnrolledPublicHE &&
  match rcEnd with
  | none => decide (anniv rcStart 2 ≤ application)
  | some e => decide (anniv rcStart 2 ≤ e) &&
      decide (application.toDays - e.toDays ≤ e.toDays - rcStart.toDays)

/-- Three years of RC ended 2010-01-01 still qualify on 2012-12-31 but not on 2013-01-02. -/
theorem art13_cessation_window :
    art13_eligible ⟨2007, 1, 1⟩ ⟨2012, 12, 31⟩ (some ⟨2010, 1, 1⟩) false = true ∧
    art13_eligible ⟨2007, 1, 1⟩ ⟨2013, 1, 2⟩ (some ⟨2010, 1, 1⟩) false = false := by decide

/-! ## Arts. 15-16: regional priority at the Universities of the Açores / Madeira -/

/-- Source: Portaria 258/2011 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Also art. 16 n.º 1 (vigor 1900-01-01) for
Madeira. In the 1st phase, a candidate meeting the regional-contingent conditions has priority on a course of the
regional University if they listed it before any other course; priority seats are at most half of the vacancies. -/
def art15_16_priority (phase : Nat) (meetsContingentConditions listedBeforeAnyOther : Bool) : Bool :=
  decide (phase = 1) && meetsContingentConditions && listedBeforeAnyOther

/-- Source: Portaria 258/2011 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Also art. 16 n.º 1. The priority seats are
50 % of the course's vacancies (cap check, rounding unspecified). -/
def art15_16_seatsOk (vagas prioritySeats : Nat) : Bool := decide (2 * prioritySeats ≤ vagas)

/-! ## Art. 17: regional preferences -/

/-- Source: Portaria 258/2011 [anexo] art. 17 n.os 1-4 (vigor 1900-01-01). The percentage of seats under regional
preference, fixed by each institution, may not exceed 50 % (1st phase; polytechnic pairs, university preparatory
courses, polytechnic schools in universities, courses of recognised regional interest). -/
def art17_percentageOk (phase : Nat) (pairCovered : Bool) (pct : Rate) : Bool :=
  decide (phase = 1) && pairCovered && decide (0 ≤ pct ∧ pct ≤ 50000)

/-- Inputs for art. 17 n.os 5-8. -/
structure RegionalPrefApplicant where
  declaredOnline : Bool            -- n.º 5 a)
  prefPairsFirstWithoutGap : Bool  -- n.º 5 b)
  did11and12InArea : Bool          -- n.º 5 c)
  childOfPublicServant : Bool      -- n.º 6 a)
  moveDate : Date                  -- n.º 6 b)
  moveCausedByPosting : Bool
  areaResidenceStart : Date        -- n.º 6 c) residence in the area before the move
  secondaryEnrolledInArea : Bool
  neighbouringResident : Bool      -- n.º 7
  proximityAndTransportProven : Bool
  dgRecognises : Bool              -- n.º 8 (case-by-case decision on the requerimento)
  applicationDate : Date

/-- Source: Portaria 258/2011 [anexo] art. 17 n.os 5-8 (vigor 1900-01-01). Benefits from the regional preference: online
declaration and preferred pairs listed first without interruption, and either 11.º and 12.º years in the area (n.º 5
c)), or the displaced-child route of n.º 6 (move < 2 years ago, 2 years' residence and enrolment before it), or the
neighbouring-resident route of n.º 7; routes 6 and 7 need DG recognition (n.º 8). -/
def art17_benefits (a : RegionalPrefApplicant) : Bool :=
  let n6 := a.childOfPublicServant && a.moveCausedByPosting && decide (a.applicationDate < anniv a.moveDate 2) &&
    decide (anniv a.areaResidenceStart 2 ≤ a.moveDate) && a.secondaryEnrolledInArea
  let n7 := a.neighbouringResident && a.proximityAndTransportProven
  a.declaredOnline && a.prefPairsFirstWithoutGap && (a.did11and12InArea || ((n6 || n7) && a.dgRecognises))

/-! ## Art. 18: qualification preferences -/

/-- Source: Portaria 258/2011 [anexo] art. 18 n.os 1-2, 4 (vigor 1900-01-01). The percentage of seats under the
qualification preference (1st phase, polytechnic pairs, qualifying vocational/technological courses) may not exceed
30 %. -/
def art18_percentageOk (phase : Nat) (pct : Rate) : Bool :=
  decide (phase = 1) && decide (0 ≤ pct ∧ pct ≤ 30000)

/-- Source: Portaria 258/2011 [anexo] art. 18 n.º 3 (vigor 1900-01-01). With several qualifying courses, the preference
applies to the course on the document submitted under art. 23 n.º 2 b). -/
def art18_courseUsed (qualifyingCourses : List String) (documentCourse : String) : Option String :=
  if qualifyingCourses.contains documentCourse then some documentCourse else none

/-- Regional (50 %) and qualification (30 %) caps can stack on the same pair up to 80 %. -/
theorem art17_18_caps_stack : art17_percentageOk 1 true 50000 = true ∧ art18_percentageOk 1 30000 = true := by
  decide

/-! ## Art. 32: alteration and annulment -/

/-- Source: Portaria 258/2011 [anexo] art. 32 n.os 1, 2, 7 (vigor 1900-01-01). The application may be altered (or, if
the student only now qualifies, submitted) up to the end of the application period; after it only when a revised exam
or art. 35 grade becomes known after the deadline and changes the grade, within 3 working days of its disclosure. -/
def art32_mayAlter (now deadline : Date) (revisedAfterDeadline gradeChanged : Bool)
    (workingDaysSinceDisclosure : Nat) : Bool :=
  decide (now ≤ deadline) ||
    (revisedAfterDeadline && gradeChanged && decide (workingDaysSinceDisclosure ≤ 3))

/-- How an annulment is made (art. 32 n.os 5-6). -/
inductive AnnulmentMode | requerimentoToDG | online
  deriving DecidableEq, Repr

/-- Source: Portaria 258/2011 [anexo] art. 32 n.os 4-7 (vigor 1900-01-01). Annulment (phases 1-3) only up to the end of
the application period: by requerimento to the DG in the 1st phase, online in the 2nd and 3rd. -/
def art32_annulment (phase : Nat) (now deadline : Date) : Option AnnulmentMode :=
  if now ≤ deadline then
    if phase = 1 then some .requerimentoToDG
    else if phase = 2 ∨ phase = 3 then some .online else none
  else none

/-! ## Arts. 34-35: nota de candidatura and S -/

/-- Secondary-course situations of art. 35. -/
inductive Secondary
  | threeYear (finalTenths : Nat)          -- n.º 1: final grade 0-20 in tenths, truncated
  | twoCycle (sa sb : Nat)                 -- n.º 3: Sa, Sb in tenths on 0-20
  | emigrant12Only (sb : Nat)              -- n.º 5: emigrant contingent, only Portuguese 12.º year
  | converted (s10 : Nat)                  -- n.os 2, 4, 6: value converted by other norms (tenths on 0-200)
  deriving Repr

/-- Source: Portaria 258/2011 [anexo] art. 35 (vigor 1900-01-01). S in tenths on the 0-200 scale: three-year course =
final grade × 10; two cycles = (0,6 Sa + 0,4 Sb) × 10; emigrant with only the 12.º year: Sa = Sb; others converted. -/
def S10 : Secondary → Nat
  | .threeYear f => 10 * f
  | .twoCycle sa sb => 6 * sa + 4 * sb
  | .emigrant12Only sb => 6 * sb + 4 * sb
  | .converted s => s

/-- Literal precedence of n.º 3 «(0,6 x Sa) + (0,4 x Sb) x 10», in hundredths on the 0-200 scale. -/
def S100Literal (sa sb : Nat) : Nat := 6 * sa + 40 * sb

/-- With top marks (20,0 and 20,0) the literal formula gives 92 instead of 200. -/
theorem art35_literal_formula_off_scale :
    S100Literal 200 200 = 9200 ∧ 10 * S10 (.twoCycle 200 200) = 20000 := by decide

theorem S10_le_2000 (sa sb : Nat) (ha : sa ≤ 200) (hb : sb ≤ 200) : S10 (.twoCycle sa sb) ≤ 2000 := by
  simp only [S10]; omega

/-- Source: Portaria 258/2011 [anexo] art. 34 n.os 1-3 (vigor 1900-01-01). Exact numerator of the nota (value =
num / 10⁶ points): S × ps + Σ P × pp (+ R × pr where a pre-requisite counts), one or two entrance exams. -/
def notaNum (s10 ps p1 pp1 : Nat) (exam2 : Option (Nat × Nat)) (prereq : Option (Nat × Nat)) : Nat :=
  s10 * ps + 10 * (p1 * pp1) +
    (match exam2 with | some (p, w) => 10 * (p * w) | none => 0) +
    (match prereq with | some (r, w) => 10 * (r * w) | none => 0)

/-- Source: Portaria 258/2011 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Nota de candidatura in tenths on 0-200,
rounded to tenths with ≥ 0,05 counted as a tenth (round half up), no intermediate rounding (n.º 3). -/
def nota (s10 ps p1 pp1 : Nat) (exam2 prereq : Option (Nat × Nat)) : Nat :=
  (notaNum s10 ps p1 pp1 exam2 prereq + 50000) / 100000

/-- 15,0 at secondary (S = 150), one exam of 160, weights 50 %/50 %: nota 155,0. A remainder of exactly 0,05 rounds up. -/
example : nota 1500 50000 160 50000 none none = 1550 := by decide
example : nota 1501 50000 160 50000 none none = 1551 := by decide

/-- With weights summing to 100 % and grades within the scales, the nota stays within 0-200. -/
theorem nota_le_200 (s10 ps p1 pp1 : Nat) (exam2 prereq : Option (Nat × Nat))
    (hs : s10 ≤ 2000) (hp1 : p1 ≤ 200)
    (h2 : ∀ p w, exam2 = some (p, w) → p ≤ 200) (hr : ∀ r w, prereq = some (r, w) → r ≤ 200)
    (hw : ps + pp1 + (match exam2 with | some (_, w) => w | none => 0) +
      (match prereq with | some (_, w) => w | none => 0) = 100000) :
    nota s10 ps p1 pp1 exam2 prereq ≤ 2000 := by
  unfold nota notaNum
  have a1 : s10 * ps ≤ 2000 * ps := Nat.mul_le_mul_right _ hs
  have a2 : p1 * pp1 ≤ 200 * pp1 := Nat.mul_le_mul_right _ hp1
  cases exam2 with
  | none =>
    cases prereq with
    | none => simp only at hw ⊢; omega
    | some q =>
      obtain ⟨r, w⟩ := q
      have a4 : r * w ≤ 200 * w := Nat.mul_le_mul_right _ (hr r w rfl)
      simp only at hw ⊢; omega
  | some e =>
    obtain ⟨p, w2⟩ := e
    have a3 : p * w2 ≤ 200 * w2 := Nat.mul_le_mul_right _ (h2 p w2 rfl)
    cases prereq with
    | none => simp only at hw ⊢; omega
    | some q =>
      obtain ⟨r, w⟩ := q
      have a4 : r * w ≤ 200 * w := Nat.mul_le_mul_right _ (hr r w rfl)
      simp only at hw ⊢; omega

/-! ## Art. 41: complaints -/

/-- How a complaint was delivered (art. 41 n.os 4-5). -/
inductive Delivery | byHand (date : Date) | registeredPost (postmark : Date)

/-- Source: Portaria 258/2011 [anexo] art. 41 n.os 1, 4, 5 (vigor 1900-01-01). A complaint against the final result is
admitted only if reasoned and received by the deadline (date of hand delivery or postmark); otherwise rejected
outright. -/
def art41_admitted (reasoned : Bool) (d : Delivery) (deadline : Date) : Bool :=
  reasoned && match d with
    | .byHand t => decide (t ≤ deadline)
    | .registeredPost t => decide (t ≤ deadline)

/-- Source: Portaria 258/2011 [anexo] art. 41 n.º 7 (vigor 1900-01-01). A complainant placed by the decision must enrol
within 7 days of receiving the notification. -/
def art41_enrolDeadline (notificationReceived : Date) : Date := notificationReceived.addDays 7

/-- Source: Portaria 258/2011 [anexo] art. 41 n.º 8 (vigor 1900-01-01). When a grade revision becomes known too late
for the nota and for art. 32 n.º 2, applicants may request alteration of the result and non-applicants may apply,
within 3 working days of its disclosure. -/
def art41_n8_open (tooLateForArt32 gradeChanged : Bool) (workingDaysSinceDisclosure : Nat) : Bool :=
  tooLateForArt32 && gradeChanged && decide (workingDaysSinceDisclosure ≤ 3)

/-! ## Art. 56: fee -/

/-- Source: Portaria 258/2011 [anexo] art. 56 n.º 2 (vigor 1900-01-01). Fee in cents for issuing, at the student's
request, the application history or other proof of application results/conditions: 5 EUR (DGES revenue). -/
def art56_fee (requestedByStudent : Bool) : Cents := if requestedByStudent then 500 else 0

/-! ## Art. 57: permuta -/

/-- Conditions of art. 57 n.º 1 a)-e) of one candidate towards the other's pair. -/
structure PermutaSide where
  didEntranceExams : Bool     -- a)
  examMinimaMet : Bool        -- b)
  notaMinimumMet : Bool       -- c)
  prereqsMet : Bool           -- d)
  nota : Nat                  -- e) own nota (tenths)
  lastPlacedGeneral : Nat     -- e), n.º 5: last placed in the general/single contingent of the vacating phase

/-- Source: Portaria 258/2011 [anexo] art. 57 n.º 1 a)-e), n.º 5 (vigor 1900-01-01). One side's conditions; e) compares
with the last placed in the general contingent (single contingent in phases 2-3) of the phase of the vacating
student. -/
def PermutaSide.ok (s : PermutaSide) : Bool :=
  s.didEntranceExams && s.examMinimaMet && s.notaMinimumMet && s.prereqsMet && decide (s.lastPlacedGeneral ≤ s.nota)

/-- Source: Portaria 258/2011 [anexo] art. 57 n.os 1-2 (vigor 1900-01-01). Permuta may be requested by two 2011
national-contest candidates within 15 days counted from the later of the two enrolments, if both pairs require the
same entrance exams and each side meets a)-e). -/
def art57_mayRequest (enrol1 enrol2 request : Date) (sameExams : Bool) (s1 s2 : PermutaSide) : Bool :=
  let start := if enrol1 ≤ enrol2 then enrol2 else enrol1
  decide (request ≤ start.addDays 15) && sameExams && s1.ok && s2.ok

/-- Source: Portaria 258/2011 [anexo] art. 57 n.os 6, 8 (vigor 1900-01-01). Classes in the new pair may start only once
the joint authorisation has been communicated. -/
def art57_mayAttend (authorised communicated : Bool) : Bool := authorised && communicated

end Law.Acts.Portaria_258_2011.P007
