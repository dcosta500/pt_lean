import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 327/2003 (aid regulation for forest-health and forest-fire prevention), part 7

## Articles formalized
[anexo] 3 (definitions: producer organisations, forest spaces "incultos há mais de seis anos", biotic / abiotic
agents), 7 (access to the forest-health aids: partnership, plan with investments not beyond 30 Sep 2008, area
conditions, monitoring committee), 8 (80 % non-repayable grant), 12 (access to the fire-prevention aids: plan
compatibility, territorial relevance, conditions per aid type, more than two producers with none above 50 % of the
area, n.º 6 exception), 13 (grant of 50 % on vehicles, 80 % otherwise), 14 (eligible expenses: lists of n.ºs 1-2,
general expenses up to 10 %, 250 €/ha, 300 000 € per beneficiary for mobile surveillance except central
administration, 30 000 € per vehicle, despacho ceilings of n.º 3 as a parameter), 18 (60 business-day decision
period from receipt, approval within the budget, refusal after three consecutive periods of budget insufficiency),
20 (contract within 30 days of the notification of approval).
Triaged: none.

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`); grants are kept exact as `Cents × Rate` (units of
  10⁻⁵ cent, `Law.scaled`) because the text does not say how to round. Areas in ares (1 ha = 100 a), so the
  250 €/ha ceiling is exactly 250 cents per are.
* Judgement conditions ("dimensão adequada", "coerente", "devidamente fundamentados", "relevância territorial",
  favourable opinion) are `Bool` inputs.
* "não ultrapassem a data limite de 30 de Setembro de 2008" (7 n.º 2, 12 n.º 3 a)) is read as last investment
  date ≤ 2008-09-30.
* 12 n.º 5: "mais de dois produtores" is ≥ 3 producers; "mais de 50 %" is strict, so exactly 50 % passes
  (`n5_half_passes`). Areas are per-producer naturals.
* 14 n.º 2 e): "até 10% do investimento total elegível" is read with the base = the other eligible n.º 2
  expenses (reading A, `generalCapA`); reading the base as including the general expenses themselves (reading B,
  `9·g ≤ base`) is strictly more generous: one ninth of the base passes B and fails A (`general_readings_differ`). Note only.
* 14 n.º 3 and n.º 4 both apply: the eligible risk-reduction expense is the least of the claim, the despacho
  ceiling (parameter `despachoMax`, not in the DB text) and 250 €/ha.
* 18 n.º 2: "60 dias úteis a contar da data de recepção" counted with `Law.Prazos.addC` over business days of a
  calendar `C` (receipt day excluded); `decision_period_floor` shows it is always ≥ 82 calendar days.
* 18 n.º 4: decision periods are a list of outcomes, newest last; refusal when the last three are all
  "not approved for budget insufficiency".
* 20 n.º 1: notification is to both the applicant and IFADAP; the 30 days are read as consecutive calendar days
  (the portaria gives no counting rule) from the later of the two notifications.

## Notes (not findings)
* The 30 Sep 2008 investment limit (7 n.º 2, 12 n.º 3 a)) is spent: every plan must end by then
  (`no_investment_after_2008`).
* 12 n.º 6 repeats as conditions of the exception the "relevância territorial" already required by n.º 2.
* 14 n.º 5 caps mobile surveillance per beneficiary, including operating costs (n.º 2 b)), with no period stated.
* With 14 n.º 4 and 13 b), the risk-reduction grant is at most 200 €/ha (`reduction_grant_per_ha`); with 14 n.º 6 and
  13 a), the grant per vehicle is at most 15 000 € (`vehicle_grant_max`).
* 18 n.º 1 (competence, delegation) and 20 n.ºs 2-3 (optional advances and guarantees) are organisational /
  discretionary and not modelled beyond flags.

## Findings
None.

## Left out
The beneficiary definitions and the decision periods of art. 18 n.º 4 are outside the batch; the despacho ceilings of
14 n.º 3 are a parameter.
-/

namespace Law.Acts.Portaria_327_2003.P007

open Law

/-! ## Art. 3 — definitions -/

/-- Kinds of entity relevant to art. 3 a). -/
inductive EntityKind
  | assocProdutoresFlorestais
  | coopProdutoresFlorestais
  | coopAgricola
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 327/2003 [anexo] art. 3 a) (vigor 1900-01-01). Producer organisations: forest producers'
associations and cooperatives, and agricultural cooperatives only if they have a forest section. -/
def isOrgProdutoresFlorestais (k : EntityKind) (hasForestSection : Bool) : Bool :=
  match k with
  | .assocProdutoresFlorestais => true
  | .coopProdutoresFlorestais => true
  | .coopAgricola => hasForestSection
  | .other => false

/-- Land use for art. 3 e); `inculto y` = uncultivated for `y` full years. -/
inductive LandUse
  | arvoredoFlorestal
  | silvoPastoril
  | inculto (years : Nat)
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 327/2003 [anexo] art. 3 e) (vigor 1900-01-01). «incultos há mais de seis anos». -/
def incultoMinYears : Nat := 6

/-- Source: Portaria 327/2003 [anexo] art. 3 e) (vigor 1900-01-01). Forest spaces: forest trees, silvo-pastoral
use, or uncultivated for more than six years (strict). -/
def isEspacoFlorestal : LandUse → Bool
  | .arvoredoFlorestal => true
  | .silvoPastoril => true
  | .inculto y => decide (y > incultoMinYears)
  | .other => false

/-- Agents for art. 3 c)-d). -/
inductive Agent
  | microorganism (epidemic : Bool)
  | invertebrate (pest : Bool)
  | fire
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 327/2003 [anexo] art. 3 c) d) (vigor 1900-01-01). Biotic agents: micro-organisms with
epidemic behaviour or invertebrates that become pests; the abiotic agent is fire. -/
def isBiotic : Agent → Bool
  | .microorganism e => e
  | .invertebrate p => p
  | _ => false

def isAbiotic : Agent → Bool
  | .fire => true
  | _ => false

theorem inculto_six_not_forest : isEspacoFlorestal (.inculto 6) = false := by decide

/-! ## Art. 7-8 — forest-health aids -/

/-- Source: Portaria 327/2003 [anexo] art. 7 n.º 2 (vigor 2004-02-17). Last date for the investments of the plan
(also art. 12 n.º 3 a)). -/
def investmentLimit : Date := ⟨2008, 9, 30⟩

structure HealthApp where
  partnershipWithHealthEntity : Bool   -- n.º 1
  planPresented : Bool                 -- n.º 2
  planHasDiagnosisAndActions : Bool
  planCoherentAndEffective : Bool
  lastInvestment : Date
  areaDimensionAdequate : Bool         -- n.º 3 a)
  bordersSimilarRiskArea : Bool        -- n.º 3 b)
  adequateTransitionArea : Bool
  committeeWithPartners : Bool         -- n.º 4
  deriving Repr

/-- Source: Portaria 327/2003 [anexo] art. 7 n.º 1 n.º 2 n.º 3 n.º 4 (vigor 2004-02-17). Access to the
forest-health aids: partnership, multi-year plan with investments not beyond 30 Sep 2008, adequate area not
bordering a similar-risk area unless an adequate transition area exists, and a monitoring committee. -/
def healthAccess (a : HealthApp) : Bool :=
  a.partnershipWithHealthEntity && a.planPresented && a.planHasDiagnosisAndActions &&
  a.planCoherentAndEffective && decide (a.lastInvestment ≤ investmentLimit) &&
  a.areaDimensionAdequate && (!a.bordersSimilarRiskArea || a.adequateTransitionArea) &&
  a.committeeWithPartners

/-- Source: Portaria 327/2003 [anexo] art. 8 (vigor 1900-01-01). Non-repayable grant rate: 80 %. -/
def healthRate : Rate := 80000

/-- Source: Portaria 327/2003 [anexo] art. 8 (vigor 1900-01-01). Grant = 80 % of eligible expenses (exact). -/
def healthGrant (eligible : Cents) : Int := scaled eligible healthRate

theorem no_investment_after_2008 (a : HealthApp) (h : healthAccess a = true) :
    a.lastInvestment ≤ investmentLimit := by
  simp only [healthAccess, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1.1.1.2

/-! ## Art. 12 — access to the fire-prevention aids -/

structure FireApp where
  compatibleWithPlans : Bool           -- n.º 1
  territorialRelevance : Bool          -- n.º 2
  seeksReduction : Bool                -- n.º 3 aids
  seeksDetection : Bool                -- n.º 4 aids
  -- n.º 3
  preventionPlanDelimited : Bool
  planDiagnosisAndActions : Bool
  planCoherentAndEffective : Bool
  lastInvestment : Date
  unitCoherence : Bool
  fuelDiscontinuity : Bool             -- initially or as result of the intervention
  -- n.º 4
  actionPlanCoversLifetime : Bool
  includesOffSeasonPrevention : Bool
  changesWatchPosts : Bool             -- installs or relocates postos de vigia
  dgfFavourableOpinion : Bool
  -- n.º 5-6
  byProducers : Bool
  producerAreas : List Nat
  dulyJustified : Bool
  regionalised : Bool
  preventionCoherence : Bool
  deriving Repr

/-- Source: Portaria 327/2003 [anexo] art. 12 n.º 3 (vigor 2004-02-17). Conditions for the ignition/progression
risk-reduction aids. -/
def reductionOk (a : FireApp) : Bool :=
  a.preventionPlanDelimited && a.planDiagnosisAndActions && a.planCoherentAndEffective &&
  decide (a.lastInvestment ≤ investmentLimit) && a.unitCoherence && a.fuelDiscontinuity

/-- Source: Portaria 327/2003 [anexo] art. 12 n.º 4 (vigor 2004-02-17). Conditions for detection and early
intervention aids; the DGF prior opinion is needed only when watch posts are installed or relocated. -/
def detectionOk (a : FireApp) : Bool :=
  a.actionPlanCoversLifetime && a.includesOffSeasonPrevention &&
  (!a.changesWatchPosts || a.dgfFavourableOpinion)

/-- Source: Portaria 327/2003 [anexo] art. 12 n.º 5 (vigor 2004-02-17). More than two producers, none holding more
than 50 % of the total intervention area. -/
def multiProducerOk (areas : List Nat) : Bool :=
  decide (areas.length > 2) && areas.all (fun s => decide (2 * s ≤ areas.sum))

/-- Source: Portaria 327/2003 [anexo] art. 12 n.º 6 (vigor 2004-02-17). Exception to n.º 5 in duly justified
cases, ensuring regional character, territorial relevance and prevention coherence. -/
def n6Exception (a : FireApp) : Bool :=
  a.dulyJustified && a.regionalised && a.territorialRelevance && a.preventionCoherence

/-- Source: Portaria 327/2003 [anexo] art. 12 n.º 1 n.º 2 n.º 3 n.º 4 n.º 5 n.º 6 (vigor 2004-02-17). Access to the
fire-prevention aids. -/
def fireAccess (a : FireApp) : Bool :=
  a.compatibleWithPlans && a.territorialRelevance &&
  (!a.seeksReduction || reductionOk a) && (!a.seeksDetection || detectionOk a) &&
  (!a.byProducers || multiProducerOk a.producerAreas || n6Exception a)

theorem n5_needs_three (areas : List Nat) (h : multiProducerOk areas = true) : 3 ≤ areas.length := by
  simp only [multiProducerOk, Bool.and_eq_true, decide_eq_true_eq] at h; omega

/-- A producer holding exactly half of the area does not block n.º 5. -/
theorem n5_half_passes : multiProducerOk [50, 25, 25] = true := by decide

theorem n5_majority_fails : multiProducerOk [51, 25, 24] = false := by decide

/-! ## Art. 13-14 — grant rates and eligible expenses -/

/-- Source: Portaria 327/2003 [anexo] art. 13 a) (vigor 2004-02-17). 50 % on vehicle purchases. -/
def vehicleRate : Rate := 50000

/-- Source: Portaria 327/2003 [anexo] art. 13 b) (vigor 2004-02-17). 80 % on the other eligible expenses. -/
def otherRate : Rate := 80000

/-- Source: Portaria 327/2003 [anexo] art. 14 n.º 4 (vigor 2004-02-17). 250 € per hectare = 250 cents per are. -/
def reductionCapPerAre : Cents := 250

/-- Source: Portaria 327/2003 [anexo] art. 14 n.º 5 (vigor 2004-02-17). 300 000 € per beneficiary. -/
def mobileCap : Cents := 30000000

/-- Source: Portaria 327/2003 [anexo] art. 14 n.º 6 (vigor 2004-02-17). 30 000 € per vehicle. -/
def vehicleCap : Cents := 3000000

/-- Risk-reduction expenses claimed under the n.º 1 categories a)-m). -/
structure ReductionClaim where
  claimed : Cents
  areaAres : Nat
  deriving Repr

/-- Source: Portaria 327/2003 [anexo] art. 14 n.º 1 n.º 3 n.º 4 (vigor 2004-02-17). Eligible risk-reduction
expense: least of the claim, the despacho ceiling and 250 €/ha. -/
def reductionEligible (c : ReductionClaim) (despachoMax : Cents) : Cents :=
  min (max c.claimed 0) (min despachoMax (reductionCapPerAre * c.areaAres))

/-- Source: Portaria 327/2003 [anexo] art. 13 b) (vigor 2004-02-17). Grant on risk-reduction expenses (80 %). -/
def reductionGrant (c : ReductionClaim) (despachoMax : Cents) : Int :=
  scaled (reductionEligible c despachoMax) otherRate

/-- The risk-reduction grant never exceeds 200 € per hectare (2 €/are, exact units). -/
theorem reduction_grant_per_ha (c : ReductionClaim) (d : Cents) :
    reductionGrant c d ≤ 200 * 100000 * c.areaAres := by
  simp only [reductionGrant, reductionEligible, scaled, otherRate, reductionCapPerAre]
  unfold Cents at *
  have : min (max c.claimed 0) (min d (250 * (c.areaAres : Int))) ≤ 250 * (c.areaAres : Int) :=
    Int.le_trans (Int.min_le_right _ _) (Int.min_le_right _ _)
  omega

/-- Detection and early-intervention expenses (n.º 2 a)-e)). -/
structure DetectionClaim where
  fixedStructures : Cents          -- a)
  mobileSurveillance : Cents       -- b) incl. operating costs
  vehicles : List Cents            -- c) cost of each vehicle
  vehiclesComplementary : Bool     -- c) complementary to b)
  equipment : Cents                -- d)
  equipmentComplementary : Bool    -- d) complementary to a)-c)
  general : Cents                  -- e)
  centralAdmin : Bool              -- n.º 5 exemption
  deriving Repr

/-- Source: Portaria 327/2003 [anexo] art. 14 n.º 2 c) n.º 6 (vigor 2004-02-17). Eligible vehicle expense: each
vehicle capped at 30 000 €, only when complementary to b). -/
def vehiclesEligible (c : DetectionClaim) : Cents :=
  if c.vehiclesComplementary then (c.vehicles.map (fun v => min (max v 0) vehicleCap)).sum else 0

/-- Source: Portaria 327/2003 [anexo] art. 14 n.º 2 a) b) d) n.º 5 (vigor 2004-02-17). Eligible non-vehicle,
non-general expense: mobile surveillance capped at 300 000 € except for the central administration; equipment
only when complementary. -/
def otherEligible (c : DetectionClaim) : Cents :=
  max c.fixedStructures 0 +
  (if c.centralAdmin then max c.mobileSurveillance 0 else min (max c.mobileSurveillance 0) mobileCap) +
  (if c.equipmentComplementary then max c.equipment 0 else 0)

/-- Source: Portaria 327/2003 [anexo] art. 14 n.º 2 e) (vigor 2004-02-17). General expenses up to 10 % of the total
eligible investment, reading A: base excludes the general expenses (floored to the cent). -/
def generalCapA (c : DetectionClaim) : Cents := (vehiclesEligible c + otherEligible c) / 10

/-- Reading B of 14 n.º 2 e): `g ≤ 10 % (base + g)`, i.e. `9 g ≤ base`. -/
def generalOkB (base g : Int) : Bool := decide (10 * g ≤ base + g)

/-- Source: Portaria 327/2003 [anexo] art. 14 n.º 2 e) (vigor 2004-02-17). Eligible general expenses (reading A). -/
def generalEligible (c : DetectionClaim) : Cents := min (max c.general 0) (generalCapA c)

/-- Source: Portaria 327/2003 [anexo] art. 13 a) b) (vigor 2004-02-17). Grant on detection expenses: 50 % on
vehicles, 80 % on the rest (exact units). -/
def detectionGrant (c : DetectionClaim) : Int :=
  scaled (vehiclesEligible c) vehicleRate + scaled (otherEligible c + generalEligible c) otherRate

/-- Reading B is strictly more generous: general expenses of one ninth of the base pass under B and fail
under A, for every positive base. -/
theorem general_readings_differ (k : Int) (h : 0 < k) :
    generalOkB (9 * k) k = true ∧ ¬ (10 * k ≤ 9 * k) := by
  simp only [generalOkB, decide_eq_true_eq]; omega

/-- With reading A, general expenses are at most 10 % of the base. -/
theorem general_le_tenth (c : DetectionClaim) :
    10 * generalEligible c ≤ vehiclesEligible c + otherEligible c := by
  simp only [generalEligible, generalCapA]
  unfold Cents at *
  have := Int.min_le_right (max c.general 0) ((vehiclesEligible c + otherEligible c) / 10)
  omega

/-- Per vehicle, the grant is at most 15 000 € (exact units). -/
theorem vehicle_grant_max (v : Cents) :
    scaled (min (max v 0) vehicleCap) vehicleRate ≤ 1500000 * 100000 := by
  simp only [scaled, vehicleCap, vehicleRate]
  unfold Cents at *
  have := Int.min_le_right (max v 0) 3000000
  omega

/-! ## Art. 18 — decision -/

/-- Source: Portaria 327/2003 [anexo] art. 18 n.º 2 (vigor 1900-01-01). 60 business days to decide. -/
def decisionDays : Nat := 60

/-- Source: Portaria 327/2003 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Decision deadline (day number) counted in
business days of calendar `C` from the receipt day (excluded). -/
def decisionDeadline (C : Law.Prazos.Cal) (receipt : Nat) : Nat :=
  Law.Prazos.addC C.biz receipt decisionDays

/-- "60 dias úteis" always take at least 82 calendar days, for every calendar. -/
theorem decision_period_floor (C : Law.Prazos.Cal) (s : Nat) : s + 82 ≤ decisionDeadline C s := by
  have h1 := (Law.Prazos.bizW_bounds s 60 (by decide)).1
  have h2 := Law.Prazos.addC_sub C.biz Law.Prazos.bizW (Law.Prazos.biz_sub_bizW C) s 60
  simp only [decisionDeadline, decisionDays] at *
  omega

inductive PeriodOutcome
  | approved
  | insufficientBudget
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 327/2003 [anexo] art. 18 n.º 3 n.º 4 (vigor 1900-01-01). Applications are approved within the
budget; an application not approved for budget insufficiency in three consecutive decision periods is refused
(list of periods, newest last). -/
def refusedForBudget (hist : List PeriodOutcome) : Bool :=
  match hist.reverse with
  | .insufficientBudget :: .insufficientBudget :: .insufficientBudget :: _ => true
  | _ => false

theorem two_insufficient_not_refused :
    refusedForBudget [.insufficientBudget, .insufficientBudget] = false := by decide

/-! ## Art. 20 — contract -/

/-- Source: Portaria 327/2003 [anexo] art. 20 n.º 1 (vigor 1900-01-01). 30 days to sign the contract. -/
def contractDays : Nat := 30

/-- Source: Portaria 327/2003 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Last day to sign the IFADAP contract:
30 calendar days after the later of the notifications to the applicant and to IFADAP. -/
def contractDeadline (notifApplicant notifIfadap : Date) : Date :=
  Date.addDays (if notifApplicant ≤ notifIfadap then notifIfadap else notifApplicant) contractDays

/-- Source: Portaria 327/2003 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Whether a contract signed on `signed` is
within the period. -/
def contractInTime (notifApplicant notifIfadap signed : Date) : Bool :=
  decide (signed ≤ contractDeadline notifApplicant notifIfadap)

example : contractDeadline ⟨2004, 3, 1⟩ ⟨2004, 3, 3⟩ = ⟨2004, 4, 2⟩ := by decide +kernel

end Law.Acts.Portaria_327_2003.P007
