import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 23/2006, art. 52.º-A and art. 53.º

## Formalized
Art. 52.º-A n.º 1 (deadline for the national student-associativism plan) and art. 53.º (180-day
regulation deadline), with its start in art. 55.º n.º 1.

## Modelling choices and readings
* Art. 53.º does not say when the 180 days start.  They are read from the entry into force,
  24 June 2006 (art. 55.º n.º 1: the day after the publication of 23 June), and end on 21 December.
  The other reading counts from the publication and ends on 20 December.
* The 180 days are consecutive, and an end on a Sunday or holiday of the national calendar passes
  (Código Civil, arts. 279 e) and 296).  The other reading is the CPA one, art. 87, in working days.
  A regulation issued before the period starts is not late.
* Art. 52.º-A n.º 1 requires a portaria of the Government member responsible for youth, by the end
  of 2019.  The plan is "created" by a portaria; whether a given act is such a portaria is an input.

## Findings
None.

## Left out
Art. 52.º-A n.º 2 (annual information campaigns by the IPDJ).
-/

namespace Law.Acts.Lei_23_2006.P002

open Law Law.Prazos

/-- Source: Lei 23/2006 [corpo] art. 52-A n.º 1 (vigor 2019-08-12). The plan is on time if created by a portaria of the youth Government member on or before 2019-12-31. -/
def planCreatedInTime (isPortariaOfYouthMember : Bool) (creation : Date) : Bool :=
  isPortariaOfYouthMember && creation ≤ ⟨2019, 12, 31⟩

/-- Source: Lei 23/2006 [corpo] art. 55 n.º 1 (vigor 1900-01-01). The law enters into force on the
day after its publication of 2006-06-23. -/
def entradaEmVigor : Date := ⟨2006, 6, 24⟩

/-- Source: Lei 23/2006 [corpo] art. 53 (vigor 1900-01-01). Regulation is on time if issued within
180 days of the entry into force. -/
def regulationInTime (regulation : Date) : Bool :=
  regulation ≤ fimDoPrazo entradaEmVigor 180

/-- A creation on 2020-01-01 is late under art. 52.º-A n.º 1, whatever the form of act. -/
theorem plan_late_after_2019 (b : Bool) : planCreatedInTime b ⟨2020, 1, 1⟩ = false := by
  cases b <;> decide

/-- The 180 days end on Thursday, 21 December 2006: that day is in time and the next is not. -/
theorem regulation_boundary :
    regulationInTime ⟨2006, 12, 21⟩ = true ∧ regulationInTime ⟨2006, 12, 22⟩ = false := by
  decide +kernel

end Law.Acts.Lei_23_2006.P002
