import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Acts done, or still missing, at the end of a period

Definitions shared by the modules of `Law/Acts/`. The module that uses them quotes the article that
sets the period; here are only the rules on how it ends.

## Formalized
* An act not yet done is only missing when its last day has passed (`emFalta`).
* An act done by the last of `n` working days (`dentroDeDiasUteis`; `dentroDeUteis` over day
  numbers).
* An act within some months of an event (`atoEmMeses`), an act in court by the end of a period
  (`ateFimEmJuizo`), and the end of a period in months of the registry (`fimNoRegisto`).
* The last day itself, once passed: in court (`passaFimEmJuizo`) and in the registry
  (`passaFimNoRegisto`).
* The last day of a period in days: consecutive (`fimDoPrazo`) or working ones, in an
  administrative procedure (`fimDiasUteis`).
* The last day of a period of the civil procedure, in days (`fimProcessual`).
* The end of a period for an act before a service closed on Saturdays (`passaFimDiaUtil`), and the
  last of `n` consecutive days of such a period (`fimDiasSeguidos`).
* More than some months, for a time given in months and days (`maisDeMeses`).

## Interpretations
* A period in working days ends on its last working day, and not on the weekend or holiday that
  follows it. So the working days are counted up to the day before the act, and must be fewer than
  `n`. To count them up to the act and ask for `n` at most is wrong: a Saturday adds nothing to that
  count, so an act of the day after the end would still pass.
* With `n = 0` there is no day for the act.
* The calendar is a predicate of working days over day numbers: `C.biz` for a calendar `C`, and
  `porData` or `semFeriados` for the modules that decide the day, or the holiday, by date.
* `dentroDeDiasUteis` accepts an act done before the period starts. A module where that makes no
  sense adds the condition. `atoEmMeses` does not accept it: the act comes on or after the event.
* In court the judicial holidays count as Sundays (`ateFimEmJuizo`, `passaFimEmJuizo`), and a
  Saturday does not move the end. In the registry a Saturday moves it (`fimNoRegisto`,
  `passaFimNoRegisto`).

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

/-- The last of `dias` consecutive days after `inicio`, for an act; an end on a Sunday or holiday
passes to the next working day.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def fimDoPrazo (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (ccEnd calendario inicio.toDays dias)

/-- The last of `dias` working days after `inicio`, in an administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). -/
def fimDiasUteis (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false inicio.toDays dias)

/-- The end of a period for an act before a service: from a day on which it is closed (Saturday,
Sunday or holiday) it passes to the next working day.
Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def passaFimDiaUtil (fim : Date) : Date := Date.ofDays (roll calendario.opn fim.toDays)

/-- The last of `dias` consecutive days after `inicio`, in an administrative procedure whose period
the act does not count in working days. The end passes as in `passaFimDiaUtil`.
Source: DL 4/2015 [anexo] art. 87 b), f) (vigor 1900-01-01). -/
def fimDiasSeguidos (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario true inicio.toDays dias)

/-- Source: Lei 41/2013 [anexo] art. 138 n.ºs 1 e 2 (vigor 1900-01-01). Last day of a period of
`dias` days after `inicio`, without the three days with a fine of CPC art. 139 n.º 5, which RCP art.
40 keeps out of payments. -/
def fimProcessual (urgente : Bool) (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpcEnd calendario urgente inicio.toDays dias)

/-- `x` is within the `n` months that follow the event of day `d`, for an act: the end passes from a
Sunday or holiday to the next working day. Source: DL 47344/1966 [anexo] art. 279 c), e) (vigor
1900-01-01). -/
def atoEmMeses (d : Date) (n : Nat) (x : Date) : Bool :=
  decide (d ≤ x) && decide (x ≤ passaFim (addMonths d n))

/-- The end of a period for an act in court, passed from a Sunday, a holiday or a day of the
judicial holidays to the next day that is none of them.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def passaFimEmJuizo (fim : Date) : Date := Date.ofDays (ccEndJuizo calendario fim.toDays 0)

/-- `x` is not later than the end `fim` of a period for an act in court. The end passes from a
Sunday, a holiday or a day of the judicial holidays to the next day that is none of them.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def ateFimEmJuizo (fim x : Date) : Bool :=
  decide (x.toDays ≤ ccEndJuizo calendario fim.toDays 0)

/-- An act no later than the last day of the period, before any passing, is in time. -/
theorem ateFimEmJuizo_of_le (fim x : Date) (h : x.toDays ≤ fim.toDays) :
    ateFimEmJuizo fim x = true := by
  simp only [ateFimEmJuizo, ccEndJuizo, decide_eq_true_eq]
  exact Nat.le_trans h (roll_ge _ _)

theorem ateFimEmJuizo_self (d : Date) : ateFimEmJuizo d d = true :=
  ateFimEmJuizo_of_le d d (Nat.le_refl _)

/-- The end of a period of the commercial registry, passed from a Saturday, Sunday or holiday to the
next working day. Source: DL 224/1984 [decreto] art. 155 n.º 3 (vigor 2013-09-01), through DL
403/1986 [anexo] art. 115 (vigor 1990-01-01). -/
def passaFimNoRegisto (fim : Date) : Date := passaFimDiaUtil fim

/-- Last day of a period of `n` months for an act of the commercial registry or before it, passed to
the next working day. Source: DL 224/1984 [decreto] art. 155 n.º 3 (vigor 2013-09-01), through DL
403/1986 [anexo] art. 115 (vigor 1990-01-01). -/
def fimNoRegisto (d : Date) (n : Nat) : Date :=
  passaFimNoRegisto (addMonths d n)

/-- More than `limite` months, for a time given as whole months and the days beyond them. -/
def maisDeMeses (limite meses dias : Nat) : Bool :=
  decide (limite < meses) || (meses == limite && decide (0 < dias))

/-- A longer period ends on a later day. -/
theorem addMonths_lt (t : Date) {a b : Nat} (h : a < b) : addMonths t a < addMonths t b := by
  have dim : ∀ y m, min t.d (Date.daysInMonth y m) ≤ 31 := by
    intro y m
    unfold Date.daysInMonth
    (repeat' split) <;> omega
  show Date.key _ < Date.key _
  simp only [addMonths, Date.key]
  have h1 := dim (t.y + (t.m - 1 + a) / 12) ((t.m - 1 + a) % 12 + 1)
  generalize min t.d (Date.daysInMonth _ _) = x at h1 ⊢
  generalize min t.d (Date.daysInMonth _ _) = z
  omega

/-- The three ends differ. One month from Thursday, 26 November 2026, ends on Saturday, 26 December:
an act stays on that day, the registry goes to Monday the 28th, and the court to 4 January, after
the judicial holidays. -/
example : [26, 27].map (fun d => atoEmMeses ⟨2026, 11, 26⟩ 1 ⟨2026, 12, d⟩) = [true, false] ∧
    fimNoRegisto ⟨2026, 11, 26⟩ 1 = ⟨2026, 12, 28⟩ ∧
    [4, 5].map (fun d => ateFimEmJuizo (addMonths ⟨2026, 11, 26⟩ 1) ⟨2027, 1, d⟩) =
      [true, false] ∧
    passaFimEmJuizo ⟨2026, 12, 26⟩ = ⟨2027, 1, 4⟩ := by
  decide +kernel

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
