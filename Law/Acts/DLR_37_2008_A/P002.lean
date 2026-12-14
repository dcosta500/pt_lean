import Law.Common

/-!
# DLR 37/2008/A (decreto), batch 002: tourada à corda (Capítulo XIII, artigos 57 a 79-F)

## Articles formalized
* art. 57 (estacionamento e circulação de veículos): n.ºs 1 to 4.
* art. 60 (peso e idade): the bull's age and condition.
* art. 63 (enjaulamento, gaiolas): n.ºs 1 to 8 (time caged, shade, cage condition, who may be near / on the cages).
* art. 64 (embolamento, descanso): n.ºs 1 to 3.
* art. 67 (validade da certificação veterinária).
* art. 70 (pastores): n.ºs 1 and 2.
* art. 72 (licença): n.ºs 1 to 7 (request, documents, insurance, deadlines, fees).
* art. 72-A (proibição e cancelamento): n.ºs 1 to 3.
* art. 74 (publicidade): n.ºs 1 and 2.
* art. 77 (delegados municipais): n.ºs 1 to 4 (appointment, age, five-year list, jury).
* art. 77-A (funções do delegado): n.ºs 1, 3 and 4.
* art. 79 (normas gerais): all numbers (general coima, promoter, recidivism, aggravation, negligence/attempt).
* art. 79-B, 79-C, 79-D, 79-E, 79-F: the coima frames and accessory sanctions.

## Modelling choices and readings
* Money is `Cents`; `euro n` = n euros. A coima frame is `Frame` (lo, hi), both inclusive.
* Facts the text leaves to judgment ("estado de carnes compatível", "necessária à segurança", "menor período de tempo
  possível", "pessoas idóneas", "especiais necessidades de ordem pública") are `Bool` inputs.
* Art. 57 n.º 1: the area is "dentro dos limites do percurso" or up to 5 m beyond the outermost line; `inCourse`
  covers the first, the distance (metres beyond the outermost line, ignored when `inCourse`) the second, inclusive of 5 m.
* Art. 60: "três anos de idade" is 36 completed months.
* Art. 64 n.º 3: "Nos oito dias subsequentes ao da corrida" are the eight calendar days after the day of the run, so
  the bull may run again from the ninth day (`mayRunAgain`).
* Art. 67: the three days are counted from the date of the clinical act, which is day 0, so the certificate is valid
  up to day 3. The reading that counts the act's day as day 1 (valid up to day 2) is `certValidInclusive`; they
  differ only on day 3 (`cert_readings_differ_only_on_day_3`).
* Art. 70 n.º 1: "no mínimo sete", with at least three in the middle and four at the end of the rope.
* Art. 72: the filing and collection periods count working days as given (a count is an input, no calendar). The
  insurance of n.º 4 is treated as a condition for issuing; the president's discretion in n.º 5 is the input
  `ambulanceImposed`.
* Art. 72-A n.º 3 a): "cinco dias imediatos à extinção da razão" are the five days after the day the reason ends.
* Art. 74 n.º 1: "Até vinte e quatro horas antes" is read as a deadline: the announcement is made at least 24 h
  before the start.
* Art. 77 n.º 3: the five-year validity runs to the fifth anniversary of the inclusion (inclusive); where that day
  does not exist (29 February) the last day of the month is taken.
* Art. 79 n.º 2: the promoter is the applicant if a licence was issued, otherwise whoever organised the event; for a
  committee or similar group, whoever signed the request.
* Art. 79 n.º 4: "agravadas num terço, no dobro e no triplo do valor da primeira coima" has two readings, in thirds
  of the first coima: reading A (to 4/3, 2, 3 times) and reading B (increase by 1/3, 2, 3 times, i.e. to 4/3, 3, 4
  times). They agree on the second offence and differ from the third (`aggravation_readings`). Amounts are in thirds of
  a cent, so exact. The text states no cap, so the aggravated coima can exceed the maximum of the frame
  (`aggravated_exceeds_general_max`).
* Art. 79 n.º 5: recidivism is a new offence on the same norm (n.º 6) from the date of notification up to 12 months
  later, inclusive.
* Art. 79-B: n.º 1 and 2 require a "forma deliberada"; n.º 5 makes negligence and attempt punishable too. The module
  reads n.º 5 as extending the same frames to those forms.
* Art. 79-E n.º 1: the words "em violação do disposto no n.º 3 do artigo 57.º" are read as attached to the circulation
  conduct only; parking on the course is forbidden by art. 57 n.º 2, and is read as covered by the same frame.
* Art. 79-F n.º 3: the accessory sanction is applied to the ganadeiro when the recidivist is the ganadeiro; this is an
  input (`agentIsGanadeiro`). It is triggered by any of arts. 60 to 67, including those with no frame in n.º 1 and 2.

## Findings
None. Cross-reference oddities, not defects of substance: art. 79-F n.º 3 refers to "o número anterior" for the
aggravation (that is art. 79 n.º 4), and n.º 4 to the "coima prevista no n.º 4 do artigo 79.º" (it is an aggravation,
the coima of the vendor is in art. 79-E).

## Left out
Art. 57 n.º 4 and art. 63 n.º 2 to 4 only as yes/no duties. Art. 70 n.º 3 (tasks of the pastores), art. 72 n.º 8
(revoked), art. 77 n.º 5 and 6 (gratificação fixed by the municipal organ), art. 77-A n.º 2 (list of the delegado's
tasks, no decidable condition) and art. 63 n.º 8 f) (revoked). Arts. 81 and 84 are in the triage file.
-/

namespace Law.Acts.DLR_37_2008_A.P002

open Law

/-- Euros as cents. -/
def euro (n : Int) : Cents := n * 100

/-- A coima frame, both bounds inclusive, in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

def Frame.contains (f : Frame) (c : Cents) : Bool := decide (f.lo ≤ c ∧ c ≤ f.hi)

/-- Both bounds multiplied by two. -/
def Frame.double (f : Frame) : Frame := ⟨2 * f.lo, 2 * f.hi⟩

/-! ## Art. 57 -/

/-- Source: DLR 37/2008/A [decreto] art. 57 n.º 1 (vigor 2018-05-12). Food and drink vehicles are banned (parking and
driving) during the tourada inside the course or up to 5 m beyond its outermost line. -/
def foodVehicleBanned (duringTourada isFoodVehicle inCourse : Bool) (metresBeyondOuterLine : Nat) : Bool :=
  duringTourada && isFoodVehicle && (inCourse || decide (metresBeyondOuterLine ≤ 5))

/-- Source: DLR 37/2008/A [decreto] art. 57 n.º 2 (vigor 2018-05-12). Motor vehicles and cycles may not park on the
course from the start to the end of the tourada. -/
def parkingBanned (motorOrCycle onCourse betweenStartAndEnd : Bool) : Bool :=
  motorOrCycle && onCourse && betweenStartAndEnd

/-- Source: DLR 37/2008/A [decreto] art. 57 n.º 3 (vigor 2018-05-12). Motor vehicles and cycles may not circulate in the
delimited course during the lide, unless there is a duly proved grave emergency. -/
def circulationBanned (motorOrCycle inDelimitedCourse duringLide graveEmergencyProved : Bool) : Bool :=
  motorOrCycle && inDelimitedCourse && duringLide && !graveEmergencyProved

/-- Source: DLR 37/2008/A [decreto] art. 57 n.º 4 (vigor 2018-05-12). The promoter supplies the gates and all the
needed road signs and sees to their installation, operation and prompt removal after the end. -/
def promoterRoadDutyMet (gatesSupplied signsNeeded signsSupplied installed operated removedPromptly : Bool) : Bool :=
  gatesSupplied && (!signsNeeded || signsSupplied) && installed && operated && removedPromptly

/-! ## Art. 60 -/

/-- Source: DLR 37/2008/A [decreto] art. 60 (vigor 2018-05-12). A bull may be run only if its condition is compatible
with the lide and it is at least three years (36 months) old. -/
def toiroMayRun (conditionCompatible : Bool) (ageMonths : Nat) : Bool :=
  conditionCompatible && decide (36 ≤ ageMonths)

/-! ## Art. 63 -/

/-- Source: DLR 37/2008/A [decreto] art. 63 n.º 1 (vigor 2018-05-12). Before the tourada the bull is caged as short a
time as possible, never more than two hours before the start, and sent to the site only when necessary. -/
def cagingBeforeOk (minutesBeforeStart : Nat) (asShortAsPossible sentOnlyWhenNecessary : Bool) : Bool :=
  decide (minutesBeforeStart ≤ 120) && asShortAsPossible && sentOnlyWhenNecessary

/-- Source: DLR 37/2008/A [decreto] art. 63 n.º 2 (vigor 2018-05-12). From caging until the bull returns to pasture the
cage is kept in the shade or as sheltered from the sun as possible. -/
def cagePlacementOk (inShadeOrSheltered : Bool) : Bool := inShadeOrSheltered

/-- Source: DLR 37/2008/A [decreto] art. 63 n.º 3 (vigor 2018-05-12). The promoter provides, at the site, a place in the
shade or as sheltered from the sun as possible. -/
def promoterShadeProvided (placeProvided : Bool) : Bool := placeProvided

/-- Source: DLR 37/2008/A [decreto] art. 63 n.º 4 (vigor 2018-05-12). The cage is in good repair and has the minimum
openings for ventilation. -/
def cageConditionOk (goodRepair hasMinimumVentilation : Bool) : Bool := goodRepair && hasMinimumVentilation

/-- Who is near the cages. -/
inductive Role
  | pastor
  | ganadeiro
  | ganadeiroRepresentative
  | veterinarianOrAnimalHealthTechnician
  | bullHandler
  | delegadoMunicipal
  | enforcementAgent
  | otherPerson
  deriving DecidableEq, Repr

/-- Source: DLR 37/2008/A [decreto] art. 63 n.º 5 (vigor 2018-05-12). While the bull is caged, any private person is
forbidden to bother it, except the ganadeiro, the pastores and enforcement agents acting in their functions. -/
def botheringProhibited (caged : Bool) (r : Role) (actingInFunctions : Bool) : Bool :=
  caged && !((r == .ganadeiro || r == .pastor || r == .enforcementAgent) && actingInFunctions)

/-- Source: DLR 37/2008/A [decreto] art. 63 n.º 6 (vigor 2018-05-12). After the end the bull is taken to pasture, caged
as short a time as possible, never more than two hours. -/
def cagingAfterOk (minutesAfterEnd : Nat) (asShortAsPossible : Bool) : Bool :=
  decide (minutesAfterEnd ≤ 120) && asShortAsPossible

/-- Source: DLR 37/2008/A [decreto] art. 63 n.º 8 (vigor 2018-05-12). The persons allowed to stay on the cages: pastores;
the ganadeiro or representative; a veterinarian or competent technician giving sanitary care; staff needed to bull,
release and collect the bull if authorised by the ganadeiro; the delegado municipal. -/
def mayStayOnCage (r : Role) (givingSanitaryCare authorisedByGanadeiro : Bool) : Bool :=
  match r with
  | .pastor => true
  | .ganadeiro => true
  | .ganadeiroRepresentative => true
  | .veterinarianOrAnimalHealthTechnician => givingSanitaryCare
  | .bullHandler => authorisedByGanadeiro
  | .delegadoMunicipal => true
  | .enforcementAgent => false
  | .otherPerson => false

/-- Source: DLR 37/2008/A [decreto] art. 63 n.º 7 (vigor 2018-05-12). From the start to the end of the tourada nobody may
stay on top of the bulls' cages, save the persons of n.º 8. -/
def stayingOnCageProhibited (betweenStartAndEnd : Bool) (r : Role) (givingSanitaryCare authorisedByGanadeiro : Bool) : Bool :=
  betweenStartAndEnd && !mayStayOnCage r givingSanitaryCare authorisedByGanadeiro

/-! ## Art. 64 -/

/-- Source: DLR 37/2008/A [decreto] art. 64 n.º 1 (vigor 2018-05-12). The bull is always run with leather or metal
balls, except bulls with manifestly blunt horns that cannot bear them, if authorised by the herd's veterinarian. -/
def embolamentoOk (emboladoLeatherOrMetal bluntHornsCannotBearBalls vetAuthorised : Bool) : Bool :=
  emboladoLeatherOrMetal || (bluntHornsCannotBearBalls && vetAuthorised)

/-- Source: DLR 37/2008/A [decreto] art. 64 n.º 2 (vigor 2018-05-12). A bull that loses a ball is withdrawn at once; the
withdrawal may not exceed ten minutes unless the animal's physical condition limits it. -/
def withdrawalOk (withdrawnAtOnce : Bool) (minutes : Nat) (physicalConditionLimits : Bool) : Bool :=
  withdrawnAtOnce && (physicalConditionLimits || decide (minutes ≤ 10))

/-- Source: DLR 37/2008/A [decreto] art. 64 n.º 2 (vigor 2018-05-12). The withdrawn bull may go out again if the time left
for the lide allows and the ganadeiro so decides. -/
def mayGoOutAgain (timeLeftAllows ganadeiroAgrees : Bool) : Bool := timeLeftAllows && ganadeiroAgrees

/-- Source: DLR 37/2008/A [decreto] art. 64 n.º 3 (vigor 2018-05-12). A bull may not run again in the eight days after the
day of the run: the earliest day is the ninth after it. -/
def mayRunAgain (lastRun next : Date) : Bool := decide (lastRun.toDays + 9 ≤ next.toDays)

/-- Source: DLR 37/2008/A [decreto] art. 77-A n.º 4 (vigor 2018-05-12). The date the delegado records on the animal's
identification document is the date from which the rest period of art. 64 n.º 3 is counted. -/
def mayRunAgainFromRecordedDate (recordedRunDate next : Date) : Bool := mayRunAgain recordedRunDate next

/-- Eight days after the run are barred, the ninth is free, for every pair of dates. -/
theorem rest_cliff (last next : Date) :
    (next.toDays ≤ last.toDays + 8 → mayRunAgain last next = false) ∧
    (last.toDays + 9 ≤ next.toDays → mayRunAgain last next = true) := by
  unfold mayRunAgain
  constructor <;> intro h <;> simp <;> omega

/-! ## Art. 67 -/

/-- Source: DLR 37/2008/A [decreto] art. 67 (vigor 2018-05-12). The certification of fitness for the lide, entered in the
bulletin and initialled by the veterinarian, is valid for three days counted from the date of the clinical act. -/
def certValid (registeredAndInitialled : Bool) (clinicalAct today : Date) : Bool :=
  registeredAndInitialled && decide (clinicalAct.toDays ≤ today.toDays ∧ today.toDays ≤ clinicalAct.toDays + 3)

/-- Source: DLR 37/2008/A [decreto] art. 67 (vigor 2018-05-12). Alternative reading: the day of the clinical act is the
first of the three days (valid up to day 2). -/
def certValidInclusive (registeredAndInitialled : Bool) (clinicalAct today : Date) : Bool :=
  registeredAndInitialled && decide (clinicalAct.toDays ≤ today.toDays ∧ today.toDays ≤ clinicalAct.toDays + 2)

/-- The two readings of "três dias" differ exactly on the third day after the act. -/
theorem cert_readings_differ_only_on_day_3 (clinicalAct today : Date) :
    (certValid true clinicalAct today = true ∧ certValidInclusive true clinicalAct today = false) ↔
      today.toDays = clinicalAct.toDays + 3 := by
  unfold certValid certValidInclusive
  simp only [Bool.true_and, decide_eq_true_eq, decide_eq_false_iff_not]
  omega

/-! ## Art. 70 -/

/-- Source: DLR 37/2008/A [decreto] art. 70 n.º 1 (vigor 2018-05-12). At least seven pastores per tourada, three in the
middle and four at the end of the rope. -/
def pastoresEnough (total inMiddle atEnd : Nat) : Bool :=
  decide (7 ≤ total ∧ 3 ≤ inMiddle ∧ 4 ≤ atEnd)

/-- Source: DLR 37/2008/A [decreto] art. 70 n.º 2 (vigor 2018-05-12). A pastor is at least 18, except in the popular
variety called bezerrada. -/
def mayActAsPastor (ageYears : Nat) (bezerrada : Bool) : Bool :=
  decide (18 ≤ ageYears) || bezerrada

/-! ## Art. 72 -/

/-- Documents and facts of a licence request (art. 72 n.º 1 to 3). -/
structure LicenceRequest where
  traditional : Bool
  signedByCommitteePresident : Bool
  signedByPromoter : Bool
  /-- working days between filing and the tourada -/
  workingDaysBefore : Nat
  juntaInfoProvided : Bool
  /-- for a traditional tourada: the info states the applicant belongs to the festival committee and no impediment exists -/
  juntaAttestsMemberNoImpediment : Bool
  gadoInGenealogicalOrZootechnicalRegister : Bool
  pyrotechnicsDeclarationProvided : Bool
  pspDeclaresPyrotechnicsLegallyImpossible : Bool
  pspInfoNoPublicOrderImpediment : Bool
  inMaritimeAuthorityArea : Bool
  maritimeAuthorityInfoRequested : Bool

/-- Source: DLR 37/2008/A [decreto] art. 72 n.º 1 (vigor 2023-05-12). The written request is signed by the president of
the festival committee for traditional touradas, by the promoter otherwise. (The president of the câmara issues it.) -/
def requestSignedOk (r : LicenceRequest) : Bool :=
  if r.traditional then r.signedByCommitteePresident else r.signedByPromoter

/-- Source: DLR 37/2008/A [decreto] art. 72 n.º 2 (vigor 2023-05-12). The request is filed at least ten working days
before the tourada with the compulsory documents a) to e). -/
def requestFiledOk (r : LicenceRequest) : Bool :=
  decide (10 ≤ r.workingDaysBefore) &&
  (if r.traditional then r.juntaInfoProvided && r.juntaAttestsMemberNoImpediment else r.juntaInfoProvided) &&
  r.gadoInGenealogicalOrZootechnicalRegister &&
  (r.pyrotechnicsDeclarationProvided || r.pspDeclaresPyrotechnicsLegallyImpossible) &&
  r.pspInfoNoPublicOrderImpediment

/-- Source: DLR 37/2008/A [decreto] art. 72 n.º 3 (vigor 2023-05-12). On beaches, ports or slipways under the national
maritime authority, the police information of n.º 2 e) must also be requested from the maritime authorities. -/
def maritimeInfoRequestedOk (r : LicenceRequest) : Bool :=
  !r.inMaritimeAuthorityArea || r.maritimeAuthorityInfoRequested

/-- Source: DLR 37/2008/A [decreto] art. 72 n.º 4 (vigor 2023-05-12). The licence is conditional on a civil liability
policy of at least 5000 euros and, if pyrotechnics are used, a receipt for a rocket liability insurance of at least 5000 euros. -/
def insuranceConditionOk (liabilityInsuredCents : Cents) (usesPyrotechnics : Bool) (pyroInsuredCents : Cents) : Bool :=
  decide (euro 5000 ≤ liabilityInsuredCents) && (!usesPyrotechnics || decide (euro 5000 ≤ pyroInsuredCents))

/-- Source: DLR 37/2008/A [decreto] art. 72 n.º 5 (vigor 2023-05-12). The president may, for public safety, also require
proof that a preventive ambulance was requisitioned. -/
def ambulanceConditionOk (ambulanceImposed ambulanceProof : Bool) : Bool := !ambulanceImposed || ambulanceProof

/-- Source: DLR 37/2008/A [decreto] art. 72 n.º 6 (vigor 2023-05-12). The licence is collected at least three working days
before the tourada. -/
def licenceCollectedInTime (workingDaysBefore : Nat) : Bool := decide (3 ≤ workingDaysBefore)

/-- Source: DLR 37/2008/A [decreto] art. 72 n.º 7 (vigor 2023-05-12). The licence is issued only after the fees due are paid. -/
def feesPaidBeforeIssue (feesPaid : Bool) : Bool := feesPaid

/-- Source: DLR 37/2008/A [decreto] art. 72 n.º 4 (vigor 2023-05-12). The president issues the licence once the legal
requirements are verified, subject to the insurance, the optional ambulance proof (n.º 5) and the payment of fees (n.º 7). -/
def mayIssueLicence (r : LicenceRequest) (requirementsVerified : Bool) (liabilityInsuredCents : Cents)
    (usesPyrotechnics : Bool) (pyroInsuredCents : Cents) (ambulanceImposed ambulanceProof feesPaid : Bool) : Bool :=
  requestSignedOk r && requestFiledOk r && maritimeInfoRequestedOk r && requirementsVerified &&
  insuranceConditionOk liabilityInsuredCents usesPyrotechnics pyroInsuredCents &&
  ambulanceConditionOk ambulanceImposed ambulanceProof && feesPaidBeforeIssue feesPaid

/-! ## Art. 72-A -/

/-- Source: DLR 37/2008/A [decreto] art. 72-A n.º 1 (vigor 2023-05-12). Popular bullfighting events may not be held on the
day of an election or referendum or when national or regional mourning is decreed. -/
def holdingProhibited (electionOrReferendumDay nationalOrRegionalMourning : Bool) : Bool :=
  electionOrReferendumDay || nationalOrRegionalMourning

/-- Source: DLR 37/2008/A [decreto] art. 72-A n.º 2 (vigor 2023-05-12). The request may be refused, or an issued licence
suspended, when special public-order needs advise against the event. -/
def mayRefuseOrSuspend (publicOrderNeedsAdviseAgainst : Bool) : Bool := publicOrderNeedsAdviseAgainst

/-- The promoter's options after a cancellation (art. 72-A n.º 3). -/
inductive PromoterOption
  | rescheduleWithoutFees
  | refundOfFees
  deriving DecidableEq, Repr

/-- Source: DLR 37/2008/A [decreto] art. 72-A n.º 3 (vigor 2023-05-12). If a licence is cancelled under n.º 1 or 2 for
reasons not attributable to the promoter, the promoter may reschedule or ask for the fees back. -/
def optionAvailable (cancelledForReasonsNotAttributable : Bool) (_ : PromoterOption) : Bool :=
  cancelledForReasonsNotAttributable

/-- Source: DLR 37/2008/A [decreto] art. 72-A n.º 3 a) (vigor 2023-05-12). The rescheduled event is held in one of the
five days right after the reason ceased, with no additional fees. -/
def rescheduleDateOk (reasonEnded newDate : Date) : Bool :=
  decide (reasonEnded.toDays + 1 ≤ newDate.toDays ∧ newDate.toDays ≤ reasonEnded.toDays + 5)

/-! ## Art. 74 -/

/-- Source: DLR 37/2008/A [decreto] art. 74 n.º 1 (vigor 2018-05-12). The promoter announces the tourada at least 24 hours
before in local media or, if there is none, in the usual places, stating day, hour, place and alternative traffic route. -/
def publicityOk (hoursBefore : Nat) (localMediaExists inLocalMedia inUsualPlaces : Bool)
    (statesDay statesHour statesPlace statesAlternativeRoute : Bool) : Bool :=
  decide (24 ≤ hoursBefore) && (if localMediaExists then inLocalMedia else inUsualPlaces) &&
  statesDay && statesHour && statesPlace && statesAlternativeRoute

/-- Source: DLR 37/2008/A [decreto] art. 74 n.º 2 (vigor 2018-05-12). A cattle wait or bull release must also be publicly
announced by the promoter by notice before it begins. -/
def espeiraOrLargadaNoticeOk (isEsperaOrLargada noticeBeforeStart : Bool) : Bool :=
  !isEsperaOrLargada || noticeBeforeStart

/-! ## Art. 77 and 77-A -/

/-- Same day and month `n` years later; the last day of the month if that day does not exist. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Source: DLR 37/2008/A [decreto] art. 77 n.º 3 (vigor 2018-05-12). Inclusion on the list of delegados is valid for five
years (to the fifth anniversary, inclusive). -/
def listInclusionValid (inclusion today : Date) : Bool :=
  decide (inclusion.toDays ≤ today.toDays ∧ today.toDays ≤ (addYears inclusion 5).toDays)

/-- Source: DLR 37/2008/A [decreto] art. 77 n.º 1 and 2 (vigor 2018-05-12). A delegado is chosen by the câmara, one per
tourada, by draw from the list, and must be at least 18. -/
def delegadoAppointmentOk (ageYears : Nat) (onValidList chosenByDrawWithRotation : Bool) : Bool :=
  decide (18 ≤ ageYears) && onValidList && chosenByDrawWithRotation

/-- Source: DLR 37/2008/A [decreto] art. 77 n.º 3 and 4 (vigor 2018-05-12). Renewal on the list needs a jury of three
personalities appointed by the president of the câmara, which decides on inclusion and renewal. -/
def juryValid (members : Nat) (appointedByPresident : Bool) : Bool :=
  decide (members = 3) && appointedByPresident

/-- Source: DLR 37/2008/A [decreto] art. 77-A n.º 1 (vigor 2018-05-12). The delegado is present at least one hour before
the start of the licensed event. -/
def delegadoPresentInTime (minutesBeforeStart : Nat) : Bool := decide (60 ≤ minutesBeforeStart)

/-- Source: DLR 37/2008/A [decreto] art. 77-A n.º 3 (vigor 2018-05-12). During the tourada the ganadeiro or representative
holds the identification documents of the animals run and shows them whenever the delegado asks. -/
def identityDocsDutyMet (holdsDocs requestedByDelegado presentedWhenRequested : Bool) : Bool :=
  holdsDocs && (!requestedByDelegado || presentedWhenRequested)

/-! ## Art. 79 -/

/-- Source: DLR 37/2008/A [decreto] art. 79 n.º 1 (vigor 1900-01-01). General coima, 150 to 1500 euros, for breaching the
regime when no specific coima is set. -/
def generalFrame : Frame := ⟨euro 150, euro 1500⟩

/-- Source: DLR 37/2008/A [decreto] art. 79 n.º 1 (vigor 1900-01-01). The general frame applies to a breach only if the
regime sets no specific coima for it. -/
def generalFrameApplies (breach hasSpecificCoima : Bool) : Bool := breach && !hasSpecificCoima

/-- Source: DLR 37/2008/A [decreto] art. 79 n.º 2 and 3 (vigor 1900-01-01). The promoter is the applicant if a licence was
issued, otherwise the organiser; if the request was made for a committee or informal group, whoever signed it. -/
def promoter {α : Type} (licenceIssued : Bool) (applicant organiser : α) (onBehalfOfGroup : Bool) (signer : α) : α :=
  if licenceIssued then (if onBehalfOfGroup then signer else applicant) else organiser

/-- Source: DLR 37/2008/A [decreto] art. 79 n.º 5 and 6 (vigor 1900-01-01). Recidivism: a new offence against the same
norm within twelve months from the notification of the earlier punishment. -/
def isRecidivism (notified newOffence : Date) (sameNorm : Bool) : Bool :=
  sameNorm && decide (notified.toDays ≤ newOffence.toDays ∧ newOffence.toDays ≤ (addYears notified 1).toDays)

/-- Two readings of art. 79 n.º 4. -/
inductive Reading
  /-- "agravadas ... no dobro ... no triplo": the coima becomes 4/3, 2 and 3 times the first -/
  | toMultiple
  /-- the aggravation is 1/3, 2 and 3 times the first coima added to it: 4/3, 3 and 4 times -/
  | byMultiple
  deriving DecidableEq, Repr

/-- Source: DLR 37/2008/A [decreto] art. 79 n.º 4 (vigor 1900-01-01). Multiplier, in thirds, of the first coima for the
`n`-th offence (1 = first; 2 = second; 3 = third; 4 or more = subsequent). -/
def aggravationThirds (rd : Reading) (n : Nat) : Nat :=
  match rd, n with
  | _, 0 => 3
  | _, 1 => 3
  | _, 2 => 4
  | .toMultiple, 3 => 6
  | .byMultiple, 3 => 9
  | .toMultiple, _ => 9
  | .byMultiple, _ => 12

/-- Source: DLR 37/2008/A [decreto] art. 79 n.º 4 (vigor 1900-01-01). The aggravated coima for the `n`-th offence, in thirds
of a cent. -/
def aggravatedThirds (rd : Reading) (firstCoima : Cents) (n : Nat) : Int :=
  firstCoima * (aggravationThirds rd n : Int)

/-- Source: DLR 37/2008/A [decreto] art. 79 n.º 7 (vigor 1900-01-01). Besides other liability, an infraction may lead to
refusal of licences in the same parish or place for the rest of the current bullfighting season. -/
def mayRefuseLicenceForRestOfSeason (infraction samePlace seasonStillRunning : Bool) : Bool :=
  infraction && samePlace && seasonStillRunning

/-- Forms of conduct. -/
inductive Form
  | intentional
  | negligent
  | attempt
  deriving DecidableEq, Repr

/-- Source: DLR 37/2008/A [decreto] art. 79 n.º 8 (vigor 1900-01-01). Negligence and attempt are always punishable. -/
def punishableForm (_ : Form) : Bool := true

/-- The aggravation never decreases from one offence to the next, in either reading. -/
theorem aggravation_monotone (rd : Reading) (n m : Nat) (h : n ≤ m) :
    aggravationThirds rd n ≤ aggravationThirds rd m := by
  cases rd <;> (rcases n with _ | _ | _ | _ | n <;> rcases m with _ | _ | _ | _ | m <;> simp [aggravationThirds] <;> omega)

/-- The readings agree up to the second offence and differ from the third on (any positive first coima). -/
theorem aggravation_readings (first : Int) (n : Nat) (hf : 0 < first) :
    (n ≤ 2 → aggravatedThirds .toMultiple first n = aggravatedThirds .byMultiple first n) ∧
    (3 ≤ n → aggravatedThirds .toMultiple first n < aggravatedThirds .byMultiple first n) := by
  constructor
  · intro h
    rcases n with _ | _ | _ | n
    · rfl
    · rfl
    · rfl
    · omega
  · intro h
    rcases n with _ | _ | _ | _ | n
    · omega
    · omega
    · omega
    · simp [aggravatedThirds, aggravationThirds]
      omega
    · simp [aggravatedThirds, aggravationThirds]; omega

/-- The text sets no cap: a third offence after a first coima at the general maximum exceeds that maximum, in both readings. -/
theorem aggravated_exceeds_general_max (rd : Reading) :
    3 * generalFrame.hi < aggravatedThirds rd generalFrame.hi 3 := by
  cases rd <;> decide

/-! ## Art. 79-B -/

/-- Harm to the animal. -/
inductive Harm
  | maim
  | kill
  deriving DecidableEq, Repr

/-- Source: DLR 37/2008/A [decreto] art. 79-B n.º 1 and 2 (vigor 1900-01-01). Coima for deliberately maiming (1000 to 10 000
euros) or killing (2500 to 25 000 euros) the animal in a bullfighting spectacle. -/
def frame79B : Harm → Frame
  | .maim => ⟨euro 1000, euro 10000⟩
  | .kill => ⟨euro 2500, euro 25000⟩

/-- Source: DLR 37/2008/A [decreto] art. 79-B n.º 5 (vigor 1900-01-01). Deliberate conduct, negligence and attempt are
punishable (read as the same frames). -/
def punishable79B (_ : Form) : Bool := true

/-- Source: DLR 37/2008/A [decreto] art. 79-B n.º 4 (vigor 1900-01-01). A previously announced or generally known intent to
kill the animal means promoter and ganadeiro are both taken to assent. -/
def jointAssentPresumed (intentAnnounced knownToMostParticipants : Bool) : Bool :=
  intentAnnounced || knownToMostParticipants

/-- Source: DLR 37/2008/A [decreto] art. 79-B n.º 3 (vigor 1900-01-01). When the animal's death had the assent of the
promoter or the ganadeiro, that person incurs the coima for killing (assent presumed by n.º 4). -/
def consentingPartyFrame (deathOccurred ownAssent intentAnnouncedOrKnown : Bool) : Option Frame :=
  if deathOccurred && (ownAssent || jointAssentPresumed intentAnnouncedOrKnown intentAnnouncedOrKnown) then some (frame79B .kill) else none

/-- Killing is punished at least as heavily as maiming, at both ends of the frame. -/
theorem kill_frame_ge_maim :
    (frame79B .maim).lo ≤ (frame79B .kill).lo ∧ (frame79B .maim).hi ≤ (frame79B .kill).hi := by decide

/-! ## Art. 79-C, 79-D -/

/-- Conduct of art. 79-C a) to d). -/
structure Conduct79C where
  forbiddenInstrument : Bool
  throwsOrLeavesObjectsOnCourse : Bool
  usesOtherAnimalsInLide : Bool
  letsAnimalsIntoCourseOrEnclosure : Bool

/-- Source: DLR 37/2008/A [decreto] art. 79-C (vigor 1900-01-01). Coima of 250 to 2500 euros for any of the four conducts
a) to d). -/
def frame79C (c : Conduct79C) : Option Frame :=
  if c.forbiddenInstrument || c.throwsOrLeavesObjectsOnCourse || c.usesOtherAnimalsInLide ||
      c.letsAnimalsIntoCourseOrEnclosure then some ⟨euro 250, euro 2500⟩ else none

/-- Source: DLR 37/2008/A [decreto] art. 79-D (vigor 1900-01-01). Coima of 500 to 2500 euros if the insurance required by
art. 72 n.º 4 is not taken out (the rocket cover only when pyrotechnics are used) or if its policy conditions are breached. -/
def frame79D (hasLiabilityInsurance usesPyrotechnics hasPyroInsurance breachesPolicyConditions : Bool) : Option Frame :=
  if !hasLiabilityInsurance || (usesPyrotechnics && !hasPyroInsurance) || breachesPolicyConditions
  then some ⟨euro 500, euro 2500⟩ else none

/-! ## Art. 79-E -/

/-- Conduct of art. 79-E. -/
inductive Conduct79E
  | parkOnCourse
  | driveDuringLide
  | keepFoodVehicleInCourse
  | driveFoodVehicleInArraial
  deriving DecidableEq, Repr

/-- Source: DLR 37/2008/A [decreto] art. 79-E n.º 1 (vigor 1900-01-01). Parking on the course or driving during the lide, 50
to 200 euros. -/
def frame79E1 : Frame := ⟨euro 50, euro 200⟩

/-- Source: DLR 37/2008/A [decreto] art. 79-E n.º 3 (vigor 1900-01-01). Keeping a food vehicle in the course or driving it in
the arraial during the event, 100 to 400 euros. -/
def frame79E3 : Frame := ⟨euro 100, euro 400⟩

/-- Source: DLR 37/2008/A [decreto] art. 79-E n.º 1 to 3 (vigor 1900-01-01). Frame by conduct. Conducts of n.º 1 count only
after the limits were marked under art. 54; with a vehicle adapted to ambulant food and drink sales the n.º 1 frame is
doubled (n.º 2). -/
def frame79E (c : Conduct79E) (limitsMarked foodVehicle : Bool) : Option Frame :=
  match c with
  | .parkOnCourse | .driveDuringLide =>
      if limitsMarked then some (if foodVehicle then frame79E1.double else frame79E1) else none
  | .keepFoodVehicleInCourse | .driveFoodVehicleInArraial => some frame79E3

/-- The doubled frame of n.º 2 is exactly the frame of n.º 3, so a food vehicle is punished alike by n.º 2 and n.º 3. -/
theorem food_vehicle_frames_agree : frame79E1.double = frame79E3 := by decide

/-! ## Art. 79-F -/

/-- Infractions listed in art. 79-F n.º 1 and 2. -/
inductive Infraction79F
  | art58n3
  | art60 (popularVariety : Bool)
  | art61 (isN5d : Bool)
  | art64
  | art63 (n : Nat)

/-- Source: DLR 37/2008/A [decreto] art. 79-F n.º 1 and 2 (vigor 1900-01-01). 200 to 2000 euros for art. 58 n.º 3, art. 60
(except the popular variety), art. 61 (except n.º 5 d)) and art. 64; 250 to 2500 euros for art. 63 n.º 1 to 7. -/
def frame79F : Infraction79F → Option Frame
  | .art58n3 => some ⟨euro 200, euro 2000⟩
  | .art60 popular => if popular then none else some ⟨euro 200, euro 2000⟩
  | .art61 n5d => if n5d then none else some ⟨euro 200, euro 2000⟩
  | .art64 => some ⟨euro 200, euro 2000⟩
  | .art63 n => if 1 ≤ n ∧ n ≤ 7 then some ⟨euro 250, euro 2500⟩ else none

/-- Source: DLR 37/2008/A [decreto] art. 79-F n.º 3 (vigor 1900-01-01). On recidivism against arts. 60 to 67 the ganadeiro is
compulsorily banned from running bulls in tourada à corda for 14 consecutive days in the municipality (days). -/
def ganadeiroBanDays (recidivism agentIsGanadeiro : Bool) (articleNumber : Nat) : Nat :=
  if recidivism && agentIsGanadeiro && decide (60 ≤ articleNumber ∧ articleNumber ≤ 67) then 14 else 0

/-- Source: DLR 37/2008/A [decreto] art. 79-F n.º 4 (vigor 1900-01-01). On recidivism by an ambulant vendor the vendor is
compulsorily banned from that activity in the municipality for 30 consecutive days (days). -/
def vendorBanDays (recidivism isAmbulantVendor : Bool) : Nat :=
  if recidivism && isAmbulantVendor then 30 else 0

/-- Every frame of art. 79-F and 79-E is well formed (lower bound not above the upper). -/
theorem frames_wellformed :
    (∀ i f, frame79F i = some f → f.lo ≤ f.hi) ∧
    (∀ c l v f, frame79E c l v = some f → f.lo ≤ f.hi) := by
  constructor
  · intro i f h
    cases i <;> simp only [frame79F] at h <;> (try split at h) <;> simp at h <;> subst h <;> decide
  · intro c l v f h
    cases c <;> simp only [frame79E] at h <;> (try split at h) <;> (try split at h) <;> simp at h <;> subst h <;> decide

/-- The accessory ban of n.º 3 is triggered by arts. 62, 65, 66, 67 although n.º 1 and 2 set no frame for them. -/
theorem ban_without_specific_frame :
    ganadeiroBanDays true true 62 = 14 ∧ ganadeiroBanDays true true 67 = 14 ∧ ganadeiroBanDays true true 59 = 0 := by decide

end Law.Acts.DLR_37_2008_A.P002
