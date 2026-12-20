import Law.Common

/-!
# Código do Trabalho — working time, rest, night work, overtime and their pay; initial parental leave

## What is formalized (all text read from `data/dre.sqlite3`; `Lei 7/2009 [anexo]` unless stated)
* art. 203.º n.º 1 (8 h / 40 h), 204.º n.ºs 1–2 (adaptabilidade por IRCT: +4 h, 60 h, 50 h média em
  2 meses), 205.º n.ºs 2–3 (adaptabilidade individual: +2 h, 50 h; redução até 2 h/dia), 207.º n.º 1
  (período de referência 12 / 4 meses), 208.º n.º 2 (banco de horas por IRCT: +4 h, 60 h, 200 h/ano),
  208.º-B n.º 3 (banco de horas grupal: +2 h, 50 h, 150 h/ano), 209.º n.º 1 a) (horário concentrado),
  211.º n.º 1 (48 h média incluindo trabalho suplementar).
* art. 213.º n.º 1 (intervalo de descanso 1–2 h; máximo 5 h consecutivas, 6 h se o período > 10 h),
  214.º n.º 1 (11 h de descanso diário).
* art. 223.º n.ºs 1–2 (período nocturno: 7–11 h contendo 0–5 h; supletivo 22 h–7 h), 224.º n.º 1
  (trabalhador nocturno: ≥ 3 h nocturnas por dia), 266.º n.º 1 (acréscimo de 25 %).
* art. 228.º n.ºs 1–3 (limites de trabalho suplementar: 175 / 150 / tempo parcial 80 ou proporcional;
  2 h por dia útil; 200 por IRCT; 130 por acordo do tempo parcial).
* art. 268.º n.ºs 1–2 (vigor 2023-05-01) (acréscimos 25 % / 37,5 % / 50 % até 100 h anuais;
  50 % / 75 % / 100 % acima), 271.º (retribuição horária (Rm × 12):(52 × n)), 265.º n.º 1 (isenção).
* art. 40.º n.ºs 1, 3, 4–5, 6–9 (licença parental inicial 120/150 + 30 + gémeos + internamento),
  41.º n.ºs 1–2 (30 dias antes do parto; 42 dias obrigatórios), 42.º n.º 3 (mínimo de 30 dias para o
  pai), 43.º n.º 1 (28 dias do pai em períodos ≥ 7 dias nos 42 dias seguintes ao nascimento).
* `DL 91/2009 [corpo]` art. 30.º n.ºs 1–2 (vigor 2023-07-06): percentagens do subsídio parental
  inicial (100 / 80 / 100 / 83 / 90 %; 50 % em cumulação com tempo parcial).

Units: time in **minutes** (ℕ); weeks as lists of weekly minutes; supplements in milli-percent
(`Law.Rate`, 1 % = 1000); money in cents. Hourly pay, RMMG etc. are parameters.

## FINDINGS
* `single_break_max_work`, `single_break_twelve_feasible`: with the single interval of art. 213.º
  n.º 1, the longest admissible working day is exactly 12 h — the 6-hour exception ("caso aquele
  período seja superior a 10 horas") matches exactly the +4 h of arts. 204.º/208.º/209.º.
  `five_hour_reading_twelve_needs_two_breaks`: without the exception (5 h blocks only) a 12 h day
  needs ≥ 2 intervals and a span ≥ 14 h.
* `twelve_hour_day_rest_iff`: a 12 h day repeated on consecutive days **with the same start time**
  respects the 11 h daily rest of art. 214.º **only** if it has exactly one interval of exactly 1 h
  (span 13 h); the 2 h interval that 213.º allows makes the rest 10 h. `five_hour_reading_violates_214`:
  under the reading without the 6 h exception, a fixed-start repeated 12 h day can never satisfy 214.º —
  so that reading makes 204.º's 12 h day unusable on consecutive days at a fixed hour; the 6 h exception
  is what makes a fixed 12 h schedule compatible with 214.º. `shifted_start_restores_214`: both
  conclusions depend on the fixed start — starting 1 h later each day restores 11 h of rest.
* `normal_day_single_break_rest`: a regular 203.º day (≤ 8 h) with one 213.º interval spans ≤ 10 h,
  so repeating it daily leaves ≥ 14 h rest (214.º automatically satisfied).
  `multi_break_breaks_214`: if several intervals are allowed (each 1–2 h; extra intervals need an
  IRCT under 213.º n.º 2), an 8 h day meeting the 213.º n.º 1 bounds (4 × 2 h blocks, 3 × 2 h
  intervals) spans 14 h, so 214.º is *not* implied by 203.º + 213.º (but 214.º n.º 2 c) may exempt
  such a fractioned day).
* `adapt205_long_weeks`, `adapt204_long_weeks`, `long_weeks_bound`: averaging arithmetic — under
  205.º (weeks in [30 h, 50 h], mean ≤ 40 h) the number of 50 h weeks is at most the number of short
  (< 40 h) weeks; under 204.º (weeks ≤ 60 h, arbitrary lower bound 0) 60 h weeks ≤ 2 × short weeks.
* `adapt204_n2_not_redundant`: the 2-month 50 h cap of 204.º n.º 2 is not implied by the 40 h mean
  over the default 4-month reference period (17 weeks: 8 × 60 h + 9 × 22 h).
* `concentrado_four_days_exact`: 40 h cannot be concentrated in fewer than 4 days of ≤ 12 h, so the
  "máximo de quatro dias" of 209.º n.º 1 a) is in fact "exactly four days" for a full-time week.
* `overtime_cap_4months`, `overtime_200_fits_6months`: with a 40 h normal mean, the 48 h mean of
  211.º limits overtime to 8 h/week; over any default 4-month reference period (≤ 123 days) that is
  < 141 h < 150 h, so the annual 228.º limit (even the 150 h one) cannot be used up inside one
  reference period, whereas 200 h fit in a 6-month one. `daily_max_overtime_violates_211`: 2 h of
  overtime on every working day (allowed by 228.º d)) cannot be sustained over a reference period.
* `night_always_iff`, `night_some_iff`, `night_period_bounds`: across all IRCT choices allowed by
  223.º n.º 1, exactly the hours 0–5 are always night, and night can never extend beyond 18 h–11 h.
* `nightWorker_iff`: with the default period (22–7 h), a single shift of length ≥ 3 h and < 18 h starting at
  minute `t` makes a "trabalhador nocturno" (224.º n.º 1) iff it starts at or before 04:00 or ends at
  or after 01:00 of the next day; e.g. an 8 h shift qualifies iff it starts ≤ 04:00 or ≥ 17:00
  (`nightWorker8_iff`). `compound_minus_additive`: if the 25 % night and the overtime supplements are
  compounded rather than added, the worker gets exactly `n·o` more (9,375 % for 25 % × 37,5 %;
  pure algebra `(1+n)(1+o) = 1+n+o+no`, neither act says how the supplements combine).
* `pt_limit_le_ft`, `pt_prop_binds_iff`, `pt_agreement_130_below_default`: the part-time limit of
  228.º c) never exceeds the full-time one; the proportional branch beats 80 h iff the time ratio is
  above 80/L; and n.º 3's "aumentado ... até 130 horas" by agreement is *below* the default limit for
  part-timers above 74,3 % (small firm) / 86,7 % (large firm) of full time — read literally as a
  cap it would reduce their limit; only the reading `max(default, agreed)` is coherent.
* `suppW_mono_len`, `suppW_mono_cum`, `suppW_bounds`, `suppW_append`, `suppW_superadditive`:
  268.º supplements (proportional reading, per minute) are monotone in hours and in annual
  cumulative; between 25 % and 75 % on working days; **splitting overtime across days never raises
  the premium** (each new day restarts at the 25 %/50 % first-hour rate) — superadditivity; strictly
  lower when the merged day passes its first hour (`split_strict_example`), equal when it does not
  (`split_equal_example`).
* `annual_marginal_mono`, `annual_marginal_lipschitz`, `whole_reading_cliff`: under the marginal
  reading of the 100 h threshold the annual premium is monotone and changes by at most 100 % of an
  hour's pay per hour; under the "whole" reading (all hours at the higher rate once the year passes
  100 h) one extra minute after 100 one-hour days raises the premium by 25 hours' pay.
* `round_reading_cliff`, `round_ge_prop`: under the "fração = hora inteira" reading one minute past a
  full hour adds 37,5 % of an hour; the proportional reading never pays more.
* `hourly271_overstates`: (Rm × 12):(52 × n) is 365/364 of the calendar-exact hourly value (52 weeks
  = 364 days), strictly larger for any positive pay; `hourly271_antitone`: decreasing in `n`.
* `isencao_a_ge_b_iff`: the 265.º floor "1 h suplementar por dia" exceeds "2 h por semana" iff the
  worker has ≥ 3 working days a week (with 268.º day-1 rates: 125 % vs 125 % + 137,5 %).
* `bonus_fits_total`, `bonus_fits_base_iff`: the 30-day sharing bonus of 40.º n.º 3 can always be
  earned within the extended total even after 30 pre-birth days (41.º n.º 1), but within the 120-day
  base only if the mother used ≤ 18 days before birth.
* `opt150_cost_neutral`, `shared180_pays_less`, `total_ranking`: with DL 91/2009 art. 30.º (and
  art. 32.º: extra days at 100 %), 150 days at 80 % pay exactly as much as 120 at 100 %; the shared
  180-day option at 83 % pays **less in total** (149,4 day-equivalents) than the shared 150-day option
  at 100 % (150), for any number of extra days — a longer leave with a smaller total; only the
  father-60-days variant (90 %) beats it. `shared180_less_iff_floor`: with the art. 38.º minimum
  (80 % of IAS/30) this inversion holds iff 30 × daily reference remuneration > 96 % of the IAS; below
  that the floor restores the "longer pays more" order.
* `partTime_preserves_total`: CT 40.º n.º 5 a) (half-days count as half) and DL 91/2009 art. 30.º
  n.º 2 (50 %) are mutually consistent: part-time cumulation stretches the calendar to `2·total − 120`
  days and leaves the total subsidy unchanged.
* `father_floor_excess`: the 30-day minimum of 42.º n.º 3 can make total leave exceed the 40.º total
  by up to 30 days (exactly `30 − remaining` when fewer than 30 days remain).
* `father43_periods_le4`, `father43_feasible`: the 28 days of 43.º n.º 1 fit in the 42-day window and
  can be split into at most 4 periods.

## Left out
* Group regimes (206.º, 208.º-B quorum percentages), reference-period list of 207.º n.º 2, isenção
  modalities (218.º–219.º) beyond the 265.º floor, shift organisation (221.º), holidays (234.º, 269.º),
  compensatory rest (229.º), weekly rest (232.º–233.º: only qualitative / one-day rules), banco de
  horas compensation modes, adoption (44.º), 43.º n.ºs 2 and 4 (extra father days).
* 208.º-A (banco de horas individual) is revoked in the DB and is not used.
* Which hours count as overtime (226.º exclusions) — overtime minutes are an input.
* Rounding of money: all amounts are exact rationals represented by scaled naturals.
-/

namespace Law.Trabalho.Tempo

/-! ## 1. Limits of the normal working period (203.º–211.º) -/

/-- Source: Lei 7/2009 [anexo] art. 203 n.º 1 (vigor 1900-01-01)
"O período normal de trabalho não pode exceder oito horas por dia e quarenta horas por semana." -/
def pntDay : Nat := 8 * 60

/-- Source: Lei 7/2009 [anexo] art. 203 n.º 1 (vigor 1900-01-01) -/
def pntWeek : Nat := 40 * 60

/-- Working-time regimes that raise the 203.º limits. -/
inductive Regime
  | base        -- art. 203 n.º 1
  | adaptIRCT   -- art. 204 n.º 1
  | adaptIndiv  -- art. 205 n.º 2
  | bancoIRCT   -- art. 208 n.º 2
  | bancoGrupal -- art. 208-B n.º 3
  | concentrado -- art. 209 n.º 1
  deriving DecidableEq, Repr

/-- Maximum daily normal period (minutes).
Source: Lei 7/2009 [anexo] art. 204 n.º 1 (vigor 1900-01-01) "pode ser aumentado até quatro horas";
art. 205 n.º 2 (vigor 1900-01-01) "até duas horas"; art. 208 n.º 2 (vigor 2012-08-01) "até quatro
horas diárias"; art. 208-B n.º 3 (vigor 2023-05-01) "até duas horas diárias"; art. 209 n.º 1
(vigor 2023-05-01) "aumento até quatro horas diárias". -/
def dayMax : Regime → Nat
  | .base => pntDay
  | .adaptIRCT => pntDay + 4 * 60
  | .adaptIndiv => pntDay + 2 * 60
  | .bancoIRCT => pntDay + 4 * 60
  | .bancoGrupal => pntDay + 2 * 60
  | .concentrado => pntDay + 4 * 60

/-- Maximum weekly normal period (minutes).
Source: Lei 7/2009 [anexo] art. 204 n.º 1 (vigor 1900-01-01) "sessenta horas"; art. 205 n.º 2
"cinquenta horas"; art. 208 n.º 2 (vigor 2012-08-01) "sessenta horas semanais"; art. 208-B n.º 3
(vigor 2023-05-01) "50 horas semanais"; art. 209 n.º 1 a) keeps the weekly period.
Modelling note: `.concentrado` models only 209.º n.º 1 a). Under 209.º n.º 1 b) the weekly period need
only be respected "em média, num período de referência de 45 dias", so a calendar week of a
3-on/2-off cycle can contain 5 days of 12 h (60 h); `weekMax .concentrado` does not cover that. -/
def weekMax : Regime → Nat
  | .base => pntWeek
  | .adaptIRCT => 60 * 60
  | .adaptIndiv => 50 * 60
  | .bancoIRCT => 60 * 60
  | .bancoGrupal => 50 * 60
  | .concentrado => pntWeek

/-- Annual cap of the banco de horas accrual (hours).
Source: Lei 7/2009 [anexo] art. 208 n.º 2 (vigor 2012-08-01) "tendo o acréscimo por limite duzentas
horas por ano"; art. 208-B n.º 3 (vigor 2023-05-01) "o limite de 150 horas por ano". -/
def bancoAnnual : Regime → Option Nat
  | .bancoIRCT => some 200
  | .bancoGrupal => some 150
  | _ => none

/-- Source: Lei 7/2009 [anexo] art. 204 n.º 2 (vigor 1900-01-01)
"não pode exceder cinquenta horas em média num período de dois meses". -/
def adapt204Mean2m : Nat := 50 * 60

/-- Source: Lei 7/2009 [anexo] art. 211 n.º 1 (vigor 2023-05-01)
"a duração média do trabalho semanal, incluindo trabalho suplementar, não pode ser superior a quarenta
e oito horas". -/
def mean211 : Nat := 48 * 60

/-- Every regime only *raises* the 203.º limits, and the daily increase is 2 h or 4 h. -/
theorem regime_raises (r : Regime) :
    pntDay ≤ dayMax r ∧ pntWeek ≤ weekMax r ∧ dayMax r ≤ 12 * 60 ∧ weekMax r ≤ 60 * 60 := by
  cases r <;> decide

/-- In every averaging/bank regime the weekly ceiling equals exactly 5 maximal days
(5 × 10 h = 50 h in the 2-hour regimes, 5 × 12 h = 60 h in the 4-hour ones): neither cap is slack
for a 5-day week, and a 6th working day can only be added below the daily maximum. -/
theorem weekMax_vs_five_days (r : Regime) (h : r ≠ .base ∧ r ≠ .concentrado) :
    weekMax r = 5 * dayMax r := by
  cases r <;> simp_all [weekMax, dayMax, pntDay]

/-- 209.º n.º 1 a): a 40 h week concentrated "no máximo de quatro dias" of ≤ 12 h needs exactly
four days: three are never enough. -/
theorem concentrado_four_days_exact :
    (∀ days : Nat, days * dayMax .concentrado ≥ pntWeek → days ≥ 4) ∧
    4 * dayMax .concentrado ≥ pntWeek := by
  refine ⟨fun d h => ?_, by decide⟩
  simp [dayMax, pntDay, pntWeek] at h; omega

/-! ### Averaging (204.º, 205.º) -/

/-- Sum of a list of weekly minutes. -/
def total : List Nat → Nat
  | [] => 0
  | w :: ws => w + total ws

/-- Number of weeks with at least `t` minutes. -/
def countGe (t : Nat) : List Nat → Nat
  | [] => 0
  | w :: ws => (if t ≤ w then 1 else 0) + countGe t ws

/-- Number of weeks with less than `t` minutes. -/
def countLt (t : Nat) : List Nat → Nat
  | [] => 0
  | w :: ws => (if w < t then 1 else 0) + countLt t ws

theorem long_weeks_aux (avg lo δ : Nat) (l : List Nat) (hlo : ∀ w ∈ l, lo ≤ w) :
    δ * countGe (avg + δ) l + avg * l.length ≤ total l + (avg - lo) * countLt avg l := by
  induction l with
  | nil => simp [countGe, countLt, total]
  | cons w ws ih =>
    have hw := hlo w (by simp)
    have ih := ih (fun x hx => hlo x (by simp [hx]))
    simp only [countGe, countLt, total, List.length_cons, Nat.mul_add]
    split <;> split <;> simp <;> omega

/-- Averaging law: if every week has at least `lo` minutes and the mean is at most `avg`, then each
week of `avg + δ` or more must be paid for by short weeks:
`δ · #(long) ≤ (avg − lo) · #(short)`. -/
theorem long_weeks_bound (avg lo δ : Nat) (l : List Nat) (hlo : ∀ w ∈ l, lo ≤ w)
    (hmean : total l ≤ avg * l.length) :
    δ * countGe (avg + δ) l ≤ (avg - lo) * countLt avg l := by
  have := long_weeks_aux avg lo δ l hlo; omega

/-- Art. 205.º n.ºs 2–3 (vigor 1900-01-01): weeks between 30 h (5 days reduced by 2 h) and 50 h, mean
≤ 40 h: the number of 50 h weeks never exceeds the number of weeks below 40 h.
Modelling note: the 30 h floor assumes a 5-day week reduced by the "até duas horas diárias" of
n.º 3; n.º 3 also allows the reduction "em dias ou meios dias" by agreement, which removes the floor
(then `long_weeks_bound` with `lo = 0` only gives 50 h weeks ≤ 4 × short weeks). -/
theorem adapt205_long_weeks (l : List Nat) (hlo : ∀ w ∈ l, 30 * 60 ≤ w)
    (hmean : total l ≤ pntWeek * l.length) :
    countGe (50 * 60) l ≤ countLt pntWeek l := by
  have := long_weeks_bound (40 * 60) (30 * 60) (10 * 60) l hlo (by simpa [pntWeek] using hmean)
  simp [pntWeek] at *; omega

/-- Art. 204.º n.º 1: weeks of 60 h with mean ≤ 40 h: at most twice as many 60 h weeks as short
weeks, even when short weeks may be empty. -/
theorem adapt204_long_weeks (l : List Nat) (hmean : total l ≤ pntWeek * l.length) :
    countGe (60 * 60) l ≤ 2 * countLt pntWeek l := by
  have := long_weeks_bound (40 * 60) 0 (20 * 60) l (fun _ _ => Nat.zero_le _)
    (by simpa [pntWeek] using hmean)
  simp [pntWeek] at *; omega

/-- A 17-week (≈ 4 months, the default reference period of 207.º n.º 1) adaptability plan:
8 weeks at 60 h, then 9 weeks at 22 h. -/
def plan17 : List Nat := List.replicate 8 (60 * 60) ++ List.replicate 9 (22 * 60)

/-- 204.º n.º 2 is not redundant: `plan17` respects 204.º n.º 1 (≤ 60 h each) and the 40 h mean over
the reference period, yet its first 2 months (8 or 9 weeks) average more than 50 h. -/
theorem adapt204_n2_not_redundant :
    (∀ w ∈ plan17, w ≤ weekMax .adaptIRCT) ∧ total plan17 ≤ pntWeek * plan17.length ∧
    total (plan17.take 8) > adapt204Mean2m * 8 ∧ total (plan17.take 9) > adapt204Mean2m * 9 := by
  decide

/-! ### Art. 211.º: 48 h mean including overtime -/

/-- With normal work at a 40 h mean over `D` days (normal·7 ≥ 40 h·D), art. 211.º n.º 1 leaves at
most 8 h of overtime per 7 days. Over a default 4-month reference period (at most 123 days) that is
< 141 h, so neither the 150 h nor the 175 h annual limit of 228.º can be exhausted within it. -/
theorem overtime_cap_4months (D normal ot : Nat) (hD : D ≤ 123)
    (hnorm : normal * 7 ≥ pntWeek * D) (h211 : (normal + ot) * 7 ≤ mean211 * D) :
    ot < 141 * 60 ∧ ot < 150 * 60 := by
  simp [pntWeek, mean211] at *; omega

/-- 211.º is a binding constraint for 228.º only over short periods: in a 6-month reference period
(≥ 181 days) any worker at or below the 40 h mean can add the full IRCT maximum of 200 h
(228.º n.º 2) without breaching the 48 h mean. -/
theorem overtime_200_fits_6months (D normal : Nat) (hD : 181 ≤ D)
    (hnorm : normal * 7 ≤ pntWeek * D) : (normal + 200 * 60) * 7 ≤ mean211 * D := by
  simp [pntWeek, mean211] at *; omega

/-! ## 2. Rest interval (213.º) and daily rest (214.º) -/

/-- A working day: a first block of work, then a list of (interval, block) pairs, in minutes. -/
structure DaySched where
  first : Nat
  rest : List (Nat × Nat)
  deriving DecidableEq, Repr

def workOf : List (Nat × Nat) → Nat
  | [] => 0
  | (_, b) :: r => b + workOf r

def spanOf : List (Nat × Nat) → Nat
  | [] => 0
  | (g, b) :: r => g + b + spanOf r

/-- Minutes worked. -/
def DaySched.work (s : DaySched) : Nat := s.first + workOf s.rest
/-- Minutes from start of the first block to end of the last. -/
def DaySched.span (s : DaySched) : Nat := s.first + spanOf s.rest
/-- Number of rest intervals. -/
def DaySched.nBreaks (s : DaySched) : Nat := s.rest.length

/-- All blocks are at most `B` minutes. -/
abbrev DaySched.blocksLe (s : DaySched) (B : Nat) : Prop :=
  s.first ≤ B ∧ s.rest.all (fun p => p.2 ≤ B) = true
/-- Every interval lasts between 1 and 2 hours. -/
abbrev DaySched.breaksOk (s : DaySched) : Prop :=
  s.rest.all (fun p => 60 ≤ p.1 && p.1 ≤ 120) = true

/-- Maximum consecutive work.
Source: Lei 7/2009 [anexo] art. 213 n.º 1 (vigor 2012-08-01) "intervalo de descanso, de duração não
inferior a uma hora nem superior a duas, de modo a que o trabalhador não preste mais de cinco horas de
trabalho consecutivo, ou seis horas de trabalho consecutivo caso aquele período seja superior a 10
horas". -/
def maxConsec (work : Nat) : Nat := if work > 10 * 60 then 6 * 60 else 5 * 60

/-- Art. 213.º n.º 1 as enacted (with the 6-hour exception). -/
abbrev ok213 (s : DaySched) : Prop := s.blocksLe (maxConsec s.work) ∧ s.breaksOk
/-- Alternative reading without the exception: 5 h blocks always. -/
abbrev ok213five (s : DaySched) : Prop := s.blocksLe (5 * 60) ∧ s.breaksOk

/-- Rest between two consecutive days with the same start time (art. 214.º n.º 1 applied to a
schedule repeated daily). Modelling choice: the start time is fixed. If the next day starts `d`
minutes later the rest is `24 h + d − span` (`restShifted`), so the 214.º conclusions below are about
fixed-start schedules only. -/
def repeatedRest (s : DaySched) : Nat := 24 * 60 - s.span

/-- Source: Lei 7/2009 [anexo] art. 214 n.º 1 (vigor 1900-01-01)
"pelo menos, onze horas seguidas entre dois períodos diários de trabalho consecutivos". -/
def dailyRest : Nat := 11 * 60

theorem workOf_le (B : Nat) (r : List (Nat × Nat)) (h : ∀ p ∈ r, p.2 ≤ B) :
    workOf r ≤ B * r.length := by
  induction r with
  | nil => simp [workOf]
  | cons p r ih =>
    obtain ⟨g, b⟩ := p
    have hb := h (g, b) (by simp)
    have := ih (fun q hq => h q (by simp [hq]))
    simp only [workOf, List.length_cons, Nat.mul_add] at *; omega

theorem spanOf_bounds (r : List (Nat × Nat)) (h : ∀ p ∈ r, 60 ≤ p.1 ∧ p.1 ≤ 120) :
    workOf r + 60 * r.length ≤ spanOf r ∧ spanOf r ≤ workOf r + 120 * r.length := by
  induction r with
  | nil => simp [workOf, spanOf]
  | cons p r ih =>
    obtain ⟨g, b⟩ := p
    have hg := h (g, b) (by simp)
    have := ih (fun q hq => h q (by simp [hq]))
    simp only [workOf, spanOf, List.length_cons, Nat.mul_add] at *; omega

/-- With blocks ≤ `B`, the work is at most `B × (intervals + 1)`. -/
theorem work_le_blocks (B : Nat) (s : DaySched) (h : s.blocksLe B) :
    s.work ≤ B * (s.nBreaks + 1) := by
  have := workOf_le B s.rest (by simpa using h.2)
  have := h.1
  simp only [DaySched.work, DaySched.nBreaks, Nat.mul_add, Nat.mul_one] at *; omega

/-- With 1–2 h intervals the span is the work plus between 1 h and 2 h per interval. -/
theorem span_bounds (s : DaySched) (h : s.breaksOk) :
    s.work + 60 * s.nBreaks ≤ s.span ∧ s.span ≤ s.work + 120 * s.nBreaks := by
  have := spanOf_bounds s.rest (by simpa [DaySched.breaksOk] using h)
  simp only [DaySched.work, DaySched.span, DaySched.nBreaks] at *; omega

/-- With the single interval of 213.º n.º 1, no admissible day exceeds 12 h. -/
theorem single_break_max_work (s : DaySched) (h : ok213 s) (h1 : s.nBreaks ≤ 1) :
    s.work ≤ 12 * 60 := by
  have := work_le_blocks (maxConsec s.work) s h.1
  unfold maxConsec at this
  split at this <;> simp at * <;> omega

/-- … and 12 h (= 8 h + the 4 h of 204.º/208.º/209.º) is reachable: 6 h + 1 h + 6 h. -/
theorem single_break_twelve_feasible :
    ∃ s : DaySched, ok213 s ∧ s.nBreaks = 1 ∧ s.work = dayMax .adaptIRCT := by
  exact ⟨⟨360, [(60, 360)]⟩, by decide, rfl, rfl⟩

/-- Without the 6-hour exception a 12 h day needs at least two intervals and spans ≥ 14 h. -/
theorem five_hour_reading_twelve_needs_two_breaks (s : DaySched) (h : ok213five s)
    (hw : s.work = 12 * 60) : 2 ≤ s.nBreaks ∧ 14 * 60 ≤ s.span := by
  have h1 := work_le_blocks (5 * 60) s h.1
  have h2 := span_bounds s h.2
  constructor <;> omega

/-- Hence under that reading a 12 h day repeated on consecutive days always breaks 214.º. -/
theorem five_hour_reading_violates_214 (s : DaySched) (h : ok213five s)
    (hw : s.work = 12 * 60) : repeatedRest s < dailyRest := by
  have := five_hour_reading_twelve_needs_two_breaks s h hw
  simp [repeatedRest, dailyRest]; omega

/-- Under the enacted 213.º, a 12 h day repeated daily respects 214.º iff it has exactly one
interval of exactly one hour (span 13 h, rest 11 h). -/
theorem twelve_hour_day_rest_iff (s : DaySched) (h : ok213 s) (hw : s.work = 12 * 60) :
    dailyRest ≤ repeatedRest s ↔ s.span = 13 * 60 := by
  have h1 := work_le_blocks (maxConsec s.work) s h.1
  have h2 := span_bounds s h.2
  simp [maxConsec, hw, repeatedRest, dailyRest] at *
  omega

theorem twelve_hour_day_rest_breaks (s : DaySched) (h : ok213 s) (hw : s.work = 12 * 60)
    (hr : dailyRest ≤ repeatedRest s) : s.nBreaks = 1 := by
  have h1 := work_le_blocks (maxConsec s.work) s h.1
  have h2 := span_bounds s h.2
  have h3 := (twelve_hour_day_rest_iff s h hw).1 hr
  simp [maxConsec, hw] at *
  omega

/-- A 12 h day with a 2 h interval (allowed by 213.º) leaves only 10 h rest when repeated. -/
theorem twelve_with_two_hour_break :
    ok213 ⟨360, [(120, 360)]⟩ ∧ repeatedRest ⟨360, [(120, 360)]⟩ = 10 * 60 := by
  exact ⟨by decide, rfl⟩

/-- Rest when the next day starts `d` minutes later than the previous one. -/
def restShifted (s : DaySched) (d : Nat) : Nat := 24 * 60 + d - s.span

/-- The fixed-start assumption matters: the 12 h day with a 2 h interval (and the 5-hour-reading
12 h day 4 h + 1 h + 4 h + 1 h + 4 h) respects 214.º on consecutive days if each day starts 1 h later
than the previous one (possible for a run of a few days, e.g. a 5-day week). -/
theorem shifted_start_restores_214 :
    dailyRest ≤ restShifted ⟨360, [(120, 360)]⟩ 60 ∧
    ok213five ⟨240, [(60, 240), (60, 240)]⟩ ∧ dailyRest ≤ restShifted ⟨240, [(60, 240), (60, 240)]⟩ 60 := by
  decide

/-- A 203.º day (≤ 8 h) with one interval spans ≤ 10 h: repeated daily, it leaves ≥ 14 h of rest,
so 214.º is automatically satisfied. -/
theorem normal_day_single_break_rest (s : DaySched) (h : s.breaksOk) (hw : s.work ≤ pntDay)
    (h1 : s.nBreaks ≤ 1) : 14 * 60 ≤ repeatedRest s ∧ dailyRest ≤ repeatedRest s := by
  have := span_bounds s h
  simp [repeatedRest, dailyRest, pntDay] at *; omega

/-- With several intervals allowed, 203.º + 213.º do not imply 214.º: 4 × 2 h of work with three
2 h intervals is an 8 h day satisfying the 213.º n.º 1 bounds and spanning 14 h (only 10 h of rest if
repeated). Caveat: 213.º n.º 1 speaks of "um intervalo"; further intervals come from IRCT
(213.º n.º 2 "outros intervalos de descanso"), and a day "fraccionado ao longo do dia" may be exempt
from 214.º n.º 1 under 214.º n.º 2 c). -/
theorem multi_break_breaks_214 :
    let s : DaySched := ⟨120, [(120, 120), (120, 120), (120, 120)]⟩
    ok213 s ∧ s.work = pntDay ∧ repeatedRest s < dailyRest := by
  exact ⟨by decide, rfl, by decide⟩

/-! ## 3. Night work (223.º, 224.º, 266.º) -/

/-- A night period `[s, e)` in minutes relative to midnight (`s ≤ 0` may start the evening before). -/
structure NightPeriod where
  s : Int
  e : Int
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 223 n.º 1 (vigor 1900-01-01)
"período que tenha a duração mínima de sete horas e máxima de onze horas, compreendendo o intervalo
entre as 0 e as 5 horas". -/
def NightPeriod.valid (p : NightPeriod) : Prop :=
  p.s ≤ 0 ∧ 300 ≤ p.e ∧ 420 ≤ p.e - p.s ∧ p.e - p.s ≤ 660

/-- Source: Lei 7/2009 [anexo] art. 223 n.º 2 (vigor 1900-01-01)
"na falta daquela determinação, o compreendido entre as 22 horas de um dia e as 7 horas do dia
seguinte". -/
def defaultNight : NightPeriod := ⟨-120, 420⟩

theorem defaultNight_valid : defaultNight.valid := by
  simp [NightPeriod.valid, defaultNight]

/-- Every admissible night period lies within 18 h – 11 h. -/
theorem night_period_bounds (p : NightPeriod) (h : p.valid) : -360 ≤ p.s ∧ p.e ≤ 660 := by
  simp [NightPeriod.valid] at h; omega

/-- The instants that are night under *every* admissible IRCT choice are exactly 0 h – 5 h. -/
theorem night_always_iff (t : Int) :
    (∀ p : NightPeriod, p.valid → p.s ≤ t ∧ t < p.e) ↔ (0 ≤ t ∧ t < 300) := by
  constructor
  · intro h
    have h1 := h ⟨0, 420⟩ (by simp [NightPeriod.valid])
    have h2 := h ⟨-360, 300⟩ (by simp [NightPeriod.valid])
    simp at h1 h2; omega
  · intro ht p hp; simp [NightPeriod.valid] at hp; omega

/-- The instants that are night under *some* admissible choice are exactly 18 h – 11 h. -/
theorem night_some_iff (t : Int) :
    (∃ p : NightPeriod, p.valid ∧ p.s ≤ t ∧ t < p.e) ↔ (-360 ≤ t ∧ t < 660) := by
  constructor
  · rintro ⟨p, hp, h1, h2⟩; simp [NightPeriod.valid] at hp; omega
  · intro ht
    by_cases h : t < 0
    · exact ⟨⟨-360, 300⟩, by simp [NightPeriod.valid], by simp; omega, by simp; omega⟩
    · exact ⟨⟨0, 660⟩, by simp [NightPeriod.valid], by simp; omega, by simp; omega⟩

/-- Overlap of `[a, b)` with `[c, d)`, ℕ minutes. -/
def overlap (a b c d : Nat) : Nat := min b d - max a c

/-- Night minutes of a shift starting at minute `t ∈ [0, 1440)` of day 1 and lasting `L` minutes, with
the default period: copies `[0, 7 h)` of day 1 and `[22 h, 31 h)` (day 1 22 h to day 2 7 h). -/
def nightMinutes (L t : Nat) : Nat := overlap t (t + L) 0 420 + overlap t (t + L) 1320 1860

/-- Source: Lei 7/2009 [anexo] art. 224 n.º 1 (vigor 1900-01-01)
"Considera-se trabalhador nocturno o que presta, pelo menos, três horas de trabalho normal nocturno em
cada dia". Only this first criterion is modelled, for a single shift under the default 223.º n.º 2
period; the alternatives of the same number ("parte do seu tempo de trabalho anual correspondente a
três horas por dia, ou outra definida por instrumento de regulamentação colectiva") are left out. -/
def nightWorker (L t : Nat) : Bool := decide (180 ≤ nightMinutes L t)

/-- A shift of at least 3 h and less than 18 h starting at `t` qualifies its worker as nocturnal iff it starts by 04:00 or
ends at or after 01:00 of the following day (`t + L ≥ 1500`). -/
theorem nightWorker_iff (L t : Nat) (hL : 180 ≤ L) (hL' : L < 1080) (ht : t < 1440) :
    nightWorker L t = true ↔ (t ≤ 240 ∨ 1500 ≤ t + L) := by
  simp only [nightWorker, nightMinutes, overlap, decide_eq_true_eq, Nat.max_def, Nat.min_def]
  repeat' split
  all_goals omega

/-- For the standard 8 h shift: nocturnal iff it starts at or before 04:00 or at or after 17:00. -/
theorem nightWorker8_iff (t : Nat) (ht : t < 1440) :
    nightWorker 480 t = true ↔ (t ≤ 4 * 60 ∨ 17 * 60 ≤ t) := by
  rw [nightWorker_iff 480 t (by decide) (by decide) ht]; omega

/-- Source: Lei 7/2009 [anexo] art. 266 n.º 1 (vigor 1900-01-01)
"O trabalho nocturno é pago com acréscimo de 25 %". -/
def nightSupp : Nat := 25000

/-- Night overtime: additive (`1 + n + o`) vs compounding (`(1+n)(1+o)`) accumulation of the 266.º and
268.º supplements (milli-percent, ×10⁵ for the product). Compounding always exceeds additive by exactly
`n·o`; for 25 % × 37,5 % that is 9,375 % of the hourly pay. -/
def additivePay (n o : Nat) : Nat := (100000 + n + o) * 100000
def compoundPay (n o : Nat) : Nat := (100000 + n) * (100000 + o)

theorem compound_minus_additive (n o : Nat) : compoundPay n o = additivePay n o + n * o := by
  simp only [compoundPay, additivePay, Nat.add_mul, Nat.mul_add]; omega

/-- (This is just `(1+n)(1+o) = 1+n+o+no`.) Instance with the statutory rates: 266.º 25 % and the
268.º subsequent-hour 37,5 %: compounding pays 9,375 % of the hourly pay more. -/
theorem compound_minus_additive_statutory :
    compoundPay nightSupp 37500 = additivePay nightSupp 37500 + 9375 * 100000 := by
  decide

/-! ## 4. Overtime limits (228.º) -/

inductive Size | micro | pequena | media | grande
  deriving DecidableEq, Repr

/-- Annual overtime limit (hours).
Source: Lei 7/2009 [anexo] art. 228 n.º 1 a)–b) (vigor 1900-01-01)
"a) No caso de microempresa ou pequena empresa, cento e setenta e cinco horas por ano; b) No caso de
média ou grande empresa, cento e cinquenta horas por ano". -/
def annualLimit : Size → Nat
  | .micro | .pequena => 175
  | .media | .grande => 150

/-- Source: Lei 7/2009 [anexo] art. 228 n.º 2 (vigor 1900-01-01) "pode ser aumentado até duzentas
horas por ano, por instrumento de regulamentação colectiva de trabalho". -/
def annualLimitIRCT : Nat := 200

/-- Part-time annual limit, scaled by `ft` (the full-time weekly period) to stay in ℕ:
`max(80, L × pt/ft) × ft`.
Source: Lei 7/2009 [anexo] art. 228 n.º 1 c) (vigor 1900-01-01) "oitenta horas por ano ou o número
de horas correspondente à proporção entre o respectivo período normal de trabalho e o de trabalhador
a tempo completo em situação comparável, quando superior". -/
def ptLimitScaled (L pt ft : Nat) : Nat := max (80 * ft) (L * pt)

/-- Source: Lei 7/2009 [anexo] art. 228 n.º 3 (vigor 1900-01-01) "pode ser aumentado, mediante acordo
escrito …, até cento e trinta horas por ano". -/
def ptAgreed : Nat := 130

/-- Daily overtime limit on a working day (minutes).
Source: Lei 7/2009 [anexo] art. 228 n.º 1 d) (vigor 1900-01-01) "Em dia normal de trabalho, duas
horas"; e) rest day: the daily normal period; f) half rest day: half of it. -/
def dailyOTLimit (restDay halfRest : Bool) (pnd : Nat) : Nat :=
  if restDay then pnd else if halfRest then pnd / 2 else 2 * 60

/-- 2 h of overtime on each of 5 working days (228.º n.º 1 d)) on top of an 8 h day gives 50 h,
above the 48 h mean of 211.º: the daily maximum cannot be sustained through a reference period
(for a 5-day, 40 h week; this is plain arithmetic on the two limits). -/
theorem daily_max_overtime_violates_211 :
    5 * (pntDay + dailyOTLimit false false pntDay) > mean211 := by decide

/-- The part-time limit never exceeds the full-time one (with `pt ≤ ft`), for either firm size. -/
theorem pt_limit_le_ft (s : Size) (pt ft : Nat) (h : pt ≤ ft) :
    ptLimitScaled (annualLimit s) pt ft ≤ annualLimit s * ft := by
  have : annualLimit s * pt ≤ annualLimit s * ft := Nat.mul_le_mul_left _ h
  cases s <;> simp [ptLimitScaled, annualLimit] at * <;> omega

/-- The proportional branch beats the 80 h floor iff `pt/ft > 80/L`
(i.e. > 45,7 % for micro/small, > 53,3 % for medium/large firms). -/
theorem pt_prop_binds_iff (L pt ft : Nat) :
    ptLimitScaled L pt ft > 80 * ft ↔ L * pt > 80 * ft := by
  simp [ptLimitScaled]; omega

/-- 228.º n.º 3's agreed "increase up to 130 h" lies *below* the default limit exactly when
`L·pt > 130·ft`: for small firms above 26/35 ≈ 74,3 % of full time, for large above 13/15 ≈ 86,7 %. -/
theorem pt_agreement_130_below_default (L pt ft : Nat) :
    ptAgreed * ft < ptLimitScaled L pt ft ↔ ptAgreed * ft < L * pt ∨ ptAgreed < 80 := by
  simp [ptLimitScaled, ptAgreed]; omega

/-- Concrete case: a 35 h part-timer (full time 40 h) in a micro firm has a default limit of
153,125 h, above the 130 h that n.º 3 lets an agreement "increase" it to. -/
theorem pt_agreement_example :
    ptLimitScaled (annualLimit .micro) 35 40 = 6125 ∧ ptAgreed * 40 < 6125 := by decide

/-! ## 5. Overtime pay (268.º) and hourly pay (271.º) -/

/-- Source: Lei 7/2009 [anexo] art. 268 n.º 1 (vigor 2023-05-01) "até 100 horas anuais". -/
def annualThr : Nat := 100 * 60

/-- Supplement (milli-percent) for one overtime minute on a *working day*, given the annual cumulative
`c` (minutes of overtime already done this year) and its position `p` within that day's overtime.
Source: Lei 7/2009 [anexo] art. 268 n.º 1 a) (vigor 2023-05-01) "25 % pela primeira hora ou fração
desta e 37,5 % por hora ou fração subsequente, em dia útil"; n.º 2 a) "50 % pela primeira hora ou fração
desta e 75 % por hora ou fração subsequente, em dia útil". -/
def rateW (c p : Nat) : Nat :=
  if c < annualThr then (if p < 60 then 25000 else 37500) else (if p < 60 then 50000 else 75000)

/-- Rest day or holiday.
Source: Lei 7/2009 [anexo] art. 268 n.º 1 b) (vigor 2023-05-01) "50 % por cada hora ou fração, em dia
de descanso semanal, obrigatório ou complementar, ou em feriado"; n.º 2 b) "100 %". -/
def rateR (c : Nat) : Nat := if c < annualThr then 50000 else 100000

/-- Supplement of `m` minutes of working-day overtime starting at annual cumulative `c` and day
position `p` (proportional reading of "hora ou fração", marginal reading of the 100 h threshold). -/
def suppW : Nat → Nat → Nat → Nat
  | _, _, 0 => 0
  | c, p, m + 1 => rateW c p + suppW (c + 1) (p + 1) m

def suppR : Nat → Nat → Nat
  | _, 0 => 0
  | c, m + 1 => rateR c + suppR (c + 1) m

theorem rateW_mono (c c' p p' : Nat) (hc : c ≤ c') (hp : p ≤ p') : rateW c p ≤ rateW c' p' := by
  unfold rateW; split <;> split <;> split <;> split <;> omega

theorem rateW_bounds (c p : Nat) : 25000 ≤ rateW c p ∧ rateW c p ≤ 75000 := by
  unfold rateW; split <;> split <;> omega

theorem rateR_mono (c c' : Nat) (hc : c ≤ c') : rateR c ≤ rateR c' := by
  unfold rateR; split <;> split <;> omega

/-- More overtime never lowers the supplement. -/
theorem suppW_mono_len (c p m k : Nat) : suppW c p m ≤ suppW c p (m + k) := by
  induction m generalizing c p with
  | zero => simp [suppW]
  | succ m ih => rw [Nat.add_right_comm]; simp only [suppW]; have := ih (c + 1) (p + 1); omega

/-- The same overtime later in the year / later in the day never costs less. -/
theorem suppW_mono_cum (c c' p p' m : Nat) (hc : c ≤ c') (hp : p ≤ p') :
    suppW c p m ≤ suppW c' p' m := by
  induction m generalizing c c' p p' with
  | zero => simp [suppW]
  | succ m ih =>
    simp only [suppW]
    have := rateW_mono c c' p p' hc hp
    have := ih (c + 1) (c' + 1) (p + 1) (p' + 1) (by omega) (by omega); omega

theorem suppW_bounds (c p m : Nat) : 25000 * m ≤ suppW c p m ∧ suppW c p m ≤ 75000 * m := by
  induction m generalizing c p with
  | zero => simp [suppW]
  | succ m ih =>
    simp only [suppW]; have := rateW_bounds c p; have := ih (c + 1) (p + 1)
    simp only [Nat.mul_add] at *; omega

/-- Concatenation within one day. -/
theorem suppW_append (c p m k : Nat) :
    suppW c p (m + k) = suppW c p m + suppW (c + m) (p + m) k := by
  induction m generalizing c p with
  | zero => simp [suppW]
  | succ m ih =>
    rw [Nat.add_right_comm]; simp only [suppW]; rw [ih]
    simp only [Nat.add_assoc, Nat.add_comm 1 m]

/-- Splitting a day's overtime over two days never pays more: the second day restarts at the
first-hour rate. -/
theorem suppW_superadditive (c m k : Nat) :
    suppW c 0 m + suppW (c + m) 0 k ≤ suppW c 0 (m + k) := by
  rw [suppW_append]; have := suppW_mono_cum (c + m) (c + m) 0 (0 + m) k (by omega) (by omega)
  omega

/-- Strictly: two 1-hour days below 100 h cost 25 %+25 %, one 2-hour day 25 %+37,5 %. -/
theorem split_strict_example : suppW 0 0 60 + suppW 60 0 60 < suppW 0 0 120 := by decide

/-- … but not always strictly: when the day's total stays within the first hour, splitting costs
nothing (two 30-minute days = one 60-minute day, all at 25 %). -/
theorem split_equal_example : suppW 0 0 30 + suppW 30 0 30 = suppW 0 0 60 := by decide

/-- Closed forms on the four plateaus. -/
theorem suppW_plateau (c p m : Nat) :
    (c + m ≤ annualThr → 60 ≤ p → suppW c p m = 37500 * m) ∧
    (annualThr ≤ c → 60 ≤ p → suppW c p m = 75000 * m) ∧
    (c + m ≤ annualThr → p + m ≤ 60 → suppW c p m = 25000 * m) ∧
    (annualThr ≤ c → p + m ≤ 60 → suppW c p m = 50000 * m) := by
  induction m generalizing c p with
  | zero => simp [suppW]
  | succ m ih =>
    simp only [suppW, rateW, Nat.mul_add, Nat.mul_one]
    have := ih (c + 1) (p + 1)
    refine ⟨fun h1 h2 => ?_, fun h1 h2 => ?_, fun h1 h2 => ?_, fun h1 h2 => ?_⟩ <;>
      simp only [annualThr] at * <;> split <;> split <;> omega

/-- Annual premium under the marginal reading: each overtime day `(restDay, minutes)` is paid with the
cumulative annual count carried from the previous days. -/
def annualMarginal : Nat → List (Bool × Nat) → Nat
  | _, [] => 0
  | c, (r, m) :: ds => (if r then suppR c m else suppW c 0 m) + annualMarginal (c + m) ds

theorem suppR_bounds (c m : Nat) : suppR c m ≤ 100000 * m := by
  induction m generalizing c with
  | zero => simp [suppR]
  | succ m ih => simp only [suppR, rateR, Nat.mul_add]; have := ih (c + 1); split <;> omega

def minutesOf : List (Bool × Nat) → Nat
  | [] => 0
  | (_, m) :: ds => m + minutesOf ds

/-- Adding days at the end never lowers the year's premium. -/
theorem annual_marginal_mono (c : Nat) (ds es : List (Bool × Nat)) :
    annualMarginal c ds ≤ annualMarginal c (ds ++ es) := by
  induction ds generalizing c with
  | nil => simp [annualMarginal]
  | cons d ds ih => obtain ⟨r, m⟩ := d; simp only [List.cons_append, annualMarginal]; have := ih (c + m); omega

/-- … and changes it by at most 100 % of the hourly pay per added hour (no cliff). -/
theorem annual_marginal_lipschitz (c : Nat) (ds es : List (Bool × Nat)) :
    annualMarginal c (ds ++ es) ≤ annualMarginal c ds + 100000 * minutesOf es := by
  induction ds generalizing c with
  | nil =>
    simp only [List.nil_append, annualMarginal, Nat.zero_add]
    induction es generalizing c with
    | nil => simp [annualMarginal, minutesOf]
    | cons e es ih =>
      obtain ⟨r, m⟩ := e
      simp only [annualMarginal, minutesOf, Nat.mul_add]
      have := ih (c + m); have := suppR_bounds c m; have := (suppW_bounds c 0 m).2
      split <;> omega
  | cons d ds ih => obtain ⟨r, m⟩ := d; simp only [List.cons_append, annualMarginal]; have := ih (c + m); omega

/-- The "whole" reading of n.º 2: once the year's overtime exceeds 100 h, *all* of it is paid at the
higher rates (working days only, for the comparison). -/
def annualWhole (ds : List Nat) : Nat :=
  let tot := ds.foldr (· + ·) 0
  ds.foldr (fun m acc => (if tot > annualThr then suppW annualThr 0 m else suppW 0 0 m) + acc) 0

/-- Under the whole reading, one more minute after 100 one-hour overtime days raises the year's
premium by 25 hours' worth of hourly pay (from 100 × 25 % to 100 × 50 % + 50 % of a minute). -/
theorem whole_reading_cliff :
    annualWhole (List.replicate 100 60) = 25000 * 6000 ∧
    annualWhole (List.replicate 100 60 ++ [1]) = 50000 * 6000 + 50000 ∧
    annualMarginal 0 ((List.replicate 100 60 ++ [1]).map (false, ·)) = 25000 * 6000 + 50000 := by
  decide +kernel

/-- "hora ou fração" read as "each started hour counts as a full hour": minutes rounded up to hours. -/
def suppWRound (c m : Nat) : Nat := suppW c 0 ((m + 59) / 60 * 60)

theorem round_ge_prop (c m : Nat) : suppW c 0 m ≤ suppWRound c m := by
  unfold suppWRound
  have : m ≤ (m + 59) / 60 * 60 := by omega
  have := suppW_mono_len c 0 m ((m + 59) / 60 * 60 - m)
  rwa [Nat.add_sub_cancel' (by omega)] at this

/-- Cliff of the rounding reading: the 61st minute adds a whole subsequent hour (37,5 % × 60 min). -/
theorem round_reading_cliff : suppWRound 0 61 - suppWRound 0 60 = 37500 * 60 ∧
    suppW 0 0 61 - suppW 0 0 60 = 37500 := by decide +kernel

/-- Hourly pay as a fraction: numerator `Rm × 12`, denominator `52 × n` (n weekly hours).
Source: Lei 7/2009 [anexo] art. 271 n.º 1 (vigor 1900-01-01) "(Rm x 12):(52 x n)". -/
def hourlyNum (Rm : Nat) : Nat := Rm * 12
def hourlyDen (n : Nat) : Nat := 52 * n

/-- More weekly hours, lower hourly value (cross-multiplied comparison of fractions). -/
theorem hourly271_antitone (Rm n n' : Nat) (h : n ≤ n') :
    hourlyNum Rm * hourlyDen n ≤ hourlyNum Rm * hourlyDen n' := by
  unfold hourlyNum hourlyDen; exact Nat.mul_le_mul_left _ (by omega)

/-- 52 weeks are 364 days: the formula is 365/364 of the calendar-exact `Rm·12 / (n·365/7)`,
strictly larger for positive pay and hours. -/
theorem hourly271_overstates (Rm n : Nat) (hR : 0 < Rm) (hn : 0 < n) :
    hourlyNum Rm * (365 * n) * 364 = (Rm * 12 * 7) * hourlyDen n * 365 ∧
    (Rm * 12 * 7) * hourlyDen n < hourlyNum Rm * (365 * n) := by
  unfold hourlyNum hourlyDen
  constructor
  · simp only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] <;> omega
  · have : 0 < Rm * n := Nat.mul_pos hR hn
    have e1 : Rm * 12 * 7 * (52 * n) = 4368 * (Rm * n) := by
      simp only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] <;> omega
    have e2 : Rm * 12 * (365 * n) = 4380 * (Rm * n) := by
      simp only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] <;> omega
    omega

/-- Minimum isenção pay per week (in hourly-pay units ×10⁵) under 265.º n.º 1, priced with the 268.º
day-one rates (below 100 h): a) one overtime hour per working day (`d` days, each a first hour, 125 %);
b) two overtime hours per week (one first hour 125 % and one subsequent 137,5 %).
Source: Lei 7/2009 [anexo] art. 265 n.º 1 (vigor 1900-01-01) "a) Uma hora de trabalho suplementar por
dia; b) Duas horas de trabalho suplementar por semana". -/
def isencaoA (d : Nat) : Nat := d * (100000 + 25000)
def isencaoB : Nat := (100000 + 25000) + (100000 + 37500)

theorem isencao_a_ge_b_iff (d : Nat) : isencaoB < isencaoA d ↔ 3 ≤ d := by
  simp [isencaoA, isencaoB]; omega

/-! ## 6. Initial parental leave (40.º–43.º) and its subsidy (DL 91/2009 art. 30.º) -/

/-- Source: Lei 7/2009 [anexo] art. 40 n.º 1 (vigor 2023-05-01) "licença parental inicial de 120 ou
150 dias consecutivos". -/
def baseLeave (opt150 : Bool) : Nat := if opt150 then 150 else 120

/-- Source: Lei 7/2009 [anexo] art. 40 n.º 3 (vigor 2023-05-01) "é acrescida em 30 dias, no caso de
cada um dos progenitores gozar, em exclusivo, um período de 30 dias consecutivos, ou dois períodos de
15 dias consecutivos, após o período de gozo obrigatório pela mãe". -/
def shareBonus (shared : Bool) : Nat := if shared then 30 else 0

/-- Extra days. Source: Lei 7/2009 [anexo] art. 40 n.º 6 (vigor 2023-05-01) "acrescido de 30 dias por
cada gémeo além do primeiro"; n.º 7 "acrescida do período de internamento, até ao limite máximo de 30
dias"; n.º 8 "em que o parto ocorra até às 33 semanas, inclusive, … acrescida de todo o período de
internamento"; n.º 9 "acrescida em 30 dias". -/
def extraDays (children hosp : Nat) (premature : Bool) : Nat :=
  30 * (children - 1) + (if premature then hosp + 30 else min hosp 30)

def initialLeave (opt150 shared : Bool) (children hosp : Nat) (premature : Bool) : Nat :=
  baseLeave opt150 + shareBonus shared + extraDays children hosp premature

/-- Source: Lei 7/2009 [anexo] art. 41 n.º 1 (vigor 2023-05-01) "A mãe pode gozar até 30 dias da
licença parental inicial antes do parto". -/
def maxPreBirth : Nat := 30

/-- Source: Lei 7/2009 [anexo] art. 41 n.º 2 (vigor 2023-05-01) "É obrigatório o gozo, por parte da
mãe, de 42 dias consecutivos de licença a seguir ao parto". -/
def motherMandatory : Nat := 42

/-- Days needed to earn the bonus: pre-birth days, the 42 mandatory days, then 30 exclusive days for
each parent. -/
def bonusNeeds (pre : Nat) : Nat := pre + motherMandatory + 30 + 30

/-- The bonus can always be earned inside the *extended* total, whatever option and pre-birth use. -/
theorem bonus_fits_total (opt150 : Bool) (children hosp : Nat) (premature : Bool) (pre : Nat)
    (hpre : pre ≤ maxPreBirth) : bonusNeeds pre ≤ initialLeave opt150 true children hosp premature := by
  simp [bonusNeeds, initialLeave, baseLeave, shareBonus, motherMandatory, maxPreBirth] at *
  cases opt150 <;> simp
  all_goals omega

/-- … but inside the 120-day base only if the mother used at most 18 days before birth. Under the
reading that the condition must be met before the bonus is added, the 41.º n.º 1 right and the 40.º
n.º 3 bonus conflict for the 120-day option. -/
theorem bonus_fits_base_iff (pre : Nat) : bonusNeeds pre ≤ baseLeave false ↔ pre ≤ 18 := by
  show pre + 42 + 30 + 30 ≤ 120 ↔ pre ≤ 18; omega

theorem initialLeave_bounds (o s : Bool) (ch h : Nat) (p : Bool) :
    120 ≤ initialLeave o s ch h p ∧
    (p = false → initialLeave o s ch h p ≤ 210 + 30 * (ch - 1)) := by
  simp only [initialLeave, baseLeave, shareBonus, extraDays]
  constructor
  · cases o <;> cases s <;> simp <;> omega
  · intro hp; subst hp; cases o <;> cases s <;> simp <;> omega

/-- Daily subsidy rate (milli-percent of the reference remuneration).
Source: DL 91/2009 [corpo] art. 30 n.º 1 (vigor 2023-07-06): a) 120 days "100 %"; b) 150 days "80 %";
c) 150 days with each parent ≥ 30 days "100 %"; d) 180 days, idem, "83 %"; e) 180 days with the father
≥ 60 days "90 %". -/
def subsidyPct (opt150 shared father60 : Bool) : Nat :=
  match opt150, shared with
  | false, false => 100000
  | true, false => 80000
  | false, true => 100000
  | true, true => if father60 then 90000 else 83000

/-- Source: DL 91/2009 [corpo] art. 32 (vigor 2023-07-06): extra days (twins, internment,
prematurity) "é igual a 100 % da remuneração de referência". -/
def extraPct : Nat := 100000

/-- Total subsidy in "day-equivalents × 10⁵" (multiply by the daily reference remuneration). -/
def totalPaid (o s f : Bool) (extra : Nat) : Nat :=
  (baseLeave o + shareBonus s) * subsidyPct o s f + extra * extraPct

/-- 150 days at 80 % pay exactly as much as 120 at 100 %, for any extra days. -/
theorem opt150_cost_neutral (f : Bool) (e : Nat) : totalPaid true false f e = totalPaid false false f e := by
  simp [totalPaid, baseLeave, shareBonus, subsidyPct]

/-- The shared 180-day option at 83 % pays 0,6 day-equivalents *less* than the shared 150-day option
at 100 %, for any number of extra days: a longer leave with a smaller total. -/
theorem shared180_pays_less (e : Nat) :
    totalPaid true true false e + 60000 = totalPaid false true false e := by
  simp [totalPaid, baseLeave, shareBonus, subsidyPct, extraPct]; omega

/-- Ranking of all options by total subsidy (no extras needed): 180/90 % > 150 shared > 180/83 % >
120 = 150 unshared. -/
theorem total_ranking (e : Nat) :
    totalPaid true true true e > totalPaid false true false e ∧
    totalPaid false true false e > totalPaid true true false e ∧
    totalPaid true true false e > totalPaid false false false e ∧
    totalPaid false false false e = totalPaid true false false e := by
  simp [totalPaid, baseLeave, shareBonus, subsidyPct, extraPct]
  all_goals omega

/-- Source: DL 91/2009 [corpo] art. 38 n.º 1 (vigor 2023-07-06) "não pode ser inferior a 80 % de um
30 avos do valor do IAS". Daily amount scaled by 30 × 10⁵, for daily reference remuneration `r` and
IAS `I` (cents). -/
def dailyAmt (pct r I : Nat) : Nat := max (pct * 30 * r) (80000 * I)

/-- With the art. 38.º floor, the shared 180-day option (83 %) yields less in total than the shared
150-day option (100 %) **iff** `30·r > 0,96·IAS`; for lower reference remunerations the floor reverses
the ranking. -/
theorem shared180_less_iff_floor (r I : Nat) :
    180 * dailyAmt 83000 r I < 150 * dailyAmt 100000 r I ↔ 30 * r * 100 > 96 * I := by
  simp only [dailyAmt, Nat.max_def]
  repeat' split
  all_goals omega

/-- Source: Lei 7/2009 [anexo] art. 40 n.º 5 a) (vigor 2023-05-01) "Os períodos diários de licença são
computados como meios-dias"; DL 91/2009 [corpo] art. 30 n.º 2 (vigor 2023-07-06) "o montante diário do
subsídio corresponde a 50 %". Calendar length when all days beyond 120 are taken as half-days. -/
def partTimeCalendar (total : Nat) : Nat := 120 + 2 * (total - 120)

/-- Part-time cumulation stretches the calendar but preserves the total subsidy (half-days at 50 %),
for every leave length and rate. Amounts are scaled by 2, so a full day pays `2·pct` and a 50 % day
pays `pct`: 120 full days + `(partTimeCalendar total − 120)` half-rate days = `total` full days.
(Given the half-day counting of 40.º n.º 5 a), this is a consistency check, not a surprise.) -/
theorem partTime_preserves_total (total pct : Nat) (h : 120 ≤ total) :
    120 * (2 * pct) + (partTimeCalendar total - 120) * pct = total * (2 * pct) ∧
    partTimeCalendar total = 2 * total - 120 := by
  simp only [partTimeCalendar]
  constructor
  · obtain ⟨k, rfl⟩ : ∃ k, total = 120 + k := ⟨total - 120, by omega⟩
    have e : 120 + 2 * (120 + k - 120) - 120 = 2 * k := by omega
    rw [e, Nat.add_mul, Nat.mul_assoc, Nat.mul_left_comm k 2 pct]
  · omega

/-- Source: Lei 7/2009 [anexo] art. 42 n.º 3 (vigor 2023-05-01) "Em caso de morte ou incapacidade física
ou psíquica da mãe, a licença parental inicial a gozar pelo pai tem a duração mínima de 30 dias";
n.º 1 "ou do período remanescente da licença". -/
def fatherAfterMother (total used : Nat) : Nat := max 30 (total - used)

/-- The 30-day floor can push the family's combined leave above the 40.º total, by at most 30 days. -/
theorem father_floor_excess (total used : Nat) (h : used ≤ total) :
    used + fatherAfterMother total used = max total (used + 30) ∧
    used + fatherAfterMother total used ≤ total + 30 ∧
    (total < used + fatherAfterMother total used ↔ total - used < 30) := by
  simp only [fatherAfterMother, Nat.max_def]
  refine ⟨?_, ?_, ?_⟩ <;> (repeat' split) <;> omega

def lens : List (Nat × Nat) → Nat
  | [] => 0
  | (_, l) :: r => l + lens r

/-- Father's exclusive leave plan: periods `(start, length)` in days after birth, in order.
Source: Lei 7/2009 [anexo] art. 43 n.º 1 (vigor 2023-05-01) "licença parental de 28 dias, seguidos ou em
períodos interpolados de no mínimo 7 dias, nos 42 dias seguintes ao nascimento da criança, 7 dos quais
gozados de modo consecutivo imediatamente a seguir a este". -/
def father43Ok : Nat → List (Nat × Nat) → Prop
  | pos, [] => pos ≤ 42
  | pos, (s, l) :: r => pos ≤ s ∧ 7 ≤ l ∧ father43Ok (s + l) r

def father43Valid (plan : List (Nat × Nat)) : Prop :=
  (∃ l r, plan = (0, l) :: r) ∧ father43Ok 0 plan ∧ lens plan = 28

theorem father43Ok_lens (pos : Nat) (plan : List (Nat × Nat)) (h : father43Ok pos plan) :
    7 * plan.length ≤ lens plan ∧ pos + lens plan ≤ 42 := by
  induction plan generalizing pos with
  | nil => simp [lens, father43Ok] at *; omega
  | cons p r ih =>
    obtain ⟨s, l⟩ := p
    simp only [father43Ok] at h
    have := ih (s + l) h.2.2
    simp only [lens, List.length_cons, Nat.mul_add]; omega

/-- At most four periods, and the father is on leave for 2/3 of the 42-day window. -/
theorem father43_periods_le4 (plan : List (Nat × Nat)) (h : father43Valid plan) :
    plan.length ≤ 4 := by
  have := father43Ok_lens 0 plan h.2.1; have := h.2.2; omega

theorem father43_feasible :
    father43Valid [(0, 7), (14, 7), (21, 7), (35, 7)] ∧ father43Valid [(0, 28)] := by
  refine ⟨⟨⟨7, _, rfl⟩, ?_, rfl⟩, ⟨⟨28, _, rfl⟩, ?_, rfl⟩⟩ <;> simp [father43Ok]

end Law.Trabalho.Tempo
