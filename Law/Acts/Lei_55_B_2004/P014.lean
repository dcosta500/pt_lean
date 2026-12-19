import Law.Common

/-!
# Lei 55-B/2004 (Orçamento do Estado para 2005): regularização de responsabilidades, antecipação de fundos
# comunitários, saldos do capítulo 60, financiamento e limites da dívida

## Articles formalized (source: `Lei 55-B/2004`, ctx `[decreto]`)
* art. 53: authorization to regularize past liabilities; the conditions of alíneas a), e), f) and the ceilings of
  h) (400 M€), i) (25 M€), j) (1,9 M€) and m) (586 700 €).
* art. 54: Treasury advances of EU funds: deadline (end of the 2006 budget year), the 800 M€ / 250 M€ ceilings
  "em cada momento", compensation between them (n.º 3), inclusion of advances made up to 2004 (n.º 4), the
  FEOGA-Garantia trigger (n.º 5) and the 160 M€ FSE ceiling on the social-security budget (n.º 6).
* art. 58: use of the 2005 chapter-60 balances (payable by 2006-02-15, obligation constituted by 2005-12-31, amount
  known or estimable) and the special account closed by 2006-02-15.
* art. 62, 63: ceilings on the increase of net direct debt: 12 550 M€, plus 900 M€ for art. 52/53 operations.
* art. 64: ceiling on gross loan proceeds (a) + b) + c), with FRDP privatization amortizations excluded from b)) and
  the 30-year maximum term.
* art. 65: unhedged foreign-currency exposure at most 10 % of direct public debt.
* art. 66: floating debt outstanding at most 10 000 M€.

## Modelling choices and readings
* Money in integer cents; ceilings are inclusive ("até ao limite", "não pode exceder", "não pode ultrapassar").
* Art. 53: alíneas without a ceiling or condition (b, c, d, g, l, n, o, p) are authorized for any non-negative
  amount; that the liability falls within the alínea is a judgment input (`fitsAlinea`).  The ceilings are read as
  ceilings on the total under each alínea for the year (cumulative amount as input).  Alínea e) is encoded as its
  payment formula: amount due under Lei 19/93 art. 1 from 1991-01-01, minus the sums received between 1991-01-01 and
  1993-01-01.
* Art. 54 n.º 2-4: "em cada momento" is a check on the outstanding stock, which includes advances made up to 2004
  (n.º 4).  N.º 3 is read as: with the authorization, either ceiling may exceed its own amount by the unused part of
  the other, so the only constraint is the sum (1 050 M€); without it, each ceiling binds separately.
  N.º 1 "até ao final do exercício orçamental de 2006" is read as 2006-12-31 inclusive.
* Art. 58: "até 15 de Fevereiro de 2006" and "até 31 de Dezembro de 2005" are inclusive.
* Art. 64 n.º 1 a) adds the *limits* of arts. 62 and 63, not the debt increase actually used; the ceiling is
  therefore fixed at 13 450 M€ plus the year's amortizations and debt reductions.
* Art. 66: "sem prejuízo do disposto no n.º 2 do artigo 69.º" (floating debt issued for repo operations) is read
  two ways: repo floating debt counted in the 10 000 M€ limit, or outside it.  `floatingDebt_readings` gives the
  exact cases where they differ.  Not a finding: the text only marks the art. 69 issuance as unaffected.

## Notes
* Art. 63's 900 M€ covers both art. 52 operations and art. 53 regularizations; the art. 53 ceilings alone add up to
  427 486 700 € (`art53_caps_within_art63`), so they fit.
* Several of these rules are limited to 2005/2006 by their own text (2005 budget, 2006 deadlines); they are
  formalized because they carry decidable rules.

## Findings
None.

## Left out
* Art. 53 introductory authority (Minister of Finance, may delegate) and the description of each alínea's subject.
* Art. 54 n.º 5 needs the EU reimbursement date as input; only the trigger is encoded.
-/

namespace Law.Acts.Lei_55_B_2004.P014

open Law

/-! ## Art. 53 — Regularização de responsabilidades -/

/-- The alíneas of art. 53. -/
inductive Alinea53 where
  | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p
  deriving DecidableEq, Repr

/-- Source: Lei 55-B/2004 [decreto] art. 53 h) (vigor 2005-08-03). Ceilings (cents) of the alíneas that have
one: h) 400 000 000 €, i) 25 000 000 €, j) 1 900 000 €, m) 586 700 €; the others have none. -/
def cap53 : Alinea53 → Option Cents
  | .h => some 40000000000
  | .i => some 2500000000
  | .j => some 190000000
  | .m => some 58670000
  | _  => none

/-- Facts that condition alíneas a) and f). -/
structure Facts53 where
  /-- a): the body with administrative and financial autonomy was extinguished, or is to be, in 2005
  (or earlier: the year of extinction). -/
  extinctionYear : Option Nat
  /-- f): date on which the liability under DL 189/88 was contracted. -/
  contracted : Date

/-- Source: Lei 55-B/2004 [decreto] art. 53 f) (vigor 2005-08-03). Conditions specific to an alínea:
a) the body was extinguished or is to be extinguished in 2005 (read: extinction year ≤ 2005);
f) the liability was contracted until 2003-12-31. -/
def condition53 (x : Alinea53) (fs : Facts53) : Bool :=
  match x with
  | .a => match fs.extinctionYear with
          | some y => decide (y ≤ 2005)
          | none => false
  | .f => decide (fs.contracted ≤ ⟨2003, 12, 31⟩)
  | _ => true

/-- Source: Lei 55-B/2004 [decreto] art. 53 (vigor 2005-08-03). Regularization authorized under an alínea:
the liability fits the alínea (judgment), the alínea's condition holds, and the cumulative amount under the
alínea is within its ceiling, if any. -/
def regularizationAllowed (x : Alinea53) (fitsAlinea : Bool) (fs : Facts53) (cumulative : Cents) : Bool :=
  fitsAlinea && condition53 x fs && decide (0 ≤ cumulative) &&
    match cap53 x with
    | some c => decide (cumulative ≤ c)
    | none => true

/-- Source: Lei 55-B/2004 [decreto] art. 53 e) (vigor 2005-08-03). Payment under alínea e): sums due by applying
Lei 19/93 art. 1 retroactively from 1991-01-01, minus the amounts received between 1991-01-01 and 1993-01-01
(never negative). -/
def paymentE (dueFrom1991 receivedBefore1993 : Cents) : Cents :=
  max 0 (dueFrom1991 - receivedBefore1993)

/-- The four art. 53 ceilings add up to 427 486 700 €, below the 900 M€ of art. 63 that also finances art. 52. -/
theorem art53_caps_within_art63 :
    (40000000000 + 2500000000 + 190000000 + 58670000 : Int) = 42748670000 ∧
    (42748670000 : Int) ≤ 90000000000 := by decide

/-- A liability contracted in 2004 cannot be regularized under f), whatever the amount. -/
theorem f_excludes_2004 (fit : Bool) (ey : Option Nat) (dd mm : Nat) (amt : Cents) :
    regularizationAllowed .f fit ⟨ey, ⟨2004, mm, dd⟩⟩ amt = false := by
  have : ¬ ((⟨2004, mm, dd⟩ : Date) ≤ ⟨2003, 12, 31⟩) := by
    show ¬ (2004 * 10000 + mm * 100 + dd ≤ 2003 * 10000 + 12 * 100 + 31)
    omega
  simp [regularizationAllowed, condition53, this]

/-! ## Art. 54 — Antecipação de fundos comunitários -/

/-- Source: Lei 55-B/2004 [decreto] art. 54 n.º 1 (vigor 1900-01-01). Treasury operations for the closing of QCA II
and continuity of QCA III must be regularized by the end of the 2006 budget year (read 2006-12-31). -/
def qcaRegularizedInTime (regularization : Date) : Bool :=
  decide (regularization ≤ ⟨2006, 12, 31⟩)

/-- Source: Lei 55-B/2004 [decreto] art. 54 n.º 2 a) (vigor 1900-01-01). Ceiling for FEDER, community initiatives
and Cohesion Fund advances: 800 000 000 €. -/
def capFEDER : Cents := 80000000000

/-- Source: Lei 55-B/2004 [decreto] art. 54 n.º 2 b) (vigor 1900-01-01). Ceiling for FEOGA-Orientação and IFOP
advances: 250 000 000 €. -/
def capFEOGA : Cents := 25000000000

/-- Source: Lei 55-B/2004 [decreto] art. 54 n.º 4 (vigor 1900-01-01). The outstanding stock checked against the
ceilings includes the advances already made up to 2004. -/
def outstanding (upTo2004 since2005 : Cents) : Cents := upTo2004 + since2005

/-- Source: Lei 55-B/2004 [decreto] art. 54 n.º 2 (vigor 1900-01-01). At each moment, the outstanding FEDER and
FEOGA/IFOP advances are within the ceilings; n.º 3: with the authorization of the member of Government managing the
compensating fund, the two amounts may be offset, so only their sum is bound. -/
def advancesWithinLimits (compensationAuthorized : Bool) (feder feoga : Cents) : Bool :=
  if compensationAuthorized then decide (feder + feoga ≤ capFEDER + capFEOGA)
  else decide (feder ≤ capFEDER) && decide (feoga ≤ capFEOGA)

/-- Source: Lei 55-B/2004 [decreto] art. 54 n.º 5 (vigor 1900-01-01). Treasury operations for FEOGA-Garantia aid must
be regularized when the EU reimburses them: due once reimbursement has occurred. -/
def feogaGarantiaRegularizationDue (reimbursedByEU : Bool) : Bool := reimbursedByEU

/-- Source: Lei 55-B/2004 [decreto] art. 54 n.º 6 (vigor 1900-01-01). FSE advances (QCA II and III) are borne by the
social-security budget up to 160 000 000 €. -/
def fseBorneBySocialSecurity (fseAdvances : Cents) : Cents :=
  max 0 (min fseAdvances 16000000000)

/-- Compensation never lets the combined stock exceed 1 050 M€, and every pair admitted without it stays admitted. -/
theorem compensation_only_widens (f g : Cents) :
    advancesWithinLimits false f g = true → advancesWithinLimits true f g = true := by
  simp only [advancesWithinLimits, capFEDER, capFEOGA, if_true, Bool.false_eq_true, if_false,
    Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨h1, h2⟩; simp only [Cents] at *; omega

/-- With compensation, FEDER advances may reach 1 050 M€ when FEOGA/IFOP advances are nil; without it they may not. -/
theorem compensation_cliff :
    advancesWithinLimits true 105000000000 0 = true ∧
    advancesWithinLimits false 105000000000 0 = false := by decide

/-- Advances made up to 2004 use up the ceiling: if they alone already exceed 800 M€, no new FEDER advance is
admissible without compensation. -/
theorem prior_advances_count (prior new g : Cents) (h : capFEDER < prior) (hn : 0 ≤ new) :
    advancesWithinLimits false (outstanding prior new) g = false := by
  unfold capFEDER at h
  have : ¬ prior + new ≤ 80000000000 := by simp only [Cents] at *; omega
  simp [advancesWithinLimits, outstanding, capFEDER, this]

/-! ## Art. 58 — Saldos do capítulo 60 -/

/-- Source: Lei 55-B/2004 [decreto] art. 58 n.º 1 (vigor 1900-01-01). Balances of the 2005 chapter-60 appropriations
(«Transferências correntes», «Subsídios», «Activos financeiros», «Outras despesas correntes») may fund an expense if
it is payable by 2006-02-15, the obligation was constituted by 2005-12-31 and its amount was then known or estimable. -/
def chapter60BalanceUsable (eligibleHeading : Bool) (payableBy obligationConstituted : Date)
    (amountKnownOrEstimable : Bool) : Bool :=
  eligibleHeading && decide (payableBy ≤ ⟨2006, 2, 15⟩) &&
    decide (obligationConstituted ≤ ⟨2005, 12, 31⟩) && amountKnownOrEstimable

/-- Source: Lei 55-B/2004 [decreto] art. 58 n.º 2 (vigor 1900-01-01). The sums used are deposited in a special account,
which must be closed by 2006-02-15. -/
def specialAccountClosedInTime (closed : Date) : Bool :=
  decide (closed ≤ ⟨2006, 2, 15⟩)

/-- An obligation constituted in 2006 never qualifies, whatever the payment date. -/
theorem obligation_2006_excluded (e k : Bool) (p : Date) (m d : Nat) :
    chapter60BalanceUsable e p ⟨2006, m, d⟩ k = false := by
  have : ¬ ((⟨2006, m, d⟩ : Date) ≤ ⟨2005, 12, 31⟩) := by
    show ¬ (2006 * 10000 + m * 100 + d ≤ 2005 * 10000 + 12 * 100 + 31)
    omega
  simp [chapter60BalanceUsable, this]

/-! ## Arts. 62-66 — Financiamento e dívida -/

/-- Source: Lei 55-B/2004 [decreto] art. 62 (vigor 2005-08-03). Ceiling on the increase of net global direct debt
for financing the State Budget (including autonomous services and funds): 12 550 000 000 €. -/
def capNetDebt62 : Cents := 1255000000000

/-- Source: Lei 55-B/2004 [decreto] art. 63 (vigor 1900-01-01). Additional ceiling, beyond art. 62, for financing
art. 52 operations and art. 53 regularizations: 900 000 000 €. -/
def capNetDebt63 : Cents := 90000000000

/-- Source: Lei 55-B/2004 [decreto] art. 62 (vigor 2005-08-03). The increase of net direct debt for budget
financing is within the art. 62 ceiling; art. 63: the increase for art. 52/53 operations is within the additional
ceiling (the two are separate envelopes). -/
def netDebtIncreaseAllowed (forBudget forArt52_53 : Cents) : Bool :=
  decide (forBudget ≤ capNetDebt62) && decide (forArt52_53 ≤ capNetDebt63)

/-- Inputs of the art. 64 loan ceiling. -/
structure Amortizations where
  /-- Amortizations at maturity (contractual value) or early (market acquisition cost), all sources. -/
  total : Cents
  /-- Of which made by the FRDP with privatization proceeds. -/
  byFRDPPrivatization : Cents
  /-- Other operations reducing public debt (market acquisition cost of the debt reduced). -/
  otherReductions : Cents

/-- Source: Lei 55-B/2004 [decreto] art. 64 n.º 1 (vigor 1900-01-01). Ceiling on loan proceeds (net of gains and
losses): a) the limits of arts. 62 and 63, plus b) the year's amortizations, plus c) other debt-reducing operations;
n.º 2: FRDP amortizations from privatization proceeds are not counted in b). -/
def loanProceedsCeiling (am : Amortizations) : Cents :=
  capNetDebt62 + capNetDebt63 + (am.total - am.byFRDPPrivatization) + am.otherReductions

/-- Source: Lei 55-B/2004 [decreto] art. 64 n.º 3 (vigor 1900-01-01). Loan issued under n.º 1 is admissible if the
total net proceeds are within the ceiling and its term does not exceed 30 years (term in months: 360). -/
def loanAdmissible (am : Amortizations) (proceeds : Cents) (termMonths : Nat) : Bool :=
  decide (proceeds ≤ loanProceedsCeiling am) && decide (termMonths ≤ 360)

/-- FRDP amortizations from privatizations never raise the loan ceiling. -/
theorem frdp_amortizations_neutral (t f o : Cents) :
    loanProceedsCeiling ⟨t + f, f, o⟩ = loanProceedsCeiling ⟨t, 0, o⟩ := by
  simp only [loanProceedsCeiling]
  simp only [Cents] at *; omega

/-- With no amortizations or reductions, the loan ceiling equals the two net-debt ceilings: 13 450 M€. -/
theorem loan_ceiling_floor : loanProceedsCeiling ⟨0, 0, 0⟩ = 1345000000000 := by decide

/-- A loan of more than 30 years is never admissible. -/
theorem no_loan_over_30_years (am : Amortizations) (p : Cents) (t : Nat) (h : 360 < t) :
    loanAdmissible am p t = false := by
  have : ¬ t ≤ 360 := by omega
  simp [loanAdmissible, this]

/-- Source: Lei 55-B/2004 [decreto] art. 65 n.º 1 (vigor 1900-01-01). Foreign-currency exposure (n.º 2: financial
liabilities, incl. derivatives tied to loan contracts, whose currency risk is not hedged) is at most 10 % of total
direct public debt, at each moment. -/
def fxExposureAllowed (unhedgedNonEuro totalDirectDebt : Cents) : Bool :=
  decide (unhedgedNonEuro * 100 ≤ 10 * totalDirectDebt)

/-- Hedging only helps: lowering the unhedged amount keeps a compliant position compliant. -/
theorem fx_monotone (x y d : Cents) (hxy : y ≤ x) :
    fxExposureAllowed x d = true → fxExposureAllowed y d = true := by
  simp only [fxExposureAllowed, decide_eq_true_eq]
  intro h
  have : y * 100 ≤ x * 100 := Int.mul_le_mul_of_nonneg_right hxy (by decide)
  simp only [Cents] at *; omega

/-- Source: Lei 55-B/2004 [decreto] art. 66 (vigor 1900-01-01). Ceiling on outstanding floating debt at each
moment: 10 000 000 000 €. -/
def capFloating : Cents := 1000000000000

/-- Source: Lei 55-B/2004 [decreto] art. 66 (vigor 1900-01-01). Floating debt outstanding within the limit;
`countRepo` chooses whether the floating debt issued for repo operations under art. 69 n.º 2 counts (see header). -/
def floatingDebtAllowed (countRepo : Bool) (ordinary repo : Cents) : Bool :=
  decide ((ordinary + if countRepo then repo else 0) ≤ capFloating)

/-- The two readings of "sem prejuízo do n.º 2 do artigo 69.º" differ exactly when ordinary floating debt is within
the limit but ordinary plus (positive) repo debt exceeds it. -/
theorem floatingDebt_readings (o r : Cents) (hr : 0 ≤ r) :
    floatingDebtAllowed false o r ≠ floatingDebtAllowed true o r ↔
      (o ≤ capFloating ∧ capFloating < o + r) := by
  simp only [floatingDebtAllowed, capFloating, Bool.false_eq_true, if_false, if_true, Int.add_zero]
  by_cases h1 : o ≤ 1000000000000 <;> by_cases h2 : o + r ≤ 1000000000000 <;>
    simp [h1, h2] <;> simp only [Cents] at * <;> omega

end Law.Acts.Lei_55_B_2004.P014
