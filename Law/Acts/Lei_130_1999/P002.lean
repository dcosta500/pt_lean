import Law.Common
import Law.Prazos.Counting

/-!
# Lei 130/1999 (Estatuto Político-Administrativo da Região Autónoma da Madeira) — batch 002

## Articles formalized
114 (long-term loans), 138 (regional adaptation of the tax system), 147 (dissolution),
151 (Banco de Portugal current account).

## Modelling choices and readings
* Art. 114: "prazo superior a um ano" is read as maturity strictly after the first anniversary of
  the contracting date (`Law.Prazos.addMonths`). For 29 February it is 28 February of the next year.
* Art. 138 n.º 2: "até ao limite de 30%" is read as a reduction of at most 30% of the national rate (relative), not
  30 percentage points. The text does not say; the relative reading is the natural one for a "diminuição das taxas".
  The 30% limit is stated for IRS, IRC and IVA; for special consumption taxes the text only refers to "a legislação em
  vigor", so that limit is an input (`excisePermitted`).
* Art. 138 n.º 1, 3, 4 are modelled only as a classification of which regional measure the Assembly may adopt itself
  and which it only authorises the Government to grant (n.º 3).
* Art. 138: the Boolean `lawAllows` is «nos termos da lei» (n.º 2) and «nos termos do Estatuto dos
  Benefícios Fiscais e legislação complementar em vigor» (n.º 3), with the benefit «temporários e
  condicionados». N.ºs 1 and 4 set no such condition, so it does not matter there.
* Art. 147 n.º 1: "actos graves contrários à Constituição" is a Boolean input (judgment). n.º 2: the
  60 days are counted as calendar days from the dissolution date (the text does not say what starts
  them beyond "dissolução"), and elections held before it are not those of this number. The last day
  does not pass from a Sunday or holiday: it is the day of a vote, usually a Sunday, and not of an
  act before a service (Código Civil, art. 279 e)).
* Art. 151: "receitas correntes cobradas no penúltimo ano" is the revenue of year − 2, supplied as a function of year.
  "dificuldades de tesouraria" is a Boolean input. Rounding is not specified, so the cap is compared exactly.
  The amount is all that is owed to the bank, and not one withdrawal: otherwise several of 10% would
  pass.

## Notes (not findings)
* The LO 2/2013 is later. Its art. 59 n.º 2 repeats the 30% limit of art. 138 n.º 2, and its arts.
  40 and following set limits of their own to the regional debt, which are not formalized here.

## Findings
None.

## Left out
The "termos e prazos decorrentes do Tratado da União Europeia" (art. 151) are not in the text.
-/

namespace Law.Acts.Lei_130_1999.P002

open Law

/-- Source: Lei 130/1999 [anexo] art. 114 (vigor 1900-01-01). Loan longer than one year: maturity
after the first anniversary. -/
def longTerm (contracted maturity : Date) : Prop :=
  (Law.Prazos.addMonths contracted 12).key < maturity.key

instance (c m : Date) : Decidable (longTerm c m) := inferInstanceAs (Decidable (_ < _))

/-- Source: Lei 130/1999 [anexo] art. 114 (vigor 1900-01-01). A loan longer than one year needs authorisation of the Assembleia Legislativa Regional. -/
def loanAllowed (contracted maturity : Date) (authorised : Bool) : Prop :=
  longTerm contracted maturity → authorised = true

instance (c m : Date) (a : Bool) : Decidable (loanAllowed c m a) := by
  unfold loanAllowed; infer_instance

/-- A loan of exactly one year (maturing on the anniversary) is not long term. -/
theorem one_year_not_long (t : Date) : ¬ longTerm t (Law.Prazos.addMonths t 12) :=
  Nat.lt_irrefl _

example : ¬ longTerm ⟨2024, 2, 29⟩ ⟨2025, 2, 28⟩ ∧ longTerm ⟨2024, 2, 29⟩ ⟨2025, 3, 1⟩ := by
  decide

/-- A short-term loan is allowed without authorisation. -/
theorem short_loan_free (c m : Date) (h : ¬ longTerm c m) : loanAllowed c m false :=
  fun h' => absurd h' h

/-- Measures mentioned in art. 138. -/
inductive TaxMeasure
  | reinvestmentDeduction        -- n.º 1
  | reduceIncomeOrVatRate        -- n.º 2 (IRS, IRC, IVA)
  | reduceExciseRate             -- n.º 2 (impostos especiais de consumo)
  | contractualBenefit           -- n.º 3
  | contributionRateLimits       -- n.º 4 a)
  | derramaRelief                -- n.º 4 b)
  deriving DecidableEq, Repr

/-- Who acts on a measure. -/
inductive Actor
  | assembly            -- the Assembleia Legislativa Regional itself
  | assemblyAuthorisesGovernment
  deriving DecidableEq, Repr

/-- Source: Lei 130/1999 [anexo] art. 138 n.º 1, 2, 3, 4 (vigor 1900-01-01). Which body the statute empowers for each regional tax measure. -/
def actorFor : TaxMeasure → Actor
  | .contractualBenefit => .assemblyAuthorisesGovernment
  | _ => .assembly

/-- Source: Lei 130/1999 [anexo] art. 138 n.º 2 (vigor 1900-01-01). Regional rate (milli-percent) of IRS/IRC/IVA at most 30% below the national rate. -/
def rateReductionAllowed (national regional : Rate) : Prop :=
  0 ≤ regional ∧ regional ≤ national ∧ 70 * national ≤ 100 * regional

instance (n r : Rate) : Decidable (rateReductionAllowed n r) := by
  unfold rateReductionAllowed; infer_instance

/-- Source: Lei 130/1999 [anexo] art. 138 n.ºs 1 to 4 (vigor 1900-01-01). `lawAllows` is asked only
in n.ºs 2 and 3; income tax and VAT are bounded by 30%, excise only by `excisePermitted`. -/
def measureValid (m : TaxMeasure) (lawAllows : Bool) (national regional : Rate)
    (excisePermitted : Rate → Rate → Prop) : Prop :=
  match m with
  | .reduceIncomeOrVatRate => lawAllows = true ∧ rateReductionAllowed national regional
  | .reduceExciseRate => lawAllows = true ∧ excisePermitted national regional
  | .contractualBenefit => lawAllows = true
  | .reinvestmentDeduction | .contributionRateLimits | .derramaRelief => True

/-- The deduction for reinvested profits (n.º 1) does not depend on another law; the contractual
benefit (n.º 3) does. -/
theorem deduction_needs_no_law_benefit_does (n r : Rate) (e : Rate → Rate → Prop) :
    measureValid .reinvestmentDeduction false n r e ∧
      ¬ measureValid .contractualBenefit false n r e :=
  ⟨trivial, Bool.false_ne_true⟩

/-- Reductions beyond 30% are refused (a 31% cut of a 20000 milli-percent rate). -/
example : ¬ rateReductionAllowed 20000 13800 := by decide
example : rateReductionAllowed 20000 14000 := by decide

/-- Allowed regional rates are monotone: if a regional rate is allowed, any rate between it and the national rate is. -/
theorem reduction_monotone (n r r' : Int) (h : rateReductionAllowed n r) (h1 : r ≤ r') (h2 : r' ≤ n) :
    rateReductionAllowed n r' := by
  obtain ⟨a, b, c⟩ := h
  have a' : (0:Int) ≤ r := a
  have c' : 70 * n ≤ 100 * r := c
  exact ⟨show (0:Int) ≤ r' by omega, h2, show 70 * n ≤ 100 * r' by omega⟩

/-- A national rate cannot be raised by the regional reduction power. -/
theorem no_increase (n r : Rate) (h : rateReductionAllowed n r) : r ≤ n := h.2.1

/-- Source: Lei 130/1999 [anexo] art. 147 n.º 1 (vigor 1900-01-01). Dissolution by the President after hearing the Assembly of the Republic and the Council of State, for grave acts against the Constitution. -/
def dissolutionValid (byPresident graveActsAgainstConstitution heardAR heardCouncilOfState : Bool) : Prop :=
  byPresident = true ∧ graveActsAgainstConstitution = true ∧ heardAR = true ∧ heardCouncilOfState = true

/-- Source: Lei 130/1999 [anexo] art. 147 n.º 2 (vigor 1900-01-01). After dissolution of the
Assembleia Legislativa Regional, elections within 60 days, for a new legislature. -/
def electionValid (dissolution election : Date) (newLegislature : Bool) : Prop :=
  dissolution.toDays ≤ election.toDays ∧
    election.toDays ≤ (dissolution.addDays 60).toDays ∧ newLegislature = true

/-- Source: Lei 130/1999 [anexo] art. 147 n.º 2 (vigor 1900-01-01). Latest admissible election date: dissolution plus 60 days. -/
def latestElection (dissolution : Date) : Date := dissolution.addDays 60

/-- Source: Lei 130/1999 [anexo] art. 151 (vigor 1900-01-01). Interest-free advance from Banco de
Portugal for treasury difficulties, up to 10% of current revenue collected in the penultimate year.
`amount` is the total owed, with the new withdrawal. -/
def advanceAllowed (treasuryDifficulty : Bool) (currentRevenue : Nat → Cents) (year : Nat)
    (amount : Cents) (interest : Cents) : Prop :=
  treasuryDifficulty = true ∧ 0 ≤ amount ∧ 100 * amount ≤ 10 * currentRevenue (year - 2) ∧ interest = 0

/-- Without revenue in the penultimate year no advance above zero is possible. -/
theorem no_revenue_no_advance (b : Bool) (rev : Nat → Int) (y : Nat) (a i : Int)
    (h : rev (y - 2) = 0) (hA : advanceAllowed b rev y a i) : a = 0 := by
  obtain ⟨_, h0, h1, _⟩ := hA
  have h1' : 100 * a ≤ 10 * rev (y - 2) := h1
  have : (0:Int) ≤ a := h0
  rw [h] at h1'
  omega

/-- The cap is monotone in revenue. -/
theorem advance_monotone (b : Bool) (rev rev' : Nat → Int) (y : Nat) (a i : Int)
    (h : rev (y - 2) ≤ rev' (y - 2)) (hA : advanceAllowed b rev y a i) : advanceAllowed b rev' y a i := by
  obtain ⟨h0, h1, h2', h3⟩ := hA
  exact ⟨h0, h1, show 100 * a ≤ 10 * rev' (y - 2) by
    have h2'' : 100 * a ≤ 10 * rev (y - 2) := h2'
    omega, h3⟩

end Law.Acts.Lei_130_1999.P002
