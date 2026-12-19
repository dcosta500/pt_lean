import Law.Common
import Law.Prazos.Counting
import Law.Penal.Frames

/-!
# Decreto-Lei n.º 315/2009 (dangerous and potentially dangerous animals) — batch 007

Articles formalized (context `decreto`): 3, 5, 5-A, 6-A, 12, 13, 14, 16, 18, 19, 20, 21, 25, 26, 28, 29, 31, 32,
33, 33-A, 38, 43, 45. Triaged: art. 41 (`results/triage/DL_315_2009_007.jsonl`).

## Modelling choices and readings
* Animal ages are whole completed months; "entre os X e os Y meses de idade" is the closed window `[X, Y]`.
* Lengths in centimetres (art. 12: 2 m = 200 cm, 5 cm; art. 13: 1 m = 100 cm); blood alcohol in cg/l
  (art. 33-A: 1,2 g/l = 120 cg/l).
* Periods in days are calendar days from the trigger (`Date.addDays`); art. 14 n.º 4 says "dias consecutivos"
  itself. Periods in months use `Law.Prazos.addMonths` (CC art. 279 c)), so "quatro meses" of stay, the 1-year
  licence validity, the 5-year look-back of art. 25 and the 6 months of art. 45 n.º 2 are calendar months.
* "maior de 16 anos" (art. 3 f), art. 38 d)) is read as having completed 16 years (age ≥ 16).
  "maior de idade" (art. 25 n.º 2 a)) is an input, since the age of majority is not stated in this act.
* Judgment facts (idoneidade, "comportamento agressivo", "meios de contenção adequados", "risco para a segurança",
  "condições adequadas") are `Bool` inputs.
* Prison durations use the `Law.Penal.Frames` convention (days, 1 year = 360 days); the default fine ceiling of
  the Código Penal (art. 47 n.º 1, 360 days) is `Law.Penal.Frames.fineMax`, and attempt punishability by default
  (art. 23 n.º 1, "pena superior a 3 anos") is `Law.Penal.Frames.attemptPunishable` (art. 34 makes the CP apply
  subsidiarily).
* Art. 38: every alínea is a "contraordenação económica grave" under the RJCE. The RJCE amount table is not in the DB
  text read here, so the class is the output and the amount is out of scope.

## Findings
None.

## Notes (not findings)
* Art. 5 n.º 2 b) (vigor 2019-10-25) lists "crimes contra animais de companhia" as an indicator of lack of
  idoneidade, but the automatic-lapse list of art. 6-A n.º 2 (vigor 2013-08-03) does not: a licence holder
  convicted of such a crime keeps the licence until it expires (at most one year, art. 6-A n.º 1)
  (`art6A_list_strictly_narrower`). Not a finding: CP art. 388-A n.º 1 a) (read from the DB) lets the court
  deprive the offender of the right to keep companion animals, and renewal re-tests idoneidade.
* Art. 5 n.º 4 b) uses "igual ou superior a quatro meses", art. 16 n.º 2 "por mais de quatro meses": a stay of
  exactly four months triggers sterilisation under art. 5 but not under art. 16 (`stay_exactly_four_months`).
  Both duties can be met together (art. 5 is the stricter one), so no conflict.
* Art. 38 j) sanctions "o não envio pelo médico veterinário da declaração prevista no artigo 19.º", but art. 19
  n.º 5 puts the duty to present the declaration on the detentor; the first limb of j) has no matching duty.
  Art. 38 g) and i) overlap on non-sterilisation under art. 19 (same class, harmless).
* Art. 29 n.º 3 cites "alínea e) do n.º 1 do artigo 30.º-A"; art. 30-A has no numbered paragraphs (alínea e) is
  the suspension of licences). Harmless slip.
* Art. 31 n.º 3 is necessary: the n.º 1 maximum is exactly 3 years, so CP art. 23 n.º 1 would not punish the
  attempt (`art31_n3_needed`); art. 32 n.º 3 is redundant for the n.º 2 frame (2 to 10 years,
  `art32_n2_attempt_by_default`). Art. 33-A's "multa até 360 dias" equals the CP default.
* Art. 33 (grave injury, crime) and art. 38 r) (non-grave injury, contraordenação) partition negligent injuries
  caused by an animal (`negligent_injury_partition`).
* Art. 13 n.º 3 exempts only "cães potencialmente perigosos": a dog classified as dangerous must use containment
  even in therapy or hunting (`art13_n3_not_for_dangerous`).
* The age windows for the licence (3–6 months), the sterilisation of art. 19 n.º 3 (4–6) and the start of training
  (6–12) have only month 6 in common (`age_windows_meet_only_at_6`).
* Art. 45: the chapter IV (training) starts on 2010-04-29, after the rest of the act (2010-01-01)
  (`chapterIV_after_rest`); art. 43's 180 days, counted from the entry into force, end on 2010-06-30 (spent).

## Left out
Art. 3 d), e) (list of authorities, centro de recolha) beyond an enumeration; art. 5-A n.ºs 1–2, art. 26 n.ºs 2–3
(content of training and tests, set by portaria); art. 13 n.º 4 (municipal zones: inputs); art. 14 n.º 2
(reporting duty, no period beyond "imediatamente"); art. 16 n.º 1 (conditions set by portaria); art. 25 n.ºs 5–6
only as a flag; art. 28 n.ºs 3–4; art. 33-A n.ºs 3–7, 9 (testing procedure and disobedience).
-/

namespace Law.Acts.DL_315_2009.P007

open Law

/-! ## Art. 3 — definitions -/

/-- Facts relevant to the art. 3 b) classification of an animal as dangerous. -/
structure DangerFacts where
  bitAttackedOrHarmedPerson : Bool
  seriouslyInjuredOrKilledAnimal : Bool
  insideHolderRealProperty : Bool
  declaredAggressiveByHolder : Bool
  deemedRiskByAuthority : Bool

/-- Source: DL 315/2009 [decreto] art. 3 b) (vigor 1900-01-01). «Animal perigoso»: any of i) to iv); for ii) the
injury/killing of another animal counts only outside the holder's real property. -/
def animalPerigoso (f : DangerFacts) : Bool :=
  f.bitAttackedOrHarmedPerson
  || (f.seriouslyInjuredOrKilledAnimal && !f.insideHolderRealProperty)
  || f.declaredAggressiveByHolder
  || f.deemedRiskByAuthority

/-- Source: DL 315/2009 [decreto] art. 3 c) (vigor 1900-01-01). «Animal potencialmente perigoso»: capable of
causing injury or death by species, behaviour, size or jaw power (judgment), which includes ("nomeadamente") dogs of
the breeds listed by portaria and their crosses. -/
def animalPotencialmentePerigoso (riskFromCharacteristics listedBreedOrCross : Bool) : Bool :=
  riskFromCharacteristics || listedBreedOrCross

/-- Source: DL 315/2009 [decreto] art. 3 d) (vigor 1900-01-01). The competent authorities. -/
inductive Authority
  | dgv | municipalVet | camaraMunicipal | juntaFreguesia | gnr | psp | policiaMunicipal | policiaMaritima
  deriving DecidableEq, Repr

/-- Source: DL 315/2009 [decreto] art. 3 f) (vigor 1900-01-01). «Detentor»: a natural person over 16 (read as
age ≥ 16) with the duty of supervision or custody, even temporary, of a (potentially) dangerous animal. -/
def isDetentor (naturalPerson : Bool) (ageYears : Nat) (supervisionOrCustody : Bool) : Bool :=
  naturalPerson && decide (16 ≤ ageYears) && supervisionOrCustody

/-! ## Crimes relevant to idoneidade (art. 5 n.º 2 b), art. 6-A n.º 2, art. 25 n.º 2 c)) -/

/-- Categories of final criminal conviction named in arts. 5 and 6-A. -/
inductive Crime
  | thisDecree | negligentHomicide | intentionalAgainstLife | intentionalPhysicalIntegrity
  | intentionalPersonalLiberty | intentionalSexual | intentionalPublicHealth | intentionalPublicPeace
  | drugTrafficking | humanTrafficking | armsTrafficking | againstCompanionAnimals | otherViolentIntentional
  | other
  deriving DecidableEq, Repr

/-- Source: DL 315/2009 [decreto] art. 5 n.º 2 b) (vigor 2019-10-25). A final conviction for one of these crimes is
an indicator ("indício") of lack of idoneidade. -/
def art5IndicatesUnfitness : Crime → Bool
  | .other => false
  | _ => true

/-- Source: DL 315/2009 [decreto] art. 6-A n.º 2 (vigor 2013-08-03). A final conviction for one of these crimes makes
the licence lapse automatically (the list omits crimes against companion animals). -/
def art6ALapses : Crime → Bool
  | .other => false
  | .againstCompanionAnimals => false
  | _ => true

theorem art6A_list_strictly_narrower :
    (∀ c, art6ALapses c = true → art5IndicatesUnfitness c = true) ∧
    (∀ c, art5IndicatesUnfitness c = true ∧ art6ALapses c = false ↔ c = .againstCompanionAnimals) := by
  refine ⟨fun c => ?_, fun c => ?_⟩ <;> cases c <;> decide

/-! ## Art. 5 — licence for dangerous or potentially dangerous dogs -/

/-- Source: DL 315/2009 [decreto] art. 5 n.º 1 (vigor 2019-10-25). The licence is issued by the junta de freguesia
between 3 and 6 months of age of the dog. -/
def licenceAgeWindow (ageMonths : Nat) : Bool := decide (3 ≤ ageMonths ∧ ageMonths ≤ 6)

/-- The file delivered under art. 5 n.º 2. -/
structure LicenceFile where
  termoResponsabilidade : Bool
  registoCriminal : Bool
  insuranceArt10 : Bool
  sterilisationApplicable : Bool
  sterilisationProof : Bool
  sanitaryBookletRabies : Bool
  trainingApproval : Bool
  identificationDocs : Bool
  /-- idoneidade, assessed by the junta (judgment; a listed conviction is only an indicator) -/
  idoneous : Bool

/-- Source: DL 315/2009 [decreto] art. 5 n.ºs 1-2 (vigor 2019-10-25). The licence may be issued when the dog's age is
in the window, every document a) to f) (d) only "quando aplicável") and the identification documents are delivered,
and the holder's idoneidade is shown. -/
def licenceGrantable (ageMonths : Nat) (f : LicenceFile) : Bool :=
  licenceAgeWindow ageMonths && f.termoResponsabilidade && f.registoCriminal && f.insuranceArt10
  && (!f.sterilisationApplicable || f.sterilisationProof) && f.sanitaryBookletRabies && f.trainingApproval
  && f.identificationDocs && f.idoneous

/-- Source: DL 315/2009 [decreto] art. 5 n.º 3 (vigor 2019-10-25). Whenever moving with the dog the holder must carry
the licence. -/
def movementCompliantN3 (carriesLicence : Bool) : Bool := carriesLicence

/-- Source: DL 315/2009 [decreto] art. 5 n.º 4 a)-b) (vigor 2019-10-25). A foreign national's temporary stay without
commercial purpose is short (n.º 4 a): registration proof + termo at entry) when it lasts less than four months. -/
def shortStay (entry departure : Date) : Bool := decide (departure < Law.Prazos.addMonths entry 4)

/-- Source: DL 315/2009 [decreto] art. 5 n.º 4 b) ii) (vigor 2019-10-25). For a stay of four months or more the
dog must be sterilised. -/
def art5SterilisationForStay (entry departure : Date) : Bool := !shortStay entry departure

/-- Source: DL 315/2009 [decreto] art. 5 n.º 4 b) ii) (vigor 2019-10-25). Sterilisation within 15 days (from the
presentation to the municipal vet, input) and proof sent within 15 days after the operation. -/
def art5StayStepsOnTime (presentation operation proofSent : Date) : Bool :=
  decide (operation ≤ presentation.addDays 15) && decide (proofSent ≤ operation.addDays 15)

/-- Source: DL 315/2009 [decreto] art. 5 n.º 5 (vigor 2019-10-25). Potentially dangerous dogs brought in for
reproduction must be registered in SIAC within 10 days after entry. -/
def siacRegistrationOnTime (entry registration : Date) : Bool := decide (registration ≤ entry.addDays 10)

/-! ## Art. 5-A — training certificate -/

/-- Source: DL 315/2009 [decreto] art. 5-A n.º 3 (vigor 2013-08-03). The DGAV communicates each certification of a
training entity electronically within 10 days. -/
def art5ACommunicationOnTime (certification communication : Date) : Bool :=
  decide (communication ≤ certification.addDays 10)

/-! ## Art. 6-A — licence validity -/

/-- Source: DL 315/2009 [decreto] art. 6-A n.º 1 (vigor 2013-08-03). The licence is valid for at most one year. -/
def validityOk (issue expiry : Date) : Bool := decide (expiry ≤ Law.Prazos.addMonths issue 12)

/-- Source: DL 315/2009 [decreto] art. 6-A n.ºs 1-2 (vigor 2013-08-03). The licence is in force on `t` when `t` is in
its validity period and no listed conviction has become final on or before `t` (automatic lapse). -/
def licenceInForce (issue expiry t : Date) (convictions : List (Date × Crime)) : Bool :=
  validityOk issue expiry && decide (issue ≤ t) && decide (t < expiry)
  && convictions.all (fun p => !(art6ALapses p.2 && decide (p.1 ≤ t)))

/-! ## Art. 12 — kennel security -/

/-- Source: DL 315/2009 [decreto] art. 12 n.ºs 1-2 (vigor 1900-01-01). Kennels must prevent escape and protect people,
animals and property (judgment); for dogs, fences of at least 2 m (200 cm) of resistant material, gaps of at most
5 cm, and visible warning signs outside the kennel and the holder's residence. -/
def kennelCompliant (isDog noEscapeAndSafe resistantMaterial : Bool) (fenceCm gapCm : Nat)
    (signsKennel signsResidence : Bool) : Bool :=
  noEscapeAndSafe &&
  (!isDog || (resistantMaterial && decide (200 ≤ fenceCm) && decide (gapCm ≤ 5) && signsKennel && signsResidence))

/-! ## Art. 13 — circulation -/

/-- An outing on a public road, public place or common part of a building. -/
structure Outing where
  conductedByHolder : Bool
  isDog : Bool
  /-- the dog is classified as potentially dangerous (and not as dangerous) -/
  potentiallyDangerousDogOnly : Bool
  therapyInDelimitedPlace : Bool
  hunting : Bool
  adequateContainer : Bool
  functionalMuzzle : Bool
  leashCm : Nat
  leashFixedToCollarOrHarness : Bool
  municipalExemptionN4 : Bool
  inProhibitedZoneN4 : Bool

/-- Source: DL 315/2009 [decreto] art. 13 n.º 2 (vigor 2013-08-03). Containment: an adequate box/cage, or for dogs a
functional muzzle with a short leash of at most 1 m (100 cm) fixed to a collar or harness. -/
def containmentOk (o : Outing) : Bool :=
  o.adequateContainer || (o.isDog && o.functionalMuzzle && decide (o.leashCm ≤ 100) && o.leashFixedToCollarOrHarness)

/-- Source: DL 315/2009 [decreto] art. 13 n.º 3 (vigor 2013-08-03). Only potentially dangerous dogs in social therapy
in a delimited place, or hunting, are dispensed from containment. -/
def containmentExempt (o : Outing) : Bool :=
  o.isDog && o.potentiallyDangerousDogOnly && (o.therapyInDelimitedPlace || o.hunting)

/-- Source: DL 315/2009 [decreto] art. 13 n.ºs 1-4 (vigor 2013-08-03). Lawful circulation: always conducted by the
holder, outside municipally prohibited zones, and with containment unless exempt (n.º 3) or under municipal
conditions without leash or muzzle (n.º 4, dogs). -/
def circulationOk (o : Outing) : Bool :=
  o.conductedByHolder && !o.inProhibitedZoneN4 &&
  (containmentOk o || containmentExempt o || (o.isDog && o.municipalExemptionN4))

theorem art13_n3_not_for_dangerous (o : Outing) (h : o.potentiallyDangerousDogOnly = false)
    (hc : containmentOk o = false) (hm : o.municipalExemptionN4 = false) : circulationOk o = false := by
  simp [circulationOk, containmentExempt, h, hc, hm]

/-! ## Art. 14 — aggression -/

/-- Source: DL 315/2009 [decreto] art. 14 n.º 1 (vigor 1900-01-01). An animal that injured a person is compulsorily
taken to an official collection centre at the holder's expense. -/
def compulsoryCollection (injuredPerson : Bool) : Bool := injuredPerson

/-- Where the junta records the aggression (art. 14 n.º 3). -/
inductive Registry | sicafe | otherCompetentDb
  deriving DecidableEq, Repr

/-- Source: DL 315/2009 [decreto] art. 14 n.º 3 (vigor 1900-01-01). The câmara tells the junta within 8 days; the
record goes to SICAFE for dogs and cats, otherwise to the competent database. -/
def art14Registry (dogOrCat : Bool) : Registry := if dogOrCat then .sicafe else .otherCompetentDb

/-- Source: DL 315/2009 [decreto] art. 14 n.º 3 (vigor 1900-01-01). -/
def art14CommunicationOnTime (occurrenceKnown communication : Date) : Bool :=
  decide (communication ≤ occurrenceKnown.addDays 8)

/-- Source: DL 315/2009 [decreto] art. 14 n.º 4 (vigor 1900-01-01). After notification the holder has 15 consecutive
days to deliver the art. 5 n.º 2 documents. -/
def art14DocumentsOnTime (notification delivery : Date) : Bool := decide (delivery ≤ notification.addDays 15)

/-! ## Art. 16 — entry into the national territory -/

/-- Source: DL 315/2009 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Listed-breed dogs (or crosses) not in an official
stud book, coming from abroad and staying more than four months, must be sterilised. -/
def art16SterilisationForStay (listedBreedOrCross inStudBook : Bool) (entry departure : Date) : Bool :=
  listedBreedOrCross && !inStudBook && decide (Law.Prazos.addMonths entry 4 < departure)

theorem stay_exactly_four_months :
    art5SterilisationForStay ⟨2024, 1, 10⟩ ⟨2024, 5, 10⟩ = true ∧
    art16SterilisationForStay true false ⟨2024, 1, 10⟩ ⟨2024, 5, 10⟩ = false := by decide

/-- Source: DL 315/2009 [decreto] art. 16 n.ºs 3-4 (vigor 1900-01-01). Import for reproduction needs DGV authorisation
requested 7 days ahead; silence for 7 days is tacit approval; the request carries stud-book proof and an authorised
lodging. -/
def art16Authorised (requested t : Date) (expressDecision : Option Bool) (studBookProof lodging : Bool) : Bool :=
  studBookProof && lodging &&
  match expressDecision with
  | some b => b
  | none => decide (requested.addDays 7 ≤ t)

theorem art16_tacit_after_7_days (r : Date) :
    art16Authorised r (r.addDays 7) none true true = true := by
  simp [art16Authorised]; exact Nat.le_refl _

/-- Consequence of an unlawful entry (art. 16 n.º 5). -/
inductive EntryOutcome | reexpedition | slaughter
  deriving DecidableEq, Repr

/-- Source: DL 315/2009 [decreto] art. 16 n.º 5 (vigor 1900-01-01). Re-expedition if the holder opts for it within 5
days, otherwise slaughter; costs on the holder in both cases. -/
def art16Outcome (notified : Date) (optedReexpedition : Option Date) : EntryOutcome :=
  match optedReexpedition with
  | some d => if d ≤ notified.addDays 5 then .reexpedition else .slaughter
  | none => .slaughter

/-! ## Art. 18 and 19 — breeding -/

/-- Source: DL 315/2009 [decreto] art. 18 n.º 1 (vigor 1900-01-01) and art. 19 n.º 1 (vigor 1900-01-01). Dangerous or
aggressive dogs may not breed; potentially dangerous dogs breed only after passing the breed club's aptitude test. -/
def mayBreed (dangerous aggressive potentiallyDangerous passedAptitudeTest : Bool) : Bool :=
  !dangerous && !aggressive && (!potentiallyDangerous || passedAptitudeTest)

/-- Source: DL 315/2009 [decreto] art. 18 n.º 2 (vigor 1900-01-01) and art. 20 n.º 3 (vigor 1900-01-01). For-profit
lodging centres keep litter records for five years and sales records for at least five years. -/
def centreRecordsOk (litterYears salesYears : Nat) : Bool := decide (5 ≤ litterYears ∧ 5 ≤ salesYears)

/-- Source: DL 315/2009 [decreto] art. 18 n.º 3 (vigor 1900-01-01). Litters of potentially dangerous dogs can be
entered in a stud book only if the decree was complied with. -/
def litterRegistrable (decreeComplied : Bool) : Bool := decreeComplied

/-- Source: DL 315/2009 [decreto] art. 19 n.ºs 2-4 (vigor 1900-01-01). Sterilisation is due for dangerous or aggressive
dogs (n.º 2), listed-breed dogs or crosses not in a stud book (n.º 3), and dogs ordered by the DGV (n.º 4). -/
def mustSterilise (dangerous aggressive listedNotInStudBook dgvOrder : Bool) : Bool :=
  dangerous || aggressive || listedNotInStudBook || dgvOrder

/-- Source: DL 315/2009 [decreto] art. 19 n.º 3 (vigor 1900-01-01). Sterilisation window: 4 to 6 months of age. -/
def art19N3Window (ageMonths : Nat) : Bool := decide (4 ≤ ageMonths ∧ ageMonths ≤ 6)

/-- Source: DL 315/2009 [decreto] art. 19 n.º 4 (vigor 1900-01-01). A DGV order is executed within 30 days of
notification. -/
def art19N4OnTime (notification operation : Date) : Bool := decide (operation ≤ notification.addDays 30)

/-- Source: DL 315/2009 [decreto] art. 19 n.º 5 (vigor 1900-01-01). The vet's declaration is presented at the junta
within 15 days after the sterilisation, or (if the dog was unfit, b)) by the end of the deadline. -/
def art19DeclarationOnTime (sterilised : Bool) (operationOrDeadline declaration : Date) : Bool :=
  if sterilised then decide (declaration ≤ operationOrDeadline.addDays 15)
  else decide (declaration ≤ operationOrDeadline)

/-- Source: DL 315/2009 [decreto] art. 19 n.º 7 (vigor 1900-01-01). The câmara helps with n.º 3/n.º 4 sterilisations
when the holder proves he cannot bear the cost. -/
def municipalSupport (n3OrN4 cannotAfford : Bool) : Bool := n3OrN4 && cannotAfford

/-! ## Art. 20 — trade -/

/-- Source: DL 315/2009 [decreto] art. 20 n.ºs 1-2 (vigor 1900-01-01). Sale or transfer of a potentially dangerous
dog only through a DGV-licensed for-profit centre, delivered with electronic ID and SICAFE registration in the final
holder's name, prior stud-book registration, and the art. 5 licence. -/
def deliveryLawful (licensedCentre electronicIdAndSicafe studBook holderLicence : Bool) : Bool :=
  licensedCentre && electronicIdAndSicafe && studBook && holderLicence

/-- Source: DL 315/2009 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Trade and advertising of dangerous animals are
prohibited, except for scientific purposes with prior DGV authorisation. -/
def dangerousTradeLawful (scientific dgvAuthorised : Bool) : Bool := scientific && dgvAuthorised

/-! ## Art. 21 — training -/

/-- Source: DL 315/2009 [decreto] art. 21 n.ºs 1-2 (vigor 2013-08-03). Training (never aimed at fights or
aggressiveness) starts between 6 and 12 months of age. -/
def trainingCompliant (startAgeMonths : Nat) (aimsAtFightsOrAggression : Bool) : Bool :=
  decide (6 ≤ startAgeMonths ∧ startAgeMonths ≤ 12) && !aimsAtFightsOrAggression

theorem age_windows_meet_only_at_6 (a : Nat) :
    (licenceAgeWindow a && art19N3Window a && trainingCompliant a false) = true ↔ a = 6 := by
  simp [licenceAgeWindow, art19N3Window, trainingCompliant]; omega

/-! ## Art. 25, 26, 28, 29 — trainers -/

/-- Source: DL 315/2009 [decreto] art. 25 n.º 2 c) (vigor 2013-08-03). No final conviction for an art. 5 n.º 2 b)
crime less than five years before the application. -/
def noRecentConviction (application : Date) (convictions : List (Date × Crime)) : Bool :=
  convictions.all (fun p => !art5IndicatesUnfitness p.2 || decide (Law.Prazos.addMonths p.1 60 ≤ application))

/-- Source: DL 315/2009 [decreto] art. 25 n.ºs 2, 5 (vigor 2013-08-03). Requirements for the trainer title: adult and
not interdicted (a), 12th grade or equivalent (b), no recent conviction (c), qualification certificate (d); an EU/EEA
trainer qualified abroad (n.º 5) proves a) and c) besides the Lei 9/2009 recognition (input). -/
def trainerTitleEligible (adultNotInterdicted : Bool) (schoolYears : Nat) (equivalent : Bool) (application : Date)
    (convictions : List (Date × Crime)) (certificate euQualifiedAbroad recognised : Bool) : Bool :=
  if euQualifiedAbroad then adultNotInterdicted && noRecentConviction application convictions && recognised
  else adultNotInterdicted && (decide (12 ≤ schoolYears) || equivalent)
    && noRecentConviction application convictions && certificate

/-- Status of a title application (art. 25 n.º 4). -/
inductive AppStatus | granted | refused | pendingOverdue | pending
  deriving DecidableEq, Repr

/-- Source: DL 315/2009 [decreto] art. 25 n.º 4 (vigor 2013-08-03). The DGAV decides within 20 days; silence is never
tacit approval (the applicant may go to the administrative courts). -/
def art25Status (filed t : Date) (decision : Option Bool) : AppStatus :=
  match decision with
  | some true => .granted
  | some false => .refused
  | none => if filed.addDays 20 < t then .pendingOverdue else .pending

theorem art25_no_tacit_approval (f t : Date) : art25Status f t none ≠ .granted := by
  simp only [art25Status]; split <;> decide

/-- Source: DL 315/2009 [decreto] art. 26 n.º 1 (vigor 1900-01-01). The certificate is issued after passing theoretical
and practical tests and is notified to the DGAV within 10 days. -/
def art26CertificateOk (passedTheory passedPractice : Bool) (issued notified : Date) : Bool :=
  passedTheory && passedPractice && decide (notified ≤ issued.addDays 10)

/-- Source: DL 315/2009 [decreto] art. 28 n.ºs 1-2 (vigor 2013-08-03). Trainers keep the training register at least 10
years; a training certificate is issued only when training was completed with success. -/
def trainerRegisterOk (yearsKept : Nat) : Bool := decide (10 ≤ yearsKept)

/-- Source: DL 315/2009 [decreto] art. 28 n.º 2 (vigor 2013-08-03). -/
def trainingCertificateDue (completedWithSuccess : Bool) : Bool := completedWithSuccess

/-- A conviction of a title holder for art. 29 n.º 2. -/
structure TrainerConviction where
  whileHoldingTitle : Bool
  intentionalAgainstPersonalGoods : Bool
  prisonMaxDays : Nat
  againstPublicPeace : Bool
  thisDecreeCrime : Bool

/-- Source: DL 315/2009 [decreto] art. 29 n.ºs 1-2 (vigor 2013-08-03). Suspension or cancellation of the title may be
ordered for breach of the decree or violence to animals (n.º 1, judgment) or for a final conviction, while holding the
title, for an intentional crime against personal legal goods punishable with prison of 3 years or more, a crime
against public peace, or a crime of this decree (n.º 2). -/
def titleSanctionable (breachOrViolenceN1 : Bool) (c : TrainerConviction) : Bool :=
  breachOrViolenceN1 ||
  (c.whileHoldingTitle &&
    ((c.intentionalAgainstPersonalGoods && decide (3 * Law.Penal.Frames.year ≤ c.prisonMaxDays))
      || c.againstPublicPeace || c.thisDecreeCrime))

/-- Source: DL 315/2009 [decreto] art. 29 n.º 3 (vigor 2013-08-03). On suspension or cancellation the title must be
handed to the DGAV immediately, failing which it is cassado. -/
def titleCassado (sanctioned handedImmediately : Bool) : Bool := sanctioned && !handedImmediately

/-! ## Art. 31 to 33-A — crimes -/

/-- A criminal frame: prison range in days (`Law.Penal.Frames` convention), and optional alternative fine ceiling in
days. -/
structure Frame where
  prisonMinDays : Nat
  prisonMaxDays : Nat
  fineMaxDays : Option Nat
  deriving DecidableEq, Repr

open Law.Penal.Frames (year fineMax prisonMin attemptPunishable)

/-- Source: DL 315/2009 [decreto] art. 31 n.ºs 1, 4 (vigor 2013-08-03). Promoting animal fights: prison up to 3 years
or fine (CP default ceiling); none for DGAV-authorised cultural events protecting public and animal health. -/
def art31Promote (authorisedCulturalEvent : Bool) : Option Frame :=
  if authorisedCulturalEvent then none else some ⟨prisonMin, 3 * year, some fineMax⟩

/-- Source: DL 315/2009 [decreto] art. 31 n.ºs 2, 4 (vigor 2013-08-03). Taking part with animals: prison up to 2 years
or fine, same exception. -/
def art31Participate (authorisedCulturalEvent : Bool) : Option Frame :=
  if authorisedCulturalEvent then none else some ⟨prisonMin, 2 * year, some fineMax⟩

/-- Source: DL 315/2009 [decreto] art. 31 n.º 3 (vigor 2013-08-03) and art. 32 n.º 3 (vigor 1900-01-01). Attempt is
punishable for these crimes by express provision. -/
def attemptExpresslyPunishable : Bool := true

/-- Source: DL 315/2009 [decreto] art. 32 n.ºs 1-2 (vigor 1900-01-01). Injuring a person by inciting an animal: prison
up to 3 years or fine; 2 to 10 years (no fine) if the injuries are grave. -/
def art32Frame (grave : Bool) : Frame :=
  if grave then ⟨2 * year, 10 * year, none⟩ else ⟨prisonMin, 3 * year, some fineMax⟩

/-- Source: DL 315/2009 [decreto] art. 33 (vigor 1900-01-01). Negligent grave injury caused by an animal: prison up to
2 years or fine up to 240 days. -/
def art33Frame : Frame := ⟨prisonMin, 2 * year, some 240⟩

/-- Source: DL 315/2009 [decreto] art. 33-A n.ºs 1-2 (vigor 2013-08-03). Circulating with a (potentially) dangerous
animal with blood alcohol ≥ 1,2 g/l (120 cg/l), or unable to supervise it under drugs, even negligently: prison up to
1 year or fine up to 360 days. -/
def art33ACrime (bacCgPerL : Nat) (underDrugsUnableToSupervise : Bool) : Option Frame :=
  if 120 ≤ bacCgPerL || underDrugsUnableToSupervise then some ⟨prisonMin, 1 * year, some 360⟩ else none

/-- Source: DL 315/2009 [decreto] art. 33-A n.º 8 (vigor 2013-08-03). The test costs are charged to the suspect when
the tests prove ≥ 1,2 g/l or drug influence. -/
def art33ACostsCharged (bacCgPerL : Nat) (drugInfluenceProven : Bool) : Bool :=
  decide (120 ≤ bacCgPerL) || drugInfluenceProven

theorem art31_n3_needed : ¬ attemptPunishable (3 * year) := by
  unfold attemptPunishable year; omega

theorem art32_n2_attempt_by_default : attemptPunishable (art32Frame true).prisonMaxDays := by
  simp [art32Frame, attemptPunishable, year]

theorem art33A_fine_is_cp_default : (art33ACrime 120 false).bind Frame.fineMaxDays = some fineMax := by
  decide

/-! ## Art. 38 — contraordenações -/

/-- The alíneas of art. 38 n.º 1. -/
inductive Art38 | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r
  deriving DecidableEq, Repr

/-- RJCE classes. -/
inductive EconClass | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 315/2009 [decreto] art. 38 n.º 1 (vigor 2021-07-28). Every listed offence is a contraordenação
económica grave under the RJCE. -/
def art38Class (_ : Art38) : EconClass := .grave

/-- Source: DL 315/2009 [decreto] art. 38 n.º 2 (vigor 2021-07-28). Attempt and negligence are punishable (under the
RJCE). -/
def art38AttemptAndNegligencePunishable : Bool := true

/-- Source: DL 315/2009 [decreto] art. 38 n.º 1 d) (vigor 2021-07-28). Circulation is an offence when the animal is not
accompanied by a person of 16 or more (liability on the holder who allows it), lacks art. 13 containment, or is in a
signposted prohibited zone. -/
def art38dOffence (accompanied : Bool) (companionAgeYears : Nat) (containment inProhibitedZone : Bool) : Bool :=
  !(accompanied && decide (16 ≤ companionAgeYears)) || !containment || inProhibitedZone

/-- How a negligent injury to a person by an animal is treated. -/
inductive InjuryTreatment | crimeArt33 | contraOrdArt38r
  deriving DecidableEq, Repr

/-- Source: DL 315/2009 [decreto] art. 38 n.º 1 r) (vigor 2021-07-28) with art. 33 (vigor 1900-01-01). Negligent
injury: grave → crime (art. 33); not grave → contraordenação (art. 38 r)). -/
def negligentInjury (grave : Bool) : InjuryTreatment := if grave then .crimeArt33 else .contraOrdArt38r

theorem negligent_injury_partition (g : Bool) :
    (negligentInjury g = .crimeArt33 ↔ g = true) ∧ (negligentInjury g = .contraOrdArt38r ↔ g = false) := by
  cases g <;> decide

/-! ## Art. 43 and 45 — transitional and entry into force -/

/-- Source: DL 315/2009 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Entry into force on 1 January 2010. -/
def entryIntoForce : Date := ⟨2010, 1, 1⟩

/-- Publication date of the act (DR n.º 210/2009, Série I, 2009-10-29). -/
def publication : Date := ⟨2009, 10, 29⟩

/-- Source: DL 315/2009 [decreto] art. 45 n.º 2 (vigor 1900-01-01). Chapter IV enters into force six months after
publication. -/
def chapterIVInForce : Date := Law.Prazos.addMonths publication 6

theorem chapterIV_after_rest : chapterIVInForce = ⟨2010, 4, 29⟩ ∧ entryIntoForce < chapterIVInForce := by
  decide

/-- Source: DL 315/2009 [decreto] art. 43 (vigor 1900-01-01). For-profit centres breeding potentially dangerous dogs
have 180 days (counted from the entry into force) to adapt to the reinforced security measures, or are closed. -/
def art43Deadline : Date := entryIntoForce.addDays 180

/-- Source: DL 315/2009 [decreto] art. 43 (vigor 1900-01-01). -/
def art43Closure (adapted : Bool) (t : Date) : Bool := !adapted && decide (art43Deadline < t)

theorem art43_deadline : art43Deadline = ⟨2010, 6, 30⟩ := by decide +kernel

end Law.Acts.DL_315_2009.P007
