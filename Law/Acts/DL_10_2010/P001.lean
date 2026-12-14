import Law.Common

/-!
# DL 10/2010 (gestão de resíduos de extracção), batch 001: definitions, waste plan, operation, closure, licensing, offences

## Articles formalized
* Art. 3 b), i), x) (substantial change thresholds, when an excavation void is a waste facility, inert waste).
* Art. 10 n.ºs 4 to 7 (plan contents, five-year review, amendment, communication).
* Art. 12 n.ºs 1, 4 (operation duties; 48-hour notices by electronic means).
* Art. 13 n.ºs 1 to 4 (start of closure, definitive closure, post-closure responsibility, 48-hour notice).
* Art. 17 n.ºs 4, 6 (public consultation of the external emergency plan, three-year review).
* Art. 24 (checking the application), art. 25 (consultation of public bodies), art. 26 (public consultation),
  art. 27 n.ºs 1 to 3, 6 (consultation between Member States), art. 28 (project approval), art. 29 (inspection),
  art. 30 (final decision), art. 31 (financial guarantee), art. 32 (licence document), art. 34 (reassessment),
  art. 35 (transfer), art. 38 (inert waste and unpolluted soil facilities), art. 44 (classification of offences).

## Modelling choices and readings
* "Dias" are counted as calendar days from the day after the triggering event (`Date.addDays`); the DB text does not say
  whether the CPA rules on working days apply. Periods of months/years keep the day of month (or the last day of the month).
* Art. 3 b): the definition says "no entender da autoridade licenciadora" and then lists cases "nomeadamente". Reading A
  (`isSubstantialA`): substantial iff the authority so considers. Reading B (`isSubstantialB`): the listed cases are always
  substantial. They differ exactly when a listed case occurs but the authority sees no significant adverse effect
  (`readings_differ`). "Mais de 30 %" / "superior a 20 %" are strict.
* Art. 3 i): the exclusion of excavation voids ceases once waste stays longer than the period for its kind; "sem prazo" is read
  as: always a facility. Months are counted as whole months of deposit.
* Art. 3 x): the six characteristics are cumulative; whether each holds is judged under annex I, so they are `Bool` inputs.
* Art. 12 / 13: "no prazo máximo de quarenta e oito horas" is measured in hours since the occurrence (input); the text does not
  say whether since the occurrence or since knowledge of it.
* Art. 24 to 30: judgment facts (conformity, curability, favourable inspection report) are `Bool` inputs.
* Art. 30: n.º 2 ("defere o pedido caso o auto seja favorável") taken alone would grant a licence even if the environmental
  licence required was refused, which n.º 3 b) makes a ground for refusal. `decision` gives n.º 3 b) precedence
  (a requirement of the licence ambiental cannot be bypassed); `literalN2` is the other reading and `n2_vs_n3b` shows where
  they differ. This is not claimed as a defect: the licensing sequence in art. 26 n.º 2 i) resolves it.
* Art. 29 n.º 2 / n.º 4: a request made exactly 40 days before the planned start may be inspected up to 45 days after the
  request (`inspection_may_follow_planned_start`). This only shows that the minimum notice does not guarantee a licence by the
  planned start date; the operator may not start before the licence (n.º 1), so it is not an inconsistency.
* Art. 44: maximum fines are in Lei 50/2006, not here, so the maximum is a parameter. The grouping of offences by severity is
  encoded literally. Observation (not a finding): the 48-hour notice of occurrences is "leve" during operation
  (art. 12 n.º 1 b), c)) but the same notice after closure, ordered under art. 13 n.º 4 e), falls under "n.os 3 a 5 do artigo
  13.º", which is "grave"; this may well be deliberate.

## Findings
None.

## Left out
Art. 3 definitions other than b), i), x) (pure vocabulary or cross-references); art. 10 n.ºs 1 to 3 (objectives, assessed by
judgment); art. 12 n.º 1 a) execution quality, n.ºs 2, 3 (annual communication has no date in the text; the expert validation
turns on "em função dos resultados"); art. 13 n.ºs 5 to 7; art. 17 n.ºs 1 to 3, 5, 7 (competence); art. 28 n.º 4 (content of the
decision); art. 44 n.ºs 6, 7 (discretionary accessory sanctions and seizure).
-/

namespace Law.Acts.DL_10_2010.P001

open Law

/-! ### Calendar helpers -/

/-- Add `k` months keeping the day of month, or the last day of the target month if it does not exist. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` years, keeping the day of month or the last day of the month. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- Add `k` calendar days. -/
def addDays (t : Date) (k : Nat) : Date := Date.addDays t k

/-- The later of two dates. -/
def laterOf (a b : Date) : Date := if a ≤ b then b else a

/-! ### Art. 3 -/

/-- Facts about a change to a waste facility, for the definition of "alteração substancial". -/
structure ChangeFacts where
  /-- the licensing authority considers the change may have significant adverse effects on health or the environment. -/
  authorityOpinionSignificantEffects : Bool
  /-- the facility category (annex II classification) changes. -/
  categoryChanged : Bool
  licensedArea : Nat
  newArea : Nat
  plannedWasteQuantity : Nat
  newWasteQuantity : Nat

/-- Source: DL 10/2010 [decreto] art. 3 b) ii) (vigor 1900-01-01). The occupied area grows by more than 30 % of the licensed area. -/
def areaGrowsOver30 (licensed new : Nat) : Bool := decide (130 * licensed < 100 * new)

/-- Source: DL 10/2010 [decreto] art. 3 b) iii) (vigor 1900-01-01). The total waste quantity grows by more than 20 % of the planned quantity. -/
def wasteGrowsOver20 (planned new : Nat) : Bool := decide (120 * planned < 100 * new)

/-- Source: DL 10/2010 [decreto] art. 3 b) i), ii), iii) (vigor 1900-01-01). One of the three listed cases occurs. -/
def listedCase (f : ChangeFacts) : Bool :=
  f.categoryChanged || areaGrowsOver30 f.licensedArea f.newArea || wasteGrowsOver20 f.plannedWasteQuantity f.newWasteQuantity

/-- Source: DL 10/2010 [decreto] art. 3 b) (vigor 1900-01-01). Reading A: substantial iff the authority considers significant adverse effects possible (the listed cases are mere examples). -/
def isSubstantialA (f : ChangeFacts) : Bool := f.authorityOpinionSignificantEffects

/-- Source: DL 10/2010 [decreto] art. 3 b) (vigor 1900-01-01). Reading B: substantial if the authority so considers, or one of the listed cases occurs. -/
def isSubstantialB (f : ChangeFacts) : Bool := f.authorityOpinionSignificantEffects || listedCase f

/-- The two readings of art. 3 b) differ exactly when a listed case occurs and the authority sees no significant effect. -/
theorem readings_differ (f : ChangeFacts) :
    isSubstantialA f ≠ isSubstantialB f ↔
      (listedCase f = true ∧ f.authorityOpinionSignificantEffects = false) := by
  unfold isSubstantialA isSubstantialB
  cases f.authorityOpinionSignificantEffects <;> cases listedCase f <;> simp

/-- A larger new area never turns a "more than 30 %" increase into a smaller one. -/
theorem areaGrowsOver30_mono (l n n' : Nat) (h : n ≤ n') :
    areaGrowsOver30 l n = true → areaGrowsOver30 l n' = true := by
  simp only [areaGrowsOver30, decide_eq_true_eq]; omega

/-- An increase of exactly 30 % (resp. 20 %) is not enough; one unit more is. -/
theorem growth_cliffs :
    areaGrowsOver30 100 130 = false ∧ areaGrowsOver30 100 131 = true ∧
    wasteGrowsOver20 100 120 = false ∧ wasteGrowsOver20 100 121 = true := by decide

/-- Kind of waste deposited in an excavation void, for art. 3 i). -/
inductive VoidDeposit
  | hazardousUnforeseen        -- i) resíduos perigosos gerados de forma imprevista
  | nonInertNonHazardous       -- ii) resíduos não inertes e não perigosos
  | unpollutedInertEtc         -- iii) solo não poluído, prospecção não perigosos, turfa, inertes
  | categoryAOrPlanHazardous   -- iv) categoria A ou perigosos segundo o plano de gestão
  deriving DecidableEq, Repr

/-- Source: DL 10/2010 [decreto] art. 3 i) (vigor 1900-01-01). Months of deposit beyond which an excavation void counts as a waste facility; `none` = "sem prazo". -/
def voidThresholdMonths : VoidDeposit → Option Nat
  | .hazardousUnforeseen => some 6
  | .nonInertNonHazardous => some 12
  | .unpollutedInertEtc => some 36
  | .categoryAOrPlanHazardous => none

/-- Source: DL 10/2010 [decreto] art. 3 i) (vigor 1900-01-01). A refilled excavation void is excluded from "instalação de resíduos" only while the deposit does not exceed its period; with no period it is never excluded. -/
def voidIsFacility (k : VoidDeposit) (monthsOfDeposit : Nat) : Bool :=
  match voidThresholdMonths k with
  | none => true
  | some p => decide (p < monthsOfDeposit)

/-- Source: DL 10/2010 [decreto] art. 3 i) (vigor 1900-01-01). A surface designated for accumulating or depositing extractive waste is a waste facility, unless it is an excavation void refilled for rehabilitation, stabilisation or as part of the mining sequence and the deposit has not exceeded the period. -/
def isWasteFacility (designatedForDeposit isRefilledExcavationVoid : Bool) (k : VoidDeposit) (monthsOfDeposit : Nat) : Bool :=
  designatedForDeposit && (!isRefilledExcavationVoid || voidIsFacility k monthsOfDeposit)

/-- The cliff at each period: exactly at the period the void is still excluded, one month later it is a facility; category A / hazardous-in-plan is always one. -/
theorem void_period_cliffs :
    voidIsFacility .hazardousUnforeseen 6 = false ∧ voidIsFacility .hazardousUnforeseen 7 = true ∧
    voidIsFacility .nonInertNonHazardous 12 = false ∧ voidIsFacility .nonInertNonHazardous 13 = true ∧
    voidIsFacility .unpollutedInertEtc 36 = false ∧ voidIsFacility .unpollutedInertEtc 37 = true ∧
    (∀ m, voidIsFacility .categoryAOrPlanHazardous m = true) := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, fun m => rfl⟩

/-- Longer deposit never reverts a void to "excluded". -/
theorem voidIsFacility_mono (k : VoidDeposit) (m m' : Nat) (h : m ≤ m') :
    voidIsFacility k m = true → voidIsFacility k m' = true := by
  cases k <;> simp [voidIsFacility, voidThresholdMonths] <;> omega

/-- The six characteristics of inert waste. -/
structure InertCriteria where
  noImportantTransformations : Bool      -- i)
  notSolubleNorFlammableNorReactive : Bool -- ii)
  notBiodegradable : Bool                -- iii)
  noHarmfulEffectOnOtherSubstances : Bool -- iv)
  insignificantLeachabilityPollutantEcotoxicity : Bool -- v)
  noThreatToWaterQuality : Bool          -- vi)

/-- Source: DL 10/2010 [decreto] art. 3 x) (vigor 1900-01-01). Inert waste: all six characteristics hold (cumulative, assessed under annex I). -/
def isInertWaste (c : InertCriteria) : Bool :=
  c.noImportantTransformations && c.notSolubleNorFlammableNorReactive && c.notBiodegradable &&
  c.noHarmfulEffectOnOtherSubstances && c.insignificantLeachabilityPollutantEcotoxicity && c.noThreatToWaterQuality

/-! ### Art. 10 -/

/-- Elements of the waste management plan required by art. 10 n.º 4. -/
structure PlanContents where
  proposedClassification : Bool       -- a)
  categoryAArt15Elements : Bool       -- a) i)
  potentialHazardsIdentified : Bool   -- a) ii)
  wasteCharacterisationAndQuantities : Bool -- b)
  descriptionOfProducingOperation : Bool    -- c)
  environmentHealthImpactAndMeasures : Bool -- d)
  controlAndMonitoringProcedures : Bool     -- e)
  closurePlanAndCosts : Bool          -- f)
  waterAirSoilMeasures : Bool         -- g)
  geologicalHydrogeologicalStudy : Bool -- h)
  justificationOfChosenMethod : Bool  -- i)

/-- Source: DL 10/2010 [decreto] art. 10 n.º 4 (vigor 1900-01-01). The plan has all required elements; for a category A facility the art. 15 elements are required, for any other the potential hazards must be identified. -/
def planContentsComplete (isCategoryA : Bool) (c : PlanContents) : Bool :=
  c.proposedClassification && (if isCategoryA then c.categoryAArt15Elements else c.potentialHazardsIdentified) &&
  c.wasteCharacterisationAndQuantities && c.descriptionOfProducingOperation && c.environmentHealthImpactAndMeasures &&
  c.controlAndMonitoringProcedures && c.closurePlanAndCosts && c.waterAirSoilMeasures &&
  c.geologicalHydrogeologicalStudy && c.justificationOfChosenMethod

/-- Source: DL 10/2010 [decreto] art. 10 n.º 5 (vigor 1900-01-01). The plan must be reviewed every five years: latest date of the next review. -/
def nextPlanReviewDue (lastReview : Date) : Date := addYears lastReview 5

/-- Source: DL 10/2010 [decreto] art. 10 n.º 5 (vigor 1900-01-01). The review is overdue on `today` if the five years have passed. -/
def planReviewOverdue (lastReview today : Date) : Bool := decide (nextPlanReviewDue lastReview < today)

/-- Source: DL 10/2010 [decreto] art. 10 n.º 6 (vigor 1900-01-01). A substantial change of the facility or of the deposited waste requires amending the plan. -/
def planMustBeAmended (substantialChangeOfFacilityOrWaste : Bool) : Bool := substantialChangeOfFacilityOrWaste

/-- Source: DL 10/2010 [decreto] art. 10 n.º 7 (vigor 1900-01-01). Any change of the plan must be communicated to the licensing entity; the duty is met iff every change was communicated. -/
def planChangeDutyMet (changed communicated : Bool) : Bool := !changed || communicated

/-- For a category A facility the "potential hazards" element is irrelevant, and for others the art. 15 element is. -/
theorem planContents_category_split (c : PlanContents) (b : Bool) :
    planContentsComplete true { c with potentialHazardsIdentified := b } = planContentsComplete true c ∧
    planContentsComplete false { c with categoryAArt15Elements := b } = planContentsComplete false c := by
  simp [planContentsComplete]

/-- Review is due strictly after five years: not on the anniversary, yes the day after. -/
theorem planReview_cliff :
    planReviewOverdue ⟨2020, 3, 1⟩ ⟨2025, 3, 1⟩ = false ∧ planReviewOverdue ⟨2020, 3, 1⟩ ⟨2025, 3, 2⟩ = true := by decide

/-! ### Art. 12 and art. 13 (notices within 48 hours) -/

/-- What happened, for the occurrence-notification duties. -/
structure Occurrence where
  affectsStability : Bool
  significantHarmfulEnvironmentalEffects : Bool
  affectsWaterResources : Bool

/-- A notice: hours after the occurrence at which it was sent (`none` = never). -/
abbrev NoticeAt := Option Nat

/-- Maximum hours to notify an occurrence. -/
def noticeHours : Nat := 48

/-- A notice sent after `h` hours is in time iff `h ≤ 48`; no notice is never in time. -/
def noticeInTime : NoticeAt → Bool
  | none => false
  | some h => decide (h ≤ noticeHours)

/-- Source: DL 10/2010 [decreto] art. 12 n.º 1 b) (vigor 1900-01-01). The notice duty exists when the occurrence may affect stability or cause significant harmful effects shown by the monitoring. -/
def dutyB (o : Occurrence) : Bool := o.affectsStability || o.significantHarmfulEnvironmentalEffects

/-- Source: DL 10/2010 [decreto] art. 12 n.º 1 b), n.º 4 (vigor 1900-01-01). Duty met: the licensing entity and the civil protection authority were both told within 48 hours, by electronic means. -/
def dutyBMet (o : Occurrence) (toLicensing toCivilProtection : NoticeAt) (electronic : Bool) : Bool :=
  !dutyB o || (noticeInTime toLicensing && noticeInTime toCivilProtection && electronic)

/-- Source: DL 10/2010 [decreto] art. 12 n.º 1 c), n.º 4 (vigor 1900-01-01). Duty met for occurrences that may affect water resources: the licensing entity was told within 48 hours, by electronic means (it then informs the river basin administration). -/
def dutyCMet (o : Occurrence) (toLicensing : NoticeAt) (electronic : Bool) : Bool :=
  !o.affectsWaterResources || (noticeInTime toLicensing && electronic)

/-- Source: DL 10/2010 [decreto] art. 12 n.º 1 d) (vigor 1900-01-01). Corrective measures are required when results indicate instability or contamination of water or soil; "atempadamente" is the input `adoptedInTime`. -/
def correctiveMeasuresDutyMet (resultsIndicateInstabilityOrContamination adoptedInTime : Bool) : Bool :=
  !resultsIndicateInstabilityOrContamination || adoptedInTime

/-- Source: DL 10/2010 [decreto] art. 12 n.º 1 e) (vigor 1900-01-01). Monitoring and inspection records must be kept until the facility is closed: they may be discarded only once it is. -/
def recordsMayBeDiscarded (facilityClosed : Bool) : Bool := facilityClosed

/-- Source: DL 10/2010 [decreto] art. 12 n.º 1 a) (vigor 1900-01-01). Monitoring and inspection plans are drawn up and executed under the responsibility and supervision of the competent person. -/
def monitoringPlansDutyMet (drawnUp executed underCompetentPerson : Bool) : Bool := drawnUp && executed && underCompetentPerson

/-- Source: DL 10/2010 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Closure may start only if one of: licence conditions are met; the operator asked for and obtained authorisation; the licensing entity decided so with reasons. -/
def mayStartClosure (licenceConditionsMet authorisationObtained reasonedDecisionByAuthority : Bool) : Bool :=
  licenceConditionsMet || authorisationObtained || reasonedDecisionByAuthority

/-- Source: DL 10/2010 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Definitively closed once the final inspection was made, all reports approved, rehabilitation certified and approval communicated to the operator (cumulative). -/
def definitivelyClosed (finalInspectionDone allReportsApproved rehabilitationCertified approvalCommunicated : Bool) : Bool :=
  finalInspectionDone && allReportsApproved && rehabilitationCertified && approvalCommunicated

/-- Source: DL 10/2010 [decreto] art. 13 n.º 3 (vigor 1900-01-01). In the post-closure phase the operator is responsible for maintenance, monitoring, control and corrective measures, unless the licensing entity decides to take its place. -/
def operatorResponsiblePostClosure (authoritySubstitutes : Bool) : Bool := !authoritySubstitutes

/-- Source: DL 10/2010 [decreto] art. 13 n.º 3 (vigor 1900-01-01). The post-closure period is the one the authority finds adequate, given the nature and duration of the risk: the operator is bound until `closureApproval + authorityPeriodMonths`. -/
def postClosureEnd (closureApproval : Date) (authorityPeriodMonths : Nat) : Date := addMonths closureApproval authorityPeriodMonths

/-- Source: DL 10/2010 [decreto] art. 13 n.º 4 e) (vigor 1900-01-01). When the authority has ordered the post-closure duties, the operator tells the licensing entity, civil protection and river basin administration within 48 hours of an occurrence affecting stability or causing significant harm. -/
def postClosureOccurrenceDutyMet (ordered : Bool) (o : Occurrence) (toLicensing toCivilProtection toBasinAdmin : NoticeAt) : Bool :=
  !ordered || !dutyB o || (noticeInTime toLicensing && noticeInTime toCivilProtection && noticeInTime toBasinAdmin)

/-- Exactly 48 hours is in time, 49 is not. -/
theorem notice_cliff : noticeInTime (some 48) = true ∧ noticeInTime (some 49) = false ∧ noticeInTime none = false := by decide

/-- A facility is not definitively closed unless every step happened. -/
theorem definitivelyClosed_iff (a b c d : Bool) :
    definitivelyClosed a b c d = true ↔ (a = true ∧ b = true ∧ c = true ∧ d = true) := by
  simp [definitivelyClosed, Bool.and_eq_true, and_assoc]

/-! ### Art. 17 -/

/-- Source: DL 10/2010 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Drawing up or revising the external emergency plan requires a public consultation of not less than 30 days (electronic). -/
def emergencyConsultationValid (days : Nat) (electronic : Bool) : Bool := decide (30 ≤ days) && electronic

/-- Source: DL 10/2010 [decreto] art. 17 n.º 6 (vigor 1900-01-01). The external emergency plan is reviewed every three years, or whenever justified: review is due if justified or more than three years have passed. -/
def emergencyPlanReviewDue (lastReview today : Date) (justified : Bool) : Bool :=
  justified || decide (addYears lastReview 3 < today)

/-- A justified review is due at any time. -/
theorem emergencyReview_justified (l t : Date) : emergencyPlanReviewDue l t true = true := by
  simp [emergencyPlanReviewDue]

/-! ### Art. 24 -/

/-- Source: DL 10/2010 [decreto] art. 24 n.º 1 (vigor 1900-01-01). The licensing entity checks that the application is properly instructed within 10 days of receipt. -/
def instructionCheckDeadline (received : Date) : Date := addDays received 10

/-- Source: DL 10/2010 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Latest day to call the operator to an instructional conference. -/
def conferenceCallDeadline (received : Date) : Date := addDays received 10

/-- Outcome of the check of an application. -/
inductive InstructionOutcome
  | properlyInstructed
  | supplementRequested
  | rejectedOutright
  deriving DecidableEq, Repr

/-- Source: DL 10/2010 [decreto] art. 24 n.º 2, n.º 6 (vigor 1900-01-01). A conforming application is properly instructed; a non-conforming one gets a request for more information if the defect can be cured, and is rejected outright if it cannot. -/
def firstCheck (conforming curable : Bool) : InstructionOutcome :=
  if conforming then .properlyInstructed else if curable then .supplementRequested else .rejectedOutright

/-- Source: DL 10/2010 [decreto] art. 24 n.º 2 a) (vigor 1900-01-01). Supplementary information may be requested only once. -/
def mayRequestSupplement (alreadyRequested : Bool) : Bool := !alreadyRequested

/-- Source: DL 10/2010 [decreto] art. 24 n.º 4 (vigor 1900-01-01). The operator has 45 days from the request to correct or complete the application. -/
def supplementDeadline (requestedOn : Date) : Date := addDays requestedOn 45

/-- Source: DL 10/2010 [decreto] art. 24 n.º 5 (vigor 1900-01-01). Within 10 days of the additional elements being added, the entity must reject if non-conformity persists. -/
def postSupplementDecisionDeadline (addedOn : Date) : Date := addDays addedOn 10

/-- Source: DL 10/2010 [decreto] art. 24 n.º 4, n.º 5, n.º 6 (vigor 1900-01-01). Situation after a supplement was requested on `requestedOn`: `addedOn` is when the operator supplied the elements (if at all); late or absent elements mean rejection; supplied in time, the application is properly instructed unless non-conformity persists. `none` with the deadline not yet passed means still pending. -/
def afterSupplement (requestedOn today : Date) (addedOn : Option Date) (stillNonconforming : Bool) : InstructionOutcome :=
  match addedOn with
  | none => if supplementDeadline requestedOn < today then .rejectedOutright else .supplementRequested
  | some d =>
    if supplementDeadline requestedOn < d then .rejectedOutright
    else if stillNonconforming then .rejectedOutright else .properlyInstructed

/-- An uncurable defect never reaches a supplement request, and a curable one is never rejected outright at the first check. -/
theorem firstCheck_cases (curable : Bool) :
    firstCheck false false = .rejectedOutright ∧ firstCheck false true = .supplementRequested ∧
    firstCheck true curable = .properlyInstructed := by
  cases curable <;> simp [firstCheck]

/-! ### Art. 25 -/

/-- Bodies consulted under art. 25 n.º 1. -/
inductive Entity
  | apa              -- Agência Portuguesa do Ambiente
  | ccdr             -- comissão de coordenação e desenvolvimento regional
  | basinAdmin       -- administração da região hidrográfica
  | workingConditions -- Autoridade para as Condições do Trabalho
  | regionalHealth   -- delegado de saúde regional
  deriving DecidableEq, Repr

/-- Source: DL 10/2010 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Latest day to start the consultations: 5 days after the application is properly instructed. -/
def consultationStartDeadline (properlyInstructedOn : Date) : Date := addDays properlyInstructedOn 5

/-- Source: DL 10/2010 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Bodies to consult: APA for category A, otherwise the CCDR; always the river basin administration; ACT and regional health delegate unless already consulted in other authorisation procedures. -/
def entitiesToConsult (categoryA actAlreadyConsulted healthDelegateAlreadyConsulted : Bool) : List Entity :=
  (if categoryA then [Entity.apa] else [Entity.ccdr]) ++ [Entity.basinAdmin] ++
  (if actAlreadyConsulted then [] else [Entity.workingConditions]) ++
  (if healthDelegateAlreadyConsulted then [] else [Entity.regionalHealth])

/-- Source: DL 10/2010 [decreto] art. 25 n.º 2 (vigor 1900-01-01). A consulted body has 10 days to ask once for clarification; the licensing entity then has 5 days to ask the operator. -/
def clarificationRequestDeadline (consultedOn : Date) : Date := addDays consultedOn 10

/-- Source: DL 10/2010 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Latest day for the licensing entity to forward the request to the operator. -/
def forwardToOperatorDeadline (requestReceivedOn : Date) : Date := addDays requestReceivedOn 5

/-- Source: DL 10/2010 [decreto] art. 25 n.º 3 (vigor 1900-01-01). Days to give an opinion: 45 for category A facilities, 30 otherwise. -/
def opinionDays (categoryA : Bool) : Nat := if categoryA then 45 else 30

/-- Source: DL 10/2010 [decreto] art. 25 n.º 3 (vigor 1900-01-01). Opinion deadline, counted from receipt of the request for an opinion or of the additional clarifications. -/
def opinionDeadline (startOfCount : Date) (categoryA : Bool) : Date := addDays startOfCount (opinionDays categoryA)

/-- Source: DL 10/2010 [decreto] art. 25 n.º 4 (vigor 1900-01-01). Opinions of APA, CCDR and basin administration are binding. -/
def opinionIsBinding : Entity → Bool
  | .apa | .ccdr | .basinAdmin => true
  | .workingConditions | .regionalHealth => false

/-- Source: DL 10/2010 [decreto] art. 25 n.º 5 (vigor 1900-01-01). No opinion by the deadline counts as a favourable opinion. -/
def tacitlyFavourable (startOfCount : Date) (categoryA : Bool) (opinionGivenOn : Option Date) (today : Date) : Bool :=
  match opinionGivenOn with
  | some _ => false
  | none => decide (opinionDeadline startOfCount categoryA < today)

/-- Exactly one of APA / CCDR is consulted, according to the category; the basin administration always is. -/
theorem entities_apa_xor_ccdr (a b c : Bool) :
    (Entity.apa ∈ entitiesToConsult a b c ↔ a = true) ∧ (Entity.ccdr ∈ entitiesToConsult a b c ↔ a = false) ∧
    Entity.basinAdmin ∈ entitiesToConsult a b c := by
  cases a <;> cases b <;> cases c <;> simp [entitiesToConsult]

/-- Category A facilities get a longer opinion period than the others. -/
theorem opinionDays_categoryA : opinionDays true = 45 ∧ opinionDays false = 30 := by decide

/-- Silence is favourable even where the opinion is binding: for APA/CCDR/basin administration a missing opinion is a
binding favourable one (n.º 5 read with n.º 4). -/
theorem silence_overrides_binding (e : Entity) (s : Date) (a : Bool) (t : Date)
    (h : opinionDeadline s a < t) : opinionIsBinding e = opinionIsBinding e ∧ tacitlyFavourable s a none t = true := by
  simp [tacitlyFavourable, h]

/-! ### Art. 26 and art. 27 -/

/-- One item (e) to i)) of the announcement that is required only if applicable: `(applicable, included)`. -/
abbrev ConditionalItem := Bool × Bool

/-- The contents of the announcement of the application. -/
structure Announcement where
  identification : Bool          -- a)
  applicationElementsAndDecisions : Bool -- b)
  placesDateMeans : Bool         -- c)
  authoritiesAndDeadlines : Bool -- d)
  eia : ConditionalItem          -- e)
  locationOpinion : ConditionalItem -- f)
  safetyReport : ConditionalItem -- g)
  transboundary : ConditionalItem -- h)
  environmentalLicence : ConditionalItem -- i)

/-- An item that "se aplicável" is needed only when applicable. -/
def itemOk (i : ConditionalItem) : Bool := !i.1 || i.2

/-- Source: DL 10/2010 [decreto] art. 26 n.º 2 (vigor 2013-02-23). The announcement has items a) to d) and, if applicable, e) to i). -/
def announcementComplete (a : Announcement) : Bool :=
  a.identification && a.applicationElementsAndDecisions && a.placesDateMeans && a.authoritiesAndDeadlines &&
  itemOk a.eia && itemOk a.locationOpinion && itemOk a.safetyReport && itemOk a.transboundary && itemOk a.environmentalLicence

/-- Source: DL 10/2010 [decreto] art. 26 n.º 1 (vigor 2013-02-23). Latest day to announce the application: 5 days after it is properly instructed. -/
def announcementDeadline (properlyInstructedOn : Date) : Date := addDays properlyInstructedOn 5

/-- Source: DL 10/2010 [decreto] art. 26 n.º 3 (vigor 2013-02-23). Publicity must be electronic and posted at the seat of the municipality of the facility. -/
def publicityValid (electronic postedAtMunicipalitySeat : Bool) : Bool := electronic && postedAtMunicipalitySeat

/-- Source: DL 10/2010 [decreto] art. 26 n.º 4, n.º 5 (vigor 2013-02-23). Public consultation lasts 15 days; where the EIA (chosen simultaneous) or environmental licence consultations run together, the longer period of that legislation (`longerLegalDays`) applies. -/
def publicConsultationDays (simultaneousWithEiaOrLicence : Bool) (longerLegalDays : Nat) : Nat :=
  if simultaneousWithEiaOrLicence then max 15 longerLegalDays else 15

/-- Source: DL 10/2010 [decreto] art. 26 n.º 4 (vigor 2013-02-23). Last day of the consultation period, counted from its start. -/
def publicConsultationEnd (start : Date) (simultaneous : Bool) (longerLegalDays : Nat) : Date :=
  addDays start (publicConsultationDays simultaneous longerLegalDays)

/-- The public consultation is never shorter than 15 days. -/
theorem publicConsultationDays_ge (s : Bool) (n : Nat) : 15 ≤ publicConsultationDays s n := by
  unfold publicConsultationDays; split <;> omega

/-- Source: DL 10/2010 [decreto] art. 27 n.º 1 (vigor 1900-01-01). The Direcção-Geral de Energia e Geologia must send the application to the other Member State when a category A facility may harm the environment or health there. -/
def mustTransmitToOtherState (categoryA mayHaveSignificantEffectsAbroad : Bool) : Bool := categoryA && mayHaveSignificantEffectsAbroad

/-- Source: DL 10/2010 [decreto] art. 27 n.º 2 (vigor 1900-01-01). The information (art. 26 n.º 2) must be given to the authority of a potentially affected State that formally says it wants to take part. -/
def mustProvideInformation (stateAnnouncedIntentionToParticipate : Bool) : Bool := stateAnnouncedIntentionToParticipate

/-- Source: DL 10/2010 [decreto] art. 27 n.º 3 (vigor 1900-01-01). The Member State consultation lasts 15 days. -/
def stateConsultationEnd (start : Date) : Date := addDays start 15

/-- Source: DL 10/2010 [decreto] art. 27 n.º 6 (vigor 1900-01-01). When the entity learns that a facility in another Member State may harm Portugal, it must request and analyse the information published there. -/
def mustRequestForeignInformation (knowsOfSignificantHarmfulEffectsInPortugal : Bool) : Bool := knowsOfSignificantHarmfulEffectsInPortugal

/-! ### Art. 28 -/

/-- Source: DL 10/2010 [decreto] art. 28 n.º 1 (vigor 2013-02-23). The approval decision is communicated within 20 days of the later of the receipt of the opinion and the end of the public consultation. -/
def approvalDeadline (opinionReceivedOn consultationEnded : Date) : Date :=
  addDays (laterOf opinionReceivedOn consultationEnded) 20

/-- Source: DL 10/2010 [decreto] art. 28 n.º 2 (vigor 2013-02-23). The project must be rejected if it conflicts with general waste principles or national plans, fails the requirements (arts. 4 to 6), or a listed unfavourable EIA, conformity, location or safety-report decision exists. -/
def mustRejectProject (conflictsWithPrinciplesOrPlans failsRequirements unfavourableEnvironmentalDecision : Bool) : Bool :=
  conflictsWithPrinciplesOrPlans || failsRequirements || unfavourableEnvironmentalDecision

/-- Source: DL 10/2010 [decreto] art. 28 n.º 3 (vigor 2013-02-23). If the operator chose simultaneous procedures (art. 23 n.º 4), approval may be given only after a favourable (or tacit) EIA outcome and after the location compatibility declaration and safety report approval. -/
def approvalAllowed (simultaneousProcedures eiaFavourableOrTacit locationDeclared safetyReportApproved : Bool) : Bool :=
  !simultaneousProcedures || (eiaFavourableOrTacit && locationDeclared && safetyReportApproved)

/-- Source: DL 10/2010 [decreto] art. 28 n.º 5 (vigor 2013-02-23). The approval is valid for two years, extendable once for the same period at the operator's request for a reason not attributable to it. -/
def approvalValidUntil (approvedOn : Date) (extended : Bool) : Date := addYears approvedOn (if extended then 4 else 2)

/-- Source: DL 10/2010 [decreto] art. 28 n.º 5 (vigor 2013-02-23). An extension is available only once, on request, and for a reason not attributable to the operator. -/
def mayExtendApproval (alreadyExtended requested reasonNotAttributableToOperator : Bool) : Bool :=
  !alreadyExtended && requested && reasonNotAttributableToOperator

/-- Source: DL 10/2010 [decreto] art. 28 n.º 6 (vigor 2013-02-23). An act authorising or licensing execution of a waste facility project is null if no approval decision was previously issued. -/
def actIsNull (authorisesExecution priorApprovalIssued : Bool) : Bool := authorisesExecution && !priorApprovalIssued

/-- With simultaneous procedures, any missing prerequisite blocks approval; without them none is needed. -/
theorem approvalAllowed_iff (s a b c : Bool) :
    approvalAllowed s a b c = true ↔ (s = false ∨ (a = true ∧ b = true ∧ c = true)) := by
  cases s <;> simp [approvalAllowed, Bool.and_eq_true, and_assoc]

/-! ### Art. 29 and art. 30 -/

/-- Source: DL 10/2010 [decreto] art. 29 n.º 2 (vigor 1900-01-01). The inspection request is in time iff made at least 40 days before the planned start of operation. -/
def inspectionRequestInTime (requestedOn plannedStart : Date) : Bool := decide (addDays requestedOn 40 ≤ plannedStart)

/-- Source: DL 10/2010 [decreto] art. 29 n.º 3 (vigor 1900-01-01). The request is accompanied by proof of compliance with the approval conditions, proof of payment of the fee, and the competent person's statement. -/
def inspectionRequestComplete (complianceProof feePaid competentPersonStatement : Bool) : Bool :=
  complianceProof && feePaid && competentPersonStatement

/-- Source: DL 10/2010 [decreto] art. 29 n.º 4 (vigor 1900-01-01). The inspection takes place within 45 days of the request. -/
def inspectionDeadline (requestedOn : Date) : Date := addDays requestedOn 45

/-- Source: DL 10/2010 [decreto] art. 29 n.º 4 (vigor 1900-01-01). The operator is notified at least 10 days before the inspection. -/
def inspectionNoticeInTime (notifiedOn inspectionOn : Date) : Bool := decide (addDays notifiedOn 10 ≤ inspectionOn)

/-- Source: DL 10/2010 [decreto] art. 29 n.º 5 (vigor 1900-01-01). The fees must be refunded if the inspection is not held within 45 days for a reason not attributable to the operator. -/
def mustRefundFees (requestedOn today : Date) (inspectionHeld : Bool) (attributableToOperator : Bool) : Bool :=
  !inspectionHeld && decide (inspectionDeadline requestedOn < today) && !attributableToOperator

/-- A request made with the minimum 40 days' notice can legally be inspected after the planned start date. -/
theorem inspection_may_follow_planned_start :
    ∃ r s, inspectionRequestInTime r s = true ∧ s < inspectionDeadline r := by
  refine ⟨⟨2024, 1, 1⟩, ⟨2024, 2, 10⟩, by decide, by decide⟩

/-- Source: DL 10/2010 [decreto] art. 30 n.º 1 (vigor 1900-01-01). The final decision is made within 10 days of the inspection. -/
def finalDecisionDeadline (inspectionOn : Date) : Date := addDays inspectionOn 10

/-- Source: DL 10/2010 [decreto] art. 30 n.º 5 (vigor 1900-01-01). The decision is communicated within 5 days. -/
def communicationDeadline (decisionOn : Date) : Date := addDays decisionOn 5

/-- Source: DL 10/2010 [decreto] art. 30 n.º 4 (vigor 1900-01-01). After a refusal under n.º 3 a), a new inspection may be requested within six months (of the refusal). -/
def newInspectionRequestInTime (refusalOn requestedOn : Date) : Bool := decide (requestedOn ≤ addMonths refusalOn 6)

/-- Outcome of the licensing application. -/
inductive Decision
  | granted
  | refused
  deriving DecidableEq, Repr

/-- Source: DL 10/2010 [decreto] art. 30 n.º 2, n.º 3 (vigor 1900-01-01). The licence is granted if the inspection report favours starting operation; it is refused if the report makes the non-conformity decisive (not favourable) or the required environmental licence was refused. Refusal of the environmental licence prevails. -/
def decision (reportFavourable environmentalLicenceRefused : Bool) : Decision :=
  if environmentalLicenceRefused then .refused else if reportFavourable then .granted else .refused

/-- Source: DL 10/2010 [decreto] art. 30 n.º 2 (vigor 1900-01-01). Literal reading of n.º 2 alone: grant iff the report is favourable. -/
def literalN2 (reportFavourable : Bool) : Decision := if reportFavourable then .granted else .refused

/-- The readings differ exactly when the report is favourable but the environmental licence was refused. -/
theorem n2_vs_n3b (f e : Bool) : decision f e ≠ literalN2 f ↔ (f = true ∧ e = true) := by
  cases f <;> cases e <;> simp [decision, literalN2]

/-! ### Art. 31 and art. 32 -/

/-- Properties of the financial guarantee required by art. 31 n.º 2. -/
structure Guarantee where
  issuedByInstitutionAuthorisedByBankOfPortugal : Bool
  autonomous : Bool
  unconditional : Bool
  irrevocable : Bool
  payableOnFirstDemand : Bool
  /-- days within which it can be paid out once demanded. -/
  liquidationDays : Nat

/-- Source: DL 10/2010 [decreto] art. 31 n.º 2 (vigor 1900-01-01). The guarantee meets every required property, and is payable within three days. -/
def guaranteeFormValid (g : Guarantee) : Bool :=
  g.issuedByInstitutionAuthorisedByBankOfPortugal && g.autonomous && g.unconditional && g.irrevocable &&
  g.payableOnFirstDemand && decide (g.liquidationDays ≤ 3)

/-- Source: DL 10/2010 [decreto] art. 31 n.º 1 (vigor 1900-01-01). The guarantee is provided after notice of the grant of the licence: it is due once the licence has been granted. -/
def guaranteeDue (decisionNotified : Bool) (d : Decision) : Bool := decisionNotified && decide (d = Decision.granted)

/-- Source: DL 10/2010 [decreto] art. 31 n.º 3 (vigor 1900-01-01). The authority must order reinforcement whenever the guarantee is insufficient (amount `required` determined under n.º 5, including after total or partial execution). -/
def mustReinforce (guaranteeAmount required : Cents) : Bool := decide (guaranteeAmount < required)

/-- Source: DL 10/2010 [decreto] art. 31 n.º 6 (vigor 1900-01-01). The amount is reviewed every five years: latest date of the next review. -/
def guaranteeReviewDue (lastReview : Date) : Date := addYears lastReview 5

/-- Source: DL 10/2010 [decreto] art. 31 n.º 7 (vigor 1900-01-01). On approval of definitive closure the guarantee is partially cancelled, keeping the amount needed for the operator's post-closure obligations: the amount that can be released. -/
def releasableOnClosure (guaranteeAmount postClosureNeed : Cents) : Cents := max 0 (guaranteeAmount - postClosureNeed)

/-- The released amount never exceeds the guarantee and never takes it below the post-closure need (when it was sufficient). -/
theorem releasable_bounds (g n : Int) (hg : 0 ≤ g) (hn : 0 ≤ n) (h : n ≤ g) :
    releasableOnClosure g n ≤ g ∧ n ≤ g - releasableOnClosure g n := by
  have e : releasableOnClosure g n = g - n := Int.max_eq_right (by omega)
  rw [e]; constructor
  · exact Int.sub_le_self g hn
  · rw [Int.sub_sub_self]; exact Int.le_refl _

/-- Source: DL 10/2010 [decreto] art. 32 n.º 2 (vigor 1900-01-01). The licence document may be issued only after the guarantee is provided. -/
def mayIssueLicenceDocument (guaranteeProvided : Bool) : Bool := guaranteeProvided

/-- Source: DL 10/2010 [decreto] art. 32 n.º 3 (vigor 1900-01-01). The licence document is sent within 5 days of receipt of proof of the guarantee. -/
def licenceDocumentSendDeadline (proofReceivedOn : Date) : Date := addDays proofReceivedOn 5

/-- Source: DL 10/2010 [decreto] art. 32 n.º 4 (vigor 1900-01-01). The licence document states classification, conditions (preparation, deposit, monitoring, emergency plans, closure), the annual activity report obligation, and, for specific licensing under art. 37, the annual report by the end of April of the following year. -/
def licenceDocumentComplete (classification conditions annualReportDuty : Bool) (specificLicensing annualReportByAprilDuty : Bool) : Bool :=
  classification && conditions && annualReportDuty && (!specificLicensing || annualReportByAprilDuty)

/-- Source: DL 10/2010 [decreto] art. 32 n.º 4 d) (vigor 1900-01-01). Last day of the annual activity report for activity in `year`: 30 April of the following year. -/
def annualActivityReportDeadline (year : Nat) : Date := ⟨year + 1, 4, 30⟩

/-! ### Art. 34 and art. 35 -/

/-- Source: DL 10/2010 [decreto] art. 34 n.º 1 (vigor 1900-01-01). The licence conditions are reassessed at intervals not exceeding three years: latest date of the next reassessment. -/
def reassessmentDeadline (lastReassessment : Date) : Date := addYears lastReassessment 3

/-- Source: DL 10/2010 [decreto] art. 34 n.º 1 (vigor 1900-01-01). A reassessment on `next` respects the periodicity iff not later than three years after the previous. -/
def reassessmentInTime (previous next : Date) : Bool := decide (next ≤ reassessmentDeadline previous)

/-- Source: DL 10/2010 [decreto] art. 34 n.º 2 (vigor 1900-01-01). The licence must be updated in line with the outcome of the reassessment. -/
def licenceMustBeUpdated (reassessmentCallsForUpdate : Bool) : Bool := reassessmentCallsForUpdate

/-- Source: DL 10/2010 [decreto] art. 35 n.º 1 (vigor 1900-01-01). The transfer request has the transferee's declaration, the identification of the competent person, and proof of the same financial guarantee. -/
def transferRequestComplete (declaration competentPersonIdentified guaranteeProof : Bool) : Bool :=
  declaration && competentPersonIdentified && guaranteeProof

/-- Status of a transfer request. -/
inductive TransferStatus
  | pending
  | granted
  | refused
  | tacitlyGranted
  deriving DecidableEq, Repr

/-- Source: DL 10/2010 [decreto] art. 35 n.º 2 (vigor 1900-01-01). The authority decides within 15 days; no decision by then is a tacit grant. -/
def transferStatus (requestedOn today : Date) (decision : Option Bool) : TransferStatus :=
  match decision with
  | some true => .granted
  | some false => .refused
  | none => if addDays requestedOn 15 < today then .tacitlyGranted else .pending

/-- Source: DL 10/2010 [decreto] art. 35 n.º 3 (vigor 1900-01-01). The transfer is recorded on the licence: it takes effect on the record once granted (expressly or tacitly). -/
def transferMustBeRecorded (s : TransferStatus) : Bool := decide (s = .granted) || decide (s = .tacitlyGranted)

/-- No decision on day 15 is still pending; on day 16 it is tacitly granted. -/
theorem transfer_tacit_cliff :
    transferStatus ⟨2024, 1, 1⟩ ⟨2024, 1, 16⟩ none = .pending ∧
    transferStatus ⟨2024, 1, 1⟩ ⟨2024, 1, 17⟩ none = .tacitlyGranted := by decide

/-! ### Art. 38 -/

/-- Provisions from which art. 38 n.º 1 exempts the facilities it describes. -/
inductive Provision
  | chapterIV | art11n6 | art12n1b | art12n1c | art13 | art18 | art50 | annexVId1
  | other
  deriving DecidableEq, Repr

/-- Source: DL 10/2010 [decreto] art. 38 n.º 1 (vigor 1900-01-01). A non-category-A facility used exclusively for inert waste and/or unpolluted soil (from prospecting, extraction, treatment and storage of minerals or quarries, or peat) is not subject to chapter IV, art. 11 n.º 6, art. 12 n.º 1 b) and c), arts. 13, 18, 50 and annex VI n.º 1 d). -/
def exemptFrom (categoryA exclusivelyInertOrUnpollutedSoil : Bool) (p : Provision) : Bool :=
  !categoryA && exclusivelyInertOrUnpollutedSoil && decide (p ≠ Provision.other)

/-- Source: DL 10/2010 [decreto] art. 38 n.º 4 (vigor 1900-01-01). CCDR opinion deadline: 15 days from receipt of the plan or, if clarification was requested, from its receipt. -/
def ccdrOpinionDeadline (planReceivedOn : Date) (clarificationReceivedOn : Option Date) : Date :=
  addDays (clarificationReceivedOn.getD planReceivedOn) 15

/-- Source: DL 10/2010 [decreto] art. 38 n.º 3 (vigor 1900-01-01). The CCDR has 10 days from receipt of the plan to request clarification, once. -/
def ccdrClarificationRequestDeadline (planReceivedOn : Date) : Date := addDays planReceivedOn 10

/-- Source: DL 10/2010 [decreto] art. 38 n.º 4 (vigor 1900-01-01). Date from which the entity's own period runs: the day the opinion arrived if on time, otherwise the opinion deadline (silence is a favourable opinion). -/
def opinionEffectiveDate (deadline : Date) (opinionGivenOn : Option Date) : Date :=
  match opinionGivenOn with
  | some d => if d ≤ deadline then d else deadline
  | none => deadline

/-- Source: DL 10/2010 [decreto] art. 38 n.º 5 (vigor 1900-01-01). The licensing entity decides on the plan within 15 days of the opinion (or of the end of the opinion period); silence is approval. -/
def planDecisionDeadline (effectiveOpinionDate : Date) : Date := addDays effectiveOpinionDate 15

/-- Source: DL 10/2010 [decreto] art. 38 n.º 5 (vigor 1900-01-01). No decision by the deadline means the plan is approved. -/
def planTacitlyApproved (effectiveOpinionDate today : Date) (decided : Bool) : Bool :=
  !decided && decide (planDecisionDeadline effectiveOpinionDate < today)

/-- A category A facility is never exempt; a qualifying one is exempt from every listed provision and from no other. -/
theorem exempt_cases (inert : Bool) (p : Provision) :
    exemptFrom true inert p = false ∧
    (p ≠ .other → exemptFrom false true p = true) ∧ exemptFrom false true .other = false := by
  refine ⟨by simp [exemptFrom], fun h => by simp [exemptFrom, h], by simp [exemptFrom]⟩

/-! ### Art. 44 -/

/-- The acts classified as offences by art. 44 n.ºs 1 to 3. -/
inductive Infraction
  -- n.º 1 (leve)
  | planChangeNotCommunicated          -- a) art. 10 n.º 7
  | monitoringPlansNotDrawnOrExecuted  -- b) art. 12 n.º 1 a)
  | occurrencesNotCommunicated         -- c) art. 12 n.º 1 b), c)
  | monitoringResultsNotCommunicated   -- d) art. 12 n.º 2, art. 13 n.º 6
  | accidentPreventionOfficerNotDesignated -- e) art. 15 n.º 3
  | wasteRecordsNotKept                -- f) art. 42 n.º 2
  -- n.º 2 (grave)
  | wastePlanBreached                  -- a) art. 10
  | correctiveMeasuresNotAdopted       -- b) art. 12 n.º 1 d)
  | closureInBreachOfArt13n1           -- c)
  | postClosureObligationsBreached     -- d) art. 13 n.ºs 3 a 5
  | accidentPolicyOrSafetySystemMissing -- e) art. 15 n.º 2
  | internalEmergencyPlanMissing       -- f) art. 16 n.º 1
  | lightIncidentDutiesBreached        -- g) art. 18
  | facilityChangeNotCommunicated      -- h) art. 33 n.º 1
  -- n.º 3 (muito grave)
  | uncontrolledWasteManagement        -- a) arts. 5 and 6
  | excessiveCyanideUse                -- b) art. 11 n.º 6
  | unlicensedOperation                -- c) art. 21
  | licenceConditionsBreached          -- d) art. 32 n.º 4 b)
  | excavationVoidFillingBreach        -- e) art. 40 n.ºs 2, 3
  | transitionalRegimeBreached         -- f) arts. 50 and 51
  deriving DecidableEq, Repr

/-- Severity classes of environmental offences (Lei 50/2006). -/
inductive Severity
  | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 10/2010 [decreto] art. 44 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). The severity of each listed offence: n.º 1 leve, n.º 2 grave, n.º 3 muito grave. -/
def Infraction.severity : Infraction → Severity
  | .planChangeNotCommunicated | .monitoringPlansNotDrawnOrExecuted | .occurrencesNotCommunicated
  | .monitoringResultsNotCommunicated | .accidentPreventionOfficerNotDesignated | .wasteRecordsNotKept => .leve
  | .wastePlanBreached | .correctiveMeasuresNotAdopted | .closureInBreachOfArt13n1 | .postClosureObligationsBreached
  | .accidentPolicyOrSafetySystemMissing | .internalEmergencyPlanMissing | .lightIncidentDutiesBreached
  | .facilityChangeNotCommunicated => .grave
  | .uncontrolledWasteManagement | .excessiveCyanideUse | .unlicensedOperation | .licenceConditionsBreached
  | .excavationVoidFillingBreach | .transitionalRegimeBreached => .muitoGrave

/-- Every offence of art. 44. -/
def allInfractions : List Infraction :=
  [.planChangeNotCommunicated, .monitoringPlansNotDrawnOrExecuted, .occurrencesNotCommunicated,
   .monitoringResultsNotCommunicated, .accidentPreventionOfficerNotDesignated, .wasteRecordsNotKept,
   .wastePlanBreached, .correctiveMeasuresNotAdopted, .closureInBreachOfArt13n1, .postClosureObligationsBreached,
   .accidentPolicyOrSafetySystemMissing, .internalEmergencyPlanMissing, .lightIncidentDutiesBreached,
   .facilityChangeNotCommunicated,
   .uncontrolledWasteManagement, .excessiveCyanideUse, .unlicensedOperation, .licenceConditionsBreached,
   .excavationVoidFillingBreach, .transitionalRegimeBreached]

/-- Forms of fault. -/
inductive FaultForm
  | intent | negligence | attempt
  deriving DecidableEq, Repr

/-- Source: DL 10/2010 [decreto] art. 44 n.º 4 (vigor 1900-01-01). Attempt and negligence are punishable as well as intent. -/
def punishable (_ : FaultForm) : Bool := true

/-- Source: DL 10/2010 [decreto] art. 44 n.º 5 (vigor 1900-01-01). Publicity of a conviction (art. 38 of Lei 50/2006) is possible for grave and muito grave offences when the concrete fine exceeds half the abstract maximum (the maximum comes from Lei 50/2006). -/
def publicityPermitted (s : Severity) (concreteFine maxFine : Cents) : Bool :=
  decide (s ≠ Severity.leve) && decide (maxFine < 2 * concreteFine)

/-- The classification has 6 leve, 8 grave and 6 muito grave offences, and lists each once. -/
theorem severity_counts :
    (allInfractions.filter (·.severity = .leve)).length = 6 ∧
    (allInfractions.filter (·.severity = .grave)).length = 8 ∧
    (allInfractions.filter (·.severity = .muitoGrave)).length = 6 ∧ allInfractions.length = 20 := by decide

/-- Publicity is never available for "leve"; exactly half the maximum is not enough, one cent more is (maximum 1000). -/
theorem publicity_cliff (f m : Cents) :
    (publicityPermitted .leve f m = false) ∧
    publicityPermitted .grave 500 1000 = false ∧ publicityPermitted .grave 501 1000 = true := by
  refine ⟨by simp [publicityPermitted], by decide, by decide⟩

end Law.Acts.DL_10_2010.P001
