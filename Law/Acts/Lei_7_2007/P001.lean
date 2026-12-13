import Law.Common
import Law.Coimas.Frames

/-!
# Lei 7/2007 (Cartão de Cidadão), batch 001: holders, fingerprints, digital certificates, application and renewal,
# cancellation, data processing, coimas and their distribution, nationality doubts, provisional cards

## Articles formalized (source: `Lei 7/2007 [corpo]`, consolidated text in `data/dre.sqlite3`)
Art. 3 (n.ºs 1-2), 14 (n.ºs 1-7), 18 (n.ºs 1-5), 24 (n.ºs 1-5), 26, 33, 36 (n.ºs 3, 6), 43 (n.ºs 1-4), 44, 48, 61, 61-A.

## Modelling choices and readings
* Periods counted in days are plain `Nat` day numbers (calendar days; the text says only "dias"); ages are completed years.
* Art. 3: "a partir dos 20 dias após o registo do nascimento" is read as: obligatory once 20 days have elapsed
  (`days ≥ 20`). The optional regime of n.º 2 is for Brazilian citizens with the equality status who are not also
  Portuguese nationals (a national falls under n.º 1).
* Art. 14 n.º 7: "idades compreendida entre os seis e os 12 anos" is read as ages 6 to 12 inclusive; above 12 the article is
  silent and collection is treated as ordinary. Art. 24 n.º 2 uses "ainda não completou 12 anos" (age < 12).
* Art. 14 n.º 4-5: reading of the fingerprints is allowed with the holder's will, or when a judicial authority or police
  entity, within its competences, requires proof of identity through that function.
* Art. 18 n.º 4: the activation channels (a) at delivery, by the holder or the person who represents him, or (b) by facial
  biometric comparison) are an either-or; for the qualified signature certificate n.º 3 applies in addition (age >= 16, no
  accompaniment measure), so a representative cannot activate it for a child under 16 (reading: n.º 3 is the special rule).
* Art. 24 n.º 1-3: a holder aged 12 or more who does not need representation applies in person; a holder who needs
  representation (under 12, or maior acompanhado needing representation for the act) is represented, with the holder present, and the
  representative shows documents unless the sentence is registered.
* Art. 26 n.º 2: "dentro dos últimos seis meses do respectivo prazo de validade" is the closed window
  [validity end minus six months, validity end]; the "deve" is modelled as a condition of admissibility when expiry is the only
  ground (strict reading, `renewal_expired_only_closed`). If another ground of n.º 1 also holds, the request is admissible whenever.
* Art. 33 n.º 3: the identity-doubt rule states only what is permitted when there is doubt; without doubt only the
  immediate grant is recorded as permitted by this rule.
* Art. 36 n.º 3: the rule only bars operations other than alínea c); for c) it says nothing (`notBarredByN3`).
  Art. 36 n.º 6: "logo após a entrega" is read as the delivery day, and the 90 days run from issue; the deadline is
  the earlier of the two (`destructionDeadline_le_*`).
* Art. 43: the frames are stated without distinguishing natural and legal persons or negligence; they are encoded as written
  (one frame per offence), and checked against the RGCO default maxima (`Law.Coimas.rgcoMaxNat`).
  n.º 5 (reference to Lei 67/98) is left out.
* Art. 44 n.º 2: "especialmente atenuado" does not say by how much; the attenuated minimum is a parameter that must not
  exceed the ordinary minimum (`attenuation_enlarges`).  A halving reading (as RGCO art. 18 n.º 3 for both limits) is `halvedMin`.
* Art. 48: percentages are milli-percent `Rate`s; amounts stay exact (no rounding rule in the text).
* Art. 61-A n.º 6: missing information on a non-mandatory element gets the letter "x", except filiação (alínea c), for which
  the article prescribes nothing (`Entry.notRegulated`).

## Findings
None. (Art. 26 n.º 1 a) / n.º 2 read strictly would make an already expired card impossible to renew on the ground of expiry;
`renewal_expired_only_closed` records this, but n.º 2 says "deve", so it is a reading and not reported as a finding.)

## Left out
Art. 3 n.º 2 recitals, art. 14 n.º 1-3 beyond the mention rule, art. 18 n.º 6-8 (revocability, EU regulation, portaria),
art. 24 n.º 6 (revoked), art. 26 n.º 1 grounds only as a disjunction, art. 33 n.º 2 (channels),
art. 36 n.º 1-2, 4-5 (lists of operations and data), art. 43 n.º 5, art. 61-A n.º 4, 8-9.
-/

namespace Law.Acts.Lei_7_2007.P001

open Law

/-! ## Art. 3 -/
namespace Art3

inductive Regime | obligatory | optional | notRegulated
  deriving DecidableEq, Repr

/-- Source: Lei 7/2007 [corpo] art. 3 n.º 1 (vigor 2017-10-01). Obtaining the citizen card is obligatory for Portuguese nationals from 20 days after birth registration. -/
def obligatory (national : Bool) (daysSinceBirthRegistration : Nat) : Bool :=
  national && decide (20 ≤ daysSinceBirthRegistration)

/-- Source: Lei 7/2007 [corpo] art. 3 n.º 2 (vigor 2017-10-01). Obtaining the card is optional for Brazilian citizens granted the general equality status (Tratado de Porto Seguro) who are not Portuguese nationals. -/
def optional (national brazilianWithEqualityStatus : Bool) : Bool :=
  !national && brazilianWithEqualityStatus

/-- Source: Lei 7/2007 [corpo] art. 3 n.ºs 1 e 2 (vigor 2017-10-01). The regime that applies to a person (obligatory, optional or not regulated by these paragraphs). -/
def regime (national brazilianWithEqualityStatus : Bool) (days : Nat) : Regime :=
  if obligatory national days then .obligatory
  else if optional national brazilianWithEqualityStatus then .optional
  else .notRegulated

theorem not_both (n b : Bool) (d : Nat) : ¬ (obligatory n d = true ∧ optional n b = true) := by
  simp [obligatory, optional]; intro h; simp [h]

/-- A national who is also Brazilian-with-status is under the obligatory regime. -/
theorem national_never_optional (b : Bool) (d : Nat) (h : 20 ≤ d) :
    regime true b d = .obligatory := by simp [regime, obligatory, h]

/-- A newborn within its first 19 days after registration is not obliged. -/
theorem newborn_not_obliged (b : Bool) (d : Nat) (h : d < 20) : regime true b d = .notRegulated := by
  simp [regime, obligatory, optional]; omega

end Art3

/-! ## Art. 14 -/
namespace Art14

/-- Source: Lei 7/2007 [corpo] art. 14 n.º 7 (vigor 2024-02-08). Fingerprints may not be collected under age 6; from 6 to 12 only voluntarily with the legal representatives' authorisation (above 12: ordinary collection, text silent). -/
def collectionAllowed (ageYears : Nat) (representativesAuthorise : Bool) : Bool :=
  if ageYears < 6 then false
  else if ageYears ≤ 12 then representativesAuthorise
  else true

theorem never_below_six (a : Nat) (h : a < 6) (auth : Bool) : collectionAllowed a auth = false := by
  simp [collectionAllowed, h]

theorem six_to_twelve_needs_authorisation (a : Nat) (h1 : 6 ≤ a) (h2 : a ≤ 12) :
    collectionAllowed a false = false ∧ collectionAllowed a true = true := by
  simp [collectionAllowed]; omega

/-- Source: Lei 7/2007 [corpo] art. 14 n.º 1 (vigor 2024-02-08). The fingers collected: the two index fingers, or other fingers when that is not possible. -/
inductive Fingers | indexFingers | otherFingers
  deriving DecidableEq, Repr

def fingersToCollect (indexFingersPossible : Bool) : Fingers :=
  if indexFingersPossible then .indexFingers else .otherFingers

inductive Mention | none | fingerAndHand | impossibility
  deriving DecidableEq, Repr

/-- Source: Lei 7/2007 [corpo] art. 14 n.ºs 2 e 3 (vigor 2024-02-08). Mention in the "indicações eventuais" field: finger and hand when the index fingers were not those collected; the fact of impossibility when no fingerprint can be collected. -/
def mention (anyFingerCollectable indexFingersCollected : Bool) : Mention :=
  if !anyFingerCollectable then .impossibility
  else if !indexFingersCollected then .fingerAndHand
  else .none

/-- Source: Lei 7/2007 [corpo] art. 14 n.º 6 (vigor 2024-02-08). Because of a temporary physical impossibility of collecting any finger's print the card is issued with validity of one year (12 months). -/
def temporaryImpossibilityValidityMonths (temporaryPhysicalImpossibility : Bool) : Option Nat :=
  if temporaryPhysicalImpossibility then some 12 else none

/-- Source: Lei 7/2007 [corpo] art. 14 n.ºs 4 e 5 (vigor 2024-02-08). Reading/processing of the fingerprints in the chip: only with the holder's will, except that judicial authorities and police entities, within their competences, may require proof of identity through it. -/
def mayUseFingerprintFunction (holderWills judicialOrPoliceAuthority actingWithinCompetence requiresProofOfIdentity : Bool) : Bool :=
  holderWills || (judicialOrPoliceAuthority && actingWithinCompetence && requiresProofOfIdentity)

theorem without_will_needs_authority :
    mayUseFingerprintFunction false false true true = false := by decide

end Art14

/-! ## Art. 18 -/
namespace Art18

/-- Source: Lei 7/2007 [corpo] art. 18 n.º 2 (vigor 2024-02-08). The authentication certificate is activated at delivery, unless the card is sent to the holder's address (then activated later, n.º 4). -/
def authenticationCertificateActivatedAtDelivery (cardSentToHolderAddress : Bool) : Bool :=
  !cardSentToHolderAddress

/-- Source: Lei 7/2007 [corpo] art. 18 n.º 3 (vigor 2024-02-08). The qualified electronic-signature certificate (optional) can be activated and used only by a citizen aged 16 or more not subject to accompaniment measures of the Código Civil. -/
def qualifiedSignatureMayBeActivated (ageYears : Nat) (subjectToAccompanimentMeasures : Bool) : Bool :=
  decide (16 ≤ ageYears) && !subjectToAccompanimentMeasures

/-- Source: Lei 7/2007 [corpo] art. 18 n.º 4 (vigor 2024-02-08). Activation channels: (a) holder or representative at delivery at the services of art. 20 n.º 2, or (b) facial biometric comparison. -/
def activationChannelAvailable (atDeliveryByHolderOrRepresentative facialBiometricComparison : Bool) : Bool :=
  atDeliveryByHolderOrRepresentative || facialBiometricComparison

/-- Source: Lei 7/2007 [corpo] art. 18 n.ºs 3 e 4 (vigor 2024-02-08). Activation of the qualified signature certificate needs an available channel and the n.º 3 conditions. -/
def mayActivateQualified (ageYears : Nat) (accompanied : Bool) (atDelivery biometric : Bool) : Bool :=
  qualifiedSignatureMayBeActivated ageYears accompanied && activationChannelAvailable atDelivery biometric

/-- Source: Lei 7/2007 [corpo] art. 18 n.º 5 (vigor 2024-02-08). Using an activated certification function requires inserting the personal code (PIN) beforehand. -/
def mayUseCertificate (certificateActivated pinInserted : Bool) : Bool := certificateActivated && pinInserted

/-- Source: Lei 7/2007 [corpo] art. 18 n.º 1 (vigor 2024-02-08). The card is issued together with both certificates (authentication and qualified signature). -/
def certificatesIssuedWithCard : List String := ["autenticação", "assinatura eletrónica qualificada"]

/-- Under 16 the qualified certificate can never be activated, through any channel (n.º 3 prevails over n.º 4 a) representation). -/
theorem under16_never (a : Nat) (h : a < 16) (acc d b : Bool) : mayActivateQualified a acc d b = false := by
  simp [mayActivateQualified, qualifiedSignatureMayBeActivated]; omega

end Art18

/-! ## Art. 24 -/
namespace Art24

inductive Applicant | holder | representative
  deriving DecidableEq, Repr

/-- Source: Lei 7/2007 [corpo] art. 24 n.º 2 (vigor 2024-02-08). The holder needs representation when under 12 completed years, or is a maior acompanhado who needs representation for the act. -/
def needsRepresentation (ageYears : Nat) (accompaniedNeedingRepresentation : Bool) : Bool :=
  decide (ageYears < 12) || accompaniedNeedingRepresentation

/-- Source: Lei 7/2007 [corpo] art. 24 n.ºs 1, 2 e 3 (vigor 2024-02-08). Who may apply for issue, renewal or change of address: the holder; when representation is needed, the parent/guardian or acompanhante with the holder present, showing proof of capacity unless the relevant sentence is registered. -/
def requestRegular (ageYears : Nat) (accompaniedNeedingRepresentation : Bool) (applicant : Applicant)
    (holderPresent sentenceRegistered documentsShown : Bool) : Bool :=
  if needsRepresentation ageYears accompaniedNeedingRepresentation then
    decide (applicant = .representative) && holderPresent && (sentenceRegistered || documentsShown)
  else decide (applicant = .holder)

/-- Source: Lei 7/2007 [corpo] art. 24 n.ºs 4 e 5 (vigor 2024-02-08). Transmission of data / issue of documents to other public entities needs the citizen's express authorisation (n.º 4) and a protocol between the entities, the IRN and AMA (n.º 5). -/
def mayTransmitData (citizenExpresslyAuthorises protocolConcluded : Bool) : Bool :=
  citizenExpresslyAuthorises && protocolConcluded

theorem child_cannot_apply_alone (a : Nat) (h : a < 12) (acc present reg docs : Bool) :
    requestRegular a acc .holder present reg docs = false := by
  simp [requestRegular, needsRepresentation, h]

theorem adult_cannot_be_represented (a : Nat) (h : 12 ≤ a) (pres reg docs : Bool) :
    requestRegular a false .representative pres reg docs = false := by
  simp [requestRegular, needsRepresentation]; omega

end Art24

/-! ## Art. 26 -/
namespace Art26

/-- The date six months before `t` (day clamped to the length of the target month). -/
def sixMonthsBefore (t : Date) : Date :=
  let y := if 6 < t.m then t.y else t.y - 1
  let m := if 6 < t.m then t.m - 6 else t.m + 6
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

structure Grounds where
  /-- a) decurso do prazo de validade -/
  expiry : Bool
  /-- b) mau estado de conservação ou de funcionamento -/
  badCondition : Bool
  /-- c) perda, destruição, furto ou roubo -/
  lostDestroyedStolen : Bool
  /-- d) emissão de novos certificados por revogação de anteriores -/
  newCertificates : Bool
  /-- e) desactualização de elementos de identificação -/
  outdatedData : Bool

/-- Source: Lei 7/2007 [corpo] art. 26 n.º 1 (vigor 2021-09-18). A renewal request is made in one of the listed cases (a to e). -/
def Grounds.any (g : Grounds) : Bool :=
  g.expiry || g.badCondition || g.lostDestroyedStolen || g.newCertificates || g.outdatedData

def Grounds.onlyExpiry (g : Grounds) : Bool :=
  g.expiry && !g.badCondition && !g.lostDestroyedStolen && !g.newCertificates && !g.outdatedData

/-- Source: Lei 7/2007 [corpo] art. 26 n.º 2 (vigor 2021-09-18). For expiry the request is made within the last six months of validity. -/
def inLastSixMonths (request validUntil : Date) : Bool :=
  decide (sixMonthsBefore validUntil ≤ request) && decide (request ≤ validUntil)

/-- Source: Lei 7/2007 [corpo] art. 26 n.ºs 1 e 2 (vigor 2021-09-18). A renewal request is admissible if some ground holds and, when expiry is the only ground, it falls in the last six months of validity. -/
def renewalAdmissible (g : Grounds) (request validUntil : Date) : Bool :=
  g.any && (!g.onlyExpiry || inLastSixMonths request validUntil)

/-- Strict reading: with expiry as the only ground, a request after the end of validity is never admissible. -/
theorem renewal_expired_only_closed (g : Grounds) (h : g.onlyExpiry = true) (req end_ : Date)
    (hlt : end_ < req) : renewalAdmissible g req end_ = false := by
  have : ¬ (req ≤ end_) := Nat.not_le.mpr hlt
  simp [renewalAdmissible, h, inLastSixMonths, this]

/-- A lost card can be renewed at any time, regardless of the six-month window. -/
theorem lost_card_any_time (req validUntil : Date) :
    renewalAdmissible ⟨false, false, true, false, false⟩ req validUntil = true := by
  simp [renewalAdmissible, Grounds.any, Grounds.onlyExpiry]

example : sixMonthsBefore ⟨2027, 3, 31⟩ = ⟨2026, 9, 30⟩ := by decide
example : sixMonthsBefore ⟨2027, 9, 15⟩ = ⟨2027, 3, 15⟩ := by decide
example : inLastSixMonths ⟨2027, 2, 1⟩ ⟨2027, 3, 31⟩ = true := by decide
example : inLastSixMonths ⟨2026, 8, 31⟩ ⟨2027, 3, 31⟩ = false := by decide

end Art26

/-! ## Art. 33 -/
namespace Art33

/-- Source: Lei 7/2007 [corpo] art. 33 n.ºs 1 e 6 (vigor 2021-09-18). The day from which the 10 days run: the holder's knowledge of the loss, destruction, theft or robbery, or the representative's when the holder is a minor or maior acompanhado needing representation. -/
def knowledgeDay (holderNeedsRepresentation : Bool) (holderKnowledge representativeKnowledge : Nat) : Nat :=
  if holderNeedsRepresentation then representativeKnowledge else holderKnowledge

/-- Source: Lei 7/2007 [corpo] art. 33 n.º 1 (vigor 2021-09-18). The cancellation request is on time if made within 10 days after knowledge. -/
def cancelRequestOnTime (knowledge request : Nat) : Bool := decide (request ≤ knowledge + 10)

/-- Source: Lei 7/2007 [corpo] art. 33 n.º 1 (vigor 2021-09-18). A cancellation request implies cancelling the authentication mechanisms and revoking the digital certificates. -/
structure RequestEffects where
  authenticationMechanismsCancelled : Bool
  certificatesRevoked : Bool

def requestEffects : RequestEffects := ⟨true, true⟩

inductive Decision | grantNow | refuse | grantAfterSupplementaryProof
  deriving DecidableEq, Repr

/-- Source: Lei 7/2007 [corpo] art. 33 n.º 3 (vigor 2021-09-18). With doubt about the requester's identity the request may be refused or granted after supplementary proof. -/
def permittedByN3 (identityDoubt : Bool) (d : Decision) : Bool :=
  if identityDoubt then decide (d ≠ .grantNow) else decide (d = .grantNow)

/-- Source: Lei 7/2007 [corpo] art. 33 n.º 4 (vigor 2021-09-18). Authentication mechanisms and certificates are cancelled ex officio at the end of the card's validity. -/
def mechanismsCancelledByExpiry (today validEnd : Nat) : Bool := decide (validEnd ≤ today)

/-- Source: Lei 7/2007 [corpo] art. 33 n.º 5 (vigor 2021-09-18). The card, certificates and mechanisms are cancelled on loss of nationality, death of the holder or judicially declared identity usurpation. -/
def cardCancelledByEvent (lostNationality holderDied identityUsurpationDeclared : Bool) : Bool :=
  lostNationality || holderDied || identityUsurpationDeclared

/-- Source: Lei 7/2007 [corpo] art. 33 n.º 7 (vigor 2021-09-18). A third party may request cancellation when the holder is a minor or maior acompanhado needing representation, or a justified impediment of the holder is shown. -/
def thirdPartyMayRequest (holderNeedsRepresentation justifiedImpediment : Bool) : Bool :=
  holderNeedsRepresentation || justifiedImpediment

/-- A representative's later knowledge postpones the deadline (n.º 6). -/
theorem representative_knowledge_later (h r : Nat) (_hr : h < r) (req : Nat) (hreq : h + 10 < req) (hr2 : req ≤ r + 10) :
    cancelRequestOnTime (knowledgeDay false h r) req = false ∧ cancelRequestOnTime (knowledgeDay true h r) req = true := by
  simp [knowledgeDay, cancelRequestOnTime]; omega

end Art33

/-! ## Art. 36 -/
namespace Art36

inductive Operation
  | requests      -- a) submission, instruction and execution of requests
  | cancellations -- b)
  | personalisation -- c)
  | codes         -- d)
  | delivery      -- e)
  | authentication -- f)
  | certificates  -- g)
  | policeNotice  -- h)
  deriving DecidableEq, Repr

/-- Source: Lei 7/2007 [corpo] art. 36 n.º 3 (vigor 2024-02-08). Except for personalisation (alínea c), collection and processing for the operations of n.º 2 may only be done by State / Public Administration entities and their qualified staff. This says whether n.º 3 bars the processing. -/
def notBarredByN3 (op : Operation) (byStateOrPublicAdministration qualifiedStaff : Bool) : Bool :=
  decide (op = .personalisation) || (byStateOrPublicAdministration && qualifiedStaff)

/-- Source: Lei 7/2007 [corpo] art. 36 n.º 6 (vigor 2024-02-08). Latest day for destroying the personalisation data: right after delivery, or at most 90 days from issue if delivery happens later. -/
def destructionDeadline (issueDay deliveryDay : Nat) : Nat := min deliveryDay (issueDay + 90)

def destroyedOnTime (issueDay deliveryDay destroyedDay : Nat) : Bool :=
  decide (destroyedDay ≤ destructionDeadline issueDay deliveryDay)

theorem destructionDeadline_le_90 (i d : Nat) : destructionDeadline i d ≤ i + 90 := by
  unfold destructionDeadline; exact Nat.min_le_right _ _

theorem destructionDeadline_le_delivery (i d : Nat) : destructionDeadline i d ≤ d := by
  unfold destructionDeadline; exact Nat.min_le_left _ _

/-- If delivery is later than 90 days after issue, the data must be destroyed before delivery. -/
theorem late_delivery_destroy_before (i d : Nat) (h : i + 90 < d) : destructionDeadline i d < d := by
  simp [destructionDeadline]; omega

end Art36

/-! ## Art. 43, 44, 48 -/
namespace Coimas

inductive Infraction
  | retainOrCopyOthersCard   -- n.º 1
  | foundCardNotHandedIn     -- n.º 2
  | addressChangeNotReported -- n.º 3
  | cancellationNotRequested -- n.º 4
  deriving DecidableEq, Repr

structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: Lei 7/2007 [corpo] art. 43 n.ºs 1 a 4 (vigor 2017-10-01). Coima frames in cents: n.º 1 250 a 750 euros; n.º 2 50 a 100; n.º 3 50 a 100; n.º 4 100 a 500. -/
def frame : Infraction → Frame
  | .retainOrCopyOthersCard => ⟨25000, 75000⟩
  | .foundCardNotHandedIn => ⟨5000, 10000⟩
  | .addressChangeNotReported => ⟨5000, 10000⟩
  | .cancellationNotRequested => ⟨10000, 50000⟩

/-- A duty with a day limit is violated if performed after the limit, or not performed and the limit has elapsed. -/
def lateViolation (limit elapsed : Nat) (performedOnDay : Option Nat) : Bool :=
  match performedOnDay with
  | some d => decide (limit < d)
  | none => decide (limit < elapsed)

/-- Source: Lei 7/2007 [corpo] art. 43 n.º 1 (vigor 2017-10-01). Retaining, keeping or photocopying/faxing another person's card in breach of art. 5 n.ºs 1 and 2 is a contra-ordenação. -/
def violationN1 (inBreachOfArt5n1or2 : Bool) : Bool := inBreachOfArt5n1or2

/-- Source: Lei 7/2007 [corpo] art. 43 n.º 2 (vigor 2017-10-01). Not complying with art. 5 n.º 3 within five days of finding another person's card. -/
def violationN2 (daysSinceFound : Nat) (compliedOnDay : Option Nat) : Bool := lateViolation 5 daysSinceFound compliedOnDay

/-- Source: Lei 7/2007 [corpo] art. 43 n.º 3 (vigor 2017-10-01). Not complying with art. 13 n.º 3 within 30 days of the change of address. -/
def violationN3 (daysSinceChange : Nat) (compliedOnDay : Option Nat) : Bool := lateViolation 30 daysSinceChange compliedOnDay

/-- Source: Lei 7/2007 [corpo] art. 43 n.º 4 (vigor 2017-10-01). Not complying with art. 33 n.º 1 (cancellation request within 10 days of knowledge). -/
def violationN4 (daysSinceKnowledge : Nat) (requestedOnDay : Option Nat) : Bool := lateViolation 10 daysSinceKnowledge requestedOnDay

/-- Source: Lei 7/2007 [corpo] art. 43 n.º 1 a 4 (vigor 2017-10-01). A coima `c` fits the frame of the infraction. -/
def inFrame (i : Infraction) (c : Cents) : Prop := (frame i).lo ≤ c ∧ c ≤ (frame i).hi

theorem frames_nonempty (i : Infraction) : (frame i).lo ≤ (frame i).hi := by
  cases i <;> decide

/-- Every frame lies within the RGCO art. 17 default natural-person limits (`Law.Coimas.rgcoMinNat`, `rgcoMaxNat`): no frame needs elevation. -/
theorem frames_within_rgco_natural (i : Infraction) :
    (Law.Coimas.rgcoMinNat : Int) ≤ (frame i).lo ∧ (frame i).hi ≤ Law.Coimas.rgcoMaxNat := by
  cases i <;> simp [frame, Law.Coimas.rgcoMinNat, Law.Coimas.rgcoMaxNat]

/-- The art. 43 n.º 4 offence is exactly a late request under art. 33 n.º 1. -/
theorem n4_iff_art33_late (k d : Nat) :
    violationN4 d (some (d)) = true ↔ ¬ Art33.cancelRequestOnTime k (k + d) = true := by
  simp [violationN4, lateViolation, Art33.cancelRequestOnTime]

/-- Source: Lei 7/2007 [corpo] art. 44 n.º 1 (vigor 1900-01-01). Paying the coima does not release the offender from an omitted duty if it can still be performed. -/
def omittedDutyStillOwed (stillPossible : Bool) : Bool := stillPossible

/-- Source: Lei 7/2007 [corpo] art. 44 n.º 2 (vigor 1900-01-01). With spontaneous compliance before the contra-ordenação proceeding is opened, the minimum of the frame is specially attenuated (to `attenuatedMin`, not fixed by the text). -/
def lowerBound (i : Infraction) (spontaneousBeforeProceeding : Bool) (attenuatedMin : Cents) : Cents :=
  if spontaneousBeforeProceeding then attenuatedMin else (frame i).lo

def admissible (i : Infraction) (spontaneous : Bool) (attenuatedMin c : Cents) : Prop :=
  lowerBound i spontaneous attenuatedMin ≤ c ∧ c ≤ (frame i).hi

/-- Reading by analogy with RGCO art. 18 n.º 3: the minimum is halved. -/
def halvedMin (i : Infraction) : Cents := (frame i).lo / 2

theorem attenuation_enlarges (i : Infraction) (m c : Int) (hm : m ≤ (frame i).lo)
    (h : admissible i false m c) : admissible i true m c := by
  obtain ⟨h1, h2⟩ := h
  refine ⟨?_, h2⟩
  have e1 : lowerBound i false m = (frame i).lo := by simp [lowerBound]
  have e2 : lowerBound i true m = m := by simp [lowerBound]
  rw [e1] at h1
  rw [e2]
  exact Int.le_trans hm h1

theorem attenuation_does_not_touch_maximum (i : Infraction) (m c : Cents) (h : admissible i true m c) :
    c ≤ (frame i).hi := h.2

/-- Source: Lei 7/2007 [corpo] art. 48 (vigor 2017-10-01). Shares of the proceeds of the art. 43 n.ºs 1 a 4 coimas, in milli-percent. -/
structure Split where
  state : Rate
  irn : Rate
  arrestingAuthority : Rate

def split (startedByAutoDeNoticia : Bool) : Split :=
  if startedByAutoDeNoticia then ⟨60000, 20000, 20000⟩ else ⟨60000, 40000, 0⟩

theorem split_total (b : Bool) :
    (split b).state + (split b).irn + (split b).arrestingAuthority = 100000 := by
  cases b <;> simp [split]

/-- Exact amounts (units 10⁻⁵ cent) add up to the total coima. -/
theorem split_exact (b : Bool) (total : Cents) :
    scaled total (split b).state + scaled total (split b).irn + scaled total (split b).arrestingAuthority
      = scaled total 100000 := by
  cases b <;> simp [split, scaled] <;> omega

/-- Whole-cent shares (floor) never exceed the total and lose at most 2 cents. -/
theorem split_floor (b : Bool) (total : Int) :
    let s := split b
    total - 2 ≤ total * s.state / 100000 + total * s.irn / 100000 + total * s.arrestingAuthority / 100000 ∧
    total * s.state / 100000 + total * s.irn / 100000 + total * s.arrestingAuthority / 100000 ≤ total := by
  intro s
  cases b <;> simp only [s, split, if_true, Bool.false_eq_true, if_false]
  all_goals omega

end Coimas

/-! ## Art. 61 and 61-A -/
namespace Provisional

/-- Source: Lei 7/2007 [corpo] art. 61 (vigor 2017-10-01). With doubts about the applicant's nationality the card is issued with validity of one year and without any reference to nationality. -/
def nationalityDoubtValidityMonths (doubt : Bool) : Option Nat := if doubt then some 12 else none

def showsNationality (doubt : Bool) : Bool := !doubt

/-- Validity cap in months from art. 14 n.º 6 and art. 61 (both state exactly one year). -/
def cappedValidity (temporaryImpossibility nationalityDoubt : Bool) : Option Nat :=
  match Art14.temporaryImpossibilityValidityMonths temporaryImpossibility, nationalityDoubtValidityMonths nationalityDoubt with
  | some a, some b => some (min a b)
  | some a, none => some a
  | none, some b => some b
  | none, none => none

theorem capped_is_one_year (t d : Bool) (h : t = true ∨ d = true) : cappedValidity t d = some 12 := by
  cases t <;> cases d <;> simp_all [cappedValidity, Art14.temporaryImpossibilityValidityMonths,
    nationalityDoubtValidityMonths]

/-- Source: Lei 7/2007 [corpo] art. 61-A n.º 1 (vigor 2017-10-01). A provisional card (no chip, valid at most 90 days) may be issued in urgency with impossibility of timely validations, or in caso fortuito/força maior. -/
def mayIssueProvisional (urgentAndValidationsImpossible fortuitousOrForceMajeure : Bool) : Bool :=
  urgentAndValidationsImpossible || fortuitousOrForceMajeure

def provisionalValidityOk (days : Nat) : Bool := decide (days ≤ 90)

inductive Element
  | surnames | givenNames | parentage | nationality | birthDate | sex | height | facialImage | signature | civilId
  deriving DecidableEq, Repr

def allElements : List Element :=
  [.surnames, .givenNames, .parentage, .nationality, .birthDate, .sex, .height, .facialImage, .signature, .civilId]

/-- Source: Lei 7/2007 [corpo] art. 61-A n.º 5 (vigor 2017-10-01). Given names (b), facial image (h) and civil identification number (j) are mandatory. -/
def mandatory : Element → Bool
  | .givenNames | .facialImage | .civilId => true
  | _ => false

inductive Entry | value | xMark | notRegulated
  deriving DecidableEq, Repr

/-- Source: Lei 7/2007 [corpo] art. 61-A n.º 6 (vigor 2017-10-01). What the card shows for an element: the value if known; for an unknown non-mandatory element the letter "x" (except filiação, not regulated); `none` if a mandatory element is unknown (issue impossible). -/
def entryFor (e : Element) (known : Bool) : Option Entry :=
  if known then some .value
  else if mandatory e then none
  else if e = .parentage then some .notRegulated
  else some .xMark

/-- Source: Lei 7/2007 [corpo] art. 61-A n.ºs 2, 5 e 6 (vigor 2017-10-01). A provisional card can be issued iff every mandatory element is known. -/
def issuable (known : Element → Bool) : Bool :=
  allElements.all fun e => (entryFor e (known e)).isSome

/-- Source: Lei 7/2007 [corpo] art. 61-A n.º 3 d) (vigor 2017-10-01). The reference to the Treaty of Porto Seguro appears only when issued under art. 3 n.º 2. -/
def portoSeguroMention (issuedUnderArt3n2 : Bool) : Bool := issuedUnderArt3n2

/-- Source: Lei 7/2007 [corpo] art. 61-A n.º 7 (vigor 2017-10-01). The provisional request must come with a request for the ordinary card unless reasons beyond the applicant's will prevent a joint request. -/
def requestComplete (withOrdinaryRequest externalReasonsPreventJoint : Bool) : Bool :=
  withOrdinaryRequest || externalReasonsPreventJoint

theorem missing_civil_id_blocks (known : Element → Bool) (h : known .civilId = false) : issuable known = false := by
  simp [issuable, allElements, entryFor, mandatory, h]

theorem missing_parentage_does_not_block :
    issuable (fun e => decide (e ≠ .parentage)) = true := by decide

theorem parentage_unregulated : entryFor .parentage false = some .notRegulated := by decide
theorem height_missing_x : entryFor .height false = some .xMark := by decide

end Provisional

end Law.Acts.Lei_7_2007.P001
