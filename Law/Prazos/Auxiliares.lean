import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Acts done, or still missing, at the end of a period

Definitions shared by the modules of `Law/Acts/`. They codify no article by themselves: the module
that uses them quotes the article that sets the period.

## Formalized
* An act not yet done is only missing when its last day has passed (`emFalta`).
* The last of `n` working days (`limiteDiasUteis`), and an act done by then (`dentroDeDiasUteis`).

## Interpretations
* A period in working days ends on its last working day, and not on the weekend or holiday that
  follows it. To count the working days between the two dates and ask for `n` at most is wrong: a
  Saturday adds nothing to that count, so an act of the day after the end would still pass.
* The calendar is a parameter over day numbers: `calendario.biz` is the national one.
* `dentroDeDiasUteis` asks nothing about an act done before the period starts. A module where that
  makes no sense adds the condition.

## Findings
None.

## Left out
Tolerância de ponto: for a period of the Código do Procedimento Administrativo with one there is
`cpaEnd`.
-/

namespace Law.Prazos

/-- On the day `hoje`, the last day has passed and the act was not done by it. -/
def emFalta (limite hoje : Date) (ato : Option Date) : Bool :=
  decide (limite < hoje) && !(ato.any fun a => decide (a ≤ limite))

/-- Nothing is missing until the last day has passed. -/
theorem nada_em_falta_no_prazo (limite hoje : Date) (ato : Option Date) (h : ¬ limite < hoje) :
    emFalta limite hoje ato = false := by
  simp [emFalta, h]

/-- The last of `n` working days after `inicio`, which is not counted. -/
def limiteDiasUteis (util : Nat → Bool) (inicio : Date) (n : Nat) : Date :=
  Date.ofDays (addC util inicio.toDays n)

/-- The act was done by the last of `n` working days after `inicio`. -/
def dentroDeDiasUteis (util : Nat → Bool) (inicio : Date) (n : Nat) (ato : Date) : Bool :=
  decide (ato ≤ limiteDiasUteis util inicio n)

/-- Whoever acts earlier is never worse off. -/
theorem mais_cedo_tambem_dentro (util : Nat → Bool) (inicio : Date) (n : Nat) {a b : Date}
    (h : a ≤ b) (hb : dentroDeDiasUteis util inicio n b = true) :
    dentroDeDiasUteis util inicio n a = true := by
  simp only [dentroDeDiasUteis, decide_eq_true_eq] at *
  exact Nat.le_trans h hb

/-- Ten working days from Friday, 30 October 2026, end on Friday, 13 November. Saturday is late. -/
example : limiteDiasUteis calendario.biz ⟨2026, 10, 30⟩ 10 = ⟨2026, 11, 13⟩ ∧
    dentroDeDiasUteis calendario.biz ⟨2026, 10, 30⟩ 10 ⟨2026, 11, 13⟩ = true ∧
    dentroDeDiasUteis calendario.biz ⟨2026, 10, 30⟩ 10 ⟨2026, 11, 14⟩ = false := by
  decide +kernel

end Law.Prazos
