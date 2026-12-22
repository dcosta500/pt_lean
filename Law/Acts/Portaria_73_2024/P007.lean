import Law.Common

/-!
# Portaria 73/2024 (IDE and institutional incentives of the CRI-SM; pilot projects), arts. 6-21 (batch 007)

## Articles formalized
* 6: IDE computation: Anexo II weights (sum 100 %), three-year validity, per-indicator valuation inputs,
  redistribution of the weight of an uncollectable indicator inside its dimension (n.º 3), IDE on a 0-100 scale
  rounded to tenths (n.º 4).
* 7: Anexo III valuation of each indicator (100 % / linear / 0 %), annual IDE result by 31 March for the
  previous calendar year.
* 9: first-year performance compensation = 50 % of the Regime's monthly maximum (VMM); regularisation after
  the IDE result with effects from 1 January of the previous year.
* 11: institutional incentives: Anexo IV weights (2 x 20 % + 6 x 10 %, six improvement indicators), Anexo V
  levels, Anexo VI maxima by ETC, proportionality to complete months with a six-month minimum.
* 12, 13: incentive calendar (31 March result and report, 15 April audit, 30 April decision, 31 July ULS report,
  15 October DE-SNS report on the previous year's PAII).
* 14: contrato-programa signed by 31 December of the year before the period.
* 16: the 15 pilot ULS and the replacement rule capped at 15 CRI.
* 21: pilot compensation = 75 % of VMM, regularised only upwards after the IDE.

## Modelling choices and readings
* IDE and incentive results are in tenths of a point (0..1000 = 0..100). Weights are milli-percent (`Rate`).
  Shares of VMM are in units of 1/4000 of VMM (so 50 % = 2000, 75 % = 3000); amounts are kept exact as
  `vmm * share` (divide by 4000 only when paying). VMM itself (Regime art. 27 n.º 4: 40 % of the highest base
  pay of the career) is a parameter.
* The Regime annex table (DL 103/2023, anexo II, read in the DB) maps the IDE to the compensation:
  `[0;50[ -> 0`, `[50;90[ -> VMM x (IDE-50)/40`, `[90;100] -> VMM`; it is copied locally (`regimeShare`).
* Anexo III "função linear, na proporção direta ou indireta": read as the share rising linearly from 0 at the
  edge of the acceptable variation to 100 % at the edge of the expected interval, on each side.
* Anexo V tier 3 "Função linear" between 75 and 95 is read by analogy with the Regime annex: 0 at 75, 100 % at 95.
* Art. 6 n.º 4 "arredondado às décimas": the tie rule is not given; half-up is used.
* Art. 13 n.º 5 "até 31 de julho de cada ano" is read as the year following the incentive year (the year of the
  decision of n.º 3).
* Art. 9 n.º 2 regularises in both directions; art. 21 n.º 2 only upwards ("superior ao que foi pago").
  For pilots the professional keeps 75 % of VMM whenever the IDE is below 80 (`pilot_keeps_excess_below_80`).
  This is the design of the text, recorded as a note.
* Arts. 9 and 21 both apply to a pilot CRI-SM in its year of constitution (50 % vs 75 %,
  `pilot_vs_first_year_gap`). Art. 21 (Capítulo V, pilots) is read as the special rule; note, not a finding.

## Notes (not findings)
* Anexo II gives the expected values and acceptable variations as "Em definição". For the pilots art. 16 n.º 2
  leaves their definition to the follow-up programme, so the gap is filled there; the band is an input here.
* Art. 14 n.º 2 says "conforme disposto no artigo 7.º do Regime"; Regime art. 7 (read in the DB) lists the
  contents of the contrato-programa and sets no date. The 31 December deadline is stated in art. 14 itself, so
  the reference changes nothing.
* Art. 16 n.º 4 says "projetos-piloto de CRI-SU" in a portaria on CRI-SM: drafting slip.
* Art. 9 n.º 2: the regularisation date (1 January of the previous year) can precede the constitution of a CRI-SM
  constituted mid-year; read as "from the start of activity".

## Findings
* Art. 6 n.º 3: an uncollectable indicator's weight «é dividida pelos restantes indicadores da mesma
  dimensão». In Anexo II the "Eficiência" dimension has a single indicator (8,5 %): if it cannot be
  collected for reasons not attributable to the CRI-SM, there is no other indicator to receive the
  weight (`efficiency_not_redistributable`). The portaria does not say what happens then: neither
  that the weight is lost nor that the scale is redone without it.
  `compensation_if_missing_efficiency_counts_zero` and `ide_915_if_missing_efficiency_counts_zero`
  show only what counting it as zero would do.

## Left out
* Anexo VII (PAII procedure), the content of the indicators, and art. 8 (outside the batch).
-/

namespace Law.Acts.Portaria_73_2024.P007

open Law

/-! ## Art. 6 / Anexo II: IDE indicators and weights -/

inductive Dimension | acesso | qualidade | eficiencia | integracao
  deriving DecidableEq, Repr

/-- Source: Portaria 73/2024 [anexo2] Anexo II (vigor 1900-01-01). Dimension and weight (milli-percent) of
the 12 IDE indicators, in table order. -/
def anexoII : List (Dimension × Nat) :=
  [(.acesso, 8500), (.acesso, 8500), (.acesso, 8500),
   (.qualidade, 8500), (.qualidade, 8500), (.qualidade, 8500), (.qualidade, 8500),
   (.eficiencia, 8500),
   (.integracao, 8500), (.integracao, 7000), (.integracao, 8000), (.integracao, 8500)]

def dimWeights (d : Dimension) : List Nat :=
  (anexoII.filter (fun p => p.1 == d)).map (·.2)

theorem anexoII_total : (anexoII.map (·.2)).sum = 100000 := by decide

theorem anexoII_dimension_totals :
    (dimWeights .acesso).sum = 25500 ∧ (dimWeights .qualidade).sum = 34000 ∧
    (dimWeights .eficiencia).sum = 8500 ∧ (dimWeights .integracao).sum = 32000 := by decide

/-- Source: Portaria 73/2024 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The Anexo II indicators, weights and
intervals are valid for three years from the year `start` they first apply to. -/
def anexoIIValid (start year : Nat) : Bool := start ≤ year && year < start + 3

/-- Exact non-negative fraction `num / den` (`den > 0` by construction). -/
structure Frac where
  num : Int
  den : Int
  deriving Repr, DecidableEq

def Frac.add (a b : Frac) : Frac := ⟨a.num * b.den + b.num * a.den, a.den * b.den⟩

/-- Source: Portaria 73/2024 [decreto] art. 6 n.º 3 (vigor 1900-01-01). When an indicator cannot be collected
for reasons not attributable to the CRI-SM (`notImputable`), its weight `missing` is split among the remaining
indicators `rest` of the same dimension in proportion to their weights: each `w` becomes
`w * (missing + Σrest) / Σrest`. `none` when the rule cannot operate (no remaining weight), and the plain
weights (missing weight lost) when the impossibility is imputable to the CRI-SM. -/
def redistribute (notImputable : Bool) (missing : Nat) (rest : List Nat) : Option (List Frac) :=
  if notImputable then
    if rest.sum = 0 then none
    else some (rest.map fun w => ⟨(w * (missing + rest.sum) : Nat), (rest.sum : Nat)⟩)
  else some (rest.map fun w => ⟨(w : Nat), 1⟩)

theorem sum_map_mul (l : List Nat) (t : Nat) : (l.map fun w => w * t).sum = l.sum * t := by
  induction l with
  | nil => simp
  | cons x xs ih => simp [List.sum_cons, ih, Nat.add_mul]

/-- The redistributed weights (common denominator `Σrest`) add up to the whole dimension weight. -/
theorem redistribute_preserves_dimension (missing : Nat) (rest : List Nat) :
    (rest.map fun w => w * (missing + rest.sum)).sum = (missing + rest.sum) * rest.sum := by
  rw [sum_map_mul, Nat.mul_comm]

/-- Finding: the Eficiência dimension has one indicator, so its weight cannot be redistributed. -/
theorem efficiency_not_redistributable :
    dimWeights .eficiencia = [8500] ∧ redistribute true 8500 [] = none := by decide

/-! ## Art. 7 n.º 1 / Anexo III: valuation of each indicator -/

/-- Expected interval `[eMin, eMax]` and acceptable variation `]vMin, vMax[` of an indicator (art. 6 n.º 2),
in the indicator's own unit. -/
structure Band where
  vMin : Int
  eMin : Int
  eMax : Int
  vMax : Int

def Band.wf (b : Band) : Prop := b.vMin < b.eMin ∧ b.eMin ≤ b.eMax ∧ b.eMax < b.vMax

inductive Valuation | full | linear | zero
  deriving DecidableEq, Repr

/-- Source: Portaria 73/2024 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Anexo III row selected by the
result `r` (unrounded, art. 6 n.º 4). -/
def classify (b : Band) (r : Int) : Valuation :=
  if b.eMin ≤ r ∧ r ≤ b.eMax then .full
  else if (b.vMin < r ∧ r < b.eMin) ∨ (b.eMax < r ∧ r < b.vMax) then .linear
  else .zero

/-- With a well-formed band the third Anexo III row (`r ≤ vMin ∨ r ≥ vMax`) is exactly the residual case:
the three rows neither overlap nor leave gaps. -/
theorem classify_zero_iff (b : Band) (h : b.wf) (r : Int) :
    classify b r = .zero ↔ (r ≤ b.vMin ∨ b.vMax ≤ r) := by
  unfold Band.wf at h
  unfold classify
  by_cases h1 : b.eMin ≤ r ∧ r ≤ b.eMax
  · rw [if_pos h1]; constructor
    · intro h; cases h
    · intro h; omega
  · rw [if_neg h1]
    by_cases h2 : (b.vMin < r ∧ r < b.eMin) ∨ (b.eMax < r ∧ r < b.vMax)
    · rw [if_pos h2]; constructor
      · intro h; cases h
      · intro h; omega
    · rw [if_neg h2]; constructor
      · intro _; omega
      · intro _; rfl

/-- Source: Portaria 73/2024 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Share of the indicator's weight
earned (Anexo III): 1, linear on each side between the variation edge (0) and the expected edge (1), or 0. -/
def score (b : Band) (r : Int) : Frac :=
  match classify b r with
  | .full => ⟨1, 1⟩
  | .zero => ⟨0, 1⟩
  | .linear => if r < b.eMin then ⟨r - b.vMin, b.eMin - b.vMin⟩ else ⟨b.vMax - r, b.vMax - b.eMax⟩

theorem score_bounded (b : Band) (h : b.wf) (r : Int) :
    0 ≤ (score b r).num ∧ (score b r).num ≤ (score b r).den ∧ 0 < (score b r).den := by
  unfold Band.wf at h
  unfold score classify
  by_cases h1 : b.eMin ≤ r ∧ r ≤ b.eMax
  · simp only [h1, and_self, if_true]; omega
  · by_cases h2 : (b.vMin < r ∧ r < b.eMin) ∨ (b.eMax < r ∧ r < b.vMax)
    · simp only [h1, h2, if_false, if_true]
      by_cases h3 : r < b.eMin
      · simp only [h3, if_true]; omega
      · simp only [h3, if_false]; omega
    · simp only [h1, h2, if_false]; omega

/-! ## Art. 6 n.º 4: IDE on 0-100, rounded to tenths -/

/-- IDE as an exact fraction of 100 points: Σ weight(milli-%) × score / 1000. -/
def ideExact (xs : List (Nat × Frac)) : Frac :=
  xs.foldl (fun acc p => acc.add ⟨(p.1 : Int) * p.2.num, 1000 * p.2.den⟩) ⟨0, 1⟩

/-- Source: Portaria 73/2024 [decreto] art. 6 n.º 4 (vigor 1900-01-01). IDE in tenths (0..1000),
rounded to the nearest tenth (half-up: the text gives no tie rule). -/
def ideTenths (xs : List (Nat × Frac)) : Int :=
  let f := ideExact xs
  (20 * f.num + f.den) / (2 * f.den)

/-! ## Regime annex: IDE -> compensation (local copy) -/

/-- Source: DL 103/2023 [anexo2] Anexo II (vigor 2023-12-21). Regime art. 27 n.º 5 and its annex: share of
VMM (units of 1/4000) for an IDE in tenths: `[0;50[ -> 0`, `[50;90[ -> (IDE-50)/40`, `[90;100] -> 1`. -/
def regimeShare (ide : Int) : Int :=
  if ide < 500 then 0 else if ide < 900 then 10 * (ide - 500) else 4000

theorem regimeShare_mono (a b : Int) (h : a ≤ b) : regimeShare a ≤ regimeShare b := by
  unfold regimeShare; split <;> split <;> (try split) <;> (try split) <;> omega

/-! ## Arts. 9 and 21: compensation in the first year and in the pilots -/

/-- Source: Portaria 73/2024 [decreto] art. 9 n.º 1 (vigor 1900-01-01). In the year of constitution of the
CRI-SM the compensation is 50 % of VMM (share 2000/4000). -/
def firstYearShare : Int := 2000

/-- Source: Portaria 73/2024 [decreto] art. 9 n.º 2 (vigor 1900-01-01). After the IDE result (of year `y`,
established in `y+1`), the per-professional regularisation (either sign, in VMM/4000 per month) and the date
from which it takes effect (1 January of the year before the apuramento). -/
def firstYearRegularisation (ide : Int) : Int := regimeShare ide - firstYearShare

def firstYearRegularisationEffect (apuramentoYear : Nat) : Date := ⟨apuramentoYear - 1, 1, 1⟩

/-- Source: Portaria 73/2024 [decreto] art. 21 n.º 1 (vigor 2024-12-04). Members of pilot CRI-SM (art. 16
n.º 3 or 4) receive 75 % of VMM (share 3000/4000). -/
def pilotShare : Int := 3000

/-- Source: Portaria 73/2024 [decreto] art. 21 n.º 2 (vigor 2024-12-04). After the IDE, the ULS pays the
difference only if the Regime amount exceeds what was paid, with effect from the start of the pilot. -/
def pilotFinalShare (ide : Int) : Int := max pilotShare (regimeShare ide)

def pilotTopUp (ide : Int) : Int := pilotFinalShare ide - pilotShare

theorem pilot_never_below_75 (ide : Int) : pilotShare ≤ pilotFinalShare ide := Int.le_max_left _ _

/-- The one-way regularisation leaves pilot professionals above the Regime amount exactly when IDE < 80. -/
theorem pilot_keeps_excess_below_80 (ide : Int) : regimeShare ide < pilotShare ↔ ide < 800 := by
  unfold regimeShare pilotShare; split <;> (try split) <;> omega

theorem pilot_vs_first_year_gap : pilotShare - firstYearShare = 1000 := by decide

/-- What counting the missing Eficiência weight as zero would do, with every other indicator at
95 %: the IDE would be 86,9 and the compensation 92,25 % of VMM (3690/4000), against 95,0 and the
full VMM if the 8,5 % were redistributed. Not a finding, because the portaria does not say that the
weight is lost. -/
theorem compensation_if_missing_efficiency_counts_zero :
    let others := (anexoII.filter (fun p => p.1 != .eficiencia)).map (fun p => (p.2, (⟨95, 100⟩ : Frac)))
    ideTenths others = 869 ∧ regimeShare 869 = 3690 ∧ regimeShare 950 = 4000 := by
  decide

/-- If the missing weight counted as zero, the IDE could not pass 91,5. Not a finding, for the same
reason. -/
theorem ide_915_if_missing_efficiency_counts_zero :
    ideTenths ((anexoII.filter (fun p => p.1 != .eficiencia)).map (fun p => (p.2, (⟨1, 1⟩ : Frac)))) = 915 := by
  decide

/-! ## Art. 7 n.º 3, 12, 13, 14: calendar -/

/-- Source: Portaria 73/2024 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The annual IDE of calendar year `y`
is established by 31 March of `y+1`. -/
def ideDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Portaria 73/2024 [decreto] art. 12 (vigor 1900-01-01). The incentives of calendar year `y` are
established by the ULS by 31 March of `y+1`. -/
def incentiveResultDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Portaria 73/2024 [decreto] art. 13 n.º 1, 2, 3, 5, 6 (vigor 1900-01-01). Deadlines for the
incentives of year `y`: activity report (31 March `y+1`), optional audit concluded (15 April), reasoned
decision (30 April), ULS monitoring report (31 July), DE-SNS report on the PAII of `y` (15 October `y+1`). -/
structure IncentiveCalendar where
  report : Date
  audit : Date
  decision : Date
  ulsReport : Date
  desnsReport : Date

def incentiveCalendar (y : Nat) : IncentiveCalendar :=
  ⟨⟨y + 1, 3, 31⟩, ⟨y + 1, 4, 15⟩, ⟨y + 1, 4, 30⟩, ⟨y + 1, 7, 31⟩, ⟨y + 1, 10, 15⟩⟩

/-- Source: Portaria 73/2024 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The audit is discretionary and must
respect the contraditório; it is in time if concluded by the audit deadline. -/
def auditValid (ordered contraditorio : Bool) (concluded : Date) (y : Nat) : Bool :=
  ordered && contraditorio && decide (concluded ≤ (incentiveCalendar y).audit)

/-- The incentive calendar is ordered: result and report, then audit, decision, ULS and DE-SNS reports. -/
theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem date_lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

theorem incentiveCalendar_ordered (y : Nat) :
    incentiveResultDeadline y ≤ (incentiveCalendar y).audit ∧
    (incentiveCalendar y).report ≤ (incentiveCalendar y).audit ∧
    (incentiveCalendar y).audit < (incentiveCalendar y).decision ∧
    (incentiveCalendar y).decision < (incentiveCalendar y).ulsReport ∧
    (incentiveCalendar y).ulsReport < (incentiveCalendar y).desnsReport := by
  simp only [incentiveCalendar, incentiveResultDeadline, date_le_iff, date_lt_iff, Date.key]; omega

/-- Source: Portaria 73/2024 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The contrato-programa for period
`y` is signed by 31 December of `y-1` and must include the additional service portfolio when one was agreed. -/
def contractDeadline (y : Nat) : Date := ⟨y - 1, 12, 31⟩

def contractCompliant (y : Nat) (signed : Date) (additionalAgreed additionalIncluded : Bool) : Bool :=
  decide (signed ≤ contractDeadline y) && (!additionalAgreed || additionalIncluded)

theorem contract_before_period (y : Nat) (h : 1 ≤ y) : contractDeadline y < ⟨y, 1, 1⟩ := by
  simp only [contractDeadline, date_lt_iff, Date.key]; omega

/-! ## Art. 11: institutional incentives -/

/-- Source: Portaria 73/2024 [anexo4] Anexo IV (vigor 1900-01-01). Incentive weights (milli-%): users'
satisfaction, professionals' satisfaction, six continuous-improvement indicators. -/
def anexoIV : List Nat := [20000, 20000, 10000, 10000, 10000, 10000, 10000, 10000]

/-- Source: Portaria 73/2024 [decreto] art. 11 n.º 1, 2 (vigor 1900-01-01). Weights from Anexo IV, valid
one year; the six improvement indicators are negotiated from the art. 4 matrix. -/
def incentiveWeights : List Nat := anexoIV

theorem anexoIV_consistent : incentiveWeights.sum = 100000 ∧ (incentiveWeights.drop 2).length = 6 := by
  decide

/-- Source: Portaria 73/2024 [anexo5] Anexo V (vigor 1900-01-01). Share (1/4000) of the maximum by result
in tenths: below 75 none, 75-95 linear (read 0 at 75, 100 % at 95), 95 or more 100 %. -/
def incentiveLevelShare (r : Int) : Int :=
  if r < 750 then 0 else if r < 950 then 20 * (r - 750) else 4000

/-- Anexo V tier 1 (< 50): no incentives and ULS intervention. -/
def ulsIntervention (r : Int) : Bool := decide (r < 500)

/-- Source: Portaria 73/2024 [anexo6] Anexo VI (vigor 1900-01-01). Maximum incentive (cents) by ETC
(in hundredths of ETC of 35 h/week): < 50 -> 30 000 €, [50; 100[ -> 40 000 €, ≥ 100 -> 50 000 €. -/
def maxByEtc (etcCenti : Nat) : Int :=
  if etcCenti < 5000 then 3000000 else if etcCenti < 10000 then 4000000 else 5000000

/-- Source: Portaria 73/2024 [decreto] art. 11 n.º 3, 4, 5 (vigor 1900-01-01). Incentive (exact, in units
of 1/48000 cent): the Anexo VI maximum, times the Anexo V level share, proportional to complete months of
activity in the year (`months ≤ 12`), nothing below six months. -/
def incentiveScaled (etcCenti : Nat) (result : Int) (months : Nat) : Int :=
  if months < 6 then 0 else maxByEtc etcCenti * incentiveLevelShare result * (min months 12 : Nat)

theorem incentive_six_month_cliff (e : Nat) (r : Int) :
    incentiveScaled e r 5 = 0 ∧ incentiveScaled e r 6 * 2 = incentiveScaled e r 12 := by
  simp only [incentiveScaled]; constructor
  · rfl
  · simp; omega

theorem incentive_le_max (e : Nat) (r : Int) (m : Nat) :
    incentiveScaled e r m ≤ maxByEtc e * 48000 := by
  have hm : 0 ≤ maxByEtc e := by unfold maxByEtc; split <;> (try split) <;> omega
  have hs0 : 0 ≤ incentiveLevelShare r := by unfold incentiveLevelShare; split <;> (try split) <;> omega
  have hs : incentiveLevelShare r ≤ 4000 := by unfold incentiveLevelShare; split <;> (try split) <;> omega
  have hk : ((min m 12 : Nat) : Int) ≤ 12 := by omega
  unfold incentiveScaled
  split
  · omega
  · have h1 : maxByEtc e * incentiveLevelShare r ≤ maxByEtc e * 4000 := Int.mul_le_mul_of_nonneg_left hs hm
    have h2 : maxByEtc e * incentiveLevelShare r * ((min m 12 : Nat) : Int)
        ≤ maxByEtc e * incentiveLevelShare r * 12 :=
      Int.mul_le_mul_of_nonneg_left hk (Int.mul_nonneg hm hs0)
    omega

/-! ## Art. 16: pilot projects -/

inductive PilotULS
  | amadoraSintra | arcoRibeirinho | baixoAlentejo | braga | casteloBranco | coimbra | lisboaOcidental
  | louresOdivelas | matosinhos | medioTejo | nordeste | oeste | regiaoAveiro | santoAntonio | tamegaSousa
  deriving DecidableEq, Repr

/-- Source: Portaria 73/2024 [decreto] art. 16 n.º 1, 3 (vigor 2024-12-04). The 15 ULS whose dedicated
local mental-health teams are the pilot projects. -/
def pilots : List PilotULS :=
  [.amadoraSintra, .arcoRibeirinho, .baixoAlentejo, .braga, .casteloBranco, .coimbra, .lisboaOcidental,
   .louresOdivelas, .matosinhos, .medioTejo, .nordeste, .oeste, .regiaoAveiro, .santoAntonio, .tamegaSousa]

/-- Source: Portaria 73/2024 [decreto] art. 16 n.º 4 (vigor 2024-12-04). A pilot may be moved to another
establishment by despacho of the health minister when one listed pilot cannot be created, provided the total
does not exceed 15 CRI. -/
def maxPilots : Nat := 15

def mayReplace (cannotCreate despacho : Bool) (failed replacements : Nat) : Bool :=
  cannotCreate && despacho && decide (pilots.length - failed + replacements ≤ maxPilots)

theorem pilots_fill_cap : pilots.length = maxPilots ∧ pilots.Nodup := by decide

/-- Replacements can only be one-for-one with the listed pilots that fail. -/
theorem replacement_one_for_one (f r : Nat) (hf : f ≤ 15) :
    mayReplace true true f r = true ↔ r ≤ f := by
  have : pilots.length = 15 := by decide
  simp only [mayReplace, this, maxPilots, Bool.true_and, decide_eq_true_eq]; omega

end Law.Acts.Portaria_73_2024.P007
