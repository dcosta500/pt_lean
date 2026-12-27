import Law.Prazos.Auxiliares

/-!
# DL 102-D/2020, Anexo II (Regime Jurídico da Deposição de Resíduos em Aterro): licence, guarantee, operation, closure, tariffs, report

## Articles formalized
19 (content of the exploitation licence), 20 (financial guarantee), 21 (changes to the guarantee), 26 (monitoring and
control during operation), 27 (closure and post-closure), 29 (tariffs), 30 (monitoring report of the APA).

## Triaged (see `results/triage/DL_102_D_2020_005.jsonl`)
35 (which authority instructs the contraordenação processes: organisational; its n.º 2 is the rule
of art. 118 n.º 2 of annex I, formalized in `P004`), 37 (destination of fines: reference only).

## Modelling choices and readings
* The act has no rule for counting periods. Those of the licensing entity (arts. 20 n.º 5, 21 n.os 2
  and 3 and 27 n.º 3) belong to an administrative procedure and count in working days (Código do
  Procedimento Administrativo, art. 87 c)). The other reading counts consecutive days.
* Reports (arts. 19 n.º 1 d), 27 n.º 4 and 30 n.º 4) and the date set by the entity (art. 27 n.º 6)
  pass from a Sunday or holiday to the next working day (Código Civil, arts. 279 e) and 296). The
  180 days of art. 27 n.º 2 are an advance and the period of art. 27 n.º 7 a) is a duration: they
  count in consecutive days and years, do not pass, and the last day counts.
* "Landfill class": inert, non-hazardous, hazardous. "os restantes classes" (art. 19 n.º 1 e), art. 29 n.º 2) is every
  class other than inert.
* 19 n.º 1 b): the capacity is assessed by weight together with the maximum elevation; the volume in m3 is a required
  content of the licence but plays no part in assessing compliance (`capacityComplied` ignores it).
* 19 n.º 1 d): the 30 April deadline is applied to the activity report only; the statute does not give a date for the
  synthesis report after closure. The report year is the year the report refers to. For a landfill
  covered by annex I of the REI the date is that of the annual environmental report (n.º 2).
* 20 n.º 2: the listed forms (caução, bank guarantee, certificate of a fund, seguro-caução) are read as exhaustive.
* 20 n.º 5: the 10 days run from the day the guarantee is presented; a refusal on the last day is in
  time, and until that day has passed the guarantee is not yet deemed sufficient. Silence, a refusal
  on other grounds or a late refusal makes it so. The other reading is art. 130 n.º 2 of the Código
  do Procedimento Administrativo: a refusal whose notice is sent by the first working day after the
  term is still in time.
* 21 n.º 1: "valor inicial" is the value of the guarantee when first given; percentages are of that value and the
  stages are read as successive (the lowest stage reached applies). Cancellation c) is read as requiring closure.
* 21 n.º 3: the 15 days run from the inspection carried out, even if it came after its own 30 days.
* 26 n.º 4 and 27 n.º 7 c): the 24-hour notice and its recipients are those of art. 26 n.º 1 c). The proposal of
  corrective measures is required only for a negative effect on the environment (art. 26 n.º 1 c)).
* 27 n.º 2: the 180 days' notice concerns the informed (a) and requested (b) closure; for case c) art. 27 n.º 6 applies.
* 27 n.º 10: the closure functions apply to a landfill or to one cell, the caller chooses the unit.
  27 n.º 11: art. 26 applies after closure, so the occurrences that may affect water (art. 26 n.º 4)
  are notified too. The proposal of corrective measures is not asked for, because n.º 7 c) does not
  repeat it; the other reading takes it from art. 26 n.º 1 c) through n.º 11.
  27 n.º 12 (articulation with art. 42 of the REI) points to another regime and is not encoded.
* 29 n.º 2: tariffs must cover, over the whole life, the listed costs; revenue and costs are totals
  in cents, the closure is paid once and the post-closure expenses are an annual amount over the
  provisioned years.
* 30: the triennial period is a parameter (its last year); the report is due by 31 October of the following year.

## Findings
None. Observation, not a defect:
* `reduced_guarantee_below_art20_minimum`: the 20 % minimum of art. 20 n.º 3 binds the guarantee when given; art. 21
  lets it fall to 50 % of that value after closure, below 20 % of the investment.

## Left out
Arts. 19 n.º 4 and 20 n.os 6 and 7 (the licence and the guarantee last until the duties are met or
the entity cancels: nothing to compute); art. 30 n.os 2 and 3 (contributions to the report).
Content of annex IV, art. 63 and 81 of the RGGR, art. 14 and 42 of the REI (other texts); which entity is the
"entidade licenciadora".
-/

namespace Law.Acts.DL_102_D_2020.P005

open Law
open Law.Prazos (addMonths emFalta fimDiasUteis fimDoPrazo passaFim)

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

/-- Source: DL 102-D/2020 [anexo2] art. 19 n.º 1 d) (vigor 1900-01-01). Last day for the
annual activity report that refers to `reportYear`, for a landfill outside annex I of the REI. -/
def annualReportDeadline (reportYear : Nat) : Date := passaFim ⟨reportYear + 1, 4, 30⟩

/-- 30 April 2023 is a Sunday and 1 May a holiday. -/
example : annualReportDeadline 2022 = ⟨2023, 5, 2⟩ := by decide +kernel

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

/-- Source: DL 102-D/2020 [anexo2] art. 20 n.º 5 (vigor 2024-03-27). On `today` the guarantee
is sufficient and legally constituted: the 10 working days have passed with no refusal for
insufficiency or non-observance of n.os 1 and 2. -/
def deemedSufficient (presented today : Date) (refusal : Option Date)
    (refusalOnInsufficiencyGrounds : Bool) : Bool :=
  emFalta (fimDiasUteis presented 10) today
    (if refusalOnInsufficiencyGrounds then refusal else none)

/-- Presented on 2 March 2026, the term ends on 16 March: a refusal of that day counts, one of the
17th does not, nor one on other grounds. -/
example : deemedSufficient ⟨2026, 3, 2⟩ ⟨2026, 4, 1⟩ (some ⟨2026, 3, 16⟩) true = false ∧
    deemedSufficient ⟨2026, 3, 2⟩ ⟨2026, 4, 1⟩ (some ⟨2026, 3, 17⟩) true = true ∧
    deemedSufficient ⟨2026, 3, 2⟩ ⟨2026, 4, 1⟩ (some ⟨2026, 3, 16⟩) false = true := by
  decide +kernel

/-- Source: DL 102-D/2020 [anexo2] art. 20 n.º 8 (vigor 2024-03-27). Exemption: a multimunicipal concessionaire whose concession guarantee was altered to meet n.os 1 to 7, or a CIRVER whose caução under DL 3/2004 is sufficient and meets the article. -/
def exemptFromGuarantee (multimunicipalConcessionaire concessionGuaranteeAltered cirver cautionSufficientAndCompliant : Bool) : Bool :=
  (multimunicipalConcessionaire && concessionGuaranteeAltered) || (cirver && cautionSufficientAndCompliant)

/-- Silence makes the guarantee sufficient even if it is below the 20 % minimum, from the day after
the last one. -/
theorem silence_constitutes_even_if_deficient :
    [16, 17].map (fun d => deemedSufficient ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ none false) = [false, true] ∧
      meetsMinimumValue 1 1000 = false := by
  decide +kernel

/-! ### Article 21 -/

/-- Source: DL 102-D/2020 [anexo2] art. 21 n.º 1 (vigor 2024-03-27). Lowest percentage of the
initial guarantee value the operator may request: 0 (cancellation) after closure and the minimum
post-closure period; 50 after closure and landscape recovery; 75 once deposition reaches 50 % of the
licensed capacity; otherwise 100. -/
def lowestPercent (deposited capacity : Nat)
    (closureAndRecoveryDone postClosureMinimumElapsed : Bool) : Nat :=
  if closureAndRecoveryDone && postClosureMinimumElapsed then 0
  else if closureAndRecoveryDone then 50
  else if 0 < capacity ∧ capacity ≤ 2 * deposited then 75
  else 100

example : lowestPercent 0 100 false true = 100 ∧ lowestPercent 0 100 true true = 0 := by decide

/-- Source: DL 102-D/2020 [anexo2] art. 21 n.º 1 (vigor 2024-03-27). A requested guarantee value is admissible: at least the lowest percentage of the initial value. -/
def reductionAdmissible (initial requested : Cents) (pct : Nat) : Bool :=
  decide (initial * pct ≤ requested * 100)

/-- Source: DL 102-D/2020 [anexo2] art. 21 n.º 2 (vigor 2024-03-27). Partial reductions and cancellation depend on a conformity inspection carried out by the entity. -/
def reductionGranted (admissible inspectionDone inspectionConforms : Bool) : Bool :=
  admissible && inspectionDone && inspectionConforms

/-- Source: DL 102-D/2020 [anexo2] art. 21 n.º 2 (vigor 2024-03-27). Inspection within 30
working days of receipt of the request. -/
def inspectionDeadline (requestReceived : Date) : Date := fimDiasUteis requestReceived 30

/-- Source: DL 102-D/2020 [anexo2] art. 21 n.º 3 (vigor 2024-03-27). Decision notified within
15 working days after the inspection. -/
def decisionNotificationDeadline (inspection : Date) : Date := fimDiasUteis inspection 15

example : inspectionDeadline ⟨2026, 3, 2⟩ = ⟨2026, 4, 14⟩ ∧
    decisionNotificationDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 23⟩ := by
  decide +kernel

/-- Progress never raises the lowest admissible percentage. -/
theorem lowestPercent_antitone (d c : Nat) (a b : Bool) :
    lowestPercent d c a true ≤ lowestPercent d c a b ∧ lowestPercent d c true b ≤ lowestPercent d c false b := by
  unfold lowestPercent
  constructor <;> cases a <;> cases b <;> simp <;> split <;> omega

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

/-! ### Article 27 -/

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 1 (vigor 1900-01-01). Closure of a landfill (or, by n.º 10, of a cell) may begin only if the licence conditions are met and the entity informed, or the entity authorised it at the operator's request, or the entity decided it with reasons. -/
def mayStartClosure (licenceConditionsMet entityInformed authorisedOnRequest reasonedDecision : Bool) : Bool :=
  (licenceConditionsMet && entityInformed) || authorisedOnRequest || reasonedDecision

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 2 (vigor 1900-01-01). The information or
request comes with the updated closure plan, at least 180 days before the planned start of closure.
-/
def closureNoticeOk (updatedPlanAttached : Bool) (notice plannedStart : Date) : Bool :=
  updatedPlanAttached && decide (notice.toDays + 180 ≤ plannedStart.toDays)

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 3 (vigor 1900-01-01). The entity decides on the
start of closure within 90 working days of receiving the operator's request. -/
def closureDecisionDeadline (requestReceived : Date) : Date := fimDiasUteis requestReceived 90

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 4 (vigor 1900-01-01). Closure completion report
due within 90 days after the closure is completed. -/
def closureReportDeadline (closureCompleted : Date) : Date := fimDoPrazo closureCompleted 90

/-- 90 days from 5 January 2026 end on Easter Sunday. -/
example : closureReportDeadline ⟨2026, 1, 5⟩ = ⟨2026, 4, 6⟩ := by decide +kernel

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 5 (vigor 1900-01-01). Definitively closed only after an approval decision formally communicated to the operator, following an inspection with the public entities and analysis of the closure report. -/
def definitivelyClosed (approvalDecision formallyCommunicated inspectionWithEntities closureReportAnalysed : Bool) : Bool :=
  approvalDecision && formallyCommunicated && inspectionWithEntities && closureReportAnalysed

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 6 (vigor 1900-01-01). After a decision under
n.º 1 c) the updated plan is presented by the date the entity sets. -/
def planUpdateOnTime (submitted entityDeadline : Date) : Bool :=
  decide (submitted ≤ passaFim entityDeadline)

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 7 a) and n.º 9 (vigor 1900-01-01). On `day` the
maintenance and control duty lasts: from the definitive closure (`none`: not closed) to the last day
of the period set in the licence. -/
def postClosureDutyActive (definitiveClosure : Option Date) (licencePeriodYears : Nat)
    (day : Date) : Bool :=
  definitiveClosure.any fun closure =>
    decide (closure ≤ day) && decide (day ≤ addMonths closure (12 * licencePeriodYears))

example : [10, 11].map (fun d => postClosureDutyActive (some ⟨2026, 1, 10⟩) 5 ⟨2031, 1, d⟩) =
    [true, false] := by decide

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 7 b) (vigor 1900-01-01). Prevention measures follow the ANR procedures, or without them the best available techniques, and EU recognised methodologies when applicable. -/
def preventionOk (anrProceduresExist followsANR followsBAT euMethodApplicable usesEUMethod : Bool) : Bool :=
  (if anrProceduresExist then followsANR else followsBAT) && (!euMethodApplicable || usesEUMethod)

/-- Source: DL 102-D/2020 [anexo2] art. 27 n.º 7 c) and d), n.os 8 and 11 (vigor 1900-01-01).
Post-closure: a negative effect, and any occurrence that may affect water resources, are notified
within 24 hours as in art. 26. -/
def postClosureNoticeOk (reiAnnexI : Bool) (f : Finding) (n : Option Notice) : Bool :=
  if mustNotify f then
    match n with
    | none => false
    | some n => noticeInTime reiAnnexI n
  else true

/-- An anomaly that may affect water, with no contamination yet, has to be notified. -/
example : postClosureNoticeOk false ⟨false, false, false, true⟩ none = false := by decide

/-- A request of 2 March 2026 for a closure that starts 180 days later is decided by 10 July. -/
example : closureNoticeOk true ⟨2026, 3, 2⟩ ⟨2026, 8, 29⟩ = true ∧
    closureNoticeOk true ⟨2026, 3, 2⟩ ⟨2026, 8, 28⟩ = false ∧
    closureDecisionDeadline ⟨2026, 3, 2⟩ = ⟨2026, 7, 10⟩ := by
  decide +kernel

/-! ### Article 29 -/

/-- The costs of art. 29 n.º 2, over the whole life of the landfill. -/
structure LandfillCosts where
  installation : Cents
  operation : Cents
  guarantee : Cents
  compensation : Cents
  /-- Closure, paid once. -/
  closure : Cents
  /-- Maintenance and control after closure, per year. -/
  annualPostClosure : Cents

/-- Source: DL 102-D/2020 [anexo2] art. 29 n.º 2 (vigor 1900-01-01). The tariffs cover all the
costs, with the post-closure ones provisioned over at least the minimum years of the class (30; 5
for inert). -/
def tariffsCompliant (cls : LandfillClass) (revenue : Cents) (costs : LandfillCosts)
    (provisionedYears : Nat) : Bool :=
  decide (minPostClosureYears cls ≤ provisionedYears) &&
    decide (costs.installation + costs.operation + costs.guarantee + costs.compensation +
      costs.closure + costs.annualPostClosure * provisionedYears ≤ revenue)

/-- A closure of 1 000 is not covered by a revenue of 500 that pays for the rest. -/
example : [0, 1000].map (fun closure =>
    tariffsCompliant .inert 500 ⟨100, 100, 100, 100, closure, 20⟩ 5) = [true, false] := by decide

/-! ### Article 30 -/

/-- Source: DL 102-D/2020 [anexo2] art. 30 n.º 1 (vigor 1900-01-01). The APA prepares the implementation report every three years: the monitored period ends `lastYear` and the next ends three years later. -/
def nextReportPeriodEnd (lastYear : Nat) : Nat := lastYear + 3

/-- Source: DL 102-D/2020 [anexo2] art. 30 n.º 4 (vigor 1900-01-01). The report is sent to
the Assembleia da República and published on the APA portal by 31 October of the year after the
monitored period. -/
def monitoringReportDeadline (periodLastYear : Nat) : Date :=
  passaFim ⟨periodLastYear + 1, 10, 31⟩

/-- 31 October 2027 is a Sunday and 1 November a holiday. -/
example : monitoringReportDeadline 2026 = ⟨2027, 11, 2⟩ := by decide +kernel

/-- Source: DL 102-D/2020 [anexo2] art. 30 n.º 4 (vigor 1900-01-01). The report is in time if both sending and publication are on or before the deadline. -/
def monitoringReportOnTime (periodLastYear : Nat) (sentToAR published : Date) : Bool :=
  decide (sentToAR ≤ monitoringReportDeadline periodLastYear) && decide (published ≤ monitoringReportDeadline periodLastYear)

end Law.Acts.DL_102_D_2020.P005
