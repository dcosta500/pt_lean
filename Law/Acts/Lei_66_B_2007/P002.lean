import Law.Common

/-!
# Lei 66-B/2007 (SIADAP): transitional rules, arts. 86 and 88

## Articles formalized
* Art. 86 n.os 1, 2 (old evaluation systems stay in force until revised; revision deadlines, "sob pena de caducidade"),
  n.º 3 (the lapse of the periods does not prejudice SIADAP 1 and 2 for dirigentes superiores, nor the art. 80 regime),
  n.º 4 (systems deemed adapted to the corresponding SIADAP subsystem; alínea e) needs a recognising portaria).
* Art. 88 n.os 1, 2 (the repealed Lei 10/2004, Lei 15/2006 and Decreto Regulamentar 19-A/2004 still apply to evaluation
  of performance up to 2007-12-31, and, for the systems of art. 86 n.os 1 and 2, up to 2009-12-31 and 2008-12-31).

## Modelling choices and readings
* Art. 86 n.º 1 is read as covering systems approved under Lei 10/2004 art. 2 n.º 3 and art. 21 (`SystemKind.leiTenFour`);
  n.º 2 covers "os sistemas ... específicos não abrangidos" (`SystemKind.otherSpecific`).
* "Sob pena de caducidade": a system lapses if, after its deadline, it has not been revised (adapted) on or before the
  deadline. A revision after the deadline does not revive it (the penalty attaches to missing "até 31 de Dezembro").
  Whether a late revision can revive it is not stated; this is the stricter reading.
* Art. 86 n.º 4: the systems listed in a) to d) are "consideram-se adaptados", so they need no revision to avoid lapse;
  e) depends on a portaria (input `portariaRecognises`). "Sem prejuízo de eventual revisão" is not modelled.
* Art. 86 n.º 2, last words ("sendo a sua aplicação sujeita às regras previstas no artigo 82.º") only points to art. 82.
* Art. 88 n.º 2: "nos termos dos n.os 1 e 2 do artigo 86.º" is read as extending the window for systems of those kinds
  to the revision deadline of art. 86. The window is measured by the end date of the performance evaluated.
  We do not require that the system has not lapsed.

## Findings
None.

## Left out
Art. 86 n.º 3 beyond the flags (what SIADAP 1 and 2 and art. 80 contain); the content of art. 82 and 80; art. 88 n.º 1
beyond listing the repealed acts.
-/

namespace Law.Acts.Lei_66_B_2007.P002

open Law

/-- Kinds of pre-existing evaluation systems distinguished by art. 86. -/
inductive SystemKind where
  /-- n.º 1: systems approved under art. 2 n.º 3 and art. 21 of Lei 10/2004. -/
  | leiTenFour
  /-- n.º 2: other specific systems not covered by n.º 1. -/
  | otherSpecific
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2007 [corpo] art. 86 n.os 1, 2 (vigor 1900-01-01). Deadline for revising the old system: 2009-12-31 (n.º 1) or 2008-12-31 (n.º 2). -/
def revisionDeadline : SystemKind → Date
  | .leiTenFour => ⟨2009, 12, 31⟩
  | .otherSpecific => ⟨2008, 12, 31⟩

/-- Systems listed in art. 86 n.º 4. -/
inductive DeemedSystem where
  /-- a) SIADAR (Resolução da AR 83/2004). -/
  | siadar
  /-- b) Evaluation of public pre-school, basic and secondary education establishments (Lei 31/2002). -/
  | schoolEstablishments
  /-- c) Evaluation of teaching staff (ECD, DL 139-A/90). -/
  | teachingStaff
  /-- d) Evaluation of non-teaching staff of those establishments (Decreto Regulamentar 4/2006). -/
  | nonTeachingStaff
  /-- e) Other systems whose adaptation is recognised by joint portaria. -/
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2007 [corpo] art. 86 n.º 4 (vigor 1900-01-01). Deemed adapted to the SIADAP subsystem: a) to d) always; e) only if the joint portaria recognises it. -/
def deemedAdapted (s : DeemedSystem) (portariaRecognises : Bool) : Bool :=
  match s with
  | .siadar | .schoolEstablishments | .teachingStaff | .nonTeachingStaff => true
  | .other => portariaRecognises

/-- A date has passed the deadline when it is strictly later. -/
def afterDeadline (today deadline : Date) : Bool := decide (deadline < today)

/-- Source: Lei 66-B/2007 [corpo] art. 86 n.os 1, 2, 4 (vigor 1900-01-01). The old system lapses ("caducidade") once the deadline has passed without revision on or before it, unless it is deemed adapted under n.º 4 (`adapted`). `revisedOn` is the revision date, if any. -/
def lapsed (k : SystemKind) (revisedOn : Option Date) (adapted : Bool) (today : Date) : Bool :=
  afterDeadline today (revisionDeadline k) && !adapted &&
    (match revisedOn with
     | none => true
     | some r => decide (revisionDeadline k < r))

/-- Source: Lei 66-B/2007 [corpo] art. 86 n.os 1, 2 (vigor 1900-01-01). The old system "mantém-se em vigor" until its revision (revision date not yet reached) and as long as it has not lapsed. -/
def oldSystemInForce (k : SystemKind) (revisedOn : Option Date) (adapted : Bool) (today : Date) : Bool :=
  !lapsed k revisedOn adapted today &&
    (match revisedOn with
     | none => true
     | some r => decide (today < r))

/-- Matters of the new law that the lapse of the art. 86 periods never prejudices (n.º 3). -/
inductive Matter where
  /-- SIADAP 1 as regards dirigentes superiores. -/
  | siadap1DirigentesSuperiores
  /-- SIADAP 2 as regards dirigentes superiores. -/
  | siadap2DirigentesSuperiores
  /-- The transitional regime of art. 80. -/
  | art80Transitional
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2007 [corpo] art. 86 n.º 3 (vigor 1900-01-01). Whether the running of the periods of n.os 1 and 2 postpones the application of the new law to the matter: no for SIADAP 1 and 2 of dirigentes superiores and for art. 80; the other matters follow the periods. -/
def periodsPostponeNewLaw : Matter → Bool
  | .siadap1DirigentesSuperiores | .siadap2DirigentesSuperiores | .art80Transitional => false
  | .other => true

/-- Source: Lei 66-B/2007 [corpo] art. 88 n.os 1, 2 (vigor 1900-01-01). The repealed Lei 10/2004, Lei 15/2006 and DR 19-A/2004 still govern an evaluation of performance ending on `perf` if it is up to 2007-12-31, or, for a system of art. 86 n.º 1 or 2 (`some k`), up to that system's revision deadline. -/
def repealedLawsApply (perf : Date) (k : Option SystemKind) : Bool :=
  decide (perf ≤ ⟨2007, 12, 31⟩) ||
    (match k with
     | none => false
     | some k => decide (perf ≤ revisionDeadline k))

/-! ### Properties -/

/-- Art. 86: the n.º 2 deadline is strictly earlier than the n.º 1 deadline. -/
theorem deadline_two_before_one :
    revisionDeadline .otherSpecific < revisionDeadline .leiTenFour := by decide

/-- Before or on the deadline a system never lapses. -/
theorem not_lapsed_until_deadline (k : SystemKind) (r : Option Date) (a : Bool) (t : Date)
    (h : t ≤ revisionDeadline k) : lapsed k r a t = false := by
  have : afterDeadline t (revisionDeadline k) = false := by
    unfold afterDeadline
    have : ¬ (revisionDeadline k < t) := by
      intro hlt
      exact absurd h (by
        show ¬ (t.key ≤ (revisionDeadline k).key)
        have : (revisionDeadline k).key < t.key := hlt
        omega)
    simp [this]
  simp [lapsed, this]

/-- A system deemed adapted (n.º 4) never lapses. -/
theorem deemed_adapted_never_lapses (k : SystemKind) (r : Option Date) (t : Date) :
    lapsed k r true t = false := by
  simp [lapsed]

/-- An unrevised, non-adapted system lapses exactly after the deadline. -/
theorem unrevised_lapses_iff (k : SystemKind) (t : Date) :
    lapsed k none false t = true ↔ revisionDeadline k < t := by
  simp [lapsed, afterDeadline]

/-- A late revision does not save the system under the strict reading. -/
theorem late_revision_too_late (k : SystemKind) (r t : Date)
    (hr : revisionDeadline k < r) (ht : revisionDeadline k < t) :
    lapsed k (some r) false t = true := by
  simp [lapsed, afterDeadline, hr, ht]

/-- A system revised on or before its deadline does not lapse. -/
theorem timely_revision_no_lapse (k : SystemKind) (r t : Date)
    (hr : r ≤ revisionDeadline k) : lapsed k (some r) false t = false := by
  have : ¬ (revisionDeadline k < r) := by
    intro hlt
    have h1 : r.key ≤ (revisionDeadline k).key := hr
    have h2 : (revisionDeadline k).key < r.key := hlt
    omega
  simp [lapsed, this]

/-- Art. 86 n.º 3: the periods never postpone the new law for the three named matters. -/
theorem named_matters_not_postponed (m : Matter) (h : m ≠ .other) :
    periodsPostponeNewLaw m = false := by
  cases m <;> simp_all [periodsPostponeNewLaw]

/-- Art. 88 n.º 2: the repealed laws apply to all performance up to 2007-12-31, whatever the system. -/
theorem repealed_apply_up_to_2007 (p : Date) (k : Option SystemKind) (h : p ≤ ⟨2007, 12, 31⟩) :
    repealedLawsApply p k = true := by
  simp [repealedLawsApply, h]

/-- Art. 88 n.º 2: the window is monotone in the performance date (earlier performance is also covered). -/
theorem repealed_apply_antitone (p q : Date) (k : Option SystemKind) (h : p ≤ q)
    (hq : repealedLawsApply q k = true) : repealedLawsApply p k = true := by
  have hk : p.key ≤ q.key := h
  unfold repealedLawsApply at *
  cases k with
  | none =>
    simp only [Bool.or_false, decide_eq_true_eq] at hq ⊢
    have : q.key ≤ (⟨2007, 12, 31⟩ : Date).key := hq
    show p.key ≤ _
    omega
  | some k =>
    simp only [Bool.or_eq_true, decide_eq_true_eq] at hq ⊢
    rcases hq with hq | hq
    · left
      have : q.key ≤ (⟨2007, 12, 31⟩ : Date).key := hq
      show p.key ≤ _
      omega
    · right
      have : q.key ≤ (revisionDeadline k).key := hq
      show p.key ≤ _
      omega

/-- Art. 88 n.º 2 with art. 86: performance of 2009 is under the old laws only for n.º 1 systems; 2008 for both kinds. -/
theorem window_cases :
    repealedLawsApply ⟨2009, 6, 30⟩ (some .leiTenFour) = true ∧
    repealedLawsApply ⟨2009, 6, 30⟩ (some .otherSpecific) = false ∧
    repealedLawsApply ⟨2008, 6, 30⟩ (some .otherSpecific) = true ∧
    repealedLawsApply ⟨2008, 6, 30⟩ none = false := by decide

/-- The old-law window for a system ends exactly at the revision deadline of art. 86 (not before, not after). -/
theorem window_ends_at_deadline (k : SystemKind) :
    repealedLawsApply (revisionDeadline k) (some k) = true ∧
    repealedLawsApply ⟨(revisionDeadline k).y + 1, 1, 1⟩ (some k) = false := by
  cases k <;> decide

end Law.Acts.Lei_66_B_2007.P002
