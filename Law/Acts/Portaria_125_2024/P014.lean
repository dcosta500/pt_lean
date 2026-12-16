import Law.Common

/-!
# Portaria 125/2024 [anexo] art. 73: specific eligibility of operations (recovery of abandoned mining areas
and critical quarries)

## Articles formalized
* 73 n.º 1: eligibility requires, on top of the general criteria of art. 8.º, a favourable DGEG opinion showing
  how the project fits the recovery strategy and referring to the impossibility of applying the polluter-pays
  principle.
* 73 n.º 2: the optional (managing-authority) eligibility condition of compliance with Annex I of Regulation (EU)
  2021/1060, and the 40 % climate coefficient for rehabilitation of contaminated land turned into a natural carbon
  sink.

## Modelling choices and readings
* Compliance with the general criteria of art. 8.º is a `Bool` input (that article is not in this batch and its
  content is not restated here). The DGEG opinion is three `Bool` inputs: favourable, demonstrates the fit with the
  strategy, refers to the impossibility of polluter-pays ("referindo nomeadamente": read as a required element of
  the opinion).
* n.º 2 "pode ser privilegiado, enquanto condição de elegibilidade": a discretionary choice, modelled as a `Bool`
  flag `annexIRequired` (whether the call makes Annex I compliance mandatory); when set, non-compliance excludes.
* n.º 2 climate coefficient: 40 % (= 40000 milli-percent) of the support counts towards climate targets if the
  operation transforms contaminated land into a natural carbon sink. For other operations the article sets no
  coefficient: `climateCoefficient` returns `none` (left to Annex I of the EU Regulation, not encoded).
* Climate contribution kept exact in units of 10⁻⁵ cent (`Law.scaled`); no rounding is stated.

## Findings
None.

## Notes
* n.º 2 is one long run-on sentence mixing the optional eligibility condition with the 40 % accounting rule; read as
  two separate rules. The reference to art. 11.º (minimum climate allocation) is context only.
-/

namespace Law.Acts.Portaria_125_2024.P014

open Law

/-- The DGEG opinion required by art. 73 n.º 1. -/
structure DgegOpinion where
  favourable : Bool
  /-- shows how the project fits the strategy for recovering liabilities of abandoned mining areas or critical
  quarries -/
  showsStrategyFit : Bool
  /-- refers to the impossibility of applying the polluter-pays principle -/
  refersPolluterPaysImpossible : Bool
  deriving DecidableEq, Repr

/-- Facts about an operation relevant to art. 73. -/
structure Operation where
  /-- meets the general eligibility criteria of art. 8.º (input) -/
  meetsGeneralCriteria : Bool
  /-- the application is instructed with a DGEG opinion (`none` if missing) -/
  opinion : Option DgegOpinion
  /-- complies with the requirements of Annex I of Regulation (EU) 2021/1060 for the intervention domain -/
  compliesAnnexI : Bool
  /-- the operation transforms contaminated land into a natural carbon sink -/
  carbonSink : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 125/2024 [anexo] art. 73 n.º 1 (vigor 1900-01-01). The DGEG opinion satisfies n.º 1: favourable,
demonstrating the strategic fit and referring to the impossibility of polluter-pays. -/
def opinionSuffices (o : DgegOpinion) : Bool :=
  o.favourable && o.showsStrategyFit && o.refersPolluterPaysImpossible

/-- Source: Portaria 125/2024 [anexo] art. 73 n.º 1-2 (vigor 1900-01-01). Eligibility: art. 8.º general criteria,
a sufficient DGEG opinion, and, where the call makes it a condition (`annexIRequired`), Annex I compliance. -/
def eligible (annexIRequired : Bool) (op : Operation) : Bool :=
  op.meetsGeneralCriteria &&
  (match op.opinion with
   | some o => opinionSuffices o
   | none => false) &&
  (!annexIRequired || op.compliesAnnexI)

/-- Source: Portaria 125/2024 [anexo] art. 73 n.º 2 (vigor 1900-01-01). Climate-target coefficient (milli-percent)
fixed by the article: 40 % when contaminated land becomes a natural carbon sink; otherwise not set here. -/
def climateCoefficient (op : Operation) : Option Rate :=
  if op.carbonSink then some 40000 else none

/-- Source: Portaria 125/2024 [anexo] art. 73 n.º 2 (vigor 1900-01-01). Support counted towards the climate targets,
exact in units of 10⁻⁵ cent, when the article fixes the coefficient. -/
def climateContribution (op : Operation) (support : Cents) : Option Int :=
  (climateCoefficient op).map (scaled support)

/-- Without a DGEG opinion no operation is eligible, whatever else it satisfies. -/
theorem no_opinion_not_eligible (req : Bool) (op : Operation) (h : op.opinion = none) :
    eligible req op = false := by
  simp [eligible, h]

/-- A favourable opinion that omits the polluter-pays impossibility does not suffice. -/
theorem favourable_without_polluter_pays_insufficient (o : DgegOpinion)
    (h : o.refersPolluterPaysImpossible = false) : opinionSuffices o = false := by
  simp [opinionSuffices, h]

/-- Making Annex I mandatory can only narrow eligibility. -/
theorem annexI_requirement_narrows (op : Operation) (h : eligible true op = true) :
    eligible false op = true := by
  cases op with
  | mk g o a c => cases g <;> cases a <;> simp_all [eligible]

/-- The two choices differ exactly on operations that satisfy n.º 1 but not Annex I. -/
theorem annexI_choice_differs (op : Operation) :
    eligible false op ≠ eligible true op ↔
      (eligible false op = true ∧ op.compliesAnnexI = false) := by
  cases op with
  | mk g o a c =>
    cases g <;> cases a <;> cases o <;> simp [eligible]

/-- The counted climate contribution of a carbon-sink operation is 40 % of the support, never more than it. -/
theorem climate_contribution_le_support (op : Operation) (s : Cents) (hs : 0 ≤ s) (v : Int)
    (h : climateContribution op s = some v) : v ≤ s * 100000 ∧ 0 ≤ v := by
  unfold climateContribution climateCoefficient at h
  split at h <;> simp [scaled] at h
  subst h
  unfold Cents at *
  constructor <;> omega

end Law.Acts.Portaria_125_2024.P014
