import Law.Common

/-!
# DLR 16/2012/A — Azores social-support regime, batch 014

## Articles formalized
* [anexo] art. 109 (transitional deadline for registration in the SIADS): entities already constituted or already
  operating in the social-support sector have 120 days, counted from the date the SIADS starts operating, to
  register in it.

## Modelling choices and readings
* The start date of the SIADS is not fixed by the article; it is an input (`siadsStart`).
* Counting: the article says only "120 dias ... contados a partir da data de início de funcionamento". We read the
  days as calendar days and exclude the start day (general civil-law counting), so the last admissible day is
  `siadsStart + 120`. Postponement of a last day falling on a weekend or holiday is not stated and not modelled.
* Scope: "já constituídas ou que já operem" is read as a disjunction, judged at the SIADS start date; both facts
  are `Bool` inputs. Entities that are neither fall outside this transitional rule (the general registration
  rules elsewhere in the act apply; not modelled here).
* Compliance is decided on day numbers (`Law.Date.toDays`) so that it is exact and monotone.

## Findings
None.

## Left out
Consequences of missing the deadline (not stated in this article).
-/

namespace Law.Acts.DLR_16_2012_A.P014

open Law

/-- Source: DLR 16/2012/A [anexo] art. 109 (vigor 1900-01-01). Length of the transitional registration period, in days. -/
def registrationPeriodDays : Nat := 120

/-- Source: DLR 16/2012/A [anexo] art. 109 (vigor 1900-01-01). Entities covered: already constituted or already
operating in the social-support sector (at the SIADS start). -/
def covered (alreadyConstituted alreadyOperating : Bool) : Bool :=
  alreadyConstituted || alreadyOperating

/-- Source: DLR 16/2012/A [anexo] art. 109 (vigor 1900-01-01). Last day of the 120-day registration period,
counted from the SIADS start date (start day excluded). -/
def deadline (siadsStart : Date) : Date := siadsStart.addDays registrationPeriodDays

/-- Source: DLR 16/2012/A [anexo] art. 109 (vigor 1900-01-01). Whether a covered entity's registration on
`registeredOn` is within the transitional period (registration before the SIADS operates is impossible, so it
must fall on or after the start date and no later than 120 days after it). Non-covered entities: `none`. -/
def registeredInTime (alreadyConstituted alreadyOperating : Bool) (siadsStart registeredOn : Date) :
    Option Bool :=
  if covered alreadyConstituted alreadyOperating then
    some (decide (siadsStart.toDays ≤ registeredOn.toDays ∧
      registeredOn.toDays ≤ siadsStart.toDays + registrationPeriodDays))
  else none

/-- The rule does not apply to an entity that is neither constituted nor operating. -/
theorem not_covered_none (s r : Date) : registeredInTime false false s r = none := rfl

/-- Registering on the day the SIADS opens is always in time for a covered entity. -/
theorem start_day_ok (c o : Bool) (h : covered c o = true) (s : Date) :
    registeredInTime c o s s = some true := by
  simp [registeredInTime, h, registrationPeriodDays]

/-- Compliance is monotone: a covered entity that registered in time would also have been in time registering
earlier (but not before the start). -/
theorem earlier_still_ok (c o : Bool) (s r r' : Date)
    (h : registeredInTime c o s r = some true)
    (h1 : s.toDays ≤ r'.toDays) (h2 : r'.toDays ≤ r.toDays) :
    registeredInTime c o s r' = some true := by
  unfold registeredInTime at *
  split at h <;> simp_all
  omega

/-- Day 121 after the start is late. -/
theorem day_121_late (c o : Bool) (h : covered c o = true) (s r : Date)
    (hr : r.toDays = s.toDays + 121) : registeredInTime c o s r = some false := by
  simp [registeredInTime, h, registrationPeriodDays, hr]

end Law.Acts.DLR_16_2012_A.P014
