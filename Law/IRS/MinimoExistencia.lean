import Law.Common

/-!
# CIRS art. 70.º — Mínimo de existência (and the parts of arts. 25, 68, 78-B it uses)

## 1. What is formalized (sources, DB `data/dre.sqlite3`)
* `Lei 82-E/2014 [anexo] art. 70` (vigor 2026-01-01): n.º 1 (valor de referência
  `max(12 880 €, 1,5 × 14 × IAS)`), n.º 2 a)–d) (three-zone abatement + caps), n.º 3 (`L`),
  n.º 4 a) (the `2,2 × 14 × IAS` exclusion, one sujeito passivo), n.º 5 c)–e) (meaning of the
  variables).
* `Lei 82-E/2014 [anexo] art. 68 n.º 1` (vigor 2026-11-05): the full column-A table, as the
  progressive tax function `T`.
* `Lei 82-E/2014 [anexo] art. 78-B n.º 1` (vigor 2025-07-01): `Limite despesas gerais` = 250 €.
* `Lei 82-E/2014 [anexo] art. 25 n.º 1 a)` (vigor 2025-01-01): specific deduction `8,54 × IAS`.
* IAS is a parameter (cents); it is not in the DB.

Units. Money is integer cents, but art. 70 divides by 0,122 and 3,6, so we work in the exact
sub-unit `u = 1/S cent` with `S = 439 200 = 3 600 × 122`; gross income is `x : Int` in `u`.
Abatement / taxable income are in `100·u` ("H-units", 1 cent = `H = 43 920 000`), which makes the
factors 2,60 / 1,35 / 3,60 / 2,35 integers. Tax is `rate(milli-%) × H-units`; disposable income
`x·10⁷ − tax` is in the same unit. Nothing is rounded (the statute does not say how).

Ambiguity of the DB text (verbatim, extraction-garbled):
* n.º 2 a) ends "…a soma das deduções específicas com Limite despesas gerais;" followed by a
  stray line "Taxa 1.º escalão" — a fraction `LDG / Taxa` split by extraction. Readings:
  `DE + LDG/Taxa` (as in b)) vs. `DE + LDG` (stray line ignored): `zoneAGarbled`.
* n.º 3 "L = valor de referência - (Limite despesas gerais/Taxa 1.º escalão x 3,60) + (Limite
  1.º escalão/3,60)": `LDG/(Taxa·3,6)` vs `(LDG/Taxa)·3,6`.
* n.º 5 d) "Taxa 1.º escalão … em percentagem": `Taxa = 0,122` vs `Taxa = 12,2`.
  The four readings of (`Taxa`, n.º 3) are `coherent`, `pctDiv`, `fracMul`, `pctMul`.

## 2. FINDINGS
* F1 `jumpL_eq`, `jumpL_zero_iff`: zones b/c meet at `L` iff `3,6·(L − ref) = Lim1 − LDG/Taxa`,
  i.e. exactly the "divide by 3,6" reading of n.º 3 (`coherent_cont_L`, `pctDiv_cont_L`).
  Under the multiply reading `(LDG/Taxa)·3,6`, `L < ref` (`fracMul_zone_b_empty`): zone b is
  empty and the abatement jumps at `ref` (`fracMul_jump_at_ref`: raw jump
  `746·q + 15 250 000·Lim1` H-units = 18 183 € with statutory values); clipped, the whole
  abatement (6 243,73 € at an illustrative IAS of 537,13 €) vanishes one step above `ref` and
  disposable income drops by 761,73 € (`fracMul_cliff_concrete`).
* F2 `garbled_a_jump`: reading n.º 2 a) as `DE + LDG` creates a jump at `ref` of
  `LDG·(1/0,122 − 1)` = 1 799,18 € in the raw (unclipped) zone formulas
  (`garbled_a_jump_statutory`); the n.º 2 d) caps are not part of this statement.
* F3 `taxable_at_L`: under any continuous reading, at gross = `L` taxable income is exactly
  the 1st-bracket limit.
* F4 `netTax_zone_a`, `netTax_zone_b`: under the coherent reading (Taxa = 0,122) with the full
  250 € general-expenses deduction, net tax is 0 on zone a and exactly `3,6 × 12,2 % × (g − ref)`
  on zone b: `ref` is the exact tax-free threshold (`coherent_taxfree_iff`). Under the literal "percentagem" reading
  (12,2) the threshold is *not* `ref`: `pctDiv_taxfree_above_ref` (tax still 0 at
  `ref + 2·LDG` = ref + 500 €). Both Taxa readings are continuous (`pctDiv_cont_L`), so this
  is a purpose argument, not a contradiction: only Taxa = 0,122 makes `ref` the threshold.
* F5 `coherent_L_ge_ref_iff`: the scheme needs `LDG/Taxa ≤ Lim1` (else `L < ref`).
* F6 `taxable_mono`, `taxable_lip`, `taxable_lip_c`: taxable income is monotone in gross income,
  with slope ≤ 3,6 (zone b) and ≤ 2,35 from `L` on.
* F7 `disp_mono`: without n.º 4, disposable income `g − tax` is monotone (no poverty trap from
  n.º 2/3; the 43,92 % zone-b rate is proved only for Taxa = 0,122, D = LDG: `netTax_zone_b`),
  for any deductions à coleta `D`,
  provided `g − DE ≤ 43 090 €` (beyond that 2,35 × 43,1 % > 100 % would be possible in principle).
* F8 n.º 4 a) cliff: `cliff_iff`: for IAS ∈ [475 €, 1 000 €] the abatement is still positive at
  the cutoff `2,2×14×IAS` iff IAS ≤ 519,42 €. `cliff_abat_eq` gives its size
  (`K − 50,12·IAS` €), `cliff_drop`: then disposable income *falls* when crossing the cutoff;
  for IAS = 500 € the abatement lost is 973,81 €, disposable income drops by ≈ 148,02 € (proved
  bracket [148,01 €, 148,02 €)) and stays below its cutoff value for the next 174,55 € of gross
  income (`cliff_500_*`).
  `dispFull_mono`: for IAS ∈ [519,43 €, 1 000 €] the full art. 70 has no poverty trap.
  Caveat: IAS is not in the DB; the published IAS for 2025 (522,50 €) and later years already
  exceeds 519,42 €, so with the current 12 880 € / 8 342 € values the cliff is counterfactual
  (it would bite only with an IAS ≤ 519,42 €, e.g. combining these thresholds with older IAS).
  All of F8 assumes one sujeito passivo, DE = 8,54 × IAS and LDG = 250 € (`pOf`).
* F9 `ref_eq_12880_iff`: `1,5×14×IAS` only overtakes 12 880 € for IAS ≥ 613,34 €.
* Note (not proved, outside this file's scope): art. 68 n.º 2 still says "quando superior a
  8059 €" while the 1st bracket limit is 8 342 € (stale number in the DB text).

## 3. Left out
Family aggregation (n.º 4 a) with >1 sujeito passivo, per-titular split), n.º 4 b), the
"predominantly cat. A / pensions" eligibility test, the alternative specific deductions
(art. 25 n.º 2/4, arts. 27, 53, 54, 31) — the specific deduction is a fixed parameter `de`;
deductions à coleta are one number `D`; IAS values are not in the DB.
-/

namespace Law.IRS.MinimoExistencia

/-- 1 cent = `S` units u. `S = 3600 × 122`. -/
def S : Int := 439200
/-- 1 cent = `H` H-units (abatement, taxable income). -/
def H : Int := 43920000

/-- Parameters of art. 70 for one titular. -/
structure P where
  /-- valor de referência, in u. -/
  rv : Int
  /-- deduções específicas, in u. -/
  de : Int
  /-- Limite despesas gerais, in cents. -/
  ldg : Int
  /-- Limite do 1.º escalão, in cents. -/
  lim1 : Int

/-- A reading of the garbled text: `q` = "LDG / Taxa 1.º escalão" (u) and `L` (u). -/
structure Reading where
  q : P → Int
  L : P → Int

/-- Taxa = 0,122 and `L = ref − LDG/(Taxa·3,6) + Lim1/3,6`.
Source: Lei 82-E/2014 [anexo] art. 70 n.º 3, n.º 5 d) (vigor 2026-01-01) -/
def coherent : Reading :=
  ⟨fun p => 3600000 * p.ldg, fun p => p.rv - 1000000 * p.ldg + 122000 * p.lim1⟩
/-- Taxa = 12,2 ("em percentagem", literal) and division by 3,6. -/
def pctDiv : Reading :=
  ⟨fun p => 36000 * p.ldg, fun p => p.rv - 10000 * p.ldg + 122000 * p.lim1⟩
/-- Taxa = 0,122 and `(LDG/Taxa) × 3,6`. -/
def fracMul : Reading :=
  ⟨fun p => 3600000 * p.ldg, fun p => p.rv - 12960000 * p.ldg + 122000 * p.lim1⟩
/-- Taxa = 12,2 and `(LDG/Taxa) × 3,6`. -/
def pctMul : Reading :=
  ⟨fun p => 36000 * p.ldg, fun p => p.rv - 129600 * p.ldg + 122000 * p.lim1⟩

/-- Zone a formula (H-units): `ref − (DE + LDG/Taxa)`.
Source: Lei 82-E/2014 [anexo] art. 70 n.º 2 a) (vigor 2026-01-01) -/
def zoneA (r : Reading) (p : P) : Int := 100 * (p.rv - p.de - r.q p)
/-- Zone a with the stray "Taxa 1.º escalão" line ignored: `ref − (DE + LDG)`. -/
def zoneAGarbled (p : P) : Int := 100 * (p.rv - p.de - p.ldg * S)
/-- Zone b: `ref − 2,60 × (g − ref) − (DE + LDG/Taxa)`.
Source: Lei 82-E/2014 [anexo] art. 70 n.º 2 b) (vigor 2026-01-01) -/
def zoneB (r : Reading) (p : P) (x : Int) : Int :=
  100 * (p.rv - p.de - r.q p) - 260 * (x - p.rv)
/-- Zone c: `L − Lim1 − 1,35 × (g − L) − DE`.
Source: Lei 82-E/2014 [anexo] art. 70 n.º 2 c) (vigor 2026-01-01) -/
def zoneC (r : Reading) (p : P) (x : Int) : Int :=
  100 * (r.L p - p.lim1 * S - p.de) - 135 * (x - r.L p)

/-- Raw (unclipped) abatement, H-units, gross `x` in u.
Source: Lei 82-E/2014 [anexo] art. 70 n.º 2 a)-c) (vigor 2026-01-01) -/
def raw (r : Reading) (p : P) (x : Int) : Int :=
  if x ≤ p.rv then zoneA r p else if x ≤ r.L p then zoneB r p x else zoneC r p x

/-- Abatement with the caps: "valor mínimo zero e não pode ser superior à diferença entre os
rendimentos brutos e as deduções específicas" (when the two caps conflict, i.e. `g < DE`, which
art. 25 "até à sua concorrência" excludes, we take 0).
Source: Lei 82-E/2014 [anexo] art. 70 n.º 2 d) (vigor 2026-01-01) -/
def abat (r : Reading) (p : P) (x : Int) : Int := max 0 (min (100 * (x - p.de)) (raw r p x))

/-- Rendimento coletável after the abatement (H-units). -/
def taxable (r : Reading) (p : P) (x : Int) : Int := max 0 (100 * (x - p.de)) - abat r p x

/-- Progressive tax of art. 68 n.º 1 column A on `y` H-units, in H-units × milli-percent.
Brackets (cents) 834200, 1258700, 1783800, 2308900, 2939700, 4309000, 4656600, 8663400;
rates 12,20 15,20 20,70 23,60 30,60 34,60 43,10 44,60 48,00 %. Cumulative constants are
checked against the table in `T_cumulative`.
Source: Lei 82-E/2014 [anexo] art. 68 n.º 1 (vigor 2026-11-05) -/
def T (y : Int) : Int :=
  if y ≤ 0 then 0
  else if y ≤ 36638064000000 then 12200 * y
  else if y ≤ 55282104000000 then 446984380800000000 + 15200 * (y - 36638064000000)
  else if y ≤ 78344496000000 then 730373788800000000 + 20700 * (y - 55282104000000)
  else if y ≤ 101406888000000 then 1207765303200000000 + 23600 * (y - 78344496000000)
  else if y ≤ 129111624000000 then 1752037754400000000 + 30600 * (y - 101406888000000)
  else if y ≤ 189251280000000 then 2599802676000000000 + 34600 * (y - 129111624000000)
  else if y ≤ 204517872000000 then 4680634773600000000 + 43100 * (y - 189251280000000)
  else if y ≤ 380496528000000 then 5338624888800000000 + 44600 * (y - 204517872000000)
  else 13187272946400000000 + 48000 * (y - 380496528000000)

/-- The cumulative constants of `T` are the column-A rates times the bracket widths. -/
theorem T_cumulative :
    T (834200 * H) = 12200 * (834200 * H) ∧
    T (1258700 * H) = T (834200 * H) + 15200 * ((1258700 - 834200) * H) ∧
    T (1783800 * H) = T (1258700 * H) + 20700 * ((1783800 - 1258700) * H) ∧
    T (2308900 * H) = T (1783800 * H) + 23600 * ((2308900 - 1783800) * H) ∧
    T (2939700 * H) = T (2308900 * H) + 30600 * ((2939700 - 2308900) * H) ∧
    T (4309000 * H) = T (2939700 * H) + 34600 * ((4309000 - 2939700) * H) ∧
    T (4656600 * H) = T (4309000 * H) + 43100 * ((4656600 - 4309000) * H) ∧
    T (8663400 * H) = T (4656600 * H) + 44600 * ((8663400 - 4656600) * H) := by
  decide

/-- Net tax: `max(0, T(taxable) − D)` with `D` cents of deductions à coleta. -/
def netTax (r : Reading) (p : P) (D x : Int) : Int := max 0 (T (taxable r p x) - D * H * 100000)

/-- Disposable income `g − tax`, in H-units × 10⁵ (1 u ↦ 10⁷). -/
def disp (r : Reading) (p : P) (D x : Int) : Int := x * 10000000 - netTax r p D x

/-! ### n.º 2 d) caps -/

theorem abat_nonneg (r : Reading) (p : P) (x : Int) : 0 ≤ abat r p x := by
  unfold abat; omega

theorem abat_le (r : Reading) (p : P) (x : Int) (h : p.de ≤ x) :
    abat r p x ≤ 100 * (x - p.de) := by
  unfold abat; omega

theorem taxable_nonneg (r : Reading) (p : P) (x : Int) : 0 ≤ taxable r p x := by
  unfold taxable abat; omega

theorem taxable_le_gross (r : Reading) (p : P) (x : Int) :
    taxable r p x ≤ max 0 (100 * (x - p.de)) := by
  have := abat_nonneg r p x; unfold taxable; omega

/-! ### Continuity at the zone boundaries (F1, F2) -/

/-- Zones a and b always meet at `ref` (both use the same `LDG/Taxa`). -/
theorem zoneA_eq_zoneB_at_ref (r : Reading) (p : P) : zoneB r p p.rv = zoneA r p := by
  unfold zoneA zoneB; omega

/-- F2: reading n.º 2 a) as `DE + LDG` makes the abatement drop at `ref` by `LDG·(1/0,122 − 1)`. -/
theorem garbled_a_jump (p : P) :
    zoneAGarbled p - zoneB coherent p p.rv = 100 * 3160800 * p.ldg := by
  unfold zoneAGarbled zoneB coherent S; simp only; omega

/-- With LDG = 250 €: the jump is 1 799,18 € (in cents, between 179 918 and 179 919). -/
theorem garbled_a_jump_statutory (p : P) (h : p.ldg = 25000) :
    179918 * H ≤ zoneAGarbled p - zoneB coherent p p.rv ∧
    zoneAGarbled p - zoneB coherent p p.rv < 179919 * H := by
  rw [garbled_a_jump]; unfold H; omega

/-- Jump of the abatement formulas at `L` (zone b value minus zone c value). -/
def jumpL (r : Reading) (p : P) : Int := zoneB r p (r.L p) - zoneC r p (r.L p)

theorem jumpL_eq (r : Reading) (p : P) :
    jumpL r p = 360 * (p.rv - r.L p) - 100 * r.q p + 100 * p.lim1 * S := by
  unfold jumpL zoneB zoneC S; omega

/-- F1: continuity at `L` ⇔ `3,6 (L − ref) = Lim1 − LDG/Taxa`. -/
theorem jumpL_zero_iff (r : Reading) (p : P) :
    jumpL r p = 0 ↔ 36 * r.L p = 36 * p.rv + 10 * p.lim1 * S - 10 * r.q p := by
  rw [jumpL_eq]; unfold S; omega

theorem coherent_cont_L (p : P) : jumpL coherent p = 0 := by
  rw [jumpL_zero_iff]; unfold coherent S; simp only; omega

theorem pctDiv_cont_L (p : P) : jumpL pctDiv p = 0 := by
  rw [jumpL_zero_iff]; unfold pctDiv S; simp only; omega

/-- The multiply readings are discontinuous at `L` whenever LDG ≠ 0. -/
theorem fracMul_jumpL (p : P) : jumpL fracMul p = 4305600000 * p.ldg := by
  rw [jumpL_eq]; unfold fracMul S; simp only; omega

theorem pctMul_jumpL (p : P) : jumpL pctMul p = 43056000 * p.ldg := by
  rw [jumpL_eq]; unfold pctMul S; simp only; omega

/-- F1: under `(LDG/Taxa)·3,6`, `L < ref` as soon as LDG > 78,5 € (zone b is empty). -/
theorem fracMul_zone_b_empty (p : P) (h : 122000 * p.lim1 < 12960000 * p.ldg) :
    fracMul.L p < p.rv := by
  unfold fracMul; simp only; omega

/-- F1: then zones a and c meet at `ref` with a raw jump `746·q + 15 250 000·Lim1`. -/
theorem fracMul_jump_at_ref (p : P) :
    zoneA fracMul p - zoneC fracMul p p.rv = 746 * fracMul.q p + 15250000 * p.lim1 := by
  unfold zoneA zoneC fracMul S; simp only; omega

/-- F5: under the coherent reading `ref ≤ L` iff `LDG/0,122 ≤ Lim1`. -/
theorem coherent_L_ge_ref_iff (p : P) :
    p.rv ≤ coherent.L p ↔ coherent.q p ≤ p.lim1 * S := by
  unfold coherent S; simp only; omega

/-! ### Taxable income under a continuous reading (F3, F6) -/

section Continuous
variable (r : Reading) (p : P)
  (hc : 36 * r.L p = 36 * p.rv + 10 * p.lim1 * S - 10 * r.q p)
  (hq : r.q p ≤ p.lim1 * S)

include hc hq in
/-- F3: at gross income `L`, taxable income is exactly the 1st-bracket limit. -/
theorem taxable_at_L (hL : p.de ≤ r.L p - p.lim1 * S) (hlim : 0 ≤ p.lim1) :
    taxable r p (r.L p) = 100 * p.lim1 * S := by
  unfold taxable abat raw zoneA zoneB zoneC S at *
  repeat' split
  all_goals omega

include hc hq in
/-- F6: taxable income is monotone in gross income (no hypotheses on the parameters beyond
continuity and `LDG/Taxa ≤ Lim1`). -/
theorem taxable_mono (x1 x2 : Int) (h : x1 ≤ x2) : taxable r p x1 ≤ taxable r p x2 := by
  unfold taxable abat raw zoneA zoneB zoneC S at *
  repeat' split
  all_goals omega

include hc hq in
/-- F6: taxable income grows at most 3,6 times as fast as gross income. -/
theorem taxable_lip (x1 x2 : Int) (h : x1 ≤ x2) :
    taxable r p x2 - taxable r p x1 ≤ 360 * (x2 - x1) := by
  unfold taxable abat raw zoneA zoneB zoneC S at *
  repeat' split
  all_goals omega

include hc hq in
/-- F6: from `L` on, at most 2,35 times as fast. -/
theorem taxable_lip_c (x1 x2 : Int) (h0 : r.L p ≤ x1) (h : x1 ≤ x2) :
    taxable r p x2 - taxable r p x1 ≤ 235 * (x2 - x1) := by
  unfold taxable abat raw zoneA zoneB zoneC S at *
  grind (splits := 200)

include hc hq in
/-- Up to `L` taxable income stays in the 1st bracket. -/
theorem taxable_le_lim1 (hL : p.de ≤ r.L p - p.lim1 * S) (hlim : 0 ≤ p.lim1)
    (x : Int) (hx : x ≤ r.L p) : taxable r p x ≤ 100 * p.lim1 * S := by
  have := taxable_mono r p hc hq x (r.L p) hx
  rw [taxable_at_L r p hc hq hL hlim] at this; exact this

end Continuous

theorem coherent_hc (p : P) :
    36 * coherent.L p = 36 * p.rv + 10 * p.lim1 * S - 10 * coherent.q p :=
  (jumpL_zero_iff coherent p).1 (coherent_cont_L p)

theorem pctDiv_hc (p : P) :
    36 * pctDiv.L p = 36 * p.rv + 10 * p.lim1 * S - 10 * pctDiv.q p :=
  (jumpL_zero_iff pctDiv p).1 (pctDiv_cont_L p)

/-! ### The progressive table -/

theorem T_mono (y1 y2 : Int) (h : y1 ≤ y2) : T y1 ≤ T y2 := by
  unfold T; grind (splits := 200)

theorem T_first (y : Int) (h0 : 0 ≤ y) (h : y ≤ 834200 * H) : T y = 12200 * y := by
  unfold T H at *; grind (splits := 200)

theorem T_second (y : Int) (h0 : 834200 * H ≤ y) (h : y ≤ 1258700 * H) :
    T y = 446984380800000000 + 15200 * (y - 834200 * H) := by
  unfold T H at *; grind (splits := 200)

/-- Up to 43 090 € the marginal rate is at most 34,6 %. -/
theorem T_lip_346 (y1 y2 : Int) (h : y1 ≤ y2) (hb : y2 ≤ 4309000 * H) :
    T y2 - T y1 ≤ 34600 * (y2 - y1) := by
  unfold T H at *; grind (splits := 200)

/-- The marginal rate never exceeds 48 %. -/
theorem T_lip_48 (y1 y2 : Int) (h : y1 ≤ y2) : T y2 - T y1 ≤ 48000 * (y2 - y1) := by
  unfold T; grind (splits := 200)

/-! ### Net tax on zones a and b: `ref` is the tax-free threshold iff Taxa = 0,122 (F4) -/

section Coherent
variable (p : P) (hlim : p.lim1 = 834200) (hl0 : 0 ≤ p.ldg) (hl1 : p.ldg ≤ 101772)
  (hL : p.de ≤ coherent.L p - p.lim1 * S)

include hlim hl0 hl1 in
theorem coherent_hq : coherent.q p ≤ p.lim1 * S := by
  unfold coherent S at *; simp only at *; omega

include hlim hl0 hl1 hL in
/-- F4: zone a, with the full LDG deducted à coleta: no tax at all. -/
theorem netTax_zone_a (x : Int) (hx : x ≤ p.rv) : netTax coherent p p.ldg x = 0 := by
  have hq := coherent_hq p hlim hl0 hl1
  have hle := taxable_le_lim1 coherent p (coherent_hc p) hq hL (by omega) x
    (by unfold coherent S at *; simp only at *; omega)
  have hn := taxable_nonneg coherent p x
  unfold netTax
  rw [T_first _ hn (by unfold H S at *; omega)]
  unfold taxable abat raw zoneA zoneB zoneC coherent H S at *
  simp only at *
  repeat' split
  all_goals omega

include hlim hl0 hl1 hL in
/-- F4: zone b: net tax is exactly `3,6 × 12,2 % = 43,92 %` of `(g − ref)`. -/
theorem netTax_zone_b (x : Int) (hx0 : p.rv ≤ x) (hx : x ≤ coherent.L p) :
    netTax coherent p p.ldg x = 4392000 * (x - p.rv) := by
  have hq := coherent_hq p hlim hl0 hl1
  have hle := taxable_le_lim1 coherent p (coherent_hc p) hq hL (by omega) x hx
  have hn := taxable_nonneg coherent p x
  unfold netTax
  rw [T_first _ hn (by unfold H S at *; omega)]
  unfold taxable abat raw zoneA zoneB zoneC coherent H S at *
  simp only at *
  repeat' split
  all_goals omega

include hlim hl0 hl1 hL in
/-- F4: below `L`, no tax ⇔ gross income ≤ valor de referência. -/
theorem coherent_taxfree_iff (x : Int) (hx : x ≤ coherent.L p) :
    netTax coherent p p.ldg x = 0 ↔ x ≤ p.rv := by
  constructor
  · intro h0
    apply Classical.byContradiction; intro hn
    rw [netTax_zone_b p hlim hl0 hl1 hL x (by omega) hx] at h0; omega
  · exact netTax_zone_a p hlim hl0 hl1 hL x

end Coherent

/-- F4: under the literal "percentagem" reading (Taxa = 12,2) a taxpayer earning
`ref + 2·LDG` (ref + 500 €) still pays no tax: `ref` is not the threshold. -/
theorem pctDiv_taxfree_above_ref (p : P) (hlim : p.lim1 = 834200) (hl0 : 1 ≤ p.ldg)
    (hl1 : p.ldg ≤ 101772) (hL : p.de ≤ pctDiv.L p - p.lim1 * S) :
    p.rv < p.rv + 2 * p.ldg * S ∧ netTax pctDiv p p.ldg (p.rv + 2 * p.ldg * S) = 0 := by
  have hq : pctDiv.q p ≤ p.lim1 * S := by unfold pctDiv S at *; simp only at *; omega
  have hle := taxable_le_lim1 pctDiv p (pctDiv_hc p) hq hL (by omega) (p.rv + 2 * p.ldg * S)
    (by unfold pctDiv S at *; simp only at *; omega)
  have hn := taxable_nonneg pctDiv p (p.rv + 2 * p.ldg * S)
  refine ⟨by unfold S; omega, ?_⟩
  unfold netTax
  rw [T_first _ hn (by unfold H S at *; omega)]
  unfold taxable abat raw zoneA zoneB zoneC pctDiv H S at *
  simp only at *
  repeat' split
  all_goals omega

/-! ### No poverty trap from n.º 2/3 (F7) -/

theorem disp_le_of_T (r : Reading) (p : P) (D x1 x2 : Int)
    (hT : T (taxable r p x1) ≤ T (taxable r p x2))
    (h : T (taxable r p x2) - T (taxable r p x1) ≤ 10000000 * (x2 - x1)) :
    disp r p D x1 ≤ disp r p D x2 := by
  unfold disp netTax; omega

/-- F7: under a continuous reading, with the statutory 1st bracket, disposable income
`g − max(0, T(taxable) − D)` is non-decreasing in gross income `g` (as long as
`g − DE ≤ 43 090 €`, i.e. taxable income stays below the 43,1 % bracket), for any `D`. -/
theorem disp_mono (r : Reading) (p : P)
    (hc : 36 * r.L p = 36 * p.rv + 10 * p.lim1 * S - 10 * r.q p)
    (hq : r.q p ≤ p.lim1 * S) (hlim : p.lim1 = 834200)
    (hL : p.de ≤ r.L p - p.lim1 * S) (D x1 x2 : Int) (h : x1 ≤ x2)
    (hb : x2 ≤ p.de + 4309000 * S) : disp r p D x1 ≤ disp r p D x2 := by
  -- piece 1: both ≤ L, 1st bracket, slope ≤ 3,6 × 12,2 %
  have piece1 : ∀ a b, a ≤ b → b ≤ r.L p → disp r p D a ≤ disp r p D b := by
    intro a b hab hb'
    have m := taxable_mono r p hc hq a b hab
    have l := taxable_lip r p hc hq a b hab
    have n := taxable_nonneg r p a
    have u := taxable_le_lim1 r p hc hq hL (by omega) b hb'
    apply disp_le_of_T
    · exact T_mono _ _ m
    · rw [T_first _ n (by unfold H S at *; omega), T_first _ (by omega) (by unfold H S at *; omega)]
      omega
  -- piece 2: both ≥ L, slope ≤ 2,35 × 34,6 %
  have piece2 : ∀ a b, r.L p ≤ a → a ≤ b → b ≤ p.de + 4309000 * S →
      disp r p D a ≤ disp r p D b := by
    intro a b ha hab hb'
    have m := taxable_mono r p hc hq a b hab
    have l := taxable_lip_c r p hc hq a b ha hab
    have g := taxable_le_gross r p b
    apply disp_le_of_T
    · exact T_mono _ _ m
    · have := T_lip_346 _ _ m (by unfold H S at *; omega)
      omega
  by_cases h1 : x2 ≤ r.L p
  · exact piece1 x1 x2 h h1
  · by_cases h2 : r.L p ≤ x1
    · exact piece2 x1 x2 h2 h hb
    · exact Int.le_trans (piece1 x1 (r.L p) (by omega) (Int.le_refl _))
        (piece2 (r.L p) x2 (Int.le_refl _) (by omega) hb)

/-! ### The statutory instance as a function of IAS, and the n.º 4 a) cliff (F8, F9) -/

/-- Statutory parameters for one dependent-work titular, IAS in cents:
* `rv` — Source: Lei 82-E/2014 [anexo] art. 70 n.º 1 (vigor 2026-01-01): max(12 880 €, 1,5×14×IAS)
* `de` — Source: Lei 82-E/2014 [anexo] art. 25 n.º 1 a) (vigor 2025-01-01): 8,54 × IAS
  (`8,54 × S = 3 750 768`)
* `ldg` — Source: Lei 82-E/2014 [anexo] art. 78-B n.º 1 (vigor 2025-07-01): 250 €
* `lim1` — Source: Lei 82-E/2014 [anexo] art. 68 n.º 1 (vigor 2026-11-05): 8 342 € -/
def pOf (ias : Int) : P := ⟨max 1288000 (21 * ias) * 439200, 3750768 * ias, 25000, 834200⟩

/-- n.º 4 a) cutoff for one sujeito passivo, in u: `2,2 × 14 × IAS` (`30,8 × S = 13 527 360`).
Source: Lei 82-E/2014 [anexo] art. 70 n.º 4 a) (vigor 2026-01-01) -/
def cutoff (ias : Int) : Int := 13527360 * ias

/-- Abatement including the n.º 4 a) exclusion ("superior a" the cutoff ⇒ no abatement). -/
def abatFull (ias x : Int) : Int := if cutoff ias < x then 0 else abat coherent (pOf ias) x
def taxableFull (ias x : Int) : Int := max 0 (100 * (x - (pOf ias).de)) - abatFull ias x
def netTaxFull (ias D x : Int) : Int := max 0 (T (taxableFull ias x) - D * H * 100000)
def dispFull (ias D x : Int) : Int := x * 10000000 - netTaxFull ias D x

/-- F9: `1,5 × 14 × IAS` only overtakes 12 880 € when IAS ≥ 613,34 €. -/
theorem ref_eq_12880_iff (ias : Int) : (pOf ias).rv = 1288000 * S ↔ ias ≤ 61333 := by
  unfold pOf S; simp only; omega

/-- For IAS ∈ [475 €, 1 000 €] the statutory parameters satisfy the coherence hypotheses
(`LDG/Taxa ≤ Lim1`, abatement still ≥ 0 at `L`). -/
theorem pOf_hyps (ias : Int) (h0 : 47500 ≤ ias) (h1 : ias ≤ 100000) :
    coherent.q (pOf ias) ≤ (pOf ias).lim1 * S ∧
    (pOf ias).de ≤ coherent.L (pOf ias) - (pOf ias).lim1 * S := by
  unfold pOf coherent S; simp only; omega

/-- F8: the abatement is still positive at the n.º 4 a) cutoff iff IAS ≤ 519,42 €. -/
theorem cliff_iff (ias : Int) (h0 : 47500 ≤ ias) (h1 : ias ≤ 100000) :
    0 < abat coherent (pOf ias) (cutoff ias) ↔ ias ≤ 51942 := by
  unfold abat raw zoneA zoneB zoneC coherent pOf cutoff S; simp only
  grind (splits := 200)

/-- F8: size of the abatement lost at the cutoff: `114 340 506 000 000 − 2 201 270 400·IAS`
H-units, i.e. `(2,35·L − 8 342) − 50,12·IAS` €. -/
theorem cliff_abat_eq (ias : Int) (h0 : 47500 ≤ ias) (h1 : ias ≤ 51942) :
    abat coherent (pOf ias) (cutoff ias) = 114340506000000 - 2201270400 * ias := by
  unfold abat raw zoneA zoneB zoneC coherent pOf cutoff S; simp only
  grind (splits := 200)

theorem taxableFull_cut (ias : Int) (h0 : 47500 ≤ ias) (h1 : ias ≤ 51942) :
    taxableFull ias (cutoff ias) = 100 * (9776592 * ias) - (114340506000000 - 2201270400 * ias) := by
  have := cliff_abat_eq ias h0 h1
  unfold taxableFull abatFull
  rw [if_neg (by omega), this]
  unfold pOf cutoff; simp only; omega

theorem taxableFull_above (ias x : Int) (h : cutoff ias < x) (h0 : 0 ≤ ias) :
    taxableFull ias x = 100 * (x - 3750768 * ias) := by
  unfold taxableFull abatFull
  rw [if_pos h]
  unfold pOf cutoff at *; simp only; omega

/-- F8: whenever IAS ∈ [475 €, 519,42 €], earning one unit (1/439 200 cent) above the cutoff
*lowers* disposable income, for any deductions à coleta up to 250 €. -/
theorem cliff_drop (ias D : Int) (h0 : 47500 ≤ ias) (h1 : ias ≤ 51942)
    (hD0 : 0 ≤ D) (hD1 : D ≤ 25000) :
    dispFull ias D (cutoff ias + 1) < dispFull ias D (cutoff ias) := by
  have e1 := taxableFull_cut ias h0 h1
  have e2 := taxableFull_above ias (cutoff ias + 1) (by omega) (by omega)
  unfold dispFull netTaxFull
  rw [e1, e2,
    T_second (100 * (9776592 * ias) - (114340506000000 - 2201270400 * ias))
      (by unfold H; omega) (by unfold H; omega),
    T_second (100 * (cutoff ias + 1 - 3750768 * ias))
      (by unfold cutoff H; omega) (by unfold cutoff H; omega)]
  unfold cutoff H; omega

/-- F8 with IAS = 500 €: abatement lost 973,81 €; disposable income drops by ≈ 148,02 € and is
still below its cutoff value 174,55 € later (but not 174,56 € later). -/
theorem cliff_500_abat :
    9738128 * H / 100 ≤ abat coherent (pOf 50000) (cutoff 50000) ∧
    abat coherent (pOf 50000) (cutoff 50000) < 9738129 * H / 100 := by
  rw [cliff_abat_eq 50000 (by decide) (by decide)]; decide

theorem cliff_500_drop :
    dispFull 50000 25000 (cutoff 50000) - dispFull 50000 25000 (cutoff 50000 + 1)
      ≥ 14801 * H * 100000 ∧
    dispFull 50000 25000 (cutoff 50000) - dispFull 50000 25000 (cutoff 50000 + 1)
      < 14802 * H * 100000 := by
  decide

theorem cliff_500_width :
    dispFull 50000 25000 (cutoff 50000 + 17455 * S) < dispFull 50000 25000 (cutoff 50000) ∧
    dispFull 50000 25000 (cutoff 50000) ≤ dispFull 50000 25000 (cutoff 50000 + 17456 * S) := by
  decide

/-- Above the cutoff (plain IRS, marginal rate ≤ 48 %) disposable income is monotone. -/
theorem dispFull_mono_plain (ias D x1 x2 : Int) (h : x1 ≤ x2)
    (e1 : taxableFull ias x1 = max 0 (100 * (x1 - 3750768 * ias)))
    (e2 : taxableFull ias x2 = max 0 (100 * (x2 - 3750768 * ias))) :
    dispFull ias D x1 ≤ dispFull ias D x2 := by
  have m := T_mono (taxableFull ias x1) (taxableFull ias x2) (by omega)
  have l := T_lip_48 (taxableFull ias x1) (taxableFull ias x2) (by omega)
  unfold dispFull netTaxFull; omega

/-- F8: for IAS ∈ [519,43 €, 1 000 €] no abatement is left at the cutoff. -/
theorem abat_cutoff_eq_zero (ias : Int) (h0 : 51943 ≤ ias) (h1 : ias ≤ 100000) :
    abat coherent (pOf ias) (cutoff ias) = 0 := by
  have hn : ¬ 0 < abat coherent (pOf ias) (cutoff ias) := fun hp => by
    have := (cliff_iff ias (by omega) h1).1 hp
    omega
  have := abat_nonneg coherent (pOf ias) (cutoff ias)
  omega

/-- F8: for IAS ∈ [519,43 €, 1 000 €] the complete art. 70 (n.º 2–4 a)) never makes disposable
income fall when gross income rises (for any deductions à coleta `D`). -/
theorem dispFull_mono (ias D x1 x2 : Int) (h0 : 51943 ≤ ias) (h1 : ias ≤ 100000)
    (h : x1 ≤ x2) : dispFull ias D x1 ≤ dispFull ias D x2 := by
  obtain ⟨hq, hL⟩ := pOf_hyps ias (by omega) h1
  have hc := coherent_hc (pOf ias)
  have hlim : (pOf ias).lim1 = 834200 := rfl
  have hde : (pOf ias).de = 3750768 * ias := rfl
  -- below the cutoff the full model is the n.º 2/3 model
  have below : ∀ x, x ≤ cutoff ias → dispFull ias D x = disp coherent (pOf ias) D x := by
    intro x hx
    unfold dispFull netTaxFull taxableFull abatFull disp netTax taxable
    rw [if_neg (by omega)]
  have noCliff := abat_cutoff_eq_zero ias h0 h1
  have plainE : ∀ x, cutoff ias ≤ x →
      taxableFull ias x = max 0 (100 * (x - 3750768 * ias)) := by
    intro x hx
    unfold taxableFull abatFull
    by_cases hlt : cutoff ias < x
    · rw [if_pos hlt, hde]; omega
    · rw [if_neg hlt, hde, show x = cutoff ias by omega, noCliff]; omega
  have lowPart : ∀ a b, a ≤ b → b ≤ cutoff ias → dispFull ias D a ≤ dispFull ias D b := by
    intro a b hab hb
    rw [below a (by omega), below b hb]
    exact disp_mono coherent (pOf ias) hc hq hlim hL D a b hab
      (by rw [hde]; unfold cutoff S at *; omega)
  by_cases h2 : x2 ≤ cutoff ias
  · exact lowPart x1 x2 h h2
  · by_cases h3 : cutoff ias ≤ x1
    · exact dispFull_mono_plain ias D x1 x2 h (plainE x1 h3) (plainE x2 (by omega))
    · exact Int.le_trans (lowPart x1 (cutoff ias) (by omega) (Int.le_refl _))
        (dispFull_mono_plain ias D (cutoff ias) x2 (by omega)
          (plainE _ (Int.le_refl _)) (plainE x2 (by omega)))

/-! ### The multiply reading of n.º 3 creates a cliff at `ref` (F1, concrete) -/

/-- F1 (illustrative IAS = 537,13 €): under `(LDG/Taxa)·3,6`, the whole 6 243,73 € abatement
vanishes one unit above `ref`, and disposable income drops by 761,73 €. -/
theorem fracMul_cliff_concrete :
    624372 * H ≤ abat fracMul (pOf 53713) (pOf 53713).rv ∧
    abat fracMul (pOf 53713) ((pOf 53713).rv + 1) = 0 ∧
    disp fracMul (pOf 53713) 25000 (pOf 53713).rv
      - disp fracMul (pOf 53713) 25000 ((pOf 53713).rv + 1) ≥ 76172 * H * 100000 := by
  decide

end Law.IRS.MinimoExistencia
