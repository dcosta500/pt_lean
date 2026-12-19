import Law.Common

/-!
# DL 448/1979 (Estatuto da Carreira Docente Universitária) — art. 84

Articles formalized:
* art. 84 n.º 1 — catedráticos + associados de carreira must be between 50 % and 70 % of all career
  professors of each higher-education institution (`instCompliant`).
* art. 84 n.º 2 — non-compliant institutions must open competitions progressively (`mustOpenCompetitions`).
* art. 84 n.º 3 — the same band applies "tendencialmente" to each organic unit (`unitTarget`).
* art. 84 n.º 5 — A3ES takes compliance into account in evaluation/accreditation (`a3esConsiders`).

Modelling choices:
* Career professors are the three categories of art. 2 (DL 448/1979 [corpo] art. 2, vigor 2009-09-01):
  catedrático, associado, auxiliar (d) and e) revoked). The total is their sum.
* The band is checked exactly in integers: `2·(cat+assoc) ≥ total` and `10·(cat+assoc) ≤ 7·total`,
  both bounds inclusive ("entre 50 % e 70 %").
* "tendencialmente" (n.º 3) is a soft target: unit-level compliance is computed, but whether a unit's
  deviation is excused is a named judgment input.
* n.º 4 only lists criteria (best practices, size by students, graduates, programmes, scientific
  capacity) for the fixing under Lei 62/2007 art. 120 n.º 1; it is wholly evaluative and is not encoded.

Theorems:
* `units_compliant_imply_institution` — if every organic unit is inside the band, so is the institution
  (the band is convex), so n.º 3 is stricter than n.º 1; `institution_not_implies_units` — the converse fails.
* `single_professor_infeasible` / `feasible_from_two` — with exactly one career professor the band can
  never be met; with two or more it always can. Note (not a finding): an institution with a single
  career professor is unrealistic, and for units n.º 3 is only "tendencial".
* `empty_vacuous` — with no career professors the band holds vacuously.

Findings: none.
-/

namespace Law.Acts.DL_448_1979.P014

/-- Career teaching staff of an institution or organic unit, by category (art. 2 a)–c)). -/
structure CareerStaff where
  catedraticos : Nat
  associados : Nat
  auxiliares : Nat
  deriving Repr, DecidableEq

/-- Total of career professors (art. 2 a)–c)). -/
def CareerStaff.total (s : CareerStaff) : Nat := s.catedraticos + s.associados + s.auxiliares

/-- Catedráticos + associados de carreira. -/
def CareerStaff.upper (s : CareerStaff) : Nat := s.catedraticos + s.associados

/-- Sum of two staff counts (e.g. two organic units). -/
def CareerStaff.add (a b : CareerStaff) : CareerStaff :=
  ⟨a.catedraticos + b.catedraticos, a.associados + b.associados, a.auxiliares + b.auxiliares⟩

/-- Source: DL 448/1979 [corpo] art. 84 n.º 1 (vigor 2009-09-01). Catedráticos + associados de carreira between 50 % and 70 % (inclusive) of all career professors. -/
def inBand (s : CareerStaff) : Bool :=
  decide (s.total ≤ 2 * s.upper) && decide (10 * s.upper ≤ 7 * s.total)

/-- Source: DL 448/1979 [corpo] art. 84 n.º 1 (vigor 2009-09-01). Institution-level compliance with the 50–70 % band. -/
def instCompliant (inst : CareerStaff) : Bool := inBand inst

/-- Source: DL 448/1979 [corpo] art. 84 n.º 2 (vigor 2009-09-01). A non-compliant institution must open the competitions that progressively ensure the band. -/
def mustOpenCompetitions (inst : CareerStaff) : Bool := !instCompliant inst

/-- Source: DL 448/1979 [corpo] art. 84 n.º 3 (vigor 2009-09-01). The band applies "tendencialmente" to each organic unit: a unit meets the target if it is in the band or its deviation is judged acceptable. -/
def unitTarget (unit : CareerStaff) (deviationAcceptable : Bool) : Bool :=
  inBand unit || deviationAcceptable

/-- Source: DL 448/1979 [corpo] art. 84 n.º 5 (vigor 2009-09-01). A3ES evaluation/accreditation takes into account compliance with n.º 1–4 (institution band and per-unit target). -/
def a3esConsiders (inst : CareerStaff) (units : List (CareerStaff × Bool)) : Bool :=
  instCompliant inst && units.all (fun u => unitTarget u.1 u.2)

theorem inBand_iff (s : CareerStaff) :
    inBand s = true ↔ s.total ≤ 2 * s.upper ∧ 10 * s.upper ≤ 7 * s.total := by
  simp [inBand]

/-- The band is convex: two compliant units add up to a compliant aggregate. -/
theorem inBand_add (a b : CareerStaff) (ha : inBand a = true) (hb : inBand b = true) :
    inBand (a.add b) = true := by
  rw [inBand_iff] at *
  simp only [CareerStaff.total, CareerStaff.upper, CareerStaff.add] at *
  omega

def sumStaff : List CareerStaff → CareerStaff
  | [] => ⟨0, 0, 0⟩
  | u :: us => u.add (sumStaff us)

/-- If every organic unit is inside the band, the institution (sum of units) is too. -/
theorem units_compliant_imply_institution (units : List CareerStaff)
    (h : ∀ u ∈ units, inBand u = true) : instCompliant (sumStaff units) = true := by
  induction units with
  | nil => decide
  | cons u us ih =>
    exact inBand_add u (sumStaff us) (h u (by simp))
      (ih (fun v hv => h v (by simp [hv])))

/-- The converse fails: a compliant institution can contain non-compliant units. -/
theorem institution_not_implies_units :
    instCompliant (sumStaff [⟨1, 0, 0⟩, ⟨0, 0, 1⟩]) = true ∧
    inBand ⟨1, 0, 0⟩ = false ∧ inBand ⟨0, 0, 1⟩ = false := by decide

/-- With exactly one career professor, the 50–70 % band can never be met. -/
theorem single_professor_infeasible (s : CareerStaff) (h : s.total = 1) : inBand s = false := by
  cases hb : inBand s with
  | false => rfl
  | true =>
    rw [inBand_iff] at hb
    simp only [CareerStaff.total, CareerStaff.upper] at *
    omega

/-- With two or more career professors, some split of categories meets the band. -/
theorem feasible_from_two (n : Nat) (h : 2 ≤ n) :
    inBand ⟨(n + 1) / 2, 0, n - (n + 1) / 2⟩ = true := by
  rw [inBand_iff]
  simp only [CareerStaff.total, CareerStaff.upper]
  omega

/-- With no career professors the band holds vacuously. -/
theorem empty_vacuous : inBand ⟨0, 0, 0⟩ = true := by decide

end Law.Acts.DL_448_1979.P014
