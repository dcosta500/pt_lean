import Law.Common
import Law.Prazos.Counting

/-!
# DL n.º 16/2010 (EC type-approval of motor vehicles and trailers, Regulamento in anexo I) — batch 007

## Formalized
* Decreto art. 5 (produção de efeitos): when EC approval of new models is granted (n.ºs 1–2); the transitional
  disapplication of anexo art. 25 n.º 1 (n.º 3); national approvals for M2/M3 as an alternative (n.º 4);
  grandfathering of earlier M1 and component approvals, cut-off 29 April 2009 (n.ºs 5–6); compulsory refusal from
  1 January 2012 on recycling grounds (n.º 7).
* Anexo art. 3: the decidable definitions — «veículo a motor» (l: motor, self-propelled, ≥ 4 wheels, > 25 km/h),
  «reboque» (m), «veículo» (n), «veículo híbrido» (o: ≥ 2 converters and ≥ 2 storage systems), «veículo eléctrico
  híbrido» (p), «máquina móvel» (q), complete / incomplete / completed (t–v).
* Anexo art. 8: preconditions of an EC approval (n.ºs 1, 3) and the 20-day deadlines (n.ºs 5, 8).
* Anexo art. 17: grounds of caducity (n.º 1), variant-level scope (n.º 2), the 20-day information duty (n.º 3),
  and the restriction of art. 26 to caducity under n.º 1 a) (n.º 4).
* Anexo art. 20: provisional approval (n.º 2), its revocation six months after a Commission refusal (n.º 4), the
  UNECE carve-out (n.º 5).
* Anexo art. 22: small-series national approval: exemption conditions (n.ºs 1–3), territorial validity and the
  60-day decision period of the other Member States (n.ºs 7–8), grounds for refusal (n.ºs 9, 11).
* Anexo art. 25: registration / sale / entry into service (n.ºs 1–4).
* Anexo art. 26: end-of-series vehicles: 12 / 18-month windows, eligibility, quantity, 3-month decision.
* Anexo art. 28: refusal of registration of conforming vehicles for at most six months.
* Anexo art. 29: non-conformity test (n.ºs 2–3), six-month action period (n.ºs 4, 6), 20-day notice (n.º 8).
* Anexo art. 31: recall; revocation condition and the 20-day notice (n.º 5).
* Anexo art. 39: the assessment report reviewed at most every three years (n.º 2).
* Anexo art. 42: ADR classes EX/II, EX/III, FL, OX, AT with the 61 °C, 3000 l and 1000 l thresholds.

## Modelling choices
* Periods in days are counted as continuous calendar days (`Date.addDays`); the act does not state the counting
  regime, so these are upper references, not a decision on CPA counting. Months use `Law.Prazos.addMonths`
  (CC 279 c)); "três anos" is 36 months.
* The dates of the tables in anexo XX of the Regulamento (columns 3 and 4) and the quantitative limits of
  anexo XII are not in the article text: they are parameters.
* Judgments ("sério risco", "motivos razoáveis", "requisitos alternativos adequados", "medidas satisfatórias",
  equivalence of national provisions) are `Bool` inputs.
* Art. 25 n.º 1 "sem prejuízo do disposto nos artigos 28.º e 29.º" is read as: a valid certificate of conformity
  is necessary, and a measure under art. 28 or 29 can still block the vehicle.
* Art. 42: the substance carried is one enum value; tank capacity is in litres; thresholds are strict
  ("superior a"), flash point "não superior a 61 ºC" is ≤ 61.

## Notes (not findings)
* Decreto art. 5 n.º 3, read literally, exempts from anexo art. 25 n.º 1 (until the column-4 date) a vehicle with
  no approval at all, while a vehicle nationally approved after the column-3 date is not exempt
  (`no_approval_vs_late_national`). The exempt vehicle remains bound by the technical requirements (anexo art. 25
  n.º 3), so this is a transitional choice, not a loophole.
* Anexo art. 17 n.º 4 says "caso a interrupção da produção se verifique nas circunstâncias referidas na alínea a)",
  but alínea a) is a ground of caducity, not of interruption; read as "caducity under a)" (`eosEligible`,
  `eos_requires_ground_a`). Art. 17 n.º 6 cites "o artigo anterior" for the communication of n.º 5 (a slip for
  "número anterior"); it changes no rule.
* Anexo art. 26: the 3-month decision period (n.º 5) can end after the 12-month window (n.º 3) closes
  (`eos_decision_after_window`): a request filed late in the window may be decided only after it.
* Anexo art. 42 c)–e): a tank of exactly 3000 l (or battery vehicle of exactly 1000 l) is in no class
  (`tank_3000_unclassified`); a battery vehicle for an oxidizing substance is AT, not OX (`ox_battery_is_at`).
* Anexo art. 3 l): exactly 25 km/h, or three wheels, is not a «veículo a motor» (`motor_vehicle_boundaries`).

## Findings
None.

## Left out
* Anexo art. 3 a)–k), r), s), x)–ss): definitions without a decidable condition (used only as vocabulary).
* Art. 8 n.ºs 2, 4, 6, 7 (procedure, numbering, information duties without a fixed deadline beyond "trimestralmente"),
  art. 20 n.ºs 1, 3, 6, 7, art. 22 n.ºs 4–6, 10, art. 26 n.º 7, art. 28 n.º 2, art. 29 n.ºs 5, 7, 9, art. 31 n.ºs 1–4,
  6, art. 39 n.ºs 1, 3–6: procedural or organisational.
-/

namespace Law.Acts.DL_16_2010.P007

open Law

/-- `act` happens no later than `n` continuous calendar days after `start`. -/
def withinDays (start act : Date) (n : Nat) : Bool := decide (act ≤ start.addDays n)

/-- `act` happens no later than `k` months after `start` (CC 279 c)). -/
def withinMonths (start act : Date) (k : Nat) : Bool := decide (act ≤ Law.Prazos.addMonths start k)

/-! ## Decreto art. 5 — produção de efeitos -/

/-- Source: DL 16/2010 [decreto] art. 5 n.º 1 (vigor 1900-01-01). IMTT grants EC approval to new models from the
date of anexo XX (`annexDate`); n.º 2: on the manufacturer's request, already from the entry into force of the
decree-law (`entryIntoForce`). -/
def ecApprovalAvailable (today annexDate entryIntoForce : Date) (manufacturerRequest : Bool) : Bool :=
  decide (annexDate ≤ today) || (manufacturerRequest && decide (entryIntoForce ≤ today))

/-- Approval history of a new vehicle, for decreto art. 5 n.º 3. -/
inductive PriorApproval where
  | none
  | national (granted : Date)
  | ec
  deriving DecidableEq, Repr

/-- Source: DL 16/2010 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Until the column-4 date of anexo XX, anexo
art. 25 n.º 1 does not apply to new vehicles nationally approved before the column-3 date, nor to vehicles with no
approval at all. Returns whether art. 25 n.º 1 applies. -/
def art25n1Applies (today col3 col4 : Date) (p : PriorApproval) : Bool :=
  let exemptKind : Bool :=
    match p with
    | .none => true
    | .national g => decide (g < col3)
    | .ec => false
  !(decide (today < col4) && exemptKind)

/-- Vehicle categories mentioned in this batch (decreto art. 5 n.ºs 4–5). -/
inductive Category where
  | M1 | M2 | M3 | N1 | other
  deriving DecidableEq, Repr

/-- Source: DL 16/2010 [decreto] art. 5 n.º 4 (vigor 1900-01-01). On the manufacturer's request and until the
column-3 dates of lines 6 and 9 of anexo XX (`col3Line`), IMTT grants national approvals instead of EC approval to
M2 and M3 vehicles whose systems, components and technical units are approved under the acts of anexo IV part I. -/
def nationalAlternativeM23 (today col3Line : Date) (c : Category) (request annexIVPartIApproved : Bool) : Bool :=
  (c == .M2 || c == .M3) && request && decide (today ≤ col3Line) && annexIVPartIApproved

/-- Source: DL 16/2010 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Cut-off: EC approvals of systems, components or
technical units granted before 29 April 2009 are not invalidated. -/
def componentCutoff : Date := ⟨2009, 4, 29⟩

/-- Source: DL 16/2010 [decreto] art. 5 n.ºs 5–6 (vigor 1900-01-01). An earlier EC approval stays valid (and can be
extended): an M1 vehicle approval granted before the Regulamento entered into force (n.º 5), or a system /
component / technical-unit approval granted before 29 April 2009 (n.º 6). -/
def earlierApprovalPreserved (isVehicle : Bool) (c : Category) (granted regulamentoInForce : Date) : Bool :=
  if isVehicle then c == .M1 && decide (granted < regulamentoInForce)
  else decide (granted < componentCutoff)

/-- Source: DL 16/2010 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Start of the compulsory refusal on reuse,
recycling and recovery grounds. -/
def recyclingRefusalStart : Date := ⟨2012, 1, 1⟩

/-- Source: DL 16/2010 [decreto] art. 5 n.º 7 (vigor 1900-01-01). From 1 January 2012 IMTT refuses EC or national
approval of new models that do not comply with the Regulamento of decreto art. 1 n.º 2 (DL 149/2008, recycling). -/
def mustRefuseRecycling (today : Date) (compliesRecyclingRegulamento : Bool) : Bool :=
  decide (recyclingRefusalStart ≤ today) && !compliesRecyclingRegulamento

/-! ## Anexo art. 3 — definitions -/

structure VehicleFacts where
  hasPropulsionMotor : Bool
  selfPropelled : Bool
  wheels : Nat
  /-- maximum design speed, km/h -/
  maxDesignSpeed : Nat
  wheeled : Bool
  designedToBeTowedByMotorVehicle : Bool
  energyConverters : Nat
  energyStorageSystems : Nat
  storesConsumableFuel : Bool
  storesElectricEnergy : Bool
  designedForWork : Bool
  suitableForPassengersOrGoods : Bool
  mountedOnMotorVehicleFrame : Bool

/-- Source: DL 16/2010 [anexo] art. 3 l) (vigor 1900-01-01). «Veículo a motor»: propulsion motor, moves by its own
means, at least four wheels, maximum design speed above 25 km/h. -/
def isMotorVehicle (v : VehicleFacts) : Bool :=
  v.hasPropulsionMotor && v.selfPropelled && decide (4 ≤ v.wheels) && decide (25 < v.maxDesignSpeed)

/-- Source: DL 16/2010 [anexo] art. 3 m), n) (vigor 1900-01-01). «Reboque»: wheeled, no own propulsion, designed to
be towed by a motor vehicle; «veículo»: a motor vehicle or a trailer. -/
def isTrailer (v : VehicleFacts) : Bool :=
  v.wheeled && !v.selfPropelled && v.designedToBeTowedByMotorVehicle

def isVehicle (v : VehicleFacts) : Bool := isMotorVehicle v || isTrailer v

/-- Source: DL 16/2010 [anexo] art. 3 o), p) (vigor 1900-01-01). «Veículo híbrido»: at least two different energy
converters and two different storage systems on board for propulsion; «eléctrico híbrido»: a hybrid drawing on both
a consumable fuel and an electric storage device. -/
def isHybrid (v : VehicleFacts) : Bool := decide (2 ≤ v.energyConverters) && decide (2 ≤ v.energyStorageSystems)

def isHybridElectric (v : VehicleFacts) : Bool :=
  isHybrid v && v.storesConsumableFuel && v.storesElectricEnergy

/-- Source: DL 16/2010 [anexo] art. 3 q) (vigor 1900-01-01). «Máquina móvel»: self-propelled, designed to perform
work, unsuitable for carrying passengers or goods; machinery mounted on a motor-vehicle frame is excluded. -/
def isMobileMachinery (v : VehicleFacts) : Bool :=
  v.selfPropelled && v.designedForWork && !v.suitableForPassengersOrGoods && !v.mountedOnMotorVehicleFrame

/-- Completion status (art. 3 t)–v)). -/
inductive Completion where
  | complete | incomplete | completed
  deriving DecidableEq, Repr

/-- Source: DL 16/2010 [anexo] art. 3 t), u), v) (vigor 1900-01-01). Complete: needs no completion; incomplete: needs
at least one more stage; completed: results from multi-stage approval and meets the requirements. -/
def completionOf (needsMoreStages resultsFromMultiStage : Bool) : Completion :=
  if needsMoreStages then .incomplete else if resultsFromMultiStage then .completed else .complete

/-- Art. 3 l) is strict in both thresholds: 25 km/h, or three wheels, is not a motor vehicle; 26 km/h with four
wheels is. -/
theorem motor_vehicle_boundaries (v : VehicleFacts) :
    (v.maxDesignSpeed = 25 → isMotorVehicle v = false) ∧
    (v.wheels = 3 → isMotorVehicle v = false) ∧
    (v.hasPropulsionMotor = true → v.selfPropelled = true → v.wheels = 4 → v.maxDesignSpeed = 26 →
      isMotorVehicle v = true) := by
  refine ⟨fun h => ?_, fun h => ?_, fun h1 h2 h3 h4 => ?_⟩ <;> simp [isMotorVehicle, *]

/-- A motor vehicle is never a trailer (self-propulsion separates l) and m)). -/
theorem motor_not_trailer (v : VehicleFacts) : isMotorVehicle v = true → isTrailer v = false := by
  simp only [isMotorVehicle, isTrailer]; cases v.selfPropelled <;> simp

/-! ## Anexo art. 8 — disposições gerais -/

/-- Source: DL 16/2010 [anexo] art. 8 n.ºs 1, 3 (vigor 1900-01-01). IMTT may grant an EC approval only after the
art. 12 procedures were properly applied (n.º 1); if the type, although compliant, poses a serious risk to road
safety, environment or public health it may refuse (n.º 3, `imttRefusesForRisk` only effective with `seriousRisk`).
-/
def ecApprovalGranted (art12Satisfied compliant seriousRisk imttRefusesForRisk : Bool) : Bool :=
  art12Satisfied && compliant && !(seriousRisk && imttRefusesForRisk)

/-- Source: DL 16/2010 [anexo] art. 8 n.ºs 5, 8 (vigor 1900-01-01). Copies of the EC certificate go to the other
approval authorities within 20 days (of the approval, n.º 5; of the receipt of a request, n.º 8). -/
def certificateCopyDays : Nat := 20

def certificateCopyOnTime (trigger sent : Date) : Bool := withinDays trigger sent certificateCopyDays

/-! ## Anexo art. 17 — caducidade -/

/-- Source: DL 16/2010 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Grounds of caducity of a vehicle EC approval. -/
inductive CaducityGround where
  /-- a) new requirements become mandatory and the approval cannot be updated -/
  | newRequirements
  /-- b) voluntary and definitive interruption of production -/
  | productionStopped
  /-- c) a special restriction -/
  | specialRestriction
  deriving DecidableEq, Repr

/-- Source: DL 16/2010 [anexo] art. 17 n.º 1 a)–c) (vigor 1900-01-01). Which ground (if any) applies; a) needs both
mandatory new requirements and impossibility of updating; b) needs a voluntary and definitive interruption. -/
def caducityGround (newReqMandatory updatable voluntary definitive specialRestriction : Bool) :
    Option CaducityGround :=
  if newReqMandatory && !updatable then some .newRequirements
  else if voluntary && definitive then some .productionStopped
  else if specialRestriction then some .specialRestriction
  else none

/-- Source: DL 16/2010 [anexo] art. 17 n.º 2 (vigor 1900-01-01). If only one variant or version lapses, the caducity
is limited to it: the whole vehicle approval lapses only when the ground affects the whole model. -/
def wholeApprovalLapses (groundApplies affectsWholeModel : Bool) : Bool := groundApplies && affectsWholeModel

/-- Source: DL 16/2010 [anexo] art. 17 n.º 3 (vigor 1900-01-01). After the manufacturer's notice of definitive
interruption, IMTT informs the other authorities within 20 days. -/
def interruptionNoticeOnTime (notified informed : Date) : Bool := withinDays notified informed 20

/-! ## Anexo art. 20 — novas tecnologias -/

/-- Source: DL 16/2010 [anexo] art. 20 n.ºs 2, 5 (vigor 1900-01-01). Pending the Commission decision, IMTT may grant
a provisional approval valid in Portugal only if it informs the Commission and the Member States with the dossier of
a)–c); the regime does not apply to a system conforming to a UNECE regulation the Community has acceded to. -/
def provisionalApprovalPossible (manufacturerRequest decisionPending dossierABC informed unece : Bool) : Bool :=
  manufacturerRequest && decisionPending && dossierABC && informed && !unece

/-- Source: DL 16/2010 [anexo] art. 20 n.º 4 (vigor 1900-01-01). If the Commission refuses authorisation, the
provisional approval is revoked six months after the date of the Commission decision. -/
def provisionalRevocationDate (commissionRefusal : Date) : Date := Law.Prazos.addMonths commissionRefusal 6

/-- Source: DL 16/2010 [anexo] art. 20 n.º 4 (vigor 1900-01-01). Vehicles built under the provisional approval
before its revocation may still be registered, sold or put into service (in States that accepted it). -/
def provisionalVehicleMayCirculate (built commissionRefusal : Date) (stateAccepted : Bool) : Bool :=
  stateAccepted && decide (built < provisionalRevocationDate commissionRefusal)

/-! ## Anexo art. 22 — pequenas séries -/

/-- Source: DL 16/2010 [anexo] art. 22 n.ºs 1–3 (vigor 1900-01-01). IMTT may waive provisions of the acts of anexo IV
or XI (n.º 1, needing adequate alternative requirements) or of the Regulamento (n.º 2) for vehicles produced within
the limits of anexo XII part A n.º 2 (`annexXIILimit`, a parameter), and only on reasonable grounds (n.º 3). -/
def smallSeriesExemption (produced annexXIILimit : Nat) (waivesActProvisions alternativeRequirementsAdequate
    reasonableGrounds : Bool) : Bool :=
  decide (produced ≤ annexXIILimit) && reasonableGrounds &&
    (!waivesActProvisions || alternativeRequirementsAdequate)

/-- Source: DL 16/2010 [anexo] art. 22 n.ºs 7–9 (vigor 1900-01-01). Validity is limited to Portugal; another Member
State decides on acceptance within 60 days of receipt and may refuse only on reasonable grounds that the technical
provisions are not equivalent. -/
def otherStateDecisionDeadline (received : Date) : Date := received.addDays 60

def otherStateMayRefuse (notEquivalentReasonableGrounds : Bool) : Bool := notEquivalentReasonableGrounds

/-! ## Anexo art. 25 — matrícula, venda e entrada em circulação -/

/-- Source: DL 16/2010 [anexo] art. 25 n.ºs 1–3 (vigor 1900-01-01). Registration (or entry into service) needs a valid
certificate of conformity (n.º 1), without prejudice to measures under arts. 28–29; a vehicle exempt from the
certificate needs to meet the technical requirements (n.º 3); an incomplete vehicle may be refused definitive
registration and entry into service while incomplete (n.º 2, `refuseIncomplete`). -/
def registrationAllowed (validCoC cocExempt meetsTechReqs blockedArt28or29 : Bool) (c : Completion)
    (refuseIncomplete : Bool) : Bool :=
  (if cocExempt then meetsTechReqs else validCoC) && !blockedArt28or29 &&
    !(c == .incomplete && refuseIncomplete)

/-- Source: DL 16/2010 [anexo] art. 25 n.ºs 1–2 (vigor 1900-01-01). Sale: an incomplete vehicle must be allowed to be
sold (n.º 2); otherwise the n.º 1 conditions apply. -/
def saleAllowed (validCoC cocExempt meetsTechReqs blockedArt28or29 : Bool) (c : Completion) : Bool :=
  !blockedArt28or29 && (c == .incomplete || (if cocExempt then meetsTechReqs else validCoC))

/-- Source: DL 16/2010 [anexo] art. 25 n.º 4 (vigor 1900-01-01). Small series: registrations, sales or entries into
service in a year do not exceed the number in anexo XII part A (`annexXIIALimit`, a parameter). -/
def smallSeriesYearOk (countInYear annexXIIALimit : Nat) : Bool := decide (countInYear ≤ annexXIIALimit)

/-- Decreto art. 5 n.º 3 read literally: before the column-4 date, a vehicle with no approval escapes art. 25
n.º 1, while one nationally approved on or after the column-3 date does not. -/
theorem no_approval_vs_late_national (today col3 col4 g : Date) (h1 : today < col4) (h2 : ¬ g < col3) :
    art25n1Applies today col3 col4 .none = false ∧
    art25n1Applies today col3 col4 (.national g) = true := by
  simp [art25n1Applies, h1, h2]

/-! ## Anexo art. 26 — veículos de fim de série -/

/-- Source: DL 16/2010 [anexo] art. 26 n.º 3 (vigor 1900-01-01). End-of-series window: 12 months from caducity for
complete vehicles, 18 months for completed vehicles (incomplete vehicles are not covered). -/
def eosWindowMonths : Completion → Option Nat
  | .complete => some 12
  | .completed => some 18
  | .incomplete => none

def eosWindowEnd (caducity : Date) (c : Completion) : Option Date :=
  (eosWindowMonths c).map (Law.Prazos.addMonths caducity)

/-- Source: DL 16/2010 [anexo] art. 26 n.ºs 1–3, 5 (vigor 1900-01-01), with anexo art. 17 n.º 4. A vehicle conforming
to a lapsed EC-approved model may be registered if: it had a valid EC approval when produced and was not registered
or put into service before caducity (n.º 2); the caducity was under art. 17 n.º 1 a) (art. 17 n.º 4); the date is
within the window (n.º 3); and it is within the quantity IMTT authorised (n.º 5) inside the anexo XII part B limit
(n.º 1). -/
def eosEligible (validAtProduction registeredBeforeCaducity : Bool) (ground : CaducityGround)
    (c : Completion) (caducity today : Date) (countRegistered authorised annexXIIBLimit : Nat) : Bool :=
  validAtProduction && !registeredBeforeCaducity && ground == .newRequirements &&
    (match eosWindowEnd caducity c with
     | some e => decide (caducity ≤ today) && decide (today ≤ e)
     | none => false) &&
    decide (countRegistered < authorised) && decide (authorised ≤ annexXIIBLimit)

/-- Source: DL 16/2010 [anexo] art. 26 n.º 5 (vigor 1900-01-01). IMTT decides within three months of receipt of the
request. -/
def eosDecisionDeadline (requestReceived : Date) : Date := Law.Prazos.addMonths requestReceived 3

/-- Art. 17 n.º 4 shuts art. 26 for caducity under b) or c). -/
theorem eos_requires_ground_a (vp rb : Bool) (g : CaducityGround) (c : Completion) (cad t : Date) (n a l : Nat)
    (hg : g ≠ .newRequirements) : eosEligible vp rb g c cad t n a l = false := by
  cases g <;> simp_all [eosEligible]

/-- The 3-month decision period can end after a 12-month window closes: caducity 2011-01-15, request received
2011-12-01, decision due 2012-03-01, window closed 2012-01-15. -/
theorem eos_decision_after_window :
    eosWindowEnd ⟨2011, 1, 15⟩ .complete = some ⟨2012, 1, 15⟩ ∧
    eosDecisionDeadline ⟨2011, 12, 1⟩ = ⟨2012, 3, 1⟩ := by decide

/-- Source: DL 16/2010 [anexo] art. 26 n.º 6 (vigor 1900-01-01). Applies "com as devidas adaptações" to nationally
approved vehicles not registered before the national approval lapsed under decreto art. 5 because EC approval became
compulsory. -/
def eosNationalApplies (nationalApproval notRegisteredBeforeLapse lapsedUnderArt5 : Bool) : Bool :=
  nationalApproval && notRegisteredBeforeLapse && lapsedUnderArt5

/-! ## Anexo art. 28 — veículos conformes que representam risco -/

/-- Source: DL 16/2010 [anexo] art. 28 n.º 1 (vigor 1900-01-01). IMTT may refuse registration, sale or entry into
service of conforming new vehicles posing a serious risk for at most six months: lawful iff serious risk and the end
of the refusal is within six months of its start. -/
def art28RefusalLawful (seriousRisk : Bool) (start stop : Date) : Bool :=
  seriousRisk && withinMonths start stop 6

/-! ## Anexo art. 29 — não conformidade -/

/-- Source: DL 16/2010 [anexo] art. 29 n.ºs 2–3 (vigor 1900-01-01). Non-conformity: discrepancies with the EC
certificate or approval dossier, unless the tolerances of the regulatory acts are respected. -/
def nonConforming (discrepancyFound withinTolerances : Bool) : Bool := discrepancyFound && !withinTolerances

/-- Source: DL 16/2010 [anexo] art. 29 n.ºs 4, 6 (vigor 1900-01-01). The approving Member State acts as soon as
possible and at the latest within six months of the request. -/
def art29ActionOnTime (request action : Date) : Bool := withinMonths request action 6

/-- Source: DL 16/2010 [anexo] art. 29 n.º 8 (vigor 1900-01-01). IMTT informs the other authorities of any revocation
within 20 days. -/
def art29RevocationNoticeOnTime (revoked informed : Date) : Bool := withinDays revoked informed 20

/-! ## Anexo art. 31 — retirada do mercado -/

/-- Source: DL 16/2010 [anexo] art. 31 n.º 5 (vigor 1900-01-01). IMTT takes protective measures, including revocation
of the vehicle EC approval, if the manufacturer's measures are not satisfactory and the manufacturer does not propose
and apply effective corrective measures. -/
def recallRevocationPossible (measuresSatisfactory effectiveCorrective : Bool) : Bool :=
  !measuresSatisfactory && !effectiveCorrective

/-- Source: DL 16/2010 [anexo] art. 31 n.º 5 (vigor 1900-01-01). A revocation is notified to the manufacturer, the
other authorities and the Commission within 20 days. -/
def recallRevocationNoticeOnTime (revoked notified : Date) : Bool := withinDays revoked notified 20

/-! ## Anexo art. 39 — avaliação das competências -/

/-- Source: DL 16/2010 [anexo] art. 39 n.º 2 (vigor 1900-01-01). The assessment report is reviewed after at most three
years. -/
def reportReviewOnTime (report review : Date) : Bool := withinMonths report review 36

/-! ## Anexo art. 42 — classes ADR -/

/-- Dangerous goods carried, for art. 42. -/
inductive Cargo where
  | explosivesTypeII
  | explosivesTypeIII
  /-- liquid with flash point in °C -/
  | liquid (flashPoint : Int)
  | flammableGas
  /-- class 5.1, marginal 2501, 1.a) -/
  | oxidizing51
  | otherDangerous
  deriving DecidableEq, Repr

/-- Containment, with capacity in litres. -/
inductive Containment where
  /-- tank container, fixed or demountable tank -/
  | tank (litres : Nat)
  | batteryVehicle (litres : Nat)
  | other
  deriving DecidableEq, Repr

inductive AdrClass where
  | EXII | EXIII | FL | OX | AT
  deriving DecidableEq, Repr

/-- Source: DL 16/2010 [anexo] art. 42 a)–e) (vigor 1900-01-01). EX/II, EX/III: explosives in transport units of type
ii / iii; FL: liquids with flash point ≤ 61 °C or flammable gases in tanks > 3000 l, or battery vehicles > 1000 l for
flammable gases; OX: class 5.1 substances in tanks > 3000 l; AT: other dangerous goods in tanks > 3000 l or battery
vehicles > 1000 l, except FL and OX. -/
def adrClass (g : Cargo) (k : Containment) : Option AdrClass :=
  match g with
  | .explosivesTypeII => some .EXII
  | .explosivesTypeIII => some .EXIII
  | _ =>
    let flammable : Bool :=
      match g with
      | .liquid fp => decide (fp ≤ 61)
      | .flammableGas => true
      | _ => false
    let isFL : Bool :=
      match k with
      | .tank l => flammable && decide (3000 < l)
      | .batteryVehicle l => g == .flammableGas && decide (1000 < l)
      | .other => false
    let isOX : Bool :=
      match k with
      | .tank l => g == .oxidizing51 && decide (3000 < l)
      | _ => false
    let isAT : Bool :=
      match k with
      | .tank l => decide (3000 < l)
      | .batteryVehicle l => decide (1000 < l)
      | .other => false
    if isFL then some .FL else if isOX then some .OX else if isAT then some .AT else none

/-- Thresholds are strict: a 3000 l tank, or a 1000 l battery vehicle, falls in no class for non-explosives. -/
theorem tank_3000_unclassified (g : Cargo) (hII : g ≠ .explosivesTypeII) (hIII : g ≠ .explosivesTypeIII) :
    adrClass g (.tank 3000) = none ∧ adrClass g (.batteryVehicle 1000) = none := by
  cases g <;> simp_all [adrClass]

/-- An oxidizing substance in a battery vehicle above 1000 l is AT (OX covers tanks only); a liquid at 61 °C in a
3001 l tank is FL, at 62 °C it is AT. -/
theorem ox_battery_is_at :
    adrClass .oxidizing51 (.batteryVehicle 1001) = some .AT ∧
    adrClass (.liquid 61) (.tank 3001) = some .FL ∧
    adrClass (.liquid 62) (.tank 3001) = some .AT := by decide

end Law.Acts.DL_16_2010.P007
