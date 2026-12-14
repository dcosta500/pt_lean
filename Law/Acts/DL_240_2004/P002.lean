import Law.Common

/-!
# DL 240/2004, Anexo I, arts. 6 to 8 (UGS tariff adjustment instalment)

Formalized: art. 6 (monthly "parcela de acerto" of the UGS tariff).

Modelling choices and readings:
* Amounts are cents (`Law.Cents` is an abbreviation of `Int`; signatures use `Int` so that `omega` works). The statute does not say how to round the division by 12, so `monthlyAdjustmentTwelfths`
  keeps the exact value (twelve times the monthly amount, i.e. the annual sum) and `monthlyAdjustmentFloor`
  gives the floor division for convenience; no rounding rule is asserted.
* Art. 6 n.º 2 b): AF counts "a partir do início do 11.º ano após a cessação antecipada do CAE"; before that
  it is taken as zero (`afApplies = false`). The 11th year is an input, not computed.
* Art. 6 n.º 2 c): A_i enters with either sign, AC and AF only when positive.
* Art. 6 n.º 3 (cessation date not at the start of a civil year, "ajustada em conformidade") is left open:
  the statute gives no adjustment rule.

Triaged (no decidable content in the DB text): art. 7 and art. 8, whose operative formulas are
"(ver fórmula no documento original)"; the variable glosses alone do not determine the formulas.

Findings: none.
-/

namespace Law.Acts.DL_240_2004.P002

open Law

/-- Positive part (on `Int`; amounts are `Law.Cents` = `Int`, and `Int` is written so that `omega` sees the literals): the value if positive, otherwise zero ("apenas quando seja positivo"). -/
def positivePart (x : Int) : Int := if 0 < x then x else 0

/-- Source: DL 240/2004 [anexo] art. 6 n.º 2 a) (vigor 1900-01-01). AC counts only when positive. -/
def acContribution (ac : Int) : Int := positivePart ac

/-- Source: DL 240/2004 [anexo] art. 6 n.º 2 b) (vigor 1900-01-01). AF counts only when positive and only from
the start of the 11th year after early termination of the CAE (`afApplies`). -/
def afContribution (afApplies : Bool) (af : Int) : Int :=
  if afApplies then positivePart af else 0

/-- Source: DL 240/2004 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Annual sum AC + AF + A whose twelfth is the
monthly adjustment instalment; A (annual adjustments, n.º 2 c)) enters with its sign. -/
def annualAdjustmentSum (ac af a : Int) (afApplies : Bool) : Int :=
  acContribution ac + afContribution afApplies af + a

/-- Source: DL 240/2004 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Exact monthly instalment, expressed in
twelfths of a cent (the sum `(AC+AF+A)` itself, i.e. 12 times the monthly value). -/
def monthlyAdjustmentTwelfths (ac af a : Int) (afApplies : Bool) : Int :=
  annualAdjustmentSum ac af a afApplies

/-- Source: DL 240/2004 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Monthly instalment `(AC+AF+A)/12`, floor
division (the statute prescribes no rounding). -/
def monthlyAdjustmentFloor (ac af a : Int) (afApplies : Bool) : Int :=
  annualAdjustmentSum ac af a afApplies / 12

theorem positivePart_eq (x : Int) : positivePart x = if 0 < x then x else 0 := rfl

theorem positivePart_nonneg (x : Int) : 0 ≤ positivePart x := by
  rw [positivePart_eq]; by_cases h : 0 < x <;> simp [h] <;> omega

theorem positivePart_mono (x y : Int) (h : x ≤ y) : positivePart x ≤ positivePart y := by
  rw [positivePart_eq, positivePart_eq]
  by_cases h1 : 0 < x <;> by_cases h2 : 0 < y <;> simp [h1, h2] <;> omega

/-- A negative account settlement AC never reduces the instalment. -/
theorem negative_ac_ignored (ac af a : Int) (afApplies : Bool) (h : ac ≤ 0) :
    annualAdjustmentSum ac af a afApplies = afContribution afApplies af + a := by
  have : positivePart ac = 0 := by
    rw [positivePart_eq]; have : ¬ 0 < ac := by omega
    simp [this]
  simp [annualAdjustmentSum, acContribution, this]

/-- Before the 11th year AF has no effect at all, whatever its sign. -/
theorem af_before_eleventh_year (ac af a : Int) :
    annualAdjustmentSum ac af a false = positivePart ac + a := by
  simp [annualAdjustmentSum, acContribution, afContribution]

/-- The annual sum is at least A: only A can pull it down. -/
theorem sum_ge_a (ac af a : Int) (b : Bool) : a ≤ annualAdjustmentSum ac af a b := by
  have h1 := positivePart_nonneg ac
  have h2 := positivePart_nonneg af
  unfold annualAdjustmentSum acContribution afContribution
  cases b <;> simp <;> omega

/-- The instalment can be negative only if A is negative. -/
theorem negative_requires_negative_a (ac af a : Int) (b : Bool)
    (h : annualAdjustmentSum ac af a b < 0) : a < 0 := by
  have := sum_ge_a ac af a b
  omega

/-- Monotone in AC. -/
theorem monotone_ac (ac ac' af a : Int) (b : Bool) (h : ac ≤ ac') :
    annualAdjustmentSum ac af a b ≤ annualAdjustmentSum ac' af a b := by
  have := positivePart_mono ac ac' h
  unfold annualAdjustmentSum acContribution
  omega

end Law.Acts.DL_240_2004.P002
