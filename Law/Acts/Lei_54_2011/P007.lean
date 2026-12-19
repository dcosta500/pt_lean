import Law.Common

/-!
# Lei n.º 54/2011 (Conselho das Finanças Públicas) — batch 007

Articles formalized:
* `decreto` art. 2 (transitional rules: funding of the council, first appointment, staggered first mandates);
* `anexo` art. 13 (appointment deadlines), 14 (duration, renewal, cooling-off), 16 (irremovability, ineligibility,
  incompatibilities), 17 (meetings, quorum, majority, casting vote), 24 (fiscal único: five-year non-renewable
  term), 25 (fiscal único: 10-day prior opinion on immovable property), 26 (technical services: director's
  commission, exclusivity of staff).
Triaged: none (the triage file is empty).

## Modelling choices and readings
* Day periods "no prazo de N dias a contar de X" / "nos N dias posteriores a X" are encoded by `withinDays X N act`
  (`act.toDays ≤ X.toDays + N`, i.e. on or before `X.addDays N`, last day included). Year periods use `addYears` (same day and month; 29 February rolls back to
  the last day of February). Neither the act nor the encoding applies holiday rules; this is a reading.
* Entry into force (decreto art. 3, read from the DB): "no dia seguinte ao da sua publicação"; publication date
  2011-10-19 (DR n.º 201/2011, Série I, from the DB header), hence `entryIntoForce = 2011-10-20`.
* Decreto art. 2 n.º 2: "só pode ser reduzida em circunstâncias excepcionais, devidamente fundamentadas" — both
  judgements are Bool inputs.
* Anexo art. 13 n.º 2 "Até 60 dias antes do final dos mandatos": the appointment is on time iff
  `nomination + 60 days ≤ mandate end`. Theorems: `early_vacancy_at_most_65_days` (n.º 3 to 5 chained),
  `holdover_at_most_30_days` (art. 14 n.º 2 with art. 13 n.º 5).
* `staggering_persists`: the staggered first mandates (decreto art. 2 n.º 4) keep the three groups' end years
  apart only while no mandate ends early; a replacement under art. 13 n.º 3 gets a full seven-year mandate
  (art. 14 n.º 1 draws no distinction), which can realign them (note).
* Anexo art. 14 n.º 3 vs n.º 4: the renewal of a non-executive member's mandate is read as an exception to the
  five-year cooling-off of n.º 4 (lex specialis). Read literally, n.º 4 bars every re-appointment made before five
  years from the end of the previous mandate, and a renewal (an appointment made, by art. 13 n.º 2, before the
  mandate ends) always falls inside that window: `literal_cooloff_kills_renewal` shows that under that reading the
  exception in n.º 3 could never be used. This is a drafting point resolved by ordinary interpretation, not a
  finding.
* Anexo art. 16 n.º 1 lists alíneas b), c), e), f), g), h) of art. 15 n.º 1 (read from the DB) as the exceptions
  to irremovability; d) (renúncia) and a) (end of term) are not removals, so their omission is harmless (note).
* Anexo art. 16 n.º 2 "quem seja, ou nos últimos dois anos tenha sido": ineligible iff currently in such an office,
  or the office ended less than two years before the appointment (`appointment < addYears end 2`).
* Anexo art. 16 n.º 3 restricts members' other functions only "em Portugal" or in entities that may generate a
  conflict of interest; art. 26 n.º 10 bars staff from any other function. Hence a non-conflicting function abroad
  is open to a member but not to a staff member (`member_vs_staff_asymmetry`). An asymmetry of policy, not a
  finding.
* Anexo art. 17: "maioria simples" is read as more votes for than against among votes cast; the casting vote of
  n.º 5 settles exact ties. The five seats (art. 12 n.º 1 and 4, read from the DB) are the roles of `Role`.
  `casting_vote_always_available` shows that whenever the quorum of n.º 3 is met, the president or the
  vice-president is present, so n.º 5 never leaves a tie unresolved.
* Anexo art. 24 n.º 2 "devendo assegurar funções até à sua substituição": the hold-over has no limit.

## Findings
None.

## Left out
Decreto art. 2 n.º 2 beyond the reduction condition; anexo art. 13 n.º 1, 16 n.º 1 (beyond the list of
exceptions), 17 n.º 2 and 6 (timeliness, secretary without vote — organisational), 24 n.º 1 and 3 (who designates,
remuneration — organisational), 25 a), b), d), e), f) (competences with no deadline), 26 n.º 1, 2, 4 to 9
(organisation, recruitment and pay of staff).
-/

namespace Law.Acts.Lei_54_2011.P007

open Law

/-! ## Calendar helpers -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- An act dated `act` is on time for `deadline` (the deadline day itself counts). -/
def onTime (deadline act : Date) : Bool := decide (act ≤ deadline)

/-- Source: Lei 54/2011 [decreto] art. 3 (vigor 1900-01-01). Entry into force: day after publication
    (2011-10-19, DR n.º 201/2011). -/
def entryIntoForce : Date := ⟨2011, 10, 20⟩

/-! ## Members of the conselho superior -/

/-- Source: Lei 54/2011 [anexo] art. 12 n.º 4 (vigor 1900-01-01). The five seats: president, vice-president,
    executive member and two non-executive members. -/
inductive Role where
  | president | vicePresident | executive | nonExecutive1 | nonExecutive2
  deriving DecidableEq, Repr

def Role.all : List Role :=
  [.president, .vicePresident, .executive, .nonExecutive1, .nonExecutive2]

def Role.isNonExecutive : Role → Bool
  | .nonExecutive1 | .nonExecutive2 => true
  | _ => false

/-- An act dated `act` is within `n` days of `trigger` (day count on `Date.toDays`, the last day included). -/
def withinDays (trigger : Date) (n : Nat) (act : Date) : Bool := decide (act.toDays ≤ trigger.toDays + n)

/-! ## Decreto art. 2 — transitional rules -/

/-- Source: Lei 54/2011 [decreto] art. 2 n.º 3 (vigor 1900-01-01). The first appointment of the members takes
    place within 60 days of the entry into force. -/
def firstNominationOnTime (nomination : Date) : Bool := withinDays entryIntoForce 60 nomination

/-- Source: Lei 54/2011 [decreto] art. 2 n.º 1 (vigor 1900-01-01). The funds to start operating are made available,
    by order of the Finance Minister, within 10 days of the first appointment. -/
def startupFundsOnTime (firstNomination funds : Date) : Bool := withinDays firstNomination 10 funds

/-- Source: Lei 54/2011 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Effective exercise of functions starts only once
    the funds have been allocated: functions are exercised on `t` iff funds were allocated on or before `t`. -/
def functionsStarted (fundsAllocated : Option Date) (t : Date) : Bool :=
  match fundsAllocated with
  | none => false
  | some f => decide (f ≤ t)

/-- Source: Lei 54/2011 [decreto] art. 2 n.º 2 (vigor 1900-01-01). In later years the budget appropriation may be
    reduced only in exceptional, duly reasoned circumstances. -/
def appropriationReductionAllowed (exceptional reasoned : Bool) : Bool := exceptional && reasoned

/-- Source: Lei 54/2011 [decreto] art. 2 n.º 4 (vigor 1900-01-01). Length in years of the mandates of the first
    appointment: president 7, vice-president and executive member 5, non-executive members 3. -/
def firstMandateYears : Role → Nat
  | .president => 7
  | .vicePresident | .executive => 5
  | .nonExecutive1 | .nonExecutive2 => 3

/-- If the first appointment and the funding are both on time, the funds (and so the start of effective
    functions) come at the latest 70 days after the entry into force. -/
theorem latest_effective_start (nom funds : Date)
    (hn : firstNominationOnTime nom = true) (hf : startupFundsOnTime nom funds = true) :
    funds.toDays ≤ entryIntoForce.toDays + 70 := by
  simp only [firstNominationOnTime, startupFundsOnTime, withinDays, decide_eq_true_eq] at hn hf
  omega

/-- The 70-day bound is the calendar date 2011-12-29. -/
example : entryIntoForce.addDays 70 = ⟨2011, 12, 29⟩ := by decide +kernel

/-! ## Anexo art. 14 — duration and renewal of mandates -/

/-- Source: Lei 54/2011 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Ordinary mandate: seven years.
    Combined with Lei 54/2011 [decreto] art. 2 n.º 4 for the first appointment. -/
def mandateYears (role : Role) (firstAppointment : Bool) : Nat :=
  if firstAppointment then firstMandateYears role else 7

/-- Source: Lei 54/2011 [anexo] art. 14 n.º 1 (vigor 1900-01-01). End date of a mandate begun on `start`. -/
def mandateEnd (role : Role) (firstAppointment : Bool) (start : Date) : Date :=
  addYears start (mandateYears role firstAppointment)

/-- Source: Lei 54/2011 [anexo] art. 14 n.º 3 (vigor 1900-01-01). A mandate may be renewed only for a non-executive
    member, and only once (`renewalsSoFar` counts earlier renewals of the current run of mandates). -/
def renewalAllowed (role : Role) (renewalsSoFar : Nat) : Bool :=
  role.isNonExecutive && renewalsSoFar == 0

/-- Source: Lei 54/2011 [anexo] art. 14 n.º 4 (vigor 1900-01-01). An outgoing member may be appointed again only
    once five years have passed since the end of the previous mandate (literal text). -/
def cooloffSatisfied (prevEnd appointment : Date) : Bool := decide (addYears prevEnd 5 ≤ appointment)

/-- Source: Lei 54/2011 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Re-appointment of a former member, reading n.º 3
    as an exception to n.º 4: a renewal follows n.º 3; any other re-appointment needs the cooling-off of n.º 4. -/
def reappointmentAllowed (role : Role) (renewal : Bool) (renewalsSoFar : Nat) (prevEnd appointment : Date) :
    Bool :=
  if renewal then renewalAllowed role renewalsSoFar else cooloffSatisfied prevEnd appointment

/-- Source: Lei 54/2011 [anexo] art. 14 n.º 2 (vigor 1900-01-01). A member is in office on day `t` until the
    successor takes office (posse), whatever the end date of the mandate. -/
def inOffice (start : Date) (successorPosse : Option Date) (t : Date) : Bool :=
  decide (start ≤ t) && match successorPosse with
    | none => true
    | some p => decide (t < p)

/-- Under the literal reading of art. 14 n.º 4, an appointment made on or before the end of the previous mandate
    (as a renewal must be, art. 13 n.º 2) never satisfies the cooling-off, so the renewal allowed by n.º 3 would be
    impossible. This is why `reappointmentAllowed` reads n.º 3 as an exception. -/
theorem literal_cooloff_kills_renewal (prevEnd appointment : Date) (hd : prevEnd.d ≤ 31)
    (h : appointment ≤ prevEnd) : cooloffSatisfied prevEnd appointment = false := by
  simp only [cooloffSatisfied, decide_eq_false_iff_not]
  show ¬ (addYears prevEnd 5).key ≤ appointment.key
  have h' : appointment.key ≤ prevEnd.key := h
  simp only [Date.key, addYears] at *
  omega

/-- With the reading adopted, a non-executive member can be renewed once; no other role can. -/
theorem renewal_only_nonexecutive_once (role : Role) (k : Nat) :
    renewalAllowed role k = true ↔ role.isNonExecutive = true ∧ k = 0 := by
  simp [renewalAllowed]

/-- Staggering (decreto art. 2 n.º 4 with anexo art. 14 n.º 1): if every later mandate runs its seven years,
    the president's mandates, the vice-president's/executive's and the non-executives' never end in the same
    year (end years are 7, 5 and 3 modulo 7 counted from the first appointment). -/
theorem staggering_persists (i j : Nat) :
    firstMandateYears .president + 7 * i ≠ firstMandateYears .vicePresident + 7 * j ∧
    firstMandateYears .president + 7 * i ≠ firstMandateYears .nonExecutive1 + 7 * j ∧
    firstMandateYears .vicePresident + 7 * i ≠ firstMandateYears .nonExecutive1 + 7 * j := by
  simp only [firstMandateYears]
  omega

/-! ## Anexo art. 13 — appointment deadlines -/

/-- Source: Lei 54/2011 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Causes of cessation of a mandate, alíneas a) to h). -/
inductive Cessation where
  | endOfTerm        -- a)
  | deathOrIncapacity -- b)
  | courtInterdiction -- c)
  | resignation      -- d)
  | criminalConviction -- e)
  | incompatibility  -- f)
  | unjustifiedAbsences -- g)
  | dismissal        -- h)
  deriving DecidableEq, Repr

/-- Source: Lei 54/2011 [anexo] art. 13 n.º 2 (vigor 1900-01-01). New members are appointed at least 60 days before
    the end of the outgoing members' mandates. -/
def renewalAppointmentOnTime (mandateEnd appointment : Date) : Bool :=
  decide (appointment.toDays + 60 ≤ mandateEnd.toDays)

/-- Source: Lei 54/2011 [anexo] art. 13 n.º 3 (vigor 1900-01-01). After an early cessation (alíneas b) to h) of
    art. 15 n.º 1) a new member is appointed within 30 days; `none` when n.º 3 does not apply (end of term). -/
def vacancyAppointmentOnTime (cause : Cessation) (cessation appointment : Date) : Option Bool :=
  if cause = .endOfTerm then none else some (withinDays cessation 30 appointment)

/-- Source: Lei 54/2011 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Appointments are published in the 2.ª série of the
    Diário da República within five days of the Council of Ministers' deliberation. -/
def publicationOnTime (deliberation publication : Date) : Bool := withinDays deliberation 5 publication

/-- Source: Lei 54/2011 [anexo] art. 13 n.º 5 (vigor 1900-01-01). Taking office before the President of the
    Assembleia da República: within 30 days of the end of the predecessors' mandate, or, in the cases of n.º 3, of
    the publication of the appointment. -/
def posseOnTime (earlyVacancy : Bool) (predecessorEnd publication posse : Date) : Bool :=
  if earlyVacancy then withinDays publication 30 posse else withinDays predecessorEnd 30 posse

/-- After an early cessation, if appointment, publication and taking office all meet their deadlines, the seat is
    vacant at most 65 days (30 + 5 + 30). -/
theorem early_vacancy_at_most_65_days (cause : Cessation) (hc : cause ≠ .endOfTerm)
    (cess appt publ posse prevEnd : Date)
    (ha : vacancyAppointmentOnTime cause cess appt = some true)
    (hp : publicationOnTime appt publ = true)
    (ht : posseOnTime true prevEnd publ posse = true) :
    posse.toDays ≤ cess.toDays + 65 := by
  simp only [vacancyAppointmentOnTime, hc, if_false, Option.some.injEq] at ha
  simp only [publicationOnTime, posseOnTime, if_true, withinDays, decide_eq_true_eq] at ha hp ht
  omega

/-- At the end of a term (art. 14 n.º 2 with art. 13 n.º 5), an outgoing member whose successor takes office on
    time stays in office at most 30 days beyond the end of the mandate. -/
theorem holdover_at_most_30_days (prevEnd publ posse : Date)
    (ht : posseOnTime false prevEnd publ posse = true) :
    posse.toDays ≤ prevEnd.toDays + 30 := by
  simpa [posseOnTime, withinDays] using ht

/-! ## Anexo art. 16 — independence and incompatibilities -/

/-- Source: Lei 54/2011 [anexo] art. 16 n.º 1 (vigor 2015-01-01). Members are irremovable: a mandate can be ended
    against the member only on the grounds of alíneas b), c), e), f), g), h) of art. 15 n.º 1. -/
def endsMandateDespiteIrremovability : Cessation → Bool
  | .deathOrIncapacity | .courtInterdiction | .criminalConviction | .incompatibility
  | .unjustifiedAbsences | .dismissal => true
  | .endOfTerm | .resignation => false

/-- Source: Lei 54/2011 [anexo] art. 16 n.º 2 (vigor 2015-01-01). Ineligibility: whoever holds, or in the last two
    years held, office as MEP, member of a national parliament, of the Government, of a regional government, of an
    executive organ of a local authority or of a party's national executive, or public manager. `lastEnded` is the
    end of the most recent such office (`none` if never held). -/
def eligible (holdsOfficeNow : Bool) (lastEnded : Option Date) (appointment : Date) : Bool :=
  !holdsOfficeNow && match lastEnded with
    | none => true
    | some e => decide (addYears e 2 ≤ appointment)

/-- Source: Lei 54/2011 [anexo] art. 16 n.º 3 (vigor 2015-01-01). During the mandate a member may not hold other
    public or private functions in Portugal, nor in any entity whose remit may give rise to conflicts of interest;
    n.º 4: higher-education teaching and research are not covered (priority to the council's work). -/
def memberOtherFunctionAllowed (inPortugal mayConflict teachingOrResearch : Bool) : Bool :=
  teachingOrResearch || (!inPortugal && !mayConflict)

/-- Source: Lei 54/2011 [anexo] art. 26 n.º 10 (vigor 2015-01-01). Staff of the technical services work exclusively
    for the council; only higher-education teaching, research, conferences, lectures, short training and similar
    activities are possible, and only with the executive committee's authorization. -/
def staffOtherFunctionAllowed (permittedKind authorized : Bool) : Bool := permittedKind && authorized

/-- Members may hold a non-conflicting function outside Portugal; a staff member may not (unless it is one of the
    permitted kinds and authorized). Members' teaching or research needs no authorization; staff's does. -/
theorem member_vs_staff_asymmetry :
    memberOtherFunctionAllowed false false false = true ∧ staffOtherFunctionAllowed false true = false ∧
    memberOtherFunctionAllowed true false true = true ∧ staffOtherFunctionAllowed true false = false := by
  decide

/-! ## Anexo art. 17 — meetings and deliberations -/

/-- Source: Lei 54/2011 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Mandatory meetings: a) results of last year's
    budget execution and the Stability and Growth Programme; b) the multi-annual budget framework and the State
    Budget proposal. -/
inductive MandatoryTopic where
  | budgetExecutionAndSGP
  | multiannualFrameworkAndBudget
  deriving DecidableEq, Repr

/-- Source: Lei 54/2011 [anexo] art. 17 n.º 1 (vigor 1900-01-01). The council meets on the president's initiative,
    at the request of two members, and compulsorily for the topics of a) and b). -/
def meetingCalled (presidentInitiative : Bool) (requestingMembers : Nat) (topic : Option MandatoryTopic) : Bool :=
  presidentInitiative || 2 ≤ requestingMembers || topic.isSome

/-- Source: Lei 54/2011 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Quorum: at least four members present. -/
def quorum (present : Role → Bool) : Bool := decide (4 ≤ (Role.all.filter present).length)

/-- Source: Lei 54/2011 [anexo] art. 17 n.º 5 (vigor 1900-01-01). Casting vote in a tie: the president, and in the
    president's absence the vice-president. -/
def castingVoter (present : Role → Bool) : Option Role :=
  if present .president then some .president
  else if present .vicePresident then some .vicePresident
  else none

/-- Source: Lei 54/2011 [anexo] art. 17 n.º 4 (vigor 1900-01-01). One vote per member, simple majority (more votes
    for than against); with n.º 3 (quorum) and n.º 5 (in a tie the casting voter's vote, `castingFor`, decides). -/
def adopted (present : Role → Bool) (votesFor votesAgainst : Nat) (castingFor : Bool) : Bool :=
  quorum present &&
    (decide (votesAgainst < votesFor) ||
      (votesFor == votesAgainst && (castingVoter present).isSome && castingFor))

/-- Whenever the quorum is met, the president or the vice-president is present: n.º 5 always yields a casting
    vote. -/
theorem casting_vote_always_available (present : Role → Bool) (h : quorum present = true) :
    (castingVoter present).isSome = true := by
  unfold quorum castingVoter Role.all at *
  cases hp : present .president <;> cases hv : present .vicePresident <;>
    cases he : present .executive <;> cases h1 : present .nonExecutive1 <;>
    cases h2 : present .nonExecutive2 <;> simp_all [List.filter]

/-- Source: Lei 54/2011 [anexo] art. 17 n.º 7 (vigor 1900-01-01). Reports are discussed and approved by the
    conselho superior before being made public. -/
def reportMayBePublished (discussed approved : Bool) : Bool := discussed && approved

/-- Source: Lei 54/2011 [anexo] art. 17 n.º 8 (vigor 1900-01-01). Meetings held under n.º 1 (the mandatory topics)
    are followed by parliamentary hearings of the president and vice-president and a joint press conference. -/
def hearingsAndPressRequired (topic : Option MandatoryTopic) : Bool := topic.isSome

/-! ## Anexo art. 24 and 25 — fiscal único -/

/-- Source: Lei 54/2011 [anexo] art. 24 n.º 2 (vigor 1900-01-01). The fiscal único is designated for five years. -/
def fiscalTermEnd (designation : Date) : Date := addYears designation 5

/-- Source: Lei 54/2011 [anexo] art. 24 n.º 2 (vigor 1900-01-01). The designation is not renewable, but the fiscal
    único remains in functions until replaced: in functions on `t` iff designated by then and not yet replaced. -/
def fiscalInFunctions (designation : Date) (replacement : Option Date) (t : Date) : Bool :=
  decide (designation ≤ t) && match replacement with
    | none => true
    | some r => decide (t < r)

/-- Source: Lei 54/2011 [anexo] art. 24 n.º 2 (vigor 1900-01-01). A renewal of the same fiscal único is never
    allowed. -/
def fiscalRenewalAllowed : Bool := false

/-- Source: Lei 54/2011 [anexo] art. 25 c) (vigor 1900-01-01). Acts on immovable property needing the fiscal único's
    prior opinion: acquisition, encumbrance, lease, disposal. -/
inductive ImmovableAct where
  | acquisition | encumbrance | lease | disposal
  deriving DecidableEq, Repr

/-- Source: Lei 54/2011 [anexo] art. 25 c) (vigor 1900-01-01). The prior opinion is issued within 10 days at most
    (counted from the request). -/
def priorOpinionOnTime (_act : ImmovableAct) (request opinion : Date) : Bool := withinDays request 10 opinion

/-- Source: Lei 54/2011 [anexo] art. 25 c) (vigor 1900-01-01). The act may proceed only once a prior opinion
    exists (issued on or before the act date). -/
def immovableActMayProceed (_act : ImmovableAct) (opinion : Option Date) (actDate : Date) : Bool :=
  match opinion with
  | none => false
  | some o => decide (o ≤ actDate)

/-- The fiscal único stays in office indefinitely if never replaced, even after the five years. -/
theorem fiscal_holdover_unbounded (designation t : Date) (h : designation ≤ t) :
    fiscalInFunctions designation none t = true := by
  simp [fiscalInFunctions, h]

/-! ## Anexo art. 26 — technical services -/

/-- Source: Lei 54/2011 [anexo] art. 26 n.º 3 (vigor 2015-01-01). The director is chosen from the staff of the
    technical services, in a three-year commission of service, renewable by deliberation of the conselho superior. -/
structure DirectorCommission where
  fromStaff : Bool
  start : Date

/-- Source: Lei 54/2011 [anexo] art. 26 n.º 3 (vigor 2015-01-01). Valid designation: drawn from the staff. -/
def DirectorCommission.valid (c : DirectorCommission) : Bool := c.fromStaff

/-- Source: Lei 54/2011 [anexo] art. 26 n.º 3 (vigor 2015-01-01). End of a three-year commission. -/
def DirectorCommission.endDate (c : DirectorCommission) : Date := addYears c.start 3

/-- Source: Lei 54/2011 [anexo] art. 26 n.º 3 (vigor 2015-01-01). Renewal requires a deliberation of the conselho
    superior; the text sets no limit on the number of renewals. -/
def directorRenewalAllowed (deliberation : Bool) (_renewalsSoFar : Nat) : Bool := deliberation

end Law.Acts.Lei_54_2011.P007
