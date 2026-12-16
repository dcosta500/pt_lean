import Law.Common

/-!
# Lei 45/2012 (driving examiners: access, credential, performance evaluation) — batch 007

Text read from `data/dre.sqlite3`; every article of this batch carries vigor 1900-01-01 (original
wording). Publication date 2012-08-29 is taken from the DB header of each article
("Diário da República n.º 167/2012, Série I de 2012-08-29").

## Articles formalized (all `[corpo]`)
* art. 9 (access requirements to the initial course: age ≥ 23, secondary education, definitive B
  licence for ≥ 3 years, idoneidade, group-2 medical/psychological; c)–e) permanently required),
* art. 10 (initial course: ≥ 290 h = theory ≥ 200 h + practice ≥ 90 h, ethics content, trainer
  licenciatura, supervising examiner with ≥ 5 consecutive years and CAP/CCP, supervisor validation),
* arts. 11, 12, 18 (exam sequence and 30 / 10 / 30-day windows, exclusion and single restart within
  two years without the course),
* art. 15 (extra categories: seniority 3 years, reduced to 2 with ≥ 5 years of licence; prior positive
  supervision; licence; course and exams; the A / C / D groupings; E categories behind C / D),
* art. 17 (E training only on the first E habilitation; BE with BE licence for more than 3 years),
* arts. 19, 20 (5-year credential, 6-month renewal window, up to 2 years of prohibition then lapse,
  re-access without the initial course and averbamento without the specific course),
* arts. 23, 24, 25 (positive evaluation; annual supervision: 8 tests, ≥ 4 of category B, each scored
  1–20, simple mean ≥ 10; supervisor seniority 10 years; 5-year record keeping; refresher training
  14 h + 7 h + 2 h per A / C / D / E group, distance learning only for parts a) and n.º 2),
* art. 28 (special course triggers a)–d), one-year deadline, one repetition, lapse),
* art. 29 (24 months without exams in a category → extraordinary external observation of 2 tests),
* arts. 31, 33, 47 (training entities: no link to driving teaching, 10-day communications; 10 / 3-day
  prior notices, 5-year records; authorised entities: one year to certify, five-year exemption from
  art. 31 n.º 1 b), lapse of the authorisation),
* arts. 37, 38, 40 (coimas 750–7 500 € and 350–1 000 €, halved for negligence; accessory interdiction
  30 days – 1 year for wilful breaches of examiner duties and its suspension; 60 / 40 split),
* arts. 44, 50 (regulation within 90 days of publication; entry into force 90 days after publication),
* arts. 45, 46 (serving examiners: secondary education by 2015-09-30; candidates approved before the
  law: one year to apply, otherwise the prova prática with no retry).

## Modelling choices
* Short deadlines are day counts (`Nat`) from the trigger the article names; year-based periods
  (credential validity, two-year windows, one-year deadlines) are month counts (1 ano = 12 meses).
  Art. 38's "30 dias a um ano" is in days, reading "um ano" as 365 days.
* Judgment calls (idoneidade under art. 4, medical fitness, "casos devidamente justificados", falta
  "injustificada", "área adequada", the dolo / negligence qualification) are `Bool` inputs. Conditions
  in other articles (arts. 3, 4–6, 26, 31-portaria, 32) are `Bool` inputs only; nothing is asserted
  about their content.
* Art. 24 n.º 9 "média simples das oito provas" ≥ 10 is encoded exactly as "sum of the 8 scores ≥ 80".
* Art. 28 n.º 1 d) "desvio igual ou superior a 30 % face à média" has two readings (relative deviation,
  or 30 percentage points); both are encoded and shown to differ (`art28d_readings_differ`).
* Art. 37 n.º 4 (tentativa "especialmente atenuada") refers to the general regime and is not computed.

## Notes (not findings)
* Art. 10 n.º 1: the 290-hour total minimum is exactly the sum of the part minima (200 + 90), so it adds
  nothing to them (`art10_total_redundant`).
* Art. 23 a) ("não inferior a 10 valores") and art. 28 n.º 1 a) ("inferior a 10 pontos") are exact
  complements, so no score falls between them (`art23_art28_complement`). A single year below 10
  makes art. 23 a) negative but does not trigger the special course of art. 28 n.º 1 a), which needs two
  consecutive years (`one_bad_year_no_special_course`); art. 19 n.º 3 ties art. 23 to renewal, which
  is the natural reading of when art. 23 bites, so this is not reported as a gap.
* Art. 24 n.º 7 "pelo menos, quatro da categoria B e as restantes das outras categorias": read with
  "pelo menos" governing, an examiner habilitated only for B is supervised on 8 B tests
  (`art24_b_only_all_b`).
* Art. 15 n.º 1 lists BE among the categories that need a specific course, but no course of n.ºs 3–4
  covers BE; art. 17 n.º 2 (BE licence for more than 3 years) is the only route encoded
  (`art15_no_course_grants_BE`).
* Art. 44 n.º 2 f) cites "alínea d) do n.º 1 do artigo 31.º" for the specific certification
  requirements; in the DB text they are in art. 31 n.º 1 e) (d) is the list of courses). It only
  describes the content of a portaria and changes no rule.
* Art. 44 n.º 2's 90-day regulation deadline falls on the same day as entry into force (art. 50)
  (`art44_deadline_is_entry_into_force`).
* Art. 46 n.º 3 gives pre-law candidates no retry, whereas art. 11 n.º 4 gives regular candidates one
  restart (`art46_no_retry_vs_art11`); a deliberate transitional choice.

## Findings
None.
-/

namespace Law.Acts.Lei_45_2012.P007

open Law

/-! ## Art. 9 — access to the initial course -/

/-- Inputs for the access requirements of art. 9 n.º 1. -/
structure Applicant where
  age : Nat
  secondaryOrHigher : Bool
  /-- Years holding a definitive category B licence. -/
  yearsDefinitiveB : Nat
  /-- Idoneidade under art. 4 (judgment input). -/
  idoneo : Bool
  /-- Medical certificate and psychological assessment for group 2. -/
  group2Fit : Bool
  deriving Repr

/-- Source: Lei 45/2012 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Access to the initial examiner course:
age ≥ 23, secondary education, definitive B licence for ≥ 3 years, idoneidade, group-2 fitness. -/
def art9Access (a : Applicant) : Bool :=
  decide (23 ≤ a.age) && a.secondaryOrHigher && decide (3 ≤ a.yearsDefinitiveB) && a.idoneo && a.group2Fit

/-- Source: Lei 45/2012 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Requirements c)–e) are verified
permanently while exercising the profession (age and education are not re-checked). -/
def art9Permanent (a : Applicant) : Bool :=
  decide (3 ≤ a.yearsDefinitiveB) && a.idoneo && a.group2Fit

theorem art9_access_implies_permanent (a : Applicant) (h : art9Access a = true) :
    art9Permanent a = true := by
  simp only [art9Access, art9Permanent, Bool.and_eq_true] at h ⊢
  obtain ⟨⟨⟨⟨_, _⟩, h3⟩, h4⟩, h5⟩ := h
  exact ⟨⟨h3, h4⟩, h5⟩

/-! ## Art. 45 — serving examiners -/

/-- Source: Lei 45/2012 [corpo] art. 45 n.º 2 (vigor 1900-01-01). Serving examiners must complete
secondary education by 30 September 2015. -/
def art45Deadline : Date := ⟨2015, 9, 30⟩

/-- Source: Lei 45/2012 [corpo] art. 45 n.º 1 (vigor 1900-01-01). The law applies to serving examiners,
except art. 9 n.º 1 b) (education), which is only required after the art. 45 n.º 2 deadline. -/
def art45ServingCompliant (a : Applicant) (today : Date) : Bool :=
  art9Permanent a && (decide (today ≤ art45Deadline) || a.secondaryOrHigher)

/-! ## Art. 10 — initial course -/

structure InitialCourse where
  theoryHours : Nat
  practiceHours : Nat
  hasEthics : Bool
  /-- Delivered by a certified training entity (n.º 2). -/
  certifiedEntity : Bool
  /-- Theory trainers hold a licenciatura in an adequate area (n.º 4). -/
  theoryTrainersGraduate : Bool
  deriving Repr

/-- Source: Lei 45/2012 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Course minima: total ≥ 290 h, theory
≥ 200 h, practice in real assessment ≥ 90 h, mandatory ethics content; n.ºs 2 and 4 conditions. -/
def art10CourseValid (c : InitialCourse) : Bool :=
  decide (290 ≤ c.theoryHours + c.practiceHours) && decide (200 ≤ c.theoryHours) &&
    decide (90 ≤ c.practiceHours) && c.hasEthics && c.certifiedEntity && c.theoryTrainersGraduate

/-- The total minimum adds nothing to the part minima. -/
theorem art10_total_redundant (c : InitialCourse) (h1 : 200 ≤ c.theoryHours) (h2 : 90 ≤ c.practiceHours) :
    290 ≤ c.theoryHours + c.practiceHours := by omega

/-- Source: Lei 45/2012 [corpo] art. 10 n.º 6 (vigor 1900-01-01). The accompanying examiner needs ≥ 5
consecutive years conducting driving exams and a CAP or CCP trainer certificate. -/
def art10Supervisor (consecutiveYears : Nat) (hasCAPorCCP : Bool) : Bool :=
  decide (5 ≤ consecutiveYears) && hasCAPorCCP

/-- Source: Lei 45/2012 [corpo] art. 10 n.º 7 (vigor 1900-01-01). The trainee's result is validated by
the supervisor, who may change the final result only in duly justified cases. -/
def art10FinalResult (traineeResult supervisorResult justified : Bool) : Bool :=
  if justified then supervisorResult else traineeResult

theorem art10_no_override_without_justification (t s : Bool) :
    art10FinalResult t s false = t := rfl

/-! ## Arts. 11, 12, 18 — exams and their windows (days from the named trigger) -/

/-- Source: Lei 45/2012 [corpo] art. 11 n.º 2 (vigor 1900-01-01). The theory exam must be requested
within 30 days of completing the theory part of the course; n.º 3: likewise the practical exam within 30
days of completing the practical part. -/
def art11RequestWindow : Nat := 30

/-- Source: Lei 45/2012 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Request on day `req` after the end of
the relevant course part is on time. -/
def art11RequestOnTime (req : Nat) : Bool := decide (req ≤ art11RequestWindow)

/-- Source: Lei 45/2012 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Order of steps: the practical course
part starts only after approval in the theory exam. -/
def art11MayStartPractice (theoryApproved : Bool) : Bool := theoryApproved

/-- Source: Lei 45/2012 [corpo] art. 12 n.º 2 (vigor 1900-01-01); also Lei 45/2012 [corpo] art. 18 n.º 3
(vigor 1900-01-01). Theory result: to the training entity within 10 days (`commDay`, counted from the
exam), practical training starts within 30 days of that communication (`startDay`, from the exam). -/
def art12Timeline (commDay startDay : Nat) : Bool :=
  decide (commDay ≤ 10) && decide (commDay ≤ startDay) && decide (startDay ≤ commDay + 30)

/-- The practical part must start at the latest 40 days after the theory exam. -/
theorem art12_latest_start (c s : Nat) (h : art12Timeline c s = true) : s ≤ 40 := by
  simp [art12Timeline] at h; omega

/-- Source: Lei 45/2012 [corpo] art. 11 n.º 4 (vigor 1900-01-01); also Lei 45/2012 [corpo] art. 18 n.º 5
(vigor 1900-01-01) (applied to averbamento exams). Failure or unjustified absence excludes the candidate;
the process may be restarted once, within 24 months, without the course. -/
def art11MayRestart (priorRestarts monthsSinceExclusion : Nat) : Bool :=
  decide (priorRestarts = 0) && decide (monthsSinceExclusion ≤ 24)

/-- Source: Lei 45/2012 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Exclusion on failure or unjustified
absence (a justified absence does not exclude). -/
def art11Excluded (sat passed absenceJustified : Bool) : Bool :=
  (sat && !passed) || (!sat && !absenceJustified)

theorem art11_single_restart (m : Nat) : art11MayRestart 1 m = false := by
  simp [art11MayRestart]

/-- Source: Lei 45/2012 [corpo] art. 18 n.º 4 (vigor 1900-01-01). Admission to the practical averbamento
exam after concluding the real-assessment training, which itself follows approval in the theory exam
(n.º 1, n.º 3). -/
def art18AdmittedToPractical (theoryApproved trainingConcluded : Bool) : Bool :=
  theoryApproved && trainingConcluded

/-! ## Art. 15 and 17 — additional categories -/

inductive Cat | AM | A1 | A2 | A | B | BE | C1 | C1E | C | CE | D1 | D1E | D | DE
  deriving DecidableEq, Repr

def Cat.all : List Cat := [.AM, .A1, .A2, .A, .B, .BE, .C1, .C1E, .C, .CE, .D1, .D1E, .D, .DE]

inductive Group | A | C | D | E
  deriving DecidableEq, Repr

/-- Source: Lei 45/2012 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Course and exams for A, C or D
habilitate: A → AM, A1, A2, A; C → C1, C; D → D1, D. Group E is dealt with in n.º 4. -/
def art15Grants : Group → Cat → Bool
  | .A, .AM | .A, .A1 | .A, .A2 | .A, .A => true
  | .C, .C1 | .C, .C => true
  | .D, .D1 | .D, .D => true
  | _, _ => false

/-- Source: Lei 45/2012 [corpo] art. 15 n.º 4 (vigor 1900-01-01). The E categories and the base group the
examiner must already exercise: C for C1E / CE, D for D1E / DE. -/
def art15EBase : Cat → Option Group
  | .C1E | .CE => some .C
  | .D1E | .DE => some .D
  | _ => none

structure Examiner where
  yearsAsBExaminer : Nat
  holdsLicence : Cat → Bool
  licenceYears : Cat → Nat
  /-- Positive annual supervision (art. 23 a)) in the two years before the specific course. -/
  positiveSupervisionPrev2 : Bool
  course : Group → Bool
  exams : Group → Bool
  /-- Exercises as examiner of C / D (art. 15 n.º 4 a)). -/
  exercises : Group → Bool
  /-- Already habilitated for some E category (art. 17 n.º 1). -/
  hasSomeECat : Bool

/-- Source: Lei 45/2012 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Seniority required by n.º 1 a): 3 years
as B examiner, reduced to 2 when holding the licence of the target category for ≥ 5 years. -/
def art15SeniorityNeeded (e : Examiner) (c : Cat) : Nat :=
  if e.holdsLicence c && decide (5 ≤ e.licenceYears c) then 2 else 3

/-- Source: Lei 45/2012 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Requirements a)–c) common to every
additional category (seniority, prior positive supervision, licence of the category). -/
def art15Common (e : Examiner) (c : Cat) : Bool :=
  decide (art15SeniorityNeeded e c ≤ e.yearsAsBExaminer) && e.positiveSupervisionPrev2 && e.holdsLicence c

/-- Source: Lei 45/2012 [corpo] art. 17 n.º 1 (vigor 1900-01-01). E course and exams are only required on
the first habilitation of an E category; n.º 2: BE examinable with a BE licence for more than 3 years.
Combined with art. 15 n.ºs 1, 3, 4: may category `c` be averbada? (B is the base credential.) -/
def mayExamine (e : Examiner) (c : Cat) : Bool :=
  match c with
  | .B => true
  | .BE => e.holdsLicence .BE && decide (3 < e.licenceYears .BE)
  | .AM | .A1 | .A2 | .A => art15Common e c && e.course .A && e.exams .A
  | .C1 | .C => art15Common e c && e.course .C && e.exams .C
  | .D1 | .D => art15Common e c && e.course .D && e.exams .D
  | .C1E | .CE => art15Common e c && e.exercises .C && (e.hasSomeECat || (e.course .E && e.exams .E))
  | .D1E | .DE => art15Common e c && e.exercises .D && (e.hasSomeECat || (e.course .E && e.exams .E))

/-- Seniority cliff: exactly at 5 years of licence the requirement drops from 3 to 2 years. -/
theorem art15_seniority_cliff (e : Examiner) (c : Cat) (hl : e.holdsLicence c = true) :
    art15SeniorityNeeded e c = (if 5 ≤ e.licenceYears c then 2 else 3) := by
  simp [art15SeniorityNeeded, hl]

/-- Every category of a group lies in exactly one of A / C / D; no course of n.º 3 grants B, BE or E
categories. -/
theorem art15_groups_disjoint :
    ∀ c ∈ Cat.all, ((art15Grants .A c).toNat + (art15Grants .C c).toNat + (art15Grants .D c).toNat) ≤ 1 := by
  decide

theorem art15_no_course_grants_BE : ∀ g : Group, art15Grants g .BE = false := by
  intro g; cases g <;> rfl

/-- Art. 17 n.º 1: once one E category is held, a second (e.g. DE after CE) needs no new E course. -/
theorem art17_second_E_without_course (e : Examiner) (h : e.hasSomeECat = true)
    (hc : art15Common e .DE = true) (hd : e.exercises .D = true) : mayExamine e .DE = true := by
  simp [mayExamine, h, hc, hd]

/-- E categories always require exercising the base group. -/
theorem art15_E_needs_base (e : Examiner) (h : e.exercises .C = false) : mayExamine e .CE = false := by
  simp [mayExamine, h]

/-! ## Arts. 19, 20 — credential (time in months from issue) -/

/-- Source: Lei 45/2012 [corpo] art. 19 n.º 3 (vigor 1900-01-01). Validity: five years (60 months). -/
def art19ValidityMonths : Nat := 60

/-- Source: Lei 45/2012 [corpo] art. 19 n.º 4 (vigor 1900-01-01). Renewal is requested in the six months
before expiry (month `t` after issue). -/
def art19RenewalWindow (t : Nat) : Bool :=
  decide (art19ValidityMonths - 6 ≤ t) && decide (t < art19ValidityMonths)

/-- Source: Lei 45/2012 [corpo] art. 19 n.º 5 (vigor 1900-01-01). Documents for renewal: supervisions,
refresher training, external observation, medical/psychological (art. 9 n.º 1 e)), criminal record. -/
def art19RenewalDocs (supervisions refresher observation medical criminal : Bool) : Bool :=
  supervisions && refresher && observation && medical && criminal

inductive CredStatus | valid | prohibited | lapsed
  deriving DecidableEq, Repr

/-- Source: Lei 45/2012 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Without renewal, exercise is
prohibited for at most two years (24 months) after expiry, then the credential lapses; n.º 2: it may be
renewed during that period. Also art. 19 n.º 3 (vigor 1900-01-01) (5-year validity). -/
def art20Status (t : Nat) (renewed : Bool) : CredStatus :=
  if renewed || t < art19ValidityMonths then .valid
  else if t < art19ValidityMonths + 24 then .prohibited
  else .lapsed

theorem art20_lapse_at_84 : art20Status 84 false = .lapsed ∧ art20Status 83 false = .prohibited := by
  decide

/-- Source: Lei 45/2012 [corpo] art. 20 n.º 3 (vigor 1900-01-01). After lapse, a new credential needs
the access exam but not the initial course; n.º 4: averbamento of former categories needs the exam but not
the specific course. Returns (exam required, course required). -/
def art20Reaccess : Bool × Bool := (true, false)

/-! ## Arts. 23, 24 — performance evaluation -/

/-- Source: Lei 45/2012 [corpo] art. 24 n.º 8 (vigor 1900-01-01). Each supervision is scored 1 to 20. -/
def art24ScoreValid (s : Nat) : Bool := decide (1 ≤ s) && decide (s ≤ 20)

/-- Source: Lei 45/2012 [corpo] art. 24 n.º 7 (vigor 1900-01-01). Eight tests per year, at least four of
category B, the rest of other habilitated categories (all B if no other category is held). -/
def art24SampleValid (nB nOther : Nat) (hasOtherCats : Bool) : Bool :=
  decide (nB + nOther = 8) && decide (4 ≤ nB) && (hasOtherCats || decide (nOther = 0))

theorem art24_b_only_all_b (nB nO : Nat) (h : art24SampleValid nB nO false = true) : nB = 8 := by
  simp [art24SampleValid] at h; omega

/-- Source: Lei 45/2012 [corpo] art. 24 n.º 9 (vigor 1900-01-01). Annual classification is the simple
mean of the eight scores; Lei 45/2012 [corpo] art. 23 (vigor 1900-01-01) a): positive iff mean ≥ 10,
i.e. sum ≥ 80. -/
def art23SupervisionPositive (scores : List Nat) : Bool :=
  decide (scores.length = 8) && scores.all art24ScoreValid && decide (80 ≤ scores.foldr (· + ·) 0)

/-- Source: Lei 45/2012 [corpo] art. 23 (vigor 1900-01-01). Positive performance evaluation: a) annual
supervision positive, b) refresher training with aproveitamento, c) external observation within five
years (60 months) of credential issue with mean ≥ 10 (scores summed over `nObs` observed tests). -/
def art23Positive (supervisionPositive refresherOk : Bool) (obsMonth nObs obsSum : Nat) : Bool :=
  supervisionPositive && refresherOk && decide (obsMonth ≤ 60) && decide (0 < nObs) && decide (10 * nObs ≤ obsSum)

/-- Source: Lei 45/2012 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Examiner-supervisors need ≥ 10 years as
credentialed examiner; n.º 10: supervision reports kept 5 years. -/
def art24SupervisorEligible (years : Nat) : Bool := decide (10 ≤ years)

/-- Source: Lei 45/2012 [corpo] art. 24 n.º 10 (vigor 1900-01-01). Report retention: five years. -/
def art24RetentionYears : Nat := 5

/-! ## Art. 25 — refresher training -/

/-- Source: Lei 45/2012 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Annual minimum hours: 14 (a), two days)
+ 7 (b), one day) + n.º 2: 2 per habilitated group among A, C, D, E. -/
def art25MinHours (nGroups : Nat) : Nat := 14 + 7 + 2 * nGroups

inductive RefresherPart | generalA | practicalB | specific
  deriving DecidableEq, Repr

/-- Source: Lei 45/2012 [corpo] art. 25 n.º 4 (vigor 1900-01-01). Distance learning allowed for n.º 1 a)
and n.º 2, not for the practical-driving day of n.º 1 b). -/
def art25DistanceAllowed : RefresherPart → Bool
  | .generalA => true
  | .practicalB => false
  | .specific => true

theorem art25_hours_range (k : Nat) (h : k ≤ 4) : 21 ≤ art25MinHours k ∧ art25MinHours k ≤ 29 := by
  simp [art25MinHours]; omega

/-! ## Art. 28 — special course -/

/-- One year of annual supervision: `none` = not carried out, `some s` = classification. -/
abbrev YearSup := Option Nat

def badYear : YearSup → Bool
  | none => true
  | some s => decide (s < 10)

/-- Source: Lei 45/2012 [corpo] art. 28 n.º 1 a) (vigor 1900-01-01). Supervision missing or below 10 in
two consecutive years (list in chronological order). -/
def art28a : List YearSup → Bool
  | y1 :: y2 :: rest => (badYear y1 && badYear y2) || art28a (y2 :: rest)
  | _ => false

/-- Relative reading of n.º 1 d): |e − m| ≥ 30 % of m (rates in milli-percent). -/
def art28dRelative (e m : Nat) : Bool := decide (30 * m ≤ 100 * (if e ≤ m then m - e else e - m))

/-- Percentage-point reading of n.º 1 d): |e − m| ≥ 30 points. -/
def art28dPoints (e m : Nat) : Bool := decide (30000 ≤ (if e ≤ m then m - e else e - m))

/-- Source: Lei 45/2012 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Triggers a)–d); `relative` selects the
reading of d) (deviation of the examiner's pass rate `e` from the national mean `m`, milli-percent). -/
def art28Triggered (years : List YearSup) (noRefresher : Bool) (obs : Option Nat)
    (relative : Bool) (e m : Nat) : Bool :=
  art28a years || noRefresher || badYear obs || (if relative then art28dRelative e m else art28dPoints e m)

theorem art28d_readings_differ :
    art28dRelative 30000 50000 = true ∧ art28dPoints 30000 50000 = false := by decide

theorem art23_art28_complement (s : Nat) : badYear (some s) = !decide (10 ≤ s) := by
  by_cases h : 10 ≤ s <;> simp [badYear, h] <;> omega

theorem one_bad_year_no_special_course : art28a [some 9, some 15] = false := by decide

/-- Source: Lei 45/2012 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Course completed with aproveitamento
within 12 months of the trigger; n.º 4: one repetition allowed inside that period; n.º 5: otherwise the
credential lapses (art. 20 n.ºs 3–4 then apply). `attempts` = failed attempts so far. -/
def art28Lapses (passed : Bool) (passMonth failedAttempts : Nat) : Bool :=
  !(passed && decide (passMonth ≤ 12) && decide (failedAttempts ≤ 1))

/-- Source: Lei 45/2012 [corpo] art. 28 n.º 4 (vigor 1900-01-01). A repetition is allowed once, within
the 12-month period. -/
def art28MayRepeat (failedAttempts month : Nat) : Bool :=
  decide (failedAttempts = 1) && decide (month ≤ 12)

/-! ## Art. 29 — reassessment -/

/-- Source: Lei 45/2012 [corpo] art. 29 n.º 1 (vigor 1900-01-01). After 24 months without exams in a
category, an extraordinary external observation is needed first; n.º 2: two practical tests observed. -/
def art29NeedsObservation (monthsIdle : Nat) : Bool := decide (24 ≤ monthsIdle)

/-- Source: Lei 45/2012 [corpo] art. 29 n.º 2 (vigor 1900-01-01). Tests observed. -/
def art29ObservedTests : Nat := 2

/-! ## Arts. 31, 33, 47 — training entities -/

/-- Source: Lei 45/2012 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Certifiable by IMT only if not engaged
in driving-teaching activities (b)), unless exempted (art. 47 transitional regime); theory trainers with
licenciatura or recognised EU/EEA qualification (c)). -/
def art31Certifiable (drivingTeaching exemptB trainersQualified : Bool) : Bool :=
  (!drivingTeaching || exemptB) && trainersQualified

/-- Source: Lei 45/2012 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Certification is communicated to the
vocational-training service within 10 days. -/
def art31CommOnTime (day : Nat) : Bool := decide (day ≤ 10)

/-- Source: Lei 45/2012 [corpo] art. 47 n.º 1 (vigor 1900-01-01). Entities authorised at entry into force:
certification within 12 months, exempt from art. 31 n.º 1 b) for 60 months; n.º 2: otherwise the
authorisation lapses. Months counted from entry into force. -/
def art47ExemptB (month : Nat) : Bool := decide (month < 60)

/-- Source: Lei 45/2012 [corpo] art. 47 n.º 2 (vigor 1900-01-01). Lapse when not certified within 12
months. -/
def art47AuthorisationLapses (certifiedMonth : Option Nat) : Bool :=
  match certifiedMonth with
  | some m => decide (12 < m)
  | none => true

/-- A driving school authorised before the law can be certified in its first five years only. -/
theorem art47_driving_school (q : Bool) (m : Nat) (hq : q = true) :
    art31Certifiable true (art47ExemptB m) q = decide (m < 60) := by
  simp [art31Certifiable, art47ExemptB, hq]

/-- Source: Lei 45/2012 [corpo] art. 33 (vigor 1900-01-01). Duties: a) notice of a training action ≥ 10
days and of its change ≥ 3 days in advance; e) seat change communicated within 10 days. -/
def art33NoticesOk (actionNotice changeNotice : Option Nat) (seatChangeDay : Option Nat) : Bool :=
  (match actionNotice with | some d => decide (10 ≤ d) | none => true) &&
  (match changeNotice with | some d => decide (3 ≤ d) | none => true) &&
  (match seatChangeDay with | some d => decide (d ≤ 10) | none => true)

/-- Source: Lei 45/2012 [corpo] art. 33 (vigor 1900-01-01) d). Records and trainee files kept 5 years. -/
def art33RetentionYears : Nat := 5

/-! ## Arts. 37, 38, 40 — sanctions -/

structure Frame where
  lo : Cents
  hi : Cents
  deriving Repr, DecidableEq

inductive Offence | noCredential | freeProvisionBreach | uncertifiedTraining | examinerDuty | entityDuty
  deriving DecidableEq, Repr

/-- Source: Lei 45/2012 [corpo] art. 37 n.º 1 (vigor 1900-01-01). 750–7 500 € for a)–c); n.º 2: 350–1 000 €
for breach of examiner (art. 3) or entity (art. 33) duties; n.º 3: negligence halves both limits. -/
def art37Frame (o : Offence) (negligent : Bool) : Frame :=
  let f : Frame := match o with
    | .noCredential | .freeProvisionBreach | .uncertifiedTraining => ⟨75000, 750000⟩
    | .examinerDuty | .entityDuty => ⟨35000, 100000⟩
  if negligent then ⟨f.lo / 2, f.hi / 2⟩ else f

/-- Halving is exact (no rounding) for every frame. -/
theorem art37_halving_exact (o : Offence) :
    2 * (art37Frame o true).lo = (art37Frame o false).lo ∧ 2 * (art37Frame o true).hi = (art37Frame o false).hi := by
  cases o <;> decide

/-- Source: Lei 45/2012 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Interdiction (30 days – 1 year) only
for wilful breaches of examiner duties. -/
def art38InterdictionAvailable (o : Offence) (wilful : Bool) : Bool := decide (o = .examinerDuty) && wilful

/-- Source: Lei 45/2012 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Duration bounds in days. -/
def art38DurationValid (d : Nat) : Bool := decide (30 ≤ d) && decide (d ≤ 365)

/-- Source: Lei 45/2012 [corpo] art. 38 n.º 2 (vigor 1900-01-01). Suspension possible if the coima is paid
and no conviction under this regime in the last three years. -/
def art38MaySuspend (paid : Bool) (yearsSinceLastConviction : Option Nat) : Bool :=
  paid && (match yearsSinceLastConviction with | some y => decide (3 ≤ y) | none => true)

theorem art38_negligent_no_interdiction (o : Offence) : art38InterdictionAvailable o false = false := by
  simp [art38InterdictionAvailable]

/-- Source: Lei 45/2012 [corpo] art. 40 (vigor 1900-01-01). Coima proceeds: 60 % State, 40 % IMT
(exact, units of 10⁻⁵ cent). -/
def art40Split (x : Cents) : Int × Int := (scaled x 60000, scaled x 40000)

theorem art40_total (x : Cents) : (art40Split x).1 + (art40Split x).2 = scaled x 100000 := by
  simp [art40Split, scaled]; omega

/-! ## Arts. 44, 46, 50 — dates -/

/-- Publication date of Lei 45/2012 per the DB header. -/
def publication : Date := ⟨2012, 8, 29⟩

/-- Source: Lei 45/2012 [corpo] art. 50 (vigor 1900-01-01). Entry into force 90 days after publication. -/
def entryIntoForce : Date := publication.addDays 90

/-- Source: Lei 45/2012 [corpo] art. 44 n.º 2 (vigor 1900-01-01). The regulating portaria is due within
90 days of publication. -/
def art44PortariaDeadline : Date := publication.addDays 90

theorem art44_deadline_is_entry_into_force : art44PortariaDeadline = entryIntoForce := rfl

theorem entryIntoForce_value : entryIntoForce = ⟨2012, 11, 27⟩ := by decide +kernel

/-- Source: Lei 45/2012 [corpo] art. 46 n.º 1 (vigor 1900-01-01). Candidates approved before entry into
force may apply within 12 months, meeting arts. 4–6; n.º 2: later only after passing the art. 11 n.º 1 b)
practical exam (no initial course); n.º 3: failing it or missing it unjustifiably makes them unfit, with
no retry. Returns `some true` = may apply now, `some false` = must take the practical exam, `none` = unfit. -/
def art46Route (monthsSinceEIF : Nat) (arts4to6 : Bool) (practical : Option Bool) : Option Bool :=
  if monthsSinceEIF ≤ 12 && arts4to6 then some true
  else match practical with
    | none => some false
    | some true => some true
    | some false => none

theorem art46_no_retry_vs_art11 :
    art46Route 13 true (some false) = none ∧ art11MayRestart 0 1 = true := by decide

end Law.Acts.Lei_45_2012.P007
