import Law.Common

/-!
# DRR 24/2000/A — Azores support for whaleboats (botes e lanchas baleeiras), batch 007

Text: DB consolidated version (vigor as cited per definition).

## Articles formalized
* art. 3 (form and mandatory content of the cooperation / financing contracts; signatories, delegation);
* art. 5 (despacho fixing the application deadline published by 31 January; incomplete applications not accepted);
* art. 7 (recovery support: classified vessels in the Region, eligible works, up to 75 % of the cost);
* art. 8 (conservation support: up to 75 % (bote) / 80 % (lancha), further limited by the regatta table, with
  inter-group / Triângulo regattas counted twice);
* art. 8-B (training: courses of at least 12 theoretical + 12 practical hours, up to 80 % of trainer and fuel cost);
* art. 9 (payment schedules: recovery 50/30/20 %, the others in a single instalment);
* art. 11 (safety equipment: classified seaworthy vessels, up to 75 %);
* art. 19-C (boathouses: construction 30/30/40 %, acquisition 10/90 %);
* art. 23 (full refund of the user's own investment if the vessel is withdrawn within five years).

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent; caps are exact `cost * rate` in units of 10⁻⁵ cent (no rounding stated).
  «Até» percentages are ceilings: the awarded amount is an input checked against them.
* Art. 8: the n.º 2 ceiling and the n.º 3 / n.º 5 regatta ceiling are both applied (`conservationCap` = min).
  `regatta_cap_le_general` shows the regatta table never exceeds n.º 2, so n.º 2 binds only through the top
  row («mais de 8 regatas»). Zero regattas gives 0 % («exclusivamente em função do número de regatas»).
* Art. 8 n.º 4 / n.º 6: a doubled regatta counts as 2 (`effectiveRegattas local doubled = local + 2 * doubled`).
  Whether a regatta qualifies for doubling (inter-group for botes, Triângulo ↔ Graciosa/Terceira for lanchas) is a
  Bool classification made by the caller, through the count `doubled`.
* Art. 8-B n.º 2: «mínimo de duração de vinte e quatro horas, divididas por doze horas teóricas e doze horas
  práticas» read as at least 12 h of each (which implies the 24 h total). The amount «em função do número de
  formandos e cursos» is left to the administration; only the 80 % ceiling is computed.
* Art. 9 n.º 1 and art. 19-C: the instalment percentages are applied to the awarded support (`base`). Art. 9 says
  «do valor global do orçamento»; read as the budget of the support, since applying 100 % of the works budget
  would exceed the art. 7 n.º 2 75 % ceiling. `recovery_literal_exceeds_cap` shows the literal works-budget
  reading pays more than the cap whenever the budget is positive. Noted, not claimed as a finding.
* Art. 9 n.º 1 b) / 19-C n.º 2 b): an instalment is due once at least 50 % of the work is executed.
* Art. 23: «nos cinco anos subsequentes ao investimento» = from the investment date (inclusive) to the same
  calendar day five years later (exclusive). Eligible items: hull, masts, oars, sails, engines.
* Art. 5 n.º 1: the despacho for activities of year `Y + 1` must be published by 31 January of year `Y`.
  Art. 5 n.º 2 is a necessary condition only (acceptance also needs art. 6); the completeness of the art. 4 n.º 2
  documents is a Bool input.

## Notes (not findings)
* The art. 8 conservation cap for botes reaches 75 % only above 8 effective regattas; with one inter-group regatta
  (counted 2) a bote is still in the 30 % band (`one_doubled_regatta_still_30`).
* Art. 9 n.º 3 mentions support for «licenciamento» for maritime-tourism use, not in this batch; only its
  single-instalment rule is encoded.
* Art. 3 n.º 3 (representation of legal persons) and n.º 6 (optional extra clauses) carry no decidable condition.

## Findings
None.
-/

namespace Law.Acts.DRR_24_2000_A.P007

open Law

/-! ## Art. 3 — contracts -/

/-- Who signs for the Region. -/
inductive RegionSignatory
  | secretary          -- secretário regional da tutela
  | regionalDirector   -- director regional da Cultura, by delegation
  | subdelegate        -- by subdelegation from the director
  deriving DecidableEq, Repr

/-- A contract as relevant for art. 3. -/
structure Contract where
  written : Bool
  signatory : RegionSignatory
  delegated : Bool        -- secretary delegated in the regional director (n.º 2)
  subdelegated : Bool     -- regional director subdelegated (n.º 2)
  signedByPromoter : Bool
  identifiesParties : Bool
  citesDLR13_98A : Bool    -- reference to DLR 13/98/A
  citesRegulation : Bool   -- reference to this regulation
  clauseDescription : Bool -- n.º 5 a)
  clauseMeans : Bool       -- n.º 5 b)
  clauseDates : Bool       -- n.º 5 c)
  deriving Repr

/-- Source: DRR 24/2000/A [corpo] art. 3 n.º 2 (vigor 1900-01-01). The Region's signatory is competent: the secretary, or the director under delegation, or a subdelegate under delegation and subdelegation. -/
def signatoryCompetent (c : Contract) : Bool :=
  match c.signatory with
  | .secretary => true
  | .regionalDirector => c.delegated
  | .subdelegate => c.delegated && c.subdelegated

/-- Source: DRR 24/2000/A [corpo] art. 3 n.º 1, n.º 5 (vigor 1900-01-01). Contract form is valid: written, signed by the competent regional signatory and the promoter, with the mandatory identification, references and clauses a) to c). -/
def contractFormValid (c : Contract) : Bool :=
  c.written && signatoryCompetent c && c.signedByPromoter &&
  c.identifiesParties && c.citesDLR13_98A && c.citesRegulation &&
  c.clauseDescription && c.clauseMeans && c.clauseDates

/-- Source: DRR 24/2000/A [corpo] art. 3 n.º 4 (vigor 1900-01-01). Contract duration equals the project's and may span more than one calendar year: no upper bound in years. -/
def contractDurationValid (contractYears projectYears : Nat) : Bool :=
  contractYears == projectYears

theorem subdelegate_needs_delegation (c : Contract) (h : c.signatory = .subdelegate)
    (hv : contractFormValid c = true) : c.delegated = true := by
  simp [contractFormValid, signatoryCompetent, h] at hv
  exact hv.1.1.1.1.1.1.1.2.1

/-! ## Art. 5 — deadlines -/

/-- Source: DRR 24/2000/A [corpo] art. 5 n.º 1 (vigor 2015-01-29). The despacho fixing the application deadline for activities of `activityYear` is timely iff published by 31 January of the preceding year. -/
def despachoTimely (publication : Date) (activityYear : Nat) : Bool :=
  activityYear ≥ 1 && decide (publication ≤ ⟨activityYear - 1, 1, 31⟩)

/-- Source: DRR 24/2000/A [corpo] art. 5 n.º 2 (vigor 2015-01-29). Necessary condition for acceptance: all art. 4 n.º 2 documents delivered by the deadline fixed in the despacho. -/
def notRejectedForDocuments (allDocsDelivered : Bool) (lastDelivery deadline : Date) : Bool :=
  allDocsDelivered && decide (lastDelivery ≤ deadline)

theorem incomplete_always_rejected (d dl : Date) :
    notRejectedForDocuments false d dl = false := rfl

/-! ## Vessels and caps -/

inductive Vessel
  | bote    -- bote baleeiro
  | lancha  -- lancha baleeira
  deriving DecidableEq, Repr

/-- Exact ceiling `cost * rate` (10⁻⁵ cent). -/
def cap (cost : Cents) (r : Rate) : Int := scaled cost r

/-- An award (in cents) respects a ceiling of rate `r` on `cost`. -/
def withinCap (award cost : Cents) (r : Rate) : Bool :=
  decide (award * 100000 ≤ cap cost r)

/-! ## Art. 7 — recovery -/

inductive RecoveryWork
  | hull      -- a) cascos, cavername, cabina, mastros, remos, ...
  | sails     -- b) velas
  | engines   -- c) grande recuperação e aquisição de motores
  deriving DecidableEq, Repr

/-- Source: DRR 24/2000/A [corpo] art. 7 n.º 1 (vigor 2015-01-29). Recovery support covers every classified vessel existing in the Region, for the works in a) to c). -/
def recoveryEligible (classified inRegion : Bool) (_w : RecoveryWork) : Bool :=
  classified && inRegion

/-- Source: DRR 24/2000/A [corpo] art. 7 n.º 2 (vigor 2015-01-29). Recovery support of botes and lanchas: up to 75 % of the cost of the works. -/
def recoveryRate : Rate := 75000

/-- Source: DRR 24/2000/A [corpo] art. 7 n.º 1, n.º 2 (vigor 2015-01-29). An award for recovery is admissible iff the vessel is eligible and the award is at most 75 % of the cost. -/
def recoveryAdmissible (classified inRegion : Bool) (w : RecoveryWork) (award cost : Cents) : Bool :=
  recoveryEligible classified inRegion w && withinCap award cost recoveryRate

/-! ## Art. 8 — conservation -/

inductive ConservationWork
  | painting       -- a) pintura e calafetagem (lanchas)
  | ropes          -- b) substituição de cabos
  | sailRepair     -- c) reparação dos panos das velas
  | engineService  -- d) revisão de motores (lanchas)
  deriving DecidableEq, Repr

/-- Source: DRR 24/2000/A [corpo] art. 8 n.º 1 (vigor 2015-01-29). Conservation works eligible for the vessel type: caulking within a) and engine service d) are for lanchas; a) painting applies to both. -/
def conservationEligible (classified inRegion : Bool) (v : Vessel) (w : ConservationWork) : Bool :=
  classified && inRegion &&
  match w with
  | .engineService => v == .lancha
  | _ => true

/-- Source: DRR 24/2000/A [corpo] art. 8 n.º 2 (vigor 2015-01-29). General conservation ceiling: 75 % (bote), 80 % (lancha). -/
def conservationGeneralRate : Vessel → Rate
  | .bote => 75000
  | .lancha => 80000

/-- Source: DRR 24/2000/A [corpo] art. 8 n.º 4, n.º 6 (vigor 2015-01-29). Regattas requiring travel between island groups (botes) or between the Triângulo and Graciosa/Terceira (lanchas) count twice. -/
def effectiveRegattas (ordinary doubled : Nat) : Nat := ordinary + 2 * doubled

/-- Source: DRR 24/2000/A [corpo] art. 8 n.º 3 (vigor 2015-01-29). Bote ceiling by regattas: 1-2 30 %, 3-5 40 %, 6-8 50 %, more than 8 75 %; none without regattas. -/
def boteRegattaRate (n : Nat) : Rate :=
  if n = 0 then 0 else if n ≤ 2 then 30000 else if n ≤ 5 then 40000
  else if n ≤ 8 then 50000 else 75000

/-- Source: DRR 24/2000/A [corpo] art. 8 n.º 5 (vigor 2015-01-29). Lancha ceiling by regattas: 1-2 30 %, 3-5 50 %, 6-8 70 %, more than 8 80 %; none without regattas. -/
def lanchaRegattaRate (n : Nat) : Rate :=
  if n = 0 then 0 else if n ≤ 2 then 30000 else if n ≤ 5 then 50000
  else if n ≤ 8 then 70000 else 80000

def regattaRate : Vessel → Nat → Rate
  | .bote, n => boteRegattaRate n
  | .lancha, n => lanchaRegattaRate n

/-- Source: DRR 24/2000/A [corpo] art. 8 n.º 2, n.º 3, n.º 5 (vigor 2015-01-29). Applicable conservation ceiling: the lower of the general and the regatta ceiling, regattas counted with doubling. -/
def conservationRate (v : Vessel) (ordinary doubled : Nat) : Rate :=
  min (conservationGeneralRate v) (regattaRate v (effectiveRegattas ordinary doubled))

/-- Source: DRR 24/2000/A [corpo] art. 8 (vigor 2015-01-29). A conservation award is admissible iff the work is eligible and within the applicable ceiling. -/
def conservationAdmissible (classified inRegion : Bool) (v : Vessel) (w : ConservationWork)
    (ordinary doubled : Nat) (award cost : Cents) : Bool :=
  conservationEligible classified inRegion v w &&
  withinCap award cost (conservationRate v ordinary doubled)

/-- The regatta table never exceeds the n.º 2 ceiling, so the effective rate is the table rate. -/
theorem regatta_cap_le_general (v : Vessel) (n : Nat) :
    regattaRate v n ≤ conservationGeneralRate v := by
  cases v <;> simp only [regattaRate, boteRegattaRate, lanchaRegattaRate, conservationGeneralRate] <;>
    (repeat' split) <;> decide

theorem conservationRate_eq_table (v : Vessel) (o d : Nat) :
    conservationRate v o d = regattaRate v (effectiveRegattas o d) := by
  have := regatta_cap_le_general v (effectiveRegattas o d)
  unfold conservationRate; exact Int.min_eq_right this

/-- The general ceiling is reached only above 8 effective regattas. -/
theorem general_rate_only_above_eight (v : Vessel) (n : Nat) :
    regattaRate v n = conservationGeneralRate v ↔ 8 < n := by
  cases v <;> simp only [regattaRate, boteRegattaRate, lanchaRegattaRate, conservationGeneralRate] <;>
    (repeat' split) <;> (constructor <;> intro h) <;> first | omega | (exfalso; revert h; decide) | decide

/-- The regatta ceiling is monotone in the number of regattas. -/
theorem regatta_rate_monotone (v : Vessel) (m n : Nat) (h : m ≤ n) :
    regattaRate v m ≤ regattaRate v n := by
  cases v <;> simp only [regattaRate, boteRegattaRate, lanchaRegattaRate] <;>
    (repeat' split) <;> first | decide | omega

/-- Without regattas there is no conservation support for either vessel. -/
theorem no_regattas_no_support (v : Vessel) : conservationRate v 0 0 = 0 := by
  cases v <;> decide

theorem one_doubled_regatta_still_30 (v : Vessel) : conservationRate v 0 1 = 30000 := by
  cases v <;> decide

/-- At every regatta count from 3 up the lancha ceiling is strictly above the bote ceiling. -/
theorem lancha_above_bote (n : Nat) (h : 3 ≤ n) : boteRegattaRate n < lanchaRegattaRate n := by
  simp only [boteRegattaRate, lanchaRegattaRate]; (repeat' split) <;> first | decide | omega

/-! ## Art. 8-B — training -/

/-- Source: DRR 24/2000/A [corpo] art. 8-B n.º 2 (vigor 2015-01-29). A course qualifies iff it has at least 12 theoretical and 12 practical hours (minimum 24 hours). -/
def courseEligible (theoryHours practiceHours : Nat) : Bool :=
  decide (12 ≤ theoryHours ∧ 12 ≤ practiceHours)

/-- Source: DRR 24/2000/A [corpo] art. 8-B n.º 3 (vigor 2015-01-29). Training support: up to 80 % of the costs with the trainer and with the support boat's fuel. -/
def trainingRate : Rate := 80000

/-- Source: DRR 24/2000/A [corpo] art. 8-B n.º 2, n.º 3 (vigor 2015-01-29). A training award is admissible iff the course qualifies and the award is at most 80 % of trainer plus fuel costs. -/
def trainingAdmissible (theoryHours practiceHours : Nat) (award trainerCost fuelCost : Cents) : Bool :=
  courseEligible theoryHours practiceHours && withinCap award (trainerCost + fuelCost) trainingRate

theorem course_at_least_24 (t p : Nat) (h : courseEligible t p = true) : 24 ≤ t + p := by
  simp [courseEligible] at h; omega

/-- 24 hours alone are not enough: 20 theoretical + 4 practical fails. -/
theorem total_24_not_sufficient : courseEligible 20 4 = false := by decide

/-! ## Art. 9 — payment schedules -/

/-- Source: DRR 24/2000/A [corpo] art. 9 n.º 1 (vigor 2015-01-29). Cumulative share (milli-percent) of the recovery support due: 50 % on award of the work to the shipyard, +30 % at 50 % executed, +20 % on completion. -/
def recoveryCumulativeRate (adjudicated : Bool) (pctExecuted : Nat) : Rate :=
  if !adjudicated then 0
  else if pctExecuted ≥ 100 then 100000
  else if pctExecuted ≥ 50 then 80000
  else 50000

/-- Source: DRR 24/2000/A [corpo] art. 9 n.º 2, n.º 3, n.º 4 (vigor 2015-01-29). Conservation, licensing and training support are paid in a single instalment. -/
def singleInstalments : Nat := 1

/-- Source: DRR 24/2000/A [corpo] art. 9 n.º 1 (vigor 2015-01-29). Cumulative amount (10⁻⁵ cent) of the recovery support due, on base `base`. -/
def recoveryCumulative (base : Cents) (adjudicated : Bool) (pctExecuted : Nat) : Int :=
  scaled base (recoveryCumulativeRate adjudicated pctExecuted)

theorem recovery_schedule_complete (base : Cents) :
    recoveryCumulative base true 100 = base * 100000 := by
  simp [recoveryCumulative, recoveryCumulativeRate, scaled]

/-- Under the literal reading (percentages of the works budget), the completed schedule pays the whole budget,
which exceeds the art. 7 n.º 2 ceiling of 75 % for every positive budget. -/
theorem recovery_literal_exceeds_cap (budget : Cents) (h : 0 < budget) :
    cap budget recoveryRate < recoveryCumulative budget true 100 := by
  simp only [cap, recoveryCumulative, recoveryCumulativeRate, recoveryRate, scaled, Cents, Rate] at *
  simp; omega

/-! ## Art. 11 — safety equipment -/

/-- Source: DRR 24/2000/A [corpo] art. 11 (vigor 2015-01-29). Safety-equipment support: classified seaworthy botes and lanchas, up to 75 % of the expenses. -/
def safetyAdmissible (classified seaworthy : Bool) (award expenses : Cents) : Bool :=
  classified && seaworthy && withinCap award expenses 75000

/-! ## Art. 19-C — boathouses -/

/-- Source: DRR 24/2000/A [corpo] art. 19-C n.º 2 (vigor 2015-01-29). Cumulative share due for construction: 30 % after the start, +30 % at 50 % executed, remaining 40 % after the final report. -/
def constructionCumulativeRate (started : Bool) (pctExecuted : Nat) (finalReport : Bool) : Rate :=
  if !started then 0
  else if finalReport then 100000
  else if pctExecuted ≥ 50 then 60000
  else 30000

/-- Source: DRR 24/2000/A [corpo] art. 19-C n.º 3 (vigor 2015-01-29). Cumulative share due for acquisition: 10 % at the promissory contract, 90 % at the deed. -/
def acquisitionCumulativeRate (promissory deed : Bool) : Rate :=
  (if promissory then 10000 else 0) + (if deed then 90000 else 0)

/-- Source: DRR 24/2000/A [corpo] art. 19-C n.º 1 (vigor 2015-01-29). Supported costs: construction or acquisition of buildings for storing classified botes. -/
def boathouseEligible (forClassifiedBotes : Bool) : Bool := forClassifiedBotes

theorem construction_schedule_complete : constructionCumulativeRate true 100 true = 100000 := rfl
theorem acquisition_schedule_complete : acquisitionCumulativeRate true true = 100000 := rfl

/-- Unlike art. 9 n.º 1 (50 % up front), the construction schedule pays only 30 % before execution reaches half. -/
theorem construction_upfront_below_recovery :
    constructionCumulativeRate true 0 false < recoveryCumulativeRate true 0 := by decide

/-! ## Art. 23 — refund -/

inductive RefundItem | hull | masts | oars | sails | engines
  deriving DecidableEq, Repr

/-- Source: DRR 24/2000/A [corpo] art. 23 (vigor 1900-01-01). The vessel is withdrawn within the five years following the investment (investment date inclusive, same day five years later exclusive). -/
def withinFiveYears (investment withdrawal : Date) : Bool :=
  decide (investment ≤ withdrawal) && decide (withdrawal < ⟨investment.y + 5, investment.m, investment.d⟩)

/-- Source: DRR 24/2000/A [corpo] art. 23 (vigor 1900-01-01). Refund to the user entity: its whole own investment in hull, masts, oars, sails and engines if the vessel is taken from it within five years; otherwise nothing. -/
def refund (ownInvestment : Cents) (_item : RefundItem) (investment withdrawal : Date) (withdrawn : Bool) : Cents :=
  if withdrawn && withinFiveYears investment withdrawal then ownInvestment else 0

theorem refund_cliff :
    refund 100000 .hull ⟨2020, 3, 1⟩ ⟨2025, 2, 28⟩ true = 100000 ∧
    refund 100000 .hull ⟨2020, 3, 1⟩ ⟨2025, 3, 1⟩ true = 0 := by decide

end Law.Acts.DRR_24_2000_A.P007
