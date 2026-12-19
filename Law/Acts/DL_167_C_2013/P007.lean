import Law.Common

/-!
# DL 167-C/2013 (organic law of the MSESS), batch 007: arts. 8–13, 24, 32, 34

Formalized:
* art. 32 — the extinction / merger of the listed councils and commissions into the new
  Conselho Nacional para as Políticas de Solidariedade, Voluntariado, Família, Reabilitação e
  Segurança Social must occur within 60 days of the decree's entry into force;
* art. 34 n.º 1 — the restructuring organic diplomas must be approved within 60 days of entry into
  force; n.º 2 — until each such diploma enters into force, the service keeps its previous rules.

Modelling choices and readings:
* Entry into force: art. 36 (read from the DB, outside this batch) — «entra em vigor no dia seguinte
  ao da sua publicação»; publication date 2013-12-31 taken from the DB header of the act
  (Diário da República n.º 253/2013, 3.º Suplemento, Série I de 2013-12-31). Both are local defs
  with their own `Source:` line. Entry into force is therefore 2014-01-01.
* «no prazo de 60 dias, a contar da data da entrada em vigor» / «60 dias após a entrada em vigor»:
  the day of entry into force is not counted, so the last day is entry + 60 calendar days
  (2014-03-02). Both articles use the same period and so share one deadline (`deadline_same`).
* Art. 34 n.º 2 ties the old regime to the entry into force of the new diploma, not to the 60-day
  deadline: a late diploma leaves the old rules in force past the deadline
  (`old_rules_until_diploma`, `late_diploma_keeps_old_rules`). The text attaches no consequence to missing either deadline;
  that is an indicative (ordenador) deadline, noted here, not a finding.
* Both deadlines expired in 2014; they are spent transitional rules, kept for completeness.

Triaged (organisational): arts. 8, 9, 10, 11, 12, 13 (mission, attributions and directing bodies of
SG, IGMSESS, GEP, ACT, DGERT, DGSS) and art. 24 (CITE: mission, nature, governance). The
«coadjuvado por um/dois …» clauses fix the number of deputy posts, but there is no condition to
decide.

Findings: none.
-/

namespace Law.Acts.DL_167_C_2013.P007

open Law

/-- Source: DL 167-C/2013 [decreto] art. 36 (vigor 1900-01-01). Publication date of the decree
  (DR n.º 253/2013, 3.º Supl., Série I de 2013-12-31, from the DB header). -/
def publication : Date := ⟨2013, 12, 31⟩

/-- Source: DL 167-C/2013 [decreto] art. 36 (vigor 1900-01-01). Entry into force: the day after
  publication. -/
def entryIntoForce : Date := publication.addDays 1

/-- Source: DL 167-C/2013 [decreto] art. 32 (vigor 1900-01-01). Last day for the extinction and
  merger of the listed councils into the new national council: 60 days from entry into force. -/
def mergerDeadline : Date := entryIntoForce.addDays 60

/-- Source: DL 167-C/2013 [decreto] art. 32 (vigor 1900-01-01). Whether a merger completed on `d`
  meets the 60-day period (not before entry into force, not after the last day). -/
def mergerOnTime (d : Date) : Bool := decide (entryIntoForce ≤ d) && decide (d ≤ mergerDeadline)

/-- Source: DL 167-C/2013 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Last day for approving the
  organic diplomas restructuring the MSESS services: 60 days after entry into force. -/
def organicDiplomaDeadline : Date := entryIntoForce.addDays 60

/-- Source: DL 167-C/2013 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Whether an organic diploma
  approved on `d` meets the 60-day period. -/
def diplomaOnTime (approved : Date) : Bool :=
  decide (entryIntoForce ≤ approved) && decide (approved ≤ organicDiplomaDeadline)

/-- Which rules govern a MSESS service. -/
inductive Regime where
  | previousRules   -- «disposições normativas que lhes são aplicáveis» before restructuring
  | newOrganicLaw
  deriving DecidableEq, Repr

/-- Source: DL 167-C/2013 [decreto] art. 34 n.º 2 (vigor 1900-01-01). Regime of a service on date
  `t`, given the entry-into-force date of its new organic diploma (`none` = not yet in force). -/
def regimeOn (newDiplomaInForce : Option Date) (t : Date) : Regime :=
  match newDiplomaInForce with
  | some e => if e ≤ t then .newOrganicLaw else .previousRules
  | none => .previousRules

theorem entryIntoForce_eq : entryIntoForce = ⟨2014, 1, 1⟩ := by decide +kernel

theorem mergerDeadline_eq : mergerDeadline = ⟨2014, 3, 2⟩ := by decide +kernel

/-- Arts. 32 and 34 n.º 1 run the same period from the same trigger. -/
theorem deadline_same : mergerDeadline = organicDiplomaDeadline := rfl

/-- Art. 34 n.º 2: the old rules apply on every day before the new diploma enters into force,
  whatever the 60-day deadline of n.º 1 says. -/
theorem old_rules_until_diploma (e t : Date) (ht : t < e) : regimeOn (some e) t = .previousRules := by
  simp only [regimeOn]
  have : ¬ (e ≤ t) := by
    intro hle
    exact absurd (Nat.lt_of_lt_of_le ht hle) (Nat.lt_irrefl _)
  simp [this]

/-- A diploma late under n.º 1 (in force 2014-06-01) leaves the old rules in force on 2014-04-01,
  a day already past the 60-day deadline. -/
theorem late_diploma_keeps_old_rules :
    organicDiplomaDeadline < ⟨2014, 4, 1⟩ ∧
    regimeOn (some ⟨2014, 6, 1⟩) ⟨2014, 4, 1⟩ = .previousRules :=
  ⟨by decide +kernel, old_rules_until_diploma _ _ (by decide)⟩

/-- Art. 34 n.º 2: with no new diploma in force, the old rules apply on any date. -/
theorem no_diploma_old_rules (t : Date) : regimeOn none t = .previousRules := rfl

/-- Once the new diploma is in force, the old regime no longer applies. -/
theorem new_law_after_entry (e t : Date) (h : e ≤ t) :
    regimeOn (some e) t = .newOrganicLaw := by
  simp [regimeOn, h]

example : diplomaOnTime ⟨2014, 3, 2⟩ = true := by decide +kernel
example : diplomaOnTime ⟨2014, 3, 3⟩ = false := by decide +kernel
example : mergerOnTime ⟨2013, 12, 31⟩ = false := by decide +kernel

end Law.Acts.DL_167_C_2013.P007
