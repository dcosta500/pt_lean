import Law.Common
import Law.Prazos.Counting

/-!
# The calendar without the four holidays suspended from 2013 to 2015

## Formalized
* Lei 23/2012 [corpo] art. 10 n.º 1 (vigor 2013-10-01): Corpo de Deus, 5 October, 1 November and 1
  December stop being holidays from 1 January 2013 (`feriadoSuspenso`).
* Lei 7/2009 [anexo] art. 234 n.º 1 (vigor 2016-04-02): the four are holidays again.
* `calendario` is `pt` without them. A period that runs in 2013, 2014 or 2015 is counted with it.
  In the other years the two calendars are the same.

## Interpretations
* The four came back on 2 April 2016. None of them falls between 1 January and that day, so the
  suspension covers exactly the years 2013 to 2015.

## Findings
None.

## Left out
Municipal holidays, Carnaval and tolerância de ponto, as in `Law/Prazos/Counting.lean`.
-/

namespace Law.Prazos

/-- The holidays that did not count from 2013 to 2015: Corpo de Deus, 5 October, 1 November and 1
December. Source: Lei 23/2012 [corpo] art. 10 n.º 1 (vigor 2013-10-01). They are holidays again.
Source: Lei 7/2009 [anexo] art. 234 n.º 1 (vigor 2016-04-02). -/
def feriadoSuspenso (n : Nat) : Bool :=
  let d := Date.ofDays n
  decide (2013 ≤ d.y ∧ d.y ≤ 2015) &&
    (n == easter d.y + 60 || (d.m == 10 && d.d == 5) || (d.m == 11 && d.d == 1) ||
      (d.m == 12 && d.d == 1))

/-- The national calendar, without those holidays in 2013 to 2015. -/
def calendario : Cal :=
  { pt with hol := fun n => pt.hol n && !feriadoSuspenso n }

/-- Corpo de Deus was 19 June in 2014 and 26 May in 2016: only the second is a holiday. -/
example : calendario.hol (Date.toDays ⟨2014, 6, 19⟩) = false ∧
    calendario.hol (Date.toDays ⟨2016, 5, 26⟩) = true := by
  decide +kernel

/-- 1 December counts in 2012 and in 2016, and not in between. 8 December always counts. -/
example : [2012, 2013, 2014, 2015, 2016].map (fun y => calendario.hol (Date.toDays ⟨y, 12, 1⟩)) =
      [true, false, false, false, true] ∧
    calendario.hol (Date.toDays ⟨2014, 12, 8⟩) = true := by
  decide +kernel

end Law.Prazos
