import Law.Common

/-!
# Lei 7-A/2016 (Orçamento do Estado para 2016), art. 214

## Articles formalized
* 214 (medida excecional de isenção parcial de contribuições): authorization to the Government to set, by portaria,
  a 50 % reduction of the social-security contribution rate for producers of raw milk ("leite cru") and of pork
  ("carne de suíno"), both as self-employed workers and as employers in respect of the workers at their service.

## Modelling choices and readings
* The article is an authorization ("fica o Governo autorizado a determinar, por portaria"): the reduction applies
  only once the portaria is issued, which is a `Bool` input. Whether the "condições especiais" of CRC art. 100
  n.º 1 b) hold is a judgment fact, also a `Bool` input.
* As employer, the reduction covers only the employer rate "em relação aos trabalhadores ao seu serviço"; the
  worker's own share of those employees is not mentioned and is left unreduced.
* Rates in milli-percent (`Law.Rate`). The text does not say how to round; `reducedRate` floors and
  `reducedRate_exact_of_even` shows it is exact for every rate with an even number of milli-percent.

## Findings
None.

## Left out
The base rates themselves (set in the Código dos Regimes Contributivos), the content of the portaria.
-/

namespace Law.Acts.Lei_7_A_2016.P028

open Law

/-- Activity sectors relevant to art. 214. -/
inductive Sector | rawMilk | pork | other
  deriving DecidableEq, Repr

/-- Which contribution is being computed. -/
inductive Contribution
  | selfEmployed          -- producer's own contribution as trabalhador independente
  | employerForWorkers    -- producer as entidade empregadora, for workers at its service
  | workerShare           -- the employee's own share (not covered by the article)
  deriving DecidableEq, Repr

/-- Source: Lei 7-A/2016 [corpo] art. 214 (vigor 1900-01-01). Producers covered: raw-milk and pork producers. -/
def coveredSector : Sector → Bool
  | .rawMilk => true
  | .pork => true
  | .other => false

/-- Source: Lei 7-A/2016 [corpo] art. 214 (vigor 1900-01-01). Contributions covered: self-employed and employer rate. -/
def coveredContribution : Contribution → Bool
  | .selfEmployed => true
  | .employerForWorkers => true
  | .workerShare => false

/-- Source: Lei 7-A/2016 [corpo] art. 214 (vigor 1900-01-01). Reduction applies: special conditions of CRC art. 100
n.º 1 b) hold, the portaria was issued, sector and contribution covered. -/
def reductionApplies (specialConditions portariaIssued : Bool) (s : Sector) (c : Contribution) : Bool :=
  specialConditions && portariaIssued && coveredSector s && coveredContribution c

/-- Source: Lei 7-A/2016 [corpo] art. 214 (vigor 1900-01-01). Reduction of 50 % of the rate (floored milli-percent). -/
def reducedRate (r : Rate) : Rate := (r * 50 : Int) / 100

/-- Source: Lei 7-A/2016 [corpo] art. 214 (vigor 1900-01-01). Applicable contribution rate under the measure. -/
def applicableRate (specialConditions portariaIssued : Bool) (s : Sector) (c : Contribution) (base : Rate) : Rate :=
  if reductionApplies specialConditions portariaIssued s c then reducedRate base else base

/-- The authorization is not self-executing: without the portaria the rate is never reduced. -/
theorem no_portaria_no_reduction (sc : Bool) (s : Sector) (c : Contribution) (r : Rate) :
    applicableRate sc false s c r = r := by
  simp [applicableRate, reductionApplies]

/-- The employees' own share is never reduced, whatever the sector. -/
theorem worker_share_unreduced (sc p : Bool) (s : Sector) (r : Rate) :
    applicableRate sc p s .workerShare r = r := by
  simp [applicableRate, reductionApplies, coveredContribution]

/-- The halving is exact whenever the rate has an even number of milli-percent. -/
theorem reducedRate_exact_of_even (k : Int) : reducedRate (2 * k) = k := by
  show (2 * k * 50 : Int) / 100 = k
  omega

/-- For a non-negative rate the measure never raises it and never cuts below half. -/
theorem applicable_between_half_and_base (sc p : Bool) (s : Sector) (c : Contribution) (r : Int) (h : 0 ≤ r) :
    2 * applicableRate sc p s c r ≥ r - 1 ∧ applicableRate sc p s c r ≤ r := by
  unfold applicableRate
  split
  · show 2 * ((r * 50 : Int) / 100) ≥ r - 1 ∧ (r * 50 : Int) / 100 ≤ r
    exact ⟨by omega, by omega⟩
  · show 2 * r ≥ r - 1 ∧ r ≤ r
    exact ⟨by omega, by omega⟩

end Law.Acts.Lei_7_A_2016.P028
