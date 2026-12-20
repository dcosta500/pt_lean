import Law.Common

/-!
# Decreto-Lei n.º 128/2014 (regime do alojamento local), batch 007

## Articles formalized
Art. 4 (presumption of exploitation, rebuttal, hostels in propriedade horizontal, the 1000-registration duty to
deliberate), art. 6 (contents of the comunicação prévia com prazo, 10-day update/cessation/platform duties,
60/90-day opposition window and grounds, single review vistoria), art. 6-B (admissible uses per modality, condominium
prohibition by two thirds of permilagem, prospective effect), art. 8 (60/90-day vistoria), art. 9 (cancellation
grounds, condominium opposition by more than half of permilagem, ban of at most five years, 60-day agreement
procedure, emergency-contact deliberation), art. 11 (capacity, extra beds, concentration of apartments per building),
art. 13 (simplified fire-safety regime up to 10 utentes), art. 13-A (insurance, 75 000 EUR minimum, 3-day proof),
art. 15-A n.º 5 (reassessment at least every three years), art. 15-B (containment-area measures, protected transfers,
one-year suspension), art. 15-C (sustainable-growth requirements, pre-1951 exception), art. 20-A (30 % cap on the
additional condominium contribution), art. 21 n.os 4-5 (period of at least 30 days set by Turismo de Portugal),
art. 24 (accessory sanctions up to two years), art. 33 (transitional deadlines, art. 11 exemption), art. 35
(entry into force 90 days after publication).

## Modelling choices and readings
* Day periods are elapsed calendar days counted with `Date.toDays`; a period of `n` days after event `e` is met by an
  act on or before `e + n`. "Meses"/"anos" are counted with `addMonths` (day clamped to the month's length).
* Judgment facts (adequate conditions, "desconformidade", "prática reiterada e comprovada", "gravidade e culpa") are
  Bool inputs. The municipal regulation's choices (art. 15-B/15-C) are Bool inputs saying whether the municipality
  adopted each measure.
* Permilagem is in permil of the building (total 1000). Art. 6-B n.º 5 "maioria representativa de dois terços" is read
  as at least two thirds (3·v ≥ 2000); art. 9 n.º 2 "mais de metade" is strict (2·v > 1000).
* Art. 11 n.º 2 is applied literally to modalities a) to d) of art. 3 n.º 1, hostels included. Whether the
  convertible/extra beds of n.º 3 add to the n.º 2 capacity is not said: `capacityStrict` (they do not) and
  `capacityWithExtraBeds` (they do, fixed beds = 2 per room). Under the strict reading the 27-utente limit of n.º 1 can
  never bind (`art11_guestCap_never_binds_strict`); under the other it can (`art11_guestCap_binds_withExtraBeds`).
* Art. 11 n.º 6 aggregates family/common-partner registrations "para o cálculo de exploração referido no n.º 2", but
  the only exploitation count is in n.º 4. Both readings are modelled (`concentrationCountLiteral`,
  `concentrationCountCorrected`); see findings.
* Art. 13-A n.º 6 makes missing insurance under "n.os 2 e 4" a cancellation ground; n.º 4 is the portaria and the
  fire insurance is n.º 5. Not reported as a finding: art. 9 n.º 1 d) ("inexistência do seguro obrigatório válido")
  covers any mandatory insurance, so `insuranceCancellationGround` includes the n.º 5 insurance.
* Art. 13-A n.º 7: the proof must be supplied within three days of the municipality's request.
* Art. 33: the 30-day periods and the five-year hostel period run from entry into force (art. 35); all have expired
  (computed dates below). n.º 5 (art. 11 does not apply to establishments registered before entry into force) remains.

## Findings
* `art11_n6_crossref_readings_differ`: art. 11 n.º 6 «Para o cálculo de exploração referido no n.º
  2» cites n.º 2, which is the capacity rule («multiplicação do número de quartos por dois») and has
  no exploitation count; the only exploitation count of the article is in n.º 4 («É vedada a
  exploração, pelo mesmo proprietário ou titular de exploração, de mais de nove estabelecimentos»).
  The republication in DL 76/2024 (anexo) has the same sentence in n.º 6. The literal effect, that
  registrations of spouse, descendants, ascendants and companies with common partners are not added
  to the n.º 4 count, is the rejected reading: n.º 6 would then have no object.
  `art11_n6_crossref_readings_differ` shows the difference in the case of 9 apartments plus one in
  the spouse's name in a building of 10 fractions.
* `art4_n6_threshold_gap`: depends on the reading. Art. 4 n.º 6 puts the duty on the «municípios com
  mais de 1000 estabelecimentos de alojamento local registados» and counts the 12 months «da data em
  que o município atinja os 1000 registos».
  - «mais de 1000» is strict and «atinja os 1000» is the 1000th registration: at exactly 1000 the
    period runs and there is no duty, and if the 1001st registration comes more than 12 months after
    the 1000th, the duty arises after its deadline;
  - «atinja os 1000 registos» is the moment when the municipality passes the threshold of the same
    number: the period starts with the duty. No defect.

## Left out
Art. 4 n.os 1, 5, 7 (definition, power, ombudsman tasks); art. 6 n.os 6-8 (criminal reference, automatic forwarding);
art. 6-B n.os 1-2 (municipal definition of valid uses: an input); art. 8 n.º 2, art. 9 n.os 4-7, 9, 11; art. 11 n.os
5 (power), 7 (data rights); art. 13 n.os 1, 3; art. 13-A n.os 1-4; art. 15-A n.os 1-4, 6-7; art. 21 n.os 1-3
(competence). Art. 14 (hostels) and art. 3 n.º 7 (max three units in 'quartos') are not in this batch.
-/

namespace Law.Acts.DL_128_2014.P007

open Law

/-! ## Shared helpers -/

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- An act on `act` is within `n` calendar days after `event`. -/
def withinDays (event act : Date) (n : Nat) : Bool := act.toDays ≤ event.toDays + n

/-- Modalities of art. 3 n.º 1 a) to d). -/
inductive Modality | moradia | apartamento | hospedagem | quartos
  deriving DecidableEq, Repr

/-! ## Art. 4 -/

structure PresumptionFacts where
  /-- n.º 2 a): advertised, made available or intermediated as tourist or temporary accommodation -/
  advertisedAsTouristOrTemporary : Bool
  /-- n.º 2 b): furnished and equipped -/
  furnishedEquipped : Bool
  /-- n.º 2 b): complementary services (e.g. cleaning) offered to the general public besides sleeping -/
  complementaryServicesToPublic : Bool
  /-- n.º 2 b): length of the periods offered, in days -/
  periodDays : Nat
  /-- n.º 3: a duly registered urban lease contract is presented -/
  registeredLeaseShown : Bool
  /-- n.º 3: other rebuttal "nos termos gerais de direito" (judgment) -/
  otherRebuttal : Bool

/-- Source: DL 128/2014 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Presumption of exploitation and intermediation of
alojamento local: a) advertising, or b) furnished + complementary services for periods under 30 days. -/
def presumedAL (f : PresumptionFacts) : Bool :=
  f.advertisedAsTouristOrTemporary ||
    (f.furnishedEquipped && f.complementaryServicesToPublic && decide (f.periodDays < 30))

/-- Source: DL 128/2014 [decreto] art. 4 n.º 3 (vigor 1900-01-01). The presumption holds unless rebutted, notably by a
registered lease. -/
def deemedAL (f : PresumptionFacts) : Bool :=
  presumedAL f && !(f.registeredLeaseShown || f.otherRebuttal)

theorem art4_registeredLease_rebuts (f : PresumptionFacts) (h : f.registeredLeaseShown = true) :
    deemedAL f = false := by
  simp [deemedAL, h]

/-- b) never triggers for periods of 30 days or more, whatever services are offered. -/
theorem art4_b_needs_short_period (f : PresumptionFacts) (ha : f.advertisedAsTouristOrTemporary = false)
    (hp : 30 ≤ f.periodDays) : presumedAL f = false := by
  have : ¬ f.periodDays < 30 := by omega
  simp [presumedAL, ha, this]

/-- Source: DL 128/2014 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Hostels in horizontal property where housing
coexists need the condominium's authorisation. -/
def hostelInstallationAllowed (horizontalProperty housingCoexists condominiumAuthorised : Bool) : Bool :=
  !(horizontalProperty && housingCoexists) || condominiumAuthorised

/-- Source: DL 128/2014 [decreto] art. 4 n.º 6 (vigor 1900-01-01). The assembleia municipal must deliberate when the
municipality has more than 1000 registered establishments. -/
def mustDeliberateOnRegulation (registered : Nat) : Bool := decide (registered > 1000)

/-- Source: DL 128/2014 [decreto] art. 4 n.º 6 (vigor 1900-01-01). Deadline: 12 months counted from the date the
municipality reaches 1000 registrations. -/
def deliberationDeadline (reached1000 : Date) : Date := addMonths reached1000 12

/-- Source: DL 128/2014 [decreto] art. 4 n.º 6 (vigor 1900-01-01). Deliberation made in time. -/
def deliberatedInTime (reached1000 deliberation : Date) : Bool :=
  decide (deliberation ≤ deliberationDeadline reached1000)

/-- Finding that depends on the reading: if «atinja os 1000» is the 1000th registration, at exactly
1000 the period runs without a duty, and a duty that arises with a 1001st registration after the
deadline is already late. No defect if the period starts when the threshold is passed. -/
theorem art4_n6_threshold_gap :
    mustDeliberateOnRegulation 1000 = false ∧
    (let reached := (⟨2020, 1, 15⟩ : Date); let crossed := (⟨2021, 6, 1⟩ : Date)
      deliberatedInTime reached crossed = false) := by
  decide

/-! ## Art. 6 -/

structure CommunicationContents where
  -- n.º 1
  useTitle : Bool
  holderIdentification : Bool
  holderAddress : Bool
  establishmentNameAddress : Bool
  capacity : Bool
  openingDate : Bool
  emergencyContact : Bool
  -- n.º 2
  holderIdOrCommercialCert : Bool
  responsibilityStatement : Bool
  /-- the applicant owns the property (c) applies) -/
  applicantIsOwner : Bool
  cadernetaPredial : Bool
  /-- lease or other title legitimating the holder (d), when not the owner -/
  legitimatingTitle : Bool
  /-- the title already contains the authorisation for accommodation services -/
  titleContainsAuthorisation : Bool
  separateAuthorisation : Bool
  activityDeclaration : Bool
  isHostelInHorizontalProperty : Bool
  condominiumMinutes : Bool
  modalityStated : Bool
  /-- n.º 8: documents held by the Administration, with consent to fetch them, count as supplied -/
  consentToFetchHeldDocs : Bool
  heldByAdministration : Bool

/-- Source: DL 128/2014 [decreto] art. 6 n.os 1, 2 e 8 (vigor 2024-11-01). The communication is correctly instructed
(otherwise art. 6 n.º 9 a) is a ground of opposition). Documents held by the Administration are dispensed when the
holder consents (n.º 8); this is applied to the n.º 2 documents c) and e) as the ones held by public services. -/
def correctlyInstructed (c : CommunicationContents) : Bool :=
  let dispensed := c.consentToFetchHeldDocs && c.heldByAdministration
  c.useTitle && c.holderIdentification && c.holderAddress && c.establishmentNameAddress && c.capacity &&
  c.openingDate && c.emergencyContact &&
  c.holderIdOrCommercialCert && c.responsibilityStatement &&
  (!c.applicantIsOwner || c.cadernetaPredial || dispensed) &&
  (c.applicantIsOwner || (c.legitimatingTitle && (c.titleContainsAuthorisation || c.separateAuthorisation))) &&
  (c.activityDeclaration || dispensed) &&
  (!c.isHostelInHorizontalProperty || c.condominiumMinutes) &&
  c.modalityStated

inductive HolderDuty
  | updateData      -- n.º 3
  | cessation       -- n.º 4
  | notifyPlatforms -- n.º 5
  deriving DecidableEq, Repr

/-- Source: DL 128/2014 [decreto] art. 6 n.os 3, 4 e 5 (vigor 2024-11-01). Each holder duty (update of data,
communication of cessation, notice of cancellation/interdiction to booking platforms) has 10 days from the event. -/
def holderDutyDays : HolderDuty → Nat
  | .updateData => 10
  | .cessation => 10
  | .notifyPlatforms => 10

def holderDutyMet (d : HolderDuty) (event act : Date) : Bool := withinDays event act (holderDutyDays d)

inductive OppositionGround
  | incorrectInstruction        -- a)
  | cancellationPeriodRunning   -- b)
  | municipalRestrictionOrUse   -- c)
  | nonConformity               -- d)
  deriving DecidableEq, Repr

/-- Source: DL 128/2014 [decreto] art. 6 n.º 9 (vigor 2024-11-01). Opposition window: 90 days in containment areas,
60 otherwise, from submission. -/
def oppositionWindowDays (containmentArea : Bool) : Nat := if containmentArea then 90 else 60

/-- Source: DL 128/2014 [decreto] art. 6 n.os 9 e 10 (vigor 2024-11-01). An opposition is effective (and blocks the
registration number) if made within the window on one of the listed grounds. -/
def oppositionEffective (submitted decided : Date) (containmentArea : Bool)
    (ground : Option OppositionGround) : Bool :=
  ground.isSome && withinDays submitted decided (oppositionWindowDays containmentArea)

/-- Source: DL 128/2014 [decreto] art. 6 n.os 7 e 10 (vigor 2024-11-01). The registration number is assigned when no
effective opposition was made. -/
def registrationAssigned (opposition : Option (Date × Option OppositionGround)) (submitted : Date)
    (containmentArea : Bool) : Bool :=
  match opposition with
  | none => true
  | some (d, g) => !oppositionEffective submitted d containmentArea g

/-- An opposition after the window never blocks registration. -/
theorem art6_late_opposition_ineffective (s d : Date) (c : Bool) (g : Option OppositionGround)
    (h : s.toDays + oppositionWindowDays c < d.toDays) : oppositionEffective s d c g = false := by
  have : ¬ d.toDays ≤ s.toDays + oppositionWindowDays c := by omega
  simp [oppositionEffective, withinDays, this]

/-- Source: DL 128/2014 [decreto] art. 6 n.º 11 (vigor 2024-11-01). A review vistoria may be requested only once, at
the applicant's cost. -/
def mayRequestReviewVistoria (previousRequests : Nat) : Bool := previousRequests == 0

/-! ## Art. 6-B -/

inductive Use | habitational | nonHabitational
  deriving DecidableEq, Repr

/-- Source: DL 128/2014 [decreto] art. 6-B n.º 3 (vigor 2024-11-01). Constraints on admissible uses: 'quartos' only
habitational; moradia/apartamento non-habitational only if the DL requirements are met; hospedagem non-habitational
only if the câmara so provides. `validUnderMunicipalRules` is the n.os 1-2 municipal definition. -/
def useAdmissible (m : Modality) (u : Use) (validUnderMunicipalRules dlRequirementsMet
    municipalityProvidesOtherUse : Bool) : Bool :=
  validUnderMunicipalRules &&
  match m, u with
  | _, .habitational => true
  | .quartos, .nonHabitational => false
  | .moradia, .nonHabitational | .apartamento, .nonHabitational => dlRequirementsMet
  | .hospedagem, .nonHabitational => municipalityProvidesOtherUse

/-- Source: DL 128/2014 [decreto] art. 6-B n.º 5 (vigor 2024-11-01). A condominium deliberation prohibiting AL needs
two thirds of the permilagem (at least 2000/3 permil). -/
def prohibitionDeliberationPasses (permilInFavour : Nat) : Bool := decide (3 * permilInFavour ≥ 2000)

/-- Source: DL 128/2014 [decreto] art. 6-B n.os 4 e 5 (vigor 2024-11-01). AL in an autonomous fraction is not a
different use unless prohibited by the title, the condominium regulation or a later deliberation; a later
deliberation applies only to registration requests submitted after it. -/
def alProhibitedInFraction (prohibitedByTitleOrRegulation : Bool)
    (laterDeliberation : Option (Date × Nat)) (request : Date) : Bool :=
  prohibitedByTitleOrRegulation ||
  match laterDeliberation with
  | none => false
  | some (d, permil) => prohibitionDeliberationPasses permil && decide (d < request)

theorem art6B_prospective (d r : Date) (p : Nat) (h : ¬ d < r) :
    alProhibitedInFraction false (some (d, p)) r = false := by
  simp [alProhibitedInFraction, h]

/-! ## Art. 8 -/

/-- Source: DL 128/2014 [decreto] art. 8 n.º 1 (vigor 2024-11-01). The municipality's vistoria is due within 90 days
(containment area) or 60 days (otherwise) after submission. -/
def vistoriaDays (containmentArea : Bool) : Nat := if containmentArea then 90 else 60

theorem art8_matches_art6_window (c : Bool) : vistoriaDays c = oppositionWindowDays c := by
  cases c <;> rfl

/-! ## Art. 9 -/

structure CancellationFacts where
  /-- a) -/
  registryNonconformity : Bool
  /-- b) new AL in a containment area after its definition -/
  newInContainmentAfterDefinition : Bool
  /-- c) violation of arts. 11 to 17 -/
  violatesArts11to17 : Bool
  /-- d) -/
  noValidMandatoryInsurance : Bool
  insuranceProofNotSent : Bool
  /-- e) repeated proven disturbance, and no agreement closing the procedure under n.º 12 -/
  repeatedDisturbance : Bool
  agreementArchived : Bool
  /-- f) -/
  inContainmentArea : Bool
  permanentLeaseWithin2YearsBefore : Bool
  violatesMunicipalRegulation : Bool
  /-- prior hearing (audiência prévia) held -/
  priorHearing : Bool

/-- Source: DL 128/2014 [decreto] art. 9 n.º 1 (vigor 2024-11-01). Grounds on which the presidente da câmara may
cancel the registration, after prior hearing. -/
def mayCancel (f : CancellationFacts) : Bool :=
  f.priorHearing &&
  (f.registryNonconformity || f.newInContainmentAfterDefinition || f.violatesArts11to17 ||
   f.noValidMandatoryInsurance || f.insuranceProofNotSent ||
   (f.repeatedDisturbance && !f.agreementArchived) ||
   (f.inContainmentArea && f.permanentLeaseWithin2YearsBefore && f.violatesMunicipalRegulation))

/-- Source: DL 128/2014 [decreto] art. 9 n.º 2 (vigor 2024-11-01). Condominium opposition needs a reasoned
deliberation by more than half of the permilagem. -/
def condominiumOppositionPasses (reasoned : Bool) (permilInFavour : Nat) : Bool :=
  reasoned && decide (2 * permilInFavour > 1000)

/-- Every deliberation reaching the art. 6-B n.º 5 two-thirds also reaches the art. 9 n.º 2 majority. -/
theorem art6B_majority_implies_art9 (p : Nat) (h : prohibitionDeliberationPasses p = true) :
    condominiumOppositionPasses true p = true := by
  simp [prohibitionDeliberationPasses, condominiumOppositionPasses] at *
  omega

/-- Source: DL 128/2014 [decreto] art. 9 n.º 8 b) (vigor 2024-11-01). After cancellation following the condominium
opposition, the ban on AL in the property is fixed in the decision and cannot exceed five years (in months). -/
def banPeriodValid (months : Nat) : Bool := decide (months ≤ 5 * 12)

/-- Source: DL 128/2014 [decreto] art. 9 n.º 10 (vigor 2024-11-01). Emergency-phone requirement: majority of votes
representing invested capital (in permil). -/
def emergencyContactDeliberationPasses (permilCapital : Nat) : Bool := decide (2 * permilCapital > 1000)

/-- Source: DL 128/2014 [decreto] art. 9 n.º 13 (vigor 2024-11-01). The n.º 12 agreement procedure must end with a
final report within 60 days. -/
def agreementProcedureInTime (start finalReport : Date) : Bool := withinDays start finalReport 60

/-! ## Art. 11 -/

/-- Source: DL 128/2014 [decreto] art. 11 n.º 1 (vigor 2024-11-01). General ceiling: 9 rooms and 27 utentes, except
'quartos' and hostels. -/
def withinGeneralCeiling (m : Modality) (isHostel : Bool) (rooms guests : Nat) : Bool :=
  m == .quartos || isHostel || (decide (rooms ≤ 9) && decide (guests ≤ 27))

/-- Source: DL 128/2014 [decreto] art. 11 n.º 2 (vigor 2024-11-01). Capacity = 2 per room, plus 2 in the living room
for 'apartamentos' and 'moradias'. -/
def capacityStrict (m : Modality) (rooms : Nat) : Nat :=
  2 * rooms + (if m == .apartamento || m == .moradia then 2 else 0)

/-- Source: DL 128/2014 [decreto] art. 11 n.º 3 (vigor 2024-11-01). Convertible/extra beds may not exceed 50 % of
fixed beds. -/
def extraBedsAllowed (fixedBeds extraBeds : Nat) : Bool := decide (2 * extraBeds ≤ fixedBeds)

/-- Alternative reading: extra beds (at most half of the 2-per-room fixed beds) add to the n.º 2 capacity. -/
def capacityWithExtraBeds (m : Modality) (rooms : Nat) : Nat := capacityStrict m rooms + rooms

/-- Source: DL 128/2014 [decreto] art. 11 n.os 1 e 2 (vigor 2024-11-01). Capacity check under the strict reading. -/
def capacityOk (m : Modality) (isHostel : Bool) (rooms guests : Nat) : Bool :=
  withinGeneralCeiling m isHostel rooms guests && decide (guests ≤ capacityStrict m rooms)

theorem art11_guestCap_never_binds_strict (m : Modality) (rooms : Nat) (h : rooms ≤ 9) :
    capacityStrict m rooms ≤ 20 := by
  unfold capacityStrict; split <;> omega

theorem art11_guestCap_binds_withExtraBeds :
    capacityWithExtraBeds .apartamento 9 = 29 ∧ 29 > 27 := by decide

/-- Source: DL 128/2014 [decreto] art. 11 n.º 4 (vigor 2024-11-01). One owner/holder may not run more than nine
apartments in a building if they exceed 75 % of its fractions. -/
def concentrationBarred (count fractions : Nat) : Bool :=
  decide (count > 9) && decide (count * 100 > 75 * fractions)

/-- Source: DL 128/2014 [decreto] art. 11 n.º 6 (vigor 2024-11-01). Corrected reading: the n.º 4 count adds
apartments registered to spouse, descendants, ascendants and companies with common partners. -/
def concentrationCountCorrected (own family commonPartnerCompanies : Nat) : Nat :=
  own + family + commonPartnerCompanies

/-- Literal reading of art. 11 n.º 6 (aggregation tied to n.º 2, which has no count): only own registrations. -/
def concentrationCountLiteral (own _family _commonPartnerCompanies : Nat) : Nat := own

theorem art11_n6_crossref_readings_differ :
    concentrationBarred (concentrationCountLiteral 9 1 0) 10 = false ∧
    concentrationBarred (concentrationCountCorrected 9 1 0) 10 = true := by decide

/-- Nine apartments are never barred, whatever the building. -/
theorem art11_nine_never_barred (f : Nat) : concentrationBarred 9 f = false := by
  simp [concentrationBarred]

/-- Source: DL 128/2014 [decreto] art. 11 n.º 5 (vigor 2024-11-01). Turismo de Portugal may inspect when more than nine
AL establishments exist in the same building. -/
def tdpMayInspectBuilding (alInBuilding : Nat) : Bool := decide (alInBuilding > 9)

/-! ## Art. 13 -/

/-- Source: DL 128/2014 [decreto] art. 13 n.os 1 e 2 (vigor 2018-10-21). Full fire-safety regime (DL 220/2008)
applies above 10 utentes; up to 10, extinguisher + blanket, first aid and the 112 notice suffice. -/
def fireSafetyOk (capacity : Nat) (fullRegimeMet extinguisherAndBlanket firstAid notice112 : Bool) : Bool :=
  if capacity ≤ 10 then extinguisherAndBlanket && firstAid && notice112 else fullRegimeMet

/-- With the art. 11 n.º 2 capacity, an apartment or moradia is in the simplified regime iff it has at most 4 rooms. -/
theorem art13_simplified_iff_rooms (rooms : Nat) :
    capacityStrict .apartamento rooms ≤ 10 ↔ rooms ≤ 4 := by
  simp [capacityStrict]; omega

/-! ## Art. 13-A -/

/-- Source: DL 128/2014 [decreto] art. 13-A n.º 3 (vigor 2024-11-01). Minimum capital of the liability insurance:
75 000 EUR per claim (in cents). -/
def minInsuredCapital : Cents := 7500000

structure InsuranceFacts where
  liabilityCapitalPerClaim : Cents
  liabilityValid : Bool
  inHorizontalProperty : Bool
  fireInsuranceValid : Bool
  /-- date the municipality requested proof (n.º 7), if any, and date proof was supplied -/
  proofRequested : Option Date
  proofSupplied : Option Date

/-- Source: DL 128/2014 [decreto] art. 13-A n.os 2, 3, 5, 6 e 7 (vigor 2024-11-01). Cancellation ground: missing valid
liability insurance of at least 75 000 EUR, missing fire insurance in horizontal property, or proof not supplied
within three days of the request. -/
def insuranceCancellationGround (f : InsuranceFacts) : Bool :=
  !f.liabilityValid || decide (f.liabilityCapitalPerClaim < minInsuredCapital) ||
  (f.inHorizontalProperty && !f.fireInsuranceValid) ||
  match f.proofRequested, f.proofSupplied with
  | some r, some s => !withinDays r s 3
  | some _, none => true
  | none, _ => false

/-! ## Art. 15-A, 15-B, 15-C -/

/-- Source: DL 128/2014 [decreto] art. 15-A n.º 5 (vigor 2024-11-01). Containment and sustainable-growth areas must be
reassessed at least every three years. -/
def reassessmentOverdue (lastAssessment today : Date) : Bool :=
  decide (addMonths lastAssessment 36 < today)

/-- Source: DL 128/2014 [decreto] art. 15-B n.º 1 a) e art. 15-C n.º 2 a) (vigor 2024-11-01). Where the municipality
adopted the measure, no new registration for a unit leased for housing in the two years before registration. -/
def blockedByRecentHousingLease (measureAdopted : Bool) (leaseEnd : Option Date) (registration : Date) : Bool :=
  measureAdopted &&
  match leaseEnd with
  | none => false
  | some e => decide (registration ≤ addMonths e 24)

inductive TransferKind
  | succession | gratuitousToFamily | divorceOrSeparation | other
  deriving DecidableEq, Repr

/-- Source: DL 128/2014 [decreto] art. 15-B n.º 1 e) (vigor 2024-11-01). Municipal limits on transferring new
registration numbers (moradia/apartamento) cannot affect succession, gratuitous transfer to spouse/partner,
descendants or ascendants, or divorce/separation/dissolution. -/
def transferMayBeLimited (m : Modality) (k : TransferKind) (limitAdopted : Bool) : Bool :=
  limitAdopted && (m == .moradia || m == .apartamento) && k == .other

/-- Source: DL 128/2014 [decreto] art. 15-B n.º 2 (vigor 2024-11-01). Suspension of new registrations pending the
regulation: at most one year. -/
def suspensionValid (start finish : Date) : Bool := decide (finish ≤ addMonths start 12)

structure SustainableGrowthFacts where
  leaseMeasure : Bool
  recentHousingLease : Bool
  conservationMeasure : Bool
  conservationAverageOrBetter : Bool
  energyMeasure : Bool
  /-- certified energy class equal to or above D -/
  energyAtLeastD : Bool
  housingShareMeasure : Bool
  housingShareMaintained : Bool
  /-- n.º 3: the regulation exempts buildings before 1951 -/
  pre1951ExceptionAdopted : Bool
  buildingYear : Nat

/-- Source: DL 128/2014 [decreto] art. 15-C n.os 2 e 3 (vigor 2024-11-01). Additional municipal requirements in
sustainable-growth areas, with the optional exception for buildings prior to 1951. -/
def sustainableGrowthOk (f : SustainableGrowthFacts) : Bool :=
  (f.pre1951ExceptionAdopted && decide (f.buildingYear < 1951)) ||
  ((!f.leaseMeasure || !f.recentHousingLease) &&
   (!f.conservationMeasure || f.conservationAverageOrBetter) &&
   (!f.energyMeasure || f.energyAtLeastD) &&
   (!f.housingShareMeasure || f.housingShareMaintained))

/-! ## Art. 20-A -/

/-- Source: DL 128/2014 [decreto] art. 20-A (vigor 2018-10-21). Additional condominium contribution capped at 30 % of
the annual quota (30 % = 30000 milli-percent), deliberated under art. 1424 CC. -/
def additionalContributionValid (annualQuota contribution : Cents) (deliberatedArt1424 : Bool) : Bool :=
  deliberatedArt1424 && decide (0 ≤ contribution) && decide (contribution * 100000 ≤ scaled annualQuota 30000)

/-! ## Art. 21 -/

/-- Source: DL 128/2014 [decreto] art. 21 n.º 4 (vigor 2024-11-01). Turismo de Portugal fixes a period of at least 30
days (extendable) to start the tourist-use authorisation process. -/
def compliancePeriodValid (days : Nat) : Bool := decide (30 ≤ days)

/-- Source: DL 128/2014 [decreto] art. 21 n.º 5 (vigor 2024-11-01). If the period (with extensions) ends without the
process started, TdP informs ASAE, the câmara and AT. -/
def mustInformAuthorities (fixedAt : Date) (days extension : Nat) (processStarted : Option Date) (today : Date) :
    Bool :=
  let deadline := fixedAt.toDays + days + extension
  decide (deadline < today.toDays) &&
  match processStarted with
  | none => true
  | some s => decide (deadline < s.toDays)

/-! ## Art. 24 -/

inductive AccessorySanction
  | seizure
  | suspension (months : Nat)
  | closure (months : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 128/2014 [decreto] art. 24 (vigor 1900-01-01). Suspension and closure at most two years; applied
according to gravity and fault (judgment input). -/
def accessorySanctionValid (justifiedByGravityAndFault : Bool) : AccessorySanction → Bool
  | .seizure => justifiedByGravityAndFault
  | .suspension n => justifiedByGravityAndFault && decide (n ≤ 24)
  | .closure n => justifiedByGravityAndFault && decide (n ≤ 24)

/-! ## Art. 35 and art. 33 -/

def publication : Date := ⟨2014, 8, 29⟩

/-- Source: DL 128/2014 [decreto] art. 35 (vigor 1900-01-01). Entry into force 90 days after publication
(DR 2014-08-29). -/
def entryIntoForce : Date := publication.addDays 90

theorem entryIntoForce_date : entryIntoForce = ⟨2014, 11, 27⟩ := by decide +kernel

/-- Source: DL 128/2014 [decreto] art. 33 n.os 1 e 4 (vigor 2015-06-22). 30-day transitional deadlines (registration
number available; pre-existing holders file the art. 6 n.º 2 e) declaration). -/
def transitional30DayDeadline : Date := entryIntoForce.addDays 30

/-- Source: DL 128/2014 [decreto] art. 33 n.º 6 (vigor 2015-06-22). Pre-existing 'hostels' had five years from entry
into force to conform to art. 14. -/
def hostelConformityDeadline : Date := addMonths entryIntoForce 60

theorem art33_deadlines_expired :
    transitional30DayDeadline = ⟨2014, 12, 27⟩ ∧ hostelConformityDeadline = ⟨2019, 11, 27⟩ ∧
    hostelConformityDeadline < snapshot := by decide +kernel

/-- Source: DL 128/2014 [decreto] art. 33 n.º 5 (vigor 2015-06-22). Art. 11 does not apply to establishments
registered before entry into force (Portaria 517/2008) or registered under art. 75 n.º 4 DL 39/2008. -/
def art11Applies (registeredUnderOldRegime registeredUnderArt75DL39 : Bool) : Bool :=
  !(registeredUnderOldRegime || registeredUnderArt75DL39)

/-- Source: DL 128/2014 [decreto] art. 33 n.º 5 (vigor 2015-06-22). Capacity check taking the transitional exemption
into account. -/
def capacityOkTransitional (old art75 : Bool) (m : Modality) (isHostel : Bool) (rooms guests : Nat) : Bool :=
  !art11Applies old art75 || capacityOk m isHostel rooms guests

end Law.Acts.DL_128_2014.P007
