import Law.Common
import Law.Prazos.Auxiliares

/-!
# DLR 29/2011/A (Açores, regime geral da gestão de resíduos): licence life-cycle, concession, SRIR registration

## Articles formalized
* 101 (revisão oficiosa): grounds for fixing a deadline, 20-day maximum hearing period.
* 102 (revisão a pedido): when a revision must be requested (changes, strict 20 % thresholds), 30-day decision deadline.
* 103 (transmissão): 20-day decision deadline, required content of the joint request.
* 104 (suspensão e revogação): suspension and revocation grounds, 5-day maximum hearing period.
* 105 (suspensão e cessação voluntárias): suspension from 30 days to one year, 15-day and 30-day deadlines.
* 106 (entrega do alvará): 10 days from notification, or together with the request.
* 119 (prazo da concessão): 30-year ceiling, excluded delays, extension only in rebalancing.
* 120 (início da concessão): transition period of at most 12 months.
* 124 (bens afectos): option window and indemnity eligibility.
* 128 (certificação da qualidade): first two years, January submission.
* 129 (planos plurianuais): five-year validity.
* 132 (tarifas): 30 September submission, 60-day reply, 50 % productivity gain, strict 10 % adjustment trigger.
* 136 (fiscalização): reporting dates.
* 138 (seguro): proof by 31 January, two-year claim window, 30-day notice of termination.
* 140 (suspensão do serviço): more than 120 days, approval needed.
* 141, 142 (caução): 5 % minimum, five-year periods, five-day payment, 60-day replenishment.
* 147 (projectos): approval threshold, 20-day municipal opinion.
* 148 (multas contratuais): ceiling 1 000 000 EUR, indexation, 30-day voluntary payment.
* 155 (resgate): public interest, half the term, one-year notice, one-year possession.
* 161 (inscrição no SRIR): obligation conditions.
* 163 (inscrição): 30 working days.
* 165 (recusa): refusal grounds, 10-day cure.
* 167 (mapas): three-year retention.

## Modelling choices and readings
* Judgment facts ("adequadas", "atendíveis", "motivos de interesse público", "risco significativo") are `Bool` inputs.
* A deadline for an act takes the date of the trigger and the date of the act. The statute sets no
  counting rule.
  - Licensing procedure and the municipal opinion (arts. 102 n.º 4, 103 n.º 3, 105 n.os 2 and 3,
    106 n.º 1, 147 n.º 5 and 165 n.º 3): working days (Código do Procedimento Administrativo,
    art. 87). Other reading: calendar days with the end passed.
  - Concession (arts. 128 n.º 1, 132 n.º 3, 138 n.os 4 and 6, 142 n.º 1 and 148 n.º 7): calendar
    days, months or years, the end passed from a Sunday or holiday (Código Civil, art. 279 e)).
    Other reading: art. 245 brings in the Código dos Contratos Públicos, whose art. 471 n.º 1 d)
    passes the end from a Saturday too.
* The other numbers of days or months are lengths, notices or elapsed times, as `Nat`, and do not
  pass: arts. 101 n.º 4 and 104 n.º 3 (hearing granted), 105 n.º 1 a), 119, 120, 124, 140, 155 and
  167. In art. 163 n.º 3 the elapsed working days are the input.
* Art. 124 n.º 2 "no prazo de 18 meses antes do termo": read as the option being exercisable during the last 18 months
  before the end of the concession (`optionWindowOpen`); the other reading (at least 18 months before) is not
  adopted, the text is ambiguous.
* Art. 147 n.º 2: the Código dos Contratos Públicos ajuste directo threshold is a parameter (not in this act).
* Art. 128 n.º 2 "bienalmente e no mês de Janeiro": a submission is on time if it is in January of a year that is an
  even number of years after the start of operation (`certificateDueYear`).
* Money in integer cents; percentages tested by cross-multiplication so that no rounding is needed.
* Index of consumer prices (arts. 138, 141, 148) is a parameter in milli-percent.
* Arts. 128 n.º 2 (end of January), 132 n.º 2, 136 n.º 4 and 138 n.º 2: a last day on a Sunday or
  holiday passes to the next working day (Código Civil, art. 279 e), `passaFim`).

## Findings
None.

## Left out
Organisational or purely descriptive provisions inside the articles: contents of the plans (129 n.º 3, 4), documents
in 103 n.º 2 beyond presence flags, 136 n.º 1-3 and 5 (competences and access), 141 n.º 4-5 and 8 (content of the
contract and guarantee document), 147 n.º 1 and 3, 148 n.º 2-4 and 6, 155 n.º 3-5 (indemnity set by a third entity),
167 n.º 1-3.
-/

namespace Law.Acts.DLR_29_2011_A.P028

open Law
open Law.Prazos (passaFim addMonths calendario dentroDeDiasUteis)

/-! ## Article 101 -/

/-- Grounds in art. 101 n.º 3 that oblige the licensing entity to fix a deadline for the measures. -/
structure ReviewGrounds where
  newLegalProvisions : Bool
  publicHealthOrEnvironmentMeasures : Bool
  significantChangeOfCircumstances : Bool

/-- Source: DLR 29/2011/A [decreto] art. 101 n.º 3 (vigor 1900-01-01). A deadline must be fixed in any of the
three situations a), b), c). -/
def mustFixDeadline (g : ReviewGrounds) : Bool :=
  g.newLegalProvisions || g.publicHealthOrEnvironmentMeasures || g.significantChangeOfCircumstances

/-- Source: DLR 29/2011/A [decreto] art. 101 n.º 4 (vigor 1900-01-01). The operator's hearing period granted
must be at most 20 days. -/
def hearingPeriodOk101 (days : Nat) : Bool := days ≤ 20

/-! ## Article 102 -/

/-- Changes listed in art. 102 n.º 1; increases are given as old and new values. -/
structure LicenceChange where
  addsOrChangesOperationType : Bool
  addsOrChangesWasteType : Bool
  oldCapacity : Nat
  newCapacity : Nat
  oldArea : Nat
  newArea : Nat
  oldQuantity : Nat
  newQuantity : Nat
  changesMethodsOrEquipment : Bool

/-- "Aumento superior a 20 %": strict; new > 1.2 old, by cross-multiplication. -/
def exceedsTwentyPercent (old new : Nat) : Bool := 100 * new > 120 * old

/-- Source: DLR 29/2011/A [decreto] art. 102 n.º 1 (vigor 1900-01-01). The holder must request revision if at least
one of a) to f) applies (increases over 20 % are strict). -/
def mustRequestRevision (c : LicenceChange) : Bool :=
  c.addsOrChangesOperationType || c.addsOrChangesWasteType
  || exceedsTwentyPercent c.oldCapacity c.newCapacity
  || exceedsTwentyPercent c.oldArea c.newArea
  || exceedsTwentyPercent c.oldQuantity c.newQuantity
  || c.changesMethodsOrEquipment

/-- Source: DLR 29/2011/A [decreto] art. 102 n.º 4 (vigor 1900-01-01). Final decision within 30 days of the request,
or of the inspection when one was required (n.º 3); `start` is that day. -/
def revisionDecisionInTime (start decided : Date) : Bool :=
  dentroDeDiasUteis calendario.biz start 30 decided

/-- 30 calendar days from 2 October 2026 would end on 1 November. -/
example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (revisionDecisionInTime ⟨2026, 10, 2⟩) =
    [true, false] := by
  decide +kernel

/-- An increase of exactly 20 % does not trigger a revision request. -/
theorem exactly_twenty_percent_no_request (old : Nat) :
    exceedsTwentyPercent (5 * old) (6 * old) = false := by
  simp [exceedsTwentyPercent]; omega

/-- Any increase beyond 20 % triggers it. -/
theorem above_twenty_percent_request (old extra : Nat) :
    exceedsTwentyPercent (5 * old) (6 * old + extra + 1) = true := by
  simp [exceedsTwentyPercent]; omega

/-! ## Article 103 -/

/-- Source: DLR 29/2011/A [decreto] art. 103 n.º 3 (vigor 1900-01-01). The licensing entity decides on the transfer
within 20 days. -/
def transferDecisionInTime (requested decided : Date) : Bool :=
  dentroDeDiasUteis calendario.biz requested 20 decided

example : [⟨2026, 11, 2⟩, ⟨2026, 11, 3⟩].map (transferDecisionInTime ⟨2026, 10, 2⟩) =
    [true, false] := by
  decide +kernel

/-- Contents of the joint transfer request (art. 103 n.º 2). -/
structure TransferRequest where
  isJoint : Bool
  transfereeIdentified : Bool
  landfillRequirementsProved : Bool
  transferorDeclaration : Bool
  transfereeDeclaration : Bool
  technicalManagerIdentified : Bool
  guaranteeAndInsuranceProved : Bool

/-- Source: DLR 29/2011/A [decreto] art. 103 n.º 2 (vigor 1900-01-01). Request is complete: b) and f) are required
only for landfill operations (`isLandfill`); a), c), d), e) always. -/
def transferRequestComplete (isLandfill : Bool) (r : TransferRequest) : Bool :=
  r.isJoint && r.transfereeIdentified && (!isLandfill || r.landfillRequirementsProved)
  && r.transferorDeclaration && r.transfereeDeclaration && r.technicalManagerIdentified
  && (!isLandfill || r.guaranteeAndInsuranceProved)

/-- Source: DLR 29/2011/A [decreto] art. 103 n.º 1 (vigor 1900-01-01). Transfer allowed only if the transferee
operates under the licensed terms and prior authorisation was obtained. -/
def transferAllowed (operatesUnderLicensedTerms priorAuthorisation : Bool) : Bool :=
  operatesUnderLicensedTerms && priorAuthorisation

/-! ## Article 104 -/

/-- Source: DLR 29/2011/A [decreto] art. 104 n.º 2 (vigor 1900-01-01). The licence is suspended when there is (or
may be) a significant risk (alínea a), regardless of fault or proof of damage) or the holder did not comply within
the deadline with art. 101 conditions (alínea b). -/
def mustSuspend (significantRisk failedToComplyRevisionInTime : Bool) : Bool :=
  significantRisk || failedToComplyRevisionInTime

/-- Source: DLR 29/2011/A [decreto] art. 104 n.º 3 (vigor 1900-01-01). Hearing of the holder precedes suspension,
for at most five days. -/
def suspensionHearingOk (days : Nat) : Bool := days ≤ 5

/-- Source: DLR 29/2011/A [decreto] art. 104 n.º 4 (vigor 1900-01-01). The licence is revoked (totally or partially)
in any of a) to d). -/
def mustRevoke (measuresInfeasible repeatedNoncompliance avoidableHarmFromNoBAT prohibitedOperation : Bool) : Bool :=
  measuresInfeasible || repeatedNoncompliance || avoidableHarmFromNoBAT || prohibitedOperation

/-! ## Article 105 -/

/-- Source: DLR 29/2011/A [decreto] art. 105 n.º 1 a) (vigor 1900-01-01). Voluntary suspension: not less than 30 days
and not more than one year (365 days; a leap-year reading of 366 is not adopted). -/
def voluntarySuspensionLengthOk (days : Nat) : Bool := 30 ≤ days && days ≤ 365

/-- Source: DLR 29/2011/A [decreto] art. 105 n.º 2 (vigor 1900-01-01). Supplementary information may be requested
within 15 days. -/
def supplementaryInfoRequestInTime (filed asked : Date) : Bool :=
  dentroDeDiasUteis calendario.biz filed 15 asked

example : [⟨2026, 10, 26⟩, ⟨2026, 10, 27⟩].map (supplementaryInfoRequestInTime ⟨2026, 10, 2⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 105 n.º 3 (vigor 1900-01-01). The decision is due within 30 days. -/
def voluntaryDecisionInTime (filed decided : Date) : Bool :=
  dentroDeDiasUteis calendario.biz filed 30 decided

example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (voluntaryDecisionInTime ⟨2026, 10, 2⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 105 n.º 1 b) and n.º 3 b) (vigor 1900-01-01). Cessation depends on the
authority's acceptance of a renunciation request and, in the decision, on closure and post-closure being assured. -/
def cessationAcceptable (renunciationAccepted closureAssured : Bool) : Bool :=
  renunciationAccepted && closureAssured

/-! ## Article 106 -/

/-- Why the permit (alvará) is to be returned. -/
inductive ReturnCase
  | expiry | revocation | suspension | voluntaryCessation | voluntarySuspension
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 106 n.º 1 (vigor 1900-01-01). Deadline in days for returning the permit
counted from notification (10 days) for expiry, revocation or suspension; for voluntary cases it is returned together
with the request (0 days after the request). -/
def returnDeadlineDays : ReturnCase → Nat
  | .expiry | .revocation | .suspension => 10
  | .voluntaryCessation | .voluntarySuspension => 0

/-- Source: DLR 29/2011/A [decreto] art. 106 n.º 1 (vigor 1900-01-01). Return is on time if within the deadline. -/
def returnOnTime (c : ReturnCase) (trigger returned : Date) : Bool :=
  if returnDeadlineDays c = 0 then decide (returned ≤ trigger)
  else dentroDeDiasUteis calendario.biz trigger (returnDeadlineDays c) returned

/-- Ten calendar days from 2 October 2026 would end on the 12th. -/
example : [⟨2026, 10, 19⟩, ⟨2026, 10, 20⟩].map (returnOnTime .expiry ⟨2026, 10, 2⟩) =
    [true, false] := by
  decide +kernel

/-! ## Articles 119 and 120 -/

/-- Source: DLR 29/2011/A [decreto] art. 119 n.º 2 (vigor 1900-01-01). Concession term (months) may not exceed 30
years. -/
def concessionTermAllowed (months : Nat) : Bool := months ≤ 360

/-- Source: DLR 29/2011/A [decreto] art. 119 n.º 1 (vigor 1900-01-01). The term must be proportional to investment
and not exceed the time needed to recover it with adequate remuneration (judgment input `withinRecoveryTime`). -/
def concessionTermProportional (withinRecoveryTime : Bool) : Bool := withinRecoveryTime

/-- Source: DLR 29/2011/A [decreto] art. 119 n.º 3 (vigor 1900-01-01). A delay is excluded from the term only when it
is abnormal/unforeseeable or otherwise not attributable to the concessionaire and the grantor accepted it by a
reasoned order. -/
def delayExcluded (notAttributable acceptedByReasonedOrder : Bool) : Bool :=
  notAttributable && acceptedByReasonedOrder

/-- Source: DLR 29/2011/A [decreto] art. 119 n.º 2 e 3 (vigor 1900-01-01). Counted term in months: elapsed time
since signing (including construction time) minus excluded delays (truncated at zero). -/
def countedTerm (elapsedSinceSigning excludedDelays : Nat) : Nat := elapsedSinceSigning - excludedDelays

/-- Source: DLR 29/2011/A [decreto] art. 119 n.º 4 (vigor 1900-01-01). Extension of the initial term only
exceptionally, within an economic-financial rebalancing process under art. 121. -/
def extensionAllowed (exceptional inRebalancingProcess : Bool) : Bool := exceptional && inRebalancingProcess

/-- Source: DLR 29/2011/A [decreto] art. 120 n.º 1 (vigor 1900-01-01). Transition period (from signing to start of
operation) is at most 12 months. -/
def transitionPeriodAllowed (months : Nat) : Bool := months ≤ 12

/-- Excluding delays never lengthens the counted term. -/
theorem countedTerm_le (e d : Nat) : countedTerm e d ≤ e := by
  unfold countedTerm; omega

/-! ## Article 124 -/

/-- Source: DLR 29/2011/A [decreto] art. 124 n.º 1 (vigor 1900-01-01). At the end of the concession goods that do not
belong to the Region, municipalities or other public bodies revert to the Region free of charge (no indemnity). -/
def revertsToRegionFree (ownedByPublicEntity : Bool) : Bool := !ownedByPublicEntity

/-- Source: DLR 29/2011/A [decreto] art. 124 n.º 2 (vigor 1900-01-01). For urban waste, goods may instead revert to
municipalities if the option is exercised during the last 18 months before the end, the indemnity is paid and the
grantor approves. -/
def municipalReversionPossible (urbanWaste : Bool) (monthsBeforeEnd : Nat) (indemnityPaid grantorApproves : Bool) : Bool :=
  urbanWaste && monthsBeforeEnd ≤ 18 && indemnityPaid && grantorApproves

/-- Source: DLR 29/2011/A [decreto] art. 124 n.º 3 (vigor 1900-01-01). Indemnity base: corrected book value, net of tax
amortisation, of new expansion investments not foreseen, made at the concessionaire's expense and approved or imposed
by the grantor, and not fully amortised; zero otherwise. -/
def reversionIndemnity (bookValueCorrectedNet : Cents) (newInvestmentNotForeseen approvedOrImposed : Bool) : Cents :=
  if newInvestmentNotForeseen && approvedOrImposed then max 0 bookValueCorrectedNet else 0

/-! ## Articles 128 and 129 -/

/-- Source: DLR 29/2011/A [decreto] art. 128 n.º 1 (vigor 1900-01-01). Certification must be obtained within the first
two years (24 months) of operation. -/
def firstCertificationInTime (start certified : Date) : Bool :=
  decide (certified ≤ passaFim (addMonths start 24))

/-- Two years from 15 November 2024 end on Sunday, 15 November 2026. -/
example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (firstCertificationInTime ⟨2024, 11, 15⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 128 n.º 2 (vigor 1900-01-01). The certificate copy is due every two years in
January: the year is an even number of years after the start and the month is January. -/
def certificateDueYear (startYear year : Nat) : Bool := year ≥ startYear && (year - startYear) % 2 == 0

/-- Source: DLR 29/2011/A [decreto] art. 128 n.º 2 (vigor 1900-01-01). A submission date
satisfies the rule if it is in January of a due year, whose last day may pass into February. -/
def certificateSubmissionOk (startYear : Nat) (d : Date) : Bool :=
  certificateDueYear startYear d.y && decide (d ≤ passaFim ⟨d.y, 1, 31⟩)

/-- 31 January 2027 is a Sunday. -/
example : [⟨2027, 2, 1⟩, ⟨2027, 2, 2⟩].map (certificateSubmissionOk 2025) = [true, false] := by
  decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 129 n.º 2 (vigor 1900-01-01). Multi-year plans are valid for five years. -/
def planValidityYears : Nat := 5

/-- Source: DLR 29/2011/A [decreto] art. 129 n.º 2 (vigor 1900-01-01). A plan is in force at `year` if it started at
`startYear` and fewer than five years have elapsed. -/
def planInForce (startYear year : Nat) : Bool := startYear ≤ year && year < startYear + planValidityYears

/-! ## Article 132 -/

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 2 (vigor 1900-01-01). The tariff project for year `y` is submitted
with the budget by the end of September of the preceding year. -/
def tariffProjectOnTime (tariffYear : Nat) (submitted : Date) : Bool :=
  submitted ≤ passaFim ⟨tariffYear - 1, 9, 30⟩

/-- 30 September 2018 is a Sunday. -/
example : [⟨2018, 10, 1⟩, ⟨2018, 10, 2⟩].map (tariffProjectOnTime 2019) = [true, false] := by
  decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 3 (vigor 1900-01-01). The grantor replies within 60 days. -/
def grantorReplyInTime (submitted replied : Date) : Bool :=
  decide (replied ≤ passaFim (submitted.addDays 60))

/-- Sixty days from 16 September 2026 end on Sunday, 15 November. -/
example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (grantorReplyInTime ⟨2026, 9, 16⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 4 (vigor 1900-01-01). The concessionaire keeps 50 % of the
productivity gain, the positive difference between forecast and actual average unit cost; result in 10⁻⁵ cent. -/
def concessionaireProductivityShare (forecastUnitCost actualUnitCost : Cents) : Int :=
  if forecastUnitCost > actualUnitCost then scaled (forecastUnitCost - actualUnitCost) 50000 else 0

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 5 (vigor 1900-01-01). An end-of-year tariff adjustment (up or down)
is due when delivered quantity differs from the forecast by strictly more than 10 % of the forecast. -/
def tariffAdjustmentDue (forecast actual : Nat) : Bool :=
  100 * actual > 110 * forecast || 100 * actual + 10 * forecast < 100 * forecast

/-- A deviation of exactly 10 % either way gives no adjustment. -/
theorem ten_percent_no_adjustment (f : Nat) :
    tariffAdjustmentDue (10 * f) (11 * f) = false ∧ tariffAdjustmentDue (10 * f) (9 * f) = false := by
  simp [tariffAdjustmentDue]; omega

/-- The concessionaire's share is never negative. -/
theorem productivityShare_nonneg (a b : Int) : 0 ≤ concessionaireProductivityShare a b := by
  unfold concessionaireProductivityShare scaled
  by_cases h : a > b
  · rw [if_pos h]; omega
  · rw [if_neg h]; omega

/-! ## Article 136 -/

/-- Source: DLR 29/2011/A [decreto] art. 136 n.º 4 a) (vigor 1900-01-01). The audit programme for the next year is
sent in the last quarter (October to December) of the year. -/
def auditProgrammeOnTime (d : Date) (year : Nat) : Bool :=
  decide (⟨year, 10, 1⟩ ≤ d) && decide (d ≤ passaFim ⟨year, 12, 31⟩)

/-- Source: DLR 29/2011/A [decreto] art. 136 n.º 4 b) (vigor 1900-01-01). Accounts for year `y` are due by the end of
the first semester of the following year. -/
def accountsOnTime (accountsYear : Nat) (submitted : Date) : Bool :=
  submitted ≤ passaFim ⟨accountsYear + 1, 6, 30⟩

/-- 31 December 2017 and 30 June 2019 are Sundays. -/
example : auditProgrammeOnTime ⟨2018, 1, 2⟩ 2017 = true ∧
    accountsOnTime 2018 ⟨2019, 7, 1⟩ = true := by
  decide +kernel

/-! ## Articles 138 and 140 -/

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 2 (vigor 1900-01-01). Proof of the policy is due by 31 January of
each year. -/
def insuranceProofOnTime (year : Nat) (submitted : Date) : Bool :=
  submitted ≤ passaFim ⟨year, 1, 31⟩

/-- 31 January 2021 is a Sunday. -/
example : insuranceProofOnTime 2021 ⟨2021, 2, 1⟩ = true := by decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 3 (vigor 1900-01-01). Minimum insured capital is updated
automatically on 31 March by the previous year's consumer price index (milli-percent). -/
def updatedInsuredCapital (capital : Cents) (cpiMilliPct : Rate) : Cents := capital + capital * cpiMilliPct / 100000

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 4 (vigor 1900-01-01). Claims are covered if the damage occurred
during the policy and was claimed within two years (24 months) of occurring. -/
def claimCovered (occurredDuringPolicy : Bool) (occurred claimed : Date) : Bool :=
  occurredDuringPolicy && decide (claimed ≤ passaFim (addMonths occurred 24))

example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (claimCovered true ⟨2024, 11, 15⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 6 (vigor 1900-01-01). The insurer must inform the grantor within 30
days of the termination taking effect, otherwise it is unenforceable against third parties. -/
def terminationOpposableToThirdParties (effect informed : Date) : Bool :=
  decide (informed ≤ passaFim (effect.addDays 30))

/-- Thirty days from 16 October 2026 end on Sunday, 15 November. -/
example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map
    (terminationOpposableToThirdParties ⟨2026, 10, 16⟩) = [true, false] := by
  decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 140 n.º 1 e 2 (vigor 1900-01-01). Service may be suspended only if payment is
late for more than 120 days (strict) and the grantor has approved. -/
def serviceSuspensionAllowed (daysLate : Nat) (grantorApproved : Bool) : Bool := daysLate > 120 && grantorApproved

/-- At exactly 120 days late suspension is not allowed. -/
theorem no_suspension_at_120 (a : Bool) : serviceSuspensionAllowed 120 a = false := by
  simp [serviceSuspensionAllowed]

/-! ## Articles 141 and 142 -/

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 6 a) (vigor 1900-01-01). The guarantee must be at least 5 % of the
planned global investment (compared by cross-multiplication, no rounding). -/
def guaranteeAmountOk (guarantee investment : Cents) : Bool := 100 * guarantee ≥ 5 * investment

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 6 b) (vigor 1900-01-01). The guarantee is autonomous, unconditional,
irrevocable, on first demand, and payable within five days of the demand. -/
def guaranteeTermsOk (autonomous unconditional irrevocable firstDemand : Bool) (payableWithinDays : Nat) : Bool :=
  autonomous && unconditional && irrevocable && firstDemand && payableWithinDays ≤ 5

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 3 (vigor 1900-01-01). The guarantee is provided for successive
five-year periods. -/
def guaranteePeriodYears : Nat := 5

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 7 (vigor 1900-01-01). The guarantee value is updated in the first
quarter by the previous year's consumer price index (milli-percent). -/
def updatedGuarantee (value : Cents) (cpiMilliPct : Rate) : Cents := value + value * cpiMilliPct / 100000

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 2 (vigor 1900-01-01). The guarantee may be called without a court
decision, by order of the grantor, if fines are unpaid or contested. -/
def guaranteeCallable (fineUnpaidOrContested grantorOrder : Bool) : Bool := fineUnpaidOrContested && grantorOrder

/-- Source: DLR 29/2011/A [decreto] art. 142 n.º 1 (vigor 1900-01-01). After the guarantee is called, proof of
reinforcement or a new guarantee is due within 60 days of notice by the beneficiary. -/
def guaranteeReplenishedInTime (notified proved : Date) : Bool :=
  decide (proved ≤ passaFim (notified.addDays 60))

example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (guaranteeReplenishedInTime ⟨2026, 9, 16⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 142 n.º 2 (vigor 1900-01-01). The guarantee may be cancelled only after
definitive cessation and verification that obligations were met, by written notice from the environmental authority. -/
def guaranteeMayBeCancelled (definitiveCessation obligationsVerified writtenNotice : Bool) : Bool :=
  definitiveCessation && obligationsVerified && writtenNotice

/-- A guarantee exactly 5 % of the investment is enough; one cent less (on an investment of 20 cents) is not. -/
theorem guarantee_boundary : guaranteeAmountOk 1 20 = true ∧ guaranteeAmountOk 0 20 = false := by decide

/-! ## Articles 147 and 148 -/

/-- Source: DLR 29/2011/A [decreto] art. 147 n.º 2 (vigor 1900-01-01). Prior approval of the grantor with binding
opinion of ERSARA is required when the value exceeds the Código dos Contratos Públicos ceiling for direct award of
public works (`directAwardCeiling`, a parameter). -/
def engineeringProjectNeedsApproval (value directAwardCeiling : Cents) : Bool := value > directAwardCeiling

/-- Source: DLR 29/2011/A [decreto] art. 147 n.º 4 e 5 (vigor 1900-01-01). Building, demolition and works pursuing
the concession object are exempt from municipal licensing but require the municipality's binding opinion, given within
20 days. -/
def municipalOpinionInTime (received issued : Date) : Bool :=
  dentroDeDiasUteis calendario.biz received 20 issued

example : [⟨2026, 11, 2⟩, ⟨2026, 11, 3⟩].map (municipalOpinionInTime ⟨2026, 10, 2⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 1 (vigor 1900-01-01). Base ceiling of a contractual fine:
1 000 000 EUR in cents. -/
def baseFineCeiling : Cents := 100000000

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 5 (vigor 1900-01-01). The ceiling is updated each January by the
previous year's consumer price index (milli-percent). -/
def updatedFineCeiling (ceiling : Cents) (cpiMilliPct : Rate) : Cents := ceiling + ceiling * cpiMilliPct / 100000

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 1 (vigor 1900-01-01). A fine may be applied up to the ceiling
(inclusive). -/
def fineAllowed (amount ceiling : Cents) : Bool := 0 ≤ amount && amount ≤ ceiling

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 7 (vigor 1900-01-01). A fine unpaid 30 days after fixing and
notification may be drawn from the guarantee. -/
def fineDrawableFromGuarantee (notified today : Date) : Bool :=
  decide (passaFim (notified.addDays 30) < today)

/-- Thirty days from 16 October 2026 end on Sunday, 15 November: nothing is drawn on the 16th. -/
example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (fineDrawableFromGuarantee ⟨2026, 10, 16⟩) =
    [false, true] := by
  decide +kernel

/-- The ceiling after an update with a non-negative index is at least the base ceiling. -/
theorem updatedFineCeiling_ge (c : Cents) (r : Rate) (hc : 0 ≤ c) (hr : 0 ≤ r) : c ≤ updatedFineCeiling c r := by
  unfold updatedFineCeiling
  have : 0 ≤ c * r / 100000 := Int.ediv_nonneg (Int.mul_nonneg hc hr) (by omega)
  exact Int.le_add_of_nonneg_right this

/-! ## Article 155 -/

/-- Source: DLR 29/2011/A [decreto] art. 155 n.º 1 (vigor 1900-01-01). Redemption requires public-interest grounds, at
least half of the contract term elapsed, and at least one year (12 months) of prior notice by registered letter with
acknowledgment of receipt. -/
def redemptionAllowed (publicInterest : Bool) (elapsedMonths termMonths noticeMonths : Nat) (registeredWithReceipt : Bool) : Bool :=
  publicInterest && 2 * elapsedMonths ≥ termMonths && noticeMonths ≥ 12 && registeredWithReceipt

/-- Source: DLR 29/2011/A [decreto] art. 155 n.º 2 (vigor 1900-01-01). The Region takes possession of the goods after
one year from the notice. -/
def regionTakesPossession (monthsSinceNotice : Nat) : Bool := monthsSinceNotice ≥ 12

/-- Source: DLR 29/2011/A [decreto] art. 155 n.º 5 (vigor 1900-01-01). The indemnity is offset against debts for
contractual fines and damages; the net amount paid (not below zero). -/
def netRedemptionPayment (indemnity finesAndDamages : Cents) : Cents := max 0 (indemnity - finesAndDamages)

/-- Redemption at exactly half the term with a year's notice is allowed. -/
theorem redemption_at_half (t : Nat) (h : 2 ∣ t) :
    redemptionAllowed true (t / 2) t 12 true = true := by
  obtain ⟨k, rfl⟩ := h
  simp only [redemptionAllowed]
  have h1 : 2 * (2 * k / 2) ≥ 2 * k := by omega
  simp

/-! ## Articles 161, 163, 165, 167 -/

/-- Producer facts for art. 161 n.º 1. -/
structure Producer where
  producesNonUrban : Bool
  employees : Nat
  producesUrban : Bool
  dailyVolumeLitres : Nat
  dailyKg : Nat
  producesHazardousNonUrban : Bool
  producesHospital : Bool

/-- Source: DLR 29/2011/A [decreto] art. 161 n.º 1 (vigor 1900-01-01). Each establishment of a producer must register
in SRIR if at least one of a) to d) holds: non-urban waste with at least six workers; urban waste exceeding 1100 l or
250 kg per day (monthly average of the last three months, `dailyVolumeLitres`/`dailyKg` are that average); hazardous
non-urban waste; hospital waste. -/
def producerMustRegister (p : Producer) : Bool :=
  (p.producesNonUrban && p.employees ≥ 6)
  || (p.producesUrban && (p.dailyVolumeLitres > 1100 || p.dailyKg > 250))
  || p.producesHazardousNonUrban || p.producesHospital

/-- Source: DLR 29/2011/A [decreto] art. 161 n.º 2 (vigor 1900-01-01). Entities in a) to g) are also subject to
registration; `anyOfAToG` is true if the entity falls in at least one of the categories. -/
def otherEntityMustRegister (anyOfAToG : Bool) : Bool := anyOfAToG

/-- Source: DLR 29/2011/A [decreto] art. 163 n.º 3 (vigor 1900-01-01). Registration within 30 working days from the
start of activity. -/
def registrationInTime (workingDaysSinceStart : Nat) : Bool := workingDaysSinceStart ≤ 30

/-- Source: DLR 29/2011/A [decreto] art. 165 n.º 1 e 2 (vigor 1900-01-01). Registration is refused if the request is
poorly instructed (essential elements missing) or inexact / has false statements. -/
def registrationRefused (essentialElementsMissing inexactOrFalse : Bool) : Bool :=
  essentialElementsMissing || inexactOrFalse

/-- Source: DLR 29/2011/A [decreto] art. 165 n.º 3 (vigor 1900-01-01). The applicant has 10 days after notice to cure
a deficient instruction. -/
def cureInTime (notified cured : Date) : Bool :=
  dentroDeDiasUteis calendario.biz notified 10 cured

example : [⟨2026, 10, 19⟩, ⟨2026, 10, 20⟩].map (cureInTime ⟨2026, 10, 2⟩) = [true, false] := by
  decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 167 n.º 4 (vigor 1900-01-01). Registration maps are kept for at least three
years (36 months). -/
def mapsRetentionOk (monthsKept : Nat) : Bool := monthsKept ≥ 36

/-- A producer of hazardous non-urban waste must register regardless of size. -/
theorem hazardous_always_registers (p : Producer) (h : p.producesHazardousNonUrban = true) :
    producerMustRegister p = true := by
  simp [producerMustRegister, h]

/-- Urban waste at exactly 1100 l and 250 kg per day does not trigger by itself. -/
theorem urban_threshold_strict :
    producerMustRegister ⟨false, 0, true, 1100, 250, false, false⟩ = false ∧
    producerMustRegister ⟨false, 0, true, 1101, 0, false, false⟩ = true := by
  constructor <;> rfl

end Law.Acts.DLR_29_2011_A.P028
