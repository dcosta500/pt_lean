import Law.Common

/-!
# Portaria 57/2015 [anexo], batch 014: redistributive payment (art. 34-B)

## Articles formalized
* Art. 34-B (montante de pagamento do regime de pagamento redistributivo), n.ºs 1 to 7.

## Modelling choices and readings
* Percentages of n.ºs 1, 4 and 6 have up to 8 decimal places, finer than `Law.Common.Rate` (milli-percent). They are
  kept exactly as naturals in units of 10^-8 percent (`PctE8`): 3,960 093 26 % = 396 009 326.
* The national ceiling of annex II of Reg. (UE) 1307/2013 is not in this act: it is a parameter (`Cents`). The financial
  ceiling is returned scaled (cents × 10^-10, i.e. `anexoII * pct`), since the text prescribes no rounding.
* Year selection: n.º 4 (2021) and n.º 6 (2022) are specific rules for those years and displace n.º 1 c) ("para os
  anos seguintes"), which therefore covers 2019, 2020 and 2023 onwards. Before 2017 the article sets no ceiling (`none`).
* Payment: n.ºs 5 and 7 (per hectare, 2021 and 2022) displace n.º 2 (per activated right) in those years; n.º 2 applies
  in every other year. n.º 2 names no year range; it is applied to every year other than 2021/2022.
* Areas are counted in ares (0,01 ha) so that 120 euros/ha is an exact 120 cents per are; the DB text gives no rounding
  of areas. "Valor unitário indicativo" is used as the operative unit value.
* n.º 3: the "redução linear" is modelled as the same fraction `ceiling / totalRPB` taken from every RPB right; the
  reduction of a right of value v is `v * ceiling / totalRPB` (kept as numerator `v * ceiling`). Theorem
  `reducao_linear_soma` shows the reductions add up exactly to the ceiling to be financed.

## Findings
None. Notes: the per-farmer payment cap rises from 250 euros (n.º 2) to 600 euros (2021) and 1 200 euros (2022)
(`pagamento_max_*`); the n.º 1 percentage falls from 2017 to 2019 (`pct_decrescente_2017_2019`) and then rises
sharply in 2021 and 2022 (`pct_2021_2022_superiores`). These are policy choices, not defects.

## Left out
* The annex II amounts and the RPB right values themselves (other instruments).
-/

namespace Law.Acts.Portaria_57_2015.P014

open Law

/-- Percentage in units of 10^-8 percent (1 % = 100 000 000). -/
abbrev PctE8 := Nat

/-- Source: Portaria 57/2015 [anexo] art. 34-B n.º 1, n.º 4, n.º 6 (vigor 2022-02-03). Ceiling percentage of the redistributive payment per claim year, applied to annex II of Reg. (UE) 1307/2013. -/
def ceilingPct (year : Nat) : Option PctE8 :=
  if year = 2021 then some 812000000          -- n.º 4: 8,12 %
  else if year = 2022 then some 1139267834    -- n.º 6: 11,39267834 %
  else if year = 2017 then some 396009326     -- n.º 1 a): 3,960 093 26 %
  else if year = 2018 then some 390211036     -- n.º 1 b): 3,902 110 36 %
  else if year ≥ 2019 then some 384580090     -- n.º 1 c): 3,845 800 90 %
  else none

/-- Source: Portaria 57/2015 [anexo] art. 34-B n.º 1, n.º 4, n.º 6 (vigor 2022-02-03). Annual financial ceiling, scaled: cents × 10^-10 (annex II amount times the percentage). -/
def ceilingScaled (year : Nat) (anexoII : Cents) : Option Int :=
  (ceilingPct year).map fun p => anexoII * (p : Int)

/-- Source: Portaria 57/2015 [anexo] art. 34-B n.º 2 (vigor 2022-02-03). Unit value per activated right: 50 euros. -/
def valorPorDireito : Cents := 5000

/-- Source: Portaria 57/2015 [anexo] art. 34-B n.º 2 (vigor 2022-02-03). Maximum of five rights per farmer. -/
def maxDireitos : Nat := 5

/-- Source: Portaria 57/2015 [anexo] art. 34-B n.º 5, n.º 7 (vigor 2022-02-03). 120 euros per hectare = 120 cents per are. -/
def valorPorAre : Cents := 120

/-- Source: Portaria 57/2015 [anexo] art. 34-B n.º 5, n.º 7 (vigor 2022-02-03). Eligible hectares counted per holding, in ares: first 5 ha (2021), first 10 ha (2022). -/
def maxAres (year : Nat) : Nat :=
  if year = 2021 then 500 else if year = 2022 then 1000 else 0

/-- Source: Portaria 57/2015 [anexo] art. 34-B n.º 2, n.º 5, n.º 7 (vigor 2022-02-03). Annual redistributive payment of one farmer/holding: per hectare in 2021 and 2022, otherwise per activated right (max 5). -/
def pagamento (year : Nat) (direitosAtivados : Nat) (aresElegiveis : Nat) : Cents :=
  if year = 2021 ∨ year = 2022 then
    valorPorAre * (min aresElegiveis (maxAres year) : Nat)
  else
    valorPorDireito * (min direitosAtivados maxDireitos : Nat)

/-- Source: Portaria 57/2015 [anexo] art. 34-B n.º 3 (vigor 2022-02-03). Linear reduction of an RPB right of value `v`, as numerator over `totalRPB`: `v * ceiling`. -/
def reducaoNumerador (ceiling : Int) (v : Cents) : Int := v * ceiling

/-- Sum of a list of integers. -/
def soma : List Int → Int
  | [] => 0
  | x :: xs => x + soma xs

/-- n.º 3: when every RPB right is reduced by the same fraction `ceiling / soma rights`, the reductions add up to the
ceiling (numerators sum to `ceiling * soma rights`). -/
theorem reducao_linear_soma (ceiling : Int) (rights : List Int) :
    soma (rights.map (reducaoNumerador ceiling)) = ceiling * soma rights := by
  induction rights with
  | nil => simp [soma]
  | cons x xs ih =>
    simp only [List.map, soma, ih, reducaoNumerador]
    rw [Int.mul_add, Int.mul_comm x ceiling]

/-- n.º 2: at most 250 euros per farmer outside 2021/2022. -/
theorem pagamento_max_direitos (y d a : Nat) (h : y ≠ 2021 ∧ y ≠ 2022) :
    pagamento y d a ≤ 25000 := by
  unfold pagamento valorPorDireito maxDireitos
  have hm : min d 5 ≤ 5 := Nat.min_le_right _ _
  simp only [h.1, h.2, or_self, if_false]
  generalize min d 5 = m at *
  unfold Cents at *
  omega

/-- n.º 5: at most 600 euros per holding in 2021. -/
theorem pagamento_max_2021 (d a : Nat) : pagamento 2021 d a ≤ 60000 := by
  have hm : min a 500 ≤ 500 := Nat.min_le_right _ _
  have e : pagamento 2021 d a = 120 * ((min a 500 : Nat) : Int) := by
    simp [pagamento, valorPorAre, maxAres]
  rw [e]
  generalize min a 500 = m at *
  unfold Cents at *
  omega

/-- n.º 7: at most 1 200 euros per holding in 2022 (twice the 2021 cap). -/
theorem pagamento_max_2022 (d a : Nat) : pagamento 2022 d a ≤ 120000 := by
  have hm : min a 1000 ≤ 1000 := Nat.min_le_right _ _
  have e : pagamento 2022 d a = 120 * ((min a 1000 : Nat) : Int) := by
    simp [pagamento, valorPorAre, maxAres]
  rw [e]
  generalize min a 1000 = m at *
  unfold Cents at *
  omega

/-- In 2021 and 2022 the number of activated rights is irrelevant; only area counts. -/
theorem pagamento_2022_independente_direitos (d d' a : Nat) :
    pagamento 2022 d a = pagamento 2022 d' a := by
  simp [pagamento]

/-- The payment is monotone in the eligible area (all years). -/
theorem pagamento_monotono_area (y d a a' : Nat) (h : a ≤ a') :
    pagamento y d a ≤ pagamento y d a' := by
  unfold pagamento valorPorAre valorPorDireito
  generalize maxAres y = k
  have hm : min a k ≤ min a' k := by omega
  split
  · generalize min a k = m at *
    generalize min a' k = m' at *
    unfold Cents at *
    omega
  · exact Int.le_refl _

/-- n.º 1: the percentage falls from 2017 to 2018 to 2019. -/
theorem pct_decrescente_2017_2019 :
    ceilingPct 2017 = some 396009326 ∧ ceilingPct 2018 = some 390211036 ∧
    ceilingPct 2019 = some 384580090 ∧ 384580090 < 390211036 ∧ 390211036 < 396009326 := by
  decide

/-- n.ºs 4 and 6 displace n.º 1 c) in 2021 and 2022; n.º 1 c) resumes from 2023. -/
theorem pct_2021_2022_superiores :
    ceilingPct 2020 = some 384580090 ∧ ceilingPct 2021 = some 812000000 ∧
    ceilingPct 2022 = some 1139267834 ∧ ceilingPct 2023 = some 384580090 := by
  decide

/-- n.º 1 c) covers every year from 2023 on. -/
theorem pct_apos_2022 (y : Nat) (h : y ≥ 2023) : ceilingPct y = some 384580090 := by
  unfold ceilingPct
  have h1 : y ≠ 2021 := by omega
  have h2 : y ≠ 2022 := by omega
  have h3 : y ≠ 2017 := by omega
  have h4 : y ≠ 2018 := by omega
  simp [h1, h2, h3, h4]
  omega

end Law.Acts.Portaria_57_2015.P014
