import Law.Common

/-!
# Lei 23/2006, art. 52.º-A and art. 53.º

Formalized: art. 52.º-A n.º 1 (deadline for the national student-associativism plan), art. 53.º (180-day
regulation deadline).

Modelling choices:
* Art. 53.º does not say when the 180 days start; the text in the database has no entry-into-force clause here,
  so the start date is a parameter (`start`).  Days are counted as calendar days with `Date.addDays`, and
  regulation "within" the period is read as on or before `start + 180`.
* Art. 52.º-A n.º 1 requires a portaria of the Government member responsible for youth, by the end of 2019.
  The plan is "created" by a portaria; whether a given act is such a portaria is an input.

Findings: none.  Left out: art. 52.º-A n.º 2 (annual information campaigns by the IPDJ).
-/

namespace Law.Acts.Lei_23_2006.P002

open Law

/-- Source: Lei 23/2006 [corpo] art. 52-A n.º 1 (vigor 2019-08-12). The plan is on time if created by a portaria of the youth Government member on or before 2019-12-31. -/
def planCreatedInTime (isPortariaOfYouthMember : Bool) (creation : Date) : Bool :=
  isPortariaOfYouthMember && creation ≤ ⟨2019, 12, 31⟩

/-- Source: Lei 23/2006 [corpo] art. 53 (vigor 1900-01-01). Regulation is on time if issued within 180 days counted from `start`. -/
def regulationInTime (start regulation : Date) : Bool :=
  start ≤ regulation && regulation ≤ start.addDays 180

/-- A creation on 2020-01-01 is late under art. 52.º-A n.º 1, whatever the form of act. -/
theorem plan_late_after_2019 (b : Bool) : planCreatedInTime b ⟨2020, 1, 1⟩ = false := by
  cases b <;> decide

/-- Regulation on the 180th day is in time; on the 181st it is not (for a start of 2006-06-23). -/
theorem regulation_boundary :
    regulationInTime ⟨2006, 6, 23⟩ (Date.addDays ⟨2006, 6, 23⟩ 180) = true ∧
    regulationInTime ⟨2006, 6, 23⟩ (Date.addDays ⟨2006, 6, 23⟩ 181) = false := by decide

end Law.Acts.Lei_23_2006.P002
