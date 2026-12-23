import Law.Common

/-!
# Counting of legal periods: Código Civil, CPA and CPC regimes, and the judicial calendar

## 1. What is formalized (all text from `data/dre.sqlite3`)
* **CC regime** — DL 47344/1966 [anexo] art. 279 b)–e) and art. 296 (vigor 1900-01-01): start day
  excluded (b); months/years end on the corresponding day or the last day of the month (c,
  `addMonths`); "8 / 15 dias" are one / two weeks and 24 / 48 h are 1 / 2 days (d, `ccEff`); an
  end on Sunday or holiday moves to the first *dia útil*, with judicial holidays equated to
  Sundays for acts in court (e: `ccEnd` reading R1, `ccEndR2` reading R2, `ccEndJuizo`).
* **CPA regime** — DL 4/2015 [anexo] art. 86–88 (vigor 1900-01-01): general period of 10 days
  (86); start day excluded, suspension on Saturdays, Sundays and holidays, except for periods "em
  mais de seis meses", transfer of an end on a day the service is closed incl. tolerância de ponto
  (87 b)–g), `cpaEnd`); dilação of 5 / 15 / 30 days, 30 for untranslated notifications, none for
  electronic acts (88, `dilA`/`dilB`).
* **CPC regime** — Lei 41/2013 [anexo] art. 138–139 (vigor 1900-01-01): continuous, suspended in
  judicial holidays unless ≥ 6 months or urgent, transfer of an end on a closed day (138,
  `cpcEnd`); late practice within the "três primeiros dias úteis" against a multa of 10 / 25 / 40 %
  of the taxa de justiça capped at ½ / 3 / 7 UC, +25 % if unpaid (139 n.ºs 5–6, `multa`,
  `graceA`/`graceB`). (DL 78/1987 [corpo] art. 104 n.º 1 sends CPP periods to the CPC.)
* **Calendar** — judicial holidays: Lei 62/2013 [decreto] art. 28 (vigor 1900-01-01) (`ferias`);
  compulsory holidays: Lei 7/2009 [anexo] art. 234 n.º 1 (vigor 2016-04-02) (`holiday`), with Easter
  by the Gregorian computus (`easter`).
* **8 and 15 days** — the rules of CC art. 279 apply only in doubt («À fixação do termo são
  aplicáveis, em caso de dúvida, as seguintes regras»), and art. 296 extends them to the periods
  fixed by law only «na falta de disposição especial em contrário». So there are two possible
  counts: to the letter (8 and 15 days), and by d), «É havido, respectivamente, como prazo de uma ou
  duas semanas o designado por oito ou quinze dias» (7 and 14 days). They are one day apart, before
  the transfer of e). `ccEff`, `ccEnd`, `ccEndR2` and `ccEndJuizo` follow d). A module of
  `Law/Acts/` that counts 8 or 15 days to the letter follows the other count; that alone is neither
  an error nor a finding.
* **Windows before a date** — an advance notice or a window in months («nos seis meses anteriores»)
  is to be counted back from the reference date, with `mesesAntes`; some modules of `Law/Acts/`
  still count it forward from the fact. For the windows in years counted forward the result differs
  only when one of the two dates is 29 February and the other is 28 February of a common year; which
  one is the reference date depends on whether the day of the limit is included. That alone does not
  call for a correction of each module.
Day counting is generic: `addC c s k` is the day of the `k`-th day of kind `c` after `s`, `roll o e`
the first day ≥ `e` of kind `o`; every regime is parametric in a calendar `Cal` (holidays, judicial
holidays, tolerância de ponto), so the general theorems hold for **every** calendar (municipal
holidays, ad-hoc closures, …); `pt` is the national calendar. Days are `Date.toDays` numbers.

## 2. FINDINGS
* `cpa_weekend_floor`, `bizW_bounds`: under CPA 87 c), `n ≥ 1` days always take at least
  `n + 2⌊(n−1)/5⌋` calendar days for every start and every holiday calendar, and with weekends only
  exactly between that and +2 — the worst-case divergence from the CC count of the same nominal
  `n` grows by 2 days per 5. `cpa_general_two_weeks`: the CPA general 10-day period is exactly
  two calendar weeks from any weekday (12–14 days from any day) absent holidays.
* `cpa_transfer_idle`: for business-day periods, CPA 87 f) (transfer of the end to the next open
  day) is redundant unless there is a tolerância de ponto (87 g)).
* `cpa_cliff`, `cpa_cliff_180_185`: if CPA 87 d) "mais de seis meses" is read as a *duration*,
  the regime is not monotone: "180 dias" (business days) end after "185 dias" (continuous) for every
  start and calendar. `cpa_365_days_vs_year`: if it is read as "expressed in months/years",
  "365 dias" end ≥ 143 days after "um ano". Either reading is incoherent somewhere.
* `six_months_span` (∀ valid dates): six months under CC 279 c) span 181–184 days, so a period of
  180 days is never and 185 days always "six months or more", while 181–184 days is start-dependent
  (`day_vs_month_indeterminate`); CPA 87 d) (">") and CPC 138 n.º 1 ("≥") split exactly at
  "seis meses"; `one_year_le`; `addMonths_not_additive`.
* `cpc_cliff_2027`: CPC 138 n.º 1 cliff — for every start in 2027, "180 dias" (suspended in
  judicial holidays) end ≥ 8 days after "6 meses" (continuous).
* `ccEnd_mono` vs `ccR2_not_mono`: CC 279 e) is monotone in the period if *dia útil* in its
  destination means "not Sunday nor holiday" (R1); if it means "business day" (R2) a longer period
  can end earlier (10 vs 11 days from 15 Dec 2026: Mon 28 vs Sat 26 Dec). R1 is the coherent reading.
* `ccEnd_15_eq_14` vs `cpa_weekend_floor`: under CC "15 dias" = "14 dias"; under CPA "15 dias" are
  ≥ 21 calendar days.
* `divergence_10`, `divergence_10_tight`: for "10 dias" and every start in 2027, CPA ends 2–8 days
  after CC, CPC 0–49 days after CC, and CPC between 8 days before and 45 days after CPA (both
  bounds attained): neither the CPA nor the CPC regime dominates the other.
* `cpc_susp_ge_cont`, `cpc_no_ferias`, `cpc_ge`: suspension only lengthens; without judicial
  holidays it is idle. `cpc_end_in_ferias`: CPC 138 n.º 2 can transfer the end of a suspended period
  *into* judicial holidays (Sat 15 Jul 2028 → Mon 17 Jul 2028).
* `grace_A_le_B`, `grace_gap`: the reading of "dias úteis" in CPC 139 n.º 5 matters by up to 45
  days (15 Jul 2026: window ends 20 Jul vs 3 Sep).
* `multa_mono_day`, `multa_ratio`, `multa_ratio_tight`, `multa_cap_binds`, `multaPenal_max`: the
  multa never decreases with the day; the 3rd-day multa is 4× to 14× the 1st-day one (both tight);
  the caps bind above 5 / 12 / 17,5 UC of taxa; with the n.º 6 penalty the maximum is 8,75 UC.
* `dil_readings`, `dil_max_gap`: CPA 88 n.º 4 read cumulatively vs absorbing differs by exactly
  the n.º 1 dilação (up to 30 days: 60 vs 30 for an untranslated notification outside Europe).
* Calendar: `ferias_69` (69 days of judicial holidays every year 2025–2074; the Easter period never
  overlaps the others), `holiday_collisions` / `collision_years` (13 holidays on 13 days except
  2038 — Easter = 25 de Abril — and 2066 — Corpo de Deus = 10 de Junho; 5 holidays always inside
  judicial holidays, 6 when Easter is 24 April), `easter_range`, `gap_ok` (≤ 5 days to the next
  business day, ≤ 48 to the next non-férias day, so the search fuel `W = 64` is never exhausted).

## 3. Left out
Hours-based periods (CC 279 b) hours, CPA 87 e)); the CPC dilação (art. 245) and justo impedimento
(140) beyond the multa window; urgent processes are only a flag; municipal holidays, Carnaval
(Lei 7/2009 art. 235) and tolerância de ponto are calendar parameters, not data; CC 297 (changes of
period length) and the interruption/suspension of prescription; period-specific special rules
(CPPT 20, CPTA 58 n.º 2) are only remarked. Concrete-calendar facts are proved over stated year
ranges (kernel time), the structural ones for every calendar.
-/

namespace Law.Prazos

def firstFrom (p : Nat → Bool) : Nat → Nat → Nat
  | 0, x => x
  | f+1, x => if p x then x else firstFrom p f (x+1)

theorem firstFrom_ge (p : Nat → Bool) (f x : Nat) : x ≤ firstFrom p f x := by
  induction f generalizing x with
  | zero => simp [firstFrom]
  | succ f ih =>
    simp only [firstFrom]; split
    · omega
    · exact Nat.le_trans (Nat.le_succ x) (ih _)

theorem firstFrom_le (p : Nat → Bool) (f x : Nat) : firstFrom p f x ≤ x + f := by
  induction f generalizing x with
  | zero => simp [firstFrom]
  | succ f ih =>
    simp only [firstFrom]; split
    · omega
    · have := ih (x+1); omega

theorem firstFrom_skip (p : Nat → Bool) (f x z : Nat) (h1 : x ≤ z) (h2 : z < firstFrom p f x) :
    p z = false := by
  induction f generalizing x with
  | zero => simp [firstFrom] at h2; omega
  | succ f ih =>
    simp only [firstFrom] at h2
    split at h2
    · omega
    · rename_i hx
      by_cases hz : z = x
      · subst hz; simpa using hx
      · exact ih (x+1) (by omega) h2

theorem firstFrom_hit (p : Nat → Bool) (f x : Nat) :
    p (firstFrom p f x) = true ∨ firstFrom p f x = x + f := by
  induction f generalizing x with
  | zero => simp [firstFrom]
  | succ f ih =>
    simp only [firstFrom]
    split
    · left; assumption
    · rcases ih (x+1) with h | h
      · exact Or.inl h
      · right; omega

theorem firstFrom_le_of (p : Nat → Bool) (f x z : Nat) (h1 : x ≤ z)
    (hz : p z = true) : firstFrom p f x ≤ z := by
  have := firstFrom_le p f x
  apply Nat.le_of_not_lt; intro h
  have := firstFrom_skip p f x z h1 h; simp_all

theorem firstFrom_self (p : Nat → Bool) (f x : Nat) (h : p x = true) : firstFrom p f x = x :=
  Nat.le_antisymm (firstFrom_le_of p f x x (Nat.le_refl _) h) (firstFrom_ge p f x)

theorem firstFrom_mono (p : Nat → Bool) (f x x' : Nat) (h : x ≤ x') :
    firstFrom p f x ≤ firstFrom p f x' := by
  have h1 := firstFrom_ge p f x'
  have h3 := firstFrom_le p f x
  apply Nat.le_of_not_lt; intro hlt
  have hs := firstFrom_skip p f x (firstFrom p f x') (by omega) hlt
  rcases firstFrom_hit p f x' with h' | h'
  · simp_all
  · omega

theorem firstFrom_sub (p q : Nat → Bool) (f x : Nat) (h : ∀ z, p z = true → q z = true) :
    firstFrom q f x ≤ firstFrom p f x := by
  rcases firstFrom_hit p f x with h' | h'
  · exact firstFrom_le_of q f x _ (firstFrom_ge p f x) (h _ h')
  · rw [h']; exact firstFrom_le q f x

theorem firstFrom_shift (p : Nat → Bool) (f x k : Nat) (hp : ∀ z, p (z + k) = p z) :
    firstFrom p f (x + k) = firstFrom p f x + k := by
  induction f generalizing x with
  | zero => simp [firstFrom]
  | succ f ih =>
    simp only [firstFrom, hp]
    split
    · rfl
    · rw [show x + k + 1 = (x + 1) + k by omega, ih]

/-- Fuel of every day search (longest closed stretch in the PT calendar is 47 days, see `gap_ok`). -/
def W : Nat := 64

def next (c : Nat → Bool) (d : Nat) : Nat := firstFrom c W (d + 1)

/-- The day on which the `k`-th counted day after `s` falls (`s` itself excluded). -/
def addC (c : Nat → Bool) (s : Nat) : Nat → Nat
  | 0 => s
  | k + 1 => next c (addC c s k)

theorem next_gt (c : Nat → Bool) (d : Nat) : d < next c d := by
  have := firstFrom_ge c W (d+1); unfold next; omega

theorem next_le (c : Nat → Bool) (d : Nat) : next c d ≤ d + 1 + W := firstFrom_le c W (d+1)

theorem next_mono (c : Nat → Bool) {d d' : Nat} (h : d ≤ d') : next c d ≤ next c d' :=
  firstFrom_mono c W _ _ (by omega)

theorem addC_succ (c : Nat → Bool) (s k : Nat) : addC c s (k+1) = next c (addC c s k) := rfl

theorem addC_lt (c : Nat → Bool) (s k : Nat) : addC c s k < addC c s (k+1) := next_gt c _

theorem addC_ge (c : Nat → Bool) (s k : Nat) : s + k ≤ addC c s k := by
  induction k with
  | zero => simp [addC]
  | succ k ih => have := addC_lt c s k; omega

theorem addC_le (c : Nat → Bool) (s k : Nat) : addC c s k ≤ s + k * (W + 1) := by
  induction k with
  | zero => simp [addC]
  | succ k ih => have := next_le c (addC c s k); rw [addC_succ]; rw [Nat.succ_mul]; omega

theorem addC_mono_k (c : Nat → Bool) (s : Nat) {j k : Nat} (h : j ≤ k) : addC c s j ≤ addC c s k := by
  induction k with
  | zero => simp_all
  | succ k ih =>
    rcases Nat.lt_or_eq_of_le h with h | h
    · have := ih (by omega); have := addC_lt c s k; omega
    · rw [h]; exact Nat.le_refl _

theorem addC_strict (c : Nat → Bool) (s : Nat) {j k : Nat} (h : j < k) : addC c s j < addC c s k :=
  Nat.lt_of_lt_of_le (addC_lt c s j) (addC_mono_k c s h)

theorem addC_mono_s (c : Nat → Bool) {s s' : Nat} (h : s ≤ s') (k : Nat) : addC c s k ≤ addC c s' k := by
  induction k with
  | zero => simpa [addC]
  | succ k ih => exact next_mono c ih

/-- Counting more kinds of day never ends later. -/
theorem addC_sub (c c' : Nat → Bool) (h : ∀ z, c z = true → c' z = true) (s k : Nat) :
    addC c' s k ≤ addC c s k := by
  induction k with
  | zero => simp [addC]
  | succ k ih =>
    rw [addC_succ, addC_succ]
    exact Nat.le_trans (next_mono c' ih) (firstFrom_sub c c' W _ h)

theorem addC_all (s k : Nat) : addC (fun _ => true) s k = s + k := by
  induction k with
  | zero => simp [addC]
  | succ k ih => rw [addC_succ, ih]; simp [next, firstFrom, W]; omega

theorem addC_add (c : Nat → Bool) (s a b : Nat) : addC c s (a + b) = addC c (addC c s a) b := by
  induction b with
  | zero => rfl
  | succ b ih => rw [← Nat.add_assoc, addC_succ, ih, addC_succ]

theorem addC_shift (c : Nat → Bool) (k : Nat) (hp : ∀ z, c (z + k) = c z) (s n : Nat) :
    addC c (s + k) n = addC c s n + k := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [addC_succ, addC_succ, ih]; unfold next
    rw [show addC c s n + k + 1 = (addC c s n + 1) + k by omega, firstFrom_shift c W _ k hp]

/-- Transfer of the end of a period to the first day ≥ `e` on which `o` holds. -/
def roll (o : Nat → Bool) (e : Nat) : Nat := firstFrom o W e

theorem roll_ge (o : Nat → Bool) (e : Nat) : e ≤ roll o e := firstFrom_ge o W e
theorem roll_le (o : Nat → Bool) (e : Nat) : roll o e ≤ e + W := firstFrom_le o W e
theorem roll_mono (o : Nat → Bool) {e e' : Nat} (h : e ≤ e') : roll o e ≤ roll o e' :=
  firstFrom_mono o W e e' h
theorem roll_self (o : Nat → Bool) (e : Nat) (h : o e = true) : roll o e = e := firstFrom_self o W e h
theorem roll_sub (o o' : Nat → Bool) (h : ∀ z, o z = true → o' z = true) (e : Nat) :
    roll o' e ≤ roll o e := firstFrom_sub o o' W e h

/-! ## The Portuguese calendar -/
open Law.Date

/-- Easter Sunday of year `y` (Gregorian computus), as a day number (`Date.toDays`). -/
def easter (y : Nat) : Nat :=
  let a := y % 19
  let b := y / 100
  let c := y % 100
  let d := b / 4
  let e := b % 4
  let f := (b + 8) / 25
  let g := (b + 1 - f) / 3
  let h := (19 * a + b + 15 - d - g) % 30
  let i := c / 4
  let k := c % 4
  let l := (32 + 2 * e + 2 * i - h - k) % 7
  let m := (a + 11 * h + 22 * l) / 451
  toDays ⟨y, (h + l + 114 - 7 * m) / 31, (h + l + 114 - 7 * m) % 31 + 1⟩

/-- Weekday of a day number, 0 = Monday … 6 = Sunday (agrees with `Date.weekday`). -/
def wd (n : Nat) : Nat := (n + 2) % 7
theorem wd_toDays (t : Date) : wd t.toDays = t.weekday := rfl
theorem wd_add7 (n q : Nat) : wd (n + 7 * q) = wd n := by unfold wd; omega

def isSun (n : Nat) : Bool := wd n == 6
def isSat (n : Nat) : Bool := wd n == 5

/-- Fixed-date compulsory holidays.
Source: Lei 7/2009 [anexo] art. 234 n.º 1 (vigor 2016-04-02) "São feriados obrigatórios os dias
1 de janeiro, de Sexta-Feira Santa, de Domingo de Páscoa, 25 de abril, 1 de maio, de Corpo de Deus,
10 de junho, 15 de agosto, 5 de outubro, 1 de novembro, 1, 8 e 25 de dezembro." -/
def fixedHoliday (m d : Nat) : Bool :=
  (m == 1 && d == 1) || (m == 4 && d == 25) || (m == 5 && d == 1) || (m == 6 && d == 10) ||
  (m == 8 && d == 15) || (m == 10 && d == 5) || (m == 11 && d == 1) ||
  (m == 12 && (d == 1 || d == 8 || d == 25))

/-- All compulsory holidays: fixed ones + Sexta-Feira Santa (E−2), Domingo de Páscoa (E),
Corpo de Deus (E+60). Source: Lei 7/2009 [anexo] art. 234 n.º 1 (vigor 2016-04-02). -/
def holiday (n : Nat) : Bool :=
  let t := ofDays n
  let e := easter t.y
  fixedHoliday t.m t.d || n + 2 == e || n == e || n == e + 60

/-- Judicial holidays.
Source: Lei 62/2013 [decreto] art. 28 (vigor 1900-01-01) "As férias judiciais decorrem de 22 de
dezembro a 3 de janeiro, do Domingo de Ramos à Segunda-Feira de Páscoa e de 16 de julho a 31 de
agosto." (Domingo de Ramos = E−7, Segunda-Feira de Páscoa = E+1.) -/
def ferias (n : Nat) : Bool :=
  let t := ofDays n
  let e := easter t.y
  (t.m == 12 && 22 ≤ t.d) || (t.m == 1 && t.d ≤ 3) || (e ≤ n + 7 && n ≤ e + 1) ||
  (t.m == 7 && 16 ≤ t.d) || t.m == 8

/-- A calendar: holidays, judicial holidays, and days of *tolerância de ponto* (closures decided
ad hoc by the Government). All counting theorems below hold for every calendar. -/
structure Cal where
  hol : Nat → Bool
  fer : Nat → Bool
  tol : Nat → Bool

/-- The national calendar (no tolerância de ponto). -/
def pt : Cal := ⟨holiday, ferias, fun _ => false⟩

/-- Business day (*dia útil*): Monday–Friday and not a holiday. -/
def Cal.biz (C : Cal) (n : Nat) : Bool := decide (wd n < 5) && !C.hol n
/-- Service / court open to the public (CPA 87 f)–g), CPC 138 n.ºs 2–3). -/
def Cal.opn (C : Cal) (n : Nat) : Bool := C.biz n && !C.tol n
/-- Weekdays only (a calendar with no holidays). -/
def bizW (n : Nat) : Bool := decide (wd n < 5)

theorem biz_sub_bizW (C : Cal) (z : Nat) (h : C.biz z = true) : bizW z = true := by
  simp [Cal.biz, bizW] at *; exact h.1
theorem opn_sub_biz (C : Cal) (z : Nat) (h : C.opn z = true) : C.biz z = true := by
  simp [Cal.opn] at h; exact h.1

/-! ## Regime 1 — Código Civil art. 279.º (default for every legal period by art. 296.º) -/

/-- CC 279 d): "oito ou quinze dias" are one or two weeks.
Source: DL 47344/1966 [anexo] art. 279 d) (vigor 1900-01-01) "É havido, respectivamente, como prazo
de uma ou duas semanas o designado por oito ou quinze dias". -/
def ccEff (n : Nat) : Nat := if n = 8 then 7 else if n = 15 then 14 else n

/-- CC 279 e) first part: a period ending on Sunday or holiday moves to the first *dia útil*.
Reading R1: *dia útil* = not Sunday, not holiday (Saturday is útil, as it is the trigger set).
Source: DL 47344/1966 [anexo] art. 279 b), d), e) (vigor 1900-01-01). -/
def ccOpen (C : Cal) (n : Nat) : Bool := !(isSun n || C.hol n)
def ccEnd (C : Cal) (s n : Nat) : Nat := roll (ccOpen C) (s + ccEff n)

/-- Reading R2 of CC 279 e): trigger is Sunday/holiday, destination is the first *business* day
(Mon–Fri non-holiday). -/
def ccEndR2 (C : Cal) (s n : Nat) : Nat :=
  let e := s + ccEff n
  if isSun e || C.hol e then firstFrom C.biz W (e + 1) else e

/-- CC 279 e) second part, acts to be done in court: judicial holidays are equated to Sundays. -/
def ccJuizoOpen (C : Cal) (n : Nat) : Bool := !(isSun n || C.hol n || C.fer n)
def ccEndJuizo (C : Cal) (s n : Nat) : Nat := roll (ccJuizoOpen C) (s + ccEff n)

/-- CC 279 c): periods in months end on the corresponding day, or on the last day of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (daysInMonth y m)⟩

/-- CC 279 c) counted back: the date `k` months before `t`, with the corresponding day or the last
one of that month. It is the last day for an act that must come `k` months before `t`.

Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. -/
def mesesAntes (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) - k
  let ano := total / 12
  let mes := total % 12 + 1
  ⟨ano, mes, min t.d (daysInMonth ano mes)⟩

/-! ## Regime 2 — CPA (DL 4/2015) art. 87.º -/

/-- Source: DL 4/2015 [anexo] art. 87 b), c), d), f), g) (vigor 1900-01-01): start day excluded (b);
suspended on Saturdays, Sundays and holidays (c) unless "legalmente fixados em mais de seis meses"
(d, flag `long`); an end on a day the service is closed (incl. tolerância de ponto, g) moves to the
next business day (f). -/
def cpaEnd (C : Cal) (long : Bool) (s n : Nat) : Nat :=
  roll C.opn (if long then s + n else addC C.biz s n)

/-- Source: DL 4/2015 [anexo] art. 86 n.ºs 1–2 (vigor 1900-01-01): general period of 10 days. -/
def cpaGeneral : Nat := 10

/-- CPA 88 dilação (days): n.º 1 a) 5 (regiões autónomas), b) 15 (Europe), c) 30 (edital / outside
Europe); n.º 4 untranslated notification: 30; n.º 5 electronic acts: none.
Source: DL 4/2015 [anexo] art. 88 n.ºs 1, 4, 5 (vigor 1900-01-01). -/
inductive Where | continente | regiao | europa | foraEuropa
def dil1 : Where → Nat
  | .continente => 0 | .regiao => 5 | .europa => 15 | .foraEuropa => 30
/-- Reading A of n.º 4 ("Sem prejuízo do disposto nos números anteriores … há lugar a uma dilação
de 30 dias"): cumulative. Reading B: the larger one applies. -/
def dilA (w : Where) (untranslated electronic : Bool) : Nat :=
  if electronic then 0 else dil1 w + (if untranslated then 30 else 0)
def dilB (w : Where) (untranslated electronic : Bool) : Nat :=
  if electronic then 0 else max (dil1 w) (if untranslated then 30 else 0)

/-! ## Regime 3 — CPC (Lei 41/2013) art. 138.º–139.º -/

/-- Source: Lei 41/2013 [anexo] art. 138 n.ºs 1–3 (vigor 1900-01-01): continuous, suspended during
judicial holidays unless ≥ 6 months or urgent (flag `cont`); an end on a day courts are closed
(incl. tolerância de ponto) moves to the next business day. -/
def cpcEnd (C : Cal) (cont : Bool) (s n : Nat) : Nat :=
  roll C.opn (if cont then s + n else addC (fun d => !C.fer d) s n)

/-- CPC 139 n.º 5: the act may be done "dentro dos três primeiros dias úteis subsequentes ao termo
do prazo". Reading A: *dia útil* = business day. Reading B: business day outside judicial holidays
(no acts in férias, CPC 137 n.º 1). Source: Lei 41/2013 [anexo] art. 139 n.º 5 (vigor 1900-01-01). -/
def graceA (C : Cal) (e : Nat) : Nat := addC C.biz e 3
def graceB (C : Cal) (e : Nat) : Nat := addC (fun d => C.biz d && !C.fer d) e 3

/-- Multa of CPC 139 n.º 5 a)–c), in units of 10⁻⁵ of the currency unit of `t` (taxa de justiça)
and `uc` (unidade de conta): min(rate·t, cap·UC). Day `k` ∈ {1,2,3}.
Source: Lei 41/2013 [anexo] art. 139 n.º 5 a)–c) (vigor 1900-01-01) "10 % … limite máximo de 1/2 UC;
… 25 % … 3 UC; … 40 % … 7 UC". -/
def multaRate : Nat → Nat
  | 1 => 10000 | 2 => 25000 | 3 => 40000 | _ => 0
def multaCap : Nat → Nat
  | 1 => 50000 | 2 => 300000 | 3 => 700000 | _ => 0
def multa (k t uc : Nat) : Nat := min (t * multaRate k) (uc * multaCap k)
/-- n.º 6: unpaid multa of a mandatário is increased by 25 %. Source: art. 139 n.º 6. -/
def multaPenal (k t uc : Nat) : Nat := multa k t uc * 125 / 100

/-! ## General theorems (every calendar) -/

theorem ccEff_mono {n n' : Nat} (h : n ≤ n') : ccEff n ≤ ccEff n' := by
  unfold ccEff; split <;> split <;> (try split) <;> (try split) <;> omega

theorem ccEnd_mono (C : Cal) (s : Nat) {n n' : Nat} (h : n ≤ n') : ccEnd C s n ≤ ccEnd C s n' :=
  roll_mono _ (by have := ccEff_mono h; omega)

theorem ccEnd_15_eq_14 (C : Cal) (s : Nat) : ccEnd C s 15 = ccEnd C s 14 ∧ ccEnd C s 8 = ccEnd C s 7 :=
  ⟨rfl, rfl⟩

theorem ccEnd_ge (C : Cal) (s n : Nat) : s + ccEff n ≤ ccEnd C s n := roll_ge _ _

/-- Search adequacy: every window of `W` days contains a day of kind `c`. -/
def Adequate (c : Nat → Bool) : Prop := ∀ d, ∃ z, d < z ∧ z ≤ d + W ∧ c z = true

theorem next_hit (c : Nat → Bool) (h : Adequate c) (d : Nat) : c (next c d) = true := by
  rcases firstFrom_hit c W (d+1) with h' | h'
  · exact h'
  · obtain ⟨z, h1, h2, h3⟩ := h d
    have := firstFrom_skip c W (d+1) z (by omega) (by omega)
    simp_all

theorem addC_hit (c : Nat → Bool) (h : Adequate c) (s k : Nat) : c (addC c s (k+1)) = true :=
  next_hit c h _

/-- CPA 87 f) is idle for periods counted under c) when there is no tolerância de ponto:
the counted end already is a day the service is open. -/
theorem cpa_transfer_idle (C : Cal) (hC : ∀ z, C.tol z = false) (hA : Adequate C.biz) (s n : Nat) :
    cpaEnd C false s (n+1) = addC C.biz s (n+1) := by
  unfold cpaEnd; simp only [Bool.false_eq_true, ↓reduceIte]
  apply roll_self; simp [Cal.opn, hC, addC_hit _ hA]

/-- Business-day counting (CPA 87 c) never ends before continuous counting. -/
theorem cpa_ge_cont (C : Cal) (s n : Nat) : s + n ≤ cpaEnd C false s n := by
  have := addC_ge C.biz s n
  have := roll_ge C.opn (addC C.biz s n)
  unfold cpaEnd; simp; omega

theorem bizW_shift (q z : Nat) : bizW (z + 7 * q) = bizW z := by simp [bizW, wd_add7]

theorem bizW_adequate : Adequate bizW := by
  intro d
  by_cases h1 : wd (d+1) < 5
  · exact ⟨d+1, by omega, by simp [W], by simp [bizW, h1]⟩
  · by_cases h2 : wd (d+2) < 5
    · exact ⟨d+2, by omega, by simp [W], by simp [bizW, h2]⟩
    · refine ⟨d+3, by omega, by simp [W], ?_⟩
      simp [bizW]; unfold wd at *; omega

theorem bizW_five_base : ∀ r, r < 7 → bizW r = true → addC bizW r 5 = r + 7 := by decide

/-- With weekends only, five business days after a weekday are exactly one calendar week. -/
theorem bizW_five (x : Nat) (hx : bizW x = true) : addC bizW x 5 = x + 7 := by
  have h := addC_shift bizW (7 * (x / 7)) (bizW_shift (x / 7)) (x % 7) 5
  rw [show x % 7 + 7 * (x / 7) = x by omega] at h
  have hr : bizW (x % 7) = true := by
    have := bizW_shift (x / 7) (x % 7); rw [show x % 7 + 7 * (x / 7) = x by omega] at this
    rw [← this]; exact hx
  rw [h, bizW_five_base _ (Nat.mod_lt _ (by decide)) hr]; omega

theorem bizW_mul (s q j : Nat) : addC bizW s (j + 1 + 5 * q) = addC bizW s (j + 1) + 7 * q := by
  induction q with
  | zero => simp
  | succ q ih =>
    rw [show j + 1 + 5 * (q+1) = (j + 5 * q) + 1 + 5 by omega, addC_add,
      bizW_five _ (addC_hit bizW bizW_adequate s _), show j + 5 * q + 1 = j + 1 + 5 * q by omega, ih]
    omega

theorem bizW_small_base : ∀ r, r < 7 → ∀ j, j < 5 → addC bizW r (j + 1) ≤ r + j + 3 := by decide

theorem bizW_small (s j : Nat) (hj : j < 5) : addC bizW s (j + 1) ≤ s + j + 3 := by
  have h := addC_shift bizW (7 * (s / 7)) (bizW_shift (s / 7)) (s % 7) (j + 1)
  rw [show s % 7 + 7 * (s / 7) = s by omega] at h
  have := bizW_small_base (s % 7) (Nat.mod_lt _ (by decide)) j hj
  omega

/-- Exact weekend cost: `n ≥ 1` business days (no holidays) take between `n + 2⌊(n−1)/5⌋` and
`n + 2⌊(n−1)/5⌋ + 2` calendar days, for every start day. -/
theorem bizW_bounds (s n : Nat) (hn : 1 ≤ n) :
    s + n + 2 * ((n - 1) / 5) ≤ addC bizW s n ∧ addC bizW s n ≤ s + n + 2 * ((n - 1) / 5) + 2 := by
  have h := bizW_mul s ((n - 1) / 5) ((n - 1) % 5)
  rw [show (n - 1) % 5 + 1 + 5 * ((n - 1) / 5) = n by omega] at h
  have h1 := addC_ge bizW s ((n - 1) % 5 + 1)
  have h2 := bizW_small s ((n - 1) % 5) (Nat.mod_lt _ (by decide))
  omega

/-- Holidays only lengthen: under CPA 87 c) `n ≥ 1` days always cost at least `n + 2⌊(n−1)/5⌋`
calendar days, whatever the holiday calendar. -/
theorem cpa_weekend_floor (C : Cal) (s n : Nat) (hn : 1 ≤ n) :
    s + n + 2 * ((n - 1) / 5) ≤ cpaEnd C false s n := by
  have := (bizW_bounds s n hn).1
  have := addC_sub C.biz bizW (biz_sub_bizW C) s n
  have := roll_ge C.opn (addC C.biz s n)
  unfold cpaEnd; simp; omega

/-- Without holidays or tolerância, the CPA general period (art. 86: 10 days) is exactly two
calendar weeks from any weekday, and 12–14 days from any day. -/
theorem cpa_general_two_weeks (C : Cal) (hh : ∀ z, C.hol z = false) (ht : ∀ z, C.tol z = false)
    (s : Nat) : (bizW s = true → cpaEnd C false s cpaGeneral = s + 14) ∧
      s + 12 ≤ cpaEnd C false s cpaGeneral ∧ cpaEnd C false s cpaGeneral ≤ s + 14 := by
  have hb : C.biz = bizW := by funext z; simp [Cal.biz, bizW, hh]
  have ho : C.opn = bizW := by funext z; simp [Cal.opn, hb, ht]
  have hA : Adequate C.biz := hb ▸ bizW_adequate
  have he := cpa_transfer_idle C ht hA s 9
  simp only [hb] at he
  rw [show (9:Nat) + 1 = 10 from rfl] at he
  have hbd := bizW_bounds s 10 (by decide)
  unfold cpaGeneral
  refine ⟨fun hs => ?_, ?_, ?_⟩
  · rw [he]
    have := bizW_mul s 1 4
    rw [show 4 + 1 = 5 from rfl, show 4 + 1 + 5 * 1 = 10 from rfl, bizW_five s hs] at this
    omega
  · rw [he]; omega
  · rw [he]; omega
-- `omega` runs on every month and leap-year case; without the option: timeout at the default
-- 200000 heartbeats.
set_option maxHeartbeats 2000000 in
theorem six_months_span (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    181 ≤ (addMonths t 6).toDays - t.toDays ∧ (addMonths t 6).toDays - t.toDays ≤ 184 := by
  obtain ⟨y, m, d⟩ := t
  simp only at hy
  unfold Date.valid at hv
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by
    simp at hv; omega
  cases h1 : isLeap y <;> cases h2 : isLeap (y + 1) <;>
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
    simp [daysInMonth, addMonths, toDays, h1, h2, Nat.min_def] at hv ⊢ <;> (repeat' split) <;> omega

-- `omega` runs on every month and leap-year case; without the option: timeout at the default
-- 200000 heartbeats.
set_option maxHeartbeats 2000000 in
/-- One year (CC 279 c) never spans more than 366 days. -/
theorem one_year_le (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    (addMonths t 12).toDays ≤ t.toDays + 366 := by
  obtain ⟨y, m, d⟩ := t
  simp only at hy
  unfold Date.valid at hv
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by
    simp at hv; omega
  cases h1 : isLeap y <;> cases h2 : isLeap (y + 1) <;>
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
    simp [daysInMonth, addMonths, toDays, h1, h2, Nat.min_def] at hv ⊢ <;> (repeat' split) <;> omega

/-- CC 279 c) is not additive: 31 Jan + 1 month + 1 month ends before 31 Jan + 2 months. -/
theorem addMonths_not_additive (y : Nat) :
    addMonths (addMonths ⟨y, 1, 31⟩ 1) 1 ≠ addMonths ⟨y, 1, 31⟩ 2 := by
  simp only [addMonths, daysInMonth]
  intro h; cases h' : isLeap y <;> simp_all

/-- CPA 87 d) read as "duration in days > six months": the six-month cliff. A period counted in
business days of length `n` ends after any continuous period `n'` with `n' + 64 < n + 2⌊(n−1)/5⌋`;
in particular 180 days (≤ 6 months, business days) end after 185 days (> 6 months, continuous),
for every start day and every holiday/tolerância calendar. -/
theorem cpa_cliff (C : Cal) (s n n' : Nat) (hn : 1 ≤ n) (h : n' + W < n + 2 * ((n - 1) / 5)) :
    cpaEnd C true s n' < cpaEnd C false s n := by
  have h1 := cpa_weekend_floor C s n hn
  have h2 := roll_le C.opn (s + n')
  simp only [cpaEnd, Bool.false_eq_true, ↓reduceIte] at *; unfold W at *; omega

theorem cpa_cliff_180_185 (C : Cal) (s : Nat) : cpaEnd C true s 185 < cpaEnd C false s 180 :=
  cpa_cliff C s 180 185 (by decide) (by decide)

/-- Reading A of CPA 87 d) (only periods *expressed* in months/years > 6 count continuously):
"365 dias" ends at least 143 days after "um ano", for every start and calendar. -/
theorem cpa_365_days_vs_year (C : Cal) (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    (addMonths t 12).toDays + 143 ≤ cpaEnd C false t.toDays 365 := by
  have h1 := cpa_weekend_floor C t.toDays 365 (by decide)
  have h3 := one_year_le t hv hy
  omega

theorem cpc_ge (C : Cal) (b : Bool) (s n : Nat) : s + n ≤ cpcEnd C b s n := by
  unfold cpcEnd
  have h1 := addC_ge (fun d => !C.fer d) s n
  cases b <;> simp
  · exact Nat.le_trans h1 (roll_ge _ _)
  · exact roll_ge _ _

/-- Suspension in judicial holidays only lengthens a CPC period. -/
theorem cpc_susp_ge_cont (C : Cal) (s n : Nat) : cpcEnd C true s n ≤ cpcEnd C false s n := by
  unfold cpcEnd; simp
  apply roll_mono
  have := addC_sub (fun d => !C.fer d) (fun _ => true) (fun _ _ => rfl) s n
  rw [addC_all] at this; exact this

/-- With no judicial holidays the CPC suspension is idle. -/
theorem cpc_no_ferias (C : Cal) (hf : ∀ z, C.fer z = false) (s n : Nat) :
    cpcEnd C false s n = cpcEnd C true s n := by
  unfold cpcEnd; simp
  have : (fun d => !C.fer d) = fun _ => true := by funext z; simp [hf]
  rw [this, addC_all]

/-- CPC 139 n.º 5: reading A of "três primeiros dias úteis" never gives more time than reading B. -/
theorem grace_A_le_B (C : Cal) (e : Nat) : graceA C e ≤ graceB C e :=
  addC_sub _ _ (fun z h => by simp at h; exact h.1) e 3

/-- Multa is non-decreasing in the day of late practice, for every taxa and UC. -/
theorem multa_mono_day (t uc : Nat) : multa 1 t uc ≤ multa 2 t uc ∧ multa 2 t uc ≤ multa 3 t uc := by
  simp only [multa, multaRate, multaCap, Nat.min_def]; constructor <;> (repeat' split) <;> omega

/-- The 3rd-day multa is between 4 and 14 times the 1st-day multa (4 below the caps, 14 when both
caps bind), for every taxa de justiça and UC. -/
theorem multa_ratio (t uc : Nat) : 4 * multa 1 t uc ≤ multa 3 t uc ∧ multa 3 t uc ≤ 14 * multa 1 t uc := by
  simp only [multa, multaRate, multaCap, Nat.min_def]; constructor <;> (repeat' split) <;> omega

theorem multa_ratio_tight :
    4 * multa 1 100 1000 = multa 3 100 1000 ∧ 14 * multa 1 1000000 1 = multa 3 1000000 1 := by decide

/-- Where the caps bind: day 1 iff taxa > 5 UC, day 2 iff taxa > 12 UC, day 3 iff taxa > 17,5 UC. -/
theorem multa_cap_binds (t uc : Nat) :
    (multa 1 t uc < t * 10000 ↔ 5 * uc < t) ∧ (multa 2 t uc < t * 25000 ↔ 12 * uc < t) ∧
    (multa 3 t uc < t * 40000 ↔ 35 * uc < 2 * t) := by
  simp only [multa, multaRate, multaCap, Nat.min_def]
  refine ⟨?_, ?_, ?_⟩ <;> (repeat' split) <;> omega

/-- Overall maximum with the n.º 6 penalty: 8,75 UC. -/
theorem multaPenal_max (k t uc : Nat) : multaPenal k t uc ≤ uc * 875000 := by
  have : multa k t uc ≤ uc * 700000 := by
    unfold multa multaCap; match k with
    | 0 | 1 | 2 | 3 => simp only [Nat.min_def]; (repeat' split) <;> omega
    | _ + 4 => simp only [Nat.min_def]; (repeat' split) <;> omega
  unfold multaPenal; omega

/-- CPA 88: the cumulative reading of n.º 4 is never shorter, and exceeds the absorbing reading by
exactly the n.º 1 dilação (up to 30 days) when the notification is untranslated. -/
theorem dil_readings (w : Where) (u e : Bool) :
    dilB w u e ≤ dilA w u e ∧ dilA w u e - dilB w u e = (if u && !e then dil1 w else 0) := by
  cases w <;> cases u <;> cases e <;> simp [dilA, dilB, dil1]

theorem dil_max_gap : dilA .foraEuropa true false = 60 ∧ dilB .foraEuropa true false = 30 := by decide

/-! ## The PT calendar (Lei 62/2013 art. 28, Lei 7/2009 art. 234): facts over concrete ranges -/

/-- Day number of a date (abbreviation for statements). -/
def D (y m d : Nat) : Nat := toDays ⟨y, m, d⟩

def yearDays (y : Nat) : List Nat := (List.range (D (y+1) 1 1 - D y 1 1)).map (D y 1 1 + ·)

theorem easter_range : (List.range 200).all (fun i => let t := ofDays (easter (2000 + i));
    weekday t == 6 && ((t.m == 3 && 22 ≤ t.d) || (t.m == 4 && t.d ≤ 25))) := by decide +kernel

/-- 2025–2074: every year has exactly 69 days of judicial holidays (10 + 3 + 9 + 47): the Easter
period never overlaps the Christmas or summer periods. -/
theorem ferias_69 : (List.range 50).all (fun i =>
    ((yearDays (2025 + i)).filter ferias).length == 69) := by decide +kernel

-- Without the option, the theorem does not compile: `isDefEq` reaches the default limit of 200000
-- heartbeats (deterministic timeout).
set_option maxHeartbeats 4000000 in
/-- 2025–2074: the 13 compulsory holidays fall on 13 distinct days, except when Corpo de Deus
(E+60) coincides with 10 de Junho (Easter on 11 April: 2066) or Easter Sunday
with 25 de Abril (2038); exactly 5 of them are in judicial holidays (1 Jan, Good
Friday, Easter, 15 Aug, 25 Dec) — 6 when Easter is 24 April (25 de Abril becomes Segunda-Feira de
Páscoa, inside the Easter judicial holidays; next in 2095). -/
theorem holiday_collisions : (List.range 50).all (fun i =>
    let y := 2025 + i
    let hs := (yearDays y).filter holiday
    let e := ofDays (easter y)
    (hs.length == if e.m == 4 && (e.d == 11 || e.d == 25) then 12 else 13) &&
    ((hs.filter ferias).length == if e.m == 4 && e.d == 24 then 6 else 5)) := by decide +kernel

theorem collision_years : (List.range 50).filter (fun i =>
    let e := ofDays (easter (2025 + i)); e.m == 4 && (e.d == 11 || e.d == 25)) =
    [13, 41] := by decide +kernel

/-- 2025–2029: a business day is never more than 5 days away (5 is reached when Corpo de Deus
falls on 9 June — Easter on 10 April: 2039, 2050, 2061, 2072 — so Thu–Sun are all closed), and a non-judicial-holiday day is never more than 48
days away: the fuel `W = 64` of every day search is never exhausted. -/
theorem gap_ok : (List.range (D 2030 1 1 - D 2025 1 1)).all (fun i =>
    let d := D 2025 1 1 + i
    pt.biz (next pt.biz d) && d + 5 ≥ next pt.biz d && !(ferias (next (fun z => !ferias z) d)) &&
      d + 48 ≥ next (fun z => !ferias z) d) := by decide +kernel

/-! ## The three regimes on the real calendar -/

/-- CC 279 e) reading R2 is not monotone: on 15 Dec 2026, "10 dias" ends Friday 25 Dec (holiday)
and is moved to Monday 28 Dec, while "11 dias" ends on Saturday 26 Dec, which is neither Sunday nor
holiday and stays: the longer period ends two days earlier. Reading R1 is monotone (`ccEnd_mono`). -/
theorem ccR2_not_mono : ccEndR2 pt (D 2026 12 15) 11 < ccEndR2 pt (D 2026 12 15) 10 ∧
    ofDays (ccEndR2 pt (D 2026 12 15) 10) = ⟨2026, 12, 28⟩ ∧
    ofDays (ccEndR2 pt (D 2026 12 15) 11) = ⟨2026, 12, 26⟩ ∧
    ofDays (ccEnd pt (D 2026 12 15) 10) = ⟨2026, 12, 26⟩ := by decide +kernel

def starts2027 : List Nat := yearDays 2027

/-- Worst-case divergence for the same nominal "10 dias" over every start day of 2027:
CPA ends 2–8 days after CC; CPC ends 0–49 days after CC; CPC ends between 8 days *before* and
45 days *after* CPA — neither of CPA/CPC dominates. -/
theorem divergence_10 : starts2027.all (fun s =>
    let cc := ccEnd pt s 10; let cpa := cpaEnd pt false s 10; let cpc := cpcEnd pt false s 10
    cc + 2 ≤ cpa && cpa ≤ cc + 8 && cc ≤ cpc && cpc ≤ cc + 49 && cpa ≤ cpc + 8 && cpc ≤ cpa + 45) := by
  decide +kernel

theorem divergence_10_tight :
    cpcEnd pt false (D 2027 11 26) 10 + 8 = cpaEnd pt false (D 2027 11 26) 10 ∧
    cpcEnd pt false (D 2027 7 9) 10 = cpaEnd pt false (D 2027 7 9) 10 + 45 := by decide +kernel

/-- CPC 139 n.º 5 readings: a period ending Wednesday 15 July 2026 gives the late-act window
16, 17, 20 July under reading A and 1, 2, 3 September under reading B (45 days later). -/
theorem grace_gap : ofDays (graceA pt (D 2026 7 15)) = ⟨2026, 7, 20⟩ ∧
    ofDays (graceB pt (D 2026 7 15)) = ⟨2026, 9, 3⟩ := by decide +kernel

/-- CPC 138 n.º 2 can move the end of a suspended period *into* judicial holidays: 10 days from
5 July 2028 end on Saturday 15 July and are transferred to Monday 17 July, a day of férias. -/
theorem cpc_end_in_ferias : ofDays (cpcEnd pt false (D 2028 7 5) 10) = ⟨2028, 7, 17⟩ ∧
    ferias (cpcEnd pt false (D 2028 7 5) 10) = true := by decide +kernel

/-- CPC 138 n.º 1 six-month cliff: for starts on the 1st, 8th, 15th and 22nd of every month of
2027, "180 dias" (suspended in férias) end at least 8 days after "6 meses" (continuous). -/
theorem cpc_cliff_2027 : ((List.range 12).flatMap fun m => [1, 8, 15, 22].map fun d => D 2027 (m+1) d).all (fun s =>
    toDays (addMonths (ofDays s) 6) + 8 ≤ cpcEnd pt false s 180) := by decide +kernel

/-- Day counts 181–184 are "more than six months" for some starts and not for others. -/
theorem day_vs_month_indeterminate :
    toDays (addMonths ⟨2027, 1, 1⟩ 6) - D 2027 1 1 = 181 ∧
    toDays (addMonths ⟨2027, 7, 1⟩ 6) - D 2027 7 1 = 184 := by decide

end Law.Prazos
