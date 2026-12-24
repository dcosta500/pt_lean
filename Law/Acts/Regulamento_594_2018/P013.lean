import Law.Common
import Law.Prazos.Counting

/-!
# Regulamento 594/2018 (ERSAR — relations in the water and waste services), batch 013

## Articles formalized (all [corpo])
* art. 21 (interruption of the bulk ("alta") services: grounds, 4-day notice to the retail operator, 4-hour
  information on unplanned interruptions, alternative water after 24 h, waste re-routing, no interruption for
  non-payment by the retail operator),
* art. 22 (written supply contracts; one month's notice of contract changes),
* art. 28 (metering: readings at most two months apart, estimation, septic-tank volumes, monthly billed volume),
* art. 32 (invoicing: monthly unless agreed, sanitation volume capped by treated volume, 60-day payment term
  unless agreed, late-payment interest),
* art. 37 (availability of the service: 20 m for water and sanitation, < 100 m (rural: up to 200 m) for waste;
  availability as condition of the availability tariff),
* art. 41 (compulsory connection; notification period ≥ 30 days; 30 days to stop private captations / own
  treatment systems),
* art. 43 (service connections: > 20 m viability assessment, owner execution, tarifa de ramal cases),
* art. 46 (inspection: 8 days' notice, 2-hour window, warning of interruption),
* art. 48 (private fire networks: no tariff, 48 h notice after a fire, otherwise non-domestic tariff),
* art. 51 (septic tanks: cleaning within 10 days, at once on health/safety grounds; discharge ban),
* art. 53 (operational interruption of water: grounds, 48 h notice, > 4 h public information, > 24 h
  alternative water),
* art. 54 (interruption of water for user's fault: grounds and per-ground notice periods, next-day rule),
* art. 55 / art. 58 (restoration within 24 h of regularisation unless justified technical works),
* art. 56 (operational interruption of wastewater collection: grounds, 48 h notice),
* art. 57 (interruption of wastewater collection for user's fault: grounds and notice periods, subsidiarity),
* art. 59 (exclusion of liability),
* art. 64 (deposition rules for urban waste; selective containers compulsory within 200 m),
* art. 67 (dedicated collection within 5 working days),
* art. 71 (user contracts: information, single contract, 30-day periods),
* art. 73 (change of agreed domicile effective 15 days after communication),
* art. 74 (start of supply within 5 working days; start of effects of autonomous contracts),
* art. 75 (suspension: request 10 working days ahead; resumption within 5 working days),
* art. 76 (caução: when it may be required and its value).

Nothing triaged.

## Modelling choices and readings
* Periods in hours are counted on an hour timeline (`Nat`), periods in days on day numbers (`Date.toDays`
  style `Nat`), "dias úteis" with `Law.Prazos.addC` over the business days of a calendar `Cal` (parameter,
  so municipal holidays can be supplied). Periods in months use `Law.Prazos.addMonths` (same day, or last day
  of the month).
* "antecedência mínima de N dias/horas" is read as: event time ≥ notice time + N. "no prazo máximo de N" as:
  act time ≤ trigger + N. The notice in "dias úteis" of art. 75 n.º 1 is counted back from the
  suspension: there are at least ten from the day of the request, which counts, to the eve.
* Judgment-laden conditions ("sempre que os trabalhos justifiquem", "justificadamente", "prazo razoável",
  "condições de saúde pública") are `Bool` inputs.
* art. 37 n.º 2–3 use "igual ou inferior a 20 metros" (inclusive) while n.º 4 uses "inferior a 100 metros"
  (strict); kept as written (`water_20_inclusive_waste_100_strict`). n.º 5 "aumentado até 200 metros": the
  limit chosen by the regulation of service is a parameter, capped at 200 m.
* art. 43 n.º 7 "designadamente": the three listed cases are sufficient, not exhaustive, so the tariff
  predicate takes an extra `otherCase` input.
* art. 32 n.º 6 "podendo as partes acordar um prazo distinto que considerem mais favorável": any agreed term
  replaces the 60 days (the favourability is the parties' own assessment). n.º 7 interest rate (commercial
  interest regime, outside this act) is a parameter; we only decide whether interest is due and the days late.
* art. 76 n.º 2 a): "quatro vezes o encargo com o consumo médio mensal dos últimos 12 meses" computed exactly
  as 4 × (sum of the 12 monthly charges) / 12, rounded down to the cent; the detailed method of
  Despacho 4186/2000 that the text refers to was not read and is not encoded.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
* Art. 116: «Sem prejuízo de outra indicação específica, os prazos estabelecidos no presente
  Regulamento são contados em dias corridos.» It does not say what happens to an end on a closed
  day, so the Código Civil applies (art. 296): the periods for an act (arts. 32 n.º 6, 41 n.os 5 and
  7, 51 n.º 5, 71 n.º 7) end on `Law.Prazos.ccEnd`, which moves an end on a Sunday or a holiday to
  the first working day (art. 279 e)), counts a Saturday as one and reads 15 days as two weeks (d)).
  Notices in advance and the dates on which an effect starts do not move.

## Notes (not findings)
* art. 22 n.º 3 (bulk operators: "um mês") and art. 71 n.º 8 (retail operators: "30 dias") use different
  units for the notice of contract changes; they apply to different relationships
  (`month_vs_30_days_differ` shows a February case where they part).
* art. 54 n.º 7 allows immediate interruption of water on clandestine connections / tampered meters, whereas
  art. 57 n.º 2–3 require at least 10 days for the same grounds on wastewater collection
  (`clandestine_water_immediate_wastewater_10`). A policy asymmetry between services, not a conflict.
* art. 54 n.º 8 exempts "as situações a que se referem os n.os 5 e 7" from the next-day rule; n.º 5 concerns
  alínea c) (meter replacement), n.º 7 alíneas e) and g). Encoded literally.
* art. 54 n.º 6 (20 days) agrees with art. 104 n.º 1 (20 days, read in this session) — `art54_h_matches_art104`.
* art. 59 b) (48 h) agrees with art. 53 n.º 2 and art. 56 n.º 2 (48 h): complying with the notice duty secures
  the liability exclusion (`notice53_gives_exclusion59`).
* art. 37 n.º 5 lets the undifferentiated waste container be up to 200 m away in rural areas; art. 64 n.º 2 b)
  makes selective containers compulsory up to 200 m (inclusive). Consistent.

## Findings
None.

## Left out
Pure content lists with no decidable condition: art. 22 n.º 2, art. 71 n.º 3 a)–h) (encoded only as a
`Bool` "conditions delivered"), art. 32 n.º 1 and n.º 5 (invoice content), art. 51 n.º 6 (destination of
effluents), art. 41 n.º 8, art. 54 n.º 2 and n.º 9, art. 57 n.º 7.
-/

namespace Law.Acts.Regulamento_594_2018.P013

open Law Law.Prazos

/-! ## art. 21 — interruption of bulk services -/

/-- Grounds on which the bulk operator may interrupt water services (art. 21 n.º 1), plus non-payment by the
retail operator (n.º 8). -/
inductive AltaGround
  | breakdown | works | userDistributionDownstream | userDrainageUpstream | operationChange
  | qualityChange | effluentChange | forceMajeure | nonPaymentByRetail
  deriving DecidableEq, Repr

/-- Source: Regulamento 594/2018 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Whether the bulk operator may interrupt:
a)–e) when the works justify it; f) per applicable law; g) when the effluent exceeds the discharge limits and may
affect treatment; h) always; n.º 8 never for non-payment by the retail operator. -/
def altaMayInterrupt (g : AltaGround) (worksJustify qualityPerLaw exceedsLimits mayAffectTreatment : Bool) : Bool :=
  match g with
  | .breakdown | .works | .userDistributionDownstream | .userDrainageUpstream | .operationChange => worksJustify
  | .qualityChange => qualityPerLaw
  | .effluentChange => exceedsLimits && mayAffectTreatment
  | .forceMajeure => true
  | .nonPaymentByRetail => false

/-- Source: Regulamento 594/2018 [corpo] art. 21 n.º 8 (vigor 1900-01-01). Non-payment by the retail operator is never
a ground, whatever the other inputs. -/
theorem alta_no_interruption_for_nonpayment (a b c d : Bool) :
    altaMayInterrupt .nonPaymentByRetail a b c d = false := rfl

/-- Source: Regulamento 594/2018 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Programmed interruption: the retail
operator is informed at least 4 days before (day numbers). -/
def altaProgrammedNoticeOk (noticeDay interruptionDay : Nat) : Bool := noticeDay + 4 ≤ interruptionDay

/-- Source: Regulamento 594/2018 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Unplanned interruption: affected users
informed at most 4 hours after the occurrence, with the estimated time of restoration. -/
def altaUnplannedInfoOk (occurrenceHour infoHour : Nat) (estimateGiven : Bool) : Bool :=
  occurrenceHour ≤ infoHour && infoHour ≤ occurrenceHour + 4 && estimateGiven

/-- Source: Regulamento 594/2018 [corpo] art. 21 n.º 4 (vigor 1900-01-01). Alternative drinking water owed by the
bulk operator when the health authority ordered the interruption and it lasts more than 24 hours. -/
def altaAlternativeWaterOwed (orderedByHealthAuthority : Bool) (durationHours : Nat) : Bool :=
  orderedByHealthAuthority && 24 < durationHours

/-- Source: Regulamento 594/2018 [corpo] art. 21 n.º 6 (vigor 1900-01-01). The bulk operator answers for the
alternative destination of waste when reception is temporarily impossible, except in force majeure. -/
def altaAnswersForWasteDestination (temporarilyImpossible forceMajeure : Bool) : Bool :=
  temporarilyImpossible && !forceMajeure

/-- Source: Regulamento 594/2018 [corpo] art. 21 n.º 7 (vigor 1900-01-01). A change of waste reception point caused
by temporary impossibility requires prior articulation with the retail operator. -/
def receptionPointChangeOk (priorArticulation : Bool) : Bool := priorArticulation

/-! ## art. 22 — contracts with municipal users -/

/-- Source: Regulamento 594/2018 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Bulk contracts are subject to written form. -/
def bulkContractFormOk (written : Bool) : Bool := written

/-- Source: Regulamento 594/2018 [corpo] art. 22 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. Notice of an intended change of contract conditions
given at least one month before the change. -/
def bulkChangeNoticeOk (notice change : Date) : Bool := decide (notice ≤ mesesAntes change 1)

/-- Notice on 31 January for 28 February: the last day was 28 January. -/
example : bulkChangeNoticeOk ⟨2026, 1, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-! ## art. 28 — metering of water services -/

/-- Source: Regulamento 594/2018 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Two consecutive readings at most two months
apart. -/
def readingIntervalOk (prev next : Date) : Bool := decide (prev ≤ next) && decide (next ≤ addMonths prev 2)

/-- How a monthly volume was obtained. -/
inductive VolumeBasis
  | measured (v : Nat)
  /-- estimated by the contract methodology; `approved` = ERSAR approval obtained (art. 28 n.º 4). -/
  | estimated (v : Nat) (approved : Bool)

/-- Source: Regulamento 594/2018 [corpo] art. 28 n.º 4, n.º 7 (vigor 1900-01-01). Volume billed in the month: the
measured volume, or the estimate when the methodology was approved by the regulator; otherwise no valid basis. -/
def monthlyBilledVolume : VolumeBasis → Option Nat
  | .measured v => some v
  | .estimated v approved => if approved then some v else none

/-- Source: Regulamento 594/2018 [corpo] art. 28 n.º 6 (vigor 1900-01-01). Septic-tank sludge volume received: the flow
meter reading (a) or, indirectly, the vehicle's maximum specified capacity (b). -/
def septicVolume (meterReading : Option Nat) (vehicleMaxCapacity : Nat) : Nat :=
  meterReading.getD vehicleMaxCapacity

/-! ## art. 32 — invoicing -/

/-- Source: Regulamento 594/2018 [corpo] art. 32 n.º 2 (vigor 1900-01-01). Invoicing period in months: 1 unless the
parties agree another. -/
def invoicePeriodMonths (agreed : Option Nat) : Nat := agreed.getD 1

/-- Source: Regulamento 594/2018 [corpo] art. 32 n.º 4 (vigor 1900-01-01). Sanitation: the billed volume may not exceed
the effluent actually treated and discharged. -/
def sanitationBilled (measuredOrEstimated treated : Nat) : Nat := min measuredOrEstimated treated

theorem sanitationBilled_le_treated (v t : Nat) : sanitationBilled v t ≤ t := Nat.min_le_right v t

/-- Source: Regulamento 594/2018 [corpo] art. 32 n.º 6 (vigor 1900-01-01). Payment term: 60 days unless the parties
agree a different one. -/
def paymentTermDays (agreed : Option Nat) : Nat := agreed.getD 60

/-- Days of late payment on which commercial default interest accrues, after the last day to pay
(0 = paid in time).

Source: Regulamento 594/2018 [corpo] arts. 32 n.ºs 6 and 7, 116 (vigor 1900-01-01); DL 47344/1966
[anexo] art. 279 b), e) (vigor 1900-01-01). -/
def daysLate (C : Cal) (invoiceDay payDay : Nat) (agreed : Option Nat) : Nat :=
  payDay - ccEnd C invoiceDay (paymentTermDays agreed)

/-- Invoice of 1 April 2026: the 60 days end on Sunday 31 May and move to 1 June. -/
example :
    daysLate pt (Date.toDays ⟨2026, 4, 1⟩) (Date.toDays ⟨2026, 6, 1⟩) none = 0 ∧
    daysLate pt (Date.toDays ⟨2026, 4, 1⟩) (Date.toDays ⟨2026, 6, 2⟩) none = 1 := by decide +kernel

/-- Source: Regulamento 594/2018 [corpo] art. 32 n.º 7 (vigor 1900-01-01). Default interest at the commercial rate
(parameter, milli-percent per year), simple interest per day on a 365-day year, in units of 10⁻⁵ cent. -/
def lateInterestScaled (amount : Cents) (commercialRate : Rate) (late : Nat) : Int :=
  scaled amount commercialRate * late / 365

/-! ## art. 37 — availability of the service -/

/-- Source: Regulamento 594/2018 [corpo] art. 37 n.º 2, n.º 3 (vigor 1900-01-01). Water / sanitation through fixed
networks is available when the infrastructure is at most 20 m from the property limit. -/
def networkAvailable (distanceM : Nat) : Bool := distanceM ≤ 20

/-- Source: Regulamento 594/2018 [corpo] art. 37 n.º 4, n.º 5 (vigor 1900-01-01). Distance limit for waste
collection: 100 m; in predominantly rural parishes listed in the service regulation, the limit set there, up to 200 m. -/
def wasteLimitM (ruralAndInRegulation : Bool) (regulationLimitM : Nat) : Nat :=
  if ruralAndInRegulation then max 100 (min regulationLimitM 200) else 100

/-- Source: Regulamento 594/2018 [corpo] art. 37 n.º 4, n.º 5 (vigor 1900-01-01). Waste collection available: container
at less than the limit and a collection frequency safeguarding health, environment and quality of life. -/
def wasteAvailable (distanceM : Nat) (ruralAndInRegulation : Bool) (regulationLimitM : Nat)
    (adequateFrequency : Bool) : Bool :=
  decide (distanceM < wasteLimitM ruralAndInRegulation regulationLimitM) && adequateFrequency

/-- Source: Regulamento 594/2018 [corpo] art. 37 n.º 1 b) (vigor 1900-01-01). Sanitation right: by fixed network when
available, otherwise by collection and transport of the individual septic tank's sludge. -/
def sanitationByNetwork (distanceM : Nat) : Bool := networkAvailable distanceM

/-- Source: Regulamento 594/2018 [corpo] art. 37 n.º 7 (vigor 1900-01-01). The availability tariff for waste may only be
applied when the waste service is available. -/
def wasteAvailabilityTariffApplies (available : Bool) : Bool := available

theorem water_20_inclusive_waste_100_strict :
    networkAvailable 20 = true ∧ wasteAvailable 100 false 0 true = false := by decide

/-- The rural extension can never push the waste limit above 200 m nor below 100 m. -/
theorem wasteLimit_bounds (r : Bool) (l : Nat) : 100 ≤ wasteLimitM r l ∧ wasteLimitM r l ≤ 200 := by
  cases r <;> simp [wasteLimitM] <;> omega

/-! ## art. 41 — compulsory connection -/

/-- Source: Regulamento 594/2018 [corpo] art. 41 n.º 1, n.º 2 (vigor 1900-01-01). Owners of existing or planned
buildings (any use) must install the building networks and request the connection when the service is available
(art. 37), unless exempt under art. 42. -/
def connectionCompulsory (available exempt : Bool) : Bool := available && !exempt

/-- Source: Regulamento 594/2018 [corpo] art. 41 n.º 3 (vigor 1900-01-01). Usufructuaries, borrowers and tenants may
request connection with the owner's authorisation, a court decision or a legal provision. -/
def occupantMayRequest (ownerAuth courtDecision legalProvision : Bool) : Bool :=
  ownerAuth || courtDecision || legalProvision

/-- Source: Regulamento 594/2018 [corpo] art. 41 n.º 4 (vigor 1900-01-01). The period set in the notification to the
owner may never be shorter than 30 days. -/
def notificationPeriodOk (periodDays : Nat) : Bool := 30 ≤ periodDays

/-- Source: Regulamento 594/2018 [corpo] art. 41 n.º 5, n.º 7 (vigor 1900-01-01). Last day to stop using private
captations (after the service connection is made) or to deactivate own treatment systems (after the sewer
connection works): 30 days, unless specific legislation or licence fixes another period.

Source: Regulamento 594/2018 [corpo] art. 116 (vigor 1900-01-01).

Source: DL 47344/1966 [anexo] arts. 279 and 296 (vigor 1900-01-01). -/
def privateSystemDeadline (C : Cal) (triggerDay : Nat) (specificPeriod : Option Nat) : Nat :=
  ccEnd C triggerDay (specificPeriod.getD 30)

/-- Connected on 1 May 2026: the 30 days end on Sunday, the 31st, and pass to Monday, 1 June. -/
example :
    privateSystemDeadline pt (Date.toDays ⟨2026, 5, 1⟩) none = Date.toDays ⟨2026, 6, 1⟩ := by
  decide +kernel

/-! ## art. 43 — service connections -/

/-- Source: Regulamento 594/2018 [corpo] art. 43 n.º 2, n.º 3 (vigor 2020-09-17). Who bears the execution of service
connections: the promoter in new allotments, otherwise the managing entity. -/
def connectionExecutedByPromoter (newAllotment : Bool) : Bool := newAllotment

/-- Source: Regulamento 594/2018 [corpo] art. 43 n.º 4, n.º 5 (vigor 2020-09-17). Connections longer than 20 m require
a technical and economic viability assessment; they may be executed by the owner only with authorisation. -/
def longConnectionOk (lengthM : Nat) (viabilityAssessed ownerExecutes authorised : Bool) : Bool :=
  if 20 < lengthM then viabilityAssessed && (!ownerExecutes || authorised) else !ownerExecutes || authorised

/-- Source: Regulamento 594/2018 [corpo] art. 43 n.º 7 (vigor 2020-09-17). The tarifa de ramal applies, among others,
to changes at the user's request (a), additional connections beyond those defined (b), connections over 20 m (c). -/
def connectionTariffApplies (changeAtUserRequest additionalConnection : Bool) (lengthM : Nat)
    (otherCase : Bool) : Bool :=
  changeAtUserRequest || additionalConnection || decide (20 < lengthM) || otherCase

/-- Source: Regulamento 594/2018 [corpo] art. 43 n.º 8 (vigor 2020-09-17). Repairs due to third-party damage are borne
by the third party. -/
def repairBorneByThirdParty (damageByThirdParty : Bool) : Bool := damageByThirdParty

/-! ## art. 46 — inspection of building systems -/

/-- Source: Regulamento 594/2018 [corpo] art. 46 n.º 1 (vigor 1900-01-01). Grounds for inspection. -/
def inspectionGround (complaint contaminationRisk fraudOrUnmetered : Bool) : Bool :=
  complaint || contaminationRisk || fraudOrUnmetered

/-- Source: Regulamento 594/2018 [corpo] art. 46 n.º 2 (vigor 1900-01-01). Access is owed only if notified by
registered letter (or equivalent) at least 8 days before, with a time window of at most 2 hours and the warning
of interruption. -/
def inspectionNoticeOk (noticeDay inspectionDay windowHours : Nat) (registered warningIncluded : Bool) : Bool :=
  registered && noticeDay + 8 ≤ inspectionDay && windowHours ≤ 2 && warningIncluded

/-! ## art. 48 — private fire networks -/

/-- Source: Regulamento 594/2018 [corpo] art. 48 n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). Fire-only water is not charged
when used in a fire and the operator is warned within 48 h of the event; otherwise it is billed at the
non-domestic tariff. Returns whether the non-domestic tariff applies. -/
def fireWaterBilledNonDomestic (usedForFire : Bool) (fireHour warnHour : Option Nat) : Bool :=
  match usedForFire, fireHour, warnHour with
  | true, some f, some w => !(f ≤ w && w ≤ f + 48)
  | _, _, _ => true

/-! ## art. 51 — septic tanks -/

/-- Source: Regulamento 594/2018 [corpo] art. 51 n.º 5 (vigor 1900-01-01). Last day for cleaning: 10 days after the
request; on public health, safety or contamination grounds, the day the operator learns of them.

Source: Regulamento 594/2018 [corpo] art. 116 (vigor 1900-01-01).

Source: DL 47344/1966 [anexo] arts. 279 and 296 (vigor 1900-01-01). -/
def cleaningDeadline (C : Cal) (requestDay knowledgeDay : Nat) (healthSafetyRisk : Bool) : Nat :=
  if healthSafetyRisk then knowledgeDay else ccEnd C requestDay 10

/-- Requested on 12 March 2026: the 10 days end on Sunday, the 22nd, and pass to Monday. -/
example :
    cleaningDeadline pt (Date.toDays ⟨2026, 3, 12⟩) 0 false = Date.toDays ⟨2026, 3, 23⟩ := by
  decide +kernel

/-- Source: Regulamento 594/2018 [corpo] art. 51 n.º 3 (vigor 1900-01-01). Sludge may not be discharged directly into
the environment or the public sewer. -/
def sludgeDischargeAllowed (intoEnvironment intoPublicSewer : Bool) : Bool := !intoEnvironment && !intoPublicSewer

/-! ## art. 53 / art. 56 — operational interruptions (retail) -/

/-- Source: Regulamento 594/2018 [corpo] art. 53 n.º 2 (vigor 1900-01-01). Programmed water interruption: users notified
at least 48 hours before. Same rule for wastewater collection: art. 56 n.º 2. -/
def programmedNoticeOk (noticeHour startHour : Nat) : Bool := noticeHour + 48 ≤ startHour

/-- Source: Regulamento 594/2018 [corpo] art. 56 n.º 2 (vigor 1900-01-01). Programmed interruption of wastewater
collection: 48 hours' notice (users must refrain from using the service). -/
def programmedCollectionNoticeOk (noticeHour startHour : Nat) : Bool := programmedNoticeOk noticeHour startHour

/-- Grounds for operational interruption of water supply (art. 53 n.º 1). -/
inductive OpGround53 | quality | connectionWorks | systemWorks | forceMajeure | authorityOrder
  deriving DecidableEq, Repr

/-- Source: Regulamento 594/2018 [corpo] art. 53 n.º 1 (vigor 1900-01-01). b) only when no temporary connection is
possible; c) only when the works require it. -/
def mayInterrupt53 (g : OpGround53) (temporaryConnectionPossible worksRequire : Bool) : Bool :=
  match g with
  | .connectionWorks => !temporaryConnectionPossible
  | .systemWorks => worksRequire
  | _ => true

/-- Source: Regulamento 594/2018 [corpo] art. 53 n.º 3 (vigor 1900-01-01). Unplanned interruptions expected to last more
than 4 hours must be published on the website and in the media. -/
def publicInfoRequired (expectedHours : Nat) : Bool := 4 < expectedHours

/-- Source: Regulamento 594/2018 [corpo] art. 53 n.º 6 (vigor 1900-01-01). Alternative drinking water when the
interruption lasts more than 24 hours. -/
def alternativeWaterOwed (durationHours : Nat) : Bool := 24 < durationHours

/-- The retail duty (art. 53 n.º 6) covers every case of the bulk duty (art. 21 n.º 4). -/
theorem alta_alternative_implies_retail (h : Bool) (d : Nat) :
    altaAlternativeWaterOwed h d = true → alternativeWaterOwed d = true := by
  cases h <;> simp [altaAlternativeWaterOwed, alternativeWaterOwed]

/-- Grounds for operational interruption of wastewater collection (art. 56 n.º 1). -/
inductive OpGround56 | connectionWorks | systemWorks | forceMajeure
  deriving DecidableEq, Repr

/-- Source: Regulamento 594/2018 [corpo] art. 56 n.º 1, n.º 3 (vigor 1900-01-01). Grounds (a only without temporary
connection, b only when the works require it); unplanned interruption: users informed when there is a risk of
public insalubrity. Returns (may interrupt, must inform). -/
def interrupt56 (g : OpGround56) (temporaryConnectionPossible worksRequire insalubrityRisk : Bool) : Bool × Bool :=
  (match g with
   | .connectionWorks => !temporaryConnectionPossible
   | .systemWorks => worksRequire
   | .forceMajeure => true,
   insalubrityRisk)

/-! ## art. 54 — interruption of water for user's fault -/

/-- Grounds of art. 54 n.º 1 a)–i). -/
inductive UserGround54 | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

/-- Source: Regulamento 594/2018 [corpo] art. 54 n.º 3, n.º 6, n.º 7 (vigor 1900-01-01). Minimum written notice in days
before the interruption: 10 for a), c), d), f); 20 for h) (art. 104); 0 for e), g). b) follows the art. 46
procedure (8 days, `inspectionNoticeOk`) and i) the other law; `none` there. -/
def notice54 : UserGround54 → Option Nat
  | .a | .c | .d | .f => some 10
  | .h => some 20
  | .e | .g => some 0
  | .b | .i => none

/-- Source: Regulamento 594/2018 [corpo] art. 54 n.º 1 b), n.º 4, n.º 8 (vigor 1900-01-01). Interruption lawful as to
timing: notice period respected (b: the art. 46 procedure was followed and there is contamination/fraud danger;
i: the other law allows it), and, except for c) (n.º 5) and e), g) (n.º 7), the date allows the user to regularise
on the next day. -/
def interruption54Ok (gr : UserGround54) (noticeDay interruptionDay : Nat)
    (art46Followed dangerOrFraud otherLawAllows canRegulariseNextDay : Bool) : Bool :=
  let notice := match notice54 gr with
    | some n => decide (noticeDay + n ≤ interruptionDay)
    | none => match gr with
      | .b => art46Followed && dangerOrFraud
      | _ => otherLawAllows
  let nextDay := match gr with
    | .c | .e | .g => true
    | _ => canRegulariseNextDay
  notice && nextDay

/-- Source: Regulamento 594/2018 [corpo] art. 104 n.º 1 (vigor 1900-01-01). Interruption for late payment: written
pre-notice at least 20 days before. -/
def art104NoticeDays : Nat := 20

theorem art54_h_matches_art104 : notice54 .h = some art104NoticeDays := rfl

/-! ## art. 55 / art. 58 — restoration -/

/-- Source: Regulamento 594/2018 [corpo] art. 55 n.º 1, n.º 2 (vigor 1900-01-01). Restoration of water depends on
correcting the cause; for late payment, on paying all sums or signing a payment agreement, plus the restoration
tariff. Same rule for collection: art. 58 n.º 1, n.º 2. -/
def restorationDue (forLatePayment causeCorrected paidAllOrAgreement tariffPaid : Bool) : Bool :=
  if forLatePayment then paidAllOrAgreement && tariffPaid else causeCorrected

/-- Source: Regulamento 594/2018 [corpo] art. 55 n.º 3, n.º 4 (vigor 1900-01-01). Restoration within 24 h of
regularisation, unless technical works justifiably need longer and the user was informed beforehand. Same rule:
art. 58 n.º 3, n.º 4. -/
def restorationTimely (regularisedHour restoredHour : Nat) (justifiedWorks userInformed : Bool) : Bool :=
  restoredHour ≤ regularisedHour + 24 || (justifiedWorks && userInformed)

/-- Source: Regulamento 594/2018 [corpo] art. 58 n.º 1, n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). Restoration of
wastewater collection: same conditions and 24 h period as for water. -/
def collectionRestorationTimely (regularisedHour restoredHour : Nat) (justifiedWorks userInformed : Bool) : Bool :=
  restorationTimely regularisedHour restoredHour justifiedWorks userInformed

/-! ## art. 57 — interruption of collection for user's fault -/

/-- Grounds of art. 57 n.º 1 a)–i). -/
inductive UserGround57 | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

/-- Source: Regulamento 594/2018 [corpo] art. 57 n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). Minimum days before
interruption: 10 days' written notice for a)–c); the reasonable period set by the operator, never under 10 days,
for d)–g); 20 days' notice for h); `none` for i) (other law). -/
def wait57 (gr : UserGround57) (reasonablePeriod : Nat) : Option Nat :=
  match gr with
  | .a | .b | .c => some 10
  | .d | .e | .f | .g => some (max 10 reasonablePeriod)
  | .h => some 20
  | .i => none

/-- Source: Regulamento 594/2018 [corpo] art. 57 n.º 5, n.º 6 (vigor 1900-01-01). Lawful timing: wait respected; for
a) and h) only when interrupting water is impossible or ineffective; date lets the user regularise next day. -/
def interruption57Ok (gr : UserGround57) (startDay interruptionDay reasonablePeriod : Nat)
    (otherLawAllows waterCutImpossibleOrIneffective canRegulariseNextDay : Bool) : Bool :=
  let wait := match wait57 gr reasonablePeriod with
    | some n => decide (startDay + n ≤ interruptionDay)
    | none => otherLawAllows
  let subsidiary := match gr with
    | .a | .h => waterCutImpossibleOrIneffective
    | _ => true
  wait && subsidiary && canRegulariseNextDay

/-- Clandestine connections: immediate interruption of water (art. 54 g), n.º 7) but at least 10 days for
wastewater collection (art. 57 d), n.º 3), whatever period the operator sets. -/
theorem clandestine_water_immediate_wastewater_10 (r : Nat) :
    notice54 .g = some 0 ∧ ∃ n, wait57 .d r = some n ∧ 10 ≤ n :=
  ⟨rfl, max 10 r, rfl, Nat.le_max_left _ _⟩

/-! ## art. 59 — exclusion of liability -/

/-- Source: Regulamento 594/2018 [corpo] art. 59 (vigor 1900-01-01). The operator is not liable for damage from
failures or interruptions resulting from force majeure, programmed works notified at least 48 h before, wilful or
negligent acts of the users, or defects of the building installations. -/
def liabilityExcluded (forceMajeure programmedWorks : Bool) (noticeHour startHour : Nat)
    (userFault buildingDefect : Bool) : Bool :=
  forceMajeure || (programmedWorks && noticeHour + 48 ≤ startHour) || userFault || buildingDefect

theorem notice53_gives_exclusion59 (n s : Nat) (h : programmedNoticeOk n s = true) (fm uf bd : Bool) :
    liabilityExcluded fm true n s uf bd = true := by
  simp [programmedNoticeOk, liabilityExcluded] at *; simp [h]

/-! ## art. 64 — deposition of urban waste -/

/-- Source: Regulamento 594/2018 [corpo] art. 64 n.º 1, n.º 2 (vigor 1900-01-01). A deposition is compliant when made
in approved equipment, inside with the lid closed (a), using the selective container if it is within 200 m (b),
used cooking oil bottled in the specific container (c, unless another operator rule) and not in the
undifferentiated bin, street or sewer (d), no hot ashes (e), no bulky/green waste unless authorised (f), no
batteries, WEEE or medicines in the undifferentiated bin (g). -/
def depositionCompliant (approvedEquipment insideLidClosed : Bool) (selectiveDistanceM : Nat)
    (usedSelectiveAndSorted oilBottledOrOtherRule oilDumped hotAshes bulkyUnauthorised hazardousInBin : Bool) :
    Bool :=
  approvedEquipment && insideLidClosed && (!decide (selectiveDistanceM ≤ 200) || usedSelectiveAndSorted) &&
  oilBottledOrOtherRule && !oilDumped && !hotAshes && !bulkyUnauthorised && !hazardousInBin

/-! ## art. 67 — dedicated collection -/

/-- Source: Regulamento 594/2018 [corpo] art. 67 n.º 3 (vigor 1900-01-01). Collection on request: no later than 5
working days after the request is received. -/
def dedicatedCollectionDeadline (C : Cal) (receivedDay : Nat) : Nat := addC C.biz receivedDay 5

/-! ## art. 71 — user contracts -/

/-- Source: Regulamento 594/2018 [corpo] art. 71 n.º 4 (vigor 1900-01-01). When the same operator provides several
services, the contract is single. -/
def singleContractRequired (sameOperatorSeveralServices : Bool) : Bool := sameOperatorSeveralServices

/-- Source: Regulamento 594/2018 [corpo] art. 71 n.º 5 (vigor 1900-01-01). Sanitation / waste not provided with water
are deemed contracted when actually used and the written conditions were sent. -/
def deemedContracted (effectiveUse conditionsSent : Bool) : Bool := effectiveUse && conditionsSent

/-- Source: Regulamento 594/2018 [corpo] art. 71 n.º 3, n.º 7 (vigor 1900-01-01). Contract conditions delivered at
signature, or, for sanitation/waste of other operators, within 30 days of the water operator's monthly list
(n.º 6).

Source: Regulamento 594/2018 [corpo] art. 116 (vigor 1900-01-01).

Source: DL 47344/1966 [anexo] arts. 279 and 296 (vigor 1900-01-01). -/
def conditionsTimely (C : Cal) (separateOperator : Bool) (signatureDay listDay deliveryDay : Nat) :
    Bool :=
  if separateOperator then deliveryDay ≤ ccEnd C listDay 30 else deliveryDay ≤ signatureDay

/-- List of 1 May 2026: delivery on Monday, 1 June, is in time, and on the 2nd is not. -/
example :
    let delivered := fun day : Date =>
      conditionsTimely pt true 0 (Date.toDays ⟨2026, 5, 1⟩) day.toDays
    delivered ⟨2026, 6, 1⟩ = true ∧ delivered ⟨2026, 6, 2⟩ = false := by
  decide +kernel

/-- Source: Regulamento 594/2018 [corpo] art. 71 n.º 8 (vigor 1900-01-01). Written notice of intended changes at least
30 days before. -/
def retailChangeNoticeOk (noticeDay changeDay : Nat) (written : Bool) : Bool := written && noticeDay + 30 ≤ changeDay

/-- One month (art. 22 n.º 3) and 30 days (art. 71 n.º 8) part in February: notice on 1 Feb 2023 for a change on
1 Mar 2023 (28 days later) satisfies the former but not the latter. -/
theorem month_vs_30_days_differ :
    bulkChangeNoticeOk ⟨2023, 2, 1⟩ ⟨2023, 3, 1⟩ = true ∧
    retailChangeNoticeOk (Date.toDays ⟨2023, 2, 1⟩) (Date.toDays ⟨2023, 3, 1⟩) true = false := by
  decide

/-! ## art. 73 — agreed domicile -/

/-- Source: Regulamento 594/2018 [corpo] art. 73 n.º 2 (vigor 1900-01-01). A change of agreed domicile takes effect
15 days after the user communicates it. -/
def domicileChangeEffective (communicationDay : Nat) : Nat := communicationDay + 15

/-! ## art. 74 — start of contracts -/

/-- Source: Regulamento 594/2018 [corpo] art. 74 n.º 1 (vigor 1900-01-01). Supply must start within 5 working days of
the request, unless force majeure or the physical conditions for the connection are not ensured (`none`). -/
def supplyStartDeadline (C : Cal) (requestDay : Nat) (forceMajeure physicalConditions : Bool) : Option Nat :=
  if forceMajeure || !physicalConditions then none else some (addC C.biz requestDay 5)

/-- How an autonomous collection contract is provided (art. 74 n.º 3). -/
inductive CollectionMode | fixedNetwork | mobile

/-- Source: Regulamento 594/2018 [corpo] art. 74 n.º 3 (vigor 1900-01-01). Start of effects of an autonomous wastewater
contract: fixed networks — connection date, unless the building is proven unoccupied (`none`); mobile means —
date of signature. -/
def collectionContractEffects (m : CollectionMode) (connectionDay signatureDay : Nat) (provenUnoccupied : Bool) :
    Option Nat :=
  match m with
  | .fixedNetwork => if provenUnoccupied then none else some connectionDay
  | .mobile => some signatureDay

/-! ## art. 75 — suspension and resumption -/

/-- Suspension for temporary vacancy requested in writing at least 10 working days before, counted
back from it.

Source: Regulamento 594/2018 [corpo] art. 75 n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 b) (vigor 1900-01-01), counted back. -/
def suspensionRequestOk (C : Cal) (requestDay suspensionDay : Nat) (written : Bool) : Bool :=
  written && addC C.biz (requestDay - 1) 10 < suspensionDay

/-- For a suspension on Friday 27 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    let requested := fun day : Date =>
      suspensionRequestOk pt day.toDays (Date.toDays ⟨2026, 3, 27⟩) true
    requested ⟨2026, 3, 15⟩ = false ∧ requested ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- Source: Regulamento 594/2018 [corpo] art. 75 n.º 2 (vigor 1900-01-01). Sanitation / waste contracts are suspended
and resumed together with the water contract. -/
def linkedSuspended (hasWater waterSuspended ownSuspended : Bool) : Bool :=
  if hasWater then waterSuspended else ownSuspended

/-- Source: Regulamento 594/2018 [corpo] art. 75 n.º 4 (vigor 1900-01-01). Service resumed within 5 working days of
the user's request (restoration tariff in the next invoice). -/
def resumptionDeadline (C : Cal) (requestDay : Nat) : Nat := addC C.biz requestDay 5

/-! ## art. 76 — caução -/

/-- Source: Regulamento 594/2018 [corpo] art. 76 n.º 1 (vigor 1900-01-01). A caução may be required at contract
signature only from non-consumers (a), or before restoration after a late-payment interruption — for consumers,
only if they do not opt for bank transfer / direct debit (b). -/
def caucaoMayBeRequired (atSignature afterLatePaymentCut consumer optsDirectDebit : Bool) : Bool :=
  (atSignature && !consumer) || (afterLatePaymentCut && (!consumer || !optsDirectDebit))

/-- Source: Regulamento 594/2018 [corpo] art. 76 n.º 2 a), n.º 3 (vigor 1900-01-01). Consumer caução (also for
registered non-profit holders, computed as domestic): four times the average monthly charge of the last 12
months, in cents (rounded down). Others: amount set by the operator (`none`). -/
def caucaoValue (consumerOrNonProfit : Bool) (last12 : List Cents) : Option Cents :=
  if consumerOrNonProfit then some (4 * last12.foldl (· + ·) 0 / 12) else none

/-- A consumer who pays by direct debit can never be asked for a caução. -/
theorem consumer_direct_debit_no_caucao (s r : Bool) : caucaoMayBeRequired s r true true = false := by
  cases s <;> cases r <;> rfl

end Law.Acts.Regulamento_594_2018.P013
