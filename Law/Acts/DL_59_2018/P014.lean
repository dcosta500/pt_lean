import Law.Common

/-!
# DL 59/2018 — Código das Associações Mutualistas (anexo), batch 014

## Articles formalized ([anexo])
106 (quorum: majority of members; duty to fill a majority of vacancies), 107 (simple majority of present members,
casting vote of the chair; nullity of conflicted votes), 109 (limits on associate-workers in the organs: no majority,
≤ 10 % of the assembleia de representantes, never chair of the fiscal organ), 113 (accessory sanctions for breach
of art. 112: revocation of mandate, five-year suspension of electoral capacity), 115 (exoneration of liability;
discharge by approval of the accounts, only if the documents were open for 15 days or a longer statutory period),
119 (grounds and standing for judicial extinction; ground d) computed), 120 (extinction 30 days after the notice
announcing that all associates died or disappeared), 127 (one-month deadline to send the accounts; budgets need
tutela approval only for establishments under cooperation agreements), 134 (provisional management committee:
one-year mandate, extendable to three, must call the general meeting before the end), 137 (supervision procedure:
proposal ≥ 90 days before the second subsequent exercise, decision within 60 days, ASF opinion within 15 days,
regime applies from the decision), 142 (integration or transformation of entities into mutual associations).

Outside the batch, defined locally: art. 136 (supervision thresholds, needed for art. 137 n.º 1 "reúna os requisitos
previstos no artigo anterior"); art. 112 n.º 6 (who may not vote), only to compare it with art. 107 n.º 2.

## Modelling choices and readings
* Art. 106 n.º 1 "maioria dos seus membros": strictly more than half of the statutory seats of the organ.
  With that reading, `majority_vacancy_blocks_quorum` shows why n.º 2 is needed: once a majority of seats is
  vacant the organ can never deliberate.
* Art. 107 n.º 1 "maioria dos votos dos membros presentes": main reading = more than half of the members present
  (abstentions count against); alternative = more votes for than against. The casting vote of the chair breaks
  an exact tie in each reading. `vote_readings_differ` gives a case where they part.
  Votes nullified under n.º 2 are passed in already excluded from `votesFor` / `votesAgainst`.
* Art. 109 n.º 1 "não podem estar em maioria": workers ≤ half of the organ (an exact half is allowed).
  n.º 2 "não podem constituir mais de 10 %": 10·workers ≤ members.
* Art. 113 and art. 134: "anos" counted as calendar anniversaries (`addYears`, 29 February not normalised).
* Art. 119 n.º 1 d) "durante o período de um ano": the shortfall must have held continuously from a start date
  until at least its first anniversary (start date and continuity are inputs).
* Art. 120: if the two newspapers publish on different days, the period runs from the later publication
  (the notice is only "publicado nos dois jornais" then). The association is extinct once the 30 days after
  publication have run with no communication in them.
* Art. 127 n.º 2 "no prazo máximo de um mês": month added with end-of-month clamping (modelling choice).
* Art. 137: exercises taken as calendar years (the text does not define "exercício"); dates handled as day
  numbers (`Date.toDays`) so the deadline chain is checked with `omega`.
* Art. 142 n.º 1 "requerido pela maioria dos beneficiários, no pleno gozo dos seus direitos": main reading =
  majority of the beneficiaries in full enjoyment of their rights; alternative = majority of all beneficiaries,
  the requesters being in full enjoyment. `beneficiary_readings_differ` shows where they part.
* Judgment calls (fim esgotado, irregularidades graves, sustentabilidade, dolo, salvaguarda dos princípios) are
  `Bool` inputs.

## Notes (not findings)
* Art. 107 n.º 2 (vote is null) and art. 112 n.º 6-7 (may not vote; deliberation null) overlap with different
  circles of relatives: art. 107 n.º 2 also reaches collateral relatives in the 2nd degree (siblings) and affins
  in the direct line, art. 112 n.º 6 also reaches conflicts with institutions represented
  (`siblings_only_in_107`). Read together they are cumulative, not contradictory.
  The wording of art. 107 n.º 2 ("no qual seja interessado, bem como seu cônjuge …") is garbled but its sense is clear.
* Art. 109 n.º 1 calls n.º 2-3 "exceção", but both tighten the rule (`rep_assembly_limit_stricter`); a drafting
  oddity, not a loophole.
* Art. 137: a proposal on time and a decision within 60 days always land before the second subsequent exercise
  starts (`decision_before_exercise`), so the regime always applies from a date inside the term of the proposal.
  The 15-day ASF opinion (n.º 3) must be ready before the proposal it accompanies; no deadline is set for the
  request itself.

## Findings
None.

## Left out
Art. 127 n.º 1 (content of the documents to send, information duties), art. 119 n.º 1 a)-c), e) beyond Bool inputs,
art. 115 n.º 1 (general civil and criminal liability), civil/criminal liability in art. 113.
-/

namespace Law.Acts.DL_59_2018.P014

open Law

/-! ## Calendar helpers -/

/-- Same day `k` years later (29 February not normalised). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 106 — quorum and vacancies -/

/-- Source: DL 59/2018 [anexo] art. 106 n.º 1 (vigor 1900-01-01). The conselho de administração, conselho fiscal
and assembleia de representantes may deliberate only with a majority of their members present. -/
def hasQuorum (seats present : Nat) : Bool := 2 * present > seats

/-- Source: DL 59/2018 [anexo] art. 106 n.º 2 (vigor 1900-01-01). A majority of vacant seats obliges filling the
vacancies under the statutes. -/
def mustFillVacancies (seats vacant : Nat) : Bool := 2 * vacant > seats

/-- With a majority of seats vacant, no attendance by the remaining members reaches the quorum. -/
theorem majority_vacancy_blocks_quorum (seats vacant present : Nat)
    (hv : mustFillVacancies seats vacant = true) (hp : present + vacant ≤ seats) :
    hasQuorum seats present = false := by
  simp [mustFillVacancies, hasQuorum] at *
  omega

/-! ## Art. 107 — deliberations -/

/-- A ballot in an organ. Null votes (art. 107 n.º 2) are already excluded from `votesFor` / `votesAgainst`. -/
structure Ballot where
  present : Nat
  votesFor : Nat
  votesAgainst : Nat
  hasChair : Bool
  chairVotesFor : Bool
  deriving Repr

/-- Source: DL 59/2018 [anexo] art. 107 n.º 1 (vigor 1900-01-01). Main reading: more than half of the members
present; on an exact tie the chair, if any, has the casting vote. -/
def passes (b : Ballot) : Bool :=
  2 * b.votesFor > b.present || (2 * b.votesFor == b.present && b.hasChair && b.chairVotesFor)

/-- Source: DL 59/2018 [anexo] art. 107 n.º 1 (vigor 1900-01-01). Alternative reading: more votes for than
against; on a tie the chair, if any, has the casting vote. -/
def passesForOverAgainst (b : Ballot) : Bool :=
  b.votesFor > b.votesAgainst || (b.votesFor == b.votesAgainst && b.hasChair && b.chairVotesFor)

/-- With abstentions the two readings part: 2 for, 1 against, 2 abstaining. -/
theorem vote_readings_differ :
    passes ⟨5, 2, 1, true, true⟩ = false ∧ passesForOverAgainst ⟨5, 2, 1, true, true⟩ = true := by decide

/-- Smallest support that carries a vote under the main reading, with a quorum of a 9-seat organ: 3 votes
(5 present, 3 for) — a third of the seats. -/
theorem minority_of_seats_can_decide :
    hasQuorum 9 5 = true ∧ passes ⟨5, 3, 2, false, false⟩ = true := by decide

/-- Relationship of a member to the interested person. -/
inductive Relation
  | self | spouse | defactoPartner | ascendant | descendant | legalEquivalent
  | directLineAffine | collateral2nd | other
  deriving DecidableEq, Repr

/-- Source: DL 59/2018 [anexo] art. 107 n.º 2 (vigor 1900-01-01). The vote is null on a matter that directly
concerns the member or in which the member, spouse, de facto partner, ascendants, descendants, relatives or
affins in the direct line or in the 2nd degree of the collateral line are interested. -/
def voteNull107 (r : Relation) : Bool :=
  match r with
  | .self | .spouse | .defactoPartner | .ascendant | .descendant | .directLineAffine | .collateral2nd => true
  | .legalEquivalent | .other => false

/-- Source: DL 59/2018 [anexo] art. 112 n.º 6 (vigor 1900-01-01). Holders may not vote on matters concerning them
or in which spouse, de facto partner, ascendants, descendants or legally equivalent persons are interested, or that
conflict with institutions they represent. -/
def barred112 (r : Relation) (institutionConflict : Bool) : Bool :=
  institutionConflict ||
  match r with
  | .self | .spouse | .defactoPartner | .ascendant | .descendant | .legalEquivalent => true
  | _ => false

/-- The two circles differ: a sibling's interest only under art. 107 n.º 2, an institutional conflict only under
art. 112 n.º 6. -/
theorem siblings_only_in_107 :
    voteNull107 .collateral2nd = true ∧ barred112 .collateral2nd false = false ∧
    voteNull107 .other = false ∧ barred112 .other true = true := by decide

/-! ## Art. 109 — associate-workers in the organs -/

/-- Kind of organ, for art. 109. -/
inductive Organ | assembleiaRepresentantes | fiscal | other
  deriving DecidableEq, Repr

/-- Source: DL 59/2018 [anexo] art. 109 n.º 1-3 (vigor 1900-01-01). Associate-workers (of the association, of
caixas económicas it holds, of group entities, or service providers) may not be a majority of an organ; in the
assembleia de representantes they may not exceed 10 % of the members; they may not chair the fiscal organ. -/
def workersCompliant (o : Organ) (members workers : Nat) (chairIsWorker : Bool) : Bool :=
  2 * workers ≤ members &&
  (o != .assembleiaRepresentantes || 10 * workers ≤ members) &&
  (o != .fiscal || !chairIsWorker)

/-- The 10 % rule of n.º 2 always implies the no-majority rule of n.º 1: the "exceção" only tightens. -/
theorem rep_assembly_limit_stricter (m w : Nat) (h : 10 * w ≤ m) : 2 * w ≤ m := by omega

/-- In an assembleia de representantes of fewer than 10 members no associate-worker may sit. -/
theorem small_assembly_no_workers (m w : Nat) (hm : m < 10)
    (h : workersCompliant .assembleiaRepresentantes m w false = true) : w = 0 := by
  simp [workersCompliant] at h
  omega

/-! ## Art. 113 — accessory sanctions -/

/-- Role of a person in a breach of art. 112. -/
structure Offender where
  contractingHolder : Bool
  deliberatedInConflict : Bool
  infringer : Bool
  deriving Repr

/-- Source: DL 59/2018 [anexo] art. 113 (vigor 1900-01-01). Breach of art. 112 entails revocation of the mandate
of the contracting holder and of those who deliberated in conflict of interests. -/
def mandateRevoked (o : Offender) : Bool := o.contractingHolder || o.deliberatedInConflict

/-- Source: DL 59/2018 [anexo] art. 113 (vigor 1900-01-01). Infringers lose active and passive electoral capacity
for five years from the sanction. -/
def electoralCapacitySuspended (o : Offender) (sanction today : Date) : Bool :=
  o.infringer && decide (sanction ≤ today) && decide (today < addYears sanction 5)

/-! ## Art. 115 — liability of the holders of the organs -/

/-- How a holder relates to a deliberation. -/
inductive Participation
  | absentThenDisapprovedInMinutes  -- n.º 2 a)
  | absentNoDisapproval
  | votedAgainstRecorded            -- n.º 2 b)
  | votedAgainstNotRecorded
  | votedFor
  deriving DecidableEq, Repr

/-- Source: DL 59/2018 [anexo] art. 115 n.º 2 (vigor 1900-01-01). Exoneration (besides general-law grounds):
absent and disapproving with a statement in the minutes at the next session attended, or having voted against with
the vote recorded in the minutes. -/
def exonerated (p : Participation) (generalLawGround : Bool) : Bool :=
  generalLawGround || p == .absentThenDisapprovedInMinutes || p == .votedAgainstRecorded

/-- Source: DL 59/2018 [anexo] art. 115 n.º 3-4 (vigor 1900-01-01). Approval of the report and accounts by the
general meeting discharges liability towards the association, unless wilful omissions or false statements are
proved; it is effective only if the documents were open to associates during the 15 days before the meeting (or
the longer period set by the statutes). -/
def dischargedTowardsAssociation (accountsApproved fraudProved : Bool) (daysOpen : Nat)
    (statutoryDays : Option Nat) : Bool :=
  let required := match statutoryDays with
    | some s => max 15 s
    | none => 15
  accountsApproved && !fraudProved && decide (daysOpen ≥ required)

/-- Statutes can only lengthen the 15-day consultation period: a shorter statutory period does not help. -/
theorem statutes_cannot_shorten (s : Nat) (approved : Bool) :
    dischargedTowardsAssociation approved false 14 (some s) = false := by
  cases approved <;> simp [dischargedTowardsAssociation] <;> omega

/-! ## Art. 119 — judicial extinction -/

/-- Inputs for art. 119 n.º 1. -/
structure ExtinctionFacts where
  purposeExhaustedOrImpossible : Bool  -- a)
  realPurposeDiffers : Bool            -- b)
  illicitMeans : Bool                  -- c)
  associates : Nat                     -- d) number of associates during the shortfall
  organSeats : Nat                     -- d) members provided for the organs
  shortfallSince : Date                -- d) start of the continuous shortfall
  graveIrregularities : Bool           -- e)
  deriving Repr

/-- Source: DL 59/2018 [anexo] art. 119 n.º 1 d) (vigor 1900-01-01). Fewer associates than twice the members
provided for the organs, for a period of one year. -/
def groundD (f : ExtinctionFacts) (today : Date) : Bool :=
  decide (f.associates < 2 * f.organSeats) && decide (addYears f.shortfallSince 1 ≤ today)

/-- Source: DL 59/2018 [anexo] art. 119 n.º 1 (vigor 1900-01-01). Grounds for judicial extinction. -/
def judicialExtinctionGround (f : ExtinctionFacts) (today : Date) : Bool :=
  f.purposeExhaustedOrImpossible || f.realPurposeDiffers || f.illicitMeans || groundD f today ||
  f.graveIrregularities

/-- Who asks for the declaration. -/
inductive Petitioner | ministerioPublico | interested | other
  deriving DecidableEq, Repr

/-- Source: DL 59/2018 [anexo] art. 119 n.º 2 (vigor 1900-01-01). Standing: the Ministério Público or any
interested person. -/
def hasStanding (p : Petitioner) : Bool := p != .other

/-! ## Art. 120 — extinction after death or disappearance of all associates -/

/-- Source: DL 59/2018 [anexo] art. 120 (vigor 1900-01-01). After the notice in the two newspapers of widest
circulation, the association is extinct if no obstructing fact is communicated in the following 30 days.
`communicated` = a communication was made within the 30 days. -/
def extinctByNotice (pub1 pub2 : Date) (communicated : Bool) (today : Date) : Bool :=
  let pub := max pub1.toDays pub2.toDays
  !communicated && decide (today.toDays > pub + 30)

/-- Before the 30 days have run, the association is never extinct. -/
theorem not_extinct_within_period (p1 p2 t : Date) (c : Bool)
    (h : t.toDays ≤ max p1.toDays p2.toDays + 30) : extinctByNotice p1 p2 c t = false := by
  simp [extinctByNotice]
  omega

/-! ## Art. 127 — duties towards the social security services -/

/-- Source: DL 59/2018 [anexo] art. 127 n.º 2 (vigor 1900-01-01). The documents of n.º 1 a) must be sent at the
latest one month after their approval by the organs. -/
def accountsSentInTime (approval sent : Date) : Bool := decide (sent ≤ addMonths approval 1)

/-- Source: DL 59/2018 [anexo] art. 127 n.º 3 (vigor 1900-01-01). Budgets and accounts need tutela approval only
for establishments and services under cooperation agreements with official bodies. -/
def needsTutelaApproval (underCooperationAgreement : Bool) : Bool := underCooperationAgreement

example : addMonths ⟨2025, 1, 31⟩ 1 = ⟨2025, 2, 28⟩ := by decide

/-! ## Art. 134 — provisional management committee -/

/-- Source: DL 59/2018 [anexo] art. 134 n.º 2 (vigor 1900-01-01). The mandate lasts one year, extendable up to
three years in total. `years` = total length after extensions. -/
def mandateLengthValid (years : Nat) : Bool := 1 ≤ years && years ≤ 3

/-- Source: DL 59/2018 [anexo] art. 134 n.º 2-3 (vigor 1900-01-01). End of the mandate (`years` after the start)
and the duty to call the general meeting to elect a new conselho de administração before that end. -/
def meetingCalledInTime (start : Date) (years : Nat) (convocation : Date) : Bool :=
  mandateLengthValid years && decide (convocation < addYears start years)

/-! ## Art. 136-137 — prudential supervision -/

/-- Source: DL 59/2018 [anexo] art. 136 (vigor 1900-01-01). Subject to supervision when annual gross quotas of
capitalised social-security benefit schemes exceed 5 million euros and the gross funds exceed 25 million euros. -/
def underSupervisionScope (annualQuotas funds : Cents) : Bool :=
  decide (annualQuotas > 500000000) && decide (funds > 2500000000)

/-- First day of the second exercise after the exercise `y` of the balances (exercises = calendar years). -/
def secondNextExerciseStart (y : Nat) : Date := ⟨y + 2, 1, 1⟩

/-- Source: DL 59/2018 [anexo] art. 137 n.º 1 (vigor 1900-01-01). The proposal (with the ASF opinion) must be
submitted up to 90 days before the start of the second exercise after the one the balances refer to. -/
def proposalInTime (balanceYear : Nat) (proposal : Date) : Bool :=
  decide (proposal.toDays + 90 ≤ (secondNextExerciseStart balanceYear).toDays)

/-- Source: DL 59/2018 [anexo] art. 137 n.º 2 (vigor 1900-01-01). The joint decision is due within 60 days of
the delivery of the proposal. -/
def decisionInTime (proposal decision : Date) : Bool :=
  decide (proposal.toDays ≤ decision.toDays) && decide (decision.toDays ≤ proposal.toDays + 60)

/-- Source: DL 59/2018 [anexo] art. 137 n.º 3 (vigor 1900-01-01). The ASF opinion is due within 15 days of the
request. -/
def opinionInTime (request opinion : Date) : Bool :=
  decide (request.toDays ≤ opinion.toDays) && decide (opinion.toDays ≤ request.toDays + 15)

/-- Source: DL 59/2018 [anexo] art. 137 n.º 4 (vigor 1900-01-01). The supervision regime applies from the date of
the decision (only for associations within art. 136). -/
def supervisionApplies (annualQuotas funds : Cents) (decision : Option Date) (today : Date) : Bool :=
  underSupervisionScope annualQuotas funds &&
  match decision with
  | some d => decide (d ≤ today)
  | none => false

/-- A timely proposal followed by a timely decision always precedes the start of the second subsequent exercise
(the 60-day decision window fits inside the 90-day margin). -/
theorem decision_before_exercise (y : Nat) (p d : Date)
    (hp : proposalInTime y p = true) (hd : decisionInTime p d = true) :
    d.toDays + 30 ≤ (secondNextExerciseStart y).toDays := by
  simp [proposalInTime, decisionInTime] at *
  omega

/-! ## Art. 142 — integration or transformation into a mutual association -/

/-- Inputs for art. 142. -/
structure IntegrationRequest where
  beneficiaries : Nat            -- all beneficiaries of the entity, fund or institution
  inFullRights : Nat             -- beneficiaries in full enjoyment of their rights
  requestersInFullRights : Nat   -- requesting beneficiaries, all in full enjoyment of their rights
  pursuesArt2Purposes : Bool     -- pursues some purposes of art. 2 n.º 1
  sustainable : Bool             -- sustainability and financial balance assured
  intoExisting : Bool            -- integration into an existing association
  existingAgrees : Bool
  deriving Repr

/-- Source: DL 59/2018 [anexo] art. 142 n.º 1-2 (vigor 1900-01-01). The minister may authorise integration or
transformation if requested by the majority of beneficiaries in full enjoyment of their rights (main reading),
sustainability is assured, and, for integration into an existing association, that association agrees. -/
def mayAuthorise (r : IntegrationRequest) : Bool :=
  r.pursuesArt2Purposes && decide (2 * r.requestersInFullRights > r.inFullRights) && r.sustainable &&
  (!r.intoExisting || r.existingAgrees)

/-- Source: DL 59/2018 [anexo] art. 142 n.º 1-2 (vigor 1900-01-01). Alternative reading: majority of all
beneficiaries. -/
def mayAuthoriseAllBeneficiaries (r : IntegrationRequest) : Bool :=
  r.pursuesArt2Purposes && decide (2 * r.requestersInFullRights > r.beneficiaries) && r.sustainable &&
  (!r.intoExisting || r.existingAgrees)

/-- Source: DL 59/2018 [anexo] art. 142 n.º 3 (vigor 1900-01-01). Beneficiaries may be dispensed from some
admission requirements if the fundamental principles are safeguarded (judgment input). -/
def admissionDispensePossible (principlesSafeguarded : Bool) : Bool := principlesSafeguarded

/-- The readings part when many beneficiaries are not in full rights: 100 beneficiaries, 60 in full rights,
35 requesting. -/
theorem beneficiary_readings_differ :
    mayAuthorise ⟨100, 60, 35, true, true, false, false⟩ = true ∧
    mayAuthoriseAllBeneficiaries ⟨100, 60, 35, true, true, false, false⟩ = false := by decide

/-- The all-beneficiaries reading is the stricter one whenever `inFullRights ≤ beneficiaries`. -/
theorem all_beneficiaries_stricter (r : IntegrationRequest) (h : r.inFullRights ≤ r.beneficiaries)
    (ha : mayAuthoriseAllBeneficiaries r = true) : mayAuthorise r = true := by
  simp [mayAuthoriseAllBeneficiaries, mayAuthorise] at *
  refine ⟨⟨⟨ha.1.1.1, by omega⟩, ha.1.2⟩, ha.2⟩

end Law.Acts.DL_59_2018.P014
