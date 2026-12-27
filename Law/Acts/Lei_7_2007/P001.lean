import Law.Common
import Law.Coimas.Frames
import Law.Prazos.Auxiliares

/-!
# Lei 7/2007 (Cartão de Cidadão), batch 001: holders, fingerprints, digital certificates, application and renewal,
# cancellation, data processing, coimas and their distribution, nationality doubts, provisional cards

## Articles formalized (source: `Lei 7/2007 [corpo]`, consolidated text in `data/dre.sqlite3`)
Art. 3 (n.ºs 1-2), 14 (n.ºs 1-7), 18 (n.ºs 1-5), 24 (n.ºs 1-5), 26, 33, 36 (n.ºs 3, 6),
43 (n.ºs 1-4), 44, 48, 61, 61-A. Also, for art. 43 and its frames, art. 5 (n.ºs 1-2) and art. 45,
which are outside this batch.

## Modelling choices and readings
* The law has no counting rule. The periods of arts. 33 n.º 1, 36 n.º 6 and 43 n.ºs 2-4 are duties
  of the citizen or of the services: consecutive days, and an end on a Sunday or national holiday
  passes to the next working day (Código Civil, arts. 279 e) and 296; `Law.Prazos.fimDoPrazo`).
  Regional and municipal holidays are not in the calendar. For art. 36 n.º 6 the other reading is a
  maximum time of retention, which does not pass. Validities do not pass. Ages are completed years.
* Art. 3: "a partir dos 20 dias após o registo do nascimento" is read as: obligatory once 20 days
  have elapsed (`days ≥ 20`). The optional regime of n.º 2 is for Brazilian citizens with the
  equality status who are not also Portuguese nationals (a national falls under n.º 1).
* Art. 14 n.º 7: "entre os seis e os 12 anos" is read as from 6 and before 12 completed years: from
  12 the holder applies alone (art. 24 n.º 2), with no representative present to authorise. The
  other reading includes the whole age of 12.
* Art. 14 n.º 4-5: reading of the fingerprints is allowed with the holder's will, or when a judicial
  authority or police entity, within its competences, requires proof of identity through that
  function.
* Art. 18 n.º 4: "no ato de entrega" says who the representative is, not when the activation is
  done; the other reading only admits activation at the services during the delivery itself. n.º 3
  prevails over n.º 4: a representative cannot activate the signature certificate of a child under
  16.
* Art. 24 n.º 2 and art. 33 n.º 6: "que careça de representação para o ato" is read as covering the
  minor too, who needs representation under 12; from 12 the period of art. 33 runs from the minor's
  own knowledge. The other reading takes the representative's knowledge for every minor.
* Art. 26: admission and time are two questions. Alínea a) of n.º 1 holds from the last six months
  of validity on, also after its end; n.º 2 ("deve") is a duty of time and does not say what follows
  from missing it. The strict reading makes n.º 2 a condition of admission: an expired card could
  then not be renewed on that ground. A request after the end is late whenever expiry is among its
  grounds; the start of the window binds only a request on expiry alone, as another ground allows
  an earlier one. The other reading frees from n.º 2 every request with another ground. The window
  ends with the validity and does not pass; the other reading passes it from a Sunday or holiday,
  as an act's end.
* Art. 33 n.º 3: the identity-doubt rule states only what is permitted when there is doubt; without
  doubt only the immediate grant is recorded as permitted by this rule.
* Art. 36 n.º 3: the rule only bars operations other than alínea c); for c) it says nothing
  (`notBarredByN3`). n.º 6: "logo após a entrega" is read as the delivery day; the deadline is the
  earlier of that day and the 90th day from issue.
* Art. 5 n.º 1: `violaArt5` takes a retention or keeping as made on an identity check, the case the
  text words; the holder's consent does not lift that ban, as the law names it only for
  reproductions.
* Art. 43 n.º 1: the conduct is an input. A digital scan is not classified: it may be read as a
  "fotocópia"; otherwise it is another means of reproduction, without a coima.
* Art. 43: one frame per offence, natural and legal persons alike, checked against the RGCO default
  maxima (`Law.Coimas.rgcoMaxNat`).
* Art. 44 n.º 2: "especialmente atenuado" is read through art. 49 and RGCO art. 18 n.º 3: the
  minimum is halved. The maximum is intact, as the text speaks of the minimum only. It applies to
  the omissions of art. 43 n.ºs 2 to 4, and not to n.º 1, which punishes an act; it applies on top
  of the halving of art. 45. The other reading leaves the amount of the attenuation free.
* Art. 48: percentages are milli-percent `Rate`s; amounts stay exact (no rounding rule in the text).
* Art. 61-A n.º 6: missing information on a non-mandatory element gets "x" or another mention
  provided by law, except filiação (alínea c), for which nothing is prescribed
  (`Entry.notRegulated`).

## Findings
* A reproduction of another person's card that is neither a photocopy nor a telecopy has no coima in
  this law (`outro_meio_proibido_sem_coima`). Art. 5 n.º 2 forbids "a reprodução do cartão de
  cidadão em fotocópia ou qualquer outro meio sem consentimento do titular"; art. 43 n.º 1 only
  punishes "a reprodução por fotocópia ou telecópia". So a photograph taken without consent is
  forbidden and has no coima here; other laws may sanction it. It rests on the letter of both
  articles, as in force (art. 5 since 2021-09-18, art. 43 since 2017-10-01); the DRE base has no
  republication of the law.

## Left out
Art. 3 n.º 2 recitals, art. 5 n.ºs 3-4 (the duty of n.º 3 enters art. 43 n.º 2 as a date), art. 14
n.º 1-3 beyond the mention rule, art. 18 n.º 6-8 (revocability, EU regulation, portaria), art. 24
n.º 6 (revoked), art. 26 n.º 1 grounds only as a disjunction, art. 33 n.º 2 (channels), art. 36 n.º
1-2, 4-5 (lists of operations and data), art. 43 n.º 5, art. 61-A n.º 4, 8-9.
-/

namespace Law.Acts.Lei_7_2007.P001

open Law
open Law.Prazos (fimDoPrazo emFalta mesesAntes)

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

/-- No collection under age 6; from 6 and before 12 completed years it is voluntary and needs the
legal representatives' authorisation; from 12 the collection is ordinary.
Source: Lei 7/2007 [corpo] art. 14 n.º 7 (vigor 2024-02-08). -/
def collectionAllowed (ageYears : Nat) (representativesAuthorise : Bool) : Bool :=
  if ageYears < 6 then false
  else if ageYears < 12 then representativesAuthorise
  else true

theorem never_below_six (a : Nat) (h : a < 6) (auth : Bool) : collectionAllowed a auth = false := by
  simp [collectionAllowed, h]

theorem six_to_eleven_needs_authorisation (a : Nat) (h1 : 6 ≤ a) (h2 : a < 12) :
    collectionAllowed a false = false ∧ collectionAllowed a true = true := by
  simp [collectionAllowed]; omega

example : collectionAllowed 12 false = true := by decide

/-- Source: Lei 7/2007 [corpo] art. 14 n.º 1 (vigor 2024-02-08). The fingers collected: the two index fingers, or other fingers when that is not possible. -/
inductive Fingers | indexFingers | otherFingers
  deriving DecidableEq, Repr

/-- The other fingers only when the index fingers are not possible.
Source: Lei 7/2007 [corpo] art. 14 n.º 1 (vigor 2024-02-08). -/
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

/-- The age and accompaniment condition to activate and to use the signature certificate.
Source: Lei 7/2007 [corpo] art. 18 n.º 3 (vigor 2024-02-08). -/
def qualifiedSignatureAllowed (ageYears : Nat) (subjectToAccompanimentMeasures : Bool) : Bool :=
  decide (16 ≤ ageYears) && !subjectToAccompanimentMeasures

/-- Who activates at the services: the holder, whoever represented the holder at delivery, or
someone else. -/
inductive Activator | holder | deliveryRepresentative | other
  deriving DecidableEq, Repr

/-- Activation is possible (a) at the reception services, by the holder or by the person who
represented the holder at delivery, at any time, or (b) by facial biometric comparison.
Source: Lei 7/2007 [corpo] art. 18 n.º 4 (vigor 2024-02-08). -/
def activationChannelAvailable (who : Activator) (atServices facialBiometric : Bool) : Bool :=
  (atServices && decide (who ≠ .other)) || facialBiometric

/-- Activation of the signature certificate needs an available channel and the n.º 3 condition.
Source: Lei 7/2007 [corpo] art. 18 n.ºs 3 e 4 (vigor 2024-02-08). -/
def mayActivateQualified (ageYears : Nat) (accompanied : Bool) (who : Activator)
    (atServices facialBiometric : Bool) : Bool :=
  qualifiedSignatureAllowed ageYears accompanied &&
    activationChannelAvailable who atServices facialBiometric

/-- The two certificates of n.º 1. -/
inductive Certificate | authentication | qualifiedSignature
  deriving DecidableEq, Repr

/-- Using a certificate needs it activated and the PIN inserted; the signature one also needs the
n.º 3 condition at the time of use.
Source: Lei 7/2007 [corpo] art. 18 n.ºs 3 e 5 (vigor 2024-02-08). -/
def mayUseCertificate (certificate : Certificate) (activated pinInserted : Bool) (ageYears : Nat)
    (accompanied : Bool) : Bool :=
  activated && pinInserted &&
    (decide (certificate = .authentication) || qualifiedSignatureAllowed ageYears accompanied)

/-- Source: Lei 7/2007 [corpo] art. 18 n.º 1 (vigor 2024-02-08). The card is issued together with both certificates (authentication and qualified signature). -/
def certificatesIssuedWithCard : List String := ["autenticação", "assinatura eletrónica qualificada"]

/-- Under 16 the qualified certificate can never be activated, through any channel (n.º 3 prevails over n.º 4 a) representation). -/
theorem under16_never (a : Nat) (h : a < 16) (acc : Bool) (who : Activator) (counter bio : Bool) :
    mayActivateQualified a acc who counter bio = false := by
  simp [mayActivateQualified, qualifiedSignatureAllowed]
  omega

/-- A certificate activated before the accompaniment measure can no longer sign. -/
theorem accompanied_never_signs (activated pin : Bool) (a : Nat) :
    mayUseCertificate .qualifiedSignature activated pin a true = false := by
  simp [mayUseCertificate, qualifiedSignatureAllowed]

/-- After the card was sent home, the holder may activate at the counter, without biometrics. -/
example : activationChannelAvailable .holder true false = true := by decide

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

theorem from_twelve_not_represented (a : Nat) (h : 12 ≤ a) (pres reg docs : Bool) :
    requestRegular a false .representative pres reg docs = false := by
  simp [requestRegular, needsRepresentation]; omega

end Art24

/-! ## Art. 26 -/
namespace Art26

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

/-- Expiry with no other ground: the case in which the start of the window of n.º 2 is binding.
Source: Lei 7/2007 [corpo] art. 26 n.º 2 (vigor 2021-09-18). -/
def Grounds.onlyExpiry (g : Grounds) : Bool :=
  g.expiry && !g.badCondition && !g.lostDestroyedStolen && !g.newCertificates && !g.outdatedData

/-- The window of n.º 2: the last six months of validity.
Source: Lei 7/2007 [corpo] art. 26 n.º 2 (vigor 2021-09-18). -/
def inLastSixMonths (request validUntil : Date) : Bool :=
  decide (mesesAntes validUntil 6 ≤ request) && decide (request ≤ validUntil)

/-- A request is admitted if some ground holds; expiry, when it is the only one, holds from the
last six months of validity on, also after the end.
Source: Lei 7/2007 [corpo] art. 26 n.º 1 (vigor 2021-09-18). -/
def renewalAdmissible (g : Grounds) (request validUntil : Date) : Bool :=
  g.any && (!g.onlyExpiry || decide (mesesAntes validUntil 6 ≤ request))

/-- Whether the duty of time is met; it does not decide admission. After the end of the validity a
request that has expiry among its grounds is always late.
Source: Lei 7/2007 [corpo] art. 26 n.º 2 (vigor 2021-09-18). -/
def renewalOnTime (g : Grounds) (request validUntil : Date) : Bool :=
  !(g.expiry && decide (validUntil < request)) &&
    (!g.onlyExpiry || inLastSixMonths request validUntil)

/-- An expired card is still renewed, but the request is late, also with another ground. -/
theorem expired_admitted_but_late (g : Grounds) (h : g.expiry = true) (req end_ : Date)
    (hwindow : mesesAntes end_ 6 ≤ req) (hlt : end_ < req) :
    renewalAdmissible g req end_ = true ∧ renewalOnTime g req end_ = false := by
  simp [renewalAdmissible, renewalOnTime, Grounds.any, h, hwindow, hlt]

/-- A lost card can be renewed at any time, regardless of the six-month window. -/
theorem lost_card_any_time (req validUntil : Date) :
    renewalAdmissible ⟨false, false, true, false, false⟩ req validUntil = true := by
  simp [renewalAdmissible, Grounds.any, Grounds.onlyExpiry]

/-- Validity until 31 March 2027: a request on 1 April 2027 is admitted and late. -/
example : renewalAdmissible ⟨true, false, false, false, false⟩ ⟨2027, 4, 1⟩ ⟨2027, 3, 31⟩ = true ∧
    renewalOnTime ⟨true, false, false, false, false⟩ ⟨2027, 4, 1⟩ ⟨2027, 3, 31⟩ = false := by
  decide +kernel

/-- Outdated data do not make a request of 2030 timely; before the window they allow one. -/
example : renewalOnTime ⟨true, false, false, false, true⟩ ⟨2030, 1, 1⟩ ⟨2027, 3, 31⟩ = false ∧
    renewalOnTime ⟨true, false, false, false, true⟩ ⟨2026, 3, 2⟩ ⟨2027, 3, 31⟩ = true := by
  decide +kernel

example : inLastSixMonths ⟨2027, 2, 1⟩ ⟨2027, 3, 31⟩ = true := by decide +kernel
example : inLastSixMonths ⟨2026, 9, 30⟩ ⟨2027, 3, 31⟩ = true ∧
    inLastSixMonths ⟨2026, 9, 29⟩ ⟨2027, 3, 31⟩ = false := by
  decide +kernel

end Art26

/-! ## Art. 33 -/
namespace Art33

/-- The day from which the 10 days run: the holder's knowledge of the loss, destruction, theft or
robbery, or the representative's when the holder needs representation.
Source: Lei 7/2007 [corpo] art. 33 n.ºs 1 e 6 (vigor 2021-09-18). -/
def knowledgeDay (holderNeedsRepresentation : Bool)
    (holderKnowledge representativeKnowledge : Date) : Date :=
  if holderNeedsRepresentation then representativeKnowledge else holderKnowledge

/-- On time within 10 days of knowledge; the end passes from a Sunday or holiday.
Source: Lei 7/2007 [corpo] art. 33 n.º 1 (vigor 2021-09-18). -/
def cancelRequestOnTime (knowledge request : Date) : Bool :=
  decide (request ≤ fimDoPrazo knowledge 10)

/-- Source: Lei 7/2007 [corpo] art. 33 n.º 1 (vigor 2021-09-18). A cancellation request implies cancelling the authentication mechanisms and revoking the digital certificates. -/
structure RequestEffects where
  authenticationMechanismsCancelled : Bool
  certificatesRevoked : Bool

/-- Both effects of a request.
Source: Lei 7/2007 [corpo] art. 33 n.º 1 (vigor 2021-09-18). -/
def requestEffects : RequestEffects := ⟨true, true⟩

inductive Decision | grantNow | refuse | grantAfterSupplementaryProof
  deriving DecidableEq, Repr

/-- Source: Lei 7/2007 [corpo] art. 33 n.º 3 (vigor 2021-09-18). With doubt about the requester's identity the request may be refused or granted after supplementary proof. -/
def permittedByN3 (identityDoubt : Bool) (d : Decision) : Bool :=
  if identityDoubt then decide (d ≠ .grantNow) else decide (d = .grantNow)

/-- Authentication mechanisms and certificates are cancelled ex officio once the card's validity has
ended; on its last day the card is still valid.
Source: Lei 7/2007 [corpo] art. 33 n.º 4 (vigor 2021-09-18). -/
def mechanismsCancelledByExpiry (today validEnd : Date) : Bool := decide (validEnd < today)

/-- Valid until 10 March 2026: cancelled on the 11th, not on the 10th. -/
example : mechanismsCancelledByExpiry ⟨2026, 3, 10⟩ ⟨2026, 3, 10⟩ = false ∧
    mechanismsCancelledByExpiry ⟨2026, 3, 11⟩ ⟨2026, 3, 10⟩ = true := by
  decide +kernel

/-- Source: Lei 7/2007 [corpo] art. 33 n.º 5 (vigor 2021-09-18). The card, certificates and mechanisms are cancelled on loss of nationality, death of the holder or judicially declared identity usurpation. -/
def cardCancelledByEvent (lostNationality holderDied identityUsurpationDeclared : Bool) : Bool :=
  lostNationality || holderDied || identityUsurpationDeclared

/-- Source: Lei 7/2007 [corpo] art. 33 n.º 7 (vigor 2021-09-18). A third party may request cancellation when the holder is a minor or maior acompanhado needing representation, or a justified impediment of the holder is shown. -/
def thirdPartyMayRequest (holderNeedsRepresentation justifiedImpediment : Bool) : Bool :=
  holderNeedsRepresentation || justifiedImpediment

/-- A representative's later knowledge postpones the deadline (n.º 6). -/
theorem representative_knowledge_later (holder representative request : Date)
    (hlate : fimDoPrazo holder 10 < request) (hin : request ≤ fimDoPrazo representative 10) :
    cancelRequestOnTime (knowledgeDay false holder representative) request = false ∧
      cancelRequestOnTime (knowledgeDay true holder representative) request = true := by
  have : ¬ request ≤ fimDoPrazo holder 10 := Nat.not_le.mpr hlate
  simp [knowledgeDay, cancelRequestOnTime, this, hin]

/-- Knowledge on 5 March 2026: the tenth day is Sunday the 15th, so Monday the 16th is on time.
Knowledge on 31 May: the tenth day is the holiday of 10 June. -/
example : [16, 17].map (fun d => cancelRequestOnTime ⟨2026, 3, 5⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    [11, 12].map (fun d => cancelRequestOnTime ⟨2026, 5, 31⟩ ⟨2026, 6, d⟩) = [true, false] := by
  decide +kernel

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

/-- Latest day to destroy the personalisation data: the delivery day, and at most the 90th day from
issue, passed from a Sunday or holiday.
Source: Lei 7/2007 [corpo] art. 36 n.º 6 (vigor 2024-02-08). -/
def destructionDeadline (issue delivery : Date) : Date :=
  if delivery ≤ fimDoPrazo issue 90 then delivery else fimDoPrazo issue 90

/-- Source: Lei 7/2007 [corpo] art. 36 n.º 6 (vigor 2024-02-08). -/
def destroyedOnTime (issue delivery destroyed : Date) : Bool :=
  decide (destroyed ≤ destructionDeadline issue delivery)

theorem destructionDeadline_le_max (issue delivery : Date) :
    destructionDeadline issue delivery ≤ fimDoPrazo issue 90 := by
  unfold destructionDeadline
  split
  · assumption
  · exact Nat.le_refl _

theorem destructionDeadline_le_delivery (issue delivery : Date) :
    destructionDeadline issue delivery ≤ delivery := by
  unfold destructionDeadline
  split
  · exact Nat.le_refl _
  · next h => exact Nat.le_of_lt (Nat.not_le.mp h)

/-- If delivery is later than the 90 days, the data must be destroyed before delivery. -/
theorem late_delivery_destroy_before (issue delivery : Date)
    (h : fimDoPrazo issue 90 < delivery) : destructionDeadline issue delivery < delivery := by
  have hnot : ¬ delivery ≤ fimDoPrazo issue 90 := Nat.not_le.mpr h
  unfold destructionDeadline
  rw [if_neg hnot]
  exact h

/-- Issued on 9 February 2026 and delivered in June: the 90th day is Sunday, 10 May. -/
example : destructionDeadline ⟨2026, 2, 9⟩ ⟨2026, 6, 1⟩ = ⟨2026, 5, 11⟩ := by decide +kernel

end Art36

/-! ## Art. 43, 44, 48 -/
namespace Coimas

inductive Infraction
  | retainOrCopyOthersCard   -- n.º 1
  | foundCardNotHandedIn     -- n.º 2
  | addressChangeNotReported -- n.º 3
  | cancellationNotRequested -- n.º 4
  deriving DecidableEq, Repr

/-- What is done with another person's card. -/
inductive Conduta | retencao | conservacao | fotocopia | telecopia | outroMeio
  deriving DecidableEq, Repr

/-- Whether art. 5 forbids the conduct: keeping the card, unless the law or a judicial authority
allows it; reproducing it by any means, unless they do or the holder consents.
Source: Lei 7/2007 [corpo] art. 5 n.ºs 1 e 2 (vigor 2021-09-18). -/
def violaArt5 (conduta : Conduta) (consentimento previstoNaLei decisaoJudicial : Bool) : Bool :=
  match conduta with
  | .retencao | .conservacao => !(previstoNaLei || decisaoJudicial)
  | .fotocopia | .telecopia | .outroMeio => !(consentimento || previstoNaLei || decisaoJudicial)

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

/-- Art. 43 n.º 1: retention, keeping, photocopy or telecopy of another person's card, in breach of
art. 5. Reproduction by another means is not listed.
Source: Lei 7/2007 [corpo] art. 43 n.º 1 (vigor 2017-10-01). -/
def violationN1 (conduta : Conduta) (consentimento previstoNaLei decisaoJudicial : Bool) : Bool :=
  decide (conduta ≠ .outroMeio) && violaArt5 conduta consentimento previstoNaLei decisaoJudicial

/-- **Finding.** A photograph without consent is forbidden by art. 5 n.º 2, and art. 43 n.º 1 sets
no coima for it. -/
theorem outro_meio_proibido_sem_coima :
    violaArt5 .outroMeio false false false = true ∧
      ∀ consentimento lei juiz, violationN1 .outroMeio consentimento lei juiz = false := by
  refine ⟨rfl, ?_⟩
  intros
  rfl

/-- The card found was not sent within five days to the services or to the police.
Source: Lei 7/2007 [corpo] art. 43 n.º 2 (vigor 2017-10-01). -/
def violationN2 (found today : Date) (handedIn : Option Date) : Bool :=
  emFalta (fimDoPrazo found 5) today handedIn

/-- The address was not updated within 30 days of the change.
Source: Lei 7/2007 [corpo] art. 43 n.º 3 (vigor 2017-10-01). -/
def violationN3 (changed today : Date) (updated : Option Date) : Bool :=
  emFalta (fimDoPrazo changed 30) today updated

/-- The cancellation was not requested within 10 days of knowledge.
Source: Lei 7/2007 [corpo] art. 43 n.º 4 (vigor 2017-10-01). -/
def violationN4 (knowledge today : Date) (requested : Option Date) : Bool :=
  emFalta (fimDoPrazo knowledge 10) today requested

/-- The form of the offence: intent, negligence or attempt. -/
inductive Forma | dolo | negligencia | tentativa
  deriving DecidableEq, Repr

/-- The frame for each form: both limits are halved for negligence, and for attempt, which is only
punished in n.º 1; `none` if not punished.
Source: Lei 7/2007 [corpo] art. 45 n.ºs 1 a 3 (vigor 1900-01-01). -/
def frameFor (i : Infraction) (forma : Forma) : Option Frame :=
  let half : Frame := ⟨(frame i).lo / 2, (frame i).hi / 2⟩
  match forma with
  | .dolo => some (frame i)
  | .negligencia => some half
  | .tentativa => if i = .retainOrCopyOthersCard then some half else none

/-- Whether the offence is the omission of a duty: n.ºs 2 to 4 of art. 43 punish a failure to act,
n.º 1 an act.
Source: Lei 7/2007 [corpo] art. 44 n.ºs 1 e 2 (vigor 1900-01-01). -/
def omissaoDeDever (i : Infraction) : Bool := decide (i ≠ .retainOrCopyOthersCard)

/-- After spontaneous compliance with the omitted duty, before the proceeding, the minimum is halved
(read through art. 49 and RGCO art. 18 n.º 3).
Source: Lei 7/2007 [corpo] art. 44 n.º 2 (vigor 1900-01-01). -/
def lowerBound (i : Infraction) (f : Frame) (spontaneousBeforeProceeding : Bool) : Cents :=
  if omissaoDeDever i && spontaneousBeforeProceeding then f.lo / 2 else f.lo

/-- A coima `c` is lawful for the offence in that form; the attenuation leaves the maximum.
Source: Lei 7/2007 [corpo] art. 44 n.º 2 (vigor 1900-01-01). -/
def admissible (i : Infraction) (forma : Forma) (spontaneous : Bool) (c : Cents) : Bool :=
  (frameFor i forma).any fun f => decide (lowerBound i f spontaneous ≤ c) && decide (c ≤ f.hi)

/-- A coima `c` fits the frame, with no attenuation.
Source: Lei 7/2007 [corpo] art. 43 n.ºs 1 a 4 (vigor 2017-10-01). -/
def inFrame (i : Infraction) (forma : Forma) (c : Cents) : Bool := admissible i forma false c

theorem frames_nonempty (i : Infraction) : (frame i).lo ≤ (frame i).hi := by
  cases i <;> decide

/-- Every frame lies within the RGCO art. 17 default natural-person limits (`Law.Coimas.rgcoMinNat`, `rgcoMaxNat`): no frame needs elevation. -/
theorem frames_within_rgco_natural (i : Infraction) :
    (Law.Coimas.rgcoMinNat : Int) ≤ (frame i).lo ∧ (frame i).hi ≤ Law.Coimas.rgcoMaxNat := by
  cases i <;> simp [frame, Law.Coimas.rgcoMinNat, Law.Coimas.rgcoMaxNat]

/-- The art. 43 n.º 4 offence is exactly a late request under art. 33 n.º 1. -/
theorem n4_iff_art33_late (knowledge request today : Date) (hdone : request ≤ today) :
    violationN4 knowledge today (some request) = true ↔
      Art33.cancelRequestOnTime knowledge request = false := by
  simp only [violationN4, emFalta, Art33.cancelRequestOnTime, Option.any, Bool.and_eq_true,
    decide_eq_true_eq, Bool.not_eq_true', decide_eq_false_iff_not]
  constructor
  · exact And.right
  · intro h
    exact ⟨Nat.lt_of_lt_of_le (Nat.not_le.mp h) hdone, h⟩

/-- The ends of n.ºs 2 and 3 fall on Sunday, 8 March 2026: Monday the 9th is on time. -/
example : [9, 10].map (fun d => violationN2 ⟨2026, 3, 3⟩ ⟨2026, 4, 1⟩ (some ⟨2026, 3, d⟩)) =
      [false, true] ∧
    [9, 10].map (fun d => violationN3 ⟨2026, 2, 6⟩ ⟨2026, 4, 1⟩ (some ⟨2026, 3, d⟩)) =
      [false, true] ∧
    [16, 17].map (fun d => violationN4 ⟨2026, 3, 5⟩ ⟨2026, 3, d⟩ none) = [false, true] := by
  decide +kernel

/-- A negligent late request: 60 euros is lawful, and below the minimum for intent. -/
example : inFrame .cancellationNotRequested .negligencia 6000 = true ∧
    inFrame .cancellationNotRequested .dolo 6000 = false := by
  decide

/-- Paying the coima does not release the offender from the omitted duty if it can still be
performed.
Source: Lei 7/2007 [corpo] art. 44 n.º 1 (vigor 1900-01-01). -/
def omittedDutyStillOwed (i : Infraction) (stillPossible : Bool) : Bool :=
  omissaoDeDever i && stillPossible

/-- The attenuation reaches a late cancellation, and not a photocopy of another person's card. -/
example : admissible .cancellationNotRequested .dolo true 5000 = true ∧
    admissible .retainOrCopyOthersCard .dolo true 12500 = false := by
  decide

theorem attenuation_enlarges (i : Infraction) (forma : Forma) (c : Cents)
    (h : admissible i forma false c = true) : admissible i forma true c = true := by
  cases i
  all_goals cases forma
  all_goals simp [admissible, frameFor, frame, lowerBound, omissaoDeDever] at h ⊢
  all_goals exact ⟨Int.le_trans (by decide) h.1, h.2⟩

theorem attenuation_does_not_touch_maximum (i : Infraction) (c : Cents)
    (h : admissible i .dolo true c = true) : c ≤ (frame i).hi := by
  simp [admissible, frameFor] at h
  exact h.2

/-- Shares of the proceeds of the coimas, in milli-percent. -/
structure Split where
  state : Rate
  irn : Rate
  arrestingAuthority : Rate

/-- 60% to the State and 40% to the IRN, shared with the police after an auto de notícia.
Source: Lei 7/2007 [corpo] art. 48 (vigor 2017-10-01). -/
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

/-- Source: Lei 7/2007 [corpo] art. 61 (vigor 2017-10-01). -/
def showsNationality (doubt : Bool) : Bool := !doubt

/-- Validity cap in months; both rules state exactly one year.
Source: Lei 7/2007 [corpo] art. 14 n.º 6 (vigor 2024-02-08).
Source: Lei 7/2007 [corpo] art. 61 (vigor 2017-10-01). -/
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

/-- Source: Lei 7/2007 [corpo] art. 61-A n.º 1 (vigor 2017-10-01). -/
def provisionalValidityOk (days : Nat) : Bool := decide (days ≤ 90)

inductive Element
  | surnames | givenNames | parentage | nationality | birthDate | sex | height | facialImage | signature | civilId
  deriving DecidableEq, Repr

/-- Source: Lei 7/2007 [corpo] art. 61-A n.º 2 (vigor 2017-10-01). -/
def allElements : List Element :=
  [.surnames, .givenNames, .parentage, .nationality, .birthDate, .sex, .height, .facialImage, .signature, .civilId]

/-- Source: Lei 7/2007 [corpo] art. 61-A n.º 5 (vigor 2017-10-01). Given names (b), facial image (h) and civil identification number (j) are mandatory. -/
def mandatory : Element → Bool
  | .givenNames | .facialImage | .civilId => true
  | _ => false

inductive Entry | value | xOrOtherMention | notRegulated
  deriving DecidableEq, Repr

/-- What the card shows for an element: the value if known; for an unknown non-mandatory element
the letter "x" or another mention provided by law (except filiação, not regulated); `none` if a
mandatory element is unknown (issue impossible).
Source: Lei 7/2007 [corpo] art. 61-A n.º 6 (vigor 2017-10-01). -/
def entryFor (e : Element) (known : Bool) : Option Entry :=
  if known then some .value
  else if mandatory e then none
  else if e = .parentage then some .notRegulated
  else some .xOrOtherMention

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
theorem height_missing_x_or_other : entryFor .height false = some .xOrOtherMention := by decide

end Provisional

end Law.Acts.Lei_7_2007.P001
