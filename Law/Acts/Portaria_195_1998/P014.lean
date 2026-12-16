import Law.Common

/-!
# Portaria 195/98 (anexo): limits on aid, non-execution of the project, budget

## Articles formalized
* [anexo] art. 45 n.º 1: at most three investment projects accepted per beneficiary in each six-year period.
* [anexo] art. 45 n.º 2: ceilings on aid to collective investments: 150 000 ECU per project, 750 ECU per hectare of
  improved or equipped meadow/pasture, 5 000 ECU per irrigated hectare.
* [anexo] art. 54: non-execution within the deadline for a cause attributable to the beneficiary: IFADAP may rescind
  the contract of art. 52; exceptionally, duly justified, the deadline may be extended up to six months, or by an
  adequate period for projects involving seasonality.
* [anexo] art. 59 n.º 1: aid entitlement may be limited to the budget plafonds; n.º 2: GPPAA proposes the indicative
  regional values each year by 31 December of the previous year, corrected every semester.

## Modelling choices and readings
* Money is kept in the statute's unit, ECU, as integer hundredths of an ECU (`EcuCents`); no EUR conversion is made.
  Areas are integer ares (1 ha = 100 a), so 750 ECU/ha = 750 ECU-cents per are and 5 000 ECU/ha = 5 000 ECU-cents
  per are, exactly.
* Art. 45 n.º 2: read as three cumulative ceilings: the meadow/pasture component of the aid is capped by
  750 ECU × improved ha, the irrigation component by 5 000 ECU × irrigated ha, and the whole project by 150 000 ECU.
  How a project's aid splits into components is an input.
* Art. 45 n.º 1: "cada período de seis anos" does not say whether the periods are fixed or rolling. The start year of
  the fixed period is a parameter (`periodStart`); a project is accepted only if fewer than three projects of the same
  beneficiary were already accepted in the six-year period containing its year.
* Art. 54: the attributable cause, the "casos excepcionais, devidamente justificados", and the "período adequado"
  for seasonal projects are judgments (`Bool` inputs). Rescission is a power ("poderá"), so it is modelled as
  *available*, not mandatory. The extension is measured in months.
* Art. 59 n.º 1: whether the limitation is applied is an input; when applied, the aid is the lesser of the
  entitlement and the remaining plafond. The plafond itself (Reg. (CE) 950/97 art. 3) is a parameter.
* Art. 59 n.º 2: the proposal for year `Y` is on time iff dated on or before 31 December of `Y - 1`.

## Notes (not findings)
* Above 30 irrigated ha (3 000 a) the per-hectare irrigation ceiling can no longer bind: the 150 000 ECU project cap is
  lower (`irrigation_project_cap_binds`); for pasture the crossover is 200 ha (`pasture_project_cap_binds`).
* Art. 54 only regulates non-execution "por causa imputável ao beneficiário"; it is silent on extensions when the
  delay is not attributable to the beneficiary. Gap left to the contract of art. 52, not a defect in the rule given.

## Findings
None.

## Left out
Art. 59 n.º 2 second half (semestral correction "de acordo com o grau de execução") has no decidable criterion beyond
its frequency, which is recorded as `correctionsPerYear`.
-/

namespace Law.Acts.Portaria_195_1998.P014

open Law

/-- Hundredths of an ECU. -/
abbrev EcuCents := Int

/-! ## Art. 45 n.º 1: three projects per six-year period -/

/-- Source: Portaria 195/1998 [anexo] art. 45 n.º 1 (vigor 1900-01-01). Length of the period, in years. -/
def periodYears : Nat := 6

/-- Source: Portaria 195/1998 [anexo] art. 45 n.º 1 (vigor 1900-01-01). Maximum projects accepted per beneficiary per period. -/
def maxProjectsPerPeriod : Nat := 3

/-- Index of the fixed six-year period containing year `y` (periods start at `periodStart`). -/
def periodIndex (periodStart y : Nat) : Nat := (y - periodStart) / periodYears

/-- Source: Portaria 195/1998 [anexo] art. 45 n.º 1 (vigor 1900-01-01). A new project of year `y` can be accepted iff fewer than three projects (years in `accepted`) of the beneficiary were accepted in the same period. -/
def canAccept (periodStart : Nat) (accepted : List Nat) (y : Nat) : Bool :=
  (accepted.filter (fun a => periodIndex periodStart a == periodIndex periodStart y)).length < maxProjectsPerPeriod

/-- Accepting under `canAccept` never leaves more than three projects in the period of the new one. -/
theorem accept_keeps_limit (s : Nat) (acc : List Nat) (y : Nat) (h : canAccept s acc y = true) :
    ((y :: acc).filter (fun a => periodIndex s a == periodIndex s y)).length ≤ maxProjectsPerPeriod := by
  simp [canAccept, maxProjectsPerPeriod] at h
  simp [maxProjectsPerPeriod]
  omega

/-- Under the fixed-period reading, four projects can fall within less than six years (two at the end of one
period, two at the start of the next). -/
theorem fixed_periods_allow_four_close :
    canAccept 1998 [] 2002 && canAccept 1998 [2002] 2003 &&
    canAccept 1998 [2002, 2003] 2004 && canAccept 1998 [2002, 2003, 2004] 2005 = true := by decide

/-! ## Art. 45 n.º 2: ceilings on collective investments -/

/-- Source: Portaria 195/1998 [anexo] art. 45 n.º 2 (vigor 1900-01-01). Ceiling per collective project: 150 000 ECU. -/
def projectCap : EcuCents := 150000 * 100

/-- Source: Portaria 195/1998 [anexo] art. 45 n.º 2 (vigor 1900-01-01). 750 ECU per ha of improved/equipped meadow or pasture = 750 ECU-cents per are. -/
def pastureCapPerAre : EcuCents := 750

/-- Source: Portaria 195/1998 [anexo] art. 45 n.º 2 (vigor 1900-01-01). 5 000 ECU per irrigated ha = 5 000 ECU-cents per are. -/
def irrigationCapPerAre : EcuCents := 5000

/-- Aid for a collective project, split by component; areas in ares. -/
structure CollectiveAid where
  pastureAid : EcuCents
  irrigationAid : EcuCents
  otherAid : EcuCents
  pastureAres : Nat
  irrigatedAres : Nat

def CollectiveAid.total (a : CollectiveAid) : EcuCents := a.pastureAid + a.irrigationAid + a.otherAid

/-- Source: Portaria 195/1998 [anexo] art. 45 n.º 2 (vigor 1900-01-01). The aid respects all three ceilings (cumulative reading). -/
def withinCeilings (a : CollectiveAid) : Prop :=
  0 ≤ a.pastureAid ∧ 0 ≤ a.irrigationAid ∧ 0 ≤ a.otherAid ∧
  a.pastureAid ≤ pastureCapPerAre * a.pastureAres ∧
  a.irrigationAid ≤ irrigationCapPerAre * a.irrigatedAres ∧
  a.total ≤ projectCap

instance (a : CollectiveAid) : Decidable (withinCeilings a) := by
  unfold withinCeilings; infer_instance

/-- Maximum aid for a pure irrigation project with `ar` irrigated ares. -/
def maxIrrigationOnly (ar : Nat) : EcuCents := min (irrigationCapPerAre * ar) projectCap

/-- From 30 irrigated ha (3 000 a) upwards the project cap, not the per-hectare cap, is the binding limit. -/
theorem irrigation_project_cap_binds (ar : Nat) (h : 3000 ≤ ar) : maxIrrigationOnly ar = projectCap := by
  unfold maxIrrigationOnly irrigationCapPerAre projectCap
  exact Int.min_eq_right (by omega)

/-- From 200 ha (20 000 a) of meadow/pasture upwards the project cap binds. -/
theorem pasture_project_cap_binds (ar : Nat) (h : 20000 ≤ ar) :
    min (pastureCapPerAre * ar) projectCap = projectCap := by
  unfold pastureCapPerAre projectCap
  exact Int.min_eq_right (by omega)

/-! ## Art. 54: non-execution within the deadline -/

/-- Source: Portaria 195/1998 [anexo] art. 54 (vigor 1900-01-01). Maximum ordinary extension: six months. -/
def maxExtensionMonths : Nat := 6

/-- Facts of a late project. -/
structure LateProject where
  /-- project not executed within the planned deadline -/
  notExecutedInTime : Bool
  /-- "por causa imputável ao beneficiário" -/
  attributableToBeneficiary : Bool
  /-- "casos excepcionais, devidamente justificados" -/
  exceptionalJustified : Bool
  /-- "projectos que envolvam sazonalidade" -/
  seasonal : Bool

/-- Source: Portaria 195/1998 [anexo] art. 54 (vigor 1900-01-01). Art. 54 is triggered: non-execution in time for a cause attributable to the beneficiary. -/
def art54Applies (p : LateProject) : Bool := p.notExecutedInTime && p.attributableToBeneficiary

/-- Source: Portaria 195/1998 [anexo] art. 54 (vigor 1900-01-01). IFADAP may rescind the art. 52 contract. -/
def rescissionAvailable (p : LateProject) : Bool := art54Applies p

/-- Source: Portaria 195/1998 [anexo] art. 54 (vigor 1900-01-01). An extension of `months` is permitted: exceptional and justified, and either at most six months or, for seasonal projects, a period judged adequate. -/
def extensionAllowed (p : LateProject) (months : Nat) (adequatePeriod : Bool) : Bool :=
  art54Applies p && p.exceptionalJustified &&
    (decide (months ≤ maxExtensionMonths) || (p.seasonal && adequatePeriod))

/-- A non-seasonal project can never get more than six months. -/
theorem nonseasonal_max_six (p : LateProject) (m : Nat) (adq : Bool) (hs : p.seasonal = false)
    (h : extensionAllowed p m adq = true) : m ≤ 6 := by
  simp [extensionAllowed, hs, maxExtensionMonths] at h
  exact h.2

/-- Without exceptional justification there is no extension at all, whatever the length. -/
theorem no_extension_without_justification (p : LateProject) (m : Nat) (adq : Bool)
    (h : p.exceptionalJustified = false) : extensionAllowed p m adq = false := by
  simp [extensionAllowed, h]

/-! ## Art. 59: budget -/

/-- Source: Portaria 195/1998 [anexo] art. 59 n.º 1 (vigor 1900-01-01). Aid actually granted: if the budget limitation is applied, the entitlement is capped by the remaining plafond. -/
def grantedAid (limitApplied : Bool) (entitlement remainingPlafond : EcuCents) : EcuCents :=
  if limitApplied then min entitlement (max remainingPlafond 0) else entitlement

theorem grantedAid_le (l : Bool) (e p : EcuCents) : grantedAid l e p ≤ e := by
  unfold grantedAid; split
  · exact Int.min_le_left _ _
  · exact Int.le_refl _

/-- Source: Portaria 195/1998 [anexo] art. 59 n.º 2 (vigor 1900-01-01). Deadline for the indicative regional values for year `y`: 31 December of the previous year. -/
def proposalDeadline (y : Nat) : Date := ⟨y - 1, 12, 31⟩

/-- Source: Portaria 195/1998 [anexo] art. 59 n.º 2 (vigor 1900-01-01). The proposal for year `y` is on time. -/
def proposalOnTime (y : Nat) (submitted : Date) : Bool := decide (submitted ≤ proposalDeadline y)

/-- Source: Portaria 195/1998 [anexo] art. 59 n.º 2 (vigor 1900-01-01). Values are corrected every semester: twice a year. -/
def correctionsPerYear : Nat := 2

/-- A proposal dated in year `y` itself is always late. -/
theorem proposal_in_year_late (y : Nat) (hy : 1 ≤ y) (d : Date) (hd : d.y = y) :
    proposalOnTime y d = false := by
  unfold proposalOnTime proposalDeadline
  apply decide_eq_false
  show ¬ (d.key ≤ Date.key ⟨y - 1, 12, 31⟩)
  unfold Date.key; simp only; rw [hd]; omega

end Law.Acts.Portaria_195_1998.P014
