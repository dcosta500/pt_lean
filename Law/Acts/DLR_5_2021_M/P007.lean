import Law.Common
import Law.Prazos.Suspensos

/-!
# DLR 5/2021/M batch 007 — Madeira special career of "vigilante da natureza"
(decreto arts. 9–17, 26, 27, 29, 31, 38)

## Articles formalized (text read from `data/dre.sqlite3`)
* art. 9: admission requirements (12.º ano, LTFP art. 17, age ≤ 30 in the year of the procedure,
  driving licence), mandatory selection methods, one-year probation, final mark 0–20, pass at 12
  (`admissible`, `mandatoryMethods`, `probationMonths`, `probationPassed`).
* art. 10: training course of at least 6 months during the probation (`courseOk`).
* art. 11: three-year stay counted from the course end; release by refund; no refund on resignation
  with just cause or unlawful dismissal without reinstatement (`refundOwed`).
* art. 12: promotion to especialista: 6 years in the category, every evaluation ≥ adequado; no
  probation (`specialistEligible`).
* art. 13: two coordinator posts (TRU level 22), one coordenador geral (level 42), three-year
  commissions renewable on express will, recruitment pools, option for the origin pay capped at the
  base salary of the Regional Government President (`coordEligible`, `geralEligible`, `rolePay`).
* art. 14: substitution (absence > 60 days or coordinator vacancy), cessation 90 days after the
  vacancy / 45 days after the jury's proposal, transitional extension, suspension during elections
  (`substAllowed`, `substActive`).
* art. 15: every day is a normal working day; monthly schedule posted ≥ 1 week ahead; one Saturday +
  Sunday rest per month; changes with 1 week's notice (`scheduleOk`, `changeNoticeOk`).
* art. 16: coordenador geral exempt from hours, no supplement, daily rest may yield (`dailyRestOk`).
* art. 17: overtime cap 250 h/year, above that only under LTFP art. 120 n.º 3; compensatory rest
  after island service within five "dias úteis" (`overtimeAnnualOk`).
* art. 26: risk supplement € 130/month × 12, kept only during listed absences (`riskMonthly`).
* art. 27: hardship supplement € 45 / € 35 per day, not cumulative on one day (`dailyHardship`).
* arts. 29, 31: repositioning at transition and on consolidation (`reposition29`, `reposition31`),
  consolidation without the age limit (`consolidationOk`).
* art. 38: portarias due one year after entry into force (2022-05-02) (`portariaDeadline`).

## Modelling choices and readings
* Evaluations are recorded as `Bool` "not lower than adequado"; the batch names no other mention.
* TRU level amounts and the career's position table are parameters (`levelPay`, `pays`).
* Art. 14 n.º 6 "interrompidos … retomando-se" is read as a suspension: the paused days are added.
  It names only the periods of n.º 3, so the n.º 4 periods are not paused.
* Art. 11 n.º 3 is read a contrario: any other early extinction of the bond keeps the refund duty.
* Art. 27 "não acumulável diariamente": one amount per day; where two situations meet on one day the
  higher is paid (the text does not say which).
* Art. 26: "trabalhadores integrados na carreira" is an input `inCareer`; a coordenador geral from
  another career (art. 13 n.º 5 b), c)) is outside art. 26 but inside art. 27.
* Entry into force from art. 40 (read from the DB) and publication 2021-03-11 (DB header).
* "Dias úteis" of art. 17 n.º 6 (in the working-day reading) and the end of the year of art. 38
  n.º 1, passed from a Sunday or holiday (CC art. 279 e)), follow the national calendar; Madeira
  regional and municipal holidays are not in it.
* Judgment facts (LTFP art. 17 requirements, "outros elementos", "manifesta impossibilidade",
  recovery-adequate rest, LTFP art. 99.º-A conditions) are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* Art. 17 n.º 2 lifts "os limites" of LTFP art. 120 n.º 2 "até ao limite de 250 horas por ano";
  only the annual limit is expressed per year, so the daily limits are read as unchanged. The
  regional cap is 100 h above the LTFP base and 50 h above the IRCT maximum
  (`regional_cap_exceeds_ltfp`).
* Art. 17 n.º 6 "cinco dias úteis" sits uneasily with art. 15 n.º 2 (every day is a normal working
  day): calendar-day and working-day readings differ (`dias_uteis_readings_differ`).
* Art. 29 n.º 2 bumps once only: when the next positions are close, the final gain can still be
  under € 28 (`bump_once_below_28`). Art. 31 n.º 5 has no € 28 rule (`consolidation_no_bump`).
* Art. 10 puts the course (≥ 6 months) inside the 12-month probation, so the art. 11 stay starts
  before the probation ends; a worker who passes the course but fails the final evaluation falls,
  under the a contrario reading, within the refund duty (`refund_after_probation_failure`).
* Art. 13: coordenador geral path a) does not require the especialista category, unlike the lower
  coordinator post (`geral_open_to_non_specialist`).
* Art. 14: once a recruitment procedure is running and the jury has not delivered, no date ends the
  substitution; under n.º 4 nothing ends it before the art. 13 portaria is in force.

## Left out
* Art. 10 n.º 2 (continuous training), art. 15 n.º 1/n.º 5 and art. 16 n.º 1 and art. 17 n.º 1
  (plain references to the LTFP), art. 17 n.os 4, 5, 7 beyond `compRestDeadline`, art. 38 n.º 2.
-/

namespace Law.Acts.DLR_5_2021_M.P007

open Law
open Law.Prazos (passaFim calendario addC)

/-! ## Date helpers -/

/-- Add `k` calendar months, clamping the day to the month length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 9 — recruitment to vigilante da natureza -/

structure Candidate where
  educ12 : Bool          -- 12.º ano or equivalent course
  ltfp17 : Bool          -- requirements of LTFP art. 17
  birthYear : Nat
  drivingLicence : Bool

/-- Source: DLR 5/2021/M [decreto] art. 9 n.º 1 (vigor 1900-01-01). Admission: 12.º ano, LTFP art. 17,
age ≤ 30 "completados no ano do procedimento", driving licence. -/
def admissible (c : Candidate) (procYear : Nat) : Bool :=
  c.educ12 && c.ltfp17 && decide (c.birthYear ≤ procYear ∧ procYear - c.birthYear ≤ 30)
    && c.drivingLicence

/-- Source: DLR 5/2021/M [decreto] art. 9 n.º 2 (vigor 1900-01-01). The method list is valid only if it
contains psychological assessment and physical tests. -/
def mandatoryMethods (psych physical : Bool) : Bool := psych && physical

/-- Category of entry into the career. -/
inductive Entry | vigilante | especialista
  deriving DecidableEq, Repr

/-- Source: DLR 5/2021/M [decreto] art. 9 n.º 3 (vigor 1900-01-01). Probation of one year (12 months).
Source: DLR 5/2021/M [decreto] art. 12 n.º 2 (vigor 1900-01-01). No probation for especialista. -/
def probationMonths : Entry → Option Nat
  | .vigilante => some 12
  | .especialista => none

/-- Source: DLR 5/2021/M [decreto] art. 9 n.º 5 (vigor 1900-01-01). Final mark on 0–20; passed at ≥ 12.
(The elements of n.º 4 — course, report, other — feed the mark.) -/
def probationPassed (score : Nat) : Bool := decide (score ≤ 20 ∧ 12 ≤ score)

/-! ## Art. 10 — training course -/

/-- Source: DLR 5/2021/M [decreto] art. 10 n.º 1 (vigor 1900-01-01). Course of ≥ 6 months, attended and
passed during the 12-month probation (`start`, `stop` in months from the probation start). -/
def courseOk (start stop : Nat) (passed : Bool) : Bool :=
  passed && decide (start ≤ stop ∧ 6 ≤ stop - start ∧ stop ≤ 12)

/-- The course always fits: the probation leaves room for it, and ends no earlier than the course. -/
theorem course_inside_probation (s e : Nat) (p : Bool) (h : courseOk s e p = true) :
    6 ≤ 12 - s ∧ e ≤ 12 := by
  simp [courseOk] at h; omega

/-! ## Art. 11 — mandatory stay -/

inductive ExitKind
  | resignation | justCause | unlawfulDismissalNoReinstatement | other
  deriving DecidableEq, Repr

/-- Source: DLR 5/2021/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Stay ends three years after the end,
with approval, of the specific course. -/
def stayEnd (courseEnd : Date) : Date := addMonths courseEnd 36

/-- Source: DLR 5/2021/M [decreto] art. 11 n.os 2–3 (vigor 1900-01-01). Refund of the proven extraordinary
expenses is owed on early extinction unless by worker with just cause or unlawful dismissal without
reinstatement (a contrario: any other cause). -/
def refundOwed (k : ExitKind) (courseEnd exitDate : Date) : Bool :=
  decide (exitDate < stayEnd courseEnd) &&
    !(k == .justCause || k == .unlawfulDismissalNoReinstatement)

/-- Note: passing the course and then failing the final evaluation (`other` extinction) inside the
three years triggers the refund under the a contrario reading. -/
theorem refund_after_probation_failure :
    courseOk 0 6 true = true ∧ probationPassed 11 = false ∧
    refundOwed .other ⟨2022, 1, 1⟩ ⟨2022, 7, 1⟩ = true := by decide

/-! ## Art. 12 — vigilante especialista -/

/-- Source: DLR 5/2021/M [decreto] art. 12 n.º 1 (vigor 1900-01-01). ≥ 6 years of effective service in the
category, every evaluation of that period ≥ adequado. -/
def specialistEligible (years : Nat) (evalsOk : List Bool) : Bool :=
  decide (6 ≤ years) && evalsOk.all id

/-! ## Art. 13 — coordination posts -/

inductive Role | vigilante | especialista | coordenador | coordGeral
  deriving DecidableEq, Repr

/-- Source: DLR 5/2021/M [decreto] art. 13 n.os 1, 4 (vigor 2025-12-31). Maximum posts: two coordinators,
one coordenador geral. -/
def maxPosts : Role → Option Nat
  | .coordenador => some 2
  | .coordGeral => some 1
  | _ => none

/-- Source: DLR 5/2021/M [decreto] art. 13 n.os 1, 4 (vigor 2025-12-31). TRU level of the post: 22 for the
coordinator, 42 for the coordenador geral. -/
def postLevel : Role → Option Nat
  | .coordenador => some 22
  | .coordGeral => some 42
  | _ => none

/-- Source: DLR 5/2021/M [decreto] art. 13 n.os 2, 4, 6 (vigor 2025-12-31). Three-year commission, renewed
for another three years only with the member's express will before the term, on the president's
proposal. -/
def commissionRenewed (proposal expressWillBeforeTerm : Bool) : Bool := proposal && expressWillBeforeTerm

def commissionYears : Nat := 3

/-- Source: DLR 5/2021/M [decreto] art. 13 n.º 3 (vigor 2025-12-31). Coordinator pool: especialistas with
last evaluation ≥ adequado. -/
def coordEligible (role : Role) (lastEvalOk : Bool) : Bool := role == .especialista && lastEvalOk

inductive CareerKind | vigilante | grau2 | grau3 | other
  deriving DecidableEq, Repr

/-- Source: DLR 5/2021/M [decreto] art. 13 n.º 5 (vigor 2025-12-31). Coordenador geral pool: open-ended
public bond and a) vigilante career ≥ 8 years, b) grau 2 career ≥ 12 years (all evaluations ≥
adequado in that period), or c) grau 3 career, last evaluation ≥ adequado. -/
def geralEligible (indet : Bool) (career : CareerKind) (years : Nat) (allEvalsOk lastEvalOk : Bool) :
    Bool :=
  indet &&
    match career with
    | .vigilante => decide (8 ≤ years) && allEvalsOk
    | .grau2 => decide (12 ≤ years) && allEvalsOk
    | .grau3 => lastEvalOk
    | .other => false

/-- Note: a plain vigilante with 8 good years may become coordenador geral but not coordinator. -/
theorem geral_open_to_non_specialist :
    geralEligible true .vigilante 8 true true = true ∧ coordEligible .vigilante true = false := by
  decide

/-- Source: DLR 5/2021/M [decreto] art. 13 n.º 9 (vigor 2025-12-31). Pay of a coordinator / coordenador
geral: the post level, or on option the origin base pay, never above the President's base salary
(other legal caps as `otherCap`). -/
def rolePay (levelPay : Nat → Cents) (level : Nat) (opt : Bool) (origin presCap otherCap : Cents) :
    Cents :=
  if opt then min origin (min presCap otherCap) else levelPay level

theorem opted_pay_capped (lp : Nat → Cents) (l : Nat) (o c c' : Cents) :
    rolePay lp l true o c c' ≤ c := by
  unfold rolePay
  simp only [ite_true]
  exact Int.le_trans (Int.min_le_right _ _) (Int.min_le_left _ _)

/-! ## Art. 14 — substitution -/

inductive Cause
  | absence (expectedDays : Nat)
  | vacancy
  deriving DecidableEq, Repr

/-- Source: DLR 5/2021/M [decreto] art. 14 n.os 1–2 (vigor 1900-01-01). Substitution allowed for absence or
impediment expected to last > 60 days, or for vacancy of a coordinator post (also never filled);
all legal requirements except the competition must be met. -/
def substAllowed (post : Role) (c : Cause) (reqsMet : Bool) : Bool :=
  reqsMet && (post == .coordenador || post == .coordGeral) &&
    match c with
    | .absence d => decide (60 < d)
    | .vacancy => post == .coordenador

structure Vacancy where
  date : Date
  paused : Nat               -- n.º 6: days between election call / resignation and investiture
  procedureOngoing : Bool
  juryDelivery : Option Date -- delivery of the jury's proposal to the member
  provided : Bool            -- new titular appointed
  portaria : Option Date     -- entry into force of the art. 13 n.º 3 portaria (n.º 4)

/-- Source: DLR 5/2021/M [decreto] art. 14 n.os 3, 6 (vigor 1900-01-01). Vacancy substitution still
running on day `t`: 90 days from the vacancy, or, with a procedure running, until appointment but
no later than 45 days after the jury's proposal; n.º 3 periods extended by paused days. -/
def activeN3 (v : Vacancy) (t : Date) : Bool :=
  if v.procedureOngoing then
    !v.provided && match v.juryDelivery with
      | none => true
      | some j => decide (t < j.addDays (45 + v.paused))
  else decide (t < v.date.addDays (90 + v.paused))

/-- Source: DLR 5/2021/M [decreto] art. 14 n.º 4 (vigor 1900-01-01). Transitional extension for the
coordinator post: until three months after the art. 13 portaria enters into force, or, with a
procedure for the first titular running, until appointment but ≤ 45 days after the jury's proposal
(no n.º 6 pause). -/
def activeN4 (v : Vacancy) (t : Date) : Bool :=
  match v.portaria with
  | none => true
  | some e =>
    decide (t < addMonths e 3) ||
      (v.procedureOngoing && !v.provided && match v.juryDelivery with
        | none => true
        | some j => decide (t < j.addDays 45))

/-- Source: DLR 5/2021/M [decreto] art. 14 n.º 5 (vigor 1900-01-01). The substitution may also end at any
time by decision or at the substitute's request. -/
def substActive (v : Vacancy) (t : Date) (ended : Bool) : Bool :=
  !ended && (activeN3 v t || activeN4 v t)

/-! ## Art. 15 — working time -/

/-- Source: DLR 5/2021/M [decreto] art. 15 n.º 2 (vigor 1900-01-01). Every day, weekends and holidays
included, is a normal working day. -/
def normalWorkday (_ : Date) : Bool := true

/-- Source: DLR 5/2021/M [decreto] art. 15 n.º 3 (vigor 1900-01-01). Monthly schedule posted at least one
week before it applies, with at least one Saturday + Sunday rest pair in the month. -/
def scheduleOk (posted monthStart : Date) (rest : List Date) : Bool :=
  decide (posted.addDays 7 ≤ monthStart) &&
    rest.any (fun d => d.weekday == 5 && rest.contains (d.addDays 1))

/-- Source: DLR 5/2021/M [decreto] art. 15 n.º 4 (vigor 1900-01-01). Exceptional change notified ≥ one week
ahead unless that is manifestly impossible. -/
def changeNoticeOk (notified effective : Date) (impossible : Bool) : Bool :=
  impossible || decide (notified.addDays 7 ≤ effective)

/-! ## Art. 16 — exemption of the coordenador geral -/

/-- Source: DLR 5/2021/M [decreto] art. 16 n.os 2, 4 (vigor 1900-01-01). Only the coordenador geral is
exempt (LTFP art. 118 n.º 1 a)), and no supplement is due for it. -/
def ihtExempt (r : Role) : Bool := r == .coordGeral

/-- Source: DLR 5/2021/M [decreto] art. 16 n.º 4 (vigor 1900-01-01). Supplement for the exemption: none. -/
def ihtSupplement (_ : Role) : Cents := 0

/-- Source: DLR 5/2021/M [decreto] art. 16 n.º 3 (vigor 1900-01-01). Daily rest: 11 consecutive hours,
except for the coordenador geral in the situations of LTFP art. 118 n.º 5 final part, where a
rest allowing recovery suffices. -/
def dailyRestOk (r : Role) (art118Situation recoveryAdequate : Bool) (restHours : Nat) : Bool :=
  if ihtExempt r && art118Situation then recoveryAdequate else decide (11 ≤ restHours)

/-! ## Art. 17 — overtime -/

/-- Source: Lei 35/2014 [anexo] art. 120 n.º 2 a), n.º 4 (vigor 1900-01-01). LTFP annual overtime cap
150 h, up to 200 h by IRCT. -/
def ltfpAnnualCap (irct : Bool) : Nat := if irct then 200 else 150

/-- Source: Lei 35/2014 [anexo] art. 120 n.º 3 (vigor 1900-01-01). Limits may be exceeded if overtime pay
≤ 60 % of base pay and a) indispensable assistant/driver case or b) authorised exceptional case. -/
def ltfp120n3 (overtimePay basePay : Cents) (caseA caseB : Bool) : Bool :=
  decide (overtimePay * 100 ≤ 60 * basePay) && (caseA || caseB)

/-- Source: DLR 5/2021/M [decreto] art. 17 n.os 2–3 (vigor 1900-01-01). Vigilantes: up to 250 h/year
without LTFP art. 120 n.º 3; beyond 250 h only under that n.º 3. -/
def overtimeAnnualOk (hours : Nat) (n3 : Bool) : Bool := decide (hours ≤ 250) || n3

theorem regional_cap_exceeds_ltfp (b : Bool) :
    overtimeAnnualOk 250 false = true ∧ ltfpAnnualCap b + 50 ≤ 250 ∧
    overtimeAnnualOk 251 false = false := by
  cases b <;> decide

/-- Source: DLR 5/2021/M [decreto] art. 17 n.º 6 (vigor 1900-01-01). Compensatory rest for overtime on a
mandatory rest day in the Desertas, Selvagens or Porto Santo: taken consecutively within the five
"dias úteis" after return to Madeira. `calendar = true`: every day is útil (art. 15 n.º 2);
otherwise the working days of the national calendar. Returns the last day of the window. -/
def compRestDeadline (ret : Date) (calendar : Bool) : Date :=
  if calendar then ret.addDays 5 else Date.ofDays (addC calendario.biz ret.toDays 5)

/-- Return on Friday 2026-12-11: the window closes on the 16th or on the 18th. -/
theorem dias_uteis_readings_differ :
    compRestDeadline ⟨2026, 12, 11⟩ true = ⟨2026, 12, 16⟩ ∧
    compRestDeadline ⟨2026, 12, 11⟩ false = ⟨2026, 12, 18⟩ := by decide +kernel

/-- Return on Friday 2026-12-04: 8 December is a holiday, so the fifth working day is the 14th. -/
example : compRestDeadline ⟨2026, 12, 4⟩ true = ⟨2026, 12, 9⟩ ∧
    compRestDeadline ⟨2026, 12, 4⟩ false = ⟨2026, 12, 14⟩ := by
  decide +kernel

/-! ## Art. 26 — risk supplement -/

inductive Status
  | working | ferias | acidenteServico | doencaProfissional | isolamentoProfilatico | otherAbsence
  deriving DecidableEq, Repr

/-- Source: DLR 5/2021/M [decreto] art. 26 n.os 1–2 (vigor 2025-09-01). € 130 per month (12 payments), for
career members and coordinators, kept only during holidays, work-accident / occupational-disease
absences and prophylactic isolation. -/
def riskMonthly (r : Role) (inCareer : Bool) (s : Status) : Cents :=
  if (inCareer || r == .coordenador) && s != .otherAbsence then 13000 else 0

def riskAnnualMax : Cents := 12 * 13000

/-! ## Art. 27 — hardship supplement -/

inductive Hardship | desertasSelvagens | crewMadeiraPortoSanto | ilheusPortoSanto | ropeWork
  deriving DecidableEq, Repr

/-- Source: DLR 5/2021/M [decreto] art. 27 n.º 1 a)–d) (vigor 2025-09-01). € 45 per day for a)–c),
€ 35 per day for rope work. -/
def hardshipAmount : Hardship → Cents
  | .ropeWork => 3500
  | _ => 4500

/-- Source: DLR 5/2021/M [decreto] art. 27 n.º 1 (vigor 2025-09-01). Eligible: career members,
coordinators and the coordenador geral; one amount per day ("não acumulável diariamente"), the
higher where two situations meet. -/
def dailyHardship (r : Role) (inCareer : Bool) (hs : List Hardship) : Cents :=
  if inCareer || r == .coordenador || r == .coordGeral then
    hs.foldr (fun h acc => max (hardshipAmount h) acc) 0
  else 0

theorem daily_hardship_le (r : Role) (c : Bool) (hs : List Hardship) :
    dailyHardship r c hs ≤ 4500 := by
  unfold dailyHardship
  split
  · induction hs with
    | nil => decide
    | cons h t ih =>
      rw [List.foldr_cons]
      generalize List.foldr (fun h acc => max (hardshipAmount h) acc) 0 t = a at ih ⊢
      cases h <;> simp only [hardshipAmount] <;> (unfold Cents at *; omega)
  · decide

/-- A coordenador geral from a grau 3 career gets the hardship supplement but not the risk one. -/
theorem geral_hardship_not_risk :
    dailyHardship .coordGeral false [.ropeWork] = 3500 ∧ riskMonthly .coordGeral false .working = 0 := by
  decide

/-! ## Arts. 29, 31 — repositioning -/

/-- First career position whose pay is above the current pay. -/
def firstAbove (pays : List Cents) (cur : Cents) : Option Nat := pays.findIdx? (fun p => decide (cur < p))

/-- Source: DLR 5/2021/M [decreto] art. 29 n.os 1–2 (vigor 1900-01-01). Position at the level immediately
above current pay; if the gain is below € 28, the next position, if it exists. -/
def reposition29 (pays : List Cents) (cur : Cents) : Option Nat :=
  match firstAbove pays cur with
  | none => none
  | some i => if pays.getD i 0 - cur < 2800 ∧ i + 1 < pays.length then some (i + 1) else some i

/-- Source: DLR 5/2021/M [decreto] art. 31 n.º 5 (vigor 1900-01-01). Consolidation: position at the level
immediately above the pay in mobility (no € 28 rule). -/
def reposition31 (pays : List Cents) (cur : Cents) : Option Nat := firstAbove pays cur

/-- Note: the bump happens once; the gain may stay under € 28 when positions are close. -/
theorem bump_once_below_28 :
    reposition29 [100000, 101000, 102000, 103000] 99900 = some 1 := by decide

theorem consolidation_no_bump :
    reposition31 [100000, 101000] 99900 = some 0 ∧ reposition29 [100000, 101000] 99900 = some 1 := by
  decide

/-- Source: DLR 5/2021/M [decreto] art. 31 n.os 2–4 (vigor 1900-01-01). Trainee in intercareer mobility at
entry into force may consolidate under LTFP art. 99.º-A, with the art. 10 course or the course of
DRR 13/93/M anexo III art. 6 n.º 4, without the age limit of art. 9 n.º 1. -/
def consolidationOk (traineeAtEntry art99A course10 oldCourse : Bool) (_age : Nat) : Bool :=
  traineeAtEntry && art99A && (course10 || oldCourse)

theorem consolidation_ignores_age :
    consolidationOk true true false true 45 = true ∧
    admissible ⟨true, true, 1980, true⟩ 2025 = false := by decide

/-! ## Art. 38 — portarias -/

/-- Source: DLR 5/2021/M [decreto] art. 40 (vigor 1900-01-01). Entry into force on the first day of the
second month after publication. -/
def entryIntoForce (pub : Date) : Date := addMonths ⟨pub.y, pub.m, 1⟩ 2

/-- Publication date in the DB header: Diário da República n.º 49/2021, Série I de 2021-03-11. -/
def publication : Date := ⟨2021, 3, 11⟩

/-- Source: DLR 5/2021/M [decreto] art. 38 n.º 1 (vigor 1900-01-01). Portarias of arts. 9, 10, 12, 13 and
35 due one year after entry into force, the end passed from a Sunday or holiday. -/
def portariaDeadline : Date := passaFim (addMonths (entryIntoForce publication) 12)

/-- 1 May 2022 was a Sunday and a holiday. -/
theorem portaria_deadline_value :
    entryIntoForce publication = ⟨2021, 5, 1⟩ ∧ portariaDeadline = ⟨2022, 5, 2⟩ := by
  decide +kernel

end Law.Acts.DLR_5_2021_M.P007
