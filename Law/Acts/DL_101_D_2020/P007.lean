import Law.Common
import Law.Coimas.Frames

/-!
# DL n.º 101-D/2020 (energy performance of buildings, SCE) — batch 007

## Formalized
* Art. 3 (definitions): GES / PES split (p, r), "grande renovação" (q, the 25 % test), "edifício novo" (i, the
  date of the architecture project against the entry into force).
* Art. 4 n.º 5: the Manual SCE review duty (two-year maximum interval, or a justified change) and its publication
  deadline (the date of art. 46 n.º 2).
* Art. 6: new buildings must be NZEB (n.º 1); cost-optimal review interval of at most five years (n.º 2); the PQ
  requirements by building type (n.ºs 9–11); the component lists (n.ºs 10–11); which project answers for each
  component (n.º 5).
* Art. 9: the 50 m² exemption from art. 6 n.º 9 (n.º 1) and the exemptions from arts. 6–8 (n.º 2 a–f).
* Art. 12: periodic evaluation of GES (eight-year interval, first one before the end of the third year), annual
  monitoring, PDEE when the minimum level is not kept.
* Art. 13 n.ºs 3 and 5: SACE duty (commerce and services, ≥ 290 kW, by 2025-12-31, unless dispensed).
* Art. 14 n.ºs 2–3: two charging points for commerce and services buildings with more than 20 parking spaces by
  2024-12-31, and the three exemptions (incl. the 7 % cost test).
* Art. 18: the triggers of the certification duty and the exceptions of n.º 2.
* Art. 23: certificate validity by type (n.º 1), extension of the "em tosco" certificate (n.º 2), no extension on
  update (n.º 3), invalidity (n.º 4).
* Art. 28: split of the registration fees (87 / 10 / 3 %).
* Art. 35: coima frames (natural / legal persons), negligence halving, attempt (special attenuation).
* Art. 36: conditions of the accessory sanctions and their two-year cap.
* Art. 38: destination of the coimas by deciding entity (with the competence of art. 37 and the list of art. 16 n.º 9
  read from the DB).

## Modelling choices
* Areas are whole m², money in cents (`Nat`), power in watts, occupancy densities in persons per 1000 m².
* Periods in years end on the same day and month `k` years later (`plusYears`); a 29 February start is compared by
  key, so it simply sits between 28 February and 1 March of the target year.
* Judgments ("constrangimentos técnicos", "inviabilidade económica", "nível mínimo de desempenho", certification of
  an SME, compatibility recognized under DL 140/2009) are `Bool` inputs.
* "Publicação" of DL 101-D/2020: Diário da República of 2020-12-07 (header line of the DB row); art. 46 n.º 1 puts the
  entry into force on the following day, 2020-12-08.
* Art. 23 n.º 1: several alíneas can apply to one certificate (e.g. a GES in operation without a maintenance plan is
  under c) and e)). We take the shortest applicable period (`validityYears`); the text gives no priority rule.
* Art. 18 n.º 2: the exceptions b)–e) concern transactions, so they remove only the trigger of n.º 1 e); a), g), h), i)
  concern the building and remove every trigger; f) removes the GES periodic trigger of n.º 1 c) when there is no
  transaction.

## Notes (not findings)
* Art. 23 n.º 1 d) (first GES certificate, 3 years) and g) ("em tosco", 1 year) can both apply to a new GES built
  "em tosco"; under the shortest-period reading g) prevails (`tosco_ges_first_overlap`).
* Art. 23 c) and d) match art. 12 n.º 2 exactly (8 years; 3 years) (`ges_validity_matches_evaluation`).
* Art. 9 n.º 2 d) is a disjunction: a warehouse occupied all day but with at most 0,025 persons/m² is exempt
  (`warehouse_full_day_low_density_exempt`).
* Art. 3 p) "não considerando os espaços interiores não úteis" repeats what a) already excludes from the área útil.
* Art. 3 i): buildings whose project entered between 2020-12-09 and 2021-06-30 are "novos", although chapters II–IV
  produce effects only from 2021-07-01 (art. 46 n.º 2); this only delays when art. 6 bites.
* Art. 35 frames lie within RGCO art. 17 (`art35_within_rgco`, `art35_neg_within_rgco`): 3740 € < 3740,98 € and
  44 890 € < 44 891,81 €.
* Art. 38: art. 37 b) includes câmaras municipais (art. 16 n.º 9 f)), so 38 n.º 1 and n.º 2 split the coimas of 37 b)
  by whether the decider is a câmara; every destination sums to 100 % (`art38_total`).
* Cross-references checked: art. 3 l) → art. 18 n.º 1 e) (transactions), art. 9 n.º 3 → n.º 2 e), f).

## Findings
None.

## Left out
* Pure definitions without a decidable condition (art. 3 a–h, j–o, s–z), art. 4 n.ºs 1–4 (the methodology itself),
  art. 6 n.ºs 3, 4 (content in the portaria), 6–8, 12–14, art. 9 n.ºs 3–4 and art. 12 n.ºs 3, 6 (procedure),
  art. 13 n.ºs 1, 2, 4 and art. 14 n.ºs 1, 4, 5 (references), art. 36 n.º 3 (publicity), the amounts of the fees of
  art. 28 (in the portaria).
-/

namespace Law.Acts.DL_101_D_2020.P007

open Law

/-- Same day and month `k` years later. -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Dates of the act -/

/-- Source: DL 101-D/2020 [corpo] art. 46 n.º 1 (vigor 1900-01-01). Entry into force: the day after publication
(DR of 2020-12-07). -/
def entryIntoForce : Date := ⟨2020, 12, 8⟩

/-- Source: DL 101-D/2020 [corpo] art. 46 n.º 2 (vigor 1900-01-01). Chapters II–IV produce effects from
2021-07-01; also the deadline for the Manual SCE and the regulations of arts. 6, 12. -/
def effectsDate : Date := ⟨2021, 7, 1⟩

/-! ## Art. 3 — definitions -/

/-- Source: DL 101-D/2020 [corpo] art. 3 p) (vigor 2025-02-20). GES threshold in m²: 500 for conjuntos comerciais,
hipermercados, supermercados and piscinas cobertas, 1000 otherwise. -/
def gesThreshold (retailOrPool : Bool) : Nat := if retailOrPool then 500 else 1000

/-- Source: DL 101-D/2020 [corpo] art. 3 p) (vigor 2025-02-20). A commerce and services building is a GES iff its
área útil "iguala ou ultrapassa" the threshold. -/
def isGES (commerce retailOrPool : Bool) (areaM2 : Nat) : Bool :=
  commerce && decide (gesThreshold retailOrPool ≤ areaM2)

/-- Source: DL 101-D/2020 [corpo] art. 3 r) (vigor 2025-02-20). PES: a commerce and services building that is not a
GES. -/
def isPES (commerce retailOrPool : Bool) (areaM2 : Nat) : Bool :=
  commerce && !isGES commerce retailOrPool areaM2

/-- Every commerce and services building is exactly one of GES and PES. -/
theorem ges_pes_partition (r : Bool) (a : Nat) :
    (isGES true r a || isPES true r a) = true ∧ (isGES true r a && isPES true r a) = false := by
  unfold isPES; cases isGES true r a <;> simp

/-- Source: DL 101-D/2020 [corpo] art. 3 q) (vigor 2025-02-20). Grande renovação: estimated cost of the works on
the components (cents) "superior a 25 %" of the value of the whole building, the value being the CIMI average
construction value per m² (cents) times the área (m²), both inputs. -/
def grandeRenovacao (costCents valuePerM2Cents areaM2 : Nat) : Bool :=
  decide (100 * costCents > 25 * (valuePerM2Cents * areaM2))

/-- Exactly 25 % is not a grande renovação. -/
theorem grandeRenovacao_strict (v a : Nat) :
    grandeRenovacao (v * a / 4) v a = false := by
  unfold grandeRenovacao; simp; omega

/-- Source: DL 101-D/2020 [corpo] art. 3 i) (vigor 2025-02-20). Edifício novo: first licensing/authorization with
architecture project entered after the entry into force, or (exempt from prior control) first architecture project
drawn up after it. `projectDate` is the entry date or the elaboration date accordingly. -/
def edificioNovo (projectDate : Date) : Bool := decide (entryIntoForce < projectDate)

/-- A project entered between the entry into force and the effects date makes a "novo" building before chapters
II–IV take effect (note, not a finding). -/
theorem novo_before_effects : edificioNovo ⟨2021, 3, 1⟩ = true ∧ (⟨2021, 3, 1⟩ : Date) < effectsDate := by
  decide

/-! ## Art. 4 n.º 5 — Manual SCE -/

/-- Source: DL 101-D/2020 [corpo] art. 4 n.º 5 (vigor 1900-01-01). The Manual must be revised "no intervalo máximo
de dois anos" from the last approval/revision, or whenever technical or regulatory changes justify it. -/
def manualRevisionDue (lastRevision now : Date) (justifiedChange : Bool) : Bool :=
  justifiedChange || decide (plusYears lastRevision 2 ≤ now)

/-- Source: DL 101-D/2020 [corpo] art. 4 n.º 5 (vigor 1900-01-01). The Manual is to be published by the date of
art. 46 n.º 2. -/
def manualPublishedOnTime (publication : Date) : Bool := decide (publication ≤ effectsDate)

/-! ## Art. 6 — new buildings -/

inductive BuildingType | habitacao | comercio
  deriving DecidableEq, Repr

/-- Components listed in art. 6 n.ºs 10–11. -/
inductive Component
  | envOpaca | envEnvidracada | ventilacao | climatizacao | aguaQuente
  | iluminacao | producaoEletrica | sace | elevacao | carregamentoVE
  deriving DecidableEq, Repr

/-- Source: DL 101-D/2020 [corpo] art. 6 n.º 10 (vigor 2021-11-20). Source: DL 101-D/2020 [corpo] art. 6 n.º 11
(vigor 2021-11-20). Components with requirements per building type: housing lacks fixed lighting and SACE. -/
def componentRequired : BuildingType → Component → Bool
  | .habitacao, .iluminacao => false
  | .habitacao, .sace => false
  | _, _ => true

/-- PQ-checked requirements of art. 6 n.º 9. -/
inductive PQReq | confortoTermico | energiaPrimaria | energiaRenovavel | nzeb | classe
  deriving DecidableEq, Repr

/-- Source: DL 101-D/2020 [corpo] art. 6 n.º 9 (vigor 2021-11-20). Housing: all of n.º 9 (n.º 10); commerce and
services: only alínea b) (n.º 11), so no thermal comfort requirement. -/
def pqRequired : BuildingType → PQReq → Bool
  | .comercio, .confortoTermico => false
  | _, _ => true

/-- Projects named in art. 6 n.º 5 a)–g) (several alternatives grouped by alínea). -/
inductive Project | arquitetura | avac_ou_aguas | eletrico | gestaoTecnica | transporte
  deriving DecidableEq, Repr

/-- Source: DL 101-D/2020 [corpo] art. 6 n.º 5 (vigor 2021-11-20). Which project (and so which author) answers for
each component. -/
def projectFor : Component → Project
  | .envOpaca | .envEnvidracada => .arquitetura
  | .ventilacao | .climatizacao | .aguaQuente => .avac_ou_aguas
  | .iluminacao | .producaoEletrica | .carregamentoVE => .eletrico
  | .sace => .gestaoTecnica
  | .elevacao => .transporte

/-- Source: DL 101-D/2020 [corpo] art. 6 n.º 1 (vigor 2021-11-20). Source: DL 101-D/2020 [corpo] art. 6 n.º 2
(vigor 2021-11-20). A new building complies only if NZEB and meeting its requirements; the cost-optimal levels must
be reviewed at intervals not above five years. -/
def newBuildingCompliant (isNZEB meetsRequirements : Bool) : Bool := isNZEB && meetsRequirements

/-- Source: DL 101-D/2020 [corpo] art. 6 n.º 2 (vigor 2021-11-20). Cost-optimal review overdue. -/
def costOptimalReviewOverdue (lastReview now : Date) : Bool := decide (plusYears lastReview 5 < now)

/-- Every component required of housing is also required of commerce and services buildings (n.ºs 10–11). -/
theorem housing_components_subset (c : Component) :
    componentRequired .habitacao c = true → componentRequired .comercio c = true := by
  cases c <;> decide

/-- Commerce buildings have no PQ thermal-comfort requirement, housing does. -/
theorem comfort_only_housing :
    pqRequired .habitacao .confortoTermico = true ∧ pqRequired .comercio .confortoTermico = false := by decide

/-! ## Art. 9 — exemptions -/

/-- Source: DL 101-D/2020 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Single-family autonomous buildings with área útil
≤ 50 m² are exempt from art. 6 n.º 9. -/
def exemptFromPQReqs (singleFamilyAutonomous : Bool) (areaM2 : Nat) : Bool :=
  singleFamilyAutonomous && decide (areaM2 ≤ 50)

/-- Facts for art. 9 n.º 2. -/
structure Art9Facts where
  industrialNoComfortEnergy : Bool   -- a)
  worship : Bool                     -- b)
  parkingNotClimatized : Bool        -- c) exclusively parking
  warehouse : Bool                   -- d)
  presenceMinPerDay : Nat            -- d) real or expected human presence
  personsPer1000m2 : Nat             -- d) occupancy, persons per 1000 m²
  classified : Bool                  -- e) classified or being classified (DL 309/2009)
  compatibilityRecognized : Bool     -- e) DL 140/2009
  constraintsPortaria : Bool         -- f)

/-- Source: DL 101-D/2020 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Exempt from arts. 6, 7 and 8. Alínea d): presence
not over two hours per day OR occupancy not over 0,025 persons/m² (= 25 per 1000 m²). -/
def exemptArts6to8 (f : Art9Facts) : Bool :=
  f.industrialNoComfortEnergy || f.worship || f.parkingNotClimatized
  || (f.warehouse && (decide (f.presenceMinPerDay ≤ 120) || decide (f.personsPer1000m2 ≤ 25)))
  || (f.classified && !f.compatibilityRecognized)
  || f.constraintsPortaria

/-- Alíneas a)–d) only (the ones art. 18 n.º 2 a) refers to). -/
def exemptArt9n2ad (f : Art9Facts) : Bool :=
  f.industrialNoComfortEnergy || f.worship || f.parkingNotClimatized
  || (f.warehouse && (decide (f.presenceMinPerDay ≤ 120) || decide (f.personsPer1000m2 ≤ 25)))

/-- The disjunction in d): a warehouse occupied 24 h a day at 0,025 persons/m² is exempt. -/
theorem warehouse_full_day_low_density_exempt :
    exemptArts6to8 ⟨false, false, false, true, 1440, 25, false, false, false⟩ = true := by decide

/-! ## Art. 12 — periodic evaluation of GES -/

/-- Source: DL 101-D/2020 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Interval between periodic evaluations: not above
eight years. -/
def gesEvaluationIntervalYears : Nat := 8

/-- Source: DL 101-D/2020 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Next evaluation is overdue after eight years
from the last one. -/
def gesEvaluationOverdue (last now : Date) : Bool :=
  decide (plusYears last gesEvaluationIntervalYears < now)

/-- Source: DL 101-D/2020 [corpo] art. 12 n.º 2 (vigor 1900-01-01). New GES: first evaluation "até ao fim do terceiro
ano de funcionamento", i.e. before the third anniversary of the start of operation. -/
def firstGesEvaluationOnTime (startOperation evaluation : Date) : Bool :=
  decide (evaluation < plusYears startOperation 3)

/-- Source: DL 101-D/2020 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Source: DL 101-D/2020 [corpo] art. 12 n.º 4
(vigor 1900-01-01). Only GES in operation are subject to periodic evaluation and annual monitoring. -/
def gesPeriodicDuty (ges inOperation : Bool) : Bool := ges && inOperation

/-- Source: DL 101-D/2020 [corpo] art. 12 n.º 5 (vigor 1900-01-01). A GES below the minimum level (despacho DGEG)
must draw up, submit and implement a PDEE. -/
def pdeeRequired (ges belowMinimumLevel : Bool) : Bool := ges && belowMinimumLevel

/-! ## Art. 13 — SACE -/

/-- Source: DL 101-D/2020 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Power threshold: 290 kW (in W). -/
def saceThresholdW : Nat := 290000

/-- Source: DL 101-D/2020 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Deadline 2025-12-31. -/
def saceDeadline : Date := ⟨2025, 12, 31⟩

/-- Source: DL 101-D/2020 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Source: DL 101-D/2020 [corpo] art. 13 n.º 5
(vigor 1900-01-01). Commerce and services buildings with heating, cooling or combined systems of global nominal power
≥ 290 kW must have SACE, unless dispensed for economic infeasibility (assessed by the SACE designer or a PQ). -/
def saceRequired (commerce hasSystem : Bool) (globalPowerW : Nat) (dispensed : Bool) : Bool :=
  commerce && hasSystem && decide (saceThresholdW ≤ globalPowerW) && !dispensed

/-- In breach on `now` if required, not installed and the deadline has passed. -/
def saceInBreach (commerce hasSystem : Bool) (powerW : Nat) (dispensed installed : Bool) (now : Date) : Bool :=
  saceRequired commerce hasSystem powerW dispensed && !installed && decide (saceDeadline < now)

/-- At the DB snapshot the SACE deadline has passed: any non-dispensed, uninstalled case is in breach. -/
theorem sace_breach_at_snapshot (w : Nat) (hw : saceThresholdW ≤ w) :
    saceInBreach true true w false false snapshot = true := by
  unfold saceInBreach saceRequired; simp [hw]; decide

/-! ## Art. 14 — electric mobility -/

/-- Facts for art. 14 n.ºs 2–3. -/
structure EVFacts where
  commerce : Bool
  parkingSpaces : Nat
  smeOwnedAndOccupied : Bool         -- a) certified micro, small or medium enterprise
  majorRenovation : Bool
  chargingInstallCostCents : Nat     -- b)
  renovationCostCents : Nat          -- b)
  publicBuilding : Bool              -- c)
  alreadyHasInfrastructure : Bool    -- c)

/-- Source: DL 101-D/2020 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Exemptions: a) SME owned and occupied; b) major
renovation with installation cost above 7 % of the renovation cost; c) public building under major renovation that
already has the infrastructure. -/
def evExempt (f : EVFacts) : Bool :=
  f.smeOwnedAndOccupied
  || (f.majorRenovation && decide (100 * f.chargingInstallCostCents > 7 * f.renovationCostCents))
  || (f.publicBuilding && f.majorRenovation && f.alreadyHasInfrastructure)

/-- Source: DL 101-D/2020 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Commerce and services buildings with "mais de 20"
parking spaces must have two charging points by 2024-12-31. Returns the points required. -/
def evPointsRequired (f : EVFacts) : Nat :=
  if f.commerce && decide (20 < f.parkingSpaces) && !evExempt f then 2 else 0

/-- Source: DL 101-D/2020 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Deadline. -/
def evDeadline : Date := ⟨2024, 12, 31⟩

/-- Exactly 20 spaces creates no duty. -/
theorem ev_twenty_no_duty (f : EVFacts) (h : f.parkingSpaces = 20) : evPointsRequired f = 0 := by
  unfold evPointsRequired; simp [h]

/-! ## Art. 18 — certification duty -/

/-- Triggers of art. 18 n.º 1 and the facts of the exceptions of n.º 2. -/
structure CertFacts where
  newConstruction : Bool       -- n.º 1 a)
  majorRenovation : Bool       -- n.º 1 b)
  ges : Bool                   -- n.º 1 c)
  gesInOperation : Bool
  publicVisitedOver250 : Bool  -- n.º 1 d) (the area test is `publicArea`)
  publicArea : Nat
  transaction : Bool           -- n.º 1 e) venda, dação, locação, trespasse (with the premises)
  fundingProgramme : Bool      -- n.º 1 f) certification required by the programme
  taxBenefit : Bool            -- n.º 1 g) certification required for the benefit
  art9Exempt : Bool            -- n.º 2 a): art. 9 n.º 1 or n.º 2 a)–d)
  transactionExcepted : Bool   -- n.º 2 b)–e), see `transactionExcepted`
  ruins : Bool                 -- n.º 2 g)
  military : Bool              -- n.º 2 h)
  inDL71_2008Installation : Bool -- n.º 2 i) (commerce buildings only)

/-- Kind of transaction, for n.º 2 b)–e). -/
structure TransactionFacts where
  saleOrDacao : Bool
  toCoOwnerLesseeOrExpropriator : Bool
  fromEnforcementOrInsolvency : Bool
  forTotalDemolitionConfirmed : Bool
  gratuitous : Bool
  leaseOfLandlordResidence : Bool
  leaseMonths : Nat
  leaseToPreviousLessee : Bool

/-- Source: DL 101-D/2020 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Transactions excepted by alíneas b)–e). -/
def transactionExcepted (t : TransactionFacts) : Bool :=
  (t.saleOrDacao && t.toCoOwnerLesseeOrExpropriator
      && (t.fromEnforcementOrInsolvency || t.forTotalDemolitionConfirmed))
  || t.gratuitous
  || (t.leaseOfLandlordResidence && decide (t.leaseMonths < 4))
  || t.leaseToPreviousLessee

/-- Source: DL 101-D/2020 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Source: DL 101-D/2020 [corpo] art. 18 n.º 2
(vigor 1900-01-01). Certification is due iff some trigger survives the exceptions. Building-level exceptions a), g),
h), i) remove all triggers; b)–e) remove the transaction trigger; f) removes the GES trigger of a GES not in operation
with no transaction (the GES trigger already needs operation, art. 12 n.º 1). -/
def certificationDue (c : CertFacts) : Bool :=
  let buildingExcepted := c.art9Exempt || c.ruins || c.military || c.inDL71_2008Installation
  let gesTrigger := c.ges && c.gesInOperation
  let publicTrigger := c.publicVisitedOver250 && decide (250 < c.publicArea)
  let txTrigger := c.transaction && !c.transactionExcepted
  !buildingExcepted &&
    (c.newConstruction || c.majorRenovation || gesTrigger || publicTrigger || txTrigger
      || c.fundingProgramme || c.taxBenefit)

/-- An excepted transaction does not remove a tax-benefit trigger. -/
theorem excepted_tx_keeps_other_trigger (c : CertFacts) (h1 : c.taxBenefit = true)
    (h2 : c.art9Exempt = false) (h3 : c.ruins = false) (h4 : c.military = false)
    (h5 : c.inDL71_2008Installation = false) : certificationDue c = true := by
  unfold certificationDue; simp [h1, h2, h3, h4, h5]

/-! ## Art. 23 — validity of certificates -/

/-- Facts deciding the validity period. -/
structure CertKind where
  preCertificate : Bool          -- a)
  ges : Bool                     -- c)
  firstGesFromNewOrRenovation : Bool  -- d) issued under art. 18 n.º 1 a), b)
  gesInOperationNoMaintPlan : Bool    -- e)
  commerceNoInspectionReport : Bool   -- f) when mandatory
  tosco : Bool                   -- g)

/-- Source: DL 101-D/2020 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Validity in years: 10 (a, b), 8 (c), 3 (d),
1 (e, f, g); when several alíneas apply, the shortest. -/
def validityYears (k : CertKind) : Nat :=
  let base := if k.preCertificate then 10 else if k.ges then 8 else 10
  let base := if k.ges && k.firstGesFromNewOrRenovation then min base 3 else base
  if (k.ges && k.gesInOperationNoMaintPlan) || k.commerceNoInspectionReport || k.tosco then min base 1 else base

/-- Source: DL 101-D/2020 [corpo] art. 23 n.º 2 (vigor 1900-01-01). An "em tosco" certificate can be extended, on
the holder's request, by identical periods (1 year each) until the components are installed. -/
def toscoExpiry (issue : Date) (extensions : Nat) : Date := plusYears issue (1 + extensions)

/-- Source: DL 101-D/2020 [corpo] art. 23 n.º 3 (vigor 1900-01-01). An update during validity keeps the expiry. -/
def expiryAfterUpdate (issue : Date) (k : CertKind) (_update : Date) : Date := plusYears issue (validityYears k)

/-- Facts for art. 23 n.º 4. -/
structure InvalidityFacts where
  invalidMark : Bool          -- a)
  notRegistered : Bool        -- c)
  laterCertificateExists : Bool -- d)
  breachArt21n3 : Bool        -- e)
  errorsDetected : Bool       -- f)

/-- Source: DL 101-D/2020 [corpo] art. 23 n.º 4 (vigor 1900-01-01). Invalid on `now` if any of a), c)–f), or past the
validity period (b). -/
def certificateInvalid (issue : Date) (k : CertKind) (extensions : Nat) (f : InvalidityFacts) (now : Date) : Bool :=
  let expiry := if k.tosco then toscoExpiry issue extensions else plusYears issue (validityYears k)
  f.invalidMark || f.notRegistered || f.laterCertificateExists || f.breachArt21n3 || f.errorsDetected
    || decide (expiry < now)

/-- No certificate is valid for more than ten years. -/
theorem validity_le_ten (k : CertKind) : validityYears k ≤ 10 := by
  obtain ⟨a, b, c, d, e, f⟩ := k
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> decide

/-- Art. 23 c), d) agree with art. 12 n.º 2: the GES certificate lasts the evaluation interval (8 years), the first
one of a new GES the three-year window. -/
theorem ges_validity_matches_evaluation :
    validityYears ⟨false, true, false, false, false, false⟩ = gesEvaluationIntervalYears ∧
    validityYears ⟨false, true, true, false, false, false⟩ = 3 := by decide

/-- A new GES built "em tosco": d) gives 3 years, g) 1; under the shortest-period reading it is 1. -/
theorem tosco_ges_first_overlap : validityYears ⟨false, true, true, false, false, true⟩ = 1 := by decide

/-! ## Art. 28 — registration fees -/

/-- Source: DL 101-D/2020 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Shares (milli-percent): ADENE 87 %, Fundo
Ambiental 10 %, DGEG 3 %. -/
def feeShares : Rate × Rate × Rate := (87000, 10000, 3000)

theorem feeShares_total : feeShares.1 + feeShares.2.1 + feeShares.2.2 = 100000 := by decide

/-! ## Art. 35 — coimas -/

/-- Source: DL 101-D/2020 [corpo] art. 35 n.º 1 (vigor 1900-01-01). Frames in cents (min, max): natural persons
250 € – 3740 €, legal persons 2500 € – 44 890 €. -/
def art35Frame (legal : Bool) : Nat × Nat := if legal then (250000, 4489000) else (25000, 374000)

/-- Source: DL 101-D/2020 [corpo] art. 35 n.º 2 (vigor 1900-01-01). Negligence halves both limits. -/
def art35NegFrame (legal : Bool) : Nat × Nat :=
  ((art35Frame legal).1 / 2, (art35Frame legal).2 / 2)

/-- Source: DL 101-D/2020 [corpo] art. 35 n.º 1 (vigor 1900-01-01). Source: DL 101-D/2020 [corpo] art. 35 n.º 2
(vigor 1900-01-01). Source: DL 101-D/2020 [corpo] art. 35 n.º 3 (vigor 1900-01-01). Admissible coima `c` (cents);
the attempt uses the consummated frame specially attenuated (`Law.Coimas.attenAllows`, RGCO art. 18 n.º 3). -/
def art35Allows (legal negligent attempt : Bool) (c : Nat) : Prop :=
  let fr := if negligent then art35NegFrame legal else art35Frame legal
  if attempt then Law.Coimas.attenAllows fr.1 fr.2 c else fr.1 ≤ c ∧ c ≤ fr.2

/-- The frames stay within RGCO art. 17 n.ºs 1–2. -/
theorem art35_within_rgco :
    (art35Frame false).2 ≤ Law.Coimas.rgcoMaxNat ∧ (art35Frame true).2 ≤ Law.Coimas.rgcoMaxLeg ∧
    Law.Coimas.rgcoMinNat ≤ (art35Frame false).1 := by decide

/-- The negligence frames stay within RGCO art. 17 n.º 3. -/
theorem art35_neg_within_rgco :
    (art35NegFrame false).2 ≤ Law.Coimas.rgcoNegMaxNat ∧ (art35NegFrame true).2 ≤ Law.Coimas.rgcoNegMaxLeg := by
  decide

/-! ## Art. 36 — accessory sanctions -/

inductive Accessory | interdicao | privacaoSubsidios | encerramento | suspensaoLicencas
  deriving DecidableEq, Repr

/-- Facts conditioning each accessory sanction. -/
structure AccessoryFacts where
  activityNeedsPublicTitle : Bool
  flagrantAbuseOrViolation : Bool
  inExerciseOfSubsidisedActivity : Bool
  establishmentLicensed : Bool
  inOperationOfEstablishment : Bool
  inActivityOfLicence : Bool

/-- Source: DL 101-D/2020 [corpo] art. 36 n.º 1 (vigor 1900-01-01). Each sanction is available only under the
condition of its alínea (and only together with a coima). -/
def accessoryAvailable (withCoima : Bool) (f : AccessoryFacts) : Accessory → Bool
  | .interdicao => withCoima && f.activityNeedsPublicTitle && f.flagrantAbuseOrViolation
  | .privacaoSubsidios => withCoima && f.inExerciseOfSubsidisedActivity
  | .encerramento => withCoima && f.establishmentLicensed && f.inOperationOfEstablishment
  | .suspensaoLicencas => withCoima && f.inActivityOfLicence

/-- Source: DL 101-D/2020 [corpo] art. 36 n.º 2 (vigor 1900-01-01). Maximum duration two years from the final
conviction: the sanction may not run past this date. -/
def accessoryLatestEnd (finalDecision : Date) : Date := plusYears finalDecision 2

/-! ## Art. 38 — destination of the coimas -/

/-- Who decided, per art. 37. -/
inductive Decider | camaraArt37a | camaraArt37b | otherIAQEntity | dgeg
  deriving DecidableEq, Repr

/-- Source: DL 101-D/2020 [corpo] art. 37 (vigor 1900-01-01). Source: DL 101-D/2020 [corpo] art. 16 n.º 9
(vigor 1900-01-01). Competence: a) câmaras for art. 35 n.º 1 a), b); b) IAQ entities of art. 16 n.º 9 (a list that
includes the câmaras, alínea f)) for art. 35 n.º 1 c) on art. 29 n.º 1 j), k) or n.º 3; c) DGEG for 35 n.º 1 c)–e)
otherwise. `alinea35` is 1..5 for a)..e); `iaqObligation` marks the art. 29 obligations of 37 b). -/
def decider (alinea35 : Nat) (iaqObligation byCamara : Bool) : Decider :=
  if alinea35 ≤ 2 then .camaraArt37a
  else if alinea35 = 3 && iaqObligation then (if byCamara then .camaraArt37b else .otherIAQEntity)
  else .dgeg

/-- Destinations: (municipality, State, deciding entity, Fundo Ambiental), milli-percent. -/
structure Split where
  municipio : Rate
  estado : Rate
  decisora : Rate
  fundoAmbiental : Rate
  deriving DecidableEq, Repr

/-- Source: DL 101-D/2020 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Source: DL 101-D/2020 [corpo] art. 38 n.º 2
(vigor 1900-01-01). Source: DL 101-D/2020 [corpo] art. 38 n.º 3 (vigor 1900-01-01). Câmaras (37 a, b): 100 % to the
municipality; other IAQ entities (37 b): 60 % State, 40 % decider; DGEG (37 c): 60 % State, 40 % Fundo Ambiental. -/
def art38Split : Decider → Split
  | .camaraArt37a | .camaraArt37b => ⟨100000, 0, 0, 0⟩
  | .otherIAQEntity => ⟨0, 60000, 40000, 0⟩
  | .dgeg => ⟨0, 60000, 0, 40000⟩

/-- Every coima is fully distributed. -/
theorem art38_total (d : Decider) :
    (art38Split d).municipio + (art38Split d).estado + (art38Split d).decisora + (art38Split d).fundoAmbiental
      = 100000 := by
  cases d <;> decide

end Law.Acts.DL_101_D_2020.P007
