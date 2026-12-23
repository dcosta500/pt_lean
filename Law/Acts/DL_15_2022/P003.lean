import Law.Common
import Law.Prazos.Counting

/-!
# DL 15/2022 (regime of the Sistema Elétrico Nacional): self-consumption metering, insurance, accident reports,
# emergency measures, concession terms, network operators' duties, planning, retail registration, supplier of last resort
(arts. 95, 98, 99, 101, 103, 107, 111, 113, 115, 116, 122, 124, 128, 129, 135, 136, 137, 138, 139, 140)

## Articles formalized
95 (metering of UPAC production, storage, ACC, deadlines and cost bearers), 98 (liability insurance: proof, start of cover,
capital and its yearly update, claims-made window, franchise, notice of termination), 99 (3-day accident report, who may see
the technical report), 101 (emergency measures: conditions, black-start capacity, one-day hydro derogation, bilateral
contract), 103/107/111/116 (concession terms and award rules), 113 (network operator information duties), 115 (BT
distribution: prohibitions and the 100 000-client exemption), 122 (RDF revocation: two-year transitional management),
124 (RNT planning: ERSE powers against an independent transmission operator, 10 MW polygons), 128 (RND planning:
tariff recognition of investments, five-year horizon), 129 (PDIRD procedure: all deadlines), 135 (commercialisation
registration procedure and tacit approval), 136 (supplier rights and duties with numbers), 137 (suspension, extinction,
renunciation, five-year bar), 138 (scope of the supplier of last resort), 139 (CUR licence), 140 (CUR duties).

## Modelling choices and readings
* Periods in days: "n dias a contar de" a trigger ends on `trigger + n` (compared through `Date.toDays`); a period that
  starts on a given day and "dura" n days ends on `start + n - 1`.  Periods in months or years end on the same day-of-month
  (`addMonths`, clamped to the end of the month).  "No prazo" means the act must be done on or before the last day.
* Power is in watts (4 kW = 4000 W; 41,4 kVA = 41 400 VA; 1 MW = 1 000 000 W; 10 MW = 10 000 000 W).
* Art. 95 n.º 6 (cost of production and storage meters, "aquisição, instalação e exploração") and n.º 11 (cost of the
  meters in each IU, "instalação") are read as covering different meters; acquisition and operation of the per-IU meters are
  therefore left unassigned by the text (`costBearer` returns `none`).
* Art. 95 n.º 12: "para qualquer nível de potência" is read as lifting the 4 kW threshold of n.º 1 for the ACC commissioning
  test only; it does not by itself create a production-meter obligation in n.º 1 (`accCommissioningAllowed`).
* Art. 98 n.º 2: "até 31 de janeiro de cada ano" is read as: the proof for year Y is on time if delivered on or before 31 Jan Y.
* Art. 98 n.º 4: the capital is raised by the previous year's consumer-price index (milli-percent) from 31 March; the
  statute does not say how to round, so integer division (floor) is used.
* Art. 98 n.º 8: the notice is on time only if given within 30 days of the termination taking effect; otherwise the
  termination is not opposable to injured third parties.
* Art. 101 n.º 8: "durante um dia, após a sua ocorrência" is read as the day of the blackout and the following day.
* Art. 111 n.º 3 and art. 107 n.º 2: see the finding below.
* Art. 124 n.º 3: literal reading kept (ERSE acts when the failure is due to "razões imperiosas e alheias à sua vontade");
  the contrary reading is defined too and the difference is proved.
* Art. 129 n.º 4: "dispõe de 22 dias para promover, através de aviso ... com a antecedência de cinco dias, a consulta" is read as:
  the notice is published within 22 days of receipt and the consultation starts at least five days after the notice.
  n.º 7: the 30 days start the day after the report was sent and end 30 days after it.  n.º 11: the 60 days run from the
  receipt of the last of the three opinions.  The title of art. 129 mentions the RNT but its text concerns the PDIRD.
* Art. 135 n.º 3: the 30 days run from the request or, if additional elements were requested, from their delivery.  Elements
  delivered after the extra period count as not delivered.
* Art. 136 n.º 3 b): the one-year start period runs from the registration; c) a single interruption may not exceed one year.
* Art. 138 n.º 1: "enquanto forem aplicadas as tarifas transitórias" and afterwards the vulnerable-client rule are the two
  alternative regimes; n.º 2 cases apply in both.
* Art. 140 n.º 5: for the supplier-ceased case the six months run from the notification; for the no-offer case the CUR supplies
  until the absence ends.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
* `concession_term_conflict_RND`: art. 107 n.º 2 caps the term of the concession for the technical
  management of the distribution networks (RND in AT and MT included) at 30 years, while art. 111
  n.º 3 caps the RND concession at 35 years. Art. 108 n.º 1 entrusts the technical management of
  AT/MT distribution to the RND operator "nos termos do contrato de concessão". Depends on the
  reading. (A) Same concession: art. 107 n.º 2 cuts the term at 30 years, so the 35-year cap of art.
  111 n.º 3 is never usable for the RND, and a term of 31-35 years is accepted by one and rejected
  by the other. (B) Distinct concessions (art. 107 n.º 1 allows «separada ou conjuntamente»): 30
  years for the technical management, 35 for the RND concession, and there is no conflict.

## Left out
Art. 95 n.º 2 detail of Portaria 231/2013 (Bool input); art. 98 n.º 9, n.º 5 (revision by portaria); art. 99 n.os 5;
art. 101 n.os 1, 3, 6 costs detail, 10; art. 113 n.º 1 a)-h) (programmatic duties) and n.os 3, 6; art. 115 n.os 1-3; art. 124 n.os 1,
2, 6, 7; art. 128 n.os 1-3, 6; art. 129 n.os 1, 6, 14; art. 136 n.os 2 a), c)-g), 3 a), d)-f), h)-l), n)-x), z)-bb), dd);
art. 140 n.os 1, 3, 7, 10; art. 137 n.os 3, 9; art. 138 n.º 1 cross-reference to art. 289 n.º 6.
-/

namespace Law.Acts.DL_15_2022.P003

open Law
open Law.Prazos (mesesAntes)

/-- Same day-of-month `k` months later, clamped to the end of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `d` is on or before `start + n` days. -/
def withinDays (start : Date) (n : Nat) (d : Date) : Bool := decide (d.toDays ≤ start.toDays + n)

/-- `d` is on or before `start + k` months. -/
def withinMonths (start : Date) (k : Nat) (d : Date) : Bool := decide (d ≤ addMonths start k)

/-- The later of two dates. -/
def latestDate (a b : Date) : Date := if a.toDays ≤ b.toDays then b else a

/-! ## Art. 95 — metering of self-consumption -/

/-- A UPAC (unidade de produção para autoconsumo): whether its IU is connected to the RESP and installed power in W. -/
structure Upac where
  iuConnectedToResp : Bool
  installedW : Nat

/-- Source: DL 15/2022 [decreto] art. 95 n.º 1 (vigor 1900-01-01). Metering of the total energy produced is mandatory when the IU is connected to the RESP and installed power exceeds 4 kW. -/
def totalProductionMeteringRequired (u : Upac) : Bool :=
  u.iuConnectedToResp && decide (4000 < u.installedW)

/-- Properties of the production meter: telemetered, and meeting the technical requirements of Portaria 231/2013. -/
structure ProductionMeter where
  telemetered : Bool
  meetsPortaria231 : Bool

/-- Source: DL 15/2022 [decreto] art. 95 n.º 2 (vigor 1900-01-01). Where metering is mandatory (n.º 1) it is done by telemetering meeting Portaria 231/2013. -/
def productionMeteringCompliant (u : Upac) (m : ProductionMeter) : Bool :=
  !totalProductionMeteringRequired u || (m.telemetered && m.meetsPortaria231)

/-- Source: DL 15/2022 [decreto] art. 95 n.º 3 (vigor 1900-01-01). Metering of energy drawn from or injected into storage associated with a UPAC is mandatory when connected to the RESP and forming an electrical installation separate from the UPAC or the IU. -/
def storageMeteringRequired (storageConnectedToResp separateInstallation : Bool) : Bool :=
  storageConnectedToResp && separateInstallation

/-- Source: DL 15/2022 [decreto] art. 95 n.º 4 (vigor 1900-01-01). A UPAC may not share a consumption point with guaranteed-remuneration units unless a meter of injected energy tells their output apart. -/
def sharedConnectionPermitted (sameConsumptionPoint guaranteedRemuneration distinguishingMeter : Bool) : Bool :=
  !(sameConsumptionPoint && guaranteedRemuneration) || distinguishingMeter

/-- Who carries out a task. -/
inductive Party where
  | networkOperator
  | selfConsumer
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 95 n.º 5 (vigor 1900-01-01). With a RESP connection, measuring and reading is done by the network operator (the text says nothing without such a connection). -/
def meterReader (connectedToResp : Bool) : Option Party :=
  if connectedToResp then some .networkOperator else none

/-- The meters mentioned in art. 95. -/
inductive MeterKind where
  | totalProduction
  | storage
  | perIU
  deriving DecidableEq, Repr

/-- The cost items of a meter. -/
inductive CostKind where
  | acquisition
  | installation
  | operation
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 95 n.º 6 (vigor 1900-01-01). Production and storage meters: acquisition, installation and operation costs are borne by the self-consumer; n.º 11: installation of the per-IU meters (n.os 7 and 9) is borne by the network operator (recovered through tariffs); other per-IU costs are not assigned. -/
def costBearer : MeterKind → CostKind → Option Party
  | .totalProduction, _ => some .selfConsumer
  | .storage, _ => some .selfConsumer
  | .perIU, .installation => some .networkOperator
  | .perIU, _ => none

/-- Source: DL 15/2022 [decreto] art. 95 n.º 11 (vigor 1900-01-01). The operator's installation costs of the per-IU meters are recovered through the network-use tariffs (as defined by ERSE). -/
def perIUInstallationRecoveredThroughTariffs : Bool := true

/-- Source: DL 15/2022 [decreto] art. 95 n.º 7 (vigor 1900-01-01). Last day for the operator to install a missing per-IU meter: 4 months from the request, or at most 45 days if urgency is requested and the service price is paid. -/
def installationDeadline (request : Date) (urgentAndPaid : Bool) : Date :=
  if urgentAndPaid then Date.addDays request 45 else addMonths request 4

/-- Source: DL 15/2022 [decreto] art. 95 n.º 7 (vigor 1900-01-01). The operator installs on time if the meter is installed by the deadline. -/
def installationOnTime (request : Date) (urgentAndPaid : Bool) (installed : Date) : Bool :=
  decide (installed ≤ installationDeadline request urgentAndPaid)

/-- Source: DL 15/2022 [decreto] art. 95 n.º 8 (vigor 1900-01-01). Self-consumption balance and network-use invoicing consider the sum of energy consumed from the UPAC, the surplus injected and the RESP consumption (Wh over the ERSE-defined period). -/
def aggregatedEnergy (consumedFromUpac surplusInjected respConsumption : Nat) : Nat :=
  consumedFromUpac + surplusInjected + respConsumption

/-- Source: DL 15/2022 [decreto] art. 95 n.º 9 (vigor 1900-01-01). In an ACC telemetering with a smart meter is mandatory at the UPAC-RESP interconnection point and at each associated IU, unless there is a connection to a smart grid. -/
def accSmartMeteringRequired (connectedToSmartGrid : Bool) : Bool := !connectedToSmartGrid

/-- Source: DL 15/2022 [decreto] art. 95 n.º 10 (vigor 1900-01-01). Energy consumed by clients not adhering to the self-consumption is not counted in the total consumed by the UPAC's self-consumers (list of consumption, adherent flag). -/
def totalConsumedBySelfConsumers (clients : List (Nat × Bool)) : Nat :=
  (clients.filter (·.2)).foldl (fun acc c => acc + c.1) 0

/-- Source: DL 15/2022 [decreto] art. 95 n.º 12 (vigor 1900-01-01). For an ACC, at any installed power, commissioning is conditional on successful communication tests letting the operator remotely read the production load diagram. -/
def accCommissioningAllowed (_u : Upac) (communicationTestsPassed : Bool) : Bool := communicationTestsPassed

theorem metering_threshold_cliff :
    totalProductionMeteringRequired ⟨true, 4000⟩ = false ∧ totalProductionMeteringRequired ⟨true, 4001⟩ = true := by
  decide

theorem unconnected_never_required (p : Nat) : totalProductionMeteringRequired ⟨false, p⟩ = false := by
  simp [totalProductionMeteringRequired]

theorem acc_commissioning_ignores_power (a b : Upac) (t : Bool) :
    accCommissioningAllowed a t = accCommissioningAllowed b t := rfl

/-- A small UPAC (≤ 4 kW) is exempt from production metering under n.º 1 yet, in an ACC, still cannot start without passing the tests. -/
theorem acc_small_upac_still_tested :
    totalProductionMeteringRequired ⟨true, 3000⟩ = false ∧ accCommissioningAllowed ⟨true, 3000⟩ false = false := by
  decide

theorem non_adherent_not_counted (cs : List (Nat × Bool)) (n : Nat) :
    totalConsumedBySelfConsumers ((n, false) :: cs) = totalConsumedBySelfConsumers cs := by
  simp [totalConsumedBySelfConsumers]

theorem perIU_acquisition_unassigned : costBearer .perIU .acquisition = none ∧ costBearer .perIU .operation = none := by
  decide

/-! ## Art. 98 — insurance -/

/-- Source: DL 15/2022 [decreto] art. 98 n.º 1 (vigor 1900-01-01). Holders of titles for the activities of art. 11 n.os 2 to 4 must have civil-liability insurance. -/
def insuranceRequired (activityInArt11n2to4 : Bool) : Bool := activityInArt11n2to4

/-- Source: DL 15/2022 [decreto] art. 98 n.º 2 (vigor 1900-01-01). Proof of the contract: authenticated copy on the platform or insurer's declaration, repeated each year until 31 January; a submission is on time if made on or before 31 January of the year. -/
def annualProofOnTime (year : Nat) (submitted : Date) : Bool :=
  decide (submitted ≤ ⟨year, 1, 31⟩)

/-- Source: DL 15/2022 [decreto] art. 98 n.º 2 (vigor 1900-01-01). The accepted forms of proof. -/
def proofFormValid (authenticatedCopyOnPlatform insurerDeclaration : Bool) : Bool :=
  authenticatedCopyOnPlatform || insurerDeclaration

/-- Source: DL 15/2022 [decreto] art. 98 n.º 3 (vigor 1900-01-01). Effective cover starts on the date of entry into operation fixed in the exploration licence/certificate/prior communication. -/
def coverInForce (entryIntoOperation today : Date) : Bool := decide (entryIntoOperation ≤ today)

/-- Source: DL 15/2022 [decreto] art. 98 n.º 4 (vigor 1900-01-01). Minimum capital in force on a date: the base amount fixed by portaria, raised on 31 March by the previous year's consumer-price index (milli-percent, continente, sem habitação). -/
def minimumCapital (base : Cents) (cpiPreviousYear : Rate) (today : Date) : Cents :=
  if decide (⟨today.y, 3, 31⟩ ≤ today) then base * (100000 + cpiPreviousYear) / 100000 else base

/-- Source: DL 15/2022 [decreto] art. 98 n.º 4 (vigor 1900-01-01). The insured capital is sufficient if it reaches the minimum capital. -/
def capitalSufficient (insured base : Cents) (cpiPreviousYear : Rate) (today : Date) : Bool :=
  decide (minimumCapital base cpiPreviousYear today ≤ insured)

/-- Source: DL 15/2022 [decreto] art. 98 n.º 4 (vigor 1900-01-01). The capital is per annuity, whatever the number of claims or injured persons: the most the insurer owes in an annuity. -/
def annuityPayout (capital : Cents) (claims : List Cents) : Cents :=
  min capital (claims.foldl (· + ·) 0)

/-- Source: DL 15/2022 [decreto] art. 98 n.º 6 (vigor 1900-01-01). Claims-made window: the event happened while the contract was in force and the claim is made within two years after it ended. -/
def claimCovered (start finish eventDate claimDate : Date) : Bool :=
  decide (start ≤ eventDate ∧ eventDate ≤ finish) && withinMonths finish 24 claimDate

/-- Source: DL 15/2022 [decreto] art. 98 n.º 7 (vigor 1900-01-01). A franchise may exist but cannot be set against injured third parties: they are paid the loss up to the capital. -/
def payableToInjured (loss capital : Cents) (_franchise : Cents) : Cents := min loss capital

/-- Source: DL 15/2022 [decreto] art. 98 n.º 8 (vigor 1900-01-01). On termination the insurer must inform the licensing entity within 30 days of the date it took effect, otherwise the termination is not opposable to third parties. -/
def terminationOpposableToThirdParties (effect : Date) (informed : Option Date) : Bool :=
  match informed with
  | some d => withinDays effect 30 d
  | none => false

theorem capital_update_cliff (base cpi : Int) (h : base * cpi ≥ 100000) :
    capitalSufficient base base cpi ⟨2027, 3, 30⟩ = true ∧ capitalSufficient base base cpi ⟨2027, 3, 31⟩ = false := by
  have e : base * (100000 + cpi) = base * 100000 + base * cpi := by rw [Int.mul_add]
  have n30 : ¬ ((⟨2027, 3, 31⟩ : Date) ≤ ⟨2027, 3, 30⟩) := by decide
  have y31 : ((⟨2027, 3, 31⟩ : Date) ≤ ⟨2027, 3, 31⟩) := by decide
  have m30 : minimumCapital base cpi ⟨2027, 3, 30⟩ = base := by
    unfold minimumCapital; simp only [n30, decide_false]; rfl
  have m31 : minimumCapital base cpi ⟨2027, 3, 31⟩ = base * (100000 + cpi) / 100000 := by
    unfold minimumCapital; simp only [y31, decide_true]; rfl
  unfold capitalSufficient
  rw [m30, m31, e]
  constructor
  · simp
  · simp only [decide_eq_false_iff_not]
    generalize base * cpi = k at *
    have : base + 1 ≤ (base * 100000 + k) / 100000 := by
      rw [Int.le_ediv_iff_mul_le (by decide)]
      omega
    exact Int.not_le.mpr (Int.lt_of_lt_of_le (Int.lt_add_one_iff.mpr (Int.le_refl base)) this)

theorem capital_never_decreases (base cpi : Int) (today : Date) (hb : 0 ≤ base) (hc : 0 ≤ cpi) :
    base ≤ minimumCapital base cpi today := by
  unfold minimumCapital
  split
  · have e : base * (100000 + cpi) = base * 100000 + base * cpi := by rw [Int.mul_add]
    have : 0 ≤ base * cpi := Int.mul_nonneg hb hc
    rw [e]
    generalize base * cpi = k at *
    omega
  · exact Int.le_refl _

theorem annuity_payout_le_capital (c : Cents) (cs : List Cents) (_h : 0 ≤ c) : annuityPayout c cs ≤ c := by
  unfold annuityPayout; exact Int.min_le_left _ _

theorem franchise_irrelevant_to_injured (l c f g : Cents) : payableToInjured l c f = payableToInjured l c g := rfl

theorem silent_insurer_loses_opposability (e : Date) : terminationOpposableToThirdParties e none = false := rfl

/-! ## Art. 99 — accidents -/

/-- Source: DL 15/2022 [decreto] art. 99 n.º 1 (vigor 1900-01-01). The holder (self-consumer included) must report every accident to the licensing entity and to the labour-inspection body within three days of its occurrence. -/
def accidentReportOnTime (occurred : Date) (toLicensingEntity toLabourInspection : Date) : Bool :=
  withinDays occurred 3 toLicensingEntity && withinDays occurred 3 toLabourInspection

/-- Who asks for the technical report. -/
inductive ReportRequester where
  | competentAdministrativeAuthorityForInquiry
  | judicialAuthority
  | injuredParty
  | anyoneElse
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 99 n.º 4 (vigor 1900-01-01). The technical report may be made available only to administrative authorities running the inquiry, judicial authorities (when they ask) and injured parties. -/
def technicalReportAccessible : ReportRequester → Bool
  | .anyoneElse => false
  | _ => true

/-- Source: DL 15/2022 [decreto] art. 99 n.º 2 (vigor 1900-01-01). Once an accident is reported, the licensing entity must draw up a technical report (state of the installation and circumstances). -/
def technicalReportDue (accidentReported : Bool) : Bool := accidentReported

/-- Source: DL 15/2022 [decreto] art. 99 n.º 3 (vigor 1900-01-01). An inquiry by other competent authorities must be accompanied by that report. -/
def inquiryProperlyInstructed (technicalReportAttached : Bool) : Bool := technicalReportAttached

theorem report_deadline_cliff :
    accidentReportOnTime ⟨2024, 2, 27⟩ ⟨2024, 3, 1⟩ ⟨2024, 3, 1⟩ = true ∧
    accidentReportOnTime ⟨2024, 2, 27⟩ ⟨2024, 3, 1⟩ ⟨2024, 3, 2⟩ = false := by decide

theorem report_needs_both (o a b : Date) (h : accidentReportOnTime o a b = true) :
    withinDays o 3 a = true ∧ withinDays o 3 b = true := by
  simpa [accidentReportOnTime] using h

/-! ## Art. 101 — emergency -/

/-- Source: DL 15/2022 [decreto] art. 101 n.º 2 (vigor 1900-01-01). The energy minister may take temporary, proportionate safeguard measures on a sudden market crisis or threat to safety of persons, equipment, installations and networks, only when declaring an energy crisis is not justified. -/
def safeguardMeasuresAllowed (suddenCrisisOrThreat energyCrisisJustified proportionate temporary : Bool) : Bool :=
  suddenCrisisOrThreat && !energyCrisisJustified && proportionate && temporary

/-- Source: DL 15/2022 [decreto] art. 101 n.º 4 (vigor 1900-01-01). Reservoir water may be used only for reservoirs of public service whose main aim is generating electricity, after hearing the water authority and the reservoir commission, with authorisation of the environment and energy ministers. -/
def reservoirWaterUseAllowed (mainPurposeElectricity heardWaterAuthority heardReservoirCommission authorisedByBothMinisters : Bool) : Bool :=
  mainPurposeElectricity && heardWaterAuthority && heardReservoirCommission && authorisedByBothMinisters

/-- Source: DL 15/2022 [decreto] art. 101 n.º 5 (vigor 1900-01-01). The SEN must have at least two generating centres connected to the RNT able to start autonomously. -/
def blackStartCapacityAdequate (centresWithAutonomousStart : Nat) : Bool := decide (2 ≤ centresWithAutonomousStart)

/-- Source: DL 15/2022 [decreto] art. 101 n.º 6 (vigor 1900-01-01). When the global manager finds or foresees insufficient black-start service, the energy minister may, after hearing ERSE and DGEG, mandate it to conclude a transitional bilateral contract. -/
def bilateralContractMandateAllowed (insufficientBlackStart heardERSE heardDGEG : Bool) : Bool :=
  insufficientBlackStart && heardERSE && heardDGEG

/-- Who bears a cost. -/
inductive CostSource where
  | financialNeutralityMechanism
  | other
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 101 n.º 6 (vigor 1900-01-01). Costs of that bilateral contract are borne by the financial-neutrality mechanism of the Manual de Procedimentos da Gestão Global do Sistema. -/
def bilateralContractCostSource : CostSource := .financialNeutralityMechanism

/-- Source: DL 15/2022 [decreto] art. 101 n.º 7 (vigor 1900-01-01). The bilateral contract lasts only until the provider chosen by competitive process is operational. -/
def bilateralContractMayContinue (competitiveProviderOperational : Bool) : Bool := !competitiveProviderOperational

/-- Source: DL 15/2022 [decreto] art. 101 n.º 8 (vigor 1900-01-01). After a total blackout, hydro black-start centres may, for one day after it, run at lower levels and release higher downstream flows than the water-authority limits. -/
def hydroDerogationActive (blackout today : Date) : Bool :=
  decide (blackout ≤ today) && withinDays blackout 1 today

/-- Source: DL 15/2022 [decreto] art. 101 n.º 9 (vigor 1900-01-01). Emergency measures must be communicated to the European Commission. -/
def emergencyMeasureCompliant (communicatedToCommission : Bool) : Bool := communicatedToCommission

theorem safeguard_excluded_by_crisis (a c d : Bool) :
    safeguardMeasuresAllowed a true c d = false := by simp [safeguardMeasuresAllowed]

theorem hydro_derogation_two_days :
    hydroDerogationActive ⟨2025, 4, 28⟩ ⟨2025, 4, 28⟩ = true ∧ hydroDerogationActive ⟨2025, 4, 28⟩ ⟨2025, 4, 29⟩ = true ∧
    hydroDerogationActive ⟨2025, 4, 28⟩ ⟨2025, 4, 30⟩ = false := by decide

theorem one_black_start_centre_is_not_enough : blackStartCapacityAdequate 1 = false := rfl

/-! ## Art. 103, 107, 111, 116 — concession terms -/

/-- A term in years is within the legal cap. -/
def termWithinCap (cap years : Nat) : Bool := decide (years ≤ cap)

/-- Source: DL 15/2022 [decreto] art. 103 n.º 1 (vigor 1900-01-01). Global technical management of the SEN is exercised under a concession contract. -/
def globalManagementByConcession (byConcessionContract : Bool) : Bool := byConcessionContract

/-- Source: DL 15/2022 [decreto] art. 103 n.º 2 (vigor 1900-01-01). Global management concession: award follows art. 111; the term, set in the procedure documents, may not exceed 30 years from signing. -/
def globalManagementConcessionValid (followsArt111 : Bool) (termYears : Nat) : Bool :=
  followsArt111 && termWithinCap 30 termYears

/-- Source: DL 15/2022 [decreto] art. 107 n.º 1 (vigor 1900-01-01). Technical management of distribution networks (RND in AT and MT and BT networks) is exercised, separately or jointly, under concession contract. -/
def distributionManagementByConcession (byConcessionContract : Bool) : Bool := byConcessionContract

/-- Source: DL 15/2022 [decreto] art. 107 n.º 2 (vigor 1900-01-01). Distribution technical-management concession: awarded by public tender following art. 111; term in the procedure documents, at most 30 years. -/
def distributionManagementConcessionValid (publicTender followsArt111 : Bool) (termYears : Nat) : Bool :=
  publicTender && followsArt111 && termWithinCap 30 termYears

/-- The two networks of art. 111. -/
inductive Network where
  | rnt
  | rnd
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 111 n.º 3 (vigor 1900-01-01). Maximum term of the concession: 50 years for the RNT, 35 for the RND, from signing. -/
def maxConcessionTerm : Network → Nat
  | .rnt => 50
  | .rnd => 35

/-- Source: DL 15/2022 [decreto] art. 111 n.º 1 (vigor 1900-01-01). The award must be preceded by a public tender or a procedure of the Código dos Contratos Públicos. -/
def concessionAwardProcedureValid (publicTenderOrCCPProcedure : Bool) : Bool := publicTenderOrCCPProcedure

/-- Source: DL 15/2022 [decreto] art. 111 n.º 2 (vigor 1900-01-01). Opening, documents, award, draft contract and signing are the energy minister's. -/
def concessionActsByEnergyMinister (allByEnergyMinister : Bool) : Bool := allByEnergyMinister

/-- Source: DL 15/2022 [decreto] art. 111 n.º 3 (vigor 1900-01-01). The term fixed in the procedure documents must respect the cap of the network. -/
def concessionTermValid (n : Network) (termYears : Nat) : Bool := termWithinCap (maxConcessionTerm n) termYears

/-- Source: DL 15/2022 [decreto] art. 116 n.º 1 (vigor 1900-01-01). BT distribution concession: awarded by the municipality (or association) bodies after public tender. -/
def btConcessionAwardValid (awardedByMunicipalBody publicTender : Bool) : Bool := awardedByMunicipalBody && publicTender

/-- Source: DL 15/2022 [decreto] art. 116 n.º 2 (vigor 1900-01-01). BT concession term set in the procedure documents, at most 20 years from signing. -/
def btConcessionTermValid (termYears : Nat) : Bool := termWithinCap 20 termYears

/-- Reading: art. 107 and art. 111 refer to the same RND concession.  Then a term of 31-35 years is accepted by art. 111 and rejected by art. 107. -/
theorem concession_term_conflict_RND (y : Nat) (h1 : 30 < y) (h2 : y ≤ 35) :
    concessionTermValid .rnd y = true ∧ distributionManagementConcessionValid true true y = false := by
  simp [concessionTermValid, termWithinCap, maxConcessionTerm, distributionManagementConcessionValid]
  omega

theorem rnt_longer_than_rnd : maxConcessionTerm .rnd < maxConcessionTerm .rnt := by decide

theorem bt_shortest : btConcessionTermValid 21 = false ∧ concessionTermValid .rnd 21 = true := by decide

/-! ## Art. 113 — duties of the RNT and RND operators -/

/-- Source: DL 15/2022 [decreto] art. 113 n.º 2 b) (vigor 2026-08-28). The published information on available connection capacity must be updated at least quarterly (interval in months). -/
def capacityInfoUpdateIntervalOk (monthsBetweenUpdates : Nat) : Bool := decide (monthsBetweenUpdates ≤ 3)

/-- Source: DL 15/2022 [decreto] art. 113 n.º 2 c) (vigor 2026-08-28). Users must be told the status of their connection request within three months of submission. -/
def connectionStatusInformedOnTime (request informed : Date) : Bool := withinMonths request 3 informed

/-- Source: DL 15/2022 [decreto] art. 113 n.º 2 d) (vigor 2026-08-28). The status given must be updated at least quarterly until the request is decided (dates of consecutive updates, starting with the first information). -/
def statusUpdatesQuarterly (dates : List Date) : Bool :=
  match dates with
  | a :: b :: rest => withinMonths a 3 b && statusUpdatesQuarterly (b :: rest)
  | _ => true

/-- Source: DL 15/2022 [decreto] art. 113 n.º 4 (vigor 2026-08-28). Distribution operators must let users request a connection and file documents exclusively in digital form. -/
def digitalConnectionRequestOffered (offersDigital : Bool) : Bool := offersDigital

/-- Source: DL 15/2022 [decreto] art. 113 n.º 5 (vigor 2026-08-28). Operators may not abusively use commercially sensitive information obtained from third parties. -/
def sensitiveInfoUseLawful (usedAbusively : Bool) : Bool := !usedAbusively

/-! ## Art. 115 — BT distribution -/

/-- Source: DL 15/2022 [decreto] art. 115 n.º 4 (vigor 2026-08-28). BT concessionaires may not: a) buy electricity for sale; b) own or run storage unless fully integrated network components with a favourable ERSE opinion; c) own or run charging points unless private for own use or approved by ERSE as exceptional. Returns true when the conduct is allowed. -/
def btConcessionaireConductAllowed (buysForResale : Bool) (runsStorage storageFullyIntegratedWithErseOpinion : Bool)
    (runsChargingPoints chargingPrivateOwnUseOrErseApproved : Bool) : Bool :=
  !buysForResale && (!runsStorage || storageFullyIntegratedWithErseOpinion) &&
  (!runsChargingPoints || chargingPrivateOwnUseOrErseApproved)

/-- The provisions of art. 113 applied to BT operators by art. 115 n.º 5. -/
inductive Art113Item where
  | n1c
  | n2
  | n3
  | n4
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 115 n.os 5 and 6 (vigor 2026-08-28). Art. 113 n.º 1 c) and n.os 2 to 4 apply to BT operators (n.º 5); operators with fewer than 100 000 clients are exempt from n.º 1 c), n.º 2 and n.º 3 (n.º 6). -/
def appliesToBTOperator (item : Art113Item) (clients : Nat) : Bool :=
  match item with
  | .n4 => true
  | _ => decide (100000 ≤ clients)

/-- Source: DL 15/2022 [decreto] art. 115 n.º 1 (vigor 2026-08-28). BT distribution is by direct exploitation or under concession, as a public service, and its activities and installations are of public utility. -/
def btDistributionRegimeValid (directOrConcession : Bool) : Bool := directOrConcession

/-- Source: DL 15/2022 [decreto] art. 115 n.º 2 (vigor 2026-08-28). BT concession activities are exclusive but do not impede third-party network access. -/
def btExclusivityRespectsAccess (blocksThirdPartyAccess : Bool) : Bool := !blocksThirdPartyAccess

theorem small_btn_only_digital_duty (c : Nat) (h : c < 100000) :
    appliesToBTOperator .n1c c = false ∧ appliesToBTOperator .n2 c = false ∧ appliesToBTOperator .n3 c = false ∧
    appliesToBTOperator .n4 c = true := by
  simp [appliesToBTOperator]; omega

theorem exemption_cliff : appliesToBTOperator .n2 99999 = false ∧ appliesToBTOperator .n2 100000 = true := by decide

/-! ## Art. 122 — RDF revocation -/

/-- Source: DL 15/2022 [decreto] art. 122 n.º 1 (vigor 1900-01-01). After revocation of the RDF title, the interconnected operator runs it for at most two years. -/
def transitionalManagementEnd (revocation : Date) : Date := addMonths revocation 24

/-- Source: DL 15/2022 [decreto] art. 122 n.º 2 (vigor 1900-01-01). If the transitional period ends without a new RDF operator acquiring it, the RDF becomes part of the distribution concession it is interconnected with. -/
def rdfIntegratedInConcession (revocation today : Date) (acquiredByNewOperator : Bool) : Bool :=
  !acquiredByNewOperator && decide (transitionalManagementEnd revocation < today)

/-- Source: DL 15/2022 [decreto] art. 122 n.º 3 (vigor 1900-01-01). RDF operators must keep the network cadastre and use meters and materials compatible with the interconnected distribution operator. -/
def rdfTransitionDutiesMet (cadastre compatibleMeters compatibleMaterials : Bool) : Bool :=
  cadastre && compatibleMeters && compatibleMaterials

theorem acquisition_blocks_integration (r t : Date) : rdfIntegratedInConcession r t true = false := by
  simp [rdfIntegratedInConcession]

/-! ## Art. 124 — RNT planning -/

/-- The measures of art. 124 n.º 3. -/
inductive OtiMeasure where
  | setDeadline
  | competitiveProcedure
  | capitalIncrease
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 124 n.º 3 (vigor 2026-08-28). ERSE may adopt one of the measures a)-c) when an independent transmission operator, in the literal wording "por razões imperiosas e alheias à sua vontade", does not carry out within the next three years investments foreseen in the ten-year plan, if still pertinent. -/
def ersePowerLiteral (isOti stillPertinent overridingReasonsBeyondControl : Bool) (yearsSinceDue : Nat) : Bool :=
  isOti && stillPertinent && overridingReasonsBeyondControl && decide (3 ≤ yearsSinceDue)

/-- Source: DL 15/2022 [decreto] art. 124 n.º 3 (vigor 2026-08-28). The contrary reading: ERSE may act unless the failure is due to overriding reasons beyond the OTI's control. -/
def ersePowerContrary (isOti stillPertinent overridingReasonsBeyondControl : Bool) (yearsSinceDue : Nat) : Bool :=
  isOti && stillPertinent && !overridingReasonsBeyondControl && decide (3 ≤ yearsSinceDue)

/-- Source: DL 15/2022 [decreto] art. 124 n.º 4 (vigor 2026-08-28). In the case of the competitive procedure (n.º 3 b)) ERSE may determine third-party financing, third-party construction, constitution of the new assets by the OTI itself or their operation by the OTI itself. -/
def ersePowerOptionsAvailable : OtiMeasure → List String
  | .competitiveProcedure => ["third-party financing", "third-party construction", "constitution by the OTI", "operation by the OTI"]
  | _ => []

/-- Source: DL 15/2022 [decreto] art. 124 n.º 5 (vigor 2026-08-28). The PDIRT territorial model demarcates polygons around injection points with injection capacity of 10 MW or more that may enter future competitive procedures. -/
def pdirtPolygonRequired (injectionCapacityW : Nat) (mayEnterCompetitiveProcedures : Bool) : Bool :=
  decide (10000000 ≤ injectionCapacityW) && mayEnterCompetitiveProcedures

/-- Source: DL 15/2022 [decreto] art. 124 n.º 2 (vigor 2026-08-28). The PDIRT is a ten-year plan and a sectoral programme (art. 124 n.º 5 a): ten-year horizon, with the investments decided for the next three years identified). -/
def pdirtHorizonYears : Nat := 10

theorem erse_readings_disjoint (o p : Bool) (y : Nat) :
    ¬ (ersePowerLiteral o p true y = true ∧ ersePowerContrary o p true y = true) := by
  simp [ersePowerLiteral, ersePowerContrary]

/-- The two readings differ on every case where the OTI is in a position to act: if the failure is not due to reasons
beyond its control, the literal reading gives ERSE no power. -/
theorem literal_reading_no_power_when_oti_at_fault (y : Nat) :
    ersePowerLiteral true true false y = false ∧ ersePowerContrary true true false 3 = true := by
  simp [ersePowerLiteral, ersePowerContrary]

theorem polygon_threshold : pdirtPolygonRequired 9999999 true = false ∧ pdirtPolygonRequired 10000000 true = true := by decide

/-! ## Art. 128 — RND planning -/

/-- Source: DL 15/2022 [decreto] art. 128 n.º 4 (vigor 1900-01-01). Fixed-asset investments not approved in the PDIRD do not count for tariffs, except those linked to proven urgency and adequate maintenance, modernisation and replacement of infrastructure. -/
def investmentCountsForTariffs (approvedInPDIRD provenUrgencyAndMaintenance : Bool) : Bool :=
  approvedInPDIRD || provenUrgencyAndMaintenance

/-- Source: DL 15/2022 [decreto] art. 128 n.º 3 (vigor 1900-01-01). The PDIRD is a five-year plan; n.º 5: it contains the elements of art. 124 n.º 7 with a five-year reference. -/
def pdirdHorizonYears : Nat := 5

/-- Source: DL 15/2022 [decreto] art. 128 n.º 7 (vigor 1900-01-01). The PDIRD must be compatible with the PDIRT. -/
def pdirdCompatible (compatibleWithPDIRT : Bool) : Bool := compatibleWithPDIRT

theorem pdird_shorter_than_pdirt : pdirdHorizonYears < pdirtHorizonYears := by decide

theorem unapproved_non_urgent_not_counted : investmentCountsForTariffs false false = false := rfl

/-! ## Art. 129 — PDIRD procedure -/

/-- Source: DL 15/2022 [decreto] art. 129 n.º 2 (vigor 1900-01-01). DGEG starts the consultations within two days of receiving the PDIRD proposal. -/
def dgegConsultationOnTime (received consulted : Date) : Bool := withinDays received 2 consulted

/-- Source: DL 15/2022 [decreto] art. 129 n.º 3 (vigor 1900-01-01). Within two days after the end of the pronouncement period DGEG sends the opinions received to the RND operator. -/
def dgegForwardsOpinionsOnTime (pronouncementEnd forwarded : Date) : Bool := withinDays pronouncementEnd 2 forwarded

/-- Source: DL 15/2022 [decreto] art. 129 n.º 4 (vigor 1900-01-01). ERSE has 22 days from receipt to publish the notice of the 30-day public consultation, which starts at least five days after the notice. -/
def erseNoticeOnTime (received notice : Date) : Bool := withinDays received 22 notice

/-- Source: DL 15/2022 [decreto] art. 129 n.º 4 (vigor 1900-01-01). The consultation starts at least five days after the notice. -/
def consultationStartOk (notice start : Date) : Bool := decide (notice.toDays + 5 ≤ start.toDays)

/-- Source: DL 15/2022 [decreto] art. 129 n.º 4 (vigor 1900-01-01). The public consultation lasts 30 days: last day is start + 29. -/
def consultationLastDay (start : Date) : Date := Date.addDays start 29

/-- Source: DL 15/2022 [decreto] art. 129 n.º 5 (vigor 1900-01-01). ERSE has 22 days after the end of the consultation to produce the report and pass it on with the contributions. -/
def erseReportOnTime (consultationLast report : Date) : Bool := withinDays consultationLast 22 report

/-- Source: DL 15/2022 [decreto] art. 129 n.º 7 (vigor 1900-01-01). The 30 days for DGEG, ERSE and the RNT operator to give and exchange opinions start the day after the report is sent. -/
def opinionOnTime (reportSent opinion : Date) : Bool := withinDays reportSent 30 opinion

/-- Source: DL 15/2022 [decreto] art. 129 n.º 11 (vigor 1900-01-01). The RND operator has 60 days from the receipt of the opinions (the latest of the three) to send the final proposal to DGEG. -/
def finalProposalOnTime (dgegOpinion erseOpinion rntOpinion submitted : Date) : Bool :=
  withinDays (latestDate dgegOpinion (latestDate erseOpinion rntOpinion)) 60 submitted

/-- Source: DL 15/2022 [decreto] art. 129 n.º 12 (vigor 1900-01-01). Within 15 days of receiving the final proposal DGEG sends it to the energy minister. -/
def dgegSendsFinalOnTime (received sent : Date) : Bool := withinDays received 15 sent

/-- Source: DL 15/2022 [decreto] art. 129 n.º 13 (vigor 1900-01-01). The minister submits the proposal to the Assembleia da República within 15 days of receiving it. -/
def ministerSubmitsToParliamentOnTime (received submitted : Date) : Bool := withinDays received 15 submitted

/-- Authors of opinions. -/
inductive OpinionAuthor where
  | dgeg
  | erse
  deriving DecidableEq, Repr

/-- Subjects an opinion may cover. -/
inductive OpinionTopic where
  | supplySecurityInvestmentNeeds
  | energyPolicyTargets
  | reliabilityForPersonsAndGoods
  | coverageOfInvestmentNeeds
  | competition
  | compatibilityWithPDIRT
  | other
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 129 n.os 8 to 10 (vigor 1900-01-01). DGEG's opinion is limited to supply-security investment needs, energy-policy targets and reliability for persons and goods; ERSE's to coverage of investment needs, competition and compatibility with the PDIRT. -/
def opinionTopicAllowed : OpinionAuthor → OpinionTopic → Bool
  | .dgeg, .supplySecurityInvestmentNeeds => true
  | .dgeg, .energyPolicyTargets => true
  | .dgeg, .reliabilityForPersonsAndGoods => true
  | .erse, .coverageOfInvestmentNeeds => true
  | .erse, .competition => true
  | .erse, .compatibilityWithPDIRT => true
  | _, _ => false

/-- Subjects of ERSE's binding opinion on execution of RND projects. -/
inductive BindingTopic where
  | scheduling
  | budgeting
  | execution
  | strategicDevelopment
  | supplySecurity
  | gridReliabilityForPersonsAndGoods
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 129 n.º 15 (vigor 1900-01-01). ERSE's binding opinion covers scheduling, budgeting and execution of PDIRD projects, never strategic development, supply security or reliability for persons and goods. -/
def bindingOpinionMayCover : BindingTopic → Bool
  | .scheduling | .budgeting | .execution => true
  | _ => false

/-- Source: DL 15/2022 [decreto] art. 129 n.º 14 (vigor 1900-01-01). The PDIRD is approved by resolution of the Council of Ministers. -/
def pdirdApprovalFormValid (byCouncilOfMinistersResolution : Bool) : Bool := byCouncilOfMinistersResolution

/-- From the last day of the public consultation to the submission to Parliament, if every deadline of art. 129 n.os 5, 7, 11, 12, 13 is
met, no more than 22 + 30 + 60 + 15 + 15 = 142 days pass. -/
theorem pdird_schedule_bound (consLast report dg er rn fin fwd par : Date)
    (h5 : erseReportOnTime consLast report = true) (h7a : opinionOnTime report dg = true)
    (h7b : opinionOnTime report er = true) (h7c : opinionOnTime report rn = true)
    (h11 : finalProposalOnTime dg er rn fin = true) (h12 : dgegSendsFinalOnTime fin fwd = true)
    (h13 : ministerSubmitsToParliamentOnTime fwd par = true) :
    par.toDays ≤ consLast.toDays + 142 := by
  simp only [erseReportOnTime, opinionOnTime, finalProposalOnTime, dgegSendsFinalOnTime,
    ministerSubmitsToParliamentOnTime, withinDays, latestDate, decide_eq_true_eq] at *
  split at h11 <;> (try split at h11) <;> omega

theorem opinions_are_disjoint_topics (t : OpinionTopic) :
    ¬ (opinionTopicAllowed .dgeg t = true ∧ opinionTopicAllowed .erse t = true) := by
  cases t <;> simp [opinionTopicAllowed]

theorem binding_opinion_not_strategic :
    bindingOpinionMayCover .strategicDevelopment = false ∧ bindingOpinionMayCover .supplySecurity = false := by decide

/-! ## Art. 135 — registration of commercialisation -/

/-- Source: DL 15/2022 [decreto] art. 135 n.º 2 (vigor 1900-01-01). DGEG may, once and within 10 days of receipt, ask for additional elements, giving at most 20 days. -/
def additionalElementsRequestValid (received asked : Date) (daysGiven : Nat) (alreadyAsked : Bool) : Bool :=
  !alreadyAsked && withinDays received 10 asked && decide (daysGiven ≤ 20)

/-- Source: DL 15/2022 [decreto] art. 135 n.º 2 (vigor 1900-01-01). The procedure is archived when the requested elements are not provided within the period given. -/
def procedureArchived (asked : Date) (daysGiven : Nat) (provided : Option Date) (today : Date) : Bool :=
  decide (asked.toDays + daysGiven < today.toDays) &&
  (match provided with
   | some d => !withinDays asked daysGiven d
   | none => true)

/-- Source: DL 15/2022 [decreto] art. 135 n.º 3 (vigor 1900-01-01). Last day for DGEG's decision: 30 days from the request or from delivery of the additional elements. -/
def decisionDeadline (request : Date) (additionalDelivered : Option Date) : Nat :=
  (additionalDelivered.getD request).toDays + 30

/-- Source: DL 15/2022 [decreto] art. 135 n.º 4 (vigor 1900-01-01). Tacit approval: DGEG has not pronounced by the end of that period. -/
def tacitlyApproved (request : Date) (additionalDelivered : Option Date) (decided : Bool) (today : Date) : Bool :=
  !decided && decide (decisionDeadline request additionalDelivered < today.toDays)

/-- Source: DL 15/2022 [decreto] art. 135 n.º 5 (vigor 1900-01-01). A refusal must be preceded by a prior hearing of the applicant. -/
def refusalLawful (hearingHeld : Bool) : Bool := hearingHeld

/-- Source: DL 15/2022 [decreto] art. 135 n.º 1 (vigor 1900-01-01). The application is addressed to DGEG, filed in the electronic single desk and instructed with the elements of annex V. -/
def applicationAdmissible (toDGEG throughSingleDesk annexVComplete : Bool) : Bool := toDGEG && throughSingleDesk && annexVComplete

/-- Source: DL 15/2022 [decreto] art. 135 n.º 6 (vigor 1900-01-01). DGEG publishes the updated list of registered suppliers with identification and registration date. -/
def supplierListCompliant (identification registrationDate : Bool) : Bool := identification && registrationDate

/-- With a request for additional elements made on time and answered within the period, the decision falls due at most 10 + 20 + 30 = 60 days after the request. -/
theorem decision_latest_after_extra (req asked delivered : Date) (n : Nat)
    (hAsk : additionalElementsRequestValid req asked n false = true) (hDel : withinDays asked n delivered = true) :
    decisionDeadline req (some delivered) ≤ req.toDays + 60 := by
  simp only [additionalElementsRequestValid, withinDays, decisionDeadline, Option.getD, Bool.not_false, Bool.true_and,
    Bool.and_eq_true, decide_eq_true_eq] at *
  omega

theorem silent_after_deadline_is_approval (r : Date) (t : Date) (h : r.toDays + 30 < t.toDays) :
    tacitlyApproved r none false t = true := by
  simp [tacitlyApproved, decisionDeadline, h]

/-- A late submission of the additional elements does not save the procedure from archiving. -/
theorem late_elements_do_not_prevent_archiving (asked : Date) (n : Nat) (d today : Date)
    (hl : asked.toDays + n < d.toDays) (ht : d.toDays ≤ today.toDays) :
    procedureArchived asked n (some d) today = true := by
  simp [procedureArchived, withinDays]
  omega
/-! ## Art. 136 — rights and duties of suppliers -/

/-- Source: DL 15/2022 [decreto] art. 136 n.º 2 b) (vigor 2026-08-28). A supplier may aggregate and represent in the markets producers not covered by guaranteed-remuneration or other subsidised regimes, as well as demand or storage. -/
def mayAggregateProducer (underGuaranteedOrSubsidisedRegime : Bool) : Bool := !underGuaranteedOrSubsidisedRegime

/-- Source: DL 15/2022 [decreto] art. 136 n.º 3 b) (vigor 2026-08-28). The activity must start within one year of registration. -/
def activityStartedOnTime (registration start : Date) : Bool := withinMonths registration 12 start

/-- Source: DL 15/2022 [decreto] art. 136 n.º 3 c) (vigor 2026-08-28). An interruption of the activity may not exceed one year, must be notified to DGEG and backed by proof from the global manager of the SEN. -/
def interruptionValid (interruptionStart interruptionEnd : Date) (informedDGEG proofFromGlobalManager : Bool) : Bool :=
  withinMonths interruptionStart 12 interruptionEnd && informedDGEG && proofFromGlobalManager

/-- Source: DL 15/2022 [decreto] art. 136 n.º 3 g) (vigor 2026-08-28). The supplier must offer the invoicing option of art. 36 n.º 11 CIVA to holders of generation or storage of up to 1 MW from whom it buys energy. -/
def invoicingOptionMustBeOffered (installedW : Nat) (buysEnergyFromHolder : Bool) : Bool :=
  buysEnergyFromHolder && decide (installedW ≤ 1000000)

/-- Source: DL 15/2022 [decreto] art. 136 n.º 3 j) (vigor 2026-08-28). Updated information on technical and economic capacity and suitability must be sent every two years through the single desk. -/
def capacityInfoOnTime (previousSubmission nextSubmission : Date) : Bool := withinMonths previousSubmission 24 nextSubmission

/-- Source: DL 15/2022 [decreto] art. 136 n.º 3 m) (vigor 2026-08-28). A supplier with more than 200 000 clients must offer dynamic-price contracts for installations with a smart meter, informing of advantages, risks and costs and obtaining prior consent. -/
def dynamicPriceContractMustBeOffered (clients : Nat) (installationHasSmartMeter : Bool) : Bool :=
  decide (200000 < clients) && installationHasSmartMeter

/-- Source: DL 15/2022 [decreto] art. 136 n.º 3 m) (vigor 2026-08-28). Switching a client to a dynamic-price contract requires information and the client's prior consent. -/
def switchToDynamicPriceLawful (informedOfAdvantagesRisksCosts priorConsent : Bool) : Bool :=
  informedOfAdvantagesRisksCosts && priorConsent

/-- Source: DL 15/2022 [decreto] art. 136 n.º 3 y) (vigor 2026-08-28). Records of relevant transactions with wholesale clients, network operators and the global manager must be kept for five years. -/
def recordMustBeKept (transaction today : Date) : Bool := withinMonths transaction 60 today

/-- Source: DL 15/2022 [decreto] art. 136 n.º 3 cc) (vigor 2026-08-28). A supplier with more than 200 000 clients must offer fixed-term, fixed-price contracts of at least one year, with no unilateral change of terms and no early termination by the supplier during the term. -/
def fixedPriceOfferMustExist (clients : Nat) : Bool := decide (200000 < clients)

/-- Source: DL 15/2022 [decreto] art. 136 n.º 3 cc) (vigor 2026-08-28). A fixed-price contract complies if it lasts at least 12 months and is not unilaterally changed or terminated early. -/
def fixedPriceContractCompliant (durationMonths : Nat) (unilateralChange earlyTermination : Bool) : Bool :=
  decide (12 ≤ durationMonths) && !unilateralChange && !earlyTermination

theorem dynamic_implies_fixed_offer (c : Nat) (m : Bool) :
    dynamicPriceContractMustBeOffered c m = true → fixedPriceOfferMustExist c = true := by
  simp [dynamicPriceContractMustBeOffered, fixedPriceOfferMustExist]
  intro h _; exact h

theorem threshold_200000 : fixedPriceOfferMustExist 200000 = false ∧ fixedPriceOfferMustExist 200001 = true := by decide

theorem invoicing_threshold : invoicingOptionMustBeOffered 1000000 true = true ∧ invoicingOptionMustBeOffered 1000001 true = false := by
  decide

/-! ## Art. 137 — suspension, extinction, renunciation -/

/-- Source: DL 15/2022 [decreto] art. 137 n.º 2 (vigor 1900-01-01). Suspension needs the holder's request and DGEG's authorisation, following art. 135. -/
def suspensionValid (requestedByHolder authorisedByDGEG : Bool) : Bool := requestedByHolder && authorisedByDGEG

/-- Source: DL 15/2022 [decreto] art. 137 n.º 4 (vigor 1900-01-01). Lapse (caducidade): death, dissolution, cessation of activity or approval of liquidation in insolvency/recovery. -/
def registrationLapses (death dissolution cessation liquidationApproved : Bool) : Bool :=
  death || dissolution || cessation || liquidationApproved

/-- Source: DL 15/2022 [decreto] art. 137 n.º 5 (vigor 1900-01-01). DGEG may revoke, after prior hearing, for false data, loss of technical/economic capacity and suitability, or breach of duties. -/
def revocationForCauseAllowed (hearingHeld falseData lostCapacity breachedDuties : Bool) : Bool :=
  hearingHeld && (falseData || lostCapacity || breachedDuties)

/-- Source: DL 15/2022 [decreto] art. 137 n.º 6 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Revocation on renunciation: declaration through the single desk
at least four months before the intended effect date. -/
def renunciationValid (declaration effectDate : Date) (throughSingleDesk : Bool) : Bool :=
  throughSingleDesk && decide (declaration ≤ mesesAntes effectDate 4)

/-- Source: DL 15/2022 [decreto] art. 137 n.º 7 (vigor 1900-01-01). The registration is personal and non-transferable except in corporate restructuring. -/
def registrationTransferable (corporateRestructuring : Bool) : Bool := corporateRestructuring

/-- Source: DL 15/2022 [decreto] art. 137 n.º 8 (vigor 1900-01-01). Revocation for loss of capacity or suitability bars the holder, its directors or managers, and entities it holds or is in domination or group relation with, for five years. -/
def inhibitionEnd (revocation : Date) : Date := addMonths revocation 60

/-- Source: DL 15/2022 [decreto] art. 137 n.º 8 (vigor 1900-01-01). Whether someone is barred on a given day: the revocation was for loss of capacity/suitability and the day is within five years. -/
def isInhibited (revokedForLostCapacity : Bool) (revocation today : Date) : Bool :=
  revokedForLostCapacity && decide (revocation ≤ today) && decide (today ≤ inhibitionEnd revocation)

/-- Source: DL 15/2022 [decreto] art. 137 n.º 1 (vigor 1900-01-01). The registration has no term; only suspension or extinction ends it. -/
def registrationExpiresByTime : Bool := false

theorem renunciation_exact_four_months :
    renunciationValid ⟨2025, 1, 31⟩ ⟨2025, 5, 31⟩ true = true ∧ renunciationValid ⟨2025, 1, 31⟩ ⟨2025, 5, 30⟩ true = false := by
  decide

/-- Counted back, the last day for an effect on 28 February is 28 October, not the 31st; for an
effect on 30 June it is 28 February, the end of a shorter month. -/
theorem renunciation_clamped_to_month_end :
    renunciationValid ⟨2025, 10, 28⟩ ⟨2026, 2, 28⟩ true = true ∧
    renunciationValid ⟨2025, 10, 31⟩ ⟨2026, 2, 28⟩ true = false ∧
    renunciationValid ⟨2026, 2, 28⟩ ⟨2026, 6, 30⟩ true = true ∧
    renunciationValid ⟨2026, 3, 1⟩ ⟨2026, 6, 30⟩ true = false := by decide

theorem other_revocations_do_not_bar (r t : Date) : isInhibited false r t = false := by
  simp [isInhibited]

/-! ## Art. 138 to 140 — supplier of last resort (CUR) -/

/-- Facts about a client for the scope of the CUR service. -/
structure CurClient where
  btNormal : Bool
  contractedVA : Nat
  economicallyVulnerable : Bool
  wantsCur : Bool
  marketSupplierCeasedOrBarred : Bool
  noMarketOfferWhereLocated : Bool
  inMainlandPortugal : Bool

/-- Source: DL 15/2022 [decreto] art. 138 n.º 1 (vigor 2026-08-28). Universal service for clients supplied at normal low voltage with contracted power up to 41,4 kVA while transitional tariffs apply; afterwards only economically vulnerable clients who want it. -/
def curScopeN1 (c : CurClient) (transitionalTariffsApplied : Bool) : Bool :=
  c.btNormal && decide (c.contractedVA ≤ 41400) &&
  (if transitionalTariffsApplied then true else c.economicallyVulnerable && c.wantsCur)

/-- Source: DL 15/2022 [decreto] art. 138 n.º 2 (vigor 1900-01-01). The service also covers clients whose market supplier ceased or was barred, and places with no market supplier offer. -/
def curScopeN2 (c : CurClient) : Bool := c.marketSupplierCeasedOrBarred || c.noMarketOfferWhereLocated

/-- Source: DL 15/2022 [decreto] art. 138 n.º 3 (vigor 2026-08-28). The last-resort service covers mainland Portugal. -/
def curServes (c : CurClient) (transitionalTariffsApplied : Bool) : Bool :=
  c.inMainlandPortugal && (curScopeN1 c transitionalTariffsApplied || curScopeN2 c)

/-- Source: DL 15/2022 [decreto] art. 139 n.º 1 (vigor 1900-01-01). A new CUR licence is granted by competitive procedure. -/
def curLicenceAwardValid (competitiveProcedure openedByMinisterDespacho : Bool) : Bool :=
  competitiveProcedure && openedByMinisterDespacho

/-- Source: DL 15/2022 [decreto] art. 139 n.º 3 (vigor 1900-01-01). The CUR licence term is set in the procedure documents, at most 20 years from issue. -/
def curLicenceTermValid (termYears : Nat) : Bool := termWithinCap 20 termYears

/-- Source: DL 15/2022 [decreto] art. 139 n.º 3 (vigor 1900-01-01). End date of a licence of a given length. -/
def curLicenceEnd (issue : Date) (termYears : Nat) : Date := addMonths issue (12 * termYears)

/-- The tariff regimes of art. 140 n.º 4. -/
inductive CurTariff where
  | regulated
  | transitional
  | referenceTariff
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 140 n.º 4 (vigor 1900-01-01). In the no-offer and supplier-ceased situations the CUR applies regulated or transitional tariffs while in force, afterwards the reference tariff for sale to final clients. -/
def curTariff (regulatedInForce transitionalInForce : Bool) : CurTariff :=
  if regulatedInForce then .regulated else if transitionalInForce then .transitional else .referenceTariff

/-- The two situations of art. 140 n.º 5. -/
inductive CurSituation where
  | noMarketOffer
  | supplierCeased
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 140 n.º 5 (vigor 1900-01-01). The CUR remains responsible for six months after notification, or in the no-offer case until the absence ceases; after that (n.º 7) ERSE rules apply if no new contract exists. -/
def curResponsibilityOngoing (s : CurSituation) (notified today : Date) (absenceOfOfferCeased : Bool) : Bool :=
  match s with
  | .supplierCeased => decide (notified ≤ today) && decide (today ≤ addMonths notified 6)
  | .noMarketOffer => !absenceOfOfferCeased

/-- Source: DL 15/2022 [decreto] art. 140 n.º 6 (vigor 1900-01-01). The notification must clearly contain the supply terms, the statement of rights, and the duty to contract with a supplier by the end of the period. -/
def notificationComplete (terms rights dutyToContract : Bool) : Bool := terms && rights && dutyToContract

/-- Source: DL 15/2022 [decreto] art. 140 n.º 8 (vigor 1900-01-01). Independence: managers may not sit on bodies or take part in structures of companies with other SEN activities, and each CUR has a published code of conduct. -/
def curIndependent (managersInOtherSenActivities : Bool) (publishedCodeOfConduct : Bool) : Bool :=
  !managersInOtherSenActivities && publishedCodeOfConduct

/-- Source: DL 15/2022 [decreto] art. 140 n.º 9 (vigor 1900-01-01). Supply may be interrupted, outside fortuitous cases or force majeure, only for public interest, service or safety, or for a fact attributable to the client or third parties. -/
def interruptionAllowed (fortuitousOrForceMajeure publicInterestServiceOrSafety clientOrThirdPartyFault : Bool) : Bool :=
  !fortuitousOrForceMajeure && (publicInterestServiceOrSafety || clientOrThirdPartyFault)

/-- Source: DL 15/2022 [decreto] art. 140 n.º 2 (vigor 1900-01-01). The CUR remuneration under the Tariff Regulation must be such as to ensure the activity's economic and financial balance under efficient management. -/
def curRemunerationAdequate (revenue efficientCost : Cents) : Bool := decide (efficientCost ≤ revenue)

theorem cur_power_cliff (c : CurClient) (h1 : c.btNormal = true) (h2 : c.contractedVA = 41400) (h3 : c.inMainlandPortugal = true) :
    curServes c true = true := by
  simp [curServes, curScopeN1, h1, h2, h3]

theorem cur_n1_excludes_big (c : CurClient) (t : Bool) (h : 41400 < c.contractedVA) : curScopeN1 c t = false := by
  simp [curScopeN1]
  intro _; omega

theorem cur_after_tariffs_needs_vulnerable_and_wish (c : CurClient) (h : (c.economicallyVulnerable && c.wantsCur) = false) :
    curScopeN1 c false = false := by
  simp [curScopeN1, h]

theorem cur_supplier_ceased_overrides_power (c : CurClient) (h1 : c.marketSupplierCeasedOrBarred = true) (h3 : c.inMainlandPortugal = true) (t : Bool) :
    curServes c t = true := by
  simp [curServes, curScopeN2, h1, h3]

theorem cur_never_outside_mainland (c : CurClient) (h : c.inMainlandPortugal = false) (t : Bool) : curServes c t = false := by
  simp [curServes, h]

theorem cur_licence_cap : curLicenceTermValid 20 = true ∧ curLicenceTermValid 21 = false := by decide

theorem cur_after_six_months_ends : curResponsibilityOngoing .supplierCeased ⟨2025, 1, 31⟩ ⟨2025, 7, 31⟩ true = true ∧
    curResponsibilityOngoing .supplierCeased ⟨2025, 1, 31⟩ ⟨2025, 8, 1⟩ true = false := by decide

end Law.Acts.DL_15_2022.P003
