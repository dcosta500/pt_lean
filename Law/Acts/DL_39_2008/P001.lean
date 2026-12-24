import Law.Common

/-!
# DL 39/2008 (regime jurídico dos empreendimentos turísticos): noções, instalação, procedimentos, classificação, propriedade plural, contra-ordenações

## Articles formalized
* 11.º, 12.º, 13.º, 14.º: notion of establishment/aldeamento/apartamento, groups, minimum 10 units, floors, occupation of buildings.
* 23.º-A: comunicação prévia com prazo (20/60 days, deemed admission, start of works).
* 25.º-B, 25.º-C: pedido de informação prévia em solo rústico (commission, deadlines, decision, one-year binding effect and confirmation).
* 29.º: declaration of works to the Turismo de Portugal (30 days).
* 30.º: decision deadline for the autorização de utilização, alvará (single/own, phases).
* 33.º: caducidade of the autorização de utilização and who seizes the title.
* 36.º, 38.º: classification audit, plate, review every five years, fees.
* 40.º: RNET (10-day communication, cancellation).
* 43.º: only tourist developments may lodge; presumption of lodging (< 30 days).
* 49.º: closing of a plural-property development by majority; publicity of the operating period.
* 56.º: periodic payment (4 % reserve fund, resort proportionality, alteration).
* 62.º, 63.º, 64.º: removal of the administrator, general assembly (convocation, quorum, majorities), constitutive titles of existing developments.
* 67.º, 68.º: classification of the contra-ordenações and accessory sanctions.
* 75.º: existing developments (reconversion by 2010-12-31, conversion to alojamento local, titles).
* 79.º: entry into force.

## Modelling choices and readings
* Deadlines in days are given twice: as a number of days (`... Days`, for theorems) and as a `Date` (`addDays`). The statute
  does not say whether the first day is counted; we count from the day after the triggering event (`addDays`), and
  "30 dias após a publicação" is therefore 2008-03-07 + 30 = 2008-04-06.
* Facts left to judgment (e.g. "obras materialmente impossíveis", "motivo fundamentado", whether a position is a
  "discordância fundamentada") are `Bool` inputs. Facts defined in other articles (art. 4.º types, RJUE, regime da propriedade
  horizontal, RJCE) are inputs or are only referred to.
* Art. 11.º n.º 2 c) (pousadas): the two limbs «explorados diretamente pela ENATUR […] ou por
  terceiros mediante celebração de contratos de franquia ou de cessão de exploração» and
  «instalados em imóveis classificados como de interesse nacional, de interesse público ou de
  interesse municipal ou em edifícios que, pela sua antiguidade, valor arquitetónico e histórico,
  sejam representativos de uma determinada época» are both required; the second limb has two
  alternatives (`classifiedProperty`, `representativeBuilding`).
* Art. 12.º n.º 2 / 14.º n.º 2: the contiguity-or-common-area condition is only a constraint when several buildings are involved.
* Art. 29.º: the DB text lists a) and b) with no conjunction; both readings (alternative / cumulative) are encoded
  (`Art29Reading`) and shown to differ.
* Art. 36.º n.º 1: the 60 days run from the earlier of the two events (availability of the information in the balcão, or knowledge
  by any other means).
* Art. 63.º n.º 4: "enviada ... no 1.º trimestre de cada ano" is ambiguous (the sending, or the meeting, in the first quarter):
  both readings are encoded (`ConvocationReading`) and shown to differ in both directions.
* Art. 63.º n.º 7: "maioria simples dos votos dos proprietários presentes ou representados" is read as more than half of the votes
  of those present or represented (abstentions count as present).
* Art. 75.º n.º 3: «como tal reconhecidas pela entidade competente para a aprovação da
  classificação ou, no caso de empreendimentos turísticos em propriedade plural, quando os
  respetivos títulos constitutivos estiverem aceites em depósito ou que estejam autorizados a
  comercializar direitos» is read as: the works are impossible/compromising AND (recognised by the
  entity OR (plural property AND title deposited or authorised)).
* Art. 68.º: durations of "até dois anos" are checked as: end not after the same day two years later (29 February clamped to 28).

## Findings
* `art63_d_cross_reference_mismatch`: art. 63.º n.º 2 d) cites "o n.º 9 do artigo 56.º" for the alteration of the prestação
  periódica proposed by the ROC, but art. 56.º n.º 9 is the 4 % reserve fund; the alteration is art. 56.º n.º 10. It depends on
  reading the citation literally (the evident intention is n.º 10).

## Left out
Pure definitions (art. 56.º n.ºs 2–4, 6), the phase annotation of art. 30.º n.º 10, procedural pass-throughs (art. 30.º n.ºs 1, 2, 5, 11), the privilege ranking of art. 56.º n.º 8,
and the contents of the RNET (art. 40.º n.º 1) are not encoded as computations.
-/

namespace Law.Acts.DL_39_2008.P001

open Law

/-- The same calendar day `n` years later (29 February clamped to 28 February in a non-leap target year). -/
def plusYears (t : Date) (n : Nat) : Date :=
  if t.m = 2 ∧ t.d = 29 ∧ Date.isLeap (t.y + n) = false then ⟨t.y + n, 2, 28⟩ else ⟨t.y + n, t.m, t.d⟩

/-- `d` is on or before the deadline `start + days`. -/
def onTime (start : Date) (days : Nat) (d : Date) : Bool := decide (d ≤ start.addDays days)

/-! ## Art. 11.º – 14.º -/

/-- Facts about a development for the notion of art. 11.º n.º 1. -/
structure LodgingFacts where
  touristDevelopment : Bool
  temporaryLodging : Bool
  accessoryServices : Bool
  dailyLetting : Bool

/-- Source: DL 39/2008 [corpo] art. 11 n.º 1 (vigor 2017-07-01). Establishment hoteleiro: tourist development providing temporary lodging and accessory/support services, with or without meals, geared to daily letting. -/
def isHotelEstablishment (f : LodgingFacts) : Bool :=
  f.touristDevelopment && f.temporaryLodging && f.accessoryServices && f.dailyLetting

/-- Groups of establishments hoteleiros (art. 11.º n.º 2). -/
inductive Group
  | hotel
  | aparthotel
  | pousada
  deriving DecidableEq, Repr

/-- Facts for the classification into a group. -/
structure GroupFacts where
  totalUnits : Nat
  apartmentOrVillaUnits : Nat
  operatedByEnatur : Bool
  franchiseOrCession : Bool
  classifiedProperty : Bool
  representativeBuilding : Bool

/-- Source: DL 39/2008 [corpo] art. 11 n.º 2 (vigor 2017-07-01). Whether an establishment may be classified in a group: aparthotel needs a majority of apartments/villas; pousada needs ENATUR (or franchise/cession) operation and a classified or representative building. -/
def canBeGroup (f : GroupFacts) : Group → Bool
  | .hotel => true
  | .aparthotel => decide (f.totalUnits < 2 * f.apartmentOrVillaUnits)
  | .pousada => (f.operatedByEnatur || f.franchiseOrCession) && (f.classifiedProperty || f.representativeBuilding)

/-- Minimum number of lodging units of hotels, aldeamentos and apartamentos turísticos (10). -/
def minUnits : Nat := 10

/-- Source: DL 39/2008 [corpo] art. 12 n.º 1 (vigor 2014-01-28). Establishments hoteleiros need at least 10 lodging units. -/
def hotelMinUnitsOk (units : Nat) : Bool := decide (minUnits ≤ units)

/-- How a development occupies the buildings. -/
structure Occupation where
  wholeBuildings : Bool
  independentFullFloors : Bool
  buildings : Nat
  contiguous : Bool
  commonArea : Bool

/-- Totality or an independent part made of complete floors; with several buildings they must be contiguous or share a common area. -/
def occupationOk (o : Occupation) : Bool :=
  (o.wholeBuildings || o.independentFullFloors) && (decide (o.buildings ≤ 1) || o.contiguous || o.commonArea)

/-- Source: DL 39/2008 [corpo] art. 12 n.º 2 (vigor 2014-01-28). Occupation of buildings by an establishment hoteleiro. -/
def hotelOccupationOk (o : Occupation) : Bool := occupationOk o

/-- Source: DL 39/2008 [corpo] art. 12 n.º 3 (vigor 2014-01-28). Establishments of different groups or categories may share one building (always allowed). -/
def sameBuildingAllowed (_g₁ _g₂ : Group) (_cat₁ _cat₂ : Nat) : Bool := true

/-- Facts for the notion of aldeamento turístico. -/
structure AldeamentoFacts where
  functionallyInterdependent : Bool
  coherentArchitecture : Bool
  hasUnits : Bool
  territorialContinuity : Bool
  internalRoadsForEmergencyVehicles : Bool
  lodgingAndSupportPurpose : Bool

/-- Source: DL 39/2008 [corpo] art. 13 n.º 1 (vigor 2014-01-28). Notion of aldeamento turístico (road crossings, water lines and protection strips do not break continuity, which is an input). -/
def isAldeamento (f : AldeamentoFacts) : Bool :=
  f.functionallyInterdependent && f.coherentArchitecture && f.hasUnits && f.territorialContinuity
    && f.internalRoadsForEmergencyVehicles && f.lodgingAndSupportPurpose

/-- Source: DL 39/2008 [corpo] art. 13 n.º 2 (vigor 2014-01-28). Maximum floors (ground floor included): 3, or fewer if a territorial instrument or valid loteamento permit sets a lower number. -/
def maxFloors (stipulated : Option Nat) : Nat :=
  match stipulated with
  | none => 3
  | some k => min 3 k

/-- Source: DL 39/2008 [corpo] art. 13 n.º 2 (vigor 2014-01-28). A building of an aldeamento respects the floor limit. -/
def floorsOk (floors : Nat) (stipulated : Option Nat) : Bool := decide (floors ≤ maxFloors stipulated)

/-- Source: DL 39/2008 [corpo] art. 13 n.º 3 (vigor 2014-01-28). Aldeamentos need at least 10 lodging units. -/
def aldeamentoMinUnitsOk (units : Nat) : Bool := decide (minUnits ≤ units)

/-- No instrument can raise the limit above three floors. -/
theorem maxFloors_le_three (s : Option Nat) : maxFloors s ≤ 3 := by
  cases s <;> simp [maxFloors] <;> omega

/-- Facts for the notion of apartamento turístico. -/
structure ApartmentFacts where
  coherentSet : Bool
  unitsAreApartments : Bool
  accessThroughCommonSpaces : Bool
  lodgingAndSupportPurpose : Bool

/-- Source: DL 39/2008 [corpo] art. 14 n.º 1 (vigor 2014-01-28). Notion of apartamento turístico. -/
def isApartamentoTuristico (f : ApartmentFacts) : Bool :=
  f.coherentSet && f.unitsAreApartments && f.accessThroughCommonSpaces && f.lodgingAndSupportPurpose

/-- Source: DL 39/2008 [corpo] art. 14 n.º 2 (vigor 2014-01-28). Occupation of buildings by apartamentos turísticos (same rule as art. 12.º n.º 2). -/
def apartmentOccupationOk (o : Occupation) : Bool := occupationOk o

/-- Source: DL 39/2008 [corpo] art. 14 n.º 3 (vigor 2014-01-28). Apartamentos turísticos need at least 10 lodging units. -/
def apartmentMinUnitsOk (units : Nat) : Bool := decide (minUnits ≤ units)

/-- A pousada is classifiable only if it is run by ENATUR or under franchise/cession. -/
theorem pousada_needs_operator (f : GroupFacts) (h : canBeGroup f .pousada = true) :
    f.operatedByEnatur = true ∨ f.franchiseOrCession = true := by
  simp [canBeGroup] at h
  exact h.1

/-- A single building never constrains contiguity (art. 12.º n.º 2 only bites with several buildings). -/
theorem single_building_no_contiguity (o : Occupation) (h : o.buildings ≤ 1) (h' : o.wholeBuildings = true) :
    occupationOk o = true := by
  simp [occupationOk, h, h']

/-! ## Art. 23.º-A: comunicação prévia com prazo -/

/-- Outcome of the mayor's decision. -/
inductive Decision
  | deferred
  | rejected
  deriving DecidableEq, Repr

/-- Source: DL 39/2008 [corpo] art. 23-A n.º 2 (vigor 2017-07-01). 20 days, or 60 (n.º 3) when external entities must be consulted. -/
def communicationDays (externalConsultation : Bool) : Nat := if externalConsultation then 60 else 20

/-- Source: DL 39/2008 [corpo] art. 23-A n.º 3 (vigor 2017-07-01). Last day for the decision, counted from delivery of the communication with the elements of RJUE art. 11 n.º 3. -/
def communicationDeadline (delivered : Date) (externalConsultation : Bool) : Date :=
  delivered.addDays (communicationDays externalConsultation)

/-- Source: DL 39/2008 [corpo] art. 23-A n.º 2 (vigor 2017-07-01). The mayor must reject when the works violate applicable rules (PDM, alvará de loteamento, technical norms, prior information). -/
def mustReject (violatesRules : Bool) : Bool := violatesRules

/-- The communication was rejected within the deadline. -/
def rejectedInTime (delivered : Date) (ext : Bool) (dec : Option (Decision × Date)) : Bool :=
  match dec with
  | some (.rejected, d) => decide (d ≤ communicationDeadline delivered ext)
  | _ => false

/-- Source: DL 39/2008 [corpo] art. 23-A n.º 4 (vigor 2017-07-01). Deemed admission: the deadline has elapsed on `today` without rejection. -/
def deemedAdmitted (delivered : Date) (ext : Bool) (dec : Option (Decision × Date)) (today : Date) : Bool :=
  decide (communicationDeadline delivered ext < today) && !rejectedInTime delivered ext dec

/-- Source: DL 39/2008 [corpo] art. 23-A n.º 5 (vigor 2017-07-01). The interested party may start works after paying the taxes by self-assessment, once the mayor has deferred or stayed silent within the deadline. -/
def mayStartWorks (delivered : Date) (ext : Bool) (dec : Option (Decision × Date)) (today : Date) (taxesPaid : Bool) : Bool :=
  taxesPaid &&
    ((match dec with
      | some (.deferred, d) => decide (d ≤ today)
      | _ => false)
     || deemedAdmitted delivered ext dec today)

/-- External consultation triples the time. -/
theorem consultation_longer : communicationDays false < communicationDays true := by decide

/-- A rejection in time always blocks the start of works. -/
theorem rejection_blocks_start (delivered : Date) (ext : Bool) (d today : Date) (paid : Bool)
    (h : d ≤ communicationDeadline delivered ext) :
    mayStartWorks delivered ext (some (.rejected, d)) today paid = false := by
  simp [mayStartWorks, deemedAdmitted, rejectedInTime, h]

/-- Without any decision, works cannot start until the deadline has passed. -/
theorem no_start_before_deadline (delivered : Date) (ext : Bool) (today : Date) (paid : Bool)
    (h : ¬ communicationDeadline delivered ext < today) :
    mayStartWorks delivered ext none today paid = false := by
  simp [mayStartWorks, deemedAdmitted, h]

/-- Silence after the deadline lets works start once the taxes are paid. -/
theorem silence_allows_start (delivered : Date) (ext : Bool) (today : Date)
    (h : communicationDeadline delivered ext < today) :
    mayStartWorks delivered ext none today true = true := by
  simp [mayStartWorks, deemedAdmitted, rejectedInTime, h]

/-! ## Art. 25.º-B: procedimento de informação prévia em solo rústico -/

/-- Source: DL 39/2008 [corpo] art. 25-B n.º 2 (vigor 2017-07-01). Days (10) to convene the commission, plus the suspension of art. 25.º-B n.º 4 (at most 5 days). -/
def convocationDays (suspendedDays : Nat) : Nat := 10 + min suspendedDays 5

/-- Source: DL 39/2008 [corpo] art. 25-B n.º 4 (vigor 2017-07-01). Last day to convene the commission, counted from receipt of the request. -/
def convocationDeadline (received : Date) (suspendedDays : Nat) : Date := received.addDays (convocationDays suspendedDays)

/-- Source: DL 39/2008 [corpo] art. 25-B n.º 3 (vigor 2017-07-01). The commission is convened unless the câmara resolves to reject for lack of municipal public interest. -/
def commissionConvened (cameraRejectsNoPublicInterest : Bool) : Bool := !cameraRejectsNoPublicInterest

/-- Source: DL 39/2008 [corpo] art. 25-B n.º 4 (vigor 2017-07-01). The additional elements must be delivered within 5 days of notification. -/
def additionalElementsOnTime (notified delivered : Date) : Bool := onTime notified 5 delivered

/-- Source: DL 39/2008 [corpo] art. 25-B n.º 5 (vigor 2017-07-01). The commission meets within 15 days of the process being made available. -/
def commissionMeetingOnTime (available meeting : Date) : Bool := onTime available 15 meeting

/-- Source: DL 39/2008 [corpo] art. 25-B n.º 7 (vigor 2017-07-01). An entity is taken not to oppose unless its representative (present, or by written position given before the decisive meeting, n.º 8) reasonably states disagreement. -/
def entityOpposes (attends : Bool) (reasonedDisagreement : Bool) (writtenPositionBeforeMeeting : Bool) : Bool :=
  reasonedDisagreement && (attends || writtenPositionBeforeMeeting)

/-- Source: DL 39/2008 [corpo] art. 25-B n.º 9 (vigor 2017-07-01). An additional meeting may be convened only if some entity gave an unfavourable assessment, within 5 days of the first meeting. -/
def additionalMeetingConvenedOk (someUnfavourable : Bool) (firstMeeting convened : Date) : Bool :=
  someUnfavourable && onTime firstMeeting 5 convened

/-- Source: DL 39/2008 [corpo] art. 25-B n.º 9 (vigor 2017-07-01). The additional meeting must take place within 15 days of the convocation. -/
def additionalMeetingOnTime (convened meeting : Date) : Bool := onTime convened 15 meeting

/-- An entity on the commission. -/
structure Entity where
  bindingMandatoryOpinion : Bool
  unfavourable : Bool

/-- Source: DL 39/2008 [corpo] art. 25-B n.º 10 (vigor 2017-07-01). The procedure is extinguished if no concerted solution is reached while an entity with a mandatory and binding opinion is unfavourable (n.º 11: other unfavourable positions do not matter). -/
def procedureExtinct (es : List Entity) (concerted : Bool) : Bool :=
  !concerted && es.any (fun e => e.bindingMandatoryOpinion && e.unfavourable)

/-- Unfavourable non-binding positions never extinguish the procedure (n.º 11). -/
theorem nonbinding_never_extinguishes (es : List Entity) (c : Bool)
    (h : ∀ e ∈ es, e.bindingMandatoryOpinion = false) : procedureExtinct es c = false := by
  have : es.any (fun e => e.bindingMandatoryOpinion && e.unfavourable) = false := by
    simp only [List.any_eq_false]
    intro e he
    simp [h e he]
  simp [procedureExtinct, this]

/-- A concerted solution always saves the procedure. -/
theorem concerted_saves (es : List Entity) : procedureExtinct es true = false := by
  simp [procedureExtinct]

/-- A suspension never extends the 10 days by more than 5. -/
theorem convocation_at_most_15 (s : Nat) : convocationDays s ≤ 15 := by
  simp [convocationDays]; omega

/-- An absent entity with no written position never opposes. -/
theorem absent_silent_no_opposition (r : Bool) : entityOpposes false r false = false := by
  simp [entityOpposes]

/-! ## Art. 25.º-C: decisão -/

/-- Source: DL 39/2008 [corpo] art. 25-C n.º 1 (vigor 2017-07-01). The câmara communicates the decision within 60 days of receiving the request or the elements requested. -/
def priorInfoDecisionDeadline (receivedOrCompleted : Date) : Date := receivedOrCompleted.addDays 60

/-- Source: DL 39/2008 [corpo] art. 25-C n.º 2 (vigor 2017-07-01). The notice carries the commission minutes and, for an unfavourable decision where possible (n.º 3), the terms of its revision. -/
def decisionNoticeOk (favourable possibleToRevise notifiedWithMinutes indicatesRevisionTerms : Bool) : Bool :=
  notifiedWithMinutes && (favourable || !possibleToRevise || indicatesRevisionTerms)

/-- The acts that entities of the commission must adopt (art. 25.º-C n.º 4). -/
inductive EntityAct
  | authorisationsAndRestrictions   -- a) RAN, REN, servidões, etc.
  | territorialInstruments          -- b) alterações a instrumentos de gestão territorial
  deriving DecidableEq, Repr

/-- Source: DL 39/2008 [corpo] art. 25-C n.º 4 (vigor 2017-07-01). Maximum days for entities to adopt the acts: 120 for a), 180 for b). -/
def entityActDays : EntityAct → Nat
  | .authorisationsAndRestrictions => 120
  | .territorialInstruments => 180

/-- Source: DL 39/2008 [corpo] art. 25-C n.º 6 (vigor 2017-07-01). Last day of the binding effect of a favourable prior information: one year after the decision or after the alteration of the conditioning factors, whichever is later. -/
def bindingUntil (decision : Date) (alteration : Option Date) : Date :=
  match alteration with
  | none => plusYears decision 1
  | some a => if decision < a then plusYears a 1 else plusYears decision 1

/-- Source: DL 39/2008 [corpo] art. 25-C n.º 6 (vigor 2017-07-01). A favourable information binds the competent entities (and dispenses new external consultations) until `bindingUntil`. -/
def priorInfoBinds (favourable : Bool) (decision : Date) (alteration : Option Date) (today : Date) : Bool :=
  favourable && decide (today ≤ bindingUntil decision alteration)

/-- Source: DL 39/2008 [corpo] art. 25-C n.º 7 (vigor 2017-07-01). Confirmation can be requested only after the one-year period; the mayor decides within 20 days. -/
def confirmationRequestOk (favourable : Bool) (decision : Date) (alteration : Option Date) (requested : Date) : Bool :=
  favourable && decide (bindingUntil decision alteration < requested)

/-- Source: DL 39/2008 [corpo] art. 25-C n.º 7 (vigor 2017-07-01). A new one-year period starts when the mayor confirms, or at the end of the 20 days if he does not answer; none if he answers negatively. -/
def newPeriodStart (requested : Date) (answer : Option (Bool × Date)) : Option Date :=
  match answer with
  | some (true, d) => some d
  | some (false, _) => none
  | none => some (requested.addDays 20)

/-- The 120-day and 180-day acts are ordered. -/
theorem entity_deadlines_ordered : entityActDays .authorisationsAndRestrictions < entityActDays .territorialInstruments := by decide

/-- Silence of the mayor renews the period, never denies it. -/
theorem silence_renews (r : Date) : (newPeriodStart r none).isSome = true := rfl

/-- An unfavourable information never binds. -/
theorem unfavourable_never_binds (d : Date) (a : Option Date) (t : Date) : priorInfoBinds false d a t = false := rfl

/-! ## Art. 29.º: comunicação de obras isentas -/

/-- Readings of the list a), b) of art. 29.º (DB text has no conjunction). -/
inductive Art29Reading
  | alternative
  | cumulative
  deriving DecidableEq, Repr

/-- Source: DL 39/2008 [corpo] art. 29 (vigor 2017-07-01). A declaration to Turismo de Portugal is due for exempt works on a covered development (art. 4.º n.º 1 a) to d), art. 18.º n.º 3 c)) that change classification/maximum capacity (a) or may harm the minimum classification requirements (b), by reading. -/
def declarationRequired (rd : Art29Reading) (covered exemptFromControl changesClassOrCapacity mayHarmRequirements : Bool) : Bool :=
  covered && exemptFromControl &&
    (match rd with
     | .alternative => changesClassOrCapacity || mayHarmRequirements
     | .cumulative => changesClassOrCapacity && mayHarmRequirements)

/-- Source: DL 39/2008 [corpo] art. 29 (vigor 2017-07-01). The declaration is made within 30 days after the works are concluded. -/
def declarationOnTime (concluded declared : Date) : Bool := onTime concluded 30 declared

/-- The two readings differ exactly when only one of a), b) holds. -/
theorem art29_readings_differ (c e a b : Bool) :
    declarationRequired .alternative c e a b ≠ declarationRequired .cumulative c e a b ↔
      (c = true ∧ e = true ∧ a ≠ b) := by
  cases c <;> cases e <;> cases a <;> cases b <;> simp [declarationRequired]

/-! ## Art. 30.º: autorização de utilização -/

/-- Source: DL 39/2008 [corpo] art. 30 n.º 3 (vigor 2017-07-01). Days to decide and issue the alvará: 10 from the request, or 5 after the vistoria when one is held (`vistoriaAfter` = days from request to vistoria). -/
def useAuthorisationDays (vistoriaAfter : Option Nat) : Nat :=
  match vistoriaAfter with
  | none => 10
  | some k => k + 5

/-- Source: DL 39/2008 [corpo] art. 30 n.º 3 (vigor 2017-07-01). Last day for the decision. -/
def useAuthorisationDeadline (request : Date) (vistoria : Option Date) : Date :=
  match vistoria with
  | none => request.addDays 10
  | some v => v.addDays 5

/-- Source: DL 39/2008 [corpo] art. 30 n.º 4 (vigor 2017-07-01). The single alvará carries the RJUE art. 77.º n.º 5 elements, the maximum capacity and the typology. -/
def alvaraContentOk (rjueElements capacity typology : Bool) : Bool := rjueElements && capacity && typology

/-- Source: DL 39/2008 [corpo] art. 30 n.º 7 (vigor 2017-07-01). A resort has a single alvará when all components were submitted jointly. -/
def resortSingleAlvara (jointSubmission : Bool) : Bool := jointSubmission

/-- Source: DL 39/2008 [corpo] art. 30 n.º 9 (vigor 2017-07-01). Otherwise each component needs its own alvará. -/
def resortComponentOwnAlvara (jointSubmission : Bool) : Bool := !jointSubmission

/-- Single alvará and own alvará are exactly complementary. -/
theorem resort_alvara_dichotomy (j : Bool) : resortSingleAlvara j = !resortComponentOwnAlvara j := by
  cases j <;> rfl

/-- A vistoria delays the deadline beyond the plain 10 days exactly when it is held more than 5 days after the request. -/
theorem vistoria_delays_iff (k : Nat) : 10 < useAuthorisationDays (some k) ↔ 5 < k := by
  simp [useAuthorisationDays]; omega

/-! ## Art. 33.º: caducidade -/

/-- Kinds of tourist developments (art. 4.º n.º 1, with hotéis rurais separated as in arts. 33.º and 36.º). -/
inductive Kind
  | hotelEstablishment
  | aldeamento
  | apartamento
  | conjuntoTuristico
  | turismoHabitacao
  | turismoEspacoRural      -- except hotéis rurais
  | hotelRural
  | campismoCaravanismo
  deriving DecidableEq, Repr

/-- Camping/caravanning parks, turismo de habitação and turismo no espaço rural except hotéis rurais are under municipal competence. -/
def municipalCompetence : Kind → Bool
  | .turismoHabitacao | .turismoEspacoRural | .campismoCaravanismo => true
  | _ => false

/-- Source: DL 39/2008 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Caducity a): the development does not start operating within one year of the alvará (or of the end of the period to issue it, `reference`). -/
def lapsesNotOpened (reference : Date) (opened : Option Date) (today : Date) : Bool :=
  match opened with
  | none => decide (plusYears reference 1 < today)
  | some s => decide (plusYears reference 1 < s)

/-- Source: DL 39/2008 [corpo] art. 33 n.º 1 (vigor 1900-01-01). The authorisation lapses if (a) not opened in a year, (c) used differently from the alvará, or (d) the development cannot be classified or keep its classification. -/
def authorisationLapses (reference : Date) (opened : Option Date) (today : Date) (differentUse cannotBeClassified : Bool) : Bool :=
  lapsesNotOpened reference opened today || differentUse || cannotBeClassified

/-- Who seizes the title. -/
inductive Initiator
  | camaraOnOwnInitiative
  | turismoDePortugalRequest
  deriving DecidableEq, Repr

/-- Source: DL 39/2008 [corpo] art. 33 n.º 2 (vigor 1900-01-01). After lapse the title is cassado and seized by the câmara, on its own initiative for municipal-competence kinds, otherwise at the request of Turismo de Portugal; ASAE is always informed. -/
def seizureInitiator (k : Kind) : Initiator :=
  if municipalCompetence k then .camaraOnOwnInitiative else .turismoDePortugalRequest

/-- Source: DL 39/2008 [corpo] art. 33 n.º 3 (vigor 1900-01-01). Lapse leads to closure once the operator has been notified. -/
def mustClose (lapsed notified : Bool) : Bool := lapsed && notified

/-- Source: DL 39/2008 [corpo] art. 40 n.º 3 (vigor 2015-09-04). Lapse under art. 33.º cancels the RNET registration. -/
def rnetCancelled (lapsed : Bool) : Bool := lapsed

/-- Source: DL 39/2008 [corpo] art. 75 n.º 10 (vigor 2014-01-28). Art. 33.º applies, mutatis mutandis, to the existing valid opening titles (same lapse test on `reference`). -/
def existingTitleLapses (reference : Date) (opened : Option Date) (today : Date) (differentUse cannotBeClassified : Bool) : Bool :=
  authorisationLapses reference opened today differentUse cannotBeClassified

/-- Opening exactly on the anniversary does not lapse; the day after does. -/
example : lapsesNotOpened ⟨2020, 5, 1⟩ (some ⟨2021, 5, 1⟩) ⟨2022, 1, 1⟩ = false := by decide
example : lapsesNotOpened ⟨2020, 5, 1⟩ (some ⟨2021, 5, 2⟩) ⟨2022, 1, 1⟩ = true := by decide

/-- A development never opened lapses exactly after the first anniversary. -/
theorem never_opened_lapses_after_year :
    lapsesNotOpened ⟨2020, 5, 1⟩ none ⟨2021, 5, 1⟩ = false ∧ lapsesNotOpened ⟨2020, 5, 1⟩ none ⟨2021, 5, 2⟩ = true := by decide

/-- The two competences partition the kinds (the hotels rurais fall on the Turismo de Portugal side). -/
theorem hotelRural_not_municipal : seizureInitiator .hotelRural = .turismoDePortugalRequest := rfl

/-! ## Art. 36.º, 38.º: classification -/

/-- Source: DL 39/2008 [corpo] art. 36 n.º 1 (vigor 2015-09-04). Turismo de Portugal is competent for the audit unless the kind is under municipal competence (then the mayor). -/
def auditAuthorityIsMunicipal (k : Kind) : Bool := municipalCompetence k

/-- Source: DL 39/2008 [corpo] art. 36 n.º 1 (vigor 2015-09-04). The audit must be ordered within 60 days of the earlier of the availability of the opening-title information and knowledge of the title by any other means. -/
def auditOrderDeadline (available : Date) (knowledge : Option Date) : Date :=
  match knowledge with
  | none => available.addDays 60
  | some k => (if k < available then k else available).addDays 60

/-- Source: DL 39/2008 [corpo] art. 36 n.º 2 (vigor 2015-09-04). Until the balcão is available the interested party communicates the existence of the title within 10 days of obtaining it. -/
def titleCommunicationOnTime (obtained communicated : Date) : Bool := onTime obtained 10 communicated

/-- Source: DL 39/2008 [corpo] art. 36 n.º 6 (vigor 2015-09-04). For municipal-competence kinds the classification is fixed with the use authorisation when a vistoria was held; there is then no classification audit. -/
def classificationAuditNeeded (k : Kind) (vistoriaHeld : Bool) : Bool :=
  !(municipalCompetence k && vistoriaHeld)

/-- Source: DL 39/2008 [corpo] art. 36 n.º 7 (vigor 2015-09-04). The classification plate must be displayed at the main entrance within 10 days of notification of the classification. -/
def plateOnTime (notified displayed : Date) : Bool := onTime notified 10 displayed

/-- Auditors. -/
inductive Auditor
  | turismoDePortugal
  | camara
  | accredited
  deriving DecidableEq, Repr

/-- Why an audit is carried out. -/
inductive AuditCause
  | initialOrPeriodic          -- art. 36.º n.º 1, 38.º n.º 1
  | repeatedByFaultOfInterested -- art. 36.º n.º 4
  | reviewAtRequest            -- art. 38.º n.º 5, n.º 7
  deriving DecidableEq, Repr

/-- Fee status. -/
inductive FeeStatus
  | exempt
  | payable
  | setByMunicipalRegulation   -- art. 38.º n.º 8: may be charged
  | notRegulatedHere
  deriving DecidableEq, Repr

/-- Source: DL 39/2008 [corpo] art. 36 n.º 4 (vigor 2015-09-04). Fee for audits: Turismo de Portugal audits are free (art. 36.º n.º 3, 38.º n.º 4) except when repeated for reasons attributable to the interested party (36.º n.º 4) or reviewed at his request (38.º n.º 7); câmara audits may be charged per municipal regulation (38.º n.º 8); accredited entities are not regulated by these articles. -/
def auditFee : Auditor → AuditCause → FeeStatus
  | .turismoDePortugal, .initialOrPeriodic => .exempt
  | .turismoDePortugal, .repeatedByFaultOfInterested => .payable
  | .turismoDePortugal, .reviewAtRequest => .payable
  | .camara, _ => .setByMunicipalRegulation
  | .accredited, _ => .notRegulatedHere

/-- Source: DL 39/2008 [corpo] art. 38 n.º 1 (vigor 2015-09-04). Classification must be reviewed ex officio every five years (last day: the fifth anniversary of the classification). -/
def nextReviewDue (classified : Date) : Date := plusYears classified 5

/-- Source: DL 39/2008 [corpo] art. 38 n.º 6 (vigor 2015-09-04). Turismo de Portugal must review whenever it receives the art. 29.º declaration. -/
def mustReviewOnDeclaration (declarationReceived : Bool) : Bool := declarationReceived

/-- Source: DL 39/2008 [corpo] art. 38 n.º 9 (vigor 2015-09-04). The result of municipal audits is communicated to Turismo de Portugal within 10 days. -/
def municipalAuditResultOnTime (done communicated : Date) : Bool := onTime done 10 communicated

/-- Turismo de Portugal never charges for the initial or periodic audit, whatever the case. -/
theorem tdp_periodic_free : auditFee .turismoDePortugal .initialOrPeriodic = .exempt := rfl

/-- The 36.º n.º 1 trigger is the earlier event: knowledge before availability moves the deadline earlier. -/
example : auditOrderDeadline ⟨2024, 3, 10⟩ (some ⟨2024, 3, 1⟩) = Date.addDays ⟨2024, 3, 1⟩ 60 := by decide

/-- Plate deadline and communication deadline are the same 10 days: a plate hung on day 10 is on time, day 11 is not. -/
example : plateOnTime ⟨2024, 3, 1⟩ ⟨2024, 3, 11⟩ = true := by decide
example : plateOnTime ⟨2024, 3, 1⟩ ⟨2024, 3, 12⟩ = false := by decide

/-! ## Art. 40.º: RNET; art. 43.º; art. 49.º -/

/-- Facts recorded in the RNET (art. 40.º n.º 1). -/
inductive RnetFact
  | name | classification | capacity | location | coordinates | address | operatingPeriods | operator
  deriving DecidableEq, Repr

/-- Source: DL 39/2008 [corpo] art. 40 n.º 2 (vigor 2015-09-04). The operator must communicate changes to name, address, operating periods and operator identity (not the other registered facts). -/
def mustCommunicateChange : RnetFact → Bool
  | .name | .address | .operatingPeriods | .operator => true
  | _ => false

/-- Source: DL 39/2008 [corpo] art. 40 n.º 2 (vigor 2015-09-04). The communication is made in the RNET within 10 days of the change. -/
def rnetChangeOnTime (changed communicated : Date) : Bool := onTime changed 10 communicated

/-- Source: DL 39/2008 [corpo] art. 43 n.º 1 (vigor 1900-01-01). Only tourist developments (or alojamento local) may provide tourist lodging. -/
def mayProvideTouristLodging (isTouristDevelopment isAlojamentoLocal : Bool) : Bool :=
  isTouristDevelopment || isAlojamentoLocal

/-- Source: DL 39/2008 [corpo] art. 43 n.º 2 (vigor 1900-01-01). Tourist lodging is presumed when a furnished and equipped property or fraction is offered to the public, besides sleeping, with cleaning and reception services, for periods under 30 days. -/
def presumedTouristLodging (furnishedAndEquipped offeredToPublic cleaning reception : Bool) (periodDays : Nat) : Bool :=
  furnishedAndEquipped && offeredToPublic && cleaning && reception && decide (periodDays < 30)

/-- Source: DL 39/2008 [corpo] art. 49 n.º 2 (vigor 1900-01-01). Plural-property developments may close by decision of the majority of their owners (more than half of the owners). -/
def mayCloseByOwners (owners votesFor : Nat) : Bool := decide (owners < 2 * votesFor)

/-- Source: DL 39/2008 [corpo] art. 49 n.º 3 (vigor 1900-01-01). The operating period must be publicised and displayed outside unless open every day of the year. -/
def operatingPeriodPublicityRequired (openEveryDay : Bool) : Bool := !openEveryDay

/-- Exactly half of the owners is not a majority. -/
example : mayCloseByOwners 10 5 = false := by decide
example : mayCloseByOwners 10 6 = true := by decide

/-- A development open every day of the year has no publicity duty, and any other has. -/
theorem publicity_iff (b : Bool) : operatingPeriodPublicityRequired b = true ↔ b = false := by
  cases b <;> simp [operatingPeriodPublicityRequired]

/-! ## Art. 56.º: prestação periódica -/

/-- Source: DL 39/2008 [corpo] art. 56 n.º 9 (vigor 2014-01-28). At least 4 % of the periodic payment goes to the reserve fund. -/
def reserveFundOk (payment reserved : Cents) : Bool := decide (scaled payment 4000 ≤ scaled reserved 100000)

/-- Source: DL 39/2008 [corpo] art. 56 n.º 7 (vigor 2014-01-28). Contribution of a resort component to the common charges, proportional to its relative value; the result is in units of 1/`totalValue` cent (statute silent on rounding). -/
def resortContribution (commonCharges : Cents) (relativeValue : Nat) : Int := commonCharges * relativeValue

/-- Source: DL 39/2008 [corpo] art. 56 n.º 10 (vigor 2014-01-28). The periodic payment may be altered, whatever the criterion of the title, on the ROC's proposal in his parecer, when excessive or insufficient (judgment), if approved in an assembly convened for the purpose. -/
def paymentAlterationValid (rocProposalInParecer excessiveOrInsufficient approvedInAssembly : Bool) : Bool :=
  rocProposalInParecer && excessiveOrInsufficient && approvedInAssembly

/-- The 4 % rule in plain terms. -/
theorem reserveFundOk_iff (p r : Int) : reserveFundOk p r = true ↔ 4 * p ≤ 100 * r := by
  unfold reserveFundOk scaled
  rw [decide_eq_true_iff]
  constructor <;> intro h <;> omega

/-- Reserve fund compliance is monotone in the amount reserved. -/
theorem reserveFund_monotone (p r r' : Int) (h : r ≤ r') (ok : reserveFundOk p r = true) : reserveFundOk p r' = true := by
  have := (reserveFundOk_iff p r).1 ok
  exact (reserveFundOk_iff p r').2 (by omega)

/-- If the relative values add up to the total, the contributions add up to the common charges (times the total). -/
theorem resort_contributions_total (c : Cents) (vs : List Nat) :
    ((vs.map (resortContribution c)).sum : Int) = c * (vs.sum : Nat) := by
  induction vs with
  | nil => simp
  | cons v vs ih =>
    simp only [List.map_cons, List.sum_cons, ih, resortContribution]
    push_cast
    rw [Int.mul_add]

/-! ## Art. 62.º, 63.º, 64.º: general assembly -/

/-- Source: DL 39/2008 [corpo] art. 62 n.º 1 (vigor 1900-01-01). The assembly may remove the administrator only if it has breached the decree-law's obligations. -/
def mayRemoveAdministrator (administratorInBreach : Bool) : Bool := administratorInBreach

/-- Source: DL 39/2008 [corpo] art. 62 n.º 2 (vigor 1900-01-01). The removal is effective only if a new administrator is appointed in the same act and posts the art. 59.º caução within 15 days (`daysToPost`). -/
def removalEffective (newAdminAppointedSameAct : Bool) (daysToPost : Option Nat) : Bool :=
  newAdminAppointedSameAct &&
    (match daysToPost with
     | none => false
     | some k => decide (k ≤ 15))

/-- Kinds of resolution (art. 63.º n.º 7). -/
inductive Resolution
  | actionCaucao
  | removeAdministrator
  | other
  deriving DecidableEq, Repr

/-- Readings of art. 63.º n.º 4. -/
inductive ConvocationReading
  | sentInFirstQuarter
  | meetingInFirstQuarter
  deriving DecidableEq, Repr

/-- The date falls in the 1st quarter (January to March). -/
def inFirstQuarter (d : Date) : Bool := decide (d.m ≤ 3)

/-- Source: DL 39/2008 [corpo] art. 63 n.º 4 (vigor 1900-01-01). The convocation by registered letter is sent at least 30 calendar days before the meeting, and (by reading) the sending or the meeting is in the first quarter of the year. -/
def convocationOk (rd : ConvocationReading) (sent meeting : Date) : Bool :=
  decide (sent.toDays + 30 ≤ meeting.toDays) &&
    (match rd with
     | .sentInFirstQuarter => inFirstQuarter sent
     | .meetingInFirstQuarter => inFirstQuarter meeting)

/-- Source: DL 39/2008 [corpo] art. 63 n.º 5 (vigor 1900-01-01). The president may convene the assembly on the proposal of owners representing 10 % of the votes of the total value (at least). -/
def ownersMayProposeConvocation (proposingVotes totalVotes : Nat) : Bool := decide (10 * totalVotes ≤ 100 * proposingVotes)

/-- Source: DL 39/2008 [corpo] art. 63 n.º 7 (vigor 2014-01-28). Majority needed: absolute majority of the total value to act on the caução or remove the administrator; otherwise a simple majority of the votes present or represented, unless the propriedade horizontal regime requires otherwise (`otherPhRuleSatisfied`, used when `phSpecialCase`). -/
def resolutionApproved (r : Resolution) (votesFor present total : Nat) (phSpecialCase otherPhRuleSatisfied : Bool) : Bool :=
  match r with
  | .actionCaucao | .removeAdministrator => decide (total < 2 * votesFor)
  | .other => if phSpecialCase then otherPhRuleSatisfied else decide (present < 2 * votesFor)

/-- Source: DL 39/2008 [corpo] art. 62 n.º 1 (vigor 1900-01-01). Valid removal: the administrator is in breach, the assembly votes it by majority of the total value (art. 63.º n.º 7 a)) and the replacement conditions of n.º 2 hold. -/
def removalValid (inBreach : Bool) (votesFor total : Nat) (newAdmin : Bool) (daysToPost : Option Nat) : Bool :=
  mayRemoveAdministrator inBreach && resolutionApproved .removeAdministrator votesFor total total false false
    && removalEffective newAdmin daysToPost

/-- Source: DL 39/2008 [corpo] art. 64 n.º 1 (vigor 2014-01-28). The chapter on plural property does not apply to developments whose constitutive title was already accepted in deposit on the entry into force (DL 167/97 applies instead). -/
def chapterApplies (deposited : Option Date) (entryIntoForce : Date) : Bool :=
  match deposited with
  | none => true
  | some d => decide (entryIntoForce < d)

/-- Source: DL 39/2008 [corpo] art. 64 n.º 2 (vigor 2014-01-28). Existing operating developments without a title must draw it up and have it approved by the assembly by 2010-12-31. -/
def existingTitleApprovedOnTime (approved : Option Date) : Bool :=
  match approved with
  | none => false
  | some d => decide (d ≤ ⟨2010, 12, 31⟩)

/-- Source: DL 39/2008 [corpo] art. 64 n.º 4 (vigor 2014-01-28). For these titles the assembly may deliberate with a quorum of a quarter of the total value, by majority of the votes present. -/
def existingTitleDeliberation (presentValue totalValue votesFor presentVotes : Nat) : Bool :=
  decide (totalValue ≤ 4 * presentValue) && decide (presentVotes < 2 * votesFor)

/-- Source: DL 39/2008 [corpo] art. 64 n.º 5 (vigor 2014-01-28). The title must include the administration regulation and be registered in the conservatória. -/
def existingTitleFormOk (includesRegulation registered : Bool) : Bool := includesRegulation && registered

/-- Source: DL 39/2008 [corpo] art. 64 n.º 6 (vigor 2014-01-28). The operator must send each owner a copy of the registered title. -/
def copySentToAllOwners (owners copiesSent : Nat) : Bool := decide (owners ≤ copiesSent)

/-- Source: DL 39/2008 [corpo] art. 79 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce (published : Date) : Date := published.addDays 30

/-- Publication of DL 39/2008 (DR 48/2008, 2008-03-07). -/
def publication : Date := ⟨2008, 3, 7⟩

example : entryIntoForce publication = ⟨2008, 4, 6⟩ := by decide +kernel

/-- An absolute majority of the total value is enough for any ordinary resolution. -/
theorem absolute_majority_suffices (f p t : Nat) (h : p ≤ t) (ha : t < 2 * f) :
    resolutionApproved .other f p t false false = true := by
  simp only [resolutionApproved]; simp; omega

/-- But a simple majority of the present is not enough to act on the caução or remove the administrator. -/
theorem simple_not_enough_for_removal :
    resolutionApproved .other 6 10 20 false false = true ∧ resolutionApproved .removeAdministrator 6 20 20 false false = false := by decide

/-- Removal never takes effect without an appointed successor. -/
theorem removal_needs_successor (d : Option Nat) : removalEffective false d = false := by
  simp [removalEffective]

/-- The two readings of art. 63.º n.º 4 disagree in both directions. -/
theorem convocation_readings_differ :
    (convocationOk .sentInFirstQuarter ⟨2025, 3, 20⟩ ⟨2025, 4, 25⟩ = true ∧
      convocationOk .meetingInFirstQuarter ⟨2025, 3, 20⟩ ⟨2025, 4, 25⟩ = false) ∧
    (convocationOk .sentInFirstQuarter ⟨2024, 12, 15⟩ ⟨2025, 1, 20⟩ = false ∧
      convocationOk .meetingInFirstQuarter ⟨2024, 12, 15⟩ ⟨2025, 1, 20⟩ = true) := by decide

/-- The 10 % threshold is exact. -/
example : ownersMayProposeConvocation 10 100 = true := by decide
example : ownersMayProposeConvocation 9 100 = false := by decide

/-- Subjects of art. 56.º numbers 9 and 10. -/
inductive Art56Subject
  | reserveFund
  | paymentAlteration
  deriving DecidableEq, Repr

/-- What art. 56.º regulates in n.º 9 and n.º 10 (the only two numbers concerned). -/
def art56Subject : Nat → Option Art56Subject
  | 9 => some .reserveFund
  | 10 => some .paymentAlteration
  | _ => none

/-- Source: DL 39/2008 [corpo] art. 63 n.º 2 d) (vigor 1900-01-01). The number of art. 56.º that art. 63.º n.º 2 d) cites for the alteration of the periodic payment ("n.º 9"). -/
def art63dCitedNumber : Nat := 9

/-- FINDING: art. 63.º n.º 2 d) says the alteration of the prestação periódica, on the ROC's proposal, happens "nos casos previstos no n.º 9 do artigo 56.º", but n.º 9 is the reserve fund; the alteration is in n.º 10. -/
theorem art63_d_cross_reference_mismatch :
    art56Subject art63dCitedNumber ≠ some .paymentAlteration ∧ art56Subject 10 = some .paymentAlteration := by decide

/-! ## Art. 67.º, 68.º: contra-ordenações -/

/-- Gravity levels (art. 67.º n.ºs 2–4). -/
inductive Gravity
  | muitoGrave
  | grave
  | leve
  deriving DecidableEq, Repr

/-- The infractions listed in art. 67.º (the numbered paragraph and letter are in each name). -/
inductive Infraction
  | n2a_ofertaSemTituloValido
  | n2b_edificacaoSemComunicacaoPrevia
  | n3a_identificacaoSegurancaInsonorizacao
  | n3b_capacidadeMaxima
  | n3c_vigilanciaSalvamento
  | n3d_areaMaximaComplementar
  | n3e_declaracaoObrasOuReconversao
  | n3f_registoRnetDesatualizado
  | n3g_plataformasSemNumeroRegisto
  | n3h_exploracaoTuristicaContrato
  | n3i_exploracaoPelosProprietarios
  | n3j_deveresEntidadeExploradora
  | n3k_proibicaoLivreAcesso
  | n3l_encerramentoSemMaioria
  | n3m_direitosProprietarios
  | n3n_faltaCaucao
  | n3o_prestacaoContas
  | n3p_programaAdministracao
  | n3q_tituloConstitutivoExistentes
  | n4a_camasConvertiveis
  | n4b_placaClassificacao
  | n4c_comunicacaoAlteracaoRegisto
  | n4d_identificacaoEmpreendimentos
  | n4e_classificacaoFalsaEmPublicidade
  | n4f_unidadeExploracao
  | n4g_regrasFuncionamentoAcesso
  | n4h_periodoFuncionamento
  | n4i_copiaTituloConstitutivo
  deriving DecidableEq, Repr

/-- Every infraction, in statutory order. -/
def Infraction.all : List Infraction :=
  [.n2a_ofertaSemTituloValido, .n2b_edificacaoSemComunicacaoPrevia,
   .n3a_identificacaoSegurancaInsonorizacao, .n3b_capacidadeMaxima, .n3c_vigilanciaSalvamento,
   .n3d_areaMaximaComplementar, .n3e_declaracaoObrasOuReconversao, .n3f_registoRnetDesatualizado,
   .n3g_plataformasSemNumeroRegisto, .n3h_exploracaoTuristicaContrato, .n3i_exploracaoPelosProprietarios,
   .n3j_deveresEntidadeExploradora, .n3k_proibicaoLivreAcesso, .n3l_encerramentoSemMaioria,
   .n3m_direitosProprietarios, .n3n_faltaCaucao, .n3o_prestacaoContas, .n3p_programaAdministracao,
   .n3q_tituloConstitutivoExistentes,
   .n4a_camasConvertiveis, .n4b_placaClassificacao, .n4c_comunicacaoAlteracaoRegisto,
   .n4d_identificacaoEmpreendimentos, .n4e_classificacaoFalsaEmPublicidade, .n4f_unidadeExploracao,
   .n4g_regrasFuncionamentoAcesso, .n4h_periodoFuncionamento, .n4i_copiaTituloConstitutivo]

/-- Source: DL 39/2008 [corpo] art. 67 n.ºs 2, 3 and 4 (vigor 2021-07-28). Gravity of each infraction under the RJCE: n.º 2 muito grave (a, b), n.º 3 grave (a to q), n.º 4 leve (a to i). -/
def gravity : Infraction → Gravity
  | .n2a_ofertaSemTituloValido | .n2b_edificacaoSemComunicacaoPrevia => .muitoGrave
  | .n4a_camasConvertiveis | .n4b_placaClassificacao | .n4c_comunicacaoAlteracaoRegisto
  | .n4d_identificacaoEmpreendimentos | .n4e_classificacaoFalsaEmPublicidade | .n4f_unidadeExploracao
  | .n4g_regrasFuncionamentoAcesso | .n4h_periodoFuncionamento | .n4i_copiaTituloConstitutivo => .leve
  | _ => .grave

/-- Source: DL 39/2008 [corpo] art. 67 n.º 5 (vigor 2021-07-28). Attempt and negligence are punishable under the RJCE. -/
def attemptAndNegligencePunishable : Bool := true

/-- Number of infractions at a gravity level. -/
def countAt (g : Gravity) : Nat := (Infraction.all.filter (fun i => gravity i == g)).length

/-- The statute lists 2 very serious, 17 serious and 9 minor infractions. -/
theorem counts : countAt .muitoGrave = 2 ∧ countAt .grave = 17 ∧ countAt .leve = 9 := by decide

/-- Source: DL 39/2008 [corpo] art. 67 n.º 2 a) (vigor 2021-07-28). Offering tourist lodging without a valid opening title is the infraction when art. 43.º n.º 1 is not satisfied (title absent and not alojamento local). -/
def lodgingWithoutTitle (offersLodging hasValidTitle isAlojamentoLocal : Bool) : Bool :=
  offersLodging && !hasValidTitle && !isAlojamentoLocal

/-- Source: DL 39/2008 [corpo] art. 67 n.º 2 b) (vigor 2021-07-28). Building a tourist development without the art. 23.º-A communication. -/
def buildingWithoutCommunication (building communicationMade : Bool) : Bool := building && !communicationMade

/-- Source: DL 39/2008 [corpo] art. 67 n.º 3 e) (vigor 2021-07-28). Missing or late declaration of art. 29.º is an infraction when the declaration was required. -/
def missingOrLateDeclaration (required : Bool) (concluded : Date) (declared : Option Date) : Bool :=
  required && (match declared with
               | none => true
               | some d => !declarationOnTime concluded d)

/-- Source: DL 39/2008 [corpo] art. 67 n.º 3 l) (vigor 2021-07-28). Closing a plural-property development without the majority of owners (art. 49.º n.º 2). -/
def closureWithoutMajority (closed : Bool) (owners votesFor : Nat) : Bool := closed && !mayCloseByOwners owners votesFor

/-- Source: DL 39/2008 [corpo] art. 67 n.º 4 b) (vigor 2021-07-28). Plate not displayed, or displayed late (art. 36.º n.º 7). -/
def plateInfraction (notified : Date) (displayed : Option Date) : Bool :=
  match displayed with
  | none => true
  | some d => !plateOnTime notified d

/-- Source: DL 39/2008 [corpo] art. 67 n.º 4 c) (vigor 2021-07-28). Not communicating the change of RNET data within 10 days (art. 40.º n.º 2). -/
def rnetChangeInfraction (changed : Date) (communicated : Option Date) : Bool :=
  match communicated with
  | none => true
  | some d => !rnetChangeOnTime changed d

/-- Under reading `alternative` more declarations are required than under `cumulative`, so more late declarations are infractions. -/
theorem alternative_wider (c e a b : Bool) (h : declarationRequired .cumulative c e a b = true) :
    declarationRequired .alternative c e a b = true := by
  cases c <;> cases e <;> cases a <;> cases b <;> simp_all [declarationRequired]

/-- A closure approved by a strict majority is never an infraction. -/
theorem majority_closure_lawful (o v : Nat) (h : mayCloseByOwners o v = true) : closureWithoutMajority true o v = false := by
  simp [closureWithoutMajority, h]

/-- Accessory sanctions (art. 68.º n.º 1). -/
inductive Sanction
  | seizure        -- a)
  | suspension     -- b)
  | closure        -- c)
  deriving DecidableEq, Repr

/-- Source: DL 39/2008 [corpo] art. 68 n.º 1 (vigor 1900-01-01). A sanction may be applied given gravity, repetition and culpa (`justified`, a judgment); closure only for lodging provided without a valid title. -/
def sanctionAllowed (s : Sanction) (i : Infraction) (justified : Bool) : Bool :=
  justified &&
    (match s with
     | .closure => decide (i = .n2a_ofertaSemTituloValido)
     | _ => true)

/-- Source: DL 39/2008 [corpo] art. 68 n.º 1 (vigor 1900-01-01). Suspension and closure last at most two years; seizure has no duration. -/
def sanctionDurationOk (s : Sanction) (start end_ : Date) : Bool :=
  match s with
  | .seizure => true
  | _ => decide (end_ ≤ plusYears start 2)

/-- Source: DL 39/2008 [corpo] art. 68 n.º 2 (vigor 1900-01-01). The alvará is cassado and seized by the câmara, ex officio or at the request of Turismo de Portugal or ASAE, when closure is applied (if there is an alvará). -/
def alvaraSeizedOnClosure (closureApplied hasAlvara : Bool) : Bool := closureApplied && hasAlvara

/-- Closure is available only for the infraction of lodging without title. -/
theorem closure_only_for_untitled (i : Infraction) (j : Bool) (h : sanctionAllowed .closure i j = true) :
    i = .n2a_ofertaSemTituloValido := by
  simp [sanctionAllowed] at h
  exact h.2

/-- Seizure is never limited in time; suspension is. -/
example : sanctionDurationOk .seizure ⟨2024, 1, 1⟩ ⟨2040, 1, 1⟩ = true := by decide
example : sanctionDurationOk .suspension ⟨2024, 1, 1⟩ ⟨2026, 1, 1⟩ = true := by decide
example : sanctionDurationOk .suspension ⟨2024, 1, 1⟩ ⟨2026, 1, 2⟩ = false := by decide

/-! ## Art. 75.º: existing developments -/

/-- Source: DL 39/2008 [corpo] art. 75 n.º 2 (vigor 2014-01-28). Existing developments must reconvert to the new typologies and categories by 2010-12-31. -/
def reconversionOnTime (reconverted : Date) : Bool := decide (reconverted ≤ ⟨2010, 12, 31⟩)

/-- Source: DL 39/2008 [corpo] art. 75 n.º 3 (vigor 2014-01-28). Requirements may be waived when the works they imply are materially impossible or compromise profitability, recognised by the competent entity or, for plural property, when the constitutive titles are deposited or authorised to sell periodic/tourist housing rights. -/
def requirementsWaivable (worksImpossibleOrCompromising recognisedByEntity pluralProperty titleDepositedOrAuthorised : Bool) : Bool :=
  worksImpossibleOrCompromising && (recognisedByEntity || (pluralProperty && titleDepositedOrAuthorised))

/-- Destination of an existing development. -/
inductive Fate
  | reconvertedTourism
  | alojamentoLocalByComunicacaoPrevia
  deriving DecidableEq, Repr

/-- Source: DL 39/2008 [corpo] art. 75 n.º 4 (vigor 2014-01-28). Developments that cannot keep or obtain a classification become alojamento local by mere prior communication. -/
def reconversionFate (canKeepOrObtainClassification : Bool) : Fate :=
  if canKeepOrObtainClassification then .reconvertedTourism else .alojamentoLocalByComunicacaoPrevia

/-- Source: DL 39/2008 [corpo] art. 75 n.º 5 (vigor 2014-01-28). Moradias turísticas licensed under earlier law convert automatically into moradias of alojamento local. -/
def moradiaConvertsAutomatically (licensedUnderEarlierLaw : Bool) : Bool := licensedUnderEarlierLaw

/-- Source: DL 39/2008 [corpo] art. 75 n.º 7 (vigor 2014-01-28). Hospedagem establishments licensed by câmaras under their regulations convert automatically into alojamento local. -/
def hospedagemConvertsAutomatically (licensedByCamara : Bool) : Bool := licensedByCamara

/-- Source: DL 39/2008 [corpo] art. 75 n.º 9 (vigor 2014-01-28). Existing opening titles stay valid and are replaced by the alvará only after expansion, reconstruction or alteration works. -/
def existingTitleReplaced (expansionReconstructionOrAlteration : Bool) : Bool := expansionReconstructionOrAlteration

/-- Source: DL 39/2008 [corpo] art. 75 n.º 11 (vigor 2014-01-28). Titles of developments converted to alojamento local are replaced by a housing-use alvará after such works, or at any time at the interested party's request. -/
def alojamentoLocalTitleReplaced (works requested : Bool) : Bool := works || requested

/-- Regime of exploration of plural-property developments. -/
inductive ExplorationRegime
  | previousLaw
  | thisDecreeLaw
  deriving DecidableEq, Repr

/-- Source: DL 39/2008 [corpo] art. 75 n.º 12 (vigor 2014-01-28). Existing plural-property developments keep the regime of their licensing unless all owners unanimously opt for this decree-law's regime. -/
def explorationRegime (unanimousOptIn : Bool) : ExplorationRegime :=
  if unanimousOptIn then .thisDecreeLaw else .previousLaw

/-- Reconversion on the last day is on time; the day after is not. -/
example : reconversionOnTime ⟨2010, 12, 31⟩ = true := by decide
example : reconversionOnTime ⟨2011, 1, 1⟩ = false := by decide

/-- A development that can keep its classification is never turned into alojamento local by n.º 4. -/
theorem keeps_classification_no_al : reconversionFate true = .reconvertedTourism := rfl

/-- Waiver is impossible without a real obstacle, even for recognised or plural-property cases. -/
theorem waiver_needs_obstacle (r p t : Bool) : requirementsWaivable false r p t = false := rfl

/-- The existing-title lapse of art. 75.º n.º 10 coincides with art. 33.º. -/
theorem existing_lapse_eq (r : Date) (o : Option Date) (t : Date) (a b : Bool) :
    existingTitleLapses r o t a b = authorisationLapses r o t a b := rfl

end Law.Acts.DL_39_2008.P001
