import Law.Common
import Law.Prazos.Suspensos

/-!
# Código Civil — general part (prescrição, caducidade, capacity) and law of obligations

## What is formalized (all `DL 47344/1966 [anexo]`, text read from `data/dre.sqlite3`)
* **Computation of periods**: art. 279.º b)–c) (a period in months/years ends on the corresponding
  day, or on the last day of the month if there is none), made applicable by art. 296.º. The end of
  a prescription passes from a Sunday or holiday to the next working day (279.º e)), also where
  arts. 320.º, 322.º and 327.º n.º 3 put it off: `prescriptionEnd`, `endAcompanhado`, `endHeranca`
  and `endAbsolvicaoInstancia`. Two other readings: a prescription is a duration, and its end does
  not pass; and for a right that is exercised in court the judicial holidays count as Sundays.
* **Prescrição**: arts. 298.º, 306.º (start), 309.º (20 years), 310.º (5 years), 311.º (conversion to
  the ordinary period after judgment), 312.º/315.º, 316.º (6 months), 317.º (2 years); suspension
  318.º–322.º; interruption 323.º–325.º; effects 326.º–327.º; renúncia 302.º; transitional law 297.º.
* **Caducidade**: arts. 328.º, 329.º, 331.º, 332.º.
* **Ages and capacity**: arts. 122.º, 125.º, 127.º, 130.º, 488.º n.º 2, 1601.º a),
  1850.º, 1979.º, 1980.º, 1981.º a); revoked 132.º/1612.º/1649.º (emancipation, marriage of minors).
* **Interest and usury**: arts. 559.º, 559.º-A, 560.º, 806.º, 1145.º, 1146.º.
* **Obligations**: mora 804.º–806.º; imputação 785.º; cláusula penal 810.º–812.º; compensação 847.º;
  solidariedade 512.º, 516.º, 524.º, 526.º; obrigações divisíveis 534.º; mútuo 1148.º.

Units: rates in milli-percent (1 % = 1000), money in cents, abstract time in days (ℕ). Dates use
`Law.Date`; `addMonths` implements art. 279.º c). The legal interest rate (portaria, art. 559.º n.º 1)
and the length of "two months"/"one year" in the day model are parameters.

## FINDINGS
* `addMonths_chain_le`, `chain_strict_example`: art. 279.º c) is **not additive**: counting a period
  in two steps (e.g. 6 months then 6 months, or 3 years then 1 year as in art. 320.º n.º 3 + n.º 1) never
  ends *later* than counting it in one step, and can end strictly earlier (31 Jan + 1 m + 1 m = 28 Mar,
  31 Jan + 2 m = 31 Mar).
* `addMonths_not_injective`: two different starting dates (28 and 29 Feb 2024) give the same 1-year
  prescription end (28 Feb 2025): the 29 Feb creditor loses one day.
* `addMonths_mono`, `addMonths_strict`: the prescription end date is monotone in the start date and
  strictly increasing in the length, for every date; hence `periods_strict`: for *every* start date
  end(316.º, 6 m) < end(317.º, 2 a) < end(310.º, 5 a) < end(309.º, 20 a).
* `classify_316_317`: the "sem prejuízo da alínea a) do artigo seguinte" of 316.º makes 317.º a)
  prevail: student lodging prescribes in 2 years, not 6 months (this precedence is *encoded* in `period`;
  the theorem is a transcription check, not a derivation); `period_le_ordinary`,
  `after_judgment_ge`: no category exceeds 20 years and art. 311.º never shortens a period.
* `suspension_delays`, `interruption_delays`, `transit_delays`, `longer_period_delays`: more suspension
  (318.º–322.º), an interruption (326.º n.º 1), postponing the new period to the final decision
  (327.º n.º 1) or the conversion to the ordinary period (311.º/326.º n.º 2) can never make
  prescription complete earlier. `interruption_exact`: without suspension the delay is exactly the
  time already elapsed.
* `no_start_eq_postponed`: the formula "não começa nem corre" of 318.º–320.º is coherent: a
  suspension cause present from the start is exactly a postponement of the start (306.º).
* `prescription_after_caducidade`: since caducidade is not suspended/interrupted (328.º), a
  prescription period never completes before a caducidade period of the same length and start.
* Art. 321.º "suspende-se … no decurso dos últimos três meses do prazo": reading A (only the part of
  the impediment inside the fixed final window counts) vs reading B (the period stops when the impediment
  hits the final window and resumes when it ends). `readingA_le_B`; `readingB_after_impediment`: under
  B the holder always has time left after the impediment ends; `readingA_lapses_during_impediment`:
  under A the right can prescribe **while the holder is still impeded** whenever the impediment lasts at
  least as long again as the remaining time — contrary to the purpose of the article. A and B agree iff
  the impediment ends by the original end (`readingA_eq_B_iff`).
* `acompanhado_named_day_bound`: art. 320.º n.º 3 + n.º 1 (with representative): prescription
  against a maior acompanhado always completes by 4 years (3 + 1, counted under 279.º c) after the
  normal end, before either end passes from a Sunday or holiday.
* Art. 297.º: `shorter_no_instant_expiry` (a shorter new law never makes a running period expire at
  or before its entry into force), `shorter_ge_retroactive`, `end297_mono_newP` (the two regimes
  n.º 1 / n.º 2 glue into a single function monotone in the new length — no cliff at newP = oldP).
* `grace332_le`: in 332.º n.º 1 the substituted grace period is never longer than the caducidade
  period itself nor than 327.º n.º 3's two months (immediate: `grace332` is `min P twoM`).
* `annul125_gap`: art. 125.º n.º 1 a)/b) leave a window (from 1 year after the parent's knowledge until
  majority) in which nobody may bring the annulment action (only 287.º n.º 2 by way of exception).
* `marriage_not_minor`: with 1601.º a) (no marriage under 18) the revoked emancipation by marriage
  (132.º) would be vacuous — the 2025 revocation is coherent (a transcription check: both thresholds
  are 18). `minor_perfilha_iff` / `minor_perfilha_cont_iff`: which minors can acknowledge a child
  (1850.º, "mais de 16") depends on how "mais de 16 anos" is read: only 17-year-olds under the strict
  completed-years convention, 16- and 17-year-olds under the continuous-age reading (which the Code's
  own former 1601.º a)/1612.º n.º 1 usage of "maior de dezasseis" supports).
* `adopt_min_child_age`, `adopt_60`, `adopt_feasible`: under 1979.º n.º 3 + 1980.º n.º 2 a
  60-year-old adopter (completed years, "não mais de 60" ↦ `A ≤ 60`) can only adopt a child aged 10–17;
  every admissible adopter age has a non-empty window. Exceptions 1979.º n.ºs 4–5 are not modelled.
* `caps_strict`: 1146.º caps L+3 < L+5 < L+7 < L+9 for every legal rate — `moratory_contract_ok`:
  keeping the contractual rate during mora (806.º n.º 2) never violates the penal cap of 1146.º n.º 2.
  `eff_le_cap`, `eff_mono`, `eff_lipschitz`, `eff_written_ge`: the combined 559.º n.º 2 + 1146.º n.º 3
  effective rate is capped, monotone and has no cliff (reduction, not nullity).
* `mult_reading_stricter`, `mult_reading_zero`: the multiplicative reading of "acrescidos de 3 %"
  (L × 1,03) is strictly stricter for every legal rate in (0, 100 %) and, at L = 0, makes every
  interest-bearing mútuo (presumed onerous, 1145.º n.º 1) usurious; we argue (not prove) that only the
  additive (+3 p.p.) reading is coherent with 1145.º — L = 0 is hypothetical.
* `anatocism_ge_simple`: annual capitalization (560.º n.º 2) always yields at least simple interest
  (Bernoulli), for every rate and number of years.
* `impute_sum`, `impute_capital_last`, `impute_capital_min`: 785.º allocates the whole payment and,
  among all allocations, pays the least capital (keeping the interest-bearing base maximal).
* `penal_le_damage`, `reduction812_ineffective`: under the literal 811.º n.º 3 ("em caso algum") the
  creditor never gets more than the damage (immediate from the `min _ D` in `recover811`), so an
  equitable reduction under 812.º that keeps the
  penalty ≥ the damage has **no effect** — 812.º only bites under the doctrinal (non-literal) reading.
* `compensate_one_zero`, `compensate_diff`: 847.º n.º 2 extinguishes the smaller debt and preserves
  the net balance.
* `eqShare_sum`, `eqShare_fair`: equal shares (516.º/534.º) in integer cents sum exactly to the
  debt and differ by at most one cent; `regress_full`: after full payment, 524.º regress claims sum to
  debt − own share; `regressR1_overcompensates` vs `regressR2_exact`: for a *partial* payment the
  literal "na parte que a estes compete" (full shares) lets the payer bear less than his share (even
  profit), while the proportional reading leaves him exactly his share (both are arithmetic on the
  readings' formulas; R1 is a strawman); `redistribute526_sum`: the
  526.º proportional re-split of an insolvent's share preserves the total.

## Left out
* Judicial vacations (279.º e)), hour-based periods, and the exact day on which an age is
  "completed" (we use 279.º c) and completed years).
* The qualitative conditions (força maior, dolo, reconhecimento tácito, legitimidade, boa-fé);
  the substantive classification of credits beyond the categories of 310.º/316.º/317.º.
* The amount of the legal interest rate (Portaria) and commercial rates; rounding of interest.
-/

namespace Law.Civil.GeralObrigacoes
open Law Date

/-! ## 1. Computation of periods (arts. 279.º, 296.º) -/

theorem dim_le (y m : Nat) : daysInMonth y m ≤ 31 := by
  unfold daysInMonth; split <;> (try split) <;> omega

theorem dim_ge (y m : Nat) : 28 ≤ daysInMonth y m := by
  unfold daysInMonth; split <;> (try split) <;> omega

/-- Months since year 0. -/
def monthIndex (t : Date) : Nat := t.y * 12 + (t.m - 1)

/-- End of a period of `k` months counted from `t`.
Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01) "O prazo fixado em semanas, meses ou anos,
a contar de certa data, termina às 24 horas do dia que corresponda, dentro da última semana, mês ou ano,
a essa data; mas, se no último mês não existir dia correspondente, o prazo finda no último dia desse
mês"; applicable to legal periods by art. 296 (vigor 1900-01-01). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := monthIndex t + k
  ⟨n / 12, n % 12 + 1, min t.d (daysInMonth (n / 12) (n % 12 + 1))⟩

/-- Years per art. 279 c). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

theorem addMonths_eq (t : Date) (k : Nat) : addMonths t k =
    ⟨(monthIndex t + k) / 12, (monthIndex t + k) % 12 + 1,
      min t.d (daysInMonth ((monthIndex t + k) / 12) ((monthIndex t + k) % 12 + 1))⟩ := rfl

theorem monthIndex_addMonths (t : Date) (k : Nat) :
    monthIndex (addMonths t k) = monthIndex t + k := by
  simp only [addMonths_eq, monthIndex]; omega

/-- Well-formed for ordering: month 1–12, day ≤ 31. -/
def WF (t : Date) : Prop := 1 ≤ t.m ∧ t.m ≤ 12 ∧ t.d ≤ 31

/-- A real calendar date. -/
def Valid (t : Date) : Prop := 1 ≤ t.m ∧ t.m ≤ 12 ∧ 1 ≤ t.d ∧ t.d ≤ daysInMonth t.y t.m

theorem Valid.wf {t : Date} (h : Valid t) : WF t := by
  have := dim_le t.y t.m; unfold Valid at h; unfold WF; omega

theorem le_trans' {a b c : Date} (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c :=
  Nat.le_trans (show a.key ≤ b.key from h1) h2

theorem le_iff_key {a b : Date} : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

theorem lt_le {a b : Date} (h : a < b) : a ≤ b := Nat.le_of_lt (show a.key < b.key from h)

theorem wf_addMonths (t : Date) (k : Nat) : WF (addMonths t k) := by
  have := dim_le ((monthIndex t + k) / 12) ((monthIndex t + k) % 12 + 1)
  simp only [WF, addMonths_eq]; omega

theorem valid_addMonths {t : Date} (h : 1 ≤ t.d) (k : Nat) : Valid (addMonths t k) := by
  have := dim_ge ((monthIndex t + k) / 12) ((monthIndex t + k) % 12 + 1)
  simp only [Valid, addMonths_eq]; omega

theorem addMonths_zero {t : Date} (h : Valid t) : addMonths t 0 = t := by
  unfold Valid at h
  have e1 : (monthIndex t + 0) / 12 = t.y := by simp only [monthIndex]; omega
  have e2 : (monthIndex t + 0) % 12 + 1 = t.m := by simp only [monthIndex]; omega
  rw [addMonths_eq, e1, e2]
  cases t; simp_all

/-- The end date is strictly increasing in the length of the period, for every start date. -/
theorem addMonths_strict (t : Date) {a b : Nat} (h : a < b) : addMonths t a < addMonths t b := by
  show key _ < key _
  simp only [addMonths_eq, key]
  have h1 := dim_le ((monthIndex t + a) / 12) ((monthIndex t + a) % 12 + 1)
  have h3 : min t.d (daysInMonth ((monthIndex t + a) / 12) ((monthIndex t + a) % 12 + 1)) ≤ 31 := by
    omega
  generalize min t.d _ = x at h3
  generalize min t.d _ = z
  omega

theorem le_addMonths {t : Date} (h : Valid t) (k : Nat) : t ≤ addMonths t k := by
  cases k with
  | zero => rw [addMonths_zero h]; exact Nat.le_refl _
  | succ k =>
    have := addMonths_strict t (Nat.zero_lt_succ k)
    rw [addMonths_zero h] at this
    exact lt_le this

/-- The end date is monotone in the start date. -/
theorem addMonths_mono {t1 t2 : Date} (h1 : WF t1) (h2 : WF t2) (h : t1 ≤ t2) (k : Nat) :
    addMonths t1 k ≤ addMonths t2 k := by
  show key _ ≤ key _
  have hk : key t1 ≤ key t2 := h
  simp only [WF, key] at h1 h2 hk
  by_cases e : monthIndex t1 = monthIndex t2
  · rw [addMonths_eq, addMonths_eq, e]
    simp only [key, monthIndex] at e ⊢
    omega
  · have hlt : monthIndex t1 < monthIndex t2 := by simp only [monthIndex] at e ⊢; omega
    rw [addMonths_eq, addMonths_eq]
    simp only [key]
    have a1 := dim_le ((monthIndex t1 + k) / 12) ((monthIndex t1 + k) % 12 + 1)
    have a3 : min t1.d (daysInMonth ((monthIndex t1 + k) / 12) ((monthIndex t1 + k) % 12 + 1))
        ≤ 31 := by omega
    generalize min t1.d _ = x at a3
    generalize min t2.d _ = z
    omega

/-- Counting a period in two steps never ends later than counting it at once. -/
theorem addMonths_chain_le (t : Date) (a b : Nat) :
    addMonths (addMonths t a) b ≤ addMonths t (a + b) := by
  show key _ ≤ key _
  have hm := monthIndex_addMonths t a
  have e : monthIndex (addMonths t a) + b = monthIndex t + (a + b) := by omega
  rw [addMonths_eq (addMonths t a), e, addMonths_eq t (a + b)]
  simp only [key]
  have : (addMonths t a).d ≤ t.d := by simp [addMonths_eq]; omega
  omega

/-- … and it can end strictly earlier (31 Jan 2027 + 1 m + 1 m vs + 2 m). -/
theorem chain_strict_example :
    addMonths (addMonths ⟨2027, 1, 31⟩ 1) 1 = ⟨2027, 3, 28⟩ ∧
    addMonths ⟨2027, 1, 31⟩ 2 = ⟨2027, 3, 31⟩ := by decide

/-- Two different starts, same 1-year end. -/
theorem addMonths_not_injective :
    addYears ⟨2024, 2, 28⟩ 1 = ⟨2025, 2, 28⟩ ∧ addYears ⟨2024, 2, 29⟩ 1 = ⟨2025, 2, 28⟩ := by decide

example : addYears ⟨2024, 2, 29⟩ 4 = ⟨2028, 2, 29⟩ := by decide
example : addYears (addYears ⟨2024, 2, 29⟩ 3) 1 = ⟨2028, 2, 28⟩ := by decide

/-! ## 2. Prescription periods (arts. 309.º–317.º) -/

/-- Source: DL 47344/1966 [anexo] art. 309 (vigor 1900-01-01) "O prazo ordinário da prescrição é de
vinte anos". In months. -/
def ordinary : Nat := 20 * 12

/-- Source: DL 47344/1966 [anexo] art. 310 (vigor 1900-01-01) "Prescrevem no prazo de cinco anos". -/
def fiveYears : Nat := 5 * 12

/-- Source: DL 47344/1966 [anexo] art. 317 (vigor 1900-01-01) "Prescrevem no prazo de dois anos". -/
def twoYears : Nat := 2 * 12

/-- Source: DL 47344/1966 [anexo] art. 316 (vigor 1900-01-01) "Prescrevem no prazo de seis meses". -/
def sixMonths : Nat := 6

/-- Categories of credits named in arts. 310, 316, 317. -/
inductive Credit
  | rendaPerpetuaVitalicia  -- 310 a)
  | rendaLocacao            -- 310 b)
  | foros                   -- 310 c)
  | juros                   -- 310 d)
  | amortizacaoComJuros     -- 310 e)
  | pensaoAlimentos         -- 310 f)
  | periodicaOutra          -- 310 g)
  | alojamentoComidaBebida  -- 316
  | alojamentoEstudantes    -- 317 a)
  | ensinoAssistencia       -- 317 a)
  | comercianteNaoComerciante -- 317 b)
  | profissaoLiberal        -- 317 c)
  | other                   -- 309
  deriving DecidableEq, Repr

/-- Is the establishment lodging students? (316 is "sem prejuízo da alínea a) do artigo seguinte"). -/
structure Claim where
  cat : Credit
  toStudents : Bool

/-- Period in months for a claim.
Source: DL 47344/1966 [anexo] arts. 309, 310, 316, 317 (vigor 1900-01-01). -/
def period (c : Claim) : Nat :=
  match c.cat with
  | .rendaPerpetuaVitalicia | .rendaLocacao | .foros | .juros | .amortizacaoComJuros
  | .pensaoAlimentos | .periodicaOutra => fiveYears
  | .alojamentoComidaBebida => if c.toStudents then twoYears else sixMonths
  | .alojamentoEstudantes | .ensinoAssistencia | .comercianteNaoComerciante
  | .profissaoLiberal => twoYears
  | .other => ordinary

/-- Presumptive prescriptions (subsecção of arts. 312–317). -/
def presumptive (c : Claim) : Bool :=
  match c.cat with
  | .alojamentoComidaBebida | .alojamentoEstudantes | .ensinoAssistencia
  | .comercianteNaoComerciante | .profissaoLiberal => true
  | _ => false

theorem classify_316_317 : period ⟨.alojamentoComidaBebida, true⟩ = 24 ∧
    period ⟨.alojamentoComidaBebida, false⟩ = 6 := by decide

theorem period_le_ordinary (c : Claim) : period c ≤ ordinary := by
  unfold period; split <;> (try split) <;> decide

theorem presumptive_le_two_years (c : Claim) (h : presumptive c = true) : period c ≤ twoYears := by
  unfold presumptive at h; unfold period; split <;> (try split) <;> simp_all <;> decide

/-- Period applicable after a judgment / executive title.
Source: DL 47344/1966 [anexo] art. 311 n.º 1–2 (vigor 1900-01-01) "fica sujeito a este último, se
sobrevier sentença passada em julgado que o reconheça … Quando, porém, … se referir a prestações ainda
não devidas, a prescrição continua a ser … a de curto prazo". -/
def periodAfterJudgment (c : Claim) (futureInstallment : Bool) : Nat :=
  if futureInstallment then period c else ordinary

theorem after_judgment_ge (c : Claim) (f : Bool) : period c ≤ periodAfterJudgment c f := by
  unfold periodAfterJudgment; split
  · exact Nat.le_refl _
  · exact period_le_ordinary c

/-- For every start date the four statutory periods end in strict order. -/
theorem periods_strict (t : Date) :
    addMonths t sixMonths < addMonths t twoYears ∧
    addMonths t twoYears < addMonths t fiveYears ∧
    addMonths t fiveYears < addMonths t ordinary :=
  ⟨addMonths_strict t (by decide), addMonths_strict t (by decide), addMonths_strict t (by decide)⟩

/-- The day that the period names, uninterrupted and unsuspended (306 n.º 1: starts when the right
can be exercised), before it passes from a Sunday or holiday. -/
def prescriptionNamedDay (start : Date) (c : Claim) : Date := addMonths start (period c)

theorem prescriptionNamedDay_mono {s1 s2 : Date} (h1 : WF s1) (h2 : WF s2) (h : s1 ≤ s2)
    (c : Claim) : prescriptionNamedDay s1 c ≤ prescriptionNamedDay s2 c :=
  addMonths_mono h1 h2 h _

/-- The last day to exercise the right: an end on a Sunday or holiday passes to the next working
day. Source: DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def prescriptionEnd (start : Date) (c : Claim) : Date :=
  Law.Prazos.passaFim (prescriptionNamedDay start c)

/-! ## 3. Running time, suspension and interruption (arts. 318.º–327.º), day model -/

/-- Number of days `i ∈ [s, t)` on which prescription runs (`run i`). -/
def elapsed (run : Nat → Bool) (s : Nat) : Nat → Nat
  | 0 => 0
  | t + 1 => elapsed run s t + (if s ≤ t ∧ run t = true then 1 else 0)

/-- Prescription with period `P` (days) started at `s` is complete at `t`. -/
def complete (run : Nat → Bool) (s P t : Nat) : Prop := P ≤ elapsed run s t

theorem elapsed_mono (run : Nat → Bool) (s : Nat) {t t' : Nat} (h : t ≤ t') :
    elapsed run s t ≤ elapsed run s t' := by
  induction h with
  | refl => exact Nat.le_refl _
  | step _ ih => simp only [elapsed]; omega

theorem elapsed_le (run : Nat → Bool) (s t : Nat) : elapsed run s t ≤ t - s := by
  induction t with
  | zero => simp [elapsed]
  | succ n ih => simp only [elapsed]; split <;> omega

theorem elapsed_all (s t : Nat) : elapsed (fun _ => true) s t = t - s := by
  induction t with
  | zero => simp [elapsed]
  | succ n ih => simp only [elapsed]; split <;> simp_all <;> omega

theorem elapsed_sub {run1 run2 : Nat → Bool} (h : ∀ i, run1 i = true → run2 i = true) (s t : Nat) :
    elapsed run1 s t ≤ elapsed run2 s t := by
  induction t with
  | zero => simp [elapsed]
  | succ n ih =>
    simp only [elapsed]
    split
    · rename_i hc; rw [if_pos ⟨hc.1, h n hc.2⟩]; omega
    · split <;> omega

theorem elapsed_start (run : Nat → Bool) {s s' : Nat} (h : s ≤ s') (t : Nat) :
    elapsed run s' t ≤ elapsed run s t := by
  induction t with
  | zero => simp [elapsed]
  | succ n ih =>
    simp only [elapsed]
    split
    · rename_i hc; rw [if_pos ⟨by omega, hc.2⟩]; omega
    · split <;> omega

theorem complete_mono (run : Nat → Bool) (s P : Nat) {t t' : Nat} (h : t ≤ t')
    (hc : complete run s P t) : complete run s P t' :=
  Nat.le_trans hc (elapsed_mono run s h)

/-- Arts. 318–322: more suspension never makes prescription complete earlier. -/
theorem suspension_delays {run1 run2 : Nat → Bool} (h : ∀ i, run1 i = true → run2 i = true)
    (s P t : Nat) (hc : complete run1 s P t) : complete run2 s P t :=
  Nat.le_trans hc (elapsed_sub h s t)

/-- Art. 326 n.º 1: "A interrupção inutiliza … todo o tempo decorrido anteriormente, começando a correr
novo prazo a partir do acto interruptivo". Interruption never makes prescription complete earlier.
Source: DL 47344/1966 [anexo] art. 326 n.º 1 (vigor 1900-01-01). -/
theorem interruption_delays (run : Nat → Bool) {s i : Nat} (h : s ≤ i) (P t : Nat)
    (hc : complete run i P t) : complete run s P t :=
  Nat.le_trans hc (elapsed_start run h t)

/-- Without suspension the uninterrupted end is `s + P` and the interrupted end `i + P`: the delay is
exactly the time already elapsed. -/
theorem interruption_exact (s i P t : Nat) (hP : 0 < P) :
    (complete (fun _ => true) s P t ↔ s + P ≤ t) ∧ (complete (fun _ => true) i P t ↔ i + P ≤ t) := by
  simp only [complete, elapsed_all]; omega

/-- Art. 327 n.º 1 vs n.º 2: the new period starting only at the final decision (transit `j ≥ i`) never
ends before the one starting right after the interrupting act.
Source: DL 47344/1966 [anexo] art. 327 n.ºs 1–2 (vigor 1900-01-01). -/
theorem transit_delays (run : Nat → Bool) {i j : Nat} (h : i ≤ j) (P t : Nat)
    (hc : complete run j P t) : complete run i P t := interruption_delays run h P t hc

/-- Arts. 311 / 326 n.º 2: a longer new period (ordinary after judgment) never ends earlier. -/
theorem longer_period_delays (run : Nat → Bool) (s : Nat) {P P' : Nat} (h : P ≤ P') (t : Nat)
    (hc : complete run s P' t) : complete run s P t := Nat.le_trans h hc

/-- Arts. 318–320 "não começa nem corre": a suspension cause present from the start is the same as a
postponed start. -/
theorem no_start_eq_postponed (run : Nat → Bool) {s s' : Nat} (h : s ≤ s')
    (hoff : ∀ i, s ≤ i → i < s' → run i = false) (t : Nat) :
    elapsed run s t = elapsed run s' t := by
  induction t with
  | zero => simp [elapsed]
  | succ n ih =>
    simp only [elapsed]
    by_cases a : s' ≤ n
    · have : s ≤ n := by omega
      simp [a, this, ih]
    · by_cases b : s ≤ n
      · have := hoff n b (by omega); simp [this, ih]
      · simp [a, b, ih]

/-- Art. 328 + 329: caducidade runs without suspension or interruption, so a prescription of the same
length and start never completes before it. -/
theorem prescription_after_caducidade (run : Nat → Bool) (s P t : Nat) (hs : s ≤ t)
    (hc : complete run s P t) : s + P ≤ t := by
  have := elapsed_le run s t; unfold complete at hc; omega

/-- Art. 302 n.º 1: renunciation is admitted only after the prescription period has run. -/
def renunciationAdmitted (run : Nat → Bool) (s P t : Nat) : Prop := complete run s P t

theorem renunciation_not_before (run : Nat → Bool) (s P t : Nat) (hs : s ≤ t)
    (h : renunciationAdmitted run s P t) : s + P ≤ t := prescription_after_caducidade run s P t hs h

/-! ## 4. Art. 321.º — impediment in the last three months: two readings -/

/-- Reading A: only the part of the impediment `[a, b)` inside the fixed window `[E − M, E)` (M = three
months) is added.
Source: DL 47344/1966 [anexo] art. 321 n.º 1 (vigor 1900-01-01) "A prescrição suspende-se durante o
tempo em que o titular estiver impedido de fazer valer o seu direito, por motivo de força maior, no
decurso dos últimos três meses do prazo." -/
def endA (E M a b : Nat) : Nat := E + (min b E - max a (E - M))

/-- Reading B: the period stops at `max a (E − M)` and resumes at `b` with the remaining time. -/
def endB (E M a b : Nat) : Nat :=
  if max a (E - M) < E ∧ max a (E - M) < b then b + (E - max a (E - M)) else E

theorem readingA_le_B (E M a b : Nat) : endA E M a b ≤ endB E M a b := by
  unfold endA endB; split <;> omega

theorem readingB_after_impediment (E M a b : Nat) (h1 : max a (E - M) < E) (h2 : max a (E - M) < b) :
    b < endB E M a b := by
  unfold endB; rw [if_pos ⟨h1, h2⟩]; omega

theorem readingA_lapses_during_impediment (E M a b : Nat) (h1 : max a (E - M) < E)
    (h2 : E + (E - max a (E - M)) ≤ b) : endA E M a b ≤ b := by
  unfold endA; omega

theorem readingA_eq_B_iff (E M a b : Nat) (h1 : max a (E - M) < E) (h2 : max a (E - M) < b) :
    endA E M a b = endB E M a b ↔ b ≤ E := by
  unfold endA endB; rw [if_pos ⟨h1, h2⟩]; omega

theorem endB_mono_b (E M a : Nat) {b b' : Nat} (h : b ≤ b') : endB E M a b ≤ endB E M a b' := by
  unfold endB; split <;> split <;> omega

theorem end321_ge (E M a b : Nat) : E ≤ endA E M a b ∧ E ≤ endB E M a b := by
  unfold endA endB; constructor
  · omega
  · split <;> omega

/-- Concrete: 90-day window, period ends day 1000, impediment from day 950 to day 1200. -/
example : endA 1000 90 950 1200 = 1050 ∧ endB 1000 90 950 1200 = 1250 := by decide

/-! ## 5. "Não se completa antes de …" floors (320.º, 322.º, 327.º n.º 3), date model -/

def dmax (a b : Date) : Date := if a ≤ b then b else a
def dmin (a b : Date) : Date := if a ≤ b then a else b

/-- Source: DL 47344/1966 [anexo] art. 320 n.º 1 (vigor 2019-02-10) "a prescrição contra ele não se
completa sem ter decorrido um ano a partir do termo da incapacidade"; n.º 3: for maiores acompanhados
"a incapacidade se considera finda, caso não tenha cessado antes, passados três anos sobre o termo do
prazo que seria aplicável se a suspensão se não houvesse verificado". -/
def acompanhadoNamedDay (E incEnd : Date) : Date :=
  dmax E (addYears (dmin incEnd (addYears E 3)) 1)

/-- `acompanhadoNamedDay`, passed from a Sunday or holiday to the next working day.
Source: DL 47344/1966 [anexo] arts. 279 e) and 296 (vigor 1900-01-01). -/
def endAcompanhado (E incEnd : Date) : Date :=
  Law.Prazos.passaFim (acompanhadoNamedDay E incEnd)

theorem acompanhado_named_day_bound {E inc : Date} (hE : Valid E) (hi : WF inc) :
    acompanhadoNamedDay E inc ≤ addYears E 4 := by
  have wE := hE.wf
  have hmin : dmin inc (addYears E 3) ≤ addYears E 3 ∧ WF (dmin inc (addYears E 3)) := by
    unfold dmin; split
    · exact ⟨by assumption, hi⟩
    · refine ⟨Nat.le_refl _, wf_addMonths _ _⟩
  have s1 := addMonths_mono hmin.2 (wf_addMonths _ _) hmin.1 12
  have s2 := addMonths_chain_le E 36 12
  have s4 := le_addMonths hE 48
  unfold acompanhadoNamedDay dmax
  simp only [le_iff_key, addYears, Nat.reduceMul, Nat.reduceAdd] at *
  split <;> omega

theorem acompanhado_ge (E inc : Date) : E ≤ acompanhadoNamedDay E inc := by
  unfold acompanhadoNamedDay dmax; split
  · assumption
  · exact Nat.le_refl _

/-- Source: DL 47344/1966 [anexo] art. 322 (vigor 1900-01-01) "não se completa antes de decorridos
seis meses depois de haver pessoa por quem ou contra quem os direitos possam ser invocados". -/
def herancaNamedDay (E h : Date) : Date := dmax E (addMonths h 6)

/-- `herancaNamedDay`, passed from a Sunday or holiday to the next working day.
Source: DL 47344/1966 [anexo] arts. 279 e) and 296 (vigor 1900-01-01). -/
def endHeranca (E h : Date) : Date := Law.Prazos.passaFim (herancaNamedDay E h)

/-- Source: DL 47344/1966 [anexo] arts. 279 e), 296 and 327 n.º 3 (vigor 1900-01-01) "não se
considera completada a prescrição antes de findarem estes dois meses". The end passes from a Sunday
or holiday. -/
def endAbsolvicaoInstancia (E transit : Date) : Date :=
  Law.Prazos.passaFim (dmax E (addMonths transit 2))

/-- Ends on Sunday, 9 March 2025, pass to the 10th: two years (art. 317), one year after the end of
the incapacity (art. 320), six months (art. 322) and two months (art. 327). -/
example : prescriptionEnd ⟨2023, 3, 9⟩ ⟨.profissaoLiberal, false⟩ = ⟨2025, 3, 10⟩ ∧
    endAcompanhado ⟨2024, 1, 10⟩ ⟨2024, 3, 9⟩ = ⟨2025, 3, 10⟩ ∧
    endHeranca ⟨2024, 1, 10⟩ ⟨2024, 9, 9⟩ = ⟨2025, 3, 10⟩ ∧
    endAbsolvicaoInstancia ⟨2024, 1, 10⟩ ⟨2025, 1, 9⟩ = ⟨2025, 3, 10⟩ := by
  decide +kernel

theorem floors_monotone {E h1 h2 : Date} (w1 : WF h1) (w2 : WF h2) (h : h1 ≤ h2) :
    herancaNamedDay E h1 ≤ herancaNamedDay E h2 := by
  have := addMonths_mono w1 w2 h 6
  unfold herancaNamedDay dmax
  split <;> split <;> simp only [le_iff_key] at * <;> omega

/-! ## 6. Art. 297.º — change of the length of a running period (days) -/

/-- Source: DL 47344/1966 [anexo] art. 297 n.º 1 (vigor 1900-01-01) "o prazo só se conta a partir da
entrada em vigor da nova lei, a não ser que, segundo a lei antiga, falte menos tempo para o prazo se
completar". `s` start, `v ≥ s` entry into force. -/
def endShorter (s oldP v newP : Nat) : Nat := min (s + oldP) (v + newP)

/-- Source: DL 47344/1966 [anexo] art. 297 n.º 2 (vigor 1900-01-01) "computar-se-á neles todo o tempo
decorrido desde o seu momento inicial". -/
def endLonger (s newP : Nat) : Nat := s + newP

def end297 (s oldP v newP : Nat) : Nat :=
  if newP < oldP then endShorter s oldP v newP else endLonger s newP

theorem shorter_le_old (s oldP v newP : Nat) : endShorter s oldP v newP ≤ s + oldP := by
  unfold endShorter; omega

theorem shorter_no_instant_expiry (s oldP v newP : Nat) (h1 : v < s + oldP) (h2 : 0 < newP) :
    v < endShorter s oldP v newP := by unfold endShorter; omega

theorem shorter_ge_retroactive (s oldP v newP : Nat) (hv : s ≤ v) (h : newP ≤ oldP) :
    s + newP ≤ endShorter s oldP v newP := by unfold endShorter; omega

theorem end297_boundary (s P v : Nat) (hv : s ≤ v) : endShorter s P v P = endLonger s P := by
  unfold endShorter endLonger; omega

theorem end297_mono_newP (s oldP v : Nat) {n1 n2 : Nat} (h : n1 ≤ n2) :
    end297 s oldP v n1 ≤ end297 s oldP v n2 := by
  unfold end297 endShorter endLonger; split <;> split <;> omega

/-! ## 7. Caducidade: art. 332.º n.º 1 -/

/-- Source: DL 47344/1966 [anexo] art. 332 n.º 1 (vigor 1900-01-01) "é aplicável o disposto no n.º 3
do artigo 327.º; mas, se o prazo fixado para a caducidade for inferior a dois meses, é substituído por
ele o designado nesse preceito". `twoM` = two months in days. -/
def grace332 (P twoM : Nat) : Nat := if P < twoM then P else twoM

theorem grace332_le (P twoM : Nat) : grace332 P twoM ≤ P ∧ grace332 P twoM ≤ twoM := by
  unfold grace332; split <;> omega

theorem grace332_mono (twoM : Nat) {P Q : Nat} (h : P ≤ Q) : grace332 P twoM ≤ grace332 Q twoM := by
  unfold grace332; split <;> split <;> omega

/-! ## 8. Ages and capacity -/

/-- Source: DL 47344/1966 [anexo] art. 122 (vigor 1978-04-01) "É menor quem não tiver ainda completado
dezoito anos de idade"; art. 130 (vigor 1978-04-01) "Aquele que perfizer dezoito anos de idade adquire
plena capacidade". Ages in completed years. -/
def majority : Nat := 18
def isMinor (age : Nat) : Prop := age < majority

/-- Majority date per art. 279 c) (29 Feb births: 28 Feb). -/
def majorityDate (birth : Date) : Date := addYears birth majority
example : majorityDate ⟨2008, 2, 29⟩ = ⟨2026, 2, 28⟩ := by decide

/-- Source: DL 47344/1966 [anexo] art. 1601 a) (vigor 2025-04-02) "São impedimentos dirimentes … A
idade inferior a 18 anos". -/
def marriageAllowedAge (age : Nat) : Prop := ¬ age < 18

/-- With 1601 a) emancipation by marriage (art. 132, revoked 2025-04-02) has no possible object. -/
theorem marriage_not_minor (age : Nat) (h : marriageAllowedAge age) : ¬ isMinor age := by
  unfold marriageAllowedAge at h; unfold isMinor majority; omega

/-- Source: DL 47344/1966 [anexo] art. 1850 n.º 1 (vigor 2019-02-10) "Têm capacidade para perfilhar
os indivíduos com mais de 16 anos"; art. 127 n.º 1 a) (vigor 1978-04-01) "maior de dezasseis anos". -/
def canPerfilhar (age : Nat) : Prop := 16 < age

/-- Under the *strict completed-years* convention (`age` = completed years, "mais de 16" ↦ `16 < age`)
only 17-year-olds qualify. This is an artefact of the convention, see `minor_perfilha_cont_iff`. -/
theorem minor_perfilha_iff (age : Nat) : (isMinor age ∧ canPerfilhar age) ↔ age = 17 := by
  unfold isMinor canPerfilhar majority; omega

/-- Continuous-age reading of "com mais de 16 anos" (anyone past the 16th birthday, i.e. completed
age ≥ 16 except on the birthday itself). This is the reading the Code's own usage supports: revoked
art. 1612 n.º 1 spoke of the "menor de dezoito anos e maior de dezasseis" while the pre-2025 1601 a)
barred marriage only under 16, so a 16-year-old had to fall within "maior de dezasseis". -/
def canPerfilharCont (age : Nat) : Prop := 16 ≤ age

theorem minor_perfilha_cont_iff (age : Nat) :
    (isMinor age ∧ canPerfilharCont age) ↔ age = 16 ∨ age = 17 := by
  unfold isMinor canPerfilharCont majority; omega

/-- Source: DL 47344/1966 [anexo] art. 488 n.º 2 (vigor 2019-02-10) "Presume-se falta de
imputabilidade nos menores de sete anos". -/
def presumedNonImputable (age : Nat) : Prop := age < 7

/-- Adoption: DL 47344/1966 [anexo] art. 1979 n.ºs 2–3 (vigor 2023-08-18) "Pode ainda adotar quem tiver
mais de 25 anos … Só pode adotar quem não tiver mais de 60 anos … a partir dos 50 anos a diferença de
idades entre o adotante e o adotando não pode ser superior a 50 anos"; art. 1980 n.º 2 (vigor
2025-04-02) "O adotando deve ter menos de 18 anos". (Exceptions n.º 4 — motivos ponderosos — and
n.º 5 — child of the adopter's spouse — not modelled.) Modelling choices: both ages in completed years
with "mais de N" ↦ `N < A` (under a continuous-age reading "não tiver mais de 60 anos" would exclude a
60-year-old past his birthday, so `adopt_60` depends on this convention); the adopter's age is taken at
the confiança (1979 n.º 3) and the child's at the requerimento (1980 n.º 2) but both are a single number
here; `c < A` is redundant given `c < 18 < 25 < A`. -/
def adoptFeasible (A c : Nat) : Prop :=
  25 < A ∧ A ≤ 60 ∧ (50 ≤ A → A ≤ c + 50) ∧ c < 18 ∧ c < A

/-- Source: art. 1981 n.º 1 a) (vigor 1900-01-01) "Do adoptando maior de doze anos". -/
def adopteeConsentNeeded (c : Nat) : Prop := 12 < c

theorem adopt_min_child_age (A c : Nat) (h : adoptFeasible A c) : A ≤ c + 50 := by
  unfold adoptFeasible at h; omega

theorem adopt_60 (c : Nat) : adoptFeasible 60 c ↔ 10 ≤ c ∧ c ≤ 17 := by
  unfold adoptFeasible; omega

theorem adopt_feasible (A : Nat) (h1 : 25 < A) (h2 : A ≤ 60) : adoptFeasible A 17 := by
  unfold adoptFeasible; omega

/-- Art. 125 n.º 1 a)/b) (vigor 2025-04-02), day model: `k` knowledge of the act by the parent, `maj`
majority, `Y` one year. Parent: "no prazo de um ano a contar do conhecimento … mas nunca depois de o
menor atingir a maioridade"; minor: "no prazo de um ano a contar da sua maioridade". -/
def parentMaySue (k maj Y t : Nat) : Prop := k ≤ t ∧ t < k + Y ∧ t < maj
def minorMaySue (maj Y t : Nat) : Prop := maj ≤ t ∧ t < maj + Y
/-- Art. 125 n.º 1 c): heir, within a year of a death occurring before the minor's deadline. -/
def heirMaySue (maj Y death t : Nat) : Prop := death < maj + Y ∧ death ≤ t ∧ t < death + Y

theorem annul125_gap (k maj Y t : Nat) (h1 : k + Y ≤ t) (h2 : t < maj) :
    ¬ parentMaySue k maj Y t ∧ ¬ minorMaySue maj Y t := by
  unfold parentMaySue minorMaySue; omega

theorem heir_deadline_bound (maj Y death t : Nat) (h : heirMaySue maj Y death t) : t < maj + 2 * Y := by
  unfold heirMaySue at h; omega

/-! ## 9. Interest and usury (arts. 559.º, 559.º-A, 1145.º, 1146.º, 806.º) -/

/-- Source: DL 47344/1966 [anexo] art. 1146 n.º 1 (vigor 1900-01-01) "juros anuais que excedam os
juros legais, acrescidos de 3% ou 5%, conforme exista ou não garantia real"; extended to every credit by
art. 559-A (vigor 1900-01-01). `L` legal rate (milli-percent). -/
def capLoan (L : Int) (guarantee : Bool) : Int := L + if guarantee then 3000 else 5000

/-- Source: DL 47344/1966 [anexo] art. 1146 n.º 2 (vigor 1900-01-01) "a cláusula penal que fixar como
indemnização devida pela falta de restituição do empréstimo relativamente ao tempo de mora mais do que o
correspondente a 7% ou 9% acima dos juros legais, conforme exista ou não garantia real". -/
def capPenal (L : Int) (guarantee : Bool) : Int := L + if guarantee then 7000 else 9000

theorem caps_strict (L : Int) :
    capLoan L true < capLoan L false ∧ capLoan L false < capPenal L true ∧
    capPenal L true < capPenal L false := by
  simp [capLoan, capPenal]

theorem penal_minus_loan (L : Int) (g : Bool) : capPenal L g - capLoan L g = 4000 := by
  cases g <;> (simp [capLoan, capPenal]; try omega)

/-- Art. 806 n.º 2 (vigor 1900-01-01): moratory interest is the legal rate "salvo se antes da mora for
devido um juro mais elevado". The second exception ("ou as partes houverem estipulado um juro moratório
diferente do legal") is not modelled; a stipulated moratory rate is checked against 1146 n.º 2 directly. -/
def moratoryRate (L stip : Int) : Int := max L stip

theorem moratory_contract_ok (L stip : Int) (g : Bool) (h : stip ≤ capLoan L g) :
    moratoryRate L stip ≤ capPenal L g := by
  unfold moratoryRate; cases g <;> simp [capLoan, capPenal] at * <;> omega

/-- Effective rate under art. 559 n.º 2 (vigor 1900-01-01) "A estipulação de juros a taxa superior … deve
ser feita por escrito, sob pena de serem apenas devidos na medida dos juros legais" and art. 1146 n.º 3
"considera-se reduzido a esses máximos". -/
def effRate (written g : Bool) (stip L : Int) : Int :=
  if stip ≤ L then stip else if written then min stip (capLoan L g) else L

theorem capLoan_ge (L : Int) (g : Bool) : L + 3000 ≤ capLoan L g := by
  cases g <;> simp [capLoan] <;> omega

theorem eff_le_cap (w g : Bool) (stip L : Int) : effRate w g stip L ≤ capLoan L g := by
  have := capLoan_ge L g
  unfold effRate; split <;> (try split) <;> omega

theorem eff_mono (w g : Bool) (L : Int) {s1 s2 : Int} (h : s1 ≤ s2) :
    effRate w g s1 L ≤ effRate w g s2 L := by
  have := capLoan_ge L g
  unfold effRate; split <;> split <;> (try split) <;> (try split) <;> omega

theorem eff_lipschitz (w g : Bool) (L : Int) {s1 s2 : Int} (h : s1 ≤ s2) :
    effRate w g s2 L - effRate w g s1 L ≤ s2 - s1 := by
  have := capLoan_ge L g
  unfold effRate; split <;> split <;> (try split) <;> (try split) <;> omega

theorem eff_written_ge (g : Bool) (stip L : Int) : effRate false g stip L ≤ effRate true g stip L := by
  have := capLoan_ge L g
  unfold effRate; split <;> simp <;> omega

/-- Competing (multiplicative) reading of "acrescidos de 3% ou 5%": L × (1 + 3 %). -/
def capLoanMult (L : Int) (guarantee : Bool) : Int := L + L * (if guarantee then 3 else 5) / 100

theorem mult_reading_stricter (L : Int) (g : Bool) (h0 : 0 ≤ L) (h1 : L < 100000) :
    capLoanMult L g < capLoan L g := by
  cases g <;> simp [capLoanMult, capLoan] <;> omega

theorem mult_reading_zero (g : Bool) (stip : Int) (h : 0 < stip) : capLoanMult 0 g < stip := by
  cases g <;> simp [capLoanMult] <;> omega

/-- Compound vs simple, exact: base `B` (= 100 000 for milli-percent), rate `r`, `n` annual
capitalizations (art. 560 n.º 2, vigor 1900-01-01: "Só podem ser capitalizados os juros correspondentes
ao período mínimo de um ano"). `B^n (B + n r) ≤ B (B + r)^n`. -/
theorem anatocism_ge_simple (B r : Nat) : ∀ n : Nat, B ^ n * (B + n * r) ≤ B * (B + r) ^ n
  | 0 => by simp
  | n + 1 => by
    have ih := anatocism_ge_simple B r n
    have h1 : B * (B + r) ^ (n+1) = (B + r) * (B * (B + r) ^ n) := by
      rw [Nat.pow_succ]; grind
    have h2 : (B + r) * (B ^ n * (B + n * r)) ≤ (B + r) * (B * (B + r) ^ n) :=
      Nat.mul_le_mul_left _ ih
    have h3 : B ^ (n+1) * (B + (n+1) * r) + B ^ n * (n * r * r)
        = (B + r) * (B ^ n * (B + n * r)) := by
      rw [Nat.pow_succ]; grind
    omega

/-- Moratory interest (art. 806 n.º 1: "a indemnização corresponde aos juros a contar do dia da
constituição em mora"), exact, units of 10⁻⁵ cent·day/365. -/
def moraInterest (C r moraDay t : Nat) : Nat := C * r * (t - moraDay)

/-- Art. 805 n.º 3 (vigor 1900-01-01): for illiquid liability for an illicit fact or risk, mora from the
citation "a menos que já haja então mora". -/
def moraStart805_3 (citation : Nat) (earlier : Option Nat) : Nat :=
  match earlier with
  | some e => min e citation
  | none => citation

theorem moraStart_le_citation (c : Nat) (e : Option Nat) : moraStart805_3 c e ≤ c := by
  cases e <;> simp [moraStart805_3] <;> omega

theorem moraInterest_antitone_start (C r t : Nat) {d1 d2 : Nat} (h : d1 ≤ d2) :
    moraInterest C r d2 t ≤ moraInterest C r d1 t :=
  Nat.mul_le_mul_left _ (by omega)

/-! ## 10. Imputação do cumprimento (art. 785.º) -/

/-- Source: DL 47344/1966 [anexo] art. 785 n.º 1 (vigor 1900-01-01) "presume-se feita por conta,
sucessivamente, das despesas, da indemnização, dos juros e do capital". -/
def impute (p e i j c : Nat) : Nat × Nat × Nat × Nat :=
  let a1 := min p e
  let a2 := min (p - a1) i
  let a3 := min (p - a1 - a2) j
  (a1, a2, a3, min (p - a1 - a2 - a3) c)

theorem impute_sum (p e i j c : Nat) :
    let r := impute p e i j c
    r.1 + r.2.1 + r.2.2.1 + r.2.2.2 = min p (e + i + j + c) := by
  simp only [impute]; omega

theorem impute_capital_last (p e i j c : Nat) (h : 0 < (impute p e i j c).2.2.2) :
    (impute p e i j c).1 = e ∧ (impute p e i j c).2.1 = i ∧ (impute p e i j c).2.2.1 = j := by
  simp only [impute] at *; omega

theorem impute_capital_min (p e i j c x1 x2 x3 x4 : Nat) (h1 : x1 ≤ e) (h2 : x2 ≤ i) (h3 : x3 ≤ j)
    (hs : x1 + x2 + x3 + x4 = p) : (impute p e i j c).2.2.2 ≤ x4 := by
  simp only [impute]; omega

/-! ## 11. Cláusula penal (arts. 810.º–812.º) -/

/-- Source: DL 47344/1966 [anexo] art. 811 n.º 2 (vigor 1900-01-01) "obsta a que o credor exija
indemnização pelo dano excedente, salvo se outra for a convenção das partes"; n.º 3 "O credor não pode em
caso algum exigir uma indemnização que exceda o valor do prejuízo". Literal reading. -/
def recover811 (P D : Nat) (excessAgreed : Bool) : Nat :=
  min (if excessAgreed then max P D else P) D

theorem penal_le_damage (P D : Nat) (x : Bool) : recover811 P D x ≤ D := by
  unfold recover811; omega

/-- Art. 812 n.º 1 (vigor 1900-01-01): equitable reduction of a manifestly excessive penalty. Under the
literal 811 n.º 3 a reduction to any `R` with `D ≤ R ≤ P` changes nothing. -/
theorem reduction812_ineffective (P R D : Nat) (x : Bool) (h1 : D ≤ R) (h2 : R ≤ P) :
    recover811 R D x = recover811 P D x := by
  unfold recover811; cases x <;> simp <;> omega

/-- Doctrinal reading: 811 n.º 3 only bars cumulating the penalty with damages beyond it; a penalty
can exceed the damage and 812 is the only control. -/
def recoverDoctrinal (P D : Nat) (excessAgreed : Bool) (reduced : Nat) : Nat :=
  if excessAgreed then max (min P reduced) D else min P reduced

theorem reduction812_effective_doctrinal :
    recoverDoctrinal 1000 100 false 300 ≠ recoverDoctrinal 1000 100 false 1000 := by decide

/-! ## 12. Compensação (art. 847.º) -/

/-- Source: DL 47344/1966 [anexo] art. 847 n.º 2 (vigor 1900-01-01) "Se as duas dívidas não forem de
igual montante, pode dar-se a compensação na parte correspondente." -/
def compensate (a b : Nat) : Nat × Nat := (a - min a b, b - min a b)

theorem compensate_one_zero (a b : Nat) : (compensate a b).1 = 0 ∨ (compensate a b).2 = 0 := by
  simp only [compensate]; omega

theorem compensate_diff (a b : Nat) :
    ((compensate a b).1 : Int) - (compensate a b).2 = (a : Int) - b := by
  simp only [compensate]; omega

/-! ## 13. Solidarity and divisible obligations (arts. 512.º, 516.º, 524.º, 526.º, 534.º) -/

/-- Equal shares of `D` cents among `n` debtors (presumption of 516; 534 for divisible obligations);
the remainder cents go to the first debtors.
Source: DL 47344/1966 [anexo] art. 516 (vigor 1900-01-01) "presume-se que os devedores ou credores
solidários comparticipam em partes iguais na dívida". -/
def eqShare (D n i : Nat) : Nat := D / n + if i < D % n then 1 else 0

theorem sum_range_step (q r : Nat) : ∀ n : Nat,
    ((List.range n).map (fun i => q + if i < r then 1 else 0)).sum = n * q + min r n
  | 0 => by simp
  | n + 1 => by
    have ih := sum_range_step q r n
    simp only [List.range_succ, List.map_append, List.sum_append_nat, ih, List.map_cons,
      List.map_nil, List.sum_cons, List.sum_nil]
    split <;> rw [Nat.succ_mul] <;> omega

theorem eqShare_sum (D n : Nat) (hn : 0 < n) :
    ((List.range n).map (eqShare D n)).sum = D := by
  have h := sum_range_step (D / n) (D % n) n
  have hm : D % n < n := Nat.mod_lt _ hn
  have := Nat.div_add_mod D n
  show ((List.range n).map (fun i => D / n + if i < D % n then 1 else 0)).sum = D
  rw [h]; omega

theorem eqShare_fair (D n i j : Nat) : eqShare D n i ≤ eqShare D n j + 1 := by
  unfold eqShare; split <;> split <;> omega

/-- The `i`-th entry (0 if out of range). -/
def nth : List Nat → Nat → Nat
  | [], _ => 0
  | x :: _, 0 => x
  | _ :: xs, n + 1 => nth xs n

/-- Remove the `i`-th entry. -/
def dropAt : List Nat → Nat → List Nat
  | [], _ => []
  | _ :: xs, 0 => xs
  | x :: xs, n + 1 => x :: dropAt xs n

theorem sum_dropAt : ∀ (l : List Nat) (i : Nat), i < l.length → (dropAt l i).sum + nth l i = l.sum
  | [], _, h => by simp at h
  | x :: xs, 0, _ => by simp [dropAt, nth]; omega
  | x :: xs, n + 1, h => by
    have := sum_dropAt xs n (by simp at h; omega)
    simp [dropAt, nth]; omega

/-- Art. 524 (vigor 1900-01-01) "O devedor que satisfizer o direito do credor além da parte que lhe
competir tem direito de regresso contra cada um dos condevedores, na parte que a estes compete":
full payment by debtor `i`; the claims are the others' shares and total debt − own share. -/
theorem regress_full (shares : List Nat) (i : Nat) (h : i < shares.length) :
    (dropAt shares i).sum = shares.sum - nth shares i ∧
    shares.sum - (dropAt shares i).sum = nth shares i := by
  have := sum_dropAt shares i h; omega

/-- Reading R1 of 524 for a *partial* payment `p` (si ≤ p < D): each co-debtor owes his whole share.
The payer's final burden `p − (D − si)` is below his own share `si`. (Pure arithmetic on the reading's
formula; no `def` of 524 is involved. R1 is a strawman literal reading, not one defended in doctrine.) -/
theorem regressR1_overcompensates (D si p : Int) (h1 : p < D) :
    p - (D - si) < si := by omega

/-- … and the payer even profits when `p < D − si`. -/
example : (60 : Int) - (100 - 30) < 0 := by decide

theorem sum_map_mul (c : Nat) : ∀ l : List Nat, (l.map (fun s => s * c)).sum = l.sum * c
  | [] => by simp
  | x :: xs => by simp [sum_map_mul c xs, Nat.add_mul]

/-- Reading R2: co-debtor `j` owes `(p − si)·sj / (D − si)`; the numerators sum to `(p−si)(D−si)`, i.e.
the payer recovers exactly `p − si` and bears exactly his share. -/
theorem regressR2_exact (others : List Nat) (D p si : Nat) (hD : others.sum + si = D) :
    (others.map (fun s => s * (p - si))).sum = (p - si) * (D - si) := by
  rw [sum_map_mul, Nat.mul_comm]; congr 1; omega

/-- Art. 526 n.º 1 (vigor 1900-01-01): the insolvent's share `x` "é … repartida proporcionalmente entre
todos os demais". Scaled by `S = Σ solvent shares`, new share `sj (S + x)`; the total is `S·(S + x)`, i.e.
exactly the debt `S + x`. -/
theorem redistribute526_sum (solvent : List Nat) (x : Nat) :
    (solvent.map (fun s => s * (solvent.sum + x))).sum = solvent.sum * (solvent.sum + x) :=
  sum_map_mul _ solvent

theorem redistribute526_ge (s S x : Nat) : s * S ≤ s * (S + x) := Nat.mul_le_mul_left _ (by omega)

/-! ## 14. Mútuo — due date without term (art. 1148.º) -/

/-- Source: DL 47344/1966 [anexo] art. 1148 n.º 1 (vigor 1900-01-01) "tratando-se de mútuo gratuito, só
se vence trinta dias após a exigência do seu cumprimento". -/
def dueGratuitous (demand : Date) : Date := demand.addDays 30

example : dueGratuitous ⟨2026, 12, 9⟩ = ⟨2027, 1, 8⟩ := by decide

end Law.Civil.GeralObrigacoes
