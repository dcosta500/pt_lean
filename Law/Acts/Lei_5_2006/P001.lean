import Law.Common
import Law.Armas.Lei5_2006

/-!
# Lei n.º 5/2006 (Regime Jurídico das Armas e Munições) — batch 001

Articles formalized (all in context `decreto`): 1, 11-B, 13, 16, 21, 26, 28, 30, 31, 37, 38, 39, 46, 48, 50, 51, 56, 60,
60-A, 60-B, 60-C, 60-D, 61, 62. The classes (`WClass`) and licences (`Lic`) are imported from `Law.Armas.Lei5_2006`.

## Modelling choices and readings
* Periods in days run from the date given as an input (the statute often does not say from when: art. 31 n.º 3, art. 13 n.º 4,
  art. 39 n.º 2 j), art. 46 n.º 5, art. 30 n.º 4 and art. 38 n.º 3 are read from the document / request named in the definition);
  the first day counted is the trigger day itself (`within`).
* Periods in years or months end on the corresponding day (`addYears`, `addMonths`, day cut to the length of the month), the
  last day being included ("válido por cinco anos").
* "Dias úteis" are not computed from a calendar: the number of working days elapsed is an input.
* "Maiores de 18 anos" uses `AgeReading` of the existing module (inclusive: has completed 18).
* Judgment facts ("idóneo", "justificadamente", "razões devidamente justificadas", "motivos para suspeitar") are `Bool` inputs.
* Art. 21 n.º 8: the exception needs the certificate (reading `certificateAlways`); the alternative reading, in which members of
  the forces are exempt without a certificate, is `memberWithoutCertificate`. They differ exactly for a member without certificate.
* Art. 38 n.º 3: a), b) and c) are read cumulatively (the list has no "ou").
* Art. 60-B n.º 3: "punível por pena de pelo menos quatro anos" is read as a *maximum* of at least four years.
* Art. 62 n.º 5: the 24 months run from the issue date and bound the re-export / re-import date.

## Findings
* `art62_8_cites_no_ground`: art. 62 n.º 8 allows a 10-day suspension "por suspeita de irregularidade face ao disposto nos n.os 7 e 8
  do artigo 60.º-B", but those paragraphs state no ground of suspicion (n.º 7 is the extension of the period, n.º 8 what the PSP may
  do during it); the grounds are in n.º 6 a) and b). Under the literal reading the condition of art. 62 n.º 8 cannot be met by any
  of the cited provisions. The likely intended reference is n.os 6 e 7; this is a drafting error, not a different rule.

## Observations (not findings)
* `licenceB_exports_only_classB`: art. 60 n.º 3 b) and art. 61 n.º 2 b) give the licence B holder only class B weapons, although
  licence B covers classes B to F (`art12`), whereas the holders of the lower licences C, D, E ... get their own classes.
* `breech_exemption_asymmetry`: art. 60 n.º 7 exempts breeches by armeiros of types 1 and 2, art. 61 n.º 7 only type 1; type 2
  cannot import anyway (art. 48 n.º 1 b)), see `type2_cannot_import`.

## Left out
Art. 1 n.º 5 and 6 are modelled only as exclusions; art. 21 n.º 3 to 5 (single hunting procedure, who runs and examines it),
art. 28 n.º 3 content of the PSP notice beyond its window, art. 30 n.º 3 (safety conditions, judgment), art. 46 n.º 6, art. 48
n.º 6, 8, 10, 12, 13 (PSP judgment, equivalence, scope of trade, portaria, transport), art. 51 n.º 1 (general duties) and n.º 4, 6,
art. 56 n.º 2 (scope), art. 60 n.º 5, 6, art. 60-A n.º 5, 6, art. 60-B n.º 1, 2, 4, 5, 8, art. 62 n.º 2, 3, 7, art. 60-D n.º 2 to 5.
-/

namespace Law.Acts.Lei_5_2006.P001

open Law Law.Armas

/-! ## Calendar helpers -/

/-- `event` falls on `start` or within `n` days after it. -/
def within (start event : Date) (n : Nat) : Bool :=
  start.toDays ≤ event.toDays && event.toDays ≤ start.toDays + n

/-- Same day `n` years later (29 February is cut to 28 February in a non-leap year). -/
def addYears (d : Date) (n : Nat) : Date :=
  if d.m == 2 && d.d == 29 && !Date.isLeap (d.y + n) then ⟨d.y + n, 2, 28⟩ else ⟨d.y + n, d.m, d.d⟩

/-- Same day `n` months later (day cut to the length of the month). -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- `event` is on or before `end_`. -/
def notAfter (event end_ : Date) : Bool := event.toDays ≤ end_.toDays

/-! ## Art. 1 — scope -/

/-- Facts about an activity and the object it concerns that matter for the scope of the law. -/
structure ScopeItem where
  forArmedForcesSecurityOrExcludedService : Bool
  exclusivelyMilitary : Bool
  isFirearm : Bool
  fabricationDate : Option Date
  obsoleteAmmunitionInPortaria : Bool
  obsoleteByPspExpertise : Bool
  isWhiteWeapon : Bool
  collectionWhiteWeaponJustified : Bool
  reenactmentWhiteWeaponAuthorised : Bool
  isLaunchDevice : Bool
  noProjectileOrNonCombustionOnly : Bool
  muzzleEnergyMilliJoule : Nat
  heldByMilitaryOrSecurityMember : Bool
  directive2009_43Transfer : Bool

/-- Source: Lei 5/2006 [decreto] art. 1 n.º 2 a 6 (vigor 2019-08-23). The activities excluded from the law: services and military
use, firearms made before 1 January 1900, obsolete ammunition, white weapons for collection or authorised re-enactment, devices
without projectile or without combustion propellant at or below 13 J, holding by members of the forces, Directive 2009/43/CE transfers. -/
def scopeExcluded (i : ScopeItem) : Bool :=
  i.forArmedForcesSecurityOrExcludedService || i.exclusivelyMilitary
  || (i.isFirearm && i.fabricationDate.any (fun d => d.key < 19000101))
  || i.obsoleteAmmunitionInPortaria || i.obsoleteByPspExpertise
  || (i.isWhiteWeapon && (i.collectionWhiteWeaponJustified || i.reenactmentWhiteWeaponAuthorised))
  || (i.isLaunchDevice && i.noProjectileOrNonCombustionOnly && i.muzzleEnergyMilliJoule ≤ 13000)
  || i.heldByMilitaryOrSecurityMember || i.directive2009_43Transfer

/-- An item with none of the exclusion facts. -/
def plainItem : ScopeItem :=
  ⟨false, false, false, none, false, false, false, false, false, false, false, 0, false, false⟩

/-- The 13 J limit of art. 1 n.º 4 c) is inclusive: 13 J is excluded, 13,001 J is inside the law. -/
theorem energy_limit_13J :
    scopeExcluded { plainItem with isLaunchDevice := true, noProjectileOrNonCombustionOnly := true, muzzleEnergyMilliJoule := 13000 } = true
    ∧ scopeExcluded { plainItem with isLaunchDevice := true, noProjectileOrNonCombustionOnly := true, muzzleEnergyMilliJoule := 13001 } = false := by
  decide

/-- The 1900 limit is a cliff: a firearm made on 31 December 1899 is outside the law, one made on 1 January 1900 inside. -/
theorem fabrication_1900_cliff :
    scopeExcluded { plainItem with isFirearm := true, fabricationDate := some ⟨1899, 12, 31⟩ } = true
    ∧ scopeExcluded { plainItem with isFirearm := true, fabricationDate := some ⟨1900, 1, 1⟩ } = false := by
  decide

/-- A white weapon for re-enactment is excluded only when the event is authorised by the PSP. -/
theorem reenactment_needs_authorisation :
    scopeExcluded { plainItem with isWhiteWeapon := true, reenactmentWhiteWeaponAuthorised := false } = false := by
  decide

/-! ## Art. 11-B — deactivation -/

/-- Source: Lei 5/2006 [decreto] art. 11-B n.º 3 (vigor 2019-08-23). A certified or recognised deactivated firearm is
automatically reclassified in class G, whatever its former class. -/
def classAfterDeactivation (certifiedOrRecognised : Bool) (former : WClass) : WClass :=
  if certifiedOrRecognised then .G else former

/-- A prohibited class A weapon that is certified as deactivated leaves class A. -/
theorem certified_leaves_classA : classAfterDeactivation true .A = .G := by decide

/-- Source: Lei 5/2006 [decreto] art. 11-B n.º 2 (vigor 2019-08-23). A firearm deactivated by an armeiro may be handed back to
the owner only after it was presented to the PSP and the certificate issued. -/
def mayReturnToOwner (deactivatedByArmeiro presentedToPsp certificateIssued : Bool) : Bool :=
  !deactivatedByArmeiro || (presentedToPsp && certificateIssued)

/-- Source: Lei 5/2006 [decreto] art. 11-B n.º 4 (vigor 2019-08-23). The deactivation certificate issued by a Member State
authority must be communicated to the PSP within 15 days of the transfer or import. -/
def deactivationCertificateCommunicatedInTime (transferOrImportDate communicationDate : Date) : Bool :=
  within transferOrImportDate communicationDate 15

/-- Source: Lei 5/2006 [decreto] art. 11-B n.º 5 (vigor 2019-08-23). Outside the case of the previous number (certificate of a
Member State authority), the transfer or import of a deactivated firearm requires expert examination at the Centro Nacional de
Peritagens. -/
def needsExpertExamination (hasMemberStateCertificate : Bool) : Bool := !hasMemberStateCertificate

/-- Whether the deactivated weapon arrives by import or by transfer. -/
inductive DeactivationRoute | importation | transfer
  deriving DecidableEq, Repr

/-- What the PSP does with a deactivated firearm. -/
inductive DeactivationOutcome
  | markAndCertifyBeforeDelivery
  | deliverToOwner
  | deactivateAtOwnerRequest
  | transferOrImportProcedure
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 11-B n.º 6 a 8 (vigor 2019-08-23). If the deactivation conforms to Regulation (EU) 2015/2403
the PSP marks and certifies (import) or delivers (transfer); if not, it deactivates when the owner asks, or applies the
transfer or import procedures. -/
def deactivationOutcome (route : DeactivationRoute) (conforms ownerRequestsDeactivation : Bool) : DeactivationOutcome :=
  if conforms then
    match route with
    | .importation => .markAndCertifyBeforeDelivery
    | .transfer => .deliverToOwner
  else if ownerRequestsDeactivation then .deactivateAtOwnerRequest
  else .transferOrImportProcedure

/-! ## Art. 13 — licence B -/

/-- Facts for a licence B request. -/
structure LicenceBFacts where
  specialProvisionApplies : Bool
  yearsInQualifyingActivity : Nat
  rightCeasedByDismissalCompulsoryOrIncapacityRetirement : Bool
  convictedOfCrimeAgainstPersonsChaptersIToV : Bool

/-- Source: Lei 5/2006 [decreto] art. 13 n.º 1 e 3 (vigor 2019-08-23). Licence B requires proof of at least four years in an activity
carrying the right to use and carry class B weapons (unless a special provision applies) and is refused in the two cases of n.º 3. -/
def licenceBGrantable (f : LicenceBFacts) : Bool :=
  (f.specialProvisionApplies || 4 ≤ f.yearsInQualifyingActivity)
  && !f.rightCeasedByDismissalCompulsoryOrIncapacityRetirement && !f.convictedOfCrimeAgainstPersonsChaptersIToV

/-- Cliff: with 3 years the licence is not grantable, with 4 it is (no other obstacle). -/
theorem licenceB_four_year_cliff :
    licenceBGrantable ⟨false, 3, false, false⟩ = false ∧ licenceBGrantable ⟨false, 4, false, false⟩ = true := by decide

/-- The two refusals of n.º 3 apply even to a request under a special provision. -/
theorem licenceB_refusal_overrides_special (n : Nat) :
    licenceBGrantable ⟨true, n, true, false⟩ = false ∧ licenceBGrantable ⟨true, n, false, true⟩ = false := by
  simp [licenceBGrantable]

/-- The content required of a licence B request. -/
structure LicenceBRequest where
  fullName : Bool
  idNumberAndValidity : Bool
  birthDate : Bool
  profession : Bool
  maritalStatus : Bool
  birthplace : Bool
  nationality : Bool
  residence : Bool
  qualifyingMedicalCertificate : Bool
  criminalRecord : Bool

/-- Source: Lei 5/2006 [decreto] art. 13 n.º 2 (vigor 2019-08-23). A licence B request must state all the items listed. -/
def licenceBRequestComplete (r : LicenceBRequest) : Bool :=
  r.fullName && r.idNumberAndValidity && r.birthDate && r.profession && r.maritalStatus && r.birthplace && r.nationality
  && r.residence && r.qualifyingMedicalCertificate && r.criminalRecord

/-- Source: Lei 5/2006 [decreto] art. 13 n.º 4 (vigor 2019-08-23). The PSP issues the licence within 90 days (counted from the request). -/
def licenceBIssuedInTime (requestDate issueDate : Date) : Bool := within requestDate issueDate 90

/-! ## Art. 16 — licence E -/

/-- Facts for a licence E request. -/
structure LicenceEFacts where
  ageInYears : Nat
  fullCivilRights : Bool
  justifiesNeed : Bool
  suitable : Bool
  medicalCertificate : Bool

/-- Source: Lei 5/2006 [decreto] art. 16 n.º 1 e 2 (vigor 2019-08-23). Licence E may be granted to persons over 18 meeting the four
cumulative conditions a) to d); suitability is an input (assessed as in the cited paragraphs). -/
def licenceEGrantable (rd : AgeReading) (f : LicenceEFacts) : Bool :=
  maiorDe rd 18 f.ageInYears && f.fullCivilRights && f.justifiesNeed && f.suitable && f.medicalCertificate

/-- The two readings of "maiores de 18 anos" differ exactly for an applicant of 18 completed years. -/
theorem licenceE_age_readings (f : LicenceEFacts) (h : f.ageInYears = 18) (ok : f.fullCivilRights = true)
    (j : f.justifiesNeed = true) (s : f.suitable = true) (m : f.medicalCertificate = true) :
    licenceEGrantable .inclusive f = true ∧ licenceEGrantable .strict f = false := by
  simp [licenceEGrantable, maiorDe, h, ok, j, s, m]

/-- The content required of a licence E request. -/
structure LicenceERequest where
  fullName : Bool
  idNumberAndValidity : Bool
  birthDate : Bool
  profession : Bool
  maritalStatus : Bool
  birthplace : Bool
  nationality : Bool
  residence : Bool
  justification : Bool

/-- Source: Lei 5/2006 [decreto] art. 16 n.º 3 (vigor 2019-08-23). A licence E request states the identification items and the justification
(unlike licence B it does not require a medical certificate or criminal record in the request itself). -/
def licenceERequestComplete (r : LicenceERequest) : Bool :=
  r.fullName && r.idNumberAndValidity && r.birthDate && r.profession && r.maritalStatus && r.birthplace && r.nationality
  && r.residence && r.justification

/-! ## Art. 21 — training courses -/

/-- Courses subject to n.º 1. -/
inductive CourseSubject | classB1 | classC | classD | armeiro | otherClass
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 21 n.º 1 e 6 (vigor 2019-08-23). The courses for classes B1, C, D and armeiro are given by the
recognised entities, or by the PSP in the districts where those entities are shown to lack capacity. -/
def mayTeachCourse (isRecognisedEntity isPsp districtLacksRecognisedCapacity : Bool) : Bool :=
  isRecognisedEntity || (isPsp && districtLacksRecognisedCapacity)

/-- Source: Lei 5/2006 [decreto] art. 21 n.º 2 (vigor 2019-08-23). The training certificate is valid five years, during which the
trainee may sit the aptitude exam (the last day is the fifth anniversary). -/
def examWithinCertificateValidity (certificateDate examDate : Date) : Bool :=
  notAfter certificateDate examDate && notAfter examDate (addYears certificateDate 5)

/-- Last day and the day after. -/
theorem certificate_five_years_boundary :
    examWithinCertificateValidity ⟨2020, 3, 1⟩ ⟨2025, 3, 1⟩ = true
    ∧ examWithinCertificateValidity ⟨2020, 3, 1⟩ ⟨2025, 3, 2⟩ = false := by decide

/-- A certificate issued on 29 February runs to 28 February five years later when that year is not leap. -/
theorem certificate_leap_day : examWithinCertificateValidity ⟨2020, 2, 29⟩ ⟨2025, 2, 28⟩ = true
    ∧ examWithinCertificateValidity ⟨2020, 2, 29⟩ ⟨2025, 3, 1⟩ = false := by decide

/-- Readings of art. 21 n.º 8. -/
inductive ExemptionReading | certificateAlways | memberWithoutCertificate
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 21 n.º 7 e 8 (vigor 2019-08-23). Owners or holders of service weapons who are exempt or
dispensed from licence take the PSP course, except members of the forces and security services, or criminal police bodies with
own instruction, whose command certifies that instruction as adequate. -/
def needsPspCourse (rd : ExemptionReading) (exemptOrDispensed memberOrPoliceWithOwnInstruction certificateIssued : Bool) : Bool :=
  exemptOrDispensed &&
    !(match rd with
      | .certificateAlways => memberOrPoliceWithOwnInstruction && certificateIssued
      | .memberWithoutCertificate => memberOrPoliceWithOwnInstruction)

/-- The readings differ exactly for a member without certificate. -/
theorem exemption_readings_differ :
    needsPspCourse .certificateAlways true true false = true ∧ needsPspCourse .memberWithoutCertificate true true false = false := by
  decide

/-! ## Art. 26 — approval certificate and provisional guide -/

/-- Source: Lei 5/2006 [decreto] art. 26 n.º 1 (vigor 2019-08-23). The approval certificate is attributed to the candidate rated
"apto" in both the theoretical and the practical test. -/
def approvalCertificateIssuable (theoryApto practicalApto : Bool) : Bool := theoryApto && practicalApto

/-- Source: Lei 5/2006 [decreto] art. 26 n.º 2 (vigor 2019-08-23). A candidate approved in the exam gets a provisional guide valid
90 days, renewable for an equal period (read: once), giving the rights of the licence holder of that class. -/
def provisionalGuideValid (issueDate : Date) (renewed : Bool) (day : Date) : Bool :=
  within issueDate day (if renewed then 180 else 90)

/-- The guide never lasts beyond 180 days, whatever the renewal. -/
theorem provisionalGuide_max_180 (issue day : Date) (r : Bool) (h : provisionalGuideValid issue r day = true) :
    day.toDays ≤ issue.toDays + 180 := by
  unfold provisionalGuideValid within at h
  cases r <;> simp at h <;> omega

/-! ## Art. 28 — renewal -/

/-- Source: Lei 5/2006 [decreto] art. 28 n.º 1 (vigor 2019-08-23). Renewal must be requested up to the end of the licence's term (the
last day included) and depends on the requirements for granting being met on the date of the request. -/
def renewalAdmissible (requestDate expiryDate : Date) (requirementsMetOnRequestDate : Bool) : Bool :=
  notAfter requestDate expiryDate && requirementsMetOnRequestDate

/-- Source: Lei 5/2006 [decreto] art. 28 n.º 2 (vigor 2019-08-23). Where an update course is due, proof of it replaces the training
course requirement. -/
def trainingRequirementAtRenewal (updateCourseDue updateCourseProved : Bool) : Bool :=
  !updateCourseDue || updateCourseProved

/-- Source: Lei 5/2006 [decreto] art. 28 n.º 3 (vigor 2019-08-23). The PSP informs the holder in the 90 days before the end of validity. -/
def renewalNoticeInWindow (expiryDate noticeDate : Date) : Bool :=
  expiryDate.toDays ≤ noticeDate.toDays + 90 && noticeDate.toDays ≤ expiryDate.toDays

/-- Source: Lei 5/2006 [decreto] art. 28 n.º 4 (vigor 2019-08-23). When several licences are renewed together, a single fee is paid:
the highest of the renewal fees (in cents). -/
def jointRenewalFee (fees : List Cents) : Cents := fees.foldl max 0

/-- The joint fee is never below the fee of any one licence being renewed. -/
theorem jointRenewalFee_ge (fees : List Cents) : ∀ f ∈ fees, f ≤ jointRenewalFee fees := by
  have key : ∀ (l : List Int) (m : Int), (∀ f ∈ l, f ≤ l.foldl max m) ∧ m ≤ l.foldl max m := by
    intro l
    induction l with
    | nil => intro m; simp
    | cons x xs ih =>
      intro m
      simp only [List.foldl_cons]
      have h := ih (max m x)
      refine ⟨?_, ?_⟩
      · intro f hf
        simp only [List.mem_cons] at hf
        rcases hf with rfl | hf
        · have := h.2; omega
        · exact h.1 f hf
      · have := h.2; omega
  intro f hf
  have h := (key fees 0).1 f hf
  exact h

/-! ## Art. 30 — authorisation to acquire -/

/-- The content of an authorisation request. -/
structure AcquisitionRequest where
  buyerIdentification : Bool
  licenceOrAlvaraNumberAndType : Bool
  weaponIdentification : Bool
  safeDeclarationAndMinors : Bool
  consentToSafetyInspection : Bool

/-- Source: Lei 5/2006 [decreto] art. 30 n.º 2 (vigor 2019-08-23). The request must contain the five items a) to e). -/
def acquisitionRequestComplete (r : AcquisitionRequest) : Bool :=
  r.buyerIdentification && r.licenceOrAlvaraNumberAndType && r.weaponIdentification && r.safeDeclarationAndMinors
  && r.consentToSafetyInspection

/-- Source: Lei 5/2006 [decreto] art. 30 n.º 1 e 4 (vigor 2019-08-23). The authorisation, valid 60 days from issue, permits acquiring
(for value or free) a weapon of the class it names. -/
def acquisitionPermitted (issueDate day : Date) (authorisedClass weaponClass : WClass) : Bool :=
  within issueDate day 60 && authorisedClass == weaponClass

/-- A weapon of another class is not covered, even within the 60 days. -/
theorem acquisition_other_class (issue day : Date) : acquisitionPermitted issue day .C .B = false := by
  simp [acquisitionPermitted]

/-! ## Art. 31 — declaration of sale or donation -/

/-- The content of the declaration of sale. -/
structure SaleDeclaration where
  partiesIdentified : Bool
  licenceOrAlvaraTypeAndNumber : Bool
  dateAndWeaponDescription : Bool
  hasManufacturingNumber : Bool
  manufacturingNumberStated : Bool

/-- Source: Lei 5/2006 [decreto] art. 31 n.º 1 (vigor 2019-08-23). The declaration identifies the parties, the licences or alvarás, the
date and the weapon, with the manufacturing number if it has one. -/
def saleDeclarationComplete (d : SaleDeclaration) : Bool :=
  d.partiesIdentified && d.licenceOrAlvaraTypeAndNumber && d.dateAndWeaponDescription
  && (!d.hasManufacturingNumber || d.manufacturingNumberStated)

/-- Source: Lei 5/2006 [decreto] art. 31 n.º 3 (vigor 2019-08-23). The seller submits the declaration and the livrete within 15 days
(counted from the declaration). -/
def declarationSubmittedInTime (declarationDate submissionDate : Date) : Bool := within declarationDate submissionDate 15

/-- Source: Lei 5/2006 [decreto] art. 31 n.º 4 (vigor 2019-08-23). Substitutes for the livrete: the declaration when the livrete was
asked for and not received; for armeiros also the PSP experts' inspection guide. -/
def livreteSubstitute (isDeclaration livreteRequestedNotReceived isExpertGuide holderIsArmeiro : Bool) : Bool :=
  (isDeclaration && livreteRequestedNotReceived) || (isExpertGuide && holderIsArmeiro)

/-- Source: Lei 5/2006 [decreto] art. 31 n.º 5 (vigor 2019-08-23). The PSP issues livretes within 30 days, extendable by an equal
period in a reasoned case (at most 60 days). -/
def livreteIssuedInTime (requestDate issueDate : Date) (reasonedExtension : Bool) : Bool :=
  within requestDate issueDate (if reasonedExtension then 60 else 30)

/-! ## Art. 37 — succession -/

/-- Source: Lei 5/2006 [decreto] art. 37 n.º 2 (vigor 2019-08-23). The weapons must be declared to the PSP within 90 days of the
death, or of their discovery by the person holding them when discovered later. -/
def inheritanceDeclarationInTime (deathDate : Date) (discoveryDate : Option Date) (declarationDate : Date) : Bool :=
  within (discoveryDate.getD deathDate) declarationDate 90

/-- Source: Lei 5/2006 [decreto] art. 37 n.º 1 (vigor 2019-08-23). Acquisition by succession of a registered weapon needs the
authorisation of the national director of the PSP. -/
def successionAcquisitionAllowed (weaponRegistered directorAuthorised : Bool) : Bool := !weaponRegistered || directorAuthorised

/-- Who has custody of an inherited weapon. -/
inductive Custody | psp | heir
  deriving DecidableEq, Repr

/-- In whose name the weapon is registered. -/
inductive InheritanceRegistration | headOfEstatePendingPartilha | heirMeetingConditions
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 37 n.º 3 e 4 (vigor 2019-08-23). Registered in the head of the estate's name pending the
partilha, the weapon must be deposited with the PSP; registered in the name of a head of estate or heir who meets the conditions,
it stays in his custody. -/
def inheritedWeaponCustody : InheritanceRegistration → Custody
  | .headOfEstatePendingPartilha => .psp
  | .heirMeetingConditions => .heir

/-- Source: Lei 5/2006 [decreto] art. 37 n.º 5 e 6 (vigor 2019-08-23). At the head of the estate's request, or when the partilha ends,
the weapon passes to the person (heir) who meets the legal conditions to hold it. -/
def weaponDeliveredToHeir (requestedOrPartilhaDone heirMeetsConditions : Bool) : Bool := requestedOrPartilhaDone && heirMeetsConditions

/-- Source: Lei 5/2006 [decreto] art. 37 n.º 7 (vigor 2019-08-23). After 10 years without claim the weapon is declared forfeited to the
State (the period is counted from `since`, which the text does not fix). -/
def weaponForfeitedToState (since today : Date) (claimed : Bool) : Bool := !claimed && addYears since 10 ≤ today

/-- Within the ten years forfeiture is impossible; on the tenth anniversary it becomes possible. -/
theorem forfeiture_ten_years :
    weaponForfeitedToState ⟨2015, 5, 1⟩ ⟨2025, 4, 30⟩ false = false ∧ weaponForfeitedToState ⟨2015, 5, 1⟩ ⟨2025, 5, 1⟩ false = true := by
  decide

/-! ## Art. 38 — loan and trust -/

/-- Facts of a loan of firearms. -/
structure LoanFacts where
  weaponClass : WClass
  isReplica : Bool
  borrowerMayLegallyHold : Bool
  forHuntingTrainingOrSportShooting : Bool
  atOwnersReachAtDesignatedPlace : Bool
  forHistoricalReenactment : Bool

/-- Source: Lei 5/2006 [decreto] art. 38 n.º 1 e 2 (vigor 2019-09-22). Weapons of classes B, C and D may be lent to a person who may
legally hold them for hunting, hunting training or sport shooting, within the owner's reach and at a place meant for it; replicas
for historical re-enactments to a person who may hold them. -/
def loanPermitted (f : LoanFacts) : Bool :=
  f.borrowerMayLegallyHold &&
    ((!f.isReplica && f.weaponClass ∈ [.B, .C, .D] && f.forHuntingTrainingOrSportShooting && f.atOwnersReachAtDesignatedPlace)
     || (f.isReplica && f.forHistoricalReenactment))

/-- Source: Lei 5/2006 [decreto] art. 38 n.º 3 (vigor 2019-09-22). The PSP authorises a firearm loan within 48 hours, on an electronic
request showing the borrower holds a valid class C or D licence title from the country of origin or residence, a hunting licence
valid in Portugal and civil liability insurance (read cumulatively). -/
def loanAuthorisationDocumentsOk (validCorDTitle huntingLicenceValidInPortugal insurance : Bool) : Bool :=
  validCorDTitle && huntingLicenceValidInPortugal && insurance

/-- Source: Lei 5/2006 [decreto] art. 38 n.º 3 (vigor 2019-09-22). The authorisation is issued within 48 hours (of the request). -/
def loanAuthorisationInTime (hoursSinceRequest : Nat) : Bool := hoursSinceRequest ≤ 48

/-- Source: Lei 5/2006 [decreto] art. 38 n.º 4 (vigor 2019-09-22). A loan may not exceed one year, except to a museum. -/
def loanDurationOk (start end_ : Date) (toMuseum : Bool) : Bool := toMuseum || notAfter end_ (addYears start 1)

/-- Source: Lei 5/2006 [decreto] art. 38 n.º 5 (vigor 2019-09-22). A lawful loan exempts the owner from civil liability for the damage
the weapon causes. -/
def ownerExemptFromCivilLiability (loanLawful : Bool) : Bool := loanLawful

/-- A loan of exactly one year is allowed, one day more is not, unless to a museum. -/
theorem loan_one_year_boundary :
    loanDurationOk ⟨2024, 6, 1⟩ ⟨2025, 6, 1⟩ false = true ∧ loanDurationOk ⟨2024, 6, 1⟩ ⟨2025, 6, 2⟩ false = false
    ∧ loanDurationOk ⟨2024, 6, 1⟩ ⟨2030, 1, 1⟩ true = true := by decide

/-- Facts of a cession "a título de confiança". -/
structure TrustFacts where
  weaponClass : WClass
  isReplica : Bool
  usedForHuntingTrainingSportOrArmeiroTest : Bool
  betweenHoldersOfCDOrSportLicence : Bool
  onlyBecauseOfMalfunction : Bool
  ownerPresent : Bool
  betweenArmeiroAndHolder : Bool
  atPspLicensedPlace : Bool

/-- Source: Lei 5/2006 [decreto] art. 38 n.º 7 e 8 (vigor 2019-09-22). Trust cession of weapons of classes B, B1, C, D or replicas for
hunting, training, recognised competition or armeiro test: either momentary, between holders of class C or D or sport licence, only
because of malfunction and with the owner present; or between armeiro and holders for test at a PSP-licensed place. -/
def trustCessionPermitted (f : TrustFacts) : Bool :=
  (f.isReplica || f.weaponClass ∈ [.B, .B1, .C, .D]) && f.usedForHuntingTrainingSportOrArmeiroTest
  && ((f.betweenHoldersOfCDOrSportLicence && f.onlyBecauseOfMalfunction && f.ownerPresent)
      || (f.betweenArmeiroAndHolder && f.atPspLicensedPlace))

/-- A class E weapon can never be ceded on trust. -/
theorem trust_never_classE (f : TrustFacts) (h : f.weaponClass = .E) (hr : f.isReplica = false) : trustCessionPermitted f = false := by
  simp [trustCessionPermitted, h, hr]

/-! ## Art. 39 and art. 56 — firing places -/

/-- Places where a weapon may be fired. -/
inductive Place
  | authorisedRange | hunting | gameManagement | huntingTraining | sportCompetition
  | privateRusticRecreational | otherPlacePermittedByLaw | elsewhere
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 39 n.º 2 d) (vigor 2011-05-02). Holders must fire only at ranges, in hunting acts, game
management, hunting training, sport competitions and recreational practice on private rustic property under safe conditions. -/
def firingAllowedHolderDuty (p : Place) (rusticSafe : Bool) : Bool :=
  match p with
  | .authorisedRange | .hunting | .gameManagement | .huntingTraining | .sportCompetition => true
  | .privateRusticRecreational => rusticSafe
  | _ => false

/-- Source: Lei 5/2006 [decreto] art. 56 n.º 1 e 3 (vigor 2011-05-02). Firearms may be fired only in authorised ranges, hunting and
the like, sport competitions, recreational practice on private rustic property under the conditions fixed by the PSP director, and
in the other places permitted by law. -/
def firingAllowedArt56 (p : Place) (rusticSafe : Bool) : Bool :=
  match p with
  | .otherPlacePermittedByLaw => true
  | _ => firingAllowedHolderDuty p rusticSafe

/-- The holder's duty in art. 39 n.º 2 d) omits "os demais locais permitidos por lei" of art. 56 n.º 1: read literally, firing in such
a place is lawful under art. 56 and a breach of the duty in art. 39. -/
theorem art39d_narrower_than_art56 :
    firingAllowedArt56 .otherPlacePermittedByLaw true = true ∧ firingAllowedHolderDuty .otherPlacePermittedByLaw true = false
    ∧ ∀ p r, p ≠ .otherPlacePermittedByLaw → firingAllowedArt56 p r = firingAllowedHolderDuty p r := by
  refine ⟨rfl, rfl, ?_⟩
  intro p r h
  cases p <;> simp_all [firingAllowedArt56]

/-- Source: Lei 5/2006 [decreto] art. 39 n.º 2 j) (vigor 2011-05-02). A change of domicile must be declared to the licensing entity
within 30 days (of the change). -/
def domicileChangeDeclaredInTime (changeDate declarationDate : Date) : Bool := within changeDate declarationDate 30

/-- Source: Lei 5/2006 [decreto] art. 39 n.º 2 i) (vigor 2011-05-02). Where the law requires liability insurance, it must be kept valid. -/
def insuranceDutyMet (insuranceRequired insuranceValid : Bool) : Bool := !insuranceRequired || insuranceValid

/-- Source: Lei 5/2006 [decreto] art. 56 n.º 4 (vigor 2011-05-02). Any event with recreational firearm replicas needs notice to the PSP and
the local police at least 10 days beforehand. -/
def replicaEventNoticeInTime (noticeDate eventDate : Date) : Bool := noticeDate.toDays + 10 ≤ eventDate.toDays

/-! ## Art. 46 — checks -/

/-- Kind of suspicion. -/
inductive Suspicion | alcohol | drugsOrOther
  deriving DecidableEq, Repr

/-- Kind of examination. -/
inductive ExamKind | breathDevice | bloodOrMedicalAtNearestFacility
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 46 n.º 1 e 4 (vigor 2011-05-02). Alcohol is tested in expired air with an approved device; for
drugs or other substances the exam is by blood analysis or other medical exam at the nearest suitable health facility. -/
def examFor : Suspicion → ExamKind
  | .alcohol => .breathDevice
  | .drugsOrOther => .bloodOrMedicalAtNearestFacility

/-- Source: Lei 5/2006 [decreto] art. 46 n.º 2 e 3 (vigor 2011-05-02). After a positive breath test the person is notified in writing
and may ask at once for a blood counter-analysis; the person pays its cost if its result is positive. -/
def counterTestCostBorneByExamined (counterTestPositive : Bool) : Bool := counterTestPositive

/-- Source: Lei 5/2006 [decreto] art. 46 n.º 5 (vigor 2011-05-02). The blood sample must be taken within two hours (counted from the
breath test or the stop). -/
def bloodCollectedInTime (minutesElapsed : Nat) : Bool := minutesElapsed ≤ 120

/-! ## Art. 48 — armeiro alvarás -/

/-- The five types of alvará. -/
inductive Alvara | t1 | t2 | t3 | t4 | t5
  deriving DecidableEq, Repr

/-- Activities mentioned in n.º 1. -/
inductive Activity
  | manufacture | assembly | repair | deactivation | tradeBuySell | custody | importation | transfer | holding
  | temporaryCession | blankAmmunitionForScenic | auctionOfCollectionWeapons
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 48 n.º 1 (vigor 2019-08-23). The activities allowed by each type of alvará. -/
def alvaraActivities : Alvara → Activity → Bool
  | .t1, a => a ∈ [.manufacture, .assembly, .repair, .deactivation]
  | .t2, a => a ∈ [.tradeBuySell, .custody, .deactivation, .repair]
  | .t3, a => a ∈ [.tradeBuySell, .repair]
  | .t4, a => a ∈ [.importation, .transfer, .holding, .temporaryCession, .blankAmmunitionForScenic]
  | .t5, a => a ∈ [.tradeBuySell, .auctionOfCollectionWeapons]

/-- Source: Lei 5/2006 [decreto] art. 48 n.º 1 b) c) d) (vigor 2019-08-23). Classes covered by types 2 (B, B1, C, D, E, F, G), 3 (E, F, G)
and 4 (all); types 1 and 5 are not limited by class in the text (`none`). -/
def alvaraClasses : Alvara → Option (List WClass)
  | .t2 => some [.B, .B1, .C, .D, .E, .F, .G]
  | .t3 => some [.E, .F, .G]
  | .t4 => some WClass.all
  | _ => none

/-- Type 3 covers fewer classes than type 2, and class A is covered only by type 4. -/
theorem type3_inside_type2_and_classA_only_type4 :
    (∀ c, c ∈ [WClass.E, .F, .G] → c ∈ [WClass.B, .B1, .C, .D, .E, .F, .G])
    ∧ (WClass.A ∈ (alvaraClasses .t4).getD []) ∧ (WClass.A ∉ (alvaraClasses .t2).getD []) ∧ (WClass.A ∉ (alvaraClasses .t3).getD []) := by
  decide

/-- Only type 4 may import, transfer or hold temporarily; type 2 and 3 cannot import. -/
theorem type2_cannot_import : alvaraActivities .t2 .importation = false ∧ alvaraActivities .t3 .importation = false
    ∧ alvaraActivities .t4 .importation = true := by decide

/-- A natural person's personal requirements (n.º 2 a), b), c), e)). -/
structure PersonFacts where
  ageYears : Nat
  fullCivilRights : Bool
  suitable : Bool
  medicalCertificate : Bool

/-- Requirements a), b), c), e) of n.º 2 for one person. -/
def personMeetsABCE (rd : AgeReading) (p : PersonFacts) : Bool :=
  maiorDe rd 18 p.ageYears && p.fullCivilRights && p.suitable && p.medicalCertificate

/-- Facts of an alvará application. -/
structure AlvaraApplication where
  isLegalPerson : Bool
  applicant : PersonFacts
  applicantCourseApproved : Bool
  /-- the sócios and gerentes (or five largest shareholders or administrators, as the case may be) of a legal person -/
  controllers : List PersonFacts
  technicalResponsible : Option PersonFacts
  technicalResponsibleCourseApproved : Bool
  premisesLicensedAndSecure : Bool
  noDebtCertificate : Bool

/-- Source: Lei 5/2006 [decreto] art. 48 n.º 2 e 3 (vigor 2019-08-23). The seven cumulative requirements; for a legal person a), b), c), e)
hold for every controller, and the course d) is satisfied by a technical responsible meeting a) to e). -/
def alvaraRequirementsMet (rd : AgeReading) (a : AlvaraApplication) : Bool :=
  (if a.isLegalPerson then
      a.controllers.all (personMeetsABCE rd)
      && (match a.technicalResponsible with
          | some t => personMeetsABCE rd t && a.technicalResponsibleCourseApproved
          | none => false)
    else personMeetsABCE rd a.applicant && a.applicantCourseApproved)
  && a.premisesLicensedAndSecure && a.noDebtCertificate

/-- Source: Lei 5/2006 [decreto] art. 48 n.º 5 (vigor 2019-08-23). Renewal requires the conditions for granting, except the course
certificate of n.º 2 d). -/
def alvaraRenewable (rd : AgeReading) (a : AlvaraApplication) : Bool :=
  alvaraRequirementsMet rd { a with applicantCourseApproved := true, technicalResponsibleCourseApproved := true }

/-- Source: Lei 5/2006 [decreto] art. 48 n.º 5 (vigor 2019-08-23). The alvará is granted for 10 years (last day: the tenth anniversary). -/
def alvaraLastDay (issueDate : Date) : Date := addYears issueDate 10

/-- A renewal does not need the course the first grant needed. -/
theorem renewal_drops_course (rd : AgeReading) (a : AlvaraApplication)
    (h : alvaraRequirementsMet rd { a with applicantCourseApproved := true, technicalResponsibleCourseApproved := true } = true) :
    alvaraRenewable rd a = true := h

/-- Source: Lei 5/2006 [decreto] art. 48 n.º 9 (vigor 2019-08-23). Members of the forces and security services on active duty may not
act as armeiros. -/
def mayActAsArmeiro (activeMemberOfForcesOrSecurity : Bool) : Bool := !activeMemberOfForcesOrSecurity

/-- Source: Lei 5/2006 [decreto] art. 48 n.º 11 (vigor 2019-08-23). Acting at fairs or exhibitions needs the prior authorisation of the
national director. -/
def mayActAtFairOrExhibition (directorAuthorisedBefore : Bool) : Bool := directorAuthorisedBefore

/-- Source: Lei 5/2006 [decreto] art. 48 n.º 14 (vigor 2019-08-23). Custody of weapons of classes B to G by a type 2 armeiro must be
accompanied by the livrete (when applicable) and the owner's statement of reasons. -/
def custodyDocumentsOk (livreteApplicable livretePresent ownerStatementPresent : Bool) : Bool :=
  (!livreteApplicable || livretePresent) && ownerStatementPresent

/-- Source: Lei 5/2006 [decreto] art. 48 n.º 15 (vigor 2019-08-23). The technical responsibles of armeiro establishments, except
type 3, may ask the national director for a class B1 licence for personal defence. -/
def technicalResponsibleMayRequestB1 (t : Alvara) (isTechnicalResponsible : Bool) : Bool := isTechnicalResponsible && t != .t3

/-! ## Art. 50 — revocation of the alvará -/

/-- Grounds of n.º 1. -/
structure RevocationGrounds where
  breachOfLegalRules : Bool
  changedPremises : Bool
  securityOrPublicOrder : Bool

/-- Source: Lei 5/2006 [decreto] art. 50 n.º 1 e 2 (vigor 1900-01-01). The national director may revoke the alvará on any of three
grounds, but only after an inquiry. -/
def mayRevokeAlvara (g : RevocationGrounds) (inquiryCompleted : Bool) : Bool :=
  (g.breachOfLegalRules || g.changedPremises || g.securityOrPublicOrder) && inquiryCompleted

/-- Source: Lei 5/2006 [decreto] art. 50 n.º 3 (vigor 1900-01-01). The armeiro must close within 48 hours of notification; if not,
he commits the crime of qualified disobedience. -/
def commitsQualifiedDisobedience (closedWithin48Hours : Bool) : Bool := !closedWithin48Hours

/-! ## Art. 51 — armeiros' records -/

/-- The records of n.º 2. -/
inductive RecordKind
  | importExportTransferWeapons | importExportTransferAmmunition | purchaseWeapons | saleOrCessionWeapons | tradeAmmunition
  | manufactureAssembly | repair | stock | custody | deactivation
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 51 n.º 2 e 5 (vigor 2019-08-23). The armeiro must record every act listed; in a warehouse only
the stock record is required. -/
def recordRequired (atWarehouse : Bool) (k : RecordKind) : Bool := !atWarehouse || k == .stock

/-- Source: Lei 5/2006 [decreto] art. 51 n.º 2 (vigor 2019-08-23). Records are made daily (read: on the day of the act). -/
def recordedOnTime (actDate recordDate : Date) : Bool := actDate == recordDate

/-- Source: Lei 5/2006 [decreto] art. 51 n.º 7 (vigor 2019-08-23). Records are kept for 20 years (last day: the twentieth anniversary). -/
def recordKeptUntil (recordDate : Date) : Date := addYears recordDate 20

/-- The content of each entry. -/
structure RecordEntry where
  maker : Bool
  number : Bool
  model : Bool
  calibre : Bool
  dateAndCounterparty : Bool
  licenceOrAlvara : Bool
  purchaseAuthorisationRequired : Bool
  purchaseAuthorisationNumber : Bool

/-- Source: Lei 5/2006 [decreto] art. 51 n.º 3 (vigor 2019-08-23). Each entry gives, by class, the maker, number, model, calibre, date and
counterparty, licence or alvará and, when required, the purchase authorisation number. -/
def recordEntryComplete (e : RecordEntry) : Bool :=
  e.maker && e.number && e.model && e.calibre && e.dateAndCounterparty && e.licenceOrAlvara
  && (!e.purchaseAuthorisationRequired || e.purchaseAuthorisationNumber)

/-- Source: Lei 5/2006 [decreto] art. 51 n.º 8 (vigor 2019-08-23). On ceasing activity the armeiro hands the records to the PSP. -/
def recordsHandedOnCessation (ceased handedToPsp : Bool) : Bool := !ceased || handedToPsp

/-- In a warehouse only stock is recorded: no other kind of record is required there. -/
theorem warehouse_only_stock (k : RecordKind) : recordRequired true k = true ↔ k = .stock := by
  cases k <;> simp [recordRequired]

/-! ## Arts. 60 and 61 — export and import authorisation -/

/-- Who applies. -/
inductive Applicant
  | armeiroAlvara | licenceB | licenceOther (l : Lic) | exemptFromLicence | sportOrCollectorLicence
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 60 n.º 3 (vigor 2019-08-23). Export authorisation may be granted to: the armeiro, according to his
activity; the licence B holder, for class B firearms; holders of licence B1, C, D, E or F, or exempt persons, for the classes their
licence permits; sport or collector licence holders for what their licence covers. -/
def exportApplicantEligible (a : Applicant) (activityCovers : Bool) (weaponClass : WClass) (classPermittedByHolding : Bool) : Bool :=
  match a with
  | .armeiroAlvara => activityCovers
  | .licenceB => weaponClass == .B
  | .licenceOther l => (l ∈ [Lic.B1, .C, .D, .E, .F]) && classPermittedByHolding
  | .exemptFromLicence => classPermittedByHolding
  | .sportOrCollectorLicence => classPermittedByHolding

/-- Source: Lei 5/2006 [decreto] art. 61 n.º 2 (vigor 2019-08-23). The same list of eligible applicants for import authorisation. -/
def importApplicantEligible (a : Applicant) (activityCovers : Bool) (weaponClass : WClass) (classPermittedByHolding : Bool) : Bool :=
  match a with
  | .armeiroAlvara => activityCovers
  | .licenceB => weaponClass == .B
  | .licenceOther l => (l ∈ [Lic.B1, .C, .D, .E, .F]) && classPermittedByHolding
  | .exemptFromLicence => classPermittedByHolding
  | .sportOrCollectorLicence => classPermittedByHolding

/-- Export and import authorisations have the same eligible applicants. -/
theorem export_import_same_applicants (a : Applicant) (x : Bool) (c : WClass) (p : Bool) :
    exportApplicantEligible a x c p = importApplicantEligible a x c p := rfl

/-- A licence B holder, whose licence covers classes B to F, can apply only for class B weapons. -/
theorem licenceB_exports_only_classB (c : WClass) (x p : Bool) (h : c ≠ .B) :
    exportApplicantEligible .licenceB x c p = false ∧ art12 .B .C = true := by
  refine ⟨?_, by decide⟩
  simp [exportApplicantEligible]
  intro hc; exact h hc

/-- Items subject to export authorisation. -/
structure ExportItem where
  controlledItem : Bool
  isBreechBreechBlockOrFrame : Bool

/-- Source: Lei 5/2006 [decreto] art. 60 n.º 1 e 7 (vigor 2019-08-23). Export of conditionally acquirable weapons, essential
components, ammunition, primers and cases needs prior authorisation of the national director, except breeches, breech blocks and
frames exported by armeiros of type 1 or 2. -/
def exportNeedsAuthorisation (i : ExportItem) (exporter : Option Alvara) : Bool :=
  i.controlledItem && !(i.isBreechBreechBlockOrFrame && (exporter == some .t1 || exporter == some .t2))

/-- Source: Lei 5/2006 [decreto] art. 61 n.º 1 e 7 (vigor 2019-08-23). Import of the same items (and folding grips and stocks of long
firearms) needs prior authorisation, except breeches, breech blocks and frames imported by armeiros of type 1. -/
def importNeedsAuthorisation (controlledItem breechItem : Bool) (importer : Option Alvara) : Bool :=
  controlledItem && !(breechItem && importer == some .t1)

/-- A type 2 armeiro is exempt from export authorisation for breeches but not from import authorisation. -/
theorem breech_exemption_asymmetry :
    exportNeedsAuthorisation ⟨true, true⟩ (some .t2) = false ∧ importNeedsAuthorisation true true (some .t2) = true := by decide

/-- Modalities of n.º 2. -/
inductive Modality | single | multiple | global
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 60 n.º 2 (vigor 2019-08-23). Single: one shipment to one identified final consignee; multiple:
several shipments to one; global: several shipments to several consignees in one or more third countries. -/
def modalityFits (m : Modality) (shipments consignees : Nat) : Bool :=
  match m with
  | .single => shipments == 1 && consignees == 1
  | .multiple => 2 ≤ shipments && consignees == 1
  | .global => 2 ≤ shipments && 2 ≤ consignees

/-- Source: Lei 5/2006 [decreto] art. 60 n.º 4 (vigor 2019-08-23). The binding reply of the other Member State is due within 10 working days. -/
def memberStateReplyInTime (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 10

/-- Facts for the grant of an export authorisation. -/
structure ExportGrantFacts where
  thirdCountryAuthorisedImport : Bool
  transitCountries : Nat
  allTransitNotifiedNoObjection : Bool
  transitObjectionDeemedAbsent : Bool
  noTransshipmentSeaOrAir : Bool
  foreignMinistryOpinionFavourable : Bool

/-- Source: Lei 5/2006 [decreto] art. 60-A n.º 1, 2, 7 e 8 (vigor 2019-08-23). Before the grant the PSP checks that the third country
authorised the import and that transit countries notified no objection (or, if the PSP so decides, did not object within
20 working days of the request, or there is no transshipment by sea or air), and obtains the binding opinion of the Foreign Ministry. -/
def exportGrantable (f : ExportGrantFacts) : Bool :=
  f.thirdCountryAuthorisedImport
  && (f.transitCountries == 0 || f.allTransitNotifiedNoObjection || f.transitObjectionDeemedAbsent || f.noTransshipmentSeaOrAir)
  && f.foreignMinistryOpinionFavourable

/-- Source: Lei 5/2006 [decreto] art. 60-A n.º 2 (vigor 2019-08-23). Silence is deemed no objection after 20 working days from the
written request, if the PSP so decided. -/
def transitSilenceDeemedNoObjection (pspDecided : Bool) (workingDaysSinceRequest : Nat) : Bool :=
  pspDecided && 20 < workingDaysSinceRequest

/-- Source: Lei 5/2006 [decreto] art. 60-A n.º 3 (vigor 2019-08-23). The PSP decides within 60 working days of complete information,
extendable to 90 in exceptional and justified cases. -/
def exportDecisionInTime (workingDays : Nat) (exceptionalJustified : Bool) : Bool :=
  workingDays ≤ (if exceptionalJustified then 90 else 60)

/-- Source: Lei 5/2006 [decreto] art. 60-A n.º 4 (vigor 2019-08-23). The export authorisation lasts no longer than the import
authorisation, or, if that states none, nine months, except in exceptional justified circumstances. -/
def exportValidityOk (issue lastDay : Date) (importAuthorisationLastDay : Option Date) (exceptionalJustified : Bool) : Bool :=
  exceptionalJustified ||
    (match importAuthorisationLastDay with
     | some d => notAfter lastDay d
     | none => notAfter lastDay (addMonths issue 9))

/-- Source: Lei 5/2006 [decreto] art. 60-A n.º 8 (vigor 2019-08-23). The binding opinion reaches the PSP within 30 days of the request. -/
def opinionInTime (requestDate opinionDate : Date) : Bool := within requestDate opinionDate 30

/-- With no import-authorisation date the default ends nine months after issue: from 31 May 2024 the last day is 28 February 2025
(the day is cut to the month's length). -/
theorem nine_month_default :
    exportValidityOk ⟨2024, 5, 31⟩ ⟨2025, 2, 28⟩ none false = true ∧ exportValidityOk ⟨2024, 5, 31⟩ ⟨2025, 3, 1⟩ none false = false := by
  decide

/-- Source: Lei 5/2006 [decreto] art. 60-B n.º 3 (vigor 2019-08-23). The PSP may refuse the export if the applicant's record shows an
offence listed in the European arrest warrant framework decision, or any offence whose maximum penalty is at least four years. -/
def mayRefuseOnCriminalRecord (listedOffence : Bool) (maxPenaltyMonths : Nat) : Bool := listedOffence || 48 ≤ maxPenaltyMonths

/-- Source: Lei 5/2006 [decreto] art. 60-B n.º 6 e 7 (vigor 2019-08-23). The PSP may suspend the export process for at most 10 days if it
suspects that relevant information was ignored or circumstances changed substantially, 30 days in exceptional justified cases. -/
def exportSuspensionAllowed (suspectsIgnoredInformation suspectsChangedCircumstances : Bool) (days : Nat) (exceptionalJustified : Bool) : Bool :=
  (suspectsIgnoredInformation || suspectsChangedCircumstances) && days ≤ (if exceptionalJustified then 30 else 10)

/-- Source: Lei 5/2006 [decreto] art. 60-C (vigor 2019-08-23). The PSP keeps the tracing information for at least 20 years (counted
from `start`, which the text does not fix). -/
def retentionSatisfied (start deletionDate : Date) : Bool := addYears start 20 ≤ deletionDate

/-- Source: Lei 5/2006 [decreto] art. 60-D n.º 1 (vigor 2019-08-23). The annual report on exports, imports and transfers is published
by 30 September of the year. -/
def annualReportInTime (year : Nat) (publicationDate : Date) : Bool := publicationDate.y == year && notAfter publicationDate ⟨year, 9, 30⟩

/-- Source: Lei 5/2006 [decreto] art. 61 n.º 4 (vigor 2019-08-23). The import authorisation is valid one year from issue. -/
def importAuthorisationValid (issue day : Date) : Bool := notAfter day (addYears issue 1) && notAfter issue day

/-- Source: Lei 5/2006 [decreto] art. 61 n.º 4 (vigor 2019-08-23). Number of weapons an import authorisation may cover (`none`:
unlimited): one for the applicants of alíneas b) and c) of n.º 2 (licence B, licence B1 to F, exempt), unlimited otherwise. -/
def importAuthorisationMaxWeapons : Applicant → Option Nat
  | .licenceB | .licenceOther _ | .exemptFromLicence => some 1
  | .armeiroAlvara | .sportOrCollectorLicence => none

/-- Source: Lei 5/2006 [decreto] art. 61 n.º 5 (vigor 2019-08-23). Only homologated weapons may be admitted into the national territory. -/
def admittedToNationalTerritory (homologated : Bool) : Bool := homologated

/-- Source: Lei 5/2006 [decreto] art. 61 n.º 3 (vigor 2019-08-23). The application must give the applicant's alvará or licence number,
a description of the items (origin, features with unique marking, makers and sellers, quantities) and whether they underwent the
conformity check. -/
def importRequestComplete (licenceNumber description uniqueMarking makersAndSellers quantities conformityIndication : Bool) : Bool :=
  licenceNumber && description && uniqueMarking && makersAndSellers && quantities && conformityIndication

/-- Source: Lei 5/2006 [decreto] art. 61 n.º 8 e 9 (vigor 2019-08-23). Weapons of classes B to G and their ammunition owned by nationals
back from third countries after more than a year away, or by foreigners from those countries settling here, may be imported if
authorised before arrival; they stay in PSP custody until a licence issues. Class A is not covered. -/
def returneeImportAuthorisable (returningNationalOrSettlingForeigner : Bool) (absenceStart absenceEnd : Date) (weaponClass : WClass)
    (authorisedBeforeArrival : Bool) : Bool :=
  returningNationalOrSettlingForeigner && addYears absenceStart 1 < absenceEnd && weaponClass != .A && authorisedBeforeArrival

/-- Absence of exactly one year is not enough ("superior a um ano"). -/
theorem returnee_more_than_one_year :
    returneeImportAuthorisable true ⟨2020, 1, 1⟩ ⟨2021, 1, 1⟩ .B true = false
    ∧ returneeImportAuthorisable true ⟨2020, 1, 1⟩ ⟨2021, 1, 2⟩ .B true = true := by decide

/-! ## Art. 62 — temporary import and export -/

/-- Source: Lei 5/2006 [decreto] art. 62 n.º 5 (vigor 2019-08-23). The temporary authorisation allows re-export or re-import up to 24
months after its issue. -/
def temporaryReturnInTime (issue returnDate : Date) : Bool := notAfter returnDate (addMonths issue 24)

/-- Purpose of the traveller's trip. -/
inductive Traveller | hunter | sportShooter
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 62 n.º 6 (vigor 2019-08-23). A hunter or sport shooter may carry weapons, marked essential
components and at most 800 (hunters) or 1 200 (sport shooters) cartridges as personal effects out of or into the Union, on showing
the reason for the trip with a European firearms card and an invitation or other proof. -/
def personalCarryAllowed (t : Traveller) (cartridges : Nat) (justifiedTrip cardPresented invitationOrProof : Bool) : Bool :=
  justifiedTrip && cardPresented && invitationOrProof && cartridges ≤ (match t with | .hunter => 800 | .sportShooter => 1200)

/-- Source: Lei 5/2006 [decreto] art. 62 n.º 1 (vigor 2019-08-23). The director may grant prior authorisation for temporary import or
export of conditionally acquirable weapons for hunting, competitions and re-enactments, for fairs and exhibitions without sale,
and for alteration or repair (the breech, breech block and frame excluded from this last case). -/
def temporaryAuthorisationCase (purposeHuntingCompetitionReenactment purposeFairOrExhibitionNoSale purposeRepair : Bool)
    (isBreechOrFrameOnly : Bool) : Bool :=
  purposeHuntingCompetitionReenactment || purposeFairOrExhibitionNoSale || (purposeRepair && !isBreechOrFrameOnly)

/-- Source: Lei 5/2006 [decreto] art. 62 n.º 8 e 9 (vigor 2019-08-23). For 10 days from the issue of the authorisation (30 in exceptional
justified cases) the PSP may suspend the export process, on suspicion of irregularity under the cited provisions of the preceding article. -/
def temporarySuspensionAllowed (issue day : Date) (exceptionalJustified suspicionUnderCitedProvisions : Bool) : Bool :=
  suspicionUnderCitedProvisions && within issue day (if exceptionalJustified then 30 else 10)

/-- Which paragraphs of art. 60-B state a ground of suspicion for suspending the export: only n.º 6 (a: information not taken into
account; b: substantial change of circumstances). -/
def art60B_statesSuspicionGround (n : Nat) : Bool := n == 6

/-- FINDING (reading: literal cross-reference). Art. 62 n.º 8 refers to "n.os 7 e 8 do artigo 60.º-B" for the suspicion that justifies
the 10-day suspension, but neither paragraph states a ground (n.º 7 extends the period, n.º 8 says what the PSP may do during it);
the ground is in n.º 6. So no suspicion can be "under" the cited paragraphs, and the power in art. 62 n.º 8 is empty as written. -/
theorem art62_8_cites_no_ground :
    art60B_statesSuspicionGround 7 = false ∧ art60B_statesSuspicionGround 8 = false ∧ art60B_statesSuspicionGround 6 = true := by
  decide

end Law.Acts.Lei_5_2006.P001
