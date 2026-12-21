import Law.Common

/-!
# Portaria 229/2021 (Tabela de emolumentos consulares), part 7

## Articles formalized
Anexo: 5 (EU emergency travel document, temporary passport), 6 (consular civil-registry acts: € 50 per act, IRN
emoluments on top when the post is an intermediary), 7 (prenuptial agreements), 8 (marriage: one € 120 fee covering
all the listed components), 9 (registry certificate), 10 (birth registration of an adult abroad, nationality-procedure
acts due in full even on refusal), 11 (notarial recognitions, authentications, certified copies, certificates),
12 (deeds, wills, other instruments; 80 % rule for rescission/revocation unless another fee is expressly provided),
14 (maritime acts, charged only when the Balcão Eletrónico do Mar cannot be used), 15 (visa fees: € 90 / € 45,
the € 135 / € 180 Council-measure fees for applicants over 12, national visa, administrative appeal),
16 (process acts; photocopies € 10 per page capped at € 50; external service = act fee + consular-presence charge),
17 (transport of mortal remains), 18 (residual € 40), 19 (surcharges: real postage, 20 % consular-presence charge,
e-payment costs; forms free), 22 (exemptions: mandatory and optional visa exemptions, other exempt acts, duty to
declare the exemption on the receipt), 24 (revenue split 75/25 IRN/FRI and 70/30 FRI/AMA; INCM deduction).
Triaged: none.

## Modelling choices and readings
* Money is cents (`Cents`); fees are whole euros, so the 80 % (12 n.º 5) and 20 % (19 n.º 1 b)) computations are
  exact. The revenue splits of art. 24 are kept exact in units of 10⁻⁵ cent (`Law.scaled`).
* Ages are completed years (`Nat`).
* 15 n.º 3 does not say when € 135 and when € 180 apply: that depends on the Council implementing decision, so it is an
  input (`CouncilMeasure.lower` / `.higher`).
* 22 n.º 1.1 a) «Crianças até aos 6 anos de idade» is read inclusively (age ≤ 6). Since exemptions prevail over the
  fee, the € 45 bracket of 15 n.º 1 («a partir dos 6 anos») is then only paid from age 7 (`seis_anos_isento`).
* 22 n.º 1.2 optional exemptions are a `granted` input; 1.3 (EU agreements) is an input `euAgreementExempt`.
* 22 n.º 1.1 f): the family links i)-v) are an inductive; the "a cargo" (dependency) facts are `Bool` inputs.
* 14: the preamble «na impossibilidade de recurso àquele instrumento eletrónico» refers to art. 13 (read from the DB:
  maritime acts should preferably go through the Balcão Eletrónico do Mar); modelled as an Option-valued fee that is
  `none` while BMar is usable. The extra fee «no caso de venda» in 14 n.º 1 is not fixed here: an input.
* 16 n.º 10: «a taxa definida para o ato, acrescida da aplicada ao serviço prestado nas presenças consulares» is read
  with the 20 % presence charge of 19 n.º 1 b).
* 24 n.º 4-8 (possible further splits, dematerialisation, protocols) are permissive/organisational; only n.º 1-3 are
  computed.

## Notes (not findings)
* Certificates are priced differently by act: registry certificate € 20 (art. 9), notarial certificate € 25
  (11 n.º 6), maritime certificate € 25 (14 n.º 3). Different acts, no conflict.
* 12 n.º 2 b) fixes € 100 for revoking a will, which is the "expressly provided" exception of 12 n.º 5; the 80 % rule
  would give € 240 (`revogacao_testamento_excecao`).
* 15 n.º 1 alone charges children under 6 the € 90 adult fee; they are saved only by the 22 n.º 1.1 a) exemption.
* 15 n.º 6 (automatic adjustment to legislated values) is not modelled: the values are the current DB text.

## Findings
* `doze_anos_lacuna`: depends on the reading. By 15 n.º 1 the reduced fee is for children «a partir
  dos 6 anos e com menos de 12 anos»; by n.º 3 the fee of a Council measure applies «desde que o
  requerente tenha idade superior a 12 anos».
  - If age is counted in whole years, a 12-year-old is in neither group: under a Council measure
    they pay the ordinary € 90, while a 13-year-old pays € 135/€ 180 and an 11-year-old € 45.
  - If age is counted in days, whoever has passed the 12th birthday is over 12 and pays the fee of
    n.º 3; only the birthday itself is left out. No theorem encodes this reading.

## Left out
The amounts of the Regulamento Emolumentar dos Registos e Notariado (6 n.º 3, 10 n.º 3: input `irnFee`), the INCM
amounts (24 n.º 2: input), the digital-service amounts of art. 23, the persons allowed by Lei 33/99 (16 n.º 6: input).
-/

namespace Law.Acts.Portaria_229_2021.P007

open Law

/-! ## Art. 5: travel documents -/

inductive TravelDocAct
  | euEmergencyTravelDoc   -- n.º 1
  | temporaryPassport      -- n.º 2
  deriving DecidableEq, Repr

/-- Source: Portaria 229/2021 [anexo] art. 5 n.º 1-2 (vigor 1900-01-01). EU single-journey/provisional travel document € 30; temporary passport € 150. -/
def travelDocFee : TravelDocAct → Cents
  | .euEmergencyTravelDoc => 3000
  | .temporaryPassport => 15000

/-! ## Art. 6: consular civil-registry acts -/

/-- Source: Portaria 229/2021 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Each parentage/perfilhação record, other record of oral declarations, or procedural act in a civil-registry process the post cannot register: € 50. -/
def civilRegistryActFee : Cents := 5000

/-- Source: Portaria 229/2021 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Total paid by the applicant: € 50 per act to the post, plus the IRN emoluments when the post acts as intermediary. -/
def civilRegistryTotal (acts : Nat) (intermediary : Bool) (irnFee : Cents) : Cents :=
  civilRegistryActFee * acts + (if intermediary then irnFee else 0)

/-- Source: Portaria 229/2021 [anexo] art. 6 n.º 3 (vigor 1900-01-01). The share of the total that is revenue of the consular post. -/
def civilRegistryPostShare (acts : Nat) : Cents := civilRegistryActFee * acts

theorem civilRegistry_post_share_fixed (acts : Nat) (i : Bool) (irn : Cents) (h : 0 ≤ irn) :
    civilRegistryPostShare acts ≤ civilRegistryTotal acts i irn := by
  unfold civilRegistryPostShare civilRegistryTotal
  simp only [Cents] at *
  cases i <;> simp <;> omega

/-! ## Art. 7: prenuptial agreements -/

inductive PrenuptialAct
  | agreement        -- n.º 1: convention, its change or revocation
  | registration     -- n.º 2: registration of the convention or change of property regime
  deriving DecidableEq, Repr

/-- Source: Portaria 229/2021 [anexo] art. 7 n.º 1-2 (vigor 1900-01-01). Prenuptial agreement (or its change/revocation) € 150; its registration € 30. -/
def prenuptialFee : PrenuptialAct → Cents
  | .agreement => 15000
  | .registration => 3000

/-! ## Art. 8: marriage -/

inductive MarriageComponent
  | process            -- a)
  | minorConsent       -- b)
  | certificates       -- c) CRC arts. 146 and 163
  | record             -- d) marriage record or transcription
  deriving DecidableEq, Repr

/-- Source: Portaria 229/2021 [anexo] art. 8 n.º 1-2 (vigor 1900-01-01). One € 120 fee for the marriage process and registration, whatever subset of components a)-d) the case involves. -/
def marriageFee (_components : List MarriageComponent) : Cents := 12000

theorem marriageFee_independent (c₁ c₂ : List MarriageComponent) : marriageFee c₁ = marriageFee c₂ := rfl

/-! ## Art. 9 -/

/-- Source: Portaria 229/2021 [anexo] art. 9 (vigor 1900-01-01). Each registry certificate: € 20. -/
def registryCertificateFee (n : Nat) : Cents := 2000 * n

/-! ## Art. 10: nationality -/

/-- Source: Portaria 229/2021 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Registration of the birth abroad of a person of full age: € 220. -/
def adultBirthRegistrationFee : Cents := 22000

/-- Source: Portaria 229/2021 [anexo] art. 10 n.º 2-4 (vigor 1900-01-01). Nationality-procedure acts the post cannot register: € 50 each, due in full even if the application is refused; IRN emoluments added when the post is an intermediary. -/
def nationalityActsTotal (acts : Nat) (_refused intermediary : Bool) (irnFee : Cents) : Cents :=
  5000 * acts + (if intermediary then irnFee else 0)

theorem nationality_refusal_irrelevant (n : Nat) (i : Bool) (irn : Cents) :
    nationalityActsTotal n true i irn = nationalityActsTotal n false i irn := rfl

/-! ## Art. 11: notarial certifications -/

inductive NotarialCert
  | signatureRecognition        -- n.º 1
  | specialRecognition          -- n.º 2
  | authentication              -- n.º 3 (any number of parties)
  | certifiedCopy               -- n.º 4 (any number of pages)
  | electronicConformity        -- n.º 5
  | certificate                 -- n.º 6
  | translationAccuracy         -- n.º 7
  | residenceBaggageEtc         -- n.º 8
  deriving DecidableEq, Repr

/-- Source: Portaria 229/2021 [anexo] art. 11 n.º 1-8 (vigor 1900-01-01). Fees for recognitions, authentications, certified copies and certificates. -/
def notarialCertFee : NotarialCert → Cents
  | .signatureRecognition => 2000
  | .specialRecognition => 3000
  | .authentication => 4000
  | .certifiedCopy => 2000
  | .electronicConformity => 2000
  | .certificate => 2500
  | .translationAccuracy => 2500
  | .residenceBaggageEtc => 7500

/-! ## Art. 12: notarial instruments -/

inductive NotarialAct
  | deed                 -- n.º 1
  | will                 -- n.º 2 a)
  | standaloneInstrument -- n.º 3
  | minutes              -- n.º 4
  deriving DecidableEq, Repr

/-- Source: Portaria 229/2021 [anexo] art. 12 n.º 1-4 (vigor 1900-01-01). Deed € 220; public/international/closed will € 300; standalone instrument € 50; minutes of a corporate body € 50. -/
def notarialActFee : NotarialAct → Cents
  | .deed => 22000
  | .will => 30000
  | .standaloneInstrument => 5000
  | .minutes => 5000

/-- Source: Portaria 229/2021 [anexo] art. 12 n.º 2 b) n.º 5 (vigor 1900-01-01). Rescission/revocation: the expressly fixed € 100 for wills, otherwise 80 % of the act's fee. -/
def revocationFee : NotarialAct → Cents
  | .will => 10000
  | a => notarialActFee a * 4 / 5

theorem revogacao_testamento_excecao :
    revocationFee .will = 10000 ∧ notarialActFee .will * 4 / 5 = 24000 := by decide

theorem revocation_le_act (a : NotarialAct) : revocationFee a ≤ notarialActFee a := by
  cases a <;> decide

/-! ## Art. 14: maritime acts -/

inductive MaritimeAct
  | flagChange       -- n.º 1
  | provisionalSeaworthiness  -- n.º 2
  | certificate      -- n.º 3
  | other            -- n.º 4
  deriving DecidableEq, Repr

/-- Source: Portaria 229/2021 [anexo] art. 14 n.º 1-4 (vigor 1900-01-01). Fees charged by the post only when the electronic instrument (BMar) cannot be used; a flag change on sale adds the separate sale fee (input). -/
def maritimeFee (bmarUsable : Bool) (sale : Bool) (saleFee : Cents) : MaritimeAct → Option Cents
  | a => if bmarUsable then none else some (match a with
    | .flagChange => 22000 + (if sale then saleFee else 0)
    | .provisionalSeaworthiness => 7000
    | .certificate => 2500
    | .other => 4000)

/-! ## Art. 15: visas -/

inductive VisaKind
  | uniform | limitedTerritorial | airportTransit   -- n.º 2 a)-c) (Visa Code)
  | national                                        -- n.º 4
  deriving DecidableEq, Repr

inductive CouncilMeasure
  | none | lower | higher
  deriving DecidableEq, Repr

/-- Source: Portaria 229/2021 [anexo] art. 15 n.º 1-4 (vigor 2025-03-11). Visa processing fee before exemptions: Visa Code visas € 90 (€ 45 for ages 6..11), € 135/€ 180 under a Council measure for applicants over 12; national visa € 110. -/
def visaFee (k : VisaKind) (age : Nat) (m : CouncilMeasure) : Cents :=
  match k with
  | .national => 11000
  | _ =>
    match m with
    | .lower => if age > 12 then 13500 else if 6 ≤ age ∧ age < 12 then 4500 else 9000
    | .higher => if age > 12 then 18000 else if 6 ≤ age ∧ age < 12 then 4500 else 9000
    | .none => if 6 ≤ age ∧ age < 12 then 4500 else 9000

/-- Source: Portaria 229/2021 [anexo] art. 15 n.º 5 (vigor 2025-03-11). Administrative appeal procedure on a visa application: € 75, except for family-reunification authorisations (no fee from this number). -/
def visaAppealFee (familyReunification : Bool) : Option Cents :=
  if familyReunification then none else some 7500

/-- Finding that depends on the reading: if age is counted in whole years, a 12-year-old escapes the
Council-measure fee that applies from 13 and is outside the reduced bracket. If it is counted in
days, only the day of the 12th birthday is left out. -/
theorem doze_anos_lacuna :
    visaFee .uniform 12 .lower = 9000 ∧ visaFee .uniform 12 .higher = 9000 ∧
    visaFee .uniform 13 .lower = 13500 ∧ visaFee .uniform 11 .higher = 4500 := by decide

/-! ## Art. 16-18: process acts, remains, residual -/

inductive ProcessAct
  | estateManagement     -- n.º 1
  | documentDeposit      -- n.º 2
  | valuablesCustody     -- n.º 3
  | externalDiligence    -- n.º 4
  | notices              -- n.º 5
  deriving DecidableEq, Repr

/-- Source: Portaria 229/2021 [anexo] art. 16 n.º 1-5 (vigor 1900-01-01). Flat process-act fees. -/
def processActFee : ProcessAct → Cents
  | .estateManagement => 10000
  | .documentDeposit => 7000
  | .valuablesCustody => 5000
  | .externalDiligence => 5000
  | .notices => 2500

/-- Source: Portaria 229/2021 [anexo] art. 16 n.º 7 (vigor 1900-01-01). Translation done at the post: € 30 per page. -/
def translationFee (pages : Nat) : Cents := 3000 * pages

/-- Source: Portaria 229/2021 [anexo] art. 16 n.º 8-9 (vigor 1900-01-01). Plain uncertified photocopies: € 10 per page, never more than € 50. -/
def photocopyFee (pages : Nat) : Cents := min (1000 * pages) 5000

theorem photocopy_cap_from_five (p : Nat) (h : 5 ≤ p) : photocopyFee p = 5000 := by
  unfold photocopyFee; simp only [Cents] at *; rw [Int.min_def]; split <;> omega

theorem photocopy_le_cap (p : Nat) : photocopyFee p ≤ 5000 := by
  unfold photocopyFee; simp only [Cents] at *; rw [Int.min_def]; split <;> omega

/-- Source: Portaria 229/2021 [anexo] art. 16 n.º 6 (vigor 1900-01-01). Residence/identification information may be given only to persons allowed by Lei 33/99 (input), in compliance with data-protection law (input). -/
def residenceInfoAllowed (allowedByLei33_99 dataProtectionCompliant : Bool) : Bool :=
  allowedByLei33_99 && dataProtectionCompliant

/-- Source: Portaria 229/2021 [anexo] art. 19 n.º 1 b) (vigor 1900-01-01). Consular-presence charge: 20 % of each act. -/
def presenceCharge (actFee : Cents) : Cents := actFee / 5

/-- Source: Portaria 229/2021 [anexo] art. 16 n.º 10 (vigor 1900-01-01). External biometric collection or other external act on request: the act's fee plus the consular-presence charge. -/
def externalServiceFee (actFee : Cents) : Cents := actFee + presenceCharge actFee

/-- Source: Portaria 229/2021 [anexo] art. 17 (vigor 1900-01-01). Licence to transport mortal remains: € 50. -/
def remainsTransportFee : Cents := 5000

/-- Source: Portaria 229/2021 [anexo] art. 18 (vigor 1900-01-01). Any act not specified in the table: € 40. -/
def residualFee : Cents := 4000

/-! ## Art. 19: surcharges -/

/-- Source: Portaria 229/2021 [anexo] art. 19 n.º 1-2 (vigor 1900-01-01). Amount charged: table fee + real postage when needed + 20 % if done in a consular presence + e-payment costs when allowed; MNE forms are not charged. -/
def totalCharged (fee : Cents) (postageNeeded : Bool) (realPostage : Cents)
    (inPresence : Bool) (ePayAllowed : Bool) (ePayCost : Cents) : Cents :=
  fee + (if postageNeeded then realPostage else 0) + (if inPresence then presenceCharge fee else 0)
    + (if ePayAllowed then ePayCost else 0)

/-- External service per 16 n.º 10 equals the 19 n.º 1 total in a consular presence with no other costs. -/
theorem external_eq_presence (f : Cents) :
    externalServiceFee f = totalCharged f false 0 true false 0 := by
  simp [externalServiceFee, totalCharged]

/-! ## Art. 22: exemptions -/

inductive FamilyLink
  | spouse                         -- i)
  | partner                        -- ii)
  | descendant (age : Nat) (dependent : Bool)        -- iii)
  | ascendantDependent (dependent : Bool)            -- iv)
  | ascendantCaringForMinorCitizen                   -- v)
  deriving DecidableEq, Repr

/-- Source: Portaria 229/2021 [anexo] art. 22 n.º 1.1 f) (vigor 2025-03-11). Which family links count: descendants under 21 or dependent, dependent ascendants, spouse, partner, ascendant caring for a minor citizen. -/
def familyLinkQualifies : FamilyLink → Bool
  | .spouse => true
  | .partner => true
  | .descendant age dep => age < 21 || dep
  | .ascendantDependent dep => dep
  | .ascendantCaringForMinorCitizen => true

structure VisaApplicant where
  age : Nat
  studyTripUnder90 : Bool        -- b)
  researcher : Bool              -- c)
  nonProfitRepresentative : Bool -- d) (age ≤ 25 checked)
  portugueseScholarship : Bool   -- e)
  familyOfEuOrNational : Option FamilyLink  -- f) (with the free-movement / >90 days condition met)
  dualNationalLocalConstraint : Bool  -- g)
  healthCooperationPatient : Bool     -- h)
  familyReunificationDescendant : Bool -- i)
  researchVisa : Bool            -- j)
  diplomaticPassport : Bool      -- 1.2 b)
  nonProfitParticipant : Bool    -- 1.2 c) (age ≤ 25 checked)

/-- Source: Portaria 229/2021 [anexo] art. 22 n.º 1.1 (vigor 2025-03-11). Mandatory visa-fee exemptions a)-j). -/
def mandatoryExempt (a : VisaApplicant) : Bool :=
  decide (a.age ≤ 6) || a.studyTripUnder90 || a.researcher ||
  (a.nonProfitRepresentative && decide (a.age ≤ 25)) || a.portugueseScholarship ||
  (match a.familyOfEuOrNational with | some l => familyLinkQualifies l | none => false) ||
  a.dualNationalLocalConstraint || a.healthCooperationPatient || a.familyReunificationDescendant ||
  a.researchVisa

/-- Source: Portaria 229/2021 [anexo] art. 22 n.º 1.2 (vigor 2025-03-11). Cases where the exemption may be granted: ages 6..17, diplomatic/special passports, non-profit event participants up to 25. -/
def mayBeExempted (a : VisaApplicant) : Bool :=
  decide (6 ≤ a.age ∧ a.age < 18) || a.diplomaticPassport || (a.nonProfitParticipant && decide (a.age ≤ 25))

/-- Source: Portaria 229/2021 [anexo] art. 22 n.º 1 (vigor 2025-03-11). Visa fee payable after exemptions (1.1 mandatory, 1.2 if granted, 1.3 EU-agreement exemption as input). -/
def visaPayable (k : VisaKind) (m : CouncilMeasure) (a : VisaApplicant)
    (optionalGranted euAgreementExempt : Bool) : Cents :=
  if mandatoryExempt a || (mayBeExempted a && optionalGranted) || euAgreementExempt then 0
  else visaFee k a.age m

def baseApplicant (age : Nat) : VisaApplicant :=
  ⟨age, false, false, false, false, none, false, false, false, false, false, false⟩

/-- Under the inclusive reading of «até aos 6 anos», a 6-year-old is exempt although 15 n.º 1 puts them in the € 45 bracket. -/
theorem seis_anos_isento :
    visaFee .uniform 6 .none = 4500 ∧ visaPayable .uniform .none (baseApplicant 6) false false = 0 := by
  decide

/-- Every child under 12 who would pay the reduced fee may be exempted under 1.2 a). -/
theorem reduced_bracket_optionally_exempt (age : Nat) (h : 6 ≤ age ∧ age < 12) :
    mayBeExempted (baseApplicant age) = true := by
  simp [mayBeExempted, baseApplicant]; omega

inductive OtherExemptAct
  | electronicTransmissionToNotary  -- n.º 2
  | whereaboutsRequest              -- n.º 3
  | officialRequestDiligence        -- n.º 4
  deriving DecidableEq, Repr

/-- Source: Portaria 229/2021 [anexo] art. 22 n.º 2-4 (vigor 2025-03-11). These acts carry no administrative fee. -/
def otherExemptFee (_a : OtherExemptAct) : Cents := 0

/-- Source: Portaria 229/2021 [anexo] art. 22 n.º 5 (vigor 2025-03-11). An applied exemption is properly recorded only if declared on the receipt with the express provision that grants it. -/
def exemptionRecordOk (declaredOnReceipt citesProvision : Bool) : Bool :=
  declaredOnReceipt && citesProvision

/-! ## Art. 24: revenue allocation (exact, units of 10⁻⁵ cent) -/

/-- Source: Portaria 229/2021 [anexo] art. 24 n.º 1 (vigor 1900-01-01). Civil-identification emoluments: 75 % IRN, 25 % FRI. -/
def civilIdSplit (x : Cents) : Int × Int := (scaled x 75000, scaled x 25000)

/-- Source: Portaria 229/2021 [anexo] art. 24 n.º 2 (vigor 1900-01-01). Passport amounts under art. 4: revenue of SEF and FRI after deducting the INCM amounts. -/
def passportNetRevenue (collected incm : Cents) : Cents := collected - incm

/-- Source: Portaria 229/2021 [anexo] art. 24 n.º 3 (vigor 1900-01-01). Digital-service amounts of art. 23 n.º 1: 70 % FRI, 30 % AMA. -/
def digitalServiceSplit (x : Cents) : Int × Int := (scaled x 70000, scaled x 30000)

theorem civilIdSplit_complete (x : Cents) :
    (civilIdSplit x).1 + (civilIdSplit x).2 = scaled x 100000 := by
  simp [civilIdSplit, scaled]; omega

theorem digitalServiceSplit_complete (x : Cents) :
    (digitalServiceSplit x).1 + (digitalServiceSplit x).2 = scaled x 100000 := by
  simp [digitalServiceSplit, scaled]; omega

end Law.Acts.Portaria_229_2021.P007
