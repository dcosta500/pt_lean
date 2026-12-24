import Law.Common
import Law.Prazos.Auxiliares

/-!
# Código do Trabalho — parenthood (beyond the initial leave), minors, working students, probation
# denúncia, continuous training, fixed-term and temporary-agency limits

## What is formalized (all text read from `data/dre.sqlite3`; `Lei 7/2009 [anexo]` unless stated)
* **Parenthood**: art. 38.º n.º 1 (14–30 days), 38.º-A n.ºs 1–2 (3 days), 44.º n.ºs 1–3, 8 (adoption
  leave, +30 / +2 days per extra adoption, 14-day floor for the surviving spouse), 46.º n.º 5 (three
  dispensas for the father), 47.º n.ºs 3–6 (dispensa para amamentação: 2 × 1 h, +30 min per twin,
  part-time proportional with 30-min floor), 49.º n.ºs 1–3 (30 / 15 days + 1 per extra child),
  50.º n.º 1 (30 days for the grandparent), 51.º n.ºs 1–2 (licença parental complementar, five
  modalities, ≤ 3 periods), 52.º n.ºs 1, 2, 7 (2 / 3 years, default 6 months), 53.º n.ºs 1, 3, 4
  (6 months → 4 years → 6 years → unlimited), 54.º n.ºs 1, 5 (5 h/week; pay only beyond the days
  substitutable by vacation days — with 238.º n.º 5 and 257.º n.º 1 a) re-stated), 55.º n.ºs 3–4
  (half time, 2 / 3 / 4 years), 56.º n.ºs 3–4 (flexible schedule), 57.º n.ºs 1, 3–6, 8 (procedure
  and tacit acceptance), 59.º n.º 1, 60.º n.º 1 a) (112 days, half before birth), 63.º n.ºs 4, 6.
  For comparison 40.º n.ºs 1, 3, 6 and 42.º n.º 3, 43.º n.ºs 1, 2, 4 are re-stated (they are
  formalized in `Law/Trabalho/Tempo.lean`; here they are only used for the adoption parity).
* **Minors**: arts. 67.º n.º 4, 69.º n.º 3, 73.º n.ºs 1, 3 (re-stated), 75.º n.ºs 1–3, 77.º n.ºs 1–2,
  78.º n.ºs 1–3, 79.º n.ºs 1–2, 80.º n.º 1, 82.º n.ºs 1–3; compared with the adult rules
  213.º n.º 1, 214.º n.º 1, 232.º n.º 1 (re-stated) and with CP (DL 48/1995) arts. 41.º
  n.º 1, 47.º n.º 1, 76.º n.º 1 (re-stated).
* **Working students**: arts. 90.º n.º 3, 91.º n.º 1 a)–d), 6, 96.º n.º 4.
* **Probation**: art. 114.º n.ºs 2–4 with 112.º n.ºs 1–2 re-stated.
* **Training**: arts. 131.º n.ºs 2, 5, 6, 132.º n.ºs 1, 6.
* **Fixed term**: arts. 140.º n.ºs 2–4, 142.º n.ºs 1–3, 148.º n.ºs 2–5, 149.º n.ºs 2–4
  (148.º n.º 1 and 149.º n.º 4 re-stated), 143.º n.º 1 (re-stated) vs 179.º n.º 1.
* **Intermittent work**: 159.º n.º 2, 160.º n.º 2. **Temporary agency work**: 175.º n.ºs 1–2,
  178.º n.º 2, 179.º n.º 1, 182.º n.ºs 1–4, 8, 184.º n.º 2 a), 185.º n.º 8.

Units: days, months, hours or minutes as `Nat` (stated per definition); money in cents; rates in
milli-percent where needed. RMMG, base pay and vacation days beyond 22 are parameters.

## FINDINGS
* `adoption_birth_parity`: for every number `k ≥ 1` of children, a multiple adoption (44.º n.º 3)
  extends the initial and the father's leave by exactly what a multiple birth does (40.º n.º 6,
  43.º n.º 4): +30 days and +2 days per extra child. `adoption_floor_lt_birth_floor`: but the floor
  for the surviving parent is 14 days for adoption (44.º n.º 8) vs 30 for birth (42.º n.º 3) — the
  adoptive survivor gets strictly less exactly when fewer than 30 days remain.
* `twins_overflow_two_periods`: 47.º n.º 3 fixes "dois períodos … com a duração máxima de uma hora
  cada" (≤ 120 min) while n.º 4 adds 30 min per twin: for every multiple birth the daily dispensa
  cannot be taken in the n.º 3 format, so n.º 4 implicitly derogates from n.º 3; for part-timers
  (n.º 6: one period ≤ 1 h plus a remainder period without cap) the problem does not arise
  (`parttime_always_fits`). `pt_floor_binds_iff`: the 30-min floor of n.º 5 binds (single child, minutes
  rounded down) — i.e. the result is 30 min — exactly when `120·pt < 31·ft` (ratio below 31/120); it
  strictly raises the proportional amount exactly when `120·pt < 30·ft` (ratio below 1/4,
  `pt_floor_raises_iff`); between the two the 30 comes from rounding, not from the floor; `pt_dispensa_mono` / `pt_dispensa_le_full`: the
  reduced dispensa is monotone in the part-time hours and never exceeds the full-time one.
* `falta49_overlap`: a disabled child aged ≥ 12 (if adult, living in the worker's household) falls
  literally under both 49.º n.º 1 (30 days) and n.º 2 (15 days); `falta49_cliff`: for a non-disabled
  child the yearly allowance drops by 15 days at the 12th birthday (30 + k → 15 + k; halves for one
  child).
* `complementar_b_double`, `complementar_ranking`: measured in absence-equivalent, modality b) of
  51.º n.º 1 (12 months half time) gives **twice** the absence of the "full" leave a) (3 months);
  c) gives half; d) and e) equal a).
* `leave_chain_fits_before_6`: initial leave (≤ 210 days without twins/premature extras), father's
  exclusive leave, both parents' complementary leave in the most generous modality b) taken
  successively and the maximal assistance leave of 52.º (3 years, months counted as 31 days) all fit,
  back-to-back, before the child's 6th birthday (51.º n.º 1's age cap, read strictly as "before the
  6th birthday"); `leave_chain_slack`: up to 134 extra initial-leave days (twins, hospital,
  prematurity) still fit. Caveat: the age cap binds only the 51.º leaves, not the 52.º leave (whose
  text has no age cap), so the legally relevant bound is `leave51_within_cap`: the 51.º part ends
  before age 6 for any initial leave ≤ 1460 days — the age cap never cuts such a chain in practice.
* `ct54_paid_share`: under 54.º n.º 5 + 238.º n.º 5 + 257.º n.º 1 a), pay is due only for the part of
  the reduction exceeding the absences substitutable by vacation days: of a 5 h/week reduction over a
  full year (260 h), at most `8·(v − 20)` hours (v = vacation days, 8 h days) are unpaid (or bought
  back with vacation days); with the 22-day minimum 16 h unpaid and 244 h (≈ 94 %) paid by the
  employer; the paid share stays ≥ 90 % exactly up to 23 vacation days (`ct54_paid_ge90_iff`).
* `ct57_max_duration`, `ct57_lead_time_short`: the refusal procedure of 57.º can last up to 65 days
  after receipt of the request (20 + 5 + 5 + 30 + 5), more than twice the 30-day lead time of n.º 1,
  so the requested start date can pass before the employer's final answer is due.
* `flex56_relaxes_213`: the flexible schedule of 56.º n.º 4 (6 consecutive hours, ≤ 10 h/day) is
  *less* protective than the general rule 213.º n.º 1 (5 h consecutive unless the day exceeds 10 h)
  for every day of at most 10 hours. `flex56_band`: the earliest-start/latest-end band of a 56.º
  n.º 3 schedule is at least 7/6 of the daily normal period (unless the windows are reduced to fit the
  establishment's opening hours, n.º 3 b) in fine, not modelled).
* `minor_consec_stricter`, `minor_daily_rest_stricter`: for every age and day length, 77.º n.º 1 and
  78.º n.º 1 are strictly stricter than 213.º n.º 1 / 214.º n.º 1. `minor_reduced_rest_unbounded`,
  `minor_weekly_not_stricter`: but 78.º n.º 2 sets no numeric floor for the reduced rest (literally it
  can drop below the adult 11 h; only reading 214.º as a floor keeps minors at least as protected —
  `floor_reading_protects`; both hold by construction of the two readings, and the literal one ignores
  the qualitative limits "não afecte a sua segurança ou saúde" and compensation within three days), and under 79.º n.º 2 a 16-17-year-old's weekly rest (1 day) is
  *equal* to the adult minimum of 232.º n.º 1.
* `u16_single_break_max_work`, `u16_rest_implied`, `u16_rest_tight`: for under-16s, one 77.º
  interval caps the day at exactly 8 h of work (= 73.º n.º 1), and any such day repeated at a fixed
  start leaves ≥ 14 h of rest — the 78.º n.º 1 minimum is *implied* by 73.º + 77.º, with equality at
  the 2-hour interval: the 2-hour cap of 77.º n.º 1 is exactly what 78.º permits. `o16_rest_slack`:
  for 16–17-year-olds the 12 h rest binds only if an IRCT lengthens the interval beyond 4 h.
* `pluriemprego_not_compositional`: each employer can respect 73.º while the sum breaks 80.º n.º 1.
* `ct82_fine_exceeds_cp`, `ct82_recid_harsher_than_cp76`: doubling under 82.º n.º 2 pushes the fine
  to 480 days (> the "em regra" 360 of CP 47.º), and the tripled recidivist minimum of n.º 3 is always
  above the CP 76.º (+1/3) one; `ct82_frames_consistent`: all four frames stay non-empty.
* `student_cliff_20h`, `student_remaining_mono_hours`, `student_remaining_not_mono_minutes`: the 90.º
  n.º 3 table gives nothing below 20 h (a 19 h worker works 19 h, a 20 h worker 17 h); above 20 h the
  remaining work time is monotone in whole hours but not with fractional schedules (−59 min jump at
  each band edge). `minor_student_not_mono`: with the 69.º n.º 3 doubling it is non-monotone even in
  whole hours (29 h → 23 h worked, 30 h → 22 h). `exam_two_per_discipline`: 91.º n.º 1 a)–d) covers
  at most 2 single-day exams per discipline per year.
* `probation_30_dead_for_general`, `probation_end_mono`, `probation_overrun_iff`: the 30-day notice of
  114.º n.º 3 can never apply to the 90-day probation of 112.º n.º 1 a) nor to any fixed-term
  probation; the end date `d + notice(d)` is monotone with jumps of 8 and 24 days; with a 90/180/240
  day period the notice runs past the end of the probation exactly for denúncias after day 83/150/210.
* `training_literal_not_mono`, `training_teleo_mono`: read literally, 131.º n.º 2 gives a 2-month
  fixed-term worker 40 h but a 3-month one 10 h; the reading "< 3 months ⇒ none" is monotone.
  `training_ten_percent_iff`: "pelo menos 10 %" means `⌈N/10⌉` workers (≥ 1 in any firm).
  `training_lifetime`: a year's 40 h can be anticipated 2 years and survive (as credit) until 5 years
  after it is due — a 7-year window.
* `auto_renewal_once`: with renewals "por igual período" (149.º n.º 2 default), a termo certo chain is
  admissible under 148.º n.º 1 + 149.º n.º 4 iff it has at most one renewal (and the initial term is
  ≤ 12 months if renewed): the second automatic renewal always breaches 149.º n.º 4 and so converts
  the contract (147.º n.º 2 a); also b) when the 24-month cap of 148.º n.º 1 is exceeded).
  `long_motive_two_renewals`: if renewals must also respect the 6-month floor of 148.º n.º 2 (149.º
  n.º 3 reading), contracts under 140.º n.º 2 h) / n.º 4 can never be renewed three times.
* `very_short_two_max`, `very_short_sanction_gain`: 142.º n.ºs 1–2 allow at most two maximal (35-day)
  very-short contracts per year; the sanction of n.º 3 (six months) always exceeds twice the total of
  any compliant set of such contracts.
* `wait179_cliff`: the 1/3 waiting time of 179.º applies only once the utilização cap is *completed*,
  so a contract one month short of the cap triggers none while 143.º's identical formula always
  applies to fixed-term contracts.
* `tt_cap_redundant`: 182.º n.º 4 is implied by 182.º n.º 1 + 178.º n.º 2 (same caps per motive);
  `tt_strict_vs_lax`: whether 149.º n.º 4's "renewals ≤ initial" also applies to agency contracts
  (182.º n.º 2 only displaces the number of renewals) decides whether a 1-month initial term can
  reach the 24-month cap (lax: yes; strict: at most 2 months).
* `intermittent_annual_floor`: under 159.º n.º 2 + 160.º n.º 2 (default 20 %, absent an IRCT) the yearly pay of an intermittent
  worker is at least 32/60 of the full-time annual base pay and grows by 4/5 of a month per extra
  active month. `ett184_readings`: the two readings of "consoante o que for
  mais favorável" differ exactly when the IRCT amount is below 2/3 of max(last pay, RMMG).

Supporting (non-headline) results: `interruption_gap`, `assist52_default_requests`,
`assist53_dominates_52`, `pt55_mirrors`, `night60_after`, `ct63_ate_fim_passado`, `ot75_u16_never`,
`pt67_within_73`, `lead96_mono`, `probation_jumps`, `motive_classes`, `deemed148_ge6`,
`long_motive_two_reachable`, `tt_strict_total`, `multi_user_two_max`.

## Left out
* Purely qualitative rights and procedures (35.º, 36.º, 37.º, 37.º-A, 45.º, 46.º n.ºs 1–4, 46.º-A,
  48.º, 58.º, 61.º, 62.º, 64.º, 65.º lists, 66.º, 72.º, 74.º, 81.º, 83.º), information duties, and
  the contra-ordenação classifications (formalized elsewhere in `Law/Coimas`).
* Probation length/counting (111.º–113.º, in `Law/Trabalho/LTFP.lean`); 148.º n.º 1 / 149.º n.º 4
  divergence with LTFP (same file); compensations for caducidade (`Compensacao.lean`).
* Teletrabalho (165.º–171.º), comissão de serviço (161.º–164.º), part-time (150.º–156.º) and the
  temporary-agency licensing / caução rules (172.º–174.º, 177.º, 186.º–192.º).
* Calendar-exact counting: months are whole months, days are calendar days without holidays, except
  in 63.º n.º 6 (`latestSuit63`).
-/

namespace Law.Trabalho.Parentalidade

/-! ## 1. Short leaves (38.º, 38.º-A) -/

/-- Source: Lei 7/2009 [anexo] art. 38 n.º 1 (vigor 1900-01-01) "licença com duração entre 14 e 30
dias". -/
def interruptionOk (d : Nat) : Prop := 14 ≤ d ∧ d ≤ 30

/-- Source: Lei 7/2009 [anexo] art. 38-A n.ºs 1–2 (vigor 1900-01-01) "até três dias consecutivos". -/
def lutoMax : Nat := 3

/-- The mother's two regimes are disjoint (38.º-A applies "nos casos em que não haja lugar" to 38.º):
every admissible 38.º leave exceeds every 38.º-A absence by at least 11 days. -/
theorem interruption_gap (d a : Nat) (h : interruptionOk d) (ha : a ≤ lutoMax) : a + 11 ≤ d := by
  unfold interruptionOk lutoMax at *; omega

/-! ## 2. Adoption vs birth (40.º, 42.º, 43.º re-stated; 44.º) -/

/-- Initial leave by birth, base + sharing bonus + twins (no hospital extras).
Source: Lei 7/2009 [anexo] art. 40 n.º 1 (vigor 2023-05-01) "120 ou 150 dias consecutivos"; n.º 3
"acrescida em 30 dias"; n.º 6 "acrescido de 30 dias por cada gémeo além do primeiro". -/
def birthInitial (opt150 shared : Bool) (k : Nat) : Nat :=
  (if opt150 then 150 else 120) + (if shared then 30 else 0) + 30 * (k - 1)

/-- Father's exclusive leave on birth.
Source: Lei 7/2009 [anexo] art. 43 n.º 1 (vigor 2023-05-01) "28 dias"; n.º 2 "sete dias de licença";
n.º 4 "acrescem dois dias por cada gémeo além do primeiro". -/
def birthFather (k : Nat) : Nat := 28 + 7 + 2 * (k - 1)

/-- Source: Lei 7/2009 [anexo] art. 44 n.º 1 (vigor 2023-05-01) "direito à licença referida nos n.os 1
a 3 do artigo 40.º"; n.º 3 "No caso de adoções múltiplas, o período de licença referido no n.º 1 é
acrescido de 30 dias … por cada adoção além da primeira". -/
def adoptInitial (opt150 shared : Bool) (k : Nat) : Nat :=
  (if opt150 then 150 else 120) + (if shared then 30 else 0) + 30 * (k - 1)

/-- Source: Lei 7/2009 [anexo] art. 44 n.º 2 (vigor 2023-05-01) "licença parental exclusiva do pai, nos
termos do artigo anterior"; n.º 3 "o período de licença referido no n.º 2 é acrescido de 2 dias, por
cada adoção além da primeira". -/
def adoptFather (k : Nat) : Nat := 28 + 7 + 2 * (k - 1)

theorem adoption_birth_parity (o s : Bool) (k : Nat) :
    adoptInitial o s k = birthInitial o s k ∧ adoptFather k = birthFather k ∧
    adoptInitial o s (k + 2) = adoptInitial o s (k + 1) + 30 ∧
    adoptFather (k + 2) = adoptFather (k + 1) + 2 := by
  unfold adoptInitial birthInitial adoptFather birthFather
  refine ⟨rfl, rfl, ?_, ?_⟩ <;> omega

/-- Source: Lei 7/2009 [anexo] art. 42 n.º 3 (vigor 2023-05-01) "a licença parental inicial a gozar pelo
pai tem a duração mínima de 30 dias"; n.º 1 "ou do período remanescente". -/
def birthSurvivor (remaining : Nat) : Nat := max 30 remaining

/-- Source: Lei 7/2009 [anexo] art. 44 n.º 8 (vigor 2023-05-01) "tem direito
a licença correspondente ao período não gozado ou a um mínimo de 14 dias". -/
def adoptSurvivor (remaining : Nat) : Nat := max 14 remaining

theorem adoption_floor_lt_birth_floor (r : Nat) :
    adoptSurvivor r ≤ birthSurvivor r ∧ (adoptSurvivor r < birthSurvivor r ↔ r < 30) ∧
    birthSurvivor r - adoptSurvivor r ≤ 16 := by
  unfold adoptSurvivor birthSurvivor; refine ⟨?_, ?_, ?_⟩ <;> omega

/-- Source: Lei 7/2009 [anexo] art. 46 n.º 5 (vigor 1900-01-01) "O pai tem direito a três dispensas do
trabalho para acompanhar a grávida às consultas pré-natais". -/
def paiDispensas : Nat := 3

/-! ## 3. Dispensa para amamentação ou aleitação (47.º), minutes per day -/

/-- Full-time daily dispensa for `k ≥ 1` children.
Source: Lei 7/2009 [anexo] art. 47 n.º 3 (vigor 1900-01-01) "dois períodos distintos, com a duração
máxima de uma hora cada"; n.º 4 "acrescida de mais 30 minutos por cada gémeo além do primeiro". -/
def dispFull (k : Nat) : Nat := 2 * 60 + 30 * (k - 1)

/-- Part-time daily dispensa, part-time weekly hours `pt` over full-time `ft`.
Source: Lei 7/2009 [anexo] art. 47 n.º 5 (vigor 1900-01-01) "reduzida na proporção do respectivo
período normal de trabalho, não podendo ser inferior a 30 minutos". -/
def dispPT (k pt ft : Nat) : Nat := max 30 (dispFull k * pt / ft)

/-- A daily amount fits the n.º 3 format: two periods of at most one hour each. -/
def fitsTwoHours (d : Nat) : Prop := ∃ a b, a ≤ 60 ∧ b ≤ 60 ∧ a + b = d

/-- Source: Lei 7/2009 [anexo] art. 47 n.º 6 (vigor 1900-01-01) "gozada em período não superior a uma
hora e, sendo caso disso, num segundo período com a duração remanescente". -/
def fitsPT (d : Nat) : Prop := ∃ a b, a ≤ 60 ∧ a + b = d ∧ (b = 0 ∨ a = 60)

theorem twins_overflow_two_periods (k : Nat) (hk : 2 ≤ k) : ¬ fitsTwoHours (dispFull k) := by
  rintro ⟨a, b, ha, hb, h⟩; unfold dispFull at h; omega

theorem parttime_always_fits (d : Nat) : fitsPT d := by
  by_cases h : d ≤ 60
  · exact ⟨d, 0, h, by omega, Or.inl rfl⟩
  · exact ⟨60, d - 60, by omega, by omega, Or.inr rfl⟩

theorem pt_floor_binds_iff (pt ft : Nat) (hft : 0 < ft) :
    dispPT 1 pt ft = 30 ↔ 120 * pt < 31 * ft := by
  have e : dispFull 1 = 120 := by decide
  unfold dispPT; rw [e]
  have key : 120 * pt / ft < 31 ↔ 120 * pt < 31 * ft := Nat.div_lt_iff_lt_mul hft
  omega

theorem pt_floor_raises_iff (pt ft : Nat) (hft : 0 < ft) :
    dispFull 1 * pt / ft < 30 ↔ 120 * pt < 30 * ft := by
  have e : dispFull 1 = 120 := by decide
  rw [e]; exact Nat.div_lt_iff_lt_mul hft

theorem pt_dispensa_mono (k pt pt' ft : Nat) (h : pt ≤ pt') : dispPT k pt ft ≤ dispPT k pt' ft := by
  unfold dispPT
  have : dispFull k * pt / ft ≤ dispFull k * pt' / ft :=
    Nat.div_le_div_right (Nat.mul_le_mul_left _ h)
  omega

theorem pt_dispensa_le_full (k pt ft : Nat) (h : pt ≤ ft) (hft : 0 < ft) : dispPT k pt ft ≤ dispFull k := by
  unfold dispPT
  have h1 : dispFull k * pt / ft ≤ dispFull k * ft / ft :=
    Nat.div_le_div_right (Nat.mul_le_mul_left _ h)
  rw [Nat.mul_div_cancel _ hft] at h1
  have : 30 ≤ dispFull k := by unfold dispFull; omega
  omega

/-! ## 4. Faltas para assistência (49.º, 50.º) -/

/-- Yearly absence allowance (days) for assistance to a child; `none` = unlimited (hospitalization).
Source: Lei 7/2009 [anexo] art. 49 n.º 1 (vigor 1900-01-01) "filho menor de 12 anos ou,
independentemente da idade, a filho com deficiência ou doença crónica, até 30 dias por ano"; n.º 2
"até 15 dias por ano … filho com 12 ou mais anos de idade"; n.º 3 "acresce um dia por cada filho além
do primeiro". `n` = number of children. -/
def falta49n1 (n : Nat) : Nat := 30 + (n - 1)
def falta49n2 (n : Nat) : Nat := 15 + (n - 1)

def applies49n1 (age : Nat) (disabled : Bool) : Prop := age < 12 ∨ disabled = true
/-- n.º 2 also requires, for an adult child ("no caso de ser maior"), that the child belongs to the
worker's household (`household`). -/
def applies49n2 (age : Nat) (household : Bool) : Prop := 12 ≤ age ∧ (18 ≤ age → household = true)

theorem falta49_overlap (age n : Nat) (hh : Bool) (h : 12 ≤ age) (h18 : age < 18 ∨ hh = true) :
    applies49n1 age true ∧ applies49n2 age hh ∧ falta49n1 n = falta49n2 n + 15 := by
  unfold applies49n1 applies49n2 falta49n1 falta49n2
  refine ⟨by simp, ⟨h, fun h' => ?_⟩, by omega⟩
  rcases h18 with h18 | h18
  · omega
  · exact h18

/-- Allowance actually available to a non-disabled child's parent (only one paragraph applies). -/
def falta49 (age n : Nat) : Nat := if age < 12 then falta49n1 n else falta49n2 n

theorem falta49_cliff (n : Nat) : falta49 11 n = falta49 12 n + 15 ∧
    ∀ a b, a ≤ b → falta49 b n ≤ falta49 a n := by
  unfold falta49 falta49n1 falta49n2
  refine ⟨by simp; omega, fun a b h => ?_⟩
  split <;> split <;> omega

/-- Source: Lei 7/2009 [anexo] art. 50 n.º 1 (vigor 1900-01-01) "até 30 dias consecutivos, a seguir ao
nascimento de neto"; n.º 2 "há apenas lugar a um período de faltas, a gozar por um deles, ou por
ambos em tempo parcial ou em períodos sucessivos". Absences of the two grandparents in half-days. -/
def neto50Ok (halfA halfB : Nat) : Prop := halfA + halfB ≤ 60

/-! ## 5. Licença parental complementar (51.º), assistência (52.º, 53.º), redução (54.º) -/

/-- Modalities of 51.º n.º 1. -/
inductive Modal | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Calendar length (half-months) and absence-equivalent (half-months of full absence).
Source: Lei 7/2009 [anexo] art. 51 n.º 1 (vigor 2023-05-01) "a) Licença parental alargada, por três
meses; b) Trabalho a tempo parcial durante 12 meses, com um período normal de trabalho igual a metade
do tempo completo; c) … durante três meses … metade …; d) … duração total da ausência e da redução do
tempo de trabalho seja igual aos períodos normais de trabalho de três meses; e) Ausências interpoladas
… com duração igual aos períodos normais de trabalho de três meses". -/
def absenceEq : Modal → Nat
  | .a => 6 | .b => 12 | .c => 3 | .d => 6 | .e => 6

def calendarLen : Modal → Option Nat
  | .a => some 6 | .b => some 24 | .c => some 6 | _ => none

theorem complementar_b_double : absenceEq .b = 2 * absenceEq .a ∧ 2 * absenceEq .c = absenceEq .a := by
  decide

theorem complementar_ranking (m : Modal) :
    absenceEq .c ≤ absenceEq m ∧ absenceEq m ≤ absenceEq .b ∧
    (absenceEq m = absenceEq .a ↔ m = .a ∨ m = .d ∨ m = .e) := by
  cases m <;> decide

/-- Source: Lei 7/2009 [anexo] art. 51 n.º 2 (vigor 2023-05-01) "de modo consecutivo ou até três
períodos interpolados". -/
def periods51Ok (periods : List Nat) : Prop := periods.length ≤ 3

/-- Source: Lei 7/2009 [anexo] art. 52 n.º 1 (vigor 1900-01-01) "até ao limite de dois anos"; n.º 2
"No caso de terceiro filho ou mais … três anos" (months). -/
def assist52Cap (childOrder : Nat) : Nat := if 3 ≤ childOrder then 36 else 24

/-- Source: Lei 7/2009 [anexo] art. 52 n.º 7 (vigor 1900-01-01) "a licença tem a duração de seis meses". -/
def assist52Default : Nat := 6

/-- Number of default-length requests until the cap is exhausted. -/
theorem assist52_default_requests (o : Nat) :
    assist52Cap o / assist52Default = (if 3 ≤ o then 6 else 4) ∧ assist52Cap o % assist52Default = 0 := by
  unfold assist52Cap assist52Default; split <;> simp

/-- Cap (months) of 53.º for a disabled / chronically / oncologically ill child; `none` = no cap.
Source: Lei 7/2009 [anexo] art. 53 n.º 1 (vigor 1900-01-01) "período até seis meses, prorrogável até
quatro anos"; n.º 3 "até ao limite máximo de seis anos … confirmada por atestado médico"; n.º 4 "não é
aplicável no caso de filhos com doença prolongada em estado terminal". -/
def assist53Cap (prolonged terminal : Bool) : Option Nat :=
  if terminal then none else if prolonged then some 72 else some 48

theorem assist53_dominates_52 (o : Nat) (p : Bool) :
    ∀ c, assist53Cap p false = some c → assist52Cap o < c := by
  intro c h; unfold assist53Cap at h; unfold assist52Cap
  cases p <;> simp at h <;> subst h <;> split <;> omega

/-- A back-to-back leave chain from birth (months), with the age cap of 51.º n.º 1 ("idade não
superior a seis anos"). `init` = initial leave days (≤ 210 without twin/hospital extras, re-stated
from 40.º n.ºs 1, 3, 7), the father's 43.º leave runs inside it; then both parents' modality b)
(12 months each, successively), then the 52.º leave (≤ 36 months).
Source: Lei 7/2009 [anexo] art. 51 n.º 1 (vigor 2023-05-01) "com idade não superior a seis anos";
art. 52 n.º 1 (vigor 1900-01-01) "Depois de esgotado o direito referido no artigo anterior". -/
def chainEndDays (init assist : Nat) : Nat := init + 2 * 365 + assist * 31

theorem leave_chain_fits_before_6 (init assist o : Nat) (hi : init ≤ 210)
    (ha : assist ≤ assist52Cap o) : chainEndDays init assist + 60 ≤ 6 * 365 := by
  unfold chainEndDays; unfold assist52Cap at ha; split at ha <;> omega

theorem leave_chain_slack (init assist o extra : Nat) (hi : init ≤ 210) (he : extra ≤ 134)
    (ha : assist ≤ assist52Cap o) : chainEndDays (init + extra) assist ≤ 6 * 365 := by
  unfold chainEndDays; unfold assist52Cap at ha; split at ha <;> omega

/-- Only the 51.º part of the chain is subject to the age cap (52.º has no age cap in its text): the two
successive modality-b) leaves end before the 6th birthday iff the initial leave is ≤ 1460 days. -/
theorem leave51_within_cap (init : Nat) : init + 2 * 365 ≤ 6 * 365 ↔ init ≤ 1460 := by omega

/-- Source: Lei 7/2009 [anexo] art. 54 n.º 1 (vigor 1900-01-01) "redução de cinco horas do período
normal de trabalho semanal" (hours). -/
def red54 : Nat := 5

/-- Days of vacation that can be renounced to replace lost pay.
Source: Lei 7/2009 [anexo] art. 238 n.º 5 (vigor 2012-08-01) "renunciar ao gozo de dias de férias que
excedam 20 dias úteis"; art. 257 n.º 1 a) (vigor 1900-01-01) "renúncia a dias de férias em igual
número, até ao permitido pelo n.º 5 do artigo 238.º". -/
def substitutable (vac : Nat) : Nat := vac - 20

/-- Hours of the yearly reduction for which the employer owes no pay (the worker bears them, or —
257.º n.º 1 a) — replaces the pay loss by renouncing vacation days), and hours the employer pays;
`dayH` = daily normal period in hours.
Source: Lei 7/2009 [anexo] art. 54 n.º 5 (vigor 1900-01-01) "salvo quanto à retribuição, que só é
devida na medida em que a redução, em cada ano, exceda o número de faltas substituíveis por perda de
gozo de dias de férias" — the pay is *due* for the part of the reduction exceeding the substitutable
absences. Modelling choice: the substitutable absences (days) are converted to hours at `dayH` h/day. -/
def unpaidHours (vac dayH weeks : Nat) : Nat := min (red54 * weeks) (substitutable vac * dayH)
def paidHours (vac dayH weeks : Nat) : Nat := red54 * weeks - substitutable vac * dayH

theorem ct54_paid_share (vac : Nat) :
    unpaidHours vac 8 52 ≤ 8 * (vac - 20) ∧ paidHours vac 8 52 + unpaidHours vac 8 52 = red54 * 52 ∧
    (vac = 22 → unpaidHours vac 8 52 = 16 ∧ paidHours vac 8 52 = 244) := by
  unfold unpaidHours paidHours red54 substitutable; refine ⟨?_, ?_, ?_⟩ <;> omega

/-- The employer pays at least 90 % of a full year's reduction exactly when the worker has at most 23
vacation days. -/
theorem ct54_paid_ge90_iff (vac : Nat) : 90 * (red54 * 52) ≤ 100 * paidHours vac 8 52 ↔ vac ≤ 23 := by
  unfold paidHours red54 substitutable; omega

/-! ## 6. Part-time and flexible schedule (55.º–57.º), other dispensas (59.º, 60.º), dismissal (63.º) -/

/-- Months of part-time allowed. Source: Lei 7/2009 [anexo] art. 55 n.º 4 (vigor 1900-01-01) "pode ser
prorrogada até dois anos ou, no caso de terceiro filho ou mais, três anos, ou ainda, no caso de filho
com deficiência ou doença crónica, quatro anos"; n.º 3 "metade do praticado a tempo completo". -/
def pt55Cap (childOrder : Nat) (disabled : Bool) : Nat :=
  if disabled then 48 else if 3 ≤ childOrder then 36 else 24

/-- 55.º mirrors 52.º for the ordinary case and 53.º n.º 1 for disability. -/
theorem pt55_mirrors (o : Nat) : pt55Cap o false = assist52Cap o ∧ assist53Cap false false = some (pt55Cap o true) := by
  unfold pt55Cap assist52Cap assist53Cap; simp

/-- A flexible schedule (minutes): daily normal period `p`, mandatory presence `pres`, start and end
windows `w1 w2`, interval `br`.
Source: Lei 7/2009 [anexo] art. 56 n.º 3 (vigor 1900-01-01) "a) … presença obrigatória, com duração
igual a metade do período normal de trabalho diário; b) … cada um com duração não inferior a um terço
do período normal de trabalho diário …; c) … intervalo de descanso não superior a duas horas". -/
structure Flex where
  p : Nat
  pres : Nat
  w1 : Nat
  w2 : Nat
  br : Nat

def Flex.ok (f : Flex) : Prop := 2 * f.pres = f.p ∧ f.p ≤ 3 * f.w1 ∧ f.p ≤ 3 * f.w2 ∧ f.br ≤ 120

/-- Band from the earliest start to the latest end (windows + presence). -/
def Flex.band (f : Flex) : Nat := f.w1 + f.pres + f.w2

/-- Modelling choice: the reduction of the windows allowed by 56.º n.º 3 b) ("podendo esta duração ser
reduzida … período de funcionamento do estabelecimento") is not modelled; with it the band can be
shorter. -/
theorem flex56_band (f : Flex) (h : f.ok) : 7 * f.p ≤ 6 * f.band := by
  unfold Flex.ok at h; unfold Flex.band; omega

/-- Source: Lei 7/2009 [anexo] art. 56 n.º 4 (vigor 1900-01-01) "até seis horas consecutivas de trabalho
e até dez horas de trabalho em cada dia" (minutes). -/
def flexConsec : Nat := 360
def flexDay : Nat := 600

/-- Source: Lei 7/2009 [anexo] art. 213 n.º 1 (vigor 2012-08-01) "não preste mais de cinco horas de
trabalho consecutivo, ou seis horas de trabalho consecutivo caso aquele período seja superior a 10
horas" (minutes; `day` = daily working period). -/
def consec213 (day : Nat) : Nat := if day > 600 then 360 else 300

theorem flex56_relaxes_213 (day : Nat) (h : day ≤ flexDay) : consec213 day < flexConsec := by
  unfold consec213 flexConsec flexDay at *; split <;> omega

/-- The 57.º procedure, in days after receipt of the request.
Source: Lei 7/2009 [anexo] art. 57 n.º 1 (vigor 1900-01-01) "com a antecedência de 30 dias"; n.º 3
"No prazo de 20 dias … comunica"; n.º 4 "apreciação no prazo de cinco dias"; n.º 5 "Nos cinco dias
subsequentes … envia o processo"; n.º 6 "no prazo de 30 dias, notifica"; n.º 8 b) "nos cinco dias
subsequentes à notificação". `t1..t5` = days actually used in each step. -/
def steps57Ok (t1 t2 t3 t4 t5 : Nat) : Prop := t1 ≤ 20 ∧ t2 ≤ 5 ∧ t3 ≤ 5 ∧ t4 ≤ 30 ∧ t5 ≤ 5

def lead57 : Nat := 30

theorem ct57_max_duration (t1 t2 t3 t4 t5 : Nat) (h : steps57Ok t1 t2 t3 t4 t5) :
    t1 + t2 + t3 + t4 + t5 ≤ 65 ∧ (steps57Ok 20 5 5 30 5) := by
  unfold steps57Ok at *; omega

theorem ct57_lead_time_short :
    ∃ t1 t2 t3 t4 t5, steps57Ok t1 t2 t3 t4 t5 ∧ t1 + t2 + t3 + t4 + t5 > 2 * lead57 := by
  exact ⟨20, 5, 5, 30, 5, by unfold steps57Ok; omega, by unfold lead57; omega⟩

/-- Source: Lei 7/2009 [anexo] art. 59 n.º 1 (vigor 1900-01-01) "com filho de idade inferior a 12 meses,
não está obrigada a prestar trabalho suplementar" (age in months). -/
def otExempt59 (pregnant : Bool) (childMonths : Option Nat) : Bool :=
  pregnant || (match childMonths with | some m => decide (m < 12) | none => false)

/-- Night-work dispensa around the birth: `before`, `after` days.
Source: Lei 7/2009 [anexo] art. 60 n.º 1 a) (vigor 1900-01-01) "Durante um período de 112 dias antes e
depois do parto, dos quais pelo menos metade antes da data previsível do mesmo". -/
def night60Ok (before after : Nat) : Prop := before + after = 112 ∧ 56 ≤ before

/-- The post-birth part never exceeds 56 days and always covers at most the 42 mandatory days of
41.º n.º 2 plus 14. -/
theorem night60_after (b a : Nat) (h : night60Ok b a) : a ≤ 56 := by
  unfold night60Ok at h; omega

/-- Source: Lei 7/2009 [anexo] art. 63 n.º 4 (vigor 2023-05-01) "nos 30 dias subsequentes à recepção do
processo, considerando-se em sentido favorável … quando não for emitido"; n.º 6 "a acção ser intentada
nos 30 dias subsequentes à notificação do parecer".

Latest day to sue, from the day number (`Date.toDays`) of the notification. It is an act in court,
so the end passes from a Sunday, a holiday or the férias judiciais (CC 279 e)). The other reading:
the férias do not move it, if the action is urgent (CPT 26 n.º 1 c)). -/
def latestSuit63 (parecerDay : Nat) : Nat := Prazos.ccEndJuizo Prazos.calendario parecerDay 30

/-- The 30 days end on 6 August 2025, in the férias judiciais: the last day is 1 September. -/
example : latestSuit63 (Date.toDays ⟨2025, 7, 7⟩) = Date.toDays ⟨2025, 9, 1⟩ := by decide +kernel

/-- With the opinion notified in its own 30 days, the last day to sue is at most the passed end of
60 days from the receipt of the file. -/
theorem ct63_ate_fim_passado (rececao parecer : Nat) (h : parecer ≤ rececao + 30) :
    latestSuit63 parecer ≤ Prazos.ccEndJuizo Prazos.calendario (rececao + 60) 0 :=
  Prazos.roll_mono _ (show parecer + 30 ≤ rececao + 60 + 0 by omega)

/-! ## 7. Minors (67.º, 69.º, 73.º, 75.º, 77.º–80.º, 82.º) vs adults (203.º, 213.º, 214.º, 232.º) -/

/-- Source: Lei 7/2009 [anexo] art. 77 n.º 1 (vigor 1900-01-01) "não prestar mais de quatro horas de
trabalho consecutivo se tiver idade inferior a 16 anos, ou quatro horas e trinta minutos se tiver
idade igual ou superior a 16 anos" (minutes). -/
def consecMinor (age : Nat) : Nat := if age < 16 then 240 else 270

theorem minor_consec_stricter (age day : Nat) : consecMinor age < consec213 day := by
  unfold consecMinor consec213; split <;> split <;> omega

/-- Source: Lei 7/2009 [anexo] art. 78 n.º 1 (vigor 1900-01-01) "catorze horas consecutivas se tiver
idade inferior a 16 anos, ou doze horas consecutivas se tiver idade igual ou superior a 16 anos". -/
def restMinor (age : Nat) : Nat := if age < 16 then 840 else 720

/-- Source: Lei 7/2009 [anexo] art. 214 n.º 1 (vigor 1900-01-01) "pelo menos, onze horas seguidas". -/
def restAdult : Nat := 660

theorem minor_daily_rest_stricter (age : Nat) : restAdult + 60 ≤ restMinor age := by
  unfold restMinor restAdult; split <;> omega

/-- 78.º n.º 2: for ≥ 16 the rest "pode ser reduzido por instrumento de regulamentação colectiva" with
no numeric floor; n.º 3 disapplies n.º 1 altogether. Literal reading: the reduced value `r` is free.
Source: Lei 7/2009 [anexo] art. 78 n.ºs 2–3 (vigor 1900-01-01). -/
def restMinorReducedLiteral (r : Nat) : Nat := r

/-- Floor reading: the general 214.º rule still applies under the minors' regime. -/
def restMinorReducedFloor (r : Nat) : Nat := max restAdult r

theorem minor_reduced_rest_unbounded : ∃ r, restMinorReducedLiteral r < restAdult :=
  ⟨0, by unfold restMinorReducedLiteral restAdult; omega⟩

theorem floor_reading_protects (r : Nat) : restAdult ≤ restMinorReducedFloor r := by
  unfold restMinorReducedFloor; omega

/-- Weekly rest (hours).
Source: Lei 7/2009 [anexo] art. 79 n.º 1 (vigor 1900-01-01) "dois dias … salvo … trinta e seis horas
consecutivas" (≥ 16 by IRCT); n.º 2 "pode ser de um dia" (≥ 16, cases of 78.º n.ºs 2 or 3).
`mode` 0 = rule, 1 = IRCT 36 h, 2 = one day. -/
def weeklyMinor (age mode : Nat) : Nat :=
  if age < 16 then 48 else if mode = 1 then 36 else if mode = 2 then 24 else 48

/-- Source: Lei 7/2009 [anexo] art. 232 n.º 1 (vigor 1900-01-01) "pelo menos, um dia de descanso por
semana" (hours). -/
def weeklyAdult : Nat := 24

theorem minor_weekly_not_stricter :
    (∀ age mode, weeklyAdult ≤ weeklyMinor age mode) ∧
    (∀ age, 16 ≤ age → weeklyMinor age 2 = weeklyAdult) ∧
    (∀ age mode, age < 16 → weeklyMinor age mode = 2 * weeklyAdult) := by
  unfold weeklyMinor weeklyAdult
  refine ⟨fun a m => ?_, fun a h => ?_, fun a m h => ?_⟩
  · split <;> (try split) <;> (try split) <;> omega
  · rw [if_neg (by omega)]; simp
  · rw [if_pos h]

/-- Daily normal-period caps (minutes).
Source: Lei 7/2009 [anexo] art. 73 n.º 1 (vigor 1900-01-01) "oito horas em cada dia e a quarenta horas
em cada semana"; n.º 3 "trabalhos leves … menor com idade inferior a 16 anos … sete horas … trinta e
cinco horas". -/
def dayCapMinor (lightU16 : Bool) : Nat := if lightU16 then 420 else 480
def weekCapMinor (lightU16 : Bool) : Nat := if lightU16 then 2100 else 2400

/-- A minor's day with a single 77.º interval: blocks `b1 b2`, interval `br` (minutes). -/
def day77Ok (age b1 b2 br : Nat) : Prop :=
  b1 ≤ consecMinor age ∧ b2 ≤ consecMinor age ∧ 60 ≤ br ∧ br ≤ 120

/-- Rest left by repeating the day at the same start time. -/
def restOf (b1 b2 br : Nat) : Nat := 1440 - (b1 + br + b2)

theorem u16_single_break_max_work (age b1 b2 br : Nat) (ha : age < 16) (h : day77Ok age b1 b2 br) :
    b1 + b2 ≤ dayCapMinor false := by
  unfold day77Ok consecMinor at h; unfold dayCapMinor; rw [if_pos ha] at h; simp; omega

theorem u16_rest_implied (age b1 b2 br : Nat) (ha : age < 16) (h : day77Ok age b1 b2 br) :
    restMinor age ≤ restOf b1 b2 br := by
  unfold day77Ok consecMinor at h; unfold restMinor restOf; rw [if_pos ha] at h ⊢; omega

theorem u16_rest_tight : day77Ok 15 240 240 120 ∧ restOf 240 240 120 = restMinor 15 := by
  unfold day77Ok consecMinor restOf restMinor; decide

/-- 16–17: with a 73.º day (≤ 8 h) and the 77.º n.º 1 interval the 12 h rest has ≥ 2 h slack; it
binds only if the interval (lengthened by IRCT, 77.º n.º 2) exceeds 4 h. -/
theorem o16_rest_slack (age b1 b2 br : Nat) (ha : 16 ≤ age) (hw : b1 + b2 ≤ dayCapMinor false) :
    (br ≤ 120 → restMinor age + 120 ≤ restOf b1 b2 br) ∧
    (b1 + b2 = 480 → (restMinor age ≤ restOf b1 b2 br ↔ br ≤ 240)) := by
  unfold restMinor restOf; unfold dayCapMinor at hw; rw [if_neg (by omega)]; simp at hw
  constructor <;> intros <;> omega

/-- Source: Lei 7/2009 [anexo] art. 80 n.º 1 (vigor 1900-01-01) "a soma dos períodos de trabalho não
deve exceder os limites máximos do período normal de trabalho". -/
def pluriOk (light : Bool) (weekly : List Nat) : Prop := weekly.sum ≤ weekCapMinor light

theorem pluriemprego_not_compositional :
    ∃ l : List Nat, (∀ x ∈ l, x ≤ weekCapMinor false) ∧ ¬ pluriOk false l :=
  ⟨[2400, 60], by decide, by unfold pluriOk weekCapMinor; decide⟩

/-- Source: Lei 7/2009 [anexo] art. 75 n.º 1 (vigor 1900-01-01) "não pode prestar trabalho suplementar";
n.º 2 "menor com idade igual ou superior a 16 anos … por um período não superior a cinco dias úteis";
n.º 3 "período equivalente de descanso compensatório, a gozar nas três semanas seguintes". -/
def ot75Ok (age days : Nat) (emergency : Bool) : Prop := 16 ≤ age ∧ emergency = true ∧ days ≤ 5

theorem ot75_u16_never (age d : Nat) (e : Bool) (h : age < 16) : ¬ ot75Ok age d e := by
  unfold ot75Ok; omega

/-- Source: Lei 7/2009 [anexo] art. 67 n.º 4 (vigor 1900-01-01) "a duração semanal do trabalho num número
de horas que, somado à duração escolar ou de formação, perfaça quarenta horas semanais" (minutes). -/
def pt67 (school : Nat) : Nat := 2400 - school

theorem pt67_within_73 (s : Nat) : pt67 s ≤ weekCapMinor false ∧ (s ≤ 2400 → pt67 s + s = 2400) := by
  unfold pt67 weekCapMinor; simp; omega

/-! ### Crime of 82.º against the CP general part -/

/-- Source: DL 48/1995 [corpo] art. 41 n.º 1 (vigor 2007-09-15) "duração mínima de 1 mês" (months). -/
def cpPrisonMin : Nat := 1
/-- Source: DL 48/1995 [corpo] art. 47 n.º 1 (vigor 2007-09-15) "o limite mínimo de 10 dias e o máximo
de 360". -/
def cpFineMin : Nat := 10
def cpFineMax : Nat := 360

/-- Frame (prison min, prison max in months; fine min, max in days).
Source: Lei 7/2009 [anexo] art. 82 n.º 1 (vigor 2012-09-03) "pena de prisão até 2 anos ou com pena de
multa até 240 dias"; n.º 2 "os limites das penas são elevados para o dobro"; n.º 3 "Em caso de
reincidência, os limites mínimos das penas previstas nos números anteriores são elevados para o
triplo". -/
def frame82 (aggravated recid : Bool) : Nat × Nat × Nat × Nat :=
  let f := if aggravated then 2 else 1
  let r := if recid then 3 else 1
  (r * f * cpPrisonMin, f * 24, r * f * cpFineMin, f * 240)

theorem ct82_fine_exceeds_cp : (frame82 true false).2.2.2 > cpFineMax ∧ (frame82 false true).2.2.2 ≤ cpFineMax := by
  decide

/-- Source: DL 48/1995 [corpo] art. 76 n.º 1 (vigor 1900-01-01) "o limite mínimo da pena aplicável ao
crime é elevado de um terço e o limite máximo permanece inalterado" (×3 to stay exact). -/
def cp76Min3 (m : Nat) : Nat := 4 * m

theorem ct82_recid_harsher_than_cp76 (a : Bool) :
    cp76Min3 (frame82 a false).1 < 3 * (frame82 a true).1 ∧
    cp76Min3 (frame82 a false).2.2.1 < 3 * (frame82 a true).2.2.1 := by
  cases a <;> decide

theorem ct82_frames_consistent (a r : Bool) :
    (frame82 a r).1 ≤ (frame82 a r).2.1 ∧ (frame82 a r).2.2.1 ≤ (frame82 a r).2.2.2 := by
  cases a <;> cases r <;> decide

/-! ## 8. Working students (69.º n.º 3, 90.º, 91.º, 96.º) -/

/-- Weekly dispensa (minutes) by weekly normal period `w` (minutes).
Source: Lei 7/2009 [anexo] art. 90 n.º 3 (vigor 1900-01-01) "a) Três horas semanais para período igual
ou superior a vinte horas e inferior a trinta horas; b) Quatro horas … trinta … trinta e quatro …;
c) Cinco horas … trinta e quatro … trinta e oito …; d) Seis horas semanais para período igual ou
superior a trinta e oito horas". -/
def disp90 (w : Nat) : Nat :=
  if w < 1200 then 0 else if w < 1800 then 180 else if w < 2040 then 240 else if w < 2280 then 300 else 360

/-- Source: Lei 7/2009 [anexo] art. 69 n.º 3 (vigor 2012-09-03) "dispensa de trabalho para frequência
de aulas com duração em dobro da prevista no n.º 3 do artigo 90.º". -/
def disp69 (w : Nat) : Nat := 2 * disp90 w

def remaining (w : Nat) : Nat := w - disp90 w
def remainingMinor (w : Nat) : Nat := w - disp69 w

theorem student_cliff_20h : remaining 1140 = 1140 ∧ remaining 1200 = 1020 := by decide

theorem student_remaining_mono_hours (h h' : Nat) (h20 : 20 ≤ h) (hh : h ≤ h') :
    remaining (60 * h) ≤ remaining (60 * h') := by
  unfold remaining disp90
  repeat' split
  all_goals omega

theorem student_remaining_not_mono_minutes :
    remaining 1799 > remaining 1800 ∧ remaining 2039 > remaining 2040 ∧ remaining 2279 > remaining 2280 := by
  decide

theorem minor_student_not_mono :
    remainingMinor (60 * 29) > remainingMinor (60 * 30) ∧ remainingMinor (60 * 33) > remainingMinor (60 * 34) ∧
    remainingMinor (60 * 37) > remainingMinor (60 * 38) := by decide

/-- Absence days for `n` single-exam days of one discipline in a year (each: day of the exam + the day
before), capped. Source: Lei 7/2009 [anexo] art. 91 n.º 1 (vigor 1900-01-01) "a) No dia da prova e no
imediatamente anterior; … d) … não podem exceder quatro dias por disciplina em cada ano lectivo". -/
def examDays (n : Nat) : Nat := min (2 * n) 4

theorem exam_two_per_discipline (n : Nat) : examDays n = 2 * n ↔ n ≤ 2 := by
  unfold examDays; omega

/-- Source: Lei 7/2009 [anexo] art. 91 n.º 6 (vigor 1900-01-01) "sendo retribuídas até 10 faltas em cada
ano lectivo". -/
def paidTravel (n : Nat) : Nat := min n 10

/-- Lead time (days) to request unpaid leave of `d` days.
Source: Lei 7/2009 [anexo] art. 96 n.º 4 (vigor 1900-01-01) "a) Quarenta e oito horas … no caso de um
dia de licença; b) Oito dias, no caso de dois a cinco dias de licença; c) 15 dias, no caso de mais de
cinco dias". -/
def lead96 (d : Nat) : Nat := if d ≤ 1 then 2 else if d ≤ 5 then 8 else 15

theorem lead96_mono (d d' : Nat) (h : d ≤ d') : lead96 d ≤ lead96 d' := by
  unfold lead96; repeat' split
  all_goals omega

/-! ## 9. Probation: denúncia (114.º) with the durations of 112.º re-stated -/

/-- Source: Lei 7/2009 [anexo] art. 112 n.º 1 (vigor 1900-01-01) "a) 90 dias …; b) 180 dias …;
c) 240 dias"; n.º 2 "a) 30 dias …; b) 15 dias". `kind` 0..4. -/
def probLen : Nat → Nat
  | 0 => 90 | 1 => 180 | 2 => 240 | 3 => 30 | _ => 15

/-- Source: Lei 7/2009 [anexo] art. 114 n.º 2 (vigor 2023-05-01) "durado mais de 60 dias … aviso prévio
de sete dias"; n.º 3 "durado mais de 120 dias … aviso prévio de 30 dias". -/
def notice114 (d : Nat) : Nat := if d > 120 then 30 else if d > 60 then 7 else 0

theorem probation_30_dead_for_general (k d : Nat) (hk : k = 0 ∨ 3 ≤ k) (hd : d ≤ probLen k) :
    notice114 d ≤ 7 ∧ (3 ≤ k → notice114 d = 0) := by
  unfold notice114
  rcases hk with rfl | hk
  · simp [probLen] at hd; constructor <;> (try intro) <;> (repeat' split) <;> omega
  · have : probLen k ≤ 30 := by
      match k, hk with
      | 3, _ => decide
      | n + 4, _ => simp [probLen]
    constructor <;> (try intro) <;> (repeat' split) <;> omega

/-- Effective end (day count from the start) of a denúncia made on day `d`. -/
def endOf (d : Nat) : Nat := d + notice114 d

theorem probation_end_mono (d d' : Nat) (h : d ≤ d') : endOf d ≤ endOf d' := by
  unfold endOf notice114; repeat' split
  all_goals omega

theorem probation_jumps : endOf 61 = endOf 60 + 8 ∧ endOf 121 = endOf 120 + 24 := by decide

theorem probation_overrun_iff (d : Nat) :
    (d ≤ 90 → (90 < endOf d ↔ 83 < d)) ∧ (d ≤ 180 → (180 < endOf d ↔ 150 < d)) ∧
    (d ≤ 240 → (240 < endOf d ↔ 210 < d)) := by
  unfold endOf notice114
  refine ⟨fun h => ?_, fun h => ?_, fun h => ?_⟩ <;> (repeat' split) <;> omega

/-- Source: Lei 7/2009 [anexo] art. 114 n.º 4 (vigor 2023-05-01) "determina o pagamento da retribuição
correspondente ao aviso prévio em falta" (days of pay). -/
def inLieu (d given : Nat) : Nat := notice114 d - given

/-! ## 10. Continuous training (131.º, 132.º) -/

/-- Hours due in a year for a fixed-term worker with `m` months of contract in that year.
Source: Lei 7/2009 [anexo] art. 131 n.º 2 (vigor 2019-10-01) "um número mínimo de quarenta horas de
formação contínua ou, sendo contratado a termo por período igual ou superior a três meses, a um número
mínimo de horas proporcional à duração do contrato nesse ano". Literal reading: < 3 months falls under
the general 40 h; teleological reading: < 3 months gives nothing. (Hours ×12 to stay exact.) -/
def trainLiteral12 (m : Nat) : Nat := if 3 ≤ m then 40 * m else 40 * 12
def trainTeleo12 (m : Nat) : Nat := if 3 ≤ m then 40 * m else 0

theorem training_literal_not_mono : trainLiteral12 2 > trainLiteral12 3 ∧ trainLiteral12 12 = 40 * 12 := by
  decide

theorem training_teleo_mono (m m' : Nat) (h : m ≤ m') : trainTeleo12 m ≤ trainTeleo12 m' := by
  unfold trainTeleo12; repeat' split
  all_goals omega

/-- Source: Lei 7/2009 [anexo] art. 131 n.º 5 (vigor 2019-10-01) "formação contínua a pelo menos 10 %
dos trabalhadores da empresa". -/
def tenPctOk (n k : Nat) : Prop := n ≤ 10 * k

theorem training_ten_percent_iff (n k : Nat) : tenPctOk n k ↔ (n + 9) / 10 ≤ k := by
  unfold tenPctOk; omega

theorem training_ten_percent_one (n : Nat) (h : 0 < n) : ¬ tenPctOk n 0 := by
  unfold tenPctOk; omega

/-- Window (years, relative to the year `y` in which the hours are due) in which they can be used.
Source: Lei 7/2009 [anexo] art. 131 n.º 6 (vigor 2019-10-01) "antecipar até dois anos ou … diferir por
igual período"; art. 132 n.º 1 (vigor 1900-01-01) "não sejam asseguradas pelo empregador até ao termo
dos dois anos posteriores ao seu vencimento, transformam-se em crédito de horas"; n.º 6 "cessa passados
três anos sobre a sua constituição". -/
def usableFrom (y : Nat) : Nat := y - 2
def creditFrom (y : Nat) : Nat := y + 2
def creditUntil (y : Nat) : Nat := creditFrom y + 3

theorem training_lifetime (y : Nat) (hy : 2 ≤ y) : creditUntil y - usableFrom y = 7 := by
  unfold creditUntil creditFrom usableFrom; omega

/-! ## 11. Fixed-term contracts (140.º, 142.º, 143.º, 148.º, 149.º) -/

/-- Motives: 140.º n.º 2 a)–h), n.º 4 a) (new activity / start-up), n.º 4 b) (very long-term
unemployed). -/
inductive Motive | a | b | c | d | e | f | g | h | newAct | unemployed
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 140 n.º 3 (vigor 2019-10-01) "só pode ser celebrado contrato de
trabalho a termo incerto em situação referida em qualquer das alíneas a) a c) ou e) a h)". -/
def incertoAllowed : Motive → Bool
  | .a | .b | .c | .e | .f | .g | .h => true
  | _ => false

/-- Source: Lei 7/2009 [anexo] art. 148 n.º 2 (vigor 2019-10-01) "só pode ser celebrado por prazo
inferior a seis meses em situação prevista em qualquer das alíneas a) a g)". -/
def shortAllowed : Motive → Bool
  | .a | .b | .c | .d | .e | .f | .g => true
  | _ => false

/-- The only motives for which a termo certo must last ≥ 6 months *and* termo incerto is impossible are
those of 140.º n.º 4; motive d) is the only one that is short-allowed but incerto-forbidden. -/
theorem motive_classes (m : Motive) :
    (shortAllowed m = false ∧ incertoAllowed m = false ↔ m = .newAct ∨ m = .unemployed) ∧
    (shortAllowed m = true ∧ incertoAllowed m = false ↔ m = .d) := by
  cases m <;> decide

/-- Source: Lei 7/2009 [anexo] art. 148 n.º 3 (vigor 2019-10-01) "o contrato considera-se celebrado
pelo prazo de seis meses" (months). -/
def deemed148 (m : Motive) (dur : Nat) : Nat := if dur < 6 ∧ shortAllowed m = false then 6 else dur

theorem deemed148_ge6 (m : Motive) (dur : Nat) (h : shortAllowed m = false) : 6 ≤ deemed148 m dur := by
  unfold deemed148
  by_cases hd : dur < 6
  · simp [hd, h]
  · simp [hd]; omega

/-- Source: Lei 7/2009 [anexo] art. 148 n.º 5 (vigor 2019-10-01) "termo incerto não pode ser superior a
quatro anos"; n.º 4 "não pode exceder os dois anos posteriores ao início do motivo justificativo"
(months; `since` = months elapsed between the start of the motive and the contract start). -/
def incertoCap : Nat := 48
def newActOk (since dur : Nat) : Prop := since + dur ≤ 24

/-- A termo certo chain: initial term and renewals (months).
Source: Lei 7/2009 [anexo] art. 148 n.º 1 (vigor 2019-10-01) "não pode ser superior a dois anos";
art. 149 n.º 4 (vigor 2019-10-01) "pode ser renovado até três vezes e a duração total das renovações não
pode exceder a do período inicial". -/
def ctAdm (init : Nat) (ren : List Nat) : Prop :=
  init + ren.sum ≤ 24 ∧ ren.length ≤ 3 ∧ ren.sum ≤ init

theorem sum_replicate (k x : Nat) : (List.replicate k x).sum = k * x := by
  induction k with
  | zero => simp
  | succ k ih => simp [List.replicate_succ, ih, Nat.succ_mul]; omega

/-- Source: Lei 7/2009 [anexo] art. 149 n.º 2 (vigor 2019-10-01) "renova-se no final do termo, por igual
período se outro não for acordado". -/
theorem auto_renewal_once (init k : Nat) (hi : 0 < init) :
    ctAdm init (List.replicate k init) ↔ (k = 0 ∧ init ≤ 24) ∨ (k = 1 ∧ init ≤ 12) := by
  unfold ctAdm
  rw [sum_replicate, List.length_replicate]
  constructor
  · rintro ⟨h1, h2, h3⟩
    rcases Nat.lt_or_ge k 2 with hk | hk
    · rcases (show k = 0 ∨ k = 1 by omega) with rfl | rfl <;> simp at * <;> omega
    · exfalso; have : 2 * init ≤ k * init := Nat.mul_le_mul_right _ hk; omega
  · rintro (⟨rfl, h⟩ | ⟨rfl, h⟩) <;> simp <;> omega

/-- Reading of 149.º n.º 3 ("sujeita à verificação da sua admissibilidade, nos termos previstos para a
sua celebração") under which every renewal of a contract outside 140.º n.º 2 a)–g) must itself last
≥ 6 months (148.º n.º 2). -/
def ctAdmStrict (m : Motive) (init : Nat) (ren : List Nat) : Prop :=
  ctAdm init ren ∧ (shortAllowed m = false → 6 ≤ init ∧ ∀ r ∈ ren, 6 ≤ r)

theorem sum_ge_of_all (l : List Nat) (h : ∀ r ∈ l, 6 ≤ r) : 6 * l.length ≤ l.sum := by
  induction l with
  | nil => simp
  | cons x t ih =>
    simp only [List.mem_cons] at h
    have := ih (fun r hr => h r (Or.inr hr))
    have := h x (Or.inl rfl)
    simp [List.sum_cons, List.length_cons, Nat.mul_succ]; omega

theorem long_motive_two_renewals (m : Motive) (init : Nat) (ren : List Nat) (hm : shortAllowed m = false)
    (h : ctAdmStrict m init ren) : ren.length ≤ 2 := by
  obtain ⟨⟨h1, _, h3⟩, h4⟩ := h
  have := sum_ge_of_all ren (h4 hm).2
  omega

theorem long_motive_two_reachable : ctAdmStrict .h 12 [6, 6] := by
  refine ⟨by unfold ctAdm; decide, fun _ => ⟨by omega, by simp⟩⟩

/-- Very short contracts (days).
Source: Lei 7/2009 [anexo] art. 142 n.º 1 (vigor 2023-05-01) "de duração não superior a 35 dias"; n.º 2
"não pode exceder 70 dias de trabalho no ano civil"; n.º 3 "considera-se celebrado pelo prazo de seis
meses". -/
def veryShortOk (l : List Nat) : Prop := (∀ x ∈ l, x ≤ 35) ∧ l.sum ≤ 70

theorem very_short_two_max (n : Nat) : veryShortOk (List.replicate n 35) ↔ n ≤ 2 := by
  unfold veryShortOk; rw [sum_replicate]; simp; omega

/-- Whatever compliant set of very short contracts was concluded, the six months (≥ 181 days) of the
142.º n.º 3 sanction exceed twice their total. -/
theorem very_short_sanction_gain (l : List Nat) (h : veryShortOk l) : 2 * l.sum + 41 ≤ 181 := by
  unfold veryShortOk at h; omega

/-- Waiting time (×3, months) after a fixed-term contract (143.º, re-stated) and after an agency
utilização contract (179.º).
Source: Lei 7/2009 [anexo] art. 143 n.º 1 (vigor 2023-05-01) "antes de decorrido um período de tempo
equivalente a um terço da duração do contrato, incluindo renovações"; art. 179 n.º 1 (vigor 2023-05-01)
"No caso de se ter completado a duração máxima de contrato de utilização … antes de decorrer um período
de tempo igual a um terço da duração do referido contrato, incluindo renovações". -/
def wait143x3 (total : Nat) : Nat := total
def wait179x3 (cap total : Nat) : Nat := if total = cap then total else 0

theorem wait179_cliff (cap t : Nat) (h : t < cap) :
    wait179x3 cap t = 0 ∧ wait179x3 cap cap = cap ∧ wait143x3 t = t := by
  unfold wait179x3 wait143x3; refine ⟨?_, by simp, rfl⟩; rw [if_neg (by omega)]

/-! ## 12. Intermittent and temporary-agency work (159.º, 160.º, 175.º–185.º) -/

/-- Yearly pay of an intermittent worker in fifths of the monthly base pay, `act` active months.
Source: Lei 7/2009 [anexo] art. 159 n.º 2 (vigor 2023-05-01) "não pode ser inferior a cinco meses a
tempo completo, por ano, dos quais pelo menos três meses devem ser consecutivos"; art. 160 n.º 2
(vigor 2019-10-01) "na sua falta, de 20 % da retribuição base". -/
def intermittentFifths (act : Nat) : Nat := 5 * act + (12 - act)

theorem intermittent_annual_floor (act : Nat) (h5 : 5 ≤ act) (h12 : act ≤ 12) :
    32 ≤ intermittentFifths act ∧ (act < 12 → intermittentFifths (act + 1) = intermittentFifths act + 4) := by
  unfold intermittentFifths; constructor
  · omega
  · intro; omega

/-- Monthly compensation while not assigned (cents), in thirds to stay exact.
Source: Lei 7/2009 [anexo] art. 184 n.º 2 a) (vigor 1900-01-01) "a compensação prevista em instrumento de
regulamentação colectiva de trabalho, ou no valor de dois terços da última retribuição ou da retribuição
mínima mensal garantida, consoante o que for mais favorável". Reading 1: IRCT if any, else 2/3·max;
reading 2: the most favourable of all. -/
def ett184r1x3 (irct : Option Nat) (last rmmg : Nat) : Nat :=
  match irct with | some c => 3 * c | none => 2 * max last rmmg
def ett184r2x3 (irct : Option Nat) (last rmmg : Nat) : Nat :=
  match irct with | some c => max (3 * c) (2 * max last rmmg) | none => 2 * max last rmmg

theorem ett184_readings (c last rmmg : Nat) :
    ett184r1x3 (some c) last rmmg ≤ ett184r2x3 (some c) last rmmg ∧
    (ett184r1x3 (some c) last rmmg < ett184r2x3 (some c) last rmmg ↔ 3 * c < 2 * max last rmmg) := by
  simp only [ett184r1x3, ett184r2x3]; constructor <;> omega

/-- Motive groups for agency work: vacatura (175.º n.º 1 a)), acréscimo excepcional (140.º n.º 2 f)),
other. Caps in months.
Source: Lei 7/2009 [anexo] art. 178 n.º 2 (vigor 1900-01-01) "não pode exceder … o limite de dois anos,
ou de seis ou 12 meses em caso de, respectivamente, vacatura de posto de trabalho … ou acréscimo
excepcional"; art. 175 n.º 2 (vigor 1900-01-01) "acréscimo excepcional … o que tenha duração até 12
meses"; art. 182 n.º 4 (vigor 2023-05-01) "não pode exceder dois anos, ou seis ou 12 meses". -/
inductive TTMotive | vacatura | acrescimo | other
  deriving DecidableEq, Repr

def utilCap : TTMotive → Nat
  | .vacatura => 6 | .acrescimo => 12 | .other => 24

def ttCap : TTMotive → Nat
  | .vacatura => 6 | .acrescimo => 12 | .other => 24

/-- Source: Lei 7/2009 [anexo] art. 182 n.º 1 (vigor 2023-05-01) "não pode exceder a do contrato de
utilização". -/
theorem tt_cap_redundant (m : TTMotive) (tt util : Nat) (h1 : tt ≤ util) (h2 : util ≤ utilCap m) :
    tt ≤ ttCap m := by
  cases m <;> simp [utilCap, ttCap] at * <;> omega

/-- Agency termo certo chain.
Source: Lei 7/2009 [anexo] art. 182 n.º 2 (vigor 2023-05-01) "não está sujeito ao limite de duração do
n.º 2 do artigo 148.º e … pode ser renovado até quatro vezes"; n.º 3 (substitution: no renewal limit).
Lax reading: only number of renewals and the cap; strict: also 149.º n.º 4 "renewals ≤ initial". -/
def ttLax (m : TTMotive) (subst : Bool) (init : Nat) (ren : List Nat) : Prop :=
  init + ren.sum ≤ ttCap m ∧ (subst = false → ren.length ≤ 4)
def ttStrict (m : TTMotive) (subst : Bool) (init : Nat) (ren : List Nat) : Prop :=
  ttLax m subst init ren ∧ ren.sum ≤ init

theorem tt_strict_vs_lax :
    ttLax .other false 1 [6, 6, 6, 5] ∧ 1 + [6, 6, 6, 5].sum = 24 ∧
    (∀ ren, ttStrict .other false 1 ren → 1 + ren.sum ≤ 2) := by
  refine ⟨by unfold ttLax ttCap; decide, by decide, fun ren h => ?_⟩
  unfold ttStrict at h; omega

theorem tt_strict_total (m : TTMotive) (s : Bool) (init : Nat) (ren : List Nat) (h : ttStrict m s init ren) :
    init + ren.sum ≤ min (2 * init) (ttCap m) := by
  unfold ttStrict ttLax at h; omega

/-- Source: Lei 7/2009 [anexo] art. 182 n.º 8 (vigor 2023-05-01) "contratos de trabalho temporário
sucessivos em diferentes utilizadores … não pode ser superior a quatro anos" (months). -/
def multiUserOk (l : List Nat) : Prop := l.sum ≤ 48

/-- Two maximal 24-month assignments exhaust the 182.º n.º 8 cap exactly. -/
theorem multi_user_two_max (n : Nat) : multiUserOk (List.replicate n 24) ↔ n ≤ 2 := by
  unfold multiUserOk; rw [sum_replicate]; omega

/-- Source: Lei 7/2009 [anexo] art. 185 n.º 8 (vigor 2023-05-01) "cedido a utilizador no estrangeiro por
período inferior a oito meses … abono mensal a título de ajudas de custo até ao limite de 25 % do valor
da retribuição base" (cents, milli-percent rate). -/
def abonoOk (months : Nat) (base abono : Nat) : Prop := months < 8 ∧ 100 * abono ≤ 25 * base

end Law.Trabalho.Parentalidade
