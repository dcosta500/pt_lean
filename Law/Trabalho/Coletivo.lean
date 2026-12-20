import Law.Common

/-!
# Código do Trabalho, Livro I Título III — collective rights: workers' committees, union
# representatives, unions, survival and lapse of collective agreements, arbitration, strikes

## What is formalized (text read from `data/dre.sqlite3`, `Lei 7/2009 [anexo]`, latest vigor)
* Representatives in general: art. 407.º n.ºs 1–2 (penalties), 408.º n.ºs 3–4 (2-day notice,
  non-cumulation), 409.º n.º 3 (1 day / 48 h), 410.º n.º 3 (3 years) and n.º 6 (6-month floor).
* Workers' committees: 417.º n.ºs 1–4 (number of members by workforce), 418.º / 434.º n.º 2 (4-year
  mandate), 419.º n.º 1 b) / 461.º n.º 1 b) (15 h of meetings per year), 420.º n.º 1 (48 h notice),
  422.º n.ºs 1–5 (monthly time credits; micro-enterprise halving; redistribution with 40 h cap),
  427.º n.ºs 2, 4 (8/15 and 10-day deadlines), 430.º n.ºs 2–3, 5 ("100 ou 20 %", 15 / 10 days),
  431.º n.ºs 2, 3, 6 (48 h roll, ≤ 500 voters per section, 3-member desks, 30/60 min), 432.º n.º 6
  (15 days), 433.º n.ºs 2–3, 437.º n.ºs 2–3 (15 days, 20 %, 5 days), 438.º n.ºs 2, 6 (10 / 30 days),
  439.º n.º 1 (8 days).  Company sizes: art. 100.º n.º 1 (re-stated).
* Unions: 447.º n.ºs 4 a)–b), 5, 7, 8 (30 / 8 / 180 / 30 / 15 days), 451.º n.º 1 c), n.ºs 2–3
  (4-year mandate, ≤ 10× votes, ≤ ⅓ multi-organ), 454.º n.º 1 (30 days), 456.º n.º 1 (6 years),
  458.º n.ºs 3, 7 (quota timeline), 461.º n.ºs 1, 4 (⅓ or 50; 6 h), 463.º (number of union
  delegates, formula 6 + [(n − 500) : 200] rounded up), 464.º n.º 1 (150), 467.º n.º 1 (5 h / 8 h),
  468.º n.ºs 1, 2, 5 (4 days per month, directors table, 33 absences per year).
* Collective agreements: 499.º n.º 2 (1 year, renewed), 500.º n.º 3 and 500.º-A n.º 2 (10 days),
  501.º n.ºs 1, 3–7 (clause lapse after 3 years; survival ≥ 12 months; suspension after > 30 days of
  interruption; 18-month cap; 45 days; effects on publication + 1 or after 90 days; 15-day agreement),
  501.º-A n.ºs 1, 4, 5, 8 (window 90–60 days before the end; ≤ 4 months suspension outside the cap;
  proposal in half the suspension).
* Arbitration / conciliation / mediation: 505.º n.º 2 (5 days), 507.º n.º 2 (3 arbitrators),
  508.º n.ºs 1–2 (admissibility of compulsory arbitration), 510.º n.º 1 and 511.º n.ºs 1–4
  (necessary arbitration: 12 + 12 months, 50 %, 15 / 60 / 30 days), 523.º n.º 3 b) (8 days),
  524.º n.ºs 3–4 (10 / 5 days), 526.º n.º 3 b) (1 month), 527.º n.ºs 3, 7–9 (10 / 30 / 10 / 2 days).
* Strikes: 531.º n.º 2 (assembly: "20 % ou 200", majority participation, majority of voters),
  534.º n.º 1 (notice 5 / 10 working days), 537.º n.º 2 (essential sectors), 538.º n.ºs 4, 7
  (3 days, 24 h), 543.º, 545.º (penalties) checked against CP arts. 41.º n.º 1 / 47.º n.º 1 (re-stated).

Units: days as day numbers (`Nat`, as produced by `Law.Date.toDays`; weekday `(n + 2) % 7`, 0 = Monday),
time credits in minutes, workforces as `Nat`.  "Months" in art. 501.º are calendar months
(`addMonths`, end-of-month clamping as in CC art. 279.º c)); the timeline theorems take the day
numbers of "+12 months" / "+18 months" as parameters and a decided lemma fixes their size for every
date of 2025–2028.

## FINDINGS
* `ct417_gap_iff`: art. 417.º n.º 1 leaves a company of **exactly 200 workers** without any limit
  (b) is "50 ou mais e menos de 200", c) is "201 a 500"); every other workforce falls in exactly one
  bracket (`ct417_unique`).  `readingB_aligns_with_n2` / `readingC_misaligns_at_200`: filling the gap
  into b) makes n.º 1 switch exactly where n.º 2 (subcommissions, "50 a 200" / "mais de 200") switches;
  filling it into c) does not.  Both fillings keep the cap monotone (`ct417_hiB_mono`,
  `ct417_hiC_mono`, `ct417_lo_mono`).
* `sub_le_ct_upper` / `sub_exceeds_ct_lower`: a subcommission of an establishment never exceeds the
  *upper* commission cap of its company, but can exceed the *lower* end of the "três a cinco"
  range — if statutes adopt the lower end, a 201-worker establishment may have a 5-member
  subcommission under a 3-member commission.
* `redistrib_members_lb`: under 422.º n.º 3 (global 25 h × k, individual cap 40 h) at least ⌈5k/8⌉
  members must keep credit; `redistrib_no_concentration`: with k ≥ 2 members, no single member can
  take the whole pool.
* `ct_publication_bound` / `ct_registration_before_employer_notice`: if everyone complies, the
  election of the committee is published ≤ 40 days after the count (assuming the ministry receives
  the registration documents on the day they are sent, and that constitution, statutes and election
  run on one timeline — 439.º n.º 1 itself concerns the publication of the *statutes*), and the
  registration request
  (10 days, 438.º n.º 2) may lawfully precede the communication of the result to the employer
  (15 days, 432.º n.º 6).
* `threshold430_min`, `threshold531_min`, `threshold461_min`: the "100 ou 20 %", "20 % ou 200" and
  "um terço ou 50" convening thresholds equal min(cap, ⌈share⌉); the fixed number is ≤ the share
  from 500, 1000 and 150 workers (equal there, strictly smaller from 501, 1001 and 151).
* `strike_assembly_quarter` / `strike_assembly_quarter_tight`: a strike approved under 531.º n.º 2
  always has the votes of more than ¼ of the workforce, and ¼ + 2 workers can suffice.
* `assoc_majority_needs_members`: with the 451.º n.º 2 cap (≤ 10× the smallest; this rule applies only
  to *employers'* associations, the only ones allowed plural votes), a coalition holding a strict
  majority of votes has more than 1/11 of the members.
* `union_456_never_triggers`: an association that complies with 451.º n.º 1 c) (≤ 4-year mandates)
  and 454.º n.º 1 (publication requested ≤ 30 days after election) can never reach the 6-year trigger
  of 456.º.
* `start447_redundant_alt`: if the ministry respects the 30-day publication deadline of 447.º n.º 4 a),
  the "30 dias após o registo" alternative of 447.º n.º 7 never brings the start forward.
* `del463_mono`, `del463_seamless_500`, `del463_ceil_vs_floor`: the delegate formula is monotone and
  joins the table at 500 (6 = 6); with the rounding-up of n.º 3 the 7th delegate arrives at 501
  sindicalizados, with the floor reading only at 700.  `dir468_le_del463`: for every company the
  number of directors with credit and unlimited justified absences (468.º n.º 2) never exceeds the
  number of protected delegates
  (463.º), and the difference is unbounded (`del463_minus_dir468_unbounded`).  `dir468_mono`.  `excess_director_absences_lt_credit`: 33 absences/year < 48 credit days.
* `sobre_R1_bounds`, `sobre_R1_saturates`, `sobre_R2_unbounded`: art. 501.º n.ºs 3–5.  If the
  18-month cap counts suspended time ("com suspensão"), survival always ends in [12, 18] months and
  any suspension beyond the remaining 6 months is wasted; if the cap excluded suspensions,
  survival would be unbounded — so only the first reading gives n.º 5 a bounding role.
* `interruption_cliff`, `suspWhole_ge_excess`: n.º 4 ("por um período superior a 30 dias") read as
  suspending the whole interruption is discontinuous (30 days → 0, 31 days → 31); the "excess only"
  reading is 1-Lipschitz.
* `lapse_window`, `lapse_window_days`: for every denunciation date (decided for every day of
  2025–2028), the convention lapses between 410 and 595 days after the denunciation and, under
  option b) of n.º 6, the lapse produces effects at most 640 days after it (763 with a 4-month
  501.º-A suspension, `lapse_window_days_501A`), when the closing communication is made as soon as
  the period ends.  Modelling choices: the 12 / 18 months are counted from the denunciation date
  (not from the end of the convention's term), no 500.º-A arbitration suspends the denunciation
  (500.º-A n.º 3), there is no 501.º-A n.º 12 suspension, and under option a) (publication + 1)
  no bound exists since the publication date is unconstrained.
* `effects_a_coherent_iff`, `effects_b_gap`: reading a) of 501.º n.º 6 is coherent with "mantém-se em
  vigor durante 45 dias" only if the publication is ≥ 44 days after the communication; under b) the
  convention has "caducado" 45 days before the lapse produces effects.  `cliff501` (a restatement of
  n.º 8 as modelled, assuming no agreement on effects under n.º 7): on the effective lapse day every
  right outside the n.º 8 list disappears at once while n.º 8 rights persist.
* `n7_reading45_fits`, `n7_reading90_overflows`: in n.º 7 ("dentro do prazo referido no número
  anterior") only the 45-day reading guarantees that the 15-day agreement on effects ends before
  the lapse produces effects under b).
* `window501A_after_500A`: the 501.º-A window (90–60 days before the end of survival) always opens
  ≥ 275 days after the denunciation, so it never overlaps the 10-day window of 500.º-A (provided the
  denunciation is received within 264 days of its date; survival counted from the denunciation).
* `notice5_range`, `notice10_range`, `notice_ordering`, `notice_lb_holidays`: with no holidays the
  earliest strike day is 6–8 calendar days after a 5-working-day notice and 13–15 after a 10-day one
  (for every date); with any set of holidays the earliest start is ≥ k + 1 days after notice and the
  10-day start is ≥ 5 days after the 5-day start.  `minservices_window_fits`: the 3-day agreement
  window of 538.º n.º 4 always closes ≥ 2 days before the earliest strike start.
* `penalties_within_CP`, `penalty_ratio_120`: all CT criminal frames in scope respect CP arts. 41.º /
  47.º; 545.º and the 407.º n.ºs 1–2 pair follow the ratio 120 fine-days per year of prison.
* `mediation_chain_bound`: a mediation whose actors all use their full deadlines concludes ≤ 52 days
  after the request; `mediation_crosses_interruption`: that is longer than the 30-day interruption
  threshold of 501.º n.º 4.

## Deliberately left out
Purely qualitative provisions (404–406, 411–416, 421, 423–426, 428–429, 434 n.º 1, 435–436, 440–446,
448, 450, 452–453, 455, 457, 459–460, 462, 465–466, 469–498, 502–504, 506, 509, 512–522, 525,
528–530, 532–533, 535–536, 539–542, 544): they contain no quantity or decision rule beyond a
boolean that would only restate the text.  Holidays are an arbitrary predicate; moving holidays are
not computed.  The month-to-day bounds are decided for 2025–2028 only (not proved for all years).
-/

namespace Law.Trabalho.Coletivo

open Law

/-! ## 0. General-part rules re-stated locally -/

/-- Source: Lei 7/2009 [anexo] art. 100 n.º 1 a) (vigor 1900-01-01) "Microempresa a que emprega
menos de 10 trabalhadores". -/
def micro (n : Nat) : Bool := n < 10

/-- Source: DL 48/1995 [corpo] art. 41 n.º 1 (vigor 2007-09-15) "duração mínima de 1 mês e a duração
máxima de 20 anos" (months). -/
def cpPrisonMinMonths : Nat := 1
def cpPrisonMaxMonths : Nat := 240

/-- Source: DL 48/1995 [corpo] art. 47 n.º 1 (vigor 2007-09-15) "o limite mínimo de 10 dias e o máximo
de 360". -/
def cpFineMin : Nat := 10
def cpFineMax : Nat := 360

/-! ## 1. Representatives in general (407–410) -/

/-- Source: Lei 7/2009 [anexo] art. 408 n.º 3 (vigor 1900-01-01) "com a antecedência mínima de dois
dias": a credit used on day `use` must be announced by day `use − 2`. -/
def creditNoticeOK (announce use : Nat) : Bool := announce + 2 ≤ use

/-- Source: Lei 7/2009 [anexo] art. 409 n.º 3 (vigor 1900-01-01) "com um dia de antecedência ou, em
caso de imprevisibilidade, nas quarenta e oito horas posteriores ao primeiro dia de ausência"
(hours from an origin). -/
def absenceNoticeOK (unforeseeable : Bool) (commH firstAbsH : Nat) : Bool :=
  if unforeseeable then commH ≤ firstAbsH + 48 else commH + 24 ≤ firstAbsH

/-- Source: Lei 7/2009 [anexo] art. 410 n.º 3 (vigor 1900-01-01) "há menos de três anos presume-se
feito sem justa causa" (days since the end of functions; a year taken as ≥ 365 days). -/
def presumedNoJustCause (candidate : Bool) (daysSinceFunctions : Nat) : Bool :=
  candidate || daysSinceFunctions < 3 * 365

/-- Source: Lei 7/2009 [anexo] art. 410 n.º 6 (vigor 1900-01-01) and art. 392 n.º 3 (vigor 1900-01-01)
"entre 30 e 60 dias … por cada ano completo ou fracção … não podendo ser inferior … seis meses":
indemnity in days of base pay (a month = 30 days of pay, CT art. 271 convention), `d ∈ [30, 60]`. -/
def ind410 (d years : Nat) : Nat := max (d * years) 180

/-- The 6-month floor of 410.º n.º 6 is what binds for fewer than 3 years of seniority, even at the
maximum rate of 60 days per year. -/
theorem ind410_floor_binds (d y : Nat) (hd : d ≤ 60) (hy : y < 3) : ind410 d y = 180 := by
  unfold ind410
  have : d * y ≤ 60 * 2 := Nat.mul_le_mul hd (by omega)
  omega

/-! ## 2. Workers' committees (415–439) -/

/-- Source: Lei 7/2009 [anexo] art. 417 n.º 1 (vigor 1900-01-01) "a) … menos de 50 …, dois; b) … 50 ou
mais … e menos de 200, três; c) … 201 a 500 …, três a cinco; d) … 501 a 1000 …, cinco a sete; e) …
mais de 1000 …, sete a 11": the (lower, upper) ends of the cap, `none` if no bracket applies. -/
def ct417 (n : Nat) : Option (Nat × Nat) :=
  if n < 50 then some (2, 2)
  else if n < 200 then some (3, 3)
  else if 201 ≤ n ∧ n ≤ 500 then some (3, 5)
  else if 501 ≤ n ∧ n ≤ 1000 then some (5, 7)
  else if 1000 < n then some (7, 11)
  else none

/-- Number of brackets of 417.º n.º 1 a)–e) containing `n`, as the literal text states them. -/
def brackets417 (n : Nat) : Nat :=
  (if n < 50 then 1 else 0) + (if 50 ≤ n ∧ n < 200 then 1 else 0) +
  (if 201 ≤ n ∧ n ≤ 500 then 1 else 0) + (if 501 ≤ n ∧ n ≤ 1000 then 1 else 0) +
  (if 1000 < n then 1 else 0)

/-- **Finding**: exactly 200 workers falls in no bracket of 417.º n.º 1. -/
theorem ct417_gap_iff (n : Nat) : ct417 n = none ↔ n = 200 := by
  unfold ct417
  constructor
  · intro h; (repeat' split at h) <;> first | omega | simp at h
  · intro h; subst h; decide

/-- Every other workforce lies in exactly one bracket. -/
theorem ct417_unique (n : Nat) : brackets417 n = (if n = 200 then 0 else 1) := by
  unfold brackets417; (repeat' split) <;> omega

/-- Reading B: 200 belongs to b) (cap 3). Upper end of the cap. -/
def hiB (n : Nat) : Nat := if n ≤ 200 then (if n < 50 then 2 else 3) else
  if n ≤ 500 then 5 else if n ≤ 1000 then 7 else 11
/-- Reading C: 200 belongs to c) (cap "três a cinco"). Upper end of the cap. -/
def hiC (n : Nat) : Nat := if n < 200 then (if n < 50 then 2 else 3) else
  if n ≤ 500 then 5 else if n ≤ 1000 then 7 else 11
/-- Lower end of the cap (both readings give 3 at 200). -/
def lo417 (n : Nat) : Nat := if n < 50 then 2 else if n ≤ 500 then 3 else if n ≤ 1000 then 5 else 7

theorem hiB_agrees (n : Nat) (h : n ≠ 200) : ct417 n = some (lo417 n, hiB n) := by
  unfold ct417 lo417 hiB; (repeat' split) <;> first | rfl | omega

theorem hiC_agrees (n : Nat) (h : n ≠ 200) : ct417 n = some (lo417 n, hiC n) := by
  unfold ct417 lo417 hiC; (repeat' split) <;> first | rfl | omega

theorem ct417_hiB_mono {a b : Nat} (h : a ≤ b) : hiB a ≤ hiB b := by
  unfold hiB; (repeat' split) <;> omega
theorem ct417_hiC_mono {a b : Nat} (h : a ≤ b) : hiC a ≤ hiC b := by
  unfold hiC; (repeat' split) <;> omega
theorem ct417_lo_mono {a b : Nat} (h : a ≤ b) : lo417 a ≤ lo417 b := by
  unfold lo417; (repeat' split) <;> omega

/-- Source: Lei 7/2009 [anexo] art. 417 n.ºs 2–3 (vigor 1900-01-01) "a) … 50 a 200 …, três; b) … mais de
200 …, cinco" / "menos de 50 … um só membro". -/
def sub417 (n : Nat) : Nat := if n < 50 then 1 else if n ≤ 200 then 3 else 5

/-- **Finding**: with 200 in b), n.º 1 and n.º 2 switch at the same workforces (50 and 201). -/
theorem readingB_aligns_with_n2 (n : Nat) (h1 : 50 ≤ n) (h2 : n ≤ 500) :
    (hiB n = 3 ↔ sub417 n = 3) := by
  unfold hiB sub417; (repeat' split) <;> omega

theorem readingC_misaligns_at_200 : hiC 200 = 5 ∧ sub417 200 = 3 := by decide

/-- **Finding**: a subcommission never exceeds the upper commission cap of its (larger) company. -/
theorem sub_le_ct_upper {e c : Nat} (h : e ≤ c) : sub417 e ≤ hiB c ∧ sub417 e ≤ hiC c := by
  unfold sub417 hiB hiC; constructor <;> (repeat' split) <;> omega

/-- … but it can exceed the lower end of the "três a cinco" range of its own company.  (Weak: every
cap is a maximum, so an actual commission may always be smaller than a subcommission.) -/
theorem sub_exceeds_ct_lower : ∃ e c, e ≤ c ∧ lo417 c < sub417 e := ⟨201, 201, by decide, by decide⟩

/-- Source: Lei 7/2009 [anexo] art. 417 n.º 4 (vigor 1900-01-01) "não pode exceder o número das
comissões de trabalhadores que a mesma coordena, nem o máximo de 11 membros". -/
def coord417 (k : Nat) : Nat := min k 11

theorem coord417_le_ct_max (k : Nat) : coord417 k ≤ 11 ∧ coord417 k ≤ k := by
  unfold coord417; omega

/-- Source: Lei 7/2009 [anexo] art. 418 (vigor 1900-01-01) and art. 434 n.º 2 (vigor 1900-01-01)
"não pode exceder quatro anos". -/
def mandateMaxYears : Nat := 4

/-- Source: Lei 7/2009 [anexo] art. 419 n.º 1 b) (vigor 2023-05-01) and art. 461 n.º 1 b)
(vigor 2023-05-01) "até um período máximo de quinze horas por ano" (minutes). -/
def meetingMinPerYear : Nat := 15 * 60

/-- Source: Lei 7/2009 [anexo] art. 420 n.º 1 (vigor 1900-01-01) "antecedência mínima de quarenta e oito
horas"; art. 461 n.º 4 (vigor 2023-05-01) "antecedência mínima de seis horas" (hours). -/
def meetingNoticeOK (commH meetH : Nat) : Bool := commH + 48 ≤ meetH
def outsideDirectorNoticeOK (commH meetH : Nat) : Bool := commH + 6 ≤ meetH

/-- A meeting regularly announced (420.º) leaves room for the 6-hour notice of external union
directors (461.º n.º 4) at any time up to 42 hours after the meeting notice. -/
theorem director_notice_fits (c t : Nat) (h : meetingNoticeOK c t = true) :
    ∀ c', c' ≤ c + 42 → outsideDirectorNoticeOK c' t = true := by
  intro c' hc; simp [meetingNoticeOK, outsideDirectorNoticeOK] at *; omega

/-- Committee structures with a time credit. -/
inductive Struct | sub | ct | coord
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 422 n.ºs 1–2 (vigor 1900-01-01) "a) Subcomissão …, oito horas;
b) Comissão …, vinte e cinco horas; c) Comissão coordenadora, vinte horas" / "Em microempresa … são
reduzidos a metade" (minutes per month). -/
def credit422 (s : Struct) (workers : Nat) : Nat :=
  let base := match s with | .sub => 8 * 60 | .ct => 25 * 60 | .coord => 20 * 60
  if micro workers then base / 2 else base

/-- Source: Lei 7/2009 [anexo] art. 422 n.º 4 (vigor 1900-01-01) and art. 408 n.º 4 (vigor 1900-01-01)
"não pode cumular": a member of several structures gets the largest single credit. -/
def creditMulti (l : List Struct) (workers : Nat) : Nat := (l.map (credit422 · workers)).foldr max 0

theorem creditMulti_le (l : List Struct) (w : Nat) : creditMulti l w ≤ 25 * 60 := by
  unfold creditMulti
  induction l with
  | nil => simp
  | cons s t ih =>
    simp only [List.map_cons, List.foldr_cons]
    have : credit422 s w ≤ 25 * 60 := by
      unfold credit422 micro; cases s <;> simp <;> split <;> omega
    omega

/-- Halving keeps the order sub < coord < ct in every company. -/
theorem credit422_order (w : Nat) :
    credit422 .sub w < credit422 .coord w ∧ credit422 .coord w < credit422 .ct w := by
  constructor <;> simp [credit422, micro] <;> split <;> omega

/-- Sum of a list. -/
def lsum : List Nat → Nat
  | [] => 0
  | x :: t => x + lsum t

/-- Number of members keeping a positive credit. -/
def npos : List Nat → Nat
  | [] => 0
  | x :: t => (if 0 < x then 1 else 0) + npos t

theorem lsum_le_cap (l : List Nat) (cap : Nat) (h : ∀ x ∈ l, x ≤ cap) : lsum l ≤ cap * npos l := by
  induction l with
  | nil => simp [lsum, npos]
  | cons x t ih =>
    have hx := h x (by simp)
    have ht := ih (fun y hy => h y (by simp [hy]))
    simp only [lsum, npos, Nat.mul_add]
    split <;> omega

/-- Source: Lei 7/2009 [anexo] art. 422 n.º 3 (vigor 1900-01-01) "um montante global correspondente à
soma dos créditos de horas de todos eles, com o limite individual de quarenta horas mensais"
(hours).  Modelling choices: the whole pool is redistributed (sum = 25 h × k, not ≤), and the
restriction of n.º 3 to companies with more than 1000 workers (hence no micro halving) is left to
the caller. -/
def redistribOK (k : Nat) (l : List Nat) : Prop :=
  l.length = k ∧ lsum l = 25 * k ∧ ∀ x ∈ l, x ≤ 40

/-- **Finding**: at least ⌈5k/8⌉ members keep some credit after redistribution. -/
theorem redistrib_members_lb (k : Nat) (l : List Nat) (h : redistribOK k l) : 5 * k ≤ 8 * npos l := by
  obtain ⟨_, hs, hc⟩ := h
  have := lsum_le_cap l 40 hc
  omega

/-- With two or more members, nobody can take the whole pool. -/
theorem redistrib_no_concentration (k : Nat) (hk : 2 ≤ k) (l : List Nat) (h : redistribOK k l) :
    2 ≤ npos l := by
  have := redistrib_members_lb k l h; omega

/-- Source: Lei 7/2009 [anexo] art. 427 n.ºs 2 and 4 (vigor 1900-01-01) "no prazo de oito dias, ou de 15
dias se a sua complexidade o justificar" / "no prazo de 10 dias a contar da recepção do pedido". -/
def infoDeadline (complex : Bool) : Nat := if complex then 15 else 8
def opinionDeadline : Nat := 10

/-- Source: Lei 7/2009 [anexo] art. 430 n.ºs 3, 5 (vigor 1900-01-01) and art. 433 n.ºs 2–3 (vigor
2023-05-01) "por, pelo menos, 100 ou 20 % dos trabalhadores da empresa". -/
def ok430 (n k : Nat) : Bool := 100 ≤ k || n ≤ 5 * k

/-- Source: Lei 7/2009 [anexo] art. 531 n.º 2 (vigor 1900-01-01) "convocada para o efeito por 20 % ou
200 trabalhadores". -/
def ok531 (n k : Nat) : Bool := 200 ≤ k || n ≤ 5 * k

/-- Source: Lei 7/2009 [anexo] art. 461 n.º 1 (vigor 2023-05-01) "mediante convocação por um terço ou
50 trabalhadores do respectivo estabelecimento". -/
def ok461 (n k : Nat) : Bool := 50 ≤ k || n ≤ 3 * k

theorem threshold430_min (n k : Nat) : ok430 n k = true ↔ min 100 ((n + 4) / 5) ≤ k := by
  simp [ok430]; omega
theorem threshold531_min (n k : Nat) : ok531 n k = true ↔ min 200 ((n + 4) / 5) ≤ k := by
  simp [ok531]; omega
theorem threshold461_min (n k : Nat) : ok461 n k = true ↔ min 50 ((n + 2) / 3) ≤ k := by
  simp [ok461]; omega

/-- The fixed number is ≤ the share exactly from 500 / 1000 / 150 workers (tie there). -/
theorem thresholds_crossover (n : Nat) :
    ((n + 4) / 5 ≤ 100 ↔ n ≤ 500) ∧ ((n + 4) / 5 ≤ 200 ↔ n ≤ 1000) ∧ ((n + 2) / 3 ≤ 50 ↔ n ≤ 150) := by
  omega

/-- Source: Lei 7/2009 [anexo] art. 433 n.º 3 (vigor 2023-05-01) "listas de subcomissões … 10 % dos
trabalhadores do estabelecimento"; art. 437 n.º 3 (vigor 1900-01-01) "20 % dos membros". -/
def okSubList (n k : Nat) : Bool := n ≤ 10 * k
def okCoordList (members k : Nat) : Bool := members ≤ 5 * k

/-- Source: Lei 7/2009 [anexo] art. 431 n.º 3 b)–c) (vigor 1900-01-01) "Cada secção de voto não pode
ter mais de 500 votantes" / "um presidente e dois vogais". -/
def sectionsOK (voters sections : Nat) : Bool := voters ≤ 500 * sections

theorem min_sections (v s : Nat) : sectionsOK v s = true ↔ (v + 499) / 500 ≤ s := by
  simp [sectionsOK]; omega

/-- Workers released for polling desks: at least 3 × ⌈v/500⌉. -/
theorem desk_workers_lb (v s : Nat) (h : sectionsOK v s = true) : 3 * ((v + 499) / 500) ≤ 3 * s := by
  have := (min_sections v s).1 h; omega

/-- Source: Lei 7/2009 [anexo] art. 431 n.º 6 (vigor 1900-01-01) "inicia-se, pelo menos, trinta minutos
antes do começo e termina, pelo menos, sessenta minutos depois do termo" (minutes). -/
def pollingOK (openM startM endM closeM : Nat) : Bool := openM + 30 ≤ startM && endM + 60 ≤ closeM

theorem polling_duration (o s e c : Nat) (hse : s ≤ e) (h : pollingOK o s e c = true) :
    (e - s) + 90 ≤ c - o := by
  simp [pollingOK] at h; omega

/-- Committee constitution / election timeline (days).
Source: Lei 7/2009 [anexo] art. 430 n.ºs 3, 5 (vigor 1900-01-01) "antecedência mínima de 15 dias" /
"antecedência mínima de 10 dias"; art. 431 n.º 2 (vigor 1900-01-01) "quarenta e oito horas";
art. 432 n.º 6 (vigor 1900-01-01) "no prazo de 15 dias a contar da data do apuramento";
art. 438 n.ºs 2, 6 (vigor 2023-05-01) "no prazo de 10 dias a contar da data do apuramento" / "Nos 30
dias posteriores à recepção"; art. 439 n.º 1 (vigor 2023-05-01) "Nos oito dias posteriores à
publicação".  Modelling choices: one timeline for constitution, statutes and election (n.º 2 of
438.º is the registration of the *election*, 439.º n.º 1 the referral of the *statutes*), and
reception of the registration documents by the ministry on the day of the request. -/
structure CTTimeline where
  convoc : Nat
  projects : Nat
  roll : Nat
  vote : Nat
  count : Nat
  notifyEmployer : Nat
  regRequest : Nat
  publication : Nat
  toMP : Nat

def CTTimeline.ok (t : CTTimeline) : Prop :=
  t.convoc + 15 ≤ t.vote ∧ t.projects + 10 ≤ t.vote ∧ t.roll ≤ t.convoc + 2 ∧ t.vote ≤ t.count ∧
  t.count ≤ t.notifyEmployer ∧ t.notifyEmployer ≤ t.count + 15 ∧
  t.count ≤ t.regRequest ∧ t.regRequest ≤ t.count + 10 ∧
  t.regRequest ≤ t.publication ∧ t.publication ≤ t.regRequest + 30 ∧
  t.publication ≤ t.toMP ∧ t.toMP ≤ t.publication + 8

/-- **Finding**: under compliance the committee may start (438.º n.º 7) ≤ 40 days after the count,
and legality control reaches the MP ≤ 48 days after it. -/
theorem ct_publication_bound (t : CTTimeline) (h : t.ok) :
    t.publication ≤ t.count + 40 ∧ t.toMP ≤ t.count + 48 ∧ t.roll + 13 ≤ t.vote := by
  unfold CTTimeline.ok at h; omega

/-- The registration may lawfully be requested before the employer is told the result. -/
theorem ct_registration_before_employer_notice :
    ∃ t : CTTimeline, t.ok ∧ t.regRequest < t.notifyEmployer :=
  ⟨⟨0, 0, 0, 15, 15, 30, 16, 16, 16⟩, by simp [CTTimeline.ok], by decide⟩

/-- Source: Lei 7/2009 [anexo] art. 430 n.º 2 (vigor 1900-01-01) "maioria simples dos votantes" for
the constitution (yes > no). -/
def constituted (yes no : Nat) : Bool := no < yes

/-! ## 3. Unions (447–468) -/

/-- Source: Lei 7/2009 [anexo] art. 447 n.º 4 a) (vigor 2023-05-01) "nos 30 dias posteriores à sua
recepção" and n.º 7 "após a publicação dos estatutos … ou 30 dias após o registo". -/
def start447 (pub reg : Nat) : Nat := min pub (reg + 30)

/-- **Finding**: if the 30-day publication deadline is kept, the "30 days after registration"
alternative never brings the start forward. -/
theorem start447_redundant_alt (rec reg pub : Nat) (h1 : rec ≤ reg) (h2 : pub ≤ rec + 30) :
    start447 pub reg = pub := by
  unfold start447; omega

/-- It only matters if the ministry is late. -/
theorem start447_late (rec pub : Nat) (h : rec + 30 < pub) : start447 pub rec = rec + 30 := by
  unfold start447; omega

/-- Source: Lei 7/2009 [anexo] art. 447 n.º 4 b) (vigor 2023-05-01) "nos oito dias posteriores à
publicação", n.º 8 "no prazo de 15 dias a contar da recepção": worst case from reception of the
statutes to the MP's action. -/
theorem union_control_chain (rec pub mp act : Nat) (h1 : pub ≤ rec + 30) (h2 : mp ≤ pub + 8)
    (h3 : act ≤ mp + 15) : act ≤ rec + 53 := by omega

/-- Source: Lei 7/2009 [anexo] art. 451 n.º 2 (vigor 1900-01-01) "Os estatutos de associação de
empregadores podem atribuir mais de um voto … até ao limite de 10 vezes o número de votos do associado
com o menor número de votos" (employers' associations only).
**Finding**: a coalition of `k` out of `N` associates holding a strict majority of votes satisfies
11 k > N. `sc` = coalition votes, `sr` = others' votes, `m` = smallest number of votes. -/
theorem assoc_majority_needs_members (N k m sc sr : Nat) (hk : k ≤ N)
    (hc : sc ≤ 10 * m * k) (hr : m * (N - k) ≤ sr) (hmaj : sr < sc) : N < 11 * k := by
  have h1 : m * (N - k) < m * (10 * k) := by
    calc m * (N - k) ≤ sr := hr
      _ < sc := hmaj
      _ ≤ 10 * m * k := hc
      _ = m * (10 * k) := by rw [Nat.mul_comm 10 m, Nat.mul_assoc]
  have h2 : N - k < 10 * k := Nat.lt_of_mul_lt_mul_left h1
  omega

/-- Source: Lei 7/2009 [anexo] art. 451 n.º 3 (vigor 1900-01-01) "não podendo o número daqueles
ultrapassar um terço do total dos membros". -/
def multiOrganOK (multi total : Nat) : Bool := 3 * multi ≤ total

/-- Source: Lei 7/2009 [anexo] art. 451 n.º 1 c) (vigor 1900-01-01) "não pode ter duração superior a
quatro anos"; art. 454 n.º 1 (vigor 1900-01-01) "no prazo de 30 dias após a eleição"; art. 456 n.º 1
(vigor 2019-10-01) "num período de seis anos a contar da publicação anterior".
**Finding**: a compliant association never reaches the 6-year trigger. `fourY` / `sixY` are the day
lengths of the 4 / 6 calendar years concerned (≤ 1461 / ≥ 2190 days). -/
theorem union_456_never_triggers (e1 p1 e2 p2 fourY sixY : Nat) (hy4 : fourY ≤ 1461) (hy6 : 2190 ≤ sixY)
    (hp1 : e1 ≤ p1) (he : e2 ≤ e1 + fourY) (hp2 : p2 ≤ e2 + 30) : p2 < p1 + sixY := by omega

/-- Source: Lei 7/2009 [anexo] art. 458 n.ºs 3, 7 (vigor 1900-01-01) "produzem efeitos a partir do mês
seguinte ao da sua entrega" / "até ao dia 15 do mês seguinte": months as indices, the first quota is
delivered by day 15 of month `m + 2` if the authorization is handed in during month `m`. -/
def firstQuotaDelivery (m : Nat) : Nat × Nat := (m + 2, 15)

/-- Source: Lei 7/2009 [anexo] art. 463 n.º 1 (vigor 1900-01-01) "a) … menos de 50 …, um; b) … 50 a 99
…, dois; c) … 100 a 199 …, três; d) … 200 a 499 …, seis; e) … 500 ou mais …, 6 + [(n - 500): 200]"
and n.º 3 "arredondado para a unidade imediatamente superior". -/
def del463 (n : Nat) : Nat :=
  if n < 50 then 1 else if n < 100 then 2 else if n < 200 then 3 else if n < 500 then 6
  else 6 + (n - 500 + 199) / 200

/-- Floor reading of the formula (ignoring n.º 3), for comparison. -/
def del463floor (n : Nat) : Nat :=
  if n < 50 then 1 else if n < 100 then 2 else if n < 200 then 3 else if n < 500 then 6
  else 6 + (n - 500) / 200

theorem del463_mono {a b : Nat} (h : a ≤ b) : del463 a ≤ del463 b := by
  unfold del463; (repeat' split) <;> omega

theorem del463_seamless_500 : del463 499 = 6 ∧ del463 500 = 6 ∧ del463 501 = 7 := by decide

theorem del463_ceil_vs_floor (n : Nat) :
    del463floor n ≤ del463 n ∧ del463 n ≤ del463floor n + 1 ∧
    (500 ≤ n → (del463 n = del463floor n ↔ (n - 500) % 200 = 0)) := by
  unfold del463 del463floor; (repeat' split) <;> omega

theorem del463_seventh : (∀ n, del463 n = 7 → 501 ≤ n) ∧ (∀ n, del463floor n = 7 → 700 ≤ n) := by
  constructor <;> intro n <;> simp only [del463, del463floor] <;> (repeat' split) <;> omega

/-- Source: Lei 7/2009 [anexo] art. 464 n.º 1 (vigor 1900-01-01) "a título permanente em empresa ou
estabelecimento com 150 ou mais trabalhadores". -/
def permanentPremises (n : Nat) : Bool := 150 ≤ n

/-- Source: Lei 7/2009 [anexo] art. 467 n.º 1 (vigor 1900-01-01) "cinco horas por mês, ou oito horas
por mês se fizer parte de comissão intersindical" (minutes). -/
def credit467 (intersind : Bool) : Nat := if intersind then 8 * 60 else 5 * 60

/-- Source: Lei 7/2009 [anexo] art. 468 n.º 2 (vigor 1900-01-01) "a) … menos de 50 …, um; … i) … 10 000 ou
mais …, 12". -/
def dir468 (n : Nat) : Nat :=
  if n < 50 then 1 else if n < 100 then 2 else if n < 200 then 3 else if n < 500 then 4
  else if n < 1000 then 6 else if n < 2000 then 7 else if n < 5000 then 8
  else if n < 10000 then 10 else 12

/-- `dir468` as a sum of threshold steps. -/
theorem dir468_steps (n : Nat) : dir468 n = 1 + (if 50 ≤ n then 1 else 0) + (if 100 ≤ n then 1 else 0) +
    (if 200 ≤ n then 1 else 0) + (if 500 ≤ n then 2 else 0) + (if 1000 ≤ n then 1 else 0) +
    (if 2000 ≤ n then 1 else 0) + (if 5000 ≤ n then 2 else 0) + (if 10000 ≤ n then 2 else 0) := by
  unfold dir468
  by_cases h1 : n < 50
  · simp only [h1, if_true]; repeat rw [if_neg (by omega)]
  by_cases h2 : n < 100
  · simp only [h1, h2, if_true, if_false]; repeat (first | rw [if_neg (show ¬ _ ≤ n by omega)] | rw [if_pos (show _ ≤ n by omega)])
  by_cases h3 : n < 200
  · simp only [h1, h2, h3, if_true, if_false]; repeat (first | rw [if_neg (show ¬ _ ≤ n by omega)] | rw [if_pos (show _ ≤ n by omega)])
  by_cases h4 : n < 500
  · simp only [h1, h2, h3, h4, if_true, if_false]; repeat (first | rw [if_neg (show ¬ _ ≤ n by omega)] | rw [if_pos (show _ ≤ n by omega)])
  by_cases h5 : n < 1000
  · simp only [h1, h2, h3, h4, h5, if_true, if_false]; repeat (first | rw [if_neg (show ¬ _ ≤ n by omega)] | rw [if_pos (show _ ≤ n by omega)])
  by_cases h6 : n < 2000
  · simp only [h1, h2, h3, h4, h5, h6, if_true, if_false]; repeat (first | rw [if_neg (show ¬ _ ≤ n by omega)] | rw [if_pos (show _ ≤ n by omega)])
  by_cases h7 : n < 5000
  · simp only [h1, h2, h3, h4, h5, h6, h7, if_true, if_false]; repeat (first | rw [if_neg (show ¬ _ ≤ n by omega)] | rw [if_pos (show _ ≤ n by omega)])
  by_cases h8 : n < 10000
  · simp only [h1, h2, h3, h4, h5, h6, h7, h8, if_true, if_false]; repeat (first | rw [if_neg (show ¬ _ ≤ n by omega)] | rw [if_pos (show _ ≤ n by omega)])
  · simp only [h1, h2, h3, h4, h5, h6, h7, h8, if_false]; repeat (first | rw [if_neg (show ¬ _ ≤ n by omega)] | rw [if_pos (show _ ≤ n by omega)])

theorem dir468_mono {a b : Nat} (h : a ≤ b) : dir468 a ≤ dir468 b := by
  rw [dir468_steps, dir468_steps]
  have s : ∀ t c : Nat, (if t ≤ a then c else 0) ≤ (if t ≤ b then c else 0) := by
    intro t c; split <;> split <;> omega
  have := s 50 1; have := s 100 1; have := s 200 1; have := s 500 2; have := s 1000 1
  have := s 2000 1; have := s 5000 2; have := s 10000 2
  omega

/-- **Finding**: directors with credit and unlimited justified absences (468.º n.º 2) never outnumber
protected delegates (463.º), for the same number of sindicalizados. -/
theorem dir468_le_del463 (n : Nat) : dir468 n ≤ del463 n := by
  unfold dir468 del463; (repeat' split) <;> omega

/-- … and the gap is unbounded. -/
theorem del463_minus_dir468_unbounded (B : Nat) : ∃ n, B < del463 n - dir468 n :=
  ⟨10000 + 200 * B, by
    have h1 : del463 (10000 + 200 * B) = 6 + (10000 + 200 * B - 500 + 199) / 200 := by
      simp only [del463, if_neg (show ¬ (10000 + 200 * B < 50) by omega),
        if_neg (show ¬ (10000 + 200 * B < 100) by omega), if_neg (show ¬ (10000 + 200 * B < 200) by omega),
        if_neg (show ¬ (10000 + 200 * B < 500) by omega)]
    have h2 : dir468 (10000 + 200 * B) = 12 := by
      simp only [dir468, if_neg (show ¬ (10000 + 200 * B < 50) by omega),
        if_neg (show ¬ (10000 + 200 * B < 100) by omega), if_neg (show ¬ (10000 + 200 * B < 200) by omega),
        if_neg (show ¬ (10000 + 200 * B < 500) by omega), if_neg (show ¬ (10000 + 200 * B < 1000) by omega),
        if_neg (show ¬ (10000 + 200 * B < 2000) by omega), if_neg (show ¬ (10000 + 200 * B < 5000) by omega),
        if_neg (show ¬ (10000 + 200 * B < 10000) by omega)]
    rw [h1, h2]; omega⟩

/-- Source: Lei 7/2009 [anexo] art. 468 n.ºs 1, 5 (vigor 1900-01-01) "quatro dias de trabalho por mês" /
"faltas justificadas até ao limite de 33 por ano". -/
def directorCreditDaysYear : Nat := 4 * 12
def excessDirectorAbsences : Nat := 33

theorem excess_director_absences_lt_credit : excessDirectorAbsences < directorCreditDaysYear := by decide

/-- Total monthly union-delegate credit in a company (all ordinary delegates, minutes). -/
def delegateHours (n : Nat) : Nat := del463 n * credit467 false

theorem delegateHours_mono {a b : Nat} (h : a ≤ b) : delegateHours a ≤ delegateHours b :=
  Nat.mul_le_mul_right _ (del463_mono h)

/-! ## 4. Collective agreements: survival and lapse (499–504) -/

/-- Source: Lei 7/2009 [anexo] art. 499 n.º 2 (vigor 1900-01-01) "vigora pelo prazo de um ano e
renova-se sucessivamente por igual período": end of the `k`-th period (years from start). -/
def vig499 (k : Nat) : Nat := k + 1

/-- Source: Lei 7/2009 [anexo] art. 500 n.º 3 (vigor 2023-04-04) "No prazo de 10 dias a contar da data
da denúncia"; art. 500-A n.º 2 (vigor 1900-01-01) "no prazo de 10 dias a contar da data da receção". -/
def copyDeadline (den : Nat) : Nat := den + 10
def arb500ADeadline (receipt : Nat) : Nat := receipt + 10

/-- Source: Lei 7/2009 [anexo] art. 501 n.º 1 (vigor 2023-04-04) "caduca decorridos três anos sobre a
verificação de um dos seguintes factos". Readings: the first fact starts the clock, or each fact
restarts it (`y3 f` = day number three years after `f`, monotone). -/
def clauseLapseFirst (y3 : Nat → Nat) (facts : List Nat) : Nat := y3 (facts.foldr min (facts.headD 0))
def clauseLapseLatest (y3 : Nat → Nat) (facts : List Nat) : Nat := y3 (facts.foldr max 0)

theorem foldr_min_le (l : List Nat) (d : Nat) : l.foldr min d ≤ d := by
  induction l with
  | nil => simp
  | cons y u ihu => simp only [List.foldr_cons]; omega

theorem le_foldr_max (l : List Nat) (d : Nat) (hd : d ∈ l) : d ≤ l.foldr max 0 := by
  induction l with
  | nil => simp at hd
  | cons y u ih =>
    simp only [List.foldr_cons]
    rcases List.mem_cons.1 hd with h | h
    · omega
    · have := ih h; omega

theorem foldr_min_le_max (l : List Nat) (d : Nat) (hd : d ∈ l) :
    l.foldr min d ≤ l.foldr max 0 :=
  Nat.le_trans (foldr_min_le l d) (le_foldr_max l d hd)

theorem clause_first_le_latest (y3 : Nat → Nat) (hmono : ∀ a b, a ≤ b → y3 a ≤ y3 b)
    (facts : List Nat) : clauseLapseFirst y3 facts ≤ clauseLapseLatest y3 facts := by
  unfold clauseLapseFirst clauseLapseLatest
  apply hmono
  cases facts with
  | nil => simp
  | cons x t => exact foldr_min_le_max _ _ (by simp)

/-- Survival scenario after a denunciation (art. 501 n.ºs 3–5), in day numbers.
Source: Lei 7/2009 [anexo] art. 501 n.º 3 (vigor 2023-04-04) "mantém-se em regime de sobrevigência
durante o período em que decorra a negociação … ou no mínimo durante 12 meses"; n.º 4 "por um período
superior a 30 dias, o prazo de sobrevigência suspende-se"; n.º 5 "o período de negociação, com
suspensão, não pode exceder o prazo de 18 meses". -/
structure Sobre where
  den : Nat
  a12 : Nat
  a18 : Nat
  negEnd : Nat
  susp : Nat

/-- Reading R1: the 18-month cap counts calendar time including suspensions. -/
def Sobre.endR1 (s : Sobre) : Nat := min (max (s.a12 + s.susp) s.negEnd) s.a18
/-- Reading R2: the 18 months count only unsuspended time. -/
def Sobre.endR2 (s : Sobre) : Nat := min (max (s.a12 + s.susp) s.negEnd) (s.a18 + s.susp)

theorem sobre_R1_bounds (s : Sobre) (h : s.a12 ≤ s.a18) : s.a12 ≤ s.endR1 ∧ s.endR1 ≤ s.a18 := by
  unfold Sobre.endR1; omega

/-- **Finding**: under R1 suspension beyond the remaining 6 months is wasted. -/
theorem sobre_R1_saturates (s : Sobre) (h : s.a18 ≤ s.a12 + s.susp) : s.endR1 = s.a18 := by
  unfold Sobre.endR1; omega

/-- … under R2 survival is unbounded: n.º 5 would bound nothing. -/
theorem sobre_R2_unbounded (den a12 a18 B : Nat) :
    ∃ neg susp, B < (Sobre.mk den a12 a18 neg susp).endR2 :=
  ⟨B + a18 + 1, B + 1, by simp only [Sobre.endR2]; omega⟩

theorem sobre_R1_le_R2 (s : Sobre) : s.endR1 ≤ s.endR2 := by
  unfold Sobre.endR1 Sobre.endR2; omega

/-- Source: Lei 7/2009 [anexo] art. 501 n.º 4 (vigor 2023-04-04): suspension produced by one
interruption of `i` days. Reading W: the whole interruption counts once it exceeds 30 days;
reading E: only the excess over 30 days. -/
def suspWhole (i : Nat) : Nat := if 30 < i then i else 0
def suspExcess (i : Nat) : Nat := i - 30

/-- **Finding**: reading W has a 31-day cliff, reading E is continuous. -/
theorem interruption_cliff :
    suspWhole 30 = 0 ∧ suspWhole 31 = 31 ∧ ∀ i, suspExcess (i + 1) ≤ suspExcess i + 1 := by
  refine ⟨by decide, by decide, fun i => ?_⟩; unfold suspExcess; omega

theorem suspWhole_ge_excess (i : Nat) : suspExcess i ≤ suspWhole i := by
  unfold suspExcess suspWhole; split <;> omega

theorem susp_mono {i j : Nat} (h : i ≤ j) : suspWhole i ≤ suspWhole j ∧ suspExcess i ≤ suspExcess j := by
  unfold suspWhole suspExcess; constructor <;> (try split) <;> (try split) <;> omega

/-- Source: Lei 7/2009 [anexo] art. 501 n.º 6 (vigor 2023-04-04) "mantém-se em vigor durante 45 dias
após qualquer das partes comunicar …, após o que caduca, produzindo a caducidade efeitos: a) No dia
seguinte à publicação …; ou b) Decorridos 90 dias daquela comunicação". -/
def caduca (comm : Nat) : Nat := comm + 45
def effectsA (pub : Nat) : Nat := pub + 1
def effectsB (comm : Nat) : Nat := comm + 90

/-- **Finding**: a) is coherent with the 45 days in force only if publication is ≥ 44 days after the
communication. -/
theorem effects_a_coherent_iff (comm pub : Nat) : caduca comm ≤ effectsA pub ↔ comm + 44 ≤ pub := by
  unfold caduca effectsA; omega

/-- Under b) the convention has lapsed 45 days before the lapse has effects. -/
theorem effects_b_gap (comm : Nat) : effectsB comm = caduca comm + 45 := by
  unfold effectsB caduca; omega

/-- **Finding** (lapse window, abstract months; effects under option b) only): when the closing
communication is made as soon as
survival ends (R1), the convention lapses within [a12 + 45, a18 + 45] and the lapse has effects
(reading b) by a18 + 90; with a 501.º-A suspension `s4 ≤ 123` days outside the cap, by a18 + 213. -/
theorem lapse_window (s : Sobre) (h : s.a12 ≤ s.a18) (s4 : Nat) (h4 : s4 ≤ 123) :
    s.a12 + 45 ≤ caduca s.endR1 ∧ caduca s.endR1 ≤ s.a18 + 45 ∧ effectsB s.endR1 ≤ s.a18 + 90 ∧
    effectsB (s.endR1 + s4) ≤ s.a18 + 213 := by
  have := sobre_R1_bounds s h; unfold caduca effectsB; omega

/-- Rights that survive the lapse. Source: Lei 7/2009 [anexo] art. 501 n.º 8 (vigor 2023-04-04)
"retribuição …, categoria e respetiva definição, duração do tempo de trabalho e regimes de proteção
social …, de parentalidade e de segurança e saúde no trabalho". -/
inductive Right | retribuicao | categoria | duracao | protecaoSocial | parentalidade | sst | other
  deriving DecidableEq, Repr

def survives501_8 : Right → Bool
  | .other => false
  | _ => true

/-- Whether a right of the convention applies on day `t`, given the effective lapse day `L`. -/
def inForce (L t : Nat) (r : Right) : Bool := t < L || survives501_8 r

/-- Restatement of n.º 8 as modelled by `inForce` (not a derived finding): on the effective lapse day
every right outside n.º 8 disappears at once; n.º 8 rights persist (until a new instrument).  Assumes
no agreement on effects (n.º 7 / first part of n.º 8), which could keep other rights. -/
theorem cliff501 (L : Nat) (hL : 1 ≤ L) :
    inForce L (L - 1) .other = true ∧ inForce L L .other = false ∧
    ∀ r t, survives501_8 r = true → inForce L t r = true := by
  refine ⟨by simp [inForce]; omega, by simp [inForce, survives501_8], fun r t h => by simp [inForce, h]⟩

/-- Source: Lei 7/2009 [anexo] art. 501 n.º 7 (vigor 2023-04-04) "notifica as partes, dentro do prazo
referido no número anterior, para que … acordem esses efeitos, no prazo de 15 dias": deadline of the
agreement when the notification is on day `notif`. -/
def agreeDeadline (notif : Nat) : Nat := notif + 15

/-- **Finding**: with "prazo" = the 45 days, the agreement always closes before effects under b). -/
theorem n7_reading45_fits (comm notif : Nat) (h : notif ≤ comm + 45) :
    agreeDeadline notif < effectsB comm := by
  unfold agreeDeadline effectsB; omega

/-- … with "prazo" = the 90 days it may close after the lapse has taken effect. -/
theorem n7_reading90_overflows (comm : Nat) :
    ∃ notif, notif ≤ comm + 90 ∧ effectsB comm < agreeDeadline notif :=
  ⟨comm + 90, by omega, by unfold agreeDeadline effectsB; omega⟩

/-- Source: Lei 7/2009 [anexo] art. 501-A n.º 1 (vigor 2023-04-04) "no período entre 90 e 60 dias
antes do decurso do período de sobrevigência". -/
def window501A (endS t : Nat) : Bool := t + 90 ≥ endS && t + 60 ≤ endS

/-- **Finding**: the 501.º-A window never overlaps the 10-day window of 500.º-A n.º 2, which runs
from the *receipt* `r` of the denunciation (any receipt within 264 days of the denunciation date;
survival counted from the denunciation date). -/
theorem window501A_after_500A (s : Sobre) (h12 : s.den + 365 ≤ s.a12) (h : s.a12 ≤ s.a18) (t r : Nat)
    (hr : r ≤ s.den + 264) (hw : window501A s.endR1 t = true) :
    s.den + 275 ≤ t ∧ arb500ADeadline r < t := by
  have := sobre_R1_bounds s h
  simp [window501A, arb500ADeadline] at hw ⊢; omega

/-- Source: Lei 7/2009 [anexo] art. 501-A n.ºs 4, 8 (vigor 2023-04-04) "por um prazo não superior a
quatro meses" / "no prazo correspondente a metade do prazo fixado". -/
def mediatorProposalDeadline (start suspDays : Nat) : Nat := start + suspDays / 2

/-! ### Calendar months -/

/-- Calendar-month addition with end-of-month clamping. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let s := (t.m - 1) + k
  let y := t.y + s / 12
  let m := s % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Days from day number `n` to the same day `k` months later. -/
def monthSpan (n k : Nat) : Nat := (addMonths (Date.ofDays n) k).toDays - n

/-- The property checked for each day. -/
def spanOK (n : Nat) : Bool :=
  let a := monthSpan n 12; let b := monthSpan n 18; let c := monthSpan n 4
  365 ≤ a && a ≤ 366 && 546 ≤ b && b ≤ 550 && 120 ≤ c && c ≤ 123

def checkFrom (n : Nat) : Nat → Bool
  | 0 => true
  | f + 1 => spanOK n && checkFrom (n + 1) f

theorem checkFrom_spec (n f : Nat) (h : checkFrom n f = true) : ∀ i, i < f → spanOK (n + i) = true := by
  induction f generalizing n with
  | zero => intro i hi; omega
  | succ f ih =>
    simp only [checkFrom, Bool.and_eq_true] at h
    intro i hi
    cases i with
    | zero => simpa using h.1
    | succ i => have := ih (n + 1) h.2 i (by omega); rwa [show n + (i + 1) = n + 1 + i by omega]

/-- Day number of 2025-01-01. -/
def d2025 : Nat := Date.toDays ⟨2025, 1, 1⟩

-- `decide` goes through 1461 days; without the option: maximum recursion depth reached.
set_option maxRecDepth 100000 in
theorem spans_2025_2028 : checkFrom d2025 1461 = true := by decide

/-- **Finding** (lapse window in days, every denunciation date of 2025–2028): lapse 410–595 days
after the denunciation; effects (b) ≤ 640 days; with a 4-month 501.º-A suspension ≤ 763 days.
The 12 / 18 months run from the denunciation date (modelling choice; 500.º-A n.º 3 suspensions and
501.º-A n.º 12 suspensions are not modelled). -/
theorem lapse_window_days (i : Nat) (hi : i < 1461) (neg susp : Nat) :
    let den := d2025 + i
    let s : Sobre := ⟨den, den + monthSpan den 12, den + monthSpan den 18, neg, susp⟩
    den + 410 ≤ caduca s.endR1 ∧ caduca s.endR1 ≤ den + 595 ∧ effectsB s.endR1 ≤ den + 640 := by
  have h := checkFrom_spec d2025 1461 spans_2025_2028 i hi
  simp only [spanOK, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [Sobre.endR1, caduca, effectsB]
  omega

/-- With the 501.º-A suspension (≤ 4 months ≤ 123 days, checked for these years). -/
theorem lapse_window_days_501A (i : Nat) (hi : i < 1461) (neg susp s4 : Nat) (h4 : s4 ≤ 123) :
    let den := d2025 + i
    let s : Sobre := ⟨den, den + monthSpan den 12, den + monthSpan den 18, neg, susp⟩
    effectsB (s.endR1 + s4) ≤ den + 763 := by
  have h := checkFrom_spec d2025 1461 spans_2025_2028 i hi
  simp only [spanOK, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [Sobre.endR1, effectsB]
  omega

/-! ## 5. Arbitration, conciliation, mediation (505–529) -/

/-- Source: Lei 7/2009 [anexo] art. 505 n.º 2 (vigor 1900-01-01) "no prazo de cinco dias a contar da
decisão"; art. 507 n.º 2 (vigor 1900-01-01) "três árbitros, sendo dois nomeados, um por cada parte". -/
def arbDecisionSend (decision : Nat) : Nat := decision + 5
def arbitrators507 : Nat := 2 + 1

/-- Source: Lei 7/2009 [anexo] art. 508 n.ºs 1–2 (vigor 1900-01-01): admissibility of compulsory
arbitration (a) first convention after failed procedures and bad faith; b) CPCS recommendation;
c) ministerial initiative for essential services); a)–c) for first conventions, only b)–c) for
revisions. -/
def arbObrigAdmissible (first failedAndBadFaith cpcsRec essential minister : Bool) : Bool :=
  (first && failedAndBadFaith) || cpcsRec || (minister && essential)

theorem arbObrig_revision (f c e m : Bool) :
    arbObrigAdmissible false f c e m = (c || (m && e)) := by
  cases f <;> cases c <;> cases e <;> cases m <;> rfl

/-- Source: Lei 7/2009 [anexo] art. 510 n.º 1 (vigor 2023-04-04) "não seja celebrada nova convenção nos
12 meses subsequentes, e não haja outra convenção aplicável a pelo menos 50 % dos trabalhadores";
art. 511 n.º 1 a) "Nos 12 meses subsequentes ao termo do prazo"; n.ºs 2–4 "15 dias", "60 dias",
"30 dias". Day numbers `c12`, `c24` of lapse + 12 / + 24 months are parameters. -/
def necArbAdmissible (noNewConv : Bool) (covered total : Nat) : Bool := noNewConv && 2 * covered < total
def necArbRequestOK (c12 c24 req : Nat) : Bool := c12 ≤ req && req ≤ c24
def necArbDecisionDeadline (req : Nat) : Nat := req + 60
def necArbStartDeadline501A (req : Nat) : Nat := req + 30

/-- The opposition period (15 days) always ends before the decision deadline; the decision on any
admissible request comes at most 12 months + 60 days after the first possible day.  The bound
`pubAviso ≤ req + 30` is an assumption: 511.º n.º 2 only says "publicação imediata".  The decision
deadline is counted from the request (reception assumed the same day). -/
theorem necArb_chain (c12 c24 req pubAviso : Nat) (h : necArbRequestOK c12 c24 req = true)
    (hp : pubAviso ≤ req + 30) :
    pubAviso + 15 < necArbDecisionDeadline req ∧ necArbDecisionDeadline req ≤ c24 + 60 := by
  simp [necArbRequestOK, necArbDecisionDeadline] at *; omega

/-- Exactly half coverage blocks necessary arbitration ("pelo menos 50 %"). -/
theorem necArb_half_blocks (t : Nat) : necArbAdmissible true t (2 * t) = false := by
  simp [necArbAdmissible]

/-- Source: Lei 7/2009 [anexo] art. 523 n.º 3 b) (vigor 1900-01-01) "aviso prévio de oito dias";
art. 524 n.ºs 3–4 "Nos 10 dias seguintes" / "no prazo de cinco dias"; art. 526 n.º 3 b) "um mês após
o início de conciliação" (≥ 28 days); art. 527 n.ºs 3, 7, 8, 9 "10 dias", "30 dias", "10 dias",
"dois dias". -/
structure MedTimeline where
  request : Nat
  appoint : Nat
  proposal : Nat
  answers : Nat
  outcome : Nat

def MedTimeline.ok (t : MedTimeline) : Prop :=
  t.request ≤ t.appoint ∧ t.appoint ≤ t.request + 10 ∧ t.appoint ≤ t.proposal ∧
  t.proposal ≤ t.appoint + 30 ∧ t.proposal ≤ t.answers ∧ t.answers ≤ t.proposal + 10 ∧
  t.answers ≤ t.outcome ∧ t.outcome ≤ t.answers + 2

/-- **Finding**: a statutory mediation ends ≤ 52 days after the request. -/
theorem mediation_chain_bound (t : MedTimeline) (h : t.ok) : t.outcome ≤ t.request + 52 := by
  unfold MedTimeline.ok at h; omega

/-- … the maximal run, with no meeting between appointment and proposal, already exceeds the
30-day interruption threshold of 501.º n.º 4 (if a mediation without meetings counted as an
interruption, a lawful mediation could suspend survival). -/
theorem mediation_crosses_interruption :
    ∃ t : MedTimeline, t.ok ∧ 30 < t.answers - t.appoint :=
  ⟨⟨0, 10, 40, 50, 52⟩, by simp [MedTimeline.ok], by decide⟩

/-- Unilateral path conciliation → mediation: notice (8 days) + convocation (≤ 10 days) +
one month: mediation can never be requested unilaterally before 8 + 28 days after the notice. -/
theorem unilateral_mediation_earliest (notice concReq concStart medReq monthLen : Nat)
    (h1 : notice + 8 ≤ concReq) (h2 : concReq ≤ concStart) (h3 : concStart + monthLen ≤ medReq)
    (hm : 28 ≤ monthLen) : notice + 36 ≤ medReq := by omega

/-! ## 6. Strikes (530–545) -/

/-- Source: Lei 7/2009 [anexo] art. 531 n.º 2 (vigor 1900-01-01) "a maioria dos trabalhadores participe
na votação e a deliberação seja aprovada por voto secreto pela maioria dos votantes". -/
def strikeApproved (n participants yes : Nat) : Bool :=
  n < 2 * participants && participants < 2 * yes && yes ≤ participants && participants ≤ n

/-- **Finding**: an approved strike always has the votes of more than a quarter of the workforce … -/
theorem strike_assembly_quarter (n p y : Nat) (h : strikeApproved n p y = true) : n < 4 * y := by
  simp [strikeApproved] at h; omega

/-- … and a quarter plus 2 can suffice. -/
theorem strike_assembly_quarter_tight (n : Nat) (hn : 2 ≤ n) :
    ∃ p y, strikeApproved n p y = true ∧ 4 * y ≤ n + 6 :=
  ⟨n / 2 + 1, (n / 2 + 1) / 2 + 1, by simp [strikeApproved]; omega, by omega⟩

/-- Essential sectors. Source: Lei 7/2009 [anexo] art. 537 n.º 2 (vigor 1900-01-01) a)–i). -/
inductive Sector | correios | saude | salubridade | energia | aguas | bombeiros | atendimento
  | transportes | valores | other
  deriving DecidableEq, Repr

def essential537 : Sector → Bool
  | .other => false
  | _ => true

/-- Source: Lei 7/2009 [anexo] art. 534 n.º 1 (vigor 1900-01-01) "antecedência mínima de cinco dias
úteis ou, em situação referida no n.º 1 do artigo 537.º, 10 dias úteis". -/
def noticeWD (s : Sector) : Nat := if essential537 s then 10 else 5

/-- Working day (Mon–Fri) on day number `n` (weekday `(n + 2) % 7`, 0 = Monday, as `Law.Date.weekday`). -/
def isWD (n : Nat) : Bool := (n + 2) % 7 < 5

theorem isWD_weekday (t : Date) : isWD t.toDays = decide (Date.weekday t < 5) := by
  simp [isWD, Date.weekday]

/-- First working day after `n`. -/
def nextWD (n : Nat) : Nat :=
  if (n + 2) % 7 = 4 then n + 3 else if (n + 2) % 7 = 5 then n + 2 else n + 1

/-- The `k`-th working day after `n`. -/
def kthWD : Nat → Nat → Nat
  | 0, n => n
  | k + 1, n => nextWD (kthWD k n)

/-- Earliest strike day: `k` full working days must lie between the notice day and the strike. -/
def earliestStrike (k notice : Nat) : Nat := kthWD k notice + 1

theorem nextWD_spec (n : Nat) : n < nextWD n ∧ isWD (nextWD n) = true ∧
    ∀ m, n < m → m < nextWD n → isWD m = false := by
  unfold nextWD isWD
  split <;> (try split) <;> refine ⟨by omega, by simp; omega, ?_⟩ <;> intro m h1 h2 <;> simp <;> omega

theorem nextWD_shift (n q : Nat) : nextWD (n + 7 * q) = nextWD n + 7 * q := by
  have h : (n + 7 * q + 2) % 7 = (n + 2) % 7 := by omega
  simp only [nextWD, h]; split <;> (try split) <;> omega

theorem kthWD_shift (k n q : Nat) : kthWD k (n + 7 * q) = kthWD k n + 7 * q := by
  induction k with
  | zero => rfl
  | succ k ih => simp only [kthWD, ih, nextWD_shift]

theorem kthWD_reduce (k n : Nat) : kthWD k n = kthWD k (n % 7) + 7 * (n / 7) := by
  conv => lhs; rw [show n = n % 7 + 7 * (n / 7) by omega]
  exact kthWD_shift _ _ _

/-- **Finding**: for every notice date, a 5-working-day notice allows the strike 6–8 days later. -/
theorem notice5_range (n : Nat) : n + 6 ≤ earliestStrike 5 n ∧ earliestStrike 5 n ≤ n + 8 := by
  unfold earliestStrike
  rw [kthWD_reduce]
  have hr : ∀ r, r < 7 → r + 5 ≤ kthWD 5 r ∧ kthWD 5 r ≤ r + 7 := by decide
  have := hr (n % 7) (Nat.mod_lt _ (by decide)); omega

/-- … a 10-working-day notice allows it 13–15 days later. -/
theorem notice10_range (n : Nat) : n + 13 ≤ earliestStrike 10 n ∧ earliestStrike 10 n ≤ n + 15 := by
  unfold earliestStrike
  rw [kthWD_reduce]
  have hr : ∀ r, r < 7 → r + 12 ≤ kthWD 10 r ∧ kthWD 10 r ≤ r + 14 := by decide
  have := hr (n % 7) (Nat.mod_lt _ (by decide)); omega

/-- The 10-day earliest start is exactly one week after the 5-day one. -/
theorem notice_ordering (n : Nat) : earliestStrike 10 n = earliestStrike 5 n + 7 := by
  unfold earliestStrike
  rw [kthWD_reduce, kthWD_reduce 5]
  have hr : ∀ r, r < 7 → kthWD 10 r = kthWD 5 r + 7 := by decide
  have := hr (n % 7) (Nat.mod_lt _ (by decide)); omega

/-! Holidays: an arbitrary predicate `hol`. -/

def isWDh (hol : Nat → Bool) (n : Nat) : Bool := isWD n && !hol n

/-- First working non-holiday day ≥ `m`, searching `fuel` days. -/
def findWD (hol : Nat → Bool) : Nat → Nat → Nat
  | m, 0 => m
  | m, f + 1 => if isWDh hol m then m else findWD hol (m + 1) f

/-- Searches at most 400 days (if no working day exists within them, returns a non-working day; the
lower bounds below are unaffected). -/
def nextWDh (hol : Nat → Bool) (n : Nat) : Nat := findWD hol (n + 1) 400

def kthWDh (hol : Nat → Bool) : Nat → Nat → Nat
  | 0, n => n
  | k + 1, n => nextWDh hol (kthWDh hol k n)

def earliestStrikeH (hol : Nat → Bool) (k notice : Nat) : Nat := kthWDh hol k notice + 1

theorem findWD_ge (hol : Nat → Bool) (m f : Nat) : m ≤ findWD hol m f := by
  induction f generalizing m with
  | zero => simp [findWD]
  | succ f ih =>
    simp only [findWD]; split
    · exact Nat.le_refl m
    · have := ih (m + 1); omega

theorem kthWDh_add (hol : Nat → Bool) (k b n : Nat) : kthWDh hol k n + b ≤ kthWDh hol (k + b) n := by
  induction b with
  | zero => simp
  | succ b ih =>
    rw [← Nat.add_assoc]
    show _ ≤ nextWDh hol (kthWDh hol (k + b) n)
    have := findWD_ge hol (kthWDh hol (k + b) n + 1) 400
    unfold nextWDh; omega

/-- **Finding**: whatever the holidays, the earliest start is ≥ k + 1 days after the notice and the
10-day start is ≥ 5 days after the 5-day one. -/
theorem notice_lb_holidays (hol : Nat → Bool) (k n : Nat) :
    n + k + 1 ≤ earliestStrikeH hol k n ∧ earliestStrikeH hol 5 n + 5 ≤ earliestStrikeH hol 10 n := by
  unfold earliestStrikeH
  have h1 := kthWDh_add hol 0 k n
  have h2 : kthWDh hol 5 n + 5 ≤ kthWDh hol 10 n := kthWDh_add hol 5 5 n
  simp [kthWDh] at h1
  omega

/-- Source: Lei 7/2009 [anexo] art. 538 n.ºs 4, 7 (vigor 2009-09-15) "na falta de acordo nos três dias
posteriores ao aviso prévio" / "até vinte e quatro horas antes do início do período de greve". -/
def agreementWindowEnd (notice : Nat) : Nat := notice + 3
def designationDeadline (strikeStart : Nat) : Nat := strikeStart - 1

/-- **Finding**: for every notice date and every set of holidays, the 3-day agreement window on
minimum services closes at least 2 days before the earliest strike day (and the designation
deadline the day before the strike comes after it). -/
theorem minservices_window_fits (hol : Nat → Bool) (s : Sector) (n start : Nat)
    (h : earliestStrikeH hol (noticeWD s) n ≤ start) :
    agreementWindowEnd n + 2 < start ∧ agreementWindowEnd n < designationDeadline start := by
  have := (notice_lb_holidays hol (noticeWD s) n).1
  have hk : 5 ≤ noticeWD s := by unfold noticeWD; split <;> omega
  unfold agreementWindowEnd designationDeadline; omega

/-! ### Criminal frames (407, 543, 545) -/

/-- A frame: maximum prison (months, 0 = none) and maximum fine (days, 0 = none). -/
structure Frame where
  prisonMax : Nat
  fineMax : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 7/2009 [anexo] art. 407 n.º 1 (vigor 1900-01-01) "pena de multa até 120 dias". -/
def f407_1 : Frame := ⟨0, 120⟩
/-- Source: Lei 7/2009 [anexo] art. 407 n.º 2 (vigor 1900-01-01) "pena de prisão até 1 ano". -/
def f407_2 : Frame := ⟨12, 0⟩
/-- Source: Lei 7/2009 [anexo] art. 543 (vigor 1900-01-01) "pena de multa até 120 dias". -/
def f543 : Frame := ⟨0, 120⟩
/-- Source: Lei 7/2009 [anexo] art. 545 (vigor 1900-01-01) "pena de prisão até 2 anos ou com pena de
multa até 240 dias". -/
def f545 : Frame := ⟨24, 240⟩

def Frame.withinCP (f : Frame) : Bool :=
  (f.prisonMax == 0 || (cpPrisonMinMonths ≤ f.prisonMax && f.prisonMax ≤ cpPrisonMaxMonths)) &&
  (f.fineMax == 0 || (cpFineMin ≤ f.fineMax && f.fineMax ≤ cpFineMax))

theorem penalties_within_CP : [f407_1, f407_2, f543, f545].all Frame.withinCP = true := by decide

/-- 545.º, and the 407.º n.ºs 1–2 pair, use 120 fine-days per year of prison. -/
theorem penalty_ratio_120 : f545.fineMax * 12 = 120 * f545.prisonMax ∧
    f407_1.fineMax * 12 = 120 * f407_2.prisonMax := by decide

/-- Strike-related crimes (543) are punished less than lock-out (545). -/
theorem strike_crime_lt_lockout : f543.fineMax < f545.fineMax ∧ f543.prisonMax < f545.prisonMax := by
  decide

/-! ### Sanity examples on real dates -/

/-- A notice given on Wednesday 2026-12-09 for a non-essential company: earliest strike on
Thursday 2026-12-17 (no holidays). -/
example : Date.ofDays (earliestStrike 5 (Date.toDays ⟨2026, 12, 9⟩)) = ⟨2026, 12, 17⟩ := by decide

example : addMonths ⟨2024, 8, 31⟩ 18 = ⟨2026, 2, 28⟩ := by decide

end Law.Trabalho.Coletivo
