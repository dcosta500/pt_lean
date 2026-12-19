import Law.Common

/-!
# Decreto-Lei n.º 137/2019, batch 014

## Articles formalized
Art. 82 (120-day deadline to publish the regulating legislation; old regulation continues to apply, with the
necessary adaptations, until it is published).

## Modelling choices and readings
* The deadline runs from the decree-law's entry into force, taken from art. 84 («entra em vigor no dia 1 de janeiro
  de 2020»), defined locally as `entryIntoForce`. The 120 days are counted as elapsed calendar days with
  `Date.addDays` (the starting day not counted), so the last day is 2020-04-30 (`regulationDeadline_eq`).
* N.º 1 is a duty on the regulator with no consequence stated for missing it. N.º 2 ties the transitional regime to
  actual publication, not to the deadline: `applicableRegulation` picks the old regulation strictly before the
  publication date (or forever if never published) and the new one from that date on.
* "Com as necessárias adaptações" is left to judgment and not modelled beyond the label `old`.

## Theorems
* `regulation_always_applies`: there is never a date without applicable regulation (by construction of n.º 2).
* `late_publication_keeps_old`: a publication after the deadline leaves the old regulation applicable past the
  deadline; the deadline's expiry alone does not end the transitional regime. This is a note on how the article
  works, not a finding.

## Findings
None.
-/

namespace Law.Acts.DL_137_2019.P014

open Law

/-- Source: DL 137/2019 [decreto] art. 84 (vigor 1900-01-01). Entry into force on 1 January 2020. -/
def entryIntoForce : Date := ⟨2020, 1, 1⟩

/-- Source: DL 137/2019 [decreto] art. 82 n.º 1 (vigor 1900-01-01). Length of the period to publish the regulating
legislation, in days. -/
def regulationPeriodDays : Nat := 120

/-- Source: DL 137/2019 [decreto] art. 82 n.º 1 (vigor 1900-01-01). Last day to publish the regulating legislation:
120 days after entry into force. -/
def regulationDeadline : Date := entryIntoForce.addDays regulationPeriodDays

/-- Source: DL 137/2019 [decreto] art. 82 n.º 1 (vigor 1900-01-01). Whether a publication on date `pub` complies
with the 120-day duty. -/
def publishedOnTime (pub : Date) : Bool := decide (pub ≤ regulationDeadline)

/-- Which regulation applies on a date. -/
inductive Regulation where
  | old  -- regulation in force before the decree-law, "com as necessárias adaptações"
  | new  -- the regulating legislation required by art. 82 n.º 1
  deriving DecidableEq, Repr

/-- Source: DL 137/2019 [decreto] art. 82 n.º 2 (vigor 1900-01-01). Regulation applicable on date `t`, given the
publication date of the new regulating legislation (`none` if not yet published): the old one until publication. -/
def applicableRegulation (pub : Option Date) (t : Date) : Regulation :=
  match pub with
  | none => .old
  | some p => if t < p then .old else .new

theorem regulationDeadline_eq : regulationDeadline = ⟨2020, 4, 30⟩ := by decide +kernel

/-- N.º 2 leaves no gap: at every date exactly one regulation applies, and the new one only once published. -/
theorem regulation_always_applies (pub : Option Date) (t : Date) :
    applicableRegulation pub t = .new ↔ ∃ p, pub = some p ∧ ¬ t < p := by
  cases pub with
  | none => simp [applicableRegulation]
  | some p => by_cases h : t < p <;> simp [applicableRegulation, h]

/-- If publication comes after the 120-day deadline, the old regulation still applies on the last day of the
period (and until publication): missing the deadline does not end the transitional regime. -/
theorem late_publication_keeps_old (p : Date) (hlate : publishedOnTime p = false) :
    applicableRegulation (some p) regulationDeadline = .old := by
  simp only [publishedOnTime, decide_eq_false_iff_not] at hlate
  have : regulationDeadline < p := Nat.lt_of_not_le hlate
  simp [applicableRegulation, this]

end Law.Acts.DL_137_2019.P014
