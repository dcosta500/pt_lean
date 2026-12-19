import Law.Common

/-!
# DRR 7/2018/M — Orgânica da Vice-Presidência do Governo (Madeira), batch 007

Formalized:
* [anexo] art. 10 and art. 11 — which VP services each adjunct regional directorate coordinates
  (DRAFIN: arts. 12.º a 16.º and 18.º a 20.º; DRAE: arts. 17.º, 21.º and 22.º), and the grade of
  their head ("equiparado a cargo de direção superior de 1.º grau").
* [anexo6] art. 3 n.º 1 — the DRAE head is a "cargo de direção superior de 1.º grau"; checked
  against [anexo] art. 11 n.º 3.
* [anexo] art. 31 — the organic statute of the restructured service (art. 28.º n.º 3, AT-RAM) is
  approved within 45 days of entry into force. Entry into force is "no dia seguinte ao da sua
  publicação" ([decreto] art. 3); publication is 2018-05-14 (DR n.º 92/2018, header of the act).
  The day of entry into force is not counted (start-day excluded), giving 2018-06-29.

Theorems:
* `coordination_partition`: every service article 12.º–22.º of Secção I/II is coordinated by
  exactly one adjunct directorate; the two lists neither overlap nor leave a gap.
* `heads_same_grade`: art. 11 n.º 3 and anexo6 art. 3 n.º 1 agree on the grade of the DRAE head.

Notes (not findings):
* art. 11 n.º 3 says "equiparado a cargo de direção superior de 1.º grau" while anexo6 art. 3 n.º 1
  says "cargo de direção superior de 1.º grau"; the grade is the same, only the wording differs.
* The mission/head-grade articles 12.º–22.º are triaged as organisational; anexo6 art. 5 points to a
  map that the DB gives only as "(ver documento original)" (data-gap).
-/

namespace Law.Acts.DRR_7_2018_M.P007

open Law

/-- The two adjunct regional directorates of the VP. -/
inductive Adjunct | DRAFIN | DRAE
  deriving DecidableEq, Repr

/-- Source: DRR 7/2018/M [anexo] art. 10 n.º 1 (vigor 1900-01-01). DRAFIN coordinates the services whose articles are numbered twelve to sixteen and eighteen to twenty. -/
def drafinCoordinates (art : Nat) : Bool :=
  (12 ≤ art && art ≤ 16) || (18 ≤ art && art ≤ 20)

/-- Source: DRR 7/2018/M [anexo] art. 11 n.º 1 (vigor 1900-01-01). DRAE coordinates the services whose articles are numbered seventeen, twenty-one and twenty-two. -/
def draeCoordinates (art : Nat) : Bool :=
  art == 17 || art == 21 || art == 22

/-- Grades of direção superior. -/
inductive Grade | superior1 | superior2
  deriving DecidableEq, Repr

/-- Source: DRR 7/2018/M [anexo] art. 10 n.º 3 (vigor 1900-01-01). DRAFIN head: Diretor Regional Adjunto, equated to direção superior 1.º grau.
    Source: DRR 7/2018/M [anexo] art. 11 n.º 3 (vigor 1900-01-01). DRAE head: Diretor Regional Adjunto, equated to direção superior 1.º grau. -/
def headGradeVP : Adjunct → Grade
  | .DRAFIN => .superior1
  | .DRAE => .superior1

/-- Source: DRR 7/2018/M [anexo6] art. 3 n.º 1 (vigor 1900-01-01). Grade of the DRAE head in the DRAE organic statute (Anexo C). -/
def draeHeadGradeAnexoC : Grade := .superior1

/-- Source: DRR 7/2018/M [anexo6] art. 3 n.º 2 (vigor 1900-01-01). The DRAE head may delegate or subdelegate powers "nos termos da lei" (legality left as input). -/
def mayDelegate (permittedByLaw : Bool) : Bool := permittedByLaw

/-- Every service article 12–22 is coordinated by exactly one adjunct directorate. -/
theorem coordination_partition :
    ∀ a, 12 ≤ a → a ≤ 22 → (drafinCoordinates a != draeCoordinates a) = true := by
  intro a h1 h2
  have : a = 12 ∨ a = 13 ∨ a = 14 ∨ a = 15 ∨ a = 16 ∨ a = 17 ∨ a = 18 ∨ a = 19 ∨ a = 20 ∨
      a = 21 ∨ a = 22 := by omega
  rcases this with h|h|h|h|h|h|h|h|h|h|h <;> subst h <;> decide

/-- Neither directorate coordinates anything outside arts. 12–22. -/
theorem coordination_within_range :
    ∀ a, (drafinCoordinates a || draeCoordinates a) = true → 12 ≤ a ∧ a ≤ 22 := by
  intro a h
  simp [drafinCoordinates, draeCoordinates] at h
  omega

/-- Art. 11 n.º 3 and Anexo C art. 3 n.º 1 agree on the DRAE head's grade. -/
theorem heads_same_grade : headGradeVP .DRAE = draeHeadGradeAnexoC := rfl

/-- Source: DRR 7/2018/M [decreto] art. 3 (vigor 1900-01-01). Entry into force: the day after publication (published 2018-05-14). -/
def publication : Date := ⟨2018, 5, 14⟩

def entryIntoForce : Date := publication.addDays 1

/-- Source: DRR 7/2018/M [anexo] art. 31 (vigor 1900-01-01). The organic statute of the restructured service (AT-RAM) must be approved within 45 days of entry into force (start day excluded). -/
def approvalDeadline (entry : Date) : Date := entry.addDays 45

/-- Source: DRR 7/2018/M [anexo] art. 31 (vigor 1900-01-01). Approval on date `d` is timely iff it is not after the deadline. -/
def approvalTimely (entry d : Date) : Bool := decide (d ≤ approvalDeadline entry)

theorem entryIntoForce_eq : entryIntoForce = ⟨2018, 5, 15⟩ := by decide +kernel

theorem approvalDeadline_eq : approvalDeadline entryIntoForce = ⟨2018, 6, 29⟩ := by decide +kernel

end Law.Acts.DRR_7_2018_M.P007
