import Law.Common
import Law.Prazos.Counting

/-!
# DLR 29/2011/A (Açores, waste management): licence life-cycle, concession contract, SRIR registration

## Articles formalized
Licence life-cycle: 101 (ex officio review), 102 (review on request), 103 (transfer), 104 (suspension and revocation),
105 (voluntary suspension and cessation), 106 (handing in the alvará).
Concession: 119 (term), 120 (start), 124 (ownership of assets, compensation), 128 (quality certification), 129
(multi-year plans), 132 (tariffs), 136 (supervision duties and reports), 138 (insurance), 140 (suspension of service),
141 and 142 (bank guarantee), 147 (engineering projects), 148 (contractual fines), 155 (redemption).
SRIR: 161 (who must register), 163 (registration), 165 (refusal), 167 (registration maps).

## Modelling choices and readings
* Days are day numbers (`Law.Date.toDays`) and deadlines are plain calendar-day sums; weekend or holiday roll-over is not
  applied (the act does not say that the CC / CPA regime applies; compare `Law.Prazos`). Only art. 163 n.º 3 ("dias úteis")
  uses the business-day counter `Law.Prazos.addC` with the national calendar.
* Facts that the text leaves to the authority's judgment ("adequado", "motivos de interesse público", "valor adequado")
  are `Bool` inputs. Values the text does not give (CPI variation published by SRE Açores, the Código dos Contratos
  Públicos direct-award threshold, the first year of the biennial certificate cycle) are parameters.
* "Até 20 %", "superior a 20 %": strict inequalities are encoded exactly with integers (`100 * novo > 120 * antigo`).
* Indexation by the consumer price index is encoded as a rate in milli-percent applied as `x * (100000 + r) / 100000`
  (integer division, rounding down; the text does not say how to round).
* Art. 102 n.º 4: "no prazo de 30 dias a contar da data de entrada do requerimento de revisão ou da realização da
  vistoria" is read as: from the vistoria when one was carried out, otherwise from the entry of the request.
* Art. 105 n.º 1 a): "não superior a um ano" is read as the end date not after the same day twelve months later.
* Art. 124 n.º 3, art. 132 n.º 4: money amounts are given per unit or in the units the caller chooses; the text fixes no
  quantity.
* Art. 132 n.º 5: "diferença superior a 10 %" is read relative to the forecast quantity.
* Art. 138 n.º 6: the notice is late when given more than 30 days after the termination took effect.
* Art. 165: n.º 1 says the registration "é recusada sempre que" the request is deficient; n.º 3 requires notifying the
  applicant and allowing 10 days to cure. Both are encoded (`art165Literal`, `art165Outcome`) and compared.

## Findings
None: the points that looked like gaps (the cap of 30 years versus excluded delays in art. 119, refusal versus cure in
art. 165) are resolved by the article's own other paragraphs.

## Left out
Art. 101 n.º 1 and 129 n.º 4-5 (funding sources and contract content are descriptive), 103 n.º 1 "transmitted under the
licensed terms" is encoded only as a flag, 136 n.ºs 1-3 (competence, access), 128 n.ºs 4-5 (ERSARA monitoring, optional
stricter control), 124 n.º 2 compensation computed as in n.º 3.
-/

namespace Law.Acts.DLR_29_2011_A.P003

open Law

/-- Increase by more than 20 %: new value strictly above 120 % of the old one, exact in integers. -/
def exceeds20pct (old new : Nat) : Bool := decide (120 * old < 100 * new)

/-- Apply a CPI variation `r` (milli-percent) to an amount, rounding down. -/
def indexed (x : Cents) (r : Rate) : Cents := x * (100000 + r) / 100000

/-! ## Art. 101 -/

/-- Situations of art. 101 n.º 3 in which the licensing entity fixes a deadline. -/
structure Review101Case where
  newLegalProvisionsOrTechnicalNorms : Bool
  needMeasuresForPublicHealthSafetyEnvironment : Bool
  significantChangeOfFactsAtLicensing : Bool

/-- Source: DLR 29/2011/A [decreto] art. 101 n.º 3 (vigor 1900-01-01). The three situations in which the entity fixes a deadline for the measures. -/
def art101DeadlineSituation (c : Review101Case) : Bool :=
  c.newLegalProvisionsOrTechnicalNorms || c.needMeasuresForPublicHealthSafetyEnvironment ||
    c.significantChangeOfFactsAtLicensing

/-- Source: DLR 29/2011/A [decreto] art. 101 n.º 2 (vigor 1900-01-01). The entity may impose measures only by reasoned decision and for unforeseen negative effects that occurred during the operations. -/
def art101MayImpose (unforeseenNegativeEffectsOccurred reasonedDecision : Bool) : Bool :=
  unforeseenNegativeEffectsOccurred && reasonedDecision

/-- Source: DLR 29/2011/A [decreto] art. 101 n.º 4 (vigor 1900-01-01). The hearing period granted to the operator is at most 20 days. -/
def art101HearingPeriodOk (daysGranted : Nat) : Bool := decide (daysGranted ≤ 20)

/-! ## Art. 102 -/

/-- The changes of art. 102 n.º 1. Sizes are before/after (capacity, occupied area, quantity of waste). -/
structure Change102 where
  addsOrChangesOperationType : Bool
  addsOrChangesWasteType : Bool
  capacityOld : Nat
  capacityNew : Nat
  areaOld : Nat
  areaNew : Nat
  quantityOld : Nat
  quantityNew : Nat
  changesMethodsOrEquipment : Bool

/-- Source: DLR 29/2011/A [decreto] art. 102 n.º 1 (vigor 1900-01-01). A review request is required when at least one of a) to f) occurs (increases must exceed 20 %). -/
def art102ReviewRequired (c : Change102) : Bool :=
  c.addsOrChangesOperationType || c.addsOrChangesWasteType ||
  exceeds20pct c.capacityOld c.capacityNew || exceeds20pct c.areaOld c.areaNew ||
  exceeds20pct c.quantityOld c.quantityNew || c.changesMethodsOrEquipment

/-- Source: DLR 29/2011/A [decreto] art. 102 n.º 3 (vigor 1900-01-01). The authority may make approval depend on an inspection; this is the only effect modelled: the inspection day, if any, moves the start of the n.º 4 period. -/
def art102DecisionDeadline (entryDay : Nat) (inspectionDay : Option Nat) : Nat :=
  inspectionDay.getD entryDay + 30

/-- Source: DLR 29/2011/A [decreto] art. 102 n.º 4 (vigor 1900-01-01). The final decision is in time when taken within 30 days of the request or of the inspection. -/
def art102DecisionInTime (entryDay : Nat) (inspectionDay : Option Nat) (decisionDay : Nat) : Bool :=
  decide (decisionDay ≤ art102DecisionDeadline entryDay inspectionDay)

/-- Source: DLR 29/2011/A [decreto] art. 102 n.º 2 (vigor 1900-01-01). The request must include fee receipt and the licence-application elements for the changes, except those still valid from the previous request. -/
def art102RequestComplete (feeProof : Bool) (elementsNeeded : List Bool) : Bool :=
  feeProof && elementsNeeded.all id

/-- exactly 20 % more does not trigger a review, one unit above does. -/
theorem art102_threshold : exceeds20pct 100 120 = false ∧ exceeds20pct 100 121 = true := by decide

/-- an inspection can only postpone the deadline. -/
theorem art102_deadline_inspection_not_earlier (e v : Nat) (h : e ≤ v) :
    art102DecisionDeadline e none ≤ art102DecisionDeadline e (some v) := by
  simp [art102DecisionDeadline]; omega

/-! ## Art. 103 -/

/-- Contents of the joint request for prior authorisation (n.º 2). -/
structure Transfer103 where
  transfereeIdentified : Bool
  landfillRequirementsDocs : Bool
  holderDeclaresWillToTransfer : Bool
  transfereeUndertakingDeclaration : Bool
  technicalResponsibleIdentified : Bool
  guaranteeAndInsuranceDocs : Bool

/-- Source: DLR 29/2011/A [decreto] art. 103 n.º 2 (vigor 1900-01-01). The joint request is complete when a), c), d), e) are present and, for landfill operations, also b) and f). -/
def art103RequestComplete (isLandfill : Bool) (r : Transfer103) : Bool :=
  r.transfereeIdentified && (!isLandfill || r.landfillRequirementsDocs) &&
  r.holderDeclaresWillToTransfer && r.transfereeUndertakingDeclaration &&
  r.technicalResponsibleIdentified && (!isLandfill || r.guaranteeAndInsuranceDocs)

/-- Source: DLR 29/2011/A [decreto] art. 103 n.º 1 (vigor 1900-01-01). Transfer needs prior authorisation and that the transferee runs the operation under the licensed terms. -/
def art103TransferAllowed (priorAuthorisation transfereeKeepsLicensedTerms : Bool) : Bool :=
  priorAuthorisation && transfereeKeepsLicensedTerms

/-- Source: DLR 29/2011/A [decreto] art. 103 n.º 3 (vigor 1900-01-01). The entity decides within 20 days of the request. -/
def art103DecisionInTime (requestDay decisionDay : Nat) : Bool := decide (decisionDay ≤ requestDay + 20)

/-! ## Art. 104 -/

/-- Source: DLR 29/2011/A [decreto] art. 104 n.º 2 (vigor 1900-01-01). The licence is suspended on significant risk (regardless of fault or proof of damage) or when the holder did not comply in time with the conditions imposed in an ex officio review. -/
def art104MustSuspend (significantRisk failedToComplyWithin101Deadline : Bool) : Bool :=
  significantRisk || failedToComplyWithin101Deadline

/-- Source: DLR 29/2011/A [decreto] art. 104 n.º 3 (vigor 1900-01-01). Suspension lasts while the grounds persist; it must be preceded by a hearing of at most 5 days. -/
def art104SuspensionContinues (groundsPersist : Bool) : Bool := groundsPersist

/-- Source: DLR 29/2011/A [decreto] art. 104 n.º 3 (vigor 1900-01-01). Hearing period of the holder is at most 5 days. -/
def art104HearingPeriodOk (daysGranted : Nat) : Bool := decide (daysGranted ≤ 5)

/-- Source: DLR 29/2011/A [decreto] art. 104 n.º 4 (vigor 1900-01-01). Revocation (total or partial) in cases a) to d). -/
def art104MustRevoke (measuresUnfeasible repeatedNonCompliance preventiveMeasuresNotAssuredWithAvoidableEffects
    prohibitedOperation : Bool) : Bool :=
  measuresUnfeasible || repeatedNonCompliance || preventiveMeasuresNotAssuredWithAvoidableEffects || prohibitedOperation

/-! ## Art. 105 -/

/-- Source: DLR 29/2011/A [decreto] art. 105 n.º 1 a) (vigor 1900-01-01). Voluntary suspension: at least 30 days and at most one year (end not after the same day twelve months later). -/
def art105SuspensionPeriodOk (start stop : Date) : Bool :=
  decide (start.toDays + 30 ≤ stop.toDays) && decide (stop ≤ Law.Prazos.addMonths start 12)

/-- Source: DLR 29/2011/A [decreto] art. 105 n.º 1 b) (vigor 1900-01-01). Cessation depends on the entity accepting the renunciation of the licence. -/
def art105CessationAllowed (priorAuthorisation renunciationAccepted : Bool) : Bool :=
  priorAuthorisation && renunciationAccepted

/-- Source: DLR 29/2011/A [decreto] art. 105 n.º 2 (vigor 1900-01-01). The entity may ask for more information within 15 days of the request. -/
def art105SupplementRequestInTime (requestDay askedDay : Nat) : Bool := decide (askedDay ≤ requestDay + 15)

/-- Source: DLR 29/2011/A [decreto] art. 105 n.º 3 (vigor 1900-01-01). The entity decides within 30 days of the request. -/
def art105DecisionInTime (requestDay decisionDay : Nat) : Bool := decide (decisionDay ≤ requestDay + 30)

/-- Source: DLR 29/2011/A [decreto] art. 105 n.º 3 b) (vigor 1900-01-01). For cessation, closure and post-closure maintenance must be assured. -/
def art105CessationCriteria (closureAndAftercareAssured : Bool) : Bool := closureAndAftercareAssured

/-- 29 days of voluntary suspension are too short, 30 are enough. -/
theorem art105_minimum :
    art105SuspensionPeriodOk ⟨2024, 3, 1⟩ ⟨2024, 3, 30⟩ = false ∧
    art105SuspensionPeriodOk ⟨2024, 3, 1⟩ ⟨2024, 3, 31⟩ = true := by decide

/-- A one-year suspension starting on 2024-03-01 may end on 2025-03-01 but not a day later. -/
theorem art105_maximum :
    art105SuspensionPeriodOk ⟨2024, 3, 1⟩ ⟨2025, 3, 1⟩ = true ∧
    art105SuspensionPeriodOk ⟨2024, 3, 1⟩ ⟨2025, 3, 2⟩ = false := by decide

/-! ## Art. 106 -/

/-- Situations in which the alvará must be handed in. -/
inductive Handover106
  | expiryRevocationOrSuspension
  | voluntaryCessationOrSuspension

/-- Source: DLR 29/2011/A [decreto] art. 106 n.º 1 (vigor 1900-01-01). Deadline to hand in the alvará: 10 days from notification (caducidade, revogação, suspensão) or together with the request (voluntary cessation or suspension). -/
def art106HandoverDeadline : Handover106 → (notificationDay requestDay : Nat) → Nat
  | .expiryRevocationOrSuspension, n, _ => n + 10
  | .voluntaryCessationOrSuspension, _, r => r

/-- Source: DLR 29/2011/A [decreto] art. 106 n.º 2 (vigor 1900-01-01). When needed the authority imposes the measures on negative effects and closure within the period it fixes. -/
def art106MustImposeMeasures (measuresNeeded : Bool) : Bool := measuresNeeded

/-! ## Art. 119 -/

/-- Source: DLR 29/2011/A [decreto] art. 119 n.º 2 (vigor 1900-01-01). Maximum contract term in months (30 years). -/
def maxTermMonths : Nat := 360

/-- Source: DLR 29/2011/A [decreto] art. 119 n.º 3 (vigor 1900-01-01). Months counted towards the term: elapsed time since signing less accepted delays. -/
def countedTermMonths (elapsedSinceSigning acceptedDelayMonths : Nat) : Nat :=
  elapsedSinceSigning - acceptedDelayMonths

/-- Source: DLR 29/2011/A [decreto] art. 119 n.º 1 n.º 2 (vigor 1900-01-01). The term counts from signing (construction time included), may not exceed 30 years and may not exceed the time needed to recover and adequately remunerate the investment. -/
def art119TermOk (termMonths recoveryMonths : Nat) : Bool :=
  decide (termMonths ≤ maxTermMonths) && decide (termMonths ≤ recoveryMonths)

/-- Source: DLR 29/2011/A [decreto] art. 119 n.º 3 (vigor 1900-01-01). A delay is excluded from the term only when the grantor accepts it by reasoned order, and it is not attributable to the concessionaire. -/
def art119DelayExcluded (notAttributableToConcessionaire grantorAcceptsByReasonedOrder : Bool) : Bool :=
  notAttributableToConcessionaire && grantorAcceptsByReasonedOrder

/-- Source: DLR 29/2011/A [decreto] art. 119 n.º 4 (vigor 1900-01-01). Extension of the initial term only exceptionally, within an economic-financial rebalancing. -/
def art119ExtensionAllowed (exceptional inRebalancingProcess : Bool) : Bool :=
  exceptional && inRebalancingProcess

/-- With excluded delays, a contract counted at 30 years can actually last longer than 30 years. -/
theorem art119_delays_extend_real_duration :
    ∃ elapsed delays, countedTermMonths elapsed delays ≤ maxTermMonths ∧ maxTermMonths < elapsed :=
  ⟨372, 12, by decide, by decide⟩

/-! ## Art. 120 -/

/-- Source: DLR 29/2011/A [decreto] art. 120 n.º 1 (vigor 1900-01-01). The transition period, from signing to the start of operation, is at most 12 months. -/
def art120TransitionOk (months : Nat) : Bool := decide (months ≤ 12)

/-- Source: DLR 29/2011/A [decreto] art. 120 n.º 2 (vigor 1900-01-01). For responsibilities of the parties the relevant date is the signing date, not the start of operation. -/
def art120ResponsibilityDate (signing _operationStart : Date) : Date := signing

/-! ## Art. 124 -/

/-- Owners of assets of the concession (n.º 1). -/
inductive AssetOwner
  | region | municipality | otherPublicEntity | privateOwner
  deriving DecidableEq

/-- Source: DLR 29/2011/A [decreto] art. 124 n.º 1 (vigor 1900-01-01). At the end of the concession, assets assigned to it and not owned by the Region, municipalities or other public entities revert free of charge to the Region (subject to n.º 2 and 3). -/
def art124RevertsToRegion (owner : AssetOwner) (assignedByContract : Bool) : Bool :=
  assignedByContract && decide (owner = .privateOwner)

/-- Source: DLR 29/2011/A [decreto] art. 124 n.º 2 (vigor 1900-01-01). For urban waste the municipalities (association or all users) may take the assets by an option exercised in the 18 months before the end, paying the n.º 3 indemnity, with the grantor's approval. -/
def art124MunicipalOptionValid (urbanWaste : Bool) (monthsBeforeEnd : Nat) (indemnityPaid grantorApproves : Bool) : Bool :=
  urbanWaste && decide (monthsBeforeEnd ≤ 18) && indemnityPaid && grantorApproves

/-- An expansion, modernisation or diversification investment at the end of the concession. -/
structure Investment124 where
  unforeseeableInContract : Bool
  atConcessionaireCost : Bool
  approvedOrImposedByGrantor : Bool
  fullyAmortised : Bool
  /-- book value corrected for monetary depreciation, net of fiscal amortisation -/
  correctedNetBookValue : Cents

/-- Source: DLR 29/2011/A [decreto] art. 124 n.º 3 (vigor 1900-01-01). A new investment gives right to indemnity when unforeseeable, at the concessionaire's cost, approved or imposed by the grantor, and not fully amortised. -/
def art124Eligible (i : Investment124) : Bool :=
  i.unforeseeableInContract && i.atConcessionaireCost && i.approvedOrImposedByGrantor && !i.fullyAmortised

/-- Source: DLR 29/2011/A [decreto] art. 124 n.º 3 (vigor 1900-01-01). Indemnity: sum of the corrected net book values of the eligible investments. -/
def art124Indemnity (is : List Investment124) : Cents :=
  (is.filter art124Eligible).foldl (fun s i => s + i.correctedNetBookValue) 0

/-- Fully amortised investments never raise the indemnity. -/
theorem art124_fully_amortised_nothing (i : Investment124) (h : i.fullyAmortised = true) :
    art124Indemnity [i] = 0 := by
  simp [art124Indemnity, art124Eligible, h]

/-! ## Art. 128 -/

/-- Source: DLR 29/2011/A [decreto] art. 128 n.º 1 (vigor 1900-01-01). Certification (at least NP EN ISO 9001, covering all concessioned services) within the first two years of operation. -/
def art128CertificationOk (monthsSinceOperationStart : Nat) (certified coversAllServices : Bool) (stdIsoOrBetter : Bool) : Bool :=
  decide (monthsSinceOperationStart ≤ 24) && certified && coversAllServices && stdIsoOrBetter

/-- Years in which the certificate copy is sent: every second year counted from `firstYear` (the text does not fix it). -/
def art128ProofYear (firstYear year : Nat) : Bool := decide (firstYear ≤ year) && decide ((year - firstYear) % 2 = 0)

/-- Source: DLR 29/2011/A [decreto] art. 128 n.º 2 (vigor 1900-01-01). Copy of the latest certificate sent every two years, in January of the year concerned. -/
def art128ProofSentOk (firstYear : Nat) (sent : Date) : Bool :=
  art128ProofYear firstYear sent.y && decide (sent.m = 1)

/-- Source: DLR 29/2011/A [decreto] art. 128 n.º 3 (vigor 1900-01-01). A certificate is accepted if conforming to NP EN ISO 9001 and granted by a body accredited by IPAC or by an MLA (EA/IAF) signatory. -/
def art128CertificateAccepted (conformsToIso9001 accreditedByIpac accreditedByMlaSignatory : Bool) : Bool :=
  conformsToIso9001 && (accreditedByIpac || accreditedByMlaSignatory)

/-! ## Art. 129 -/

/-- Required contents of each plan (n.º 3 a) to h)). -/
structure Plan129 where
  objectives : Bool
  worksActionsEquipment : Bool
  characterisation : Bool
  financingPlan : Bool
  investmentPlan : Bool
  operationPlan : Bool
  maintenancePlan : Bool
  safetyPlan : Bool

/-- Source: DLR 29/2011/A [decreto] art. 129 n.º 3 (vigor 1900-01-01). A plan must contain at least all eight items. -/
def art129ContentComplete (p : Plan129) : Bool :=
  p.objectives && p.worksActionsEquipment && p.characterisation && p.financingPlan &&
  p.investmentPlan && p.operationPlan && p.maintenancePlan && p.safetyPlan

/-- Source: DLR 29/2011/A [decreto] art. 129 n.º 2 (vigor 1900-01-01). A plan is made for five years, approved, and certified by an auditor accepted by the grantor, including later changes. -/
def art129PlanValid (periodYears : Nat) (approved certifiedByAcceptedAuditor : Bool) (p : Plan129) : Bool :=
  decide (periodYears = 5) && approved && certifiedByAcceptedAuditor && art129ContentComplete p

/-! ## Art. 132 -/

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 1 (vigor 1900-01-01). A tariff change always needs the grantor's approval after the prior opinion of ERSARA. -/
def art132ChangeApproved (grantorApproval ersaraPriorOpinion : Bool) : Bool := grantorApproval && ersaraPriorOpinion

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 2 (vigor 1900-01-01). The tariff project goes with the annual budget, submitted by the end of September of the previous year, with an auditor's opinion. -/
def art132SubmissionOk (submitted : Date) (taxYear : Nat) (auditorOpinion : Bool) : Bool :=
  decide (submitted ≤ ⟨taxYear - 1, 9, 30⟩) && auditorOpinion

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 3 (vigor 1900-01-01). The grantor pronounces itself within 60 days. -/
def art132ResponseInTime (submittedDay responseDay : Nat) : Bool := decide (responseDay ≤ submittedDay + 60)

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 4 (vigor 1900-01-01). Concessionaire keeps 50 % of the productivity gain per unit (forecast minus actual average unit cost, when positive); result in hundredths of a cent. -/
def art132ProductivityShare (forecastUnitCost actualUnitCost : Cents) : Int :=
  50 * max 0 (forecastUnitCost - actualUnitCost)

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 5 (vigor 1900-01-01). A year-end tariff adjustment is due when delivered quantity differs from the forecast by more than 10 % of the forecast. -/
def art132AdjustmentDue (forecast actual : Nat) : Bool :=
  decide (10 * ((forecast : Int) - actual).natAbs > forecast)

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 6 (vigor 1900-01-01). Contract tariffs may be reviewed once at the start of operation under the same rules. -/
def art132FirstReviewAllowed (atOperationStart alreadyReviewed : Bool) : Bool := atOperationStart && !alreadyReviewed

/-- No share is due when the actual cost is not below the forecast, and never more than half the forecast cost. -/
theorem art132_share_bounds (f a : Int) (hf : 0 ≤ f) (ha : 0 ≤ a) :
    (f ≤ a → art132ProductivityShare f a = 0) ∧ art132ProductivityShare f a ≤ 50 * f := by
  unfold art132ProductivityShare; refine ⟨fun h => ?_, ?_⟩ <;> omega

/-- A deviation of exactly 10 % does not trigger an adjustment. -/
theorem art132_ten_percent : art132AdjustmentDue 1000 900 = false ∧ art132AdjustmentDue 1000 899 = true := by decide

/-! ## Art. 136 -/

/-- Source: DLR 29/2011/A [decreto] art. 136 n.º 4 a) (vigor 1900-01-01). The audit programme for the next year is sent in the last quarter of the year (October to December). -/
def art136AuditProgrammeOk (sent : Date) : Bool := decide (10 ≤ sent.m) && decide (sent.m ≤ 12)

/-- Source: DLR 29/2011/A [decreto] art. 136 n.º 4 b) (vigor 1900-01-01). Accounting documents are sent by the end of the first semester of the following year, certified by an auditor accepted by the grantor. -/
def art136AccountsOk (financialYear : Nat) (sent : Date) (certifiedByAcceptedAuditor : Bool) : Bool :=
  decide (sent ≤ ⟨financialYear + 1, 6, 30⟩) && certifiedByAcceptedAuditor

/-- Source: DLR 29/2011/A [decreto] art. 136 n.º 4 (vigor 1900-01-01). Reports go to the grantor and to ERSARA at the same time. -/
def art136SimultaneousSend (toGrantor toErsara : Date) : Bool := decide (toGrantor = toErsara)

/-- Source: DLR 29/2011/A [decreto] art. 136 n.º 5 (vigor 1900-01-01). The grantor may delegate its powers to a technically qualified public entity. -/
def art136CanDelegateTo (isPublicEntity technicallyQualified : Bool) : Bool := isPublicEntity && technicallyQualified

/-! ## Art. 138 -/

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 2 (vigor 1900-01-01). Proof of a valid policy is given to the grantor until 31 January of each year. -/
def art138ProofInTime (proof : Date) (year : Nat) : Bool := decide (proof ≤ ⟨year, 1, 31⟩)

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 3 (vigor 1900-01-01). Minimum capital per annuity, automatically updated on 31 March by the CPI of the previous civil year (without housing). -/
def art138UpdatedMinimumCapital (minimum : Cents) (cpiMilliPercent : Rate) : Cents := indexed minimum cpiMilliPercent

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 4 (vigor 1900-01-01). Cover applies to claims for accidents during the policy, if claimed within two years after occurrence. -/
def art138ClaimCovered (occurrence claim policyStart policyEnd : Date) : Bool :=
  decide (policyStart ≤ occurrence) && decide (occurrence ≤ policyEnd) &&
  decide (claim ≤ Law.Prazos.addMonths occurrence 24)

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 5 (vigor 1900-01-01). A deductible may exist but cannot be set up against injured third parties. -/
def art138DeductibleAgainstThirdParties : Bool := false

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 6 (vigor 1900-01-01). On termination the insurer informs the grantor within 30 days after it took effect; otherwise the termination cannot be set up against third parties. -/
def art138TerminationOpposable (effectDay noticeDay : Nat) : Bool := decide (noticeDay ≤ effectDay + 30)

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 1 (vigor 1900-01-01). The concessionaire must have its civil liability covered by insurance. -/
def art138Compliant (hasInsurance : Bool) : Bool := hasInsurance

/-! ## Art. 140 -/

/-- Source: DLR 29/2011/A [decreto] art. 140 n.º 1 n.º 2 (vigor 1900-01-01). Service may be suspended to a user in arrears for more than 120 days, with the grantor's approval, until the debt is paid. -/
def art140MaySuspend (daysInArrears : Nat) (grantorApproved debtPaid : Bool) : Bool :=
  decide (120 < daysInArrears) && grantorApproved && !debtPaid

/-- 120 days of arrears are not enough, 121 are. -/
theorem art140_boundary : art140MaySuspend 120 true false = false ∧ art140MaySuspend 121 true false = true := by decide

/-! ## Art. 141 -/

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 6 a) (vigor 1900-01-01). Minimum value of the guarantee: 5 % of the global planned investment. -/
def art141MinGuarantee (investment guarantee : Cents) : Bool := decide (5 * investment ≤ 100 * guarantee)

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 6 b) (vigor 1900-01-01). The guarantee is autonomous, unconditional, irrevocable, callable on first demand and payable within five days of the call. -/
def art141GuaranteeTermsOk (autonomous unconditional irrevocable firstDemand : Bool) (payDays : Nat) : Bool :=
  autonomous && unconditional && irrevocable && firstDemand && decide (payDays ≤ 5)

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 6 (vigor 1900-01-01). Bank guarantee by an institution authorised by Banco de Portugal naming the Região Autónoma dos Açores as beneficiary. -/
def art141IssuerOk (authorisedByBdP beneficiaryIsRegion : Bool) : Bool := authorisedByBdP && beneficiaryIsRegion

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 2 (vigor 1900-01-01). The guarantee may be called without court decision, by order of the grantor, if fines are unpaid or contested. -/
def art141MayCall (finesUnpaidOrContested grantorOrder : Bool) : Bool := finesUnpaidOrContested && grantorOrder

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 3 (vigor 1900-01-01). The guarantee is given for successive periods of five years. -/
def art141PeriodYears : Nat := 5

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 7 (vigor 1900-01-01). Value updated in the first quarter of each year by the CPI of the previous year. -/
def art141UpdatedValue (value : Cents) (cpiMilliPercent : Rate) : Cents := indexed value cpiMilliPercent

/-- 5 % of 1,000,000.00 euro is the minimum, one cent below is not enough. -/
theorem art141_boundary : art141MinGuarantee 100000000 5000000 = true ∧ art141MinGuarantee 100000000 4999999 = false := by decide

/-- A non-negative CPI never lowers the guarantee or the fine ceiling. -/
theorem indexed_mono (x r : Int) (hx : 0 ≤ x) (hr : 0 ≤ r) : x ≤ indexed x r := by
  unfold indexed
  apply Int.le_ediv_of_mul_le (by decide)
  have : x * 100000 ≤ x * (100000 + r) := Int.mul_le_mul_of_nonneg_left (by omega) hx
  omega

/-! ## Art. 142 -/

/-- Source: DLR 29/2011/A [decreto] art. 142 n.º 1 (vigor 1900-01-01). After calling (part of) the guarantee, the holder proves reinforcement or a new guarantee within 60 days of notification. -/
def art142ReinforcementInTime (notificationDay proofDay : Nat) : Bool := decide (proofDay ≤ notificationDay + 60)

/-- Source: DLR 29/2011/A [decreto] art. 142 n.º 2 (vigor 1900-01-01). The guarantee is cancelled only after definitive end of the concessioned activity, verified compliance, and written notice from the environmental authority. -/
def art142MayCancel (definitiveCessation obligationsVerified writtenNotice : Bool) : Bool :=
  definitiveCessation && obligationsVerified && writtenNotice

/-- Source: DLR 29/2011/A [decreto] art. 142 n.º 3 (vigor 1900-01-01). All costs of the guarantee are borne by the holder. -/
def art142CostsBorneByHolder : Bool := true

/-! ## Art. 147 -/

/-- Source: DLR 29/2011/A [decreto] art. 147 n.º 2 n.º 3 (vigor 1900-01-01). Prior approval of the grantor, after binding opinion of ERSARA, when the value exceeds the Código dos Contratos Públicos threshold for direct award of public works (parameter). -/
def art147ApprovalRequired (projectValue directAwardThreshold : Cents) : Bool := decide (directAwardThreshold < projectValue)

/-- Source: DLR 29/2011/A [decreto] art. 147 n.º 2 (vigor 1900-01-01). The project may proceed when no approval is required, or approval and binding opinion exist. -/
def art147MayProceed (projectValue directAwardThreshold : Cents) (grantorApproval ersaraBindingOpinion : Bool) : Bool :=
  !art147ApprovalRequired projectValue directAwardThreshold || (grantorApproval && ersaraBindingOpinion)

/-- Source: DLR 29/2011/A [decreto] art. 147 n.º 4 n.º 5 (vigor 1900-01-01). Building and demolition works pursuing the concession object need no municipal licence, but a binding opinion of the municipality given within 20 days. -/
def art147MunicipalLicenceNeeded (pursuesConcessionObject : Bool) : Bool := !pursuesConcessionObject

/-- Source: DLR 29/2011/A [decreto] art. 147 n.º 5 (vigor 1900-01-01). The municipality's binding opinion is due within 20 days. -/
def art147MunicipalOpinionInTime (requestDay opinionDay : Nat) : Bool := decide (opinionDay ≤ requestDay + 20)

/-! ## Art. 148 -/

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 1 (vigor 1900-01-01). Contractual fines up to 1 000 000 euro (cents) before indexation. -/
def art148BaseMaxFine : Cents := 100000000

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 5 (vigor 1900-01-01). The ceiling is updated each January by the CPI (without housing) of the previous year, compounding over the years. -/
def art148MaxFine : List Rate → Cents
  | [] => art148BaseMaxFine
  | r :: rs => indexed (art148MaxFine rs) r

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 1 n.º 2 (vigor 1900-01-01). A fine is valid when within the (indexed) ceiling and preceded by a hearing of the concessionaire. -/
def art148FineValid (fine : Cents) (cpiHistory : List Rate) (hearingHeld : Bool) : Bool :=
  decide (0 ≤ fine) && decide (fine ≤ art148MaxFine cpiHistory) && hearingHeld

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 7 (vigor 1900-01-01). A fine unpaid more than 30 days after fixing and notification may be taken from the guarantee. -/
def art148MayTakeFromGuarantee (daysSinceNotification : Nat) (paid : Bool) : Bool :=
  decide (30 < daysSinceNotification) && !paid

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 6 (vigor 1900-01-01). The fines go to ERSARA. -/
def art148RecipientIsErsara : Bool := true

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 4 (vigor 1900-01-01). A fine does not exclude other contractual sanctions or civil, criminal or administrative-offence liability. -/
def art148ExcludesOtherLiability : Bool := false

theorem art148_max_one_year (r : Rate) (hr : 0 ≤ r) : art148BaseMaxFine ≤ art148MaxFine [r] := by
  simp only [art148MaxFine]; exact indexed_mono _ _ (by decide) hr

/-! ## Art. 155 -/

/-- Source: DLR 29/2011/A [decreto] art. 155 n.º 1 (vigor 1900-01-01). Redemption requires public-interest grounds, at least half of the contract term elapsed, and a notice by registered letter with receipt at least one year ahead. -/
def art155RedemptionAllowed (publicInterest : Bool) (elapsedMonths termMonths : Nat) (noticeRegisteredWithReceipt : Bool)
    (noticeMonthsAhead : Nat) : Bool :=
  publicInterest && decide (termMonths ≤ 2 * elapsedMonths) && noticeRegisteredWithReceipt && decide (12 ≤ noticeMonthsAhead)

/-- Source: DLR 29/2011/A [decreto] art. 155 n.º 2 (vigor 1900-01-01). The Region takes possession of the assets after one year from the notice. -/
def art155PossessionAllowed (noticeMonths : Nat) : Bool := decide (12 ≤ noticeMonths)

/-- Source: DLR 29/2011/A [decreto] art. 155 n.º 4 (vigor 1900-01-01). Net book value of tangible assets: corrected cost less fiscal amortisation and non-repayable grants. -/
def art155NetBookValue (correctedCost amortisation grants : Cents) : Cents := correctedCost - amortisation - grants

/-- Source: DLR 29/2011/A [decreto] art. 155 n.º 3 (vigor 1900-01-01). The indemnity is fixed by an independent third party chosen by agreement, with regard to net book value and expected income (both inputs). -/
def art155IndemnityIndependentlyFixed (agreedThirdParty : Bool) : Bool := agreedThirdParty

/-- Source: DLR 29/2011/A [decreto] art. 155 n.º 5 (vigor 1900-01-01). The credit is set off against debts for contractual fines and damages: remaining credit of the concessionaire. -/
def art155RemainingCredit (indemnity debts : Cents) : Cents := max 0 (indemnity - debts)

/-- Source: DLR 29/2011/A [decreto] art. 155 n.º 5 (vigor 1900-01-01). Debt left to the concessionaire after the set-off. -/
def art155RemainingDebt (indemnity debts : Cents) : Cents := max 0 (debts - indemnity)

/-- Set-off preserves the net amount. -/
theorem art155_setoff_net (i d : Int) : art155RemainingCredit i d - art155RemainingDebt i d = i - d := by
  unfold art155RemainingCredit art155RemainingDebt
  show max (0:Int) (i - d) - max (0:Int) (d - i) = i - d
  omega

/-! ## Art. 161 -/

/-- Facts about an establishment relevant to art. 161 n.º 1. -/
structure Establishment161 where
  producesNonUrbanWaste : Bool
  employees : Nat
  producesUrbanWaste : Bool
  /-- daily production averaged over the monthly figures of the last three months -/
  urbanLitresPerDay : Nat
  urbanKgPerDay : Nat
  producesHazardousNonUrban : Bool
  producesHospitalWaste : Bool

/-- Source: DLR 29/2011/A [decreto] art. 161 n.º 1 (vigor 1900-01-01). A producer must register each establishment if any of a) to d): non-urban waste with at least six workers; urban waste above 1100 l or 250 kg per day; hazardous non-urban waste; hospital waste. -/
def art161ProducerMustRegister (e : Establishment161) : Bool :=
  (e.producesNonUrbanWaste && decide (6 ≤ e.employees)) ||
  (e.producesUrbanWaste && (decide (1100 < e.urbanLitresPerDay) || decide (250 < e.urbanKgPerDay))) ||
  e.producesHazardousNonUrban || e.producesHospitalWaste

/-- Entities of art. 161 n.º 2 a) to g). -/
structure Entity161 where
  urbanWasteSystemManager : Bool
  specificFlowSystemManager : Bool
  operatesLicensedInstallation : Bool
  marketOperatorOrImporter : Bool
  transportStorageSortingRecoveryDisposal : Bool
  soilDecontamination : Bool
  regionalOrLocalPublicService : Bool

/-- Source: DLR 29/2011/A [decreto] art. 161 n.º 2 (vigor 1900-01-01). Also subject to registration: any entity of a) to g). -/
def art161EntityMustRegister (e : Entity161) : Bool :=
  e.urbanWasteSystemManager || e.specificFlowSystemManager || e.operatesLicensedInstallation ||
  e.marketOperatorOrImporter || e.transportStorageSortingRecoveryDisposal || e.soilDecontamination ||
  e.regionalOrLocalPublicService

/-- A non-urban producer with five workers and nothing else is not obliged; with six it is. -/
theorem art161_six_workers :
    art161ProducerMustRegister ⟨true, 5, false, 0, 0, false, false⟩ = false ∧
    art161ProducerMustRegister ⟨true, 6, false, 0, 0, false, false⟩ = true := by decide

/-- Exactly 1100 l or 250 kg a day is not enough, one more is. -/
theorem art161_urban_threshold :
    art161ProducerMustRegister ⟨false, 0, true, 1100, 250, false, false⟩ = false ∧
    art161ProducerMustRegister ⟨false, 0, true, 1101, 0, false, false⟩ = true ∧
    art161ProducerMustRegister ⟨false, 0, true, 0, 251, false, false⟩ = true := by decide

/-! ## Art. 163 -/

/-- Source: DLR 29/2011/A [decreto] art. 163 n.º 1 (vigor 1900-01-01). Access to SRIR requires prior registration on the electronic portal. -/
def art163MayAccessSrir (registered : Bool) : Bool := registered

/-- Source: DLR 29/2011/A [decreto] art. 163 n.º 3 (vigor 1900-01-01). Last day to register: 30 business days (national calendar) after the start of the activity, start day excluded. -/
def art163RegistrationDeadline (activityStart : Date) : Nat :=
  Law.Prazos.addC Law.Prazos.pt.biz activityStart.toDays 30

/-- The deadline is at least 30 days after the start. -/
theorem art163_deadline_at_least_30 (d : Date) : d.toDays + 30 ≤ art163RegistrationDeadline d :=
  Law.Prazos.addC_ge _ _ _

/-! ## Art. 165 -/

/-- Outcomes of an application for registration. -/
inductive Outcome165
  | refused | notifyToCure | accepted
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 165 n.º 1 (vigor 1900-01-01). Literal rule: refused whenever deficiently instructed (essential elements missing, n.º 2) or inexact/false. -/
def art165Literal (essentialElementsMissing inexactOrFalse : Bool) : Outcome165 :=
  if essentialElementsMissing || inexactOrFalse then .refused else .accepted

/-- Source: DLR 29/2011/A [decreto] art. 165 n.º 3 (vigor 1900-01-01). With n.º 3: a deficient (but not inexact) application is first notified, with 10 days to cure; refusal follows only if not cured. -/
def art165Outcome (essentialElementsMissing inexactOrFalse curedWithin10Days periodElapsed : Bool) : Outcome165 :=
  if inexactOrFalse then .refused
  else if essentialElementsMissing then
    (if curedWithin10Days then .accepted else if periodElapsed then .refused else .notifyToCure)
  else .accepted

/-- Source: DLR 29/2011/A [decreto] art. 165 n.º 3 (vigor 1900-01-01). Cure period granted to the applicant, in days. -/
def art165CurePeriodDays : Nat := 10

/-- The readings differ exactly when the application is only deficient and not yet refused by the lapse of the period. -/
theorem art165_readings_differ (m i c p : Bool) :
    art165Literal m i ≠ art165Outcome m i c p ↔ (i = false ∧ m = true ∧ (c = true ∨ p = false)) := by
  cases m <;> cases i <;> cases c <;> cases p <;> simp [art165Literal, art165Outcome]

/-! ## Art. 167 -/

/-- Source: DLR 29/2011/A [decreto] art. 167 n.º 2 n.º 3 (vigor 1900-01-01). Managers of urban-waste and specific-flow systems (urban-waste and specific-flow system managers) use the specific maps covering their licensed or authorised activity. -/
def art167UsesSpecificMaps (e : Entity161) : Bool := e.urbanWasteSystemManager || e.specificFlowSystemManager

/-- Source: DLR 29/2011/A [decreto] art. 167 n.º 4 (vigor 1900-01-01). Maps are kept for at least three years; discarding is allowed from the same date three years later. -/
def art167MayDiscard (created today : Date) : Bool := decide (Law.Prazos.addMonths created 36 ≤ today)

/-- Source: DLR 29/2011/A [decreto] art. 167 n.º 1 (vigor 1900-01-01). Registration is the user's responsibility, made by filling in the electronic maps provided by SRIR. -/
def art167UserResponsible (filledOnElectronicMaps : Bool) : Bool := filledOnElectronicMaps

end Law.Acts.DLR_29_2011_A.P003
