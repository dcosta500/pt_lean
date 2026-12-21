import Law.Common

/-!
# DL 165/2006 — Portuguese teaching abroad (EPE): coordinators and teaching staff, batch 007

## Articles formalized (all [corpo])
15 (coordinators' commission: 3 years renewable, report 90 days / decision 60 days before term, early end with
60 days' notice), 18-A (15-day presentation, absences over 3 days need authorisation), 18-B (SIADAP 2 evaluators,
45-day objectives document), 19-D (5 working days to present, absences over 3 working days communicated),
19-E (first activity report within 30 days, recipient), 20 (teachers' 2-year commission renewable only with
"Bom" or better, decision 45 days before term), 23 (qualitative scale 1–10, quotas 25 % / 5 %, deadlines 5 / 10 / 15
working days, evaluator), 24 (35 hours a week), 25 (lective component ranges, monodocência floor, host-country
rule, reduction, 5 consecutive hours), 26 n.º 2 i) (substitutions < 30 days, ≤ 2 h/week), 27-A (holidays between
school years, one or two periods, 8 working days minimum), 27-B (what counts as one day of absence),
30 (cessation grounds, 30-day notice, 120-day request, 60-day absence rule with exceptions, indemnity),
31 (candidate requirements, two-year bar), 36 (social-protection regime, insurance split 35 / 65 with cap).

## Modelling choices and readings
* Day counts are calendar days on `Law.Date` unless the text says "dias úteis"; working days are Monday–Friday
  minus a holiday predicate (input). "até N dias antes do termo" = on or before `term − N`.
* "anos" of a commission: calendar anniversaries (`addYears`, 29 February not normalised).
* Art. 23 n.º 6: scores in tenths (10 = 1,0 … 100 = 10,0). With one decimal the five bands partition [1, 10]
  (`mencao_total`); with two decimals scores such as 8,95 fall in no band (`mencao_gap_hundredths`). The text does
  not state the precision; noted only.
* Art. 23 n.º 7 "percentagens máximas": a quota is respected iff `count * 100 ≤ pct * staff` (no rounding up, the
  text gives none). Then a coordination with fewer than 20 evaluated teachers can award no "Excelente"
  (`no_excelente_below_20`). Noted only.
* Art. 30 n.º 2: months of the vínculo are whole months (input); the tier test "comissão cumprida não exceda
  seis meses" is applied to the same count.
* Art. 31 n.º 3: "a) …; ou b) …; c) …" read as three alternatives (main); the cumulative reading
  "(a ou b) e c)" is also encoded and `leitor_readings_differ` shows where they part.
* Judgment calls (force majeure, "manifestamente impossível", "causa imputável", qualifications deemed
  adequate, homologation) are Bool inputs.

## Notes (not findings)
* Art. 25 n.º 3 cites "subalínea i) da alínea a) do n.º 1", but n.º 1 a) has no subalíneas; read as n.º 1 a)
  (professors, 22–25 h). Its floor "pelo menos vinte e duas horas" equals the minimum of that range, so n.º 3 never
  admits a schedule n.º 1 a) rejects (`monodocencia_floor_adds_nothing`). Dead clause after the 2012 amendment.
* Art. 36 n.º 5 caps the worker's 35 % share of the insurance premium at the RGSS contribution, but no paragraph
  says who bears the excess; when the cap binds, the two shares fall short of the premium
  (`insurance_shortfall_when_capped`). Read as left to Camões; noted only.
* Art. 20 n.º 4 / 30 n.º 1 b): the consequence of a late communication (after 45 days before term) is not stated.
* Art. 31 n.º 13: the start of the two-year bar is not stated; the time elapsed is an input.
* Art. 15 n.º 6, 23 n.º 1/13/15, 18-B n.º 1/4, 36 n.º 1/6/8 only point to other acts or internal rules.

## Findings
* Art. 30 n.º 2: depends on the reading. The indemnity is «Três dias de remuneração base por cada
  mês de duração do vínculo» while the commission «não exceda seis meses» (a)) and «Dois dias» when
  it exceeds them (b)). With each rate applied to all the months served, a commission ended after 7
  or 8 months yields less (14 / 16 days) than one ended at 6 months (18 days):
  `indemnity_drops_after_six_months`.
  - The indemnity is meant to grow with the service: the fall is a defect.
  - The two alíneas are tiers chosen by the law, with a lower rate for the longer commissions: the
    amount falls, but no provision contradicts another. No defect.
  If b) paid the 2 days only for the months after the sixth there would be no fall, but its text
  says «por cada mês de duração do vínculo».

## Left out
Art. 25 n.º 2 (completion activities), 26 n.º 1-3 (content of the non-lective component, except i)),
31 n.º 5-11, 14-15 (procedure, notice contents), 36 n.º 8 (health co-payment by internal rule).
-/

namespace Law.Acts.DL_165_2006.P007

open Law

/-! ## Date helpers -/

/-- Calendar anniversaries (29 February not normalised). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- `a` is on or before `b`. -/
def onOrBefore (a b : Date) : Bool := a.toDays ≤ b.toDays

/-- `act` is on or before `N` days before `term`. -/
def atLeastBefore (act term : Date) (n : Nat) : Bool := act.toDays + n ≤ term.toDays

/-- `act` is within `n` calendar days from `start` (inclusive). -/
def withinDays (start act : Date) (n : Nat) : Bool :=
  start.toDays ≤ act.toDays && act.toDays ≤ start.toDays + n

def isWorkingDay (hol : Date → Bool) (t : Date) : Bool := Date.weekday t < 5 && !hol t

/-- First working day strictly after `t`, searching at most `fuel` days. -/
def nextWorkingDay (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let n := t.addDays 1
    if isWorkingDay hol n then n else nextWorkingDay hol n fuel

/-- The `k`-th working day after `t`. -/
def addWorkingDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => addWorkingDays hol (nextWorkingDay hol t 366) k

/-- `act` is within `k` working days from `start`. -/
def withinWorkingDays (hol : Date → Bool) (start act : Date) (k : Nat) : Bool :=
  onOrBefore start act && onOrBefore act (addWorkingDays hol start k)

/-! ## Art. 15 — coordinators' commission of service -/

/-- Source: DL 165/2006 [corpo] art. 15 n.º 1 (vigor 2016-10-26). Coordinator / adjunct commission: three years,
renewable for equal periods; term after `renewals` renewals. -/
def coordTerm (start : Date) (renewals : Nat) : Date := addYears start (3 * (renewals + 1))

/-- Source: DL 165/2006 [corpo] art. 15 n.º 3 (vigor 2016-10-26). Renewal requires the detailed report, submitted
at least 90 days before the term, and a favourable circumstantiated analysis (judgment input). -/
def coordRenewalAdmissible (reportDate term : Date) (favourableAnalysis : Bool) : Bool :=
  atLeastBefore reportDate term 90 && favourableAnalysis

/-- Source: DL 165/2006 [corpo] art. 15 n.º 4 (vigor 2016-10-26). The renewal decision is communicated at least
60 days before the term. -/
def coordDecisionTimely (commDate term : Date) : Bool := atLeastBefore commDate term 60

/-- Source: DL 165/2006 [corpo] art. 15 n.º 5 (vigor 2016-10-26). Early termination at any time by reasoned
order of the designating body, with 60 days' prior notice; returns the earliest end date. -/
def coordEarlyEnd (reasoned : Bool) (noticeDate : Date) : Option Date :=
  if reasoned then some (noticeDate.addDays 60) else none

/-- The report deadline always leaves 30 days before the communication deadline (n.º 3 vs n.º 4). -/
theorem coord_report_before_decision (r term : Date)
    (hr : coordRenewalAdmissible r term true = true) :
    r.toDays + 30 ≤ term.toDays - 60 := by
  simp [coordRenewalAdmissible, atLeastBefore] at hr
  omega

/-! ## Art. 18-A — coordinators' presentation and absences -/

/-- Source: DL 165/2006 [corpo] art. 18-A n.º 1 (vigor 2012-10-31). Coordinator / adjunct must present and
register at the diplomatic mission within 15 days of entry into the host country. -/
def coordPresentationTimely (entry registration : Date) : Bool := withinDays entry registration 15

inductive Role | coordinator | adjunct
  deriving DecidableEq, Repr

/-- Who may authorise an absence. -/
inductive Authority | presidenteCamoes | coordinator
  deriving DecidableEq, Repr

/-- Source: DL 165/2006 [corpo] art. 18-A n.º 2 (vigor 2012-10-31). Source: DL 165/2006 [corpo] art. 18-A n.º 3
(vigor 2012-10-31). An absence from the consular area for more than three days needs authorisation: by the
Camões president for a coordinator (n.º 2), by the area coordinator or the president for an adjunct (n.º 3).
Returns the admissible authorities (empty = no authorisation needed). -/
def coordAbsenceAuthorities (r : Role) (days : Nat) : List Authority :=
  if days ≤ 3 then []
  else match r with
    | .coordinator => [.presidenteCamoes]
    | .adjunct => [.coordinator, .presidenteCamoes]

/-- Source: DL 165/2006 [corpo] art. 18-A n.º 2 (vigor 2012-10-31). A coordinator's authorised absence over three
days is also communicated in advance to the head of mission, save force majeure. -/
def coordAbsenceCommunicationRequired (r : Role) (days : Nat) (forceMajeure : Bool) : Bool :=
  r == .coordinator && days > 3 && !forceMajeure

/-! ## Art. 18-B — evaluation of coordinators -/

/-- Source: DL 165/2006 [corpo] art. 18-B n.º 2 (vigor 1900-01-01). Evaluator: the Camões president (after the
head of mission's opinion) for a coordinator; the coordinator for an adjunct. -/
def coordEvaluator : Role → Authority
  | .coordinator => .presidenteCamoes
  | .adjunct => .coordinator

/-- Source: DL 165/2006 [corpo] art. 18-B n.º 3 (vigor 1900-01-01). The objectives document is mandatory and due
within 45 days from the start of the commission. -/
def objectivesTimely (start delivered : Date) : Bool := withinDays start delivered 45

/-! ## Art. 19-D / 19-E — teaching staff: presentation, absences, reports -/

/-- Source: DL 165/2006 [corpo] art. 19-D n.º 2 (vigor 2016-10-26). Teacher must present and register at the
consular post within five working days of entry into the host country. -/
def teacherPresentationTimely (hol : Date → Bool) (entry presented : Date) : Bool :=
  withinWorkingDays hol entry presented 5

/-- Source: DL 165/2006 [corpo] art. 19-D n.º 3 (vigor 2016-10-26). An absence over three working days must be
communicated in advance (save force majeure) to the coordinator — or the Camões president if there is none —
and to the embassy / consulate. Returns whether communication is due. -/
def teacherAbsenceCommunicationDue (workingDays : Nat) (forceMajeure : Bool) : Bool :=
  workingDays > 3 && !forceMajeure

/-- Source: DL 165/2006 [corpo] art. 19-E n.º 2 (vigor 2012-10-31). Activity reports go to the coordinator, or
to Camões when there is no coordinator. -/
def reportRecipient (hasCoordinator : Bool) : Authority :=
  if hasCoordinator then .coordinator else .presidenteCamoes

/-- Source: DL 165/2006 [corpo] art. 19-E n.º 3 (vigor 2012-10-31). The first report is due within 30 days of
the start of the commission and must contain the courses with enrolment, programmes and work plan. -/
def firstReportValid (start sent : Date) (courses programmes workPlan : Bool) : Bool :=
  withinDays start sent 30 && courses && programmes && workPlan

/-! ## Art. 23 — teachers' evaluation scale and quotas -/

inductive Mencao | insuficiente | regular | bom | muitoBom | excelente
  deriving DecidableEq, Repr

def Mencao.rank : Mencao → Nat
  | .insuficiente => 0 | .regular => 1 | .bom => 2 | .muitoBom => 3 | .excelente => 4

/-- Source: DL 165/2006 [corpo] art. 23 n.º 6 (vigor 2012-10-31). Qualitative mention for a score in tenths
(10 = 1,0 … 100 = 10,0): Excelente 9–10, Muito bom 8–8,9, Bom 6,5–7,9, Regular 5–6,4, Insuficiente 1–4,9. -/
def mencao (s : Nat) : Option Mencao :=
  if 90 ≤ s ∧ s ≤ 100 then some .excelente
  else if 80 ≤ s ∧ s ≤ 89 then some .muitoBom
  else if 65 ≤ s ∧ s ≤ 79 then some .bom
  else if 50 ≤ s ∧ s ≤ 64 then some .regular
  else if 10 ≤ s ∧ s ≤ 49 then some .insuficiente
  else none

/-- Same bands with the score in hundredths (literal bounds). -/
def mencaoHundredths (s : Nat) : Option Mencao :=
  if 900 ≤ s ∧ s ≤ 1000 then some .excelente
  else if 800 ≤ s ∧ s ≤ 890 then some .muitoBom
  else if 650 ≤ s ∧ s ≤ 790 then some .bom
  else if 500 ≤ s ∧ s ≤ 640 then some .regular
  else if 100 ≤ s ∧ s ≤ 490 then some .insuficiente
  else none

/-- With one decimal, every score from 1,0 to 10,0 gets a mention. -/
theorem mencao_total : ∀ s, 10 ≤ s → s ≤ 100 → (mencao s).isSome := by
  intro s h1 h2; unfold mencao; split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> simp <;> omega

/-- With two decimals the bands leave gaps (e.g. 8,95, 7,95, 6,45, 4,95). -/
theorem mencao_gap_hundredths :
    mencaoHundredths 895 = none ∧ mencaoHundredths 795 = none ∧
    mencaoHundredths 645 = none ∧ mencaoHundredths 495 = none := by decide

/-- Source: DL 165/2006 [corpo] art. 23 n.º 7 (vigor 2012-10-31). Maximum quotas: Muito bom ≤ 25 %, Excelente
≤ 5 % of the evaluated teachers. -/
def quotasRespected (staff muitoBom excelente : Nat) : Bool :=
  muitoBom * 100 ≤ 25 * staff && excelente * 100 ≤ 5 * staff

/-- Under the "maximum percentage" reading, fewer than 20 evaluated teachers means no "Excelente" at all. -/
theorem no_excelente_below_20 (staff mb : Nat) (h : staff < 20) :
    quotasRespected staff mb 1 = false := by
  simp [quotasRespected]; omega

/-- Source: DL 165/2006 [corpo] art. 23 n.º 2 (vigor 2012-10-31). Source: DL 165/2006 [corpo] art. 23 n.º 14
(vigor 2012-10-31). Evaluator: the coordinator, or the Camões president where there is no coordinator. -/
def teacherEvaluator (hasCoordinator : Bool) : Authority :=
  if hasCoordinator then .coordinator else .presidenteCamoes

/-- Source: DL 165/2006 [corpo] art. 23 n.º 9 (vigor 2012-10-31). Source: DL 165/2006 [corpo] art. 23 n.º 10
(vigor 2012-10-31). Source: DL 165/2006 [corpo] art. 23 n.º 11 (vigor 2012-10-31). Evaluation deadlines in working
days: notice of homologation ≤ 5, complaint ≤ 10 after notice, decision ≤ 15 after receipt. -/
structure EvalTimeline where
  homologation : Date
  notified : Date
  complaint : Option Date
  decision : Option Date

def evalTimelineOk (hol : Date → Bool) (t : EvalTimeline) : Bool :=
  withinWorkingDays hol t.homologation t.notified 5 &&
  (match t.complaint, t.decision with
   | none, _ => true
   | some c, none => withinWorkingDays hol t.notified c 10
   | some c, some d => withinWorkingDays hol t.notified c 10 && withinWorkingDays hol c d 15)

/-- Source: DL 165/2006 [corpo] art. 23 n.º 12 (vigor 2012-10-31). A complaint founded on comparison between
evaluations is inadmissible. -/
def complaintAdmissible (timely basedOnComparison : Bool) : Bool := timely && !basedOnComparison

/-! ## Art. 20 — teachers' commission of service -/

/-- Source: DL 165/2006 [corpo] art. 20 n.º 2 (vigor 2016-10-26). Teacher / reader commission lasts two years,
renewable for equal periods only when the global evaluation is "Bom" or better. -/
def teacherTerm (start : Date) (renewals : Nat) : Date := addYears start (2 * (renewals + 1))

def teacherRenewable (m : Mencao) : Bool := decide (Mencao.rank .bom ≤ m.rank)

/-- Source: DL 165/2006 [corpo] art. 20 n.º 4 (vigor 2016-10-26). The renewal decision is communicated at least
45 days before the term. -/
def teacherDecisionTimely (commDate term : Date) : Bool := atLeastBefore commDate term 45

/-- Combined with art. 23 n.º 6: renewal is open exactly from a score of 6,5. -/
theorem renewable_iff_score (s : Nat) (h1 : 10 ≤ s) (h2 : s ≤ 100) :
    ((mencao s).map teacherRenewable = some true) ↔ 65 ≤ s := by
  unfold mencao
  split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;>
    simp [teacherRenewable, Mencao.rank] <;> omega

/-! ## Art. 24 / 25 / 26 — working time -/

/-- Source: DL 165/2006 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Teaching staff owe 35 hours of service a week
(lective + non-lective, as a rule over five days, n.º 2). -/
def weeklyHours : Nat := 35

inductive Post | professor | leitor
  deriving DecidableEq, Repr

/-- Source: DL 165/2006 [corpo] art. 25 n.º 1 (vigor 2012-10-31). Lective component: professor 22–25 h, leitor
16–18 h per week. -/
def lectiveRange : Post → Nat × Nat
  | .professor => (22, 25)
  | .leitor => (16, 18)

def inRange (p : Post) (h : Nat) : Bool := (lectiveRange p).1 ≤ h && h ≤ (lectiveRange p).2

/-- Source: DL 165/2006 [corpo] art. 25 n.º 3 (vigor 2012-10-31). Professor in monodocência for whom a complete
schedule is manifestly impossible: a schedule of at least 22 hours counts as complete. -/
def monodocenciaComplete (impossible : Bool) (h : Nat) : Bool := impossible && 22 ≤ h

/-- Source: DL 165/2006 [corpo] art. 25 n.º 4 (vigor 2012-10-31). Source: DL 165/2006 [corpo] art. 25 n.º 5
(vigor 2012-10-31). Source: DL 165/2006 [corpo] art. 25 n.º 7 (vigor 2012-10-31). A weekly lective load is
lawful if: host-country rules govern (when the host organises schedules); or it is in the n.º 1 range (or meets
n.º 3), or below it under a homologated reduction; and no day has more than five consecutive lective hours. -/
def lectiveLoadOk (p : Post) (hours maxConsecutive : Nat) (hostOrganises hostCompliant : Bool)
    (monoImpossible reductionHomologated : Bool) : Bool :=
  maxConsecutive ≤ 5 &&
  (if hostOrganises then hostCompliant
   else inRange p hours ||
        (p == .professor && monodocenciaComplete monoImpossible hours && hours ≤ 25) ||
        (reductionHomologated && hours < (lectiveRange p).1))

/-- Art. 25 n.º 3 never admits a professor schedule outside the n.º 1 a) range up to 25 h. -/
theorem monodocencia_floor_adds_nothing (imp : Bool) (h : Nat) (hle : h ≤ 25)
    (hm : monodocenciaComplete imp h = true) : inRange .professor h = true := by
  cases imp <;> simp [monodocenciaComplete, inRange, lectiveRange] at * <;> omega

/-- The lective maximum leaves at least 10 weekly hours for the non-lective component. -/
theorem nonlective_at_least_10 (p : Post) (h : Nat) (hr : inRange p h = true) : 10 ≤ weeklyHours - h := by
  cases p <;> simp [inRange, lectiveRange, weeklyHours] at * <;> omega

/-- Source: DL 165/2006 [corpo] art. 26 n.º 2 i) (vigor 1900-01-01). Substitution of a colleague in the same
establishment, within the non-lective component: only for periods under 30 days and up to two hours a week. -/
def substitutionAllowed (periodDays weeklyHoursUsed : Nat) : Bool := periodDays < 30 && weeklyHoursUsed ≤ 2

/-! ## Art. 27-A — holidays -/

/-- A holiday period: start/end dates and its length in working days (consecutive). -/
structure Period where
  start : Date
  finish : Date
  workingDays : Nat

/-- Source: DL 165/2006 [corpo] art. 27-A n.º 1 (vigor 1900-01-01). Source: DL 165/2006 [corpo] art. 27-A n.º 2
(vigor 1900-01-01). Holidays are taken between the end of one school year and the start of the next, in one
period or two, one of which lasts at least eight consecutive working days. -/
def holidaysOk (yearEnd nextStart : Date) (ps : List Period) : Bool :=
  ps.all (fun p => onOrBefore yearEnd p.start && onOrBefore p.start p.finish && onOrBefore p.finish nextStart) &&
  (match ps with
   | [_] => true
   | [a, b] => 8 ≤ a.workingDays || 8 ≤ b.workingDays
   | _ => false)

/-! ## Art. 27-B — absences -/

/-- Source: DL 165/2006 [corpo] art. 27-B n.º 2 (vigor 1900-01-01). Source: DL 165/2006 [corpo] art. 27-B n.º 3
(vigor 1900-01-01). Source: DL 165/2006 [corpo] art. 27-B n.º 4 (vigor 1900-01-01). Source: DL 165/2006 [corpo]
art. 27-B n.º 5 (vigor 1900-01-01). Days of absence in a school year: minutes of partial absences (plus two
tempos for each other pedagogical meeting missed) are added up and one day = weekly lective minutes / 5;
each missed exam service or evaluation meeting is a full day. -/
def absenceDays (weeklyLectiveMin partialMin tempoMin otherMeetings examsOrEvalMeetings : Nat) : Nat :=
  examsOrEvalMeetings + (partialMin + otherMeetings * 2 * tempoMin) * 5 / weeklyLectiveMin

/-- Adding partial absences never reduces the count of days. -/
theorem absenceDays_mono (w p p' t o e : Nat) (h : p ≤ p') :
    absenceDays w p t o e ≤ absenceDays w p' t o e := by
  unfold absenceDays
  have : (p + o * 2 * t) * 5 / w ≤ (p' + o * 2 * t) * 5 / w := Nat.div_le_div_right (by omega)
  omega

/-! ## Art. 30 — cessation of the teacher's commission -/

/-- Exceptions of art. 30 n.º 1 f). -/
structure AbsenceExcuses where
  workAccident : Bool
  occupationalDisease : Bool
  hospitalisation : Bool
  incapacitatingIllness : Bool
  parentalLeave : Bool
  politicalInstability : Bool

def AbsenceExcuses.any (e : AbsenceExcuses) : Bool :=
  e.workAccident || e.occupationalDisease || e.hospitalisation || e.incapacitatingIllness ||
  e.parentalLeave || e.politicalInstability

/-- Source: DL 165/2006 [corpo] art. 30 n.º 1 f) (vigor 2016-10-26). The commission ends when the teacher is away
from effective service for 60 or more days (consecutive or not) in the same school year, unless excused. -/
def ceasesForAbsence (daysAway : Nat) (e : AbsenceExcuses) : Bool := 60 ≤ daysAway && !e.any

/-- Source: DL 165/2006 [corpo] art. 30 n.º 1 c) (vigor 2016-10-26). Termination by the Camões president on the
coordinator's proposal: reasoned, earliest effect 30 days after notice. -/
def presidentTermination (reasoned proposal : Bool) (notice : Date) : Option Date :=
  if reasoned && proposal then some (notice.addDays 30) else none

/-- Source: DL 165/2006 [corpo] art. 30 n.º 1 d) (vigor 2016-10-26). The teacher's request must reach the
Camões president at least 120 days before the end of the annual cycle of lective activities. -/
def requestTimely (request cycleEnd : Date) : Bool := atLeastBefore request cycleEnd 120

/-- Source: DL 165/2006 [corpo] art. 30 n.º 1 b) (vigor 2016-10-26). Source: DL 165/2006 [corpo] art. 30 n.º 1 e)
(vigor 2016-10-26). Source: DL 165/2006 [corpo] art. 30 n.º 1 g) (vigor 2016-10-26). Remaining grounds:
non-renewal communicated (ends at term), supervening impossibility not imputable (with indemnity), extinction
of the post. -/
inductive Ground | nonRenewal | supervening | postExtinguished | president | request | absence
  deriving DecidableEq, Repr

def indemnityDue : Ground → Bool
  | .supervening => true
  | _ => false

/-- Source: DL 165/2006 [corpo] art. 30 n.º 2 (vigor 2016-10-26). Indemnity for art. 30 n.º 1 e), in days of
base pay: 3 per month if the commission served does not exceed six months, 2 per month otherwise. -/
def indemnityDays (months : Nat) : Nat := if months ≤ 6 then 3 * months else 2 * months

/-- Finding that depends on the reading: with each rate applied to all the months, 7 and 8 months
pay less than 6. It is no defect if the lower rate for longer commissions is a choice of the law, by
tiers. -/
theorem indemnity_drops_after_six_months :
    indemnityDays 7 < indemnityDays 6 ∧ indemnityDays 8 < indemnityDays 6 ∧
    ∀ m, 6 < m → m < 9 → indemnityDays m < indemnityDays 6 := by
  refine ⟨by decide, by decide, ?_⟩
  intro m h1 h2; unfold indemnityDays; rw [if_neg (by omega)]; simp; omega

/-- From nine months on the indemnity is again at least the six-month amount. -/
theorem indemnity_recovers_at_nine (m : Nat) (h : 9 ≤ m) : indemnityDays 6 ≤ indemnityDays m := by
  simp [indemnityDays]; split <;> omega

/-! ## Art. 31 — recruitment -/

/-- Source: DL 165/2006 [corpo] art. 31 n.º 2 (vigor 2016-10-26). Source: DL 165/2006 [corpo] art. 31 n.º 4
(vigor 2016-10-26). Professor candidates: professional teaching qualification (licenciatura under the pre-DL
43/2007 regime or a qualifying degree), complementary training when required, and the host language. -/
def professorEligible (qualification complementaryRequired complementary language : Bool) : Bool :=
  qualification && (!complementaryRequired || complementary) && language

/-- Source: DL 165/2006 [corpo] art. 31 n.º 3 (vigor 2016-10-26). Source: DL 165/2006 [corpo] art. 31 n.º 4
(vigor 2016-10-26). Reader candidates (main reading, alternatives): a) licenciatura pre-DL 74/2006 or master's,
b) teaching qualification, c) doctorate / specialised postgraduate studies; plus the host language. -/
def leitorEligible (a b c language : Bool) : Bool := (a || b || c) && language

/-- Cumulative reading of art. 31 n.º 3: (a or b) and c. -/
def leitorEligibleCumulative (a b c language : Bool) : Bool := (a || b) && c && language

theorem leitor_readings_differ :
    leitorEligible true false false true = true ∧ leitorEligibleCumulative true false false true = false ∧
    leitorEligible false false true true = true ∧ leitorEligibleCumulative false false true true = false := by
  decide

/-- Source: DL 165/2006 [corpo] art. 31 n.º 12 (vigor 2016-10-26). Source: DL 165/2006 [corpo] art. 31 n.º 13
(vigor 2016-10-26). Teachers who asked to end their commission after a renewal, or who refused a placement in a
previous procedure, are barred from applying for two years (`yearsSince` completed years, input). -/
def barred (askedCessationAfterRenewal refusedPlacement : Bool) (yearsSince : Nat) : Bool :=
  (askedCessationAfterRenewal || refusedPlacement) && yearsSince < 2

/-! ## Art. 36 — social protection -/

inductive Regime | rpscOrRgss | localExclusive | localByOption
  deriving DecidableEq, Repr

/-- Source: DL 165/2006 [corpo] art. 36 n.º 2 (vigor 1900-01-01). Source: DL 165/2006 [corpo] art. 36 n.º 7
(vigor 1900-01-01). Applicable regime: exclusively the local one when Portugal has no international instrument
with the country and local law mandates enrolment; staff contracted under art. 32 may opt for the local regime;
otherwise RPSC / RGSS (n.º 1). -/
def regime (noInstrument localMandatory contractedArt32 optsLocal : Bool) : Regime :=
  if noInstrument && localMandatory then .localExclusive
  else if contractedArt32 && optsLocal then .localByOption
  else .rpscOrRgss

/-- Source: DL 165/2006 [corpo] art. 36 n.º 3 (vigor 1900-01-01). An RPSC subscriber in the exclusive local
regime keeps CGA subscriber status but owes no CGA contributions (and the time does not count as contributions). -/
def cgaContributionsDue (rpscSubscriber : Bool) (r : Regime) : Bool :=
  !(rpscSubscriber && r == .localExclusive)

/-- Source: DL 165/2006 [corpo] art. 36 n.º 4 (vigor 1900-01-01). Source: DL 165/2006 [corpo] art. 36 n.º 5
(vigor 1900-01-01). Supplementary insurance (when the local regime lacks coverage): worker 35 %, Camões 65 % of the
premium; the worker's share is capped at what RGSS enrolment would have cost him. Units of 10⁻⁵ cent. -/
def workerShare (premium rgssCost : Cents) : Int := min (scaled premium 35000) (rgssCost * 100000)

def camoesShare (premium : Cents) : Int := scaled premium 65000

/-- Note: when the cap binds, the two stated shares do not cover the premium. -/
theorem insurance_shortfall_when_capped (premium rgss : Cents) (h : rgss * 100000 < scaled premium 35000) :
    workerShare premium rgss + camoesShare premium < premium * 100000 := by
  unfold workerShare camoesShare scaled at *
  unfold Cents at *
  omega

end Law.Acts.DL_165_2006.P007
