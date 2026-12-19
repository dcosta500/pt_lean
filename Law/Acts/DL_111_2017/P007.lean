import Law.Common

/-!
# DL 111/2017 (carreira especial de técnico superior das áreas de diagnóstico e terapêutica, TSDT) —
# professional practice, career structure, admission, coordination, director, recruitment, probation, training

## Articles formalized (`DL 111/2017 [corpo]`)
4, 7, 8, 12, 14, 15, 16, 17.

## Triage
Art. 19 (`reference-only`): only refers the performance appraisal to a SIADAP-adapted system to be approved by portaria.

## Modelling choices and readings
* Categories are an ordered enumeration (`Categoria`, art. 7 n.º 1).
* Experience is counted in whole years (`Nat`); periods in days (`Nat`). The decree states no rounding rule.
* Judgment inputs (positive appraisal, management training "ou comprovada experiência", "situações excecionais",
  "afinidade", "devidamente fundamentada", "interesse para os serviços") are named `Bool` inputs.
* Art. 7 n.º 2/3: the caps are on the annual forecast of posts. "não podendo exceder 50 %" is read as
  `especialista * 100 ≤ 50 * base` (no rounding). n.º 4 lifts both caps by a joint despacho, which requires a
  reasoned proposal and a favourable ACSS opinion; this is one `Bool` input built from the three facts.
* Art. 12 n.º 3: the exceptional coordinator need not hold the n.º 2 categories but must have 4 years of effective
  work in the professional area; management training there is only a preference and is not a condition.
* Art. 14 n.º 2: «deve ter, preferencialmente, formação na área da gestão e contar com, pelo menos, 10 anos» — read
  with "preferencialmente" governing only the management training, so the 10 years are mandatory
  (`directorEligible`). The other reading (both preferential) is `directorEligibleWeak`; `art14_readings_differ`
  shows they part exactly for candidates with fewer than 10 years. Note, not a finding (drafting ambiguity).
* Art. 16 n.º 2: the preceding term contract must immediately precede, be for the same profession, same body and an
  identical post, and last at least the 90 days of n.º 1.
* Art. 17: the 15 working-day annual ceiling binds the management body; above it only the health minister (or
  delegate) may grant the leave, with a reasoned proposal and service interest.

## Notes (not findings)
* Art. 7: the caps compound, so the principal-specialist forecast never exceeds 15 % of the base category
  (`principal_le_15pct_base`) unless the n.º 4 despacho is used.
* Art. 8: reaching the principal-specialist category requires at least 12 years after entry
  (`principal_needs_12_years`).
* Art. 12 n.º 5 (density of 4 technicians) can be met by aggregating professional areas under n.º 6
  (`aggregation_rescues_density`).
* Art. 4 n.º 4, art. 15 n.º 2 and art. 19 set 90-day deadlines for the Government to approve implementing acts;
  `implementingDeadline` encodes them (calendar days from entry into force, entry date a parameter).

## Findings
None.

## Left out
Art. 4 n.º 1, 3, 5, 6 (descriptive / duty without decidable condition beyond n.º 6, encoded as a flag check);
art. 12 n.º 1, 8, 9, 10 and art. 14 n.º 4 (competences); art. 15 n.º 3 is encoded only as the list of methods.
-/

namespace Law.Acts.DL_111_2017.P007

open Law

/-! ## Implementing-act deadlines -/

/-- Source: DL 111/2017 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Diploma identifying the TSDT professions due within 90 days of entry into force. -/
def art4DeadlineDays : Nat := 90

/-- Source: DL 111/2017 [corpo] art. 15 n.º 2 (vigor 2019-02-12). Portaria on the concursal procedure due within 90 days of entry into force. -/
def art15DeadlineDays : Nat := 90

/-- Last day for an implementing act due `days` days after entry into force `entry`. -/
def implementingDeadline (entry : Date) (days : Nat) : Date := entry.addDays days

/-- An implementing act approved on `act` is on time. -/
def implementingOnTime (entry : Date) (days : Nat) (act : Date) : Bool :=
  decide (act.toDays ≤ (implementingDeadline entry days).toDays)

/-! ## Art. 4 — professional practice -/

/-- Source: DL 111/2017 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Practice in the TSDT career needs the legal academic level and the professional title. -/
def mayExercise (hasRequiredQualification hasProfessionalTitle : Bool) : Bool :=
  hasRequiredQualification && hasProfessionalTitle

/-- Source: DL 111/2017 [corpo] art. 4 n.º 6 (vigor 1900-01-01). Practice and advertising must always mention the title held. -/
def advertisingCompliant (mentionsTitle : Bool) : Bool := mentionsTitle

/-! ## Art. 7 — career structure and post caps -/

/-- Source: DL 111/2017 [corpo] art. 7 n.º 1 (vigor 1900-01-01). The three categories of the TSDT career, in ascending order. -/
inductive Categoria
  | tecnicoSuperior
  | especialista
  | especialistaPrincipal
  deriving DecidableEq, Repr

/-- Rank of a category (higher is more senior). -/
def Categoria.rank : Categoria → Nat
  | .tecnicoSuperior => 0
  | .especialista => 1
  | .especialistaPrincipal => 2

/-- Source: DL 111/2017 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Caps may be exceeded by joint despacho on a reasoned proposal with a favourable ACSS opinion. -/
def capWaived (despachoConjunto propostaFundamentada parecerFavoravelACSS : Bool) : Bool :=
  despachoConjunto && propostaFundamentada && parecerFavoravelACSS

/-- Source: DL 111/2017 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Specialist posts forecast may not exceed 50 % of the base-category posts. -/
def especialistaWithinCap (base especialista : Nat) (waived : Bool) : Bool :=
  waived || decide (especialista * 100 ≤ 50 * base)

/-- Source: DL 111/2017 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Principal-specialist posts forecast may not exceed 30 % of the specialist posts. -/
def principalWithinCap (especialista principal : Nat) (waived : Bool) : Bool :=
  waived || decide (principal * 100 ≤ 30 * especialista)

/-- Both caps of art. 7 n.º 2 and 3 hold for a staff map. -/
def mapaValid (base especialista principal : Nat) (waived : Bool) : Bool :=
  especialistaWithinCap base especialista waived && principalWithinCap especialista principal waived

/-- Without the despacho the caps compound: principal posts are at most 15 % of base posts. -/
theorem principal_le_15pct_base (b e p : Nat) (h : mapaValid b e p false = true) :
    p * 1000 ≤ 150 * b := by
  simp [mapaValid, especialistaWithinCap, principalWithinCap] at h
  omega

/-- Without the despacho there can be no principal-specialist post where there is no specialist post. -/
theorem no_principal_without_especialista (b p : Nat) (h : mapaValid b 0 p false = true) : p = 0 := by
  simp [mapaValid, especialistaWithinCap, principalWithinCap] at h
  omega

/-! ## Art. 8 — admission and promotion -/

/-- Source: DL 111/2017 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Minimum years of effective work in the lower category for promotion. -/
def minYearsForPromotion : Nat := 6

/-- A candidate for recruitment into the TSDT career. -/
structure Candidate where
  hasProfessionalTitle : Bool
  current : Option Categoria   -- `none`: not yet in the career
  yearsInCurrent : Nat
  positiveAppraisal : Bool

/-- Source: DL 111/2017 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Entry is only into the base category, for holders of the art. 4 n.º 2 title. -/
def eligibleFor (c : Candidate) : Categoria → Bool
  | .tecnicoSuperior => c.current.isNone && c.hasProfessionalTitle
  | .especialista =>
      -- art. 8 n.º 2: six years as técnico superior, positive appraisal
      c.current == some .tecnicoSuperior && decide (minYearsForPromotion ≤ c.yearsInCurrent) && c.positiveAppraisal
  | .especialistaPrincipal =>
      c.current == some .especialista && decide (minYearsForPromotion ≤ c.yearsInCurrent) && c.positiveAppraisal

/-- Source: DL 111/2017 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Principal-specialist requires six years as specialist with positive appraisal. -/
def eligiblePrincipal (c : Candidate) : Bool := eligibleFor c .especialistaPrincipal

/-- No one enters the career directly in a higher category. -/
theorem no_direct_entry_above_base (c : Candidate) (k : Categoria) (hk : k ≠ .tecnicoSuperior)
    (h : c.current = none) : eligibleFor c k = false := by
  cases k <;> simp_all [eligibleFor]

/-- Following the ladder, the principal category is reachable only after at least 12 years in the career. -/
theorem principal_needs_12_years (y1 y2 : Nat)
    (h1 : eligibleFor ⟨true, some .tecnicoSuperior, y1, true⟩ .especialista = true)
    (h2 : eligibleFor ⟨true, some .especialista, y2, true⟩ .especialistaPrincipal = true) :
    12 ≤ y1 + y2 := by
  simp [eligibleFor, minYearsForPromotion] at h1 h2
  omega

/-! ## Art. 12 — coordination -/

/-- Source: DL 111/2017 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Coordination is a renewable three-year comissão de serviço. -/
def coordinationTermYears : Nat := 3

/-- Source: DL 111/2017 [corpo] art. 12 n.º 5 (vigor 1900-01-01). Coordination exists only with at least four TSDT in the profession. -/
def minTechniciansForCoordination : Nat := 4

/-- Source: DL 111/2017 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Minimum years in the professional area for an exceptional designation. -/
def exceptionalMinYears : Nat := 4

/-- Source: DL 111/2017 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Ordinary eligibility: specialist or principal specialist, with management training or proven experience. -/
def ordinaryCoordinatorEligible (k : Categoria) (managementTrainingOrExperience : Bool) : Bool :=
  (k == .especialista || k == .especialistaPrincipal) && managementTrainingOrExperience

/-- Source: DL 111/2017 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Exceptional case: the highest-category technician with at least four years in the area. -/
def exceptionalCoordinatorEligible (exceptionalSituation holdsHighestCategory : Bool) (yearsInArea : Nat) : Bool :=
  exceptionalSituation && holdsHighestCategory && decide (exceptionalMinYears ≤ yearsInArea)

/-- Source: DL 111/2017 [corpo] art. 12 n.º 5 (vigor 1900-01-01). Density rule; n.º 6 allows aggregating areas by affinity when it fails. -/
def coordinationAllowed (techniciansInProfession techniciansInAggregatedAreas : Nat) (aggregateByAffinity : Bool) : Bool :=
  decide (minTechniciansForCoordination ≤ techniciansInProfession) ||
  (aggregateByAffinity && decide (minTechniciansForCoordination ≤ techniciansInAggregatedAreas))

/-- Source: DL 111/2017 [corpo] art. 12 n.º 4 (vigor 1900-01-01). An exceptional designation is renewable only if still no one meets n.º 2. -/
def exceptionalRenewalAllowed (someoneMeetsN2Now : Bool) : Bool := !someoneMeetsN2Now

/-- Whether a designation (first or renewal) is valid. -/
def coordinatorDesignationValid (densityOk : Bool) (k : Categoria) (mgmt : Bool)
    (exceptionalSituation holdsHighest : Bool) (yearsInArea : Nat)
    (isRenewal someoneMeetsN2Now : Bool) : Bool :=
  densityOk &&
  (ordinaryCoordinatorEligible k mgmt ||
   (exceptionalCoordinatorEligible exceptionalSituation holdsHighest yearsInArea &&
    (!isRenewal || exceptionalRenewalAllowed someoneMeetsN2Now)))

/-- With three technicians in the profession, aggregation with an affine area reaching four rescues coordination. -/
theorem aggregation_rescues_density :
    coordinationAllowed 3 0 false = false ∧ coordinationAllowed 3 5 true = true := by decide

/-- A base-category technician is never ordinarily eligible, whatever their training. -/
theorem base_not_ordinary (m : Bool) : ordinaryCoordinatorEligible .tecnicoSuperior m = false := by
  cases m <;> rfl

/-! ## Art. 14 — técnico superior diretor -/

/-- Source: DL 111/2017 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Renewable three-year comissão de serviço, only where a conselho técnico exists. -/
def directorTermYears : Nat := 3

/-- Source: DL 111/2017 [corpo] art. 14 n.º 2 (vigor 1900-01-01). At least 10 years of professional practice. -/
def directorMinYears : Nat := 10

/-- Source: DL 111/2017 [corpo] art. 14 n.º 1 (vigor 1900-01-01). A director must be designated iff there is a conselho técnico. -/
def directorRequired (hasConselhoTecnico : Bool) : Bool := hasConselhoTecnico

/-- Source: DL 111/2017 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Primary reading: 10 years mandatory, management training only preferred. -/
def directorEligible (yearsPractice : Nat) : Bool := decide (directorMinYears ≤ yearsPractice)

/-- Alternative reading of art. 14 n.º 2: both requirements merely preferential. -/
def directorEligibleWeak (_yearsPractice : Nat) : Bool := true

/-- The two readings differ exactly for candidates with fewer than 10 years. -/
theorem art14_readings_differ (y : Nat) :
    directorEligible y ≠ directorEligibleWeak y ↔ y < 10 := by
  simp [directorEligible, directorEligibleWeak, directorMinYears]

/-- Source: DL 111/2017 [corpo] art. 14 n.º 3 (vigor 1900-01-01). The director presides the conselho técnico and has the casting vote on a tie. -/
def conselhoDecision (votesFor votesAgainst : Nat) (directorVotesFor : Bool) : Bool :=
  if votesFor = votesAgainst then directorVotesFor else decide (votesAgainst < votesFor)

/-- On a tie the outcome is the director's vote. -/
theorem tie_follows_director (n : Nat) (d : Bool) : conselhoDecision n n d = d := by
  simp [conselhoDecision]

/-! ## Art. 15 — recruitment -/

/-- Source: DL 111/2017 [corpo] art. 15 n.º 3 (vigor 2019-02-12). Selection methods of the concursal procedure. -/
inductive MetodoSelecao
  | avaliacaoCurricular
  | provaPublicaDiscussaoCurricular
  | provaPublicaDiscussaoMonografia
  deriving DecidableEq, Repr

/-- Source: DL 111/2017 [corpo] art. 15 n.º 1 (vigor 2019-02-12). Any recruitment, including promotion, needs a concursal procedure. -/
def recruitmentValid (viaProcedimentoConcursal : Bool) : Bool := viaProcedimentoConcursal

/-! ## Art. 16 — probation -/

/-- Source: DL 111/2017 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Probation of open-ended public employment contracts: 90 days. -/
def probationDays : Nat := 90

/-- A term contract immediately preceding the open-ended one. -/
structure PriorTermContract where
  immediatelyPrecedes : Bool
  sameProfession : Bool
  sameBody : Bool
  identicalPost : Bool
  durationDays : Nat

/-- Source: DL 111/2017 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Probation deemed served by a qualifying prior term contract of at least 90 days. -/
def probationDeemedServed (prior : Option PriorTermContract) : Bool :=
  match prior with
  | none => false
  | some c => c.immediatelyPrecedes && c.sameProfession && c.sameBody && c.identicalPost &&
      decide (probationDays ≤ c.durationDays)

/-- Remaining probation days for a new open-ended contract. -/
def probationRemaining (prior : Option PriorTermContract) : Nat :=
  if probationDeemedServed prior then 0 else probationDays

/-- A prior contract one day short of 90 days counts for nothing (no pro-rata credit). -/
theorem no_prorata_credit :
    probationRemaining (some ⟨true, true, true, true, 89⟩) = 90 ∧
    probationRemaining (some ⟨true, true, true, true, 90⟩) = 0 := by decide

/-! ## Art. 17 — training leave -/

/-- Source: DL 111/2017 [corpo] art. 17 n.º 2 (vigor 1900-01-01). The management body may grant up to 15 working days per year of paid training leave. -/
def trainingLeaveCapDays : Nat := 15

/-- Who grants the leave. -/
inductive Grantor
  | orgaoMaximoGestao
  | membroGovernoSaude   -- or delegate
  deriving DecidableEq, Repr

/-- Source: DL 111/2017 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Above 15 working days only the health minister may grant, on a reasoned proposal with service interest. -/
def trainingLeaveValid (g : Grantor) (workingDaysInYear : Nat)
    (propostaFundamentada interesseServicos : Bool) : Bool :=
  match g with
  | .orgaoMaximoGestao => decide (workingDaysInYear ≤ trainingLeaveCapDays)
  | .membroGovernoSaude =>
      decide (trainingLeaveCapDays < workingDaysInYear) && propostaFundamentada && interesseServicos

/-- The management body can never authorise more than 15 working days. -/
theorem orgao_bounded (d : Nat) (a b : Bool) (h : trainingLeaveValid .orgaoMaximoGestao d a b = true) :
    d ≤ 15 := by
  simp [trainingLeaveValid, trainingLeaveCapDays] at h
  exact h

end Law.Acts.DL_111_2017.P007
