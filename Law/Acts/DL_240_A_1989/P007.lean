import Law.Common

/-!
# DL 240-A/1989 (Estatutos da Fundação de Serralves), organs of the Foundation: arts. 10-31

## Articles formalized
* 10: majority of the board from the conselho de fundadores; board members are natural persons.
* 11, 12: three-year mandate; December rotation of the two most senior members (ties: the two oldest),
  absolute majority of the members, the two exceptions of n.º 2, the others continue three more years.
* 13: filling a vacancy (absolute majority of the remaining members), seniority credit (6-month cut-off),
  switch to art. 27 n.º 1 b) when five or more vacancies are unfilled.
* 14: election of president and vice-presidents (absolute majority, then most votes), three presidential
  mandates, 18-month cut-off for a replacement president.
* 18: monthly meetings, extraordinary convocation (president or three administrators), quorum of five,
  absolute majority of votes cast, casting vote of the president.
* 20: categories of the conselho de fundadores, five-year mandate of representatives of legal persons,
  simple-majority approval of a replacement representative, bar on cooptation (n.º 4).
* 21 a), 22: plan deadline (15 November), opinion deadline (15 December), annual meeting window 1-15 December,
  extraordinary convocation, quorum "metade e mais um", second meeting within fifteen days with any attendance.
* 23: fiscal council (three members, who designates whom), mandate of three complete civil years.
* 25: grounds for the State to seek dismissal of the board, and restriction to the culpable administrators.
* 26: composition of the new board after total dismissal and its mandate.
* 29: who is remunerated, attendance fees, triennial fixing by a three-member commission.
* 30, 31: inventory and balance by 30 April, publication by 31 July in two Porto dailies.

## Modelling choices and readings
* Art. 10 n.º 1 "a maioria dos membros" is read over the members in office (list length).
* Art. 12: seniority (`seniority`) orders the members; n.º 2 a) is read per member ("total ou parcialmente")
  on the number of consecutive mandates exercised (`consecutive`), with art. 13 n.º 2 credit already applied.
  A member exempted by n.º 2 a) is simply not replaced; the text does not pass the replacement to the next one.
* Art. 14 n.º 2: a tie in the second vote is not resolved by the text (`secondRound_tie_no_winner`).
* Art. 22 n.º 4 "metade e mais um": literal reading `2p ≥ N + 2` vs usual reading `p ≥ ⌊N/2⌋ + 1`; they differ
  exactly when N is odd (`quorum22_readings_differ_iff_odd`).
* Art. 23 n.º 2 "três anos civis completos": a partial first year is not counted (reading; art. 23 has no
  6-month rule like art. 26 n.º 2).
* Art. 25 e) is read on the twelve monthly ordinary meetings of one year (art. 18 n.º 1).
* Art. 26 n.º 1 a)-b) "um dos quais" is read as "at least one".
* The 1989 entry into force of the approving diploma (art. 29 n.º 3) is a parameter.

## Theorems worth reading
* `rotationVote_quorate`, `quorum_is_least_majority`: every art. 12/14 absolute-majority vote of the nine
  members also meets the art. 18 quorum, which is the smallest majority of nine.
* `cooptation_route_quorate`, `art27_route_not_quorate`: the art. 13 n.º 3 threshold (five vacancies) is exactly
  the point where the remaining members can no longer form the art. 18 quorum.
* `art26_meets_art10`, `art26_minimum_tight`: the art. 26 board always respects art. 10 n.º 1, with no slack.
* `rotation_le_two`, `rotation_requires_two_mandates`, `president_can_be_rotated_out`.
* `presidency_cliff`, `presidency_max_months`: the 18-month cut-off of art. 14 n.º 4 lets a president serve up to
  125 months; one month more elapsed before election adds 35 months of possible presidency.
* `accounts_deadline_chain`: 30 April (art. 30) < 31 July (art. 31) < 31 December (art. 25 f).
* `annualMeeting_meets_opinionDeadline`.

## Notes (not findings)
* Art. 22 n.º 1 refers to "nos n.os 5 e 6 do artigo 20.º"; art. 20 in the DB has only four numbers. The
  dangling reference adds nothing and removes no rule stated elsewhere.
* Art. 26 a) gives the State three administrators after a total dismissal, against the two of art. 9: a special
  regime, not a conflict.
* Art. 14 n.º 3 is a cap; art. 12 rotation still applies to the president if he is among the two most senior
  (`president_can_be_rotated_out`). Whether the president is exempt from rotation is not said.
* There is no sanction between the art. 30/31 deadlines and the art. 25 f) dismissal ground (31 December).
* Art. 20 n.º 2 covers only categories a) and b); how the members by nature (c), all legal persons, are
  represented is not said.

## Findings
None.

## Left out
Art. 21 b)-f) (competences, organisational), art. 23 n.º 3 and 29 n.º 4 (initial designation by the transitional
provisions), the details of art. 27 n.º 1 b) ("três ou seis vagas"), formal requirements (secret ballot, minutes).
Art. 34 is triaged (spent 1994 transitional rule).
-/

namespace Law.Acts.DL_240_A_1989.P007

open Law

/-! ## Board size and quorum (arts. 8, 18) -/

/-- Source: DL 240-A/1989 [anexo] art. 8 (vigor 1900-01-01). The board has nine members. -/
def boardSize : Nat := 9

/-- Source: DL 240-A/1989 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Quorum of five administrators. -/
def boardQuorum : Nat := 5

/-- Source: DL 240-A/1989 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Extraordinary meeting: convened by the
president on his own initiative or at the request of three administrators. -/
def extraordinaryConvened (presidentInitiative : Bool) (requesters : Nat) : Bool :=
  presidentInitiative || requesters ≥ 3

/-- Source: DL 240-A/1989 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Ordinary meetings: one per month. -/
def ordinaryMeetingsPerYear : Nat := 12

/-- Source: DL 240-A/1989 [anexo] art. 18 n.ºs 2-3 (vigor 1900-01-01). A board resolution passes when at least
five administrators are present and it has an absolute majority of the votes cast (`f` for, `a` against); on a tie
the president's vote decides (`presidentFor = some b` when the president voted `b`). -/
def boardResolution (present f a : Nat) (presidentFor : Option Bool) : Bool :=
  present ≥ boardQuorum && (2 * f > f + a || (f == a && presidentFor == some true))

/-- The quorum of five is the smallest majority of the nine members. -/
theorem quorum_is_least_majority : 2 * boardQuorum > boardSize ∧ 2 * (boardQuorum - 1) ≤ boardSize := by
  decide

/-- Casting vote matters only on ties. -/
theorem casting_vote_only_on_tie (p f a : Nat) (b : Option Bool) (h : f ≠ a) :
    boardResolution p f a b = boardResolution p f a none := by
  have hf : (f == a) = false := by simp [h]
  simp [boardResolution, hf]

/-! ## Art. 10: composition -/

/-- An administrator: member of the conselho de fundadores? natural person? -/
structure Administrator where
  founderMember : Bool
  naturalPerson : Bool
  deriving DecidableEq, Repr

/-- Source: DL 240-A/1989 [anexo] art. 10 n.ºs 1-2 (vigor 1900-01-01). A majority of the board members are members
of the conselho de fundadores, and all are natural persons. -/
def boardCompositionOK (b : List Administrator) : Bool :=
  2 * (b.filter (·.founderMember)).length > b.length && b.all (·.naturalPerson)

/-! ## Arts. 11-12: mandate and rotation -/

/-- Source: DL 240-A/1989 [anexo] art. 11 (vigor 2003-07-02). Mandate of three years; with art. 12 n.º 3 the
members not replaced continue for an additional three years: the next mandate ends `endYear + 3`. -/
def mandateYears : Nat := 3

/-- Source: DL 240-A/1989 [anexo] art. 12 n.º 3 (vigor 2003-07-02). End year of the following mandate for the
members who stay. -/
def nextMandateEnd (endYear : Nat) : Nat := endYear + mandateYears

/-- A board member for rotation purposes. -/
structure Member where
  id : Nat
  seniority : Nat     -- antiguidade, in counted mandates
  age : Nat
  consecutive : Nat   -- consecutive mandates exercised (same or different posts)
  deriving DecidableEq, Repr

/-- More senior, or equally senior and at least as old. -/
def outranks (a b : Member) : Bool :=
  a.seniority > b.seniority || (a.seniority == b.seniority && a.age ≥ b.age)

def insertRank (m : Member) : List Member → List Member
  | [] => [m]
  | x :: xs => if outranks m x then m :: x :: xs else x :: insertRank m xs

def rankMembers : List Member → List Member
  | [] => []
  | x :: xs => insertRank x (rankMembers xs)

/-- Source: DL 240-A/1989 [anexo] art. 12 n.º 1 (vigor 2003-07-02). The two members to be replaced: the two most
senior, or the two oldest if seniority coincides. -/
def rotationCandidates (b : List Member) : List Member := (rankMembers b).take 2

/-- Source: DL 240-A/1989 [anexo] art. 12 n.ºs 1-2 (vigor 2003-07-02). Members actually replaced: none if an early
election under art. 13 took place in the current mandate (n.º 2 b); otherwise the candidates, except those who
could not exercise two consecutive mandates (n.º 2 a). -/
def rotationReplaced (b : List Member) (earlyElection : Bool) : List Member :=
  if earlyElection then [] else (rotationCandidates b).filter (·.consecutive ≥ 2)

/-- Source: DL 240-A/1989 [anexo] art. 12 n.º 1 (vigor 2003-07-02). Designation in December of the last year of the
mandate, by absolute majority of the members (nine, art. 8); office from 1 January of the next year. -/
def rotationVoteOK (decisionDate : Date) (lastYear votesFor : Nat) : Bool :=
  decisionDate.y == lastYear && decisionDate.m == 12 && 2 * votesFor > boardSize

/-- Source: DL 240-A/1989 [anexo] art. 12 n.º 1 (vigor 2003-07-02). Start of office of the new administrators. -/
def rotationTakesOffice (lastYear : Nat) : Date := ⟨lastYear + 1, 1, 1⟩

theorem rotation_le_two (b : List Member) (e : Bool) : (rotationReplaced b e).length ≤ 2 := by
  unfold rotationReplaced rotationCandidates
  split
  · simp
  · exact Nat.le_trans (List.length_filter_le _ _) (by simp; omega)

theorem rotation_requires_two_mandates (b : List Member) (e : Bool) (m : Member)
    (h : m ∈ rotationReplaced b e) : m.consecutive ≥ 2 := by
  unfold rotationReplaced at h
  split at h
  · simp at h
  · simpa using (List.mem_filter.mp h).2

theorem no_rotation_after_early_election (b : List Member) : rotationReplaced b true = [] := rfl

/-- An absolute-majority vote of the nine members always meets the art. 18 quorum. -/
theorem rotationVote_quorate (d : Date) (y f : Nat) (h : rotationVoteOK d y f = true) :
    f ≥ boardQuorum := by
  simp [rotationVoteOK, boardSize] at h; show f ≥ 5; omega

/-- Note: a president (id 1) in his first presidential mandate but most senior as administrator is among those
replaced under art. 12; art. 14 n.º 3 does not exempt him. -/
theorem president_can_be_rotated_out :
    let pres : Member := ⟨1, 4, 60, 4⟩
    let others : List Member := (List.range 8).map (fun i => ⟨i + 2, 1, 50, 1⟩)
    pres ∈ rotationReplaced (pres :: others) false := by
  decide

/-! ## Art. 13: vacancies -/

/-- Source: DL 240-A/1989 [anexo] art. 13 n.º 1 (vigor 2003-07-02). A vacancy is filled by absolute majority of the
remaining members. -/
def vacancyFillPasses (vacancies votesFor : Nat) : Bool := 2 * votesFor > boardSize - vacancies

/-- Source: DL 240-A/1989 [anexo] art. 13 n.º 2 (vigor 2003-07-02). The current mandate counts for the new
administrator's seniority only if no more than six months of it have elapsed. -/
def coopteeCountsCurrent (monthsElapsed : Nat) : Bool := monthsElapsed ≤ 6

inductive FillRoute | cooptation | art27b
  deriving DecidableEq, Repr

/-- Source: DL 240-A/1989 [anexo] art. 13 n.º 3 (vigor 2003-07-02). Five or more unfilled vacancies are filled
under art. 27 n.º 1 b); fewer by cooptation (n.º 1).
Source: DL 240-A/1989 [anexo] art. 27 n.º 1 a)-b) (vigor 2003-07-02). Up to four, cooptation; above four, part
by the art. 26 n.º 1 constituencies. -/
def fillRoute (unfilled : Nat) : FillRoute := if unfilled ≥ 5 then .art27b else .cooptation

theorem cooptation_route_quorate (v : Nat) (h : fillRoute v = .cooptation) :
    boardSize - v ≥ boardQuorum := by
  unfold fillRoute at h; split at h <;> simp_all [boardSize, boardQuorum]; omega

theorem art27_route_not_quorate (v : Nat) (h : fillRoute v = .art27b) :
    boardSize - v < boardQuorum := by
  unfold fillRoute at h; split at h <;> simp_all [boardSize, boardQuorum]; omega

/-- Months a cooptee joining `e` months into a 36-month mandate serves before completing two counted
consecutive mandates (art. 12 n.º 2 a with art. 13 n.º 2). -/
def coopteeMonthsBeforeReplaceable (e : Nat) : Nat :=
  (36 - e) + (if coopteeCountsCurrent e then 36 else 72)

theorem cooptee_cliff : coopteeMonthsBeforeReplaceable 6 = 66 ∧ coopteeMonthsBeforeReplaceable 7 = 101 := by
  decide

/-! ## Art. 14: president and vice-presidents -/

/-- Source: DL 240-A/1989 [anexo] art. 14 n.ºs 1-2 (vigor 2021-12-15). First vote: absolute majority of the members;
second vote: the candidate with more votes than every other (`others`). -/
def officerElected (round : Nat) (votes : Nat) (others : List Nat) : Bool :=
  if round = 1 then 2 * votes > boardSize else others.all (· < votes)

theorem secondRound_tie_no_winner :
    officerElected 2 4 [4, 1] = false := by decide

/-- Source: DL 240-A/1989 [anexo] art. 14 n.º 3 (vigor 2021-12-15). The president may exercise three mandates as
president, whatever his time as vogal or vice-president. -/
def mayStandAsPresident (presidentialMandates : Nat) : Bool := presidentialMandates < 3

/-- Source: DL 240-A/1989 [anexo] art. 14 n.º 4 (vigor 2021-12-15). A president elected after early cessation:
the current mandate counts only if no more than 18 months of it have elapsed. -/
def replacementCountsCurrent (monthsElapsed : Nat) : Bool := monthsElapsed ≤ 18

/-- Maximum months as president for one elected `e` months into a 36-month mandate. -/
def presidencyMaxMonths (e : Nat) : Nat :=
  (36 - e) + (if replacementCountsCurrent e then 2 else 3) * 36

theorem presidency_cliff : presidencyMaxMonths 18 = 90 ∧ presidencyMaxMonths 19 = 125 := by decide

theorem presidency_max_months (e : Nat) : presidencyMaxMonths e ≤ 125 := by
  unfold presidencyMaxMonths replacementCountsCurrent
  split <;> simp_all <;> omega

/-! ## Art. 20: conselho de fundadores -/

inductive FounderCategory | founder | awarded | byNature
  deriving DecidableEq, Repr

/-- Source: DL 240-A/1989 [anexo] art. 20 n.º 1 b) (vigor 2001-05-27). The quality of founder is attributed by the
conselho de fundadores on a proposal of the board, by a reasoned absolute-majority decision. -/
def awardFounder (boardProposal reasoned : Bool) (base votesFor : Nat) : Bool :=
  boardProposal && reasoned && 2 * votesFor > base

/-- Source: DL 240-A/1989 [anexo] art. 20 n.º 2 (vigor 2001-05-27). A legal person of category a) or b) designates
a natural person for a renewable five-year mandate; returns the end date, or none for category c). -/
def representativeMandateEnd (c : FounderCategory) (start : Date) : Option Date :=
  match c with
  | .byNature => none
  | _ => some ⟨start.y + 5, start.m, start.d⟩

/-- Source: DL 240-A/1989 [anexo] art. 20 n.º 3 (vigor 2001-05-27). A new representative joins once approved by
simple majority. -/
def replacementRepresentativeApproved (votesFor votesAgainst : Nat) : Bool := votesFor > votesAgainst

/-- Source: DL 240-A/1989 [anexo] art. 20 n.º 4 (vigor 2001-05-27). Who may be co-opted as administrator: not the
members by nature, nor category b) members of less than five years. -/
def cooptable (c : FounderCategory) (yearsAsMember : Nat) : Bool :=
  match c with
  | .founder => true
  | .awarded => yearsAsMember ≥ 5
  | .byNature => false

/-! ## Arts. 21-22: plan, opinion, meetings -/

/-- Source: DL 240-A/1989 [anexo] art. 21 a) (vigor 1900-01-01). The board presents the plan for year `y+1` by
15 November of `y`; the founders' opinion is due by 15 December of `y`. -/
def planTimely (y : Nat) (submitted opinion : Date) : Bool :=
  decide (submitted ≤ ⟨y, 11, 15⟩) && decide (opinion ≤ ⟨y, 12, 15⟩)

/-- Source: DL 240-A/1989 [anexo] art. 22 n.º 1 (vigor 2001-05-27). The annual meeting falls between 1 and
15 December. -/
def annualMeetingWindow (y : Nat) (d : Date) : Prop := (⟨y, 12, 1⟩ : Date) ≤ d ∧ d ≤ ⟨y, 12, 15⟩

theorem annualMeeting_meets_opinionDeadline (y : Nat) (d : Date) (h : annualMeetingWindow y d) :
    d ≤ (⟨y, 12, 15⟩ : Date) := h.2

/-- The board's 15 November deadline precedes the meeting window by at least 16 days. -/
theorem plan_before_window (y : Nat) :
    (Date.toDays ⟨y, 11, 15⟩) + 16 = Date.toDays ⟨y, 12, 1⟩ := by
  simp [Date.toDays]

/-- Source: DL 240-A/1989 [anexo] art. 22 n.º 2 (vigor 2001-05-27). Extraordinary meeting: convened by the
president of the conselho de fundadores, on his initiative or at the request of the president of the board. -/
def foundersExtraordinary (ownInitiative boardPresidentRequest : Bool) : Bool :=
  ownInitiative || boardPresidentRequest

/-- Source: DL 240-A/1989 [anexo] art. 22 n.º 4 (vigor 2001-05-27). Quorum "metade e mais um", literal reading:
`p ≥ N/2 + 1` over the rationals. -/
def foundersQuorumLiteral (n p : Nat) : Bool := 2 * p ≥ n + 2

/-- Source: DL 240-A/1989 [anexo] art. 22 n.º 4 (vigor 2001-05-27). Usual reading: `⌊N/2⌋ + 1`. -/
def foundersQuorumFloor (n p : Nat) : Bool := p ≥ n / 2 + 1

theorem quorum22_readings_differ_iff_odd (n : Nat) :
    (∃ p, foundersQuorumLiteral n p ≠ foundersQuorumFloor n p) ↔ n % 2 = 1 := by
  constructor
  · rintro ⟨p, hp⟩
    simp [foundersQuorumLiteral, foundersQuorumFloor] at hp
    omega
  · intro h
    exact ⟨n / 2 + 1, by simp [foundersQuorumLiteral, foundersQuorumFloor]; omega⟩

/-- Source: DL 240-A/1989 [anexo] art. 22 n.ºs 4-5 (vigor 2001-05-27). A meeting can deliberate: first call with the
quorum (literal reading); the second meeting, held within fifteen days of the failed one, with any attendance. -/
def foundersCanDeliberate (n present : Nat) (secondCall : Bool) (failed held : Date) : Bool :=
  if secondCall then
    decide (failed.toDays < held.toDays) && decide (held.toDays ≤ failed.toDays + 15)
  else foundersQuorumLiteral n present

/-! ## Art. 23: fiscal council -/

inductive FiscalSeat | electedFounder | auditFirm | financeMinisterChair
  deriving DecidableEq, Repr

/-- Source: DL 240-A/1989 [anexo] art. 23 n.º 1 (vigor 1900-01-01). Who designates each of the three seats
(true = conselho de fundadores, false = Ministro das Finanças, who designates the chair). -/
def designatedByFounders : FiscalSeat → Bool
  | .electedFounder => true
  | .auditFirm => true
  | .financeMinisterChair => false

/-- Source: DL 240-A/1989 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Mandate of three complete civil years: last year
of the mandate (a partial first year is not counted). -/
def fiscalMandateLastYear (designation : Date) : Nat :=
  if designation.m = 1 ∧ designation.d = 1 then designation.y + 2 else designation.y + 3

/-! ## Art. 25: dismissal of the board -/

/-- Three consecutive missed meetings in a run of months (true = ordinary meeting held). -/
def threeConsecutiveMissed : List Bool → Bool
  | false :: false :: false :: _ => true
  | _ :: rest => threeConsecutiveMissed rest
  | [] => false

structure DismissalFacts where
  manifestDisrespect : Bool        -- a)
  harmfulActs : Bool               -- b) dolo/culpa, grave dano
  suspensionMonths : Nat           -- c)
  suspensionJustified : Bool
  vacancyUnfilledMonths : Nat      -- d)
  meetingsHeld : List Bool         -- e) the twelve months of one year
  accountsYear : Nat               -- f)
  accountsPresented : Option Date

/-- Source: DL 240-A/1989 [anexo] art. 25 n.º 1 (vigor 1900-01-01). The State may ask the Tribunal Cível da Comarca
do Porto to dismiss the board when one of grounds a)-f) is imputable to it. -/
def dismissalGround (x : DismissalFacts) : Bool :=
  x.manifestDisrespect || x.harmfulActs
  || (x.suspensionMonths > 6 && !x.suspensionJustified)
  || x.vacancyUnfilledMonths ≥ 12
  || threeConsecutiveMissed x.meetingsHeld || (x.meetingsHeld.filter (! ·)).length ≥ 5
  || (match x.accountsPresented with
      | none => true
      | some d => decide ((⟨x.accountsYear + 1, 12, 31⟩ : Date) < d))

/-- Source: DL 240-A/1989 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Scope of the dismissal: the whole board, or only
the administrators to whom the grounds are imputable. -/
def dismissalScope (board culpable : List Nat) (onlySome : Bool) : List Nat :=
  if onlySome then culpable else board

/-- Four missed meetings with no three in a row do not trigger ground e). -/
theorem four_misses_no_ground_e :
    threeConsecutiveMissed [false, false, true, false, false, true, true, true, true, true, true, true] = false ∧
    ([false, false, true, false, false, true, true, true, true, true, true, true].filter (! ·)).length = 4 := by
  decide

/-! ## Art. 26: board after total dismissal -/

/-- Source: DL 240-A/1989 [anexo] art. 26 n.º 1 (vigor 2003-07-02). Three State designees (at least `s ≥ 1` in the
conselho de fundadores), three elected by the private founders (at least `p ≥ 1` in it), three elected by the
conselho de fundadores from its members. Returns the number of founder members, or none if invalid. -/
def art26FounderMembers (s p : Nat) : Option Nat :=
  if 1 ≤ s ∧ s ≤ 3 ∧ 1 ≤ p ∧ p ≤ 3 then some (s + p + 3) else none

/-- Source: DL 240-A/1989 [anexo] art. 26 n.º 2 (vigor 2003-07-02). Last year of the new board's mandate (three
complete civil years; the designation year counts only if no more than six months of it elapsed). -/
def art26MandateLastYear (designationYear monthsElapsed : Nat) : Nat :=
  if monthsElapsed > 6 then designationYear + 3 else designationYear + 2

theorem art26_meets_art10 (s p k : Nat) (h : art26FounderMembers s p = some k) : 2 * k > boardSize := by
  unfold art26FounderMembers at h; split at h <;> simp_all [boardSize]; omega

theorem art26_minimum_tight : art26FounderMembers 1 1 = some boardQuorum := by decide

/-! ## Art. 29: remuneration -/

inductive BoardRole | delegate | executiveCommittee | ordinary
  deriving DecidableEq, Repr

/-- Source: DL 240-A/1989 [anexo] art. 29 n.ºs 1-2 (vigor 1900-01-01). The administrador-delegado and executive
committee members are remunerated; any member may get an attendance fee for each meeting attended. -/
def remunerated (r : BoardRole) : Bool := r != .ordinary

def attendanceFeeAllowed (attended : Bool) : Bool := attended

/-- Source: DL 240-A/1989 [anexo] art. 29 n.º 3 (vigor 1900-01-01). Amounts fixed every three years, from the entry
into force of the approving diploma, by a commission of three members of the conselho de fundadores. -/
def remunerationFixingYear (entryYear : Nat) (k : Nat) : Nat := entryYear + 3 * k

def remunerationCommissionSize : Nat := 3

/-! ## Arts. 30-31: accounts -/

/-- Source: DL 240-A/1989 [anexo] art. 30 (vigor 1900-01-01). Inventory and balance for year `y` by 30 April of
`y + 1`. -/
def inventoryDeadline (y : Nat) : Date := ⟨y + 1, 4, 30⟩

/-- Source: DL 240-A/1989 [anexo] art. 31 (vigor 1900-01-01). Accounts and fiscal council opinion published by
31 July of `y + 1` in two Porto dailies. -/
def publicationOK (y : Nat) (d : Date) (newspapers : Nat) : Bool :=
  decide (d ≤ (⟨y + 1, 7, 31⟩ : Date)) && newspapers ≥ 2

theorem accounts_deadline_chain (y : Nat) :
    inventoryDeadline y < ⟨y + 1, 7, 31⟩ ∧ (⟨y + 1, 7, 31⟩ : Date) < ⟨y + 1, 12, 31⟩ := by
  refine ⟨?_, ?_⟩ <;> show Date.key _ < Date.key _ <;> simp [inventoryDeadline, Date.key] <;> omega

end Law.Acts.DL_240_A_1989.P007
