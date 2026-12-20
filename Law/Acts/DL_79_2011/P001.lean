import Law.Common

/-!
# DL 79/2011, annexes: intra-Community trade in bovines, swine, embryos and equidae (conditions, records, coimas)

## Articles formalized
* `[anexo]` (bovines and swine): arts. 4, 5, 9, 10, 11, 14, 15, 16, 20, 25, 26, 27.
* `[anexo9]` (embryos): arts. 11, 16, 17, 18.
* `[anexo10]` (equidae): arts. 6, 8, 9, 10, 11, 12, 15, 17.

## Modelling choices and readings
* Facts that the statute leaves to an authority or to other articles outside this batch (arts. 6, 7, 8, 12, 13 of the
  bovine/swine annex, the Community lists, "motivo", test results) are named `Bool` inputs.
* "N dias a contar de X" is read nominally: the last day is `X + N` days (`Date.addDays`); "N meses/anos" uses
  calendar months (`addMonths`, day clamped to the month length). Day counting rules of the CPA/CC are not applied.
  A period "durante N dias antes de" is read as `>= N` elapsed days.
* Art. 4 n.º 2 a) and b) of the bovine annex: the clinical exam may be absent only when art. 20 n.º 8 (nationwide
  surveillance network) waives it (`clinicalWaived`); the identity check is never waived. If an exam was nevertheless
  done it must satisfy a) and b).
* Art. 9 n.º 2: the cultural/sporting-event exception is read as excluding the animal from the whole category.
* Art. 10 n.º 1 e), f), i) speak of "efectivo bovino" and are applied to bovines only; g), h) are applied to both species.
  Items i) is encoded in its literal reading and in a reading aligned with f) (`BrucReading`); art. 10 n.º 6
  "tuberculose ou leucose" likewise has a literal (disjunctive) and a strict (conjunctive) reading.
* Coimas: attempt and negligence each halve the limits, once (not cumulatively). Art. 26/17 n.º 2: in the Autonomous
  Regions the whole product is the Regions' own revenue. Money is in `Cents`, shares in units of 10^-5 cent (`scaled`).
* Equidae art. 8: n.º 8 (all susceptible animals eliminated + disinfection: 30 days, anthrax 15) is read as replacing
  the minima of n.º 1 to 7 in that case; otherwise n.º 8 would be meaningless next to the six-month minima.
* Equidae art. 12 n.º 3: "último dia útil antes do embarque" uses Monday-Friday minus a holiday predicate.
* The authority-allocation rules (who decides coimas, DGV duties to keep lists, art. 20 n.º 1, 7, art. 14 n.º 4, 6,
  art. 9 anexo10 n.º 5, art. 11 anexo9 n.º 2) have no decidable content beyond what is encoded; only n.º 1/5 of art. 20 and n.º 3/5 of art. 14
  have decision rules.

## Findings
* `Law.Acts.DL_79_2011.P001.notIndemne_has_no_infected_part` / `notIndemne_cannot_expedite`: the
  definition of anexo10 art. 9 n.º 1 is inverted. It calls «estado não indemne de peste equina» the
  state where, «por ausência de qualquer evidência clínica, serológica ou epidemiológica», the
  disease was not found in two years and nobody was vaccinated in 12 months, which describes a state
  that is free of it; n.º 3 defines the infected part by the opposite facts. It is not claimed that
  n.os 2 and 3 are without effect: the theorems only show what the definition gives to the letter,
  and with the «não» taken out of n.º 1 both numbers have an object.
* `Law.Acts.DL_79_2011.P001.literal_i_excludes_young_uncastrated`: depends on the reading. Anexo
  art. 10 n.º 1 i) asks for animals to «Ser provenientes de um efectivo bovino indemne de brucelose
  e ter mais de 12 meses de idade, no caso dos animais não castrados».
  - literal: the age is a requirement, so no uncastrated animal up to 12 months can be traded,
    although a) and e) have rules for younger ones («caso tenham menos de 30 dias», «se tiverem mais
    de seis semanas»);
  - aligned with f) and g), where the 12 months say to which animals the rule applies: i) asks only
    for the origin in a brucellosis-free herd. No defect.
  `brucReadings_differ` compares them.

## Left out
Cross-referenced arts. not in the batch; content of Community lists; the tests of Annex B; the competence rules (n.º 4 of arts. 25, 16).
-/

namespace Law.Acts.DL_79_2011.P001

open Law

/-! ## Helpers -/

inductive Species | bovine | swine deriving DecidableEq, Repr

/-- Calendar-month addition, clamping the day to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- The three-year retention period used by several articles (36 months). -/
def retentionMonths : Nat := 36

/-- Last working day strictly before `t` (Mon-Fri, not a holiday); `fuel` bounds the backwards search. -/
def prevWorkingDay (hol : Date → Bool) : Nat → Nat → Date
  | n, 0 => Date.ofDays n
  | n, f + 1 =>
    let d := Date.ofDays n
    if d.weekday < 5 && !hol d then d else prevWorkingDay hol (n - 1) f

def lastWorkingDayBefore (hol : Date → Bool) (t : Date) : Date := prevWorkingDay hol (t.toDays - 1) 30

/-! ## Anexo (bovines and swine), Chapter II -/

/-- Facts about a consignment of bovines/swine to be dispatched to another Member State. -/
structure Expedition where
  identityCheckHoursBefore : Nat
  identityCheckerDesignatedByDGV : Bool
  /-- `none`: no clinical exam was done. -/
  clinicalExamHoursBefore : Option Nat
  clinicalExaminerDesignatedByDGV : Bool
  noClinicalSign : Bool
  originFreeOfSanitaryRestriction : Bool
  identifiedAsRequired : Bool
  satisfiesArt5 : Bool
  satisfiesArt6 : Bool
  /-- The remaining conditions of the regulation (n.º 1), outside this batch. -/
  otherRegulationConditions : Bool

/-- Source: DL 79/2011 [anexo] art. 4 n.º 2 a) b) c) d) e) (vigor 1900-01-01). Conditions for bovines/swine to be dispatched: identity check and clinical exam by the DGV-designated official vet within 24 h before departure (n.º 3), no clinical sign, unrestricted origin, identification, arts. 5 and 6; `clinicalWaived` is the art. 20 n.º 8 waiver. -/
def mayBeExpedited (clinicalWaived : Bool) (e : Expedition) : Bool :=
  e.identityCheckHoursBefore ≤ 24 && e.identityCheckerDesignatedByDGV &&
  (match e.clinicalExamHoursBefore with
   | some h => h ≤ 24 && e.clinicalExaminerDesignatedByDGV && e.noClinicalSign
   | none => clinicalWaived) &&
  e.originFreeOfSanitaryRestriction && e.identifiedAsRequired && e.satisfiesArt5 && e.satisfiesArt6 &&
  e.otherRegulationConditions

/-- Source: DL 79/2011 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Only animals satisfying the regulation may be dispatched: dispatch is lawful iff `mayBeExpedited`. -/
def dispatchLawful (clinicalWaived : Bool) (e : Expedition) : Bool := mayBeExpedited clinicalWaived e

/-- A health certificate (art. 5 n.º 3-4). -/
structure HealthCertificate where
  singleSheetOrIntegratedSet : Bool
  hasSerialNumber : Bool
  inspectionDate : Date
  issueDate : Date
  inOfficialLanguageOfDestination : Bool

/-- Source: DL 79/2011 [anexo] art. 5 n.º 4 a) b) c) d) (vigor 1900-01-01). Form of the certificate: single/integrated sheets, serial number, issued on the day of the inspection, in a language of the destination country. -/
def certificateFormOk (c : HealthCertificate) : Bool :=
  c.singleSheetOrIntegratedSet && c.hasSerialNumber && c.issueDate == c.inspectionDate &&
  c.inOfficialLanguageOfDestination

/-- Source: DL 79/2011 [anexo] art. 5 n.º 4 d) (vigor 1900-01-01). Valid for 10 days from the inspection date (last day = inspection + 10 days, nominal count). -/
def certificateValidOn (c : HealthCertificate) (day : Date) : Bool :=
  decide (c.inspectionDate ≤ day) && decide (day ≤ c.inspectionDate.addDays 10)

/-- Facts about the transit of a consignment. -/
structure Transit where
  contactWithDifferentStatusArtiodactyls : Bool
  transportComplyReg1_2005 : Bool
  transportComplyArt15 : Bool
  certificate : Option HealthCertificate

/-- Source: DL 79/2011 [anexo] art. 5 n.º 1 2 3 (vigor 1900-01-01). General transit conditions on a given day: no contact with artiodactyls of different status, transport per Reg. 1/2005 and art. 15, accompanied by a formally valid, unexpired certificate. -/
def transitOk (t : Transit) (day : Date) : Bool :=
  !t.contactWithDifferentStatusArtiodactyls && t.transportComplyReg1_2005 && t.transportComplyArt15 &&
  (match t.certificate with
   | none => false
   | some c => certificateFormOk c && certificateValidOn c day)

/-- Purpose of an animal not destined to a slaughterhouse (art. 9 n.º 2). -/
inductive Purpose | breeding | milkProduction | meatProduction | draught | exhibitionOrContest
  deriving DecidableEq, Repr

/-- An animal as classified by art. 9. -/
structure Animal where
  /-- Destined to a slaughterhouse or to a market from which it can only go to slaughter. -/
  destinedToSlaughterhouseOrSlaughterOnlyMarket : Bool
  purpose : Purpose
  takesPartInCulturalOrSportingEvent : Bool

/-- Source: DL 79/2011 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Animal for slaughter. -/
def isSlaughterAnimal (a : Animal) : Bool := a.destinedToSlaughterhouseOrSlaughterOnlyMarket

/-- Source: DL 79/2011 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Animal for breeding or production: not for slaughter, one of the listed purposes, and not taking part in cultural or sporting events. -/
def isBreedingOrProduction (a : Animal) : Bool :=
  !isSlaughterAnimal a && !a.takesPartInCulturalOrSportingEvent

/-- Source: DL 79/2011 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Several herds on one farm must each form a distinct unit with one sanitary status (statuses of the animals of each herd). -/
def herdsComply {α : Type} [BEq α] (herds : List (List α)) : Bool :=
  herds.length ≤ 1 ||
  herds.all (fun h => match h with | [] => true | x :: xs => xs.all (· == x))

/-- Source: DL 79/2011 [anexo] art. 9 n.º 5 (vigor 1900-01-01). A region: at least 2 000 km2 and subject to inspection by the competent authorities. -/
def isRegion (areaKm2 : Nat) (inspectedByCompetentAuthorities : Bool) : Bool :=
  2000 ≤ areaKm2 && inspectedByCompetentAuthorities

/-- Which reading of art. 10 n.º 1 i) is used. -/
inductive BrucReading
  /-- Literal: uncastrated animals must come from a brucellosis-free herd AND be over 12 months. -/
  | literal
  /-- Age is only the scope condition, as in f): uncastrated animals over 12 months must come from such a herd. -/
  | scopedByAge
  deriving DecidableEq, Repr

/-- Facts about an animal for breeding or production (art. 10). -/
structure Breeding where
  species : Species
  meetsArts4_5_7_8 : Bool
  daysOnSingleFarmBeforeLoading : Nat
  ageDays : Nat
  bornAndKeptOnOriginFarm : Bool
  originInEU : Bool
  importedPerCommunityAnimalHealthLaw : Bool
  thirdCountryImportViaOtherMemberState : Bool
  promptlyTransportedUnderCertificate : Bool
  integratedIntoHerd : Bool
  vetConfirmedNoRisk : Bool
  herdFreeOfTuberculosis : Bool
  olderThanSixWeeks : Bool
  tuberculinNegative : Bool
  tuberculinWithin30DaysBeforeLeaving : Bool
  tuberculinUnderCommunityProcedure : Bool
  originRegionFreeOfTuberculosisOrSurveilled : Bool
  uncastrated : Bool
  herdFreeOfBrucellosis : Bool
  olderThan12Months : Bool
  roseBengalNegative : Bool
  complementFixationBelow20IUperMl : Bool
  brucellosisTestWithin30DaysBeforeLeaving : Bool
  dgvDispensesBrucellosisTest : Bool
  originRegionFreeOfBrucellosisOrTuberculosisOrSurveilled : Bool
  herdFreeOfEnzooticBovineLeukosis : Bool
  leukosisIndividualTestNegativeWithin30Days : Bool
  contactWithAnimalsMeetingOnlyArt11 : Bool
  viaAssemblyCentreInOriginRegion : Bool
  daysAwayFromOriginFarm : Nat

/-- Source: DL 79/2011 [anexo] art. 10 n.º 1 a) (vigor 1900-01-01). 30 days on a single farm before loading, or since birth on the origin farm if under 30 days old. -/
def singleFarmOk (b : Breeding) : Bool :=
  if 30 ≤ b.ageDays then 30 ≤ b.daysOnSingleFarmBeforeLoading else b.bornAndKeptOnOriginFarm

/-- Source: DL 79/2011 [anexo] art. 10 n.º 1 e) n.º 3 (vigor 1900-01-01). Bovines: from a TB-free herd and, if over six weeks, a negative tuberculin test (30 days before leaving, or under the Community procedure) unless the origin region is TB-free or surveilled. -/
def tuberculosisOk (b : Breeding) : Bool :=
  b.species != Species.bovine ||
  (b.herdFreeOfTuberculosis &&
   (!b.olderThanSixWeeks || b.originRegionFreeOfTuberculosisOrSurveilled ||
    (b.tuberculinNegative && (b.tuberculinWithin30DaysBeforeLeaving || b.tuberculinUnderCommunityProcedure))))

/-- Source: DL 79/2011 [anexo] art. 10 n.º 1 f) n.º 4 (vigor 1900-01-01). Uncastrated bovines over 12 months: negative Rose Bengal and CFT < 20 IU/ml within 30 days before leaving, unless the DGV director-general dispenses the test for a free or surveilled origin region. -/
def brucellosisTestOk (b : Breeding) : Bool :=
  b.species != Species.bovine || !b.uncastrated || !b.olderThan12Months ||
  (b.dgvDispensesBrucellosisTest && b.originRegionFreeOfBrucellosisOrTuberculosisOrSurveilled) ||
  (b.roseBengalNegative && b.complementFixationBelow20IUperMl && b.brucellosisTestWithin30DaysBeforeLeaving)

/-- Source: DL 79/2011 [anexo] art. 10 n.º 1 g) h) (vigor 1900-01-01). From an EBL-free herd; if over 12 months, negative individual test within 30 days (g). -/
def leukosisOk (b : Breeding) : Bool :=
  b.herdFreeOfEnzooticBovineLeukosis &&
  (!b.olderThan12Months || b.leukosisIndividualTestNegativeWithin30Days)

/-- Source: DL 79/2011 [anexo] art. 10 n.º 1 i) (vigor 1900-01-01). Uncastrated bovines from a brucellosis-free herd "e ter mais de 12 meses de idade", in the chosen reading. -/
def brucellosisHerdOk (r : BrucReading) (b : Breeding) : Bool :=
  b.species != Species.bovine || !b.uncastrated ||
  (match r with
   | BrucReading.literal => b.herdFreeOfBrucellosis && b.olderThan12Months
   | BrucReading.scopedByAge => !b.olderThan12Months || b.herdFreeOfBrucellosis)

/-- Source: DL 79/2011 [anexo] art. 10 n.º 1 b) c) d) j) n.º 2 (vigor 1900-01-01). Origin (EU or lawfully imported), prompt transport under certificate when imported via another Member State, no integration into the herd without the vet's confirmation, no contact with art. 11 animals, and at most six days away from the origin farm when through an assembly centre. -/
def breedingOtherConditionsOk (b : Breeding) : Bool :=
  (b.originInEU || b.importedPerCommunityAnimalHealthLaw) &&
  (!b.thirdCountryImportViaOtherMemberState || b.promptlyTransportedUnderCertificate) &&
  (!b.integratedIntoHerd || b.vetConfirmedNoRisk) &&
  !b.contactWithAnimalsMeetingOnlyArt11 &&
  (!b.viaAssemblyCentreInOriginRegion || b.daysAwayFromOriginFarm ≤ 6)

/-- Source: DL 79/2011 [anexo] art. 10 n.º 1 (vigor 1900-01-01). All conditions of n.º 1 for breeding/production animals, in the given reading of item i). -/
def breedingConditionsOk (r : BrucReading) (b : Breeding) : Bool :=
  b.meetsArts4_5_7_8 && singleFarmOk b && breedingOtherConditionsOk b && tuberculosisOk b &&
  brucellosisTestOk b && leukosisOk b && brucellosisHerdOk r b

/-- Source: DL 79/2011 [anexo] art. 10 n.º 5 (vigor 1900-01-01). A farm that introduced an animal from a third country may not trade any animal for 30 days from introduction (nominal: through day 30) unless the imported animal is completely isolated. -/
def farmMayTrade (daysSinceThirdCountryIntroduction : Nat) (importedAnimalCompletelyIsolated : Bool) : Bool :=
  importedAnimalCompletelyIsolated || 30 < daysSinceThirdCountryIntroduction

/-- Source: DL 79/2011 [anexo] art. 10 n.º 6 (vigor 1900-01-01). Bovines for slaughter: arts. 4, 5, 6 and herds free of tuberculosis "ou" EBL (`strict = false`, literal) or of both (`strict = true`); uncastrated also from a brucellosis-free herd. -/
def slaughterBovineOk (strict : Bool) (meetsArts4_5_6 herdTB herdEBL uncastrated herdBrucellosis : Bool) : Bool :=
  meetsArts4_5_6 && (if strict then herdTB && herdEBL else herdTB || herdEBL) &&
  (!uncastrated || herdBrucellosis)

/-- Source: DL 79/2011 [anexo] art. 11 n.º 1 2 3 (vigor 1900-01-01). Slaughter animals: slaughtered within 72 h of arrival at a slaughterhouse, or, if sent to an assembly centre, within three working days of arrival there, with no contact with non-conforming artiodactyls (n.º 3). -/
def slaughterDeadlineOk (atAssemblyCentre : Bool) (hoursSinceArrival workingDaysSinceArrival : Nat)
    (contactWithNonConformingArtiodactyls : Bool) : Bool :=
  if atAssemblyCentre then workingDaysSinceArrival ≤ 3 && !contactWithNonConformingArtiodactyls
  else hoursSinceArrival ≤ 72

/-- What an assembly centre must record for an animal (art. 14 n.º 2). -/
structure CentreRecord where
  species : Species
  ownerName : Bool
  origin : Bool
  entryDate : Bool
  exitDate : Bool
  numberOfAnimals : Bool
  bovineIdentification : Bool
  swineOriginFarmOrHerdRegistration : Bool
  intendedDestination : Bool
  transporterRegistrationNumber : Bool
  keptMonths : Nat

/-- Source: DL 79/2011 [anexo] art. 14 n.º 2 a) b) (vigor 1900-01-01). The record content (identification of bovines, or origin farm/herd registration for swine) and its retention for at least three years. -/
def centreRecordOk (r : CentreRecord) : Bool :=
  r.ownerName && r.origin && r.entryDate && r.exitDate && r.numberOfAnimals &&
  (match r.species with
   | Species.bovine => r.bovineIdentification
   | Species.swine => r.swineOriginFarmOrHerdRegistration) &&
  r.intendedDestination && r.transporterRegistrationNumber && retentionMonths ≤ r.keptMonths

/-- Source: DL 79/2011 [anexo] art. 14 n.º 1 (vigor 1900-01-01). On admission the identification marks, health documents and species-specific documents must be checked. -/
def admissionChecksDone (marks healthDocs otherDocs : Bool) : Bool := marks && healthDocs && otherDocs

/-- Scope of an assembly-centre authorisation (n.º 3). -/
inductive CentreScope | all | singleSpecies (s : Species) | breedingAndProduction | slaughter
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo] art. 14 n.º 3 (vigor 1900-01-01). An animal of a given species and category may be admitted only within the scope of the authorisation. -/
def admittedUnderScope (sc : CentreScope) (s : Species) (a : Animal) : Bool :=
  match sc with
  | CentreScope.all => true
  | CentreScope.singleSpecies s' => s == s'
  | CentreScope.breedingAndProduction => isBreedingOrProduction a
  | CentreScope.slaughter => isSlaughterAnimal a

/-- Source: DL 79/2011 [anexo] art. 14 n.º 5 (vigor 1900-01-01). The DGV may suspend or withdraw the authorisation only on non-compliance with the conditions for centres. -/
def mayWithdrawAuthorisation (nonCompliant : Bool) : Bool := nonCompliant

/-- Source: DL 79/2011 [anexo] art. 14 n.º 5 (vigor 1900-01-01). A suspended or withdrawn authorisation may be restored once the conditions are met again. -/
def mayRestoreAuthorisation (conditionsMetAgain : Bool) : Bool := conditionsMetAgain

/-- Facts about a carrier (art. 15). -/
structure Carrier where
  distanceKm : Nat
  vehicleLeakProofAndCleanedImmediately : Bool
  approvedCleaningFacilitiesOrApprovedThirdParty : Bool
  recordOk : Bool
  recordKeptMonths : Nat
  contactWithLowerStatusAnimals : Bool

/-- Source: DL 79/2011 [anexo] art. 15 n.º 5 (vigor 1900-01-01). The article does not apply to transport up to 65 km. -/
def artigo15Applies (distanceKm : Nat) : Bool := 65 < distanceKm

/-- Source: DL 79/2011 [anexo] art. 15 n.º 1 2 3 (vigor 1900-01-01). Carrier duties (vehicle, cleaning facilities, per-vehicle record kept three years, no contact with lower-status animals), unless the trip is at most 65 km (n.º 5). -/
def carrierCompliant (c : Carrier) : Bool :=
  !artigo15Applies c.distanceKm ||
  (c.vehicleLeakProofAndCleanedImmediately && c.approvedCleaningFacilitiesOrApprovedThirdParty && c.recordOk &&
   retentionMonths ≤ c.recordKeptMonths && !c.contactWithLowerStatusAnimals)

/-- Facts about a dealer (art. 16). -/
structure Dealer where
  registeredWithAuthorisationNumber : Bool
  recordOwnerNameOriginPurchaseDateCategoriesNumberIdentification : Bool
  recordTransporterNumberOrTruckLicence : Bool
  recordBuyerNameAddressDestinationItineraryOrCertificateSerial : Bool
  recordKeptMonths : Nat

/-- Source: DL 79/2011 [anexo] art. 16 n.º 1 5 (vigor 2012-12-17). Dealers must be registered with an authorisation number and keep the records of n.º 5 a) b) c) for at least three years. -/
def dealerCompliant (d : Dealer) : Bool :=
  d.registeredWithAuthorisationNumber && d.recordOwnerNameOriginPurchaseDateCategoriesNumberIdentification &&
  d.recordTransporterNumberOrTruckLicence && d.recordBuyerNameAddressDestinationItineraryOrCertificateSerial &&
  retentionMonths ≤ d.recordKeptMonths

/-- Source: DL 79/2011 [anexo] art. 16 n.º 2 3 4 (vigor 2012-12-17). A dealer may trade identified, documented animals from TB/brucellosis/leukosis-free herds, or slaughter animals meeting the regulation; the DGV may authorise others if sent straight to a slaughterhouse (no transit through the premises), where they must not contact other animals and are slaughtered separately. -/
def dealerMayTrade (identified documented fromFreeHerds slaughterAnimalMeetingConditions : Bool)
    (dgvAuthorisedDirectToSlaughter goesDirectlyWithoutTransit : Bool)
    (atSlaughterhouseNoContactAndSeparate : Bool) : Bool :=
  (identified && documented && fromFreeHerds) || slaughterAnimalMeetingConditions ||
  (identified && dgvAuthorisedDirectToSlaughter && goesDirectlyWithoutTransit && atSlaughterhouseNoContactAndSeparate)

/-- Database record of one animal (art. 20 n.º 2). -/
structure AnimalDbRecord where
  uniqueIdCodes : List String
  birthDate : Option Date
  sex : Option String
  breedOrColour : Option String
  motherCodeOrImportedAnimalCode : Option String
  birthFarmId : Option String
  farmsStayedWithChangeDates : List (String × Date)
  transportDates : List Date
  dead : Bool
  deathOrSlaughterDate : Option Date
  electronicIdentifierApplied : Bool
  electronicIdentifierType : Option String

/-- Source: DL 79/2011 [anexo] art. 20 n.º 2 (vigor 2015-09-02). The minimum per-animal database content (the death date once dead, the identifier type if one is applied). -/
def animalRecordComplete (r : AnimalDbRecord) : Bool :=
  !r.uniqueIdCodes.isEmpty && r.birthDate.isSome && r.sex.isSome && r.breedOrColour.isSome &&
  r.motherCodeOrImportedAnimalCode.isSome && r.birthFarmId.isSome && !r.farmsStayedWithChangeDates.isEmpty &&
  (!r.dead || r.deathOrSlaughterDate.isSome) && (!r.electronicIdentifierApplied || r.electronicIdentifierType.isSome)

/-- Source: DL 79/2011 [anexo] art. 20 n.º 3 a) b) (vigor 2015-09-02). Farm record: country code plus a code of at most 12 characters, and the owner's name and address. -/
def farmRecordOk (countryCode farmCode ownerName ownerAddress : String) : Bool :=
  !countryCode.isEmpty && !farmCode.isEmpty && farmCode.length ≤ 12 && !ownerName.isEmpty && !ownerAddress.isEmpty

/-- Source: DL 79/2011 [anexo] art. 20 n.º 5 (vigor 2015-09-02). The n.º 4 a) b) data is kept until three consecutive years after the death of the bovine, or three years after registration for swine. -/
def retainUntil (s : Species) (deathDate registrationDate : Date) : Date :=
  match s with
  | Species.bovine => addMonths deathDate retentionMonths
  | Species.swine => addMonths registrationDate retentionMonths

/-- Source: DL 79/2011 [anexo] art. 20 n.º 8 (vigor 2015-09-02). Once a recognised surveillance network exists nationwide, transports are exempt from the clinical exam of art. 4 n.º 2 a) b) (not from the identity check). -/
def clinicalExamWaived (networkInstalledNationwide : Bool) : Bool := networkInstalledNationwide

/-- Source: DL 79/2011 [anexo] art. 20 n.º 8 (vigor 2015-09-02). Dispatch conditions of art. 4 applied with the n.º 8 waiver. -/
def expeditionWithNetwork (networkInstalledNationwide : Bool) (e : Expedition) : Bool :=
  mayBeExpedited (clinicalExamWaived networkInstalledNationwide) e

/-- Source: DL 79/2011 [anexo] art. 20 n.º 1 (vigor 2015-09-02). An authorisation of a vet or farm in the network may be suspended or revoked when the participant no longer meets the conditions. -/
def networkAuthorisationMaySuspend (participantStillMeetsConditions : Bool) : Bool := !participantStillMeetsConditions

/-! ## Contra-ordenações, coimas and accessory sanctions (anexo, Chapter III) -/

/-- The infractions of art. 25 n.º 1 a) to i). -/
inductive Infraction25 | a | b | c | d | e | f | g | h | i deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo] art. 25 n.º 1 (vigor 1900-01-01). The articles whose breach (or obstruction, for i) constitutes each infraction. -/
def articlesOf25 : Infraction25 → List Nat
  | .a => [4] | .b => [5] | .c => [7] | .d => [10] | .e => [12] | .f => [13, 14]
  | .g => [15] | .h => [16, 17] | .i => [11, 18, 19, 21, 22]

/-- Source: DL 79/2011 [anexo] art. 25 n.º 1 (vigor 1900-01-01). An infraction is committed when any of its articles is breached. -/
def committed25 (inf : Infraction25) (breached : Nat → Bool) : Bool := (articlesOf25 inf).any breached

/-- Source: DL 79/2011 [anexo] art. 25 n.º 2 3 (vigor 1900-01-01). Coima limits in cents: 250 to 3 740 EUR (natural persons) or 250 to 44 890 EUR (legal persons); halved for attempt or negligence. -/
def coimaFrame (legalPerson attemptOrNegligence : Bool) : Cents × Cents :=
  let lo : Cents := 25000
  let hi : Cents := if legalPerson then 4489000 else 374000
  if attemptOrNegligence then (lo / 2, hi / 2) else (lo, hi)

/-- Division of the product of coimas (units of 10^-5 cent, `Law.scaled`). -/
structure Shares where
  state : Int
  whoDrewUpAuto : Int
  whoInstructed : Int
  whoDecided : Int
  autonomousRegion : Int
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo] art. 26 n.º 1 2 (vigor 1900-01-01). 60 % State, 10 % entity drawing up the auto, 10 % instructing, 20 % deciding; in the Autonomous Regions the whole product is the Regions' revenue. -/
def coimaShares (inAutonomousRegion : Bool) (amount : Cents) : Shares :=
  if inAutonomousRegion then ⟨0, 0, 0, 0, scaled amount 100000⟩
  else ⟨scaled amount 60000, scaled amount 10000, scaled amount 10000, scaled amount 20000, 0⟩

/-- Accessory sanctions of art. 27 n.º 1. -/
inductive Sanction | lossOfAnimalsOrProducts | banOnActivity | closureOfEstablishment | suspensionOfAuthorisations
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo] art. 27 n.º 1 (vigor 1900-01-01). Accessory sanctions may be applied only together with a coima and according to gravity and fault. -/
def accessoryMayApply (coimaAppliedSimultaneously warrantedByGravityAndFault : Bool) : Bool :=
  coimaAppliedSimultaneously && warrantedByGravityAndFault

/-- Source: DL 79/2011 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Sanctions b) to d) last at most two years from the final conviction decision. -/
def sanctionEndOk (s : Sanction) (finalDecision lastDay : Date) : Bool :=
  match s with
  | Sanction.lossOfAnimalsOrProducts => true
  | _ => decide (lastDay ≤ addMonths finalDecision 24)

/-! ## Anexo 9 (embryos) -/

/-- Source: DL 79/2011 [anexo9] art. 11 n.º 1 (vigor 1900-01-01). Import of embryos is authorised only if the third country (or part) is on the art. 7 n.º 2 list, donors stayed there at least six months immediately before collection, and the adopted sanitary requirements are met. -/
def embryoImportAllowed (onListedTerritory : Bool) (donorMonthsInCountryBeforeCollection : Nat)
    (sanitaryRequirementsMet : Bool) : Bool :=
  onListedTerritory && 6 ≤ donorMonthsInCountryBeforeCollection && sanitaryRequirementsMet

/-- Source: DL 79/2011 [anexo9] art. 11 n.º 3 (vigor 1900-01-01). Foot-and-mouth considerations: only frozen embryos from vaccinating countries, stored under approved conditions at least 30 days before dispatch; donors from a farm with no vaccination in the 30 days before collection and under no prohibition or quarantine. -/
def fmdConsiderationsMet (frozen countryVaccinates : Bool) (storedDaysBeforeDispatch : Nat)
    (daysSinceLastVaccinationOnDonorFarm : Nat) (donorFarmUnderProhibitionOrQuarantine : Bool) : Bool :=
  frozen && countryVaccinates && 30 ≤ storedDaysBeforeDispatch &&
  30 ≤ daysSinceLastVaccinationOnDonorFarm && !donorFarmUnderProhibitionOrQuarantine

/-- The infractions of annex 9 art. 16 n.º 1 a) to g). -/
inductive Infraction16 | a | b | c | d | e | f | g deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo9] art. 16 n.º 1 (vigor 1900-01-01). The articles whose breach (or obstruction, for g) constitutes each infraction. -/
def articlesOf16 : Infraction16 → List Nat
  | .a => [4] | .b => [5] | .c => [6, 10] | .d => [7] | .e => [8] | .f => [9] | .g => [11, 12]

/-- Source: DL 79/2011 [anexo9] art. 16 n.º 2 3 (vigor 1900-01-01). Coima limits in cents (250 to 3 740 EUR natural, 250 to 44 890 EUR legal persons), halved for attempt or negligence. -/
def coimaFrameEmbryos (legalPerson attemptOrNegligence : Bool) : Cents × Cents :=
  let lo : Cents := 25000
  let hi : Cents := if legalPerson then 4489000 else 374000
  if attemptOrNegligence then (lo / 2, hi / 2) else (lo, hi)

/-- Source: DL 79/2011 [anexo9] art. 17 n.º 1 2 (vigor 1900-01-01). Same 60/10/10/20 division; Autonomous Regions keep the product. -/
def coimaSharesEmbryos (inAutonomousRegion : Bool) (amount : Cents) : Shares :=
  if inAutonomousRegion then ⟨0, 0, 0, 0, scaled amount 100000⟩
  else ⟨scaled amount 60000, scaled amount 10000, scaled amount 10000, scaled amount 20000, 0⟩

/-- Source: DL 79/2011 [anexo9] art. 18 n.º 1 (vigor 1900-01-01). Accessory sanctions only with a coima and according to gravity and fault. -/
def accessoryMayApplyEmbryos (coimaAppliedSimultaneously warrantedByGravityAndFault : Bool) : Bool :=
  coimaAppliedSimultaneously && warrantedByGravityAndFault

/-- Source: DL 79/2011 [anexo9] art. 18 n.º 2 (vigor 1900-01-01). Sanctions b) to d) last at most two years from the final decision. -/
def sanctionEndOkEmbryos (s : Sanction) (finalDecision lastDay : Date) : Bool :=
  match s with
  | Sanction.lossOfAnimalsOrProducts => true
  | _ => decide (lastDay ≤ addMonths finalDecision 24)

/-! ## Anexo 10 (equidae) -/

/-- Source: DL 79/2011 [anexo10] art. 6 n.º 3 (vigor 1900-01-01). The inspection is required for every equid, except that for registered equids it is required only in intra-Community trade. -/
def inspectionRequired (registered intraCommunityTrade : Bool) : Bool := !registered || intraCommunityTrade

/-- Source: DL 79/2011 [anexo10] art. 6 n.º 1 2 4 5 (vigor 1900-01-01). Inspection by the official vet within 48 h before boarding: no clinical symptom, no contact in the previous 15 days with sick equids, not destined for elimination under an eradication programme. -/
def inspectionPassed (hoursBeforeBoarding : Nat) (byOfficialVet noSymptom : Bool) (daysSinceContactWithInfected : Option Nat)
    (destinedForEradicationElimination : Bool) : Bool :=
  hoursBeforeBoarding ≤ 48 && byOfficialVet && noSymptom &&
  (match daysSinceContactWithInfected with | none => true | some d => 15 < d) &&
  !destinedForEradicationElimination

/-- Diseases with a prohibition period (art. 8). -/
inductive Disease | trypanosomiasisSuspect | glanders | equineEncephalitis | cogginsDisease
  | vesicularStomatitis | rabies | anthrax
  deriving DecidableEq, Repr

/-- Length of a minimum prohibition. -/
inductive Span | months (n : Nat) | days (n : Nat) | untilCogginsClear
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo10] art. 8 n.º 1 3 4 5 6 7 (vigor 1900-01-01). Minimum prohibition: six months (trypanosomiasis suspects from last contact, glanders/encephalitis from elimination, vesicular stomatitis from last case), one month (rabies), 15 days (anthrax), or until two negative Coggins tests three months apart. -/
def minProhibition : Disease → Span
  | .trypanosomiasisSuspect => .months 6 | .glanders => .months 6 | .equineEncephalitis => .months 6
  | .cogginsDisease => .untilCogginsClear | .vesicularStomatitis => .months 6
  | .rabies => .months 1 | .anthrax => .days 15

/-- Source: DL 79/2011 [anexo10] art. 8 n.º 1 3 5 6 7 8 (vigor 1900-01-01). Earliest end of the prohibition: from `reference` (last contact / elimination / last case) when some susceptible animal remains; if all were eliminated and premises disinfected, 30 days (15 for anthrax) from `eliminatedAndDisinfected`. `none` for the Coggins case where it depends on tests. -/
def earliestProhibitionEnd (d : Disease) (reference : Date) (allEliminated : Bool) (eliminatedAndDisinfected : Date) :
    Option Date :=
  if allEliminated then some (eliminatedAndDisinfected.addDays (if d == Disease.anthrax then 15 else 30))
  else match minProhibition d with
    | .months n => some (addMonths reference n)
    | .days n => some (reference.addDays n)
    | .untilCogginsClear => none

/-- Source: DL 79/2011 [anexo10] art. 8 n.º 4 (vigor 1900-01-01). The Coggins prohibition may end when, after the elimination, the remaining animals reacted negatively to two tests at least three months apart. -/
def cogginsProhibitionMayEnd (elimination firstTest secondTest : Date) (bothNegative : Bool) : Bool :=
  decide (elimination ≤ firstTest) && decide (addMonths firstTest 3 ≤ secondTest) && bothNegative

/-- Source: DL 79/2011 [anexo10] art. 8 n.º 2 (vigor 1900-01-01). For a breeding animal under n.º 1 the prohibition applies until castration. -/
def breedingAnimalProhibitionEnded (castrated : Bool) : Bool := castrated

/-- Source: DL 79/2011 [anexo10] art. 8 n.º 9 (vigor 1900-01-01). The DGV may derogate from the n.º 8 prohibition for racecourses. -/
def prohibitionMeasureApplies (isRacecourse dgvDerogates : Bool) : Bool := !(isRacecourse && dgvDerogates)

/-- A part of a territory for African horse sickness purposes. -/
structure Part where
  evidenceInLast2Years : Bool
  vaccinationInLast12Months : Bool

/-- Source: DL 79/2011 [anexo10] art. 9 n.º 1 (vigor 1900-01-01). Literal definition of "não indemne": no clinical, serological or epidemiological evidence in the last two years and no vaccination in the last 12 months, over the whole territory. -/
def notIndemne (parts : List Part) : Bool :=
  parts.all (fun p => !p.evidenceInLast2Years && !p.vaccinationInLast12Months)

/-- Source: DL 79/2011 [anexo10] art. 9 n.º 3 (vigor 1900-01-01). A part is infected if there was evidence in the last two years or vaccination in the last 12 months. -/
def partInfected (p : Part) : Bool := p.evidenceInLast2Years || p.vaccinationInLast12Months

/-- Source: DL 79/2011 [anexo10] art. 9 n.º 2 (vigor 1900-01-01). A non-indemne state may dispatch equids only from an infected part and under the art. 10 n.º 1 conditions. -/
def mayDispatchFromNonIndemne (p : Part) (art10Conditions : Bool) : Bool := partInfected p && art10Conditions

/-- Source: DL 79/2011 [anexo10] art. 9 n.º 4 (vigor 1900-01-01). Protection zone of at least 100 km around the focus; surveillance zone at least 50 km beyond it with no vaccination in the last 12 months. -/
def zonesOk (protectionRadiusKm surveillanceExtensionKm : Nat) (noVaccinationInSurveillanceZone12Months : Bool) : Bool :=
  100 ≤ protectionRadiusKm && 50 ≤ surveillanceExtensionKm && noVaccinationInSurveillanceZone12Months

/-- Source: DL 79/2011 [anexo10] art. 9 n.º 6 (vigor 1900-01-01). Vaccinated equids in the protection zone must be registered and identified, with the document showing the vaccination. -/
def vaccinatedEquidInZoneOk (registeredAndIdentified documentMentionsVaccination : Bool) : Bool :=
  registeredAndIdentified && documentMentionsVaccination

/-- Serological test results for art. 10 n.º 2 and 3. -/
structure TestPair where
  firstNegative : Bool
  secondNegative : Bool
  gapDays : Nat
  secondTestDaysBeforeDispatch : Nat
  antibodyTitreRose : Bool

/-- Source: DL 79/2011 [anexo10] art. 10 n.º 2 3 (vigor 1900-01-01). Two tests 21 to 30 days apart, the second within the 10 days before dispatch; unvaccinated equids must be negative twice, equids vaccinated more than two months ago must show no rise of the antibody titre. -/
def testsOk (vaccinated : Bool) (daysSinceVaccination : Nat) (t : TestPair) : Bool :=
  21 ≤ t.gapDays && t.gapDays ≤ 30 && t.secondTestDaysBeforeDispatch ≤ 10 &&
  (if vaccinated then 2 * 30 ≤ daysSinceVaccination && !t.antibodyTitreRose
   else t.firstNegative && t.secondNegative)

/-- Source: DL 79/2011 [anexo10] art. 10 n.º 1 a) b) c) d) (vigor 1900-01-01). Dispatch from an infected territory: permitted vector-season month, no clinical sign on inspection day, at least 40 days in quarantine, protected from vectors during quarantine and transport. -/
def infectedTerritoryDispatchOk (inPermittedMonth noClinicalSignOnInspectionDay : Bool) (quarantineDays : Nat)
    (protectedFromVectors : Bool) : Bool :=
  inPermittedMonth && noClinicalSignOnInspectionDay && 40 ≤ quarantineDays && protectedFromVectors

/-- Source: DL 79/2011 [anexo10] art. 11 n.º 1 (vigor 1900-01-01). Equids must travel by the shortest route in clean, disinfected transport. -/
def equidTransportOk (shortestTime cleanAndDisinfected : Bool) : Bool := shortestTime && cleanAndDisinfected

/-- Source: DL 79/2011 [anexo10] art. 11 n.º 2 3 4 (vigor 1900-01-01). Slaughter derogation: marked for slaughter and certificate mentions it; taken directly to the designated slaughterhouse, slaughtered within five days (counted from dispatch, the statute does not say); the official vet records the identification and sends the slaughter certificate. -/
def slaughterDerogationOk (dgvGranted markedForSlaughter certificateMentionsDerogation directToDesignatedSlaughterhouse : Bool)
    (daysToSlaughter : Nat) (officialVetRecordedAndCertified : Bool) : Bool :=
  dgvGranted && markedForSlaughter && certificateMentionsDerogation && directToDesignatedSlaughterhouse &&
  daysToSlaughter ≤ 5 && officialVetRecordedAndCertified

/-- Documents accompanying an equid. -/
inductive AccompanyingDocument | identificationDocument | identificationDocumentWithAttestation | inspectionCertificate
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo10] art. 12 n.º 1 2 (vigor 1900-01-01). Registered equids travel with the identification document (completed by the attestation in intra-Community trade); others with an inspection certificate. -/
def requiredDocument (registered intraCommunityTrade : Bool) : AccompanyingDocument :=
  if registered then (if intraCommunityTrade then .identificationDocumentWithAttestation else .identificationDocument)
  else .inspectionCertificate

/-- Source: DL 79/2011 [anexo10] art. 12 n.º 3 (vigor 1900-01-01). The health document is issued by the last working day before boarding, in the official language of the dispatch and destination states, valid 10 days (nominal count from issue). -/
def healthDocumentOk (hol : Date → Bool) (issue boarding : Date) (inBothOfficialLanguages : Bool) : Bool :=
  decide (issue ≤ lastWorkingDayBefore hol boarding) && inBothOfficialLanguages

/-- Source: DL 79/2011 [anexo10] art. 12 n.º 3 (vigor 1900-01-01). Validity: 10 days from issue. -/
def healthDocumentValidOn (issue day : Date) : Bool := decide (issue ≤ day) && decide (day ≤ issue.addDays 10)

/-- Source: DL 79/2011 [anexo10] art. 12 n.º 4 (vigor 1900-01-01). Imports of unregistered equids may be made under a single health certificate per lot: one certificate per lot suffices. -/
def importCertificatesSufficient (lots certificates : Nat) : Bool := lots ≤ certificates

/-- Source: DL 79/2011 [anexo10] art. 15 n.º 1 2 3 (vigor 1900-01-01). Third-country conditions: free of African horse sickness, free of VEE for two years, free of trypanosomiasis and glanders for six months; applicable to a part of the territory where regionalised, with at least art. 9 n.º 3 and art. 10 measures for horse sickness. -/
def thirdCountryOk (freeOfHorseSickness : Bool) (monthsFreeOfVEE monthsFreeOfTrypanosomiasisAndGlanders : Nat)
    (regionalised minimumHorseSicknessMeasuresRespected : Bool) : Bool :=
  (freeOfHorseSickness || (regionalised && minimumHorseSicknessMeasuresRespected)) &&
  24 ≤ monthsFreeOfVEE && 6 ≤ monthsFreeOfTrypanosomiasisAndGlanders

/-- Source: DL 79/2011 [anexo10] art. 17 n.º 1 2 3 (vigor 1900-01-01). Import needs art. 15, the adopted sanitary conditions and, for countries not free of vesicular stomatitis or viral arteritis for six months, a farm free of vesicular stomatitis for six months and a negative serological test; male equids must test negative for viral arteritis. -/
def importEquidOk (art15Ok adoptedSanitaryConditionsMet : Bool) (monthsFreeVesicularStomatitis monthsFreeViralArteritis : Nat)
    (farmMonthsFreeVesicularStomatitis : Nat) (serologicalNegativeBeforeDispatch : Bool)
    (viralArteritisCase male arteritisTestNegative : Bool) : Bool :=
  art15Ok && adoptedSanitaryConditionsMet &&
  ((6 ≤ monthsFreeVesicularStomatitis && 6 ≤ monthsFreeViralArteritis) ||
    (6 ≤ farmMonthsFreeVesicularStomatitis && serologicalNegativeBeforeDispatch)) &&
  (!viralArteritisCase || !male || arteritisTestNegative)

/-! ## Theorems -/

/-- Finding: the definition of art. 9 n.º 1 is inverted. Taken to the letter, a "não indemne"
territory has no infected part (n.º 3), which shows that n.º 1 describes the state that is free of
the disease. -/
theorem notIndemne_has_no_infected_part (parts : List Part) (h : notIndemne parts = true) :
    ∀ p ∈ parts, partInfected p = false := by
  intro p hp
  simp only [notIndemne, List.all_eq_true] at h
  have := h p hp
  simp only [partInfected]
  cases hE : p.evidenceInLast2Years <;> cases hV : p.vaccinationInLast12Months <;> simp_all

theorem notIndemne_cannot_expedite (parts : List Part) (h : notIndemne parts = true) (art10 : Bool) :
    ∀ p ∈ parts, mayDispatchFromNonIndemne p art10 = false := by
  intro p hp
  simp [mayDispatchFromNonIndemne, notIndemne_has_no_infected_part parts h p hp]

/-- Finding that depends on the reading: if the age in art. 10 n.º 1 i) is a requirement, every
uncastrated bovine not over 12 months is rejected, whatever its herd. -/
theorem literal_i_excludes_young_uncastrated (b : Breeding) (hs : b.species = Species.bovine) (hu : b.uncastrated = true)
    (hy : b.olderThan12Months = false) : brucellosisHerdOk BrucReading.literal b = false := by
  simp [brucellosisHerdOk, hs, hu, hy]

/-- The two readings of i) differ exactly on young uncastrated bovines from a brucellosis-free herd. -/
theorem brucReadings_differ :
    ∃ b : Breeding, brucellosisHerdOk BrucReading.scopedByAge b = true ∧ brucellosisHerdOk BrucReading.literal b = false :=
  ⟨{ species := .bovine, meetsArts4_5_7_8 := true, daysOnSingleFarmBeforeLoading := 30, ageDays := 100,
     bornAndKeptOnOriginFarm := true, originInEU := true, importedPerCommunityAnimalHealthLaw := false,
     thirdCountryImportViaOtherMemberState := false, promptlyTransportedUnderCertificate := false,
     integratedIntoHerd := false, vetConfirmedNoRisk := false, herdFreeOfTuberculosis := true,
     olderThanSixWeeks := true, tuberculinNegative := true, tuberculinWithin30DaysBeforeLeaving := true,
     tuberculinUnderCommunityProcedure := false, originRegionFreeOfTuberculosisOrSurveilled := false,
     uncastrated := true, herdFreeOfBrucellosis := true, olderThan12Months := false, roseBengalNegative := false,
     complementFixationBelow20IUperMl := false, brucellosisTestWithin30DaysBeforeLeaving := false,
     dgvDispensesBrucellosisTest := false, originRegionFreeOfBrucellosisOrTuberculosisOrSurveilled := false,
     herdFreeOfEnzooticBovineLeukosis := true, leukosisIndividualTestNegativeWithin30Days := false,
     contactWithAnimalsMeetingOnlyArt11 := false, viaAssemblyCentreInOriginRegion := false,
     daysAwayFromOriginFarm := 0 }, by decide⟩

/-- The two readings of art. 10 n.º 6 differ: a herd free of only one disease passes the literal reading. -/
theorem slaughter_or_reading_weaker :
    slaughterBovineOk false true true false false true = true ∧ slaughterBovineOk true true true false false true = false := by
  decide

/-- Strict reading implies the literal one. -/
theorem slaughter_strict_implies_literal (m t e u b : Bool) :
    slaughterBovineOk true m t e u b = true → slaughterBovineOk false m t e u b = true := by
  cases m <;> cases t <;> cases e <;> cases u <;> cases b <;> decide

/-- Art. 10 n.º 1 e)/f): the dispensations only weaken the test requirements, never the herd-status ones. -/
theorem tuberculosis_needs_free_herd (b : Breeding) (hs : b.species = Species.bovine) (h : tuberculosisOk b = true) :
    b.herdFreeOfTuberculosis = true := by
  simp [tuberculosisOk, hs] at h
  exact h.1

/-- Art. 5 n.º 4 d): the certificate is valid on the inspection day and not before it. -/
theorem certificate_not_valid_before_inspection (c : HealthCertificate) (day : Date) (h : day < c.inspectionDate) :
    certificateValidOn c day = false := by
  have : ¬ c.inspectionDate ≤ day := by
    intro hle; exact absurd (Nat.lt_of_lt_of_le h hle) (Nat.lt_irrefl _)
  simp [certificateValidOn, this]

/-- Art. 9 n.º 1/2: no animal is both for slaughter and for breeding or production. -/
theorem slaughter_breeding_exclusive (a : Animal) : ¬ (isSlaughterAnimal a = true ∧ isBreedingOrProduction a = true) := by
  intro ⟨h1, h2⟩
  simp [isBreedingOrProduction, h1] at h2

/-- Art. 15 n.º 5: a carrier on a trip of at most 65 km is compliant whatever else is true (so the n.º 3
no-contact duty does not apply to it; art. 5 n.º 1 still does). -/
theorem short_trip_always_compliant (c : Carrier) (h : c.distanceKm ≤ 65) : carrierCompliant c = true := by
  have : artigo15Applies c.distanceKm = false := by simp [artigo15Applies]; omega
  simp [carrierCompliant, this]

/-- Arts. 25 and anexo9 16 set identical frames. -/
theorem coima_frames_agree : ∀ l r : Bool, coimaFrame l r = coimaFrameEmbryos l r := by decide

/-- Halving never raises either limit. -/
theorem coima_reduction_lowers : ∀ l : Bool,
    (coimaFrame l true).1 ≤ (coimaFrame l false).1 ∧ (coimaFrame l true).2 ≤ (coimaFrame l false).2 := by decide

/-- The 60/10/10/20 split distributes exactly the whole product (no remainder), in or out of the Regions. -/
theorem coimaShares_total (r : Bool) (a : Cents) :
    let s := coimaShares r a
    s.state + s.whoDrewUpAuto + s.whoInstructed + s.whoDecided + s.autonomousRegion = a * 100000 := by
  cases r <;> simp [coimaShares, scaled] <;> omega

/-- Art. 10 n.º 2 and 3 of the equidae annex: both tests fall inside the 40-day minimum quarantine. -/
theorem tests_within_minimum_quarantine (t : TestPair) (h : testsOk false 0 t = true) :
    21 ≤ t.gapDays + t.secondTestDaysBeforeDispatch ∧ t.gapDays + t.secondTestDaysBeforeDispatch ≤ 40 := by
  simp [testsOk] at h
  omega

/-- Art. 8 n.º 8: for anthrax the reduced period is the same 15 days as in n.º 7. -/
theorem anthrax_all_eliminated_15 (ref e : Date) :
    earliestProhibitionEnd .anthrax ref true e = some (e.addDays 15) := by
  simp [earliestProhibitionEnd]

end Law.Acts.DL_79_2011.P001
