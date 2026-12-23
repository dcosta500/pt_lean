import Law.Common

/-!
# Lei 130/1999 (Estatuto Político-Administrativo da Região Autónoma da Madeira) — batch 002

## Articles formalized
114 (long-term loans), 138 (regional adaptation of the tax system), 147 (dissolution),
151 (Banco de Portugal current account).

## Modelling choices and readings
* Art. 114: "prazo superior a um ano" is read as maturity strictly after the first anniversary of the contracting
  date. For a 29 February contracting date the anniversary does not exist; we compare date keys, so 1 March of the
  next year counts as "after" and 28 February does not.
* Art. 138 n.º 2: "até ao limite de 30%" is read as a reduction of at most 30% of the national rate (relative), not
  30 percentage points. The text does not say; the relative reading is the natural one for a "diminuição das taxas".
  The 30% limit is stated for IRS, IRC and IVA; for special consumption taxes the text only refers to "a legislação em
  vigor", so that limit is an input (`excisePermitted`). "nos termos da lei" is the Boolean `lawAllows`.
* Art. 138 n.º 1, 3, 4 are modelled only as a classification of which regional measure the Assembly may adopt itself
  and which it only authorises the Government to grant (n.º 3); conditions "nos termos da lei"/"temporários e
  condicionados" are inputs.
* Art. 147 n.º 1: "actos graves contrários à Constituição" is a Boolean input (judgment). n.º 2: the
  60 days are counted as calendar days from the dissolution date (the text does not say what starts
  them beyond "dissolução"), and elections held before it are not those of this number.
* Art. 151: "receitas correntes cobradas no penúltimo ano" is the revenue of year − 2, supplied as a function of year.
  "dificuldades de tesouraria" is a Boolean input. Rounding is not specified, so the cap is compared exactly.

## Findings
None.

## Left out
The "termos e prazos decorrentes do Tratado da União Europeia" (art. 151) are not in the text.
-/

namespace Law.Acts.Lei_130_1999.P002

open Law

/-- First anniversary key of a date (same month and day, next year). -/
def anniversaryKey (t : Date) : Nat := (t.y + 1) * 10000 + t.m * 100 + t.d

/-- Source: Lei 130/1999 [anexo] art. 114 (vigor 1900-01-01). Loan longer than one year: maturity after the first anniversary. -/
def longTerm (contracted maturity : Date) : Prop := anniversaryKey contracted < maturity.key

instance (c m : Date) : Decidable (longTerm c m) := inferInstanceAs (Decidable (_ < _))

/-- Source: Lei 130/1999 [anexo] art. 114 (vigor 1900-01-01). A loan longer than one year needs authorisation of the Assembleia Legislativa Regional. -/
def loanAllowed (contracted maturity : Date) (authorised : Bool) : Prop :=
  longTerm contracted maturity → authorised = true

instance (c m : Date) (a : Bool) : Decidable (loanAllowed c m a) := by
  unfold loanAllowed; infer_instance

/-- A loan of exactly one year (maturing on the anniversary) is not long term. -/
theorem one_year_not_long (t : Date) :
    ¬ longTerm t ⟨t.y + 1, t.m, t.d⟩ := by
  simp [longTerm, anniversaryKey, Date.key]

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

/-- Source: Lei 130/1999 [anexo] art. 138 n.º 2 (vigor 1900-01-01). Reduction of a national rate: income tax and VAT bounded by 30%; excise bounded only by the input `excisePermitted`; always "nos termos da lei". -/
def measureValid (m : TaxMeasure) (lawAllows : Bool) (national regional : Rate)
    (excisePermitted : Rate → Rate → Prop) : Prop :=
  lawAllows = true ∧
  match m with
  | .reduceIncomeOrVatRate => rateReductionAllowed national regional
  | .reduceExciseRate => excisePermitted national regional
  | _ => True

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

/-- Source: Lei 130/1999 [anexo] art. 151 (vigor 1900-01-01). Interest-free advance from Banco de Portugal for treasury difficulties, up to 10% of current revenue collected in the penultimate year. -/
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
