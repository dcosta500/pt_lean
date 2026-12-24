import Law.Common
import Law.Prazos.Auxiliares
import Law.Majorias.Votes

/-!
# Lei 119/2015 (Código Cooperativo), batch 013: members, discipline, organs, general assembly, capital

## Articles formalized (all in [corpo])
Art. 19 (admission), 20 (investor members), 24 (resignation), 25 (disciplinary regime), 26 (exclusion),
29 (election and mandates), 32 (functioning of organs), 34 (ordinary and extraordinary GA sessions),
36 (GA convocation), 37 (GA quorum), 40 (voting), 41 (plural vote), 48 (board meetings), 54 and 55 (fiscal council
meetings and quorum), 62 (executive board composition), 67 (consent of the general and supervisory council),
68 (its meetings), 78 (liability action), 81 (share capital), 84 (paying up capital), 86 (transfer of capital
titles), 88 (interest on capital titles), 89 (reimbursement).
Out-of-batch facts defined locally with their own `Source:` line: art. 11 (minimum number of members), art. 38
(list of GA matters, used by art. 34, 40, 41).

## Modelling choices and readings
* Periods in "dias" are calendar days counted with `Law.Date.toDays` (`daysBetween`); "no prazo máximo de N dias"
  is: elapsed ≤ N. Periods in months/years use `addMonths` (same day, clamped to the month's last day).
* Art. 78 n.º 1: the end of the period to sue passes from a Sunday, a holiday or the judicial
  holidays (Código Civil, arts. 279 e) and 296). The other periods of the module are nominal. The
  other reading: the application may be filed during the judicial holidays, so they are not equated
  to Sundays.
* Facts left to judgment (requirements met, gravity and culpability of a violation, "diligências essenciais") are
  `Bool` inputs. Statutory choices the Code allows are `Option` parameters (`none` = statutes silent).
* Art. 20 n.º 1: "30 % das entradas realizadas na cooperativa" is read with the base including the investors'
  own entries (the whole cooperative); the other reading (base = cooperators' entries) is compared in
  `art20_readings_differ`. Note the different base of art. 41 n.º 7 (votes of the cooperators only).
* Art. 24: the fiscal-year end is an input; notice is on time iff written at least 30 days before it.
  N.º 2 is applied only in the default regime (statutes silent).
* Art. 25 n.º 7: "limite um ano" is read as end ≤ start + 12 months.
* Art. 26 n.º 2: for arrears the registered prior notice replaces the written process; n.º 3 (7 days) and n.º 4
  (one year from knowledge) still apply.
* Art. 29 n.º 4/5: the president's prior consecutive mandates are a list flagged by whether each one began after the
  Code (mandates already exercised or in course at its entry into force do not count).
* Art. 32: "titulares efetivos" (n.º 3) is read as the organ's effective seats; under that reading an organ with
  exactly half its seats filled may function (n.º 2) but can never reach the quorum (`art32_half_filled_never_quorate`).
  This is a note, not a finding: it only bites in the one-month window to fill the vacancies.
* Art. 32 n.º 1 (casting vote) is applied to the simple-majority decisions of n.º 3 and art. 55 n.º 2.
* Art. 36 n.º 3: for fewer than 100 members, sending to all *replaces* publication (publication alone does not
  suffice). Art. 36 n.º 6 with n.º 1: the schedule is feasible but tight (`art36_latest_convocation_forces_day30`).
* Art. 40: only the qualified-majority rule is encoded (2/3 of votes cast, reusing
  `Law.Majorias.Votes.twoThirdsPresent` with votes cast as base); the ordinary GA majority is not stated in this batch.
* Art. 41: the caps of n.º 3 and n.º 6/7 are applied to investors too (n.º 3 names "membro investidor").
* Art. 84 n.º 3: the deferred payment becomes exigible on the 5th anniversary of the reference date (constitution or
  capital-increase deliberation), or earlier on the statutory due date / fact.
* Art. 86 n.º 2: silence or a late answer for more than 60 days makes the transfer valid if the transferee
  qualifies.
* Art. 89: the statutory period is given in months; the percentage of n.º 3 is a `Rate` (milli-percent).

## Notes (not findings)
* Art. 34 n.º 3 requires at least three requesters; art. 11 n.º 1 allows higher-grade cooperatives with two members,
  where that route is unreachable unless the statutes provide otherwise (which n.º 3 itself allows):
  `art34_two_member_cooperative_cannot_requisition`.
* Art. 29 n.º 8 with art. 62: an investor can only sit on an organ with at least 4 effective seats; on an executive
  board (odd size) only with at least 5 (`art62_investor_needs_five_seats`).
* Art. 41 n.º 6 can be stricter than n.º 3: in a 20-member cooperative with one vote each an investor has at most 2
  votes (`art41_ten_percent_binds`).
* Art. 40 n.º 3: dissolution approved by a huge majority still fails if the art. 11 minimum is willing to continue
  (`art40_dissolution_blocked`).
* Art. 89 n.º 2: the reimbursement can be negative when imputed losses exceed the rest; the text does not say whether
  the member owes the difference (`art89_can_be_negative`).
* Art. 40 n.º 1 (one vote "qualquer que seja a sua participação no capital") and art. 41 (plural vote by activity)
  are read as rule and special exception.

## Findings
None.

## Left out
Art. 32 n.º 5/6 (minutes, appeal to courts) only as Bool facts; art. 67 n.º 1 (no management powers) beyond the
consent gate; art. 86 n.º 3/4 formalities are checked as Bool facts.
-/

namespace Law.Acts.Lei_119_2015.P013

open Law
open Law.Prazos (ateFimEmJuizo)

/-! ## Helpers -/

/-- Calendar days from `a` to `b` (negative if `b` is before `a`). -/
def daysBetween (a b : Date) : Int := (b.toDays : Int) - (a.toDays : Int)

/-- Add `k` months; the day is clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Quorum "presença de mais de metade" of `e` effective members, as a Bool. -/
def moreThanHalf (e p : Nat) : Bool := decide (2 * p > e)

theorem moreThanHalf_iff_quorumReg (e p : Nat) :
    moreThanHalf e p = true ↔ Law.Majorias.Votes.quorumReg e p := by
  simp [moreThanHalf, Law.Majorias.Votes.quorumReg]

/-! ## Out-of-batch facts -/

/-- Source: Lei 119/2015 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Minimum number of members: three in
first-grade, two in higher-grade cooperatives; n.º 2: complementary legislation may require more. -/
def minMembers (firstGrade : Bool) (complementary : Option Nat) : Nat :=
  let base := if firstGrade then 3 else 2
  match complementary with
  | some k => max base k
  | none => base

/-- Source: Lei 119/2015 [corpo] art. 38 (vigor 1900-01-01). The matters a) to n) of exclusive GA competence. -/
inductive Matter38
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n
  deriving DecidableEq, Repr

/-! ## Art. 19 — admission of cooperators -/

/-- Source: Lei 119/2015 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Anyone meeting the requirements of the Code,
the complementary legislation and the statutes, who applies to the board, may be a cooperator. -/
def mayBeCooperator (meetsRequirements appliedToBoard : Bool) : Bool :=
  meetsRequirements && appliedToBoard

/-- Source: Lei 119/2015 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Admission is decided and communicated within
the statutory period or, failing it, within 180 days; a refusal must be reasoned. -/
def admissionDecisionLawful (statutoryDays : Option Nat) (request communicated : Date)
    (refused reasoned : Bool) : Bool :=
  decide (daysBetween request communicated ≤ (statutoryDays.getD 180 : Int)) && (!refused || reasoned)

/-- Who may appeal the admission decision. -/
inductive AdmissionParty | member | candidate | outsider
  deriving DecidableEq, Repr

/-- Source: Lei 119/2015 [corpo] art. 19 n.ºs 3, 4 (vigor 1900-01-01). Appeal lies to the first subsequent GA
(dates given sorted); members and the candidate have standing; the candidate may attend and speak, not vote. -/
def admissionAppealForum (decision : Date) (assembliesSorted : List Date) : Option Date :=
  (assembliesSorted.filter (fun g => decide (decision < g))).head?

/-- Source: Lei 119/2015 [corpo] art. 19 n.º 4 (vigor 1900-01-01). Standing to appeal the admission decision. -/
def admissionAppealStanding : AdmissionParty → Bool
  | .member => true
  | .candidate => true
  | .outsider => false

/-- Source: Lei 119/2015 [corpo] art. 19 n.º 4 (vigor 1900-01-01). The candidate at that GA: (attend, discuss, vote). -/
def candidateRightsAtAppeal : Bool × Bool × Bool := (true, true, false)

/-! ## Art. 20 — investor members -/

/-- Source: Lei 119/2015 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Investors' total entries ≤ 30 % of the entries
paid up in the cooperative (base read as all entries, investors included). -/
def investorEntriesWithinCap (investorEntries cooperatorEntries : Nat) : Bool :=
  decide (100 * investorEntries ≤ 30 * (investorEntries + cooperatorEntries))

/-- Alternative reading of art. 20 n.º 1: base = cooperators' entries only. -/
def investorEntriesWithinCapAlt (investorEntries cooperatorEntries : Nat) : Bool :=
  decide (100 * investorEntries ≤ 30 * cooperatorEntries)

/-- Source: Lei 119/2015 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Admission is by subscribing capital titles or
investment titles. -/
inductive InvestorTitle | capital | investment
  deriving DecidableEq, Repr

/-- Elements of the board's proposal (art. 20 n.º 4 a) to f)). -/
structure InvestorProposal where
  minCapitalAndConditions : Bool    -- a)
  votesAndCriteria : Bool           -- b)
  rightsAndDuties : Bool            -- c)
  fixedTerm : Bool                  -- admission with a fixed term?
  cessationDate : Bool              -- d) (only if fixed term)
  exitConditions : Bool             -- e)
  statesOrganRestrictions : Bool    -- f) whether restrictions exist
  restrictions : Bool               -- are there restrictions?
  restrictionsGrounded : Bool       -- f) ground specified
  deriving Repr

/-- Source: Lei 119/2015 [corpo] art. 20 n.º 4 (vigor 1900-01-01). The proposal contains every mandatory element. -/
def InvestorProposal.complete (p : InvestorProposal) : Bool :=
  p.minCapitalAndConditions && p.votesAndCriteria && p.rightsAndDuties &&
  (!p.fixedTerm || p.cessationDate) && p.exitConditions && p.statesOrganRestrictions &&
  (!p.restrictions || p.restrictionsGrounded)

/-- Source: Lei 119/2015 [corpo] art. 20 n.ºs 1, 3 (vigor 1900-01-01). Admission of investors is lawful: allowed by
the statutes, proposed by the board with a complete proposal, approved by the GA, within the 30 % cap. -/
def investorAdmissionLawful (statutesAllow boardProposed gaApproved : Bool) (p : InvestorProposal)
    (investorEntries cooperatorEntries : Nat) : Bool :=
  statutesAllow && boardProposed && p.complete && gaApproved &&
  investorEntriesWithinCap investorEntries cooperatorEntries

/-- Under the adopted reading the cap is investors ≤ 3/7 of cooperators' entries. -/
theorem art20_cap_as_ratio (i c : Nat) :
    investorEntriesWithinCap i c = true ↔ 7 * i ≤ 3 * c := by
  simp [investorEntriesWithinCap]; omega

/-- The two readings differ: 30 of investor entries against 70 of cooperators. -/
theorem art20_readings_differ :
    investorEntriesWithinCap 30 70 = true ∧ investorEntriesWithinCapAlt 30 70 = false := by decide

/-! ## Art. 24 — resignation -/

/-- Source: Lei 119/2015 [corpo] art. 24 n.ºs 1, 2 (vigor 1900-01-01). Effective date of a resignation. Statutory
conditions govern if any (`statutory`); otherwise a written request takes effect at the end of the fiscal year if
given at least 30 days before it, else at the end of the following fiscal year. `none` = no valid request. -/
def resignationEffective (statutory : Option Date) (written : Bool) (request fyEnd nextFyEnd : Date) :
    Option Date :=
  match statutory with
  | some d => some d
  | none =>
    if !written then none
    else if daysBetween request fyEnd ≥ 30 then some fyEnd else some nextFyEnd

/-- Source: Lei 119/2015 [corpo] art. 24 n.º 3 (vigor 1900-01-01). Statutes may limit but not suppress resignation. -/
def resignationClauseValid (suppresses : Bool) : Bool := !suppresses

/-- One day late on the notice costs a whole fiscal year. -/
theorem art24_one_day_cliff :
    resignationEffective none true ⟨2025, 12, 1⟩ ⟨2025, 12, 31⟩ ⟨2026, 12, 31⟩ = some ⟨2025, 12, 31⟩ ∧
    resignationEffective none true ⟨2025, 12, 2⟩ ⟨2025, 12, 31⟩ ⟨2026, 12, 31⟩ = some ⟨2026, 12, 31⟩ := by
  decide

/-! ## Art. 25 — disciplinary regime -/

/-- Source: Lei 119/2015 [corpo] art. 25 n.º 1 (vigor 2017-08-10). The sanctions a) to e). -/
inductive Sanction | reprimand | fine | suspension | lossOfMandate | exclusion
  deriving DecidableEq, Repr

inductive Organ | board | generalAssembly
  deriving DecidableEq, Repr

/-- Source: Lei 119/2015 [corpo] art. 25 n.ºs 5, 6 (vigor 2017-08-10). Competent organ: a)–c) the board (appeal to
the GA), d)–e) the GA. -/
def sanctionOrgan : Sanction → Organ
  | .reprimand | .fine | .suspension => .board
  | .lossOfMandate | .exclusion => .generalAssembly

/-- Source: Lei 119/2015 [corpo] art. 25 n.º 5 (vigor 2017-08-10). Appeal to the GA is admissible for a)–c). -/
def appealToAssembly (s : Sanction) : Bool := sanctionOrgan s == .board

/-- The written disciplinary file. -/
structure DisciplinaryFile where
  written : Bool
  infractions : Bool
  qualification : Bool
  evidence : Bool
  defence : Bool
  proposal : Bool
  accusedHeard : Bool
  infractionsIndividualised : Bool
  provisionsCited : Bool
  essentialStepsDone : Bool
  deriving Repr

/-- Source: Lei 119/2015 [corpo] art. 25 n.ºs 2, 3 (vigor 2017-08-10). The written file with its contents. -/
def DisciplinaryFile.complete (f : DisciplinaryFile) : Bool :=
  f.written && f.infractions && f.qualification && f.evidence && f.defence && f.proposal

/-- Source: Lei 119/2015 [corpo] art. 25 n.º 4 (vigor 2017-08-10). Nullity that cannot be cured. -/
def DisciplinaryFile.incurableNullity (f : DisciplinaryFile) : Bool :=
  !f.accusedHeard || !f.infractionsIndividualised || !f.provisionsCited || !f.essentialStepsDone

/-- Source: Lei 119/2015 [corpo] art. 25 n.º 7 (vigor 2017-08-10). Suspension of rights lasts at most one year. -/
def suspensionWithinLimit (start finish : Date) : Bool := decide (finish ≤ addMonths start 12)

/-- Source: Lei 119/2015 [corpo] art. 25 n.ºs 2–7 (vigor 2017-08-10). A sanction other than an arrears exclusion
(art. 26 n.º 2) is lawful: complete file, no incurable nullity, competent organ, suspension within one year. -/
def sanctionLawful (s : Sanction) (f : DisciplinaryFile) (by_ : Organ) (start finish : Date) : Bool :=
  f.complete && !f.incurableNullity && by_ == sanctionOrgan s &&
  (s != .suspension || suspensionWithinLimit start finish)

theorem art25_unheard_never_lawful (s : Sanction) (f : DisciplinaryFile) (o : Organ) (a b : Date)
    (h : f.accusedHeard = false) : sanctionLawful s f o a b = false := by
  simp [sanctionLawful, DisciplinaryFile.incurableNullity, h]

/-! ## Art. 26 — exclusion -/

structure ExclusionCase where
  groundInCodeComplOrStatutes : Bool   -- n.º 1 a)–c)
  serious : Bool
  culpable : Bool
  arrears : Bool                        -- n.º 2
  writtenProcessOk : Bool               -- art. 25 n.º 2 process, complete and without incurable nullity
  registeredPriorNotice : Bool          -- n.º 2: to domicile, registered, with regularisation period
  proposalReasoned : Bool               -- n.º 3
  notified : Date
  assembly : Date
  boardKnowledge : Date                 -- n.º 4: first board member's knowledge
  deriving Repr

/-- Source: Lei 119/2015 [corpo] art. 26 n.ºs 1–4 (vigor 1900-01-01). Lawful exclusion: serious and culpable
violation provided for; written process, or for arrears a registered prior notice; reasoned proposal notified at least
seven days before the GA; deliberation within one year of the board's knowledge. -/
def exclusionLawful (c : ExclusionCase) : Bool :=
  c.groundInCodeComplOrStatutes && c.serious && c.culpable &&
  (if c.arrears then c.registeredPriorNotice else c.writtenProcessOk) &&
  c.proposalReasoned && decide (daysBetween c.notified c.assembly ≥ 7) &&
  decide (c.assembly ≤ addMonths c.boardKnowledge 12)

/-- Source: Lei 119/2015 [corpo] art. 26 n.º 5 (vigor 1900-01-01). The GA exclusion decision is appealable to the
courts. -/
def exclusionAppealToCourts : Bool := true

/-! ## Art. 29 — election of officers -/

/-- Source: Lei 119/2015 [corpo] art. 29 n.º 2 (vigor 1900-01-01). Four civil years, the election year counting as
complete: the mandate ends on 31 December of election year + 3. Art. 29 n.º 3: a substitute completes it. -/
def mandateEnd (electionYear : Nat) : Date := ⟨electionYear + 3, 12, 31⟩

/-- Source: Lei 119/2015 [corpo] art. 29 n.ºs 4, 5 (vigor 1900-01-01). The board president may be elected only if
fewer than three counted consecutive mandates precede (those already exercised or in course when the Code entered
into force are not counted); n.º 6: a statutory limit may also apply. Each list entry: did it begin under the Code? -/
def presidentMayBeElected (precedingConsecutive : List Bool) (statutoryLimit : Option Nat) : Bool :=
  let counted := (precedingConsecutive.filter id).length
  decide (counted < 3) && (match statutoryLimit with | some k => decide (counted < k) | none => true)

/-- Source: Lei 119/2015 [corpo] art. 29 n.º 8 (vigor 1900-01-01). Investors elected may not exceed 25 % of the
organ's effective members. -/
def investorSeatsOk (investors effectiveSeats : Nat) : Bool := decide (4 * investors ≤ effectiveSeats)

/-- Source: Lei 119/2015 [corpo] art. 29 n.ºs 1, 7 (vigor 1900-01-01). Eligibility: cooperators; the ROC is elected
by the GA with the fiscal organ, same duration; investors only as art. 20 n.º 4 f) allows. -/
def eligibleForOrgan (cooperator isROC investorAllowedByProposal : Bool) : Bool :=
  cooperator || isROC || investorAllowedByProposal

/-- Election in December gives barely three years: the end is fixed by the year alone. -/
theorem art29_end_independent_of_day (y : Nat) : mandateEnd y = ⟨y + 3, 12, 31⟩ := rfl

/-- Any organ with an investor member needs at least four effective seats. -/
theorem art29_investor_needs_four (i e : Nat) (hi : 1 ≤ i) (h : investorSeatsOk i e = true) : 4 ≤ e := by
  simp [investorSeatsOk] at h; omega

theorem art29_old_mandates_ignored :
    presidentMayBeElected [false, false, false, true] none = true ∧
    presidentMayBeElected [true, true, true] none = false := by decide

/-! ## Art. 32 — functioning of organs -/

/-- Source: Lei 119/2015 [corpo] art. 32 n.º 2 (vigor 1900-01-01). An organ may function only with at least half of
its seats filled. -/
def organMayFunction (seats filled : Nat) : Bool := decide (2 * filled ≥ seats)

/-- Source: Lei 119/2015 [corpo] art. 32 n.º 2 (vigor 1900-01-01). Vacancies must be filled within one month. -/
def vacancyFillDeadline (belowHalfSince : Date) : Date := addMonths belowHalfSince 1

/-- Source: Lei 119/2015 [corpo] art. 32 n.ºs 1, 3 (vigor 1900-01-01). Decision of an elective organ: more than half of
the effective members present, simple majority, president's casting vote on a tie. -/
def electiveOrganDecides (effective present inFavour against : Nat) (presidentInFavour : Bool) : Bool :=
  moreThanHalf effective present &&
  (decide (inFavour > against) || (decide (inFavour = against) && presidentInFavour))

/-- Source: Lei 119/2015 [corpo] art. 32 n.º 4 (vigor 1900-01-01). Secret ballot: elections, personal matters, or other
cases in complementary legislation or statutes. -/
def secretBallotRequired (election personalMatter otherProvided : Bool) : Bool :=
  election || personalMatter || otherProvided

/-- Source: Lei 119/2015 [corpo] art. 32 n.ºs 5, 6 (vigor 1900-01-01). Minutes always drawn up and signed by the
presiding member; GA deliberations appealable to the courts. -/
def minutesValid (drawnUp signedByPresident : Bool) : Bool := drawnUp && signedByPresident

/-- Under the seats reading, an organ with exactly half its seats filled may function but can never be quorate. -/
theorem art32_half_filled_never_quorate (k p : Nat) (hp : p ≤ k) :
    organMayFunction (2 * k) k = true ∧ moreThanHalf (2 * k) p = false := by
  simp [organMayFunction, moreThanHalf]; omega

/-! ## Art. 34 — GA sessions -/

/-- Source: Lei 119/2015 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Two ordinary sessions per year: by 31 March
(art. 38 b), c)) and by 31 December (art. 38 d)). -/
def ordinarySessionsOk (year : Nat) (accountsSession budgetSession : Option Date) : Bool :=
  (match accountsSession with
   | some d => decide (d.y = year) && decide (d ≤ ⟨year, 3, 31⟩)
   | none => false) &&
  (match budgetSession with
   | some d => decide (d.y = year) && decide (d ≤ ⟨year, 12, 31⟩)
   | none => false)

/-- Source: Lei 119/2015 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Matters of each ordinary session. -/
def ordinarySessionMatters : Bool → List Matter38
  | true => [.b, .c]     -- March session
  | false => [.d]        -- December session

/-- Source: Lei 119/2015 [corpo] art. 34 n.º 3 (vigor 1900-01-01). Members' requisition of an extraordinary GA: at
least 5 % of members, minimum three, unless complementary legislation or statutes provide otherwise. -/
def membersRequisitionValid (statutoryRule : Option Bool) (requesters members : Nat) : Bool :=
  match statutoryRule with
  | some b => b
  | none => decide (100 * requesters ≥ 5 * members) && decide (requesters ≥ 3) && decide (requesters ≤ members)

inductive ExtraordinaryTrigger | presidentInitiative | boardRequest | fiscalRequest | membersRequest
  deriving DecidableEq, Repr

/-- Source: Lei 119/2015 [corpo] art. 34 n.º 3 (vigor 1900-01-01). The extraordinary GA meets when convened by the
mesa president on own initiative, on request of the board or fiscal organ, or on a valid members' requisition. -/
def extraordinaryDue (t : ExtraordinaryTrigger) (statutoryRule : Option Bool) (requesters members : Nat) : Bool :=
  match t with
  | .membersRequest => membersRequisitionValid statutoryRule requesters members
  | _ => true

/-- Up to 60 members the floor of three binds; above, the 5 %. -/
theorem art34_floor_binds_to_60 (r m : Nat) (hm : m ≤ 60) (hr : r ≤ m) :
    membersRequisitionValid none r m = true ↔ 3 ≤ r := by
  simp [membersRequisitionValid]; omega

/-- A two-member (higher-grade) cooperative cannot requisition under the default rule. -/
theorem art34_two_member_cooperative_cannot_requisition (r : Nat) :
    minMembers false none = 2 ∧ membersRequisitionValid none r 2 = false := by
  simp [minMembers, membersRequisitionValid]; omega

/-! ## Art. 36 — convocation -/

inductive Convener | mesaPresident | auditCommittee | supervisoryBoard | fiscalCouncil
  deriving DecidableEq, Repr

structure Convocation where
  convener : Convener
  specialCaseInLaw : Bool      -- for conveners other than the mesa president
  agenda : Bool
  dayTimePlace : Bool
  published : Bool             -- written press, preferably local, periodicity at most fortnightly
  sentToAll : Bool             -- registered post, protocol, or consented e-mail with read receipt
  postedAtPremises : Bool
  deriving Repr

/-- Source: Lei 119/2015 [corpo] art. 36 n.ºs 1–5 (vigor 1900-01-01). Valid convocation: competent convener, content,
publicity (fewer than 100 members: sending to all replaces publication; 100 or more: publication or sending), always
posted, at least 15 days in advance. -/
def convocationValid (members : Nat) (c : Convocation) (issued meeting : Date) : Bool :=
  (c.convener == .mesaPresident || c.specialCaseInLaw) &&
  c.agenda && c.dayTimePlace && c.postedAtPremises &&
  (if members < 100 then c.sentToAll else (c.published || c.sentToAll)) &&
  decide (daysBetween issued meeting ≥ 15)

/-- Source: Lei 119/2015 [corpo] art. 36 n.º 6 (vigor 1900-01-01). Extraordinary GA on request: convened within 15
days of the request, meeting within 30 days of its receipt (and the 15-day notice of n.º 1). -/
def extraordinaryTimingOk (receipt issued meeting : Date) : Bool :=
  decide (daysBetween receipt issued ≤ 15) && decide (daysBetween receipt meeting ≤ 30) &&
  decide (daysBetween issued meeting ≥ 15)

/-- Convening on the last allowed day forces the meeting onto day 30 exactly. -/
theorem art36_latest_convocation_forces_day30 (r i m : Date)
    (h : extraordinaryTimingOk r i m = true) (hi : daysBetween r i = 15) : daysBetween r m = 30 := by
  simp [extraordinaryTimingOk, daysBetween] at h hi ⊢; omega

/-! ## Art. 37 — quorum of the GA -/

/-- Source: Lei 119/2015 [corpo] art. 37 n.ºs 1–3 (vigor 1900-01-01). The GA proceeds at the set time with more than
half of the voting cooperators present or represented; otherwise one hour later with any number (unless the statutes
provide otherwise: `statutorySecondCall`); a session requisitioned by cooperators also needs at least three quarters
of the requesters present. -/
def assemblyProceeds (voting present minutesLate : Nat) (statutorySecondCall : Option Bool)
    (requisitioned : Bool) (requesters requestersPresent : Nat) : Bool :=
  let base := moreThanHalf voting present ||
    (decide (minutesLate ≥ 60) && statutorySecondCall.getD true)
  base && (!requisitioned || decide (4 * requestersPresent ≥ 3 * requesters))

/-- With the minimum requisition of three, all three requesters must attend, even at the second call. -/
theorem art37_three_requesters_all_needed (v p late : Nat) (s : Option Bool) (rp : Nat) (hrp : rp ≤ 3)
    (h : assemblyProceeds v p late s true 3 rp = true) : rp = 3 := by
  simp [assemblyProceeds] at h; omega

/-! ## Art. 40 — voting -/

/-- Source: Lei 119/2015 [corpo] art. 40 n.º 2 (vigor 1900-01-01). Matters g), h), i), j), m) of art. 38 need a
qualified majority (also any matter for which the statutes require one). -/
def qualifiedMatter : Matter38 → Bool
  | .g | .h | .i | .j | .m => true
  | _ => false

/-- Source: Lei 119/2015 [corpo] art. 40 n.ºs 1, 2 (vigor 1900-01-01). One vote per cooperator (first grade);
qualified majority: at least two thirds of the votes cast (`twoThirdsPresent` with votes cast as base). -/
def qualifiedMajorityMet (inFavour against : Nat) : Prop :=
  Law.Majorias.Votes.twoThirdsPresent (inFavour + against) inFavour

instance (f a : Nat) : Decidable (qualifiedMajorityMet f a) :=
  inferInstanceAs (Decidable (3 * f ≥ 2 * (f + a)))

/-- Source: Lei 119/2015 [corpo] art. 40 n.º 3 (vigor 1900-01-01). Voluntary dissolution (art. 38 i)) takes place only
if approved by the qualified majority and fewer than the art. 11 minimum declare they will keep the cooperative. -/
def dissolutionTakesPlace (inFavour against willingToContinue minimum : Nat) : Bool :=
  decide (qualifiedMajorityMet inFavour against) && decide (willingToContinue < minimum)

theorem art40_two_thirds_iff (f a : Nat) : qualifiedMajorityMet f a ↔ f ≥ 2 * a := by
  show 3 * f ≥ 2 * (f + a) ↔ _; omega

theorem art40_dissolution_blocked :
    qualifiedMajorityMet 997 3 ∧ dissolutionTakesPlace 997 3 3 (minMembers true none) = false := by decide

/-! ## Art. 41 — plural vote -/

inductive Branch | productionWorkers | crafts | fisheries | consumers | socialSolidarity | other
  deriving DecidableEq, Repr

/-- Source: Lei 119/2015 [corpo] art. 41 n.º 1 (vigor 2017-08-10). Plural vote may be provided: at least 20
cooperators and not a workers' production, crafts, fisheries, consumers or social-solidarity cooperative. -/
def pluralVoteAllowed (cooperators : Nat) (b : Branch) : Bool :=
  decide (cooperators ≥ 20) && b == .other

/-- Source: Lei 119/2015 [corpo] art. 41 n.º 3 (vigor 2017-08-10). Cap: three votes up to 50 cooperators, five above. -/
def maxVotes (cooperators : Nat) : Nat := if cooperators ≤ 50 then 3 else 5

/-- Source: Lei 119/2015 [corpo] art. 41 n.ºs 1–3 (vigor 2017-08-10). A cooperator's statutory vote count is lawful:
one vote, or plural where allowed, by activity, within the cap. -/
def cooperatorVotesLawful (cooperators : Nat) (b : Branch) (byActivity : Bool) (assigned : Nat) : Bool :=
  assigned == 1 ||
  (pluralVoteAllowed cooperators b && byActivity && decide (1 ≤ assigned) && decide (assigned ≤ maxVotes cooperators))

/-- Source: Lei 119/2015 [corpo] art. 41 n.ºs 4, 8 (vigor 2017-08-10). On art. 38 g), h), i), j), m) each cooperator
(and investor) has one vote only. -/
def votesOnMatter (assigned : Nat) (mt : Matter38) : Nat := if qualifiedMatter mt then 1 else assigned

/-- Source: Lei 119/2015 [corpo] art. 41 n.ºs 3, 5–7 (vigor 2017-08-10). Investors' votes: each within the n.º 3 cap
and at most 10 % of the cooperators' total votes; all investors together at most 30 %. -/
def investorVotesLawful (cooperators cooperatorVotesTotal : Nat) (investorVotes : List Nat) : Bool :=
  investorVotes.all (fun v => decide (v ≤ maxVotes cooperators) && decide (10 * v ≤ cooperatorVotesTotal)) &&
  decide (10 * investorVotes.foldl (· + ·) 0 ≤ 3 * cooperatorVotesTotal)

theorem art41_cap_step : maxVotes 50 = 3 ∧ maxVotes 51 = 5 := by decide

/-- In a 20-member cooperative with one vote each, the 10 % rule caps an investor at 2 votes, below the cap of 3. -/
theorem art41_ten_percent_binds :
    investorVotesLawful 20 20 [2] = true ∧ investorVotesLawful 20 20 [3] = false := by decide

theorem art41_reserved_one_vote (a : Nat) : votesOnMatter a .i = 1 := rfl

/-! ## Art. 48 — board meetings -/

/-- Source: Lei 119/2015 [corpo] art. 48 n.º 1 (vigor 1900-01-01). The board meets ordinarily at least once a month:
every month 1..12 of the year has a meeting. -/
def boardMonthlyOk (meetingMonths : List Nat) : Bool :=
  (List.range 12).all (fun i => meetingMonths.contains (i + 1))

/-- Source: Lei 119/2015 [corpo] art. 48 n.º 2 (vigor 1900-01-01); also art. 54 n.º 2. Extraordinary meeting: convened
by the president on own initiative or at the request of a majority of the effective members. -/
def extraordinaryMeetingDue (presidentInitiative : Bool) (requesting effective : Nat) : Bool :=
  presidentInitiative || moreThanHalf effective requesting

/-- Source: Lei 119/2015 [corpo] art. 48 n.º 3 (vigor 1900-01-01). Deliberations need more than half of the effective
members present. -/
def boardQuorate (effective present : Nat) : Bool := moreThanHalf effective present

inductive Attendee | effective | substitute | fiscalMember
  deriving DecidableEq, Repr

/-- Source: Lei 119/2015 [corpo] art. 48 n.ºs 4, 5 (vigor 1900-01-01). (may attend, may vote) at board meetings;
substitutes only where the statutes provide them. -/
def boardAttendance (substitutesProvided : Bool) : Attendee → Bool × Bool
  | .effective => (true, true)
  | .substitute => (substitutesProvided, false)
  | .fiscalMember => (true, false)

/-! ## Art. 54, 55, 68 — fiscal council and general and supervisory council -/

/-- Source: Lei 119/2015 [corpo] art. 54 n.º 1 (vigor 1900-01-01); art. 68 n.º 1 (vigor 1900-01-01). Ordinary meeting
at least once per quarter. -/
def quarterlyOk (meetingMonths : List Nat) : Bool :=
  (List.range 4).all (fun q => meetingMonths.any (fun mo => decide (3 * q + 1 ≤ mo) && decide (mo ≤ 3 * q + 3)))

/-- Source: Lei 119/2015 [corpo] art. 54 n.º 3 (vigor 1900-01-01). Fiscal council substitutes (if provided) attend and
take part without vote: (may attend, may vote). -/
def fiscalSubstituteRights (substitutesProvided : Bool) : Bool × Bool := (substitutesProvided, false)

/-- Source: Lei 119/2015 [corpo] art. 55 n.ºs 1, 2 (vigor 1900-01-01); applied by art. 68 n.º 3 (vigor 1900-01-01) to
the general and supervisory council; art. 68 n.º 2 extraordinary meetings as in `extraordinaryMeetingDue`. Quorum of
more than half of the effective members, majority (casting vote of art. 32 n.º 1). -/
def supervisoryDecides (effective present inFavour against : Nat) (presidentInFavour : Bool) : Bool :=
  electiveOrganDecides effective present inFavour against presidentInFavour

/-- Source: Lei 119/2015 [corpo] art. 55 n.º 2 (vigor 1900-01-01). Dissenters must have their reasons entered in the
minutes. -/
def dissentRecorded (votedAgainst reasonsInMinutes : Bool) : Bool := !votedAgainst || reasonsInMinutes

theorem quarterly_weaker_than_monthly (ms : List Nat) (h : boardMonthlyOk ms = true) :
    quarterlyOk ms = true := by
  simp [boardMonthlyOk, quarterlyOk, List.all_eq_true, List.any_eq_true] at h ⊢
  intro q hq
  exact ⟨3 * q + 1, h (3 * q) (by omega), by omega, by omega⟩

/-! ## Art. 62 — executive board composition -/

/-- Source: Lei 119/2015 [corpo] art. 62 n.º 1 (vigor 1900-01-01). Under art. 28 n.º 1 c): president and two members
for more than 20 members; a single executive administrator up to 20. -/
def baseExecutiveSeats (members : Nat) : Nat := if members > 20 then 3 else 1

/-- Source: Lei 119/2015 [corpo] art. 62 n.ºs 1, 2 (vigor 1900-01-01). The statutes may enlarge it, always to an odd
number. -/
def executiveCompositionOk (members seats : Nat) : Bool :=
  seats == baseExecutiveSeats members || (decide (seats > baseExecutiveSeats members) && seats % 2 == 1)

theorem art62_always_odd (n s : Nat) (h : executiveCompositionOk n s = true) : s % 2 = 1 := by
  unfold executiveCompositionOk baseExecutiveSeats at h
  split at h <;> simp at h <;> omega

/-- With art. 29 n.º 8: an investor can sit on an executive board only if it has at least five seats. -/
theorem art62_investor_needs_five_seats (n s i : Nat) (hi : 1 ≤ i)
    (h1 : executiveCompositionOk n s = true) (h2 : investorSeatsOk i s = true) : 5 ≤ s := by
  have := art62_always_odd n s h1
  have := art29_investor_needs_four i s hi h2
  omega

/-! ## Art. 67 — consent of the general and supervisory council -/

/-- Source: Lei 119/2015 [corpo] art. 67 n.ºs 1, 2 (vigor 1900-01-01). The executive board may perform an act subject
to prior consent if consent is given, or, after refusal, if the GA consents by the art. 40 n.º 2 majority. -/
def executiveMayAct (requiresConsent consentGiven : Bool) (gaInFavour gaAgainst : Nat) : Bool :=
  !requiresConsent || consentGiven || decide (qualifiedMajorityMet gaInFavour gaAgainst)

/-! ## Art. 78 — liability action -/

/-- Source: Lei 119/2015 [corpo] art. 78 n.º 1 (vigor 1900-01-01). The cooperative's action needs a deliberation of
the cooperators and must be filed within six months of it. -/
def liabilityActionTimely (deliberation filing : Date) : Bool :=
  decide (deliberation ≤ filing) && ateFimEmJuizo (addMonths deliberation 6) filing

/-- The six months end on 10 August 2025, in the judicial holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (liabilityActionTimely ⟨2025, 2, 10⟩) =
    [true, false] := by decide +kernel

/-- Source: Lei 119/2015 [corpo] art. 78 n.ºs 3, 4 (vigor 1900-01-01). The decision may be taken at the accounts GA
even off the agenda; those whose liability is at stake may not vote. -/
def liabilityDecisionAdmissible (onAgenda accountsAssembly : Bool) : Bool := onAgenda || accountsAssembly

/-- Source: Lei 119/2015 [corpo] art. 78 n.º 4 (vigor 1900-01-01). Votes counted: only members not under suit. -/
def liabilityVotesCounted (voters : List (Bool × Bool)) : Nat × Nat :=
  -- each voter: (liable?, in favour?)
  let ok := voters.filter (fun v => !v.1)
  ((ok.filter (·.2)).length, (ok.filter (fun v => !v.2)).length)

/-! ## Art. 81 — share capital -/

/-- Source: Lei 119/2015 [corpo] art. 81 n.º 2 (vigor 1900-01-01). Minimum capital 1.500 euros unless the complementary
legislation of the branch fixes another. -/
def minCapital (complementary : Option Cents) : Cents := complementary.getD 150000

/-- Source: Lei 119/2015 [corpo] art. 81 n.ºs 1–3 (vigor 1900-01-01). Variable capital at least the minimum; an
increase of statutory capital needs a GA deliberation on board proposal, by new titles or by incorporating
non-mandatory reserves not funded by operations with third parties. -/
def capitalIncreaseLawful (gaDeliberation boardProposal newTitles : Bool)
    (reservesIncorporated reservesNonMandatory reservesFromThirdParties : Bool) : Bool :=
  gaDeliberation && boardProposal &&
  (newTitles || (reservesIncorporated && reservesNonMandatory && !reservesFromThirdParties))

/-! ## Art. 84 — paying up capital -/

/-- Source: Lei 119/2015 [corpo] art. 84 n.ºs 2, 3, 5 (vigor 1900-01-01). Deferral of cash entries: statutory clause,
at least 10 % of the capital paid up at constitution, never for investors. -/
def deferralAllowed (investor statutoryClause : Bool) (paidAtConstitution capital : Cents) : Bool :=
  !investor && statutoryClause && decide (10 * paidAtConstitution ≥ capital)

/-- Source: Lei 119/2015 [corpo] art. 84 n.º 3 (vigor 1900-01-01). A deferred payment is exigible on its statutory
date/fact or, in any case, from five years after the constitution or the capital-increase deliberation. -/
def deferredExigible (statutoryDueReached : Bool) (reference today : Date) : Bool :=
  statutoryDueReached || decide (addMonths reference 60 ≤ today)

/-- Source: Lei 119/2015 [corpo] art. 84 n.º 4 (vigor 1900-01-01). Value of in-kind entries: fixed by the founders' or
general assembly on an independent ROC report, ROC designated by the GA, contributors not voting. -/
def inKindValuationValid (rocReport rocIndependent designatedByGA contributorsVoted : Bool) : Bool :=
  rocReport && rocIndependent && designatedByGA && !contributorsVoted

theorem art84_five_years :
    deferredExigible false ⟨2020, 6, 15⟩ ⟨2025, 6, 14⟩ = false ∧
    deferredExigible false ⟨2020, 6, 15⟩ ⟨2025, 6, 15⟩ = true := by decide

/-! ## Art. 86 — transfer of capital titles -/

/-- Source: Lei 119/2015 [corpo] art. 86 n.ºs 1, 2 (vigor 1900-01-01). A transfer is valid if the transferee is (or
qualifies and applies to be) a cooperator and authorisation is granted within 60 days of the request, or no timely
answer is given (silence beyond 60 days validates). `response` = (date communicated, granted?). -/
def transferValid (transfereeQualifies : Bool) (request today : Date) (response : Option (Date × Bool)) : Bool :=
  transfereeQualifies &&
  match response with
  | some (d, granted) =>
    if daysBetween request d ≤ 60 then granted else decide (daysBetween request today > 60)
  | none => decide (daysBetween request today > 60)

inductive TitleForm | certificated | bookEntry
  deriving DecidableEq, Repr

/-- Source: Lei 119/2015 [corpo] art. 86 n.º 3 (vigor 1900-01-01). Inter vivos formalities: endorsement signed by
transferor, acquirer and the cooperative's signatory plus registration (certificated); account entry plus
registration (book-entry). -/
def interVivosPerfected (f : TitleForm) (endorsementSigned accountEntry registered : Bool) : Bool :=
  match f with
  | .certificated => endorsementSigned && registered
  | .bookEntry => accountEntry && registered

/-- Outcome of a death. -/
inductive MortisCausa | transferred | reimbursed
  deriving DecidableEq, Repr

/-- Source: Lei 119/2015 [corpo] art. 86 n.ºs 4, 5 (vigor 1900-01-01). If transmission on death is admissible the
titles are registered to the heir or legatee on proof; otherwise they are reimbursed under art. 89. -/
def mortisCausaOutcome (admissible : Bool) : MortisCausa := if admissible then .transferred else .reimbursed

/-- Source: Lei 119/2015 [corpo] art. 86 n.º 6 (vigor 1900-01-01). A cooperator's private creditor cannot seize the
capital titles. -/
def titlesSeizableByPrivateCreditor : Bool := false

/-! ## Art. 88 — interest on capital titles -/

/-- Source: Lei 119/2015 [corpo] art. 88 n.ºs 1, 2 (vigor 1900-01-01). Interest only under a statutory clause, total
at most 30 % of the annual net results. -/
def interestLawful (statutoryClause : Bool) (interest netResults : Cents) : Bool :=
  interest == 0 || (statutoryClause && decide (0 ≤ interest) && decide (100 * interest ≤ 30 * netResults))

theorem art88_no_interest_on_loss (c : Bool) (i r : Int) (hr : r ≤ 0) (hi : i ≠ 0)
    : interestLawful c i r = false := by
  have : (i == 0) = false := by simp [hi]
  cases c <;> simp [interestLawful, this]
  intro h0
  have h1 : (0:Int) ≤ i := h0
  have h2 : (0:Int) < i := by omega
  omega

/-! ## Art. 89 — reimbursement -/

/-- Source: Lei 119/2015 [corpo] art. 89 n.º 2 (vigor 2017-08-10). Nominal value of paid-up titles plus last-year
interest, share of distributable surpluses and non-mandatory reserves, less imputable losses. -/
def reimbursementAmount (nominalPaid interest surplusAndReserves losses : Cents) : Cents :=
  nominalPaid + interest + surplusAndReserves - losses

/-- Source: Lei 119/2015 [corpo] art. 89 n.º 1 (vigor 2017-08-10). Paid within the statutory period or, failing it,
within one year; applies to excluded members by art. 26 n.º 6 (vigor 1900-01-01). -/
def reimbursementDeadline (statutoryMonths : Option Nat) (rightArises : Date) : Date :=
  addMonths rightArises (statutoryMonths.getD 12)

/-- Source: Lei 119/2015 [corpo] art. 89 n.º 3 (vigor 2017-08-10). If the statutes set a percentage (milli-percent)
and the titles to reimburse in a year exceed it of the share capital, reimbursement depends on a board decision. -/
def reimbursementNeedsBoardDecision (statutoryPct : Option Rate) (toReimburse capital : Cents) : Bool :=
  match statutoryPct with
  | some p => decide (100000 * toReimburse > p * capital)
  | none => false

theorem art89_can_be_negative : reimbursementAmount 10000 0 0 15000 < 0 := by decide

end Law.Acts.Lei_119_2015.P013
