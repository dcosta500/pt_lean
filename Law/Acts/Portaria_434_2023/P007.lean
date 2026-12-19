import Law.Common

/-!
# Portaria 434/2023 (Tabela de emolumentos consulares), part 7

## Articles formalized
Anexo: 5 (EU emergency travel document, temporary passport), 6 (consular civil-registry acts: 50 € per auto or
procedural act, owed to the post, IRN fees on top when the post is an intermediary), 7 (prenuptial agreements and
their registration), 8 (marriage process and registration, a bundled fee), 9 (registry certificate), 10 (birth
inscription of an adult, nationality procedures, fee due even on refusal), 11 (recognitions, authentication,
certified copies, certificates), 12 (deeds, wills, avulso instruments, minutes, 80 % rule for distrate), 14 (ship
acts when the electronic instrument cannot be used), 15 (Schengen and national visa fees, appeal fee), 16 (process
acts, translation and photocopies per page with a 50 € cap, access to residence data, external service), 17 (transport
of remains), 18 (residual fee), 19 (surcharges: real postage, 20 % for consular presences, e-payment charges; forms
free), 22 (exemptions: visas, transmission to notary, whereabouts requests, requests by public authorities;
discretionary visa waivers), 24 (revenue split 75/25 IRN/FRI and 70/30 FRI/AMA; allocation of revenue by section).
Triaged: none.

## Modelling choices and readings
* Money is cents (`Cents`); percentages are floored to the cent (the text does not say how to round). For the
  revenue splits of art. 24 the second share is the remainder, so the two shares always add up to the total.
* Ages are in completed years (`Nat`).
* Visa fee (art. 15): n.º 1 gives 80 € and 40 € for children aged 6..11. n.º 3 (Council decision under art. 25.º-A
  n.º 5 b) of the Visa Code) gives 120 € or 160 € for applicants «de idade superior a 12 anos»; which of the two
  amounts applies is fixed by the Council decision, so it is an input (`CouncilRate`).
* Exemptions (art. 22 n.º 1.1) are mandatory; the n.º 1.2 waivers ("podem ficar isentos") and n.º 1.3 agreement-based
  waivers are a `Bool` decision of the post. An exempt applicant pays 0.
* Art. 16 n.º 10 + art. 19 n.º 1 b): the external service is charged as the act's fee plus the consular-presence
  charge of 20 % of that act.
* Art. 12 n.º 5: the 80 % rule applies "quando outro não estiver expressamente previsto"; the revocation of a will
  (n.º 2 b), 100 €) and of a prenuptial agreement (art. 7 n.º 1, 150 €) are such express provisions.
* Art. 14 applies only when the electronic instrument of the preceding article cannot be used (`Bool` input).
* Judgement inputs: whether the law permits a temporary passport (art. 5 n.º 2), whether a requester is among the
  persons of Lei 33/99 (art. 16 n.º 6), whether the post acts as intermediary (arts. 6 n.º 3, 10 n.º 3).

## Notes (not findings)
* Art. 15 n.º 3 vs n.º 1: with ages in completed years, an applicant aged exactly 12 is outside the 40 € band of
  n.º 1 («menos de 12 anos») and outside the increased fee of n.º 3 («superior a 12 anos»), so pays 80 € while an
  applicant aged 13 pays 120 € or 160 € (`visa_age12_between_bands`). Read as "older than 12" in the everyday sense
  (12 years and some months) the gap shrinks to the birthday itself; not reported as a finding.
* Art. 22 n.º 1.1 a) «até aos 6 anos» and art. 15 n.º 1 «a partir dos 6 anos» overlap at age 6; the exemption
  prevails (`visa_age6_exempt`).
* Art. 15 n.º 6 (automatic adjustment of the amounts) is modelled by taking the amounts as the current table only.
* Art. 16 n.º 9 caps the photocopy charge at 50 €, reached at 5 pages (`photocopy_cap_reached`).

## Findings
None.

## Left out
The definitions of the visa types in the Visa Code (art. 15 n.º 2, taken as given), the IRN fees of the Regulamento
Emolumentar (a parameter), the destination of revenue in art. 24 n.os 2, 4-8 beyond the section mapping, and the
content of art. 23 n.º 1 (only its split is encoded).
-/

namespace Law.Acts.Portaria_434_2023.P007

open Law

/-- Euros to cents. -/
def eur (n : Int) : Cents := n * 100

/-- `p` percent of `x` cents, floored to the cent. -/
def pct (x : Cents) (p : Int) : Cents := x * p / 100

/-! ## Art. 5 -/

inductive TravelDocAct
  | euEmergencyTravelDoc   -- n.º 1: título individual de viagem única / título de viagem provisório da UE
  | temporaryPassport      -- n.º 2
  deriving DecidableEq, Repr

/-- Source: Portaria 434/2023 [anexo] art. 5 (vigor 1900-01-01). EU emergency travel document 30 €; temporary passport
150 €, only where the law permits issuing one (otherwise no act, `none`). -/
def art5Fee : TravelDocAct → (lawPermits : Bool) → Option Cents
  | .euEmergencyTravelDoc, _ => some (eur 30)
  | .temporaryPassport, true => some (eur 150)
  | .temporaryPassport, false => none

/-! ## Art. 6 and art. 10 n.º 2-4 (consular procedural acts with IRN fees on top) -/

/-- Source: Portaria 434/2023 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Heads of consular posts and of consular
sections act as special civil-registry organs, only for the acts they are competent for. -/
def canPerformCivilRegistryAct (isHeadOfPostOrSection competent : Bool) : Bool :=
  isHeadOfPostOrSection && competent

/-- Source: Portaria 434/2023 [anexo] art. 6 n.º 2 (vigor 1900-01-01). 50 € per auto (parentage, perfilhação, other
reduction of oral statements) or procedural act in a civil-registry process. -/
def art6ActFee : Cents := eur 50

/-- Source: Portaria 434/2023 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Total paid by the person: the 50 € owed to
the consular post, plus the IRN fee (parameter) when the post acts as intermediary. -/
def art6TotalPaid (intermediary : Bool) (irnFee : Cents) : Cents :=
  art6ActFee + (if intermediary then irnFee else 0)

/-- Source: Portaria 434/2023 [anexo] art. 6 n.º 3 (vigor 1900-01-01). The part owed to the consular post is always
the 50 € of n.º 2, whatever goes to the IRN. -/
def art6OwedToPost (_intermediary : Bool) (_irnFee : Cents) : Cents := art6ActFee

/-- Source: Portaria 434/2023 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Inscription of a birth abroad of an adult:
220 €; minors are not covered by this number (`none`). -/
def art10BirthInscriptionFee (isAdult : Bool) : Option Cents :=
  if isAdult then some (eur 220) else none

/-- Source: Portaria 434/2023 [anexo] art. 10 n.º 2 (vigor 1900-01-01). 50 € per reduction of oral statements or
procedural act in a nationality process the post cannot itself register. By n.º 4 the fee is due in full even if
the request is refused: the outcome is an argument the fee ignores. -/
def art10NationalityActFee (_granted : Bool) : Cents := eur 50

/-- Source: Portaria 434/2023 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Total paid: 50 € to the post plus the IRN fee
(parameter) when the post acts as intermediary. -/
def art10TotalPaid (granted intermediary : Bool) (irnFee : Cents) : Cents :=
  art10NationalityActFee granted + (if intermediary then irnFee else 0)

/-- Art. 10 n.º 4: the fee does not depend on the outcome. -/
theorem art10_fee_due_on_refusal (irn : Cents) (i : Bool) :
    art10TotalPaid false i irn = art10TotalPaid true i irn := rfl

/-! ## Art. 7, 8, 9 -/

inductive MaritalAct
  | prenuptialAgreement          -- 7 n.º 1: convenção, alteração ou revogação
  | registerPropertyRegime       -- 7 n.º 2
  | marriageProcessAndRegister   -- 8 n.º 1
  | registryCertificate          -- 9
  deriving DecidableEq, Repr

/-- Source: Portaria 434/2023 [anexo] art. 7 (vigor 1900-01-01). Prenuptial agreement, its amendment or revocation 150 €;
registration of the agreement or of a change of property regime 30 €.
Source: Portaria 434/2023 [anexo] art. 9 (vigor 1900-01-01). Each registry certificate 20 €. -/
def maritalFee : MaritalAct → Cents
  | .prenuptialAgreement => eur 150
  | .registerPropertyRegime => eur 30
  | .marriageProcessAndRegister => eur 120
  | .registryCertificate => eur 20

/-- Components covered by the marriage fee (art. 8 n.º 2 a)-d)). -/
inductive MarriageComponent
  | processOrganisation | minorConsent | certificates146_163 | marriageEntryOrTranscription
  deriving DecidableEq, Repr

/-- Source: Portaria 434/2023 [anexo] art. 8 (vigor 1900-01-01). Marriage process and registration 120 € in total,
whatever subset of the components a)-d) the case involves (they are included, not charged separately). -/
def marriageFee (_components : List MarriageComponent) : Cents := maritalFee .marriageProcessAndRegister

theorem marriageFee_bundle (l₁ l₂ : List MarriageComponent) : marriageFee l₁ = marriageFee l₂ := rfl

/-! ## Art. 11 (notarial: recognitions, certificates) -/

inductive NotarialMinorAct
  | signatureRecognition          -- n.º 1
  | recognitionSpecialMention     -- n.º 2
  | authenticationTerm            -- n.º 3 (any number of parties)
  | certifiedCopy                 -- n.º 4 (any number of pages)
  | electronicConformity          -- n.º 5
  | certificateIssue              -- n.º 6
  | translationAccuracy           -- n.º 7
  | residenceBaggageCertificate   -- n.º 8
  deriving DecidableEq, Repr

/-- Source: Portaria 434/2023 [anexo] art. 11 (vigor 1900-01-01). Flat fees per act; n.os 3 and 4 do not vary with
the number of parties or pages. -/
def art11Fee : NotarialMinorAct → Cents
  | .signatureRecognition => eur 20
  | .recognitionSpecialMention => eur 30
  | .authenticationTerm => eur 40
  | .certifiedCopy => eur 20
  | .electronicConformity => eur 20
  | .certificateIssue => eur 25
  | .translationAccuracy => eur 25
  | .residenceBaggageCertificate => eur 75

/-! ## Art. 12 (deeds, wills, instruments; 80 % for distrate) -/

inductive NotarialAct
  | deed                -- n.º 1
  | will                -- n.º 2 a)
  | avulsoInstrument    -- n.º 3
  | minutesInstrument   -- n.º 4
  deriving DecidableEq, Repr

/-- Source: Portaria 434/2023 [anexo] art. 12 n.os 1-4 (vigor 1900-01-01). Deed 220 €; public/international will or
approval/opening of a sealed will 300 €; avulso instrument 50 €; minutes of a company organ 50 €. -/
def art12Fee : NotarialAct → Cents
  | .deed => eur 220
  | .will => eur 300
  | .avulsoInstrument => eur 50
  | .minutesInstrument => eur 50

/-- Source: Portaria 434/2023 [anexo] art. 12 n.º 2 b) (vigor 1900-01-01). Revocation of a will 100 €. -/
def willRevocationFee : Cents := eur 100

/-- Source: Portaria 434/2023 [anexo] art. 12 n.º 5 (vigor 1900-01-01). Distrate, resolution or revocation of a
notarial act: 80 % of the act's fee, unless another fee is expressly provided (`express`). -/
def undoFee (actFee : Cents) (express : Option Cents) : Cents :=
  match express with
  | some f => f
  | none => pct actFee 80

/-- Revoking a will costs 100 € by the express rule, not 80 % of 300 € = 240 €. -/
theorem will_revocation_express :
    undoFee (art12Fee .will) (some willRevocationFee) = eur 100 ∧ undoFee (art12Fee .will) none = eur 240 := by
  decide

/-- Undoing an act without express fee never costs more than the act. -/
theorem undoFee_le (x : Cents) (h : 0 ≤ x) : undoFee x none ≤ x := by
  simp only [undoFee, pct]; unfold Cents at *; omega

/-! ## Art. 14 (ships) -/

inductive ShipAct
  | flagChange | provisionalSeaworthiness | certificate | other
  deriving DecidableEq, Repr

/-- Source: Portaria 434/2023 [anexo] art. 14 (vigor 1900-01-01). Fees charged by the post only when the electronic
instrument of the preceding article cannot be used (`none` otherwise): flag change 220 € (plus a separate fee if
sold), provisional seaworthiness certificate 70 €, certificate 25 €, any other act 40 €. -/
def art14Fee (electronicUnavailable : Bool) : ShipAct → Option Cents
  | a => if electronicUnavailable then some (match a with
      | .flagChange => eur 220
      | .provisionalSeaworthiness => eur 70
      | .certificate => eur 25
      | .other => eur 40) else none

/-! ## Art. 15 (visas) and art. 22 n.º 1 (visa exemptions) -/

/-- Which of the two increased amounts of art. 15 n.º 3 the Council decision sets. -/
inductive CouncilRate | r120 | r160
  deriving DecidableEq, Repr

inductive VisaKind
  | schengen    -- n.º 1-3: uniform, LTV, airport transit
  | national    -- n.º 4
  deriving DecidableEq, Repr

/-- Source: Portaria 434/2023 [anexo] art. 15 n.os 1, 3, 4 (vigor 1900-01-01). Schengen visa: 80 €, 40 € for children
aged 6..11; when a Council decision under art. 25.º-A n.º 5 b) of the Visa Code applies, 120 € or 160 € for
applicants older than 12 (children keep n.º 1). National visa: 90 €. Ages in completed years. -/
def visaBaseFee (kind : VisaKind) (age : Nat) (council : Option CouncilRate) : Cents :=
  match kind with
  | .national => eur 90
  | .schengen =>
    if 6 ≤ age ∧ age < 12 then eur 40
    else match council with
      | some .r120 => if age > 12 then eur 120 else eur 80
      | some .r160 => if age > 12 then eur 160 else eur 80
      | none => eur 80

/-- Source: Portaria 434/2023 [anexo] art. 15 n.º 5 (vigor 1900-01-01). Administrative appeal against a visa decision
75 €, except appeals on family-reunification authorisations (`none`: no fee under this number). -/
def visaAppealFee (familyReunification : Bool) : Option Cents :=
  if familyReunification then none else some (eur 75)

/-- Applicant facts relevant to the mandatory visa exemptions of art. 22 n.º 1.1. -/
structure VisaApplicant where
  age : Nat
  studentOrTeacherStudyTrip : Bool          -- b)
  researcherDir2016_801 : Bool              -- c)
  nonProfitRepresentativeAtEvent : Bool     -- d) (age ≤ 25 checked separately)
  portugueseScholarship : Bool              -- e)
  euFamilyMember : Bool                     -- f) i)-v), assessed as an input
  dualNationalCannotUsePT : Bool            -- g)
  healthCooperationPatientOrCompanion : Bool -- h)
  descendantFamilyReunification : Bool      -- i)
  highlyQualifiedResearchVisa : Bool        -- j)

/-- Source: Portaria 434/2023 [anexo] art. 22 n.º 1.1 (vigor 1900-01-01). Mandatory visa-fee exemptions a)-j). -/
def visaMandatoryExempt (a : VisaApplicant) : Bool :=
  decide (a.age ≤ 6) || a.studentOrTeacherStudyTrip || a.researcherDir2016_801 ||
  (a.nonProfitRepresentativeAtEvent && decide (a.age ≤ 25)) || a.portugueseScholarship || a.euFamilyMember ||
  a.dualNationalCannotUsePT || a.healthCooperationPatientOrCompanion || a.descendantFamilyReunification ||
  a.highlyQualifiedResearchVisa

/-- Source: Portaria 434/2023 [anexo] art. 22 n.º 1.2 (vigor 1900-01-01). Classes that may be waived at the post's
discretion: children 6..17, holders of diplomatic/special/IO documents, event participants up to 25. -/
def visaWaivable (age : Nat) (diplomaticOrIODoc eventParticipant : Bool) : Bool :=
  decide (6 ≤ age ∧ age < 18) || diplomaticOrIODoc || (eventParticipant && decide (age ≤ 25))

/-- Source: Portaria 434/2023 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Visa fee actually charged: 0 if mandatorily
exempt (1.1), or if waivable (1.2) and the post waives it, or if waived under an EU agreement (1.3, short-stay only);
otherwise the art. 15 fee. -/
def visaFeeCharged (a : VisaApplicant) (kind : VisaKind) (council : Option CouncilRate)
    (diplomaticOrIODoc eventParticipant postWaives euAgreementWaiver : Bool) : Cents :=
  if visaMandatoryExempt a then 0
  else if visaWaivable a.age diplomaticOrIODoc eventParticipant && postWaives then 0
  else if kind == .schengen && euAgreementWaiver then 0
  else visaBaseFee kind a.age council

/-- Note: at age 12 the applicant is neither in the 40 € band nor in the increased band. -/
theorem visa_age12_between_bands (c : CouncilRate) :
    visaBaseFee .schengen 11 (some c) = eur 40 ∧ visaBaseFee .schengen 12 (some c) = eur 80 ∧
    eur 120 ≤ visaBaseFee .schengen 13 (some c) := by
  cases c <;> decide

/-- The increased fee never applies to children 6..11. -/
theorem visa_children_keep_40 (age : Nat) (c : Option CouncilRate) (h1 : 6 ≤ age) (h2 : age < 12) :
    visaBaseFee .schengen age c = eur 40 := by
  simp [visaBaseFee, h1, h2]

def blankApplicant (age : Nat) : VisaApplicant :=
  ⟨age, false, false, false, false, false, false, false, false, false⟩

/-- Note: at age 6 art. 15 n.º 1 would charge 40 €, but the art. 22 n.º 1.1 a) exemption prevails. -/
theorem visa_age6_exempt (k : VisaKind) (c : Option CouncilRate) (d e w g : Bool) :
    visaBaseFee .schengen 6 none = eur 40 ∧ visaFeeCharged (blankApplicant 6) k c d e w g = 0 := by
  constructor
  · decide
  · simp [visaFeeCharged, visaMandatoryExempt, blankApplicant]

/-! ## Art. 16, 17, 18 (process acts and residual) -/

inductive ProcessAct
  | estateManagement      -- 16 n.º 1
  | documentDeposit       -- 16 n.º 2
  | valuablesCustody      -- 16 n.º 3
  | outOfPostDiligence    -- 16 n.º 4
  | notices               -- 16 n.º 5 (any number of pages)
  | remainsTransport      -- 17
  | unspecified           -- 18
  deriving DecidableEq, Repr

/-- Source: Portaria 434/2023 [anexo] art. 16 n.os 1-5 (vigor 1900-01-01). Estate management 100 €, deposit 70 €,
custody of valuables 50 €, out-of-post diligence 50 €, notices 25 €.
Source: Portaria 434/2023 [anexo] art. 17 (vigor 1900-01-01). Licence to transport mortal remains 50 €.
Source: Portaria 434/2023 [anexo] art. 18 (vigor 1900-01-01). Any act not specified in the table 40 €. -/
def processFee : ProcessAct → Cents
  | .estateManagement => eur 100
  | .documentDeposit => eur 70
  | .valuablesCustody => eur 50
  | .outOfPostDiligence => eur 50
  | .notices => eur 25
  | .remainsTransport => eur 50
  | .unspecified => eur 40

/-- Source: Portaria 434/2023 [anexo] art. 16 n.º 7 (vigor 1900-01-01). Translation done at the post: 30 € per page. -/
def translationFee (pages : Nat) : Cents := eur 30 * pages

/-- Source: Portaria 434/2023 [anexo] art. 16 n.os 8-9 (vigor 1900-01-01). Plain uncertified photocopy 10 € per page,
never more than 50 € in total. -/
def photocopyFee (pages : Nat) : Cents := min (eur 10 * pages) (eur 50)

theorem photocopy_cap_reached (n : Nat) (h : 5 ≤ n) : photocopyFee n = eur 50 := by
  simp only [photocopyFee, eur]; unfold Cents; omega

theorem photocopy_monotone (m n : Nat) (h : m ≤ n) : photocopyFee m ≤ photocopyFee n := by
  simp only [photocopyFee, eur]; unfold Cents; omega

/-- Source: Portaria 434/2023 [anexo] art. 16 n.º 6 (vigor 1900-01-01). Information on residence or civil
identification of Portuguese citizens may be given only to the persons listed in Lei 33/99 (input). -/
def mayDiscloseResidenceInfo (requesterInLei33_99 : Bool) : Bool := requesterInLei33_99

/-! ## Art. 19 (surcharges) and art. 16 n.º 10 (external service) -/

/-- Source: Portaria 434/2023 [anexo] art. 19 n.º 1 b) (vigor 1900-01-01). Consular-presence charge: 20 % of each act. -/
def presenceCharge (actFee : Cents) : Cents := pct actFee 20

/-- Source: Portaria 434/2023 [anexo] art. 19 (vigor 1900-01-01). Total charged for one act: table fee, plus the real
postage cost when shipping is needed (a), plus 20 % if done at a consular presence (b), plus e-payment charges when
allowed (c); forms supplied by the MNE are not charged (n.º 2, so they add nothing). -/
def totalCharged (actFee : Cents) (postageNeeded : Bool) (realPostage : Cents) (atPresence : Bool)
    (ePaymentAllowed : Bool) (ePaymentCost : Cents) : Cents :=
  actFee + (if postageNeeded then realPostage else 0) + (if atPresence then presenceCharge actFee else 0) +
    (if ePaymentAllowed then ePaymentCost else 0)

/-- Source: Portaria 434/2023 [anexo] art. 16 n.º 10 (vigor 1900-01-01). External biometric collection (CC or passport)
or other act at the reasoned request of the person: the act's fee plus the consular-presence charge. -/
def externalServiceFee (actFee : Cents) : Cents := actFee + presenceCharge actFee

/-- For whole-euro fees the external service costs exactly 120 % of the act. -/
theorem externalService_120pct (n : Int) : externalServiceFee (eur n) = eur n * 120 / 100 := by
  simp only [externalServiceFee, presenceCharge, pct, eur]; unfold Cents; omega

/-! ## Art. 22 n.os 2-5 (non-visa exemptions) -/

inductive ExemptRequest
  | transmissionToNotary     -- n.º 2
  | whereaboutsRequest       -- n.º 3
  | publicAuthorityRequest   -- n.º 4
  | none
  deriving DecidableEq, Repr

/-- Source: Portaria 434/2023 [anexo] art. 22 n.os 2-4 (vigor 1900-01-01). Fee charged: 0 for electronic/fax
transmission of a consular act to a notary, whereabouts requests and diligences requested by courts or public
entities; otherwise the table fee. -/
def feeAfterExemption (r : ExemptRequest) (fee : Cents) : Cents :=
  match r with
  | .none => fee
  | _ => 0

/-- Source: Portaria 434/2023 [anexo] art. 22 n.º 5 (vigor 1900-01-01). An exemption is properly applied only if the
revenue title states the provision granting it. -/
def exemptionRecorded (exempt mentionsProvision : Bool) : Bool := !exempt || mentionsProvision

/-! ## Art. 24 (revenue split) -/

/-- Source: Portaria 434/2023 [anexo] art. 24 n.º 1 (vigor 1900-01-01). Civil-identification fees: 75 % to IRN, the
rest (25 %) to FRI. -/
def splitIdentification (total : Cents) : Cents × Cents :=
  let irn := pct total 75
  (irn, total - irn)

/-- Source: Portaria 434/2023 [anexo] art. 24 n.º 3 (vigor 1900-01-01). Art. 23 n.º 1 amounts: 70 % to FRI, the rest
(30 %) to AMA. -/
def splitFriAma (total : Cents) : Cents × Cents :=
  let fri := pct total 70
  (fri, total - fri)

theorem splitIdentification_exact (t : Cents) :
    (splitIdentification t).1 + (splitIdentification t).2 = t := by
  simp only [splitIdentification]; unfold Cents at *; omega

theorem splitIdentification_whole_euro (n : Int) :
    splitIdentification (eur n) = (eur n * 75 / 100, eur n * 25 / 100) := by
  refine Prod.ext ?_ ?_ <;> simp only [splitIdentification, pct, eur] <;> unfold Cents <;> omega

theorem splitFriAma_whole_euro (n : Int) :
    splitFriAma (eur n) = (eur n * 70 / 100, eur n * 30 / 100) := by
  refine Prod.ext ?_ ?_ <;> simp only [splitFriAma, pct, eur] <;> unfold Cents <;> omega

/-- Table sections, for the revenue allocation of art. 24 n.os 5-6. -/
inductive Section | s1 | s2 | s3 | s4 | s5 | s6 | s7 | s8 | s9
  deriving DecidableEq, Repr

inductive RevenueOwner
  | friAndFinanceJusticeInterior   -- n.º 5
  | friSgMnePosts                  -- n.º 6
  | unassigned
  deriving DecidableEq, Repr

/-- Source: Portaria 434/2023 [anexo] art. 24 n.os 5-6 (vigor 1900-01-01). Sections ii-v: revenue of FRI and of the
finance, justice and interior bodies; sections vi-ix: revenue of FRI, MNE Secretaria-Geral and the posts. Section i
is not assigned by these numbers. -/
def revenueOwner : Section → RevenueOwner
  | .s2 | .s3 | .s4 | .s5 => .friAndFinanceJusticeInterior
  | .s6 | .s7 | .s8 | .s9 => .friSgMnePosts
  | .s1 => .unassigned

end Law.Acts.Portaria_434_2023.P007
