import Law.Common
import Law.Prazos.Counting

/-!
# Despacho 14809/2025 (SG-Gov): Regulamento de horários de trabalho e teletrabalho, articles 3-34

## Articles formalized
* 3 (período de funcionamento): business days, 8h-20h, extendable/anticipated when government support requires.
* 6 (período normal de trabalho): 35 h / week, 7 h / day, one break of 1-2 h, at most 5 h consecutive.
* 7 (modalidades): regular and specific modalities; change of modality with prior agreement and 15 days' notice.
* 8 (isenção de horário): eligible careers, effect on the first day of the month after the declaration, the 10th
  business-day cut-off for processing in that month (otherwise paid a month later, retroactively), 35/140 h targets,
  overtime on rest days, holidays or when the 11-hour rest is not ensured.
* 9 (horário flexível): plataformas fixas 10h-12h and 14h30-16h30, window 8h-20h, 9 h maximum, half/full day falta.
* 10 (flexibilidade): monthly settlement: credit carried up to 7 h (10 h, credit or debit, for disabled workers),
  enjoyment in one 7 h or two 3 h 30 periods with 50 % staff presence, faltas per started average day of debit.
* 11 (jornada contínua): one break of at most 30 min counted as work, not in the first or last 30 min, at most 5 h
  uninterrupted, 7 h (6 h with the reduction for the cases of n.º 5), 15-min tolerance, one-year term with automatic
  renewal (15 days' notice), suspension with 10 business days' notice, 48 h to report cessation of the grounds.
* 12 (meia jornada): eligibility, minimum one year, 60 % pay for half time.
* 13 (horário rígido): 9h-12h30 and 14h-17h30, 15-min tolerance.
* 15 (horários específicos): conditions of authorization, termination with 10 business days' notice.
* 17 and 32 n.º 6 (reuniões): 10h00-16h30 window, 24 h notice "sempre que possível".
* 18 (familiares): 24 h notice or the possible notice.
* 20 (assiduidade): validation of manual records until the 3rd business day after the occurrence.
* 21 (interrupção ocasional): 24 h notice, same-day consent for a), never a full day, no harm to the service.
* 22 (trabalho suplementar): definition (general and for workers under isenção) and admissibility.
* 24 (tempo parcial): shorter week than full time, preference for the art. 11 n.º 5 cases, 30 days' notice.
* 26 (teletrabalho): eligibility, alternation with at least 3 presential days a week, exceptions (incl. > 50 km).
* 27 (teletrabalho pontual): at most 30 days a year, 48 h notice or the shortest possible.
* 29 (procedimento): opinion of the unit head within 5 business days.
* 30 (acordo de teletrabalho): start on the first day of the month after signing, fixed term at most 6 months with
  automatic renewal (15 days' notice), open-ended agreement ends on the 60th day after notice, denúncia in the first
  30 days, immediate cessation on breach.
* 32 (direitos e deveres): summons to attend with 24 h notice, unjustified non-attendance is a falta.
* 33 (privacidade): home visit needs 48 h notice, consent, presence of the worker, working hours.
* 34 (transitória): review of all modalities except the isenção of the two specialist careers, new request within
  10 business days, old modality kept until the decision.

## Modelling choices and readings
* Times of day are minutes since midnight; durations are minutes; days are day numbers; business days are a
  calendar parameter `util : Nat → Bool`, counted with `Law.Prazos.addC` (start day excluded). Months are month
  indices (`y * 12 + m - 1`). Judgment facts ("devidamente fundamentado", "não afete o normal funcionamento") are
  `Bool` inputs. The 10 business days of 11 n.º 8 and of 15 n.º 3 are counted back from the
  suspension or the end: there are at least 10 from the day of the notice, which counts, to the eve.
* 6 n.º 3 and 9: a working day is modelled with a single break ("por um intervalo de descanso"). Under that reading
  a flexible day that respects the plataformas fixas cannot end after 19h30 (`flex_single_break_exit_le_1930`), so
  the 20h end of art. 9 n.º 2 b) is reachable only if a second break is allowed. Art. 9 n.º 2 b) only says the window
  must "possibilitar" that end, so this is recorded as a note, not a finding.
* 9: a worker who leaves at 12h must return by 14h, not 14h30: the gap between plataformas (150 min) exceeds the
  2-hour maximum break of art. 6 n.º 3 (`flex_leave_noon_return_by_14`).
* 10 n.º 5: when a disabled worker's balance exceeds 10 h the general rule (n.ºs 3 and 6) is applied; the text does
  not say what happens. A positive balance that is trabalho suplementar (n.º 3 "salvo") is not carried.
* 10 n.º 6: "por cada período igual ou inferior à duração média diária" read as one falta per started average day
  (ceiling division).
* 12 n.º 4: the 60 % is kept exact (`× 60`, in hundredths of cents); the statute does not say how to round.
* 8 n.º 6: the 35 h / 140 h targets are "tendencialmente"; 140 h is four 35 h weeks, while most months have more
  business days. Not a finding because the text is expressly indicative.
* 11 n.º 4 and 13 n.º 3: "no mesmo dia da mesma semana" is garbled in the DB (probably "no mesmo dia ou na mesma
  semana"); the compensation period is left as an input.
* 17 and 32 n.º 6 are verbatim the same rule; one definition cites both.

## Findings
None.

## Left out
Definitions without a decidable condition (3 n.º 1, 6 n.º 1, 9 n.º 1, 9 n.º 3 duties, 20 n.ºs 1, 3, 5, 6,
29 n.º 2 criteria, 30 n.º 1 and 8, 32 n.ºs 1-4, 33 n.ºs 1 and 3 object of the visit), the e-mail address of 8 n.º 3,
10 n.º 7 (which days the faltas are posted to), and the content of the part-time agreement (24 n.º 3). Art. 34 does not
say what happens to a worker who does not file the new request within the 10 business days.
-/

namespace Law.Acts.Despacho_14809_2025.P007

open Law

/-- Minutes since midnight of `h:m`. -/
def hm (h m : Nat) : Nat := h * 60 + m

/-- `k`-th business day after day `s` (start excluded), on calendar `util`. -/
def addUtil (util : Nat → Bool) (s k : Nat) : Nat := Law.Prazos.addC util s k

/-! ## Article 3 -/

/-- Source: Despacho 14809/2025 [anexo] art. 3 n.º 2 e 3 (vigor 1900-01-01). The service is open on business
days from 8h to 20h; outside that only if extended/anticipated because support to the government requires it. -/
def isOpen (businessDay : Bool) (t : Nat) (supportRequires : Bool) : Bool :=
  businessDay && ((decide (hm 8 0 ≤ t) && decide (t < hm 20 0)) || supportRequires)

/-! ## Article 6 -/

/-- Source: Despacho 14809/2025 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Normal weekly and daily working time,
Monday to Friday, in minutes (other modalities may differ). -/
def weeklyPNT : Nat := 35 * 60
/-- Source: Despacho 14809/2025 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Normal daily working time. -/
def dailyPNT : Nat := 7 * 60

/-- A working day split by one break: entry time, minutes worked before the break, break, minutes after. -/
structure Day where
  entry : Nat
  am : Nat
  brk : Nat
  pm : Nat

def Day.exit (d : Day) : Nat := d.entry + d.am + d.brk + d.pm
def Day.breakStart (d : Day) : Nat := d.entry + d.am
def Day.breakEnd (d : Day) : Nat := d.entry + d.am + d.brk

/-- Source: Despacho 14809/2025 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Break of 1 to 2 hours, so that no more
than 5 hours are worked consecutively. -/
def breakOk (d : Day) : Bool :=
  decide (60 ≤ d.brk) && decide (d.brk ≤ 120) && decide (d.am ≤ 300) && decide (d.pm ≤ 300)

/-- Source: Despacho 14809/2025 [anexo] art. 6 n.º 2 e 3 (vigor 1900-01-01). A standard day: 7 hours of work with
a compliant break. -/
def standardDayOk (d : Day) : Bool := decide (d.am + d.pm = dailyPNT) && breakOk d

/-- A standard 7-hour day spans between 8 and 9 hours and each half is at least 2 hours. -/
theorem standard_day_span (d : Day) (h : standardDayOk d = true) :
    hm 8 0 ≤ d.exit - d.entry ∧ d.exit - d.entry ≤ hm 9 0 ∧ 120 ≤ d.am ∧ 120 ≤ d.pm := by
  simp [standardDayOk, breakOk, dailyPNT, Day.exit, hm] at h ⊢
  omega

/-! ## Article 7 -/

inductive Modalidade | isencao | flexivel | jornadaContinua | meiaJornada | rigido | desfasado
  deriving DecidableEq, Repr

/-- Source: Despacho 14809/2025 [anexo] art. 7 n.º 1 e 2 (vigor 1900-01-01). The regular modalities (n.º 1);
the others (n.º 2) need a justification in the organisation of the service. -/
def Modalidade.regular : Modalidade → Bool
  | .isencao | .flexivel | .jornadaContinua => true
  | _ => false

/-- Source: Despacho 14809/2025 [anexo] art. 7 n.º 2 (vigor 1900-01-01). A modality may be set if regular or if
justified by the organisation and functioning of the service. -/
def modalityAdmissible (m : Modalidade) (justified : Bool) : Bool := m.regular || justified

/-- Source: Despacho 14809/2025 [anexo] art. 7 n.º 3 e 4 (vigor 1900-01-01). Choice at admission needs prior
agreement of the head; a later change also needs communication to the DSOGP at least 15 days ahead. -/
def modalityRequestOk (atAdmission headAgrees : Bool) (commDay effectDay : Nat) : Bool :=
  headAgrees && (atAdmission || decide (commDay + 15 ≤ effectDay))

/-! ## Article 8 -/

inductive Carreira | tecnicoSuperiorEspecialista | especialistaSTI | outra
  deriving DecidableEq, Repr

/-- Source: Despacho 14809/2025 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Who may work under isenção
(non-subjection to maximum limits): cases in the law or IRCT, plus the two specialist careers. -/
def isencaoEligible (c : Carreira) (byLawOrIRCT : Bool) : Bool :=
  byLawOrIRCT || c == .tecnicoSuperiorEspecialista || c == .especialistaSTI

/-- Source: Despacho 14809/2025 [anexo] art. 8 n.º 3 (vigor 1900-01-01). The adhesion takes effect on the first
day of the month after the month of presentation (month indices). -/
def isencaoEffectMonth (submittedMonth : Nat) : Nat := submittedMonth + 1

/-- Source: Despacho 14809/2025 [anexo] art. 8 n.º 4 (vigor 1900-01-01). Month in which the supplement is first
processed: the month it reports to if the declaration came by the 10th business day of the previous month
(`bdOrdinal` = ordinal of the business day of submission in its month), otherwise one month later, retroactively. -/
def isencaoFirstPayMonth (submittedMonth bdOrdinal : Nat) : Nat :=
  if bdOrdinal ≤ 10 then submittedMonth + 1 else submittedMonth + 2

/-- Source: Despacho 14809/2025 [anexo] art. 8 n.º 4 (vigor 1900-01-01). Supplement paid in the first payment
month: the months already due since the effect month (retroactive effect). -/
def isencaoFirstPayment (monthly : Cents) (submittedMonth bdOrdinal : Nat) : Cents :=
  monthly * ((isencaoFirstPayMonth submittedMonth bdOrdinal - isencaoEffectMonth submittedMonth + 1 : Nat) : Int)

/-- The cut-off only delays payment by one month; nothing is lost (two months paid at once when late). -/
theorem isencao_late_no_loss (a : Cents) (s b : Nat) (hb : 10 < b) :
    isencaoFirstPayMonth s b = isencaoEffectMonth s + 1 ∧ isencaoFirstPayment a s b = 2 * a := by
  have hn : ¬ b ≤ 10 := by omega
  have e : s + 2 - (s + 1) + 1 = 2 := by omega
  simp only [isencaoFirstPayMonth, isencaoFirstPayment, isencaoEffectMonth, hn, if_false, e]
  refine ⟨trivial, ?_⟩
  unfold Cents at *
  omega

/-- Source: Despacho 14809/2025 [anexo] art. 8 n.º 6 (vigor 1900-01-01). Indicative weekly and monthly working
time under isenção ("tendencialmente"), in minutes. -/
def isencaoTarget : Nat × Nat := (35 * 60, 140 * 60)

/-- Source: Despacho 14809/2025 [anexo] art. 8 n.º 7 (vigor 1900-01-01). Minimum rest between two daily periods. -/
def minDailyRest : Nat := 11 * 60

/-- Source: Despacho 14809/2025 [anexo] art. 8 n.º 5 e 7 (vigor 1900-01-01). Workers under isenção must work
beyond the daily period when called; overtime is due only for work on weekly rest days or holidays or when the
11-hour rest is not ensured. -/
def isencaoOvertimeArt8 (restDay holiday : Bool) (restBefore : Nat) : Bool :=
  restDay || holiday || decide (restBefore < minDailyRest)

/-! ## Article 9 -/

/-- Source: Despacho 14809/2025 [anexo] art. 9 n.º 2 a) b) c) (vigor 1900-01-01). A flexible day with one break:
presence in the plataformas fixas 10h-12h and 14h30-16h30 (so the break lies in 12h-14h30), within 8h-20h, and at
most 9 hours of work. -/
def flexDayOk (d : Day) : Bool :=
  decide (hm 8 0 ≤ d.entry) && decide (d.entry ≤ hm 10 0) &&
  decide (hm 12 0 ≤ d.breakStart) && decide (d.breakEnd ≤ hm 14 30) &&
  decide (hm 16 30 ≤ d.exit) && decide (d.exit ≤ hm 20 0) && decide (d.am + d.pm ≤ 9 * 60)

/-- Source: Despacho 14809/2025 [anexo] art. 9 n.º 2 d) (vigor 1900-01-01). Unjustified absence from the
plataformas: half a day of falta per period missed (in half days), if the service decides to mark it. -/
def flexFaltaHalfDays (missedAM missedPM justified marked : Bool) : Nat :=
  if justified || !marked then 0 else (if missedAM then 1 else 0) + (if missedPM then 1 else 0)

/-- With a single break, the art. 6 n.º 3 two-hour cap means a worker leaving at 12h must be back by 14h. -/
theorem flex_leave_noon_return_by_14 (d : Day) (hf : flexDayOk d = true) (hb : breakOk d = true)
    (h12 : d.breakStart = hm 12 0) : d.breakEnd ≤ hm 14 0 := by
  simp [flexDayOk, breakOk, Day.breakStart, Day.breakEnd, Day.exit, hm] at hf hb h12 ⊢
  omega

/-- With a single break and the 5-hour cap of art. 6 n.º 3, a flexible day cannot end after 19h30, although
art. 9 n.º 2 b) opens the window to 20h. -/
theorem flex_single_break_exit_le_1930 (d : Day) (hf : flexDayOk d = true) (hb : breakOk d = true) :
    d.exit ≤ hm 19 30 := by
  simp [flexDayOk, breakOk, Day.breakStart, Day.breakEnd, Day.exit, hm] at hf hb ⊢
  omega

/-! ## Article 10 -/

def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-- Source: Despacho 14809/2025 [anexo] art. 10 n.º 3, 5 e 6 (vigor 1900-01-01). Monthly settlement of the balance
(minutes): returns the balance carried to the next month and the number of faltas. Credit carried up to 7 h unless it
is overtime; disabled workers carry credit or debit up to 10 h; otherwise a debit gives one falta per started average
day. -/
def settle (disabled overtime : Bool) (balance : Int) (avgDaily : Nat) : Int × Nat :=
  if disabled && decide (balance.natAbs ≤ 600) then (balance, 0)
  else if 0 ≤ balance then (if overtime then 0 else min balance 420, 0)
  else (0, ceilDiv balance.natAbs avgDaily)

/-- A debit of a single minute already costs one (justifiable) falta for a non-disabled worker. -/
theorem one_minute_debit (avg : Nat) (h : 0 < avg) : (settle false false (-1) avg).2 = 1 := by
  simp [settle, ceilDiv]
  exact Nat.div_self h

/-- For a debit of up to 10 h the two regimes differ: disabled workers carry it, others get faltas. -/
theorem disabled_debit_differs (b : Nat) (avg : Nat) (h1 : 0 < b) (h2 : b ≤ 600) (ha : 0 < avg) :
    (settle true false (-(b : Int)) avg).2 = 0 ∧ 0 < (settle false false (-(b : Int)) avg).2 := by
  have hn : (-(b : Int)).natAbs = b := by omega
  refine ⟨?_, ?_⟩
  · simp [settle, hn, h2]
  · have hneg : ¬ (0 ≤ -(b : Int)) := by omega
    simp only [settle, Bool.false_and, Bool.false_eq_true, if_false, hneg, hn, ceilDiv]
    exact Nat.div_pos (by omega) ha

/-- Source: Despacho 14809/2025 [anexo] art. 10 n.º 4 (vigor 1900-01-01). Enjoyment of the 7-hour credit: one
period of 7 h or two of 3 h 30 on different days, with authorization, no harm to the service, and at least 50 % of the
unit present. -/
def creditUseOk (periods : List (Nat × Nat)) (authorized noHarm : Bool) (present staff : Nat) : Bool :=
  authorized && noHarm && decide (staff ≤ 2 * present) &&
  match periods with
  | [(_, 420)] => true
  | [(d1, 210), (d2, 210)] => d1 != d2
  | _ => false

/-! ## Article 11 -/

/-- Reasons of art. 11 n.º 5 a)-j). -/
inductive JCReason | a | b | c | d | e | f | g | h | i | j
  deriving DecidableEq, Repr

/-- Source: Despacho 14809/2025 [anexo] art. 11 n.º 6 (vigor 1900-01-01). Requests under a) to h) must state the
facts; i) and j) must be duly grounded. -/
def jcRequestOk (r : JCReason) (factsStated grounded : Bool) : Bool :=
  match r with
  | .i | .j => grounded
  | _ => factsStated

/-- Source: Despacho 14809/2025 [anexo] art. 11 n.º 3 e 5 (vigor 1900-01-01). Duration of jornada contínua: 7 h, or
6 h when the one-hour reduction is authorized for a case of n.º 5. -/
def jcDuration (reduced : Option JCReason) : Nat :=
  match reduced with
  | some _ => 6 * 60
  | none => 7 * 60

/-- Source: Despacho 14809/2025 [anexo] art. 11 n.º 1 e 2 (vigor 1900-01-01). A jornada contínua day (`am`/`pm` =
work before/after the break; the break counts as work): one break of at most 30 min, not in the first or last 30 min,
no uninterrupted work over 5 h. -/
def jcDayOk (dur : Nat) (d : Day) : Bool :=
  decide (d.am + d.brk + d.pm = dur) && decide (d.brk ≤ 30) &&
  (if d.brk = 0 then decide (d.am + d.pm ≤ 300)
   else decide (30 ≤ d.am) && decide (30 ≤ d.pm) && decide (d.am ≤ 300) && decide (d.pm ≤ 300))

/-- In both durations (7 h and 6 h) the break must actually be taken, and in the 7-hour day it must start between
1 h 30 and 5 h after entry. -/
theorem jc_break_window (r : Option JCReason) (d : Day) (h : jcDayOk (jcDuration r) d = true) :
    0 < d.brk ∧ (r = none → 90 ≤ d.am ∧ d.am ≤ 300) := by
  cases r <;> by_cases hb : d.brk = 0 <;> simp [jcDayOk, jcDuration, hb] at h ⊢ <;> omega

/-- Source: Despacho 14809/2025 [anexo] art. 11 n.º 4 e 13 n.º 3 (vigor 1900-01-01). A late entry of up to 15 min
may be excused by the superior (fixed jornada contínua, horário rígido), with compensation. -/
def lateExcusable (lateMin : Nat) (superiorExcuses compensated : Bool) : Bool :=
  decide (lateMin ≤ 15) && superiorExcuses && compensated

/-- Source: Despacho 14809/2025 [anexo] art. 11 n.º 7 (vigor 1900-01-01). Granted for one year, renewing unless a
party declares in writing at least 15 days before the end that it does not want renewal. -/
def jcRenews (nonRenewalNotice : Option Nat) (endDay : Nat) : Bool :=
  match nonRenewalNotice with
  | none => true
  | some n => !decide (n + 15 ≤ endDay)

/-- Suspension for imperative needs: by despacho, notified at least 10 business days ahead, counted
back from the suspension, or with the possible notice when that is impossible.

Source: Despacho 14809/2025 [anexo] art. 11 n.º 8 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b),
c) (vigor 1900-01-01), counted back. -/
def jcSuspensionOk (util : Nat → Bool) (imperative despacho tenPossible : Bool)
    (notifyDay effectDay : Nat) : Bool :=
  imperative && despacho &&
    (!tenPossible || decide (addUtil util (notifyDay - 1) 10 < effectDay))

/-- For a suspension on Friday 27 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    let notifiedOn := fun day : Date =>
      jcSuspensionOk Law.Prazos.pt.biz true true true day.toDays (Date.toDays ⟨2026, 3, 27⟩)
    notifiedOn ⟨2026, 3, 15⟩ = false ∧ notifiedOn ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- Source: Despacho 14809/2025 [anexo] art. 11 n.º 9 (vigor 1900-01-01). For a worker-student the jornada
contínua is suspended in the non-teaching period. -/
def jcActive (studentGround nonTeaching : Bool) : Bool := !(studentGround && nonTeaching)

/-- Source: Despacho 14809/2025 [anexo] art. 11 n.º 10 (vigor 1900-01-01). Cessation of the grounds must be
reported to the DSOGP within 48 hours (in hours), or as soon as possible if that cannot be done. -/
def jcCessationReportOk (ceasedAt reportedAt : Nat) (possible : Bool) : Bool :=
  !possible || decide (reportedAt ≤ ceasedAt + 48)

/-- Source: Despacho 14809/2025 [anexo] art. 11 n.º 11 (vigor 1900-01-01). Flexible jornada contínua: entry and exit
chosen daily with the head's agreement, within the art. 3 functioning period, completing the daily period. -/
def jcFlexOk (agreed : Bool) (dur entry exit : Nat) : Bool :=
  agreed && decide (hm 8 0 ≤ entry) && decide (exit ≤ hm 20 0) && decide (entry + dur ≤ exit)

/-! ## Article 12 -/

/-- Source: Despacho 14809/2025 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Eligibility for meia jornada: 55 or more
at the request with a grandchild under 12, or a child under 12 (any age if disabled or chronically ill). -/
def meiaJornadaEligible (age : Nat) (grandchildUnder12 childUnder12 childDisabledOrChronic : Bool) : Bool :=
  (decide (55 ≤ age) && grandchildUnder12) || childUnder12 || childDisabledOrChronic

/-- Source: Despacho 14809/2025 [anexo] art. 12 n.º 1 e 3 (vigor 1900-01-01). Half of the full-time period, for at
least one year (months), requested in writing. -/
def meiaJornadaOk (written : Bool) (months : Nat) : Bool := written && decide (12 ≤ months)

/-- Source: Despacho 14809/2025 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Daily working time in meia jornada. -/
def meiaJornadaDaily : Nat := dailyPNT / 2

/-- Source: Despacho 14809/2025 [anexo] art. 12 n.º 4 (vigor 1900-01-01). Pay: 60 % of full-time pay, exact, in
hundredths of a cent. -/
def meiaJornadaPayX100 (full : Cents) : Int := full * 60

/-- Per hour worked, meia jornada pays 20 % more than full time (60 % pay for 50 % time). -/
theorem meia_jornada_hourly_premium (full : Cents) (h : 0 < full) :
    2 * meiaJornadaPayX100 full = 120 * full ∧ 100 * full < 2 * meiaJornadaPayX100 full := by
  unfold meiaJornadaPayX100 Cents at *; omega

/-! ## Article 13 -/

/-- Source: Despacho 14809/2025 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Horário rígido: 9h-12h30 and 14h-17h30. -/
def rigidDay : Day := ⟨hm 9 0, 210, 90, 210⟩

/-- The rigid schedule meets art. 6 (7 h, 1 h 30 break, 3 h 30 blocks) and lies within the art. 3 period. -/
theorem rigid_consistent : standardDayOk rigidDay = true ∧ hm 8 0 ≤ rigidDay.entry ∧ rigidDay.exit ≤ hm 20 0 := by
  decide

/-! ## Article 15 -/

/-- Source: Despacho 14809/2025 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Specific schedule in the worker's interest:
request with the superior's opinion, relevant grounded situation, no harm to the service, authorized by the head of
the service. -/
def specificScheduleOk (request opinion grounded noHarm authorized : Bool) : Bool :=
  request && opinion && grounded && noHarm && authorized

/-- Termination of a specific schedule needs at least 10 business days' notice, counted back from
the end.

Source: Despacho 14809/2025 [anexo] art. 15 n.º 3 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b),
c) (vigor 1900-01-01), counted back. -/
def specificEndOk (util : Nat → Bool) (notifyDay endDay : Nat) : Bool :=
  decide (addUtil util (notifyDay - 1) 10 < endDay)

/-- For an end on Friday 27 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    let notifiedOn := fun day : Date =>
      specificEndOk Law.Prazos.pt.biz day.toDays (Date.toDays ⟨2026, 3, 27⟩)
    notifiedOn ⟨2026, 3, 15⟩ = false ∧ notifiedOn ⟨2026, 3, 13⟩ = true := by decide +kernel

/-! ## Articles 17, 18 and 32 -/

/-- Source: Despacho 14809/2025 [anexo] art. 17 (vigor 1900-01-01). Also art. 32 n.º 6 (same text). Meetings: as
a rule between 10h00 and 16h30, scheduled at least 24 h ahead (times in minutes) whenever possible. -/
def meetingOk (start finish scheduledAt startAbs : Nat) (exception noticePossible : Bool) : Bool :=
  (exception || (decide (hm 10 0 ≤ start) && decide (finish ≤ hm 16 30))) &&
  (!noticePossible || decide (scheduledAt + 24 * 60 ≤ startAbs))

/-- Source: Despacho 14809/2025 [anexo] art. 18 (vigor 1900-01-01). Presence of dependants on the premises:
exceptional, for work-family conciliation, authorized by the superior, asked 24 h ahead (minutes) or as early as
possible. -/
def dependantsOk (exceptional conciliation authorized possible : Bool) (askedAt visitAt : Nat) : Bool :=
  exceptional && conciliation && authorized && (!possible || decide (askedAt + 24 * 60 ≤ visitAt))

/-- Source: Despacho 14809/2025 [anexo] art. 32 n.º 5 e 8 (vigor 1900-01-01). A teleworker summoned with at least
24 h notice (minutes) must attend; unjustified non-attendance is a falta. -/
def teleworkFalta (notifiedAt dueAt : Nat) (attended justified : Bool) : Bool :=
  decide (notifiedAt + 24 * 60 ≤ dueAt) && !attended && !justified

/-! ## Article 20 -/

/-- Source: Despacho 14809/2025 [anexo] art. 20 n.º 2 (vigor 1900-01-01). A manual record (system failure,
forgetfulness, outside work) is validated by the superior by the 3rd business day after the occurrence. -/
def manualRecordDeadline (util : Nat → Bool) (occurrence : Nat) : Nat := addUtil util occurrence 3

/-- Source: Despacho 14809/2025 [anexo] art. 20 n.º 7 (vigor 1900-01-01). Recording another person's entry or exit
may give rise to disciplinary liability. -/
def recordByOtherDisciplinary (recorder worker : Nat) : Bool := recorder != worker

/-! ## Article 21 -/

inductive Interruption | personalNeed | employerConsent
  deriving DecidableEq

/-- Source: Despacho 14809/2025 [anexo] art. 21 n.º 2 e 3 (vigor 1900-01-01). An occasional interruption (counted as
work) is authorized when asked 24 h ahead (minutes) or, for personal needs, with same-day express consent; never a
whole day, recorded, and without affecting the service. -/
def interruptionOk (k : Interruption) (askedAt startAt : Nat) (sameDayConsent wholeDay recorded affects : Bool) : Bool :=
  (decide (askedAt + 24 * 60 ≤ startAt) || (k == .personalNeed && sameDayConsent)) &&
  !wholeDay && recorded && !affects

/-! ## Article 22 -/

/-- Source: Despacho 14809/2025 [anexo] art. 22 n.º 1 e 2 (vigor 1900-01-01). Overtime: work outside the schedule;
for specialists who adhered to isenção, only work that breaks the 11-hour rest or falls on a rest day or holiday. -/
def isOvertime (isencaoAdhered outsideSchedule restDay holiday : Bool) (restBefore : Nat) : Bool :=
  if isencaoAdhered then restDay || holiday || decide (restBefore < 11 * 60) else outsideSchedule

/-- Art. 22 n.º 2 and art. 8 n.º 7 give the same overtime test for isenção; work beyond the daily period on an
ordinary day with 11 h rest is not overtime (art. 8 n.º 5). -/
theorem isencao_overtime_agree (o r h : Bool) (rest : Nat) :
    isOvertime true o r h rest = isencaoOvertimeArt8 r h rest ∧
    isOvertime true true false false (11 * 60 + rest) = false := by
  simp [isOvertime, isencaoOvertimeArt8, minDailyRest]

/-- Source: Despacho 14809/2025 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Overtime is admissible only for eventual
and transitory increases not justifying a hire, force majeure, or to prevent or repair serious damage. -/
def overtimeAdmissible (transitoryIncrease hireJustified forceMajeure seriousDamage : Bool) : Bool :=
  (transitoryIncrease && !hireJustified) || forceMajeure || seriousDamage

/-! ## Article 24 -/

/-- Source: Despacho 14809/2025 [anexo] art. 24 n.º 1, 2 e 4 (vigor 1900-01-01). Part-time: weekly period below full
time, agreed days, request at least 30 days ahead; the art. 11 n.º 5 cases are preferred (returned as priority). -/
def partTimeOk (weekly : Nat) (agreedDays : Bool) (requestDay startDay : Nat) : Bool :=
  decide (weekly < weeklyPNT) && agreedDays && decide (requestDay + 30 ≤ startDay)

/-- Source: Despacho 14809/2025 [anexo] art. 24 n.º 2 (vigor 1900-01-01). Preference among part-time requests for the
situations of art. 11 n.º 5. -/
def partTimePriority (r : Option JCReason) : Nat := if r.isSome then 1 else 0

/-! ## Articles 26 and 27 -/

/-- Source: Despacho 14809/2025 [anexo] art. 26 n.º 1, 2, 3 e 4 (vigor 1900-01-01). Telework in alternation: tasks
with technical autonomy doable remotely, compatible content, resources, and at least 3 presential days a week unless
an exceptional grounded case (reduced capacity/disability/chronic/oncological illness, medical indication, residence
more than 50 km, in metres). -/
def teleworkOk (autonomy remote compatible resources : Bool) (presentialDays : Nat)
    (grounded reducedCapacity medical : Bool) (distanceM : Nat) : Bool :=
  autonomy && remote && compatible && resources &&
  (decide (3 ≤ presentialDays) || (grounded && (reducedCapacity || medical || decide (50000 < distanceM))))

/-- Without an exception, at most 2 days of a 5-day week may be teleworked. -/
theorem telework_max_two_days (a r c s : Bool) (p tele dist : Nat) (hw : p + tele = 5)
    (h : teleworkOk a r c s p false false false dist = true) : tele ≤ 2 := by
  simp [teleworkOk] at h; omega

/-- Source: Despacho 14809/2025 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Occasional telework: at most 30 days a year,
asked 48 h ahead (minutes) or as soon as possible. -/
def pontualOk (daysThisYear : Nat) (askedAt startAt : Nat) (possible : Bool) : Bool :=
  decide (daysThisYear ≤ 30) && (!possible || decide (askedAt + 48 * 60 ≤ startAt))

/-! ## Article 29 -/

/-- Source: Despacho 14809/2025 [anexo] art. 29 n.º 2 (vigor 1900-01-01). The unit head issues the grounded opinion
within the 5 business days after the request. -/
def opinionDeadline (util : Nat → Bool) (requestDay : Nat) : Nat := addUtil util requestDay 5

/-! ## Article 30 -/

/-- Source: Despacho 14809/2025 [anexo] art. 30 n.º 2 (vigor 1900-01-01). Telework starts, as a rule, in the month
after the month in which the agreement is signed (month indices; first day of that month). -/
def teleworkStartMonth (signedMonth : Nat) : Nat := signedMonth + 1

/-- Source: Despacho 14809/2025 [anexo] art. 30 n.º 3 e 4 (vigor 1900-01-01). A fixed-term agreement lasts at most
six months; open-ended (`none`) is allowed. -/
def teleworkTermOk (months : Option Nat) : Bool :=
  match months with
  | none => true
  | some m => decide (m ≤ 6)

/-- Source: Despacho 14809/2025 [anexo] art. 30 n.º 4 (vigor 1900-01-01). A fixed-term agreement renews for an equal
period unless a party declares in writing at least 15 days before the end that it does not want renewal. -/
def teleworkRenews (nonRenewalNotice : Option Nat) (endDay : Nat) : Bool :=
  match nonRenewalNotice with
  | none => true
  | some n => !decide (n + 15 ≤ endDay)

/-- Source: Despacho 14809/2025 [anexo] art. 30 n.º 5, 6 e 9 (vigor 1900-01-01). Day on which the agreement ends:
breach ends it immediately; denúncia within the first 30 days of execution; an open-ended agreement ends on the
60th day after a written communication. `none` = no end. -/
def teleworkEnd (openEnded : Bool) (startDay : Nat) (commDay : Option Nat) (breachDay : Option Nat) : Option Nat :=
  match breachDay with
  | some b => some b
  | none =>
    match commDay with
    | none => none
    | some c => if c < startDay + 30 then some c else if openEnded then some (c + 60) else none

/-! ## Article 33 -/

/-- Source: Despacho 14809/2025 [anexo] art. 33 n.º 2 e 3 (vigor 1900-01-01). Employer visit to a teleworker's home:
48 h notice (minutes), the worker's agreement, in the worker's presence, during working hours. -/
def homeVisitOk (noticeAt visitAt : Nat) (agrees present workingHours : Bool) : Bool :=
  decide (noticeAt + 48 * 60 ≤ visitAt) && agrees && present && workingHours

/-! ## Article 34 -/

/-- Source: Despacho 14809/2025 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Every current modality and telework
agreement is reviewed except the isenção of the two specialist careers. -/
def mustReview (m : Modalidade) (c : Carreira) : Bool :=
  !(m == .isencao && (c == .tecnicoSuperiorEspecialista || c == .especialistaSTI))

/-- Source: Despacho 14809/2025 [anexo] art. 34 n.º 2 (vigor 1900-01-01). New request within 10 business days of the
regulation's entry into force (a parameter). -/
def newRequestDeadline (util : Nat → Bool) (entryIntoForce : Nat) : Nat := addUtil util entryIntoForce 10

/-- Source: Despacho 14809/2025 [anexo] art. 34 n.º 3 (vigor 1900-01-01). Until the decision on the new request the
worker keeps the previous modality or telework. -/
def keepsPrevious (requested decided : Bool) : Bool := requested && !decided

end Law.Acts.Despacho_14809_2025.P007
