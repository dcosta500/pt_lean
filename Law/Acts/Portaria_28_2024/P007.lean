import Law.Common

/-!
# Portaria 28/2024 — CRI-SU (integrated responsibility centres for emergency departments), batch 007

Portaria n.º 28/2024 (DR I série 2024-01-30) regulates, for the CRI-SU, the team performance index (IDE), the
care-integration supplement and the institutional incentives provided for in the CRI regime approved in anexo II of
DL 103/2023 (the "Regime"), and creates pilot projects.

## Articles formalized (all, [decreto])
6 (IDE: weights from anexo II, redistribution of a missing indicator's weight within its dimension, 0–100 scale
rounded to tenths), 7 (anexo III scoring of each indicator; annual result by 31 March for the previous civil year),
9 (first-year performance compensation = 50 % of the Regime's monthly maximum; regularisation back to 1 January of
the previous year), 10 (500 € supplement, 12 times a year, pro rata hours for doctors included under art. 3 n.º 2,
monthly average when weekly hours vary), 12 (incentives: anexo IV weights, anexo V tiers, anexo VI maxima, pro rata
complete months with a 6-month floor), 13 (incentives determined by 31 March for the previous year), 14 (calendar:
report 31 Mar, audit 15 Apr, decision 30 Apr, ULS report 31 Jul, DE-SNS report 15 Oct), 15 (contract-programme
signed by 31 December of the previous year), 22 (pilot projects: 75 % of the monthly maximum, upward-only
regularisation from the pilot's start date).

Out-of-batch text used (read from the DB in this session, each with its own `Source:` line): Portaria 28/2024
anexos II, III, IV, V, VI; DL 103/2023 anexo II (the Regime) art. 27.º n.º 4 and its anexo (compensation scale).

## Modelling choices and readings
* Money in cents. The Regime's monthly maximum (VMM, art. 27.º n.º 4: 40 % of the highest base pay of the career)
  is a parameter `vmm`; the DB does not give the euro value of the medical pay levels.
* IDE in tenths of a point (0–1000). The Regime anexo's compensation `VMM × (IDE − 50)/40` is kept exact as
  `400 ×` the amount (`compensationX400`), since nothing says how to round.
* Anexo III "função linear, na proporção direta ou indireta": read as the linear interpolation between the edge of
  the acceptable variation (0 %) and the edge of the expected interval (100 %), on whichever side the result falls.
  Bounds are assumed ordered `vMin < eMin ≤ eMax < vMax`.
* Art. 6 n.º 3: redistributing weight "na direta proporção" is the same as scoring the dimension by
  the weighted average of its available indicators times the dimension's total weight
  (`dimensionScore`). A dimension with no available indicator scores 0: a choice of the model,
  because the text has no rule for it (see Findings).
* Art. 6 n.º 4: "arredondado às décimas" read as round half up.
* Art. 10 n.º 3: the proportion is CRI-SU hours over the worker's normal weekly hours (input); amount floored to the
  cent (not stated). n.º 4: the monthly average is the sum of the weeks' hours over the number of weeks.
* Anexo V 3.º escalão says only "Função linear" without end points; the percentage for that tier is an input.
* Anexo VI counts ETC at 35 weekly hours; the team's total weekly normal hours is the input.
* Art. 9 vs art. 22: a pilot CRI-SU in its first year meets both (50 % vs 75 %, `first_year_vs_pilot_differ`);
  art. 22 is the special rule for the pilot chapter, so it prevails (note, not a finding).
* Art. 9 n.º 2 regularises in both directions; art. 22 n.º 2 only upward ("superior ao que foi pago"), so pilot
  teams keep 75 % even with a lower IDE (`pilot_no_clawback`) — a deliberate guarantee, noted.
* Art. 13 vs art. 14: the ULS must determine the incentive value by 31 March, the same day the CRI-SU's activity
  report is due, and the verifying audit may run until 15 April (`incentive_apuramento_same_day_as_report`,
  `audit_after_apuramento`). Tight but not contradictory: noted.

## Findings
* Art. 6 n.º 3 shares a missing indicator's weight «pelos restantes indicadores da mesma dimensão»,
  but in anexo II the «Eficiência» dimension has a single indicator (9 %). If it cannot be collected
  for reasons not attributable to the CRI-SU there are no remaining indicators, and the rule has
  nobody to give the weight to. The portaria does not say what happens then: neither that the weight
  is lost nor that the scale is redone without it. The model gives the dimension 0
  (`ide_gap_single_indicator_dimension`), and `ide_910_if_missing_efficiency_counts_zero` shows only
  what that choice does.

## Notes (not findings)
* `doctor_full_ide_exceeds_cap`, `pilot_doctor_full_ide_exceeds_cap`: the care-integration
  supplement of art. 10 n.º 1 (500 €) plus a compensation equal to VMM is above VMM. This is not a
  finding: DL 103/2023, anexo II, art. 27.º n.º 4 says that «O conjunto dos pagamentos associados ao
  suplemento previsto na alínea c) do n.º 1 e à compensação pelo desempenho prevista no n.º 2 não
  pode exceder, por mês», 40 % of the highest base pay of the career. The doctor is paid up to that
  limit; the theorems add the two parts without applying it.

## Left out
Art. 6 n.º 1's three-year validity and the anexo II expected values / acceptable variations, which the DB gives as
«Em definição» (so no concrete IDE can be computed); art. 14 n.º 4 / anexo VII PAII procedure (organisational).
-/

namespace Law.Acts.Portaria_28_2024.P007

open Law

/-! ## Art. 7 n.º 1 / anexo III — scoring of one indicator -/

/-- A non-negative fraction `num / den` (`den > 0` by construction where used). -/
structure Q where
  num : Nat
  den : Nat
  deriving Repr, DecidableEq

def Q.zero : Q := ⟨0, 1⟩
def Q.one : Q := ⟨1, 1⟩
def Q.add (a b : Q) : Q := ⟨a.num * b.den + b.num * a.den, a.den * b.den⟩
def Q.scale (k : Nat) (a : Q) : Q := ⟨k * a.num, a.den⟩

/-- Expected interval `[eMin, eMax]` and acceptable variation `]vMin, vMax[` of an indicator. -/
structure Bounds where
  vMin : Int
  eMin : Int
  eMax : Int
  vMax : Int

def Bounds.ordered (b : Bounds) : Prop := b.vMin < b.eMin ∧ b.eMin ≤ b.eMax ∧ b.eMax < b.vMax

/-- Source: Portaria 28/2024 [anexo3] art. Anexo III (vigor 1900-01-01). Band of a result: 100 % inside the expected interval, linear strictly between it and the acceptable variation, 0 % at or beyond the variation. -/
inductive Band | full | linearBelow | linearAbove | zero
  deriving DecidableEq, Repr

/-- Source: Portaria 28/2024 [anexo3] art. Anexo III (vigor 1900-01-01). The three conditions of anexo III. -/
def band (b : Bounds) (r : Int) : Band :=
  if b.eMin ≤ r ∧ r ≤ b.eMax then .full
  else if b.vMin < r ∧ r < b.eMin then .linearBelow
  else if b.eMax < r ∧ r < b.vMax then .linearAbove
  else .zero

/-- Source: Portaria 28/2024 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Degree of attainment of an indicator per anexo III, kept exact (art. 6 n.º 4: «sem arredondamentos»). -/
def attainment (b : Bounds) (r : Int) : Q :=
  match band b r with
  | .full => Q.one
  | .linearBelow => ⟨(r - b.vMin).toNat, (b.eMin - b.vMin).toNat⟩
  | .linearAbove => ⟨(b.vMax - r).toNat, (b.vMax - b.eMax).toNat⟩
  | .zero => Q.zero

/-- The anexo III conditions are exhaustive and mutually exclusive when the bounds are ordered: the zero band
is exactly «resultado ≤ vMin ou resultado ≥ vMax». -/
theorem band_zero_iff (b : Bounds) (h : b.ordered) (r : Int) :
    band b r = .zero ↔ (r ≤ b.vMin ∨ b.vMax ≤ r) := by
  unfold Bounds.ordered at h
  unfold band
  by_cases h1 : b.eMin ≤ r ∧ r ≤ b.eMax <;> by_cases h2 : b.vMin < r ∧ r < b.eMin <;>
    by_cases h3 : b.eMax < r ∧ r < b.vMax <;> simp [h1, h2, h3] <;> omega

/-- Attainment always lies in `[0, 1]` and has a positive denominator. -/
theorem attainment_le_one (b : Bounds) (h : b.ordered) (r : Int) :
    0 < (attainment b r).den ∧ (attainment b r).num ≤ (attainment b r).den := by
  unfold Bounds.ordered at h
  unfold attainment band
  by_cases h1 : b.eMin ≤ r ∧ r ≤ b.eMax <;> by_cases h2 : b.vMin < r ∧ r < b.eMin <;>
    by_cases h3 : b.eMax < r ∧ r < b.vMax <;> simp [h1, h2, h3, Q.one, Q.zero] <;> omega

/-! ## Art. 6 — the IDE -/

/-- An indicator: weight in percentage points and its attainment, `none` when it could not be collected for
reasons not attributable to the CRI-SU (art. 6 n.º 3). -/
structure Indicator where
  weight : Nat
  att : Option Q

def availWeight : List Indicator → Nat
  | [] => 0
  | i :: is => (if i.att.isSome then i.weight else 0) + availWeight is

def totalWeight : List Indicator → Nat
  | [] => 0
  | i :: is => i.weight + totalWeight is

def weightedSum : List Indicator → Q
  | [] => Q.zero
  | i :: is => match i.att with
    | some a => Q.add (Q.scale i.weight a) (weightedSum is)
    | none => weightedSum is

/-- Source: Portaria 28/2024 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Score of one dimension (in
points): the weight of a missing indicator is split over the others in proportion to their weights,
i.e. total weight × weighted average of the available ones. With none available the text has no
rule, and the 0 is a choice of the model. -/
def dimensionScore (d : List Indicator) : Q :=
  let s := weightedSum d
  if availWeight d = 0 then Q.zero
  else ⟨totalWeight d * s.num, availWeight d * s.den⟩

def sumQ : List Q → Q
  | [] => Q.zero
  | q :: qs => Q.add q (sumQ qs)

/-- Source: Portaria 28/2024 [decreto] art. 6 n.º 1 (vigor 1900-01-01). IDE (0–100 scale, exact) as the sum of the dimension scores. -/
def ideExact (dims : List (List Indicator)) : Q := sumQ (dims.map dimensionScore)

/-- Source: Portaria 28/2024 [decreto] art. 6 n.º 4 (vigor 1900-01-01). IDE in tenths of a point, rounded half up to the tenth. -/
def ideTenths (dims : List (List Indicator)) : Nat :=
  let q := ideExact dims
  (20 * q.num + q.den) / (2 * q.den)

/-- Source: Portaria 28/2024 [anexo2] art. Anexo II (vigor 1900-01-01). Anexo II weights by dimension (Acesso, Qualidade, Eficiência, Integração de cuidados). -/
def annexIIWeights : List (List Nat) := [[9, 10, 9, 9], [9, 9, 9], [9], [9, 9, 9]]

/-- Anexo II weights total 100 %, and the «Eficiência» dimension has a single indicator. -/
theorem annexII_total : (annexIIWeights.map List.sum).sum = 100 ∧ (annexIIWeights[2]!).length = 1 := by decide

/-- Anexo II dimensions with every indicator collected and attaining `a`, except the ones listed in `missing`
(dimension index, indicator index). -/
def annexIIDims (missing : List (Nat × Nat)) (a : Q) : List (List Indicator) :=
  (annexIIWeights.zipIdx).map fun (ws, di) =>
    (ws.zipIdx).map fun (w, ii) => ⟨w, if (di, ii) ∈ missing then none else some a⟩

/-- Redistribution works where it can: a team that attains every indicator except a missing «Acesso» one still
scores 100,0. -/
theorem access_missing_redistributed : ideTenths (annexIIDims [(0, 1)] Q.one) = 1000 := by decide

/-- What the 0 chosen by the model does when the only «Eficiência» indicator is missing: a team that
attains everything else gets 91,0. Not a finding, because the portaria does not say that the weight
is lost. -/
theorem ide_910_if_missing_efficiency_counts_zero :
    ideTenths (annexIIDims [(2, 0)] Q.one) = 910 := by decide

/-- **Finding.** In a dimension whose only indicator is missing, art. 6 n.º 3 has no remaining
indicator to receive the weight. The 0 is the model's choice; the text gives no rule. -/
theorem ide_gap_single_indicator_dimension (w : Nat) :
    dimensionScore [⟨w, none⟩] = Q.zero := by
  simp [dimensionScore, availWeight]

/-! ## Art. 7 n.º 3, 13, 14, 15 — calendar -/

/-- Source: Portaria 28/2024 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The annual IDE result for civil year `y` is determined by 31 March of `y + 1`. -/
def ideResultDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Portaria 28/2024 [decreto] art. 13 (vigor 1900-01-01). The ULS determines the institutional incentives for civil year `y` by 31 March of `y + 1`. -/
def incentiveApuramentoDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Portaria 28/2024 [decreto] art. 14 n.º 1 (vigor 1900-01-01). CRI-SU activity report on year `y` to the ULS board by 31 March of `y + 1`. -/
def activityReportDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Portaria 28/2024 [decreto] art. 14 n.º 2 (vigor 1900-01-01). An audit, which the ULS may order (optional), must be concluded by 15 April of the year of assessment `t`. -/
def auditDeadline (t : Nat) : Date := ⟨t, 4, 15⟩

/-- Source: Portaria 28/2024 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Reasoned decision on the incentives communicated by 30 April. -/
def incentiveDecisionDeadline (t : Nat) : Date := ⟨t, 4, 30⟩

/-- Source: Portaria 28/2024 [decreto] art. 14 n.º 5 (vigor 1900-01-01). ULS monitoring report on the distribution of incentives by 31 July. -/
def ulsMonitoringDeadline (t : Nat) : Date := ⟨t, 7, 31⟩

/-- Source: Portaria 28/2024 [decreto] art. 14 n.º 6 (vigor 1900-01-01). DE-SNS report on execution of the previous year's PAII by 15 October. -/
def desnsReportDeadline (t : Nat) : Date := ⟨t, 10, 15⟩

/-- Source: Portaria 28/2024 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The CRI-SU contract-programme for year `y` is signed by 31 December of `y − 1`. -/
def contractSignDeadline (y : Nat) : Date := ⟨y - 1, 12, 31⟩

/-- Compliance with a deadline. -/
def onTime (act deadline : Date) : Bool := decide (act ≤ deadline)

/-- The art. 14 calendar is strictly ordered within the assessment year. -/
theorem art14_calendar_ordered (y : Nat) (t : Nat) (ht : t = y + 1) :
    activityReportDeadline y < auditDeadline t ∧ auditDeadline t < incentiveDecisionDeadline t ∧
    incentiveDecisionDeadline t < ulsMonitoringDeadline t ∧ ulsMonitoringDeadline t < desnsReportDeadline t := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> show Date.key _ < Date.key _ <;>
  simp only [activityReportDeadline, auditDeadline, incentiveDecisionDeadline, ulsMonitoringDeadline,
    desnsReportDeadline, Date.key] <;> subst ht <;> omega

/-- The ULS must fix the incentive value (art. 13) on the same last day the CRI-SU's activity report is due
(art. 14 n.º 1). -/
theorem incentive_apuramento_same_day_as_report (y : Nat) :
    incentiveApuramentoDeadline y = activityReportDeadline y := rfl

/-- The audit verifying the results (art. 14 n.º 2) may end after the incentive value is fixed (art. 13). -/
theorem audit_after_apuramento (y : Nat) : incentiveApuramentoDeadline y < auditDeadline (y + 1) := by
  show Date.key _ < Date.key _
  simp only [incentiveApuramentoDeadline, auditDeadline, Date.key]; omega

/-! ## Performance compensation — Regime scale, art. 9 and art. 22 -/

/-- Source: DL 103/2023 [anexo2] art. Anexo II (vigor 2023-12-21). Regime art. 27.º n.º 4 and anexo: monthly compensation for IDE `t` (tenths): 0 below 50, `VMM × (IDE − 50)/40` in [50; 90[, VMM from 90; returned ×400 to stay exact. -/
def compensationX400 (vmm : Cents) (t : Nat) : Int :=
  if t < 500 then 0 else if t < 900 then vmm * ((t : Int) - 500) else 400 * vmm

/-- Source: Portaria 28/2024 [decreto] art. 9 n.º 1 (vigor 1900-01-01). In the CRI-SU's year of constitution the compensation is 50 % of the Regime's monthly maximum (×400). -/
def firstYearCompensationX400 (vmm : Cents) : Int := 200 * vmm

/-- Source: Portaria 28/2024 [decreto] art. 9 n.º 2 (vigor 1900-01-01). After the IDE is determined each ULS regularises the amounts with effect from 1 January of the previous year (both directions): the amount due becomes the IDE-based one. -/
def firstYearRegularisedX400 (vmm : Cents) (t : Nat) : Int := compensationX400 vmm t

/-- Source: Portaria 28/2024 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Start of the regularisation effects: 1 January of the year before the one in which the IDE is determined. -/
def firstYearRegularisationFrom (apuramentoYear : Nat) : Date := ⟨apuramentoYear - 1, 1, 1⟩

/-- Source: Portaria 28/2024 [decreto] art. 22 n.º 1 (vigor 2024-12-04). Pilot-project CRI-SU (art. 17 n.º 3 or 4): compensation paid at 75 % of the monthly maximum (×400). -/
def pilotCompensationX400 (vmm : Cents) : Int := 300 * vmm

/-- Source: Portaria 28/2024 [decreto] art. 22 n.º 2 (vigor 2024-12-04). After the IDE, the ULS regularises only if the IDE-based amount exceeds what was paid (effects from the pilot's start date); otherwise the 75 % stands. -/
def pilotFinalX400 (vmm : Cents) (t : Nat) : Int :=
  if compensationX400 vmm t > pilotCompensationX400 vmm then compensationX400 vmm t
  else pilotCompensationX400 vmm

/-- A pilot top-up is due exactly when the IDE exceeds 80,0 (for a positive VMM). -/
theorem pilot_topup_iff (vmm : Cents) (hv : 0 < vmm) (t : Nat) :
    compensationX400 vmm t > pilotCompensationX400 vmm ↔ 800 < t := by
  simp only [Cents] at *
  unfold compensationX400 pilotCompensationX400
  by_cases h1 : t < 500 <;> by_cases h2 : t < 900 <;> simp [h1, h2]
  · omega
  · omega
  · constructor
    · intro h
      have : (300 : Int) < (t : Int) - 500 := by
        have := (Int.mul_lt_mul_left hv).mp (by simpa [Int.mul_comm] using h)
        exact this
      omega
    · intro h
      have : (300 : Int) < (t : Int) - 500 := by omega
      have := (Int.mul_lt_mul_left hv).mpr this
      simpa [Int.mul_comm] using this
  · constructor <;> intro <;> omega

/-- Pilot teams are never clawed back: the final amount is at least the 75 % paid. -/
theorem pilot_no_clawback (vmm : Cents) (t : Nat) : pilotCompensationX400 vmm ≤ pilotFinalX400 vmm t := by
  unfold pilotFinalX400
  split
  · next h => exact Int.le_of_lt h
  · exact Int.le_refl _

/-- A pilot CRI-SU in its year of constitution falls under both art. 9 n.º 1 (50 %) and art. 22 n.º 1 (75 %). -/
theorem first_year_vs_pilot_differ (vmm : Cents) (hv : 0 < vmm) :
    firstYearCompensationX400 vmm < pilotCompensationX400 vmm := by
  simp only [Cents] at *
  unfold firstYearCompensationX400 pilotCompensationX400; omega

/-! ## Art. 10 — care-integration supplement -/

/-- Source: Portaria 28/2024 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Monthly care-integration supplement for doctors in the CRI-SU: 500 €. -/
def supplementFull : Cents := 50000

/-- Source: Portaria 28/2024 [decreto] art. 10 n.º 4 (vigor 1900-01-01). When the normal working period varies from week to week, the monthly average (sum of weekly hours / number of weeks) is used; returned as (numerator, denominator). -/
def monthlyAverageHours (weeks : List Nat) : Nat × Nat := (weeks.sum, weeks.length)

/-- Source: Portaria 28/2024 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Monthly supplement: full for doctors of the core team; for a doctor (including a resident) included under art. 3 n.º 2, pro rata CRI-SU weekly hours over the normal weekly hours (floored to the cent). -/
def supplementMonthly (underArt3n2 : Bool) (criHours normalHours : Nat) : Cents :=
  if underArt3n2 then
    if normalHours = 0 then 0 else (50000 * (min criHours normalHours : Nat) / normalHours : Nat)
  else supplementFull

/-- Source: Portaria 28/2024 [decreto] art. 10 n.º 2 (vigor 1900-01-01). The supplement is paid 12 months a year. -/
def supplementAnnual (underArt3n2 : Bool) (criHours normalHours : Nat) : Cents :=
  12 * supplementMonthly underArt3n2 criHours normalHours

theorem supplement_le_full (b : Bool) (c n : Nat) : supplementMonthly b c n ≤ supplementFull := by
  unfold supplementMonthly supplementFull
  cases b
  · exact Int.le_refl _
  · simp only [if_true]
    split
    · decide
    · have : 50000 * min c n / n ≤ 50000 := by
        apply Nat.div_le_of_le_mul
        have := Nat.min_le_right c n
        calc 50000 * min c n ≤ 50000 * n := Nat.mul_le_mul_left _ this
          _ = n * 50000 := Nat.mul_comm _ _
      exact Int.ofNat_le.mpr this

/-- The 500 € supplement of art. 10 n.º 1 plus the compensation from IDE 90 (= VMM), added without
applying the limit of Regime art. 27.º n.º 4, is above VMM. Not a finding, because that number
limits the sum of the two. -/
theorem doctor_full_ide_exceeds_cap (vmm : Cents) (t : Nat) (ht : 900 ≤ t) :
    400 * supplementMonthly false 0 0 + compensationX400 vmm t > 400 * vmm := by
  simp only [Cents] at *
  unfold supplementMonthly supplementFull compensationX400
  have h1 : ¬ t < 500 := by omega
  have h2 : ¬ t < 900 := by omega
  simp only [h1, h2, if_false, Bool.false_eq_true]; omega

/-- The same sum for pilot doctors topped up to full VMM (art. 22 n.º 2). Not a finding, for the
same reason. -/
theorem pilot_doctor_full_ide_exceeds_cap (vmm : Cents) (hv : 0 < vmm) (t : Nat) (ht : 900 ≤ t) :
    400 * supplementMonthly false 0 0 + pilotFinalX400 vmm t > 400 * vmm := by
  simp only [Cents] at *
  unfold pilotFinalX400 supplementMonthly supplementFull compensationX400 pilotCompensationX400
  have h1 : ¬ t < 500 := by omega
  have h2 : ¬ t < 900 := by omega
  simp only [h1, h2, if_false, Bool.false_eq_true]
  split <;> omega

/-! ## Art. 12 — institutional incentives -/

/-- Source: Portaria 28/2024 [anexo4] art. Anexo IV (vigor 1900-01-01). Weights: user satisfaction 20 %, staff satisfaction 20 %, six continuous-improvement indicators at 10 % each. -/
def annexIVWeights : List Nat := [20, 20, 10, 10, 10, 10, 10, 10]

/-- Source: Portaria 28/2024 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Number of continuous-improvement indicators, negotiated between the ULS and the team from the art. 4 matrix. -/
def improvementIndicators : Nat := 6

/-- Anexo IV weights total 100 % and list exactly the six improvement indicators of art. 12 n.º 2. -/
theorem annexIV_consistent :
    annexIVWeights.sum = 100 ∧ (annexIVWeights.drop 2).length = improvementIndicators := by decide

/-- Source: Portaria 28/2024 [anexo5] art. Anexo V (vigor 1900-01-01). Share of the maximum (milli-percent) by result tier: < 75 none (1.º and 2.º escalões), [75; 95[ linear (end points not given: input), ≥ 95 full. Result in tenths. -/
def tierShare (resultTenths : Nat) (linearShare : Rate) : Rate :=
  if resultTenths < 750 then 0 else if resultTenths < 950 then linearShare else 100000

/-- Source: Portaria 28/2024 [anexo6] art. Anexo VI (vigor 1900-01-01). Maximum incentive by team size in ETC (35 weekly hours each): < 50 ETC 30 000 €, [50; 100[ 40 000 €, ≥ 100 ETC 50 000 €; input = total weekly normal hours of the team. -/
def maxIncentive (teamWeeklyHours : Nat) : Cents :=
  if teamWeeklyHours < 50 * 35 then 3000000 else if teamWeeklyHours < 100 * 35 then 4000000 else 5000000

/-- Source: Portaria 28/2024 [decreto] art. 12 n.º 3 (vigor 1900-01-01). The maximum applicable to a CRI-SU depends on its performance tier (anexo V) applied to the anexo VI maximum; exact, ×100000. -/
def tieredMaxX100000 (teamWeeklyHours resultTenths : Nat) (linearShare : Rate) : Int :=
  maxIncentive teamWeeklyHours * tierShare resultTenths linearShare

/-- Source: Portaria 28/2024 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Pro rata complete months of activity in the year, with a 6-month minimum (below it, nothing); exact, ×(100000·12). -/
def incentiveX1200000 (teamWeeklyHours resultTenths completeMonths : Nat) (linearShare : Rate) : Int :=
  if completeMonths < 6 then 0
  else tieredMaxX100000 teamWeeklyHours resultTenths linearShare * (min completeMonths 12 : Nat)

/-- Cliff at six months: 5 complete months give nothing, 6 give half the maximum (15 000 € for a small,
top-tier team). -/
theorem six_month_cliff (h r : Nat) (s : Rate) :
    incentiveX1200000 h r 5 s = 0 ∧
    incentiveX1200000 h r 6 s * 2 = incentiveX1200000 h r 12 s := by
  simp [incentiveX1200000]; omega

theorem small_team_six_months : incentiveX1200000 0 950 6 0 = 1500000 * 1200000 := by decide

end Law.Acts.Portaria_28_2024.P007
