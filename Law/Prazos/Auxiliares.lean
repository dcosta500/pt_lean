import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Acts done, or still missing, at the end of a period

Definitions shared by the modules of `Law/Acts/`. They codify no article by themselves: the module
that uses them quotes the article that sets the period.

## Formalized
* An act not yet done is only missing when its last day has passed (`emFalta`).
* An act done by the last of `n` working days (`dentroDeDiasUteis`; `dentroDeUteis` over day
  numbers).

## Interpretations
* A period in working days ends on its last working day, and not on the weekend or holiday that
  follows it. So the working days are counted up to the day before the act, and must be fewer than
  `n`. To count them up to the act and ask for `n` at most is wrong: a Saturday adds nothing to that
  count, so an act of the day after the end would still pass.
* With `n = 0` there is no day for the act.
* The calendar is a predicate of working days over day numbers: `C.biz` for a calendar `C`, and
  `porData` or `semFeriados` for the modules that decide the day, or the holiday, by date.
* `dentroDeDiasUteis` accepts an act done before the period starts. A module where that makes no
  sense adds the condition.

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

/-- The number of days of kind `util` after day `a` and up to day `b`. -/
def uteisEntre (util : Nat → Bool) (a b : Nat) : Nat :=
  (List.range (b - a)).countP fun i => util (a + 1 + i)

/-- `dentroDeDiasUteis` over day numbers (`Date.toDays`). -/
def dentroDeUteis (util : Nat → Bool) (inicio n ato : Nat) : Bool :=
  decide (uteisEntre util inicio (ato - 1) < n)

/-- The act was done by the last of `n` working days after `inicio`: fewer than `n` of them ended
before the day of the act. -/
def dentroDeDiasUteis (util : Nat → Bool) (inicio : Date) (n : Nat) (ato : Date) : Bool :=
  dentroDeUteis util inicio.toDays n ato.toDays

/-- The working days of a module that decides them by date. -/
def porData (util : Date → Bool) (d : Nat) : Bool := util (Date.ofDays d)

/-- Monday to Friday, without the holidays that a module decides by date. -/
def semFeriados (feriado : Date → Bool) (d : Nat) : Bool := bizW d && !feriado (Date.ofDays d)

/-- Whoever acts earlier is never worse off. -/
theorem mais_cedo_tambem_dentro (util : Nat → Bool) (inicio n : Nat) {a b : Nat} (h : a ≤ b)
    (hb : dentroDeUteis util inicio n b = true) : dentroDeUteis util inicio n a = true := by
  simp only [dentroDeUteis, decide_eq_true_eq] at *
  have hs : List.Sublist (List.range (a - 1 - inicio)) (List.range (b - 1 - inicio)) :=
    List.range_sublist.mpr (by omega)
  exact Nat.lt_of_le_of_lt hs.countP_le hb

/-- Ten working days from Friday, 30 October 2026, end on Friday, 13 November. Neither Saturday
the 14th nor Sunday the 15th is still within them. -/
example : [13, 14, 15].map (fun d =>
    dentroDeDiasUteis calendario.biz ⟨2026, 10, 30⟩ 10 ⟨2026, 11, d⟩) = [true, false, false] := by
  decide +kernel

/-- The calendar decided by date gives the same: from Tuesday, 6 January 2026, three working days
end on Friday the 9th. -/
example : [9, 10].map (fun d =>
      dentroDeDiasUteis (semFeriados fun _ => false) ⟨2026, 1, 6⟩ 3 ⟨2026, 1, d⟩) = [true, false] ∧
    [9, 10].map (fun d => dentroDeDiasUteis (porData fun t => decide (t.weekday < 5))
      ⟨2026, 1, 6⟩ 3 ⟨2026, 1, d⟩) = [true, false] := by
  decide +kernel

end Law.Prazos
