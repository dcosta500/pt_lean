import Law.Common

/-!
# DRR 3/2018/M — Orgânica da Secretaria Regional de Educação (Madeira), batch 007

The `[anexo]` is the republished organic statute of the SRE (DRR 20/2015/M as amended).

Formalized:
* [anexo] art. 26 n.º 2 — extra bars on the "pessoal técnico superior de inspeção da IRE":
  a) no inspective/disciplinary action where a relative works (straight line, any degree; collateral
  line up to the 3.º grau; blood or affinity); b) none where the inspector worked "há menos de três
  anos" or works in accumulation; c) may not own or work in a non-higher education establishment.
  n.º 1 (general regime) and n.º 3 (weighing of risks to impartiality) are kept as named inputs.
* [anexo] art. 29 n.º 1–2 — the coordinator career (coordenador, coordenador especialista) and the
  promotion condition (at least three years in the category).
* [anexo] art. 34 — organic statutes of the services listed in art. 30.º are approved within 45
  days of entry into force; until approval the old structures remain (n.º 2).

Modelling choices:
* "há menos de três anos" (art. 26 n.º 2 b)): the bar holds while the action date is before the
  same calendar day three years after the end of the earlier functions (`plusYears`; a 29 February
  end date maps to 29 February of a non-leap year, which compares as 1 March).
* Art. 34: the entry-into-force date of "o presente diploma" (the republished organic statute) is a
  parameter; the 45 days are counted excluding the start day, in calendar days.

Theorems:
* `cousins_not_barred` / `uncle_barred`: the art. 26 n.º 2 a) bar stops at the 3.º grau collateral.
* `cooling_off_ends`: after three years the art. 26 n.º 2 b) bar lapses (unless accumulation).
* `promotion_monotone`: art. 29 n.º 2 eligibility is monotone in years served.
* `old_structure_until_approval`: under art. 34 n.º 2 the old structure stays in force even after
  the 45-day deadline is missed (the statute attaches no consequence to the delay).

Notes (not findings):
* Art. 34 n.º 1 sets a deadline with no consequence for missing it; n.º 2 keeps the old structures
  "até a aprovação", so a missed deadline simply prolongs the interim regime.
* Arts. 7, 16–19-A are mission/composition provisions (organisational); art. 29 n.º 4–5 only point to
  DLR 23/99/M and Lei 75/2014 for the pay scale (left out).
-/

namespace Law.Acts.DRR_3_2018_M.P007

open Law

/-! ## Art. 26 — incompatibilities of IRE inspectors -/

/-- Line of kinship (blood or affinity are treated alike: "parentes seus ou afins"). -/
inductive Line | straight | collateral
  deriving DecidableEq, Repr

/-- A relative working in the inspected entity: line and degree. -/
structure Relative where
  line : Line
  degree : Nat
  deriving DecidableEq, Repr

/-- Source: DRR 3/2018/M [anexo] art. 26 n.º 2 a) (vigor 1900-01-01). Kinship that bars inspection: straight line any degree, collateral line up to the 3.º grau. -/
def barringKin (r : Relative) : Bool :=
  match r.line with
  | .straight => true
  | .collateral => r.degree ≤ 3

/-- Same calendar day `k` years later. -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Facts about one inspective or disciplinary action by an IRE "técnico superior de inspeção". -/
structure Action where
  /-- relatives working or providing services in the inspected service/organism/company -/
  relativesThere : List Relative
  /-- end date of the inspector's own earlier functions there, if any -/
  ownFunctionsEnded : Option Date
  /-- inspector currently works there in accumulation -/
  accumulationThere : Bool
  /-- date of the action -/
  date : Date

/-- Source: DRR 3/2018/M [anexo] art. 26 n.º 2 a) (vigor 1900-01-01). The action is barred because a relative in the barring degrees works there. -/
def barredByKin (a : Action) : Bool := a.relativesThere.any barringKin

/-- Source: DRR 3/2018/M [anexo] art. 26 n.º 2 b) (vigor 1900-01-01). The action is barred if the inspector worked there less than three years ago, or works there in accumulation. -/
def barredByOwnFunctions (a : Action) : Bool :=
  a.accumulationThere ||
  match a.ownFunctionsEnded with
  | none => false
  | some e => decide (a.date < plusYears e 3)

/-- Source: DRR 3/2018/M [anexo] art. 26 n.º 1 (vigor 1900-01-01). The general public-administration regime of incompatibilities applies too (its outcome is an input).
    Source: DRR 3/2018/M [anexo] art. 26 n.º 2 (vigor 1900-01-01). An IRE technical inspector may perform the action only if neither a) nor b) bars it. -/
def mayPerformAction (generalRegimeBars : Bool) (a : Action) : Bool :=
  !generalRegimeBars && !barredByKin a && !barredByOwnFunctions a

/-- Source: DRR 3/2018/M [anexo] art. 26 n.º 2 c) (vigor 1900-01-01). An IRE technical inspector may not own, or carry out any (teaching or non-teaching) activity in, a public or private non-higher education establishment or service. -/
def barredByEducationLink (ownsSchool worksInSchool schoolIsNonHigher : Bool) : Bool :=
  schoolIsNonHigher && (ownsSchool || worksInSchool)

/-- Source: DRR 3/2018/M [anexo] art. 26 n.º 3 (vigor 1900-01-01). Accumulation of inspection functions is authorised by IRE heads after weighing impartiality risks (the weighing is a judgment input); an accumulation already barred by n.º 2 c) cannot be granted. -/
def accumulationAuthorised (barredByC impartialityRiskAcceptable : Bool) : Bool :=
  !barredByC && impartialityRiskAcceptable

theorem uncle_barred : barringKin ⟨.collateral, 3⟩ = true := rfl

/-- First cousins (4.º grau collateral) do not bar the action under n.º 2 a). -/
theorem cousins_not_barred : ∀ d, d ≥ 4 → barringKin ⟨.collateral, d⟩ = false := by
  intro d h; simp [barringKin]; omega

/-- Once three years have passed since the earlier functions ended, n.º 2 b) no longer bars
    (absent accumulation). -/
theorem cooling_off_ends (a : Action) (e : Date) (h1 : a.ownFunctionsEnded = some e)
    (h2 : a.accumulationThere = false) (h3 : plusYears e 3 ≤ a.date) :
    barredByOwnFunctions a = false := by
  simp only [barredByOwnFunctions, h1, h2, Bool.false_or, decide_eq_false_iff_not]
  intro hlt
  exact absurd (Nat.lt_of_lt_of_le hlt h3) (Nat.lt_irrefl _)

/-! ## Art. 29 — coordinator career -/

/-- Source: DRR 3/2018/M [anexo] art. 29 n.º 1 (vigor 1900-01-01). Categories of the subsisting coordinator career. -/
inductive CoordCategory | coordenador | coordenadorEspecialista
  deriving DecidableEq, Repr

/-- Source: DRR 3/2018/M [anexo] art. 29 n.º 2 (vigor 1900-01-01). Promotion to coordenador especialista: only from coordenadores with at least three years in the category. -/
def eligibleForPromotion (cat : CoordCategory) (yearsInCategory : Nat) : Bool :=
  cat == .coordenador && 3 ≤ yearsInCategory

theorem promotion_monotone (c : CoordCategory) (a b : Nat) (hab : a ≤ b)
    (h : eligibleForPromotion c a = true) : eligibleForPromotion c b = true := by
  simp [eligibleForPromotion] at *; exact ⟨h.1, by omega⟩

/-! ## Art. 34 — organic statutes of the services -/

/-- Source: DRR 3/2018/M [anexo] art. 34 n.º 1 (vigor 1900-01-01). Days to approve the organic statutes of the services referred to in art. 30.º. -/
def approvalDays : Nat := 45

/-- Source: DRR 3/2018/M [anexo] art. 34 n.º 1 (vigor 1900-01-01). Last day to approve the organic statutes: 45 days after entry into force of the diploma (start day excluded). -/
def approvalDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays approvalDays

/-- Source: DRR 3/2018/M [anexo] art. 34 n.º 2 (vigor 1900-01-01). On a given day the old organic structure (mission, attributions, director's powers, internal organisation of the extinct service) still applies iff the new organic statute has not yet been approved. -/
def oldStructureApplies (approvedOn : Option Date) (today : Date) : Bool :=
  match approvedOn with
  | none => true
  | some d => decide (today < d)

/-- Missing the art. 34 n.º 1 deadline does not end the interim regime of n.º 2. -/
theorem old_structure_until_approval (entry today : Date)
    (_late : approvalDeadline entry < today) :
    oldStructureApplies none today = true := rfl

end Law.Acts.DRR_3_2018_M.P007
