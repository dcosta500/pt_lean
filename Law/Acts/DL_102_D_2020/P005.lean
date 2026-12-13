import Law.Common

/-!
# DL 102-D/2020, Anexo II (Regime Jurídico da Deposição de Resíduos em Aterro): licence, guarantee, operation, closure, tariffs, report

## Articles formalized
19 (content of the exploitation licence), 20 (financial guarantee), 21 (changes to the guarantee), 26 (monitoring and
control during operation), 27 (closure and post-closure), 29 (tariffs), 30 (monitoring report of the APA).

## Triaged (see `results/triage/DL_102_D_2020_005.jsonl`)
35 (which authority instructs the contraordenação processes: organisational), 37 (destination of fines: reference only).

## Modelling choices and readings
* Periods counted in days are plain calendar-day arithmetic on day numbers (`Nat`); the statute does not say whether
  they are continuous or working days, and nothing here moves an end to an open day.
* "Landfill class": inert, non-hazardous, hazardous. "os restantes classes" (art. 19 n.º 1 e), art. 29 n.º 2) is every
  class other than inert.
* 19 n.º 1 b): the capacity is assessed by weight together with the maximum elevation; the volume in m3 is a required
  content of the licence but plays no part in assessing compliance (`capacityComplied_ignores_volume`).
* 19 n.º 1 d): the 30 April deadline is applied to the activity report only; the statute does not give a date for the
  synthesis report after closure. The report year is the year the report refers to.
* 20 n.º 2: the listed forms (caução, bank guarantee, certificate of a fund, seguro-caução) are read as exhaustive.
* 20 n.º 5: the 10 days run from the day the guarantee is presented; a refusal on the tenth day is in time. Silence, or
  a refusal on other grounds, or a late refusal, makes the guarantee sufficient and legally constituted.
* 21 n.º 1: "valor inicial" is the value of the guarantee when first given; percentages are of that value and the
  stages are read as successive (the lowest stage reached applies). Cancellation c) is read as requiring closure.
* 26 n.º 4 and 27 n.º 7 c): the 24-hour notice and its recipients are those of art. 26 n.º 1 c). The proposal of
  corrective measures is required only for a negative effect on the environment (art. 26 n.º 1 c)).
* 27 n.º 2: the 180 days' notice concerns the informed (a) and requested (b) closure; for case c) art. 27 n.º 6 applies.
* 27 n.º 10: the closure functions apply to a landfill or to one cell, the caller chooses the unit.
  27 n.º 11 (arts. 26 applies to closure and post-closure) is reflected by reusing the art. 26 notice functions.
  27 n.º 12 (articulation with art. 42 of the REI) points to another regime and is not encoded.
* 29 n.º 2: tariffs must cover, over the whole life, the listed costs; revenue and costs are totals in cents, the
  post-closure expenses are an annual amount over the provisioned years.
* 30: the triennial period is a parameter (its last year); the report is due by 31 October of the following year.

## Findings
None. Observations, which are not defects:
* `reduced_guarantee_below_art20_minimum`: the 20 % minimum of art. 20 n.º 3 binds the guarantee when given; art. 21
  lets it fall to 50 % of that value after closure, below 20 % of the investment.
* `licence_period_may_exceed_tariff_floor`: the post-closure period of the licence (art. 19 e)) may exceed what
  art. 29 n.º 2 requires the tariffs to provision, since both only fix a minimum.

## Left out
Content of annex IV, art. 63 and 81 of the RGGR, art. 14 and 42 of the REI (other texts); which entity is the
"entidade licenciadora".
-/

namespace Law.Acts.DL_102_D_2020.P005

open Law

/-- Landfill classes of the regime. -/
inductive LandfillClass where
  | inert | nonHazardous | hazardous
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo2] art. 19 n.º 1 e) (vigor 1900-01-01). Minimum post-closure maintenance and control period in years: 5 for inert landfills, 30 for the other classes. -/
def minPostClosureYears : LandfillClass → Nat
  | .inert => 5
  | _ => 30

/-- Content of an exploitation licence, as far as art. 19 requires it. `none` means the item is missing. -/
structure LicenceContent where
  refersRGGR63Conditions : Bool
  classification : Option LandfillClass
  capacityTonnes : Option Nat
  capacityM3 : Option Nat
  maxElevation : Option Nat
  hasExploitationConditions : Bool
  hasMonitoringProgramme : Bool
  programmeMeetsAnnexIVPartA : Bool
  hasEmergencyPlans : Bool
  hasProvisionalClosureRequirements : Bool
  annualReportClause : Bool
  closureSynthesisReportClause : Bool
  postClosureYears : Option Nat

/-- Source: DL 102-D/2020 [anexo2] art. 19 n.º 1 alíneas a) a e) (vigor 1900-01-01). A licence has the required content: RGGR art. 63 conditions, classification, capacity in tonnes and m3 and maximum elevation, conditions and programme, report clauses, and a post-closure period not below the minimum of its class. -/
def licenceComplete (c : LicenceContent) : Bool :=
  c.refersRGGR63Conditions && c.classification.isSome && c.capacityTonnes.isSome && c.capacityM3.isSome
    && c.maxElevation.isSome && c.hasExploitationConditions && c.hasMonitoringProgramme
    && c.programmeMeetsAnnexIVPartA && c.hasEmergencyPlans && c.hasProvisionalClosureRequirements
    && c.annualReportClause && c.closureSynthesisReportClause
    && (match c.classification, c.postClosureYears with
        | some k, some n => decide (minPostClosureYears k ≤ n)
        | _, _ => false)

/-- Source: DL 102-D/2020 [anexo2] art. 19 n.º 1 b) (vigor 1900-01-01). Compliance with the licensed capacity: deposited weight within the capacity in tonnes together with the elevation within the maximum elevation; the volume is not used. -/
def capacityComplied (c : LicenceContent) (depositedTonnes : Nat) (_depositedM3 : Nat) (elevation : Nat) : Bool :=
  match c.capacityTonnes, c.maxElevation with
  | some t, some e => decide (depositedTonnes ≤ t) && decide (elevation ≤ e)
  | _, _ => false

/-- The volume does not affect the capacity assessment. -/
theorem capacityComplied_ignores_volume (c : LicenceContent) (t v v' e : Nat) :
    capacityComplied c t v e = capacityComplied c t v' e := rfl

/-- Source: DL 102-D/2020 [anexo2] art. 19 n.º 1 d) (vigor 1900-01-01). Last day for the annual activity report that refers to `reportYear`: 30 April of the following year. -/
def annualReportDeadline (reportYear : Nat) : Date := ⟨reportYear + 1, 4, 30⟩

/-- Source: DL 102-D/2020 [anexo2] art. 19 n.º 1 d) (vigor 1900-01-01). The activity report sent on `sent` is in time. -/
def annualReportOnTime (reportYear : Nat) (sent : Date) : Bool :=
  decide (sent ≤ annualReportDeadline reportYear)

/-- Where the activity and synthesis reports go. -/
inductive ReportChannel where
  | toLicensingEntity
  | integratedInREIAnnualEnvironmentalReport
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo2] art. 19 n.º 2 (vigor 1900-01-01). A landfill covered by annex I of the REI integrates the reports in the annual environmental report of art. 14 REI. -/
def reportChannel (coveredByREIAnnexI : Bool) : ReportChannel :=
  if coveredByREIAnnexI then .integratedInREIAnnualEnvironmentalReport else .toLicensingEntity

/-- Source: DL 102-D/2020 [anexo2] art. 19 n.º 3 (vigor 1900-01-01). The operator is compliant only if it meets the licence and every other applicable rule. -/
def operatorCompliant (licenceConditionsMet otherRulesMet : Bool) : Bool :=
  licenceConditionsMet && otherRulesMet

/-- Meeting the licence alone does not make the operator compliant. -/
theorem licence_alone_not_enough : operatorCompliant true false = false := rfl

/-- Source: DL 102-D/2020 [anexo2] art. 19 n.º 4 (vigor 1900-01-01). The licence stays in force while the holder's obligations (closure, post-closure) are not fully met. -/
def licenceInForce (obligationsOutstanding : Bool) : Bool := obligationsOutstanding

/-- Source: DL 102-D/2020 [anexo2] art. 19 n.º 4 (vigor 1900-01-01). A partial revocation under art. 81 RGGR is acceptable only if it safeguards closure and post-closure matters. -/
def partialRevocationAcceptable (safeguardsClosureAndPostClosure : Bool) : Bool := safeguardsClosureAndPostClosure

/-! ### Article 20 -/

/-- Forms of guarantee listed in art. 20 n.º 2; `other` is any other form. -/
inductive GuaranteeForm where
  | caucao | bankGuarantee | fundCertificate | seguroCaucao | other
  deriving DecidableEq, Repr

/-- A financial guarantee. -/
structure Guarantee where
  issuerInEUorEEA : Bool
  autonomous : Bool
  unconditional : Bool
  irrevocable : Bool
  payableOnFirstDemand : Bool
  settlementDays : Nat
  form : GuaranteeForm
  meetsAllPurposesOfN1 : Bool
  value : Cents

/-- Source: DL 102-D/2020 [anexo2] art. 20 n.º 2 (vigor 2024-03-27). Requirements of the guarantee: issuer authorised in the EU or EEA, autonomous, unconditional, irrevocable, on first demand, settled within three days, one of the listed forms, serving all the purposes of n.º 1. -/
def guaranteeFormOk (g : Guarantee) : Bool :=
  g.issuerInEUorEEA && g.autonomous && g.unconditional && g.irrevocable && g.payableOnFirstDemand
    && decide (g.settlementDays ≤ 3) && decide (g.form ≠ .other) && g.meetsAllPurposesOfN1

/-- Source: DL 102-D/2020 [anexo2] art. 20 n.º 3 (vigor 2024-03-27). Global investment: land plus construction plus equipment needed for operation, in cents. -/
def globalInvestment (land construction equipment : Cents) : Cents := land + construction + equipment

/-- Source: DL 102-D/2020 [anexo2] art. 20 n.º 3 (vigor 2024-03-27). The guarantee value is at least 20 % of the global investment. -/
def meetsMinimumValue (value investment : Cents) : Bool :=
  decide (scaled investment 20000 ≤ value * 100000)

/-- Source: DL 102-D/2020 [anexo2] art. 20 n.º 1 and n.º 4 (vigor 2024-03-27). With the licence request the operator delivers proof of the guarantee, and with it an explanatory note of the calculation. -/
def guaranteeDeliveryComplete (proofDeliveredWithRequest explanatoryNoteAttached : Bool) : Bool :=
  proofDeliveredWithRequest && explanatoryNoteAttached

/-- Source: DL 102-D/2020 [anexo2] art. 20 n.º 5 (vigor 2024-03-27). The guarantee is sufficient and legally constituted unless the entity refuses it, on grounds of insufficiency or non-observance of n.os 1 and 2, within 10 days of presentation. -/
def deemedSufficient (presentedDay : Nat) (refusalDay : Option Nat) (refusalOnInsufficiencyGrounds : Bool) : Bool :=
  match refusalDay with
  | none => true
  | some r => !(decide (r ≤ presentedDay + 10) && refusalOnInsufficiencyGrounds)

/-- Source: DL 102-D/2020 [anexo2] art. 20 n.º 6 (vigor 2024-03-27). After total or partial execution the operator must prove reinforcement or a new guarantee. -/
def mustReinforceAfterExecution (executedTotallyOrPartially : Bool) : Bool := executedTotallyOrPartially

/-- Source: DL 102-D/2020 [anexo2] art. 20 n.º 7 (vigor 2024-03-27). The guarantee stays in force until cancelled, in whole or part, by written communication of the entity to the issuer. -/
def guaranteeInForce (cancelledByWrittenCommunication : Bool) : Bool := !cancelledByWrittenCommunication

/-- Source: DL 102-D/2020 [anexo2] art. 20 n.º 8 (vigor 2024-03-27). Exemption: a multimunicipal concessionaire whose concession guarantee was altered to meet n.os 1 to 7, or a CIRVER whose caução under DL 3/2004 is sufficient and meets the article. -/
def exemptFromGuarantee (multimunicipalConcessionaire concessionGuaranteeAltered cirver cautionSufficientAndCompliant : Bool) : Bool :=
  (multimunicipalConcessionaire && concessionGuaranteeAltered) || (cirver && cautionSufficientAndCompliant)

/-- Silence makes the guarantee sufficient even if it is below the 20 % minimum. -/
theorem silence_constitutes_even_if_deficient :
    deemedSufficient 0 none false = true ∧ meetsMinimumValue 1 1000 = false := by decide

/-- A refusal after the tenth day, or on other grounds, does not prevent the guarantee from being sufficient. -/
theorem late_or_other_refusal_ineffective (p r : Nat) (h : p + 10 < r) :
    deemedSufficient p (some r) true = true ∧ deemedSufficient p (some r) false = true := by
  simp [deemedSufficient]
  omega

/-! ### Article 21 -/

/-- Source: DL 102-D/2020 [anexo2] art. 21 n.º 1 (vigor 2024-03-27). Lowest percentage of the initial guarantee value the operator may request: 0 (cancellation) after the minimum post-closure period; 50 after closure and landscape recovery; 75 once deposition reaches 50 % of the licensed capacity; otherwise 100. -/
def lowestPercent (deposited capacity : Nat) (closureAndRecoveryDone postClosureMinimumElapsed : Bool) : Nat :=
  if postClosureMinimumElapsed then 0
  else if closureAndRecoveryDone then 50
  else if capacity ≤ 2 * deposited then 75
  else 100

/-- Source: DL 102-D/2020 [anexo2] art. 21 n.º 1 (vigor 2024-03-27). A requested guarantee value is admissible: at least the lowest percentage of the initial value. -/
def reductionAdmissible (initial requested : Cents) (pct : Nat) : Bool :=
  decide (initial * pct ≤ requested * 100)

/-- Source: DL 102-D/2020 [anexo2] art. 21 n.º 2 (vigor 2024-03-27). Partial reductions and cancellation depend on a conformity inspection carried out by the entity. -/
def reductionGranted (admissible inspectionDone inspectionConforms : Bool) : Bool :=
  admissible && inspectionDone && inspectionConforms

/-- Source: DL 102-D/2020 [anexo2] art. 21 n.º 2 (vigor 2024-03-27). Inspection within 30 days of receipt of the request. -/
def inspectionDeadline (requestReceivedDay : Nat) : Nat := requestReceivedDay + 30

/-- Source: DL 102-D/2020 [anexo2] art. 21 n.º 3 (vigor 2024-03-27). Decision notified within 15 days after the inspection. -/
def decisionNotificationDeadline (inspectionDay : Nat) : Nat := inspectionDay + 15

/-- Progress never raises the lowest admissible percentage. -/
theorem lowestPercent_antitone (d c : Nat) (a b : Bool) :
    lowestPercent d c a true ≤ lowestPercent d c a b ∧ lowestPercent d c true b ≤ lowestPercent d c false b := by
  unfold lowestPercent
  constructor <;> cases a <;> cases b <;> simp <;> split <;> omega

/-- The percentage is never above 100 and cancellation is 0. -/
theorem lowestPercent_le (d c : Nat) (a b : Bool) : lowestPercent d c a b ≤ 100 := by
  unfold lowestPercent; split <;> try omega
  split <;> try omega
  split <;> omega

/-- After the minimum post-closure period the guarantee can be cancelled whatever the value requested (0 is admissible). -/
theorem cancellation_admissible (d c : Nat) (a : Bool) (i r : Cents) (hr : 0 ≤ r) :
    reductionAdmissible i r (lowestPercent d c a true) = true := by
  unfold reductionAdmissible lowestPercent
  simp
  exact Int.mul_nonneg hr (by decide)

/-- The 20 % minimum of art. 20 n.º 3 is for the guarantee when given: after closure the guarantee can fall to 50 %
of it, which is 10 % of the investment when the guarantee was the minimum. -/
theorem reduced_guarantee_below_art20_minimum :
    ∃ investment initial reduced : Cents,
      meetsMinimumValue initial investment = true ∧
      reductionAdmissible initial reduced (lowestPercent 0 100 true false) = true ∧
      meetsMinimumValue reduced investment = false :=
  ⟨100000, 20000, 10000, by decide, by decide, by decide⟩

/-! ### Article 26 -/

/-- What a monitoring operation revealed. -/
structure Finding where
  airContamination : Bool
  soilContamination : Bool
  surfaceOrGroundwaterContamination : Bool
  occurrenceAffectingWaterResources : Bool

/-- Source: DL 102-D/2020 [anexo2] art. 26 n.º 2 (vigor 2024-03-27). Negative effect on the environment: any indication of contamination of air, soil or surface or groundwater. -/
def negativeEffect (f : Finding) : Bool :=
  f.airContamination || f.soilContamination || f.surfaceOrGroundwaterContamination

/-- Source: DL 102-D/2020 [anexo2] art. 26 n.º 1 c) and n.º 4 (vigor 2024-03-27). Notice is due for a negative effect, and, independently of one, for any occurrence, anomaly or accident likely to affect water resources. -/
def mustNotify (f : Finding) : Bool := negativeEffect f || f.occurrenceAffectingWaterResources

/-- A notice given by the operator. -/
structure Notice where
  hoursAfterDetection : Nat
  toLicensingEntity : Bool
  toIGAMAOT : Bool
  toAPA : Bool
  proposesCorrectiveMeasures : Bool

/-- Source: DL 102-D/2020 [anexo2] art. 26 n.º 1 c) and n.º 4 (vigor 2024-03-27). Notice within 24 hours to the licensing entity and IGAMAOT, and to the APA if the installation is under annex I of the REI. -/
def noticeInTime (reiAnnexI : Bool) (n : Notice) : Bool :=
  decide (n.hoursAfterDetection ≤ 24) && n.toLicensingEntity && n.toIGAMAOT && (!reiAnnexI || n.toAPA)

/-- Source: DL 102-D/2020 [anexo2] art. 26 n.º 1 c) (vigor 2024-03-27). Full duty on a finding: no duty if nothing to notify; otherwise a notice in time, and, for a negative effect, with a proposal of corrective measures. -/
def notificationDutyMet (reiAnnexI : Bool) (f : Finding) (n : Option Notice) : Bool :=
  if mustNotify f then
    match n with
    | none => false
    | some n => noticeInTime reiAnnexI n && (!negativeEffect f || n.proposesCorrectiveMeasures)
  else true

/-- A laboratory. -/
structure Laboratory where
  accreditedUnderReg765_2008ForTheTests : Bool
  locatedInPortugal : Bool
  accreditedByIPAC : Bool

/-- Source: DL 102-D/2020 [anexo2] art. 26 n.º 3 (vigor 2024-03-27). Accredited laboratory: accredited under Regulation (CE) 765/2008 for the tests, and by IPAC if located in Portugal. -/
def laboratoryAccredited (l : Laboratory) : Bool :=
  l.accreditedUnderReg765_2008ForTheTests && (!l.locatedInPortugal || l.accreditedByIPAC)

/-- Source: DL 102-D/2020 [anexo2] art. 26 n.º 1 a), b), d), e) (vigor 2024-03-27). Operator conduct during operation: executes the licensed programme, applies best available techniques, executes corrective measures at its own expense, and uses accredited laboratories for admissibility and monitoring analyses. -/
def operationConductOk (executesProgramme appliesBAT correctiveMeasuresAtOwnExpense : Bool) (labs : List Laboratory) : Bool :=
  executesProgramme && appliesBAT && correctiveMeasuresAtOwnExpense && labs.all laboratoryAccredited

/-- An occurrence affecting water resources must be notified even if no negative effect was revealed. -/
theorem water_occurrence_notifiable (f : Finding) (h : f.occurrenceAffectingWaterResources = true) :
    mustNotify f = true := by simp [mustNotify, h]

/-- A late notice never satisfies the duty. -/
theorem late_notice_fails (r : Bool) (n : Notice) (h : 24 < n.hoursAfterDetection) : noticeInTime r n = false := by
  simp [noticeInTime]; omega

/-! ### Article 27 -/

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 1 (vigor 1900-01-01). Closure of a landfill (or, by n.º 10, of a cell) may begin only if the licence conditions are met and the entity informed, or the entity authorised it at the operator's request, or the entity decided it with reasons. -/
def mayStartClosure (licenceConditionsMet entityInformed authorisedOnRequest reasonedDecision : Bool) : Bool :=
  (licenceConditionsMet && entityInformed) || authorisedOnRequest || reasonedDecision

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 2 (vigor 1900-01-01). The information or request comes with the updated closure plan, at least 180 days before the planned start of closure. -/
def closureNoticeOk (updatedPlanAttached : Bool) (noticeDay plannedStartDay : Nat) : Bool :=
  updatedPlanAttached && decide (noticeDay + 180 ≤ plannedStartDay)

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 3 (vigor 1900-01-01). The entity decides on the start of closure within 90 days of receiving the operator's request. -/
def closureDecisionDeadline (requestReceivedDay : Nat) : Nat := requestReceivedDay + 90

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 4 (vigor 1900-01-01). Closure completion report due within 90 days after the closure is completed. -/
def closureReportDeadline (closureCompletedDay : Nat) : Nat := closureCompletedDay + 90

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 5 (vigor 1900-01-01). Definitively closed only after an approval decision formally communicated to the operator, following an inspection with the public entities and analysis of the closure report. -/
def definitivelyClosed (approvalDecision formallyCommunicated inspectionWithEntities closureReportAnalysed : Bool) : Bool :=
  approvalDecision && formallyCommunicated && inspectionWithEntities && closureReportAnalysed

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 6 (vigor 1900-01-01). After a decision under n.º 1 c) the updated plan is presented by the deadline the entity sets. -/
def planUpdateOnTime (submittedDay entityDeadlineDay : Nat) : Bool := decide (submittedDay ≤ entityDeadlineDay)

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 7 a) and n.º 9 (vigor 1900-01-01). Maintenance and control duty after definitive closure lasts the period set in the licence; the approval of closure does not end the licence conditions. -/
def postClosureDutyActive (closedDefinitively : Bool) (yearsSinceClosure licencePeriodYears : Nat) : Bool :=
  closedDefinitively && decide (yearsSinceClosure < licencePeriodYears)

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 7 b) (vigor 1900-01-01). Prevention measures follow the ANR procedures, or without them the best available techniques, and EU recognised methodologies when applicable. -/
def preventionOk (anrProceduresExist followsANR followsBAT euMethodApplicable usesEUMethod : Bool) : Bool :=
  (if anrProceduresExist then followsANR else followsBAT) && (!euMethodApplicable || usesEUMethod)

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 7 c) and d) and n.º 8 (vigor 1900-01-01). Post-closure: any indication of contamination of air, soil or water is a negative effect, notified within 24 hours as in art. 26, and corrective measures are executed at the operator's expense. -/
def postClosureNoticeOk (reiAnnexI : Bool) (f : Finding) (n : Option Notice) : Bool :=
  if negativeEffect f then
    match n with
    | none => false
    | some n => noticeInTime reiAnnexI n
  else true

/-- A request made with the notice of n.º 2 is decided (n.º 3) before the planned start of closure. -/
theorem decision_before_planned_start (a s : Nat) (h : closureNoticeOk true a s = true) :
    closureDecisionDeadline a ≤ s := by
  simp [closureNoticeOk, closureDecisionDeadline] at *
  omega

/-- The post-closure duty is not discharged by the approval of closure alone: with an approved, communicated closure
the duty is active until the licence period runs out. -/
theorem postClosure_survives_approval (y p : Nat) (h : y < p) :
    postClosureDutyActive (definitivelyClosed true true true true) y p = true := by
  simp [postClosureDutyActive, definitivelyClosed, h]

/-- Closure is not definitive on approval alone. -/
theorem approval_alone_not_definitive : definitivelyClosed true false true true = false := rfl

/-! ### Article 29 -/

/-- Source: DL 102-D/2020 [anexo2] art. 29 n.º 1 and n.º 2 (vigor 1900-01-01). Tariffs charged by the operator to users cover installation and operating costs, guarantee cost, compensation, and foreseeable closure and post-closure costs provisioned over at least the minimum years of the class (30; 5 for inert). -/
def tariffsCompliant (cls : LandfillClass) (revenue installation operation guaranteeCost compensation annualPostClosureCost : Cents)
    (provisionedYears : Nat) : Bool :=
  decide (minPostClosureYears cls ≤ provisionedYears)
    && decide (installation + operation + guaranteeCost + compensation + annualPostClosureCost * provisionedYears ≤ revenue)

/-- The post-closure minimum of art. 29 n.º 2 equals the licence minimum of art. 19 n.º 1 e), for every class. -/
theorem tariff_and_licence_minimum_agree (cls : LandfillClass) :
    tariffsCompliant cls 0 0 0 0 0 0 (minPostClosureYears cls) = true := by
  cases cls <;> decide

/-- A licence with a post-closure period above the tariff minimum is complete, though the tariffs need only cover the minimum. -/
theorem licence_period_may_exceed_tariff_floor :
    ∃ c : LicenceContent, licenceComplete c = true ∧
      ∃ n, c.postClosureYears = some n ∧ minPostClosureYears .nonHazardous < n ∧
        tariffsCompliant .nonHazardous 0 0 0 0 0 0 (minPostClosureYears .nonHazardous) = true :=
  ⟨⟨true, some .nonHazardous, some 1, some 1, some 1, true, true, true, true, true, true, true, some 40⟩,
    by decide, 40, rfl, by decide, by decide⟩

/-! ### Article 30 -/

/-- Source: DL 102-D/2020 [anexo2] art. 30 n.º 1 (vigor 1900-01-01). The APA prepares the implementation report every three years: the monitored period ends `lastYear` and the next ends three years later. -/
def nextReportPeriodEnd (lastYear : Nat) : Nat := lastYear + 3

/-- Source: DL 102-D/2020 [anexo2] art. 30 n.º 4 (vigor 1900-01-01). The report is sent to the Assembleia da República and published on the APA portal by 31 October of the year after the monitored period. -/
def monitoringReportDeadline (periodLastYear : Nat) : Date := ⟨periodLastYear + 1, 10, 31⟩

/-- Source: DL 102-D/2020 [anexo2] art. 30 n.º 2 and n.º 3 and n.º 4 (vigor 1900-01-01). The report is in time if both sending and publication are on or before the deadline. -/
def monitoringReportOnTime (periodLastYear : Nat) (sentToAR published : Date) : Bool :=
  decide (sentToAR ≤ monitoringReportDeadline periodLastYear) && decide (published ≤ monitoringReportDeadline periodLastYear)

end Law.Acts.DL_102_D_2020.P005
