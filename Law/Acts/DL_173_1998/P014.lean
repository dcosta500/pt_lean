import Law.Common

/-!
# DL n.º 173/98 (anexo: Estatuto da Câmara dos Despachantes Oficiais) — batch 014

Articles formalized (disciplinary procedure, Capítulo IX of the anexo):
* art. 73 (defesa): n.º 1 (20-day period), n.º 2 (special representative allowed), n.ºs 4–5
  (witness list with the defence; at most 5 witnesses per fact and 20 in total).
* art. 74 (alegações): written allegations within 20 days of notification.
* art. 80 (revisão): n.º 1 (grounds and standing), n.º 2 (absolute majority of the members of the
  organ that issued the decision).
Triaged: none.

## Modelling choices and readings
* Periods in days are counted in calendar days through `Law.Date.toDays`: an act is on time when
  `act.toDays ≤ trigger.toDays + 20` (trigger day not counted, last day counted). The text does not
  say whether working days apply; this is a reading. The trigger of art. 73 n.º 1 is the notification
  of the accusation (art. 72 n.º 2, read from the DB: personal notification or registered letter with
  acknowledgement of receipt); the trigger of art. 74 is the notification to allege.
* Art. 73 n.º 5: a witness list is an assignment of a witness count to each fact; it is admissible iff
  every fact has ≤ 5 witnesses and the sum is ≤ 20. A witness heard on several facts is counted once
  per fact in this model (the text does not say how such a witness counts toward the total).
* Art. 73 n.º 4 "Com a defesa deve ... apresentar o rol": evidence offered with the defence is timely
  iff the defence itself is timely; later offering is not modelled (the text does not say it is barred).
* Art. 80 n.º 2 "maioria absoluta dos membros do órgão": more than half of the organ's members in
  office, not of those present or voting (`revisionGranted`). Absent members and abstentions
  therefore count against.
* Art. 80 n.º 1: "susceptíveis de alterar o sentido" (capacity of the new facts/evidence to change the
  outcome) and the falsity finding of another definitive decision are Bool inputs.

## Theorems (no findings)
* `per_fact_cap_never_binds_total_upto_4`: with at most 4 facts the 20-witness total cannot be
  exceeded by any list respecting the per-fact cap; `total_cap_binds_from_5_facts`: from 5 facts on,
  a list can respect the per-fact cap and still be inadmissible.
* `max_witnesses_eq_min`: the maximum admissible number of witnesses is `min (5 * facts) 20`.
* `absent_members_can_block_revision`: a unanimous vote of those present fails when only half the
  members attend; `revision_needs_strictly_more_than_half`.
* `defence_and_allegations_window`: a timely defence and timely allegations are both within 20 days
  of their own notifications (no overall cap; the rapporteur's diligences in between are unbounded).

## Left out
Art. 73 n.º 3 (clear and concise exposition — judgment, no decidable condition).
-/

namespace Law.Acts.DL_173_1998.P014

open Law

/-! ## Art. 73 — defence -/

/-- Source: DL 173/1998 [anexo] art. 73 n.º 1 (vigor 1900-01-01). Period, in days, to present the defence. -/
def defencePeriodDays : Nat := 20

/-- Source: DL 173/1998 [anexo] art. 73 n.º 1 (vigor 1900-01-01). The defence is timely iff presented within 20 days of notification of the accusation (art. 72 n.º 2). -/
def defenceTimely (notifiedAccusation presented : Date) : Bool :=
  notifiedAccusation.toDays ≤ presented.toDays &&
    presented.toDays ≤ notifiedAccusation.toDays + defencePeriodDays

/-- Source: DL 173/1998 [anexo] art. 73 n.º 2 (vigor 1900-01-01). Who may sign/present the defence: the accused or a representative specially mandated for it. -/
inductive DefenceAuthor
  | accused
  | specialRepresentative (speciallyMandated : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 173/1998 [anexo] art. 73 n.º 2 (vigor 1900-01-01). A representative must be specially mandated "para esse efeito". -/
def authorAdmissible : DefenceAuthor → Bool
  | .accused => true
  | .specialRepresentative m => m

/-- Source: DL 173/1998 [anexo] art. 73 n.º 5 (vigor 1900-01-01). Maximum witnesses per fact. -/
def maxWitnessesPerFact : Nat := 5

/-- Source: DL 173/1998 [anexo] art. 73 n.º 5 (vigor 1900-01-01). Maximum total witnesses. -/
def maxWitnessesTotal : Nat := 20

/-- Source: DL 173/1998 [anexo] art. 73 n.º 5 (vigor 1900-01-01). A witness list (witness count per fact) is admissible iff each fact has ≤ 5 and the total is ≤ 20. -/
def witnessListAdmissible (perFact : List Nat) : Bool :=
  perFact.all (· ≤ maxWitnessesPerFact) && perFact.sum ≤ maxWitnessesTotal

/-- Source: DL 173/1998 [anexo] art. 73 n.ºs 1, 4, 5 (vigor 1900-01-01). Evidence (witness list, documents, diligences) offered with the defence is admissible iff the defence is timely, by an admissible author, and the witness list respects n.º 5. -/
def defenceEvidenceAdmissible (notifiedAccusation presented : Date) (author : DefenceAuthor)
    (perFact : List Nat) : Bool :=
  defenceTimely notifiedAccusation presented && authorAdmissible author &&
    witnessListAdmissible perFact

/-- Largest admissible total for `n` facts. -/
def maxWitnesses (n : Nat) : Nat := min (maxWitnessesPerFact * n) maxWitnessesTotal

theorem sum_le_of_all_le (l : List Nat) (h : l.all (· ≤ 5) = true) : l.sum ≤ 5 * l.length := by
  induction l with
  | nil => simp
  | cons a t ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [List.sum_cons, List.length_cons]
    have := ih h.2
    omega

/-- With at most 4 facts the per-fact cap already keeps the total within 20. -/
theorem per_fact_cap_never_binds_total_upto_4 (l : List Nat) (hlen : l.length ≤ 4)
    (h : l.all (· ≤ maxWitnessesPerFact) = true) : witnessListAdmissible l = true := by
  have := sum_le_of_all_le l h
  simp only [witnessListAdmissible, h, Bool.true_and, decide_eq_true_eq, maxWitnessesTotal]
  omega

/-- From 5 facts on, the total cap of 20 bites: 5 facts × 5 witnesses respects the per-fact cap but is inadmissible. -/
theorem total_cap_binds_from_5_facts (n : Nat) (h : 5 ≤ n) :
    (List.replicate n 5).all (· ≤ maxWitnessesPerFact) = true ∧
    witnessListAdmissible (List.replicate n 5) = false := by
  have hs : ∀ k, (List.replicate k 5).sum = k * 5 := by
    intro k; induction k with
    | zero => rfl
    | succ k ih => simp only [List.replicate_succ, List.sum_cons, ih]; omega
  have hs := hs n
  refine ⟨by simp [maxWitnessesPerFact], ?_⟩
  simp only [witnessListAdmissible, hs, maxWitnessesTotal, Bool.and_eq_false_iff,
    decide_eq_false_iff_not]
  right; omega

/-- Every admissible list stays within `min (5 * facts) 20`. -/
theorem max_witnesses_eq_min (l : List Nat) (h : witnessListAdmissible l = true) :
    l.sum ≤ maxWitnesses l.length := by
  simp only [witnessListAdmissible, Bool.and_eq_true, decide_eq_true_eq] at h
  have := sum_le_of_all_le l h.1
  simp only [maxWitnesses, maxWitnessesPerFact, maxWitnessesTotal] at *
  omega

/-! ## Art. 74 — allegations -/

/-- Source: DL 173/1998 [anexo] art. 74 (vigor 1900-01-01). Period, in days, for written allegations by the interested party and the accused. -/
def allegationsPeriodDays : Nat := 20

/-- Source: DL 173/1998 [anexo] art. 74 (vigor 1900-01-01). Allegations are due only after the diligences of art. 73 (and those ordered by the rapporteur) are done; written allegations are timely iff within 20 days of the notification to allege. -/
def allegationsTimely (diligencesDone : Bool) (notified filed : Date) : Bool :=
  diligencesDone && notified.toDays ≤ filed.toDays &&
    filed.toDays ≤ notified.toDays + allegationsPeriodDays

theorem defence_and_allegations_window (a p n f : Date)
    (h1 : defenceTimely a p = true) (h2 : allegationsTimely true n f = true) :
    p.toDays ≤ a.toDays + 20 ∧ f.toDays ≤ n.toDays + 20 := by
  simp only [defenceTimely, allegationsTimely, defencePeriodDays, allegationsPeriodDays,
    Bool.and_eq_true, decide_eq_true_eq, Bool.true_and] at h1 h2
  exact ⟨h1.2, h2.2⟩

/-! ## Art. 80 — revision -/

/-- Facts of a revision request. -/
structure RevisionRequest where
  decisionDefinitive : Bool
  requestedByInterested : Bool
  /-- New facts or new evidence. -/
  newFactsOrEvidence : Bool
  /-- "susceptíveis de alterar o sentido" of the decision (judgment). -/
  capableOfChangingOutcome : Bool
  /-- Another definitive decision held decisive evidence false. -/
  decisiveEvidenceHeldFalse : Bool
  deriving Repr

/-- Source: DL 173/1998 [anexo] art. 80 n.º 1 (vigor 1900-01-01). Revision is admissible: definitive decision, request by the interested party, and either new facts/evidence capable of altering the outcome or a definitive decision declaring decisive evidence false. -/
def revisionAdmissible (r : RevisionRequest) : Bool :=
  r.decisionDefinitive && r.requestedByInterested &&
    ((r.newFactsOrEvidence && r.capableOfChangingOutcome) || r.decisiveEvidenceHeldFalse)

/-- Source: DL 173/1998 [anexo] art. 80 n.º 2 (vigor 1900-01-01). Absolute majority of the members of the organ: votes in favour > half of the members in office. -/
def absoluteMajorityOfMembers (members inFavour : Nat) : Bool :=
  2 * inFavour > members

/-- Source: DL 173/1998 [anexo] art. 80 n.ºs 1–2 (vigor 1900-01-01). Revision is granted iff admissible and approved by an absolute majority of the members of the organ that issued the decision. -/
def revisionGranted (r : RevisionRequest) (members inFavour : Nat) : Bool :=
  revisionAdmissible r && absoluteMajorityOfMembers members inFavour

/-- If only half the members attend, even a unanimous vote of those present cannot grant revision. -/
theorem absent_members_can_block_revision (r : RevisionRequest) (k : Nat) :
    revisionGranted r (2 * k) k = false := by
  simp [revisionGranted, absoluteMajorityOfMembers]

theorem revision_needs_strictly_more_than_half (r : RevisionRequest) (m v : Nat)
    (h : revisionGranted r m v = true) : m < 2 * v := by
  simp only [revisionGranted, absoluteMajorityOfMembers, Bool.and_eq_true,
    decide_eq_true_eq] at h
  exact h.2

end Law.Acts.DL_173_1998.P014
