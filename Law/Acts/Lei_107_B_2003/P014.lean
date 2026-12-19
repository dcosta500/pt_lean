import Law.Common

/-!
# Lei 107-B/2003 (Orçamento do Estado para 2004): financing of liabilities, general borrowing conditions,
# foreign-currency debt, floating debt

## Articles formalized (source: `Lei 107-B/2003`, ctx `[decreto]`)
* art. 62: additional ceiling of 600 000 000 € on the increase of net global direct debt, beyond art. 61, for the
  art. 52 operations and the art. 53 regularizations.
* art. 63: ceiling on loan proceeds (net of gains and losses) = a) limits of arts. 61 and 62 + b) the year's
  amortizations (contractual value at maturity, market cost when early) + c) other debt-reducing operations;
  n.º 2: FRDP amortizations funded by privatization proceeds are excluded from b); n.º 3: term at most 30 years.
* art. 64: unhedged foreign-currency exposure at most 10 % of total direct State debt, at each moment.
* art. 65: outstanding floating debt at most 8 000 000 000 € at each moment.

## Modelling choices and readings
* Money in integer cents; all ceilings are inclusive ("até ao limite", "não exceda", "não pode ultrapassar",
  "limite máximo").
* Art. 61's 11 104 220 760 € is defined locally (read from the DB; it is in another batch) because art. 63 n.º 1 a)
  adds it. Art. 63 n.º 1 a) adds the *limits* of arts. 61 and 62, not the amounts actually used, so the loan
  ceiling never falls below 11 704 220 760 € (`loan_ceiling_floor`, `loan_ceiling_ge_floor`).
* Art. 62 and art. 61 are separate envelopes: debt raised for art. 52/53 operations is checked against 600 M€, the
  rest against art. 61.
* Art. 63 n.º 1 b): the valuation rule (contractual value vs. market cost) is applied by the caller; the input is
  the resulting amount. N.º 2 is encoded as a subtraction of the FRDP privatization-funded amortizations.
* Art. 63 n.º 3: the term is measured in months (30 years = 360 months).
* Art. 64: 10 % compared exactly by cross-multiplication; the n.º 2 definition (unhedged liabilities, including
  derivatives tied to loan contracts) is applied by the caller, the input is the exposure.
* Art. 65 "sem prejuízo do disposto no n.º 2 do artigo 67.º" (art. 67 n.º 2: repo operations, which may use
  floating debt with a balance of at most 2 500 000 000 € at each moment) admits two readings: repo floating debt
  counted inside the 8 000 M€ limit, or outside it. `floatingDebt_readings` gives the exact cases where they
  differ; `floating_plus_repo_bound` shows that on the "outside" reading the total floating debt is still bounded
  by 10 500 M€. Not a finding: the text only says the art. 67 issuance is unaffected.

## Year-to-year comparison (read from the DB in this session)
* Floating debt: 4 000 M€ (Lei 109-B/2001 art. 72, 2002), 8 000 M€ (2004), 10 000 M€ (Lei 55-B/2004 art. 66, 2005)
  — `floating_ceiling_growth`.
* Liabilities envelope: 600 M€ (2004 art. 62) vs. 900 M€ (Lei 55-B/2004 art. 63, 2005) — `liabilities_envelope_growth`.

## Findings
None.

## Left out
* The constitutional basis (CRP art. 161 h)) and the purposes ("necessidades transitórias de tesouraria", etc.),
  which carry no decidable condition.
-/

namespace Law.Acts.Lei_107_B_2003.P014

open Law

/-! ## Arts. 61-62 — net borrowing envelopes -/

/-- Source: Lei 107-B/2003 [decreto] art. 61 (vigor 2004-12-31). Ceiling on the increase of net global direct debt
for financing the State Budget (incl. autonomous services and funds): 11 104 220 760 €. Needed by art. 63 n.º 1 a). -/
def capNetDebt61 : Cents := 1110422076000

/-- Source: Lei 107-B/2003 [decreto] art. 62 (vigor 1900-01-01). Additional ceiling, beyond art. 61, on the increase
of net global direct debt for the art. 52 operations and the art. 53 regularizations: 600 000 000 €. -/
def capNetDebt62 : Cents := 60000000000

/-- Source: Lei 107-B/2003 [decreto] art. 62 (vigor 1900-01-01). The net debt increase is allowed when the part for
budget financing is within art. 61 and the part financing art. 52/53 operations is within the additional 600 M€
envelope (the two are separate, "para além do que é indicado no artigo 61.º"). -/
def netDebtIncreaseAllowed (forBudget forArt52_53 : Cents) : Bool :=
  decide (forBudget ≤ capNetDebt61) && decide (forArt52_53 ≤ capNetDebt62)

/-- Using the art. 62 envelope can never let the budget part exceed art. 61: overflow of one envelope is not
absorbed by the other. -/
theorem envelopes_separate (b l : Cents) (h : capNetDebt61 < b) :
    netDebtIncreaseAllowed b l = false := by
  have : ¬ b ≤ capNetDebt61 := by simp only [Cents] at *; omega
  simp [netDebtIncreaseAllowed, this]

/-! ## Art. 63 — general borrowing conditions -/

/-- Inputs of the art. 63 n.º 1 loan ceiling. -/
structure Amortizations where
  /-- n.º 1 b): amortizations of the year (contractual value at maturity, market acquisition cost when early). -/
  total : Cents
  /-- n.º 2: of which made by the FRDP as application of privatization receipts. -/
  byFRDPPrivatization : Cents
  /-- n.º 1 c): other operations reducing public debt (market acquisition cost of the debt reduced). -/
  otherReductions : Cents

/-- Source: Lei 107-B/2003 [decreto] art. 63 n.º 1 a)-c) (vigor 1900-01-01). Ceiling on loan proceeds (net of gains
and losses): limits of arts. 61 and 62 + amortizations + other debt reductions.
Source: Lei 107-B/2003 [decreto] art. 63 n.º 2 (vigor 1900-01-01). FRDP amortizations from privatization receipts
are not counted in b). -/
def loanProceedsCeiling (am : Amortizations) : Cents :=
  capNetDebt61 + capNetDebt62 + (am.total - am.byFRDPPrivatization) + am.otherReductions

/-- Source: Lei 107-B/2003 [decreto] art. 63 n.º 3 (vigor 1900-01-01). Maximum term of loans under n.º 1: 30 years
(360 months). -/
def maxTermMonths : Nat := 30 * 12

/-- Source: Lei 107-B/2003 [decreto] art. 63 n.º 1 (vigor 1900-01-01). A loan is admissible when the year's total net
proceeds (including it) are within the ceiling and (n.º 3) its term does not exceed 30 years. -/
def loanAdmissible (am : Amortizations) (proceeds : Cents) (termMonths : Nat) : Bool :=
  decide (proceeds ≤ loanProceedsCeiling am) && decide (termMonths ≤ maxTermMonths)

/-- FRDP privatization-funded amortizations never raise the ceiling. -/
theorem frdp_amortizations_neutral (t f o : Cents) :
    loanProceedsCeiling ⟨t + f, f, o⟩ = loanProceedsCeiling ⟨t, 0, o⟩ := by
  simp only [loanProceedsCeiling]
  simp only [Cents] at *; omega

/-- With no amortizations or reductions the ceiling is the two net-debt limits: 11 704 220 760 €. -/
theorem loan_ceiling_floor : loanProceedsCeiling ⟨0, 0, 0⟩ = 1170422076000 := by decide

/-- The ceiling never falls below the arts. 61 + 62 limits when the counted amounts are non-negative. -/
theorem loan_ceiling_ge_floor (am : Amortizations) (h1 : am.byFRDPPrivatization ≤ am.total)
    (h2 : 0 ≤ am.otherReductions) : 1170422076000 ≤ loanProceedsCeiling am := by
  simp only [loanProceedsCeiling, capNetDebt61, capNetDebt62]
  simp only [Cents] at *; omega

/-- A loan of more than 30 years is never admissible, whatever the proceeds. -/
theorem no_loan_over_30_years (am : Amortizations) (p : Cents) (t : Nat) (h : 360 < t) :
    loanAdmissible am p t = false := by
  have : ¬ t ≤ maxTermMonths := by simp only [maxTermMonths]; omega
  simp [loanAdmissible, this]

/-! ## Art. 64 — foreign-currency debt -/

/-- Source: Lei 107-B/2003 [decreto] art. 64 n.º 1 (vigor 1900-01-01). Exposure in currencies other than the euro
(n.º 2: financial liabilities, incl. derivatives tied to loan contracts, whose currency risk is not hedged) is at
most 10 % of total direct State debt, at each moment. -/
def fxExposureAllowed (unhedgedNonEuro totalDirectDebt : Cents) : Bool :=
  decide (unhedgedNonEuro * 100 ≤ 10 * totalDirectDebt)

/-- Hedging only helps: lowering the unhedged amount keeps a compliant position compliant. -/
theorem fx_monotone (x y d : Cents) (hxy : y ≤ x) :
    fxExposureAllowed x d = true → fxExposureAllowed y d = true := by
  simp only [fxExposureAllowed, decide_eq_true_eq]
  intro h
  have : y * 100 ≤ x * 100 := Int.mul_le_mul_of_nonneg_right hxy (by decide)
  simp only [Cents] at *; omega

/-! ## Art. 65 — floating debt -/

/-- Source: Lei 107-B/2003 [decreto] art. 65 (vigor 1900-01-01). Ceiling on the accumulated live floating-debt issues
at each moment: 8 000 000 000 €. -/
def capFloating : Cents := 800000000000

/-- Source: Lei 107-B/2003 [decreto] art. 67 n.º 2 (vigor 2004-12-31). Balance of debt contracted for repo operations
with State debt securities, at each moment: at most 2 500 000 000 €. -/
def capRepo : Cents := 250000000000

/-- Source: Lei 107-B/2003 [decreto] art. 65 (vigor 1900-01-01). Floating debt outstanding within the limit;
`countRepo` chooses whether floating debt issued for art. 67 n.º 2 repo operations counts (see header). -/
def floatingDebtAllowed (countRepo : Bool) (ordinary repo : Cents) : Bool :=
  decide ((ordinary + if countRepo then repo else 0) ≤ capFloating)

/-- The two readings of "sem prejuízo do disposto no n.º 2 do artigo 67.º" differ exactly when ordinary floating debt
is within the limit but ordinary plus (non-negative) repo floating debt exceeds it. -/
theorem floatingDebt_readings (o r : Cents) (hr : 0 ≤ r) :
    floatingDebtAllowed false o r ≠ floatingDebtAllowed true o r ↔
      (o ≤ capFloating ∧ capFloating < o + r) := by
  simp only [floatingDebtAllowed, capFloating, Bool.false_eq_true, if_false, if_true, Int.add_zero]
  by_cases h1 : o ≤ 800000000000 <;> by_cases h2 : o + r ≤ 800000000000 <;>
    simp [h1, h2] <;> simp only [Cents] at * <;> omega

/-- Even on the reading that leaves repo debt outside art. 65, art. 67 n.º 2 caps it, so total floating debt stays
at most 10 500 M€. -/
theorem floating_plus_repo_bound (o r : Cents) (ho : floatingDebtAllowed false o r = true) (hr : r ≤ capRepo) :
    o + r ≤ 1050000000000 := by
  simp only [floatingDebtAllowed, capFloating, capRepo, Bool.false_eq_true, if_false, Int.add_zero,
    decide_eq_true_eq] at *
  simp only [Cents] at *; omega

/-! ## Comparison with neighbouring Budget laws -/

/-- Source: Lei 109-B/2001 [decreto] art. 72 (vigor 1900-01-01). 2002 floating-debt ceiling: 4 000 000 000 €. -/
def capFloating2002 : Cents := 400000000000

/-- Source: Lei 55-B/2004 [decreto] art. 66 (vigor 1900-01-01). 2005 floating-debt ceiling: 10 000 000 000 €. -/
def capFloating2005 : Cents := 1000000000000

/-- Source: Lei 55-B/2004 [decreto] art. 63 (vigor 1900-01-01). 2005 additional envelope for art. 52/53 operations:
900 000 000 €. -/
def capNetDebtLiabilities2005 : Cents := 90000000000

/-- The floating-debt ceiling doubled from 2002 to 2004 and rose by a further 2 000 M€ (25 %) in 2005. -/
theorem floating_ceiling_growth :
    capFloating = 2 * capFloating2002 ∧ capFloating2005 - capFloating = 200000000000 ∧
      4 * capFloating2005 = 5 * capFloating := by decide

/-- The 2004 liabilities envelope (600 M€) is two thirds of the 2005 one (900 M€). -/
theorem liabilities_envelope_growth : 3 * capNetDebt62 = 2 * capNetDebtLiabilities2005 := by decide

end Law.Acts.Lei_107_B_2003.P014
