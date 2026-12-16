import Law.Common

/-!
# DL 10/2023 (execução orçamental 2023) — arts. 133 and 136

Formalized:
* art. 133 — operating-cost rules for State-owned enterprises (SEE):
  - n.º 1/2: the ratio operating costs / turnover must not exceed the ratio of the reference year,
    2019 or 2022, whichever had the higher turnover; turnover and costs built per n.º 2 a)/b);
    legal-imposition impacts and authorized exceptional impacts (n.º 2 c)) are deducted from costs.
  - n.º 3: when an alternative indicator may be authorized, and that it binds 2024 and 2025.
  - n.º 4/5: personnel, FSE and the travel/fleet/studies aggregate must not exceed 2022, unless the
    finance minister authorizes an increase on one of the n.º 5 grounds.
  - n.º 6/7: SNS EPEs and companies in liquidation get an adapted regime (n.ºs 1 and 4 not applied as is).
* art. 136 n.ºs 1-2 — PRR expenses exempt from legal formalities (public procurement still applies), and
  the competence for the budget alterations of art. 10 n.º 1 d) relating to PRR allocations.

Modelling choices:
* Ratios are compared by cross-multiplication (`a/b ≤ c/d ↔ a*d ≤ c*b` for positive turnovers), so
  no division or rounding is introduced.
* All corrections the text leaves to judgment ("devidamente fundamentados", "não se revele adequado",
  "situações excecionais") are inputs: either a `Bool` or an already-quantified deduction in cents.
* n.º 3 "não tenha sido autorizado outro indicador ... há, pelo menos, três anos" is read as: no other
  indicator was authorized in the three years before 2023 (`lastAuthYear = none` or `≤ 2020`).

Notes (not findings):
* n.º 1 "2019 ou 2022, consoante o que registar volume de negócios superior" says nothing for equal
  turnovers; `tie_readings_differ` shows the two choices then give different results. Exact equality of
  two years' turnover is practically irrelevant, so this is recorded only as a note.
* `proportional_growth_iff_ratio_not_up`: the n.º 5 ground "aumento de, pelo menos, igual proporção do
  volume de negócios" is exactly the condition that the item's cost/turnover ratio does not rise vs 2022.
* n.º 5 ends "mediante autorização do membro do Governo responsável pela área das finanças"; it is read
  as attaching to every ground, so no increase is lawful without that authorization (`increase_needs_auth`).

Left out: art. 133 n.º 8 (contents of budget-execution reports, no decidable condition); art. 136 n.º 3
(only extends art. 16 of DL 53-B/2021 to vocational schools: a pure reference, not restated here).
-/

namespace Law.Acts.DL_10_2023.P028

open Law

/-! ## Art. 133 — operating-cost ratio (n.ºs 1-2) -/

/-- Source: DL 10/2023 [decreto] art. 133 n.º 2 a) (vigor 1900-01-01). Accounting inputs of one year. -/
structure YearAccounts where
  sales : Cents
  services : Cents
  /-- compensatory indemnities, counted only when they qualify under n.º 2 a) -/
  compensatoryIndemnities : Cents
  indemnitiesQualify : Bool
  /-- Custo com Mercadorias Vendidas e Matérias Consumidas -/
  cmvmc : Cents
  /-- Fornecimentos e Serviços Externos -/
  fse : Cents
  /-- Gastos com Pessoal (or Gastos Administrativos, as applicable) -/
  personnelOrAdmin : Cents
  /-- impacts of legal impositions, duly justified (excluded by n.º 1) -/
  legalImpositionImpact : Cents
  /-- exceptional impacts whose deduction was authorized under n.º 2 c) (0 if none) -/
  authorizedExceptionalImpact : Cents

/-- Source: DL 10/2023 [decreto] art. 133 n.º 2 a) (vigor 1900-01-01). Turnover: sales + services, plus compensatory indemnities when they qualify. -/
def turnover (a : YearAccounts) : Cents :=
  a.sales + a.services + (if a.indemnitiesQualify then a.compensatoryIndemnities else 0)

/-- Source: DL 10/2023 [decreto] art. 133 n.º 2 b) (vigor 1900-01-01). Operating costs: CMVMC + FSE + personnel (or administrative) costs, net of legal-imposition impacts (n.º 1) and authorized exceptional impacts (n.º 2 c)). -/
def operatingCosts (a : YearAccounts) : Cents :=
  a.cmvmc + a.fse + a.personnelOrAdmin - a.legalImpositionImpact - a.authorizedExceptionalImpact

/-- Source: DL 10/2023 [decreto] art. 133 n.º 1 (vigor 1900-01-01). Reference year: 2019 or 2022, whichever had the higher turnover (ties go to 2022 here; see `tie_readings_differ`). -/
def referenceAccounts (y2019 y2022 : YearAccounts) : YearAccounts :=
  if turnover y2019 > turnover y2022 then y2019 else y2022

/-- Ratio `cost₁/turn₁ ≤ cost₂/turn₂`, by cross-multiplication (turnovers assumed positive). -/
def ratioLe (cost₁ turn₁ cost₂ turn₂ : Int) : Prop := cost₁ * turn₂ ≤ cost₂ * turn₁

instance (a b c d : Int) : Decidable (ratioLe a b c d) := by unfold ratioLe; infer_instance

/-- Source: DL 10/2023 [decreto] art. 133 n.º 1 (vigor 1900-01-01). The 2023 cost/turnover ratio must be ≤ the reference-year ratio. -/
def ratioCompliant (y2019 y2022 y2023 : YearAccounts) : Prop :=
  let r := referenceAccounts y2019 y2022
  ratioLe (operatingCosts y2023) (turnover y2023) (operatingCosts r) (turnover r)

/-- A larger authorized deduction (n.º 2 c)) never turns a compliant 2023 into a non-compliant one. -/
theorem more_deduction_keeps_compliance (y19 y22 y23 : YearAccounts) (extra : Cents)
    (hx : 0 ≤ extra) (hv : 0 < turnover (referenceAccounts y19 y22))
    (h : ratioCompliant y19 y22 y23) :
    ratioCompliant y19 y22
      { y23 with authorizedExceptionalImpact := y23.authorizedExceptionalImpact + extra } := by
  have hc : operatingCosts
      { y23 with authorizedExceptionalImpact := y23.authorizedExceptionalImpact + extra } =
      operatingCosts y23 - extra := by
    unfold Cents at *; simp only [operatingCosts]; omega
  have ht : turnover
      { y23 with authorizedExceptionalImpact := y23.authorizedExceptionalImpact + extra } =
      turnover y23 := rfl
  unfold ratioCompliant ratioLe at *
  simp only [hc, ht] at *
  generalize turnover (referenceAccounts y19 y22) = R at *
  generalize operatingCosts (referenceAccounts y19 y22) = C at *
  generalize operatingCosts y23 = c at *
  unfold Cents at *
  have : 0 ≤ extra * R := Int.mul_nonneg hx (Int.le_of_lt hv)
  rw [Int.sub_mul]
  omega

/-- Note: n.º 1 is silent on equal turnovers; choosing 2019 or 2022 then gives different verdicts. -/
theorem tie_readings_differ :
    ∃ y19 y22 y23 : YearAccounts, turnover y19 = turnover y22 ∧
      ratioLe (operatingCosts y23) (turnover y23) (operatingCosts y19) (turnover y19) ∧
      ¬ ratioLe (operatingCosts y23) (turnover y23) (operatingCosts y22) (turnover y22) := by
  refine ⟨⟨100, 0, 0, false, 0, 0, 90, 0, 0⟩, ⟨100, 0, 0, false, 0, 0, 50, 0, 0⟩,
    ⟨100, 0, 0, false, 0, 0, 80, 0, 0⟩, ?_, ?_, ?_⟩ <;> decide

/-! ## Art. 133 n.º 3 — alternative indicator -/

/-- Source: DL 10/2023 [decreto] art. 133 n.º 3 (vigor 1900-01-01). An alternative indicator may be authorized for 2023 when the ratio is not adequate, no other indicator was authorized within the last three years, and the company proposed it with justification and quantification. -/
def alternativeIndicatorAllowed (ratioNotAdequate : Bool) (lastAuthYear : Option Nat)
    (justifiedQuantifiedProposal : Bool) : Bool :=
  ratioNotAdequate && justifiedQuantifiedProposal &&
    (match lastAuthYear with
     | none => true
     | some y => y + 3 ≤ 2023)

/-- Source: DL 10/2023 [decreto] art. 133 n.º 3 (vigor 1900-01-01). An indicator authorized under n.º 3 must be kept at least in the 2024 and 2025 financial years. -/
def indicatorMustBeKept (year : Nat) : Bool := year == 2024 || year == 2025

/-- An indicator authorized in 2021 blocks a new one in 2023 (and so does any authorization from 2021 on). -/
theorem recent_indicator_blocks (y : Nat) (hy : 2021 ≤ y) (a p : Bool) :
    alternativeIndicatorAllowed a (some y) p = false := by
  simp [alternativeIndicatorAllowed]; omega

/-! ## Art. 133 n.ºs 4-5 — item ceilings at 2022 level -/

/-- Source: DL 10/2023 [decreto] art. 133 n.º 4 a)-c) (vigor 1900-01-01). The three cost items capped at their 2022 value (each already corrected as n.º 4 prescribes). -/
inductive CappedItem
  | personnelExclBoard   -- a) corrected for legal/shareholder-mandated impacts, absenteeism, non-mutual dismissals
  | fseEnergyCorrected   -- b) corrected for energy price increase
  | travelFleetStudies   -- c) travel, allowances, lodging, fleet, studies/consulting, energy-corrected
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 133 n.º 5 (vigor 1900-01-01). Grounds on which an increase may be authorized. -/
structure IncreaseGrounds where
  /-- exceptional, identified, quantified and justified situation (e.g. contractual price revision,
      cost-benefit analysis with evidence of medium-term recovery) -/
  exceptionalJustified : Bool
  /-- finance minister's authorization, in the appraisal of the activity plan and budget -/
  financeAuthorization : Bool

/-- Source: DL 10/2023 [decreto] art. 133 n.º 5 (vigor 1900-01-01). Turnover rose at least in the same proportion as the cost item: (c23-c22)/c22 ≤ (v23-v22)/v22, cross-multiplied. -/
def proportionalTurnoverGrowth (c22 c23 v22 v23 : Int) : Prop :=
  (c23 - c22) * v22 ≤ (v23 - v22) * c22

/-- Source: DL 10/2023 [decreto] art. 133 n.º 4 (vigor 1900-01-01). An item is compliant if ≤ its 2022 value, or (n.º 5) if the increase rests on an admissible ground and is authorized by the finance minister. -/
def itemCompliant (c22 c23 v22 v23 : Int) (g : IncreaseGrounds) : Prop :=
  c23 ≤ c22 ∨
    (g.financeAuthorization = true ∧
      (g.exceptionalJustified = true ∨ proportionalTurnoverGrowth c22 c23 v22 v23))

/-- No increase over 2022 is lawful without the finance minister's authorization. -/
theorem increase_needs_auth (c22 c23 v22 v23 : Int) (g : IncreaseGrounds)
    (hup : c22 < c23) (h : itemCompliant c22 c23 v22 v23 g) : g.financeAuthorization = true := by
  rcases h with h | ⟨h, _⟩
  · omega
  · exact h

/-- The n.º 5 proportional-growth ground is exactly "the item's cost/turnover ratio does not rise vs 2022". -/
theorem proportional_growth_iff_ratio_not_up (c22 c23 v22 v23 : Int) :
    proportionalTurnoverGrowth c22 c23 v22 v23 ↔ ratioLe c23 v23 c22 v22 := by
  unfold proportionalTurnoverGrowth ratioLe
  rw [Int.sub_mul, Int.sub_mul, Int.mul_comm v22 c22, Int.mul_comm v23 c22]
  omega

/-! ## Art. 133 n.ºs 6-7 — adapted regimes -/

/-- Source: DL 10/2023 [decreto] art. 133 n.ºs 6-7 (vigor 1900-01-01). Kinds of SEE entity relevant to the scope of n.ºs 1 and 4. -/
inductive EntityKind
  | general
  | snsEPE               -- n.º 6: adapted by joint order of finance and health
  | inLiquidation        -- n.º 7: adapted to the approved activity plan and budget
  | liquidationVehicle   -- n.º 7
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 133 n.ºs 6-7 (vigor 1900-01-01). Whether n.ºs 1 and 4 apply unadapted. -/
def defaultRulesApply : EntityKind → Bool
  | .general => true
  | _ => false

/-- Source: DL 10/2023 [decreto] art. 133 n.ºs 1, 4, 6-7 (vigor 1900-01-01). Overall compliance of a general SEE entity: ratio rule (or an authorized alternative indicator met) and each capped item. Adapted entities are out of scope of this predicate. -/
def compliant (k : EntityKind) (y19 y22 y23 : YearAccounts)
    (altIndicatorAuthorized altIndicatorMet : Bool)
    (item : CappedItem → Int × Int) (grounds : CappedItem → IncreaseGrounds) : Prop :=
  defaultRulesApply k = true →
    ((if altIndicatorAuthorized then altIndicatorMet = true else ratioCompliant y19 y22 y23) ∧
     ∀ i, itemCompliant (item i).1 (item i).2 (turnover y22) (turnover y23) (grounds i))

/-! ## Art. 136 — PRR -/

/-- Source: DL 10/2023 [decreto] art. 136 n.º 1 (vigor 1900-01-01). Purposes of an expense relevant to the PRR exemption. -/
inductive ExpensePurpose
  | emrp            -- Estrutura de Missão Recuperar Portugal
  | cacPRR          -- functioning of the Comissão de Auditoria e Controlo do PRR (incl. audit/control)
  | agenciaPRR      -- Agência, I. P., within the PRR (e.g. double-financing checks)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 136 n.º 1 (vigor 1900-01-01). PRR expenses are exempt from the applicable legal formalities (authorizations, opinions, conditions, communications). -/
def exemptFromFormalities : ExpensePurpose → Bool
  | .other => false
  | _ => true

/-- Source: DL 10/2023 [decreto] art. 136 n.º 1 (vigor 1900-01-01). Public-procurement rules apply regardless of the exemption. -/
def procurementRulesApply (_ : ExpensePurpose) : Bool := true

/-- Source: DL 10/2023 [decreto] art. 136 n.º 2 (vigor 1900-01-01). Who is competent for the budget alterations of art. 10 n.º 1 d) relating to PRR allocations (`none`: not governed by n.º 2). -/
inductive Competent
  | emrpHead
  | entitiesRunningCAC
  | agencia
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 136 n.º 2 (vigor 1900-01-01). Competence mapping, "respetivamente". -/
def budgetAlterationCompetent : ExpensePurpose → Option Competent
  | .emrp => some .emrpHead
  | .cacPRR => some .entitiesRunningCAC
  | .agenciaPRR => some .agencia
  | .other => none

/-- The exemption never lifts procurement rules, and every exempt purpose has a competent body under n.º 2. -/
theorem exempt_still_procurement_and_competent (p : ExpensePurpose) (h : exemptFromFormalities p = true) :
    procurementRulesApply p = true ∧ (budgetAlterationCompetent p).isSome = true := by
  cases p <;> simp_all [exemptFromFormalities, procurementRulesApply, budgetAlterationCompetent]

end Law.Acts.DL_10_2023.P028
