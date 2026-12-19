import Law.Common

/-!
# DLR 16/2010/A (anexo, company statutes): corporate bodies, general meeting, board, application of profits

## Articles formalized
6 (three-year mandates, re-election, holdover until successors are elected, no caução for directors),
7 (one vote per 100 shares, grouping of small holders, two-day notice of the representative's letter, attendance),
8 (mandatory convocation, 5 % requisition threshold, 21-day registered-letter notice, agenda),
9 (mesa: three-year term, who presides: president, then secretary, then substitutes designated by the meeting),
10 f) and g) (when general-meeting authorisation is needed for property, investments and loans),
11 (simple majority of votes present or represented; 51 % capital quorum for elections),
16 (board meetings: monthly, convocation by the president or at the request of two directors, single-use proxy,
majority quorum, majority vote with casting vote of the president),
25 (order of application of annual net profit; 3/4 majority for a dividend below the CSC minimum).

## Modelling choices and readings
* Shares and votes are `Nat` counts; percentages of capital are compared by cross-multiplication with `Rate`
  (milli-percent, 5 % = `5000`, 51 % = `51000`), so no rounding is needed.
* Art. 7 n.º 2: votes = ⌊shares / 100⌋. A group of small holders (n.º 2, second part) votes on its pooled shares.
* Art. 8 n.º 2 and art. 7 n.º 4: "antecedência mínima de 21 dias" / "antecedência de dois dias" read as at least that many
  calendar days between dispatch and the meeting date (`Date.toDays` difference).
* Art. 11 n.º 1: "maioria de votos dos accionistas presentes ou representados" is read as more than half of the votes
  present or represented, so abstentions count as not in favour. The CSC default (DL 262/1986 art. 386 n.º 1, read this
  session) is a majority of the votes cast, abstentions not counted, "salvo disposição diversa da lei ou do contrato".
  `art11_stricter_than_csc_default` gives a case approved under the CSC default but not under art. 11. This is a choice the
  CSC allows to the statutes: note only.
* Art. 16 n.º 4: "maioria de votos" read as more votes for than against among the directors voting; on a tie the
  president's casting vote decides.
* Art. 10 f): "não estejam contemplados no plano anual de actividades ou no orçamento" read as contemplated in neither.
  The annual value limit is a parameter fixed by the general meeting.
* Art. 25: sequential allocation; the reserve and dividend amounts the meeting decides are inputs, capped by what is left.
  The CSC minimum referred to in c) is defined locally from DL 262/1986 art. 294 n.º 1 (half of the distributable profit).
  The distributable profit is an input (its computation lies in the CSC, not in this article).
* Comparison with CSC art. 294 n.º 1: the CSC waiver needs 3/4 "dos votos correspondentes ao capital social"; art. 25 c)
  needs 3/4 "dos votos dos accionistas presentes". `art25_weaker_than_csc` shows a waiver that passes under the statutes
  but would fail under the CSC default. CSC art. 294 n.º 1 opens with "Salvo diferente cláusula contratual", so the
  statutes may set this: note only.
* Comparison with the CSC: the 5 % threshold of art. 8 n.º 1 equals DL 262/1986 art. 375 n.º 2 (`art8_same_as_csc375`);
  the 21 days of art. 8 n.º 2 equal the registered-letter period of art. 377 n.º 4; art. 16 n.os 1 to 3 mirror art. 410
  n.os 1, 2, 4, 5; art. 11 n.º 2 adds a 51 % quorum that art. 383 n.º 1 lets the contract impose.

## Notes (not findings)
* Art. 8 n.º 1 lets the "conselho fiscal" request a meeting, but art. 6 n.º 1 provides a fiscal único and no conselho
  fiscal; read as the fiscal único. Drafting slip, no rule changes.
* Art. 6 n.º 2 and art. 9 n.º 1 both set three-year terms for the mesa (redundant).

## Findings
None.

## Left out
Art. 6 n.º 1 (list of bodies); art. 7 n.os 1, 3, 5 (who represents the Region; attendance of non-voting holders kept as
a Bool); art. 8 n.º 3 (agenda content); art. 9 n.º 2 (competences); art. 10 a) to e), h), i) (competences without a
decidable condition); art. 16 n.º 1 frequency is a duty, kept only as the convocation rule.
-/

namespace Law.Acts.DLR_16_2010_A.P007

open Law

/-! ### Art. 6: mandates -/

/-- Source: DLR 16/2010/A [anexo] art. 6 n.º 2 (vigor 1900-01-01). Mandate length in years. -/
def mandateYears : Nat := 3

/-- Source: DLR 16/2010/A [anexo] art. 6 n.º 2 (vigor 1900-01-01). A member elected at day `elected` stays in office
while the three-year term runs, and after it until a successor is elected (`successorElected`); re-election is unlimited. -/
def inOffice (elected today : Date) (successorElected : Bool) : Bool :=
  elected ≤ today && (today < ⟨elected.y + mandateYears, elected.m, elected.d⟩ || !successorElected)

/-- Source: DLR 16/2010/A [anexo] art. 6 n.º 3 (vigor 1900-01-01). Directors never owe a caução. -/
def directorMustPostBond : Bool := false

/-- Holdover: there is no vacancy between the end of a term and the election of a successor. -/
theorem art6_no_vacancy (e t : Date) (h : e ≤ t) : inOffice e t false = true := by
  simp [inOffice, h]

/-! ### Art. 7: votes and representation -/

/-- Source: DLR 16/2010/A [anexo] art. 7 n.º 2 (vigor 1900-01-01). One vote per 100 shares (also for a pooled group). -/
def votes (shares : Nat) : Nat := shares / 100

/-- Source: DLR 16/2010/A [anexo] art. 7 n.º 4 (vigor 1900-01-01). The representative of a corporate shareholder is
validly designated by a letter reaching the president of the mesa at least two days before the meeting. -/
def representativeValid (letter meeting : Date) : Bool := letter.toDays + 2 ≤ meeting.toDays

/-- Source: DLR 16/2010/A [anexo] art. 7 n.os 1 e 5 (vigor 1900-01-01). Only holders with voting rights attend
in person; non-voting holders and bondholders may only be represented as the law allows. -/
def mayAttend (hasVotingRight : Bool) : Bool := hasVotingRight

theorem art7_small_holder_no_vote (s : Nat) (h : s < 100) : votes s = 0 := by
  unfold votes; omega

/-- Pooling never loses votes, and can create them (two holders of 50 shares). -/
theorem art7_pooling_gains (a b : Nat) : votes a + votes b ≤ votes (a + b) := by
  unfold votes; omega

example : votes 50 + votes 50 = 0 ∧ votes (50 + 50) = 1 := by decide

/-! ### Art. 8: convocation -/

/-- Source: DLR 16/2010/A [anexo] art. 8 n.º 1 (vigor 1900-01-01). Minimum holding of shareholders requesting a meeting. -/
def requisitionThreshold : Rate := 5000

/-- Source: DL 262/1986 [anexo] art. 375 n.º 2 (vigor 2006-06-30). CSC default threshold for a shareholders' requisition. -/
def csc375Threshold : Rate := 5000

/-- Who may require the meeting to be convened under art. 8 n.º 1. -/
inductive Requester where
  | law
  | board
  | auditor
  | shareholders (held capital : Nat)

/-- Source: DLR 16/2010/A [anexo] art. 8 n.º 1 (vigor 1900-01-01). The general meeting must be convened. -/
def mustConvene : Requester → Bool
  | .law => true
  | .board => true
  | .auditor => true
  | .shareholders held capital => decide ((held : Int) * 100000 ≥ requisitionThreshold * capital)

/-- Source: DLR 16/2010/A [anexo] art. 8 n.º 2 (vigor 1900-01-01). Registered letter with receipt sent at least 21 days
before the meeting, by the president of the mesa; n.º 3: the agenda must be stated. -/
def convocationValid (byPresident registeredWithReceipt agendaStated : Bool) (sent meeting : Date) : Bool :=
  byPresident && registeredWithReceipt && agendaStated && decide (sent.toDays + 21 ≤ meeting.toDays)

/-- Source: DL 262/1986 [anexo] art. 377 n.º 4 (vigor 2006-06-30). CSC minimum days between registered letters and meeting. -/
def csc377LetterDays : Nat := 21

theorem art8_same_as_csc375 (held capital : Nat) :
    mustConvene (.shareholders held capital) =
      decide ((held : Int) * 100000 ≥ csc375Threshold * capital) := rfl

/-- The statutory 21 days satisfy the CSC registered-letter minimum exactly. -/
theorem art8_meets_csc377 (p r a : Bool) (s m : Date) (h : convocationValid p r a s m = true) :
    s.toDays + csc377LetterDays ≤ m.toDays := by
  simp [convocationValid] at h; simp [csc377LetterDays]; omega

/-! ### Art. 9: mesa -/

/-- Who chairs a general meeting. -/
inductive Chair where
  | president
  | secretary
  | adHoc
  deriving DecidableEq, Repr

/-- Source: DLR 16/2010/A [anexo] art. 9 n.os 3 e 4 (vigor 1900-01-01). The president chairs; if absent or impeded, the
secretary; if both are missing, substitutes designated by the meeting. -/
def chair (presidentAvailable secretaryAvailable : Bool) : Chair :=
  if presidentAvailable then .president else if secretaryAvailable then .secretary else .adHoc

/-! ### Art. 10 f) and g): authorisations -/

/-- Source: DLR 16/2010/A [anexo] art. 10 f) (vigor 1900-01-01). Acquiring, encumbering or selling real estate, or
investing, needs authorisation when the value exceeds the annual limit and it is in neither the plan nor the budget. -/
def needsAuthorisationAsset (value annualLimit : Cents) (inPlan inBudget : Bool) : Bool :=
  decide (value > annualLimit) && !inPlan && !inBudget

/-- Source: DLR 16/2010/A [anexo] art. 10 g) (vigor 1900-01-01). A loan needs authorisation when longer than five years
or when it makes debt exceed the level set in the financial plan. -/
def needsAuthorisationLoan (durationMonths : Nat) (debtAfter planLevel : Cents) : Bool :=
  decide (durationMonths > 5 * 12) || decide (debtAfter > planLevel)

theorem art10f_planned_never_needs (v l : Cents) (b : Bool) :
    needsAuthorisationAsset v l true b = false := by
  simp [needsAuthorisationAsset]

theorem art10g_five_years_exactly (d p : Cents) (h : d ≤ p) : needsAuthorisationLoan 60 d p = false := by
  simp [needsAuthorisationLoan]; omega

/-! ### Art. 11: general-meeting decisions -/

/-- Source: DLR 16/2010/A [anexo] art. 11 n.º 1 (vigor 1900-01-01). Majority of the votes present or represented
(abstentions count as not in favour), unless more is required. -/
def gmApproves (votesFor votesPresent : Nat) : Bool := decide (2 * votesFor > votesPresent)

/-- Source: DLR 16/2010/A [anexo] art. 11 n.º 2 (vigor 1900-01-01). Quorum for elections: shares present or
represented of at least 51 % of the share capital. -/
def electionQuorum (sharesPresent capital : Nat) : Bool :=
  decide ((sharesPresent : Int) * 100000 ≥ 51000 * capital)

/-- Source: DL 262/1986 [anexo] art. 386 n.º 1 (vigor 1900-01-01). CSC default: majority of votes cast, abstentions
not counted. -/
def cscApproves (votesFor votesAgainst : Nat) : Bool := decide (votesFor > votesAgainst)

theorem art11_stricter_than_csc_default :
    cscApproves 40 30 = true ∧ gmApproves 40 (40 + 30 + 30) = false := by decide

/-- Art. 11 implies the CSC default whatever the abstentions. -/
theorem art11_implies_csc (f a abst : Nat) (h : gmApproves f (f + a + abst) = true) : cscApproves f a = true := by
  simp [gmApproves, cscApproves] at *; omega

theorem art11_half_not_enough : electionQuorum 50 100 = false ∧ electionQuorum 51 100 = true := by decide

/-! ### Art. 16: board -/

/-- Source: DLR 16/2010/A [anexo] art. 16 n.º 1 (vigor 1900-01-01). An extraordinary board meeting is convened by the
president, on his own initiative or at the request of (at least) two directors. -/
def extraordinaryConvened (presidentConvenes : Bool) (requestingDirectors : Nat) (presidentHonoursRequest : Bool) : Bool :=
  presidentConvenes || (decide (requestingDirectors ≥ 2) && presidentHonoursRequest)

/-- Source: DLR 16/2010/A [anexo] art. 16 n.º 2 (vigor 1900-01-01). A proxy is valid if given in writing to the president,
to another director, and only for the meeting it names. -/
def proxyValid (written toPresident holderIsDirector holderIsOther forThisMeeting : Bool) : Bool :=
  written && toPresident && holderIsDirector && holderIsOther && forThisMeeting

/-- Source: DLR 16/2010/A [anexo] art. 16 n.º 3 (vigor 1900-01-01). Quorum: majority of members present or represented. -/
def boardQuorum (members presentOrRepresented : Nat) : Bool := decide (2 * presentOrRepresented > members)

/-- Source: DLR 16/2010/A [anexo] art. 16 n.os 3 e 4 (vigor 1900-01-01). Majority of votes, president's casting vote on a tie;
nothing can be decided without quorum. -/
def boardApproves (members presentOrRepresented votesFor votesAgainst : Nat) (presidentFor : Bool) : Bool :=
  boardQuorum members presentOrRepresented &&
    (decide (votesFor > votesAgainst) || (decide (votesFor = votesAgainst) && presidentFor))

theorem art16_tie_president_decides (m p v : Nat) (hq : boardQuorum m p = true) :
    boardApproves m p v v true = true ∧ boardApproves m p v v false = false := by
  simp [boardApproves, hq]

theorem art16_five_members_need_three : boardQuorum 5 2 = false ∧ boardQuorum 5 3 = true := by decide

/-! ### Art. 25: application of profits -/

/-- Allocation of the year's net profit. -/
structure Allocation where
  lossCover : Cents
  reserves : Cents
  dividend : Cents
  rest : Cents
  deriving Repr

/-- Source: DLR 16/2010/A [anexo] art. 25 a) a d) (vigor 1900-01-01). Profit goes first to prior losses, then to the
legal and special reserves decided, then to the dividend decided, and the rest to purposes the meeting decides. -/
def allocate (profit priorLosses reservesDecided dividendDecided : Cents) : Allocation :=
  let p := max profit 0
  let a := min p (max priorLosses 0)
  let r1 := p - a
  let b := min r1 (max reservesDecided 0)
  let r2 := r1 - b
  let c := min r2 (max dividendDecided 0)
  { lossCover := a, reserves := b, dividend := c, rest := r2 - c }

/-- Source: DL 262/1986 [anexo] art. 294 n.º 1 (vigor 2006-06-30). Minimum dividend: half of the distributable profit. -/
def cscMinimumObserved (dividend distributable : Cents) : Bool := decide (2 * dividend ≥ distributable)

/-- Source: DLR 16/2010/A [anexo] art. 25 c) (vigor 1900-01-01). A dividend below the CSC minimum needs three quarters of
the votes of the shareholders present. -/
def dividendLawful (dividend distributable : Cents) (votesFor votesPresent : Nat) : Bool :=
  cscMinimumObserved dividend distributable || decide (4 * votesFor ≥ 3 * votesPresent)

/-- Source: DL 262/1986 [anexo] art. 294 n.º 1 (vigor 2006-06-30). CSC default waiver: three quarters of the votes
corresponding to the share capital. -/
def cscDividendLawful (dividend distributable : Cents) (votesFor capitalVotes : Nat) : Bool :=
  cscMinimumObserved dividend distributable || decide (4 * votesFor ≥ 3 * capitalVotes)

theorem art25_allocation_sums (p l r d : Cents) (hp : 0 ≤ p) :
    let x := allocate p l r d
    x.lossCover + x.reserves + x.dividend + x.rest = p := by
  simp only [allocate]; unfold Cents at *; omega

/-- If prior losses absorb the profit, no dividend can be paid. -/
theorem art25_losses_first (p l r d : Cents) (h : p ≤ l) : (allocate p l r d).dividend = 0 := by
  simp only [allocate]; unfold Cents at *; omega

/-- A waiver passes with 3/4 of a 60 % turnout (45 % of capital) under art. 25 c), not under the CSC default. -/
theorem art25_weaker_than_csc :
    dividendLawful 0 1000 45 60 = true ∧ cscDividendLawful 0 1000 45 100 = false := by decide

end Law.Acts.DLR_16_2010_A.P007
