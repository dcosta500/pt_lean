import Law.Common

/-!
# Portaria 279/2000 — Regulation of financial support for cultural multimedia projects (ICAM), batch 007

## Articles formalized ([corpo])
4 (non-refundable support; annual caps by despacho; production support ≤ 75 % of global cost),
8 (application period ≥ 20 working days from the notice),
9 (non-admission for prior unmet obligations to ICAM, 10-working-day cure, 5-day reclamation and decision),
11 and 16 (10-working-day check, 5-working-day correction, rejection otherwise),
12 and 17 (jury deliberation within 20 working days of the end of the application period; criteria as inputs),
13 and 18 (homologation within 10 working days of the jury deliberation; Minister decides "no mesmo prazo"),
14 and 19 (agreement; payment always in instalments; first instalment ≤ 50 %, paid on signature;
each later instalment conditional on the work plan and accounts).

Chapter II (arts. 11–14) and Chapter III (arts. 16–19) are verbatim twins except for the jury criteria
list (5 vs 9 criteria); the shared definitions cite both.

## Modelling choices and readings
* Money in cents; the 75 % cap is kept exact (`4 * support ≤ 3 * cost`), no rounding.
* Working-day periods are modelled as counts of working days elapsed since the stated trigger (the calendar
  of working days is not reconstructed): the trigger is part of each definition's name/docstring.
* The annual amounts of art. 4 n.º 2 (global envelope, per-project ceiling, number of projects) are fixed
  by ministerial despacho: parameters.
* Art. 13 n.º 1 / 18 n.º 1 "que, no mesmo prazo, decide": reading A = the Minister must decide within the
  same 10 working days counted from the jury deliberation; reading B = a fresh 10-working-day period from the
  homologation/submission. `minister_readings_differ` shows the windows part (deadline 10 vs up to 20);
  this is an ambiguity of the text, not reported as a finding.
* Art. 12/17 criteria are judgment calls: the jury's ordered ranking is an input; we only require that a
  deliberation is timely and contains a grounded proposal plus a ranking.

## Notes (not findings)
* Art. 8 says "nos termos previstos no número anterior" but has no numbered paragraphs; it evidently points
  to art. 7 (publicity of the call). Harmless.
* Art. 12 n.º 4 / 17 n.º 4: the proposal must be grounded "nos critérios enunciados no n.º 1", but the
  criteria are listed in n.º 2 (n.º 1 is the deadline). Obvious slip; read as n.º 2.
* Art. 7 n.º 1 likewise refers to "concursos referidos no número anterior" (outside this batch).
* Timing: worst-case regularisation (10 + 5 = 15 working days, arts. 11/16) still ends before the 20-day
  jury deadline (`regularisation_fits_before_jury`), but leaves the jury as little as 5 working days with a
  complete file set. The art. 9 admission steps are not anchored to the end of the application period, so
  their fit with the jury deadline is not decidable from the text.

## Left out
Art. 4 n.º 1 (form of support) is recorded as a Bool flag only; art. 13/18 n.º 2 (notification under the
CPA) is a reference to another act.
-/

namespace Law.Acts.Portaria_279_2000.P007

open Law

/-! ## Art. 4 — characteristics of the support -/

/-- Types of support of art. 2: development (a) and production (b) of multimedia projects. -/
inductive SupportKind where
  | development
  | production
  deriving DecidableEq, Repr

/-- Annual parameters fixed by despacho of the Minister of Culture, per type of support. -/
structure AnnualCaps where
  globalAmount : Cents
  perProjectMax : Cents
  maxProjects : Nat

/-- Source: Portaria 279/2000 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Production support may not exceed
75 % of the project's global cost (exact comparison `4 · support ≤ 3 · cost`). -/
def withinProductionShare (support cost : Cents) : Bool :=
  decide (4 * support ≤ 3 * cost)

/-- Source: Portaria 279/2000 [corpo] art. 4 n.º 1-3 (vigor 1900-01-01). A grant to one project is lawful
when it is non-refundable, within the despacho per-project ceiling, and, for production, ≤ 75 % of cost. -/
def grantLawful (kind : SupportKind) (caps : AnnualCaps) (nonRefundable : Bool)
    (support cost : Cents) : Bool :=
  nonRefundable && decide (0 ≤ support) && decide (support ≤ caps.perProjectMax) &&
    (match kind with
     | .development => true
     | .production => withinProductionShare support cost)

/-- Source: Portaria 279/2000 [corpo] art. 4 n.º 2 (vigor 1900-01-01). The set of grants of one type fits the
annual envelope and the maximum number of projects. -/
def awardsFitEnvelope (caps : AnnualCaps) (grants : List Cents) : Bool :=
  decide (grants.length ≤ caps.maxProjects) && decide (grants.foldl (· + ·) 0 ≤ caps.globalAmount)

/-- A lawful production grant never exceeds the project's global cost (for non-negative costs). -/
theorem production_grant_le_cost (caps : AnnualCaps) (nr : Bool) (s c : Cents) (hc : 0 ≤ c)
    (h : grantLawful .production caps nr s c = true) : s ≤ c := by
  simp [grantLawful, withinProductionShare] at h
  unfold Cents at *
  omega

/-- The 75 % ceiling applies only to production: a development grant equal to the full cost can be lawful. -/
theorem development_no_share_cap :
    grantLawful .development ⟨1000000, 100000, 3⟩ true 100000 100000 = true ∧
    grantLawful .production ⟨1000000, 100000, 3⟩ true 100000 100000 = false := by
  decide

/-! ## Art. 8 — application period -/

/-- Source: Portaria 279/2000 [corpo] art. 8 (vigor 1900-01-01). The application period set in the call notice
(in working days from publication of the notice) may not be shorter than 20 working days. -/
def applicationPeriodValid (workingDaysFromNotice : Nat) : Bool :=
  decide (20 ≤ workingDaysFromNotice)

/-! ## Art. 9 — admission requirements -/

/-- Source: Portaria 279/2000 [corpo] art. 9 n.º 1-2 (vigor 1900-01-01). An applicant with unmet prior
obligations to ICAM (or its predecessors) is admitted only if it cures them within 10 working days of the
notification of non-admission (`curedAfter` = working days from that notification, if cured). -/
def admitted (priorObligationsMet : Bool) (curedAfter : Option Nat) : Bool :=
  priorObligationsMet ||
    (match curedAfter with
     | some d => decide (d ≤ 10)
     | none => false)

/-- Source: Portaria 279/2000 [corpo] art. 9 n.º 3 (vigor 1900-01-01). A reclamation against non-admission to
the board of the Institute is timely if filed within 5 working days (from the non-admission decision). -/
def reclamationTimely (workingDaysFromDecision : Nat) : Bool :=
  decide (workingDaysFromDecision ≤ 5)

/-- Source: Portaria 279/2000 [corpo] art. 9 n.º 3 (vigor 1900-01-01). The board must decide the reclamation
"em idêntico prazo": within 5 working days of its filing. -/
def reclamationDecisionTimely (workingDaysFromFiling : Nat) : Bool :=
  decide (workingDaysFromFiling ≤ 5)

/-- Source: Portaria 279/2000 [corpo] art. 9 n.º 4 (vigor 1900-01-01). The list of admitted applications may
be published once every reclamation is decided or the period to file one has run out. -/
def admittedListPublishable (reclamationsPending : Bool) (filingPeriodOver : Bool) : Bool :=
  !reclamationsPending && filingPeriodOver

/-- Curing on the 11th working day is too late, even by one day. -/
theorem cure_cliff : admitted false (some 10) = true ∧ admitted false (some 11) = false := by decide

/-! ## Arts. 11 and 16 — regularisation of applications -/

/-- Source: Portaria 279/2000 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Source: Portaria 279/2000 [corpo] art. 16
n.º 1 (vigor 1900-01-01). ICAM must check the files within 10 working days from the end of the application
period. -/
def checkTimely (workingDaysFromPeriodEnd : Nat) : Bool :=
  decide (workingDaysFromPeriodEnd ≤ 10)

/-- Source: Portaria 279/2000 [corpo] art. 11 n.º 1-2 (vigor 1900-01-01). Source: Portaria 279/2000 [corpo]
art. 16 n.º 1-2 (vigor 1900-01-01). An application is rejected unless it was complete or was completed within
5 working days of ICAM's notification (`correctedAfter`, if corrected). -/
def rejected (completeInitially : Bool) (notified : Bool) (correctedAfter : Option Nat) : Bool :=
  !completeInitially && notified &&
    (match correctedAfter with
     | some d => decide (5 < d)
     | none => true)

/-- Latest working day (from the end of the application period) at which regularisation can still end. -/
def latestRegularisationEnd : Nat := 10 + 5

/-- Source: Portaria 279/2000 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Source: Portaria 279/2000 [corpo]
art. 17 n.º 1 (vigor 1900-01-01). The jury deliberates within 20 working days of the end of the application
period. -/
def juryDeadline : Nat := 20

/-- Worst-case regularisation (arts. 11/16) ends before the jury deadline, leaving it 5 working days. -/
theorem regularisation_fits_before_jury :
    latestRegularisationEnd < juryDeadline ∧ juryDeadline - latestRegularisationEnd = 5 := by decide

/-! ## Arts. 12 and 17 — jury deliberation -/

/-- Source: Portaria 279/2000 [corpo] art. 12 n.º 1-4 (vigor 1900-01-01). Source: Portaria 279/2000 [corpo]
art. 17 n.º 1-4 (vigor 1900-01-01). A deliberation is regular when timely and when it contains a proposal
grounded on the criteria (judgment, input) and an ordered ranking covering every admitted application. -/
def deliberationRegular (workingDaysFromPeriodEnd : Nat) (groundedOnCriteria : Bool)
    (admittedApps ranking : List Nat) : Bool :=
  decide (workingDaysFromPeriodEnd ≤ juryDeadline) && groundedOnCriteria &&
    decide (ranking.length = admittedApps.length) && admittedApps.all (fun a => ranking.contains a)

/-- Source: Portaria 279/2000 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Number of selection criteria
(Chapter II, development). -/
def criteriaCountDevelopment : Nat := 5

/-- Source: Portaria 279/2000 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Number of selection criteria
(Chapter III, production). -/
def criteriaCountProduction : Nat := 9

/-! ## Arts. 13 and 18 — decision -/

/-- Source: Portaria 279/2000 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Source: Portaria 279/2000 [corpo]
art. 18 n.º 1 (vigor 1900-01-01). ICAM homologates the jury proposal within 10 working days of the deliberation. -/
def homologationTimely (homologDay : Nat) : Bool := decide (homologDay ≤ 10)

/-- Source: Portaria 279/2000 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Source: Portaria 279/2000 [corpo]
art. 18 n.º 1 (vigor 1900-01-01). Reading A of "no mesmo prazo": the Minister decides within the same 10
working days counted from the deliberation (days are counted from the deliberation). -/
def ministerTimelyA (homologDay decisionDay : Nat) : Bool :=
  homologationTimely homologDay && decide (homologDay ≤ decisionDay) && decide (decisionDay ≤ 10)

/-- Source: Portaria 279/2000 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Source: Portaria 279/2000 [corpo]
art. 18 n.º 1 (vigor 1900-01-01). Reading B: a fresh 10-working-day period from the homologation/submission. -/
def ministerTimelyB (homologDay decisionDay : Nat) : Bool :=
  homologationTimely homologDay && decide (homologDay ≤ decisionDay) && decide (decisionDay ≤ homologDay + 10)

/-- Reading A is always stricter than reading B. -/
theorem readingA_implies_B (h d : Nat) (hA : ministerTimelyA h d = true) : ministerTimelyB h d = true := by
  simp [ministerTimelyA, ministerTimelyB, homologationTimely] at *
  omega

/-- The readings part exactly when the decision falls after day 10 but within 10 days of homologation;
under B the whole procedure can take 20 working days from the deliberation. -/
theorem minister_readings_differ (h d : Nat) :
    (ministerTimelyB h d = true ∧ ministerTimelyA h d = false) ↔
      (h ≤ 10 ∧ h ≤ d ∧ 10 < d ∧ d ≤ h + 10) := by
  simp [ministerTimelyA, ministerTimelyB, homologationTimely]
  omega

/-- Under reading A, homologating on the last day leaves the Minister no time beyond that same day. -/
theorem readingA_squeeze : ministerTimelyA 10 10 = true ∧ ministerTimelyA 10 11 = false ∧
    ministerTimelyB 10 20 = true := by decide

/-! ## Arts. 14 and 19 — financial support agreement and instalments -/

/-- Source: Portaria 279/2000 [corpo] art. 14 n.º 2 e 4 (vigor 1900-01-01). Source: Portaria 279/2000 [corpo]
art. 19 n.º 2 e 4 (vigor 1900-01-01). A payment plan is valid when it has at least two instalments ("sempre
em prestações"), positive instalments summing to the grant, and a first instalment (paid on signature) of at
most 50 % of the grant. -/
def planValid (total : Cents) (plan : List Cents) : Bool :=
  match plan with
  | first :: rest =>
      decide (rest ≠ []) && plan.all (fun p => decide (0 < p)) &&
        decide (plan.foldl (· + ·) 0 = total) && decide (2 * first ≤ total)
  | [] => false

/-- Source: Portaria 279/2000 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Source: Portaria 279/2000 [corpo]
art. 19 n.º 3 (vigor 1900-01-01). A later instalment is payable only if the agreed work plan is complied with
and accounts proving proper use of the sums already paid have been rendered. -/
def instalmentPayable (isFirst workPlanMet accountsRendered : Bool) : Bool :=
  isFirst || (workPlanMet && accountsRendered)

/-- A single lump-sum payment is never a valid plan, even of a tiny grant. -/
theorem no_lump_sum (t : Cents) : planValid t [t] = false := by
  simp [planValid]

/-- Paying exactly half up front is allowed; one cent more is not. -/
theorem first_instalment_cliff :
    planValid 100000 [50000, 50000] = true ∧ planValid 100000 [50001, 49999] = false := by decide

/-- At least half the grant always remains conditional on the work plan and accounts. -/
theorem half_remains_conditional (total first : Cents) (rest : List Cents)
    (h : planValid total (first :: rest) = true) : total ≤ 2 * (total - first) := by
  simp [planValid] at h
  unfold Cents at *
  omega

end Law.Acts.Portaria_279_2000.P007
