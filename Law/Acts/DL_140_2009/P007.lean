import Law.Common

/-!
# DL 140/2009 — works and interventions on cultural property (batch 007)

Decreto-Lei n.º 140/2009, DR I série n.º 113, 2009-06-15 (regime of studies, projects, reports, works and
interventions on classified cultural property).

## Articles formalized ([corpo])
5 (author of the prior report: higher education, 5 years post-degree experience, relevance),
6 (complementary information: 10-day window, suspension of the decision period, continuation option),
7 (prior inspection: optional 15 days / mandatory 20 days for national-interest property, capped by the decision
period), 10 (final report within 30 days of completion), 11 (contents of the final report; 20 / 30-day periods for
additional elements), 18 (author of the prior report for movable property: legally recognised qualification list,
5 years), 20 (decision in 20 days, one extension of equal length), 21 (refusal grounds, ≥ 10-day cure period,
substitution of the director), 22 (direction / execution qualifications, change of director, 15-day opinion),
24 (suspension of works, 48 h communication, 20-day decision on resumption), 27 (coercive works and deposit,
30-day voluntary payment then tax enforcement), 28 (coima frames 500–3 500 € / 3 500–25 000 €, six offences),
31 (60 % State / 40 % heritage administration), 42 (entry into force 180 days after publication).

## Modelling choices and readings
* Periods are counted in days elapsed since the stated trigger (an input); art. 24 n.º 2 in hours.
  The DB text does not say whether days are working or calendar days; the counting rule is left to the caller.
* Art. 6 n.º 1: a request for complementary information made after the 10-day window is read as out of time and
  therefore without suspensive effect (`lateRequest_noSuspension`). The suspension runs from the request to the
  delivery of the information or, under n.º 3, to the request for continuation of the procedure.
* Art. 7: the 15-day inspection applies when the administration deems it necessary (Bool input); the 20-day one is
  mandatory for property classified of national interest. N.º 3 caps either period by the decision period
  (an input: the chapter II decision periods are not in this batch).
* Art. 18 n.º 2: qualifications are an enumerated type; the post-Bologna route needs licenciatura *and* mestrado.
  "Relevante", "adequada", foreign-course recognition are Bool inputs.
* Art. 22 n.º 2 points only to n.ºs 2 and 3 of art. 18, so execution needs the qualification and "experiência
  adequada" but not the 5 years of n.º 1, which direction (n.º 1) does require (`executor_needs_no_five_years`).
* Art. 28: the coima frame depends only on the nature of the agent. "Injustificada" in a)–d) is a Bool input.
  Negligence/attempt rules, if any, are in articles outside this batch and are not modelled.
* Art. 31: exact split with `Law.scaled` (units of 10⁻⁵ cent); the text does not round.
* Art. 42: "180 dias após a data da sua publicação" = publication date + 180 days = 2009-12-12 (`entryIntoForce_eq`).

## Notes (not findings)
* Art. 7 n.º 2 (mandatory inspection within 20 days of the prior report) and art. 20 n.º 1 (decision on movable
  property in 20 days) can coincide; n.º 3 resolves it by requiring the inspection inside the decision period.
* Art. 18 n.º 2: a pre-Bologna licenciatura qualifies, a post-Bologna licenciatura without mestrado does not
  (`postBologna_licenciatura_alone_fails`) — intended, not a finding.
* Art. 28 a) cites "o relatório previsto no artigo 9.º" (the interim report), whose deadline is fixed case by case
  by the administration (art. 9 n.º 1, read from the DB).
* Art. 11 n.º 2 states a 20-day period without a trigger; read as running from receipt of the final report (input).

## Findings
None.

## Left out
Art. 5 n.º 3 and art. 22 n.º 3 (participation of specialists / other professionals: organisational, encoded only
as Bool inputs where they bear on a decision), art. 27 n.º 4 execution procedure beyond the 30-day trigger.
-/

namespace Law.Acts.DL_140_2009.P007

/-! ## Art. 5 — author of the prior report (general regime) -/

/-- Candidate author of a prior report. Judgment calls are Bool inputs. -/
structure Author where
  higherEducationAdequate : Bool
  /-- Full years of professional experience after obtaining the academic degree. -/
  yearsAfterDegree : Nat
  /-- Training and experience relevant to the speciality and to the works in question. -/
  relevant : Bool

/-- Source: DL 140/2009 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Minimum post-degree experience: five years. -/
def minYearsAfterDegree : Nat := 5

/-- Source: DL 140/2009 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Qualified author: adequate higher education, ≥ 5
years after the degree, and (n.º 2) relevance to the speciality and works. -/
def art5Qualified (a : Author) : Bool :=
  a.higherEducationAdequate && decide (minYearsAfterDegree ≤ a.yearsAfterDegree) && a.relevant

/-! ## Art. 6 — complementary information -/

/-- Source: DL 140/2009 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Window for asking complementary information:
10 days after receipt of the application. -/
def infoRequestWindow : Nat := 10

/-- Source: DL 140/2009 [corpo] art. 6 n.º 1 (vigor 1900-01-01). A request made on day `d` after receipt is in time. -/
def infoRequestTimely (d : Nat) : Bool := decide (d ≤ infoRequestWindow)

/-- Source: DL 140/2009 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Days of suspension of the decision period:
from the (timely) request on day `req` to day `resume`, which is the delivery of the information or, under n.º 3,
the request for continuation of the procedure, whichever comes first. -/
def suspensionDays (req : Nat) (delivery continuation : Option Nat) : Nat :=
  if infoRequestTimely req then
    match delivery, continuation with
    | some a, some b => min a b - req
    | some a, none => a - req
    | none, some b => b - req
    | none, none => 0  -- still suspended; the caller treats this as open
  else 0

/-- Source: DL 140/2009 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Effective last day for the decision: the decision
period `period` (from receipt) extended by the suspension. -/
def decisionLastDay (period req : Nat) (delivery continuation : Option Nat) : Nat :=
  period + suspensionDays req delivery continuation

theorem lateRequest_noSuspension (req : Nat) (dl co : Option Nat) (h : 10 < req) :
    suspensionDays req dl co = 0 := by
  simp [suspensionDays, infoRequestTimely, infoRequestWindow]; omega

/-- Asking for continuation (n.º 3) never lengthens the suspension compared with waiting for the information. -/
theorem continuation_shortens (req a b : Nat) :
    suspensionDays req (some a) (some b) ≤ suspensionDays req (some a) none := by
  unfold suspensionDays; split <;> simp <;> omega

/-! ## Art. 7 — prior inspection -/

/-- Source: DL 140/2009 [corpo] art. 7 n.º 1-2 (vigor 1900-01-01). Is an inspection required? Mandatory for
property classified of national interest (n.º 2); otherwise when the administration deems it necessary (n.º 1). -/
def inspectionRequired (nationalInterest deemedNecessary : Bool) : Bool :=
  nationalInterest || deemedNecessary

/-- Source: DL 140/2009 [corpo] art. 7 n.º 1-3 (vigor 1900-01-01). Last day (from receipt of the prior report) for
the inspection: 20 days if mandatory, 15 otherwise, and in any case within the decision period (n.º 3). -/
def inspectionLastDay (nationalInterest : Bool) (decisionPeriod : Nat) : Nat :=
  min (if nationalInterest then 20 else 15) decisionPeriod

/-- Source: DL 140/2009 [corpo] art. 7 n.º 5 (vigor 1900-01-01). Omitting the inspection does not dispense the
administration from appraising the RJUE application: the appraisal duty is independent of the inspection. -/
def mustAppraise (_inspectionDone : Bool) : Bool := true

/-- The mandatory inspection never has a shorter window than the optional one. -/
theorem mandatory_window_ge_optional (p : Nat) :
    inspectionLastDay false p ≤ inspectionLastDay true p := by
  simp [inspectionLastDay]; omega

/-! ## Art. 10 / 11 — final report -/

/-- Source: DL 140/2009 [corpo] art. 10 n.º 2 (vigor 1900-01-01). The director sends the final report within 30 days
after completion of the works (`days` = days after completion; `none` = not sent). -/
def finalReportTimely (sentDay : Option Nat) : Bool :=
  match sentDay with
  | some d => decide (d ≤ 30)
  | none => false

/-- Source: DL 140/2009 [corpo] art. 11 n.º 1 a)-f) (vigor 1900-01-01). Mandatory contents of the final report. -/
structure FinalReport where
  priorReportElements : Bool
  deviationsJustified : Bool
  impactAssessment : Bool
  examsTechniquesMaterials : Bool
  photoOrVideoSurvey : Bool
  monitoringPlan : Bool

/-- Source: DL 140/2009 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The final report is complete when it has all six
elements a)-f). -/
def FinalReport.complete (r : FinalReport) : Bool :=
  r.priorReportElements && r.deviationsJustified && r.impactAssessment && r.examsTechniquesMaterials &&
    r.photoOrVideoSurvey && r.monitoringPlan

/-- Source: DL 140/2009 [corpo] art. 11 n.º 2 (vigor 1900-01-01). The administration may ask for additional elements
within 20 days (read: from receipt of the final report). -/
def additionalRequestTimely (day : Nat) : Bool := decide (day ≤ 20)

/-- Source: DL 140/2009 [corpo] art. 11 n.º 3 (vigor 1900-01-01). The director sends the additional elements within
30 days after receipt of the request. -/
def additionalElementsTimely (sentDay : Option Nat) : Bool :=
  match sentDay with
  | some d => decide (d ≤ 30)
  | none => false

/-! ## Art. 18 — author of the prior report for movable property -/

/-- Qualifications listed in art. 18 n.º 2 (plus "other", which does not qualify). -/
inductive CRQualification where
  /-- Licenciatura and post-Bologna mestrado in conservation and restoration. -/
  | postBolognaLicMestrado
  /-- Post-Bologna licenciatura only (no mestrado). -/
  | postBolognaLicOnly
  /-- a) pre-Bologna licenciatura. -/
  | preBolognaLic
  /-- b) bacharelato, with year of admission. -/
  | bacharelato (admissionYear : Nat)
  /-- c) foreign higher course; `recognised` = recognised by a national public HEI under DL 66/2018 arts. 20-22. -/
  | foreign (recognised : Bool)
  | other

/-- Source: DL 140/2009 [corpo] art. 18 n.º 2 (vigor 2024-11-23). "Técnico com qualificação legalmente reconhecida":
post-Bologna licenciatura + mestrado, a) pre-Bologna licenciatura, b) bacharelato with admission up to 1997,
c) recognised foreign course. -/
def legallyRecognised : CRQualification → Bool
  | .postBolognaLicMestrado => true
  | .postBolognaLicOnly => false
  | .preBolognaLic => true
  | .bacharelato y => decide (y ≤ 1997)
  | .foreign r => r
  | .other => false

/-- Source: DL 140/2009 [corpo] art. 18 n.º 1 (vigor 2024-11-23). Author of the prior report for movable property:
recognised qualification, 5 years after the degree, and (n.º 3) relevance. -/
def art18Qualified (q : CRQualification) (yearsAfterDegree : Nat) (relevant : Bool) : Bool :=
  legallyRecognised q && decide (5 ≤ yearsAfterDegree) && relevant

theorem bacharelato_cliff : legallyRecognised (.bacharelato 1997) = true ∧
    legallyRecognised (.bacharelato 1998) = false := by decide

theorem postBologna_licenciatura_alone_fails (n : Nat) (r : Bool) :
    art18Qualified .postBolognaLicOnly n r = false ∧ art18Qualified .preBolognaLic 5 true = true := by
  simp [art18Qualified, legallyRecognised]

/-! ## Art. 20 — decision -/

/-- Source: DL 140/2009 [corpo] art. 20 n.º 1-2 (vigor 2024-11-23). Decision period on the authorisation request:
20 days, extendable once by an equal period for large or complex works. -/
def decisionPeriod (largeOrComplex extended : Bool) : Nat :=
  if largeOrComplex && extended then 40 else 20

/-- Source: DL 140/2009 [corpo] art. 20 n.º 1 (vigor 2024-11-23). The decision should rest on a technical opinion by
an art. 18 qualified technician "sempre que possível" (`possible` is a Bool input). -/
def opinionRequired (possible : Bool) : Bool := possible

theorem decisionPeriod_le_40 (a b : Bool) : decisionPeriod a b ≤ 40 := by
  cases a <;> cases b <;> decide

/-- Without large/complex works no extension is possible. -/
theorem no_extension_if_simple (e : Bool) : decisionPeriod false e = 20 := by
  cases e <;> rfl

/-! ## Art. 21 — refusal -/

/-- Source: DL 140/2009 [corpo] art. 21 n.º 1 a) (vigor 1900-01-01). A cure period set for an incomplete application
must be at least 10 days. -/
def curePeriodValid (days : Nat) : Bool := decide (10 ≤ days)

/-- Source: DL 140/2009 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Refusal: a) the application lacks the art. 17
elements and is not cured within a (valid) cure period; b) the administration deems the director's or team's
qualifications or experience insufficient. -/
def refused (incomplete curedInTime : Bool) (qualificationsInsufficient : Bool) : Bool :=
  (incomplete && !curedInTime) || qualificationsInsufficient

/-- Source: DL 140/2009 [corpo] art. 21 n.º 2 (vigor 1900-01-01). After a refusal on ground b) the applicant may
propose substitution of the director or team, keeping the other elements. -/
def mayProposeSubstitution (incomplete curedInTime qualificationsInsufficient : Bool) : Bool :=
  qualificationsInsufficient && !(incomplete && !curedInTime)

/-! ## Art. 22 — direction and execution -/

/-- Source: DL 140/2009 [corpo] art. 22 n.º 1 (vigor 2024-11-23). Direction and coordination: the art. 18
requirements apply in full. -/
def directorQualified (q : CRQualification) (years : Nat) (relevant : Bool) : Bool :=
  art18Qualified q years relevant

/-- Source: DL 140/2009 [corpo] art. 22 n.º 2 (vigor 2024-11-23). Execution: recognised qualification (art. 18 n.º 2),
relevance (n.º 3) and adequate experience (judgment, Bool) — no 5-year minimum. -/
def executorQualified (q : CRQualification) (relevant experienceAdequate : Bool) : Bool :=
  legallyRecognised q && relevant && experienceAdequate

/-- Source: DL 140/2009 [corpo] art. 22 n.º 4-5 (vigor 2024-11-23). The administration gives its opinion on a change
of director within 15 days of the request; the change needs a prior favourable opinion. -/
def directorChangeAllowed (favourableOpinion : Bool) : Bool := favourableOpinion

/-- Source: DL 140/2009 [corpo] art. 22 n.º 5 (vigor 2024-11-23). Opinion on a change of director given in time. -/
def directorChangeOpinionTimely (day : Nat) : Bool := decide (day ≤ 15)

theorem executor_needs_no_five_years :
    executorQualified .preBolognaLic true true = true ∧ directorQualified .preBolognaLic 0 true = false := by
  decide

/-! ## Art. 24 — suspension of works -/

/-- Source: DL 140/2009 [corpo] art. 24 n.º 1 (vigor 2024-11-23). The director must suspend the works immediately
when they distort or harm the movable property. -/
def mustSuspend (harmful : Bool) : Bool := harmful

/-- Source: DL 140/2009 [corpo] art. 24 n.º 2 (vigor 2024-11-23). The suspension is communicated within 48 hours. -/
def suspensionCommunicatedInTime (hours : Option Nat) : Bool :=
  match hours with
  | some h => decide (h ≤ 48)
  | none => false

/-- Source: DL 140/2009 [corpo] art. 24 n.º 3-5 (vigor 2024-11-23). On a reasoned request of the owner, the
administration decides on resumption within 20 days of receipt; resumption is due once the reasons ceased. -/
def resumptionDecisionTimely (day : Nat) : Bool := decide (day ≤ 20)

/-- Source: DL 140/2009 [corpo] art. 24 n.º 3 (vigor 2024-11-23). Resumption must be ordered when the reasons for
suspension have ceased. -/
def mustOrderResumption (reasonsCeased : Bool) : Bool := reasonsCeased

/-! ## Art. 27 — coercive works -/

/-- Source: DL 140/2009 [corpo] art. 27 n.º 2 (vigor 2024-11-23). Coercive deposit and execution are possible when
the owner did not start the ordered works, or did not do them in the set conditions or period. -/
def coerciveExecutionAllowed (ordered started inConditionsAndTime : Bool) : Bool :=
  ordered && (!started || !inConditionsAndTime)

/-- Source: DL 140/2009 [corpo] art. 27 n.º 3-4 (vigor 2024-11-23). Costs borne by the offender; not paid
voluntarily within 30 days of notification → tax enforcement (`daysSinceNotice`, `paid`). -/
def taxEnforcement (paid : Bool) (daysSinceNotice : Nat) : Bool :=
  !paid && decide (30 < daysSinceNotice)

/-! ## Art. 28 — offences and coimas -/

/-- The six offences of art. 28. `unjustified` applies to the omissions a)–d). -/
inductive Offence where
  | a_noInterimReport (unjustified : Bool)
  | b_noFinalReport (unjustified : Bool)
  | c_noAdditionalElements (unjustified : Bool)
  | d_noCommunication (unjustified : Bool)
  | e_breachExecutionQualification
  | f_noSuspension

/-- Source: DL 140/2009 [corpo] art. 28 a)-f) (vigor 1900-01-01). Is the conduct a contra-ordenação? Omissions a)-d)
only when unjustified. -/
def Offence.punishable : Offence → Bool
  | .a_noInterimReport u | .b_noFinalReport u | .c_noAdditionalElements u | .d_noCommunication u => u
  | .e_breachExecutionQualification | .f_noSuspension => true

/-- Source: DL 140/2009 [corpo] art. 28 (vigor 1900-01-01). Coima frame in cents: 500–3 500 € for natural persons,
3 500–25 000 € for legal persons. -/
def coimaFrame (legalPerson : Bool) : Cents × Cents :=
  if legalPerson then (350000, 2500000) else (50000, 350000)

/-- Source: DL 140/2009 [corpo] art. 28 (vigor 1900-01-01). A coima `c` lawful for a punishable offence. -/
def coimaLawful (o : Offence) (legalPerson : Bool) (c : Cents) : Bool :=
  o.punishable && decide ((coimaFrame legalPerson).1 ≤ c ∧ c ≤ (coimaFrame legalPerson).2)

/-- The two frames meet exactly at 3 500 €: the natural-person maximum is the legal-person minimum. -/
theorem frames_touch : (coimaFrame false).2 = (coimaFrame true).1 := rfl

/-- Final report sent late (art. 10 n.º 2) without justification is offence b). -/
theorem late_final_report_punishable (d : Nat) (h : 30 < d) :
    finalReportTimely (some d) = false ∧ (Offence.b_noFinalReport true).punishable = true :=
  ⟨by simp [finalReportTimely, Nat.not_le.mpr h], rfl⟩

/-! ## Art. 31 — destination of coimas -/

/-- Source: DL 140/2009 [corpo] art. 31 a)-b) (vigor 1900-01-01). Shares of a coima (exact, units of 10⁻⁵ cent):
60 % to the State, 40 % to the heritage administration. -/
def coimaShares (c : Cents) : Int × Int := (scaled c 60000, scaled c 40000)

theorem coimaShares_sum (c : Cents) : (coimaShares c).1 + (coimaShares c).2 = scaled c 100000 := by
  simp only [coimaShares, scaled]; omega

/-! ## Art. 42 — entry into force -/

/-- Publication date of DL 140/2009 (DR I série n.º 113/2009, 2009-06-15, as shown by the DB). -/
def publication : Date := ⟨2009, 6, 15⟩

/-- Source: DL 140/2009 [corpo] art. 42 (vigor 1900-01-01). Entry into force 180 days after publication. -/
def entryIntoForce : Date := publication.addDays 180

theorem entryIntoForce_eq : entryIntoForce = ⟨2009, 12, 12⟩ := by decide +kernel

end Law.Acts.DL_140_2009.P007
