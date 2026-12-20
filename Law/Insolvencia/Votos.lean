import Law.Common

/-!
# CIRE — voting rights of the creditors (DL 53/2004, anexo)

Section 6 of `Law.Insolvencia.CIRE`, with the same namespace.

## Formalized
* Art. 73 n.ºs 1, 3, 7: the votes of each credit.
* Art. 212 n.ºs 2–3: the credits that do not vote on the insolvency plan.

## Findings
* `votes_split`, `votes_split_list`, `votes_split_list_ge`, `lowest_grade_loses`, `n3_guarantee`
  and `n3_gap`, described in the header of `Law.Insolvencia.CIRE`.

## Other properties
* `votes73n7_le`: art. 73 n.º 7 never gives more votes than n.º 1.

## Triaged out
* Listed in the header of `Law.Insolvencia.CIRE`.
-/

namespace Law.Insolvencia.CIRE

/-! ## 6. Voting rights (arts. 73, 212 n.ºs 2–3) -/

/-- One vote per euro or fraction (amount in cents).
Source: DL 53/2004 [anexo] art. 73 n.º 1 (vigor 2004-09-15) "Os créditos conferem um voto por cada
euro ou fracção …" -/
def votes73 (cents : Nat) : Nat := (cents + 99) / 100

/-- Secured credits for which the debtor is not personally liable: one vote per euro of the credit
or of the collateral, if lower.
Source: DL 53/2004 [anexo] art. 73 n.º 7 (vigor 2004-09-15) "os créditos com garantias reais pelos
quais o devedor não responda pessoalmente conferem um voto por cada euro do seu montante, ou do
valor do bem dado em garantia, se este for inferior." -/
def votes73n7 (claim collateral : Nat) : Nat := min claim collateral / 100

/-- Rounding "por cada euro ou fracção" makes votes sub-additive with a gain of at most one vote per
split: splitting a credit in two parts never loses votes and gains at most one. -/
theorem votes_split (a b : Nat) :
    votes73 (a + b) ≤ votes73 a + votes73 b ∧ votes73 a + votes73 b ≤ votes73 (a + b) + 1 := by
  unfold votes73; omega

/-- Splitting a credit into `n` parts gains at most `n − 1` votes. -/
theorem votes_split_list (cs : List Nat) :
    (cs.map votes73).sum ≤ votes73 cs.sum + (cs.length - 1) := by
  induction cs with
  | nil => simp [votes73]
  | cons c cs ih =>
    simp only [List.map_cons, List.sum_cons, List.length_cons]
    have := votes_split c cs.sum
    cases cs with
    | nil => simp [votes73]
    | cons d ds => simp only [List.length_cons] at ih ⊢; omega

/-- … and splitting into any number of parts never loses votes. -/
theorem votes_split_list_ge (cs : List Nat) : votes73 cs.sum ≤ (cs.map votes73).sum := by
  induction cs with
  | nil => simp [votes73]
  | cons c cs ih =>
    simp only [List.map_cons, List.sum_cons]
    have := (votes_split c cs.sum).1
    omega

/-- n.º 7 never gives more votes than the general rule. -/
theorem votes73n7_le (claim collateral : Nat) : votes73n7 claim collateral ≤ votes73 claim := by
  unfold votes73n7 votes73; omega

/-- Subordinated credits vote only on the insolvency plan.
Source: DL 53/2004 [anexo] art. 73 n.º 3 (vigor 2004-09-15) "Os créditos subordinados não conferem
direito de voto, excepto quando a deliberação da assembleia de credores incida sobre a aprovação
de um plano de insolvência." -/
def subVotes (isPlan : Bool) : Bool := isPlan

/-- A credit for plan voting: subordination grade (0 = not subordinated; 1…n = order of art. 48,
higher = lower in the hierarchy) and whether the plan modifies it. -/
structure VCredit where
  grade : Nat
  modified : Bool
  deriving DecidableEq, Repr

/-- Plan features relevant to 212 n.º 2 b). -/
structure PlanV where
  forgiven : Nat → Bool     -- grade fully forgiven
  valueToDebtor : Bool
  maxGrade : Nat

/-- 212 n.º 2 a): unmodified credits do not vote.
Source: DL 53/2004 [anexo] art. 212 n.º 2 a) (vigor 2022-04-11) "Os créditos que não sejam
modificados pela parte dispositiva do plano". -/
def loseA (c : VCredit) : Bool := !c.modified

/-- 212 n.º 2 b): subordinated credits of a grade lose the vote if all lower grades are fully
forgiven and the debtor/members receive no economic value.
Source: DL 53/2004 [anexo] art. 212 n.º 2 b) (vigor 2022-04-11) "Os créditos subordinados de
determinado grau, se o plano decretar o perdão integral de todos os créditos de graus
hierarquicamente inferiores e não atribuir qualquer valor económico ao devedor ou aos respectivos
sócios, associados ou membros, consoante o caso." -/
def loseB (p : PlanV) (c : VCredit) : Bool :=
  decide (1 ≤ c.grade) && !p.valueToDebtor &&
    (List.range (p.maxGrade + 1)).all (fun g => decide (g ≤ c.grade) || p.forgiven g)

/-- Voters after 212 n.º 3.
Source: DL 53/2004 [anexo] art. 212 n.º 3 (vigor 2022-04-11) "Cessa o disposto na alínea a) do
número anterior, se, por aplicação desse preceito, em conjugação com o da alínea b), todos os
créditos resultassem privados do direito de voto." -/
def voters (p : PlanV) (cs : List VCredit) : List VCredit :=
  let w := cs.filter (fun c => !(loseA c || loseB p c))
  if w = [] then cs.filter (fun c => !loseB p c) else w

/-- The lowest subordinated grade loses its vote merely because the debtor gets nothing, whatever
the plan does to it (the condition on "lower grades" is vacuous). -/
theorem lowest_grade_loses (p : PlanV) (c : VCredit) (h1 : 1 ≤ c.grade) (h2 : p.maxGrade ≤ c.grade)
    (hv : p.valueToDebtor = false) : loseB p c = true := by
  unfold loseB
  simp only [hv, Bool.not_false, Bool.and_true, Bool.and_eq_true, decide_eq_true_eq,
    List.all_eq_true, List.mem_range, Bool.or_eq_true]
  exact ⟨h1, fun g hg => Or.inl (by omega)⟩

/-- 212 n.º 3 guarantees someone votes as soon as there is a non-subordinated credit. -/
theorem n3_guarantee (p : PlanV) (cs : List VCredit) (c : VCredit) (hc : c ∈ cs)
    (h0 : c.grade = 0) :
    voters p cs ≠ [] := by
  unfold voters
  simp only
  split
  · intro e
    have : c ∈ cs.filter (fun c => !loseB p c) := by
      simp only [List.mem_filter]
      refine ⟨hc, ?_⟩
      simp [loseB, h0]
    rw [e] at this; simp at this
  · assumption

/-- … but not otherwise: if every credit is subordinated and the debtor gets nothing, n.º 3 does not
restore any vote, so no plan can be approved under 212 n.º 1. -/
theorem n3_gap :
    voters ⟨fun _ => true, false, 2⟩ [⟨1, true⟩, ⟨2, true⟩] = [] := by decide

end Law.Insolvencia.CIRE
