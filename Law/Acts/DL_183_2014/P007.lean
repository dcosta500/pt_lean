import Law.Common

/-!
# DL 183/2014 — Organic law of the Ministério da Defesa Nacional (MDN), batch 007

## Articles formalized
* art. 29 (legislação orgânica complementar): the 60-day deadline for approving the organic statutes of the MDN
  services, and the transitional rule that the old statutes keep governing a service until its new organic
  statute enters into force.

Inputs read from the DB in this session for art. 29 (defined locally with their own `Source:` line):
* DL 183/2014 was published in DR n.º 250/2014, Série I, of 2014-12-29 (batch header);
* art. 33: «entra em vigor no dia seguinte ao da sua publicação» → 2014-12-30.

## Modelling choices and readings
* "no prazo de 60 dias após a entrada em vigor": the day of entry into force is not counted (it is the event
  that starts the period); the last day is `entryIntoForce + 60` = 2015-02-28. The period is read as calendar
  days (it is a legislative, not a procedural, deadline).
* Art. 29 n.º 2: which statute governs a service at a date depends only on whether its new organic statute is
  already in force on that date (`Option Date`, `none` = never approved). The 60-day deadline carries no
  consequence for the applicable regime: `regime_ignores_deadline` shows a late approval leaves the old rules
  in force until the new statute's own entry into force. This is the text's design (an indicative deadline on
  the Government), not a loophole.

## Triaged (organisational)
Arts. 11, 12, 13, 14, 14-A, 15, 16: mission, attributions and directing posts of the SG, IGDN, DGPDN, DGRHDN,
DGAPDN, IDN and PJM. No decidable condition.

## Notes (not findings)
* Art. 11 n.º 2 l) is shown as «(Revogada)» in the DB.
* "Investigação e desenvolvimento" appears both in art. 14 n.º 2 a) i) (DGRHDN: sector policy measures) and in
  art. 14-A n.º 2 a) (DGAPDN: policies on armament ... and I&D); overlapping attributions, organisational only.
* Art. 11 n.º 2 d), art. 13 n.º 2 e) and art. 14-A n.º 2 g) give a role in preparing the military
  programming laws; participation by several services, not a conflict.

## Findings
None.
-/

namespace Law.Acts.DL_183_2014.P007

open Law

/-- Source: DL 183/2014 [decreto] art. 33 (vigor 1900-01-01). Entry into force: the day after publication
    (published 2014-12-29, DR n.º 250/2014). -/
def entryIntoForce : Date := Date.addDays ⟨2014, 12, 29⟩ 1

/-- Source: DL 183/2014 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Organic statutes of the MDN services must
    be approved within 60 days after the decree's entry into force. -/
def approvalPeriodDays : Nat := 60

/-- Source: DL 183/2014 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Last day for approving the organic
    statutes (entry-into-force day not counted). -/
def approvalDeadline : Date := Date.addDays entryIntoForce approvalPeriodDays

/-- Source: DL 183/2014 [decreto] art. 29 n.º 1 (vigor 1900-01-01). An organic statute approved on `d` meets
    the deadline. -/
def approvedInTime (d : Date) : Bool := decide (d ≤ approvalDeadline)

/-- Which body of rules governs a service. -/
inductive Regime | previous | newOrganicStatute
  deriving DecidableEq, Repr

/-- Source: DL 183/2014 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Until its new organic statute enters into
    force, a service keeps being governed by the rules previously applicable to it. `newInForce = none`: the
    new statute has not (yet) been adopted. -/
def regime (newInForce : Option Date) (t : Date) : Regime :=
  match newInForce with
  | some e => if e ≤ t then .newOrganicStatute else .previous
  | none => .previous

theorem entryIntoForce_eq : entryIntoForce = ⟨2014, 12, 30⟩ := by decide +kernel

theorem approvalDeadline_eq : approvalDeadline = ⟨2015, 2, 28⟩ := by decide +kernel

/-- The deadline has no effect on the applicable regime: whether the new statute came early or late, the old
    rules govern every date before its entry into force, and the new ones from then on. -/
theorem regime_ignores_deadline (e t : Date) :
    regime (some e) t = (if e ≤ t then .newOrganicStatute else .previous) := rfl

/-- If no new organic statute is ever adopted, the old rules apply indefinitely, even long after the
    deadline. -/
theorem regime_none_previous (t : Date) : regime none t = .previous := rfl

/-- Once the new statute is in force it stays applicable at every later date (no reversion). -/
theorem regime_monotone (e t t' : Date) (h : t ≤ t') (hn : regime (some e) t = .newOrganicStatute) :
    regime (some e) t' = .newOrganicStatute := by
  simp only [regime] at *
  by_cases he : e ≤ t
  · have : e ≤ t' := Nat.le_trans he h
    simp [this]
  · simp [he] at hn

end Law.Acts.DL_183_2014.P007
