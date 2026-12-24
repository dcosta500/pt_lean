import Law.Prazos.Counting

/-!
# The national calendar over concrete years: holidays, judicial holidays and the three regimes

## Formalized (all text from `data/dre.sqlite3`)
Facts about the definitions of `Law/Prazos/Counting.lean`, computed over stated ranges of years:
* the calendar: judicial holidays of Lei 62/2013 [decreto] art. 28 (vigor 1900-01-01) and compulsory
  holidays of Lei 7/2009 [anexo] art. 234 n.º 1 (vigor 2016-04-02);
* the same period under the three regimes: DL 47344/1966 [anexo] art. 279, DL 4/2015 [anexo] art. 87
  and Lei 41/2013 [anexo] arts. 138 and 139 (all with vigor 1900-01-01).

## Modelling choices and readings
* The regimes and their readings (R1 and R2 of CC 279 e), A and B of CPC 139 n.º 5) are those of
  `Counting`. `pt` is the national calendar, without municipal holidays or tolerância de ponto.
* Each fact is proved by evaluation in the kernel, so it holds for the years it states and no more.
  The theorems for every calendar are in `Counting`.

## Findings
* `cpc_cliff_2027`: CPC 138 n.º 1 cliff. For starts on days 1, 8, 15 and 22 of each month of 2027,
  "180 dias" (suspended in judicial holidays) end ≥ 8 days after "6 meses" (continuous).
* `ccR2_not_mono`: under reading R2 of CC 279 e) a longer period can end earlier (10 vs 11 days from
  15 Dec 2026: Mon 28 vs Sat 26 Dec). R1 is the coherent reading (`ccEnd_mono`).
* `divergence_10`, `divergence_10_tight`: for "10 dias" and every start in 2027, CPA ends 2–8 days
  after CC, CPC 0–49 days after CC, and CPC between 8 days before and 45 days after CPA (these two
  attained): neither the CPA nor the CPC regime dominates the other.
* `cpc_end_in_ferias`: CPC 138 n.º 2 can transfer the end of a suspended period *into* judicial
  holidays (Sat 15 Jul 2028 → Mon 17 Jul 2028).
* `grace_gap`: the reading of "dias úteis" in CPC 139 n.º 5 matters by 45 days for a period that
  ends on 15 Jul 2026 (the window ends on 20 Jul or on 3 Sep). Other dates may give more.
* `day_vs_month_indeterminate`: six months are 181 days from 1 Jan 2027 and 184 from 1 Jul 2027. So
  182 to 184 days are "more than six months" for some starts and not for others.

## Notes (not findings)
* `ferias_69`: 69 days of judicial holidays every year 2025–2074; the Easter period never overlaps
  the others.
* `holiday_collisions`, `collision_years`: in 2025–2074, 13 holidays on 13 days, except in 2038
  (Easter is 25 de Abril) and 2066 (Corpo de Deus is 10 de Junho); 5 holidays always inside judicial
  holidays (6 would need Easter on 24 April, which does not happen in these years).
* `easter_range`: in 2000–2199 Easter falls on a Sunday between 22 March and 25 April.
* `gap_ok`: in 2025–2029, ≤ 5 days to the next business day and ≤ 48 to the next day outside the
  judicial holidays, so in those years the fuel `W = 64` is enough for these two searches. It does
  not cover the searches that combine both conditions (`graceB`, `ccEndJuizo`).

## Left out
Years outside the stated ranges, municipal holidays, Carnaval (Lei 7/2009 art. 235) and tolerância
de ponto.
-/

namespace Law.Prazos

open Law.Date

/-! ## The PT calendar (Lei 62/2013 art. 28, Lei 7/2009 art. 234): facts over concrete ranges -/

/-- Splits a check over `n * k` values into `n` blocks of `k`. The kernel then evaluates one block
at a time, which keeps the memory low. -/
theorem all_range_blocks {n k : Nat} {p : Nat → Bool} (hk : 0 < k)
    (h : ∀ j < n, (List.range k).all (fun i => p (k * j + i)) = true) :
    (List.range (n * k)).all p = true := by
  simp only [List.all_eq_true, List.mem_range] at h ⊢
  intro x hx
  have := h (x / k) ((Nat.div_lt_iff_lt_mul hk).2 hx) (x % k) (Nat.mod_lt x hk)
  rwa [Nat.div_add_mod] at this

theorem easter_range : (List.range 200).all (fun i => let t := ofDays (easter (2000 + i));
    weekday t == 6 && ((t.m == 3 && 22 ≤ t.d) || (t.m == 4 && t.d ≤ 25))) := by decide +kernel

/-- 2025–2074: every year has exactly 69 days of judicial holidays (10 + 3 + 9 + 47): the Easter
period never overlaps the Christmas or summer periods. -/
theorem ferias_69 : (List.range 50).all (fun i =>
    ((yearDays (2025 + i)).filter ferias).length == 69) := by
  refine all_range_blocks (n := 10) (k := 5) (by decide) fun j hj => ?_
  match j, hj with
  | 0, _ | 1, _ | 2, _ | 3, _ | 4, _ | 5, _ | 6, _ | 7, _ | 8, _ | 9, _ => decide +kernel

-- Without the option, the theorem does not compile: the elaborator reaches the default limit of
-- 200000 heartbeats (deterministic timeout).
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
    ((hs.filter ferias).length == if e.m == 4 && e.d == 24 then 6 else 5)) := by
  refine all_range_blocks (n := 10) (k := 5) (by decide) fun j hj => ?_
  match j, hj with
  | 0, _ | 1, _ | 2, _ | 3, _ | 4, _ | 5, _ | 6, _ | 7, _ | 8, _ | 9, _ => decide +kernel

theorem collision_years : (List.range 50).filter (fun i =>
    let e := ofDays (easter (2025 + i)); e.m == 4 && (e.d == 11 || e.d == 25)) =
    [13, 41] := by decide +kernel

/-- 2025–2029: a business day is never more than 5 days away (5 is reached when Corpo de Deus
falls on 9 June — Easter on 10 April: 2039, 2050, 2061, 2072 — so Thu–Sun are all closed), and a
non-judicial-holiday day is never more than 48 days away: the fuel `W = 64` is enough for these two
searches in those years. -/
theorem gap_ok : (List.range (D 2030 1 1 - D 2025 1 1)).all (fun i =>
    let d := D 2025 1 1 + i
    pt.biz (next pt.biz d) && d + 5 ≥ next pt.biz d && !(ferias (next (fun z => !ferias z) d)) &&
      d + 48 ≥ next (fun z => !ferias z) d) := by
  -- the range has 1826 = 11 * 166 days
  refine all_range_blocks (n := 11) (k := 166) (by decide) fun j hj => ?_
  match j, hj with
  | 0, _ | 1, _ | 2, _ | 3, _ | 4, _ | 5, _ | 6, _ | 7, _ | 8, _ | 9, _ | 10, _ => decide +kernel

/-! ## The three regimes on the real calendar -/

/-- CC 279 e) reading R2 is not monotone: on 15 Dec 2026, "10 dias" ends Friday 25 Dec (holiday)
and is moved to Monday 28 Dec, while "11 dias" ends on Saturday 26 Dec, which is neither Sunday nor
holiday and stays: the longer period ends two days earlier. Reading R1 is monotone
(`ccEnd_mono`). -/
theorem ccR2_not_mono : ccEndR2 pt (D 2026 12 15) 11 < ccEndR2 pt (D 2026 12 15) 10 ∧
    ofDays (ccEndR2 pt (D 2026 12 15) 10) = ⟨2026, 12, 28⟩ ∧
    ofDays (ccEndR2 pt (D 2026 12 15) 11) = ⟨2026, 12, 26⟩ ∧
    ofDays (ccEnd pt (D 2026 12 15) 10) = ⟨2026, 12, 26⟩ := by decide +kernel

/-- Worst-case divergence for the same nominal "10 dias" over every start day of 2027:
CPA ends 2–8 days after CC; CPC ends 0–49 days after CC; CPC ends between 8 days *before* and
45 days *after* CPA — neither of CPA/CPC dominates. -/
theorem divergence_10 : starts2027.all (fun s =>
    let cc := ccEnd pt s 10; let cpa := cpaEnd pt false s 10; let cpc := cpcEnd pt false s 10
    cc + 2 ≤ cpa && cpa ≤ cc + 8 && cc ≤ cpc && cpc ≤ cc + 49 && cpa ≤ cpc + 8 &&
      cpc ≤ cpa + 45) := by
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
theorem cpc_cliff_2027 :
    ((List.range 12).flatMap fun m => [1, 8, 15, 22].map fun d => D 2027 (m+1) d).all (fun s =>
    toDays (addMonths (ofDays s) 6) + 8 ≤ cpcEnd pt false s 180) := by decide +kernel

/-- Six months are 181 days from 1 January 2027 and 184 from 1 July 2027: 182 to 184 days are "more
than six months" from the first and not from the second. -/
theorem day_vs_month_indeterminate :
    toDays (addMonths ⟨2027, 1, 1⟩ 6) - D 2027 1 1 = 181 ∧
    toDays (addMonths ⟨2027, 7, 1⟩ 6) - D 2027 7 1 = 184 := by decide

end Law.Prazos
