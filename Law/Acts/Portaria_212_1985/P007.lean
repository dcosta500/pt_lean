import Law.Common

/-!
# Portaria n.º 212/85 (statute of the staff of the associações de beneficiários) — batch 007

Articles formalized (context `decreto`): 3 (admission), 6 (trial period), 15 and 16 (normal working time),
18 n.º 2 (compensatory rest for overtime), 20 (night work), 21 (weekly rest), 23 (holidays), 24 n.º 2
(justified absences), 25 (unpaid leave), 29 (exemption from working hours), 30 (overtime pay), 31 (shift
allowance), 32 (night pay), 34 (Christmas allowance), 35 (diuturnidades), 37 (abono para falhas).
Nothing triaged (`results/triage/Portaria_212_1985_007.jsonl` is empty).

## Modelling choices and readings
* Time of day and working time are in minutes. Money is in the smallest unit of the currency the text uses: the
  escudo amounts of art. 35 and 37 (1700$00, 1500$00) are kept in centavos (`Centavos`); no euro conversion is applied.
  Percentages are `Law.Rate` (milli-percent); supplements are `Law.scaled` values (units of 10⁻⁵ of the money unit),
  exact, because the text never says how to round.
* Art. 3: the annex I conditions ("Sem prejuízo do disposto no anexo I") are a `Bool` input.
* Art. 6: the first 15 days are counted as calendar days starting on the first day of the contract (day 0 … day 14).
  For n.º 2 posts the contract fixes the end of the trial; a fixed period longer than 6 months is read as reduced to
  6 months (not as void). A n.º 2 post whose contract fixes no period has no trial period at all: n.º 1 "não se aplica"
  and nothing replaces it (`special_without_clause_no_trial`); this is a drafting gap, noted, not a finding.
  "salvo acordo escrito em contrário" is read as excluding the trial period in either case.
* Art. 15/16: "1 dia de descanso por semana, além do prescrito na lei" is a `Bool` input; with it the daily limit is
  raised by at most 1 hour (n.º 3); the weekly limit is never raised.
* Art. 18 n.º 2 is read as: compensatory rest exists only for overtime on the mandatory weekly rest day (the
  adaptation of the general law). The other grammatical reading — that for rest-day overtime the worker has *only*
  compensatory rest and no pay — would contradict art. 30 n.º 2 (+100 % for overtime on the mandatory rest day);
  `readings_of_art18_differ` shows the two readings disagree exactly on rest-day overtime pay. Since the first reading
  is coherent with art. 30, this is a note, not a finding.
* Art. 20: night = from 20:00 (inclusive) to 07:00 (exclusive) of the next day.
* Art. 24 n.º 2: the day caps of a) to c) are encoded; a) counts 11 working days (rest days excluded), b) and c)
  count consecutive calendar days. d) to g) have no numeric cap; whether the act was "necessário e inadiável",
  the fact "não imputável", or the authorisation exist are `Bool` inputs folded into the reason.
* Art. 25: "por períodos até 1 ano" is read as each period (initial or extension) lasting at most 12 months; the grant
  itself is at the employer's discretion (`pode`), a `Bool` input.
* Art. 30: "horas ou fracções subsequentes" is read as: after the first hour, each started hour counts as a whole hour.
  The first hour is counted whenever any overtime is worked. Art. 30 n.º 2 is a minimum; it is applied per started hour
  too, so it can be compared with n.º 1 (`restDay_min_ge_normalDay`).
* Art. 31: a) is read as "2 shifts, exactly one (partly) at night"; b) as "3 shifts, or 2 shifts both (partly) at
  night". Under the broader reading of b) ("2-shift regime that is total or partly night") every a) case is also a b)
  case and the specific a) must prevail. A 2-shift regime with no night shift gets no
  allowance (consistent with n.º 2, which ties the allowance to night work). By n.º 2 the night premium of art. 32 is
  not added for shift work (`nightPremium`).
* Art. 34: amounts are `monthly * twelfths / 12`, truncated (rounding unspecified). Situations of n.º 2–4 give
  the number of completed months, capped at 12.
* Art. 37 n.º 2: the substitute's share is proportional to substitution days over the days of the month; the
  holder keeps the rest. Shares are kept multiplied by the days of the month so they add up exactly.
* Art. 23 n.º 1 announces only "a adaptação prevista no n.º 5", but n.º 2 (22 working days) is also an adaptation:
  drafting slip, no effect.

## Findings
None.

## Left out
Art. 18 n.º 1, 23 n.º 1, 24 n.º 1 (references to the general law); art. 25 n.º 3 to 5 (effects without a decidable
condition beyond "mantém o direito ao lugar"); art. 35 n.º 2 (which past service counts: encoded only as the input
`yearsOfService`, the exclusion of service already counted elsewhere is the caller's job).
-/

namespace Law.Acts.Portaria_212_1985.P007

open Law

/-- Escudo amounts in centavos (1$00 = 100). -/
abbrev Centavos := Int

/-! ## Art. 3 — admission -/

/-- Source: Portaria 212/1985 [decreto] art. 3 (vigor 1900-01-01). General admission conditions: age at least 15,
compulsory schooling, without prejudice to the annex I conditions (input). -/
def admissible (age : Nat) (compulsorySchooling annexIConditions : Bool) : Bool :=
  decide (15 ≤ age) && compulsorySchooling && annexIConditions

/-! ## Art. 6 — trial period -/

/-- Same day `n` months later, clamped to the last day of the month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.m - 1 + n
  let y := t.y + k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

structure TrialContract where
  start : Date
  /-- "acordo escrito em contrário" excluding the trial period. -/
  writtenExclusion : Bool
  /-- n.º 2: aptitude can only be judged after a longer period (nature, technical complexity, responsibility). -/
  specialPost : Bool
  /-- n.º 2: end of the trial period fixed in the individual contract, if any. -/
  fixedEnd : Option Date

/-- Source: Portaria 212/1985 [decreto] art. 6 n.º 1 e n.º 2 (vigor 1900-01-01). Either party may terminate on `t`
without notice, reason or compensation: within the first 15 days, or for n.º 2 posts until the contractual end,
capped at 6 months. -/
def freeTermination (c : TrialContract) (t : Date) : Bool :=
  if c.writtenExclusion then false
  else if c.specialPost then
    match c.fixedEnd with
    | none => false
    | some e => decide (c.start ≤ t) && decide (t ≤ e) && decide (t ≤ addMonths c.start 6)
  else decide (c.start ≤ t) && decide (t.toDays < c.start.toDays + 15)

/-- Under n.º 2 the free-termination window never goes beyond 6 months from the start. -/
theorem special_window_le_six_months (c : TrialContract) (t : Date) (hs : c.specialPost = true)
    (h : freeTermination c t = true) : t ≤ addMonths c.start 6 := by
  unfold freeTermination at h
  cases hx : c.writtenExclusion <;> simp [hx, hs] at h
  cases he : c.fixedEnd <;> simp [he] at h
  exact h.2

/-- A n.º 2 post whose contract fixes no period has no trial period at all (n.º 1 does not apply either). -/
theorem special_without_clause_no_trial (c : TrialContract) (t : Date) (hs : c.specialPost = true)
    (hn : c.fixedEnd = none) : freeTermination c t = false := by
  unfold freeTermination; simp [hs, hn]

/-! ## Art. 15, 16 — normal working time (minutes) -/

/-- Source: Portaria 212/1985 [decreto] art. 15 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Daily limit for administrative
and technical staff: 7 h, up to 1 h more if an extra weekly rest day is granted. -/
def dailyLimitAdmin (extraRestDay : Bool) : Nat := if extraRestDay then 7 * 60 + 60 else 7 * 60

/-- Source: Portaria 212/1985 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Weekly limit for administrative and technical
staff: 38 h 30 min. -/
def weeklyLimitAdmin : Nat := 38 * 60 + 30

/-- Source: Portaria 212/1985 [decreto] art. 16 n.º 1, n.º 2 e n.º 3 (vigor 1993-05-17). Daily limit for the other
staff: 8 h, up to 1 h more if an extra weekly rest day is granted. -/
def dailyLimitOther (extraRestDay : Bool) : Nat := if extraRestDay then 8 * 60 + 60 else 8 * 60

/-- Source: Portaria 212/1985 [decreto] art. 16 n.º 1 (vigor 1993-05-17). Weekly limit for the other staff: 44 h from
April to September, 40 h in the other months. -/
def weeklyLimitOther (month : Nat) : Nat := if 4 ≤ month ∧ month ≤ 9 then 44 * 60 else 40 * 60

inductive StaffGroup | adminTechnical | other
  deriving DecidableEq, Repr

/-- Source: Portaria 212/1985 [decreto] art. 15 (vigor 1900-01-01). Source: Portaria 212/1985 [decreto] art. 16
(vigor 1993-05-17). A weekly schedule (minutes per working day) respects the normal working time. -/
def scheduleOk (g : StaffGroup) (month : Nat) (extraRestDay : Bool) (days : List Nat) : Bool :=
  match g with
  | .adminTechnical =>
      days.all (· ≤ dailyLimitAdmin extraRestDay) && decide (days.sum ≤ weeklyLimitAdmin)
  | .other => days.all (· ≤ dailyLimitOther extraRestDay) && decide (days.sum ≤ weeklyLimitOther month)

/-- Administrative staff always have a lower weekly limit than the other staff, in every month. -/
theorem admin_week_lt_other (month : Nat) : weeklyLimitAdmin < weeklyLimitOther month := by
  unfold weeklyLimitAdmin weeklyLimitOther; split <;> omega

/-- With the extra rest day (5 working days, art. 21 giving the other), five days at the raised daily limit exceed
the weekly limit in every case: the weekly limit always binds, so the extra hour can only be used on some days. -/
theorem raised_daily_needs_weekly (month : Nat) :
    5 * dailyLimitAdmin true > weeklyLimitAdmin ∧ 5 * dailyLimitOther true > weeklyLimitOther month := by
  unfold dailyLimitAdmin weeklyLimitAdmin dailyLimitOther weeklyLimitOther
  simp only [if_true]
  split <;> omega

/-! ## Art. 18, 30 — overtime -/

inductive DayKind | normal | mandatoryRest | complementaryRest | holiday
  deriving DecidableEq, Repr

/-- Source: Portaria 212/1985 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Paid compensatory rest arises only for
overtime on the mandatory weekly rest day (adopted reading). -/
def compensatoryRest (d : DayKind) : Bool := d == .mandatoryRest

/-- Started hours of overtime ("horas ou fracções"). -/
def startedHours (minutes : Nat) : Nat := (minutes + 59) / 60

/-- Source: Portaria 212/1985 [decreto] art. 30 n.º 1 e n.º 2 (vigor 1900-01-01). Minimum overtime supplement
(`scaled` units) for `minutes` of overtime at hourly pay `h`: on a normal day +50 % for the first hour and +75 % for
each subsequent started hour; on a rest day or holiday at least +100 % per started hour. -/
def overtimeSupplement (d : DayKind) (h : Cents) (minutes : Nat) : Int :=
  let n := startedHours minutes
  match d with
  | .normal => if n = 0 then 0 else scaled h 50000 + scaled h 75000 * ((n : Int) - 1)
  | _ => scaled h 100000 * (n : Int)

/-- The rest-day minimum is never below the normal-day supplement for the same overtime. -/
theorem restDay_min_ge_normalDay (d : DayKind) (hd : d ≠ .normal) (h : Cents) (hh : 0 ≤ h) (m : Nat) :
    overtimeSupplement .normal h m ≤ overtimeSupplement d h m := by
  unfold overtimeSupplement scaled
  unfold Cents at *
  generalize startedHours m = n
  cases d with
  | normal => exact absurd rfl hd
  | _ =>
    simp only
    split
    · next hn => simp [hn]
    · have key : (50000 : Int) + 75000 * ((n : Int) - 1) ≤ 100000 * (n : Int) := by omega
      have hm := Int.mul_le_mul_of_nonneg_left key hh
      rw [Int.mul_add, ← Int.mul_assoc, ← Int.mul_assoc] at hm
      exact hm

/-- The other reading of art. 18 n.º 2 ("only compensatory rest" for rest-day overtime, no pay). -/
def restDayPayUnderNarrowReading (_h : Cents) (_minutes : Nat) : Int := 0

/-- The two readings of art. 18 n.º 2 differ exactly on rest-day overtime: the narrow one leaves no pay, while
art. 30 n.º 2 grants at least +100 % for any positive overtime at positive pay. -/
theorem readings_of_art18_differ (h : Cents) (hh : 0 < h) (m : Nat) (hm : 0 < m) :
    restDayPayUnderNarrowReading h m < overtimeSupplement .mandatoryRest h m := by
  unfold restDayPayUnderNarrowReading overtimeSupplement scaled startedHours
  unfold Cents at *
  have : 1 ≤ (m + 59) / 60 := by omega
  have : (0 : Int) < h * 100000 := by omega
  exact Int.mul_pos this (by omega)

/-! ## Art. 20, 32, 31 — night work and shifts -/

/-- Source: Portaria 212/1985 [decreto] art. 20 (vigor 1900-01-01). A minute of the day (0 … 1439) is night work
from 20:00 to 07:00. -/
def isNight (minuteOfDay : Nat) : Bool := decide (20 * 60 ≤ minuteOfDay) || decide (minuteOfDay < 7 * 60)

/-- The night period lasts 11 hours. -/
theorem night_minutes : ((List.range 1440).filter isNight).length = 11 * 60 := by decide +kernel

/-- Source: Portaria 212/1985 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Shift allowance rate on the effective monthly
pay: 2 shifts with exactly one (partly) night shift 20 %; 3 shifts, or 2 shifts both (partly) night, 25 %. -/
def shiftRate (shifts nightShifts : Nat) : Rate :=
  if shifts = 3 then 25000
  else if shifts = 2 ∧ nightShifts = 2 then 25000
  else if shifts = 2 ∧ nightShifts = 1 then 20000
  else 0

/-- Source: Portaria 212/1985 [decreto] art. 32 (vigor 1900-01-01). Source: Portaria 212/1985 [decreto] art. 31 n.º 2
(vigor 1900-01-01). Night pay premium (`scaled` units): 25 % on the equivalent day pay, not added for shift work,
whose allowance already includes it. -/
def nightPremium (shiftWork : Bool) (dayPay : Cents) : Int :=
  if shiftWork then 0 else scaled dayPay 25000

/-! ## Art. 21 — weekly rest -/

/-- Source: Portaria 212/1985 [decreto] art. 21 (vigor 1900-01-01). The weekly rest day is Sunday (weekday 6), save
in exceptional cases (input). -/
def restDayOk (restDay : Date) (exceptional : Bool) : Bool := restDay.weekday == 6 || exceptional

/-! ## Art. 23 — holidays -/

/-- Source: Portaria 212/1985 [decreto] art. 23 n.º 2 (vigor 1993-05-17). Annual holidays: 22 working days. -/
def annualHolidays : Nat := 22

/-- Source: Portaria 212/1985 [decreto] art. 23 n.º 3, n.º 4 e n.º 5 (vigor 1993-05-17). Validity of a holiday
schedule: by agreement any dates; failing agreement the employer sets it within 1 May – 31 October, unless serious
harm to the service. -/
def holidayScheduleOk (agreed : Bool) (first last : Date) (seriousHarm : Bool) : Bool :=
  agreed || seriousHarm ||
    (decide ((⟨first.y, 5, 1⟩ : Date) ≤ first) && decide (last ≤ (⟨first.y, 10, 31⟩ : Date)) && decide (first ≤ last))

/-- The employer's window is 184 calendar days, enough for 22 working days. -/
theorem employer_window_days (y : Nat) :
    (Date.toDays ⟨y, 10, 31⟩) + 1 - Date.toDays ⟨y, 5, 1⟩ = 184 := by
  simp [Date.toDays]

/-! ## Art. 24 — justified absences -/

inductive AbsenceReason
  | marriage
  | deathFirstDegree          -- spouse not separated, parent/child or in-law in the 1st degree of the direct line
  | deathOtherRelative        -- other direct line, 2nd degree collateral, or cohabitant
  | unionOrWelfareDuty (necessaryAndUrgent : Bool)
  | exam
  | notAttributable (notImputable : Bool)
  | authorised (byEmployer : Bool)
  deriving DecidableEq, Repr

/-- Source: Portaria 212/1985 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Maximum days justified by the reason, `none`
when there is no numeric cap (a: working days; b, c: consecutive days). -/
def absenceCap : AbsenceReason → Option Nat
  | .marriage => some 11
  | .deathFirstDegree => some 5
  | .deathOtherRelative => some 2
  | _ => none

/-- Source: Portaria 212/1985 [decreto] art. 24 n.º 2 (vigor 1900-01-01). An absence of `days` (counted as `absenceCap`
says) is justified. -/
def justified (r : AbsenceReason) (days : Nat) : Bool :=
  match r with
  | .unionOrWelfareDuty ok => ok
  | .exam => true
  | .notAttributable ok => ok
  | .authorised ok => ok
  | r => match absenceCap r with
    | some c => decide (days ≤ c)
    | none => true

/-! ## Art. 25 — unpaid leave -/

/-- Source: Portaria 212/1985 [decreto] art. 25 n.º 1 (vigor 1900-01-01). An unpaid leave (or extension) may be granted:
written request by the worker, employer's discretionary consent, each period at most 12 months. -/
def unpaidLeaveOk (writtenRequest employerGrants : Bool) (periodMonths : Nat) : Bool :=
  writtenRequest && employerGrants && decide (periodMonths ≤ 12)

/-- Source: Portaria 212/1985 [decreto] art. 25 n.º 2 e n.º 4 (vigor 1900-01-01). Seniority counts the leave; the
worker keeps the post. -/
def seniorityMonths (workedMonths leaveMonths : Nat) : Nat := workedMonths + leaveMonths

/-! ## Art. 29 — exemption from working hours -/

/-- Source: Portaria 212/1985 [decreto] art. 29 (vigor 1900-01-01). Special pay for exemption from working hours:
20 % of monthly pay (`scaled` units). -/
def exemptionPay (monthly : Cents) : Int := scaled monthly 20000

/-! ## Art. 34 — Christmas allowance -/

inductive XmasSituation
  | fullYear
  | admissionYear (monthsCompleted : Nat)
  | suspensionYear (monthsServed : Nat)
  | returnYear (monthsFromReturn : Nat)
  | cessationYear (monthsServed : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 212/1985 [decreto] art. 34 n.º 1 a n.º 4 (vigor 1900-01-01). Twelfths of the Christmas allowance
due in the year. -/
def xmasTwelfths : XmasSituation → Nat
  | .fullYear => 12
  | .admissionYear k | .suspensionYear k | .returnYear k | .cessationYear k => min k 12

/-- Source: Portaria 212/1985 [decreto] art. 34 n.º 1 a n.º 4 (vigor 1900-01-01). Amount (truncated to a centavo). -/
def xmasAllowance (monthly : Cents) (s : XmasSituation) : Int := monthly * (xmasTwelfths s : Int) / 12

/-- The allowance never exceeds one monthly pay. -/
theorem xmas_le_monthly (monthly : Cents) (h : 0 ≤ monthly) (s : XmasSituation) :
    xmasAllowance monthly s ≤ monthly := by
  unfold xmasAllowance
  have hk : xmasTwelfths s ≤ 12 := by cases s <;> simp [xmasTwelfths, Nat.min_le_right]
  have : monthly * (xmasTwelfths s : Int) ≤ monthly * 12 := Int.mul_le_mul_of_nonneg_left (by omega) h
  have := Int.ediv_le_ediv (by decide : (0:Int) < 12) this
  simpa using this

/-- Source: Portaria 212/1985 [decreto] art. 34 n.º 5 (vigor 1900-01-01). Payment deadline: 15 December, or the
cessation date when the contract ends. -/
def xmasDue (year : Nat) (cessation : Option Date) : Date :=
  match cessation with
  | some c => c
  | none => ⟨year, 12, 15⟩

/-! ## Art. 35 — diuturnidades -/

/-- Source: Portaria 212/1985 [decreto] art. 35 n.º 1 (vigor 1986-11-04). Value of one diuturnidade: 1700$00. -/
def diuturnidadeValue : Centavos := 170000

/-- Source: Portaria 212/1985 [decreto] art. 35 n.º 1 e n.º 3 (vigor 1986-11-04). Diuturnidades added to effective pay:
one per 5 years of service, at most 5, only for permanent full-time staff. -/
def diuturnidades (permanent fullTime : Bool) (yearsOfService : Nat) : Centavos :=
  if permanent && fullTime then diuturnidadeValue * (min (yearsOfService / 5) 5 : Nat) else 0

/-- The cap is reached at 25 years; the maximum is 8500$00. -/
theorem diuturnidades_cap (y : Nat) : diuturnidades true true y ≤ 850000 ∧
    (25 ≤ y → diuturnidades true true y = 850000) := by
  unfold diuturnidades diuturnidadeValue
  constructor
  · have : min (y / 5) 5 ≤ 5 := Nat.min_le_right _ _
    generalize min (y / 5) 5 = k at *
    simp only [Bool.and_self, if_true]
    show (170000 : Int) * (k : Int) ≤ 850000
    omega
  · intro h
    have : min (y / 5) 5 = 5 := by omega
    simp [this]

/-! ## Art. 37 — abono para falhas -/

/-- Source: Portaria 212/1985 [decreto] art. 37 n.º 1 (vigor 1986-11-09). Monthly cash-shortage allowance: 1500$00. -/
def abonoFalhas : Centavos := 150000

/-- Source: Portaria 212/1985 [decreto] art. 37 n.º 2 (vigor 1986-11-09). Shares of the allowance in a month of
`monthDays` days with `substDays` of substitution, multiplied by `monthDays` (exact): (holder, substitute). The
substitute gets a share only if the substitution lasts 15 days or more. -/
def abonoShares (monthDays substDays : Nat) : Centavos × Centavos :=
  if 15 ≤ substDays ∧ substDays ≤ monthDays then
    (abonoFalhas * ((monthDays - substDays : Nat) : Int), abonoFalhas * (substDays : Int))
  else (abonoFalhas * (monthDays : Int), 0)

/-- The allowance is split, never increased: the two shares always add up to one allowance. -/
theorem abonoShares_sum (md sd : Nat) :
    (abonoShares md sd).1 + (abonoShares md sd).2 = abonoFalhas * (md : Int) := by
  unfold abonoShares
  split
  · next h =>
    simp only
    rw [← Int.mul_add]; congr 1; omega
  · simp

/-- A 14-day substitution gives the substitute nothing; 15 days gives half of a 30-day month. -/
theorem abono_threshold : (abonoShares 30 14).2 = 0 ∧ (abonoShares 30 15).2 * 2 = abonoFalhas * 30 := by decide

end Law.Acts.Portaria_212_1985.P007
