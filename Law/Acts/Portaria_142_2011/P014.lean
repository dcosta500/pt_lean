import Law.Common

/-!
# Portaria 142/2011 — Regulamento of the national natural-gas transmission network (RNTGN), batch 014

## Articles formalized (all, [anexo])
53 (hydraulic test of pressure-regulating stations: ≥ 1,2 × MOP, stress ≤ 95 % of yield, ≥ 1 hour at constant
corrected pressure, factory-certificate exemption, air/nitrogen only on recognised difficulty),
57 (odorisation at delivery points; detectability at one fifth of the lower flammability limit; opt-out for
directly connected clients with request + authorisation, barred for partially odorised cross-border gas),
62 (n.º 9 valves follow the type B interval; n.º 15 imperfections at hoop stress ≥ 40 % SMYS must be cut out or
definitively repaired; n.º 19 more than three pipe lengths replaced → strength and tightness tests; n.º 21 isolation,
depressurisation and, if necessary, inerting before work; n.º 23 a) pressure reduction when the procedure cannot run
at normal operating pressure),
67 (immediate notification when people, property or system integrity are at risk; preliminary accident report to the
licensing entity within 48 hours).

## Modelling choices and readings
* Pressures are natural numbers in a single unit chosen by the caller (e.g. kPa); ratios are kept exact by
  cross-multiplication (1,2 × MOP ↔ `10 * test ≥ 12 * mop`; 95 % ↔ `100 * stress ≤ 95 * yield`;
  40 % ↔ `100 * hoop ≥ 40 * smys`). Stresses likewise in one common unit.
* Art. 53 n.º 3 "pressão se mantiver constante, corrigida do efeito da temperatura": the caller supplies the
  temperature-corrected initial and final pressures; "constant" = equal.
* Art. 53 n.º 2 compatibility with the test pressures of special parts, art. 53 n.º 5 "reconhecida dificuldade",
  art. 62 n.º 15 b) adequacy of the repair method, art. 62 n.º 21 "se necessário" are Bool inputs.
* Art. 57 n.º 2: detectability is modelled as the detection concentration (gas in air, any unit) being at most
  one fifth of the lower flammability limit (`5 * detect ≤ lfl`).
* Art. 57 n.º 4: the opt-out applies only to clients directly connected to the RNTGN; it never applies at delivery
  points to the RNDGN (`rndgn_always_odorised`).
* Art. 62 n.º 19 "mais de três varas": strictly more than 3 (`replacedLengths > 3`).
* Art. 67 n.º 6: the 48 hours are counted from the accident (the text gives no other trigger), in whole hours.

## Notes (not findings)
* Art. 62 n.º 7 refers to Quadro VI ("ver documento original"): the inspection intervals themselves are missing from
  the DB text, so the type A / type B intervals are inputs (`intervalB`); n.º 9 is encoded relative to them.
* Art. 62 n.º 14 and n.º 17 say nearly the same (hot work on a pipeline in service only if the specification and
  techniques make it safe); redundancy, encoded once (`hotWorkAllowed`).
* Art. 67 n.º 6 speaks of "acidente" while the rest of the article speaks of "incidente"; the 48-hour report is
  encoded for accidents only, as written.

## Findings
None.

## Left out
Record-keeping and report contents (art. 53 n.º 7, art. 62 n.º 5, art. 67 n.º 2), procedural duties without a
decidable condition (art. 62 n.º 1-4, 10-13, 16, 18, 20, 22, 24; art. 67 n.º 1, 3, 4, 7), art. 57 n.º 1 and 3.
-/

namespace Law.Acts.Portaria_142_2011.P014

/-! ## Art. 53 — tests of pressure-regulating stations (PRP) -/

/-- Inputs for the hydraulic test of the main gas circuit of a PRP. Pressures in one unit, stresses in one unit. -/
structure PrpTest where
  mop : Nat                 -- maximum operating pressure
  testPressure : Nat
  maxStress : Nat           -- stress in the most loaded section at the test pressure
  yieldStress : Nat         -- load corresponding to the elastic limit of the material
  compatibleWithParts : Bool -- compatible with the test pressures of special parts
  durationMin : Nat         -- duration of the hold, in minutes
  pInitialCorr : Nat        -- temperature-corrected initial pressure
  pFinalCorr : Nat          -- temperature-corrected final pressure
  deriving Repr

/-- Source: Portaria 142/2011 [anexo] art. 53 n.º 1 (vigor 1900-01-01). Test pressure at least 1,2 × the maximum operating pressure. -/
def pressureHighEnough (t : PrpTest) : Bool := 12 * t.mop ≤ 10 * t.testPressure

/-- Source: Portaria 142/2011 [anexo] art. 53 n.º 2 (vigor 1900-01-01). Test pressure keeps stress ≤ 95 % of yield and is compatible with special parts. -/
def pressureNotExcessive (t : PrpTest) : Bool :=
  100 * t.maxStress ≤ 95 * t.yieldStress && t.compatibleWithParts

/-- Source: Portaria 142/2011 [anexo] art. 53 n.º 3 (vigor 1900-01-01). Satisfactory: at least one hour with constant temperature-corrected pressure. -/
def testSatisfactory (t : PrpTest) : Bool :=
  60 ≤ t.durationMin && t.pInitialCorr == t.pFinalCorr

/-- Test fluids. -/
inductive Fluid | water | air | nitrogen
  deriving DecidableEq, Repr

/-- Source: Portaria 142/2011 [anexo] art. 53 n.º 5 (vigor 1900-01-01). Air or nitrogen only where testing with water is recognisedly difficult. -/
def fluidAllowed (f : Fluid) (recognisedDifficultyWithWater : Bool) : Bool :=
  match f with
  | .water => true
  | .air | .nitrogen => recognisedDifficultyWithWater

/-- Source: Portaria 142/2011 [anexo] art. 53 n.º 4 (vigor 1900-01-01). Regulators, meters, filters, other equipment or the whole PRP may be exempt if accompanied by a factory test certificate. -/
def mayBeExempt (hasFactoryCertificate : Bool) : Bool := hasFactoryCertificate

/-- Source: Portaria 142/2011 [anexo] art. 53 n.º 1-5 (vigor 1900-01-01). The test requirement is met: exempt, or a valid satisfactory test with an allowed fluid. -/
def prpTestOk (exemptCert : Bool) (t : PrpTest) (f : Fluid) (difficulty : Bool) : Bool :=
  mayBeExempt exemptCert ||
  (pressureHighEnough t && pressureNotExcessive t && testSatisfactory t && fluidAllowed f difficulty)

/-- The n.º 1 lower bound is monotone: raising the test pressure never breaks it (only n.º 2 caps it). -/
theorem pressureHighEnough_mono (t : PrpTest) (p : Nat) (h : t.testPressure ≤ p)
    (hk : pressureHighEnough t = true) : pressureHighEnough { t with testPressure := p } = true := by
  simp [pressureHighEnough] at *; omega

/-- A pressure drop (after temperature correction) fails the test regardless of duration. -/
theorem drop_fails (t : PrpTest) (h : t.pFinalCorr < t.pInitialCorr) : testSatisfactory t = false := by
  simp [testSatisfactory]; intro _; omega

/-! ## Art. 57 — odorisation -/

/-- Delivery point kinds. -/
inductive Delivery | toRNDGN | directClient
  deriving DecidableEq, Repr

/-- Source: Portaria 142/2011 [anexo] art. 57 n.º 2, 4 (vigor 1900-01-01). Must the gas be odorised at this delivery point? Direct clients may opt out with express request and licensing authorisation, except for partially odorised cross-border gas. -/
def mustOdorise (d : Delivery) (clientRequested authorised crossBorderPartial : Bool) : Bool :=
  match d with
  | .toRNDGN => true
  | .directClient => !(clientRequested && authorised && !crossBorderPartial)

/-- Source: Portaria 142/2011 [anexo] art. 57 n.º 2 (vigor 1900-01-01). Odorisation adequate: smell detectable at a gas-in-air concentration of one fifth of the lower flammability limit. -/
def odorisationAdequate (detectionConc lfl : Nat) : Bool := 5 * detectionConc ≤ lfl

theorem rndgn_always_odorised (r a c : Bool) : mustOdorise .toRNDGN r a c = true := rfl

/-- Partially odorised cross-border gas cannot be left un-odorised for a direct client. -/
theorem crossBorder_no_optout (r a : Bool) : mustOdorise .directClient r a true = true := by
  cases r <;> cases a <;> rfl

/-- The opt-out needs both the request and the authorisation. -/
theorem optout_needs_both (r a c : Bool) (h : mustOdorise .directClient r a c = false) :
    r = true ∧ a = true ∧ c = false := by
  cases r <;> cases a <;> cases c <;> simp_all [mustOdorise]

/-! ## Art. 62 — maintenance, modification and repair -/

/-- Source: Portaria 142/2011 [anexo] art. 62 n.º 9 (vigor 1900-01-01). Valve operability and leak inspections follow the maximum type B interval (Quadro VI value supplied as input). -/
def valveInspectionOnTime (daysSinceLast intervalB : Nat) : Bool := daysSinceLast ≤ intervalB

/-- Source: Portaria 142/2011 [anexo] art. 62 n.º 15 (vigor 1900-01-01). Pipeline operating at hoop stress ≥ 40 % of SMYS: rule on imperfections applies. -/
def highStressPipeline (hoop smys : Nat) : Bool := 40 * smys ≤ 100 * hoop

/-- Repair options for an imperfection or damage. -/
inductive Repair | cutAndReplace | qualifiedPermanentRepair | other
  deriving DecidableEq, Repr

/-- Source: Portaria 142/2011 [anexo] art. 62 n.º 15 a), b) (vigor 1900-01-01). At ≥ 40 % SMYS an operability-affecting imperfection must be cut out and replaced, or repaired by a method shown by tests to restore operability definitively. -/
def repairCompliant (hoop smys : Nat) (affectsOperability methodValidated : Bool) (r : Repair) : Bool :=
  if highStressPipeline hoop smys && affectsOperability then
    match r with
    | .cutAndReplace => true
    | .qualifiedPermanentRepair => methodValidated
    | .other => false
  else true

/-- Source: Portaria 142/2011 [anexo] art. 62 n.º 19 (vigor 1900-01-01). Repairs replacing more than three pipe lengths require the chapter V strength and tightness tests (may be done before installation). -/
def needsStrengthTightnessTests (replacedLengths : Nat) : Bool := 3 < replacedLengths

/-- Source: Portaria 142/2011 [anexo] art. 62 n.º 14, 17 (vigor 1900-01-01). Hot work (welding, cutting, grinding) on a pipeline in service only if design/specification and techniques ensure safe execution. -/
def hotWorkAllowed (specAndTechniquesSafe : Bool) : Bool := specAndTechniquesSafe

/-- Source: Portaria 142/2011 [anexo] art. 62 n.º 21 (vigor 1900-01-01). Before work: section isolated, depressurised and, where necessary, inerted. -/
def readyForWork (isolated depressurised inertingNeeded inerted : Bool) : Bool :=
  isolated && depressurised && (!inertingNeeded || inerted)

/-- Source: Portaria 142/2011 [anexo] art. 62 n.º 23 a) (vigor 1900-01-01). Work in service: if the procedure cannot run at normal operating pressure, the section pressure must be reduced to the required level and held there. -/
def workPressureOk (procedureOkAtNormal : Bool) (sectionPressure requiredLevel : Nat) : Bool :=
  procedureOkAtNormal || sectionPressure ≤ requiredLevel

theorem three_lengths_no_test : needsStrengthTightnessTests 3 = false := rfl
theorem four_lengths_test : needsStrengthTightnessTests 4 = true := rfl

/-- Below 40 % SMYS, n.º 15 places no constraint on the repair method. -/
theorem lowStress_any_repair (hoop smys : Nat) (h : 100 * hoop < 40 * smys) (a v : Bool) (r : Repair) :
    repairCompliant hoop smys a v r = true := by
  have : highStressPipeline hoop smys = false := by simp [highStressPipeline]; omega
  simp [repairCompliant, this]

/-- Exactly at 40 % SMYS the rule already applies ("igual ou acima"). -/
theorem at40_applies (smys : Nat) : highStressPipeline (40 * smys) (100 * smys) = true := by
  simp [highStressPipeline]; omega

/-! ## Art. 67 — emergency plan -/

/-- Source: Portaria 142/2011 [anexo] art. 67 n.º 5 (vigor 1900-01-01). Immediate notification to licensing entity, municipal and police authorities and ANPC is required when the incident endangers people or property and/or the integrity of the transmission system. -/
def mustNotifyImmediately (riskPeopleOrProperty riskSystemIntegrity : Bool) : Bool :=
  riskPeopleOrProperty || riskSystemIntegrity

/-- Source: Portaria 142/2011 [anexo] art. 67 n.º 6 (vigor 1900-01-01). Preliminary accident report to the licensing entity within 48 hours (hours counted from the accident). -/
def preliminaryReportOnTime (isAccident : Bool) (hoursAfterAccident : Nat) : Bool :=
  !isAccident || hoursAfterAccident ≤ 48

theorem report_late_49 : preliminaryReportOnTime true 49 = false := rfl

end Law.Acts.Portaria_142_2011.P014
