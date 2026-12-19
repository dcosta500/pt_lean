import Law.Common

/-!
# DL 125/2011 (Lei orgânica do MEC), batch 007

Formalized:
* art. 35 (legislação orgânica complementar): the 60-day deadline, counted from the entry into force of the
  decree-law, for approving the organic statutes of the MEC services (n.º 1), and the transitional rule that the old
  statutes keep governing each service until its new statute enters into force (n.º 2).

Modelling choices:
* The entry-into-force date of DL 125/2011 is a parameter (not read from this batch).
* "no prazo de 60 dias" is read as 60 consecutive calendar days, deadline day included (`Date.addDays`).
* n.º 2 does not depend on the deadline: the old regime applies until the new statute is in force, even if the
  statute is approved late (`governedByOldRules` does not take the deadline as input); theorem
  `exactly_one_regime` shows each day falls under exactly one regime.
* The deadline is spent (it ran in early 2012); it is formalized because it is a deadline with a trigger.

Triaged (organisational): arts. 10, 11, 12, 13, 14, 15 (mission, attributions and directive bodies of SG, IGEC, DGE,
DGES, DGAE, DGEEC) and art. 28 (Editorial do MEC: continuing regime and board composition).

Findings: none.
-/

namespace Law.Acts.DL_125_2011.P007

open Law

/-- Source: DL 125/2011 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Length of the period for approving the organic statutes, in days. -/
def prazoDiplomasOrganicos : Nat := 60

/-- Source: DL 125/2011 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Last day for approving the organic statutes of the MEC services, counted from the decree-law's entry into force. -/
def deadlineDiplomasOrganicos (entradaEmVigor : Date) : Date :=
  entradaEmVigor.addDays prazoDiplomasOrganicos

/-- Source: DL 125/2011 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Whether an organic statute approved on `approval` met the 60-day deadline. -/
def approvedOnTime (entradaEmVigor approval : Date) : Bool :=
  decide (approval ≤ deadlineDiplomasOrganicos entradaEmVigor)

/-- Source: DL 125/2011 [decreto] art. 35 n.º 2 (vigor 1900-01-01). On date `today`, a MEC service is still governed by its previous rules iff its new organic statute is not yet in force (`none` = not yet published). -/
def governedByOldRules (newStatuteInForce : Option Date) (today : Date) : Bool :=
  match newStatuteInForce with
  | none => true
  | some d => decide (today < d)

/-- Once the new statute is in force, the old rules stop applying, and before that they always apply:
    there is never a day governed by neither regime. -/
theorem exactly_one_regime (d today : Date) :
    governedByOldRules (some d) today = true ↔ ¬ (d ≤ today) := by
  show decide (today < d) = true ↔ ¬ (d ≤ today)
  show decide (today.key < d.key) = true ↔ ¬ (d.key ≤ today.key)
  simp only [decide_eq_true_eq]
  omega

end Law.Acts.DL_125_2011.P007
