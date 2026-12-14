import Law.Common

/-!
# DL 307/2007 (Regime jurídico das farmácias de oficina): ownership, technical direction, transfer, closure, fines

## Articles formalized
18 (transfer of ownership / cession of exploitation, succession, communication of ownership changes), 19 (companies),
20 (director técnico), 23 (staff), 26 (transfer of location), 39 (closure notice), 41 (reopening),
47, 47-A, 48, 50 (coima frames and the offences they cover), 49 (ancillary sanctions), 50-A (turnover),
50-B (grading criteria), 52 (destination of coimas), 57-A (exceptional regime), 61 (entry into force).

## Modelling choices and readings
* Periods in years are counted by calendar anniversary (`addYears`, clamped to the last day of the month, as in CC
  art. 279): a period "de cinco anos a contar de" a date ends on the anniversary; "antes de decorridos" means on or
  before the anniversary, so the transfer is allowed from the day after it. Periods in days are `Date.addDays`, with the
  last day inclusive ("no prazo de 30 dias").
* Facts left to judgment ("situações devidamente justificadas perante o INFARMED", the parecer of the Câmara, the
  "condições de funcionamento", the veracity of declarations) are `Bool` inputs.
* Art. 18 n.º 5 and n.º 10 both speak of caducity. n.º 5 says "sob pena de caducidade" after one year; n.º 10 says
  that caducity occurs two years after the end of that period without adjudication or alienation. We read n.º 10 as
  the operative rule (`alvaraLapsed`: three years from the event) and n.º 5 as the start of the sanction period; the
  stricter literal reading of n.º 5 (`alvaraLapsedLiteralN5`) is also defined and `readings_differ_n5_n10` gives
  a case where they differ. The adjudication or alienation must be to a person who can own it.
* Art. 18 n.º 6, 19 n.º 2 apply n.º 5 to divorce/separation and n.º 5–9 to companies: the same predicates are reused.
* Art. 26: all distances are inputs in metres measured as n.º 3 says (straight line, nearest exterior points).
  "Raio de 750 metros" is inclusive; "a menos de 1000 m" and "distância inferior" are strict; "distância mínima de
  500 m" is `≥ 500`. Art. 26 n.º 7 is read as: the pharmacy is now within 500 m of another pharmacy and, for every
  existing pharmacy at the destination, the destination is not closer than the current location is.
* Coimas: a frame is "entre mínimo e (pct do volume de negócios ou teto), consoante o que for inferior", so the
  upper limit is the smaller of the two. Exact arithmetic: `fine * 100000 ≤ turnover * pct` (pct in milli-percent).
  The art. 50-A n.º 4 case (turnover period shorter than the economic year, or first exercise) uses only the fixed
  euro limits. Art. 50-A n.º 3 fallback is not available to legal persons exempt from IRC (n.º 2 "sem prejuízo").
  Attempt and negligence are punishable (art. 47 n.º 2, 47-A n.º 2, 48 n.º 3, 50 n.º 4): this does not change a frame.
* Art. 49: sanctions accessory are tied to "coimas previstas nos artigos 47.º a 48.º" (so 47-A included, art. 50 not).
* Art. 52: shares are kept exact (units of 10⁻⁵ cent), no rounding is stated.
* Art. 57-A: the SNS billing test is on the previous civil year, so exceptions in year Y depend on year Y-1; n.º 3 is
  read as the year in which the billing was measured. The first-year exceptions (n.º 5) are read as not needing the
  n.º 4 communication.
* Art. 23 n.º 3 is "tendencialmente": `pharmacistMajority` is descriptive and is not an offence (47-A k cites only n.º 1).

## Findings
* `frame_empty_iff`, `leve_empty_below_40k`: the coima frames "entre 2 000 euros e X % do volume de negócios ou
  tecto, consoante o que for inferior" have an upper limit below the lower limit when the turnover is small
  (below 40 000 euros for art. 47 n.º 1, 20 000 for 47-A, 10 000 for 48 n.º 1, 6 667 for 48 n.º 2, 13 334 for art. 50
  n.os 2-3), and art. 50-A n.º 4 only repairs the first-exercise / short-period case. Depends on reading "o que for
  inferior" as picking the lower upper limit and on the normal case (full previous exercise) of art. 50-A n.º 1.

## Left out
Art. 20 n.º 2 (independence of the director) and n.º 7 (veracity), art. 18 n.º 8's "entidade com poderes" beyond the
signer rule, art. 19 n.º 1 c) (revoked), the content of art. 26 n.º 5 (grounds of the parecer), art. 50-B beyond
the list of criteria and where they apply.
-/

namespace Law.Acts.DL_307_2007.P006

open Law

/-! ## Calendar helpers -/

/-- Calendar anniversary `n` years after `t`, clamped to the last day of the month (as in CC art. 279). -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- `x` is a date on or before `d`; `none` is never. -/
def onOrBefore (x : Option Date) (d : Date) : Bool :=
  match x with
  | some v => decide (v ≤ d)
  | none => false

/-! ## Art. 18 -/

/-- The motives of art. 18 n.º 3 (all about the proprietress). -/
inductive JustifyingMotive
  | ownerDeath | ownerIncapacity | divorceOrSeparationPartition | ownerInsolvency
  deriving DecidableEq, Repr

/-- Inputs for the five-year restriction. -/
structure TransferCase where
  openedAfterPublicTender : Bool
  openingDate : Date
  transferDate : Date
  listedMotive : Option JustifyingMotive
  otherJustificationAcceptedByInfarmed : Bool
  writtenForm : Bool

/-- Source: DL 307/2007 [corpo] art. 18 n.º 2 e 3 (vigor 2016-12-08). Justified: a listed motive (designadamente) or another accepted by INFARMED. -/
def transferJustified (c : TransferCase) : Bool :=
  c.listedMotive.isSome || c.otherJustificationAcceptedByInfarmed

/-- Source: DL 307/2007 [corpo] art. 18 n.º 1 (vigor 2016-12-08). Restricted: opened after public tender and the transfer is on or before the fifth anniversary. -/
def withinFiveYearBar (c : TransferCase) : Bool :=
  c.openedAfterPublicTender && decide (c.transferDate ≤ addYears c.openingDate 5)

/-- Source: DL 307/2007 [corpo] art. 18 n.º 1 e 2 (vigor 2016-12-08). Trespasse or cession of exploitation is allowed unless in the five-year bar and not justified. -/
def transferAllowed (c : TransferCase) : Bool :=
  !withinFiveYearBar c || transferJustified c

/-- Source: DL 307/2007 [corpo] art. 18 n.º 4 (vigor 2016-12-08). The contract must be in writing. -/
def transferFormValid (c : TransferCase) : Bool := c.writtenForm

/-- Death of the owner, or divorce / judicial separation (art. 18 n.º 6). -/
inductive OwnerLoss
  | death | divorceOrSeparation
  deriving DecidableEq, Repr

/-- Inputs for the succession rules. -/
structure SuccessionCase where
  event : OwnerLoss
  eventDate : Date
  someSuccessorCannotOwn : Bool
  inventoryRequestedOn : Option Date
  adjudicatedOrAlienatedOn : Option Date  -- to someone who can own the pharmacy

/-- End of the one-year period of art. 18 n.º 5. -/
def successionDeadlineN5 (c : SuccessionCase) : Date := addYears c.eventDate 1

/-- End of the two further years of art. 18 n.º 10. -/
def successionDeadlineN10 (c : SuccessionCase) : Date := addYears (successionDeadlineN5 c) 2

/-- Source: DL 307/2007 [corpo] art. 18 n.º 5 e 6 (vigor 2016-12-08). While some successor cannot own and no adjudication yet, the pharmacy is provisionally registered in common to the heirs. -/
def provisionalRegistration (c : SuccessionCase) (today : Date) : Bool :=
  c.someSuccessorCannotOwn && !onOrBefore c.adjudicatedOrAlienatedOn today

/-- Source: DL 307/2007 [corpo] art. 18 n.º 10 (vigor 2016-12-08). Caducity of the alvará once two years after the n.º 5 period passed with no adjudication or alienation. -/
def alvaraLapsed (c : SuccessionCase) (today : Date) : Bool :=
  c.someSuccessorCannotOwn && !onOrBefore c.adjudicatedOrAlienatedOn today
    && decide (successionDeadlineN10 c < today)

/-- Source: DL 307/2007 [corpo] art. 18 n.º 5 (vigor 2016-12-08). Literal "sob pena de caducidade": neither inventory request nor adjudication within the year. -/
def alvaraLapsedLiteralN5 (c : SuccessionCase) (today : Date) : Bool :=
  c.someSuccessorCannotOwn && decide (successionDeadlineN5 c < today)
    && !onOrBefore c.inventoryRequestedOn (successionDeadlineN5 c)
    && !onOrBefore c.adjudicatedOrAlienatedOn (successionDeadlineN5 c)

/-- The declaration for a change of ownership. -/
structure OwnershipDeclaration where
  submittedElectronically : Bool
  recordedOwnerCanSign : Bool
  signedByRecordedOwner : Bool
  signedByEmpoweredEntity : Bool
  signedByNewOwner : Bool
  signaturesRecognisedInPerson : Bool

/-- Source: DL 307/2007 [corpo] art. 18 n.º 7 e 8 (vigor 2016-12-08). Valid declaration: electronic, both sides signed (an empowered entity for the recorded owner if he cannot), signatures recognised in person. -/
def declarationValid (d : OwnershipDeclaration) : Bool :=
  d.submittedElectronically && d.signedByNewOwner && d.signaturesRecognisedInPerson
    && (if d.recordedOwnerCanSign then d.signedByRecordedOwner else d.signedByEmpoweredEntity)

/-- Source: DL 307/2007 [corpo] art. 18 n.º 7 (vigor 2016-12-08). Communication within 30 days from the change. -/
def ownershipCommunicationOnTime (changeDate submissionDate : Date) : Bool :=
  decide (submissionDate ≤ Date.addDays changeDate 30)

/-- Source: DL 307/2007 [corpo] art. 18 n.º 9 (vigor 2016-12-08). INFARMED notifies its decision within 60 days of the communication. -/
def infarmedDecisionOnTime (communicationDate notificationDate : Date) : Bool :=
  decide (notificationDate ≤ Date.addDays communicationDate 60)

/-! ## Art. 19 -/

/-- The situations of art. 19 n.º 1 (alínea c is revoked). -/
inductive CompanyEvent
  | dissolution | merger | transformation | shareTransfer
  deriving DecidableEq, Repr

/-- Source: DL 307/2007 [corpo] art. 19 n.º 1 e 2 (vigor 2016-12-08). A commercial-company owner's event must be communicated by its legal representative within 30 days, with the art. 18 declaration. -/
def companyCommunicationOk (ownerIsCommercialCompany : Bool) (_ : CompanyEvent)
    (byLegalRepresentative : Bool) (d : OwnershipDeclaration) (eventDate submissionDate : Date) : Bool :=
  !ownerIsCommercialCompany ||
    (byLegalRepresentative && declarationValid d && ownershipCommunicationOnTime eventDate submissionDate)

/-! ## Art. 20 -/

/-- Source: DL 307/2007 [corpo] art. 20 n.º 1 e 3 (vigor 2016-12-08). Permanent technical direction by the director or a designated substitute, with no other functions during working hours. -/
def technicalDirectionOk (directorPresent designatedSubstitutePresent otherFunctionsInWorkHours : Bool) : Bool :=
  (directorPresent || designatedSubstitutePresent) && !otherFunctionsInWorkHours

/-- Source: DL 307/2007 [corpo] art. 20 n.º 4 (vigor 2016-12-08). Director and substitutes communicated within 10 days of starting functions. -/
def directorCommunicationOnTime (startDate communicationDate : Date) : Bool :=
  decide (communicationDate ≤ Date.addDays startDate 10)

/-- Source: DL 307/2007 [corpo] art. 20 n.º 5 (vigor 2016-12-08). New pharmacy: the designation must precede the opening to the public. -/
def designationBeforeOpening (designationDate openingDate : Date) : Bool :=
  decide (designationDate < openingDate)

/-- Posts held by a director técnico or a substitute (art. 20 n.º 6): the role of director/technical
responsible (or substitute) in each kind of entity. -/
structure OtherRoles where
  marketingAuthorisationHolder : Bool
  manufacturerWholesalerParallelImporter : Bool
  hospitalPharmacyService : Bool
  anotherPharmacy : Bool
  pharmaceuticalPostOrNonPrescriptionOutlet : Bool
  postExcepted : Bool  -- "quando não excecionado"

/-- Source: DL 307/2007 [corpo] art. 20 n.º 6 (vigor 2016-12-08). Incompatible if the person holds any of the listed roles (the post / outlet counts only if not excepted). -/
def incompatibleWithDirection (r : OtherRoles) : Bool :=
  r.marketingAuthorisationHolder || r.manufacturerWholesalerParallelImporter || r.hospitalPharmacyService
    || r.anotherPharmacy || (r.pharmaceuticalPostOrNonPrescriptionOutlet && !r.postExcepted)

/-! ## Art. 23 -/

/-- Source: DL 307/2007 [corpo] art. 23 n.º 1 (vigor 2012-08-02). At least a director técnico and another pharmacist, except where art. 57-A dispenses the second. -/
def staffRequirementMet (dispensedBy57A : Bool) (hasDirector : Bool) (otherPharmacists : Nat) : Bool :=
  hasDirector && (dispensedBy57A || decide (1 ≤ otherPharmacists))

/-- Source: DL 307/2007 [corpo] art. 23 n.º 3 (vigor 2012-08-02). "Tendencialmente": pharmacists are the majority of the workers. -/
def pharmacistMajority (pharmacists totalWorkers : Nat) : Bool :=
  decide (2 * pharmacists > totalWorkers)

/-! ## Art. 26 -/

/-- Inputs for a transfer of location. Distances in metres, measured as in n.º 3. -/
structure LocationTransfer where
  sameMunicipality : Bool
  pharmaciesNearCurrent : List Nat        -- distances from the current premises to other pharmacies
  mobilePostsNearCurrent : List Nat       -- distances from the current premises to mobile pharmaceutical posts
  destinationToCurrent : Nat              -- distance between destination and current location
  destinationPharmacies : List (Nat × Nat) -- per existing pharmacy at destination: (from current, from destination)
  underArt57AAllLastThreeYears : Bool
  camaraOpinionFavourable : Bool
  opinionConditionedOnNewPharmacy : Bool
  operatingConditionsMet : Bool
  documentationComplete : Bool

/-- Source: DL 307/2007 [corpo] art. 26 n.º 2 a) e 4 (vigor 2024-09-30). A pharmacy or mobile post within less than 1000 m of the current location, waived under art. 57-A for three years or if the destination is within 750 m. -/
def condNearbyFacility (r : LocationTransfer) : Bool :=
  (r.pharmaciesNearCurrent.any (· < 1000) || r.mobilePostsNearCurrent.any (· < 1000))
    || r.underArt57AAllLastThreeYears || decide (r.destinationToCurrent ≤ 750)

/-- Source: DL 307/2007 [corpo] art. 26 n.º 2 b) e 7 (vigor 2024-09-30). At least 500 m to every pharmacy at the destination, or (n.º 7) already under 500 m and no closer to any of them. -/
def condMinimumDistance (r : LocationTransfer) : Bool :=
  r.destinationPharmacies.all (fun p => decide (500 ≤ p.2))
    || (r.pharmaciesNearCurrent.any (· < 500) && r.destinationPharmacies.all (fun p => decide (p.1 ≤ p.2)))

/-- Source: DL 307/2007 [corpo] art. 26 n.º 2 c) e 6 (vigor 2024-09-30). Favourable opinion, which cannot be made conditional on opening a new pharmacy or mobile post at the origin. -/
def condOpinion (r : LocationTransfer) : Bool :=
  r.camaraOpinionFavourable && !r.opinionConditionedOnNewPharmacy

/-- Source: DL 307/2007 [corpo] art. 26 n.º 1, 2 d), 8 e 9 (vigor 2024-09-30). Authorisable: same municipality, a)-d) cumulatively, and complete documentation (else liminarly refused). -/
def transferAuthorisable (r : LocationTransfer) : Bool :=
  r.sameMunicipality && condNearbyFacility r && condMinimumDistance r && condOpinion r
    && r.operatingConditionsMet && r.documentationComplete

/-! ## Arts. 39 and 41 -/

/-- Source: DL 307/2007 [corpo] art. 39 (vigor 1900-01-01). Closure only after at least 90 days' notice to INFARMED, unless duly justified force majeure. -/
def closureAllowed (noticeDays : Nat) (forceMajeureJustified : Bool) : Bool :=
  forceMajeureJustified || decide (90 ≤ noticeDays)

/-- Facts of a closure. -/
structure Closure where
  operationStart : Date
  closedOn : Date
  inOwnerInsolvencyProcess : Bool
  insolvencyStartedWithinYear : Bool
  closureCommunicatedUnderArt39 : Bool
  notifiedToReopenOn : Option Date

/-- Source: DL 307/2007 [corpo] art. 41 n.º 4 (vigor 2016-12-08). A closure within the owner's insolvency, or when insolvency began within a year of closing, is not voluntary. -/
def closureVoluntary (c : Closure) : Bool :=
  !(c.inOwnerInsolvencyProcess || c.insolvencyStartedWithinYear)

/-- Source: DL 307/2007 [corpo] art. 41 n.º 2 (vigor 2016-12-08). The right to reopen ends 60 days after notification to reopen. -/
def reopenRightEndedByNotice (c : Closure) (refDate : Date) : Bool :=
  match c.notifiedToReopenOn with
  | some n => decide (Date.addDays n 60 ≤ refDate)
  | none => false

/-- Source: DL 307/2007 [corpo] art. 41 n.º 3 (vigor 2016-12-08). Right to reopen lost and alvará cassado for voluntary closure not communicated under art. 39 or lasting more than a year (at `refDate`). -/
def alvaraCassado (c : Closure) (refDate : Date) : Bool :=
  closureVoluntary c && (!c.closureCommunicatedUnderArt39 || decide (addYears c.closedOn 1 < refDate))

/-- Source: DL 307/2007 [corpo] art. 41 n.º 1 (vigor 2016-12-08). Reopening without formalities: voluntary closure after at least a year of operation, within a year of closing, notified 30 days ahead, and no loss under n.º 2 or 3; a non-voluntary closure carries no n.º 1 deadline. -/
def mayReopenWithoutFormalities (c : Closure) (noticeDays : Nat) (refDate : Date) : Bool :=
  if closureVoluntary c then
    decide (addYears c.operationStart 1 ≤ c.closedOn) && decide (refDate ≤ addYears c.closedOn 1)
      && decide (30 ≤ noticeDays) && !reopenRightEndedByNotice c refDate && !alvaraCassado c refDate
  else true

/-! ## Arts. 47, 47-A, 48, 50: coima frames -/

/-- Offences of the arts. 47 (l47_*), 47-A (g47A_*), 48 (m48_*) and 50 (e50_*), by the letter of the article. -/
inductive Offence
  | l47_a | l47_b | l47_c | l47_d | l47_e | l47_f | l47_g | l47_h | l47_i
  | g47A_a | g47A_b | g47A_c | g47A_d | g47A_e | g47A_f | g47A_g | g47A_i | g47A_j | g47A_k | g47A_l
  | g47A_m | g47A_n | g47A_o
  | m48_a | m48_b | m48_c | m48_d | m48_e | m48_f | m48_g | m48_h | m48_i | m48_j | m48_k | m48_l | m48_m
  | m48_2_b
  | e50_1 | e50_2 | e50_3
  deriving DecidableEq, Repr

/-- A coima frame: minimum, optional percentage of turnover (milli-percent), fixed ceiling (cents). -/
structure Frame where
  minC : Cents
  pct : Option Rate
  cap : Cents

/-- Source: DL 307/2007 [corpo] art. 47 n.º 1 (vigor 2014-08-26). Light: 2 000 euros to 5 % of turnover or 40 000 euros, whichever is lower. -/
def leveFrame : Frame := ⟨200000, some 5000, 4000000⟩

/-- Source: DL 307/2007 [corpo] art. 47-A n.º 1 (vigor 2016-12-08). Serious: 2 000 euros to 10 % of turnover or 75 000 euros, whichever is lower. -/
def graveFrame : Frame := ⟨200000, some 10000, 7500000⟩

/-- Source: DL 307/2007 [corpo] art. 48 n.º 1 (vigor 2014-08-26). Very serious: 2 000 euros to 20 % of turnover or 100 000 euros, whichever is lower. -/
def muitoGraveFrame : Frame := ⟨200000, some 20000, 10000000⟩

/-- Source: DL 307/2007 [corpo] art. 48 n.º 2 (vigor 2014-08-26). Very serious (non-nominative shares): 2 000 euros to 30 % of turnover or 120 000 euros, whichever is lower. -/
def muitoGraveSharesFrame : Frame := ⟨200000, some 30000, 12000000⟩

/-- Source: DL 307/2007 [corpo] art. 50 n.º 2 e 3 (vigor 2014-08-26). Entities interfering with free choice: 2 000 euros to 15 % of turnover or 50 000 euros, whichever is lower. -/
def freeChoiceEntityFrame : Frame := ⟨200000, some 15000, 5000000⟩

/-- Source: DL 307/2007 [corpo] art. 50 n.º 1 (vigor 2014-08-26). Health professional interfering with the user's choice: 1 500 to 3 740 euros, no turnover limit. -/
def professionalFrame : Frame := ⟨150000, none, 374000⟩

/-- Source: DL 307/2007 [corpo] art. 47 (vigor 2014-08-26). Frame of each offence of arts. 47, 47-A, 48 and 50. -/
def frameOf : Offence → Frame
  | .l47_a | .l47_b | .l47_c | .l47_d | .l47_e | .l47_f | .l47_g | .l47_h | .l47_i => leveFrame
  | .g47A_a | .g47A_b | .g47A_c | .g47A_d | .g47A_e | .g47A_f | .g47A_g | .g47A_i | .g47A_j | .g47A_k
  | .g47A_l | .g47A_m | .g47A_n | .g47A_o => graveFrame
  | .m48_a | .m48_b | .m48_c | .m48_d | .m48_e | .m48_f | .m48_g | .m48_h | .m48_i | .m48_j | .m48_k
  | .m48_l | .m48_m => muitoGraveFrame
  | .m48_2_b => muitoGraveSharesFrame
  | .e50_1 => professionalFrame
  | .e50_2 | .e50_3 => freeChoiceEntityFrame

/-- Source: DL 307/2007 [corpo] art. 47-A n.º 1 (vigor 2016-12-08). The coima is within the frame: above the minimum, below the ceiling, and (unless only the fixed limits count) not above the percentage of turnover. -/
def withinLimits (f : Frame) (turnover : Cents) (fixedOnly : Bool) (fine : Cents) : Bool :=
  decide (f.minC ≤ fine) && decide (fine ≤ f.cap) &&
    (fixedOnly || match f.pct with
      | none => true
      | some p => decide (fine * 100000 ≤ turnover * p))

/-- Source: DL 307/2007 [corpo] art. 48 n.º 1 (vigor 2014-08-26). Violating the five-year bar of art. 18 n.º 1 is the very serious offence 48 n.º 1 e). -/
def prematureTransferOffence (c : TransferCase) : Option Offence :=
  if withinFiveYearBar c && !transferJustified c then some .m48_e else none

/-- Source: DL 307/2007 [corpo] art. 47-A n.º 1 (vigor 2016-12-08). Not writing the trespasse or cession contract is the serious offence 47-A n.º 1 f). -/
def formOffence (c : TransferCase) : Option Offence :=
  if c.writtenForm then none else some .g47A_f

/-! ## Art. 49 -/

/-- Ancillary sanctions of art. 49. -/
inductive AncillarySanction
  | lossOfObjects | closureOfEstablishment | suspensionOfAlvara | barFromPublicTenders
  deriving DecidableEq, Repr

/-- Source: DL 307/2007 [corpo] art. 49 (vigor 2012-08-02). Ancillary sanctions go with the coimas of arts. 47 to 48 (47-A included) and not those of art. 50. -/
def ancillaryPossible (o : Offence) (_ : AncillarySanction) : Bool :=
  match o with
  | .e50_1 | .e50_2 | .e50_3 => false
  | _ => true

/-! ## Art. 50-A, 50-B -/

/-- Turnover data of the offender. -/
structure TurnoverData where
  exemptFromIncomeTax : Bool
  previousExercise : Option Cents       -- sales + services declared (or, if exempt, shown in the accounts)
  secondPreviousExercise : Option Cents

/-- Source: DL 307/2007 [corpo] art. 50-A n.º 1 a 3 (vigor 2004-08-26). The previous exercise's turnover; if not yet declared (non-exempt), the second previous exercise's. -/
def relevantTurnover (t : TurnoverData) : Option Cents :=
  if t.exemptFromIncomeTax then t.previousExercise
  else match t.previousExercise with
    | some v => some v
    | none => t.secondPreviousExercise

/-- Source: DL 307/2007 [corpo] art. 50-A n.º 1 (vigor 2004-08-26). Turnover is the sum of sales and services. -/
def turnoverSum (sales services : Cents) : Cents := sales + services

/-- Source: DL 307/2007 [corpo] art. 50-A n.º 4 (vigor 2004-08-26). Only the fixed limits count if the period is shorter than the economic year or the offence is in the first exercise. -/
def fixedLimitsOnly (periodShorterThanYear firstExercise : Bool) : Bool :=
  periodShorterThanYear || firstExercise

/-- Grading circumstances of art. 50-B (all matters of judgment). -/
inductive GradingCriterion
  | competitionImpact | advantageObtained | repeatedOrOccasional | collaboration | mitigation
  deriving DecidableEq, Repr

/-- Source: DL 307/2007 [corpo] art. 50-B (vigor 2014-08-26). The criteria apply to the frames with a turnover limit (all but art. 50 n.º 1). -/
def gradingCriteriaApply (o : Offence) : Bool := o != .e50_1

/-! ## Art. 52 -/

/-- Source: DL 307/2007 [corpo] art. 52 (vigor 1900-01-01). 60 % to the State, in exact units of 10⁻⁵ cent. -/
def stateShare (fine : Cents) : Int := fine * 60000

/-- Source: DL 307/2007 [corpo] art. 52 (vigor 1900-01-01). 40 % to INFARMED, in exact units of 10⁻⁵ cent. -/
def infarmedShare (fine : Cents) : Int := fine * 40000

/-! ## Art. 57-A -/

/-- Exceptions of art. 57-A n.º 2. -/
inductive Exception57A
  | secondPharmacistDispensed | reducedMinimumAreas | reducedOpeningHours
  deriving DecidableEq, Repr

/-- Source: DL 307/2007 [corpo] art. 57-A n.º 1 (vigor 2012-08-02). SNS billing at most 60 % of the average annual billing per pharmacy in the previous civil year. -/
def billingCondition (billing averageBilling : Cents) : Bool :=
  decide (billing * 100000 ≤ averageBilling * 60000)

/-- Source: DL 307/2007 [corpo] art. 57-A n.º 2, 4 e 5 (vigor 2012-08-02). All three exceptions may be had cumulatively if the previous year's billing condition holds and the owner communicated beforehand, or in the first year after a public tender. -/
def mayBenefit (_ : Exception57A) (firstYearAfterTender communicatedBeforehand : Bool)
    (previousYearBilling previousYearAverage : Cents) : Bool :=
  firstYearAfterTender || (communicatedBeforehand && billingCondition previousYearBilling previousYearAverage)

/-- Source: DL 307/2007 [corpo] art. 57-A n.º 3 (vigor 2012-08-02). Benefits end on 1 January of the year after the year in which the condition is not met. -/
def benefitEndsOn (failYear : Nat) : Date := ⟨failYear + 1, 1, 1⟩

/-! ## Art. 61 -/

/-- Source: DL 307/2007 [corpo] art. 61 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def entryIntoForce (publication : Date) : Date := Date.addDays publication 60

/-! ## Theorems -/

/-- The 750 m radius of art. 26 n.º 4 removes the "facility within 1000 m" condition altogether. -/
theorem nearby_waived_within_750 (r : LocationTransfer) (h : r.destinationToCurrent ≤ 750) :
    condNearbyFacility r = true := by
  simp [condNearbyFacility, h]

/-- Art. 26 n.º 6: an opinion conditioned on opening a new pharmacy makes the transfer unauthorisable. -/
theorem conditioned_opinion_blocks (r : LocationTransfer) (h : r.opinionConditionedOnNewPharmacy = true) :
    transferAuthorisable r = false := by
  simp [transferAuthorisable, condOpinion, h]

/-- Art. 26 n.º 9: incomplete documentation always blocks, whatever else holds. -/
theorem incomplete_documents_block (r : LocationTransfer) (h : r.documentationComplete = false) :
    transferAuthorisable r = false := by
  simp [transferAuthorisable, h]

/-- A justified transfer is never barred, and an unjustified one inside the five-year bar is. -/
theorem transfer_bar_cases (c : TransferCase) :
    (transferJustified c = true → transferAllowed c = true) ∧
    (withinFiveYearBar c = true → transferJustified c = false → transferAllowed c = false) := by
  constructor
  · intro h; simp [transferAllowed, h]
  · intro h1 h2; simp [transferAllowed, h1, h2]

/-- Art. 18 n.º 1 with art. 48 n.º 1 e): a barred, unjustified transfer is exactly a very serious offence. -/
theorem premature_iff_not_allowed (c : TransferCase) :
    (prematureTransferOffence c).isSome = !transferAllowed c := by
  unfold prematureTransferOffence transferAllowed
  cases withinFiveYearBar c <;> cases transferJustified c <;> simp

/-- A transfer after the fifth anniversary of the opening is never barred. -/
theorem after_five_years_free (c : TransferCase) (h : addYears c.openingDate 5 < c.transferDate) :
    transferAllowed c = true := by
  have : ¬ (c.transferDate ≤ addYears c.openingDate 5) := by
    intro h'; exact absurd h (by
      show ¬ (addYears c.openingDate 5).key < c.transferDate.key
      have : c.transferDate.key ≤ (addYears c.openingDate 5).key := h'
      omega)
  simp [transferAllowed, withinFiveYearBar, this]

/-- Art. 18 n.º 5 / n.º 10: the two readings of caducity differ. Heirs who neither request an inventory nor
adjudicate have, by the literal n.º 5, lost the alvará after one year, but not under n.º 10 until three years. -/
theorem readings_differ_n5_n10 :
    let c : SuccessionCase :=
      { event := .death, eventDate := ⟨2020, 1, 1⟩, someSuccessorCannotOwn := true,
        inventoryRequestedOn := none, adjudicatedOrAlienatedOn := none }
    alvaraLapsedLiteralN5 c ⟨2021, 6, 1⟩ = true ∧ alvaraLapsed c ⟨2021, 6, 1⟩ = false := by
  decide

/-- Once n.º 10 lapse has happened, the pharmacy has not been adjudicated and is no longer provisionally held
by a successor who has been replaced: lapse needs a successor who cannot own. -/
theorem lapse_needs_ineligible_successor (c : SuccessionCase) (t : Date)
    (h : alvaraLapsed c t = true) : c.someSuccessorCannotOwn = true := by
  simp [alvaraLapsed] at h
  exact h.1.1

/-- Art. 23 n.º 1 with art. 57-A n.º 2 a): a dispensed pharmacy needs only its director. -/
theorem dispensed_needs_only_director (n : Nat) : staffRequirementMet true true n = true := by
  simp [staffRequirementMet]

/-- Without the dispensation, a director alone does not satisfy art. 23 n.º 1. -/
theorem director_alone_insufficient : staffRequirementMet false true 0 = false := by decide

/-- Art. 41 n.º 4: a closure within insolvency can never lead to the alvará being cassado under n.º 3. -/
theorem insolvency_closure_not_cassado (c : Closure) (d : Date) (h : closureVoluntary c = false) :
    alvaraCassado c d = false := by
  simp [alvaraCassado, h]

/-- Art. 41: for voluntary closures, a reopening allowed under n.º 1 never meets the cassação of n.º 3. -/
theorem reopening_excludes_cassation (c : Closure) (n : Nat) (d : Date) :
    mayReopenWithoutFormalities c n d = true → alvaraCassado c d = false := by
  unfold mayReopenWithoutFormalities
  cases h : closureVoluntary c <;> simp [alvaraCassado, h]

/-- Art. 39: ninety days exactly is enough; eighty-nine is not (without force majeure). -/
theorem closure_notice_boundary :
    closureAllowed 90 false = true ∧ closureAllowed 89 false = false := by decide

/-- Unfolding of the frame test when the percentage limit counts. -/
theorem withinLimits_some (m c : Int) (p : Int) (t : Int) (x : Int) :
    withinLimits ⟨m, some p, c⟩ t false x = true ↔
      (m ≤ x ∧ x ≤ c ∧ x * 100000 ≤ t * p) := by
  simp [withinLimits, and_assoc]

/-- Unfolding of the frame test when only the fixed limits count. -/
theorem withinLimits_fixed (m : Int) (pc : Option Int) (c : Int) (t : Int) (x : Int) :
    withinLimits ⟨m, pc, c⟩ t true x = true ↔ (m ≤ x ∧ x ≤ c) := by
  simp [withinLimits]

/-- Frames are nested: every coima of the light frame also lies in the serious frame. -/
theorem leve_in_grave (t : Int) (fx : Bool) (x : Int)
    (h : withinLimits leveFrame t fx x = true) : withinLimits graveFrame t fx x = true := by
  simp only [leveFrame, graveFrame] at h ⊢
  cases fx
  · rw [withinLimits_some] at h ⊢; omega
  · rw [withinLimits_fixed] at h ⊢; omega

/-- Frames are nested: serious within very serious (art. 48 n.º 1). -/
theorem grave_in_muito_grave (t : Int) (fx : Bool) (x : Int)
    (h : withinLimits graveFrame t fx x = true) : withinLimits muitoGraveFrame t fx x = true := by
  simp only [graveFrame, muitoGraveFrame] at h ⊢
  cases fx
  · rw [withinLimits_some] at h ⊢; omega
  · rw [withinLimits_fixed] at h ⊢; omega

/-- Frames are nested: very serious (n.º 1) within very serious (n.º 2, non-nominative shares). -/
theorem muito_grave_in_shares (t : Int) (fx : Bool) (x : Int)
    (h : withinLimits muitoGraveFrame t fx x = true) : withinLimits muitoGraveSharesFrame t fx x = true := by
  simp only [muitoGraveFrame, muitoGraveSharesFrame] at h ⊢
  cases fx
  · rw [withinLimits_some] at h ⊢; omega
  · rw [withinLimits_fixed] at h ⊢; omega

/-- FINDING. A frame with a percentage limit has no admissible coima at all when the turnover is small:
the "inferior" upper limit falls below the minimum. -/
theorem frame_empty_iff (minC cap : Int) (p : Int) (t : Int) :
    (∀ x : Int, withinLimits ⟨minC, some p, cap⟩ t false x = false) ↔
      (t * p < minC * 100000 ∨ cap < minC) := by
  constructor
  · intro h
    refine Decidable.byContradiction fun hn => ?_
    have h1 := h minC
    have h2 : withinLimits ⟨minC, some p, cap⟩ t false minC = true := by
      rw [withinLimits_some]
      have : ¬ (t * p < minC * 100000 ∨ cap < minC) := hn
      omega
    rw [h1] at h2
    exact Bool.false_ne_true h2
  · intro h x
    cases hb : withinLimits ⟨minC, some p, cap⟩ t false x
    · rfl
    · rw [withinLimits_some] at hb
      omega

/-- FINDING (instance): in art. 47 n.º 1, any offender whose previous-exercise turnover is below 40 000 euros
faces a frame in which no coima is admissible, unless art. 50-A n.º 4 applies. -/
theorem leve_empty_below_40k (t : Int) (ht : t < 4000000) :
    ∀ x : Int, withinLimits leveFrame t false x = false :=
  (frame_empty_iff 200000 4000000 5000 t).2 (Or.inl (by show t * 5000 < 200000 * 100000; omega))

/-- Also for art. 48 n.º 2: below about 6 667 euros no coima fits (turnover in cents below 666 667). -/
theorem shares_empty_below (t : Int) (ht : t < 666667) :
    ∀ x : Int, withinLimits muitoGraveSharesFrame t false x = false :=
  (frame_empty_iff 200000 12000000 30000 t).2 (Or.inl (by show t * 30000 < 200000 * 100000; omega))

/-- Art. 50-A n.º 4 repairs the case: with only the fixed limits, every frame whose minimum is below its ceiling
has an admissible coima. -/
theorem fixed_only_nonempty (f : Frame) (t : Int) (h : f.minC ≤ f.cap) :
    ∃ x, withinLimits f t true x = true := by
  refine ⟨f.minC, ?_⟩
  simp [withinLimits, h]

/-- Consistency of art. 50-A / 50-B with the frames: the criteria apply exactly to the frames with a turnover limit. -/
theorem criteria_iff_turnover_frame (o : Offence) :
    gradingCriteriaApply o = (frameOf o).pct.isSome := by
  cases o <;> decide

/-- Art. 49: the ancillary sanctions are available for all coimas of arts. 47 to 48, not for art. 50. -/
theorem ancillary_not_for_art50 (s : AncillarySanction) :
    ancillaryPossible .e50_1 s = false ∧ ancillaryPossible .e50_2 s = false ∧
    ancillaryPossible .e50_3 s = false ∧ ancillaryPossible .g47A_f s = true := by
  simp [ancillaryPossible]

/-- Art. 52: the shares add up to the whole coima (exact units of 10⁻⁵ cent). -/
theorem shares_sum (fine : Int) : stateShare fine + infarmedShare fine = fine * 100000 := by
  unfold stateShare infarmedShare; omega

/-- Art. 57-A n.º 1: exactly at 60 % of the average qualifies; one cent more does not. -/
theorem billing_boundary (a : Int) (h : a % 5 = 0) :
    billingCondition (a * 3 / 5) a = true ∧ billingCondition (a * 3 / 5 + 1) a = false := by
  have h1 : (a * 3 / 5) * 100000 ≤ a * 60000 := by omega
  have h2 : ¬ ((a * 3 / 5 + 1) * 100000 ≤ a * 60000) := by omega
  exact ⟨by simpa [billingCondition] using h1, by simpa [billingCondition] using h2⟩

/-- Art. 57-A n.º 3 agrees with n.º 1: a year of failed billing means no eligibility in the next year. -/
theorem failure_ends_next_year (b a : Int) (h : billingCondition b a = false) :
    mayBenefit .reducedOpeningHours false true b a = false := by
  simp [mayBenefit, h]

/-- Art. 61: with publication on 31 August 2007 the decree-law is in force from 30 October 2007. -/
theorem entry_2007 : entryIntoForce ⟨2007, 8, 31⟩ = ⟨2007, 10, 30⟩ := by decide

end Law.Acts.DL_307_2007.P006
