import Law.Common
import Law.Prazos.Counting

/-!
# DL 81-C/2017 (regime jurídico dos intermediários de crédito): transition, access, registration, passporting, contracts, coimas

## Articles formalized
* Decreto arts. 3 (transitional regime: who may keep operating until 31 July 2019, prevalence of an earlier decision,
  prohibition afterwards) and 4 (90-day term for the regulations, counted from publication on 2017-07-07).
* Regime (DB ctx `anexo2`): art. 3 j)-m) with art. 17 (who is an intermediário de crédito and in which category),
  art. 13 n.ºs 2-3 (knowledge and competence: the two permanent routes and the experience route until 21 March 2019),
  art. 20 (decision term, 180-day cap, tacit approval), art. 22 (caducidade), art. 23 (revocation grounds, supervening facts,
  removal from the register), arts. 25, 27, 28 (registration terms and deemed registration), art. 36 (passporting out:
  one-month terms, 14-day information), art. 39 (passporting in), art. 42 (free provision of services: one-month trigger),
  art. 59 (binding contract: content, durable medium, archive for five years after its end), art. 62 (intermediation contract:
  content, three-day withdrawal), art. 70 (at least two ADR entities, FIN-NET, 15-day communication), art. 71 (coima frames),
  art. 72 (accessory sanctions, three-year cap), art. 73 (coimas revert to the State).
* Regime (DB ctx `anexo`): art. 41 (supervision of branches: escalation of n.º 2, one-month trigger of n.º 4, EBA/Commission).

## Modelling choices and readings
* Day terms are counted on day numbers (`Date.toDays`): the day of the triggering event is not counted, a term of `n` days
  from `s` ends on `s + n` inclusive. Month and year terms use `addMonths` (day clamped to the end of the month).
* Judgment facts ("violação grave ou reiterada", "medidas adequadas", "diretamente envolvido", whether a contract clause is
  present) are `Bool` inputs. Coima amounts are cents.
* Decreto art. 3: "à data da entrada em vigor" is 1 January 2018 (decreto art. 6). A decision taken before 31 July 2019
  prevails: a refusal ends the permission at once; after 31 July 2019 only authorisation *and* registration allow the
  activity (n.º 3).
* Art. 3 j)-m) / art. 17: the binding contract may be with one lender, one group, or several lenders/groups not representing
  the majority of the market. Literally, a single lender is allowed even if it holds the majority of the market
  (`single_majority_lender_allowed`). An unbound intermediary must be a legal person (l)), so a natural person without a
  binding contract fits no category (`natural_person_needs_binding`).
* Art. 13 n.º 3: the experience route is read in two ways, by the date of the request or by the date of assessment;
  they differ for a request of 31 December 2018 (last day of decreto art. 3) decided on 1 June 2019, which art. 20 still
  allows (`art13_readings_differ`). The module uses the assessment date as default.
* Art. 20: the term runs from the receipt of the request or of the latest elements asked for, capped at 180 days from the
  initial filing. Elements that arrive after day 180 arrive after the tacit approval was formed (`late_elements_tacit`).
* Art. 39 n.º 3: "antes de aquele iniciar atividade ... ou no prazo de dois meses" is read with "ou" as either limb
  sufficing; the strict reading (whichever comes first) differs when the branch starts within the two months
  (`art39_readings_differ`).
* Art. 23 n.º 1 d): an intermediary not constituted at the time of the request may register up to six months after the
  authorisation (arts. 22 c), 25 n.º 3) and cannot act before registration (art. 25 n.º 1); on the day of a lawful late
  registration ground d) ("nos seis meses anteriores") is already met (`revocation_ground_d_after_lawful_registration`).
  The revocation is discretionary ("pode"), so this is recorded as an observation, not a finding.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* Art. 71 n): the infraction "sem prévia comunicação ao Banco de Portugal ou antes do decurso do prazo legalmente
  estabelecido" is said to be "em violação do disposto nos n.os 2 e 4 do artigo 36.º", but in art. 36 the prior notification is
  n.º 1 and the waiting term is n.º 3; n.ºs 2 and 4 impose duties only on the Banco de Portugal (`art71n_cites_bdp_duties`).

## Left out
Decreto art. 3 n.º 4 (share conversion, terms fixed by Government), art. 3 a)-i), n)-r) (definitions without a decidable
condition), art. 13 n.ºs 1, 4-8 (contents, portarias, certification), art. 23 n.ºs 3-5 (communications, publicity), art. 41
n.ºs 1, 3, 7, 8, art. 42 n.º 1, art. 72 n.º 2 (place of publication). The list of art. 71 infractions is not enumerated: all
share one frame.
-/

namespace Law.Acts.DL_81_C_2017.P013

open Law
open Law.Prazos (mesesAntes)

/-! ## Helpers -/

/-- `t` plus `k` months, day clamped to the end of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.m - 1 + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Day `t` falls on or before the last day of a term of `n` days that starts after `s`. -/
def withinDays (s t : Date) (n : Nat) : Bool := decide (t.toDays ≤ s.toDays + n)

/-- Day `t` falls on or before the end of a term of `k` months that starts at `s`. -/
def withinMonths (s t : Date) (k : Nat) : Bool := decide (t ≤ addMonths s k)

/-! ## Decreto art. 3 and art. 4 -/

/-- Entry into force of the decree-law (decreto art. 6), the reference date of decreto art. 3 n.º 1. -/
def entryIntoForce : Date := ⟨2018, 1, 1⟩

/-- Source: DL 81-C/2017 [decreto] art. 3 n.º 1 (vigor 2019-01-02). Last day to file the authorisation request. -/
def transitionalRequestDeadline : Date := ⟨2018, 12, 31⟩

/-- Source: DL 81-C/2017 [decreto] art. 3 n.º 1 (vigor 2019-01-02). Last day of the transitional period. -/
def transitionEnd : Date := ⟨2019, 7, 31⟩

/-- Situation of a person under the transitional regime. -/
structure Transitional where
  /-- Was carrying on the activity on 1 January 2018. -/
  activeAtEntry : Bool
  /-- Date the authorisation request was filed with the Banco de Portugal, if any. -/
  request : Option Date
  /-- Decision on the request: date and whether authorisation was granted. -/
  decision : Option (Date × Bool)
  /-- Registered with the Banco de Portugal. -/
  registered : Bool

/-- Eligible for the transitional regime: active on entry into force and request filed by 31 December 2018. -/
def Transitional.eligible (c : Transitional) : Bool :=
  c.activeAtEntry && match c.request with
    | some r => decide (r ≤ transitionalRequestDeadline)
    | none => false

/-- Source: DL 81-C/2017 [decreto] art. 3 n.º 1 e n.º 3 (vigor 2019-01-02). May the person carry on the activity on
`today`? An earlier decision prevails; within the period eligible persons may continue without authorisation; after it only
authorisation and registration allow the activity. -/
def mayOperate (c : Transitional) (today : Date) : Bool :=
  let granted := match c.decision with
    | some (d, g) => decide (d ≤ today) && g
    | none => false
  let refused := match c.decision with
    | some (d, g) => decide (d ≤ today) && !g
    | none => false
  if refused then false
  else if c.eligible && decide (today ≤ transitionEnd) then true
  else granted && c.registered

/-- Source: DL 81-C/2017 [decreto] art. 3 n.º 2 (vigor 2019-01-02). The conduct, information and assistance duties bind
persons operating under the transitional regime during the period. -/
def transitionalDutiesApply (c : Transitional) (today : Date) : Bool :=
  c.eligible && decide (today ≤ transitionEnd)

/-- A refusal notified before the end of the period ends the transitional permission at once. -/
theorem refusal_prevails (c : Transitional) (d today : Date) (h : c.decision = some (d, false)) (hd : d ≤ today) :
    mayOperate c today = false := by
  simp [mayOperate, h, hd]

/-- After 31 July 2019 nobody operates without authorisation and registration (n.º 3). -/
theorem after_transition_needs_authorisation (c : Transitional) (today : Date) (ht : transitionEnd < today)
    (hop : mayOperate c today = true) : c.registered = true ∧ ∃ d, c.decision = some (d, true) := by
  have hn : ¬ today ≤ transitionEnd := fun h => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le ht h)
  unfold mayOperate at hop
  cases hdec : c.decision with
  | none => simp [hdec, hn] at hop
  | some p =>
    obtain ⟨d, g⟩ := p
    cases g <;> simp_all

/-- Date of publication of the decree-law (Diário da República n.º 130/2017, 2.º Suplemento, 2017-07-07). -/
def publication : Date := ⟨2017, 7, 7⟩

/-- Source: DL 81-C/2017 [decreto] art. 4 (vigor 1900-01-01). The portarias of arts. 13 n.ºs 4 and 6 and 15 n.ºs 3 and 4
and the Banco de Portugal avisos are due within 90 days of publication. -/
def regulationDeadline : Date := publication.addDays 90

/-- The regulations were due on 5 October 2017, before the regime entered into force. -/
theorem regulation_before_entry :
    publication.toDays + 90 = Date.toDays ⟨2017, 10, 5⟩ ∧ publication.toDays + 90 < entryIntoForce.toDays := by
  decide

/-! ## Art. 3 j)-m) and art. 17: who is an intermediary, and in which category -/

/-- A contrato de vinculação: number of lenders or groups party to it, and whether together they represent the majority
of the market. -/
structure Binding where
  parties : Nat
  majorityOfMarket : Bool

/-- Source: DL 81-C/2017 [anexo2] art. 17 (vigor 1900-01-01). Only a binding contract with one lender, one group, or a
number of lenders/groups not representing the majority of the market allows the bound categories. -/
def validBinding (b : Binding) : Bool := b.parties == 1 || (decide (1 ≤ b.parties) && !b.majorityOfMarket)

/-- Profile of a person offering credit-related services. -/
structure Profile where
  isLender : Bool
  /-- Only introduces consumers to a lender or intermediary. -/
  onlyIntroduces : Bool
  /-- Provides the services of art. 4 professionally against a pecuniary or other agreed consideration. -/
  paidProfessionalServices : Bool
  legalPerson : Bool
  /-- Supplier of goods or services acting with a view to selling its own goods or services. -/
  supplierOfOwnGoods : Bool
  binding : Option Binding

inductive Category where
  | bound
  | ancillary
  | unbound
  deriving DecidableEq, Repr

/-- Source: DL 81-C/2017 [anexo2] art. 3 j) (vigor 1900-01-01). Intermediário de crédito: not a lender, not a mere
introducer, providing the art. 4 services professionally against consideration. -/
def isIntermediary (p : Profile) : Bool :=
  !p.isLender && !p.onlyIntroduces && p.paidProfessionalServices

/-- Source: DL 81-C/2017 [anexo2] art. 3 k) l) m) (vigor 1900-01-01). Category of the intermediary: bound or ancillary
with a (valid, art. 17) binding contract, unbound only as a legal person without one; `none` if no category fits. -/
def category (p : Profile) : Option Category :=
  if !isIntermediary p then none
  else match p.binding with
    | some b => if validBinding b then some (if p.supplierOfOwnGoods then .ancillary else .bound) else none
    | none => if p.legalPerson then some .unbound else none

/-- A natural person can act as intermediary only under a binding contract. -/
theorem natural_person_needs_binding (p : Profile) (hn : p.legalPerson = false) (hb : p.binding = none) :
    category p = none := by
  simp [category, hn, hb]

/-- A single lender holding the majority of the market is still a valid counterparty (art. 17 "um único mutuante"). -/
theorem single_majority_lender_allowed : validBinding ⟨1, true⟩ = true := by decide

/-- Two lenders that together hold the majority of the market are not. -/
theorem two_majority_lenders_excluded : validBinding ⟨2, true⟩ = false := by decide

/-! ## Art. 13: knowledge and competence -/

/-- Activities that count for the experience route of n.º 3. -/
inductive Experience where
  /-- Intermediary, board member of an intermediary or technical manager (a)). -/
  | intermediaryOrManager
  /-- Worker of a lender, directly involved in granting credit or not (b)). -/
  | lenderWorker (directlyInvolved : Bool)
  /-- Worker of an intermediary, directly involved in intermediation or not (c)). -/
  | intermediaryWorker (directlyInvolved : Bool)

def Experience.counts : Experience → Bool
  | .intermediaryOrManager => true
  | .lenderWorker d => d
  | .intermediaryWorker d => d

/-- Qualifications of a natural person. -/
structure Qualifications where
  compulsorySchooling : Bool
  /-- Professional certification with the minimum contents of the portaria. -/
  certification : Bool
  /-- Degree, CTeSP or post-secondary diploma whose curriculum includes the minimum contents. -/
  diplomaWithContents : Bool
  /-- Periods of activity, in months (consecutive or interpolated). -/
  experience : List (Experience × Nat)

/-- Months of qualifying experience. -/
def Qualifications.qualifyingMonths (q : Qualifications) : Nat :=
  (q.experience.filter (fun e => e.1.counts)).foldl (fun acc e => acc + e.2) 0

/-- Source: DL 81-C/2017 [anexo2] art. 13 n.º 3 (vigor 1900-01-01). Last day of the experience route. -/
def experienceRouteEnd : Date := ⟨2019, 3, 21⟩

/-- Source: DL 81-C/2017 [anexo2] art. 13 n.º 2 e n.º 3 (vigor 1900-01-01). Adequate knowledge and competence assessed at
`asOf`: schooling plus certification, or a diploma with the contents, or (until 21 March 2019) three years of qualifying
experience. -/
def competent (q : Qualifications) (asOf : Date) : Bool :=
  (q.compulsorySchooling && q.certification) || q.diplomaWithContents ||
  (decide (asOf ≤ experienceRouteEnd) && decide (36 ≤ q.qualifyingMonths))

/-- Request-date reading of n.º 3: the experience route depends on when the request was filed. -/
def competentByRequest (q : Qualifications) (request _decision : Date) : Bool := competent q request

/-- Assessment-date reading of n.º 3. -/
def competentByDecision (q : Qualifications) (_request decision : Date) : Bool := competent q decision

/-- A person with only three years as an intermediary, filing on the last transitional day and decided on 1 June 2019
(within the 180 days of art. 20), is competent under one reading and not the other. -/
theorem art13_readings_differ :
    let q : Qualifications := ⟨false, false, false, [(.intermediaryOrManager, 36)]⟩
    competentByRequest q transitionalRequestDeadline ⟨2019, 6, 1⟩ = true ∧
    competentByDecision q transitionalRequestDeadline ⟨2019, 6, 1⟩ = false := by
  decide

/-- Experience as a lender's worker not directly involved in credit never counts. -/
theorem indirect_experience_never_counts (n : Nat) (asOf : Date) :
    competent ⟨false, false, false, [(.lenderWorker false, n)]⟩ asOf = false := by
  simp [competent, Qualifications.qualifyingMonths, Experience.counts]

/-! ## Art. 20: decision term and tacit approval (day numbers) -/

/-- Source: DL 81-C/2017 [anexo2] art. 20 n.º 1 (vigor 1900-01-01). Last day for notifying the decision: 90 days from the
receipt of the request or of the latest elements asked for, never later than 180 days from the initial filing. -/
def decisionDeadline (filed : Nat) (elements : Option Nat) : Nat :=
  min (elements.getD filed + 90) (filed + 180)

/-- Source: DL 81-C/2017 [anexo2] art. 20 n.º 2 (vigor 1900-01-01). Tacit approval is presumed on day `today` if no
decision was notified by the deadline. -/
def tacitApproval (filed : Nat) (elements notified : Option Nat) (today : Nat) : Bool :=
  decide (decisionDeadline filed elements < today) &&
    match notified with
    | some n => decide (decisionDeadline filed elements < n)
    | none => true

theorem decision_within_180 (filed : Nat) (e : Option Nat) : decisionDeadline filed e ≤ filed + 180 :=
  Nat.min_le_right _ _

/-- Elements received after day 180 arrive after the term has already run out. -/
theorem late_elements_tacit (filed e : Nat) (h : filed + 180 < e) :
    decisionDeadline filed (some e) < e ∧ tacitApproval filed (some e) none e = true := by
  simp [decisionDeadline, tacitApproval]; omega

/-! ## Arts. 22, 25, 27, 28: caducidade and registration -/

/-- Source: DL 81-C/2017 [anexo2] art. 25 n.º 3 (vigor 1900-01-01). An intermediary not constituted at the time of the
request must promote its registration within six months of the authorisation (notification or tacit approval). -/
def ownRegistrationDeadline (authorisation : Date) : Date := addMonths authorisation 6

/-- Source: DL 81-C/2017 [anexo2] art. 25 n.º 2 (vigor 1900-01-01). The Banco de Portugal registers the intermediary ex
officio within 30 days of the authorisation. -/
def bdpRegistrationDeadline (authorisation : Date) : Date := authorisation.addDays 30

/-- Source: DL 81-C/2017 [anexo2] art. 25 n.º 1 (vigor 1900-01-01). No activity before registration. -/
def mayStartActivity (registered : Bool) : Bool := registered

/-- Source: DL 81-C/2017 [anexo2] art. 25 n.º 4 (vigor 1900-01-01). A registration request is deemed granted on `today` if
the Banco de Portugal did not object within 30 days of the complete request or of the complementary information. -/
def deemedRegistered (received : Date) (complement objection : Option Date) (today : Date) : Bool :=
  let base := complement.getD received
  !withinDays base today 30 &&
    match objection with
    | some o => !withinDays base o 30
    | none => true

/-- Source: DL 81-C/2017 [anexo2] art. 27 n.º 1 (vigor 1900-01-01). Changes to registered elements must be requested within
30 days of the fact. -/
def changeRequestOnTime (fact request : Date) : Bool := withinDays fact request 30

/-- Source: DL 81-C/2017 [anexo2] art. 27 n.º 2 (vigor 1900-01-01). The change is deemed registered under the same 30-day
no-objection rule as art. 25 n.º 4. -/
def changeDeemedRegistered (received : Date) (complement objection : Option Date) (today : Date) : Bool :=
  deemedRegistered received complement objection today

/-- Who must register a board member or technical manager, and by when. -/
structure BoardRegistration where
  /-- First registration after the authorisation, and the intermediary was already constituted at the request. -/
  initialConstituted : Bool
  /-- Initial registration of an intermediary not constituted at the request (n.º 2). -/
  initialNotConstituted : Bool

/-- Source: DL 81-C/2017 [anexo2] art. 28 n.ºs 1 a 3 (vigor 1900-01-01). Deadline for registering a board member or
technical manager: 30 days from the authorisation (Banco de Portugal, ex officio) in the initial case of a constituted
intermediary, otherwise 30 days from the designation (by the intermediary). -/
def boardRegistrationDeadline (b : BoardRegistration) (authorisation designation : Date) : Date :=
  if b.initialConstituted then authorisation.addDays 30 else designation.addDays 30

/-- Source: DL 81-C/2017 [anexo2] art. 28 n.º 4 (vigor 1900-01-01). Acts of an unregistered board member remain valid. -/
def boardActValid (_registered : Bool) : Bool := true

/-- Caducidade inputs. -/
structure LapseCase where
  renounced : Bool
  deathOrDissolution : Bool
  notConstitutedAtRequest : Bool
  /-- Date of notification of the authorisation, or of the tacit approval. -/
  authorisation : Date
  registrationRequest : Option Date

/-- Source: DL 81-C/2017 [anexo2] art. 22 (vigor 1900-01-01). The authorisation lapses on express renunciation, death or
dissolution, or if an intermediary not constituted at the request does not request registration within six months. -/
def lapsed (c : LapseCase) (today : Date) : Bool :=
  c.renounced || c.deathOrDissolution ||
  (c.notConstitutedAtRequest &&
    match c.registrationRequest with
    | some r => !withinMonths c.authorisation r 6
    | none => !withinMonths c.authorisation today 6)

/-- Art. 22 c) and art. 25 n.º 3 agree: a registration request made by the art. 25 deadline never makes the authorisation
lapse under c). -/
theorem lapse_matches_registration_term (c : LapseCase) (r today : Date) (hr : c.registrationRequest = some r)
    (hon : r ≤ ownRegistrationDeadline c.authorisation) (h1 : c.renounced = false) (h2 : c.deathOrDissolution = false) :
    lapsed c today = false := by
  simp [lapsed, hr, h1, h2, withinMonths, ownRegistrationDeadline] at *
  intro _; exact hon

/-! ## Art. 23: revocation -/

/-- Revocation inputs. -/
structure RevocationCase where
  falseStatements : Bool
  /-- A requirement of section I is missing. -/
  requirementMissing : Bool
  /-- The fact occurred, or became known, after the notification of the authorisation. -/
  factAfterNotification : Bool
  knownAfterNotification : Bool
  seriousOrRepeatedViolation : Bool
  /-- Days on which the intermediary actually carried on the activity or provided advice. -/
  activityDays : List Date

/-- Source: DL 81-C/2017 [anexo2] art. 23 n.º 1 d) (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. No activity in the six months before `today`. -/
def inactiveSixMonths (c : RevocationCase) (today : Date) : Bool :=
  c.activityDays.all (fun d => !(decide (mesesAntes today 6 ≤ d) && decide (d ≤ today)))

/-- On 31 August, activity on 28 February still counts, and activity on the 27th does not. -/
example :
    let caso := fun d : Date => RevocationCase.mk false false false false false [d]
    inactiveSixMonths (caso ⟨2026, 2, 28⟩) ⟨2026, 8, 31⟩ = false ∧
    inactiveSixMonths (caso ⟨2026, 2, 27⟩) ⟨2026, 8, 31⟩ = true := by decide

/-- Source: DL 81-C/2017 [anexo2] art. 23 n.º 1 e n.º 2 (vigor 1900-01-01). A revocation ground exists (the revocation
itself is discretionary): false statements, a supervening lack of requirements (facts after the notification or known only
after it), serious or repeated violation, or six months of inactivity. -/
def revocationGround (c : RevocationCase) (today : Date) : Bool :=
  c.falseStatements ||
  (c.requirementMissing && (c.factAfterNotification || c.knownAfterNotification)) ||
  c.seriousOrRepeatedViolation || inactiveSixMonths c today

/-- Source: DL 81-C/2017 [anexo2] art. 23 n.º 6 (vigor 1900-01-01). Revocation removes the intermediary from the register
immediately. -/
def registeredAfterRevocation (registeredBefore revoked : Bool) : Bool :=
  registeredBefore && !revoked

/-- An intermediary authorised on 2019-01-10, not constituted at the request, that lawfully registers on 2019-07-09 (within
the six months of arts. 22 c) and 25 n.º 3) and could not act before (art. 25 n.º 1), already meets ground d) on the day
of its registration, without any fault. -/
theorem revocation_ground_d_after_lawful_registration :
    let auth : Date := ⟨2019, 1, 10⟩
    let reg : Date := ⟨2019, 7, 9⟩
    reg ≤ ownRegistrationDeadline auth ∧
    revocationGround ⟨false, false, false, false, false, []⟩ reg = true := by
  decide

/-! ## Arts. 36, 39, 41, 42: cross-border activity -/

/-- Party bound by a paragraph. -/
inductive Party where
  | intermediary
  | bancoDePortugal
  deriving DecidableEq, Repr

/-- Source: DL 81-C/2017 [anexo2] art. 36 n.ºs 1 a 4 (vigor 1900-01-01). Who each paragraph binds: n.º 1 prior notification
(intermediary), n.º 2 communication to the host authority within one month (Banco de Portugal), n.º 3 one-month waiting term
(intermediary), n.º 4 14-day information on lapse or revocation (Banco de Portugal). -/
def art36Bearer : Nat → Option Party
  | 1 => some .intermediary
  | 2 => some .bancoDePortugal
  | 3 => some .intermediary
  | 4 => some .bancoDePortugal
  | _ => none

/-- Source: DL 81-C/2017 [anexo2] art. 36 n.º 2 (vigor 1900-01-01). Last day for the Banco de Portugal's communication. -/
def bdpPassportDeadline (received : Date) : Date := addMonths received 1

/-- Source: DL 81-C/2017 [anexo2] art. 36 n.º 1 e n.º 3 (vigor 1900-01-01). May the intermediary start in the host State on
`today`? Only after notifying the Banco de Portugal and one month after being told of the communication. -/
def mayStartAbroad (notified : Bool) (toldOfCommunication : Option Date) (today : Date) : Bool :=
  notified && match toldOfCommunication with
    | some t => decide (addMonths t 1 ≤ today)
    | none => false

/-- Source: DL 81-C/2017 [anexo2] art. 36 n.º 4 (vigor 1900-01-01). Last day to inform the host authority of a lapse or
revocation. -/
def hostInformationDeadline (event : Date) : Date := event.addDays 14

/-- Source: DL 81-C/2017 [anexo2] art. 71 n) (vigor 1900-01-01). Paragraphs of art. 36 cited by the infraction. -/
def art71nCited : List Nat := [2, 4]

/-- Finding: art. 71 n) punishes the intermediary's failure to notify or to wait, but cites art. 36 n.ºs 2 and 4, both of
which bind only the Banco de Portugal; the intermediary's duties are n.ºs 1 and 3. -/
theorem art71n_cites_bdp_duties :
    art71nCited.all (fun k => art36Bearer k == some .bancoDePortugal) = true ∧
    [1, 3].all (fun k => art36Bearer k == some .intermediary) = true := by
  decide

/-- Source: DL 81-C/2017 [anexo2] art. 39 n.º 1 e n.º 2 (vigor 1900-01-01). An intermediary authorised elsewhere may start
in Portugal one month after its home authority told it that the Banco de Portugal received the communication. -/
def mayStartInPortugal (toldByHome : Option Date) (today : Date) : Bool :=
  match toldByHome with
  | some t => decide (addMonths t 1 ≤ today)
  | none => false

/-- Source: DL 81-C/2017 [anexo2] art. 39 n.º 3 (vigor 1900-01-01). Branch supervision organised on time: before the
branch starts, or within two months of the communication (either limb suffices). -/
def branchSupervisionOnTime (organised start received : Date) : Bool :=
  decide (organised ≤ start) || decide (organised ≤ addMonths received 2)

/-- Strict reading of art. 39 n.º 3: by whichever of the two dates comes first. -/
def branchSupervisionOnTimeStrict (organised start received : Date) : Bool :=
  decide (organised ≤ start) && decide (organised ≤ addMonths received 2)

/-- Communication received 2020-01-10, branch lawfully starts 2020-02-15, supervision organised 2020-03-01. -/
theorem art39_readings_differ :
    branchSupervisionOnTime ⟨2020, 3, 1⟩ ⟨2020, 2, 15⟩ ⟨2020, 1, 10⟩ = true ∧
    branchSupervisionOnTimeStrict ⟨2020, 3, 1⟩ ⟨2020, 2, 15⟩ ⟨2020, 1, 10⟩ = false := by
  decide

/-- Stage reached under art. 41 n.º 2. -/
inductive BranchStage where
  | orderCessation
  | adequateMeasures
  | preventNewOperations
  deriving DecidableEq, Repr

/-- Source: DL 81-C/2017 [anexo] art. 41 n.º 2 (vigor 1900-01-01). Escalation against a branch that breaches the listed
rules: order to cease (a)); if it does not cease, adequate measures and information to the home authority (b)); if it
persists despite them, measures up to preventing new operations, after informing the home authority (c)). -/
def branchStage (ceasedAfterOrder persistsAfterMeasures : Bool) : BranchStage :=
  if ceasedAfterOrder then .orderCessation
  else if persistsAfterMeasures then .preventNewOperations
  else .adequateMeasures

/-- Source: DL 81-C/2017 [anexo] art. 41 n.º 4 (vigor 1900-01-01). The Banco de Portugal must act (and may refer to the
EBA) if the home authority took no adequate measures within one month of the communication, or the intermediary persists in
clearly harmful conduct. -/
def hostMustAct (communication : Date) (homeMeasures : Option Date) (persistsHarmful : Bool) (today : Date) : Bool :=
  persistsHarmful ||
  (decide (addMonths communication 1 < today) &&
    match homeMeasures with
    | some m => decide (addMonths communication 1 < m)
    | none => true)

/-- Source: DL 81-C/2017 [anexo] art. 41 n.º 5 e n.º 6 (vigor 1900-01-01). Measures under n.º 4 a) go to the EBA; measures
under n.º 2 c) or n.º 4 a) go to the Commission. -/
def informCommission (stage : BranchStage) (actedUnderN4 : Bool) : Bool :=
  stage == .preventNewOperations || actedUnderN4

/-- Source: DL 81-C/2017 [anexo2] art. 42 n.ºs 2 e 3 (vigor 1900-01-01). Under free provision of services the Banco de
Portugal only informs the home authority; it may intervene on the same one-month trigger as art. 41 n.º 4. -/
def fpsHostMayIntervene (communication : Date) (homeMeasures : Option Date) (persistsHarmful : Bool) (today : Date) : Bool :=
  hostMustAct communication homeMeasures persistsHarmful today

/-- Without persistence, neither art. 41 n.º 4 nor art. 42 n.º 3 triggers within the home authority's month. -/
theorem no_trigger_within_month (c t : Date) (m : Option Date) (h : t ≤ addMonths c 1) :
    fpsHostMayIntervene c m false t = false := by
  have : ¬ addMonths c 1 < t := fun h' => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h' h)
  simp [fpsHostMayIntervene, hostMustAct, this]

/-! ## Arts. 59, 62, 70: contracts and ADR -/

/-- Elements of a binding contract (art. 59 n.º 2 a)-i), n.º 3). -/
structure BindingContract where
  durableMedium : Bool
  /-- Number of the n.º 2 elements a)-i) present. -/
  elementsPresent : Nat
  advertisingAuthorised : Bool
  advertisingClauses : Bool

/-- Source: DL 81-C/2017 [anexo2] art. 59 n.ºs 1 a 3 (vigor 1900-01-01). The binding contract is on paper or a durable
medium, contains all nine elements of n.º 2 and, if advertising is authorised, the two clauses of n.º 3. -/
def bindingContractCompliant (c : BindingContract) : Bool :=
  c.durableMedium && decide (9 ≤ c.elementsPresent) && (!c.advertisingAuthorised || c.advertisingClauses)

/-- Source: DL 81-C/2017 [anexo2] art. 59 n.º 4 (vigor 1900-01-01). Both parties keep the binding contract while it is in
force and until five years after its end. -/
def mustArchiveBinding (ended : Option Date) (today : Date) : Bool :=
  match ended with
  | some e => decide (today ≤ addMonths e 60)
  | none => true

/-- Source: DL 81-C/2017 [anexo2] art. 62 n.º 2 g) (vigor 1900-01-01). The consumer may terminate the intermediation
contract without cause within three days of its conclusion. -/
def mayWithdraw (concluded today : Date) : Bool := decide (concluded ≤ today) && withinDays concluded today 3

/-- Source: DL 81-C/2017 [anexo2] art. 62 n.ºs 1 a 3 (vigor 1900-01-01). An unbound intermediary may provide services only
after concluding a written (durable medium) contract with the seven elements of n.º 2, a copy delivered to every party. -/
def intermediationCompliant (concludedBefore durable allCopiesDelivered : Bool) (elementsPresent : Nat) : Bool :=
  concludedBefore && durable && allCopiesDelivered && decide (7 ≤ elementsPresent)

/-- Source: DL 81-C/2017 [anexo2] art. 70 n.ºs 2 a 4 (vigor 1900-01-01). ADR duty: adhesion to at least two entities,
cross-border disputes routed to a FIN-NET member, and the adhesions communicated within 15 days. -/
def adrCompliant (entities : Nat) (finNet : Bool) (adhesion communicated : Date) : Bool :=
  decide (2 ≤ entities) && finNet && withinDays adhesion communicated 15

/-! ## Arts. 71-73: coimas and accessory sanctions -/

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DL 81-C/2017 [anexo2] art. 71 (vigor 1900-01-01). Every infraction of a)-uu): € 750 to € 50 000 for a natural
person, € 1 500 to € 250 000 for a legal person. -/
def coimaFrame (legalPerson : Bool) : Frame :=
  if legalPerson then ⟨150000, 25000000⟩ else ⟨75000, 5000000⟩

def inFrame (legalPerson : Bool) (x : Cents) : Bool :=
  decide ((coimaFrame legalPerson).min ≤ x) && decide (x ≤ (coimaFrame legalPerson).max)

/-- The frames overlap: every amount from € 1 500 to € 50 000 fits both. -/
theorem frames_overlap (x : Int) (h1 : 150000 ≤ x) (h2 : x ≤ 5000000) : inFrame true x ∧ inFrame false x := by
  refine ⟨?_, ?_⟩ <;> simp only [inFrame, coimaFrame, if_true, Bool.false_eq_true, if_false, Bool.and_eq_true,
    decide_eq_true_eq]
  · exact ⟨h1, Int.le_trans h2 (by decide)⟩
  · exact ⟨Int.le_trans (by decide) h1, h2⟩

/-- Accessory sanctions imposed with a coima (art. 72 n.º 1); durations in months. -/
structure Accessory where
  lossOfBenefit : Bool
  lossOfObject : Bool
  activityBanMonths : Nat
  boardBanMonths : Nat
  technicalManagerBanMonths : Nat
  publication : Bool

/-- Source: DL 81-C/2017 [anexo2] art. 72 n.º 1 (vigor 1900-01-01). The bans of c)-e) last at most three years each. -/
def accessoryLawful (a : Accessory) : Bool :=
  decide (a.activityBanMonths ≤ 36) && decide (a.boardBanMonths ≤ 36) && decide (a.technicalManagerBanMonths ≤ 36)

/-- Beneficiary of coimas. -/
inductive Beneficiary where
  | state
  deriving DecidableEq, Repr

/-- Phase in which the conviction became final. -/
inductive Phase where
  | administrative
  | judicial
  deriving DecidableEq, Repr

/-- Source: DL 81-C/2017 [anexo2] art. 73 (vigor 1900-01-01). The whole proceeds of art. 71 coimas revert to the State,
whatever the phase in which the decision became final. -/
def coimaBeneficiary (_phase : Phase) : Beneficiary := .state

end Law.Acts.DL_81_C_2017.P013
