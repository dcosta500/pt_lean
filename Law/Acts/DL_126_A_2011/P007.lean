import Law.Common

/-!
# DL 126-A/2011 — Organic law of the Presidency of the Council of Ministers (PCM), batch 007

## Articles formalized ([decreto])
48 (complementary organic legislation: the organic diplomas creating, merging or restructuring PCM
services must be approved within 60 days after the decree-law enters into force; until those
diplomas enter into force, the services keep being governed by the rules applicable to them).

## Triaged (organisational)
9 (CIG), 10 (Secretaria-Geral), 11 (GNS), 12 (CEJUR), 13 (CEGER), 23 (IGAC), 24 (GEPAC), 25 (BNP),
26 (DGARTES), 27 (DGLAB), 28 (DGPC), 29 (direcções regionais de cultura), 34 (DGAL), 35-A (CCDR):
each states a service's mission, an open list of attributions ("designadamente") and its leadership
(number and grade of senior management posts), with no decidable condition.

## Modelling choices and readings
* The decree-law's entry-into-force date is a parameter: no entry-into-force article of
  DL 126-A/2011 was found in the DB (arts. 49 and 50, read in this session, are the transition and
  revocation rules).
* "No prazo de 60 dias após a entrada em vigor": calendar days counted from the day after entry into
  force, so the last day is entry + 60 (no business-day or weekend shifting is stated).
* N.º 2 makes the applicable regime depend only on whether the new organic diploma is already in
  force, not on whether it was approved within the 60 days.

## Notes (not findings)
* The 60-day deadline carries no consequence for its breach: a late diploma simply leaves the old
  rules in place longer (`late_approval_keeps_old_rules`). This is the usual status of an internal
  government deadline.
* The rule is spent in practice (the deadline ran in 2012), but the text does not limit itself to a
  year, so it is formalized rather than triaged.

## Findings
none.

## Left out
Only the triaged articles above. Both paragraphs of art. 48 are formalized.
-/

namespace Law.Acts.DL_126_A_2011.P007

open Law

/-- Source: DL 126-A/2011 [decreto] art. 48 n.º 1 (vigor 1900-01-01). Length of the approval period,
in calendar days. -/
def approvalPeriodDays : Nat := 60

/-- Source: DL 126-A/2011 [decreto] art. 48 n.º 1 (vigor 1900-01-01). Last day to approve the
organic diplomas: entry into force + 60 days. -/
def approvalDeadline (entryIntoForce : Date) : Date :=
  entryIntoForce.addDays approvalPeriodDays

/-- Source: DL 126-A/2011 [decreto] art. 48 n.º 1 (vigor 1900-01-01). An organic diploma approved on
`approval` meets the deadline iff approved after entry into force and no later than day 60. -/
def approvedInTime (entryIntoForce approval : Date) : Prop :=
  entryIntoForce.toDays ≤ approval.toDays ∧
    approval.toDays ≤ entryIntoForce.toDays + approvalPeriodDays

instance (e a : Date) : Decidable (approvedInTime e a) := by
  unfold approvedInTime; exact inferInstance

/-- Which rules govern a PCM service on a given day. -/
inductive Regime where
  /-- the normative provisions applicable to it before the restructuring -/
  | previousRules
  /-- the new organic diploma -/
  | newOrganicDiploma
  deriving DecidableEq, Repr

/-- Source: DL 126-A/2011 [decreto] art. 48 n.º 2 (vigor 1900-01-01). Regime on `day`: the previous
rules until the new organic diploma (in force from `newDiplomaInForce`, if any) enters into
force. -/
def regimeOn (newDiplomaInForce : Option Date) (day : Date) : Regime :=
  match newDiplomaInForce with
  | none => .previousRules
  | some d => if d.toDays ≤ day.toDays then .newOrganicDiploma else .previousRules

/-- The regime depends only on the new diploma's entry into force: whether it was approved within
the 60 days plays no role, so a late approval keeps the old rules in force until the new diploma
takes effect. -/
theorem late_approval_keeps_old_rules (entry approval : Date) (inForce day : Date)
    (_late : ¬ approvedInTime entry approval) (h : day.toDays < inForce.toDays) :
    regimeOn (some inForce) day = .previousRules := by
  simp [regimeOn]; omega

/-- With no new organic diploma there is never a gap: the previous rules apply on every day. -/
theorem no_diploma_previous_rules (day : Date) : regimeOn none day = .previousRules := rfl

/-- Once the new diploma is in force it governs every later day (no reversion to the old rules). -/
theorem new_diploma_governs_after (inForce day day' : Date)
    (h : regimeOn (some inForce) day = .newOrganicDiploma) (hle : day.toDays ≤ day'.toDays) :
    regimeOn (some inForce) day' = .newOrganicDiploma := by
  simp only [regimeOn] at *
  split at h
  · split <;> first | rfl | omega
  · cases h

end Law.Acts.DL_126_A_2011.P007
