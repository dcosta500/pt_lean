import Law.Common

/-!
# DLR 29/2011/A (Azores waste regime): transfers, transport, landfill and licensing procedure (arts 56-100)

## Articles formalized
* 56 maritime transfers (ship diary, load plan, sample retention of 3 months, samples after spills).
* 58 financial guarantee for transfers: formula `GF = (T + E + A) x Q x Ns x 1,4`, deemed sufficiency after 10 days,
  start of effects, 5-day settlement, exemption for import/transit from another Member State.
* 60 road transport (98 % fill limit, covered open vehicles, hospital waste, 4-year retention of the guide copy).
* 63 operator of a waste processing centre: report by end of May, plan by end of the 3rd quarter, plans and procedures.
* 65 waste not admissible in landfill (strict 1400 mm tyre threshold), ban on dilution.
* 69 landfill admission: levels of verification, certificate validity (<= 1 year), 24 h notification, refusal and
  suspension rules.
* 73 landfill monitoring (48 h notification, accredited laboratories). 74 interruption (3 days; 6 months).
* 75 closure and post-closure. 77 operations subject to licensing, new procedure on changes.
* 78 exemption and prior communication (15 days to start, 10 days to reject), exceptional exemption.
* 81 binding opinion (30 days). 86 requirements for the landfill licence (capital 50 000 / 200 000 EUR, 20 % own capital).
* 87-91 procedure: conformity (10 days), technical evaluation (20 days, tacit favourable opinion), approval (20 days,
  validity 2 years + 1, extension request 40 days before), vistoria (40 days lead, 30 days, 10 days notice, 5 days /
  180 days corrections, deemed conformity), final decision and alvara (10 days; landfill counted from guarantee and
  insurance; contents; 5 / 30 years post-closure minimum; 15 April report).
* 92-93 landfill financial guarantee (15 days, 10 % of investment, reductions to 75 / 50 / 15 / 0 %).
* 95 provisional licence (5 days, one year maximum). 96 simplified licensing (25 days and sub-deadlines).
* 99 validity (<= 5 years) and lapse, 100 renewal (120 days before expiry, 30 days decision).

## Modelling choices and readings
* Judgment facts (adequate conditions, relevant public interest, "adequada" capacity) are `Bool` inputs.
* Money in integer cents. Art. 58 n.º 3 multiplies by 1,4; to stay exact the amount is returned in tenths of a cent
  (`guaranteeTenthCents`); Q ("quantidade media, em toneladas") is a natural number of tonnes.
* "Um ano" / "dois anos" / "tres meses" are calendar periods (`addYears`, `addMonths`, clamped to the month length);
  day deadlines use `Date.addDays`. "Ate N dias antes" is `request + N <= date`.
* 78 n.º 4: "decorrido o prazo de 15 dias" is read as 15 elapsed days (non-strict).
* 90 n.º 7: if the vistoria is not held within the 30 days the installation is deemed conforming, whatever a later
  vistoria would find.
* 95 n.º 1: "(pontuais ou urgentes) dotadas de carater nao permanente ou em que os residuos nao resultem da normal
  actividade produtiva" is read as (pontual or urgente) and (non-permanent or abnormal origin).
* 100 n.º 4: the 30 days run from the later of the request and the vistoria when one is held.

## Findings
* `simplified_consultation_path_exceeds_25`: depends on the reading. Art. 96 n.º 1 has the
  simplified procedure «analisado e decidido no prazo de 25 dias pela entidade licenciadora», while
  n.ºs 5, 7 and 8 give 10 days for the conformity, 20 for the opinions and five for the final
  decision and the alvará. The only suspension of the 25 days in the article is that of n.º 3, for
  missing elements.
  - the 25 days cover the whole procedure, with the consultation and the alvará: the 10 + 20 + 5 =
    35 days cannot all be used;
  - they cover the procedure without consultation (10 + 5 = 15 days), and the partial periods govern
    when there is one. No defect.

## Left out
Organisational content (what the plans of 63 n.º 2 must contain beyond their existence), the electronic form of 78 n.º 4
and 90 n.º 1, the content of the alvara model (91 n.º 7), references to other acts (Reg. 1013/2006, DLR 30/2010/A).
-/

namespace Law.Acts.DLR_29_2011_A.P027

open Law

/-! ## Calendar helpers -/

/-- Same day `n` calendar years later (clamped to the month length, so 29 February becomes 28 February). -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Same day `n` calendar months later (clamped to the month length). -/
def addMonths (t : Date) (n : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + n
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `request` is at least `n` days before `date`. -/
def atLeastDaysBefore (request date : Date) (n : Nat) : Bool := decide (request.toDays + n ≤ date.toDays)

/-! ## Article 56 -/

/-- Facts about a maritime transfer of waste. -/
structure MaritimeTransfer where
  diaryHasEntryExitAndDeliveryDates : Bool
  loadPlanHasLocationTypePackagingQuantity : Bool
  bulk : Bool
  samplesKeptMonths : Nat
  samplesIdentifiedSealedAuthenticated : Bool  -- by shipper and notifier
  packagedWasteSpillDamage : Bool
  damageSamplesTaken : Bool
  damageSamplesKeptMonths : Nat
  damageSamplesIdentifiedSealedAuthenticated : Bool
  damageWrittenRecordWithSummary : Bool

/-- Source: DLR 29/2011/A [decreto] art. 56 (vigor 1900-01-01). Requirements a)-d) for maritime transfers (3 months minimum sample retention, also for spill samples "nos termos da alinea anterior"). -/
def maritimeCompliant (t : MaritimeTransfer) : Bool :=
  t.diaryHasEntryExitAndDeliveryDates && t.loadPlanHasLocationTypePackagingQuantity &&
  (!t.bulk || (decide (3 ≤ t.samplesKeptMonths) && t.samplesIdentifiedSealedAuthenticated)) &&
  (!t.packagedWasteSpillDamage ||
    (t.damageSamplesTaken && decide (3 ≤ t.damageSamplesKeptMonths) &&
     t.damageSamplesIdentifiedSealedAuthenticated && t.damageWrittenRecordWithSummary))

/-- Bulk transport with samples kept for two months fails; three months passes. -/
theorem maritime_bulk_threshold :
    maritimeCompliant ⟨true, true, true, 2, true, false, false, 0, false, false⟩ = false ∧
    maritimeCompliant ⟨true, true, true, 3, true, false, false, 0, false, false⟩ = true := by decide

/-! ## Article 58 -/

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 3 (vigor 1900-01-01). `GF = (T + E + A) x Q x Ns x 1,4`, in tenths of a cent
(T, E, A in cents per tonne, Q tonnes, Ns simultaneous transfers). -/
def guaranteeTenthCents (T E A : Cents) (Q Ns : Nat) : Int := (T + E + A) * Q * Ns * 14

theorem guarantee_mono_Ns (T E A : Cents) (Q : Nat) {n n' : Nat} (h : n ≤ n') (hc : 0 ≤ T + E + A) :
    guaranteeTenthCents T E A Q n ≤ guaranteeTenthCents T E A Q n' := by
  unfold guaranteeTenthCents
  have h1 : (0 : Int) ≤ (T + E + A) * Q := Int.mul_nonneg hc (Int.natCast_nonneg Q)
  have h2 : (n : Int) ≤ n' := Int.ofNat_le.mpr h
  exact Int.mul_le_mul_of_nonneg_right (Int.mul_le_mul_of_nonneg_left h2 h1) (by decide)

/-- The multiplier 1,4 means the guarantee exceeds the plain cost by 40 %: 10 x GF = 14 x cost. -/
theorem guarantee_is_140_percent (T E A : Cents) (Q Ns : Nat) :
    guaranteeTenthCents T E A Q Ns = 14 * ((T + E + A) * Q * Ns) := by
  unfold guaranteeTenthCents; rw [Int.mul_comm]

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 5 (vigor 1900-01-01). Deemed sufficient and lawfully constituted if no refusal for
insufficiency within 10 days (`refusalDay` = day of a refusal, counted from presentation). -/
def deemedSufficient (refusalDay : Option Nat) : Bool :=
  match refusalDay with
  | none => true
  | some d => decide (10 < d)

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 1, 2, 4 (vigor 1900-01-01). Valid guarantee: covers transport, recovery/disposal
(with intermediate operations) and 90 days of storage, in an accepted form, with the explanatory note attached. -/
def guaranteeComplete (coversTransport coversRecoveryOrDisposal coversStorage90Days acceptedForm
    explanatoryNoteAttached : Bool) : Bool :=
  coversTransport && coversRecoveryOrDisposal && coversStorage90Days && acceptedForm && explanatoryNoteAttached

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 6 (vigor 1900-01-01). The guarantee must be effective by the start of the notified
transfer: from notification, or from a later day expressly authorised, at the latest the start of the transfer. -/
def guaranteeEffectiveInTime (notification : Nat) (authorisedLater : Option Nat) (transferStart : Nat) : Bool :=
  match authorisedLater with
  | none => true
  | some d => decide (notification ≤ d) && decide (d ≤ transferStart)

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 7 (vigor 1900-01-01). Liquidation within five days of the authority's demand. -/
def guaranteeLiquidatedInTime (daysAfterDemand : Nat) : Bool := decide (daysAfterDemand ≤ 5)

/-- Source: DLR 29/2011/A [decreto] art. 58 n.º 8 (vigor 1900-01-01). Exemption for import or transit from another Member State
when a declaration of that State's authority proves an adequate guarantee was already constituted. -/
def exemptFromGuarantee (fromOtherMemberState provedByDeclaration : Bool) : Bool :=
  fromOtherMemberState && provedByDeclaration

/-! ## Article 60 -/

/-- Facts about a road shipment. -/
structure RoadShipment where
  liquidOrPasty : Bool
  sealedPackaging : Bool
  fillRate : Rate          -- milli-percent of the available volume
  solidInBulk : Bool
  closedBodyVehicle : Bool
  openBodyCovered : Bool
  loadStowedAndBraced : Bool
  spillOccurred : Bool
  spillCleanedImmediately : Bool
  vehicleHasAbsorbents : Bool
  hospitalHazardous : Bool
  refrigeratedClosedVehicle : Bool
  vehicleClean : Bool
  hygienePlanWithRecordedActions : Bool
  vehicleExclusivelyForHospitalWaste : Bool

/-- Source: DLR 29/2011/A [decreto] art. 60 n.º 1 a)-e) (vigor 1900-01-01). Minimum conditions for road transport; fill rate must not
exceed 98 %. -/
def roadBasicOk (s : RoadShipment) : Bool :=
  (!s.liquidOrPasty || (s.sealedPackaging && decide (s.fillRate ≤ 98000))) &&
  (!s.solidInBulk || s.closedBodyVehicle || s.openBodyCovered) &&
  s.loadStowedAndBraced &&
  (!s.spillOccurred || s.spillCleanedImmediately) &&
  (!s.liquidOrPasty || s.vehicleHasAbsorbents)

/-- Source: DLR 29/2011/A [decreto] art. 60 n.º 2 (vigor 1900-01-01). Hospital hazardous waste, cumulatively: refrigerated closed
vehicle, clean, hygiene plan with recorded actions, exclusive use. -/
def roadHospitalOk (s : RoadShipment) : Bool :=
  !s.hospitalHazardous ||
  (s.refrigeratedClosedVehicle && s.vehicleClean && s.hygienePlanWithRecordedActions &&
   s.vehicleExclusivelyForHospitalWaste)

/-- Source: DLR 29/2011/A [decreto] art. 60 n.º 3 (vigor 1900-01-01). Recipient authorised, guide signed, copy kept at least four years. -/
def recipientDutiesOk (recipientAuthorised guideSigned : Bool) (copyKeptYears : Nat) : Bool :=
  recipientAuthorised && guideSigned && decide (4 ≤ copyKeptYears)

/-- Source: DLR 29/2011/A [decreto] art. 60 (vigor 1900-01-01). Road transport compliant with n.º 1 and 2 (n.º 3 separately). -/
def roadTransportOk (s : RoadShipment) : Bool := roadBasicOk s && roadHospitalOk s

theorem fill_rate_boundary (s : RoadShipment) (h : s.liquidOrPasty = true) (h2 : s.sealedPackaging = true)
    (h3 : s.loadStowedAndBraced = true) (h4 : s.spillOccurred = false) (h5 : s.vehicleHasAbsorbents = true)
    (h6 : s.solidInBulk = false) :
    roadBasicOk { s with fillRate := 98000 } = true ∧ roadBasicOk { s with fillRate := 98001 } = false := by
  simp [roadBasicOk, h, h2, h3, h4, h5, h6]

/-! ## Article 63 -/

/-- Source: DLR 29/2011/A [decreto] art. 63 n.º 2 e) (vigor 1900-01-01). Activity report and accounts of calendar year `year` due by
the end of May of the following year. -/
def reportOnTime (year : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨year + 1, 5, 31⟩)

/-- Source: DLR 29/2011/A [decreto] art. 63 n.º 2 f) (vigor 1900-01-01). Plan of activities and budget for the next year due by the
end of the 3rd quarter (30 September) of each year. -/
def planOnTime (year : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨year, 9, 30⟩)

/-- Source: DLR 29/2011/A [decreto] art. 63 n.º 1, 2 a)-d) (vigor 1900-01-01). The operator has drawn up and implemented the four
plans/procedures (operation, control and register, pollutant characterisation, maintenance). -/
def operatorPlansComplete (operation controlRegister pollutants maintenance : Bool) : Bool :=
  operation && controlRegister && pollutants && maintenance

theorem report_and_plan_boundaries :
    reportOnTime 2024 ⟨2025, 5, 31⟩ = true ∧ reportOnTime 2024 ⟨2025, 6, 1⟩ = false ∧
    planOnTime 2024 ⟨2024, 9, 30⟩ = true ∧ planOnTime 2024 ⟨2024, 10, 1⟩ = false := by decide

/-! ## Article 65 -/

/-- Facts about a waste item proposed for landfill. -/
structure LandfillWaste where
  liquidOrPastyLowViscosity : Bool
  explosive : Bool
  corrosive : Bool
  oxidising : Bool
  highlyFlammable : Bool
  flammable : Bool
  hazardousHospital : Bool
  usedTyre : Bool
  tyreUsedAsLandfillProtection : Bool
  tyreOuterDiameterMm : Nat
  noRecoveryOptionProven : Bool
  dilutedOrMixedSolelyToMeetCriteria : Bool

/-- Source: DLR 29/2011/A [decreto] art. 65 n.º 1 d) (vigor 1900-01-01). Used tyres: exceptions are protective use in landfills, or
outer diameter strictly above 1400 mm with proven absence of a recovery solution. -/
def tyreException (w : LandfillWaste) : Bool :=
  w.tyreUsedAsLandfillProtection || (decide (1400 < w.tyreOuterDiameterMm) && w.noRecoveryOptionProven)

/-- Source: DLR 29/2011/A [decreto] art. 65 n.º 1 and 2 (vigor 1900-01-01). Landfill deposit is forbidden: a) low viscosity liquid or
pasty, b) explosive, corrosive, oxidising, highly flammable or flammable, c) hazardous hospital waste, d) used tyres outside the exceptions, and any
dilution or mixing with the sole aim of meeting admission criteria. -/
def landfillForbidden (w : LandfillWaste) : Bool :=
  w.liquidOrPastyLowViscosity || w.explosive || w.corrosive || w.oxidising || w.highlyFlammable || w.flammable ||
  w.hazardousHospital || (w.usedTyre && !tyreException w) || w.dilutedOrMixedSolelyToMeetCriteria

theorem tyre_diameter_cliff (w : LandfillWaste) (h : w.usedTyre = true) (hp : w.tyreUsedAsLandfillProtection = false)
    (hr : w.noRecoveryOptionProven = true) (h0 : w.liquidOrPastyLowViscosity = false) (h1 : w.explosive = false)
    (h2 : w.corrosive = false) (h3 : w.oxidising = false) (h4 : w.highlyFlammable = false)
    (h5 : w.flammable = false) (h6 : w.hazardousHospital = false) (h7 : w.dilutedOrMixedSolelyToMeetCriteria = false) :
    landfillForbidden { w with tyreOuterDiameterMm := 1400 } = true ∧
    landfillForbidden { w with tyreOuterDiameterMm := 1401 } = false := by
  simp [landfillForbidden, tyreException, h, hp, hr, h0, h1, h2, h3, h4, h5, h6, h7]

/-! ## Article 69 -/

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 1 (vigor 1900-01-01). Construction and demolition waste may be landfilled only after
sorting and fragmentation. -/
def cdwLandfillAllowed (sortedAndFragmented : Bool) : Bool := sortedAndFragmented

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 2 b) (vigor 1900-01-01). Conformity verification at the latest one year after the
basic characterisation. -/
def conformityVerificationOnTime (basicCharacterisation verification : Date) : Bool :=
  decide (verification ≤ addYears basicCharacterisation 1)

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 2 b) (vigor 1900-01-01). Repeated at least annually: gap between consecutive
verifications at most one year. -/
def repeatedAnnually (previous next : Date) : Bool := decide (next ≤ addYears previous 1)

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 3 (vigor 1900-01-01). Acceptance certificate: issued only when basic characterisation and
conformity verification show the criteria are met; validity at most one year. -/
def acceptanceCertificateOk (criteriaMet : Bool) (issued validUntil : Date) : Bool :=
  criteriaMet && decide (validUntil ≤ addYears issued 1)

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 5 (vigor 1900-01-01). Samples kept one month, analysis results one year. -/
def sampleRetentionOk (samplesMonths resultsYears : Nat) : Bool :=
  decide (1 ≤ samplesMonths) && decide (1 ≤ resultsYears)

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 7 (vigor 1900-01-01). Notification to the licensing entity and inspectorate within 24 hours of a
refusal under n.º 6. -/
def refusalNotifiedInTime (hoursAfterRefusal : Nat) : Bool := decide (hoursAfterRefusal ≤ 24)

/-- Decision of the landfill operator on an incoming load. -/
inductive Admission where
  | mustReject | mustSuspend | mustAccept | operatorDiscretion
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 69 n.º 6, 8, 9 (vigor 1900-01-01). A load is rejected if non-conforming to its documentation
or without a valid acceptance certificate; reception is suspended once the licensed capacity is reached; otherwise a conforming
load (nature, classification, packaging, licence conditions) cannot be refused unless the landfill is for the operator's exclusive,
registered use. -/
def admission (documentConforms certificateValid capacityReached loadConformsToLaw exclusiveOwnUseRegistered : Bool) :
    Admission :=
  if !documentConforms || !certificateValid then .mustReject
  else if capacityReached then .mustSuspend
  else if loadConformsToLaw && !exclusiveOwnUseRegistered then .mustAccept
  else .operatorDiscretion

/-- Rejection (n.º 6) takes precedence over the no-refusal rule (n.º 8) whatever the other facts. -/
theorem rejection_overrides_acceptance (c e l x : Bool) :
    admission false c e l x = .mustReject ∧ admission true false e l x = .mustReject := by
  cases c <;> cases e <;> cases l <;> cases x <;> simp [admission]

/-! ## Articles 73 and 74 -/

/-- Source: DLR 29/2011/A [decreto] art. 73 n.º 1 c) and n.º 2 (vigor 1900-01-01). Notification within 48 hours of a significant negative
effect, and communication of any occurrence that may affect water resources within the same period. -/
def monitoringNotifiedInTime (hoursAfterVerification : Nat) : Bool := decide (hoursAfterVerification ≤ 48)

/-- Source: DLR 29/2011/A [decreto] art. 73 n.º 1 a), b), d), e) (vigor 1900-01-01). Operation phase duties: licensed programme, BAT,
corrective measures, accredited laboratories. -/
def operationDutiesMet (programme bat correctiveMeasures accreditedLabs : Bool) : Bool :=
  programme && bat && correctiveMeasures && accreditedLabs

/-- Source: DLR 29/2011/A [decreto] art. 74 n.º 1 (vigor 1900-01-01). Interruption communicated within three days. -/
def interruptionCommunicatedInTime (daysAfterInterruption : Nat) : Bool := decide (daysAfterInterruption ≤ 3)

/-- Source: DLR 29/2011/A [decreto] art. 74 n.º 2 (vigor 1900-01-01). An interruption of six months or more is forbidden unless requested and
previously authorised. -/
def interruptionForbidden (start now : Date) (requestedAndPreAuthorised : Bool) : Bool :=
  decide (addMonths start 6 ≤ now) && !requestedAndPreAuthorised

theorem interruption_six_months :
    interruptionForbidden ⟨2025, 1, 15⟩ ⟨2025, 7, 14⟩ false = false ∧
    interruptionForbidden ⟨2025, 1, 15⟩ ⟨2025, 7, 15⟩ false = true ∧
    interruptionForbidden ⟨2025, 1, 15⟩ ⟨2025, 7, 15⟩ true = false := by decide

/-! ## Article 75 -/

/-- Source: DLR 29/2011/A [decreto] art. 75 n.º 1 (vigor 1900-01-01). Closure may start only: a) conditions of the licence met and authority
informed, b) authorised on the operator's request, c) reasoned decision of the authority. -/
def closureMayStart (licenceConditionsMet authorityInformed authorisedOnRequest reasonedDecision : Bool) : Bool :=
  (licenceConditionsMet && authorityInformed) || authorisedOnRequest || reasonedDecision

/-- Source: DLR 29/2011/A [decreto] art. 75 n.º 2 and 4 (vigor 1900-01-01). Definitively closed only after an approval decision following
final inspection and analysis of the operator's reports (the approval does not release the post-closure licence conditions). -/
def definitivelyClosed (approvalDecision finalInspectionDone reportsAnalysed : Bool) : Bool :=
  approvalDecision && finalInspectionDone && reportsAnalysed

/-- Source: DLR 29/2011/A [decreto] art. 75 n.º 3 a), c) (vigor 1900-01-01). Post-closure maintenance lasts for the licence period;
significant negative effects are notified within 48 hours. -/
def postClosureMaintenanceActive (closedAt now : Date) (licencePeriodYears : Nat) : Bool :=
  decide (closedAt ≤ now) && decide (now ≤ addYears closedAt licencePeriodYears)

/-- Source: DLR 29/2011/A [decreto] art. 75 n.º 3 c) (vigor 1900-01-01). Post-closure notification within 48 hours. -/
def postClosureNotifiedInTime (hours : Nat) : Bool := decide (hours ≤ 48)

/-! ## Article 77 -/

/-- Facts about a waste operation, for licensing. -/
structure WasteOperation where
  treatmentNotUnderConcession : Bool   -- incl. hospital waste treatment
  soilDecontamination : Bool
  agriculturalRecovery : Bool
  mobileInstallation : Bool
  collectionAndTransport : Bool
  storageAtProductionSiteUpToOneYear : Bool
  biomassEnergyRecovery : Bool
  greenComposting : Bool

/-- Source: DLR 29/2011/A [decreto] art. 77 n.º 5 (vigor 1900-01-01). Operations not subject to licensing. -/
def licensingExcluded (o : WasteOperation) : Bool :=
  o.collectionAndTransport || o.storageAtProductionSiteUpToOneYear || o.biomassEnergyRecovery || o.greenComposting

/-- Source: DLR 29/2011/A [decreto] art. 77 n.º 1 and 4 (vigor 1900-01-01). Subject to licensing: treatment not under concession, soil
decontamination, agricultural recovery, mobile operations; unless excluded by n.º 5. -/
def subjectToLicensing (o : WasteOperation) : Bool :=
  !licensingExcluded o &&
  (o.treatmentNotUnderConcession || o.soilDecontamination || o.agriculturalRecovery || o.mobileInstallation)

/-- Source: DLR 29/2011/A [decreto] art. 77 n.º 3 (vigor 1900-01-01). A change triggers a new licensing procedure if it may have harmful and
significant effects, or reaches the thresholds of annexes I-III of DLR 30/2010/A by itself, or (project not subject to impact
assessment) reaches them cumulatively with the existing installation. -/
def newProcedureRequired (change : Bool) (likelyHarmfulSignificant reachesThresholdsAlone previouslyAssessed
    reachesThresholdsCumulatively : Bool) : Bool :=
  change && (likelyHarmfulSignificant || reachesThresholdsAlone || (!previouslyAssessed && reachesThresholdsCumulatively))

/-! ## Article 78 -/

/-- Source: DLR 29/2011/A [decreto] art. 78 n.º 1 g) (vigor 1900-01-01). Recovery of non-hazardous waste by the producer, on the production site
or at another installation of the same producer on the same island. -/
def producerRecoveryDispensed (nonHazardous byProducer onSite otherInstallationSameProducer sameIsland : Bool) : Bool :=
  nonHazardous && byProducer && (onSite || (otherInstallationSameProducer && sameIsland))

/-- Source: DLR 29/2011/A [decreto] art. 78 n.º 1 a)-f) (vigor 1900-01-01). Construction-waste related dispensations: storage on site during the
works, sorting/fragmentation on site, reincorporation in the original process, tests, use in works, use of non-hazardous soils and rocks. -/
def cdwDispensed (storageOnSiteDuringWorks sortingOnSite reincorporationOriginalProcess prospectiveTests useInWorks
    soilsNonHazardousForRestoration : Bool) : Bool :=
  storageOnSiteDuringWorks || sortingOnSite || reincorporationOriginalProcess || prospectiveTests || useInWorks ||
  soilsNonHazardousForRestoration

/-- Source: DLR 29/2011/A [decreto] art. 78 n.º 2 and 3 (vigor 1900-01-01). Disposal of non-hazardous waste by the producer on site is dispensed
only if a portaria sets norms and types and quantities for it; it requires prior communication and safe operation. -/
def disposalDispensed (nonHazardous byProducerOnSite coveredByPortaria safeOperation priorCommunication : Bool) : Bool :=
  nonHazardous && byProducerOnSite && coveredByPortaria && safeOperation && priorCommunication

/-- Source: DLR 29/2011/A [decreto] art. 78 n.º 4 and 5 (vigor 1900-01-01). Operations may start after 15 elapsed days from the prior communication,
unless liminarily rejected (a rejection issued within 10 days). -/
def mayStartAfterCommunication (elapsedDays : Nat) (rejectionDay : Option Nat) : Bool :=
  decide (15 ≤ elapsedDays) && (match rejectionDay with | none => true | some _ => false)

/-- Source: DLR 29/2011/A [decreto] art. 78 n.º 5 (vigor 1900-01-01). Liminar rejection within 10 days of reception. -/
def rejectionInTime (daysAfterReception : Nat) : Bool := decide (daysAfterReception ≤ 10)

/-- The window for liminar rejection (10 days) closes before the operator may start (15 days). -/
theorem rejection_window_before_start (d e : Nat) (h : rejectionInTime d = true) (he : 15 ≤ e) : d < e := by
  simp [rejectionInTime] at h; omega

/-- Source: DLR 29/2011/A [decreto] art. 78 n.º 6 and 7 (vigor 1900-01-01). Exceptional dispensation by despacho of the head of the environmental authority,
on request of judicial, police, inspection or other competent public bodies, for reasons of public order or health, for disposal of non-hazardous
waste; the decision fixes the terms. -/
def exceptionalDispensation (requestedByCompetentBody publicOrderOrHealthReason nonHazardousDisposal despachoByHead
    termsFixed : Bool) : Bool :=
  requestedByCompetentBody && publicOrderOrHealthReason && nonHazardousDisposal && despachoByHead && termsFixed

/-! ## Article 81 -/

/-- Source: DLR 29/2011/A [decreto] art. 81 (vigor 1900-01-01). The binding opinion replacing industrial licensing is due 30 days after the request. -/
def bindingOpinionDue (request : Date) : Date := request.addDays 30

/-! ## Article 86 -/

/-- Landfill class for the capital requirement. -/
inductive LandfillClass where
  | inert | nonHazardous | hazardous
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 86 n.º 1 b) (vigor 1900-01-01). Minimum paid-up share capital in cents: 50 000 EUR for inert landfills, 200 000 EUR otherwise. -/
def minShareCapital : LandfillClass → Cents
  | .inert => 5000000
  | .nonHazardous => 20000000
  | .hazardous => 20000000

/-- Source: DLR 29/2011/A [decreto] art. 86 n.º 1 and 2 (vigor 1900-01-01). Requirements a)-e) are cumulative (capital not below the minimum, own funds not below
20 % of the global investment); multimunicipal/municipal system managers and operators of a captive landfill are exempt. -/
def applicantEligible (cls : LandfillClass) (legallyConstituted technicallyCapable economicallyCapable : Bool)
    (paidUpCapital ownFunds investment : Cents) (multiOrMunicipalSystem captiveLandfillSameProducer : Bool) : Bool :=
  multiOrMunicipalSystem || captiveLandfillSameProducer ||
  (legallyConstituted && decide (minShareCapital cls ≤ paidUpCapital) &&
   decide (20 * investment ≤ 100 * ownFunds) && technicallyCapable && economicallyCapable)

theorem capital_thresholds_ordered : minShareCapital .inert < minShareCapital .nonHazardous ∧
    minShareCapital .nonHazardous = minShareCapital .hazardous := by decide

/-- A paid-up capital of exactly the minimum qualifies, one cent less does not. -/
theorem capital_boundary :
    applicantEligible .inert true true true 5000000 0 0 false false = true ∧
    applicantEligible .inert true true true 4999999 0 0 false false = false := by decide

/-! ## Articles 87 and 88 -/

/-- Source: DLR 29/2011/A [decreto] art. 87 n.º 3 (vigor 1900-01-01). The conformity notice is due 10 days after the initial request or after added elements. -/
def conformityNoticeDue (received : Date) : Date := received.addDays 10

/-- Source: DLR 29/2011/A [decreto] art. 87 n.º 2 (vigor 1900-01-01). Non-conforming application: a request for complementary elements (once only),
or liminar rejection if the defect cannot be cured. -/
inductive NonConformityAction where
  | requestElements | rejectLiminarily
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 87 n.º 2 a), b) (vigor 1900-01-01). Choice when the application is not conforming: reject if the defect is incurable; request
elements only if none was requested before ("por uma unica vez"). -/
def nonConformityAction (curable alreadyRequestedOnce : Bool) : NonConformityAction :=
  if curable && !alreadyRequestedOnce then .requestElements else .rejectLiminarily

/-- Source: DLR 29/2011/A [decreto] art. 88 n.º 5 (vigor 1900-01-01). Consulted bodies answer within 20 days of receiving the file; silence counts as a favourable opinion. -/
def opinionOutcome (responseDay : Option Nat) (favourable : Bool) : Bool :=
  match responseDay with
  | none => true
  | some d => if d ≤ 20 then favourable else true

/-- Source: DLR 29/2011/A [decreto] art. 88 n.º 3 (vigor 1900-01-01). Hospital waste licensing needs the binding opinion of the competent health department
(human or animal health according to the waste's origin). -/
def hospitalLicensingOpinionOk (hospitalWaste : Bool) (responseDay : Option Nat) (favourable : Bool) : Bool :=
  !hospitalWaste || opinionOutcome responseDay favourable

theorem silence_is_consent : opinionOutcome none false = true ∧ opinionOutcome (some 21) false = true ∧
    opinionOutcome (some 20) false = false := by decide

/-! ## Articles 89 and 90 -/

/-- Source: DLR 29/2011/A [decreto] art. 89 n.º 1 (vigor 1900-01-01). Decision on approval and installation authorisation due 20 days after the end of the opinion period. -/
def approvalDecisionDue (opinionPeriodEnd : Date) : Date := opinionPeriodEnd.addDays 20

/-- Source: DLR 29/2011/A [decreto] art. 89 n.º 3 and 4 (vigor 1900-01-01). The approval notice is valid two years, three if extended by one year. -/
def approvalValidUntil (notified : Date) (extended : Bool) : Date := addYears notified (if extended then 3 else 2)

/-- Source: DLR 29/2011/A [decreto] art. 89 n.º 4 (vigor 1900-01-01). Extension: requested at least 40 days before expiry, for a reason not attributable to the applicant. -/
def extensionAllowed (request notified : Date) (reasonNotAttributable : Bool) : Bool :=
  atLeastDaysBefore request (addYears notified 2) 40 && reasonNotAttributable

/-- Source: DLR 29/2011/A [decreto] art. 89 n.º 5 (vigor 1900-01-01). The procedure is extinguished if no vistoria is requested within the validity. -/
def procedureExtinguished (notified : Date) (extended : Bool) (vistoriaRequest : Option Date) : Bool :=
  match vistoriaRequest with
  | none => true
  | some r => decide (approvalValidUntil notified extended < r)

/-- Source: DLR 29/2011/A [decreto] art. 90 n.º 1 (vigor 1900-01-01). The vistoria request is made at least 40 days before the planned start. -/
def vistoriaRequestInTime (request plannedStart : Date) : Bool := atLeastDaysBefore request plannedStart 40

/-- Source: DLR 29/2011/A [decreto] art. 90 n.º 4 (vigor 1900-01-01). The vistoria is held within 30 days of the request; the applicant is notified at least 10 days before. -/
def vistoriaScheduleOk (request notice vistoria : Date) : Bool :=
  decide (vistoria.toDays ≤ request.toDays + 30) && atLeastDaysBefore notice vistoria 10

/-- Source: DLR 29/2011/A [decreto] art. 90 n.º 6 (vigor 1900-01-01). Non-conformity: authority notifies within 5 days, corrections within at most 180 days, a new vistoria requested by then. -/
def correctionStepsOk (notifiedAfterDays : Nat) (correctionDays : Nat) (newRequestDaysAfterNotice : Nat) : Bool :=
  decide (notifiedAfterDays ≤ 5) && decide (correctionDays ≤ 180) && decide (newRequestDaysAfterNotice ≤ 180)

/-- Source: DLR 29/2011/A [decreto] art. 90 n.º 7 (vigor 1900-01-01). If the vistoria is not held within 30 days, the installation is deemed conforming. -/
def vistoriaConforming (heldOnDay : Option Nat) (conforms : Bool) : Bool :=
  match heldOnDay with
  | none => true
  | some d => if d ≤ 30 then conforms else true

/-- The 40 days of lead time in art. 90 n.º 1 equal the 30-day vistoria deadline plus the 10-day alvara deadline of art. 91 n.º 2:
for an ordinary operation a request made 40 days ahead leaves the authority time to hold the vistoria and issue the alvara by the planned start. -/
theorem lead_time_covers_ordinary_licence (request start : Date) (h : vistoriaRequestInTime request start = true) :
    request.toDays + 30 + 10 ≤ start.toDays := by
  simp [vistoriaRequestInTime, atLeastDaysBefore] at h; omega

/-- For a landfill the same 40 days are not enough: 30 (vistoria) + 15 (guarantee, art. 92 n.º 1) + 10 (alvara counted from the guarantee,
art. 91 n.º 3) is 55 days, so the maximum legal times can overrun a planned start 40 days ahead. -/
theorem landfill_path_exceeds_lead_time : 30 + 15 + 10 > 40 := by decide

/-! ## Article 91 -/

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 1 (vigor 1900-01-01). Licence granted if the vistoria record favours the start of operation. -/
def licenceGranted (vistoriaFavourable : Bool) : Bool := vistoriaFavourable

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 2 (vigor 1900-01-01). Final decision and alvara within 10 days of the vistoria. -/
def alvaraDueOrdinary (vistoria : Date) : Date := vistoria.addDays 10

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 3 (vigor 1900-01-01). For landfills the 10 days run from the later of the provision of the guarantee and the subscription of the insurance. -/
def alvaraDueLandfill (guarantee insurance : Date) : Date :=
  if guarantee ≤ insurance then insurance.addDays 10 else guarantee.addDays 10

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 4 a)-l) (vigor 1900-01-01). Mandatory content of the alvara, each item a flag. -/
structure AlvaraContents where
  holder : Bool
  technicalManagers : Bool
  location : Bool
  installationsAndEquipment : Bool
  operationTypes : Bool
  wasteTypeOriginQuantity : Bool
  technicalRules : Bool
  method : Bool
  safetyMeasures : Bool
  monitoringOperations : Bool
  closureProvisions : Bool
  validityAndRenewal : Bool

def AlvaraContents.complete (a : AlvaraContents) : Bool :=
  a.holder && a.technicalManagers && a.location && a.installationsAndEquipment && a.operationTypes &&
  a.wasteTypeOriginQuantity && a.technicalRules && a.method && a.safetyMeasures && a.monitoringOperations &&
  a.closureProvisions && a.validityAndRenewal

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 4 (vigor 1900-01-01). The alvara carries all twelve items a)-l). -/
def alvaraOrdinaryOk (a : AlvaraContents) : Bool := a.complete

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 5 a)-d) (vigor 1900-01-01). Landfill alvara extra items (classification, maximum capacity, operating conditions and
emergency plans, waste characterisation for the waste tax), each a flag. -/
def alvaraLandfillExtras (classification maxCapacity operatingConditions characterisationForTax : Bool) : Bool :=
  classification && maxCapacity && operatingConditions && characterisationForTax

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 5 e) (vigor 1900-01-01). Annual activity report due by 15 April of the year following the reference year. -/
def annualReportOnTime (referenceYear : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨referenceYear + 1, 4, 15⟩)

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 5 f) (vigor 1900-01-01). Minimum post-closure maintenance period in years: 5 for inert landfills, 30 for the others. -/
def minPostClosureYears : LandfillClass → Nat
  | .inert => 5
  | .nonHazardous => 30
  | .hazardous => 30

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 5 f) (vigor 1900-01-01). The post-closure period fixed in the licence is acceptable if not below the minimum. -/
def postClosurePeriodOk (cls : LandfillClass) (years : Nat) : Bool := decide (minPostClosureYears cls ≤ years)

/-- Source: DLR 29/2011/A [decreto] art. 91 n.º 6 (vigor 1900-01-01). Incineration and co-incineration licences require a high level of energy efficiency for the recovery. -/
def incinerationConditionOk (incinerationOrCoIncineration highEnergyEfficiency : Bool) : Bool :=
  !incinerationOrCoIncineration || highEnergyEfficiency

/-- Landfill case: the alvara deadline is ten days after the later of the two dates. -/
theorem landfill_alvara_is_later_plus_10 (g i : Date) (h : g ≤ i) : alvaraDueLandfill g i = i.addDays 10 := by
  simp [alvaraDueLandfill, h]

/-! ## Articles 92 and 93 -/

/-- Source: DLR 29/2011/A [decreto] art. 92 n.º 1 (vigor 1900-01-01). The operator provides the guarantee within 15 days of the last vistoria. -/
def guaranteeDue (lastVistoria : Date) : Date := lastVistoria.addDays 15

/-- Source: DLR 29/2011/A [decreto] art. 92 n.º 2 (vigor 1900-01-01). Minimum value: 10 % of the global investment (non-strict). -/
def guaranteeAmountOk (guarantee investment : Cents) : Bool := decide (10 * investment ≤ 100 * guarantee)

/-- Source: DLR 29/2011/A [decreto] art. 92 n.º 3 (vigor 1900-01-01). Contracted with an institution authorised in the EU/EEA; autonomous, unconditional, irrevocable, callable on first demand,
payable within three days. -/
def guaranteeTermsOk (euOrEeaInstitution autonomous unconditional irrevocable firstDemand : Bool) (payableInDays : Nat) : Bool :=
  euOrEeaInstitution && autonomous && unconditional && irrevocable && firstDemand && decide (payableInDays ≤ 3)

/-- Source: DLR 29/2011/A [decreto] art. 92 n.º 6 (vigor 1900-01-01). Multimunicipal concessionaires with a concession guarantee are exempt provided it is amended to meet all the requirements. -/
def guaranteeExempt (multimunicipalConcessionaire hasConcessionGuarantee amendedToMeetRequirements : Bool) : Bool :=
  multimunicipalConcessionaire && hasConcessionGuarantee && amendedToMeetRequirements

/-- Source: DLR 29/2011/A [decreto] art. 92 n.º 4 (vigor 1900-01-01). After a total or partial execution the operator must still prove reinforcement or a new guarantee. -/
def mustReinforce (guaranteeExecuted : Bool) : Bool := guaranteeExecuted

/-- Source: DLR 29/2011/A [decreto] art. 93 n.º 1 (vigor 1900-01-01). Lowest percentage of the initial guarantee the operator may ask for: 75 % after two years of operation, 50 % after five,
15 % after closure and landscape recovery, 0 % (cancellation) after the minimum post-closure period. -/
def reducedPercent (yearsOfOperation : Nat) (closureAndRecoveryDone postClosureMinimumElapsed : Bool) : Nat :=
  if postClosureMinimumElapsed then 0
  else if closureAndRecoveryDone then 15
  else if 5 ≤ yearsOfOperation then 50
  else if 2 ≤ yearsOfOperation then 75
  else 100

theorem reduction_antitone_in_years (c p : Bool) {a b : Nat} (h : a ≤ b) :
    reducedPercent b c p ≤ reducedPercent a c p := by
  unfold reducedPercent
  repeat' split
  all_goals omega

/-- Source: DLR 29/2011/A [decreto] art. 93 n.º 2 and 3 (vigor 1900-01-01). Reductions and cancellation require a prior vistoria within 30 days of the request; the decision is notified within 15 days of
the vistoria (day numbers, e.g. `Date.toDays`). -/
def reductionDecisionLatestDay (_requestDay vistoriaDay : Nat) : Nat := vistoriaDay + 15

/-- Worst case from request to notified decision is 45 days when the vistoria is held in time. -/
theorem reduction_decision_within_45 (requestDay v : Nat) (h : v ≤ requestDay + 30) :
    reductionDecisionLatestDay requestDay v ≤ requestDay + 45 := by
  unfold reductionDecisionLatestDay; omega

/-! ## Articles 95 and 96 -/

/-- Source: DLR 29/2011/A [decreto] art. 95 n.º 1 and 4 (vigor 1900-01-01). Provisional licence available for occasional or urgent situations that are non-permanent or whose waste does not come from the
normal productive activity, when immediate pursuit is of relevant public interest recognised by urgent despacho. -/
def provisionalLicenceAvailable (occasional urgent nonPermanent abnormalOrigin relevantPublicInterest recognisedByDespacho : Bool) : Bool :=
  (occasional || urgent) && (nonPermanent || abnormalOrigin) && relevantPublicInterest && recognisedByDespacho

/-- Source: DLR 29/2011/A [decreto] art. 95 n.º 4 (vigor 1900-01-01). The despacho is issued within five days of the application. -/
def despachoInTime (daysAfterApplication : Nat) : Bool := decide (daysAfterApplication ≤ 5)

/-- Source: DLR 29/2011/A [decreto] art. 95 n.º 5 (vigor 1900-01-01). Valid for the time strictly necessary and in any case not beyond one year, with no extension past that. -/
def provisionalValidityOk (issued validUntil : Date) (strictlyNecessary : Bool) : Bool :=
  strictlyNecessary && decide (validUntil ≤ addYears issued 1)

/-- Facts about an operation for the simplified procedure. -/
structure SimplifiedCase where
  storageAtProductionSiteOverOneYear : Bool
  storageAnalogousSiteSameEntityUpToOneYear : Bool
  storageSortingCollectionCentre : Bool
  nonHazardousStorageSortingMechanical : Bool
  experimentalRecovery : Bool
  nonHazardousNonEnergyRecoveryOnSite : Bool
  inertConcreteBituminousRecovery : Bool

/-- Source: DLR 29/2011/A [decreto] art. 96 n.º 1 a)-g) (vigor 1900-01-01). Operations that need a licence issued in the simplified procedure. -/
def simplifiedRegime (c : SimplifiedCase) : Bool :=
  c.storageAtProductionSiteOverOneYear || c.storageAnalogousSiteSameEntityUpToOneYear || c.storageSortingCollectionCentre ||
  c.nonHazardousStorageSortingMechanical || c.experimentalRecovery || c.nonHazardousNonEnergyRecoveryOnSite ||
  c.inertConcreteBituminousRecovery

/-- Storage at the production site is, by duration, either outside licensing (art. 77 n.º 5 b), up to one year) or in the simplified regime (art. 96 n.º 1 a), over one year): never both,
never neither. -/
theorem production_site_storage_partition (start finish : Date) :
    let upToYear := decide (finish ≤ addYears start 1)
    (upToYear = true ↔ licensingExcluded ⟨false, false, false, false, false, upToYear, false, false⟩ = true) ∧
    (upToYear = false ↔ simplifiedRegime ⟨!upToYear, false, false, false, false, false, false⟩ = true) := by
  intro upToYear
  cases h : upToYear <;> simp [licensingExcluded, simplifiedRegime]

/-- Source: DLR 29/2011/A [decreto] art. 96 n.º 1 and 3 (vigor 1900-01-01). Overall period of the simplified procedure: 25 days, suspended for 30 days from the notification of a request for elements. -/
def simplifiedOverallDays (completionRequested : Bool) : Nat := if completionRequested then 25 + 30 else 25

/-- Source: DLR 29/2011/A [decreto] art. 96 n.º 5, 7, 8 (vigor 1900-01-01). Longest sequential path: 10 days to decide conformity, 20 for consulted bodies (if any), 5 for the final decision and alvara. -/
def simplifiedSubDeadlinesTotal (consultation : Bool) : Nat := 10 + (if consultation then 20 else 0) + 5

/-- Finding that depends on the reading: if the 25 days of art. 96 n.º 1 cover the whole procedure,
the path with consultation does not fit in them when each partial period (n.ºs 5, 7 and 8) is used
in full: 35 days; without consultation it does, 15 days. No defect if the partial periods govern the
path with consultation. -/
theorem simplified_consultation_path_exceeds_25 :
    simplifiedSubDeadlinesTotal false ≤ simplifiedOverallDays false ∧
    simplifiedOverallDays false < simplifiedSubDeadlinesTotal true := by decide

/-- Source: DLR 29/2011/A [decreto] art. 96 n.º 4 (vigor 1900-01-01). Rejection if the requested elements are not supplied, or supplied deficiently or insufficiently. -/
def simplifiedRejected (elementsRequested suppliedInFull : Bool) : Bool := elementsRequested && !suppliedInFull

/-- Source: DLR 29/2011/A [decreto] art. 96 n.º 6 (vigor 1900-01-01). After deferral the authority consults at once the competent bodies, notably on territorial planning. -/
def consultationRequired (initialRequestDeferred : Bool) : Bool := initialRequestDeferred

/-! ## Articles 99 and 100 -/

/-- Source: DLR 29/2011/A [decreto] art. 99 n.º 1 (vigor 1900-01-01). Validity as set in the licence, at most five years (provisional licences follow art. 95 instead). -/
def licenceValidityOk (provisional : Bool) (issued validUntil : Date) : Bool :=
  provisional || decide (validUntil ≤ addYears issued 5)

/-- Source: DLR 29/2011/A [decreto] art. 99 n.º 2 (vigor 1900-01-01). Lapse: a) term reached without renewal, b) extinction or insolvency of the holder, c) operation not started within a year of
issue, d) suspension for more than a year. -/
def licenceLapsed (issued validUntil now : Date) (renewed holderExtinctOrInsolvent started : Bool)
    (suspensionStart : Option Date) : Bool :=
  (decide (validUntil < now) && !renewed) || holderExtinctOrInsolvent ||
  (!started && decide (addYears issued 1 < now)) ||
  (match suspensionStart with | none => false | some s => decide (addYears s 1 < now))

/-- Source: DLR 29/2011/A [decreto] art. 99 n.º 3 (vigor 1900-01-01). In the cases c) and d) renewal must be requested under art. 100. -/
def renewalRequiredAfterLapse (lapseC lapseD : Bool) : Bool := lapseC || lapseD

/-- Source: DLR 29/2011/A [decreto] art. 100 n.º 1 (vigor 1900-01-01). The renewal request is submitted up to 120 days before the end of validity with the statement and proof of fee payment. -/
def renewalRequestInTime (request validUntil : Date) (statementOfSameOperation feePaid : Bool) : Bool :=
  atLeastDaysBefore request validUntil 120 && statementOfSameOperation && feePaid

/-- Source: DLR 29/2011/A [decreto] art. 100 n.º 4 (vigor 1900-01-01). Renewal decided within 30 days of the request or of the vistoria (read as the later when one is held); day numbers. -/
def renewalDecisionDueDay (requestDay : Nat) (vistoriaDay : Option Nat) : Nat :=
  match vistoriaDay with
  | none => requestDay + 30
  | some v => (max requestDay v) + 30

/-- With the vistoria held at its own 30-day deadline (art. 90 n.º 4) the renewal decision can come 60 days after the request. -/
theorem renewal_decision_up_to_60_days (requestDay : Nat) :
    renewalDecisionDueDay requestDay (some (requestDay + 30)) = requestDay + 60 := by
  simp [renewalDecisionDueDay]

end Law.Acts.DLR_29_2011_A.P027
