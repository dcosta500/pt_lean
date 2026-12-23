import Law.Common

/-!
# Lei 27/2008 (asylum and subsidiary protection), batch 012: arts. 35 to 89

## Articles formalized (Lei 27/2008 [corpo])
art. 35 (resettlement and humanitarian admission: registration content, 7 + 3 months, emergency 1 month, refusal, 12 months),
35-A (detention grounds, alternatives, 48 hours at the border), 35-B (detention length and conditions of access),
37 (take charge / take back: 2 weeks, 2 weeks, 8 days, loss of reception conditions), 40 (1 month, 8 days),
40-C (relocation to another Member State), 40-D (relocation to Portugal), 40-E (30 days),
41 (cessation, revocation, refusal of renewal), 44 (2 weeks), 48 (extradition), 49 (rights of applicants),
53 (education), 58 (ceilings of the cash benefits), 67 (residence permits), 79 (unaccompanied minors),
82 (notification), 83-A (retention of data, 10 years), 89 (entry into force).

## Modelling choices and readings
* Periods are `Nat` counts of days, working days or months supplied by the caller, measured "a
  contar da" the trigger. A period is respected when the elapsed count is at most the limit; the
  day of the trigger is not counted. The rule is that of the regulation: «Salvo as exceções
  previstas na presente lei, os prazos nela previstos são contados em conformidade com o artigo
  73.º do Regulamento (UE) 2024/1348» (art. 84-A, in force since 2026-09-11), which is not in the
  database. Week periods are 7 days and "oito dias" is 8 days. "Um mês" is a calendar month
  counted by the caller in art. 35 n.º 6, and taken as 30 days in art. 40 n.º 2.
* Facts left to judgment (individual assessment, "motivo de segurança", "interesse superior", "fundadas dúvidas")
  are `Bool` inputs.
* Art. 35-B n.º 1 and n.º 10: 12 weeks (84 days) before the challenge of the non-acceptance decision; 180 days, extendable
  by an equal period, after it. The extension is a `Bool` input.
* Art. 40-D n.º 2 to 5: the week of the AIMA response and its one-week extension are counted by the caller from the
  moment the text leaves unspecified (the text does not say from when the first week runs).
* Art. 41 n.º 1 e) and f) and n.º 2 are subject to n.º 3 (significant and durable change) and, for n.º 1 e) and f), to n.º 4.
* Art. 53 n.º 3: "tendo em conta os períodos de férias escolares" is read as: the caller passes the delay already
  excluding school holiday periods.
* Art. 58: the ceilings are percentages of the monthly "subsídio de apoio social" (parameter, in cents).
* Art. 79 n.º 8 and n.º 9: when the medical examination is refused and well-founded doubts also remain, the specific rule
  of n.º 9 (rebuttable presumption of majority) is read as prevailing; `agePresumptionNo9Ignored` is the other reading and
  `agePresumption_readings_differ_exactly` gives the cases where they differ.
* Art. 82 n.º 4: "quinto dia útil posterior ao envio ou no primeiro dia útil seguinte a esse quando aquele dia não seja
  útil" is read literally: the fifth working day, then the first working day on or after it (which changes nothing
  when the fifth working day is a working day, as it always is by construction). Working days are a parameter.
* Art. 82 n.º 2: the period of 20 days is read as expired when more than 20 days have elapsed since the return.
* Art. 83-A n.º 1: the 10 years end on the same day and month ten years after the final decision.
* Art. 89: publication date 2008-06-30 (Diário da República n.º 124/2008); 60 days counted from it.

## Findings
None. (Art. 58 begins "alíneas c) e d) do n.º 1 do artigo anterior" yet lists three benefits; art. 57 n.º 1 now has
c), d) and e), so the reference looks stale. Each item names its own benefit, so it is encoded as three ceilings.)

## Left out
Art. 35 n.º 1, 3, 4, 8 (competence, instruction, suspension, consequences without a decidable condition); 35-A n.º 5 and 7
(competent court, flight-risk factors); 35-B n.º 2, 3, 5 to 9 and 11 (information and treatment duties); 37 n.º 1, 7, 8;
40-C n.º 3 and 5, 40-D n.º 6 to 9, 40-E n.º 2 (information and reference duties); 41 n.º 6 (see `hearingInTime`); 49 n.º 2 to 7
except the timing in n.º 1 a); 67 n.º 4 and 5 (competence); 79 n.º 1, 2, 4 to 7, 11, 13;
83-A n.º 2 (compliance with the GDPR).
-/

namespace Law.Acts.Lei_27_2008.P012

/-! ### Art. 35 -/

/-- Contents of the registration of art. 35 n.º 2. -/
structure ResettlementRegistration where
  name : Bool
  birthDate : Bool
  sex : Bool
  nationality : Bool
  documentType : Bool
  documentNumber : Bool
  registrationDate : Bool
  registrationPlace : Bool
  authority : Bool

/-- Source: Lei 27/2008 [corpo] art. 35 n.º 2 (vigor 2026-09-11). The registration must contain every item of a), b) and c). -/
def registrationComplete (r : ResettlementRegistration) : Bool :=
  r.name && r.birthDate && r.sex && r.nationality && r.documentType && r.documentNumber &&
  r.registrationDate && r.registrationPlace && r.authority

/-- Source: Lei 27/2008 [corpo] art. 35 n.º 5 (vigor 2026-09-11). Months allowed to decide on admission from the registration: seven, plus up to three more for especially complex cases. -/
def admissionDeadlineMonths (especiallyComplex : Bool) : Nat :=
  if especiallyComplex then 7 + 3 else 7

/-- Source: Lei 27/2008 [corpo] art. 35 n.º 5 (vigor 2026-09-11). The decision is in time when the months elapsed since the registration do not exceed the deadline. -/
def admissionDecidedInTime (especiallyComplex : Bool) (monthsSinceRegistration : Nat) : Bool :=
  monthsSinceRegistration ≤ admissionDeadlineMonths especiallyComplex

/-- Source: Lei 27/2008 [corpo] art. 35 n.º 6 (vigor 2026-09-11). Emergency admission is decided within one month of the registration. -/
def emergencyAdmissionDecidedInTime (monthsSinceRegistration : Nat) : Bool :=
  monthsSinceRegistration ≤ 1

/-- Source: Lei 27/2008 [corpo] art. 35 n.º 7 (vigor 2026-09-11). A refusal bars admission to national territory. -/
def entryBarredByRefusal (refused : Bool) : Bool := refused

/-- Source: Lei 27/2008 [corpo] art. 35 n.º 9 (vigor 2026-09-11). Entry of the admitted persons is assured within 12 months of the conclusion of the procedure. -/
def entryAssuredInTime (monthsSinceConclusion : Nat) : Bool :=
  monthsSinceConclusion ≤ 12

/-- The deadline of n.º 5 is longer than the emergency one of n.º 6, also when extended. -/
theorem emergency_shorter (c : Bool) : 1 < admissionDeadlineMonths c := by
  cases c <;> decide

/-- A decision that is in time without the complexity extension is in time with it. -/
theorem extension_monotone (m : Nat) (h : admissionDecidedInTime false m = true) :
    admissionDecidedInTime true m = true := by
  simp [admissionDecidedInTime, admissionDeadlineMonths] at *
  omega

/-! ### Art. 35-A -/

/-- Source: Lei 27/2008 [corpo] art. 35-A n.º 2 (vigor 2026-09-11). General grounds of n.º 2: national security, public health, risk of flight, illegal entry or stay. -/
structure DetentionContext where
  nationalSecurity : Bool
  publicHealth : Bool
  flightRisk : Bool
  illegalEntryOrStay : Bool
  individualAssessment : Bool
  effectiveLessSevereAlternative : Bool

/-- Source: Lei 27/2008 [corpo] art. 35-A n.º 3 (vigor 2026-09-11). The specific grounds a) to f) of n.º 3. -/
structure DetentionGrounds where
  identity : Bool
  claimElements : Bool
  borderProcedure : Bool
  removalDelay : Bool
  nationalSecurityOrPublicOrder : Bool
  transferProcedure : Bool

/-- Source: Lei 27/2008 [corpo] art. 35-A n.º 3 (vigor 2026-09-11). Detention needs at least one of the grounds a) to f). -/
def hasSpecificGround (g : DetentionGrounds) : Bool :=
  g.identity || g.claimElements || g.borderProcedure || g.removalDelay ||
  g.nationalSecurityOrPublicOrder || g.transferProcedure

/-- Source: Lei 27/2008 [corpo] art. 35-A n.º 1, n.º 2, n.º 3 (vigor 2026-09-11). Detention is allowed only with a general ground (n.º 2), an individual assessment, no effective less severe alternative, and a specific ground (n.º 3); having applied is never enough (n.º 1). -/
def detentionAllowed (c : DetentionContext) (g : DetentionGrounds) : Bool :=
  (c.nationalSecurity || c.publicHealth || c.flightRisk || c.illegalEntryOrStay) &&
  c.individualAssessment && !c.effectiveLessSevereAlternative && hasSpecificGround g

/-- The less severe alternative measures of n.º 4. -/
inductive AlternativeMeasure
  | periodicReportingToPoliceOrGnr
  | houseArrestWithElectronicMonitoring
  | bailOrFinancialGuarantee
  | surrenderOfTravelDocuments
  | openRegimeInTemporaryCentre
  deriving DecidableEq, Repr

/-- Source: Lei 27/2008 [corpo] art. 35-A n.º 4 (vigor 2026-09-11). The five measures of a) to e) are the less severe alternatives. -/
def alternativeMeasures : List AlternativeMeasure :=
  [.periodicReportingToPoliceOrGnr, .houseArrestWithElectronicMonitoring, .bailOrFinancialGuarantee,
   .surrenderOfTravelDocuments, .openRegimeInTemporaryCentre]

/-- Source: Lei 27/2008 [corpo] art. 35-A n.º 6 (vigor 2026-09-11). At the border the stay must be communicated to the judge within 48 hours. -/
def borderStayCommunicatedInTime (hours : Nat) : Bool := hours ≤ 48

/-- Applying for protection is never a ground by itself: with no general ground, detention is not allowed. -/
theorem no_detention_without_general_ground (c : DetentionContext) (g : DetentionGrounds)
    (h1 : c.nationalSecurity = false) (h2 : c.publicHealth = false) (h3 : c.flightRisk = false)
    (h4 : c.illegalEntryOrStay = false) : detentionAllowed c g = false := by
  simp [detentionAllowed, h1, h2, h3, h4]

/-- An available effective alternative always excludes detention. -/
theorem alternative_excludes_detention (c : DetentionContext) (g : DetentionGrounds)
    (h : c.effectiveLessSevereAlternative = true) : detentionAllowed c g = false := by
  simp [detentionAllowed, h]

/-! ### Art. 35-B -/

/-- Source: Lei 27/2008 [corpo] art. 35-B n.º 1, n.º 10 (vigor 2026-09-11). Maximum days of placement: 12 weeks (84) while awaiting the acceptance decision; once the non-acceptance is challenged in court, 180 days, extendable by an equal period. -/
def maxPlacementDays (nonAcceptanceChallenged extended : Bool) : Nat :=
  if nonAcceptanceChallenged then (if extended then 180 + 180 else 180) else 12 * 7

/-- Source: Lei 27/2008 [corpo] art. 35-B n.º 1, n.º 10 (vigor 2026-09-11). The placement length respects the cap. -/
def placementWithinCap (challenged extended : Bool) (days : Nat) : Bool :=
  days ≤ maxPlacementDays challenged extended

/-- Source: Lei 27/2008 [corpo] art. 35-B n.º 4 (vigor 2026-09-11). Access of representatives, relatives and organisations may be limited only for security, public order or administrative management, and never heavily limited or made impossible. -/
def accessLimitationAllowed (security publicOrder administrativeManagement heavilyLimitedOrImpossible : Bool) : Bool :=
  (security || publicOrder || administrativeManagement) && !heavilyLimitedOrImpossible

/-- Source: Lei 27/2008 [corpo] art. 35-B n.º 12 (vigor 2026-09-11). Detention may be kept only while a ground of art. 35-A still applies. -/
def detentionMayContinue (c : DetentionContext) (g : DetentionGrounds) : Bool :=
  detentionAllowed c g

/-- The caps are strictly increasing: 84 < 180 < 360. -/
theorem caps_increase :
    maxPlacementDays false false < maxPlacementDays true false ∧
    maxPlacementDays true false < maxPlacementDays true true := by
  decide

/-! ### Art. 37 -/

/-- Source: Lei 27/2008 [corpo] art. 37 n.º 2 (vigor 1900-01-01). Take-back notification to the responsible State: immediately and in any case within two weeks (14 days). -/
def takeBackNotifiedInTime (days : Nat) : Bool := days ≤ 14

/-- Source: Lei 27/2008 [corpo] art. 37 n.º 3 (vigor 1900-01-01). The transfer decision is made within two weeks of the acceptance or confirmation of receipt. -/
def transferDecisionInTime (daysSinceAcceptance : Nat) : Bool := daysSinceAcceptance ≤ 14

/-- Source: Lei 27/2008 [corpo] art. 37 n.º 4, n.º 5 (vigor 1900-01-01). The notification is in an understood language, states the withdrawal of the reception conditions and is accompanied by a safe-conduct. -/
def transferNotificationComplete (understoodLanguage withdrawalIndicated safeConductDelivered : Bool) : Bool :=
  understoodLanguage && withdrawalIndicated && safeConductDelivered

/-- Source: Lei 27/2008 [corpo] art. 37 n.º 6 (vigor 1900-01-01). The transfer decision may be challenged in the administrative courts within eight days. -/
def transferChallengeInTime (daysSinceNotification : Nat) : Bool := daysSinceNotification ≤ 8

/-- Source: Lei 27/2008 [corpo] art. 37 n.º 9 (vigor 1900-01-01). From the notification of the transfer decision the applicant has no right to the reception conditions of the law (a decent standard of living is still owed until the transfer, which is not modelled). -/
def receptionConditionsEntitled (transferDecisionNotified : Bool) : Bool := !transferDecisionNotified

/-! ### Art. 40 -/

/-- Source: Lei 27/2008 [corpo] art. 40 n.º 2, n.º 3 (vigor 1900-01-01). Days allowed to accept responsibility: one month (taken as 30 days), or eight days when the other State registered the claim after a refusal of entry or return decision and qualifies it as urgent. -/
def acceptanceDeadlineDays (urgent : Bool) : Nat := if urgent then 8 else 30

/-- Source: Lei 27/2008 [corpo] art. 40 n.º 2, n.º 3 (vigor 1900-01-01). The acceptance decision is in time. -/
def acceptanceInTime (urgent : Bool) (daysSinceRequest : Nat) : Bool :=
  daysSinceRequest ≤ acceptanceDeadlineDays urgent

/-! ### Art. 40-C -/

/-- Source: Lei 27/2008 [corpo] art. 40-C n.º 1 (vigor 1900-01-01). Before relocation, no reasonable grounds of a threat to internal security, significant links considered, and family relocated together. -/
def relocationChecksPassed (securityThreat linksConsidered familyTogether : Bool) : Bool :=
  !securityThreat && linksConsidered && familyTogether

/-- Source: Lei 27/2008 [corpo] art. 40-C n.º 2 (vigor 1900-01-01). A beneficiary of international protection can be relocated only with prior written consent. -/
def relocationConsentOk (isBeneficiary priorWrittenConsent : Bool) : Bool :=
  !isBeneficiary || priorWrittenConsent

/-- Source: Lei 27/2008 [corpo] art. 40-C n.º 4 (vigor 1900-01-01). The transfer decision is taken within one week (7 days) of the confirmation of the relocation State. -/
def relocationDecisionInTime (daysSinceConfirmation : Nat) : Bool := daysSinceConfirmation ≤ 7

/-- Source: Lei 27/2008 [corpo] art. 40-C n.º 4 (vigor 1900-01-01). Written notice at the latest two days before the transfer for applicants and one week (7 days) before for beneficiaries. -/
def relocationNoticeInTime (isBeneficiary : Bool) (daysBeforeTransfer : Nat) : Bool :=
  (if isBeneficiary then 7 else 2) ≤ daysBeforeTransfer

/-! ### Art. 40-D -/

/-- Outcome of the AIMA at the end of the relocation analysis. -/
inductive RelocationOutcome
  | pending
  | confirmed
  | refused
  | deemedConfirmed
  deriving DecidableEq, Repr

/-- Source: Lei 27/2008 [corpo] art. 40-D n.º 2, n.º 3 (vigor 1900-01-01). Days the AIMA has to confirm or refuse: one week, one more week in especially complex cases or with many simultaneous files. -/
def relocationResponseDays (exceptionalExtension : Bool) : Nat :=
  if exceptionalExtension then 14 else 7

/-- Source: Lei 27/2008 [corpo] art. 40-D n.º 2, n.º 4, n.º 5 (vigor 1900-01-01). Confirmation or refusal stand; silence for the whole period (one or two weeks) is deemed confirmation and obliges Portugal to relocate; otherwise pending. -/
def relocationOutcome (answer : Option Bool) (exceptionalExtension : Bool) (daysElapsed : Nat) : RelocationOutcome :=
  match answer with
  | some true => .confirmed
  | some false => .refused
  | none => if relocationResponseDays exceptionalExtension < daysElapsed then .deemedConfirmed else .pending

/-- Source: Lei 27/2008 [corpo] art. 40-D n.º 2 (vigor 1900-01-01). The Unidade de Coordenação de Fronteiras e Estrangeiros answers within three working days. -/
def securityCheckInTime (workingDays : Nat) : Bool := workingDays ≤ 3

/-- Source: Lei 27/2008 [corpo] art. 40-D n.º 4, n.º 5 (vigor 1900-01-01). Portugal must relocate the person exactly when the outcome is a confirmation, express or deemed. -/
def mustRelocate (o : RelocationOutcome) : Bool :=
  o == .confirmed || o == .deemedConfirmed

/-- Silence after the extended period always obliges relocation. -/
theorem silence_obliges (ext : Bool) (d : Nat) (h : relocationResponseDays ext < d) :
    mustRelocate (relocationOutcome none ext d) = true := by
  simp [relocationOutcome, h, mustRelocate]

/-- A refusal never obliges relocation. -/
theorem refusal_no_obligation (ext : Bool) (d : Nat) :
    mustRelocate (relocationOutcome (some false) ext d) = false := by
  simp [relocationOutcome, mustRelocate]

/-! ### Art. 40-E -/

/-- Source: Lei 27/2008 [corpo] art. 40-E n.º 1 (vigor 1900-01-01). The AIMA answers a request to assume responsibility within 30 days of receipt. -/
def assumptionAnswerInTime (daysSinceReceipt : Nat) : Bool := daysSinceReceipt ≤ 30

/-! ### Art. 41 -/

/-- Facts for the cessation of asylum, art. 41 n.º 1 a) to f). -/
structure AsylumCessationFacts where
  reavailedNationalProtection : Bool
  recoveredNationality : Bool
  newNationalityWithProtection : Bool
  voluntaryReturn : Bool
  circumstancesCeasedNationality : Bool
  circumstancesCeasedStateless : Bool
  /-- n.º 3: the AIMA concludes that the change is significant and durable. -/
  significantDurableChange : Bool
  /-- n.º 4: compelling reasons from past persecution or serious harm. -/
  compellingReasons : Bool

/-- Source: Lei 27/2008 [corpo] art. 41 n.º 1, n.º 3, n.º 4 (vigor 2026-09-11). Asylum ceases on any of a) to d); on e) or f) only with a significant and durable change and no compelling reasons. -/
def asylumCeases (f : AsylumCessationFacts) : Bool :=
  f.reavailedNationalProtection || f.recoveredNationality || f.newNationalityWithProtection || f.voluntaryReturn ||
  ((f.circumstancesCeasedNationality || f.circumstancesCeasedStateless) &&
    f.significantDurableChange && !f.compellingReasons)

/-- Source: Lei 27/2008 [corpo] art. 41 n.º 2, n.º 3 (vigor 2026-09-11). Subsidiary protection ceases when the circumstances no longer exist or have changed so that protection is not needed, and the change is significant and durable. -/
def subsidiaryProtectionCeases (circumstancesChanged significantDurableChange : Bool) : Bool :=
  circumstancesChanged && significantDurableChange

/-- Source: Lei 27/2008 [corpo] art. 41 n.º 5 (vigor 2026-09-11). Grounds for revocation, suppression or refusal of renewal: exclusion under art. 9, misrepresentation or omission, danger to State security, danger to the community after a final conviction for a particularly serious crime. -/
def withdrawalGround (shouldBeExcluded misrepresentation securityDanger convictedAndDangerous : Bool) : Bool :=
  shouldBeExcluded || misrepresentation || securityDanger || convictedAndDangerous

/-- Source: Lei 27/2008 [corpo] art. 41 n.º 7, n.º 8 (vigor 2026-09-11). The withdrawal procedure does not apply when the beneficiary expressly renounced, became a Member State national, or is protected in another Member State; the file is then closed. -/
def withdrawalProcedureApplies (ground renounced becameMemberStateNational protectedElsewhere : Bool) : Bool :=
  ground && !renounced && !becameMemberStateNational && !protectedElsewhere

/-- Source: Lei 27/2008 [corpo] art. 41 n.º 6 (vigor 2026-09-11). The beneficiary answers the draft decision within eight days. -/
def hearingInTime (daysSinceNotification : Nat) : Bool := daysSinceNotification ≤ 8

/-- Source: Lei 27/2008 [corpo] art. 41 n.º 8, n.º 9 (vigor 2026-09-11). A declaration of closure under n.º 7 is final and cannot be challenged in court. -/
def closureDeclarationChallengeable (_closure : Bool) : Bool := false

/-- Subsidiary protection never ceases without the significant-and-durable finding. -/
theorem subsidiary_needs_durable (c : Bool) : subsidiaryProtectionCeases c false = false := by
  simp [subsidiaryProtectionCeases]

/-- Compelling reasons block cessation under e) and f) but not under a) to d). -/
theorem compelling_reasons_scope (f : AsylumCessationFacts)
    (h : f.compellingReasons = true) (ha : f.reavailedNationalProtection = false)
    (hb : f.recoveredNationality = false) (hc : f.newNationalityWithProtection = false)
    (hd : f.voluntaryReturn = false) : asylumCeases f = false := by
  simp [asylumCeases, h, ha, hb, hc, hd]

/-! ### Art. 44 -/

/-- Source: Lei 27/2008 [corpo] art. 44 n.º 1 (vigor 2026-09-11). The decision under art. 43 n.º 1 may be challenged in the administrative courts within two weeks (14 days). -/
def judicialChallengeInTime (daysSinceDecision : Nat) : Bool := daysSinceDecision ≤ 14

/-! ### Art. 48 -/

/-- Source: Lei 27/2008 [corpo] art. 48 n.º 1 (vigor 2026-09-11). A grant of asylum or subsidiary protection stops an extradition request based on the facts on which protection was granted. -/
def extraditionMayProceed (protectionGranted basedOnSameFacts : Bool) : Bool :=
  !(protectionGranted && basedOnSameFacts)

/-- Source: Lei 27/2008 [corpo] art. 48 n.º 2 (vigor 2026-09-11). The final decision on a pending extradition is suspended while the application is under review, administratively or judicially. -/
def extraditionDecisionSuspended (applicationUnderReview : Bool) : Bool := applicationUnderReview

/-- Source: Lei 27/2008 [corpo] art. 48 n.º 3 (vigor 2026-09-11). The AIMA communicates the application to the extradition authority within two working days. -/
def extraditionCommunicationInTime (workingDays : Nat) : Bool := workingDays ≤ 2

/-! ### Art. 49 -/

/-- Source: Lei 27/2008 [corpo] art. 49 n.º 1 a) (vigor 2026-09-11). Information on rights and obligations is given immediately, or within five days of filing when the claim was filed through another entity. -/
def informationInTime (filedThroughOtherEntity : Bool) (daysSinceFiling : Nat) : Bool :=
  if filedThroughOtherEntity then daysSinceFiling ≤ 5 else daysSinceFiling = 0

/-- Source: Lei 27/2008 [corpo] art. 49 n.º 1 a) i) to v) (vigor 2026-09-11). The information covers deadlines, procedure, legal assistance bodies, reception support bodies, and the consequences of art. 15. -/
def informationComplete (deadlines procedure legalAssistance receptionSupport consequences : Bool) : Bool :=
  deadlines && procedure && legalAssistance && receptionSupport && consequences

/-- Source: Lei 27/2008 [corpo] art. 49 n.º 7 (vigor 2026-09-11). The applicant may be accompanied by a lawyer at the statement, but the lawyer's absence does not prevent it. -/
def statementMayProceed (_lawyerPresent : Bool) : Bool := true

/-! ### Art. 53 -/

/-- Source: Lei 27/2008 [corpo] art. 53 n.º 1 (vigor 2026-09-11). Minor applicants and minor children of applicants have access to schooling, which ends when a removal measure is executed against the minors or their parents. -/
def educationRightHolds (minorApplicant minorChildOfApplicant removalExecuted : Bool) : Bool :=
  (minorApplicant || minorChildOfApplicant) && !removalExecuted

/-- Source: Lei 27/2008 [corpo] art. 53 n.º 2 (vigor 2026-09-11). Continuing secondary studies cannot be denied on the ground of reaching majority; only another lawful ground can deny it. -/
def secondaryContinuationDenied (_reachedMajority otherLawfulGround : Bool) : Bool := otherLawfulGround

/-- Source: Lei 27/2008 [corpo] art. 53 n.º 3 (vigor 2026-09-11). Access must not be delayed beyond two months from the application, school holidays aside (the caller passes the months already net of holidays). -/
def educationAccessInTime (monthsDelayNetOfHolidays : Nat) : Bool := monthsDelayNetOfHolidays ≤ 2

/-- Source: Lei 27/2008 [corpo] art. 53 n.º 4 (vigor 2026-09-11). Provisional schooling outside the regular system lasts at most one month. -/
def provisionalOutsideSystemOk (months : Nat) : Bool := months ≤ 1

/-! ### Art. 58 -/

/-- Source: Lei 27/2008 [corpo] art. 58 a) (vigor 1900-01-01). Ceiling of the monthly social-support payment: 70 % of the base, in milli-percent. -/
def socialSupportCeilingRate : Int := 70000

/-- Source: Lei 27/2008 [corpo] art. 58 b) (vigor 1900-01-01). Ceiling of the monthly complementary housing subsidy: 30 % of the base. -/
def housingSubsidyCeilingRate : Int := 30000

/-- Source: Lei 27/2008 [corpo] art. 58 c) (vigor 1900-01-01). Ceiling of the monthly personal-expenses and transport subsidy: 30 % of the base. -/
def personalSubsidyCeilingRate : Int := 30000

/-- Source: Lei 27/2008 [corpo] art. 58 (vigor 1900-01-01). A payment (cents) is within a ceiling of `rate` milli-percent of the base subsídio de apoio social (cents). -/
def withinCeiling (payment base : Int) (rate : Int) : Bool :=
  payment * 100000 ≤ base * rate

/-- Source: Lei 27/2008 [corpo] art. 58 a), b), c) (vigor 1900-01-01). The three monthly payments each respect their own ceiling. -/
def monthlyBenefitsWithinCeilings (socialSupport housing personal base : Int) : Bool :=
  withinCeiling socialSupport base socialSupportCeilingRate &&
  withinCeiling housing base housingSubsidyCeilingRate &&
  withinCeiling personal base personalSubsidyCeilingRate

/-- Housing subsidy and social-support payment (the cumulation of art. 57 n.º 3 b)) can together reach at most the whole base. -/
theorem cash_cumulation_at_most_base (s h base : Int)
    (h1 : withinCeiling s base socialSupportCeilingRate = true)
    (h2 : withinCeiling h base housingSubsidyCeilingRate = true) : s + h ≤ base := by
  unfold withinCeiling at h1 h2
  simp only [decide_eq_true_eq, socialSupportCeilingRate, housingSubsidyCeilingRate] at h1 h2
  omega

/-! ### Art. 67 -/

/-- The two statuses of art. 67. -/
inductive ProtectionStatus
  | refugee
  | subsidiary
  deriving DecidableEq, Repr

/-- Source: Lei 27/2008 [corpo] art. 67 n.º 1, n.º 2 (vigor 2026-09-11). Initial validity in years of the residence permit: five for refugees, three for subsidiary protection. -/
def initialPermitYears : ProtectionStatus → Nat
  | .refugee => 5
  | .subsidiary => 3

/-- Source: Lei 27/2008 [corpo] art. 67 n.º 1, n.º 2 (vigor 2026-09-11). Renewal, for equal periods, unless imperative reasons of national security or public order prevent it (or chapter V withdrawal applies); for subsidiary protection it follows an analysis of the evolution in the country of origin. -/
def permitRenewed (s : ProtectionStatus) (imperativeSecurityOrOrder withdrawnUnderChapterV originAnalysisDone : Bool) : Bool :=
  !imperativeSecurityOrOrder && !withdrawnUnderChapterV && (s == .refugee || originAnalysisDone)

/-- Source: Lei 27/2008 [corpo] art. 67 n.º 3 (vigor 2026-09-11). Family members get an extraordinary permit of the same validity as the beneficiary's. -/
def familyPermitYears (beneficiaryYears : Nat) : Nat := beneficiaryYears

/-- Source: Lei 27/2008 [corpo] art. 67 n.º 4, n.º 5 (vigor 2026-09-11). Issue and renewal of these permits are free of any fee. -/
def permitFeeCents (_s : ProtectionStatus) : Law.Cents := 0

/-- A family member of a refugee gets a longer initial permit than that of a subsidiary-protection family member. -/
theorem family_permit_follows_status :
    familyPermitYears (initialPermitYears .subsidiary) < familyPermitYears (initialPermitYears .refugee) := by
  decide

/-! ### Art. 79 -/

/-- Source: Lei 27/2008 [corpo] art. 79 n.º 3 (vigor 2026-09-11). The representative is appointed within 15 working days of the application. -/
def representativeAppointedInTime (workingDaysSinceApplication : Nat) : Bool :=
  workingDaysSinceApplication ≤ 15

/-- Result of the age determination. -/
inductive AgeFinding
  | minor
  | adult
  deriving DecidableEq, Repr

/-- Source: Lei 27/2008 [corpo] art. 79 n.º 8, n.º 9 (vigor 2026-09-11). After the assessment, well-founded doubts presume minority (n.º 8); refusing the medical examination is a rebuttable presumption of majority (n.º 9), read as prevailing over n.º 8 when both apply. -/
def agePresumption (refusedMedicalExam wellFoundedDoubtsRemain : Bool) : AgeFinding :=
  if refusedMedicalExam then .adult else if wellFoundedDoubtsRemain then .minor else .adult

/-- The other reading: n.º 8 alone decides and the refusal is ignored. -/
def agePresumptionNo9Ignored (_refusedMedicalExam wellFoundedDoubtsRemain : Bool) : AgeFinding :=
  if wellFoundedDoubtsRemain then .minor else .adult

/-- The two readings differ exactly when the examination was refused and well-founded doubts remain. -/
theorem agePresumption_readings_differ_exactly (r d : Bool) :
    agePresumption r d ≠ agePresumptionNo9Ignored r d ↔ (r = true ∧ d = true) := by
  cases r <;> cases d <;> decide

/-- Source: Lei 27/2008 [corpo] art. 79 n.º 10 (vigor 2026-09-11). No representative is needed when the AIMA concludes without any room for doubt that the person is over 18. -/
def representativeRequired (declaredMinor beyondDoubtOver18 : Bool) : Bool :=
  declaredMinor && !beyondDoubtOver18

/-- Source: Lei 27/2008 [corpo] art. 79 n.º 12, n.º 14 (vigor 2026-09-11). Adult reception centres are open to unaccompanied minors only from age 16 and only when in their best interest (the placements listed in n.º 12 do not include them). -/
def adultCentrePlacementPermitted (ageYears : Nat) (bestInterest : Bool) : Bool :=
  16 ≤ ageYears && bestInterest

/-- Under 16, adult centres are never allowed. -/
theorem no_adult_centre_under_16 (a : Nat) (h : a < 16) (b : Bool) :
    adultCentrePlacementPermitted a b = false := by
  simp [adultCentrePlacementPermitted]
  omega

/-! ### Art. 82 -/

/-- Methods of notification of n.º 1. -/
inductive NotificationMethod
  | personal
  | email
  | registeredLetter
  deriving DecidableEq, Repr

/-- Source: Lei 27/2008 [corpo] art. 82 n.º 1 (vigor 2026-09-11). Notification in person, by e-mail or by registered letter with return receipt to the last known address. -/
def validMethod (_m : NotificationMethod) : Bool := true

/-- Source: Lei 27/2008 [corpo] art. 82 n.º 2 (vigor 2026-09-11). A returned letter counts as notification if the applicant does not appear at the AIMA within 20 days of the return. -/
def returnedLetterNotified (appeared : Bool) (daysSinceReturn : Nat) : Bool :=
  !appeared && 20 < daysSinceReturn

/-- Source: Lei 27/2008 [corpo] art. 82 n.º 3 (vigor 2026-09-11). With a delivery receipt, e-mail notification is effected when the recipient opens the message (the date of access). -/
def emailNotifiedWithReceipt (accessDate : Option Law.Date) : Option Law.Date := accessDate

/-- The date reached by counting `remaining` further working days after `cur`, with a fuel bound on days scanned. -/
def countWorkingDays (isWorkingDay : Law.Date → Bool) (cur : Law.Date) : Nat → Nat → Law.Date
  | 0, _ => cur
  | fuel + 1, remaining =>
    if remaining = 0 then cur
    else
      let nxt := cur.addDays 1
      countWorkingDays isWorkingDay nxt fuel (if isWorkingDay nxt then remaining - 1 else remaining)

/-- The first working day on or after `d` (scanning at most 30 days). -/
def firstWorkingDayOnOrAfter (isWorkingDay : Law.Date → Bool) (d : Law.Date) : Law.Date :=
  countWorkingDays isWorkingDay (d.addDays 0) 31 (if isWorkingDay d then 0 else 1)

/-- Source: Lei 27/2008 [corpo] art. 82 n.º 4 (vigor 2026-09-11). Without a delivery receipt, e-mail notification is deemed effected on the fifth working day after sending (or the first working day after that, if it is not one), unless the person changed address, access was impossible or the provider blocked reception. -/
def emailDeemedNotificationDate (isWorkingDay : Law.Date → Bool) (sent : Law.Date)
    (addressChangeCommunicated accessImpossible filteredNotAttributable : Bool) : Option Law.Date :=
  if addressChangeCommunicated || accessImpossible || filteredNotAttributable then none
  else some (firstWorkingDayOnOrAfter isWorkingDay (countWorkingDays isWorkingDay sent 60 5))

/-- Monday to Friday are working days (weekday 0 is Monday). -/
def monToFri (d : Law.Date) : Bool := d.weekday < 5

-- Sent on Friday 2026-12-04, the fifth working day after is Friday 2026-12-11.
example : emailDeemedNotificationDate monToFri ⟨2026, 12, 4⟩ false false false = some ⟨2026, 12, 11⟩ := by decide +kernel

/-- One of the three exceptions removes the deemed notification. -/
theorem exception_blocks_deemed (w : Law.Date → Bool) (s : Law.Date) (a b c : Bool)
    (h : (a || b || c) = true) : emailDeemedNotificationDate w s a b c = none := by
  simp [emailDeemedNotificationDate, h]

/-! ### Art. 83-A -/

/-- Source: Lei 27/2008 [corpo] art. 83-A n.º 1 (vigor 2026-09-11). Interview, registration and application data are kept for 10 years from the final decision: the last day of the period. -/
def retentionEnd (finalDecision : Law.Date) : Law.Date :=
  ⟨finalDecision.y + 10, finalDecision.m, finalDecision.d⟩

/-- Source: Lei 27/2008 [corpo] art. 83-A n.º 1 (vigor 2026-09-11). The data are within the retention period on `today`. -/
def withinRetentionPeriod (finalDecision today : Law.Date) : Bool :=
  today ≤ retentionEnd finalDecision

/-- Retention is monotone in time: if kept on a later day, it was within the period on every earlier day. -/
theorem retention_downward_closed (f t1 t2 : Law.Date) (h : t1 ≤ t2)
    (h2 : withinRetentionPeriod f t2 = true) : withinRetentionPeriod f t1 = true := by
  simp only [withinRetentionPeriod, decide_eq_true_eq] at *
  exact Nat.le_trans h h2

/-! ### Art. 89 -/

/-- Publication date of Lei 27/2008 (Diário da República n.º 124/2008, Série I). -/
def publicationDate : Law.Date := ⟨2008, 6, 30⟩

/-- Source: Lei 27/2008 [corpo] art. 89 (vigor 1900-01-01). The law enters into force 60 days after publication. -/
def entryIntoForce : Law.Date := publicationDate.addDays 60

/-- Source: Lei 27/2008 [corpo] art. 89 (vigor 1900-01-01). The law applies to claims filed on or after entry into force and to asylum claims pending at that date. -/
def lawApplies (pendingAtEntryIntoForce : Bool) (filed : Law.Date) : Bool :=
  entryIntoForce ≤ filed || pendingAtEntryIntoForce

example : entryIntoForce = ⟨2008, 8, 29⟩ := by decide +kernel

end Law.Acts.Lei_27_2008.P012
