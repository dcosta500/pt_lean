import Law.Common

/-!
# DLR 6/2008/M (Madeira teaching-career statute), annex, articles 83 to 99 (batch 014)

## Articles formalized
* 83: holidays of a contracted teacher with less than one year of teaching (2,5 days per complete month × 0,833,
  rounded up; a month is "complete" when it lasts more than 15 days).
* 84: when holidays are taken (between school years, exception of n.º 2), split into at most two periods, one of
  at least 8 consecutive working days; fallback marking by the school board.
* 85: carry-over of holidays to the next calendar year, ceiling of 40 working days, conditions.
* 88: concept of absence; time units (1 h / 45 min); one day of absence = ⌈weekly lective units / 5⌉; exams and
  summative-assessment meetings count as one day; other pedagogical meetings as two lective units; the closed list
  of justifications for exam/assessment absences; lesson plan for authorised absences.
* 92: absences charged to holidays (2 working days per month, 7 per year), probation restriction, 3-working-day
  notice or same-day oral report, the 4-day ceiling of n.º 4.
* 93: absences equated to effective service (n.º 1 a)-j), n.º 2 parental licences).
* 94: unpaid leave up to 90 days (eligibility, 30/60/90 blocks, 3-year bar, return only after full use).
* 95: unpaid leave for one year, n.º 2 (counting for pension/ADSE when contributions are kept).
* 96: long unpaid leave (eligibility, return request deadline, stay on leave if no placement).
* 97: sabbatical licence (eligibility, one school year, at most two).
* 98: training release (10 hours per school year in the non-lective component; 5 consecutive or 8 interpolated
  working days per school year).
* 99: equiparação a bolseiro (eligibility, 50 % deduction, 2-school-year gap with the sabbatical, service duty and
  repayment).

## Modelling choices and readings
* Day counts are inputs in working days (`Nat`); the statute's calendars are not modelled.
* 83 n.º 2: «número inteiro correspondente a dois dias e meio por mês completo» admits two readings: (A) the integer
  part of 2,5 × months is taken before multiplying by 0,833; (B) 2,5 × months is multiplied as is. They differ by
  one day (B higher) exactly for 1, 3 and 5 complete months and coincide otherwise (`readings_differ_iff`).
  Reading A is the primary definition. Either way the result never exceeds 25 days (`holidays_le_25`).
* 83 n.º 3: service is given as complete months plus a remainder in days; the remainder counts as a month when it
  exceeds 15 days.
* 88 n.º 3 speaks of "horas"; the weekly lective component is taken in the time units of n.º 2 (1 h or 45 min).
* 92 n.º 4 is read as: lective-unit absences charged to holidays are converted into days by 88 n.º 3 while the
  total stays within 4 days; beyond that, every further absence counts as a whole day.
* 94 n.º 3: the 3-year bar is given as whole years elapsed since the previous leave of the same kind.
* 96 n.º 4: a school year is identified by the calendar year in which it starts; the request for return in school
  year R is due by 30 September of calendar year R − 1.
* 97 n.º 1 «até ao limite de duas»: "duas" agrees with "licença(s)" (ano is masculine), read as at most two
  sabbaticals in the career.
* 98 n.º 5: a release taken in one block may last 5 working days; split into several blocks, it may total 8.
* 99 n.º 2: the deduction is kept exact in half-days (the statute gives no rounding); the art. 53 reduction itself
  is an input (art. 53 was not read in this batch).
* Judgment facts (conveniência de serviço, interesse do docente, funcionamento assegurado, acordo, comprovadamente
  impossível/inviável, avaliação ≥ Bom) are `Bool` inputs.

## Notes (not findings)
* 93 n.º 1 jumps from h) to j): there is no subparagraph i). Drafting slip, no effect.
* 94 n.º 1 says "até 90 dias" but n.º 2 only admits 30, 60 or 90 days (`no_45_day_leave`); n.º 2 specifies n.º 1.
* 88 n.º 3 rounds up: when the weekly lective units are not a multiple of 5, absences to all of one week's units
  in separate lective units add up to fewer than 5 days (`partial_week_lt_five_days`). Consequence of the
  rounding rule, not an error.
* 98 n.º 5: splitting a release raises the ceiling from 5 to 8 days (`split_release_allows_more`), as the text says.
* Left out: 83 n.º 1 and the "lei geral" holiday entitlement (not in the batch), 95 n.º 1 and 96 n.º 2
  (preferences only), 97 n.º 2, 98 n.ºs 1-3 (purposes, preferences, portaria), 99 n.º 1 reference to DL 272/88
  and DL 282/89 (not read).

## Findings
None.
-/

namespace Law.Acts.DLR_6_2008_M.P014

/-! ## Art. 83 — holidays of a contracted teacher with less than one year -/

/-- Source: DLR 6/2008/M [anexo] art. 83 n.º 3 (vigor 1900-01-01). A remainder of more than 15 days counts as a
complete month of service. -/
def completeMonths (fullMonths remainderDays : Nat) : Nat :=
  fullMonths + (if remainderDays > 15 then 1 else 0)

/-- Source: DLR 6/2008/M [anexo] art. 83 n.º 2 (vigor 1900-01-01). Reading A: ⌈⌊2,5 × m⌋ × 0,833⌉ days. -/
def holidaysA (m : Nat) : Nat :=
  ((5 * m / 2) * 833 + 999) / 1000

/-- Source: DLR 6/2008/M [anexo] art. 83 n.º 2 (vigor 1900-01-01). Reading B: ⌈2,5 × m × 0,833⌉ days. -/
def holidaysB (m : Nat) : Nat :=
  (5 * m * 833 + 1999) / 2000

/-- Source: DLR 6/2008/M [anexo] art. 83 n.º 2 (vigor 1900-01-01). Entitlement of a contracted teacher in service
when the school year ends, with less than one year of teaching; months counted up to 31 August. `none` when the
case of n.º 2 does not apply. -/
def contractedHolidays (contracted inServiceAtYearEnd lessThanOneYear : Bool)
    (fullMonths remainderDays : Nat) : Option Nat :=
  if contracted && inServiceAtYearEnd && lessThanOneYear then
    some (holidaysA (completeMonths fullMonths remainderDays))
  else none

theorem readings_differ_iff :
    ∀ m : Fin 13, (holidaysA m.val ≠ holidaysB m.val ↔ (m.val = 1 ∨ m.val = 3 ∨ m.val = 5)) := by decide

theorem readings_differ_by_one :
    ∀ m : Fin 13, holidaysB m.val = holidaysA m.val ∨ holidaysB m.val = holidaysA m.val + 1 := by decide

/-- With less than a year of teaching at most 12 complete months fit before 31 August: never more than 25 days. -/
theorem holidays_le_25 : ∀ m : Fin 13, holidaysA m.val ≤ 25 ∧ holidaysB m.val ≤ 25 := by decide

theorem twelve_months_25_days : holidaysA 12 = 25 := by decide

/-- 16 days of service already give a month, and thus 2 (reading A) or 3 (reading B) days. -/
theorem sixteen_days_one_month : completeMonths 0 16 = 1 ∧ completeMonths 0 15 = 0 := by decide

/-! ## Art. 84 — when and how holidays are taken -/

/-- Source: DLR 6/2008/M [anexo] art. 84 n.ºs 1-2 (vigor 2012-08-30). Holidays may fall in a lective-break period
only when the days due exceed the gap between school years and the service is assured. -/
def mayUseLectiveBreaks (daysDue gapBetweenYears : Nat) (serviceAssured : Bool) : Bool :=
  decide (daysDue > gapBetweenYears) && serviceAssured

/-- Source: DLR 6/2008/M [anexo] art. 84 n.º 3 (vigor 2012-08-30). One period, or two with one of at least eight
consecutive working days. -/
def validSplit : List Nat → Bool
  | [_] => true
  | [a, b] => decide (a ≥ 8 ∨ b ≥ 8)
  | _ => false

/-- Source: DLR 6/2008/M [anexo] art. 84 n.ºs 4-5 (vigor 2012-08-30). Who marks the holidays: by agreement, else
the school's management board (within the inter-year period of n.º 1). -/
inductive Marker | agreement | schoolBoard
  deriving DecidableEq, Repr

def marker (agreementReached : Bool) : Marker :=
  if agreementReached then .agreement else .schoolBoard

theorem two_short_periods_invalid : validSplit [7, 7] = false := by decide
theorem three_periods_invalid : ∀ a b c, validSplit [a, b, c] = false := by intros; rfl

/-! ## Art. 85 — carry-over -/

/-- Source: DLR 6/2008/M [anexo] art. 85 (vigor 2012-08-30). Last year's holidays may be taken this calendar year
together with this year's, up to 40 working days in total, for service convenience or teacher interest, with the
school's interests safeguarded and board agreement. -/
def carryOverAllowed (carried current : Nat) (serviceConvenience teacherInterest schoolSafeguarded
    boardAgreement : Bool) : Bool :=
  (serviceConvenience || teacherInterest) && schoolSafeguarded && boardAgreement
    && decide (carried + current ≤ 40)

/-! ## Art. 88 — absences -/

/-- Source: DLR 6/2008/M [anexo] art. 88 n.º 2 (vigor 2023-07-27). Length in minutes of the time unit. -/
inductive Level | preschool | firstCycle | secondCycle | thirdCycle | secondary
  deriving DecidableEq, Repr

def unitMinutes : Level → Nat
  | .preschool | .firstCycle => 60
  | _ => 45

/-- Source: DLR 6/2008/M [anexo] art. 88 n.º 3 (vigor 2023-07-27). Units of absence equal to one day:
⌈weekly lective units / 5⌉. -/
def unitsPerDay (weeklyUnits : Nat) : Nat := (weeklyUnits + 4) / 5

/-- Source: DLR 6/2008/M [anexo] art. 88 n.ºs 3, 6 (vigor 2023-07-27). Partial absences accumulated over the school
year: whole days counted and units left over. -/
def accumulatedDays (weeklyUnits unitsMissed : Nat) : Nat × Nat :=
  (unitsMissed / unitsPerDay weeklyUnits, unitsMissed % unitsPerDay weeklyUnits)

/-- Source: DLR 6/2008/M [anexo] art. 88 n.ºs 4-5 (vigor 2023-07-27). How an absence is valued. -/
inductive Absence | examService | summativeMeeting | otherPedagogicalMeeting | units (n : Nat)
  deriving DecidableEq, Repr

inductive Value | oneDay | lectiveUnits (n : Nat)
  deriving DecidableEq, Repr

def absenceValue : Absence → Value
  | .examService | .summativeMeeting => .oneDay
  | .otherPedagogicalMeeting => .lectiveUnits 2
  | .units n => .lectiveUnits n

/-- Source: DLR 6/2008/M [anexo] art. 88 n.º 7 (vigor 2023-07-27). Grounds of justification. -/
inductive Ground
  | marriage | maternity | birth | familyDeath | illness | prolongedIllness | serviceAccident
  | prophylacticIsolation | legalObligation | other
  deriving DecidableEq, Repr

/-- Source: DLR 6/2008/M [anexo] art. 88 n.º 7 (vigor 2023-07-27). Exam and summative-meeting absences are
justifiable only on the closed list of grounds; others follow the general regime (input). -/
def justifiable (a : Absence) (g : Ground) (generalRegimeAllows : Bool) : Bool :=
  match a with
  | .examService | .summativeMeeting => g != .other
  | _ => generalRegimeAllows

/-- Source: DLR 6/2008/M [anexo] art. 88 n.º 8 (vigor 2023-07-27). An absence needing authorisation may be allowed
only if the lesson plan was handed in. -/
def authorisable (lessonPlanSubmitted : Bool) : Bool := lessonPlanSubmitted

theorem exam_absence_other_ground_never : ∀ b, justifiable .examService .other b = false := by decide

/-- 22 weekly units: a day is 5 units, so a week's 22 units missed one by one make 4 days and 2 units. -/
theorem partial_week_lt_five_days :
    ∀ w : Fin 60, w.val % 5 ≠ 0 → (accumulatedDays w.val w.val).1 < 5 := by decide

/-! ## Art. 92 — absences charged to holidays -/

/-- Source: DLR 6/2008/M [anexo] art. 92 n.º 1 (vigor 2012-08-30). Taking `d` more days in a month already showing
`thisMonth` days, with `thisYear` days in the year: at most 2 per month and 7 per year. -/
def chargeableToHolidays (thisMonth thisYear d : Nat) : Bool :=
  decide (thisMonth + d ≤ 2 ∧ thisYear + d ≤ 7)

/-- Source: DLR 6/2008/M [anexo] art. 92 n.º 2 (vigor 2012-08-30). A teacher on probation may have them deducted
only from the holidays of the same year. -/
def deductibleFromYear (onProbation : Bool) (absenceYear holidayYear : Nat) : Bool :=
  !onProbation || absenceYear == holidayYear

/-- Source: DLR 6/2008/M [anexo] art. 92 n.º 3 (vigor 2012-08-30). Written request at least 3 working days before;
if that is provably impossible, oral report on the day, put in writing on return. -/
def requestRegular (workingDaysBefore : Nat) (writtenRequest proveImpossible oralSameDay writtenOnReturn : Bool) :
    Bool :=
  (writtenRequest && decide (workingDaysBefore ≥ 3)) || (proveImpossible && oralSameDay && writtenOnReturn)

/-- Source: DLR 6/2008/M [anexo] art. 92 n.º 4 (vigor 2012-08-30). Days charged for `k` lective-unit absences, each
of `n` units: converted by art. 88 n.º 3 up to 4 days; once 4 days are reached, each further absence is a day. -/
def unitAbsencesCharged (weeklyUnits : Nat) : List Nat → (wholeDays units : Nat) → Nat
  | [], d, u => d + u / unitsPerDay weeklyUnits
  | n :: rest, d, u =>
    if d + u / unitsPerDay weeklyUnits ≥ 4 then unitAbsencesCharged weeklyUnits rest (d + 1) u
    else unitAbsencesCharged weeklyUnits rest d (u + n)

/-- With 22 weekly units (5 per day): 20 single-unit absences make 4 days; the next two count a day each. -/
theorem fourth_day_cliff :
    unitAbsencesCharged 22 (List.replicate 20 1) 0 0 = 4 ∧
    unitAbsencesCharged 22 (List.replicate 22 1) 0 0 = 6 := by decide

/-- The yearly cap binds before the monthly one is exhausted every month: 2 days in four months exceed 7. -/
theorem year_cap_binds : chargeableToHolidays 0 6 2 = false ∧ chargeableToHolidays 0 6 1 = true := by decide

theorem max_seven_per_year : ∀ m y d, chargeableToHolidays m y d = true → y + d ≤ 7 := by
  intro m y d h; simp [chargeableToHolidays] at h; omega

/-! ## Art. 93 — absences equated to effective service -/

/-- Source: DLR 6/2008/M [anexo] art. 93 n.ºs 1-2 (vigor 2012-08-30). Statute-specific absences equated to
effective service (besides those in other legislation). -/
inductive Equated
  | childAssistance | illness | prolongedIllness | workerStudentExam (coveredByArt91 : Bool)
  | sabbaticalOrBolseiro | trainingReleaseArt98 | strike | competitionExam
  | schoolVisitForChild (hours : Nat) (priorThisTrimester : Nat)
  | pregnancyRiskLeave | pregnancyInterruptionLeave | parentalLeave | adoptionLeave | complementaryParental
  | other
  deriving DecidableEq, Repr

def equatedToService : Equated → Bool
  | .workerStudentExam c => c
  | .schoolVisitForChild h prior => decide (h ≤ 4 ∧ prior = 0)
  | .other => false
  | _ => true

theorem second_visit_in_trimester_not_equated : ∀ h, equatedToService (.schoolVisitForChild h 1) = false := by
  intro h; simp [equatedToService]

/-! ## Art. 94 — unpaid leave up to 90 days -/

/-- Source: DLR 6/2008/M [anexo] art. 94 n.ºs 1-3 (vigor 2012-08-30). Request admissible: open-ended contract, at
least 3 years of teaching, a block of 30, 60 or 90 days, none already this calendar year, and at least 3 years
since a previous such leave. -/
def leave90Admissible (openEnded : Bool) (yearsService days : Nat) (alreadyThisYear : Bool)
    (yearsSincePrevious : Option Nat) : Bool :=
  openEnded && decide (yearsService ≥ 3) && (days == 30 || days == 60 || days == 90) && !alreadyThisYear
    && (match yearsSincePrevious with | none => true | some y => decide (y ≥ 3))

/-- Source: DLR 6/2008/M [anexo] art. 94 n.º 4 (vigor 2012-08-30). Return only after the whole leave is used. -/
def leave90MayReturn (granted used : Nat) : Bool := decide (used ≥ granted)

theorem no_45_day_leave : ∀ o y a p, leave90Admissible o y 45 a p = false := by
  intro o y a p; simp [leave90Admissible]

/-! ## Art. 95 — unpaid leave for one year -/

/-- Source: DLR 6/2008/M [anexo] art. 95 n.º 2 (vigor 1900-01-01). The leave counts for pension, survivors and ADSE
only if the teacher keeps paying contributions on the pay at the date of grant. -/
def yearLeaveCountsForPension (keepsContributions : Bool) : Bool := keepsContributions

/-! ## Art. 96 — long unpaid leave -/

/-- Source: DLR 6/2008/M [anexo] art. 96 n.º 1 (vigor 2012-08-30). Open-ended contract and at least five years of
effective teaching. -/
def longLeaveEligible (openEnded : Bool) (yearsEffective : Nat) : Bool :=
  openEnded && decide (yearsEffective ≥ 5)

/-- Source: DLR 6/2008/M [anexo] art. 96 n.º 4 (vigor 2012-08-30). Deadline for the request to return in the school
year starting in calendar year `r`: end of September of the previous school year. -/
def returnRequestDeadline (r : Nat) : Date := ⟨r - 1, 9, 30⟩

def returnRequestTimely (r : Nat) (filed : Date) : Bool := decide (filed ≤ returnRequestDeadline r)

/-- Source: DLR 6/2008/M [anexo] art. 96 n.ºs 3, 5, 6 (vigor 2012-08-30). Outcome: back to the home quadro when a
vacancy exists, otherwise placement by competition if obtained, otherwise the leave continues. -/
inductive LongLeaveOutcome | homeQuadro | competitionPlacement | stillOnLeave
  deriving DecidableEq, Repr

def longLeaveOutcome (timelyRequest vacancyInHome placedByCompetition : Bool) : LongLeaveOutcome :=
  if timelyRequest && vacancyInHome then .homeQuadro
  else if placedByCompetition then .competitionPlacement
  else .stillOnLeave

theorem deadline_2027 : returnRequestTimely 2027 ⟨2026, 9, 30⟩ = true ∧
    returnRequestTimely 2027 ⟨2026, 10, 1⟩ = false := by decide

/-! ## Art. 97 — sabbatical -/

/-- Source: DLR 6/2008/M [anexo] art. 97 n.º 1 (vigor 2012-08-30). Eligibility for a one-school-year sabbatical:
open-ended contract, appraisal ≥ Bom, at least 8 years of uninterrupted teaching, fewer than two previous ones. -/
def sabbaticalEligible (openEnded appraisalAtLeastBom : Bool) (yearsUninterrupted priorSabbaticals : Nat) : Bool :=
  openEnded && appraisalAtLeastBom && decide (yearsUninterrupted ≥ 8) && decide (priorSabbaticals < 2)

/-! ## Art. 98 — training release -/

/-- Source: DLR 6/2008/M [anexo] art. 98 n.ºs 3-4 (vigor 2012-08-30). Teacher-initiated training in the
non-lective component: only if breaks are provably unworkable or insufficient, up to 10 hours per school year. -/
def nonLectiveTrainingAllowed (breaksUnworkable : Bool) (hoursThisYear h : Nat) : Bool :=
  breaksUnworkable && decide (hoursThisYear + h ≤ 10)

/-- Source: DLR 6/2008/M [anexo] art. 98 n.º 5 (vigor 2012-08-30). Release per school year, given as blocks of
consecutive working days: one block up to 5 days, several blocks up to 8 in total. -/
def releaseWithinCap : List Nat → Bool
  | [] => true
  | [d] => decide (d ≤ 5)
  | ds => decide (ds.foldl (· + ·) 0 ≤ 8)

theorem split_release_allows_more : releaseWithinCap [6] = false ∧ releaseWithinCap [4, 4] = true := by decide

/-! ## Art. 99 — equiparação a bolseiro -/

/-- Source: DLR 6/2008/M [anexo] art. 99 n.º 1 (vigor 2012-08-30). Eligibility: open-ended contract, appraisal
≥ Bom, at least 5 years of uninterrupted teaching. -/
def bolseiroEligible (openEnded appraisalAtLeastBom : Bool) (yearsUninterrupted : Nat) : Bool :=
  openEnded && appraisalAtLeastBom && decide (yearsUninterrupted ≥ 5)

/-- Source: DLR 6/2008/M [anexo] art. 99 n.º 2 (vigor 2012-08-30). Art. 53 reduction left after deducting 50 % of
the maximum bolseiro period, both in days; result in half-days, floored at 0. -/
def reductionAfterBolseiroHalfDays (art53ReductionDays maxPeriodDays : Nat) : Nat :=
  2 * art53ReductionDays - maxPeriodDays

/-- Source: DLR 6/2008/M [anexo] art. 99 n.º 3 (vigor 2012-08-30). At least two school years between a sabbatical
and an equiparação a bolseiro, in either order. -/
def gapWithSabbaticalOk (schoolYearsBetween : Nat) : Bool := decide (schoolYearsBetween ≥ 2)

/-- Source: DLR 6/2008/M [anexo] art. 99 n.ºs 4-5 (vigor 2012-08-30). Required years of service in the Region
(the whole period granted) and, on breach, no new grant and repayment of all pay received. -/
structure BolseiroDuty where
  requiredYears : Nat
  newGrantBarred : Bool
  repayAllPay : Bool
  deriving DecidableEq, Repr

def bolseiroDuty (periodYears yearsServedAfter : Nat) : BolseiroDuty :=
  let breach := decide (yearsServedAfter < periodYears)
  { requiredYears := periodYears, newGrantBarred := breach, repayAllPay := breach }

/-- Sabbatical eligibility implies bolseiro eligibility (8 ≥ 5 years), on the same contract and appraisal. -/
theorem sabbatical_implies_bolseiro :
    ∀ o a y p, sabbaticalEligible o a y p = true → bolseiroEligible o a y = true := by
  intro o a y p h
  cases o <;> cases a <;> simp_all [sabbaticalEligible, bolseiroEligible] <;> omega

end Law.Acts.DLR_6_2008_M.P014
