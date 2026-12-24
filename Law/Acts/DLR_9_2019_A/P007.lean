import Law.Common

/-!
# DLR 9/2019/A (corpo), batch 007: Azores space activities regime — prior qualification, licences, registration,
incidents, the EER, contra-ordenações, revenue split and regulation deadline

## Articles formalized
* art. 7 (prior qualification): purposes by operator kind (n.º 2), dispensation of information already certified
  (n.º 3), loss of the certificate for lack of reply (n.º 5), extinction causes (n.ºs 6–7), 90-day renunciation notice
  (n.º 6 b), prior hearing of at least 10 days (n.º 8).
* art. 8 (licence types): operation kinds, unitary/global/joint licences, 3-day prior notice for a global licence
  (n.º 4), the 30-day written confirmation that gates further operations (n.º 5).
* art. 10 (licence procedure): 90-day decision (n.º 1), timing of other authorisations (n.º 2), mandatory maritime
  opinion (n.º 3), eligibility for the special regime (n.º 4), dispensation from licensing (n.º 5).
* art. 13 (transfer of the licence): conditions, 60-day decision, caducity of the authorisation.
* art. 16 (renunciation of the licence): 120-day notice unless the EER consents to less.
* art. 17 (revocation): grounds and the hearing of at least 10 working days.
* art. 18 (registration): scope (n.ºs 1, 3), 2-day submission after launch and 2-day update notice.
* art. 21 (incidents and accidents): 24-hour report, immediate report of serious accidents and its addressees, 24-hour
  communication to the AE.
* art. 23 n.º 3 (EER): reply to requests and complaints within six months.
* art. 25 (contra-ordenações): the thirteen offences and their coima frames by person and, for g), i), k), by whether
  the falsehood/omission was determinant.
* art. 26 (accessory sanctions): which offences admit them, conditions, six months to two years.
* art. 27 n.º 3 and art. 32: 80 % / 20 % split of coimas and of fees between the Region and the AE / Portugal Space.
* art. 33: regulation within 90 days of entry into force (entry into force taken from art. 34).

## Modelling choices and readings
* Money is `Cents`; `euro n` = n euros. Day periods are counted on `Date.toDays`; "dias úteis" (art. 17 n.º 2) take
  the count of working days as an input. Hour periods (art. 21) are counted in hours.
* Art. 7 n.º 6 b) and art. 16 n.º 2: "antecedência não inferior a N dias" = notice date + N ≤ effect date; the EER's
  express consent to a shorter period is a `Bool` input.
* Art. 7 n.º 5: the certificate is lost when the update changes the basis of the qualification and the operator does
  not reply to the EER's notification (`certificateLost`). The reply period is not fixed in the text.
* Art. 10 n.º 4 and n.º 5: the judgement elements ("devidamente justificadas", "de forma satisfatória") are `Bool`
  inputs. N.º 4 only *allows* the regulation to create a special regime; we encode eligibility.
* Art. 23 n.º 3: "seis meses" is added as calendar months, clamping the day to the end of the month.
* Art. 25 n.º 5 a) i) and b) i): "determinante" is a `Bool` input. The negligence and attempt of n.º 6 are recorded as
  a flag only; their reduction comes from the RGCO, which is not modelled here.
* Art. 27 n.º 3 and art. 32: the Region's share is rounded down to the cent; the other share is the rest.
* Art. 33/34: publication 2019-05-09 (DR n.º 89/2019, header shown by `batches.py show`), entry into force the next day.

## Findings
* `false_registration_cheaper_than_omission`, `incident_false_same_as_missing`: depends on the
  reading. Art. 25 n.º 3 punishes *submitting false or incorrect* registration information (n.º 1 h)
  with 500–1 500 € / 5 000–25 000 €, while *not submitting* it at all (n.º 1 c) falls under n.º 2's
  1 000–3 740,98 € / 10 000–44 891,81 €. For incident reports, false and missing reports share
  alínea e) and the high frame (`incident_false_same_as_missing`).
  - If c) and h) are alternative offences for one registration (a submitted, if false, registration
    is not «não submissão»), both bounds of the false-information frame are lower, for both kinds of
    person: an operator who must register gains by lying rather than by staying silent.
  - If whoever submits false information also fails to submit the information that is due, c)
    applies to that case as well, and lying is not cheaper than silence. No defect. No theorem
    encodes this reading.

## Notes (not findings)
* Art. 25 n.º 2 frames end exactly at the RGCO art. 17 n.ºs 1–2 default maxima (`frame_high_eq_rgco_max`).
* Art. 26 n.º 2 b) allows the accessory sanction for g) only when the false information was determinant for the
  *concession* of the licence or qualification, while art. 25 n.º 5 a) i) also counts determinant for the
  *maintenance*; falsehood determinant only for maintenance gets the higher coima but no accessory sanction
  (`maintenance_only_no_accessory`).
* The hearing before extinction of a qualification is "não inferior a 10 dias" (art. 7 n.º 8), before revocation of a
  licence "10 dias úteis" (art. 17 n.º 2); renouncing a qualification needs 90 days' notice, a licence 120
  (`renunciation_notice_order`).
* Art. 25 n.º 1 j), l), m) and n.º 5 b) share the lowest frame; every alínea of n.º 1 has exactly one frame
  (`frame` is total), and every frame has min ≤ max and legal-person bounds above the natural-person ones.
* Art. 21 n.º 2 "de imediato" has no measurable period; it is a `Bool` (`seriousAccidentReportOk`).

## Left out
* The competence and cooperation clauses of art. 23 n.ºs 1, 2, 4, 5 and art. 27 n.ºs 1–2
  (organisational), the content list of the register (art. 18 n.º 2) beyond its scope.
-/

namespace Law.Acts.DLR_9_2019_A.P007

open Law

/-- Whole euros as cents. -/
def euro (n : Int) : Cents := n * 100

/-! ## Art. 7 — prior qualification -/

/-- The operators that may seek prior qualification. -/
inductive OperatorKind where
  | launchCentre | launchReturn | commandControl
  deriving DecidableEq, Repr

/-- The four things a prior qualification can attest. -/
inductive PQPurpose where
  | capacity        -- a) technical, economic and financial capacity
  | centreSystems   -- b) systems and processes of the launch centre
  | objectSpecs     -- c) characteristics of the space object
  | ccCentreSystems -- d) systems of the command-and-control centre
  deriving DecidableEq, Repr

/-- Source: DLR 9/2019/A [corpo] art. 7 n.º 2 (vigor 1900-01-01). Which purposes of prior qualification apply to each operator kind. -/
def pqApplies : OperatorKind → PQPurpose → Bool
  | _, .capacity => true
  | .launchCentre, .centreSystems => true
  | .launchReturn, .objectSpecs => true
  | .commandControl, .objectSpecs => true
  | .commandControl, .ccCentreSystems => true
  | _, _ => false

/-- Source: DLR 9/2019/A [corpo] art. 7 n.º 3 (vigor 1900-01-01). An item must still be submitted in licensing unless a certificate of prior qualification already contains it. -/
def mustSubmitInLicensing (hasCertificate itemInCertificate : Bool) : Bool :=
  !(hasCertificate && itemInCertificate)

/-- Source: DLR 9/2019/A [corpo] art. 7 n.º 5 (vigor 1900-01-01). The certificate is lost when an update changes the basis of the qualification and the operator does not reply to the EER's notification. -/
def certificateLost (updateChangesBasis operatorReplied : Bool) : Bool :=
  updateChangesBasis && !operatorReplied

/-- Causes of extinction of a prior qualification (n.º 6 a)–e), n.º 7). -/
inductive PQExtinction where
  | cessation | renunciation | conditionsChanged | nonCompliance | safety | licenceExtinct
  deriving DecidableEq, Repr

/-- Source: DLR 9/2019/A [corpo] art. 7 n.º 6 b) (vigor 1900-01-01). Renunciation of the certificate: written notice at least 90 days before the effect date, unless the EER expressly consents to less. -/
def pqRenunciationValid (written : Bool) (notice effect : Date) (eerConsentsShorter : Bool) : Bool :=
  written && (eerConsentsShorter || decide (notice.toDays + 90 ≤ effect.toDays))

/-- Source: DLR 9/2019/A [corpo] art. 7 n.º 7 (vigor 1900-01-01). The EER may extinguish the qualification of a licensed operator whose licence ends, if holding the licence had a relevant impact on the qualification. -/
def pqLicenceGround (grantedToLicensed licenceExtinguished relevantImpact : Bool) : Bool :=
  grantedToLicensed && licenceExtinguished && relevantImpact

/-- Source: DLR 9/2019/A [corpo] art. 7 n.º 6 (vigor 1900-01-01). Extinction under n.º 6 is automatic; under n.º 7 it is a discretionary EER decision. -/
def pqExtinctionAutomatic : PQExtinction → Bool
  | .licenceExtinct => false
  | _ => true

/-- Source: DLR 9/2019/A [corpo] art. 7 n.º 8 (vigor 1900-01-01). Causes c), d), e) of n.º 6 and n.º 7 require prior notice to the operator. -/
def pqNeedsHearing : PQExtinction → Bool
  | .conditionsChanged | .nonCompliance | .safety | .licenceExtinct => true
  | .cessation | .renunciation => false

/-- Source: DLR 9/2019/A [corpo] art. 7 n.º 8 (vigor 1900-01-01). The extinction is lawful only after notice with a reply period fixed by the EER of at least 10 days (when a hearing is required). -/
def pqExtinctionProcedureOk (c : PQExtinction) (notified : Bool) (replyDays : Nat) : Bool :=
  !pqNeedsHearing c || (notified && decide (10 ≤ replyDays))

/-! ## Art. 8 — licence types -/

inductive OperationKind where
  | launchReturn | commandControl
  deriving DecidableEq, Repr

inductive LicenceType where
  | unitary | global
  deriving DecidableEq, Repr

/-- Source: DLR 9/2019/A [corpo] art. 8 n.º 3 (vigor 1900-01-01). A joint licence covers launch/return operations with the corresponding command-and-control operations; it is issued to one of the operators involved. -/
def jointLicenceAdmissible (kinds : List OperationKind) (holderAmongOperators : Bool) : Bool :=
  kinds.contains .launchReturn && holderAmongOperators

/-- Source: DLR 9/2019/A [corpo] art. 8 n.º 4 (vigor 1900-01-01). The holder of a global licence notifies each operation to the EER at least three days before its planned date. -/
def globalNoticeOk (lt : LicenceType) (notice planned : Date) : Bool :=
  match lt with
  | .unitary => true
  | .global => decide (notice.toDays + 3 ≤ planned.toDays)

/-- Source: DLR 9/2019/A [corpo] art. 8 n.º 5 (vigor 1900-01-01). Deadline for the EER's written confirmation: 30 days after complete submission. -/
def confirmationDeadline (completeSubmission : Date) : Date := completeSubmission.addDays 30

/-- Source: DLR 9/2019/A [corpo] art. 8 n.º 5 (vigor 1900-01-01). When the EER demands the information of an extinct certificate, a further operation under the global licence needs its written confirmation. -/
def globalOperationAllowed (eerDemandedInfo writtenConfirmation : Bool) : Bool :=
  !eerDemandedInfo || writtenConfirmation

/-! ## Art. 10 — licensing procedure -/

/-- Source: DLR 9/2019/A [corpo] art. 10 n.º 1 (vigor 1900-01-01). Decision on the licence within 90 days of receipt of the complete request. -/
def licenceDecisionDeadline (completeRequest : Date) : Date := completeRequest.addDays 90

/-- When the documents for other authorisations are submitted. -/
inductive OtherAuthTiming where
  | withLicenceRequest | beforeEachOperation | noSpecialRule
  deriving DecidableEq, Repr

/-- Source: DLR 9/2019/A [corpo] art. 10 n.º 2 (vigor 1900-01-01). Unitary licence: with the licence request; global licence: before each operation when the EER so indicates. -/
def otherAuthTiming : LicenceType → Bool → OtherAuthTiming
  | .unitary, _ => .withLicenceRequest
  | .global, true => .beforeEachOperation
  | .global, false => .noSpecialRule

/-- Source: DLR 9/2019/A [corpo] art. 10 n.º 3 (vigor 1900-01-01). A licence for activities in the adjacent maritime zones needs the opinion of the regional directorate for the sea. -/
def maritimeOpinionRequired (inAdjacentMaritimeZones : Bool) : Bool := inAdjacentMaritimeZones

/-- Inputs for the special licensing regime of art. 10 n.º 4. -/
structure SpecialRegimeFacts where
  publicOrIntlOrg : Bool        -- a)
  exclusivelyScientificEtc : Bool -- b) first part
  experimentalHighRiskJustified : Bool -- b) second part
  noPublicRisk : Bool           -- b) "sem implicações de riscos públicos"
  authorisedByEquivalentState : Bool -- c)

/-- Source: DLR 9/2019/A [corpo] art. 10 n.º 4 (vigor 1900-01-01). The situations in which the regulation may provide reduced deadlines or simplified procedures. -/
def specialRegimeEligible (f : SpecialRegimeFacts) : Bool :=
  f.publicOrIntlOrg
  || ((f.exclusivelyScientificEtc || f.experimentalHighRiskJustified) && f.noPublicRisk)
  || f.authorisedByEquivalentState

/-- Source: DLR 9/2019/A [corpo] art. 10 n.º 5 (vigor 1900-01-01). Licensing may be waived for Portuguese or established operators that prove authorisation and compliance under the law of a State with a qualifying agreement. -/
def licensingWaivable (portugueseOrEstablished provedAuthorisationAndCompliance stateHasAgreement : Bool) : Bool :=
  portugueseOrEstablished && provedAuthorisationAndCompliance && stateHasAgreement

/-! ## Art. 13 — transfer of the licence -/

/-- Source: DLR 9/2019/A [corpo] art. 13 n.ºs 1–2 (vigor 1900-01-01). Transfer may be authorised only on the holder's request, with the transferee's full data and acceptance, if the conditions of grant are met. -/
def transferAuthorisable (holderRequested transfereeDataComplete transfereeAccepts grantConditionsMet : Bool) : Bool :=
  holderRequested && transfereeDataComplete && transfereeAccepts && grantConditionsMet

/-- Source: DLR 9/2019/A [corpo] art. 13 n.º 3 (vigor 1900-01-01). Decision on the transfer within 60 days. -/
def transferDecisionDeadline (request : Date) : Date := request.addDays 60

/-- Source: DLR 9/2019/A [corpo] art. 13 n.º 5 (vigor 1900-01-01). The authorisation lapses if the transfer contract is not concluded within the period it fixes. -/
def transferAuthorisationLapsed (deadline : Date) (concludedOn : Option Date) : Bool :=
  match concludedOn with
  | none => true
  | some d => decide (deadline < d)

/-! ## Art. 16 — renunciation of the licence -/

/-- Source: DLR 9/2019/A [corpo] art. 16 n.ºs 1–2 (vigor 1900-01-01). Written notice at least 120 days before the effect date (before the licence term), unless the EER expressly consents to less. -/
def licenceRenunciationValid (written beforeTerm : Bool) (notice effect : Date) (eerConsentsShorter : Bool) : Bool :=
  written && beforeTerm && (eerConsentsShorter || decide (notice.toDays + 120 ≤ effect.toDays))

/-! ## Art. 17 — revocation -/

structure RevocationFacts where
  breachOfDutiesOrInsurance : Bool -- a)
  ignoredDeterminations : Bool     -- b)
  repeatedInfoFailureArt24 : Bool  -- c) "reiteradamente"
  safetyImperative : Bool          -- d)

/-- Source: DLR 9/2019/A [corpo] art. 17 n.ºs 1–2 (vigor 1900-01-01). Revocation needs a ground and a prior notice with a reply period of at least 10 working days. -/
def revocationLawful (f : RevocationFacts) (notified : Bool) (replyWorkingDays : Nat) : Bool :=
  (f.breachOfDutiesOrInsurance || f.ignoredDeterminations || f.repeatedInfoFailureArt24 || f.safetyImperative)
  && notified && decide (10 ≤ replyWorkingDays)

/-! ## Art. 18 — registration -/

/-- Source: DLR 9/2019/A [corpo] art. 18 n.ºs 1, 3 a) (vigor 1900-01-01). An object is registered when the Region is the launch or return site, or when it is launched, returned or controlled by an operator licensed in the Region. -/
def registrable (regionLaunchOrReturnSite operatedByRegionalLicensee : Bool) : Bool :=
  regionLaunchOrReturnSite || operatedByRegionalLicensee

/-- Source: DLR 9/2019/A [corpo] art. 18 n.ºs 5–6 (vigor 1900-01-01). Registration information
within two days after launch, and not before it («dois dias após o lançamento do objeto
espacial»); every update within two days of the change, and not before it, because an update
presupposes the change. -/
def registrationTimely (event submitted : Date) : Bool :=
  decide (event.toDays ≤ submitted.toDays) && decide (submitted.toDays ≤ event.toDays + 2)

/-- Launched on 10 June 2026: submitted on that day it is in time, on the 9th it is not. -/
example : registrationTimely ⟨2026, 6, 10⟩ ⟨2026, 6, 10⟩ = true ∧
    registrationTimely ⟨2026, 6, 10⟩ ⟨2026, 6, 9⟩ = false := by decide +kernel

/-! ## Art. 21 — incidents and accidents -/

/-- Source: DLR 9/2019/A [corpo] art. 21 n.º 1 (vigor 1900-01-01). Report to the EER within 24 hours of knowledge (times in hours). -/
def incidentReportTimely (knowledgeHour reportHour : Nat) : Bool :=
  decide (reportHour ≤ knowledgeHour + 24)

/-- Addressees of the immediate report of a serious accident. -/
inductive Addressee where
  | eer | environmentDirectorate | srpcba | seaDirectorate
  deriving DecidableEq, Repr

/-- Source: DLR 9/2019/A [corpo] art. 21 n.º 2 (vigor 1900-01-01). Serious accidents go immediately to the EER, environment directorate and SRPCBA, plus the sea directorate for maritime activities. -/
def seriousAccidentAddressees (maritime : Bool) : List Addressee :=
  [.eer, .environmentDirectorate, .srpcba] ++ (if maritime then [.seaDirectorate] else [])

/-- Source: DLR 9/2019/A [corpo] art. 21 n.º 2 (vigor 1900-01-01). The report is compliant if immediate and sent to every required addressee. -/
def seriousAccidentReportOk (maritime immediate : Bool) (sentTo : List Addressee) : Bool :=
  immediate && (seriousAccidentAddressees maritime).all (sentTo.contains ·)

/-- Source: DLR 9/2019/A [corpo] art. 21 n.º 5 (vigor 1900-01-01). The EER communicates occurrences and reports to the AE within at most 24 hours. -/
def aeCommunicationTimely (receivedHour sentHour : Nat) : Bool :=
  decide (sentHour ≤ receivedHour + 24)

/-! ## Art. 23 n.º 3 — reply to requests and complaints -/

/-- Add calendar months, clamping the day to the month's end. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DLR 9/2019/A [corpo] art. 23 n.º 3 (vigor 1900-01-01). The EER's reasoned reply to a request or complaint is due within six months of its formulation. -/
def complaintReplyDeadline (formulated : Date) : Date := addMonths formulated 6

/-! ## Art. 25 — contra-ordenações -/

/-- The alíneas of art. 25 n.º 1. -/
inductive Offence where
  | a | b | c | d | e | f | g | h | i | j | k | l | m
  deriving DecidableEq, Repr

inductive Person where
  | natural | legal
  deriving DecidableEq, Repr

structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: DLR 9/2019/A [corpo] art. 25 n.º 2 (vigor 1900-01-01). Frame for a) to f): 1 000–3 740,98 € (natural), 10 000–44 891,81 € (legal). -/
def frameHigh : Person → Frame
  | .natural => ⟨euro 1000, 374098⟩
  | .legal => ⟨euro 10000, 4489181⟩

/-- Source: DLR 9/2019/A [corpo] art. 25 n.ºs 3, 5 a) (vigor 1900-01-01). Frame for h), and for determinant g), i), k): 500–1 500 € / 5 000–25 000 €. -/
def frameMid : Person → Frame
  | .natural => ⟨euro 500, euro 1500⟩
  | .legal => ⟨euro 5000, euro 25000⟩

/-- Source: DLR 9/2019/A [corpo] art. 25 n.ºs 4, 5 b) (vigor 1900-01-01). Frame for j), l), m), and non-determinant g), i), k): 250–750 € / 2 500–15 000 €. -/
def frameLow : Person → Frame
  | .natural => ⟨euro 250, euro 750⟩
  | .legal => ⟨euro 2500, euro 15000⟩

/-- Source: DLR 9/2019/A [corpo] art. 25 n.ºs 1–5 (vigor 1900-01-01). Coima frame for each offence; `determinant` matters only for g), i) (falsehood decisive for grant/maintenance) and k) (non-update decisive for maintaining the qualification). -/
def frame (o : Offence) (p : Person) (determinant : Bool) : Frame :=
  match o with
  | .a | .b | .c | .d | .e | .f => frameHigh p
  | .h => frameMid p
  | .j | .l | .m => frameLow p
  | .g | .i | .k => if determinant then frameMid p else frameLow p

/-- Source: DLR 9/2019/A [corpo] art. 25 n.º 6 (vigor 1900-01-01). Negligence and attempt are punishable for every offence (reduction under the RGCO, not modelled). -/
def negligenceAndAttemptPunishable (_ : Offence) : Bool := true

/-- A coima amount lies in its frame. -/
def coimaLawful (o : Offence) (p : Person) (det : Bool) (x : Cents) : Bool :=
  let fr := frame o p det
  decide (fr.lo ≤ x ∧ x ≤ fr.hi)

/-- Source: DL 433/1982 [corpo] art. 17 n.ºs 1–2 (vigor 2002-01-01). RGCO default maxima: 3 740,98 € (natural), 44 891,81 € (legal). -/
def rgcoDefaultMax : Person → Cents
  | .natural => 374098
  | .legal => 4489181

theorem frames_wellformed (o : Offence) (p : Person) (det : Bool) :
    (frame o p det).lo ≤ (frame o p det).hi := by
  cases o <;> cases p <;> cases det <;> decide

theorem legal_above_natural (o : Offence) (det : Bool) :
    (frame o .natural det).lo < (frame o .legal det).lo ∧
    (frame o .natural det).hi < (frame o .legal det).hi := by
  cases o <;> cases det <;> decide

/-- The n.º 2 frames end exactly at the RGCO default maxima. -/
theorem frame_high_eq_rgco_max (p : Person) : (frameHigh p).hi = rgcoDefaultMax p := by
  cases p <;> rfl

/-- No frame of art. 25 exceeds the RGCO default maxima. -/
theorem frames_within_rgco (o : Offence) (p : Person) (det : Bool) :
    (frame o p det).hi ≤ rgcoDefaultMax p := by
  cases o <;> cases p <;> cases det <;> decide

/-- Finding that depends on the reading: if c) and h) are alternative offences, false registration
information (h) is punished below omitting it (c), at both bounds, for both persons. If c) also
applies to whoever submits false information, there is no defect. -/
theorem false_registration_cheaper_than_omission (p : Person) (d1 d2 : Bool) :
    (frame .h p d1).lo < (frame .c p d2).lo ∧ (frame .h p d1).hi < (frame .c p d2).hi := by
  cases p <;> cases d1 <;> cases d2 <;> decide

/-- Contrast: for incident reports, false and missing reports are the same alínea e), hence the same frame. -/
theorem incident_false_same_as_missing (p : Person) (d : Bool) : frame .e p d = frameHigh p := by
  cases p <;> rfl

/-- For natural persons the h) and c) frames overlap exactly on 1 000–1 500 €. -/
theorem h_and_c_overlap_natural (x : Cents) :
    coimaLawful .h .natural false x ∧ coimaLawful .c .natural false x ↔ euro 1000 ≤ x ∧ x ≤ euro 1500 := by
  simp [coimaLawful, frame, frameMid, frameHigh, euro]
  unfold Cents at *; omega

/-! ## Art. 26 — accessory sanctions -/

/-- Source: DLR 9/2019/A [corpo] art. 26 n.ºs 1–2 (vigor 1900-01-01). Accessory sanction possible for a), and for b), d), e), f), g) — e) only if the occurrence is imputable to the operator, g) only if the falsehood was determinant for the concession. -/
def accessoryAvailable (o : Offence) (imputableToOperator determinantForConcession : Bool) : Bool :=
  match o with
  | .a | .b | .d | .f => true
  | .e => imputableToOperator
  | .g => determinantForConcession
  | _ => false

/-- Source: DLR 9/2019/A [corpo] art. 26 n.ºs 1–2 (vigor 1900-01-01). Duration of the prohibition/suspension: six months to two years. -/
def accessoryDurationOk (months : Nat) : Bool := decide (6 ≤ months ∧ months ≤ 24)

/-- Note: a g) falsehood determinant only for maintenance takes the higher coima (art. 25 n.º 5 a) i)) but no accessory. -/
theorem maintenance_only_no_accessory (p : Person) (imp : Bool) :
    frame .g p true = frameMid p ∧ accessoryAvailable .g imp false = false := by
  cases p <;> cases imp <;> decide

/-- Neither c) nor h) (registration) admits an accessory sanction. -/
theorem registration_no_accessory (i dc : Bool) :
    accessoryAvailable .c i dc = false ∧ accessoryAvailable .h i dc = false := by
  constructor <;> rfl

/-! ## Art. 27 n.º 3 and art. 32 — revenue split -/

/-- Source: DLR 9/2019/A [corpo] art. 27 n.º 3 (vigor 1900-01-01). Coimas: 80 % to the Region (rounded down), the rest (20 %) to the AE. -/
def coimaSplit (x : Cents) : Cents × Cents := (x * 80 / 100, x - x * 80 / 100)

/-- Source: DLR 9/2019/A [corpo] art. 32 (vigor 1900-01-01). Fees and TUE: 80 % to the Azores, the rest (20 %) to Portugal Space. -/
def feeSplit (x : Cents) : Cents × Cents := (x * 80 / 100, x - x * 80 / 100)

/-- The two splits coincide. -/
theorem splits_agree (x : Cents) : coimaSplit x = feeSplit x := rfl

/-! ## Art. 33 — regulation deadline -/

/-- Source: DLR 9/2019/A [corpo] art. 34 (vigor 1900-01-01). Entry into force on the day after publication (DR n.º 89/2019 of 2019-05-09). -/
def entryIntoForce : Date := (Date.mk 2019 5 9).addDays 1

/-- Source: DLR 9/2019/A [corpo] art. 33 (vigor 1900-01-01). The regional regulatory decree (arts. 7, 9, 10, 18, 19) and the portaria (art. 30) are due within 90 days of entry into force. -/
def regulationDeadline : Date := entryIntoForce.addDays 90

theorem regulationDeadline_value : regulationDeadline = ⟨2019, 8, 8⟩ := by decide +kernel

/-! ## Cross-article comparisons -/

/-- Renouncing a licence needs more notice than renouncing a qualification: a 90-to-119-day notice suffices for one, not the other. -/
theorem renunciation_notice_order :
    pqRenunciationValid true ⟨2025, 1, 1⟩ ⟨2025, 4, 1⟩ false = true ∧
    licenceRenunciationValid true true ⟨2025, 1, 1⟩ ⟨2025, 4, 1⟩ false = false := by decide

/-- Every qualification renunciation valid under art. 16's 120 days is valid under art. 7's 90. -/
theorem licence_notice_implies_pq (n e : Date) (c : Bool) :
    licenceRenunciationValid true true n e c = true → pqRenunciationValid true n e c = true := by
  simp only [licenceRenunciationValid, pqRenunciationValid, Bool.true_and, Bool.or_eq_true,
    decide_eq_true_eq]
  intro h
  rcases h with h | h
  · exact Or.inl h
  · exact Or.inr (by omega)

/-- Prior qualification's capacity purpose applies to every operator; the other three are kind-specific. -/
theorem capacity_universal (k : OperatorKind) : pqApplies k .capacity = true := by cases k <;> rfl

end Law.Acts.DLR_9_2019_A.P007
