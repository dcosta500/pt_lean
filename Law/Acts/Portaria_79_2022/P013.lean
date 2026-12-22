import Law.Common

/-!
# Portaria 79/2022 (livestock effluent management), batch 013: art. 2, 4, 5, 9, 10, 11, 12

## Articles formalized
* art. 2: the decidable definitions - «efluente pecuário» (estrume or chorume, alínea o)), the three kinds of
  «gestor de efluentes pecuários» (alínea x)), «silagem» pH threshold (alínea ii)).
* art. 4: minimum storage capacity (three months' production plus waters, rainwater and safety reserve), reduction
  by external storage contract with a 21-day on-site floor (poultry litter manure excepted), 12-month storage
  limit extendable to 24 months by prior authorisation, «lama» status beyond the limit, 30-day lead time for the
  request and 15-day decision period.
* art. 5: siting distances (10 m from watercourses, 25 m from abstractions, 25 m from third-party buildings unless
  impossible and mitigated, flood zones, 100 m reservoir band), exemption for pre-existing water-use titles,
  impermeabilisation and fencing, two-day reception capacity with the 20 % sieving reduction, the 5000 m3 per
  structure ceiling and the 3 m manure height in nitreiras.
* art. 9: who must use the e-GTEP (n.º 2), access to the system (n.º 3), and the 15/10/15/15-day deadlines of
  n.º 1 c), d), e), g).
* art. 10: PGEP duty for gestores x) i) and iii), binding APA opinion in protected zones (20 days), 40-day approval
  period, DPVA due 1 March of the following year.
* art. 11: prior registration above 200 t or m3/year, binding APA opinion (20 days) and its favourable outcome as a
  condition, DVA due 1 March, caderno de campo duty, IFAP identification below 200.
* art. 12: end-of-waste conditions for compost and digerido (n.º 1), the nitrogen/phosphorus caps (n.º 2, 5 a)),
  with the multi-year phosphorus allowance, the second and third criteria as inputs, the weighted-average nutrient
  content of mixtures (n.º 7) and own analyses at least once a year (n.º 8).

## Modelling choices and readings
* Quantities are natural numbers in the statute's units: m3 or t, metres, centimetres for the 3 m height, kg of
  nutrient. «t ou m3» is kept as one number (the statute treats them alike).
* Days are «consecutivos» throughout: plain day indices, no business-day rule.
* Facts left to judgment (adequate capacity, justified case, alternative system demonstrated, «medidas adequadas»,
  specifications of anexos iii/iv, heavy-metal criterion) are `Bool` inputs.
* art. 4 n.º 2 a): the three-month minimum is displaced when an alternative system is demonstrated or other
  legislation applies; both are inputs and the capacity is then not fixed by this article (`none`).
* art. 4 n.º 4: the poultry exception removes the 21-day on-site floor only for manure (estrume) of poultry farms
  with litter on the floor.
* art. 5 n.º 2 c): below 25 m siting is allowed only when the distance cannot be observed and the mitigation
  measures are adopted.
* art. 5 n.º 6: «reduzida até 20 %» is read as a capacity of at least 80 % of the unreduced capacity.
* art. 9 n.º 2 c): subalíneas i) (more than 30 km) and ii) (effluent is waste) are read as alternatives; the
  conjunctive reading is `smallProducerCovered_conj` and the two differ (`small_producer_readings_differ`).
* art. 9 n.º 1 g): «no prazo de quinze dias consecutivos» is read as the regularisation period after notification.
* art. 9 n.º 1 e): the 15-day confirmation period is read as running from reception, like c) ii).
* art. 12 n.º 5 a): the phosphorus cap may cover several years of crop need; nitrogen is always capped at the
  annual need.

## Findings
* art. 9 n.º 2 e) vs n.º 3 (depends on the reading): n.º 2 e) makes the e-GTEP duty apply to
  «qualquer transporte» under a DGAV sanitary or contaminant constraint, but n.º 3 opens the system
  that issues the e-GTEP only to the entities of a) to d). If c) identifies only the producers that
  meet its subalíneas (`egtepAccess`), a producer of at most 200 t/m3 that sends non-waste effluent
  within 30 km, and is not one of the units of d), is bound to issue an e-GTEP but has no access to
  the system (`egtep_duty_without_access`). If c) identifies every producer of up to 200 t/m3, and
  e) is only a rule about the transports made by the entities of a) to d), the producer has access
  and the defect disappears; no definition encodes that reading. An
  «exploração agropecuária» has access by d) in any case, so for it there is no defect.
* art. 11 n.º 1 / n.º 11 / n.º 12: the registration and caderno-de-campo duties start «superior a 200», the IFAP
  identification duty applies «inferior a 200»: a valorizador of exactly 200 t or m3 a year has neither -
  `exactly_200_falls_between`.

## Notes (not findings)
* art. 4 n.º 8: a request filed on time is always decided before the 12-month term (`authorisation_decided_in_time`).
* art. 5 n.º 2 b) and c) share the 25 m distance; d), e) and n.º 4-11 are technical duties modelled as inputs.
* art. 10 n.º 8 refers to DL 81/2013 art. 20 for the approval procedure; that article is not modelled here.

## Left out
* art. 2 definitions that are purely descriptive (compostagem, nitreira, SIP, etc.); art. 4 n.º 2 c), art. 10
  n.º 3, 4, 7, 9, 10 and art. 12 n.º 3, 4, 6, 9-11 (references to CBPA, MFC, anexos, BREF, without a decidable
  condition beyond those modelled).
-/

namespace Law.Acts.Portaria_79_2022.P013

open Law

/-! ## Art. 2 - definitions -/

inductive Effluent where
  | estrume | chorume | other
  deriving DecidableEq, Repr

/-- Source: Portaria 79/2022 [decreto] art. 2 o) (vigor 1900-01-01). «Efluente pecuário» is manure or slurry. -/
def isEfluentePecuario : Effluent → Bool
  | .estrume => true
  | .chorume => true
  | .other => false

/-- Profile of an operator for the definition of «gestor» (art. 2 x)). -/
structure Operator where
  livestockFarm : Bool          -- exploração pecuária ou agropecuária produtora
  intensive : Bool              -- regime de produção intensivo
  farmClass : Nat               -- classe 1, 2 ou 3
  annualProduction : Nat        -- m3 ou t por ano
  pcip : Bool                   -- sujeita ao regime PCIP
  agriAuthorisedOtherSPA : Bool -- x) ii): valorização autorizada de SPA/PD nacionais ou efluente de outro EM
  autonomousUnitAuthorised : Bool -- x) iii): unidade autónoma autorizada
  deriving Repr

/-- Source: Portaria 79/2022 [decreto] art. 2 x) i) (vigor 1900-01-01). Intensive class 1 or 2 livestock farm with
more than 200 m3 or t per year, or subject to PCIP. -/
def gestorTypeI (o : Operator) : Bool :=
  o.livestockFarm && o.intensive && (o.farmClass == 1 || o.farmClass == 2) &&
    (decide (o.annualProduction > 200) || o.pcip)

/-- Source: Portaria 79/2022 [decreto] art. 2 x) (vigor 1900-01-01). The holder of any of the three kinds of
activity is a «gestor de efluentes pecuários». -/
def isGestor (o : Operator) : Bool :=
  gestorTypeI o || o.agriAuthorisedOtherSPA || o.autonomousUnitAuthorised

/-- Source: Portaria 79/2022 [decreto] art. 2 ii) (vigor 1900-01-01). Silage fermentation lowers pH to below 5
(pH in tenths: below 50). -/
def silagePhReached (phTenths : Nat) : Bool := decide (phTenths < 50)

/-- A class-3 or extensive farm is never a type-i gestor, whatever its production. -/
theorem class3_not_gestorI (o : Operator) (h : o.farmClass = 3) : gestorTypeI o = false := by
  simp [gestorTypeI, h]

/-! ## Art. 4 - storage capacity and duration -/

/-- Inputs of art. 4 n.º 2, all for the three-month period (m3). -/
structure StorageInputs where
  production3m : Nat      -- b) i): effluent produced in three months, including washing waters and run-off
  rainwater3m : Nat       -- b) ii): rainwater not separated
  safetyReserve : Nat     -- b) iii): maximum 24 h rainfall in 30 years over those areas
  alternativeSystem : Bool -- a): alternative system demonstrated
  otherLegislation : Bool  -- a): «salvo outra legislação aplicável»
  deriving Repr

/-- Source: Portaria 79/2022 [decreto] art. 4 n.º 2 a)-b) (vigor 1900-01-01). Minimum storage capacity: three
months' production plus rainwater plus safety reserve, unless an alternative system is demonstrated or other
legislation applies (then not fixed here). -/
def minStorageCapacity (s : StorageInputs) : Option Nat :=
  if s.alternativeSystem || s.otherLegislation then none
  else some (s.production3m + s.rainwater3m + s.safetyReserve)

/-- Source: Portaria 79/2022 [decreto] art. 4 n.º 3-4 (vigor 1900-01-01). With a written external storage contract
the on-site capacity may be reduced, but not below 21 consecutive days of production, except manure of poultry
farms with litter on the floor. `prod21d` is the production of 21 days. -/
def minOnSiteCapacity (full : Nat) (externalContract poultryLitterManure : Bool) (prod21d : Nat) : Nat :=
  if !externalContract then full
  else if poultryLitterManure then 0
  else min full prod21d

/-- Source: Portaria 79/2022 [decreto] art. 4 n.º 5-6 (vigor 1900-01-01). Maximum storage period in months: 12, or
24 in a justified case previously authorised by the NREAP coordinating entity. -/
def maxStorageMonths (justified authorised : Bool) : Nat :=
  if justified && authorised then 24 else 12

/-- Source: Portaria 79/2022 [decreto] art. 4 n.º 7 (vigor 1900-01-01). Material withdrawn from lagoons after the
retention limit is a «lama» (sludge) under DL 276/2009. -/
def isSludge (monthsStored : Nat) (justified authorised : Bool) : Bool :=
  decide (monthsStored > maxStorageMonths justified authorised)

/-- Source: Portaria 79/2022 [decreto] art. 4 n.º 8 (vigor 1900-01-01). The request is filed at least 30 days
before the end of the normal 12-month period (day indices). -/
def requestOnTime (filed endOf12Months : Nat) : Bool := decide (filed + 30 ≤ endOf12Months)

/-- Source: Portaria 79/2022 [decreto] art. 4 n.º 8 (vigor 1900-01-01). Decision deadline: 15 days after filing. -/
def decisionDeadline (filed : Nat) : Nat := filed + 15

theorem authorisation_decided_in_time (filed e : Nat) (h : requestOnTime filed e = true) :
    decisionDeadline filed < e := by
  simp [requestOnTime, decisionDeadline] at *; omega

/-- The external contract never raises the on-site requirement. -/
theorem onSite_le_full (full p : Nat) (c b : Bool) : minOnSiteCapacity full c b p ≤ full := by
  unfold minOnSiteCapacity; cases c <;> cases b <;> simp [Nat.min_le_left]

/-- Without authorisation, more than 12 months makes the material a sludge. -/
theorem sludge_after_12 (m : Nat) (j : Bool) (h : m > 12) : isSludge m j false = true := by
  cases j <;> simp [isSludge, maxStorageMonths, h]

/-! ## Art. 5 - siting and construction of storage structures -/

structure Siting where
  distWatercourse : Nat   -- m from the banks of watercourses
  distAbstraction : Nat   -- m from water abstraction points
  distThirdParty : Nat    -- m from third-party buildings (housing, industry, commerce, services)
  distanceImpossible : Bool -- c): the 25 m cannot be observed
  mitigation : Bool       -- c) i)-ii): tree screen or other adequate measures
  floodZone : Bool        -- d)
  inReservoirBand : Bool  -- e): within the 100 m band of a protected reservoir or lake
  preexistingWaterTitle : Bool -- n.º 3
  deriving Repr

/-- Source: Portaria 79/2022 [decreto] art. 5 n.º 2-3 (vigor 1900-01-01). Siting restrictions (10 m, 25 m, 25 m or
mitigation, flood zones, 100 m band), not applicable where a water-use title was already issued at entry into force. -/
def sitingAllowed (s : Siting) : Bool :=
  s.preexistingWaterTitle ||
  (decide (s.distWatercourse ≥ 10) && decide (s.distAbstraction ≥ 25) &&
   (decide (s.distThirdParty ≥ 25) || (s.distanceImpossible && s.mitigation)) &&
   !s.floodZone && !s.inReservoirBand)

/-- Source: Portaria 79/2022 [decreto] art. 5 n.º 4-5 (vigor 1900-01-01). Structures must be impermeabilised (base
and side walls) and fenced. -/
def constructionOk (impermeable fenced : Bool) : Bool := impermeable && fenced

/-- Source: Portaria 79/2022 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Reception and transport system: capacity
for two days' production (plus rainfall for open collectors); with slurry sieving, at least 80 % of that, provided
complementary capacity for the solid fraction exists. -/
def receptionCapacityOk (capacity prod2d rain : Nat) (openCollector sieving solidCapacity : Bool) : Bool :=
  let need := prod2d + (if openCollector then rain else 0)
  decide (capacity ≥ need) || (sieving && solidCapacity && decide (100 * capacity ≥ 80 * need))

/-- Source: Portaria 79/2022 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Liquid and semi-liquid storage structures
at most 5000 m3 each; manure in nitreiras at most 3 m (300 cm) high. -/
def sizeOk (liquidStructureM3 : Nat) (nitreiraHeightCm : Nat) : Bool :=
  decide (liquidStructureM3 ≤ 5000) && decide (nitreiraHeightCm ≤ 300)

/-- Below 25 m from a third-party building, siting is allowed only with impossibility and mitigation (absent a
pre-existing title). -/
theorem near_building_needs_mitigation (s : Siting) (h : s.distThirdParty < 25)
    (hn : s.preexistingWaterTitle = false) (ok : sitingAllowed s = true) :
    s.distanceImpossible = true ∧ s.mitigation = true := by
  simp [sitingAllowed, hn] at ok
  have : ¬ (25 ≤ s.distThirdParty) := by omega
  simp_all

/-- Sieving can lower the required capacity by at most 20 %. -/
theorem sieving_floor (c p r : Nat) (o sv sc : Bool) (h : receptionCapacityOk c p r o sv sc = true) :
    100 * c ≥ 80 * p := by
  unfold receptionCapacityOk at h
  cases o <;> cases sv <;> cases sc <;> simp at h <;> omega

/-! ## Art. 9 - e-GTEP transport records -/

structure Transporter where
  annualProduction : Nat  -- t ou m3 por ano (0 if not a producer)
  isProducer : Bool
  pcip : Bool
  transfersToOthers : Bool
  isUnitUiepEtepBiogas : Bool -- b)
  distanceKm : Nat
  effluentIsWaste : Bool
  isReceiver : Bool       -- d)
  dgavConstraint : Bool   -- e)
  deriving Repr

/-- Source: Portaria 79/2022 [decreto] art. 9 n.º 2 a) (vigor 1900-01-01). Producers above 200 t or m3 per year or
under PCIP that transfer effluent. -/
def coveredA (t : Transporter) : Bool :=
  t.isProducer && (decide (t.annualProduction > 200) || t.pcip) && t.transfersToOthers

/-- Source: Portaria 79/2022 [decreto] art. 9 n.º 2 c) (vigor 1900-01-01). Producers up to 200 t or m3 per year
transferring effluent more than 30 km away or as waste (alternatives). -/
def coveredC (t : Transporter) : Bool :=
  t.isProducer && decide (t.annualProduction ≤ 200) && t.transfersToOthers &&
    (decide (t.distanceKm > 30) || t.effluentIsWaste)

/-- Source: Portaria 79/2022 [decreto] art. 9 n.º 2 c) (vigor 1900-01-01). Conjunctive reading of i) and ii). -/
def smallProducerCovered_conj (t : Transporter) : Bool :=
  t.isProducer && decide (t.annualProduction ≤ 200) && t.transfersToOthers &&
    (decide (t.distanceKm > 30) && t.effluentIsWaste)

/-- Source: Portaria 79/2022 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Whether the e-GTEP regime of n.º 1 applies. -/
def egtepRequired (t : Transporter) : Bool :=
  coveredA t || t.isUnitUiepEtepBiogas || coveredC t || t.isReceiver || t.dgavConstraint

/-- Source: Portaria 79/2022 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Access to the e-GTEP system only for the
entities of n.º 2 a) to d) (validation by the system taken as given). -/
def egtepAccess (t : Transporter) : Bool :=
  coveredA t || t.isUnitUiepEtepBiogas || coveredC t || t.isReceiver

/-- Source: Portaria 79/2022 [decreto] art. 9 n.º 1 c) ii), d) iii), e) (vigor 1900-01-01). Deadlines in consecutive
days from reception: closure by the operator 15, completion by the receiver 10, confirmation when the operator was
prevented 15. -/
structure EgtepDeadlines where
  closure : Nat
  receiverCompletion : Nat
  preventedConfirmation : Nat

def egtepDeadlines (reception : Nat) : EgtepDeadlines :=
  ⟨reception + 15, reception + 10, reception + 15⟩

/-- Source: Portaria 79/2022 [decreto] art. 9 n.º 1 g) (vigor 1900-01-01). After notification of irregularities the
operator regularises within 15 consecutive days, failing which other inspection bodies are informed. -/
def reportToInspection (notified regularisedOn : Option Nat) : Bool :=
  match notified, regularisedOn with
  | some n, some r => decide (r > n + 15)
  | some _, none => true
  | none, _ => false

/-- Finding (depends on the reading): if n.º 2 c) identifies only the producers that meet its
subalíneas, under a DGAV constraint a small, nearby, non-waste producer is bound by the e-GTEP
regime but has no access to the system that issues the e-GTEP. If it identifies every producer of up
to 200 t/m3, there is access. -/
theorem egtep_duty_without_access :
    ∃ t : Transporter, egtepRequired t = true ∧ egtepAccess t = false := by
  refine ⟨⟨100, true, false, true, false, 10, false, false, true⟩, ?_, ?_⟩ <;> decide

/-- Outside e), duty and access coincide. -/
theorem access_iff_required_without_dgav (t : Transporter) (h : t.dgavConstraint = false) :
    egtepAccess t = egtepRequired t := by
  simp [egtepAccess, egtepRequired, h]

/-- The two readings of n.º 2 c) differ: a small producer sending non-waste effluent 50 km away. -/
theorem small_producer_readings_differ :
    ∃ t : Transporter, coveredC t = true ∧ smallProducerCovered_conj t = false := by
  refine ⟨⟨100, true, false, true, false, 50, false, false, false⟩, ?_, ?_⟩ <;> decide

/-- The receiver must complete its fields before the operator's closure deadline. -/
theorem receiver_before_closure (r : Nat) :
    (egtepDeadlines r).receiverCompletion < (egtepDeadlines r).closure := by
  simp [egtepDeadlines]

/-! ## Art. 10 - PGEP and DPVA -/

/-- Source: Portaria 79/2022 [decreto] art. 10 n.º 5 (vigor 1900-01-01). Gestores of x) i) and iii) must file a
PGEP with the application. -/
def pgepRequired (o : Operator) : Bool := gestorTypeI o || o.autonomousUnitAuthorised

/-- Source: Portaria 79/2022 [decreto] art. 10 n.º 6 (vigor 1900-01-01). Binding APA opinion, within 20 days, when
the farm or unit lies in water bodies associated with protected zones. -/
def pgepApaOpinionDeadline (o : Operator) (protectedZone : Bool) (requested : Nat) : Option Nat :=
  if pgepRequired o && protectedZone then some (requested + 20) else none

/-- Source: Portaria 79/2022 [decreto] art. 10 n.º 8 (vigor 1900-01-01). PGEP approval period: 40 days. -/
def pgepApprovalDeadline (filed : Nat) : Nat := filed + 40

/-- Source: Portaria 79/2022 [decreto] art. 10 n.º 11 (vigor 1900-01-01). DPVA for calendar year `y` due by 1 March
of the following year. -/
def dpvaDue (y : Nat) : Date := ⟨y + 1, 3, 1⟩

/-- Source: Portaria 79/2022 [decreto] art. 10 n.º 11 (vigor 1900-01-01). Whether a DPVA submitted on `d` is on
time. -/
def dpvaOnTime (y : Nat) (d : Date) : Bool := decide (d ≤ dpvaDue y)

/-! ## Art. 11 - agricultural valorisation -/

/-- Source: Portaria 79/2022 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Valorisation of more than 200 t or m3 a
year on agricultural farms requires prior registration and a Título de Exploração before starting. -/
def registrationRequired (annualQty : Nat) : Bool := decide (annualQty > 200)

/-- Source: Portaria 79/2022 [decreto] art. 11 n.º 1, 3-4 (vigor 1900-01-01). Activity may start only with the
title; in protected zones the APA opinion must be favourable (possibly conditioned). -/
def mayStartValorisation (annualQty : Nat) (hasTitle protectedZone apaFavourable : Bool) : Bool :=
  (!registrationRequired annualQty || hasTitle) && (!protectedZone || apaFavourable)

/-- Source: Portaria 79/2022 [decreto] art. 11 n.º 3 (vigor 1900-01-01). APA opinion within 20 days. -/
def valorisationApaDeadline (requested : Nat) : Nat := requested + 20

/-- Source: Portaria 79/2022 [decreto] art. 11 n.º 10 b) (vigor 1900-01-01). DVA for calendar year `y` due by
1 March of the following year. -/
def dvaDue (y : Nat) : Date := ⟨y + 1, 3, 1⟩

/-- Source: Portaria 79/2022 [decreto] art. 11 n.º 11 (vigor 1900-01-01). Caderno de campo: authorised
agricultural farms, and agro-livestock farms valorising more than 200 t or m3 a year. -/
def cadernoDeCampoRequired (agriAuthorised agroLivestock : Bool) (annualQty : Nat) : Bool :=
  agriAuthorised || (agroLivestock && decide (annualQty > 200))

/-- Source: Portaria 79/2022 [decreto] art. 11 n.º 12 (vigor 1900-01-01). Below 200 t or m3 a year the person
responsible identifies in the IFAP beneficiary system (IB). -/
def ifapIdentificationRequired (annualQty : Nat) : Bool := decide (annualQty < 200)

/-- Finding: exactly 200 t or m3 is neither «superior» nor «inferior» to 200. -/
theorem exactly_200_falls_between :
    registrationRequired 200 = false ∧ ifapIdentificationRequired 200 = false ∧
    cadernoDeCampoRequired false true 200 = false := by decide

/-- Every other quantity is covered by exactly one of the two regimes. -/
theorem regimes_partition (q : Nat) (h : q ≠ 200) :
    (registrationRequired q || ifapIdentificationRequired q) = true ∧
    (registrationRequired q && ifapIdentificationRequired q) = false := by
  simp [registrationRequired, ifapIdentificationRequired]; omega

/-! ## Art. 12 - end-of-waste and nutrient caps -/

/-- Source: Portaria 79/2022 [decreto] art. 12 n.º 1 (vigor 1900-01-01). End-of-waste status of compost or digerido
meeting the specifications, for a producer with a Título de Exploração and a management system. -/
def endOfWaste (meetsSpecs hasTitle managementSystem : Bool) : Bool :=
  meetsSpecs && hasTitle && managementSystem

/-- Inputs per hectare: crop needs (kg/ha/year), nutrient content (kg per t or m3) and the period (years) over
which the phosphorus may be applied (n.º 5 a)). -/
structure Fertilisation where
  nNeedYear : Nat
  pNeedYear : Nat
  nContent : Nat
  pContent : Nat
  pYears : Nat
  deriving Repr

/-- Source: Portaria 79/2022 [decreto] art. 12 n.º 2, 5 a) (vigor 1900-01-01). Applying `q` (t or m3 per ha in the
year) is within the first criterion: N not above the annual need, P not above the need of the years covered. -/
def withinNutrientCaps (f : Fertilisation) (q : Nat) : Bool :=
  decide (q * f.nContent ≤ f.nNeedYear) && decide (q * f.pContent ≤ f.pNeedYear * max 1 f.pYears)

/-- Source: Portaria 79/2022 [decreto] art. 12 n.º 5 a) (vigor 1900-01-01). Maximum quantity per ha and year:
the nutrient that first meets the need is limiting (contents assumed positive). -/
def maxQuantity (f : Fertilisation) : Nat :=
  min (f.nNeedYear / f.nContent) ((f.pNeedYear * max 1 f.pYears) / f.pContent)

/-- Source: Portaria 79/2022 [decreto] art. 12 n.º 5 b)-c) (vigor 1900-01-01). Application allowed when within the
nutrient caps and not excluded by fertiliser characteristics or soil fertility status. -/
def applicationAllowed (f : Fertilisation) (q : Nat) (characteristicsOk soilStatusOk : Bool) : Bool :=
  withinNutrientCaps f q && characteristicsOk && soilStatusOk

/-- Source: Portaria 79/2022 [decreto] art. 12 n.º 7 (vigor 1900-01-01). Total nutrient carried by a mixture of
species' effluents (quantity, content): the weighted average times the total quantity. -/
def mixtureNutrient : List (Nat × Nat) → Nat
  | [] => 0
  | (q, c) :: rest => q * c + mixtureNutrient rest

/-- Source: Portaria 79/2022 [decreto] art. 12 n.º 7 (vigor 1900-01-01). Total quantity of the mixture. -/
def mixtureQuantity : List (Nat × Nat) → Nat
  | [] => 0
  | (q, _) :: rest => q + mixtureQuantity rest

/-- Source: Portaria 79/2022 [decreto] art. 12 n.º 3, 8 (vigor 1900-01-01). Own analytical results may replace the
CBPA/DGADR composition only if done at least once a year. -/
def ownAnalysesUsable (analysesPerYear : Nat) : Bool := decide (analysesPerYear ≥ 1)

/-- `maxQuantity` is exactly the largest quantity within the caps. -/
theorem maxQuantity_spec (f : Fertilisation) (hn : 0 < f.nContent) (hp : 0 < f.pContent) (q : Nat) :
    withinNutrientCaps f q = true ↔ q ≤ maxQuantity f := by
  simp only [withinNutrientCaps, maxQuantity, Bool.and_eq_true, decide_eq_true_eq, Nat.le_min,
    Nat.le_div_iff_mul_le hn, Nat.le_div_iff_mul_le hp]

/-- Spreading the phosphorus over more years never lowers the maximum quantity (nitrogen stays annual). -/
theorem maxQuantity_mono_years (f : Fertilisation) (k : Nat) (h : f.pYears ≤ k) :
    maxQuantity f ≤ maxQuantity { f with pYears := k } := by
  unfold maxQuantity
  have h1 : max 1 f.pYears ≤ max 1 k := by omega
  have h2 : f.pNeedYear * max 1 f.pYears ≤ f.pNeedYear * max 1 k := Nat.mul_le_mul_left _ h1
  have h3 := Nat.div_le_div_right (c := f.pContent) h2
  simp only
  omega

/-- However many years of phosphorus, the quantity is capped by the annual nitrogen need. -/
theorem nitrogen_always_binds (f : Fertilisation) : maxQuantity f ≤ f.nNeedYear / f.nContent :=
  Nat.min_le_left _ _

/-- The mixture total is additive: mixing two batches sums their nutrients. -/
theorem mixture_append (a b : List (Nat × Nat)) :
    mixtureNutrient (a ++ b) = mixtureNutrient a + mixtureNutrient b := by
  induction a with
  | nil => simp [mixtureNutrient]
  | cons x xs ih => obtain ⟨q, c⟩ := x; simp [mixtureNutrient, ih]; omega

end Law.Acts.Portaria_79_2022.P013
