import Law.Common

/-!
# Código do Trabalho — lay-off, dismissal procedures for objective reasons, resolution, transfer of
# undertaking, absences, minimum-wage reductions, holiday closure, overtime record, fixed-term limits

## What is formalized (all text read from `data/dre.sqlite3`, `Lei 7/2009 [anexo]`, latest vigor)
* **Working days.** Day numbers are `Law.Date.toDays`; Monday–Friday are working days
  (`(n+2) % 7 < 5`, the same convention as `Law.Date.weekday`). `addWD n k` = the k-th working
  day after day `n`; a holiday-aware variant `addWDh` is used for concrete calendars.
* **Lay-off** (redução / suspensão em crise empresarial): arts. 298.º-A (waiting period), 299.º n.º 3
  (5 days to designate a commission), 300.º n.ºs 1, 3 (5 days), 301.º n.ºs 1–3 (6 months / 1 year,
  + 6 months; start 5 days after the decision), 303.º n.º 2 (30/60-day dismissal ban), 305.º n.ºs 1 a),
  3, 4, 5 (2/3 of pay or RMMG, compensation up to 3 × RMMG, 30 % / 70 % split, 30 % IAS training top-up).
* **Collective dismissal**: arts. 359.º n.º 1 (2 or 5 workers in 3 months), 360.º n.º 3 b) (5 working
  days), 361.º n.º 1 (negotiation within 5 days), 363.º n.ºs 1, 4 (decision after 15 days; notice table
  restated), 364.º n.º 1 (2 days/week credit), 365.º (3 working days).
* **Extinção de posto de trabalho**: arts. 368.º n.º 1 d), 370.º n.ºs 1–3 (15 days; 5 working days;
  7 days), 371.º n.ºs 1, 3 (decision 5 days after; notice).
* **Inadaptação**: arts. 375.º n.º 1 a), c) (6 months; ≥ 30 days of adaptation), n.º 2 b) (≥ 5 working
  days), 376.º n.º 2 (3 working days), 377.º n.ºs 1, 3 (10 days; 10 working days), 378.º n.º 1
  (30 days, caducidade), 380.º n.º 1 (90 days).
* **Resolution by the worker**: arts. 394.º n.ºs 2 a), 3 c), 5 (60 days), 395.º n.ºs 1, 2, 4 (30 days;
  60 days), 397.º n.º 1 (7th day), 398.º n.º 2 (1 year), 399.º + 401.º n.º 1 + 400.º n.º 1 (restated);
  art. 325.º n.ºs 1, 3 (suspension for non-payment: 15 days, 8 days' notice, 5/10 days).
* **Transfer of undertaking**: arts. 285.º n.ºs 6–7 (2 years; 7 working days), 286.º n.ºs 3, 7
  (10 / 5 working days), 286.º-A n.º 3 (5 working days), 287.º n.º 2 (2 + 2 months).
* **Absences**: arts. 249.º n.º 2 g) (4 h per quarter), 251.º n.º 1 (20 / 5 / 2 days), 252.º n.ºs 1, 3
  (15 + 15 days), 253.º n.º 1 (5 days), 255.º n.º 2 d) (30 days), 256.º n.ºs 3–4 (loss extended to
  adjacent rest days; late arrival 30 / 60 min); art. 351.º n.º 2 g) (5 consecutive / 10 interpolated).
* **Remuneration**: arts. 274.º n.º 2 (in-kind caps 35 / 15 / 12 / 50 %, 27,36 € per room), 275.º n.ºs
  1–3 (−20 % for trainees, ≤ 1 year / 6 months; reduced-capacity reduction if > 10 %, ≤ 50 %), 279.º n.º 3
  (deductions ≤ 1/6).
* **Holidays**: arts. 241.º n.ºs 3, 8, 9 (1 May–31 Oct; blocks ≥ 10 working days; map by 15 April),
  242.º n.ºs 1 a), 2 a)–b), 3 (15-day summer closure, 5 working days at Christmas, bridge days).
* **Overtime record**: art. 231.º n.ºs 3, 5 (15 days; 2 hours of overtime pay per day), with art. 228.º
  n.º 1 d)–e) and 268.º n.º 1 restated.
* **Fixed-term**: arts. 147.º n.º 2 c) (15 days), 148.º n.ºs 2, 3, 5 (6 months; 4 years), 149.º n.º 4
  (3 renewals, total ≤ initial period).

## FINDINGS
* `addWD_add_five`: after the first working day, every further 5 working days are exactly 7 calendar
  days, so every "n dias úteis" period has an exact calendar span. `addWD_five_le`, `addWD_le_13`,
  `addWD_ge_13` follow from it.
* **Lay-off pay (305.º).** `income_flat`: the compensation offsets the worker's pay "na empresa ou fora
  dela", so (under reading A, below) outside earnings (n.º 1 c)) bring no gain at all until they exceed
  the guaranteed amount. `guarantee_ge_two_thirds_iff`: under reading A the 2/3 guarantee holds iff
  pay ≤ 4,5 × RMMG (the readings coincide when the worker earns nothing).
  `guarantee_le_pay`: never above normal pay when pay ≥ the pro-rated RMMG; `guarantee_full_iff`:
  100 % of pay exactly when pay = pro-rated RMMG. `compA_eq_compB_iff`: the two readings of "até ao
  triplo da RMMG" (cap on the guaranteed total vs. cap on the compensation) coincide **except** when
  the guaranteed amount exceeds 3 × RMMG *and* the worker earns something (in the company or, under
  n.º 1 c), outside it) but less than the guarantee — i.e. high earners who are on reduction or who
  work elsewhere while suspended; never for a worker who earns nothing. `employer_cost_strict_mono`:
  with the 30 % employer share (n.º 4) and no outside earnings, the employer's cost strictly increases
  with hours worked; suspension is always the cheapest option for the employer, `ss_cost_antitone`:
  and the most expensive for the social security.
* `layoff_share_le_two_thirds`: under 298.º-A (wait ≥ half of the period used, no reduction by
  agreement) any sequence of measures occupies at most 2/3 of the elapsed time, measured up to the end
  of the waiting period after the last measure (in the middle of a measure the share can be higher); `layoff_max_duration`: one measure ≤ 12 months
  (18 after a catastrophe). `ban_outlasts_wait_iff`: the post-measure dismissal ban (303.º n.º 2) is
  longer than the 298.º-A waiting period exactly for measures shorter than 59 days, so a new measure
  may lawfully start while the previous ban is running. `layoff_start_ge`: without agreement a
  measure starts ≥ 10 days after the information.
* **Collective dismissal.** `coll_neg_window_B`: counting 363.º n.º 1's 15 days from the act of 360.º
  n.º 4 (sending the information to the ad-hoc commission) guarantees ≥ 10 days of negotiation;
  `coll_neg_window_A_weekdays`: counting from the act of n.º 3 leaves only 3 days in the worst case
  when the information is sent the day the commission is designated on the last allowed day (exactly 3,
  `coll_neg_window_A_tight`; any later sending shrinks it further), and `coll_A_christmas` exhibits a lawful 2026 calendar where
  the decision may be taken the day the negotiation must start (zero days) — so only reading B is
  coherent with 361.º. `coll_min_cessation_mono`: earliest cessation (30/45/75/90 days) is monotone
  in seniority. `credit364_le_notice`: the 364.º hour credit never exceeds the notice.
* **Extinção.** `ext_A_premature`: if "sendo caso disso, a contar da recepção do relatório" replaces the
  15-day term, a quick inspection report lets the employer dismiss on day 7, while the 15-day opinion
  period of 370.º n.º 1 is still open. `ext_B_report_irrelevant`: under the cumulative reading and
  without holidays the report branch can never postpone the decision (5 working days + 7 days ≤ 14 < 15);
  `ext_B_christmas`: with the Christmas holidays it postpones it by 2 days.
* **Inadaptação.** `inad_opinion_term_bounds`: if the 376.º n.º 2 communication is made as soon as the
  3 working days have run (worker not a union representative), the 377.º n.º 3 opinion term ends
  between day 17 and day 19 after the 376.º n.º 1 communication (3 + 10 working days), so `inad_docs_before_opinion`: the 10-day
  document term of 377.º n.º 1 always ends first, and `inad_latest_decision`: the 30-day caducidade of
  378.º forces the decision within 49 days (later if the employer delays the second communication). `inad_training_deadline`: training must finish ≥ 30 days
  before the end of the 6-month window of 375.º n.º 1 a).
* **Resolution.** `nonpay_gap`: if the 30-day term of 395.º n.º 1 runs from the first default (instant
  reading), the non-culpable window (394.º n.º 3 c), no indemnity) and the presumed-culpable window
  (n.º 5 + 395.º n.º 2, with indemnity) are separated by a 29-day gap in which the worker cannot resolve
  (unless the employer declares non-payment, 394.º n.º 5 second limb, or culpability is proved
  under n.º 2 a), neither modelled);
  `nonpay_continuing_no_gap`: the continuing-fact reading has no gap. `suspension_before_culpable`:
  the 325.º suspension is available 37 days before the presumption of culpability.
  `illicit_resolution_floor`: a worker whose resolution is unfounded owes at least 30/60 days of base
  pay (399.º → 401.º → 400.º), never the 3-month floor the employer owes under 396.º.
* **Transfer.** `opposition_before_transfer`: the 286.º-A opposition deadline always ends ≥ 2 days
  before the earliest transfer date of 285.º n.º 7; `transfer_lead_time`: ≥ 16 calendar days after the
  information without a commission, `transfer_lead_time_consult` ≥ 21 days with consultation.
* **Absences.** `loss_weekend_le3`, `loss_eq3_iff`: with only weekend rest, the 256.º n.º 3 loss is ≤ 3
  days, exactly 3 iff the absence is on a Monday or Friday (where the "one adjacent day" reading gives 2:
  `readings_differ_iff`); `loss_christmas_2026`: a Thursday absence before a Friday holiday costs 4 days
  (2 under the one-adjacent-day reading).
  `extended_count_just_cause`: if the rest days of 256.º n.º 3 also counted as "faltas" for 351.º n.º 2 g),
  two absences (Fri 28-11-2025, Tue 2-12-2025) would make 5 consecutive faltas — just cause.
  `late_cliff`: one minute past 60 min of lateness can cost the whole day.
* **Minimum wage.** `rmmg275_mono`, `rmmg275_cliff`: the reduced-capacity floor is monotone in the
  capacity coefficient but jumps by > 10 % of the RMMG at 90 %; `rmmg275_ge_capacity`: it is never
  below pay proportional to capacity. `inkind_cap_e_slack`: the 50 % total cap of 274.º n.º 2 e) can
  never bind on food + lodging (≤ 47 %); it only matters with housing (d)) (`inkind_cap_e_binds`).
  `cash_floor`: with in-kind ≤ 50 % and deductions ≤ 1/6, at least 1/3 of the retribution is paid in
  cash, `cash_floor_abs` ≥ 1/6 of the full RMMG — before the 279.º n.º 2 a) discounts (State, social
  security, court orders), which are outside the 1/6 cap and not modelled.
* **Holidays.** `wd_in_15_days`: a 15-day closure (242.º n.º 1 a)) contains 10 or 11 working days;
  `closure_aug15_2025`: with 15 August inside, only 9 — less than the 10-day block of 241.º n.º 8.
  `corpus_christi_bridge`: Corpus Christi (Easter + 60) is always a Thursday, so 242.º n.º 2 b) always
  allows a Friday closure; `fixed_bridges_le4`: the 10 fixed holidays give ≤ 4 bridge days in every year
  of the 28-year cycle 2001–2028, hence `closures_fit_leave`: summer + Christmas + bridge closures
  around the *mandatory* holidays (234.º) never exceed the 22 working days of leave. This depends on
  leaving out the optional holidays of 235.º (Carnival Tuesday, municipal holiday), which may be
  observed by mere contract: if they count for 242.º n.º 2 b), 2008 reaches 23 days
  (`closures_optional_exceed`).
* **Overtime record.** `sanction_ge_actual_workday`: if the 231.º n.º 5 entitlement *replaced* actual
  overtime pay, it would never hurt the worker on a normal working day (228.º d) caps overtime at 2 h);
  `sanction_replace_rest_day`: on a rest day (228.º e), up to the daily normal period) it would pay up to
  4 × less than due — so only the additive reading is a sanction.
* **Fixed-term.** `equal_renewals_iff`: with the default "igual período" renewal (149.º n.º 2) the
  "até três vezes" of n.º 4 is unreachable: at most one renewal; `max_total_duration`: total duration
  ≤ min(2 × initial, 24 months), attained (`max_total_attained`).

## Left out
* Qualitative requirements (motives, contents of communications, selection criteria of 368.º n.º 2,
  justa causa catalogue of 394.º n.º 2), coimas classifications, 258.º–262.º, 270.º–273.º, 276.º–278.º,
  280.º (definitions or non-numeric rules), 263.º–264.º (pro-rating unspecified).
* Holidays (art. 234.º) are passed as explicit lists of day numbers in the concrete examples; Easter
  is not computed (only its weekday is used). Calendar "months" (6 months, 1 year) are counted in
  months (ℕ) where the statute uses months; days are not converted.
* Art. 204.º–209.º, 211.º, 228.º, 268.º, 363.º n.ºs 1–2, 366.º, 371.º n.º 3, 400.º are formalized in
  other modules; the pieces needed here are restated with their Source lines.
-/

namespace Law.Trabalho.Cessacao

/-! ## 0. Working-day arithmetic (day numbers as in `Law.Date.toDays`; 0 = Monday in `weekday`) -/

/-- Monday–Friday. Same convention as `Law.Date.weekday` (`(toDays + 2) % 7`, 0 = Monday). -/
def isWD (n : Nat) : Bool := (n + 2) % 7 < 5

/-- The next working day strictly after `n` (weekends have only 2 days). -/
def next1 (n : Nat) : Nat :=
  if isWD (n+1) then n+1 else if isWD (n+2) then n+2 else n+3

/-- The `k`-th working day after `n` ("k dias úteis" counted from day `n`). -/
def addWD (n : Nat) : Nat → Nat
  | 0 => n
  | k+1 => next1 (addWD n k)

theorem isWD_shift (n : Nat) : isWD (n+7) = isWD n := by
  unfold isWD; have : (n + 7 + 2) % 7 = (n+2) % 7 := by omega
  rw [this]

theorem next1_shift (n : Nat) : next1 (n+7) = next1 n + 7 := by
  unfold next1
  have h1 : n + 7 + 1 = (n+1) + 7 := by omega
  have h2 : n + 7 + 2 = (n+2) + 7 := by omega
  rw [h1, h2, isWD_shift, isWD_shift]; split <;> (try split) <;> omega

theorem addWD_shift (n k : Nat) : addWD (n+7) k = addWD n k + 7 := by
  induction k with
  | zero => rfl
  | succ k ih => simp [addWD, ih, next1_shift]

theorem addWD_shift_mul (r q k : Nat) : addWD (r + 7*q) k = addWD r k + 7*q := by
  induction q with
  | zero => simp
  | succ q ih =>
    have : r + 7*(q+1) = (r + 7*q) + 7 := by omega
    rw [this, addWD_shift, ih]; omega

theorem addWD_add (n a b : Nat) : addWD n (a+b) = addWD (addWD n a) b := by
  induction b with
  | zero => rfl
  | succ b ih => simp [addWD, ih]

theorem addWD_reduce (n k : Nat) : addWD n k = addWD (n % 7) k + 7 * (n / 7) := by
  have := addWD_shift_mul (n % 7) (n / 7) k
  rw [← this]; congr 1; omega

theorem next1_isWD (n : Nat) : isWD (next1 n) = true := by
  unfold next1; split
  · assumption
  · split
    · assumption
    · rename_i h1 h2; simp [isWD] at *; omega

theorem next1_gt (n : Nat) : n < next1 n := by
  unfold next1; split <;> (try split) <;> omega

theorem addWD_ge (n k : Nat) : n + k ≤ addWD n k := by
  induction k with
  | zero => simp [addWD]
  | succ k ih => have := next1_gt (addWD n k); simp [addWD]; omega

theorem five_from_wd (m : Nat) (h : isWD m = true) : addWD m 5 = m + 7 := by
  rw [addWD_reduce]
  have hm : isWD (m % 7) = true := by
    unfold isWD at *; have : (m % 7 + 2) % 7 = (m+2) % 7 := by omega
    rw [this]; exact h
  have : m % 7 < 7 := Nat.mod_lt _ (by decide)
  have key : ∀ r, r < 7 → isWD r = true → addWD r 5 = r + 7 := by decide
  rw [key _ this hm]; omega

/-- **Finding.** After the first working day, every further block of 5 working days is exactly one
calendar week. -/
theorem addWD_add_five (n k : Nat) (hk : 1 ≤ k) : addWD n (k + 5) = addWD n k + 7 := by
  rw [addWD_add]
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  exact five_from_wd _ (by simp [addWD, next1_isWD])

/-- Bounds for small `k`, valid from any starting day. -/
theorem addWD_small (n : Nat) :
    addWD n 1 ≤ n + 3 ∧ addWD n 2 ≤ n + 4 ∧ addWD n 3 ≤ n + 5 ∧ addWD n 5 ≤ n + 7 ∧
    n + 5 ≤ addWD n 5 := by
  have h := addWD_reduce n
  have : n % 7 < 7 := Nat.mod_lt _ (by decide)
  have key : ∀ r, r < 7 → addWD r 1 ≤ r + 3 ∧ addWD r 2 ≤ r + 4 ∧ addWD r 3 ≤ r + 5 ∧
      addWD r 5 ≤ r + 7 ∧ r + 5 ≤ addWD r 5 := by decide
  have k := key _ this
  rw [h 1, h 2, h 3, h 5]; omega

theorem addWD_five_le (n : Nat) : n + 5 ≤ addWD n 5 ∧ addWD n 5 ≤ n + 7 :=
  ⟨(addWD_small n).2.2.2.2, (addWD_small n).2.2.2.1⟩

/-- 13 working days span 17–19 calendar days. -/
theorem addWD_le_13 (n : Nat) : addWD n 13 ≤ n + 19 := by
  have h1 := addWD_add_five n 8 (by omega)
  have h2 := addWD_add_five n 3 (by omega)
  have := (addWD_small n).2.2.1
  rw [show (13:Nat) = 8 + 5 from rfl, h1, show (8:Nat) = 3 + 5 from rfl, h2]; omega

theorem addWD_ge_13 (n : Nat) : n + 17 ≤ addWD n 13 := by
  have h1 := addWD_add_five n 8 (by omega)
  have h2 := addWD_add_five n 3 (by omega)
  have := addWD_ge n 3
  rw [show (13:Nat) = 8 + 5 from rfl, h1, show (8:Nat) = 3 + 5 from rfl, h2]; omega

/-- Holiday-aware next working day (searches 14 days ahead; enough for any real calendar). -/
def next1h (hol : List Nat) (n : Nat) : Nat :=
  match (List.range 14).find? (fun i => isWD (n+1+i) && !hol.contains (n+1+i)) with
  | some i => n + 1 + i
  | none => n + 15

def addWDh (hol : List Nat) (n : Nat) : Nat → Nat
  | 0 => n
  | k+1 => next1h hol (addWDh hol n k)

/-- Day number of a date. -/
abbrev dn (y m d : Nat) : Nat := Date.toDays ⟨y, m, d⟩

/-- Mandatory holidays (art. 234.º n.º 1, cited elsewhere) falling in Dec 2026 – Jan 2027.
Source: Lei 7/2009 [anexo] art. 234 n.º 1 (vigor 2016-04-02) "8 de Dezembro e 25 de Dezembro"; "1 de Janeiro". -/
def holXmas2026 : List Nat := [dn 2026 12 8, dn 2026 12 25, dn 2027 1 1]

/-! ## 1. Lay-off (arts. 298.º-A – 308.º) -/

/-- Guaranteed monthly minimum, in **thirds of a cent** (exact): max(2/3 · W, RMMG of the normal
period) × 3. `W` = normal gross monthly pay, `Rp` = RMMG pro-rated to the normal working period.
Source: Lei 7/2009 [anexo] art. 305 n.º 1 a) (vigor 2023-05-01) "um montante mínimo igual a dois terços
da sua retribuição normal ilíquida, ou o valor da retribuição mínima mensal garantida correspondente ao
seu período normal de trabalho, consoante o que for mais elevado" -/
def guar3 (W Rp : Int) : Int := max (2 * W) (3 * Rp)

/-- Reading A of 305.º n.º 3: "até ao triplo da retribuição mínima mensal garantida" caps the
guaranteed monthly amount (thirds of a cent; `R` = full RMMG).
Source: Lei 7/2009 [anexo] art. 305 n.º 3 (vigor 2023-05-01) "compensação retributiva na medida do
necessário para, conjuntamente com a retribuição de trabalho prestado na empresa ou fora dela, assegurar
o montante mensal referido na alínea a) do n.º 1, até ao triplo da retribuição mínima mensal garantida" -/
def capA (W Rp R : Int) : Int := min (guar3 W Rp) (9 * R)

/-- Compensation (thirds of a cent), reading A; `E` = pay earned in or outside the company. -/
def compA (W Rp R E : Int) : Int := max 0 (capA W Rp R - 3 * E)

/-- Reading B: the triple-RMMG ceiling caps the compensation itself. -/
def compB (W Rp R E : Int) : Int := min (max 0 (guar3 W Rp - 3 * E)) (9 * R)

/-- **Finding.** Under reading A, outside earnings bring nothing until they exceed the guarantee
(305.º n.º 1 c) vs n.º 3). (Under reading B a high earner does gain from small earnings.) -/
theorem income_flat (W Rp R E1 E2 : Int) (h12 : E1 ≤ E2)
    (h2 : 3 * E2 ≤ capA W Rp R) :
    3 * E1 + compA W Rp R E1 = 3 * E2 + compA W Rp R E2 := by
  unfold compA; omega

/-- Total income never falls below the (capped) guarantee and is monotone in earnings. -/
theorem income_mono (W Rp R E1 E2 : Int) (h12 : E1 ≤ E2) :
    capA W Rp R ≤ 3 * E1 + compA W Rp R E1 ∧
    3 * E1 + compA W Rp R E1 ≤ 3 * E2 + compA W Rp R E2 := by
  unfold compA; omega

/-- **Finding.** The 2/3 guarantee holds (with the ceiling, reading A — equal to reading B when the
worker earns nothing) iff pay ≤ 4,5 × RMMG. -/
theorem guarantee_ge_two_thirds_iff (W Rp R : Int) :
    2 * W ≤ capA W Rp R ↔ 2 * W ≤ 9 * R := by
  unfold capA guar3; omega

/-- The guarantee never exceeds normal pay when pay is at least the pro-rated RMMG. -/
theorem guarantee_le_pay (W Rp R : Int) (hW : Rp ≤ W) (hW0 : 0 ≤ W) : capA W Rp R ≤ 3 * W := by
  unfold capA guar3; omega

/-- 100 % replacement exactly at the pro-rated RMMG (if within the ceiling). -/
theorem guarantee_full_iff (W Rp R : Int) (hW0 : 0 < W) (hR : Rp ≤ 3 * R) :
    capA W Rp R = 3 * W ↔ W = Rp := by
  unfold capA guar3; omega

/-- **Finding.** The two readings of the ceiling differ only for high earners (2/3 · W > 3 RMMG)
who earn something but less than the guarantee — never when the worker earns nothing (`E = 0`).
Note `E` includes outside earnings (305.º n.º 1 c)), so a suspended worker who works elsewhere is
also affected. -/
theorem compA_eq_compB_iff (W Rp R E : Int) (hR : 0 < R) (hE : 0 ≤ E) :
    compA W Rp R E = compB W Rp R E ↔
      (guar3 W Rp ≤ 9 * R ∨ E = 0 ∨ guar3 W Rp ≤ 3 * E) := by
  unfold compA compB capA; omega

theorem readingB_ge_A (W Rp R E : Int) (hR : 0 ≤ R) (hE : 0 ≤ E) :
    compA W Rp R E ≤ compB W Rp R E := by
  unfold compA compB capA; omega

/-- Employer share 30 %, social security 70 % of the compensation.
Source: Lei 7/2009 [anexo] art. 305 n.º 4 (vigor 2023-05-01) "paga em 30 % do seu montante pelo
empregador e em 70 % pelo serviço público competente da área da segurança social" -/
def employerShare : Int := 30
def ssShare : Int := 70

/-- Employer cost (units of 1/300 cent): pay for work actually done in the company `E` plus 30 % of
the compensation (here `E` is company pay only). -/
def employerCost (W Rp R E : Int) : Int := 100 * (3 * E) + employerShare * compA W Rp R E

/-- **Finding.** The employer's cost strictly increases with work done: suspension (E = 0) is always
the cheapest option for the employer. Assumes no outside earnings (so `E` is both company pay and the
pay offset under n.º 3) and ignores social-security contributions and the n.º 5 training top-up. -/
theorem employer_cost_strict_mono (W Rp R E1 E2 : Int) (h : E1 < E2) :
    employerCost W Rp R E1 < employerCost W Rp R E2 := by
  unfold employerCost compA employerShare; omega

theorem ss_cost_antitone (W Rp R E1 E2 : Int) (h : E1 ≤ E2) :
    ssShare * compA W Rp R E2 ≤ ssShare * compA W Rp R E1 := by
  unfold compA ssShare; omega

/-- Training top-up: 30 % of the IAS, half to the employer, half to the worker (milli-units of IAS).
Source: Lei 7/2009 [anexo] art. 305 n.º 5 (vigor 2023-05-01) "paga o valor correspondente a 30 % do
indexante dos apoios sociais destinado, em partes iguais, ao empregador e ao trabalhador" -/
def trainingTopUpWorker (ias : Int) : Int := 30 * ias / 2   -- in units of 1/100 cent

/-- Maximum duration of a measure, in months, and of its extension.
Source: Lei 7/2009 [anexo] art. 301 n.º 1 (vigor 2012-08-01) "não superior a seis meses ou, em caso de
catástrofe ou outra ocorrência que tenha afectado gravemente a actividade normal da empresa, um ano";
n.º 3 "pode ser prorrogado por um período máximo de seis meses" -/
def maxInitial (catastrophe : Bool) : Nat := if catastrophe then 12 else 6
def maxExtension : Nat := 6

structure Measure where
  initial : Nat     -- months
  extension : Nat   -- months
  catastrophe : Bool

def Measure.ok (m : Measure) : Prop :=
  m.initial ≤ maxInitial m.catastrophe ∧ m.extension ≤ maxExtension

theorem layoff_max_duration (m : Measure) (h : m.ok) :
    m.initial + m.extension ≤ (if m.catastrophe then 18 else 12) := by
  unfold Measure.ok maxInitial maxExtension at h; split at h <;> simp_all <;> omega

/-- 298.º-A: a new measure only after a time equal to half of the period previously used.
Pairs `(duration, gap before the next measure)` in days.
Source: Lei 7/2009 [anexo] art. 298-A (vigor 2012-08-01) "só pode recorrer novamente à aplicação das
medidas de redução ou suspensão depois de decorrido um período de tempo equivalente a metade do período
anteriormente utilizado" -/
def waitOk (l : List (Nat × Nat)) : Prop := ∀ p ∈ l, p.1 ≤ 2 * p.2

def totDur (l : List (Nat × Nat)) : Nat := (l.map Prod.fst).sum
def totGap (l : List (Nat × Nat)) : Nat := (l.map Prod.snd).sum

/-- **Finding.** Over any history respecting 298.º-A (without the reduction by agreement the article
allows), lay-off time ≤ 2/3 of elapsed time, where elapsed time runs to the end of the wait after the
last measure (each measure is paired with the gap that follows it). -/
theorem layoff_share_le_two_thirds (l : List (Nat × Nat)) (h : waitOk l) :
    3 * totDur l ≤ 2 * (totDur l + totGap l) := by
  induction l with
  | nil => simp [totDur, totGap]
  | cons p t ih =>
    have hp := h p (by simp)
    have ht : waitOk t := fun q hq => h q (by simp [hq])
    have := ih ht
    simp [totDur, totGap] at *; omega

/-- Dismissal ban after the measure: 30 or 60 days (duration in days; 6 months ≥ `sixM` days).
Source: Lei 7/2009 [anexo] art. 303 n.º 2 (vigor 2012-08-01) "nos 30 ou 60 dias seguintes à aplicação das
medidas, consoante a duração da respetiva aplicação não exceda ou seja superior a seis meses" -/
def ban (sixM dur : Nat) : Nat := if dur ≤ sixM then 30 else 60

/-- **Finding.** The post-measure ban outlasts the 298.º-A minimum wait (⌈dur/2⌉) exactly for
measures shorter than 59 days (any six-month length ≥ 181 days). -/
theorem ban_outlasts_wait_iff (sixM dur : Nat) (h6 : 181 ≤ sixM) :
    (dur + 1) / 2 < ban sixM dur ↔ dur < 59 := by
  unfold ban; split <;> omega

/-- Lay-off timeline (day numbers).
Source: Lei 7/2009 [anexo] art. 300 n.º 3 (vigor 2012-08-01) "após terem decorrido cinco dias sobre o
envio da informação ... o empregador comunica por escrito, a cada trabalhador, a medida que decidiu
aplicar"; art. 301 n.º 2 (vigor 2012-08-01) "pode iniciar-se decorridos cinco dias sobre a data da
comunicação a que se refere o n.º 3 do artigo anterior, ou imediatamente em caso de acordo" -/
structure LayoffTL where
  info : Nat
  decision : Nat
  start : Nat
  agreement : Bool

def LayoffTL.ok (t : LayoffTL) : Prop :=
  t.info ≤ t.decision ∧ t.decision ≤ t.start ∧
  (t.agreement = false → t.info + 5 ≤ t.decision ∧ t.decision + 5 ≤ t.start)

theorem layoff_start_ge (t : LayoffTL) (h : t.ok) (hn : t.agreement = false) :
    t.info + 10 ≤ t.start := by
  have := h.2.2 hn; omega

/-- Without representatives: commission designated within 5 days of the communication
(299.º n.º 3), information sent to it, decision 5 days later, start 5 days later: ≥ 10 days after
the communication in every case, ≤ 15 if the commission uses its whole term and the employer is prompt.
Source: Lei 7/2009 [anexo] art. 299 n.º 3 (vigor 2012-08-01) "nos cinco dias posteriores à recepção da
comunicação, designar de entre eles uma comissão representativa com o máximo de três ou cinco elementos,
consoante a medida abranja até 20 ou mais trabalhadores" -/
def commissionMax299 (workers : Nat) : Nat := if workers ≤ 20 then 3 else 5

/-! ## 2. Collective dismissal (arts. 359.º – 366.º) -/

/-- Minimum number of workers for a collective dismissal (3-month window).
Source: Lei 7/2009 [anexo] art. 359 n.º 1 (vigor 1900-01-01) "no período de três meses, abrangendo, pelo
menos, dois ou cinco trabalhadores, conforme se trate, respectivamente, de microempresa ou de pequena
empresa, por um lado, ou de média ou grande empresa, por outro" -/
def collMin (microOrSmall : Bool) : Nat := if microOrSmall then 2 else 5

/-- Extinção is only available when collective dismissal is not (368.º n.º 1 d)): at most
`collMin − 1` dismissals in a 3-month window.
Source: Lei 7/2009 [anexo] art. 368 n.º 1 d) (vigor 2014-06-01) "Não seja aplicável o despedimento colectivo." -/
def extincaoAllowed (microOrSmall : Bool) (inWindow : Nat) : Bool := inWindow < collMin microOrSmall

theorem extincao_count (mos : Bool) (k : Nat) :
    extincaoAllowed mos k = true ↔ k ≤ (if mos then 1 else 4) := by
  unfold extincaoAllowed collMin; cases mos <;> simp <;> omega

/-- Notice in collective dismissal (restated; formalized in `AvisoPrevio`).
Source: Lei 7/2009 [anexo] art. 363 n.º 1 (vigor 2023-05-01) "a) 15 dias ... inferior a um ano; b) 30 dias
... inferior a cinco anos; c) 60 dias ... inferior a 10 anos; d) 75 dias ... igual ou superior a 10 anos" -/
def notice363 (y : Nat) : Nat := if y < 1 then 15 else if y < 5 then 30 else if y < 10 then 60 else 75

/-- Collective dismissal timeline. `c0` = act of 360.º n.º 1 or n.º 3; `c4` = act of 360.º n.º 4
(sending the information to the ad-hoc commission; `c4 = c0` when a works council exists);
`neg` = start of negotiation; `dec` = decision; `cess` = cessation.
Source: Lei 7/2009 [anexo] art. 361 n.º 1 (vigor 2023-05-01) "Nos cinco dias posteriores à data do acto
previsto nos n.os 1 ou 4 do artigo anterior, o empregador promove uma fase de informações e negociação";
art. 363 n.º 1 (vigor 2023-05-01) "na falta deste, após terem decorrido 15 dias sobre a prática do ato
referido nos n.os 1, 3 ou 4 do artigo 360.º"; art. 360 n.º 3 b) (vigor 2023-05-01) "no prazo de cinco
dias úteis a contar da receção da comunicação, uma comissão representativa" -/
structure CollTL where
  c0 : Nat
  c4 : Nat
  neg : Nat
  dec : Nat
  cess : Nat
  years : Nat

def CollTL.base (t : CollTL) : Prop :=
  t.c0 ≤ t.c4 ∧ t.c4 ≤ t.neg ∧ t.neg ≤ t.c4 + 5 ∧ t.dec + notice363 t.years ≤ t.cess

/-- Reading B: the 15 days run from the last act (n.º 4 when there is one). -/
def CollTL.okB (t : CollTL) : Prop := t.base ∧ t.c4 + 15 ≤ t.dec
/-- Reading A: the 15 days may run from the act of n.º 3 (communication to each worker). -/
def CollTL.okA (t : CollTL) : Prop := t.base ∧ t.c0 + 15 ≤ t.dec

/-- **Finding.** Reading B guarantees ≥ 10 days of negotiation. -/
theorem coll_neg_window_B (t : CollTL) (h : t.okB) : t.neg + 10 ≤ t.dec := by
  unfold CollTL.okB CollTL.base at h; omega

/-- Under reading A, with the commission designated on the last day and the information sent the
same day, the guaranteed negotiation shrinks to 3 days (weekends only). -/
theorem coll_neg_window_A_weekdays (t : CollTL) (hc : t.c4 = addWD t.c0 5)
    (hdec : t.dec = t.c0 + 15) (hneg : t.neg = t.c4 + 5) : t.neg + 3 ≤ t.dec := by
  have := (addWD_five_le t.c0).2; omega

theorem coll_neg_window_A_tight : ∃ c0, c0 + 15 = addWD c0 5 + 5 + 3 :=
  ⟨0, by decide⟩

/-- **Finding.** With the Christmas holidays of 2026 (communication received Friday 18-12-2026),
reading A lets the decision fall on the day the negotiation must start: zero negotiation days. -/
theorem coll_A_christmas :
    let c0 := dn 2026 12 18
    let c4 := addWDh holXmas2026 c0 5
    let t : CollTL := ⟨c0, c4, c4 + 5, c0 + 15, c0 + 15 + 15, 0⟩
    t.okA ∧ t.dec = t.neg ∧ c4 = dn 2026 12 28 := by
  refine ⟨⟨⟨?_, ?_, ?_, ?_⟩, ?_⟩, ?_, ?_⟩ <;> decide

/-- Earliest cessation (days after `c4`) without agreement, reading B. -/
def collMinCess (y : Nat) : Nat := 15 + notice363 y

theorem coll_min_cessation (t : CollTL) (h : t.okB) : t.c4 + collMinCess t.years ≤ t.cess := by
  unfold CollTL.okB CollTL.base at h; unfold collMinCess; omega

theorem coll_min_cessation_mono (y1 y2 : Nat) (h : y1 ≤ y2) : collMinCess y1 ≤ collMinCess y2 := by
  unfold collMinCess notice363; split <;> split <;> (try split) <;> (try split) <;>
    (try split) <;> (try split) <;> omega

/-- Hour credit during notice: two working days per week, i.e. ⌊2·N/7⌋ days over a notice of N days
(the proportional reading for incomplete weeks).
Source: Lei 7/2009 [anexo] art. 364 n.º 1 (vigor 1900-01-01) "crédito de horas correspondente a dois dias
de trabalho por semana, sem prejuízo da retribuição" -/
def credit364 (notice : Nat) : Nat := 2 * notice / 7

theorem credit364_le_notice (y : Nat) : credit364 (notice363 y) ≤ 21 ∧
    5 * credit364 (notice363 y) ≤ 2 * notice363 y := by
  unfold credit364 notice363; split <;> (try split) <;> (try split) <;> omega

/-- The worker may leave during the notice on 3 working days' notice, keeping compensation. The
result is the first day on which the worker can be out: the first with 3 working days from the day
of the declaration, which counts, to its eve.

Source: Lei 7/2009 [anexo] art. 365 (vigor 1900-01-01) "mediante declaração com a antecedência
mínima de três dias úteis"; DL 47344/1966 [anexo] art. 279 b) (vigor 1900-01-01), counted back. -/
def workerExit365 (declared : Nat) : Nat := addWD (declared - 1) 3 + 1

theorem workerExit365_bounds (d : Nat) (hd : 1 ≤ d) :
    d + 3 ≤ workerExit365 d ∧ workerExit365 d ≤ d + 5 := by
  have h1 := addWD_ge (d - 1) 3
  have h2 := (addWD_small (d - 1)).2.2.1
  unfold workerExit365; omega

/-- Declared on Sunday 15 March 2026, the exit is on Thursday the 19th; declared on Friday the
13th, on Wednesday the 18th. -/
example :
    workerExit365 (dn 2026 3 15) = dn 2026 3 19 ∧
    workerExit365 (dn 2026 3 13) = dn 2026 3 18 := by decide

/-! ## 3. Extinção de posto de trabalho (arts. 368.º – 372.º) -/

/-- Timeline: communication `c` (369.º); optional inspection request `req` (370.º n.º 2, within 5
working days) and report `rep` (n.º 3, within 7 days of the request); decision `dec`. Modelling choice:
the inspection service receives the request on the day it is made (`r`).
Source: Lei 7/2009 [anexo] art. 370 n.º 1 (vigor 2019-10-01) "Nos 15 dias posteriores à comunicação";
n.º 2 "nos cinco dias úteis posteriores à comunicação do empregador, solicitar ao serviço com
competência inspetiva"; n.º 3 "no prazo de sete dias após a recepção do requerimento";
art. 371 n.º 1 (vigor 2023-05-01) "Decorridos cinco dias a contar do termo do prazo previsto no n.º 1 do
artigo anterior, ou, sendo caso disso, a contar da recepção do relatório a que se refere o n.º 3 do mesmo
artigo ou do termo do prazo para o seu envio, o empregador pode proceder ao despedimento" -/
structure ExtTL where
  c : Nat
  req : Option Nat
  rep : Nat
  dec : Nat

/-- Reference day of the report branch: receipt or end of the 7-day term, whichever first. -/
def ExtTL.repRef (t : ExtTL) (r : Nat) : Nat := min t.rep (r + 7)

def ExtTL.reqOk (t : ExtTL) : Prop :=
  match t.req with
  | none => True
  | some r => t.c ≤ r ∧ r ≤ addWD t.c 5 ∧ r ≤ t.rep

/-- Reading A: if a request was made, the report branch replaces the 15-day term. -/
def ExtTL.okA (t : ExtTL) : Prop :=
  t.reqOk ∧ match t.req with
  | none => t.c + 15 + 5 ≤ t.dec
  | some r => t.repRef r + 5 ≤ t.dec

/-- Reading B: both terms must have run. -/
def ExtTL.okB (t : ExtTL) : Prop :=
  t.reqOk ∧ t.c + 15 + 5 ≤ t.dec ∧ match t.req with
  | none => True
  | some r => t.repRef r + 5 ≤ t.dec

/-- **Finding.** Reading A lets a quick report bring the dismissal to day 7, inside the 15-day
opinion period of 370.º n.º 1. -/
theorem ext_A_premature : ∃ t : ExtTL, t.okA ∧ t.dec < t.c + 15 :=
  ⟨⟨7, some 8, 9, 14⟩, by
    refine ⟨?_, ?_⟩ <;> simp [ExtTL.reqOk, ExtTL.repRef] <;> decide, by decide⟩

/-- **Finding.** Under reading B, without holidays, the report branch never postpones the decision. -/
theorem ext_B_report_irrelevant (c r rep dec : Nat) (hr : r ≤ addWD c 5) :
    (c + 15 + 5 ≤ dec ∧ min rep (r + 7) + 5 ≤ dec) ↔ c + 15 + 5 ≤ dec := by
  have := (addWD_five_le c).2; omega

/-- With the Christmas 2026 holidays the 5 working days of 370.º n.º 2 span 10 calendar days and the
report term ends on day 17: the earliest decision moves from day 20 to day 22. -/
theorem ext_B_christmas :
    let c := dn 2026 12 18
    let r := addWDh holXmas2026 c 5
    r = c + 10 ∧ (max (c + 15) (r + 7)) + 5 = c + 22 := by
  constructor <;> decide

/-- Notice for extinção = the 363.º table (art. 371.º n.º 3 identical, see `AvisoPrevio`).
Earliest cessation, reading B, no request: day 20 + notice. -/
theorem ext_min_cessation (t : ExtTL) (h : t.okB) (cess y : Nat) (hc : t.dec + notice363 y ≤ cess) :
    t.c + 20 + notice363 y ≤ cess := by
  have := h.2.1; omega

/-! ## 4. Inadaptação (arts. 373.º – 380.º) -/

/-- Second communication (to the union / works council) after 3 working days, and the 10-working-day
opinion term counted from it. Modelling choices: the worker is not a union representative (else there
is no second communication, 376.º n.º 2) and the employer makes the second communication on the first
day allowed ("decorridos três dias úteis" sets no final deadline); `c` = receipt of the first one.
Source: Lei 7/2009 [anexo] art. 376 n.º 2 (vigor 2012-08-01) "decorridos três dias úteis após a receção
da comunicação referida no número anterior, o empregador deve fazer a mesma comunicação à associação
sindical"; art. 377 n.º 3 (vigor 2012-08-01) "Após as comunicações previstas no artigo anterior, o
trabalhador e a estrutura representativa dos trabalhadores podem, no prazo de 10 dias úteis, transmitir
ao empregador o seu parecer fundamentado" -/
def inadSecondComm (c : Nat) : Nat := addWD c 3
def inadOpinionEnd (c : Nat) : Nat := addWD (inadSecondComm c) 10

/-- Document term: 10 (calendar) days.
Source: Lei 7/2009 [anexo] art. 377 n.º 1 (vigor 2012-08-01) "Nos 10 dias posteriores à comunicação
prevista no artigo anterior, o trabalhador pode juntar os documentos" -/
def inadDocsEnd (c : Nat) : Nat := c + 10

/-- Decision window: 30 days after the opinions or the end of their term, under caducidade.
Source: Lei 7/2009 [anexo] art. 378 n.º 1 (vigor 2012-08-01) "o empregador dispõe de 30 dias para
proceder ao despedimento, sob pena de caducidade do direito" -/
def inadDecisionDeadline (c : Nat) : Nat := inadOpinionEnd c + 30

theorem inad_opinion_term_bounds (c : Nat) :
    c + 17 ≤ inadOpinionEnd c ∧ inadOpinionEnd c ≤ c + 19 := by
  unfold inadOpinionEnd inadSecondComm
  rw [← addWD_add]; exact ⟨addWD_ge_13 c, addWD_le_13 c⟩

theorem inad_docs_before_opinion (c : Nat) : inadDocsEnd c < inadOpinionEnd c := by
  have := (inad_opinion_term_bounds c).1; unfold inadDocsEnd; omega

theorem inad_latest_decision (c : Nat) : inadDecisionDeadline c ≤ c + 49 := by
  have := (inad_opinion_term_bounds c).2; unfold inadDecisionDeadline; omega

/-- Worker's response term in the no-modification case: not less than 5 working days.
Source: Lei 7/2009 [anexo] art. 375 n.º 2 b) (vigor 2014-06-01) "se pode pronunciar por escrito sobre os
referidos elementos em prazo não inferior a cinco dias úteis" -/
def inadResponseMin (inf : Nat) : Nat := addWD inf 5

/-- Prerequisites with modification of the post (days; `sixM` = length of the six months).
Source: Lei 7/2009 [anexo] art. 375 n.º 1 a) (vigor 2014-06-01) "nos seis meses anteriores ao início do
procedimento"; c) "um período de adaptação de, pelo menos, 30 dias" -/
structure InadPre where
  modif : Nat
  trainingEnd : Nat
  procStart : Nat

def InadPre.ok (sixM : Nat) (p : InadPre) : Prop :=
  p.modif ≤ p.trainingEnd ∧ p.trainingEnd + 30 ≤ p.procStart ∧ p.procStart ≤ p.modif + sixM

theorem inad_training_deadline (sixM : Nat) (p : InadPre) (h : p.ok sixM) :
    p.trainingEnd + 30 ≤ p.modif + sixM ∧ 30 ≤ sixM := by
  unfold InadPre.ok at h; omega

/-- Employment level must be kept for 90 days after the dismissal.
Source: Lei 7/2009 [anexo] art. 380 n.º 1 (vigor 1900-01-01) "Nos 90 dias seguintes a despedimento por
inadaptação, deve ser assegurada a manutenção do nível de emprego" -/
def inadEmploymentEnd (cess : Nat) : Nat := cess + 90

/-! ## 5. Resolution by the worker; suspension for non-payment -/

/-- Non-payment becomes (presumed) culpable after 60 days.
Source: Lei 7/2009 [anexo] art. 394 n.º 5 (vigor 2019-10-01) "Considera-se culposa a falta de pagamento
pontual da retribuição que se prolongue por período de 60 dias" -/
def culpableFrom (due : Nat) : Nat := due + 60

/-- Resolution term: 30 days after knowledge; for culpable non-payment counted from the 60th day.
Source: Lei 7/2009 [anexo] art. 395 n.º 1 (vigor 1900-01-01) "nos 30 dias subsequentes ao conhecimento
dos factos"; n.º 2 "o prazo para resolução conta-se a partir do termo do período de 60 dias" -/
def culpableWindow (due t : Nat) : Prop := culpableFrom due ≤ t ∧ t ≤ culpableFrom due + 30

/-- 394.º n.º 3 c) (non-culpable non-payment, no indemnity), instant reading: knowledge = due date.
Source: Lei 7/2009 [anexo] art. 394 n.º 3 c) (vigor 2019-10-01) "Falta não culposa de pagamento pontual
da retribuição." -/
def nonCulpableWindowInstant (due t : Nat) : Prop := due ≤ t ∧ t ≤ due + 30

/-- Continuing-fact reading: knowledge renews on every day the default persists (so
`nonpay_continuing_no_gap` is true by definition). -/
def nonCulpableWindowCont (due t : Nat) : Prop := due ≤ t

/-- **Finding.** Under the instant reading there are 29 days (31st–59th) when the worker cannot resolve
(ignoring the employer's declaration of 394.º n.º 5, which starts the culpable window earlier, and proof
of culpability under 394.º n.º 2 a) before 60 days). -/
theorem nonpay_gap (due t : Nat) :
    (¬ nonCulpableWindowInstant due t ∧ ¬ culpableWindow due t ∧ due ≤ t ∧ t ≤ due + 90) ↔
      (due + 30 < t ∧ t < due + 60) := by
  unfold nonCulpableWindowInstant culpableWindow culpableFrom; omega

theorem nonpay_continuing_no_gap (due t : Nat) (h : due ≤ t) :
    nonCulpableWindowCont due t ∨ culpableWindow due t := Or.inl h

/-- Suspension for non-payment: after 15 days, with 8 days' notice.
Source: Lei 7/2009 [anexo] art. 325 n.º 1 (vigor 1900-01-01) "por período de 15 dias sobre a data do
vencimento, o trabalhador pode suspender o contrato de trabalho, mediante comunicação ... com a
antecedência mínima de oito dias em relação à data de início da suspensão" -/
def earliestSuspension (due : Nat) : Nat := due + 15 + 8

/-- Declaration of non-payment: 5 days (employer) or 10 days (inspection).
Source: Lei 7/2009 [anexo] art. 325 n.º 3 (vigor 1900-01-01) "no prazo de cinco ou 10 dias, respectivamente" -/
def declarationTerm (byInspection : Bool) : Nat := if byInspection then 10 else 5

theorem suspension_before_culpable (due : Nat) :
    earliestSuspension due + 37 = culpableFrom due := by
  unfold earliestSuspension culpableFrom; omega

/-- Revocation: until the 7th day after the declaration reaches the employer (no notarization).
Source: Lei 7/2009 [anexo] art. 397 n.º 1 (vigor 1900-01-01) "até ao sétimo dia seguinte à data em que
chegar ao poder do empregador" -/
def revocationDeadline (received : Nat) : Nat := received + 7

/-- Notarization to cessation: at most 60 days.
Source: Lei 7/2009 [anexo] art. 395 n.º 4 (vigor 1900-01-01) "não superior a 60 dias entre a data do
reconhecimento e a da cessação do contrato" -/
def notarizationOk (notar cess : Nat) : Prop := notar ≤ cess ∧ cess ≤ notar + 60

/-- Employer's action: one year (in months). Source: Lei 7/2009 [anexo] art. 398 n.º 2 (vigor 1900-01-01)
"no prazo de um ano a contar da data da resolução" -/
def challengeMonths : Nat := 12

/-- Worker's notice (restated). Source: Lei 7/2009 [anexo] art. 400 n.º 1 (vigor 2023-05-01) "30 ou 60
dias, conforme tenha, respectivamente, até dois anos ou mais de dois anos de antiguidade" -/
def notice400 (moreThan2y : Bool) : Nat := if moreThan2y then 60 else 30

/-- Indemnity for missing notice, in days of base pay + diuturnidades.
Source: Lei 7/2009 [anexo] art. 401 n.º 1 (vigor 2023-05-01) "indemnização de valor igual à retribuição base
e diuturnidades correspondentes ao período em falta" -/
def missingNoticeDays (moreThan2y : Bool) (given : Nat) : Nat := notice400 moreThan2y - given

/-- Unfounded resolution: indemnity not lower than the 401.º amount; a resolution is immediate
(394.º n.º 1), so no notice was given.
Source: Lei 7/2009 [anexo] art. 399 (vigor 1900-01-01) "o empregador tem direito a indemnização dos
prejuízos causados, não inferior ao montante calculado nos termos do artigo 401.º" -/
def illicitResolutionFloorDays (moreThan2y : Bool) : Nat := missingNoticeDays moreThan2y 0

theorem illicit_resolution_floor (b : Bool) :
    illicitResolutionFloorDays b = notice400 b ∧ illicitResolutionFloorDays b ≤ 60 ∧
    illicitResolutionFloorDays b < 90 := by
  cases b <;> decide

theorem missing_notice_antitone (b : Bool) (g1 g2 : Nat) (h : g1 ≤ g2) :
    missingNoticeDays b g2 ≤ missingNoticeDays b g1 := by
  unfold missingNoticeDays; omega

/-! ## 6. Transfer of undertaking (arts. 285.º – 287.º) -/

/-- Information day `i`. Commission designation within 5 working days (286.º n.º 7); transfer only 7
working days after the end of that term (285.º n.º 7); opposition within 5 working days of the same
event (286.º-A n.º 3).
Source: Lei 7/2009 [anexo] art. 286 n.º 7 (vigor 2021-04-09) "no prazo de cinco dias úteis a contar da
receção da informação"; art. 285 n.º 7 (vigor 2023-05-01) "A transmissão só pode ter lugar decorridos
sete dias úteis após o termo do prazo para a designação da comissão representativa ... ou após o acordo
ou o termo da consulta"; art. 286-A n.º 3 (vigor 2021-04-09) "no prazo de cinco dias úteis após o termo
do prazo para a designação da comissão representativa, se esta não tiver sido constituída, ou após o
acordo ou o termo da consulta" -/
def designationEnd (i : Nat) : Nat := addWD i 5
def earliestTransfer (ev : Nat) : Nat := addWD ev 7
def oppositionDeadline (ev : Nat) : Nat := addWD ev 5

/-- **Finding.** The opposition term always ends ≥ 2 days before the earliest transfer. -/
theorem opposition_before_transfer (ev : Nat) :
    oppositionDeadline ev + 2 ≤ earliestTransfer ev := by
  unfold oppositionDeadline earliestTransfer
  rw [show (7:Nat) = 5 + 2 from rfl, addWD_add]
  exact addWD_ge _ 2

theorem transfer_lead_time (i : Nat) : i + 16 ≤ earliestTransfer (designationEnd i) := by
  unfold earliestTransfer designationEnd
  rw [← addWD_add, show (5 + 7 : Nat) = 7 + 5 from rfl, addWD_add_five i 7 (by omega),
    show (7:Nat) = 2 + 5 from rfl, addWD_add_five i 2 (by omega)]
  have := addWD_ge i 2; omega

/-- With representatives: information ≥ 10 working days before the consultation, counted back from
it: 10 from the day of the information, which counts, to the eve of the consultation.

Source: Lei 7/2009 [anexo] art. 286 n.º 3 (vigor 2021-04-09) "pelo menos 10 dias úteis antes da
consulta"; DL 47344/1966 [anexo] art. 279 b) (vigor 1900-01-01), counted back. -/
def consultOk (i cons consEnd : Nat) : Prop := addWD (i - 1) 10 < cons ∧ cons ≤ consEnd

/-- For a consultation on Friday 27 March 2026, information given on Sunday the 15th is too late
and on Friday the 13th is in time. -/
example :
    let consulta := dn 2026 3 27
    ¬ consultOk (dn 2026 3 15) consulta consulta ∧
    consultOk (dn 2026 3 13) consulta consulta := by unfold consultOk; decide

theorem addWD_mono (n a b : Nat) (h : a ≤ b) : addWD n a ≤ addWD n b := by
  obtain ⟨d, rfl⟩ : ∃ d, b = a + d := ⟨b - a, by omega⟩
  rw [addWD_add]; have := addWD_ge (addWD n a) d; omega

theorem next1_mono (a b : Nat) (hab : a ≤ b) : next1 a ≤ next1 b := by
  rcases Nat.lt_or_ge (a + 2) b with h | h
  · have := next1_gt b
    have : next1 a ≤ a + 3 := by unfold next1; split <;> (try split) <;> omega
    omega
  · unfold next1 isWD
    split <;> split <;> (try split) <;> (try split) <;> simp_all <;> omega

theorem addWD_base_mono (m n k : Nat) (h : m ≤ n) : addWD m k ≤ addWD n k := by
  induction k with
  | zero => simpa [addWD]
  | succ k ih =>
    simp only [addWD]
    exact next1_mono _ _ ih

theorem transfer_lead_time_consult (i cons consEnd : Nat) (h : consultOk i cons consEnd) :
    i + 21 ≤ earliestTransfer consEnd := by
  unfold consultOk at h; unfold earliestTransfer
  have h10 : i - 1 + 12 ≤ addWD (i - 1) 10 := by
    rw [show (10:Nat) = 5 + 5 from rfl, addWD_add_five (i - 1) 5 (by omega)]
    have := (addWD_five_le (i - 1)).1; omega
  have := addWD_base_mono (i + 12) consEnd 7 (by omega)
  -- 7 working days from any day span ≥ 9 calendar days
  have h79 : i + 12 + 9 ≤ addWD (i + 12) 7 := by
    rw [show (7:Nat) = 2 + 5 from rfl, addWD_add_five _ 2 (by omega)]
    have := addWD_ge (i + 12) 2; omega
  omega

/-- Joint liability of the transferor: 2 years (months).
Source: Lei 7/2009 [anexo] art. 285 n.º 6 (vigor 2023-05-01) "vencidos até à data da transmissão, cessão
ou reversão, durante os dois anos subsequentes a esta" -/
def jointLiabilityMonths : Nat := 24

/-- Representatives of an incorporated unit stay 2 months, + 2 if the election is annulled.
Source: Lei 7/2009 [anexo] art. 287 n.º 2 (vigor 1900-01-01) "continua em funções por um período de dois
meses a contar da transmissão ... ou, ainda, por mais dois meses, se a eleição for anulada" -/
def repsStayMonths (annulled : Bool) : Nat := if annulled then 4 else 2

/-! ## 7. Absences (arts. 248.º – 257.º) -/

inductive Deceased | spouseChild | firstDegree | other
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 251 n.º 1 (vigor 1900-01-01) "a) Até 20 dias consecutivos ... b) Até
cinco dias consecutivos ... c) Até dois dias consecutivos" -/
def bereavementDays : Deceased → Nat
  | .spouseChild => 20 | .firstDegree => 5 | .other => 2

/-- Source: Lei 7/2009 [anexo] art. 252 n.ºs 1, 3 (vigor 2023-05-01) "até 15 dias por ano"; "acrescem 15
dias por ano, no caso de ... pessoa com deficiência ou doença crónica, que seja cônjuge" -/
def familyAssistDays (disabledSpouse : Bool) : Nat := 15 + if disabledSpouse then 15 else 0

/-- Source: Lei 7/2009 [anexo] art. 249 n.º 2 g) (vigor 2023-05-01) "até quatro horas por trimestre, por
cada um" — minutes per year for `k` children. -/
def schoolMinutesYear (k : Nat) : Nat := 4 * 60 * 4 * k

/-- Source: Lei 7/2009 [anexo] art. 253 n.º 1 (vigor 1900-01-01) "com a antecedência mínima de cinco dias" -/
def absenceNoticeDays : Nat := 5

/-- Unpaid days of absences under 249.º n.º 2 f) and l): pay is lost beyond 30 days per year.
Source: Lei 7/2009 [anexo] art. 255 n.º 2 d) (vigor 1900-01-01) "As previstas nas alíneas f) e l) do n.º 2
do artigo 249.º quando excedam 30 dias por ano" -/
def unpaidDays255 (days : Nat) : Nat := days - 30

/-- Rest days: weekends plus holidays `hol`. -/
def isRest (hol : List Nat) (n : Nat) : Bool := !isWD n || hol.contains n

/-- Run of consecutive rest days after day `a` (fuel `f`). -/
def runAfter (hol : List Nat) (a : Nat) : Nat → Nat
  | 0 => 0
  | f+1 => if isRest hol (a+1) then 1 + runAfter hol (a+1) f else 0

/-- Run of consecutive rest days before day `a` (fuel `f`). -/
def runBefore (hol : List Nat) (a : Nat) : Nat → Nat
  | 0 => 0
  | f+1 => if 0 < a ∧ isRest hol (a-1) = true then 1 + runBefore hol (a-1) f else 0

/-- Pay loss (days) for an unjustified full-day absence on working day `a`, reading "all the adjacent
rest days" (the plural of the text).
Source: Lei 7/2009 [anexo] art. 256 n.º 3 (vigor 1900-01-01) "o período de ausência a considerar para
efeitos da perda de retribuição ... abrange os dias ou meios-dias de descanso ou feriados imediatamente
anteriores ou posteriores ao dia de falta" -/
def lossRun (hol : List Nat) (a : Nat) : Nat := 1 + runBefore hol a 7 + runAfter hol a 7

/-- Alternative reading: only the single adjacent day on each side. -/
def lossSingle (hol : List Nat) (a : Nat) : Nat :=
  1 + (if 0 < a ∧ isRest hol (a-1) = true then 1 else 0) + (if isRest hol (a+1) then 1 else 0)

theorem isRest_nil_shift (n : Nat) : isRest [] (n+7) = isRest [] n := by
  simp [isRest, isWD_shift]

theorem runAfter_shift (a f : Nat) : runAfter [] (a+7) f = runAfter [] a f := by
  induction f generalizing a with
  | zero => rfl
  | succ f ih =>
    simp only [runAfter]
    rw [show a + 7 + 1 = (a+1) + 7 by omega, isRest_nil_shift, ih]

theorem runBefore_shift (a f : Nat) (ha : f ≤ a) : runBefore [] (a+7) f = runBefore [] a f := by
  induction f generalizing a with
  | zero => rfl
  | succ f ih =>
    simp only [runBefore]
    rw [show a + 7 - 1 = (a-1) + 7 by omega, isRest_nil_shift, ih (a-1) (by omega)]
    have h0 : 0 < a := by omega
    simp [h0]

theorem loss_shift (a : Nat) (ha : 7 ≤ a) : lossRun [] (a+7) = lossRun [] a ∧
    lossSingle [] (a+7) = lossSingle [] a := by
  constructor
  · unfold lossRun; rw [runBefore_shift a 7 ha, runAfter_shift]
  · unfold lossSingle
    rw [show a + 7 - 1 = (a-1) + 7 by omega, show a + 7 + 1 = (a+1) + 7 by omega,
      isRest_nil_shift, isRest_nil_shift]
    have h0 : 0 < a := by omega
    simp [h0]

theorem loss_reduce (a : Nat) (ha : 7 ≤ a) :
    lossRun [] a = lossRun [] (a % 7 + 7) ∧ lossSingle [] a = lossSingle [] (a % 7 + 7) := by
  obtain ⟨q, hq⟩ : ∃ q, a = (a % 7 + 7) + 7 * q := ⟨a / 7 - 1, by omega⟩
  suffices ∀ q, lossRun [] ((a % 7 + 7) + 7 * q) = lossRun [] (a % 7 + 7) ∧
      lossSingle [] ((a % 7 + 7) + 7 * q) = lossSingle [] (a % 7 + 7) by
    rw [hq]; simpa using this q
  intro q
  induction q with
  | zero => simp
  | succ q ih =>
    rw [show a % 7 + 7 + 7 * (q+1) = (a % 7 + 7 + 7 * q) + 7 by omega]
    have := loss_shift (a % 7 + 7 + 7 * q) (by omega)
    exact ⟨this.1.trans ih.1, this.2.trans ih.2⟩

/-- **Finding.** Weekends only: the loss is at most 3 days, exactly 3 iff the absence is on a Monday
(weekday 0) or Friday (weekday 4); the one-adjacent-day reading then gives only 2. -/
theorem loss_weekend (a : Nat) (ha : 7 ≤ a) (hw : isWD a = true) :
    lossRun [] a ≤ 3 ∧ (lossRun [] a = 3 ↔ ((a+2) % 7 = 0 ∨ (a+2) % 7 = 4)) ∧
    (lossRun [] a ≠ lossSingle [] a ↔ ((a+2) % 7 = 0 ∨ (a+2) % 7 = 4)) := by
  obtain ⟨h1, h2⟩ := loss_reduce a ha
  rw [h1, h2]
  have hr : a % 7 < 7 := Nat.mod_lt _ (by decide)
  have hm : (a + 2) % 7 = (a % 7 + 7 + 2) % 7 := by omega
  have hw' : isWD (a % 7 + 7) = true := by unfold isWD at *; rw [← hm]; exact hw
  rw [hm]
  have key : ∀ r, r < 7 → isWD (r + 7) = true →
      (lossRun [] (r+7) ≤ 3 ∧ (lossRun [] (r+7) = 3 ↔ ((r+7+2) % 7 = 0 ∨ (r+7+2) % 7 = 4)) ∧
      (lossRun [] (r+7) ≠ lossSingle [] (r+7) ↔ ((r+7+2) % 7 = 0 ∨ (r+7+2) % 7 = 4))) := by
    decide
  exact key _ hr hw'

theorem loss_weekend_le3 (a : Nat) (ha : 7 ≤ a) (hw : isWD a = true) : lossRun [] a ≤ 3 :=
  (loss_weekend a ha hw).1

theorem loss_eq3_iff (a : Nat) (ha : 7 ≤ a) (hw : isWD a = true) :
    lossRun [] a = 3 ↔ ((a+2) % 7 = 0 ∨ (a+2) % 7 = 4) := (loss_weekend a ha hw).2.1

theorem readings_differ_iff (a : Nat) (ha : 7 ≤ a) (hw : isWD a = true) :
    lossRun [] a ≠ lossSingle [] a ↔ ((a+2) % 7 = 0 ∨ (a+2) % 7 = 4) := (loss_weekend a ha hw).2.2

/-- Thursday 24-12-2026, before the Friday holiday: 4 days lost (2 under the single-day reading). -/
theorem loss_christmas_2026 :
    lossRun holXmas2026 (dn 2026 12 24) = 4 ∧ lossSingle holXmas2026 (dn 2026 12 24) = 2 := by
  constructor <;> decide

/-- Just cause by unjustified absences.
Source: Lei 7/2009 [anexo] art. 351 n.º 2 g) (vigor 1900-01-01) "cujo número atinja, em cada ano civil,
cinco seguidas ou 10 interpoladas" -/
def justCauseConsecutive : Nat := 5

/-- Longest run of consecutive "faltas" if rest days adjacent to absences are counted as faltas
(the 256.º n.º 3 extension read beyond "para efeitos da perda de retribuição"): days `a..b` all
absences or rest days, with absences in `abs`. -/
def extendedRun (hol abs : List Nat) (a b : Nat) : Bool :=
  (List.range (b + 1 - a)).all (fun i => abs.contains (a+i) || isRest hol (a+i))

/-- Holidays 1-12-2025 (Monday) and 8-12-2025.
Source: Lei 7/2009 [anexo] art. 234 n.º 1 (vigor 2016-04-02) "1 de Dezembro, 8 de Dezembro" -/
def holDec2025 : List Nat := [dn 2025 12 1, dn 2025 12 8]

/-- **Finding.** Two absences (Friday 28-11-2025 and Tuesday 2-12-2025) form 5 consecutive days under
the extended count — enough for 351.º n.º 2 g) — though only 2 working days were missed. -/
theorem extended_count_just_cause :
    extendedRun holDec2025 [dn 2025 11 28, dn 2025 12 2] (dn 2025 11 28) (dn 2025 12 2) = true ∧
    dn 2025 12 2 + 1 - dn 2025 11 28 = justCauseConsecutive := by
  constructor <;> decide

/-- Late arrival (minutes): minutes of the day the employer may refuse (`half` = the part of the normal
period concerned, `day` = whole normal period).
Source: Lei 7/2009 [anexo] art. 256 n.º 4 (vigor 1900-01-01) "a) Sendo superior a sessenta minutos e para
início do trabalho diário, o empregador pode não aceitar a prestação de trabalho durante todo o período
normal de trabalho; b) Sendo superior a trinta minutos, o empregador pode não aceitar a prestação de
trabalho durante essa parte do período normal de trabalho." -/
def refusable (half day late : Nat) : Nat :=
  if 60 < late then day else if 30 < late then half else late

theorem late_cliff (half day : Nat) :
    refusable half day 61 - refusable half day 60 = day - half ∧ refusable half day 61 = day := by
  unfold refusable; simp

/-! ## 8. Minimum wage: in-kind payments, reductions, deductions -/

/-- Reduced-capacity reduction of the RMMG, milli-percent; `c` = coefficient of effective capacity
(100 % = 100000).
Source: Lei 7/2009 [anexo] art. 275 n.º 1 b) (vigor 1900-01-01) "a redução correspondente à diferença
entre a capacidade plena para o trabalho e o coeficiente de capacidade efectiva para a actividade
contratada, se a diferença for superior a 10 %, com o limite de 50 %" -/
def reduction275 (c : Int) : Int :=
  if 100000 - c > 10000 then min (100000 - c) 50000 else 0

/-- Trainee reduction: 20 %. Source: Lei 7/2009 [anexo] art. 275 n.º 1 a) (vigor 1900-01-01)
"Praticante, aprendiz, estagiário ou formando em situação de formação certificada, 20 %" -/
def traineeReduction : Int := 20000

/-- Max duration (months) of the trainee reduction.
Source: Lei 7/2009 [anexo] art. 275 n.ºs 2–3 (vigor 1900-01-01) "não é aplicável por período superior a um
ano"; "reduzido a seis meses no caso de trabalhador habilitado com curso técnico-profissional" -/
def traineeMonths (qualified : Bool) : Nat := if qualified then 6 else 12

/-- Floor in units of 10⁻⁵ cent: RMMG × (100 % − reduction). -/
def floor275 (R c : Int) : Int := R * (100000 - reduction275 c)

theorem rmmg275_mono (R c1 c2 : Int) (hR : 0 ≤ R) (h : c1 ≤ c2) :
    floor275 R c1 ≤ floor275 R c2 := by
  unfold floor275 reduction275
  apply Int.mul_le_mul_of_nonneg_left _ hR
  split <;> split <;> omega

/-- **Finding.** A cliff of more than 10 % of the RMMG at a 90 % coefficient. -/
theorem rmmg275_cliff (R : Int) (hR : 0 < R) :
    floor275 R 90000 - floor275 R 89999 > R * 10000 := by
  simp only [floor275, reduction275]
  have e1 : (100000 : Int) - 90000 > 10000 ↔ False := by decide
  have e2 : (100000 : Int) - 89999 > 10000 := by decide
  rw [if_neg (by decide), if_pos e2]
  have e3 : min ((100000 : Int) - 89999) 50000 = 10001 := by decide
  rw [e3]; omega

/-- The reduced RMMG is never below pay proportional to capacity, and never below 50 %. -/
theorem rmmg275_ge_capacity (R c : Int) (hR : 0 ≤ R) (hc : c ≤ 100000) :
    R * c ≤ floor275 R c ∧ R * 50000 ≤ floor275 R c := by
  unfold floor275 reduction275
  constructor <;> apply Int.mul_le_mul_of_nonneg_left _ hR <;> split <;> omega

/-- In-kind caps relative to the (possibly reduced) RMMG `B`, in milli-percent.
Source: Lei 7/2009 [anexo] art. 274 n.º 2 (vigor 1900-01-01) "a) 35 % para a alimentação completa; b) 15 %
para a alimentação constituída por uma refeição principal; c) 12 % para o alojamento do trabalhador;
d) 27,36 (euro) por divisão assoalhada para a habitação do trabalhador e seu agregado familiar; e) 50 % para
o total das prestações em espécie" -/
def capFullFood : Int := 35000
def capOneMeal : Int := 15000
def capLodging : Int := 12000
def capPerRoomCents : Int := 2736
def capTotal : Int := 50000

/-- In-kind package (cents): food (full or one meal), lodging, housing with `rooms` rooms. -/
structure InKind where
  fullFood : Bool
  food : Int
  lodging : Int
  rooms : Int
  housing : Int

def InKind.itemsOk (B : Int) (k : InKind) : Prop :=
  0 ≤ k.food ∧ 100000 * k.food ≤ B * (if k.fullFood then capFullFood else capOneMeal) ∧
  0 ≤ k.lodging ∧ 100000 * k.lodging ≤ B * capLodging ∧
  0 ≤ k.housing ∧ k.housing ≤ k.rooms * capPerRoomCents

def InKind.total (k : InKind) : Int := k.food + k.lodging + k.housing

/-- **Finding.** Without housing (d)), the 50 % cap e) is never binding (35 % + 12 % = 47 %). -/
theorem inkind_cap_e_slack (B : Int) (hB : 0 ≤ B) (k : InKind) (h : k.itemsOk B) (hh : k.housing = 0) :
    100000 * k.total ≤ B * 47000 := by
  unfold InKind.itemsOk at h; unfold InKind.total
  obtain ⟨_, hf, _, hl, _, _⟩ := h
  have : B * (if k.fullFood then capFullFood else capOneMeal) ≤ B * 35000 := by
    apply Int.mul_le_mul_of_nonneg_left _ hB; split <;> simp [capFullFood, capOneMeal]
  simp only [capLodging] at hl
  omega

/-- With housing the cap can bind: RMMG 870 € (illustrative value), full food + 5 rooms. -/
theorem inkind_cap_e_binds :
    let k : InKind := ⟨true, 30450, 0, 5, 5 * 2736⟩
    k.itemsOk 87000 ∧ 100000 * k.total > 87000 * capTotal := by
  refine ⟨⟨?_, ?_, ?_, ?_, ?_, ?_⟩, ?_⟩ <;> decide

/-- Deductions ≤ 1/6 of the retribution.
Source: Lei 7/2009 [anexo] art. 279 n.º 3 (vigor 1900-01-01) "não podem exceder, no seu conjunto, um sexto
da retribuição" -/
def deductionsOk (ret ded : Int) : Prop := 0 ≤ ded ∧ 6 * ded ≤ ret

/-- **Finding.** Cash actually paid ≥ 1/3 of the retribution when in-kind ≤ 50 % and deductions
≤ 1/6; with the maximum 275.º reduction, ≥ 1/6 of the full RMMG. The 274.º n.º 2 e) cap is relative to
the RMMG, so `2 * inkind ≤ ret` holds whenever `ret` ≥ the applicable RMMG. The 279.º n.º 2 a)
discounts (State, social security, court orders) are outside the 1/6 cap and not included in `ded`. -/
theorem cash_floor (ret inkind ded : Int) (hk : 2 * inkind ≤ ret) (hd : deductionsOk ret ded) :
    ret ≤ 3 * (ret - inkind - ded) := by
  unfold deductionsOk at hd; omega

theorem cash_floor_abs (R ret inkind ded : Int) (hret : R ≤ 2 * ret)
    (hk : 2 * inkind ≤ ret) (hd : deductionsOk ret ded) : R ≤ 6 * (ret - inkind - ded) := by
  unfold deductionsOk at hd; omega

/-! ## 9. Holidays: marking and closure (arts. 241.º – 242.º) -/

/-- Source: Lei 7/2009 [anexo] art. 241 n.º 8 (vigor 1900-01-01) "desde que sejam gozados, no mínimo, 10
dias úteis consecutivos"; n.º 3 "entre 1 de Maio e 31 de Outubro"; n.º 9 "até 15 de Abril de cada ano" -/
def minBlockWD : Nat := 10

/-- Number of working days among the `len` days starting at `a`. -/
def countWD (hol : List Nat) (a len : Nat) : Nat :=
  ((List.range len).filter (fun i => isWD (a+i) && !hol.contains (a+i))).length

theorem countWD_shift (a len : Nat) : countWD [] (a+7) len = countWD [] a len := by
  unfold countWD
  have : (fun i => isWD (a + 7 + i) && !([] : List Nat).contains (a + 7 + i)) =
      (fun i => isWD (a + i) && !([] : List Nat).contains (a + i)) := by
    funext i; rw [show a + 7 + i = (a + i) + 7 by omega, isWD_shift]; simp
  rw [this]

theorem countWD_reduce (a len : Nat) : countWD [] a len = countWD [] (a % 7) len := by
  suffices ∀ q, countWD [] (a % 7 + 7 * q) len = countWD [] (a % 7) len by
    rw [show a = a % 7 + 7 * (a / 7) by omega]; simpa using this (a / 7)
  intro q; induction q with
  | zero => simp
  | succ q ih => rw [show a % 7 + 7 * (q+1) = (a % 7 + 7 * q) + 7 by omega, countWD_shift, ih]

/-- Summer closure, up to 15 consecutive days.
Source: Lei 7/2009 [anexo] art. 242 n.º 1 a) (vigor 2012-08-01) "Até quinze dias consecutivos entre 1 de
Maio e 31 de Outubro" -/
def summerClosureDays : Nat := 15

/-- Christmas closure: 5 working days. Source: Lei 7/2009 [anexo] art. 242 n.º 2 a) (vigor 2012-08-01)
"Durante cinco dias úteis consecutivos na época de férias escolares do Natal" -/
def xmasClosureWD : Nat := 5

/-- **Finding.** A 15-day closure always uses 10 or 11 working days (no holidays). -/
theorem wd_in_15_days (a : Nat) :
    10 ≤ countWD [] a summerClosureDays ∧ countWD [] a summerClosureDays ≤ 11 := by
  rw [countWD_reduce]
  have : a % 7 < 7 := Nat.mod_lt _ (by decide)
  have key : ∀ r, r < 7 → 10 ≤ countWD [] r 15 ∧ countWD [] r 15 ≤ 11 := by decide
  exact key _ this

/-- With 15 August 2025 (Friday) inside a closure from Saturday 9 to Saturday 23 August: 9 days. -/
theorem closure_aug15_2025 :
    countWD [dn 2025 8 15] (dn 2025 8 9) summerClosureDays = 9 ∧ 9 < minBlockWD := by
  constructor <;> decide

/-- Bridge day: between a Tuesday/Thursday holiday and the weekly rest (Saturday/Sunday rest).
Source: Lei 7/2009 [anexo] art. 242 n.º 2 b) (vigor 2012-08-01) "Um dia que esteja entre um feriado que
ocorra à terça-feira ou quinta-feira e um dia de descanso semanal" -/
def isBridgeHoliday (h : Nat) : Bool := (h + 2) % 7 == 1 || (h + 2) % 7 == 3

/-- **Finding.** Corpus Christi (Easter Sunday + 60 days) is always a Thursday: a bridge holiday. -/
theorem corpus_christi_bridge (easter : Nat) (hs : (easter + 2) % 7 = 6) :
    isBridgeHoliday (easter + 60) = true ∧ (easter + 60 + 2) % 7 = 3 := by
  simp [isBridgeHoliday]; omega

/-- The 10 fixed-date mandatory holidays of year `y`.
Source: Lei 7/2009 [anexo] art. 234 n.º 1 (vigor 2016-04-02) "1 de Janeiro, ... 25 de Abril, 1 de Maio,
10 de Junho, 15 de Agosto, 5 de Outubro, 1 de Novembro, 1, 8 e 25 de Dezembro" -/
def fixedHolidays (y : Nat) : List Nat :=
  [dn y 1 1, dn y 4 25, dn y 5 1, dn y 6 10, dn y 8 15, dn y 10 5, dn y 11 1, dn y 12 1, dn y 12 8,
   dn y 12 25]

def fixedBridges (y : Nat) : Nat := (fixedHolidays y).countP (fun h => isBridgeHoliday h)

/-- Over the full 28-year Gregorian cycle 2001–2028, at most 4 fixed holidays fall on Tue/Thu. -/
theorem fixed_bridges_le4 : ∀ i, i < 28 → fixedBridges (2001 + i) ≤ 4 := by decide

/-- Annual leave: 22 working days (restated). Source: Lei 7/2009 [anexo] art. 238 n.º 1 (vigor 2012-08-01)
"O período anual de férias tem a duração mínima de 22 dias úteis." -/
def annualLeaveWD : Nat := 22

/-- **Finding.** Summer (≤ 11 WD) + Christmas (5 WD) + bridges (≤ 4 fixed + Corpus Christi) closures
imposed without IRCT never exceed the 22 working days of leave (for 2001–2028), counting only the
mandatory holidays of 234.º. -/
theorem closures_fit_leave (a i : Nat) (hi : i < 28) :
    countWD [] a summerClosureDays + xmasClosureWD + (fixedBridges (2001 + i) + 1) ≤ annualLeaveWD := by
  have := (wd_in_15_days a).2; have := fixed_bridges_le4 i hi
  unfold xmasClosureWD annualLeaveWD; omega

/-- …but not if the optional holidays of 235.º n.º 1 (Carnival Tuesday — always a bridge — and a
municipal holiday on a Tuesday/Thursday), observable by mere contract, count as "feriado" for
242.º n.º 2 b): in 2008 (4 fixed bridges) a 15-day closure from Monday 7-7-2008 brings the total to 23.
Source: Lei 7/2009 [anexo] art. 235 n.º 1 (vigor 1900-01-01) "podem ser observados a título de feriado,
mediante instrumento de regulamentação colectiva de trabalho ou contrato de trabalho, a terça-feira de
Carnaval e o feriado municipal da localidade" -/
theorem closures_optional_exceed :
    countWD [] (dn 2008 7 7) summerClosureDays + xmasClosureWD + (fixedBridges 2008 + 1 + 2) = 23 ∧
    annualLeaveWD < 23 := by
  decide

/-! ## 10. Overtime record (art. 231.º) -/

/-- Overtime premium (milli-percent of hourly pay) for `h` whole hours in one day, first 100 h band.
Source: Lei 7/2009 [anexo] art. 268 n.º 1 (vigor 2023-05-01) "a) 25 % pela primeira hora ou fração desta e
37,5 % por hora ou fração subsequente, em dia útil; b) 50 % por cada hora ou fração, em dia de descanso
semanal" (restated; see `Tempo`). Returns total pay (100 % + premium). -/
def otPay (restDay : Bool) (h : Nat) : Nat :=
  if restDay then 150000 * h else if h = 0 then 0 else 125000 + 137500 * (h - 1)

/-- Daily overtime limits (restated; see `Tempo`).
Source: Lei 7/2009 [anexo] art. 228 n.º 1 d)–e) (vigor 1900-01-01) "Em dia normal de trabalho, duas horas";
"Em dia de descanso semanal ... um número de horas igual ao período normal de trabalho diário" -/
def otDailyMax (restDay : Bool) (pntHours : Nat) : Nat := if restDay then pntHours else 2

/-- Entitlement when the record is missing: 2 hours of overtime pay per day.
Source: Lei 7/2009 [anexo] art. 231 n.º 5 (vigor 1900-01-01) "confere ao trabalhador, por cada dia em que
tenha prestado actividade fora do horário de trabalho, o direito a retribuição correspondente a duas horas
de trabalho suplementar" -/
def recordSanction (restDay : Bool) : Nat := otPay restDay 2

/-- Signed record within 15 days. Source: Lei 7/2009 [anexo] art. 231 n.º 3 (vigor 1900-01-01) "a empresa
dispor do registo visado no prazo de 15 dias a contar da prestação" -/
def recordSignedDays : Nat := 15

/-- **Finding.** On working days the "replacing" reading never hurts the worker (the 2 h cap). -/
theorem sanction_ge_actual_workday (h : Nat) (hh : h ≤ otDailyMax false 8) :
    otPay false h ≤ recordSanction false := by
  unfold otDailyMax at hh; simp at hh
  unfold recordSanction otPay; simp; split <;> omega

/-- …but on a rest day with an 8-hour normal period it could pay 4 × less than due. -/
theorem sanction_replace_rest_day (h : Nat) :
    recordSanction true < otPay true h ↔ 2 < h := by
  unfold recordSanction otPay; simp; omega

theorem sanction_rest_ratio : 4 * recordSanction true = otPay true (otDailyMax true 8) := by decide

/-! ## 11. Fixed-term contracts (arts. 147.º – 149.º) -/

/-- Source: Lei 7/2009 [anexo] art. 148 n.º 1 (vigor 2019-10-01) "não pode ser superior a dois anos"
(restated; months). -/
def maxTermMonths : Nat := 24

/-- Source: Lei 7/2009 [anexo] art. 149 n.º 4 (vigor 2019-10-01) "pode ser renovado até três vezes e a
duração total das renovações não pode exceder a do período inicial daquele" -/
def renewalsOk (initial : Nat) (rs : List Nat) : Prop :=
  rs.length ≤ 3 ∧ rs.sum ≤ initial ∧ initial + rs.sum ≤ maxTermMonths

/-- **Finding.** With equal-length renewals (149.º n.º 2 default) at most one renewal is possible. -/
theorem sum_replicate' (k p : Nat) : (List.replicate k p).sum = k * p := by
  induction k with
  | zero => simp
  | succ k ih => simp [List.replicate_succ, ih, Nat.succ_mul]; omega

theorem equal_renewals_iff (p k : Nat) (hp : 0 < p) :
    renewalsOk p (List.replicate k p) ↔ (k ≤ 1 ∧ p + k * p ≤ 24) := by
  unfold renewalsOk maxTermMonths
  simp only [List.length_replicate, sum_replicate']
  constructor
  · rintro ⟨h1, h2, h3⟩
    refine ⟨?_, h3⟩
    rcases Nat.lt_or_ge k 2 with hk | hk
    · omega
    · have : 2 * p ≤ k * p := Nat.mul_le_mul_right p hk
      omega
  · rintro ⟨h1, h3⟩
    refine ⟨by omega, ?_, h3⟩
    rcases Nat.lt_or_ge k 1 with hk | hk
    · have : k = 0 := by omega
      subst this; simp
    · have : k = 1 := by omega
      subst this; simp

theorem max_total_duration (p : Nat) (rs : List Nat) (h : renewalsOk p rs) :
    p + rs.sum ≤ min (2 * p) 24 := by
  unfold renewalsOk maxTermMonths at h; omega

theorem max_total_attained (p : Nat) (hp : p ≤ 24) :
    renewalsOk p [min p (24 - p)] ∧ p + [min p (24 - p)].sum = min (2 * p) 24 := by
  unfold renewalsOk maxTermMonths; simp; omega

/-- Contracts under 6 months outside 140.º n.º 2 a)–g) are deemed to last 6 months.
Source: Lei 7/2009 [anexo] art. 148 n.º 3 (vigor 2019-10-01) "o contrato considera-se celebrado pelo prazo
de seis meses desde que corresponda à satisfação de necessidades temporárias da empresa" -/
def deemedInitial (allowedShort : Bool) (p : Nat) : Nat := if allowedShort || 6 ≤ p then p else 6

/-- The deeming rule can double the maximum total duration reachable with renewals. -/
theorem deeming_raises_max (p : Nat) (hp : p < 6) :
    min (2 * deemedInitial false p) 24 = 12 ∧ min (2 * p) 24 < 12 := by
  unfold deemedInitial; simp; split <;> omega

/-- Termo incerto: at most 4 years; conversion if work continues 15 days after the term.
Source: Lei 7/2009 [anexo] art. 148 n.º 5 (vigor 2019-10-01) "não pode ser superior a quatro anos";
art. 147 n.º 2 c) (vigor 1900-01-01) "decorridos 15 dias após a verificação do termo" -/
def maxIncertoMonths : Nat := 48
def convertsIncerto (termDay lastWorkDay : Nat) : Bool := termDay + 15 < lastWorkDay

end Law.Trabalho.Cessacao
