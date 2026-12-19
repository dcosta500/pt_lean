import Law.Common

/-!
# Lei 174/1999 (Lei do Serviço Militar) — art. 61 (Regulamentação e entrada em vigor)

Articles formalized:
- art. 61 n.º 1: the law enters into force on the date the regulating diploma starts to apply.
- art. 61 n.º 2: the regulation is approved by decreto-lei, published within at most 90 days.

Modelling choices and readings:
- The regulation's start of application is an input (`Option Date`; `none` = not yet in force).
- n.º 2 does not say from when the 90 days run. We read it as counting from the publication of this law
  (Diário da República n.º 221/1999, Série I-A de 1999-09-21, as shown in the DB header), in calendar days.
  The trigger date is a parameter of `regulationDeadline`; `lawPublication` is that reading's default.
- Note (not a finding): n.º 2 attaches no consequence to missing the deadline, and n.º 1 ties entry into force
  only to the regulation's start of application, so a late regulation still brings the law into force
  (by construction, `entryIntoForce` does not depend on `regulationCompliant`).

Findings: none.
Left out: nothing.
-/

namespace Law.Acts.Lei_174_1999.P014

open Law

/-- Source: Lei 174/1999 [corpo] art. 61 n.º 1 (vigor 1900-01-01). Entry-into-force date of the law: the date
the regulating diploma starts to apply (`none` while it has not started). -/
def entryIntoForce (regulationStart : Option Date) : Option Date := regulationStart

/-- Source: Lei 174/1999 [corpo] art. 61 n.º 1 (vigor 1900-01-01). The law is in force on `t` iff the
regulating diploma has started to apply on or before `t`. -/
def inForceOn (regulationStart : Option Date) (t : Date) : Bool :=
  match entryIntoForce regulationStart with
  | some s => decide (s ≤ t)
  | none => false

/-- Publication date of Lei 174/1999 (DR n.º 221/1999, Série I-A, 1999-09-21), from the DB header;
used as the assumed start of the 90-day period of art. 61 n.º 2. -/
def lawPublication : Date := ⟨1999, 9, 21⟩

/-- Source: Lei 174/1999 [corpo] art. 61 n.º 2 (vigor 1900-01-01). Maximum period for publishing the
regulating decreto-lei: 90 days. -/
def regulationPeriodDays : Nat := 90

/-- Source: Lei 174/1999 [corpo] art. 61 n.º 2 (vigor 1900-01-01). Last day for publishing the regulating
decreto-lei, counted from the trigger date `start` (read as the law's publication). -/
def regulationDeadline (start : Date := lawPublication) : Date :=
  start.addDays regulationPeriodDays

/-- Source: Lei 174/1999 [corpo] art. 61 n.º 2 (vigor 1900-01-01). The regulation complies with n.º 2 iff it is
approved by decreto-lei and published no later than the deadline. -/
def regulationCompliant (byDecretoLei : Bool) (publishedOn : Date) (start : Date := lawPublication) : Bool :=
  byDecretoLei && decide (publishedOn ≤ regulationDeadline start)

/-- Under the reading that the period runs from the law's publication, the deadline is 1999-12-20. -/
theorem deadline_value : regulationDeadline = ⟨1999, 12, 20⟩ := by decide +kernel

/-- Without a regulation in force, the law is never in force (n.º 1 has no fallback date). -/
theorem never_in_force_without_regulation (t : Date) : inForceOn none t = false := rfl

/-- Once in force, the law stays in force (monotone in time). -/
theorem inForce_monotone (r : Option Date) (t u : Date) (h : t ≤ u) :
    inForceOn r t = true → inForceOn r u = true := by
  cases r with
  | none => simp [inForceOn, entryIntoForce]
  | some s =>
    simp only [inForceOn, entryIntoForce, decide_eq_true_eq]
    intro hs
    show s.key ≤ u.key
    exact Nat.le_trans hs h

end Law.Acts.Lei_174_1999.P014
