import Law.Common

/-!
# Decreto Legislativo Regional n.º 23/2023/A (Estatuto da carreira docente, Açores) — batch 027

Articles formalized (context `anexo`): 121 (medical board: homologation in 10 days, 30-day appeal), 123 (35 weekly
hours despite full dispensation from teaching), 129 (holidays of fixed-term teachers: 2,5 days × complete months ×
0,733 rounded up; > 15 days = complete month; 3 extra days for no absences), 130 (when holidays are taken, two
periods with one ≥ 8 business days, exceptional 5 teaching days ≤ 3 times per career), 131 (carry-over ≤ 40 business
days), 134 n.º 3 (≤ 5 days' dispensation for exam correctors), 135 (interruption periods ≤ 30 days, each ≤ 10), 136
(definition of an absence day = weekly hours / 5, yearly accumulation, requisites for authorized absence), 137
(absences to exams and meetings, closed list of justifications), 142 (absences on account of holidays), 143 (unpaid
leave up to 90 days), 144 (one-year unpaid leave), 145 (long unpaid leave), 146–149, 152, 153 (sabbatical leave),
154, 156, 159–161 (equiparação a bolseiro).
Triaged: none (`results/triage/DLR_23_2023_A_027.jsonl` is empty).

## Modelling choices and readings
* Day counts for deadlines (10, 30, 15, 90, 180 days) are `Nat` inputs counted by the caller: the article does not
  say whether they are calendar or business days, and the counting rules are left out. Business days are always
  counted by the caller.
* School years are abstract indices (`Nat`). Deadlines "até 31 de julho / 15 de maio / final de setembro do ano
  escolar anterior" are checked against a `Date` whose calendar year is passed in by the caller (the act's text in
  this batch does not fix the start and end dates of the school year).
* Art. 129 n.º 2: 2,5 × 0,733 = 1,8325 days per complete month; "arredondado para a unidade imediatamente superior"
  read as the ceiling (an exact integer stays). N.º 3 "período de duração superior a 15 dias" is read per calendar
  month: the caller gives the days served in each month up to 31 August.
* Art. 136 n.º 2–3: absence minutes are accumulated over the school year and converted with day = weekly minutes / 5,
  rounded down (whole days only).
* Art. 142 n.º 4: once 4 days of partial absences have been computed in the school year, every further partial
  absence counts as a whole day, unless notified 3 days in advance. N.º 2 says "três dias úteis", n.º 4 only
  "três dias": the notice is a `Nat` input either way.
* Art. 143 n.º 3 "no prazo de três anos escolares": a new request is allowed from the school year
  `last + 3` (the school year of the earlier leave counts as the first of the three).
* Art. 146 n.º 4 "só pode ser iniciada até três anos escolares antes": the start school year plus 3 must not pass
  the school year in which the teacher is expected to qualify for retirement.
* Art. 148 n.º 2 and 154 n.º 3: "um período mínimo de dois anos escolares de intervalo" = at least two whole school
  years strictly between the two. `gap148_eq_gap154`: both articles impose exactly the same condition.
* Art. 148 n.º 5 limits each conference/lecture/training activity to "duração não superior a 30 horas", while art. 160
  limits the bolseiro to a "duração total não superior a 30 horas, por ano escolar". Read literally, the sabbatical
  limit is per activity and the bolseiro limit is a yearly total (`sabbatical_hours_looser_than_bolseiro`). Different
  wording for a different status, noted only.
* Art. 137 n.º 1 b) counts absences to "reuniões de avaliação de alunos" as a whole day; n.º 3 restricts
  justification only for meetings on "avaliação sumativa". A formative-evaluation meeting therefore counts as a day
  but is not limited to the n.º 3 list. Note only.
* Art. 135: three interruptions (Natal, Carnaval, Páscoa, named in art. 130 n.º 1) each within 10 days always meet the
  30-day total (`three_periods_meet_total`), so the total cap binds only with four or more periods. Note only.
* Judgment facts (motivo atendível, conveniência de serviço, mérito, carácter precário/esporádico, merit of the
  project) are `Bool` inputs.

## Findings
None.

## Left out
Art. 121 n.º 2 reappraisal with the attending doctor; art. 129 n.º 1 (sends to the lei geral); art. 130 n.º 4
(balancing interests); art. 134 n.ºs 1–2 (organisational); art. 146 n.ºs 2–3 and 148 n.º 6 (descriptive / budget
line); art. 149 n.ºs 2 a), 3, 4, 6 contents are a document checklist encoded as `Bool` fields; art. 152 n.º 3
(publication); art. 153 n.º 4 (jury appraisal); art. 154 n.º 2 (refers to DL 272/88 and DL 282/89, not read).
-/

namespace Law.Acts.DLR_23_2023_A.P027

open Law

/-- `d` is on or before day `dd` of month `m` of calendar year `y`. -/
def onOrBefore (d : Date) (y m dd : Nat) : Bool := decide (d ≤ (⟨y, m, dd⟩ : Date))

/-! ## Art. 121 — medical board decision -/

/-- Source: DLR 23/2023/A [anexo] art. 121 n.º 1 (vigor 1900-01-01). The board's decision must reach the regional
directorate for homologation within at most 10 days. -/
def homologationSentOnTime (daysElapsed : Nat) : Bool := daysElapsed ≤ 10

/-- What can be appealed under art. 121 n.º 2. -/
inductive Appealable121 | boardDecision | homologation
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/A [anexo] art. 121 n.º 2 (vigor 1900-01-01). Appeal (of the board's decision or of the
homologation) to the regional education member, within 30 days of knowledge of the act. -/
def appeal121OnTime (_act : Appealable121) (daysSinceKnowledge : Nat) : Bool := daysSinceKnowledge ≤ 30

/-! ## Art. 123 — service time under dispensation -/

/-- Source: DLR 23/2023/A [anexo] art. 123 n.º 1 e 2 (vigor 1900-01-01). Weekly service hours owed and whether the
time counts as effective teaching service, for a teacher dispensed (totally or not) from the teaching component. -/
def service123 (_fullyDispensed : Bool) : Nat × Bool := (35, true)

theorem service123_independent (a b : Bool) : service123 a = service123 b := rfl

/-! ## Art. 129 — right to holidays -/

/-- Source: DLR 23/2023/A [anexo] art. 129 n.º 3 (vigor 1900-01-01). A month of service counts as complete when it
lasts more than 15 days; input: days served in each month up to 31 August. -/
def completeMonths129 (daysPerMonth : List Nat) : Nat :=
  (daysPerMonth.filter (fun d => d > 15)).length

/-- Source: DLR 23/2023/A [anexo] art. 129 n.º 2 (vigor 1900-01-01). Holidays of a fixed-term teacher in service at
the end of the school year with less than one year of teaching: ⌈2,5 × months × 0,733⌉ = ⌈1,8325 × months⌉. -/
def fixedTermHolidays129 (months : Nat) : Nat := (months * 18325 + 9999) / 10000

/-- Source: DLR 23/2023/A [anexo] art. 129 n.º 2 (vigor 1900-01-01). Applies only to fixed-term teachers in service
at the end of the school year with less than one year of teaching; otherwise `none` (lei geral, n.º 1). -/
def holidays129 (fixedTerm inServiceAtEnd : Bool) (teachingDays : Nat) (daysPerMonth : List Nat) : Option Nat :=
  if fixedTerm && inServiceAtEnd && teachingDays < 365 then
    some (fixedTermHolidays129 (completeMonths129 daysPerMonth))
  else none

/-- Ceiling is exact: the result is the least integer ≥ 1,8325 × months. -/
theorem fixedTermHolidays129_is_ceiling (n : Nat) :
    fixedTermHolidays129 n * 10000 ≥ n * 18325 ∧
    (fixedTermHolidays129 n - 1) * 10000 < n * 18325 ∨ n = 0 := by
  unfold fixedTermHolidays129; omega

/-- With at most 12 complete months the formula never gives more than 22 days (12 months give 21,99 → 22). -/
theorem fixedTermHolidays129_le_22 : ∀ n, n ≤ 12 → fixedTermHolidays129 n ≤ 22 := by
  intro n h; unfold fixedTermHolidays129; omega

theorem fixedTermHolidays129_mono (a b : Nat) (h : a ≤ b) :
    fixedTermHolidays129 a ≤ fixedTermHolidays129 b := by
  unfold fixedTermHolidays129; exact Nat.div_le_div_right (by omega)

/-- Cliff of n.º 3: 15 days in a month count for nothing, 16 days count as a full month (2 holiday days). -/
theorem month129_cliff :
    fixedTermHolidays129 (completeMonths129 [15]) = 0 ∧
    fixedTermHolidays129 (completeMonths129 [16]) = 2 := by decide

/-- Situations of art. 129 n.º 5 that do not count as absences, plus any other absence. -/
inductive Absence129
  | orderedTravel        -- a)
  | lessonSwap           -- b) permuta, art. 113 n.º 5 a)
  | strikeOrUnion        -- c)
  | legalObligation      -- d) moment outside the teacher's control
  | legalDispensation    -- e)
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/A [anexo] art. 129 n.º 5 (vigor 1900-01-01). Whether an absence counts against n.º 4. -/
def counts129 : Absence129 → Bool
  | .other => true
  | _ => false

/-- Source: DLR 23/2023/A [anexo] art. 129 n.º 4 (vigor 1900-01-01). Three extra holiday days when the teacher has
no (counting) absence in the whole teaching year; usable this school year or, at the teacher's option, the next. -/
def extraDays129 (absences : List Absence129) : Nat :=
  if absences.any counts129 then 0 else 3

/-! ## Art. 130 — holiday periods -/

/-- One holiday period as proposed. -/
structure HolidayPeriod where
  businessDays : Nat
  /-- between school years or in the Natal/Carnaval/Páscoa interruptions -/
  inAllowedWindow : Bool
  /-- immediately after a maternity/paternity/parental leave -/
  afterParentalLeave : Bool
  /-- one of the exceptional 5-teaching-day authorizations of n.º 2 -/
  exceptionalTeachingDays : Bool

/-- Source: DLR 23/2023/A [anexo] art. 130 n.º 2 (vigor 1900-01-01). Exceptional holidays in teaching time: at most
5 teaching days, authorized by the management body, at most three times over the career. -/
def exceptional130Ok (days priorUses : Nat) (authorized : Bool) : Bool :=
  authorized && days ≤ 5 && priorUses < 3

/-- Source: DLR 23/2023/A [anexo] art. 130 n.º 1 e 3 (vigor 1900-01-01). Holidays in one period or in two, one of
which has at least 8 consecutive business days; every period lies in an allowed window, follows a parental leave,
or is an n.º 2 exception. -/
def holidayPlan130Ok (ps : List HolidayPeriod) : Bool :=
  let placed := ps.all (fun p => p.inAllowedWindow || p.afterParentalLeave || p.exceptionalTeachingDays)
  match ps with
  | [_] => placed
  | [a, b] => placed && (a.businessDays ≥ 8 || b.businessDays ≥ 8)
  | _ => false

/-! ## Art. 131 — carry-over -/

/-- Source: DLR 23/2023/A [anexo] art. 131 (vigor 1900-01-01). Holidays of one school year may be taken in the next,
for service convenience or the teacher's interest, with the executive body's agreement, up to 40 business days in
total together with those of that year. -/
def carryOver131Ok (serviceConvenience teacherInterest boardAgrees : Bool) (carried current : Nat) : Bool :=
  (serviceConvenience || teacherInterest) && boardAgrees && carried + current ≤ 40

/-! ## Arts. 134–135 — interruptions of teaching -/

/-- Source: DLR 23/2023/A [anexo] art. 134 n.º 3 (vigor 1900-01-01). Up to 5 days' dispensation as compensation for
exam/final-test correctors (regional, national or international) and exam secretariat staff. -/
def dispensation134Ok (corrector secretariat : Bool) (days : Nat) : Bool :=
  (corrector || secretariat) && days ≤ 5

/-- Source: DLR 23/2023/A [anexo] art. 135 n.º 1 e 2 (vigor 1900-01-01). Interruption periods: at most 30 days in
total per school year, each at most 10 days. -/
def interruptions135Ok (periods : List Nat) : Bool :=
  periods.foldl (· + ·) 0 ≤ 30 && periods.all (· ≤ 10)

theorem three_periods_meet_total (a b c : Nat) (ha : a ≤ 10) (hb : b ≤ 10) (hc : c ≤ 10) :
    interruptions135Ok [a, b, c] = true := by
  simp [interruptions135Ok, List.foldl]; omega

theorem four_periods_can_break_total : interruptions135Ok [10, 10, 10, 1] = false := by decide

/-! ## Art. 136 — absences -/

/-- Source: DLR 23/2023/A [anexo] art. 136 n.º 2 e 3 (vigor 1900-01-01). Whole absence days from the minutes of
absence accumulated over the school year: one day = weekly service minutes / 5. -/
def absenceDays136 (weeklyMinutes accumulatedMinutes : Nat) : Nat :=
  (5 * accumulatedMinutes) / weeklyMinutes

/-- Source: DLR 23/2023/A [anexo] art. 136 n.º 4 (vigor 1900-01-01). An absence from teaching that needs
authorization may be allowed only if the lesson plan was presented and a substitute is assured. -/
def authorizable136 (lessonPlanPresented substituteAssured : Bool) : Bool :=
  lessonPlanPresented && substituteAssured

theorem absenceDays136_full_week (w : Nat) (hw : 0 < w) : absenceDays136 w w = 5 := by
  unfold absenceDays136; exact Nat.mul_div_cancel 5 hw

/-! ## Art. 137 — absences to exams and meetings -/

inductive Duty137 | examService | evaluationMeeting | otherPedagogicalMeeting
  deriving DecidableEq, Repr

/-- Charge of an absence: whole days or teaching periods ("tempos letivos"). -/
inductive Charge | days (n : Nat) | tempos (n : Nat)
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/A [anexo] art. 137 n.º 1 e 2 (vigor 1900-01-01). Absence to exam service or to a student
evaluation meeting = one day; to another pedagogical meeting = two teaching periods. -/
def charge137 : Duty137 → Charge
  | .examService | .evaluationMeeting => .days 1
  | .otherPedagogicalMeeting => .tempos 2

inductive Ground137
  | marriage | parenthood | familyDeath | illness | prolongedIllness | workAccident
  | quarantine | legalObligation | certifiedIncident | other
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/A [anexo] art. 137 n.º 3 (vigor 1900-01-01). Absences to exam service or summative
evaluation meetings may be justified only on the grounds a)–i); other absences are not restricted here. -/
def justifiable137 (examOrSummative : Bool) (g : Ground137) : Bool :=
  !examOrSummative || g != .other

/-- An absence to exam service counts as a whole day even when, by the hour rule of art. 136, it would be less. -/
theorem exam_absence_vs_hour_rule :
    charge137 .examService = .days 1 ∧ absenceDays136 (22 * 60) 90 = 0 := by decide

/-! ## Art. 142 — absences on account of holidays -/

/-- Source: DLR 23/2023/A [anexo] art. 142 n.º 1 (vigor 1900-01-01). At most 2 business days per month and 13 per
school year. -/
def limits142Ok (perMonth : List Nat) : Bool :=
  perMonth.all (· ≤ 2) && perMonth.foldl (· + ·) 0 ≤ 13

/-- The yearly cap binds: two days in each of seven months already exceed it. -/
theorem cap142_binds : limits142Ok [2, 2, 2, 2, 2, 2, 1] = true ∧
    limits142Ok [2, 2, 2, 2, 2, 2, 2] = false := by decide

/-- Source: DLR 23/2023/A [anexo] art. 142 n.º 2 (vigor 1900-01-01). Request in writing at least 3 business days
before, or, if provably impossible, orally on the day and put in writing on the day of return. -/
def request142Ok (noticeBusinessDays : Nat) (provablyImpossible oralSameDay writtenOnReturn : Bool) : Bool :=
  noticeBusinessDays ≥ 3 || (provablyImpossible && oralSameDay && writtenOnReturn)

/-- Source: DLR 23/2023/A [anexo] art. 142 n.º 3 (vigor 1900-01-01). The authorization may be refused for service
convenience; it cannot be granted without the art. 136 n.º 4 requisites. -/
def mayRefuse142 (requisites136 serviceConvenienceAgainst : Bool) : Bool :=
  serviceConvenienceAgainst || !requisites136

/-- Source: DLR 23/2023/A [anexo] art. 142 n.º 4 (vigor 1900-01-01). Minutes charged for a partial absence from
teaching periods: the actual minutes (art. 136) while fewer than 4 days have been computed in the school year, a
whole day (weekly minutes / 5) afterwards, unless notified 3 days in advance. -/
def charge142 (weeklyMinutes priorComputedMinutes missedMinutes noticeDays : Nat) : Nat :=
  if 5 * priorComputedMinutes < 4 * weeklyMinutes || noticeDays ≥ 3 then missedMinutes
  else weeklyMinutes / 5

/-- Cliff of n.º 4: after 4 computed days, a 1-minute absence without notice is charged as a whole day. -/
theorem charge142_cliff (w : Nat) :
    charge142 w (4 * w / 5 + 1) 1 0 = w / 5 ∧ charge142 w (4 * w / 5 + 1) 1 3 = 1 := by
  unfold charge142; constructor
  · rw [if_neg]; simp; omega
  · simp

inductive Status142 | permanent | fixedTerm | induction
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/A [anexo] art. 142 n.º 5, 6 e 7 (vigor 1900-01-01). School years whose holidays may absorb
the absences (0 = this year, 1 = next): permanent staff may choose, fixed-term and induction-period teachers only
this year. -/
def deductibleYears142 : Status142 → List Nat
  | .permanent => [0, 1]
  | .fixedTerm | .induction => [0]

/-- Source: DLR 23/2023/A [anexo] art. 142 n.º 8 (vigor 1900-01-01). Whole-day absences cannot be deducted
immediately before or after the teaching interruptions. -/
def deductionPlacement142Ok (wholeDay adjacentToInterruption : Bool) : Bool :=
  !(wholeDay && adjacentToInterruption)

/-! ## Art. 143 — unpaid leave up to 90 days -/

/-- Source: DLR 23/2023/A [anexo] art. 143 n.º 1, 2 e 3 (vigor 1900-01-01). Permanent teacher with ≥ 3 years of
effective service; requested ≥ 30 days ahead; 30, 60 or 90 days, without interruption; no such leave in the last
three school years (`lastLeaveYear`). -/
def leave143Ok (permanent : Bool) (serviceYears noticeDays duration currentYear : Nat)
    (lastLeaveYear : Option Nat) : Bool :=
  permanent && serviceYears ≥ 3 && noticeDays ≥ 30 &&
    (duration == 30 || duration == 60 || duration == 90) &&
    (match lastLeaveYear with
     | none => true
     | some l => currentYear ≥ l + 3)

/-- Source: DLR 23/2023/A [anexo] art. 143 n.º 4 (vigor 1900-01-01). Return only after the whole leave. -/
def return143Ok (granted taken : Nat) : Bool := taken ≥ granted

theorem leave143_never_over_90 (p : Bool) (s n d c : Nat) (l : Option Nat)
    (h : leave143Ok p s n d c l = true) : d ≤ 90 := by
  simp [leave143Ok] at h; omega

/-! ## Arts. 144–145 — longer unpaid leave -/

/-- Source: DLR 23/2023/A [anexo] art. 144 n.º 1 (vigor 1900-01-01). One-year leave: coincides with the school year
and must be requested by 31 July of the preceding school year (`julyYear` = calendar year of that July). -/
def leave144RequestOk (request : Date) (julyYear : Nat) (coincidesWithSchoolYear : Bool) : Bool :=
  coincidesWithSchoolYear && onOrBefore request julyYear 7 31

/-- Source: DLR 23/2023/A [anexo] art. 144 n.º 2 (vigor 1900-01-01). The leave counts for retirement, survival and
health benefits iff the teacher keeps paying contributions on the pay at the date of the grant. -/
def leave144Counts (contributionsKept : Bool) : Bool := contributionsKept

/-- Source: DLR 23/2023/A [anexo] art. 145 n.º 1 e 2 (vigor 1900-01-01). Long unpaid leave: permanent teacher with
≥ 5 years of effective service, request by 31 July of the preceding school year, start and end on the school year
limits. -/
def leave145Ok (permanent : Bool) (serviceYears : Nat) (request : Date) (julyYear : Nat)
    (coincidesWithSchoolYear : Bool) : Bool :=
  permanent && serviceYears ≥ 5 && onOrBefore request julyYear 7 31 && coincidesWithSchoolYear

/-- Source: DLR 23/2023/A [anexo] art. 145 n.º 3, 4 e 6 (vigor 1900-01-01). Return request by the end of September
of the school year before the return (`septYear` = calendar year of that September); the teacher returns to an
existing vacancy of the group or to the first one arising; failing a placement the leave simply continues. -/
def return145RequestOk (request : Date) (septYear : Nat) : Bool := onOrBefore request septYear 9 30

/-! ## Arts. 146–153 — sabbatical leave -/

/-- Source: DLR 23/2023/A [anexo] art. 146 n.º 1 e 4 (vigor 1900-01-01). Eligibility: permanent teacher, rating Bom
or above, ≥ 8 years of uninterrupted teaching in Azores schools, and the leave starts at least three school years
before the expected retirement-eligibility school year. -/
def sabbaticalEligible146 (permanent ratingBomOrAbove : Bool) (uninterruptedYears startYear retirementYear : Nat) :
    Bool :=
  permanent && ratingBomOrAbove && uninterruptedYears ≥ 8 && startYear + 3 ≤ retirementYear

inductive Modality147 | masterDissertation | doctoralThesis | specializedCourse
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/A [anexo] art. 147 n.º 1 e 3 (vigor 1900-01-01). The project falls under one of the
modalities and is both relevant to teaching and feasible in the leave period. -/
def project147Ok (_m : Modality147) (relevantToTeaching feasible : Bool) : Bool :=
  relevantToTeaching && feasible

/-- Source: DLR 23/2023/A [anexo] art. 147 n.º 2 (vigor 1900-01-01). For a course longer than one year the leave is
for its last year (year index, from 1). -/
def sabbaticalCourseYear147 (courseYears : Nat) : Nat := if courseYears > 1 then courseYears else 1

/-- Source: DLR 23/2023/A [anexo] art. 148 n.º 2 (vigor 1900-01-01). Sabbatical in school year `s` and bolseiro
equiparação over school years `b0..b1`: at least two whole school years between them, in either order. -/
def gap148 (s b0 b1 : Nat) : Bool := s + 3 ≤ b0 || b1 + 3 ≤ s

/-- Source: DLR 23/2023/A [anexo] art. 154 n.º 3 (vigor 1900-01-01). Bolseiro over `b0..b1` and sabbatical in `s`:
at least two whole school years between them, in either order. -/
def gap154 (b0 b1 s : Nat) : Bool := b1 + 3 ≤ s || s + 3 ≤ b0

theorem gap148_eq_gap154 (s b0 b1 : Nat) : gap148 s b0 b1 = gap154 b0 b1 s := by
  unfold gap148 gap154; cases decide (s + 3 ≤ b0) <;> cases decide (b1 + 3 ≤ s) <;> rfl

/-- Source: DLR 23/2023/A [anexo] art. 148 n.º 1 (vigor 1900-01-01). The leave lasts one school year and counts as
effective teaching service. -/
def sabbaticalDuration148 : Nat × Bool := (1, true)

/-- Source: DLR 23/2023/A [anexo] art. 148 n.º 3 e 4 (vigor 1900-01-01). A second sabbatical needs 7 years of
teaching service after the end of the first, unless exceptionally authorized on the jury's proposal for merit. -/
def secondSabbatical148Ok (yearsSinceFirst : Nat) (juryProposal meritJustified : Bool) : Bool :=
  yearsSinceFirst ≥ 7 || (juryProposal && meritJustified)

/-- Source: DLR 23/2023/A [anexo] art. 148 n.º 5 (vigor 1900-01-01). Paid work during the sabbatical: only
precarious conferences, lectures or training actions, each of at most 30 hours. -/
def sabbaticalWorkOk148 (precarious : Bool) (activityHours : List Nat) : Bool :=
  activityHours.isEmpty || (precarious && activityHours.all (· ≤ 30))

/-- Source: DLR 23/2023/A [anexo] art. 149 n.º 1 (vigor 1900-01-01). At most five sabbaticals per school year. -/
def grants149Ok (granted : Nat) : Bool := granted ≤ 5

/-- Required parts of the sabbatical application (art. 149 n.ºs 2–4, 6). -/
structure Application149 where
  identification : Bool
  objective : Bool
  trainingProject : Bool
  biographicalRecord : Bool
  notBoundToThreeYears : Bool
  curriculum : Bool
  /-- only for specialized courses (n.º 4) -/
  enrolmentOrPreEnrolment : Bool
  studyPlan : Bool
  /-- only for applied research (n.º 6) -/
  researchPlanAndOpinion : Bool

/-- Source: DLR 23/2023/A [anexo] art. 149 n.º 2, 3, 4 e 6 (vigor 1900-01-01). Application lodged by 15 May of the
preceding school year (`mayYear` = calendar year of that May) with every required element. -/
def application149Ok (a : Application149) (m : Modality147) (appliedResearch : Bool) (lodged : Date)
    (mayYear : Nat) : Bool :=
  onOrBefore lodged mayYear 5 15 &&
  a.identification && a.objective && a.trainingProject && a.biographicalRecord &&
  a.notBoundToThreeYears && a.curriculum &&
  (m != .specializedCourse || (a.enrolmentOrPreEnrolment && a.studyPlan)) &&
  (!appliedResearch || a.researchPlanAndOpinion)

/-- Source: DLR 23/2023/A [anexo] art. 149 n.º 5 (vigor 1900-01-01). A pre-enrolment must be followed by proof of
enrolment by the end of July of the same year, or by a justification from the institution. -/
def enrolmentProof149Ok (preEnrolmentOnly : Bool) (proof : Option Date) (mayYear : Nat) (justified : Bool) :
    Bool :=
  !preEnrolmentOnly || justified ||
    (match proof with
     | some d => onOrBefore d mayYear 7 31
     | none => false)

/-- Source: DLR 23/2023/A [anexo] art. 152 n.º 1 e 2 (vigor 1900-01-01). Decision within 90 days after the
application deadline; hierarchical appeal within 15 days of notification, without suspensive effect
(second component). -/
def decision152 (daysAfterDeadline : Nat) (appealDays : Option Nat) : Bool × Bool :=
  (daysAfterDeadline ≤ 90, match appealDays with | some d => d ≤ 15 | none => false)

/-- Source: DLR 23/2023/A [anexo] art. 153 n.º 1 e 3 (vigor 1900-01-01). Report within 180 days of the end of the
leave, extendable by up to 90 days by reasoned dispatch. -/
def reportOnTime153 (daysAfterEnd extension : Nat) : Bool :=
  extension ≤ 90 && daysAfterEnd ≤ 180 + extension

/-- Source: DLR 23/2023/A [anexo] art. 153 n.º 2 (vigor 1900-01-01). Without the report the teacher repays the pay of
the leave and cannot get a second sabbatical, unless the obligations are later met: (repay, secondBarred). -/
def reportConsequences153 (reportSubmitted laterComplied : Bool) : Bool × Bool :=
  (!reportSubmitted, !reportSubmitted && !laterComplied)

theorem report153_max_270 (d e : Nat) (h : reportOnTime153 d e = true) : d ≤ 270 := by
  simp [reportOnTime153] at h; omega

/-! ## Arts. 154–161 — equiparação a bolseiro -/

/-- Source: DLR 23/2023/A [anexo] art. 154 n.º 4 (vigor 1900-01-01). After the equiparação the teacher must serve in
the regional system at least 50 % of its period (months). -/
def returnService154Ok (periodMonths servedMonths : Nat) : Bool := 2 * servedMonths ≥ periodMonths

/-- Source: DLR 23/2023/A [anexo] art. 156 n.º 1 (vigor 1900-01-01). Cumulative requirements: permanent post in an
Azores school, 5 years of effective service at the start, rating ≥ Bom in the last appraisal, not bound to the
three-year module of a competition. -/
def bolseiroEligible156 (permanentAzores : Bool) (serviceYears : Nat) (ratingBomOrAbove boundToModule : Bool) :
    Bool :=
  permanentAzores && serviceYears ≥ 5 && ratingBomOrAbove && !boundToModule

/-- Source: DLR 23/2023/A [anexo] art. 156 n.º 2 (vigor 1900-01-01). The equiparação ends automatically at the end
of the school year if a requirement is lost, or on placement in another school with a priority that imposes a
minimum stay. -/
def ceases156 (stillEligible placedElsewhereWithStayModule : Bool) : Bool :=
  !stillEligible || placedElsewhereWithStayModule

inductive Purpose159
  | general (situationExceedsYear : Bool)
  | doctorate (exceptionalExtension : Bool)
  | master (onlyDissertationOrCourse : Bool)

/-- Source: DLR 23/2023/A [anexo] art. 159 n.º 1, 2 e 3 (vigor 1900-01-01). Maximum duration in school years:
1 (2 when the situation exceeds a year); doctorate 3 (+1 exceptionally); master 2 (1 for dissertation or
specialized course only). -/
def maxDuration159 : Purpose159 → Nat
  | .general e => if e then 2 else 1
  | .doctorate x => if x then 4 else 3
  | .master o => if o then 1 else 2

/-- Source: DLR 23/2023/A [anexo] art. 159 n.º 4 (vigor 1900-01-01). Early cessation on request, for supervening
reasons not attributable to the teacher. -/
def earlyCessation159 (supervening notAttributable requested : Bool) : Bool :=
  supervening && notAttributable && requested

theorem maxDuration159_le_4 (p : Purpose159) : maxDuration159 p ≤ 4 := by
  cases p <;> simp [maxDuration159] <;> split <;> omega

/-- Combined with art. 154 n.º 4, the return-service obligation never exceeds two school years (24 months). -/
theorem return_obligation_le_24 (p : Purpose159) :
    returnService154Ok (12 * maxDuration159 p) 24 = true := by
  have := maxDuration159_le_4 p; simp [returnService154Ok]; omega

/-- Source: DLR 23/2023/A [anexo] art. 160 (vigor 1900-01-01). Paid work during the equiparação only when sporadic,
for conferences, lectures or training totalling at most 30 hours per school year. -/
def bolseiroWorkOk160 (sporadic : Bool) (activityHours : List Nat) : Bool :=
  activityHours.isEmpty || (sporadic && activityHours.foldl (· + ·) 0 ≤ 30)

theorem sabbatical_hours_looser_than_bolseiro :
    sabbaticalWorkOk148 true [20, 20, 20] = true ∧ bolseiroWorkOk160 true [20, 20, 20] = false := by decide

/-- Source: DLR 23/2023/A [anexo] art. 161 n.º 1 e 2 (vigor 1900-01-01). Part-time equiparação: at most 50 % of the
teaching component (milli-percent), at most one school year, with no teaching-time reduction and no overtime. -/
def partTime161Ok (share : Rate) (years : Nat) (otherReduction overtime : Bool) : Bool :=
  0 < share && share ≤ 50000 && years ≤ 1 && !otherReduction && !overtime

end Law.Acts.DLR_23_2023_A.P027
